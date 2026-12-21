# Drawing the boundary of Chinese criminal jurisdiction: territoriality, nationality, protection, universal jurisdiction and foreign trials

[中文](../../../topics/criminal/criminal-spatial-jurisdiction.md) · [Lean model](../../../../CnLaw/Semantics/Criminal/GeneralProvisions/SpatialJurisdiction.lean) · [Mapping](../../mapping/criminal/criminal-spatial-jurisdiction.md)

Whether a conduct occurs inside or outside the territory, whether the actor is a PRC citizen or a foreigner, where the result occurs, and whether a foreign trial has taken place can determine whether PRC criminal law applies. This topic decomposes Criminal Law Articles 6–11 into checkable jurisdictional links, penalty thresholds and exclusions, separating “applies this Law” from discretionary permissions (“may decline prosecution”, “may apply”, “may exempt or mitigate”).

## Sources and scope

- [Criminal Law of the PRC](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) (amended 2023-12-29, effective 2024-03-01, `cn_08_001`), Articles 6–11.
- Not covered: the scope of territory, ship and aircraft nationality and jurisdiction details, the personal scope of state functionaries and military personnel, findings of foreign nationality and foreign law, treaty reservations and covered crimes, recognition of foreign judgments and ne bis in idem, credit for foreign punishment, the personal scope and extent of diplomatic privileges and immunities, and discretionary sentencing under Article 10.
- Penalty thresholds use whole months (3 years = 36 months); “three years or less” and “three years or more” include the endpoint under Criminal Law Article 99. Life imprisonment, death or cases not convertible into months fall outside this threshold model.

## Boundaries proved by the model

- **Territorial jurisdiction (Article 6)**: if either the act or the result occurs in the territory, the crime is deemed committed there; crimes aboard PRC ships or aircraft also apply this Law; an established special statutory provision excludes Article 6 application.
- **Nationality jurisdiction (Article 7)**: PRC citizens committing a crime under this Law abroad are subject to it; where the statutory maximum is imprisonment of three years or less (including 36 months), prosecution may be declined; state functionaries and military personnel remain subject to this Law and do not get that proviso.
- **Protective jurisdiction (Article 8)**: a foreigner committing abroad against the PRC or its citizens a crime whose statutory minimum is three years or more (including 36 months) and punishable under the law of the place may be subject to this Law; non-punishability there excludes it.
- **Universal jurisdiction (Article 9)**: crimes covered by treaties to which the PRC is a party apply this Law when jurisdiction is exercised within assumed treaty obligations; party status, treaty crime and obligation scope must all hold.
- **Foreign trial (Article 10)**: a crime abroad for which this Law imposes criminal liability may still be pursued under this Law despite a foreign trial; if punishment has already been imposed abroad, exemption or mitigation is permitted. A foreign trial itself does not bar pursuit. The foreign facts used by Article 10 (foreign trial and punishment already served abroad) are supplied externally by the caller and are not re-verified inside `ForeignTrialFacts`.
- **Diplomatic immunity (Article 11)**: the criminal liability of foreigners enjoying diplomatic privileges and immunities is resolved through diplomatic channels; foreign nationality and enjoyment of privileges and immunities must both hold.

## Examples and boundaries

- Act abroad and result in the territory: deemed a crime in the territory under Article 6(3), applying territorial jurisdiction.
- Act and result both abroad but aboard a PRC ship or aircraft: Article 6(2) applies this Law unless a special statutory provision applies.
- A PRC citizen commits abroad a crime with a statutory maximum of three years: this Law applies, and prosecution may be declined; if the actor is a state functionary or military personnel, this Law still applies without that proviso.
- A foreigner commits abroad against the PRC or its citizens a crime whose statutory minimum is exactly three years: may apply this Law if punishable under local law; a minimum of 2 years 11 months (35 months) fails the threshold; non-punishability under local law excludes application.
- The PRC is a party, the crime is treaty-covered and within assumed obligations: Article 9 applies only if all three hold; any negation defeats it.
- A crime abroad after a foreign trial: pursuit under this Law remains possible; where foreign punishment has been served, exemption or mitigation is permitted.

## Questions for legal review

1. **The scope of Article 6's “special statutory provision”**: the model leaves it as an external fact and does not automatically merge Article 11 diplomatic privileges and immunities, special administrative region regimes or other special laws; how should these special provisions interact with Article 6 territorial jurisdiction and Article 11 diplomatic channels?
2. **The “three years or less / three years or more” thresholds and statutory penalty structures in Articles 7 and 8**: the model uses 36 months inclusive and requires a monthly maximum/minimum input; when the statutory penalty includes life imprisonment, death or multiple punishment types, how should “maximum” and “minimum” be determined? This needs legal review.
3. **Pursuit and leniency after foreign trial under Article 10**: the model proves only that a foreign trial does not bar pursuit and that foreign punishment permits exemption or mitigation; whether ne bis in idem, international treaties or recognition of foreign judgments limit it, and the boundary of “may exempt or mitigate”, require review against other norms.

## Scope and verification

- Proofs establish logical consequences of the conditions in Articles 6–11 on given facts; territorial, nationality, status, treaty-scope, foreign-law, foreign-trial and immunity findings are external and the model does not replace individual adjudication.
- `lake build CnLaw.Semantics.Criminal.GeneralProvisions.SpatialJurisdiction` passes.
- `python scripts/check_semantics_conformance.py --base origin/main` reports 0 structural issues for this module.
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/SpatialJurisdiction.lean --check-downstream` kills 24/24 sampled and 32/32 exhaustive mutants (0 survived).
- `#print axioms` on its public theorems uses only `propext`, `Classical.choice` and `Quot.sound`.
- All quotations were checked verbatim against `corpus/criminal_law_general.md`; national coverage entries are in [`data/semantic_coverage/criminal-spatial-jurisdiction.json`](../../../../data/semantic_coverage/criminal-spatial-jurisdiction.json).
