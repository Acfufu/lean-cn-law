---

## Who must protect a reporter when inspection staff allegedly disclose a trade secret?

Module `CnLaw.Semantics.Economic.ImportExportInspection.Confidentiality`, namespace `CnLaw.Semantics.Economic.ImportExportInspection.Confidentiality`.

Articles 10, 31 and 35 of the [PRC Law on Import and Export Commodity Inspection](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_c7eb1ede24c3424795bbcf3c7e6bb60a.html) (cn_05_008) follow the [fifth amendment](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html), effective 29 April 2021. Article 39 gives the original commencement date of 1 August 1989.

An inspection agency collects inspection information and supplies it to relevant parties promptly. A company reports that a staff member disclosed its trade secret. The receiving authority handles the report promptly and lawfully within its assigned responsibilities but fails to protect the reporter's identity. That failure can be established while disclosure remains under investigation. If the staff member is later found to have disclosed a known trade secret in violation of this Law, administrative discipline follows. If unlawful proceeds amount to one fen, that one fen is subject to confiscation. Criminality requires a separate finding.

| Provision | Test and result | Theorems |
| --- | --- | --- |
| Article 10(1) | For the national inspection department and inspection agencies, full performance requires timely collection, timely supply and a relevant recipient. The model applies promptness to both acts. Timing depends on the case. | `performance_status`, `performance_iff`, `information_edges` |
| Article 10(2) | Staff of either body owe confidentiality for trade secrets known to them in the performance of inspection duties. The duty can precede disclosure. | `secrecy_status`, `secrecy_iff` |
| Article 31, sentence 1 | Any organization or individual may complain or report. Assess the allegation against either body or its staff. An alleged legal or disciplinary violation suffices. Personal loss is unnecessary. | `reporting_status`, `reporting_iff`, `report_edges` |
| Article 31, sentence 2 | Receipt of either covered submission triggers two checks. A positive gap means failure to act lawfully and promptly according to assigned responsibilities, or failure to keep the complainant or reporter confidential, respectively. After receipt, uncertain compliance with confidentiality leaves that gap unresolved. | `receipt_gaps`, `pending_gaps`, `independent_protection` |
| Article 35, first part | Check staff status, trade secret, knowledge, disclosure and violation of this Law for the same person and information. Article 10's duty context is used to assess secrecy without adding a condition to Article 35. | `discipline_status`, `discipline_iff`, `duty_and_liability`, `reported_but_unverified` |
| Article 35, confiscation | Once unlawful disclosure is established, zero proceeds exclude confiscation. Uncertain existence leaves it open. Confirmed but unvalued proceeds require confiscation with no figure yet. A known positive amount is returned in full in fen. | `confiscation_iff`, `amount_iff`, `assessed_status`, `pending_proceeds`, `zero_and_one` |
| Article 35, final part | Criminal liability requires the same unlawful disclosure and a separate finding of criminality, regardless of proceeds. | `prosecution_iff`, `prosecution_pending` |

For Article 10, a refuted requirement rules out the corresponding conclusion. Otherwise, any unresolved requirement leaves it open. For example, when staff status, trade secrecy and knowledge are established, the duty tracks whether the person was performing inspection duties. Under Article 31, for a listed target, an unresolved allegation of illegality and no allegation of misconduct leave scope open. An allegation of misconduct alone suffices even if the allegation of illegality is uncertain.

Article 35 conditions confiscation on the existence of unlawful proceeds. The three input states track available evidence and valuation. Zero fen means confirmed absence of proceeds. Facts can be confirmed, refuted or unresolved. Trade secrecy, illegality, criminality, attribution and valuation require external findings. A missing figure can also reflect uncertainty about the legal basis. The model leaves the disciplinary measure, sentence, valuation of noncash gains and other remedies open.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_008 --articles 10 31 35` to compare the pinned text and six records, then `lake env lean CnLaw/Semantics/Economic/ImportExportInspection/Confidentiality.lean` to check the proofs.
