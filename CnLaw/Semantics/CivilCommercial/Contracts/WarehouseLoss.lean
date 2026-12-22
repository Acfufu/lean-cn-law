import Std
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Warehouse loss — Civil Code Article 917

Source:
PRC Civil Code, adopted 2020-05-28,
effective 2021-01-01, Article 917.

https://www.court.gov.cn/zixun/xiangqing/233181.html

Related provisions:
Articles 584, 591, 592, 904, 906, 907,
912–918.

Related judicial interpretation:
SPC Interpretation on the General Provisions
of the Contract Book, Fa Shi [2023] No. 13,
effective 2023-12-05, Articles 63 and 69.

https://www.court.gov.cn/zixun/xiangqing/419382.html

The two statutory grounds are evaluated independently.
Concurrent grounds require review rather than automatic
priority or a predetermined compensation ratio.

All causal facts are externally established.
Monetary inputs are integer cents, not adjudicated awards.
-/

namespace CnLaw.Semantics.WarehouseLoss

/-- Status of the legally relevant storage period. -/
@[legal_model, legal_non_action] inductive PeriodStatus where
  | inside
  | outside
  | unresolved
  | invalid
  deriving DecidableEq, Repr

attribute [legal_auxiliary "储存期内的否定对照，不是第917条第二句明列免责事由。"] PeriodStatus.outside
attribute [legal_auxiliary "期间尚待外部认定的技术状态，不是法定免责事由。"] PeriodStatus.unresolved
attribute [legal_auxiliary "倒置区间等输入异常，不是法定免责事由。"] PeriodStatus.invalid

/--
A resolved interval expressed in integer time ticks.

`last` is the last included tick, not an automatically
interpreted contractual or statutory deadline.
-/
@[legal_model] def periodAt (first last event : Int) : PeriodStatus :=
  if last < first then
    .invalid
  else if first ≤ event ∧ event ≤ last then
    .inside
  else
    .outside

/--
Whether the event is strictly beyond the last included
tick of the effective storage period.
-/
@[legal_model] def expiredAt (effectiveLast event : Int) : Bool :=
  decide (effectiveLast < event)

/--
Deterioration is separately represented but is treated
as physical damage for the first sentence.

`loss` represents disappearance or total loss classified
as 灭失, not mere deterioration or physical damage.
-/
@[legal_model, legal_non_action] inductive DamageKind where
  | none
  | deterioration
  | damage
  | loss
  deriving DecidableEq, Repr

attribute [legal_auxiliary "无损害的反面输入对照，不是条文明列的损害类型。"] DamageKind.none

@[legal_model] structure Facts where
  period : PeriodStatus
  kind : DamageKind
  improperCare : Bool
  careCaused : Bool
  naturalCaused : Bool
  packagingNonconforming : Bool
  packagingCaused : Bool
  effectivePeriodExceeded : Bool
  expiryCaused : Bool
  claimedLossCents : Int
  deriving DecidableEq, Repr

/-- Physical damage or loss under sentence one. -/
@[legal_model] def liabilityKind : DamageKind → Bool
  | .none => false
  | .deterioration => true
  | .damage => true
  | .loss => true

/-- Deterioration or damage under sentence two. -/
@[legal_model] def exemptionKind : DamageKind → Bool
  | .deterioration => true
  | .damage => true
  | .none => false
  | .loss => false

/-- Article 917, sentence one: independent liability ground. -/
@[legal_model] def liabilityGround (f : Facts) : Bool :=
  decide (f.period = .inside) &&
    (f.improperCare &&
      (f.careCaused && liabilityKind f.kind))

/-- Packaging nonconformity must cause the relevant harm. -/
@[legal_model] def packagingGround (f : Facts) : Bool :=
  f.packagingNonconforming && f.packagingCaused

/-- Expiry must cause the relevant harm. -/
@[legal_model] def expiryGround (f : Facts) : Bool :=
  f.effectivePeriodExceeded && f.expiryCaused

/-- Article 917, sentence two: independent exemption ground. -/
@[legal_model] def exemptionGround (f : Facts) : Bool :=
  exemptionKind f.kind &&
    (f.naturalCaused ||
      (packagingGround f || expiryGround f))

