## Budget revenue collection, disbursement and treasury refunds

Module `CnLaw.Semantics.Economic.Budget.TreasuryExecution`, namespace `CnLaw.Semantics.Budget.TreasuryExecution`.

The [Budget Law of the People’s Republic of China](https://sjj.beijing.gov.cn/zwxx/zcwj/xflfg/202611/t20261103_4930559.html) (cn_05_019) was amended for the second time, promulgated and effective on 2018-12-29. On 2026-12-19 the cited passages in the Beijing Municipal Audit Bureau text matched the pinned mirror (`lexifina/china-law@8cfb75cf/法律/预算法`). Searches of NPC and government sites found no amendment, revision or repeal adopted after 2026-08-28.

| Provision | Test and limits | Theorems |
| --- | --- | --- |
| 55(1) | A collecting authority or unit must collect revenue due lawfully, on time and in full. A confirmed shortfall fails this test even if timing is unknown. | `budget_collection_test` |
| 56(2) | For a finance department opening an account for specified dedicated funds, express statutory provision or State Council approval suffices as a basis. Compliance with State Council rules remains necessary. An unconfirmed actor leaves the assessment open. | `budget_account_basis`, `budget_account_actor` |
| 57(1) | Disbursement by the finance department must comply with statutes, administrative regulations and rules of the State Council’s finance department and be timely and in full. Proper collection cannot cure late release. | `budget_disbursement_test`, `budget_late_release` |
| 59(4) | For any department, unit or individual, lack of consent from the same-level finance department and absence of both statutory and administrative regulatory exceptions establish lack of control over deposited funds. An exception alone grants no authority. | `treasury_control_denial` |
| 60(1) | Deposit and a refund requirement under a statute, administrative regulation or State Council decision establish the first sentence’s objective grounds. The finance department or its authorized institution handles the refund. A decision alone does not supply consent or an exception under Article 59. | `treasury_refund_basis`, `treasury_refund_handler`, `treasury_decision_alone` |
| 60(1) | A matter assigned to fiscal expenditure breaches this prohibition when actually processed as a treasury refund. In a synthetic record, a State Council refund requirement leaves that breach intact and the handler’s duty unresolved. | `treasury_expense_substitution`, `treasury_refund_overlap` |
| 63(1) | A department or unit breaches the prohibition by withholding or using budget revenue due for remittance. Proper collection does not preclude later use. | `treasury_remittance_breach`, `treasury_collection_before_remittance` |

Each check concerns one transaction. Facts may be established, negated or undetermined. An ineligible or unconfirmed actor leaves that actor’s performance or duty unresolved. Timeliness, full payment, scope of authorization and applicability of legal grounds require external evidence. Conflicting evidence about a single fact is entered as undetermined.

Article 60 returns separate findings on the handler’s duty to refund promptly and breach of the expenditure prohibition. For a confirmed handler, negated objective grounds mean no duty under the first sentence. Established grounds trigger a definite duty only when treatment as fiscal expenditure is ruled out. Other cases remain open. The objective grounds can be queried separately. The overlapping premises test conflicting inputs and do not establish a real conflict of norms.

Article 97 of the [Regulations for Implementation of the Budget Law](https://he.mof.gov.cn/zhengcefagui/202009/t20200930_3598650.htm) sets 2020-10-01 as the effective date. Only Article 52(1) is used to identify the account opener. Ministry of Finance clearance under Article 52(2), lawful deposits into special accounts under Articles 55 and 56 and refund approval procedures under Article 68 require separate review. Actual approval, timeliness of a refund, changes in spending purpose and liability fall outside these checks.
