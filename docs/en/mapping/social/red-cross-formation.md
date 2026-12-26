---

## Does legal personality allow a local or industry Red Cross society to represent the Red Cross Society of China externally or establish honorary offices?

[Red Cross Society Law of the People’s Republic of China](https://wjw.wuxi.gov.cn/doc/2023/02/03/3874847.shtml), Articles 7, 9 and 10. The [NPC catalogue](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23) lists the 2017 revision. Revised 2017-02-24, effective 2017-05-08 under Article 30.

Module and namespace `CnLaw.Semantics.Social.RedCrossSociety.Formation`.

No. Article 10 addresses legal personality. Articles 7(1) and 9 name the national headquarters for these two roles. A local society falls outside both provisions even if the proposed office is unknown. A confirmed office outside the two honorary posts also fails Article 9 with the society’s identity still open. The same distinction applies to a different appointer (`some .other`) and an unknown one (`none`).

A nationwide industry needs a society. Article 7(3) permits formation. After formation, if evidence of lawful acquisition is pending, legal personality remains unresolved. Even with that evidence, the society does not match the representative designated in Article 7(1) or the body named in Article 9. For a proposed honorary vice president at headquarters, an unknown appointing body leaves the appointment unresolved. A confirmed different appointer fails the test.

| Article.paragraph | Scope | Proofs |
|---|---|---|
| 7.1 | National headquarters is established at the national level and represents the Red Cross Society of China externally. | `representation_iff`, `representation_excluded` |
| 7.2 | Territorial formation includes county level and above. Full-time staffing depends separately on actual work needs. | `local_iff`, `local_excluded`, `staffing_iff`, `staffing_excluded`, `county_boundary` |
| 7.3 | A nationwide industry may form a society if needed. Both conditions matter. | `industry_iff`, `industry_excluded` |
| 7.4 | Guidance runs from a superior society to a subordinate one. Peer and reverse directions fail. | `direction_iff`, `direction_excluded` |
| 9.1 | Headquarters may establish the offices of honorary president and honorary vice president. Its council appoints either officeholder. | `creation_iff`, `creation_excluded`, `appointment_rule` |
| 10.1 | Headquarters has legal personality as a social organization. Local and industry societies acquire it according to law. Compare the distinct roles in Articles 7 and 9. | `status_paths`, `status_without_representation`, `status_and_appointment` |

In Article 7(2), `Ordering` compares the locality with county level. In Article 7(4) it compares the two societies in an independently verified hierarchy. Missing or conflicting evidence uses `none` or `undetermined`. A known failure defeats a conjunction. Negative answers concern only the stated grounds. The model leaves delegation, registration, staffing numbers, remedies and actual appointments open. Article 8 governance remains in [Rescue](red-cross-rescue.md).

[Proofs and examples](../../../../CnLaw/Semantics/Social/RedCrossSociety/Formation.lean). To reproduce with project dependencies built, run the following commands at the repository root.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_009 --articles 7,9,10
lake env lean CnLaw/Semantics/Social/RedCrossSociety/Formation.lean
```
