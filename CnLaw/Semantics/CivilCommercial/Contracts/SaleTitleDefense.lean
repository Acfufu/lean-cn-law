import Std
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# SaleTitleDefense

PRC Civil Code, Articles 612–614.
Adopted 2020-05-28; effective 2021-01-01.

Official source:
https://www.court.gov.cn/zixun/xiangqing/233181.html

Amounts are exact integer fen.
Legal and evidentiary assessments are external factual inputs.

Article 612's title-warranty duty, Article 613's exemption,
and Article 614's payment suspension are kept distinct.

The relationship between Articles 613 and 614 is retained
as an unverified interpretive comparison.
-/

namespace CnLaw.Semantics.SaleTitleDefense

open CnLaw.Interpretation

/-- Facts concerning the relevant third-party right in a sale. -/
@[legal_model]
structure TitleFacts where
  statutoryException : Bool
  knewAtContract : Bool
  shouldKnowAtContract : Bool
  delivered : Bool
  thirdPartyRightAtDelivery : Bool
  learnedLater : Bool
  deriving DecidableEq, Repr

/-- Article 612, before applying Article 613. -/
@[legal_model]
def defaultTitleDuty (f : TitleFacts) : Prop :=
  f.statutoryException = false

/-- Article 613: actual or constructive knowledge at contracting. -/
@[legal_model]
def knowledgeExemption (f : TitleFacts) : Prop :=
  f.knewAtContract = true ∨
  f.shouldKnowAtContract = true

/-- Combined statutory title-warranty duty. -/
@[legal_model]
def titleDuty (f : TitleFacts) : Prop :=
  defaultTitleDuty f ∧ ¬ knowledgeExemption f

/-- Breach of this particular duty at delivery.

This is not a determination of contract validity,
damages, termination, or proprietary consequences.
-/
@[legal_model]
def titleBreach (f : TitleFacts) : Prop :=
  titleDuty f ∧
  f.delivered = true ∧
  f.thirdPartyRightAtDelivery = true

/-- Article 612: delivery breach with both Article 613
knowledge grounds absent. -/
theorem art612_delivery_breach
    (f : TitleFacts)
    (hk : f.knewAtContract = false)
    (hs : f.shouldKnowAtContract = false) :
    titleBreach f ↔
      f.statutoryException = false ∧
      f.delivered = true ∧
      f.thirdPartyRightAtDelivery = true := by
  simp [titleBreach, titleDuty, defaultTitleDuty,
    knowledgeExemption, hk, hs]

/-- Changing only the statutory exception changes the duty
when neither knowledge exemption applies. -/
theorem statutory_exception_flip
    (f : TitleFacts)
    (hk : f.knewAtContract = false)
    (hs : f.shouldKnowAtContract = false) :
    titleDuty { f with statutoryException := false } ∧
    ¬ titleDuty { f with statutoryException := true } := by
  simp [titleDuty, defaultTitleDuty,
    knowledgeExemption, hk, hs]

/-- Article 613: either knowledge ground suffices,
independently of the other. -/
theorem art613_knowledge_iff
    (f : TitleFacts)
    (he : f.statutoryException = false) :
    ¬ titleDuty f ↔
      (f.knewAtContract = true ∨
       f.shouldKnowAtContract = true) := by
  cases hk : f.knewAtContract <;>
    cases hs : f.shouldKnowAtContract <;>
    simp [titleDuty, defaultTitleDuty,
      knowledgeExemption, he, hk, hs]

/-- Actual knowledge alone changes the combined duty. -/
theorem actual_knowledge_flip
    (f : TitleFacts)
    (he : f.statutoryException = false)
    (hs : f.shouldKnowAtContract = false) :
    titleDuty { f with knewAtContract := false } ∧
    ¬ titleDuty { f with knewAtContract := true } := by
  simp [titleDuty, defaultTitleDuty,
    knowledgeExemption, he, hs]

/-- Constructive knowledge alone changes the combined duty. -/
theorem constructive_knowledge_flip
    (f : TitleFacts)
    (he : f.statutoryException = false)
    (hk : f.knewAtContract = false) :
    titleDuty { f with shouldKnowAtContract := false } ∧
    ¬ titleDuty { f with shouldKnowAtContract := true } := by
  simp [titleDuty, defaultTitleDuty,
    knowledgeExemption, he, hk]

/-- Later awareness cannot replace knowledge at contracting. -/
theorem later_knowledge_irrelevant
    (f : TitleFacts) :
    titleDuty { f with learnedLater := false } ↔
    titleDuty { f with learnedLater := true } := by
  rfl

