# Boundaries of Article 12(2)–(3) of the Network Data Security Regulation

[Chinese](../../../topics/economic/network-data-recipient-joint-processing.md) · [Lean model](../../../../CnLaw/Semantics/Economic/NetworkData/RecipientJointProcessing.lean) · [Mapping shard](../../mapping/economic/network-data-recipient-joint-processing.md)

Article 12(2) of the Network Data Security Regulation (State Council Order No. 790, effective 1 January 2025) requires the recipient to perform security duties and process data per the agreed purpose, method and scope; paragraph 3 requires two or more handlers jointly deciding the processing purpose and method for personal information and important data to agree on their respective rights and obligations. This topic checks both duties with three-valued `FactStatus`.

## Model boundaries

- Recipient duty: not triggered absent receipt; when triggered, both security protection and agreed processing must be established.
- Joint-processing duty: not triggered absent jointly deciding the processing purpose and method; when triggered, agreement is compliance and explicit failure is non-compliance.
- Validity of terms, specific processing facts and joint liability allocation are external.
