## 城市防护规划与人民防空疏散由谁组织

模块 `CnLaw.Semantics.Administrative.AirDefensePlanning.Evacuation`，命名空间 `CnLaw.Semantics.AirDefensePlanning.Evacuation`。

[《中华人民共和国人民防空法》](https://gdb.fujian.gov.cn/xxgk/zfxxgk/zc/flfg/202301/t20230106_6087841.htm)（`cn_04_031`）自 1997-01-01 施行，[修正决定](https://www.caac.gov.cn/XXGK/XXGK/FLFG/201601/t20160112_26500.html)自公布日 2009-08-27 施行。所引文字逐款核对了福建省国防动员办公室转载的中国人大网正文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/人民防空法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至 2026-08-28 列明该次修正。其后检索未见本法修废，[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 11(2) | 两机关对两事项的规定依据须逐一核对。国务院和中央军事委员会都参与规定防护类别，仍不能代替防护标准的依据。 | `city_defense_basis_iff` |
| 12 | 城市人民政府应制定防空袭方案及实施计划。必要性只影响能否依本条组织演习。 | `city_drill_independence` |
| 13 | 城市人民政府制定工程建设规划后还须将其纳入城市总体规划。若确认未制定却又确认已纳入同一规划，结果未定。 | `defense_works_plan_iff`, `defense_plans_unresolved` |
| 37(1–2) | 合查县级以上人民政府统一组织和依据国家发布的命令实施。另列命令依据与所查组织擅动情况，统一组织不能排除个别组织擅动。 | `evacuation_command_iff`, `evacuation_execution_facts`, `evacuation_coordination_values`, `evacuation_actor_unresolved` |
| 38(1) | 县级以上人民政府按需组织有关部门制定城市疏散计划。即使县级政府已履行且统一组织，命令依据未核实时，实施要件仍未定。 | `evacuation_plan_trigger`, `evacuation_plan_values`, `evacuation_plan_not_order` |
| 38(2) | 区内由本级人民政府确定，跨区由上一级人民政府确定。仅一项位置获肯定时选对应层级。两项均肯定或均无肯定证据时，两项权限均未定。 | `evacuation_district_split`, `evacuation_district_unresolved` |
| 39 | 县级以上人民政府须组织有关部门和单位，备妥人口安置、物资储运和供应。其余均已确认而供应待核时，准备情况未定。 | `evacuation_readiness_iff` |
| 40 | 农村人口确需疏散时，核当地人民政府是否按就近原则组织实施。即使当地已就近实施，县级以下机关的行为也不能证明第37条的统一组织。 | `rural_evacuation_iff`, `rural_evacuation_values`, `rural_coordination_distinct` |

机关身份、层级、实际履行、必要性和地域关系均由外部核实。县级以上含县级。所查主体不符或层级缺证时，对其履行情况留待核实。第38条第1款和第40条分别输出启动条件和履行情况，条件未确认时不评价履行。第38条第2款以同一行政区域为基准，仅否定一个位置不足以认定另一个位置。以上证据处理不增加法定程序，不判断文书效力或处罚。

第11条第1款的分类防护是背景。第33条规定战时优先传递、发放，不能据此推定谁决定警报种类。结建与责任见[第22、48、49条专题](civil-air-defense.md)，维护、利用、拆除及试鸣见[第4、5、25至28、35条专题](civil-air-defense-peacetime.md)。
