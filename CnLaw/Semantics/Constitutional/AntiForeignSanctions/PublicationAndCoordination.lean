import CnLaw.Semantics.Constitutional.AntiForeignSanctions.AntiForeignSanctionsComplement

/-!
# 《中华人民共和国反外国制裁法》第九、十条（2021-06-10）
按同一事项核对命令公布、国家协调机制与部门分工。三项可以分别成立。
-/

namespace CnLaw.Semantics.AntiForeignSanctions.PublicationAndCoordination

open CnLaw CnLaw.Organization CnLaw.LawSource
open CnLaw.Semantics.Constitutional.ForeignRelationsTreaties.AntiForeignSanctionsComplement

@[legal_source] def art9 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_048", "2021-06-10", 9, "1"⟩
  quotation := "反制清单和反制措施的确定、暂停、变更或者取消，由外交部或者国务院其他有关部门发布命令予以公布。"

@[legal_source] def art10p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_048", "2021-06-10", 10, "1"⟩
  quotation := "国家设立反外国制裁工作协调机制，负责统筹协调相关工作。"

@[legal_source] def art10p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_048", "2021-06-10", 10, "2"⟩
  quotation := "国务院有关部门应当加强协同配合和信息共享，按照各自职责和任务分工确定和实施有关反制措施。"

@[legal_model, legal_non_action] inductive PublicationObject where
  | listing
  | measure
  deriving DecidableEq, Repr

@[legal_model] def objects : LegalModel (List PublicationObject) :=
  art9.literalModel "清单和措施各自的四类变动均在公布范围内。"
    "同一命令可涉及多个事项，各事项分别核对。" [.listing, .measure]

@[legal_model] def objectTerms : LegalModel.EnumerationMapping objects :=
  objects.mapAtoms
    [("反制清单和", .listing),
     ("反制措施的确定、暂停、变更或者取消，由外交部或者国务院其他有关部门发布命令予以公布", .measure)]

/-- 抽取字段将公布方式前置。先核实该前缀，再把机关和方式接回原位。
两项共用的动作和公布要求随末项核对。单剩措施时可解码，但客体不全。 -/
@[norm_projection] def publicationProjection : LegalModel.EnumerationProjection objects :=
  objectTerms.statement .procedure "外交部或者国务院其他有关部门"
    (decode := fun text => do
      let body ← text.dropPrefix? "发布命令予以公布"
      let clause := body.toString ++ "，由外交部或者国务院其他有关部门发布命令予以公布"
      if clause.startsWith "反制清单和" then
        objectTerms.decodeChain ["反制清单和"] clause
      else objectTerms.decode clause)
    (wrongActors := ["外交部", "反外国制裁工作协调机制"])
    (wrongStatements := ["发布命令予以公布反制措施的确定、暂停、变更或者取消"])
    (variants := [(fun t => t.replace "暂停、" "", none), (fun t => t.replace "发布命令" "", none)])

/-- 每行对应特定事项的一项公布记录。多事项命令可逐项展开。
机关不明用 none。归属尚未查清的材料须保留在未穷尽的范围内。 -/
@[legal_model] structure Notice where
  subject : PublicationObject
  action : Art9LifecycleAction
  issuer : Option Art9PublishingOrgan
  orderIssued : FactStatus
  madePublic : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def qualifies (s : PublicationObject) (a : Art9LifecycleAction)
    (n : Notice) : FactStatus :=
  if n.subject = s ∧ n.action = a then
    let form := n.orderIssued.and n.madePublic
    match n.issuer with
    | some org => art9PublicationCompliant ⟨a, org, form⟩
    | none => FactStatus.undetermined.and form
  else .negated

/-- 未查全时保留其他可能的公布记录，不能用查无记录推定未公布。 -/
@[legal_model] def publication (s : PublicationObject) (a : Art9LifecycleAction)
    (rows : List Notice) (exhaustive : Bool) : FactStatus :=
  (FactStatus.any (rows.map (qualifies s a))).or
    (if exhaustive then .negated else .undetermined)

@[legal_model] def publicationModel :
    LegalModel (PublicationObject → Art9LifecycleAction → List Notice → Bool → FactStatus) :=
  objects.withExpected publication
    "同一事项至少一份记录同时符合机关、命令与公布条件即可证实该项公布。"
    "材料是否穷尽由外部核定。只判断所查事项，不评价其他命令效力。"

theorem qualifies_iff (s : PublicationObject) (a : Art9LifecycleAction) (n : Notice) :
    (qualifies s a n = .established ↔
      (n.subject = s ∧ n.action = a) ∧
      (n.issuer = some .ministryOfForeignAffairs ∨ n.issuer = some .otherRelevantStateCouncilDept) ∧
      n.orderIssued = .established ∧ n.madePublic = .established) ∧
    (qualifies s a n = .negated ↔
      ¬ (n.subject = s ∧ n.action = a) ∨ n.issuer = some .otherBody ∨
      n.orderIssued = .negated ∨ n.madePublic = .negated) := by
  by_cases h : n.subject = s ∧ n.action = a
  · cases he : n.issuer with
    | none =>
      simp [qualifies, h, he, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]
    | some org =>
      simp [qualifies, h, he, (art9_publication_iff _).1, (art9_publication_iff _).2,
        FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]
  · simp [qualifies, h]

