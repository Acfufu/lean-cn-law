---

## How long may a deputy speak a second time, and can an extension give a third turn?

Module and namespace `CnLaw.Semantics.Constitutional.AssemblyProcedure.FloorSpeeches`.

[Articles 55–58 of the Rules of Procedure of the National People's Congress of the People's Republic of China, Gazette p. 397](https://wb.flk.npc.gov.cn/flfg/PDF/6c66e14c2746400999c77f801eccf56f.pdf#page=7) are read in the edition adopted on 4 April 1989 and amended on 11 March 2021. The amendment took effect on 12 March 2021 under [Presidential Order No. 74](https://www.bjrd.gov.cn/zyfb/zt/13jqgrdschybjthdztbd/wjbg/202103/t20210312_2305616.html). This analysis covers that edition of `cn_02_014` only.

A deputy who obtains the executive chair's permission for an impromptu second plenary speech still exceeds the limit at 301 seconds. At a Presidium meeting, a deputy selected by a delegation may speak for 600 seconds on the second turn on the same topic. At 601 seconds the review asks whether the presiding officer authorized that extension and whether its duration was appropriate. Even two affirmative answers give no third turn.

| Provision | What the [model](../../../../CnLaw/Semantics/Constitutional/AssemblyProcedure/FloorSpeeches.lean) checks | Theorems |
| --- | --- | --- |
| Art. 55 | Deputy status and the NPC meeting context determine protection. A departure from the topic does not remove protection. Votes are protected too. | `protection_scope`, `protected_despite_departure` |
| Art. 56 | For a speech, combine deputy status, meeting scope and the negation of relevance. A vote always yields a negative finding on departure. | `departure_status`, `departure_iff` |
| Art. 57 paras. 1–2 | The inclusive plenary limits per person are 600 and 300 seconds. Check advance registration with the Secretariat and ordering by the executive chair. For an impromptu request, check the executive chair's permission. If the route is unknown, retain a shared result and leave disagreement unresolved. Both routes fail beyond the turn or time limit. | `plenary_status`, `plenary_iff`, `temporary_second`, `request_status`, `pending_request_iff` |
| Art. 58 sentence 1 | Presidium members, delegation heads and deputies selected by a delegation count turns per person, meeting and topic. Any listed role suffices for eligibility. Supply the person's prior topic IDs for that meeting. Other topics consume no turns on this topic. The ordinary limits are 900 and 600 seconds, inclusive. | `other_topic`, `presidium_status`, `presidium_iff` |
| Art. 58 sentence 2 | For overtime, check the presiding officer's permission and whether the extension is appropriate. Extensions affect duration alone. Overtime also requires both extension conditions. | `no_third_turn`, `pending_extension` |

For a second plenary speech lasting 300 seconds, suppose the deputy did not register, the executive chair did not assign a speaking order, and the chair granted impromptu permission. The impromptu route passes, the regular route fails, and an unknown route leaves the result undetermined. At 301 seconds both fail. The plenary count is per deputy without a reset for a new topic.

`protection` returns separate findings on immunity and departure from the topic. `requestReview` and `presidium` check the respective procedural and quantitative requirements. Facts may be established, negated or undetermined. Suppose a deputy selected by a delegation takes 601 seconds on the second turn on the same topic at a Presidium meeting. If appropriateness is unresolved, permission alone leaves the result undetermined. An explicit refusal or a finding that the duration is inappropriate rules out the extension. Verify prior turns, whole seconds and topic identity before evaluation. Missing counts cannot be entered as zero. The model sets no uniform extension and decides no substantive topic classification, disciplinary measure or other liability.

From the repository root, run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_014 --articles 55 56 57 58` to compare the pinned text and six extracted records. Run `lake env lean CnLaw/Semantics/Constitutional/AssemblyProcedure/FloorSpeeches.lean` to check the theorems and examples. The [coverage file](../../../../data/semantic_coverage/npc-floor-speeches.json) assigns each theorem to one principal article.

The structured statement for Art. 57 para. 2 covers only the regular procedure. Its quotation also includes the impromptu route. The separate `impromptu` model relies on the latter clause, which cannot be inferred from that structured statement alone. Counts in Art. 57 para. 1 and Art. 58 sentence 1 apply per speaker. The two sentences of Art. 58 have separate projections. The presiding officer grants permission. Text and field checks still require legal review.
