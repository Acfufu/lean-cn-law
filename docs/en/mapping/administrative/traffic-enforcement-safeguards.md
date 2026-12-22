## When traffic officers must withdraw and when a minor violation permits release

Module `CnLaw.Semantics.Administrative.RoadTraffic.EnforcementSafeguards`, namespace `CnLaw.Semantics.RoadTraffic.EnforcementSafeguards`.

The [Road Traffic Safety Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html) (`cn_04_044`) was amended for the third time on 2021-04-29. The [amending decision](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html) took effect on promulgation. The quoted passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/道路交通安全法`. A search of public NPC and government sources on 2026-12-19 found no new version adopted after 2026-08-28.

| Article | Scenario and result | Theorems |
| --- | --- | --- |
| 78(2) | A failed assessment bars duty. An officer who stays off duty remains subject to the bar without breaching it. An unknown result leaves the bar unresolved. | `traffic_posting_prohibition`, `traffic_posting_breach`, `traffic_unposted_ban` |
| 80 | Check dress, insignia, credentials, appearance, bearing and command while on duty. One failure defeats compliance. Meeting all six standards can coexist with a breach of the posting bar. | `traffic_duty_standards`, `traffic_failed_but_equipped` |
| 83(1.1–1.3) | An officer handling a case must withdraw if a party or a close relative of a party, or if the officer or a close relative has an interest in the case. With only another relationship to a party, an unresolved risk to impartiality leaves the result open. No risk defeats that ground. | `traffic_recusal_required`, `traffic_recusal_negative`, `traffic_other_relation_only` |
| 85(2) | For a competent authority, receipt of either a report or an accusation triggers a duty to act promptly even if receipt of the other is unknown. | `traffic_complaint_receipt` |
| 86(1) | A unit breaches the quota ban by imposing a fine target on a traffic authority directly or indirectly. A disguised target can exist without the authority using fine amounts to assess officers. | `traffic_quota_forms`, `traffic_appraisal_independent` |
| 87(1–2) | Violations require prompt correction. The special procedure is assessed only for a confirmed authority or officer and a confirmed violation. Even a minor violation requires correction if it affects traffic and then falls outside this procedure. | `traffic_correction_trigger`, `traffic_release_scope`, `traffic_minor_route` |
| 87(2) | For a minor violation with no effect on traffic, the violation must be pointed out and an oral warning given before release. If the first step is confirmed and the warning is unknown, the procedure applies but readiness for release is unresolved. | `traffic_release_steps`, `traffic_warning_pending` |
| 78, 80, 83, 85–87 | An out-of-scope or unconfirmed actor leaves the corresponding check unresolved. Article 86 tests the two relationships independently. | `traffic_actor_unverified` |

Article 83 concerns one case. Who qualifies as a close relative and how a relationship might affect impartiality require external assessment. Article 85 addresses the duty to investigate and act, without requiring prior proof of the allegation or setting a fixed day count. Article 87 checks both steps before release. Their relative order, actual release and other penalties are outside the model. A negative finding on one ground does not establish immunity.