/-- An existing duty does not itself establish a delivery breach. -/
theorem no_breach_without_delivery_or_right
    (f : TitleFacts)
    (h : f.delivered = false ∨
         f.thirdPartyRightAtDelivery = false) :
    ¬ titleBreach f := by
  intro hb
  rcases hb with ⟨_, hd, hr⟩
  rcases h with h | h
  · simp [h] at hd
  · simp [h] at hr

/-- Article 614 payment facts.

exactEvidence means legally sufficient evidence of
the relevant third-party right, not mere suspicion.

appropriateSecurity means the seller has actually
provided legally appropriate security.

dueFen is the currently payable, unpaid amount.
correspondingFen is the externally assessed corresponding
price exposure, before intersection with dueFen.
requestedFen is the proposed suspended payment.
-/
@[legal_model]
structure SuspensionFacts where
  title : TitleFacts
  exactEvidence : Bool
  appropriateSecurity : Bool
  dueFen : Int
  correspondingFen : Int
  requestedFen : Int
  deriving DecidableEq, Repr

/-- The textual Article 614 branch.

No automatic incorporation of Article 613's exemption
is made in this branch.
-/
@[legal_model]
def art614Literal (s : SuspensionFacts) : Prop :=
  s.exactEvidence = true ∧
  s.appropriateSecurity = false ∧
  0 < s.requestedFen ∧
  s.requestedFen ≤ s.correspondingFen ∧
  s.requestedFen ≤ s.dueFen

/-- Arithmetic intersection of the two price limits.

A nonpositive cap admits no positive suspension.
It is not a judicial valuation formula.
-/
@[legal_model]
def suspensionCap (s : SuspensionFacts) : Int :=
  if s.correspondingFen ≤ s.dueFen then
    s.correspondingFen
  else
    s.dueFen

/-- Article 614: exact equivalence with the smaller
of the two externally determined monetary limits. -/
theorem art614_iff_cap (s : SuspensionFacts) :
    art614Literal s ↔
      s.exactEvidence = true ∧
      s.appropriateSecurity = false ∧
      0 < s.requestedFen ∧
      s.requestedFen ≤ suspensionCap s := by
  have hb :
      s.requestedFen ≤ suspensionCap s ↔
        s.requestedFen ≤ s.correspondingFen ∧
        s.requestedFen ≤ s.dueFen := by
    unfold suspensionCap
    split <;> omega
  simp only [art614Literal, hb]

/-- Changing only appropriate security removes
the Article 614 textual payment defense. -/
theorem appropriate_security_flip
    (s : SuspensionFacts)
    (he : s.exactEvidence = true)
    (hp : 0 < s.requestedFen)
    (hc : s.requestedFen ≤ s.correspondingFen)
    (hd : s.requestedFen ≤ s.dueFen) :
    art614Literal
      { s with appropriateSecurity := false } ∧
    ¬ art614Literal
      { s with appropriateSecurity := true } := by
  simp [art614Literal, he, hp, hc, hd]

/-- Changing only evidentiary sufficiency changes
the textual defense when appropriate security is absent. -/
theorem exact_evidence_flip
    (s : SuspensionFacts)
    (hg : s.appropriateSecurity = false)
    (hp : 0 < s.requestedFen)
    (hc : s.requestedFen ≤ s.correspondingFen)
    (hd : s.requestedFen ≤ s.dueFen) :
    art614Literal { s with exactEvidence := true } ∧
    ¬ art614Literal { s with exactEvidence := false } := by
  simp [art614Literal, hg, hp, hc, hd]

/-- Corresponding-price boundary: one fen below,
exact equality, and one fen above.

When the boundary is one fen, its predecessor is zero
and therefore not a positive suspension.
-/
theorem corresponding_price_boundary
    (s : SuspensionFacts)
    (he : s.exactEvidence = true)
    (hg : s.appropriateSecurity = false)
    (hc : 0 < s.correspondingFen)
    (hd : s.correspondingFen ≤ s.dueFen) :
    (art614Literal
      { s with requestedFen := s.correspondingFen - 1 }
      ↔ 1 < s.correspondingFen) ∧
    art614Literal
      { s with requestedFen := s.correspondingFen } ∧
    ¬ art614Literal
      { s with requestedFen := s.correspondingFen + 1 } := by
  simp [art614Literal, he, hg] <;> omega

