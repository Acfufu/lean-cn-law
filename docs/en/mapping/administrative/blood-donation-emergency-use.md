## Does emergency collection waive clinical blood planning?

Module `CnLaw.Semantics.Administrative.BloodDonation.EmergencyUse`, namespace `CnLaw.Semantics.BloodDonation.EmergencyUse`. [Source](../../../../CnLaw/Semantics/Administrative/BloodDonation/EmergencyUse.lean)

The [Blood Donation Law of the People's Republic of China, Articles 15, 16 and 24 and Presidential Order No. 93](https://www.nhc.gov.cn/zwgk/falv/200804/060ad0954f5340dfbf1043c83d5d1239.shtml) (cn_04_032) was adopted and promulgated on 1997-12-29 and took effect on 1998-10-01. The [NPC catalogue, page 12](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=12) lists only the 1997 enactment. All five paragraphs match `corpus/national/cn_04_032/articles`, including 成份.

A hospital temporarily collects blood for an emergency and uses it clinically. Collection safety failed, there was no plan, abuse remains unresolved and all other checks pass. Article 15(2) supplies a basis for collection. Article 16 still requires planning. The confirmed issues are `[collectionSafety, plan]` and the pending list is `[abuse]`. Changing only the purpose leaves both lists intact.

| Provision and projection | Interpretation and input | Proofs |
| --- | --- | --- |
| 15.1 `mobilizationProjection` | The state advocates and guides autologous storage for elective surgery. An unresolved surgery status leaves four mutual aid groups in scope, covering family, relatives and friends, the work unit and society. | `preparation_iff`, `preparation_pending` |
| 15.2 `permissionProjection` `safetyProjection` | Both temporary collection and emergency purpose are necessary. External supply and other collection fall outside this permission. Actual temporary collection triggers separate collection and use safety checks even if purpose is pending. | `basis_iff`, `basis_pending`, `safety_iff`, `pending_safety`, `purpose_no_waiver` |
| 16.1 `planningProjection` `prohibitedProjection` | Clinical use occurred. Check planning, rationality and scientific principles separately. Waste or abuse independently raises an issue. | `either_prohibited`, `findings_iff` |
| 16.2 `promotionProjection` `rulemakingProjection` | Check active institutional promotion of component transfusion based on clinical need. A single case without components cannot establish failure. The State Council health department makes the rules. | `clinical_iff`, `clinical_status` |
| 16.3 `innovationProjection` | The state encourages research and dissemination. This differs from rulemaking and creates no hospital adoption duty. | `policy_separate` |

Only `temporary` maps to the collection method in Article 15(2). The inputs `otherCollection` and `supplied` distinguish non-temporary collection by the institution from external supply. Neither supports this permission. With `unresolved`, a confirmed non-emergency purpose rules out this basis even while the origin remains unknown. An independently confirmed lack of a plan still appears in the findings.

The input concerns a medical institution after clinical use. Evidence tracks each phrase directly, so confirmed waste counts as an issue. With origin unknown and use safety denied, the Article 15 safety issue remains pending. Lack of a basis here does not establish illegality. Clinical judgments, evidence and implementing measures require separate review. See [clinical safety](blood-donation-clinical-safety.md) for Article 13. These two provisions specify no separate remedy or fine.

Run the preflight and leaf compilation from the repository root with dependencies built. Formal conclusions require the NormVerify pipeline.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_032 --articles 15 16 --file CnLaw/Semantics/Administrative/BloodDonation/EmergencyUse.lean
lake env lean CnLaw/Semantics/Administrative/BloodDonation/EmergencyUse.lean
```
