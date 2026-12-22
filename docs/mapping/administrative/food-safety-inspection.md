## 食品逐批检验与检验报告签章

模块 `CnLaw.Semantics.Administrative.FoodSafety.InspectionReports`，命名空间 `CnLaw.Semantics.FoodSafety.InspectionReports`。

[《中华人民共和国食品安全法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202603/t20260325_4565776.html)（`cn_04_052`）于2025-09-12第三次修正并公布，[自2025-12-01施行](https://www.cqrd.gov.cn/web/article/1418179770213404672/web/content_1418179770213404672.html)。2026-12-19核对，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/食品安全法` 一致。2026-08-28后检索到[市场监管总局对修订草案征求意见的反馈](https://www.samr.gov.cn/hd/zjdc/jgfk/art/2026/art_a2ebfc33cfb64200a0079de176c18e8b.html)，未检出已通过的新版本。

| 条款 | 适用条件与判断边界 | 定理 |
| --- | --- | --- |
| 81(1) | 婴幼儿配方食品生产企业的每一出厂批次都须受检。已检不消除要求，确认未检才认定漏检，受检情况不明则漏检待核。 | `formula_batch_omission` |
| 84(1) | 无特别规定时，食品检验机构须在开始检验前依法取得资质认定。另法适用或是否适用待查时，一般规则不给出准入结论。 | `food_recognition_timing` |
| 85(1) | 实施检验的人须经机构指定并独立进行检验。只要确认有一项欠缺，即使另一项待核也不满足本款。 | `food_inspector_independence` |
| 86(1) | 报告须有机构公章。检验人可签名、盖章或两者兼有，均不能替代公章。只核形式。 | `food_report_signatures` |
| 89(1) | 食品生产企业对自产食品可自检，也可委托符合本法规定的机构。拟受托机构不合规不影响自检途径。即使两种途径都可用，第81条所涉批次仍可能漏检。 | `food_producer_route_limits`、`formula_routes_without_testing` |
| 90(1) | 食品添加剂的机构检验分查实施方式和报告签章。检验人未独立实施时，即使报告形式齐备，实施方式仍不合要求。 | `additive_inspection_components`、`additive_form_without_independence` |
| 81、84–86、89、90 | 各项分别核定主体与事项。主体不符、范围未明或范围证据矛盾时，该项返回未决。 | `food_inspection_scope_pending` |

第89条所需的机构整体合规由外部核定，不能只凭第84条的事先认定推知。模型不判断报告效力、责任或另法内容。未知事实保留未决，其他事实已足以确定该项结果时除外。
