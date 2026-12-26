## Does signing an arbitration agreement remove a foreign state's jurisdictional immunity when a Chinese court reviews its validity?

Module `CnLaw.Semantics.Constitutional.Immunity.SubjectMatter`, namespace `CnLaw.Semantics.Constitutional.Immunity.SubjectMatter`.

The [Foreign State Immunity Law of the People's Republic of China](https://www.mfa.gov.cn/web/wjb_673085/zfxxgk_674865/zcfg/fl/202309/t20230901_11137076.shtml) was adopted on 1 September 2023 and took effect on 1 January 2024. [This module](../../../../CnLaw/Semantics/Constitutional/Immunity/SubjectMatter.lean) tests the exceptions to jurisdictional immunity in Articles 7, 8 and 10–12 separately. See the [consent and territorial tort model](foreign-state-immunity-jurisdiction-consent.md) for Articles 3–6 and 9.

### What does the written instrument establish?

Assume that a Chinese court must review the validity of the arbitration agreement. The counterparty in each row is an organization or individual of another state, including China.

| Facts for the same claim | Commercial route under Article 12 | Investment route | Does this article remove jurisdictional immunity? |
| --- | --- | --- | --- |
| The parties signed a commercial arbitration agreement. The dispute has yet to be submitted under it. There is no investment dispute. | No | No | No |
| The same facts, except that submission remains unverified. | Open | No | Open |
| Commercial submission did not occur. The dispute is also an investment dispute covered by the foreign state's written consent to arbitration. | No | Yes | Yes |

The commercial route applies the definition in Article 7(2). An arbitration agreement cannot turn an exercise of sovereign authority into commercial activity. On the investment route, an international investment treaty is one possible form of written consent.

| Article 12 question | What to check | Proof |
| --- | --- | --- |
| Which arbitration route applies? | The commercial dispute must arise from the activity and have been submitted to arbitration under a written agreement. The investment route requires the foreign state's written consent to arbitrate this particular investment dispute. Check the counterparty on each route. | `arbitration_routes_exact` |
| Does the matter fall within items 1–4? | The court must review the validity of the arbitration agreement, recognition and enforcement of an award, setting an award aside, or another matter that legislation assigns to Chinese courts for arbitral review. The parties' agreement alone cannot satisfy item 4. | `review_iff` |
| When does Article 12 remove jurisdictional immunity? | At least one arbitration route must hold and a statutory matter must require judicial review. Article 12 does not apply if both routes fail or the review requirement fails. | `arbitration_iff` |
| Can the two routes yield different results? | In examples involving recognition and enforcement of an award, each route can hold alone. The investment route can succeed even if the commercial dispute has yet to be submitted under the agreement. | `separate_arbitration_routes` |

Article 12 deals with jurisdictional immunity. Recognition and enforcement of the award require a separate decision. For measures of constraint against specific assets, check Articles 13–15 and the [state property model](../../../../CnLaw/Semantics/Constitutional/Immunity/StateProperty.lean).

### Which facts change the outcome?

| Provision | Question and limits | Proofs |
| --- | --- | --- |
| Article 7(2) | Exclude exercises of sovereign power. Check transactions in goods or services, investment, lending and other acts of a commercial nature. The court must weigh both nature and purpose. The model supplies no weights. Considering both factors does not by itself establish commercial character. | `commercial_iff`, `considerations_iff` |
| Article 7(1) | The suit must arise from the same commercial activity with an organization or individual of another state. Occurrence in China satisfies the territorial link. Activity confined to another country must have a direct effect in China. This territorial test does not carry over to Article 12. | `transaction_iff` |
| Article 8 | The claim must arise from an individual labour or services contract performed wholly or partly in China. Check specific sovereign functions, protected status, the nationality and residence combination, and any contrary agreement between the states. One confirmed exclusion defeats this route even if another remains open. | `worker_iff`, `nationality_iff`, `exclusions_iff`, `work_iff`, `separate_agreement_blocks` |
| Article 10 | The proceedings must concern the state's corresponding interest or obligation. Item 1 concerns immovable property in China. Item 2 covers gifts, legacies, succession and absence of an heir for movable or immovable property. Item 3 concerns administration of trusts or bankruptcy estates and liquidation of legal persons or unincorporated organizations. | `property_iff`, `legacy_suffices` |
| Article 11 | Both routes require protection under Chinese law. The first concerns ownership of the state's intellectual property and related interests. The second requires infringement by that state in China. Either route can hold alone. | `intellectual_routes_exact`, `intellectual_iff`, `different_intellectual_routes` |

Article 8(2) lists diplomatic agents, consular officers, staff of representative offices in China of international organizations enjoying immunity, and others with the relevant immunity. Item 3 requires nationality of the foreign state at filing and no habitual residence in China. Habitual residence in China excludes item 3. The other three items still need checking. The parties to an agreement under item 4 are the foreign state and China.

### Limits of the evidence

Each assessment concerns a single foreign state and claim before a Chinese court. The state's identity, evidence, legal classifications and other applicable provisions require separate examination. A negative result defeats only the route tested. One defeated condition rules out a conjunction. One established alternative suffices for a disjunction. The result stays open when the known facts do not decide it.

[Article 8](../../../../corpus/national/cn_02_052/articles/第008条.md) lists four exclusions. [Extraction record](../../../../CnLawNational/N/Constitutional/S052.lean) `i_9` cuts off its quotation during item 3. The module uses the full statute and claims no projection for that record. The duty to consider both factors in Article 7(2) and the four matters in Article 12 have separate statutory mappings. The extracted fields do not list them separately. Text mapping and structured extraction are reported separately.
