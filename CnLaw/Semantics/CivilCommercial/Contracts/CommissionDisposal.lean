import Std
import CnLaw.Kernel.Interpretation

import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Commission possession, safekeeping and disposal

PRC Civil Code, Articles 953 and 954.
Adopted 2020-05-28; effective 2021-01-01.
Official source:
https://www.court.gov.cn/zixun/xiangqing/233181.html

The scope is an established commission contract.
Article 953 concerns possession and proper safekeeping.
Article 954 concerns conditions existing at delivery and
two alternative statutory grounds for disposal.

Findings are externally established legal facts.
Unknown evidence is not treated as a negative finding.
No monetary award or fixed contact deadline is inferred.
-/

namespace CnLaw.Semantics.CommissionDisposal

/-- A finding is established, negated, or unresolved. -/
@[legal_auxiliary "Three-valued evidence carrier, not a statutory category."] inductive Finding where
  | no
  | unknown
  | yes
  deriving DecidableEq, Repr

/-- Consent concerns the particular proposed disposal.
Explicit refusal is distinguished from absence of consent. -/
@[legal_model, legal_non_action] inductive Consent where
  | granted
  | refused
  | notObtained
  | unknown
  deriving DecidableEq, Repr

-- Article 954 expressly names consent, not an exhaustive taxonomy of evidence states.
attribute [legal_auxiliary "Prior refusal is an input to the preserved review-sensitive interpretation, not a statutory enumeration item of Art. 954."] Consent.refused
attribute [legal_auxiliary "Absence of obtained consent is an evidence state, not the statutory inability-to-contact condition."] Consent.notObtained
attribute [legal_auxiliary "Unresolved consent is an evidence state, not an enumerated statutory category."] Consent.unknown

@[legal_auxiliary "Truth-table conjunction on evidence findings; no legal premise or effect."] def andF (a b : Finding) : Finding :=
  match a with
  | .no => .no
  | .yes => b
  | .unknown =>
    match b with
    | .no => .no
    | _ => .unknown

@[legal_auxiliary "Truth-table disjunction on evidence findings; no legal premise or effect."] def orF (a b : Finding) : Finding :=
  match a with
  | .yes => .yes
  | .no => b
  | .unknown =>
    match b with
    | .yes => .yes
    | _ => .unknown

@[legal_auxiliary "Truth-table negation on evidence findings; no legal premise or effect."] def notF (a : Finding) : Finding :=
  match a with
  | .yes => .no
  | .no => .yes
  | .unknown => .unknown

@[legal_model] def consentFinding (c : Consent) : Finding :=
  match c with
  | .granted => .yes
  | .refused => .no
  | .notObtained => .no
  | .unknown => .unknown

@[legal_auxiliary "Pure truth-table lemma for conjunction."] theorem andF_yes_iff (a b : Finding) :
    andF a b = .yes ↔
      a = .yes ∧ b = .yes := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "Pure truth-table lemma for disjunction."] theorem orF_yes_iff (a b : Finding) :
    orF a b = .yes ↔
      a = .yes ∨ b = .yes := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "Pure truth-table lemma for negation."] theorem notF_yes_iff (a : Finding) :
    notF a = .yes ↔ a = .no := by
  cases a <;> decide

theorem consent_yes_iff (c : Consent) :
    consentFinding c = .yes ↔
      c = .granted := by
  cases c <;> decide

/-- Article 953: possession triggers the safekeeping duty.

Possession and proper care concern the relevant period
under examination, not necessarily the present moment.
-/
@[legal_model] def careDuty (possesses : Finding) : Finding :=
  possesses

/-- Nonperformance of the Article 953 duty.
This is not a determination of damages or final liability.
-/
@[legal_model] def careBreach (possesses properCare : Finding) : Finding :=
  andF possesses (notF properCare)

/-- Article 954: actual delivery and at least one of the
three conditions existing at delivery.

