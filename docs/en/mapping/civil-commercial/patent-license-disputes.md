## Which notice starts the three-month period?

Module CnLaw.Semantics.CivilCommercial.IntellectualProperty.PatentLicenseDisputes, namespace CnLaw.Semantics.PatentLicenseDisputes

[Patent Law of the PRC, 2020 amendment](https://www.cnipa.gov.cn/art/2020/11/23/art_97_155167.html), Articles 52 and 60–63, [effective 1 June 2021](https://www.cnipa.gov.cn/art/2020/10/18/art_53_153525.html). Applicability is assumed. The authority below is the patent administration department under the State Council.

The owner receives notice of a compulsory licence decision on 31 January and of a royalty ruling on 15 March. On 6 May only the latter challenge remains timely if both end dates are workdays. The compulsory licensee can also challenge the ruling. It does not restart the period for the decision. See the synthetic 2024 calendar in `independent_notices`.

| Article | Boundary | Theorem |
| --- | --- | --- |
| 52 | Parties negotiate disputes over implementing an open licence. Unwillingness or failed talks allow either mediation by the authority or direct suit without prior mediation. | `directSuit_and_mediation` |
| 60(2) | Once the grounds have disappeared and will not recur, the authority must decide termination following the owner's request and review. Disappearance alone does not terminate the licence. | `terminationDue_iff` |
| 60(2), 61 | Within the scope and time set according to the grounds, an unterminated licence permits implementation but confers neither exclusivity nor power to authorize others. | `conferred_iff`, `limits` |
| 62 | For reasonable royalties payable by the licensee to the owner, inability to agree on the amount after negotiation leads to adjudication by the authority. Treatment under a relevant treaty to which China is party is a separate input. | `feeRoute_cases` |
| 63 | The owner may contest the licence decision. Both owner and compulsory licensee may contest the royalty ruling. Each has three months from personal receipt of the relevant notice. | `listed_iff`, `separate_receipts`, `challenge_iff` |

`challenge` assumes the contested act exists. Failed talks alone do not establish a ruling. Article 60(1) duties to notify, register and publish are outside scope. Publication cannot establish personal receipt here. An unlisted party or absence of dissatisfaction gives false. Otherwise missing receipt yields `none`. Invalid dates and unresolved calendars retain the reason for uncertainty. See `missing_notice_iff`, `challenge_negative_iff` and `challenge_unknown_iff`.

`window_iff` and `calendar_edges` use a day-level convention. Counting excludes the receipt day but filing after receipt that day is possible. Use the corresponding day three calendar months later or month end if absent. Include the final day and roll holidays forward per the supplied calendar. Receipt on 30 November 2023 gives 29 February 2024, or 1 March if the former is a holiday and the latter a workday. Test calendars are hypothetical. Verify service, transit, excluded periods, extensions, closing times, treaty applicability and other remedies separately.

With a known deadline and a valid filing date, `window_determined` gives true from receipt through the deadline and false on either side. In `same_month_deadline`, every day is a workday. The owner receives the decision notice on 15 January 2024. Filing after receipt that day or on 15 April is timely. Filing on 16 April is late.

Each rule function is bound to its provision by a model with the suffix `Model`. The binding `conferredModel` cites both Article 61 and Article 60(2). Requests for mediation and filing suit under Article 52 are actions. Powers, fee outcomes and challenged acts describe the content of rights, procedural states and objects of review. Ongoing or settled disputes, pending or agreed amounts and other parties serve as boundary cases. They add no statutory grounds or remedies.
