import Std
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 民法典第858条：技术开发风险分担与扩损责任

法源：2020年5月28日通过、2021年1月1日起施行的《民法典》
第858条两款及第510条。
https://ipc.court.gov.cn/zh-cn/news/view-371.html

区分实际研发失败、技术风险分担、发现风险后的通知减损义务、
违反义务造成的扩大损失，以及单项未履责的解释争议。

金额统一使用 Nat 表示非负整数分。
不预设合理分担比例，不以研发失败直接推定违约。
-/

namespace CnLaw.Semantics.DevelopmentRisk

open CnLaw.Interpretation

/-- 研发结果；尚未失败不等于已经全部失败或部分失败。 -/
@[legal_auxiliary "技术开发合同研发结果状态载体"]
inductive Outcome where
  | notFailed
  | partialFailure
  | totalFailure
  deriving DecidableEq, Repr

/-- 第858条的风险分担依据及适用边界。 -/
@[legal_auxiliary "第858条第1款技术开发风险分担路径载体"]
inductive RiskRoute where
  | outside
  | agreement
  | supplementaryAgreement
  | relatedTermsOrUsage
  | reasonableSharing
  deriving DecidableEq, Repr

/--
已经完成事实认定的单方义务及风险分担事实。

determinateAgreement：原约定能够确定风险分担。
determinateSupplement：补充协议能够确定风险分担。
determinateTermsOrUsage：相关条款或者交易习惯能够确定风险分担。

discoveredThreat：已经发现第858条所指可能导致研发失败的情形，
并非仅存在一般性的主观担忧。

causalIncrease：经认定由未履行通知、减损义务所致的扩大损失。
otherIncrease：与该义务违反无因果关系的其他扩大损失。
baseLoss：不包含上述扩大损失的基础损失。

布尔字段表示事实认定结果，不将缺乏证据自动解释为否定事实。
-/
@[legal_model]
structure Case where
  inPerformance : Bool := true
  insurmountable : Bool := false
  causedFailure : Bool := false
  outcome : Outcome := .notFailed
  determinateAgreement : Bool := false
  determinateSupplement : Bool := false
  determinateTermsOrUsage : Bool := false
  discoveredThreat : Bool := false
  timelyNotice : Bool := false
  appropriateMeasures : Bool := false
  baseLoss : Nat := 0
  otherIncrease : Nat := 0
  causalIncrease : Nat := 0
  deriving Repr

/-- 第858条第1款：必须存在无法克服的技术困难及其所致实际失败。 -/
@[legal_model]
def riskApplies (c : Case) : Bool :=
  c.inPerformance &&
    (c.insurmountable &&
      (c.causedFailure && decide (c.outcome ≠ .notFailed)))

/-- 原约定优先，其次依第510条补充，最后进入合理分担。 -/
@[legal_model]
def riskRoute (c : Case) : RiskRoute :=
  if riskApplies c then
    if c.determinateAgreement then .agreement
    else if c.determinateSupplement then .supplementaryAgreement
    else if c.determinateTermsOrUsage then .relatedTermsOrUsage
    else .reasonableSharing
  else .outside

/-- 第1款：实际风险分担的完整适用条件。 -/
theorem risk_applies_iff (c : Case) :
    riskApplies c = true ↔
      c.inPerformance = true ∧
      c.insurmountable = true ∧
      c.causedFailure = true ∧
      c.outcome ≠ .notFailed := by
  simp [riskApplies]

/-- 第1款：适用域不成立，不进入该款风险分担。 -/
theorem outside_risk_scope (c : Case)
    (h : riskApplies c = false) :
    riskRoute c = .outside := by
  simp [riskRoute, h]

/-- 第1款：原约定能够确定时，优先适用原约定。 -/
theorem agreement_priority (c : Case)
    (hr : riskApplies c = true)
    (ha : c.determinateAgreement = true) :
    riskRoute c = .agreement := by
  simp [riskRoute, hr, ha]

/-- 第1款、第510条：原约定不能确定时，补充协议优先。 -/
theorem supplement_priority (c : Case)
    (hr : riskApplies c = true)
    (ha : c.determinateAgreement = false)
    (hs : c.determinateSupplement = true) :
    riskRoute c = .supplementaryAgreement := by
  simp [riskRoute, hr, ha, hs]

/-- 第1款、第510条：补充协议不能确定时，适用相关条款或者交易习惯。 -/
theorem terms_or_usage_priority (c : Case)
    (hr : riskApplies c = true)
    (ha : c.determinateAgreement = false)
    (hs : c.determinateSupplement = false)
    (ht : c.determinateTermsOrUsage = true) :
    riskRoute c = .relatedTermsOrUsage := by
  simp [riskRoute, hr, ha, hs, ht]

