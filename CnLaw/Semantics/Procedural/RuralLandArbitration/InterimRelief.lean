import CnLaw.Semantics.Shared.OpenEnumeration
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国农村土地承包经营纠纷调解仲裁法》第26、41、42条
2009-06-27 通过，2010-01-01 施行。
https://www.gc.gov.cn/columns/4f61a1e9-ab0a-4d20-953b-376b1839442f/202404/24/8152307c-6088-4103-9430-b82b8a0082a2.html
逐件申请、逐个拟送法院、逐项先行裁定判断。限本法，不判断法院审查结果。
-/

namespace CnLaw.Semantics.RuralLandArbitration.InterimRelief
open CnLaw CnLaw.Organization

/-- 各款中分别核对的规范命题。 -/
@[legal_model, legal_non_action] inductive Clause where
  | propertyRisk | propertyReferral | loss | evidenceRisk | evidenceReferral | interim | enforcement | security
  deriving DecidableEq, Repr

@[legal_model] def propertyRiskText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 26) "1"
    "一方当事人因另一方当事人的行为或者其他原因，可能使裁决不能执行或者难以执行的，可以申请财产保全。").literalModel
    "不能执行与难以执行的风险择一即足。" "限第26条第1款本句。" [.propertyRisk]

@[legal_model] def propertyRiskMap : LegalModel.EnumerationMapping propertyRiskText :=
  propertyRiskText.mapSingleExplicit
    "一方当事人因另一方当事人的行为或者其他原因，可能使裁决不能执行或者难以执行的，可以申请财产保全" [.propertyRisk]

@[norm_projection] def propertyRiskProjection : LegalModel.EnumerationProjection propertyRiskText :=
  propertyRiskMap.statement .permission "一方当事人"
    (decode := propertyRiskMap.decodeExact
      "申请财产保全"
      "一方当事人因另一方当事人的行为或者其他原因，可能使裁决不能执行或者难以执行的，可以申请财产保全")
    (prerequisites := ["因另一方当事人的行为或者其他原因，可能使裁决不能执行或者难以执行"])

@[legal_model] def propertyReferralText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 26) "2"
    "当事人申请财产保全的，农村土地承包仲裁委员会应当将当事人的申请提交被申请人住所地或者财产所在地的基层人民法院。").literalModel
    "申请触发转交义务，两地择一并限基层法院。" "限第26条第2款本句。" [.propertyReferral]

@[legal_model] def propertyReferralMap : LegalModel.EnumerationMapping propertyReferralText :=
  propertyReferralText.mapSingleExplicit
    "当事人申请财产保全的，农村土地承包仲裁委员会应当将当事人的申请提交被申请人住所地或者财产所在地的基层人民法院" [.propertyReferral]

@[norm_projection] def propertyReferralProjection : LegalModel.EnumerationProjection propertyReferralText :=
  propertyReferralMap.statement .duty "农村土地承包仲裁委员会"
    (decode := propertyReferralMap.decodeExact
      "将当事人的财产保全申请提交被申请人住所地或者财产所在地的基层人民法院"
      "当事人申请财产保全的，农村土地承包仲裁委员会应当将当事人的申请提交被申请人住所地或者财产所在地的基层人民法院")
    (prerequisites := ["当事人申请财产保全"])

@[legal_model] def lossText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 26) "3"
    "申请有错误的，申请人应当赔偿被申请人因财产保全所遭受的损失。").literalModel
    "错误申请人赔偿被申请人因该保全所受损失。" "限第26条第3款本句。" [.loss]

@[legal_model] def lossMap : LegalModel.EnumerationMapping lossText :=
  lossText.mapSingleExplicit
    "申请有错误的，申请人应当赔偿被申请人因财产保全所遭受的损失" [.loss]

@[norm_projection] def lossProjection : LegalModel.EnumerationProjection lossText :=
  lossMap.statement .penalty "申请人"
    (decode := lossMap.decodeExact
      "赔偿被申请人因财产保全所遭受的损失"
      "申请有错误的，申请人应当赔偿被申请人因财产保全所遭受的损失")
    (prerequisites := ["申请有错误"])

