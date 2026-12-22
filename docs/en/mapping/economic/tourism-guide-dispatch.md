## When must an agency arrange full-trip accompaniment, and what do guides and leaders need?

Module `CnLaw.Semantics.Economic.Tourism.GuideDispatch`, namespace `CnLaw.Semantics.Tourism.GuideDispatch`.

The [Tourism Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html) (cn_05_045) was amended for the second time and promulgated on 2018-10-26, [effective that day](https://www.xinhuanet.com/politics/2018-10/27/c_1123620808.htm). The cited passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/旅游法`. As of 2026-12-19, searches found no amendment or repeal adopted after 2026-08-28. The [2026-11-06 decision amending fifteen laws](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) did not cover this law.

| Provision | Test and limits | Proofs |
| --- | --- | --- |
| 36 | Receiving an inbound group alone triggers the agency’s duty to arrange a tour leader or guide throughout the trip as prescribed. Organizing an inbound or outbound group also suffices. The test leaves personnel selection and performance open. | `tour_escort_criteria`, `tour_inbound_reception` |
| 37 | After passing the exam, a person may apply with either a travel agency employment contract or registration with a relevant tourism industry organization. Registration alone leaves eligibility pending if the exam result is unknown. | `guide_application_routes` |
| 38(3) | When an agency assigns a guide to a group, demanding an advance and collecting any fee from the guide are separate prohibitions. A demand alone suffices even if no money changes hands. | `team_guide_fee_tests`, `team_guide_advance_only` |
| 39 | A leader needs a guide certificate and the requisite education, language skills and tourism experience. The same assigning agency must hold an outbound licence and employ the leader under a labour contract. Industry registration can support an application but cannot replace that contract. | `tour_leader_requirements`, `tour_leader_missing_condition`, `guide_registration_not_leader_contract`, `tour_leader_agency_pair` |
| 40 | For a guide or leader already serving tourists, unknown assignment leaves a breach of the assignment requirement unresolved. Taking business privately during the period under review can breach the separate prohibition even before service begins. | `tour_dispatch_tests`, `tour_private_before_service` |
| 41(2) | Check inducement, deception, coercion and indirect coercion separately for shopping and participation in extra paid activities. Any one suffices without a completed purchase. Proven deception for an extra activity leaves shopping unresolved if indirect coercion there is unknown and the other methods are ruled out. | `tour_pressure_criteria`, `tour_indirect_coercion`, `tour_purchase_matrix` |

Facts may be established, ruled out or unresolved. Record conflicting evidence as unresolved for the affected fact. In Articles 36, 38, 40 and 41, an unknown or out-of-scope actor leaves the relevant outputs unresolved. Article 37 tests application eligibility only and implies no issuance. Article 39 tests conditions for a particular assignment. If the agency is unidentified, record its licence and contract as unresolved. Assess the requisite education, language skills and experience externally. A known missing requirement defeats the conjunction even when other facts remain open.

The model excludes employment and pay under Article 38(1) and (2), Article 41(1), the other duties in Article 41(2), penalties and exemptions.
