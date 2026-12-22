## 公证书复查后，哪些错误需要撤销整份证书？

模块 `CnLaw.Semantics.Administrative.Notarization.ReviewProcedure`，命名空间 `CnLaw.Semantics.Notarization.ReviewProcedure`

[《公证法》第39条](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml)（2017年修正，2018年1月1日起施行）联读[《公证程序规则》第63、64条](https://sf.yingkou.gov.cn/008/20260703/c4698972-0ca5-44a0-8b60-07bbf0d3077d.html)（[司法部令第145号修正，2021年1月1日起施行](https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202101/t20210104_146549.html)）。承接既有整证复查模型，以下判断均以已进入复查为场景。

| 条款 | 复查事实与处理 | 定理 |
| --- | --- | --- |
| 法第39条、规则第63条第一款第三、四项 | 基本内容违法或失实应撤销。部分内容违法或失实可出具补正公证书撤销相应证明，也可收回、删除或更正相关部分后重发。两种许可由机构选择。基本与部分同时被认定时保留全部依据，适用顺序待复核。 | `revocation_iff`、`no_revocation_ground_iff`、`partial_options`、`partial_iff`、`overlap_visible` |
| 规则第63条第一款第二、五项 | 内容合法正确，仅证词表述或格式不当，应收回更正重发，不能收回才另出补正书。能否收回待查时两路均待定。程序缺漏可补且不严重应补办，无法补办或严重违法应撤销。 | `form_routes`、`repair_iff`、`repair_excluded_iff`、`serious_overrides_repair` |
| 规则第64条第一款 | 收到申请起30日内完成复查、作出决定并发给申请人。需撤销、更正或补正的，自决定后10日内完成。需纠错时，第二项在净用时不超过10日时返回 `some true`，超过10日返回 `some false`。只有无需纠错才返回 `none`。净用时31日和9日，前段超期。29日和11日，后段超期。两段不能调剂。 | `review_bound`、`correction_bound`、`correction_result`、`no_correction`、`separate_clocks` |
| 规则第64条第二款 | 两段各扣不可抗力、补材、核实所需时间，同日重合只扣一次。仅补材或核实触发六个月上限检查，届满未超过，比较未知则待查。 | `counted_iff`、`net_append`、`excluded_once`、`cap_trigger`、`no_material_delay`、`six_month_boundary` |

日序由外部按各起点核定，按日输入，不沿用首次出证的工作日。六个月按公历比较，整次复查的补材、核实耗时另行取证，不折为180日。间断耗时如何合算、超限部分如何计入仍待复核。净日数合格不能单独证明按期。未覆盖维持决定、公告备案、归档及实际履行。未认定立法缺陷。