/-- 第1款：合理分担是前三种确定路径均不能确定后的规则。 -/
theorem reasonable_sharing_iff (c : Case) :
    riskRoute c = .reasonableSharing ↔
      riskApplies c = true ∧
      c.determinateAgreement = false ∧
      c.determinateSupplement = false ∧
      c.determinateTermsOrUsage = false := by
  cases hr : riskApplies c <;>
    cases ha : c.determinateAgreement <;>
    cases hs : c.determinateSupplement <;>
    cases ht : c.determinateTermsOrUsage <;>
    simp [riskRoute, hr, ha, hs, ht]

/-- 第1款：部分失败与全部失败均属于实际失败。 -/
theorem partial_total_failure_in_scope (c : Case)
    (hp : c.inPerformance = true)
    (hi : c.insurmountable = true)
    (hc : c.causedFailure = true) :
    riskApplies { c with outcome := .partialFailure } = true ∧
    riskApplies { c with outcome := .totalFailure } = true := by
  simp [riskApplies, hp, hi, hc]

/--
两方基础损失分担的有限金额模型。

assess 是外部法律评价，不由本模型自动生成。
金额守恒是必要的数学约束，不足以单独证明分担合理。
-/
@[legal_model]
def reasonableAllocation (c : Case)
    (assess : Nat → Nat → Prop) (a b : Nat) : Prop :=
  riskRoute c = .reasonableSharing ∧
    a + b = c.baseLoss ∧ assess a b

/-- 合理分担模型：不重复分配基础损失，且各份额不超过基础损失。 -/
theorem reasonable_allocation_conserves (c : Case)
    (assess : Nat → Nat → Prop) (a b : Nat)
    (h : reasonableAllocation c assess a b) :
    a + b = c.baseLoss ∧ a ≤ c.baseLoss ∧ b ≤ c.baseLoss := by
  have hs : a + b = c.baseLoss := h.2.1
  constructor
  · exact hs
  · constructor <;> omega

/-- 非均分见证：不将合理分担擅自固定为各承担一半。 -/
theorem unequal_allocation_witness :
    reasonableAllocation
      { insurmountable := true, causedFailure := true,
        outcome := .partialFailure, baseLoss := 100 }
      (fun a b => a = 30 ∧ b = 70) 30 70 ∧
      (30 : Nat) ≠ 70 := by
  unfold reasonableAllocation
  decide

/-- 第2款：发现法定风险情形即产生及时通知和适当减损两项义务。 -/
@[legal_model]
def dutiesRequired (c : Case) : Bool :=
  c.inPerformance && c.discoveredThreat

/-- 第2款：通知义务与减损义务的共同触发条件。 -/
theorem duties_required_iff (c : Case) :
    dutiesRequired c = true ↔
      c.inPerformance = true ∧ c.discoveredThreat = true := by
  simp [dutiesRequired]

/-- 第2款义务可以先于第1款的实际风险分担产生。 -/
theorem duties_before_actual_failure (c : Case)
    (hd : dutiesRequired c = true)
    (ho : c.outcome = .notFailed) :
    riskRoute c = .outside ∧ dutiesRequired c = true := by
  constructor
  · simp [riskRoute, riskApplies, ho]
  · exact hd

/-- 改变实际研发结果，不改变已经触发的通知减损义务。 -/
theorem duties_independent_of_outcome (c : Case) (o : Outcome) :
    dutiesRequired { c with outcome := o } = dutiesRequired c := by
  rfl

/-- 第2款责任的认定状态，仅针对本款的扩大损失。 -/
@[legal_auxiliary "第858条第2款扩损责任核验状态载体"]
inductive Liability where
  | notEstablished
  | pay (cents : Nat)
  | requiresReview
  deriving DecidableEq, Repr

/--
第2款的保守核验结果。

两项义务均未履行且造成扩大损失：确认扩损责任。
两项义务均履行：不依据本款认定责任。
仅一项未履行且造成扩大损失：保留解释复核。
不产生义务或不存在因果扩损：不依据本款认定责任。

notEstablished 不表示当事人对其他法律依据下的责任当然免责。
-/
@[legal_model]
def liability (c : Case) : Liability :=
  if dutiesRequired c then
    if c.causalIncrease = 0 then .notEstablished
    else
      match c.timelyNotice, c.appropriateMeasures with
      | false, false => .pay c.causalIncrease
      | true, true => .notEstablished
      | _, _ => .requiresReview
  else .notEstablished

