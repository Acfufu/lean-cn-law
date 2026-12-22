## 行政处罚执行中的票据、救济与监督

模块 `CnLaw.Semantics.Administrative.AdministrativePenalty.ExecutionSafeguards`，命名空间 `CnLaw.Semantics.AdministrativePenalty.ExecutionSafeguards`。

[《中华人民共和国行政处罚法》](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b19dcd23188b43bead02bf3a04c316b1.html)（`cn_04_026`）于2021-01-22修订公布，依第86条自2021-07-15施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至2026-08-28列此版。2026-12-19检索全国人大网和政府网站，未检出此后通过的修订、修改或废止决定。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政处罚法` 一致。

复议期间，行政处罚可以仍在执行，同时当日不计加处罚款。判断前者要查有无法律例外，判断后者要查这一天是否落在救济期间。

| 条款 | 核验范围与边界 | 证明 |
| --- | --- | --- |
| 70 | 行政机关或其执法人员实际当场收缴罚款即负出具义务。已向当事人出具省级政府财政部门统一制发的专用票据，即使国务院财政部门来源未核，也足以认定履行。 | `penalty_receipt_performance`、`penalty_receipt_one_source` |
| 73(1) | 不服决定的当事人申请复议或提起诉讼，排除法律另有规定后适用不停止执行的一般规则。例外成立时另查具体效果。 | `penalty_execution_default` |
| 73(3) | 当日处于当事人申请的复议或提起的诉讼期间之一即排除计算。仅有申请记录不能证明当日仍在期间内。 | `penalty_pause_union`、`penalty_review_coexistence` |
| 74(1) | 依法没收的非法财物应依法销毁时，排除一般处置义务。否则按国家规定公开拍卖或按国家有关规定处理均可。两途径均未采用才肯定有义务而尚未履行，不判逾期。 | `penalty_property_routes`、`penalty_destruction_exception`、`penalty_disposal_outstanding` |
| 75(2) | 公民、法人或其他组织就行政机关实施处罚申诉或检举，行政机关均应认真审查。是否发现错误未明，审查义务仍成立，该途径的主动改正义务待核。未匹配主体时两项均待核。 | `penalty_unknown_informant`、`penalty_oversight_triggers`、`penalty_review_before_correction` |
| 84 | 外国人、无国籍人、外国组织在我国领域内违法且应受行政处罚，法律无另行规定时据此适用本法。主体不明或范围外均待核，不能据此免责。 | `penalty_unmatched_party`、`penalty_foreign_basis` |
| 85 | 本法规定的2、3、5、7日计工作日，排除法定节假日。日历缺失或冲突时待核。4、6日等未列期间不由此推定为自然日。 | `penalty_short_days_exact`、`penalty_unlisted_days`、`penalty_calendar_credit` |

按同一事项分别取证，矛盾证据记为未核。一个充分条件已成立时，另一途径未核不妨碍判断。第70条只查义务和履行，拒缴条件见 `OnSiteFine`。第73条不判限制人身自由处罚的暂缓执行，不重复 `LateSurcharge` 的金额计算。第85条用内核日历分类，不算起止日，也不重算 `Hearing` 的听证期限。第86条只作版本依据。
