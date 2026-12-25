# Network Data Security Regulation Article 12(1): Processing Agreements, Supervision and Three-Year Record Retention

Module `CnLaw.Semantics.Economic.NetworkData.ProcessingAgreementSupervision`; namespace `CnLaw.Semantics.NetworkData.ProcessingAgreementSupervision`.

This topic verifies Article 12(1) of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): when providing or entrusting personal information or important data, the handler must specify purpose, method, scope and security duties by contract, supervise the recipient, and retain processing records for at least three years.

| Check | Compliance rule | Main theorems |
| --- | --- | --- |
| Contract terms, recipient supervision and three-year records when providing/entrusting data | Not triggered absent provision/entrustment; when triggered, all three required; any explicit negation is non-compliance; undetermined facts remain undetermined | `art12p1_exact`, `art12p1_established_iff`, `art12p1_negated_iff` |

Trigger and three duties are tracked with `FactStatus`; contract adequacy, supervision method and record start date are external. Paragraphs 2–3 of Article 12 are checked separately.
