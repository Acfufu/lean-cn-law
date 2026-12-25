## 《行政处罚法》第 71 条：当场收缴罚款的交款起算点（`CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean`）

模块 `CnLaw.Semantics.Administrative.AdministrativePenalty.OnSiteCollection`，命名空间 `CnLaw.Semantics.AdministrativePenalty.OnSiteCollection`。

语料依据（`lexifina/china-law@8cfb75cf`，《行政处罚法》，全国骨架 `cn_04_026`，2021-07-15 施行）：

> 执法人员当场收缴的罚款，应当自收缴罚款之日起二日内，交至行政机关；在水上当场收缴的罚款，
> 应当自抵岸之日起二日内交至行政机关；行政机关应当在二日内将罚款缴付指定的银行。

第 51、53、67–70 条的当场处罚与当场收缴要件已由 `OnSiteFine.lean` 建模（金额以分计），
本专题不重复这些内容，只补它没有覆盖的交款环节。

| 法定条款项 / 核验目的 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| 执法人员交至行政机关：陆上自收缴日、水上自抵岸日起二日 | `officerRemitDeadline`、`officerRemitModel` | `officer_remit_land_eq`、`officer_remit_water_eq` |
| 行政机关缴付指定银行：二日长度确定，起算日条文未写明，由外部给定 | `agencyRemitDeadline`、`agencyRemitModel` | `agency_remit_eq` |
| 抵岸不早于收缴时，水上截止日不早于陆上截止日，水上分支只会推后 | `officerRemitDeadline` | `water_never_shortens` |
| 抵岸晚于收缴时，水上截止日严格晚于陆上截止日 | `officerRemitDeadline` | `water_strictly_later` |
| 抵岸日未定时截止日不能由收缴日推出：同一收缴日下存在相差任意远的两个截止日 | `officerRemitDeadline` | `water_deadline_not_determined_by_collection` |

**本条的起算结构**：陆上分支的截止日由收缴日唯一决定；水上分支另设「抵岸之日」为起算点，
抵岸日一旦确定，截止日随之确定，且只会比陆上口径更晚，不会更早。
因此「抵岸日未定则水上截止日未定」是起算点依赖外部事实的结果，不是期限长度上的算术缺口；
本专题只核对这一依赖关系，不把它定性为立法缺陷，也不推测抵岸日应如何认定。

**行政机关一侧**：第 71 条只说行政机关「应当在二日内」缴付银行，没有写明二日自何日起算。
本专题以外部给定的起算日表示，不把它推定为执法人员交款的次日。

**建模边界**：依《行政处罚法》第 85 条，本条的二日属于该条列举的「二日、三日、五日、七日」期间，按工作日计算、不含法定节假日（不同于第 67 条第 3 款十五日缴款期等未列入该列举的按日期间）；本模型日期按统一工作日序整数表示，不换算具体公历节假日；水上情形假定抵岸不早于收缴。

## 查重与覆盖说明

- `AdministrativePenalty/OnSiteFine.lean` 覆盖第 51、53、67–70 条的当场处罚与当场收缴要件（含一百元封顶、第 68 条第（二）项、第 69 条），本专题不重复这些内容。
- `AdministrativePenalty/LateSurcharge.lean` 覆盖第 72 条的加处罚款，与本条无重叠。
- 本专题覆盖分片 `data/semantic_coverage/onsite-fine-collection-caps.json` 仅新增《行政处罚法》（`cn_04_026`）第 71 条的语义登记，与既有模块无重叠。

## 复验

```sh
lake env lean CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean
python scripts/semantic_coverage.py --law-id cn_04_026
python scripts/verify_all.py --stage topic --base origin/main
python scripts/check_semantics_conformance.py --base origin/main
```
