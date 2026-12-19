## 青藏高原矿区修复、工程避让与风险防控

模块 `CnLaw.Semantics.Ecology.QinghaiTibetPlateau.RestorationRisk`，命名空间 `CnLaw.Semantics.QinghaiTibetPlateau.RestorationRisk`。

[《中华人民共和国青藏高原生态保护法》](https://www.mee.gov.cn/home/ztbd/2022/sthjpf/fgbzjd/202308/t20230818_1038871.shtml)（`cn_07_023`）于2023-04-26通过，依[第63条](https://fgs.moa.gov.cn/flfg/202308/t20230831_6435527.htm)自2023-09-01施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/青藏高原生态保护法` 一致。2026-08-15施行的[《中华人民共和国生态环境法典》](https://www.mee.gov.cn/ywgz/fgbz/fl/202603/t20260313_1146496.shtml)第882条援引本法，第1242条废止清单未列本法。[2026-11-06修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未修改本法。检索2026-08-28之后至2026-12-18的公开资料，未发现本法修正或废止决定。

| 条.款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 33.1 | 江河范围、源头自然保护地、采砂或采矿、不符合管控要求须同时成立。仅凭河名不能禁止全流域采挖。 | `plateau_river_limits`, `plateau_extraction_iff` |
| 34.1 | 县级以上地方政府加快历史遗留矿山修复，对在建或运行中矿山加强监管。运行状态不能证明历史遗留属性。修复只看历史遗留属性，在建尚未投产也须监管。主体资格未确认时两项均未定。 | `plateau_mine_restoration`, `plateau_mine_supervision`, `plateau_mine_subject_pending`, `plateau_operating_supervision` |
| 34.2 | 开采须科学编制开采与矿区生态修复两份方案。符合源头保护管控仍可能缺修复方案。 | `plateau_restoration_gap`, `plateau_plan_deficit_iff`, `plateau_control_not_plan` |
| 36.2 | 国务院有关部门及高原县级以上地方政府和有关部门按灾种加强调查评价和监测预警。冻土消融预警不能补足冰湖溃决预警。 | `plateau_hazard_pair` |
| 36.3 | 易发区工程须按规定评估地质灾害危险性并及时采取措施。易发区未核，义务触发未定。触发只看易发区与工程建设，评估和措施是否落实不影响触发。 | `plateau_geology_trigger`, `plateau_geology_deficit`, `plateau_geology_pending` |
| 38.1 | 重大工程可能造成生态和地质环境影响时，回查建设单位沿线方案及开工前、建设中、运营期监测。后两阶段不能补做本底。触发只看工程是否重大及影响是否可能，建设单位身份和履行记录不改变触发结果。 | `plateau_monitoring_trigger`, `plateau_monitoring_chain`, `plateau_baseline_missing` |
| 38.2 | 重大工程应避让野生动物重要栖息地、迁徙洄游通道及国家重点保护野生植物天然集中分布区。无法避让才转查减损措施，未核则两路径未定。此款不沿用前款影响门槛。逐处判断避让要求，只看工程是否重大、是否涉及该处和该处能否避让。 | `plateau_avoidance_requirement`, `plateau_mitigation_iff`, `plateau_avoidance_independent`, `plateau_route_unknown` |
| 40.1 | 国务院有关部门与高原省级政府按分工管理外来物种引入审批、强化入侵物种口岸防控。履行前者不能抵销后者缺项。主体适格时，两项缺项各自只看本项分工和履行情况，否则两项均未定。 | `plateau_approval_deficit`, `plateau_border_deficit`, `plateau_border_assignment` |
| 40.2 | 对单位和个人分别查自行引进、释放、丢弃外来物种及相应批准。批准只覆盖引进时，自行释放仍受禁。批准范围不明时保留未定。 | `plateau_alien_ban_iff`, `plateau_release_separate`, `plateau_approval_unknown` |
| 41.2 | 高原省级政府须监测雪山冰川冻土消融退化对区域生态系统的影响并评估风险。一般防灾职责不能证明省级身份。 | `plateau_regional_pair`, `plateau_provincial_scope` |

每次核对高原范围内同一事项。界址、管控符合性、主体与分工、措施及时性和批准范围由外部证据确定。证据不足或冲突的事实记未定。某个必要条件明确不成立时，仍可否定该项合取条件。指定机关或建设单位身份未确认时，不判其履行情况。

仅核表中条件。第34条未据以推算闭矿后的修复期限，第38条的避让对象不能扩为全部生态保护红线。第36条逐灾种核验限于明列项，第33条其他江河能否纳入另核。第40条按无对应批准而自行实施理解擅自，不推定批准可以跨行为使用。未发现足以认定规范冲突的依据。处罚另见[法律责任专题](qinghai-tibet-plateau.md)。
