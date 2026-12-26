## Urban maintenance tax when accrual dates or withholding records are missing

[Official text in Chinese](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193055/content.html) · version effective 2021-09-01 · `cn_05_057`

Module and namespace are both `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence`.

Where both underlying taxes apply, one proven mismatch defeats the combined check even if dates for the other tax are missing. The positive tests now also cover incomplete records. Separate tests distinguish unresolved status from exclusion for taxpayers, relief measures and withholding. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTiming.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 1](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L15) | Excluding taxpayer status requires ruling out domestic payment of both VAT and consumption tax. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.taxpayer_negated_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L19) | A proven lack of need or coverage rules out authority under this provision. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.discretion_negated_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L24) | A reporting gap is excluded exactly when no measure was issued or reporting is confirmed. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.reporting_gap_negated_iff` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L29) | The two accruals must share a known time and joint payment must be verified. Two missing times do not establish a match. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.timing_established_iff` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L36) | Failure requires a known unequal pair of times or proven lack of joint payment. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.timing_negated_iff` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L42) | Both tax pairs need their own matching accrual time and joint payment. Times may differ across pairs. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.paired_established_iff` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L50) | A mismatch or separate payment on either side defeats the combined test, including when the other record is incomplete. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.paired_negated_iff` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L58) | With both payments open, supplying unequal VAT and corresponding local accruals alone changes the joint check from unresolved to failed. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.partial_dates_reveal_failure` |
| [Art. 8](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L67) | Both underlying duties must be ruled out to exclude agent status. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.agent_negated_iff` |
| [Art. 8](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L71) | The VAT gap requires a verified VAT duty and proven failure to withhold the corresponding local tax jointly. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_gap_established_iff` |
| [Art. 8](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L76) | The VAT gap is excluded by no VAT duty or verified joint withholding on the VAT side. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_gap_negated_iff` |
| [Art. 8](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L81) | No consumption tax duty or verified joint withholding for that tax rules out this gap independently of VAT. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.consumption_gap_negated_iff` |

Article 1 covers domestic payment status only. Article 3 exclusions require separate review. Check policy need, coverage, State Council action and filing with the NPC Standing Committee externally. Article 7 assumes ordinary taxable payments. Verify joint payment at the same place within the same payment period under item V of [STA Announcement No. 26 of 2021](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194992/content.html). The special VAT credit rule is outside scope. Assess each withholding gap once the underlying tax has been withheld and local tax is subject to withholding. Leave premature performance evidence open.

### Does VAT withholding also require withholding urban maintenance and construction tax?

For the [2020-08-11 edition](https://liaoning.chinatax.gov.cn/art/2020/8/11/art_5869_3435.html), reuse the paragraph 1 projections for Articles 3, 7 and 8 in UrbanMaintenanceTaxRates and MaintenanceTaxTiming. No separate extraction of the announcement is claimed. Under items III, V and VIII of [STA Announcement No. 26 of 2021](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194992/content.html), effective 2021-09-01, exclude the special VAT credit filing route. For VAT withheld on services, labour or intangibles sold into China by overseas entities or individuals, the agent can qualify while this amount falls outside the charge.

Run `paymentGap.expected` and `eventGap.expected` separately for each underlying tax. Supply the source and remaining charge conditions including relief. The former checks ordinary payments including prepayments and supplementary payments against an externally verified first day and elapsed days to the last day. Joint handling needs separate evidence even on the same date. The latter takes duty, actual withholding and joint withholding for that tax. No event excludes only a gap in an event to date. Future compliance and sanctions remain open. Missing proof uses `none` or `.undetermined`. A negative gap alone cannot establish payment.

| Provision | Check | Theorem |
| --- | --- | --- |
| [Art. 3(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L157) | A charge requires a taxable domestic source and all other conditions. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.chargeable_iff` |
| [Art. 3(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L163) | Imports and specified overseas sales exclude both gaps regardless of other evidence. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.excluded_gaps` |
| [Art. 7(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L171) | Once chargeable, mismatched accruals, different places, separate handling or either date outside the period proves a gap. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.payment_gap_iff` |
| [Art. 7(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L181) | With other checks satisfied both payments must fall within the inclusive window. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.window_clear_iff` |
| [Art. 8(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L190) | A gap requires chargeability, duty for this tax, actual withholding of that tax and failure to withhold the local tax jointly. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.event_gap_iff` |
| [Art. 8(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L197) | With VAT agent status established, a qualifying overseas supply, an unknown source and a taxable domestic source yield three distinct results. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_agent_without_local_gap` |
| [Art. 8(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L206) | Exclusion, another failed charge condition, no duty, no event or joint withholding each rules out this event gap. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.event_gap_excluded_iff` |
| [Art. 7(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L215) | A missing period leaves the result open unless a different place already proves failure. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.payment_pending_or_wrong_place` |
| [Art. 7(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L223) | Joint payment on the last day passes. One day later both payments fall outside. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.last_day_and_next` |
| [Art. 7(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L244) | No charge or fully compliant accrual and payment evidence excludes a gap. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.payment_gap_excluded_iff` |
| [Art. 7(1)](../../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L254) | With an unknown source and a one-day window, complete performance excludes a gap while separate handling leaves it open. | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.unknown_source_payment` |

Reproduce from the repository root after building dependencies. The anonymous example changes only joint handling on day 10 of days 10–15.

When joint handling is unknown, a principal tax payment on day 9 or a local tax payment on day 16 falls outside days 10–15. If one date is missing and the other is in range, the gap remains unresolved with the other checks satisfied.

Assume the local tax is due, both liabilities arose together, and joint handling at the same place is established. With the underlying tax paid on day 10, local payment on day 15 rules out a gap, day 16 proves one, and a missing date leaves it open. With the underlying payment date missing, local payment on day 15 leaves the result open while day 16 still proves a gap. Each date is checked against the period independently of the evidence of joint handling.

```sh
lake env lean CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean
```
