## 义务教育中，教师工资和特教经费达到同一比较水平够不够？

模块 `CnLaw.Semantics.Administrative.CompulsoryEducation.TeacherFunding`，命名空间 `CnLaw.Semantics.CompulsoryEducation.TeacherFunding`。

[《中华人民共和国义务教育法》](https://wb.flk.npc.gov.cn/flfg/PDF/d7b6432843a84794ad1d8007f529d708.pdf)（`cn_04_008`）依[主席令第 22 号](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/7106187/index.html)于 2018-12-29 第二次修正并施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列至该版。2026-12-18 检索 2026-08-28 后的修改、废止决定，未发现更新。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

逐句核对全国人大常委会公报网页提取文本，第 49 条另核[教育部文本](https://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/202110/t20211029_575949.html)。公报网页提取结果为“非法收费”，未核实公报版面。模型采用教育部的“非法收取”。所用引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/义务教育法` 一致。

| 条款 | 适用条件与边界 | 证明 |
| --- | --- | --- |
| 2.3 | 实施义务教育，收取学费或杂费任一项即触及禁令。 | `compulsory_fee_trigger` |
| 30.1–2 | 教师资格与职务分查。核对归一后的职务类别是否为初级、中级或高级。职务未核定仍可查资格，已列职务也不能补足资格。 | `teacher_rank_separation` |
| 31.2 | 比较同期、同口径教师与当地公务员的群体平均工资。总额以分计，交叉相乘避免取整。教师均值达到或超过当地公务员均值即达标，低于该均值即使不足一分也不达标。任一组资料缺失或人数为零则未决。 | `teacher_mean_exact`、`teacher_mean_negated_iff`、`teacher_mean_missing`、`teacher_mean_fen` |
| 31.3 | 特殊教育教师享有特殊岗位补助津贴。工作地属于民族地区或边远贫困地区即可享有艰苦贫困地区补助津贴。两项独立判断，可同时成立。两类地区均排除才否定地区津贴，均未确证且尚有待核项时保留未决。教师身份不符或未明时，资格、职务和津贴均未决。 | `teacher_special_allowance_eq`、`teacher_area_allowance_eq`、`teacher_allowances_both`、`teacher_scope_unconfirmed` |
| 42.2 | 国务院和地方各级人民政府须纳入预算，按编制、工资、学校建设、学生人均公用经费及其他适用标准及时足额拨付。其余条件满足时，其他标准待核则未决，足额但迟拨仍不达标。未识别为本款主体时不评价履行。 | `school_financing_complete`、`school_funder_unverified`、`school_financing_open` |
| 43.3 | 特教学校（班）的学生人均公用经费标准须严格高于普通学校。相等或低于普通学校标准均不达标，缺任一标准则未决。 | `special_school_strict`、`special_school_rate_negated_iff`、`special_school_rate_fen`、`special_school_rate_missing` |
| 49.1 | 对任何组织或个人，侵占、挪用义务教育经费任一项触及第一组禁令。向学校非法收取或摊派费用另查。即使前两项均被否定，摊派仍触及后一禁令。 | `school_fund_prohibitions`、`school_levy_independent` |
| 62.1 | 社会组织或个人依法举办的民办学校实施义务教育，先查民办教育促进法。仅在该法未规定所查事项时适用第 2 条。主体或实施条件不明、不符，已有专门规定或其有无待核，本法收费判断均未决。 | `private_school_fee_priority`、`private_school_fee_reserved` |

工资比较不设个人最低工资。仅有农村任教事实不足以确认两类工作地，地区属性待核时保留未决。模型不计算津贴合发金额。拨款标准、时点和足额性须外部核定，不从人均标准反推拨款总额或工资实际发放。

仅核同一事项，证据冲突或不足的事实按未决输入。除第 62 条的适用顺序外，均以本法适用于所查事项为前提。第 49 条没有单列“克扣”。学校向学生违规收费与退费见[学校管理专题](compulsory-school-management.md)第 25、56 条。
