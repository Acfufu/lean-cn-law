## 从人口发展规划到家庭照护，哪些工作须分别核实

模块 `CnLaw.Semantics.Administrative.PopulationDevelopment.PlanningAndCare`，命名空间 `CnLaw.Semantics.Administrative.PopulationDevelopment.PlanningAndCare`。

[《中华人民共和国人口与计划生育法》](https://www.fxxh.gov.cn/content/2026/1111374.html)（`cn_04_039`）于 [2021-08-20 第二次修正并施行](https://www.xinxing.gov.cn/yfxxwsj/gkmlpt/content/1/1937/post_1937759.html)。细河区政府公布的所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/人口与计划生育法` 一致。查阅[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)并检索 2026-08-28 后的修改、废止决定，未检出本法变更。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

[模型](../../../CnLaw/Semantics/Administrative/PopulationDevelopment/PlanningAndCare.lean)和[登记](../../../data/semantic_coverage/population-development-care.json)只覆盖下列问题。履行情况由外部逐项核实，同一事实缺证或证据冲突记为未决。主体和场景须先确认。适用范围明确后，任一必要条件确实欠缺即可否定该组合，其余条件全满足而有一项未知则未决。

| 条款 | 判断与边界 | 证明 |
| --- | --- | --- |
| 9(1) | 国务院编制全国规划后，还须将其纳入国民经济和社会发展计划。 | `national_plan_inclusion` |
| 9(2) | 县级以上地方政府须依据全国和上一级规划，结合当地实际编制本区域规划并纳入相应计划。两项依据可以同源。县级政府其余各项齐备时，上一级依据待核则结论待定。 | `local_plan_bases`, `county_plan_superior_basis` |
| 10(1) | 县级以上各级政府须依据规划制定方案并组织实施。未另加第 9 条全部合规的前提。主体须为未填地方层级的国务院，或县级及以上地方政府。其余主体即使三项事实齐备，履行仍待核。 | `scheme_organization_iff`, `planning_government_scope_iff`, `scheme_outside_government_scope` |
| 11 | 逐项检查人口数量、素质、生育水平、结构、母婴保健、婴幼儿照护和家庭发展。允许一项措施兼顾多个目标。即使已组织实施，缺少照护措施仍不满足内容要求。 | `scheme_all_focuses`, `scheme_infant_omission` |
| 29(1) | 限县级以上地方政府的城乡社区建设改造。活动场所、配套服务设施及与常住人口规模相适应均须核实，不设统一比例。 | `infant_facilities_iff` |
| 30(1) | 县级以上各级政府均须加强家庭照护支持和指导。国务院在内，不能据第 29 条第 1 款评价其设施建设。国务院附有地方层级或地方政府低于县级等主体条件不符时，即使支持和指导均已确认，履行仍待核。 | `infant_family_care_iff`, `planning_government_scope_iff`, `family_care_outside_government_scope`, `central_care_limits` |
| 9–10, 29–30 | 县级本级计入，低于县级不满足层级条件。地方层级未知或给国务院填入地方层级，相关履行判断未决。 | `planning_county_limits`, `planning_actor_conflict` |
| 37 | 限医疗卫生机构承担服务的分句。计划生育、优生优育、生殖保健三个领域分别检查咨询、指导和技术服务。缺少计划生育技术服务一项即不齐全。 | `institution_service_matrix` |
| 38(1) | 技术服务人员向实行计划生育的公民作选择指导，措施须安全、有效且适宜。机构服务齐全也不能推定个案适宜。人员或对象不符时不评价履行。 | `contraceptive_guidance_iff`, `care_provider_limits`, `service_and_suitability` |

第 10 条只核政府制定和组织实施，第 30 条不推断家庭能力变化，第 37 条不评价宣传、保健或诊疗。第 38 条不要求夫妻身份或实际采纳。第 21、28、31 条的免费范围、托育备案与奖励延续见[既有家庭扶助专题](population-planning-services.md)。本专题不推导生育登记程序、从业资格或处罚，未发现须并列裁断的竞争解释。
