## 实践能力强的专业人员能否担任研究生导师，博士培养还须履行哪些职责？

模块 `CnLaw.Semantics.Administrative.Degree.Supervision`，命名空间 `CnLaw.Semantics.Administrative.Degree.Supervision`。

[《中华人民共和国学位法》](https://qspfw.moe.gov.cn/html/sublaws/20240428/21723.html)（cn_04_079）2024-04-26 通过，依第45条自2025-01-01施行。2026-12-26 对照[全国人大现行有效法律目录第79项](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15)及固定语料。

为一名研究生配备导师时，品行良好、实践能力较强的专业人员即使学术水平待核，也可满足人员条件。单位缺少动态调整机制，仍不能认定该款义务全部履行。模型限普通研究生培养，品行、能力、及时性等由外部评价，不推导受聘权、授予决定或救济结果。

每款登记完整原句。解码时给抽取的行为补回主体、“应当”和句号，另核主体与义务类型。主体错配判为不符，无法识别的行为改写保留待定。

| 条款 | 核查内容 | 定理 |
| --- | --- | --- |
| [31.1](../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L54) | 单位建立保障制度，管理招生、培养、授予及其他适用环节，及时公开信息、接受社会监督并保证质量。 | `quality_iff` |
| [32.1](../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L119) | 同一岗位须实际配备品行良好的教师、科研人员或专业人员，具备较高学术水平或较强实践能力。单位还须建立遴选、考核、监督和动态调整机制。 | `appointment_iff`、`practitioner_route`、`unresolved_role` |
| [32.2](../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L182) | 导师须为人师表、立德树人、关爱学生，指导研究和实践、遵守学术道德和规范、提高学术或专业水平。 | `mentoring_iff` |
| [33.1](../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L239) | 博士单位着眼高层次创新人才，加强授予点建设，加大培养、管理和支持力度，提高授予质量。合查第31条和第32条第1款时，任一必要项确定缺失优先于待核。 | `doctoralUnit_iff`、`unit_pending`、`missing_support` |
| [33.2](../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L287) | 博士导师还须认真履行培养职责、严把关键环节、加强全过程指导、提高培养质量。共同职责齐备但漏把关时，博士、非博士、层次待核分别得到否定、成立、待核。 | `doctoralMentor_iff`、`supervision_cases`、`missed_checkpoint` |
| [33.3](../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L330) | 博士生须努力钻研和实践。认真准备的论文或实践成果至少一件同时满足规范和创新，不能把论文的规范性与实践成果的创新性拼合。 | `doctoralStudent_iff`、`split_work`、`practical_work` |

在仓库根目录核对六款的主体、义务及完整引句，再编译模块和例证。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_079 --articles 31 32 33
lake env lean CnLaw/Semantics/Administrative/Degree/Supervision.lean
```
