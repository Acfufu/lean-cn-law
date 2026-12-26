---

## Pledging a relic barred from export to an overseas organization — which fine applies and when does unlicensed trade matter?

Module `CnLaw.Semantics.Administrative.CulturalRelics.TradeLiability`, namespace `CnLaw.Semantics.CulturalRelics.TradeLiability`.

The [Ministry of Culture and Tourism text of the Cultural Relics Protection Law of the People's Republic of China](https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202503/t20250311_958788.html) (`cn_04_004`) records the second revision on 8 November 2024. Article 101 sets 1 March 2025 as the effective date. The text of Articles 69–72, 88 and 89 matched the pinned mirror `lexifina/china-law@8cfb75cf` on 26 December 2026.

Assume the export restriction and the overseas pledgee are established and there is no separate prohibited purchase or sale. The pledge under Article 69(3) engages Article 88 even if the relic stays in China. A domestic pledgee rules out this ground. Uncertainty about the pledgee’s overseas status leaves it open.

Under the reading that Article 88(2) takes priority for the two named categories, the following ranges apply. At CNY 10,000 in unlawful turnover, the general fine ranges from CNY 20,000 to 100,000. A cultural relics sales unit or auction enterprise faces CNY 50,000 to 250,000. Both ranges remain conditional if the operator’s status is uncertain. Serious circumstances require a separate finding for licence revocation by the original issuer under paragraph 2. A pledge alone cannot establish commercial operations under Article 89. Even with operations confirmed, Article 89 remains unresolved if unauthorized activity without permission is still under review.

| Provision | What the model checks | Theorems |
|---|---|---|
| 69(1)–(3) | Citizens and organizations other than collecting institutions are encouraged to donate relics from their collections to such institutions or lend them for exhibition and research. A recipient institution must respect and follow the donor’s wishes in proper collection, custody and display. Overseas transfer, lease, mortgage or pledge is distinct from prohibited purchase or sale. | `donation_defect_iff`, `collection_outcomes`, `restricted_iff`, `restricted_negated_iff` |
| 70(1)–(2), 71(1)–(2) | Check the respective sales and auction licences from provincial cultural relics authorities. Article 71(1) concerns a lawfully established auction enterprise conducting relic auctions. Each category faces separate restrictions on operating and establishing the other business. | `sales_licence_iff`, `auction_licence_iff`, `separation_iff` |
| 72(1)–(4) | Check sponsorship and participation by authority staff, collecting institutions and their staff, formation with foreign investment, and commercial activity outside the two categories. | `formation_iff`, `formation_negated_iff`, `outside_iff`, `business_outcomes` |
| 88(1)–(2) | Cultural relics authorities at county level or above confiscate unlawful proceeds and illegally traded relics and impose fines. The special scale takes priority. Paragraph 1 expressly orders correction. Whether this also applies under paragraph 2 remains open. | `ordinary_band`, `dealer_band`, `pending_identity`, `revocation_iff` |
| 89 | For unauthorized commercial activity without permission, the same level of authority orders correction, gives a warning or public criticism, confiscates unlawful proceeds and illegally traded relics, and imposes a fine. Formation alone does not establish operations. | `formation_without_operation`, `unlicensed_iff`, `unlicensed_band`, `permission_pending` |
| 88–89 | The two Article 88 scales are mutually exclusive. Check confiscation, express correction, warning or public criticism and revocation separately. Unauthorized commercial activity requires its own finding. | `exclusive_tracks`, `enforcement_outcomes` |
| 88–89 | Unknown turnover yields no range. With known turnover an unresolved ground retains a conditional range. An excluded ground yields none. | `unknown_turnover`, `fine_outcomes` |
| 88–89 | A proposed fine within a conditional range remains unresolved. An amount outside it is excluded. For Article 88(2) at or above CNY 30,000, test both endpoints and one fen beyond each. | `admissible_iff`, `band_outcome`, `dealer_limits` |

For zero turnover or turnover below CNY 5,000 the general range is CNY 10,000–50,000. For the special category and Article 89, zero turnover or turnover below CNY 30,000 gives CNY 50,000–250,000. At and above the respective threshold the range is two to ten times turnover, inclusive. At exactly CNY 5,000 the general endpoints stay the same while the basis changes. Moving from CNY 29,999.99 to 30,000 changes the special range to CNY 60,000–300,000. Calculations use fen. Confirmed absence of turnover counts as zero. Unknown turnover supplies no range.

Supply consistent findings for the same facts, leaving disputed elements unresolved. The sale restriction under Article 68, export restrictions and exceptions under Article 77, classification of the relic, operator status, unauthorized conduct without permission and seriousness require external findings. The model compares grounds separately. It leaves cumulative punishment, Article 90 liability for formation alone, correction under the special paragraph, personal liability, remedies and the final discretionary amount open.

Run the text preflight and check the examples at the end of the module from the repository root.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_004 --articles 69 70 71 72 88 89 --file CnLaw/Semantics/Administrative/CulturalRelics/TradeLiability.lean
lake env lean CnLaw/Semantics/Administrative/CulturalRelics/TradeLiability.lean
```
