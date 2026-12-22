## Do work injury benefits stop while a worker awaits an assessment?

[Social Insurance Law of the People's Republic of China](https://jiangsu.chinatax.gov.cn/art/2018/12/29/art_23636_1723.html), Articles 36(1), 37 and 43, amended 2018-12-29, `cn_06_020`.

Module `CnLaw.Semantics.Social.WorkInjury.BenefitStages` · Namespace `CnLaw.Semantics.Social.WorkInjury.BenefitStages`

A worker with an occupational disease has obtained work injury recognition and awaits a work capacity assessment. The Article 36 conditions for work injury benefits hold. There is no finding of loss of capacity to support disability benefits yet. Waiting alone gives no Article 43 ground to stop benefits. Refusing assessment would trigger such a ground even though the finding is still absent.

| Provision | Question and boundary | Theorems |
| --- | --- | --- |
| Article 37 | Check intentional crime, intoxication or drug use, self-harm or suicide, and other grounds under laws or administrative regulations. Each must have caused the worker's injury or death at work. Any one suffices to bar recognition. An existing positive decision then calls for review. | `exclusion_exact`, `conflict_exact`, `contrary_record` |
| Article 36(1) | Both a work-related accident injury and an occupational disease require recognition. Disability benefits also require an assessment confirming loss of work capacity. | `basic_exact`, `disability_exact` |
| Article 43 | For a worker with a recognized injury, any one of loss of eligibility, refusal of assessment or refusal of treatment triggers cessation. Missing records alone do not establish refusal. | `cessation_exact`, `waiting_vs_refusing`, `missing_record` |

For the same worker and assessment, check whether an assessment has confirmed loss of capacity and whether the worker refused assessment. Both findings use three-valued evidence. Refusal means that this assessment did not take place because the worker refused it. Confirmation of either finding requires ruling out the other. Resolve inconsistent records first. Waiting without refusal and a finding of no loss both give two negative results. Partial evidence can leave either finding open.

- Refusal has been ruled out but the finding is unknown. If the other grounds are absent, cessation is ruled out while disability benefits may remain unresolved.
- There is no finding confirming loss but refusal remains unknown. A necessary condition for disability benefits is missing while cessation may remain unresolved.

Causation, the effect of recognition, assessment records and grounds for cessation require independent evidence. Use the relevant assessment at each stage. An Article 37 conflict calls for review before any payment decision and has no power to revoke recognition. Absence of an exclusion cannot establish recognition. Amounts, reinstatement dates and procedures are outside scope.
