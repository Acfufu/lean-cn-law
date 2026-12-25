# Network Data Security Regulation Article 63(1): Special Rules for Core Data Network Processing

Module `CnLaw.Semantics.Economic.NetworkData.CoreDataRule`; namespace `CnLaw.Semantics.NetworkData.CoreDataRule`.

This topic verifies Article 63(1) of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): core-data network processing activities must follow relevant national rules. Paragraph 2 (personal/household exception) and paragraph 3 (state secrets and work secrets) are outside this model.

| Article | Check | Main theorems |
| --- | --- | --- |
| 63(1) | Not triggered absent core-data processing; when triggered, compliance requires following relevant national rules, and explicit non-compliance is a violation; undetermined facts remain undetermined. | `art63_exact`, `art63_established_iff`, `art63_negated_iff` |

Article 63(1) core-data activity and compliance are tracked with `FactStatus`; paragraph 2 (personal/household exception) and paragraph 3 (state/work secrets) are outside scope; core-data identification and specific national rules are external.
