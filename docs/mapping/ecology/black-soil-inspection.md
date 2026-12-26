## 拒绝或阻碍黑土地保护检查后，何时可以罚款？

模块 `CnLaw.Semantics.Ecology.BlackSoil.Inspection`，命名空间 `CnLaw.Semantics.BlackSoil.Inspection`。

仅有拒绝检查的事实，不能据此认定罚款条件已齐。假设县级有关部门在职责范围内依法联合检查黑土地保护和质量建设，经营者拒绝检查。按第34条，县级以上地方人民政府有关部门应责令改正。未核实后续情况，罚款根据待定。若核实经营者在该责令后拒不改正，拟罚 2,000 元和 20,000 元均在本条幅度内，19,999.99 元也在幅度内，20,000.01 元则超出。

[《中华人民共和国黑土地保护法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019525.shtml)（cn_07_021）2022-06-24 通过，第38条规定自 2022-08-01 施行。[2026-11-06 修改决定第十二部分](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)自公布之日起施行，对本法仅改第10条。下列两条各一款，已逐款对照生态环境部全文和仓库固定版 2022-06-24（镜像 8cfb75cf）。

| 条款与投影 | 事实和输出 | 定理 |
| --- | --- | --- |
| 第27条第1款，`jointProjection` | 自然资源、农业农村、水行政等有关部门名单开放。核县级以上、按职责、依法、联合和两类事项。任一要件被否定即排除完整符合。无否定但有待核项时，结论未定。 | `joint_iff`、`joint_excluded` |
| 第34条第1款前段，`responseProjection` | 复用检查合法性及保护事项。联合检查符合第27条时，拒绝或阻碍任一成立即触发责令改正。未联合仍须独立查明是否依法检查保护情况。只查质量建设且明确未查保护时排除此路径。 | `order_iff`、`order_excluded`、`joint_to_order` |
| 第34条第1款后段，`responseProjection` | 另核同事项主管部门实际责令及其后拒不改正。未改正的状态本身不能证明拒不改正。已查明未作出责令且后项未明，排除本条罚款。若同时确认拒不履行该命令，记录冲突，后续阶段未定。 | `follow_up_cases`、`fine_status`、`fine_iff`、`disputed_order` |
| 第34条第1款罚款数额，`responseProjection` | 按分核闭区间 [200000, 2000000]。区间内继承罚款根据的三态，区间外仅否定拟议金额。 | `amount_cases`、`endpoints` |

同一事实缺证或冲突记未定。合取中独立要件已否定可排除，析取中一项成立即可确认。机关权限、合法性及拒不改正由外部核实。模型不选定罚额，不增设期限，也不判断其他处罚依据或救济程序。

复现时先运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_021 --articles 27 34`，再运行 `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Ecology.BlackSoil.Inspection`。
