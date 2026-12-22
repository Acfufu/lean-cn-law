import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国民法典》第一百五十八、一百六十条：附条件与附期限民事法律行为的生效、失效

2020-05-28 通过、2021-01-01 施行的《中华人民共和国民法典》总则编
（`cn_03_001`，`corpus/civil_code_general.md`）第一百五十八条、第一百六十条：
民事法律行为可以附条件/附期限，根据其性质不得附条件/附期限的除外；
附生效条件自条件成就时生效，附解除条件自条件成就时失效；
附生效期限自期限届至时生效，附终止期限自期限届满时失效。
第159条附条件不正当促成/阻止拟制另见既有 ConditionsFabricated，不重复。

本模块只核第158、160条附条件/附期限类型与效力时点；
根据性质是否不得附条件/期限、条件是否成就、期限是否届至/届满以及行为基础效力
由外部事实或审理者核定。本模块不认定立法缺陷。
-/

namespace CnLaw.Semantics.CivilCommercial.ConditionsAndTerms

open CnLaw CnLaw.Organization

@[legal_auxiliary "三值否定成立的通用展开"]
private theorem not_established_iff (s : FactStatus) :
    s.not = .established ↔ s = .negated := by
  cases s <;> decide

@[legal_auxiliary "三值否定为否定的通用展开"]
private theorem not_negated_iff (s : FactStatus) :
    s.not = .negated ↔ s = .established := by
  cases s <;> decide

@[legal_auxiliary "三值合取否定的通用展开"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-! ## 一、第一百五十八条：附条件民事法律行为 -/

@[legal_model, legal_non_action] inductive ConditionKind where
  | suspensive
  | resolutive
  deriving DecidableEq, Repr

@[legal_model] def conditionKinds : LegalModel (List ConditionKind) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 158 "1"
       "附生效条件的民事法律行为，自条件成就时生效。附解除条件的民事法律行为，自条件成就时失效。"
     methods := [.literal]
     conclusion := "附条件民事法律行为区分附生效条件与附解除条件；前者自条件成就时生效，后者自条件成就时失效。"
     scopeNote := "只列第158条附生效条件与附解除条件两类；根据性质不得附条件及条件成就的认定由外部核定。"
     externalFacts := ["条件类型属于生效条件还是解除条件。"] },
   [.suspensive, .resolutive]⟩

@[legal_model] def conditionKindsMapping : LegalModel.EnumerationMapping conditionKinds where
  entries := [
    ("附生效条件", [.suspensive]),
    ("附解除条件", [.resolutive])]

theorem condition_kinds_exact (k : ConditionKind) :
    k ∈ conditionKinds.expected ↔ k = .suspensive ∨ k = .resolutive := by
  cases k <;> simp [conditionKinds]

@[legal_model] structure ConditionalActFacts where
  kind : ConditionKind
  /-- 依其性质可以附条件（“不得附条件”的否定）。 -/
  naturePermitsCondition : FactStatus
  /-- 条件是否成就。 -/
  conditionAchieved : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art158ConditionalEffect :
    LegalModel (ConditionalActFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 158 "1"
       "民事法律行为可以附条件，但是根据其性质不得附条件的除外。附生效条件的民事法律行为，自条件成就时生效。附解除条件的民事法律行为，自条件成就时失效。"
     methods := [.literal]
     conclusion := "依其性质可以附条件的：附生效条件自条件成就时生效，条件未成就时不生效；附解除条件自条件成就时失效，条件未成就时仍有效。"
     scopeNote := "只核附条件民事法律行为的效力状态；不得附条件的性质判断、条件成就与否及行为其他效力要件由外部核定。性质不允许附加时输出否定仅表示不能依第158条按条件成就产生相应效力，不等同于基础民事法律行为确定无效或确定失效。"
     externalFacts := ["是否依其性质可以附条件，条件是否成就，属于生效条件还是解除条件。"] },
   fun f =>
     match f.kind with
     | .suspensive => f.naturePermitsCondition.and f.conditionAchieved
     | .resolutive => f.naturePermitsCondition.and f.conditionAchieved.not⟩

theorem art158_conditional_effect_iff (f : ConditionalActFacts) :
    art158ConditionalEffect.expected f = .established ↔
      f.naturePermitsCondition = .established ∧
        (match f.kind with
         | .suspensive => f.conditionAchieved = .established
         | .resolutive => f.conditionAchieved = .negated) := by
  unfold art158ConditionalEffect
  cases h : f.kind <;> simp [h, FactStatus.and_eq_established_iff, not_established_iff]

theorem art158_conditional_effect_exact (f : ConditionalActFacts) :
    art158ConditionalEffect.expected f =
      match f.kind with
      | .suspensive => f.naturePermitsCondition.and f.conditionAchieved
      | .resolutive => f.naturePermitsCondition.and f.conditionAchieved.not := rfl

theorem art158_conditional_effect_negated_iff (f : ConditionalActFacts) :
    art158ConditionalEffect.expected f = .negated ↔
      f.naturePermitsCondition = .negated ∨
        (f.kind = .suspensive ∧ f.conditionAchieved = .negated) ∨
        (f.kind = .resolutive ∧ f.conditionAchieved = .established) := by
  unfold art158ConditionalEffect
  cases h : f.kind <;>
    simp [h, and_negated_iff, not_negated_iff]