A later-arising defect alone does not establish this
particular statutory ground.
-/
@[legal_model] def qualifies
    (delivered defectAtDelivery rotProneAtDelivery
      deteriorationProneAtDelivery : Finding) : Finding :=
  andF delivered
    (orF defectAtDelivery
      (orF rotProneAtDelivery deteriorationProneAtDelivery))

/-- Article 954: textual two-route construction.

The consent route and the reasonable-disposal route
are alternative grounds.

`cannotContactTimely` is an externally established
inability to contact the principal in time. Mere failure
to obtain consent is insufficient to establish it.

`reasonableDisposal` concerns the particular disposal
under examination, not merely the existence of urgency.

A negative result excludes only this Article 954 ground.
A positive result is not a finding of overall validity.
-/
@[legal_model] def disposal
    (delivered defectAtDelivery rotProneAtDelivery
      deteriorationProneAtDelivery : Finding)
    (consent : Consent)
    (cannotContactTimely reasonableDisposal : Finding) :
    Finding :=
  andF
    (qualifies delivered defectAtDelivery
      rotProneAtDelivery deteriorationProneAtDelivery)
    (orF (consentFinding consent)
      (andF cannotContactTimely reasonableDisposal))

/-- Review-sensitive alternative.

Where an express refusal remains relevant and the
textual construction would otherwise permit disposal,
reserve the effect of that refusal for legal review.

This is an interpretive alternative, not a purported
additional express requirement of Article 954.
-/
@[legal_model] def refusalAware
    (delivered defectAtDelivery rotProneAtDelivery
      deteriorationProneAtDelivery : Finding)
    (consent : Consent)
    (cannotContactTimely reasonableDisposal : Finding) :
    Finding :=
  let result := disposal delivered defectAtDelivery
    rotProneAtDelivery deteriorationProneAtDelivery
    consent cannotContactTimely reasonableDisposal
  match consent with
  | .refused =>
    match result with
    | .yes => .unknown
    | _ => result
  | _ => result

/-! ## Source-bound legal models (Civil Code, 2020-05-28 edition)
The edition is the promulgated text, effective 2021-01-01. The quoted
paragraphs are the official text; the evidence conventions are separate.
-/
@[legal_source] def source2020Art953 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 953, "1"⟩
  quotation := "行纪人占有委托物的，应当妥善保管委托物。"

@[legal_source] def source2020Art954 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 954, "1"⟩
  quotation := "委托物交付给行纪人时有瑕疵或者容易腐烂、变质的，经委托人同意，行纪人可以处分该物；不能与委托人及时取得联系的，行纪人可以合理处分。"

@[legal_source] def source2020Art922 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 922, "1"⟩
  quotation := "受托人应当按照委托人的指示处理委托事务。需要变更委托人指示的，应当经委托人同意；因情况紧急，难以和委托人取得联系的，受托人应当妥善处理委托事务，但是事后应当将该情况及时报告委托人。"

@[legal_source] def source2020Art960 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 960, "1"⟩
  quotation := "本章没有规定的，参照适用委托合同的有关规定。"

@[legal_model] def careDutyModelBinding : CnLaw.LegalModel (Finding → Finding) :=
  ⟨{ source := source2020Art953, methods := [.literal]
     conclusion := "行纪人占有委托物的，应当妥善保管；履行不消灭义务曾经发生的事实。"
     scopeNote := "仅第953条在所考察期间的保管义务，不推定其他义务。"
     assumptions := ["已成立的行纪合同及特定委托物。"]
     externalFacts := ["所考察期间是否占有委托物。"] }, careDuty⟩

@[legal_model] def careBreachModelBinding : CnLaw.LegalModel (Finding → Finding → Finding) :=
  ⟨{ source := source2020Art953, methods := [.literal]
     conclusion := "占有且未妥善保管时，本条义务未履行。"
     scopeNote := "不判断损害、因果关系或最终赔偿责任。"
     assumptions := ["已成立的行纪合同及特定委托物。"]
     externalFacts := ["所考察期间的占有及妥善保管事实。"] }, careBreach⟩

