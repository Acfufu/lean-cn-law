## 矿产违法举报已收到，违法事实待查时谁应处理？

[《中华人民共和国矿产资源法》](https://zrzyt.fj.gov.cn/zwgk/zcfg/flfg/202411/t20241111_6564367.htm) · cn_07_005 · 2024-11-08修订，依第80条自2025-07-01施行。2026-12-26对照固定语料，第56、61条文字一致。

模块 `CnLaw.Semantics.Ecology.MineralResources.Reports` · 命名空间 `CnLaw.Semantics.MineralResources.Reports`

县自然资源主管部门收到有关违法开采的举报。假定属其职责，开采活动在监管范围内，是否违法尚待核实。接报处理与加强检查两项义务成立，针对违法行为的查处条件待核。即使事后证实处理方式合法，已确认的迟延仍不符合及时处理要求。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 56(1) | 县级本级和更高层级均入范围。自然资源主管部门和其他有关部门依职责加强对勘查、开采、矿区生态修复等活动的检查。依法及时查处另看违法事实，无须先有举报。 | `channel_boundary`、`enforcement_partition`、`inspection_before_finding` |
| 56(2) | 上级有关部门监督下级有关部门执法。同级关系不足，直接查处分工不决定此项。 | `oversight_routes` |
| 61(1)前段 | 任何单位和个人均可就违反矿产资源法律、法规的行为向列明部门举报。违法性待核只表示举报对象尚未核实，不禁止举报。 | `report_routes` |
| 61(1)后段 | 接到本条举报即须及时依法处理。分工未明不豁免接报处理。迟延或不依法有一项已证即可判未满足，接报未明时保留待核。 | `failure_status`、`pending_breach` |

`countyComparison` 以部门所在政府层级与县级比较，未知用 none。接报输入限于本条举报，错投无关机构如何处理另核。及时性与合法性独立取证，不设天数，不推导立案、处罚、移送或救济结果。[实施条例](https://www.mee.gov.cn/zcwj/gwywj/202605/t20260521_1154890.shtml)自2026-06-15施行，第60条另涉联合检查，本模型不判断检查方式。

在已构建仓库运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_005 --articles 56 61` 查看四条记录，再运行 `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Ecology.MineralResources.Reports` 核对投影。