/--
Screening results, not final judgments or monetary awards.

`neither` means neither modeled ground is established.
It does not establish the absence of all legal liability.
-/
@[legal_model, legal_non_action] inductive Assessment where
  | liabilityOnly
  | exemptionOnly
  | mixedReview
  | neither
  | unresolvedPeriod
  | invalidInput
  deriving DecidableEq, Repr

attribute [legal_auxiliary "两句构成并存时的非明列复核输出，不是条文另列的法律效果；混合原因判断仍由实质模型绑定。"] Assessment.mixedReview
attribute [legal_auxiliary "两句构成都未成立的非明列对照输出，不等于法定免责或无其他责任。"] Assessment.neither
attribute [legal_auxiliary "期间待认定的非明列复核状态，不是法定法律效果。"] Assessment.unresolvedPeriod
attribute [legal_auxiliary "输入异常状态，不是法定法律效果。"] Assessment.invalidInput

@[legal_model] def classifyGrounds (liability exemption : Bool) : Assessment :=
  match liability, exemption with
  | true, true => .mixedReview
  | true, false => .liabilityOnly
  | false, true => .exemptionOnly
  | false, false => .neither

/--
Input validation is separate from the statutory grounds.
A negative monetary input is rejected without changing
the underlying legal predicates.
-/
@[legal_model] def assess (f : Facts) : Assessment :=
  if f.claimedLossCents < 0 ∨ f.period = .invalid then
    .invalidInput
  else if f.period = .unresolved then
    .unresolvedPeriod
  else
    classifyGrounds (liabilityGround f) (exemptionGround f)

/-! ## Versioned source and actual rule bindings -/

/-- Article 917 is a single paragraph containing both sentences. -/
@[legal_source] def source2020Art917 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 917, "1"⟩
  quotation := "储存期内，因保管不善造成仓储物毁损、灭失的，保管人应当承担赔偿责任。因仓储物本身的自然性质、包装不符合约定或者超过有效储存期造成仓储物变质、损坏的，保管人不承担赔偿责任。"

@[legal_model] def periodModelBinding : CnLaw.LegalModel (Int → Int → Int → PeriodStatus) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "第一句以储存期内为条件；模型区分期间内、期间外和无效区间。"
     scopeNote := "只判断已解释的期间，不替代法律或合同期限的解释。"
     assumptions := ["整数刻度，首尾是外部已确定的包含端点；倒置区间为输入异常。"]
     externalFacts := ["合同储存期间的起止及事件时间。"] },
    periodAt⟩

@[legal_model] def expiryTimeModelBinding : CnLaw.LegalModel (Int → Int → Bool) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "超过有效储存期须严格超过最后有效刻度。"
     scopeNote := "仅判断是否超期，不自动认定超期致损或免责。"
     assumptions := ["有效储存期最后包含刻度已确定，不与合同储存期限混同。"]
     externalFacts := ["有效储存期最后包含刻度及事件时间。"] },
    expiredAt⟩

/-- The affirmative period term; other statuses are comparison/input states. -/
@[legal_model] def storagePeriodTermBinding : CnLaw.LegalModel (List PeriodStatus) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "第一句明示储存期内。"
     scopeNote := "只映射第一句肯定期间条件，不将期间外或未决状态认作免责事由。" },
    [.inside]⟩

