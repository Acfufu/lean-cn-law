---

## Approval of firefighters’ initial ranks, promotions and disciplinary reductions

[PRC Regulations on Fire and Rescue Ranks](https://www.mem.gov.cn/fw/flfgbz/201810/t20181026_231786.shtml), adopted 26 October 2018, effective 27 October 2018 under Article 28 (`cn_04_068`).
Module `CnLaw.Semantics.Administrative.FireRescueRank.Approval`, theorem namespace `CnLaw.Semantics.FireRescueRank`.

The model covers firefighters only. Initial awards and promotions use the target rank. Disciplinary reductions refer to the original rank. Each authority denotes the principal head. Command bodies are those for fire rescue and forest firefighting under the State Council’s emergency management department. Affiliation, institutional identity and office must be verified separately.

| Tier (Art. 9) | Rank | Initial award (Art. 17) | Promotion to rank (Art. 21) |
|---|---|---|---|
| Senior | 消防长 classes 1–3 | Command bodies | Command bodies |
| Intermediate | 消防士 classes 1–2 | Corps-level unit | Corps-level unit |
| Junior | 消防士 classes 3–4 | Corps-level unit | Detachment-level unit |
| Junior | Probationary firefighter | Corps-level unit | Unlisted target |

| Article | Theorem | Scope |
|---|---|---|
| 9 | `tier_partition` | Eight ranks fall into three tiers. |
| 17 | `initial_partition` | Each initial award has the authority shown above. |
| 21 | `promotion_partition` | The promotion table lists no authority for promotion to probationary firefighter. |
| 17 and 21 | `distinct_authorities_iff` | Only classes 3 and 4 of 消防士 have two listed but different authorities. |
| 17 and 21 | `junior_boundary` | The examples compare probationary rank and classes 4, 3 and 2. An unlisted target does not inherit the initial-award authority. This alone establishes no procedural defect. |
| 25(1) and (2) | `reduction_partition` | Disciplinary demotion or removal from office requires a corresponding reduction except for probationary firefighters in this sequence. The exemption for class 4 command officers does not extend to class 4 firefighters. Other sanctions do not trigger this rule. |
| 25 | `reduction_boundary` | On removal from office, probationary firefighters are exempt. For class 4 firefighters the duty survives missing evidence of the original authority. |

- **For legal review** — How should the original approval authority be established for classes 3 and 4 of 消防士? For class 4, supplying the initial-award or promotion entry yields a corps or detachment head respectively. The model carries forward the externally verified authority without choosing a default table or treating the actual signatory as legally competent. The procedural difference alone establishes neither competing interpretations nor a legislative defect.

Service time, eligibility, size of reduction and lawfulness of individual sanctions are outside scope. Source edition keys align with the authoritative adoption edition `2018-10-26` (effective `2018-10-27`) with typed text-to-rule verification projections wired; human legal review remains pending.

## Can two different offences together cancel a rank retained on retirement?

Module `CnLaw.Semantics.Administrative.FireRescueRank.FireRescueLifecycle`, theorem namespace `CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.FireRescueLifecycle`.

Under [Articles 23 and 26 of the Regulations](https://www.mem.gov.cn/fw/flfgbz/201810/t20181026_231786.shtml), consider two offences. The first occurred before retirement and drew fixed-term imprisonment. The second occurred after retirement and drew a lesser penalty without deprivation of political rights. Neither satisfies Article 26(2) on its own. Moving the first offence after retirement changes the result even if both judgments were already delivered after retirement.

| Provision and projection | What the model checks | Theorem |
| --- | --- | --- |
| 23(1) `art23p1NormProjection` | Retirement initially preserves rank. The model tests whether that result survives the referral in 26(2). | `art23_continuing_retention_iff` |
| 23(2) `art23p2NormProjection` | Statutory exit, transfer out, resignation and dismissal each preclude retention. Dismissal alone does not establish disciplinary expulsion. | — |
| 26(1) `art26p1NormProjection` | Expulsion is an independent ground in the active-service model. For a crime, deprivation of political rights or a sentence at least as severe as fixed-term imprisonment suffices. | — |
| 26(2) `art26p2NormProjection` | The model requires the offence to occur strictly after retirement and the sentence to concern that offence. | `art26_retired_case_iff` |
| 26(2) | One qualifying offence suffices. Exclusion requires a complete file and every case ruled out. All remaining cases are unresolved. | `art26_same_case_required` |
| 26(2) | With completeness fixed, inserting a pre-retirement offence anywhere leaves the referral result unchanged for any sentence. | `art26_before_retirement_invariant` |

Each `RetirementCase` records one offence. The caller verifies the facts, order of events and the sentence lawfully imposed for that offence. Use `none` for uncertain order, including a shared date with no finer evidence. Use `some .eq` only for known simultaneity or, in the sentence field, fixed-term imprisonment itself. A confirmed case can trigger the referral even with missing files.

If the link between an offence and a penalty is unclear, use `undetermined` for the affected deprivation finding or `none` for the sentence comparison. The same-offence reading and strict timing test await legal review.

`continuingRetentionModel` tests only this referral against Article 23. If the reason for departure is unknown, evaluate cases conditionally on retirement. A qualifying case then excludes retention under either branch without establishing the reason for departure. Earlier offences, prior cancellation, procedural remedies and the validity of judgments require separate review.

Reproduce the four clauses with `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_068 --articles 23 26`. Run `lean CnLaw/Semantics/Administrative/FireRescueRank/FireRescueLifecycle.lean` with built dependencies for the proofs and paired examples. The [NPC catalogue as of 28 August 2026](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists the 2018 enactment.
