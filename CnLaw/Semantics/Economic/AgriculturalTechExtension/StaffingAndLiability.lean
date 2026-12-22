import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国农业技术推广法》机构岗位比例、人员准入、推广边界与资金责任

## 法源与版本
- 官方法名：《中华人民共和国农业技术推广法》（全国法律目录编号 `cn_05_014`）。
- 现行版本：1993-07-02 第八届全国人大常委会第二次会议通过并公布施行；2012-08-31 第一次修正（2013-01-01 施行）；
  2024-04-26 第十四届全国人大常委会第九次会议《关于修改〈中华人民共和国农业技术推广法〉、〈中华人民共和国未成年人保护法〉、〈中华人民共和国生物安全法〉的决定》（中华人民共和国主席令第二十四号）第二次修正并自公布之日起施行。
- 本模块采用 `2024-04-26` 现行有效文本（2024 年修正仅涉及第9条、第19条、第23条第2款，本模块所涉第13、14、21、22、24、28、36、37、38条文字与 2012 年修正文本一致，已与国家法律法规数据库 `flk.npc.gov.cn` 及仓库固定镜像 `lexifina/china-law@8cfb75cf` 逐字核对）。

## 已建模条款与阅读导航
1. **第13条第2款**：国家农业技术推广机构专业技术岗位最低比例（乡镇 100%、县级 ≥ 80%、其他 ≥ 70%）的精确整数比例校验与层级单调性。
2. **第14条第2款**：国家农业技术推广机构新进专业技术人员聘用条件，以及自治县、民族乡和国家确定的连片特困地区经省级有关部门批准的例外路径（显性并列两种合法解释分支，不隐藏“特例是否豁免县级以上考核”的文义分歧）。
3. **第21条、第36条**：推广地区“三性”（先进性、适用性、安全性）试验证明义务与未经试验证明推广致损的赔偿责任。
4. **第22条第3款、第37条**：自愿应用原则与强迫应用致损的独立赔偿责任。
5. **第24条第1款、第2款**：国家机构履行公益性职责的无偿服务义务，以及非国家机构五类有偿服务形式与强制订立合同义务。
6. **第28条第4款、第38条**：禁止任何单位或者个人截留、挪用农业技术推广资金，以及第38条仅设“处分 + 构成犯罪追刑责”对非公职人员非犯罪情形形成的衔接空白（对应全网初筛线索 `932d8f44bba4`）。

## 共用计算口径与边界
- 岗位比例采用精确非负整数交叉相乘（`100 * techPosts ≥ pct * totalPosts`），杜绝浮点舍入误差；总岗位数为 `0` 或专业技术岗位数大于总岗位数时返回 `none`（fail-closed）。
- 事实与法律前提统一使用三值 `FactStatus`（`established` / `negated` / `undetermined`），未核定事实保持未定，不塌缩为布尔值。
- 本模块仅建模上述条文的法定构成要件与法律后果边界，不推定具体编制核定、个案损失数额、刑法具体罪名或其他财政法规（如《财政违法行为处罚处分条例》）下的追缴/罚款衔接。
-/

namespace CnLaw.Semantics.Economic.AgriculturalTechExtension.StaffingAndLiability

open CnLaw CnLaw.Organization

/-! ## 纯三值逻辑辅助引理 -/

@[legal_auxiliary "三值强 Kleene 析取成立的纯逻辑等价引理，不含具体法律判断"]
private theorem fact_or_eq_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-! ## 一、第13条第2款：国家农业技术推广机构专业技术岗位比例门槛 -/

/-- 第13条第2款明列的国家农业技术推广机构三类层级。
注：第12条第1款另提及“区域国家农业技术推广机构”，其归入乡镇抑或其他层级属外部定性问题，本类型不擅自推定。 -/
@[legal_model, legal_non_action] inductive InstitutionTier where
  /-- 乡镇国家农业技术推广机构 -/
  | township
  /-- 县级国家农业技术推广机构 -/
  | county
  /-- 其他国家农业技术推广机构 -/
  | otherState
  deriving DecidableEq, Repr

@[legal_source] def art13p2Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 13, "2"⟩
  quotation := "国家农业技术推广机构的岗位设置应当以专业技术岗位为主。乡镇国家农业技术推广机构的岗位应当全部为专业技术岗位，县级国家农业技术推广机构的专业技术岗位不得低于机构岗位总量的百分之八十，其他国家农业技术推广机构的专业技术岗位不得低于机构岗位总量的百分之七十。"

/-- 第13条第2款明列的三类机构层级清单。 -/
@[legal_model] def institutionTierList : List InstitutionTier :=
  [.township, .county, .otherState]

