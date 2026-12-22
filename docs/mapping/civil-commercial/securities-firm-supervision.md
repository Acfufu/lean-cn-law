## 证券公司整改后，何时必须解除限制？

模块 `CnLaw.Semantics.CivilCommercial.Securities.FirmSupervision`，命名空间 `CnLaw.Semantics.Securities.FirmSupervision`。

[《中华人民共和国证券法》](https://www.csrc.gov.cn/qinghai/c105502/c7422317/7422317/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf#page=28)（`cn_03_013`）于 2019-12-28 修订公布，2020-03-01 施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?body=&navbarId=3&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效。2026-12-19 检索全国人大网和政府网站，未检出 2026-08-28 后通过的修废决定。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

监管机构指国务院证券监督管理机构。每次只查同一公司、同一事项。下表中，主体不符、场景未确认或证据矛盾时，个案结论待核。其余条件按成立、否定、待核区分。必要条件有一项明确为否即不满足，任选条件有一项成立就足够。否定仅限所查要件，不推论免责。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 137(1) | 建立制度后，仍须确保客户能查本人账户信息、委托记录、交易记录，以及与接受服务或购买产品有关的其他重要信息。服务和产品分别检查，确认某类无适用信息才可按该类满足处理。 | `broker_query_complete`、`broker_query_gap`、`broker_unverified_scope` |
| 138(2) | 公司、主要股东、实际控制人任一身份成立，向监管机构报送或提供的资料都须真实、准确、完整。其余两项成立而准确性未核，结论待核。 | `broker_submission_roles` |
| 139(1) 首句 | 监管机构认为必要时，可委托会计师事务所或资产评估机构对财务状况、内部控制状况或资产价值进行审计或评估。逐个受托对象、逐事项判断，不认定执业资质或实际委托。 | `broker_commission_scope` |
| 140(2) | 公司整改后应向监管机构交报告。已交时，报告义务曾触发，未交状态为否。尚未验收时，即使报告已交，解除义务仍未触发。 | `broker_report_status`、`broker_filing_before_acceptance` |
| 140(2) | 对前款已采取的有关限制措施，监管机构验收完毕且治理结构、合规管理、风险控制指标全部合规才应解除。任一项不合规均不足。 | `broker_lift_trigger`、`broker_lift_blocked` |
| 140(2) | 义务触发后，从验收完毕起至实际解除，将“三日内”理解为包含第 3 日，计入 0、2、3 日及时，4 日逾期。义务未确认、未解除、时序冲突或计日未核均不判及时性。 | `broker_lift_clock`、`broker_lift_missing`、`broker_lift_days` |
| 141(1) | 证券公司股东虚假出资或抽逃出资，监管机构应责令限期改正，并可责令转让所持公司股权。两项触发条件相同，只有前者是义务。 | `broker_capital_orders` |
| 142(1) | 董事、监事或高级管理人员失职，致使公司存在重大违法违规行为或重大风险，监管机构可责令公司更换。仅有风险不足以认定因果。已否定失职却肯定失职致害时待核。 | `broker_replacement_roles`、`broker_replacement_conflict` |

主体身份、信息重要性、监管必要性、合规评价、因果和重大性均由外部核定。日数采用已核定的法定计入日数，同日为 0，不推算日历和顺延。第 140 条第 1 款措施范围由外部确认，第 141 条第 2 款限制股东权利另查。上述证明不判定具体处分，也未据此认定立法缺陷。
