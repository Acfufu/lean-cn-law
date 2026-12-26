## Can Hainan still adopt transitional measures after customs closure? Can filing replace approval?

Module `CnLaw.Semantics.Economic.HainanFreeTradePort.Rulemaking`, namespace `CnLaw.Semantics.HainanFreeTradePort.Rulemaking`.

[Presidential Order No. 85](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=C6984A0FB6DD11A3E0533A0820C637C1) promulgated the [Hainan Free Trade Port Law of the PRC](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5249174/content.html) (cn_05_062) on 10 June 2021. Article 57 brought it into force that day. [Item 1 of the Hainan government notice](https://www.sanya.gov.cn/sanyasite/hnzmghnzc/202512/18b3b4bb85e148de9884afce93cadb9e.shtml) set 18 December 2025 as the start of island-wide special customs operations.

Suppose a competent authority acts within its remit and follows the Law’s principles to adopt specific transitional measures on a matter covered by the Law to advance port development. Article 56 was available on 17 December 2025. Its window closed the next day. The provincial people’s congress or its standing committee could still enact port regulations meeting Article 10(1). For a matter reserved to national legislation, filing with both bodies and obtaining only State Council approval would leave the approval required by Article 10(3) outstanding.

| Provision | Test | Theorems |
| --- | --- | --- |
| 10(1) | Check the provincial legislature or its standing committee, statutory basis, actual circumstances and needs, constitutional provisions and basic principles of laws and administrative regulations, trade, investment or related administration, and implementation within the port. Enactment remains discretionary. | `regulation_conditions` |
| 10(2) | File with both the NPC Standing Committee and State Council. A departure from either laws or administrative regulations requires both particulars and reasons. If both filings are complete but reasons are missing and departure is uncertain, the result remains open. | `filing_conditions`, `filing_one_missing` |
| 10(3) | Check prior approval by the NPC Standing Committee for matters reserved to laws and by the State Council for matters reserved to administrative regulations. Check each applicable category before the proposed effective time. | `approval_conditions`, `filing_cannot_replace_approval` |
| 56 | Check the State Council, its relevant departments or Hainan Province, remit, principles, subject, transitional character and purpose. Check event order on commencement day. Exclude the customs start date. With no date, any confirmed failure defeats the test, otherwise it remains open. | `transition_conditions`, `transition_missing_date`, `closure_separates_powers` |
| 57 | Include the date of promulgation. | `commencement_boundary` |

`filing.expected` and `approval.expected` take separate agency-indexed evidence of filing and prior approval. Classification of departures, reserved matters, mandates and record scope requires external review. The approval test also passes when neither category applies. The model leaves overall validity, severability, filing deadlines, remedies and survival of earlier measures open.

Run these commands at the repository root to preview the five paragraphs in `corpus/national/cn_05_062/articles` and check the examples. Use validated Gregorian YYYYMMDD keys or `none` for an unknown day. Formal NormVerify verification remains separate.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_062 --articles 10 56 57
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_062 --articles 10 56 57 --file CnLaw/Semantics/Economic/HainanFreeTradePort/Rulemaking.lean
lake env lean CnLaw/Semantics/Economic/HainanFreeTradePort/Rulemaking.lean
```
