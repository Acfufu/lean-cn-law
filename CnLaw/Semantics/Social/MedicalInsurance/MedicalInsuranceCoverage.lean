import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国医疗保障法》医疗保障体系专题（第4、10、11、13至18条）
2026-08-28 第十四届全国人民代表大会常务委员会第二十四次会议通过（中华人民共和国主席令第八十号），2027-01-01 施行。

主建第14、15条（生育保险参保、缴费与待遇结构），并建第13条第4款禁止重复参保、重复享受待遇；
第4、10、11、13、16、17、18条为辅助引文。第10、11、13、16条的授权标准保留为外部参数，不数值化。
-/

namespace CnLaw.Semantics.Social.MedicalInsurance.Coverage
open CnLaw CnLaw.Organization

@[legal_auxiliary "强 Kleene 否定的真值等价"]
private theorem not_established (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "强 Kleene 析取的真值等价"]
private theorem or_established (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-! ## 辅助引文与外部授权参数（第4、10、11、13、16、17、18条） -/

@[legal_source] def art4 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 4, "0"⟩
  quotation := "公民有依法参加基本医疗保险的权利和义务，按照规定享受相应的医疗保障待遇。"

@[legal_source] def art10 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 10, "0"⟩
  quotation := "职工应当参加职工基本医疗保险。职工基本医疗保险费由用人单位和职工共同缴纳。\n鼓励无雇工的个体工商户、未在用人单位参加职工基本医疗保险的非全日制从业人员以及其他灵活就业人员参加职工基本医疗保险。具体办法由国务院医疗保障行政部门会同国务院有关部门制定。\n职工基本医疗保险的缴费标准，由统筹地区人民政府按照国家规定的缴费基数和基准费率范围确定。"

/-- 第10条授权结构：灵活就业人员具体办法、缴费基数与基准费率范围均为外部参数。 -/
@[legal_model] def flexibleEmployment10 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art10
     methods := [.literal]
     conclusion := "职工应当参加职工基本医疗保险，费用由用人单位和职工共同缴纳；鼓励灵活就业人员参加，其具体办法由国务院医疗保障行政部门会同国务院有关部门制定；缴费标准由统筹地区人民政府在国家规定的缴费基数和基准费率范围内确定。"
     scopeNote := "灵活就业人员参保具体办法、国家规定的缴费基数和基准费率范围为授权文件确定的外部参数。"
     externalFacts := ["职工身份", "灵活就业人员身份", "国务院有关部门制定的具体办法", "国家规定的缴费基数和基准费率范围"] },
   fun authorized => authorized⟩

@[legal_source] def art11 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 11, "0"⟩
  quotation := "未参加职工基本医疗保险且未享有国家其他医疗保障的公民应当参加城乡居民基本医疗保险。\n城乡居民基本医疗保险实行个人缴费和政府补助相结合，缴费标准与经济社会发展水平、居民人均可支配收入水平相衔接，合理划分个人和政府的筹资责任。\n城乡居民基本医疗保险的个人缴费、政府补助标准，由省、自治区、直辖市人民政府医疗保障行政部门、财政部门按照国家规定确定，或者指导统筹地区人民政府医疗保障行政部门、财政部门按照国家规定确定。\n特困人员、最低生活保障家庭成员、符合条件的防止返贫致贫对象等参加城乡居民基本医疗保险的，其个人缴费部分按照规定给予资助。"

/-- 第11条授权结构：个人缴费、政府补助标准与资助对象范围保留为外部参数。 -/
@[legal_model] def residentEnrollment11 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art11
     methods := [.literal]
     conclusion := "未参加职工基本医疗保险且未享有国家其他医疗保障的公民应当参加城乡居民基本医疗保险；个人缴费与政府补助标准由省级医疗保障、财政部门按国家规定确定；特困人员等资助对象按规定给予个人缴费资助。"
     scopeNote := "具体缴费标准、政府补助标准与资助对象范围为授权文件确定的外部参数。"
     externalFacts := ["是否已参加职工基本医疗保险", "是否享有国家其他医疗保障", "国家规定的缴费、补助和资助规则"] },
   fun authorized => authorized⟩

