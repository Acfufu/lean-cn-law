import Std
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Sample sale: Civil Code Articles 635–636

Sources:
* PRC Civil Code, adopted 2020-05-28, effective 2021-01-01,
  Articles 635–636.
  https://www.court.gov.cn/zixun/xiangqing/233181.html
* SPC Interpretation on Sales Contract Disputes,
  revised 2020-12-23, effective 2021-01-01,
  Articles 24 and 29.
  https://cicc.court.gov.cn/html/1/380/385/12840.html

Sealing, ordinary sample-based quality conformity,
the statutory ordinary-quality requirement, selection
of conflicting quality references, and the warranty
defence are separate legal questions.

All factual inputs represent established findings.
Unknown evidence must not be encoded as negative findings.
No monetary or temporal calculation is involved.
-/

namespace CnLaw.Semantics.SampleSale

/-- Established facts within the sample-sale context. -/
@[legal_model]
structure Facts where
  sampleSale : Bool := false
  sealed : Bool := false
  delivered : Bool := false
  sampleMatches : Bool := false
  /-- None: no quality description.
      Some b: established conformity with a description.
      None does not mean missing evidence. -/
  descriptionMatch : Option Bool := none
  hiddenDefect : Bool := false
  buyerKnowsHidden : Bool := false
  buyerShouldKnowHidden : Bool := false
  usualStandard : Bool := false
  deriving DecidableEq, Repr

/-- Article 635: the parties must preserve the sample. -/
@[legal_model]
def sealDue (f : Facts) : Bool :=
  f.sampleSale

/-- Assessment of the sealing obligation. -/
@[legal_model]
def sealBreach (f : Facts) : Bool :=
  f.sampleSale && !f.sealed

/-- Description conformity is conditional on its presence. -/
@[legal_model]
def descriptionOK : Option Bool → Bool
  | none => true
  | some b => b

/-- Article 635 ordinary conformity test.
    This is not a final adjudication where Article 29
    of the SPC interpretation selects a conflicting
    contractual reference. -/
@[legal_model]
def rawQualityBreach (f : Facts) : Bool :=
  f.sampleSale && f.delivered &&
    (!f.sampleMatches || !descriptionOK f.descriptionMatch)

/-- Article 636 literal quality-duty layer.
    Constructive knowledge is not substituted for
    actual knowledge in this predicate. -/
@[legal_model]
def art636StandardDue (f : Facts) : Bool :=
  f.sampleSale && f.hiddenDefect && !f.buyerKnowsHidden

/-- Failure to satisfy the additional ordinary standard
    upon delivery. -/
@[legal_model]
def art636QualityBreach (f : Facts) : Bool :=
  art636StandardDue f && f.delivered && !f.usualStandard

/-- Complete ordinary Article 635 assessment. -/
theorem art635_requirements (f : Facts) :
    (sealDue f = true ↔ f.sampleSale = true) ∧
    (sealBreach f = true ↔
      f.sampleSale = true ∧ f.sealed = false) ∧
    (rawQualityBreach f = true ↔
      f.sampleSale = true ∧ f.delivered = true ∧
        (f.sampleMatches = false ∨
          descriptionOK f.descriptionMatch = false)) := by
  cases hs : f.sampleSale <;>
    cases hz : f.sealed <;>
    cases hd : f.delivered <;>
    cases hm : f.sampleMatches <;>
    cases hq : descriptionOK f.descriptionMatch <;>
    simp [sealDue, sealBreach, rawQualityBreach,
      hs, hz, hd, hm, hq]

/-- Absence of a description is not itself a breach. -/
theorem art635_no_description (f : Facts)
    (hs : f.sampleSale = true)
    (hd : f.delivered = true)
    (hq : f.descriptionMatch = none) :
    rawQualityBreach f = !f.sampleMatches := by
  simp [rawQualityBreach, descriptionOK, hs, hd, hq]

/-- Matching the sample does not excuse a mismatch
    with an applicable quality description. -/
