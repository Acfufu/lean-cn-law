## 药品经营中，来源例外能否免除验收和禁售要求？

模块 `CnLaw.Semantics.Administrative.DrugAdministration.DistributionChecks`，命名空间 `CnLaw.Semantics.DrugAdministration.DistributionChecks`。

[《中华人民共和国药品管理法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html)（`cn_04_007`）于 [2019-08-26 修订公布](https://wb.flk.npc.gov.cn/flfg/PDF/fbb725e9ab904c55b3d46cb9085bf8ed.pdf)，2019-12-01 施行。2026-12-19 核对，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/药品管理法` 一致。检索全国人大网及政府网站，未发现 2026-08-28 后通过的本法修订或修改决定。

第55条的例外只涉及购进来源。企业对同一批药品仍须独立核查第56条。以下只评价所列义务和条件。单项事实缺证或证据冲突记为待核，必要条件已明确不成立时可以否定合取结果。

| 条款 | 情形与结论 | 证明 |
| --- | --- | --- |
| 53(2) | 连锁总部既须建立统一质量管理制度，又须管理所属零售企业。已建制而监管履行待查，第二项仍待核。 | `drug_chain_both_duties`、`drug_chain_oversight_independent` |
| 55(1) | 持有人、生产企业、经营企业、医疗机构购进药品时，供货方可为持有人或具相应生产或经营资格的企业。仅未实施审批管理的中药材例外。审批管理情况待查时，合格来源仍可排除本条违反，来源要求是否适用另判。 | `drug_source_breach`、`drug_source_limits`、`drug_source_unknown_approval` |
| 56(1) | 经营企业须建立并执行进货检查验收制度，验明合格证明及其他标识。否认建制却肯定执行同一制度，履行待核。药品不符合规定要求时，即使查验齐全或符合第55条例外，仍禁止购进和销售。 | `drug_receipt_performance`、`drug_receipt_prohibition`、`drug_herb_exception_still_barred` |
| 57(1) | 经营企业须有真实、完整的购销记录。已有真实记录但内容不全，仍不满足首句。否认记录存在却肯定真实或完整，结果待核。完整性须依后句及适用规定另核，不逐字段验证。 | `drug_record_standards`、`drug_record_conflict` |
| 58(1) | 经营企业遇原处方有配伍禁忌或超剂量，应拒配。另查例外条件，须确有必要，且处方医师在调配前更正或重新签字。仅有事后补签不能满足先后要求。必要性待核时，事先重签也不能确认例外成立。 | `drug_original_refusal`、`drug_prescriber_exception`、`drug_resigning_needs_necessity` |
| 59(2) | 经营企业入库、出库各查有无应查未查。入库已查而出库未查，仅出库漏查。尚未出库不能认定出库漏查。 | `drug_stock_omissions`、`drug_stock_exit_independent` |
| 53、56–59 | 相应主体或业务未确认，包括明确不属该范围，均不评价该主体。第55条在四类身份均未获肯定时也保留未决。 | `drug_distribution_outside` |

第58条的两个输出分别针对原处方与后续处理。风险、必要性、医师身份及先后均由外部核定。例外成立不等于必须调配，也不代替处方核对。各项结果均不裁断整体经营许可或处罚。
