---

## Which duties arise at offer expiry and at completion of a listed company acquisition?

Module `CnLaw.Semantics.CivilCommercial.SecuritiesTakeover.OfferAndReorganization`, namespace `CnLaw.Semantics.SecuritiesTakeover`.

The [Securities Law of the People’s Republic of China, hosted by the China Securities Regulatory Commission](https://www.csrc.gov.cn/qinghai/c105502/c7422317/7422317/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf) (cn_03_013) was revised and promulgated on 2019-12-28, effective 2020-03-01. The excerpts checked on 2026-12-19 match the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`. A search of the National People’s Congress website for amending decisions after 2026-08-28 found no newer revision.

| Article.paragraph | Test and limits | Theorems |
| --- | --- | --- |
| 67.1 | The agreed offer period is 30 to 60 days inclusive. 29 and 61 fail, while 30, 31, 59 and 60 pass. Missing duration leaves the result open. | `takeover_length_range`, `takeover_missing_days`, `takeover_length_edges` |
| 70.1 | For sales only, the acquirer may not sell target shares during a tender offer. Even a 29-day term fails the length test without removing the ban if the offer period is independently confirmed to be running. | `takeover_saleBan_criteria`, `takeover_short_offer_sale` |
| 72.1 | The parties to a negotiated acquisition may temporarily entrust the transferred shares to a securities registration and clearing institution and deposit funds with a designated bank. Custody alone falls short of this package. Its separate legality is outside the test. | `takeover_custodyPlan_criteria` |
| 74.1 | At expiry, failure of the exchange’s share distribution requirements triggers its duty to terminate listing. Remaining holders may sell on equal offer terms and the acquirer must buy accordingly. Unverified holder status leaves this individual entitlement open without affecting the exchange duty. A holder who has yet to exercise the right retains it, but no purchase is due on that specific basis yet. | `takeover_delisting_trigger`, `takeover_remaining_holder`, `takeover_purchase_request` |
| 74.2 | After completion, the target must change its corporate form if it no longer qualifies as a company limited by shares. Listing criteria do not decide that question. | `takeover_formChange_criteria` |
| 76.1 | After completion, merger and dissolution of the target together require the acquirer to replace its old shares. Comparing Article 74, expiry before completion may trigger delisting while neither corporate conversion nor replacement is yet due under these clauses. | `takeover_replacement_criteria`, `takeover_expiry_before_completion` |
| 77.2 | A listed company must report to the securities regulator under the State Council and make a public announcement if it splits or is absorbed by another company. A confirmed split suffices even if absorption is unknown. | `takeover_reorganizationNotice_criteria`, `takeover_split_suffices` |

Each test covers only the stated conditions, permission or duty trigger. It does not decide performance, liability or exemption. Unless an actor input confirms eligibility, the actor-specific result remains open. A disproved necessary condition defeats the corresponding conjunction. Encode conflicting evidence as unknown. Verify duration, whether the period is running, expiry, completion, share distribution and corporate qualifications separately. No dates are computed. The purchase restrictions in Article 70, reporting and publication in Article 76(2) and rulemaking powers in Article 77(1) are outside scope.
