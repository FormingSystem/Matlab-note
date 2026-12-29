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


def read_document(path, *, outline=False):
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
            for k, part in enumerate(token.children):
                if part.type in {"softbreak", "hardbreak"}:
                    row += 1
                if part.type == "html_inline":
                    ids.extend(DOC_ID.findall(part.content))
                if part.type in {"link_open", "image"}:
                    url = part.attrGet("href" if part.type == "link_open" else "src")
                    # 进度和专题链接可以分列写在同一表格行里。
                    links.append((url, part.type == "link_open", lines[row]))
                    if outline and part.type == "link_open":
                        if problem := outline_label_issue(path.parent.name, url, token.children[k + 1:]):
                            issues.append(f"{row + 1} — {problem}")
    return ids, headings, links, issues


def outline_label_issue(part, url, children):
    """两条链接的目标都存在时，仍需识别把第 0 章和第 1 章对调的错误。"""
    parts = urlsplit(url)
    if parts.scheme or parts.netloc:
        return
    target = posixpath.normpath(posixpath.join(part, unquote(parts.path)))
    chapter = chapter_navigation.BOOK_CHAPTER.fullmatch(target)
    if not chapter:
        return
    label = ""
    for token in children:
        if token.type == "link_close":
            break
        label += token.content
    prefix = re.match(r"(?:P([0-9]+)|第\s*([0-9]+)\s*章|综合实验|M(?=$|[\s.]))", label.strip())
    if not prefix:
        return
    digits = prefix[1] or prefix[2]
    key = f"P{int(digits):02}" if digits else "M"
    if key != chapter[1]:
        return f"链接章号与目标不符 [{label}]({target})"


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


def check_section_folders(files, folders):
    """按课文所在的分节目录计数。同一节可以分页，短章可以不分节建目录。"""
    sections = defaultdict(set)
    for name in files:
        parts = name.split("/")
        if len(parts) >= 4 and name.lower().endswith(".md") and chapter_navigation.UNIT.match(parts[2]):
            sections["/".join(parts[:2])].add(parts[2])
    for key, topic in folders.items():
        chapter = chapter_navigation.chapter_number(key)
        seen = {}
        for folder in sorted(sections[topic]):
            number = folder.split("_", 1)[0]
            unit = int(number.split(".")[1])
            if number != f"{chapter}.{unit}" or unit < 1:
                yield f"{topic}/{folder} — 分节目录应从 {chapter}.1 开始，使用本章编号"
            elif unit in seen:
                yield f"{topic}/{folder} — 节号 {number} 重复，已有 {seen[unit]}"
            else:
                seen[unit] = folder
        for expected, actual in enumerate(sorted(seen), 1):
            if actual != expected:
                yield f"{topic} — 缺少 {chapter}.{expected} 分节目录，请核对 {seen[actual]} 之前的课文"
                break


def chapter_catalogs(files, issues):
    """每篇内的章号唯一。未分篇的旧教材仍从各自的 README 进入。"""
    parts = {path.split("/", 1)[0] for path in files if re.match(r"Part\d+/", path)}
    registered = {posixpath.dirname(path) for path in chapter_navigation.BOOK_FOLDERS}
    for part in sorted(parts - registered):
        issues.append(f"{part} — 全书只设第一篇、第二篇和第三篇")
    topics = {m[1] for name in files if (m := TOPIC.match(name))}
    catalogs = {topic: f"{topic}/README.md" for topic in topics}
    for outline, folders in chapter_navigation.BOOK_FOLDERS.items():
        register_part(outline, folders, files, catalogs, issues)
    return catalogs


