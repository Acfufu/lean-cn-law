## When can refusal or obstruction of a black soil protection inspection lead to a fine?

Module `CnLaw.Semantics.Ecology.BlackSoil.Inspection`, namespace `CnLaw.Semantics.BlackSoil.Inspection`.

Refusal alone leaves the fine unresolved. Suppose the competent county departments lawfully conduct a joint inspection of black soil protection and quality improvement within their duties. An operator refuses inspection. Article 34 requires the relevant local government department at or above county level to order correction. If the operator then refuses to comply with that order, RMB 2,000 and RMB 20,000 both fall within the statutory range. RMB 19,999.99 also qualifies. RMB 20,000.01 exceeds the ceiling.

The [PRC Black Soil Protection Law](https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019525.shtml) (cn_07_021) was adopted on 2022-06-24 and took effect on 2022-08-01 under Article 38. [Part XII of the 2026-11-06 amendment](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) took effect upon promulgation and changed only Article 10 of this law. Both single paragraphs below match the ministry text and the pinned 2022-06-24 edition (mirror 8cfb75cf).

| Provision and projection | Test and output | Theorems |
| --- | --- | --- |
| Art. 27(1), `jointProjection` | Check relevant departments at or above county level, duties, lawfulness, joint conduct and both subjects. Natural resources, agriculture and rural affairs, and water administration are an open list. Any negated requirement rules out a full match. With no negation, a pending requirement leaves the match unresolved. | `joint_iff`, `joint_excluded` |
| Art. 34(1), first clause, `responseProjection` | Share lawfulness and protection coverage with Art. 27. Either refusal or obstruction triggers the order for a lawful protection inspection. Check lawfulness separately for non-joint visits. A quality-only visit with protection expressly excluded fails this test. | `order_iff`, `order_excluded`, `joint_to_order` |
| Art. 34(1), second clause, `responseProjection` | Verify the competent order and subsequent refusal to comply in the same matter. Mere outstanding work does not establish refusal. If no order was issued and later refusal is unknown, this fine is excluded. If refusal of that very order is confirmed despite its recorded absence, the conflicting record leaves this stage unresolved. | `follow_up_cases`, `fine_status`, `fine_iff`, `disputed_order` |
| Art. 34(1), fine, `responseProjection` | Within [200000, 2000000] fen the proposal inherits the three-valued fine trigger. Outside it only the proposed amount fails. | `amount_cases`, `endpoints` |

Missing or conflicting evidence for a fact remains unresolved. A failed independent requirement defeats a conjunction. One established alternative suffices for a disjunction. Competence, lawfulness and refusal require external findings. The model selects no amount, adds no deadline and does not assess other sanctions or remedies.

Reproduce with `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_021 --articles 27 34` followed by `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Ecology.BlackSoil.Inspection`.
