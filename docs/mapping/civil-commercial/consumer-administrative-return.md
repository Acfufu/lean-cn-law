## 定作的耐用品经认定不合格，能否要求退货？

模块 CnLaw.Semantics.CivilCommercial.ConsumerProtection.AdministrativeReturn，命名空间 CnLaw.Semantics.ConsumerProtection.AdministrativeReturn

[《消费者权益保护法》](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_615af9ed6bcd4974bf853dd2e02bc663.html)（2013年10月25日第二次修正，2014年3月15日起施行）。限生活消费网购的同一件商品及其销售者。

| 情景 | 结论 | 证明 |
| --- | --- | --- |
| 第54条，消费者要求退货 | 有关行政部门依法认定不合格、认定覆盖该商品、消费者请求退货，三者齐备时经营者负责退货。任一否定则该条不触发，其余未明情形待核。仅有同型号认定，批次待查时不能径认覆盖 | `duty_exact`、`batch_decides` |
| 第23条第3款、第25条第1款第1项与第54条，定作且无额外承诺 | 联测单独核对商品为消费者定作且经营者未额外承诺无理由退货。瑕疵有争议，接受后六个月末日发现由经营者举证，次日发现不再按该款转移。两种情况下均可独立依第54条要求退货，只要该条条件齐备。定作排除无理由路径，不能据此套用第25条退款期限 | `custom_crossing` |
| 第25条第1款第1项、第3款，定作商品另有承诺 | 商品完好且通知及时，商家承诺七日无理由退货时，退货资格可成立。若退款期限依据待核或已排除，不按本款报出金额。确认适用且全款在末日次日到账时，到期缺口为实付价，核对时为零 | `promised_custom` |
| 第25条第3款，无理由退货成立且商品完好退回 | 按卖方收回商品次日起七日，分别计算到期和其后核对时的实付价缺口。末日截止后入账只减少后一个缺口。顺延不会增加到期缺口。资格或本款适用依据未确定成立、收货日不明或记录不全时不给金额。其余条件齐备且确认未退则两项均为全价 | `gaps_exact`、`gaps_none_iff`、`split_at_cutoff`、`extension_bound`、`records_distinct` |

[最高人民法院网络消费纠纷司法解释（一）第二条](https://www.court.gov.cn/zixun/xiangqing/348031.html)（2022年3月15日起施行）支持消费者就四项除外商品要求经营者兑现七日无理由退货承诺。`OnlineReturns.returnClaim` 把这类承诺也纳入退货资格。`gapsFen` 另以 `basis` 记录本次交易是否适用第25条第三款的七日退款期限，按商品范围、交易事实与承诺内容独立核实。单凭退货资格不能替代这一步。不给金额时，其他依据下的退款义务仍须另查。

按[《民法典》](https://fjca.miit.gov.cn/zwgk/zcwj/wjfb/art/2020/art_9f0ef44677164c5eb3a5585bf82a07cb.html)（2021年1月1日起施行）第200至204条通常口径，开始当天不计，按月无对应日取月末。2023年8月31日接受，无顺延时比较2024年2月29日与3月1日。举证按日比较，末日须确认未过适用截止时点。是否属于耐用品、是否有争议、休假日顺延天数和截止时点均须另核。

另一笔普通商品交易中，消费者第100日签收、第107日截止前通知，卖方第111日收回，第118日截止前退80元、第119日截止前退20元。实付100元，无顺延时到期欠20元，后来欠零；顺延一天则均为零。按分记账，提前退付计入，超额时缺口取零。只核对单件现金价款的有效入账，时点或记录不明传缺表。不推断瑕疵成立，不裁判第24条救济、第54条退款期限、运费或一次退清。

第23至25条、第43至45条和第54条共用[同一版本声明](../../../CnLaw/Semantics/CivilCommercial/ConsumerProtection/Editions.lean)。原先分别在 `ConsumerIntermediaries` 和 `ConsumerProtection.QualityRemedies` 中定义的 `Revision`、`edition`、`family` 已移至 `CnLaw.Semantics.ConsumerProtection.Editions`。原有规则函数和定理名称不变。
