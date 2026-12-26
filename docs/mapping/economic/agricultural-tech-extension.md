---

## 农业技术推广法：机构岗位比例、人员准入、推广边界与资金责任

[《中华人民共和国农业技术推广法》](https://flk.npc.gov.cn/)（`cn_05_014`，1993-07-02 通过并公布施行；2012-08-31 第一次修正、2013-01-01 施行；2024-04-26 第十四届全国人大常委会第九次会议以中华人民共和国主席令第二十四号第二次修正并自公布之日起施行）。
本专题采用 `2024-04-26` 现行有效文本（2024 年修正仅调整第9、19、23条第2款中的部门名称，本模块覆盖的第13、14、21、22、24、28、36、37、38条与 2012 年修正文本逐字一致；已对照官方发布文本与仓库固定镜像 `lexifina/china-law@8cfb75cf` `法律/农业技术推广法/第*.md`，无异文）。
模块及命名空间为 `CnLaw.Semantics.Economic.AgriculturalTechExtension.StaffingAndLiability`（[源码](../../../CnLaw/Semantics/Economic/AgriculturalTechExtension/StaffingAndLiability.lean)）。逐款原文、解释、明列映射与外部事实均在模块内以 `@[legal_source]`、`@[legal_model]` 与 `LegalModel.EnumerationMapping` 绑定。

| 条款 | 判断范围与关键边界 | 公开定理 |
| --- | --- | --- |
| 第13条第2款 | 国家农业技术推广机构专业技术岗位最低比例：乡镇 100%、县级 ≥ 80%、其他国家机构 ≥ 70%。总岗位数为 0 或专业技术岗位数大于总岗位数时 fail-closed 返回 `none`；有效岗位表按精确整数交叉相乘校验并具层级单调性。 | `post_ratio_compliant_none_iff`、`post_ratio_compliant_some_true_iff`、`post_ratio_monotone_in_tier` |
| 第14条第2款 | 仅适用于地区归属已核定的情形。`area = none` 表示已确认不属于三类特殊地区，归属未查明时不得传入 `none`。新进专业技术人员一般路径须同时满足“大专以上有关专业学历”与“县级以上有关部门专业技术水平考核”；自治县、民族乡和国家确定的连片特困地区经省级有关部门批准可聘用中专有关专业学历或其他相应专业技术水平人员。针对“特例是否一并豁免县级以上考核”并列建模读法 A（文义独立）与读法 B（体系限缩），并证明分歧定理。 | `hire_eligibility_dual_iff`、`non_special_area_readings_agree`、`special_area_exam_waiver_divergence` |
| 第21条、第36条 | 推广农业技术须在推广地区经试验证明同时具有先进性、适用性和安全性；向农业劳动者或农业生产经营组织推广未经试验证明三性之一（或未在推广地区试验）的技术并造成损失的，承担赔偿责任。澄清第36条否定列举中“或者”与第21条合取的德摩根对偶关系（呼应全网初筛线索 `c871a7d06914`）。 | `trial_proven_iff`、`unproved_tech_compensation_iff`、`missing_safety_alone_triggers_compensation`、`unproved_tech_compensation_status` |
| 第22条第3款、第37条 | 农业劳动者和农业生产经营组织自愿应用农业技术，任何单位或个人不得强迫；强迫应用造成损失的，依法承担赔偿责任，且独立于该技术是否已通过第21条三性试验。 | `coerced_application_compensation_iff`、`coercion_liability_independent_of_trial_proof` |
| 第24条第1款、第2款 | 国家农业技术推广机构履行第11条公益性职责向农业劳动者、农业生产经营组织推广农业技术须实行无偿服务（与第2款有偿服务互斥）；国家机构以外单位及科技人员采用技术转让、技术服务、技术承包、技术咨询、技术入股五类明列形式可实行有偿服务，且当事人各方应当订立合同。上述非国家主体采用非明列形式时，无论公益性职责状态如何，第1款无偿义务均不成立，收费授权与订约义务均待核。国家机构在公益性职责之外，第1款无偿义务与第2款收费授权均不成立，不能据此推导禁止收费。此时明列形式须订约，其他形式待核。 | `state_public_welfare_must_be_free_and_not_paid`、`non_state_listed_form_may_charge_and_must_contract`、`non_state_unlisted_form_fee_and_contract_undetermined`、`state_non_welfare_service_outcomes`、`service_fee_and_contract_status` |
| 第28条第4款、第38条 | 禁止任何单位或者个人截留、挪用农业技术推广资金；第38条仅配置“对直接负责的主管人员和其他直接责任人员依法给予处分”及“构成犯罪的，依法追究刑事责任”。显性证明非公职私主体在非犯罪情形下违反第28条第4款但第38条两项本法后果均不触发的衔接空白（对应全网初筛线索 `932d8f44bba4`）。 | `fund_misuse_breach_iff`、`fund_misuse_liability_iff`、`private_non_criminal_misuse_remedy_gap` |

**边界与反例对照。**
- 第13条第2款：总岗位数为 0（`0/0`）或专业岗位超总量（`6/5`）均返回 `none`；10 个岗位中 10/10 过乡镇、9/10 不符乡镇但过县级、8/10 过县级、7/10 不符县级但过其他、6/10 三级均不符；100 个岗位中 80/100 与 79/100、70/100 与 69/100 精确切分临界值。
- 第14条第2款：非三类特殊地区即便获省级批准并具中专学历，两读法均退化为一般路径；在任一明列特殊地区，经省级批准聘用中专学历人员但未通过县级以上考核时，读法 A 返回 `.established`、读法 B 返回 `.negated`（`special_area_exam_waiver_divergence`）。
- 第21/36/22/37条：三性仅缺安全性且致损即触发第36条赔偿；三性齐备不触发第36条，但强迫应用致损仍触发第37条赔偿；无损失时两者均不触发，损失待查时保留 `.undetermined`。
- 第28条第4款/第38条：私主体（`disciplineEligible = .negated`）截留或挪用推广资金且不构成犯罪（`constitutesCrime = .negated`）时，违规触发为 `.established`，但第38条处分与刑责两项均为 `.negated`（`private_non_criminal_misuse_remedy_gap`）。

**待法学复核事项。**
1. **第12条第1款与第13条第2款的“区域国家农业技术推广机构”归类**：跨乡镇设立的区域农技推广机构适用乡镇 100% 抑或其他 70% 底线，条文未明示，模型将其作为外部归类输入保留。
2. **第14条第2款特殊地区例外是否豁免县级以上专业技术水平考核**：模型按反隐藏冲突铁律并列保留读法 A 与读法 B，待实务与学理确认（初步归类为 待补解释空白）。
3. **第21条“在推广地区经过试验”与第36条文字省略的衔接**：外地试验通过但未在推广地区试验的技术致损是否当然适用第36条，模型通过 `localTrial` 显式暴露供复核。
4. **第28条第4款与第38条的非公职人员责任衔接（线索 `932d8f44bba4`）**：第38条未设行政罚款、责令限期归还或没收违法所得（对照《农业机械化促进法》第34条），对民营企业等私主体非犯罪截留挪用是否由《财政违法行为处罚处分条例》《预算法》或民法/合同追缴填补，暂定性为待法学复核的 待补解释空白，不径行宣告为立法缺陷。

### 乡镇农技推广机构人员晋升时，听了乡镇政府和服务对象的意见就够了吗？

模块及命名空间为 `CnLaw.Semantics.Economic.AgriculturalTechExtension.PersonnelReview`。

[PersonnelReview](../../../CnLaw/Semantics/Economic/AgriculturalTechExtension/PersonnelReview.lean)采用[全国人大常委会公报所载第二次修正本](https://wb.flk.npc.gov.cn/flfg/PDF/2f1f34b6043243eb9ebb4e97771b0a6e.pdf)。[主席令第二十四号](https://www.mod.gov.cn/gfbw/qwfb/yw_214049/16304014.html)公布修改决定，2024-04-26 当日施行。固定文本见 `corpus/national/cn_05_014/source.json`。

假定确属乡镇国家农业技术推广机构人员晋升，已充分听取所服务区域乡镇政府和服务对象意见，确定没听所在地县级推广部门意见。县管为主时已满足本项要求。乡管为主、县级部门业务指导时漏听一方。已知属于两制之一但不知是哪一种时，保留未定。若确定漏听服务对象，或两类政府机关的意见都确定未充分听取，两制均有遗漏。

| 条款及抽取记录 | 判断与边界 | 公开定理 |
| --- | --- | --- |
| 第12条第1、2款 i_14、15 | 县、乡镇、区域的设置须考虑两项原则及当地情况。管理体制由省、自治区、直辖市政府具体确定。乡管路径含县级业务指导。 | `siting_iff`、`guidance_boundary` |
| 第32条第1、2款 i_54、55 | 县级以上（含本级）推广部门或乡镇政府对所管理的机构监督、考评公益职责履行情况。各级推广部门和国家推广机构均须建立专业技术人员工作责任与考评制度。 | `oversight_failure_iff`、`guidance_without_management` |
| 第32条第3、4款 i_56、57 | 业务考核、岗位聘用、晋升按事项分开。体制明确时，任一应听方未获充分听取即有遗漏。两制待分时，只有两路都听全才能排除遗漏，只有两路都有遗漏才能认定遗漏，其余待核。 | `complete_hearing_iff`、`known_omission_iff`、`unresolved_omission_iff`、`unresolved_no_omission_iff`、`users_indispensable`、`hearing_switch` |
| 第34条 i_59 | 各级人民政府有关部门及其工作人员未履行本法职责时，对直接负责的主管人员和其他直接责任人员依法给予处分。第35条对机构及其工作人员失职规定了相同的处分对象。 | `discipline_iff` |
| 第35条 i_60 | 国家农业技术推广机构及其工作人员失职，由主管机关责令限期改正并通报批评。个人责任未定不阻断两项措施。两制待分时，本事项限期改正须同时确认人员在范围内、事项已发生、两路均漏听及失职归属机构或其工作人员。 | `corrective_measures`、`correction_for_unresolved_case` |

`PersonnelFile.mode = none` 只表示两制待分。比较两条路径是处理证据不全的方法，不增加法定听取对象。是否在明列范围内由 `townshipStaffInListedRegime` 另记。区域机构不自动归类。省级确定程序与实际管理关系分查。i_56、57 的主体和改写事项按抽取逐字比对，第4款的业务指导限定保留在原文与类型中。充分听取的程度、管理关系、义务归属和直接责任均需外查。意见赞成与否不代替听取。将同一事项的 `omission.expected` 交给 `response.expected` 时，须单独核定归责，不径将乡镇政府当作有关部门。未推断晋升无效、处分种类或改正天数。

在合入候选文件后的仓库根目录复现预检与叶模块编译。正式逐条核验另需生成和检查 NormVerify。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_014 --articles 12 32 34 35
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_014 --articles 12 32 34 35 --file CnLaw/Semantics/Economic/AgriculturalTechExtension/PersonnelReview.lean
lake env lean CnLaw/Semantics/Economic/AgriculturalTechExtension/PersonnelReview.lean
```
