## 何时可以进入领馆馆舍或要求开拆领事邮袋？

模块 `CnLaw.Semantics.Constitutional.ConsularPrivileges.Inviolability`，命名空间 `CnLaw.Semantics.Constitutional.ConsularPrivileges.Inviolability`。参见[模型](../../../CnLaw/Semantics/Constitutional/ConsularPrivileges/Inviolability.lean)与[登记](../../../data/semantic_coverage/consular-privileges-inviolability.json)。

[《中华人民共和国领事特权与豁免条例》](https://www.mfa.gov.cn/web/lbfw_673061/fgzl_673083/202201/t20220114_10495614.shtml)（`cn_02_019`）于 1990-10-30 通过、公布并施行。外交部所载引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/领事特权与豁免条例` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为原通过版本。检索 2026-08-28 后的修废决定，未发现变更。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)不涉及本条例。

| 条文 | 问题 | 条件与边界 | 定理 |
| --- | --- | --- | --- |
| 4 | 国家工作人员进入馆舍 | 领馆馆长、派遣国使馆馆长、任一馆长授权的人均可同意。三类均否定才能排除实际同意。火灾或其他灾害还须有迅速保护的必要，才具备推定条件。 | `consular_consent_given_iff`、`consular_consent_absent_iff`、`consular_presumption_iff` |
| 6 | 领馆资料 | 即使具备推定同意进入的条件，已核实属于领馆的档案或文件仍受保护。 | `consular_records_during_emergency` |
| 8 | 公务通讯 | 首句要求领馆、公务目的和派遣国政府、使馆或其他领馆中的相对方。没有直接依据不能推出禁止。 | `consular_correspondence_iff` |
| 10 | 领事邮袋 | 中方有关机关有重大理由怀疑夹带范围外物品时，可要求开拆，仍不得自行开拆或扣留。要求须指定领事官员或其授权人员在中方有关机关人员在场时开拆。官员拒绝该要求才触发退回原发送地点。未提出要求却记录拒绝，退回未决。 | `consular_bag_request_limit`、`consular_bag_return_iff`、`consular_bag_missing_request` |
| 12 | 限制人身自由 | 第 2 款的逮捕或拘留例外同时要求严重犯罪情形和法定程序。第 3 款的监禁例外要求为执行已生效判决。身份不符或未定时两项均未决。 | `consular_custody_exceptions`、`consular_custody_unverified` |
| 15 | 作证与拒证 | 职务事项无作证义务。官员拒证不得强制或处罚。另两类成员的拒证限制在非职务事项、鉴定人身份、派遣国法律三者齐备时出现确定相反的判断。 | `consular_officer_declines`、`consular_staff_refusal_divergence`、`consular_staff_expert_witness` |
| 27 | 条约另规 | 第 1 款排除中国声明保留的条款。第 1 款明确无另规且第 2 款有另规时，无论保留状态如何，均取双边结论，包括待核。两路均无另规才取条例结论。适用路径未明时待核。两路均适用时，模型仅在结论相反或任一结论待核时保留未决。 | `consular_treaty_reservation`、`consular_bilateral_only`、`consular_parallel_treaties`、`consular_parallel_unresolved`、`consular_staff_treaty_override` |

### 拒证范围与条约适用

第 28 条第 1 款第 7 项仅用于核对成员定义。设领馆行政技术人员或服务人员在司法或行政程序中，被要求以鉴定人身份就派遣国法律作证，且事项与职务无关。第 15 条第 1 款赋予拒绝权。单读第 3 款会得出不得拒绝的判断，合读时若保留鉴定例外，禁止即不成立。两种读法的差异待法学复核，尚不能认定为立法缺陷。

[《维也纳领事关系公约》](https://legal.un.org/ilc/texts/instruments/english/conventions/9_2_1963.pdf)于 1979-08-01 [对中国生效](https://treaty.mfa.gov.cn/Treaty/web/detail1.jsp?objid=1531876082628)。公约第 44 条第 1 款明文排除第 3 款所列情形，包括上述鉴定。第 27 条的对照例假定该规定适用且未被保留、无双边另规。公约第 73 条保留现行协定的效力并允许补充协定，个案仍须核对缔约方及具体条款。公约第 53 条第 1 款以赴任入境或已在境内时开始履职为成员待遇起点。条例未规定一般的任命通知起算规则。

模型逐项核验条件，不从紧急情形推出实际同意，不授权拘留，也不判断封识瑕疵是否影响邮袋资格。人员资格、适用期间以及第 22、26 条对个案的影响另核。事实区分成立、否定和未决。第 14、16、22 条沿用[管辖豁免专题](../../../CnLaw/Semantics/Constitutional/ConsularPrivileges/Jurisdiction.lean)。
