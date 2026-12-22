## Administrative licensing disputes, first-instance jurisdiction and hearing safeguards

Module `CnLaw.Semantics.Procedural.AdministrativeLitigation.LicensingJurisdiction`, namespace `CnLaw.Semantics.AdministrativeLitigation.LicensingJurisdiction`.

The [Administrative Litigation Law of the People's Republic of China](https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf) (`cn_09_002`) was amended for the second time on 2017-06-27, [effective 2017-07-01](https://www.court.gov.cn/zixun/xiangqing/478981.html). On 2026-12-19 the quoted passages in the [official text](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_58ff765df1624075b6da5507fe438b38.html) matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/行政诉讼法`. The search found no amendment adopted after 2026-08-28.

| Provision | Test | Theorems |
| --- | --- | --- |
| 12.1.3 | For a citizen, legal person or other organization, refusal or no reply within the statutory period after application suffices. A challenge to another licensing decision stands independently. A record denying the application yet confirming refusal or silence on it remains unresolved. | `licence_ground_yes`, `licence_ground_no`, `licence_inconsistent_application` |
| 13.1.4 | Report the finality bar and whether the licensing ground clears it separately. For a matching act and an established licensing ground, an absent, uncertain or confirmed statutory basis yields clearance, uncertainty or exclusion respectively. | `licence_finality_results`, `licence_silence_finality` |
| 15.1.2, 15.1.3 | A customs case or a major and complex case within the intermediate court's jurisdiction independently supplies a ground at that level. | `licence_intermediate_routes` |
| 16 | Check territorial scope and the significance and complexity assessment for the high court separately. | `licence_higher_limits` |
| 14 | The basic court default for first-instance administrative cases requires all special grounds to be ruled out. Intermediate and high court grounds may coexist. If both fail, uncertainty about other grounds still prevents a default. | `licence_basic_residual`, `licence_concurrent_grounds`, `licence_basic_pending` |
| 3.3 | Only inability of the defendant agency's head to appear triggers the duty to designate appropriate agency staff. Designation resolves the omission but does not prove attendance. A wrong or uncertain capacity leaves all outputs open. | `licence_appearance_switch`, `licence_wrong_capacity` |
| 9.2 | Minority concentration or a mixed ethnic population triggers the court's duty to use locally common ethnic languages and scripts. Check omissions in hearings and issuance of legal documents separately. | `licence_language_dual` |
| 9.3 | Even outside both regional categories the court must provide translation to a participant lacking proficiency in the locally common ethnic languages and scripts. Check any outstanding omission separately. | `licence_translation_gap`, `licence_translation_independent` |

Check each stage separately. Refusal can follow expiry of the response period, which is assessed externally. Treating inconsistent records as unresolved is an evidentiary convention. Clearing the selected subject-matter tests does not establish registration. Jurisdiction assumes a first-instance administrative case. Article 15 items 1 and 4 and other special grounds require external assessment. The model does not choose a court among competing grounds.

[Supreme People's Court interpretation](https://www.court.gov.cn/zixun/xiangqing/80342.html) Articles 2 and 5 guide assessment of statutory authority and the intermediate court standard. [Agency head appearance rules](https://www.court.gov.cn/zixun/xiangqing/238121.html) Articles 8 and 9 guide assessment of inability and supporting evidence. These references guide inputs only. Synthetic comparisons establish no actual finality or jurisdictional conflict. Independent text-to-rule comparison and legal review remain pending.
