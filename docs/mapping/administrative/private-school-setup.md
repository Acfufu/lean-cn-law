## 民办学校直接申请、分类扶持与变更

模块 `CnLaw.Semantics.Administrative.PrivateEducation.Setup`，命名空间 `CnLaw.Semantics.PrivateEducation.Setup`。

[《中华人民共和国民办教育促进法》](https://hudong.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/202204/t20220421_620261.html)（`cn_04_040`），[第三次修正决定](https://wb.flk.npc.gov.cn/flfg/PDF/19c9edd3922e4e34af9cddb3c492e398.pdf)自2018-12-29公布施行。2026-12-18核对，未检出2026-08-28以后的修改或废止决定。教育部网页第13、15条统领句及第13条第1项用半角冒号，固定镜像 `lexifina/china-law@8cfb75cf/法律/民办教育促进法` 用全角。三处均节录至冒号前，所引主法片段与固定镜像一致。

表中“细则”指[《民办学校分类登记实施细则》](https://hudong.moe.gov.cn/srcsite/A03/s3014/201701/t20170118_295142.html)。2016-12-30为落款日，正文未明列施行日。仅按原称核登记路径，不判现实机构承继、第8条级别或唯一登记机关。该配套证明不计入主法登记。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 10 | 社会组织须有法人资格，个人须兼有政治权利和完全民事行为能力。无论举办者身份是否明确，学校一栏只反映学校自身的法人条件。 | `setup_sponsor_branches`, `setup_identity_pending`, `setup_school_status_eq` |
| 12 | 学历教育、学前教育、自学考试助学及其他文化教育查教育部门。以职业技能为主的职业资格培训、职业技能培训查人社部门。两路各核县级以上（含县级）及规定权限，后者另查抄送同级教育部门备案。混合业务分别核。职业培训路径已确认时，抄送一栏只反映实际抄送情况，否则为未定。 | `setup_approval_dual_scope`, `setup_copy_independent`, `setup_vocational_copy_eq` |
| 13 | 举办者向审批机关提交申办报告、身份及地址、资产来源与数额证明及产权说明。前三项齐备但缺捐赠协议及证明时，有捐赠校产则不齐，无则齐，性质不明则未定。 | `setup_preparation_components`, `setup_donation_uncertain` |
| 15 | 经筹设申请须有筹设批准书和筹设情况报告，另交章程、首届决策机构名单、学校资产有效证明及校长、教师、财会人员资格证明。 | `setup_after_preparation_iff` |
| 16 | 办学条件与设置标准决定能否直接申请。材料是否齐备只看第13条及第15条第3至5项。两项判断各自保留肯定、否定和未定。其余齐备时，缺筹设批准书只影响经筹设路径。 | `setup_direct_two_tests`, `setup_direct_eligibility_eq`, `setup_direct_materials_eq`, `setup_certificate_contrast` |
| 细则7、9 | 正式批准设立后，非营利性学校分别核民办非企业单位和事业单位条件，对应民政部门和事业单位登记管理机关。营利性学校核工商行政管理部门管辖。 | `setup_registrar_partition` |
| 47 | 民办学校适用国家规定的税收优惠。与公办学校同等的政策另看非营利性。未确认民办身份时两项未定。 | `setup_tax_distinction` |
| 51 | 新建或扩建时，非营利性学校按公办同等原则获用地优惠，划拨只是方式之一。营利性学校按国家规定供地。没有这两类建设项目仍可适用第47条同等待遇。 | `setup_land_routes`, `setup_tax_without_land` |
| 53 | 分立、合并均须先清算，再由理事会或董事会报审批机关批准。另查自受理起3个月内书面答复，高校也可在6个月内答复。无效日期、答复早于受理均未定。 | `setup_reorganization_steps`, `setup_reply_intervals`, `setup_reply_invalid` |
| 54 | 举办者提出，财务清算后经理事会或董事会同意，再报审批机关核准。核准不能补足提议或清算的欠缺。 | `setup_change_sequence`, `setup_change_no_substitution` |

每次核同一事项。未查清或证据矛盾的事实记未定，独立确定的必要条件缺失仍可否定合取。材料内容与有效性按项外核，材料齐备不推出批准。第53条按公历月加算，无对应日取月末，“内”含届满日，未计顺延或扣除。2023-08-31受理的高校申请，2024-02-29书面答复仍在期内，2024-03-01已逾期。

第54条不套用第53条期限。[《中华人民共和国民办教育促进法实施条例》](https://app.www.gov.cn/govdata/gov/202105/14/471349/article.html)（2021-09-01施行）第12条另规定变更协议及失去资格后的申请期限，第26条另涉决策程序，均未纳入。具体税额、供地决定及[既有学校终止时的出资者补偿或奖励](https://www.moe.gov.cn/jyb_xwfb/s271/201611/t20161107_287961.html)也不在本专题内。
