import Std
import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Civil Code Article 893 — Custody notice

PRC Civil Code, adopted 2020-05-28, effective 2021-01-01.

Official sources:
https://www.court.gov.cn/zixun/xiangqing/233181.html
https://ipc.court.gov.cn/zh-cn/news/view-371.html

Related authority:
Contract General Provisions Interpretation,
Fa Shi [2023] No. 13, Article 63,
effective 2023-12-05.

Article 893 only. Article 897 remains independently applicable
within its own scope.

Causation, relevant knowledge and legally relevant remedial
measures are externally established facts.
-/

namespace CnLaw.Semantics.CustodyNotice

/--
A custody case concerning a relevant omission and loss event.

Each causal flag concerns damage attributable to the relevant
failure to disclose, not merely damage occurring during custody.

Knowledge and remedial measures concern the circumstances
relevant to the custodian's own loss.

Monetary amounts use exact integer fen.
-/
@[legal_model]
structure Case where
  delivered : Bool
  hasDefect : Bool
  needsSpecialMeasures : Bool
  defectDisclosed : Bool
  specialMeasuresDisclosed : Bool
  itemCause : Bool
  keeperCause : Bool
  knows : Bool
  shouldKnow : Bool
  remedyTaken : Bool
  itemLossFen : Int
  keeperLossFen : Int
  deriving Repr

/-- Article 893, first sentence: the duty to disclose. -/
@[legal_model]
def noticeDuty (c : Case) : Prop :=
  c.delivered = true ∧
    (c.hasDefect = true ∨
      c.needsSpecialMeasures = true)

/--
An applicable disclosure duty has not been fulfilled.

Disclosure of one applicable circumstance does not discharge
the duty concerning another undisclosed circumstance.
-/
@[legal_model]
def omission (c : Case) : Prop :=
  c.delivered = true ∧
    ((c.hasDefect = true ∧
      c.defectDisclosed = false) ∨
     (c.needsSpecialMeasures = true ∧
      c.specialMeasuresDisclosed = false))

/--
Article 893: exemption concerning damage to the deposited item.

This is not a general exemption from all custody liability.
-/
@[legal_model]
def itemExemption (c : Case) : Prop :=
  omission c ∧
    c.itemCause = true ∧
    0 < c.itemLossFen

/--
Exception to the depositor's liability for the custodian's
own loss: actual or constructive knowledge together with
failure to take remedial measures.
-/
@[legal_model]
def keeperException (c : Case) : Prop :=
  (c.knows = true ∨ c.shouldKnow = true) ∧
    c.remedyTaken = false

/--
Article 893 liability basis for the custodian's own loss.

This establishes the liability basis, not the final amount
recoverable under the general damages rules.
-/
@[legal_model]
def keeperClaim (c : Case) : Prop :=
  omission c ∧
    c.keeperCause = true ∧
    0 < c.keeperLossFen ∧
    ¬ keeperException c

/-- The statutory exception requires both elements. -/
theorem exception_clear_iff (c : Case) :
    (¬ keeperException c) ↔
      ((c.knows = false ∧ c.shouldKnow = false) ∨
        c.remedyTaken = true) := by
  cases hk : c.knows <;>
    cases hs : c.shouldKnow <;>
    cases hr : c.remedyTaken <;>
    simp [keeperException, hk, hs, hr]

/--
Representative universal theorem for Article 893.

The disclosure duty, omission, item exemption and custodian
claim have separate conditions.
-/
theorem art893_rules (c : Case) :
    (noticeDuty c ↔
      (c.delivered = true ∧
        (c.hasDefect = true ∨
          c.needsSpecialMeasures = true))) ∧
    (omission c ↔
      (c.delivered = true ∧
        ((c.hasDefect = true ∧
          c.defectDisclosed = false) ∨
         (c.needsSpecialMeasures = true ∧
          c.specialMeasuresDisclosed = false)))) ∧
    (itemExemption c ↔
      (omission c ∧
        c.itemCause = true ∧
        0 < c.itemLossFen)) ∧
    (keeperClaim c ↔
      (omission c ∧
        c.keeperCause = true ∧
        0 < c.keeperLossFen ∧
        ((c.knows = false ∧ c.shouldKnow = false) ∨
          c.remedyTaken = true))) := by
  refine ⟨Iff.rfl, Iff.rfl, Iff.rfl, ?_⟩
  unfold keeperClaim
  rw [exception_clear_iff]

