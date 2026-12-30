"""检查随书脚本的可执行行在本章课文中是否完整出现。"""
# SPDX-License-Identifier: Apache-2.0

import math
import re
import unittest
from collections import defaultdict
from fractions import Fraction
from pathlib import Path
from urllib.parse import unquote
from xml.etree import ElementTree
from zipfile import ZipFile

PART = Path(__file__).resolve().parents[1] / "Part01"
FUNCTIONS = PART / "10_functions"
MODELS = PART.parent / "Part02" / "01_models"
LIMITS = PART.parent / "Part02" / "02_limits"
LISTING = re.compile(r"^```matlab *\n(.*?)^``` *$", re.M | re.S)
SECTION = re.compile(r"^%% 【(\d+)】[^\n]*\n", re.M)


def statements(source, *, include_trials=False):
    """保留语句顺序、空格和分号。第 7 章用 %! 标记在命令行单独试错的语句。"""
    lines = []
    for row in source.splitlines():
        line = row.strip()
        if include_trials and line.startswith("%!"):
            line = line[2:].lstrip()
        if line and not line.startswith("%"):
            lines.append(line)
    return tuple(lines)


def lesson_listings(chapter):
    # 只查课文，章首页的示范不能替代本课的代码。
    found = defaultdict(list)
    for lesson in chapter.glob("*/*.md"):
        text = lesson.read_text(encoding="utf-8")
        for block in LISTING.finditer(text):
            found[statements(block[1])].append((lesson, block.start()))
    return found


def exercise_groups(prefix, questions, solutions):
    """题面和解答各自从 01 编号，按各页末题号展开。"""
    groups = []
    for ends in (questions, solutions):
        first = 1
        for last in ends:
            groups.append(" ".join(f"{prefix}{i:02d}" for i in range(first, last + 1)))
            first = last + 1
    return groups


def unit_pages(chapter, unit):
    # 同一章可有多个“专题_…”目录。传入完整目录名时只查选中的专题。
    folder = chapter / unit
    return folder.glob("*.md") if folder.is_dir() else chapter.glob(f"{unit}_*/*.md")


