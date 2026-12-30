"""在隔离的 Git 仓库验证文档检查器，不改变项目索引。"""
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from urllib.parse import unquote

from chapter_navigation import PARSER, visible


ROOT = Path(__file__).resolve().parents[1]
NOTE = "P01_arrays/README.md"
QUESTION = "P01_arrays/Q01_两个数"
HANDOFF = "M_首次报警能否确定.md"
HANDOFF_TITLE = r"综合实验\_首次报警能否确定"


class TextbookOutlineTests(unittest.TestCase):
    def test_printed_chapter_and_section_order(self):
        # 按原书顺序登记章名和节数。回归检查不依赖本机 PDF 或其文字副本。
        books = {
            "Part02": (
                ("函数与模型", 5), ("极限与导数", 8), ("求导法则", 11), ("导数的应用", 9),
                ("积分", 5), ("积分的应用", 5), ("积分技巧", 8), ("积分的进一步应用", 5),
                ("微分方程", 6), ("参数方程与极坐标", 6), ("序列、级数与幂级数", 11),
                ("向量与空间几何", 6), ("向量函数", 4), ("偏导数", 8), ("多重积分", 9),
                ("向量微积分", 10),
            ),
            "Part03": (
                ("矩阵与方程组", 6), ("行列式", 3), ("向量空间", 6), ("线性变换", 3),
                ("正交性", 7), ("特征值", 8), ("数值线性代数", 7),
            ),
        }
        for part, chapters in books.items():
            with self.subTest(part=part):
                outline = (ROOT / part / "大纲.md").read_text(encoding="utf-8-sig")
                tokens = PARSER.parse(outline)
                titles, sections = [], []
                # 读取可见文字，章名或节号改为正文链接后仍应识别。
                for i, token in enumerate(tokens):
                    if token.type == "heading_open" and token.tag == "h2":
                        title = visible(tokens[i + 1]).strip()
                        if re.match(r"第\s*\d+\s*章", title):
                            titles.append(title)
                            sections.append([])
                    elif token.type == "tr_open" and tokens[i + 1].type == "td_open":
                        number = visible(tokens[i + 2]).strip()
                        if re.fullmatch(r"\d+\.\d+", number):
                            self.assertTrue(sections, f"{number} 缺少章标题")
                            sections[-1].append(number)
                self.assertEqual(titles, [f"第{n}章　{name}" for n, (name, _) in enumerate(chapters, 1)])
                for n, (name, count) in enumerate(chapters, 1):
                    with self.subTest(chapter=name):
                        self.assertEqual(sections[n - 1], [f"{n}.{j}" for j in range(1, count + 1)])

    @staticmethod
    def rows(name):
        """解析表格的可见单元格，保留反查链接，用节号检查落点。"""
        tokens = PARSER.parse((ROOT / name).read_text(encoding="utf-8-sig"))
        for i, token in enumerate(tokens):
            if token.type == "tr_open":
                row, links = [], []
            elif token.type == "td_open":
                cell = tokens[i + 1]
                row.append(visible(cell).strip())
                links.extend((cell.children[k + 1].content, unquote(child.attrGet("href")))
                             for k, child in enumerate(cell.children) if child.type == "link_open")
            elif token.type == "tr_close" and row:
                yield row, links

    def test_supplements_follow_their_sections(self):
        for part, expected in (("Part02", 40), ("Part03", 41)):
            section, count, reviews = "", 0, 0
            for row, _ in self.rows(f"{part}/大纲.md"):
                if re.fullmatch(r"\d+\.\d+", row[0]):
                    section = row[0]
                    first = int(row[2])
                    if section != "16.10":
                        practice = int(row[3])
                        self.assertLessEqual(first, practice, section)
                elif row[0] == "选读":
                    self.assertEqual(part, "Part02")
                    self.assertEqual(re.findall(r"\d+\.\d+", row[4]), [section])
                    self.assertGreaterEqual(int(row[2]), practice, section)
                    count += 1
                elif row[0] == "节内应用":
                    self.assertEqual(part, "Part03")
                    self.assertEqual(row[1], "§" + section)
                    pages = [int(p) for p in re.findall(r"（(\d+)）", row[4])]
                    self.assertTrue(pages, section)
                    self.assertEqual(pages[0], int(row[2]), section)
                    self.assertTrue(all(first <= p <= practice for p in pages), section)
                    count += len(pages)
                elif row[0] == "复习":
                    reviews += 1
                    self.assertEqual(row[1], f"第{reviews}章练习")
                    self.assertRegex(row[4], r"MATLAB 练习.*测试题 A.*测试题 B")
            self.assertEqual(count, expected, part)
            if part == "Part03":
                self.assertEqual(reviews, 7)

    def test_lay_index_points_to_leon_sections_in_the_right_chapter(self):
        leon = {row[0] for row, _ in self.rows("Part03/大纲.md")}
        numbers, extra = [], []
        for row, links in self.rows("index/BOOKS.md"):
            if not re.fullmatch(r"\d+\.\d+", row[0]):
                continue
            numbers.append(row[0])
            if row[3] == "无对应专节":
                extra.append(row[0])
                continue
            destinations = [(label[1:], href) for label, href in links if label.startswith("§")]
            self.assertTrue(destinations, row[0])
            for section, href in destinations:
                self.assertIn(section, leon, row[0])
                ch = section.split(".")[0]
                self.assertTrue(href.startswith(f"../Part03/大纲.md#第{ch}章"), (row[0], section, href))
        counts = (10, 9, 3, 9, 8, 8, 5, 6)
        self.assertEqual(numbers, [f"{n}.{j}" for n, count in enumerate(counts, 1)
                                   for j in range(1, count + 1)])
        self.assertEqual(extra, ["7.3", "8.1", "8.2", "8.3", "8.4", "8.5", "8.6"])


