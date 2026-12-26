"""在隔离的 Git 仓库验证文档检查器，不改变项目索引。"""
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest


ROOT = Path(__file__).resolve().parents[1]
NOTE = "P01_arrays/README.md"
QUESTION = "P01_arrays/Q01_两个数"


class repository_test(unittest.TestCase):
    def setUp(self):
        cache = ROOT / ".cache"
        cache.mkdir(exist_ok=True)
        temp = TemporaryDirectory(dir=cache, prefix="check_notes_")
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        subprocess.run(["git", "init", "--quiet"], cwd=self.root, check=True)
        (self.root / "tools").mkdir()
        shutil.copyfile(ROOT / "tools/check_repository.py", self.root / "tools/check_repository.py")
        self.page("README.md", f"<!-- id: home -->\n\n| 进度 | 专题 |\n| --- | --- |\n| 🔴 | [数组]({NOTE}#测试) |")
        self.page("AGENTS.md", "协作约定")
        self.page(NOTE, "[练习](Q01_两个数/题目.md)\n\n```matlab\n% [代码示意](missing.m)\n<!-- id: home -->\n```")
        self.page(f"{QUESTION}/题目.md", "[题解](题解.md)")
        self.page(f"{QUESTION}/题解.md", "[练习](题目.md) · [代码](Q01.m)")
        (self.root / QUESTION / "Q01.m").write_text("1 + 2\n", encoding="utf-8")

    def page(self, name, body):
        file = self.root / name
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(f"# 测试\n\n{body}\n", encoding="utf-8")

    def check(self, expected=None):
        result = subprocess.run(
            [sys.executable, "-X", "utf8", "-B", "check_repository.py"],
            cwd=self.root / "tools", capture_output=True, encoding="utf-8",
        )
        self.assertEqual(result.returncode, int(expected is not None), result.stdout + result.stderr)
        if expected:
            self.assertIn(expected, result.stderr)

    def test_chinese_path_anchor_and_code_fence(self):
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