/-- An actionable omission implies an applicable notice duty. -/
theorem omission_requires_duty (c : Case)
    (h : omission c) : noticeDuty c := by
  rcases h with ⟨hd, hh⟩
  rcases hh with hdef | hspecial
  · exact ⟨hd, Or.inl hdef.1⟩
  · exact ⟨hd, Or.inr hspecial.1⟩

/--
Without an applicable omission, neither Article 893 damage
consequence is established.

No affirmative liability under Article 897 follows.
-/
theorem no_omission_effects (c : Case)
    (h : ¬ omission c) :
    ¬ itemExemption c ∧ ¬ keeperClaim c := by
  simp [itemExemption, keeperClaim, h]

/-- Each damage consequence requires its own causal finding. -/
theorem no_causal_effects (c : Case) :
    (c.itemCause = false → ¬ itemExemption c) ∧
    (c.keeperCause = false → ¬ keeperClaim c) := by
  constructor
  · intro h
    simp [itemExemption, h]
  · intro h
    simp [keeperClaim, h]

/--
Zero and negative loss amounts do not establish the
corresponding positive-loss consequence.
-/
theorem nonpositive_losses (c : Case) :
    (c.itemLossFen ≤ 0 → ¬ itemExemption c) ∧
    (c.keeperLossFen ≤ 0 → ¬ keeperClaim c) := by
  constructor
  · intro h
    have hn : ¬ 0 < c.itemLossFen := by omega
    simp [itemExemption, hn]
  · intro h
    have hn : ¬ 0 < c.keeperLossFen := by omega
    simp [keeperClaim, hn]

/--
Changing only one causal finding cannot change the
other damage branch.
-/
theorem independent_causal_updates
    (c : Case) (b : Bool) :
    (keeperClaim { c with itemCause := b } ↔
      keeperClaim c) ∧
    (itemExemption { c with keeperCause := b } ↔
      itemExemption c) := by
  exact ⟨Iff.rfl, Iff.rfl⟩

/--
The knowledge/remedy exception expressly governing the
custodian's own loss is not imported into the item branch.
-/
theorem item_exemption_knowledge_independent
    (c : Case) (k s r : Bool) :
    itemExemption
      { c with
        knows := k
        shouldKnow := s
        remedyTaken := r } ↔
      itemExemption c := by
  exact Iff.rfl

/--
With omission, causation and positive custodian loss
established, the knowledge/remedy combination determines
whether the specific Article 893 exception applies.

The item branch retains its own independent causal and
positive-loss conditions.
-/
theorem knowledge_cross (c : Case)
    (ho : omission c)
    (hc : c.keeperCause = true)
    (hp : 0 < c.keeperLossFen) :
    (keeperClaim c ↔
      ((c.knows = false ∧ c.shouldKnow = false) ∨
        c.remedyTaken = true)) ∧
    (itemExemption c ↔
      (c.itemCause = true ∧ 0 < c.itemLossFen)) := by
  simp [keeperClaim, itemExemption,
    ho, hc, hp, exception_clear_iff]

/-- Non-vacuous baseline for boundary witnesses. -/
@[legal_auxiliary "非空与边界见证基准案情夹具"]
def sample : Case where
  delivered := true
  hasDefect := true
  needsSpecialMeasures := false
  defectDisclosed := false
  specialMeasuresDisclosed := false
  itemCause := true
  keeperCause := true
  knows := false
  shouldKnow := false
  remedyTaken := false
  itemLossFen := 100
  keeperLossFen := 100