class LessonSourceTests(unittest.TestCase):
    def test_numbered_sections(self):
        for chapter in sorted(PART.glob("0[2-9]_*")):
            if not chapter.is_dir():
                continue
            found = lesson_listings(chapter)
            checked = 0
            for path in sorted((chapter / "examples").glob("*.m")):
                code = path.read_text(encoding="utf-8")
                parts = SECTION.split(code)
                for number, body in zip(parts[1::2], parts[2::2]):
                    checked += 1
                    with self.subTest(file=path.name, section=number):
                        key = statements(body, include_trials=chapter.name == "07_functions")
                        self.assertTrue(key, "编号清单没有可核对的语句")
                        self.assertTrue(found.get(key), "本章没有对应的完整 MATLAB 代码块")
            self.assertGreater(checked, 0, f"{chapter.name} 未找到分节脚本")

    def test_function_source_precedes_call(self):
        chapter = PART / "07_functions"
        found = lesson_listings(chapter)
        for script in (chapter / "examples").glob("*.m"):
            if script.name == "projects78.m":
                self.check_project_sources(script, found)
                continue
            parts = SECTION.split(script.read_text(encoding="utf-8"))
            for number, body in zip(parts[1::2], parts[2::2]):
                source = re.search(r"^% 文件 (\S+\.m)", body, re.M)
                self.assertIsNotNone(source, f"{script.name}【{number}】缺少主文件标记")
                with self.subTest(file=script.name, section=number, source=source[1]):
                    path = script.parent / source[1]
                    prior = found[statements(path.read_text(encoding="utf-8"))]
                    calls = found[statements(body, include_trials=True)]
                    self.assertTrue(any(page == lesson and before < at
                                        for page, before in prior for lesson, at in calls),
                                    "同页调用之前缺少主文件的实现")

    def test_source_line_ranges(self):
        # 单独置于清单前的来源行。正文中引用检查程序的行号只做人工核对。
        label = re.compile(
            r"\[(\w+\.m) 第 (\d+)～(\d+) 行\]\(\.\./examples/(\w+\.m)\)(?:【(\d+)】)?$", re.M
        )
        for lesson in PART.glob("0[2-9]_*/*/*.md"):
            text = lesson.read_text(encoding="utf-8")
            for ref in label.finditer(text):
                with self.subTest(page=lesson.name, label=ref[0]):
                    self.assertEqual(ref[1], ref[4])
                    path = lesson.parent.parent / "examples" / ref[4]
                    lines = path.read_text(encoding="utf-8").splitlines()
                    start, end = int(ref[2]), int(ref[3])
                    self.assertTrue(1 <= start <= end <= len(lines))
                    if ref[5]:
                        self.assertGreater(start, 1)
                        self.assertTrue(lines[start - 2].startswith(f"%% 【{ref[5]}】"),
                                        "来源行号与清单编号不一致")
                    block = LISTING.search(text, ref.end())
                    self.assertIsNotNone(block)
                    expected = statements("\n".join(lines[start - 1:end]))
                    self.assertEqual(expected, statements(block[1]))

    def test_record_examples(self):
        self.check_data_examples("9.1", "records91", "rec91", 19, 5)

    def test_table_examples(self):
        self.check_data_examples("9.2", "tables92", "tab92", 24, 6)

    def test_import_examples(self):
        self.check_data_examples("9.3", "imports93", "imp93", 22, 6)

    def test_sampling_times(self):
        self.check_data_examples("9.4", "timing94", "tm94", 25, 6)

    def test_sampling_line_numbers(self):
        self.check_data_line_numbers("9.4", "timing94.m", 25)

    def test_missing_data(self):
        self.check_data_examples("9.5", "missing95", "ms95", 27, 6)
        self.check_data_line_numbers("9.5", "missing95.m", 27)

    def test_labeled_answer_links(self):
        """题面、解答都存在时，普通锚点校验无法发现两者互指错误。"""
        pairs = 0
        for page in PART.rglob("*.md"):
            text = page.read_text(encoding="utf-8")
            for label, anchor in re.findall(r"\[查看 ([RDP]\d+\.\d+) 解答\]\(#([^)]+)\)", text):
                with self.subTest(page=page.name, label=label):
                    pairs += 1
                    self.assertTrue(unquote(anchor).endswith(f"_{label} 解答"))
                    back = re.search(rf"\[回到 {re.escape(label)}\]\(#([^)]+)\)", text)
                    self.assertIsNotNone(back)
                    target = unquote(back[1])
                    self.assertIn(f"_{label} ", target)
                    self.assertFalse(target.endswith(" 解答"))
        self.assertGreater(pairs, 0)

    def test_data_exports(self):
        self.check_data_examples("9.6", "exports96", "io96", 27, 6)
        self.check_data_line_numbers("9.6", "exports96.m", 27)
        base = PART / "09_data"
        page = next(base.glob("9.6_*/05_*.md")).read_text(encoding="utf-8")
        for name, lang in (("five96.m", "matlab"), ("frames96.csv", "text")):
            expected = (base / "examples" / name).read_text(encoding="utf-8").strip()
            self.assertIn(f"```{lang}\n{expected}\n```", page)

    def test_data_review(self):
        self.check_data_examples("章末", "review97", "d9r", 18, 6)
        self.check_data_line_numbers("章末", "review97.m", 18)
        chapter = PART / "09_data"
        for name, lang, pages in (
            ("codes97.csv", "text", ("02", "05")),
            ("probe97.csv", "text", ("03", "06")),
            ("pair97.m", "matlab", ("06",)),
        ):
            source = (chapter / "examples" / name).read_text(encoding="utf-8").removesuffix("\n")
            for number in pages:
                with self.subTest(file=name, page=number):
                    page = next(chapter.glob(f"章末_*/{number}_*.md"))
                    self.assertIn(f"```{lang}\n{source}\n```", page.read_text(encoding="utf-8"))

    def test_data_review_index(self):
        # 编程题的题面和解答有同名锚点，须同时核对文件、题号和标题。
        cases = (PART.parent / "index/CASES.md").read_text(encoding="utf-8")
        section = cases.split("### 第 9 章末练习\n", 1)[1].split("\n##", 1)[0]
        links = re.findall(r"\[([RDP]\d+ (?:题面|解答))\]\(([^)]+)\)", section)
        expected = []
        for number, role, groups in (
            ("02", "题面", "RD"), ("03", "题面", "P"),
            ("04", "解答", "R"), ("05", "解答", "D"), ("06", "解答", "P"),
        ):
            page = next(PART.glob(f"09_data/章末_*/{number}_*.md"))
            text = page.read_text(encoding="utf-8")
            for group in groups:
                for n in range(1, 5):
                    label = f"{group}{n}"
                    heading = re.search(rf"^##+ (.+?\\_{label} .+)$", text, re.M)
                    self.assertIsNotNone(heading, f"{page.name} 缺少 {label} 标题")
                    anchor = heading[1].replace(r"\_", "_")
                    target = f"../{page.relative_to(PART.parent).as_posix()}#{anchor}"
                    expected.append((f"{label} {role}", target))
        self.assertCountEqual([(label, unquote(url)) for label, url in links], expected)

    def test_math_input_routes(self):
        for name, count in (("values801", 10), ("symbols801", 6)):
            with self.subTest(route=name):
                self.check_data_examples("10.1", name, name, count, 5, chapter=FUNCTIONS)
                self.check_data_line_numbers("10.1", name + ".m", count, chapter=FUNCTIONS)

    def test_math_algebra_examples(self):
        self.check_math_listings("10.2", "algebra802", "hole802.m", "04")

    def test_math_precision_examples(self):
        self.check_math_listings("10.3", "precision803", "pairs803.m", "03")

    def test_math_equation_routes(self):
        routes = (("numeric804", "F", 11), ("symbolic804", "S", 8))
        self.check_math_routes(FUNCTIONS, "10.4", 8, routes)
        self.check_math_figure(FUNCTIONS, "10.4", "crossings804.m", "02", 13)

    def test_math_conversion_routes(self):
        routes = (("manual805", "F", 8), ("convert805", "S", 12))
        self.check_math_routes(FUNCTIONS, "10.5", 7, routes)
        self.check_math_figure(FUNCTIONS, "10.5", "pairing805.m", "02", 12)

    def test_math_representation_routes(self):
        routes = (("forms101", "N", 18), ("view101", "G", 6))
        self.check_math_routes(MODELS, "1.1", 8, routes)

    def test_math_representation_answers(self):
        tags = ("R1", "D1", "P1", "R2", "D2", "P2")
        self.check_math_answers("1.1", "表示函数的四种方法", "78", tags,
                                chapter=MODELS, case_section="第二篇 1.1")

    def test_math_representation_concept_links(self):
        targets = {"R1": (4, 3), "D1": (2, 1), "P1": (5, 1), "R2": (4, 1),
                   "D2": (6, 3), "P2": (6, 1)}
        self.check_math_concept_links(
            "1.1_表示函数的四种方法", "08", targets, chapter=MODELS)

    def test_math_modeling_routes(self):
        routes = (("models102", "N", 24), ("chart102", "G", 9))
        self.check_math_routes(MODELS, "1.2", 9, routes)

    def test_math_modeling_answers(self):
        tags = ("R1", "R2", "D1", "P1", "P2", "D2", "P3")
        self.check_math_answers("1.2", "数学模型：基本函数导引", "89", tags,
                                chapter=MODELS, case_section="第二篇 1.2")

    def test_math_modeling_concept_links(self):
        targets = {"R1": (7, 4), "R2": (4, 3), "D1": (5, 1), "P1": (2, 4),
                   "P2": (4, 3), "D2": (2, 2), "P3": (4, 5)}
        self.check_math_concept_links(
            "1.2_数学模型基本函数导引", "09", targets, chapter=MODELS)

    def test_math_transformation_routes(self):
        routes = (("transform103", "N", 28), ("graph103", "G", 8))
        self.check_math_routes(MODELS, "1.3", 9, routes)

    def test_math_transformation_answers(self):
        tags = ("R1", "P1", "D1", "D2", "P2", "R2", "P3", "R3", "P4")
        self.check_math_answers("1.3", "从基本函数衍生新的函数", "89", tags,
                                chapter=MODELS, case_section="第二篇 1.3")

    def test_math_transformation_concept_links(self):
        targets = {"R1": (3, 1), "P1": (3, 3), "D1": (4, 2), "D2": (6, 3),
                   "P2": (7, 1), "R2": (7, 3), "P3": (1, 3), "R3": (6, 2),
                   "P4": (2, 3)}
        self.check_math_concept_links(
            "1.3_从基本函数衍生新的函数", "09", targets, chapter=MODELS)

    def test_math_exponential_routes(self):
        routes = (("exponent104", "N", 30), ("graph104", "G", 8))
        self.check_math_routes(MODELS, "1.4", 9, routes)

    def test_math_exponential_answers(self):
        tags = ("D1", "R1", "P1", "P2", "D2", "R2", "P3", "P4", "R3")
        self.check_math_answers("1.4", "指数函数", "89", tags,
                                chapter=MODELS, case_section="第二篇 1.4")

    def test_math_exponential_concept_links(self):
        targets = {"D1": (2, 2), "R1": (2, 3), "P1": (2, 1), "P2": (4, 2),
                   "D2": (2, 2), "R2": (3, 2), "P3": (7, 2), "P4": (4, 3),
                   "R3": (2, 1)}
        self.check_math_concept_links(
            "1.4_指数函数", "09", targets, chapter=MODELS)

    def test_first_calculus_review_listings(self):
        routes = (("review101", "N", 20), ("graph1rev", "G", 5))
        self.check_math_routes(MODELS, "复习", 7, routes)

    def test_first_calculus_review_links(self):
        concepts = "C1 C2 C3 C4 C5 C6"
        judgments = "J1 J2 J3 J4 J5 J6"
        groups = (concepts, judgments, "E1 E2 E3 E4 E5 E6 E7",
                  concepts, judgments, "E1 E2 E3 E4", "E5 E6 E7")
        self.check_exercise_links("复习_函数与模型", "第1章复习", groups, 3,
                                  r"\[回查 1\.[1-5]\.\d+ .+?\]\(\.\./1\.")

    def test_calculus_problem_solving(self):
        routes = (("solve107", "N", 20), ("graph107", "G", 6))
        self.check_math_routes(MODELS, "专题", 8, routes)
        groups = ("A1 A2 A3 B1 B2 B3 C1 C2 C3", "A1 A2 A3", "B1 B2 B3", "C1 C2 C3")
        self.check_exercise_links("专题_解题的基本原则", "解题的基本原则", groups, 1,
                                  r"回查\[专题 [1-4]　.+?\]\(0[1-4]_", start=4)

    def check_exercise_links(self, dirname, heading, groups, question_count, backlink, start=0,
                             *, chapter=MODELS, summary_title=None):
        folder = chapter / dirname
        pages = sorted(folder.glob("*.md"))[start:]
        self.assertEqual(len(pages), len(groups))
        cases = (PART.parent / "index/CASES.md").read_text(encoding="utf-8")
        index = cases.split(f"## 第二篇 {heading}\n")[1].split("\n## ")[0]
        sections = {}
        # 题面和对应解答在页内的序号不一定相同，逐题核对实际锚点。
        for page in pages:
            text = page.read_text(encoding="utf-8")
            parts = re.split(r"^## ", text, flags=re.M)[1:]
            sections[page] = {}
            for pos, part in enumerate(parts, 1):
                title, _, body = part.partition("\n")
                title = title.replace(r"\_", "_")
                self.assertTrue(title.startswith(f"({pos})_"))
                if summary_title and page == pages[0] and pos == 1:
                    self.assertEqual(title, f"(1)_{summary_title}")
                    continue
                tag = title.split("_", 1)[1].split()[0]
                self.assertNotIn(tag, sections[page])
                sections[page][tag] = (title, body)
        for page, group in zip(pages, groups):
            tags = group.split()
            self.assertEqual(list(sections[page]), tags)
        for question in pages[:question_count]:
            for tag, (title, body) in sections[question].items():
                with self.subTest(tag=tag):
                    answers = [p for p in pages[question_count:] if tag in sections[p]]
                    self.assertEqual(len(answers), 1)
                    answer = answers[0]
                    heading, solution = sections[answer][tag]
                    self.assertEqual(title.split("_", 1)[1], heading.split("_", 1)[1])
                    for src, label, target, anchor, item in (
                        (body, f"查看 {tag} 解答", answer, heading, "解答"),
                        (solution, f"回到 {tag}", question, title, "题面"),
                    ):
                        link = f"{target.name}#{anchor}"
                        self.assertIn(f"[{label}]({link})", unquote(src))
                        route = f"../Part02/{chapter.name}/{folder.name}/{link}"
                        self.assertIn(f"[{tag} {item}]({route})", unquote(index))
                    self.assertRegex(solution, backlink)

    def test_math_inverse_routes(self):
        routes = (("inverse105", "N", 36), ("graph105", "G", 8))
        self.check_math_routes(MODELS, "1.5", 9, routes)

    def test_math_inverse_answers(self):
        tags = ("R1", "P1", "R2", "D1", "R3", "P2", "D2", "P3", "P4", "R4", "P5")
        self.check_math_answers("1.5", "反函数与对数函数", "89", tags,
                                chapter=MODELS, case_section="第二篇 1.5")

    def test_math_inverse_concept_links(self):
        targets = {"R1": (1, 2), "P1": (2, 2), "R2": (2, 3), "D1": (4, 2),
                   "R3": (5, 2), "P2": (4, 1), "D2": (4, 4), "P3": (5, 3),
                   "P4": (6, 1), "R4": (7, 3), "P5": (2, 1)}
        self.check_math_concept_links(
            "1.5_反函数与对数函数", "09", targets, chapter=MODELS)

    def test_math_domain_routes(self):
        routes = (("values901", "N", 17), ("curves901", "G", 7))
        self.check_math_routes(MODELS, "章末", 7, routes)

    def test_tangent_and_velocity(self):
        routes = (("tangent201", "N", 22), ("graph201", "G", 8))
        self.check_math_routes(LIMITS, "2.1", 8, routes)
        groups = ("T1 T2 T3 T4 T5 T6 T7 T8 T9", "T1 T2 T3", "T4 T5 T6", "T7 T8 T9")
        self.check_exercise_links(
            "2.1_切线问题与速度问题", "2.1 切线问题与速度问题", groups, 1,
            r"回查\[2\.1\.([1-4]) .+?\]\(0\1_", start=4, chapter=LIMITS,
            summary_title="怎样选点、算斜率和检查结果")

    def test_limit_tables_and_graphs(self):
        routes = (("approach202", "N", 46), ("graph202", "G", 29))
        self.check_math_routes(LIMITS, "2.2", 23, routes)
        questions = (10, 18, 28, 40, 51)
        solutions = (5, 10, 14, 18, 22, 28, 34, 40, 46, 51)
        groups = exercise_groups("L", questions, solutions)
        self.check_exercise_links(
            "2.2_函数的极限", "2.2 函数的极限", groups, len(questions),
            r"回查\[2\.2\.([1-7]) .+?\]\(0\1_", start=8, chapter=LIMITS)
        # 读图题的未解题面只放题图，图号须和对应解答的第一张图一致。
        folder = LIMITS / "2.2_函数的极限"
        page = next(folder.glob("09_*.md")).read_text(encoding="utf-8")
        for number in range(4, 11):
            tag = f"L{number:02d}"
            key = rf"^## \(\d+\)\\_{tag} "
            answer = next(folder.glob("14_*.md" if number <= 5 else "15_*.md"))
            for text in (page, answer.read_text(encoding="utf-8")):
                part = re.split(key, text, flags=re.M)[1].split("\n## ")[0]
                self.assertIn(f"](../assets/graph202_{number + 3:02d}.png)", part)
                if text == page:
                    self.assertNotIn("```matlab", part)

    def test_limit_laws_and_exercises(self):
        routes = (("laws203", "N", 41), ("graph203", "G", 18))
        self.check_math_routes(LIMITS, "2.3", 29, routes)
        questions = (10, 21, 34, 42, 54, 68)
        solutions = (2, 10, 18, 24, 30, 34, 36, 42, 48, 51, 54, 58, 63, 67, 68)
        groups = exercise_groups("K", questions, solutions)
        self.check_exercise_links(
            "2.3_利用极限运算法则求极限", "2.3 利用极限运算法则求极限", groups, len(questions),
            r"回查\[2\.3\.([1-7]) .+?\]\(0\1_", start=8, chapter=LIMITS)
        folder = LIMITS / "2.3_利用极限运算法则求极限"
        self.check_question_graph(folder, "K02", 9, 15, "graph203_07.png")
        self.check_question_graph(folder, "K68", 14, 29, "graph203_18.png")

    def test_strict_limit_exercises(self):
        routes = (("strict204", "N", 34), ("graph204", "G", 20))
        self.check_math_routes(LIMITS, "2.4", 24, routes)
        questions = (8, 14, 18, 32, 44)
        solutions = (4, 8, 12, 14, 18, 24, 28, 32, 35, 40, 44)
        groups = exercise_groups("D", questions, solutions)
        self.check_exercise_links(
            "2.4_极限的严格定义", "2.4 极限的严格定义", groups, len(questions),
            r"回查\[2\.4\.([1-8]) .+?\]\(0\1_", start=8, chapter=LIMITS)
        folder = LIMITS / "2.4_极限的严格定义"
        for number in range(1, 5):
            self.check_question_graph(folder, f"D{number:02d}", 9, 14, f"graph204_{number+7:02d}.png")

    def check_question_graph(self, folder, tag, question, answer, picture):
        for page in (question, answer):
            with self.subTest(tag=tag, page=page):
                text = next(folder.glob(f"{page:02d}_*.md")).read_text(encoding="utf-8")
                part = re.split(rf"^## \(\d+\)\\_{tag} ", text, flags=re.M)[1].split("\n## ")[0]
                images = re.findall(r"!\[[^\n]*?\]\(\.\./assets/([^)]+)\)", part)
                self.assertEqual(images[:1], [picture])
                if page == question:
                    self.assertNotIn("**清单 ", part)
                    self.assertNotIn("```text", part)
                    # 仅 2.4 的 D02 题面须保留待诊断的原程序，不能提前给出改法。
                    if folder.name.startswith("2.4_") and tag == "D02":
                        self.assertEqual(part.count("```matlab"), 1)
                        self.assertIn("keep = x>2-d & x<2;", part)
                    else:
                        self.assertNotIn("```matlab", part)

    def test_strict_limit_navigation(self):
        self.check_limit_navigation("2.4_极限的严格定义", "2.3_*/29_*.md", 24)

    def test_calculus_book_index(self):
        # 缺行或缺章名时，其余链接仍可通过链接检查。按已发布课文另核节号和页码。
        books = (PART.parent / "index/BOOKS.md").read_text(encoding="utf-8")
        rows = books.split("| 已有正课 |", 1)[1].split("\n\n", 1)[0].splitlines()[2:]
        sections = sorted(
            tuple(map(int, folder.name.split("_", 1)[0].split(".")))
            for folder in LIMITS.parent.glob("*/*")
            if re.match(r"\d+\.\d+_", folder.name) and any(folder.glob("01_*.md"))
        )
        self.assertTrue(sections)
        self.assertEqual(len(rows), len(sections))
        for (chapter, section), row in zip(sections, rows):
            unit = f"{chapter}.{section}"
            with self.subTest(unit=unit):
                cells = row.strip("|").split(" | ")
                self.assertEqual(len(cells), 4)
                self.assertTrue(cells[0].strip().startswith(f"[§{unit} "))
                self.assertIn(f"#{unit}_", cells[0])
                for pair in cells[1:3]:
                    self.assertRegex(pair, r"^\d+.* / \d+$")
                self.assertIn(f"/{unit}_", cells[3])

    def test_continuity_navigation(self):
        self.check_limit_navigation("2.5_连续性", "2.4_*/24_*.md", 33)

    def test_continuity_exercises(self):
        folder = LIMITS / "2.5_连续性"
        self.check_math_routes(LIMITS, "2.5", 33, (("continuous205", "N", 47), ("graph205", "G", 31)))
        questions = (12, 26, 38, 50, 58, 64, 76)
        solutions = (6, 12, 18, 22, 26, 30, 34, 38, 40, 45, 50, 54, 58, 60, 62, 69, 76)
        self.check_exercise_links(
            folder.name, "2.5 连续性", exercise_groups("J", questions, solutions), len(questions),
            r"回查\[2\.5\.([1-9]) .+?\]\(0\1_", start=9, chapter=LIMITS)
        for number in range(3, 7):
            self.check_question_graph(folder, f"J{number:02d}", 10, 17, f"graph205_{number+6:02d}.png")

    def test_continuity_formulas(self):
        self.check_limit_formulas(LIMITS / "2.5_连续性")

    def test_infinity_navigation(self):
        self.check_limit_navigation("2.6_无穷远处的极限与水平渐近线", "2.5_*/33_*.md", 36)

    def test_infinity_exercises(self):
        folder = LIMITS / "2.6_无穷远处的极限与水平渐近线"
        self.check_math_routes(LIMITS, "2.6", 36, (("infinity206", "N", 40), ("graph206", "G", 41)))
        questions = (10, 26, 42, 54, 64, 69, 81)
        solutions = (4, 10, 14, 20, 26, 32, 36, 42, 44, 46, 49, 52, 54, 59, 64, 67, 70, 74, 77, 81)
        self.check_exercise_links(
            folder.name, "2.6 无穷远处的极限与水平渐近线", exercise_groups("W", questions, solutions),
            len(questions), r"回查\[2\.6\.([1-9]) .+?\]\(0\1_", start=9, chapter=LIMITS)
        for number in (3, 4):
            self.check_question_graph(folder, f"W{number:02d}", 10, 17, f"graph206_{number+4:02d}.png")

    def test_barrow_listings_and_exercises(self):
        unit = "专题_早期求切线的方法"
        self.check_math_routes(LIMITS, "专题", 5, (("barrow", "N", 8), ("barrow_graph", "G", 3)))
        self.check_limit_formulas(LIMITS / unit)
        self.check_exercise_links(unit, "早期求切线的方法", ("T01 T02 T03",) * 2, 1,
                                  r"回查\[写作专题 [1-3]　.+?\]\(0[1-3]_", start=3, chapter=LIMITS)

    def test_barrow_reading_order(self):
        folder = LIMITS / "专题_早期求切线的方法"
        pages = sorted(folder.glob("*.md"))
        chapter = (LIMITS.parent / "P02_极限与导数.md").read_text(encoding="utf-8")
        section = chapter.split(r"## 写作专题\_早期求切线的方法" + "\n")[1].split("\n## ")[0]
        self.assertEqual(len(pages), 5)
        previous = next(LIMITS.glob("2.7_*/34_*.md"))
        for number, page in enumerate(pages, 1):
            with self.subTest(page=page.name):
                seq, title = page.stem.split("_", 1)
                self.assertEqual(seq, f"{number:02d}")
                text = page.read_text(encoding="utf-8")
                self.assertEqual(text.splitlines()[0], f"# 早期求切线的方法 {number}　{title}")
                path = page.relative_to(LIMITS.parent).as_posix()
                self.assertIn(f"[写作专题 {number}　{title}]({path})", section)
                for src, direction, dst in ((previous, "下一页", page), (page, "上一页", previous)):
                    path = dst.name if number > 1 else f"../{dst.parent.name}/{dst.name}"
                    links = re.findall(rf"{direction}\s*\[.+?\]\(([^)]+)\)", src.read_text(encoding="utf-8"))
                    self.assertEqual(links, [path, path])
            previous = page

    def test_derivative_function_reading_order(self):
        self.check_limit_navigation("2.8_导函数", "专题_早期求切线的方法/05_*.md", 55)

    def test_chapter_two_review_and_extra_reading_order(self):
        book = (LIMITS.parent / "P02_极限与导数.md").read_text(encoding="utf-8")
        pages = []
        for unit, count in (("复习", 48), ("附加题", 15)):
            group = sorted((LIMITS / f"{unit}_极限与导数").glob("*.md"))
            self.assertEqual(len(group), count)
            chapter = book.split(f"## 第2章{unit}\n")[1].split("\n## ")[0]
            for i, page in enumerate(group, 1):
                title = page.read_text(encoding="utf-8").splitlines()[0]
                prefix = f"# 第2章{unit} {i}　"
                self.assertTrue(title.startswith(prefix))
                topic = title[len(prefix):]
                self.assertEqual(page.name, f"{i:02d}_{topic.replace('　', '')}.md")
                relative = page.relative_to(LIMITS.parent).as_posix()
                self.assertIn(f"[{unit} {i}　{topic}]({relative})", chapter)
            pages.extend(group)
        previous = next(LIMITS.glob("2.8_*/55_*.md"))
        for page in [*pages, next(LIMITS.glob("章末_*/01_*.md"))]:
            for src, dst, label in ((previous, page, "下一页"), (page, previous, "上一页")):
                with self.subTest(source=src.name, direction=label):
                    route = dst.name if src.parent == dst.parent else f"../{dst.parent.name}/{dst.name}"
                    text = src.read_text(encoding="utf-8")
                    self.assertEqual(re.findall(rf"{label}\s*\[.+?\]\(([^)]+)\)", text), [route] * 2)
            previous = page

    def test_chapter_two_lab_lookup(self):
        chapter = (LIMITS.parent / "P02_极限与导数.md").read_text(encoding="utf-8")
        lessons = (PART.parent / "index/LESSONS.md").read_text(encoding="utf-8")
        pages = sorted(LIMITS.glob("章末_*/*.md"))
        self.assertEqual(len(pages), 7)
        for i, page in enumerate(pages, 1):
            title = page.read_text(encoding="utf-8").splitlines()[0].removeprefix("# ")
            self.assertTrue(title.startswith(f"第2章实验 {i}　"))
            relative = page.relative_to(LIMITS.parent).as_posix()
            self.assertIn(f"[{title}]({relative})", chapter)
            self.assertIn(f"[{title}](../Part02/{relative})", lessons)
            if i == 2:
                self.assertIn("相邻差分 diff", title)
            if i == 4:
                self.assertIn("符号选读", title)

    def test_chapter_two_extra_exercises(self):
        folder = LIMITS / "附加题_极限与导数"
        self.check_math_routes(LIMITS, "附加题", 15, (("extra2", "N", 15), ("graph2ex", "G", 8)))
        self.check_limit_formulas(folder)
        groups = exercise_groups("X", (4, 7, 11, 14), (2, 4, 5, 6, 7, 9, 10, 11, 13, 14))
        self.check_exercise_links(folder.name, "第2章附加题", groups, 4,
                                  r"回查\[2\.[1-8]\.\d+ .+?\]\(\.\./2\.", start=1, chapter=LIMITS)

    def test_derivative_rules_exercises(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.1_多项式与指数函数的导数"
        self.check_math_routes(chapter, "3.1", 45, (("rules301", "N", 49), ("graph301", "G", 28)))
        self.check_limit_formulas(folder)
        questions = (8, 18, 26, 36, 42, 48, 54, 58, 65, 68, 74, 78, 86, 91)
        answers = (8, 14, 18, 24, 30, 36, 40, 44, 46, 48, 52, 54, 58, 63, 66, 68, 74,
                   76, 78, 84, 87, 89, 91)
        self.check_exercise_links(folder.name, "3.1 多项式与指数函数的导数",
                                  exercise_groups("R", questions, answers), len(questions),
                                  r"回查\[3\.1\.[1-7] .+?\]\(0[1-7]_", start=8, chapter=chapter)

    def test_product_and_quotient_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.2_函数积与商的求导法则"
        routes = (("product302", "N", 54), ("graph302", "G", 5), ("graph302b", "B", 6))
        self.check_math_routes(chapter, folder.name, 32, routes)
        self.check_limit_formulas(folder)
        ends = (7, 16, 22, 30, 34, 38, 42, 46, 50, 54, 58, 62, 66)
        self.check_exercise_links(folder.name, "3.2 函数积与商的求导法则",
                                  exercise_groups("K", ends, ends), len(ends),
                                  r"回查\[3\.2\.[1-5] .+?\]\(0[1-5]_", start=6, chapter=chapter)

    def test_product_shared_examples(self):
        # 题解合用一个清单时，跳转既要指对题号，又要确实能读到对应清单。
        chapter = PART.parent / "Part02" / "03_derivatives"
        ends = (2, 4, 7, 10, 12, 14, 16, 19, 22, 26, 28, 30, 32, 34)
        checked = []
        for page in sorted(chapter.glob("3.2_*/2[0-4]_*.md")):
            parts = re.split(r"^## ", page.read_text(encoding="utf-8"), flags=re.M)[1:]
            headers = [p.splitlines()[0].replace(r"\_", "_") for p in parts]
            for header, body in zip(headers, parts):
                n = int(header.split("_K")[1][:2])
                checked.append(n)
                i = next(i for i, end in enumerate(ends) if end >= n)
                label = f"N{i + 15:02d}"
                if n == ends[i]:
                    self.assertIn(f"**清单 {label}　", body)
                else:
                    tag = f"K{ends[i]:02d}"
                    anchor = next(h for h in headers if f"_{tag} " in h)
                    self.assertIn(f"[对照 {tag} 中的清单 {label}](#{anchor})", unquote(body))
        self.assertEqual(checked, list(range(1, 35)))

    def test_product_result_columns(self):
        # 回显的空白是数据的一部分。不同宽度的数值和负号不能挤偏下一列。
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "product302.txt"
        blocks = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        for number in (43, 44, 49, 51, 54):
            with self.subTest(number=number):
                lines = blocks[number].rstrip().splitlines()
                stops = [[m.end() for m in re.finditer(r"\S+", line)] for line in lines]
                self.assertGreater(len(stops), 2)
                for row in stops[1:]:
                    self.assertEqual(row, stops[0])
        self.assertIn("K03 x=0 y=8 dy=-4\nK03 x=2 y=0 dy=8", blocks[16])
        self.assertIn("(f/g)' = -10.000000", blocks[35])
        self.assertIn("deltaP (linear I) = -0.00306 W", blocks[48])

    def test_product_and_quotient_navigation(self):
        self.check_derivative_navigation("3.2_函数积与商的求导法则", 32, "专题_设计过山车/05_*.md")

    def test_trig_navigation(self):
        self.check_derivative_navigation("3.3_三角函数的导数", 39, "3.2_*/32_*.md")

    def check_derivative_navigation(self, unit, count, previous_page):
        chapter = PART.parent / "Part02" / "03_derivatives"
        number, topic = unit.split("_", 1)
        section = (chapter.parent / "P03_求导法则.md").read_text(encoding="utf-8")
        section = section.split(rf"## {number}\_{topic}" + "\n")[1].split("\n## ")[0]
        lessons = (PART.parent / "index/LESSONS.md").read_text(encoding="utf-8")
        previous = next(chapter.glob(previous_page))
        pages = sorted((chapter / unit).glob("*.md"))
        self.assertEqual(len(pages), count)
        for i, page in enumerate(pages, 1):
            with self.subTest(page=page.name):
                title = page.stem.split("_", 1)[1].replace("_", "　")
                self.assertTrue(page.name.startswith(f"{i:02d}_"))
                self.assertEqual(page.read_text(encoding="utf-8").splitlines()[0], rf"# {number}.{i}\_{title}")
                label = f"[{number}.{i} {title}]"
                self.assertEqual(section.count(f"{label}({page.relative_to(chapter.parent).as_posix()})"), 1)
                self.assertEqual(lessons.count(f"{label}(../{page.relative_to(PART.parent).as_posix()})"), 1)
                for src, label, dst in ((previous, "下一页", page), (page, "上一页", previous)):
                    link = dst.name if i > 1 else f"../{dst.parent.name}/{dst.name}"
                    links = re.findall(rf"{label}\s*\[.+?\]\(([^)]+)\)", src.read_text(encoding="utf-8"))
                    self.assertEqual(links, [link, link])
            previous = page

    def test_trig_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.3_三角函数的导数"
        routes = (("trig303", "N", 18), ("trig303a", "A", 21), ("trig303b", "B", 28),
                  ("graph303", "G", 6), ("graph303a", "GA", 4), ("graph303b", "GB", 7))
        # GB01、GB05、GB06 是读题用图，先于解答中其余四图出现。
        self.check_math_routes(chapter, folder.name, 39, routes,
                               page_order={"graph303b": (1, 5, 6, 2, 3, 4, 7)})
        self.check_limit_formulas(folder)
        ends = (4, 12, 18, 22, 26, 30, 34, 38, 40, 44, 48, 52, 56, 60, 64, 68)
        self.check_exercise_links(folder.name, "3.3 三角函数的导数",
                                  exercise_groups("S", ends, ends), len(ends),
                                  r"回查\[3\.3\.([1-6]) .+?\]\(0\1_", start=7, chapter=chapter)

    def test_trig_programming_links(self):
        self.check_programming_links("3.3_*/07_*.md")

    def test_chain_programming_links(self):
        self.check_programming_links("3.4_*/08_*.md")

    def check_programming_links(self, pattern):
        # T1、T2 在不同节中重复使用，解答次序也可能与题面相反。
        chapter = PART.parent / "Part02" / "03_derivatives"
        page = next(chapter.glob(pattern))
        sections = re.split(r"^## ", unquote(page.read_text(encoding="utf-8")), flags=re.M)[1:]
        cases = unquote((PART.parent / "index/CASES.md").read_text(encoding="utf-8"))
        for tag in ("T1", "T2"):
            question = next(s for s in sections if f"_{tag} 编程练习" in s.splitlines()[0])
            answer = next(s for s in sections if f"_{tag} 解答" in s.splitlines()[0])
            for body, dest, label, item in ((question, answer, f"查看 {tag} 解答", "解答"),
                                            (answer, question, f"返回 {tag} 题面", "题面")):
                title = dest.splitlines()[0].replace(r"\_", "_")
                self.assertIn(f"[{label}](#{title})", body)
                path = page.relative_to(PART.parent).as_posix()
                self.assertIn(f"[{tag} {item}](../{path}#{title})", cases)

    def test_trig_exercise_listings(self):
        # A 的若干清单供相邻多题共用。GB 的示意图有些要在题面看到，有些在解答中核验。
        folder = PART.parent / "Part02" / "03_derivatives" / "3.3_三角函数的导数"
        a_ends = (2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 25, 26, 28, 30, 35, 36, 37, 38, 39, 40)
        expected = defaultdict(list)
        for prefix, items in (("A", a_ends), ("GA", range(31, 35)), ("B", range(41, 69)),
                              ("GB", (41, 42, 44, 64, 66, 67, 68))):
            for number, item in enumerate(items, 1):
                kind = "练习" if prefix == "GB" and item in (41, 66, 67) else "解答"
                expected[kind, item].append(f"{prefix}{number:02d}")
        for kind in ("练习", "解答"):
            checked = []
            for page in sorted(folder.glob(f"*_{kind}_*.md")):
                parts = re.split(r"^## ", page.read_text(encoding="utf-8"), flags=re.M)[1:]
                headers = [part.splitlines()[0].replace(r"\_", "_") for part in parts]
                for header, part in zip(headers, parts):
                    item = int(header.split("_S")[1][:2])
                    checked.append(item)
                    with self.subTest(kind=kind, item=item):
                        actual = re.findall(r"^\*\*清单 ([A-Z]+\d+)\s", part, re.M)
                        self.assertCountEqual(actual, expected[kind, item])
                        if kind == "解答" and item <= 30 and item not in a_ends:
                            owner = next(end for end in a_ends if end >= item)
                            tag = f"S{owner:02d}"
                            label, = expected[kind, owner]
                            anchor = next(h for h in headers if f"_{tag} " in h)
                            self.assertIn(f"[对照 {tag} 中的清单 {label}](#{anchor})", unquote(part))
            self.assertEqual(checked, list(range(1, 69)))

    def test_trig_results(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"

        def rows(name, number):
            text = (assets / name).read_text(encoding="utf-8")
            block = re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)[number]
            return [line.split() for line in block.strip().splitlines()[1:]]

        # 同一转角，先按度数再按弧度求斜率。禁点不能用极大的有限值代替。
        self.assertEqual(rows("trig303.txt", 2)[2], ["0.01", "0.0151150", "0.8660254"])
        self.assertEqual(rows("trig303.txt", 6)[2], ["0.50", "0", "NaN"])
        self.assertEqual([row[1] for row in rows("trig303.txt", 7)], ["0", "1", "1", "0", "0"])
        self.assertEqual(rows("trig303.txt", 10)[-1], ["2027", "3", "4", "0.500"])
        # 直接相减会丢失余弦差。根式商的两侧保留不同符号。
        self.assertEqual(rows("trig303.txt", 12)[-1], ["1e-12", "0.00e+00", "-5.00e-13"])
        self.assertEqual(rows("trig303.txt", 16)[-1], ["minus", "0.5:", "0.00e+00", "1.11e-16"])
        # t=1 时，余弦值的平方与输入平方的余弦可以直接区分。
        self.assertEqual(rows("trig303a.txt", 6)[-1], ["values", "0.58385", "1.08060"])
        # 原式、先提公因子和半角式在同一个非零输入上读数不同。
        self.assertEqual(rows("trig303b.txt", 9)[2], ["1e-08", "3.31e-08", "4.44e-08", "4e-08"])
        left, right = rows("trig303b.txt", 28)[1:3]
        self.assertEqual(left, ["-1e-09", "NaN", "1.0606602"])
        self.assertEqual(right, ["1e-09", "NaN", "-1.0606602"])

    def test_chain_navigation(self):
        self.check_derivative_navigation("3.4_链式法则", 58, "3.3_*/39_*.md")

    def test_chain_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.4_链式法则"
        routes = (("chain304", "N", 21), ("graph304", "G", 5), ("chain304a", "A", 26),
                  ("chain304b", "B", 21), ("graph304b", "GB", 7),
                  ("chain304c", "D", 22), ("graph304c", "GC", 6))
        self.check_math_routes(chapter, folder.name, 58, routes)
        self.check_limit_formulas(folder)
        ends = (6, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 60, 64,
                68, 73, 76, 80, 84, 88, 91, 94, 98, 102)
        self.check_exercise_links(folder.name, "3.4 链式法则",
                                  exercise_groups("C", ends, ends), len(ends),
                                  r"回查\[3\.4\.([1-7]) .+?\]\(0\1_", start=8, chapter=chapter)

    def test_chain_exercise_listings(self):
        # C01～52 相邻两题共用清单，C98 的两幅图须同时保留。
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.4_链式法则"
        expected = defaultdict(list)
        for prefix, items in (("A", range(2, 53, 2)),
                              ("B", (*range(53, 61), *range(65, 71), *range(74, 81))),
                              ("GB", (61, 62, 63, 64, 71, 72, 73)),
                              ("D", range(81, 103)), ("GC", (89, 90, 94, 98, 98, 99))):
            for number, item in enumerate(items, 1):
                expected[item].append(f"{prefix}{number:02d}")
        checked = []
        for page in sorted(folder.glob("*_解答_*.md")):
            parts = re.split(r"^## ", page.read_text(encoding="utf-8"), flags=re.M)[1:]
            headers = [part.splitlines()[0].replace(r"\_", "_") for part in parts]
            for header, part in zip(headers, parts):
                item = int(header.split("_C")[1].split()[0])
                checked.append(item)
                with self.subTest(item=item):
                    actual = re.findall(r"^\*\*清单 ([A-Z]+\d+)\s", part, re.M)
                    self.assertCountEqual(actual, expected[item])
                    if item <= 52 and item % 2:
                        tag = f"C{item + 1:02d}"
                        label, = expected[item + 1]
                        anchor = next(h for h in headers if f"_{tag} " in h)
                        self.assertIn(f"[对照 {tag} 中的清单 {label}](#{anchor})", unquote(part))
        self.assertEqual(checked, list(range(1, 103)))

        # C71～73 据图作答。题面必须能直接看见解答所用的那一幅图。
        page = next(folder.glob("25_*.md")).read_text(encoding="utf-8")
        for item in (71, 72, 73):
            part = next(p for p in re.split(r"^## ", page, flags=re.M)[1:]
                        if f"_C{item} " in p.splitlines()[0])
            self.assertRegex(part, rf"!\[.+?\]\(\.\./assets/graph304b_{item - 66:02d}\.png\)")

    def test_chain_results(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"

        def rows(name, number):
            text = (assets / name).read_text(encoding="utf-8")
            block = re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)[number]
            return [line.split() for line in block.strip().splitlines()]

        # 漏掉角频率在 t = 0 时碰巧通过，换到平衡位置才暴露。再核对数组形状。
        self.assertEqual(rows("chain304.txt", 2)[2], ["0.52", "-6.000", "-18.000", "-18.000"])
        shapes = [row[1:] for row in rows("chain304.txt", 5)[:3]]
        self.assertEqual(shapes, [["1", "x", "3"], ["1", "x", "1"], ["3", "x", "3"]])
        # 不能除以内层增量，仍可按总增量求差商。
        row = rows("chain304.txt", 18)[1]
        self.assertEqual(row[1:3], ["0.0000", "NaN"])
        self.assertEqual(float(row[3]), 0)
        self.assertEqual(rows("chain304.txt", 20)[-1], ["0.001", "-1", "1", "-0.001", "0.001"])
        self.assertEqual([r[-2:] for r in rows("chain304.txt", 21)[1:]],
                         [["6.00", "6.00"], ["-6.00", "-6.00"]])
        self.assertEqual(rows("chain304b.txt", 11)[1:], [["chain", "=", "-21"], ["same", "x", "=", "-15"]])
        self.assertEqual(rows("chain304c.txt", 22)[-1], ["1.0", "-3.366", "1.081", "-2.285", "-2.285"])

    def test_ride_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "专题_设计过山车"
        self.check_math_routes(chapter, folder.name, 5, (("ride", "N", 10), ("ride_graph", "G", 3)))
        self.check_limit_formulas(folder)
        lesson = next(folder.glob("02_*.md")).read_text(encoding="utf-8")
        helper = (chapter / "examples/ride_system.m").read_text(encoding="utf-8")
        self.assertIn(f"```matlab\n{helper}```", lesson)
        self.check_exercise_links(folder.name, "设计过山车", ("S01 S02 S03",) * 2, 1,
                                  r"回查\[应用专题 [1-3]　.+?\]\(0[1-3]_", start=3, chapter=chapter)

    def test_ride_navigation(self):
        self.check_topic_navigation("应用专题", "设计过山车", 5, "3.1_*/45_*.md")

    def test_pilot_navigation(self):
        self.check_topic_navigation("应用专题", "飞行员应该从哪里开始下降", 6, "3.4_*/58_*.md")

    def test_family_navigation(self):
        self.check_topic_navigation("探索专题", "隐式曲线族", 6, "3.5_*/37_*.md")

    def test_mix_navigation(self):
        self.check_topic_navigation("应用专题", "手术中控制红细胞流失", 6, "3.8_*/20_*.md")

    def check_topic_navigation(self, kind, topic, count, previous_page):
        chapter = PART.parent / "Part02" / "03_derivatives"
        contents = (chapter.parent / "P03_求导法则.md").read_text(encoding="utf-8")
        section = contents.split(rf"## {kind}\_{topic}" + "\n")[1].split("\n## ")[0]
        lessons = (PART.parent / "index/LESSONS.md").read_text(encoding="utf-8")
        previous = next(chapter.glob(previous_page))
        pages = sorted((chapter / f"专题_{topic}").glob("*.md"))
        self.assertEqual(len(pages), count)
        for k, page in enumerate(pages, 1):
            with self.subTest(page=page.name):
                seq, title = page.stem.split("_", 1)
                self.assertEqual(seq, f"{k:02d}")
                self.assertEqual(page.read_text(encoding="utf-8").splitlines()[0], f"# {topic} {k}　{title}")
                label = f"[{kind} {k}　{title}]"
                self.assertEqual(section.count(f"{label}({page.relative_to(chapter.parent).as_posix()})"), 1)
                self.assertEqual(lessons.count(f"{label}(../{page.relative_to(PART.parent).as_posix()})"), 1)
                for src, label, dst in ((previous, "下一页", page), (page, "上一页", previous)):
                    link = dst.name if k > 1 else f"../{dst.parent.name}/{dst.name}"
                    links = re.findall(rf"{label}\s*\[.+?\]\(([^)]+)\)", src.read_text(encoding="utf-8"))
                    self.assertEqual(links, [link, link])
            previous = page

    def test_pilot_examples(self):
        self.check_topic_examples(
            "应用专题", "飞行员应该从哪里开始下降", "按给定量选择算法",
            (("pilot304", "N", 11), ("pilotgraph304", "G", 3)),
            lessons=("N01 N02", "N03 N04", "N05 N06 N07", "N08 G01 G02"),
            answers=((2, "N09"), (3, "N10 G03"), (2, "N11")),
        )

    def test_family_examples(self):
        self.check_topic_examples(
            "探索专题", "隐式曲线族", "从图形猜想到代数检验",
            (("family305", "N", 12), ("familygraph305", "G", 9)),
            lessons=("N01 G01 G02", "N02 N03 N04 N05 N06 G03 G04", "N07 N08 G05", "N09 N10 G06"),
            answers=((2, "N11 G07"), (3, "N12 G08 G09")),
        )

    def test_mix_examples(self):
        self.check_topic_examples(
            "应用专题", "手术中控制红细胞流失", "按已知量选择算法",
            (("mix308", "N", 13), ("mixgraph308", "G", 3)),
            lessons=("N01 N02", "N03 N04 G01 N05", "N06 N07 N08 G02", "N09 N10 G03"),
            answers=((2, "N11"), (3, "N12"), (4, "N13")),
        )

    def check_topic_examples(self, kind, topic, summary, routes, *, lessons, answers):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / f"专题_{topic}"
        self.check_math_routes(chapter, folder.name, len(lessons) + 2, routes)
        self.check_limit_formulas(folder)
        # 题面排在小结之后，解答页从 (1) 开始。按实有小标题核对两个方向。
        tags = " ".join(f"T{k}" for k in range(1, len(answers) + 1))
        self.check_exercise_links(folder.name, topic, (tags, tags), 1,
                                  rf"回查\[{kind} (\d+)　.+?\]\(0\1_", start=len(lessons),
                                  chapter=chapter, summary_title=summary)
        pages = sorted(folder.glob("*.md"))
        text = [p.read_text(encoding="utf-8") for p in pages]
        for page, labels in zip(text[:-1], (*lessons, ""), strict=True):
            self.assertCountEqual(re.findall(r"^\*\*清单 ([NG]\d+)\s", page, re.M), labels.split())
        parts = re.split(r"^## ", text[-1], flags=re.M)[1:]
        for answer, (number, labels) in zip(parts, answers, strict=True):
            with self.subTest(item=answer.splitlines()[0]):
                self.assertCountEqual(re.findall(r"^\*\*清单 ([NG]\d+)\s", answer, re.M), labels.split())
                lesson = pages[number - 1]
                title = lesson.stem.split("_", 1)[1]
                self.assertIn(f"回查[{kind} {number}　{title}]({lesson.name})", answer)

    def test_approximation_navigation(self):
        self.check_topic_navigation("探索专题", "多项式近似", 8, "3.10_*/37_*.md")

    def test_approximation_examples(self):
        self.check_topic_examples(
            "探索专题", "多项式近似", "从手里的数据选择写法",
            (("approx310", "N", 16), ("approxgraph310", "G", 4)),
            lessons=("N01 N02 G01", "G02 N03 N04", "N05 N06", "N07 N08 G03",
                     "N09 N10", "N11 G04 N12 N13"),
            answers=((3, "N14 N15"), (6, "N16")),
        )

    def test_approximation_results(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"
        log = (assets / "approx310.txt").read_text(encoding="utf-8")
        sections = re.split(r"^【\d+】[^\n]*\n", log, flags=re.M)

        def rows(k):
            return [list(map(float, s.split())) for s in sections[k].strip().splitlines()[1:]]

        def error(x):
            return math.cos(x) - 1 + x*x/2

        # 按原式检查两侧边界。真根的末位可能已经舍入，改在两边各取一点。
        roots = [x for x, residual in rows(3)]
        self.assertLess(roots[0], 0)
        self.assertGreater(roots[1], 0)
        for r in roots:
            self.assertAlmostEqual(error(r), .1, delta=2e-10)
            self.assertLess(error(abs(r)-1e-6), .1)
            self.assertGreater(error(abs(r)+1e-6), .1)
        self.assertEqual([row[0] for row in rows(4)], [127, 128])
        for i, x, e in rows(4):
            self.assertAlmostEqual(x, (i-1)*.01)
            self.assertAlmostEqual(e, error(x), delta=5.1e-8)
        self.assertLess(rows(4)[0][1], roots[1])
        self.assertGreater(rows(4)[1][1], roots[1])

        # 先转后减与先减后转仅在负偏移处不同。
        mixed = sections[6].strip().splitlines()
        self.assertEqual(list(map(int, mixed[1].split())), [-1, 0, -3, -27, 3])
        self.assertEqual(mixed[-2:], ["raw cast only: 0", "mixed offset: 0"])
        for code, z, u, late in rows(15):
            self.assertEqual(z, code-100)
            self.assertAlmostEqual(u, 1.5+.02*z-.001*z*z)
            self.assertAlmostEqual(late, 1.5 if z < 0 else u)
        self.assertEqual(len(set(rows(10)[1][1:])), 1)
        self.assertEqual(len(set(rows(10)[2][1:])), 3)

        # 直接按数学求和，分别核对两种采样范围和没有超限时的标记。
        for section, limit, stop, target, orders in (
            (12, None, 20, math.cos, [2, 4, 6, 8]),
            (13, .01, 8, math.cos, [2, 4, 6, 8]),
            (16, .001, 4, math.sin, [3, 5]),
        ):
            for n, row in zip(orders, rows(section), strict=True):
                self.assertEqual(row[0], n)
                samples = [j/4 for j in range(stop+1)]
                errors = []
                for x in samples:
                    y = sum((-1)**(k//2)*x**k/math.factorial(k) for k in range(n % 2, n+1, 2))
                    errors.append(abs(y-target(x)))
                if section != 13:
                    self.assertAlmostEqual(row[1], max(errors), places=8 if section == 16 else 6)
                if limit is None:
                    self.assertEqual(row[-1], samples[errors.index(max(errors))])
                else:
                    hits = [x for x, e in zip(samples, errors) if e > limit]
                    if hits:
                        self.assertEqual(row[-1], hits[0])
                    else:
                        self.assertTrue(math.isnan(row[-1]))

    def test_mix_results(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"

        def blocks(name):
            text = (assets / name).read_text(encoding="utf-8")
            return [block.strip().splitlines() for block in re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)]

        numbers = blocks("mix308.txt")
        plots = blocks("mixgraph308.txt")
        # 先快后慢与匀速的列序在图、表中相反。中途有别，终点一致。
        end = 2.25 * math.exp(-0.5)
        self.assertAlmostEqual(float(numbers[3][2].split()[2]), end, places=8)
        for row, line in zip(numbers[4][2:], plots[1], strict=True):
            hour, volume, fast, even = map(float, row.split())
            self.assertEqual(line.split()[0], str(int(hour)))
            self.assertAlmostEqual(fast, 2.25 * math.exp(-volume / 5), places=5)
            self.assertAlmostEqual(even, 2.25 * math.exp(-hour / 8), places=5)
            self.assertAlmostEqual(float(line.split()[2]), even, delta=5e-6)
            self.assertAlmostEqual(float(line.split()[4]), fast, delta=5e-6)
        # 由终点 1.25 L 反推起点。显示为 0.250 的两行跨过了界限。
        held = 2.25 - 1.25 * math.exp(0.5)
        for line in (numbers[6][1], plots[2][0]):
            self.assertAlmostEqual(float(line.split()[2]), held / 0.45, places=9)
        rows = [r.split() for r in numbers[8][1:]]
        self.assertEqual([(r[1], r[3]) for r in rows], [("0.250", "1"), ("0.250", "0")])
        for x, _, h, ok in rows:
            self.assertEqual(float(x) <= held / 0.45, bool(int(ok)))
            self.assertAlmostEqual(float(h), end / 5 * (1 - float(x) / 5), places=8)
        # 预留部分仍在总量内，独立累计的误差随分段加密而减小。
        saving = held + 1.25 - end
        self.assertAlmostEqual(float(numbers[9][3].split()[2]), saving, places=8)
        self.assertAlmostEqual(float(plots[3][1].split()[2]), saving, places=6)
        self.assertEqual(list(map(float, plots[3][0].split()[2:5])),
                         [round(end, 6), round(held + 1.25, 6), 1.25])
        errors = [abs(float(row.split()[1]) + held + 1.25 - 2.25) for row in numbers[10][1:]]
        self.assertGreater(errors[0], errors[1])
        self.assertGreater(errors[1], errors[2])
        self.assertLess(errors[2], 3e-8)

        # T1 每行同时检查时间、累计量及两列余量。T2 区分最大值为零和无解。
        for row, expected in zip(numbers[11][1:], [(0, 0, 0), (1, 0.5, 1), (2, 2, 2)], strict=True):
            hour, a, b, first, second = map(float, row.split())
            self.assertEqual((hour, a, b), expected)
            self.assertAlmostEqual(first, 5 * math.exp(-a / 10), places=4)
            self.assertAlmostEqual(second, 5 * math.exp(-b / 10), places=4)
        limits = (0.35, 0.5 * math.exp(-0.2), 0.42)
        for row, low in zip(numbers[12][1:], limits, strict=True):
            shown, ok, cap, back = map(float, row.split())
            self.assertAlmostEqual(shown, low, places=5)
            self.assertEqual(ok, low <= limits[1])
            if ok:
                self.assertAlmostEqual(cap, 10 * (1 - low / limits[1]), places=5)
                self.assertAlmostEqual(back, low, places=5)
            else:
                self.assertTrue(math.isnan(cap) and math.isnan(back))
        # T3 分两批各排掉当时余量的十分之一，不能按连续流出计算。
        for row, reserve in zip(numbers[13][3:], (0, 2), strict=True):
            x, held, left, lost, error = map(float, row.split())
            self.assertEqual((x, held), (reserve, reserve / 2))
            self.assertAlmostEqual(left, (5 - held) * 0.9**2)
            self.assertAlmostEqual(lost, 5 - held - left)
            self.assertAlmostEqual(error, 0)

    def test_pilot_results(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"

        def blocks(name):
            text = (assets / name).read_text(encoding="utf-8")
            return [block.strip().splitlines() for block in re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)]

        numbers = blocks("pilot304.txt")
        plots = blocks("pilotgraph304.txt")
        # 按时间读表，剩余距离从大到小，竖直速度向下，两个端点的加速度异号。
        rows = [list(map(float, row.split())) for row in numbers[3][1:]]
        self.assertEqual(rows[::2], [[0, 60, 0, -1296], [5, 30, -54, 0], [10, 0, 0, 1296]])
        self.assertEqual([float(row.split()[-1]) for row in plots[2][1:]], [-1385, 0, 1385])
        # 两套单位的连续下界一致。保留两位小数会低于下界，须用候选距离回算。
        limit = float(numbers[5][0].split()[2])
        self.assertAlmostEqual(limit, 480 * (6 * 11 / 1385) ** 0.5, places=8)
        self.assertAlmostEqual(float(numbers[6][-1].split()[2]), limit, places=6)
        candidates = [list(map(float, line.split())) for line in numbers[5][2:]]
        self.assertEqual(candidates, [[104, 1405.917, 0], [104.78, 1385.063, 0], [105, 1379.265, 1]])
        # T1 的两次通过，T2 的临界等号，T3 的内点漏判。
        self.assertEqual([float(row.split()[-1]) for row in numbers[9][1:]], [0, 36])
        self.assertEqual([row.split() for row in numbers[10] if row.split()[-1] == "1"],
                         [["60:", "864", "1200", "1", "1", "1", "1"]])
        self.assertIn("L = 60 km    peaks = 864, 1200 km/h^2", plots[3])
        self.assertEqual([float(row.split()[-1]) for row in numbers[11][:3]], [-1012.5, 0, 1012.5])
        self.assertEqual(numbers[11][3:], ["inner 1  full 0", "peak = 2025.0"])

    def test_family_intervals(self):
        # 直接读课文中的十个分点，以有理数验算每一端，避免用浮点扫描代替根数证明。
        folder = PART.parent / "Part02" / "03_derivatives" / "专题_隐式曲线族"
        text = next(folder.glob("02_*.md")).read_text(encoding="utf-8")
        rows = re.findall(r"^\| \$\(([-.\d]+),([-.\d]+)\)\$ \| ([正负]) \| ([正负]) \|$", text, re.M)
        self.assertEqual(len(rows), 9)
        previous = None
        for left, right, a, b in rows:
            lo, hi = Fraction(left), Fraction(right)
            if previous is not None:
                self.assertEqual(previous, lo)
            self.assertLess(lo, hi)
            self.assertNotEqual(a, b)
            for y, sign in [(lo, a), (hi, b)]:
                g = (y + 1)**2 * (y + 9)
                value = (y*y - 16*g)**2 - 4*g**3
                self.assertGreater(value if sign == "正" else -value, 0)
            previous = hi

    def test_family_directions(self):
        # 插入绘图清单后，检查读者按正文指引实际选到的脚本节号。
        folder = PART.parent / "Part02" / "03_derivatives" / "专题_隐式曲线族"
        for page in folder.glob("*.md"):
            text = page.read_text(encoding="utf-8")
            for ref in re.finditer(r"^[^*\n\[][^\n]*【\d\d】[^\n]*", text, re.M):
                lead = ref.group()
                following = re.search(r"^\*\*清单 ([NG]\d\d)", text[ref.end():], re.M)
                self.assertIsNotNone(following, page.name)
                label = following.group(1)
                with self.subTest(page=page.name, label=label):
                    self.assertIn(f"【{label[1:]}】", lead)
                    if "familygraph305.m" in lead:
                        self.assertEqual(label[0], "G")
                    if "family305.m" in lead:
                        self.assertEqual(label[0], "N")

    def test_family_results(self):
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "family305.txt"
        sections = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        blocks = [s.strip().splitlines() for s in sections]
        self.assertEqual([int(row.split()[1]) for row in blocks[2][1:]], [5, 7, 9])
        # N04 给出第 1～4、9 点，N05 补第 5～8 点。按编号还原，再逐行验两列坐标。
        rows = blocks[4][2:] + blocks[5][:-2]
        points = sorted((int(k), float(x), float(y)) for k, x, y in map(str.split, rows))
        self.assertEqual([k for k, _, _ in points], list(range(1, 10)))
        self.assertEqual([y for _, _, y in points], sorted({y for _, _, y in points}))
        # 直接从 B = 0 取带符号的平方根，在 y 的六位小数舍入区间用 A 二分，独立于消元多项式。
        for k, x, y in points:
            with self.subTest(point=k):
                def branch(t):
                    return (1 if x > 0 else -1) * ((t + 1)**2 * (t + 9))**0.5

                def residual(t):
                    u = branch(t)
                    return t*t - 2*u*u*(u + 8)

                lo, hi = y - 5e-7, y + 5e-7
                self.assertLess(residual(lo) * residual(hi), 0)
                for _ in range(24):
                    mid = (lo + hi) / 2
                    if residual(lo) * residual(mid) <= 0:
                        hi = mid
                    else:
                        lo = mid
                self.assertAlmostEqual(branch((lo + hi) / 2), x, delta=5e-7)
        self.assertEqual(blocks[6][0], blocks[6][1])
        self.assertIn("under 1e-8: 1 0", blocks[6])
        # 两个系数同为零，先查是否在曲线上。T2 在 x = 6 处核对外支上的见证点。
        self.assertEqual([row.split() for row in blocks[10][-2:]],
                         [["1", "1", "0", "0", "0"], ["0", "0", "-1", "0", "0"]])
        rows = [list(map(float, row.split())) for row in blocks[12][1:]]
        self.assertEqual([c for c, _, _ in rows], [-1/16, -1/4, -1])
        for c, y, ok in rows:
            self.assertAlmostEqual(y, ((4 - 36) / (1 + c*36))**0.5, delta=5e-5)
            self.assertEqual(ok, 1)

    def test_implicit_navigation(self):
        self.check_derivative_navigation("3.5_隐函数求导法", 37, "专题_飞行员*/06_*.md")
        self.check_programming_links("3.5_*/07_*.md")

    def test_implicit_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.5_隐函数求导法"
        routes = (("implicit305", "N", 17), ("graph305", "G", 7),
                  ("implicit305a", "A", 18), ("graph305a", "GA", 4),
                  ("implicit305b", "B", 31), ("graph305b", "GB", 11))
        self.check_math_routes(chapter, folder.name, 37, routes)
        self.check_limit_formulas(folder)
        ends = (4, 10, 16, 22, 26, 32, 36, 38, 44, 47, 52, 56, 60, 64, 67)
        self.check_exercise_links(folder.name, "3.5 隐函数求导法",
                                  exercise_groups("I", ends, ends), len(ends),
                                  r"回查\[3\.5\.([1-6]) .+?\]\(0\1_", start=7, chapter=chapter)

    def test_implicit_exercise_listings(self):
        self.check_derivative_listings(
            "3.5_隐函数求导法", "I", 67, range(2, 37, 2), range(37, 68), range(33, 37),
            (37, 38, 45, 46, 53, 54, 55, 56, 60, 62, 67),
        )

    def check_derivative_listings(self, unit, key, count, early, late, early_plots, late_plots):
        # 每组数值清单落在该组末题。共用时，上一题须能直达同页的对应题和清单。
        folder = PART.parent / "Part02" / "03_derivatives" / unit
        expected = defaultdict(list)
        for prefix, items in (("A", early), ("B", late), ("GA", early_plots), ("GB", late_plots)):
            for number, item in enumerate(items, 1):
                expected[item].append(f"{prefix}{number:02d}")
        checked = []
        for page in sorted(folder.glob("*_解答_*.md")):
            parts = re.split(r"^## ", page.read_text(encoding="utf-8"), flags=re.M)[1:]
            headers = [part.splitlines()[0].replace(r"\_", "_") for part in parts]
            for header, part in zip(headers, parts):
                item = int(header.split("_" + key)[1].split()[0])
                checked.append(item)
                with self.subTest(item=item):
                    actual = re.findall(r"^\*\*清单 ([A-Z]+\d+)\s", part, re.M)
                    self.assertCountEqual(actual, expected[item])
                    if item not in early and item not in late:
                        tag = f"{key}{item + 1:02d}"
                        label, = (name for name in expected[item + 1] if name.startswith(("A", "B")))
                        anchor = next(h for h in headers if f"_{tag} " in h)
                        self.assertIn(f"[对照 {tag} 中的清单 {label}](#{anchor})", unquote(part))
        self.assertEqual(checked, list(range(1, count + 1)))

    def test_implicit_programming_results(self):
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "implicit305.txt"
        blocks = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        # T1 先保留全部组合的残差矩阵，再逐点检查斜率，防止只检查两个对角元。
        table = [row.split() for row in blocks[16].splitlines() if row.strip()]
        self.assertEqual(table[:2], [["0", "7"], ["-7", "0"]])
        self.assertEqual([list(map(float, row)) for row in table[3:]],
                         [[3, 4, 0, -0.75], [4, -3, 0, 1.33333]])
        # T2 跨支的差分为 -2/h²。同支的差分用有理化后的表达式独立检查。
        data = blocks[17].strip().splitlines()
        self.assertEqual(data[-1].split(), ["factor", "4", "4"])
        rows = [list(map(float, row.split())) for row in data[1:-1]]
        self.assertEqual([row[0] for row in rows], [0.5, 0.25, 0.125])
        for h, mixed, upper in rows:
            self.assertEqual(mixed, -2 / h**2)
            self.assertAlmostEqual(upper, 2 / ((1 + h**2)**0.5 + 1), places=6)

    def test_loginverse_navigation(self):
        self.check_derivative_navigation("3.6_对数函数与反三角函数的导数", 51, "专题_隐式曲线族/06_*.md")
        self.check_programming_links("3.6_*/09_*.md")

    def test_loginverse_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.6_对数函数与反三角函数的导数"
        routes = (("loginv306", "N", 29), ("graph306", "G", 8),
                  ("loginv306a", "A", 22), ("graph306a", "GA", 2),
                  ("loginv306b", "B", 30), ("graph306b", "GB", 3))
        self.check_math_routes(chapter, folder.name, 51, routes)
        self.check_limit_formulas(folder)
        # 只在 3.6 的索引内核对两向链接，防止误入 2.2 的同号极限题。
        ends = (6, 12, 18, 22, 26, 28, 32, 36, 40, 44, 48, 52, 56, 58, 62, 68, 74, 78, 82, 86, 88)
        self.check_exercise_links(folder.name, "3.6 对数函数与反三角函数的导数",
                                  exercise_groups("L", ends, ends), len(ends),
                                  r"回查\[3\.6\.([1-8]) .+?\]\(0\1_", start=9, chapter=chapter)

    def test_loginverse_exercise_listings(self):
        late = (*range(46, 57, 2), *range(57, 63), *range(64, 79, 2), *range(79, 89))
        self.check_derivative_listings(
            "3.6_对数函数与反三角函数的导数", "L", 88, range(2, 45, 2), late, (41, 42), (79, 80, 82),
        )

    def test_loginverse_changed_inputs(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        text = (chapter / "assets" / "loginv306b.txt").read_text(encoding="utf-8")
        blocks = re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)
        # 标志针对计算中存下的真数或底数，不能从打印结果反推。
        for number, steps in ((11, (-1e-3, 1e-3, -1e-17, 1e-17)), (12, (10, 1000, 1e6, 1e18))):
            rows = blocks[number].strip().splitlines()[1:5]
            for row, step in zip(rows, steps, strict=True):
                x, one, direct, stable = map(float, row.split())
                self.assertEqual(x, step)
                delta = 3*x if number == 11 else -2/x
                self.assertEqual(one, int(1 + delta == 1))
                if number == 11:
                    expected = math.log(1 + delta)/x, math.log1p(delta)/x
                else:
                    expected = (1 + delta)**x, math.exp(x*math.log1p(delta))
                self.assertAlmostEqual(direct, expected[0], places=6)
                self.assertAlmostEqual(stable, expected[1], places=6)

        # L70 的两个取样点函数值相同，须用斜率验证是否重建了句柄。
        words = blocks[16].strip().splitlines()[-1].split()
        self.assertEqual(words[::2], ["old", "new"])
        for actual, x in zip(words[1::2], (0.4, -0.4), strict=True):
            self.assertAlmostEqual(float(actual), 2*x/((1+x**4)*math.atan(x*x)), places=6)

        # 这四题依据反函数的对应点和原斜率，不能误链到六种主值表。
        lesson = chapter / "3.6_对数函数与反三角函数的导数"
        answers = (lesson / "50_解答_L83～L86.md").read_text(encoding="utf-8")
        for n in range(83, 87):
            line = next(s for s in answers.splitlines() if s.startswith(f"[回到 L{n}]"))
            self.assertIn("(01_对数的底与导数.md#%283%29_", line)

    def test_loginverse_branches(self):
        # 同一正割值的两种反解在负半轴给出相反的斜率，MATLAB 取第二种。
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"
        text = (assets / "loginv306b.txt").read_text(encoding="utf-8")
        rows = re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)[24].strip().splitlines()
        self.assertEqual(len(rows), 4)
        self.assertEqual(rows[3], "both pass: 1")
        for row, x in zip(rows[1:3], (-2, 2)):
            angle = math.acos(1 / x) / math.pi
            slope = 1 / (abs(x) * math.sqrt(x*x - 1))
            expected = [x, 2 - angle if x < 0 else angle, angle, math.copysign(slope, x), slope]
            for shown, reference in zip(row.split(), expected, strict=True):
                self.assertAlmostEqual(float(shown), reference, places=3)

        text = (assets / "loginv306.txt").read_text(encoding="utf-8")
        parts = re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)
        # 端点有函数值、无有限导数，越出实数范围时三列均为空缺标记。
        rows = parts[16].strip().splitlines()[1:]
        for row, value in zip(rows, (-1, 0, 0.5, 1, 1.1), strict=True):
            x, angle, slope, degrees = map(float, row.split())
            self.assertEqual(x, value)
            if abs(x) > 1:
                self.assertTrue(all(map(math.isnan, (angle, slope, degrees))))
                continue
            self.assertAlmostEqual(angle, math.asin(x), places=4)
            self.assertAlmostEqual(degrees, math.degrees(math.asin(x)), places=1)
            if abs(x) == 1:
                self.assertTrue(math.isnan(slope))
            else:
                self.assertAlmostEqual(slope, 1 / math.sqrt(1 - x*x), places=4)
        for row, value in zip(parts[18].strip().splitlines()[-2:], (-2, 2), strict=True):
            x, secant, cosecant = map(float, row.split())
            self.assertEqual(x, value)
            self.assertAlmostEqual(secant, 1 / (abs(x) * math.sqrt(x*x - 1)), places=5)
            self.assertEqual(cosecant, -secant)
        for row, value in zip(parts[19].strip().splitlines()[1:], (-1, -1e-4, 0, 1e-4, 1), strict=True):
            x, principal, other = map(float, row.split())
            self.assertEqual(x, value)
            self.assertAlmostEqual(other, math.atan2(1, x), places=5)
            self.assertAlmostEqual(principal, math.atan2(1, x) - (math.pi if x < 0 else 0), places=5)

    def test_loginverse_programming_results(self):
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "loginv306.txt"
        blocks = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        # T1 分开检查正负 18 行。近零处两种算法的打印值可能相同，另验加一后丢失的增量。
        for sign, start in ((1, 22), (-1, 25)):
            rows = [row.split() for block in blocks[start:start + 3] for row in block.strip().splitlines()[1:]]
            self.assertEqual([int(row[0]) for row in rows], list(range(1, 19)))
            for k, naive, stable, flag in rows:
                with self.subTest(sign=sign, k=k):
                    h = sign * 10.0**-int(k)
                    z = 1 + 3*h
                    self.assertEqual(int(flag), 2 if z == 1 else int(z - 1 != 3*h))
                    self.assertAlmostEqual(float(naive), math.log(z) / (h * math.log(0.5)), places=5)
                    self.assertAlmostEqual(float(stable), math.log1p(3*h) / (h * math.log(0.5)), places=5)

        # T2 中心差商相同。以角差的正弦、余弦独立复算，避免重复使用半角公式。
        direct = [list(map(float, row.split())) for row in blocks[28].strip().splitlines()[1:]]
        stable = [list(map(float, row.split())) for row in blocks[29].strip().splitlines()[1:]]
        for rows, steps in ((direct, (0.1, 0.01, 1e-5)), (stable, (0.01, 1e-5, 1e-8))):
            self.assertEqual([(n, h) for n, h, *_ in rows], [(n, h) for n in (2, 4) for h in steps])
        for n, h, left, right, mid in direct:
            self.assertEqual(mid, 0)
            self.assertEqual(left, -right)
            self.assertAlmostEqual(left, math.acos(1 - h**n) / h, places=4)
        for n, h, slope, lost in stable:
            v = h**n
            expected = math.atan2(math.sqrt(v*(2 - v)), 1 - v) / h
            self.assertTrue(math.isclose(slope, expected, rel_tol=5e-4))
            self.assertEqual(lost, 1 - v == 1)

    def test_rates_navigation(self):
        self.check_derivative_navigation("3.7_自然科学和社会科学中的变化率", 38, "3.6_*/51_*.md")
        self.check_programming_links("3.7_*/10_*.md")

    def test_rates_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.7_自然科学和社会科学中的变化率"
        routes = (("rate307", "N", 27), ("graph307", "G", 9),
                  ("rate307a", "A", 22), ("graph307a", "GA", 8),
                  ("rate307b", "B", 23), ("graph307b", "GB", 3))
        self.check_math_routes(chapter, folder.name, 38, routes)
        self.check_limit_formulas(folder)
        # 2.7 与 3.7 都有 V 题号，须在本节索引内核对题面与解答。
        ends = (4, 8, 12, 15, 18, 22, 26, 28, 30, 32, 35, 39, 41, 43)
        self.check_exercise_links(folder.name, "3.7 自然科学和社会科学中的变化率",
                                  exercise_groups("V", ends, ends), len(ends),
                                  r"回查\[3\.7\.([1-9]) .+?\]\(0\1_", start=10, chapter=chapter)

    def test_rates_exercise_listings(self):
        late = (*range(23, 29), 29, 29, 30, 30, *range(31, 44))
        self.check_derivative_listings(
            "3.7_自然科学和社会科学中的变化率", "V", 43, range(1, 23), late, range(1, 9), (29, 30, 36),
        )

    def test_rates_exercise_results(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"
        text = (assets / "rate307a.txt").read_text(encoding="utf-8")
        blocks = re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)
        # V01～V04 按每个单调区间复算路程。回到原点不能把路程记成零。
        for i, positions in enumerate(((0, 7, -25, -18), (0, 2, 1.2), (0, 2, -2, 0),
                                       (0, 4*math.exp(-2), 36*math.exp(-6))), 1):
            rows = blocks[i].strip().splitlines()
            for row, s in zip(rows[1:-2], positions, strict=True):
                self.assertAlmostEqual(float(row.split()[1]), s, places=5)
            distance = sum(abs(b - a) for a, b in zip(positions, positions[1:]))
            self.assertAlmostEqual(float(rows[-2].split("=")[1]), distance, places=5)

        text = (assets / "rate307b.txt").read_text(encoding="utf-8")
        blocks = re.split(r"^【\d+】[^\n]*\n", text, flags=re.M)
        # V29 直接以 u = t - 6 为自变量解最小二乘，得 100/3 + 41u/12 + 55u²/168 + u³/48。
        rows = blocks[8].strip().splitlines()
        for row, t in zip(rows[1:-1], (4, 8, 9), strict=True):
            year, cubic, power = map(float, row.split())
            self.assertEqual(year, t)
            u = t - 6
            self.assertAlmostEqual(cubic, 41/12 + 55*u/84 + u**2/16, places=4)
            self.assertAlmostEqual(power, 20*1.1**t*math.log(1.1), places=4)
        cubic, power = map(float, rows[-1].split()[1:])
        self.assertAlmostEqual(cubic, 100/3 + 41/4 + 55*9/168 + 27/48 - 47, places=4)
        self.assertAlmostEqual(power, 20*1.1**9 - 47, places=4)
        # V30 对称样点的奇次项独立拟合，线性项 563/504 即第 6 天的斜率。
        values = [float(row.split()[1]) for row in blocks[10].strip().splitlines()]
        slope = 563/504
        for got, expected in zip(values, (slope*math.sqrt(56/3), slope, slope, 5/4), strict=True):
            self.assertAlmostEqual(got, expected, places=6)

    def test_rates_fit_units(self):
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "rate307.txt"
        blocks = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        # 令 u = t - 4。读数减去 32 + 4u + u²/4 后的残差与 1、u、u² 均正交。
        fit = blocks[18].strip().splitlines()
        sigma = math.sqrt(10)
        for row, reference in zip(fit, ((2.5, 4*sigma, 32), (4, sigma), (math.sqrt(0.4),), (0.4,)), strict=True):
            actual = map(float, row.split("=")[1].split())
            for value, expected in zip(actual, reference, strict=True):
                self.assertAlmostEqual(value, expected, places=4)

        # 同时验标准化坐标斜率、每分钟斜率及按分钟取步长的中心差商。
        rows = blocks[19].strip().splitlines()[1:]
        for row, t in zip(rows, (2, 4, 6), strict=True):
            x, dz, dt, check = map(float, row.split())
            slope = 4 + (t - 4)/2
            self.assertEqual(x, t)
            self.assertAlmostEqual(dz, slope*sigma, places=3)
            self.assertAlmostEqual(dt, slope, places=3)
            self.assertAlmostEqual(check, slope, places=3)

        rows = blocks[20].strip().splitlines()
        estimate, observed, error = (float(row.split("=")[1].split()[0]) for row in rows[:3])
        self.assertEqual((estimate, observed), (28.25, 28.4))
        self.assertAlmostEqual(error, estimate - observed, places=2)
        self.assertEqual(list(map(float, rows[3].split("=")[1].split())), [2.8, 3.3, 4.3, 5.8])

    def test_rates_programming_results(self):
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "rate307.txt"
        blocks = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        # T1 非等距记录要按时长加权。两条路径在记录时刻完全一致，反向时刻却不同。
        records = [(0, 0), (2, 6), (5, 3), (9, 11)]
        rows = blocks[25].strip().splitlines()
        for row, (t0, q0), (t1, q1) in zip(rows[1:-1], records[:-1], records[1:], strict=True):
            self.assertEqual(list(map(float, row.split())), [t0, t1, q1 - q0, (q1 - q0)/(t1 - t0)])
        self.assertAlmostEqual(float(rows[-1].split()[2]), 11/9, places=4)
        data = [list(map(int, row.split())) for row in blocks[26].strip().splitlines()[1:]]
        self.assertEqual([row[0] for row in data], [0, 2, 3, 5, 6, 9])
        for column, turns in ((1, [2, 5]), (2, [3, 6])):
            self.assertEqual([(row[0], row[column]) for row in data if row[3]], records)
            changes = [b[column] - a[column] for a, b in zip(data, data[1:])]
            self.assertEqual([data[i][0] for i in range(1, len(changes)) if changes[i-1]*changes[i] < 0], turns)

        # T2 用展开式 U = 9 - (t - 1)² 验证两项的和，另查每项的正负。
        rows = blocks[27].strip().splitlines()[1:]
        for row, t in zip(rows, (0, 1, 2), strict=True):
            self.assertEqual(list(map(int, row.split())), [t, 9 - (t - 1)**2, -2 - t, 4 - t, 2 - 2*t])

    def test_applications_intro_routes(self):
        chapter = PART.parent / "Part02" / "04_applications"
        unit = "章首_导数的应用"
        self.check_math_routes(chapter, unit, 7, (
            ("intro4", "N", 12), ("graph4start", "G", 4)))
        self.check_limit_formulas(chapter / unit)
        pages = sorted((chapter / unit).glob("*.md"))
        # 不能只查链接存在。两题都在第 5 页，但要落在不同标题并返回各自的解答。
        for i, name in enumerate(("振动信号记录", "时钟分频档位"), start=1):
            anchor = f"{pages[4].name}#%28{i + 1}%29_T{i}%20{name}"
            answer = pages[4 + i]
            self.assertIn(f"[T{i} 题面]({anchor})", answer.read_text(encoding="utf-8"))
            self.assertIn(f"[查看 T{i} 解答]({answer.name})", pages[4].read_text(encoding="utf-8"))

    def test_derivative_extra_routes(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        unit = "附加题_求导法则"
        self.check_math_routes(chapter, unit, 26, (
            ("extra3", "N", 4), ("extra3a", "A", 11), ("extra3b", "B", 11),
            ("extra3c", "C", 13), ("extra3t", "T", 3), ("graph3extra", "G", 14)))
        self.check_limit_formulas(chapter / unit)
        # 题号和图号各自连续，按节号反查时不能把题号写成图号。
        graph = (chapter / "examples/graph3extra.m").read_text(encoding="utf-8")
        log = (chapter / "assets/graph3extra.txt").read_text(encoding="utf-8")
        headers = re.findall(r"^%% (【\d{2}】 G\d{2} .+)$", graph, re.M)
        self.assertEqual(len(headers), 14)
        self.assertEqual(headers, re.findall(r"^【\d{2}】 .+$", log, re.M))
        for n, title in enumerate(headers, 1):
            self.assertTrue(title.startswith(f"【{n:02d}】 G{n:02d} "))

    def test_derivative_extra_navigation(self):
        root = PART.parent
        chapter = root / "Part02" / "03_derivatives"
        pages = sorted((chapter / "附加题_求导法则").glob("*.md"))
        index = unquote((root / "index/CASES.md").read_text(encoding="utf-8"))
        index = index.split("## 第二篇 第3章附加题\n")[1].split("\n## ")[0]
        lessons = (root / "index/LESSONS.md").read_text(encoding="utf-8")
        chapter_text = (chapter.parent / "P03_求导法则.md").read_text(encoding="utf-8")
        previous = next(chapter.glob("复习_*/59_*.md"))
        seen = []
        self.assertEqual(len(pages), 26)
        for n, page in enumerate(pages, 1):
            with self.subTest(page=page.name):
                text = unquote(page.read_text(encoding="utf-8"))
                self.assertTrue(text.startswith(f"# 第3章附加题 {n}　"))
                self.assertIn(f"]({page.relative_to(chapter.parent).as_posix()})", chapter_text)
                self.assertIn(f"](../{page.relative_to(root).as_posix()})", lessons)
                for src, dst, label in ((previous, page, "下一页"), (page, previous, "上一页")):
                    link = dst.name if n > 1 else f"../{dst.parent.name}/{dst.name}"
                    links = re.findall(rf"{label}\s*\[.+?\]\(([^)]+)\)", src.read_text(encoding="utf-8"))
                    self.assertEqual(links, [link, link])
                previous = page
                if not 3 <= n <= 14:
                    continue
                answer = pages[n + 11]
                solution = unquote(answer.read_text(encoding="utf-8"))
                headings = re.findall(r"^## (\(\d+\)\\_([XT]\d+) .+)$", text, re.M)
                self.assertTrue(headings)
                for heading, tag in headings:
                    seen.append(tag)
                    self.assertIn("## " + heading + "\n", solution)
                    for src, dst, label, role in ((text, answer, f"查看 {tag} 解答", "解答"),
                                                  (solution, page, f"回到 {tag}", "题面")):
                        suffix = "#" + heading.replace(r"\_", "_")
                        self.assertIn(f"[{label}]({dst.name}{suffix})", src)
                        url = dst.relative_to(root).as_posix() + suffix
                        self.assertIn(f"[{tag} {role}](../{url})", index)
        expected = [f"X{i:02d}" for i in range(1, 36)]
        self.assertEqual(seen, expected + ["T1", "T2"])

    def test_derivative_review_routes(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        unit = "复习_求导法则"
        self.check_math_routes(chapter, unit, 59, (
            ("review3", "N", 7), ("review3a", "A", 19), ("review3b", "B", 18),
            ("review3c", "C", 21), ("review3d", "D", 7), ("graph3rev", "G", 11)))
        self.check_limit_formulas(chapter / unit)

    def test_derivative_review_navigation(self):
        root = PART.parent
        chapter = root / "Part02" / "03_derivatives"
        pages = sorted((chapter / "复习_求导法则").glob("*.md"))
        index = unquote((root / "index/CASES.md").read_text(encoding="utf-8"))
        index = index.split("## 第二篇 第3章复习\n")[1].split("\n## ")[0]
        lessons = (root / "index/LESSONS.md").read_text(encoding="utf-8")
        chapter_text = (chapter.parent / "P03_求导法则.md").read_text(encoding="utf-8")
        previous = next(chapter.glob("3.11_*/36_*.md"))
        seen = []
        self.assertEqual(len(pages), 59)
        for n, page in enumerate(pages, 1):
            with self.subTest(page=page.name):
                text = unquote(page.read_text(encoding="utf-8"))
                self.assertTrue(text.startswith(f"# 第3章复习 {n}　"))
                self.assertIn(f"]({page.relative_to(chapter.parent).as_posix()})", chapter_text)
                self.assertIn(f"](../{page.relative_to(root).as_posix()})", lessons)
                for src, dst, label in ((previous, page, "下一页"), (page, previous, "上一页")):
                    link = dst.name if n > 1 else f"../{dst.parent.name}/{dst.name}"
                    links = re.findall(rf"{label}\s*\[.+?\]\(([^)]+)\)", src.read_text(encoding="utf-8"))
                    self.assertEqual(links, [link, link])
                previous = page
                if not 2 <= n <= 30:
                    continue
                answer = pages[n + 28]
                solution = unquote(answer.read_text(encoding="utf-8"))
                headings = re.findall(r"^## (\(\d+\)\\_([CJET]\d+) .+)$", text, re.M)
                self.assertTrue(headings)
                for heading, tag in headings:
                    seen.append(tag)
                    self.assertIn("## " + heading + "\n", solution)
                    for src, dst, label, role in ((text, answer, f"查看 {tag} 解答", "解答"),
                                                  (solution, page, f"回到 {tag}", "题面")):
                        suffix = "#" + heading.replace(r"\_", "_")
                        self.assertIn(f"[{label}]({dst.name}{suffix})", src)
                        url = dst.relative_to(root).as_posix() + suffix
                        self.assertIn(f"[{tag} {role}](../{url})", index)
        expected = [f"{prefix}{i:02d}" for prefix, end in (("C", 7), ("J", 15), ("E", 116))
                    for i in range(1, end + 1)]
        self.assertEqual(seen, expected + ["T1", "T2"])

    def test_hyperbolic_navigation(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        unit = "3.11_双曲函数"
        self.check_derivative_navigation(unit, 36, "专题_多项式近似/08_*.md")
        ends = (10, 16, 23, 27, 34, 40, 46, 51, 55, 57, 61, 64, 67)
        self.check_exercise_links(unit, "3.11 双曲函数",
                                  exercise_groups("H", ends, ends), len(ends),
                                  r"回查\[3\.11\.([1-8]) .+?\]\(0\1_", start=10, chapter=chapter)
        questions = next((chapter / unit).glob("09_*.md"))
        answers = next((chapter / unit).glob("10_*.md"))
        index = unquote((chapter.parents[1] / "index/CASES.md").read_text(encoding="utf-8"))
        for tag, name in (("T1", "位移传感器校正"), ("T2", "限幅器算法升级")):
            for dst, src, label, kind in ((answers, questions, f"查看 {tag} 解答", "解答"),
                                           (questions, answers, f"回到 {tag}", "题面")):
                heading, = [s[3:].replace(r"\_", "_") for s in dst.read_text(encoding="utf-8").splitlines()
                            if s.startswith("## ") and s.endswith(f"_{tag} {name}")]
                ref = f"{dst.name}#{heading}"
                self.assertIn(f"[{label}]({ref})", unquote(src.read_text(encoding="utf-8")))
                self.assertIn(f"[{tag} {kind}](../Part02/{chapter.name}/{unit}/{ref})", index)

    def test_hyperbolic_sources(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        unit = "3.11_双曲函数"
        routes = (("hyp311", "N", 18), ("hyp311a", "A", 14), ("hyp311b", "B", 8),
                  ("hyp311c", "C", 8), ("graph311", "G", 6), ("graph311a", "GA", 2),
                  ("graph311c", "GC", 4))
        self.check_math_routes(chapter, unit, 36, routes)
        self.check_limit_formulas(chapter / unit)

    def test_hyperbolic_values(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"
        log = (assets / "hyp311.txt").read_text(encoding="utf-8")
        sections = re.split(r"^【\d+】.*\n", log, flags=re.M)

        def rows(k, skip=1):
            return [list(map(float, row.split())) for row in sections[k].strip().splitlines()[skip:]]

        # 反查时保留三笔原始顺序，比较左右两个分支及零处的重合标志。
        sensors = rows(17, 0)
        self.assertEqual([r[0] for r in sensors], [1.98, 2, 2.5, 2, 2.02, 2.52])
        for voltage, left, right, same in sensors:
            self.assertEqual(same, voltage == 2)
            if voltage < 2:
                self.assertTrue(math.isnan(left) and math.isnan(right))
            else:
                self.assertEqual(left, -right)
                self.assertAlmostEqual(right, 5*math.acosh(voltage/2), delta=5.01e-5)
        samples = rows(16)
        self.assertEqual([r[1:3] for r in samples], [[0, 1], [0, 0], [1, 0], [0, 1]])
        self.assertTrue(all(math.isnan(r[3]) for r in samples[1:3]))
        self.assertLess(samples[1][0], 0)
        self.assertAlmostEqual(samples[0][-1], 2/math.sin(.2), places=4)
        self.assertEqual(samples[3][-1], -samples[0][-1])
        # 两个有限输出相同，不能推断两种求斜率的方法同样可靠。
        voltage, slope = sections[18].strip().split("\nd: ")
        readings = [list(map(float, r.split())) for r in voltage.splitlines()[1:]]
        self.assertEqual([r[0] for r in readings], [-800, -20, 0, 20, 800])
        for u, old, new, bad_old, bad_new in readings:
            self.assertEqual([bad_old, bad_new], [abs(u) == 800, 0])
            self.assertEqual(new, 5*math.tanh(u))
            self.assertTrue(math.isnan(old) if bad_old else old == new)
        first, second = map(float, slope.split())
        self.assertEqual(first, 0)
        self.assertAlmostEqual(second, 20*math.exp(-40), delta=5.1e-20)

    def test_linear_approximation_navigation(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        unit = "3.10_线性近似与微分"
        self.check_derivative_navigation(unit, 37, "3.9_相关变化率/35_*.md")
        self.check_programming_links("3.10_*/07_*.md")
        ends = (4, 6, 10, 14, 18, 22, 26, 30, 36, 40, 43, 46, 48, 50, 52)
        self.check_exercise_links(unit, "3.10 线性近似与微分",
                                  exercise_groups("U", ends, ends), len(ends),
                                  r"回查\[3\.10\.([1-6]) .+?\]\(0\1_", start=7, chapter=chapter)

    def test_linear_approximation_sources(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.10_线性近似与微分"
        routes = (("linear310", "N", 15), ("bounds310", "X", 3),
                  ("linear310a", "A", 18), ("linear310b", "B", 22), ("linear310c", "C", 12),
                  ("plot310", "G", 4), ("plot310a", "GA", 2), ("plot310c", "GC", 2))
        self.check_math_routes(chapter, folder.name, 37, routes)
        self.check_limit_formulas(folder)
        # 每题一段数值程序。绘图程序另编号，不占用数值题号。
        ids = []
        for page in sorted(folder.glob("*_解答_*.md")):
            for part in re.split(r"^## ", page.read_text(encoding="utf-8"), flags=re.M)[1:]:
                n = int(part.split("_U", 1)[1][:2])
                ids.append(n)
                prefix, offset = ("A", 0) if n <= 18 else ("B", 18) if n <= 40 else ("C", 40)
                self.assertEqual(re.findall(r"^\*\*清单 ([ABC]\d+)　(U\d+)　", part, re.M),
                                 [(f"{prefix}{n-offset:02d}", f"U{n:02d}")])
        self.assertEqual(ids, list(range(1, 53)))

    def test_linear_approximation_diagrams(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.10_线性近似与微分"
        illustrations = {}
        for page in sorted(folder.glob("*_解答_*.md")):
            text = page.read_text(encoding="utf-8")
            for n, body in re.findall(r"^## .+?_U(\d+) (.*?)(?=^## |\Z)", text, re.M | re.S):
                for num in re.findall(r"!\[.*?\]\(\.\./assets/plot310b_(\d+)\.png\)", body):
                    self.assertNotIn(int(num), illustrations)
                    illustrations[int(num)] = int(n)
                    self.assertIn(f"plot310b({int(num)})", body)
                    image = (chapter / "assets" / f"plot310b_{num}.png").read_bytes()
                    self.assertEqual(int.from_bytes(image[16:20], "big"), 1920)
                    self.assertEqual(int.from_bytes(image[20:24], "big"), 1080)
        self.assertEqual(illustrations, dict(enumerate((23, 24, 25, 26, 40), 1)))

    def test_linear_approximation_values(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"
        log = (assets / "linear310.txt").read_text(encoding="utf-8")
        rows = re.split(r"^【\d+】[^\n]*\n", log, flags=re.M)
        for line in rows[5].strip().splitlines()[1:]:
            b, left, right = map(float, line.split())
            self.assertLess(left, 4)
            self.assertGreater(right, 4)
            for x in (left, right):
                self.assertAlmostEqual((x+14)/6-math.sqrt(x+5), b)
        self.assertEqual([line.split()[-2:] for line in rows[6].strip().splitlines()[1:]],
                         [list(pair) for pair in ("00", "11", "11", "00", "01", "01")])
        self.assertIn("ends  -0.00796 +0.00804 W", rows[14])
        roots = [float(r.split()[0]) for r in rows[15].strip().splitlines()[1:]]
        self.assertEqual(len(roots), 2)
        self.assertLess(roots[0], 6)
        self.assertGreater(roots[1], 6)
        for r in roots:
            self.assertAlmostEqual(12/r-(2-(r-6)/3), .02, places=7)

    def test_related_rates_navigation(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        unit = "3.9_相关变化率"
        self.check_derivative_navigation(unit, 35, "专题_手术中控制红细胞流失/06_*.md")
        self.check_programming_links("3.9_*/07_*.md")
        ends = (4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 47, 50, 53)
        self.check_exercise_links(unit, "3.9 相关变化率",
                                  exercise_groups("R", ends, ends), len(ends),
                                  r"回查\[3\.9\.([1-6]) .+?\]\(0\1_", start=7, chapter=chapter)

    def test_related_rates_sources(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.9_相关变化率"
        routes = (("rates309", "N", 14), ("rates309a", "A", 16),
                  ("rates309b", "B", 16), ("rates309c", "C", 21))
        self.check_math_routes(chapter, folder.name, 35, routes)
        self.check_limit_formulas(folder)
        # 每个练习解答有一段独立程序，脚本节号在第 17、33 题重新从 01 开始。
        ids = []
        for page in sorted(folder.glob("*_解答_*.md")):
            for part in re.split(r"^## ", page.read_text(encoding="utf-8"), flags=re.M)[1:]:
                n = int(part.split("_R", 1)[1][:2])
                ids.append(n)
                prefix, offset = ("A", 0) if n <= 16 else ("B", 16) if n <= 32 else ("C", 32)
                self.assertEqual(re.findall(r"^\*\*清单 ([ABC]\d+)　(R\d+)　", part, re.M),
                                 [(f"{prefix}{n-offset:02d}", f"R{n:02d}")])
        self.assertEqual(ids, list(range(1, 54)))

    def test_related_rates_sketches(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        pages = sorted((chapter / "3.9_相关变化率").glob("*.md"))
        actual = {}
        for i, page in enumerate(pages, 1):
            src = page.read_text(encoding="utf-8")
            for n in re.findall(r"!\[.*?\]\(\.\./assets/sketch309_(\d+)\.png\)", src):
                self.assertNotIn(int(n), actual)
                actual[int(n)] = i
                self.assertIn(f"[`sketch309({int(n)})`](../examples/sketch309.m)", src)
                data = (chapter / "assets" / f"sketch309_{n}.png").read_bytes()
                self.assertEqual(int.from_bytes(data[16:20], "big"), 1920)
                self.assertEqual(int.from_bytes(data[20:24], "big"), 1080)
        self.assertEqual(actual, dict(enumerate((2, 4, 5, 6, 25, 25, 25, 25, 15, 18), 1)))

    def test_related_rates_values(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"

        def results(name, n):
            s = (assets / name).read_text(encoding="utf-8")
            return re.split(r"^【\d+】[^\n]*\n", s, flags=re.M)[n].strip().splitlines()[1:]

        # 两帧都是 NaN。一帧几何无效，另一帧在垂足，必须保留不同的标记。
        rows = [line.split() for line in results("rates309.txt", 13)]
        self.assertEqual([list(map(int, row[:3])) for row in rows],
                         [[1, 1, 1], [2, 1, 0], [3, 0, 0], [4, 1, 1]])
        self.assertTrue(all(math.isnan(float(row[3])) for row in rows[1:3]))
        self.assertEqual([float(rows[i][3]) for i in (0, 3)], [-1, 1])
        # 直接对高度函数取差商，独立于体积求导式。
        def height(t):
            return (20 + 4*t)/(2 + 0.1*t)**2

        roots = [list(map(float, row.split())) for row in results("rates309.txt", 14)]
        self.assertEqual(len(roots), 2)
        self.assertTrue(0 < roots[0][0] < 10 < roots[1][0] < 20)
        for t, h, rate in roots:
            self.assertEqual(h, 6.5)
            self.assertAlmostEqual(height(t), h, delta=1e-6)
            self.assertAlmostEqual((height(t+.001)-height(t-.001))/.002, rate, delta=1e-6)
        # 两组支路温漂之和相同，交换两路之后的等效电阻变化率不同。
        rows = results("rates309c.txt", 7)[1:]
        self.assertEqual(len(rows), 2)
        for row in rows:
            a, b, rate = map(float, row.split())
            self.assertAlmostEqual(rate, (0.75**2)*a + (0.25**2)*b)

    def test_growth_navigation(self):
        self.check_derivative_navigation("3.8_指数级增长与衰减", 20, "3.7_*/38_*.md")
        self.check_programming_links("3.8_*/06_*.md")

    def test_growth_examples(self):
        chapter = PART.parent / "Part02" / "03_derivatives"
        folder = chapter / "3.8_指数级增长与衰减"
        routes = (("growth308", "N", 14), ("graph308", "G", 3),
                  ("growth308a", "A", 13), ("graph308a", "GA", 2),
                  ("growth308b", "B", 9), ("graph308b", "GB", 2))
        self.check_math_routes(chapter, folder.name, 20, routes)
        self.check_limit_formulas(folder)
        ends = (4, 6, 10, 13, 16, 19, 22)
        self.check_exercise_links(folder.name, "3.8 指数级增长与衰减",
                                  exercise_groups("Z", ends, ends), len(ends),
                                  r"回查\[3\.8\.([1-5]) .+?\]\(0\1_", start=6, chapter=chapter)
        self.check_derivative_listings(folder.name, "Z", 22, range(1, 14), range(14, 23),
                                       (5, 8), (16, 20))

    def test_growth_thresholds(self):
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "growth308.txt"
        blocks = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        # N07 在第 12 小时正好达到 20 毫克，严格低于要等到下一笔。
        rows = blocks[7].strip().splitlines()
        self.assertEqual([float(row.split("=")[1].split()[0]) for row in rows[:3]], [12, 20, 20])
        first = int(rows[3].split()[-2])
        self.assertEqual(first, 15)
        self.assertEqual(80 * 2**(-(first-3)/6), 20)
        self.assertLess(80 * 2**(-first/6), 20)

        # N08、N09 从起点和第 10 分钟分别计时。每过 10 分钟减半的是温差。
        rows = blocks[8].strip().splitlines()[1:]
        for row, temp in zip(rows, (80, 50, 35, 27.5), strict=True):
            time, gap, value, rate = map(float, row.split())
            self.assertEqual(gap, 60 * 2**(-time/10))
            self.assertEqual(value, temp)
            self.assertEqual(value - gap, 20)
            self.assertAlmostEqual(rate, -gap*math.log(2)/10, places=3)
        total, extra, back, wrong = [float(row.split("=")[1].split()[0])
                                     for row in blocks[9].strip().splitlines()]
        self.assertAlmostEqual(total, 10*math.log2(6), places=4)
        self.assertAlmostEqual(extra, total - 10)
        self.assertEqual(back, 30)
        self.assertEqual(wrong, 50**2 / 80)

        # N10 机器温度相等时，单独保存的温差仍非零。
        rows = blocks[10].strip().splitlines()
        time, gap, temp, equal = map(float, rows[-2].split())
        self.assertTrue(math.isclose(gap, -12*2**(-time/10), rel_tol=0.005))
        self.assertLess(gap, 0)
        self.assertEqual((temp, equal), (20, 1))
        self.assertEqual(rows[-1], "gap zero = 0")

    def test_growth_programming_results(self):
        log = PART.parent / "Part02" / "03_derivatives" / "assets" / "growth308.txt"
        blocks = re.split(r"^【\d+】[^\n]*\n", log.read_text(encoding="utf-8"), flags=re.M)
        # T1 两段同为三小时。由整段倍率算第三笔，直接用整数比检查 5% 边界。
        forecast = 120 * Fraction(120, 80)
        delta = 171 - forecast
        k, value, error, passed, wrong = [float(row.split("=")[1].split()[0])
                                          for row in blocks[13].strip().splitlines()]
        self.assertAlmostEqual(math.exp(3*k), 1.5, places=7)
        self.assertEqual(value, forecast)
        self.assertAlmostEqual(error, 100*float(delta/171), places=4)
        self.assertEqual(passed, abs(delta)*20 <= 171)
        self.assertEqual(wrong, abs(delta)*20 <= forecast)
        self.assertNotEqual(passed, wrong)

        # T2 用正的剩余温差逐分钟搜索。温差永远为正，20、21 度不可达。
        rows = blocks[14].strip().splitlines()
        pairs = [list(map(float, row.split())) for row in rows[1:4]]

        def gap(t):
            return 16 * 0.5**(t/20)

        minute = next(i for i in range(61) if gap(i) <= 3)
        self.assertEqual(pairs, [[17, minute], [20, math.inf], [21, math.inf]])
        before, hit = [float(row.split("=")[1].split()[0]) for row in rows[4:]]
        self.assertAlmostEqual(before, 20 - gap(minute-1), places=5)
        self.assertAlmostEqual(hit, 20 - gap(minute), places=5)
        self.assertLess(before, 17)
        self.assertGreaterEqual(hit, 17)

    def test_growth_exercise_results(self):
        assets = PART.parent / "Part02" / "03_derivatives" / "assets"
        log = (assets / "growth308a.txt").read_text(encoding="utf-8")
        blocks = re.split(r"^【\d+】[^\n]*\n", log, flags=re.M)
        # Z12、Z13 的真实余量都大于零。用分数独立比较下限，不把浮点下溢当作耗尽。
        for j, half in ((12, 5000), (13, 2000000)):
            rows = blocks[j].strip().splitlines()
            data = {row.split(" = ")[0]: float(row.split(" = ")[1].split()[0]) for row in rows}
            ratio = Fraction(1, 2**(8000000//half))
            self.assertEqual(data["detect"], ratio >= Fraction(1, 500))
            self.assertAlmostEqual(data["latest"], half*math.log2(500), places=3)
            if j == 12:
                self.assertEqual(data["stored"], 0)
                self.assertAlmostEqual(data["log10"], -math.log10(ratio.denominator), places=6)
            else:
                self.assertEqual(data["ratio"], ratio)

        log = (assets / "growth308b.txt").read_text(encoding="utf-8")
        blocks = re.split(r"^【\d+】[^\n]*\n", log, flags=re.M)
        # Z16 冷却时每过 20 分钟温差减半。由 13:40 回推一段，核对钟面与时间原点。
        rows = blocks[3].strip().splitlines()
        offset = float(rows[0].split()[2])
        hh, mm = map(int, rows[1].split()[2].split(":"))
        self.assertEqual(60*hh + mm, 13*60 + 40 + offset)
        self.assertEqual(offset, -20)
        for row, t in zip(rows[3:], (-20, 0, 20), strict=True):
            self.assertEqual(list(map(float, row.split())), [t, 23 + 24*2**(-t/20)])

        # Z21 直接按每期利率重复计息，检查连续复利为上界。
        rows = blocks[8].strip().splitlines()
        upper = 6400*math.exp(4*0.024)
        self.assertAlmostEqual(float(rows[-1].split()[1]), upper, places=4)
        for row, n in zip(rows[1:-1], (1, 2, 12, 52, 365), strict=True):
            actual_n, actual = map(float, row.split())
            self.assertEqual(actual_n, n)
            amount = 6400
            for _ in range(4*n):
                amount += amount*0.024/n
            self.assertAlmostEqual(actual, amount, places=4)
            self.assertLess(actual, upper)

    def test_chapter_two_review_exercises(self):
        folder = LIMITS / "复习_极限与导数"
        self.check_math_routes(LIMITS, "复习", 48, (("review2", "N", 33), ("graph2rev", "G", 31)))
        self.check_limit_formulas(folder)
        # 概念、判断、练习各自从 01 起算。题面页先排完再排解答。
        questions, answers = [], []
        for letter, q, a in (
            ("C", (9, 16), (2, 4, 6, 9, 11, 14, 16)),
            ("T", (11, 19, 26), (5, 11, 15, 19, 23, 26)),
            ("E", (2, 12, 20, 28, 34, 41, 48, 56),
             (2, 6, 9, 12, 16, 20, 22, 24, 28, 30, 34, 37, 41, 43, 44, 46, 48, 51, 53, 54, 56)),
        ):
            grouped = exercise_groups(letter, q, a)
            questions.extend(grouped[:len(q)])
            answers.extend(grouped[len(q):])
        self.check_exercise_links(folder.name, "第2章复习", questions + answers, len(questions),
                                  r"回查\[2\.[1-8]\.\d+ .+?\]\(\.\./2\.", start=1, chapter=LIMITS)
        for q, a, fig in ((7, 28, 8), (13, 41, 15), (13, 41, 17), (13, 42, 19),
                          (14, 45, 24), (14, 45, 25), (14, 47, 29)):
            question = next(folder.glob(f"{q:02d}_*.md")).read_text(encoding="utf-8")
            answer = next(folder.glob(f"{a:02d}_*.md")).read_text(encoding="utf-8")
            self.assertIn(f"](../assets/graph2rev_{fig:02d}.png)", question)
            self.assertNotIn("](../examples/graph2rev.m)", question)
            self.assertIn(f"](../examples/graph2rev.m)【{fig:02d}】", answer)

    def test_derivative_function_examples(self):
        folder = LIMITS / "2.8_导函数"
        self.check_math_routes(LIMITS, "2.8", 55, (
            ("derivative208", "N", 29), ("graph208", "G", 59), ("symbol208", "S", 1),
        ))
        self.check_limit_formulas(folder)
        questions = (3, 7, 11, 15, 20, 26, 32, 35, 40, 44, 46, 48, 52, 56, 62, 65, 68)
        solutions = (2, 3, 5, 7, 9, 11, 13, 15, 18, 20, 26, 29, 32, 35, 38, 40, 42, 44, 45, 46, 48, 50, 52, 55, 56, 58, 62, 65, 68)
        self.check_exercise_links(
            folder.name, "2.8 导函数", exercise_groups("D", questions, solutions),
            len(questions), r"回查\[2\.8\.([1-9]) .+?\]\(0\1_", start=9, chapter=LIMITS)
        # 题面先读图。答案才展开绘图语句及实测回显。
        for number, question, solution, graph in (
            (1, 10, 27, 8), (2, 10, 27, 9), (3, 10, 28, 10), (4, 11, 29, 11),
            (5, 11, 29, 12), (6, 11, 30, 13), (7, 11, 30, 14), (8, 12, 31, 15),
            (9, 12, 31, 16), (10, 12, 32, 17), (11, 12, 32, 18), (12, 13, 33, 19),
            (13, 13, 33, 20), (14, 13, 34, 21), (15, 13, 34, 22), (41, 19, 43, 32),
            (42, 19, 43, 33), (43, 19, 44, 34), (44, 19, 44, 35), (45, 20, 45, 36),
            (46, 20, 46, 38), (47, 21, 47, 40), (48, 21, 47, 41), (49, 22, 48, 42),
            (50, 22, 48, 43), (51, 22, 49, 44), (52, 22, 49, 45), (56, 23, 51, 49),
        ):
            self.check_question_graph(folder, f"D{number:02d}", question, solution,
                                      f"graph208_{graph:02d}.png")

    def test_derivative_navigation(self):
        self.check_limit_navigation("2.7_导数及变化率", "2.6_*/36_*.md", 34)

    def test_derivative_listings_and_exercises(self):
        folder = LIMITS / "2.7_导数及变化率"
        self.check_math_routes(LIMITS, "2.7", 34, (("rates207", "N", 35), ("graph207", "G", 34)))
        questions = (10, 18, 26, 38, 48, 56, 60)
        solutions = (4, 8, 10, 14, 16, 18, 22, 26, 30, 34, 38, 42, 48, 52, 56, 58, 59, 60)
        self.check_exercise_links(
            folder.name, "2.7 导数及变化率", exercise_groups("V", questions, solutions),
            len(questions), r"回查\[2\.7\.([1-9]) .+?\]\(0\1_", start=9, chapter=LIMITS)
        for tag, question, answer, number in (
            ("V15", 11, 21, 13), ("V16", 11, 21, 15), ("V17", 11, 22, 16),
            ("V18", 11, 22, 17), ("V38", 13, 27, 23), ("V53", 15, 31, 28),
            ("V54", 15, 31, 29),
        ):
            self.check_question_graph(folder, tag, question, answer, f"graph207_{number}.png")

    def test_derivative_formulas(self):
        self.check_limit_formulas(LIMITS / "2.7_导数及变化率")

    def test_infinity_formulas(self):
        self.check_limit_formulas(LIMITS / "2.6_无穷远处的极限与水平渐近线")

    def check_limit_navigation(self, dirname, previous_pattern, count):
        # 有效链接也可能跳过一课。独立用文件顺序核对章目录、页首和页末。
        folder = LIMITS / dirname
        unit, lesson = dirname.split("_", 1)
        chapter = (LIMITS.parent / "P02_极限与导数.md").read_text(encoding="utf-8")
        section = chapter.split(rf"## {unit}\_{lesson}" + "\n")[1].split("\n## ")[0]
        previous = next(LIMITS.glob(previous_pattern))
        pages = sorted(folder.glob("*.md"))
        self.assertEqual(len(pages), count)
        for number, page in enumerate(pages, 1):
            with self.subTest(page=page.name):
                prefix, title = page.stem.split("_", 1)
                self.assertEqual(prefix, f"{number:02d}")
                text = page.read_text(encoding="utf-8")
                self.assertEqual(text.splitlines()[0], rf"# {unit}.{number}\_{title}")
                path = page.relative_to(LIMITS.parent).as_posix()
                self.assertIn(f"[{unit}.{number} {title}]({path})", section)
                prior = previous.read_text(encoding="utf-8")
                for src, direction, target in ((prior, "下一页", page), (text, "上一页", previous)):
                    links = re.findall(rf"{direction}\s*\[.+?\]\(([^)]+)\)", src)
                    path = target.name if number > 1 else f"../{target.parent.name}/{target.name}"
                    self.assertEqual(links, [path, path])
            previous = page

    def test_limit_law_formulas(self):
        self.check_limit_formulas(LIMITS / "2.3_利用极限运算法则求极限")

    def test_strict_limit_formulas(self):
        self.check_limit_formulas(LIMITS / "2.4_极限的严格定义")

    def check_limit_formulas(self, folder):
        # 误将 TeX 的 \to、\begin、\frac 解释为转义字符会悄悄损坏公式。
        pages = sorted(folder.glob("*.md"))
        self.assertTrue(pages)
        for page in pages:
            with self.subTest(page=page.name):
                text = page.read_text(encoding="utf-8")
                self.assertNotRegex(text, r"[\x00-\x09\x0b-\x1f]")
                prose = re.sub(r"```.*?```", "", text, flags=re.S)
                self.assertEqual(prose.count("$$") % 2, 0)
                inline = re.sub(r"\$\$.*?\$\$", "", prose, flags=re.S)
                for line in inline.splitlines():
                    self.assertEqual(line.count("$") % 2, 0, line)
                for expr in re.findall(r"\$\$(.*?)\$\$|\$([^$\n]+)\$", prose, re.S):
                    math = "".join(expr)
                    self.assertNotRegex(math, r"(?<!\\)(?:sqrt|(?<!\\[dt])frac|lim_|begin\{|end\{)")
                    self.assertNotRegex(math, r"(?<!\\)(?:varepsilon|(?<!\\var)epsilon|delta|forall|exists)")
                    self.assertEqual(math.count("{"), math.count("}"), math)

    def test_math_rate_routes(self):
        routes = (("rates902", "N", 20), ("plots902", "G", 4), ("limits902", "S", 5))
        self.check_math_routes(LIMITS, "章末", 7, routes)

    def test_math_rate_answers(self):
        tags = ("R1", "D1", "P1", "R2", "D2", "P2", "S1")
        self.check_math_answers("章末", "极限、连续性与离散变化率", "67", tags,
                                chapter=LIMITS, case_section="第二篇 第2章")

    def test_math_rate_concept_links(self):
        targets = {"R1": (1, 1), "D1": (2, 4), "P1": (2, 3), "R2": (3, 2),
                   "D2": (3, 3), "P2": (5, 4), "S1": (4, 3)}
        self.check_math_concept_links(
            "章末_极限、连续性与离散变化率", "07", targets, chapter=LIMITS)

    def check_math_routes(self, chapter, unit, page_count, routes, *, page_order=None):
        prefixes = {}
        for name, route, count in routes:
            prefixes[name] = route
            with self.subTest(route=name):
                self.check_data_examples(unit, name, name, count, page_count, chapter=chapter)
                order = (page_order or {}).get(name)
                self.check_data_line_numbers(unit, name + ".m", count, chapter=chapter, order=order)
        # 每份脚本都从 01 开始。按同页的脚本顺序核对前缀，防止同号清单互换。
        for page in unit_pages(chapter, unit):
            with self.subTest(page=page.name):
                text = page.read_text(encoding="utf-8")
                links = re.findall(r"\]\(\.\./examples/(\w+)\.m\)【(\d+)】", text)
                sources = [(name, num) for name, num in links if name in prefixes]
                labels = [prefixes[name] + num for name, num in sources]
                self.assertEqual(re.findall(r"^\*\*清单 ([A-Z]+\d+)\s", text, re.M), labels)
                captions = re.findall(r"^\[图 ([A-Z]+\d+)\b(.*)$", text, re.M)
                self.assertEqual([label for label, _ in captions], labels)
                for (_, caption), (name, num) in zip(captions, sources):
                    self.assertIn(f"](../assets/{name}_{num}.png)", caption)
                    self.assertIn(f"[实测日志【{num}】](../assets/{name}.txt)", caption)

    def check_math_listings(self, unit, name, figure, page_number):
        self.check_data_examples(unit, name, name, 19, 7, chapter=FUNCTIONS)
        self.check_data_line_numbers(unit, name + ".m", 19, chapter=FUNCTIONS)
        self.check_math_figure(FUNCTIONS, unit, figure, page_number, 12)

    def check_math_figure(self, chapter, unit, figure, page_number, last_line):
        graph = (chapter / "examples" / figure).read_text(encoding="utf-8")
        page = next(chapter.glob(f"{unit}_*/{page_number}_*.md")).read_text(encoding="utf-8")
        excerpt = "\n".join(graph.splitlines()[6:last_line])
        self.assertIn(f"[{figure} 第 7～{last_line} 行](../examples/{figure})", page)
        self.assertIn(f"```matlab\n{excerpt}\n```", page)
        picture = Path(figure).with_suffix(".png").name
        self.assertTrue((chapter / "assets" / picture).is_file())
        self.assertRegex(page, rf"!\[[^\n]*\]\(\.\./assets/{re.escape(picture)}\)")

    def test_math_input_answers(self):
        self.check_math_answers("10.1", "三类输入", "45", ("R1", "D1", "P1", "S1"))

    def test_math_algebra_answers(self):
        self.check_math_answers("10.2", "精确量与化简", "67", ("R1", "D1", "P1", "P2", "P3"))

    def test_math_precision_answers(self):
        self.check_math_answers("10.3", "变量替换与精度", "67", ("R1", "D1", "P1", "P2", "P3"))

    def test_math_equation_answers(self):
        self.check_math_answers("10.4", "解代数方程", "78", ("R1", "D1", "P1", "P2", "P3", "P4"))

    def test_math_conversion_answers(self):
        self.check_math_answers("10.5", "公式转数值程序", "67", ("R1", "D1", "P1", "R2", "D2", "P2"))

    def test_math_domain_answers(self):
        tags = ("R1", "D1", "P1", "R2", "D2", "P2")
        self.check_math_answers("章末", "函数与定义域", "67", tags,
                                chapter=MODELS, case_section="第二篇 第1章")

    def test_math_equation_concept_links(self):
        targets = {"R1": (1, 2), "D1": (3, 1), "P1": (2, 3),
                   "P2": (4, 2), "P3": (5, 3), "P4": (6, 2)}
        self.check_math_concept_links("10.4_解代数方程", "08", targets)

    def test_math_conversion_concept_links(self):
        targets = {"R1": (1, 2), "D1": (2, 1), "P1": (2, 3),
                   "R2": (3, 3), "D2": (4, 2), "P2": (5, 1)}
        self.check_math_concept_links("10.5_公式转数值程序", "07", targets)

    def test_math_domain_concept_links(self):
        targets = {"R1": (1, 2), "D1": (2, 2), "P1": (3, 1),
                   "R2": (4, 1), "D2": (5, 2), "P2": (5, 3)}
        self.check_math_concept_links("章末_函数与定义域", "07", targets, chapter=MODELS)

    def check_math_concept_links(self, folder, answer_page, targets, *, chapter=FUNCTIONS):
        # 题解返回题面与返回知识点是两种跳转。核对每道题实际进入的主讲小节。
        module = chapter / folder
        text = (module / f"{answer_page}_练习解答.md").read_text(encoding="utf-8")
        answers = re.split(r"^## ", text, flags=re.M)[1:]
        self.assertEqual(len(answers), len(targets))
        for answer, (tag, (page, section)) in zip(answers, targets.items()):
            with self.subTest(tag=tag):
                self.assertRegex(answer, rf"^\(\d+\)\\_{tag} ")
                lesson = next(module.glob(f"{page:02d}_*.md"))
                title = next(line[3:] for line in lesson.read_text(encoding="utf-8").splitlines()
                             if line.startswith(f"## ({section})\\_"))
                links = re.findall(rf"\]\(([^)]+)\) · \[回到 {tag}\]", answer)
                self.assertEqual([unquote(link) for link in links],
                                 [lesson.name + "#" + title.replace("\\_", "_", 1)])

    def check_math_answers(self, unit, title, pages, tags, *, chapter=FUNCTIONS, case_section=None):
        folder = title.replace("：", "")
        module = chapter / f"{unit}_{folder}"
        question = module / f"0{pages[0]}_小结与练习.md"
        answer = module / f"0{pages[1]}_练习解答.md"
        cases = (PART.parent / "index" / "CASES.md").read_text(encoding="utf-8")
        heading = f"## {case_section or f'第一篇 {unit}'} {title}\n"
        self.assertEqual(cases.count(heading), 1, f"索引应有唯一的 {heading.strip()}")
        index = cases.split(heading)[1].split("\n## ")[0]
        for number, tag in enumerate(tags, start=1):
            for src, target, label, entry in (
                (question, answer, f"查看 {tag} 解答", "解答"),
                (answer, question, f"回到 {tag}", "题面"),
            ):
                with self.subTest(tag=tag, entry=entry):
                    text = src.read_text(encoding="utf-8")
                    matches = re.findall(rf"\[{label}\]\(([^)]+)\)", text)
                    self.assertEqual(len(matches), 1)
                    sections = re.split(r"^## ", text, flags=re.M)
                    section = sections[number + 1 if src == question else number]
                    self.assertRegex(section, rf"^\(\d+\)\\_{tag} ")
                    self.assertIn(f"[{label}]({matches[0]})", section)
                    page, anchor = unquote(matches[0]).split("#")
                    self.assertEqual(page, target.name)
                    position = number + 1 if target == question else number
                    self.assertTrue(anchor.startswith(f"({position})_{tag} "), anchor)
                    self.assertIn("## " + anchor.replace("_", r"\_", 1),
                                  target.read_text(encoding="utf-8").splitlines())
                    refs = re.findall(rf"\[{tag} {entry}\]\(([^)]+)\)", index)
                    path = target.relative_to(PART.parent).as_posix()
                    self.assertEqual([unquote(r) for r in refs], [f"../{path}#{anchor}"])

    def test_alarm_steps(self):
        # M 的清单从第一节到章末连续编号，按章节和页码顺读。
        chapter = PART / "M_alarm"
        self.check_data_examples("*", "alarm_steps", "alarm", 20, 9, chapter=chapter)
        self.check_data_line_numbers("*", "alarm_steps.m", 20, chapter=chapter)

    def test_alarm_function_sources(self):
        chapter = PART / "M_alarm"
        for page, name in (
            ("M.1_*/02_*.md", "placeFrames.m"),
            ("M.2_*/01_*.md", "firstLevel.m"),
            ("M.2_*/02_*.md", "mark_first.m"),
            ("M.3_*/02_*.md", "firstRun.m"),
        ):
            with self.subTest(page=page, file=name):
                lessons = list(chapter.glob(page))
                self.assertEqual(len(lessons), 1)
                source = (chapter / "examples" / name).read_text(encoding="utf-8").removesuffix("\n")
                text = lessons[0].read_text(encoding="utf-8")
                self.assertIn(source, [block.rstrip("\n") for block in LISTING.findall(text)])

    def test_alarm_mark_output(self):
        chapter = PART / "M_alarm"
        text = next(chapter.glob("M.2_*/02_*.md")).read_text(encoding="utf-8")
        record = (chapter / "assets" / "mark_first.txt").read_text(encoding="utf-8")
        self.assertEqual(record.splitlines()[1:], [">> mark_first", "1  1", "2  NaN"])
        self.assertIn("```text\n1  1\n2  NaN\n```", text)
        self.assertIn("(../assets/alarm_23.png)", text)
        self.assertIn("(../assets/mark_first.txt)", text)

    def check_data_line_numbers(self, unit, script, count, *, chapter=PART / "09_data", order=None):
        lines = (chapter / "examples" / script).read_text(encoding="utf-8").splitlines()
        links = re.compile(rf"\[{re.escape(script)} 第 (\d+)～(\d+) 行\]\(\.\./examples/{re.escape(script)}\)【(\d+)】")
        numbers = []
        for page in sorted(unit_pages(chapter, unit)):
            text = page.read_text(encoding="utf-8")
            for match in links.finditer(text):
                start, end, number = match.groups()
                numbers.append(int(number))
                with self.subTest(page=page.name, number=number):
                    start, end = int(start), int(end)
                    self.assertTrue(1 < start <= end <= len(lines))
                    self.assertTrue(lines[start - 2].startswith(f"%% 【{number}】"))
                    shown = LISTING.search(text, match.end())[1].rstrip("\n")
                    self.assertEqual(shown, "\n".join(lines[start - 1:end]))
        if order is not None:
            self.assertCountEqual(order, range(1, count + 1))
        self.assertEqual(numbers, list(order if order is not None else range(1, count + 1)))

    def test_import_inputs(self):
        chapter = PART / "09_data"
        examples = chapter / "examples"
        script = (examples / "imports93.m").read_text(encoding="utf-8")
        names = set(re.findall(r"""["']([^"'\n]+\.(?:csv|xlsx))["']""", "\n".join(statements(script))))
        self.assertEqual(names, {"id93.csv", "frames93.csv", "bench93.csv", "bad93.csv", "cells93.xlsx"})
        pages = [page.read_text(encoding="utf-8") for page in chapter.glob("9.3_*/*.md")]
        for name in sorted(names):
            with self.subTest(file=name):
                self.assertTrue((examples / name).is_file())
                linked = [p for p in pages if f"](../examples/{name})" in p]
                self.assertTrue(linked, "本节课文没有链接输入文件")
                if name.endswith(".csv"):
                    raw = (examples / name).read_text(encoding="utf-8").removesuffix("\n")
                    self.assertTrue(any(f"\n```text\n{raw}\n```\n" in p for p in linked),
                                    "链接所在课文缺少逐行一致的 CSV 原文")

    def test_import_workbook(self):
        # 直接查工作簿中的单元格。文本 0042 和设为四位显示的数值 42 看起来相同。
        with ZipFile(PART / "09_data/examples/cells93.xlsx") as book:
            def xml(name):
                return ElementTree.fromstring(book.read("xl/" + name))

            sheets = xml("workbook.xml").findall("{*}sheets/{*}sheet")
            self.assertEqual([s.get("name") for s in sheets], ["Info", "Meter"])
            targets = {r.get("Id"): r.get("Target") for r in xml("_rels/workbook.xml.rels")}
            rid = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"
            strings = [s.findtext("{*}t") for s in xml("sharedStrings.xml")]
            styles = xml("styles.xml")
            formats = {f.get("numFmtId"): f.get("formatCode") for f in styles.find("{*}numFmts")}
            values = {}
            for sheet in sheets:
                name = sheet.get("name")
                values[name] = {}
                for cell in xml(targets[sheet.get(rid)]).iterfind(".//{*}c"):
                    address = cell.get("r")
                    kind = cell.get("t", "n")
                    self.assertIn(kind, {"s", "n"})
                    self.assertIsNone(cell.find("{*}f"), f"{name}!{address} 应是原始数据")
                    value = cell.findtext("{*}v")
                    values[name][address] = strings[int(value)] if kind == "s" else float(value)
                    if name == "Meter" and address in {"B2", "B3"}:
                        style = styles.find("{*}cellXfs")[int(cell.get("s", "0"))]
                        self.assertNotEqual(style.get("applyNumberFormat"), "0")
                        self.assertEqual(formats.get(style.get("numFmtId")), "0000")
        self.assertEqual(values["Info"], {"A1": "item", "B1": "value", "A2": "run", "B2": 7})
        self.assertEqual(values["Meter"], {
            "A1": "tag", "B1": "shown", "C1": "V",
            "A2": "0042", "B2": 42, "C2": 0,
            "A3": "0043", "B3": 43, "C3": 5,
        })

    def check_data_examples(self, unit, name, prefix, count, page_count, *, chapter=PART / "09_data"):
        log = (chapter / f"assets/{name}.txt").read_text(encoding="utf-8")
        parts = re.split(r"^【(\d+)】[^\n]*\n", log, flags=re.M)
        self.assertEqual(parts[1::2], [f"{k:02d}" for k in range(1, count + 1)])
        pages = sorted(unit_pages(chapter, unit))
        self.assertEqual(len(pages), page_count)
        book = "\n".join(page.read_text(encoding="utf-8") for page in pages)
        code = (chapter / f"examples/{name}.m").read_text(encoding="utf-8")
        chunks = SECTION.split(code)
        self.assertEqual(chunks[1::2], parts[1::2])
        for num, source, output in zip(parts[1::2], chunks[2::2], parts[2::2]):
            with self.subTest(number=num):
                tag = f"](../examples/{name}.m)【{num}】"
                self.assertEqual(book.count(tag), 1)
                section = book.split(tag)[1].split(f"](../examples/{name}.m)【")[0]
                self.assertEqual(LISTING.search(section)[1].strip(), source.strip())
                picture = f"{prefix}_{num}.png"
                self.assertTrue((chapter / "assets" / picture).is_file())
                self.assertRegex(section, rf"!\[[^\n]*\]\(\.\./assets/{re.escape(picture)}\)")
                self.assertIn(f"[实测日志【{num}】](../assets/{name}.txt)", section)
                # 首行的缩进也要一致，否则数值正确的矩阵可能排错列。
                shown = re.search(r"^```text\n(.*?)^```", section, re.M | re.S)[1]
                self.assertEqual(shown.rstrip("\n"), output.rstrip("\n"))

    def test_object_results(self):
        self.check_graphics_results("8.1", "objects81", "g81")

    def test_plot_results(self):
        self.check_graphics_results("8.2", "plot82", "g82")

    def test_layers_results(self):
        self.check_graphics_results("8.3", "layers83", "g83")

    def test_samples_results(self):
        self.check_graphics_results("8.4", "samples84", "g84")

    def test_grids_results(self):
        self.check_graphics_results("8.5", "grids85", "g85")

    def test_labels_results(self):
        self.check_graphics_results("8.6", "labels86", "g86")

    def test_graphics_review_results(self):
        self.check_graphics_results("章末", "review87", "g8r")

    def test_delivery_results(self):
        chapter = PART / "08_graphics"
        log = (chapter / "assets" / "delivery8.txt").read_text(encoding="utf-8")
        blocks = [block.partition("\n") for block in log.rstrip("\n").split("\n\n")
                  if block.startswith("【")]
        self.assertEqual([block[0] for block in blocks], ["【读图一】", "【读图二】", "【双图】"])
        answers = chapter / "章末_小结与练习"
        pages = [next(answers.glob(pattern)) for pattern in ("04_*.md", "06_*.md")]
        echoes = []
        for page in pages:
            parts = page.read_text(encoding="utf-8").split("[实测日志](../assets/delivery8.txt)")
            for result in parts[1:]:
                echo = re.match(r"\s*```text\n(.*?)^```$", result, re.M | re.S)
                self.assertIsNotNone(echo, page.name)
                echoes.append(echo[1])
        self.assertEqual(echoes, [block[2] + "\n" for block in blocks])

    def check_graphics_results(self, section, stem, prefix):
        # 按源码节号查日志，逐次检验，包括解答中重用的清单。
        chapter = PART / "08_graphics"
        log = (chapter / "assets" / f"{stem}.txt").read_text(encoding="utf-8")
        source = (chapter / "examples" / f"{stem}.m").read_text(encoding="utf-8")
        headers = re.findall(r"^%% (【(\d+)】[^\n]+)", source, re.M)
        blocks = [block.partition("\n") for block in log.rstrip("\n").split("\n\n")
                  if block.startswith("【")]
        self.assertTrue(headers)
        self.assertEqual([title for title, _ in headers], [row[0] for row in blocks])
        expected = {number: row[2] for (_, number), row in zip(headers, blocks)}
        used = set()
        for page in chapter.glob(f"{section}_*/*.md"):
            text = page.read_text(encoding="utf-8")
            parts = re.split(rf"\(\.\./examples/{stem}\.m\)【(\d+)】", text)
            for number, body in zip(parts[1::2], parts[2::2]):
                with self.subTest(page=page.name, section=number):
                    used.add(number)
                    picture = f"{prefix}_{number}.png"
                    self.assertTrue((chapter / "assets" / picture).is_file())
                    self.assertRegex(body, rf"!\[[^\n]*\]\(\.\./assets/{re.escape(picture)}\)")
                    self.assertIn(f"[实测日志【{number}】](../assets/{stem}.txt)", body)
                    echo = re.search(r"^```text\n(.*?)^```$", body, re.M | re.S)
                    self.assertIsNotNone(echo)
                    self.assertEqual(echo[1], expected[number] + "\n")
        self.assertEqual(set(expected), used)

    def check_lesson_order(self, section, pages, lesson_count, figure_count):
        # 数字图号跨页连续。补充图如 1.6-A 不占正文的号。
        label = rf"图 {re.escape(section)}-(\d+)"
        captions = {}
        lessons = []
        for page in pages:
            text = page.read_text(encoding="utf-8")
            lessons.extend(re.findall(rf"^#{{1,2}} {re.escape(section)}\.(\d+)\\_", text, re.M))
            for num, image in re.findall(rf"^!\[{label}[^\n]*?\]\(([^)]+)\)", text, re.M):
                self.assertNotIn(num, captions, f"{section} 的图号 {num} 重复")
                with self.subTest(page=page.name, figure=num):
                    self.assertTrue((page.parent / unquote(image)).is_file(), image)
                captions[num] = page
        self.assertEqual(lessons, [str(i) for i in range(1, lesson_count + 1)], f"{section} 的小节次序")
        self.assertEqual(list(captions), [str(i) for i in range(1, figure_count + 1)])
        for page in pages:
            text = page.read_text(encoding="utf-8")
            for num, dest in re.findall(rf"\[{label}\]\(([^)#]+)", text):
                self.assertIn(num, captions)
                self.assertEqual(captions[num].resolve(), (page.parent / unquote(dest)).resolve())

    def test_desktop_guide_sources_and_navigation(self):
        chapter = PART / "00_intro"
        guide = chapter / "0.1_桌面工具手册"
        intro = (PART / "P00_认识MATLAB与第一次计算.md").read_text(encoding="utf-8")
        lessons = sorted(guide.glob("*.md"))
        self.assertEqual(len(lessons), 3)
        pictures = []
        for index, lesson in enumerate(lessons, 6):
            page = lesson.read_text(encoding="utf-8")
            self.assertTrue(page.startswith(f"# 0.1.{index}\\_"), lesson)
            self.assertIn(f"({lesson.relative_to(PART).as_posix()})", intro)
            pictures.extend(re.findall(r"!\[.*?\]\(\.\./assets/(desk_\d+\.png)\)", page))
        self.assertEqual(pictures, [f"desk_{i:02d}.png" for i in range(1, 11)])
        folder = chapter / "examples/measure"
        rows = lessons[1].read_text(encoding="utf-8").splitlines()
        by_name, by_content = set(), set()
        for source in folder.rglob("*.m"):
            name = source.relative_to(folder).as_posix()
            line = source.read_text(encoding="utf-8").strip()
            self.assertTrue(any(f"(../examples/measure/{name})" in row and f"`{line}`" in row
                                for row in rows), name)
            if "temp" in source.name:
                by_name.add(name)
            if "room" in line:
                by_content.add(name)
        self.assertEqual(by_name, {"sample_temp.m", "samples/room_temp.m"})
        self.assertEqual(by_content, {"show_delta.m", "samples/room_temp.m"})
        self.assertIn("-temp = 80;\n+temp = 50;", (chapter / "assets/desk_log.txt").read_text(encoding="utf-8"))

    def test_desktop_lookup(self):
        chapter = PART / "01_desktop"
        section = chapter / "1.3_打开已有程序"
        pages = [section / name for name in (
            "01_打开与运行.md", "02_定位同名文件.md", "03_表格与图窗.md",
            "04_图窗与坐标区.md", "05_运行脚本与核对结果.md")]
        self.check_lesson_order("1.3", pages, lesson_count=10, figure_count=20)
        # 用实际原文件逐段回查，避免桌面导读与磁盘脚本演变成两套示例。
        source = (PART / "00_intro/examples/cooling_demo.m").read_text(encoding="utf-8")
        lines = source.splitlines()
        sections = (
            ((3, 5), (8, 12), (13, 15), (18, 20)),
            ((23, 24), (25, 26), (27, 31), (32, 36), (37, 40), (42, 53), (54, 55)),
            ((3, 5), (8, 15), (23, 23)),
        )
        for page, spans in zip(pages[2:], sections):
            text = page.read_text(encoding="utf-8")
            blocks = LISTING.findall(text)
            for start, end in spans:
                with self.subTest(page=page.name, start=start):
                    self.assertIn("\n".join(lines[start - 1:end]), [s.rstrip() for s in blocks])
        log = (chapter / "assets/cooling_read.txt").read_text(encoding="utf-8")
        results = re.findall(r"^【末次读数 [^\n]+】\n(.*?)^去掉", log, re.M | re.S)
        self.assertEqual(len(results), 2)
        for page, count in zip((pages[2], pages[4]), (1, 2)):
            text = page.read_text(encoding="utf-8")
            for table in results[:count]:
                self.assertIn("```text\n" + table + "```", text)
        self.assertIn("30           27           27.5         -0.5", results[1])
        # 桌面课只读原脚本的标注循环，另写循环、定义函数和工程配置仍属后续专题。
        advanced = re.compile(
            r"(?im)(?:^|[;,])\s*(?:>>\s*)?(?:function|for|parfor)\b"
            r"|\b(?:matlab\.project\.|(?:openProject|createProject|addReference"
            r"|addStartupFile|addShutdownFile|addFile|addPath)\s*\()"
        )
        for page in pages:
            for block in LISTING.findall(page.read_text(encoding="utf-8")):
                if page == pages[3] and block.rstrip() == "\n".join(lines[41:53]):
                    continue
                self.assertNotRegex("\n".join(statements(block)), advanced, page.name)
        # 其他页中出现的同一段源码不能代替这次操作前的文件说明。
        for page, name, call in (
            (pages[0], "two/count_slots.m", "count_slots"),
            (pages[0], "read_pairs.m", "read_pairs"),
            (pages[1], "two/count_slots.m", "run('two/count_slots.m')"),
            (pages[1], "three/count_slots.m", "run('three/count_slots.m')"),
        ):
            blocks = [statements(b) for b in LISTING.findall(page.read_text(encoding="utf-8"))]
            source = (chapter / "examples" / name).read_text(encoding="utf-8")
            first_call = next((i for i, block in enumerate(blocks) if call in block), None)
            self.assertIsNotNone(first_call, f"{page.name} 缺少 {call}")
            self.assertIn(statements(source), blocks[:first_call], f"{call} 前缺少 {name}")
        # 对照四次实测的输入、输出和所在页。查找与按指定路径运行是两次操作。
        log = (chapter / "assets/lookup13.txt").read_text(encoding="utf-8")
        runs = re.split(r"^【(\d+)】(.+)\n", log, flags=re.M)
        self.assertEqual(runs[1::3], ["1", "2", "3", "4"])
        cases = [
            (pages[0], "read_missing", r"MATLAB:UndefinedFunction"),
            (pages[0], "read_again", r"y =\s+10\s+y =\s+10\s+y =\s+14"),
            (pages[1], "lookup_tree", r"three\s+count_slots\.m.+two\s+count_slots\.m"),
            (pages[1], "lookup_run", r"y =\s+12\s+y =\s+8"),
        ]
        for (page, picture, result), commands, output in zip(cases, runs[2::3], runs[3::3]):
            with self.subTest(lesson=page.name, picture=picture):
                text = page.read_text(encoding="utf-8")
                # 实测记录将分行输入写成一行，用中文逗号或分号隔开。
                inputs = [[line.removesuffix(";") for line in statements(b)] for b in LISTING.findall(text)]
                self.assertIn(re.split(r"[，;]\s*", commands), inputs)
                self.assertRegex(output, "(?s)" + result)
                self.assertIn(f"](../assets/{picture}.png)", text)
                self.assertIn("](../assets/lookup13.txt)", text)

    def check_project_sources(self, script, found):
        # 7.8 一段可调用多个文件，按入口逐文件核对，不能只检查一行“文件”标记。
        metrics = "slot_project/src/metrics/"
        helpers = [metrics + "slot_total.m", metrics + "private/slots_from_rows.m"]
        entry = ["slot_project/start_slots.m", *helpers]
        sources = {
            "01": ["read_pairs.m", "pair_trial.m"],
            "02": entry,
            "03": helpers,
            "04": ["count_records13.m", *helpers],
            "05": entry,
            "06": ["batches/two/count_slots.m", "batches/three/count_slots.m"],
        }
        chapter = script.parent.parent
        lesson = next(chapter.glob("7.8_*/01_*.md"))
        shared = {"01": next(chapter.glob("7.3_*/01_*.md")), "03": next(chapter.glob("7.3_*/02_*.md"))}
        parts = SECTION.split(script.read_text(encoding="utf-8"))
        self.assertEqual(parts[1::2], list(sources))
        for number, body in zip(parts[1::2], parts[2::2]):
            for page in ([lesson, shared[number]] if number in shared else [lesson]):
                with self.subTest(page=page.name, listing=number):
                    calls = [pos for p, pos in found[statements(body)] if p == page]
                    self.assertTrue(calls, "本页缺少完整调用清单")
                    for name in sources[number]:
                        key = statements((script.parent / name).read_text(encoding="utf-8"))
                        self.assertTrue(any(p == page and pos < min(calls) for p, pos in found[key]),
                                        f"调用之前缺少 {name} 的实现")

    def test_project_results(self):
        chapter = PART / "07_functions"
        examples, assets = chapter / "examples", chapter / "assets"
        pages = sorted(chapter.glob("7.8_*/*.md"))
        self.check_lesson_order("7.8", pages, lesson_count=2, figure_count=5)
        self.assertEqual(len(pages), 1)
        lesson = pages[0].read_text(encoding="utf-8")
        script = (examples / "projects78.m").read_text(encoding="utf-8")
        log = (assets / "projects78.txt").read_text(encoding="utf-8")
        records = re.split(r"^(【\d+】[^\n]+)\n", log, flags=re.M)
        self.assertEqual(records[1::2], re.findall(r"^%% (【\d+】.+)$", script, re.M))
        self.assertEqual(len(records[2::2]), 6)
        scope = next(chapter.glob("7.3_*/01_*.md")).read_text(encoding="utf-8")
        self.assertIn("```text\n" + records[2].rstrip("\n") + "\n```", scope)
        self.assertIn("](../assets/projects78_01.png)", scope)
        sections = re.split(r"\[projects78\.m 【(\d+)】\]\(\.\./examples/projects78\.m\)", lesson)
        self.assertEqual(sections[1::2], [f"{i:02d}" for i in range(1, 7)])
        for num, body, code, echo in zip(sections[1::2], sections[2::2],
                                         SECTION.split(script)[2::2], records[2::2]):
            with self.subTest(listing=num):
                source = LISTING.search(body)
                self.assertIsNotNone(source)
                self.assertEqual(statements(source[1]), statements(code))
                shown = re.search(r"^```text\n(.*?)^```$", body[source.end():], re.M | re.S)
                self.assertIsNotNone(shown)
                self.assertEqual(shown[1].rstrip("\n"), echo.rstrip("\n"))
                self.assertIn("](../assets/projects78.txt)", body)
                self.assertIn(f"](../assets/projects78_{num}.png)", body)
                self.assertTrue((assets / f"projects78_{num}.png").is_file())

    def test_desktop_projects(self):
        chapter = PART / "01_desktop"
        examples, assets = chapter / "examples", chapter / "assets"
        pages = sorted(chapter.glob("1.6_*/*.md"))
        self.assertEqual(len(pages), 7)
        self.check_lesson_order("1.6", pages, lesson_count=7, figure_count=6)
        lessons = [p.read_text(encoding="utf-8") for p in pages]
        archive = "\n".join(lessons[:3] + lessons[6:])
        projects = "\n".join(lessons[3:6])

        # 首次打开的入口和辅助函数与准备程序写入的内容、选读清单逐份核对。
        starter = (examples / "make_meter16.m").read_text(encoding="utf-8")
        self.assertIn(starter.rstrip(), [code.rstrip() for code in LISTING.findall(lessons[-1])])
        sources = [line for line in starter.splitlines() if line.strip().startswith("writelines([")]
        self.assertEqual(len(sources), 2)
        for page in lessons[:3]:
            for line in sources:
                self.assertIn("\n".join(re.findall(r'"([^"]+)"', line)), page)
        first = (assets / "meter_first16.txt").read_text(encoding="utf-8")
        self.assertIn("](../assets/meter_first16.txt)", lessons[0])
        self.assertRegex(first, r"(?s)【另起 MATLAB 进程】.*again =\s*8\s*NEW_SESSION PASS")
        self.assertRegex(first, r"(?s)answer =\s*8.*second =\s*14.*answer =\s*8.*未找到 'scale_temp'。.*again =\s*8")
        self.assertRegex(first, r"(?s)extract\\app_main\.m.*extract\\models\\scale_temp\.m.*fromArchive =\s*18")

        for i, record in [(0, "meter_first16"), (5, "project_move16")]:
            self.assertIn(f"](../assets/{record}.png)", lessons[i])
            self.assertIn(f"](../assets/{record}.txt)", lessons[i])
        moved = (assets / "project_move16.txt").read_text(encoding="utf-8")
        self.assertRegex(moved, r"(?sm)^(<lab>\\[^\n]+)\\App\\src\\desk13_app\.m\n"
                                r"\1\\Sensor\\lib\\desk13_sensor\.m\n.*"
                                r"z13 =\s*0\.8000\s+z13 =\s*0\.2500\s+MOVE PASS")

        # 创建与归档页按行号摘录，另两份工程的完整函数和启动脚本按源文件核对。
        lines = (examples / "meter_archive16.m").read_text(encoding="utf-8").splitlines()
        excerpts = re.findall(r"^\*\*第 (\d+)～(\d+) 行[^\n]+\n+```matlab\n(.*?)^```$", archive, re.M | re.S)
        self.assertEqual(len(excerpts), 4)
        for first, last, code in excerpts:
            self.assertEqual(code.splitlines(), lines[int(first) - 1:int(last)])
        listed = [statements(b) for b in LISTING.findall(projects)]
        for name in ("build_pair13.m", "templates/desk13_app.m", "templates/desk13_sensor.m",
                     "templates/desk13_app_init.m", "templates/desk13_sensor_init.m"):
            source = examples / "projects13" / name
            self.assertIn(statements(source.read_text(encoding="utf-8")), listed, name)
        # 目录内能看见文件、收录到工程、按名找到，分别有对应的操作与证据。
        panels = re.findall(r"!\[图 1\.6-([A-Z])[^]]*\]\(\.\./assets/(meter_desktop_\d+\.png)\)", archive)
        self.assertEqual([letter for letter, _ in panels], list("ABCDEFGHIJKLMN"))
        self.assertEqual(len(set(path for _, path in panels)), len(panels))
        for _, picture in panels:
            self.assertTrue((assets / picture).is_file(), picture)
        receipt = (assets / "meter_source16.txt").read_text(encoding="utf-8")
        self.assertIn("](../assets/meter_source16.txt)", archive)
        self.assertIn("](../../../tools/projects16/check_desktop_refs.m)", projects)
        self.assertIn(("check_desktop_refs",), listed)
        # 桌面手工输入的两个函数必须与批处理生成的两个文件一致。
        programs = [statements(block) for block in LISTING.findall(archive)]
        generated = [line for line in lines if line.strip().startswith("writelines([")]
        self.assertEqual(len(generated), 2)
        for command in generated:
            self.assertIn(tuple(re.findall(r'"([^"]+)"', command)), programs)
        self.assertRegex(receipt, r"(?m)^\s*1\s+1\s+1\s+0\s*$")
        self.assertRegex(receipt, r"(?s)MATLAB:UndefinedFunction.*models\\scale_temp\.m.*answer =\s*8.*未找到 'scale_temp'。\s*8")
        checks = [statements(b) for b in LISTING.findall(archive) if "ismember(fullfile(p.RootFolder,names),files)" in b]
        self.assertEqual(len(checks), 2)
        for block in checks:
            self.assertLess(block.index("files = string({p.Files.Path});"),
                            block.index("ismember(fullfile(p.RootFolder,names),files)"))

        for text, log_name, picture in (
            (archive, "meter_archive16", "meter_archive16"),
            (projects, "project_scope_test", "project13_01"),
            (projects, "project_refs", "project13_02"),
            (projects, "project_shadow", "project13_03"),
        ):
            with self.subTest(log=log_name):
                raw = (assets / f"{log_name}.txt").read_text(encoding="utf-8").rstrip("\n")
                self.assertIn(f"```text\n{raw}\n```", text)
                self.assertIn(f"](../assets/{log_name}.txt)", text)
                self.assertIn(f"](../assets/{picture}.png)", text)

    def test_desktop_inputs(self):
        chapter = PART / "01_desktop"
        examples = chapter / "examples"
        found = lesson_listings(chapter)
        for name, topics in {
            "two/count_slots.m": ["1.3"],
            "three/count_slots.m": ["1.3"],
            "sample_log.m": ["1.4", "1.5", "章末"],
            "double_count.m": ["1.4", "章末"],
            "replay_sections.m": ["1.4"],
            "sample_eight.m": ["章末"],
            "inspect_frames.m": ["章末"],
        }.items():
            key = statements((examples / name).read_text(encoding="utf-8"))
            for topic in topics:
                with self.subTest(file=name, section=topic):
                    self.assertTrue(any(p.parent.name.startswith(topic + "_") for p, _ in found[key]),
                                    "课文里的输入或语句与随书文件不同")
