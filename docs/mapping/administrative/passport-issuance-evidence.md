## 护照换补、宣布作废和两类限期拒发的证据边界

[《中华人民共和国护照法》](https://www.nia.gov.cn/n741440/n741547/c1014017/content.html)（2007-01-01 起施行的版本，`cn_04_048`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence`。

已知护照遗失，是否就能认定签发机关已经宣布作废？有遣返记录，但本次拒发期间的末日未查明，如何区别仍在期内、期限待核与已经届满？

把申请换补、依法应当宣布作废、已经发生无效事由分开核对。限期拒发则分别核刑罚执行完毕和被遣返回国两项起算事实，另查当前拒发事由。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第11条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L15) | 排除换补申请事由 | 临期、签证页将尽、遗失、被盗和其他正当需要均须排除，损毁与不能使用则只须排除一项。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.no_replacement_ground_iff` |
| [第11条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L23) | 已损毁但可用 | 排除全部其他事由后，已损毁时仍须查明是否不能使用。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.damage_requires_unusability` |
| [第16条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L28) | 应当宣布作废 | 排除遗失、被盗、丧失国籍和另有依据的其他情形，才能否定宣布事由。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.no_declaration_ground_iff` |
| [第16条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L33) | 无效事由 | 伪造、变造、骗取和已经宣布作废全部排除，才能排除第2款列举的无效事由。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.invalidity_excluded_iff` |
| [第16条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L38) | 遗失或被盗后 | 一旦确认遗失或被盗，换补申请与宣布事由均成立。排除前三类无效事由后，仍取决于实际宣布。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.missing_does_not_replace_declaration` |
| [第14条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L45) | 未确定个案末日 | 日期与先后已核，逾六个月末日但未过三年末日，才因个案末日未知而待定。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.unresolved_without_end_iff` |
| [第14条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L53) | 已知个案末日 | 末日有效且在六个月至三年范围内，核查日超过该末日，才能据此排除期内限制。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.expired_with_end_iff` |
| [第14条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L61) | 排除两类限期拒发 | 对应事件不成立或相应期间已过才能排除一条路径，两条都排除才否定限期拒发。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.temporary_excluded_iff` |
| [第14条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L68) | 仅有刑罚事件 | 查明因妨害国（边）境管理受刑事处罚且三类遣返均排除，拒发期间只看刑罚执行完毕的记录。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.completion_clock_alone` |
| [第14条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L74) | 因非法就业被遣返 | 排除刑罚事由，确认因非法就业被遣返回国后，只看遣返记录，其他遣返原因可待查。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.employment_return_clock` |
| [第13条](../../../CnLaw/Semantics/Administrative/Passport/IssuanceEvidence.lean#L80) | 当前与历史事由均待排查 | 两条拒发路径均未成立且至少一条待查，合并判断才为待定。 | `CnLaw.Semantics.Administrative.Passport.IssuanceEvidence.combined_pending_iff` |

第11条只核申请事由，第16条仅核列明的无效事由。第14条沿用起日计入、公历月计算和末日计入的模型口径，同一类只核一次事件。个案期限由外部确定。排除两条拒发依据不直接推出应签发。
