## Cultural relics leaving China: prohibition, exhibition approval and re-export

[Statutory text](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_65ed6618f18940419446ca4e4b23b5bf.html) (edition effective 2025-03-01, `cn_04_004`)

Module and namespace: `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence`.

For one to 120 Grade I items or sets, a share of exactly one fifth calls for the approval of the State Council department responsible for cultural relics. Removing one other exhibit switches the required document to State Council approval. Both routes still require review and registration.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 77](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L14) | With consistent ownership, the prohibition is negated by exclusion from all categories, a lawful exhibition or an approved special need. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.embargo_excluded_iff` |
| [Art. 77](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L30) | For a state-owned item outside a lawful exhibition, approval still leaves the special-need finding decisive. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.special_need_after_approval` |
| [Art. 78](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L36) | A confirmed failure at any of five steps defeats the ordinary exit test. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.ordinary_exit_defect_iff` |
| [Art. 78](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L41) | With all other steps confirmed, a pending declaration remains pending despite a recorded release. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.declaration_still_required` |
| [Art. 79](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L45) | No escalation requires a valid manifest and both count and share at or below the cutoffs. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.department_route_iff` |
| [Art. 79](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L53) | At precisely one fifth with one to 120 Grade I items and no forbidden exhibits, review and departmental approval both matter. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.at_share_limit` |
| [Art. 79](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L59) | Removing one other exhibit switches to State Council approval while preserving review and registration. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.one_fewer_other_exhibit` |
| [Art. 79](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L65) | More than 120 Grade I items require State Council approval even at exactly one fifth. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.count_overrides_equal_share` |
| [Art. 79](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L71) | On a valid manifest with Grade I items, either prohibited class, failed review or a missing required approval defeats the test. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.exhibition_defect_iff` |
| [Art. 80](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L93) | The re-export test fails on a different examiner, an adverse verification or a defect in issue or release. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.reexport_defect_iff` |
| [Art. 80](../../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L98) | Successful verification, issue and release do not resolve the identity of the original examiner. | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.examiner_identity_controls` |

Counts use consistent units within one manifest under [Article 48(2) of the implementing regulations](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_081f41d0e8f04f768377b457f4a323a4.html) as amended on 7 October 2017. Article 79 covers selected outbound steps only. Further restrictions, including prior public exhibition in China under Article 49 of the regulations, require separate review. An exception under Article 77 does not establish customs clearance.