@[legal_model] def institutionTierBinding : LegalModel (List InstitutionTier) :=
  ⟨{ source := art13p2Text
     methods := [.literal]
     conclusion := "第13条第2款将国家农业技术推广机构岗位比例要求明列为乡镇、县级与其他国家农业技术推广机构三类。"
     scopeNote := "仅限本款明列三类层级；第12条第1款中的区域国家农业技术推广机构如何归类须由外部规范或主管机关核定。" },
   institutionTierList⟩

@[legal_model] def institutionTierMapping : LegalModel.EnumerationMapping institutionTierBinding where
  entries :=
    [("乡镇国家农业技术推广机构", [.township]),
     ("县级国家农业技术推广机构", [.county]),
     ("其他国家农业技术推广机构", [.otherState])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

/-- 第13条第2款各层级专业技术岗位占机构岗位总量的法定最低百分比（精确整数，分母为 100）。 -/
@[legal_model] def minTechPostPct : InstitutionTier → Nat
  | .township => 100
  | .county => 80
  | .otherState => 70

/-- 第13条第2款岗位比例合规性校验。
- `techPosts`：核定的专业技术岗位数；`totalPosts`：核定的机构岗位总量。
- 当 `totalPosts = 0` 或 `techPosts > totalPosts` 时，输入岗位表无效，fail-closed 返回 `none`。
- 有效输入下以精确整数交叉相乘 `100 * techPosts ≥ minTechPostPct tier * totalPosts` 判定是否达标。 -/
@[legal_model] def postRatioCompliant (tier : InstitutionTier) (techPosts totalPosts : Nat) :
    Option Bool :=
  if totalPosts == 0 || techPosts > totalPosts then
    none
  else
    some (decide (100 * techPosts ≥ minTechPostPct tier * totalPosts))

@[legal_model] def postRatioBinding := LegalModel.mk
  { source := art13p2Text
    methods := [.literal]
    conclusion := "乡镇机构须全部（100%）为专业技术岗位，县级机构不得低于 80%，其他国家机构不得低于 70%。"
    scopeNote := "仅校验已核定机构层级与岗位数量下的比例底线，不判断编制总量是否合理或未设岗位机构（totalPosts = 0）的设立合法性。"
    assumptions := ["以非负整数岗位数精确交叉相乘避免浮点误差；总岗位数为 0 或专业技术岗位超过总岗位数时返回 none。"]
    externalFacts := ["机构所属层级归类（特别是跨乡镇区域机构的归属）、核定岗位总量与实际专业技术岗位数。"] }
  (minTechPostPct, postRatioCompliant)

/-- 防御性边界：总岗位数为 0 或专业技术岗位数超过总岗位数时，比例校验必然返回 `none`。 -/
theorem post_ratio_compliant_none_iff (tier : InstitutionTier) (techPosts totalPosts : Nat) :
    postRatioCompliant tier techPosts totalPosts = none ↔
      totalPosts = 0 ∨ totalPosts < techPosts := by
  unfold postRatioCompliant
  by_cases h : totalPosts = 0 ∨ totalPosts < techPosts
  · have hb : (totalPosts == 0 || techPosts > totalPosts) = true := by
      rcases h with rfl | hlt
      · simp
      · simp [hlt]
    simp [hb, h]
  · have h1 : totalPosts ≠ 0 := fun h0 => h (Or.inl h0)
    have h2 : ¬ (totalPosts < techPosts) := fun hlt => h (Or.inr hlt)
    have hb : (totalPosts == 0 || techPosts > totalPosts) = false := by
      simp [h1, h2]
    simp [hb, h]

/-- 有效岗位表下，三类机构达标的精确充要算术条件。 -/
theorem post_ratio_compliant_some_true_iff (tier : InstitutionTier) (techPosts totalPosts : Nat) :
    postRatioCompliant tier techPosts totalPosts = some true ↔
      0 < totalPosts ∧ techPosts ≤ totalPosts ∧
        match tier with
        | .township => techPosts = totalPosts
        | .county => 5 * techPosts ≥ 4 * totalPosts
        | .otherState => 10 * techPosts ≥ 7 * totalPosts := by
  unfold postRatioCompliant minTechPostPct
  by_cases h0 : totalPosts = 0
  · subst h0; simp
  · by_cases hgt : totalPosts < techPosts
    · have hb : (totalPosts == 0 || techPosts > totalPosts) = true := by
        simp [hgt]
      simp [hb]
      omega
    · have hb : (totalPosts == 0 || techPosts > totalPosts) = false := by
        simp [h0, hgt]
      cases tier <;> simp [hb] <;> omega

/-- 层级单调性：同一有效岗位表，满足乡镇（100%）必满足县级（80%），满足县级必满足其他国家机构（70%）。 -/
theorem post_ratio_monotone_in_tier (techPosts totalPosts : Nat) :
    (postRatioCompliant .township techPosts totalPosts = some true →
      postRatioCompliant .county techPosts totalPosts = some true) ∧
    (postRatioCompliant .county techPosts totalPosts = some true →
      postRatioCompliant .otherState techPosts totalPosts = some true) := by
  simp only [post_ratio_compliant_some_true_iff]
  constructor <;> intro ⟨hpos, hle, hreq⟩ <;> exact ⟨hpos, hle, by omega⟩

-- 临界值与异常边界回归：0 岗位、超额岗位、10 岗位（10/9/8/7/6）、100 岗位（80/79/70/69）。
example :
    postRatioCompliant .township 0 0 = none ∧
    postRatioCompliant .county 6 5 = none ∧
    postRatioCompliant .township 10 10 = some true ∧
    postRatioCompliant .township 9 10 = some false ∧
    postRatioCompliant .county 8 10 = some true ∧
    postRatioCompliant .county 7 10 = some false ∧
    postRatioCompliant .otherState 7 10 = some true ∧
    postRatioCompliant .otherState 6 10 = some false ∧
    postRatioCompliant .county 80 100 = some true ∧
    postRatioCompliant .county 79 100 = some false ∧
    postRatioCompliant .otherState 70 100 = some true ∧
    postRatioCompliant .otherState 69 100 = some false := by
  decide

/-! ## 二、第14条第2款：新进专业技术人员聘用资格与特殊地区例外（双解释并列） -/

/-- 第14条第2款明列的三类可适用例外聘用条件的特殊地区。 -/
@[legal_model, legal_non_action] inductive SpecialArea where
  /-- 自治县 -/
  | autonomousCounty
  /-- 民族乡 -/
  | ethnicTownship
  /-- 国家确定的连片特困地区 -/
  | designatedPovertyArea
  deriving DecidableEq, Repr

@[legal_source] def art14p2Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 14, "2"⟩
  quotation := "国家农业技术推广机构聘用的新进专业技术人员，应当具有大专以上有关专业学历，并通过县级以上人民政府有关部门组织的专业技术水平考核。自治县、民族乡和国家确定的连片特困地区，经省、自治区、直辖市人民政府有关部门批准，可以聘用具有中专有关专业学历的人员或者其他具有相应专业技术水平的人员。"

/-- 第14条第2款明列的三类特殊地区清单。 -/
@[legal_model] def specialAreaList : List SpecialArea :=
  [.autonomousCounty, .ethnicTownship, .designatedPovertyArea]

@[legal_model] def specialAreaBinding : LegalModel (List SpecialArea) :=
  ⟨{ source := art14p2Text
     methods := [.literal]
     conclusion := "第14条第2款明列自治县、民族乡和国家确定的连片特困地区三类可经批准适用例外聘用条件的地区。"
     scopeNote := "仅限本款明列三类地区；具体区域是否属于“国家确定的连片特困地区”须依外部官方名录核定。" },
   specialAreaList⟩

@[legal_model] def specialAreaMapping : LegalModel.EnumerationMapping specialAreaBinding where
  entries :=
    [("自治县", [.autonomousCounty]),
     ("民族乡", [.ethnicTownship]),
     ("国家确定的连片特困地区", [.designatedPovertyArea])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

/-- 第14条第2款第1句：一般聘用路径（大专以上有关专业学历 ∧ 通过县级以上人民政府有关部门组织的专业技术水平考核）。 -/
@[legal_model] def generalHireEligible (collegePlusMajor passedCountyPlusExam : FactStatus) :
    FactStatus :=
  collegePlusMajor.and passedCountyPlusExam

/-- 第14条第2款第2句：特例路径的文义独立读法（读法 A）。
解释口径：经核定属于明列特殊地区（`area` 为 `some _`）且经省级有关部门批准，
具有中专有关专业学历或者其他相应专业技术水平即可聘用，条文未重复要求通过县级以上考核。 -/
@[legal_model] def specialAreaHireLiteral
    (area : Option SpecialArea) (provincialApproval secondaryVocationalMajor otherEquivalentSkill : FactStatus) :
    FactStatus :=
  match area with
  | none => .negated
  | some _ => provincialApproval.and (secondaryVocationalMajor.or otherEquivalentSkill)

/-- 第14条第2款第2句：特例路径的体系限缩读法（读法 B）。
解释口径：次句仅放宽学历要求（由大专以上放宽至中专或相应专业技术水平），仍须通过县级以上人民政府有关部门组织的专业技术水平考核。 -/
@[legal_model] def specialAreaHireWithExam
    (area : Option SpecialArea)
    (provincialApproval secondaryVocationalMajor otherEquivalentSkill passedCountyPlusExam : FactStatus) :
    FactStatus :=
  (specialAreaHireLiteral area provincialApproval secondaryVocationalMajor otherEquivalentSkill).and
    passedCountyPlusExam

/-- 第14条第2款综合聘用资格判定，返回 `(读法A结论, 读法B结论)`。
按反隐藏冲突铁律并列保留两种解释分支，不擅自替实务或立法者择一。 -/
@[legal_model] def hireEligibilityDual
    (collegePlusMajor passedCountyPlusExam : FactStatus)
    (area : Option SpecialArea)
    (provincialApproval secondaryVocationalMajor otherEquivalentSkill : FactStatus) :
    FactStatus × FactStatus :=
  let general := generalHireEligible collegePlusMajor passedCountyPlusExam
  (general.or (specialAreaHireLiteral area provincialApproval secondaryVocationalMajor otherEquivalentSkill),
   general.or (specialAreaHireWithExam area provincialApproval secondaryVocationalMajor otherEquivalentSkill passedCountyPlusExam))

@[legal_model] def art14p2HireBinding := LegalModel.mk
  { source := art14p2Text
    methods := [.literal, .systematic]
    conclusion := "一般路径要求大专以上有关专业学历与县级以上考核同时成立；特殊地区经省级批准后可放宽学历至中专或相应技术水平，但条文未明言是否一并豁免县级以上考核，故并列建模文义独立读法（A）与体系限缩读法（B）。"
    scopeNote := "仅判定新进专业技术人员的法定准入条件，不涵盖存量人员转岗、事业单位公开招聘程序或各省具体批准细则。"
    assumptions := ["area = none 表示经核定不属于三类特殊地区；如地区归属尚待核实，不应直接传入 none。"]
    externalFacts := ["学历及专业相关性、县级以上考核结果、地区是否属三类特殊地区、省级有关部门批准文件、其他相应专业技术水平认定。"] }
  (generalHireEligible, specialAreaHireLiteral, specialAreaHireWithExam, hireEligibilityDual)

/-- 一般路径与特例路径（两种读法）的精确充要条件。 -/
theorem hire_eligibility_dual_iff
    (col exam : FactStatus) (area : Option SpecialArea) (appr sec oth : FactStatus) :
    ((hireEligibilityDual col exam area appr sec oth).1 = .established ↔
      (col = .established ∧ exam = .established) ∨
      (area.isSome ∧ appr = .established ∧ (sec = .established ∨ oth = .established))) ∧
    ((hireEligibilityDual col exam area appr sec oth).2 = .established ↔
      (col = .established ∧ exam = .established) ∨
      (area.isSome ∧ appr = .established ∧ (sec = .established ∨ oth = .established) ∧
        exam = .established)) := by
  cases area with
  | none =>
    simp [hireEligibilityDual, generalHireEligible, specialAreaHireLiteral, specialAreaHireWithExam,
      fact_or_eq_established_iff, FactStatus.and_eq_established_iff]
  | some a =>
    simp [hireEligibilityDual, generalHireEligible, specialAreaHireLiteral, specialAreaHireWithExam,
      fact_or_eq_established_iff, FactStatus.and_eq_established_iff, and_assoc]

/-- 经核定不属于三类特殊地区时，两种读法完全一致，且均退化为一般路径（即使有省级批准与中专学历亦不能触发例外）。 -/
theorem non_special_area_readings_agree (col exam appr sec oth : FactStatus) :
    hireEligibilityDual col exam none appr sec oth =
      (generalHireEligible col exam, generalHireEligible col exam) := by
  cases col <;> cases exam <;> rfl

/-- 显性解释分歧定理（反隐藏冲突）：在自治县/民族乡/连片特困地区，经省级批准聘用中专学历人员，
但未通过县级以上专业技术水平考核时，读法 A 认定符合聘用条件（`.established`），读法 B 认定不符合（`.negated`）。 -/
theorem special_area_exam_waiver_divergence (a : SpecialArea) :
    hireEligibilityDual .negated .negated (some a) .established .established .negated =
      (.established, .negated) := by
  cases a <;> decide

-- 回归：已确认未获省级批准时特例路径被否定；考核状态未定时两读法亦出现分歧（established vs undetermined）。
example :
    hireEligibilityDual .negated .established (some .ethnicTownship) .negated .established .negated =
      (.negated, .negated) ∧
    hireEligibilityDual .negated .undetermined (some .designatedPovertyArea) .established .negated .established =
      (.established, .undetermined) := by
  decide

/-! ## 三、第21条、第36条、第22条第3款、第37条：三性试验、自愿原则与赔偿责任 -/

@[legal_source] def art21Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 21, "1"⟩
  quotation := "向农业劳动者和农业生产经营组织推广的农业技术，必须在推广地区经过试验证明具有先进性、适用性和安全性。"

@[legal_source] def art36Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 36, "1"⟩
  quotation := "违反本法规定，向农业劳动者、农业生产经营组织推广未经试验证明具有先进性、适用性或者安全性的农业技术，造成损失的，应当承担赔偿责任。"

/-- 第21条：推广农业技术前在推广地区经试验证明同时具备先进性、适用性与安全性。 -/
@[legal_model] def trialProvenThreeProperties
    (localTrial advanced suitable safe : FactStatus) : FactStatus :=
  localTrial.and (advanced.and (suitable.and safe))

/-- 第36条：推广未经试验证明具有先进性、适用性或者安全性的农业技术致损的赔偿责任。
注：“未经试验证明具有先进性、适用性或者安全性”结合第21条及“违反本法规定”在否定作用域下等价于三性缺一即未达标；
同时单独保留 `localTrial` 项：若仅在外地试验而未在推广地区试验，三性本身虽在外地经试验，但仍违反第21条，从而满足“违反本法规定”的未通过本地三性试验证明要件。 -/
@[legal_model] def unprovedTechCompensation
    (toFarmer toAgriOrg localTrial advanced suitable safe causedLoss : FactStatus) : FactStatus :=
  let recipient := toFarmer.or toAgriOrg
  let lacksProof := (trialProvenThreeProperties localTrial advanced suitable safe).not
  (recipient.and lacksProof).and causedLoss

@[legal_model] def trialAndLiabilityBinding := LegalModel.mk
  { source := art36Text
    methods := [.literal, .systematic]
    supporting := [⟨art21Text, .relatedProvision, "第21条规定推广技术必须在推广地区经过试验证明同时具有先进性、适用性和安全性。"⟩]
    conclusion := "第21条要求在推广地区经试验证明三性齐备；第36条否定列举中的“或者”与第21条合取构成德摩根对偶，缺少任一性质证明并向农业劳动者或农业生产经营组织推广造成损失的，触发赔偿责任。"
    scopeNote := "仅判定第21条义务达标与第36条赔偿责任触发，不计算具体赔偿额、过错分担或诉讼时效；未在推广地区试验而在外地试验的情形是否一律落入第36条，已在模型中通过 localTrial 显式暴露供复核。"
    externalFacts := ["推广对象身份、是否在推广地区完成试验、先进性/适用性/安全性证明结论、因果关系与损失事实。"] }
  (trialProvenThreeProperties, unprovedTechCompensation)

/-- 第21条三性齐备的精确充要条件。 -/
theorem trial_proven_iff (loc adv suit saf : FactStatus) :
    trialProvenThreeProperties loc adv suit saf = .established ↔
      loc = .established ∧ adv = .established ∧ suit = .established ∧ saf = .established := by
  simp [trialProvenThreeProperties, FactStatus.and_eq_established_iff]

/-- 第36条赔偿责任触发的精确充要条件：面向法定推广对象、三性或推广地区试验至少一项明确未证成、且造成损失。 -/
theorem unproved_tech_compensation_iff
    (f o loc adv suit saf loss : FactStatus) :
    unprovedTechCompensation f o loc adv suit saf loss = .established ↔
      (f = .established ∨ o = .established) ∧
      (loc = .negated ∨ adv = .negated ∨ suit = .negated ∨ saf = .negated) ∧
      loss = .established := by
  cases f <;> cases o <;> cases loc <;> cases adv <;> cases suit <;> cases saf <;> cases loss <;> decide

/-- 单项缺失即触发赔偿（对应全网初筛线索 c871a7d06914 的体系澄清）：
即使在推广地区已证明先进性与适用性，只要未证明安全性并造成损失，第36条赔偿责任仍然成立。 -/
theorem missing_safety_alone_triggers_compensation :
    unprovedTechCompensation .established .negated .established .established .established .negated .established =
      .established := by
  decide

@[legal_source] def art22p3Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 22, "3"⟩
  quotation := "农业劳动者和农业生产经营组织根据自愿的原则应用农业技术，任何单位或者个人不得强迫。"

@[legal_source] def art37Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 37, "1"⟩
  quotation := "违反本法规定，强迫农业劳动者、农业生产经营组织应用农业技术，造成损失的，依法承担赔偿责任。"

/-- 第22条第3款、第37条：强迫农业劳动者或农业生产经营组织应用农业技术致损的赔偿责任。 -/
@[legal_model] def coercedApplicationCompensation
    (toFarmer toAgriOrg coerced causedLoss : FactStatus) : FactStatus :=
  ((toFarmer.or toAgriOrg).and coerced).and causedLoss

@[legal_model] def coercionLiabilityBinding := LegalModel.mk
  { source := art37Text
    methods := [.literal, .systematic]
    supporting := [⟨art22p3Text, .relatedProvision, "第22条第3款确立自愿应用原则，禁止任何单位或个人强迫。"⟩]
    conclusion := "任何单位或个人强迫农业劳动者或农业生产经营组织应用农业技术并造成损失的，依法承担赔偿责任，且独立于该技术本身是否已通过第21条三性试验。"
    scopeNote := "仅判定第37条民事赔偿责任触发，不涵盖行政处分、具体赔偿范围或“强迫”的事实认定标准。"
    externalFacts := ["相对人身份、是否存在强迫行为、损失及因果关系。"] }
  coercedApplicationCompensation

/-- 第37条赔偿责任触发的精确充要条件。 -/
theorem coerced_application_compensation_iff (f o c loss : FactStatus) :
    coercedApplicationCompensation f o c loss = .established ↔
      (f = .established ∨ o = .established) ∧ c = .established ∧ loss = .established := by
  simp [coercedApplicationCompensation, FactStatus.and_eq_established_iff, fact_or_eq_established_iff,
    and_assoc]

/-- 独立性定理：即使农业技术完全通过推广地区三性试验（不触发第36条），强迫应用造成损失仍触发第37条赔偿责任。 -/
theorem coercion_liability_independent_of_trial_proof :
    trialProvenThreeProperties .established .established .established .established = .established ∧
    unprovedTechCompensation .established .negated .established .established .established .established .established = .negated ∧
    coercedApplicationCompensation .established .negated .established .established = .established := by
  decide

-- 回归：无损失时不触发第36条、第37条赔偿；损失待查时保留未定。
example :
    unprovedTechCompensation .established .negated .established .negated .established .established .negated = .negated ∧
    coercedApplicationCompensation .negated .established .established .undetermined = .undetermined := by
  decide

/-! ## 四、第24条：公益性无偿服务与非国家机构有偿服务及合同义务 -/

/-- 第24条第2款明列的五类有偿农业技术服务形式。 -/
@[legal_model, legal_non_action] inductive PaidServiceForm where
  /-- 技术转让 -/
  | techTransfer
  /-- 技术服务 -/
  | techService
  /-- 技术承包 -/
  | techContracting
  /-- 技术咨询 -/
  | techConsulting
  /-- 技术入股 -/
  | techEquityContribution
  deriving DecidableEq, Repr

@[legal_source] def art24p1Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 24, "1"⟩
  quotation := "各级国家农业技术推广机构应当认真履行本法第十一条规定的公益性职责，向农业劳动者和农业生产经营组织推广农业技术，实行无偿服务。"

@[legal_source] def art24p2Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 24, "2"⟩
  quotation := "国家农业技术推广机构以外的单位及科技人员以技术转让、技术服务、技术承包、技术咨询和技术入股等形式提供农业技术的，可以实行有偿服务，其合法收入和植物新品种、农业技术专利等知识产权受法律保护。进行农业技术转让、技术服务、技术承包、技术咨询和技术入股，当事人各方应当订立合同，约定各自的权利和义务。"

/-- 第24条第2款明列的五类有偿服务形式清单。 -/
@[legal_model] def paidServiceFormList : List PaidServiceForm :=
  [.techTransfer, .techService, .techContracting, .techConsulting, .techEquityContribution]

@[legal_model] def paidServiceFormBinding : LegalModel (List PaidServiceForm) :=
  ⟨{ source := art24p2Text
     methods := [.literal]
     conclusion := "第24条第2款明列技术转让、技术服务、技术承包、技术咨询、技术入股五类形式，非国家机构及科技人员采用该等形式可实行有偿服务，且当事人各方应当订立合同。"
     scopeNote := "条文首句含“等形式”的开放表述，本名单仅覆盖原文明列的五类形式；其他未明列形式是否可实行有偿服务须结合合同法/民法典及外部解释判断。" },
   paidServiceFormList⟩

@[legal_model] def paidServiceFormMapping : LegalModel.EnumerationMapping paidServiceFormBinding where
  entries :=
    [("技术转让", [.techTransfer]),
     ("技术服务", [.techService]),
     ("技术承包", [.techContracting]),
     ("技术咨询", [.techConsulting]),
     ("技术入股", [.techEquityContribution])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

/-- 第24条服务收费边界与合同义务判定。
返回 `(须实行无偿服务, 允许实行有偿服务, 应当订立合同)`：
- `isStateInstitution`：是否为各级国家农业技术推广机构；
- `publicWelfareDuty`：是否属于履行第11条规定的公益性职责并向农业劳动者/农业生产经营组织推广；
- `form`：是否属于第24条第2款明列的五类形式之一（`none` 表示不在明列五类之中，不从“等”字自动推定允许）。 -/
@[legal_model] def serviceFeeAndContract
    (isStateInstitution publicWelfareDuty : FactStatus) (form : Option PaidServiceForm) :
    FactStatus × FactStatus × FactStatus :=
  let mustBeFree := isStateInstitution.and publicWelfareDuty
  let listedForm : FactStatus := match form with | some _ => .established | none => .undetermined
  let mayCharge := isStateInstitution.not.and listedForm
  let mustContract := match form with | some _ => .established | none => .undetermined
  (mustBeFree, mayCharge, mustContract)

@[legal_model] def art24ServiceBinding := LegalModel.mk
  { source := art24p1Text
    methods := [.literal, .systematic]
    supporting := [⟨art24p2Text, .relatedProvision, "第24条第2款规定国家机构以外的单位及科技人员采用五类明列形式可以实行有偿服务，并要求进行该五类活动各方应当订立合同。"⟩]
    conclusion := "国家农业技术推广机构履行第11条公益性职责向农业劳动者、农业生产经营组织推广农业技术须实行无偿服务；国家机构以外的单位及科技人员采用明列五类形式可以实行有偿服务；进行明列五类活动应当订立合同。"
    scopeNote := "国家农业技术推广机构在公益性职责之外能否开展有偿服务，条文未明示，故当 isStateInstitution = .established 且 publicWelfareDuty = .negated 时 mustBeFree 与 mayCharge 均为 .negated；非明列形式（form = none）保留 .undetermined，不借“等”字自动放行。"
    externalFacts := ["主体是否属于国家农业技术推广机构、具体服务是否属第11条公益性职责范围、所采用的技术提供形式。"] }
  serviceFeeAndContract

/-- 第24条第1款与第2款互斥性：国家农业技术推广机构履行第11条公益性职责时，必须无偿且不得依第24条第2款实行有偿服务。 -/
theorem state_public_welfare_must_be_free_and_not_paid (form : Option PaidServiceForm) :
    (serviceFeeAndContract .established .established form).1 = .established ∧
    (serviceFeeAndContract .established .established form).2.1 = .negated := by
  cases form <;> simp [serviceFeeAndContract, FactStatus.and, FactStatus.not]

/-- 非国家机构采用第24条第2款明列五类形式时，既可实行有偿服务，亦须订立合同。 -/
theorem non_state_listed_form_may_charge_and_must_contract (f : PaidServiceForm) (pw : FactStatus) :
    serviceFeeAndContract .negated pw (some f) = (.negated, .established, .established) := by
  cases pw <;> rfl

/-- 非国家主体采用非明列形式时，无论公益性职责是否查明，收费授权与订约义务均待核。 -/
theorem non_state_unlisted_form_fee_and_contract_undetermined (pw : FactStatus) :
    serviceFeeAndContract .negated pw none = (.negated, .undetermined, .undetermined) := by
  cases pw <;> rfl

-- 反例复验：若把非明列形式自动视为可收费，第二项会误变为 .established。
example : serviceFeeAndContract .negated .negated none =
    (.negated, .undetermined, .undetermined) := by
  rfl

/-- 国家机构在公益性职责之外，第1款无偿义务与第2款收费授权均不成立，不能据此推导禁止收费。
订约义务在五类明列形式下成立，其他形式待核。 -/
theorem state_non_welfare_service_outcomes (form : Option PaidServiceForm) :
    serviceFeeAndContract .established .negated form =
      (.negated, .negated, if form.isSome then .established else .undetermined) := by
  cases form <;> rfl

/-! ## 五、第28条第4款、第38条：截留或挪用推广资金的禁止与非公职人员责任衔接空白 -/

@[legal_source] def art28p4Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 28, "4"⟩
  quotation := "任何单位或者个人不得截留或者挪用用于农业技术推广的资金。"

@[legal_source] def art38Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_014", "2024-04-26", 38, "1"⟩
  quotation := "违反本法规定，截留或者挪用用于农业技术推广的资金的，对直接负责的主管人员和其他直接责任人员依法给予处分；构成犯罪的，依法追究刑事责任。"

/-- 第28条第4款：是否违反禁止截留、挪用农业技术推广资金的义务（义务主体为任何单位或个人）。 -/
@[legal_model] def fundMisuseBreach (extensionFunds withheld diverted : FactStatus) : FactStatus :=
  extensionFunds.and (withheld.or diverted)

/-- 第38条法律责任判定，返回 `(依法给予处分, 依法追究刑事责任)`。
- `breach`：由 `fundMisuseBreach` 得到的违规触发状态；
- `directlyResponsible`：是否为直接负责的主管人员或其他直接责任人员；
- `disciplineEligible`：是否属于依法可予“处分”的对象（公职人员或受法定政务/行政处分约束人员；若按广义解释涵盖私企内部纪律处分，则该输入可另行核定）；
- `constitutesCrime`：是否构成犯罪。 -/
@[legal_model] def fundMisuseLiability
    (breach directlyResponsible disciplineEligible constitutesCrime : FactStatus) :
    FactStatus × FactStatus :=
  (breach.and (directlyResponsible.and disciplineEligible), breach.and constitutesCrime)

@[legal_model] def fundMisuseBinding := LegalModel.mk
  { source := art38Text
    methods := [.literal, .systematic]
    supporting := [⟨art28p4Text, .relatedProvision, "第28条第4款将禁止截留、挪用农业技术推广资金的义务主体界定为“任何单位或者个人”。"⟩]
    conclusion := "第28条第4款禁止任何单位或个人截留、挪用农技推广资金；第38条仅配置“对直接负责的主管人员和其他直接责任人员依法给予处分”与“构成犯罪的，依法追究刑事责任”两项后果，未在本法内配置行政罚款、责令限期归还或没收违法所得。"
    scopeNote := "仅反映本法第28条第4款与第38条的文本结构；对非公职人员非犯罪情形能否转引《财政违法行为处罚处分条例》《预算法》或合同追缴机制，属外部规范衔接问题，待法学复核定性为解释空白抑或体系分工。"
    assumptions := ["“处分”按我国公法通常口径以 disciplineEligible 显式建模为需外部核定的身份前提，避免隐蔽假定所有私主体均可受法定处分。"]
    externalFacts := ["资金是否属用于农业技术推广的资金、截留/挪用事实、直接责任人员身份、是否属可予处分对象、是否构成犯罪。"] }
  (fundMisuseBreach, fundMisuseLiability)

/-- 第28条第4款违规触发的精确充要条件。 -/
theorem fund_misuse_breach_iff (funds w d : FactStatus) :
    fundMisuseBreach funds w d = .established ↔
      funds = .established ∧ (w = .established ∨ d = .established) := by
  simp [fundMisuseBreach, FactStatus.and_eq_established_iff, fact_or_eq_established_iff]

/-- 第38条两项责任的精确充要条件。 -/
theorem fund_misuse_liability_iff (b resp elig crime : FactStatus) :
    ((fundMisuseLiability b resp elig crime).1 = .established ↔
      b = .established ∧ resp = .established ∧ elig = .established) ∧
    ((fundMisuseLiability b resp elig crime).2 = .established ↔
      b = .established ∧ crime = .established) := by
  simp [fundMisuseLiability, FactStatus.and_eq_established_iff]

/-- 显性衔接空白定理（反隐藏冲突，对应全网初筛线索 `932d8f44bba4`）：
当非公职私主体（`disciplineEligible = .negated`）截留或挪用农业技术推广资金且尚不构成犯罪（`constitutesCrime = .negated`）时，
第28条第4款禁止性规范已明确被违反（`.established`），但第38条所设两项本法后果（处分与刑事责任）均不触发（`.negated`）。 -/
theorem private_non_criminal_misuse_remedy_gap
    (w d resp : FactStatus) (hact : w = .established ∨ d = .established) :
    fundMisuseBreach .established w d = .established ∧
    fundMisuseLiability (fundMisuseBreach .established w d) resp .negated .negated =
      (.negated, .negated) := by
  have hb : fundMisuseBreach .established w d = .established := by
    rw [fund_misuse_breach_iff]
    exact ⟨rfl, hact⟩
  rw [hb]
  constructor
  · rfl
  · cases resp <;> decide

-- 回归：公职直接责任人挪用资金即使不构成犯罪亦触发处分；截留排除、挪用待查时违规与责任均保持未定。
example :
    fundMisuseLiability (fundMisuseBreach .established .negated .established)
      .established .established .negated = (.established, .negated) ∧
    fundMisuseBreach .established .negated .undetermined = .undetermined ∧
    fundMisuseLiability (fundMisuseBreach .established .negated .undetermined)
      .established .established .negated = (.undetermined, .negated) := by
  decide

-- 法源定位回归：逐一核对本专题十处引文的条、款编号，防止条号偏移后规则证明仍通过。
example :
    [art13p2Text, art14p2Text, art21Text, art22p3Text, art24p1Text, art24p2Text,
     art28p4Text, art36Text, art37Text, art38Text].map
      (fun t => (t.provision.article, t.provision.paragraph)) =
    [(13, "2"), (14, "2"), (21, "1"), (22, "3"), (24, "1"), (24, "2"),
     (28, "4"), (36, "1"), (37, "1"), (38, "1")] := by
  rfl

end CnLaw.Semantics.Economic.AgriculturalTechExtension.StaffingAndLiability
