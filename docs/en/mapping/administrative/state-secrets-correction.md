## When must the secrecy authority give notice or refer responsible personnel for action?

Module `CnLaw.Semantics.Administrative.StateSecrets.Correction`, namespace `CnLaw.Semantics.StateSecrets.Correction`.

[Law of the People’s Republic of China on Guarding State Secrets, Articles 50, 54 and 65](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_4870c40a6f8249389684d03786d41639.html). Second revision on 2024-02-27, effective 2024-05-01. The single paragraphs of Articles 50 and 54 match the pinned Chinese text of `cn_04_013` (8cfb75cf).

If the secrecy authority discovers improper declassification, it must promptly notify the body concerned to correct it. Failure to comply with that notice alone cannot justify referring its leaders for action. Separately check whether the body failed to discipline a violator as required by law and refused to correct that disciplinary failure.

| Provision | Test | Theorems |
| --- | --- | --- |
| 50(1) | If the secrecy authority discovers improper classification, change or declassification of a state secret, it must promptly notify the body concerned to correct it. Only three negative findings rule out this duty. With no positive finding and at least one unknown, the result remains open. | `secrecy_notice_iff`, `no_notice_iff`, `pending_notice_iff` |
| 54(1), first clause | The secrecy authority must recommend correction if the person violated state secrecy rules and the body failed to impose discipline as legally required. Either negative defeats this basis. Remaining incomplete evidence leaves it open. | `advice_status` |
| 54(1), second clause | Referral requires a violation, failure to impose discipline as required and refusal to correct that failure. If only refusal is unresolved, the authority must recommend correction while referral remains open. | `referral_iff`, `no_referral_iff`, `pending_referral_iff` |
| 54(1), second clause | Check each proposed referral for its trigger, recipient and individual responsibility. Either the immediately superior organ or the supervisory organ qualifies. Use `some .other` only when both roles are ruled out. Use `none` for an unresolved recipient. With all other requirements met, the former rules out the proposal and the latter leaves it open. Leaders of the body concerned must bear responsibility. For a confirmed leader with no direct responsibility, unresolved leadership responsibility leaves the result open even when all other conditions hold. Directly responsible persons need no leadership role. | `proposal_iff`, `proposal_negated_iff`, `proposal_pending_iff` |
| 50 and 54 | Discovery of improper declassification still requires notice when the disciplinary failure is ruled out. When an improper change is discovered, the other two findings remain open and the disciplinary failure is established for a violation, both notice and recommendation are required. Referral then depends on refusal to correct that failure. | `notice_only`, `concurrent_duties` |

Articles 57(2) and 58(1) separately address persons to whom disciplinary sanctions do not apply. Lack of a sanction alone does not establish a breach of a duty to discipline.

Unresolved or conflicting evidence remains undetermined. Silence alone cannot establish refusal. Promptness has no assigned day count here. Discipline requirements, refusal, individual responsibility and jurisdiction need independent findings. A qualifying proposal establishes neither completed action nor a particular sanction.

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_013 --articles 50,54` to inspect text and fields. With dependencies built, run `lake env lean CnLaw/Semantics/Administrative/StateSecrets/Correction.lean` to reproduce the proofs, one cross-article example and four referral examples (including all three states of leadership responsibility).