/-- Currently payable price boundary, including the
one-fen and zero-predecessor cases. -/
theorem due_price_boundary
    (s : SuspensionFacts)
    (he : s.exactEvidence = true)
    (hg : s.appropriateSecurity = false)
    (hd : 0 < s.dueFen)
    (hc : s.dueFen ≤ s.correspondingFen) :
    (art614Literal
      { s with requestedFen := s.dueFen - 1 }
      ↔ 1 < s.dueFen) ∧
    art614Literal
      { s with requestedFen := s.dueFen } ∧
    ¬ art614Literal
      { s with requestedFen := s.dueFen + 1 } := by
  simp [art614Literal, he, hg] <;> omega

/-- No positive suspension is admitted by nonpositive
price limits or a nonpositive requested amount. -/
theorem no_suspend_nonpositive
    (s : SuspensionFacts)
    (h : s.dueFen ≤ 0 ∨
         s.correspondingFen ≤ 0 ∨
         s.requestedFen ≤ 0) :
    ¬ art614Literal s := by
  intro hs
  rcases hs with ⟨_, _, hp, hc, hd⟩
  rcases h with h | h | h <;> omega

/-- Neither missing evidence nor appropriate security
can be cured by changing the requested amount alone. -/
theorem no_amount_cures_failed_gate
    (s : SuspensionFacts)
    (h : s.exactEvidence = false ∨
         s.appropriateSecurity = true)
    (amount : Int) :
    ¬ art614Literal { s with requestedFen := amount } := by
  rcases h with h | h <;>
    simp [art614Literal, h]

/-!
## Unverified interpretive comparison

The statute does not expressly resolve in Article 614
whether Article 612/613 duty exclusions also exclude
the payment defense.

Neither comparison candidate below is represented as
an authoritative or currently accepted interpretation.
-/

/-- Hypothesis linking the defense to the combined title duty. -/
@[legal_model]
def dutyLinkedSuspension (s : SuspensionFacts) : Prop :=
  art614Literal s ∧ titleDuty s.title

/-- Shared comparison domain; not an extra statutory condition. -/
@[legal_model]
def reviewDomain (s : SuspensionFacts) : Prop :=
  0 ≤ s.dueFen ∧
  0 ≤ s.correspondingFen ∧
  0 < s.requestedFen

@[legal_model]
def literalCandidate : Candidate SuspensionFacts where
  id := "sale-title-defense-literal-unverified"
  provisionId := "cn_03_001:614"
  methods := [.literal]
  basis := {
    kind := .counterfactualOrDraft
    sourceTitle := "Unverified Article 614 textual comparison"
    scopeNote := "Analytical hypothesis, not an authority."
  }
  status := .unverified
  applies := reviewDomain
  holds := art614Literal

@[legal_model]
def dutyLinkedCandidate : Candidate SuspensionFacts where
  id := "sale-title-defense-duty-linked-unverified"
  provisionId := "cn_03_001:614"
  methods := [.systematic]
  basis := {
    kind := .counterfactualOrDraft
    sourceTitle := "Unverified Articles 612–614 linked comparison"
    scopeNote := "Analytical hypothesis, not an authority."
  }
  status := .unverified
  applies := reviewDomain
  holds := dutyLinkedSuspension

@[legal_auxiliary "第612—614条对比核验的固定基准测试样本，不构成额外法律判断"]
private def reviewBase : SuspensionFacts where
  title := {
    statutoryException := false
    knewAtContract := false
    shouldKnowAtContract := false
    delivered := true
    thirdPartyRightAtDelivery := true
    learnedLater := false
  }
  exactEvidence := true
  appropriateSecurity := false
  dueFen := 500
  correspondingFen := 300
  requestedFen := 200

@[legal_auxiliary "第613条订约时明知反例的固定测试样本，不构成额外法律判断"]
private def knowledgeWitness : SuspensionFacts :=
  { reviewBase with
    title := { reviewBase.title with knewAtContract := true } }

@[legal_auxiliary "第612条法律另有规定例外反例的固定测试样本，不构成额外法律判断"]
private def statutoryWitness : SuspensionFacts :=
  { reviewBase with
    title := { reviewBase.title with statutoryException := true } }

/-- A concrete ordinary case establishes nonvacuity. -/
theorem ordinary_case_nonvacuous :
    titleDuty reviewBase.title ∧
    titleBreach reviewBase.title ∧
    art614Literal reviewBase := by
  simp [reviewBase, titleDuty, defaultTitleDuty,
    knowledgeExemption, titleBreach, art614Literal]

