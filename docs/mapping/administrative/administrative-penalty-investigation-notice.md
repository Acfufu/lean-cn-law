## 行政处罚中的调查取证、决定书与送达

模块 `CnLaw.Semantics.Administrative.AdministrativePenalty.InvestigationAndNotice`，命名空间 `CnLaw.Semantics.AdministrativePenalty.InvestigationAndNotice`。

[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（`cn_04_026`）于 2021-01-22 修订公布，依第 86 条自 2021-07-15 施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=87972)标为现行有效。2026-12-19 核对，工信部全文中的下列引句与固定镜像 `lexifina/china-law@8cfb75cf/法律/中华人民共和国行政处罚法` 一致。检索 2026-08-28 以后的修改决定，未见本法有新修订通过。

调查是义务时，检查就一定获准吗？即使行政机关必须调查，如果检查没有必要，第 54 条的检查许可条件仍不成立。下表按程序分别核对，成立、否定和未定仅针对所列问题。

| 条款 | 场景与可检验的边界 | 定理 |
| --- | --- | --- |
| 52 第 1 款 | 已当场决定，当事人拒签才触发注明义务。已经注明消除遗漏，义务仍曾发生。未签收本身不能证明拒签。 | `onsite_refusal_omission` |
| 52 第 2 款 | 执法人员签名或盖章，任一即可满足签章要求。 | `onsite_officer_alternatives` |
| 54 第 1 款 | 行政机关发现应罚行为，且不属第 51 条可以当场作出的例外，必须全面、客观、公正地调查并收集有关证据。例外看资格，不能只看是否实际当场决定。普通程序中检查另须必要且符合法律、法规。 | `penalty_inquiry_exception`、`penalty_inspection_conditions`、`inquiry_without_inspection` |
| 55 第 1 款 | 调查或检查时，当事人或有关人员有权要求出示执法证件。是否出示未核时，拒绝权待核。确未出示即可拒绝接受，无须先提出要求。未判断主动出示义务的履行或阻挠行为。 | `penalty_credential_rights` |
| 56 | 证据可能灭失或以后难以取得，另经行政机关负责人事前批准，才可先行登记保存。一项风险成立即足以满足风险条件，另一项未核不妨碍判断。 | `preservation_risk_and_approval` |
| 56 | 已保存并已作出处理决定，按实际保存至决定依法计入的日数核对上限。“内”包含本数，6、7 日合限，8 日超限，缺计数待核。依第 85 条按工作日理解，起算和节假日由外部核定。合限不证明已及时处理。 | `preservation_counted_days`、`preservation_missing_count`、`preservation_adjacent_days` |
| 59 第 1 款第 4 项、第 2 款 | 普通程序处罚决定书应载明履行方式和期限。两项齐备仍须盖决定机关印章。当场决定书的执法人员签名规则不能替代此要求。 | `ordinary_performance_and_seal`、`penalty_distinct_marks` |
| 61 第 2 款 | 行政机关选择传真、电子邮件等方式，须当事人同意并签订确认书。只有同意且签订情况未核时，许可条件待核。 | `penalty_service_dual_consent` |

每项判断以表中主体和程序已核准为适用范围。相互矛盾或缺证的事实记为未定。例外成立不禁止调查，许可成立不代表已经实施。第 59 条其余记载事项、第 61 条第 1 款送达期限及公告送达问题均不在结论内。未推断处罚效力或认定法律缺陷。