theorem publication_iff (s : PublicationObject) (a : Art9LifecycleAction)
    (rows : List Notice) (complete : Bool) :
    (publication s a rows complete = .established ↔
      ∃ n ∈ rows, qualifies s a n = .established) ∧
    (publication s a rows complete = .negated ↔
      complete = true ∧ ∀ n ∈ rows, qualifies s a n = .negated) := by
  cases complete <;>
    simp [publication, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.any_eq_established_iff, FactStatus.any_eq_negated_iff]

/-- 同一事项中，未公布的命令和未经命令的消息不能拼成一次合规公布。 -/
theorem split_records (s : PublicationObject) (a : Art9LifecycleAction)
    (x y : Option Art9PublishingOrgan) (complete : Bool) :
    publication s a [⟨s, a, x, .established, .negated⟩, ⟨s, a, y, .negated, .established⟩]
      complete = (if complete then .negated else .undetermined) := by
  cases complete <;> cases x <;> cases y <;> simp [publication, qualifies,
    art9PublicationCompliant, FactStatus.any, FactStatus.and_negated,
    FactStatus.negated_and, FactStatus.negated_or]

/-- 第十条第一款的制度要件。 -/
@[legal_model, legal_non_action] inductive MechanismCriterion where
  | stateEstablishment
  | coordinatingResponsibility
  deriving DecidableEq, Repr

@[legal_model] def mechanismCriteria : LegalModel (List MechanismCriterion) :=
  art10p1.literalModel "国家设立机制，机制负责统筹协调。"
    "不据此赋予协调机制以公布机关资格。" [.stateEstablishment, .coordinatingResponsibility]

@[legal_model] def mechanismTerms : LegalModel.EnumerationMapping mechanismCriteria :=
  mechanismCriteria.mapAtoms [("国家设立反外国制裁工作协调机制", .stateEstablishment),
    ("负责统筹协调相关工作", .coordinatingResponsibility)]

@[norm_projection] def mechanismProjection : LegalModel.EnumerationProjection mechanismCriteria :=
  mechanismTerms.statement .other "国家"
    (decode := mechanismTerms.decodeHeadTail "，" "国家")
    (wrongActors := ["外交部"])
    (wrongStatements := ["设立反外国制裁工作协调机制"])

/-- 第十条第二款的履职标准，后两项分别针对确定阶段和实施阶段的分工。 -/
@[legal_model, legal_non_action] inductive DepartmentCriterion where
  | cooperation
  | sharing
  | determinationWithinRemit
  | implementationWithinRemit
  deriving DecidableEq, Repr

@[legal_model] def departmentCriteria : LegalModel (List DepartmentCriterion) :=
  art10p2.literalModel "协同配合和信息共享均须加强，确定和实施均须遵守职责和任务分工。"
    "按同一有关措施的部门分工整体核对，不要求每个部门同时承担两个阶段。"
    [.cooperation, .sharing, .determinationWithinRemit, .implementationWithinRemit]

@[legal_model] def departmentTerms : LegalModel.EnumerationMapping departmentCriteria :=
  departmentCriteria.mapAtoms
    [("国务院有关部门应当加强协同配合", .cooperation), ("和信息共享", .sharing),
     ("按照各自职责和任务分工确定", .determinationWithinRemit),
     ("和实施有关反制措施", .implementationWithinRemit)]

@[norm_projection] def departmentProjection : LegalModel.EnumerationProjection departmentCriteria :=
  departmentTerms.statement .duty "国务院有关部门"
    (decode := fun text => do
      let [first, second] := text.splitOn "，" | none
      let cooperation := "国务院有关部门应当加强协同配合"
      let firstClause := "国务院有关部门" ++ first
      let joint ← if firstClause == cooperation then departmentTerms.decode firstClause
        else departmentTerms.decodeChain [cooperation] firstClause
      let stages ← departmentTerms.decodeChain ["按照各自职责和任务分工确定"] second
      guard (joint == [.cooperation] || joint == [.cooperation, .sharing])
      guard (stages == [.determinationWithinRemit, .implementationWithinRemit])
      return joint ++ stages)
    (wrongActors := ["国家"])
    (wrongStatements := ["应当加强协同配合，按照各自职责和任务分工确定和实施有关反制措施"])
    (variants := [(fun t => t.replace "按照各自职责和任务分工" "", none),
      (fun t => t.replace "应当加强" "", none),
      (fun t => t.replace "和实施有关反制措施" "", none),
      (fun _ => "应当加强协同配合和确定，按照各自职责和任务分工信息共享和实施有关反制措施", none)])

@[legal_model] def mechanism (f : MechanismCriterion → FactStatus) : FactStatus :=
  FactStatus.all (mechanismCriteria.expected.map f)

