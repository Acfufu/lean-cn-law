## When must an authority order a carrier or park to correct a lapse?

Module `CnLaw.Semantics.Social.ElderFamily.TravelBenefits`, namespace `CnLaw.Semantics.Social.ElderFamily.TravelBenefits`.

The [Law of the People’s Republic of China on Protection of the Rights and Interests of the Elderly](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html) (`cn_06_012`) is read as amended on 2018-12-29. The [commencement clause of the third amendment](https://wb.flk.npc.gov.cn/flfg/PDF/19c9edd3922e4e34af9cddb3c492e398.pdf#page=1) made it effective on publication that day. See the [list of laws in force](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html). Article 85 retains the earlier commencement date of 2013-07-01.

A citizen who has just turned 60 takes a train to a park. The carrier failed to provide care. Preferential treatment remains unverified. The park charged a confirmed concessionary price. Article 58(2) requires both forms of support, so the carrier’s lapse warrants correction. The park satisfies Article 59 through discounted admission alone.

| Provision | Test | Proofs |
| --- | --- | --- |
| 58(1) | Services closely connected with daily life are encouraged to provide priority and concessions. Even if both are missing, this paragraph alone supplies no ground for correction. The extraction labels the State as the promoter. | `daily_gap`, `advocacy_alone` |
| 58(2) | Urban public transit and passenger transport by road, rail, water or air require preferential treatment and care. One confirmed omission suffices. | `transport_gap` |
| 59(1) | At the ten named types of venue and other qualifying venues, a breach requires absence of both free and concessionary admission. If coverage of an unlisted venue remains open, even two omissions leave the finding open. | `admission_gap`, `discount_suffices` |
| 81(1) with 2 | The existing definition includes citizens aged 60 or older. One confirmed breach for a covered person requires the competent authority to order correction. Excluded personal status or all entries cleared rules out this ground. Other cases remain unresolved. | `correction_iff`, `correction_excluded`, `correction_pending`, `rail_refusal_threshold` |

For one person, enter each capacity separately with service type, applicability and performance of the two measures in the order shown. Use unknown for missing or conflicting evidence. An empty list clears only the submitted entries. Assess adequacy under applicable rules. The model sets no fare, discount or residence threshold and infers no other duties, sanctions or actual orders.

From the repository root run `lake env lean CnLaw/Semantics/Social/ElderFamily/TravelBenefits.lean` for the age and service examples at the end of the file. Compare the pinned paragraphs and extracted fields with `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_012 --articles 58 59 81`.
