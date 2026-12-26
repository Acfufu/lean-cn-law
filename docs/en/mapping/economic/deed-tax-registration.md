## Deed tax accrual, registration checks and pre-registration refunds

[Deed Tax Law of the PRC](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193053/content.html) (adopted 2020-08-11, effective 2021-09-01, `cn_05_058`). Module and namespace `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration`.

| Article | Scope and result | Theorems |
| --- | --- | --- |
| [Art. 9](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L30) | Use the day of signing or receipt of an equivalent instrument. Conflicting dates trigger no priority rule. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.single_basis`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.shared_date`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.conflict_no_priority` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L59) | Both filing and payment must precede registration. Simultaneity fails. Missing timing evidence remains open. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.both_before`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.one_at_entry`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.missing_precision` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L92) | Checking the applicable payment or relief certificate or related information meets the verification duty. Refusal depends separately on noncompliance. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.checked_iff`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.refusal_iff` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L103) | Information checks can reveal underpayment and require refusal. A relief certificate check can leave compliance open. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.information_reveals_shortfall`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.relief_and_unresolved_compliance` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L142) | If the instrument never takes effect, is invalid, revoked or terminated before registration, tax paid may be claimed back. Processing requires an actual qualifying application. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.application_iff`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.processing_iff`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.termination_before_filing` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L160) | A later event falls outside this route. Unknown order stays unresolved. Without prior payment there is no tax to claim back here. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.registration_boundary`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.no_payment` |

Use one taxpayer and one ordinary land or building transfer. For Article 9, confirm the applicable instrument first. Leave both inputs empty if unresolved. `none` withholds a date conclusion. Conflicting records prompt further verification. Article 10 compares the later of filing and payment with registration on the same time scale. Leave the time unknown if the same date gives no reliable order. The original Article 11 check covers only the registry. Checking evidence alone establishes neither tax compliance nor satisfaction of other registration conditions.

For Article 12, verify the ground and its timing, the tax paid and actual application separately. Lawful processing does not establish disbursement. See parts IV and V of [MOF and STA Announcement No. 23 of 2021](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5202092/content.html). Special accrual dates, separate deadlines for transactions requiring no further registration and refunds after judicial reversal of title require separate checks. Examples are synthetic.

### Does a missing timestamp change the outcome?

[Official text, Articles 10–12](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/qs/202008/t454991.html). Each article has one paragraph. The six projections cover filing and payment, the three sentences on certificates, verification and refusal, and the two clauses on applying for a refund and handling the application.

Suppose 100 fen is due. The taxpayer files at time 7 and registration formalities start at 8. If 99 fen arrived at 7 and the final fen at 8, complete records show a shortfall before 8. If the last payment has no reliable time, the possible total ranges from 99 to 100. In a separate scenario, if the contract is terminated before registration and the only payments are 50 and 49 fen, the taxpayer can apply for 99 fen.

| Article | Boundary | Theorems |
| --- | --- | --- |
| [Art. 10](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L381) | Try each possible ordering of undated payments. Confirm sufficiency if all completions suffice. Reject it only if the ledger is complete and all fall short. Otherwise keep it open. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.payment_extremes`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.payment_open` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L411) | Both filing and sufficient payment must be timely. A known failure settles the result even if the other test is open. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.filing_and_payment` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L540) | Count only earlier payments. Exclude simultaneous and later payments. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.receipt_cutoff` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L434) | Start at zero and add each independently verified payment once, even when amounts match. The refund calculation uses the same rule. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.credited_rows` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L457) | Handling tax matters triggers the authority’s duty to issue a certificate. Verify checks of payment certificates, relief certificates or related information separately. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.certificate_and_check` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L464) | A confirmed shortfall or another confirmed payment failure requires refusal. Sufficient funds with other payment conditions unresolved leave refusal open. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.refusal_by_balance` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L503) | A positive total from complete records gives the exact claim when at least one statutory ground arose before registration. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.claim_exact` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L512) | A zero subtotal rules out payment only with complete records. A positive subtotal can establish eligibility and trigger processing on application even when the exact total remains unknown. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.incomplete_receipts`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.complete_receipts` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L547) | A confirmed payment of uncertain timing raises only the possible pre-registration sum. Its full value still counts toward the claim. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.undated_credit` |

Suppose the taxpayer files at 5 and makes two distinct payments of 50 fen at 6 and 7. With 100 fen due, complete records and formalities at 8, both filing and payment are timely. If all other payment conditions hold, Article 11 gives no ground for refusal. In a separate scenario, termination before registration allows a claim for 100 fen.

Verify that the credit time counts as the payment time. Use the confirmed amount due after relief. Count each verified credit once as of the relevant check. Missing rows have no assumed upper bound. Unknown orderings vary independently in this evidence model. The model grants no installment arrangement and leaves the effect of late payment to separate review. Exclude amounts already refunded from the refund records. Processing does not guarantee disbursement.

Run these commands at the repository root with dependencies built to check the examples and inspect the text mappings.

```sh
lake env lean CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_058 --articles 10 11 12 --file CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean
```
