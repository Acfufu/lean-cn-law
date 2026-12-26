## 涉外民事关系法律适用法第三章：婚姻家庭的阶梯连结点（`CnLaw/Semantics/Procedural/ForeignRelated/FamilyRelations.lean`）

模块 `CnLaw.Semantics.Procedural.ForeignRelated.FamilyRelations`，命名空间 `CnLaw.Semantics.Procedural.ForeignRelated.FamilyRelations`。

依据 `corpus/foreign_related_civil_law.md` 第 21 至 30 条（2010-10-28 通过，2011-04-01 施行）。共同经常居所地、共同国籍国、婚姻缔结地、主要财产所在地、办理离婚手续机构所在地、法院地等均为外部核定的法域。第 25、29、30 条「有利于保护弱者/被扶养人/被监护人权益」的比较由外部择一，本模块只承接候选集合或择一结果。第 31 至 35 条继承规则已由 `CnLaw/Semantics/Procedural/ForeignRelated/Succession.lean` 覆盖，此处不重复。

| 条款与边界 | 可执行定义 | 全称定理 |
|---|---|---|
| 第 21 条：结婚条件按共同经常居所地法 → 共同国籍国法 →（在一方经常居所地或国籍国缔结婚姻时）婚姻缔结地法 | `marriageConditionsLaw` | `marriageConditionsLaw_commonResidence`, `marriageConditionsLaw_commonNationality`, `marriageConditionsLaw_celebration`, `marriageConditionsLaw_noLink`, `marriageConditionsLaw_none_iff` |
| 第 22 条：结婚手续符合婚姻缔结地法、一方经常居所地法或国籍国法之一的，均为有效 | `marriageFormValid` | `marriageFormValid_iff`, `marriageFormValid_celebration`, `marriageFormValid_residence`, `marriageFormValid_nationality`, `marriageFormValid_none` |
| 第 23 条：夫妻人身关系适用共同经常居所地法 → 共同国籍国法 | `maritalStatusLaw` | `maritalStatusLaw_commonResidence`, `maritalStatusLaw_commonNationality`, `maritalStatusLaw_none_iff`, `maritalStatusLaw_some_iff` |
| 第 24 条：夫妻财产关系先依协议选择（限一方经常居所地、国籍国或主要财产所在地法）→ 共同经常居所地法 → 共同国籍国法 | `maritalPropertyLaw` | `maritalPropertyLaw_chosen`, `maritalPropertyLaw_noChoiceResidence`, `maritalPropertyLaw_noChoiceNationality`, `maritalPropertyLaw_none_iff`, `maritalPropertyLaw_some_iff` |
| 第 25 条：父母子女关系适用共同经常居所地法；没有共同经常居所地的，在一方经常居所地法或国籍国法中取有利于保护弱者权益者 | `parentChildCandidates` | `parentChildCandidates_commonResidence`, `parentChildCandidates_none`, `parentChildCandidates_mem_commonResidence`, `parentChildCandidates_mem_none` |
| 第 26 条：协议离婚先依协议选择（限一方经常居所地或国籍国法）→ 共同经常居所地法 → 共同国籍国法 → 办理离婚手续机构所在地法 | `consensualDivorceLaw` | `consensualDivorceLaw_chosen`, `consensualDivorceLaw_noChoiceResidence`, `consensualDivorceLaw_noChoiceNationality`, `consensualDivorceLaw_noChoiceOffice`, `consensualDivorceLaw_none_iff`, `consensualDivorceLaw_some_iff` |
| 第 27 条：诉讼离婚适用法院地法 | `litigationDivorceLaw` | `litigationDivorceLaw_eq`, `litigationDivorceLaw_some_iff`, `litigationDivorceLaw_none_iff` |
| 第 28 条：收养条件和手续适用收养人、被收养人经常居所地法；效力适用收养时收养人经常居所地法；解除适用收养时被收养人经常居所地法或法院地法 | `adoptionConditionsLaw`, `adoptionEffectLaw`, `adoptionDissolutionCandidates` | `adoptionConditionsLaw_mem_iff`, `adoptionConditionsLaw_length`, `adoptionEffectLaw_eq`, `adoptionEffectLaw_some_iff`, `adoptionEffectLaw_none_iff`, `adoptionDissolutionCandidates_mem_iff`, `adoptionDissolutionCandidates_length` |
| 第 29 条：扶养适用一方经常居所地法、国籍国法或主要财产所在地法中有利于保护被扶养人权益者 | `maintenanceCandidates`, `maintenanceLaw` | `maintenanceCandidates_mem_iff`, `maintenanceCandidates_length`, `maintenanceLaw_eq`, `maintenanceLaw_some_iff`, `maintenanceLaw_none_iff` |
| 第 30 条：监护适用一方经常居所地法或国籍国法中有利于保护被监护人权益者 | `guardianshipCandidates`, `guardianshipLaw` | `guardianshipCandidates_mem_iff`, `guardianshipCandidates_length`, `guardianshipLaw_eq`, `guardianshipLaw_some_iff`, `guardianshipLaw_none_iff` |

阶梯末级的「没有共同国籍」与「在一方连结点国缔结婚姻」等前提均为外部事实；第 21 条缺少前提时返回 `none`，不以缺省法域填补。
