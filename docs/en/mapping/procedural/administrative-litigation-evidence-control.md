## Who proves harm and when may the court obtain and use evidence in administrative litigation?

Module `CnLaw.Semantics.Procedural.AdministrativeLitigation.EvidenceControl`, namespace `CnLaw.Semantics.AdministrativeLitigation.EvidenceControl`.

The [Administrative Litigation Law of the People’s Republic of China](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250306_1958903.html) (`cn_09_002`) was amended for the second time on 2017-06-27, effective 2017-07-01. The quoted passages published by the National Bureau of Statistics match the fixed mirror `lexifina/china-law@8cfb75cf/法律/行政诉讼法`.

| Article.paragraph | Scope and limits | Proofs |
| --- | --- | --- |
| 33.2, 43.3 | Even evidence verified by the court cannot support findings if obtained illegally. If the court has verified it but the means of acquisition remain unclear, the combined check is unresolved. | `factual_basis_checks` `illegality_blocks_basis` `factual_basis_pending` |
| 38.2 | In administrative damages or compensation cases, the burden shifts to the defendant only when the plaintiff cannot prove the harm and the defendant caused that inability. Ruling out that cause leaves the burden with the plaintiff. | `damage_shift_test` `damage_shift_unresolved` |
| 39 | The court may require a party to produce or supplement evidence. A request solely for supplementation qualifies if party status is established and remains unresolved if that status is unknown. | `party_demand_scope` |
| 40 | The court may obtain evidence from relevant administrative authorities, other organizations or citizens. It may not do so to prove legality if the defendant had not collected that evidence when taking the administrative action. The power to request supplementation does not lift this bar. | `legality_collection_bar` `judicial_collection_scope` `supplement_without_collection` |
| 42 | Either risk of loss or future difficulty obtaining the evidence suffices. If the prospective applicant’s status as a litigation participant is unknown, eligibility remains open while the court may still act on its own initiative. | `preservation_motion_scope` `preservation_court_scope` `preservation_without_verified_applicant` |

Each check concerns one item of evidence. Inability to prove harm and its cause are assessed separately. If records say both that the plaintiff can prove harm and that the defendant made proof impossible, both allocations remain unresolved. A power outside the cited provision may have another basis. Purpose, prior collection, risks, verification and means of acquisition require external findings. Passing both checks does not compel admission.
