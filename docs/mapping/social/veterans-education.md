## 退役后能否复学、领取学历资助或参加免费培训

[《中华人民共和国退役军人保障法》第34至36条及第85条](https://www.mva.gov.cn/gongkai/zfxxgkpt/fdzdgknr/fgzc/202112/t20211224_54637.html)（`cn_06_026`）于2020-11-11通过，2021-01-01施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=24)列为2020年通过。2026-12-26对照退役军人事务部正文与仓库固定版。

模块 `CnLaw.Semantics.Social.VeteransProtection.Education`，命名空间 `CnLaw.Semantics.VeteransProtection.Education`。

一名入伍前在普通高校就读的学生于2023年3月1日退役。2025年2月28日复学，两种起算口径均在期内。若改到3月1日，只有次日起算仍在期内。到3月2日，两种口径都已过期。即使获准复学，尚未实际接受学历教育也不能据此确认第34条资助。第36条第一款的补贴年龄条件和第35条的复学期限都没有写入第36条第二款。仅凭逾期或达到退休年龄，不能断定无法参加免费培训，也不能保证具体班次必然录取。

| 条款与投影 | 可判定问题 | 定理 |
| --- | --- | --- |
| 34.1 `aidProjection` | 对已确认退役军人，逐项核实在读及国家资助条件。政策未定且在读为真时待核，确定未在读则本项不成立。 | `aid_and_plan`、`aid_denied`、`resume_and_aid` |
| 34.2 `recruitmentProjection` | 高校面向退役军人并有国家统筹安排支持的方案可采用单列计划、单独招生等方式。不能推出必须招考或个人获录取。 | `recruitment_iff` |
| 35.1 `schoolProjection` | 入伍前已录取未入学对应保留入学资格及入学，在读对应保留学籍及复学。服役状态、退役状态和日期分别取证。未知身份遇明确逾期，仍能排除本条限期路径。 | `prior_paths`、`separate_routes`、`admission_without_aid` |
| 35.1 | 退役日计入用 `some true`，次日起算用 `some false`，均含各自末日。口径未知用 `none`，仅采一致结果。缺日、无效日期待核。2024年2月29日退役，两种口径均至2026年2月28日。 | `calendar_iff`、`calendar_outside`、`calendar_missing`、`calendar_invalid`、`calendar_consensus`、`anniversary_split`、`leap_boundary` |
| 35.1 | 本校转专业另核有关规定。考研优惠的主体范围、报考资格、国家政策分开输入，不套用复学期限。 | `graduate_iff`、`other_policies` |
| 36.1 `resourceProjection`、`subsidyProjection` | 国家依托的教育资源含技工院校及其他资源。个人补贴要求查询日严格早于本人达法定退休年龄日，且有就业或创业需要。两种需要均排除时，即使缺日期也能排除本项。 | `subsidy_iff`、`subsidy_denied`、`subsidy_missing`、`age_split` |
| 36.2 `trainingProjection` | 核安置地政府是否按就业需求免费组织。对该培训考核合格者，缺相应证书或缺就业推荐均有待办。只知发证而推荐待核则未定。即使复学逾期且已达法定退休年龄，确认依需求组织后，是否免费仍决定组织义务的履行结果。免费情况不明则待核。 | `training_status`、`pending_iff`、`late_training_check`、`late_return_training` |

日期采用 `TimePeriod.Ymd` 两个日历年，缺对应日按月末处理。起算是情景参数。本组未裁定顺延、具体退休年龄、政策金额、证书对应关系或救济途径。矛盾证据按待核输入。否定仅排除所问依据。第35条抽取记录中的时间字段对应入学或复学。

复现时在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_026 --articles 34 35 36` 核对五款六条记录，再运行 `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Social.VeteransProtection.Education`。
