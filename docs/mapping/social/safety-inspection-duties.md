## 安全生产监督检查中，何时取缔、撤销批准或报告拒签？

模块 `CnLaw.Semantics.Social.SafetyInspection.FieldDuties`，命名空间 `CnLaw.Semantics.SafetyInspection.FieldDuties`。

[《中华人民共和国安全生产法》](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml)（`cn_06_016`），[2021-06-10 修正内容自 2021-09-01 施行](https://www.mem.gov.cn/hd/gzly/lyhf/202110/t20211013_399934.shtml)。[2026-11-06 修改决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html)自公布之日起施行，仅改动本法第 8 条第 1 款，与所引条文无关。2026-12-19 核对应急管理部正文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/安全生产法` 一致。

| 条款 | 规则与边界 | 证明 |
| --- | --- | --- |
| 62(2) | 应急管理部门须按分类分级要求制定年度监督检查计划并依计划检查。即便未依计划检查，只要发现事故隐患，仍应及时处理。 | `annual_hazard_independence` |
| 63(1) | 单位欠缺适用的批准或验收合格条件且擅自开展活动，负责行政审批的部门发现或接到举报后应立即取缔。仅收到举报而准入欠缺待核时，即使已查明擅自开展活动，取缔仍待核。部门称已发现违法事实但准入欠缺或擅自活动被否定时，取缔待核。 | `suppression_notice_routes`、`suppression_report_unverified`、`suppression_conflicting_discovery` |
| 63(1) | 单位曾依法取得批准，负责行政审批的部门发现其不再具备安全生产条件，应撤销原批准。发现事实待核时，不能单凭原批准确定撤销义务。 | `approval_loss_trigger` |
| 66(1) | 检查人员依法履职时，生产经营单位应配合。拒绝或阻挠任一成立即违反禁令。两者均无也不能证明已积极配合。 | `lawful_cooperation_test` |
| 67(2) | 安全生产监督检查人员执行检查任务时须出示有效行政执法证件。仅持有有效证件、未出示，未履行。出示有效证件也不能单独确定第 66 条的依法履职。 | `credential_display_test`、`credentials_alone_insufficient` |
| 68(1) | 被检查单位负责人拒签后，检查人员须记录拒签情况并向负有安全生产监督管理职责的部门报告。只记录未报告，未全部履行。缺签名本身不证明拒签。 | `signature_refusal_test` |
| 69(1) | 监管部门原则上联合检查。确需分别检查时，改查互通情况的义务与履行。必要性未核定时三项均待核，实际分开不能证明必要性。 | `separate_inspections_routes` |
| 66–68 | 依法履职、执行任务或负责人拒签分别为否或未定时，各自义务保留该状态，对应违反或履行待核。 | `inspection_conditional_assessment` |
| 62–63, 66–69 | 各条分别核定主体和关系。主体不符或未明，该项全部输出未定。 | `inspection_subject_unconfirmed` |

每次判断限同一事项、同一阶段。未核定或证据冲突的事实输入未定。否定仅针对所查条件。适用的准入要求和履职合法性由外部核定。本专题不判处罚、接报调查、实际处理是否及时、保密、通常签字程序或移送。第 65 条检查职权见[隐患处置专题](workplace-safety-duties.md)。
