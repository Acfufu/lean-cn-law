## 农民专业合作社成员资格终止后的合同履行与内部结算

模块与命名空间均为 `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement`。

[《中华人民共和国农民专业合作社法》第27、28条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_dcc36bd37f5d461d9a6b92618059b212.html)（`cn_03_021`，2017-12-27 修订，2018-07-01 施行）。

普通合作社先查退社或除名事实，再依第25、26条核对会计年度终点。提出申请不能推出资格终止，第51条禁止办理的情形另核。第62条联合社退社不在本路径内。终止和结算条件沿用[既有证明](cooperative-membership-exit-evidence.md)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第27条](../../../CnLaw/Semantics/CivilCommercial/RuralCollectiveAndCooperatives/CooperativeExitSettlement.lean#L98) | 遗漏另约 | 将另约一律视为没有，恰在终止前合同已证、章程例外已排除而另约仍待核或已证时多确认继续履行义务。 | `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement.agreement_false_confirmation` |
| [第27条](../../../CnLaw/Semantics/CivilCommercial/RuralCollectiveAndCooperatives/CooperativeExitSettlement.lean#L106) | 终止后的两条路径 | 退社或除名已证且会计年度终了。另约待核时，只有合同前提被否或章程例外成立才能排除默认义务，其余待核。五项结算各保留原事实状态。 | `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement.pending_agreement_at_exit` |
| [第28条](../../../CnLaw/Semantics/CivilCommercial/RuralCollectiveAndCooperatives/CooperativeExitSettlement.lean#L120) | 资格终止待核 | 逐项检查出资、公积金、盈余、亏损及债务。自身范围已排除的项目仍排除，其余各项待核。 | `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement.settlement_pending_iff` |

### 三款原文怎样核对

第27条只在资格已终止时判断与本社先前订立的合同。章程另规、与本社另约分别核实。任一适用即排除默认继续履行义务，仍须另查合同是否消灭及本社是否免责。

第28条第1款由合作社依章程规定的方式和期限退还该成员账户记载的出资额和公积金份额。终止前可分配盈余依第44条返还。第2款由资格终止的成员按章程分摊终止前本社亏损及债务。金额、到期、抵销及对外责任另核。

投影用修订日登记版别，与按施行日定位的旧模型逐款核对引文。第27条抽取把合同放在行为末尾，主体、前提、例外及引文须另行核对。记录失配时不取得该条记录的投影证据。个案事实待核时保留其未定状态。
