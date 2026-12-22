import Std
import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Freight disclosure and accompanying documents

《中华人民共和国民法典》第825、826条。
2020-05-28通过，2021-01-01施行。
官方文本：
https://www.court.gov.cn/zixun/xiangqing/233181.html

相关依据：
民法典第577、584、591、592条；
合同编通则司法解释（法释〔2023〕13号）第63、69条，
2023-12-05施行。
https://www.court.gov.cn/zixun/xiangqing/419382.html

本模块针对已经认定的货运事实和单笔承运人损失。
金额单位为整数分。责任触发不等于最终赔偿额。
必要性、重要性、因果关系及手续要求由外部依法认定。
未查明的事实不得直接录入为否定事实。
-/

namespace CnLaw.Semantics.FreightDisclosure

/-- Status of a necessary freight disclosure item.
    Materiality of an omission is externally assessed. -/
@[legal_auxiliary "货运必要情况申报状态载体"]
inductive Status where
  | accurate
  | falseStatement
  | omittedImportant
  | omittedOther
  deriving DecidableEq, Repr

/-- Causal linkage concerns this item's conduct and the same
    identified carrier loss, not an unrelated loss. -/
@[legal_model]
structure Item where
  status : Status
  causedLoss : Bool
  deriving DecidableEq, Repr

@[legal_model]
def Item.accurate (i : Item) : Bool :=
  decide (i.status = .accurate)

@[legal_model]
def Item.qualifies (i : Item) : Bool :=
  decide
    (i.status = .falseStatement ∨
     i.status = .omittedImportant) &&
  i.causedLoss

/-- The consignee field includes the legally applicable
    named or order-based identification alternative.
    Other necessary particulars form an open-ended list. -/
@[legal_model]
structure Disclosure where
  consignee : Item
  cargoName : Item
  nature : Item
  weight : Item
  quantity : Item
  deliveryPlace : Item
  otherNecessary : List Item
  deriving DecidableEq, Repr

@[legal_model]
def Disclosure.items (d : Disclosure) : List Item :=
  [d.consignee, d.cargoName, d.nature,
   d.weight, d.quantity, d.deliveryPlace] ++
    d.otherNecessary

/-- Article 825 paragraph 1: accurate disclosure. -/
@[legal_model]
def accuracy (d : Disclosure) : Bool :=
  d.items.all Item.accurate

/-- Negative loss data are invalid, not a legal finding
    that the carrier suffered no loss. -/
@[legal_model]
def lossValid (lossFen : Int) : Bool :=
  decide (0 ≤ lossFen)

/-- Article 825 paragraph 2: statutory liability trigger
    for the identified carrier loss.

    Multiple qualifying defects do not multiply this loss.
    This predicate does not calculate the final award.
-/
@[legal_model]
def compensationTrigger
    (d : Disclosure) (lossFen : Int) : Bool :=
  decide (0 < lossFen) &&
    d.items.any Item.qualifies

/-- Required procedures may include approval, inspection,
    or other legally required formalities.

    Completion and submission concern all required
    procedures and their corresponding documents.
-/
@[legal_model]
structure Formalities where
  approvalRequired : Bool
  inspectionRequired : Bool
  otherRequired : Bool
  allCompleted : Bool
  allSubmitted : Bool
  deriving DecidableEq, Repr

@[legal_model]
def Formalities.required (f : Formalities) : Bool :=
  f.approvalRequired ||
  f.inspectionRequired ||
  f.otherRequired

@[legal_auxiliary "第826条货运审批检验文件提交义务核验结果载体"]
inductive DocumentOutcome where
  | notRequired
  | satisfied
  | breach
  deriving DecidableEq, Repr

/-- Article 826: independent duty to submit documents
    evidencing completion of the required procedures. -/
@[legal_model]
def documentOutcome (f : Formalities) : DocumentOutcome :=
  if f.required then
    if f.allCompleted && f.allSubmitted then
      .satisfied
    else
      .breach
  else
    .notRequired

