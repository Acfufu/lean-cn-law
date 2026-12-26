## 《职业病防治法》第 49 条：职业病诊断中劳动仲裁的期限对照与起诉窗口核验（`CnLaw/Semantics/Social/OccupationalDisease/ProcedurePeriods.lean`）

模块 `CnLaw.Semantics.Social.OccupationalDisease.ProcedurePeriods`，命名空间 `CnLaw.Semantics.OccupationalDiseaseProcedure`。

语料依据（`corpus/national/cn_06_015/articles/第049条.md` 与 `corpus/labor_arbitration_law.md`）：

- 《职业病防治法》（2018-12-29 修正，全国骨架 `cn_06_015`）第 49 条：
  职业病诊断、鉴定过程中，在确认劳动者职业史、职业病危害接触史时，当事人对劳动关系、工种、工作岗位或者在岗时间有争议的，可以申请劳动仲裁；
  仲裁委**应当受理并在三十日内作出裁决**（第 1 款，无延期条款）；劳动者不服裁决「依法」起诉（第 3 款）；
  用人单位不服裁决，**在职业病诊断、鉴定程序结束之日起十五日内**起诉（第 4 款）。
- 《劳动争议调解仲裁法》（2008-05-01 施行，全国骨架 `cn_09_007`）第 43 条第 1 款：
  仲裁庭自受理之日起**四十五日内**结束；案情复杂经主任批准可延期并书面通知当事人，**延长期限不得超过十五日**（即上限 `45 + k` 日，`k ≤ 15`，最大六十日）；
  **逾期未作出仲裁裁决的，当事人可以就该劳动争议事项向人民法院提起诉讼**。
- 同法第 50 条：对**第 47 条规定以外的非终局裁决**不服的，**自收到裁决书之日起十五日内**向人民法院起诉。

| 法定条款项 / 核验目的 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| 第 49 条第 1 款：三十日裁决上限，无延期 | `awardMaxOccupational`、`awardOccupationalModel` | — |
| 第 43 条第 1 款：四十五日普通上限及获准延期 k 日（k ≤ 15）后的 45 + k 上限（最大 60 日） | `awardMaxGeneralPlain`、`awardMaxGeneralExtended`、`awardMaxGeneralWithExtension`、`awardGeneralModel` | — |
| 共同可满足性：两处均为上限，凡 d ≤ 30 同时满足两法上限（含任意获准延期 k ≤ 15） | `awardMaxOccupational`、`awardMaxGeneralPlain`、`awardMaxGeneralWithExtension` | `both_caps_jointly_satisfiable`、`both_caps_jointly_satisfiable_with_extension` |
| 条件式差别区间：假定两法并具适用且同日起算，第 31–45 日（或获准延期 k 日时第 31–(45+k) 日）超出第 49 条上限但仍在第 43 条上限内 | `awardMaxOccupational`、`awardMaxGeneralPlain`、`awardMaxGeneralWithExtension` | `award_day_in_divergence_band`、`award_day_in_extended_divergence_band`、`award_cap_boundaries` |
| 逾期未裁决出口要件：须「尚未作出裁决」且超过上限；已裁决时不触发出口 | `outletAtGeneralLimit`、`outletAtOccupationalLimit`、`outletGeneralModel`、`outletOccupationalModel` | `outlet_requires_no_award` |
| 尚未裁决且无延期时，锚定 30 日与锚定 45 日在第 31–45 日判断相反、第 46 日起一致为真 | `outletAtGeneralLimit`、`outletAtOccupationalLimit` | `outlet_readings_disagree` |
| 用人单位窗口全称充要刻画：自程序结束日偏移 `[e, e + 15]`（覆盖区间内全部整数日及关闭边界） | `employerWindowOpen`、`employerWindowModel` | `employer_window_open_iff`、`employer_window_closed_iff` |
| 劳动者窗口全称充要刻画（非第 47 条终局裁决）：自收到裁决书日偏移 `[s, s + 15]`（覆盖含内部日如 `s + 7` 在内的全部整数日） | `workerWindowOpen`、`workerWindowModel` | `worker_window_open_iff`、`worker_window_closed_iff` |
| 条件式分离算术：若假定 `e + 15 < s`，则送达日 `s` 已落出用人单位窗口且两窗口无交集 | `workerWindowOpen`、`employerWindowOpen` | `employer_window_closed_at_service`、`windows_disjoint_at_service` |
| 整数赋值对照算例：`e = 0, s = 16` 两窗口端点与内部日分离；`e = 0, s = 15` 在第 15 日交叠 | `employerWindowOpen`、`workerWindowOpen` | `window_spacing_witness` |
| 起算日与拟起诉日同时后移 k 日，窗口状态不变 | `employerWindowOpen` | `employer_window_shifts` |

