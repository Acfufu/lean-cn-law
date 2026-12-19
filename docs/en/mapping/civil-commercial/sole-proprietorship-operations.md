## Operating a sole proprietorship and protecting employees

Module `CnLaw.Semantics.CivilCommercial.SoleProprietorship.Operations`, namespace `CnLaw.Semantics.SoleProprietorship.Operations`. [Lean source](../../../../CnLaw/Semantics/CivilCommercial/SoleProprietorship/Operations.lean).

The [PRC Law on Individual Proprietorship Enterprises](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_519614134f3c4afa9d7cd373b5491fdb.html) (`cn_03_014`) was adopted on 1999-08-30 and took effect on 2000-01-01. The [2026-08-28 catalogue](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists the original enactment. The [2026-11-06 decision](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) does not amend it. No subsequent amendment or repeal was found through 2026-12-18.

The quoted passages match the market regulator’s text and the pinned mirror `lexifina/china-law@8cfb75cf/法律/个人独资企业法`. Article 21 reads “会计帐簿” in both. The [Ministry of Justice text](https://xzfy.moj.gov.cn/c/2021-01-06/487712.shtml) uses “会计账簿”. Both refer to accounting books.

| Article and paragraph | What changes the result? | Theorems |
|---|---|---|
| 13 §2 | The prohibition applies to an investor trading in the enterprise’s name before collecting its licence. An unconfirmed investor role leaves the result open. | `investor_prelicence_iff` · `prelicence_actor_unconfirmed` |
| 14 §1 | Either the investor or the investor’s authorized agent must apply to the registry at the branch location and collect the licence. Without a confirmed capacity, performance remains open. | `branch_steps_iff` · `branch_applicant_unconfirmed` |
| 14 §2 | Registration details must go to the parent enterprise’s registry after approval. Without confirmed approval, filing compliance remains open. | `branch_filing_sequence` · `branch_filing_without_approval` |
| 14 §3 | The establishing enterprise bears the branch’s civil liability. Filing with the wrong registry does not displace this attribution once the relationship and liability are established. | `branch_bearer_basis` · `branch_misdirected_filing` |
| 21 | Both lawful books and accounting are required. The result is open exactly when evidence is unresolved on at least one and negative on neither. | `proprietor_accounts_complete` · `proprietor_accounts_pending` |
| 22 | Once hiring is confirmed, check a lawful employment contract, workplace safety, timely pay and full pay together. Otherwise performance remains open. | `proprietor_employee_complete` · `proprietor_hiring_unconfirmed` |
| 22 | Even with contract and safety requirements met, late payment or a shortfall defeats full compliance. | `proprietor_pay_deficiency` |
| 23 | Employee status and payment do not affect the participation finding. For a confirmed employee, either negative finding defeats the combined check. Two positive findings satisfy it. All remaining cases stay open. | `proprietor_insurance_participation` · `proprietor_insurance_confirmed_both` · `proprietor_insurance_complete` · `proprietor_insurance_scope` |
| 22–23 | Even with Article 22 satisfied and the enterprise enrolled, known nonpayment defeats the combined check while unknown payment leaves it open. | `proprietor_payroll_without_contribution` |
| 24 | Applying for a loan and acquiring land use rights each depend only on their own legal conditions, regardless of the sources for other rights. Other rights also require support in a law or administrative regulation. With conditions met, unresolved statutory support and no regulatory support leave the other right open. | `proprietor_named_rights_independent` · `proprietor_other_right_basis` · `proprietor_rights_pending_source` |

Each check concerns one enterprise and the relevant branch or employee. Record conflicting evidence on a fact as unresolved. A failed joint check does not establish a penalty. Payroll dates and amounts, contribution rules and eligibility conditions come from outside the model. Loan approval and actual title are outside scope.

Article 13 paragraph 2 concerns collection of the enterprise licence, distinct from branch registration. The model does not determine the formation date or repeat the management rules in Articles 19 and 20. No competing interpretation or legislative defect is asserted.
