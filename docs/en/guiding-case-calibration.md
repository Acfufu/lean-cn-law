# Calibrating Statutory Models Against Official SPC Guiding Cases

[Case-by-Case Report](../../reports/guiding_case_calibration.md) · [Machine Registry (JSON)](../../results/guiding_case_calibration/replays.json) · [Judicial Interpretation Links](judicial-links.md) · [中文](../guiding-case-calibration.md)

Formalizing statutory text in Lean 4 is only half the journey. Rules that look airtight on the page immediately face three real-world tests once they meet live disputes. First, feeding surface labels into a literal rule model can trigger false positives that real courts routinely reject. Second, statutes intentionally leave open-texture standards—such as whether a buyer truly "utilized" a broker's trading opportunity, whether two tech companies actually compete in the same market, or whether a patient poses continued danger to society—to judicial discretion, and an honest model must stop at that boundary rather than quietly pretending to replace the judge. Third, when two statutes intersect on the same timeline, real cases uncover accrual and ordering tensions that single-statute proofs never see.

To put our models through that stress test, this calibration suite replays **12 landmark public-domain Supreme People's Court (SPC) Guiding Cases** spanning Batch 1 (2011) through Batch 39 (2023)—with zero overlap against Guiding Cases #18 and #183 already replayed in [`guiding_cases_labor_and_time_effect.lean`](../../scripts/judgments/guiding_cases_labor_and_time_effect.lean). Across **Civil & Commercial** (contracts, company, security, bankruptcy/construction, intellectual property), **Labor & Social**, **Administrative & Legislation**, and **Criminal & Criminal Procedure**, anonymized core facts from each official *Key Point of Adjudication* (裁判要点) are fed directly into **15 real `CnLaw/Semantics/` modules**, proving **37 pure Lean 4.36.0 calibration theorems** with zero `sorry`, zero custom axioms, and strict adherence to Lean's standard axiom allowlist `{propext, Classical.choice, Quot.sound}`.

## Four Honest Calibration Outcomes

A calibration loop is valuable only when it tells the truth about what a model confirms, where its preconditions must be tightened, and where judicial judgment takes over. Every replayed case is classified into one of four outcomes:

