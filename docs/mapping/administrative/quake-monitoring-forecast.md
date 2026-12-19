## 从地震监测台网建设到震情会商

模块 `CnLaw.Semantics.Administrative.QuakeMonitoring.Forecast`，命名空间 `CnLaw.Semantics.QuakeMonitoring.Forecast`。

[《中华人民共和国防震减灾法》](https://www.fmx.gov.cn/content/2026/789409.html)（`cn_04_033`）于 2008-12-27 修订，2009-05-01 施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=91373)标为现行有效。所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/防震减灾法` 一致。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

| 条款 | 核验条件与结论 | 证明 |
| --- | --- | --- |
| 20 | 建设台网须遵守法律、法规和国家有关标准，还须保证建设质量。 | `quake_construction_iff` |
| 21(1) | 中止、终止分别核实。须是同一行为发生且属擅自，不能把一次中止的授权情况移给另一次终止。 | `quake_outage_iff` |
| 23(2) | 侵占、毁损或拆除地震监测设施各自触及禁令。只有移动时，结论取决于移动是否擅自，未查明则未定。 | `quake_facility_ban_iff`, `quake_move_only` |
| 23(3) | 危害地震观测环境可独立触及禁令，无须证明同时侵害设施。 | `quake_environment_independent` |
| 25(2) | 县级以上地方地震工作部门或机构须及时向上一级对应部门或机构报送监测信息。 | `quake_local_relay_iff` |
| 25(3) | 管理专用台网或强震动监测设施的单位须及时报送所在地省级地震工作部门或机构。 | `quake_operator_relay_iff` |
| 25(2)–(3) | 主体不符或不明，履行判断未定。若县的上一级是市，及时报市可满足县级机关的要求，管理单位仅报市则不满足报省要求。 | `quake_relay_unverified`, `quake_distinct_recipients` |
| 26(2) | 其他单位和个人通过研究提出预测意见，须书面报所在地或所预测地县级以上地方地震工作部门或机构，或直接书面报国务院地震工作主管部门。机关收到书面报告后，登记和出具接收凭证缺一即有遗漏。 | `quake_prediction_written_iff`, `quake_receipt_omission_iff` |
| 27(1) | 观测到可能与地震有关的异常现象，可以报所在地县级以上地方地震工作部门或机构，或直接报国务院地震工作主管部门。仅凭所预测地这一联系，只符合第26条的地域条件。 | `quake_anomaly_routes`, `quake_predicted_place_only` |
| 27(2) | 法定机关接报后须登记并及时组织调查核实。无需先证明报告为书面，组织调查也不等于已有结论。 | `quake_anomaly_response_iff` |
| 28 | 对已报本级政府的会商，报前义务是否触发只看预报意见是否形成。若确认未评审却已有结果，遗漏待核。其余情况下，确认未形成预报意见或报前评审、评审结果、对策建议三项齐备，才可排除遗漏。已形成且确认缺一项即有遗漏，其余待核。 | `quake_pre_submission_trigger`, `quake_pre_submission_omission_negated`, `quake_pre_submission_omission_undetermined`, `quake_pre_submission_omission`, `quake_review_conflict`, `quake_review_uncertain` |

每次核对同一事项，机关资格、地域、授权、危害和及时性由外部核实。缺证或证据相抵的事实记未定，独立成立的其他条件仍可决定结果。第26、27条分开核对报告去向与机关实际接收，未列为可选路径不等于禁止。第28条仅查国务院地震工作主管部门及省级地震工作部门或机构的报前程序，报后补作不算报前完成。若预报意见是否形成未明，即使已知报前评审未出结果，也不能断定遗漏。

第24条工程避害、第29条统一发布与散布限制、第35条抗震设防均不在本次证明范围。第29条全国发布条款限长期和中期，预测意见的研究成果发表及学术交流例外不能直接移用于预报意见及其评审结果。第35条学校、医院等场所的要求本次未核验。
