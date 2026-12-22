## Driving licence review, point thresholds and eligibility for an extension

Module `CnLaw.Semantics.Administrative.DriverSafety.ReviewAndPoints`, namespace `CnLaw.Semantics.Administrative.DriverSafety.ReviewAndPoints`.

The [Road Traffic Safety Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html) (`cn_04_044`) incorporates the [third amendment](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html), promulgated and effective on 2021-04-29. The [2026-08-28 catalogue](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists this version. A search through 2026-12-19 found no subsequent enactment or repeal. The [draft revision](https://www.bjrd.gov.cn/xwzx/fzlt/202611/t20261117_4948735.html) is excluded. The quoted passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/道路交通安全法`.

| Article | Conditions and scope | Proof |
| --- | --- | --- |
| 23 | The public security traffic authority must review a licence covered this cycle when due. Completion clears the outstanding task while preserving the original duty. Unknown performance leaves the task unresolved when due. | `licence_review_due`, `licence_review_outstanding` |
| 24(1), sentence 2 | One point below the threshold falls short. Equality and one point above both trigger retention, education and retesting. Return under this sentence also requires passing that test. | `licence_points_reached`, `licence_points_edges` |
| 24(1), sentence 2 | A missing score or threshold or a zero threshold leaves both outputs unresolved. A reported pass below the threshold leaves return unresolved while preserving the comparison. | `licence_below_limit`, `licence_points_missing` |
| 24(2), sentence 1 | Eligibility requires compliance and a year without points. Given compliance and no points found, 11 verified months leave eligibility open, while 12 or 13 suffice. Missing coverage cannot erase known points within the year. | `licence_extension_record`, `licence_extension_months`, `licence_extension_missing` |
| 23, 24(2) | Assume review originally due with this sole route to extension. Without extension the duty remains. Uncertain extension or a reported extension without confirmed eligibility leaves the duty unresolved. | `licence_extension_not_automatic` |

Use the same driver and licence throughout. Unconfirmed identity or conflicting evidence leaves the affected input unresolved. Coverage and due dates require external verification. The cycle exemption for listed vehicles in [licensing rules](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202412/t20241231_3978134.html), Article 72(3), differs from an extension. Verify the observation window separately. Count consecutive full calendar months ending at its endpoint and consider only points within that year. A cleared balance cannot establish a clean record.

The [points rules](https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/gabgz/11186803/index.html) specify 12 points in Article 3. Article 23 also addresses study, payment of fines and the timing of return during concurrent suspension. Both regulations provide context only. The model determines neither actual collection dates nor penalties or rulemaking competence under Article 24(2).
