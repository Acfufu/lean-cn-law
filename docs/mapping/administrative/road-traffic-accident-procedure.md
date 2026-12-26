## 收到事故认定书后的十日和调解的十日从何时起算

模块 `CnLaw.Semantics.Administrative.RoadTraffic.AccidentProcedure`，命名空间 `CnLaw.Semantics.Administrative.RoadTraffic.AccidentProcedure`。

[《中华人民共和国道路交通安全法实施条例》第五章，2017 年 10 月 7 日修订](https://xzfg.moj.gov.cn/front/law/detail?LawID=75) · [锁定原文](../../../corpus/road_traffic_safety_law_impl.md#L549-L587) · [Lean](../../../CnLaw/Semantics/Administrative/RoadTraffic/AccidentProcedure.lean)

收到认定书后的第 10 日提出书面申请，仍满足申请的时间条件。调解本身另有起算事件。以致伤为例，治疗终结或定残都可能提供起点。日数由调用方按适用的计日规则提供，缺少日期保留待核。

| 条款 | 核对范围 | 定理 |
| --- | --- | --- |
| 86(1) | 机动车相互或与非机动车在道路上发生事故，无伤亡且事实及成因无争议时，须记录所列信息并共同签名后再撤离协商。 | `signed_exit_iff` |
| 87(1) | 非机动车相互或与行人在道路上发生事故，无伤亡且基本事实及成因清楚时，先撤离再协商。 | `clear_before_talks_iff` |
| 88(1) | 机动车损毁设施触发报警等候与不得驶离义务，可移动时另触发移车避阻义务；区分义务触发与未报警等候、驶离现场、未移车避阻三项未履行状态，不可移动分支仍保留报警等候与不得驶离义务。 | `move_without_leaving_iff`、`facility_damage_distinctions` |
| 89(1) | 在接报处置现场，无伤亡、事实清楚且机动车可以移动时，记录事故情况后应责令撤离并恢复交通。 | `order_clearance_iff` |
| 89(2) | 符合前款事故情形且当事人共同请求时，交警可以当场调解损害赔偿争议。 | `on_site_mediation_iff` |
| 90(1) | 投保机动车发生事故且抢救需要保险公司支付费用时，交管部门通知保险公司。 | `insurer_notice_iff` |
| 90(2) | 抢救需要基金垫付却未通知基金管理机构时，通知义务未履行。 | `notices_can_coexist` |
| 91(1) | 交管部门确定事故责任须同时考虑行为对事故的作用及过错严重程度。 | `assessment_basis_iff` |
| 92(1) | 逃逸触发全部责任规则。有证据证明对方也有过错时，可以减轻。 | `reduction_discretion` |
| 92(2) | 故意破坏现场、伪造现场或毁灭证据中的任一情形触发全责。 | `tampering_iff` |
| 93(1) | 经现场勘查的认定书通常按勘查日起十日，需检验鉴定时按结果确定日起五日判断逾期。 | `finding_clocks`、`finding_endpoints` |
| 94(1) | 赔偿有争议且各方一致请求交管调解时，须在收到认定书之日起十日内书面申请。 | `written_request_iff`、`missing_receipt` |
| 94(2) | 死亡、致伤及财损的调解起点分别对应丧葬结束、治疗终结或定残、确定损失。 | `injury_alternatives`、`mixed_starts` |
| 95(1) | 交管部门调解期限十日，超过十日才判逾期。 | `mediation_clock`、`independent_windows` |
| 95(1) | 调解达成协议后，制作的调解书经各方共同签字生效。 | `settlement_effective_iff` |
| 96(1) | 赔偿争议已向法院提起民事诉讼时，交管部门不再受理调解申请。 | `litigation_bar_iff`、`ordinary_application_blocked` |
| 96(2) | 交管调解期间当事人就该争议提起民事诉讼，调解终止。 | `mediation_ends_iff` |
| 97(1)–(2) | 车辆在道路以外发生非火车、非渡口事故且交管部门接报的，参照道路交通安全法和本条例处理；涉及火车或渡口事故时排除一般参照处理，转依国家有关规定处理。 | `off_road_procedure_iff` |

各行限于同一事故、相应主体和程序阶段的所列条件。混合损害保留多个起点，不推算统一期限。减责裁量、责任规则竞合及民事赔偿金额留待另核。第 89 条当场调解与第 94 条普通申请分别判断；第 97 条第 2 款的火车与渡口事故已排除出一般参照处理，具体国家有关规定另核。
