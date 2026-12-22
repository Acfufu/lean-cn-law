## 商业银行分支机构从设立到迁址的审批与经营条件

模块 `CnLaw.Semantics.Economic.FinancialRegulation.BranchLicensing`，命名空间 `CnLaw.Semantics.CommercialBank.BranchLicensing`。

[《中华人民共和国商业银行法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html)（`cn_03_008`）于2015-08-29第二次修正，[修改决定](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=7111)自2015-10-01施行。2026-12-19检索全国人大网和政府网站，未检出2026-08-28后通过的新修订或废止决定。所引片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/商业银行法` 一致。市场监管总局网页第20、24条统领句末用半角冒号，镜像用全角冒号，两处辅引均止于冒号前。

| 条款项 | 核验条件和边界 | 定理 |
| --- | --- | --- |
| 19(1) | 境内外设立均查国务院银行业监督管理机构批准。只有境内且按行政区划设立才命中区划限制。 | `branch_district_test` |
| 19(2) | 各分支机构拨付总和不得超过总行资本金的60%。以分计，等于和少1分均合限，多1分超限。任一金额未知则待核。 | `branch_cap_exact`、`branch_cap_neighbors`、`branch_cap_missing` |
| 20(1)(5) | 申请人向监管机关提交的资料须涵盖营业场所、安全防范措施、与业务有关的其他设施。只缺一类即不齐，另两类齐备而第三类待核则未决。 | `branch_premises_criteria` |
| 21 | 设立批准触发监管机关发证义务。登记须凭该经营许可证向工商行政管理部门办理，随后领取营业执照。沿同一程序确认后步却否定前步时，三项输出均待核。 | `branch_license_stages`、`branch_license_conflict` |
| 22(1) | 全行统一核算、统一调度资金、分级管理须同时实行。统一调度资金不能代替分级管理。 | `branch_finance_criteria` |
| 23(1) | 监管机关公告设立的义务随批准触发。即使尚未登记，已批准且未公告时仍有公告待办。 | `branch_notice_pending`、`branch_notice_before_registration` |
| 23(2) | 无正当理由未开业从取得营业执照起算，超过6个月才触发吊销经营许可证并公告。开业后自行连续停业满6个月即触发，前项的理由条件不移用。 | `branch_unopened_limit`、`branch_suspension_limit`、`branch_six_month_neighbors`、`branch_unknown_clock` |
| 24(1)(3) | 总行或分支行所在地任一变更，商业银行即须经监管机关批准。两者均未变更只能排除本项。 | `branch_relocation_criteria` |
| 19–24 | 主体不符、适用性或材料一致性尚未确认时，个案输出均待核。 | `branch_unverified_scope` |

第19条按同一时点、已核定范围的总额交叉相乘。即使资本金为零，也只核算术上限。境外拨付是否计入、经营规模是否适配另核。第20条不核其他申请材料，第22条不核业务授权和责任，第24条不核其他变更事由。

第23条仅取分支机构。输入观察日相对依法核定的6个公历月届满日的日差，分别检验前1日、当日和后1日。模型不计算届满日。阶段不明则待核。日差未知时，已确认有正当理由未开业或已排除自行连续停业，仍能否定对应事由。只查当前阶段，不推断实际吊销、公告或历史责任。两种端点来自不同措辞，未据此主张法律缺陷。
