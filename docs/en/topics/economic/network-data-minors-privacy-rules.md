# Boundaries of Article 21(2) of the Network Data Security Regulation

[Chinese](../../../topics/economic/network-data-minors-privacy-rules.md) · [Lean model](../../../../CnLaw/Semantics/Economic/NetworkData/MinorsPrivacyRules.lean) · [Mapping shard](../../mapping/economic/network-data-minors-privacy-rules.md)

Article 21(2) of the Network Data Security Regulation (State Council Order No. 790, effective 1 January 2025) contains two sentences: the first requires listing collection and third-party provision information in checklist form when informing, and the second requires special personal information processing rules for minors under 14. This topic checks both duties with three-valued `FactStatus`.

## Model boundaries

- Checklist duty: not triggered when no such notice is given; when triggered, listing in checklist form is compliance and explicit failure is non-compliance.
- Minors' rules duty: not triggered absent processing minors under 14 personal information; when triggered, special rules are compliance and explicit failure is non-compliance.
- Truth/adequacy of notice, checklist style and guardian consent are external or checked under other provisions.
