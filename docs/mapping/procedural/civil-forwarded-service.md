---

## 民事诉讼法第92–94条 · 代转机关收文后，哪一天是送达日期？

[《中华人民共和国民事诉讼法》全文](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)（`cn_09_003`）于 2023-09-01 第五次修正，[主席令第十一号](https://www.court.gov.cn/xinshidai/xiangqing/410562.html)公布的修改决定自 2024-01-01 施行。2026-12-26 核对，仅建模该版本。

监所第8日收文，受送达人第10日在送达回证上签收。核实系本人所在监所转交后，取第10日。即使有证据表明监所迟交，仍可提取该签收日期。是否立即交签须另查，不能从两日之差直接认定。

模块及命名空间为 `CnLaw.Semantics.Procedural.CivilProcedurePart1.ForwardedService`。

| 条款与投影 | 核对内容 | 定理 |
| --- | --- | --- |
| 92 第1款 `armyProjection` | 军人、本人所在部队、团以上单位（含团）、政治机关缺一不可。级别未明而其余已证时待核。 | `military_iff`、`regiment_boundary` |
| 93 第1款 `custodyProjection`、第2款 `educationProjection` | 被监禁对应本人所在监所，受强制性教育措施对应本人所在强制性教育机构。仅核对本次路径，身份并存时分别检查。 | `institutions_iff`、`facility_evidence` |
| 94 第1款 `handoverProjection` | 代转机关收文后必须立即交本人签收。`duty` 对未收文返回空值，对收文待查返回未定，已收文时核对实际交签行为。 | `duty_iff` |
| 94 同款 | `serviceDay` 仅在路径相符且收文已证时提取本人回证签收日。收文日缺失仍可取签收日。两日均知时允许同日，签收在先或已证未收却有签收则提示矛盾。 | `dated_iff`、`conflict_iff`、`later_signature` |
| 94 同款 | 先核路径，再核收文，再区分签收待查、明确未签、已签缺日。 | `evidence_gaps`、`receipt_controls` |
| 92–94 | 团级、高于团级、所在监所、所在强制性教育机构四个正例均可在收文日不详时提取回证签收日。示例以签收日为日序原点。 | `mapped_cases` |
| 94 同款 | 提取日期后，原模块 `PeriodsServiceAndMediation.art94Model` 的三项合取结果与立即交签的核验结果一致，包括待核。 | `dated_duty_agreement` |

日序用同一基点的自然数。路径不符只排除所报路径。日期冲突、暂缓取日均为证据处理，未裁断迟交、错转或证据瑕疵对效力的影响，也未推算救济期间。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_09_003 --articles 92-94` 对照四款，依赖就绪后用 `lake env lean CnLaw/Semantics/Procedural/CivilProcedurePart1/ForwardedService.lean` 复核定理。第8日与第10日的例子见 `facility_evidence`。
