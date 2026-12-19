---

## 集会、游行、示威的举行与现场处置

[《中华人民共和国集会游行示威法》](https://www.gjxfj.gov.cn/2009-08/27/c_139952810.htm) · cn_02_015 · [2009-08-27 修正施行](https://www.caac.gov.cn/PHONE/XXGK_17/XXGK/FLFG/201601/t20160112_26500.html) · [2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) · 核对日 2026-12-18

模块 `CnLaw.Semantics.Constitutional.Assembly.ConductDispersal`，命名空间 `CnLaw.Semantics.Assembly.ConductDispersal`。

国家信访局文本第7、27条列项前用半角冒号，固定镜像 `lexifina/china-law@8cfb75cf/法律/集会游行示威法` 用全角冒号。引文止于冒号前。以下限本法适用的同一次活动，事实未核或证据冲突记未决。

| 条款 | 判断条件和限度 | 定理 |
| --- | --- | --- |
| 5 | 携带武器、管制刀具、爆炸物任一类，使用暴力或煽动使用暴力，均触及禁止。物品归类另核。 | `assembly_prohibited_iff` |
| 20 | 为保障依法举行的游行行进，负责维持交通秩序的人民警察可以临时变通执行交通规则。 | `procession_traffic_iff` |
| 21 | 游行中因不可预料的情况不能按许可路线行进，人民警察现场负责人有权改线。交通执勤身份本身不足以确认改线权。 | `procession_reroute_iff`、`procession_distinct_roles` |
| 25.1 | 逐项核对目的、方式、标语、口号、起止时间、地点、路线及其他许可事项。至少一项已证偏离时，偏离成立。全部排除时，偏离不成立。其余情形待核。 | `assembly_departure_clear`、`assembly_departure_established_iff`、`assembly_departure_undetermined_iff` |
| 26 | 违反治安管理法规、进行犯罪活动或煽动犯罪均受禁止。三项事实分别核定。 | `assembly_order_breach_iff` |
| 27.1(1) | 须申请时，未依法申请或申请未获许可即满足该项。免申请和视为许可须先核实。 | `assembly_permit_ground` |
| 27.1 | 人民警察应当制止的事由有申请或许可问题、偏离列明的7类事项、进行中危害公共安全或严重破坏社会秩序。危险已确认时，其他事由未核不影响结果。仅偏离其他许可事项违反第25条，但单凭此点不触发本款。 | `assembly_stop_grounds`、`assembly_other_only`、`assembly_danger_despite_unknown` |
| 27.2 | 有前款事由且不听制止，现场负责人有权命令解散。明确告知离场时限和指定通道后，限时内拒不离去才进入强行驱散阶段。带离或立即拘留还查本人拒不服从且继续滞留。否认告知却肯定拒绝该限时要求，两项强制判断未决。只有其他事项偏离，即使后续事实齐备也不能据此带离。 | `assembly_order_authority`、`assembly_dispersal_steps`、`assembly_personal_refusal`、`assembly_notice_conflict`、`assembly_other_no_escalation` |
| 27.3 | 对参加人，符合本款的越线、进入特定范围或其他违法犯罪行为任一成立，人民警察可强行带离或立即拘留。无需第2款拒不解散。参加人身份否定或未核时未决。 | `assembly_direct_grounds`、`assembly_nonparticipant`、`assembly_independent_paths` |

第27条第2款联读[《中华人民共和国集会游行示威法实施条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=345)第23条（2011-01-08 修订本）。限定时间由现场告知，法律未在该款设固定分钟数。模型只核程序条件，具体手段的必要性和其他国家规定另查。第3款不依据物理位置自动认定越线或进入，许可、批准的影响未明时相应事实未决。

第20、21条分别核对交通变通与改线，主体不符时不推断其他职权。实际改线对许可路线的影响另核。第25条只查第1款。申请程序、距离和时间端点见[许可专题](assembly-permits.md)。本专题不判断活动整体合法性、刑责或行政处罚。
