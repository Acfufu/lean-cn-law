import CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-!
# 《中华人民共和国合伙企业法》第一章总则与第二章第一节普通合伙设立
（第 1、2、4–15、17–19 条，共 17 条；第 3、16 条已由既有专题模块覆盖）

法源：《中华人民共和国合伙企业法》（2006 年修订，2007-06-01 施行，`cn_03_012`）。
官方公开文本：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html

核心建模要点：
1. 严格区分三值事实状态（`.established` / `.negated` / `.undetermined`），绝不将未核清事实静默折叠为否定；
2. 全部金额采用人民币整数“分”，法定 20 日登记审批期限（第 10 条）与 15 日变更登记期限（第 13 条）
   均接入 `CnLaw.Kernel.TimePeriod` 精确公历日期运算；
3. 对第 19 条第 1 款“经全体合伙人签名、盖章后生效”的并列读法（须同时签名且盖章）与选一读法
   （签名或盖章即可，参照《民法典》第 490 条实务口径）并列建立 `.unverified` 候选解释，
   并以全称等价定理精确刻画二者语义分歧域。
-/

namespace CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.GeneralAndFormation
open CnLaw CnLaw.Organization CnLaw.TimePeriod CnLaw.Interpretation
open CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-! ## 第 1 条 · 立法目的与保护对象 -/

@[legal_source]
def art1Source : LawSource.SourceText :=
  family.source .v2006 1 "1" "为了规范合伙企业的行为，保护合伙企业及其合伙人、债权人的合法权益，维护社会经济秩序，促进社会主义市场经济的发展，制定本法。"

/-- 第 1 条明列的三类合法权益保护主体。 -/
@[legal_model, legal_non_action]
inductive ProtectedSubject where
  | partnershipEnterprise
  | partner
  | creditor
  deriving DecidableEq, Repr

@[legal_model]
def art1ProtectedSubjects : LegalModel (List ProtectedSubject) :=
  LegalModel.literal art1Source
    "第 1 条明确保护合伙企业、合伙人与债权人三类主体的合法权益。"
    "仅刻画总则保护对象范围，具体请求权基础须结合各分章实体条文。"
    [.partnershipEnterprise, .partner, .creditor]

@[legal_model]
def art1ProtectedSubjectTerms : LegalModel.EnumerationMapping art1ProtectedSubjects :=
  art1ProtectedSubjects.mapAtoms
    [("合伙企业", .partnershipEnterprise), ("合伙人", .partner), ("债权人", .creditor)]

/-- 第 1 条保护范围核验：主体须属三类受保护主体之一且所涉权益合法。 -/
@[legal_model]
def art1ProtectionApplies : LegalModel (Option ProtectedSubject → FactStatus → FactStatus) :=
  LegalModel.literal art1Source
    "当主体确属合伙企业、合伙人或债权人且主张之权益具合法性时，落入第 1 条保护范围；主体未明或权益合法性未核清时保持待定。"
    "不替代具体违约或侵权构成要件。"
    (fun subj? lawfulInterest =>
      match subj? with
      | none => match lawfulInterest with | .negated => .negated | _ => .undetermined
      | some _ => lawfulInterest)
    (externalFacts := ["主张保护的主体身份", "所涉权益的合法性"])

theorem art1_protection_established_iff (subj? : Option ProtectedSubject) (lawful : FactStatus) :
    art1ProtectionApplies.expected subj? lawful = .established ↔
      subj?.isSome = true ∧ lawful = .established := by
  cases subj? <;> cases lawful <;> simp [art1ProtectionApplies, LegalModel.literal]

theorem art1_protection_negated_iff (subj? : Option ProtectedSubject) (lawful : FactStatus) :
    art1ProtectionApplies.expected subj? lawful = .negated ↔
      lawful = .negated := by
  cases subj? <;> cases lawful <;> simp [art1ProtectionApplies, LegalModel.literal]

/-! ## 第 2 条 · 合伙企业类型、主体构成与债务责任上限 -/

@[legal_source]
def art2p1Source : LawSource.SourceText :=
  family.source .v2006 2 "1" "本法所称合伙企业，是指自然人、法人和其他组织依照本法在中国境内设立的普通合伙企业和有限合伙企业。"

@[legal_source]
def art2p2Source : LawSource.SourceText :=
  family.source .v2006 2 "2" "普通合伙企业由普通合伙人组成，合伙人对合伙企业债务承担无限连带责任。本法对普通合伙人承担责任的形式有特别规定的，从其规定。"

@[legal_source]
def art2p3Source : LawSource.SourceText :=
  family.source .v2006 2 "3" "有限合伙企业由普通合伙人和有限合伙人组成，普通合伙人对合伙企业债务承担无限连带责任，有限合伙人以其认缴的出资额为限对合伙企业债务承担责任。"

@[legal_model, legal_non_action]
inductive FounderKind where
  | naturalPerson
  | legalPerson
  | otherOrganization
  deriving DecidableEq, Repr

@[legal_model, legal_non_action]
inductive EnterpriseForm where
  | generalPartnership
  | limitedPartnership
  deriving DecidableEq, Repr

@[legal_model, legal_non_action]
inductive PartnerRole where
  | generalPartner
  | limitedPartner
  deriving DecidableEq, Repr

/-- 第 2 条规定的责任形态结果分类（输出结构体标签，实质判断由 `art2DebtLiability` 绑定）。 -/
@[legal_auxiliary "第 2 条责任分流函数的输出分类标签，实质判断由 art2DebtLiability 绑定"]
inductive Art2LiabilityRegime where
  | unlimitedJointAndSeveral
  | specialStatutoryRule
  | cappedAtSubscribed (capFen : Nat)
  | compositionMismatch
  deriving DecidableEq, Repr

@[legal_model]
def art2EnterpriseForms : LegalModel (List EnterpriseForm) :=
  LegalModel.literal art2p1Source
    "本法调整普通合伙企业和有限合伙企业两类组织形式。"
    "特殊普通合伙属普通合伙企业之特别类型（见第 55 条）。"
    [.generalPartnership, .limitedPartnership]

@[legal_model]
def art2EnterpriseFormTerms : LegalModel.EnumerationMapping art2EnterpriseForms :=
  art2EnterpriseForms.mapAtoms
    [("普通合伙企业", .generalPartnership), ("有限合伙企业", .limitedPartnership)]

@[legal_model]
def art2PartnerRoles : LegalModel (List PartnerRole) :=
  LegalModel.literal art2p3Source
    "合伙企业中的合伙人分为普通合伙人和有限合伙人两类角色。"
    "普通合伙企业仅由普通合伙人组成，有限合伙企业由普通合伙人和有限合伙人组成。"
    [.generalPartner, .limitedPartner]

@[legal_model]
def art2PartnerRoleTerms : LegalModel.EnumerationMapping art2PartnerRoles :=
  art2PartnerRoles.mapAtoms
    [("普通合伙人", .generalPartner), ("有限合伙人", .limitedPartner)]

@[legal_model]
def art2FounderKinds : LegalModel (List FounderKind) :=
  LegalModel.literal art2p1Source
    "合伙企业可由自然人、法人和其他组织依法在中国境内设立。"
    "普通合伙人禁入身份另见第 3 条。"
    [.naturalPerson, .legalPerson, .otherOrganization]

@[legal_model]
def art2FounderTerms : LegalModel.EnumerationMapping art2FounderKinds :=
  art2FounderKinds.mapAtoms
    [("自然人", .naturalPerson), ("法人", .legalPerson), ("其他组织", .otherOrganization)]

