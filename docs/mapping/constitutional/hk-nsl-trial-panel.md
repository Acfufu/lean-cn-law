## 香港国安法规定的三人审判庭能否由其他法院的指定法官凑足人数？

[《中华人民共和国香港特别行政区维护国家安全法》第44至46条](https://wb.beijing.gov.cn/home/zwxx/zcfg/flfg/202407/t20240704_3738222.html)于[2020年6月30日在香港刊宪生效](https://www.info.gov.hk/gia/general/202006/30/P2020063000961.htm)。采用 `cn_02_047` 的 2020-06-30 版。

高等法院原讼法庭处理本法所指的刑事检控，律政司长已就本案发出第46条证书。即使没有陪审团、在席三人，若行政长官仅指定第三人处理区域法院的案件，仍不满足本院指定要求。若第三人是否也获指定处理高等法院的案件尚待核实，其他条件都满足时，结论保留待定。

模块 [TrialPanel.lean](../../../CnLaw/Semantics/Constitutional/HongKongNationalSecurity/TrialPanel.lean) 与命名空间均为 `CnLaw.Semantics.Constitutional.HongKongNationalSecurity.TrialPanel`。见[条文登记](../../../data/semantic_coverage/hk-nsl-trial-panel.json)。

| 条款 | 判定边界 | 定理 |
|---|---|---|
| 第44条第1至3款 | 行政长官从所列五类法官中指定若干人，亦可指定暂委或特委法官。事前征询可选。指定前有法定言行者不得指定，任内有该言行则终止资格。核查本院有效指定记录，本次任期满一年即不再计入。 | `termBoundary`、`serving_iff`、`serving_rejected_iff` |
| 第45条 | 对审判庭组成及陪审团事项，第46条与其他特别规定都不适用才回到其他香港法律。证书待核时，另一特别规定已适用仍排除回落。 | `residual_status` |
| 第46条第1款 | 保护国家秘密、涉外因素、陪审员及家人人身安全或其他获认可理由支持发证裁量。另查原讼法庭与实际发证。 | `discretion_iff`、`discretion_excluded_iff`、`special_status` |
| 第46条第1款结合第44条第3款 | 触发后须无陪审团且恰有三名不同的本院指定法官。分别返回不适用、满足、不满足或待核。 | `panel_outside_iff`、`panel_pass_iff`、`panel_fail_iff`、`panel_unresolved_iff` |
| 第46条第2款 | 本案适用法律中的陪审团、陪审团的裁决分别转指法官及其事实裁断职能。已知是其他用语时不转换。证书已触发该款但用语尚未查明时保留待核。 | `reading_status` |

同一人以稳定编号去重。名册不全时人数待核。已知有陪审团且证书要求适用时，即使人数待核也不满足要求。每席的任期和任内言行须对应本次核查的指定。

复用 JurisdictionAndProcedure 的任期、终止及证书门槛和 MeasuresOfficeAndSupplementary 的法院与剩余法规则。个案资格、任期起算、言行、理由、证书效力和名册由外部核实。无证不推定必须有陪审团。不判断裁判效力或救济。复现可在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_047 --articles 44,45,46 --file CnLaw/Semantics/Constitutional/HongKongNationalSecurity/TrialPanel.lean`，再用 `lake env lean CnLaw/Semantics/Constitutional/HongKongNationalSecurity/TrialPanel.lean` 检查定理和合成例。静态诊断不替代正式整条核验。