**第一处对照：裁决上限的共同可满足性与差别区间。** 假定两法并具适用且自同一受理日起算，第 49 条第 1 款的三十日与第 43 条第 1 款的四十五日（及获准延期 k 日时的 `45 + k` 日，`k ≤ 15`，最高六十日）均为**上限**而非下限。因此凡在第 30 日以内作出裁决，同时符合两项上限，不存在「两上限本身无法同时满足」或「必须修法改回四十五日」的逻辑推导；两法的差异体现在第 31–45 日（获准延期 k 日时为第 31 至 `45 + k` 日，例如延 5 日时第 51 日即已越界）这一差别区间内。逾期起诉出口以「尚未作出仲裁裁决」为法定前提，已作出裁决时不触发该出口；仅在尚未裁决且无延期时，以 30 日与以 45 日为基准的出口在第 31–45 日给出相反结论。

**第二处对照：双方起诉窗口的条件式比较。** 第 49 条第 4 款以「诊断、鉴定程序结束之日」起算用人单位的十五日窗口，第 49 条第 3 款转致第 50 条（限定于第 47 条终局裁决以外的案件）以「收到仲裁裁决书之日」起算劳动者的十五日窗口。本模型仅给出条件算术刻画：若假定程序结束日 `e` 早于送达日 `s` 超过十五日（`e + 15 < s`），两段闭区间不相交；若 `e = 0, s = 15`，则在第 15 日交叠。上述赋值均为条件式算术见证，**不主张**该时序在实务中必然发生或已被个案证实。

**建模边界与日期简化**：日数以起算事件当日为第 0 日的非负整数偏移表示（闭区间 `[a, a + 15]` 包含 16 个整数点，与法定期间长度十五日区分）；《民事诉讼法》第 85 条关于始日不计、法定休假日顺延及期间中止、中断等规则均明确排除在本算术模型之外。本模型不判断个案中程序何时结束、不判断特别法与普通法的适用顺位，也不评价条文差异是否属于立法有意设计；「依法」是否另指其他规定留待法学复核。两处结构均不登记为立法缺陷。

## 查重与覆盖说明

- `Procedural/LaborArbitration/Period.lean` 覆盖《劳动争议调解仲裁法》第 43 条本身的四十五日、可变延期（`k ≤ 15`）与中止重算，不涉及与《职业病防治法》第 49 条三十日上限的对照，也不涉及职业病诊断中的双方起算点比较。
- `Social/LaborDisputes/` 各模块处理劳动争议司法解释的当事人、管辖与支付令，不涉及本条。
- `Social/CareAndAccess/Work.lean` 及 `Social/OccupationalDisease/{Diagnosis,DiagnosisEvidence,PreventionDiagnosis}.lean` 分别覆盖该法第 5、6、17、26、33、35、37、43、44、46–48、52、55–56、58–61、74、77、80–81 条，此前未覆盖第 49 条；本专题新增第 49 条覆盖登记。
- **与仓内既往筛查记录对照**：`reports/national_300_semantic_audit/all_screened.jsonl` 记录 `e6d07e8f2754` 曾针对「第 49 条用人单位 15 日起诉期可在仲裁裁决作出前届满」作出误报否定判定（理由：裁决未作出前无起诉对象，诊断确认争议事实须结合仲裁结果）。本专题采纳该边界提示，不对 `e + 15 < s` 作现实可达性断言，仅保留严格条件化的区间算术核验。

## 复验

```sh
lake env lean CnLaw/Semantics/Social/OccupationalDisease/ProcedurePeriods.lean
python scripts/semantic_coverage.py --law-id cn_06_015
python scripts/verify_all.py --stage topic --base origin/main
python scripts/check_semantics_conformance.py --base origin/main
```
