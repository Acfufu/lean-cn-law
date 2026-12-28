"""topic_base.read_base_file 必须按字面路径判定基点存在性。

实测（git 2.56.1）`git ls-tree` 的路径规格本就是字面/目录前缀匹配，不做
glob，也不接受 :(glob) 魔法，因此“星号方括号被当作模式”的误判在当前命令
上不可达；--literal-pathspecs 属纵深防御。本用例把“含 * ? [] 的专题文件
名在基点里按字面命中、且模式永不串到兄弟文件”钉成行为契约，防止未来
读写基点的实现换成支持 glob 的 diff/grep 类命令后静默回归。
"""

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from topic_base import read_base_file  # noqa: E402

TRICKY = "法律/测试[法]*条?.lean"
GLOB_HIT = "法律/测试法Z条1.lean"


def git(root: Path, *args: str) -> None:
    subprocess.run(
        ["git", "--literal-pathspecs", "-c", "commit.gpgsign=false", *args],
        cwd=root, check=True, capture_output=True,
    )


def rev(root: Path, spec: str) -> str:
    return subprocess.check_output(["git", "rev-parse", spec], cwd=root, text=True).strip()


class TopicBaseBracketRegression(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.tmp = tempfile.TemporaryDirectory(prefix="topic-base-reg-")
        cls.root = Path(cls.tmp.name)
        git(cls.root, "init", "-q")
        git(cls.root, "config", "user.email", "regression@example.invalid")
        git(cls.root, "config", "user.name", "regression")
        (cls.root / "法律").mkdir()
        (cls.root / GLOB_HIT).write_text("theorem glob : True := trivial\n", encoding="utf-8")
        git(cls.root, "add", "--", GLOB_HIT)
        git(cls.root, "commit", "-qm", "only glob-hittable sibling")
        cls.base1 = rev(cls.root, "HEAD")
        (cls.root / TRICKY).write_text("theorem ok : True := trivial\n", encoding="utf-8")
        git(cls.root, "add", "--", TRICKY)
        git(cls.root, "commit", "-qm", "add tricky name")
        cls.base2 = rev(cls.root, "HEAD")
        git(cls.root, "rm", "-q", "--", TRICKY)
        git(cls.root, "commit", "-qm", "delete tricky")

    @classmethod
    def tearDownClass(cls) -> None:
        cls.tmp.cleanup()

    def test_glob_pattern_never_crossmatches_sibling(self) -> None:
        self.assertIsNone(
            read_base_file(self.root, self.base1, TRICKY),
            "基点只有可被 glob 命中的兄弟文件时，元字面名必须判为不存在",
        )

    def test_literal_metachar_name_is_found_in_base(self) -> None:
        content = read_base_file(self.root, self.base2, TRICKY)
        self.assertIsNotNone(content, "含 * ? [] 的基点文件不得被吞掉")
        self.assertIn("theorem ok", content)

    def test_base_deletion_still_visible_from_old_base(self) -> None:
        head = rev(self.root, "HEAD")
        self.assertIsNone(read_base_file(self.root, head, TRICKY))
        self.assertIsNotNone(read_base_file(self.root, self.base2, TRICKY))

    def test_plain_absent_path_returns_none(self) -> None:
        self.assertIsNone(read_base_file(self.root, self.base2, "法律/测试X条1.lean"))


if __name__ == "__main__":
    unittest.main()
