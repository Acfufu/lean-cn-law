## 锅炉检验、检验检测准入与严重事故隐患通报

模块 `CnLaw.Semantics.Social.SpecialEquipment.InspectionDuties`，命名空间 `CnLaw.Semantics.Social.SpecialEquipment.InspectionDuties`。

[《中华人民共和国特种设备安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_ad5e293574484b48b45047ee0ede6099.html)（cn_06_022）于 2013-06-29 通过并公布，2014-01-01 施行。2026-12-19 核对市场监管总局全文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/特种设备安全法` 一致。第 50 条引导句末官网用半角冒号，镜像用全角冒号，引文止于冒号前。检索全国人大网等官方来源，未检出 2026-08-28 后通过的修订或废止决定。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

每次核查同一业务和时点。主体或业务不属所查范围、适用性未明时，模型不作判断。矛盾证据在输入前归为未定。并列必要条件有一项明确不符即可判不满足，其余情形有待核项则未定。技术规范内容、核准范围、“及时”和“立即”是否满足均由外部核定，不设统一时长。

| 条款 | 判断与边界 | 证明 |
| --- | --- | --- |
| 44.1–2 | 锅炉使用单位须按安全技术规范处理水（介）质并接受定期检验。清洗者须按规范清洗并接受监督检验。使用单位自行清洗时，即使两项作业都合规，接受定期检验也不能补足缺少的监督检验。 | `boiler_use_evidence`、`boiler_cleaning_evidence`、`boiler_inspections_independent` |
| 50.1 | 从事法定监督或定期检验的机构，以及为生产、经营、使用提供检测服务的机构，须在工作前取得主管部门核准。第（一）至（三）项还要求人员适配、仪器和设备均适配、管理和责任制度均健全。已有核准但缺责任制度，仍未满足全部条件。 | `inspection_agency_entry` |
| 51.1 | 拟从业人员须在工作前经考核并取得相应资格。即使机构具备全部条件，另一个拟上岗者经考核但取证未明，个人准入仍待核。 | `inspection_practitioner_entry`、`inspection_entry_separation` |
| 51.2 | “以上”含本数。按同一时点实际执业的不同机构计数，0、1 家未命中同时执业禁令，2、3 家及更多命中。人数或历次任职数不能替代机构数。机构数未知则未定。未核变更手续及处罚。 | `inspection_concurrency_count`、`inspection_concurrency_unknown`、`inspection_concurrency_edges` |
| 52.1 | 检验、检测工作须同时遵守法律、行政法规和安全技术规范。即使满足前两项，违反技术规范仍不合规。未核第 2 款服务质量。 | `inspection_work_standards` |
| 53.2 | 逐一核查机构或人员。在检验、检测中发现严重事故隐患，同时触发及时告知相关单位和立即向主管部门报告两项义务。已告知但未立即报告，只命中报告缺项。未发现则两项均不触发。发现事实未明时，已履行的一项可排除缺项，履行未明或未履行的一项仍待核。 | `inspection_hazard_outcomes`、`inspection_hazard_channels` |
| 54.1 | 生产、经营、使用单位须按规范向检验、检测机构及其人员提供相关资料和必要条件。只交资料不足，两项齐备也不能证明检验方遵守技术规范。资料真实性责任另核。 | `inspection_unit_cooperation`、`inspection_cooperation_limits` |

以上只核所列要件，不据此授予从业许可或认定立法缺陷。抽取规则与模型的独立对照及法学复核待完成。
