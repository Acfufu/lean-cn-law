## 节能规划、交通运输监管与公共机构履责

模块 `CnLaw.Semantics.Ecology.EnergyPlanning.SectorDuties`，命名空间 `CnLaw.Semantics.Ecology.EnergyPlanning.SectorDuties`。

[《中华人民共和国节约能源法》](https://fgw.beijing.gov.cn/fgwzwgk/2024zcwj/flfggz/fl/202004/t20200415_3727784.htm)（`cn_07_011`）按[第二次修正决定](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)自2018-10-26公布之日起施行修正文本。2026-12-19核对北京市发展和改革委员会所载文本，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/节约能源法` 一致。检索2026-08-28以后的决定，未见本法另行修改、修订或废止。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 34.2–3 | 县级以上地方建设主管部门在辖区内负监管职责。已编制但未会同同级节能部门，编制程序不满足要求。规划是否包括既有建筑节能改造计划另查。 | `building_energy_plan_checks`、`building_energy_solo_draft` |
| 41.1–2 | 逐个交通运输领域核对国务院有关交通运输主管部门的职责。监管依据成立时，已制定规划但国务院节能部门参与情况不明，会同制定仍待核。 | `transport_energy_competence`、`transport_energy_joint_requirement` |
| 46.1–2 | 营运车船不符合适用燃料消耗量限值标准时不得用于营运。是否达标未明，禁令未决，主管部门的检测监管职责仍可确定。达标不等于取得营运许可。 | `carrier_fuel_bar_and_oversight`、`carrier_fuel_unknown_test` |
| 47.2 | 国家机关、事业单位、团体组织任一类别与财政性资金使用须同时成立。部分使用即可。同一口径同时认定全部和部分使用，资格未决。 | `energy_public_body_criteria`、`energy_partial_funding` |
| 48 | 国务院或县级以上地方政府机关事务管理机构会同同级有关部门制定、组织实施本级规划，两项分别查。一般建筑规划列有改造计划，不能替代本规划中的公共机构既有建筑节能改造计划。 | `institution_energy_plan_scope`、`distinct_energy_retrofits`、`energy_office_affiliation` |
| 49.1 | 确认公共机构资格后，分别核年度目标、实施方案、计量、监测和报告。实际报送、上年度能源消费状况、本级政府机关事务管理机构三项须同时满足。部分使用财政性资金的事业单位送错机构，其他四项评价不变。 | `energy_annual_outside`、`energy_annual_components`、`energy_partial_wrong_recipient` |
| 49.2 | 同一层级范围内，机关事务管理机构按管理权限会同同级有关部门制定本级定额。财政部门制定支出标准须依据该定额。缺少会同，即使财政部门实际采用该定额，两环节也未全部满足。 | `energy_quota_two_roles`、`energy_quota_missing_peer` |

模型区分职责范围和履行情况。主体或事项不符、范围未明时，对该主体的履行评价保留未决。同一机关事务管理机构同时被认定隶属中央和地方时，规划和定额两处对该机构的评价均未决。报送要件中一项明确不满足，其他项未知也不能使本次报送合格。

辖区、适用的燃料消耗标准、会同事实和报告年度均由外部核定。定额核查针对送核的本级定额与支出标准，草案可显示依据，但不能证明标准已制定。证明不判断文件效力、迟延、处罚或具体标准制定机关。
