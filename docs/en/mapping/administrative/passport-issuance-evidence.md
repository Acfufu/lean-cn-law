## Passport replacement, cancellation and two time-limited grounds for refusal

[Statutory text](https://www.nia.gov.cn/n741440/n741547/c1014017/content.html) (edition effective 2007-01-01, `cn_04_048`)

Module and namespace: `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence`.

A lost passport can support an application and trigger a duty to declare it void before anyone verifies the actual declaration. Separate clocks run from completion of a criminal sentence and return after deportation. Current grounds for refusal are checked independently.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 11](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L15) | All alternatives must fail. The damage route fails when either damage or inability to use the passport is excluded. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.no_replacement_ground_iff` |
| [Art. 11](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L23) | For a damaged passport with no other grounds, inability to use it determines all three outcomes. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.damage_requires_unusability` |
| [Art. 16](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L28) | Lost, stolen, loss of nationality and other supported grounds must all be excluded to negate the declaration ground. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.no_declaration_ground_iff` |
| [Art. 16](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L33) | All four grounds, including an actual declaration, must be excluded to negate paragraph 2. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.invalidity_excluded_iff` |
| [Art. 16](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L38) | Loss or theft supports both an application and a declaration. With other invalidity grounds excluded, the actual declaration alone controls the invalidity test. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.missing_does_not_replace_declaration` |
| [Art. 14](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L45) | With valid dates in order and no individual end date, the period after the six-month limit through the three-year limit remains unresolved. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.unresolved_without_end_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L53) | A supplied end date must be valid, within the statutory range and strictly earlier than the check date to establish expiry. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.expired_with_end_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L61) | Each route needs either an excluded event or an expired period. Both routes must fail to exclude the temporary bar. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.temporary_excluded_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L68) | With a qualifying criminal punishment and no qualifying returns, only the completion clock matters. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.completion_clock_alone` |
| [Art. 14](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L74) | With the punishment ground excluded, return for illegal employment selects the return clock regardless of the two other return grounds. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.employment_return_clock` |
| [Art. 13](../../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L80) | The combined result is pending when neither ground is established and at least one is unresolved. | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.combined_pending_iff` |

Article 11 concerns grounds to apply. Article 16 covers the stated grounds for invalidity. The Article 14 model uses inclusive calendar periods and one event of each type. The individual end date is external. Clearing these refusal tests does not establish a duty to issue a passport.