theorem art635_description_mismatch (f : Facts)
    (hs : f.sampleSale = true)
    (hd : f.delivered = true)
    (hm : f.sampleMatches = true)
    (hq : f.descriptionMatch = some false) :
    rawQualityBreach f = true := by
  simp [rawQualityBreach, descriptionOK, hs, hd, hm, hq]

/-- Matching the description does not by itself excuse
    a sample mismatch in the ordinary Article 635 test. -/
theorem art635_sample_mismatch (f : Facts)
    (hs : f.sampleSale = true)
    (hd : f.delivered = true)
    (hm : f.sampleMatches = false)
    (hq : f.descriptionMatch = some true) :
    rawQualityBreach f = true := by
  simp [rawQualityBreach, descriptionOK, hs, hd, hm, hq]

/-- Sealing and delivered-quality conformity are distinct. -/
theorem art635_sealing_independent (f : Facts) (b : Bool) :
    rawQualityBreach { f with sealed := b } =
      rawQualityBreach f ∧
    art636QualityBreach { f with sealed := b } =
      art636QualityBreach f :=
  ⟨rfl, rfl⟩

/-- No delivery yet: neither delivered-quality failure
    is established by these predicates.
    This does not decide non-delivery liability. -/
theorem no_delivery_no_quality_breach (f : Facts)
    (hd : f.delivered = false) :
    rawQualityBreach f = false ∧
    art636QualityBreach f = false := by
  simp [rawQualityBreach, art636QualityBreach, hd]

/-- Article 636: both the obligation and its failure
    upon delivery are characterized universally. -/
theorem art636_requirements (f : Facts) :
    (art636StandardDue f = true ↔
      f.sampleSale = true ∧ f.hiddenDefect = true ∧
        f.buyerKnowsHidden = false) ∧
    (art636QualityBreach f = true ↔
      f.sampleSale = true ∧ f.hiddenDefect = true ∧
        f.buyerKnowsHidden = false ∧
        f.delivered = true ∧ f.usualStandard = false) := by
  cases hs : f.sampleSale <;>
    cases hh : f.hiddenDefect <;>
    cases hk : f.buyerKnowsHidden <;>
    cases hd : f.delivered <;>
    cases hu : f.usualStandard <;>
    simp [art636StandardDue, art636QualityBreach,
      hs, hh, hk, hd, hu]

/-- Constructive knowledge alone does not change
    the literal Article 636 quality-duty assessment. -/
theorem art636_should_know_independent
    (f : Facts) (b : Bool) :
    art636StandardDue { f with buyerShouldKnowHidden := b } =
      art636StandardDue f ∧
    art636QualityBreach { f with buyerShouldKnowHidden := b } =
      art636QualityBreach f :=
  ⟨rfl, rfl⟩

/-- Actual knowledge excludes this additional duty only. -/
theorem art636_actual_knowledge (f : Facts)
    (hk : f.buyerKnowsHidden = true) :
    art636StandardDue f = false ∧
    art636QualityBreach f = false := by
  simp [art636StandardDue, art636QualityBreach, hk]

/-- Article 636 does not activate without a hidden defect. -/
theorem art636_no_hidden_defect (f : Facts)
    (hh : f.hiddenDefect = false) :
    art636StandardDue f = false ∧
    art636QualityBreach f = false := by
  simp [art636StandardDue, art636QualityBreach, hh]

/-- Compliance with the ordinary standard excludes
    the corresponding delivered-quality failure. -/
theorem art636_standard_met (f : Facts)
    (hu : f.usualStandard = true) :
    art636QualityBreach f = false := by
  simp [art636QualityBreach, hu]

/-- The special sample-sale rules do not extend
    automatically to ordinary sales. -/
theorem outside_sample_sale (f : Facts)
    (hs : f.sampleSale = false) :
    sealDue f = false ∧
    sealBreach f = false ∧
    rawQualityBreach f = false ∧
    art636StandardDue f = false ∧
    art636QualityBreach f = false := by
  simp [sealDue, sealBreach, rawQualityBreach,
    art636StandardDue, art636QualityBreach, hs]

/-- A non-vacuous witness: a faithfully reproduced
    sample has an undisclosed hidden defect and
    delivered goods fail the ordinary standard. -/
