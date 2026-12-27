"""检查专题目录、配图尺寸、首页进度和读者能否沿链接找到题解与代码。"""
# SPDX-License-Identifier: Apache-2.0

from collections import defaultdict
import math
from pathlib import Path
import posixpath
import re
import struct
import subprocess
import sys
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree

from markdown_it import MarkdownIt

import chapter_navigation


MARKDOWN = MarkdownIt("commonmark").enable("table")
DOC_ID = re.compile(r"<!--\s*id:\s*([\w.-]+)\s*-->")
TOPIC = re.compile(r"((?:review/)?P\d{2}_[^/]+|Part\d{2}/(?:\d{2}|M|P\d{2})_[^/]+)/")
QUESTION = re.compile(r"(?:review/)?P\d{2}_[^/]+/(Q\d{2})_[^/]+/")


def project_files(root):
    """同时发现新笔记，排除已删除文件、本机忽略项和仓外目标。"""
    names = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
        cwd=root, encoding="utf-8",
    )
    return {
        name for name in names.split("\0") if name and (root / name).is_file()
        and (root / name).resolve().is_relative_to(root)
    }


def code_block_issue(token):
    """只识别明确的 MATLAB 输入，保留单独的 ans = 回显和数据表。"""
    if token.type == "code_block" or not token.info.strip():
        return "代码块缺少语言标记，请使用带语言名的围栏"
    language = token.info.split()[0]
    if language.lower() == "matlab" and language != "matlab":
        return "MATLAB 代码块应标为 matlab"
    if language == "text":
        body = token.content.strip()
        if (re.search(r"(?m)^[ \t]*(?:>>|K>>)[ \t]*\S", body)
                or re.search(r"(?m)^[ \t]*[a-zA-Z]\w*[ \t]*=[^=\n].*;[ \t]*(?:%.*)?$", body)
                or (re.match(r"(?:if|for|while|switch|function)\s", body)
                    and body.splitlines()[-1].strip() == "end")):
            return "MATLAB 代码块应标为 matlab"
    return None


def table_code_issues(lines, tokens):
    """按原行检查。裸竖线会拆列，转义符在部分编辑器里会混入代码。"""
    for i, token in enumerate(tokens):
        if token.type == "table_open":
            start, end = token.map
            rows = lines[start:end]
        elif token.type == "paragraph_open":
            # 表头被竖线拆成多列时，整张表可能只解析为一个段落。
            rows = tokens[i + 1].content.splitlines()
            if len(rows) < 2 or "|" not in rows[1] or not re.fullmatch(
                    r"\|?\s*:?-+:?\s*(?:\|\s*:?-+:?\s*)*\|?", rows[1].strip()):
                continue
            start = token.map[0]
        else:
            continue
        for number, row in enumerate(rows, start + 1):
            if "`" in row and "|" in row:
                parts = MARKDOWN.parseInline(row)[0].children
                if any(part.type == "code_inline" and "|" in part.content for part in parts):
                    yield f"{number} — 含竖线的行内代码请移到表格外"


def read_document(path):
    text = path.read_text(encoding="utf-8-sig")
    lines = text.splitlines()
    tokens = MARKDOWN.parse(text)
    headings, ids, links = set(), [], []
    issues = list(table_code_issues(lines, tokens))
    for i, token in enumerate(tokens):
        if token.type in {"fence", "code_block"}:
            if message := code_block_issue(token):
                issues.append(f"{token.map[0] + 1} — {message}")
        if token.type == "html_block":
            ids.extend(DOC_ID.findall(token.content))
        if token.type == "heading_open":
            inline = tokens[i + 1]
            title = "".join(t.content for t in inline.children if t.type in {"text", "code_inline"})
            headings.add(title)
            headings.add(re.sub(r"[^\w -]", "", title.lower()).replace(" ", "-"))
        if token.type == "inline":
            row = token.map[0]
            for part in token.children:
                if part.type in {"softbreak", "hardbreak"}:
                    row += 1
                if part.type == "html_inline":
                    ids.extend(DOC_ID.findall(part.content))
                if part.type in {"link_open", "image"}:
                    url = part.attrGet("href" if part.type == "link_open" else "src")
                    # 进度和专题链接可以分列写在同一表格行里。
                    links.append((url, part.type == "link_open", lines[row]))
    return ids, headings, links, issues


