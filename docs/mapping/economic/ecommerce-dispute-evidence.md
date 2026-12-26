## 电子商务争议中谁应协助，资料缺失何时产生责任

模块 CnLaw.Semantics.Economic.ECommerce.DisputeResolution，命名空间 CnLaw.Semantics.Economic.ECommerce.DisputeEvidence

[《中华人民共和国电子商务法》](https://www.samr.gov.cn/wljys/gzzd/art/2023/art_3e75434c954b4cb9bd14867dacff26d1.html)（`cn_05_052`，2018-08-31 通过，2019-01-01 施行）。以适用本法的同一争议和受核电子商务经营者为单位。

| 条款 | 判断和边界 | 定理 |
| --- | --- | --- |
| 第61条第1款 | 消费者在平台购买商品或接受服务，与平台内经营者发生争议，平台经营者即应积极协助消费者维护合法权益。仅接受服务也可触发，无需等待进入处理阶段。 | `assistance_yes`、`assistance_no`、`different_triggers` |
| 第62条第1款第一句 | 电子商务争议处理中，电子商务经营者应提供原始合同和交易记录。核对履行时任缺一类即不完整。非消费者交易也可触发。 | `production_exact`、`incomplete_yes`、`incomplete_no`、`different_triggers` |
| 第62条第1款第二句 | 经营者丢失、伪造、篡改、销毁、隐匿或拒绝提供前述资料，致使人民法院、仲裁机构或有关机关无法查明事实，才据此承担相应法律责任。缺件本身不足，行为可早于处理。 | `liability_yes`、`liability_no`、`refusal_stage`、`missing_is_insufficient`、`no_splicing` |

模型将第一句的争议处理语境沿用到第二句。例如，已确认拒绝提供交易记录导致仲裁机构无法查明事实，但争议是否进入处理阶段仍待核，本条责任也待核。每件候选固定资料、行为和机构，不能拿其他事件的因果关系补足本件。候选集须完整，空表表示已排除全部事件。证据不足时保留待核候选。任一成立即足，全部排除才否定该事件集合，否则待核。有关机关的资格、因果事实及责任种类和程度留待个案认定。

争议处理已经开始，若交易记录已提供、原始合同是否提供仍待核，未完整提供的判断也待核。第62条中的人民法院沿用[《中华人民共和国宪法》第128条](https://www.mod.gov.cn/gfbw/fgwx/flfg/4807615_11.html)的机关类别。该类别不能确定具体法院的管辖权。仲裁机构和有关机关分别核实。
