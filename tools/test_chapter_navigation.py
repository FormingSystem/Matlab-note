"""按读者在 Markdown 中实际能点击的链接核对章节目录。"""
# SPDX-License-Identifier: Apache-2.0

import unittest
from urllib.parse import unquote

from markdown_it import MarkdownIt

from chapter_navigation import plan


CHAPTER = "Part01/04_math/README.md"
PAGE = "Part01/04_math/4.1_公式转写/01_乘积.md"
START = "**本页目录**"
MARKDOWN = MarkdownIt("commonmark").enable("table")


def destinations(text):
    return [
        unquote(item.attrGet("href"))
        for token in MARKDOWN.parse(text) if token.type == "inline"
        for item in token.children if item.type == "link_open"
    ]


class ChapterNavigationTest(unittest.TestCase):
    def updated(self, documents):
        original = documents.copy()
        changes = plan(documents)
        self.assertEqual(documents, original)
        self.assertTrue(changes.keys() <= documents.keys())
        for path, text in changes.items():
            self.assertNotEqual(text, original[path], path)
        merged = original | changes
        self.assertEqual(plan(merged), {}, "第二次生成不应产生修改")
        return merged

    def toc(self, page):
        marker = "**本章目录**" if "**本章目录**" in page else START
        self.assertEqual(page.count(marker), 1)
        return destinations(page.split(marker + "\n\n")[1].split("\n\n")[0])

    def test_chapter_and_lesson_use_distinct_numbering(self):
        pages = self.updated({
            CHAPTER: "# 第 4 章　数学函数\n\n## 4.1 公式转写\n\n## 4.2 对数\n",
            PAGE: "# 4.1.1 乘积\n\n## 先乘\n\n## 再除\n",
        })
        self.assertIn(r"# 第4章\_数学函数", pages[CHAPTER])
        self.assertIn(r"## 4.1\_公式转写", pages[CHAPTER])
        self.assertIn(r"# 4.1.1\_乘积", pages[PAGE])
        self.assertEqual(self.toc(pages[CHAPTER]), ["#4.1_公式转写", "#4.2_对数"])
        self.assertEqual(self.toc(pages[PAGE]), ["#(1)_先乘", "#(2)_再除"])

    def test_zero_chapter_uses_chapter_toc_and_real_section_numbers(self):
        book = "Part01/P00_认识MATLAB与第一次计算.md"
        outline = "Part01/大纲.md"
        pages = self.updated({
            book: "# 第 0 章 认识 MATLAB 与第一次计算\n\n"
                  "## 0.1 认识 MATLAB\n\n### 命令窗口\n\n## 0.2 第一次计算\n\n## 选读\n",
            outline: "# 第一篇\n\n🔴 [导论](P00_认识MATLAB与第一次计算.md#02-第一次计算)\n",
        })
        self.assertIn(r"# 第0章\_认识 MATLAB 与第一次计算", pages[book])
        self.assertIn("**本章目录**", pages[book])
        self.assertEqual(self.toc(pages[book]), ["#0.1_认识 MATLAB", "#0.2_第一次计算", "#选读"])
        self.assertEqual(destinations(pages[outline]), ["P00_认识MATLAB与第一次计算.md#0.2_第一次计算"])

    def test_lesson_link_uses_the_canonical_chapter_file(self):
        book = "Part01/P04_指数对数与公式.md"
        pages = self.updated({
            book: "# 第4章 指数、对数与公式\n\n## 4.1 公式\n\n## 章末练习\n",
            PAGE: "# 4.1.1 乘积\n\n[章目录](../../P04_指数对数与公式.md#41-公式)\n",
        })
        self.assertEqual(self.toc(pages[book]), ["#4.1_公式", "#章末练习"])
        self.assertEqual(destinations(pages[PAGE]), ["../../P04_指数对数与公式.md#4.1_公式"])

    def test_symbolic_chapter_and_lesson_use_first_part_numbering(self):
        outline = "Part01/大纲.md"
        book = "Part01/P10_数值函数与符号计算.md"
        lesson = "Part01/10_functions/10.1_三类输入/01_数值.md"
        pages = self.updated({
            outline: "# 第一篇\n\n[提纲](#101-三类输入) · "
                     "[正文](P10_数值函数与符号计算.md#101-三类输入)\n\n### 10.1 三类输入\n",
            book: "# 第10章 数值函数与符号计算\n\n## 10.1 三类输入\n\n## 10.2 精确量\n",
            lesson: "# 10.1.1 数值\n\n## 输入\n\n### 代入\n\n## 结果\n",
        })
        self.assertIn(r"# 第10章\_数值函数与符号计算", pages[book])
        self.assertEqual(self.toc(pages[book]), ["#10.1_三类输入", "#10.2_精确量"])
        self.assertIn(r"# 10.1.1\_数值", pages[lesson])
        self.assertEqual(self.toc(pages[lesson]), ["#(1)_输入", "#1)_代入", "#(2)_结果"])
        self.assertEqual(destinations(pages[outline]),
                         ["#101-三类输入", "P10_数值函数与符号计算.md#10.1_三类输入"])

    def test_same_section_number_in_each_part_has_its_own_target(self):
        chapters = (
            ("Part01", "桌面", "命令窗口"),
            ("Part02", "函数与模型", "函数"),
            ("Part03", "矩阵与方程组", "方程组"),
        )
        docs = {}
        for part, title, section in chapters:
            docs[f"{part}/P01_{title}.md"] = f"# 第 1 章 {title}\n\n## 1.1 {section}\n\n## 章末练习\n"
            docs[f"{part}/大纲.md"] = f"# 大纲\n\n[第一节](P01_{title}.md#11-{section})\n"
        pages = self.updated(docs)
        for part, title, section in chapters:
            with self.subTest(part=part):
                self.assertEqual(self.toc(pages[f"{part}/P01_{title}.md"]), [f"#1.1_{section}", "#章末练习"])
                self.assertEqual(destinations(pages[f"{part}/大纲.md"]), [f"P01_{title}.md#1.1_{section}"])

    def test_wrong_math_chapter_or_section_is_rejected(self):
        book = "Part02/P01_函数.md"
        lesson = "Part02/01_models/1.1_输入/01_数值.md"
        for path, source, error in (
            (book, "# P01 函数", "章标题应以 第1章_"),
            (book, "# 第1章 函数\n\n## P01.01 输入", "不属于第1章"),
            (book, "# 第1章 函数\n\n## 1.01 输入", "节号不补零"),
            (lesson, "# 1.2.1 数值", "不属于 1.1 节"),
            (lesson, "# P01.01.1 数值", "不属于 1.1 节"),
            ("Part03/P01_矩阵.md", "# 第2章 矩阵", "章标题应以 第1章_"),
        ):
            with self.subTest(source=source), self.assertRaisesRegex(ValueError, error):
                plan({path: source + "\n"})

    def test_book_chapter_must_match_filename_and_section_number(self):
        for source, message in [
            ("# 第1章 计算", "章标题应以 第0章"),
            ("# 导论 计算", "章标题应以 第0章"),
            ("# 第0章 测量", "文件名与章标题不一致"),
            ("# 第0章 计算\n\n## 1.1 开始", "不属于第0章"),
            ("# 第0章 计算\n\n## 0.1 开始\n\n## 0.1 输入", "0.1 重复"),
        ]:
            with self.subTest(source=source), self.assertRaisesRegex(ValueError, message):
                plan({"Part01/P00_计算.md": source + "\n"})

    def test_nested_counters_restart_under_each_parent(self):
        source = (
            "# 4.1.1 乘积\n\n## 数值\n\n### 标量\n\n#### 正数\n\n#### 负数\n\n"
            "### 数组\n\n#### 行向量\n\n## 单位\n\n### 换算\n\n#### 毫安\n"
        )
        page = self.updated({PAGE: source})[PAGE]
        self.assertIn(r"### 2)\_数组", page)
        self.assertIn(r"#### b)\_负数", page)
        self.assertEqual(self.toc(page), [
            "#(1)_数值", "#1)_标量", "#a)_正数", "#b)_负数",
            "#2)_数组", "#a)_行向量", "#(2)_单位", "#1)_换算", "#a)_毫安",
        ])

    def test_published_numbers_continue_across_page_boundary(self):
        path = "Part01/01_desktop/1.2_工作区与清屏/02_删除变量与重放.md"
        source = "# 删除变量与重放\n\n## 1.2.4 移除输入\n\n## 1.2.5 重算\n"
        page = self.updated({path: source})[path]
        self.assertEqual(self.toc(page), ["#1.2.4_移除输入", "#1.2.5_重算"])

    def test_links_resolve_by_target_and_not_only_by_fragment(self):
        home = (
            "# 入口\n\n[本章](Part01/04_math/README.md#41-公式转写)\n\n"
            "[本课](Part01/04_math/4.1_公式转写/01_乘积.md#次序)\n\n"
            "[旧版](review/README.md#次序)\n\n[站外](https://example.org/a#次序)\n"
        )
        old = "# 旧版\n\n## 次序\n"
        pages = self.updated({
            CHAPTER: "# 第 4 章 数学函数\n\n## 4.1 公式转写\n\n## 4.2 对数\n",
            PAGE: "# 4.1.1 乘积\n\n[章目录](../README.md#41-公式转写)\n\n## 次序\n\n## 检验\n",
            "README.md": home,
            "review/README.md": old,
        })
        self.assertEqual(destinations(pages["README.md"]), [
            CHAPTER + "#4.1_公式转写", PAGE + "#(1)_次序",
            "review/README.md#次序", "https://example.org/a#次序",
        ])
        self.assertIn("../README.md#4.1_公式转写", destinations(pages[PAGE]))
        self.assertEqual(pages["review/README.md"], old)

    def test_operators_in_heading_are_not_table_separators(self):
        source = "# 4.1.1 乘积\n\n## 条件 `&`、`|` 和 `||`\n\n## `A(1)` 的值\n"
        page = self.updated({PAGE: source})[PAGE]
        self.assertEqual(self.toc(page), ["#(1)_条件 &、| 和 ||", "#(2)_A(1) 的值"])
        self.assertNotIn(r"\|", page)

    def test_code_examples_and_document_id_survive_link_rewrite(self):
        literal = (
            "```matlab\n% [示例](#次序)\nx = 2*3;\n```\n\n"
            "~~~text\n## 不要编入目录\n[结果](#次序)\n~~~\n\n"
            "<!-- id: book.math.lesson -->"
        )
        page = self.updated({PAGE: (
            "# 4.1.1 乘积\n\n[真实链接](#次序) 与 `[源写法](#次序)`\n\n"
            "## 次序\n\n## 验算\n\n" + literal + "\n"
        )})[PAGE]
        self.assertEqual(self.toc(page), ["#(1)_次序", "#(2)_验算"])
        self.assertEqual(destinations(page).count("#(1)_次序"), 2)
        self.assertIn("`[源写法](#次序)`", page)
        self.assertIn(literal, page)

    def test_exercise_labels_survive_and_answer_link_lands_on_question(self):
        folder = "Part01/04_math/章末_小结与练习/"
        question, answer = folder + "03_编程练习.md", folder + "06_编程练习解答.md"
        pages = self.updated({
            question: "# 第 4 章　编程练习\n\n## 编程题\n\n### P1 校正\n\n### P2 复算\n",
            answer: "# 第 4 章　编程练习解答\n\n## 解答\n\n[返回 P2](03_编程练习.md#p2-复算)\n",
        })
        target, = [href for href in self.toc(pages[question]) if "P2 复算" in href]
        self.assertIn("03_编程练习.md" + target, destinations(pages[answer]))
        self.assertIn("[返回 P2]", pages[answer])

    def test_stale_toc_is_replaced_without_touching_surrounding_text(self):
        page = self.updated({PAGE: "# 4.1.1 乘积\n\n## 输入\n\n## 输出\n\n保留正文。\n"})[PAGE]
        stale = page.replace("[(1) 输入](#%281%29_输入)", "[旧条目](#旧标题)")
        self.assertNotEqual(stale, page)
        self.assertEqual(self.updated({PAGE: stale})[PAGE], page)

    def test_rename_uses_last_toc_for_cross_file_callers(self):
        old = self.updated({PAGE: "# 4.1.1 乘积\n\n## 前提\n\n## 计算\n"})
        old["README.md"] = "[查计算](" + PAGE + "#%282%29_计算)\n"
        old[PAGE] = old[PAGE].replace(r"## (2)\_计算", r"## (2)\_乘法")
        self.assertEqual(destinations(self.updated(old)["README.md"]), [PAGE + "#(2)_乘法"])

    def test_duplicate_heading_cannot_silently_redirect_a_reader(self):
        with self.assertRaisesRegex(ValueError, "歧义"):
            plan({PAGE: "# 4.1.1 乘积\n\n[入口](#验证)\n\n## 验证\n\n## 验证\n"})

    def test_broken_reference_and_repeated_subheadings_are_diagnosed(self):
        with self.assertRaisesRegex(ValueError, "不存在"):
            plan({PAGE: "# 4.1.1 乘积\n\n[返回](#遗漏)\n\n## 验算\n"})
        with self.assertRaisesRegex(ValueError, "重名"):
            plan({PAGE: "# 4.1.1 乘积\n\n## 甲\n\n### 示例\n\n## 乙\n\n### 示例\n"})

    def test_chapter_with_handwritten_index_keeps_one_index(self):
        source = "# 第 4 章 数学函数\n\n## 本章目录\n\n[乘积](01.md)\n\n## 4.1 乘积\n"
        page = self.updated({CHAPTER: source})[CHAPTER]
        self.assertEqual(page.count("本章目录"), 1)
        self.assertIn("[乘积](01.md)", page)

    def test_alphabetic_numbering_after_z_and_code_underscore(self):
        body = "".join(f"#### 第{i}题\n\n" for i in range(1, 28))
        page = self.updated({PAGE: "# 4.1.1 乘积\n\n## `run_test`\n\n### 变式\n\n" + body})[PAGE]
        self.assertIn(r"#### aa)\_第27题", page)
        self.assertIn("`run_test`", page)

    def test_do_not_overwrite_notes_inside_directory(self):
        with self.assertRaisesRegex(ValueError, "手写内容"):
            plan({PAGE: "# 4.1.1 乘积\n\n**本页目录**\n\n- [甲](#甲)\n读者批注\n\n## 甲\n"})

    def test_neighbouring_section_number_cannot_be_silently_inherited(self):
        with self.assertRaisesRegex(ValueError, "不属于 4.1 节"):
            plan({PAGE: "# 4.10.1 错位\n\n## 检查\n"})
