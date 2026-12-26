## 国家赔偿金支付的七日与十五日能否互借，文书待核时能否收费？

模块 `CnLaw.Semantics.Constitutional.StateCompensation.Payment`，命名空间 `CnLaw.Semantics.StateCompensation.Payment`。

[《中华人民共和国国家赔偿法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c51fa794e71343f2b1ff9f42502df99a.html)第32、37、41条，cn_02_025，2012-10-26第二次修正，[本版自2013-01-01施行](https://www.audit.gov.cn/n7/n34/n58/c109673/content.html)。2026-12-26核对。

请求人持生效调解书申请支付其中确定的赔偿金。赔偿义务机关收件后第6日按预算管理权限向有关财政部门提出申请，财政部门从自己收件起第16日才支付。即便两段相加只有22日，财政支付仍超期。反过来，8日加14日则是赔偿义务机关迟延。前段止于提出支付申请，后段从财政部门收件起算。按预算管理权限向有关部门提出申请，且两段分别在第7日和第15日完成，两段均未超期。

| 条款 | 核查内容 | 定理或原文模型 |
|---|---|---|
| 第32条第1、2款 | 支付赔偿金是主要方式。返还或恢复只要有一种可行，就应适用实物救济。两种都可行时不代选，一种排除而另一种待查时保留判断。 | `remedy_cases` |
| 第37条第1、4款 | 赔偿费用列入各级财政预算，国务院规定预算和支付管理的具体办法。仅核对制度安排，不审核具体预算。 | `art37p1Rules`、`art37p4Rules` |
| 第37条第2款 | 逐份核对判决书、复议决定书、赔偿决定书或调解书。任一生效文书支持该笔金钱给付，即具备向赔偿义务机关申请的文书依据。仅判返还财产不够。空列表表示确定没有提交文书，种类不明用 `unclassified`。 | `instrument_cases`、`documents_suffice`、`documents_excluded` |
| 第37条第3款 | 义务机关7日、财政部门15日，均含末日。已完成与仍在办理分开。按时但送错部门也不合规。逾期且去向待查保留两项信息。 | `both_compliant`、`route_results`、`finance_results`、`pending_results`、`no_transfer`、`different_origins` |
| 第41条第1、2款 | 要求国家赔偿时，义务机关、复议机关、人民法院向请求人收费1分即触发禁费。取得的赔偿金免税。原文抽取的请求人是免税受益人。0分表示没有实际扣收。 | `fee_cases`、`tax_cases`、`independent_protections` |
| 第37条第2款与第41条 | 已提出请求时，法院收费不因凭据不足而消失。先报告费用或税款问题，再查文书，是工具的核查次序。取得赔偿金待核且收税1分时，法院收费1分即已违反禁费规定，未收费则待查税款。两项均为0分，且仅有一份支持该笔给付但生效待核的判决书时，继续核查文书。通过仅指这几项检查。 | `review_outcomes`、`charge_priority`、`review_passes`、`unresolved_review` |

第37条第3款的两条抽取记录之间省略了逗号。两个投影均按固定原文补回逗号，再分别按义务主体核对行为、前提和期限。第41条第1款的人民法院引用已登记的法院类型（peopleCourtType），不判断个案管辖。

**起算与证据边界**　模型输入是已核定的经过日数。法律写收到，[《国家赔偿费用管理条例》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_dc443a4355714b2c816981932dddd5a4.html)（国务院令第589号，2011-01-17公布施行）第8、10条写受理。第6、9条涉及补正，若受理晚1日，从受理算第7日对应收件起第8日。第7条另规定对不予受理有异议时自收到书面通知起10日内向上一级机关申请复核。模型比较起点，不裁定补正、复核、日历折算或具体请求权。第37条第3款前段抽取的行为字段省略预算管理权限，逐字引文保留，`route` 必须同时核对权限和去向。未触发某项保护不表示准许收费或征税。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_025 --articles 32 37 41 --file CnLaw/Semantics/Constitutional/StateCompensation/Payment.lean` 检查逐款映射。运行 `lake env lean CnLaw/Semantics/Constitutional/StateCompensation/Payment.lean` 复验定理和算例。
