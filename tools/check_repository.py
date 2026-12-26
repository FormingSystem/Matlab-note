"""检查专题目录、首页进度和读者能否沿链接找到题解与代码。"""
# SPDX-License-Identifier: Apache-2.0

from collections import defaultdict
from pathlib import Path
import posixpath
import re
import subprocess
import sys
from urllib.parse import unquote, urlsplit

from markdown_it import MarkdownIt


MARKDOWN = MarkdownIt("commonmark").enable("table")
DOC_ID = re.compile(r"<!--\s*id:\s*([\w.-]+)\s*-->")
TOPIC = re.compile(r"(P\d{2}_[^/]+)/")
QUESTION = re.compile(r"P\d{2}_[^/]+/(Q\d{2})_[^/]+/")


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


def read_document(path):
    text = path.read_text(encoding="utf-8-sig")
    lines = text.splitlines()
    tokens = MARKDOWN.parse(text)
    headings, ids, links = set(), [], []
    for i, token in enumerate(tokens):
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
    return ids, headings, links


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
        if TOPIC.match(name) and name.lower().endswith((".md", ".m")):
            yield f"{name} — 从首页无法到达"


def check_repository(root):
    root = root.resolve()
    files = project_files(root)
    issues, owners, anchors, links = [], {}, {}, {}
    documents = {name for name in files if name.lower().endswith(".md")}
    for name in sorted(documents):
        try:
            ids, anchors[name], links[name] = read_document(root / name)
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
                if name == "README.md" and any(marker in line for marker in "🔴🟡🟢"):
                    listed.add(target)

    for required in ("README.md", "AGENTS.md"):
        if required not in documents:
            issues.append(f"缺少入口 {required}")
    issues.extend(check_topics(files, listed, navigation))
    print(f"文档 {len(documents)}，本地引用 {local_count}，问题 {len(issues)}")
    return issues


if __name__ == "__main__":
    errors = check_repository(Path(__file__).resolve().parents[1])
    for error in errors:
        print(error, file=sys.stderr)
    sys.exit(bool(errors))
