# Data Use Restriction Boundaries under Article 16(2) of the Network Data Security Regulation

[Chinese](../../../topics/economic/network-data-commissioned-use-restrictions.md) · [Lean model](../../../../CnLaw/Semantics/Economic/NetworkData/CriticalServiceDataUse.lean) · [Mapping shard](../../mapping/economic/network-data-commissioned-use-restrictions.md)

Article 16(2) of the Network Data Security Regulation (State Council Order No. 790, effective 1 January 2025) prohibits covered handlers from accessing, acquiring, retaining, using, disclosing or providing network data without the commissioning party's consent, and from conducting association analysis on network data. This topic checks the two prohibitions with three-valued `FactStatus`.

## Model boundaries

- Not triggered for non-covered handlers; explicit unauthorized data activity or association analysis by a covered handler is non-compliance.
- Compliance requires neither prohibition to be violated; undetermined facts remain undetermined.
- Modeling scope disclosure: `conductsAssociationAnalysis` is modeled as an independent prohibition not waived by `commissioningPartyConsent` (matching `art16p2_established_iff` and `art16p2_edges`).
- Specific acts, validity of consent and data scope are external facts.
