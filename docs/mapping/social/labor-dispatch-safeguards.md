## 劳务派遣中，谁负责合同记载、连续用工和报酬保障？

模块 `CnLaw.Semantics.Social.LaborDispatch.WorkerSafeguards`，命名空间 `CnLaw.Semantics.Social.LaborDispatch.WorkerSafeguards`。

[《中华人民共和国劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（`cn_06_018`），[2012-12-28 修正公布，2013-07-01 施行](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html)。2026-12-19 检索未见 2026-08-28 后通过修改本法的决定。市场监管总局全文中所引的 11 处文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/劳动合同法` 一致。第 62 条第 1 款统领句末官网用半角冒号，镜像用全角冒号，引文止于该标点之前。

派遣单位与劳动者签劳动合同，与接受派遣的用工单位签派遣协议。每次只核同一派遣关系。主体不符、关系待核或证据矛盾无法确认适用时，范围输入须标为否或待核，各输出均待核。单项事实未知保留待核，其他已知事实足以决定结果时仍可判定。

| 条款项 | 对照场景与判断 | 定理 |
| --- | --- | --- |
| 58(1) | 劳动合同须另载用工单位、派遣期限和工作岗位。缺一项即不齐，只有岗位待查则待核。仅查明列事项，“等”字所涉其他事项及第 17 条一般事项另查。 | `dispatch_details_exact` |
| 59(2) | 分别核对用工单位是否依岗位实际需要与派遣单位确定期限、是否将连续用工期限分割订立数个短期派遣协议。短期及连续性由外部核实。 | `dispatch_split_exact` |
| 60(3) | 两单位都不得向劳动者收费。已知一方收费，另一方待查，足以确认命中禁令，另一方归责仍待核。 | `dispatch_fee_attribution` |
| 61 | 跨地区派遣时，报酬和劳动条件都按用工单位所在地标准执行。任一明确不符即可识别。未跨地区只排除本条触发。 | `dispatch_local_exact` |
| 62(1)(5) 与 59(2) | 连续用工即触发用工单位实行正常工资调整机制的义务。未拆分也须实行，已实行也不能抵消拆分。机制是否正常另核，不能只看某次涨薪。 | `dispatch_adjustment_exact`、`dispatch_continuity_independent` |
| 63(1) | 用工单位有同类岗位劳动者时查分配办法是否相同，无时查是否参照当地相同或相近岗位劳动者的报酬。只参照当地相近岗位且分配办法不同，前者不符合，后者符合。 | `dispatch_internal_method`、`dispatch_local_reference`、`dispatch_comparator_switch` |
| 63(2) | 对已经订立的两份文书逐份适用前款，再核是否均符合。一份符合不能补正另一份。内部有无同类岗位劳动者待查时，两份都暂不选取比较基准。 | `dispatch_documents_exact`、`dispatch_documents_pending` |

第 61 条地域标准和第 63 条比较方法分别核查。模型不计算应发数额，不由相同分配办法推出实发金额相等，也不从文书推断实际履行。结论限于表列条件，不判断整份合同效力或处罚。