@[legal_auxiliary "第636条隐蔽瑕疵反例的固定测试样本，不构成额外法律判断"]
def hiddenDefectWitness : Facts :=
  { sampleSale := true
    sealed := true
    delivered := true
    sampleMatches := true
    descriptionMatch := none
    hiddenDefect := true
    buyerKnowsHidden := false
    buyerShouldKnowHidden := false
    usualStandard := false }

/-- Sample conformity does not imply Article 636
    conformity. -/
theorem art636_sample_match_not_enough :
    rawQualityBreach hiddenDefectWitness = false ∧
    art636StandardDue hiddenDefectWitness = true ∧
    art636QualityBreach hiddenDefectWitness = true :=
  ⟨rfl, rfl, rfl⟩

/-- The ordinary-standard boundary with every other
    fact fixed. -/
theorem art636_standard_boundary :
    art636QualityBreach
      { hiddenDefectWitness with usualStandard := true } =
        false ∧
    art636QualityBreach hiddenDefectWitness = true :=
  ⟨rfl, rfl⟩

/-- Actual and constructive knowledge have different
    effects in the literal Article 636 duty model. -/
theorem art636_knowledge_boundary :
    art636QualityBreach
      { hiddenDefectWitness with buyerKnowsHidden := true } =
        false ∧
    art636QualityBreach
      { hiddenDefectWitness with
        buyerShouldKnowHidden := true } = true :=
  ⟨rfl, rfl⟩

/-- Actual knowledge does not cure an independent
    Article 635 sample mismatch. -/
theorem known_defect_not_general_conformity :
    art636QualityBreach
      { hiddenDefectWitness with
        buyerKnowsHidden := true
        sampleMatches := false } = false ∧
    rawQualityBreach
      { hiddenDefectWitness with
        buyerKnowsHidden := true
        sampleMatches := false } = true :=
  ⟨rfl, rfl⟩

/-! ## SPC Sales Interpretation, Article 29 -/

/-- Findings concerning the preserved sample. -/
@[legal_auxiliary "买卖合同司法解释第29条封存样品状态证据载体，非民法典第635—636条明列类别"]
inductive SampleCondition where
  | unchanged
  | changed
  | disputedUnascertainable
  | otherUnresolved
  deriving DecidableEq, Repr

/-- Selection of the controlling contractual reference.
    Outside does not mean conformity.
    Unresolved does not mean automatic priority. -/
@[legal_auxiliary "买卖合同司法解释第29条质量基准冲突选定输出状态，非民法典第635—636条明列类别"]
inductive QualityBasis where
  | outside
  | sample
  | written
  | unresolved
  deriving DecidableEq, Repr

/-- The conflict between contractual sample quality and
    written description must be established independently
    of the delivered goods' conformity. -/
@[legal_model]
structure ConflictFacts where
  sampleSale : Bool := false
  sealed : Bool := false
  writtenConflict : Bool := false
  dispute : Bool := false
  noAgreement : Bool := false
  condition : SampleCondition := .otherUnresolved
  deriving DecidableEq, Repr

@[legal_model]
def inConflictScope (f : ConflictFacts) : Bool :=
  f.sampleSale && f.writtenConflict &&
    f.dispute && f.noAgreement

/-- Article 29 reference selection.
    Cases without preservation or sufficient findings
    are retained for further adjudication. -/
@[legal_model]
def conflictBasis (f : ConflictFacts) : QualityBasis :=
  if inConflictScope f then
    if f.sealed then
      match f.condition with
      | .unchanged => .sample
      | .changed => .written
      | .disputedUnascertainable => .written
      | .otherUnresolved => .unresolved
    else
      .unresolved
  else
    .outside

/-- All four preservation findings are distinguished. -/
theorem art29_basis_cases (f : ConflictFacts)
    (hs : f.sampleSale = true)
    (hz : f.sealed = true)
    (hc : f.writtenConflict = true)
    (hd : f.dispute = true)
    (hn : f.noAgreement = true) :
    conflictBasis { f with condition := .unchanged } =
      .sample ∧
    conflictBasis { f with condition := .changed } =
      .written ∧
    conflictBasis
      { f with condition := .disputedUnascertainable } =
        .written ∧
    conflictBasis
      { f with condition := .otherUnresolved } =
        .unresolved := by
  simp [conflictBasis, inConflictScope, hs, hz, hc, hd, hn]

