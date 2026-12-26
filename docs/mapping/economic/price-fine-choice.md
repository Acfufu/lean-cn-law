## 《价格法》何时可以不并处罚款，拒停营业能否借用财物价值计罚？

模块 `CnLaw.Semantics.Economic.Price.FineChoice`，命名空间 `CnLaw.Semantics.Economic.Price.FineChoice`

[市场监管总局所载《中华人民共和国价格法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/jls/art/2023/art_3da9131ab041449d9af2af886ee33766.html)（1997-12-29 通过，1998-05-01 施行）。限本法调整的经营者。第47条特别范围、违法认定、一般减免及具体执行另审。沿用 [原模型](price-law-whole.md) 第42、43条各第1款的法源及投影 `art42p1Projection`、`art43p1Projection`，分别核对经营者、触发条件、处罚内容与金额。不增加条数。

| 条款 | 拟案审查 | 定理 |
|---|---|---|
| 第42条第1款 | 违反明码标价规定时须责令改正，没收额要与依法应没收的违法所得相符。罚款填零表示不并处，500000 分可取，500001 分排除。所得未知时保留待核，漏责令改正、超额或违规明确不成立均能独立排除本条支持。 | `marking_known`、`marking_missing`、`optional_vs_required` |
| 第43条第1款 | 暂停相关营业命令加不停止，对应相关营业所得。依法登记保存加转移、隐匿、销毁任一行为，对应所涉财物价值。任一路径成立即触发罚款，分别检验同一正额是否在对应基数的一至三倍闭区间。 | `assessment_spec`、`band_known`、`band_unknown`、`separate_bases`、`zero_vs_missing` |

例如拒停与隐匿同时成立，所得1分、财物价值4分。拟罚3分仅符合所得路径，4分仅符合财物路径。未知基数不能确认正额，已知零基数在数学上排除所有正额。原模型保留零基数的法律处理待核。这里不推出免罚、替代基数或合并方案。

[《价格违法行为行政处罚规定》第13、16条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/jls/art/2023/art_24015b958b234283ae089ee0ee426c0a.html)涉及多付价款时须先处理限期退还、必要时公告查找及拒退或届期未退的没收程序。输入金额须经该程序核定，不能直接使用多收总额。
