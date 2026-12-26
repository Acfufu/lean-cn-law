## Must case handlers report an internal inquiry before a disciplinary finding?

Yes. Once an inquiry by procuratorate staff about the case is established, case handlers must make a full and truthful record and report it. Suppose the record is complete and accurate. Missing evidence of a report leaves performance unresolved. Proof that nobody reported establishes a deficiency. Neither finding establishes misconduct by the person who made the inquiry.

[Organic Law of the People's Procuratorates of the People's Republic of China, Articles 47 and 48](https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml) (`cn_02_004`, revised 26 October 2018, effective 1 January 2019 under Article 53). The [Lean module](../../../../CnLaw/Semantics/Constitutional/Procuratorate/Safeguards.lean) and namespace are `CnLaw.Semantics.Constitutional.Procuratorate.Safeguards`.

| Provision and record | Test | Theorems |
| --- | --- | --- |
| 47(1) i_66[0] | The prohibition covers any entity or individual asking a procurator to go beyond statutory duties, even if the procurator declines. | `demand_limits` |
| 47(2) i_67[0] | Intervention in judicial activity or interference in a specific case by leading officials or others within scope, or an internal inquiry, suffices. Completeness, truthfulness and reporting are cumulative. One confirmed omission suffices for deficiency. | `reporting_scope`, `fulfillment_iff`, `deficiency_iff` |
| Same clause | Separate exclusion, unresolved scope and unresolved performance after the duty arises. | `unresolved_paths`, `pending_report` |
| 47(2) i_67[1] | Read within the same incident, a legal or disciplinary violation triggers accountability by the relevant authorities according to gravity. | `severity_scope` |
| 48(1) i_68[0] | Check necessary safety measures even without obstruction. | `protection_independent` |
| 48(1) i_68[1] | Require obstruction, lawful exercise of powers and unlawful conduct, including crime. A disciplinary finding leaves unresolved illegality open. Confirmed absence of illegality excludes this route. | `obstruction_scope`, `discipline_only` |
| 48 and 47(2) | Once Article 48 liability conditions hold, only the intervention, interference or inquiry test remains for Article 47 accountability for that same act. | `overlap_reduction` |

Call `review.expected f e` once per act. The function `f` assigns established, negated or undetermined to each `Criterion`. The file evidence `e` covers the record and report. Actor qualifications, the open class of officials and others, statutory duties, lawful exercise, misconduct and necessary measures require external assessment. Concurrent triggers determine neither the sanction nor its severity, multiplicity or review procedure.

Suppose an internal inquiry constitutes a disciplinary violation and obstructs the lawful exercise of the procuratorate’s powers. Article 47(2) accountability conditions are met. Article 48 liability remains unresolved until unlawfulness is assessed. Ruling out unlawfulness excludes only the Article 48 route. In the same example, a confirmed inaccurate record establishes deficient performance even while reporting remains unverified.

The five projections use exact excerpts. Article 47(2) keeps both extracted conditions in source order and evaluates alternatives disjunctively. Article 48 checks the extracted actor separately while preserving the original quotation. Run these preliminary checks from the repository root. Formal completeness requires NormVerify.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_004 --articles 47,48 --file CnLaw/Semantics/Constitutional/Procuratorate/Safeguards.lean
lake env lean CnLaw/Semantics/Constitutional/Procuratorate/Safeguards.lean
```
