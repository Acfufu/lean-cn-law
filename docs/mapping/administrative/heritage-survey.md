## 非物质文化遗产调查、地方名录与区域性整体保护

模块 `CnLaw.Semantics.Administrative.IntangibleHeritage.Survey`，命名空间 `CnLaw.Semantics.IntangibleHeritage.Survey`。

[《中华人民共和国非物质文化遗产法》](https://whly.hebei.gov.cn/c/2024-04-08/576803.html)（`cn_04_056`）于 2011-02-25 通过，自 2011-06-01 施行。所引文字经河北省文化和旅游厅全文核对，与固定镜像 `lexifina/china-law@8cfb75cf/法律/非物质文化遗产法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为 2011 年通过。检索 2026-08-28 以后公布的修改决定，未查到本法修正或废止，[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

| 条款 | 适用前提与判断边界 | 定理 |
| --- | --- | --- |
| 11(1) | 县级包括在内。分开核保护、保存工作需要和已组织调查是否由文化主管部门负责。低于县级、层级未明或人民政府身份未获确认时均待核。 | `heritage_county_endpoint`, `heritage_wrong_organizer` |
| 11(2) | 县级以上人民政府其他有关部门可在工作领域内调查。超出领域不能据本款确认许可。 | `heritage_department_field` |
| 12(1) | 文化主管部门和其他有关部门调查时，认定、记录、建档和建立健全信息共享机制缺一不可。 | `heritage_record_requirements` |
| 12(2) | 逐份核其他有关部门取得的实物图片、资料复制件。交给不同级的文化主管部门仍不满足汇交要求。 | `heritage_transfer_recipient` |
| 13(1) | 依法应当保密时免于本句公开义务，保密性未明时待核。非保密档案或相关数据即使已共享并公开，仍须方便公众查阅。 | `heritage_secrecy_boundary`, `heritage_sharing_without_access` |
| 18(2) | 省、自治区、直辖市人民政府建立地方名录。项目须属本行政区域、体现中华民族优秀传统文化并符合本款价值要求。机关类别或省级身份未确认时待核。 | `heritage_local_criteria`, `heritage_list_authority_unknown`, `heritage_list_other_body` |
| 26(1) | 代表性项目集中、特色鲜明、形式与内涵均完整时，当地文化主管部门可制定专项规划。实行保护还须事先报经本级人民政府批准。 | `heritage_regional_route_status`, `heritage_region_approval`, `heritage_plan_before_approval` |
| 26(1) | 确定实行保护时，尊重居民意愿、保护相关实物和场所以免受破坏须同时满足。 | `heritage_regional_safeguards` |
| 26(2) | 涉及集中地村镇或街区空间规划，任一即触发当地城乡规划主管部门依据相关法规制定专项保护规划的职责。 | `heritage_spatial_duty`, `heritage_spatial_performance`, `heritage_spatial_trigger` |
| 39(1) | 先核调查时侵犯调查对象风俗习惯及由此造成的严重后果，再核两类部门工作人员身份。否认侵俗却肯定该行为造成严重后果时，两项判断均未决。 | `heritage_discipline_grounds`, `heritage_discipline_confirmed_staff`, `heritage_discipline_conditions`, `heritage_discipline_outside`, `heritage_discipline_conflict` |

同一事项的事实由外部核实，证据不足或冲突记为未定。第18条的历史、文学、艺术、科学价值由外部整体评价，不设评分或逐项门槛。本款未规定向国务院文化主管部门备案，模型也不从符合条件推定已经列入。第12条第2款仅核末句汇交，第13条仅核公开与查阅。第39条只判断本条处分条件，不决定处分种类。

第15条境外调查审批、合作及报告见 `PublicServices.Culture`，第16、17条同意、风俗习惯与抢救性保存见 `IntangibleHeritage.Transmission`，第19至24条国家级名录程序见 `IntangibleHeritage.NationalList`。本专题不重复登记。
