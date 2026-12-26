## 谁能享受归侨侨眷的特别保障

[《中华人民共和国归侨侨眷权益保护法》](https://www.gjxfj.gov.cn/gjxfj/xxgk/fgwj/flfg/webinfo/2016/03/1460585589853219.htm)（`cn_06_003`）自 1991-01-01 施行，采用 2009-08-27 第二次修正文本。所引法律片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/归侨侨眷权益保护法` 一致。检索 2026-08-28 后至 2026-12-17 的修改决定，未发现本法有新修正。[2026-11-06 的修改决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。另引自 2004-07-01 施行的[《中华人民共和国归侨侨眷权益保护法实施办法》](https://xzfg.moj.gov.cn/front/law/detail?LawID=89)。

[Lean 模块](../../../CnLaw/Semantics/Social/ReturnedOverseasChinese/Safeguards.lean)逐项核对，[专题登记](../../../data/semantic_coverage/overseas-chinese-safeguards.json)覆盖法律 9 条。个人保障须先确认归侨或侨眷身份。缺证或证据矛盾记为未定。某项条件不成立不能推出免责。

模块 `CnLaw.Semantics.Social.ReturnedOverseasChinese.Safeguards` · 命名空间 `CnLaw.Semantics.ReturnedOverseasChinese.Safeguards`

| 条、款 | 条件与边界 | 定理 |
| --- | --- | --- |
| 2.1–3 | 中国公民在国外定居后回国定居，符合归侨定义。另按同一华侨或归侨核对国内眷属。子女的配偶无须证明长期扶养。其他亲属须有长期扶养关系，关系待核时该路径未定。 | `returned_iff`、`family_iff`、`support_boundary` |
| 6 | 全国人大应有适当名额的归侨代表。地方人大另看当地归侨人数是否较多。人大类别不明时未定，不量化“较多”或“适当”。 | `quota_scope` |
| 7.1–2 | 依法申请成立社会团体与财产保护分开。仅申请不证明依法成立，还要核实财产属于该团体。未处理社会活动。 | `association_property_iff` |
| 11 | 各级人民政府支持依法投资兴办产业。高新技术企业是重点，普通产业也可满足条件。支持方式另核。 | `ordinary_industry`、`investment_status` |
| 13.1–2、27 | 国内私有房屋所有权受保护。依法征收、征用或拆迁时，建设单位须合理补偿并妥善安置。第2款只核明示条件。非法侵占国内私房时，主管部门应责令退还，赔偿另看所致损失。同一行为被同时认定为合法措施和非法侵占时，两路均未定。 | `relocation_iff`、`ownership_status`、`return_and_loss`、`restitution_status`、`inconsistent_housing` |
| 15 | 核对本人侨汇收入，再依实施办法第18条检查同一笔是否延迟支付。未延迟不排除其他侵害。 | `delay_iff` |
| 18.1–2 | 申请触发限期办理。优先办理另须境外直系亲属病危或死亡、限期处理境外财产或其他特殊情况之一，确因此急需出境且申请人提供有效证明。仅有事实待核不足以否定优先办理。不设统一天数，不判断批准。 | `priority_iff`、`priority_negated_iff`、`property_boundary`、`property_comparison_status` |
| 18.1 | 身份已确认时，未申请或已在截止时点及之前办理可排除本项超期。办理义务成立但时点资料不全时，是否超期待核。 | `processedLate_iff`、`processedLate_negated_iff`、`deadline_boundary` |
| 18.2 | 一组满足全部条件即触发优先办理，逐组排除才能否定。不能把一组的急需与另一组无关的证明拼接。 | `filePriority_iff`、`filePriority_negated_iff`、`separate_evidence` |
| 19.1–2 | 出境探亲权不以职工身份为限。第2款职工待遇另须职工身份及国家规定的条件。已确认属于归侨或侨眷的非职工，探亲目的待核时，第一项待定，第二项可排除。 | `visit_benefits_iff`、`visit_status`、`priority_and_visit_benefits` |
| 实施办法 23.3、24.1 | 不符合国家退休条件的职工获准出境定居，进入一次性离职费规定的适用范围。取得目的地入境签证前，所在工作单位或学校因申请出境停薪落入禁令。仅检验这两项，不推断签证取得后可以停薪。 | `fee_iff`、`wage_stop_iff`、`outside_scope` |

### 出境探亲时，另一事项的有效证明能否支持优先办理？

假设一名已确认身份的归侨申请出境，境外直系亲属病危，申请人确因此急需出境，却只提供了限期处理境外财产的有效证明。若财产事项并不要求紧急出境，且无其他事由，优先办理条件不成立。若财产事项是否导致急需尚待查明，优先办理也待定。若确因财产事项急需出境，该组即可独立满足条件。

按事由分组是模型核对证据的方法。模型要求各组申请状态一致，是否确属同一申请须另行核实。同一次申请的所有可能事由都须列入，未查清的保留待定，共同起作用的情况可合组。证据关联和效力由外部核实。[实施办法第22条](https://ql.wencheng.gov.cn/art/2024/12/3/art_1346527_58922971.html)另引国家有关探亲规定。排除法律第19条第2款的职工待遇路径，不能据此排除其他待遇依据。优先办理仍受一般办理期限约束，不能据此推定探亲目的或职工身份。

### 处理境外财产没有明确期限时

法律第18条明列“限期”，实施办法第21条的财产项没有这一限定。两处均保留其他特殊情况。假设申请人确有急需、已提供有效证明且无其他明列事由，无期限的财产处理只符合实施办法的明列项。能否按法律的其他特殊情况处理尚未核定时，优先办理也未定。这一用语差别不足以证明规范冲突。

实施办法第2条另有身份审核及扶养公证证明要求，第3条涉及身份保留与丧失。本专题不判断这些程序、待遇金额和社保结算。定居后待遇照发与救济见[已有的第20、28条专题](../../../CnLaw/Semantics/Social/ReturnedOverseasChinese/Settlement.lean)。
