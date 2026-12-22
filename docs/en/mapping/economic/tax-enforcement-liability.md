## When do tax enforcement violations trigger parallel consequences?

Module `CnLaw.Semantics.Economic.TaxCollection.EnforcementLiability`, namespace `CnLaw.Semantics.TaxCollection.EnforcementLiability`.

[PRC Law on the Administration of Tax Collection](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html) · `cn_05_012` · [amendment promulgated and effective 2015-04-24](https://slhp.ezhou.gov.cn/zwgk/zc/qt/202110/t20211022_434577.html). The quoted passages agree with the pinned mirror `lexifina/china-law@8cfb75cf/法律/税收征收管理法`. As of 2026-12-19, the search for changes after 2026-08-28 found a [draft published for comment on 2026-11-06](https://www.chinatax.gov.cn/chinatax/n810219/n810780/c5253346/content.html) and no adopted revision.

| Provision | Conditions and consequences | Proofs |
| --- | --- | --- |
| 77(2) | For a tax officer acting out of favouritism or fraud, the criminal liability clause requires a serious failure to make a legally required referral for prosecution. With the other elements established, failure to refer leaves the result open if the duty is uncertain. | `tax_referral_omission`, `tax_referral_missing_duty` |
| 78 | Where collection requires delegation by the tax authority, collecting without lawful delegation triggers an order to return property and disciplinary action or an administrative penalty. Compensation requires resulting harm to another’s lawful rights or interests. Criminal liability is assessed separately. Denying collection while affirming damage caused by it leaves all four results open. | `tax_collection_without_mandate`, `tax_collection_conflicting_loss`, `tax_collection_loss_independent` |
| 79 | If a tax authority or officer seals or seizes housing or goods essential to the livelihood of an individual taxpayer or dependent family members, the return order and discipline apply even while criminal liability remains unresolved. | `tax_seizure_remedies`, `tax_seizure_pending_crime` |
| 80 | Collusion between a tax officer and a taxpayer or withholding agent must be accompanied by instigation or assistance tied to conduct actually performed. Check the references to Articles 63, 65 and 66 separately. If only the first act occurred and assistance concerned only the unperformed second act, with no other participation, the link fails. | `tax_collusion_links`, `tax_collusion_no_splicing` |
| 81 | A tax officer must exploit the position to receive or solicit property from a taxpayer or withholding agent, or pursue another improper benefit. Solicitation suffices even without receipt. | `tax_benefit_branches`, `tax_demand_without_receipt` |
| 82(2) | Abuse of power by a tax officer combined with deliberate obstruction of a taxpayer or withholding agent triggers both removal from tax duties and disciplinary action. No additional showing of tax loss is required. | `tax_obstruction_dual_duty` |
| 77–82 | Each rule checks its own parties. A mismatch or unresolved status leaves all outputs of that rule open. | `tax_liability_actor_scope` |

Under Articles 80 and 81, once the conduct requirements are met, a crime triggers the criminal branch and a finding of no crime triggers the disciplinary branch. If criminal status is unknown, both remain open. This does not rule out discipline under other provisions.

Assess one incident at a time. Supply the referral duty, seriousness, need for delegation, protected property status, causal loss and criminal assessment from outside the model. Code conflicting evidence on a single fact as unresolved. A negative result addresses only the specified trigger. The models do not select a sanction, identify individual recipients of discipline or determine whether an order was carried out. Article 80 uses references only. Article 82 covers paragraph 2 alone.
