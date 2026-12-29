"""按教材的逻辑层次维护标题、本页目录和指向这些标题的相对链接。"""
# SPDX-License-Identifier: Apache-2.0

import argparse
from collections import defaultdict
from pathlib import Path
import posixpath
import re
import sys
from urllib.parse import quote, unquote

from markdown_it import MarkdownIt


PARSER = MarkdownIt("commonmark").enable("table")
# 以篇目录隔开同号章。各篇内按阅读顺序登记章号和资料目录。
BOOK_FOLDERS = {
    "Part01/大纲.md": {
        "P00": "Part01/00_intro", "P01": "Part01/01_desktop",
        "P02": "Part01/02_basics", "P03": "Part01/03_logic",
        "P04": "Part01/04_math", "P05": "Part01/05_arrays",
        "P06": "Part01/06_loops", "P07": "Part01/07_functions",
        "P08": "Part01/08_graphics", "P09": "Part01/09_data",
        "M": "Part01/M_alarm",
    },
    "Part02/README.md": {
        "P08": "Part02/08_functions", "P09": "Part02/09_calculus",
    },
}
BOOK_CHAPTER = re.compile(r"^Part0[12]/(P[0-9]{2}|M)_([^/]+)\.md$")
CHAPTER = re.compile(r"^Part\d{2}/(\d{2}|M)_[^/]+/")
UNIT = re.compile(r"^((?:P?\d+|M)\.\d+)_")
PAGE_TOC = "**本页目录**"
CHAPTER_TOC = "**本章目录**"
# 编号分隔符在 Markdown 源码中转义，显示时保留一个下划线。
SEPARATOR = r"\_"
SECTION = re.compile(r"^((?:P?\d+|M)(?:\.\d+){1,2}(?:[–-]\d+)?)(?:\\?_|[ \u3000]+)(.+)$")
CHAPTER_TITLE = re.compile(r"^((?:复习资料　)?(?:原)?第\s*\d+\s*章|导论|综合实验|P\d{2})(?:\\?_|[ \u3000]+)(.+)$")
LOCAL = re.compile(r"^(?:\(\d+\)|\d+\)|[a-z]+\))\\?_")
# 不把行内代码中的链接示例当成真实入口。目的地里的括号由片段编码处理。
DESTINATION = re.compile(r"(?P<code>(?<!`)(`+)(?!`).*?(?<!`)\2(?!`))"
                         r"|(?<!\\)\]\((?P<path>[^#\s()]*\.md)?#(?P<fragment>[^)\s]+)\)")


def alpha_number(n):
    letters = ""
    while n:
        n, offset = divmod(n - 1, 26)
        letters = chr(97 + offset) + letters
    return letters


def visible(inline):
    return "".join(t.content for t in inline.children if t.type in {"text", "code_inline"})


def slug(title):
    return re.sub(r"[^\w -]", "", title.lower()).replace(" ", "-")


def fragment(title):
    # 中文原样可读。空格、单侧右括号、竖线等不能干扰链接边界和表格。
    return re.sub(r"[^\w.\-\u3001-\u9fff，。！？、：；（）【】《》“”]", lambda m: quote(m[0], safe=""), title)


def label(n, depth):
    if depth == 4:
        return f"({n})"
    if depth == 5:
        return f"{n})"
    return alpha_number(n) + ")"


def split_title(text, section):
    """章与分页已指定的书内编号优先于文件在文件夹里的排列位置。"""
    if match := CHAPTER_TITLE.match(text):
        return re.sub(r"第\s*(\d+)\s*章", r"第\1章", match[1]) + SEPARATOR + match[2]
    if match := SECTION.match(text):
        return match[1] + SEPARATOR + match[2]
    if section and not text.startswith(("第", "选读")):
        return section + SEPARATOR + text
    return text


def chapter_page(name):
    return name.endswith("/README.md") or bool(BOOK_CHAPTER.fullmatch(name))


def managed_page(name):
    return bool(CHAPTER.match(name) or BOOK_CHAPTER.fullmatch(name))


def chapter_number(part, key):
    """第一篇用 8.1、M.1，第二篇沿用数学目录的 P08.01。"""
    if part == "Part02":
        return key
    return "M" if key == "M" else str(int(key[1:]))


