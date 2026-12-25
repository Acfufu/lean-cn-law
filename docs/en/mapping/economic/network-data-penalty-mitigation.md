# Network Data Security Regulation Article 59: Mitigating, Reducing or Waiving Administrative Penalties

Module `CnLaw.Semantics.Economic.NetworkData.PenaltyMitigation`; namespace `CnLaw.Semantics.NetworkData.PenaltyMitigation`.

This topic verifies Article 59 of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): eligibility only for the three enumerated circumstances where the handler proactively eliminates or mitigates harm, commits a minor violation and timely corrects it without harm, or commits a first violation with minor harm and timely correction (without excluding open-ended "other circumstances" under "等情形的" or other statutory grounds).

| Check | Eligibility rule | Main theorems |
| --- | --- | --- |
| Eligibility for mitigated/reduced/waived administrative penalty where any of the three enumerated circumstances is established | Eligible if any of the three is established; all three negated only excludes the three enumerated circumstances (without excluding "other circumstances" or other statutory grounds); undetermined when none of the three is established and at least one is undetermined | `art59_exact`, `art59_established_iff`, `art59_negated_iff` |

The three enumerated circumstances are tracked with `FactStatus`, without excluding open-ended "other circumstances" under "等情形的" or other statutory grounds; the specific type and degree of mitigation, reduction or waiver of administrative penalty are handled under the Administrative Penalty Law and discretion rules.
