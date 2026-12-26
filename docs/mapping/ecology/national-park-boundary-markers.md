---

## 国家公园法 · 移动界线标志何时可以罚款，何时还须赔偿？

模块 `CnLaw.Semantics.Ecology.NationalPark.BoundaryMarkers`，命名空间 `CnLaw.Semantics.NationalPark.BoundaryMarkers`。

[国家林草局公布的《中华人民共和国国家公园法》全文](https://www.forestry.gov.cn/search/642163)（`cn_07_026`，2025-09-12 通过，依第63条自 2026-01-01 施行）。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 第17条第1款 | 设立后，所在地省级政府应及时组织完成勘界。管理机构按保护和管理需要及时设标，界碑界桩、电子标识、电子围栏等为开放列举。具体设标需求待核不影响勘界职责。 | `duties_spec` |
| 第17条第2款 | 对已识别的一类行为，另核是否为国家公园界线标志。按“擅自”同时限定拆除、移动的读法，移动授权不排除另行遮挡、损毁或涂改的禁止。 | `breach_spec` |
| 第54条 | 管理机构责令行为人停止违法行为、采取补救措施，并可处二万元以下罚款。行为人造成损失才触发本条赔偿，因果待核不影响已成立的命令。 | `response_spec`、`loss_contrast` |
| 第54条 | 以分输入，零代表选择不罚，正数至 2,000,000 分含本数，超过一分即越界。违法待核时暂不评额，明确不适用另列。 | `proposal_spec`、`authorization_contrast`、`relocation_limits` |

以确认属于国家公园界线标志、且已查明擅自移动为例，固定 `response.expected .relocation .established .negated` 的前三个参数。依 `response_spec`，最后一个参数表示该行为是否造成损失。已证实、已排除、待核时，本条赔偿分别为成立、排除、待核。三种情形下停止和补救命令均成立，罚款均可选择。选择不罚也不免除已触发的赔偿。

`relocation_limits` 检查不罚、二万元及超一分的边界。`authorization_contrast` 对照移动获授权与授权待核，前者单就移动排除本条，后者暂不评额。模型逐行为检查，不推算竞合、具体赔偿额、及时的天数或其他法律下的责任。
