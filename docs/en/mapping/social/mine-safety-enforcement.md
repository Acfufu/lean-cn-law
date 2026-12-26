---

## When do construction, production or improvement orders lead to referral for revocation, and how can a party challenge a penalty?

[PRC Mine Safety Law](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_a0a7d16765044801bd54f837b5303aa5.html) (cn_06_008), Articles 42–45. Article 50 sets 1 May 1993 as the original effective date. The [amendment of 27 August 2009](https://www.lanshan.gov.cn/lanshan/yjgl/200910/090128f415884cd2be447c3df83b4e83.shtml) took effect on publication and addressed Articles 46 and 47. On 26 December 2026 the six paragraphs cited here matched the pinned 2009-08-27 edition.

Module `CnLaw.Semantics.Social.MineSafety.Enforcement` and namespace `CnLaw.Semantics.MineSafety.Enforcement`.

A mine starts production without authorization after its safety facilities fail inspection. It obeys the stop order. Article 43 calls for both the order and a fine. Compliance rules out referral under that article. Change just one fact to refusal to stop production and the labor authority must refer the matter to a government at or above county level. The relevant authorities revoke both the mining permit and the business license under the government's decision. Referral alone leaves both documents in place under this procedure.

| Provision | Evidence and consequence | Theorems |
| --- | --- | --- |
| 42 | Unauthorized construction without approval of the safety facilities design triggers a stop order by the authority supervising mining enterprises. Refusal to obey that order triggers referral by the same authority for the same government decision and dual revocation process. | `workOutcomes`, `workReferral_iff`, `approvalBlocks` |
| 43 | Either no inspection or a failed inspection qualifies in the example above. Missing evidence stays unresolved. The labor authority issues the production stop order jointly with the mining enterprise authority and imposes the fine itself. Refusal to stop construction cannot substitute for refusal to stop production. | `startupOutcomes`, `startup_iff`, `stopAndFine`, `acceptanceUnknown` |
| 44 | An operating mine presses ahead with extraction despite unsafe conditions. The two authorities jointly order improvements by a deadline. Only if conditions remain unsafe strictly after that deadline does the labor authority refer the case to a government at or above county level. The model reads “or” as a choice of one outcome, suspension for rectification or revocation of both documents by the relevant authorities. | `improvementOutcomes`, `options_iff`, `recheckBoundary`, `proposedOutcome`, `singleChoice` |
| 45(1)–(3) | Six queries cover reconsideration, direct suit, the decision period, suit after a decision, suit after silence and the application for enforcement. Missing dates leave the corresponding time test unresolved. A known failure of another prerequisite still rules out that route. | `penaltyOutcomes` |
| 45(1) | For a separately established administrative penalty, a dissatisfied party may seek reconsideration from the issuing authority's immediate superior or sue directly. The text includes day 15 after receipt of notice and excludes day 16. | `noticeRoutes` |
| 45(2) | The reviewing authority has 60 days from receipt of the application to decide. Continuing silence opens the textual court window on days 61–75. A party contesting a decision has a separate 15 days from receiving it. Uncertainty about a decision does not establish silence. | `decisionDue`, `silenceWindow`, `decisionWindow`, `uncertainDecision` |
| 45(3) | The issuing authority may request court enforcement only with independently established expiry, no reconsideration application, no suit and no performance. | `application_iff`, `expiryIndependent` |

For Article 44, fix the unsafe mining facts and an issued improvement order. Without evidence of conditions after the deadline, both options and either single selection remain unresolved. A finding that no order was issued rules out both options even with the same missing evidence. A formal inspection record is not an extra statutory requirement. Empty or combined selections fail the model’s single-choice test.

The `decision` query only checks whether an application is within the authority’s decision period. It leaves compliance and any continuing duty after expiry open.

### Reproduce the checks

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_008 --articles 42 43 44 45` to inspect nine records in six paragraphs. Run `lake env lean CnLaw/Semantics/Social/MineSafety/Enforcement.lean` to check the proofs and three examples. In the first example, keep the deadline at 30 and the inspection at 31 and vary only safety at inspection.

Use `enforcement.expected` for one issue and `proposal.expected` for a proposed list of outcomes. Supply consistent case evidence and independently computed elapsed days with each origin at zero. A known missing prerequisite defeats a conjunction even if another fact is disputed. Article 44 supplies no fixed improvement period and Article 43 gives no fine amount. The model leaves findings of refusal, forced mining, agency succession and competing remedies after a late decision to separate assessment.

Article 45 is tested on its own wording. Under the [Administrative Reconsideration Law](https://www.mee.gov.cn/home/ztbd/2022/sthjpf/fgbzjd/202309/t20230914_1040873.shtml) as revised in 2023 and effective on 1 January 2024, Article 20 generally allows 60 days from actual or constructive knowledge of the administrative act, subject to longer statutory periods. With the same starting date, day 16 falls outside the 15-day reconsideration window in Article 45 but within the general 60-day window in Article 20. Article 29 restricts parallel proceedings after acceptance. The two routes are checked separately. Actual expiry, jurisdiction and mandatory prior review require separate analysis. Day 16 alone establishes neither forfeiture nor entitlement to court enforcement.
