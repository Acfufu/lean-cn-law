## 公路建设项目的报批、承接单位与现场保障

模块 `CnLaw.Semantics.Economic.HighwayConstruction.ProjectSafeguards`，命名空间 `CnLaw.Semantics.HighwayConstruction`。

[《中华人民共和国公路法》](https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml)（`cn_05_026`）自 1998-01-01 施行。采用 2017-11-04 公布、2017-11-05 施行的[第五次修正文本所据决定](https://www.caac.gov.cn/XXGK/XXGK/FLFG/201712/t20171211_47957.html)。所引分句逐字核对武汉市交通运输局全文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/公路法` 一致。检索至 2026-12-19，[2026-09-07 公开征求意见的草案](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202609/t20260908_539404.html)未用作法源。[2026-11-06 修改十五部法律的决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html)未修改本法，未检出其后通过的新版本。

逐项核对同一项目。缺证或证据矛盾的事实记为未定。合取中一项明确不符合就足以否定，择一条件中一项成立就足以肯定。下表只回答各行问题，不判断项目整体合法性、处罚或免责。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 23 | 按国家有关规定分别核实法人负责、招标投标、工程监理三项制度。其余两项符合而监理待核，整体待核。具体招标方式另核。 | `highway_systems_test` |
| 24 第1、2款 | 对建设单位所选的勘查设计、施工、工程监理单位查相应资格，对实际承担工作的单位另查国家规定的资质证书。可行性研究单位也须持证，选任资格一项未决。选任和承接分别核实，各自未确认时仅该项未决。未审查合同内容。 | `highway_feasibility_certificate`, `highway_selected_roles`, `highway_unverified_contractor` |
| 25 | 查是否按国务院交通主管部门规定报请、受报者是否为地方人民政府交通主管部门、是否达到县级、是否获其批准。“以上”含县级。其余均符合而批准待核，仍未定。项目管辖及层级由外部核定。 | `highway_approval_test` |
| 26 第2款 | 分别对设计、施工和工程监理单位核实承担关系。已承担时，质量保证体系健全仍不能替代落实岗位责任制。不由第24条称谓推定设计身份，不推定工程质量。 | `highway_quality_controls`, `highway_quality_outside` |
| 28 | 在已辨明的四类地上，荒山、荒地可进使用或取料分支，河滩、滩涂只进取料分支。按原文另核权属、建设需要和是否为挖砂、采石或取土。针对同一事项，须在阻挠或收费前依法办理才触发对任何单位和个人禁止阻挠及非法收费的共同条件。未触发不等于允许收费。 | `highway_site_trigger`, `highway_extraction_timing` |
| 30 第1款 | 环境保护、文物古迹保护和防止水土流失须分别落实于设计和施工。设计全部符合而施工未满足文物保护要求，两项结果一肯定一否定。 | `highway_dual_protection` |
| 30 第2款 | 规划中贯彻国防要求且建设未严格遵循规划，才确认本款所指偏离。是否贯彻待核且已知偏离时，结论未定。 | `highway_defence_deviation` |

具体国家规定、权属和技术标准需结合项目证据核实。以上对照展示误读会改变的结果，未据此认定法律缺陷。
