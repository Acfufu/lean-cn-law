## 特种设备出租前后的安全条件与义务分配

模块 `CnLaw.Semantics.Social.SpecialEquipment.LeasingSafety`，命名空间 `CnLaw.Semantics.Social.SpecialEquipment.LeasingSafety`。

[《中华人民共和国特种设备安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_ad5e293574484b48b45047ee0ede6099.html)（`cn_06_022`），2013-06-29 通过并公布，2014-01-01 施行。2026-12-19 核对市场监管总局文本，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/特种设备安全法` 一致。检索未发现 2026-08-28 后通过的修订或修改决定。

| 条.款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 22.1 | 其他单位承接电梯安装、改造或修理，须有制造单位委托和相应许可。即使受托人无证，已委托的制造单位漏做安全指导、监控、按规范校验或调试中任一项，仍会检出缺项。 | `lift_contractor_route`, `lift_maker_omission` |
| 26.1 | 同一缺陷须因生产原因造成、危及安全且具有同一性，才同时触发生产单位立即停产和主动召回义务。无需先有行政命令。 | `equipment_recall_trigger` |
| 28.1 | 无许可生产、国家明令淘汰、已经报废、未按规范维保、未经检验或检验不合格，任一项足以禁止出租单位出租。 | `unsafe_lease_grounds` |
| 29.1、28.1 | 出租期间分别查使用管理与维保。某项另有法律规定或有效约定即排除该项默认由出租单位承担的规则。即使另约维保，维保不合规仍禁租。 | `lessor_default_exceptions`, `maintenance_agreement_no_waiver` |
| 32.1、32.2 | 使用单位应选用取得许可生产并经检验合格的设备。淘汰、报废各自独立触发禁用。 | `equipment_use_requirements`, `equipment_use_prohibitions` |
| 28.1、32.1、32.2 | 排除全部禁租事由等价于满足使用的两项正面条件、排除两项禁用事由且维保合规。即使许可和检验均满足，淘汰仍同时禁租、禁用。 | `equipment_lease_use_bridge`, `phased_out_even_if_passed` |
| 34.1 | 使用单位已建岗位责任、隐患治理、应急救援三类制度仍需制定操作规程。“等”保留其他制度要求。 | `equipment_management_minimum` |

各判断按表列主体和活动分别适用。某一事实证据不足或相互矛盾时输入未定。仅缺检验记录不能断定未经检验。确认未检或检验不合格时，检验合格条件均为否。已有独立禁租事由时，其余事实未定不影响禁租。

跨条只比同一时点的设备条件。模型不指定替代义务人，不裁判约定效力、处罚或整体安全性，也不核制造单位自行施工、行政责令召回及实际安全运行。