/-- 第 2 条第 1 款适用范围判定：设立主体属于法定三类、在中国境内且依本法设立为两类合伙企业之一。 -/
@[legal_model]
def art2StatutoryScope : LegalModel (Option FounderKind → Option EnterpriseForm → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art2p1Source
    "主体属自然人/法人/其他组织、组织形式属普通或有限合伙、且依法在中国境内设立时，受本法调整。"
    "不替代第 14 条与第 61 条具体设立条件核查。"
    (fun founder? form? inChina formedUnderLaw =>
      let founderOk := match founder? with | some _ => FactStatus.established | none => .undetermined
      let formOk := match form? with | some _ => FactStatus.established | none => .undetermined
      founderOk.and (formOk.and (inChina.and formedUnderLaw)))
    (externalFacts := ["设立主体类别", "合伙企业组织形式", "是否在中国境内设立", "是否依照本法设立"])

theorem art2_scope_established_iff (f? : Option FounderKind) (e? : Option EnterpriseForm)
    (inCn byLaw : FactStatus) :
    art2StatutoryScope.expected f? e? inCn byLaw = .established ↔
      f?.isSome = true ∧ e?.isSome = true ∧ inCn = .established ∧ byLaw = .established := by
  cases f? <;> cases e? <;> cases inCn <;> cases byLaw <;>
    simp [art2StatutoryScope, LegalModel.literal, FactStatus.and]

theorem art2_scope_negated_iff (f? : Option FounderKind) (e? : Option EnterpriseForm)
    (inCn byLaw : FactStatus) :
    art2StatutoryScope.expected f? e? inCn byLaw = .negated ↔
      inCn = .negated ∨ byLaw = .negated := by
  cases f? <;> cases e? <;> cases inCn <;> cases byLaw <;>
    simp [art2StatutoryScope, LegalModel.literal, FactStatus.and]

/-- 第 2 条第 2、3 款债务责任形态与有限合伙人认缴出资额封顶计算（金额单位：人民币分）。
- 普通合伙企业仅由普通合伙人组成；若误传有限合伙人角色，返回 `.compositionMismatch`；
- 普通合伙人在无本法特别规定（如第二章第六节特殊普通合伙）时承担无限连带责任；
- 有限合伙人以其认缴出资额（`subscribedFen`）为限承担责任，即对单笔到期债务封顶 `min debtFen subscribedFen`。 -/
@[legal_model]
def art2DebtLiability :
    LegalModel (EnterpriseForm → PartnerRole → Bool → Nat → Nat → Art2LiabilityRegime) :=
  LegalModel.literal art2p2Source
    "普通合伙人默认承担无限连带责任，有法定特别规定从其规定；有限合伙人仅存在于有限合伙企业中，以其认缴出资额为限承担责任。"
    "具体清偿顺位与表见普通合伙人例外另见第 38、57、76 条。"
    (fun form role hasSpecialRule debtFen subscribedFen =>
      match form, role with
      | .generalPartnership, .limitedPartner => .compositionMismatch
      | .generalPartnership, .generalPartner =>
        if hasSpecialRule then .specialStatutoryRule else .unlimitedJointAndSeveral
      | .limitedPartnership, .generalPartner =>
        if hasSpecialRule then .specialStatutoryRule else .unlimitedJointAndSeveral
      | .limitedPartnership, .limitedPartner =>
        .cappedAtSubscribed (min debtFen subscribedFen))
    (supporting := [.related art2p3Source "有限合伙企业中普通合伙人与有限合伙人责任分流"])
    (externalFacts := ["企业类型", "合伙人身份", "是否适用本法特别责任规定", "合伙企业债务额（分）", "有限合伙人认缴出资额（分）"])

theorem art2_liability_full_characterization (form : EnterpriseForm) (role : PartnerRole)
    (special : Bool) (debt sub : Nat) :
    (art2DebtLiability.expected form role special debt sub = .compositionMismatch ↔
      form = .generalPartnership ∧ role = .limitedPartner) ∧
    (art2DebtLiability.expected form role special debt sub = .specialStatutoryRule ↔
      role = .generalPartner ∧ special = true) ∧
    (art2DebtLiability.expected form role special debt sub = .unlimitedJointAndSeveral ↔
      role = .generalPartner ∧ special = false) ∧
    (∀ cap, art2DebtLiability.expected form role special debt sub = .cappedAtSubscribed cap ↔
      form = .limitedPartnership ∧ role = .limitedPartner ∧ cap = min debt sub) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases form <;> cases role <;> cases special <;> simp [art2DebtLiability, LegalModel.literal]
  · cases form <;> cases role <;> cases special <;> simp [art2DebtLiability, LegalModel.literal]
  · cases form <;> cases role <;> cases special <;> simp [art2DebtLiability, LegalModel.literal]
  · intro cap
    cases form <;> cases role <;> cases special <;>
      simp [art2DebtLiability, LegalModel.literal, eq_comm]

theorem art2_lp_cap_le_both (special : Bool) (debt sub cap : Nat)
    (h : art2DebtLiability.expected .limitedPartnership .limitedPartner special debt sub =
      .cappedAtSubscribed cap) :
    cap ≤ debt ∧ cap ≤ sub := by
  simp [art2DebtLiability, LegalModel.literal] at h
  subst h
  exact ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩

/-! ## 第 4 条 · 书面合伙协议与协商一致 -/

@[legal_source]
def art4Source : LawSource.SourceText :=
  family.source .v2006 4 "1" "合伙协议依法由全体合伙人协商一致、以书面形式订立。"

@[legal_model]
def art4AgreementFormation : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art4Source
    "合伙协议须同时满足依法订立、全体合伙人协商一致及书面形式三项要件。"
    "生效签章要件与必备条款另见第 18、19 条。"
    (fun lawful unanimousConsultation writtenForm =>
      lawful.and (unanimousConsultation.and writtenForm))
    (externalFacts := ["是否依法订立", "是否经全体合伙人协商一致", "是否采用书面形式"])

theorem art4_formation_established_iff (l u w : FactStatus) :
    art4AgreementFormation.expected l u w = .established ↔
      l = .established ∧ u = .established ∧ w = .established := by
  cases l <;> cases u <;> cases w <;> decide

theorem art4_formation_negated_iff (l u w : FactStatus) :
    art4AgreementFormation.expected l u w = .negated ↔
      l = .negated ∨ u = .negated ∨ w = .negated := by
  cases l <;> cases u <;> cases w <;> decide

/-! ## 第 5 条 · 订立协议与设立企业四项基本原则 -/

@[legal_source]
def art5Source : LawSource.SourceText :=
  family.source .v2006 5 "1" "订立合伙协议、设立合伙企业，应当遵循自愿、平等、公平、诚实信用原则。"

@[legal_model, legal_non_action]
inductive FormationPrinciple where
  | voluntariness
  | equality
  | fairness
  | goodFaith
  deriving DecidableEq, Repr

@[legal_model]
def art5Principles : LegalModel (List FormationPrinciple) :=
  LegalModel.literal art5Source
    "第 5 条列明自愿、平等、公平、诚实信用四项基本原则。"
    "具体欺诈、胁迫或显失公平的撤销与无效后果另依《民法典》总则编判定。"
    [.voluntariness, .equality, .fairness, .goodFaith]

@[legal_model]
def art5PrincipleTerms : LegalModel.EnumerationMapping art5Principles :=
  art5Principles.mapAtoms
    [("自愿", .voluntariness), ("平等", .equality), ("公平", .fairness), ("诚实信用", .goodFaith)]

@[legal_model]
def art5PrincipleCompliance : LegalModel ((FormationPrinciple → FactStatus) → FactStatus) :=
  LegalModel.literal art5Source
    "四项基本原则须同时遵守；任一项被证伪即构成违反原则，其余未核清则待定。"
    "原则性条款的事实认定须由裁判者结合个案行为外部输入。"
    (fun holds =>
      (holds .voluntariness).and
        ((holds .equality).and ((holds .fairness).and (holds .goodFaith))))
    (externalFacts := ["自愿、平等、公平、诚实信用四项原则在个案中的遵守情况"])

theorem art5_compliance_established_iff (h : FormationPrinciple → FactStatus) :
    art5PrincipleCompliance.expected h = .established ↔
      h .voluntariness = .established ∧ h .equality = .established ∧
      h .fairness = .established ∧ h .goodFaith = .established := by
  simp [art5PrincipleCompliance, LegalModel.literal, FactStatus.and_eq_established_iff]

theorem art5_compliance_negated_iff (h : FormationPrinciple → FactStatus) :
    art5PrincipleCompliance.expected h = .negated ↔
      h .voluntariness = .negated ∨ h .equality = .negated ∨
      h .fairness = .negated ∨ h .goodFaith = .negated := by
  simp [art5PrincipleCompliance, LegalModel.literal, fs_and_eq_negated_iff]

/-! ## 第 6 条 · 所得税穿透课税原则（合伙人分别缴纳） -/

@[legal_source]
def art6Source : LawSource.SourceText :=
  family.source .v2006 6 "1" "合伙企业的生产经营所得和其他所得，按照国家有关税收规定，由合伙人分别缴纳所得税。"

@[legal_model, legal_non_action]
inductive IncomeCategory where
  | operatingIncome
  | otherIncome
  deriving DecidableEq, Repr

@[legal_model]
def art6IncomeCategories : LegalModel (List IncomeCategory) :=
  LegalModel.literal art6Source
    "第 6 条明列合伙企业生产经营所得与其他所得两类应税所得。"
    "具体应税所得划分另依国家税收规定核定。"
    [.operatingIncome, .otherIncome]

@[legal_model]
def art6IncomeCategoryTerms : LegalModel.EnumerationMapping art6IncomeCategories :=
  art6IncomeCategories.mapAtoms
    [("生产经营所得", .operatingIncome), ("其他所得", .otherIncome)]

@[legal_model]
structure Art6TaxAllocation where
  partnerTaxObligation : FactStatus
  enterpriseCorporateTaxExempt : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art6PassThroughTax : LegalModel (Option IncomeCategory → FactStatus → FactStatus → Art6TaxAllocation) :=
  LegalModel.literal art6Source
    "合伙企业的生产经营所得和其他所得不征收企业层面所得税，依国家税收规定由各合伙人分别缴纳所得税。"
    "具体应纳税所得额计算、先分后税口径与税率另依财税〔2008〕159 号及所得税法核定。"
    (fun cat? hasTaxableIncome conformsNationalTaxRules =>
      let scopeOk := match cat? with
        | some _ => hasTaxableIncome.and conformsNationalTaxRules
        | none => match hasTaxableIncome, conformsNationalTaxRules with
          | .negated, _ | _, .negated => .negated
          | _, _ => .undetermined
      ⟨scopeOk, scopeOk⟩)
    (externalFacts := ["所得类别（生产经营所得或其他所得）", "是否存在应税所得", "是否符合国家有关税收规定"])

theorem art6_tax_established_iff (cat? : Option IncomeCategory) (inc rules : FactStatus) :
    let res := art6PassThroughTax.expected cat? inc rules
    (res.partnerTaxObligation = .established ↔
      cat?.isSome = true ∧ inc = .established ∧ rules = .established) ∧
    (res.enterpriseCorporateTaxExempt = .established ↔
      cat?.isSome = true ∧ inc = .established ∧ rules = .established) := by
  cases cat? <;> cases inc <;> cases rules <;>
    simp [art6PassThroughTax, LegalModel.literal, FactStatus.and]

theorem art6_tax_negated_iff (cat? : Option IncomeCategory) (inc rules : FactStatus) :
    let res := art6PassThroughTax.expected cat? inc rules
    (res.partnerTaxObligation = .negated ↔ inc = .negated ∨ rules = .negated) ∧
    (res.enterpriseCorporateTaxExempt = .negated ↔ inc = .negated ∨ rules = .negated) := by
  cases cat? <;> cases inc <;> cases rules <;>
    simp [art6PassThroughTax, LegalModel.literal, FactStatus.and]

/-! ## 第 7 条 · 守法、道德与社会责任义务 -/

@[legal_source]
def art7Source : LawSource.SourceText :=
  family.source .v2006 7 "1" "合伙企业及其合伙人必须遵守法律、行政法规，遵守社会公德、商业道德，承担社会责任。"

@[legal_model]
structure Art7ComplianceInput where
  lawAndAdminReg : FactStatus
  socialMorality : FactStatus
  commercialEthics : FactStatus
  socialResponsibility : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art7StatutoryDuty : LegalModel (Art7ComplianceInput → FactStatus) :=
  LegalModel.literal art7Source
    "合伙企业及其合伙人须同时遵守法律行政法规、社会公德、商业道德并承担社会责任。"
    "具体违法行为的行政、民事或刑事责任另见第五章及相关法律。"
    (fun x =>
      x.lawAndAdminReg.and
        (x.socialMorality.and (x.commercialEthics.and x.socialResponsibility)))
    (externalFacts := ["是否遵守法律行政法规", "是否遵守社会公德", "是否遵守商业道德", "是否承担社会责任"])

theorem art7_duty_established_iff (x : Art7ComplianceInput) :
    art7StatutoryDuty.expected x = .established ↔
      x.lawAndAdminReg = .established ∧ x.socialMorality = .established ∧
      x.commercialEthics = .established ∧ x.socialResponsibility = .established := by
  rcases x with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem art7_duty_negated_iff (x : Art7ComplianceInput) :
    art7StatutoryDuty.expected x = .negated ↔
      x.lawAndAdminReg = .negated ∨ x.socialMorality = .negated ∨
      x.commercialEthics = .negated ∨ x.socialResponsibility = .negated := by
  rcases x with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-! ## 第 8 条 · 合法财产与权益受法律保护 -/

@[legal_source]
def art8Source : LawSource.SourceText :=
  family.source .v2006 8 "1" "合伙企业及其合伙人的合法财产及其权益受法律保护。"

@[legal_model]
def art8PropertyProtection : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art8Source
    "归属合伙企业或其合伙人且性质合法的财产与权益受法律保护。"
    "合法性权属争议与救济程序另依《民法典》及诉讼法核定。"
    (fun belongsToFirmOrPartner isLawful => belongsToFirmOrPartner.and isLawful)
    (externalFacts := ["财产或权益是否归属合伙企业或其合伙人", "该财产或权益是否合法"])

theorem art8_protection_established_iff (b l : FactStatus) :
    art8PropertyProtection.expected b l = .established ↔
      b = .established ∧ l = .established := by
  cases b <;> cases l <;> decide

theorem art8_protection_negated_iff (b l : FactStatus) :
    art8PropertyProtection.expected b l = .negated ↔
      b = .negated ∨ l = .negated := by
  cases b <;> cases l <;> decide

/-! ## 第 9 条 · 设立登记申请文件与前置审批 -/

@[legal_source]
def art9p1Source : LawSource.SourceText :=
  family.source .v2006 9 "1" "申请设立合伙企业，应当向企业登记机关提交登记申请书、合伙协议书、合伙人身份证明等文件。"

@[legal_source]
def art9p2Source : LawSource.SourceText :=
  family.source .v2006 9 "2" "合伙企业的经营范围中有属于法律、行政法规规定在登记前须经批准的项目的，该项经营业务应当依法经过批准，并在登记时提交批准文件。"

@[legal_model]
structure Art9FilingInput where
  applicationForm : FactStatus
  agreementDocument : FactStatus
  identityCertificates : FactStatus
  hasPreApprovalProject : FactStatus
  preApprovalGranted : FactStatus
  preApprovalDocSubmitted : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art9ApplicationComplete : LegalModel (Art9FilingInput → FactStatus) :=
  LegalModel.literal art9p1Source
    "设立登记须提交登记申请书、合伙协议书、合伙人身份证明；经营范围含前置审批项目的，还须依法获批并提交批准文件。"
    "具体登记机关现行职权对应国家市场监督管理总局及地方市场监管部门。"
    (fun x =>
      let baseDocs := x.applicationForm.and (x.agreementDocument.and x.identityCertificates)
      let approvalGate := fs_if x.hasPreApprovalProject
        (x.preApprovalGranted.and x.preApprovalDocSubmitted)
        .established
      baseDocs.and approvalGate)
    (supporting := [.related art9p2Source "经营范围含登记前须经批准项目时的审批及交件义务"])
    (externalFacts := ["登记申请书、合伙协议书、身份证明提交情况", "是否含前置审批项目", "前置审批获批与批准文件提交情况"])

theorem art9_complete_established_iff (x : Art9FilingInput) :
    art9ApplicationComplete.expected x = .established ↔
      x.applicationForm = .established ∧ x.agreementDocument = .established ∧
      x.identityCertificates = .established ∧
      (x.hasPreApprovalProject = .negated ∨
        (x.hasPreApprovalProject = .established ∧
         x.preApprovalGranted = .established ∧ x.preApprovalDocSubmitted = .established)) := by
  rcases x with ⟨a, b, c, p, g, s⟩
  cases a <;> cases b <;> cases c <;> cases p <;> cases g <;> cases s <;> decide

theorem art9_complete_negated_iff (x : Art9FilingInput) :
    art9ApplicationComplete.expected x = .negated ↔
      x.applicationForm = .negated ∨ x.agreementDocument = .negated ∨
      x.identityCertificates = .negated ∨
      (x.hasPreApprovalProject = .established ∧
        (x.preApprovalGranted = .negated ∨ x.preApprovalDocSubmitted = .negated)) := by
  rcases x with ⟨a, b, c, p, g, s⟩
  cases a <;> cases b <;> cases c <;> cases p <;> cases g <;> cases s <;> decide

/-! ## 第 10 条 · 当场登记与 20 日决定期限及不予登记书面说理 -/

@[legal_source]
def art10p1Source : LawSource.SourceText :=
  family.source .v2006 10 "1" "申请人提交的登记申请材料齐全、符合法定形式，企业登记机关能够当场登记的，应予当场登记，发给营业执照。"

@[legal_source]
def art10p2Source : LawSource.SourceText :=
  family.source .v2006 10 "2" "除前款规定情形外，企业登记机关应当自受理申请之日起二十日内，作出是否登记的决定。予以登记的，发给营业执照；不予登记的，应当给予书面答复，并说明理由。"

@[legal_model]
structure Art10RegistrationInput where
  materialsComplete : FactStatus
  statutoryForm : FactStatus
  canRegisterOnSpot : FactStatus
  acceptedDay? : Option Ymd
  decisionDay? : Option Ymd
  lastDayClock : Option (Nat × Nat)
  decisionApproved : FactStatus
  licenseIssued : FactStatus
  writtenReplyGiven : FactStatus
  reasonsStated : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art10RegistrationOutcome where
  onSpotRequired : FactStatus
  decisionTimely20Days : FactStatus
  postDecisionProceduralCompliance : FactStatus
  deriving DecidableEq, Repr

/-- 第 10 条登记程序双轨核验：
1. `onSpotRequired`：材料齐全 ∧ 符合法定形式 ∧ 能够当场登记；
2. `decisionTimely20Days`：非当场登记情形下，自受理申请之日起 20 日内作出决定（接入 `TimePeriod`）；
   当场登记情形下无需另行适用 20 日审查期限（返回 `.established`）；
3. `postDecisionProceduralCompliance`：予以登记须发给营业执照；不予登记须书面答复并说明理由。 -/
@[legal_model]
def art10RegistrationProcess :
    LegalModel (StartRule → HolidayPolicy → DaySchedule → Art10RegistrationInput → Art10RegistrationOutcome) :=
  LegalModel.literal art10p1Source
    "满足材料齐全、符合法定形式且能够当场登记的应予当场登记发照；其余情形须自受理之日起二十日内作出决定，准予的发照，不予的须书面答复并说明理由。"
    "20 日期限经 TimePeriod 内核精确核算；起算日是否计入及节假日顺延由调用方显式传入法定日历口径。"
    (fun sr hp sched x =>
      let onSpot := x.materialsComplete.and (x.statutoryForm.and x.canRegisterOnSpot)
      let timely := fs_if onSpot .established
        (withinStatutoryDays 20 sr hp sched x.acceptedDay? x.decisionDay? x.lastDayClock)
      let postComp := fs_if x.decisionApproved
        x.licenseIssued
        (x.writtenReplyGiven.and x.reasonsStated)
      ⟨onSpot, timely, postComp⟩)
    (supporting := [.related art10p2Source "非当场登记情形的 20 日决定期限与不予登记书面说理义务"])
    (externalFacts := ["申请材料齐全性与法定形式", "是否具备当场登记条件", "受理日与决定日及日历", "是否准予登记、是否发照或书面说明理由"])

theorem art10_outcome_full_iff (sr : StartRule) (hp : HolidayPolicy) (sched : DaySchedule)
    (x : Art10RegistrationInput) :
    let res := art10RegistrationProcess.expected sr hp sched x
    (res.onSpotRequired = .established ↔
      x.materialsComplete = .established ∧ x.statutoryForm = .established ∧
      x.canRegisterOnSpot = .established) ∧
    (res.onSpotRequired = .negated ↔
      x.materialsComplete = .negated ∨ x.statutoryForm = .negated ∨
      x.canRegisterOnSpot = .negated) ∧
    (res.decisionTimely20Days = .established ↔
      res.onSpotRequired = .established ∨
      (res.onSpotRequired = .negated ∧
        withinStatutoryDays 20 sr hp sched x.acceptedDay? x.decisionDay? x.lastDayClock = .established)) ∧
    (res.decisionTimely20Days = .negated ↔
      res.onSpotRequired = .negated ∧
      withinStatutoryDays 20 sr hp sched x.acceptedDay? x.decisionDay? x.lastDayClock = .negated) ∧
    (res.postDecisionProceduralCompliance = .established ↔
      (x.decisionApproved = .established ∧ x.licenseIssued = .established) ∨
      (x.decisionApproved = .negated ∧ x.writtenReplyGiven = .established ∧ x.reasonsStated = .established)) ∧
    (res.postDecisionProceduralCompliance = .negated ↔
      (x.decisionApproved = .established ∧ x.licenseIssued = .negated) ∨
      (x.decisionApproved = .negated ∧ (x.writtenReplyGiven = .negated ∨ x.reasonsStated = .negated))) := by
  dsimp only [art10RegistrationProcess, LegalModel.literal]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [FactStatus.and_eq_established_iff]
  · simp [fs_and_eq_negated_iff]
  · simp [fs_if_eq_established_iff]
  · simp [fs_if_eq_negated_iff]
  · rw [fs_if_eq_established_iff, FactStatus.and_eq_established_iff]
  · rw [fs_if_eq_negated_iff, fs_and_eq_negated_iff]

/-! ## 第 11 条 · 成立日期与领照前营业禁令 -/

@[legal_source]
def art11p1Source : LawSource.SourceText :=
  family.source .v2006 11 "1" "合伙企业的营业执照签发日期，为合伙企业成立日期。"

@[legal_source]
def art11p2Source : LawSource.SourceText :=
  family.source .v2006 11 "2" "合伙企业领取营业执照前，合伙人不得以合伙企业名义从事合伙业务。"

@[legal_model]
structure Art11Outcome where
  establishmentDate? : Option Ymd
  preLicenseConductProhibited : FactStatus
  deriving DecidableEq, Repr

/-- 第 11 条成立日期认定与领照前营业禁令：
- 仅当营业执照签发日期合法（`Ymd.valid = true`）时确认成立日期；
- 以合伙企业名义从事合伙业务且尚未领取营业执照（或行为日期早于领照日期）时，触发第 11 条第 2 款禁令。 -/
@[legal_model]
def art11EstablishmentAndPreLicenseBar :
    LegalModel (Option Ymd → FactStatus → FactStatus → Art11Outcome) :=
  LegalModel.literal art11p1Source
    "营业执照签发日期为合伙企业成立日期；领取营业执照前禁止合伙人以合伙企业名义从事合伙业务。"
    "违反第 2 款的行政责任见第 95 条第 1 款。"
    (fun licenseIssueDate? licenseReceived actingInFirmName =>
      let est := match licenseIssueDate? with
        | some d => if d.valid then some d else none
        | none => none
      let bar := licenseReceived.not.and actingInFirmName
      ⟨est, bar⟩)
    (supporting := [.related art11p2Source "领取营业执照前不得以合伙企业名义从事合伙业务"])
    (externalFacts := ["营业执照签发日期", "是否已领取营业执照", "合伙人是否以合伙企业名义从事合伙业务"])

theorem art11_full_iff (d? : Option Ymd) (recv act : FactStatus) :
    let res := art11EstablishmentAndPreLicenseBar.expected d? recv act
    (∀ d, res.establishmentDate? = some d ↔ d? = some d ∧ d.valid = true) ∧
    (res.preLicenseConductProhibited = .established ↔ recv = .negated ∧ act = .established) ∧
    (res.preLicenseConductProhibited = .negated ↔ recv = .established ∨ act = .negated) := by
  refine ⟨?_, ?_, ?_⟩
  · intro d
    cases d? with
    | none => simp [art11EstablishmentAndPreLicenseBar, LegalModel.literal]
    | some x =>
      cases hv : x.valid with
      | true =>
        simp only [art11EstablishmentAndPreLicenseBar, LegalModel.literal, hv, ↓reduceIte,
          Option.some.injEq]
        exact ⟨fun h => ⟨h, h ▸ hv⟩, fun h => h.1⟩
      | false =>
        simp only [art11EstablishmentAndPreLicenseBar, LegalModel.literal, hv, Bool.false_eq_true,
          ↓reduceIte, Option.some.injEq, reduceCtorEq, false_iff, not_and]
        intro h
        subst h
        simp [hv]
  · cases recv <;> cases act <;>
      simp [art11EstablishmentAndPreLicenseBar, LegalModel.literal, FactStatus.not, FactStatus.and]
  · cases recv <;> cases act <;>
      simp [art11EstablishmentAndPreLicenseBar, LegalModel.literal, FactStatus.not, FactStatus.and]

/-! ## 第 12 条 · 设立分支机构登记与领照 -/

@[legal_source]
def art12Source : LawSource.SourceText :=
  family.source .v2006 12 "1" "合伙企业设立分支机构，应当向分支机构所在地的企业登记机关申请登记，领取营业执照。"

@[legal_model]
def art12BranchRegistration : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art12Source
    "合伙企业设立分支机构，须向分支机构所在地企业登记机关申请登记并领取营业执照。"
    "未领照以分支机构名义开展业务的行政责任见第 95 条第 1 款。"
    (fun filedAtBranchLocationRegistry branchLicenseObtained =>
      filedAtBranchLocationRegistry.and branchLicenseObtained)
    (externalFacts := ["是否向分支机构所在地企业登记机关申请登记", "是否领取分支机构营业执照"])

theorem art12_branch_established_iff (f l : FactStatus) :
    art12BranchRegistration.expected f l = .established ↔
      f = .established ∧ l = .established := by
  cases f <;> cases l <;> decide

theorem art12_branch_negated_iff (f l : FactStatus) :
    art12BranchRegistration.expected f l = .negated ↔
      f = .negated ∨ l = .negated := by
  cases f <;> cases l <;> decide

/-! ## 第 13 条 · 登记事项变更 15 日内申请变更登记 -/

@[legal_source]
def art13Source : LawSource.SourceText :=
  family.source .v2006 13 "1" "合伙企业登记事项发生变更的，执行合伙事务的合伙人应当自作出变更决定或者发生变更事由之日起十五日内，向企业登记机关申请办理变更登记。"

@[legal_model]
structure Art13ChangeInput where
  changeOccurred : FactStatus
  filedByManagingPartner : FactStatus
  triggerDay? : Option Ymd
  filingDay? : Option Ymd
  lastDayClock : Option (Nat × Nat)
  deriving DecidableEq, Repr

@[legal_model]
def art13ChangeRegistrationTimely :
    LegalModel (StartRule → HolidayPolicy → DaySchedule → Art13ChangeInput → FactStatus) :=
  LegalModel.literal art13Source
    "登记事项发生变更时，执行合伙事务的合伙人须自变更决定作出或变更事由发生之日起十五日内申请变更登记；未发生变更时本义务不触发。"
    "未按期办理变更登记的行政与民事责任另见第 95 条第 2、3 款。"
    (fun sr hp sched x =>
      fs_if x.changeOccurred
        (x.filedByManagingPartner.and
          (withinStatutoryDays 15 sr hp sched x.triggerDay? x.filingDay? x.lastDayClock))
        .established)
    (externalFacts := ["登记事项是否变更", "是否由执行合伙事务的合伙人提出申请", "变更决定/事由日与申请日"])

theorem art13_change_established_iff (sr : StartRule) (hp : HolidayPolicy) (sched : DaySchedule)
    (x : Art13ChangeInput) :
    art13ChangeRegistrationTimely.expected sr hp sched x = .established ↔
      x.changeOccurred = .negated ∨
      (x.changeOccurred = .established ∧ x.filedByManagingPartner = .established ∧
        withinStatutoryDays 15 sr hp sched x.triggerDay? x.filingDay? x.lastDayClock = .established) := by
  dsimp only [art13ChangeRegistrationTimely, LegalModel.literal]
  rw [fs_if_eq_established_iff, FactStatus.and_eq_established_iff]
  simp [or_comm]

theorem art13_change_negated_iff (sr : StartRule) (hp : HolidayPolicy) (sched : DaySchedule)
    (x : Art13ChangeInput) :
    art13ChangeRegistrationTimely.expected sr hp sched x = .negated ↔
      x.changeOccurred = .established ∧
      (x.filedByManagingPartner = .negated ∨
        withinStatutoryDays 15 sr hp sched x.triggerDay? x.filingDay? x.lastDayClock = .negated) := by
  dsimp only [art13ChangeRegistrationTimely, LegalModel.literal]
  rw [fs_if_eq_negated_iff, fs_and_eq_negated_iff]
  simp

/-! ## 第 14 条 · 普通合伙企业设立五项法定条件 -/

@[legal_source]
def art14Source : LawSource.SourceText :=
  family.source .v2006 14 "0" "设立合伙企业，应当具备下列条件：\n（一）有二个以上合伙人。合伙人为自然人的，应当具有完全民事行为能力；\n（二）有书面合伙协议；\n（三）有合伙人认缴或者实际缴付的出资；\n（四）有合伙企业的名称和生产经营场所；\n（五）法律、行政法规规定的其他条件。"

@[legal_model]
structure Art14FormationInput where
  partnerCount? : Option Nat
  hasNaturalPartner : FactStatus
  allNaturalPartnersFullCapacity : FactStatus
  writtenAgreement : FactStatus
  subscribedContribution : FactStatus
  paidInContribution : FactStatus
  hasEnterpriseName : FactStatus
  hasBusinessPremises : FactStatus
  otherStatutoryConditions : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art14FormationConditions : LegalModel (Art14FormationInput → FactStatus) :=
  LegalModel.literal art14Source
    "设立普通合伙企业须同时满足五项条件：合伙人数不少于 2 人且自然人合伙人具完全民事行为能力、有书面合伙协议、有认缴或实缴出资、有名称与生产经营场所、符合其他法定条件。"
    "有限合伙人数上限及普通合伙人最低人数另见第 61 条；普通合伙人禁入身份另见第 3 条。"
    (fun x =>
      let countOk := match x.partnerCount? with
        | some n => FactStatus.ofBool (decide (2 ≤ n))
        | none => .undetermined
      let capOk := fs_if x.hasNaturalPartner x.allNaturalPartnersFullCapacity .established
      let contribOk := x.subscribedContribution.or x.paidInContribution
      let namePremisesOk := x.hasEnterpriseName.and x.hasBusinessPremises
      countOk.and (capOk.and (x.writtenAgreement.and (contribOk.and (namePremisesOk.and x.otherStatutoryConditions)))))
    (externalFacts := ["合伙人总数", "是否存在自然人合伙人及是否均具完全民事行为能力", "书面协议、认缴/实缴出资、名称与场所及其他法定条件"])

theorem art14_established_iff (x : Art14FormationInput) :
    art14FormationConditions.expected x = .established ↔
      (∃ n, x.partnerCount? = some n ∧ 2 ≤ n) ∧
      (x.hasNaturalPartner = .negated ∨
        (x.hasNaturalPartner = .established ∧ x.allNaturalPartnersFullCapacity = .established)) ∧
      x.writtenAgreement = .established ∧
      (x.subscribedContribution = .established ∨ x.paidInContribution = .established) ∧
      x.hasEnterpriseName = .established ∧ x.hasBusinessPremises = .established ∧
      x.otherStatutoryConditions = .established := by
  dsimp only [art14FormationConditions, LegalModel.literal]
  simp only [FactStatus.and_eq_established_iff, fs_if_eq_established_iff,
    fs_or_eq_established_iff, and_assoc]
  cases hc : x.partnerCount? with
  | none => simp
  | some n =>
    simp [fs_ofBool_eq_established_iff, or_comm]

theorem art14_negated_iff (x : Art14FormationInput) :
    art14FormationConditions.expected x = .negated ↔
      (∃ n, x.partnerCount? = some n ∧ n < 2) ∨
      (x.hasNaturalPartner = .established ∧ x.allNaturalPartnersFullCapacity = .negated) ∨
      x.writtenAgreement = .negated ∨
      (x.subscribedContribution = .negated ∧ x.paidInContribution = .negated) ∨
      x.hasEnterpriseName = .negated ∨ x.hasBusinessPremises = .negated ∨
      x.otherStatutoryConditions = .negated := by
  dsimp only [art14FormationConditions, LegalModel.literal]
  simp only [fs_and_eq_negated_iff, fs_if_eq_negated_iff, FactStatus.or_eq_negated_iff, or_assoc]
  cases hc : x.partnerCount? with
  | none => simp
  | some n =>
    simp [fs_ofBool_eq_negated_iff, Nat.not_le]

/-! ## 第 15 条 · 普通合伙企业名称标明“普通合伙”字样 -/

@[legal_source]
def art15Source : LawSource.SourceText :=
  family.source .v2006 15 "1" "合伙企业名称中应当标明“普通合伙”字样。"

@[legal_model]
def art15OrdinaryNameCompliant : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art15Source
    "普通合伙企业名称中应当标明“普通合伙”字样；非普通合伙企业不适用本条字样要求。"
    "特殊普通合伙与有限合伙名称字样另见第 56、62 条；违反本条的罚款见第 94 条。"
    (fun isOrdinaryGP containsOrdinaryGPText =>
      fs_if isOrdinaryGP containsOrdinaryGPText .established)
    (externalFacts := ["企业是否为一般普通合伙企业", "企业名称是否标明“普通合伙”字样"])

theorem art15_name_established_iff (g c : FactStatus) :
    art15OrdinaryNameCompliant.expected g c = .established ↔
      g = .negated ∨ (g = .established ∧ c = .established) := by
  cases g <;> cases c <;> decide

theorem art15_name_negated_iff (g c : FactStatus) :
    art15OrdinaryNameCompliant.expected g c = .negated ↔
      g = .established ∧ c = .negated := by
  cases g <;> cases c <;> decide

/-! ## 第 17 条 · 出资履行义务与非货币财产转移手续 -/

@[legal_source]
def art17p1Source : LawSource.SourceText :=
  family.source .v2006 17 "1" "合伙人应当按照合伙协议约定的出资方式、数额和缴付期限，履行出资义务。"

@[legal_source]
def art17p2Source : LawSource.SourceText :=
  family.source .v2006 17 "2" "以非货币财产出资的，依照法律、行政法规的规定，需要办理财产权转移手续的，应当依法办理。"

@[legal_model]
structure Art17ContributionInput where
  methodMatches : FactStatus
  agreedFen? : Option Nat
  paidFen? : Option Nat
  timelyPaid : FactStatus
  isNonMonetary : FactStatus
  transferFormalitiesRequired : FactStatus
  transferFormalitiesCompleted : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art17ContributionFulfilled : LegalModel (Art17ContributionInput → FactStatus) :=
  LegalModel.literal art17p1Source
    "合伙人须按约定方式、足额（实缴分 ≥ 约定分）及期限履行出资义务；非货币出资依法须办理财产权转移手续的，须依法办妥。"
    "出资形式与评估路径另见第 16 条；有限合伙人未按期足额出资的补缴与违约责任另见第 65 条。"
    (fun x =>
      let amountOk := match x.agreedFen?, x.paidFen? with
        | some agreed, some paid => FactStatus.ofBool (decide (agreed ≤ paid))
        | _, _ => .undetermined
      let transferGate := fs_if x.isNonMonetary
        (fs_if x.transferFormalitiesRequired x.transferFormalitiesCompleted .established)
        .established
      x.methodMatches.and (amountOk.and (x.timelyPaid.and transferGate)))
    (supporting := [.related art17p2Source "非货币财产出资依法办理财产权转移手续义务"])
    (externalFacts := ["出资方式一致性", "约定与实缴金额（分）", "是否按期缴付", "是否非货币财产及财产权转移手续办理情况"])

theorem art17_fulfilled_established_iff (x : Art17ContributionInput) :
    art17ContributionFulfilled.expected x = .established ↔
      x.methodMatches = .established ∧
      (∃ a p, x.agreedFen? = some a ∧ x.paidFen? = some p ∧ a ≤ p) ∧
      x.timelyPaid = .established ∧
      (x.isNonMonetary = .negated ∨
        (x.isNonMonetary = .established ∧
          (x.transferFormalitiesRequired = .negated ∨
            (x.transferFormalitiesRequired = .established ∧ x.transferFormalitiesCompleted = .established)))) := by
  dsimp only [art17ContributionFulfilled, LegalModel.literal]
  simp only [FactStatus.and_eq_established_iff, fs_if_eq_established_iff]
  cases ha : x.agreedFen? <;> cases hp : x.paidFen?
  · simp
  · simp
  · simp
  · simp [fs_ofBool_eq_established_iff, or_comm]

theorem art17_fulfilled_negated_iff (x : Art17ContributionInput) :
    art17ContributionFulfilled.expected x = .negated ↔
      x.methodMatches = .negated ∨
      (∃ a p, x.agreedFen? = some a ∧ x.paidFen? = some p ∧ p < a) ∨
      x.timelyPaid = .negated ∨
      (x.isNonMonetary = .established ∧ x.transferFormalitiesRequired = .established ∧
        x.transferFormalitiesCompleted = .negated) := by
  dsimp only [art17ContributionFulfilled, LegalModel.literal]
  simp only [fs_and_eq_negated_iff, fs_if_eq_negated_iff]
  cases ha : x.agreedFen? <;> cases hp : x.paidFen?
  · simp
  · simp
  · simp
  · simp [fs_ofBool_eq_negated_iff, Nat.not_le]

/-! ## 第 18 条 · 合伙协议十项法定载明事项 -/

@[legal_source]
def art18Source : LawSource.SourceText :=
  family.source .v2006 18 "0" "合伙协议应当载明下列事项：\n（一）合伙企业的名称和主要经营场所的地点；\n（二）合伙目的和合伙经营范围；\n（三）合伙人的姓名或者名称、住所；\n（四）合伙人的出资方式、数额和缴付期限；\n（五）利润分配、亏损分担方式；\n（六）合伙事务的执行；\n（七）入伙与退伙；\n（八）争议解决办法；\n（九）合伙企业的解散与清算；\n（十）违约责任。"

@[legal_model, legal_non_action]
inductive AgreementMandatoryClause where
  | nameAndPrincipalPlace
  | purposeAndScope
  | partnerIdentitiesAndDomiciles
  | contributionMethodAmountSchedule
  | profitAndLossSharing
  | executionOfAffairs
  | admissionAndWithdrawal
  | disputeResolution
  | dissolutionAndLiquidation
  | breachLiability
  deriving DecidableEq, Repr

@[legal_model]
def art18MandatoryClauses : LegalModel (List AgreementMandatoryClause) :=
  LegalModel.literal art18Source
    "普通合伙协议应当载明十项法定事项。"
    "有限合伙协议须额外载明的六项事项见第 63 条；未约定或约定不明的补漏规则见第 19 条第 3 款。"
    [.nameAndPrincipalPlace, .purposeAndScope, .partnerIdentitiesAndDomiciles,
     .contributionMethodAmountSchedule, .profitAndLossSharing, .executionOfAffairs,
     .admissionAndWithdrawal, .disputeResolution, .dissolutionAndLiquidation, .breachLiability]

@[legal_model]
def art18ClauseTerms : LegalModel.EnumerationMapping art18MandatoryClauses :=
  art18MandatoryClauses.mapAtoms
    [("合伙企业的名称和主要经营场所的地点", .nameAndPrincipalPlace),
     ("合伙目的和合伙经营范围", .purposeAndScope),
     ("合伙人的姓名或者名称、住所", .partnerIdentitiesAndDomiciles),
     ("合伙人的出资方式、数额和缴付期限", .contributionMethodAmountSchedule),
     ("利润分配、亏损分担方式", .profitAndLossSharing),
     ("合伙事务的执行", .executionOfAffairs),
     ("入伙与退伙", .admissionAndWithdrawal),
     ("争议解决办法", .disputeResolution),
     ("合伙企业的解散与清算", .dissolutionAndLiquidation),
     ("违约责任", .breachLiability)]

@[legal_model]
def art18AllClausesPresent : LegalModel ((AgreementMandatoryClause → FactStatus) → FactStatus) :=
  LegalModel.literal art18Source
    "逐项核验十项法定载明事项；十项全部载明始为完整，任一项缺失即为不完整，存在未核清且无缺失时保持待定。"
    "缺失部分法定载明事项并不自动导致协议无效，可依第 19 条第 3 款协商或依法补足。"
    (fun present => FactStatus.all (art18MandatoryClauses.expected.map present))
    (externalFacts := ["十项法定事项在合伙协议中的载明情况"])

theorem art18_complete_established_iff (p : AgreementMandatoryClause → FactStatus) :
    art18AllClausesPresent.expected p = .established ↔
      ∀ c, p c = .established := by
  dsimp only [art18AllClausesPresent, LegalModel.literal, art18MandatoryClauses]
  rw [FactStatus.all_eq_established_iff]
  constructor
  · intro h c
    cases c <;> exact h _ (by simp)
  · intro h s hs
    simp only [List.mem_map] at hs
    rcases hs with ⟨c, _, rfl⟩
    exact h c

theorem art18_complete_negated_iff (p : AgreementMandatoryClause → FactStatus) :
    art18AllClausesPresent.expected p = .negated ↔
      ∃ c, p c = .negated := by
  dsimp only [art18AllClausesPresent, LegalModel.literal, art18MandatoryClauses]
  simp only [List.map, FactStatus.all, fs_and_eq_negated_iff]
  constructor
  · intro h
    rcases h with h | h | h | h | h | h | h | h | h | h | h
    · exact ⟨.nameAndPrincipalPlace, h⟩
    · exact ⟨.purposeAndScope, h⟩
    · exact ⟨.partnerIdentitiesAndDomiciles, h⟩
    · exact ⟨.contributionMethodAmountSchedule, h⟩
    · exact ⟨.profitAndLossSharing, h⟩
    · exact ⟨.executionOfAffairs, h⟩
    · exact ⟨.admissionAndWithdrawal, h⟩
    · exact ⟨.disputeResolution, h⟩
    · exact ⟨.dissolutionAndLiquidation, h⟩
    · exact ⟨.breachLiability, h⟩
    · cases h
  · rintro ⟨c, hc⟩
    cases c <;> simp [hc]

/-! ## 第 19 条 · 签章生效（含并列/选一多解释分歧）、修改补充与漏洞补足 -/

@[legal_source]
def art19p1Source : LawSource.SourceText :=
  family.source .v2006 19 "1" "合伙协议经全体合伙人签名、盖章后生效。合伙人按照合伙协议享有权利，履行义务。"

@[legal_source]
def art19p2Source : LawSource.SourceText :=
  family.source .v2006 19 "2" "修改或者补充合伙协议，应当经全体合伙人一致同意；但是，合伙协议另有约定的除外。"

@[legal_source]
def art19p3Source : LawSource.SourceText :=
  family.source .v2006 19 "3" "合伙协议未约定或者约定不明确的事项，由合伙人协商决定；协商不成的，依照本法和其他有关法律、行政法规的规定处理。"

/-- 第 19 条第 1 款“签名、盖章”两种候选解释：
- `.conjunctive`（严格文义并列读法）：全体合伙人既须签名又须盖章；
- `.disjunctive`（体系目的选一读法，参照《民法典》第 490 条）：全体合伙人签名或盖章即可生效。 -/
@[legal_model, legal_non_action]
inductive SignSealReading where
  | conjunctive
  | disjunctive
  deriving DecidableEq, Repr

@[legal_model]
def art19SignSealReadings : LegalModel (List SignSealReading) :=
  LegalModel.literal art19p1Source
    "对第 19 条第 1 款“签名、盖章”并列列示并列读法与选一读法两种候选解释。"
    "仅并列呈现两种语法与体系分析，不预设权威排序。"
    [.conjunctive, .disjunctive]

@[legal_model]
def art19SignSealReadingTerms : LegalModel.EnumerationMapping art19SignSealReadings :=
  art19SignSealReadings.mapSingle "签名、盖章"

@[legal_model]
def art19EffectiveByReading : LegalModel (SignSealReading → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art19p1Source
    "在并列读法下，全体合伙人须同时签名且盖章协议方生效；在选一读法下，全体合伙人签名或盖章之一即生效。两种解释并列呈现供法学复核，不预选其一。"
    "自然人合伙人通常签名、法人合伙人通常盖章，司法实践常参照《民法典》第 490 条采选一读法，此处忠实保留双读法分歧。"
    (fun reading allSigned allSealed =>
      match reading with
      | .conjunctive => allSigned.and allSealed
      | .disjunctive => allSigned.or allSealed)
    (externalFacts := ["全体合伙人是否均已签名", "全体合伙人是否均已盖章"])

/-- 第 19 条第 1 款“签名、盖章”双候选解释对（并列读法 × 选一读法，均标为 `unverified` 待法学复核）。 -/
@[legal_model]
def art19SignSealDualCandidates :
    LegalModel (Candidate (FactStatus × FactStatus) × Candidate (FactStatus × FactStatus)) :=
  LegalModel.literal art19p1Source
    "第 19 条第 1 款并列呈现严格文义并列读法（同时签名且盖章）与参照《民法典》第 490 条之选一读法（签名或盖章即可）。"
    "两候选解释均标为 unverified 供法学复核，不预设权威效力。"
    ({ id := "cn_03_012_art19_sign_and_seal_conjunctive"
       provisionId := "cn_03_012:19:1"
       methods := [.literal]
       basis := { kind := .statutoryText, sourceTitle := "中华人民共和国合伙企业法第19条第1款" }
       status := .unverified
       applies := fun _ => True
       holds := fun (s, g) => art19EffectiveByReading.expected .conjunctive s g = .established },
     { id := "cn_03_012_art19_sign_or_seal_disjunctive"
       provisionId := "cn_03_012:19:1"
       methods := [.systematic, .purposive]
       basis := { kind := .doctrinalOpinion, sourceTitle := "合伙企业法第19条第1款与民法典第490条体系解释" }
       status := .unverified
       applies := fun _ => True
       holds := fun (s, g) => art19EffectiveByReading.expected .disjunctive s g = .established })

theorem art19_effective_full_iff (r : SignSealReading) (s g : FactStatus) :
    (art19EffectiveByReading.expected r s g = .established ↔
      (r = .conjunctive ∧ s = .established ∧ g = .established) ∨
      (r = .disjunctive ∧ (s = .established ∨ g = .established))) ∧
    (art19EffectiveByReading.expected r s g = .negated ↔
      (r = .conjunctive ∧ (s = .negated ∨ g = .negated)) ∨
      (r = .disjunctive ∧ s = .negated ∧ g = .negated)) := by
  cases r <;> cases s <;> cases g <;> decide

/-- 全称精确刻画第 19 条第 1 款两种解释在 `holds` 语义上的精确分歧域：
当且仅当签名与盖章恰有一项成立、另一项未成立（否定或未核清）时，两读法给出相反生效结论。 -/
theorem art19_sign_seal_candidates_disagree_iff (s g : FactStatus) :
    (art19SignSealDualCandidates.expected.1.holds (s, g) ↔
      ¬ art19SignSealDualCandidates.expected.2.holds (s, g)) ↔
      (s = .established ∧ g ≠ .established) ∨ (g = .established ∧ s ≠ .established) := by
  cases s <;> cases g <;>
    simp [art19SignSealDualCandidates, art19EffectiveByReading, LegalModel.literal,
      FactStatus.and, FactStatus.or]

/-- 第 19 条第 2 款：修改或补充合伙协议默认须全体合伙人一致同意，但合伙协议另有约定且依该约定通过的除外。 -/
@[legal_model]
def art19AmendmentValid : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art19p2Source
    "合伙协议另有约定且符合该约定的，依约定修改或补充；确认无另约的，须经全体合伙人一致同意；是否另约未核清时保持待定。"
    "不替代具体表决程序瑕疵的撤销审查。"
    (fun agreementVariesRule agreedRuleSatisfied unanimousConsent =>
      fs_if agreementVariesRule agreedRuleSatisfied unanimousConsent)
    (externalFacts := ["合伙协议对修改补充是否另有约定", "是否满足该另行约定程序", "是否经全体合伙人一致同意"])

theorem art19_amendment_established_iff (v a u : FactStatus) :
    art19AmendmentValid.expected v a u = .established ↔
      (v = .established ∧ a = .established) ∨ (v = .negated ∧ u = .established) := by
  cases v <;> cases a <;> cases u <;> decide

theorem art19_amendment_negated_iff (v a u : FactStatus) :
    art19AmendmentValid.expected v a u = .negated ↔
      (v = .established ∧ a = .negated) ∨ (v = .negated ∧ u = .negated) := by
  cases v <;> cases a <;> cases u <;> decide

/-- 第 19 条第 3 款三层漏洞补足顺位输出分类。 -/
@[legal_auxiliary "第 19 条第 3 款漏洞补足顺位函数的输出分类标签，实质判断由 art19GapFillingBasis 绑定"]
inductive GapFillingSource where
  | partnershipAgreement
  | partnerConsultation
  | statutoryAndAdminRegs
  | undetermined
  deriving DecidableEq, Repr

@[legal_model]
def art19GapFillingBasis : LegalModel (FactStatus → FactStatus → GapFillingSource) :=
  LegalModel.literal art19p3Source
    "合伙协议有明确约定的从约定；未约定或约定不明的由合伙人协商决定；仅在确认协商不成时，始适用本法及其他有关法律、行政法规。"
    "若协议是否明确或协商是否成功尚待核查，则保持 undetermined，不跳至法定补漏。"
    (fun agreementClear consultationSucceeded =>
      match agreementClear with
      | .established => .partnershipAgreement
      | .undetermined => .undetermined
      | .negated =>
        match consultationSucceeded with
        | .established => .partnerConsultation
        | .negated => .statutoryAndAdminRegs
        | .undetermined => .undetermined)
    (externalFacts := ["合伙协议对该事项是否有明确约定", "合伙人协商是否达成决定"])

theorem art19_gap_filling_full_iff (a c : FactStatus) :
    (art19GapFillingBasis.expected a c = .partnershipAgreement ↔ a = .established) ∧
    (art19GapFillingBasis.expected a c = .partnerConsultation ↔ a = .negated ∧ c = .established) ∧
    (art19GapFillingBasis.expected a c = .statutoryAndAdminRegs ↔ a = .negated ∧ c = .negated) ∧
    (art19GapFillingBasis.expected a c = .undetermined ↔
      a = .undetermined ∨ (a = .negated ∧ c = .undetermined)) := by
  cases a <;> cases c <;> decide

end CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.GeneralAndFormation