/-- Article 29 does not automatically select a reference
    outside its specified dispute conditions. -/
theorem art29_outside_scope (f : ConflictFacts)
    (h : inConflictScope f = false) :
    conflictBasis f = .outside := by
  simp [conflictBasis, h]

/-- Failure to seal is not treated as an automatic
    evidentiary victory for either party. -/
theorem art29_unsealed_unresolved (f : ConflictFacts)
    (h : inConflictScope f = true)
    (hz : f.sealed = false) :
    conflictBasis f = .unresolved := by
  simp [conflictBasis, h, hz]

@[legal_auxiliary "买卖合同司法解释第29条冲突场景测试样本，不构成额外法律判断"]
def conflictWitness : ConflictFacts :=
  { sampleSale := true
    sealed := true
    writtenConflict := true
    dispute := true
    noAgreement := true
    condition := .unchanged }

/-- Changing preservation findings alone changes priority. -/
theorem art29_single_fact_boundary :
    conflictBasis conflictWitness = .sample ∧
    conflictBasis
      { conflictWitness with condition := .changed } =
        .written ∧
    conflictBasis
      { conflictWitness with condition :=
        .disputedUnascertainable } = .written ∧
    conflictBasis
      { conflictWitness with sealed := false } =
        .unresolved ∧
    conflictBasis
      { conflictWitness with noAgreement := false } =
        .outside :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## SPC Sales Interpretation, Article 24 -/

/-- Separate findings about the goods defect in issue.
    Knowledge findings concern contract formation.
    The significant-utility-loss exception is an
    independently established statutory finding. -/
@[legal_model]
structure WarrantyFacts where
  defectAtIssue : Bool := false
  buyerKnowsGoodsDefect : Bool := false
  buyerShouldKnowGoodsDefect : Bool := false
  unawareSignificantUtilityLoss : Bool := false
  deriving DecidableEq, Repr

/-- This particular warranty-liability defence,
    not a complete determination of liability. -/
@[legal_model]
def art24Bar (f : WarrantyFacts) : Bool :=
  f.defectAtIssue &&
    (f.buyerKnowsGoodsDefect ||
      f.buyerShouldKnowGoodsDefect) &&
    !f.unawareSignificantUtilityLoss

/-- Both forms of knowledge and the statutory exception
    are included in the defence. -/
theorem art24_requirements (f : WarrantyFacts) :
    art24Bar f = true ↔
      f.defectAtIssue = true ∧
      (f.buyerKnowsGoodsDefect = true ∨
        f.buyerShouldKnowGoodsDefect = true) ∧
      f.unawareSignificantUtilityLoss = false := by
  cases hd : f.defectAtIssue <;>
    cases hk : f.buyerKnowsGoodsDefect <;>
    cases hs : f.buyerShouldKnowGoodsDefect <;>
    cases he : f.unawareSignificantUtilityLoss <;>
    simp [art24Bar, hd, hk, hs, he]

/-- The exception defeats this particular defence even
    where the buyer knew or should have known the defect. -/
theorem art24_utility_exception (f : WarrantyFacts)
    (he : f.unawareSignificantUtilityLoss = true) :
    art24Bar f = false := by
  simp [art24Bar, he]

@[legal_auxiliary "买卖合同司法解释第24条瑕疵担保抗辩测试样本，不构成额外法律判断"]
def warrantyWitness : WarrantyFacts :=
  { defectAtIssue := true
    buyerKnowsGoodsDefect := false
    buyerShouldKnowGoodsDefect := true
    unawareSignificantUtilityLoss := false }

/-- The two statutory layers must not be conflated.
    Each knowledge finding is supplied independently. -/
