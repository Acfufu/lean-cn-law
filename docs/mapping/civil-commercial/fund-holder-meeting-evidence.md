## 基金持有人大会的无效分母、重召窗口与特别表决门槛

[《中华人民共和国证券投资基金法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f70635e95c74402c878c9f9a0a362c16.html)（2015-04-24 起施行的版本，`cn_03_018`）

模块与命名空间均为 `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence`。

首次会议的出席份额大于总份额，能否据此认定出席不足并重新召集？赞成票恰好占一半时，事项性质待核会怎样影响结果？

分开检验自行召集、公告、再次召集与投票。分母无效不能证明份额不足。首次出席情况待核时，重新召集的时间、议题和再次出席比例仍可各自排除一条路径。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第83条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L14) | 十分之一不足 | 只有代表份额的十倍仍小于总份额时才明确不足。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.below_tenth` |
| [第83条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L19) | 自行召集权 | 两处比例任一不足、非同一事项或已有人召集，均可排除这项权利。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.self_call_excluded` |
| [第84条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L24) | 公告与事项禁令 | 迟于法定提前期或内容不全排除合格公告。只有已公告该事项才排除未公告禁令。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.notice_failures` |
| [第84条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L30) | 迟延公告 | 不满三十天时，事项公告证据待核仍须单独保留。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.late_pending` |
| [第86条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L35) | 重新召集期间 | 三个月和六个月界点次序正确时，过早、过晚或下界当日被明确排除才可否定。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.outside_window` |
| [第86条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L47) | 排除重新召集 | 首次有效达标、窗口不符或事项不同各自足够。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.repeat_excluded` |
| [第86条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L54) | 再次出席不足 | 重召依据被排除或出席份额严格不足三分之一，才明确不能依此开会。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.second_excluded` |
| [第86条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L62) | 首次出席记录矛盾 | 出席数超过总数且重召上界当日议题相同，再次出席不足只排除第二项。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.invalid_first` |
| [第85条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L71) | 出席票数有效性 | 出席分母为零或赞成票超过出席表决权时，任一事项均待核。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.invalid_votes` |
| [第86条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L75) | 表决未达标 | 有效票数下，未到半数，或特别事项未到三分之二，才明确未通过。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.vote_excluded` |
| [第86条](../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L80) | 恰好半数 | 在正偶数份额下，恰好一半赞成时是否过关恰与特别事项状态相反。 | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.at_half` |

限同一公募基金和同一计量口径。代理权、份额去重、何时满三个月及边界当日能否计入另核。仅判断各项门槛，未推导决议效力。
