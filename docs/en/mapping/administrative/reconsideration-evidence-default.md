## Can a third party's evidence change the consequences of a late filing in administrative reconsideration?

The [Administrative Reconsideration Law of the PRC](https://nmca.miit.gov.cn/zwgk/zcwj/flfg/art/2023/art_e4342b49054a41edad6ce7e045b14405.html) (cn_04_036) was revised on 2023-09-01 and took effect on 2024-01-01.

Module `CnLaw.Semantics.Administrative.Reconsideration.EvidenceDefault`, namespace `CnLaw.Semantics.Administrative.Reconsideration.EvidenceDefault`.

The record distinguishes confirmed absence, a verified filing with its elapsed count, and unresolved evidence. These are evidence states used for the calculation.

After receipt of the application copy, the respondent answers in writing on working day five and completes the materials on day six. Both are timely in ordinary proceedings. The materials are late in summary proceedings. If the act affects a third party's lawful interests and that person provides evidence, the Article 70 exception prevents the act from being deemed to lack evidence and grounds. The materials remain late.

| Provision | Test | Theorem |
|---|---|---|
| Articles 48, 54(1) and 88(2) | Ten working days for ordinary proceedings and five for summary proceedings, from receipt of the copy of the application or application record. Statutory holidays are excluded. | `limits`, `on_time_iff` |
| Article 70 | Articles 48 and 54 join two duties with “and”. On this reading, missing either deadline constitutes default even if the other record remains unresolved. | `assessment_iff` |
| Article 70 exception, read with Article 16(1) | Both conditions must concern the same person. One person's affected lawful interests and another's provision of evidence cannot be combined when each lacks the other condition. | `exception_iff`, `different_people_do_not_combine` |
| Article 70 exception | An incomplete list without a confirmed match leaves the exception unresolved. One confirmed match suffices even if the list remains incomplete. | `incomplete_file` |
| Articles 48, 54 and 70 | A day-five answer with day-six materials leaves the materials late in summary proceedings. The exception blocks the deeming rule without changing the delay. | `sixth_day_materials` |

The [summary procedure model](reconsideration-summary.md) covers dispatch, response and decision periods. Here the reply period has expired and the procedure has remained unchanged. Working days are counted externally. Confirmed nonfiling and unknown records remain distinct. If both filings were timely, the deeming rule does not apply even with unresolved third-party facts.

Articles 41 and 47 of the [Implementing Regulations](https://xzfy.moj.gov.cn/c/2026-05-13/523605.shtml) (State Council Order 836, effective 2026-07-01) address response content and exclusion of evidence in specific circumstances. Check these separately when applicable. If evidence may not qualify under Article 70, keep that fact unresolved. The model does not select a remedy or determine ultimate legality or disciplinary liability.
