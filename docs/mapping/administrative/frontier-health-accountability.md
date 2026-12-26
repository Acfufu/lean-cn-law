## 相对人拒绝配合，海关是否仍须保护隐私？谁应受处分？

模块 `CnLaw.Semantics.Administrative.FrontierHealthQuarantine.Accountability`，命名空间 `CnLaw.Semantics.FrontierHealthQuarantine.Accountability`。

[《中华人民共和国国境卫生检疫法》全文及第57条](https://wjw.fujian.gov.cn/xxgk/fgwj/flfg/202407/t20240701_6477180.htm)（`cn_04_009`）载明，2024-06-28 修订，2025-01-01 施行。第6条两款、第49条、第50条分别对应固定语料 `CnLawNational.N.Administrative.S009` 的 `i_11`、`i_12`、`i_79`、`i_80`。第6条第1款的记录调整了语序，投影保留整款“应当予以配合”的积极义务。第50条记录中的行为人是对主语的概括。

| 条款 | 核对问题 | 定理 |
| --- | --- | --- |
| 第6条第1款 | 对同一有关单位或个人，海关依法履职时，未配合、拒绝、阻碍任一成立即违反。 | `cooperation_test` |
| 第6条第2款 | 履职时分别核查商业秘密、个人隐私、个人信息保护义务的违反及其他或重合的合法权益侵犯。任一成立即违反。 | `protection_test`、`refusal_and_privacy` |
| 第49条 | 海关等有关部门、地方人民政府及其工作人员在该项工作中玩忽职守、滥用职权或徇私舞弊，任一成立即须责令改正。核对拟发令者是否上级机关或所在单位。 | `misconduct_test`、`correction_authority` |
| 第49条 | 对每名候选人员，负有责任的领导人员或直接责任人员依法受处分。仅有领导职务不够。 | `discipline_target`、`leadership_alone_insufficient`、`direct_responsibility_independent` |
| 第6、49条 | 相对人拒绝配合、海关侵犯隐私均已证实，仍须分别核实列举行为和个人责任。 | `privacy_and_discipline` |
| 第50条 | 同一行为违反本法后，分别核对公安机关依法给予治安管理处罚、依法追究刑事责任的构成条件。 | `separate_grounds`、`customs_grounds` |
| 第50条结合第6、49条 | 相对人未配合不归责海关。海关违反保护义务和海关自身失职可分别提供违反本法的根据。 | `failure_to_assist`、`privacy_without_misconduct`、`abuse_and_pending_crime` |

**复现**　在模块中查看 `refusal_and_privacy`。海关正在履职，相对人拒绝配合，个人隐私保护义务违反已证实，履职合法性待核。相对人违反第6条第1款待核，海关违反第2款成立。再按 `privacy_without_misconduct` 把相对人改为已配合且未拒绝、未阻碍，第一款违反即排除。给定治安违法构成被排除、犯罪构成待核，海关的第50条两项输出依次为否、待核。未认定第49条三类行为中的任何一项时，不能仅凭隐私保护义务违反断定应处分。

`customsConsequences` 固定海关身份，以本次履职事实确定工作关联，仅从 `Review` 取三类行为定性。将 `abuse_and_pending_crime` 的滥用职权设为成立，虽无保护义务违反，上级机关仍应责令改正，领导责任待核且无直接责任时处分待核。两项责任构成和个人归责均须外核。合取遇否即否，析取遇成立即成立，其余证据不足保留待核。否定仅排除所问根据。模型不决定处分种类、竞合、并罚或其他条文下的责任。

在 `privacy_and_discipline` 中，海关依法要求配合，已排除玩忽职守、徇私舞弊和所查领导的直接责任。若也排除滥用职权，第49条下上级机关责令改正和该领导受处分的条件均不成立。若滥用职权和领导责任均待核，两项结果均待核。此时仅将滥用职权改为成立，即应责令改正，处分仍待核。
