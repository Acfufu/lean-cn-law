## 交通警察何时应当回避，轻微违法何时可以放行

模块 `CnLaw.Semantics.Administrative.RoadTraffic.EnforcementSafeguards`，命名空间 `CnLaw.Semantics.RoadTraffic.EnforcementSafeguards`。

[《中华人民共和国道路交通安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html)（`cn_04_044`）于 2021-04-29 第三次修正，[修改决定](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html)自公布之日起施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/道路交通安全法` 一致。2026-12-19 检索全国人大及政府公开资料，未发现 2026-08-28 后通过的新版本。

| 条款 | 核验场景与结论 | 证明 |
| --- | --- | --- |
| 78(2) | 考核不合格即禁止上岗。未上岗时，禁令已适用但尚未违反。考核结果未核定时，禁令是否适用待定。 | `traffic_posting_prohibition`、`traffic_posting_breach`、`traffic_unposted_ban` |
| 80 | 实际执勤时逐项核实着装、标志、证件、警容、举止和指挥。任一项不符即未全部符合。即使六项全符合，也可能因考核不合格而违反上岗禁令。 | `traffic_duty_standards`、`traffic_failed_but_equipped` |
| 83(1.1–1.3) | 办案交警是当事人或当事人近亲属，或本人、其近亲属与本案有利害关系，均应回避。仅有其他关系时，是否可能影响公正决定结果。风险未明则待核，无此风险则本项不成立。 | `traffic_recusal_required`、`traffic_recusal_negative`、`traffic_other_relation_only` |
| 85(2) | 职责明确的机关收到检举或控告之一即须及时查处。另一种是否收到未明，不影响这项义务。 | `traffic_complaint_receipt` |
| 86(1) | 单位向交管部门直接或变相下达罚款指标均触犯禁令。交管部门以罚款数额考核交警另判。可以有变相指标而没有按金额考核。 | `traffic_quota_forms`、`traffic_appraisal_independent` |
| 87(1–2) | 违法应及时纠正。主体和违法行为均已确认，才判断轻微情形。情节轻微但影响通行时，纠正义务仍在，不能据本句放行。 | `traffic_correction_trigger`、`traffic_release_scope`、`traffic_minor_route` |
| 87(2) | 情节轻微且未影响通行，放行前须已指出违法行为并给予口头警告。已指出而警告待核时，程序适用已确定，放行条件仍待核。 | `traffic_release_steps`、`traffic_warning_pending` |
| 78、80、83、85–87 | 分别代入主体不符或身份未明，相关判断待核。第86条两组主体关系分别核实。 | `traffic_actor_unverified` |

第83条按同一案件核实，近亲属范围及关系对公正的潜在影响由外部判断。第85条只核查处义务，不以举报内容查实为前提，也不设固定日数。第87条分别核实两项行为在放行前是否完成，不判定两者之间的先后、是否实际放行或其他处罚。否定某项条件只排除相应依据，不能推出免责。
