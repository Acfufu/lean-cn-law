## 机构变动时的档案移交、电子档案接收与安全监督

模块 `CnLaw.Semantics.Administrative.Archives.TransferSecurity`，命名空间 `CnLaw.Semantics.Archives.TransferSecurity`。

[《中华人民共和国档案法》](https://www.saac.gov.cn/daj/falv/202006/79ca4f151fde470c996bec0d50601505.shtml)（`cn_04_011`，2020-06-20 修订，2021-01-01 施行）。所引法律原文与固定镜像 `lexifina/china-law@8cfb75cf/法律/档案法` 一致。备份义务另据[《电子档案管理办法》](https://www.saac.gov.cn/daj/xzfgk/202412/41b270e9dfc44f48a09adcc5f4fe8296.shtml)（国家档案局令第22号，第38条规定自 2024-11-01 施行）。

| 条款 | 条件、效果与边界 | 定理 |
| --- | --- | --- |
| 16 | 所列组织发生机构变动、撤销、合并等情形时，移交义务即已触发，另查是否按规定向有关单位或档案馆移交。主体未确认时，义务与履行均待核。 | `archives_change_delivery`、`archives_change_unverified`、`archives_change_trigger` |
| 38 | 传统载体档案已数字化而原件未妥善保管，才确认本句的保管缺口。 | `archives_original_gap` |
| 39(1) | 逐条通道检查。网络和存储介质都须满足安全管理要求。仅知使用存储介质，安全性仍待核。 | `archives_secure_channel`、`archives_medium_security` |
| 39(2) | 接收馆须检测并确保真实、完整、可用、安全。即使通道合规，未检测仍不满足本款。 | `archives_reception_requirements`、`archives_transfer_without_test` |
| 39(3) | 档案馆可对重要电子档案异地备份。办法第27条第1款适用时还负有该义务，适用性未确认时保留许可，义务待核。 | `archives_offsite_scope`、`archives_backup_duty`、`archives_backup_unresolved` |
| 42(1.5) | 主管部门有法律或行政法规依据、受检单位在范围内时，可以检查档案信息化建设或信息安全保障。仅核第5项。 | `archives_inspection_power` |
| 44 | 单位发现自身隐患须及时补救、消除隐患。发生损毁、泄露等情形须及时向主管部门报告。两项义务可以并存，单位身份未确认时两项均待核。未发现隐患也可能发生泄露，其他应报告事件未查清时不能仅凭无损毁、无泄露排除报告。 | `archives_incident_report`、`archives_hazard_only`、`archives_leak_without_prior_finding`、`archives_remedy_trigger`、`archives_response_unverified` |
| 45 | 主管部门发现所列单位有隐患就应责令限期整改，无须已发生损害。另查命令是否尚未发出。主体或对象不符时两项待核。 | `archives_order_pending`、`archives_order_wrong_actor`、`archives_order_before_damage`、`archives_order_trigger` |
| 46(2) | 结合第1款，档案主管部门或有关机关接到档案违法行为举报应及时依法处理。另查是否欠缺及时依法处理。两种机关身份均未确认时，两项均待核。 | `archives_complaint_gap`、`archives_complaint_receipt`、`archives_complaint_trigger`、`archives_complaint_unverified` |

每次核同一主体、档案和事项。单位资格、移交是否符合规定、重要性、检查依据、隐患发现及处理是否及时依法均由外部核实。未核事实保留未知，否定仅指所查条件。第44条的事故报告和第46条的违法举报分别判断。第45条未给出统一整改天数，本专题不推算届满日或处罚。

[既有档案管理专题](archives-administration.md)已处理普通移交期限和调整、买卖与出境、电子档案效力及根据违法线索查阅材料。本专题不重复登记。法律允许异地备份与办法在适用范围内要求备份可以并存。
