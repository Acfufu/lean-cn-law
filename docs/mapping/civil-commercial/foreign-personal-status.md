## 涉外民事关系法律适用法第二章：民事主体的连结点（`CnLaw/Semantics/Procedural/ForeignRelated/PersonalStatus.lean`）

模块 `CnLaw.Semantics.Procedural.ForeignRelated.PersonalStatus`，命名空间 `CnLaw.Semantics.Procedural.ForeignRelated.PersonalStatus`。

依据 `corpus/foreign_related_civil_law.md` 第 11 至 18 条（2010-10-28 通过，2011-04-01 施行）。经常居所地、登记地、主营业地、行为地、信托财产所在地、仲裁机构所在地与仲裁地均为外部核定的法域输入。第 17、18 条未选择时的两个连结点是法律并列给出的候选，以集合表达，不设优先顺位。第 19、20 条已由 `CnLaw/Semantics/Procedural/ForeignRelated/Succession.lean` 覆盖，此处不重复。

| 条款与边界 | 可执行定义 | 全称定理 |
|---|---|---|
| 第 11 条：自然人的民事权利能力适用经常居所地法 | `rightCapacityLaw` | `rightCapacityLaw_eq`, `rightCapacityLaw_some_iff`, `rightCapacityLaw_none_iff` |
| 第 12 条：原则适用经常居所地法；依经常居所地法无能力、依行为地法有能力且不涉及婚姻家庭、继承的，适用行为地法 | `capacityLaw` | `capacityLaw_switch`, `capacityLaw_homeCapable`, `capacityLaw_actIncapable`, `capacityLaw_familyExcluded`, `capacityLaw_iff` |
| 第 13 条：宣告失踪或者宣告死亡适用自然人经常居所地法 | `declarationLaw` | `declarationLaw_eq`, `declarationLaw_some_iff`, `declarationLaw_none_iff` |
| 第 14 条：法人及其分支机构的事项适用登记地法；主营业地与登记地不一致时可以适用主营业地法；法人的经常居所地为主营业地 | `legalPersonLaw`, `legalPersonHabitual` | `legalPersonLaw_choice`, `legalPersonLaw_sameRegistered`, `legalPersonLaw_noChoice`, `legalPersonLaw_iff`, `legalPersonHabitual_eq`, `legalPersonHabitual_some_iff`, `legalPersonHabitual_none_iff` |
| 第 15 条：人格权的内容适用权利人经常居所地法 | `personalityContentLaw` | `personalityContentLaw_eq`, `personalityContentLaw_some_iff`, `personalityContentLaw_none_iff` |
| 第 16 条：代理适用代理行为地法；被代理人与代理人的民事关系适用代理关系发生地法；委托代理可以协议选择 | `agencyLaw`, `entrustedAgencyLaw` | `agencyLaw_internal`, `agencyLaw_external`, `agencyLaw_iff`, `entrustedAgencyLaw_choice`, `entrustedAgencyLaw_noChoice`, `entrustedAgencyLaw_some_iff` |
| 第 17 条：信托先依当事人协议选择；未选择时信托财产所在地法与信托关系发生地法并列候选 | `trustCandidates` | `trustCandidates_chosen_eq`, `trustCandidates_none_eq`, `trustCandidates_chosen_mem_iff`, `trustCandidates_none_mem_iff`, `trustCandidates_chosen_length`, `trustCandidates_none_length` |
| 第 18 条：仲裁协议先依当事人协议选择；未选择时仲裁机构所在地法与仲裁地法并列候选 | `arbitrationCandidates` | `arbitrationCandidates_chosen_eq`, `arbitrationCandidates_none_eq`, `arbitrationCandidates_chosen_mem_iff`, `arbitrationCandidates_none_mem_iff`, `arbitrationCandidates_chosen_length`, `arbitrationCandidates_none_length` |

连结点是否成立由外部认定，条文本身未给识别标准的情形（最密切联系、弱者权益比较）属于冲突规范的结构，不列为缺陷。
