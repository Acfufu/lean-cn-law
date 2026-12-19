## 未成年人从刑事办案到返校就业的保护

模块 `CnLaw.Semantics.Social.JuvenileReentry.Protection`，命名空间 `CnLaw.Semantics.Social.JuvenileReentry.Protection`。

[《中华人民共和国预防未成年人犯罪法》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2021/art_9e4015c0908a45d1ae98d0bc6bc95899.html)（`cn_06_013`），2020-12-26 修订，2021-06-01 施行。所引片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/预防未成年人犯罪法` 一致。核对至 2026-12-18，未检出 2026-08-28 后修改本法的决定。

逐次核对同一未成年人、同一环节。表中身份、所处阶段、同意、履行及歧视事实均由外部核实。未知不作否定。只判断所列条件，不能据此推出其他法律下无义务。

| 条款 | 适用条件与边界 | 定理 |
| --- | --- | --- |
| 51(1) | 公安机关、人民检察院或人民法院办理未成年犯罪嫌疑人、被告人的案件时，可自行社会调查，测评是否有实际需要、本人及法定代理人是否同意均不影响该许可。心理测评另需实际需要、本人同意和法定代理人同意。代理人意见未知时，即使另两项成立，测评许可仍待定。办案资格未确认时两项均待定。 | `juvenile_testing_consent`、`juvenile_survey_independent`、`juvenile_survey_permitted`、`juvenile_case_authority` |
| 53(1) | 拘留、逮捕、在未成年犯管教所服刑任一项成立，均须与成年人分别关押、管理和教育。只分开关押仍可能欠缺管理或教育。 | `juvenile_separation_failure`、`juvenile_custody_scope` |
| 53(1)–(2) | 单独接受社区矫正时须与成年人分别进行，不触发关押要求。前款任一情形下尚未完成义务教育的，公安、检察、审判、司法行政机关须与教育行政部门配合保障继续就学。 | `juvenile_schooling_scope`、`juvenile_community_only` |
| 55 | 社区矫正机构须告知安置帮教规定。矫正关系已确认时，告知缺口只取告知状态的三值否定，告知情况待核时缺口也待核。矫正关系未确认时，告知和配合两项均待核。另按就学、就业等每个问题查是否配合安置帮教工作部门，不能从问题尚未解决推定未配合。 | `juvenile_support_missing`、`juvenile_notice_independent`、`juvenile_notice_gap_eq_not`、`juvenile_support_unconfirmed_relation` |
| 56 | 未成年犯管教所通常提前通知父母或其他监护人按时接回。没有或无法查明时，提前通知原户籍所在地或居住地司法行政部门安排人员按时接回。两地均未按要求通知才确认替代通知缺项。能否转用该路径未定时，协助落实安置帮教仍有依据。 | `juvenile_pickup_switch`、`juvenile_pickup_uncertain`、`juvenile_pickup_omission` |
| 57(1) | 接受社区矫正或刑满释放均可触发。逐一核对父母或其他监护人、学校、居民委员会、村民委员会是否采取有效措施并协助司法机关及有关部门，任一缺失即有缺项。 | `juvenile_local_support_gap` |
| 58 | 两类未成年人各自依法享有复学、升学、就业等同等权利，任何单位和个人不得歧视。未命中明列领域且其他领域是否涵盖未核时，权利范围待定。录取或录用结果本身不能代替歧视认定。 | `juvenile_equal_scope`、`juvenile_open_field` |
| 63 | 仅沿第58条核对。歧视成立即有责令改正事由。处分另查所在单位或有权部门已责令、此后拒不改正及直接负责的主管人员或其他直接责任人员身份。未责令却报称拒改，或责任身份不符，个人处分待定。 | `juvenile_correction_ground`、`juvenile_discipline_conditions`、`juvenile_refusal_without_order` |

第56条只核管教所通知及协助职责，不判后续监护。事实尚未核实与经核实无法查明监护人有别。第63条按对本次责令的后续拒绝理解，不判具体管辖和处分种类。

[《中华人民共和国刑事诉讼法》](https://wb.flk.npc.gov.cn/flfg/PDF/da00605597e54c3099cf628755a26e67.pdf#page=30)第279条另涉调查，第280条第2款使用执行刑罚的表述，不能据第53条推断其他执行场所可混同管理。[《中华人民共和国未成年人保护法》](https://wb.flk.npc.gov.cn/flfg/PDF/c49809c4a0ef4721aa156972cc22f5e1.pdf)第113条第2款还涉及依法处罚后的不歧视保障。两法均未建模。学校管理与告知见[已有专题](juvenile-early-intervention.md)。
