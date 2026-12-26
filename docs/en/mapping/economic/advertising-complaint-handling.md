## Is handling an advertising complaint on working day seven and giving notice on day eight timely?

Articles 53 and 72 of the [Advertising Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_5474cf75173c45d6a0379730fb4e8d97.html), cn_05_022. The [second amendment](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html) took effect upon promulgation on 2021-04-29, matching the fixed edition. Article 74 gives 2015-09-01 for the revised law. Checked on 2026-12-26.

For a complaint, both handling and notice must occur within seven working days. Notice on day eight misses that deadline. For a report alone, handling, notice and confidentiality still apply. The start clause mentions only complaints. The express wording yields `none`. A parallel reading counting from receipt of the report yields `some .negated` on the same dates. The interpretation remains open. Failure to investigate and deal with a reported illegal advertisement can still be assessed independently.

| Provision and record | Test | Proof |
| --- | --- | --- |
| 53(1) i_81[0–1], 53(3) i_83[0] | Any entity or individual can complain or report to market regulators and relevant departments. They must publish intake contacts. Telephone, mailbox and email are listed without deciding the required combination. Relevant departments owe confidentiality to both groups. Identity and compliance can remain unresolved. | `protection_and_channels`, `confidentiality_result` |
| 53(1) i_81[2] | Completion on day seven qualifies. A step still missing at the end of day seven fails. An unfinished step at the end of day six or missing evidence remains unresolved. One confirmed delay defeats overall timeliness. | `step_boundaries`, `complaint_result`, `complaint_on_time`, `missed_notice`, `report_readings` |
| 53(2) i_82[0–1] | Anyone may report unlawful failure to perform duties to the superior or supervisory authority. The receiving authority must handle the report lawfully and promptly notify the reporter of the result. Promptness is assessed separately. | `review_route` |
| 72(1) i_114[0] | Monitoring, a complaint or a report suffices for the source. Check illegality, failure by the market regulator to investigate and act lawfully, and individual responsibility as supervisor or directly responsible person. | `omission_result`, `omission_iff`, `no_source`, `report_without_clock` |
| 72(2) i_115[0] | Neglect, abuse of power or malpractice for personal gain triggers discipline for staff of the market regulator or relevant departments responsible for advertising administration. | `staff_result`, `staff_iff` |
| 72(3) i_116[0] | Match a criminal finding to the same person and conduct under either preceding paragraph. Prior discipline is unnecessary. | `criminal_result`, `criminal_iff`, `unmatched_crime` |

### Two questions for a report alone

The model uses `Clock` to select a reading and `Evidence` to record what is known about each step. Under the express reading, `none` means the paragraph gives no explicit starting point for a report alone. Under the parallel reading, if completion of both steps is unknown, the result is `some .undetermined`.

Article 72(1) separately addresses discipline. Suppose a report is the only source. The conditions are met if the advertisement is unlawful, the market regulator failed to investigate and act as required, and the individual is directly responsible. Leaving only illegality unresolved makes the result unresolved. Confirmed compliance by the regulator defeats this ground for discipline.

### Reproduction and limits

Run `lake env lean CnLaw/Semantics/Economic/Advertising/ComplaintHandling.lean` from the repository root to check the examples in `CnLaw.Semantics.Economic.Advertising.ComplaintHandling`. Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_022 --articles 53,72` to compare all nine records across six paragraphs.

Check one receipt at a time. For a mixed submission, the complaint component can follow the complaint path. Supply externally calculated working-day counts, including any calendar and counting conventions. `done 0` allows completion before counting begins. Delay alone does not establish official misconduct. Criminal findings are external. The model selects no disciplinary measure, criminal sentence or deadline under other rules.
