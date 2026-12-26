## Assistance and liability for missing evidence in e-commerce disputes

Module CnLaw.Semantics.Economic.ECommerce.DisputeResolution, namespace CnLaw.Semantics.Economic.ECommerce.DisputeEvidence

[PRC E-Commerce Law](https://www.samr.gov.cn/wljys/gzzd/art/2023/art_3e75434c954b4cb9bd14867dacff26d1.html) (`cn_05_052`, adopted 2018-08-31, effective 2019-01-01). Evaluate one covered dispute and one e-commerce operator at a time.

| Provision | Rule and boundary | Theorems |
| --- | --- | --- |
| Article 61, paragraph 1 | When a consumer buys goods or receives services on the platform and a dispute arises with an on-platform merchant, the platform operator must actively assist the consumer in protecting lawful rights and interests. Services alone suffice even before resolution begins. | `assistance_yes`, `assistance_no`, `different_triggers` |
| Article 62, paragraph 1, sentence 1 | During resolution the operator must provide both the original contract and transaction records. Either missing category makes production incomplete. This duty also covers non-consumer disputes. | `production_exact`, `incomplete_yes`, `incomplete_no`, `different_triggers` |
| Article 62, paragraph 1, sentence 2 | The operator bears corresponding legal liability if its loss, forgery, alteration, destruction, concealment or refusal to provide those materials prevents a people's court, arbitration institution or relevant authority from establishing the facts. Missing records alone do not suffice. Conduct may predate resolution. | `liability_yes`, `liability_no`, `refusal_stage`, `missing_is_insufficient`, `no_splicing` |

The model reads sentence two in the dispute resolution context of sentence one. If refusal to provide records prevented an arbitration institution from establishing the facts but the resolution stage remains uncertain, liability under this provision remains unresolved. Each candidate fixes one item, act and forum. Causation cannot transfer between incidents. Supply all candidates, retaining unresolved ones. An empty list means all incidents have been ruled out. One established incident suffices. Unless all candidates fail, an unresolved candidate keeps the result open in the absence of an established incident. Forum qualification, causation and the type and extent of liability require case-specific assessment.

If resolution is underway and transaction records have been provided but production of the original contract remains uncertain, incomplete production remains unresolved. The model uses the category of people's courts in [Article 128 of the PRC Constitution](https://www.mod.gov.cn/gfbw/fgwx/flfg/4807615_11.html) for Article 62. This category leaves the jurisdiction of a particular court open. Arbitration institutions and relevant authorities require separate assessment.
