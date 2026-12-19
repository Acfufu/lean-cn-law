## 畜牧法 · 种畜禽进口、交易凭证与运输检查

模块 `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantine`，命名空间 `CnLaw.Semantics.AnimalHusbandry.TradeQuarantine`。

[《中华人民共和国畜牧法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_a0ccfd3dfa904c05833fbf9733c0f62d.html)（`cn_05_037`）于 2022-10-30 修订，2023-03-01 施行。所引片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/畜牧法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至 2026-08-28 收录该版。检索至 2026-12-18，未发现此后修改或废止该法的决定。

| 条款 | 改变结论的事实 | 定理 |
| --- | --- | --- |
| 32(1) | 申请进口种畜禽通常须持证。无证时须确因没有种畜禽而未获证，并提供省级农业农村主管部门的说明。持证与该无证原因同时成立时待核。 | `unlicensed_documents`, `licence_conflict` |
| 32(2) | 进口须符合技术要求。还未评估种用性能时，技术达标的首次进口仍缺一项，是否首次不明则待核。 | `import_checks_iff`, `missing_assessment` |
| 30(1) | 销售种畜禽须附种畜禽场合格证明和动物卫生监督机构检疫证明。两证齐全但无场方家畜系谱时，是否属于种畜决定结果。 | `breeding_papers_iff`, `pedigree_boundary` |
| 33(1) | 销售商品代仔畜、雏禽，除附检疫证明，还须向购买者提供主要生产性能指标、免疫情况、饲养技术要求和有关咨询服务。仅缺咨询也不齐备。 | `buyer_delivery_iff` |
| 63(1–2) | 质量安全与技术要求均满足，仍可能因应标未标而禁止销售、收购。无标识且是否应标不明时，禁令待核。 | `standards_and_ban`, `missing_mark` |
| 30(1)、63(2) | 同一笔活体种畜禽销售，即使两证和系谱齐全，应标未标仍禁售。已有标识却缺检疫证明，标识禁令不触发，销售文件仍不齐。第一列只核两证、种畜身份和系谱，第二列只核应否加标及实际有无标识。 | `sale_checks_papers`, `sale_checks_mark_ban`, `papers_with_ban`, `mark_cannot_replace_quarantine` |
| 64(1–2) | 畜禽运输须符合防疫条件并有安全措施、必要空间及饲喂、饮水条件。有关部门途中检查须有法律或行政法规依据，另行判断。 | `transport_iff`, `inspection_iff` |
| 51(2) | 养蜂生产者国内转地放蜂，分查是否凭规定格式的检疫证明运输蜂群、是否在该证有效期内禁止重复检疫。未凭该证或凭证事实不明，后一判断待核。确认凭该证运输后，第一列成立，第二列随有效期状态分别为成立、否定或待核。 | `bee_transit_with_certificate`, `repeat_ban_iff`, `uncertain_paper` |
| 33(1)、51(2)、64(2) | 对商品代销售、蜂群运输、途中检查分别核实适用范围。未确认属于相应场景，相关判断待核。 | `outside_scope` |

每次只核同批次、同一环节。单项证据冲突填未定。主体与对象归属、技术达标、证件有效期由外部核实。单项禁令未触发不能推出一般许可。本专题不计算处罚或进口批准文件有效期。

第32条第3款还指向第16、17、22条。[既有遗传资源专题](livestock-resources-and-farms.md)已处理引进审核、名录内资源的惠益分享和鉴定前限制。转基因品种另查。不能凭进口材料齐备推定已获批准。

依法应检而未检、检疫不合格、染疫或疑似染疫的经营运输限制及一般运输附证要求，另见[《中华人民共和国动物防疫法》](https://fgs.moa.gov.cn/flfg/202104/t20210425_6366545.htm)第29、51条，本专题不重建。[2026-11-06 修改决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)涉及该法第8条，与上述引条及《中华人民共和国畜牧法》无关。
