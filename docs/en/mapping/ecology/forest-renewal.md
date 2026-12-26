## Can a fine follow when the replanted area matches the felled area?

An organization or individual fells trees on 10 units of land and replants an equal area but fails the technical standard. Assume all other requirements are met, the violation and noncompletion are confirmed, and the forestry department of a people’s government at or above county level orders completion by time 30. At 30 the deadline has yet to pass. At 31, look back to the deadline. A continuing technical failure classified as noncompletion can support a discretionary fine. Timely compliance rules that ground out. Missing technical evidence leaves it open.

The [Forest Law of the People’s Republic of China](https://www.mee.gov.cn/ywgz/fgbz/fl/202106/t20210608_836755.shtml) (`cn_07_002`) was revised on 2019-12-28 and took effect on 2020-07-01 under Article 84. [Part VII of the amendment effective on publication on 2026-11-06](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) changed Article 25 and Article 74(3), leaving both provisions below intact. The pinned edition uses the revision date. Module `CnLaw.Semantics.Ecology.ForestLaw.Renewal`, namespace `CnLaw.Semantics.Ecology.ForestLaw.Renewal`.

| Provision and location | Check | Proofs |
| --- | --- | --- |
| Article 61(1), sentences 1 and 2 | `i_111[0]` covers the duty of felling organizations and individuals. The statement field of `i_111[1]` gives the inclusive area floor alone. The technical requirement comes from the second half of its full quotation. Use exact common units or `none`. A shortfall defeats compliance even when quality is unknown. | `fulfillment_test`, `exact_area`, `missing_measure` |
| Article 79(1), first two clauses | The condition field of `i_136[0]` gives noncompletion. The opening words also require a violation. Distinguish grounds for an order from an effective order. An absent order rules out lateness here. Uncertain timing leaves lateness open. Timely completion still rules out this fine. | `order_test`, `fine_test` |
| Article 79(1), second clause | If the remaining work costs 125 fen, 250 meets the cap and 251 exceeds it. Zero cost rules out positive sums. Missing cost leaves positive sums open unless the fine is independently excluded. Zero tests only the ceiling. | `ceiling_test`, `missing_cost` |
| Article 79(1), final clause | The person must be a directly responsible supervisor or another directly responsible person. If one role is excluded and the other unresolved, identity remains unresolved. Applying the opening condition alone or also requiring lateness gives different disciplinary results at the deadline. Both readings remain unverified. | `discipline_test`, `discipline_difference`, `readings_diverge` |
| Articles 61 and 79 | Use `byInspection` only if Article 61 compliance determines task completion at both stages. Timely correction of an area deficit with all other requirements met excludes this fine. At equal area with initial technical failure, compare the last permitted instant with the next instant under all three findings on technical compliance at the deadline. | `cured`, `quality_at_deadline` |

Use `Record` for independent external findings on violation, initial failure, effective deadline and failure by that deadline. Treat missing or conflicting evidence as unresolved. Use a common time scale. The statute supplies no 30-unit period here. Later remediation, mitigation, actual sanctions, disciplinary procedure and remedies require separate review. See [felling permits](forest-felling-permit.md) for the previous-year rule in Article 60, item 2.

Two anonymous checks cover the inspection record. The first checks all four fields for arbitrary inputs. The second keeps both areas at 10, both technical checks negative and all other requirements met. At 31 after a deadline of 30, the grounds for an order and for a fine both follow the independent violation finding. If it remains unresolved, both grounds remain unresolved. A negative finding rules both out.

Measured planting area alone does not establish annual credit. Under [the 2018 text of the Forest Law Implementation Regulations](https://lyt.ln.gov.cn/lyt/xxgk/jcgk/flfg/xzfg/2025120912423938692/index.shtml), Article 25(2) excludes plantings with survival below 85% from annual credit, subject to the exception for specially designated arid and semi-arid regions. Article 42(3) lists survival below that threshold in the year of replanting with the same exception. Check the applicable version and its interaction with the Law separately. The model uses no automatic survival threshold for Article 79.

Run these checks from the repository root. Formal verification also requires generating and building the verification module.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_002 --articles 61 79
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_07_002 --articles 61 79 --lean-file CnLaw/Semantics/Ecology/ForestLaw/Renewal.lean
lake env lean CnLaw/Semantics/Ecology/ForestLaw/Renewal.lean
```