/-- 第2款：未触发法定义务，不依据本款认定扩损责任。 -/
theorem no_duty_no_liability (c : Case)
    (h : dutiesRequired c = false) :
    liability c = .notEstablished := by
  simp [liability, h]

/-- 第2款：即使存在未履责事实，没有因果扩损也不成立本款责任。 -/
theorem no_causal_increase_no_liability (c : Case)
    (h : c.causalIncrease = 0) :
    liability c = .notEstablished := by
  simp [liability, h]

/-- 第2款：两项义务均已履行，不依据本款认定扩损责任。 -/
theorem full_compliance_no_liability (c : Case)
    (hn : c.timelyNotice = true)
    (hm : c.appropriateMeasures = true) :
    liability c = .notEstablished := by
  simp [liability, hn, hm]

/-- 第2款：共同确定的赔偿分支及其金额的充要条件。 -/
theorem liability_pay_iff (c : Case) (n : Nat) :
    liability c = .pay n ↔
      dutiesRequired c = true ∧
      c.causalIncrease ≠ 0 ∧
      c.timelyNotice = false ∧
      c.appropriateMeasures = false ∧
      c.causalIncrease = n := by
  cases hd : dutiesRequired c <;>
    by_cases hz : c.causalIncrease = 0 <;>
    cases hn : c.timelyNotice <;>
    cases hm : c.appropriateMeasures <;>
    simp [liability, hd, hz, hn, hm]

/-- 第2款：仅一项未履行且存在因果扩损，进入解释复核。 -/
theorem single_omission_review_iff (c : Case) :
    liability c = .requiresReview ↔
      dutiesRequired c = true ∧
      c.causalIncrease ≠ 0 ∧
      c.timelyNotice ≠ c.appropriateMeasures := by
  cases hd : dutiesRequired c <;>
    by_cases hz : c.causalIncrease = 0 <;>
    cases hn : c.timelyNotice <;>
    cases hm : c.appropriateMeasures <;>
    simp [liability, hd, hz, hn, hm]

/-- 损失构成：基础损失、非因果扩损、因果扩损分别记录。 -/
@[legal_model]
def totalLoss (c : Case) : Nat :=
  c.baseLoss + c.otherIncrease + c.causalIncrease

/-- 第2款：本款确认的赔偿仅为因果扩损，不超过总损失。 -/
theorem liability_limited_to_causal_increase (c : Case) (n : Nat)
    (h : liability c = .pay n) :
    n = c.causalIncrease ∧ n ≤ totalLoss c := by
  have he := (liability_pay_iff c n).mp h
  have hn : c.causalIncrease = n := he.2.2.2.2
  constructor
  · exact hn.symm
  · unfold totalLoss
    omega

/-- 第2款：基础损失和其他扩损不能直接改变本款责任金额或状态。 -/
theorem liability_independent_of_other_losses
    (c : Case) (base other : Nat) :
    liability { c with baseLoss := base, otherIncrease := other } =
      liability c := by
  rfl

/-- 第2款：实际失败不是通知减损责任的附加构成要件。 -/
theorem liability_independent_of_outcome (c : Case) (o : Outcome) :
    liability { c with outcome := o } = liability c := by
  rfl

/-! ## 单项未履责的多解释核验

两个候选解释共享同一适用域，仅在责任条件上分歧。
均属未经法学复核的对照假设，不声称存在有权机关的对应解释。
-/

/-- 共同适用域：第858条第2款通知减损义务已经产生。 -/
@[legal_model]
def dutyDomain (c : Case) : Prop :=
  dutiesRequired c = true

/-- 对照假设一：两项义务均未履行才成立本款扩损责任。 -/
@[legal_model]
def bothOmissionsCandidate : Candidate Case where
  id := "art858p2-both-omissions"
  provisionId := "cn_03_001:858:2"
  methods := [.literal]
  basis := {
    kind := .counterfactualOrDraft
    sourceTitle := "第858条第2款双项未履责对照假设"
    scopeNote := "未经核验的解释假设，非有权解释"
  }
  status := .unverified
  applies := dutyDomain
  holds := fun c =>
    c.causalIncrease ≠ 0 ∧
      c.timelyNotice = false ∧ c.appropriateMeasures = false

