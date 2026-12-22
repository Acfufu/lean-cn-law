## 交通执法中的罚款收据、扣车保管与责任

模块 `CnLaw.Semantics.Administrative.TrafficEnforcement.OfficerLiability`，命名空间 `CnLaw.Semantics.TrafficEnforcement.OfficerLiability`。

[《中华人民共和国道路交通安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html)（`cn_04_044`）。[第三次修正决定](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html)于 2021-04-29 公布并施行。2026-12-19 核对的引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/道路交通安全法` 一致。

| 条款项 | 条件与边界 | 证明 |
| --- | --- | --- |
| 108.3 | 向当事人收缴罚款时，未出具财政部门统一制发的罚款收据，才有本句拒缴理由。出具情况不清则待核。 | `traffic_receipt_refusal_cases` |
| 112.2 | 交管部门对被扣车辆的保管不善与违规使用分别判断。即使妥善保管，使用仍违反禁令。保管场景未确认时两项均待核。 | `traffic_custody_independent`、`traffic_custody_outside` |
| 115.1.8 | 交警本人使用且车辆系依法扣留，才成立这项处分事由。即使部门和本人使用均已确认，扣留合法性待核时，本项仍待核。 | `traffic_lawful_hold_ground`、`traffic_use_without_proven_lawfulness` |
| 115.1.9 | 交警当场收款，未开收据或未如实填额，任一即足。若统一收据已出具但金额失实，第108条未出具这一理由不成立，本项仍成立。 | `traffic_spot_receipt_alternatives`、`traffic_false_amount_with_receipt` |
| 116.1 | 须另核交警是否处于依第115条给予处分的程序中。决定作出前可以停止执行职务，作出后本句窗口关闭。 | `traffic_predecision_stop` |
| 117.1 | 只核交警滥用职权。该行为还须构成犯罪，犯罪认定待核时不能仅凭已查明的滥用职权追究本分支刑责。 | `traffic_abuse_crime_required` |
| 118.1 | 沿第115条第1款第8项核验。处分事由成立后，赔偿仍取决于该次使用是否给当事人造成损失。否认使用却又确认使用致损时，赔偿待核。 | `traffic_vehicle_loss_required`、`traffic_ground_before_loss_review`、`traffic_conflicting_use_evidence` |

每次只核同一主体的一件事。主体不符或身份未核时，结果待核。否定只排除所查事由。填额真实性指开具时所填金额是否属实，未开具时即使金额情况未知也足以成立该项事由。

仅核表列分支，不从行为直接推定已进入处分程序，不判断禁闭、刑罚或赔偿分担。致损事实须指向该次使用，赔偿判断不以已有处分决定为前提。
