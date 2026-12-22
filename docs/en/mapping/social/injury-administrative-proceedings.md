## Staying a work injury case and deciding it after correction

Module `CnLaw.Semantics.Social.WorkInjury.AdministrativeProceedings`, namespace `CnLaw.Semantics.WorkInjury.AdministrativeProceedings`.

Articles 2 and 9 of the [Supreme People’s Court provisions on administrative cases involving work injury insurance](https://www.court.gov.cn/fabu/xiangqing/6775.html), Judicial Interpretation No. 9 of 2014, adopted on 21 April, promulgated on 18 June and effective from 1 September 2014. Temporal applicability is assessed separately.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 2 | After acceptance, the court must stay the case if it discovers that the plaintiff or a third party had already sought labour arbitration or filed a civil action on the existence of the employment relationship before filing of the administrative action. The party, issue and timing must belong to the same proceeding. | `qualifying_iff`, `stay_iff`, `stay_negated_iff`, `separate_proceedings` |
| Art. 2 records | With no earlier proceeding found after acceptance, only complete records rule out this ground. Incomplete records leave it unresolved. | `empty_records` |
| 9(1) | If concealment or false materials by the applicant or employer caused an erroneous determination, the authority may correct it during litigation. Permission alone does not establish correction. | `causal_iff`, `correction_iff`, `permission_without_correction` |
| 9(2) | After lawful correction with no withdrawal application, fault in the original decision requires a declaration of unlawfulness. Absence of fault permits dismissal of the claims. Unresolved fault leaves both outcomes open. | `dispositions_iff`, `fault_separates` |
| Sources | Check the stay, correction and disposition references independently. | `provision_locations` |

Unresolved timing and evidence remain open unless an established sufficient ground or failed prerequisite settles the issue. The model decides neither resumption, injury status nor benefit amounts.
