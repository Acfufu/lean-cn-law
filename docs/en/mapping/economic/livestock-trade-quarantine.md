## Breeding stock imports, sale documents and transport inspections

Module `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantine`, namespace `CnLaw.Semantics.AnimalHusbandry.TradeQuarantine`.

[Animal Husbandry Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_a0ccfd3dfa904c05833fbf9733c0f62d.html) (`cn_05_037`), revised 2022-10-30, effective 2023-03-01. The cited passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/畜牧法`. The [catalogue](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists this edition as of 2026-08-28. A search through 2026-12-18 found no later amendment or repeal.

| Article | What changes the result | Proofs |
| --- | --- | --- |
| 32(1) | An applicant normally needs a breeding stock production and operation licence. Without it, the applicant must lack the licence because it has no breeding stock and supply the provincial agricultural authority’s explanation. Contradictory licence evidence remains unresolved. | `unlicensed_documents`, `licence_conflict` |
| 32(2) | Technical compliance is required. If the national committee has not assessed breeding performance, a technically compliant first import falls short. Uncertain first-import status leaves that case open. | `import_checks_iff`, `missing_assessment` |
| 30(1) | Sales require the breeding farm’s conformity certificate and the animal health supervision agency’s quarantine certificate. With both but no farm pedigree, the result depends on whether the animal is breeding livestock. | `breeding_papers_iff`, `pedigree_boundary` |
| 33(1) | For commercial-generation young livestock and chicks, the seller must also provide performance indicators, immunisation information, husbandry requirements and advice. A quarantine certificate and the other materials cannot substitute for advice. | `buyer_delivery_iff` |
| 63(1–2) | Meeting both quality and technical standards can coexist with a ban on sale and purchase. With no mark and an uncertain marking duty, the ban remains unresolved. | `standards_and_ban`, `missing_mark` |
| 30(1), 63(2) | For live breeding stock, even both certificates and a pedigree cannot lift the ban if a required mark is absent. Conversely, a mark cannot replace a missing quarantine certificate. The first result depends only on the two certificates, livestock status and pedigree. The second depends only on whether a mark is required and present. | `sale_checks_papers`, `sale_checks_mark_ban`, `papers_with_ban`, `mark_cannot_replace_quarantine` |
| 64(1–2) | Transport requires disease prevention, safety measures, space, feeding and watering conditions. Separately, an inspection in transit needs a basis in a law or administrative regulation. | `transport_iff`, `inspection_iff` |
| 51(2) | For domestic migratory beekeeping, check transport under the prescribed certificate separately from the bar on repeat quarantine during its validity. Without confirmed use of that certificate, the second result stays open. Once use is confirmed, the first result is affirmative. The second is affirmative for a valid certificate, negative for an expired one and unresolved if validity is unknown. | `bee_transit_with_certificate`, `repeat_ban_iff`, `uncertain_paper` |
| 33(1), 51(2), 64(2) | Each of the three scope checks is independent. Unconfirmed scope leaves the corresponding delivery, bee transport or inspection result unresolved. | `outside_scope` |

Each check concerns one batch at one stage. Conflicting evidence on a fact is recorded as unknown. Scope, technical compliance and certificate validity require external verification. A negative result on a particular prohibition grants no general permission. The model decides neither penalties nor the validity period of import approvals.

Article 32(3) also points to Articles 16, 17 and 22. The [existing resource models](livestock-resources-and-farms.md) cover import review, benefit sharing for listed resources and restrictions before identification. Check genetically modified breeds separately. Import documents alone do not establish approval.

For disease-related prohibitions and general transport certificates see the [Animal Epidemic Prevention Law](https://fgs.moa.gov.cn/flfg/202104/t20210425_6366545.htm), Articles 29 and 51, outside this model. The [2026-11-06 decision](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) changed Article 8 of that law, leaving these references and the Animal Husbandry Law unaffected.
