## 证券登记结算机构的设立、运营与解散

[《中华人民共和国证券法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)（`cn_03_013`）于 2019-12-28 修订公布，2020-03-01 施行。2026-12-19 核对商务部法规库的现行有效文本，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。检索全国人大网和政府网站，未见 2026-08-28 后通过新的修改决定。

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesSettlement.SettlementInstitutions`，命名空间 `CnLaw.Semantics.SecuritiesSettlement.SettlementInstitutions`。

每次核同一事项。设立综合判断、文件和解散检查均先核主体与材料一致性，未确认则待核。场所规则只判断证券的交易范围及相应义务或委托依据。资格、审批和履行事实由外部核实。下表不判断法人资格、合同效力、解散完成或处罚。

| 条款项 | 规则与边界 | 定理 |
|---|---|---|
| 145.2 | 拟设证券登记结算机构即使具备全部条件，仍须国务院证券监督管理机构批准。批准待核且条件齐备，综合判断待核。 | `settlement_formation_verdict` |
| 146.1.1–3 | 自有资金不少于人民币二亿元，含本数。以分计，19,999,999,999 不足，20,000,000,000 和 20,000,000,001 达标。必需场所、设施和监管机构规定的其他条件均须满足。金额未知时，任一其他条件明确不具备则条件不齐，否则待核。 | `settlement_capital_test`、`settlement_capital_neighbors`、`settlement_missing_funds` |
| 148.1 | “和”列举场所，结合第150条第1款的“或者”，证券在证券交易所或国务院批准的其他全国性证券交易场所任一类交易，登记结算即须全国集中统一运营。 | `settlement_venue_union` |
| 148.2 | 两类交易都排除时，可委托证券登记结算机构，也可委托依法从事相应业务的其他机构。后一资格未明只影响后一途径。场所范围待核时，不能直接援用本款。 | `settlement_outside_routes` |
| 149.1 | 仅核首句。机构须依法制定章程和业务规则，两者均须经国务院证券监督管理机构批准。只有章程获批，业务规则确定未获批，整体不满足。 | `settlement_document_checks` |
| 150.1 | 全部存管义务与集中运营要求同时触发。即使只在一类场所交易，部分存管仍有缺口，不能援用第148条第2款委托。已全部存管时缺口消失，义务仍在。 | `settlement_custody_alignment`、`settlement_one_market` |
| 156.1 | 机构申请解散须经国务院证券监督管理机构批准。已申请但批准待核，要求成立、缺口待核。否认申请却确认该申请获批，两项均待核。 | `settlement_exit_review` |
