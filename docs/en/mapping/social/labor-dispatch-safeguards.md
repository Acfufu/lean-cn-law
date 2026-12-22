## Labour dispatch and responsibility for contract terms, continuous work and pay

Module `CnLaw.Semantics.Social.LaborDispatch.WorkerSafeguards`, namespace `CnLaw.Semantics.Social.LaborDispatch.WorkerSafeguards`.

[Labour Contract Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) (`cn_06_018`), [amendment promulgated 2012-12-28 and effective 2013-07-01](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html). A search on 2026-12-19 found no amendment adopted after 2026-08-28. All 11 excerpts from the State Administration for Market Regulation text match the pinned mirror `lexifina/china-law@8cfb75cf/法律/劳动合同法`. The introduction to Article 62(1) ends with a half-width colon on the official page and a full-width colon in the mirror. The excerpt stops before it.

The agency signs the employment contract with the worker and the dispatch agreement with the host. Each check concerns one dispatch relationship. If the parties fall outside the rule, the relationship is uncertain or conflicting evidence prevents confirmation, supply a negative or unresolved scope. All outputs then remain unresolved. Unknown individual facts stay unresolved unless other evidence settles the question.

| Provision | Test and boundary | Theorems |
| --- | --- | --- |
| 58(1) | The employment contract must also identify the host, assignment term and post. One omission defeats completeness. If only the post remains unverified, the result is unresolved. Other possible particulars and the general requirements of Article 17 are separate. | `dispatch_details_exact` |
| 59(2) | Check separately whether the host set the term with the agency according to actual staffing needs and whether it split continuous work into several short agreements. Continuity and short duration require external findings. | `dispatch_split_exact` |
| 60(3) | Neither party may charge the worker. One known charge establishes a breach even if the other party’s conduct remains unresolved. | `dispatch_fee_attribution` |
| 61 | Cross-region dispatch requires host-local standards for both pay and working conditions. One confirmed failure suffices. Domestic dispatch within the same region only rules out this trigger. | `dispatch_local_exact` |
| 62(1)(5) and 59(2) | Continuous work triggers the host’s duty to operate a normal wage adjustment mechanism even without splitting. Operating it cannot cure splitting. A single pay rise cannot settle whether the mechanism is normal. | `dispatch_adjustment_exact`, `dispatch_continuity_independent` |
| 63(1) | If the host has comparable workers, check for the same pay distribution method. Otherwise check reference to local pay for identical or similar posts. A different method with only a similar local reference fails the first test and passes the second. | `dispatch_internal_method`, `dispatch_local_reference`, `dispatch_comparator_switch` |
| 63(2) | Apply the preceding test to each signed instrument and then check both together. One compliant document cannot cure the other. If the existence of internal comparators is unknown, neither document receives a benchmark yet. | `dispatch_documents_exact`, `dispatch_documents_pending` |

Article 61 territorial standards and Article 63 comparison methods are checked separately. The model neither calculates pay due nor infers identical amounts from identical methods or actual performance from documents. Contract validity and penalties remain outside these checks.
