## Fund meetings with incomplete evidence about voting rights

[Statutory text](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f70635e95c74402c878c9f9a0a362c16.html) (edition effective 2015-04-24, `cn_03_018`)

Module and namespace: `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence`.

The tests separate invalid share records from actual shortfalls and track which condition controls a second meeting. They also isolate the effect of an unknown resolution type.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 83](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L14) | An actual shortfall requires ten times the represented units to be below the total. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.below_tenth` |
| [Art. 83](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L19) | A shortfall at either stage, different business or an earlier call defeats the self-call route. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.self_call_excluded` |
| [Art. 84](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L24) | Late or incomplete notice fails separately from the ban on voting on an unannounced item. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.notice_failures` |
| [Art. 84](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L30) | A late notice does not settle whether the item was announced. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.late_pending` |
| [Art. 86](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L35) | Only ordered calendar endpoints can establish that a day is outside the permitted window. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.outside_window` |
| [Art. 86](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L47) | An established first quorum, failed window or different agenda suffices to defeat the second call. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.repeat_excluded` |
| [Art. 86](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L54) | The second meeting fails if the call fails or attendance is strictly below one third. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.second_excluded` |
| [Art. 86](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L62) | With the same agenda on the valid upper endpoint, invalid first attendance leaves the repeat call open even when new attendance is insufficient. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.invalid_first` |
| [Art. 85](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L71) | No represented votes or more ayes than represented rights leaves any threshold unresolved. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.invalid_votes` |
| [Art. 86](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L75) | Below half always fails on valid data. A special resolution also fails below two thirds. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.vote_excluded` |
| [Art. 86](../../../../CnLaw/Semantics/CivilCommercial/SecuritiesFunds/HolderMeetingEvidence.lean#L80) | At exactly half of a positive even count the result is the negation of the special-resolution status. | `CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence.at_half` |

Share counts are for a single public fund. Proxy authority, double counting, calendar arithmetic and treatment of the three-month date must be checked separately. No conclusion on validity of the resolution follows.