@[legal_model] def evidenceRiskText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 41) "1"
    "在证据可能灭失或者以后难以取得的情况下，当事人可以申请证据保全。").literalModel
    "可能灭失与以后难以取得择一即足。" "限第41条第一句。" [.evidenceRisk]

@[legal_model] def evidenceRiskMap : LegalModel.EnumerationMapping evidenceRiskText :=
  evidenceRiskText.mapSingleExplicit
    "在证据可能灭失或者以后难以取得的情况下，当事人可以申请证据保全" [.evidenceRisk]

@[norm_projection] def evidenceRiskProjection : LegalModel.EnumerationProjection evidenceRiskText :=
  evidenceRiskMap.statement .permission "当事人"
    (decode := evidenceRiskMap.decodeExact
      "申请证据保全"
      "在证据可能灭失或者以后难以取得的情况下，当事人可以申请证据保全")
    (prerequisites := ["证据可能灭失或者以后难以取得"])

@[legal_model] def evidenceReferralText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 41) "1"
    "当事人申请证据保全的，农村土地承包仲裁委员会应当将当事人的申请提交证据所在地的基层人民法院。").literalModel
    "申请触发转交义务，限证据所在地基层法院。" "限第41条第二句。" [.evidenceReferral]

@[legal_model] def evidenceReferralMap : LegalModel.EnumerationMapping evidenceReferralText :=
  evidenceReferralText.mapSingleExplicit
    "当事人申请证据保全的，农村土地承包仲裁委员会应当将当事人的申请提交证据所在地的基层人民法院" [.evidenceReferral]

@[norm_projection] def evidenceReferralProjection : LegalModel.EnumerationProjection evidenceReferralText :=
  evidenceReferralMap.statement .duty "农村土地承包仲裁委员会"
    (decode := evidenceReferralMap.decodeExact
      "将当事人的证据保全申请提交证据所在地的基层人民法院"
      "当事人申请证据保全的，农村土地承包仲裁委员会应当将当事人的申请提交证据所在地的基层人民法院")
    (prerequisites := ["当事人申请证据保全"])

@[legal_model] def interimText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 42) "1"
    "对权利义务关系明确的纠纷，经当事人申请，仲裁庭可以先行裁定维持现状、恢复农业生产以及停止取土、占地等行为。").literalModel
    "关系明确且有申请时仲裁庭可在法定范围内先行裁定。" "限第42条第1款本句。" [.interim]

@[legal_model] def interimMap : LegalModel.EnumerationMapping interimText :=
  interimText.mapSingleExplicit
    "对权利义务关系明确的纠纷，经当事人申请，仲裁庭可以先行裁定维持现状、恢复农业生产以及停止取土、占地等行为" [.interim]

@[norm_projection] def interimProjection : LegalModel.EnumerationProjection interimText :=
  interimMap.statement .authority "仲裁庭"
    (decode := interimMap.decodeExact
      "先行裁定维持现状、恢复农业生产以及停止取土、占地等行为"
      "对权利义务关系明确的纠纷，经当事人申请，仲裁庭可以先行裁定维持现状、恢复农业生产以及停止取土、占地等行为")
    (prerequisites := ["对权利义务关系明确的纠纷", "经当事人申请"])

@[legal_model] def enforcementText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 42) "2"
    "一方当事人不履行先行裁定的，另一方当事人可以向人民法院申请执行").literalModel
    "一方不履行先行裁定时另一方有申请执行权。" "限第42条第2款前半句。" [.enforcement]

@[legal_model] def enforcementMap : LegalModel.EnumerationMapping enforcementText :=
  enforcementText.mapSingleExplicit
    "一方当事人不履行先行裁定的，另一方当事人可以向人民法院申请执行" [.enforcement]

@[norm_projection] def enforcementProjection : LegalModel.EnumerationProjection enforcementText :=
  enforcementMap.statement .right "另一方当事人"
    (decode := enforcementMap.decodeExact
      "向人民法院申请执行先行裁定"
      "一方当事人不履行先行裁定的，另一方当事人可以向人民法院申请执行")
    (prerequisites := ["一方当事人不履行先行裁定"])

@[legal_model] def securityText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 42) "2"
    "但应当提供相应的担保。").literalModel
    "申请执行先行裁定的另一方应当提供相应担保。" "限第42条第2款但书。" [.security]

