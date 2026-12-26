---

## Foreign vessels in the territorial sea and consequences of violations

[PRC Law on the Territorial Sea and the Contiguous Zone](https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019569.shtml) (`cn_02_022`, adopted and promulgated on 1992-02-25, effective that day under Article 17).
Module `CnLaw.Semantics.Constitutional.TerritorialSea.Passage`. Theorem prefix `CnLaw.Semantics.TerritorialSea.Passage`.
All facts concern the same foreign vessel and voyage. Unknown facts remain distinct from negative findings, which concern only the specified statutory ground.

| Provision | Decision and boundary | Public theorems |
| --- | --- | --- |
| Art. 6(1)–(2) | Non-military vessels hold the right of lawful innocent passage. Military vessels require Chinese government approval for entry. Both results remain open for planned entry with unknown military status. | `entry_partition` |
| Art. 8(2) | During passage, nuclear propulsion or carriage of nuclear, toxic or other dangerous substances triggers both duties. Missing either the relevant certificates or special precautions suffices for breach. | `specialDuty_iff`, `specialBreach_iff` |
| Art. 10 | A violation during passage by a military vessel or a government vessel used for non-commercial purposes empowers the competent authority to order immediate departure. An Art. 8(2) breach or another violation can supply the ground. | `mayOrderExit_iff`, `specialBreach_exit` |
| Art. 10 | International responsibility of the flag State additionally requires resulting loss or damage. No actual order is required. | `flagResponsibility_iff`, `harm_status` |

**Synthetic comparison.** A non-military foreign government vessel without nuclear propulsion carries only toxic substances during passage. It holds the certificates but takes no special precautions. Non-commercial use permits an exit order. Switching to commercial use removes this Art. 10 power while both special duties remain. In the former case, unresolved harm or causation leaves responsibility open. Confirmed absence of resulting harm defeats this ground. Taking precautions as well rules out this particular breach. Other violations still require inquiry.

**Review scope.** Certificates, special precautions, purpose and causation require external findings. Innocence of a particular passage remains open. Reporting entry or departure under [Art. 54 of the Maritime Traffic Safety Law as revised in 2021](https://www.js.msa.gov.cn/art/2021/9/9/art_842_842.html) is distinct from certification and approval. Independent Norm comparison and legal review remain pending.

**Backfill for Art. 14(2)–(3).** [National audit PR #1716](https://github.com/lean-cn-law/lean-cn-law/pull/1716) (`6a27ed37a8e2`), module and namespace `CnLaw.Findings.NationalAudit.Constitutional`.
`territorialSea_art14_boat_only_bypasses_art13_restriction` isolates a literal trigger difference when only the small boat is in the contiguous zone. It does not establish all grounds for hot pursuit.
`territorialSea_art14_patched_closes_boat_gap` proves a proposed amendment only. Whether the third paragraph extends to this case remains open for review.

## Which limit lies 12 or 24 nautical miles from the baseline?

[PRC Law on the Territorial Sea and the Contiguous Zone](https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019569.shtml), [promulgated and effective on 1992-02-25](https://www.hmo.gov.cn/2026/08/21/ARTInS5t2KUbIfLIDKtC42TK260821.shtml). Module `CnLaw.Semantics.Constitutional.TerritorialSea.Limits`. Theorem prefix `CnLaw.Semantics.TerritorialSea.Limits`.

| Provision | Test | Theorems |
| --- | --- | --- |
| Art. 15 | Verify the applicable baseline published by the PRC Government. A negative finding rejects this input only. The result is pending if publication is unverified or if publication is confirmed but measurements are incomplete. | `measured_iff`, `evidence_gap` |
| Art. 3(2) | Keep every chain in order. Join consecutive points within each chain only. | `segments_cons_chain` |
| Art. 3(2)–(3) | Take the minimum of the distances to the full segments. With publication confirmed, an empty segment list leaves the result pending. | `adjacent_min`, `nearest_iff`, `pending_iff_no_segments` |
| Art. 3(1), (3) and Art. 4(2) | Zero denotes the baseline. The territorial sea and contiguous zone have outer limits at 12 and 24 nautical miles from that same baseline. | `limits_iff` |
| Art. 4(1)–(2) | The contiguous zone extends another 12 nautical miles. With verified publication and a complete survey, its interior requires every segment to be farther than 12 nautical miles and at least one to be closer than 24. | `belt_extent`, `contiguous_iff` |

**Replay.** Compile the four final `example` declarations in `Limits.lean`. At scale 0, compare two complete synthetic surveys with verified publication. A single chain (1, 2) at 24 nautical miles gives the contiguous zone limit. With a second chain (3, 4) at 12 nautical miles, the nearer segment gives the territorial sea limit.

Scale 9 gives ten ticks per nautical mile. With the first segment at 24 nautical miles, second-segment distances of 12, 23.9 and 24.1 give the territorial sea limit, the contiguous zone interior and its outer limit, respectively. For chain 1, 2, 3 and a seaward point, distances of 24.1 and 12.1 nautical miles place the point inside the contiguous zone. A fictitious segment from 1 to 3 at distance 9 would incorrectly place it inside the territorial sea. Numerators 119, 120, 121 and 239, 240, 241 test both limits and their flanks.

**Scope.** Verify the chains, closing edges, baseline or seaward position and segment distances externally. Distances share an exact positive denominator. The model leaves coordinate calculations, landward waters, jurisdiction on either line, control under Article 13 and pursuit under Article 14 open.