@[legal_source] def art13 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 13, "0"⟩
  quotation := "基本医疗保险为参保人员提供公平适度的待遇保障，待遇标准由省、自治区、直辖市人民政府医疗保障行政部门、财政部门按照国家规定确定，或者指导统筹地区人民政府医疗保障行政部门、财政部门按照国家规定确定。基本医疗保险的待遇标准应当有利于分级诊疗体系的发展。\n基本医疗保险参保人员发生的符合基本医疗保险药品、医用耗材、医疗服务项目等目录的医药费用，以及法律规定或者国务院确定的其他费用，按照国家规定从基本医疗保险基金中支付。\n基本医疗保险参保人员享受待遇的起始时间，由省、自治区、直辖市按照国家规定确定。\n参保人员不得重复参加基本医疗保险，不重复享受基本医疗保险待遇。"

@[legal_source] def art13p4 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 13, "4"⟩
  quotation := "参保人员不得重复参加基本医疗保险，不重复享受基本医疗保险待遇。"

@[legal_source] def art16 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 16, "0"⟩
  quotation := "职工大额医疗费用补助对职工基本医疗保险参保人员发生的高额医药费用予以进一步保障。居民大病保险对城乡居民基本医疗保险参保人员发生的高额医药费用予以进一步保障。\n职工大额医疗费用补助、居民大病保险的具体筹资方式、保障范围以及待遇标准，由省、自治区、直辖市人民政府医疗保障行政部门会同同级财政部门按照国家规定确定。\n鼓励用人单位为职工建立企业补充医疗保险。"

/-- 第16条授权结构：职工大额医疗费用补助与居民大病保险的筹资方式、保障范围和待遇标准为外部参数。 -/
@[legal_model] def supplementaryStandards16 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art16
     methods := [.literal]
     conclusion := "职工大额医疗费用补助与居民大病保险对相应参保人员的高额医药费用予以进一步保障；其筹资方式、保障范围以及待遇标准由省级医疗保障行政部门会同同级财政部门按国家规定确定。"
     scopeNote := "筹资方式、保障范围、待遇标准为授权文件确定的外部参数；鼓励企业补充医疗保险为倡导性规定。"
     externalFacts := ["职工大额医疗费用补助的筹资与待遇标准", "居民大病保险的筹资与待遇标准", "国家有关规定"] },
   fun authorized => authorized⟩

@[legal_source] def art17 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 17, "0"⟩
  quotation := "对符合医疗救助条件的困难人员给予相应的医疗救助。医疗救助的对象、方式和标准，依照有关医疗救助的法律、法规规定执行。"

@[legal_source] def art18 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 18, "0"⟩
  quotation := "国家鼓励发展商业健康保险、与医疗保障有关的慈善捐赠、医疗互助等，满足多样化健康保障需求。"

@[legal_model] def duplicateBan13 : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art13p4
     methods := [.literal]
     conclusion := "参保人员不得重复参加基本医疗保险，也不得重复享受基本医疗保险待遇。"
     scopeNote := "重复参加与重复享受分列，任一核实成立即违反禁止规定；事实未定不作否定。"
     externalFacts := ["重复参加基本医疗保险的事实", "重复享受基本医疗保险待遇的事实"] },
   fun repeatParticipation repeatBenefit => repeatParticipation.or repeatBenefit⟩

theorem duplicateBan13_iff (p b : FactStatus) :
    duplicateBan13.expected p b = .established ↔
      p = .established ∨ b = .established := by
  simp [duplicateBan13, or_established]

theorem duplicateBan13_negated_iff (p b : FactStatus) :
    duplicateBan13.expected p b = .negated ↔
      p = .negated ∧ b = .negated := by
  cases p <;> cases b <;> decide

