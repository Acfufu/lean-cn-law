## 证券经纪业务中的客户委托、交易禁令与记录保存

模块 `CnLaw.Semantics.Economic.SecuritiesBrokerage.ClientOrders`，命名空间 `CnLaw.Semantics.SecuritiesBrokerage.ClientOrders`。

[《中华人民共和国证券法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html)（`cn_03_013`）于 2019-12-28 修订公布，2020-03-01 施行。2026-12-19 核对北京市政府标注有效的全文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。检索未见 2026-08-28 后通过的修废决定。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 131(1) | 客户交易结算资金已存商业银行，但未以客户名义单独立户，仍不满足要求。 | `broker_custody_joint_test` |
| 132(1) | 证券公司办理经纪业务时，分开核查是否置备统一委托书供使用，以及是否因其他委托方式须作记录。未置备也可能同时负有记录义务。 | `broker_intake_scope` |
| 132(2) | 客户证券买卖委托记录须保存在证券公司。地点待核不影响保存义务。 | `broker_record_location` |
| 133(1) | 限成交报告。证券公司接受委托后，未成交不触发按规定制作并交付报告单的义务，成交待核则触发与否待定。 | `broker_report_after_fill` |
| 134(2) | 核查证券公司是否允许他人以本公司名义参与，以及允许的方式是否为直接参与集中交易。两者均成立才命中，无须已经成交。 | `broker_name_direct_access` |
| 135(1) | 证券公司承诺客户证券买卖收益或承诺赔偿损失，任一即命中禁令。只查明一项未承诺，另一项待核，结论仍待核。 | `broker_promise_either` |
| 136(2) | 证券公司从业人员私下接洽但未接受客户买卖证券委托，未命中该禁令。私下接受即命中，不以成交为条件。 | `broker_employee_private_order` |
| 137(2) | 仅核委托记录的保存安排。“不得少于”包含本数。按安排覆盖的完整公历年数比较，19 年不足，20、21 年达下限，期限缺失待核。 | `broker_record_floor`, `broker_term_missing`, `broker_retention_neighbors` |
| 132(1–2), 133(1), 137(2) | 同一笔已受托业务采用其他委托方式，未成交，安排保存 19 年。须作记录并保存，无成交报告义务，期限不足。单改成交事实只改变报告义务。 | `broker_order_outside_scope`, `broker_order_unknown_term`, `broker_fill_changes_report_only` |

各判断分别输入主体和场景是否适用。不符或未核时，该判断返回待核。证据冲突须在输入时将相应事实标为待核。合取或析取中，其他已核事实仍可能单独决定结果。只核表列义务与禁令，不计算届满日，不据此准许销毁、判定责任或认定法律缺陷。
