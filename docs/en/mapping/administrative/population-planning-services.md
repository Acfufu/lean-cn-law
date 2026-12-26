## Birth permissions, family support and childcare

The [Population and Family Planning Law of the PRC](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202306/t20230625_3144425.html) was [amended with effect on 2021-08-20](https://wb.flk.npc.gov.cn/flfg/PDF/3c59272858dc41d89ebb8d641bea5e5a.pdf). The [list of laws in force on 2026-08-28](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) records the 2021 amendment as the latest. All 17 excerpts match the Beijing municipal government text and the pinned mirror.

Law `cn_04_039`. Module and namespace `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilySupport`. Unverified or conflicting evidence stays unresolved for the fact concerned. A negative result addresses only the specific condition tested.

| Provision | What changes the result | Proofs |
| --- | --- | --- |
| 18(1) | For a couple considering 1 more child, 2 existing children fall within the general permission, while 3 or 4 require a separate basis. An unknown count stays unresolved. | `count_boundary`, `count_unknown` |
| 18(2–3) | Both sets of measures, for further births and for ethnic minorities, name the congress or standing committee of a province, autonomous region or municipality. Neither names a provincial government or grants an extra child based on one spouse’s ethnicity. | `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilySupport.maker_limits` |
| 18(2,4) | Where the spouses’ provincial household registration rules differ, eligibility under either suffices for the same request. Divergent outcomes without verified rule differences remain unresolved. With 3 children a request may still be possible. Approval is separate. | `favorable_iff`, `inconsistent_inputs`, `beyond_three` |
| 21(1) | Free technical services require a couple of reproductive age practising family planning and a nationally designated basic service. | `free_iff` |
| 28(3) | For a confirmed childcare institution, assess setup and service standards separately from filing with the county government’s health department. Filing cannot cure substandard service. | `nursery_compliance`, `filing_independent`, `nursery_status` |
| 31(1–4) | Voluntarily limiting births to one child for life during the relevant policy period concerns certificate issuance. Rewards depend on receipt and applicable rules. The employer must implement measures assigned to it by law, regulation or rule. Earlier entitlement governs continued support for older people. | `employer_iff`, `issue_not_receipt`, `continued_independent` |
| 32(1) | First sentence only. With the certificate and other requirements satisfied, accidental disability of the only child qualifies under both readings. See below for non-accidental death. | `death_difference`, `disability_suffices`, `aid_status` |
| 41(2) | If a childcare institution abuses infants or toddlers, directly responsible supervisors and other directly responsible persons face a lifetime ban on infant and toddler care. Unconfirmed institution status or conflicting role classifications remain unresolved. Compliance and filing do not settle personal responsibility. | `ban_iff`, `ban_pending`, `filing_no_immunity` |
| 46(1) | For citizens, legal persons and other organizations alleging infringement of their own rights by an administrative authority implementing family planning, check the common basis for reconsideration or litigation. Unknown standing stays unresolved. Admissibility, sequence and outcome are outside scope. | `remedy_iff`, `applicant_unknown` |

### Article 32 question for legal review

Suppose the only child died from a non-accidental cause, with no accidental disability. Given a certificate and all other requirements, assistance follows if “accidental” modifies disability alone. Extending it to death reverses the result. The [Lingbao special assistance guide](https://www.lingbao.gov.cn/16000/616608864/1340512.html) lists death without an accident requirement. This local example supports the first reading within that programme. The comparison does not establish a national conflict or a drafting defect.

Articles 25, 39 and 40 remain with the existing leave and sanctions models. Article 41 here covers only the occupational ban. No social maintenance fee or fine is assessed.

### Can a county government make implementing rules because it owes a family priority?

Module and namespace `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilyMeasures`.

A non-rural family in poverty that practises family planning applies to the county government for social relief. Article 33 names the beneficiaries again after the semicolon. The model checks only poverty and family planning for this family. Whether the rural restriction carries over still needs legal review. The same family falls outside the first clause for training to develop its economy. On this reading, the county government owes the priority duty but has no rulemaking power under Article 34. For the government of a city divided into districts, check that the measure concerns rewards or social security under Chapter IV, follows this Law and relevant laws and administrative regulations, and takes local conditions into account. See `county_support_without_rulemaking`.

The model uses the [second amendment effective 20 August 2021](https://wb.flk.npc.gov.cn/flfg/PDF/3c59272858dc41d89ebb8d641bea5e5a.pdf). Each paragraph matches the [Beijing government text](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202306/t20230625_3144425.html) and the pinned corpus.

| Provision | Boundary | Proofs |
| --- | --- | --- |
| 23(1) | A couple practising family planning still needs the conditions of the specific state reward checked. If the couple and family planning are confirmed but the specific conditions remain unknown, the result stays open. | `reward_status` |
| 33(1) | Both branches require family planning. Funding, technology and training concern rural economic development. Poverty relief loans, work relief, poverty relief projects and social relief concern priority for poor families. Both branches can apply. Each has its own open category. A disqualifying fact still rules out a duty when the agency is unknown. | `listed_support`, `residual_limits`, `actor_limits`, `relief_without_rural_status` |
| 34(1) | The people's congress, its standing committee or the government of a province, autonomous region, centrally administered municipality, city divided into districts or autonomous prefecture may make rules. Unverified district status leaves an otherwise eligible city pending. Its districts are outside the list. | `area_limits`, `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilyMeasures.maker_limits`, `authority_status`, `county_support_without_rulemaking` |

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_039 --articles 23 33 34` and `lake env lean CnLaw/Semantics/Administrative/PopulationPlanningServices/FamilyMeasures.lean`. Record i_63 omits the chapter restriction from its structured fields. The full quotation and `authority` retain it. Poverty, rural status and classification of unlisted projects need external evidence. The model leaves approval, amounts and instrument validity open. Check Article 46 above separately for remedies. A benefit assessment alone does not establish infringement.
