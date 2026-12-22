## 生产安全事故发生后，何时查明监管责任，何时追责？

模块 `CnLaw.Semantics.Social.AccidentOversight.RescueAndAccountability`，命名空间 `CnLaw.Semantics.AccidentOversight.RescueAndAccountability`。

[《中华人民共和国安全生产法》](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml)（`cn_06_016`）自 2002-11-01 施行，[2021-06-10 修正内容自 2021-09-01 施行](https://www.mem.gov.cn/hd/gzly/lyhf/202110/t20211013_399934.shtml)。[2026-11-06 修改决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)自公布之日起施行，本法仅改第 8 条第 1 款，与下列条款无关。

2026-12-19 核对应急管理部文本与固定镜像 `lexifina/china-law@8cfb75cf/法律/安全生产法`。第 90 条第 1 款引导句末尾官网为半角冒号，镜像为全角冒号，引文依官网。其余所引文字一致。

| 条款 | 核验边界 | 证明 |
| --- | --- | --- |
| 85(1) | 有关地方政府或监管部门负责人接报后须按预案立即到场并组织抢救。只组织抢救但未按要求立即到场，仍有履行缺口。接报待核时，义务未定。 | `rescue_after_notice`、`rescue_notice_limits` |
| 87 | 生产经营单位的生产安全事故经调查确定为责任事故，即须查明负有相关审查批准和监督职责的行政部门的责任。失职或渎职待核时，依第 90 条追责的转致条件仍未定。仅核部门一侧。 | `inquiry_before_fault` |
| 88 | 任何单位或个人对依法调查处理事故有阻挠、干涉之一即触及禁止。两者均无时，即使合法性未定也不命中。 | `obstruction_either_act` |
| 89 | 县级以上地方政府应急管理部门对辖区事故的定期统计分析和向社会公布分别核对。已统计分析仍可能漏公布。 | `periodic_local_omissions`、`periodic_scope_limits` |
| 90(1)(4) | 监管部门工作人员在监督检查中发现重大事故隐患而未依法及时处理，即有降级或撤职事由。构成犯罪才另追刑责。即使第 87 条转致条件不成立，该项仍可成立。 | `inspection_discipline_limits`、`inspection_crime_limits`、`inspection_without_referral` |
| 91 | 监管部门要求被审查、验收单位购买指定产品或在安全生产事项审查、验收中收费，任一即触发上级机关或监察机关责令改正。只指定购买且未收费时无所收费用可退。处分还须情节严重且本人为直接负责的主管人员或其他直接责任人员。 | `review_abuse_orders`、`review_abuse_personal` |

每次核同一事件或统计期。证据冲突填未定，已足以决定结果的事实仍起作用。主体身份不符或待核时，相应主体的结论未定。否定仅限所查条件。预案要求、调查认定、是否按期、犯罪构成与情节严重程度由外部核定。模型不设统计周期，不判断零事故报告、具体处分选择或退费金额。
