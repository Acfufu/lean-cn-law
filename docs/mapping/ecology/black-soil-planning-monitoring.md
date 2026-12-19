## 黑土地调查监测如何支撑县级质量提升计划

模块 `CnLaw.Semantics.Ecology.BlackSoil.PlanningMonitoring`，命名空间 `CnLaw.Semantics.BlackSoil.PlanningMonitoring`。

[《中华人民共和国黑土地保护法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019525.shtml)（`cn_07_021`）于 2022-06-24 通过，自 2022-08-01 施行。所引条文经生态环境部网页逐段核对，与固定镜像 `lexifina/china-law@8cfb75cf/法律/黑土地保护法` 一致。[2026-11-06 修改决定第十二部分](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)自公布之日起施行，仅改本法第 10 条，与所引条文无关。该条的保护规划编制及衔接不在此处建模。[《中华人民共和国生态环境法典》](https://www.mee.gov.cn/ywgz/fgbz/fl/202603/t20260313_1146496.shtml)自 2026-08-15 施行，第 767 条援引本法，第 1242 条未将本法列入废止清单。截至 2026-12-18 未检出后续修改所引条文的决定。

第 9 条不设固定调查间隔。第 16 条单独核实数据是否用于计划，不以调查机关已全面履职为前提。主体、技术适宜性、适用区域和资金安排均须外部核实。主体不符或未明时不作履行评价。同一事实缺证或冲突记未定，其他独立必要条件已否定时仍可否定组合。只核表列环节，不据此判断全部义务或责任。

| 条款项 | 核验边界 | 证明 |
| --- | --- | --- |
| 9(2) | 县级以上政府自然资源主管部门会同有关部门开展土地调查时，明列内容须同步调查并建档。保护和利用状况合查。未确认会同调查时，履行评价未定。 | `blackSurveySync`、`blackSurveyNoTrigger` |
| 9(3) | 国务院农业农村、水行政等主管部门会同四省区政府，核网络、土壤性状、黑土层厚度、水蚀和风蚀的常态化监测、动态数据库及共享。单次调查不能证明常态化。 | `blackMonitoringChain` |
| 12(1.3、1.5) | 县级以上政府分别加强坡耕地、侵蚀沟水土保持工程建设并建设农田防护林网。核辖区措施，不要求同地施工。 | `blackWorksCoverage` |
| 13(1.2) | 县级以上政府推广科学耕作制度、适地保护性耕作技术和适宜农机。技术推广取免（少）耕、深松或其他经核实的适地技术，不要求全部示例同时推广。 | `blackCultivationPair` |
| 14(2) | 县级以上政府对沟头、沟坡、沟底均须加固防护。适地组织营造植物保护带与采取其他措施可择一，均不能弥补缺少沟底加固。 | `blackGullyAlternatives`、`blackGullyBedRequired` |
| 14(3) | 农田防护林采伐须属抚育或更新性质且功能不减退。符合这两项仍须另查采伐许可。 | `blackShelterCutLimit`、`blackShelterLoss` |
| 16 | 县级政府须使用调查和监测两类数据，兼顾土壤类型和质量等级、气候、环境，科学分区并制定和组织实施计划。若否认制定却确认实施同一计划，返回未定。 | `blackCountyPlan`、`blackPlanConflict`、`blackPlanMissingData` |
| 22(4) | 国家组织的高标准农田等六类建设或另经核实适用的项目，另查资金安排是否积极支持黑土地保护需要。项目归类不能证明已获款。 | `blackProjectScope`、`blackFarmlandFunding` |
| 22(1、4) | 县级以上政府负本级预算义务。县级政府可按国家规定统筹涉农资金用于黑土地保护。高于县级时，预算评价如实反映已纳入、未纳入或待核三种状态。无论预算及三项资金事实如何，本款统筹权限均待核。第 16 条计划履行也保留未定。主体层级未知时，相关评价保留未定。 | `blackBudgetAndPooling`、`blackAboveCountyFinance`、`blackAboveCountyBoundary`、`blackUnknownAuthority` |
