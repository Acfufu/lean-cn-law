## 妇女权益保障中的职责分工与意见参与

模块 `CnLaw.Semantics.Social.WomenParticipation.PlanningAndConsultation`，命名空间 `CnLaw.Semantics.WomenParticipation`。

[《中华人民共和国妇女权益保障法》](https://gzca.miit.gov.cn/zwgk/zcwj/zcfg/art/2022/art_47b4c78a8f52484587e1b198c52fa909.html)（`cn_06_007`）于 [2022-10-30 修订公布，2023-01-01 施行](https://wb.flk.npc.gov.cn/flfg/PDF/7beea84685184f02979044b09caf7844.pdf)。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明该版。2026-12-19 检索全国人大及政府网站，未见此后通过的新修订或修改决定。所引官方文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/妇女权益保障法` 一致。

以下仅核所列款中的具体问题。事实缺证或证据冲突记为未定。必要条件中有一项明确不成立即可否定该组合。对主体另设核验的，身份未确认时不判个案。某一缺项未成立不代表全面履职或免责。

| 条款 | 适用条件与边界 | 定理 |
| --- | --- | --- |
| 3(4) | 人民政府有关部门的任务取决于所属政府是否达到县级、事项是否在职责内。县级包括在内。部门身份不明或不符，两项均待核。层级不明或不足时，仍查层级与职责条件，但不判履行缺项。 | `department_remit_test`、`department_identity_pending` |
| 5(2–3) | 县级以上地方人民政府须根据中国妇女发展纲要制定并组织实施本地区规划，还须将其纳入国民经济和社会发展规划。三项齐备，仍可能漏列经费。预算另查县级以上人民政府是否将所需经费列入本级预算，主体和层级按各款分别核实。 | `district_plan_components`、`planning_scope_pending`、`planning_budget_independent` |
| 6(2) | 工会、共产主义青年团、残疾人联合会及另经核定的其他群团组织，只有在工作范围内且未做好维护工作才确认缺项。其他主体资格不符或未明时待核。 | `group_work_open_scope`、`group_work_uncertain` |
| 8(1) | 有关机关制定或修改法律、法规、规章或其他规范性文件，涉及妇女权益即须听取妇联意见、充分考虑妇女特殊权益。必要性只影响男女平等评估。机关或程序不符、程序或文件未分类时，两项触发判断均待核。 | `consultation_two_routes`、`consultation_unknown_route`、`consultation_outside` |
| 8(1) | 另在主体、程序、文件类别已核实的范围内查三项履行。涉及妇女权益，未听取意见、已充分考虑、未评估且评估必要性未明时，依次为有缺项、无该缺项、待核。 | `consultation_distinct_steps` |
| 9(1) | 国家定期调查和分析须覆盖妇女发展状况与权益保障。即便已发布有关信息，缺少任何一方面的分析仍不齐备。周期由外部核定，不推算发布期限，不评价制度和指标体系。 | `statistics_separate_publication` |
| 13(2) | 妇女和妇女组织均可向各级国家机关提出妇女权益保障方面的意见或建议。类别未核时待定。即使提议权成立，制定文件的机关仍可能漏听妇联意见。提议权本身不能推出采纳义务。 | `women_proposal_channels`、`women_proposal_unclassified`、`women_proposals_and_hearing` |