theorem art158_conditional_edges :
    art158ConditionalEffect.expected ⟨.suspensive, .established, .established⟩ = .established ∧
    art158ConditionalEffect.expected ⟨.suspensive, .established, .negated⟩ = .negated ∧
    art158ConditionalEffect.expected ⟨.resolutive, .established, .established⟩ = .negated ∧
    art158ConditionalEffect.expected ⟨.resolutive, .established, .negated⟩ = .established ∧
    art158ConditionalEffect.expected ⟨.resolutive, .established, .undetermined⟩ = .undetermined ∧
    art158ConditionalEffect.expected ⟨.suspensive, .established, .undetermined⟩ = .undetermined ∧
    art158ConditionalEffect.expected ⟨.resolutive, .negated, .established⟩ = .negated := by
  decide

/-! ## 二、第一百六十条：附期限民事法律行为 -/

@[legal_model, legal_non_action] inductive TermKind where
  | suspensive
  | terminating
  deriving DecidableEq, Repr

@[legal_model] def termKinds : LegalModel (List TermKind) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 160 "1"
       "附生效期限的民事法律行为，自期限届至时生效。附终止期限的民事法律行为，自期限届满时失效。"
     methods := [.literal]
     conclusion := "附期限民事法律行为区分附生效期限与附终止期限；前者自期限届至时生效，后者自期限届满时失效。"
     scopeNote := "只列第160条附生效期限与附终止期限两类；根据性质不得附期限及期限届至/届满的认定由外部核定。"
     externalFacts := ["期限类型属于生效期限还是终止期限。"] },
   [.suspensive, .terminating]⟩

@[legal_model] def termKindsMapping : LegalModel.EnumerationMapping termKinds where
  entries := [
    ("附生效期限", [.suspensive]),
    ("附终止期限", [.terminating])]

theorem term_kinds_exact (k : TermKind) :
    k ∈ termKinds.expected ↔ k = .suspensive ∨ k = .terminating := by
  cases k <;> simp [termKinds]

@[legal_model] structure TermActFacts where
  kind : TermKind
  /-- 依其性质可以附期限（“不得附期限”的否定）。 -/
  naturePermitsTerm : FactStatus
  /-- 期限是否届至（生效期限）或届满（终止期限）。 -/
  termReached : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art160TermEffect :
    LegalModel (TermActFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 160 "1"
       "民事法律行为可以附期限，但是根据其性质不得附期限的除外。附生效期限的民事法律行为，自期限届至时生效。附终止期限的民事法律行为，自期限届满时失效。"
     methods := [.literal]
     conclusion := "依其性质可以附期限的：附生效期限自期限届至时生效，未届至时不生效；附终止期限自期限届满时失效，未届满时仍有效。"
     scopeNote := "只核附期限民事法律行为的效力状态；不得附期限的性质判断、期限届至或届满及行为其他效力要件由外部核定。性质不允许附加时输出否定仅表示不能依第160条按期限届至/届满产生相应效力，不等同于基础民事法律行为确定无效或确定失效。"
     externalFacts := ["是否依其性质可以附期限，期限是否届至或届满，属于生效期限还是终止期限。"] },
   fun f =>
     match f.kind with
     | .suspensive => f.naturePermitsTerm.and f.termReached
     | .terminating => f.naturePermitsTerm.and f.termReached.not⟩

theorem art160_term_effect_iff (f : TermActFacts) :
    art160TermEffect.expected f = .established ↔
      f.naturePermitsTerm = .established ∧
        (match f.kind with
         | .suspensive => f.termReached = .established
         | .terminating => f.termReached = .negated) := by
  unfold art160TermEffect
  cases h : f.kind <;> simp [h, FactStatus.and_eq_established_iff, not_established_iff]

theorem art160_term_effect_exact (f : TermActFacts) :
    art160TermEffect.expected f =
      match f.kind with
      | .suspensive => f.naturePermitsTerm.and f.termReached
      | .terminating => f.naturePermitsTerm.and f.termReached.not := rfl

theorem art160_term_effect_negated_iff (f : TermActFacts) :
    art160TermEffect.expected f = .negated ↔
      f.naturePermitsTerm = .negated ∨
        (f.kind = .suspensive ∧ f.termReached = .negated) ∨
        (f.kind = .terminating ∧ f.termReached = .established) := by
  unfold art160TermEffect
  cases h : f.kind <;>
    simp [h, and_negated_iff, not_negated_iff]

theorem art160_term_edges :
    art160TermEffect.expected ⟨.suspensive, .established, .established⟩ = .established ∧
    art160TermEffect.expected ⟨.suspensive, .established, .negated⟩ = .negated ∧
    art160TermEffect.expected ⟨.terminating, .established, .established⟩ = .negated ∧
    art160TermEffect.expected ⟨.terminating, .established, .negated⟩ = .established ∧
    art160TermEffect.expected ⟨.terminating, .established, .undetermined⟩ = .undetermined ∧
    art160TermEffect.expected ⟨.suspensive, .established, .undetermined⟩ = .undetermined ∧
    art160TermEffect.expected ⟨.terminating, .negated, .established⟩ = .negated := by
  decide

-- 逐模型核对主法源条号、款号与主要辅助来源，防止条文错位。
example :
    [(conditionKinds.reading.source.provision.article.base,
        conditionKinds.reading.source.provision.paragraph),
      (art158ConditionalEffect.reading.source.provision.article.base,
        art158ConditionalEffect.reading.source.provision.paragraph),
      (termKinds.reading.source.provision.article.base,
        termKinds.reading.source.provision.paragraph),
      (art160TermEffect.reading.source.provision.article.base,
        art160TermEffect.reading.source.provision.paragraph)].map (fun p => (p.1, p.2)) =
      [(158, "1"), (158, "1"), (160, "1"), (160, "1")] := rfl

end CnLaw.Semantics.CivilCommercial.ConditionsAndTerms
