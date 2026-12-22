## 建设项目投用前，设计报审能否替代安全设施验收？

模块 `CnLaw.Semantics.Social.ProjectSafety.FacilityCommissioning`，命名空间 `CnLaw.Semantics.ProjectSafety.FacilityCommissioning`。

[《中华人民共和国安全生产法》](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml)（`cn_06_016`）[2021-06-10 公布的修正决定](https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/fl_01/202106/t20210616_388646.shtml)自 2021-09-01 施行。[2026-11-06 修改决定第二部分](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)自公布之日起施行，仅改本法第 8 条第 1 款，与所引条款无关。2026-12-19 核对应急管理部文本，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/安全生产法` 一致。

设计已报审的装卸危险物品建设项目，若竣工后拟投用时尚未验收合格，仍欠缺投用条件。下表只核列明的义务和缺项，不判断整体许可或处罚。

| 条款 | 适用条件与判断 | 定理 |
| --- | --- | --- |
| 32(1) | 矿山、金属冶炼、生产危险物品、储存危险物品、装卸危险物品五类建设项目中，任一归属成立就应按国家有关规定进行安全评价。全部排除才否定本条触发。 | `project_evaluation_scope` |
| 33(2) | 同一范围内，安全设施设计须按国家有关规定报经有关部门审查。已报审只消除未报这一缺项，不能推知批准。 | `facility_review_pending` |
| 34(2) | 竣工项目拟投产或使用时，由建设单位负责组织安全设施验收。另查投用前是否已经验收合格。只知设计已报审，仍不能确定验收结果。 | `facility_commissioning_conditions`, `facility_prior_acceptance` |
| 35(1) | 对有较大危险因素的生产经营场所及有关设施、设备逐处核对。场所已设明显警示标志，相关设备未设，设备处仍有缺项。 | `facility_warning_local` |
| 37(1) | 危险物品容器和运输工具按用途归类。海洋石油开采及矿山井下特种设备另须涉及人身安全且危险性较大。专业生产、检测检验机构具备专业资质、检测检验合格缺一不可。安全使用证或安全标志有其一即可满足凭证要求。适用且缺项才肯定投用前缺项。 | `facility_device_scope`, `facility_device_prerequisites`, `facility_device_shortfall` |
| 49(3) | 项目范围同第 32 条。施工单位向单位分包工程，受分包单位相应资质条件未核时，禁止情形待核，查明不具备时才肯定。未判断转包和非法转让资质。 | `facility_subcontract_bar`, `facility_subcontract_unknown` |

每次只查同一项目、点位或设备。类别、危险程度、资质和验收先后由外部核实。证据矛盾或未查明的单项填未定。设有主体判断时，身份不符或不明，个案结果未定。否定仅针对所查条件。所引条款未给危险程度设数值门槛。
