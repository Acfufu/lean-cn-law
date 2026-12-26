## Can a rescue allowance offset a pay difference? Who organizes care for illness alone?

[Articles 90 and 91 of the Emergency Response Law of the People’s Republic of China](https://wjw.fj.gov.cn/xxgk/fgwj/flfg/202407/t20240701_6477186.htm) are modeled under the revision adopted on 28 June 2024, effective 1 November 2024 under Article 106. The [amending decision of 6 November 2026](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) took effect on promulgation and changed only Article 29 of this law. The pinned edition is `cn_04_049`, 2024-06-28.

A citizen takes part in emergency rescue. Assume comparable pay of CNY 3,000 must remain unchanged. The employer pays CNY 2,999.99 in wages plus a separate allowance of CNY 0.01 under the applicable rules. Total receipts reach CNY 3,000 but wages are one fen short. If the worker falls ill from rescue work without injury or death, a government at or above county level must still organize medical treatment.

Module `CnLaw.Semantics.Administrative.EmergencyMeasures.RescueBenefits`, namespace `CnLaw.Semantics.EmergencyResponse.RescueBenefits`.

| Provision | Test and limits | Theorems |
| --- | --- | --- |
| 90.1, first part | Participation in rescue or assistance in maintaining public order suffices during that period. Compare pay in fen, distinguishing zero from missing evidence. Other pay terms and welfare benefits must also remain unchanged. | `period_status`, `amount_status`, `continuity_iff` |
| 90.1, second part and whole sentence | An allowance is optional under this article. A grant must follow the applicable rules. Employer compliance stays open outside a confirmed period. A separate grant matching any positive shortfall leaves the wage test unsatisfied. | `choice_status`, `employer_status`, `exact_offset` |
| 91.1 | County level is included. Rescue injury or death triggers implementation of applicable work injury benefits, benefits for injury or death (抚恤), or other safeguards. The applicable policy determines eligibility. Rescue illness independently triggers organization of care. Both can apply. | `government_iff`, `illness_only` |
| 90.1 and 91.1 (registered under Article 90) | For any positive shortfall, uncertainty about injury or death leaves the established duty to organize care intact. | `illness_and_offset` |

The one-fen grant illustrates a permitted choice. It sets no statutory minimum. Within a confirmed period, a known failure of either test settles the combined result even if the other test is unresolved. If neither fails and one is unresolved, the result stays open. A government below county level falls outside Article 91. If its level is unknown and rescue illness is established, the duty to organize care remains unresolved.

Record `i_144` includes the full sentence and an overlapping permission. Both projections check actor, condition and period. Record `i_145` has a single casualty condition. The projection preserves it and splits the action at the comma, retaining “并” in the second part. The model evaluates illness separately. Public order assistance alone does not establish rescue participation. Verify comparability, wage classification, links to rescue and policy selection externally. A change in amount alone does not determine liability.

Inspect the records with `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_049 --articles 90,91`. Run `lake env lean CnLaw/Semantics/Administrative/EmergencyMeasures/RescueBenefits.lean` to reproduce the proofs and examples. The generated NormVerify entry point separately compares projections against the snapshot.

---
