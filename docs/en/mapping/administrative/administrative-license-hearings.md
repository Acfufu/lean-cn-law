## Must the authority hold a licensing hearing if the applicant requests it on day six?

The [Administrative Licensing Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_3f97055b34d241dbaba5d4a81757901f.html) (cn_04_043) took effect on 2004-07-01. This model uses the revision effective 2019-04-23.

Module `CnLaw.Semantics.Administrative.Licensing.HearingRoutes`, namespace `CnLaw.Semantics.Administrative.Licensing.HearingRoutes`.

The record distinguishes confirmed absence, a verified filing with its elapsed count, and unresolved evidence. These are evidence states used for the calculation.

If a law, regulation or rule already requires a hearing, the authority must still announce and hold it. In another case, the licence directly affects substantial interests between the applicant and another person. The applicant requests a hearing on day six, but the interested party requests one on day five from their own notice. The latter triggers the duty to organize a hearing within twenty days.

| Provision | Separate checks | Theorem |
|---|---|---|
| Article 46 | Apart from express mandates, a major matter involving the public interest triggers announcement and a hearing when the authority considers a hearing necessary. | `public_route_iff` |
| Article 47(1) | Check the five-day period for each person. Confirmed absence of a request to date is distinct from an unresolved record and does not establish loss of the right. | `timely_iff` |
| Articles 46 and 47(1) | Directly affected substantial interests require advice of hearing rights before the decision. Either person's timely request then triggers the twenty-day duty. Concurrent grounds do not imply two hearings. | `duties_iff` |
| Article 82 | Deduct verified nonworking days including statutory holidays for the authority. Missing records or exclusions exceeding elapsed days give an unresolved result. Equal counts give zero. | `workdays_exact` |
| Articles 47(1) and 48(1)(i) | Twenty-two days less two meets the organization limit. Eight days of notice less two leaves six working days, short of seven. Announcing the schedule separately depends on necessity. | `timing_exact` |
| Articles 46–48 | A second person filing on day five can trigger the duty despite a day-six request. Organization time and notice lead time are checked separately. | `request_and_notice_boundaries` |

The model covers one applicant and one interested party. A confirmed route suffices even if the other is unresolved. Supply each request interval counted from that person's notice under the applicable rule. Uncertain notice, chronology or counting rules stay unresolved. Article 82 governs the authority's periods here.

Timing checks concern an Article 47 duty already triggered, a hearing already organized and notice already given to one required recipient. The endpoints, adjusted calendar and inclusion of time and place in the notice are verified externally. Failure to notify, costs, remaining procedures and validity of the final decision require separate review.
