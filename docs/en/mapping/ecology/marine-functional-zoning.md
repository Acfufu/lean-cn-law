## Does filing a coastal county’s marine functional zoning plan authorize a change or excuse publication of the whole plan?

Filing alone cannot establish approval to change a designated function. Once the plan is approved, a state secret in one part does not excuse withholding other nonsecret parts.

[Law of the People’s Republic of China on the Administration of the Use of Sea Areas, NPC Standing Committee Gazette](https://wb.flk.npc.gov.cn/flfg/PDF/1460f204a43b464398da60eb2d5fa838.pdf), Presidential Order 61, adopted 2001-10-27, effective 2002-01-01. The [official list as of 2026-08-28](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) identifies the 2001 text. Only Articles 12–14 of the pinned Chinese text `cn_07_013` are tested. Current spatial planning arrangements, agency succession and validity of particular decisions remain external.

Module `CnLaw.Semantics.Ecology.SeaUseRights.Zoning`, namespace `CnLaw.Semantics.SeaUseRights.Zoning`.

| Provision | Test and limits | Witnesses |
| --- | --- | --- |
| 12(1)–(4) | National plans go to the State Council. Coastal provincial plans first need approval on review by their own government before submission to the Council. Coastal cities and counties need prior local government consent, submission to their own provincial government for approval and filing with the Council’s marine department. No extra sequencing between approval and filing is assumed. | `submission_iff`, `submission_negated_iff`, `wrong_recipient`, `filing_status`, `review_first` |
| 13(1), both clauses | The original drafting authority proposes amendments jointly with relevant departments at its level and refers them to the original approving authority. A change to a designated function without approval triggers the prohibition. Verify identities and actual approval independently. | `proposal_iff`, `proposal_negated_iff`, `prohibition_iff`, `prohibition_negated_iff`, `referral_is_not_approval` |
| 13(2) | A need arising from public interest, national defence or major infrastructure such as energy or transport, together with State Council approval, triggers revision according to its approval document. Check existing revisions against that document. No waiver or duplicate approval under paragraph 1 is inferred. | `document_iff`, `document_negated_iff`, `departure_iff`, `departure_negated_iff`, `defence_document`, `no_special_need` |
| 14 with 12(4) | Publication after approval applies part by part except for state secrets. The exception only removes this duty. Actor labels in the extraction for publication and the Article 13 ban do not restrict the text. | `outstanding_iff`, `publication_status`, `mixed_plan`, `filed_county` |

A coastal county obtains prior local consent, submits to its province and files with the marine department. Publication of ordinary parts remains unresolved while approval is unknown. A later amendment proposal may have been referred, yet changing a function without approval still triggers Article 13(1). Original plan approval cannot establish approval for the change.

After approval, part 1 is secret, 2 unresolved, 3 and 4 nonsecret. Only 4 has been published. The confirmed outstanding list is `[3]`. Querying part 2 with `publication.expected` still returns undetermined. An empty list cannot establish compliance. Evidence may be established, negated or undetermined. Verify the tier, document contents, classification and publication records externally. See also [project approvals](marine-project-approval.md) and [sea use rights](sea-area-use-rights.md).

Reproduce at the repository root with dependencies built. Text preflight predicts coverage only. Formal verification requires discovery and generated leaves.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_013 --articles 12,13,14
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_07_013 --articles 12,13,14 --file CnLaw/Semantics/Ecology/SeaUseRights/Zoning.lean --strict
lake env lean CnLaw/Semantics/Ecology/SeaUseRights/Zoning.lean
```
