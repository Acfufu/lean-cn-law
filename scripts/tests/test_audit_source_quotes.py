"""scripts/verification/audit_source_quotes.py 的离线回归，不需要镜像。"""
from contextlib import redirect_stderr, redirect_stdout
import io
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from verification import audit_source_quotes as audit
from verification.audit_source_quotes import Citation, check, citations, paragraphs

TEXT = """# 第八条

有下列情形之一的，责令改正：
（一）未备案的；
（二）未公告的。

前款规定的期限为“三十日”。
"""


def cite(paragraph, quotation):
    return Citation(1, "cn_00_001", "2020-01-01", "8", paragraph, quotation)


class AuditSourceQuotesTest(unittest.TestCase):
    def status(self, paragraph, quotation, known=("1", "2")):
        return check(cite(paragraph, quotation), list(known), paragraphs(TEXT))[0]

    def test_reads_every_citation_form(self):
        source = '''
  provision := ⟨.registered "cn_00_001", "2020-01-01", 8, "1"⟩
  quotation := "甲\\
    乙"
  ⟨⟨.registered "cn_00_001", "2020-01-01", ⟨8, 0⟩, "2"⟩, "丙"⟩
  ⟨.registered "cn_00_001", "2020-01-01", (.inserted 17 1), "1"⟩, "丁"
  .inEdition ⟨"cn_00_001", "2020-01-01"⟩ 9 "1" "戊"
  foo ⟨.registered "cn_00_001", "2020-01-01", .ordinary 10, "1"⟩ bar
'''
        self.assertEqual([(c.article, c.paragraph, c.quotation) for c in citations(source)],
                         [("8", "1", "甲乙"), ("8", "2", "丙"), ("17_1", "1", "丁"),
                          ("9", "1", "戊"), ("10", "1", None)])

    def test_accepts_exact_position(self):
        self.assertEqual(self.status("1", "有下列情形之一的，责令改正：（一）未备案的；"), "ok")
        self.assertEqual(self.status("1.2", "（二）未公告的。"), "ok")
        self.assertEqual(self.status("1.2", "有下列情形之一的……（二）未公告的。"), "ok")
        self.assertEqual(self.status("2", '前款规定的期限为"三十日"。'), "ok")
        self.assertEqual(self.status("0", "前款规定的期限"), "ok")

    def test_comments_and_string_literals_cannot_add_citations(self):
        ref = '⟨.registered "cn_00_001", "2020-01-01", 8, "1"⟩, "甲--乙"'
        text = f'-- {ref}\n/- /- 内层 -/ {ref} -/\nr#"{ref}"#\n{ref}'
        self.assertEqual(citations(text), [Citation(4, "cn_00_001", "2020-01-01", "8", "1", "甲--乙")])

    def test_concatenation_is_not_verified_from_its_first_literal(self):
        ref = '⟨.registered "cn_00_001", "2020-01-01", 8, "1"⟩, "未备案"'
        for tail in (' ++ "完全错误"', ' /- 接下文 -/\n ++ other'):
            self.assertIsNone(citations(ref + tail)[0].quotation)

    def test_paragraph_mismatch_and_item_numbering_are_not_positional_proof(self):
        self.assertEqual(self.status("1.3", "三十日", known=("1",)), "ambiguous-position")
        for path in ("0.1", "1.0", "1.01"):
            self.assertEqual(self.status(path, "未备案"), "path-format")
        group = paragraphs("导语：\n（一）甲；\n（三）乙。\n1.丙。")
        self.assertEqual(check(cite("1.2", "乙"), ["1"], group)[0], "missing-item")
        self.assertEqual(check(cite("1.3", "乙。1.丙"), ["1"], group)[0], "ok")
        self.assertEqual(check(cite("1.3", "导语"), ["1"], group)[0], "wrong-position")

    def test_later_item_requires_an_explicit_omission_after_the_lead_in(self):
        lead = "有下列情形之一的，责令改正："
        item = "（二）未公告的。"
        self.assertEqual(self.status("1.2", lead + item), "quote-mismatch")
        self.assertEqual(self.status("1.2", lead + "……" + item), "ok")
        self.assertEqual(self.status("1.1", lead + "（一）未备案的；"), "ok")

    def test_omissions_must_leave_ordered_distinct_text(self):
        for quote in ("", "……", "...", "  …  "):
            self.assertEqual(self.status("1", quote), "not-compared")
        for quote in ("未公告……未备案", "未备案……未备案"):
            self.assertEqual(self.status("1", quote), "quote-mismatch")
        self.assertEqual(self.status("1", "未备案……未公告"), "ok")

    def test_official_variant_is_limited_to_one_known_change_and_edition(self):
        source = "向保存国交存核准书的手续。"
        groups = [["前款"], [source]]
        def status(edition, quote):
            c = Citation(1, "cn_02_020", edition, "8", "2", quote)
            return check(c, ["1", "2"], groups)[0]
        official = source.replace("交存核准书", "交存该核准书")
        self.assertEqual(status("1990-12-28", official), "official-variant")
        self.assertEqual(status("1990-12-28", official + "多字"), "quote-mismatch")
        self.assertEqual(status("1990-12-28", "其他文字"), "quote-mismatch")
        self.assertEqual(status("2025-01-01", official), "quote-mismatch")

    def test_continuation_before_printed_items_does_not_renumber_them(self):
        ports = "出境入境的机场、港口、火车站和其他边境口岸"
        groups = paragraphs(f"导语：\n（一）甲；\n（二）乙，\n乙的续行；\n（三）丙；\n（四）{ports}。")
        self.assertEqual(len(groups), 2)
        self.assertEqual(check(cite("2.2", ports), ["1", "2"], groups)[0], "missing-item")
        self.assertEqual(check(cite("2.4", ports), ["1", "2"], groups)[0], "ok")
        duplicate = paragraphs("导语：\n（一）甲；\n（一）乙。")
        self.assertEqual(check(cite("1.1", "甲"), ["1"], duplicate)[0], "missing-item")

    def test_cli_distinguishes_unverified_positions_variants_and_missing_pages(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            for directory in ("CnLawNational/S", "CnLaw", "法律"):
                (root / directory).mkdir(parents=True)
            (root / "CnLawNational/S/demo.lean").write_text(
                'def s_8 : Sec := ⟨"cn_02_020#art8", "cn_02_020", 8, .inForce, '
                '[("1", .inForce), ("2", .inForce)], [], "法律/第008条.md", 1, 0, []⟩',
                encoding="utf-8")
            page = root / "法律/第008条.md"

            def run(path, quote, code, status):
                (root / "CnLaw/demo.lean").write_text(
                    f'⟨.registered "cn_02_020", "1990-12-28", 8, "{path}"⟩, "{quote}"',
                    encoding="utf-8")
                output = io.StringIO()
                with patch.object(audit, "ROOT", root), redirect_stdout(output):
                    self.assertEqual(audit.main(["--mirror", temp]), code)
                self.assertIn(f"{status} 1", output.getvalue())

            page.write_text(TEXT, encoding="utf-8")
            run("1.2", "（二）未公告的。", 0, "ok")
            page.write_text(TEXT + "\n补行", encoding="utf-8")
            run("1.2", "（一）未备案的；", 1, "ambiguous-position")
            run("1.99", "未备案", 1, "ambiguous-position")
            page.write_text("前款\n向保存国交存核准书的手续。", encoding="utf-8")
            run("2", "向保存国交存该核准书的手续。", 0, "official-variant")
            run("2", "向保存国交存该核准书的手续！", 1, "quote-mismatch")
            run("2", "完全错误", 1, "quote-mismatch")
            page.write_text("", encoding="utf-8")
            run("2", "交存核准书", 1, "missing-source")
            page.unlink()
            run("2", "交存核准书", 1, "missing-source")

    def test_single_character_difference_is_reported(self):
        self.assertEqual(self.status("2", "前款规定期限为“三十日”。"), "quote-mismatch")

    def test_wrong_paragraph_or_item_is_reported(self):
        self.assertEqual(self.status("2", "（一）未备案的；"), "wrong-position")
        self.assertEqual(self.status("1.1", "（二）未公告的。"), "wrong-position")
        self.assertEqual(self.status("1.3", "（二）未公告的。"), "missing-item")
        self.assertEqual(self.status("3", "前款规定的期限"), "missing-paragraph")

    def test_path_format(self):
        for path in ("1-1", "1（三）", "1-2", "第一款"):
            self.assertEqual(self.status(path, "未备案"), "path-format")

    def test_missing_evidence_is_not_a_pass(self):
        self.assertEqual(check(cite("1", None), ["1"], paragraphs(TEXT))[0], "not-compared")
        self.assertEqual(check(cite("1", "任意"), ["1"], None)[0], "missing-source")

    def test_cn_numeral_article_header(self):
        cases = [(1, "一"), (10, "十"), (11, "十一"), (20, "二十"), (22, "二十二"),
                 (101, "一百零一"), (110, "一百一十"), (115, "一百一十五"),
                 (1000, "一千"), (1260, "一千二百六十"), (0, "")]
        for n, expected in cases:
            with self.subTest(n=n):
                self.assertEqual(audit._cn_numeral(n), expected)

    def test_matching_article_number_prefix_only_improves_quote_mismatch(self):
        body = "各级人民政府对国旗的制作和销售实施监督管理。"
        g = paragraphs("# 第三十八条\n\n" + body + "\n")
        self.assertEqual(check(Citation(1, "cn_00_001", "2020-01-01", "38", "1", body), ["1"], g)[0], "ok")
        self.assertEqual(check(Citation(1, "cn_00_001", "2020-01-01", "38", "1",
                                        "第三十八条 " + body), ["1"], g)[0], "ok")
        self.assertEqual(check(Citation(1, "cn_00_001", "2020-01-01", "38", "1",
                                        "第三十九条 " + body), ["1"], g)[0], "quote-mismatch")
        # 原文本身以“第三条”等字样开头时不剥离也能匹配，绝不因回退逻辑误判。
        cross = "第三条规定的程序适用于本条。"
        g2 = paragraphs("# 第三十八条\n\n" + cross + "\n")
        self.assertEqual(check(Citation(1, "cn_00_001", "2020-01-01", "38", "1", cross), ["1"], g2)[0], "ok")

    def test_national_flag_official_variant_tolerates_nfkc_colon(self):
        scope = "各级人民政府市场监督管理部门对国旗的制附：作和销售实施监督管理。"
        groups = [["前款"], [scope]]
        official = "各级人民政府市场监督管理部门对国旗的制作和销售实施监督管理。"
        c = Citation(1, "cn_02_018", "2021-01-01", "22", "2", official)
        self.assertEqual(check(c, ["1", "2"], groups)[0], "official-variant")
        bad = Citation(1, "cn_02_018", "2021-01-01", "22", "2", official.replace("实施", "落实"))
        self.assertEqual(check(bad, ["1", "2"], groups)[0], "quote-mismatch")

    def _fake_offline_source(self):
        import types
        p1 = types.SimpleNamespace(text="第一款原文内容。", items=[])
        p2 = types.SimpleNamespace(text="第二款原文内容。", items=[])
        art = types.SimpleNamespace(paragraphs=[p1, p2], article_no="23")
        res = types.SimpleNamespace(edition="2024-12-25", effective_date="2025-06-01", articles={"23": art})
        return res

    def _patch_fake_env(self):
        import normverify_scaffold as ns
        sections = {("cn_02_043", "23"): (["1", "2"], "法律/监察法/第023条.md")}
        fake_res = self._fake_offline_source()
        stack = [
            patch.object(audit, "skeleton", return_value=sections),
            patch.object(ns, "resolve_official_articles", return_value=fake_res),
        ]
        return stack

    def test_offline_eval_skips_other_edition_and_custom_path_labels(self):
        stack = self._patch_fake_env()
        for p in stack:
            p.start()
            self.addCleanup(p.stop)
        items = [
            ("a:1", Citation(1, "cn_02_043", "2025-06-01", "23", "1", "第一款原文内容。")),
            ("a:2", Citation(2, "cn_02_043", "2027-01-01", "23", "1", "未来修正版原文尚未入库")),
            ("a:3", Citation(3, "cn_02_043", "2024-12-25", "23", "条文", "第一款原文内容。")),
        ]
        sts = [st for _, _, st, _ in audit.evaluate_offline_items(Path.cwd(), items)]
        self.assertEqual(sts, ["ok", "other-edition", "not-compared"])

    def test_check_new_quotes_blocks_only_new_bad_quotes(self):
        stack = self._patch_fake_env()
        for p in stack:
            p.start()
            self.addCleanup(p.stop)

        good_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "第一款原文内容。"'
        bad_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "错误拼接的引文"'

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            rel = "CnLaw/Semantics/Demo.lean"
            base_sha = "a" * 40

            def run_case(base_text, head_text):
                def fake_read(r, rev, p):
                    if p != rel:
                        return None
                    return head_text + "\n" if rev == "HEAD" else base_text + "\n"

                with (
                    patch.object(audit, "topic_merge_base", return_value=base_sha),
                    patch.object(audit.subprocess, "check_output", return_value=rel + "\0"),
                    patch.object(audit, "read_base_file", side_effect=fake_read),
                    patch.object(audit, "ROOT", root),
                    redirect_stdout(io.StringIO()),
                ):
                    return audit.main(["--check-new", "--base", "origin/main", "--root", str(root)])

            self.assertEqual(run_case(good_line, good_line), 0)
            self.assertEqual(run_case(good_line, bad_line), 1)
            # 基线已有的同一错引文原样保留（哪怕行号变了）不拦
            self.assertEqual(run_case("-- comment\n" + bad_line, "\n\n" + bad_line), 0)
            # 增量修改同一坏引文为另一坏引文仍拦（新字符串不在基线多重集里）
            other_bad = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "另一种错误引文"'
            self.assertEqual(run_case(bad_line, other_bad), 1)

    def test_offline_source_resolution_failure_is_fail_closed(self):
        import normverify_scaffold as ns
        sections = {("cn_02_043", "23"): (["1", "2"], "法律/监察法/第023条.md")}
        with (
            patch.object(audit, "skeleton", return_value=sections),
            patch.object(ns, "resolve_official_articles", side_effect=ValueError("pinned corpus sha256 mismatch")),
        ):
            items = [("a:1", Citation(1, "cn_02_043", "2025-06-01", "23", "1", "第一款原文内容。"))]
            results = audit.evaluate_offline_items(Path.cwd(), items)
            self.assertEqual(results[0][2], "source-error")

            good_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "第一款原文内容。"'
            with tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                rel = "CnLaw/Semantics/Demo.lean"
                out = io.StringIO()
                with (
                    patch.object(audit, "topic_merge_base", return_value="a" * 40),
                    patch.object(audit.subprocess, "check_output", return_value=rel + "\0"),
                    patch.object(audit, "read_base_file", return_value=good_line + "\n"),
                    redirect_stdout(out),
                ):
                    rc = audit.main(["--check-new", "--base", "origin/main", "--root", str(root)])
                self.assertEqual(rc, 2)
                self.assertIn("[source-error]", out.getvalue())

    def test_check_new_quotes_pure_rename_is_not_new_but_rename_with_new_bad_is(self):
        stack = self._patch_fake_env()
        for p in stack:
            p.start()
            self.addCleanup(p.stop)

        bad_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "基线存量错引文"'
        extra_bad = '⟨.registered "cn_02_043", "2025-06-01", 23, "2"⟩, "重命名时另加的错引文"'
        old_rel = "CnLaw/Semantics/OldName.lean"
        new_rel = "CnLaw/Semantics/NewName.lean"
        base_sha = "a" * 40

        def fake_check_output(cmd, **kwargs):
            self.assertEqual(cmd[1], "diff")
            self.assertIn("--no-renames", cmd)
            return old_rel + "\0" + new_rel + "\0"

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            # base 只有旧路径（含 1 处存量错引文），HEAD 只有新路径
            base_map = {old_rel: bad_line + "\n"}
            head_map = {new_rel: bad_line + "\n"}
            with (
                patch.object(audit, "topic_merge_base", return_value=base_sha),
                patch.object(audit.subprocess, "check_output", side_effect=fake_check_output),
                patch.object(
                    audit,
                    "read_base_file",
                    side_effect=lambda r, rev, rel: (head_map if rev == "HEAD" else base_map).get(rel),
                ),
                redirect_stdout(io.StringIO()),
            ):
                self.assertEqual(audit.main(["--check-new", "--base", "origin/main", "--root", str(root)]), 0)

            # 同一重命名若同时新增第二处错引文，差集只含新增那 1 处，返回 1
            head_map = {new_rel: bad_line + "\n" + extra_bad + "\n"}
            with (
                patch.object(audit, "topic_merge_base", return_value=base_sha),
                patch.object(audit.subprocess, "check_output", side_effect=fake_check_output),
                patch.object(
                    audit,
                    "read_base_file",
                    side_effect=lambda r, rev, rel: (head_map if rev == "HEAD" else base_map).get(rel),
                ),
                redirect_stdout(io.StringIO()),
            ):
                self.assertEqual(audit.main(["--check-new", "--base", "origin/main", "--root", str(root)]), 1)

    @staticmethod
    def _init_temp_git_repo(root: Path) -> None:
        def git(*args: str) -> None:
            subprocess.run(
                ["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                 "-c", "commit.gpgSign=false", *args],
                cwd=root, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            )

        git("init", "-q", "-b", "main")
        (root / "CnLaw" / "Semantics").mkdir(parents=True, exist_ok=True)

    @staticmethod
    def _git_commit_all(root: Path, message: str) -> None:
        subprocess.run(
            ["git", "add", "."], cwd=root, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
        )
        subprocess.run(
            ["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
             "-c", "commit.gpgSign=false", "commit", "-qm", message],
            cwd=root, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )

    def test_check_new_quotes_diverged_main_fix_does_not_false_positive(self):
        """Real git repo: main fixes a pre-existing bad quote after branch fork; un-rebased PR must pass."""
        stack = self._patch_fake_env()
        for p in stack:
            p.start()
            self.addCleanup(p.stop)

        good_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "第一款原文内容。"'
        bad_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "存量错误引文"'
        new_bad_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "2"⟩, "分支自身新增错引文"'

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._init_temp_git_repo(root)
            existing = root / "CnLaw/Semantics/CoerciveMeasures.lean"
            other = root / "CnLaw/Semantics/OtherTopic.lean"
            existing.write_text(bad_line + "\n", encoding="utf-8", newline="\n")
            other.write_text(good_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(root, "base with pre-existing bad quote")

            # Fork feature branch before main advances
            subprocess.run(["git", "checkout", "-qb", "feature"], cwd=root, check=True)
            # Switch back to main and fix CoerciveMeasures.lean (simulating #3834 landing on main)
            subprocess.run(["git", "checkout", "-q", "main"], cwd=root, check=True)
            existing.write_text(good_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(root, "main fixes pre-existing bad quote")

            # Switch back to un-rebased feature branch and make a clean commit on OtherTopic.lean
            subprocess.run(["git", "checkout", "-q", "feature"], cwd=root, check=True)
            other.write_text("-- harmless edit\n" + good_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(root, "feature clean change")

            out = io.StringIO()
            err = io.StringIO()
            with redirect_stdout(out), redirect_stderr(err):
                rc = audit.main(["--check-new", "--base", "main", "--root", str(root)])
            self.assertEqual(rc, 0, out.getvalue() + err.getvalue())

            # Feature branch adding its own new bad quote must still fail with exit 1
            other.write_text(good_line + "\n" + new_bad_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(root, "feature introduces bad quote")
            out2 = io.StringIO()
            with redirect_stdout(out2), redirect_stderr(io.StringIO()):
                rc2 = audit.main(["--check-new", "--base", "main", "--root", str(root)])
            self.assertEqual(rc2, 1, out2.getvalue())
            self.assertIn("[new-quote-mismatch]", out2.getvalue())

    def test_check_new_quotes_reads_committed_head_not_worktree_bypass(self):
        """Real git repo: committed bad quote reverted only in working tree must still fail with exit 1."""
        stack = self._patch_fake_env()
        for p in stack:
            p.start()
            self.addCleanup(p.stop)

        good_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "第一款原文内容。"'
        bad_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "提交到HEAD的错误引文"'

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._init_temp_git_repo(root)
            target = root / "CnLaw/Semantics/Demo.lean"
            target.write_text(good_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(root, "base")

            subprocess.run(["git", "checkout", "-qb", "feature"], cwd=root, check=True)
            target.write_text(bad_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(root, "commit bad quote to HEAD")

            # Revert working tree back to good_line WITHOUT committing
            target.write_text(good_line + "\n", encoding="utf-8", newline="\n")

            out = io.StringIO()
            with redirect_stdout(out), redirect_stderr(io.StringIO()):
                rc = audit.main(["--check-new", "--base", "main", "--root", str(root)])
            self.assertEqual(rc, 1, out.getvalue())
            self.assertIn("[new-quote-mismatch]", out.getvalue())

    def test_check_new_quotes_topic_base_error_exits_two(self):
        """TopicBaseError on invalid --base or unreadable committed blob must fail closed with exit 2."""
        from topic_base import TopicBaseError

        stack = self._patch_fake_env()
        for p in stack:
            p.start()
            self.addCleanup(p.stop)

        good_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "第一款原文内容。"'

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._init_temp_git_repo(root)
            target = root / "CnLaw/Semantics/Demo.lean"
            target.write_text(good_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(root, "base")

            # 1) Invalid --base triggers TopicBaseError from topic_merge_base -> stderr + exit 2
            err1 = io.StringIO()
            with redirect_stdout(io.StringIO()), redirect_stderr(err1):
                rc1 = audit.main(["--check-new", "--base", "nonexistent-ref-xyz", "--root", str(root)])
            self.assertEqual(rc1, 2)
            self.assertTrue(err1.getvalue().strip())

            # 2) Invalid UTF-8 blob committed to HEAD triggers TopicBaseError from read_base_file -> exit 2
            subprocess.run(["git", "checkout", "-qb", "bad-utf8"], cwd=root, check=True)
            target.write_bytes(b"\xff\xfeinvalid utf8\n")
            self._git_commit_all(root, "commit invalid utf8")
            err2 = io.StringIO()
            with redirect_stdout(io.StringIO()), redirect_stderr(err2):
                rc2 = audit.main(["--check-new", "--base", "main", "--root", str(root)])
            self.assertEqual(rc2, 2)
            self.assertIn("UTF-8", err2.getvalue())

            # 3) TopicBaseError raised while reading merge-base blob -> stderr + exit 2
            err3 = io.StringIO()
            with (
                patch.object(audit, "topic_merge_base", return_value="a" * 40),
                patch.object(audit.subprocess, "check_output", return_value="CnLaw/Semantics/Demo.lean\0"),
                patch.object(audit, "read_base_file", side_effect=TopicBaseError("simulated base read failure")),
                redirect_stdout(io.StringIO()),
                redirect_stderr(err3),
            ):
                rc3 = audit.main(["--check-new", "--base", "main", "--root", str(root)])
            self.assertEqual(rc3, 2)
            self.assertIn("simulated base read failure", err3.getvalue())

    def test_check_topic_cli_modes_and_mutual_exclusion(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            out = io.StringIO()
            with (
                patch.object(audit, "check_new_quotes") as check_new,
                patch.object(audit, "audit_offline") as audit_offline,
                redirect_stdout(out),
            ):
                rc = audit.main(["--check-topic", "--root", str(root)])
            self.assertEqual(rc, 0)
            self.assertIn("skipped (no --base provided; push/main mode)", out.getvalue())
            check_new.assert_not_called()
            audit_offline.assert_not_called()

            # Explicit empty --base must fail closed (exit 2), never silently skip.
            err = io.StringIO()
            with redirect_stdout(io.StringIO()), redirect_stderr(err):
                rc_empty = audit.main(["--check-topic", "--base", "", "--root", str(root)])
            self.assertEqual(rc_empty, 2)
            self.assertTrue(err.getvalue().strip())

            # Backward compatibility: --check-new without --base defaults to origin/main.
            with patch.object(audit, "check_new_quotes", return_value=0) as check_new_compat:
                self.assertEqual(audit.main(["--check-new", "--root", str(root)]), 0)
            check_new_compat.assert_called_once_with(root, "origin/main")

            # Mutually exclusive mode flags and misplaced --base exit with argparse error (2).
            for bad_argv in (
                ["--check-new", "--check-topic"],
                ["--mirror", str(root), "--check-topic"],
                ["--mirror", str(root), "--check-new"],
                ["--base", "origin/main"],
            ):
                with self.subTest(argv=bad_argv), redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as exc:
                    audit.main(bad_argv)
                self.assertEqual(exc.exception.code, 2)

    def test_check_topic_on_shallow_pr_merge_checkout_passes_clean_and_blocks_new_bad_quote(self):
        """Simulate GitHub Actions fetch-depth: 2 PR merge (HEAD^1 base, HEAD^2 PR head)."""
        stack = self._patch_fake_env()
        for p in stack:
            p.start()
            self.addCleanup(p.stop)

        good_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "第一款原文内容。"'
        legacy_bad = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "历史存量错引文"'
        new_bad = '⟨.registered "cn_02_043", "2025-06-01", 23, "2"⟩, "本PR新增错引文"'

        with tempfile.TemporaryDirectory() as tmp:
            origin = Path(tmp) / "origin"
            origin.mkdir()
            self._init_temp_git_repo(origin)
            (origin / "docs").mkdir(parents=True, exist_ok=True)
            (origin / "docs/notes.md").write_text("base\n", encoding="utf-8", newline="\n")
            (origin / "CnLaw/Semantics/Legacy.lean").write_text(legacy_bad + "\n", encoding="utf-8", newline="\n")
            (origin / "CnLaw/Semantics/Topic.lean").write_text(good_line + "\n", encoding="utf-8", newline="\n")
            self._git_commit_all(origin, "base commit")
            base_sha = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=origin, text=True).strip()

            def make_shallow_pr_clone(name: str, edit_fn) -> Path:
                subprocess.run(["git", "checkout", "-q", "-B", name, base_sha], cwd=origin, check=True)
                edit_fn(origin)
                self._git_commit_all(origin, f"pr {name}")
                pr_head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=origin, text=True).strip()
                tree = subprocess.check_output(["git", "rev-parse", "HEAD^{tree}"], cwd=origin, text=True).strip()
                merge_sha = subprocess.check_output(
                    [
                        "git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                        "-c", "commit.gpgSign=false", "commit-tree", tree, "-p", base_sha, "-p", pr_head,
                        "-m", f"merge {name}",
                    ],
                    cwd=origin, text=True,
                ).strip()
                subprocess.run(["git", "update-ref", f"refs/heads/merge-{name}", merge_sha], cwd=origin, check=True)
                shallow = Path(tmp) / f"shallow-{name}"
                subprocess.run(
                    ["git", "clone", "-q", "--depth=2", "--branch", f"merge-{name}", f"file://{origin}", str(shallow)],
                    check=True,
                )
                return shallow

            # 1) No .lean diff -> fast skip, exit 0
            shallow_docs = make_shallow_pr_clone(
                "docs-only",
                lambda r: (r / "docs/notes.md").write_text("updated\n", encoding="utf-8", newline="\n"),
            )
            out1 = io.StringIO()
            with redirect_stdout(out1):
                rc1 = audit.main(["--check-topic", "--base", "HEAD^1", "--root", str(shallow_docs)])
            self.assertEqual(rc1, 0, out1.getvalue())
            self.assertIn("no committed CnLaw/CnLawNormVerify .lean changes (skip)", out1.getvalue())

            # 2) Clean .lean edit + grandfathered bad quote untouched -> exit 0
            shallow_clean = make_shallow_pr_clone(
                "clean-lean",
                lambda r: (r / "CnLaw/Semantics/Topic.lean").write_text(
                    "-- comment\n" + good_line + "\n", encoding="utf-8", newline="\n"
                ),
            )
            out2 = io.StringIO()
            with redirect_stdout(out2):
                rc2 = audit.main(["--check-topic", "--base", "HEAD^1", "--root", str(shallow_clean)])
            self.assertEqual(rc2, 0, out2.getvalue())
            self.assertIn("new quote-mismatch=0", out2.getvalue())

            # 3) New non-verbatim quote added -> fail closed with exit 1
            shallow_bad = make_shallow_pr_clone(
                "bad-lean",
                lambda r: (r / "CnLaw/Semantics/Topic.lean").write_text(
                    good_line + "\n" + new_bad + "\n", encoding="utf-8", newline="\n"
                ),
            )
            out3 = io.StringIO()
            with redirect_stdout(out3):
                rc3 = audit.main(["--check-topic", "--base", "HEAD^1", "--root", str(shallow_bad)])
            self.assertEqual(rc3, 1, out3.getvalue())
            self.assertIn("[new-quote-mismatch]", out3.getvalue())


if __name__ == "__main__":
    unittest.main()
