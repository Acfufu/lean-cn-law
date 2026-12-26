## 建设项目占用国家重要湿地，何时计罚并申请法院执行

模块 `CnLaw.Semantics.Ecology.WetlandRestoration.Occupation`，命名空间 `CnLaw.Semantics.Ecology.WetlandRestoration.Occupation`。

[《中华人民共和国湿地保护法》](https://www.forestry.gov.cn/c/www/gkbmgz/300024.jhtml) 2021-12-24通过，第65条规定自2022-06-01施行。[截至2026-08-28的法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列2021年通过版。第19条第1款由 `control` 绑定国家严格控制占用的要求，不单独推出个案处罚。

| 条款 | 核验问题与结论 | 定理 |
| --- | --- | --- |
| 19.2 | 确认国家重要属性且四类明列例外及其他例外均排除，才确认禁令适用。明列例外包括国家重大项目、防灾减灾项目、重要水利及保护设施项目、湿地保护项目。仅其他例外未定时保留未定。 | `prohibition_iff`, `prohibition_excluded`, `open_exception` |
| 19.3 | 已避让即可。未避让时须确实无法避让、尽量减占并采取必要减损措施。可避让时，减损不能替代避让。 | `siting_iff`, `siting_failure`, `unavoidable_limits` |
| 19.4 | 建设项目规划选址、选线审批或核准时，国家重要湿地须征求国务院林业草原主管部门意见。省级重要或一般湿地须按权限征求县级以上地方政府授权部门意见。同时涉及时，中央记录不能补足地方缺项。 | `consultation_failure`, `consultation_iff`, `mixed_project` |
| 19.2、19.4、52 | 防灾减灾项目即使排除占用禁令，漏征中央意见仍不符合程序。例外本身不能确定是否违法擅占。 | `disaster_project` |
| 52 | 建设项目已占用时，分别核定国家重要属性、违反本法擅占。县级以上政府林业草原等有关主管部门按职责责停，限拆非法占地上新建的建筑物、构筑物和其他设施，并要求修复或其他补救。其他补救不能代替应有限拆。 | `liability_iff`, `orders_iff`, `orders_failure` |
| 52 | 按违法占用面积每平方米1000至10000元，含两端。候选总额以分计，平方米数为 `numerator / (denMinusOne + 1)`。交叉相乘，不取整。面积已知时，责任条件任一被排除或金额越界即否定。 | `fine_iff`, `fine_excluded`, `endpoints` |
| 52 | 面积缺测时，任意金额的幅度判断均待核。合并责任后，国家重要属性或违法擅占任一被排除即否定，否则待核。两者均成立时，100000分在1平方米时合格，2平方米时越界，缺测时待核。 | `missing_area_status`, `missing_area` |
| 52 | 零面积算式只容零。正面积上界不足一分时无整分候选。两者均不代作处罚或舍入决定。 | `zero_area`, `below_one_fen` |
| 52 | 作出处罚决定的部门依法申请人民法院强制执行。不停止建设、逾期不拆除任一即可。停建后仍须核对逾期未拆。 | `application_iff`, `stopped_construction` |

国家重要属性被排除或任一例外成立，禁令即不适用。确认未避让时，若可避让或任一必要措施缺失，选址、选线要求即未满足。应征而未征即不符合征求意见要求。未责停、应限拆而未要求限拆、修复与其他补救均未要求，任一项成立即不符合处置要求。各项检验中，既不能肯定也不能否定时均保留待核。

例如违法占用三分之一平方米，33333分和333334分越界，33334分和333333分在幅度内。等级、例外、无法避让、权限、违法擅占、逾期及面积测定均待外部核定。征求意见不要求赞成，模型不裁判批准效力、具体罚额或法院执行结果。

仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_020 --articles 19,52` 和 `lake env lean CnLaw/Semantics/Ecology/WetlandRestoration/Occupation.lean`。第19条四款逐款映射到 i_34 至 i_37。第52条两个投影共用含分号的整款原文，按处罚、程序两种关系分别核验 i_99 的两条记录。执行申请仅核同一处罚决定下的本条事由，其他法定程序另核。原文核验用于比对第19、52条的条文与映射字段。模型的适用范围与解释仍需独立法学复核。