@[legal_model] def securityMap : LegalModel.EnumerationMapping securityText :=
  securityText.mapSingleExplicit
    "但应当提供相应的担保" [.security]

@[norm_projection] def securityProjection : LegalModel.EnumerationProjection securityText :=
  securityMap.statement .duty "申请执行的另一方当事人"
    (decode := securityMap.decodeExact
      "提供相应的担保"
      "但应当提供相应的担保")
    (prerequisites := ["向人民法院申请执行先行裁定"])

/-- 第26条第1款。两个风险分别核实，原因均可为对方行为或其他原因。 -/
@[legal_model] def propertyRisk : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨propertyRiskText.reading, fun impossible difficult => impossible.or difficult⟩

/-- 第41条前句。 -/
@[legal_model] def evidenceRisk : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨evidenceRiskText.reading, fun loss laterDifficulty => loss.or laterDifficulty⟩

/-- 同一拟送人民法院，各地点可重合。 -/
@[legal_model] structure Court where
  basic : FactStatus
  respondentDomicile : FactStatus
  assetSite : FactStatus
  evidenceSite : FactStatus

/-- 已申请即有转交义务，所附三值仅评价拟送法院。 -/
@[legal_model, legal_non_action] inductive Referral where
  | noRequest
  | requestUnknown
  | mustRefer (properCourt : FactStatus)
  deriving DecidableEq, Repr

@[legal_model] def propertyReferral : LegalModel (FactStatus → Court → Referral) :=
  ⟨propertyReferralText.reading, fun filed c =>
    match filed with
    | .negated => .noRequest
    | .undetermined => .requestUnknown
    | .established =>
      .mustRefer (c.basic.and (c.respondentDomicile.or c.assetSite))⟩

@[legal_model] def evidenceReferral : LegalModel (FactStatus → Court → Referral) :=
  ⟨evidenceReferralText.reading, fun filed c =>
    match filed with
    | .negated => .noRequest
    | .undetermined => .requestUnknown
    | .established => .mustRefer (c.basic.and c.evidenceSite)⟩

/-- 对同一被申请人，以分为单位，区分因财产保全所受损失与其他损失。 -/
@[legal_model] structure LossAccount where
  attributableFen : Option Nat
  unrelatedFen : Nat

@[legal_model, legal_non_action] inductive Compensation where
  | noError
  | errorUnknown
  | liable (amountFen : Option Nat)
  deriving DecidableEq, Repr

@[legal_model] def loss : LegalModel (FactStatus → LossAccount → Compensation) :=
  ⟨lossText.reading, fun error account =>
    match error with
    | .negated => .noError
    | .undetermined => .errorUnknown
    | .established => .liable account.attributableFen⟩

/-- 第42条第1款列举的措施类别。其他停止行为是否属“等”另核。 -/
@[legal_model, legal_non_action] inductive Measure where
  | statusQuo | restoreProduction | stopExcavation | stopOccupation
  | other (withinScope : FactStatus)
  deriving DecidableEq, Repr

@[legal_model] def interim : LegalModel (FactStatus → FactStatus → Measure → FactStatus) :=
  ⟨interimText.reading, fun clear requested m =>
    let residual : ComparisonConditions.Residual Measure := .explicit fun item =>
      match item with
      | .other inScope => inScope
      | _ => .negated
    let listed := match m with
      | .other _ => FactStatus.negated
      | _ => FactStatus.established
    let scope := residual.assess listed m
    (clear.and requested).and scope⟩

/-- 核实实际存在的先行裁定及相对方未履行，不能从可裁定推定已裁定。 -/
@[legal_model] def enforcement : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨enforcementText.reading, fun ordered defaulted => ordered.and defaulted⟩

/-- 针对另一方向法院申请执行先行裁定，标出相应担保是否齐备。 -/
@[legal_model, legal_non_action] inductive Guarantee where
  | noFiling
  | filingUnknown
  | required (adequate : FactStatus)
  deriving DecidableEq, Repr

@[legal_model] def security : LegalModel (FactStatus → FactStatus → Guarantee) :=
  ⟨securityText.reading, fun filed adequate =>
    match filed with
    | .negated => .noFiling
    | .undetermined => .filingUnknown
    | .established => .required adequate⟩

