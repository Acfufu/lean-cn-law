## 人民法庭的裁判归谁，法院人事由谁决定

[《中华人民共和国人民法院组织法》](https://xzfy.moj.gov.cn/c/2021-01-06/487594.shtml)（`cn_02_003`）于 2018-10-26 修订，2019-01-01 施行。所引分句逐字核对司法部正文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/人民法院组织法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列至 2026-08-28，此后检索未见本法修改或废止决定。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)不涉及本法。

模块 `CnLaw.Semantics.Constitutional.CourtOrganization.EstablishmentAppointment`，命名空间 `CnLaw.Semantics.Constitutional.CourtOrganization.EstablishmentAppointment`。见[模型](../../../CnLaw/Semantics/Constitutional/CourtOrganization/EstablishmentAppointment.lean)与[定理登记](../../../data/semantic_coverage/court-establishment-appointment.json)。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 26(1) | 基层法院设人民法庭，逐项核实是否考虑地区、人口和案件情况。只缺案件情况证据时未决，确定未考虑时依据不齐。三项齐备也不强制设立。 | `tribunal_basis_iff`、`tribunal_missing_factor` |
| 26(2) | 人民法庭是所属基层法院的组成部分。确认隶属后，判决和裁定分别归该院，文种不变。隶属未确认或文种不明时不作归属。 | `tribunal_parent_document` |
| 27(1) | 后句的两种安排是设综合审判庭或不设审判庭。中级和基层法院均须核实法官员额较少。法院层级或安排不明、超出本句时未决。 | `division_layout_scope` |
| 42(1) | 最高人民法院院长由全国人民代表大会选举。副院长、审判委员会委员、庭长、副庭长和审判员由院长提请全国人民代表大会常务委员会任免。两机关互换均不符合相应程序。选举机关为全国人大时肯定，其他已知机关均否定，机关不明时未决。 | `spc_president_election_iff`、`spc_election_vs_appointment` |
| 42(2) | 巡回法庭庭长、副庭长也由最高人民法院院长提请全国人大常委会任免。机关未核且提请已知缺失时，程序条件不齐。其他职位按本款未决。 | `circuit_director_route`、`circuit_unidentified_authority` |
| 44(2) | 地方人大有权罢免自己选出的院长。闭会且本级常委会认为需要撤换时，须报请上级常委会批准。此时未报才构成应报未报，报请情况不明则该项未决。罢免权一列始终与选出关系一致，即使已报请也不变。 | `local_recall_eq_elected`、`local_replacement_referral`、`local_recall_distinction` |
| 46(2) | 最高人民法院确定本院员额须商有关部门。地方各级法院在省、自治区、直辖市内兼顾总量控制与动态管理。两种法院属性相同或有一项未核时不选程序。 | `spc_quota_consultation`、`local_quota_controls`、`quota_identity_conflict` |
| 48(2) | 法官助理须符合法官任职条件且在任命前已经遴选。两项齐备仍须另核法官任免程序。助理身份不符或未核时，本款两项判断均未决。 | `assistant_judge_conditions`、`assistant_selection_limit` |

### 如何读这些判断

每次核同一法院的同一事项。事实由外部核实，证据冲突时将相应事实记为未决。已知缺少必要条件可以否定该项条件组合，不能据此推断任免无效或其他程序违法。第 46 条要求两种法院属性一肯一否才选择程序，这是处理资料矛盾的核验约定。第 27 条的“较少”不预设人数界限。

例如，法官助理已具备任职条件且经过遴选，任免程序仍待核。此时第 48 条的前提成立，含程序在内的判断未决。模型不推断已任命。

[既有审判组织专题](court-organization-adjudication.md)处理第 15 条专门法院规定权、第 19 条巡回法庭裁判归属和第 43 条地方院长产生程序。这里仅核上表分句，不涵盖司法行政人员和司法警察的职责。
