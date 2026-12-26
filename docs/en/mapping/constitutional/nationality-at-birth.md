## When does the Article 5 exception apply to a child born abroad?

Module `CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth`, namespace `CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth`.

The [Nationality Law of the People’s Republic of China](https://www.nia.gov.cn/n741440/n741547/c1013967/content.html) (`cn_02_005`) was adopted and promulgated on 10 September 1980 and took effect that day under Article 18. The [pinned text](../../../../corpus/national/cn_02_005/source.json) and [model](../../../../CnLaw/Semantics/Constitutional/PublicOffice/NationalityAtBirth.lean) use the sole paragraph of each of Articles 4–6. Article 17 preserves prior acquisitions and losses of nationality. The caller checks the applicable date.

A child is born abroad. The only Chinese parent was settled abroad when the child was born. If the child already had foreign nationality at birth, the Article 5 exception excludes Chinese nationality. If the child first acquired foreign nationality the next day, the opening rule still gives Chinese nationality at birth. Any subsequent loss requires separate assessment.

| Provision | Test at birth | Theorems |
| --- | --- | --- |
| Article 4(1) | For birth in China, Chinese nationality follows exactly when Article 4 or 6 applies. The Article 5 exception cannot apply. | `domestic_iff` |
| Article 4(1) | Check the two domestic grounds separately. Article 4 requires birth in China and at least one Chinese parent. Article 6 has its own parental status and settlement tests. | `domestic_sources` |
| Article 4(1) | Across Articles 4–6, a given answer is returned exactly when every alternative yields it. | `consensus_iff` |
| Article 5(1) | Article 5 alone gives no ruling for birth in China. For birth abroad its result agrees with the combined assessment. | `overseas_scope` |
| Article 5(1) | For birth abroad, Chinese nationality follows exactly when at least one parent is Chinese and either the settlement condition for the Chinese parent or parents fails or the child lacks foreign nationality at birth. | `overseas_iff` |
| Article 5(1) | The exception applies exactly when the child is born abroad, at least one parent is Chinese, the settlement condition abroad for the Chinese parent or parents is met and the child has foreign nationality at birth. | `exclusion_iff` |
| Article 5(1) | For a child born abroad with just one Chinese parent, if only that parent’s settlement is unresolved, the alternatives diverge exactly when the child has foreign nationality at birth. | `settlement_pending` |
| Article 5(1) | Across Articles 4–6, the result is pending exactly when an alternative disagrees with the first scenario. | `pending_iff` |
| Article 6(1) | For stateless parents or parents of unclear nationality, both parental settlement in China and birth in China are required. | `settlement_boundary` |
| Article 6(1) | The three articles supply no conclusion exactly when neither parent is Chinese and Article 6 also fails. | `no_rule_iff` |

Change only the birthplace in `⟨false, .oneChinese true, .atBirth⟩` to China. Now `overseas.expected` gives `.noRule` and `atBirth.expected` gives `.chinese` under Article 4.

To reproduce the timing example, compare `atBirth.expected ⟨false, .oneChinese true, .atBirth⟩` with the same input ending in `.laterOnly`. The results are `.excludedByProviso` and `.chinese`. The first flag records birth in China. If settlement is unresolved, pass the first scenario and all remaining alternatives to `consensus.expected`. With foreign nationality at birth the two settlement possibilities give different results, so the answer is `none`. A finding of `.noRule` means these provisions supply no conclusion.

Missing evidence alone cannot establish unclear parental nationality. External assessment supplies the joint parental classification, including mixed statuses, the settlement condition when two Chinese parents have different residences, and the time of acquisition under foreign law. The caller must include all viable combinations. Special administrative region rules, applications, travel documents and remedies are outside scope. Each projection checks the person, Chinese nationality, timing at birth and prerequisites, with a separate exception field for Article 5.

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_005 --articles 4 5 6` to inspect the records. Run `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth` to verify the projections.
