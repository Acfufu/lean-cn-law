## 监管机构要求报送资料后，何时可以罚款？

模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.ReportingEnforcement`，命名空间 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.ReportingEnforcement`。

[《中华人民共和国银行业监督管理法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=12539)（`cn_05_035`，2006-10-31 修正，[2007-01-01 施行](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202612/t20261223_5012445.html)）。逐项核对同一监管机构、银行业金融机构和报送事项。先核主体和权限。第50、51条所涉在境内设立的政策性银行、金融资产管理公司、外资及中外合资银行业金融机构、外国银行业金融机构分支如有法律、行政法规特别规定，优先适用，分别核定两条一般规则是否仍适用。排除一般规则不判断特别规定下的结果。

| 条款 | 适用条件与边界 | 定理 |
| --- | --- | --- |
| 第33条第1款 | 银行业监督管理机构因履职需要有权按规定要求报送资产负债表、利润表、其他财务会计报表、统计报表、经营管理资料或注册会计师出具的审计报告。出具人资格待核只影响审计报告路径。 | `request_bounds`, `audit_contrast` |
| 第47条第1款前段 | 依法提出具体要求或另有独立报送依据，且未按规定提供报表、报告等文件资料，银行业监督管理机构应责令改正。仅有要求权不足以证明已提出要求，资料不限于第33条列举。 | `correction_bounds`, `audit_contrast` |
| 第47条第1款后段 | 已责令且逾期未改才触发罚款。以外核的最后允许时点为零，严格大于零才逾期。其余条件具备时期限不明则待核，按期改正排除罚款。通常罚幅为10万至30万元，含两端，各向外一分均排除。 | `fine_bounds`, `amount_bounds`, `deadline_contrast`, `penalty_agrees` |

本专题核对触发条件和拟处罚款金额，不选择具体数额。迟改不回填为按期改正。第46条虚假或隐瞒重要事实、减免处罚和其他程序另核。

第33条适用时，将资料类别和出具资格的核验结果交给已有的报送权限模型。未按规定报送、经责令后逾期未改这两项事实均已查明时，责令改正的要求和罚款区间与已有两阶段模型一致。期限待核本身不能证明已经逾期。
