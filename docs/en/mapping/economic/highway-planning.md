## Who drafts, approves and receives highway plans for filing?

Module `CnLaw.Semantics.Economic.HighwayPlanning.PlanReview`, namespace `CnLaw.Semantics.HighwayPlanning`.

[Highway Law of the PRC][law] (`cn_05_026`), amendment promulgated 2017-11-04 and effective 2017-11-05. Quotations from Articles 11–16 match the pinned mirror `lexifina/china-law@8cfb75cf/法律/公路法`. No subsequent enactment amending or repealing the law was found as of 2026-12-19. The [2026-09-07 consultation draft][draft] is excluded. The [2026-11-06 decision amending fifteen laws][decision] did not cover this law.

| Article | Conditions and limits | Theorems |
| --- | --- | --- |
| 11(2) | The same enterprise or other entity must build, maintain and manage the road. Mainly serving its own transport needs suffices even without exclusive use. | `highway_dedicated_criteria` |
| 12 | Check economic and social development needs together with defence needs. Separately test coordination with both urban development and other transport plans. Meeting the first pair cannot cure the second. | `highway_plan_basis` |
| 13 | Even if the land plan conforms to the general land use plan, current-year land may be missing from the annual plan. For unlisted land of uncertain year, omission remains unresolved. | `highway_land_checks` |
| 14(3)–(5) | County roads require joint drafting by the county transport authority and relevant peer departments, county government review before submission and approval by the next higher government. For township roads, the township, ethnic township or town government drafts with county transport assistance and seeks county government approval. Approval under the applicable paragraph triggers filing with the transport department of the government one level above the approving authority. Filing clears the outstanding step without erasing the trigger. | `highway_county_filing`, `highway_township_filing`, `highway_filing_outstanding` |
| 15(1) | Article 11(1) connects the special rule. Without confirmed dedicated status the assessment stays open. The responsible unit drafts the plan and obtains superior review before submitting it to a government transport department at county level or above. Only the submission procedure is tested. | `highway_dedicated_submission`, `highway_dedicated_scope` |
| 15(2) | For a dedicated road plan, a competent government transport department at county level or above must propose revisions upon finding a mismatch with any national, provincial, county or township road plan. Unconfirmed authority leaves the assessment open. General coordination and subsequent corrections are outside this test. | `highway_opinion_trigger`, `highway_opinion_authority` |
| 16(1) | A local adjustment to a national road plan requires a decision by the original drafting body. A major change requires its proposal and submission to the State Council for approval. Both checks remain visible. The combined assessment stays open if both classifications hold, neither holds or either is unknown. | `highway_national_requirements`, `highway_national_routes`, `highway_national_unclassified` |
| 16(2) | For approved provincial, county and township road plans requiring change, test proposal by the original drafting body and submission to the original approving authority. Performance remains unresolved unless the procedure is triggered. | `highway_local_revision_trigger`, `highway_local_revision_steps` |

Each test concerns the same road, plan and proceeding. Road class, institutional identity, sequence and terms such as “mainly” and “major” require external findings. Missing or conflicting evidence on a fact leaves it unknown. One false conjunct or one true disjunct settles the respective test. Article 14 uses the procedure for the known road class and covers only the paragraphs shown. The Article 16 evidence convention assumes neither exhaustive nor mutually exclusive legal categories. Submission does not establish approval. Plan validity is outside scope. No legislative defect is claimed. Independent text-to-rule comparison and legal review remain pending.

[law]: https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml
[draft]: https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202609/t20260908_539404.html
[decision]: https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html
