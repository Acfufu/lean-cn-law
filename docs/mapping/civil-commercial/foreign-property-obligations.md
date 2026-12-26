## 涉外民事关系法律适用法第五至七章：物权、债权与知识产权（`CnLaw/Semantics/Procedural/ForeignRelated/PropertyAndObligations.lean`）

模块 `CnLaw.Semantics.Procedural.ForeignRelated.PropertyAndObligations`，命名空间 `CnLaw.Semantics.Procedural.ForeignRelated.PropertyAndObligations`。

依据 `corpus/foreign_related_civil_law.md` 第 36 至 50 条（2010-10-28 通过，2011-04-01 施行）。所有连结点（不动产所在地、动产所在地、运输目的地、权利实现地、质权设立地、当事人经常居所地、最密切联系地、工作地、用人单位主营业地、侵权行为地、被侵权人经常居所地、被请求保护地、法院地等）均为外部核定的法域。第 4、5、8、9 条的一般限制不在本模块重复；第 47 条涵盖不当得利与无因管理两类。第 45 条模型只输出候选法域清单：在通常分支给出被侵权人经常居所地法这一候选，在选择或未经营分支并列给出侵权人主营业地法与损害发生地法两个候选；模型与定理均未把并列候选中的任一法域实证为实际适用法，个案取舍（如有权机关的选法或进一步查明）仍留外部核定。

| 条款与边界 | 可执行定义 | 全称定理 |
|---|---|---|
| 第 36 条：不动产物权适用不动产所在地法 | `immovablePropertyLaw` | `immovablePropertyLaw_eq`, `immovablePropertyLaw_some_iff`, `immovablePropertyLaw_none_iff` |
| 第 37 条：动产物权先依协议选择，未选择时适用法律事实发生时动产所在地法 | `movablePropertyLaw` | `movablePropertyLaw_chosen`, `movablePropertyLaw_noChoice`, `movablePropertyLaw_none_iff`, `movablePropertyLaw_some_iff` |
| 第 38 条：运输中动产物权变更先依协议选择，未选择时适用运输目的地法 | `transportedPropertyLaw` | `transportedPropertyLaw_chosen`, `transportedPropertyLaw_noChoice`, `transportedPropertyLaw_none_iff`, `transportedPropertyLaw_some_iff` |
| 第 39 条：有价证券适用权利实现地法或其他最密切联系法，二者并列候选 | `securitiesCandidates` | `securitiesCandidates_mem_iff`, `securitiesCandidates_realization_mem`, `securitiesCandidates_closest_mem`, `securitiesCandidates_length` |
| 第 40 条：权利质权适用质权设立地法 | `pledgeLaw` | `pledgeLaw_eq`, `pledgeLaw_some_iff`, `pledgeLaw_none_iff` |
| 第 41 条：合同先依协议选择，未选择时特征履行方经常居所地法与其他最密切联系法并列候选 | `contractCandidates` | `contractCandidates_chosen_eq`, `contractCandidates_none_eq`, `contractCandidates_chosen_mem_iff`, `contractCandidates_none_mem_iff`, `contractCandidates_chosen_length`, `contractCandidates_none_length` |
| 第 42 条：消费者合同适用消费者经常居所地法；消费者选择提供地法或经营者在消费者经常居所地未从事相关经营活动的，适用商品、服务提供地法 | `consumerContractLaw` | `consumerContractLaw_default`, `consumerContractLaw_consumerChose`, `consumerContractLaw_noBusiness`, `consumerContractLaw_iff`, `consumerContractLaw_noBusiness_beatsHabitual` |
| 第 43 条：劳动合同适用劳动者工作地法；工作地难以确定的适用用人单位主营业地法；劳务派遣可以适用劳务派出地法。已确认派遣且决定适用派出地法时优先适用派出地法，该路径不以工作地可确定为前提；未作此决定的，工作地可确定时适用工作地法，难以确定时适用用人单位主营业地法。是否已确认派遣、是否决定适用派出地法以及工作地能否确定均为外部核定的输入 | `laborContractLaw` | `laborContractLaw_workplace`, `laborContractLaw_hardToDetermine`, `laborContractLaw_dispatch`, `laborContractLaw_dispatchHardToDetermine`, `laborContractLaw_dispatchNoChoice`, `laborContractLaw_iff` |
| 第 44 条：侵权责任适用侵权行为地法，有共同经常居所地的适用共同经常居所地法；侵权行为发生后的协议选择优先 | `tortLaw` | `tortLaw_agreement`, `tortLaw_commonResidence`, `tortLaw_tortPlace`, `tortLaw_none_iff`, `tortLaw_some_iff` |
| 第 45 条（**只产候选，不认定实际适用法**）：产品责任通常分支以被侵权人经常居所地法为唯一候选；被侵权人选择侵权人主营业地法、损害发生地法，或者侵权人在被侵权人经常居所地未从事相关经营活动的，输出侵权人主营业地法、损害发生地法两个并列候选，未在二者中择一作为实际适用法 | `productLiabilityCandidates` | `productLiabilityCandidates_default`, `productLiabilityCandidates_switch`, `productLiabilityCandidates_default_mem_iff`, `productLiabilityCandidates_switch_mem_iff`, `productLiabilityCandidates_default_length`, `productLiabilityCandidates_switch_length` |
| 第 46 条：通过网络或者采用其他方式侵害人格权的，适用被侵权人经常居所地法 | `personalityTortLaw` | `personalityTortLaw_eq`, `personalityTortLaw_some_iff`, `personalityTortLaw_none_iff` |
| 第 47 条：不当得利、无因管理先依协议选择，未选择时适用共同经常居所地法，无共同经常居所地的适用发生地法 | `unjustEnrichmentNegotiorumLaw` | `unjustEnrichmentNegotiorumLaw_chosen`, `unjustEnrichmentNegotiorumLaw_commonResidence`, `unjustEnrichmentNegotiorumLaw_occurrence`, `unjustEnrichmentNegotiorumLaw_none_iff`, `unjustEnrichmentNegotiorumLaw_some_iff` |
| 第 48 条：知识产权的归属和内容适用被请求保护地法 | `ipOwnershipLaw` | `ipOwnershipLaw_eq`, `ipOwnershipLaw_some_iff`, `ipOwnershipLaw_none_iff` |
| 第 49 条：知识产权转让和许可使用先依协议选择，未选择时转致本法合同规定（以第 41 条候选结果为接口） | `ipTransferCandidates` | `ipTransferCandidates_chosen_eq`, `ipTransferCandidates_none_eq`, `ipTransferCandidates_chosen_mem_iff`, `ipTransferCandidates_none_mem_iff`, `ipTransferCandidates_none_length` |
| 第 50 条：知识产权侵权责任适用被请求保护地法；侵权行为发生后可以协议选择适用法院地法 | `ipInfringementLaw` | `ipInfringementLaw_protectedPlace`, `ipInfringementLaw_agreedForum`, `ipInfringementLaw_iff` |

「履行义务最能体现该合同特征的一方」「最密切联系」「有利于保护被侵权人、消费者、劳动者的条件」均由外部认定；并列候选不勉强排序。第 49 条未选择时直接以第 41 条的候选列表为输入，避免复制合同规则。
