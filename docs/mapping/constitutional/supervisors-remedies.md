## 监察官不服处分，何时应当纠正和赔偿？

模块 `CnLaw.Semantics.Constitutional.Supervisors.Remedies`，命名空间 `CnLaw.Semantics.Supervisors.Remedies`。

[《中华人民共和国监察官法》第63至65条、第68条](https://jjw.bjmtg.gov.cn/jjw/c101692/202603/496ccfc1032c40b58db32f2b5e358717.shtml)（`cn_02_049`）于2021年8月20日通过，2022年1月1日起施行。[截至2026年8月28日的现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为2021年通过。2026年12月26日核对固定语料与官方全文，未见本组条文后续修废。

一名监察官没有对本人的人事处理提出异议，后来查明处理错误。第65条仍要求及时纠正。如果该处理同时造成名誉损害和经济损失，即使已经赔礼道歉，仍须恢复名誉、消除影响并赔偿。把错误改成未核，两类损害即使都已发生，也不能单凭损害认定应当赔偿。

第64、65条都排除已确认不在三类范围内或不涉及本人的处理。仅分类待核不足以排除。第39条的年度考核结果异议不能直接认定为第64条的人事处理。第65条首句按两类损害均承接同一错误处理理解。对照抽取时，单独的赔礼道歉能辨认但不齐全，截断在“消除影响”的语句则保留待核。

| 条款 | 本次核对 | 定理 |
| --- | --- | --- |
| 第63条第1款 | 被控者为国家机关或其工作人员，并侵犯监察官权利。控告权不取决于是否已受理。 | `complaint_iff` |
| 第63条第2款 | 已受理即核依法调查处理和及时将结果告知本人。即使侵权待核，已受理机关仍须履行两项。缺项不直接推定逾期。 | `handling_gap_iff`、`notice_decides`、`complaint_exclusions` |
| 第64条 | 政务处分、处分、人事处理任一涉及本人且本人不服，再分别核申请复审、复核或提出申诉的规定程序。不指定先后或保证受理。 | `route_iff`、`objection_vs_error`、`unclassified`、`decision_exclusions` |
| 第65条第1款首句 | 及时纠正以处理错误为条件。两种损害分别核发生和同一处理的因果关系，可并存。名誉救济须三项齐备。 | `correction_iff`、`redress_gap_iff`、`apology_pending`、`compensation_iff`、`cumulative_remedies`、`damage_exclusions` |
| 第65条第1款末句 | 打击报复成立且负直接责任，依法被追责。独立于首句。 | `liability_iff`、`uncertain_attribution`、`liability_excluded` |

仅对适用本法的监察官逐人逐笔核实。处理分类、侵权、错误、因果、程序、及时性、打击报复及责任归属均由外部核定。未核分类用 `none`，已确认范围外另记。缺项模型判断截至核查时有无已确认的履行缺口。第65条抽取中的“有关机关”不指定管辖，末句人员栏指被追责者。抽取中的“对监察官进行打击报复”只核对该场景，不据此限缩原文。未计算期限、赔偿金额或责任种类。

复现时在仓库根目录执行 `lake env lean CnLaw/Semantics/Constitutional/Supervisors/Remedies.lean` 检查定理和示例。运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_049 --articles 63 64 65` 查看四款七条抽取记录。
