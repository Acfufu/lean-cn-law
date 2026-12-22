## Nuclear accident planning, reporting and investigation

Module `CnLaw.Semantics.Administrative.NuclearSafety.EmergencyResponse`, namespace `CnLaw.Semantics.NuclearSafety.EmergencyResponse`.

The [Nuclear Safety Law of the People’s Republic of China](https://www.mee.gov.cn/ywgz/fgbz/fl/202110/t20211028_958223.shtml) (`cn_04_066`) was [adopted and promulgated on 2017-09-01](https://www.caea.gov.cn/n6760401/n6760402/c6827752/content.html) and took effect on 2018-01-01 under Article 94. The [2026-08-28 catalogue](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists the 2017 text. A search on 2026-12-19 found no subsequent repeal or adopted amendment. The cited passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/核安全法`.

| Provision | What changes the result | Proofs |
| --- | --- | --- |
| 56(1) | The operator must equip, train emergency staff and conduct drills under the plan. With the first two confirmed, an unverified drill leaves the check open. A confirmed omission fails it. | `nuclear_readiness_components` |
| 58(2) | A nuclear accident triggers immediate reporting of facility status. Uncertainty about the need for an off-site recommendation leaves the reporting duty intact. | `nuclear_advice_trigger` |
| 58(2) | The operator must immediately report to the nuclear industry authority under the State Council, the nuclear safety regulator and the department designated by the provincial government. Missing one fails the check. Performance is assessed only for a confirmed operator and accident. | `nuclear_immediate_reports`, `nuclear_report_scope` |
| 59(3) | Rescue requirements determine the specific support due. Support can be outstanding even when no off-site recommendation is needed. Performance clears the outstanding item. | `nuclear_support_outstanding`, `nuclear_support_without_advice` |
| 60(1) | Either the nuclear industry authority under the State Council or the provincially designated department matches the publication rule. Regulatory receipt alone does not qualify. | `nuclear_publisher_match`, `nuclear_report_not_publication` |
| 61(2)–(3) | The State Council qualifies for both inquiries. For others, check authorization of a department for the accident and designation of an institution for off-site action separately. Confirming authorization leaves an unverified designation open. | `nuclear_accident_investigator`, `nuclear_offsite_investigator`, `nuclear_inquiry_separation` |
| 62 | For each province-level area traversed by nuclear material or radioactive waste, inclusion in either the local off-site nuclear accident plan or the radiation emergency plan suffices. Inclusion in both also qualifies. | `nuclear_route_obligation`, `nuclear_route_coverage` |
| 62 | The provincial government where the transport accident occurs is responsible for response. Transit still requires local planning when the accident occurs elsewhere, without triggering this response duty locally. | `nuclear_transport_site`, `nuclear_transit_elsewhere` |

Evaluate one matter at a time. Missing or conflicting evidence leaves that fact undetermined. One confirmed failure defeats a conjunction, and one confirmed match satisfies an alternative. Without confirmed operator or provincial government status, the corresponding duty assessment stays open. A negative role match under Articles 60–61 says only that the listed route fails.

Assess immediacy, need, rescue requirements, authorization and designation externally. Check mixed cargo separately by kind. Article 58 covers reports and recommendations here, leaving response measures and mitigation outside the model. The checks do not determine sanctions, other powers or the effectiveness of rescue. The differences in responsibilities alone give no basis for a defect finding.