/-- The candidate hypotheses agree in an ordinary case
and differ after changing only actual knowledge. -/
theorem knowledge_only_interpretive_flip :
    literalCandidate.holds reviewBase ∧
    dutyLinkedCandidate.holds reviewBase ∧
    literalCandidate.holds knowledgeWitness ∧
    ¬ dutyLinkedCandidate.holds knowledgeWitness := by
  simp [literalCandidate, dutyLinkedCandidate,
    dutyLinkedSuspension, knowledgeWitness, reviewBase,
    art614Literal, titleDuty, defaultTitleDuty,
    knowledgeExemption]

/-- Common-domain disagreement when contracting knowledge
excludes the title duty. -/
theorem knowledge_interpretive_disagreement :
    DisagreeOn reviewDomain
      literalCandidate.holds dutyLinkedCandidate.holds := by
  refine ⟨knowledgeWitness, ?_, Or.inl ⟨?_, ?_⟩⟩
  · simp [reviewDomain, knowledgeWitness, reviewBase]
  · simp [literalCandidate, art614Literal,
      knowledgeWitness, reviewBase]
  · simp [dutyLinkedCandidate, dutyLinkedSuspension,
      titleDuty, defaultTitleDuty, knowledgeExemption,
      knowledgeWitness, reviewBase]

/-- A statutory duty exception also distinguishes
the two comparison hypotheses. -/
theorem statutory_interpretive_disagreement :
    DisagreeOn reviewDomain
      literalCandidate.holds dutyLinkedCandidate.holds := by
  refine ⟨statutoryWitness, ?_, Or.inl ⟨?_, ?_⟩⟩
  · simp [reviewDomain, statutoryWitness, reviewBase]
  · simp [literalCandidate, art614Literal,
      statutoryWitness, reviewBase]
  · simp [dutyLinkedCandidate, dutyLinkedSuspension,
      titleDuty, defaultTitleDuty, knowledgeExemption,
      statutoryWitness, reviewBase]

