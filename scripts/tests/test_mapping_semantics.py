"""Offline synthetic controls for the bilingual mapping advisory."""

from __future__ import annotations

import re
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

from mapping_quantity_context import split_series  # noqa: E402
from mapping_semantics import scan_mapping_semantics  # noqa: E402


ZH = "docs/mapping/social/demo.md"
EN = "docs/en/mapping/social/demo.md"


class MappingSemanticsTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

    def write(self, rel, text):
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")

    def scan(self, zh, en, paths=(ZH, EN)):
        self.write(ZH, "| 条款 | 规则 | 定理 |\n|---|---|---|\n" + zh)
        self.write(EN, "| Article | Rule | Theorem |\n|---|---|---|\n" + en)
        return scan_mapping_semantics(self.root, list(paths))

    def pair(self, zh, en):
        return self.scan(f"| 第七条 | {zh} | `rule_iff` |", f"| Art. 7 | {en} | `rule_iff` |")

    def test_fenced_examples_do_not_supply_or_hide_mapping_rows(self):
        zh = "| 条款 | 规则 | 定理 |\n|---|---|---|\n| 第七条 | 答复三日。 | `rule_iff` |"
        en = "| Article | Rule | Theorem |\n|---|---|---|\n| Art. 7 | Reply in 4 days. | `rule_iff` |"
        for prefix in ["```inline```", "    ~~~"]:
            with self.subTest(prefix=prefix):
                self.write(ZH, f"{prefix}\n\n{zh}")
                self.write(EN, en)
                report = scan_mapping_semantics(self.root, [EN])
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn(f"{ZH}:5 / {EN}:3", report["items"][0])

        for opening, inner, closing in [
            ("~~~~markdown", "~~~", "~~~~"),
            ("````md", "```", "  ````` "),
            ("```", "```text", "```"),
            ("~~~", "    ~~~", "~~~"),
            ("~~~", "```", "~~~"),
        ]:
            with self.subTest(opening=opening, inner=inner, closed=False):
                for path, table in [(ZH, zh), (EN, en)]:
                    self.write(path, f"{opening}\n{inner}\n{table}")
                report = scan_mapping_semantics(self.root, [ZH])
                self.assertEqual(report["status"], "SKIP", report)
            with self.subTest(opening=opening, inner=inner, closed=True):
                for path, table in [(ZH, zh), (EN, en)]:
                    self.write(path, f"{opening}\n{inner}\n{table}\n{closing}\n{table}")
                report = scan_mapping_semantics(self.root, [ZH])
                self.assertEqual(report["status"], "WARN", report)
                self.assertEqual(len(report["items"]), 1)
                self.assertIn(f"{ZH}:9 / {EN}:9", report["items"][0])

    def test_role_swap_with_unchanged_values_and_reordered_text(self):
        zh = "普通申请须在十五日内提交，紧急申请须在二日内提交。"
        en = "Urgent applications must be submitted within 2 days. Ordinary applications within 15 days."
        self.assertEqual(self.pair(zh, en)["status"], "PASS")
        swapped = "Urgent applications within 15 days. Ordinary applications within two days."
        items = self.pair(zh, swapped)["items"]
        self.assertEqual(len(items), 2)
        self.assertTrue(any("file/urgent" in s and "ZH 2, EN 15" in s for s in items))
        self.assertTrue(any("file/ordinary" in s and "ZH 15, EN 2" in s for s in items))

    def test_legal_properties_are_composed_with_independent_subjects(self):
        zh = "原告答复期限为十二天，被告答复期限为五天。"
        self.assertEqual(self.pair(zh, "Defendant reply in 5 days. Plaintiff reply in 12 days.")["status"], "PASS")
        report = self.pair(zh, "Defendant reply in 6 days. Plaintiff reply in 12 days.")
        self.assertIn("reply/defendant", report["items"][0])
        self.assertEqual(len(report["items"]), 1)

    def test_quantities_keep_dimensions_and_explicit_anchors(self):
        for zh, en, field in [
            ("保存三年，答复三日。", "Reply in 4 days and retain for three years.", "calendarDay"),
            ("保证金三百元，手续费十元。", "Fee of 10 yuan and deposit of 400 yuan.", "yuan"),
            ("日上限为一千克。", "A ceiling of 990 grams.", "gram"),
            ("开始时间为09:30，结束时间为17:00。", "Ends at 17:00. Starts at 09:31.", "timeOfDay"),
            ("另付两个月工资，延长三个月。", "Three months of pay. Extension of 3 months.", "monthsOfPay"),
            ("不得少于十日或超过二十日。", "At least 10 and at most 21 days.", "calendarDay"),
            ("一般量为一升，最高二升。", "Maximum 2100 mL. General quantity 1000 ml.", "milliliter"),
            ("紧急通知须在六小时内完成。", "Urgent notice within seven hours.", "hour"),
            ("口头通知提前一天，书面通知提前五天。", "Written notice 4 days ahead. Oral notice 1 day ahead.", "calendarDay"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn(f"review amount/{field}:", report["items"][0])

    def test_clock_normalization_does_not_confuse_midnight_and_noon(self):
        for zh, en in [("00:05", "12:05 a.m."), ("12:05", "12:05 pm"), ("15:02", "3:02 PM")]:
            self.assertEqual(self.pair(f"{zh}开始", f"Starts at {en}")["status"], "PASS")
        report = self.pair("00:05开始", "Starts at 12:05 p.m.")
        self.assertIn("ZH 00:05, EN 12:05", report["items"][0])

    def test_unmatched_properties_do_not_fall_back_to_the_same_unit(self):
        for zh, en in [
            ("普通申请至少10日且不超过20日，紧急申请3至5日。",
             "Ordinary applications take 10 to 20 days, urgent applications at least 3 and at most 5 days."),
            ("保证金300元。", "Rent is 400 yuan."),
            ("保证金300元。", "A different sum of 400 yuan."),
            ("赔偿三个月工资。", "A bonus of 2 months of wages."),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertNotEqual(report["status"], "WARN", report)
                if "普通申请" not in zh:
                    self.assertEqual(report["status"], "SKIP")
                    self.assertIn("not compared", " ".join(report["items"]))

    def test_currency_bands_keep_their_subject_and_scale(self):
        zh = "个人罚款为二千元至三万元，机构罚款为1万元至五万元。"
        en = "Institutions fined CNY 10,000–50,000. Individuals fined RMB 2,000–30,000."
        self.assertEqual(self.pair(zh, en)["status"], "PASS")
        report = self.pair(zh, en.replace("30,000", "35,000"))
        self.assertEqual(report["status"], "WARN", report)
        self.assertEqual(len(report["items"]), 1)
        self.assertIn("fine/individual/band/ceiling", report["items"][0])
        self.assertIn("ZH 30000, EN 35000", report["items"][0])
        self.assertNotEqual(self.pair("机构罚款为1万元至五万元。", "Individuals fined RMB 500–600.")["status"], "WARN")
        self.assertNotEqual(self.pair("押金3至5万元。", "Deposit RMB 30,000–50,000.")["status"], "WARN")

    def test_adjectives_are_local_and_coordinated_lists_need_a_witness(self):
        for zh, en, field in [
            ("答复限期十个工作日。", "Eleven-workday reply period.", "workingDay"),
            ("保存三年。", "A four-year retention period.", "year"),
            ("七日转送。", "An eight-day forwarding deadline.", "calendarDay"),
            ("罚款为成本的三倍以上七倍以下。", "Fine of three to eight times the cost.", "multiple"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn("amount/" + field, report["items"][0])
        for zh, en in [
            ("登记和复核有6小时、8小时两档。", "Registration takes 6 hours and review takes 8 hours."),
            ("审核和通知期限分别见附表，分为两个档次。", "Review takes 5 days and notification takes 1 day."),
            ("费用一至三万元。", "Fee of RMB 1–3 million."),
            ("至少四年。", "A three-to-five-year period."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_unassigned_lists_and_incompatible_tiers_are_not_paired(self):
        for zh, en in [
            ("登记、复核期限分别为6日、8日。", "Registration takes 6 days and review takes 8 days."),
            ("复核6小时，通知8小时。", "Review and notice take 6 hours, 8 hours respectively."),
            ("首次罚款100元至200元，再次罚款最低300元、最高500元。",
             "First fine between 100 and 200 yuan. Repeat fine of 300 to 500 yuan."),
            ("罚款为违法所得的二倍以上五倍以下。", "Fine of three to six times the sales amount."),
            ("两档分别为货值3至7倍、1至4倍。", "Ranges are 3–7 and 1–4 times the value."),
            ("首次罚款100元至200元。", "Repeat fine of 300 to 500 yuan."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")
        report = self.pair("罚款为违法所得的二倍以上五倍以下。", "Fine of two to six times the illegal gains.")
        self.assertIn("fine/gains/band/ceiling", report["items"][0])

    def test_no_role_inference_from_value_or_position(self):
        for zh, en in [
            ("通知七日。", "Reply in 8 days."),
            ("紧急上诉两日。", "Ordinary appeal in 4 days."),
            ("保证金三元。", "Fee of 5 yuan."),
            ("申请人答复十天。", "Respondent reply in 14 days."),
            ("书面通知三日，书面通知三日。", "Written notice in 4 days."),
            ("上限为半升。", "A cap of 750 ml."),
            ("原告上诉十天。", "Plaintiff appeal in 12 working days."),
            ("一般上限为一升。", "General maximum 1,000 millilitres."),
            ("自09:00开始，时长六小时。", "Starts at 09:00. Duration six hours."),
            ("补偿三个月工资。", "Compensation period of four months."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")
        report = self.pair("紧急上诉两日。", "Ordinary appeal in 4 days.")
        self.assertEqual(report["status"], "SKIP")
        self.assertIn("appeal/urgent", " ".join(report["items"]))


    def test_aligned_symbol_only_rows_require_a_unique_full_set(self):
        def scan(zh, en):
            for file, header, body in [(ZH, "Lean 4 建模符号", zh), (EN, "Lean 4 symbols", en)]:
                self.write(file, f"| Rule | {header} | Proof |\n|---|---|---|\n" + body)
            return scan_mapping_semantics(self.root, [ZH])

        zh = "| 保存六年 | `retain`、`duration` | — |\n"
        en = "| Retain for eight years | `duration`, `retain` | — |\n"
        self.assertIn("[symbols duration, retain] review amount/year", scan(zh, en)["items"][0])
        for a, b in [(zh + zh, en), (zh, en + en), (zh, en.replace(", `retain`", "")),
                     (zh, en.replace("`retain`", "`retain` text")), (zh.replace("—", "`rule`"), en)]:
            self.assertEqual(scan(a, b)["status"], "SKIP")

    def test_measurement_phrases_keep_unit_and_bound_separate(self):
        for zh, en, field in [
            ("押金最多七百元", "Deposit of up to 800 yuan", "yuan"),
            ("三项条件均须满足", "All four conditions are required", "count"),
            ("至少四名执法人员到场", "At least five officers attend", "person"),
            ("支付期限为五天", "Payment within six days", "calendarDay"),
            ("整月数不超过十七", "Whole months at most 18", "calendarMonth"),
            ("第三个工作日", "Working day four", "workingDay"),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertIn("review amount/" + field, self.pair(zh, en)["items"][0])
        for zh, en in [("押金不超过一千元", "Deposit not exceeding 1,000 yuan"),
                       ("两项条件", "Both conditions"),
                       ("押金五百元", "Deposit from 100 to 500 yuan"),
                       ("第三个工作日", "Within five working days"),
                       ("第十二条第七项", "Article 12 item 8")]:
            self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_duration_bands_are_typed_and_scoped(self):
        for zh, en, field in [
            ("保存期三至七年", "A three-to-eight-year retention period", "year"),
            ("普通期限两至四个月，紧急期限一至两个月",
             "Urgent period 1 to 3 months, ordinary period 2 to 4 months", "calendarMonth"),
            ("复核期二至四个工作日", "Review takes 2 to 5 working days", "workingDay"),
            ("停业两至六周", "Suspension for two to seven weeks", "week"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertIn(f"review amount/{field}", report["items"][0])
                self.assertIn("ceiling", report["items"][0])
        for zh, en in [
            ("五至十个月", "Five to ten years"),
            ("五至十个月", "Nine months"),
            ("保存五至十年", "Appeal in 5 to 9 years"),
            ("五至十个工作日", "Five to nine calendar days"),
            ("普通期限两至四年，另有普通期限五至七年", "Ordinary period 1 to 4 years"),
            ("一至三年", "From 2020 to 2023 years"),
            ("约五至九年", "Six to ten years"),
        ]:
            self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_different_dimensions_in_one_predicate(self):
        for zh, en, field in [
            ("七个工作日内一次通知", "One notice within 6 working days", "workingDay"),
            ("普通申请最多延长三个月", "Ordinary application extension of up to four months", "calendarMonth"),
            ("申报期限为十天", "File within eleven days", "calendarDay"),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertIn(f"review amount/{field}", self.pair(zh, en)["items"][0])
        for zh, en in [
            ("两名代表分别在十日和十五日提交", "Two representatives file within 12 days"),
            ("登记和复核分别为三个月、六个月", "Review in 6 months and registration in 3 months"),
            ("存款上限为5万元", "A fee cap of 50k yuan"),
            ("第三个工作日", "Day three"),
        ]:
            self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_group_certificate_agrees_with_all_bijections(self):
        from itertools import permutations, product
        from mapping_quantities import _certain_difference

        lists = [xs for n in range(5) for xs in product(range(3), repeat=n)]
        for xs, ys in product(lists, repeat=2):
            allowed = [ps for ps in permutations(ys) if xs and len(ps) == len(xs)]
            expected = bool(allowed) and all(ps != xs for ps in allowed)
            self.assertEqual(_certain_difference(xs, ys), expected, (xs, ys))

    def test_repeated_claims_do_not_identify_individual_pairs(self):
        zh = "甲项罚款30元，乙项罚款30元，丙项罚款90元。"
        en = "Fine 90 yuan. Fine 30 yuan. Fine 30 yuan."
        self.assertNotEqual(self.pair(zh, en)["status"], "WARN")
        report = self.pair(zh, en.replace("30", "90", 1))
        self.assertEqual(report["status"], "WARN")
        self.assertIn("fine/group", report["items"][0])
        self.assertIn("not compared", " ".join(report["items"][1:]))
        self.assertNotEqual(self.pair(zh, "Fine 40 yuan. Fine 50 yuan.")["status"], "WARN")
        self.assertNotEqual(self.pair(zh, "Fee 90 yuan. Fee 30 yuan. Fee 90 yuan.")["status"], "WARN")

    def test_quantifiers_do_not_substitute_for_observed_counts(self):
        for zh, en in [
            ("丧失任一项条件即撤销。", "Losing any one of the four conditions causes withdrawal."),
            ("每十户选举一人，代表人数超过二十人。", "One representative is elected for every ten households."),
            ("罚款上限五百元。", "Fine not exceeding 500 yuan."),
        ]:
            self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_symbol_fallback_never_erases_competing_provision_keys(self):
        self.write(ZH, "| 本条 | 引用条款 | 建模符号 | 内容 |\n|---|---|---|---|\n"
                       "| 第十条 | 第三条 | `Foo` | 罚款10元 |")
        self.write(EN, "| Article | Cited | Lean 4 symbols | Rule |\n|---|---|---|---|\n"
                       "| Article 11 | Article 3 | `Foo` | Fine 20 yuan |")
        self.assertEqual(scan_mapping_semantics(self.root, [ZH, EN])["status"], "SKIP")

    def test_explicit_forms_do_not_erase_role_or_salary_units(self):
        for zh, en in [
            ("第3天复核，通知于第五个自然日。", "Review on the third day. Notice on day 5."),
            ("第三个工作日通知。", "Review on working day 4."),
            ("答复的整月数不超过十。", "Appeal in whole months at most 12."),
            ("补偿三至五个月基本工资。", "Compensation period of three to six months."),
            ("三至五个月的工资。", "A period of 3 to 6 months."),
            ("期限三至五个月。", "Three to six months of base pay."),
            ("五至十个月。", "Five to nine months of basic salary."),
            ("累计3次警告，处罚合计5次。", "Three warnings in total and 5 cumulative penalties."),
            ("累计3次调查。", "Five cumulative events."),
            ("累计四次申请。", "Two cumulative penalties."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")
        self.assertEqual(self.pair("累计3次警告。", "Four cumulative warnings.")["status"], "WARN")
        self.assertEqual(self.pair("第三个工作日复核", "Review on working day 4")["status"], "WARN")


    def test_forced_pairs_match_exhaustive_oracle(self):
        from itertools import permutations
        from mapping_quantity_context import _forced

        for n in range(4):
            for mask in range(1 << (n * n)):
                edges = [[j for j in range(n) if mask & (1 << (i * n + j))] for i in range(n)]
                feasible = [p for p in permutations(range(n)) if all(j in edges[i] for i, j in enumerate(p))]
                expected = {i: j for i, j in enumerate(feasible[0] if feasible else ())
                            if all(p[i] == j for p in feasible)}
                self.assertEqual(_forced(edges), expected, edges)

    def test_unit_and_subject_from_independent_columns(self):
        def run(note, first="3–7", header="Individual fine"):
            self.write(ZH, "本表金额单位为万元。\n\n| 条款 | 单位罚款 | 个人罚款 |\n"
                       "|---|---|---|\n| 第七条 | 1–3 | 3–7 |")
            self.write(EN, note + "\n\n| Article | " + header + " | Entity fine |\n"
                       "|---|---|---|\n| Art. 7 | " + first + " | 1–3 |")
            return "\n".join(scan_mapping_semantics(self.root, [ZH, EN])["items"])

        note = "Amounts in this table are in units of CNY 10,000."
        self.assertNotIn("review amount", run(note))
        self.assertIn("fine/individual/ceiling", run(note, "3–9"))
        self.assertIn("review amount/yuan", run("This table is in RMB."))
        for bad in ("", note + "\n\nAnother paragraph.", note + "\n~~~\nx\n~~~",
                    "This table is in CNY 100.", note + " This table is in RMB.",
                    "The previous table is in RMB.", "This table is not in RMB."):
            self.assertNotIn("review amount", run(bad, "3–9"))
        self.assertNotIn("review amount", run(note, "3–9", "Individual fine (CNY)"))
        self.assertNotIn("review amount", run("This table is in RMB.", "3–9", "Individual fine (CNY) (CNY 10,000)"))

    def test_explicit_series_order_and_ambiguity(self):
        zh = "首次、再次分别罚款营业额的 7%、13%"
        en = "For repeat and first violations the fine is 13% and 7% of turnover respectively"
        self.assertNotIn("review amount", str(self.pair(zh, en)))
        self.assertIn("fine/turnover/first", str(self.pair(zh, en.replace("13% and 7%", "7% and 13%"))))
        for bad in (en.replace("respectively", ""), en.replace("first", "repeat"),
                    en.replace("turnover", "annual income"), en.replace("and 7%", "")):
            self.assertNotIn("review amount", str(self.pair(zh, bad.replace("13%", "18%"))))

    def test_incomplete_units_survive_uncertain_fine_ownership(self):
        for zh_verb, en_verb in (("应当", "must"), ("必须", "shall"), ("可", "may")):
            zh = f"结果待核。对个人{zh_verb}处以罚款：普通档 1–3，加重档 5–9。"
            for first, last in ((3, 9), (4, 10)):
                en = (f"Result is undetermined. Individuals {en_verb} pay a fine: "
                      f"ordinary 1–{first}, aggravated 5–{last}.")
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "PASS", report)
                self.assertEqual(len(report["items"]), 1, report)
                self.assertIn("unit-unspecified@incomplete-series/fine", str(report))
                self.assertNotIn("yuan@", str(report))
                self.assertIn("demo.md:3", str(report))

    def test_respective_percentage_intervals_bind_both_endpoints_by_tier(self):
        for first in ("1–3%", "1%至3%"):
            zh = f"首次、再次分别罚款营业额的 {first}、5–9%。"
            for repeat in ("5–9%", "5 percent to 9 percent", "5 to 9 percent"):
                en = f"For repeat and first violations the fine is {repeat} and 1–3% of turnover respectively."
                self.assertFalse(self.pair(zh, en)["items"])
                for changed, expected in ((en.replace("5", "6"), "repeat/floor"),
                                          (en.replace("3%", "4%"), "first/ceiling")):
                    report = self.pair(zh, changed)
                    self.assertEqual(report["status"], "WARN", report)
                    self.assertEqual(len(report["items"]), 1, report)
                    self.assertIn("fine/turnover/" + expected, str(report))
            for bad in ("9% and 3%", "10–9% and 1–3%", "6–9% and 1–4"):
                en = f"For repeat and first violations the fine is {bad} of turnover respectively."
                report = self.pair(zh, en)
                self.assertIn("not compared: percent@", str(report))
                self.assertNotIn("review amount", str(report))

    def test_fine_multipliers_require_same_severity_and_basis(self):
        labels = (("较大", "Relatively large", "elevated"), ("重大", "Major", "major"),
                  ("特别重大", "Especially major", "critical"))
        for zh_label, _, role in labels:
            zh = f"{zh_label}档罚款为违法所得的1–3倍,加重档罚款为违法所得的5–9倍。"
            for _, en_label, en_role in labels:
                for basis in ("illegal gains", "income"):
                    en = (f"Aggravated fine: 5–9 times illegal gains, "
                          f"{en_label} fine: 1–4 times {basis}.")
                    report = self.pair(zh, en)
                    if role == en_role and basis == "illegal gains":
                        self.assertIn(f"fine/{role}/gains/band/ceiling", str(report))
                        self.assertEqual(report["status"], "WARN", report)
                    else:
                        self.assertNotIn("review amount", str(report))
                        self.assertIn("not compared: multiple@", str(report))

    def test_grouped_rates_and_decimal_endpoints_are_not_truncated(self):
        for zh, en in (("1000%、1300%", "1,000% and 1,300%"),
                       ("900–1000.5%、1200–1300%", "900–1,000.5% and 1,200–1,300%")):
            left = f"首次、再次分别罚款营业额的 {zh}。"
            right = f"For first and repeat violations the fine is {en} of turnover respectively."
            self.assertFalse(self.pair(left, right)["items"])
            changed = self.pair(left, right.replace("1,300", "1,310"))
            self.assertEqual(len(changed["items"]), 1, changed)
            self.assertIn("ZH 1300, EN 1310", str(changed))
            broken = self.pair(left, right.replace("1,300", "1,30"))
            self.assertIn("not compared: percent@", str(broken))
            self.assertNotIn("review amount", str(broken))

    def test_tier_is_local_even_when_the_governing_noun_is_elided(self):
        for basis, translation in (("违法所得", "illegal gains"), ("营业额", "turnover"),
                                   ("成本", "costs")):
            zh = f"较大档罚款为{basis}的2–6倍，重大档为{basis}的8–13倍。"
            for reverse in (False, True):
                for high in (13, 14):
                    tiers = [("Relatively large", "2–6"), ("Major", f"8–{high}")]
                    if reverse:
                        tiers.reverse()
                    en = ", ".join(f"{grade} {'tier' if i else 'fine'}: {amount} times {translation}"
                                   for i, (grade, amount) in enumerate(tiers))
                    report = self.pair(zh, en)
                    self.assertEqual(len(report["items"]), int(high != 13), report)
                    if high != 13:
                        self.assertIn("review amount/multiple: ZH 13, EN 14 (fine/major/", str(report))
                    for unrelated in ("Especially major", "Ordinary"):
                        other = self.pair(zh, en.replace("Major", unrelated))
                        self.assertNotIn("review amount", str(other))
                        self.assertIn("not compared: multiple@", str(other))

    def test_grade_does_not_depend_on_an_explicit_fine(self):
        for zh_noun, en_noun in (("", ""), ("赔偿", "compensation")):
            zh = f"特别重大档{zh_noun}为营业额的3–7倍"
            for grade in ("Relatively serious", "Major"):
                en = f"{grade} tier {en_noun}: 3–9 times turnover"
                report = self.pair(zh, en)
                self.assertIn("not compared: multiple@", str(report))
                self.assertNotIn("review amount", str(report))

    def test_multiplier_tiers_respect_a_separate_subject_heading(self):
        zh = "较大档罚款为违法所得的1–3倍,重大档为违法所得的5–9倍。"
        for high in (9, 10):
            for noun in ("tier fine", "tier"):
                tiers = f"Relatively large fine: 1–3 times illegal gains, major {noun}: 5–{high} times illegal gains."
                for person, owner in (("对个人，", "For individuals, "), ("对机构，", "For entities, ")):
                    with self.subTest(high=high, noun=noun, owner=owner):
                        same = self.pair(person + zh, owner + tiers)
                        self.assertEqual(len(same["items"]), int(high != 9), same)
                        if high != 9:
                            self.assertIn("ZH 9, EN 10", str(same))
                        for other in ("", "For entities, " if "individuals" in owner else "For individuals, "):
                            mixed = self.pair(person + zh, other + tiers)
                            self.assertNotIn("review amount", str(mixed))
                            self.assertIn("not compared: multiple@", str(mixed))
            colon = self.pair("对个人：" + zh, "For entities: " + tiers)
            self.assertNotIn("review amount", str(colon))
            self.assertIn("not compared: multiple@", str(colon))
            plain = self.pair(zh, tiers)
            self.assertEqual(len(plain["items"]), int(high != 9), plain)

    def test_detached_multiplier_heading_does_not_narrow_a_group_or_cross_a_sentence(self):
        first = "较大档罚款为违法所得的1–3倍"
        en = "Entity relatively large fine: 1–4 times illegal gains."
        for join in ("、", "或", "与", "以及"):
            mixed = self.pair(f"对个人{join}机构，{first}。", en)
            self.assertNotIn("review amount", str(mixed))
            self.assertIn("not compared: multiple@", str(mixed))
        for join in ("and", "or"):
            mixed = self.pair("机构" + first, f"For individuals {join} entities, " + en.split(" ", 1)[1])
            self.assertNotIn("review amount", str(mixed))
            self.assertIn("not compared: multiple@", str(mixed))
        zh = f"对个人，{first}。重大档罚款为违法所得的5–9倍。"
        other = "For entities, relatively large fine: 1–3 times illegal gains. Major fine: 5–10 times illegal gains."
        self.assertIn("ZH 9, EN 10 (fine/major/gains/band/ceiling)", str(self.pair(zh, other)))
        uncertain = self.pair(
            "对个人，较大档应当罚款为违法所得的1–3倍,重大档罚款为违法所得的5–9倍。",
            "For entities, the relatively large fine is 1–3 times illegal gains, major tier fine: 5–10 times illegal gains.",
        )
        self.assertNotIn("review amount", str(uncertain))
        self.assertIn("not compared: multiple@", str(uncertain))

    def test_multiplier_heading_stops_at_uncertain_scope(self):
        en = "Ordinary fine: 1–3 times turnover, major fine: 5–10 times turnover."
        for prefix, rest in (("普通档罚款为营业额的1–3倍。", "重大档为营业额的5–9倍"),
                             ("普通档罚款为营业额的1–3倍，", "重大档为成本的5–9倍"),
                             ("个人普通档罚款为营业额的1–3倍，", "重大档为营业额的5–9倍"),
                             ("普通档罚款为营业额的1–3倍，", "机构重大档为营业额的5–9倍"),
                             ("普通档罚款为营业额的1–3倍，", "重大档赔偿为营业额的5–9倍"),
                             ("普通档罚款为营业额的1–3倍，", "另有规定，重大档为营业额的5–9倍")):
            report = self.pair(prefix + rest, en)
            self.assertNotIn("review amount", str(report))
            self.assertIn("not compared: multiple@", str(report))

        # A shared omission is not evidence that the two headings agree.
        for zh_head, en_head in (("个人普通档罚款", "Entity ordinary fine"),
                                 ("普通档罚款", "Ordinary compensation"),
                                 ("普通档应当罚款", "Ordinary fine")):
            zh = f"{zh_head}为营业额的1–3倍，重大档为营业额的5–9倍。"
            for high in (9, 10):
                en = (f"{en_head}: 1–3 times turnover, "
                      f"major tier: 5–{high} times turnover.")
                report = self.pair(zh, en)
                self.assertNotIn("review amount", str(report))
                self.assertIn("not compared: multiple@", str(report))

    def test_currency_does_not_cross_a_broken_series(self):
        zh = "罚款为普通档 2元至4元,加重档 5元至9元"
        en = "Fine: CNY 5–9 for aggravated, 2–4 for ordinary"
        self.assertNotIn("review amount", str(self.pair(zh, en)))
        self.assertIn("fine/general/floor", str(self.pair(zh, en.replace("2–4", "3–4"))))
        for bad in ("3–4 years", "3–4%", "USD 3–4", "3–4 million", "3–4 and 6–7", "3–4 for minor"):
            self.assertNotIn("review amount", str(self.pair(zh, en.replace("2–4", bad))))

    def test_labelled_ranges_keep_their_own_dimension(self):
        for zh_sep, en_sep in ((",", ", "), ("。", ". ")):
            zh = zh_sep.join(("普通档罚款为违法所得的1–3倍", "加重档罚款为违法所得的5–9倍"))
            for low in (3, 4):
                for high in (9, 10):
                    tiers = (f"Ordinary fine: 1–{low} times illegal gains",
                             f"Aggravated fine: 5–{high} times illegal gains")
                    for en in (en_sep.join(tiers), en_sep.join(reversed(tiers))):
                        with self.subTest(en=en):
                            report = self.pair(zh, en)
                            expected = [tier for tier, changed in (
                                ("ordinary", low != 3), ("aggravated", high != 9)) if changed]
                            self.assertEqual(report["status"], "WARN" if expected else "PASS", report)
                            self.assertEqual(len(report["items"]), len(expected), report)
                            self.assertNotIn("yuan@", str(report))
                            for tier in expected:
                                self.assertIn(f"fine/{tier}/gains/band/ceiling", str(report))
                                self.assertIn("review amount/multiple:", str(report))

    def test_currency_reservation_requires_evidence_per_range(self):
        for unit in ("times illegal gains", "months", "percent", "USD"):
            plain = f"Fine: minor 2–6 {unit}, major 7–12 {unit}"
            prose, series = split_series(plain)
            # Percentage lists have their own parser and may be pending.
            if unit == "percent":
                self.assertEqual(series, {("percent", "fine"): ()})
            else:
                self.assertEqual((prose, series), (plain, {}))
            money, other = "minor RMB 1–3", f"major 7–12 {unit}"
            for items in ((money, other), (other, money)):
                prose, pending = split_series("Fine: " + ", ".join(items))
                self.assertIn(other, prose)
                self.assertNotIn("1–3", prose)
                self.assertEqual(pending, {("yuan", "fine"): ()})
        bare = "Fine: minor 2–6, major 7–12"
        self.assertEqual(split_series(bare), (bare, {("unit-unspecified", "fine"): ()}))
        # A later currency cannot be projected backwards.
        prose, pending = split_series(bare.replace("7–12", "CNY 7–12"))
        self.assertIn("2–6", prose)
        self.assertEqual(pending, {("yuan", "fine"): ()})

    def test_user_count_requires_the_same_population(self):
        zh = "注册用户9万以上或日活跃用户2万以上"
        en = "at least 20,000 daily active users or at least 90,000 registered users"
        self.assertNotIn("review amount", str(self.pair(zh, en)))
        self.assertIn("daily-active/minimum", str(self.pair(zh, en.replace("20,", "21,"))))
        self.assertNotIn("review amount", str(self.pair(zh, en.replace("daily", "monthly").replace("20,", "21,"))))

    def test_scoped_lists_keep_subjects_and_modalities(self):
        zh = "个人首次、再次分别罚款营业额的 7%、13%"
        en = "For entities, first and repeat violations incur a fine of 8% and 14% of turnover respectively"
        self.assertNotIn("review amount", str(self.pair(zh, en)))
        self.assertIn("fine/individual", str(self.pair(zh, en.replace("entities", "individuals"))))
        zh = "个人罚款为普通档 2元至4元,加重档 5元至9元"
        for owner in ("Entity", "Mandatory individual"):
            en = owner + " fine: CNY 5–9 for aggravated, 3–4 for ordinary"
            self.assertNotIn("review amount", str(self.pair(zh, en)))

    def test_quantified_predicate_and_boundary(self):
        self.assertIn("all-negated", str(self.pair("六类均被否定", "all seven negated")))
        self.assertNotIn("review amount", str(self.pair("六类均被否定", "all seven confirmed")))
        self.assertNotIn("review amount", str(self.pair("六类均被否定", "any seven negated")))
        self.assertIn("headcount-boundary", str(self.pair("以二百人为界", "split at 201 employees")))

    def test_partial_extraction_cannot_bridge_tiers(self):
        for zh, en in (
            ("普通档六类均被否定，加重档否定全部七类。",
             "The ordinary tier negates all six categories. For the aggravated tier, all seven categories are negated."),
            ("县级以二百人为界，省级门槛为五百人。",
             "The county threshold is 200 workers. Provincial entities are split at 500 employees."),
            ("一般企业以二百人为界，小微企业门槛为五十人。",
             "The threshold for ordinary enterprises is 200 workers, small enterprises are split at 50 employees."),
            ("一般企业以二百人为界，小微企业门槛为五十人。",
             "The threshold for ordinary enterprises is 200 workers. Small enterprises are split at 50 employees."),
        ):
            self.assertNotIn("review amount", str(self.pair(zh, en)))

    def test_population_period_is_local_to_the_named_population(self):
        zh = "注册用户9万以上或月活跃用户2万以上"
        en = "at least 20,000 monthly active users or at least 90,000 registered users"
        self.assertNotIn("review amount", str(self.pair(zh, en)))
        for number, name in (("20,", "monthly-active"), ("90,", "registered")):
            report = self.pair(zh, en.replace(number, "30,"))
            self.assertIn(f"person: ZH {number[:2]}000, EN 30000 ({name}/minimum)", str(report))
        self.assertNotIn("review amount", str(self.pair(zh, en.replace("monthly", "daily").replace("20,", "21,"))))

    def test_explicit_contrasts(self):
        for zh, en, marker in [
            ("持有人不得披露", "The holder may disclose", "modality/holder disclose: ZH prohibition, EN permission"),
            ("持有人应当报告", "The holder may report", "modality/holder report: ZH duty, EN permission"),
            ("持有人可以申请", "The holder must not apply", "modality/holder apply: ZH permission, EN prohibition"),
            ("`A`且`B`", "B or A", "connective/A,B: ZH all, EN any"),
            (r"A\|\|B", "A ∧ B", "connective/A,B: ZH any, EN all"),
            ("须同时满足两条件", "Either condition suffices", "conditions: ZH all, EN any"),
            ("本条不适用", "This article applies.", "applicability: ZH inapplicable, EN applicable"),
            ("资料缺失时仍为待核。", "For missing records, the result is negated.", "outcome: ZH undetermined, EN negated"),
            ("输出为待核", "Returns `.negated`.", "outcome: ZH undetermined, EN negated"),
            ("结果不成立", "The result is established.", "outcome: ZH negated, EN established"),
            ("十五个工作日", "16 business days", "amount/workingDay: ZH 15, EN 16"),
            ("处二万元罚款", "A fine of 2,000 yuan", "amount/yuan: ZH 20000, EN 2000"),
            ("百分之十", "11%", "amount/percent: ZH 10, EN 11"),
            ("超过10日", "at least 10 days", "bound/calendarDay: ZH >, EN >="),
            ("五年以下", "less than 5 years", "bound/year: ZH <=, EN <"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertEqual(len(report["items"]), 1)
                self.assertIn(marker, report["items"][0])
                self.assertIn("no legal verdict", report["detail"])

    def test_modal_requires_the_same_single_claim(self):
        for zh, en in [
            ("不得报告。获准后可登记。", "Must report."),
            ("不得报告", "Register first, then the holder must report."),
            ("持有人可以报告", "The applicant must report."),
            ("申请人可以报告", "The applicant must register."),
            ("申请人可以报告", "Must report."),
            ("甲说申请人可以报告", "The applicant must report."),
            ("申请人可以报告", "The applicant says it must report."),
            ("不得拒绝报告", "Must report."),
            ("允许不报告", "Must report."),
            ("不得不报告", "May report."),
            ("不得报告", "Must not fail to report."),
            ("严禁披露", "Must refrain from disclosure"),
            ("如果获得许可则可以报告", "Must report."),
            ("可以报告但须备案", "Must report."),
            ("A 不得 `sendNotice`", "B may `sendNotice`."),
            ("A 不得 `sendNotice`", "A may `sendOrder`."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "SKIP")
        report = self.pair("A 不得 `sendNotice`", "A may `sendNotice`.")
        self.assertEqual(report["status"], "WARN")
        self.assertIn("modality/A sendNotice", report["items"][0])

    def test_numbers_reject_invalid_or_ambiguous_units_and_negated_bounds(self):
        for zh, en in [
            ("15日", "CNY 15 days"),
            ("1万元", "CNY 10,00"),
            ("1万元", "CNY 2/3"),
            ("1万元", "CNY 1e4"),
            ("10元", "CNY 1.5 million"),
            ("3−5日", "6 days"),
            ("2至3日", "5 days"),
            ("百分之三元", "5%"),
            ("-4元", "5 yuan"),
            ("1/2元", "3 yuan"),
            ("0" * 5000 + "8元", "7 yuan"),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "SKIP")
        for zh, en in [
            ("1.5万元", "CNY 15,000"),
            ("不得低于百分之三点五", "not less than 3.5 percent"),
            ("不得超过十五日", "must not exceed 15 calendar days"),
            ("五个工作日以上", "no fewer than 5 business days"),
            ("不少于5个工作日", "not at most 5 working days"),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "PASS")
        report = self.pair("不得超过十五日", "less than 15 calendar days")
        self.assertIn("bound/calendarDay: ZH <=, EN <", report["items"][0])

    def test_explicit_bounds_are_distinct_from_boundary_examples(self):
        for zh, en, field in [
            ("期限不少于 8 年。7 年不足，8、9 年达下限。", "At least 9 years.", "amount/year: ZH 8, EN 9"),
            ("连续六年以上。满六年为门槛，连续五年不成立。", "At least seven years.", "amount/year: ZH 6, EN 7"),
            ("三十一年以上", "at least thirty-two years", "amount/year: ZH 31, EN 32"),
            ("不少于二十年", "more than twenty years", "bound/year: ZH >=, EN >"),
            ("至少七年", "less than seven years", "bound/year: ZH >=, EN <"),
            ("十五个工作日", "Sixteen working days", "amount/workingDay: ZH 15, EN 16"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn(field, report["items"][0])
        for zh, en in [
            ("三十五年以上", "at least thirty five years"),
            ("六年以上。五年不成立。", "At least six years. Five years fall short."),
            ("不少于5年，最低期限为5年以上", "no fewer than five years"),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "PASS")

    def test_no_guessing_from_ranges_dates_or_competing_durations(self):
        for zh, en in [
            ("三至五年", "six years"),
            ("五年", "three to six years"),
            ("四年", "between two and five years"),
            ("五年", "three or four years"),
            ("四年", "one hundred and six years"),
            ("五年", "twenty twenty-six years"),
            ("两三年", "six years"),
            ("五年左右", "six years"),
            ("五年", "about six years"),
            ("5年半", "six years"),
            ("第六年", "five years"),
            ("第十五年", "six years"),
            ("二〇二六年九月二日", "five days"),
            ("约为五年", "three years"),
            ("二〇二六年", "five years"),
            ("2025年1月1日", "six years"),
            ("少于两年或超过五年", "six years"),
            ("三年", "at least two years and at most five years"),
            ("三年", "two years or four years"),
            ("至少五年。另须保存三年。", "six years"),
            ("不少于五年。四年符合。", "six years"),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "SKIP")

    def test_single_threshold_including_examples_and_explicit_units(self):
        for zh, en, field in [
            ("期限不超过七日。八日超限。", "Up to six days. Eight days fail.", "amount/calendarDay"),
            ("期限超过三年", "Beyond four years", "amount/year"),
            ("门槛为80元。79元未达，80元和81元均达到。", "At arrears of 90 yuan.", "amount/yuan"),
            ("坡度二十度以上含二十度本数。", "Twenty-one degrees or more includes exactly 20 degrees on a slope.", "amount/degree"),
            ("至少四人", "At least five people", "amount/person"),
            ("三名以上人员。2 人不足，3、4 人仍需核查。", "At least four inspectors.", "amount/person"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn(field, report["items"][0])
        for zh, en in [
            ("百分之零点五", "zero point five percent"),
            ("1.5元", "RMB one point five"),
            ("1.5元", "CNY one point five yuan"),
            ("温度二十度", "Thirty degrees Celsius"),
            ("八度", "Seven degrees"),
            ("第三名", "two people"),
            ("门槛为四十元。另收十元。", "At arrears of fifty yuan."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "SKIP")

    def test_units_and_roles_survive_other_numbers(self):
        for zh, en, field in [
            ("期限为八个公历月，前一日仍有效。", "9 calendar months. The previous day counts.", "calendarMonth"),
            ("最近五年收入与一年利息的两倍。", "Income for the last six years and 2 times annual interest.", "year"),
            ("最近五年收入与一年利息的两倍。", "Income for the last five years and 3 times annual interest.", "multiple"),
            ("日均不超过三小时，每周累计不超过十八小时。",
             "Weekly total at most 18 hours and daily average at most four hours.", "hour"),
            ("日均不超过三小时，每周累计不超过十八小时。",
             "Daily average at most 3 hours and weekly total at most 19 hours.", "hour"),
            ("按整数分比较，应付为0时待查。", "In integer fen, 2 fen due leaves the result unresolved.", "fen"),
            ("超过三万元。基准三万元。", "Exceeding RMB 30,001. Reference value RMB 30,000.", "yuan"),
            ("提前二十日公告。二十日为期限。", "Announce 21 days in advance. A 20-day period.", "calendarDay"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn(f"review amount/{field}:", report["items"][0])

    def test_comparable_boundary_examples(self):
        for zh, en, unit in [
            ("8、9日均在限内，10日超限。", "Both 8 and 10 days qualify, while 10 exceeds the limit.", "calendarDay"),
            ("计入日为12、13日均合限。", "A counted day of 12 or 14 is timely.", "calendarDay"),
            ("2、3个月符合，4个月不符。", "The ceiling admits 2 and 4 months and excludes 4.", "calendarMonth"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertIn(f"review amount/{unit}:", report["items"][0])
                self.assertIn("accepted", report["items"][0])

    def test_scoped_measures_do_not_compare_unrelated_examples(self):
        for zh, en in [
            ("按整数分比较，应付为0。", "In integer fen, zero due."),
            ("应付为0。", "1 fen due."),
            ("每月检查三次，罚款为货值两倍。", "Inspect three times a month. Fine is twice the value."),
            ("应付为2元。按整数分比较。", "10 fen due."),
            ("8、9日均在限内，10日超限。", "Both 9 and 8 days qualify."),
            ("8、9日均在限内，10日超限。", "Both 8 and 10 working days qualify."),
            ("8、9日均在限内，10日超限。", "Both 8 and 10 days fail."),
            ("至少提前7个自然日。提前6日仅适用例外。",
             "At least 7 calendar days in advance. 6 days only in exceptional cases."),
            ("最近三年利润与一年利息的四倍。", "Profits for the last three years and four times annual interest."),
            ("提前三十日公告。另行提前十五日公告。", "Announce 20 days in advance."),
            ("每周累计20小时，日均3小时。", "Daily average 3 hours and weekly total 20 hours."),
            ("每周累计20小时，日均3小时。", "A weekly total of 20 hours."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_compare_amounts_and_bounds_only_for_the_same_role(self):
        for zh, en in [
            ("日均3小时。", "A weekly total of 20 hours."),
            ("日均不超过3小时。", "A weekly total of at least 20 hours."),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "SKIP")
                self.assertIn("0 row pair(s) with comparable signals", report["detail"])
        self.assertEqual(self.pair("日均不超过3小时。", "Daily average at least 3 hours.")["status"], "WARN")
        self.assertEqual(self.pair("超过十元", "At least 10 yuan.")["status"], "WARN")

    def test_role_specific_counts_and_exact_fractions(self):
        for zh, en, field in [
            ("至少一项成立", "At least two of the conditions apply.", "count"),
            ("共六个阶段，三项必要条件。", "Seven stages, three required items.", "count"),
            ("各执一份", "Each gets two copies.", "count"),
            ("上一级", "Two levels up.", "level"),
            ("从中指定一人。", "Designate 2 of them.", "person"),
            ("占全体的三分之一。", "One fourth of all members.", "fraction"),
            ("20、21、22个完整公历年", "20, 21 and 23 full calendar years", "year"),
            ("第4、5日均在五日内。", "Days 4 and 6 qualify.", "calendarDay"),
            ("十日内答复。十日按日历日计。", "Reply within 11 days.", "calendarDay"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn(f"review amount/{field}:", report["items"][0])

    def test_equivalent_and_incomparable_count_phrases(self):
        for zh, en in [
            ("两阶段，三项必要条件。", "Three required items in two stages."),
            ("双方各执一份", "Both keep a copy."),
            ("五分之一。", "One-fifth."),
            ("三分之一。", "2 sixths."),
            ("后两项在最近三年内适用。", "The latter two apply in the last three years."),
            ("一" * 5000 + "份", "Two copies."),
            ("两个阶段。", "Two stages."),
            ("五分之二。", "Two-fifths."),
            ("零分之一。", "One half."),
            ("百分之一。", "One third."),
            ("上一级。", "One level down."),
            ("1、2、3个完整公历年", "One, two and three full calendar years."),
            ("三份。", "Three stages."),
            ("至少三项。", "At least six months."),
            ("一至四日并可延长至30日。", "1 to 4 days with an extension up to 30 days."),
            ("不足3个月，36个月以下，最多6个月。", "3 months, up to 6 months or 36 months."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")
        self.assertEqual(self.pair("三分之一。", "Two sixths.")["status"], "PASS")

    def test_paired_periods_and_scaled_currency(self):
        for zh, en, field in [
            ("期限为10至25日，含两端。", "The period is 10 to 26 days inclusive.", "amount/calendarDay"),
            ("期限10至25日。", "11–25 calendar days.", "amount/calendarDay"),
            ("至少200万元。", "At least RMB 3 million.", "amount/yuan"),
            ("余额为三千元。", "Balance of CNY four thousand.", "amount/yuan"),
            ("查验情况待查。", "The check remains negated.", "outcome"),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn(field, report["items"][0])
        for zh, en in [
            ("20至40日", "20 to 40 days"),
            ("1亿元", "RMB 100 million"),
            ("100万元", "CNY 1 million"),
            ("三十日内", "Within thirty days"),
            ("余额待核。", "The balance remains unresolved for an applicant."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "PASS")

    def test_skip_partial_ranges_population_rates_and_multiple_claims(self):
        for zh, en in [
            ("1000至2000日", "1,000 to 2000 days"),
            ("150万元", "RMB one million and 500,000"),
            ("申请待查，复核不成立。", "The application remains pending; review result negated."),
            ("罚款2万至8万元。", "Fine of CNY 20,000–80,000."),
            ("每 500 人一席，人口超过 3000 适用上限。", "One seat per 500. A cap applies above 3000 people."),
            ("分别比较，8年不足，9年和10年达标。", "8 years falls short, 9 and 10 qualify."),
            ("分别为2亿元、3亿元。", "RMB 200 million and 300 million respectively."),
            ("10至20日。", "10 to 20 business days."),
            ("10至20日。", "10 to 15 days or 18 to 20 days."),
            ("理由仍为否定，程序待核。", "Grounds remain negated and the procedural test stays open regardless of refusal."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "SKIP")

    def test_outcome_after_contrast_inversion_and_input_uncertainty(self):
        for zh, en in [
            ("两种方案分别判断，第二项待核。", "One approach grants relief while the other test remains open."),
            ("一项缺证，否则结果待核。", "One gap leaves the ratio unknown. Otherwise the outcome stays unresolved."),
            ("提交义务成立，是否按期提交待核。", "The filing duty applies. Timeliness remains unresolved."),
            ("事实缺失时仍待核。", "Only if the evidence is unknown does the result remain unresolved."),
            ("三项结果依次为缺项、合格、待核。", "The respective outcomes are a lapse, compliance and unresolved."),
            ("其余结论不变，本项未定。", "Missing records leave eligibility unresolved without affecting the fee."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "PASS")
                changed = re.sub(r"\b(?:open|unresolved)\b", "negated", en)
                report = self.pair(zh, changed)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn("review outcome: ZH undetermined, EN negated", report["items"][0])

    def test_distinct_claims_and_conditional_states_are_still_ambiguous(self):
        for zh, en in [
            ("结论待核。", "While the test remains negated, no appeal lies."),
            ("结论待核。", "Please wait while the test remains negated."),
            ("结论待核。", "If the date is missing while the test remains negated, stop."),
            ("结论待核。", "Only when the facts are negated, contact the court."),
            ("结论待核。", "A result is unknown. Otherwise the result remains negated."),
            ("结论待核。", "The result is not negated without affecting the fee."),
            ("结论待核。", "If the respective findings are success, a lapse and negated, stop."),
            ("结论待核。", "The respective findings are unknown, a lapse and negated."),
            ("结论待核。", "The respective outcomes are a lapse, relief and not negated."),
            ("义务成立，金额待核。", "The result is negated."),
            ("条件成立，是否及时不应推定为待核。", "The result is negated."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_outcome_is_not_its_premise(self):
        for zh, en in [
            ("核对未完成时结果未决。", "An incomplete check leaves the outcome unresolved."),
            ("未核实时保留未定。", "Without evidence the result stays unknown rather than presumed."),
            ("是否通过待核。", "Whether it applies remains unknown."),
            ("两项均待核。", "Both checks are unresolved."),
            ("其他情形待定。", "Other cases are undetermined."),
            ("一项未定时整体保持未定。", "One unknown input leaves the result unresolved."),
            ("审核资料不齐则保留未定。", "Missing evidence keeps both checks pending."),
            ("一项缺失则结论待核。", "An incomplete record leaves the check open."),
            ("两项均待核。", "The assessment remains unknown while verification is pending."),
            ("证据待核时结果否定。", "When evidence is unknown, the result is negated."),
            ("甲为成立，乙为否定，最终结果为待核。", "A is established, B is negated, the final result is unresolved."),
            ("读法甲为成立，共识为待定。", "Reading A is established, and the consensus is undetermined."),
            ("不得推定达标。整体保持待核。", "Do not assume success. The result remains undetermined."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "PASS")
                known_negative = "结果否定" in zh
                changed = en.replace("negated", "undetermined") if known_negative else re.sub(
                    r"(?:open|unresolved|undetermined|unknown|pending)(?= while | rather than |[.]$)", "negated", en, count=1
                )
                report = self.pair(zh, changed)
                self.assertEqual(report["status"], "WARN", report)
                self.assertIn("review outcome:", report["items"][0])

    def test_skip_negated_claims_ambiguous_results_and_non_status_prose(self):
        for zh, en in [
            ("结果并非待核", "Result is negated."),
            ("结论待定", "The outcome is not established."),
            ("若结果待核，应提交材料。", "Result is negated."),
            ("结果否定", "If the result remains unknown, contact the court."),
            ("结果否定", "An unknown date leaves the office open."),
            ("结果否定", "The case remains open."),
            ("结果否定", "The result is pending review."),
            ("结果否定", "The result is unknown or the outcome is established."),
            ("结果待核", "Result is negated. Result is established."),
            ("结果待核", "The final result is negated. The final result is established."),
            ("甲的结果待核，乙的结果否定。", "Result is established."),
            ("结果待核", "The result is not_negated."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "SKIP")

    def test_distinct_outputs_premises_and_procedural_states(self):
        for zh, en in [
            ("确认承担责任，金额待核。", "Liability remains established; amount pending."),
            ("资格成立，金额待核。", "Eligibility remains established; the amount is undetermined."),
            ("甲说结果成立，乙说不成立。", "Reading A is established; reading B returns negated."),
            ("事实未定，不意味着结果否定。", "The facts remain unknown, which does not mean the result is negated."),
            ("若证据未定，结果成立。", "Where evidence remains unknown, eligibility is established."),
            ("资格结果不成立，案件仍在审理。", "Eligibility is not established; the case remains pending."),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertNotEqual(self.pair(zh, en)["status"], "WARN")

    def test_same_proof_different_paragraphs(self):
        zh = "| 8(1) | 结果待核 | `shared` |\n| 8(2) | 结果成立 | `shared` |"
        en = "| Art. 8(2) | Result established | `shared` |\n| 8(1) | Result negated | `shared` |"
        report = self.scan(zh, en)
        self.assertEqual(report["status"], "WARN")
        self.assertEqual(len(report["items"]), 1)
        self.assertIn(f"{ZH}:3 / {EN}:4 [Art.8(1)] review outcome:", report["items"][0])

    def test_equivalent_signals(self):
        for zh, en in [
            ("不得披露", "Must not disclose"),
            ("不可以披露", "Is not permitted to disclose"),
            ("输出为否定", "Returns `FactStatus.negated`."),
            ("申请人**应当**申请", "The applicant is required to apply."),
            ("申请人[可以](https://example.org/90)申请", "The applicant is permitted to apply."),
            ("A 或者 B", "B or A"),
            ("任一条件", "Any of the conditions"),
            ("缺少凭据时待核。", "Missing evidence leaves a result unresolved."),
            ("结果待核", "The status is unknown."),
            ("不得低于百分之五", "Shall not be less than 5%"),
            ("２万元", "CNY 20,000"),
            ("超过三天", "> 3 days"),
            ("不超过七日", "no more than 7 days"),
            ("5个工作日，3个月", "3 months and 5 working days"),
        ]:
            with self.subTest(zh=zh, en=en):
                self.assertEqual(self.pair(zh, en)["status"], "PASS")

    def test_uncertain_prose_is_explicitly_uncompared(self):
        for zh, en in [
            ("可以选择不披露，但必须登记", "May elect not to disclose"),
            ("不得拒绝申请", "Must accept the application"),
            ("不得超过两个月", "The time limit may not exceed 60 days"),
            ("缺证不应保持待核", "Result is negated"),
            ("7日，按工作日核定", "8 days, counted in working days"),
            ("30个工作日", "30 days"),
            ("5日或7日", "10 days"),
            ("100万元", "CNY 1.5 million"),
            ("适用条件之一", "This article does not apply."),
            ("结果成立或结果未定", "Returns negated"),
            ("A 且 B", "A or C"),
            ("A 且 B 或 C", "A or B"),
            ("人民法院和当事人", "An applicant or a holder"),
            ("未作结论", "The application is pending review."),
        ]:
            with self.subTest(zh=zh, en=en):
                report = self.pair(zh, en)
                self.assertEqual(report["status"], "SKIP", report)
                self.assertIn("without shared signals", report["items"][0])

    def test_single_side_change_dedup_and_reordered_rows(self):
        zh = "| 第七条 | 可以申请 | `request` |\n| 第七条 | 不得披露 | `secret` |"
        en = "| Art. 7 | May disclose | `secret` |\n| Art. 7 | May apply | `request` |"
        report = self.scan(zh, en, [EN])
        self.assertEqual(report, self.scan(zh, en, [ZH, EN, ZH]))
        self.assertEqual(report["name"], "mapping_semantics")
        self.assertEqual(report["status"], "WARN")
        self.assertEqual(len(report["items"]), 1)
        self.assertIn(f"{ZH}:4 / {EN}:3 [secret]", report["items"][0])

    def test_clause_only_and_colon_proof(self):
        report = self.scan("| 第十条第二款 | 可以申报 | |\n| | | `other`：应当申报 |",
                           "| Article 10(2) | Must declare | |\n| | | `other`: May declare |")
        self.assertEqual(report["status"], "WARN")
        self.assertIn("[Art.10(2)]", report["items"][0])
        self.assertIn("[other]", report["items"][1])

    def test_ambiguous_or_conflicting_proofs_do_not_fall_back_to_row_order(self):
        for en in [
            "| Article 7 | Must apply | `one` |\n| Article 7 | Must apply | `one` |",
            "| Article 8 | Must apply | `one` |",
            "| Article 7 | Must apply | `other` |",
            "| | Must apply | `one` |\n| Article 7 | Must apply | |",
        ]:
            with self.subTest(en=en):
                report = self.scan("| 第七条 | 可以申请 | `one` |", en)
                self.assertEqual(report["status"], "SKIP")
                self.assertIn("without a unique match", report["items"][0])

    def test_independent_fine_column_preserves_prose(self):
        def scan(zh, en, value="1–3"):
            self.write(ZH, "| 条款 | 规则 | 个人罚款(元) |\n|---|---|---|\n"
                       f"| 第七条 | {zh} | 1–3 |")
            self.write(EN, "| Article | Rule | Individual fine (CNY) |\n|---|---|---|\n"
                       f"| Art. 7 | {en} | {value} |")
            return scan_mapping_semantics(self.root, [ZH])

        for zh, en, key in (
            ("结果待核", "Result is negated.", "outcome"),
            ("本条不适用", "This article applies.", "applicability"),
            ("须同时满足两条件", "Either condition suffices", "conditions"),
            ("押金为100元。", "Deposit CNY 200.", "deposit"),
            ("机构罚款为1万元至五万元。", "Institutions fined CNY 10,000–60,000.",
             "fine/organization/band/ceiling"),
        ):
            with self.subTest(key=key):
                for value in ("1–3", "2–3", "unknown", "2"):
                    report = scan(zh, en, value)
                    self.assertEqual(report["status"], "WARN", report)
                    self.assertIn(key, str(report["items"]))
                    if value == "2–3":
                        self.assertIn("fine/individual/floor", str(report["items"]))
                    if value in ("unknown", "2"):
                        self.assertIn("incomplete-series", str(report["items"]))
        for zh, en in (("结果待核。", "Result is undetermined."),
                       ("机构罚款为1万元至五万元。", "Institutions fined CNY 10,000–50,000.")):
            report = scan(zh, en)
            self.assertEqual(report["status"], "PASS", report)
            self.assertEqual(report["items"], [])

    def test_series_preserves_independent_amounts_in_both_orders(self):
        zh_list = "个人罚款为普通档 2元至4元,加重档 5元至9元。"
        zh = "机构罚款为1万元至五万元。"
        for subject, owner in (("Institutions", "organization"), ("Individuals", "individual")):
            plain = zh if owner == "organization" else zh.replace("机构", "个人")
            for high in (50, 60):
                for low in (2, 3):
                    for major in (9, 10):
                        en = f"{subject} fined CNY 10,000–{high},000. "
                        bands = f"Individual fine: aggravated CNY 5–{major}, ordinary CNY {low}–4. "
                        for english in (en + bands, bands + en):
                            with self.subTest(subject=subject, english=english):
                                report = self.pair(plain + zh_list, english)
                                expected = {key for key, changed in (
                                    (f"fine/{owner}/band/ceiling", high != 50),
                                    ("fine/individual/general/floor", low != 2),
                                    ("fine/individual/aggravated/ceiling", major != 9),
                                ) if changed}
                                self.assertEqual(len(report["items"]), len(expected), report)
                                for key in expected:
                                    self.assertIn(key, str(report["items"]))
                                self.assertEqual(report["status"], "WARN" if expected else "PASS")

    def test_disjoint_series_by_subject_and_basis(self):
        zh = ("个人罚款为普通档 2元至4元,加重档 5元至9元。"
              "机构罚款为普通档 30元至41元,加重档 56元至99元。")
        en = ("Institution fine: ordinary CNY 30–42, aggravated CNY 56–99. "
              "Individual fine: ordinary CNY 2–4, aggravated CNY 5–10.")
        report = self.pair(zh, en)
        self.assertEqual(len(report["items"]), 2, report)
        self.assertIn("fine/organization/general/ceiling", str(report["items"]))
        self.assertIn("fine/individual/aggravated/ceiling", str(report["items"]))

        zh = "个人罚款为15%。机构首次、再次分别罚款营业额的 7%、13%。"
        en = ("For entities, repeat and first violations incur a fine of 13% and 8% of turnover respectively. "
              "Individuals fined 20%.")
        report = self.pair(zh, en)
        self.assertEqual(len(report["items"]), 2, report)
        self.assertIn("fine/individual", str(report["items"]))
        self.assertIn("fine/organization/turnover/first", str(report["items"]))

    def test_unresolved_series_retains_independent_prose_and_names_gap(self):
        zh = "机构罚款为1万元至五万元。个人罚款为普通档 2元至4元,加重档 5元至9元。"
        for rest in ("", "Individual fine: ordinary CNY 2–4, ordinary CNY 5–7.",
                     "Individual fine: ordinary CNY 2–4, aggravated USD 5–7."):
            with self.subTest(rest=rest):
                report = self.pair(zh, "Institutions fined CNY 10,000–60,000. " + rest)
                self.assertIn("fine/organization/band/ceiling", str(report["items"]))
                self.assertIn("incomplete-series/fine/individual", str(report["items"]))
                self.assertEqual(sum("review amount" in i for i in report["items"]), 1)

    def test_rate_series_coexists_with_outcome(self):
        report = self.pair("结果待核。首次、再次分别罚款营业额的 7%、13%",
                           "Result is negated. For repeat and first violations the fine is "
                           "13% and 8% of turnover respectively")
        self.assertIn("outcome", str(report["items"]))
        self.assertIn("fine/turnover/first", str(report["items"]))

    def test_coincident_labels_keep_each_forced_interval(self):
        for reverse in (False, True):
            for low in (1, 2):
                zh = ["普通档应当处1–3", "普通档5–7"]
                en = [f"ordinary {low}–3", "ordinary optional 5–7"]
                if reverse:
                    zh.reverse()
                    en.reverse()
                self.write(ZH, "| 条款 | 个人罚款(元) |\n|---|---|\n| 第七条 | " + "、".join(zh) + " |")
                self.write(EN, "| Article | Individual fine (CNY) |\n|---|---|\n| Art. 7 | "
                           + "; ".join(en) + " |")
                report = scan_mapping_semantics(self.root, [ZH])
                self.assertEqual(report["status"], "PASS" if low == 1 else "WARN", report)
                if low == 2:
                    self.assertIn("ZH 1, EN 2", str(report["items"]))

    def test_unrelated_missing_or_non_table_shards(self):
        self.assertEqual(scan_mapping_semantics(self.root, ["docs/topics/demo.md", "docs/mapping/README.md",
                                                            "docs/mapping/../demo.md"])["items"], [])
        self.write(ZH, "可以申请")
        report = scan_mapping_semantics(self.root, [ZH])
        self.assertEqual(report["status"], "SKIP")
        self.assertIn("cannot read pair", report["items"][0])
        self.write(EN, "```\n| Article | Rule |\n|---|---|\n| Art. 2 | Must apply |\n```")
        report = scan_mapping_semantics(self.root, [EN])
        self.assertEqual(report["status"], "SKIP")
        self.assertIn("no readable mapping table", report["items"][0])


if __name__ == "__main__":
    unittest.main()
