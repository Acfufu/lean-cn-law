## Can a loss from a separate incident establish civil liability for neglect in science outreach?

The [Law of the People’s Republic of China on Popularization of Science and Technology and Presidential Order No. 43](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202412/t20241226_192778.html) record the revision and promulgation on 2024-12-25. Article 60 made the law effective that day. Both articles match the pinned edition.

`cn_06_017` · Module `CnLaw.Semantics.Social.SciencePopularization.Liability` · Namespace `CnLaw.Semantics.SciencePopularization.Liability`

Suppose a public official violates the law twice. Neglect in outreach work causes neither injury nor property loss in the first incident. The second incident causes property loss but involves none of the three forms of misconduct. Each inquiry finds a separate basis for liability. No single incident supports both. If causation of property loss in the first incident remains unresolved, the joint result becomes undetermined. Confirming that causal link establishes both conditions in the first incident.

| Provision | What `review` checks for each incident | Proof |
| --- | --- | --- |
| 58(1) | A public official who abuses authority, neglects duties or engages in malpractice for personal gain in outreach work faces discipline according to law. The official receives the sanction. | `discipline_status` |
| 59(1), first clause | A violation of this law causing personal injury or property loss leads to civil liability according to law. | `civil_status` |
| 59(1), second clause | A violation of this law qualifying as a public order offense leads to public security administration penalties according to law. | `public_order_status` |
| 59(1), third clause | A violation of this law constituting a crime leads to criminal liability according to law. | `criminal_status` |
| 58 and 59 | `sameIncident` checks one or more routes. One row must establish all requested conditions. A definite exclusion in every row rules out a common ground. Other cases remain open. | `common_witness`, `excluded_in_each`, `pending_witness`, `discipline_and_civil`, `no_splicing` |

All three clauses share the opening requirement of a violation of this law. Only the first requires the specified harm. Status, work context, misconduct, violation, causation and external legal classifications require independent assessment. Missing or conflicting evidence stays unresolved. One negative defeats a conjunction and one positive suffices for a disjunction. An empty table contains no witness. The model leaves damages, disciplinary authority and whether sanctions may be combined to separate review.

Run these commands at the repository root to check both examples and preview text coverage. Formal verification requires NormVerify.

```sh
lake env lean CnLaw/Semantics/Social/SciencePopularization/Liability.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_06_017 --articles 58 59 --file CnLaw/Semantics/Social/SciencePopularization/Liability.lean
```
