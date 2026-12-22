## 公路建设和养护中的通行安全与用地责任

模块 `CnLaw.Semantics.Economic.HighwayMaintenance.WorkZoneSafety`，命名空间 `CnLaw.Semantics.HighwayMaintenance`。

[《中华人民共和国公路法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230721_3204633.html)（`cn_05_026`）第五次修正于 2017-11-04 公布，[修改决定](https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm)自 2017-11-05 施行。所引各段与固定镜像 `lexifina/china-law@8cfb75cf/法律/公路法` 一致。2026-12-19 检索时查到[修正草案征求意见的报道](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202609/t20260908_539404.html)，未查到 2026-08-28 后通过的新版本。

| 条款 | 适用条件和可以核验的结论 | 定理 |
| --- | --- | --- |
| 31 | 逐处检查公路建设单位对铁路、水利、电力、邮电和其他设施的两项义务。影响正常使用但未事先取得有关部门同意，即使损坏后已作相应经济补偿，仍欠事先同意。修复达到原技术标准或给予相应经济补偿，任一路径足以满足损坏补救要求。 | `highway_prior_gap`、`highway_damage_gap` |
| 32 第一句 | 改建时，施工单位须在路段两端各设明显的施工标志和安全标志。四处检查中任一明确缺失即不齐备。 | `highway_both_ends` |
| 34 | 县级以上地方人民政府确定公路用地时，从两侧边沟（含截水沟、坡脚护坡道）外缘分别量取。另一侧合限时，999 毫米不足，1000、1001 毫米合限。一侧未知、另一侧不足仍能判不合限，否则待核。 | `highway_strip_threshold`、`highway_width_pair`、`highway_width_missing`、`highway_width_edge` |
| 35 | 公路管理机构须遵守国务院交通主管部门规定的技术规范和操作规程。过程两项均符合，仍须核实公路是否经常处于良好技术状态，才能确认三项均符合。 | `highway_upkeep_checks` |
| 39 第2款前段 | 公路养护车辆须正在作业且不影响过往车辆通行，行驶路线和方向才可不受公路标志、标线限制。 | `highway_route_limits` |
| 39 第3款转引 32 | 养护施工影响车辆或行人任一方通行即适用两端设标要求。只影响行人时，作业车可满足路线例外，施工单位仍可能因末端缺安全标志而未履行设标义务。 | `highway_sign_trigger`、`highway_missing_signs`、`highway_pedestrian_only` |
| 41 | 公路用地内的山坡或荒地由公路管理机构负责水土保持。即使两侧宽度合限，某处山坡是否位于用地范围内仍须另核。 | `highway_terrain_scope`、`highway_width_not_boundary` |

每次核对同一设施、路段或地块。按条文指定的主体判断客观条件，主体身份不符或未核时不据此判断个人或单位责任。事实缺证或证据冲突记作未定。宽度只取精确毫米值，起算点或数值未明时不取整。未触发某项义务和已经履行都可能使“欠缺”不成立。

第32条的绕行、临时道路及第39条的标志服、作业车辆标志和过往车辆避让另查。本文不推断通行许可、处罚或立法缺陷。逐条原文与规则的独立对照和法学复核尚待开展。
