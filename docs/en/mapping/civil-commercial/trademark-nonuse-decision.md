## Trademark Law · Evidence and initial decisions in three-year non-use proceedings

Module `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkNonuseDecision`, namespace `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkNonuseDecision`.

[Trademark Law](https://www.cnipa.gov.cn/art/2019/7/30/art_95_28179.html), fourth amendment of 2019, effective 2019-11-01 (`cn_03_002`), Art. 49(2), read with [Implementing Regulations](https://www.cnipa.gov.cn/art/2014/4/29/art_525_145963.html), effective 2014-05-01 (pending key `trademark-implementation-2014`), Arts. 12(1) and 66(1)–(2). Domestic registrations under these versions only. The [revision effective 2027-01-01](https://www.cnipa.gov.cn/art/2026/6/26/art_3685_206934.html) is outside scope.

| Provision | Scenario and result | Public theorems |
| --- | --- | --- |
| Art. 49(2), Regulations Arts. 12, 66 | The Office has nine months from receipt of the application. If special circumstances require an extension and the competent State Council department approves a three-month extension that is used, count twelve months from original receipt. Either negative yields nine months. Otherwise any unknown leaves the decision date open. The registrant has two months from receipt of notice. | `ordinary`, `extended`, `unresolved` |
| Art. 49(2), Regulations Arts. 12, 66 | Invalid dates affect only their own calculation. Receipts on 31 October and 31 December 2023 give an evidence deadline of 29 February 2024 and a decision deadline of 31 July or 31 October 2024 before adjustments. | `invalid_notice`, `invalid_application`, `distinct_receipts` |
| Art. 49(2), Regulations Art. 66 | Evidence can still be filed on the last day. Assuming no adjustment, the leap day remains open. On 1 March the ground is met if all three types of valid evidence and just cause are absent. | `through_last_day`, `leap_day_window` |
| Art. 49(2), Regulations Art. 66, judicial interpretation Art. 26(1) | Valid proof of use by the owner, by a licensee or in any other manner that does not go against the owner’s will, or established just cause, defeats this ground even if the deadline is unknown. After expiry all four must be negative to meet the ground. All remaining cases stay open. | `after_deadline`, `missing_deadline`, `next_day_contrasts` |
| Same provisions | After expiry, with the other three factors negative, accepted evidence in the third category defeats this ground, pending evidence leaves it open and absence of valid evidence satisfies it. | `other_use_after_deadline` |
| Art. 49(2), Regulations Art. 12 | From 31 May 2023, adding twelve months gives 31 May 2024. Adding nine months to reach leap day and then three gives 29 May. The model uses the first method pending review. | `month_end_contrast` |
| Art. 49(2), Regulations Arts. 12, 66 | The two rules preserve the respective deadline and revocation functions across all inputs. | `dates_binding`, `revoke_binding` |

Regulations Art. 66(2) lists two categories. The third follows Art. 26(1) of the [Supreme People’s Court provisions on administrative cases concerning trademark authorization and confirmation](https://www.court.gov.cn/xinshidai/xiangqing/282641.html) (2020 revision effective 2021-01-01). For the initial decision, timely filing and acceptance as proof of use require external assessment. Identity alone does not suffice.

Exclude the first day and use the corresponding day or month end. Check service, filing, holidays and excluded review periods under Art. 11 separately. Compare the adjusted evidence deadline and query date on one ordinal scale.

Assess each designated good in accepted cases with notice. Evaluate evidence of use in the three years before application externally. Missing and ineffective evidence both require checking just cause under Art. 67. See the [existing mapping](trademark-cancellation.md) for filing, finality, termination on publication and retroactive invalidity. Meeting this ground does not establish an actual decision, review, litigation outcome or registration bar.