@[legal_model] def departments (f : DepartmentCriterion → FactStatus) : FactStatus :=
  FactStatus.all (departmentCriteria.expected.map f)

@[legal_model] def mechanismModel : LegalModel ((MechanismCriterion → FactStatus) → FactStatus) :=
  mechanismCriteria.withExpected mechanism

@[legal_model] def departmentsModel : LegalModel ((DepartmentCriterion → FactStatus) → FactStatus) :=
  departmentCriteria.withExpected departments

theorem mechanism_iff (f : MechanismCriterion → FactStatus) :
    (mechanism f = .established ↔
      f .stateEstablishment = .established ∧ f .coordinatingResponsibility = .established) ∧
    (mechanism f = .negated ↔
      f .stateEstablishment = .negated ∨ f .coordinatingResponsibility = .negated) := by
  change (FactStatus.all [f .stateEstablishment, f .coordinatingResponsibility] = _ ↔ _) ∧
    (FactStatus.all [f .stateEstablishment, f .coordinatingResponsibility] = _ ↔ _)
  simp [FactStatus.all_eq_established_iff, FactStatus.all_eq_negated_iff]
  simp only [eq_comm]

theorem departments_iff (f : DepartmentCriterion → FactStatus) :
    (departments f = .established ↔
      f .cooperation = .established ∧ f .sharing = .established ∧
      f .determinationWithinRemit = .established ∧ f .implementationWithinRemit = .established) ∧
    (departments f = .negated ↔
      f .cooperation = .negated ∨ f .sharing = .negated ∨
      f .determinationWithinRemit = .negated ∨ f .implementationWithinRemit = .negated) := by
  let checks := [f .cooperation, f .sharing, f .determinationWithinRemit, f .implementationWithinRemit]
  change (FactStatus.all checks = _ ↔ _) ∧ (FactStatus.all checks = _ ↔ _)
  simp [checks, FactStatus.all_eq_established_iff, FactStatus.all_eq_negated_iff]
  simp only [eq_comm]

/-- 同一措施即使协同、共享、分工均符合要求，也可能只有内部命令；
反过来，合规公布不能弥补实施阶段偏离分工。 -/
theorem publication_and_division_independent (a : Art9LifecycleAction)
    (publicity implementation : FactStatus) :
    publication .measure a
      [⟨.measure, a, some .otherRelevantStateCouncilDept, .established, publicity⟩] true =
        publicity ∧
    departments (fun c => if c = .implementationWithinRemit then implementation else .established) =
      implementation := by
  cases publicity <;> cases implementation <;> simp [publication, qualifies,
    art9PublicationCompliant, departments, departmentCriteria, SourceText.literalModel,
    LegalModel.literal, FactStatus.all, FactStatus.any, FactStatus.and, FactStatus.or]

example (complete : Bool) :
    departments (fun _ => .established) = .established ∧
    publication .measure .cancel
      [⟨.listing, .cancel, some .ministryOfForeignAffairs, .established, .established⟩,
       ⟨.measure, .suspend, some .ministryOfForeignAffairs, .established, .established⟩]
      complete = (if complete then .negated else .undetermined) := by
  cases complete <;> decide

example :
    publication .measure .cancel
      [⟨.listing, .cancel, some .ministryOfForeignAffairs, .established, .established⟩,
       ⟨.measure, .suspend, some .ministryOfForeignAffairs, .established, .established⟩,
       ⟨.measure, .cancel, some .otherBody, .established, .established⟩] true = .negated ∧
    publication .measure .cancel
      [⟨.measure, .cancel, none, .established, .established⟩] true = .undetermined ∧
    publication .measure .cancel
      [⟨.measure, .cancel, none, .established, .established⟩,
       ⟨.measure, .cancel, some .ministryOfForeignAffairs, .established, .established⟩]
      false = .established := by decide

example :
    mechanism (fun _ => .established) = .established ∧
    departments (fun c => if c = .sharing then .undetermined else .established) = .undetermined ∧
    departments (fun c => if c = .determinationWithinRemit then .negated else .undetermined) =
      .negated := by decide

/-- 只要已找到合规记录就能肯定。没有这种记录时，查找范围或记录本身仍有待核才保留待定。 -/
theorem publication_pending_iff (s : PublicationObject) (a : Art9LifecycleAction)
    (rows : List Notice) (complete : Bool) :
    publication s a rows complete = .undetermined ↔
      (∀ n ∈ rows, qualifies s a n ≠ .established) ∧
      (complete = false ∨ ∃ n ∈ rows, qualifies s a n = .undetermined) := by
  cases complete
  · simp [publication, FactStatus.or_eq_undetermined_iff,
      FactStatus.any_eq_undetermined_iff, Ne, FactStatus.any_eq_established_iff]
    exact fun h _ _ _ => h
  · simp [publication, FactStatus.or_negated, FactStatus.any_eq_undetermined_iff]

end CnLaw.Semantics.AntiForeignSanctions.PublicationAndCoordination
