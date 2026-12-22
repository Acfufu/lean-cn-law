## Does a sourcing exception waive inspection or the sales prohibition?

Module `CnLaw.Semantics.Administrative.DrugAdministration.DistributionChecks`, namespace `CnLaw.Semantics.DrugAdministration.DistributionChecks`.

The [Drug Administration Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html) (`cn_04_007`) was [revised and promulgated on 2019-08-26](https://wb.flk.npc.gov.cn/flfg/PDF/fbb725e9ab904c55b3d46cb9085bf8ed.pdf) and took effect on 2019-12-01. Checked on 2026-12-19. The quoted passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/药品管理法`. Searches of National People's Congress and government sites found no revision or amending decision adopted after 2026-08-28 for this law.

The Article 55 exception concerns the source alone. Article 56 still applies independently to the same batch. Missing or conflicting evidence leaves the fact unresolved. A disproved necessary condition can still rule out a conjunction.

| Provision | Scenario and result | Proof |
| --- | --- | --- |
| 53(2) | Chain headquarters must establish a uniform quality system and oversee affiliated retailers. Evidence of the system leaves unverified oversight unresolved. | `drug_chain_both_duties`, `drug_chain_oversight_independent` |
| 55(1) | For purchases by authorization holders, manufacturers, distributors or medical institutions, the supplier may be a holder or an enterprise qualified to manufacture or distribute the drug. Only Chinese medicinal materials outside approval control are excepted. A qualified source rules out breach even if approval status leaves applicability unresolved. | `drug_source_breach`, `drug_source_limits`, `drug_source_unknown_approval` |
| 56(1) | Distributors must establish and implement incoming inspection procedures and verify both certification and other markings. Claimed implementation of a nonexistent system leaves performance unresolved. Nonconforming drugs remain barred from purchase and sale even after all checks or under the Article 55 exception. | `drug_receipt_performance`, `drug_receipt_prohibition`, `drug_herb_exception_still_barred` |
| 57(1) | Distributors need authentic and complete transaction records. An authentic incomplete record fails the first sentence. Denying existence while affirming authenticity or completeness yields an unresolved result. Completeness is assessed externally under the next sentence and applicable rules, without field-level validation here. | `drug_record_standards`, `drug_record_conflict` |
| 58(1) | Either incompatibility or excessive dosage triggers initial refusal. The exception requires necessity and either correction or a fresh signature by the prescriber before dispensing. A later signature alone does not suffice. Even a timely signature leaves the exception unresolved if necessity is unknown. | `drug_original_refusal`, `drug_prescriber_exception`, `drug_resigning_needs_necessity` |
| 59(2) | For distributors, each stock movement is assessed separately for an omitted check. An entry check cannot cure a missed exit check. No exit omission is established before exit. | `drug_stock_omissions`, `drug_stock_exit_independent` |
| 53, 56–59 | The scoped checks give no verdict for an unconfirmed or out-of-scope actor or activity. Article 55 likewise remains unresolved if no listed buyer role is established. | `drug_distribution_outside` |

Article 58 separates the original prescription from subsequent action. Risk, necessity, prescriber identity and timing require external findings. Satisfying the exception neither compels dispensing nor replaces prescription checks. No result determines overall licensing or penalties.
