## 职业教育的办学范围、学生待遇与证书用途

模块 `CnLaw.Semantics.Administrative.VocationalEducation.StudentAccess`，命名空间 `CnLaw.Semantics.VocationalEducation.StudentAccess`。

[教育部公布的《中华人民共和国职业教育法》](https://hudong.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/202204/t20220421_620064.html)（`cn_04_029`）于2022-04-20修订，2022-05-01施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/职业教育法` 一致。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

| 条款 | 事实与判断 | 证明 |
| --- | --- | --- |
| 68 | 境外组织或个人在境内举办职业学校或职业培训机构，法律、行政法规均无特别规定才确认该事项适用一般规则。任一另有规定就该事项让位。 | `offshore_default_iff`、`offshore_override_iff` |
| 15(4) | 企业须符合条件并遵循教育行政部门统筹规划。层次相应只解决实施教育的要求，学分课程还须另查是否纳入人才培养方案。企业身份已核实后，资格或规划任一被否，两项均否。共同条件待核时，各项仅在自身条件被否时才被排除。 | `enterprise_dual_permission`、`enterprise_course_independent`、`enterprise_permission_components_iff`、`enterprise_subject_unverified`、`enterprise_common_denied`、`enterprise_common_pending` |
| 42(1) | 分别查符合国家条件却未获减免、借介绍工作或安排实习实训等名义违法收费。收费名义已明而违法性待查，后一项仍未定。符合减免条件但履行待查，即使已排除借名收费，减免缺口仍待核。 | `vocational_fee_tests`、`placement_charge_pending`、`vocational_fee_status` |
| 52(3) | 按规定从事业收入或学费收入提取资金，还要用于奖励和资助学生。两项都满足，仍可能漏给学生减免。 | `student_allocation_iff`、`allocation_cannot_replace_relief`、`student_allocation_negated_iff` |
| 51(1) | 直接接受职业学校教育者须达到学业要求并通过学校考核。职业资格或技能等级另查专门机构符合国家规定且相应考核合格。通过学校考核仍可能未通过后一考核。学业已达标但学校考核结果待查，取得条件仍待核。 | `school_award_conditions`、`specialist_assessment_iff`、`distinct_vocational_assessments`、`school_award_status`、`specialist_award_status` |
| 51(2) | 学业、培训、职业资格、职业技能等级四类证书逐类查持有与国家规定的使用条件。只持培训证书且该用途只认可职业资格证书时，这两类均不能据此确认凭证作用。 | `occupational_evidence_same_kind`、`credentials_not_interchangeable`、`vocational_evidence_negated_iff` |
| 53(1) | 职业学校学生与同层次普通学校学生比较。升学、就业、职业发展任一方面机会不平等即有差距。三项均无差距时，其他涵盖方面仍能改变结论。对照不符则未定。 | `vocational_opportunity_gap_iff`、`vocational_comparator_missing`、`unlisted_opportunity_matters`、`vocational_opportunity_negated_iff` |

主体不符或未核实，模型不作个案判断。缺证或相互冲突的同一事实记为未定。资格、适用的特别规定、提取比例是否达标、收费违法性与机会差距由外部核实。第52条第3款没有给出统一比例。凭证作用不保证录用，机会平等不保证结果相同。

设立条件与审批、专门招生和招聘障碍见 `SchoolEnterprise`。第34条第2款转引国家有关规定，本专题不推定统一登记手续。实习保障和禁令见 `PublicServices.Education` 与 `SchoolEnterprise`。培训证书取得和学分转化见 `TrainingPathways`。
