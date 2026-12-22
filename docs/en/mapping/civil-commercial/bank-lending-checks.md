## Commercial bank lending, related parties and liability at maturity

Module `CnLaw.Semantics.CivilCommercial.CommercialBank.LendingChecks`, namespace `CnLaw.Semantics.CommercialBank.LendingChecks`.

The [Commercial Bank Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html) (`cn_03_008`) was amended for the second time and promulgated on 2015-08-29. The [amendment](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=7111) took effect on 2015-10-01. Quotations checked on 2026-12-19 match the pinned mirror `lexifina/china-law@8cfb75cf/法律/商业银行法`. A search for amendments after 2026-08-28 found no newly adopted revision. The [State Council report on financial work](https://dfjrjgj.hlj.gov.cn/hljjrjd/c113136/202611/c00_31991899.shtml) describes revision as ongoing.

Assess one commercial bank and one loan or set of demands at a time. Each fact is established, negated or undetermined. Unresolved conflicting evidence leaves that fact undetermined. One failed requirement defeats a conjunction and one confirmed alternative suffices for a disjunction. These checks do not approve loans, invalidate contracts or quantify liability.

| Provision | Scope of the test | Proof |
| --- | --- | --- |
| 35(2) | Both separation of review from approval and tiered approval are required. Tiered approval alone is insufficient. | `bank_approval_controls` |
| 36(1–2) | Security is generally required. The exception needs bank review, assessment and confirmation of both good credit and ability to repay. Missing evidence on the last point leaves the exception open if all others hold. | `bank_security_exception_tests` |
| 37(1) | Check type, purpose, amount, rate, repayment period, method and breach liability. Even with all seven, omission of a term both parties deem necessary defeats completeness. | `bank_loan_terms_complete` |
| 37(1) | Check written form and one specified additional term separately. A written contract may still lack that required term. | `bank_contract_gap_tests` |
| 40(1) | Credit loans to related parties are barred. Equal terms on secured loans do not trigger the preference bar. Better terms do. | `bank_related_bar_tests` |
| 36(2), 40(1) | Even when the security exception applies, the related party credit bar stands. The secured alternative turns on preferential treatment. | `bank_exception_with_credit_bar` |
| 41(1) | A bank may refuse either forced lending or forced provision of security by any entity or individual. One established demand suffices. Actual refusal is separate. | `bank_forced_demand_tests` |
| 42(1) | Timely repayment requires both principal and interest. Principal alone is insufficient. | `bank_timely_components` |
| 42(3) | Contractual liability under this paragraph requires a credit loan due and unpaid. Secured loans are assessed separately. | `bank_credit_liability_tests` |
| 42(1,3) | Late interest defeats timely payment. If nonpayment of the matured credit loan remains unresolved, paragraph 3 remains undetermined. | `bank_interest_gap_pending_default` |

Related party status is assessed externally under Article 40(2). When classification as credit or secured is unresolved, both routes are barred if related status and preferential secured terms are established. Compare equivalent loans to other borrowers. Without comparable evidence the preference remains open. Partial payment requires separate assessment. Borrower and collateral review, recovery on secured loans and deadlines for disposal of acquired property are outside scope.
