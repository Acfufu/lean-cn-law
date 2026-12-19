## Referrals in special work reports, enforcement inspections and filing review

Module `CnLaw.Semantics.Constitutional.StandingSupervision.Reports`, namespace `CnLaw.Semantics.StandingSupervision.Reports`.

[Law of the PRC on Oversight by the Standing Committees of People's Congresses at All Levels](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3737349.html) (`cn_02_039`), amended with effect from 2024-11-08 under [Presidential Order No. 39](https://www.12371.cn/2024/11/09/ARTI1731114953795757.shtml). The quoted text matches the pinned mirror `lexifina/china-law@8cfb75cf/法律/各级人民代表大会常务委员会监督法`.

| Article | Scope and boundary | Theorem |
| --- | --- | --- |
| 14 | Before deliberation the office compiles and forwards views. The reporting body must study and address them in the report. | `oversight_preparation_iff` |
| 15(1)–(2) | Allow at least 20 days for consultation, 10 for submission after revision and 7 for circulation to members. Subtract the action date from the meeting date. The boundary and 1 day earlier pass, 1 day later fails. Missing dates stay unknown. | `oversight_lead_times`, `oversight_missing_days`, `oversight_lead_edges` |
| 15(1)–(2) | The combined check requires evidence of order even on the same day. Leads of 20, 21 and 7 days pass separately but contradict an assertion of correct order, leaving the combined result open. | `oversight_meeting_sequence`, `oversight_reversed_dates` |
| 16(1) | Heads of governments, supervisory commissions, courts or procuratorates may report directly. Only governments have express authority here to delegate to the head of a relevant department. | `oversight_presenter_paths` |
| 17(1) | After referral and study of members’ comments, the office seeks views from the relevant special committee or standing committee working body before reporting in writing to the standing committee. | `oversight_special_reply` |
| 36(1) | Once inspection ends, the team reports promptly. The Council of Chairpersons at the appropriate level decides on referral for deliberation. | `oversight_inspection_referral` |
| 36(2)(1)–(2) | Check implementation assessment, enforcement problems, proposals to improve enforcement and proposals to amend laws or regulations separately. | `oversight_inspection_contents` |
| 37(1) | Compared with Article 17, referral also requires the inspection report. A later written reply cannot cure its omission. | `oversight_inspection_reply`, `oversight_missing_inspection` |
| 17(1), 37(1) | Separately check for a resolution and a report on its implementation within its own deadline. Absence of a resolution does not establish delay. A simultaneous claim of timely reporting leaves this result open. | `oversight_resolution_period` |
| 43 | Where reviewers find conflict and the issuing body refuses revision or repeal, unknown necessity yields a duty to propose under one reading and uncertainty under the other. Both agree if necessity is confirmed. Neither triggers without refusal. | `oversight_review_triggers`, `oversight_review_scope`, `oversight_no_refusal` |
| 43 | Check for a motion or recommendation for revocation, a request for revision or repeal, or legislative interpretation by the national standing committee, followed by a referral decision. | `oversight_review_referral` |
| 44 | After validation, the duty depends only on whether another body should handle the review request or suggestion. Non-transfer or delay leaves the duty intact. Fulfilment requires actual, timely transfer. If neither fact is negated but evidence is incomplete, fulfilment remains undetermined. Without validation both results remain undetermined. | `oversight_transfer_steps`, `oversight_transfer_duty_status`, `oversight_transfer_duty_iff`, `oversight_transfer_timely_iff`, `oversight_transfer_timely_negated_iff`, `oversight_transfer_pending` |
| 17, 37, 43, 44 | Failed validation of the responsible body or inconsistent records leaves the corresponding checks undetermined. | `oversight_invalid_record` |

Identity, level, object, record consistency and actual sequence require external verification. Leads are signed calendar-day differences with the meeting day at 0. No holiday adjustments are inferred. Articles 17 and 37 paragraph 1 give no uniform day count for the written response. Promptness and compliance with a resolution’s deadline are external findings.

**For legal review.** Article 43 concerns interpretations on specific applications of law by the Supreme People's Court or Supreme People's Procuratorate. The punctuation allows necessity of revision or repeal to qualify only the constitutionality or legality issue, or also the conflict branch. [Item 14 of the decision on improving filing review](https://www.12371.cn/2023/12/30/ARTI1703899568090547.shtml) addresses failure to act on written review opinions or a handling plan. It does not settle this question of scope. Neither reading decides revocation. No legislative defect is asserted.
