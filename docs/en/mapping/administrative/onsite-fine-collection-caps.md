## Administrative Penalty Law Article 71: start points for remitting on-site fines (`CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean`)

Module `CnLaw.Semantics.Administrative.AdministrativePenalty.OnSiteCollection`; namespace `CnLaw.Semantics.AdministrativePenalty.OnSiteCollection`.

Corpus basis (`lexifina/china-law@8cfb75cf`, Administrative Penalty Law, national skeleton `cn_04_026`, in force 15 July 2021):

> An officer who collects a fine on the spot shall remit it to the agency within two days of collection; for a fine collected on the water, within two days of landing; the agency shall pay the fine into the designated bank within two days.

`OnSiteFine.lean` already models the on-site decision and collection requirements of Articles 51, 53 and 67–70 (amounts in fen). This topic does not repeat them; it adds only the remittance stage.

| Statutory element / purpose | Lean 4 symbols | Theorems |
|---|---|---|
| Officer to agency: two days from collection on land, from landing on water | `officerRemitDeadline`, `officerRemitModel` | `officer_remit_land_eq`, `officer_remit_water_eq` |
| Agency pays into the designated bank: the two-day length is fixed, but the text does not say what it runs from, so the start day is external | `agencyRemitDeadline`, `agencyRemitModel` | `agency_remit_eq` |
| When landing is not earlier than collection, the water deadline is not earlier than the land one; the water branch only moves it later | `officerRemitDeadline` | `water_never_shortens` |
| When landing is later than collection, the water deadline is strictly later | `officerRemitDeadline` | `water_strictly_later` |
| Before landing is fixed the deadline cannot be derived from the collection day: for one collection day there are two deadlines arbitrarily far apart | `officerRemitDeadline` | `water_deadline_not_determined_by_collection` |

**Start-point structure**: on land the deadline follows from the collection day alone. The water branch uses a separate start point, the day of landing; once that day is fixed the deadline follows, and it can only be later than the land reading, never earlier. So "landing unknown, water deadline unknown" follows from the start point resting on an external fact, not from an arithmetic gap in the period. The topic checks that dependence only; it does not call it a legislative defect and does not speculate how landing is established.

**Agency side**: Article 71 says the agency shall pay within two days but does not say what the two days run from. The model takes that start day as external input and does not assume it is the day after the officer's remittance.

**Model boundary**: per Administrative Penalty Law Article 85, the two-day periods in Article 71 fall within the enumerated short periods ("two, three, five, or seven days") counted in working days excluding statutory public holidays (unlike non-enumerated day-based periods such as the 15-day payment period under Article 67(3)); the integer day indices represent uniform workday indices without concrete calendar conversion; the water case assumes landing is not earlier than collection.

## Overlap and coverage

- `AdministrativePenalty/OnSiteFine.lean` covers Articles 51, 53 and 67–70 (including the 100-yuan cap, Article 68(2) and Article 69); this topic does not repeat them.
- `AdministrativePenalty/LateSurcharge.lean` covers the Article 72 late surcharge and does not overlap.
- The coverage shard `data/semantic_coverage/onsite-fine-collection-caps.json` adds only Article 71 (`cn_04_026`) without overlapping `OnSiteFine.lean` or `LateSurcharge.lean`.

## Re-verification

```sh
lake env lean CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean
python scripts/semantic_coverage.py --law-id cn_04_026
python scripts/verify_all.py --stage topic --base origin/main
python scripts/check_semantics_conformance.py --base origin/main
```
