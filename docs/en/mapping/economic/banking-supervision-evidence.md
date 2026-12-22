## Evidence needed to rule out banking supervisory powers

[Statutory text](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=12539) (edition effective 2007-01-01, `cn_05_035`)

Module and namespace: `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence`.

These proofs distinguish establishment from a change of ownership, approval from filing and written form from timeliness. They identify the missing or adverse facts that matter to supervisory intervention.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 17](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L14) | Formation must be excluded. Either no change occurred or both percentages are below the threshold. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.review_excluded` |
| [Art. 18](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L24) | Only failure on the selected route counts. Completing the other route cannot cure it. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.procedure_failure` |
| [Art. 22](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L31) | Failure requires an observed excess in the relevant six-month, three-month or thirty-day class. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.late_decision` |
| [Art. 22](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L38) | A nonwritten decision or known refusal without reasons defeats the form requirement. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.form_failure` |
| [Art. 37](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L43) | For an approved response to a breach before default, opposite risk findings separate both readings. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.risk_split` |
| [Art. 37](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L49) | An approved response to a breach left uncorrected past the deadline needs no further risk finding. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.overdue_suffices` |
| [Art. 37](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L54) | A missing measure, unfinished acceptance or failed compliance rules out this release duty. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.release_excluded` |
| [Art. 37](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L59) | Only an existing measure, completed acceptance, compliance and more than three days establish lateness. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.late_release` |
| [Art. 38](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L69) | Both actual and potential crises must be ruled out unless the serious impact condition fails. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.takeover_excluded` |
| [Art. 40](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L74) | The judicial property request depends on the period, responsibility and approval, independently of exit loss. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.property_excluded` |
| [Art. 40](../../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L79) | Only a failed loss test with all common conditions met gives this divergence. | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.exit_only_failure` |

Jurisdiction is assumed. Comparisons, acceptance dates, approvals and the counting of time are inputs. The alternative readings of the risk clause are kept separate. No actual intervention or court order follows.
