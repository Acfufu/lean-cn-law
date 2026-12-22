## Drug pricing, transactions and advertising

Module `CnLaw.Semantics.Administrative.DrugAdministration.PricingAndAdvertising`, namespace `CnLaw.Semantics.DrugAdministration.PricingAndAdvertising`.

The [Drug Administration Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html) (`cn_04_007`) was [revised and promulgated on 2019-08-26, effective 2019-12-01](https://wb.flk.npc.gov.cn/flfg/PDF/fbb725e9ab904c55b3d46cb9085bf8ed.pdf#page=1). On 2026-12-19 the cited passages matched the official text and the pinned mirror `lexifina/china-law@8cfb75cf/法律/药品管理法`. The search for changes after 2026-08-28 found no later enacted revision.

| Provision | Test and boundary | Theorems |
| --- | --- | --- |
| 85(1–2) | Market pricing triggers the pricing principles and reasonable-price supply duty in paragraph 1. Even outside that regime, paragraph 2 checks separately for failure to set and failure to display retail prices. | `drug_pricing_routes` |
| 86(1) | Either missing item establishes a gap in reporting actual transaction prices and quantities to the drug pricing authority. If prices were supplied but quantities remain unverified, the gap is unresolved. Other materials fall outside this test. | `drug_price_data_gap` |
| 87(1) | Check the patient’s itemized drug prices separately from accurate public disclosure of prices for commonly used drugs as prescribed. Reporting both items under Article 86 and supplying the patient list cannot substitute for public disclosure. | `drug_disclosure_independent`, `drug_medical_reporting_channels` |
| 88(1) | For the same benefit in a drug transaction, either giving or receiving suffices if the benefit is a kickback or another improper benefit. Each record covers one benefit in a single direction. If the party is recorded on both sides or the benefit as both a kickback and a non-kickback improper benefit, the elements remain visible but the party-specific conclusion stays unresolved. | `drug_trade_benefit`, `drug_trade_consistency` |
| 89(1) | Check prior approval by the advertising review authority designated by the provincial-level government where the advertiser is located. Lack of approval bars release of a drug ad. Breach also requires release. If released with approval unknown, both results remain unresolved. | `drug_ad_release_stages`, `drug_ad_no_prior_approval` |
| 90(2) | The prohibition applies when a statement in a drug ad asserts or guarantees efficacy or safety. A safety guarantee still triggers the content prohibition with approval assumed. | `drug_claim_elements`, `drug_claim_excluded`, `drug_approval_content_separate` |
| 90(3) | Drug promotion in a non-drug ad triggers this paragraph. With promotion established and ad classification unknown, the result remains unresolved. | `drug_promotion_class` |

Articles 85, 86 and 88(1) cover marketing authorization holders, drug manufacturers, drug distributors and medical institutions. Any confirmed role suffices. Without a confirmed listed role the model withholds judgment, as it does under Article 87 without confirmed medical institution status. Unverified or conflicting evidence on a fact remains unknown. A known false conjunct or true alternative can settle the result.

Reviewers supply roles, performance, benefit classification, valid approval and ad content facts. The approved-ad example is hypothetical. These checks do not decide penalties or permission to publish. Excessive profits and similar conduct, rational drug use management, Article 88(2), Article 90(1) and endorsements under Article 90(2) are outside scope.
