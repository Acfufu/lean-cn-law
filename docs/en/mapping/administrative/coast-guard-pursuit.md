## Does eligibility for a Coast Guard wanted notice suffice for police assistance or technical investigation?

[Articles 39 and 40 of the Coast Guard Law of the People's Republic of China](https://wb.flk.npc.gov.cn/flfg/PDF/93b84b8fd97340bf86392e9d320131c3.pdf#page=5) govern these distinct permissions. [Presidential Order No. 71](https://wb.flk.npc.gov.cn/flfg/PDF/93b84b8fd97340bf86392e9d320131c3.pdf#page=1) records adoption and promulgation on 2021-01-22 and commencement on 2021-02-01. The [official list of laws in force](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) identifies the 2021 enactment. The list is current through 2026-08-28. The wording and punctuation of all four paragraphs match `corpus/national/cn_04_073` at mirror revision 8cfb75cf.

Suppose the Coast Guard pursues a fugitive suspect who should be arrested. Even a compliant plan with effective measures leaves Article 40(2) unsatisfied if the Coast Guard has yet to issue a notice. A notice from another authority can satisfy the wanted status in Article 39(2). If the proposed technical measure is approved and indispensable for capture, that paragraph can apply. If Coast Guard issuance remains uncertain, the basis for requesting police assistance remains open.

| Paragraph and record | Decision | Theorems |
| --- | --- | --- |
| 39(1) i_57 | After filing, any of five crime categories suffices for the category test. Compliance with the Criminal Procedure Law and relevant rules and strict approval remain necessary. Once applicability is confirmed, the full plan also requires referral as prescribed to the competent authority for execution. Until then, even a confirmed failure to refer leaves the plan unresolved. | `investigation_iff`, `referral_review`, `referral_pending_scope`, `referral_distinct` |
| 39(2) i_58 | Pursuit of a fugitive suspect or defendant requires wanted status, approved arrest or an arrest decision for this route. Check separate approval of the technical measure and its necessity for capture. | `capture_iff`, `role_boundary`, `decision_path`, `pending_warrant` |
| 40(1) i_59 | Test whether a fugitive suspect should be arrested. Review a plan for issuance as prescribed and effective measures to bring the suspect into custody separately. | `warrant_iff`, `plan_iff` |
| 40(2) i_60 | Actual issuance by the Coast Guard against a suspect supports requesting public security assistance. | `assistance_iff`, `issuance_controls` |

Review Coast Guard investigations of maritime criminal cases under [Article 38](https://www.ccg.gov.cn/zcfg/202405/t20240515_180.html). Article 81 allows procedures to be followed by reference for qualifying missions outside waters under Chinese jurisdiction. Assess applicability separately. Use one person, case and time. The first argument confirms the actor, applicability and consistency of evidence. Until confirmed, all results remain open. Proof of either listed role without knowing which settles the role test in 39(2) but leaves it open under 40. Once applicability is confirmed, a failed prerequisite defeats that route. A proven alternative settles its own group. All permissions remain discretionary. Classification, grounds for arrest, validity of approvals, necessity, referral and effectiveness require external assessment. The model does not infer successful capture, compulsory assistance or overall legality. Changes of role, withdrawal of notices and remedies under other laws are outside scope.

Module and namespace `CnLaw.Semantics.Administrative.CoastGuard.Pursuit`. The four projections check permission, actor, act, conditions and scope. Record i_58 inherits the Coast Guard actor. Record i_57 retains the procedural law reference in its full quotation without listing it separately in the extracted conditions. The model tests `criminalProcedureAndRelatedRules` independently. To reproduce, run

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_073 --articles 39 40
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.CoastGuard.Pursuit
```
