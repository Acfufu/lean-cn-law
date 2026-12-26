---

## Entry and Exit Animal and Plant Quarantine Law, Chapter III — Export quarantine

[Ministry of Commerce text](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=47471) of the PRC Law on the Entry and Exit Animal and Plant Quarantine (effective 1992-04-01, as amended 2009-08-27, `cn_05_011`). Module and namespace: `CnLaw.Semantics.Economic.PlantAnimalQuarantine.Export`.

Articles 20–22 match both `lexifina/china-law@8cfb75cf` and the [Shanghai DRC copy](https://fgw.sh.gov.cn/cmsres/d5/d5efb79e87b3496082e637481da890d1/63f5a7f46dc96c8d08003b274d7068e7.pdf#page=5). A [separate SAMR page](https://www.samr.gov.cn/fgs/zcfg/art/2023/art_d50ec07126d449d7b89e960fe60675c5.html) reads “更改好的” in Art. 22(i) and “有效期的” in (iii). Lean follows the Ministry’s amended text, “更改后的” and “有效期限的” respectively.

| Provision | Test for the same export consignment | Public theorems |
| --- | --- | --- |
| Art. 20 paras. 1–2 | The owner or agent must apply to the port quarantine authority before exit. Animals requiring isolation must undergo quarantine at a designated site. | `filing_iff`, `agent_timing`, `site_iff` |
| Art. 21 | Passing quarantine or passing after treatment supports exit. Customs also checks for a quarantine certificate or a stamp on the declaration. The express prohibition requires failed quarantine and no effective treatment method. | `permission_iff`, `release_iff`, `prohibition_iff`, `anyListed_status`, `prohibition_status` |
| Art. 22(i)–(ii) | After qualification, a new destination triggers a fresh application by the owner or agent only if requirements differ. Repacking and newly consolidating previously unconsolidated goods each suffice independently. | `refile_iff`, `destination_difference`, `consolidation_boundary`, `repacking_suffices` |
| Art. 22(iii) | Pass `expired` to `refile`. Elapsed time must strictly exceed the verified period on the same clock and scale. Supply undetermined if the period is unknown. | `expired_iff`, `expiry_boundary` |

The term mappings cover export objects and filers (Art. 20), qualifying outcomes and release evidence (Art. 21), and the three grounds for refiling (Art. 22). “其他检疫物” is an express category. Unknown classification remains open. The synthetic checks below use anonymous examples or instances of the general theorems.

**Synthetic checks.** For a period of 10 units, 9 and 10 are within time, 11 is late. Zero does not exceed zero. A destination change alone with unchanged requirements does not trigger refiling. Unknown differences leave the result open absent another trigger. After failed quarantine with an effective method available, a certificate alone cannot establish release grounds while treatment results are pending. Contradictory inputs including successful treatment and no effective method can establish both grounds. This calls for fact checking and does not establish a statutory conflict.

**Review.** Art. 21 permission does not automatically populate Art. 22 qualification. Check evidence of qualification after treatment and the effect of refiling on earlier documents. [Implementing regulations](https://xzfg.moj.gov.cn/front/law/detail?LawID=474&Query=), Arts. 33 and 35, address sites and procedures at the exit port following clearance at origin, including reinspection, certificate replacement and consolidation. The model leaves actual clearance open and distinguishes a change of conveyance from repacking.

**Prior work.** For Art. 44 see [PR #1517](https://github.com/lean-cn-law/lean-cn-law/pull/1517), `CnLaw.Findings.NationalZ3Discoveries` (`f9668a8163a3`). `reconsideration_15day_clashes_with_art20` compares days 16–60 on a common clock. `reconsideration_patched_consistent` tests a hypothetical amendment. Both are already registered in `tobacco-monopoly.json` and are cross-referenced only.

## Can a complete entry filing rule out a ban on the entire group of animals?

Module `CnLaw.Semantics.Economic.PlantAnimalQuarantine.Transit`, namespace `CnLaw.Semantics.Economic.PlantAnimalQuarantine.Transit`.

[Ministry of Commerce text of the PRC Law on the Entry and Exit Animal and Plant Quarantine](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=47471), Articles 23–25. Article 50 sets the original effective date at 1992-04-01. We use the 2009-08-27 amendment. The Ministry displays both sentences of Article 23 together. The [State Administration for Market Regulation text](https://www.samr.gov.cn/fgs/zcfg/art/2023/art_d50ec07126d449d7b89e960fe60675c5.html) and the pinned text for `cn_05_011` show two paragraphs.

A carrier presents both documents to the port quarantine authority on entry. Even if one animal passes inspection, detection in the group of an infectious or parasitic animal disease on the Article 18 list bars the entire group from transit. The model retains both grounds for review. Feed contamination alone does not establish a group ban. Neither filing nor that pass establishes actual clearance.

| Provision | Test | Public theorems |
| --- | --- | --- |
| Art. 23(1)–(2) | Animal transit requires prior consent of China's national animal and plant quarantine authority and compliance with both the designated port and route. The conveyance, containers, feed and bedding must each comply with Chinese quarantine rules. | `itinerary_status`, `wrong_route`, `loading_status` |
| Art. 24 | For animals, plants, their products and other quarantine objects in transit, the carrier or escort must hold both the waybill and the certificate issued by the exporting country or region's government quarantine authority at the same filing. The extracted action ends at entry filing. A separate port rule checks the final clause on no repeat quarantine at exit. | `filing_status`, `entry_positive`, `entry_negative`, `split_documents`, `port_distinction` |
| Art. 25(1) | Detection and listing must concern the same disease. Detection of an unlisted disease cannot be combined with a negative test for a listed disease to bar transit. | `group_positive`, `group_negative`, `grounds_status`, `one_finding_blocks_group` |
| Art. 25(2) | Pest or disease contamination of feed gives three alternatives, treatment, denial of transit or destruction. No listing condition is added. The model selects no measure. Unresolved contamination leaves the response pending. A negative finding rules out this trigger alone. | `feed_options` |
| Art. 25(3) | Carcasses, excreta, bedding and other waste require handling as prescribed by the quarantine authority. Unauthorized dumping is forbidden. Extracted carrier and owner labels do not delimit liability. | `disposal_status` |

**Reproduction and limits.** Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_011 --articles 23-25` from the repository root to inspect eight records. Compile `CnLaw/Semantics/Economic/PlantAnimalQuarantine/Transit.lean` to replay the synthetic examples. Two filers each missing a different document fail the test if the record is exhaustive. If another filing remains possible, the result stays open. One complete filing or one listed finding settles its respective ground even with outstanding evidence. Empty records alone do not establish absence. Unauthorized dumping defeats compliance even when prescribed handling is unresolved. Listing, group membership, inspection results and authorization require external evidence. Articles 26–27 on non-animal objects and opening or unloading, sanctions, remedies and treaty applicability are outside this model.
