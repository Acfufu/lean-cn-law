## 公务、教学和公共服务用语用字要求的否定与待核

[《中华人民共和国国家通用语言文字法》](https://edu.sh.gov.cn/yywz_zcfg_flfg/20260320/109b01d724c64609af1dcae8c8510a68.html)（2026-01-01 起施行的版本，`cn_02_036`）

模块与命名空间均为 `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence`。

电台需要使用外语播音，审批记录还没调到，能否断言审批欠缺？公共标示上规范汉字的使用情况与主次证据互相冲突时，应当怎样处理？

逐项核对公务例外、教学与教材、出版注释、播音审批、标示用字、数字载体和岗位培训。区分要求是否触发、缺项能否证实和证据冲突需要复核三类问题。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第10条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L15) | 公务另有规定 | 机关、公务和特别规定三项都获证，才否定直接按一般条款提出要求。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.default_displaced_iff` |
| [第11条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L20) | 教学范围 | 机构两类均排除或教学用途被否定，即可否定教学组合，教材证据不影响此列。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.instruction_excluded_iff` |
| [第11条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L26) | 教材范围 | 教材列另查该机构是否使用所问教材，教学用途证据不能代替教材使用事实。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.textbook_excluded_iff` |
| [第12条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L32) | 出版注释 | 非中文出版物或不需要使用外国语言文字时，本款注释要求的触发条件为否。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.annotation_excluded_iff` |
| [第13条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L36) | 外语播音审批 | 两类播音主体都排除或无外语播音需要时否定审批要求，批准结果不改变要求。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.approval_excluded_iff` |
| [第13条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L42) | 能否认定审批欠缺 | 无审批要求或已批准均能排除欠缺，仅查不到批准记录不能等同欠缺。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.missing_approval_excluded_iff` |
| [第13条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L48) | 审批记录待补 | 已确认须审批时，审批事实待核严格对应欠缺事实待核。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.missing_approval_pending_iff` |
| [第14条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L55) | 标示并用范围 | 标示各类均排除，或公共服务需要、外文使用、同时使用中文任一被否定，即可排除并用要求。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.joint_display_excluded_iff` |
| [第14条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L64) | 规范汉字使用与主次 | 并用要求已触发且证据不冲突时，未使用规范汉字或未以规范汉字为主即可否定合并履行。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.display_failed_iff` |
| [第17条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L72) | 数字载体排除 | 排除产品后，还须排除所有平台类别或同时排除政府主办与公共服务，才能否定载体范围。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.digital_scope_excluded_iff` |
| [第21条](../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L80) | 培训条件 | 五种身份都被排除或所查等级已达标时否定培训条件，普通话工作岗位证据不替代身份认定。 | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.training_excluded_iff` |

沿用各条已有模型。否定只针对对应要件组合，不能从“未证实审批欠缺”推定已获批准。第14条将未用规范汉字却以之为主的矛盾输入留待复核，这是模型的证据处理约定。
