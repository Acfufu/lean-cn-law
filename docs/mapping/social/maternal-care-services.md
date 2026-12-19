## 婚前和孕产期保健服务应当覆盖哪些事项？

模块 `CnLaw.Semantics.Social.MaternalInfantHealth.CareServices`，命名空间 `CnLaw.Semantics.Social.MaternalInfantHealth.CareServices`。

[《中华人民共和国母婴保健法》][law]（cn_06_011）自1995-06-01施行，2017-11-04[第二次修正][decision]，本版自2017-11-05施行。[全国人大现行有效法律目录][list]列明该版。截至2026-12-18，检索未见2026-08-28后另有修废。本专题所引北京市卫健委文本与固定镜像一致（`lexifina/china-law@8cfb75cf/法律/母婴保健法`）。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 7第1、2款 | 核对医疗保健机构为公民提供的服务。婚前卫生指导、卫生咨询和医学检查须齐备。仅有检查不能代替前两类。 | `premarital_service_scope_iff` |
| 11 | 受检本人对该次结果持异议，可申请医学技术鉴定。本人受检事实未确认时结论未定。申请依据不能证明已取得医学鉴定证明。 | `premarital_applicant_iff`、`premarital_applicant_pending` |
| 14第1、2款 | 医疗保健机构服务对象属育龄妇女或孕产妇即可，两类可重合。母婴保健指导、孕妇产妇保健、胎儿保健均确认时，整体结果取决于新生儿保健。 | `maternity_service_scope_iff`、`maternity_newborn_pending`、`maternity_newborn_status_of_eligible` |
| 20 | 妇女曾生育严重缺陷患儿时，夫妻双方均须在再次妊娠前到县级以上医疗保健机构检查，含县级。任一方受检时间或机构层级明确不符即否定。无明确欠缺但有待核项则未定。生育史未明则未定。 | `repeat_pregnancy_both_iff`、`repeat_pregnancy_late_exam`、`repeat_pregnancy_unknown_history`、`repeat_pregnancy_exam_negated_iff`、`repeat_pregnancy_exam_pending_iff` |
| 22 | 不能住院分娩时，须由同一名受过培训且具备相应能力的接生人员实行消毒接生。院外分娩本身不能证明不能住院。 | `delivery_safeguards_iff`、`delivery_scope_pending` |
| 23前段 | 医疗保健机构或家庭接生人员须依国务院卫生行政部门规定出具统一制发的出生医学证明。主体不在列、身份未明或同一主体兼记机构和个人，均未定。恰有一类身份成立时，程序或出证任一项明确不符即否定，无明确欠缺但有待核项则未定。 | `birth_certificate_compliance_iff`、`birth_certificate_negated_iff`、`birth_certificate_pending_iff`、`birth_certificate_other_actor`、`birth_certificate_conflicting_roles`、`home_birth_procedure_pending` |

第7、14条查机构提供的服务范围，不要求同一人在一次就诊中接受全部服务。各项具体内容依分项原文另核。身份、病史、检查时点、机构层级和程序事实由外部核定，缺证或矛盾记未定。否定只指所问要件不齐。第23条模型不判断个人能否独立签发，也未覆盖后段报告义务。

[实施办法][rules]（2023年修订）第14条明确婚检证明交给受检当事人。第32条另规定进一步确诊的申请手续，本模型仅核第11条的申请人与异议。第24条涉及家庭接生。第8、9、16至19条已有[医疗意见专题](maternal-infant-medical-advice.md)，第10条援引和第25至27条见[鉴定专题](maternal-infant-health.md)。

**登记衔接（未建模）**　[民法典第1049、1053条][code]分别规范登记与重大疾病婚前告知。[婚姻登记条例第8、9条][registration]（2025-05-10施行）未将婚检证明列为内地居民结婚登记的通用必交材料，也未列缺证为拒绝登记事由。本法第12条仍有持证文字，实施办法第10、16条仍涉及实行婚检地区的检查和查验。个案适用留待法学复核，不从服务或申请结论推断登记结果。

[law]: https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992827.html
[decision]: https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm
[list]: https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23
[rules]: https://www.fxqhm.gov.cn/content/2026/1090625.html
[code]: https://nmca.miit.gov.cn/zwgk/zcwj/flfg/art/2021/art_fa4b2d35db784827b280bc785e8df7d5.html
[registration]: https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202505/t20250508_4084522.html
