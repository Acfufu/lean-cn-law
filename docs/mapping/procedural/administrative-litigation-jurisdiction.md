## 行政诉讼应向哪家法院起诉，受移送法院有异议怎么办？

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.Jurisdiction`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.Jurisdiction`。

[《中华人民共和国行政诉讼法》](https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf#page=3)（`cn_09_002`）第二次修正于 2017-06-27 [公布](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=3&secFutrsLawId=746126805381630242)，自 2017-07-01 施行。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列此版。至 2026-12-19 检索未见此后通过的新修正或修订。全国人大常委会公报第 538 页所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政诉讼法` 一致。

| 条款 | 同案中的事实和判断 | 定理 |
| --- | --- | --- |
| 18.1 | 原机关所在地独立成立。仅有复议机关所在地联系时，还须经过复议。 | `venue_review_basis` |
| 19 | 对限制人身自由的行政强制措施不服起诉，原告或被告所在地任一联系即可。仅一地已证实时，另一地待核不影响结果。 | `venue_liberty_alternatives` |
| 20 | 须因不动产起诉且该院在不动产所在地。即使原机关和复议机关均在该地，也不能替代不动产所在地要件。 | `venue_property_pair`, `venue_distinct_grounds` |
| 21 | 有权法院共 2 家、只向 1 家起诉时，原告有选择权。向至少 2 家有权法院起诉时，由最先立案者管辖。证明另核对了 3 家的情形。院数缺失时利用已知下界。 | `venue_two_counts`, `venue_partial_counts`, `venue_inconsistent_register`, `venue_one_two_three` |
| 22 | 受理后发现无权，首次应移送有权院。受移送院应受理，认为无权则须报上级指定且不得自行再移送。受移送身份未核时，已受理且认为无权仍不足以选择路径。 | `venue_initial_transfer`, `venue_recipient_duties`, `venue_no_second_transfer` |
| 23.1 | 有管辖权但因特殊原因不能行使，由上级指定，无须另有争议。 | `venue_special_inability` |
| 23.2 | 法院间有争议应先协商，协商不成才报共同上级指定。协商结果未核时，报请待核。 | `venue_common_superior`, `venue_consultation_before_referral` |
| 24.1 | 下级管辖的一审行政案件，上级有权审理。 | `venue_superior_power` |
| 24.2 | 同一案件中，下级认为需要上级审理或指定管辖即可报请决定。两种需要均否时，本款报请依据不成立，上级审理权仍在。 | `venue_lower_request`, `venue_independent_hearing` |

第 18 至 20 条逐院核对各项地域联系。级别、跨区安排（第 18 条第 2 款）、特别规则的适用和最终有权法院名单另核。同一法院有多项联系也只算 1 家。依[最高人民法院适用本法的解释](https://www.court.gov.cn/zixun/xiangqing/80342.html)（2018-02-08 施行）第 8、9 条，原告所在地可包括被限制人身自由地，因不动产起诉须核对行政行为导致的物权变动，已登记看登记簿，未登记看实际所在地。这些认定及同一事实下合并挑战多种措施的适用均由外部核实。

第 21 条两处“两个以上”均含 2。将有权法院分为已向其起诉和其余两组，分别计数。最先递状不保证最先立案，次序不清时暂不确定管辖法院。若已确认某院最先立案，即使第一组总数不详，也至少有 1 家，再有 1 家其余有权法院即足以确认选择权。

事实分成立、否定、待核。否定只针对该项依据。起诉所及有权法院数为 0 却确认其中一家最先立案，或否认法院间争议却确认该争议协商不成，相关一对输出均待核。这是证据处理约定。义务触发不证明已经履行，报请许可也不决定上级如何处理。
