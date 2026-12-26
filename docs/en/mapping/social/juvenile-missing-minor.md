## When must a host report a runaway and where should responders escort the minor?

[Law of the People’s Republic of China on the Prevention of Juvenile Delinquency](https://wb.flk.npc.gov.cn/flfg/PDF/9dd139bb19f64da1834dec8180fa653c.pdf), Articles 35–36, revised 2020-12-26 and effective 2021-06-01 under Article 68 (`cn_06_013`). Module and namespace `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor`.

Use one incident involving a confirmed minor. Verify each actor’s role separately. For a runaway staying with a host, record the host’s contact attempts first. If neither contact can be reached, prompt police reporting is due. Check receipt independently. Responders who then reach both contacts still owe protection and notice. If return is necessary, escort home or to school applies.

`none` means confirmed absence of an applicable school. Use `some .undetermined` for unresolved contact, including an inconclusive attempt. Enter boarding status separately. The outputs test duties, leaving compliance, necessity, timeliness, actual safety and remedies for separate review. These articles set no numeric deadline.

| Article and paragraph | Test | Theorem |
| --- | --- | --- |
| [35(1)](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L192) | Parents or other guardians and the boarding school must search promptly. Reporting to police also requires necessity. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.search_exact` |
| [35(1)](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L201) | A minor runs away with a reason and has no overnight absence. Search still applies if lack of cause modifies only overnight absence. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.scope_difference` |
| [35(2)](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L208) | Compare failure to reach all applicable contacts with failure to reach any one of them. Only the guardian matters when no school applies. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.contact_exact` |
| [35(2)](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L219) | The host must promptly contact the guardian and the school. Failure triggers prompt police reporting without the first paragraph’s qualifiers. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.host_exact` |
| [35(2)](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L227) | The school is unreachable and the guardian’s status is unknown. Reporting is pending under the all-failed test and due under the any-failed test. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.partial_contact` |
| [36](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L234) | Upon discovery or receipt of a report, police, public venue managers and other covered responders must promptly protect the minor effectively and notify the guardian and boarding school. Escort home or to school depends on necessity. Failed contact triggers escort to a relief and protection institution. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.response_exact` |
| [36](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L244) | Street exposure alone falls outside both paragraphs of Article 35. Receipt suffices for protection. When both contacts fail, relief escort applies even if return is unnecessary. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.street_report` |
| [36](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L257) | A duty to report does not prove receipt. Once responders reach both contacts, the host’s earlier failures do not trigger relief escort. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.fresh_contacts` |
| [36](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L265) | After discovery the guardian is reached but the day school is unreachable. The school affects escort analysis even though it is outside the boarding school notice rule. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.destination_split` |
| [36](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L275) | If relief takes priority, an established relief duty excludes simultaneous return. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.relief_excludes_priority_return` |
| [36](../../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L285) | Unknown school contact may leave both destinations pending while protection remains due. | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.pending_destination` |

Article 35(1) tests lack of cause for both events (`both`) or overnight absence alone (`overnightOnly`). Article 35(2) tests whether every applicable contact is unreachable (`allFailed`) or at least one is (`anyFailed`). Article 36 uses the responder’s own contact results. Each pair compares readings of a single phrase. The statute does not enumerate these options. Read `returnCondition` and `escortToRelief` independently. Only `returnIfReliefFirst` assumes relief priority. No interpretation is adopted by default. To reproduce, run

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_06_013 --articles 35 36 --file CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean
lake env lean CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean
```
