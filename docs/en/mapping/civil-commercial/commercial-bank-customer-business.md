## Commercial bank customer business and staff conduct

The [Commercial Bank Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html) (cn_03_008) was amended for the second time and promulgated on 2015-08-29. The [amending decision](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=7111) took effect on 2015-10-01. A search on 2026-12-19 for decisions published after 2026-08-28 found no later enacted revision or repeal.

Module `CnLaw.Semantics.CivilCommercial.CommercialBank.CustomerBusiness`, namespace `CnLaw.Semantics.CommercialBank.CustomerBusiness`.

The excerpts on the State Administration for Market Regulation website match the pinned mirror `lexifina/china-law@8cfb75cf/法律/商业银行法`. The introduction to Article 52 ends with a half-width colon online and a full-width colon in the mirror. The supporting excerpt ends before that mark. Coverage is limited to the rules below.

| Provision | Test and distinguishing facts | Theorems |
| --- | --- | --- |
| 47 | For deposit taking or lending, either an unlawful rate increase or decrease or another improper practice suffices. A rate change alone does not. Conflicting directions for one adjustment leave the result open. | `bank_solicitation_paths` |
| 48(1) | Count basic accounts held concurrently across banks by one enterprise or public institution. Permission to open one contrasts with the inclusive prohibition starting at two. 1 falls below the threshold, 2 and 3 reach it, and an unknown count remains unresolved. Only the count is tested. | `bank_basic_count`, `bank_basic_edges` |
| 48(2) | Any entity or individual opening an account in a personal name to deposit an entity's funds falls under this prohibition. Check separately even if the entity has only one basic account. | `bank_personal_deposit`, `bank_account_independence` |
| 49 | Check customer convenience, public notice, operation during posted hours and unauthorized closure or shortening separately. Without confirmed notice the third result stays open. Independent evidence may still establish the fourth. | `bank_hours_components` |
| 51 | Check financial statements, business contracts and other materials under applicable national rules. One omission defeats compliance. Count an empty category as complete only after confirming nothing was due. Scope, retention periods and methods require external evidence. | `bank_records_complete` |
| 52(1)(3) | A staff member must both breach rules and show favoritism in lending or giving a guarantee to a relative or friend. A rule-breaking guarantee for a friend leaves the result open if favoritism is unknown. Other items are outside scope. | `bank_staff_favoritism` |
| 53 | Staff disclose a state or trade secret learned during employment. The time qualification concerns acquisition of knowledge. Applicability to former staff requires separate review. Proper retention by the bank can coexist with a staff member leaking a trade secret in the records. | `bank_secret_disclosure`, `bank_retention_and_leak` |
| 47–49, 51–53 | Each rule checks the actor and consistency of evidence. An ineligible or unverified actor or conflicting evidence leaves the case unresolved. | `bank_unresolved_scope` |

Assess one act and object at a time. The model detects contradictory rate directions directly. The caller checks other inconsistencies. Rule breaches, impropriety, lack of authorization, favoritism and secret status require external evidence. A failed necessary condition rules out the tested combination. One proven alternative suffices for a disjunction. Otherwise incomplete evidence remains unresolved. A negative result establishes neither immunity nor transaction validity. These comparisons make no finding of a legislative defect.
