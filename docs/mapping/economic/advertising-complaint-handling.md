## 违法广告第七个工作日处理、第八个工作日告知，是否及时？

[《中华人民共和国广告法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_5474cf75173c45d6a0379730fb4e8d97.html)第53、72条，cn_05_022。[第二次修正决定](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html)于2021-04-29公布并施行，固定语料同版。第74条的2015-09-01是修订本的施行日。核对日期为2026-12-26。

对已经收到的投诉，处理和告知都须在七个工作日内完成。第七日处理、第八日告知，期限要求未满足。把同一收件改为纯举报，条文仍要求处理、告知并保密，但起算用语只提投诉。明文口径返回 `none`，并列口径假设从收到举报起算，返回 `some .negated`。两种读法留待复核。即使没有明示起点，市场监管部门对经举报的违法广告未依法查处，仍可单独核对责任人员的处分条件。

| 条款与抽取记录 | 判定范围 | 定理 |
| --- | --- | --- |
| 53.1 i_81[0–1]、53.3 i_83[0] | 任何单位或个人可向市场监管部门和有关部门投诉、举报。两类部门须公开受理渠道。列出电话、信箱、电子邮件地址，未裁定渠道组合。有关部门对两类人均须保密，身份未核或履行情况未核按三态计算。 | `protection_and_channels`、`confidentiality_result` |
| 53.1 i_81[2] | 分别检查处理和告知。第七日内完成含本数，当日结束仍未完成即未满足。第六日结束仍未完成或证据未知均待定，一项确已逾期足以否定整体及时性。 | `step_boundaries`、`complaint_result`、`complaint_on_time`、`missed_notice`、`report_readings` |
| 53.2 i_82[0–1] | 部门不依法履职时，任何单位或个人可向其上级机关或监察机关举报。收件机关应依法处理并及时告知举报人结果。“及时”另核，未移植七日。 | `review_route` |
| 72.1 i_114[0] | 监测发现、投诉、举报任一来源均可。须另查广告违法、市场监管部门未依法查处，以及本人属于负有责任的主管人员或直接责任人员。 | `omission_result`、`omission_iff`、`no_source`、`report_without_clock` |
| 72.2 i_115[0] | 市场监管部门或负责广告管理相关工作的有关部门工作人员，玩忽职守、滥用职权、徇私舞弊任一成立即依法处分。 | `staff_result`、`staff_iff` |
| 72.3 i_116[0] | 按同一人同一行为匹配前两款之一及相应犯罪认定，不能跨行为拼接，也无需先作出处分。 | `criminal_result`、`criminal_iff`、`unmatched_crime` |

### 纯举报的两个问题

`Clock` 选择起算解释，`Evidence` 记录每项办理的证据。两者都由模型引入。明文口径的 `none` 表示本款未明示纯举报起点。采用并列口径时，若两项完成情况都不清楚，结果为 `some .undetermined`。

第72条第一款另查是否应处分。仅有举报，已确认广告违法、市场监管部门未依法查处、本人是直接责任人员时，处分条件成立。仅把违法性改为待核，结果待定。若已确认部门依法查处，则本款条件不成立。

### 复现与边界

在仓库根目录运行 `lake env lean CnLaw/Semantics/Economic/Advertising/ComplaintHandling.lean`，检查模块 `CnLaw.Semantics.Economic.Advertising.ComplaintHandling` 末尾的例子。用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_022 --articles 53,72` 对照六款九条记录。

每次输入同一收件事件，投诉和举报同时提出时可对投诉部分按投诉路径检查。工作日序号由外部按适用日历和起算规则核定，`done 0` 可表示计数开始前已办结。是否依法履职、是否构成犯罪须独立认定。未从逾期推导处分，未选择处分种类、刑罚或其他规范下的期限。