@[legal_model]
structure Assessment where
  disclosureAccurate : Bool
  validLoss : Bool
  compensationUnder825 : Bool
  documents : DocumentOutcome
  deriving DecidableEq, Repr

@[legal_model]
def assess
    (d : Disclosure) (lossFen : Int)
    (f : Formalities) : Assessment :=
  ⟨accuracy d,
   lossValid lossFen,
   compensationTrigger d lossFen,
   documentOutcome f⟩

/-- Mandatory disclosure items cannot disappear through
    an empty list of other necessary particulars. -/
theorem declaration_items_nonempty (d : Disclosure) :
    d.items ≠ [] := by
  simp [Disclosure.items]

/-- Representative theorem covering both paragraphs
    of Article 825. The causal witness must be the same
    item that constitutes a qualifying defect. -/
theorem art825_rule_iff
    (d : Disclosure) (lossFen : Int) :
    (accuracy d = true ↔
      ∀ i ∈ d.items, i.status = .accurate) ∧
    (compensationTrigger d lossFen = true ↔
      0 < lossFen ∧
      ∃ i ∈ d.items,
        (i.status = .falseStatement ∨
         i.status = .omittedImportant) ∧
        i.causedLoss = true) := by
  constructor
  · simp [accuracy, Item.accurate, List.all_eq_true]
  · simp [compensationTrigger, Item.qualifies,
          List.any_eq_true]

/-- Changing only causation distinguishes qualifying
    conduct from conduct that does not cause this loss.
    Materiality is an express omission-side condition. -/
theorem item_cause_boundaries (linked : Bool) :
    Item.qualifies ⟨.falseStatement, linked⟩ = linked ∧
    Item.qualifies ⟨.omittedImportant, linked⟩ = linked ∧
    Item.qualifies ⟨.omittedOther, linked⟩ = false ∧
    Item.qualifies ⟨.accurate, linked⟩ = false := by
  cases linked <;> decide

/-- Accurate particulars alone cannot trigger the
    Article 825 paragraph 2 liability path. -/
theorem accurate_excludes_compensation
    (d : Disclosure) (lossFen : Int)
    (h : accuracy d = true) :
    compensationTrigger d lossFen = false := by
  cases ht : compensationTrigger d lossFen with
  | false => rfl
  | true =>
    have hall := (art825_rule_iff d lossFen).1.mp h
    have hc := (art825_rule_iff d lossFen).2.mp ht
    rcases hc.2 with ⟨i, hi, hk, _⟩
    have ha := hall i hi
    simp [ha] at hk

/-- Exact integer-fen boundary, without a minimum
    positive loss threshold beyond one integer fen. -/
theorem loss_boundary
    (d : Disclosure) (lossFen : Int) :
    (lossValid lossFen = true ↔ 0 ≤ lossFen) ∧
    (lossFen ≤ 0 →
      compensationTrigger d lossFen = false) ∧
    (0 < lossFen →
      compensationTrigger d lossFen =
        d.items.any Item.qualifies) := by
  constructor
  · simp [lossValid]
  constructor
  · intro h
    have hn : ¬ 0 < lossFen := by omega
    simp [compensationTrigger, hn]
  · intro h
    simp [compensationTrigger, h]

/-- A negative input is explicitly invalid. The negative
    input branch must not be used as a merits decision. -/
theorem negative_loss_invalid
    (d : Disclosure) (lossFen : Int)
    (h : lossFen < 0) :
    lossValid lossFen = false ∧
    compensationTrigger d lossFen = false := by
  constructor
  · have hn : ¬ 0 ≤ lossFen := by omega
    simp [lossValid, hn]
  · exact (loss_boundary d lossFen).2.1 (by omega)

/-- Representative theorem for Article 826.
    No required procedure, satisfied duty, and breached
    duty are three distinct outcomes. -/
