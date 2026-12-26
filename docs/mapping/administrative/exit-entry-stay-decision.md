---

## 非法居留罚款由谁决定，边检能否当场决定？

[《中华人民共和国出境入境管理法》](https://www.nia.gov.cn/n741440/n741547/c1013311/content.html)第70、78、86条。按[公布令](https://cs.mfa.gov.cn/bgzlx/flfg_149467/202607/t20260713_11980958.html)和第93条，2012年6月30日通过，2013年7月1日起施行。[截至2026年8月28日的现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)行政法第54项仅列2012年通过。固定版键为 `cn_04_058` 的 `2012-06-30`。

模块 `CnLaw.Semantics.Administrative.ExitEntryAndPassport.StayDecision`，命名空间 `CnLaw.Semantics.Administrative.ExitEntryAndPassport.StayDecision`。第78条两款分别用 `residentRecipientsMap` 和 `supervisorRecipientsMap` 绑定受罚对象。相同事实下，警告并处500元罚款可用于符合第二款条件的监护责任人，不能作为第一款的本人处罚方案。

在已认定外国人非法居留且情节严重、选择罚款、本章无特别规定的合成案例中，首日罚500元，符合第86条的边检当场决定罚款条件。第2日罚1,000元，边检仍有通常决定权。第10日罚5,000元，县级以上地方公安机关出入境管理机构仍可决定。第11日罚5,500元，超过该机构限额。第20日起封顶1万元。严重性须单独认定，日数本身不能证明情节严重。

| 条款与投影 | 核验内容 | 定理 |
| --- | --- | --- |
| 第70条 `competenceProjection` | 本章特别规定优先。县级以上地方人民政府公安机关、边检机关有一般权限。上述公安机关的出入境管理机构可决定警告或5,000元以下罚款，不能仅凭机构身份决定拘留。单处罚款、单处警告及警告并罚分别核验决定权与第86条罚款分项。 | `special_priority`、`authority_agreement`、`warning_authority`、`custody_authority` |
| 第78条第1款 `residentProjection` | 一般档单处警告。严重档日罚与5至15日拘留择一。本人方案未选罚种或同时选多种（如警告加拘留），三项结果均为否。未知日数只保留500元至1万元间的500元整倍数。 | `warning_status`、`foreigner_single_penalty`、`fine_status`、`fine_iff`、`custody_iff`、`no_combination`、`pending_days` |
| 第78条第2款 `supervisorProjection` | 失职致未满16周岁的外国人非法居留，监护人或其他负有监护责任的人受警告，可并处不超过1,000元罚款。缺警告、附拘留或罚额不合均排除方案。两款的主体字段都指受罚人。 | `guardian_status`、`guardian_iff`、`causation` |
| 第86条 `immediateProjection` | 边检当场决定以500元为含本数上限。与第70、78条合验首日、十日及警告并罚。 | `daily_powers`、`combined_scope` |

`review.expected` 依次返回处罚方案、计入机关权限的决定、当场决定罚款分项的三值结果。例见模块末尾。警告并罚按分项检查第70条授权。若将后句限于单一罚种，并要求第86条覆盖整份决定，`singleMeasure.expected` 排除机构限额授权并保留一般机关权限。两种读法供复核。罚款分项通过不能证明整份决定都可当场作出。

例如，15周岁的外国人非法居留已查实，边检拟对监护人警告并罚500元，本章无特别规定。失职待核时，若因果已成立或仍待核，三项结果均待核。若已排除因果关系，即使失职待核，三项也均为否。

单处警告时，`onSiteFine` 为否只说明没有可按第86条核验的罚款。[《公安机关办理行政案件程序规定》（2020年修正）](https://www.nia.gov.cn/n741440/n741587/n1316094/n1459238/c1460750/content.html)第37条第1款第2项另列警告，适用时还须核实违法事实确凿等条件及第2款排除情形。本模型未判断这些程序条件，也未判断本法第87条的收缴条件。

金额以分计，日数为已核计罚日数。正额从1分表示，未并罚用 `none`。事实未定时保留未定，独立排除事由仍有效。特别规定已适用或待核时暂停默认权限判断。受罚身份、责任能力、因果、机关身份等须另核。未判断一般法减免、当场收缴、执行或救济。

复现时运行 `lake build CnLaw.Semantics.Administrative.ExitEntryAndPassport.StayDecision` 编译定理与合成案例。用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_058 --articles 70,78,86` 核对四款，追加正式 NormVerify 生成与核验。
