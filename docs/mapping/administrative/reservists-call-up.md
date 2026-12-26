## 迁居后要改登记吗？召集训练需要哪一级批准？

[《中华人民共和国预备役人员法》](https://tyjrswj.beijing.gov.cn/fwzl/yjyf/202301/t20230103_2889927.html)第30至33条。2022-12-30 通过，第65条规定自2023-03-01施行。[全国人大现行有效法律目录第15页](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15)列2022年通过版本。固定语料 `corpus/national/cn_04_078/articles` 第30条第1款“出国（境）”用全角括号，政府刊本用半角。引文按固定版。

模块 `CnLaw.Semantics.Administrative.Reservists.CallUp`，命名空间 `CnLaw.Semantics.Reservists.CallUp`。同一人、同一事项分别核对。报告和管理输出表示本款适用，名称含 Gap 或 Gaps 的输出表示对应要求有缺口。待核或矛盾事实用 `undetermined`。缺口不直接推出处罚、免责或召集无效。

| 条款 | 规则与事实链 | 核验 |
| --- | --- | --- |
| 30第1款 | 本人及时向部队报告。把“以及”读作并列，单有迁居或单有联系方式变化就触发。读作同时具备，重要事项和联系方式变化缺一不可。已迁居时，联系方式未变则后一列为否，变化待核则后一列待核。 | `personal_routes`、`report_readings` |
| 30第2款 | 所在单位和适用的乡镇人民政府、街道办事处及时报告县、自治县、不设区的市、市辖区人民政府兵役机关。分别承接前款两列情况，不以本人已报告为条件。严重违纪违法、失踪、死亡任一项成立，两列都触发。 | `move_reports`、`local_causes`、`missing_triggers_both`、`routing` |
| 30第3款 | 部队应与上述兵役机关建立相互通报制度并准确掌握动态。任一项明确欠缺即有缺口。 | `exchange_conditions` |
| 31 | 因迁居等原因确需变更登记地时，相关县、自治县、不设区的市、市辖区人民政府兵役机关须及时变更登记信息。已迁居且明确未及时更新，是否需要变更登记地待核时，缺口仍待核。 | `update_conditions`、`move_boundary` |
| 32第1、3款 | 部队通知本人，另通报所在单位和登记地兵役机关。后两者须协助。仅通知本人不能抵销漏报。无单位只排除单位一路。 | `notice_routes`、`assistance_conditions`、`training_routes` |
| 32第2款 | 单纯训练不触发本款。第26条第2款另由战区级以上军事机关根据需要确定年度军事训练时间。兼有战备勤务或非战争军事行动任务则须经战区级以上军事机关批准，含本级。查全且只有下级批准则有缺口。未查全或有层级不明记录且未发现合格批准时，批准情况待核。 | `approval_status`、`approval_threshold`、`approval_scope`、`approval_anywhere` |
| 32第4款 | 召集若明确允许8至10（含两端）报到，在指定地点10合格，11不合格，9到错地点仍不合格。 | `arrival_status`、`arrival_compliant_iff` |
| 33 | 实际参加上述任务等期间由部队按军队规定管理，不能用计划召集代替实际参加。 | `management_status`、`management_iff` |

“等”的范围、及时性、层级、通知事实、召集有效性和时间单位外核。倒置区间或缺时刻保留时间未定。每次只核一次报到，不自设统一期限。两种语法读法仅供复核。第36条征召另见 [服役专题](reservists-service.md)。本组没有独立救济程序。

### 复现

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_078 --articles 30 31 32 33
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.Reservists.CallUp
```
