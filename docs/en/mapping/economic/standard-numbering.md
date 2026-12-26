## What number can be revoked if an enterprise or association never assigned one?

Module `CnLaw.Semantics.Economic.MarketDuties.StandardNumbering`, namespace `CnLaw.Semantics.MarketDuties.StandardNumbering`.

The [Standardization Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_d7040b9f1d0f4980a0e55089a57bf37d.html) (`cn_05_007`) was revised on 2017-11-04 and the revised text took effect on 2018-01-01 under Article 45. Both single paragraphs were checked against articles 024 and 042 in `corpus/national/cn_05_007/articles`.

| Provision | Test and limits | Proofs |
| --- | --- | --- |
| Article 24, both sentences | Standards must be numbered under rules formulated and published by the State Council department in charge of standardization. Both an absent number and a nonconforming number breach this duty. Compliance under review stays unresolved. | `breach_classification` |
| Article 42, first clause | Establish externally that the association or enterprise and its group or enterprise standard fall within scope. An initial breach requires the standardization authority to order correction within a time limit. This records the original duty without requiring a repeat order. | `order_and_publication` |
| Article 42, second clause | The last permitted instant is inclusive. Only a continuing breach strictly past a valid deadline triggers both revocation by the standardization authority at provincial level or above and publication on the public service platform for standards information. A disproved prerequisite rules out escalation. Otherwise missing evidence keeps the result open. | `deadline_boundary`, `order_evidence`, `target_status`, `escalation_iff`, `missing_object_iff`, `never_numbered`, `follow_up_partition` |

A confirmed absence of a valid order rules out overdue status. Uncertain validity or timing leaves that status open. Timely correction still rules out both later measures even if the order remains under review.

An enterprise standard remains unnumbered at time 11 after a deadline of 10. Both measures are triggered by the text, yet there is no number to revoke. Assigning a nonconforming number supplies an object. A proven continuing breach with uncertain number existence leaves the object unresolved. Whether publication can proceed alone remains open. The model infers no repeal of the standard. Order validity, time computation, late cure, recurrence and other remedies require separate review.

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_007 --articles 24 42` to inspect the three records. Run `lake env lean CnLaw/Semantics/Economic/MarketDuties/StandardNumbering.lean` to check the proofs and examples.
