---

## Food Safety Law · Can a seller wait for the producer to accept responsibility?

Articles 147 and 148 of the [Food Safety Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6bff4ef87291497fa72949e1fc88efb5.html), third amendment of 12 September 2025, effective 1 December 2025 under the [amending decision](https://wjw.yantai.gov.cn/art/2025/9/18/art_5683_2903928.html). Only this edition of `cn_04_052` is examined.
The [model](../../../../CnLaw/Semantics/Administrative/FoodSafety/ConsumerRecourse.lean) uses namespace `CnLaw.Semantics.Administrative.FoodSafety.ConsumerRecourse`.

A consumer suffers harm from food that fails to meet food safety standards and demands compensation from the seller. On receipt, the seller must pay first without deflecting the claim, even while responsibility remains disputed. Before payment the seller has no recourse under this paragraph. After payment, recourse remains unresolved until the producer’s responsibility is determined. A finding of producer responsibility supports recovery from the producer. The converse applies when the producer pays first.

| Provision | Testable boundary | Theorems |
|---|---|---|
| Art. 148 para. 1 | The right to claim against either party precedes receipt. Receipt, payment and the other party’s responsibility require separate findings. | `art148_request_before_allocation`, `art148_recourse_direction`, `art148_recourse_states` |
| Art. 148 para. 2 | The seller must act knowingly. A label or instruction defect excludes the additional award on that ground only if it neither affects safety nor misleads. This exclusion controls even with knowledge unresolved. | `art148_conduct_and_exception`, `art148_exception_priority`, `art148_pending_and_excluded` |
| Art. 148 para. 2 | Ten times CNY 100 meets the floor exactly. Three times CNY 333.33 needs one more fen, while CNY 333.34 yields CNY 1,000.02. A missing selected base never switches the election. Resolved inputs agree with FoodSafetyTenfold. | `art148_choice_thresholds`, `art148_resolved_agreement` |
| Art. 148 para. 2 | For either basis, an actual top-up yields the mapped CNY 1,000 award. The qualifying defect yields the mapped exclusion. Unresolved entitlement and an unknown selected base are separate evidence states. | `art148_mapped_outcomes` |
| Art. 147 | Breach and resulting harm determine liability. Exact funding of assessed debts leaves no shortfall. For an assessed civil debt including loss and the price-based award, a positive payment toward fines requires both a balance after civil payment and fines due. | `art147_liability_states`, `art147_shortfall`, `art147_confirmed_price_claim` |

Each query concerns one injury and one respondent. Consumer status, causation, conduct, knowledge, effects of defects and the eligible amounts require external findings. A demand alone creates no input debt for enforcement. Shared liability and ranking between administrative and criminal fines remain outside the calculation.

In `CnLawNational/N/Administrative/S052/Part003.lean`, `i_288` maps to damageRule and rankingRule, `i_289` to lossRule, receiptRule, sellerRule and producerRule, and `i_290` to additionalRule and defectRule in order. The extracted actor cannot narrow the first sentence of Article 147. The quotation and typed values preserve the additional nature of the award and both respondents in Article 148 paragraph 2. The structured fields do not independently encode these qualifications.

Run the static check from the repository root. Formal verification also requires the generated law module.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_052 --articles 147,148 --file CnLaw/Semantics/Administrative/FoodSafety/ConsumerRecourse.lean
```
