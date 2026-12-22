## Refusal, disclosure and referrals in securities investigations

Module `CnLaw.Semantics.CivilCommercial.SecuritiesInvestigation.InspectionAndReferral`, namespace `CnLaw.Semantics.SecuritiesInvestigation.InspectionAndReferral`.

The [Securities Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The [securities regulator’s database](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?body=&navbarId=3&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335) lists it as in force. On 2026-12-19 the quoted passages matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`. The search found no amendment or repeal adopted after 2026-08-28.

The regulator is the securities regulatory authority under the State Council. Each assessment concerns one matter. For a wrong or unverified actor or inconsistent inputs, the caller marks scope as negative or unresolved. Either returns an unresolved case assessment. The procedural check runs separately. Missing evidence remains open unless another fact determines the outcome. A negative result excludes only the route tested.

| Article.paragraph | Conditions and consequences | Theorems |
| --- | --- | --- |
| 171.2 | Either a suspension or a termination decision triggers disclosure of the relevant information as prescribed. An application alone does not establish a decision. | `securities_decision_publicity` |
| 172.1 | Staffing fails at 0 or 1 and passes at 2 or 3. With headcount unknown, a known document deficiency still grounds refusal. Complete papers leave staffing unresolved. | `securities_formalities_status`, `securities_standalone_status`, `securities_staff_levels` |
| 172.1 | The inspected or investigated entity or individual may refuse on either staffing or presentation grounds. Both checks must pass to rule out this ground. | `securities_refusal_ground` |
| 173.1 | The bar on refusal requires both lawful performance in other respects and compliance with Article 172. With enough staff, another enforcement document and no credentials, changing the reading reverses both results. | `securities_no_refusal_status`, `securities_document_readings` |
| 174.2 | For an existing decision, this disclosure duty requires a penalty for a securities violation based on investigation findings. Findings alone do not suffice. | `securities_penalty_publicity` |
| 175.2 | During lawful performance, either ongoing inspection or investigation triggers assistance by the relevant department. Its role is assessed separately from that of the subject. | `securities_department_duty` |
| 177.2 | For overseas provision of securities business materials, absence of either the regulator’s or the competent State Council departments’ consent triggers the restriction. One consent with the other unknown leaves the result open. | `securities_overseas_consent`, `securities_overseas_pending` |
| 178.1 | In lawful performance, suspected criminality in a securities violation triggers judicial referral. Suspected duty-related misconduct or crime by a public official triggers supervisory referral. Both grounds can hold. Uncertain public status leaves the first test intact. | `securities_judicial_referral`, `securities_supervisory_referral`, `securities_concurrent_grounds` |

In Article 172, treating another enforcement document as a substitute for a notice of the same kind preserves the separate credentials requirement. Grouping credentials and notice together before the disjunction would allow another document alone to suffice. This second reading tests syntax only. [Article 55 of the Administrative Penalty Law](https://zjzd.stats.gov.cn/tjfz/flfg/art/2022/art_fa8953bdc2d74de883f0a19469ae592a.html) independently requires credentials within its scope, supporting the first reading. Other settings await legal review. No legislative defect is claimed.

Article 173 covers refusal here, leaving obstruction and concealment aside. Only the second sentence of Article 177 paragraph 2 is tested. Both consents do not establish full clearance for transfer. Article 178 leaves referral sequence, count and guilt undecided. No duty is presumed performed. Independent comparison of text and rules remains pending.
