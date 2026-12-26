---

## 食品安全法 · 经营者能等生产者认责后再赔吗？

[《中华人民共和国食品安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6bff4ef87291497fa72949e1fc88efb5.html)第147、148条，2025年9月12日第三次修正，依[修改决定](https://wjw.yantai.gov.cn/art/2025/9/18/art_5683_2903928.html)自2025年12月1日起施行。仅核本版（`cn_04_052`）。
[模型](../../../CnLaw/Semantics/Administrative/FoodSafety/ConsumerRecourse.lean)的命名空间为 `CnLaw.Semantics.Administrative.FoodSafety.ConsumerRecourse`。

消费者因不符合食品安全标准的食品受损，向经营者提出本款赔偿要求。经营者收到要求，即使生产者责任还没查清，也须先行赔付，不得推诿。尚未赔偿时，经营者没有本款追偿权。已赔后，如果生产者责任仍待查，追偿权也待定。认定属于生产者责任后，经营者有权向其追偿。反向追偿同理。

| 条款 | 可复核的判断 | 定理 |
|---|---|---|
| 第148条第1款 | 向任一方请求的权利与该方收到请求后的义务分开。收件、付款与对方归责分别取证。 | `art148_request_before_allocation`、`art148_recourse_direction`、`art148_recourse_states` |
| 第148条第2款 | 经营须明知。标签或说明书瑕疵须同时不影响安全且不会误导，才排除该事由的增加赔偿。例外成立时即便明知待定也排除。 | `art148_conduct_and_exception`、`art148_exception_priority`、`art148_pending_and_excluded` |
| 第148条第2款 | 价款100元乘十正好达标。损失333.33元乘三须补1分，333.34元乘三得1000.02元。缺所选基数时不改选。事实核清后与原 FoodSafetyTenfold 金额一致。 | `art148_choice_thresholds`、`art148_resolved_agreement` |
| 第148条第2款 | 两种基数下，实际补足后的结果均与原文登记的千元给付一致，符合但书的瑕疵对应排除结果。权利待核和所选基数缺失分别表示两种证据状态。 | `art148_mapped_outcomes` |
| 第147条 | 违法与因果损害共同决定本条责任。对生产经营者已确定的债务，财产恰足时没有短缺。若民赔已确定包括损失和价款路径增加额，付清民赔后有余额且有罚款或罚金才有公法款项可付。 | `art147_liability_states`、`art147_shortfall`、`art147_confirmed_price_claim` |

每次只核同一损害和一个被请求方。消费者身份、因果关系、行为归属、明知、瑕疵影响及计价范围交由审理者认定。索赔金额不自动成为执行债权。模型不分配共同责任份额，也不规定罚款和罚金之间的顺位。

按 `CnLawNational/N/Administrative/S052/Part003.lean` 顺序，`i_288` 两条对应 damageRule、rankingRule，`i_289` 四条对应 lossRule、receiptRule、sellerRule、producerRule，`i_290` 两条对应 additionalRule、defectRule。第147条首句原文未明列主体，抽取主体不能限制原句。第148条第二款“除要求赔偿损失外，还可以向生产者或者经营者”由原句和类型值保留，结构化字段未独立表达这一层。不可据此声称抽取已无遗漏。

在仓库根目录复现静态诊断，正式结论另需生成并核验单法叶。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_052 --articles 147,148 --file CnLaw/Semantics/Administrative/FoodSafety/ConsumerRecourse.lean
```
