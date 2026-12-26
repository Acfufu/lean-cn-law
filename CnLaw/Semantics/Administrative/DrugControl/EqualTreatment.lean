import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 戒毒人员遭受歧视时的改正和赔偿
《中华人民共和国禁毒法》第52、70条，2007-12-29 通过，2008-06-01 施行。
https://xz.spb.gov.cn/xzyzglj/c100065/c100066/202306/18b41a8d9a364a7f95e8ca43b44051d6.shtml

一次查询针对同一人、事项和被评价主体。改正和赔偿均表示本条的法定后果，
不表示已下达决定、已赔付或者其他请求权被排除。
-/

namespace CnLaw.Semantics.DrugControl.EqualTreatment
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Field where
  | admission | employment | socialSecurity | other
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Helper where
  | department | organization | person
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Authority where
  | education | labor | other
  deriving DecidableEq, Repr

attribute [legal_auxiliary "明列三项以外的查询输入，是否属于等方面由 otherCovered 另核"] Field.other
attribute [legal_auxiliary "查询已知不在第70条列名机关中的主体，不推断其其他职权"] Authority.other

@[legal_model] def namedFields : LegalModel (List Field) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_051", "2007-12-29"⟩ (.ordinary 52) "1"
    "戒毒人员在入学、就业、享受社会保障等方面不受歧视。").literalModel
    "戒毒人员在三项明列领域均受保护。"
    "等方面保留其他事项的适用判断。" [.admission, .employment, .socialSecurity]
    (externalFacts := ["戒毒人员身份及未明列事项的适用认定。"])

@[legal_model] def fieldMap : LegalModel.EnumerationMapping namedFields :=
  namedFields.mapSingle "入学、就业、享受社会保障"

@[norm_projection] def protectionRecord : LegalModel.EnumerationProjection namedFields :=
  fieldMap.statement .right "戒毒人员"
    (decode := fieldMap.decodeExact "在入学、就业、享受社会保障等方面不受歧视" "入学、就业、享受社会保障")
    (variants := [(fun _ => "在入学、就业等方面不受歧视", none)])
    (wrongActors := ["有关单位"])

@[legal_model] def helpers : LegalModel (List Helper) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_051", "2007-12-29"⟩ (.ordinary 52) "1"
    "有关部门、组织和人员应当在入学、就业、享受社会保障等方面对戒毒人员给予必要的指导和帮助。").literalModel
    "有关部门、组织和人员均负有给予必要指导和帮助的义务。"
    "具体关联和履行程度由外部查明。" [.department, .organization, .person]
    (externalFacts := ["主体关联性、必要指导和必要帮助的履行情况。"])

@[legal_model] def helperMap : LegalModel.EnumerationMapping helpers :=
  helpers.mapSingle "有关部门、组织和人员"

@[norm_projection] def assistanceRecord : LegalModel.EnumerationProjection helpers :=
  helperMap.subject .duty "在入学、就业、享受社会保障等方面对戒毒人员给予必要的指导和帮助"
    (decode := helperMap.decodeExact "有关部门、组织和人员" "有关部门、组织和人员")
    (variants := [(fun _ => "有关部门、组织", none)])
    (wrongStatements := ["在入学、就业、享受社会保障等方面对戒毒人员给予必要的指导"])

@[legal_model] def authorities : LegalModel (List Authority) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_051", "2007-12-29"⟩ (.ordinary 70) "1"
    "有关单位及其工作人员在入学、就业、享受社会保障等方面歧视戒毒人员的，由教育行政部门、劳动行政部门责令改正；给当事人造成损失的，依法承担赔偿责任。").literalModel
    "歧视触发责令改正，给当事人造成损失的另负赔偿责任。"
    "只列明改正机关，不分配个案管辖或核算赔偿额。" [.education, .labor]
    (methods := [.literal, .systematic])
    (supporting := [namedFields.asRelatedSupport "两条采用相同的保护事项范围。"])
    (externalFacts := ["有关单位或其工作人员的身份、歧视认定、当事人损失及因果关系。"])

@[legal_model] def authorityMap : LegalModel.EnumerationMapping authorities :=
  authorities.mapSingle "教育行政部门、劳动行政部门"