/--
Concrete witnesses for delivery, alternative notice
triggers, partial disclosure and complete disclosure.
-/
theorem notice_witnesses :
    noticeDuty sample ∧
    omission sample ∧
    ¬ noticeDuty { sample with delivered := false } ∧
    ¬ noticeDuty { sample with hasDefect := false } ∧
    (noticeDuty { sample with defectDisclosed := true } ∧
      ¬ omission { sample with defectDisclosed := true }) ∧
    omission
      { sample with
        hasDefect := false
        needsSpecialMeasures := true } ∧
    omission
      { sample with
        needsSpecialMeasures := true
        defectDisclosed := true } ∧
    ¬ omission
      { sample with
        needsSpecialMeasures := true
        defectDisclosed := true
        specialMeasuresDisclosed := true } := by
  simp [sample, noticeDuty, omission]

/--
Non-vacuous amount and causation witnesses.

For each loss branch, -1, 0 and +1 fen test the exact
positive-loss boundary. Changing one causal finding leaves
the other consequence available.
-/
theorem loss_witnesses :
    itemExemption sample ∧
    keeperClaim sample ∧
    ¬ itemExemption { sample with itemLossFen := -1 } ∧
    ¬ itemExemption { sample with itemLossFen := 0 } ∧
    itemExemption { sample with itemLossFen := 1 } ∧
    ¬ keeperClaim { sample with keeperLossFen := -1 } ∧
    ¬ keeperClaim { sample with keeperLossFen := 0 } ∧
    keeperClaim { sample with keeperLossFen := 1 } ∧
    (¬ itemExemption { sample with itemCause := false } ∧
      keeperClaim { sample with itemCause := false }) ∧
    (itemExemption { sample with keeperCause := false } ∧
      ¬ keeperClaim { sample with keeperCause := false }) := by
  simp [sample, itemExemption, keeperClaim,
    omission, keeperException] <;> decide

/--
Crossed counterexamples for actual knowledge, constructive
knowledge and remedial measures.

Neither knowledge alone nor failure to remedy alone is a
sufficient statutory exception.
-/
theorem knowledge_witnesses :
    keeperClaim sample ∧
    ¬ keeperClaim { sample with knows := true } ∧
    ¬ keeperClaim { sample with shouldKnow := true } ∧
    ¬ keeperClaim
      { sample with knows := true, shouldKnow := true } ∧
    keeperClaim { sample with remedyTaken := true } ∧
    keeperClaim
      { sample with knows := true, remedyTaken := true } ∧
    keeperClaim
      { sample with
        shouldKnow := true
        remedyTaken := true } ∧
    itemExemption { sample with knows := true } ∧
    itemExemption { sample with shouldKnow := true } := by
  simp [sample, itemExemption, keeperClaim,
    omission, keeperException] <;> decide

/-! ## NormVerify 类型化法条锚定与投影 -/

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive CustodyNoticeNormClause where
  | art893DisclosureCond
  | art893DisclosureDuty
  | art893ExemptionCond
  | art893ExemptionRule
  | art893LiabilityCondExc
  | art893LiabilityDuty
  deriving DecidableEq, Repr

