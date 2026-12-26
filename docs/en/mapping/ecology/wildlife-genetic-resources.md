## Does research approval allow provision of wildlife genetic resources unique to China to recipients abroad?

Module `CnLaw.Semantics.Ecology.WildlifeProtection.GeneticResources`, namespace `CnLaw.Semantics.WildlifeProtection.GeneticResources`.

[Wildlife Protection Law of the PRC, Articles 38, 57 and 64](https://www.mee.gov.cn/ywgz/fgbz/fl/202302/t20230220_1016885.shtml) (cn_07_008) was revised on 2022-12-30 and took effect on 2023-05-01. [Part VI of the 2026-11-06 decision](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) changed only Articles 5 and 63 upon promulgation. Articles 38 and 57 each consist of one paragraph and match mirror 8cfb75cf.

Under a literal reading, cooperation approval supplies no exception. An approved project that provides such resources to an individual abroad meets the provision condition even if receipt by an overseas institution remains uncertain. Conversely, failure to submit a benefit-sharing plan during cooperation cannot alone trigger Article 57 when both forms of provision have been ruled out. Other liability remains open.

| Provision | Test | Theorems |
| --- | --- | --- |
| 38(1), sentence 1 | The resource must qualify and provision to either overseas recipient class must be established. | `provision_iff`, `provision_negated_iff` |
| 38(1), sentence 2 | Once international scientific cooperation begins, a known failure of any requirement establishes breach. Check lawful approval, substantive Chinese participation, a prescribed state benefit-sharing proposal and compliance with Chinese laws and administrative regulations. | `research_breach_iff`, `research_negated_iff` |
| 57(1) referring to 38(1) | The wildlife authority at or above county level confiscates wildlife, products and illegal proceeds and imposes a fine. Criminal responsibility requires a separate finding of crime. | `assessment_result`, `penalty_split`, `approval_no_exception`, `missing_plan_without_supply`, `pending_supply` |
| 57(1), each base | A missing base leaves the band test unresolved. For a known base, test the inclusive range from one to five times that base. Check wildlife and product value separately from illegal proceeds. | `band_result`, `band_iff`, `distinct_bases` |
| 57(1), either base | `possibleFine` is affirmative exactly when prohibited provision is established and at least one known base supports the amount. The other base may be unknown. If neither the affirmative nor the negative condition holds, the result remains unresolved. | `fine_established_iff`, `fine_negated_iff`, `fine_union_iff`, `separated_bands`, `pending_base` |

Given an established prohibited supply, with wildlife and product value of 100 fen and proceeds of 502 fen, the intervals are 100–500 and 502–2510 fen. A fine of 501 fails both. Both routes are ruled out exactly when prohibited provision is excluded or both bases are known and neither supports the fine. If proceeds are unknown, 501 remains unresolved while 500 has support. A known zero base yields only zero arithmetically. This does not decide whether a zero fine may be imposed. Article 57 gives no express priority to the larger base. Base selection, valuation, assets available, qualifying participation and criminal findings are external. Conflicting evidence stays unresolved. The all-requirements-met test checks independence without claiming factual compatibility.

### Reproduction and limits

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_008 --articles 38,57` and build the module to check the examples. Article 38 has separate prohibition and duty projections with the cooperation prerequisite. The extracted actor label “unit” does not narrow the statutory text. Article 57 checks authority, trigger, confiscation and fine, and quantity. The criminal clause is in the quotation and model but absent from the structured fields. Complete coverage awaits formal verification.
