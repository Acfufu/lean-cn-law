## 平等招用、职业培训与职业资格证书制度

模块 `CnLaw.Semantics.Social.EmploymentPromotion.FairAccess`，命名空间 `CnLaw.Semantics.EmploymentPromotion.FairAccess`。

[《中华人民共和国就业促进法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201912/t20191211_1031991.html)（`cn_06_019`）自 2008-01-01 施行，采用 [2015-04-24 修正施行文本](https://www.samr.gov.cn/djzcj/zcfg/fl/art/2023/art_b1691ebb86de439abaaeae675d4947d7.html)。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至 2026-08-28 仍列该版，后续检索未见新修正或废止。所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/就业促进法` 一致。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 26 | 用人单位招用或职业中介机构开展中介活动时，须同时提供平等机会、公平条件并且不实施就业歧视。 | `fair_provision_requirements` |
| 28 | 各民族劳动者均享有平等劳动权利。招用时另查用人单位是否依法给予少数民族劳动者适当照顾。仅从事中介活动时不判照顾义务。已核实招用时，平等保障只看平等事实，照顾义务只看少数民族身份，均与是否已照顾无关。 | `minority_care_omission`, `ethnic_rights_equal_input`, `minority_care_duty_input`, `ethnic_care_no_substitution`, `agency_fairness_without_care_ruling` |
| 30 | 岗位禁令须有医学鉴定、仍在限制期、易扩散风险和适用禁令。法律、行政法规、国务院卫生行政部门规定中任一适用禁令即可。按治愈或排除传染嫌疑任一事实解除限制的读法核验。 | `carrier_work_bar_criteria`, `carrier_release_either` |
| 30 | 单以携带身份拒录与从事特定工作分别判断。风险本身不足以禁业。未治愈且排除传染嫌疑与否不明时，即使其余禁业条件齐备，结论仍未定。 | `carrier_refusal_independent`, `carrier_risk_without_prohibition`, `carrier_uncertain_clearance` |
| 48 | 对象为有就业要求的初中或高中毕业生。县级以上地方政府须实施一定期限的职业教育和培训。主体未核实时保留对象判断，不评价履行。对象判断不受政府主体或教育培训履行情况影响。 | `preparation_target_eq`, `preparation_delivery_criteria`, `preparation_outside_authority` |
| 49 | 失业并参加就业培训是本句明示条件。有关规定的其余条件不明时，不能确定享受补贴。其余补贴条件不影响对象判断。 | `training_benefit_target_eq`, `unemployed_training_benefit_iff`, `training_rules_pending` |
| 50 | 另查地方政府是否有效组织和引导进城就业的农村劳动者参加技能培训。即使劳动者参加就业培训，也须另核第49条的失业事实。对象只看农村劳动者身份和进城就业，不受政府主体或组织、引导情况影响。 | `rural_training_target_eq`, `rural_training_delivery_iff`, `rural_training_subsidy_distinction` |
| 51 | 劳动者实际从事特殊工种，还须涉及公共安全、人身健康、生命财产安全或另有依据的同类利益。其他情形未查明时保留未定。具体办法由国务院规定。 | `certificate_system_scope`, `certificate_unlisted_interest` |

证据缺失或冲突的事实填未定。第30条不裁判混合拒录理由，也不从禁业推定可以一概拒录。[《中华人民共和国传染病防治法》第39条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_397cd55d710842979494a429d02fa2be.html)使用国务院疾病预防控制部门这一称谓，具体禁令的职权依据须另核。

第31条进城就业歧视限制见[平等招用专题](equal-recruitment.md)。[《就业补助资金管理办法》第6条](https://sbs.mof.gov.cn/zxzyzf/jybzzj/202601/t20260119_3982161.htm)另列农村转移就业劳动者、就业困难人员等对象，第26条规定自发布之日起施行。模型不计算该办法下的待遇，也不从第51条直接判断某岗位能否无证上岗。
