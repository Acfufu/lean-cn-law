---

## Does joining a local march away from home give police power to detain or forcibly return a participant?

The [Law of the PRC on Assemblies, Processions and Demonstrations](https://www.gjxfj.gov.cn/2009-08/27/c_139952810.htm) (cn_02_015) was adopted on 31 October 1989. Article 36 provides for commencement on promulgation. The [amending decision](https://jjjcz.mee.gov.cn/djfg/gjflfg/fl/200908/t20090801_444401.html) took effect on promulgation on 27 August 2009. Checked against the 2009-08-27 edition in `corpus/national/cn_02_015/articles` on 2026-12-26.

[Participation](../../../../CnLaw/Semantics/Constitutional/Assembly/Participation.lean)

Module `CnLaw.Semantics.Constitutional.Assembly.Participation`, namespace `CnLaw.Semantics.Assembly.Participation`.

First verify that the event falls within Article 2. Assess [on-site measures under Article 27](assembly-conduct-dispersal.md) separately.

Consider a citizen joining a march of local citizens in a city outside the citizen’s place of residence. Article 15 applies even if the citizen neither initiated nor organized the march. Article 33 then supplies no power. With initiation ruled out and organization uncertain, police powers remain unresolved. Proof of organization makes detention or forcible return to the place of origin available. The model neither mandates intervention nor decides whether measures may be combined.

| Provision | Checks for the same person and event | Theorems |
| --- | --- | --- |
| 15(1) | Citizenship, a city outside the place of residence and a local citizens’ event must coincide. Initiator, organizer and participant roles can overlap. Any suffices. | `away_iff`, `away_negated_iff`, `participant_boundary` |
| 16(1) | A state organ employee organizes or participates in an event conflicting with statutory duties or obligations. Unit approval cannot cure that conflict. | `staff_iff`, `staff_negated_iff`, `approved_staff` |
| 17(1) | For organization or participation in the name of a state organ, social group, enterprise or institution, check approval by that unit’s head. Check one unit per category per run. | `approval_iff`, `approval_negated_iff`, `missing_iff`, `missing_negated_iff` |
| 33(1) | Apply the same citizenship and geographic conditions as in Article 15. Only initiation or organization qualifies. Power implies the Article 15 prohibition. The converse fails. | `options_iff`, `no_options_iff`, `pending_options_iff`, `options_imply_ban` |
| 34(1) | The law applies when a foreign national holds an event in China. | `foreign_scope_iff`, `foreign_scope_negated_iff` |
| 34(2) | A foreign national joining an event held by Chinese citizens in China needs competent authority approval independently of unit approval. | `foreign_ban_iff`, `foreign_ban_negated_iff`, `distinct_approvals` |

For social groups, Article 17 reuses the organization category referenced by the Article 7 model. A name match establishes no registration status.

Use `undetermined` for missing or conflicting evidence. Verify status, residence, event attribution, job duties and approval validity externally. Article 17’s extracted actor adds a reference to the unit for field matching only. This assigns no liability. Article 34(1) retains the extraction label `purpose` and tests applicability. For Article 33, `none` means unresolved and `some []` means no power under this article. No detention period, Article 31 remedy, other statutory consequence or overall lawfulness follows from this output.

### Reproduction

Run from the repository root with dependencies built. The scripts provide preliminary checks. Formal text verification requires NormVerify.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_015 --articles 15 16 17 33 34
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_015 --articles 15 16 17 33 34 --file CnLaw/Semantics/Constitutional/Assembly/Participation.lean
lake env lean CnLaw/Semantics/Constitutional/Assembly/Participation.lean
```
