## 部门将履职所得信息另作他用，哪些人员应受处分？

模块 `CnLaw.Semantics.Economic.Cybersecurity.OfficialDiscipline`，命名空间 `CnLaw.Semantics.Cybersecurity.OfficialDiscipline`

[《中华人民共和国网络安全法》](https://www.cac.gov.cn/2025-12/29/c_1768735112911946.htm)（`cn_05_048`）于2025年10月28日修正，[此次修正自2026年1月1日起施行](https://www.cac.gov.cn/2025-10/29/c_1763461514706581.htm)。第32条和第75条三款正文及标点与固定语料一致。

以同一部门、同一被审查人和待查行为为单位。假设有关部门把履行网络安全保护职责时取得的信息同时用于维护网络安全的需要和另一已认定的其他用途。即使犯罪定性待核，已确认负其他直接责任的人仍符合第75条第1款。若该人只是普通工作人员，已排除两类直接责任，但已认定滥用职权，则犯罪定性待核时第2款待核，确认尚不构成犯罪时第2款成立。

| 条款与投影 | 逐人判断 | 定理 |
| --- | --- | --- |
| 32.1 `purposeProjection` | 网信部门或有关部门、履行上述职责中取得、存在其他用途三项均须成立。仅用于维护网络安全的需要或未使用均排除此项违反。 | `misuse_iff` |
| 75.1 `directProjection` | 第32条违反成立，且本人为直接负责的主管人员或其他直接责任人员，依法给予处分。 | `direct_iff` |
| 75.2 `staffProjection` | 该部门工作人员玩忽职守、滥用职权、徇私舞弊任一成立且尚不构成犯罪，依法给予处分。无需证明信息另作他用。 | `staff_iff` |
| 75.1–2 | 任一款成立即有依据，两款均排除才否定，其余待核。 | `discipline_iff` |
| 75.1–2 | 其余事实不变，专作他用与两种用途并存的处分依据判断相同。未使用与仅用于维护网络安全需要的判断也相同。 | `purpose_completions` |
| 75.1 | 所涉部门履职所得信息兼作他用，本人负其他直接责任时，无论犯罪定性如何，第1款已提供处分依据。 | `mixed_direct_suffices` |
| 75.2 | 所涉部门仅将信息用于维护网络安全的需要，工作人员滥用职权已确认，构罪待核时，本条汇总结果待核。 | `pending_crime` |
| 75.1–2 | 所涉部门工作人员两类直接责任均排除、徇私舞弊已确认时，无论用途如何，尚不构成犯罪则有处分依据，构成犯罪则本条两款均排除，构罪待核则汇总待核。 | `separate_bases` |

`CaseFacts` 的用途取 `some .mixed` 或 `some .otherOnly` 表示查明有其他用途。已排除其他用途时，未使用记作 `some .unused`，仅用于维护网络安全的需要记作 `some .needOnly`。若只查清有无其他用途，可分别代入同组两种可能。是否存在其他用途尚不清楚用 `none`。各身份、取得场合、失职事由和构罪判断由外部提供，未知用 `.undetermined`。模型不从职务推定直接责任，不认定犯罪，不选择处分种类或叠加次数。否定仅排除所问依据。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_048 --articles 32,75`，依次核对 i_41、i_102、i_103。用 `lake env lean CnLaw/Semantics/Economic/Cybersecurity/OfficialDiscipline.lean` 复验定理与例子。