@[legal_model] def storagePeriodTermMapping :
    CnLaw.LegalModel.EnumerationMapping storagePeriodTermBinding :=
  { entries := [("储存期内", [.inside])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- Enumerate the harm range accepted by the existing first-sentence rule. -/
@[legal_model] def liabilityDamageBinding : CnLaw.LegalModel (List DamageKind) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "第一句明列毁损、灭失；本模型将实际变质和其他物理损坏纳入广义毁损。"
     scopeNote := "只映射损害类型，不推定保管不善、因果或赔偿金额。"
     assumptions := ["deterioration 与 damage 是本模型对广义毁损的两个分类，不是第一句另列的法定词项。"]
     externalFacts := ["实际损害及其与法律上灭失的分类。"] },
    ([.none, .deterioration, .damage, .loss] : List DamageKind).filter liabilityKind⟩

@[legal_model] def liabilityDamageMapping :
    CnLaw.LegalModel.EnumerationMapping liabilityDamageBinding :=
  { entries := [("毁损", [.deterioration, .damage]), ("灭失", [.loss])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- Enumerate the harm range accepted by the existing second-sentence rule. -/
@[legal_model] def exemptionDamageBinding : CnLaw.LegalModel (List DamageKind) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "第二句明列变质、损坏，本模型不直接扩展到法律上灭失。"
     scopeNote := "只映射第二句损害范围；仍须有相应法定原因和致损因果。"
     externalFacts := ["变质、损坏或灭失的实际分类。"] },
    ([.none, .deterioration, .damage, .loss] : List DamageKind).filter exemptionKind⟩

@[legal_model] def exemptionDamageMapping :
    CnLaw.LegalModel.EnumerationMapping exemptionDamageBinding :=
  { entries := [("变质", [.deterioration]), ("损坏", [.damage])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def liabilityModelBinding : CnLaw.LegalModel (Facts → Bool) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "储存期内，因保管不善造成毁损、灭失，成立第一句赔偿责任构成。"
     scopeNote := "仅第一句独立构成；不排除第二句同时成立，不判定最终责任或金额。"
     assumptions := ["实际变质按广义物理毁损建模；布尔假表示相应条件未成立。"]
     externalFacts := ["储存期状态、保管不善、损害类型及致损因果。"] },
    liabilityGround⟩

@[legal_model] def packagingModelBinding : CnLaw.LegalModel (Facts → Bool) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "包装不符合约定及其致损因果须分别成立。"
     scopeNote := "仅第二句的一项原因构成，不替代损害类型条件或总免责判断。"
     externalFacts := ["包装约定、包装不合约事实及其致损因果。"] },
    packagingGround⟩

@[legal_model] def expiryModelBinding : CnLaw.LegalModel (Facts → Bool) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "超过有效储存期及其致损因果须分别成立。"
     scopeNote := "仅第二句的一项原因构成；不因超期事实本身直接免责。"
     externalFacts := ["有效储存期是否超过及其致损因果。"] },
    expiryGround⟩

@[legal_model] def exemptionModelBinding : CnLaw.LegalModel (Facts → Bool) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "自然性质、包装不符合约定或者超过有效储存期致变质、损坏，成立第二句免责构成。"
     scopeNote := "独立评价第二句；不附加第一句期间限制，不直接扩张至灭失，不预定混合原因的优先关系。"
     assumptions := ["布尔假表示相应条件未成立，不等于已证明反面事实。"]
     externalFacts := ["损害类型、自然性质致损、包装不合约及其致损因果、有效储存期超期及其致损因果。"] },
    exemptionGround⟩

@[legal_model] def groundClassificationBinding : CnLaw.LegalModel (Bool → Bool → Assessment) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "分别保留两句构成的四种组合，两者均成立时转入混合原因复核。"
     scopeNote := "四种输出是本模型的初筛结果而非法条明列类别，不预设免责或赔偿优先。"
     assumptions := ["两个输入分别表示第一句和第二句独立构成是否成立。"] },
    classifyGrounds⟩

@[legal_model] def assessmentModelBinding : CnLaw.LegalModel (Facts → Assessment) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "合法且期间明确的输入保留两句构成的四种组合；期间未决与无效输入另作处理。"
     scopeNote := "初筛模型，不裁判未知事实、证据责任、混合原因比例或其他条款责任。"
     assumptions := ["负整数分和无效区间是输入异常，不是法定免责事由；期间未决返回待复核。"]
     externalFacts := ["两句独立构成所需的全部事实及输入有效性。"] },
    assess⟩

/-- Map only the two express effects, as represented in the existing
single-ground cases; the other ground being unestablished is a model
classification condition, not an additional statutory prerequisite. -/
@[legal_model] def assessmentEffectBinding : CnLaw.LegalModel (List Assessment) :=
  ⟨{ source := source2020Art917, methods := [.literal]
     conclusion := "两句分别明示保管人应当承担赔偿责任和保管人不承担赔偿责任。"
     scopeNote := "只映射两句明示效果在单独构成情形中的代表值，不是全部分类状态的法定列举，不判定混合原因优先关系。"
     assumptions := ["Only 表示另一句构成未成立的模型分类条件，而非法条另设的排他性前提或最终裁判。"] },
    [groundClassificationBinding.expected true false,
     groundClassificationBinding.expected false true]⟩

