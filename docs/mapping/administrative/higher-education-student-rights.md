## 学生资助、课外活动与毕业条件

模块 `CnLaw.Semantics.Administrative.HigherEducation.StudentRights`，命名空间 `CnLaw.Semantics.HigherEducation.StudentRights`。

[《中华人民共和国高等教育法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html)（`cn_04_035`）原法自1999-01-01施行。[第二次修正决定](https://hbj.nea.gov.cn/xxgk/fdzdgknr/hbjgfl/flwj/202311/t20231105_196016.html)自公布日2018-12-29施行。2026-12-18 核对北京市政府标为有效的文本，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/高等教育法` 一致。未检索到2026-08-28以后的修正，2026-11-06修改十五部法律的决定未涉及本法。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 54(2) | 家庭经济困难的高校学生可申请补助或减免学费。申请依据不代表批准。主体未核实或不适用时未决。 | `campus_aid_request_iff`、`campus_aid_scope` |
| 55(1) | 品学兼优、就读国家规定的专业、到国家规定的地区工作，任一即可列入奖励对象范围。 | `campus_award_routes` |
| 55(1)–(2) | 分别核对国家设立奖学金、勤工助学基金和贷学金。鼓励其他主体设立助学金不能替代这三项。 | `campus_fund_and_loans` |
| 55(3) | 申请与实际获得分开核实。双获时两种读法均触发义务。仅获贷学金或仅获助学金时，两种读法给出相反的确定结果。 | `campus_request_before_receipt`、`campus_aid_opposite_iff`、`campus_aid_either_result`、`campus_aid_both_result`、`campus_aid_disagreement` |
| 56(1) | 课余且不影响学业任务完成才符合参加社会服务或勤工助学的条件。是否触及禁限只看学业是否受影响。适用性未确认时两项均待核。 | `campus_activity_limits`、`campus_activity_harm`、`campus_activity_out_of_scope` |
| 57 | 校内组织团体与团体活动分开判断。活动须在法律法规范围内，服从学校领导和管理。适用性未确认时两项均待核。 | `campus_group_requirements`、`campus_group_location`、`campus_group_out_of_scope`、`campus_group_management_pending` |
| 58 | 思想品德合格且在规定年限内学完规定课程，另须成绩合格或修满相应学分。学分已满不能消除期限上的疑问。 | `campus_graduation_iff`、`campus_credits_and_term` |
| 20(1) | 高等学历教育发证须考虑修业年限、学业成绩等并符合国家规定。所在科研机构须获准承担研究生教育任务。机构类别不明时未决。即使符合毕业条件，具体发证方案仍可能待核。 | `campus_certificate_iff`、`campus_unknown_issuer`、`campus_graduate_certificate_pending` |
| 22(2) | 公民通过高等教育或自学达到国家学位标准，可向学位授予单位申请相应学位。实际授予另审。 | `campus_degree_request_iff`、`campus_self_study_standard` |

第55条第3款有一个待法学复核的问题。“相应”可理解为逐类对应，获得任一项即触发相应义务。若把“及”理解为须同时获得两项，仅获贷学金时本款就不触发。模型同时返回两种结果，不据此否定其他依据产生的义务，也不推定有毕业后服务约定。这里没有认定立法缺陷或实务分歧。

主体范围或材料一致性无法确认时，适用性记为未定。单项事实缺证也记为未定，其他已核事实仍可能决定结果。第58条采用个案适用的修业期限，不直接套用第17条基本年限。[《普通高等学校学生管理规定》](https://hudong.moe.gov.cn/jyb_xxgk/xxgk/zhengce/guizhang/202112/t20211206_585064.html)第68条规定自2017-09-01施行。在其适用范围内，第32条的学校毕业要求和发证安排、第44条的团体申请、批准、登记和年检须另核，本专题未计算这些程序。
