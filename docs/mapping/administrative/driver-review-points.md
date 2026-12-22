## 驾驶证到期审验、记分处置与延长资格

模块 `CnLaw.Semantics.Administrative.DriverSafety.ReviewAndPoints`，命名空间 `CnLaw.Semantics.Administrative.DriverSafety.ReviewAndPoints`。

[《中华人民共和国道路交通安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html)（`cn_04_044`）[第三次修正决定](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html)于2021-04-29公布施行。[2026-08-28现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)仍列此版。至2026-12-19检索未见后续修废决定，[修订草案](https://www.bjrd.gov.cn/xwzx/fzlt/202611/t20261117_4948735.html)不作依据。所引正文与固定镜像 `lexifina/china-law@8cfb75cf/法律/道路交通安全法` 一致。

| 条款 | 法定条件与核验边界 | 证明 |
| --- | --- | --- |
| 23 | 公安机关交通管理部门对本期应审且已到期的驾驶证实施审验。已实施时义务曾触发，待办消除。履行不明时待办未定。 | `licence_review_due`、`licence_review_outstanding` |
| 24(1) 第二句 | 达到含等于。规定分值前一分未达，恰好达到或再多一分均触发扣留、教育和重新考试。本句发还还须本次考试合格。 | `licence_points_reached`、`licence_points_edges` |
| 24(1) 第二句 | 任一分值缺失或门槛为零，两项待核。未达却报本次满分考试合格，保留未达判断，发还待核。 | `licence_below_limit`、`licence_points_missing` |
| 24(2) 首句 | 守法且一年内无累积记分才可延长。守法且未查得记分时，连续核清11个月仍待核，12、13个月均足。月数不明也不能抹去已查明的窗内记分。 | `licence_extension_record`、`licence_extension_months`、`licence_extension_missing` |
| 23、24(2) | 本期原定日应审且仅有此延期途径。未延期仍应审，延期不明则待核。已报延期却无法确认资格，到期义务待核。 | `licence_extension_not_automatic` |

限同一机动车驾驶人和驾驶证。主体未核或事实矛盾时相应输入待核。应审范围和时点由外部核定。[《机动车驾驶证申领和使用规定》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202412/t20241231_3978134.html)第72条第3款对所列车型规定周期免审，不能将免审等同于延期。观察窗起止另核，按同一终点连续覆盖的完整公历月衡量证据，仅查窗内记分，不能用清分后的余额替代记录。

[《道路交通安全违法行为记分管理办法》](https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/gabgz/11186803/index.html)第3条规定满分12分，第23条另涉及满分学习、罚款缴纳和同时暂扣时的发还时间。两部规章仅供衔接。模型不决定个案领证日、行政处罚或第24条第2款的具体办法制定权限。
