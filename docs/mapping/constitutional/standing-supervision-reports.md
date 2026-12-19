## 专项工作报告、执法检查与备案审查中的交办程序

模块 `CnLaw.Semantics.Constitutional.StandingSupervision.Reports`，命名空间 `CnLaw.Semantics.StandingSupervision.Reports`。

[《中华人民共和国各级人民代表大会常务委员会监督法》](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3737349.html)（`cn_02_039`）依[主席令第三十九号](https://www.12371.cn/2024/11/09/ARTI1731114953795757.shtml)于 2024-11-08 修正施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/各级人民代表大会常务委员会监督法` 一致。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 14 | 会前办事机构汇总并交办意见，承办机关研究并在报告中回应。只汇总不足。 | `oversight_preparation_iff` |
| 15(1)–(2) | 征求意见、修改后送交常委会、发给组成人员分别至少提前 20、10、7 日。以会议日减行为日，倒数指定日计入，少 1 日不合，早 1 日合限。日期未核不填零。 | `oversight_lead_times`、`oversight_missing_days`、`oversight_lead_edges` |
| 15(1)–(2) | 合查同一流程另需顺序证据。同日可有先后。提前 20、21、7 日虽各自合限，却与顺序正确的记录矛盾，合查未定。 | `oversight_meeting_sequence`、`oversight_reversed_dates` |
| 16(1) | 人民政府、监察委员会、人民法院或人民检察院负责人可直接报告。委托有关部门负责人报告的明示依据只及人民政府。 | `oversight_presenter_paths` |
| 17(1) | 交办审议意见并研究处理后，办事机构送有关专门委员会或常委会有关工作机构征求意见，再向常委会书面报告。 | `oversight_special_reply` |
| 36(1) | 检查结束后，检查组及时提出报告，由委员长会议或主任会议决定提请审议。 | `oversight_inspection_referral` |
| 36(2)(1)–(2) | 实施评价、执法问题、改进执法建议、修改完善法律法规建议缺一不可。 | `oversight_inspection_contents` |
| 37(1) | 相比第 17 条，交办时还须附执法检查报告。漏交报告不能由后续书面答复补足。 | `oversight_inspection_reply`、`oversight_missing_inspection` |
| 17(1)、37(1) | 另查是否作出决议并按决议期限报告执行情况。无决议不推定逾期。记录同时称无决议和已按期执行报告时，该项未定。 | `oversight_resolution_period` |
| 43 | 经审查认为抵触且制定机关不予改废，改废必要性未核时，两种读法分别得到提出义务成立、未定。确认必要性后均成立。未满足不予改废条件时两者均不触发。 | `oversight_review_triggers`、`oversight_review_scope`、`oversight_no_refusal` |
| 43 | 撤销、要求改废、由全国人大常委会作法律解释的议案或建议至少一种，另查委员长会议决定提请审议。 | `oversight_review_referral` |
| 44 | 核验通过后，移送义务只取决于审查要求或建议是否应由其他机关处理。应移送却未送或迟送，义务仍成立。已送且及时才算履行，履行事实无否定但有缺证时待核。核验未通过时两项均待核。 | `oversight_transfer_steps`, `oversight_transfer_duty_status`, `oversight_transfer_duty_iff`, `oversight_transfer_timely_iff`, `oversight_transfer_timely_negated_iff`, `oversight_transfer_pending` |
| 17、37、43、44 | 承办、审查或移送主体不适格、材料有冲突时，以核验未通过输入，相关判断未定。 | `oversight_invalid_record` |

主体、层级、对象、材料一致性和实际先后由外部核实。提前量用有符号整数日，会议当日为 0，不推算节假日。第 17、37 条第一款未给研究处理情况书面报告统一日数。“及时”与决议期限是否满足均须另取证。

**待法学复核**　第 43 条只及最高人民法院、最高人民检察院具体应用法律的解释。按逗号分隔，“需要修改或者废止”可就近限定合宪性、合法性问题，也可统摄抵触分支。[完善和加强备案审查制度的决定第十四项](https://www.12371.cn/2023/12/30/ARTI1703899568090547.shtml)另以未按书面审查意见或处理计划改废为条件，不能仅据此确定修饰范围。两种读法均不直接判定撤销。未认定立法缺陷。