def validate_book_title(name, match, headings):
    """文件名省略题名里的空格和中文标点，综合实验沿用 M 节号。"""
    def compact(text):
        return re.sub(r"[\s、，。；：！？（）《》“”‘’【】…—·]", "", text)

    number = chapter_number(posixpath.dirname(name), match[1])
    chapter = "综合实验" if number == "M" else (f"第{number}章" if number.isdigit() else number)
    prefix = chapter + "_"
    title = headings[0][3]
    if not title.startswith(prefix):
        raise ValueError(f"{name} — 章标题应以 {prefix} 开头")
    if not compact(match[2]) or compact(title[len(prefix):]) != compact(match[2]):
        raise ValueError(f"{name} — 文件名与章标题不一致 {title}")
    sections = set()
    for _, _, _, text in headings[1:]:
        if not (section := SECTION.match(text)):
            continue
        if not section[1].startswith(f"{number}."):
            raise ValueError(f"{name} — 标题编号 {section[1]} 不属于{chapter}")
        if number.startswith("P") and not re.fullmatch(r"P\d{2}\.(?!00)\d{2}(?:\.\d+)?", section[1]):
            raise ValueError(f"{name} — 标题编号 {section[1]} 应从 {number}.01 开始，节号用两位数字")
        if section[1] in sections:
            raise ValueError(f"{name} — 标题编号 {section[1]} 重复")
        sections.add(section[1])


def remove_toc(lines, tokens, name):
    # Typora 会显示 HTML 注释。使用独占段落的栏目名及紧随的链接列表定界。
    markers = [t.map[0] for t in tokens if t.type == "paragraph_open" and not t.level
               and lines[t.map[0]] in {PAGE_TOC, CHAPTER_TOC}]
    if not markers:
        return []
    if len(markers) != 1:
        raise ValueError(f"{name} — 本页有多份自动目录")
    first = markers[0]
    last = first + 1
    if lines[last:last + 1] == [""]:
        last += 1
    links = []
    while last < len(lines) and lines[last]:
        line = lines[last]
        match = re.fullmatch(r"\s*- \[.+\]\(#([^\s]+)\)", line)
        if not match:
            raise ValueError(f"{name}:{last+1} — 目录区内有手写内容，请先移到目录区外")
        links.append(unquote(match[1]))
        last += 1
    del lines[first:last+1]
    return links


def chapter_headings(name, lines, tokens):
    """文档 H1 可能已是书内三级标题。其下从 (1) 开始，跳级时按实际父标题计数。"""
    folder = posixpath.basename(posixpath.dirname(name))
    section = match[1] if (match := UNIT.match(folder)) else ""
    counts = defaultdict(int)
    stack = []
    for i, t in enumerate(tokens):
        if t.type != "heading_open" or t.level:
            continue
        row = t.map[0]
        level = int(t.tag[1])
        if not lines[row].startswith("#" * level + " "):
            raise ValueError(f"{name}:{row+1} — 章节请使用 # 式标题")
        inline = tokens[i + 1]
        text = inline.content
        while stack and stack[-1][0] >= level:
            stack.pop()
        if level == 1:
            title = split_title(text, section)
            if match := SECTION.match(title):
                depth = 2 + int(match[1].count(".") > 1 or match[2].startswith(("小结", "练习")))
            else:
                depth = 3
        elif level == 2 and chapter_page(name) and not SECTION.match(text):
            # 序言、选读、章末等栏目不占用下一节的节号。
            title, depth = LOCAL.sub("", text), 3
        elif match := SECTION.match(text):
            if stack:
                counts[stack[-1]] += 1
            title = match[1] + SEPARATOR + match[2]
            depth = match[1].count(".") + 1
        else:
            if not stack:
                raise ValueError(f"{name}:{row+1} — 缺少章或课标题")
            parent = stack[-1]
            counts[parent] += 1
            depth = parent[1] + 1
            # 分页已占用节标题时，下一级是节内的知识点。
            prefix = (f"{section}.{counts[parent]}" if depth == 3 and section
                      else label(counts[parent], max(depth, 4)))
            title = prefix + SEPARATOR + LOCAL.sub("", text)
        # 不对代码标识符中的下划线做反斜线转义。
        title = re.sub(r"`[^`]*`|(?<!\\)_", lambda m: SEPARATOR if m[0] == "_" else m[0], title)
        if match := SECTION.match(title):
            number = match[1]
            if section and number != section and not number.startswith(section + "."):
                raise ValueError(f"{name}:{row+1} — 标题编号 {number} 不属于 {section} 节")
        stack.append((level, depth, row))
        lines[row] = "#" * level + " " + title
        yield len(stack), visible(inline), title, visible(PARSER.parseInline(title)[0])


def toc_entries(headings, chapter):
    # 章导读已有按页的人工阅读表，页首只列节名。普通课文列出所有层级。
    items = [h for h in headings if h[0] > 1 and (not chapter or h[0] == 2)]
    if len(items) < 2 or (chapter and any(h[3] == "本章目录" for h in items)):
        return []
    result = [CHAPTER_TOC if chapter else PAGE_TOC, ""]
    for depth, _, title, target in items:
        text = title.replace(SEPARATOR, " ", 1)
        result.append("  " * (depth - 2) + f"- [{text}](#{fragment(target)})")
    return [*result, ""]


