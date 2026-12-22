## 劳动合同中的改正、赔偿与连带赔偿

模块 `CnLaw.Semantics.Social.LaborLiability.Compensation`，命名空间 `CnLaw.Semantics.Social.LaborLiability.Compensation`。

[《中华人民共和国劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（`cn_06_018`），[2012-12-28 公布的修改决定](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=4261)自 2013-07-01 施行。2026-12-19 核对市场监管总局所载下列 6 条，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/劳动合同法` 一致。检索全国人大网，未检出 2026-08-28 后通过的新修订或废止决定。

每次固定一组当事人、一份合同和一个事件。把相互冲突的证据留待核实是模型约定。

| 条文 | 法定条件、后果与对照 | 定理 |
| --- | --- | --- |
| 81、86、89、90、91 | 主体不符或未核定时，责任待核。个人承包经营另见第94条。 | `labor_party_unresolved` |
| 81、89、90、91、94 | 分别核定事由与该事由所致损害。否定事由却肯定其致损时，该项赔偿待核。另有独立成立的事由仍可触发责任。 | `labor_incident_evidence` |
| 81 | 漏载必备条款、未交付文本，任一成立即应由劳动行政部门责令改正。只有同一瑕疵给劳动者造成损害才触发用人单位赔偿。例如仅未交付已查明，其致损待查，改正成立，赔偿待核。 | `labor_text_orders`、`labor_text_damage` |
| 86 | 逐方核查。依第26条确认无效、给对方造成损害、本方有过错须同时成立。前两项已证时，过错未明则待核，明确无过错才排除此项责任。 | `labor_invalidity_fault` |
| 89 | 解除或终止后，用人单位违法未向劳动者出具书面证明即应由劳动行政部门责令改正。赔偿另查该遗漏是否致损。未离职却认定违法漏开时，两项待核。离职未明且认定漏开时，改正待核，已排除致损则赔偿条件不成立。 | `labor_certificate_exit`、`labor_certificate_before_exit`、`labor_certificate_unverified`、`labor_certificate_omission` |
| 90 | 劳动者违法解除、违反劳动合同约定的保密义务或竞业限制，分别匹配给用人单位造成的损失。违法解除未致损，违反保密义务待查且损失指向该项，竞业限制一项未致损，赔偿待核。 | `labor_worker_matching_loss`、`labor_worker_no_splicing` |
| 91 | 招用时，与受损的另一用人单位所订合同既未解除也未终止，且招用造成该单位损失，招用单位才承担连带赔偿。终止已证、解除待查即足以排除存续。否定招用却肯定招用致损时，责任待核。 | `labor_prior_contract`、`labor_recruit_joint`、`labor_recruit_exclusion`、`labor_recruit_conflict` |
| 89、91 | 同一次结束同时被确认为解除和终止时，第89条两项后果及第91条连带责任待核。第91条单列的“尚未”条件仍为否。 | `labor_exit_conflict` |
| 94 | 核实发包组织与个人承包经营者双方身份。个人承包经营违反本法招用并致劳动者受损，双方连带赔偿，无须另证发包组织也招用。任一身份不符或待查，结论待核。 | `labor_contractor_joint` |

义务效力、违法性、无效确认、过错和因果关系均须外部核定。否定仅排除所查依据，不推断全面免责。模型不判断是否实际执法、数额或内部追偿。本专题未认定立法缺陷或有权解释冲突。
