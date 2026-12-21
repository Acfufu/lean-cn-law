## 烟草专卖法｜烟叶收购、经营许可与准运

[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=17)列明[《中华人民共和国烟草专卖法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_e3403edbcb0d4b469b4d430191d10030.html)（`cn_05_010`）最近一次修正为 2015 年。该次修正自 2015-04-24 施行。所引主法文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/烟草专卖法` 一致。

[Lean 模块](../../../CnLaw/Semantics/Economic/TobaccoMonopoly/SupplyPermits.lean) `CnLaw.Semantics.Economic.TobaccoMonopoly.SupplyPermits` · 命名空间 `CnLaw.Semantics.TobaccoMonopoly.SupplyPermits`

| 条款 | 事实、判断与边界 | 定理 |
| --- | --- | --- |
| 7.1–2 | 生产烟草制品所需的烤烟和名录内晾晒烟属于本法烟叶。名录外其他晾晒烟可在集市贸易市场出售。名录待核时不推定可售。 | `catalogue_switch`, `catalogue_purchase` |
| 9.2 | 烟草公司或其委托单位应与种植者签约。仅有签字或仅约定面积均不足，还要约定收购价格。 | `contract_complete`, `unknown_buyer` |
| 10.1–2 | 其他单位和个人不得收购。公司及受托单位须按国家标准统一收购。种植者按约定面积生产即应按合同价全收，履约事实不明不消除义务。 | `buyer_split`, `area_controls`, `agreed_price` |
| 12 | 开办生产企业须有国务院烟草专卖行政主管部门批准、生产许可证和工商核准登记。未取证时禁止核准登记，已经登记也不能补足缺证。 | `opening_iff`, `no_registration` |
| 14.1 | 同一企业、年度和单位的卷烟、雪茄烟拟产总量比计划少 1 或相等均未超过。因市场销售需要多产 1 即须国务院烟草专卖行政主管部门批准。任一数量缺证，超量事实未定。是否须报批与是否已获批准分开判断。需报批时，已批则无缺批违反，批准情况不明则违反待核。 | `annual_approval_duty_eq`, `annual_missing_approval_eq`, `excess_iff`, `plan_edges`, `missing_total` |
| 15 | 联读实施条例第 12 条。省内经营由省级审批，跨省由国务院烟草专卖行政主管部门审批，均还须批发证和工商核准登记。省级批准不能替代开办生产企业所需的中央批准。 | `wholesale_iff`, `provincial_limits` |
| 16 | 企业和个人均适用。县工商须受上一级烟草主管部门委托，已设县级烟草主管部门的地方也可由后者发证。实施细则第 9 条按经营场所所在地分流，设县局由县局办理，未设由地市局办理。 | `retail_routes`, `applicant_missing`, `city_fallback` |
| 21 | 托运、自运均须持证，签发方可为烟草主管部门或其授权机构。自运时即使持证，签发方不明仍须核实凭证是否符合要求。另查拟承运人身份和无证事实，无准运证时承运人不得承运，不以明知为本条前提。 | `permit_duty`, `issuer_check`, `self_transport_unknown_issuer`, `carrier_bar` |

[实施条例](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4882f33442244df5bd570219964612b7.html)（2023-07-20 修订）第 16 条的收购站点审批、第 32–34 条的签发权限、运输路线和视为无证情形须另核。第 65 条规定电子烟等参照条例有关卷烟的规定执行，本模型不据此扩展主法范围。

[许可证管理办法实施细则](https://www.beijing.gov.cn/zhengce/zhengcefagui/202206/t20220617_2744831.html)（2021-03-31 施行，见第 81 条）在未设县局且无委托时仍给出地市局办理路径。模型分列两份规范的结果，不判断机构职权承继，也不据此认定法律缺陷。

每次核一笔交易或一份中央、省级批准文件。证据欠缺或冲突时，对应事实未定。合取条件中已有一项明确不成立时，仍可判定该组条件不满足。未触发某项要求不能推出一般许可或免责。模型不计算处罚。
