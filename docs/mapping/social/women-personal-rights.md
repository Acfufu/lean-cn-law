## 妇女人身与人格侵害及投诉处理

模块 `CnLaw.Semantics.Social.WomenPersonalRights.InjuryAndComplaints`，命名空间 `CnLaw.Semantics.Social.WomenPersonalRights.InjuryAndComplaints`。

[《中华人民共和国妇女权益保障法》](https://wb.flk.npc.gov.cn/flfg/PDF/7beea84685184f02979044b09caf7844.pdf)（`cn_06_007`）于 2022-10-30 修订公布，2023-01-01 施行。[现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23)列明本版。2026-12-19 检索未见 2026-08-28 后通过的新修订或修改决定。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。所引公报文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/妇女权益保障法` 一致。

| 条（款） | 适用条件与核验边界 | 定理 |
| --- | --- | --- |
| 17(1) | 对涉及侵害妇女权益的申诉、控告或检举，有关部门须查清事实并负责处理，无须先正式受理。查清后未处理仍有缺项。即使部门履责，组织或个人压制或打击报复仍触犯禁令。 | `petition_filing_trigger`, `petition_response_components` |
| 19(1) | 非法拘禁独立触发禁令。其他非法手段造成自由受限即可，无须完全剥夺。另查是否搜身及搜身是否非法，不能从自由受限推定非法搜身。 | `liberty_interference_conditions`, `liberty_search_independent` |
| 20(1) | 侮辱、诽谤是例示。即使两者都排除，损害妇女人格尊严已确定时，仍要看该行为是否属于其他涵盖方式。方式成立而损害待核，结论待核。 | `dignity_injury_conditions`, `dignity_other_means` |
| 22(1) | 被拐卖或被绑架任一情形即可，分别检查收买和阻碍解救。妇女被绑架，行为人未收买但阻碍解救，只有后一禁令命中。 | `trafficking_rescue_branches`, `rescue_obstruction_without_purchase` |
| 23(2) | 有关单位或国家机关接到性骚扰投诉即须及时处理并书面告知处理结果。即使尚未查实性骚扰，也要处理。及时处理后只作口头告知，仍缺书面告知。 | `harassment_receipt_trigger`, `harassment_receipt_duties`, `harassment_inconsistent_receipt`, `harassment_written_result` |
| 28(3) | 逐一核对九种明列形式及其他适用形式。使用妇女肖像、未经本人同意且无法律例外才命中该句禁令。网络使用未经同意，例外待核时结论待核。 | `portrait_use_conditions`, `portrait_exception_pending` |

每次核同一事项。各事实分成立、否定、未决，证据冲突记入相应事实的未决状态。已足以决定结果的事实不受无关未知项影响。第17条部门身份不符或未核，部门义务与履行缺项均未决，仍单查干预。第23条接收方身份不符或未核，三项均未决。另按主体和收件事实单查义务。若否认收件却确认就这次投诉及时处理或书面告知，综合核验三项均未决。履行缺项在可评价时核定，不能仅凭暂未取得材料就认定未履行。

第17条不处理批评建议，第22条限收买与阻碍解救，第23条只核接诉义务，第28条只核肖像使用。非法性、损害因果、其他方式的涵盖范围、及时性及例外适用由外部核定。未命中某项禁令不表示行为合法。模型不裁断处罚或赔偿，未据此认定立法缺陷。
