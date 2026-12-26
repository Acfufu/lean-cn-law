## Auction Law of the PRC — evidence, verification and appraisal

Module `CnLaw.Semantics.CivilCommercial.Auction.MandateReview`, namespace `CnLaw.Semantics.Auction.MandateReview`.

Articles 41–43 of the [official text](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html) match the pinned edition of `cn_03_011`. The law took effect on 1997-01-01. The [second amendment](https://auc.mofcom.gov.cn/auc_new/news/xwfb/2015/4/1431675702452.htm) took effect on promulgation on 2015-04-24.

| Article | Rule and boundary | Theorems |
| --- | --- | --- |
| 41 | Identity evidence is mandatory. When proof is requested, either ownership or lawful disposal authority suffices. Each additional requested item is required. One confirmed omission defeats completeness. If both proofs are absent and the request is uncertain with all other requirements met, the answer stays open. | `complete_file_iff`, `incomplete_file_iff`, `submission_boundaries` |
| 42 | The auction enterprise must check every relevant item supplied, including redundant proof and unsolicited relevant material. One unchecked item suffices for a gap. An absent item does not count as unchecked. Oral agreement alone or no signature leaves a writing gap on acceptance, no such gap if the enterprise has not accepted the mandate and an open question if acceptance is uncertain. | `verification_gap_iff`, `verification_clear_iff`, `verification_by_field`, `writing_gap_cases`, `extra_proof_unchecked`, `additional_item_cases` |
| 43.1 | The auction enterprise may obtain an appraisal if it considers one necessary. Exercise remains optional. Uncertain perceived need leaves permission open. | `appraisal_options` |
| 43.2 | If the appraisal differs from the description in the auction mandate, the enterprise may request amendment or termination. Agreement or confirmed absence of either side leaves no ground under this paragraph. Other unresolved comparisons stay open. | `remedies_known`, `remedies_missing`, `remedies_pending`, `appraisal_boundaries` |

For a single mandate concerning goods or property rights, this model applies the request qualifier to proof and other materials. Include an unresolved entry for an uncertain inventory. A complete file can contain unchecked evidence. An incomplete file can have every supplied item checked. Verification is independent of acceptance. Neither a writing gap nor the absence of an earlier need finding excludes a comparison by itself. Compare externally normalized descriptions of the same lot by equality alone. The model determines neither validity nor automatic contractual effects.

Article 42 has two sentences in one paragraph. The first requires verification even while acceptance is uncertain. The second requires a written agreement upon acceptance. If one supplied item is known to be unchecked, uncertainty about another item leaves the gap established.

Suppose the principal supplies proof of identity and the requested proof of ownership. The auction enterprise verifies ownership. No other materials are required or supplied. The file is complete in all three cases. If identity evidence was left unchecked, there is a verification gap. If its verification is uncertain, the gap remains uncertain. If it was checked, there is no gap.
