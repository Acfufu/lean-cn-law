## Invitations, prevention, reporting and records in people's mediation

Module `CnLaw.Semantics.Procedural.PeopleMediation.RiskResponse`, namespace `CnLaw.Semantics.Procedural.PeopleMediation.RiskResponse`.

The [People's Mediation Law](https://fgw.sh.gov.cn/ys-gjmy-1.2.3.2.5-h5/20240314/f25a0ec5dab049308e6fbd1ea066478e.html) (`cn_09_009`) was adopted and promulgated on 2010-08-28 and took effect on 2011-01-01. The text published by the Shanghai Development and Reform Commission and the paragraph locations in Procedural.S009 were checked on 2026-12-21. The model uses the 2010 edition in `mediationFamily`.

A mediator promptly contacts an unrelated body, then reports to the local police too late. If the duty arose and these were the only reports, it was unmet. If there may be further reports, the result remains open. Timeliness and the proper recipient must coincide in a single report.

| Provision | Rule and boundary | Theorems |
| --- | --- | --- |
| Art. 20(1) | In a two-party dispute, inviting a person from a relevant social organization requires a mediation need and prior consent from both parties. Affiliation and the organization's relevance are checked independently. Other invitation grounds are outside scope. | `invitation_iff` |
| Art. 25 | A mediator who detects possible escalation must take targeted precautions. A risk of a public security or criminal case triggers reporting. Where escalation is possible and both case risks are ruled out, only prevention is required. | `risk_duties_iff` |
| Art. 25 | Check each report for timeliness and delivery to local police or another relevant department. One qualifying report suffices even in a partial list. A partial list of deficient reports cannot establish nonperformance. | `reporting_evidence_iff`, `separate_reports` |
| Art. 25 | Check omissions separately. Each requires a duty and evidence of a failure to act. Taking precautions does not discharge the reporting duty. | `omissions_iff` |
| Art. 27 | Check whether the mediator made the work record and whether the committee filed both the registration and the work record. If registration is filed but the work record is confirmed missing from the file and its creation remains uncertain, the outputs are undetermined and negative respectively. | `record_stages` |

Mediation must already have begun. Assess risks, the suitability of precautions, recipients and timeliness externally at a point when timeliness can be evaluated. An empty complete list means no report was made. An empty partial list means evidence is missing. The model sets no fixed deadline and does not assess the whole archive, agreements, other materials or liability.

Filing an authentic work record establishes its creation. If other evidence rules out creation, both conflicting facts remain unresolved. A confirmed failure to file the registration still rules out complete filing of the pair.
