# Network Data Security Regulation Article 16(2): Commissioned Data Activities and Association Analysis Prohibitions

Module `CnLaw.Semantics.Economic.NetworkData.CriticalServiceDataUse`; namespace `CnLaw.Semantics.NetworkData.CriticalServiceDataUse`.

This topic verifies Article 16(2) of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): a covered handler may not, without the commissioning party's consent, access, acquire, retain, use, disclose or provide network data to others, and may not conduct association analysis on network data.

| Check | Compliance rule | Main theorems |
| --- | --- | --- |
| Unauthorized data activities and association-analysis prohibitions | Not applicable absent covered subject; compliance requires neither prohibition violated; any explicit violation is non-compliance; undetermined facts remain undetermined | `art16p2_exact`, `art16p2_established_iff`, `art16p2_negated_iff` |

Subject, consent, acts and association analysis are tracked with `FactStatus`. In this model, `conductsAssociationAnalysis` is modeled as an independent prohibition not waived by `commissioningPartyConsent` (matching `art16p2_established_iff` and `art16p2_edges`). Specific acts, validity of consent and data scope are external facts.
