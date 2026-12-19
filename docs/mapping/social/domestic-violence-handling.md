---

## 家庭暴力处置中的接报、告诫与证据

模块 `CnLaw.Semantics.Social.DomesticViolence.Handling`，命名空间 `CnLaw.Semantics.Social.DomesticViolence.Handling`。

[《中华人民共和国反家庭暴力法》](https://xxgk.jcgov.gov.cn/szfgzbm/jcsgaj/fdzdgknr_31177/fgwj_31187/202203/t20220321_1570738.shtml)（`cn_06_023`）于 2015-12-27 通过，依第38条自 2016-03-01 施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至 2026-08-28 列为 2015 年通过。[2026-11-06 修改决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。截至 2026-12-18 未检得后续修废决定。所引官方条文与固定镜像一致（`lexifina/china-law@8cfb75cf/法律/反家庭暴力法`）。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 7.2 | 医疗机构为家暴受害人诊疗即负记录义务。尚未做好记录时义务仍在。诊疗记录与伤情鉴定意见分开核实。 | `dv_record_trigger`, `victim_record_iff`, `victim_record_duty` |
| 13.1 | 有关单位接到投诉、反映、求助中的任一种即应帮助、处理。只核后句。 | `dv_unit_help_iff` |
| 15.1 | 单位收到求助时，公安接报仍可未明。公安接报即负处置义务。完整履行须及时出警、制止家暴、按规定调查取证，并协助就医和鉴定伤情。 | `dv_response_trigger`, `dv_response_complete_iff`, `help_without_police_report` |
| 16.1 | 情节较轻且依法不予治安处罚才符合本款条件。公安机关批评教育或出具告诫书均属列明措施。已出具也不能补足未核定的不予处罚条件。 | `dv_minor_trigger`, `dv_minor_measures_iff`, `dv_minor_pending_penalty` |
| 16.2 | 逐项核加害人身份信息、家暴事实陈述和禁止加害人实施家暴。只核明列最低内容。 | `dv_warning_fields_iff` |
| 17.1 | 仅批评教育未出具时，送交履行未定。出具后须送交双方并通知当地相应居委会或村委会。逐个核相关委员会。 | `dv_delivery_iff`, `dv_education_without_letter` |
| 17.2 | 居委会、村委会、公安派出所逐一核验。按各人收件情况查访，监督对象为加害人。受害人已收件、加害人收件未明时，前者查访义务可确定。 | `dv_follow_up_trigger`, `dv_follow_up_iff`, `dv_one_receipt` |
| 18 | 县级或设区的市级人民政府均可单独或依托救助管理机构设立临时庇护场所，为受害人提供临时生活帮助。主体或方式无法匹配时待核。 | `dv_shelter_choices`, `dv_shelter_unmatched` |
| 20 | 法院审理涉家暴案件时，公安机关出警记录、告诫书、伤情鉴定意见任一可供审查即可确认有证据路径。三类均无时取决于其他可用证据。 | `dv_evidence_route_iff`, `dv_evidence_open` |

各项按同一事件、同一文书核实。事实不明或证据相互冲突时输入未定。否定仅指所问条件不成立。第15条第1款的及时性和履行事实由外部核定。[已有安置模型](family-violence-protection.md)处理第15条第2款的能力、危险与民政安置。第18条的设立授权不决定个案紧急收住。

[《关于加强家庭暴力告诫制度贯彻实施的意见》](https://www.jinjiang.gov.cn/ztzl/jjgazl/flfg/202412/t20241231_3124919.htm)第六至七、十至十二、十六点用于核对适用边界。第16条只查是否采取至少一项列明措施，不裁断选择是否适当或能否并用。送交与收件分别核实，不从拒签直接推断未送交。未计算查访周期。第20条不判断证据充分性或家暴事实成立。未据此提出立法缺陷，法学复核和独立原文对照待开展。
