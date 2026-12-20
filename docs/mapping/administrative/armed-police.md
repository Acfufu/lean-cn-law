## 《人民武装警察法》组织指挥、执法权限、监督范围与专用物品罚则核验（第 4、10、11、14、15、19、20、24、25、36、41、45、46、51 条）

`CnLaw/Semantics/Administrative/ArmedPolice/ArmedPolice.lean` 基于全国人大官方公布文本[《中华人民共和国人民武装警察法》（2020 年 6 月 20 日第十三届全国人大常委会第十九次会议修订，自 2020 年 6 月 21 日起施行）](http://www.npc.gov.cn/npc/c2/c30834/202006/t20200620_306630.html)（全国目录 `cn_04_053`，经核对与仓库固定镜像 `lexifina/china-law@8cfb75cf` 逐字一致，26 条公开定理，零 `sorry`、零自定义公理），对该法施行边界、三轨组织指挥权、需求与业务指导层级门控、现场执法与紧急征用程序梯度、内外监督任务范围差异以及涉专用物品罚则的算术与客体边界进行纯 Lean 4 形式化核验。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 51 条自 2020 年 6 月 21 日起施行。`Ymd.ofDay?` 校验公历日期，非法日期返回 `false`。两条定理均不计入深度语义覆盖。 | `effectiveDate`, `inForceOn` | `art51_in_force_iff`, `art51_effective_cliff_concrete` |
| 第 10 条（参照第 2 条）：平时单独任务（军委或其授权武警部队）、平时与解放军联合非战争军事行动（军委授权战区）、战时任务（军委或其授权战区）三轨组织指挥权分流，地方人民政府在任何场景下均无组织指挥权，缺证授权保持 `.undetermined` | `CommandScenario`, `CommandAuthority`, `commandAuthorityRefs`, `art10CommandAuthorized` | `art10_peacetime_armed_police_iff`, `art10_joint_and_wartime_split`, `art10_local_government_always_negated` |
| 第 11、14 条允许中央国家机关和县级以上地方人民政府提出需求及进行业务指导。县级以下地方人民政府两项资格均否定。 | `CoordinationActor`, `CoordinationTaskKind`, `art11DemandEligible`, `art14GuidanceEligible` | `art11_art14_below_county_negated` |
| 第 11 条第 3 款、第 15 条第 1 款第（二）项将重大活动安全保卫按执勤任务处理。对执勤目标单位，两种标签下的需求资格均保留本单位任务归属的三值结果。 | `isDutyTask`, `art11DemandEligible` | `art11_duty_target_unit_iff`, `art15_major_event_demand` |
| 第 14 条第 2 款要求另核具体工作是否属于武装警卫、押解、押运等任务。仅凭执勤或重大活动安全保卫标签不能确定。对执勤目标单位，已知否定优先，否则缺证待定。 | `art14GuidanceEligible`, `withinArt14p2` | `art14_duty_target_unit_iff`, `art14_duty_target_unit_undetermined_iff` |
| 第 19 条第 1 款第（二）项、第 20 条：武装巡逻当场盘问检查四重前提（武装巡逻中 + 现场指挥员同意 + 出示证件 + 嫌疑对象）；执行任务发现五类法定情形经现场指挥员同意应当控制并移交有管辖权机关 | `art19p1i2PatrolCheckAuthorized`, `Art20ControlTrigger`, `art20ControlAndTransferDuty` | `art19p1i2_patrol_check_iff`, `art20_control_and_transfer_iff` |
| 第 24 条、第 25 条：优先乘坐公共交通工具（普通武警出示证件即可）vs 紧急优先使用/依法征用（严格升级为现场指挥员出示证件）。任务完成后须及时归还或恢复原状并支付费用。只要造成损失，即使任务未完成也应补偿。任务完成情况或损失待核时，仅相应义务待定。 | `CredentialPresenter`, `art24PriorityTransitAuthorized`, `art25EmergencyRequisitionAuthorized`, `RequisitionPostDuty`, `art25PostRequisitionDuty` | `art24_vs_art25_credential_presenter_split`, `art25_post_duty_return_and_fee_independent_of_loss`, `art25_loss_requires_compensation`, `art25_loss_undetermined` |
| 第 4 条、第 41 条：第 41 条第 1 款内部监察监督覆盖全部六大任务，而第 41 条第 2 款外部监督仅列明前五项，明确排除“防卫作战” | `StatutoryMission`, `art41p1InternalSupervisionApplies`, `art41p2ExternalSupervisionApplies` | `art41p2_excludes_defense_combat`, `art41_internal_strictly_broader_than_external` |
| 第 36 条、第 45 条、第 46 条：公安机关专属行政处罚权（武警部队自身不可自罚）；1–15 日拘留闭区间（0 日与 16 日无效）；任意违法所得 `g` 分对应的并处罚款区间恰为 `[g, 5g]` 分，区间良构且两端单调不减，但无违法所得（0 分）时坍缩为 `[0, 0]`（无定额兜底罚款）；第 36 条含“制式服装”而第 45 条未列明；构成犯罪依法追究刑事责任 | `ArmedPoliceItemKind`, `SanctionAuthority`, `sanctionAuthorityRefs`, `FineRangeFen`, `art36SupervisedItems`, `art45PenalizedItems`, `art45PenaltyAuthorized`, `art45DetentionDaysValid`, `art45FineRangeFen`, `art46CriminalLiabilityAttached` | `art36_vs_art45_uniform_item_split`, `art45_armed_police_cannot_self_sanction`, `art45_detention_days_valid_iff`, `art45_fine_endpoints_exact`, `art45_fine_range_well_formed`, `art45_fine_monotone`, `art45_zero_gain_fine_collapse`, `art45_positive_gain_strictly_positive_fine`, `art46_criminal_liability_iff` |

**建模边界、配套核查与待法学复核要点**：
- **法源一致性**：核对全国人大网公布文本与仓库固定镜像 `lexifina/china-law@8cfb75cf`（对应 `cn_04_053`），已建模条款逐字无异文。
- **第 45 条零违法所得并处罚款坍缩（待复核定性：`interpretiveGap` / `constructiveLeave`）**：第 45 条明列“非法制造、买卖、持有、使用”四类行为并规定“可以并处违法所得一倍以上五倍以下的罚款”，但未设“没有违法所得或者违法所得不足一定数额时的定额罚款兜底”（对比《反电信网络诈骗法》第 38、42、44 条）。当单纯非法持有或使用而违法所得为 0 分时，本条倍比罚款区间退化为 `[0, 0]`，仅余 15 日以下拘留或警告，是否需援引《治安管理处罚法》相关条款或属立法有意留白待法学复核。
- **第 36 条与第 45 条“制式服装”范围差异（配套核查）**：国务院、中央军事委员会《军服管理条例》第 19 条已明文规定“中国人民武装警察部队现行装备的制式服装及其标志服饰的管理，参照本条例执行”，故第 45 条未列明“制式服装”倾向属立法分工（`constructiveLeave`），由法学复核确认。
- **第 10 条第 2 款与第 41 条第 2 款结构边界**：第 10 条第 2 款原文未重复第 1、3 款的“由中央军事委员会或者”字样，本模型结合第 2 条保留中央军委集中统一领导下的直接指挥权；第 41 条第 2 款将“防卫作战”排除在外部监督之外，属军事作战领域制度分工（第 48 条依中央军委命令执行）。
- **其他跨法关联**：本仓库 `CnLaw/Semantics/Economic/Taxation/VehicleVesselTax.lean` 已就《车船税法》第 3 条第（二）项“军队、武装警察部队专用的车船”免税建模；本法第 49 条援引《中华人民共和国戒严法》经仓内 `reports/national_300_semantic_audit/all_screened.jsonl` 复核为现行有效引用，不构成失效引用。
