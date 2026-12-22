---

## 预算监督与预算执行报告

[《中华人民共和国预算法》](https://www.jgj.sh.gov.cn/xxgk/zcwj/jfgl/20240531/1f7e63cae8304eed846521f9501ff67b.html) · cn_05_019 · 第二次修正施行 2018-12-29 · 核对 2026-12-19

模块 `CnLaw.Semantics.Economic.Budget.Oversight` · 命名空间 `CnLaw.Semantics.Budget.Oversight`

所引文字与固定镜像一致 `lexifina/china-law@8cfb75cf/法律/预算法`。主体不适格或待核时，相关判断待核。否定限于所问条件。

| 条款 | 核验边界 | 定理 |
| --- | --- | --- |
| 83(2)–(3) | 县级以上地方人大及其常委会监督本级和下级预算、决算。单份对象同时标成本级和下级时待核。乡、民族乡、镇人大只查本级。 | `budget_local_reach` `budget_town_reach` |
| 84 | 各级人大和县级以上人大常委会组织调查，重大事项或特定问题任一成立即可。调查已开展时，有关政府、部门、单位和个人须如实反映情况并提供必要材料，缺一即未满足。 | `budget_investigation_grounds` `budget_investigation_cooperation` |
| 85 | 核实会议机关、代表或组成人员、预算决算问题及受问政府或财政部门后，会期内依法定程序提出询问或质询即须及时答复。只核触发条件。 | `budget_reply_trigger` `budget_reply_negative` |
| 86 | 国务院及县级以上地方政府向本级人大常委会报告预算执行情况。按整月含首尾，6 至 9 月符合，5、10 月不符。月份缺失或超出 1 至 12 时月份待核，已知报错对象仍不符合。 | `budget_window_partition` `budget_annual_route` `budget_annual_missing` `budget_annual_edges` |
| 87 | 下级政府须定期向上一级政府报告。只报更高层级或未满足定期要求，均不满足本句。频率另核。 | `budget_regular_reporting` |
| 88 | 各级财政部门向本级政府报告，另查向上一级政府财政部门报告。地方只报本级时第一项满足、第二项未满足。中央无上一级，保留本级结果，第二项待核。 | `budget_finance_recipients` `budget_finance_top` |

[《中华人民共和国预算法实施条例》](https://app.www.gov.cn/govdata/gov/202008/20/461993/article.html)第74、75条分别规定每月向本级报告和地方定期向上一级报送。两项可分别取证。第87、88条只核报告，不核监督履职，不将第86条月份移用于其他报告。