@[legal_model] def consentModelBinding : CnLaw.LegalModel (Consent → Finding) :=
  ⟨{ source := source2020Art954, methods := [.literal]
     conclusion := "经委托人同意是本条第一条处分路径的条件；未获同意不等于无法及时取得联系。"
     scopeNote := "同意针对具体处分；拒绝、未获同意及事实未明仍为不同输入。"
     externalFacts := ["委托人对具体处分的同意状态。"] }, consentFinding⟩

/-- Source-bound positive slice of the actual consent predicate, not all evidence states. -/
@[legal_model] def grantedConsentBinding : CnLaw.LegalModel (List Consent) :=
  ⟨consentModelBinding.reading,
   ([Consent.granted, .refused, .notObtained, .unknown].filter
     (fun c => decide (consentFinding c = .yes)))⟩

@[legal_model] def grantedConsentMapping : CnLaw.LegalModel.EnumerationMapping grantedConsentBinding :=
  { entries := [("经委托人同意", [Consent.granted])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def deliveryModelBinding :
    CnLaw.LegalModel (Finding → Finding → Finding → Finding → Finding) :=
  ⟨{ source := source2020Art954, methods := [.literal]
     conclusion := "实际交付且交付时有瑕疵、容易腐烂、容易变质三者之一。"
     scopeNote := "三项为独立替代事实字段，不是互斥枚举；仅事后新生瑕疵不满足本条交付条件。"
     assumptions := ["已成立的行纪合同及特定委托物。"]
     externalFacts := ["实际交付及交付时的三项物品状态。"] }, qualifies⟩

@[legal_model] def disposalModelBinding : CnLaw.LegalModel
    (Finding → Finding → Finding → Finding → Consent → Finding → Finding → Finding) :=
  ⟨{ source := source2020Art954, methods := [.literal]
     conclusion := "符合交付条件时，经同意处分与不能及时联系且合理处分是两条替代路径。"
     scopeNote := "仅本条处分依据；不判断其他权限、交易效力或赔偿；未获同意不能代替失联事实。"
     assumptions := ["已成立的行纪合同及特定委托物。", "两条路径共享交付条件。"]
     externalFacts := ["交付时物品状态。", "具体处分同意状态。", "不能及时取得联系及具体处分合理性。"] }, disposal⟩

@[legal_model] def refusalAwareModelBinding : CnLaw.LegalModel
    (Finding → Finding → Finding → Finding → Consent → Finding → Finding → Finding) :=
  ⟨{ source := source2020Art954, methods := [.systematic]
     conclusion := "明确拒绝仍相关而文义路径允许处分时，保留未决结果，其他情形不变。"
     scopeNote := "未核验的解释对照；不增加本条明示要件，不把未决等同禁止或认定先前指示必然阻却。"
     supporting := [⟨source2020Art922, .relatedProvision, "既有指示、变更指示及紧急处理的解释背景；不在本模块判定报告义务。"⟩,
                    ⟨source2020Art960, .relatedProvision, "委托合同规则的参照适用依据；不推定已解决条款竞合。"⟩]
     assumptions := ["明确拒绝仍与具体处分相关；不含已撤回或已确定不适用的拒绝。"]
     externalFacts := ["具体拒绝内容、后续情势及联系条件。", "交付条件与处分合理性。"] }, refusalAware⟩

/-- Representative universal theorem for Article 953. -/
theorem art953_iff (p k : Finding) :
    (careDuty p = .yes ↔ p = .yes) ∧
    (careBreach p k = .yes ↔
      p = .yes ∧ k = .no) := by
  simp [careDuty, careBreach, andF_yes_iff, notF_yes_iff]

/-- Representative universal theorem for Article 954. -/
theorem art954_iff
    (d a b c : Finding) (s : Consent)
    (u r : Finding) :
    disposal d a b c s u r = .yes ↔
      d = .yes ∧
      (a = .yes ∨ b = .yes ∨ c = .yes) ∧
      (s = .granted ∨
        (u = .yes ∧ r = .yes)) := by
  simp only [disposal, qualifies, andF_yes_iff,
    orF_yes_iff, consent_yes_iff, and_assoc]

/-- Absence of possession excludes the specific
Article 953 duty and its nonperformance. -/
theorem no_possession (k : Finding) :
    careDuty .no = .no ∧
    careBreach .no k = .no :=
  ⟨rfl, rfl⟩

/-- The duty persists even where it has been performed. -/
theorem care_performance_boundary :
    careDuty .yes = .yes ∧
    careBreach .yes .yes = .no ∧
    careBreach .yes .no = .yes ∧
    careBreach .yes .unknown = .unknown :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Consent independently supplies the Article 954
authorization route for a qualifying delivery. -/
theorem consent_route
    (d a b c u r : Finding)
    (h : qualifies d a b c = .yes) :
    disposal d a b c .granted u r = .yes := by
  simp [disposal, h, consentFinding, orF, andF]

/-- With a qualifying delivery and no obtained consent,
both emergency-route findings remain necessary. -/
theorem emergency_route
    (d a b c u r : Finding)
    (h : qualifies d a b c = .yes) :
    disposal d a b c .notObtained u r =
      andF u r := by
  simp [disposal, h, consentFinding, orF, andF]

/-- Each delivery condition is independently sufficient
for the material-condition component. -/
theorem delivery_alternatives :
    qualifies .yes .yes .no .no = .yes ∧
    qualifies .yes .no .yes .no = .yes ∧
    qualifies .yes .no .no .yes = .yes :=
  ⟨rfl, rfl, rfl⟩

/-- Neither consent nor inability to contact the principal
substitutes for the qualifying delivery conditions. -/
theorem delivery_boundary
    (a b c u r : Finding) (s : Consent) :
    disposal .no a b c s u r = .no ∧
    disposal .yes .no .no .no s u r = .no :=
  ⟨rfl, rfl⟩

/-- Changing only the inability to contact, with all
other facts fixed, changes the emergency permission. -/
theorem contact_boundary :
    disposal .yes .yes .no .no
      .notObtained .yes .yes = .yes ∧
    disposal .yes .yes .no .no
      .notObtained .no .yes = .no ∧
    disposal .yes .yes .no .no
      .notObtained .unknown .yes = .unknown :=
  ⟨rfl, rfl, rfl⟩

/-- Inability to contact does not excuse an unreasonable
disposal under the emergency route. -/
theorem reasonableness_boundary :
    disposal .yes .yes .no .no
      .notObtained .yes .yes = .yes ∧
    disposal .yes .yes .no .no
      .notObtained .yes .no = .no ∧
    disposal .yes .yes .no .no
      .notObtained .yes .unknown = .unknown :=
  ⟨rfl, rfl, rfl⟩

/-- Timely contact without consent does not establish
Article 954 permission merely because disposal is useful.
-/
theorem consent_boundary :
    disposal .yes .yes .no .no
      .granted .no .no = .yes ∧
    disposal .yes .yes .no .no
      .notObtained .no .no = .no ∧
    disposal .yes .yes .no .no
      .unknown .no .no = .unknown :=
  ⟨rfl, rfl, rfl⟩

/-- Unknown evidence remains unresolved where it is
material, but need not defeat an independent sufficient
statutory route. -/
theorem unknown_boundary :
    careDuty .unknown = .unknown ∧
    careBreach .unknown .no = .unknown ∧
    disposal .unknown .yes .no .no
      .granted .no .no = .unknown ∧
    disposal .yes .unknown .no .no
      .granted .no .no = .unknown ∧
    disposal .yes .yes .no .no
      .unknown .yes .yes = .yes ∧
    disposal .yes .yes .no .no
      .granted .yes .unknown = .yes :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Disposal permission and a safekeeping breach
can coexist. Permission does not erase the breach. -/
theorem permission_with_breach :
    disposal .yes .yes .no .no
      .notObtained .yes .yes = .yes ∧
    careDuty .yes = .yes ∧
    careBreach .yes .no = .yes :=
  ⟨rfl, rfl, rfl⟩

/-- The two interpretations coincide for non-refusal
consent states. Only express refusal triggers the
additional review-sensitive branch. -/
theorem refusal_other
    (d a b c u r : Finding) (s : Consent)
    (h : s ≠ .refused) :
    refusalAware d a b c s u r =
      disposal d a b c s u r := by
  cases s with
  | granted => rfl
  | refused => exact (h rfl).elim
  | notObtained => rfl
  | unknown => rfl

/-- Universal characterization of the interpretive
difference for an express refusal. -/
theorem refusal_review
    (d a b c u r : Finding)
    (h : disposal d a b c .refused u r = .yes) :
    refusalAware d a b c .refused u r =
      .unknown := by
  simp [refusalAware, h]

/-- Concrete non-vacuous witness of the difference.
Only the consent/refusal state changes between the
ordinary emergency scenario and the disputed one.
-/
theorem refusal_boundary :
    disposal .yes .yes .no .no
      .refused .yes .yes = .yes ∧
    refusalAware .yes .yes .no .no
      .refused .yes .yes = .unknown ∧
    refusalAware .yes .yes .no .no
      .notObtained .yes .yes = .yes :=
  ⟨rfl, rfl, rfl⟩

open CnLaw.Interpretation

/-- Keep the full three-valued record when comparing grounds for permission. -/
@[legal_model] structure DisposalFacts where
  delivered : Finding
  defect : Finding
  rotProne : Finding
  deteriorationProne : Finding
  consent : Consent
  cannotContactTimely : Finding
  reasonable : Finding
  deriving Repr

/-- Shared comparison domain only. The original functions still handle
negative and unresolved delivery conditions. -/
@[legal_model] def qualifyingDelivery (f : DisposalFacts) : Prop :=
  qualifies f.delivered f.defect f.rotProne f.deteriorationProne = .yes

/-- The proposition asks only whether permission can be affirmed.
Its negation does not establish a prohibition. -/
@[legal_model] def textualCandidate : Candidate DisposalFacts where
  id := "commission-disposal-textual"
  provisionId := "cn_03_001:954"
  methods := [.literal]
  basis := {
    kind := .counterfactualOrDraft
    sourceTitle := "Art. 954 independent routes to permission"
    scopeNote := "Analytical comparison pending legal review."
  }
  status := .unverified
  applies := qualifyingDelivery
  holds := fun f => disposal f.delivered f.defect f.rotProne f.deteriorationProne
    f.consent f.cannotContactTimely f.reasonable = .yes

@[legal_model] def refusalCandidate : Candidate DisposalFacts where
  id := "commission-disposal-refusal"
  provisionId := "cn_03_001:954"
  methods := [.systematic]
  basis := {
    kind := .counterfactualOrDraft
    sourceTitle := "Art. 954 read with Arts. 922 and 960 on instructions"
    scopeNote := "Review the continuing effect of a prior express refusal."
  }
  status := .unverified
  applies := qualifyingDelivery
  holds := fun f => refusalAware f.delivered f.defect f.rotProne f.deteriorationProne
    f.consent f.cannotContactTimely f.reasonable = .yes

/-! ## Bind the existing interpretation comparison without changing its domain or status. -/
@[legal_model] def qualifyingDeliveryModelBinding : CnLaw.LegalModel (DisposalFacts → Prop) :=
  ⟨{ deliveryModelBinding.reading with
     conclusion := "候选解释的共同对照域为已认定符合交付条件的事实。"
     scopeNote := "仅候选比较域；原始三值规则仍处理否定和未决交付条件。" }, qualifyingDelivery⟩

@[legal_model] def textualCandidateModelBinding : CnLaw.LegalModel (Candidate DisposalFacts) :=
  ⟨{ disposalModelBinding.reading with
     conclusion := "文义候选在共同对照域内仅比较能否肯定处分许可。"
     scopeNote := "原候选仍为 unverified；未肯定不等于禁止。" }, textualCandidate⟩

@[legal_model] def refusalCandidateModelBinding : CnLaw.LegalModel (Candidate DisposalFacts) :=
  ⟨{ refusalAwareModelBinding.reading with
     conclusion := "拒绝敏感候选在相同对照域内保留先前明确拒绝的解释分歧。"
     scopeNote := "原候选仍为 unverified；仅比较是否肯定许可，不裁断先前指示效力。" }, refusalCandidate⟩

/-- A relevant earlier refusal followed by an inability to contact in time.
The alternative result is explicitly unresolved, not a negative finding. -/
theorem refusal_disagreement :
    DisagreeOn qualifyingDelivery textualCandidate.holds refusalCandidate.holds := by
  refine ⟨⟨.yes, .yes, .no, .no, .refused, .yes, .yes⟩, rfl,
    Or.inl ⟨refusal_boundary.1, ?_⟩⟩
  change ¬ refusalAware .yes .yes .no .no .refused .yes .yes = .yes
  rw [refusal_boundary.2.1]
  decide

theorem candidates_not_current :
    textualCandidate.isCurrent = false ∧ refusalCandidate.isCurrent = false :=
  ⟨rfl, rfl⟩

/-! ## Regressions through the bound model values -/
example (c : Consent) : c ∈ grantedConsentBinding.expected ↔ consentFinding c = .yes := by
  cases c <;> decide

example :
    grantedConsentMapping.entries = [("经委托人同意", [Consent.granted])] ∧
    grantedConsentBinding.expected = [Consent.granted] ∧
    grantedConsentBinding.reading.source.quotation =
      "委托物交付给行纪人时有瑕疵或者容易腐烂、变质的，经委托人同意，行纪人可以处分该物；不能与委托人及时取得联系的，行纪人可以合理处分。" :=
  ⟨rfl, rfl, rfl⟩

example : careDutyModelBinding.expected .yes = .yes ∧
    careDutyModelBinding.expected .no = .no ∧
    careDutyModelBinding.expected .unknown = .unknown ∧
    careBreachModelBinding.expected .yes .no = .yes :=
  ⟨rfl, rfl, rfl, rfl⟩

-- Change only the material-condition field, then only timely contact or reasonableness.
example : deliveryModelBinding.expected .yes .no .yes .no = .yes ∧
    disposalModelBinding.expected .yes .no .yes .no .notObtained .yes .yes = .yes ∧
    disposalModelBinding.expected .yes .no .no .no .notObtained .yes .yes = .no :=
  ⟨rfl, rfl, rfl⟩

example : disposalModelBinding.expected .yes .yes .no .no .notObtained .yes .yes = .yes ∧
    disposalModelBinding.expected .yes .yes .no .no .notObtained .no .yes = .no ∧
    disposalModelBinding.expected .yes .yes .no .no .notObtained .unknown .yes = .unknown ∧
    disposalModelBinding.expected .yes .yes .no .no .notObtained .yes .no = .no :=
  ⟨rfl, rfl, rfl, rfl⟩

example : refusalAwareModelBinding.expected .yes .yes .no .no .refused .yes .yes = .unknown ∧
    textualCandidateModelBinding.expected.isCurrent = false ∧
    refusalCandidateModelBinding.expected.isCurrent = false :=
  ⟨rfl, rfl, rfl⟩

/-! ## 逐条原文—规则机器核验投影（NormVerify：《民法典》第 953、954 条） -/

open CnLaw.LegalModel

/-- 《民法典》第 953、954 条行纪人保管义务与双路径处分许可的规范要素。 -/
@[legal_model, legal_non_action]
inductive CommissionNormClause where
  | possessionCondition
  | properSafekeepingDuty
  | deliveryDefectCondition
  | principalConsentClause
  | consentDisposalPermission
  | unableToContactCondition
  | reasonableDisposalPermission
  deriving DecidableEq, Repr

@[legal_model] def art953Clauses : CnLaw.LegalModel (List CommissionNormClause) :=
  source2020Art953.literalModel
    "第953条规定行纪人占有委托物的，应当妥善保管委托物。"
    "对应本模块 careDutyModelBinding 与 careBreachModelBinding 的主法源。"
    [.possessionCondition, .properSafekeepingDuty]

@[legal_model] def art953ClausesMapping : EnumerationMapping art953Clauses :=
  art953Clauses.mapAtoms
    [("行纪人占有委托物的", .possessionCondition),
     ("应当妥善保管委托物", .properSafekeepingDuty)]

@[norm_projection] def art953Projection : EnumerationProjection art953Clauses :=
  art953ClausesMapping.statement .duty "行纪人"
    (prerequisites := ["行纪人占有委托物"])
    (decode := fun text => do
      let core ← art953ClausesMapping.decodeWrapped "应当" "" text
      let cond ← art953ClausesMapping.decode "行纪人占有委托物的"
      return cond ++ core)
    (variants := [(fun t => t.replace "妥善保管" "随意处分", none)])
    (wrongActors := ["委托人"])

@[legal_model] def art954r0Clauses : CnLaw.LegalModel (List CommissionNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 954, "1"⟩,
      "委托物交付给行纪人时有瑕疵或者容易腐烂、变质的，经委托人同意，行纪人可以处分该物"⟩
    "第954条前段规定交付时有瑕疵或易腐烂变质的委托物经委托人同意可以处分。"
    "对应本模块 disposalModelBinding 的同意处分路径。"
    [.deliveryDefectCondition, .principalConsentClause, .consentDisposalPermission]

@[legal_model] def art954r0Mapping : EnumerationMapping art954r0Clauses :=
  art954r0Clauses.mapAtoms
    [("委托物交付给行纪人时有瑕疵或者容易腐烂、变质的", .deliveryDefectCondition),
     ("经委托人同意", .principalConsentClause),
     ("行纪人可以处分该物", .consentDisposalPermission)]

@[norm_projection] def art954r0Projection : EnumerationProjection art954r0Clauses :=
  art954r0Mapping.statement .permission "行纪人"
    (prerequisites := ["委托物交付给行纪人时有瑕疵或者容易腐烂、变质", "经委托人同意"])
    (decode := fun text => do
      let core ← art954r0Mapping.decodeExact "处分委托物" "行纪人可以处分该物" text
      let deliv ← art954r0Mapping.decode "委托物交付给行纪人时有瑕疵或者容易腐烂、变质的"
      let cons ← art954r0Mapping.decode "经委托人同意"
      return deliv ++ cons ++ core)
    (variants := [(fun t => t.replace "处分" "毁弃", none)])
    (wrongActors := ["第三人"])

@[legal_model] def art954r1Clauses : CnLaw.LegalModel (List CommissionNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 954, "1"⟩,
      "不能与委托人及时取得联系的，行纪人可以合理处分。"⟩
    "第954条后段规定不能与委托人及时取得联系时行纪人可以合理处分。"
    "对应本模块 disposalModelBinding 与 refusalAwareModelBinding 的失联合理处分路径。"
    [.unableToContactCondition, .reasonableDisposalPermission]

@[legal_model] def art954r1Mapping : EnumerationMapping art954r1Clauses :=
  art954r1Clauses.mapAtoms
    [("不能与委托人及时取得联系的", .unableToContactCondition),
     ("行纪人可以合理处分", .reasonableDisposalPermission)]

@[norm_projection] def art954r1Projection : EnumerationProjection art954r1Clauses :=
  art954r1Mapping.statement .permission "行纪人"
    (prerequisites := ["不能与委托人及时取得联系"])
    (decode := fun text => do
      let core ← art954r1Mapping.decodeExact "合理处分委托物" "行纪人可以合理处分" text
      let cond ← art954r1Mapping.decode "不能与委托人及时取得联系的"
      return cond ++ core)
    (variants := [(fun t => t.replace "合理处分" "任意处分", none)])
    (wrongActors := ["第三人"])

end CnLaw.Semantics.CommissionDisposal
