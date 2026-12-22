## 价格法第3、12条　解除限价后，报价还受什么约束？

模块 CnLaw.Semantics.Economic.Price.PriceExecution，命名空间 CnLaw.Semantics.PriceExecution

[形式化模型](../../../CnLaw/Semantics/Economic/Price/PriceExecution.lean) · [市场监管总局公布的《中华人民共和国价格法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/jls/art/2023/art_3da9131ab041449d9af2af886ee33766.html)（1997 年 12 月 29 日通过，1998 年 5 月 1 日施行，`cn_05_030`）

假设同一商品每单位的政府指导价允许报 90 至 110 分，最高限价为 100 分，冻结决定要求维持 101 分。经营者报 100 分，恰好符合限价，却偏离冻结价。只解除限价仍有偏离。只解除冻结后，这笔报价满足另外两项要求。数字均为假设。

| 核验问题 | 定理 |
|---|---|
| 第3条第4、5款。按具体文件把基准价和浮动幅度换算成含端点区间。单一政府定价用相同上下界表示 | `within_band_iff`、`fixed_price_iff` |
| 第12条结合第20条。中央部门、省级部门和市县政府各按对应路径核验。列举权限与其余合法适用条件均成立才确认适用，任一被否定即排除该路径，其余情形待核 | `listed_basis_established_iff`、`listed_basis_negated_iff`、`listed_basis_undetermined_iff` |
| 第12条结合第20条。复用既有定价权限模型。走市县政府这一路径，要确认偏离还需核明省级授权、目录范围、其他合法适用条件与越界事实 | `city_county_basis_iff`、`city_departure_iff`、`departure_iff` |
| 第12条。逐项核对本交易现时适用性。已确认的一项偏离足以确定结果。仅在待核项越界且没有确定偏离时，结果待核 | `non_execution_iff`、`clear_iff`、`pending_iff`、`uncertain_freeze` |
| 第12条结合第30至32条。分别解除冻结、限价或两者，核对剩余金额条件 | `cap_after_thaw`、`freeze_after_cap_lifted`、`both_lifted` |
| 三项同时适用时，冻结价须落在指导价区间内且不超过限价才存在可行报价。解冻后只需区间下界不超过上界和限价 | `feasible_with_freeze`、`incompatible_orders`、`feasible_after_thaw` |

第30条的规定限价和第31条的冻结价格只取上述具体形式。是否已依法采取、地域与商品是否覆盖、后令是否替代前令、是否已解除，均须另核。第32条要求在相应情形消除后及时解除，未给出统一天数。仅知应当解除时，不能据此填入已解除。若三项确实同时适用且限价低于冻结价，任何报价都会偏离至少一项。这是对假设决定的相容性检查，不能据此认定立法瑕疵、拒绝执行权或处罚责任。模型不判断申报、备案等非金额义务。
