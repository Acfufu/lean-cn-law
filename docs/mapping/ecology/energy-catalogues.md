## 公共机构用能与节能目录的不同作用

模块 `CnLaw.Semantics.Ecology.EnergyCatalogues.ProcurementAndSupport`，命名空间 `CnLaw.Semantics.Ecology.EnergyCatalogues.ProcurementAndSupport`。

[《中华人民共和国节约能源法》](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673623.shtml)（`cn_07_011`）按[第二次修正决定](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)自2018-10-26公布施行。[2026-08-28现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明该版。2026-12-19检索此后修改、废止决定，未发现新版通过或废止。所引条款逐款核对生态环境部网页，与固定镜像 `lexifina/china-law@8cfb75cf/法律/节约能源法` 一致。

| 条.款 | 条件与边界 | 证明 |
| --- | --- | --- |
| 50.1 | 公共机构加强管理与用能系统运行达标分别核实。只证实达标，管理情况未知，整体待核。 | `energy_system_duties` |
| 50.2 | 分别检查按规定审计和依结果采取能效措施。审计程序有瑕疵仍可能有结果。未确认结果时，措施一项待核，审计判断不变。 | `energy_audit_sequence`、`energy_audit_subject` |
| 51.1 | 公共机构拟采购用能产品或设备，分别查采购名录和国家明令淘汰。假设两项同时成立，保留优先依据和禁令，但不能落实优先。淘汰情况未知，已入录对象的优先顺位待核。 | `energy_purchase_scope`、`energy_listed_but_banned` |
| 51.2 | 省级计入，省级以下不满足层级要求。政府采购监督管理部门须会同同级有关部门制定并公布名录。仅制定未公布，机关组合可以符合，程序仍不齐。 | `energy_procurement_authority`、`energy_procurement_evidence`、`energy_procurement_levels` |
| 56 | 国务院管理节能工作的部门须会同国务院科技主管部门发布政策大纲。只确认牵头和发布，会同情况不明，程序待核。 | `energy_outline_team` |
| 58.1 | 同一牵头部门须会同国务院有关部门制定并公布节能技术、节能产品推广目录。大纲已发布不能补足目录未公布。 | `energy_promotion_procedure`、`energy_outline_vs_roll` |
| 61.1 | 生产或使用任一即可。节能技术或产品须列入第58条推广目录且需要支持。仅使用已入录产品，支持需要不明时待核，明确无需支持时不满足本款条件。 | `energy_support_routes`、`energy_support_exclusions`、`energy_cross_catalogue` |
| 64 | 在第51条第2款的编制主体组合下，获证产品或设备应优先列入。编制时不要求已公布。即使获证，实际入录未知时仍不能确认第51条的优先采购依据。 | `energy_inclusion_stage`、`energy_certificate_not_listing` |

各项均查同一对象、同一事项。单项缺证或证据冲突记未定。必要条件有一项明确为否就不满足，替代条件有一项成立即可。公共机构身份未确立时，第50条和第51条第1款不作个案判断。第51条第2款、第56条、第58条第1款只核程序要件，第64条编制主体组合未确立时，优先列入判断未定。未核审计期限、政策指导效果、项目组织、财政补贴或个案税额。

[财库〔2019〕9号第1、2、6点](https://www.mof.gov.cn/gkml/caizhengwengao/wg201901/2019wg03/201907/t20190709_3293044.htm)自2019-04-01执行，改用品目清单和认证证书区分优先采购与强制采购。模型由外部核定法定名录状态，不将品目或证书单独换算为入录，不据此签发采购许可。入录与淘汰并存仅为合成检验，未认定现实冲突。