/-- 本款的申请依据与实际申请担保同时齐备。法院审查另计。 -/
@[legal_model] def securedApplication (o d f a : FactStatus) : FactStatus :=
  let ready := match security.expected f a with
    | .noFiling => FactStatus.negated
    | .filingUnknown => FactStatus.undetermined.and a
    | .required status => status
  (enforcement.expected o d).and ready

@[legal_model] def securedApplicationModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_008", "2009-06-27"⟩ (.ordinary 42) "2"
    "一方当事人不履行先行裁定的，另一方当事人可以向人民法院申请执行，但应当提供相应的担保。").literalModel
    "合看申请执行的依据、实际申请和相应担保。" "仅核本款要件，不推断法院处理结果。" securedApplication

/- 条件的否定和待核是对同一法定条件的不同核实结果。下列载荷取待核值作为
   构造器见证，法院是否适格、金额及担保是否相应均由后面的全称定理逐案刻画。 -/
@[legal_model] def referralStates : LegalModel (List Referral) :=
  ⟨propertyReferralText.reading, [.noRequest, .requestUnknown, .mustRefer .undetermined]⟩

@[legal_model] def referralTerms : LegalModel.EnumerationMapping referralStates :=
  referralStates.mapEntries
    [("当事人申请财产保全的", [.noRequest, .requestUnknown]),
     ("应当将当事人的申请提交被申请人住所地或者财产所在地的基层人民法院", [.mustRefer .undetermined])]

@[legal_model] def compensationStates : LegalModel (List Compensation) :=
  ⟨lossText.reading, [.noError, .errorUnknown, .liable none]⟩

@[legal_model] def compensationTerms : LegalModel.EnumerationMapping compensationStates :=
  compensationStates.mapEntries
    [("申请有错误的", [.noError, .errorUnknown]),
     ("申请人应当赔偿被申请人因财产保全所遭受的损失", [.liable none])]

@[legal_model] def measures : LegalModel (List Measure) :=
  ⟨interimText.reading, [.statusQuo, .restoreProduction, .stopExcavation, .stopOccupation,
    .other .undetermined]⟩

@[legal_model] def measureTerms : LegalModel.EnumerationMapping measures :=
  measures.mapAtoms
    [("维持现状", .statusQuo), ("恢复农业生产", .restoreProduction),
     ("停止取土", .stopExcavation), ("占地", .stopOccupation), ("等行为", .other .undetermined)]

@[legal_model] def guaranteeStates : LegalModel (List Guarantee) :=
  ⟨securedApplicationModel.reading, [.noFiling, .filingUnknown, .required .undetermined]⟩

@[legal_model] def guaranteeTerms : LegalModel.EnumerationMapping guaranteeStates :=
  guaranteeStates.mapEntries
    [("向人民法院申请执行", [.noFiling, .filingUnknown]),
     ("但应当提供相应的担保", [.required .undetermined])]

theorem property_risk_cases (i d : FactStatus) :
    propertyRisk.expected i d =
      if i = .established ∨ d = .established then .established
      else if i = .negated ∧ d = .negated then .negated else .undetermined := by
  cases i <;> cases d <;> decide

theorem evidence_risk_cases (l d : FactStatus) :
    evidenceRisk.expected l d =
      if l = .established ∨ d = .established then .established
      else if l = .negated ∧ d = .negated then .negated else .undetermined := by
  cases l <;> cases d <;> decide

theorem property_court_cases (f : FactStatus) (c : Court) :
    propertyReferral.expected f c =
      if f = .negated then .noRequest
      else if f = .undetermined then .requestUnknown
      else if c.basic = .negated ∨
          (c.respondentDomicile = .negated ∧ c.assetSite = .negated) then .mustRefer .negated
      else if c.basic = .established ∧
          (c.respondentDomicile = .established ∨ c.assetSite = .established)
        then .mustRefer .established else .mustRefer .undetermined := by
  cases f
  · rcases c with ⟨b, d, a, e⟩
    cases b <;> cases d <;> cases a <;> rfl
  · rfl
  · rfl

