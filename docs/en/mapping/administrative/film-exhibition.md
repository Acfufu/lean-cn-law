## How much extra screening time does a cinema need?

Articles 29 and 30 of the [PRC Film Industry Promotion Law](https://www.chinafilm.gov.cn/xxgk/zcfg/flfg/201611/t20161107_1460.html) (`cn_04_062`) were adopted on 2016-11-07. Article 60 sets 2017-03-01 as the effective date. The [list of laws in force on 2026-08-28](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists adoption in 2016 with no amendment.

The [exhibition model](../../../../CnLaw/Semantics/Administrative/FilmIndustry/Exhibition.lean) is in module `CnLaw.Semantics.Administrative.FilmIndustry.Exhibition`, namespace `CnLaw.Semantics.FilmIndustry.Exhibition`.

This check covers domestic screenings under Article 2. Count co-productions deemed domestic under Article 14(2) when the requirements on creative contributions, investment, revenue sharing and other proportions are verified. Keep unresolved classifications pending. The model takes those determinations as inputs. The additional hours must fall within the same accounting year.

Assume a cinema completes its planned 300 hours of screenings within the year, plus any extra screenings considered below. Films made by domestic legal persons or other organizations account for 199 hours, with 101 confirmed outside that category. Adding two qualifying hours gives 3 × 201 < 2 × 302. Three give 3 × 202 = 2 × 303. If one of the other 101 hours were still awaiting classification, confirming that hour as qualifying would yield 200/300 without adding screenings.

| Provision | Test | Theorems |
| --- | --- | --- |
| Art. 29(1) | Use one exact unit for confirmed qualifying, pending and other film time. For a positive annual total, two thirds suffices. A shortfall requires falling strictly below the threshold even with all pending time included. | `guaranteed_iff`, `shortfall_iff` |
| Art. 29(1) | Missing records or a zero total leave the share unresolved. For a positive total, uncertainty means including and excluding all pending time give opposite results. | `unresolved_iff`, `completion_flip` |
| Art. 29(1) | Adding only qualifying time requires a positive new total and at least twice the original total less three times the confirmed qualifying time, floored at zero. | `extra_time_iff` |
| Arts. 29(1)–(2), 30(1)–(2) | Cinemas also need reasonable screening counts and time slots, quality assurance, facilities and equipment meeting national projection standards, and a computerized ticket system installed under national rules. | `cinema_iff` |
| Arts. 29(2), 30(1) | For mobile enterprises and individuals, check quality and the equipment used. | `mobile_checks` |
| Arts. 29–30 | Any confirmed failure defeats overall compliance. Otherwise any unresolved applicable check leaves the result open. | `failure_iff`, `pending_iff` |

In Article 29(2), `qualityActorsMap` separates cinemas from enterprises and individuals engaged in mobile screenings. The four paragraphs use `scheduleProjection`, `qualityProjection`, `standardsProjection` and `ticketProjection` in order. Article 30(1) names objects directly. The extracted actor label summarizes operators without extending cinema facility duties to mobile screenings. Run each branch separately if the activity is unclear. Producer status, reasonableness, quality, applicable standards and installation compliance require external evidence. No penalty, licensing or remedy follows from this check alone.

From the repository root run `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_062 --articles 29,30 --file CnLaw/Semantics/Administrative/FilmIndustry/Exhibition.lean` for text alignment and `lake env lean CnLaw/Semantics/Administrative/FilmIndustry/Exhibition.lean` for proofs and examples.
