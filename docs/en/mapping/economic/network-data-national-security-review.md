# Network Data Security Regulation Article 13: National Security Review

Module `CnLaw.Semantics.Economic.NetworkData.NationalSecurityReview`; namespace `CnLaw.Semantics.NetworkData.NationalSecurityReview`.

This topic verifies Article 13 of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): network data processing activities that affect or may affect national security require national security review under relevant national rules.

| Check | Compliance rule | Main theorems |
| --- | --- | --- |
| National security review for activities affecting or possibly affecting national security | Not triggered absent impact/possible impact; when triggered, review is compliance and explicit failure is non-compliance; undetermined facts remain undetermined | `art13_exact`, `art13_established_iff`, `art13_negated_iff` |

Trigger and review are tracked with `FactStatus`; impact determination and specific review procedures are external.
