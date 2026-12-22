## 工会经费只有部分金额存在异议，支付令应核对多少？

模块 `CnLaw.Semantics.Social.TradeUnions.UndisputedFunds`，命名空间 `CnLaw.Semantics.TradeUnions.UndisputedFunds`。

[工会法司法解释](https://www.court.gov.cn/zixun/xiangqing/282621.html)第3至5条，法释〔2003〕11号，法释〔2020〕17号修正并重新公布，语料版本2020年12月29日，修正文本自2021年1月1日起施行。原文引用第43条。[2021年修正的工会法](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/8296810/index.html)自2022年1月1日起施行，支付令规定见第44条。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 3 | 本条申请由被申请人所在地基层法院管辖。 | `jurisdiction_iff` |
| 4 | 受理后须先征询意见。已征询且仅对金额有异议时，核算同一笔申请的无异议部分。发令额与争议额之和等于总额。 | `consultation`、`remainder_iff`、`partial_order_iff` |
| 第4条边界 | 未确认已征询、金额缺失、争议额为零或不小于总额时，不输出部分异议路径的正数金额。余一分仍可核算。 | `no_bypass`、`missing_amount`、`invalid_or_empty`、`one_fen_left` |
| 5 | 上级工会申请支付令或起诉要求企业、事业单位拨缴经费，法院应受理。基层工会要求参加时可准许其作为共同申请人或共同原告参加。 | `participation_iff` |
| 法源定位 | 逐条核实。 | `provision_locations` |

同笔金额按分可分，异议额以外均无争议。未输出金额不能推定不应发令。旧条号与个案适用另核，不把第5条扩展到社会组织。
