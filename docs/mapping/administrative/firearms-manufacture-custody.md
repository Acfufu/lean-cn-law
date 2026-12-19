## 枪支制造、配售核证与日常保管

模块 `CnLaw.Semantics.Administrative.FirearmsControl.ManufactureCustody`，命名空间 `CnLaw.Semantics.FirearmsControl.ManufactureCustody`。

[《中华人民共和国枪支管理法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_03a88157bf8a49c19f6b35a2e3ce5c19.html)（`cn_04_030`）采用 [2015-04-24 第二次修正并施行的文本](https://slhp.ezhou.gov.cn/zwgk/zc/qt/202110/t20211022_434577.html)。2026-12-18 核对市场监管总局正文，所引片段与固定镜像一致（`lexifina/china-law@8cfb75cf/法律/枪支管理法`）。第25条引导句末官网用半角冒号，镜像用全角，引至冒号前。检索 2026-08-28 后的修改、废止决定，未见本法变动。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

| 条款 | 核验情形与边界 | 证明 |
| --- | --- | --- |
| 13 | 制造或买卖逐项查许可。已实施且确认未经相应许可才命中禁令。 | `firearm_prohibition_iff` |
| 14 | 公务用枪制造者须为国家指定企业，另核制造许可。 | `firearm_designation_iff` |
| 15(1–3) | 民用制造企业由国务院有关主管部门提出，国务院公安部门确定并发证。配售企业由省级人民政府公安机关确定并发证。 | `firearm_maker_steps`, `firearm_dealer_steps` |
| 19 | 配售民用枪支须核配购证件，品种、型号、数量均须相符。兼售弹药时只核持枪证件，即使三项全符，也只满足弹药的核证要求。适用时，弹药核证结果区分已核对、确认未核对和证据不足。范围外或适用性不明时结果未定。 | `firearm_sale_match`, `firearm_ammo_distinct`, `firearm_ammo_status` |
| 23(1–2) | 配备、配置枪支的单位和个人均核妥善保管及安全。单位另核责任明确、专人负责、牢固专用设施和枪弹分存。 | `firearm_custody_scope`, `firearm_unit_storage` |
| 25(1.1) | 携枪须同时携持枪证件。确认未携证才触发本项公安机关扣留枪支，证件情况不明时扣留待定。是否已携证不影响携枪触发的义务。 | `firearm_detain_iff`, `firearm_carry_duty` |
| 25(1.3) | 被盗、被抢、丢失任一项成立即须立即报告公安机关。是否已经立即报告另核。 | `firearm_report_trigger`, `firearm_immediacy` |
| 26(1–2) | 不再符合持枪条件时，公务用枪由所在单位收回，枪证缺一仍未收齐。民用枪支须连证及时上缴发证公安机关，未及时上缴才触发本款公安收缴。及时上缴不改变失格已触发上缴义务的判断。 | `firearm_employer_pending`, `firearm_civil_collection`, `firearm_civil_surrender_duty` |
| 27(1–2) | 报废也须向发证公安机关上缴枪证。两种上缴事由分别判断，及时性未核不能肯定收缴。报废枪支须及时销毁，由省级人民政府公安机关组织实施。及时上缴不改变报废已触发上缴义务的判断。 | `firearm_scrap_collection`, `firearm_disposal_iff`, `firearm_surrender_uncertain`, `firearm_scrap_surrender_duty` |

每次核同一事项。适用范围、主体或证据一致性未获确认时返回未决。否定仅针对所问条件。第25条限配备、配置枪支的单位和个人，第27条上缴主体为配备、持有枪支的单位和个人。“立即”“及时”由个案核实，不换算为小时。

本专题从已核定的报废状态出发，不判断技术报废标准。未计算第15条证件期限，未核第19条帐册及第23条交接等制度。第28条按公安机关指定时间、地点查验，未写年度频次，见既有查验专题。处罚另查。
