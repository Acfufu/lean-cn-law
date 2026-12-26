## 故意损坏人防设施的工作人员未构成犯罪，适用哪条责任规定？

模块 `CnLaw.Semantics.Administrative.AirDefensePlanning.Responsibility`，命名空间 `CnLaw.Semantics.AirDefensePlanning.Responsibility`。

[《中华人民共和国人民防空法》第50、51、53条](https://gdb.fujian.gov.cn/xxgk/zfxxgk/zc/flfg/202301/t20230106_6087841.htm)自1997-01-01施行。[2009-08-27修正决定](https://www.yixing.gov.cn/doc/2012/08/23/502789.shtml)第四部分第（一）项第75目将第50条引用的治安管理处罚条例改为治安管理处罚法，公布当日施行。采用固定语料 `cn_04_031` 的2009-08-27版，与[全国人大网现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=12)所载修正年份一致。

假设人民防空主管部门工作人员滥用职权，违反本法故意损坏人民防空设施。即使损坏发生在工程外，第50条仍可适用。若同一行为已确认不构成犯罪，第50条指向治安管理处罚法，第51条指向行政处分。若犯罪认定待定，两条各自还保留刑事追责。清单内各项是备选结论，`outside` 表示本条不适用这一可能性。若仅将滥用职权改为待核，且已排除第51条其余行为，第50条仍转引治安管理处罚法，第51条则同时保留行政处分和本条不适用。两条分别输出，不决定能否并处。

| 条款 | 核验边界 | 定理 |
| --- | --- | --- |
| 50前段 | 违反本法是共同条件。故意限定损坏设施。生产或储存危险品须在工程内。未列名物品仍须核实是否属于“等危险品”，仅据第27条列名腐蚀性物品不能代作判断。 | `facility_scope_iff`、`facility_exclusion_iff`、`dangerous_excluded_iff`、`storage_residual` |
| 50两分句 | `referral` 对应非罪转引，`facilityCrime` 对应刑事追责。范围与犯罪均待定时三项均保留。 | `facility_choices` |
| 51前段 | 身份限定全部行为。其他违法、其他失职可各自满足行为条件。身份待定不能直接排除。 | `staff_scope_iff`、`staff_exclusion_iff` |
| 51两分句及与50的关系 | `staffCrime` 对应刑事追责，`sanction` 对应行政处分。两条前段均成立时，清单相同当且仅当犯罪已确认。 | `staff_choices`、`coincident_routes_iff` |

每次只查同一主体、同一行为。外部核实违法、故意、地点、物品属性、身份、职务行为及犯罪认定，缺证或冲突填待定。未推定罪名、处罚种类和幅度、处分程序或救济。运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_031 --articles 50,51` 核对两条各第1款的两个分句，再用 `lake env lean CnLaw/Semantics/Administrative/AirDefensePlanning/Responsibility.lean` 复验定理和文末合成案例。