theorem art826_rule_iff (f : Formalities) :
    (documentOutcome f = .notRequired ↔
      f.approvalRequired = false ∧
      f.inspectionRequired = false ∧
      f.otherRequired = false) ∧
    (documentOutcome f = .satisfied ↔
      (f.approvalRequired = true ∨
       f.inspectionRequired = true ∨
       f.otherRequired = true) ∧
      f.allCompleted = true ∧
      f.allSubmitted = true) ∧
    (documentOutcome f = .breach ↔
      (f.approvalRequired = true ∨
       f.inspectionRequired = true ∨
       f.otherRequired = true) ∧
      (f.allCompleted = false ∨
       f.allSubmitted = false)) := by
  cases f with
  | mk a i o c s =>
    cases a <;> cases i <;> cases o <;>
      cases c <;> cases s <;> decide

/-- Cross-article independence.

    Article 826 facts cannot automatically generate or
    extinguish the Article 825 liability trigger.
    Disclosure and loss facts cannot alone determine
    whether the Article 826 duty has been performed.
-/
theorem independent
    (d e : Disclosure) (n m : Int)
    (f g : Formalities) :
    (assess d n f).disclosureAccurate =
      (assess d n g).disclosureAccurate ∧
    (assess d n f).validLoss =
      (assess d n g).validLoss ∧
    (assess d n f).compensationUnder825 =
      (assess d n g).compensationUnder825 ∧
    (assess d n f).documents =
      (assess e m f).documents := by
  exact ⟨rfl, rfl, rfl, rfl⟩

@[legal_auxiliary "非空与边界见证夹具：准确申报单项"]
private def cleanItem : Item :=
  ⟨.accurate, false⟩

@[legal_auxiliary "非空与边界见证夹具：全部准确申报"]
private def cleanDisclosure : Disclosure :=
  ⟨cleanItem, cleanItem, cleanItem,
   cleanItem, cleanItem, cleanItem, []⟩

@[legal_auxiliary "非空与边界见证夹具：申报不实情形"]
private def falseDecl (linked : Bool) : Disclosure :=
  { cleanDisclosure with
    weight := ⟨.falseStatement, linked⟩ }

@[legal_auxiliary "非空与边界见证夹具：遗漏申报情形"]
private def omitDecl
    (status : Status) (linked : Bool) : Disclosure :=
  { cleanDisclosure with
    nature := ⟨status, linked⟩ }

@[legal_auxiliary "非空与边界见证夹具：跨项因果错配情形"]
private def crossDecl : Disclosure :=
  { (falseDecl false) with
    consignee := ⟨.accurate, true⟩ }

@[legal_auxiliary "非空与边界见证夹具：双重瑕疵情形"]
private def bothDecl : Disclosure :=
  { (falseDecl true) with
    nature := ⟨.omittedImportant, true⟩ }

@[legal_auxiliary "非空与边界见证夹具：开放必要情况瑕疵情形"]
private def otherDecl : Disclosure :=
  { cleanDisclosure with
    otherNecessary := [⟨.falseStatement, true⟩] }

@[legal_auxiliary "非空与边界见证夹具：手续办妥并提交"]
private def goodDocs : Formalities :=
  ⟨true, false, false, true, true⟩

@[legal_auxiliary "非空与边界见证夹具：手续办妥未提交"]
private def missingDocs : Formalities :=
  ⟨true, false, false, true, false⟩

@[legal_auxiliary "非空与边界见证夹具：手续未办妥"]
private def incompleteDocs : Formalities :=
  ⟨true, false, false, false, true⟩

@[legal_auxiliary "非空与边界见证夹具：无需办理手续"]
private def noDocs : Formalities :=
  ⟨false, false, false, false, false⟩

/-- Normal case and both causal paths, including
    an open-ended necessary disclosure item. -/
theorem example_positive_paths :
    assess cleanDisclosure 100 goodDocs =
      ⟨true, true, false, .satisfied⟩ ∧
    assess (falseDecl true) 100 goodDocs =
      ⟨false, true, true, .satisfied⟩ ∧
    assess (omitDecl .omittedImportant true) 100 goodDocs =
      ⟨false, true, true, .satisfied⟩ ∧
    assess otherDecl 100 goodDocs =
      ⟨false, true, true, .satisfied⟩ := by
  decide

/-- Single-variable counterexamples and a cross-item
    causal mismatch. A breach is not itself proof
    of causally resulting carrier loss. -/
