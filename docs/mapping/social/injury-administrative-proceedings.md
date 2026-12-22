## 工伤认定行政案件何时中止，依法更正后如何裁判？

模块 `CnLaw.Semantics.Social.WorkInjury.AdministrativeProceedings`，命名空间 `CnLaw.Semantics.WorkInjury.AdministrativeProceedings`。

[最高人民法院关于审理工伤保险行政案件若干问题的规定](https://www.court.gov.cn/fabu/xiangqing/6775.html)第2、9条，法释〔2014〕9号，2014年4月21日通过，6月18日公布，9月1日起施行。个案时间效力另核。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 2 | 法院受理后，发现原告或第三人在行政起诉前已就劳动关系存在与否申请劳动仲裁或提起民事诉讼，应中止审理。不同程序的主体、争点和时间不得拼接。 | `qualifying_iff`、`stay_iff`、`stay_negated_iff`、`separate_proceedings` |
| 第2条记录边界 | 已受理但没有找到先前程序，记录完整时排除本项事由，记录尚未查全时待核。 | `empty_records` |
| 9(1) | 申请人或用人单位隐瞒情况或提供虚假材料导致认定错误，行政部门可以在诉讼中依法更正。更正权限不等于已经更正。 | `causal_iff`、`correction_iff`、`permission_without_correction` |
| 9(2) | 依法更正且原告不申请撤诉，行政部门作原认定时有过错则应判决确认违法，无过错则可以驳回诉讼请求。过错未明时两项均待核。 | `dispositions_iff`、`fault_separates` |
| 法源定位 | 分别核实中止、更正权限和裁判规则。 | `provision_locations` |

先后不明、举证不足时保留未定，已知的充分事由或确定欠缺的必要条件仍可决定相应结果。模型不决定恢复审理时间、是否构成工伤或待遇数额。
