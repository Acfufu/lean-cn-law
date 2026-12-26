## 转运途中能否直接紧急用药？

模块 `CnLaw.Semantics.Administrative.PublicHealthEmergency.Treatment`，命名空间 `CnLaw.Semantics.PublicHealthEmergency.Treatment`。

[《中华人民共和国突发公共卫生事件应对法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_e8dee9361eaa4d83a63f0c603dbf2df1.html)（`cn_04_081`，[2025-09-12 公布](https://www.moe.gov.cn/jyb_xwfb/s6052/moe_838/202509/t20250915_1413490.html)，2025-11-01 施行）。先按第2条核定适用法，重大传染病疫情有传染病防治法特别规定的从其规定，两法未规定时适用突发事件应对法。本专题仅判断适用本法时的救治要求和授权。

患者因应急处置需要及时转至有相应救治能力的医疗机构，途中防护已落实。即使这些事实全部成立，两种用药授权仍各有成立、否定、待核三种可能。

| 条款 | 核对方法 | 定理 |
| --- | --- | --- |
| 第42条两款 | 分开记录未触发、触发待核、已触发及其履行状态。合取中一项明确不符即否定，全部肯定才成立，其余待核。 | `review_cases` |
| 第42条第1款 | 医疗机构须开展救治、优化方案、提升诊断和救治能力。实际救治中另查注重发挥中西医各自优势、提高效果的工作，不要求个案治愈。 | `care_status`、`combined_status` |
| 第42条第2款 | 县级以上地方政府须建衔接顺畅的快速转运机制。个案按应急需要及时转至具备相应能力的医疗机构。即使需要待核，已开始转运仍须采取必要防护。及时性和必要性依个案核实。 | `transport_status`、`underway` |
| 第43条第1款 | 医师因救治紧急需要，依国家统一诊疗方案，在相应范围、期限内可采用说明书未明确的用法。特别重大等级不属本款条件。 | `offLabel_status` |
| 第43条第2款 | 特别重大事件中，国务院卫生健康主管部门根据救治需要提出建议，国务院药品监督管理部门就该建议组织论证同意后，方可在相应范围、期限内紧急使用。 | `consent_order`、`emergency_status` |
| 第43条两款 | 固定第42条第2款的个案转运和防护均已履行，分别改变国家方案期限和紧急使用范围的符合情况，模型中两款授权的九种状态组合均可达。 | `transfer_does_not_decide_medication` |

患者尚在途中，防护已落实，能否及时到达仍待核。若第43条第1款仅方案期限待核，医师用药授权也待核。若已确认只有建议、未经论证同意，则第2款授权不成立。

同一时间轴上同意在5，使用在6通过先后检查，使用在5或4不通过。粗粒度记录无法分辨先后时留空。范围、期限分别依各自方案或决定核实，缺证或冲突记待核。许可不产生用药义务，本款条件不符也不能推出其他依据下违法。

复现六句原文预检可在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_081 --articles 42 43 --file CnLaw/Semantics/Administrative/PublicHealthEmergency/Treatment.lean`。