theorem example_declaration_edges :
    assess (falseDecl false) 100 goodDocs =
      ⟨false, true, false, .satisfied⟩ ∧
    assess (omitDecl .omittedImportant false) 100 goodDocs =
      ⟨false, true, false, .satisfied⟩ ∧
    assess (omitDecl .omittedOther true) 100 goodDocs =
      ⟨false, true, false, .satisfied⟩ ∧
    assess crossDecl 100 goodDocs =
      ⟨false, true, false, .satisfied⟩ ∧
    assess bothDecl 100 goodDocs =
      assess (falseDecl true) 100 goodDocs := by
  decide

/-- The same defect and causation at -1, 0 and +1 fen. -/
theorem example_loss_edges :
    assess (falseDecl true) (-1) goodDocs =
      ⟨false, false, false, .satisfied⟩ ∧
    assess (falseDecl true) 0 goodDocs =
      ⟨false, true, false, .satisfied⟩ ∧
    assess (falseDecl true) 1 goodDocs =
      ⟨false, true, true, .satisfied⟩ := by
  decide

/-- Four cross-article quadrants are reachable.
    Completion without submission and submission without
    completion both fail the Article 826 duty. -/
theorem example_document_edges :
    assess cleanDisclosure 0 goodDocs =
      ⟨true, true, false, .satisfied⟩ ∧
    assess cleanDisclosure 0 missingDocs =
      ⟨true, true, false, .breach⟩ ∧
    assess (falseDecl true) 100 goodDocs =
      ⟨false, true, true, .satisfied⟩ ∧
    assess (falseDecl true) 100 missingDocs =
      ⟨false, true, true, .breach⟩ ∧
    assess (falseDecl true) 100 incompleteDocs =
      ⟨false, true, true, .breach⟩ ∧
    assess (falseDecl true) 100 noDocs =
      ⟨false, true, true, .notRequired⟩ := by
  decide

/-- Approval is not the exclusive trigger.
    Switching off the sole requirement changes breach
    into non-applicability rather than performance. -/
theorem example_requirement_edges :
    documentOutcome
      ⟨false, true, false, false, false⟩ =
        .breach ∧
    documentOutcome
      ⟨false, false, true, true, true⟩ =
        .satisfied ∧
    documentOutcome
      ⟨true, false, false, true, false⟩ =
        .breach ∧
    documentOutcome
      ⟨false, false, false, true, false⟩ =
        .notRequired ∧
    documentOutcome
      ⟨true, true, false, true, false⟩ =
        .breach := by
  decide

/-! ## NormVerify 类型化法条锚定与投影 -/

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive FreightDisclosureNormClause where
  | art825p1Cond
  | art825p1Duty
  | art825p2Cond
  | art825p2Duty
  | art826Cond
  | art826Duty
  deriving DecidableEq, Repr

