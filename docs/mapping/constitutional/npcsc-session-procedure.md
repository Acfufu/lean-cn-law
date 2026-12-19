## 全国人大常委会议案提交与撤回、报告处理和质询答复

模块 `CnLaw.Semantics.Constitutional.NpcscRules.SessionProcedure` · 命名空间 `CnLaw.Semantics.NpcscRules.SessionProcedure`

[《中华人民共和国全国人民代表大会常务委员会议事规则》](https://www.hmo.gov.cn/2026/08/21/ARTIN8oeMqeizcyhnc952f5I260821.shtml) · `cn_02_012` · 2022-06-24 第二次修正 · [2022-06-25 施行](https://www.12371.cn/2022/06/25/ARTI1656154793786421.shtml)

2026-12-18 核对上述政府网站全文，所引文字与固定镜像一致（`lexifina/china-law@8cfb75cf/法律/全国人民代表大会常务委员会议事规则`）。

| 条款 | 事实与判断 | 证明 |
| --- | --- | --- |
| 19.1–3 | 一般会议提前9日不足，恰好10日合限，11日满足。临时召集只免提前量，提案时仍须同时提出文本和说明。提前量未知且未确认临时召集，时间判断未定。 | `npcsc_filing_cutoff`, `npcsc_missing_lead`, `npcsc_extraordinary_materials`, `npcsc_regular_filing` |
| 30 | 议案已列入议程，提案人在交付表决前要求撤回，且委员长会议同意，审议即行终止。仅提出请求不足。 | `npcsc_withdrawal_trigger` |
| 35.1 | 审议意见交办后，有关机关须研究处理并向常委会书面报告处理情况。口头反馈不足。 | `npcsc_feedback_written` |
| 35.2 | 已有决议且已报告执行情况时，比较决议所定截止日与报告日。前1日和当日合限，后1日超期。任一日期未核则未定。 | `npcsc_execution_cutoff`, `npcsc_execution_neighbors`, `npcsc_execution_missing` |
| 40 | 对国务院、国务院各部门、国家监察委员会、最高人民法院和最高人民检察院，均须在会议期间由至少10名常委会组成人员联名书面提出，并写明对象、问题和内容。任一条件明确不满足即否定，无否定但有未核项则待核。列外对象一律待核。 | `npcsc_petition_complete`, `npcsc_petition_neighbors`, `npcsc_petition_listed_iff`, `npcsc_petition_negated_iff`, `npcsc_petition_unverified`, `npcsc_unlisted_target` |
| 41 | 核对实际审议去向与委员长会议决定是否相符。交有关专门委员会与提请常委会会议审议须区分。 | `npcsc_review_choice` |
| 42.1–2 | 另核委员长会议决定的答复方式。两种会议上的口头答复均由受质询机关负责人作出。在专门委员会会议上答复，该委员会向常委会或委员长会议任一方报告即可。机关书面答复须负责人签署，并印发常委会组成人员和有关专门委员会，少一方即不足。 | `npcsc_answer_actor`, `npcsc_answer_mismatch`, `npcsc_report_alternatives`, `npcsc_written_distribution`, `npcsc_follow_up_routes` |
| 42.3 | 专门委员会实际审议时，提出质询案的组成人员可出席并发表意见。其他身份或场合不能据此款判定权限。 | `npcsc_participation_scope`, `npcsc_unknown_forum` |

第19条按开会日减提交日计算，负数表示会后提交。第35条用同一纪元的日序号，只查截止界限。日期、起算与顺延由外部核定。第33至35条未给工作报告统一的会前报送天数，专项工作报告会前20日征求意见、10日送交常委会及7日分发给组成人员的要求，另见[《中华人民共和国各级人民代表大会常务委员会监督法》第15条](https://rd.yj.gov.cn/col/col1339764/art/2026/art_65d4edc8a9cf4c8bbc1e22f07d86ea05.html)，本专题未建模。

委员长会议的决定未核或记录冲突，路径比对未定。后续手续按实际答复方式判断，常委会会议上口头答复不触发上述两类追加检查。未核事实不能当作否定，已知必要条件欠缺可单独排除该条件组合。各项判断均不决定会议或议案效力。
