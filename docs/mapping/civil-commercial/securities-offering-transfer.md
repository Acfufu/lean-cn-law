## 股票代销失败后还要备案吗？证券交付后能否转让？

模块 `CnLaw.Semantics.CivilCommercial.Securities.OfferingAndTransfer`，命名空间 `CnLaw.Semantics.Securities.OfferingAndTransfer`。

[《中华人民共和国证券法》](https://scjgj.beijing.gov.cn/cxfw/flfgcxfw/qyjgl/202006/t20200621_1929571.html)（编号 `cn_03_013`）于2019-12-28修订公布，2020-03-01施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)列为现行有效。2026-12-19检索未见2026-08-28后通过的修废决定。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

| 条款 | 核验问题和边界 | 定理 |
| --- | --- | --- |
| 32 | 溢价发行时，发行人和承销证券公司须共同协商确定发行价。确认一方缺席即可识别缺项。另一方参与、一方待核时仍待核。 | `premium_pricing_omission` |
| 33 | 代销期满，向投资者售出的股数不足拟公开发行股数的70%才落入本条失败原因。每拟发100股，售69股触发，70、71股均不触发。缺数、总量为零或销量超过同口径总量时数量判断待核。 | `placement_ratio_exact`、`agency_failure_test`、`agency_missing_counts`、`agency_seventy_neighbors` |
| 33 | 发行失败后，发行人向认购人按发行价返还但未加算银行同期存款利息，仍有欠付。利率、期间和两部分实际给付另核。 | `failed_issue_refund_balance` |
| 34 | 公开发行股票，代销或包销期满，发行人均须在规定期限内向国务院证券监督管理机构备案。代销失败也须备案。是否按期报送另查，期限未过且尚未报送时保留待核。 | `underwriting_filing_both`、`underwriting_method_pending`、`unsuccessful_still_files` |
| 35第1、2款 | 依法发行与交付缺一不可。未交付且发行合法性不明时，必要条件不满足，第二款的非法发行禁因仍待核。 | `sale_issuance_delivery` |
| 36第1款 | 已依法发行并交付，仍受公司法或其他法律的适用限售期约束。明确无该限制却称在该限期内，退回复核。 | `statutory_lockup_test`、`delivery_does_not_lift_lockup` |
| 37第1、2款 | 分别检查公开发行的场所要求和非公开发行的转让许可。公开路径须在依法设立的交易所上市交易，非公开路径在交易所转让无此上市要求。其他全国性场所均须经国务院批准。按国务院规定设立的区域性股权市场只列于非公开路径。 | `venue_unknown_kind`、`exchange_listing_split`、`national_venue_approval`、`regional_equity_market_split` |

各项按同一发行或同一拟议交易取证。第9条的公开发行分类沿用既有研究，作为外部事实输入。第33条用股数交叉相乘，超额配售须先核实可比口径。排除这一失败原因不能推定成功。第34条的方式待核指尚未确认属于任一明列方式，模型不设固定备案天数。

第36条逐项查法律依据与时点，未处理第2款。第37条逐次查所选场所，类别未明时场所条件待核。否定只针对所查路径，不能单凭场所判断认定交易有效、无效或免责。该版缺少唯一已审定的原文快照，13个模型的独立机器对照及法学复核尚待开展，未据此认定法律缺陷。
