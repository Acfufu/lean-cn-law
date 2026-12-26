## 未按要求报告外商投资信息，何时进入罚款阶段？

模块 `CnLaw.Semantics.Economic.ForeignInvestment.Reporting`，命名空间 `CnLaw.Semantics.ForeignInvestment.Reporting`。

[《中华人民共和国外商投资法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b8551debdf8a4ddd91a9cb1bdb80dd9e.html)于2019年3月15日通过，2020年1月1日施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=21)截至2026年3月12日列2019年通过版。按同一主体、同一报告期、同一资料判断，事实缺证或矛盾时记为待核。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 第34条第1、2款 | 国家建制。外国投资者或外商投资企业依适用报告类别，通过企业登记系统或企业信用信息公示系统向商务主管部门报送。具体要求须适用，内容与范围须确有必要。沿用既有共享规则，部门共享可得即不得再索取，即使已发责令也不能仅据此项未报处罚。独立的首次登记另核。 | `duty_iff`、`shared_excludes_fine` |
| 第37条 | 违反本法未按要求报送，进入责令限期改正路径。有效责令、超过末日和未按期改正缺一不可。末日由外部核定，使用同一连续日序。已知排除事由优先，其余证据不足时保留待核。 | `correction_iff`、`exposure_iff`、`excluded_iff`、`pending_iff`、`unresolved_iff` |
| 第37条金额 | 复用既有罚款模型，按分核对十万至五十万元，含两端。零表示拟不罚。 | `fine_iff`、`mapped_bounds` |
| 第38条 | 报告违法或同一主体其他违反法律、法规的行为由有关部门依法查处。依国家规定纳入信用信息系统，条件待核时不能仅凭查处就认定纳入，也不必先满足第37条罚款条件。 | `credit_iff`、`credit_excluded_iff`、`credit_before_fine` |

例如企业漏报必要且无法共享的应报资料，商务主管部门有效责令的末日为第40日。当天尚未逾期，第41日确认未按期改正，拟罚99,999.99元低于下限，100,000元和500,000元在本法范围内，500,000.01元超过上限。若共享可得性待核，其余事实相同，罚款判断待核。

[《外商投资信息报告办法》](https://tfs.mofcom.gov.cn/bmgz/art/2021/art_f4f97e7b27f44e608d8fed3f8b2e2c63.html)第19、25条区分通知补报或更正与责令改正，各有20个工作日的规定，并按情形分十万至三十万元、三十万至五十万元两档。通知不能代替责令。模型外部核实程序和期限，仅核本法金额外框，不决定分档、减免、救济结果或实际入库。

合入文件后可复查七条抽取记录。第37条同款的义务记录与处罚记录分别核对，后者另核逾期和金额字段。

`python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_055 --articles 34 37 38 --file CnLaw/Semantics/Economic/ForeignInvestment/Reporting.lean`
