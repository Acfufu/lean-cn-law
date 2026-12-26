## Can a teacher obtain both a compensation order and a correction order after a retaliatory insult?

Module `CnLaw.Semantics.Administrative.Teachers.Protection`, namespace `CnLaw.Semantics.Teachers.Protection`.

Suppose someone insults a teacher in retaliation for a lawful accusation. The unit or superior authority must order correction even while harm remains unresolved. Proof that the insult caused harm also triggers an order to compensate. Even serious retaliation leaves discipline discretionary under Article 36(1).

The [Teachers Law, Articles 35, 36 and 43](https://www.gjxfj.gov.cn/gjxfj/fgwj/flfg/webinfo/2014/05/1601761496653503.htm) took effect on 1 January 1994. The [amendment of 27 August 2009](https://jjjcz.mee.gov.cn/djfg/gjflfg/fl/200908/t20090801_444401.html) took effect upon promulgation. Item 34 replaced the specific Criminal Law citation in Article 36 with a general reference. This model uses the amended text. On 26 December 2026 we checked the [NPC catalogue](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=11) and compared all three paragraphs in pinned edition `cn_04_020` with the official text. The [October 2026 draft](https://www.moe.gov.cn/jyb_xwfb/s6052/moe_838/202610/t20261017_1454897.html) is excluded.

| Provision | Test and boundary | Theorems |
| --- | --- | --- |
| 35 | Either insult or beating triggers administrative discipline or an administrative penalty according to the circumstances. Compensation requires resulting harm. Criminal liability requires serious circumstances and a crime. For a beating alone without serious circumstances, harm controls compensation. | `injury_yes`, `injury_no`, `compensation_without_severity` |
| 36.1 | Retaliation against a teacher who lawfully appealed, accused or reported triggers correction. A lawful report alone suffices for the protected act if retaliation is established. Pending seriousness then affects only the availability of discretionary discipline. | `retaliation_yes`, `retaliation_no`, `report_alone` |
| 36.2 | The standalone reading requires a state functionary, retaliation against a teacher and a crime constituted by that retaliation. The contextual reading also requires one lawful act from paragraph 1. Neither adds a separate seriousness test or prior correction order. | `standalone_exact`, `contextual_exact` |
| 36.2 | Affirmative outcomes differ exactly when all standalone conditions hold and no lawful act is established. Excluding all three acts defeats the contextual reading. An unresolved act then leaves it pending if none is established. The choice of reading remains open. | `affirmative_gap`, `readings_diverge`, `unresolved_report`, `referral_disagreement` |
| 35, 36 | Both orders have grounds if the insult caused harm. Ruling out harm leaves the correction ground intact. Separately, assume both criminal predicates hold, the insult is serious and retaliation targets a teacher who lawfully appealed. Article 35 can apply even to a person outside state service. | `concurrent_orders`, `distinct_referrals` |

Assess each fact for the same actor, teacher and incident. Unresolved conflicts remain pending. A confirmed alternative suffices and a failed necessary condition defeats a conjunction. Otherwise preserve uncertainty where decisive evidence is missing. The model leaves sanction selection, authority allocation, concurrent enforcement, damages, criminal qualification and sentencing open. Article 39 processing deadlines play no role here.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_020 --articles 35,36` to compare the paragraphs and `lake build CnLaw.Semantics.Administrative.Teachers.Protection` to check the proofs.