@[legal_model]
def art825P1RuleModel :
    LegalModel ((Disclosure → List Item) × (Disclosure → Bool) × (Item → Bool)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 825, "1"⟩,
      "托运人办理货物运输，应当向承运人准确表明收货人的姓名、名称或者凭指示的收货人，货物的名称、性质、重量、数量，收货地点等有关货物运输的必要情况。"⟩
    "第825条第1款规定托运人办理货物运输时准确表明货运必要情况的义务。"
    "对应本模块 Disclosure.items、accuracy 与 Item.accurate。"
    (Disclosure.items, accuracy, Item.accurate)

@[legal_model]
def art825P2RuleModel :
    LegalModel ((Item → Bool) × (Int → Bool) × (Disclosure → Int → Bool)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 825, "2"⟩,
      "因托运人申报不实或者遗漏重要情况，造成承运人损失的，托运人应当承担赔偿责任。"⟩
    "第825条第2款规定托运人申报不实或遗漏重要情况致承运人损失时的赔偿责任。"
    "对应本模块 Item.qualifies、lossValid 与 compensationTrigger。"
    (Item.qualifies, lossValid, compensationTrigger)

@[legal_model]
def art826RuleModel :
    LegalModel ((Formalities → Bool) × (Formalities → DocumentOutcome) × (Disclosure → Int → Formalities → Assessment)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 826, "1"⟩,
      "货物运输需要办理审批、检验等手续的，托运人应当将办理完有关手续的文件提交承运人。"⟩
    "第826条规定需办理审批检验等手续时托运人提交办妥手续文件的义务。"
    "对应本模块 Formalities.required、documentOutcome 与 assess。"
    (Formalities.required, documentOutcome, assess)

@[legal_model]
def art825P1Clauses : LegalModel (List FreightDisclosureNormClause) :=
  art825P1RuleModel.withExpected [.art825p1Cond, .art825p1Duty]
    "第825条第1款货运必要情况准确表明义务条款。"
    "对应全国库第825条第1款义务记录。"

@[legal_model]
def art825P1Mapping : EnumerationMapping art825P1Clauses :=
  art825P1Clauses.mapAtoms
    [("托运人办理货物运输", .art825p1Cond),
     ("应当向承运人准确表明收货人的姓名、名称或者凭指示的收货人，货物的名称、性质、重量、数量，收货地点等有关货物运输的必要情况", .art825p1Duty)]

@[norm_projection]
def art825P1Projection : EnumerationProjection art825P1Clauses :=
  art825P1Mapping.statement .duty "托运人"
    (prerequisites := ["办理货物运输"])
    (decode := fun text => do
      let core ← art825P1Mapping.decodeWrapped "应当" "" text
      let cond ← art825P1Mapping.decode "托运人办理货物运输"
      return cond ++ core)
    (variants := [(fun t => t.replace "准确表明" "隐瞒", none)])
    (wrongActors := ["承运人"])

@[legal_model]
def art825P2Clauses : LegalModel (List FreightDisclosureNormClause) :=
  art825P2RuleModel.withExpected [.art825p2Cond, .art825p2Duty]
    "第825条第2款申报不实或遗漏重要情况赔偿责任条款。"
    "对应全国库第825条第2款义务记录。"

@[legal_model]
def art825P2Mapping : EnumerationMapping art825P2Clauses :=
  art825P2Clauses.mapAtoms
    [("因托运人申报不实或者遗漏重要情况，造成承运人损失的", .art825p2Cond),
     ("托运人应当承担赔偿责任", .art825p2Duty)]

@[norm_projection]
def art825P2Projection : EnumerationProjection art825P2Clauses :=
  art825P2Mapping.statement .duty "托运人"
    (prerequisites := ["因托运人申报不实或者遗漏重要情况，造成承运人损失"])
    (decode := fun text => do
      let core ← art825P2Mapping.decodeWrapped "托运人应当" "" text
      let cond ← art825P2Mapping.decode "因托运人申报不实或者遗漏重要情况，造成承运人损失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "承担赔偿责任" "免除赔偿责任", none)])
    (wrongActors := ["承运人"])

@[legal_model]
def art826Clauses : LegalModel (List FreightDisclosureNormClause) :=
  art826RuleModel.withExpected [.art826Cond, .art826Duty]
    "第826条提交审批检验手续文件义务条款。"
    "对应全国库第826条第1款义务记录。"

@[legal_model]
def art826Mapping : EnumerationMapping art826Clauses :=
  art826Clauses.mapAtoms
    [("货物运输需要办理审批、检验等手续的", .art826Cond),
     ("托运人应当将办理完有关手续的文件提交承运人", .art826Duty)]

@[norm_projection]
def art826Projection : EnumerationProjection art826Clauses :=
  art826Mapping.statement .duty "托运人"
    (prerequisites := ["货物运输需要办理审批、检验等手续"])
    (decode := fun text => do
      let core ← art826Mapping.decodeWrapped "托运人应当" "" text
      let cond ← art826Mapping.decode "货物运输需要办理审批、检验等手续的"
      return cond ++ core)
    (variants := [(fun t => t.replace "提交承运人" "自行留存不提交", none)])
    (wrongActors := ["承运人"])

end CnLaw.Semantics.FreightDisclosure
