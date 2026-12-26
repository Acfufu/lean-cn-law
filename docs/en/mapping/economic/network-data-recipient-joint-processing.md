# Network Data Security Regulation Article 12(2)–(3): Recipient Duties and Joint Processing Agreement

Module `CnLaw.Semantics.Economic.NetworkData.RecipientJointProcessing`; namespace `CnLaw.Semantics.NetworkData.RecipientJointProcessing`.

This topic verifies Article 12(2)–(3) of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): recipient security and agreed-processing duties, and the duty of two or more handlers jointly deciding the processing purpose and method to agree on their respective rights and obligations.

| Check | Compliance rule | Main theorems |
| --- | --- | --- |
| Recipient performs security duties and processes per agreed purpose/method/scope | Not triggered absent receipt; when triggered, both required; any explicit negation is non-compliance; undetermined facts remain undetermined | `art12p2_exact`, `art12p2_established_iff`, `art12p2_negated_iff` |
| Two or more handlers jointly deciding the processing purpose and method agree on respective rights and obligations | Not triggered absent jointly deciding the processing purpose and method; when triggered, agreement is compliance and explicit failure is non-compliance; undetermined facts remain undetermined | `art12p3_exact`, `art12p3_established_iff`, `art12p3_negated_iff` |

Requirements are tracked with `FactStatus`; validity of agreement terms, specific processing facts and joint liability allocation are external.
