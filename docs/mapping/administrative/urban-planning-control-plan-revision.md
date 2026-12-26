## 修改控规，县政府所在地镇能按一般镇程序报批吗？

[《中华人民共和国城乡规划法》](https://www.mee.gov.cn/ywgz/fgbz/fl/201906/t20190605_705768.shtml)第70条规定自2008年1月1日施行。2015年首次修正，本专题采用[2019年4月23日第二次修正、当日施行的版本](https://www.samr.gov.cn/fgs/fzxc/art/2023/art_eaa1a373f7c94d239a4d4d0d49dacfbb.html)，对应固定语料 `cn_04_050@2019-04-23`。

[控规修改模型](../../../CnLaw/Semantics/Administrative/UrbanPlanning/ControlPlanRevision.lean)的模块为 `CnLaw.Semantics.Administrative.UrbanPlanning.ControlPlanRevision`，命名空间为 `CnLaw.Semantics.UrbanPlanning.ControlPlanRevision`。

县政府所在地镇适用第20条第二句。假设已按镇总体规划要求修改控规，镇政府报了上一级审批，但县规划主管部门没有组织编制。即便原审批机关已事先同意，仍缺县级程序。所在地待核时，用 `candidates.expected` 保留两条路径。两路结论不同，`townCheck.expected` 返回待定。两路都满足或都不满足时可以给出共同结论，仍不据此推定所在地。

| 条款 | 同一轮修改的核查事项 | 定理 |
| --- | --- | --- |
| 19 第1款 | 市规划主管部门依城市总体规划组织编制。本级政府批准后分别报本级人大常委会和上一级政府备案。分别核对两处备案与批准的先后。编制主体已核实且一处备案晚于批准时，另一处待核则结论待定。 | `one_filing_pending`、`local_status`、`dual_filing_iff`、`one_filing_missing` |
| 20 第1款 | 一般镇由镇政府依镇总体规划组织编制并报上一级审批。所在地镇由县规划主管部门依镇总体规划组织编制，县政府批准后履行同类双备案。 | `town_status`、`seat_priority`、`uncertain_seat` |
| 48 第1款前段 | 组织编制机关论证必要性、征求规划地段内利害关系人意见、向原审批机关作专题报告。原审批机关同意须早于编制修改方案。 | `review_status`、`control_status`、`control_iff`、`missing_consultation`、`no_cure` |
| 48 第1款后段 | 涉及城市或镇总体规划强制性内容须先改总体规划。修改后的控规按第19、20条报批。 | `master_order`、`audit_routes`、`candidate_tracks`、`seat_filing_required` |
| 48 第2款 | 转第22条。乡、镇政府组织编制并报上一级审批。村庄规划另查报送前村民会议或村民代表会议讨论同意，乡规划不加此项。 | `rural_status`、`rural_split`、`village_alignment` |

设共同条件和一般镇手续均满足，县规划主管部门已组织编制，县政府批准顺位为 4，报本级人大常委会备案顺位为 5。若为县政府所在地镇，报上一级政府备案顺位也是 5 时核查通过，确证未备案（`absent`）时不通过，备案待核（`pending`）时结论待定。同样是这项备案待核，一般镇通过，所在地未明的镇待定。按本模型的证据约定，其他必需环节如有一项确证不满足，合取结果仍为否定。

用 `audit.expected` 检查控规，`review.expected` 分查各项，`ruralCheck.expected` 查乡村转引。辅助定理 `precedes_status` 说明如何比较两项事件。事件编号为已核先后顺位。同日顺序不明用 `pending`，确证同时才给相同编号。先改要求针对控规修改，未前移到论证阶段。若涉及强制性内容尚未查明且确未先改，该项待定。已先改则两种可能都满足。外部核实机关、对象、同轮材料、强制性内容及意见征求事实。这里只检查列明程序是否完成，不推断备案逾期、审批效力、同意裁量或补偿数额。第26条参与程序和第50条补偿另见[参与专题](plan-submission-participation.md)及[许可专题](urban-planning-permits.md)。

在已构建依赖的仓库运行 `lake env lean CnLaw/Semantics/Administrative/UrbanPlanning/ControlPlanRevision.lean` 复现定理和案卷正反例。用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_050 --articles 19 20 48` 对照四款七条记录。第20条抽取用分号连接两句，解码分别核对两条路径。
