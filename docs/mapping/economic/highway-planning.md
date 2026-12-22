## 公路规划由谁编制、向谁报批，何时备案？

模块 `CnLaw.Semantics.Economic.HighwayPlanning.PlanReview`，命名空间 `CnLaw.Semantics.HighwayPlanning`。

[《中华人民共和国公路法》][law]（`cn_05_026`），2017-11-04 公布修正，2017-11-05 施行。第11至16条引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/公路法` 一致。核至 2026-12-19，未检出后续修正通过或废止。[2026-09-07 征求意见稿][draft]未作为法源，[2026-11-06 修改十五部法律的决定][decision]未涉及本法。

| 条款 | 核验条件与边界 | 定理 |
| --- | --- | --- |
| 11(2) | 同一企业或其他单位须建设、养护并管理道路。即使不专供本单位运输，主要为其服务也足够。 | `highway_dedicated_criteria` |
| 12 | 分别核编制是否依据经济社会发展和国防建设需要，以及是否与城市建设发展规划和其他运输方式发展规划协调。前者齐备不能补足后者。 | `highway_plan_basis` |
| 13 | 用地规划符合土地利用总体规划，当年建设用地仍可能漏列年度计划。未查明是否属当年用地且未列入时，漏列待核。 | `highway_land_checks` |
| 14(3)–(5) | 县道由县级交通主管部门会同同级有关部门编制，本级政府审定后报上一级政府批准。乡道由乡、民族乡或镇政府编制，县级交通主管部门协助，报县级政府批准。依相应程序获批才触发向批准机关的上一级政府交通主管部门备案的义务。已备案仍可确认义务曾触发。 | `highway_county_filing`, `highway_township_filing`, `highway_filing_outstanding` |
| 15(1) | 依第11条第1款衔接。专用性质未确认时不评价。主管单位编制，先经上级主管部门审定，再报县级以上政府交通主管部门审核。只核报审手续。 | `highway_dedicated_submission`, `highway_dedicated_scope` |
| 15(2) | 对专用公路规划，县级以上政府交通主管部门发现与国道、省道、县道或乡道任一规划不协调，即应提出修改意见。部门资格未确认时待核。未判一般协调义务的履行或后续修改。 | `highway_opinion_trigger`, `highway_opinion_authority` |
| 16(1) | 国道局部调整查原编制机关决定，重大修改查原编制机关提出方案并报国务院批准。两项分别输出。两类同时成立、均否或任一未知时，综合评价未定。 | `highway_national_requirements`, `highway_national_routes`, `highway_national_unclassified` |
| 16(2) | 省道、县道、乡道规划已获批且需要修改时，查原编制机关提案并报原批准机关批准。触发条件未确认时不评价履行。 | `highway_local_revision_trigger`, `highway_local_revision_steps` |

每次核同一道路、同一规划和同一次程序。路类、机构身份、先后次序及“主要”“重大”等事实由外部核定。单项证据矛盾或缺失记未定。合取中一项明确不成立即可否定，析取中一项成立即可肯定。第14条按已知路类选用相应程序，未判其他款。第16条的分类处理是证据约定，未认定法定分类穷尽或互斥。报批不代表已经取得批准，不评价规划效力。未主张法律缺陷，独立原文与规则对照及法学复核待开展。

[law]: https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml
[draft]: https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202609/t20260908_539404.html
[decision]: https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html
