## 公路使用限制与监督检查义务

模块 `CnLaw.Semantics.Economic.HighwayInspection.RoadUseAndOversight`，命名空间 `CnLaw.Semantics.HighwayInspection`。

[《中华人民共和国公路法》](https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml)（`cn_05_026`）于 2017-11-04 第五次修正，[本版自 2017-11-05 施行](https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm)。2026-12-19 核对，武汉市交通运输局公布的所引条款与固定镜像 `lexifina/china-law@8cfb75cf/法律/公路法` 一致。检索未见 2026-08-28 后通过的新修订，[2026-11-06 修改十五部法律的决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html)未涉及《中华人民共和国公路法》。

每次核同一事件。身份或所属关系不符、未明时，针对该主体的判断未定。试车用途、标志设置范围仍可单独判断。事实冲突或证据不足的项目记为未定。并列义务先查是否触发，再逐项查欠缺，只有义务已触发且相应履行明确为否，才确认该项欠缺。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 51 | 机动车制造厂和其他单位把公路作为试车场地且目的为检验机动车制动性能，才命中本条禁令。普通行车制动不足以认定试车。 | `highway_brake_scope` |
| 53 | 造成公路损坏时，责任者须及时向公路管理机构报告，并接受该机构现场调查。已及时报告而尚无调查机会，报告无欠缺，接受调查情况待核。 | `highway_damage_response`, `highway_responsibility_unverified` |
| 54 | 单位或个人在公路用地内设置非公路标志，须查设置时有无批准。县级以上含县级。有权的县级地方人民政府交通主管部门已批准，即使更高层级批准情况未知，也不命中未批禁令。两级均无批准才确认为未批。 | `highway_sign_prohibition`, `highway_sign_scope` |
| 55 | 在公路上增设平面交叉道口，按国家有关规定取得批准与按国家规定的技术标准建设分别核验。即使建设达标，缺少批准仍是独立欠缺。 | `highway_crossing_requirements` |
| 71(3) | 公路监督检查人员执行公务须佩戴标志、持证上岗。已佩戴标志而未持证，只有持证一项欠缺。 | `highway_inspector_credentials`, `highway_inspector_unverified` |
| 72 | 交通主管部门、公路管理机构须加强对所属检查人员执法行为的监督检查。违法未核不影响该监督义务。违法成立时，及时纠正与依法处理分别核验，纠正不代替处理。 | `highway_oversight_duties`, `highway_oversight_affiliation` |
| 71(3), 72 | 持证欠缺与违法认定分开输入。在执法行为已明、违法待核时，监督义务成立，纠正和处理义务是否触发待核。 | `highway_credentials_and_oversight` |

责任主体按所查行为核定，损害结果另查。及时性、权限和违法认定由外部核实。第 71 条仅核第 3 款，第 72 条仅核执法监督与违法后的两项要求。未判断检查整体合法性、管理教育、处罚或免责。