@[legal_model] def assessmentEffectMapping :
    CnLaw.LegalModel.EnumerationMapping assessmentEffectBinding :=
  { entries := [("保管人应当承担赔偿责任", [.liabilityOnly]),
                ("保管人不承担赔偿责任", [.exemptionOnly])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-! ## Universal properties -/

/-- Exact characterization of membership in a resolved period. -/
theorem period_inside_iff (first last event : Int) :
    periodAt first last event = .inside ↔
      first ≤ event ∧ event ≤ last := by
  by_cases h : last < first
  · simp [periodAt, h] <;> omega
  · by_cases hm : first ≤ event ∧ event ≤ last
    · simp [periodAt, h, hm]
    · simp [periodAt, h, hm]

/-- Both included endpoints and their adjacent outside ticks. -/
theorem period_edges (first last : Int) (h : first ≤ last) :
    periodAt first last (first - 1) = .outside ∧
    periodAt first last first = .inside ∧
    periodAt first last last = .inside ∧
    periodAt first last (last + 1) = .outside := by
  have hn : ¬ last < first := by omega
  have hb : ¬ (first ≤ first - 1 ∧ first - 1 ≤ last) := by
    omega
  have ha : ¬ (first ≤ last + 1 ∧ last + 1 ≤ last) := by
    omega
  have hs : first ≤ first ∧ first ≤ last := ⟨Int.le_refl _, h⟩
  simp [periodAt, hn, hb, ha, hs]

/-- Reversed intervals are invalid, not silently empty. -/
theorem reversed_period_invalid (first last event : Int)
    (h : last < first) :
    periodAt first last event = .invalid := by
  simp [periodAt, h]

/-- The effective storage period uses a strict expiry boundary. -/
theorem expiry_edges (last : Int) :
    expiredAt last (last - 1) = false ∧
    expiredAt last last = false ∧
    expiredAt last (last + 1) = true := by
  simp [expiredAt] <;> omega

/--
Representative theorem for Article 917.

Both statutory sentences are characterized over every
input, without assuming that their grounds are disjoint.
-/
theorem art917_grounds (f : Facts) :
    (liabilityGround f = true ↔
      f.period = .inside ∧
      f.improperCare = true ∧
      f.careCaused = true ∧
      (f.kind = .deterioration ∨
       f.kind = .damage ∨
       f.kind = .loss)) ∧
    (exemptionGround f = true ↔
      (f.kind = .deterioration ∨ f.kind = .damage) ∧
      (f.naturalCaused = true ∨
       (f.packagingNonconforming = true ∧
        f.packagingCaused = true) ∨
       (f.effectivePeriodExceeded = true ∧
        f.expiryCaused = true))) := by
  cases h : f.kind <;>
    simp [liabilityGround, exemptionGround,
      liabilityKind, exemptionKind, packagingGround,
      expiryGround, h, Bool.and_eq_true,
      Bool.or_eq_true]

/-- Improper care without a causal link is insufficient. -/
theorem no_care_causation (f : Facts)
    (h : f.careCaused = false) :
    liabilityGround f = false := by
  simp [liabilityGround, h]

/-- Storage-period membership is required by sentence one. -/
theorem outside_no_liability_ground (f : Facts)
    (h : f.period = .outside) :
    liabilityGround f = false := by
  simp [liabilityGround, h]

/-- No relevant physical harm establishes neither ground. -/
theorem no_damage_no_grounds (f : Facts)
    (h : f.kind = .none) :
    liabilityGround f = false ∧
    exemptionGround f = false := by
  simp [liabilityGround, exemptionGround,
    liabilityKind, exemptionKind, h]

/-- Sentence two is not automatically extended to total loss. -/
theorem total_loss_no_exemption_ground (f : Facts)
    (h : f.kind = .loss) :
    exemptionGround f = false := by
  simp [exemptionGround, exemptionKind, h]

/-- A packaging mismatch without causation is insufficient. -/
theorem packaging_without_cause (f : Facts)
    (h : f.packagingCaused = false) :
    packagingGround f = false := by
  simp [packagingGround, h]

/-- Expiry without causation is insufficient. -/
theorem expiry_without_cause (f : Facts)
    (h : f.expiryCaused = false) :
    expiryGround f = false := by
  simp [expiryGround, h]

/-- The exemption ground has no added storage-period gate. -/
theorem exemption_period_independent
    (f : Facts) (p : PeriodStatus) :
    exemptionGround { f with period := p } =
      exemptionGround f := by
  rfl

/-- Every combination of the two grounds is retained. -/
theorem ground_classification (l e : Bool) :
    (classifyGrounds l e = .mixedReview ↔
      l = true ∧ e = true) ∧
    (classifyGrounds l e = .liabilityOnly ↔
      l = true ∧ e = false) ∧
    (classifyGrounds l e = .exemptionOnly ↔
      l = false ∧ e = true) ∧
    (classifyGrounds l e = .neither ↔
      l = false ∧ e = false) := by
  cases l <;> cases e <;> decide

/-- Complete classification for resolved, valid inputs. -/
theorem assessment_table (f : Facts)
    (hm : 0 ≤ f.claimedLossCents)
    (hp : f.period = .inside ∨ f.period = .outside) :
    (assess f = .mixedReview ↔
      liabilityGround f = true ∧
      exemptionGround f = true) ∧
    (assess f = .liabilityOnly ↔
      liabilityGround f = true ∧
      exemptionGround f = false) ∧
    (assess f = .exemptionOnly ↔
      liabilityGround f = false ∧
      exemptionGround f = true) ∧
    (assess f = .neither ↔
      liabilityGround f = false ∧
      exemptionGround f = false) := by
  have hn : ¬ f.claimedLossCents < 0 := by omega
  have hi : f.period ≠ .invalid := by
    rcases hp with h | h <;> simp [h]
  have hu : f.period ≠ .unresolved := by
    rcases hp with h | h <;> simp [h]
  simpa [assess, hn, hi, hu] using
    ground_classification
      (liabilityGround f) (exemptionGround f)

/-- Invalid amounts or intervals are rejected. -/
theorem invalid_input (f : Facts)
    (h : f.claimedLossCents < 0 ∨ f.period = .invalid) :
    assess f = .invalidInput := by
  simp [assess, h]

/-- An unresolved period is not treated as an outside period. -/
theorem unresolved_period_review (f : Facts)
    (hm : 0 ≤ f.claimedLossCents)
    (hp : f.period = .unresolved) :
    assess f = .unresolvedPeriod := by
  have hn : ¬ f.claimedLossCents < 0 := by omega
  simp [assess, hn, hp]

/--
Nonnegative claimed amounts cannot determine or change
the statutory classification.
-/
theorem nonnegative_amount_invariant
    (f : Facts) (amount : Int)
    (hf : 0 ≤ f.claimedLossCents)
    (ha : 0 ≤ amount) :
    assess { f with claimedLossCents := amount } =
      assess f := by
  have hf' : ¬ f.claimedLossCents < 0 := by omega
  have ha' : ¬ amount < 0 := by omega
  simp [assess, liabilityGround, exemptionGround,
    packagingGround, expiryGround, hf', ha']

/-! ## Concrete witnesses and regression boundaries -/

@[legal_auxiliary "合成回归事实：保管不善致损的非空见证。"]
def baseline : Facts :=
  { period := .inside
    kind := .damage
    improperCare := true
    careCaused := true
    naturalCaused := false
    packagingNonconforming := false
    packagingCaused := false
    effectivePeriodExceeded := false
    expiryCaused := false
    claimedLossCents := 1 }

@[legal_auxiliary "合成回归事实：自然性质独立致损。"]
def naturalOnly : Facts :=
  { baseline with
    improperCare := false
    careCaused := false
    naturalCaused := true }

@[legal_auxiliary "合成回归事实：包装不符合约定独立致损。"]
def packagingOnly : Facts :=
  { naturalOnly with
    naturalCaused := false
    packagingNonconforming := true
    packagingCaused := true }

@[legal_auxiliary "合成回归事实：超过有效储存期独立致损。"]
def expiryOnly : Facts :=
  { naturalOnly with
    naturalCaused := false
    effectivePeriodExceeded := true
    expiryCaused := true }

@[legal_auxiliary "合成回归事实：保管不善与自然性质致损并存。"]
def mixedCase : Facts :=
  { baseline with naturalCaused := true }

/-- Liability and all three exemption grounds are reachable. -/
theorem ordinary_witnesses :
    assess baseline = .liabilityOnly ∧
    assess naturalOnly = .exemptionOnly ∧
    assess packagingOnly = .exemptionOnly ∧
    assess expiryOnly = .exemptionOnly := by
  decide

/-- A single change in natural causation creates concurrent grounds. -/
theorem mixed_witness :
    liabilityGround mixedCase = true ∧
    exemptionGround mixedCase = true ∧
    assess mixedCase = .mixedReview ∧
    assess mixedCase ≠ .liabilityOnly ∧
    assess mixedCase ≠ .exemptionOnly := by
  decide

/--
The two grounds cannot be treated as logical complements
or assumed to be mutually exclusive.
-/
theorem grounds_not_mutually_exclusive :
    ¬ (∀ f : Facts,
      liabilityGround f = true →
      exemptionGround f = false) := by
  intro h
  have he := h mixedCase mixed_witness.1
  rw [mixed_witness.2.1] at he
  cases he

/-- Single-variable changes in causation and exemption facts. -/
theorem causal_single_variable_edges :
    assess { baseline with careCaused := false } = .neither ∧
    assess { baseline with improperCare := false } = .neither ∧
    assess { packagingOnly with packagingCaused := false } =
      .neither ∧
    assess { packagingOnly with packagingNonconforming := false } =
      .neither ∧
    assess { expiryOnly with expiryCaused := false } = .neither ∧
    assess { expiryOnly with effectivePeriodExceeded := false } =
      .neither := by
  decide

/-- A change in harm classification can change the legal ground. -/
theorem damage_kind_edges :
    assess { naturalOnly with kind := .loss } = .neither ∧
    assess { mixedCase with kind := .loss } = .liabilityOnly ∧
    assess { mixedCase with kind := .deterioration } =
      .mixedReview ∧
    assess { baseline with kind := .none } = .neither := by
  decide

/-- Period status and integer-cent validation boundaries. -/
theorem period_amount_witnesses :
    assess { baseline with period := .outside } = .neither ∧
    assess { naturalOnly with period := .outside } =
      .exemptionOnly ∧
    assess { mixedCase with period := .unresolved } =
      .unresolvedPeriod ∧
    assess { baseline with period := .invalid } = .invalidInput ∧
    assess { baseline with claimedLossCents := -1 } =
      .invalidInput ∧
    assess { baseline with claimedLossCents := 0 } =
      .liabilityOnly ∧
    assess baseline = .liabilityOnly := by
  decide

/-! ## Regression through the source-bound actual values -/

example :
    liabilityModelBinding.expected baseline = true ∧
    exemptionModelBinding.expected baseline = false ∧
    assessmentModelBinding.expected baseline = .liabilityOnly ∧
    liabilityModelBinding.expected { baseline with careCaused := false } = false ∧
    liabilityModelBinding.expected { baseline with improperCare := false } = false := by
  decide

example :
    exemptionModelBinding.expected naturalOnly = true ∧
    exemptionModelBinding.expected { naturalOnly with naturalCaused := false } = false ∧
    packagingModelBinding.expected packagingOnly = true ∧
    exemptionModelBinding.expected packagingOnly = true ∧
    exemptionModelBinding.expected { packagingOnly with packagingCaused := false } = false ∧
    exemptionModelBinding.expected { packagingOnly with packagingNonconforming := false } = false ∧
    expiryModelBinding.expected expiryOnly = true ∧
    exemptionModelBinding.expected expiryOnly = true ∧
    exemptionModelBinding.expected { expiryOnly with expiryCaused := false } = false ∧
    exemptionModelBinding.expected { expiryOnly with effectivePeriodExceeded := false } = false := by
  decide

example :
    assessmentModelBinding.expected mixedCase = .mixedReview ∧
    assessmentModelBinding.expected
      { baseline with packagingNonconforming := true, packagingCaused := true } = .mixedReview ∧
    assessmentModelBinding.expected
      { baseline with effectivePeriodExceeded := true, expiryCaused := true } = .mixedReview ∧
    assessmentModelBinding.expected { mixedCase with kind := .loss } = .liabilityOnly := by
  decide

example :
    periodModelBinding.expected 10 20 9 = .outside ∧
    periodModelBinding.expected 10 20 10 = .inside ∧
    periodModelBinding.expected 10 20 20 = .inside ∧
    periodModelBinding.expected 10 20 21 = .outside ∧
    expiryTimeModelBinding.expected 20 19 = false ∧
    expiryTimeModelBinding.expected 20 20 = false ∧
    expiryTimeModelBinding.expected 20 21 = true := by
  decide

/-! ## 逐条原文—规则机器核验投影（NormVerify：《民法典》第 917 条） -/

open CnLaw.LegalModel

/-- 《民法典》第 917 条仓储物保管不善赔偿责任与三类免责事由的规范要素。 -/
@[legal_model, legal_non_action]
inductive Art917NormClause where
  | poorCustodyCondition
  | keeperLiabilityDuty
  | naturalPackagingExpiryCondition
  | keeperExemption
  deriving DecidableEq, Repr

@[legal_model] def art917r0Clauses : CnLaw.LegalModel (List Art917NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 917, "1"⟩,
      "储存期内，因保管不善造成仓储物毁损、灭失的，保管人应当承担赔偿责任。"⟩
    "第917条第1句规定储存期内因保管不善造成仓储物毁损、灭失时保管人应当承担赔偿责任。"
    "对应本模块 liabilityModelBinding。"
    [.poorCustodyCondition, .keeperLiabilityDuty]

@[legal_model] def art917r0Mapping : EnumerationMapping art917r0Clauses :=
  art917r0Clauses.mapAtoms
    [("储存期内，因保管不善造成仓储物毁损、灭失的", .poorCustodyCondition),
     ("保管人应当承担赔偿责任", .keeperLiabilityDuty)]

@[norm_projection] def art917r0Projection : EnumerationProjection art917r0Clauses :=
  art917r0Mapping.statement .duty "保管人"
    (prerequisites := ["储存期内，因保管不善造成仓储物毁损、灭失"])
    (decode := fun text => do
      let core ← art917r0Mapping.decodeWrapped "保管人应当" "" text
      let cond ← art917r0Mapping.decode "储存期内，因保管不善造成仓储物毁损、灭失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "赔偿责任" "刑事责任", none)])
    (wrongActors := ["存货人"])

@[legal_model] def art917r1Clauses : CnLaw.LegalModel (List Art917NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 917, "1"⟩,
      "因仓储物本身的自然性质、包装不符合约定或者超过有效储存期造成仓储物变质、损坏的，保管人不承担赔偿责任。"⟩
    "第917条第2句规定因自然性质、包装不符合约定或超过有效储存期致变质损坏时保管人不承担赔偿责任。"
    "对应本模块 exemptionModelBinding。"
    [.naturalPackagingExpiryCondition, .keeperExemption]

@[legal_model] def art917r1Mapping : EnumerationMapping art917r1Clauses :=
  art917r1Clauses.mapAtoms
    [("因仓储物本身的自然性质、包装不符合约定或者超过有效储存期造成仓储物变质、损坏的",
      .naturalPackagingExpiryCondition),
     ("保管人不承担赔偿责任", .keeperExemption)]

@[norm_projection] def art917r1Projection : EnumerationProjection art917r1Clauses :=
  art917r1Mapping.statement .exemption "保管人"
    (prerequisites := ["因仓储物本身的自然性质、包装不符合约定或者超过有效储存期造成仓储物变质、损坏"])
    (decode := fun text => do
      let core ← art917r1Mapping.decodeWrapped "保管人" "" text
      let cond ← art917r1Mapping.decode "因仓储物本身的自然性质、包装不符合约定或者超过有效储存期造成仓储物变质、损坏的"
      return cond ++ core)
    (variants := [(fun t => t.replace "不承担" "加重承担", none)])
    (wrongActors := ["存货人"])

end CnLaw.Semantics.WarehouseLoss
