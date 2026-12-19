## 边境区域审批、口岸与紧急措施

模块 `CnLaw.Semantics.Constitutional.LandBorders.BorderManagement`，命名空间 `CnLaw.Semantics.LandBorders.BorderManagement`。

[《中华人民共和国陆地国界法》](https://gat.ln.gov.cn/gat/jffw_141458/gatjzfz/lngacrjzww/flfg/2025031408470084635/index.shtml)（`cn_02_050`）于 2021-10-23 通过，依第62条自 2022-01-01 施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/陆地国界法` 一致。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=7)列为 2021 年通过。检索 2026-08-28 后至 2026-12-18 的修改、废止决定，未见涉及本法的变动。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 24(2–3) | 禁区划定、变更和撤销均查有关军事机关会同边境省或自治区政府提案、报批前征求国务院有关部门意见、国务院与中央军委批准。事后补征不能证明报批前已征求。 | `exclusion_iff`, `late_consultation` |
| 42(2) | 管理区三类事项由边境省或自治区政府提案，报批前须征求国务院有关部门和有关军事机关意见。国务院批准后仍要核对公告。禁区方案则须另查军委批准。 | `management_iff`, `approval_and_notice` |
| 24(1), 42(1) | 管理区通行或居住适用专门管理。禁入只看地点是否属禁区和人员是否无关。在禁区内，对有关人员本项禁令不适用，人员是否无关尚未查明时结论待核。 | `controls_iff`, `distinct_zones`, `barred_zone_and_person` |
| 25(1,3) | 国家在国界线上建设拦阻设施查防卫需要和事先与陆地邻国协商。规划另查国务院和中央军委是否均已批准。两项独立，缺少一方批准不改变前项，未协商也不改变规划审批结果。 | `barrier_line_conditions`, `barrier_plan_approvals`, `barrier_checks`, `plan_without_consultation` |
| 35(1–2) | 国家设立口岸须先与陆地邻国协商，地点须靠近国界且适当。设立、关闭等还须依法律法规和有关条约确定，经外交途径通知邻国。 | `establishment_iff` |
| 36 | 国务院有关部门设立边民通道，部门间协商或法定需要可择一。主体不符或未核时仍查事由，权限未定。需要路径不能移用于口岸。 | `passage_iff`, `unresolved_actor`, `different_routes` |
| 47(1) | 周边战争或武装冲突还须可能影响国家边防安全稳定。重大事件须严重威胁国家安全或边境居民人身财产安全。另查四类危险对边境的严重威胁及其他严重影响。任一项成立即有裁量依据，不能推定已履行关闭口岸的通知义务。 | `emergency_iff`, `war_requires_impact`, `closure_without_notice` |
| 47(2) | 参与实施的国务院有关部门、有关军事机关或地方政府还须有具体职责依据。单次只核一个机关的一种身份，未确认任何类别或同时确认多类时未定。 | `participation_iff`, `conflicting_roles` |

每次核对同一事项。单项事实缺证或证据矛盾时填未定，否定只针对所问要件。照顾边民往来、维护边境安全稳定的需要由外部整体核定。条约适用、地点、威胁程度和具体职责依据也须另核。

本专题只核表中条件，未判断第24、25条要求兼顾的利益、通行证件、口岸临时开放或哪个机关可独立决定关闭。第47条区分国家裁量与机关组织实施。逐条原文与规则的独立机器对照及法学复核尚待完成，未主张立法缺陷。

---
