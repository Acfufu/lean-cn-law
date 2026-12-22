## 特种设备事故发生后，谁须救援、整改或承担责任？

模块 `CnLaw.Semantics.Social.SpecialEquipment.AccidentResponse`，命名空间 `CnLaw.Semantics.Social.SpecialEquipment.AccidentResponse`。

[《中华人民共和国特种设备安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_ad5e293574484b48b45047ee0ede6099.html)（`cn_06_022`）于 2013-06-29 通过并公布，2014-01-01 施行。2026-12-19 核对市场监管总局全文，检索全国人大网和政府网站，未检出 2026-08-28 后通过的修改或废止决定。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/特种设备安全法` 一致。第 89、94 条列项前总局页面用半角冒号，镜像用全角冒号，两段引文均止于冒号前。

| 条款（项） | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 70(3) | 与事故相关的单位或人员迟报、谎报或瞒报，任一即触犯报告禁令。隐匿或毁灭证据、故意破坏现场另查，报告正常也可能违反后一禁令。 | `equipment_report_facts`、`equipment_evidence_split` |
| 71 | 事故发生地政府接报即须依法启动预案、采取应急处置措施、组织应急救援。启动预案后若尚未采取措施，即使救援情况未核，也有待办事项。全部完成仍保留义务已触发的判断。 | `equipment_rescue_pending`、`equipment_rescue_receipt` |
| 73(2) | 事故责任单位须落实整改以预防同类事故。无损害也要整改，若事故造成损害，整改完成仍有赔偿依据。不核赔付或金额。 | `equipment_rectification_independent`、`equipment_responsibility_unverified` |
| 89(1)(1–2) | 事故时不立即组织抢救、调查处理期间擅离职守或逃匿、迟报、谎报、瞒报，任一即可满足行为条件。另核特种设备事故、单位主要负责人身份和归属。附加处分还要求其属于国家工作人员，不计算罚款。 | `equipment_principal_grounds`、`equipment_principal_discipline` |
| 94(1)(11–12) | 对监管部门及其工作人员，除迟报、谎报、瞒报外，单独漏报或妨碍救援、调查处理也能触发上级机关责令改正。处分另查直接负责的主管人员或其他直接责任人员身份。 | `equipment_regulator_grounds`、`equipment_regulator_orders`、`equipment_omission_distinction` |
| 98 | 违反本法后，分别核验治安违法与犯罪。犯罪已核、治安定性未知时，刑事追责条件成立，治安处罚条件待核。同一行为两种定性都肯定时，保留两项独立条件，另将两项处置判断均留待复核。 | `equipment_referral_routes`、`equipment_referral_conditions` |

每次查同一事故，各主体单独取证。身份或归属不符、未核或证据矛盾时，主体相关判断待定。行为条件仍可单独核对。否定仅限表中所列事由。第 73 条不处理调查报告备案。

例如，仅漏报且已排除迟报、谎报、瞒报及其他所查行为时，第 94 条的改正事由成立，第 89 条的附加处分事由不成立。是否同时构成瞒报须另核。列举差异不足以认定立法缺陷。第 98 条暂缓判断是模型的复核安排，不推导并罚、优先顺序或最终处罚。
