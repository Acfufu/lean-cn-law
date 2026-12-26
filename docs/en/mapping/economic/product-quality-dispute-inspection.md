## Can a party sue directly over product quality, and who may commission an inspection?

Module `CnLaw.Semantics.Economic.ProductQuality.DisputeInspection`, namespace `CnLaw.Semantics.Economic.ProductQuality.DisputeInspection`.

The [PRC Product Quality Law](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_cc0398e33f8d4e4fb591940fde346cea.html) (cn_05_013) took effect on 1993-09-01 under Article 74. The [third amendment](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/7106187/index.html) took effect on promulgation on 2018-12-29. The comparison with the pinned text on 2026-12-26 uses that edition. Each article below has one paragraph.

Suppose negotiations fail and a valid arbitration agreement covers the dispute. The lab has the required facilities and ability, passed assessment by a department authorized by the provincial market regulator, and faces no special rule. A party can apply for arbitration. The arbitral institution handling the dispute may choose to commission a relevant inspection. An invalid agreement opens the direct suit route. If formation is known but validity remains unresolved, both routes remain pending.

| Article | Rule and projection | Theorems |
| --- | --- | --- |
| 47 | Parties may negotiate or mediate. Unwillingness or failure plus a valid agreement among all parties supports arbitration. Reading the final clause independently, absence or invalidity supports direct suit without first proving failed talks. The three conditions in record 69 attach to separate clauses. Its abbreviated agreement refers to all parties. | `voluntary_options`, `arbitration_tests`, `suit_tests`, `exclusive_forums`, `no_agreement_no_wait` |
| 19 | Record 31 first requires testing conditions and capacity plus prior successful assessment by a provincial or higher government market regulator or its authorized department. The second sentence concerns labs subject to special provisions of laws or administrative regulations. Those provisions control when applicable. Uncertain applicability suspends the qualification decision. | `ordinary_tests`, `special_priority` |
| 48 | Record 70 checks the power of an arbitral institution or people's court to commission an Article 19 lab to inspect relevant product quality. Filing alone establishes neither acceptance nor mandatory commissioning. The prospective path assumes lawful handling by the chosen forum and combines entry, relevance and eligibility. | `commission_tests`, `path_tests`, `delegate_and_agreement` |

Only these statutory routes are tested. Agreement validity for this dispute, special provisions and their application are external findings. Jurisdiction, actual acceptance, inspection results and damages are outside scope. A failed requirement defeats a conjunction and a confirmed alternative satisfies a disjunction. Otherwise insufficient evidence stays unresolved.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_013 --articles 19 47 48` to inspect the four records and `lake env lean CnLaw/Semantics/Economic/ProductQuality/DisputeInspection.lean` to check the proofs.
