## 人民检察院组织法中任免程序、员额管理与初任审核的否定条件

[《中华人民共和国人民检察院组织法》](https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml)（2019-01-01 起施行的版本，`cn_02_004`）

模块与命名空间均为 `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence`。

一份地方检察长任免材料缺少上级批准记录，能否认定程序不齐？如果已经查明没有报请，判断如何变化？

把院别和职务的适用范围与各项程序分别核对。原有成立条件无法单独区分资料待核与已确认缺少必要步骤。这里还分别核对最高检与地方员额管理、任职条件与初任审核，防止从一项结果推断另一项。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Constitutional/Procuratorate/Personnel.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第37条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L14) | 最高检任免 | 范围已核，检察长查全国人大选举或罢免，另三职查提请及常委会任免。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.national_negated_iff` |
| [第38条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L22) | 通常地方院检察长 | 范围已核后，本级人大、报请、上级检察长提请、相应常委会批准任一被否定即不齐。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.local_chief_negated_iff` |
| [第38条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L29) | 通常地方院其他三职 | 只查本级提请与常委会任免，不把上级批准带入这三职。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.local_nonchief_negated_iff` |
| [第38条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L35) | 分院四职 | 分院范围已核后，省级检察长未提请或同级常委会未任免，均足以否定。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.branch_negated_iff` |
| [第38条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L41) | 未报请与报请待核 | 本级人大程序已核，上级提请与批准未明。未报请足以否定，报请不明只能待核。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.report_and_approval_gap` |
| [第39条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L48) | 撤换权限的边界 | 权限和下级关系已确认后，单就检察员职务或没有本级检察长建议，均不能援用第二款。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.replacement_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L54) | 两组员额材料 | 最高检的商议、确定与地方总量控制、动态管理分查，各自在范围确认后才可否定。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.quota_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L63) | 地方总量控制未落实 | 地方总量控制已否定，即使动态管理待核，也不影响最高检单独合格的结论。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.independent_quota_failures` |
| [第42条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L68) | 资格与初任审核 | 资格或其他条件欠缺即否定第一项。只有初任且明确未经审核才否定第二项。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.selection_negated_iff` |
| [第42条](../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L74) | 初任身份未确认 | 尚不清楚是否初任。明确未审时第二项待核，已审时成立，均不改变资格项。 | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.unresolved_first_appointment` |

每次只查一项职务，院别、机关权限、上下级关系、步骤顺序、材料真实性及其他法定任职条件由外部核实。范围未确认时沿用原模型的待核处理。第39条只查第二款授权，第41条不计算员额数，第42条只查第一款前两句。结果不推定任免效力。
