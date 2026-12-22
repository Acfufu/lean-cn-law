## 商业银行贷款审查、关系人限制与到期责任

模块 `CnLaw.Semantics.CivilCommercial.CommercialBank.LendingChecks`，命名空间 `CnLaw.Semantics.CommercialBank.LendingChecks`。

[《中华人民共和国商业银行法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html)（`cn_03_008`）于2015-08-29第二次修正并公布，[修改决定](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=7111)自2015-10-01施行。2026-12-19核对所引文字，与固定镜像 `lexifina/china-law@8cfb75cf/法律/商业银行法` 一致。检索2026-08-28以后的修改决定，未见新版通过。[国务院金融工作报告](https://dfjrjgj.hlj.gov.cn/hljjrjd/c113136/202611/c00_31991899.shtml)将修订列为推进中的工作。

同一商业银行、同一笔贷款或同一组要求分别取证。事实分成立、否定、未定。证据冲突未解时该项填未定。必要条件有一项明确不成立即可否定合取，备选条件有一项成立即可肯定析取。仅判断表中问题，不据此批准贷款、认定合同无效或计算责任。

| 条款 | 核验边界 | 证明 |
| --- | --- | --- |
| 35(2) | 审贷分离和分级审批须同时实行。只有分级审批，仍缺审贷分离。 | `bank_approval_controls` |
| 36(1–2) | 借款人原则上须提供担保。银行审查、评估并确认资信良好且确能偿还才符合免担保例外。其余成立而偿还确认未明时待核。 | `bank_security_exception_tests` |
| 37(1) | 逐项检查种类、用途、金额、利率、还款期限、还款方式、违约责任。七项齐备但双方认为必要的事项有遗漏，内容仍不全。 | `bank_loan_terms_complete` |
| 37(1) | 另查书面形式及指定的一项额外约定。书面合同不能弥补该必要事项的遗漏。 | `bank_contract_gap_tests` |
| 40(1) | 禁止向关系人发放信用贷款。关系人担保贷款条件相同不触及优待禁令，更优则触及。 | `bank_related_bar_tests` |
| 36(2), 40(1) | 即使免担保条件全部满足，关系人信用贷款仍受禁。担保方案是否受禁则取决于是否优待。 | `bank_exception_with_credit_bar` |
| 41(1) | 任何单位或个人强令放贷或提供担保，银行均可拒绝相应强令。一项已证实即足，不推断实际拒绝。 | `bank_forced_demand_tests` |
| 42(1) | 按期归还要求本金、利息均按期支付。仅付本金不足。 | `bank_timely_components` |
| 42(3) | 信用贷款到期不归还才触发本款按约承担责任的要求。担保贷款另查。 | `bank_credit_liability_tests` |
| 42(1,3) | 利息未按期付可否定本息按期归还。到期信用贷款整体是否未还仍待核时，第三款结果未定。 | `bank_interest_gap_pending_default` |

关系人身份依第40条第2款外部核定。同一笔贷款在信用与担保两类之间待定时，若担保方案也更优，两类均受禁的结论还须关系人身份成立。比较对象须为其他借款人同类贷款，缺少可比证据时优待与否待核。部分清偿是否构成到期不归还另核。未建模借款人情况和担保物审查、担保贷款追偿或取得财产后的处分期限。