@[legal_model]
def art893DisclosureRuleModel :
    LegalModel ((Case → Prop) × (Case → Prop)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 893, "1"⟩,
      "寄存人交付的保管物有瑕疵或者根据保管物的性质需要采取特殊保管措施的，寄存人应当将有关情况告知保管人。"⟩
    "第893条第1句规定保管物有瑕疵或者需采取特殊保管措施时寄存人的告知义务。"
    "对应本模块 noticeDuty 与 omission。"
    (noticeDuty, omission)

@[legal_model]
def art893ExemptionRuleModel : LegalModel (Case → Prop) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 893, "1"⟩,
      "寄存人未告知，致使保管物受损失的，保管人不承担赔偿责任；"⟩
    "第893条第2句前半段规定寄存人未告知致使保管物受损失时保管人不承担赔偿责任。"
    "对应本模块 itemExemption。"
    itemExemption

@[legal_model]
def art893LiabilityRuleModel :
    LegalModel ((Case → Prop) × (Case → Prop)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 893, "1"⟩,
      "保管人因此受损失的，除保管人知道或者应当知道且未采取补救措施外，寄存人应当承担赔偿责任。"⟩
    "第893条第2句后半段规定保管人因未告知受损失时寄存人的赔偿责任及例外。"
    "对应本模块 keeperException 与 keeperClaim。"
    (keeperException, keeperClaim)

@[legal_model]
def art893DisclosureClauses : LegalModel (List CustodyNoticeNormClause) :=
  art893DisclosureRuleModel.withExpected [.art893DisclosureCond, .art893DisclosureDuty]
    "第893条寄存人瑕疵及特殊保管措施告知义务条款。"
    "对应全国库第893条第1款第1条义务记录。"

@[legal_model]
def art893DisclosureMapping : EnumerationMapping art893DisclosureClauses :=
  art893DisclosureClauses.mapAtoms
    [("寄存人交付的保管物有瑕疵或者根据保管物的性质需要采取特殊保管措施的", .art893DisclosureCond),
     ("寄存人应当将有关情况告知保管人", .art893DisclosureDuty)]

@[norm_projection]
def art893DisclosureProjection : EnumerationProjection art893DisclosureClauses :=
  art893DisclosureMapping.statement .duty "寄存人"
    (prerequisites := ["保管物有瑕疵", "根据保管物的性质需要采取特殊保管措施"])
    (decode := fun text => do
      let core ← art893DisclosureMapping.decodeWrapped "寄存人应当" "" text
      let cond ← art893DisclosureMapping.decode "寄存人交付的保管物有瑕疵或者根据保管物的性质需要采取特殊保管措施的"
      return cond ++ core)
    (variants := [(fun t => t.replace "告知保管人" "隐瞒不告知保管人", none)])
    (wrongActors := ["保管人"])

@[legal_model]
def art893ExemptionClauses : LegalModel (List CustodyNoticeNormClause) :=
  art893ExemptionRuleModel.withExpected [.art893ExemptionCond, .art893ExemptionRule]
    "第893条未告知致保管物受损时保管人免责条款。"
    "对应全国库第893条第1款第2条免责记录。"

@[legal_model]
def art893ExemptionMapping : EnumerationMapping art893ExemptionClauses :=
  art893ExemptionClauses.mapAtoms
    [("寄存人未告知，致使保管物受损失的", .art893ExemptionCond),
     ("保管人不承担赔偿责任", .art893ExemptionRule)]

@[norm_projection]
def art893ExemptionProjection : EnumerationProjection art893ExemptionClauses :=
  art893ExemptionMapping.statement .exemption "保管人"
    (prerequisites := ["寄存人未告知", "致使保管物受损失"])
    (decode := fun text => do
      let core ← art893ExemptionMapping.decodeWrapped "保管人" "" text
      let cond ← art893ExemptionMapping.decode "寄存人未告知，致使保管物受损失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "不承担赔偿责任" "承担全部赔偿责任", none)])
    (wrongActors := ["寄存人"])

@[legal_model]
def art893LiabilityClauses : LegalModel (List CustodyNoticeNormClause) :=
  art893LiabilityRuleModel.withExpected [.art893LiabilityCondExc, .art893LiabilityDuty]
    "第893条未告知致保管人受损时寄存人赔偿责任及例外条款。"
    "对应全国库第893条第1款第3条义务记录。"

@[legal_model]
def art893LiabilityMapping : EnumerationMapping art893LiabilityClauses :=
  art893LiabilityClauses.mapAtoms
    [("保管人因此受损失的，除保管人知道或者应当知道且未采取补救措施外", .art893LiabilityCondExc),
     ("寄存人应当承担赔偿责任", .art893LiabilityDuty)]

@[norm_projection]
def art893LiabilityProjection : EnumerationProjection art893LiabilityClauses :=
  art893LiabilityMapping.statement .duty "寄存人"
    (prerequisites := ["保管人因此受损失", "保管人不知道且不应当知道或已采取补救措施"])
    (exceptions := ["保管人知道或者应当知道且未采取补救措施"])
    (decode := fun text => do
      let core ← art893LiabilityMapping.decodeWrapped "寄存人应当" "" text
      let cond ← art893LiabilityMapping.decode "保管人因此受损失的，除保管人知道或者应当知道且未采取补救措施外"
      return cond ++ core)
    (variants := [(fun t => t.replace "承担赔偿责任" "免于承担赔偿责任", none)])
    (wrongActors := ["保管人"])

end CnLaw.Semantics.CustodyNotice
