## Who faces discipline when a department uses information for another purpose?

Module `CnLaw.Semantics.Economic.Cybersecurity.OfficialDiscipline`, namespace `CnLaw.Semantics.Cybersecurity.OfficialDiscipline`

The [Cybersecurity Law of the People’s Republic of China](https://www.cac.gov.cn/2025-12/29/c_1768735112911946.htm) (`cn_05_048`) was amended on 28 October 2025. [The amendment took effect on 1 January 2026](https://www.cac.gov.cn/2025-10/29/c_1763461514706581.htm). All three paragraphs of Articles 32 and 75 match the pinned text, including punctuation.

Consider one department, one person and the conduct under review. A covered department uses information obtained while performing its cybersecurity protection duties both to meet a cybersecurity need and for an established outside purpose. A person confirmed to bear other direct responsibility falls within Article 75(1) even while criminal classification is pending. For a staff member with neither direct role and a finding of abuse of power, Article 75(2) remains pending until the criminal question is resolved. A finding that the conduct falls short of a crime establishes that basis.

| Provision and projection | Individual assessment | Theorems |
| --- | --- | --- |
| 32.1 `purposeProjection` | A cyberspace administration or other relevant department must have obtained the information in those duties and used it for another purpose. Non-use and exclusive use for the stated need both exclude this breach. | `misuse_iff` |
| 75.1 `directProjection` | An Article 32 breach entails discipline according to law for the supervisor directly in charge and other directly responsible persons. Either role suffices for the individual. | `direct_iff` |
| 75.2 `staffProjection` | Staff of a covered department face discipline according to law for any of neglect of duty, abuse of power or malpractice for personal gain where the conduct falls short of a crime. Misuse of information is unnecessary. | `staff_iff` |
| 75.1–2 | Either established basis suffices. Both must be excluded for a negative result. All other combinations remain pending. | `discipline_iff` |
| 75.1–2 | With all other facts fixed, adding a cybersecurity use leaves the overall assessment unchanged within each pair (outside use alone or mixed use, non-use or use solely for the stated need). | `purpose_completions` |
| 75.1 | If a covered department puts information obtained in those duties to mixed use and the person bears other direct responsibility, the first basis suffices regardless of criminal classification. | `mixed_direct_suffices` |
| 75.2 | Where a covered department uses the information solely for that need and a staff member has abused power, pending criminal classification leaves the overall result pending. | `pending_crime` |
| 75.1–2 | For a staff member of a covered department with neither direct role and an established finding of malpractice for personal gain, any use finding yields the same rule. The overall result is positive if the conduct falls short of a crime, negative if it constitutes one and pending if unresolved. | `separate_bases` |

In `CaseFacts`, both `some .mixed` and `some .otherOnly` establish outside use. When outside use is excluded, use `some .unused` for non-use and `some .needOnly` for exclusive use for the stated need. If only the presence or absence of outside use is known, evaluate both possibilities in the corresponding pair. Use `none` when outside use itself remains uncertain. Supply external findings on status, acquisition, misconduct and criminal classification, using `.undetermined` for unresolved facts. The model infers no direct responsibility from rank, determines no crime and selects no type or number of sanctions. A negative result excludes only the basis tested.

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_048 --articles 32,75` to inspect i_41, i_102 and i_103 in order. Run `lake env lean CnLaw/Semantics/Economic/Cybersecurity/OfficialDiscipline.lean` to reproduce the proofs and examples.
