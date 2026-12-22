## Fines for securities trading violations and directly responsible personnel

Module `CnLaw.Semantics.CivilCommercial.SecuritiesTradingPenalties.FineBands`, namespace `CnLaw.Semantics.SecuritiesTradingPenalties`.

The [Securities Law of the PRC](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345) (cn_03_013) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The [NPC list of laws in force](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8) lists the 2019 revision. A search on 2026-12-19 found no amendment or repeal adopted after 2026-08-28. All 8 extracts from the NPC text reproduced by the Ministry of Commerce match the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`.

For each act, verify the actor, cross-referenced requirements and consistency of the evidence externally. Articles 190 and 198 assess impact and failure separately. Articles 191–194 take the corresponding violation as an externally assessed fact. A failed or uncertain prerequisite or contradictory evidence leaves the relevant range unavailable and establishes no exemption. Staff inquiries separately require a supervisor directly in charge or another directly responsible person.

| Article | Boundary (amounts in units of RMB 10,000) | Proof |
| --- | --- | --- |
| 190 | For unlawful program trading, impact on either exchange system security or normal trading order suffices. Only two negatives rule out impact. Remaining cases are uncertain. Actor 50–500, staff 10–100. | `securities_program_impact`, `securities_program_bands` |
| 191(1) | Insider trading by an insider or unlawful acquirer of inside information has a gain threshold of 50. Staff of an offending entity face 20–200 even if the entity’s gain remains unknown. | `securities_insider_scale`, `securities_insider_staff` |
| 192 | Market manipulation has a threshold of 100. Staff of an offending entity face 50–500. | `securities_manipulation_scale`, `securities_manipulation_staff` |
| 193(1) | Unlawful fabrication or dissemination of false or misleading information disturbing the market has a threshold of 20. | `securities_misinformation_scale` |
| 194 | Unlawful harm to clients’ interests by securities companies or their practitioners has a threshold of 10. | `securities_clientharm_scale` |
| 191–194 as above | No gain means a confirmed 0 fen. Unknown gain yields no range. At 1 fen below the threshold the fixed range applies. Equality switches to gain multiples. Another 1 fen raises the minimum by 1 fen and the maximum by 10 fen. | `securities_gain_missing`, `securities_gain_switch` |
| 198 | Either omission of the suitability duty or defective performance by a securities company suffices. Affirming both for the same specific duty gives conflicting records. Two negatives rule out failure. Otherwise unresolved evidence with no affirmative stays pending. Company 10–100, staff ceiling only 20. | `securities_suitability_failure`, `securities_suitability_bands` |

On the wording of these clauses, 以上 and 以下 include equality and 不足 excludes it. In integer fen, the fixed range is 1–10 times the threshold and the variable range is 1–10 times the gain. Both endpoints meet at the switch. Actual fines, aggravation and paragraph 2 under Article 191, other paragraphs of Article 193, confiscation, warnings and licensing measures are outside scope. Articles 45, 53, 55–57 and 88 are cross-references only. Their violation is assessed externally.
