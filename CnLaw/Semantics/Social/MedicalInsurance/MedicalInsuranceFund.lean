import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国医疗保障法》医疗保障基金专题（第19至28条）
2026-08-28 第十四届全国人民代表大会常务委员会第二十四次会议通过（中华人民共和国主席令第八十号），2027-01-01 施行。

主建第19、23、24、25、27、28条；第20、21、22、26条为辅助引文。
第23条为授权结构：国家支付范围与省级补充标准的具体内容保留为外部参数，只计算程序与形式要件；
第24条循证医学与经济性评价登记为外部专业谓词，不数值化。
-/

namespace CnLaw.Semantics.Social.MedicalInsurance.Fund
open CnLaw CnLaw.Organization

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def anyStatus : List FactStatus → FactStatus
  | [] => .negated
  | x :: xs => x.or (anyStatus xs)

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def allStatus : List FactStatus → FactStatus
  | [] => .established
  | x :: xs => x.and (allStatus xs)

@[legal_auxiliary "强 Kleene 析取的真值等价"]
private theorem or_established (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强 Kleene 合取的真值等价"]
private theorem and_established (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取列表聚合的等价刻画"]
private theorem anyStatus_established (xs : List FactStatus) :
    anyStatus xs = .established ↔ ∃ x ∈ xs, x = .established := by
  induction xs with
  | nil => simp [anyStatus]
  | cons x xs ih =>
    rw [anyStatus, or_established, ih]
    constructor
    · rintro (hx | ⟨y, hy, hyh⟩)
      · exact ⟨x, by simp, hx⟩
      · exact ⟨y, by simp [hy], hyh⟩
    · rintro ⟨y, hy, hyh⟩
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact Or.inl hyh
      · exact Or.inr ⟨y, hmem, hyh⟩

@[legal_auxiliary "列表映射的合取刻画"]
private theorem allStatus_map_iff {α : Type} (xs : List α) (f : α → FactStatus) :
    allStatus (xs.map f) = .established ↔ ∀ x ∈ xs, f x = .established := by
  induction xs with
  | nil => simp [allStatus]
  | cons x xs ih =>
    rw [List.map_cons, allStatus, and_established, ih]
    constructor
    · rintro ⟨hx, hrest⟩
      intro y hy
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact hx
      · exact hrest y hmem
    · intro h
      exact ⟨h x (by simp), fun y hy => h y (by simp [hy])⟩

@[legal_auxiliary "强 Kleene 合取：否定当且仅当任一合取项已否定"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强 Kleene 合取：待核当且仅当无否定项且至少一项待核"]
private theorem and_undetermined_iff (a b : FactStatus) :
    a.and b = .undetermined ↔
      a ≠ .negated ∧ b ≠ .negated ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "列表映射的否定刻画"]
private theorem allStatus_map_negated_iff {α : Type} (xs : List α) (f : α → FactStatus) :
    allStatus (xs.map f) = .negated ↔ ∃ x ∈ xs, f x = .negated := by
  induction xs with
  | nil => simp [allStatus]
  | cons x xs ih =>
    simp only [List.map_cons, allStatus, and_negated_iff, ih]
    constructor
    · rintro (hx | ⟨y, hy, hyneg⟩)
      · exact ⟨x, by simp, hx⟩
      · exact ⟨y, by simp [hy], hyneg⟩
    · rintro ⟨y, hy, hyneg⟩
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact Or.inl hyneg
      · exact Or.inr ⟨y, hmem, hyneg⟩

@[legal_auxiliary "强 Kleene 合取列表的三态完整刻画"]
private theorem allStatus_map_undetermined_iff {α : Type} (xs : List α)
    (f : α → FactStatus) :
    allStatus (xs.map f) = .undetermined ↔
      (∀ x ∈ xs, f x ≠ .negated) ∧ ∃ x ∈ xs, f x = .undetermined := by
  induction xs with
  | nil => simp [allStatus]
  | cons x xs ih =>
    have hne : allStatus (xs.map f) ≠ .negated ↔ ∀ y ∈ xs, f y ≠ .negated := by
      rw [ne_eq, allStatus_map_negated_iff]
      constructor
      · intro h y hy hyneg
        exact h ⟨y, hy, hyneg⟩
      · rintro h ⟨y, hy, hyneg⟩
        exact h y hy hyneg
    rw [List.map_cons, allStatus, and_undetermined_iff, ih, hne]
    constructor
    · rintro ⟨hx, hrest, hxUnd | ⟨hrestNoNeg, hExists⟩⟩
      · refine ⟨?_, ⟨x, by simp, hxUnd⟩⟩
        intro y hy
        rcases List.mem_cons.mp hy with rfl | hmem
        · exact hx
        · exact hrest y hmem
      · refine ⟨?_, ?_⟩
        · intro y hy
          rcases List.mem_cons.mp hy with rfl | hmem
          · exact hx
          · exact hrest y hmem
        · obtain ⟨y, hy, hyUnd⟩ := hExists
          exact ⟨y, by simp [hy], hyUnd⟩
    · rintro ⟨hAll, ⟨y, hy, hyUnd⟩⟩
      have hx : f x ≠ .negated := hAll x (by simp)
      have hrest : ∀ z ∈ xs, f z ≠ .negated := by
        intro z hz
        exact hAll z (by simp [hz])
      refine ⟨hx, hrest, ?_⟩
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact Or.inl hyUnd
      · exact Or.inr ⟨hrest, ⟨y, hmem, hyUnd⟩⟩

@[legal_auxiliary "强 Kleene 析取的否定等价"]
private theorem or_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强 Kleene 析取的待核等价"]
private theorem or_undetermined_iff (a b : FactStatus) :
    a.or b = .undetermined ↔
      a ≠ .established ∧ b ≠ .established ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取列表聚合的否定刻画"]
private theorem anyStatus_negated_iff (xs : List FactStatus) :
    anyStatus xs = .negated ↔ ∀ x ∈ xs, x = .negated := by
  induction xs with
  | nil => simp [anyStatus]
  | cons x xs ih =>
    rw [anyStatus, or_negated_iff, ih]
    constructor
    · rintro ⟨hx, hrest⟩ y hy
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact hx
      · exact hrest y hmem
    · intro h
      exact ⟨h x (by simp), fun y hy => h y (by simp [hy])⟩

@[legal_auxiliary "三值析取列表聚合的待核刻画"]
private theorem anyStatus_undetermined_iff (xs : List FactStatus) :
    anyStatus xs = .undetermined ↔
      (∀ x ∈ xs, x ≠ .established) ∧ ∃ x ∈ xs, x = .undetermined := by
  induction xs with
  | nil => simp [anyStatus]
  | cons x xs ih =>
    have hne : anyStatus xs ≠ .established ↔ ∀ y ∈ xs, y ≠ .established := by
      rw [ne_eq, anyStatus_established]
      constructor
      · intro h y hy hyest
        exact h ⟨y, hy, hyest⟩
      · rintro h ⟨y, hy, hyest⟩
        exact h y hy hyest
    rw [anyStatus, or_undetermined_iff, ih, hne]
    constructor
    · rintro ⟨hx, hrest, hxUnd | ⟨_, ⟨y, hy, hyUnd⟩⟩⟩
      · refine ⟨?_, ⟨x, by simp, hxUnd⟩⟩
        intro z hz
        rcases List.mem_cons.mp hz with rfl | hmem
        · exact hx
        · exact hrest z hmem
      · refine ⟨?_, ⟨y, by simp [hy], hyUnd⟩⟩
        intro z hz
        rcases List.mem_cons.mp hz with rfl | hmem
        · exact hx
        · exact hrest z hmem
    · rintro ⟨hAll, ⟨y, hy, hyUnd⟩⟩
      have hx : x ≠ .established := hAll x (by simp)
      have hrest : ∀ z ∈ xs, z ≠ .established := fun z hz => hAll z (by simp [hz])
      refine ⟨hx, hrest, ?_⟩
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact Or.inl hyUnd
      · exact Or.inr ⟨hrest, ⟨y, hmem, hyUnd⟩⟩

/-! ## 第19条：医疗保障基金范围与专款专用 -/

@[legal_source] def art19 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 19, "0"⟩
  quotation := "医疗保障基金包括基本医疗保险基金、医疗救助基金等。\n医疗保障基金应当执行国家统一的财务和会计制度，专款专用，任何单位和个人不得隐匿、转移、侵占、挪用。"

@[legal_model, legal_non_action] inductive FundKind19 where
  | basicMedicalInsurance
  | medicalAssistance
  deriving DecidableEq, Repr

@[legal_model] def fundKinds19 : LegalModel (List FundKind19) :=
  ⟨{ source := art19
     methods := [.literal]
     conclusion := "医疗保障基金至少包括基本医疗保险基金、医疗救助基金；“等”为开放列举，本模型不穷尽。"
     scopeNote := "只明列两类基金，其他基金不因未列举而排除。" },
   [.basicMedicalInsurance, .medicalAssistance]⟩

@[legal_model] def fundKindMapping19 : LegalModel.EnumerationMapping fundKinds19 where
  entries := [("基本医疗保险基金", [.basicMedicalInsurance]),
    ("医疗救助基金", [.medicalAssistance])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_non_action] inductive FundMisuse19 where
  | conceal
  | transfer
  | occupy
  | misappropriate
  deriving DecidableEq, Repr

@[legal_model] def misuses19 : LegalModel (List FundMisuse19) :=
  ⟨{ source := art19
     methods := [.literal]
     conclusion := "任何单位和个人不得隐匿、转移、侵占、挪用医疗保障基金。"
     scopeNote := "四类行为分列，任意一类成立即可触发；主体不限，包括单位和个人。" },
   [.conceal, .transfer, .occupy, .misappropriate]⟩

@[legal_model] def misuseMapping19 : LegalModel.EnumerationMapping misuses19 where
  entries := [("隐匿", [.conceal]), ("转移", [.transfer]),
    ("侵占", [.occupy]), ("挪用", [.misappropriate])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def misusesList19 : List FundMisuse19 :=
  [.conceal, .transfer, .occupy, .misappropriate]

@[legal_model] def prohibition19 : LegalModel ((FundMisuse19 → FactStatus) → FactStatus) :=
  ⟨{ source := art19
     methods := [.literal]
     conclusion := "任一第19条所列行为核实成立，即违反专款专用禁止性规定。"
     scopeNote := "否定只排除四类行为；事实未定不作否定。"
     externalFacts := ["隐匿、转移、侵占、挪用基金的事实"] },
   fun f => anyStatus (misusesList19.map f)⟩

theorem prohibition19_iff (f : FundMisuse19 → FactStatus) :
    prohibition19.expected f = .established ↔
      ∃ v, v ∈ misusesList19 ∧ f v = .established := by
  simp only [prohibition19]
  rw [anyStatus_established]
  constructor
  · rintro ⟨x, hx, hxest⟩
    obtain ⟨v, hv, hfeq⟩ := List.mem_map.mp hx
    exact ⟨v, hv, by rw [hfeq, hxest]⟩
  · rintro ⟨v, hv, hf⟩
    exact ⟨f v, List.mem_map.mpr ⟨v, hv, rfl⟩, hf⟩

theorem prohibition19_negated_iff (f : FundMisuse19 → FactStatus) :
    prohibition19.expected f = .negated ↔
      ∀ v, v ∈ misusesList19 → f v = .negated := by
  simp only [prohibition19, anyStatus_negated_iff, List.mem_map]
  constructor
  · intro h v hv
    exact h (f v) ⟨v, hv, rfl⟩
  · rintro h _ ⟨v, hv, rfl⟩
    exact h v hv

theorem prohibition19_undetermined_iff (f : FundMisuse19 → FactStatus) :
    prohibition19.expected f = .undetermined ↔
      (∀ v, v ∈ misusesList19 → f v ≠ .established) ∧
      ∃ v, v ∈ misusesList19 ∧ f v = .undetermined := by
  simp only [prohibition19, anyStatus_undetermined_iff, List.mem_map]
  constructor
  · rintro ⟨hAll, ⟨_, ⟨v, hv, rfl⟩, hvUnd⟩⟩
    exact ⟨fun w hw => hAll (f w) ⟨w, hw, rfl⟩, ⟨v, hv, hvUnd⟩⟩
  · rintro ⟨hAll, ⟨v, hv, hvUnd⟩⟩
    exact ⟨fun _ ⟨w, hw, hwEq⟩ => hwEq ▸ hAll w hw, ⟨f v, ⟨v, hv, rfl⟩, hvUnd⟩⟩

/-! ## 第23条：支付范围制定权限——授权结构 -/

@[legal_source] def art23 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 23, "0"⟩
  quotation := "基本医疗保险基金支付范围由国务院医疗保障行政部门组织制定。\n基本医疗保险基金支付范围的确定，应当立足基本医疗保险基金承受能力，满足参保人员合理医疗需求，坚持中西医并重，促进药品、医疗器械合理使用和医药服务质量提升。\n省、自治区、直辖市人民政府可以按照国家有关规定，补充确定本行政区域基本医疗保险基金支付的具体项目和标准，并报国务院医疗保障行政部门备案。"

/-- 国家支付范围的实体内容为授权文件确定的参数，本模型只登记国家层面组织制定职责。 -/
@[legal_model] def nationalScope23 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art23
     methods := [.literal]
     conclusion := "基本医疗保险基金支付范围由国务院医疗保障行政部门组织制定。"
     scopeNote := "支付范围的具体内容由授权文件确定，不在此数值化；基金承受能力、合理医疗需求等判断为外部评价。"
     externalFacts := ["国务院医疗保障行政部门组织制定的支付范围", "基金承受能力与合理医疗需求的判断"] },
   fun formulated => formulated⟩

@[legal_model] def provincialSupplement23 : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art23
     methods := [.literal, .systematic]
     conclusion := "省级人民政府可以按照国家有关规定补充确定本行政区域支付的具体项目和标准，并报国务院医疗保障行政部门备案。"
     scopeNote := "省级补充权的行使须同时满足“按照国家有关规定”与“报备案”两项形式要件；具体项目和标准为外部参数。"
     externalFacts := ["国家有关规定", "省级补充确定的具体项目和标准", "备案事实"] },
   fun frameworkFollowed filed => frameworkFollowed.and filed⟩

theorem provincialSupplement23_iff (f l : FactStatus) :
    provincialSupplement23.expected f l = .established ↔
      f = .established ∧ l = .established := by
  simp [provincialSupplement23, and_established]

/-! ## 第24条：目录的循证医学与经济性评价——外部专业谓词 -/

@[legal_source] def art24 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 24, "0"⟩
  quotation := "国务院医疗保障行政部门应当对纳入支付范围的基本医疗保险药品、医用耗材、医疗服务项目等目录组织开展循证医学和经济性评价。评价结果应当作为确定、调整基本医疗保险基金支付范围的依据。"

@[legal_model, legal_non_action] inductive DirectoryItem24 where
  | drug
  | consumable
  | serviceItem
  deriving DecidableEq, Repr

@[legal_model] def directoryItems24 : LegalModel (List DirectoryItem24) :=
  ⟨{ source := art24
     methods := [.literal]
     conclusion := "应当开展循证医学和经济性评价的目录包括药品、医用耗材、医疗服务项目等；“等”为开放列举。"
     scopeNote := "只明列三类目录，不穷尽“等”字所指。" },
   [.drug, .consumable, .serviceItem]⟩

@[legal_model] def directoryItemMapping24 : LegalModel.EnumerationMapping directoryItems24 where
  entries := [("药品", [.drug]), ("医用耗材", [.consumable]), ("医疗服务项目", [.serviceItem])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def evaluation24 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art24
     methods := [.literal]
     conclusion := "国务院医疗保障行政部门应当对纳入支付范围的目录组织开展循证医学和经济性评价；评价结果作为确定、调整支付范围的依据。"
     scopeNote := "循证医学与经济性评价的方法、数据和结论依赖专业判断，本模型登记为外部谓词，不设定数值门槛。"
     externalFacts := ["循证医学评价结论", "经济性评价结论", "评价结果在确定、调整支付范围中的运用"] },
   fun evaluated => evaluated⟩

theorem evaluation24_iff (s : FactStatus) :
    evaluation24.expected s = .established ↔ s = .established := by
  simp [evaluation24]

/-! ## 第25条：制定支付范围与组织开展评价的听取意见程序 -/

@[legal_source] def art25 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 25, "0"⟩
  quotation := "国务院医疗保障行政部门组织制定基本医疗保险基金支付范围、组织开展循证医学和经济性评价时，应当听取国务院卫生健康、中医药、疾病预防控制、药品监督管理、发展改革、民政、人力资源社会保障、工业和信息化、财政、市场监督管理等部门的意见，并采取适当方式听取医疗机构、药品经营单位、相关企业、专家和参保人员的意见。"

@[legal_model, legal_non_action] inductive Department25 where
  | health
  | tcm
  | diseaseControl
  | drugAdmin
  | developmentReform
  | civilAffairs
  | humanResources
  | industryIt
  | finance
  | marketRegulation
  deriving DecidableEq, Repr

@[legal_model] def departments25 : LegalModel (List Department25) :=
  ⟨{ source := art25
     methods := [.literal]
     conclusion := "应当听取国务院卫生健康、中医药、疾病预防控制、药品监督管理、发展改革、民政、人力资源社会保障、工业和信息化、财政、市场监督管理十个部门的意见。"
     scopeNote := "列明十个部门；实践中是否听取其他部门意见不影响本项要件。" },
   [.health, .tcm, .diseaseControl, .drugAdmin, .developmentReform, .civilAffairs,
    .humanResources, .industryIt, .finance, .marketRegulation]⟩

@[legal_model] def departmentMapping25 : LegalModel.EnumerationMapping departments25 where
  entries := [("卫生健康", [.health]), ("中医药", [.tcm]), ("疾病预防控制", [.diseaseControl]),
    ("药品监督管理", [.drugAdmin]), ("发展改革", [.developmentReform]),
    ("民政", [.civilAffairs]), ("人力资源社会保障", [.humanResources]),
    ("工业和信息化", [.industryIt]), ("财政", [.finance]),
    ("市场监督管理", [.marketRegulation])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_non_action] inductive Stakeholder25 where
  | medicalInstitution
  | pharmacy
  | enterprise
  | expert
  | insuredPerson
  deriving DecidableEq, Repr

@[legal_model] def stakeholders25 : LegalModel (List Stakeholder25) :=
  ⟨{ source := art25
     methods := [.literal]
     conclusion := "应当采取适当方式听取医疗机构、药品经营单位、相关企业、专家和参保人员的意见。"
     scopeNote := "“适当方式”由行政机关裁量；本模型只计算五类主体是否均被听取。" },
   [.medicalInstitution, .pharmacy, .enterprise, .expert, .insuredPerson]⟩

@[legal_model] def stakeholderMapping25 : LegalModel.EnumerationMapping stakeholders25 where
  entries := [("医疗机构", [.medicalInstitution]), ("药品经营单位", [.pharmacy]),
    ("相关企业", [.enterprise]), ("专家", [.expert]), ("参保人员", [.insuredPerson])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def hearing25 :
    LegalModel ((Department25 → FactStatus) → (Stakeholder25 → FactStatus) → FactStatus) :=
  ⟨{ source := art25
     methods := [.literal]
     conclusion := "制定支付范围或组织评价时，须听取十个国务院部门意见，并以适当方式听取五类社会主体的意见；两组意见均须听取。"
     scopeNote := "听取方式留裁量；任一类主体未听取即不满足程序要件；事实未定不作否定。"
     externalFacts := ["是否听取各部门意见", "是否采取适当方式听取各社会主体意见"] },
   fun departments stakeholders =>
     (allStatus (departments25.expected.map departments)).and
       (allStatus (stakeholders25.expected.map stakeholders))⟩

theorem hearing25_iff (d : Department25 → FactStatus) (s : Stakeholder25 → FactStatus) :
    hearing25.expected d s = .established ↔
      (∀ x, x ∈ departments25.expected → d x = .established) ∧
      (∀ y, y ∈ stakeholders25.expected → s y = .established) := by
  simp only [hearing25, and_established, allStatus_map_iff]

theorem hearing25_negated_iff (d : Department25 → FactStatus) (s : Stakeholder25 → FactStatus) :
    hearing25.expected d s = .negated ↔
      (∃ x ∈ departments25.expected, d x = .negated) ∨
      (∃ y ∈ stakeholders25.expected, s y = .negated) := by
  simp only [hearing25, and_negated_iff, allStatus_map_negated_iff]

theorem hearing25_undetermined_iff (d : Department25 → FactStatus) (s : Stakeholder25 → FactStatus) :
    hearing25.expected d s = .undetermined ↔
      (∀ x ∈ departments25.expected, d x ≠ .negated) ∧
      (∀ y ∈ stakeholders25.expected, s y ≠ .negated) ∧
      ((∃ x ∈ departments25.expected, d x = .undetermined) ∨
       (∃ y ∈ stakeholders25.expected, s y = .undetermined)) := by
  have hd : allStatus (departments25.expected.map d) ≠ .negated ↔
      ∀ x ∈ departments25.expected, d x ≠ .negated := by
    rw [ne_eq, allStatus_map_negated_iff]
    constructor
    · intro h x hx hneg; exact h ⟨x, hx, hneg⟩
    · rintro h ⟨x, hx, hneg⟩; exact h x hx hneg
  have hs : allStatus (stakeholders25.expected.map s) ≠ .negated ↔
      ∀ y ∈ stakeholders25.expected, s y ≠ .negated := by
    rw [ne_eq, allStatus_map_negated_iff]
    constructor
    · intro h y hy hneg; exact h ⟨y, hy, hneg⟩
    · rintro h ⟨y, hy, hneg⟩; exact h y hy hneg
  simp only [hearing25, and_undetermined_iff, hd, hs, allStatus_map_undetermined_iff]
  constructor
  · rintro ⟨hD, hS, ⟨_, hx⟩ | ⟨_, hy⟩⟩
    · exact ⟨hD, hS, Or.inl hx⟩
    · exact ⟨hD, hS, Or.inr hy⟩
  · rintro ⟨hD, hS, hx | hy⟩
    · exact ⟨hD, hS, Or.inl ⟨hD, hx⟩⟩
    · exact ⟨hD, hS, Or.inr ⟨hS, hy⟩⟩

/-! ## 第27条：应急支付范围临时调整 -/

@[legal_source] def art27 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 27, "0"⟩
  quotation := "发生重大传染病疫情等紧急情况时，国务院医疗保障行政部门在听取国务院卫生健康、中医药、疾病预防控制、药品监督管理、工业和信息化等部门意见的基础上，可以会同国务院财政部门提出对基本医疗保险基金支付范围的临时调整方案，报国务院批准后实施。"

@[legal_model, legal_non_action] inductive EmergencyDept27 where
  | health
  | tcm
  | diseaseControl
  | drugAdmin
  | industryIt
  deriving DecidableEq, Repr

@[legal_model] def emergencyDepts27 : LegalModel (List EmergencyDept27) :=
  ⟨{ source := art27
     methods := [.literal]
     conclusion := "临时调整须听取国务院卫生健康、中医药、疾病预防控制、药品监督管理、工业和信息化五个部门的意见。"
     scopeNote := "仅列第27条明示的五个部门。" },
   [.health, .tcm, .diseaseControl, .drugAdmin, .industryIt]⟩

@[legal_model] def emergencyDeptMapping27 : LegalModel.EnumerationMapping emergencyDepts27 where
  entries := [("卫生健康", [.health]), ("中医药", [.tcm]),
    ("疾病预防控制", [.diseaseControl]), ("药品监督管理", [.drugAdmin]),
    ("工业和信息化", [.industryIt])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def emergencyAdjustment27 :
    LegalModel (FactStatus → (EmergencyDept27 → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art27
     methods := [.literal]
     conclusion := "发生重大传染病疫情等紧急情况，听取五个部门意见，经国务院医疗保障行政部门会同财政部门提出临时调整方案并报国务院批准后，方可实施支付范围临时调整。"
     scopeNote := "“可以”赋予是否提出方案的裁量；本模型只判定已提出方案时应满足的法定条件，不计算是否应当提出。"
     assumptions := ["紧急情况、听取意见、提出方案、国务院批准分别核定。"]
     externalFacts := ["重大传染病疫情等紧急情况", "听取五个部门意见", "会同财政部门提出方案", "国务院批准"] },
   fun emergency opinions financeJoint approved =>
     emergency.and ((allStatus (emergencyDepts27.expected.map opinions)).and
       (financeJoint.and approved))⟩

theorem emergencyAdjustment27_iff (e : FactStatus) (o : EmergencyDept27 → FactStatus)
    (f a : FactStatus) :
    emergencyAdjustment27.expected e o f a = .established ↔
      e = .established ∧ (∀ d, d ∈ emergencyDepts27.expected → o d = .established) ∧
        f = .established ∧ a = .established := by
  simp only [emergencyAdjustment27, and_established, allStatus_map_iff]

/-! ## 第28条：定点管理与定点医药机构义务 -/

@[legal_source] def art28 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 28, "0"⟩
  quotation := "基本医疗保险实行医疗机构、药品经营单位定点管理。\n实行定点管理的医疗机构、药品经营单位（以下统称定点医药机构）应当建立并执行医疗保障基金使用内部控制制度，由专门机构或者人员负责医疗保障基金使用管理工作，组织开展医疗保障基金使用相关制度、政策的培训，定期检查本单位医疗保障基金使用情况。\n定点医药机构应当妥善保管与医疗保障基金使用有关的资料，及时向医疗保障经办机构报送医疗保障基金使用相关数据，并向医疗保障行政部门报告医疗保障基金使用监督管理所需的必要信息。"

@[legal_model, legal_non_action] inductive DesignatedBody28 where
  | medicalInstitution
  | drugUnit
  deriving DecidableEq, Repr

@[legal_model] def designatedBodies28 : LegalModel (List DesignatedBody28) :=
  ⟨{ source := art28
     methods := [.literal]
     conclusion := "基本医疗保险对医疗机构、药品经营单位实行定点管理，二者合称定点医药机构。"
     scopeNote := "两类主体分别编码。" },
   [.medicalInstitution, .drugUnit]⟩

@[legal_model] def designatedBodyMapping28 : LegalModel.EnumerationMapping designatedBodies28 where
  entries := [("医疗机构", [.medicalInstitution]), ("药品经营单位", [.drugUnit])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_non_action] inductive FundDuty28 where
  | internalControl
  | specializedResponsibility
  | training
  | periodicInspection
  | recordsKeeping
  | dataReporting
  | infoReporting
  deriving DecidableEq, Repr

@[legal_model] def duties28 : LegalModel (List FundDuty28) :=
  ⟨{ source := art28
     methods := [.literal]
     conclusion := "定点医药机构应建立并执行基金使用内控，由专门机构或人员负责，开展培训，定期检查，妥善保管资料，及时向经办机构报送数据并向行政部门报告必要信息。"
     scopeNote := "各义务分别判定，任一项未履行不当然覆盖其他项。" },
   [.internalControl, .specializedResponsibility, .training, .periodicInspection,
    .recordsKeeping, .dataReporting, .infoReporting]⟩

@[legal_model] def dutyMapping28 : LegalModel.EnumerationMapping duties28 where
  entries := [("建立并执行医疗保障基金使用内部控制制度", [.internalControl]),
    ("由专门机构或者人员负责", [.specializedResponsibility]),
    ("培训", [.training]), ("定期检查", [.periodicInspection]),
    ("妥善保管", [.recordsKeeping]), ("及时向医疗保障经办机构报送", [.dataReporting]),
    ("报告医疗保障基金使用监督管理所需的必要信息", [.infoReporting])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def dutyCompliance28 : LegalModel ((FundDuty28 → FactStatus) → FactStatus) :=
  ⟨{ source := art28
     methods := [.literal]
     conclusion := "七项定点医药机构基金使用相关义务全部履行，方满足本条义务要求。"
     scopeNote := "七项全部成立方为成立；任一项已核实未履行即为否定，其余项即使未定也不影响否定；无否定项而存在未定项时整体未定。"
     externalFacts := ["各义务是否履行的事实"] },
   fun f => allStatus (duties28.expected.map f)⟩

theorem dutyCompliance28_iff (f : FundDuty28 → FactStatus) :
    (dutyCompliance28.expected f = .established ↔
        ∀ d, d ∈ duties28.expected → f d = .established) ∧
      (dutyCompliance28.expected f = .negated ↔
        ∃ d ∈ duties28.expected, f d = .negated) ∧
      (dutyCompliance28.expected f = .undetermined ↔
        (∀ d ∈ duties28.expected, f d ≠ .negated) ∧
        ∃ d ∈ duties28.expected, f d = .undetermined) := by
  simp only [dutyCompliance28, allStatus_map_iff, allStatus_map_negated_iff,
    allStatus_map_undetermined_iff]
  simp

/-- 强三值合取：内控已核实未履行、培训待核、其余履行时，整体已是否定。 -/
theorem dutyCompliance28_negated_with_pending :
    dutyCompliance28.expected (fun d =>
      if d = .internalControl then .negated
      else if d = .training then .undetermined
      else .established) = .negated := by
  decide

/-- 无否定项而培训或仅资料保管一项待核、其余已履行时，整体待核；资料保管待核不得塌缩为否定。 -/
theorem dutyCompliance28_pending :
    dutyCompliance28.expected (fun d =>
      if d = .training then .undetermined else .established) = .undetermined ∧
    dutyCompliance28.expected (fun d =>
      if d = .recordsKeeping then .undetermined else .established) = .undetermined ∧
    dutyCompliance28.expected (fun d =>
      if d = .recordsKeeping then .undetermined else .established) ≠ .negated := by
  decide

/-! ## 辅助引文（不建模型）：第20、21、22、26条 -/

@[legal_source] def art20 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 20, "0"⟩
  quotation := "税务机关应当按照规定征缴基本医疗保险费（含生育保险费）。基本医疗保险基金纳入社会保障基金财政专户管理。"

@[legal_source] def art21 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 21, "0"⟩
  quotation := "医疗救助基金通过财政预算、社会捐赠等多渠道筹集，实行专项管理、专账核算，纳入社会保障基金财政专户管理。\n县级以上地方人民政府根据经济社会发展水平和财力状况，合理安排医疗救助补助资金。"

@[legal_source] def art22 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 22, "0"⟩
  quotation := "基本医疗保险基金管理遵循以收定支、收支平衡的原则，确保基金稳定、可持续运行。\n统筹地区人民政府建立基本医疗保险基金风险管控机制，加强基金精算分析，构建中长期收支平衡机制和应急处置机制，保障基本医疗保险基金按照规定支付。\n基本医疗保险基金预算应当按照收支平衡的原则编制。财政部门会同医疗保障行政部门加强基本医疗保险基金预算执行监督，强化预算绩效管理。\n国家推进基本医疗保险省级统筹。"

@[legal_source] def art26 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 26, "0"⟩
  quotation := "国家建立并完善药品、医用耗材集中采购制度。\n国家健全基本医疗保险基金支付机制，针对不同医疗服务特点，实行多元复合式医疗保险支付方式，实施并完善符合中医药服务特点的支付方式。"

end CnLaw.Semantics.Social.MedicalInsurance.Fund