def check_image(path):
    """PNG 读取 IHDR 中的像素数。SVG 独立检查画布尺寸和内部坐标比例。"""
    view_box = None
    if path.suffix.lower() == ".png":
        with path.open("rb") as stream:
            header = stream.read(24)
        if len(header) != 24 or header[:16] != b"\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR":
            raise ValueError("PNG 文件头无效")
        width, height = struct.unpack(">II", header[16:])
    else:
        svg = ElementTree.parse(path).getroot()
        if svg.tag not in {"svg", "{http://www.w3.org/2000/svg}svg"}:
            raise ValueError("找不到 SVG 根元素")
        view_box = svg.get("viewBox")
        try:
            width = float(svg.get("width", "").strip().removesuffix("px"))
            height = float(svg.get("height", "").strip().removesuffix("px"))
        except ValueError:
            raise ValueError("SVG 根元素须明确设置 1920×1080 像素的宽高") from None
    if (width, height) != (1920, 1080):
        raise ValueError(f"图片应为 1920×1080，实际为 {width:g}×{height:g}")
    if view_box is not None:
        try:
            _, _, w, h = map(float, view_box.replace(",", " ").split())
        except ValueError:
            raise ValueError("SVG viewBox 须有四个数值") from None
        if not (w > 0 and h > 0 and math.isclose(w / h, 16 / 9, rel_tol=1e-5)):
            raise ValueError("SVG viewBox 应为 16:9")


def check_topics(files, listed, links):
    topics = {m[1] for name in files if (m := TOPIC.match(name))}
    questions = {m[0]: m[1] for name in files if (m := QUESTION.match(name))}
    for topic in sorted(topics):
        if f"{topic}/README.md" not in listed:
            yield f"{topic}/README.md — 首页缺少带进度的专题链接"
    for folder, number in sorted(questions.items()):
        for part in ("题目.md", "题解.md", f"{number}.m"):
            if folder + part not in files:
                yield f"练习缺少 {folder}{part}"

    reached = set()
    pending = ["README.md"]
    while pending:
        name = pending.pop()
        if name not in reached:
            reached.add(name)
            pending.extend(links.get(name, ()))
    for name in sorted(files - reached):
        if not TOPIC.match(name):
            continue
        shared = (".md", ".m", ".csv", ".log", ".xlsx")
        suffixes = shared + (".txt",) if name.startswith("Part") else shared
        if name.lower().endswith(suffixes):
            yield f"{name} — 从首页无法到达"


def check_repository(root):
    root = root.resolve()
    files = project_files(root)
    issues, owners, anchors, links = [], {}, {}, {}
    images = {name for name in files if TOPIC.match(name) and "/assets/" in name
              and name.lower().endswith((".png", ".svg"))}
    for name in sorted(images):
        try:
            check_image(root / name)
        except (ValueError, OSError, ElementTree.ParseError) as error:
            issues.append(f"{name} — {error}")
    documents = {name for name in files if name.lower().endswith(".md")}
    for name in sorted(documents):
        try:
            ids, anchors[name], links[name], code_issues = read_document(root / name)
            issues.extend(f"{name}:{message}" for message in code_issues)
        except (ValueError, OSError) as error:
            issues.append(f"{name} — {error}")
            continue
        for doc_id in ids:
            if doc_id in owners:
                issues.append(f"{name} — 重复 ID {doc_id}，已有 {owners[doc_id]}")
            owners[doc_id] = name

    listed = set()
    navigation = defaultdict(set)
    local_count = 0
    for name, references in links.items():
        for url, is_link, line in references:
            parts = urlsplit(url)
            if parts.scheme or parts.netloc:
                continue
            local_count += 1
            path = unquote(parts.path)
            target = posixpath.normpath(posixpath.join(posixpath.dirname(name), path)) if path else name
            fragment = unquote(parts.fragment)
            if target not in files:
                issues.append(f"{name} — 本地文件不存在或未纳入仓库 {url}")
            elif fragment and target in anchors and fragment not in anchors[target]:
                issues.append(f"{name} — 找不到标题 {url}")
            elif is_link:
                navigation[name].add(target)
                index = "review/README.md" if target.startswith("review/") else "README.md"
                if target.startswith("Part"):
                    index = target.split("/")[0] + "/README.md"
                if name == index and any(marker in line for marker in "🔴🟡🟢"):
                    listed.add(target)

    for required in ("README.md", "AGENTS.md"):
        if required not in documents:
            issues.append(f"缺少入口 {required}")
    issues.extend(check_topics(files, listed, navigation))
    for name in sorted(documents):
        if match := chapter_navigation.CHAPTER.match(name):
            catalog = match[0] + "README.md"
            if name != catalog and name not in navigation[catalog]:
                issues.append(f"{catalog} — 章目录缺少直达课文 {name}")
    try:
        texts = {p: (root / p).read_text(encoding="utf-8-sig") for p in sorted(documents)}
        for name in chapter_navigation.plan(texts):
            issues.append(f"{name} — 标题、目录或锚点有变化，请核对 tools/chapter_navigation.py --check")
    except (OSError, ValueError) as error:
        issues.append(f"章节导航 — {error}")
    print(f"文档 {len(documents)}，本地引用 {local_count}，配图 {len(images)}，问题 {len(issues)}")
    return issues


if __name__ == "__main__":
    errors = check_repository(Path(__file__).resolve().parents[1])
    for error in errors:
        print(error, file=sys.stderr)
    sys.exit(bool(errors))
