---

## Does unlicensed river sand mining alone trigger a fine of RMB 50,000 to 300,000?

Consider unlicensed extraction in a river within a waterway protection area. Article 43(1) refers the penalty question to other laws and administrative regulations. If the effect on navigation remains unknown, Article 43(2) remains unresolved. If the extraction impairs navigation conditions, both paragraphs can apply. The model leaves any combination of penalties open.

The [Waterway Law of the People’s Republic of China](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230724_3205765.html) (cn_05_046) was adopted on 2014-12-28 and took effect on 2015-03-01 under Article 48. [Part 6 of the amending decision](https://fgw.beijing.gov.cn/fgwzwgk/2024zcwj/flfggz/fl/202004/t20200422_3727774.htm) changed only Article 28(3), effective upon promulgation on 2016-07-02. On 2026-12-26 we checked both selected articles paragraph by paragraph against the Beijing text, the [Fujian transport department text](https://jtyst.fujian.gov.cn/mzwgk/zcfg/fl/201910/t20191018_5070010.htm) and the pinned corpus. The wording agrees. We use the 2016-07-02 edition in source.json. The mirror directory records the original law.

[Model](../../../../CnLaw/Semantics/Economic/Waterways/SandMining.lean) · [Evidence](../../../../data/semantic_coverage/waterway-sand-mining.json)
Module `CnLaw.Semantics.Economic.Waterways.SandMining`, namespace `CnLaw.Semantics.Waterways.SandMining`.

The duty and prohibition in Article 36(1) map to `riverDutyProjection` and `riverBanProjection`. Articles 36(2), 43(1) and 43(2) map respectively to `navigationBanProjection`, `referralProjection` and `sanctionsProjection`.

| Article | What the theorem establishes | Theorem |
| --- | --- | --- |
| 36(1) | River extraction must comply with applicable laws and administrative regulations. In a river, extraction in a lawfully designated exclusion zone, lack of a licence, departure from the approved scope and methods, or another legally established ground suffices for illegal extraction. | `river_iff` |
| 36(2) | Extraction in either the waterway or its protection area engages the duty. Breach also requires that extraction impair navigation conditions. | `navigation_status` |
| 43(1)–(2) | Illegal river extraction refers the penalty to other laws and administrative regulations. Breach of Article 36(2) triggers special measures. Proposal content and resulting loss are assessed separately. | `review_status` |
| 43(1)–(2) | For unlicensed river extraction in the protection area, referral holds. If impairment is ruled out, unresolved or confirmed, the special trigger is respectively absent, unresolved or established. | `independent_routes` |
| 43(2) | When impairment is ruled out, even a loss cannot support special measures or compensation under this paragraph. | `no_harm` |
| 43(2) | The waterway management department must include cessation, confiscation of illegal proceeds and a fine of RMB 50,000–300,000 inclusive. It may omit vessel measures or choose detention or confiscation of a confirmed illegal sand mining vessel. | `plan_iff` |
| 43(2) | Proposal content is pending exactly when all mandatory elements pass, one vessel measure is chosen and vessel classification remains unresolved. | `plan_pending_iff` |
| 43(2) | With cessation and confiscation of proceeds but no vessel measure, both endpoints pass. Zero and one fen outside either endpoint fail. | `fine_edges` |
| 43(2) | Compensation under this paragraph requires extraction in either area, impairment and resulting loss. Together these suffice even if the administrative proposal fails. | `compensation_iff` |

**Reproduction** Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_046 --articles 36,43` and `lake env lean CnLaw/Semantics/Economic/Waterways/SandMining.lean` from the repository root. Vary impairment h in `independent_routes` across all three states. Referral stays established while the special trigger follows h. With cessation and confiscation of proceeds included and no vessel measure, both 5,000,000 and 30,000,000 fen pass. Zero and one fen beyond either limit fail. Choosing detention with an unresolved vessel classification leaves an otherwise compliant proposal pending. Unknown loss leaves the administrative trigger intact.

**Limits** Each query concerns one extraction within the law’s scope. Location, the combined finding on departure from approval, causation and vessel classification are external. The proceeds check concerns the order alone and leaves the actual amount open. We test a single choice for one vessel and leave successive detention and confiscation open. Failure of a proposal does not establish exemption. Mitigation, individual discretion, concurrent penalties and compensation amounts remain outside the model.