1. **`model_confirmed` (5 cases — #5, #15, #40, #54, #219)**: Feeding the adjudicated facts into our active statutory model reproduces both the SPC's holding and its negative control boundary—often because later legislation or judicial interpretations directly codified the Guiding Case itself.
2. **`scope_refined` (3 cases — #6, #28, #179)**: Relying on a label alone can trigger the wrong branch. Each replay compares selected outputs before and after the input is corrected. Case #179 checks only the double-wage period. It cannot reconstruct the full judgment.
3. **`discretion_boundary_confirmed` (3 cases — #1, #63, #190)**: The model matches the judgment given the court's evaluative finding and proves via counterfactual theorems that flipping that single open-texture input reverses the legal outcome—confirming that the model keeps judicial discretion honestly external.
4. **`statutory_tension_evidenced` (1 case — #73)**: Composing two real statutory modules on the same case timeline exposes both a genuine cross-statute accrual conflict resolved by the SPC and a real interface edge where early bankruptcy claim filing precedes statutory deemed termination.

## Four Standout Calibration Findings

### 1. False-Positive Guard: Third-Party Wage Advancement Is Not Defendant Remediation (Guiding Case #28)

In *Hu Kejin* (Guiding Case #28), an unlicensed labor subcontractor collected over RMB 510,000 in project funds, withheld over RMB 120,000 in migrant workers' wages, and fled after labor authorities ordered payment. Four days before police opened a criminal investigation, the general contractor stepped in and paid the workers. If a caller treats the workers being paid before criminal filing as `.beforeCriminalFiling` inside `UnpaidWagesSentencing`, the model follows SPC Interpretation 〔2013〕 No. 3 Art. 6 and returns `some .mayTreatAsNotCrime`—a serious false positive.

Guiding Case #28 drew a bright substantive line: third-party advancement mitigates harm to workers but never absolves the absconding employer of criminal liability. Restricting `cureStage` strictly to the defendant's own remediation collapses the special leniency route to `some .unavailable`, while also verifying the pre-2013 temporal gate and non-surrender bars under Criminal Law Arts. 67 and 37.

### 2. False-Positive Guard: Substance Over Document Title in Written Employment Agreements (Guiding Case #179)

The [Supreme People's Court account of Guiding Case #179](https://www.court.gov.cn/fabu/xiangqing/364631.html) separates the agreement from its performance. On 8 April 2016, the parties agreed on a project manager role, management duties and a pay structure including base pay and performance pay. RMB 10,000 was the monthly base used in bank transfers. Attendance affected actual pay. The published contract terms give no such figure.

The court found an employment relationship from the terms and performance. It accepted the agreement as a written labor contract despite some missing terms. The appeal preserved the employment finding and set aside the RMB 103,144.90 double-wage differential. Holding all other inputs fixed, `FirstHireDoubleWage.assess` yields `.payable ⟨11, []⟩` for `signedOn = none` and `.noPeriod` for `some 736062`. The caller supplies the contract classification. This comparison checks the period only and cannot establish the award amount or the trial court’s reasoning.

### 3. Cross-Statute Tension: Bankruptcy Deemed Termination Meets Construction Priority Deadlines (Guiding Case #73)

Composing `BankruptcyContracts` (*Enterprise Bankruptcy Law* Art. 18) with `ConstructionPricePriority` (*Civil Code* Art. 807 & Construction Contract Interp. I Art. 41) on *Tongzhou Construction Group v. Anhui Tianyu Chemical* (Guiding Case #73) uncovered two distinct insights:

- **Accrual-clock conflict**: The plant's agreed completion date (`2007-03-01`) passed while work stood halted for non-payment; bankruptcy was accepted on `2011-08-26`, and the contractor declared priority on `2011-10-10` (day 45). Running the clock from the literal 2007 completion date yields `.deniedExpired` under both the historic 6-month (180-day) and current 18-month (540-day) ceilings, whereas anchoring the clock to bankruptcy-triggered termination yields `.supported` under both.
- **Pre-lapse filing edge**: Because the administrator's two-month silence matured on `2011-10-26` (day 61), the contractor actually filed its priority claim 16 days *before* formal statutory lapse. Plugging day 61 literally as `payableDay` triggers `ConstructionPricePriority`'s `exDay < payDay` guard (`.undeterminedMissingDates`), cleanly exposing a genuine sequencing nuance between bankruptcy claim windows and standard post-accrual construction priority rules.

### 4. Exact-to-the-Fen Alignment & Explicit Discretion Boundaries (Guiding Cases #219, #1, #63, #190)

- **Guiding Case #219** (*Guangzhou TianXX v. Anhui NiuXX*, 5× trade secret punitive damages): Feeding the ascertained RMB 6,000,000 profit base (after the court's 50% technical contribution ratio), maximum `5/1` multiplier, and RMB 400,000 enforcement expenses into `IpPunitiveDamages.computePunitiveAward` reproduces the SPC's final judgment of **RMB 30,000,000 damages + RMB 400,000 expenses = RMB 30,400,000** to the exact fen—while proving that the old "1+5 = 6×" reading caps back to 5× under Art. 12 and that erroneously folding expenses into the multiplier base inflates the award by RMB 1,600,000.
- **Guiding Cases #1, #63, and #190**: Each replay confirms that our formal models leave open-texture judicial evaluation where it belongs—whether a buyer actually relied on Broker A's listing when the home was publicly listed elsewhere (#1), whether a psychiatric respondent with unimproved symptoms poses continued social danger (#63, modeled explicitly via three-valued `FactStatus`), and whether a financial-data vendor and a video community truly compete beyond boilerplate business-license wording (#190).

## Summary of All 12 Replayed Official SPC Guiding Cases

| Case | Official Batch & Docket | Domain | Linked `CnLaw/Semantics/` Module(s) | Calibration Outcome | Theorems |
| --- | --- | --- | --- | --- | ---: |
| Guiding Case #1 | 2011 Batch 1 (#1) · `(2009)沪二中民二(民)终字第1508号` | Civil & Commercial · Contracts | `BrokerJumpClause` | `discretion_boundary_confirmed` | 3 |
| Guiding Case #15 | 2013 Batch 4 (#3) · `(2011)苏商终字第0107号` | Civil & Commercial · Company | `CompanyVeil` | `model_confirmed` | 4 |
| Guiding Case #54 | 2015 Batch 11 (#2) · `(2013)皖民二终字第00261号` | Civil & Commercial · Security | `SecurityDeposit` | `model_confirmed` | 3 |
| Guiding Case #73 | 2017 Batch 15 (#4) · `(2014)皖民一终字第00054号` | Civil & Commercial · Bankruptcy × Construction | `BankruptcyContracts`, `ConstructionPricePriority` | `statutory_tension_evidenced` | 4 |
| Guiding Case #219 | 2023 Batch 39 (#3) · `(2019)最高法知民终562号` | Civil & Commercial · IP | `IpPunitiveDamages` | `model_confirmed` | 4 |
| Guiding Case #40 | 2014 Batch 9 (#3) · `(2005)津高行终字第0034号` | Labor & Social · Work Injury | `WorkActivity` | `model_confirmed` | 3 |
| Guiding Case #179 | 2022 Batch 32 (#1) · `(2018)京01民终5911号` | Labor & Social · Labor Contract | `FirstHireDoubleWage` | `scope_refined` | 3 |
| Guiding Case #190 | 2022 Batch 34 (#2) · `(2021)沪01民终12282号` | Labor & Social · Non-Compete | `Noncompete`, `NoncompeteCompensation` | `discretion_boundary_confirmed` | 3 |
| Guiding Case #5 | 2012 Batch 2 (#1) · `(2009)金行初字第0027号` | Administrative · Legislation & Rules | `Legislation.Conflict`, `Legislation.Rules` | `model_confirmed` | 2 |
| Guiding Case #6 | 2012 Batch 2 (#2) · `(2006)成行终字第228号` | Administrative · Penalty Hearing | `PenaltyHearing` | `scope_refined` | 3 |
| Guiding Case #28 | 2014 Batch 7 (#2) · `(2011)双流刑初字第544号` | Criminal · Unpaid Wages | `UnpaidWagesSentencing` | `scope_refined` | 3 |
| Guiding Case #63 | 2016 Batch 13 (#3) · `(2013)武侯刑强初字第1号` | Criminal Procedure · Compulsory Medical | `CompulsoryMedical` | `discretion_boundary_confirmed` | 2 |

## Reproducing Locally

All three pure Lean 4.36.0 calibration modules live under `scripts/judgments/` and are automatically discovered and executed by `scripts/verify.py`. From the repository root, run:

```sh
lake env lean --run scripts/judgments/guiding_cases_civil_commercial_calibration.lean
lake env lean --run scripts/judgments/guiding_cases_labor_social_calibration.lean
lake env lean --run scripts/judgments/guiding_cases_admin_criminal_calibration.lean
python3 -m unittest discover -s scripts/tests -p test_guiding_case_calibration.py
```

For detailed case-by-case facts, statutory lineage, and theorem inventories, see the [Case-by-Case Calibration Report](../../reports/guiding_case_calibration.md) and machine-readable registry [`results/guiding_case_calibration/replays.json`](../../results/guiding_case_calibration/replays.json).
