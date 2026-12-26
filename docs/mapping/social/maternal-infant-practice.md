## 产前诊断有机构许可就够吗？鉴定胎儿性别何时触发处分？

模块 `CnLaw.Semantics.Social.MaternalInfantHealth.Practice`，命名空间 `CnLaw.Semantics.Social.MaternalInfantHealth.Practice`。

[《中华人民共和国母婴保健法》](https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992827.html)（cn_06_011）自1995-06-01施行，2009-08-27首次修正，2017-11-04[第二次修正](https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm)，次日起施行。第33条第2款已删去家庭接生人员。五款与固定语料 `corpus/national/cn_06_011/articles` 对照。

| 条款 | 判断 | 定理 |
| --- | --- | --- |
| 第32条第1款 | 逐项核查医疗保健机构。国务院卫生行政部门规定的条件、技术标准和县级以上地方卫生行政部门许可缺一不可。 | `institution_status` |
| 第33条第1、2款并读第32条第1款 | 遗传病诊断、产前诊断人员须经省级卫生行政部门考核。婚前医学检查、结扎、终止妊娠手术人员须经县级以上地方卫生行政部门考核，含县级。均须相应合格证书。 | `practitioner_status`, `access_iff`, `access_pending` |
| 第32条第2款 | 任何主体以技术手段鉴定胎儿性别，医学上确有需要排除本款禁止。 | `forbidden_status` |
| 第37条 | 母婴保健人员违反本法出具有关虚假医学证明或违反本法进行胎儿性别鉴定，任一成立即由医疗保健机构或者卫生行政部门根据情节给予行政处分。 | `discipline_iff`, `discipline_negated_iff`, `discipline_pending_iff` |
| 第37条并读第32条第2款 | 情节严重才依法取消执业资格。医学例外不排除该次鉴定另有违反本法的依据，亦不排除独立的违法虚假证明。 | `cancellation_status`, `need_controls`, `independent_proof` |

模块对全部输入核对 `accessRule.expected` 的机构许可、个人考核顺序，核对 `banRule.expected` 是否按医学例外判断禁止，并逐项核对 `disciplineRule.expected` 的第一项行政处分和第二项取消执业资格。

机构条件、标准、省级许可和个人相应证书均已确认时，个人经省级考核符合产前诊断的上述门槛。只将个人考核改为已确认最高为县级，结果就变为不达标。仅查到县级记录而省级考核尚待核实时，不能排除省级考核。婚前医学检查在同样条件与证书齐备、机构许可及个人考核均为县级时满足两条门槛。未查明层级用 `none`，已排除合格机关用 `some .absent`。必要条件已否定即不达标，其余有待核则保留未定。

对已确认的从业人员，若技术鉴定属实且无其他违法依据或违法虚假证明，医学需要未明则处分待核，已排除医学需要则处分成立。此时严重性未定只影响取消资格。其他违法依据须针对该次鉴定且属于违反本法，严重性须针对相关行为。严重性、违法事实和医学需要由外部核定，不推算处分种类、实际执行或救济。

[实施办法](https://www.jiangyin.gov.cn/doc/2025/06/25/1369741.shtml)（2023年修订）第23、35条另有疑似伴性遗传病需鉴定性别时的指定机构、诊断机构和人员省级许可及产前筛查机构县级许可等要求。这里仅验本法必要条件，不把许可等同考核，也不输出全部执业合法性。

用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_011 --articles 32 33 37` 对照款项。运行 `lake env lean CnLaw/Semantics/Social/MaternalInfantHealth/Practice.lean` 复算模块内全部 `example`。在本专题提交上运行 `python3 scripts/build_norm_verify.py --report --coverage-base f3c669ed6ddef880e3c75ebd9ac9b8df0f8e8e49` 查看整条核验结果。
