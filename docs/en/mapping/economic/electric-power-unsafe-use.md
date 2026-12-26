## Can a user who disrupts order alone face suspension and a CNY 50,000 fine?

Suppose a user disrupts electricity use without endangering safety. The circumstances are not serious. The supplier may intervene. The electricity administration must order correction and issue a warning. Under this reading of Article 65, refusal to correct allows the administration to add suspension and a fine of up to CNY 50,000 to those measures. The two basic measures alone remain possible. If refusal is ruled out, Article 65 supplies no basis for suspension here. If refusal is unresolved, suspension remains pending.

The [Electric Power Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_c219d97d97a348d9b08b36c3a8a2485e.html) (`cn_05_025`) took effect on 1 April 1996 under Article 75. After amendments in 2009 and 2015, the [third amendment](https://hbj.nea.gov.cn/xxgk/fdzdgknr/hbjgfl/flwj/202311/t20231105_196016.html) changed Article 25 paragraph 3 and took effect on promulgation on 29 December 2018. This model uses that edition.

Module `CnLaw.Semantics.Economic.ElectricPower.UnsafeUse`, namespace `CnLaw.Semantics.ElectricPower.UnsafeUse`

| Provision and record | Test | Theorems |
| --- | --- | --- |
| 32(1) i_53 | Check user conduct. In light of the express alternative in Article 65, read the conjunction in Article 32 as listing prohibitions. A safety hazard or disruption of order on either the supply or use side suffices. | `breach_status` |
| 32(2) i_54 | Check the conduct the supplier may stop. All four grounds must be excluded to rule intervention out. The decoder accepts the precise paraphrase in this record. Intervention alone does not establish suspension authority. | `intervention_status` |
| 65 i_111 | Omitting correction or warning defeats the proposal. Serious circumstances or refusal suffice for discretionary measures once breach is established. The timing field qualifies only those measures. | `basic_measures`, `suspension_status`, `risk_cases` |
| 65 i_111 | No fine is none. An actual fine must be 1 through 5,000,000 fen inclusive at integer precision. Zero and one fen above the ceiling fail. | `fine_status`, `refusal_edges`, `pairing_boundary` |

`review.expected` takes user-use status, four facts for one incident, seriousness, refusal, a legal assessment of adding a fine without suspension, and the proposal. If that assessment is pending and all other requirements hold, the combination remains pending. A missing required measure or invalid amount still defeats it. Harm, seriousness, refusal, the disputed combination, proportionality and notice procedure require separate review. See the [supply mapping](electric-power-supply.md) for notice.

The projections check the actor separately from the exact extracted statement. An incorrect actor fails comparison. An unknown statement cannot be decoded. Tests include changing “or” to “and”, making suspension mandatory and reversing the fine ceiling.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_025 --articles 32,65` and `lake env lean CnLaw/Semantics/Economic/ElectricPower/UnsafeUse.lean` at repository root. Each projection uses the full paragraph. Article completeness awaits the generated report.
