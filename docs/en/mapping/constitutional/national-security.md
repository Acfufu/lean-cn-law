---

## National Security Law · Protection and relief for those supporting or assisting national security work

[National Security Law of the PRC, Chapter VI and Article 84](https://www.hmo.gov.cn/2026/08/21/ARTIcuwazGbc8RA03iaXrFEu260821.shtml) (Presidential Order No. 29, adopted, promulgated and effective on 2015-07-01). Both paragraphs of Article 80 and Article 81 match the text in `lexifina/china-law@8cfb75cf` verbatim.
Module `CnLaw.Semantics.Constitutional.NationalSecurity.Assistance`, namespace `CnLaw.Semantics.NationalSecurity`. Facts about a single event may be established, negated or undetermined. Assess the nature of the conduct and its causal link to each danger or harm separately.

| Provision | Rule and boundary | Theorems |
| --- | --- | --- |
| Art. 80(1) | Qualifying conduct by a citizen or organization is protected even before danger or loss arises. | `protected_iff` |
| Art. 80(2), first sentence | Given qualifying assistance or support and a safe participant, danger to one close relative caused by that conduct suffices to request protection. Uncertainty about that danger or its cause can leave the result open. | `request_iff`, `relative_controls` |
| Same sentence | Requests may go to public security organs or state security organs. An unresolved condition is distinct from a failed condition. | `targets_iff` |
| Art. 81 | For a citizen or organization providing support or assistance, resulting property loss triggers compensation and resulting injury or death triggers pensions and preferential treatment, subject to applicable state rules. Neither applies under this article if the conduct does not qualify. | `compensation_iff`, `relief_iff`, `unrelated_excluded` |
| Art. 81, both clauses | For a qualifying actor and act, property loss and injury can trigger both branches. With death established and property loss uncertain, only compensation remains open. | `separate_branches` |
| Art. 80(2), first sentence | Pair each person's danger with its cause before considering alternatives. An incomplete inquiry with no positive match leaves the issue open. | `linked_iff`, `danger_review_iff` |
| Art. 80(2), second sentence | Separate unresolved scope from unresolved performance. Where the duty applies, check coordination with relevant departments, action and lawfulness together. | `joint_review_iff` |
| Art. 81 | Check causation for each loss separately. For a qualifying citizen without personal danger, injury or death, varying danger to relatives and property loss realizes all nine combinations of request and compensation status. | `loss_review_iff`, `independent_routes` |

Article 80(2) considers danger to individuals. The model neither infers a relationship between organizations and their personnel nor imports a definition of close relatives. Assess each named authority separately. The model reuses the registered category for public security organs and keeps state security organs distinct. When protective measures have been taken jointly with the relevant departments, unresolved lawfulness leaves performance open. Unlawful measures fail the test. Whether its duty applies in the case is an external finding. No prior request is assumed. Article 81 reuses the actor and conduct test from Article 80(1) without requiring a protection decision. Recipients, rates and cumulative payment depend on separate state rules. Review should address injured personnel when an organization assists. No statutory defect is asserted.

For example, a citizen assists and a close relative faces danger because of that assistance. The citizen may request protection. If property loss is established but causation remains open, compensation remains open. With injury and death ruled out, the personal benefit branch fails. An empty list excludes an outcome only after an exhaustive inquiry. This convention describes evidence supplied to the model.

The [NPC catalogue](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf) lists the 2015 law. Compare `conductProjection`, `petitionProjection`, `jointProjection` and `lossProjection` with S040 records i_94[0], i_95[0], i_95[1] and i_96[0] respectively. The last condition summarizes alternatives in the extraction. The model separates the remedies. Reproduce the text check and run the examples from the repository root.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_040 --articles 80 81 --file CnLaw/Semantics/Constitutional/NationalSecurity/Assistance.lean
lake env lean CnLaw/Semantics/Constitutional/NationalSecurity/Assistance.lean
```
