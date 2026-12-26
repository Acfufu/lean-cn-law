## Approvals for foreign activities and biological-resource conservation in the exclusive economic zone and on the continental shelf

PRC Law on the Exclusive Economic Zone and the Continental Shelf, adopted, promulgated and effective on 1998-06-26 under Article 16. [Statute](https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019568.shtml) · [Presidential Order and text](https://www.mfa.gov.cn/web//wjb_673085/zzjg_673183/bjhysws_674671/bhflfg/hyfxzhxfl/202303/P020230313590134788658.pdf)

Module `CnLaw.Semantics.Constitutional.EEZContinentalShelf.Approval`, namespace `CnLaw.Semantics.EEZContinentalShelf`.

Under `actor_iff`, Articles 5(1), 7 and 9 cover international organizations, foreign organizations and foreign individuals; `review_bounds` separates an inapplicable provision, an unresolved trigger and compliance evaluation once triggered. Article 5(2) models the competent PRC authority's power to take necessary conservation and management measures protecting EEZ biological resources against over-exploitation.

| Provision | Public theorem | Rule and boundary |
| --- | --- | --- |
| Arts. 5, 7, 9 | `actor_iff`, `review_bounds` | The three foreign-approval provisions apply to international organizations, foreign organizations and foreign individuals; a negated trigger yields outside-scope (without granting permission), while an undetermined trigger remains unresolved regardless of approval documents. |
| Art. 5 para. 1 | `fishery_satisfied_iff`, `fishery_unsatisfied_iff` | Entry into China's EEZ for fisheries activities requires approval by the competent PRC authority, compliance with PRC laws and regulations, and compliance with treaties and agreements between China and the countries concerned; negation of any one requirement defeats compliance, while undetermined treaty compliance with none negated remains undetermined. |
| Art. 5 para. 2 | `bioConservation_iff`, `bioConservation_non_biological_excluded` | The competent PRC authority is empowered to take necessary conservation and management measures in the EEZ to ensure biological resources are not endangered by over-exploitation; negation of any requirement (such as targeting non-biological resources) excludes authority under this paragraph. |
| Art. 7 | `resources_required_iff` | Exploration or exploitation of natural resources in the EEZ or on the continental shelf, or drilling on China's continental shelf for any purpose, independently triggers competent-authority approval and compliance with PRC laws and regulations. |
| Art. 9 | `research_satisfied_iff`, `research_unsatisfied_iff` | Marine scientific research in either the EEZ or the continental shelf triggers parallel duties of competent-authority approval and compliance with PRC laws and regulations; absence of approval or breach of domestic law defeats compliance. |
| Arts. 7 and 9 | `scientific_drilling` | Scientific drilling on the continental shelf triggers both Article 7 and Article 9. Whether one approval document covers both activities requires separate verification and does not imply a two-document requirement. |

Actor identity, maritime zone, activity classification, approval scope and applicable treaties are supplied as external factual inputs. Evaluate distinct work sites separately without merging facts across locations.

### Does a research permit cover drilling at the same site?

Under [Articles 5, 7 and 9](https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019568.shtml), an international organization drilling on China's continental shelf for research alone faces separate drilling and research checks. Assume domestic compliance and one verified permit covering research alone. Research passes. Drilling remains pending while the file is incomplete. Lack of approval is established only after an exhaustive search rules out coverage by every document. A single valid permit confirmed to cover both can satisfy both checks.

For one operator, site and time, pass the facts, permit file, domestic compliance by activity, fishery treaty compliance and scope key to `scopeReviewModel.expected` in that order. Each key denotes one specific operation. Review repeated operations and different sites separately. Document validity, scope and search completeness require external findings. The output separates an inapplicable rule, an unresolved trigger and three compliance states once triggered. It leaves procedure, remedies and overall legality open.

| Provision and record | Public theorem | What the evidence shows |
| --- | --- | --- |
| Arts. 5(1), 7 and 9 | `scope_review_eq` | Each operation uses its own trigger, permit coverage and domestic compliance. Only fishing entry also tests treaty compliance. |
| Art. 5(1) S032.i_11 | `fishery_file_iff` | The permit must cover entry for fishing. The abbreviated treaty field refers to applicable treaties and agreements concluded by China with the relevant states. |
| Art. 7 S032.i_15 | `resource_pair_iff` | One permit covering both exploration and development or separate permits can supply the evidence. Two copies of an exploration-only permit leave development uncovered. |
| Art. 7 S032.i_15 | `drilling_failure_iff` | Drilling requires a continental shelf finding. Once triggered, a confirmed domestic breach defeats compliance even if approval remains unresolved. |
| Art. 9 S032.i_19 | `research_pending_iff` | Given a confirmed trigger and domestic compliance, approval remains pending if no permit confirms coverage and either the search is incomplete or some scope remains uncertain. |

Article 5(2) (S032.i_12) confers a separate conservation power. Approval of fishing does not preclude its exercise.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_032 --articles 5,7,9` at the repository root to compare the four paragraphs of the 1998-06-26 edition with the existing projections. Compile `Approval.lean` to replay the proofs and examples. The permit search implements an evidentiary convention. Text projections cannot establish the validity of individual documents.