theorem art636_art24_distinct_layers :
    art636QualityBreach
      { hiddenDefectWitness with
        buyerShouldKnowHidden := true } = true ∧
    art24Bar warrantyWitness = true ∧
    art24Bar
      { warrantyWitness with
        unawareSignificantUtilityLoss := true } = false :=
  ⟨rfl, rfl, rfl⟩

/-- Single-variable knowledge boundaries under Article 24. -/
theorem art24_knowledge_boundary :
    art24Bar warrantyWitness = true ∧
    art24Bar
      { warrantyWitness with
        buyerShouldKnowGoodsDefect := false } = false ∧
    art24Bar
      { warrantyWitness with
        buyerShouldKnowGoodsDefect := false
        buyerKnowsGoodsDefect := true } = true :=
  ⟨rfl, rfl, rfl⟩

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 635、636 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def sampleSaleArt635Binding :
    LegalModel ((Facts → Bool) × (Facts → Bool) × (Option Bool → Bool) × (Facts → Bool) ×
      (ConflictFacts → Bool) × (ConflictFacts → QualityBasis)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 635, "1"⟩,
      "凭样品买卖的当事人应当封存样品，并可以对样品质量予以说明。出卖人交付的标的物应当与样品及其说明的质量相同。"⟩
    "第635条规定凭样品买卖当事人封存样品义务、样品质量说明许可及交付标的物与样品及说明质量相同义务，并衔接买卖合同司法解释第29条基准冲突。"
    "封存义务、质量符合性与说明冲突处理各自独立。"
    (sealDue, sealBreach, descriptionOK, rawQualityBreach, inConflictScope, conflictBasis)
    (methods := [.literal, .systematic])
    (externalFacts := ["样品封存状态、质量说明及与实物一致性事实。"])

@[legal_model] def sampleSaleArt636Binding :
    LegalModel ((Facts → Bool) × (Facts → Bool) × (WarrantyFacts → Bool)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 636, "1"⟩,
      "凭样品买卖的买受人不知道样品有隐蔽瑕疵的，即使交付的标的物与样品相同，出卖人交付的标的物的质量仍然应当符合同种物的通常标准。"⟩
    "第636条规定买受人不知道样品隐蔽瑕疵时标的物仍须符合同种物通常标准，并与买卖合同司法解释第24条瑕疵担保抗辩分层区分。"
    "仅刻画文义义务与抗辩分层，不裁断违约赔偿数额。"
    (art636StandardDue, art636QualityBreach, art24Bar)
    (methods := [.literal, .systematic])
    (externalFacts := ["样品隐蔽瑕疵、买受人知情状态及同种物通常标准。"])

/-- 《民法典》第 635、636 条（凭样品买卖封存、说明、质量一致与隐蔽瑕疵通常标准）规范要素。 -/
@[legal_model, legal_non_action]
inductive SampleSaleNormClause where
  | art635PartyActor
  | art635SealSampleDuty
  | art635DescribeQualityPerm
  | art635SellerActor
  | art635MatchSampleAndDescDuty
  | art636UnknownHiddenDefectCond
  | art636EvenIfMatchesSampleCond
  | art636SellerActor
  | art636UsualStandardDuty
  deriving DecidableEq, Repr

@[legal_model] def art635r0Clauses : LegalModel (List SampleSaleNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 635, "1"⟩,
      "凭样品买卖的当事人应当封存样品，并可以对样品质量予以说明。"⟩
    "第635条第1句前段规定凭样品买卖当事人应当封存样品，并附质量说明许可。"
    "对应全国库第635条第1条义务记录。"
    [.art635PartyActor, .art635SealSampleDuty, .art635DescribeQualityPerm]

@[legal_model] def art635r0Mapping : EnumerationMapping art635r0Clauses :=
  art635r0Clauses.mapAtoms
    [("凭样品买卖的当事人", .art635PartyActor),
     ("应当封存样品", .art635SealSampleDuty),
     ("并可以对样品质量予以说明", .art635DescribeQualityPerm)]

@[norm_projection] def art635r0Projection : EnumerationProjection art635r0Clauses :=
  art635r0Mapping.statement .duty "凭样品买卖的当事人"
    (decode := fun text => do
      let core ← art635r0Mapping.decodeWrapped "应当" "" text
      let actor ← art635r0Mapping.decode "凭样品买卖的当事人"
      let perm ← art635r0Mapping.decode "并可以对样品质量予以说明"
      return actor ++ core ++ perm)
    (variants := [(fun t => t.replace "封存样品" "销毁样品", none)])
    (wrongActors := ["承运人"])

@[legal_model] def art635r1Clauses : LegalModel (List SampleSaleNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 635, "1"⟩,
      "并可以对样品质量予以说明。"⟩
    "第635条第1句后段规定当事人可以对样品质量予以说明。"
    "对应全国库第635条第2条许可记录。"
    [.art635DescribeQualityPerm]

@[legal_model] def art635r1Mapping : EnumerationMapping art635r1Clauses :=
  art635r1Clauses.mapSingle "并可以对样品质量予以说明"

@[norm_projection] def art635r1Projection : EnumerationProjection art635r1Clauses :=
  art635r1Mapping.statement .permission "凭样品买卖的当事人"
    (decode := art635r1Mapping.decodeWrapped "并可以" "")
    (variants := [(fun t => t.replace "样品质量" "样品价格", none)])
    (wrongActors := ["保管人"])

@[legal_model] def art635r2Clauses : LegalModel (List SampleSaleNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 635, "1"⟩,
      "出卖人交付的标的物应当与样品及其说明的质量相同。"⟩
    "第635条第2句规定出卖人交付的标的物应当与样品及其说明的质量相同。"
    "对应全国库第635条第3条义务记录。"
    [.art635SellerActor, .art635MatchSampleAndDescDuty]

@[legal_model] def art635r2Mapping : EnumerationMapping art635r2Clauses :=
  art635r2Clauses.mapAtoms
    [("出卖人", .art635SellerActor),
     ("交付的标的物应当与样品及其说明的质量相同", .art635MatchSampleAndDescDuty)]

@[norm_projection] def art635r2Projection : EnumerationProjection art635r2Clauses :=
  art635r2Mapping.statement .duty "出卖人"
    (decode := fun text => do
      let core ← art635r2Mapping.decode text
      let actor ← art635r2Mapping.decode "出卖人"
      return actor ++ core)
    (variants := [(fun t => t.replace "质量相同" "外观近似", none)])
    (wrongActors := ["买受人"])

@[legal_model] def art636Clauses : LegalModel (List SampleSaleNormClause) :=
  sampleSaleArt636Binding.withExpected
    [.art636UnknownHiddenDefectCond, .art636EvenIfMatchesSampleCond, .art636SellerActor, .art636UsualStandardDuty]
    "第636条规定凭样品买卖买受人不知样品隐蔽瑕疵时，即使交付标的物与样品相同，仍应符合同种物通常标准。"
    "对应全国库第636条第1款义务记录。"

@[legal_model] def art636Mapping : EnumerationMapping art636Clauses :=
  art636Clauses.mapAtoms
    [("凭样品买卖的买受人不知道样品有隐蔽瑕疵的", .art636UnknownHiddenDefectCond),
     ("即使交付的标的物与样品相同", .art636EvenIfMatchesSampleCond),
     ("出卖人", .art636SellerActor),
     ("交付的标的物的质量仍然应当符合同种物的通常标准", .art636UsualStandardDuty)]

@[norm_projection] def art636Projection : EnumerationProjection art636Clauses :=
  art636Mapping.statement .duty "出卖人"
    (prerequisites := ["凭样品买卖的买受人不知道样品有隐蔽瑕疵", "即使交付的标的物与样品相同"])
    (decode := fun text => do
      let core ← art636Mapping.decode text
      let c1 ← art636Mapping.decode "凭样品买卖的买受人不知道样品有隐蔽瑕疵的"
      let c2 ← art636Mapping.decode "即使交付的标的物与样品相同"
      let actor ← art636Mapping.decode "出卖人"
      return c1 ++ c2 ++ actor ++ core)
    (variants := [(fun t => t.replace "通常标准" "最低标准", none)])
    (wrongActors := ["买受人"])

end CnLaw.Semantics.SampleSale