def register_part(outline, folders, files, catalogs, issues):
    part = posixpath.dirname(outline)
    label = {"Part01": "第一篇", "Part02": "第二篇", "Part03": "第三篇"}[part]
    allowed = set(folders.values())
    found = {"/".join(name.split("/", 2)[:2]) for name in files
             if name.startswith(part + "/") and name.count("/") >= 2}
    for topic in sorted(found - allowed):
        issues.append(f"{topic} — {label}未登记的资料目录，同一章号只保留现行目录")
    entries = sorted(name for name in files if posixpath.dirname(name) == part and name != outline)
    if outline not in files:
        if any(chapter_navigation.BOOK_CHAPTER.fullmatch(name) for name in entries):
            issues.append(f"缺少篇目录 {outline}")
        return
    issues.extend(check_section_folders(files, folders))
    entries_by_key = {}
    for name in entries:
        match = chapter_navigation.BOOK_CHAPTER.fullmatch(name)
        if not match or match[1] not in folders:
            extra = "和 M_题名.md 综合实验" if "M" in folders else ""
            issues.append(f"{name} — {label}只保留{posixpath.basename(outline)}、Pxx_章名.md 编号章文件{extra}")
            continue
        key = match[1]
        if key in entries_by_key:
            issues.append(f"{name} — 章号 {key} 重复，已有 {entries_by_key[key]}")
            continue
        entries_by_key[key] = name
    for key, topic in folders.items():
        if key in entries_by_key:
            catalogs[topic] = entries_by_key[key]
        elif topic in catalogs:
            issues.append(f"{topic} — 缺少 {part}/{key}_章名.md")
            del catalogs[topic]
    for name in sorted(files):
        if name.lower().endswith(".md") and posixpath.dirname(name) in allowed:
            issues.append(f"{name} — 章资料目录根下不放散页，正文归入章文件或分节目录")


def check_chapter_links(outline, folders, catalogs, links):
    """大纲可到达各章，不能代替直接返回大纲和按顺序翻章。"""
    # 每篇按登记顺序判断相邻章，第一篇从 P09 经 M 到 P10，不跨过缺失的章节。
    chapters = {position: path for position, topic in enumerate(folders.values())
                if (path := catalogs.get(topic)) and chapter_navigation.BOOK_CHAPTER.fullmatch(path)}
    for number, path in sorted(chapters.items()):
        targets = links.get(path, ())
        if outline not in targets:
            yield f"{path} — 缺少返回 {outline} 的链接"
        for other, label in ((number - 1, "上一章"), (number + 1, "下一章")):
            if other in chapters and chapters[other] not in targets:
                yield f"{path} — 缺少直达{label} {chapters[other]} 的链接"


def check_topics(files, listed, links, catalogs):
    questions = {m[0]: m[1] for name in files if (m := QUESTION.match(name))}
    for catalog in sorted(catalogs.values()):
        if catalog not in listed:
            yield f"{catalog} — 首页缺少带进度的专题链接"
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
        if name not in chapter_navigation.BOOK_FOLDERS and not (TOPIC.match(name) or chapter_navigation.managed_page(name)):
            continue
        shared = (".md", ".m", ".csv", ".log", ".xlsx")
        suffixes = shared + (".txt",) if name.startswith("Part") else shared
        if name.lower().endswith(suffixes):
            yield f"{name} — 从首页无法到达"


def check_repository(root):
    root = root.resolve()
    files = project_files(root)
    issues, owners, anchors, links = [], {}, {}, {}
    catalogs = chapter_catalogs(files, issues)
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
            ids, anchors[name], links[name], code_issues = read_document(
                root / name, outline=name in chapter_navigation.BOOK_FOLDERS,
            )
            issues.extend(f"{name}:{message}" for message in code_issues)
        except (ValueError, OSError) as error:
            issues.append(f"{name} — {error}")
            continue
        for doc_id in ids:
            if doc_id in owners:
                issues.append(f"{name} — 重复 ID {doc_id}，已有 {owners[doc_id]}")
            owners[doc_id] = name

    listed = set()
    outlines = {posixpath.dirname(p): p for p in chapter_navigation.BOOK_FOLDERS if p in files}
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
                    part = target.split("/", 1)[0]
                    index = outlines.get(part, part + "/README.md")
                if name == index and any(marker in line for marker in "🔴🟡🟢"):
                    listed.add(target)

    for required in ("README.md", "AGENTS.md"):
        if required not in documents:
            issues.append(f"缺少入口 {required}")
    issues.extend(check_topics(files, listed, navigation, catalogs))
    for outline, folders in chapter_navigation.BOOK_FOLDERS.items():
        issues.extend(check_chapter_links(outline, folders, catalogs, navigation))
    for name in sorted(documents):
        if match := chapter_navigation.CHAPTER.match(name):
            catalog = catalogs.get(match[0].rstrip("/"))
            if not catalog or name == catalog:
                continue
            if name not in navigation[catalog]:
                issues.append(f"{catalog} — 章目录缺少直达课文 {name}")
            if chapter_navigation.BOOK_CHAPTER.fullmatch(catalog) and catalog not in navigation[name]:
                issues.append(f"{name} — 缺少返回章文件 {catalog} 的链接")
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
