## When must cultivation on a steep slope stop and the land be revegetated?

The [PRC Law on Water and Soil Conservation](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193023/content.html) (`cn_07_009`) was revised on 2010-12-25 and took effect on 2011-03-01 under Article 60. On 2026-12-26 the six paragraphs of Articles 20, 23 and 37 were checked against the pinned text in `corpus/national/cn_07_009/source.json`.

Suppose a province has set a 20° limit. On a confirmed steep barren slope, 19.9° can trigger conservation measures. At 20° the crop reclamation ban applies. Reading “以下” inclusively retains the measures duty at that point. A strict reading excludes it. Neither reading turns compliance into permission. If crops already occupy prohibited steep land, Article 37 governs treatment.

Module and namespace `CnLaw.Semantics.Ecology.SoilAndWaterConservation.SlopeCultivation`.

| Article | Rule and scope | Theorems |
| --- | --- | --- |
| 20 | Paragraphs 1–2. The national threshold includes 25°. A province may lower it. Confirmed absence, missing evidence and a claimed reduction to 25° or more have separate cases. Even with an unresolved local rule, 25° suffices to reach the threshold. | `limit_cases`, `unresolved_line`, `known_line_status`, `local_ban_iff`, `ban_excluded` |
| 20 | Paragraph 1. Economic forests retain the 25° threshold. Check species selection, scale, conservation measures and prevention separately. | `forest_iff`, `forest_status` |
| 20 | Paragraph 2 with Article 23(2). Check county delineation and announcement separately from provincial rules adapted to local conditions. | `implementation_complete`, `county_and_province_status` |
| 23 | Paragraphs 1–2. Planting trees, tending young forests, growing medicinal plants and comparable activities engage conservation duties from 5°. Cultivating crops on barren slopes also requires an upper bound check. Missing measurements remain unresolved. | `planting_iff`, `waste_range`, `measures_excluded`, `missing_reading`, `unknown_upper` |
| 23 | Paragraph 2 with Articles 20 and 37. On a steep barren slope, overlap requires the inclusive reading, equality with the local threshold and a threshold of at least 5°. A lower threshold empties the interval while treatment may still apply. | `overlap_iff`, `line_under_five` |
| 37 | Paragraph 1. Existing crop cultivation on prohibited steep land normally requires withdrawal and revegetation under national rules. We read the second clause as an alternative when farmland is scarce and withdrawal genuinely difficult. Terracing or another conservation measure then suffices. | `treatment_iff`, `treatment_status`, `exclusive`, `hardship_on_local_slope` |
| 37 | Paragraph 1. Suppose only another suitable measure was taken and shortage is established. Confirmed difficulty makes this sufficient. Denied difficulty leaves ordinary duties unmet. Unresolved difficulty defers assessment. | `performance_status`, `performance_none_iff`, `performance_iff`, `alternative_only` |
| 37 | Paragraph 2. Site-specific options include terraces, slope drainage management, soil and water conserving cultivation and withdrawal. There is no 5° floor. This output remains separate from paragraph 1 and leaves the choice open. | `treatment_at_line` |

Angles use nonnegative numerators with a common positive denominator. The two readings are scenarios. Local instruments, land classification, covered activities, genuine difficulty and suitability of measures require independent evidence. No local threshold is asserted. The model does not decide Article 49 penalties or review procedures.

To reproduce the text check, run

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_009 --articles 20,23,37
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_07_009 --articles 20,23,37 --file CnLaw/Semantics/Ecology/SoilAndWaterConservation/SlopeCultivation.lean
lake build CnLaw.Semantics.Ecology.SoilAndWaterConservation.SlopeCultivation
```
