## Criminal Law · How does custody before execution count toward a sentence?

Execution starts on March 6. Eight entries cover March 1–7, with a duplicate on March 2. March 1 was already credited and March 5 is marked as residential surveillance. March 6 is the first day of the sentence. Only March 2, 3 and 4 count as prior custody here. They convert to six days of public surveillance, or three days of criminal detention or fixed-term imprisonment.

Articles 41, 44 and 47 of the [Criminal Law](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) all count the sentence from the day execution of the judgment begins. The [model](../../../../CnLaw/Semantics/Criminal/Sentencing/CustodyCredit.lean) uses the text as amended on 29 December 2023 and checks the start date and conversion rate for each sanction. The extracted record for Article 47 lists the imposition of fixed-term imprisonment as a condition and rephrases the subject and action. The source quotation preserves the statute’s wording. The projection checks the extracted fields separately.

Module `CnLaw.Semantics.Criminal.Sentencing.CustodyCredit`, namespace `CnLaw.Semantics.CriminalCustodyCredit`.

| Provision | From the ledger to the result | Theorems |
| --- | --- | --- |
| Article 41 | Public surveillance. Each day in custody counts as two days. | `art41_source`, `art41_assessment` |
| Article 44 | Criminal detention. Each day in custody counts as one day. | `art44_source`, `art44_assessment` |
| Article 47 | Fixed-term imprisonment. Each day in custody counts as one day. | `art47_source`, `art47_assessment` |
| All three | Count distinct days before execution, excluding residential surveillance and days already credited. Counting qualifying dates after deduplication agrees with the set count. | `eligible_iff`, `eligible_nodup`, `eligible_count` |
| All three | Adding dates cannot increase the time remaining. Duplicates, reordering and excluded dates leave all three outputs unchanged. | `additional_dates`, `same_dates`, `excluded_date` |
| All three | Check both accounting identities, monotonicity, the thresholds for full credit and excess, zero inputs and a comparison across sanctions. | `conservation`, `remaining_antitone`, `thresholds`, `zero_custody`, `zero_term`, `worked_examples` |

### What happens if the credit exceeds the outstanding term?

Apply the smaller of the outstanding term and the converted days. Subtract the amount applied from the outstanding term to get the remainder, and from the converted days to get the excess. With the same ledger, five outstanding days of public surveillance yield five applied, zero remaining and one excess. Five outstanding days of criminal detention yield 3, 2, 0. Four outstanding days of fixed-term imprisonment yield 3, 1, 0. These examples test outstanding balances, not the statutory length of an original sentence.

The dates, start of execution, term in days, completeness of the ledger, legal classification and attribution of each date and prior credits require external verification. Conflicting records need separate review. Residential surveillance at a designated place is calculated separately under [Article 76 of the Criminal Procedure Law](https://wb.flk.npc.gov.cn/flfg/PDF/da00605597e54c3099cf628755a26e67.pdf#page=9). Excess triggers a check. The model does not decide credit in another case, compensation or a release date.