@[norm_projection] def remediesRecord : LegalModel.EnumerationProjection authorities :=
  authorityMap.statement .penalty "有关单位及其工作人员"
    (decode := authorityMap.decodeExact "由教育行政部门、劳动行政部门责令改正；给当事人造成损失的，依法承担赔偿责任"
      "教育行政部门、劳动行政部门")
    (prerequisites := ["在入学、就业、享受社会保障等方面歧视戒毒人员"])
    (variants := [(fun _ => "由教育行政部门、劳动行政部门责令改正", none)])
    (wrongActors := ["有关单位"])

/- 三份名单只回答“列举了谁或什么”。以下按同一记录核对适用范围和法律后果。
   主体和前提由投影固定，事项按原文顺序逐段解码。 -/
@[legal_model, legal_non_action] inductive Element where
  | protectedPerson | openScope | nonDiscrimination
  | assistanceDuty | necessaryGuidance | necessaryHelp
  | unitOrStaff | discriminatoryTreatment | correctionOrder | causedLoss | compensation
  deriving DecidableEq, Repr

@[legal_model] def protectionElements : LegalModel (List Element) :=
  namedFields.withExpected [.protectedPerson, .openScope, .nonDiscrimination]

@[legal_model] def protectionMap : LegalModel.EnumerationMapping protectionElements :=
  protectionElements.mapEntries [("戒毒人员", [.protectedPerson]),
    ("在入学、就业、享受社会保障等方面", [.openScope]), ("不受歧视", [.nonDiscrimination])]

@[norm_projection] def protectionTerms : LegalModel.EnumerationProjection protectionElements :=
  protectionMap.statement .right "戒毒人员"
    (decode := fun text => protectionMap.decodeChain
      ["戒毒人员", "在入学、就业、享受社会保障等方面"] ("戒毒人员" ++ text))
    (variants := [(fun _ => "在入学、就业、享受社会保障方面不受歧视", none)])
    (wrongActors := ["工作人员"])

@[legal_model] def assistanceElements : LegalModel (List Element) :=
  helpers.withExpected [.assistanceDuty, .openScope, .necessaryGuidance, .necessaryHelp]

@[legal_model] def assistanceMap : LegalModel.EnumerationMapping assistanceElements :=
  assistanceElements.mapEntries [("有关部门、组织和人员应当", [.assistanceDuty]),
    ("在入学、就业、享受社会保障等方面", [.openScope]),
    ("对戒毒人员给予必要的指导", [.necessaryGuidance]), ("和帮助", [.necessaryHelp])]

@[norm_projection] def assistanceTerms : LegalModel.EnumerationProjection assistanceElements :=
  assistanceMap.statement .duty "有关部门、组织和人员"
    (decode := fun text => assistanceMap.decodeChain
      ["有关部门、组织和人员应当", "在入学、就业、享受社会保障等方面", "对戒毒人员给予必要的指导"]
      ("有关部门、组织和人员应当" ++ text))
    (variants := [(fun _ => "在入学、就业、享受社会保障等方面对戒毒人员给予必要的指导或帮助", none)])
    (wrongActors := ["有关部门、组织"])

@[legal_model] def remedyElements : LegalModel (List Element) :=
  authorities.withExpected [.unitOrStaff, .openScope, .discriminatoryTreatment,
    .correctionOrder, .causedLoss, .compensation]

@[legal_model] def remedyMap : LegalModel.EnumerationMapping remedyElements :=
  remedyElements.mapEntries [("有关单位及其工作人员", [.unitOrStaff]),
    ("在入学、就业、享受社会保障等方面", [.openScope]), ("歧视戒毒人员的，", [.discriminatoryTreatment]),
    ("由教育行政部门、劳动行政部门责令改正；", [.correctionOrder]),
    ("给当事人造成损失的，", [.causedLoss]), ("依法承担赔偿责任", [.compensation])]

@[norm_projection] def remedyTerms : LegalModel.EnumerationProjection remedyElements :=
  remedyMap.statement .penalty "有关单位及其工作人员"
    (prerequisites := ["在入学、就业、享受社会保障等方面歧视戒毒人员"])
    (decode := fun text => remedyMap.decodeChain
      ["有关单位及其工作人员", "在入学、就业、享受社会保障等方面", "歧视戒毒人员的，",
       "由教育行政部门、劳动行政部门责令改正；", "给当事人造成损失的，"]
      ("有关单位及其工作人员在入学、就业、享受社会保障等方面歧视戒毒人员的，" ++ text))
    (variants := [(fun _ => "由教育行政部门、劳动行政部门责令改正；依法承担赔偿责任", none)])
    (wrongActors := ["其工作人员"])

