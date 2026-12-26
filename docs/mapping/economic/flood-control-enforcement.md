## 侵占防汛物资，谁能决定罚款？

模块 `CnLaw.Semantics.Economic.FloodControl.Enforcement`，命名空间 `CnLaw.Semantics.FloodControl.Enforcement`。

[《中华人民共和国防洪法》](https://yjglj.gz.gov.cn/gkmlpt/content/10/10574/post_10574556.html)依第65条自 1998-01-01 施行，[第三次修正](https://fgw.beijing.gov.cn/fgwzwgk/2024zcwj/flfggz/fl/202004/t20200422_3727774.htm)自 2016-07-02 施行。下列四条与该版固定语料一致。

[模型](../../../CnLaw/Semantics/Economic/FloodControl/Enforcement.lean) · [登记](../../../data/semantic_coverage/flood-control-enforcement.json) · cn_05_028

假设有人侵占防汛备用物料，已确认没有造成损坏。仍应停止违法行为、采取补救措施，第60条以损坏为前提的民事责任分支不成立。可以不罚款。拟罚五万元符合上限，多一分即超限。若流域管理机构的权限尚未查清，它能否决定这笔五万元的罚款仍待定。若拟罚五万元零一分，即使权限待定，也可直接排除这笔超额罚款。

| 条.款 | 判断 | Lean 定理 |
| --- | --- | --- |
| 37.1 | 单位和个人侵占防汛备用器材、物料，即使没有损坏也受禁。对象或行为未归类，分别保留证据状态。 | `protected_scope`, `unresolved_scope` |
| 60.1 | 从第37条违反进入本条，还须核本条对象范围。水库大坝在第37条明列，在本条是否落入“等防洪工程”单独给证。 | `dam_distinction`, `open_scope`, `trigger_exact` |
| 60.1 | 停止和补救与可选罚款分开。按分比较，含五万元。损坏、应受治安处罚、犯罪分别控制民事、治安、刑事分支。 | `consequences_exact`, `fine_cutoff` |
| 61.1 | 阻碍、威胁任一即可。须为防汛指挥机构、水行政主管部门或流域管理机构工作人员依法履职。与第60条相比，本条治安分支明列非罪条件。 | `obstruction_iff`, `obstruction_status`, `duty_branches`, `different_security_tests` |
| 63.1 | 本章一般行政处罚和措施由县级以上政府水行政主管部门或在国务院水行政主管部门规定权限内的流域管理机构决定。第59条排除在外。民刑责任不走这两条路径。 | `ordinary_forum`, `excluded_forum`, `proposed_fine_status`, `basin_fine_iff` |
| 63.1 | 第60、61条的治安处罚事项优先适用但书，决定机关另依治安管理处罚法确定。第60条普通罚款仍走一般路径。 | `security_priority`, `security_referrals` |

若当事人又威胁依法履职的上述工作人员，另核该行为。即使治安要件已具备，犯罪与否待定时，第61条两个分支仍待定。模型不认定犯罪、不决定能否并罚、赔偿额、裁量数额或外法规定的具体机关。零只测试上限，`none` 表示选择不罚款。

运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_028 --articles 37,60,61,63` 查看原文与抽取，运行 `lake env lean CnLaw/Semantics/Economic/FloodControl/Enforcement.lean` 复现定理。七个投影依次对应 i_82、i_120、i_121、i_123 的 1、1、2、3 条记录。第63条的三条改述逐一精确回指原文。
