## 安全生产法中隐患报告、恢复作业与停电通知的证据边界

[《中华人民共和国安全生产法》](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml)（2021-09-01 起施行的版本，`cn_06_016`）

模块与命名空间均为 `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence`。

停电前缺少通知时间记录与查明只提前了23小时，能否作同一判断？紧急例外能否弥补没有书面通知供电单位的缺口？

分查隐患报告、撤人和暂停命令、恢复条件及停电措施。明确何时已有反证，何时仍须查证。只证明停电条件何时齐备，仍可能误把通知时间不明判作提前量不足，或把机关权限未明当作已经排除个案适用。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponse.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第46条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L14) | 内部报告 | 管理人员身份已确认，未发现问题或能够处理，才排除本项报告义务。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.internal_negated_iff` |
| [第46条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L19) | 向主管部门报告 | 在管理人员范围内，隐患非重大、未按前款报告、负责人及时处理，任一排除此款路径。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.escalation_negated_iff` |
| [第59条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L26) | 立即报告义务 | 已确认从业人员、发现隐患或其他不安全因素即触发。两种发现均被排除才否定义务。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.worker_trigger` |
| [第59条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L34) | 触发并立即报告 | 两项发现均无或两条报告途径均未使用，均排除触发且履行的合并判断。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.worker_report_result` |
| [第59条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L43) | 报告去向尚未核实 | 已发现其他不安全因素，未向负责人报告，现场安全生产管理人员是否收到立即报告的证据只影响第二项。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.site_report_changes_performance` |
| [第65条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L48) | 撤人及暂时停产停业或停用 | 机关适格后，排除重大事故隐患或确认能保证安全，均排除此项组合命令。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.orders_negated_iff` |
| [第65条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L53) | 恢复条件与矛盾证据 | 明确未获同意即可否定。尚未排除隐患却声称已获排除后同意，留待核查。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.resumption_negated_iff` |
| [第65条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L59) | 适用范围未确认 | 机关权限或恢复条款的范围未确认时，对应判断保留待核，不据其他事实推断适用。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.unresolved_order_and_resumption_scope` |
| [第70条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L70) | 启动条件与书面通知 | 机关及决定已核实后，拒不执行、现实危险、保证安全、主要负责人批准中任一被否定均排除启动。未书面通知另影响第二项。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.power_negated_iff` |
| [第70条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L82) | 包含书面通知的确认条件 | 五项实质及程序事实须在机关适格、决定合法的基础上同时满足。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.supplier_notice_iff` |
| [第70条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L91) | 提前量不足 | 须排除紧急例外且已查明不足24小时，时长不明本身不够。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.advance_negated_iff` |
| [第70条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L96) | 停电合并判断 | 机关和决定已核实后，启动要件不齐、缺书面通知、提前量不足，任一已被证实即排除。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.cutoff_negated_iff` |
| [第70条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L106) | 通知时长缺证 | 时长不明时，全部启动要件和供电单位书面通知均已核实，且确有紧急情形，才可确认本条停电条件齐备。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.missing_hours_iff` |
| [第70条](../../../CnLaw/Semantics/Social/WorkplaceSafety/HazardResponseEvidence.lean#L116) | 紧急例外的限度 | 启动条件齐备时，紧急情形仅免提前量，最终结果仍取决于供电单位书面通知的证据。 | `CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence.urgent_cutoff_tracks_supplier_notice` |

沿用2021年修正本的条号与同一事件口径。人员身份、机关权限、重大隐患、现实危险和紧急情形须分别核实。第65条仅查第一款第三项所列组合命令和恢复条件。第70条仅查停止供电，书面通知面向供电单位，提前通知面向生产经营单位。时长按完整小时计，未提前为零。未判其他执法措施、处罚或免责。