/-- Neither hypothesis enters the current rule set. -/
theorem candidates_not_current :
    literalCandidate.isCurrent = false ∧
    dutyLinkedCandidate.isCurrent = false := by
  exact ⟨rfl, rfl⟩

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 612、613、614 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def titleWarrantyBinding :
    LegalModel ((TitleFacts → Prop) × (TitleFacts → Prop) × (TitleFacts → Prop) × (TitleFacts → Prop)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 612, "1"⟩,
      "出卖人就交付的标的物，负有保证第三人对该标的物不享有任何权利的义务，但是法律另有规定的除外。"⟩
    "第612条确立出卖人权利瑕疵担保义务及法律另有规定的例外，第613条规定买受人订约时明知或应知时的免责。"
    "仅刻画权利瑕疵担保义务及其免责边界，不裁断合同效力、解除或赔偿数额。"
    (defaultTitleDuty, knowledgeExemption, titleDuty, titleBreach)
    (methods := [.literal, .systematic])
    (supporting := [
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 613, "1"⟩,
        "买受人订立合同时知道或者应当知道第三人对买卖的标的物享有权利的，出卖人不承担前条规定的义务。"⟩ "第613条买受人订约时知道或应当知道的免责条件。"])
    (externalFacts := ["法律另有规定、订立合同时买受人知情状态、交付与第三人权利存在事实。"])

@[legal_model] def paymentSuspensionBinding :
    LegalModel ((SuspensionFacts → Prop) × (SuspensionFacts → Int) × (SuspensionFacts → Prop) ×
      (SuspensionFacts → Prop) × Candidate SuspensionFacts × Candidate SuspensionFacts) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 614, "1"⟩,
      "买受人有确切证据证明第三人对标的物享有权利的，可以中止支付相应的价款，但是出卖人提供适当担保的除外。"⟩
    "第614条规定买受人有确切证据证明第三人享有权利时可中止支付相应价款，出卖人提供适当担保除外；并列保留与第612/613条衔接的待复核候选解释。"
    "两个对比候选均处于未确认状态，不替代权威司法解释。"
    (art614Literal, suspensionCap, dutyLinkedSuspension, reviewDomain, literalCandidate, dutyLinkedCandidate)
    (methods := [.literal, .systematic])
    (externalFacts := ["确切证据、适当担保及相应价款数额。"])

/-- 《民法典》第 612、613、614 条（出卖人权利瑕疵担保、知情免责与中止支付价款）规范要素。 -/
@[legal_model, legal_non_action]
inductive SaleTitleNormClause where
  | art612SellerActor
  | art612DeliveredGoodsCond
  | art612WarrantyDuty
  | art612StatutoryException
  | art613BuyerKnowledgeCond
  | art613SellerExempt
  | art614BuyerExactEvidenceCond
  | art614SuspendPaymentPermission
  | art614AppropriateSecurityException
  deriving DecidableEq, Repr

@[legal_model] def art612Clauses : LegalModel (List SaleTitleNormClause) :=
  titleWarrantyBinding.withExpected
    [.art612SellerActor, .art612DeliveredGoodsCond, .art612WarrantyDuty, .art612StatutoryException]
    "第612条规定出卖人就交付的标的物负有权利瑕疵担保义务，法律另有规定除外。"
    "对应全国库第612条第1款义务记录。"

@[legal_model] def art612Mapping : EnumerationMapping art612Clauses :=
  art612Clauses.mapAtoms
    [("出卖人", .art612SellerActor),
     ("就交付的标的物", .art612DeliveredGoodsCond),
     ("负有保证第三人对该标的物不享有任何权利的义务", .art612WarrantyDuty),
     ("但是法律另有规定的除外", .art612StatutoryException)]

@[norm_projection] def art612Projection : EnumerationProjection art612Clauses :=
  art612Mapping.statement .duty "出卖人"
    (prerequisites := ["就交付的标的物"])
    (exceptions := ["法律另有规定"])
    (decode := fun text => do
      let core ← art612Mapping.decodeWrapped "负有" "的义务" text
      let actor ← art612Mapping.decode "出卖人"
      let cond ← art612Mapping.decode "就交付的标的物"
      let exc ← art612Mapping.decode "但是法律另有规定的除外"
      return actor ++ cond ++ core ++ exc)
    (variants := [(fun t => t.replace "任何权利" "所有权", none)])
    (wrongActors := ["买受人"])

@[legal_model] def art613Clauses : LegalModel (List SaleTitleNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 613, "1"⟩,
      "买受人订立合同时知道或者应当知道第三人对买卖的标的物享有权利的，出卖人不承担前条规定的义务。"⟩
    "第613条规定买受人订约时知道或应当知道第三人享有权利时出卖人免除权利瑕疵担保义务。"
    "对应全国库第613条第1款免责记录。"
    [.art613BuyerKnowledgeCond, .art613SellerExempt]

@[legal_model] def art613Mapping : EnumerationMapping art613Clauses :=
  art613Clauses.mapAtoms
    [("买受人订立合同时知道或者应当知道第三人对买卖的标的物享有权利的", .art613BuyerKnowledgeCond),
     ("出卖人不承担前条规定的义务", .art613SellerExempt)]

@[norm_projection] def art613Projection : EnumerationProjection art613Clauses :=
  art613Mapping.statement .exemption "出卖人"
    (prerequisites := ["买受人订立合同时知道或者应当知道第三人对买卖的标的物享有权利"])
    (proceduralTiming := some "订立合同时")
    (decode := fun text => do
      let core ← art613Mapping.decodeWrapped "出卖人" "" text
      let cond ← art613Mapping.decode "买受人订立合同时知道或者应当知道第三人对买卖的标的物享有权利的"
      return cond ++ core)
    (variants := [(fun t => t.replace "不承担" "加重承担", none)])
    (wrongActors := ["买受人"])

@[legal_model] def art614Clauses : LegalModel (List SaleTitleNormClause) :=
  paymentSuspensionBinding.withExpected
    [.art614BuyerExactEvidenceCond, .art614SuspendPaymentPermission, .art614AppropriateSecurityException]
    "第614条规定买受人有确切证据证明第三人享有权利时可中止支付相应价款，出卖人提供适当担保除外。"
    "对应全国库第614条第1款许可记录。"

@[legal_model] def art614Mapping : EnumerationMapping art614Clauses :=
  art614Clauses.mapAtoms
    [("买受人有确切证据证明第三人对标的物享有权利的", .art614BuyerExactEvidenceCond),
     ("可以中止支付相应的价款", .art614SuspendPaymentPermission),
     ("但是出卖人提供适当担保的除外", .art614AppropriateSecurityException)]

@[norm_projection] def art614Projection : EnumerationProjection art614Clauses :=
  art614Mapping.statement .permission "买受人"
    (prerequisites := ["买受人有确切证据证明第三人对标的物享有权利"])
    (exceptions := ["出卖人提供适当担保"])
    (decode := fun text => do
      let core ← art614Mapping.decode text
      let cond ← art614Mapping.decode "买受人有确切证据证明第三人对标的物享有权利的"
      let exc ← art614Mapping.decode "但是出卖人提供适当担保的除外"
      return cond ++ core ++ exc)
    (variants := [(fun t => t.replace "相应的价款" "全部合同违约金", none)])
    (wrongActors := ["出卖人"])

end CnLaw.Semantics.SaleTitleDefense
