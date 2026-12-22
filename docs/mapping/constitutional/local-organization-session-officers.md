## 地方人大会议由谁主持，人事决定还需哪些手续

模块 `CnLaw.Semantics.Constitutional.LocalCongress.SessionOfficers`，命名空间 `CnLaw.Semantics.LocalOrganization.SessionOfficers`。

[《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》](https://wb.flk.npc.gov.cn/flfg/PDF/44f2b4433377411b91c4ea4e29ef34df.pdf#page=3)（`cn_02_001`）于2022-03-11第六次修正并公布，[自2022-03-12施行](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/8327509/index.html)。2026-12-19核对全国人大常委会公报第274–275页，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/地方各级人民代表大会和地方各级人民政府组织法` 一致。检索2026-08-28以后修改决定，未见本法新修正。

| 条款项 | 判断与边界 | 定理 |
| --- | --- | --- |
| 11(1)(6) | 县级以上地方人大选出本级检察长即须报批。报送、上一级检察长提请、该级人大常委会批准均须具备，次序颠倒也不齐备。 | `chief_election_steps`、`chief_review_incomplete`、`chief_election_outside` |
| 12(1)(6)、18(1) | 乡、民族乡、镇人大选本级主席或副主席。即使由本级人大选出，非本级代表仍不符合。区划或职务不明则待核。 | `township_elector_and_deputy`、`township_election_missing` |
| 13 | 只核县级以上地方人大罢免由它选出的检察长。原选举归属未确认则待核。罢免须另行报批，单有批准记录不能补足本次提请。 | `chief_removal_scope`、`chief_removal_fresh_submission` |
| 15 | 县级以上含县级。召集者须是人大常委会且属本级。层级范围未确认，召集与两种主持均待核。 | `local_convener_identity`、`local_session_scope` |
| 17(1)–(3) | 预备会议由本级人大常委会主持，每届首次还须是上届。已知为本级常委会但非上届、首次与否不明时待核。大会由主席团主持。 | `preparatory_first_session`、`local_chairs_distinct` |
| 18(1) | 乡级人大须设主席。副主席可不设，设时含两端。设主席时副主席职数为0、1、2均合限，3超限。职数未知且明确未设主席仍不符合。 | `township_plan_scope`、`township_plan_limit`、`township_plan_edges`、`township_plan_unknown` |
| 18(2) | 两职均不得兼任国家行政机关职务。兼任触发向本级人大辞去本人相应职务的义务。履行后原义务曾触发，待履行状态消失。 | `township_resignation_pending`、`township_resignation_missing` |

每次核同一案件或会议。具体机关身份、代表资格、实际行为和先后顺序由外部核定。事实分成立、否定、未定，证据相互冲突的事实填未定。适用范围不明或不符时不下个案结论。范围内若已有必要条件明确不成立，其余事实未定也不能使组合成立。

第11、13条的第二项输出表示事由已发生且本次报批齐备。事由未发生时该项为否，不能据此认定违反程序。第17条只核明示主持条件，不判断机构存续。第18条查拟设职数，不以实际缺员代替设置方案。未判断任免效力、辞职是否获接受或自动去职。会议人数、联名门槛和任期由既有专题另核。本表只登记所列问题，不主张整条均已验证。
