# Network Data Security Regulation Article 16(1): Protection Duties when Serving State Organs, CII Operators or Public Infrastructure

Module `CnLaw.Semantics.Economic.NetworkData.CriticalServiceObligations`; namespace `CnLaw.Semantics.NetworkData.CriticalServiceObligations`.

This topic verifies Article 16(1) of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): handlers serving state organs, critical information infrastructure operators or public infrastructure/service systems must perform data security obligations under law and contract and provide safe, stable and continuous service.

| Check | Compliance rule | Main theorems |
| --- | --- | --- |
| Perform data security obligations and provide safe, stable, continuous service when serving covered entities or participating in covered systems | Not applicable absent trigger; when triggered, both legal/contractual protection and safe/stable/continuous service must be established; any explicit negation is non-compliance; undetermined facts remain undetermined | `art16_exact`, `art16_established_iff`, `art16_negated_iff` |

The model checks the paragraph 1 trigger and duties with `FactStatus`. Paragraph 2 prohibitions on unauthorized access, retention, use, disclosure, provision and association analysis are checked separately; specific laws, contracts and performance are external.
