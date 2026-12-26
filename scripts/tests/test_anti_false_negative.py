#!/usr/bin/env python3
"""Unit and git-ratchet regression tests for scripts/check_anti_false_negative.py."""

from __future__ import annotations

import contextlib
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import check_anti_false_negative as afn  # noqa: E402


class AntiFalseNegativeRuleTests(unittest.TestCase):
    def test_afn1_blocks_opaque_factstatus_erasure_of_statutory_thresholds(self) -> None:
        cases = [
            (
                "days_deadline",
                "当事人对行政处罚决定不服的，可以在接到处罚通知之日起十五日内申请复议。",
                "statutory_deadline_days",
            ),
            (
                "months_deadline",
                "纳税人应当自收到通知之日起三个月内办理退还手续。",
                "statutory_deadline_months_years",
            ),
            (
                "age_limit",
                "犯罪的时候不满十八周岁的人不适用死刑。",
                "statutory_age",
            ),
            (
                "money_fine",
                "逾期不改正的，处五千元以上五万元以下罚款。",
                "statutory_money_or_fine",
            ),
            (
                "multiplier_fine",
                "处违法所得五倍以下的罚款。",
                "statutory_multiplier",
            ),
            (
                "ratio_threshold",
                "经十分之一以上代表提议，可以提出罢免案。",
                "statutory_ratio_or_pct",
            ),
        ]
        for label, quote, expected_kind in cases:
            with self.subTest(case=label):
                src = f'''import CnLaw.Kernel.Organization
open CnLaw CnLaw.Organization

@[legal_model] def demoRule : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{{ source := .inEdition ⟨"cn_05_017", "2014-08-31"⟩ (.ordinary 41) "1"
       "{quote}"
     methods := [.literal]
     conclusion := "仅作布尔传递。"
     scopeNote := "示例。" }},
   fun trigger action => if trigger = .established then action else .undetermined⟩
'''
                findings = afn.scan_source("CnLaw/Semantics/Demo/Opaque.lean", src)
                blocking = [f for f in findings if f.blocking]
                self.assertEqual(len(blocking), 1, findings)
                self.assertEqual(blocking[0].rule, "AFN-1")
                self.assertEqual(blocking[0].code, "opaque_threshold_erasure")
                self.assertIn(expected_kind, blocking[0].detail)

    def test_afn2_blocks_explicit_defensive_evasion_phrases(self) -> None:
        src = '''import CnLaw.Kernel.Organization
open CnLaw CnLaw.Organization

/-- 只返回第二项行为条件，不运算罚款档次。 -/
@[legal_model] def feeBreach : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2016-12-25"⟩ 62 "1.2"
       "对应当免费开放的公共文化设施收费或者变相收费的，处五千元以上罚款。"
     methods := [.literal]
     conclusion := "仅核行为。"
     scopeNote := "本模块不硬编码天数、金额、比例。" },
   fun a b => a.and b⟩
'''
        findings = afn.scan_source("CnLaw/Semantics/Demo/Evasion.lean", src)
        blocking = [f for f in findings if f.blocking]
        self.assertEqual(len(blocking), 1, findings)
        self.assertEqual(blocking[0].rule, "AFN-2")
        self.assertEqual(blocking[0].code, "explicit_threshold_evasion")

    def test_negative_controls_zero_false_positives_for_real_quantitative_and_exempt_models(self) -> None:
        src = '''import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
open CnLaw CnLaw.Organization CnLaw.TimePeriod

structure SanctionBand where
  floorWan : Nat
  ceilWan : Nat

/-- 1. Real Nat deadline comparison: PASS -/
@[legal_model] def art41Deadline : LegalModel (Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2014-08-31"⟩ (.ordinary 41) "1"
       "可以在接到处罚通知之日起十五日内申请复议。"
     methods := [.literal]
     conclusion := "十五日内有效。"
     scopeNote := "精确日数比较。" },
   fun days => decide (days ≤ 15)⟩

/-- 2. Domain value output (Option SanctionBand): PASS -/
@[legal_model] def art45PenaltyBand : LegalModel (FactStatus → Option SanctionBand) :=
  ⟨{ source := .inEdition ⟨"cn_05_061", "2021-06-10"⟩ 45 "1"
       "处五万元以上五十万元以下罚款。"
     methods := [.literal]
     conclusion := "返回法定金额档位。"
     scopeNote := "数值档位结构体。" },
   fun aggravated => match aggravated with | .established => some ⟨50, 200⟩ | .negated => some ⟨5, 50⟩ | .undetermined => none⟩

/-- 3. Sibling helper consumed by quantitative model on same article: PASS -/
@[legal_model] def art27Preconditions : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_018", "2015-04-24"⟩ (.ordinary 27) "1"
       "前期利率不超过四倍的，可以认定。"
     methods := [.literal]
     conclusion := "前置事实。"
     scopeNote := "由 art27Full 结合四倍上限核验。" },
   fun a b => a.and b⟩

@[legal_model] def art27Full : LegalModel (FactStatus → FactStatus → Nat → Nat → FactStatus) :=
  ⟨{ source := art27Preconditions.reading.source
     methods := [.literal]
     conclusion := "四倍上限。"
     scopeNote := "结合前置事实与四倍上限。" },
   fun a b rate lpr => if rate ≤ 4 * lpr then art27Preconditions.expected a b else .negated⟩

/-- 4. Non-quantitative structural numerals (第三十条 / 2024年 / 下列情形之一): PASS -/
@[legal_model] def art30Duty : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_066", "2024-04-26"⟩ (.ordinary 30) "1"
       "依照本法第三十条规定，2024年施行的下列情形之一的，应当依法办理登记。"
     methods := [.literal]
     conclusion := "登记义务。"
     scopeNote := "无定量门槛。" },
   fun a b => a.and b⟩

/-- 5. String topic tagger (not opaque FactStatus evaluator): PASS -/
@[legal_model] def oldArt21Topic : LegalModel (String → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_04_046", "2013-01-01"⟩ 21 "1"
       "已满十四周岁不满十六周岁的不执行行政拘留。"
     methods := [.literal]
     conclusion := "主题映射。"
     scopeNote := "仅记录条号主题。" },
   fun topic => topic == "拘留不执行"⟩

/-- 6. Quantitative TimePeriod model mentioning non-approximation note: PASS -/
@[legal_model] def art52Calendar : LegalModel (Ymd → Ymd → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_066", "2024-04-26"⟩ (.ordinary 52) "2"
       "纳税人应当自收到通知之日起三个月内办理退还手续。"
     methods := [.literal]
     conclusion := "公历三个月。"
     scopeNote := "使用 TimePeriod 精确公历计算，不硬编码天数近似。" },
   fun start endDate => match start.addMonthsClamped? 3 with | some lim => .ofBool (decide (endDate.toOrdinal ≤ lim.toOrdinal)) | none => .undetermined⟩
'''
        findings = afn.scan_source("CnLaw/Semantics/Demo/Clean.lean", src)
        blocking = [f for f in findings if f.blocking]
        self.assertEqual(blocking, [], f"Unexpected blocking findings: {blocking}")

    def test_explicit_waiver_converts_blocking_to_waived_and_rejects_empty_reason(self) -> None:
        waived_src = '''open CnLaw CnLaw.Organization
-- anti-false-negative-ok: 罚款档次由 PenaltyTiers.lean 独立建模，本声明仅核查前置行为要件
@[legal_model] def behaviorOnly : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2016-12-25"⟩ 62 "1.2"
       "违反规定的，处五千元以上罚款。"
     methods := [.literal]
     conclusion := "行为要件。"
     scopeNote := "仅核行为。" },
   fun a b => a.and b⟩
'''
        findings = afn.scan_source("CnLaw/Semantics/Demo/Waived.lean", waived_src)
        self.assertEqual([f for f in findings if f.blocking], [])
        self.assertEqual(len(findings), 1)
        self.assertIn("PenaltyTiers.lean", findings[0].waived_reason or "")

        empty_waiver_src = waived_src.replace(
            "-- anti-false-negative-ok: 罚款档次由 PenaltyTiers.lean 独立建模，本声明仅核查前置行为要件",
            "-- anti-false-negative-ok:   ",
        )
        findings2 = afn.scan_source("CnLaw/Semantics/Demo/EmptyWaiver.lean", empty_waiver_src)
        self.assertEqual(len([f for f in findings2 if f.blocking]), 1)

    def test_afn3_advisory_domain_narrowing_respects_companion_probe(self) -> None:
        narrowed_only = '''def fine (gain : Nat) : Nat := if gain = 0 then 20000 else 3 * gain
theorem fine_monotone (a b : Nat) (ha : 10000 ≤ a) (hab : a ≤ b) : fine a ≤ fine b := by omega
'''
        f1 = afn.scan_source("CnLaw/Semantics/Demo/Narrow.lean", narrowed_only)
        self.assertEqual([(f.rule, f.blocking) for f in f1], [("AFN-3", False)])

        with_probe = narrowed_only + "\ntheorem fine_inversion_witness : fine 1 < fine 0 := by decide\n"
        f2 = afn.scan_source("CnLaw/Semantics/Demo/WithProbe.lean", with_probe)
        self.assertEqual(f2, [])

    def test_afn4_known_ledger_leads_cross_check_and_lookup(self) -> None:
        leads = afn.lookup_known_defect_leads(ROOT, "cn_05_017", "41")
        self.assertTrue(leads, "Expected known Z3 defect lead on CPA Law (cn_05_017) Art. 41")
        self.assertTrue(any("15" in l["title_zh"] or "60" in l["title_zh"] or "复议" in l["title_zh"] for l in leads))

        advisory = afn.find_known_ledger_leads_for_paths(
            ROOT, ["CnLaw/Semantics/Economic/MarketDuties/CpaFirmsLiabilityAndProcedure.lean"]
        )
        self.assertTrue(any(f.rule == "AFN-4" and not f.blocking and f.declaration == "cn_05_017#art41" for f in advisory))

    def test_topic_git_one_way_ratchet_ignores_legacy_debt_and_blocks_new_erasure(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            repo = Path(tmp)

            def git(*args: str) -> str:
                return subprocess.check_output(
                    [
                        "git",
                        "-c",
                        "user.name=Test",
                        "-c",
                        "user.email=test@example.invalid",
                        "-c",
                        "commit.gpgsign=false",
                        *args,
                    ],
                    cwd=repo,
                    text=True,
                    encoding="utf-8",
                ).strip()

            git("init", "-q")
            legacy = repo / "CnLaw/Semantics/Economic/Demo/Legacy.lean"
            legacy.parent.mkdir(parents=True, exist_ok=True)
            legacy.write_text(
                'open CnLaw CnLaw.Organization\n'
                '@[legal_model] def legacyOpaque : LegalModel (FactStatus → FactStatus) :=\n'
                '  ⟨{ source := .inEdition ⟨"cn_05_017", "2014-08-31"⟩ (.ordinary 41) "1"\n'
                '       "可以在接到处罚通知之日起十五日内申请复议。"\n'
                '     methods := [.literal]\n'
                '     conclusion := "存量旧声明。"\n'
                '     scopeNote := "存量。"},\n'
                '   fun x => x⟩\n',
                encoding="utf-8",
                newline="\n",
            )
            git("add", "--", "CnLaw/Semantics/Economic/Demo/Legacy.lean")
            git("commit", "-qm", "base")
            base_sha = git("rev-parse", "HEAD")

            # Editing an unrelated comment in Legacy.lean must NOT fail on pre-existing `legacyOpaque`.
            legacy.write_text(
                legacy.read_text(encoding="utf-8") + "\n-- unrelated doc touch\n",
                encoding="utf-8",
                newline="\n",
            )
            rep1 = afn.run_topic_check(repo, base_sha)
            self.assertEqual(rep1["blocking"], [])

            # Adding a NEW opaque threshold-erasing declaration must FAIL blocking.
            legacy.write_text(
                legacy.read_text(encoding="utf-8")
                + '\n@[legal_model] def newlyAddedOpaque : LegalModel (FactStatus → FactStatus → FactStatus) :=\n'
                '  ⟨{ source := .inEdition ⟨"cn_05_017", "2014-08-31"⟩ (.ordinary 42) "1"\n'
                '       "逾期不改正的，处三万元以下罚款。"\n'
                '     methods := [.literal]\n'
                '     conclusion := "新增违规声明。"\n'
                '     scopeNote := "本模块不硬编码金额。"},\n'
                '   fun a b => a.and b⟩\n',
                encoding="utf-8",
                newline="\n",
            )
            rep2 = afn.run_topic_check(repo, base_sha)
            self.assertEqual(len(rep2["blocking"]), 1)
            self.assertEqual(rep2["blocking"][0]["declaration"], "newlyAddedOpaque")
            self.assertEqual(rep2["blocking"][0]["rule"], "AFN-2")

    def test_cli_check_topic_without_base_is_noop(self) -> None:
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = afn.main(["--check-topic"])
        self.assertEqual(rc, 0)
        self.assertIn("skipped", buf.getvalue().lower())


if __name__ == "__main__":
    unittest.main()