/-- 对照假设二：任一义务未履行并造成扩损即成立本款责任。 -/
@[legal_model]
def eitherOmissionCandidate : Candidate Case where
  id := "art858p2-either-omission"
  provisionId := "cn_03_001:858:2"
  methods := [.literal]
  basis := {
    kind := .counterfactualOrDraft
    sourceTitle := "第858条第2款任一项未履责对照假设"
    scopeNote := "未经核验的解释假设，非有权解释"
  }
  status := .unverified
  applies := dutyDomain
  holds := fun c =>
    c.causalIncrease ≠ 0 ∧
      (c.timelyNotice = false ∨ c.appropriateMeasures = false)

/-- 两种候选解释覆盖相同的第2款适用域。 -/
theorem candidates_share_domain :
    bothOmissionsCandidate.appliesTo dutyDomain ∧
    eitherOmissionCandidate.appliesTo dutyDomain := by
  exact ⟨fun _ h => h, fun _ h => h⟩

/-- 任一单项未履责且存在因果扩损时，两种候选解释得出相反结论。 -/
theorem mixed_omission_candidates_diverge (c : Case)
    (hi : c.causalIncrease ≠ 0)
    (hm : c.timelyNotice ≠ c.appropriateMeasures) :
    ¬ bothOmissionsCandidate.holds c ∧
      eitherOmissionCandidate.holds c := by
  cases hn : c.timelyNotice <;>
    cases ha : c.appropriateMeasures <;>
    simp [hn, ha] at hm <;>
    simp [bothOmissionsCandidate, eitherOmissionCandidate, hn, ha, hi]

/-- 同一适用域中存在具体分歧见证，而非不同适用范围造成的表面冲突。 -/
theorem single_omission_disagreement :
    DisagreeOn dutyDomain
      bothOmissionsCandidate.holds eitherOmissionCandidate.holds := by
  refine ⟨{
    discoveredThreat := true
    timelyNotice := true
    appropriateMeasures := false
    causalIncrease := 20
  }, ?_⟩
  simp [dutyDomain, dutiesRequired,
    bothOmissionsCandidate, eitherOmissionCandidate]

/-- 未核验的两个解释候选均不得进入现行可接受规则集。 -/
theorem candidates_not_current :
    bothOmissionsCandidate.isCurrent = false ∧
    eitherOmissionCandidate.isCurrent = false := by
  constructor <;> rfl

/-! ## 边界及非空见证 -/

/-- 已经发现风险但尚未失败，义务和风险分担状态不同。 -/
theorem pre_failure_witness :
    let c : Case := {
      insurmountable := true
      discoveredThreat := true
    }
    riskRoute c = .outside ∧ dutiesRequired c = true := by
  decide

/-- 研发失败但没有技术困难与失败的因果联系，不进入第1款。 -/
theorem unrelated_failure_witness :
    riskRoute {
      insurmountable := true
      causedFailure := false
      outcome := .totalFailure
    } = .outside := by
  decide

/-- 两项义务均未履行、有其他扩损，但不存在因果扩损。 -/
theorem omission_without_causation_witness :
    liability {
      discoveredThreat := true
      timelyNotice := false
      appropriateMeasures := false
      baseLoss := 100
      otherIncrease := 50
      causalIncrease := 0
    } = .notEstablished := by
  decide

/-- 总损失170分，仅确认有因果联系的扩大损失20分。 -/
theorem enlarged_loss_only_witness :
    let c : Case := {
      insurmountable := true
      causedFailure := true
      outcome := .partialFailure
      discoveredThreat := true
      timelyNotice := false
      appropriateMeasures := false
      baseLoss := 100
      otherIncrease := 50
      causalIncrease := 20
    }
    totalLoss c = 170 ∧
    riskRoute c = .reasonableSharing ∧
    liability c = .pay 20 := by
  decide

/-- 两种单项未履责方向均保留复核，不擅自确认或排除责任。 -/
theorem both_mixed_directions_witness :
    liability {
      discoveredThreat := true
      timelyNotice := true
      appropriateMeasures := false
      causalIncrease := 20
    } = .requiresReview ∧
    liability {
      discoveredThreat := true
      timelyNotice := false
      appropriateMeasures := true
      causalIncrease := 20
    } = .requiresReview := by
  decide

/-! ## NormVerify 类型化法条锚定与投影 -/

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive DevelopmentRiskNormClause where
  | art858p1Cond
  | art858p1Rule
  | art858p2Cond
  | art858p2Duty
  | art858p2EnlargedLoss
  deriving DecidableEq, Repr

