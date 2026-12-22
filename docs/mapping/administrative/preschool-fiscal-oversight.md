## 学前教育财政投入与监督公开

模块 `CnLaw.Semantics.Administrative.Preschool.FiscalOversight`，命名空间 `CnLaw.Semantics.Administrative.Preschool.FiscalOversight`。[源码](../../../CnLaw/Semantics/Administrative/Preschool/FiscalOversight.lean)

[《中华人民共和国学前教育法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html)（`cn_04_080`）于 2024-11-08 通过并公布，自 2025-06-01 起施行。下列引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/学前教育法` 一致。2026-12-19 核对市场监管总局全文和[截至 2026-08-28 的现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)，另检索后续修改决定，未查到新版或废止决定。

预算列入齐备，能否据此认定投入比例合理？督导报告已经公开，能否据此认定财政投入信息已经更新？这两组问题都要分别查证。每行只判断所列要求是否共同满足，不能据此推断整条履行或追究责任。

| 条款 | 核验对象与边界 | 证明 |
| --- | --- | --- |
| 60(2) | 各级人民政府优化投入支出结构、加大投入、保持同级合理占比。即使增投，占比明确不合理仍不满足。 | `preschool_effort_test`、`preschool_raise_alone` |
| 61(1) | 补助经费按事权和支出责任划分，分别列入中央和地方各级预算。核整体安排，不要求同一笔重复列支。三项齐备时第60条占比仍可待核。 | `preschool_budget_test`、`preschool_budget_without_ratio` |
| 71(1) | 县级以上人民政府及其有关部门须建立健全预算管理和审计监督制度。仅具备前者不够。 | `preschool_controls_test` |
| 72(1) | 只查县级人民政府教育行政部门定期向社会公布并更新政府学前教育财政投入信息。互联网是可用方式之一。 | `preschool_notice_test` |
| 73(1) | 对县级以上人民政府教育督导机构的督导报告，分别核向社会公开及定期要求，不指定实际发布者。 | `preschool_report_test` |
| 74(1) | 只查省级人民政府教育行政部门将各类园纳入评估及向社会公布结果。未移用第73条的定期要求。 | `preschool_assessment_test` |
| 71–73 | 县级以上包含县级。第72条只写县级，高于县级时该项履行评价未定。低于县级或层级不明时，三项均未定。 | `preschool_county_routes`, `preschool_level_missing` |
| 72–74 | 督导报告定期公开、投入信息漏更新、评估结果公布情况不明可以并存。 | `preschool_disclosures_distinct` |

核对同一期间和事项。主体身份不符或未核实时，相应履行评价未定。单项缺证或证据冲突记未定。适用范围内，任一必要条件明确不满足即判组合不满足，全部确认才判满足，其余未定。合理占比和定期标准从外部核定，不设统一百分比或天数。未核转移支付、分担机制、其他信息类别及评估标准制定等事项。
