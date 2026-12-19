## 军人退役养老补助与随军未就业配偶的保险接续

模块 `CnLaw.Semantics.Social.MilitaryInsurance.Transfer`，命名空间 `CnLaw.Semantics.MilitaryInsurance.Transfer`。

[《中华人民共和国军人保险法》](https://www.nhsa.gov.cn/art/2012/4/27/art_53_1182.html)（`cn_06_021`）于2012-04-27通过，2012-07-01施行。2026-12-18核对国家医保局公布的下列条款，与固定镜像 `lexifina/china-law@8cfb75cf/法律/军人保险法` 一致。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=24)列2012年通过，检索2026-08-28以后公布的决定未见本法修改或废止。

| 条款 | 如何判断 | 定理 |
| --- | --- | --- |
| 13 | 退出现役且参加基本养老保险，符合国家给予退役养老保险补助的一般条件。条文未限定为职工险。 | `discharge_grant_iff` |
| 15 | 入伍前已参加基本养老保险，地方社会保险经办机构和军队后勤（联勤）机关财务部门均办才算办齐。 | `enlistment_pension_complete` |
| 22 | 入伍前基本医保参保情况单独核定。即使一方未办，已触发的手续义务仍成立。 | `enlistment_medical_independent` |
| 25(1) | 随军未就业的军人配偶参保后应缴养老和医疗两项保险费。按险种核实实缴，参保未核时两项义务均未决。 | `spouse_premium_both` |
| 26 | 配偶随军前已参加社会保险，须由军地双方办理。不能从手续反推参保。第15、22、26条均须先核实身份和材料一致性。 | `spouse_inbound_joint`、`military_inbound_unverified` |
| 27(1) | 按事件前身份判断。配偶就业或军人退役均可触发。两者均否才否定触发。一否一未知时两项均待核，一是另一未知时仍触发。退役已确认且三项手续齐全时，两项均成立。逐险核对军方转入关系、相应资金和地方接续，漏转资金即未办齐。 | `spouse_exit_either`、`spouse_exit_pending`、`spouse_exit_complete`、`spouse_exit_negated_iff`、`spouse_exit_unknown_event`、`spouse_exit_one_known`、`spouse_exit_discharge_complete` |
| 27(2) | 随军未就业期间缴费只与地方对应职工险缴费相加。任一段为0时保留另一段，为1时增加1个单位。缺段或重复期间未核清时不报总数。 | `spouse_credit_missing`、`spouse_credit_sum`、`spouse_credit_edges` |
| 29(2) | 逐项核实拒绝当地政府安置、其指定部门或机构介绍的适当工作、提供的就业培训及各自理由。任一无正当理由的拒绝构成停补事由。第一项不随参保状态变化，不能据此推定已有补助可停。未参保时第二项为否。与第25条合读，须参保且三项事由均排除才能确认补助条件。 | `spouse_stop_any`、`spouse_subsidy_clear`、`spouse_stop_independent`、`spouse_uninsured_no_subsidy`、`spouse_refusal_pending` |

身份、材料一致性、工作是否适当、拒绝有无正当理由均由外部核定。身份不符或记录矛盾时，个案未决。三类中任一拒绝已确认、理由待核且另两项事由已排除时，已参保者的停补事由与补助条件均未决。模型不计算标准或恢复日期。

年限用同一精确单位，确认没有缴费才记零。第27条第2款独立计算，不要求先办齐手续。军人本人第16、23条的年限已有证明。第20条按身份和缴费情况区分医疗补助，不能单凭退役后参加基本医保推出统一补助。

[《中华人民共和国社会保险法》](https://wb.flk.npc.gov.cn/flfg/PDF/83b885a4998e4f34a6a8769abff572d2.pdf)第19、32条处理跨统筹地区就业的关系转移和年限累计。[《中华人民共和国退役军人保障法》](https://file.chizhou.gov.cn/32/202312/20231206923877c1177f44d194d2d51a5b400af5.pdf#page=3)第18条要求原部队及时将退役军人及随军未就业配偶的相关关系和资金转入安置地经办机构。两法仅作衔接说明，不将跨区就业或安置地条件加到配偶单独就业的情形。