@[legal_model]
def art858P1RuleModel :
    LegalModel
      ((Case → Bool) × (Case → RiskRoute) ×
       (Case → (Nat → Nat → Prop) → Nat → Nat → Prop)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 858, "1"⟩,
      "技术开发合同履行过程中，因出现无法克服的技术困难，致使研究开发失败或者部分失败的，该风险由当事人约定；没有约定或者约定不明确，依据本法第五百一十条的规定仍不能确定的，风险由当事人合理分担。"⟩
    "第858条第1款规定技术开发失败或部分失败时由当事人约定、依第510条补充及合理分担的风险分担规则。"
    "对应本模块 riskApplies、riskRoute 与 reasonableAllocation。"
    (riskApplies, riskRoute, reasonableAllocation)

@[legal_model]
def art858P2RuleModel :
    LegalModel
      ((Case → Bool) × (Case → Liability) × (Case → Nat) × (Case → Prop) ×
       Candidate Case × Candidate Case) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 858, "2"⟩,
      "当事人一方发现前款规定的可能致使研究开发失败或者部分失败的情形时，应当及时通知另一方并采取适当措施减少损失；没有及时通知并采取适当措施，致使损失扩大的，应当就扩大的损失承担责任。"⟩
    "第858条第2款规定发现研发失败风险时的及时通知减损义务、扩大损失责任及单项未履责多解释对照。"
    "对应本模块 dutiesRequired、liability、totalLoss、dutyDomain 与双候选解释。"
    (dutiesRequired, liability, totalLoss, dutyDomain, bothOmissionsCandidate, eitherOmissionCandidate)

@[legal_model]
def art858P1Clauses : LegalModel (List DevelopmentRiskNormClause) :=
  art858P1RuleModel.withExpected [.art858p1Cond, .art858p1Rule]
    "第858条第1款技术开发风险分担条款。"
    "对应全国库第858条第1款规范记录。"

@[legal_model]
def art858P1Mapping : EnumerationMapping art858P1Clauses :=
  art858P1Clauses.mapAtoms
    [("技术开发合同履行过程中，因出现无法克服的技术困难，致使研究开发失败或者部分失败的", .art858p1Cond),
     ("该风险由当事人约定；没有约定或者约定不明确，依据本法第五百一十条的规定仍不能确定的，风险由当事人合理分担", .art858p1Rule)]

@[norm_projection]
def art858P1Projection : EnumerationProjection art858P1Clauses :=
  art858P1Mapping.statement .other "当事人"
    (prerequisites := ["技术开发合同履行过程中，因出现无法克服的技术困难，致使研究开发失败或者部分失败"])
    (decode := fun text => do
      let core ← art858P1Mapping.decodeWrapped "该" "" text
      let cond ← art858P1Mapping.decode "技术开发合同履行过程中，因出现无法克服的技术困难，致使研究开发失败或者部分失败的"
      return cond ++ core)
    (variants := [(fun t => t.replace "合理分担" "全部由受托人承担", none)])
    (wrongActors := ["第三人"])

@[legal_model]
def art858P2Clauses : LegalModel (List DevelopmentRiskNormClause) :=
  art858P2RuleModel.withExpected [.art858p2Cond, .art858p2Duty, .art858p2EnlargedLoss]
    "第858条第2款发现风险情形及时通知减损义务与扩大损失责任条款。"
    "对应全国库第858条第2款义务记录。"

@[legal_model]
def art858P2Mapping : EnumerationMapping art858P2Clauses :=
  art858P2Clauses.mapAtoms
    [("当事人一方发现前款规定的可能致使研究开发失败或者部分失败的情形时", .art858p2Cond),
     ("应当及时通知另一方并采取适当措施减少损失", .art858p2Duty),
     ("没有及时通知并采取适当措施，致使损失扩大的，应当就扩大的损失承担责任", .art858p2EnlargedLoss)]

@[norm_projection]
def art858P2Projection : EnumerationProjection art858P2Clauses :=
  art858P2Mapping.statement .duty "当事人一方"
    (prerequisites := ["发现可能致使研究开发失败或者部分失败的情形"])
    (proceduralTiming := some "发现时")
    (decode := fun text => do
      let core ← art858P2Mapping.decodeWrapped "应当" "" text
      let cond ← art858P2Mapping.decode "当事人一方发现前款规定的可能致使研究开发失败或者部分失败的情形时"
      let tail ← art858P2Mapping.decode "没有及时通知并采取适当措施，致使损失扩大的，应当就扩大的损失承担责任"
      return cond ++ core ++ tail)
    (variants := [(fun t => t.replace "及时通知另一方" "隐瞒不通知另一方", none)])
    (wrongActors := ["第三人"])

end CnLaw.Semantics.DevelopmentRisk
