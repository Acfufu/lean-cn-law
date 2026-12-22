## When must a listed company acquirer publish a notice or make an offer?

Module `CnLaw.Semantics.CivilCommercial.SecuritiesLaw.TakeoverOffers`, namespace `CnLaw.Semantics.SecuritiesLaw.TakeoverOffers`.

The [Securities Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html) (cn_03_013) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The quoted passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`. A search on 2026-12-19 found no amendment or repeal adopted after 2026-08-28. The [decision amending fifteen laws on 2026-11-06](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) did not cover this law.

May the acquirer perform the agreement after both written reports but before announcement? Article 71 still bars performance. If announcement comes on day 4, that bar ends even though disclosure was late. The agreement announcement and publication of the takeover report under Article 66 are separate checks.

| Provision | Facts and result | Proofs |
|---|---|---|
| 71(2) | Count elapsed statutory days from agreement, with day 0 for same-day completion. Check written reports to the State Council securities regulator and the exchange, and public announcement. Days 2 and 3 qualify, day 4 is late. Any late step defeats timeliness. Otherwise missing records leave it open. Counting and extensions are verified externally. | `takeover_disclosure_clock` `takeover_disclosure_complete` `takeover_disclosure_late` `takeover_notice_neighbors` |
| 71(3) | Check announcement at performance. Unclear order remains unresolved. Other performance conditions need separate review. | `takeover_performance_order` |
| 73(1) | Use unduplicated individual or joint acquisitions over issued voting shares. At or above 30%, continued acquisition by agreement without a regulatory exemption requires a full or partial offer to all shareholders. For 10k shares compare 3k and 1 share either side, for every positive integer k. | `takeover_offer_required` `takeover_offer_excluded` `takeover_thirty_neighbors` |
| 73(1) | A denominator of 0 or a numerator above the denominator suspends judgment. With a missing ratio, confirmed cessation or exemption still rules out this trigger. | `takeover_invalid_counts` `takeover_missing_counts` |
| 66(1), 73(2) | An offer under Article 65 or a tender offer under Article 73(1) requires publication of the takeover report. A duty to make an offer does not establish issuance. Only these routes are tested. The model does not set publication time relative to issuance. | `takeover_report_routes` `takeover_duty_before_issue` |
| 65(2) | Partial offers must include a proportional purchase clause. Shares tendered must strictly exceed the planned number to activate it. Test equality and 1 share either side of every positive plan. A plan of 0 or missing counts leaves excess unresolved for a partial offer. The clause duty is separate. | `takeover_partial_clause` `takeover_excess_unknown` `takeover_partial_excess` `takeover_partial_neighbors` |
| 68(1) | Revocation is barred during the acceptance period. A needed change requires prompt announcement with details. The bar can apply even when no change is needed. | `takeover_revocation_notice` |
| 69(1)–(2) | Compare pairs under one offer. Terms may vary by share class. Unequal terms within a class breach equal treatment. Equal terms exclude that disparity even when class is unknown. | `takeover_class_comparison` |

An unconfirmed or inapplicable actor or setting leaves the outcome unresolved. Enter conflicting evidence as unknown. Negative answers concern only the tested condition. Verify exemptions, attribution, share classes and announcement externally. Report contents, prohibited amendments, fractional allocation and other trading restrictions are outside scope. These comparisons establish no statutory defect.
