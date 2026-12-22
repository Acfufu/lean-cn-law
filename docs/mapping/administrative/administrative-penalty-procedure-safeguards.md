## 行政处罚调查中的程序要求、处罚效力与公开纠错

模块 `CnLaw.Semantics.Administrative.AdministrativePenalty.ProcedureSafeguards`，命名空间 `CnLaw.Semantics.AdministrativePenalty.ProcedureSafeguards`。

[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（`cn_04_026`）于2021-01-22修订公布，2021-07-15施行。[北京市国防动员办公室公布的版本](https://gdb.beijing.gov.cn/rf_zwgk/2024zcwj/2024_flfg/202406/t20240603_3701571.html)标注现行有效。2026-12-19 核对工信部全文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政处罚法` 一致。检索2026-08-28以后的修改决定，未查到本法有新修订通过。

| 条款 | 判断及边界 | 定理 |
| --- | --- | --- |
| 38(1–2) | 无依据或实施主体不具行政主体资格，任一足以致处罚无效。违反法定程序还须同时重大且明显。 | `penalty_invalidity_grounds` |
| 40 后句 | 将违法事实不清和全案证据不足分别输入。仅一项确定成立、另一项确定不成立时，两种读法对禁止处罚给出相反结果。 | `penalty_bar_readings_diverge`、`penalty_bar_outcomes` |
| 42(1) | 资格与一般人数违规分查。无法律例外时，1人不足，2人、3人均达人数要求。0人不能满足由合资格人员实施的要求。人数未知时，已知有人不合资格仍可否定资格合规。 | `penalty_staffing_count`、`penalty_staffing_threshold`、`penalty_staffing_missing` |
| 42(1)、38(2) | 仅1名合资格人员、法律无例外，且处罚有依据、实施主体适格时，人数违规仍须另查是否重大且明显。 | `penalty_understaffed_effect` |
| 43(1–2) | 直接利害关系单独足够，其他关系还须可能影响公正执法。回避义务看客观情况，申请权看当事人认识，两者可以不同。 | `penalty_recusal_tests`、`penalty_recusal_belief` |
| 43(3) | 当事人已申请时，查行政机关是否依法审查、是否已由负责人决定。决定前不停止调查，决定后本句不要求停查。 | `penalty_recusal_process`、`penalty_investigation_pending` |
| 46(2–3) | 单件证据须经查证属实且排除非法取得。即使通过这两项检查，也不能推出全案证据充分。 | `penalty_record_conditions` |
| 48(1–2) | 一定社会影响触发依法公开义务。实际已公开又被依法变更、撤销、确认违法或确认无效，才触发本款撤回信息和公开说明理由的义务。 | `penalty_disclosure_triggers` |
| 48(2) | 两项义务分别计算。第2、3个工作日完成合期，第4个工作日逾期。缺一项完成日数只让该项待核。 | `penalty_correction_days`、`penalty_correction_threshold`、`penalty_correction_missing` |

第40条的待复核问题是顿号如何连接两项。结合前句查明事实的要求，可分别检验每项障碍。若将后句理解为描述同一举证缺陷的两个累计条件，结果会改变。两种读法均待核，未认定实务中存在分歧。比如事实不清已确定、证据是否不足待核时，前者禁止处罚，后者待核。未触发某项禁止也不能推出允许处罚。

每次核对同案的行政处罚，未知保留待核，已足以决定结果的事实仍起作用。第42条法律另有规定时只排除一般人数违规，特别规则另查。第48条不从第38条事由推定已经确认无效。依第85条理解工作日，不含法定节假日。外部核定每次法定结果至两项实际完成时的计入日数，不推算日期，也不据完成日数缺失判断逾期。未作整条机器对照或法学定性。
