## 上路前要查什么，驾驶证何时仍须审验

模块 `CnLaw.Semantics.Administrative.RoadTraffic.DriverSafety`，命名空间 `CnLaw.Semantics.RoadTraffic.DriverSafety`。

[《中华人民共和国道路交通安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html)（`cn_04_044`）[第三次修正决定](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html)于 2021-04-29 公布并施行。2026-12-19 核对市场监管总局所载文本，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/道路交通安全法` 一致。检索全国人大网和政府网站，未见 2026-08-28 后通过的新修订。

每行只判断所列条件。材料缺失或矛盾时，相应事实未定。必要条件有一项明确不成立，合取即不成立。独立禁止事由有一项成立，其他事由未查清也不影响该禁止。

| 条款（条、款） | 条件与边界 | 证明 |
| --- | --- | --- |
| 18(1) | 拟上路的非机动车依法应登记且事前未经公安机关交通管理部门登记，才有本款障碍。当地规定决定应登记范围。登记未核实时，已知应登记也不能断言未登记。 | `nonmotor_registration_barrier` |
| 19(2) | 普通申请须符合国务院公安部门规定的条件并考试合格，公安机关交通管理部门才按本款发给相应类别驾驶证。仅考试合格不足。 | `ordinary_driver_issue_conditions` |
| 19(3) | 境外持证人符合规定条件且经公安机关交通管理部门考核合格，可以获发中国驾驶证。考核未定时，持证和符合条件仍不足以确认许可。 | `foreign_driver_issue_conditions` |
| 21(1) | 驾驶人上路前是否认真检查机动车安全技术性能与车辆隐患分判。即使检查完毕，安全设施不全、机件不达标或其他安全隐患仍可独立触发禁驾。 | `predrive_vehicle_risk_test`、`predrive_inspection_independent` |
| 22(2) | 饮酒、服用国家管制的精神药品或麻醉药品、妨碍安全驾驶的疾病、影响安全驾驶的过度疲劳分别足以禁驾。车况安全也不能消除疲劳禁驾。 | `driver_impairment_bar_test`、`inspected_vehicle_driver_bar` |
| 23(1) | 本期依法已到期且公安机关交通管理部门尚未审验，审验仍待履行。到期状态由外部依据法律、行政法规及已生效延期核定。 | `licence_review_outstanding` |
| 24(2) | 驾驶人守法且一年内无累积记分才具备本句延期条件。即使两项均成立，已经到期且未审验时，审验仍待履行。 | `licence_extension_eligibility` |

一年内无累积记分按适用办法外核，不计算起止日。模型不认定已发证、已批准延期、整体通行资格或处罚。上述反例针对把不同条件混同的推论，未发现足以认定规范冲突或解释分歧的依据。