theorem evidence_court_cases (f : FactStatus) (c : Court) :
    evidenceReferral.expected f c =
      if f = .negated then .noRequest
      else if f = .undetermined then .requestUnknown
      else if c.basic = .negated ∨ c.evidenceSite = .negated then .mustRefer .negated
      else if c.basic = .established ∧ c.evidenceSite = .established
        then .mustRefer .established else .mustRefer .undetermined := by
  cases f
  · rcases c with ⟨b, d, a, e⟩
    cases b <;> cases e <;> rfl
  · rfl
  · rfl

/-- 两份申请均已提出时，同一法院同时满足两条的充要条件。 -/
theorem shared_court_iff (c : Court) :
    (propertyReferral.expected .established c = .mustRefer .established ∧
     evidenceReferral.expected .established c = .mustRefer .established) ↔
      c.basic = .established ∧ c.evidenceSite = .established ∧
      (c.respondentDomicile = .established ∨ c.assetSite = .established) := by
  simp only [propertyReferral, evidenceReferral, Referral.mustRefer.injEq,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]
  exact ⟨fun h => ⟨h.2.1, h.2.2, h.1.2⟩, fun h => ⟨⟨h.1, h.2.2⟩, h.1, h.2.1⟩⟩

theorem error_loss_cases (e : FactStatus) (n : Option Nat) (other : Nat) :
    loss.expected e ⟨n, other⟩ =
      if e = .established then .liable n
      else if e = .negated then .noError else .errorUnknown := by
  cases e <;> rfl

theorem interim_cases (c r : FactStatus) (m : Measure) :
    interim.expected c r m =
      if c = .negated ∨ r = .negated ∨ m = .other .negated then .negated
      else if c = .undetermined ∨ r = .undetermined ∨ m = .other .undetermined
        then .undetermined else .established := by
  cases m with
  | other s => cases c <;> cases r <;> cases s <;> decide
  | _ => cases c <;> cases r <;> decide

theorem enforcement_cases (o d : FactStatus) :
    enforcement.expected o d =
      if o = .negated ∨ d = .negated then .negated
      else if o = .established ∧ d = .established then .established else .undetermined := by
  cases o <;> cases d <;> decide

theorem security_cases (f a : FactStatus) :
    security.expected f a =
      if f = .established then .required a
      else if f = .negated then .noFiling else .filingUnknown := by
  cases f <;> rfl

theorem secured_application_cases (o d f a : FactStatus) :
    securedApplication o d f a =
      if o = .negated ∨ d = .negated ∨ f = .negated ∨ a = .negated then .negated
      else if o = .established ∧ d = .established ∧ f = .established ∧ a = .established
        then .established else .undetermined := by
  cases o <;> cases d <;> cases f <;> cases a <;> decide

example :
    securedApplication .established .established .established .established = .established ∧
    securedApplication .established .established .established .undetermined = .undetermined ∧
    securedApplication .established .established .undetermined .established = .undetermined ∧
    securedApplication .established .established .undetermined .negated = .negated := by decide

example :
    let c : Court := ⟨.established, .undetermined, .established, .negated⟩
    propertyRisk.expected .undetermined .established = .established ∧
    evidenceRisk.expected .negated .undetermined = .undetermined ∧
    propertyReferral.expected .established c = .mustRefer .established ∧
    evidenceReferral.expected .established c = .mustRefer .negated ∧
    propertyReferral.expected .established { c with assetSite := .negated } =
      .mustRefer .undetermined ∧
    evidenceReferral.expected .undetermined c = .requestUnknown ∧
    evidenceReferral.expected .established { c with evidenceSite := .established } =
      .mustRefer .established := by decide

example :
    loss.expected .established ⟨some 1, 200⟩ = .liable (some 1) ∧
    loss.expected .established ⟨some 0, 200⟩ = .liable (some 0) ∧
    loss.expected .established ⟨none, 200⟩ = .liable none ∧
    loss.expected .negated ⟨some 1, 200⟩ = .noError := by decide

example :
    interim.expected .established .established .restoreProduction = .established ∧
    interim.expected .established .negated (.other .undetermined) = .negated ∧
    enforcement.expected .negated .undetermined = .negated ∧
    enforcement.expected .established .established = .established ∧
    interim.expected .established .established (.other .undetermined) = .undetermined ∧
    security.expected .undetermined .negated = .filingUnknown ∧
    security.expected .established .negated = .required .negated := by decide

end CnLaw.Semantics.RuralLandArbitration.InterimRelief
