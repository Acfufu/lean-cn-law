## 教师培训职责、地区补贴与待遇范围

模块 `CnLaw.Semantics.Administrative.Teachers.TrainingBenefits`，命名空间 `CnLaw.Semantics.Teachers.TrainingBenefits`。

[《中华人民共和国教师法》](https://www.gjxfj.gov.cn/gjxfj/fgwj/flfg/webinfo/2014/05/1601761496653503.htm)（`cn_04_020`）自1994-01-01施行，[修正决定](https://www.caac.gov.cn/XXGK/XXGK/FLFG/201601/t20160112_26500.html)自2009-08-27施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/教师法` 一致。[2026-10-16国务院常务会议](https://czt.xinjiang.gov.cn/xjczt/c115019/202611/374e8e6c905248ba9bb049b7c6fd7370.shtml)原则通过修订草案并决定提请审议。截至2026-12-18，未查到全国人大常委会已通过新版或另行修改本法的决定，以下采用2009年修正版。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 19 | 各级人民政府教育行政部门、学校主管部门和学校按职责分别核查。即使制定了规划，学校缺少业务培训，整体仍不满足。还须有思想政治培训和多种形式。共同办班如何归属另核。 | `training_roles_complete`、`school_professional_training_missing` |
| 21 | 对人民政府的措施，少数民族地区、边远贫困地区都要查培养和培训。政府身份未确认则未定。 | `regional_teacher_measures` |
| 40.1.3 | 同一人在所列6类机构中任一类任教即可认定为本法的中小学教师。全部排除才否定。“其他教育机构”按第40条第1款第2项另核。 | `teacher_setting_exists`、`teacher_settings_all_excluded` |
| 26 | 中小学教师或职业学校教师任一身份成立，即列入教龄津贴和其他津贴的对象范围。两项各列一次。两种身份均排除时两项均否，尚无身份成立且仍有身份待核时两项均待核。具体项目、发放条件和金额另核。 | `allowance_teacher_routes`、`allowance_scope_exact` |
| 27 | 对地方各级人民政府的补贴，个人到上述任一类地区从事教育教学即可满足地点和工作要求。教师身份独立成立时无需再查毕业学历。仅走毕业生路径时，中专以上含中专本级，学历是否达标未核则该路径未定。 | `teacher_subsidy_criteria`、`teacher_subsidy_degree_independent`、`graduate_subsidy_threshold`、`graduate_subsidy_any_destination`、`teacher_subsidy_negated_iff`、`teacher_subsidy_undetermined_iff` |
| 28.2 | 相关县、乡人民政府为农村中小学教师解决住房提供方便。农村幼儿园教师在内。若已排除全部6类任教关系，职业学校教师仍在津贴范围内，却不满足本款身份条件。若无一确认且仍有待核，身份未定。 | `rural_teacher_housing_criteria`、`kindergarten_housing`、`vocational_allowance_housing`、`housing_teacher_pending` |
| 29.1 | 医疗待遇与当地国家公务员同等、定期体检、因地制宜安排休养须分别落实。 | `teacher_health_measures` |
| 29.2 | 医疗机构提供就医便利还要查教师是否属当地。所查主体未确认为医疗机构时，职责未定。 | `local_teacher_access`、`teacher_access_scope_pending` |

按同一人、同一任教关系核查住房条件，不能把不同岗位的农村属性与学校类别拼接。证据冲突未解时相应事实记为未定。对象条件不满足只说明该条依据不足，不能排除其他保障。第19条未列经费分担，[《中小学教师继续教育规定》](https://hudong.moe.gov.cn/jyb_xxgk/xxgk/zhengce/guizhang/202112/t20211206_585098.html)第13条另有规定，未纳入计算。聘任与考核见[资格与考核专题](teacher-qualification-review.md)，平均工资见[工资保障专题](teacher-rights-duties.md)。
