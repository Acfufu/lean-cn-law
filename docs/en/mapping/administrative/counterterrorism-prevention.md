## Prevention duties, intelligence notices and incident response

[Counterterrorism Law of the PRC](https://www.miit.gov.cn/jgsj/zfs/fl/art/2022/art_2c79fa5f17834377afffd4cc359392bf.html) (`cn_04_060`). Module `CnLaw.Semantics.Administrative.Counterterrorism.Prevention`, namespace `CnLaw.Semantics.Counterterrorism.Prevention`.

The law took effect on 2016-01-01. The [amendment](https://renda.bjtzh.gov.cn/renda/zlk/flfg/2026052215393447568/index.shtml) took effect on 2018-04-27. The quoted passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/反恐怖主义法`. The [2026-11-06 decision](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) did not amend this law.

| Provision | Conditions and effects | Proofs |
| --- | --- | --- |
| 18 | Telecom operators and internet service providers must assist public or state security organs lawfully preventing or investigating terrorist activity. | `assistance_iff` |
| 19(1) | On discovering terrorist or extremist content, these providers must immediately stop transmission, preserve records, delete the information and report to public security or a relevant department. | `response_iff` |
| 20(1) | Logistics operators need an inspection system, customer identity checks and a prescribed security check or open-package inspection. A prohibited item, major safety hazard or customer refusal independently bars carriage or delivery. | `inspection_iff`, `embargo_iff` |
| 20(2) | Registration must cover both customer identity and item information. Successful inspection cannot make up for missing item registration. | `registration_iff`, `inspection_without_registration` |
| 32(1) | Managers of key targets need plans, measures, training, drills, dedicated funding, equipment, staffing, risk management and periodic reporting. Designating a body or assigning staff still requires defined duties. Reports go to both public security and relevant departments. | `safeguards_iff` |
| 32(3) | Check monitoring shifts, data storage and use, maintenance procedures and normal operation separately. The 90-day minimum excludes 89 days and includes 90 and 91. Unknown duration stays unresolved. | `video_iff`, `retention_iff`, `retention_limits`, `retention_short` |
| 33 | Once the management role is established, key post status alone determines the background check duty, regardless of suitability, reassignment or notification. Confirmed unsuitability requires reassignment and notification to public security. | `counterterrorism_review_status`, `personnel_iff`, `review_before_finding` |
| 47 | For a confirmed assessing authority, danger and the need for measures must both be established to trigger timely notice to relevant departments and units. Either negative finding rules out the duty. Otherwise incomplete evidence leaves it unresolved. Circumstances affect only the discretionary warning. | `counterterrorism_notice_status`, `warning_iff`, `notice_independent` |
| 57(1) | After an incident the local counterterrorism leading body must immediately activate the plan and designate a commander. | `activation_iff` |
| 58(1) | Even a suspected incident requires immediate police action and a report to the leading body. If occurrence is unresolved, compliance under Article 57 remains unresolved. | `police_iff`, `suspicion_only` |
| 58(3) | Once designated, the commander must receive requests for instructions and reports from the field officer. Activation alone leaves Article 57 incomplete and the post-designation check pending. | `reporting_iff`, `before_appointment` |

Determine the actor’s status, prescribed inspection method, urgency, frequency and warning circumstances from external evidence. Record conflicting evidence on a fact as unresolved. An out-of-scope or unverified actor yields no finding of compliance or exemption. A failed check addresses only the stated requirement. The model does not assess penalties.

[Existing work on passenger services and response powers](counterterrorism-measures.md) covers long-distance passenger services under Article 21. The text also names telecom, internet, finance, accommodation and motor vehicle rental. Unclear identity and refusal each bar service. Missing evidence alone proves neither. Under [Article 31](counterterrorism.md), public security and relevant departments identify key targets together and file with the leading body at the same level. Management status is an input here.

Article 61 assigns decisions on measures to the responsible leading body. Appointment alone confers no such personal power under that provision. Its time and geographic scope and publication requirements supply no fixed duration. The release rule in Article 54 concerns investigation measures. None of these provisions is registered again here.
