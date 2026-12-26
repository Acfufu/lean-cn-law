## Who can inspect imported instruments and decide penalties?

Module and namespace `CnLaw.Semantics.Economic.Metrology.Supervision` ([source](../../../../CnLaw/Semantics/Economic/Metrology/Supervision.lean))

[Metrology Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_53e03a5515914e73a65e2f370907271e.html) · cn_05_005 · [Fifth amendment effective 2018-10-26](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html). The amendment removed the former authority of the industry and commerce administration to decide Article 26 penalties from Article 30. Article 34 gives the original commencement date of 1986-07-01.

| Article | Scope | Proofs |
| --- | --- | --- |
| 4(1), 4(2) | Nationwide supervision and local supervision within the area are separate. The county level counts. | `supervision_iff`, `supervision_excluded` |
| 18(1) | Sentence one checks the department and activity. Sentence two tests refusal or obstruction by a concerned entity or individual. The ordinary local route also requires Article 4(2). | `inspection_iff`, `resistance_iff`, `local_resistance_iff`, `import_locality`, `import_without_sale`, `county_boundary`, `residual_activity`, `inspection_excluded`, `resistance_excluded`, `local_resistance_excluded`, `import_and_sale` |
| 19(1) | Sentence one provides for appointing metrology supervisors as needed. Sentence two assigns rulemaking to the State Council metrology department. | `staffing_iff`, `staffing_excluded` |
| 29(1) | Unlawful dereliction by supervisory personnel leads to a criminal law reference in serious cases and administrative discipline in minor cases. Unlisted and unresolved circumstances remain distinct. | `responsibility_iff`, `unresolved_misconduct`, `responsibility_remainder` |
| 30(1) | Only the class of decision maker for administrative penalties under this Law is tested. Personnel discipline falls outside this route. | `decision_iff`, `discipline_excluded`, `decision_boundary`, `decision_excluded` |

Article 18 requires metrology departments of people’s governments at or above county level to inspect in accordance with law. This includes the State Council metrology department. Article 30 assigns decisions on administrative penalties under this Law to **local** government metrology departments at or above county level. The inspection duty alone does not establish jurisdiction in a particular case.

A county metrology department inspects an imported instrument before any sale. Import alone brings the activity within Article 18. If the importer concerned refuses an otherwise lawful inspection, `import_locality` tracks whether the matter falls within the department’s area. Conflicting evidence leaves that fact unresolved. A negative result excludes only this ordinary local route. Special authority needs separate review.

Suppose the importer neither manufactured nor repaired the nonconforming instrument. In `import_and_sale`, inspection remains in scope whether sale is confirmed, ruled out or unresolved. The [Article 24 rule](metrology-production-control.md) follows the status of sale in these circumstances. Article 2 does not expressly list import. This comparison leaves the wider question of statutory scope open.

Neither import nor resistance supplies a penalty under Article 30. The model leaves specific jurisdiction, penalty grounds and amounts, criminal elements and Article 31 remedies to separate review.

Reproduce the text check against `corpus/national/cn_05_005/source.json` after placing the module in the repository.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_005 --articles 4 18 19 29 30 --file CnLaw/Semantics/Economic/Metrology/Supervision.lean
```
