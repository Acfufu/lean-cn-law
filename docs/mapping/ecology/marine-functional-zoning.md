## 沿海县海洋功能区划已备案，能否改变海域功能并整份不公布？

仅凭备案，不能认定改变海域功能已经获批。区划获批后，即使部分内容涉及国家秘密，其余不涉密部分仍须向社会公布。

[《中华人民共和国海域使用管理法》全国人大常委会公报文本](https://wb.flk.npc.gov.cn/flfg/PDF/1460f204a43b464398da60eb2d5fa838.pdf)，主席令第六十一号，2001-10-27 通过，2002-01-01 施行。[截至 2026-08-28 的有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列 2001 年通过版。仅核固定版 `cn_07_013` 第12至14条，不判断现行国土空间规划衔接、机关承继或个案批复效力。

模块 `CnLaw.Semantics.Ecology.SeaUseRights.Zoning`，命名空间 `CnLaw.Semantics.SeaUseRights.Zoning`。

| 条款 | 判断和边界 | 见证 |
| --- | --- | --- |
| 12(1)–(4) | 全国报国务院。沿海省级须先经本省级政府审核同意再报国务院。沿海市县先经本市县政府审核同意、报所在省级政府批准，另报国务院海洋行政主管部门备案。未设批准与备案间的额外时序。 | `submission_iff`、`submission_negated_iff`、`wrong_recipient`、`filing_status`、`review_first` |
| 13(1) 前后段 | 修改核原编制机关会同同级有关部门提出方案、报原批准机关批准。实际改变区划确定的功能且未经批准才命中禁令。报送不证明实批，原批准机关身份另核。 | `proposal_iff`、`proposal_negated_iff`、`prohibition_iff`、`prohibition_negated_iff`、`referral_is_not_approval` |
| 13(2) | 公共利益、国防安全、大型能源交通等基础设施建设任一导致改变需要，且经国务院批准，须依批准文件修改。对已修改文本再核有无偏离。不从该款推出第一款手续当然豁免或重复审批。 | `document_iff`、`document_negated_iff`、`departure_iff`、`departure_negated_iff`、`defence_document`、`no_special_need` |
| 14，联查12(4) | 经批准后逐部分向社会公布，涉及国家秘密的部分除外。例外仅排除此项义务。抽取中的编制机关和第13条禁令的“任何单位”只用于对照，不据此增限主体。 | `outstanding_iff`、`publication_status`、`mixed_plan`、`filed_county` |

某沿海县已获本级政府审核同意，报所在省政府并完成备案。即使手续齐备，实批未查明时，普通部分的公布义务仍待定。另有修改方案已报，若未经批准即改变海域功能，命中第13条第1款禁令。原区划获批不能替代对改变的批准。

确认区划获批后，部分 1 涉密、2 待定、3 和 4 不涉密，仅 4 已公布。`outstanding.expected` 返回 `[3]`，表示已确认应公布且尚未公布的部分。部分 2 用 `publication.expected` 单查仍待定。清单为空不能证明全部合规。各事实取成立、否定、待定，层次、文件内容、定密及公布记录须外部核定。项目用海审批与权利人改变用途另见[申请审批](marine-project-approval.md)和[海域使用权](sea-area-use-rights.md)。

在已构建依赖的仓库根目录复现。预检只预测文本覆盖，正式结论以自动发现和生成叶核验为准。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_013 --articles 12,13,14
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_07_013 --articles 12,13,14 --file CnLaw/Semantics/Ecology/SeaUseRights/Zoning.lean --strict
lake env lean CnLaw/Semantics/Ecology/SeaUseRights/Zoning.lean
```
