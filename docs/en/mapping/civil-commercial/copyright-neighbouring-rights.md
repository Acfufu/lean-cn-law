## Exclusive publishing, terms for performances and recordings, and technical measures

Module `CnLaw.Semantics.CivilCommercial.IntellectualProperty.NeighbouringRights`, namespace `CnLaw.Semantics.NeighbouringRights`.

[Copyright Law of the People’s Republic of China](https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html) (`cn_03_004`), third amendment on 2020-11-11, [effective 2021-06-01](https://www.ncac.gov.cn/xxfb/ywxx/202011/t20201112_47359.html). The quoted passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/著作权法`.

| Provision | Question and boundary | Proof |
| --- | --- | --- |
| 33 | A book publisher can invoke exclusivity against others only for a work delivered by the copyright owner for publication and within the contractual grant. | `book_exclusivity_iff` |
| 34(1) | Delivery by the copyright owner is separate from the publisher’s compliance with both quality and timing terms. | `book_publisher_performance` |
| 39(1)–(2) | Items 1 and 2 concern identity and integrity. Items 3–6 cover live transmission, recording, copying, distributing or renting recordings, and online dissemination. Licensees using the work in these ways also need the copyright owner’s permission and must pay remuneration. | `performer_additional_clearance` |
| 41(1)–(2) | The first 2 rights have no time limit. The other 4 use the performance year. For identical dates their time test matches that for recordings. | `performer_unlimited_items`, `performance_economic_matches_recording` |
| 41(2), 44(1) | Recordings use the year of first completion. Both finite terms include December 30 and 31 of year 50 and expire before January 1 of the next year. Missing, invalid or reversed dates leave the result open. | `performer_or_recording_expiry`, `neighbouring_missing_dates`, `neighbouring_bad_dates`, `neighbouring_december_boundary` |
| 48 | For another’s audiovisual work, a television station checks permission and remuneration for the copyright owner alone. Neither producer input affects the result. For another’s video recording, both requirements also apply to the producer. | `tv_video_both_clearances`, `tv_object_changes_requirements`, `tv_audiovisual_owner_only` |
| 49(1)–(3) | Right holders may use technical measures to protect copyright or related rights. The prohibition tested here requires intentional circumvention without permission or an applicable statutory or administrative regulation exception. | `protective_purpose_required`, `bypass_bar_conditions` |
| 50(1)–(2) | Limited provision for classroom teaching or research and nonprofit accessible provision both require publication and unavailability through normal channels. Official duties under specified procedures, security testing, and encryption or software reverse engineering research are separate grounds. Even then, supplying circumvention technology, devices or components to others and infringing other rights remain prohibited. These limits extend to related rights. | `five_bypass_grounds`, `bypass_limits_both`, `bypass_test_no_supply` |
| 51(1.1)–(1.2) | Technical inevitability excepts intentional unauthorized removal or alteration of rights management information. Item 2 depends only on permission to supply, actual or constructive knowledge of unauthorized removal or alteration, and supply to the public. None of the three inputs to item 1 affects whether item 2 is established, negated or undetermined. | `information_edit_exception`, `information_supply_independent`, `information_public_supply_iff`, `information_public_supply_status` |

For a performance on 2024-02-29 first made into a completed recording on 2025-01-01, the performer’s recording permission right has expired by 2075-01-01 while the producer’s right remains in term. Article 33 depends on the contract and does not use this calculation.

Edition, parties, object classification, effectiveness of technical measures and individual facts require external review. Enter conflicting evidence as unknown. These tests do not decide infringement. See the [existing permission and remuneration models](copyright-ownership.md) for Articles 42 and 46.
