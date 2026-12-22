## Minimum living allowances from preliminary notice to termination

Module `CnLaw.Semantics.Social.SocialAssistance.MinimumLiving`, namespace `CnLaw.Semantics.Social.SocialAssistance.MinimumLiving`.

Chapter II of the [Interim Measures for Social Assistance](https://xzfg.moj.gov.cn/front/law/detail?LawID=413), State Council Order 649, [revision of 2 March 2019](https://www.guangde.gov.cn/Jczwgk/show/3409598.html). For two people with compliant assets and an assumed local threshold of CNY 1,000 per person, total income of CNY 1,999.99 qualifies and CNY 2,000 does not. Publishing the approval cannot cure a missing preliminary notice.

| Provision | Check | Theorems |
| --- | --- | --- |
| Art. 9 | Use local Art. 10 assessments for the same period. Cross-multiply in fen. Zero members give no result. Assets must comply and income must fall strictly below the threshold. | `empty_iff`, `qualifies_iff`, `excluded_iff`, `one_fen` |
| Art. 11(1) | A family member counted as living together under the applicable rules applies in writing to the township government or subdistrict office at the place of household registration. When applying is difficult, a village or residents’ committee may file on mandate through the same channel. | `filing_iff` |
| Art. 11(2)–(3) | The local office verifies income and assets and posts its preliminary opinion in the applicant’s village or community before referral. The county civil affairs department reviews the application and publishes its approval in the applicant’s village or community or gives the applicant written reasons for refusal. The combined check starts at preliminary review. Filing is separate. | `referral_iff`, `decision_iff`, `dossier_iff` |
| Art. 13 paras. 1–3 | Any change in membership, income or assets triggers prompt household notice to the local office and a timely county civil affairs decision to increase, reduce or stop payments. Stopping requires written reasons. Both levels periodically verify regardless of notice. | `report_iff`, `periodic_iff`, `adjustment_iff`, `changed_file` |

Boolean inputs require known facts. Without a change, passing a conditional check proves no actual notice or decision. Decision type and timeliness are external facts. Change alone does not select termination. These provisions specify no notice duration, day count or starting date. Article 12 payments are outside scope.

For current cases check the [Social Assistance Law](https://fg.suzhou.gov.cn/szfgw/xfsdlm/202606/21bad88e716b487cbb9bd957cce470fa.shtml), effective 1 July 2026 under Article 78. Under Articles 44–48 provincial governments may assign confirmation to township or subdistrict authorities. Changes may also be reported to the assistance department. Both reduction and termination require hearing the recipient beforehand and written notification with reasons afterwards. The checks above alone cannot establish current compliance.
