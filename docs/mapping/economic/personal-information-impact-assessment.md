## 哪些处理须事前评估，报告和记录能否合计保存三年？

模块 `CnLaw.Semantics.Economic.PersonalInformation.ImpactAssessment`，命名空间 `CnLaw.Semantics.PersonalInformation.ImpactAssessment`。

[《中华人民共和国个人信息保护法》第55、56条](https://www.cac.gov.cn/2021-08/20/c_1631050028355286.htm)，[2021年8月20日通过，11月1日起施行](https://wb.flk.npc.gov.cn/flfg/PDF/f67af9f12e1b4c83a998cf5a876ce0e4.pdf)。先核实本法适用及处理者身份。以一次已实施的处理为单位，判断本组义务。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 55 引句、第一至五项 | 处理敏感个人信息、利用个人信息进行自动化决策、委托或向其他处理者提供或公开、向境外提供、其他对个人权益有重大影响的个人信息处理活动，任一成立即触发。重大影响由外部核实，只限定第五项。全部排除时联合核查返回 none，未有肯定且仍有待核时保留待核。 | `required_iff`, `excluded_iff`, `audit_cases` |
| 55 第三项、56 第一款第一至三项 | 例如公开时即使其余事由未明，也须事前评估并记录处理情况。审查目的、方式等是否合法正当必要，权益影响及安全风险，措施是否合法有效且与风险相适应。看是否审查，结论可以不利。确认缺项优先于其他材料待核。 | `disclosure_gap`, `complete_iff`, `missing_iff` |
| 56 第二款 | 报告和记录各按实际连续保存的完整周年计算。向其他处理者提供时，报告保存九年也不能补足记录两年即销毁的缺口。两年仍在保存或时长不明待核，满三年达下限。两份材料都已停止保存时，年数合计恰好三年必有至少一份未达下限。 | `retention_term`, `anniversary`, `early_loss`, `pooled_three` |

起算点、连续性和各项事实由外部核实。未定表示证据待核或尚待期满，不认定违法。未推断三年后即可销毁、跨境许可或处罚。复查固定版引句和逐项记录可在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_064 --articles 55 56`。在模块末尾查看 `audit` 的对照算例。

与原处理链的一致性证明见 `CnLaw/Examples/PersonalInformationAssessmentAgreement.lean`。两边使用相同的已定事实和最终保存时长，未将结论扩展到待核证据。