@[legal_model] structure Claim where
  inTreatmentClass : FactStatus
  field : Field
  /-- 仅对未明列事项，外部判断是否属于“等方面”。 -/
  otherCovered : FactStatus

@[legal_model] def protectedClaim : LegalModel (Claim → FactStatus) :=
  namedFields.withExpected (fun c =>
    c.inTreatmentClass.and (if c.field ∈ namedFields.expected then .established else c.otherCovered))
    "先核戒毒人员身份，明列事项直接纳入，其他事项按外部认定。"

/-- related 表示是否为有关主体，身份未明时保留未定。 -/
@[legal_model] def assistance : LegalModel (Claim → Helper → FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  helpers.withExpected (fun c role related guidance help =>
    let duty := (protectedClaim.expected c).and
      (if role ∈ helpers.expected then related else .negated)
    (duty, duty.and (guidance.and help).not))
    "依次判断是否负有义务，以及必要的指导和帮助是否有缺失。"

@[legal_model] structure Incident where
  claim : Claim
  relevantUnit : FactStatus
  employeeOfRelevantUnit : FactStatus
  discrimination : FactStatus

/-- 即使损失已发生，仍须分别核实是否由该歧视造成。 -/
@[legal_model] structure Damage where
  suffered : FactStatus
  causedByDiscrimination : FactStatus

@[legal_model] structure Remedies where
  correction : FactStatus
  compensation : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def correctionGround : LegalModel (Incident → FactStatus) :=
  authorities.withExpected (fun i =>
    (protectedClaim.expected i.claim).and
      ((i.relevantUnit.or i.employeeOfRelevantUnit).and i.discrimination))
    "有关单位或其工作人员歧视受保护者即应责令改正。"

@[legal_model] def remedies : LegalModel (Incident → Damage → Remedies) :=
  authorities.withExpected (fun i d =>
    let basis := correctionGround.expected i
    ⟨basis, basis.and (d.suffered.and d.causedByDiscrimination)⟩)
    "歧视给当事人造成损失的，除责令改正外还须依法赔偿。"

/-- 仅检查拟责令改正的机关是否在本条列名范围及改正事由是否具备。 -/
@[legal_model] def listedOrder : LegalModel (Incident → Authority → FactStatus) :=
  authorities.withExpected (fun i a =>
    if a ∈ authorities.expected then
      correctionGround.expected i
    else .negated)
    "教育、劳动行政部门为列明机关，具体分工另核。"

theorem scope_exact (c : Claim) :
    protectedClaim.expected c = (match c.field with
      | .other => c.inTreatmentClass.and c.otherCovered
      | _ => c.inTreatmentClass) := by
  rcases c with ⟨p, f, x⟩
  cases f <;> cases p <;> rfl

theorem assistance_test (c : Claim) (r : Helper) (related g h : FactStatus) :
    let result := assistance.expected c r related g h
    (result.1 = .established ↔
      protectedClaim.expected c = .established ∧ related = .established) ∧
    (result.2 = .established ↔
      result.1 = .established ∧ (g = .negated ∨ h = .negated)) := by
  have mem : r ∈ helpers.expected := by cases r <;> decide
  simp only [assistance, LegalModel.withExpected, mem, ite_true, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff, iff_self, and_self]

theorem assistance_negated (c : Claim) (r : Helper) (related g h : FactStatus) :
    let result := assistance.expected c r related g h
    (result.1 = .negated ↔
      protectedClaim.expected c = .negated ∨ related = .negated) ∧
    (result.2 = .negated ↔
      result.1 = .negated ∨ (g = .established ∧ h = .established)) := by
  have mem : r ∈ helpers.expected := by cases r <;> decide
  simp only [assistance, LegalModel.withExpected, mem, ite_true, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff, iff_self, and_self]

theorem correction_test (i : Incident) (d : Damage) :
    ((remedies.expected i d).correction = .established ↔
      protectedClaim.expected i.claim = .established ∧
      (i.relevantUnit = .established ∨ i.employeeOfRelevantUnit = .established) ∧
      i.discrimination = .established) ∧
    ((remedies.expected i d).correction = .negated ↔
      protectedClaim.expected i.claim = .negated ∨
      (i.relevantUnit = .negated ∧ i.employeeOfRelevantUnit = .negated) ∨
      i.discrimination = .negated) := by
  simp only [remedies, correctionGround, LegalModel.withExpected,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, iff_self, and_self]

theorem compensation_test (i : Incident) (d : Damage) :
    let r := remedies.expected i d
    (r.compensation = .established ↔
      r.correction = .established ∧ d.suffered = .established ∧
        d.causedByDiscrimination = .established) ∧
    (r.compensation = .negated ↔
      r.correction = .negated ∨ d.suffered = .negated ∨ d.causedByDiscrimination = .negated) := by
  simp only [remedies, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, iff_self, and_self]

/-- 改正事由已明时，损失和归因中有待核项且无已排除项，恰好使赔偿待核。 -/
theorem compensation_pending (i : Incident) (d : Damage)
    (h : correctionGround.expected i = .established) :
    remedies.expected i d = ⟨.established, .undetermined⟩ ↔
      (d.suffered = .undetermined ∧ d.causedByDiscrimination ≠ .negated) ∨
      (d.suffered ≠ .negated ∧ d.causedByDiscrimination = .undetermined) := by
  simp [remedies, LegalModel.withExpected, h, FactStatus.established_and,
    FactStatus.and_eq_undetermined_iff]

/-- 改正事由已明时，损失归因待核只影响赔偿。 -/
theorem causation_pending (i : Incident) (h : correctionGround.expected i = .established) :
    remedies.expected i ⟨.established, .undetermined⟩ = ⟨.established, .undetermined⟩ := by
  exact (compensation_pending i _ h).2 (by decide)

theorem named_orders (i : Incident) (d : Damage) (a : Authority) :
    listedOrder.expected i a =
      if a = .education ∨ a = .labor then (remedies.expected i d).correction else .negated := by
  cases a <;> rfl

/-- 即便两项帮助均未履行，只要歧视已排除，第70条两项后果均不触发。 -/
theorem omission_alone (c : Claim) (hc : protectedClaim.expected c = .established)
    (r : Helper) (u w : FactStatus) (d : Damage) :
    assistance.expected c r .established .negated .negated = (.established, .established) ∧
    remedies.expected ⟨c, u, w, .negated⟩ d = ⟨.negated, .negated⟩ := by
  have mem : r ∈ helpers.expected := by cases r <;> decide
  simp [assistance, remedies, correctionGround, LegalModel.withExpected, mem, hc,
    FactStatus.and_negated, FactStatus.negated_and, FactStatus.established_and, FactStatus.not]

/-- 就业歧视已确认，分别改变损失及归因。 -/
example :
    let i : Incident := ⟨⟨.established, .employment, .negated⟩, .negated, .established, .established⟩
    remedies.expected i ⟨.undetermined, .undetermined⟩ = ⟨.established, .undetermined⟩ ∧
    remedies.expected i ⟨.negated, .undetermined⟩ = ⟨.established, .negated⟩ ∧
    remedies.expected i ⟨.established, .negated⟩ = ⟨.established, .negated⟩ ∧
    remedies.expected i ⟨.established, .undetermined⟩ = ⟨.established, .undetermined⟩ ∧
    remedies.expected i ⟨.established, .established⟩ = ⟨.established, .established⟩ ∧
    listedOrder.expected i .labor = .established ∧ listedOrder.expected i .other = .negated := by
  decide

example :
    let c : Claim := ⟨.established, .admission, .undetermined⟩
    let d : Damage := ⟨.established, .established⟩
    assistance.expected c .organization .established .established .undetermined =
      (.established, .undetermined) ∧
    assistance.expected c .organization .established .negated .established =
      (.established, .established) ∧
    remedies.expected ⟨c, .established, .negated, .undetermined⟩ d =
      ⟨.undetermined, .undetermined⟩ ∧
    remedies.expected ⟨c, .negated, .negated, .established⟩ d = ⟨.negated, .negated⟩ ∧
    remedies.expected ⟨{c with field := .other}, .established, .negated, .established⟩ d =
      ⟨.undetermined, .undetermined⟩ ∧
    remedies.expected ⟨{c with field := .socialSecurity}, .established, .negated, .established⟩ d =
      ⟨.established, .established⟩ := by decide

end CnLaw.Semantics.DrugControl.EqualTreatment
