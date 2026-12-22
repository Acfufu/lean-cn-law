## Third-party fault in environmental torts and the scope of claims after notice

Module `CnLaw.Semantics.CivilCommercial.Tort.EnvironmentalThirdPartyProceedings`, namespace `CnLaw.Semantics.Tort.EnvironmentalThirdPartyProceedings`.

Article 17(2) and Articles 18–19 of the [Supreme People’s Court interpretation on environmental tort disputes](https://www.court.gov.cn/fabu/xiangqing/508041.html). The original took effect on 1 September 2023. This model uses the version dated 27 July 2026 as amended by Judicial Interpretation No. 16 of 2026, effective from 15 August 2026.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 17(2) | Third-party fault causing the damage cannot by itself excuse the tortfeasor or reduce liability. | `defence_iff` |
| 18(1)–(2) | When both are sued, the tortfeasor answers for all harm. The third party also answers for all harm if the tortfeasor is without fault, and according to fault otherwise. If fault is unresolved only the common result is established. | `damages_iff`, `pending_fault` |
| Art. 18 recourse | Both recourse routes require the tortfeasor to have discharged liability. Paragraph 2 limits recourse to the third party’s share. The two grounds are mutually exclusive. | `recourse_iff`, `separate_recourse` |
| 19(1) | When the third party is sued the court must explain the option of suing the tortfeasor too. If the claimant does not sue the tortfeasor, the court must notify the latter to participate. | `participation_iff` |
| 19(2) | Where the claim is solely against the third party and the tortfeasor also bears fault, the third party is liable according to fault. Notice to participate does not establish a suit against both. | `only_third_iff`, `notice_without_joint_suit` |
| Sources | Locate the defence, liability and procedural rules by paragraph. | `provision_locations` |

Temporal applicability, third-party fault and causation require separate findings. The model neither sums overlapping liabilities nor fixes shares or payments. Details of notice are outside scope.