class repository_test(unittest.TestCase):
    def setUp(self):
        cache = ROOT / ".cache"
        cache.mkdir(exist_ok=True)
        temp = TemporaryDirectory(dir=cache, prefix="check_notes_")
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        subprocess.run(["git", "init", "--quiet"], cwd=self.root, check=True)
        (self.root / "tools").mkdir()
        for script in ("check_repository.py", "chapter_navigation.py"):
            shutil.copyfile(ROOT / "tools" / script, self.root / "tools" / script)
        self.page("README.md", f"<!-- id: home -->\n\n| 进度 | 专题 |\n| --- | --- |\n| 🔴 | [数组]({NOTE}#测试) |")
        self.page("AGENTS.md", "协作约定")
        self.page(NOTE, "[练习](Q01_两个数/题目.md)\n\n```matlab\n% [代码示意](missing.m)\n<!-- id: home -->\n```")
        self.page(f"{QUESTION}/题目.md", "[题解](题解.md)")
        self.page(f"{QUESTION}/题解.md", "[练习](题目.md) · [代码](Q01.m)")
        (self.root / QUESTION / "Q01.m").write_text("1 + 2\n", encoding="utf-8")
        self.assets = self.root / "P01_arrays/assets"
        self.assets.mkdir()

    def page(self, name, body, title="测试"):
        file = self.root / name
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(f"# {title}\n\n{body}\n", encoding="utf-8")

    def check(self, expected=None):
        result = subprocess.run(
            [sys.executable, "-X", "utf8", "-B", "check_repository.py"],
            cwd=self.root / "tools", capture_output=True, encoding="utf-8",
        )
        self.assertEqual(result.returncode, int(expected is not None), result.stdout + result.stderr)
        if expected:
            self.assertIn(expected, result.stderr)

    def book(self):
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/大纲.md)")
        self.page("Part01/大纲.md", "| 进度 | 章 |\n| --- | --- |\n| 🟡 | [导论](P00_计算.md) |")
        self.page("Part01/P00_计算.md", "[大纲](大纲.md) · [练习](00_intro/0.1_计算/01_练习.md)", r"第0章\_计算")
        self.page("Part01/00_intro/0.1_计算/01_练习.md", "[章目录](../../P00_计算.md)", r"0.1\_练习")

    def test_flat_chapter_requires_outline_and_progress(self):
        self.book()
        self.check()
        self.page("Part01/大纲.md", "[导论](P00_计算.md)")
        self.check("P00_计算.md — 首页缺少带进度")
        (self.root / "Part01/大纲.md").unlink()
        self.check("缺少篇目录 Part01/大纲.md")

    def test_split_chapter_starts_at_one_and_keeps_sections_consecutive(self):
        # 即使章文件有 1.1，资料目录从 1.2 起也会让按文件夹顺读的人漏课。
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/大纲.md)")
        self.page("Part01/大纲.md", "🟢 [第 1 章　桌面](P01_桌面.md)")
        links = ["[大纲](大纲.md)"]
        for section, page, error in (
            ("1.2_清屏", "01_清屏", "缺少 1.1 分节目录"),
            ("1.1_历史", "01_输入", None),
            ("1.1_历史", "02_调出", None),
            ("1.4_脚本", "01_保存", "缺少 1.3 分节目录"),
            ("1.3_文件", "01_打开", None),
            ("1.2_重复", "01_清屏", "节号 1.2 重复"),
        ):
            path = f"01_desktop/{section}/{page}.md"
            links.append(f"[课文]({path})")
            self.page(f"Part01/{path}", "[章目录](../../P01_桌面.md)", section.replace("_", r"\_"))
            self.page("Part01/P01_桌面.md", " · ".join(links) + "\n\n## 1.1\\_历史", r"第1章\_桌面")
            self.check(error)

    def test_flat_chapter_requires_a_direct_link_to_every_lesson(self):
        self.book()
        self.page("Part01/00_intro/0.1_计算/01_练习.md", "[下一课](02_读数.md)", r"0.1\_练习")
        self.page("Part01/00_intro/0.1_计算/02_读数.md", "读数", r"0.1\_读数")
        self.check("Part01/P00_计算.md — 章目录缺少直达课文 Part01/00_intro/0.1_计算/02_读数.md")

    def test_outline_must_be_reachable_and_match_label_to_number(self):
        self.book()
        self.page("Part01/大纲.md", "🟢 [第 1 章　桌面](P00_计算.md)")
        self.check("链接章号与目标不符")
        self.page("Part01/大纲.md", "🟢 [P00 计算](P00_计算.md)")
        self.page("README.md", f"🔴 [数组]({NOTE})")
        self.check("Part01/大纲.md — 从首页无法到达")

    def test_reader_can_return_to_chapter_and_outline_without_a_detour(self):
        self.book()
        self.page("Part01/00_intro/0.1_计算/01_练习.md", "[篇目录](../../大纲.md)", r"0.1\_练习")
        self.check("缺少返回章文件 Part01/P00_计算.md")
        self.page("Part01/00_intro/0.1_计算/01_练习.md", "[章](../../P00_计算.md) · [篇](../../大纲.md)", r"0.1\_练习")
        self.page("Part01/P00_计算.md", "[练习](00_intro/0.1_计算/01_练习.md)", r"第0章\_计算")
        self.check("P00_计算.md — 缺少返回 Part01/大纲.md")

    def test_adjacent_chapters_require_both_directions(self):
        self.book()
        self.page("Part01/大纲.md", "🔴 [导论](P00_计算.md)\n\n🟡 [桌面](P01_桌面.md)\n\n🟢 [变量](P02_变量.md)")
        self.page("Part01/P00_计算.md", "[篇](大纲.md) · [练习](00_intro/0.1_计算/01_练习.md) · "
                  "[下一章](P01_桌面.md)", r"第0章\_计算")
        self.page("Part01/P02_变量.md", "[篇](大纲.md) · [上一章](P01_桌面.md)", r"第2章\_变量")
        middle = "Part01/P01_桌面.md"
        self.page(middle, "[篇](大纲.md) · [上一章](P00_计算.md) · [下一章](P02_变量.md)", r"第1章\_桌面")
        self.check()
        self.page(middle, "[篇](大纲.md) · [下一章](P02_变量.md)", r"第1章\_桌面")
        self.check("缺少直达上一章 Part01/P00_计算.md")
        self.page(middle, "[篇](大纲.md) · [上一章](P00_计算.md)", r"第1章\_桌面")
        self.check("缺少直达下一章 Part01/P02_变量.md")

    def test_no_second_entry_or_loose_chapter_page(self):
        self.book()
        for path, message in [
            ("Part01/README.md", "第一篇只保留"),
            ("Part01/cooling.md", "第一篇只保留"),
            ("Part01/草稿.txt", "第一篇只保留"),
            ("Part01/00_intro/README.md", "章资料目录根下不放散页"),
            ("Part01/00_intro/cooling.md", "章资料目录根下不放散页"),
        ]:
            with self.subTest(path=path):
                self.page(path, "另一个入口")
                self.check(f"{path} — {message}")
                (self.root / path).unlink()

    def test_missing_unknown_and_duplicate_chapter_number(self):
        self.book()
        self.page("Part01/P00_其他章.md", "重复", r"第0章\_其他章")
        self.check("章号 P00 重复")
        (self.root / "Part01/P00_其他章.md").unlink()
        for name in ["P0_计算.md", "P99_计算.md"]:
            self.page("Part01/" + name, "章号错误")
            self.check("Pxx_章名.md 编号")
            (self.root / "Part01" / name).unlink()
        (self.root / "Part01/P00_计算.md").unlink()
        self.check("00_intro — 缺少 Part01/P00_章名.md")

    def test_unknown_chapter_folders_cannot_reintroduce_old_or_unregistered_numbers(self):
        self.book()
        self.page("Part01/大纲.md", "🔴 [导论](P00_计算.md)\n\n🟡 [变量](P02_变量.md)")
        self.page("Part01/P02_变量.md", "[篇](大纲.md) · [变量](02_basics/2.1_变量/01_变量.md)", r"第2章\_变量")
        self.page("Part01/02_basics/2.1_变量/01_变量.md", "[返回](../../P02_变量.md)", r"2.1\_变量")
        self.check()
        for folder in ("02_statements", "02_其他", "99_extra", "P08_graphics", "3_临时", "草稿"):
            with self.subTest(folder=folder):
                # 只有深层文件，不能靠识别 README 或两位数字前缀发现它。
                path = f"Part01/{folder}/examples/data.txt"
                self.page(path, "旧版数据")
                self.check(f"Part01/{folder} — 第一篇未登记的资料目录")
                (self.root / path).unlink()
        self.check()

    def test_chapter_requires_direct_entry_even_if_reachable(self):
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/README.md)")
        self.page("Part01/README.md", "🔴 [综合实验](M_alarm/README.md)")
        self.page("Part01/M_alarm/README.md", "[第一课](01.md)")
        self.page("Part01/M_alarm/01.md", "[下一课](02.md)")
        self.page("Part01/M_alarm/02.md", "[章目录](README.md)")
        self.check("章目录缺少直达课文 Part01/M_alarm/02.md")
        self.page("Part01/M_alarm/README.md", "[第一课](01.md) · [第二课](02.md)")
        self.check()

    def test_handoff_requires_its_own_progress_entry(self):
        self.page("Part01/README.md", "[综合实验](M_alarm/README.md)")
        self.page("Part01/M_alarm/README.md", "如何判断首次报警")
        self.check("Part01/M_alarm/README.md — 首页缺少带进度的专题链接")

    def test_nested_lessons_are_checked_for_reachability(self):
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/README.md)")
        self.page("Part01/README.md", "🔴 [综合实验](M_alarm/README.md)")
        self.page("Part01/M_alarm/README.md", "综合实验")
        self.page("Part01/M_alarm/M.1_证据/01_观察.md", "起点", r"M.1\_观察")
        self.check("Part01/M_alarm/M.1_证据/01_观察.md — 从首页无法到达")
        self.page("Part01/M_alarm/README.md", "[观察](M.1_证据/01_观察.md)")
        self.check()

    def handoff(self):
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/大纲.md)")
        self.page("Part01/大纲.md", f"🔴 [第 9 章](P09_表.md) · 🟡 [综合实验]({HANDOFF})")
        self.page("Part01/P09_表.md", f"[篇](大纲.md) · [下一章]({HANDOFF})", r"第9章\_表")
        self.page("Part01/" + HANDOFF, "[篇](大纲.md) · [上一章](P09_表.md)", HANDOFF_TITLE)

    def test_handoff_chapter_toc_and_links(self):
        self.handoff()
        pages = []
        for n, title in enumerate(("证据", "文件", "增量"), 1):
            path = f"M_alarm/M.{n}_{title}/01_计算.md"
            pages.append(f"## M.{n} {title}\n\n[课文]({path})")
            self.page("Part01/" + path, f"[章目录](../../{HANDOFF})", rf"M.{n}.1\_计算")
        end = "M_alarm/章末_小结与练习/01_小结与练习.md"
        pages.append(f"## 章末\n\n[小结]({end})")
        self.page("Part01/" + end, f"[返回](../../{HANDOFF}#章末)\n\n## 复习\n\n## 练习",
                  r"综合实验\_小结与练习")
        self.page("Part01/" + HANDOFF, "[篇](大纲.md) · [上一章](P09_表.md)\n\n" +
                  "\n\n".join(pages), HANDOFF_TITLE)
        subprocess.run([sys.executable, "-X", "utf8", "-B", "tools/chapter_navigation.py", "--write"],
                       cwd=self.root, check=True, capture_output=True)
        chapter = (self.root / "Part01" / HANDOFF).read_text(encoding="utf-8")
        self.assertIn("**本章目录**", chapter)
        self.assertIn("[M.3 增量](#M.3_增量)", chapter)
        self.assertIn("[章末](#章末)", chapter)
        self.assertIn("**本页目录**", (self.root / "Part01" / end).read_text(encoding="utf-8"))
        self.check()
        self.page("Part01/" + end, "[篇](../../大纲.md)", r"综合实验\_小结与练习")
        self.check("缺少返回章文件 Part01/" + HANDOFF)
        (self.root / "Part01/M_alarm/M.2_文件/01_计算.md").unlink()
        self.check("缺少 M.2 分节目录")

    def test_handoff_replaces_the_old_directory_entry(self):
        self.handoff()
        self.check()
        self.page("Part01/M_alarm/README.md", "旧入口")
        self.check("M_alarm/README.md — 章资料目录根下不放散页")
        (self.root / "Part01/M_alarm/README.md").unlink()
        self.page("Part01/M_旧稿.md", "[篇](大纲.md)", r"综合实验\_旧稿")
        self.check("章号 M 重复")
        (self.root / "Part01/M_旧稿.md").unlink()
        self.page("Part01/M_alarm/M.1_证据/01_观察.md", "起点", r"M.1\_观察")
        self.check("章目录缺少直达课文 Part01/M_alarm/M.1_证据/01_观察.md")
        (self.root / "Part01" / HANDOFF).unlink()
        self.check("M_alarm — 缺少 Part01/M_章名.md")

    def test_handoff_pagination_and_outline_labels(self):
        self.handoff()
        self.page("Part01/P09_表.md", "[篇](大纲.md)", r"第9章\_表")
        self.check("缺少直达下一章 Part01/" + HANDOFF)
        self.handoff()
        self.page("Part01/" + HANDOFF, "[篇](大纲.md)", HANDOFF_TITLE)
        self.check("缺少直达上一章 Part01/P09_表.md")
        self.handoff()
        self.page("Part01/大纲.md", f"🔴 [第 9 章](P09_表.md)\n\n[综合实验]({HANDOFF})")
        self.check(HANDOFF + " — 首页缺少带进度")
        self.page("Part01/大纲.md", f"🔴 [综合实验](P09_表.md) · 🟢 [第 9 章]({HANDOFF})")
        self.check("链接章号与目标不符 [综合实验](Part01/P09_表.md)")
        self.check("链接章号与目标不符 [第 9 章](Part01/" + HANDOFF + ")")

    def test_handoff_title_and_number(self):
        self.handoff()
        for title, heading, error in (
            (r"第10章\_首次报警能否确定", "", "章标题应以 综合实验_ 开头"),
            (r"综合实验\_旧标题", "", "文件名与章标题不一致"),
            (HANDOFF_TITLE, "## 9.1 证据", "标题编号 9.1 不属于综合实验"),
            (HANDOFF_TITLE, "## M.1 证据\n\n## M.1 计算", "标题编号 M.1 重复"),
        ):
            with self.subTest(title=title, heading=heading):
                self.page("Part01/" + HANDOFF, "[篇](大纲.md) · [上一章](P09_表.md)\n\n" + heading, title)
                self.check(error)

    def test_math_topic_requires_a_listed_chapter(self):
        self.page("Part02/P08_functions/README.md", "数值函数与符号计算")
        self.check("Part02/P08_functions/README.md — 首页缺少带进度的专题链接")

    def test_symbolic_chapter_follows_handoff(self):
        self.handoff()
        chapter = "P10_数值函数与符号计算.md"
        self.page("Part01/大纲.md", f"🔴 [第 9 章](P09_表.md) · 🟡 [综合实验]({HANDOFF}) · 🟢 [第 10 章]({chapter})")
        self.page("Part01/" + chapter, f"[篇](大纲.md) · [上一章]({HANDOFF})", r"第10章\_数值函数与符号计算")
        self.check("缺少直达下一章 Part01/" + chapter)
        self.page("Part01/" + HANDOFF, f"[篇](大纲.md) · [上一章](P09_表.md) · [下一章]({chapter})", HANDOFF_TITLE)
        self.check()
        self.page("Part01/" + chapter, "[篇](大纲.md) · [上一章](P09_表.md)", r"第10章\_数值函数与符号计算")
        self.check("缺少直达上一章 Part01/" + HANDOFF)

    def math_book(self):
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第二篇](Part02/大纲.md)")
        self.page("Part02/大纲.md", "🔴 [第 1 章 函数与模型](P01_函数与模型.md)")
        self.page("Part02/P01_函数与模型.md", "[篇](大纲.md) · [函数](01_models/1.1_函数/01_表示.md)"
                  "\n\n## 1.1\\_函数", r"第1章\_函数与模型")
        self.page("Part02/01_models/1.1_函数/01_表示.md", "[章](../../P01_函数与模型.md)", r"1.1.1\_表示")

    def test_same_chapter_number_in_three_parts(self):
        self.math_book()
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/大纲.md) · "
                  "[第二篇](Part02/大纲.md) · [第三篇](Part03/大纲.md)")
        self.page("Part01/大纲.md", "🟡 [第 1 章](P01_桌面.md)")
        self.page("Part01/P01_桌面.md", "[篇](大纲.md)", r"第1章\_桌面")
        self.page("Part03/大纲.md", "第 1 章 矩阵与方程组（计划）")
        self.check()
        self.page("Part03/大纲.md", "🟢 [第 1 章](P01_矩阵与方程组.md)")
        self.page("Part03/P01_矩阵与方程组.md", "[篇](大纲.md) · [方程组](01_systems/1.1_方程组/01_系数.md)",
                  r"第1章\_矩阵与方程组")
        lesson = "Part03/01_systems/1.1_方程组/01_系数.md"
        self.page(lesson, "[章](../../P01_矩阵与方程组.md)", r"1.1.1\_系数")
        self.check()
        self.page(lesson, "[章](../../../Part02/P01_函数与模型.md)", r"1.1.1\_系数")
        self.check("缺少返回章文件 Part03/P01_矩阵与方程组.md")
        self.page(lesson, "[章](../../P01_矩阵与方程组.md)", r"1.1.1\_系数")
        self.page("Part02/大纲.md", "🔴 [P02 函数](P01_函数与模型.md)")
        self.check("链接章号与目标不符 [P02 函数](Part02/P01_函数与模型.md)")
        self.page("Part02/大纲.md", "[P01 函数](P01_函数与模型.md)")
        self.check("Part02/P01_函数与模型.md — 首页缺少带进度")

    def test_three_outlines_reject_duplicate_entries(self):
        for part, label in (("Part01", "第一篇"), ("Part02", "第二篇"), ("Part03", "第三篇")):
            with self.subTest(part=part):
                self.page(f"{part}/大纲.md", "待写")
                self.page(f"{part}/README.md", "旧入口")
                self.check(f"{part}/README.md — {label}只保留大纲.md")
                (self.root / part / "README.md").unlink()

    def test_unregistered_part_cannot_bypass_chapter_checks(self):
        self.page("Part04/大纲.md", "额外选题")
        self.check("Part04 — 全书只设第一篇、第二篇和第三篇")

    def test_math_chapter_and_lesson_must_link_both_ways(self):
        self.math_book()
        self.check()
        self.page("Part02/P01_函数与模型.md", "[篇](大纲.md)", r"第1章\_函数与模型")
        self.check("Part02/P01_函数与模型.md — 章目录缺少直达课文 Part02/01_models/1.1_函数/01_表示.md")
        self.math_book()
        self.page("Part02/01_models/1.1_函数/01_表示.md", "[篇](../../大纲.md)", r"1.1.1\_表示")
        self.check("缺少返回章文件 Part02/P01_函数与模型.md")
        self.math_book()
        self.page("Part02/P01_函数与模型.md", "[函数](01_models/1.1_函数/01_表示.md)", r"第1章\_函数与模型")
        self.check("缺少返回 Part02/大纲.md")

    def test_calculus_chapter_must_link_to_next_chapter_in_same_part(self):
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/大纲.md) · [第二篇](Part02/大纲.md)")
        self.page("Part01/大纲.md", "🔴 [第 2 章](P02_变量.md)")
        self.page("Part01/P02_变量.md", "[篇](大纲.md)", r"第2章\_变量")
        self.page("Part02/大纲.md", "🔴 [第 1 章](P01_函数与模型.md) · 🔴 [第 2 章](P02_极限与导数.md)"
                  "\n\n### 2.1 切线\n\n计划")
        self.page("Part02/P01_函数与模型.md", "[篇](大纲.md) · [下一章](P02_极限与导数.md)", r"第1章\_函数与模型")
        lesson = "02_limits/章末_极限、连续性与离散变化率/01_范围.md"
        self.page("Part02/P02_极限与导数.md", "[篇](大纲.md) · [上一章](P01_函数与模型.md)"
                  f"\n\n## 章末练习\n\n[范围]({lesson}) · [下节计划](大纲.md#21-切线)", r"第2章\_极限与导数")
        self.page("Part02/" + lesson, "[章](../../P02_极限与导数.md)\n\n## (1)\\_区间", r"第2章\_范围")
        self.check()
        self.page("Part02/P01_函数与模型.md", "[篇](大纲.md) · [下一章](../Part01/P02_变量.md)", r"第1章\_函数与模型")
        self.check("缺少直达下一章 Part02/P02_极限与导数.md")

    def test_calculus_chapter_intro_precedes_section_one(self):
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第二篇](Part02/大纲.md)")
        self.page("Part02/大纲.md", "🔴 [第 3 章](P03_求导法则.md) · 🔴 [第 4 章](P04_导数的应用.md)")
        previous = "Part02/P03_求导法则.md"
        self.page(previous, "[篇](大纲.md) · [下一章](P04_导数的应用.md)", r"第3章\_求导法则")
        intro = "04_applications/章首_导数的应用/01_端点.md"
        links = ("[篇](大纲.md) · [上一章](P03_求导法则.md)"
                 f"\n\n## 章首导入\n\n[读数]({intro}#%281%29_采样)")
        self.page("Part02/P04_导数的应用.md", links, r"第4章\_导数的应用")
        self.page("Part02/" + intro, "[章](../../P04_导数的应用.md#章首导入)\n\n**本页目录**\n\n"
                  "- [(1) 采样](#%281%29_采样)\n- [(2) 端点](#%282%29_端点)\n\n"
                  "## (1)\\_采样\n\n## (2)\\_端点", "第4章导入 1　端点")
        self.check()
        # 章首可以独立阅读，但不占用正课 4.1 的节号。
        lesson = "04_applications/4.2_中值定理/01_割线.md"
        self.page("Part02/" + lesson, "[章](../../P04_导数的应用.md)", r"4.2.1\_割线")
        self.page("Part02/P04_导数的应用.md", links + f" · [割线]({lesson})", r"第4章\_导数的应用")
        self.check("04_applications — 缺少 4.1 分节目录")

    def test_math_section_folders_are_unique_and_unpadded(self):
        self.math_book()
        for folder, error in (
            ("1.3_跳节", "缺少 1.2 分节目录"),
            ("1.1_重号", "节号 1.1 重复"),
            ("1.02_补零", "应从 1.1 开始"),
            ("P01.02_旧节号", "应从 1.1 开始"),
            ("2.2_极限", "应从 1.1 开始"),
        ):
            with self.subTest(folder=folder):
                path = f"Part02/01_models/{folder}/01_说明.md"
                self.page(path, "[章](../../P01_函数与模型.md)", folder.replace("_", r"\_"))
                self.check(error)
                (self.root / path).unlink()
        self.page("Part02/01_models/README.md", "旧目录")
        self.check("Part02/01_models/README.md — 章资料目录根下不放散页")

    def test_chinese_path_anchor_and_code_fence(self):
        self.check()

    def test_fence_requires_language(self):
        self.page("AGENTS.md", "```\ny = 3;\n```")
        self.check("AGENTS.md:3 — 代码块缺少语言标记")

    def test_matlab_language_is_lowercase(self):
        self.page("AGENTS.md", "```MATLAB\nx = 5\n```")
        self.check("MATLAB 代码块应标为 matlab")

    def test_matlab_prompt_needs_highlighting(self):
        for prompt in (">>", "K>>"):
            with self.subTest(prompt=prompt):
                self.page("AGENTS.md", f"```text\n{prompt} x\nx =\n     3\n```")
                self.check("MATLAB 代码块应标为 matlab")

    def test_matlab_syntax_and_source(self):
        for example in ("if 条件\n    语句\nend", "t = 0:2;\ny = t.^2;"):
            with self.subTest(example=example):
                self.page("AGENTS.md", f"```text\n{example}\n```")
                self.check("MATLAB 代码块应标为 matlab")

    def test_preserve_transcripts_output_and_shell(self):
        self.page("AGENTS.md", "\n\n".join([
            "```matlab\n>> x\nx =\n     3\n```",
            "```text\nans =\n     3\n```",
            "```text\nMATLAB:badsubscript\n```",
            "```powershell\n$root = git rev-parse --show-toplevel\n```",
            "```bash\necho 1 >> file\n```",
            "1. 程序\n\n   ```matlab\n   x = 3;\n   ```",
        ]))
        self.check()

    def test_duplicate_id(self):
        self.page("AGENTS.md", "<!-- id: home -->")
        self.check("重复 ID")

    def test_incomplete_question(self):
        for part in ("题目.md", "题解.md", "Q01.m"):
            with self.subTest(part=part):
                file = self.root / QUESTION / part
                contents = file.read_bytes()
                file.unlink()
                self.check(f"练习缺少 {QUESTION}/{part}")
                file.write_bytes(contents)

    def test_isolated_cycle(self):
        self.page(NOTE, "[首页](../README.md)")
        self.check(f"{QUESTION}/题目.md — 从首页无法到达")

    def test_unlinked_code(self):
        self.page(f"{QUESTION}/题解.md", "![代码不能当图片](Q01.m)")
        self.check("Q01.m — 从首页无法到达")

    def test_unlinked_experiment(self):
        self.page("P01_arrays/实验.md", "[专题](README.md)")
        self.check("实验.md — 从首页无法到达")

    def test_missing_image_in_table(self):
        self.page("AGENTS.md", "| 图 |\n| --- |\n| ![图](missing.svg) |")
        self.check("missing.svg")

    def test_table_operator_in_body(self):
        for op in ("|", "||", r"\|", r"\|\|"):
            with self.subTest(op=op):
                self.page("AGENTS.md", f"| 条件 | 结果 |\n| --- | --- |\n| [`A {op} B`](README.md) | 真 |")
                self.check("AGENTS.md:5 — 含竖线的行内代码请移到表格外")

    def test_raw_pipe_prevents_parsing_table_header(self):
        self.page("AGENTS.md", "输入 | `A | B`\n--- | ---:\n0 | 1")
        self.check("AGENTS.md:3 — 含竖线的行内代码请移到表格外")

    def test_operators_outside_tables_and_left_division(self):
        self.page("AGENTS.md", "\n\n".join([
            "逐元素或 `A | B`，短路或 `A || B`。",
            "~~~text\n| 条件 | 结果 |\n| --- | --- |\n| `A || B` | 真 |\n~~~",
            "| 运算 | 写法 |\n| --- | --- |\n| 左除 | `A\\B`、`A.\\B` |",
        ]))
        self.check()

    def test_png_pixel_dimensions(self):
        # 只构造读取像素宽高所需的文件头。
        header = b"\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR"
        (self.root / "tools/icon.png").write_bytes(header + struct.pack(">II", 16, 16))
        image = self.assets / "截图.PNG"
        image.write_bytes(header + struct.pack(">II", 1920, 1080))
        self.check()
        image.write_bytes(header + struct.pack(">II", 1080, 1920))
        self.check("截图.PNG — 图片应为 1920×1080，实际为 1080×1920")
        image.write_bytes(header)
        self.check("截图.PNG — PNG 文件头无效")

    def test_svg_canvas_and_viewbox(self):
        image = self.assets / "图.svg"
        start = '<svg xmlns="http://www.w3.org/2000/svg" width="1920px" height="1080"'
        image.write_text(start + ' viewBox="-10 0 960 540"/>', encoding="utf-8")
        self.check()
        image.write_text(start + ' viewBox="0 0 960 720"/>', encoding="utf-8")
        self.check("图.svg — SVG viewBox 应为 16:9")
        image.write_text(start + ' viewBox="0 960 540"/>', encoding="utf-8")
        self.check("图.svg — SVG viewBox 须有四个数值")
        image.write_text('<svg viewBox="0 0 1920 1080"/>', encoding="utf-8")
        self.check("图.svg — SVG 根元素须明确设置")
        image.write_text('<svg width="960" height="540"/>', encoding="utf-8")
        self.check("图.svg — 图片应为 1920×1080，实际为 960×540")

    def test_bad_anchor(self):
        self.page("AGENTS.md", "[跳转](#不存在)")
        self.check("找不到标题")

    def test_missing_progress_or_topic_link(self):
        self.page("README.md", f"🔴 其他专题\n[无进度]({NOTE})")
        self.check("首页缺少带进度")
        self.page("README.md", "🔴 仅有文字")
        self.check("首页缺少带进度")

    def test_ignored_input_cannot_be_a_public_target(self):
        (self.root / ".gitignore").write_text("local.mat\n", encoding="utf-8")
        (self.root / "local.mat").write_bytes(b"data")
        self.page("AGENTS.md", "[数据](local.mat)")
        self.check("local.mat")

    def test_review_index_is_independent(self):
        self.page("README.md", f"🔴 [新版]({NOTE}) · [旧版](review/README.md)")
        self.page("review/README.md", f"🟢 [原专题]({NOTE})")
        self.page("review/" + NOTE, "旧题")
        self.check()
        self.page("review/README.md", f"[原专题]({NOTE})")
        self.check("review/" + NOTE + " — 首页缺少带进度")

    def test_review_question_and_screenshots(self):
        self.page("README.md", f"🔴 [新版]({NOTE}) · [旧版](review/README.md)")
        self.page("review/README.md", f"🔴 [原专题]({NOTE})")
        self.page("review/" + NOTE, "[题目](Q01_两个数/题目.md)")
        self.page("review/" + QUESTION + "/题目.md", "复习")
        self.check("练习缺少 review/" + QUESTION + "/题解.md")
        asset = self.root / "review/P01_arrays/assets"
        asset.mkdir()
        (asset / "bad.png").write_bytes(b"invalid")
        self.check("PNG 文件头无效")

    def test_example_input_must_be_reachable(self):
        self.page("P01_arrays/examples/frames.csv", "t,code")
        self.check("frames.csv — 从首页无法到达")

    def test_book_navigation_and_log(self):
        self.page("Part01/README.md", "[桌面](01_desktop/README.md)")
        self.page("Part01/01_desktop/README.md", "[程序](examples/run.m)")
        self.page("Part01/01_desktop/examples/run.m", "x = 1")
        self.page("Part01/01_desktop/examples/run.txt", "1")
        self.page("README.md", f"🔴 [数组]({NOTE}) · [第一篇](Part01/README.md)")
        self.check("缺少带进度的专题链接")
        self.page("Part01/README.md", "🔴 [桌面](01_desktop/README.md)")
        self.check("run.txt — 从首页无法到达")
        self.page("Part01/01_desktop/README.md", "[程序](examples/run.m) · [实测](examples/run.txt)")
        self.check()
        self.page("Part01/01_desktop/assets/界面.png", "broken")
        self.check("PNG 文件头无效")
