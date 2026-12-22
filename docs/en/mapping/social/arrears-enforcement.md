## Approval, referral and enforcement in migrant workers’ wage arrears cases

Module `CnLaw.Semantics.Social.WagePayment.ArrearsEnforcement`, namespace `CnLaw.Semantics.WagePayment.ArrearsEnforcement`.

Articles 40–42 of the [Regulation on Ensuring Wage Payments to Migrant Workers](https://gn.mofcom.gov.cn/zcfg/art/2020/art_d02c56bec97a4d07a5c471f53e7c7022.html), State Council Order No. 724, promulgated on 30 December 2019 and effective from 1 May 2020.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 40 | Check the approval requirement for a lawfully needed inquiry during an investigation. This model requires the same approval to meet the level, department, responsible official and inquiry criteria before confirming the duty to cooperate. | `approval_iff`, `inquiry_iff`, `approval_level` |
| 41(1) | Refusal to cooperate, inability to contact the specified parties or another qualifying difficulty can each permit a request for assistance. | `assistance_iff` |
| 41(2) | Discovery of a wage violation suspected to constitute the offence of refusing to pay remuneration requires timely referral, even without grounds to seek assistance. | `referral_iff`, `independent_routes` |
| 42 | After a payment order, failure by the entity to pay permits an application for court enforcement. Unknown payment status cannot establish nonpayment. | `application_iff`, `payment_unresolved` |
| Sources | Check all four references. | `provision_locations` |

Treating valid approval as a prerequisite for cooperation under Article 40 is a modelling assumption for review. Timing, inquiry scope, suspicion of an offence and other procedural rules require separate assessment. Neither enforcement nor guilt is decided.
