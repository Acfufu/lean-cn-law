## 用能产品的标识、认证与企业内部用能

[《中华人民共和国节约能源法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_0cfc85aa82984eb2b10a5c8b63368bf0.html)（`cn_07_011`）按[第二次修正决定](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)于 2018-10-26 公布并施行。2026-12-19 核对市场监管总局全文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/节约能源法` 一致。检索 2026-08-28 后的修法决定，未发现本法新版或废止决定。[生态环境法典第 1242 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_e81fe47c6817477da98d33f96fdd11a3.html)列明的废止法律不含本法。

模块 `CnLaw.Semantics.Ecology.EnergySaving.ProductAndUnitDuties`，命名空间 `CnLaw.Semantics.EnergySaving.ProductAndUnitDuties`。

企业销售自己的用能产品，又在内部使用能源。认证能否替代能效标识？哪些内部义务取决于企业身份？各项按同一时点分别判断，身份可兼有。肯定和否定只针对表中所问条件，证据不足或冲突的单项事实记为未定。合取中一项明确为否即为否，析取中一项成立即成立。

| 条款 | 核验边界 | 证明 |
| --- | --- | --- |
| 19(1) | 生产者或进口商对目录内产品负有义务。标注、说明、按规定向两部门共同授权的机构备案缺一不可。包装物和说明书任选一处说明即可。义务未确认时，履行待核。 | `energy_label_roles`、`energy_label_performance`、`energy_label_unconfirmed` |
| 19(2) | 应标而未标即禁售。应标状态待核且未标时，禁售条件待核。该判断不要求销售者同时是生产者或进口商。 | `energy_unmarked_sale` |
| 20(1) | 生产者或销售者可自愿申请。申请须符合规定，机构须获法定认可并从事该认证。仅有进口商身份不足。 | `energy_certification_route` |
| 20(1) | 使用前须认证合格并随后获证。产品本体和包装物有明文依据，说明书未列入。认证未通过却称已获证时返回未定。 | `energy_certificate_location`、`energy_conflicting_certificate` |
| 19(2), 20(1) | 同一产品已获证且可在包装物上使用认证标志，若应标而未标能效标识，仍触发禁售。 | `energy_certified_still_barred` |
| 24(1) | 只查节能计划和节能技术措施的制定与实施。任一项只制定未实施，合并履行即为否。 | `energy_measures_joint` |
| 25(1) | 分别输出目标责任制建立情况和对指定集体或个人的奖励义务。未建立制度仍须奖励取得节能成绩者。 | `energy_reward_independent` |
| 26(1) | 节能教育和岗位节能培训均须定期开展。教育已定期开展而岗位培训待核，合并结果待核。 | `energy_training_both` |
| 24–26 | 用能单位身份未确认时，三条的履行和奖励判断均待核。 | `energy_unit_unconfirmed` |
| 28(1) | 能源生产经营单位向本单位职工无偿供能才命中第一项。任何单位实行能源消费包费制均命中第二项。特殊身份未确认仅使第一项待核，单位身份未确认则两项待核。 | `energy_supply_bars`、`energy_flat_rate_general`、`energy_supply_unconfirmed` |

目录适用、应标状态、申请与备案合规性、获证次序、节能成绩、定期开展和包费制性质均从外部核定。第 19 条第 2 款仅查禁售句，第 20 条仅查第 1 款的申请及真实标志使用依据。未列明的位置不能据此直接判为违法。第 24 条不推断实际降耗，第 25 条不判断奖励是否已发放。未确认包括明确不属该主体和身份待查，两者均不作履行评价。未据这些边界认定法律缺陷或解释冲突。
