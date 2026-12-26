## Who investigates a statistics violation, and where can a party seek reconsideration?

Module `CnLaw.Semantics.Economic.Statistics.EnforcementReview`, namespace `CnLaw.Semantics.Economic.Statistics.EnforcementReview`

[Statistics Law of the People’s Republic of China](https://www.stats.gov.cn/xxgk/zcfggz/tjfl2020/202410/P020241211632705411409.pdf) (Articles 36, 49 and 51, pages 9 and 14). Under [Presidential Order No. 31](https://www.stats.gov.cn/gk/tjfg/tjfl/202409/t20240920_1956601.html), the amendments took effect on 2024-09-13. The [official explanation](https://www.stats.gov.cn/gk/tjfg/tjfl/202410/t20241024_1957127.html) confirms that unchanged provisions retain their original effective date of 2010-01-01 under Article 53.

For a violation in a survey run by a dispatched agency, identify the organizer from the survey record and the issuing authority from the penalty decision. A party challenging a penalty issued by that agency can seek reconsideration from the National Bureau of Statistics or pursue administrative litigation as provided by law. If the issuer is a county government statistical agency, both options remain. Article 49 supplies no specific reconsideration destination for that case.

For individual enforcement inquiries under Article 36(1) and (2), the table assumes that no law or administrative regulation supplies a different rule for the matter in question. Nationwide oversight is a separate function.

| Article and proof | Test | Theorem |
| --- | --- | --- |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L180) | Paragraph 3 refers the case to an applicable special rule. Uncertain applicability calls for further inquiry. | `priority` |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L185) | Under paragraph 1, nationwide oversight stands independently of the major-case ground. | `national_scope` |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L190) | Paragraph 2 requires a local occurrence outside the dispatched survey exception. A known occurrence elsewhere rules out this ground. | `local_iff` |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L198) | The territorial ground remains pending exactly when the survey exception is ruled out but location is unknown, or the exception is unresolved and an occurrence outside the area has not been established. Neither case reopens paragraph 3. | `local_pending_iff` |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L204) | The paragraph 2 proviso identifies the particular dispatched agency that organized and carried out the survey. | `organizer_identity` |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L208) | A known dispatched survey with an unidentified organizer displaces the territorial default while leaving branch identity open. | `partial_origin` |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L215) | A major case in agency 7’s survey retains the national and agency 7 grounds and excludes agency 8. | `concurrent_grounds` |
| [Art. 49](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L274) | A party challenging an administrative penalty by an Article 51 agency has both options. Only a dispatched survey agency’s penalty triggers the named recipient. If only membership is confirmed, the recipient remains pending. | `options_iff` |
| [Art. 49](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L287) | Either a disproved challenge condition or a known issuer outside the definition defeats this article’s trigger. | `outside_iff` |
| [Art. 49](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L293) | Distinguish uncertain eligibility from uncertainty about the recipient alone. | `pending_iff` |
| [Art. 49](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L301) | Compare unknown scope, confirmed membership and established exclusion. | `partial_issuer` |
| [Art. 49](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L309) | Hold the organizer fixed. A dispatched issuer points to the National Bureau of Statistics for reconsideration. The sentence names no recipient for a local issuer. | `decision_controls` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L229) | The definition covers the National Bureau of Statistics, its dispatched survey agencies and local government statistical agencies at county level or above. | `covered_iff` |

The inputs require external findings on major-case status, territorial connection, survey origin, applicable laws or administrative regulations and the actual decision. The agency number tests identity only. Overlapping grounds leave coordination open. This model does not decide penalty validity, admissibility, prior reconsideration requirements or deadlines.

Reproduce the source comparison with `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_003 --articles 36 49 51`. Check `CnLaw.Semantics.Economic.Statistics.EnforcementReview` with Lean. Compare records i_62–64, i_85[0–1] and i_87 with the six projections in source order.

For Article 36(2), the authority label describes territorial competence. The exception retains the organizer’s responsibility. In paragraph 3 the department investigates, while a law or administrative regulation supplies the special rule. The full Article 51 mapping keeps the definition specific to this Law.

The four additional mappings pair the statutory language with national functions, territorial and survey cases, referral and relief following a dispatched agency’s decision. The number 7 is a sample identity. Unresolved evidence and results outside the provision describe the state of the inquiry. They do not create new legal categories.