def prepare(name, source):
    lines = source.splitlines()
    old = remove_toc(lines, PARSER.parse(source), name)
    tokens = PARSER.parse("\n".join(lines))
    headings = list(chapter_headings(name, lines, tokens))
    if not headings or headings[0][0] != 1 or sum(h[0] == 1 for h in headings) != 1:
        raise ValueError(f"{name} — 每页应有一个一级标题")
    if match := BOOK_CHAPTER.fullmatch(name):
        validate_book_title(name, match, headings)
    aliases = defaultdict(set)
    for _, previous, _, current in headings:
        for key in (previous, slug(previous), current):
            if key:
                aliases[key].add(current)
    if len({h[3] for h in headings}) != len(headings):
        raise ValueError(f"{name} — 编号后完整标题仍有重名，请补明对象")
    chapter = chapter_page(name)
    toc = toc_entries(headings, chapter)
    if toc:
        first = next(t.map[1] for t in tokens if t.type == "heading_open")
        if lines[first:first + 1] == [""]:
            first += 1
        # 保留原有首行的章目录及前后课链接，放在局部目录之前。
        if first < len(lines) and lines[first].startswith("[") and "](" in lines[first]:
            first += 1
            if lines[first:first + 1] == [""]:
                first += 1
        lines[first:first] = toc
        # 只改题名时，从上次目录恢复旧目标。增删或重排后不按位置猜测链接。
        current = [h[3] for h in headings if h[0] > 1 and (not chapter or h[0] == 2)]
        if len(old) == len(current):
            changed = [(a, b) for a, b in zip(old, current) if a != b]
            if len(changed) == 1 and changed[0][0] not in current:
                a, b = changed[0]
                aliases[a].add(b)
                aliases[slug(a)].add(b)
    return "\n".join(lines) + "\n", aliases


def synchronize(name, source, index):
    """只更新真实链接。按目标文件区分同名小节，跳过围栏、图片和外部网址。"""
    if "](" not in source or "#" not in source:
        return source
    lines = source.splitlines(keepends=True)
    active = set()
    for token in PARSER.parse(source):
        if token.type == "inline" and any(t.type == "link_open" for t in token.children):
            active.update(range(*token.map))
    for row in sorted(active):
        def replace(match):
            if match["code"]:
                return match[0]
            path = match["path"] or ""
            target = posixpath.normpath(posixpath.join(posixpath.dirname(name), unquote(path))) if path else name
            if target not in index:
                return match[0]
            key = unquote(match["fragment"])
            choices = index[target].get(key, set())
            if len(choices) != 1:
                raise ValueError(f"{name}:{row+1} — 标题不存在或有歧义 {target}#{key}")
            return f"]({path}#{fragment(next(iter(choices)))})"
        lines[row] = DESTINATION.sub(replace, lines[row])
    return "".join(lines)


def plan(documents):
    """先算完整迁移方案，遇到冲突时不落盘。"""
    result = dict(documents)
    index = {}
    for name, source in documents.items():
        if managed_page(name):
            result[name], index[name] = prepare(name, source)
    for name, source in result.items():
        result[name] = synchronize(name, source, index)
    return {name: data for name, data in result.items() if documents[name] != data}


def main():
    from check_repository import project_files

    cli = argparse.ArgumentParser(description=__doc__)
    mode = cli.add_mutually_exclusive_group()
    mode.add_argument("--write", action="store_true", help="更新标题、目录与引用")
    mode.add_argument("--check", action="store_true", help="只检查，不写入（默认）")
    args = cli.parse_args()
    root = Path(__file__).resolve().parents[1]
    docs = {p: (root / p).read_text(encoding="utf-8") for p in sorted(project_files(root))
            if p.lower().endswith(".md")}
    try:
        changes = plan(docs)
        if args.write and changes:
            if plan({**docs, **changes}):
                raise ValueError("再次规划仍有差异，请检查编号及同名标题")
            for name in changes:
                path = root / name
                if path.is_symlink() or path.read_text(encoding="utf-8") != docs[name]:
                    raise ValueError(f"文件已变化或为符号链接 {name}")
            for name, data in changes.items():
                (root / name).write_text(data, encoding="utf-8", newline="\n")
    except ValueError as exc:
        print(exc, file=sys.stderr)
        return 1
    print(f"章内文档 {sum(map(managed_page, docs))}，"
          f"{'已更新' if args.write else '待更新'} {len(changes)}")
    for name in sorted(changes):
        print(name)
    return int(bool(changes) and not args.write)


if __name__ == "__main__":
    sys.exit(main())