theorem duplicateBan13_undetermined_iff (p b : FactStatus) :
    duplicateBan13.expected p b = .undetermined ↔
      p ≠ .established ∧ b ≠ .established ∧ (p = .undetermined ∨ b = .undetermined) := by
  cases p <;> cases b <;> decide

/-! ## 第14条：生育保险参保、缴费与合并建账 -/

@[legal_source] def art14 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 14, "0"⟩
  quotation := "职工应当参加生育保险。生育保险费由用人单位缴纳，职工不缴纳。生育保险费与职工基本医疗保险费统一征缴。生育保险基金与职工基本医疗保险基金合并建账。\n国家完善生育保险制度，推进扩大生育保险覆盖范围。"

@[legal_model, legal_non_action] inductive MaternityPayer14 where
  | employer
  | employee
  deriving DecidableEq, Repr

@[legal_model] def maternityPayers14 : LegalModel (List MaternityPayer14) :=
  ⟨{ source := art14
     methods := [.literal]
     conclusion := "生育保险费由用人单位缴纳，职工不缴纳。"
     scopeNote := "缴费主体二元划分：用人单位为缴费主体，职工为不缴费主体。" },
   [.employer, .employee]⟩

@[legal_model] def maternityPayerMapping14 : LegalModel.EnumerationMapping maternityPayers14 where
  entries := [("用人单位", [.employer]), ("职工", [.employee])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def payer14 : LegalModel (MaternityPayer14 → Bool) :=
  ⟨{ source := art14
     methods := [.literal]
     conclusion := "用人单位缴纳生育保险费，职工不缴纳。"
     scopeNote := "只判断缴费义务人，不计算费率与基数。" },
   fun
     | .employer => true
     | .employee => false⟩

theorem payer14_iff (p : MaternityPayer14) :
    payer14.expected p = true ↔ p = .employer := by
  cases p <;> decide

@[legal_model] structure Enrollment14 where
  shallParticipate : FactStatus
  employerPays : FactStatus
  employeePays : FactStatus
  unifiedCollection : FactStatus
  combinedAccounts : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def enrollment14 : LegalModel (FactStatus → Enrollment14) :=
  ⟨{ source := art14
     methods := [.literal]
     conclusion := "职工应当参加生育保险；生育保险费由用人单位缴纳、职工不缴纳；生育保险费与职工基本医疗保险费统一征缴；生育保险基金与职工基本医疗保险基金合并建账。"
     scopeNote := "以职工（即用人单位职工）身份成立为触发；非职工身份时不触发参保及任何缴费义务，职工个人缴费同样为否定。"
     assumptions := ["职工身份事实成立时，参保、用人单位缴费、统一征缴与合并建账为肯定，职工个人缴费为否定；身份否定时五项均为否定；身份未定时五项均保留未定。"]
     externalFacts := ["职工身份及劳动关系的认定"] },
   fun
     | .established => ⟨.established, .established, .negated, .established, .established⟩
     | .negated => ⟨.negated, .negated, .negated, .negated, .negated⟩
     | .undetermined => ⟨.undetermined, .undetermined, .undetermined, .undetermined, .undetermined⟩⟩

theorem enrollment14_established :
    enrollment14.expected .established =
      ⟨.established, .established, .negated, .established, .established⟩ := by
  rfl

theorem enrollment14_negated :
    enrollment14.expected .negated =
      ⟨.negated, .negated, .negated, .negated, .negated⟩ := by
  rfl

theorem enrollment14_undetermined :
    enrollment14.expected .undetermined =
      ⟨.undetermined, .undetermined, .undetermined, .undetermined, .undetermined⟩ := by
  rfl

/-! ## 第15条：生育保险待遇结构与基金来源 -/

@[legal_source] def art15 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 15, "0"⟩
  quotation := "生育保险参保人员按照国家规定享受生育医疗费用和生育津贴待遇，其未就业配偶按照国家规定享受生育医疗费用待遇，所需资金从职工基本医疗保险基金中支付。"

@[legal_model, legal_non_action] inductive Beneficiary15 where
  | insured
  | unemployedSpouse
  deriving DecidableEq, Repr

@[legal_model] def beneficiaries15 : LegalModel (List Beneficiary15) :=
  ⟨{ source := art15
     methods := [.literal]
     conclusion := "生育保险待遇主体包括生育保险参保人员及其未就业配偶。"
     scopeNote := "参保人员与未就业配偶分列，两者待遇范围不同。" },
   [.insured, .unemployedSpouse]⟩

@[legal_model] def beneficiaryMapping15 : LegalModel.EnumerationMapping beneficiaries15 where
  entries := [("生育保险参保人员", [.insured]), ("未就业配偶", [.unemployedSpouse])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_non_action] inductive Benefit15 where
  | medicalExpenses
  | allowance
  deriving DecidableEq, Repr

@[legal_model] def benefitKinds15 : LegalModel (List Benefit15) :=
  ⟨{ source := art15
     methods := [.literal]
     conclusion := "生育保险待遇包括生育医疗费用与生育津贴。"
     scopeNote := "两类待遇分别判定，适用范围因受益主体而异。" },
   [.medicalExpenses, .allowance]⟩

@[legal_model] def benefitMapping15 : LegalModel.EnumerationMapping benefitKinds15 where
  entries := [("生育医疗费用", [.medicalExpenses]), ("生育津贴", [.allowance])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def entitlement15 :
    LegalModel (Beneficiary15 → Benefit15 → FactStatus → FactStatus) :=
  ⟨{ source := art15
     methods := [.literal]
     conclusion := "生育保险参保人员按国家规定享受生育医疗费用和生育津贴；其未就业配偶按国家规定仅享受生育医疗费用，不享受生育津贴。"
     scopeNote := "“按照国家规定”的享受条件为外部参数；未就业配偶的生育津贴权利为否定。"
     externalFacts := ["参保人员身份", "未就业配偶身份", "国家规定的待遇享受条件"] },
   fun beneficiary benefit conditions =>
     match beneficiary, benefit with
     | .insured, _ => conditions
     | .unemployedSpouse, .medicalExpenses => conditions
     | .unemployedSpouse, .allowance => .negated⟩

theorem entitlement15_iff (b : Beneficiary15) (m : Benefit15) (c : FactStatus) :
    entitlement15.expected b m c = .established ↔
      (b = .insured ∨ m = .medicalExpenses) ∧ c = .established := by
  cases b <;> cases m <;> simp [entitlement15]

/-- 第15条：未就业配偶的生育津贴为明确否定，三种待遇条件状态下均不成立。 -/
theorem entitlement15_spouseAllowance_negated (c : FactStatus) :
    entitlement15.expected .unemployedSpouse .allowance c = .negated := by
  cases c <;> rfl

/-- 第15条：除未就业配偶津贴外的三种组合，其待遇结果与条件三态逐值相等。 -/
theorem entitlement15_other_combinations_eq_condition (c : FactStatus) :
    entitlement15.expected .insured .medicalExpenses c = c ∧
      entitlement15.expected .insured .allowance c = c ∧
      entitlement15.expected .unemployedSpouse .medicalExpenses c = c := by
  cases c <;> simp [entitlement15]

@[legal_model] def fundSource15 : LegalModel (Beneficiary15 → Benefit15 → Bool) :=
  ⟨{ source := art15
     methods := [.literal]
     conclusion := "生育医疗费用和生育津贴所需资金从职工基本医疗保险基金中支付。"
     scopeNote := "只判断法定资金来源，不计算基金支付金额。" },
   fun _ _ => true⟩

theorem fundSource15_always (b : Beneficiary15) (m : Benefit15) :
    fundSource15.expected b m = true := by
  cases b <;> cases m <;> rfl

end CnLaw.Semantics.Social.MedicalInsurance.Coverage
