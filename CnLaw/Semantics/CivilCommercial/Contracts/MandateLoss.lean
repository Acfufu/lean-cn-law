import Std
import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 民法典第929—930条：委托合同双方的损失赔偿

法源：《中华人民共和国民法典》，2020年5月28日通过，
2021年1月1日起施行，第929条两款及第930条。
官方全文：https://www.court.gov.cn/zixun/xiangqing/233181.html
库内语料：corpus/civil_code_contracts.md。

相关规范：《最高人民法院关于适用〈中华人民共和国民法典〉
合同编通则若干问题的解释》，法释〔2023〕13号，
2023年12月5日起施行，第63条。
https://www.court.gov.cn/zixun/xiangqing/419382.html

分别核验：
1. 第929条第1款：有偿与无偿委托的不同过错门槛；
2. 第929条第2款：超越权限造成委托人损失；
3. 第930条：受托人处理委托事务时，因不可归责于自己的
   事由受到损失，向委托人请求赔偿。

适用域：委托合同关系及相关事实已经依法查明。
布尔值 false 表示对应事实已经否定，不表示缺证。
过错程度、权限范围、因果关系及可归责性均由外部核定。

金额以整数分表示，每个输入对应一项已经识别的损失。
同一项委托人损失即使同时符合两款，也不重复计算。
输出为本条路径下确认的损失金额，不是最终裁判金额。
零金额或负金额不产生正额赔偿请求。

不自动推定过错、因果关系或不可归责性；
不将不可归责于受托人等同于委托人存在过错；
不自动抵销双方请求，不判断第三人责任。
一般损害赔偿范围、减损、过失相抵等另行核定。
-/

namespace CnLaw.Semantics.MandateLoss

/-- 委托合同的有偿与无偿性质。 -/
@[legal_model, legal_non_action]
inductive MandateKind where
  | paid
  | gratuitous
  deriving Repr, DecidableEq

/-- 第929条第1款作用域内已经核定的过错程度。 -/
@[legal_auxiliary "第929条第1款过错程度分层载体：含无过错与普通过失分类"]
inductive FaultDegree where
  | none
  | ordinary
  | gross
  | intentional
  deriving Repr, DecidableEq

/-- 委托人向受托人请求赔偿的单项损失事实。 -/
@[legal_model]
structure PrincipalLoss where
  kind : MandateKind
  agentFault : FaultDegree
  faultCausedLoss : Bool
  exceededAuthority : Bool
  excessCausedLoss : Bool
  lossCents : Int
  deriving Repr, DecidableEq

/-- 受托人向委托人请求赔偿的单项损失事实。
    不可归责与该事由致损分别核定。 -/
@[legal_model]
structure AgentLoss where
  handlingMandate : Bool
  causeNotAttributableToAgent : Bool
  eventCausedLoss : Bool
  lossCents : Int
  deriving Repr, DecidableEq

/-- 有偿委托包括普通、重大过失及故意；
    无偿委托限于重大过失或者故意。 -/
@[legal_model]
def faultQualifies : MandateKind → FaultDegree → Bool
  | _, .none => false
  | .paid, .ordinary => true
  | .gratuitous, .ordinary => false
  | _, .gross => true
  | _, .intentional => true

/-- 第929条第1款的过错及致损基础。 -/
@[legal_model]
def faultBasis (c : PrincipalLoss) : Bool :=
  faultQualifies c.kind c.agentFault && c.faultCausedLoss

/-- 第929条第2款独立的越权致损基础。
    不重复引入第1款的过错程度门槛。 -/
@[legal_model]
def excessBasis (c : PrincipalLoss) : Bool :=
  c.exceededAuthority && c.excessCausedLoss

/-- 委托人赔偿请求：存在正额损失且至少一条路径成立。 -/
@[legal_model]
def principalEligible (c : PrincipalLoss) : Bool :=
  decide (0 < c.lossCents) && (faultBasis c || excessBasis c)

/-- 受托人赔偿请求：处理委托事务、不可归责事由及其
    致损关系均已确认，并存在正额损失。 -/
@[legal_model]
def agentEligible (c : AgentLoss) : Bool :=
  decide (0 < c.lossCents) &&
    c.handlingMandate &&
    c.causeNotAttributableToAgent &&
    c.eventCausedLoss

/-- 第929条下同一损失仅计算一次。 -/
@[legal_model]
def principalClaimCents (c : PrincipalLoss) : Int :=
  if principalEligible c then c.lossCents else 0

/-- 第930条下受托人的独立损失请求金额。 -/
@[legal_model]
def agentClaimCents (c : AgentLoss) : Int :=
  if agentEligible c then c.lossCents else 0

/-- 两方向并列输出，既不合并也不自动抵销。 -/
@[legal_model]
def evaluate (p : PrincipalLoss) (a : AgentLoss) : Int × Int :=
  (principalClaimCents p, agentClaimCents a)

-- ============================================================
-- 一、第929条第1款：过错门槛
-- ============================================================

/-- 完整刻画有偿与无偿委托的过错门槛。 -/
theorem fault_qualifies_iff (k : MandateKind) (f : FaultDegree) :
    faultQualifies k f = true ↔
      (k = .paid ∧ f = .ordinary) ∨
      f = .gross ∨ f = .intentional := by
  cases k <;> cases f <;> decide

theorem paid_fault_iff (f : FaultDegree) :
    faultQualifies .paid f = true ↔ f ≠ .none := by
  cases f <;> decide

theorem gratuitous_fault_iff (f : FaultDegree) :
    faultQualifies .gratuitous f = true ↔
      f = .gross ∨ f = .intentional := by
  cases f <;> decide

/-- 过错达到门槛并不能代替过错致损因果关系。 -/
theorem fault_basis_iff (c : PrincipalLoss) :
    faultBasis c = true ↔
      ((c.kind = .paid ∧ c.agentFault = .ordinary) ∨
        c.agentFault = .gross ∨ c.agentFault = .intentional) ∧
      c.faultCausedLoss = true := by
  simp [faultBasis, Bool.and_eq_true, fault_qualifies_iff]

theorem fault_without_causation (c : PrincipalLoss)
    (h : c.faultCausedLoss = false) :
    faultBasis c = false := by
  simp [faultBasis, h]

-- ============================================================
-- 二、第929条第2款：独立越权路径
-- ============================================================

theorem excess_basis_iff (c : PrincipalLoss) :
    excessBasis c = true ↔
      c.exceededAuthority = true ∧ c.excessCausedLoss = true := by
  simp [excessBasis, Bool.and_eq_true]

/-- 越权路径不受合同有偿性及第1款过错程度变化影响。 -/
theorem excess_independent_of_fault_threshold
    (c : PrincipalLoss) (k : MandateKind)
    (f : FaultDegree) (causal : Bool) :
    excessBasis
      { c with kind := k, agentFault := f, faultCausedLoss := causal } =
      excessBasis c := by
  rfl

/-- 第1款路径不由越权及越权致损事实决定。 -/
theorem fault_independent_of_excess
    (c : PrincipalLoss) (exceeded causal : Bool) :
    faultBasis
      { c with exceededAuthority := exceeded, excessCausedLoss := causal } =
      faultBasis c := by
  rfl

theorem excess_without_causation (c : PrincipalLoss)
    (h : c.excessCausedLoss = false) :
    excessBasis c = false := by
  simp [excessBasis, h]

theorem no_excess_no_excess_basis (c : PrincipalLoss)
    (h : c.exceededAuthority = false) :
    excessBasis c = false := by
  simp [excessBasis, h]

-- ============================================================
-- 三、第929条两款的完整请求资格及金额
-- ============================================================

/-- 第929条代表定理：正额损失与两款独立致损路径的
    完整充要条件。 -/
theorem article929_iff (c : PrincipalLoss) :
    principalEligible c = true ↔
      0 < c.lossCents ∧
      ((((c.kind = .paid ∧ c.agentFault = .ordinary) ∨
          c.agentFault = .gross ∨ c.agentFault = .intentional) ∧
        c.faultCausedLoss = true) ∨
       (c.exceededAuthority = true ∧ c.excessCausedLoss = true)) := by
  simp [principalEligible, Bool.and_eq_true, Bool.or_eq_true,
    fault_basis_iff, excess_basis_iff]

/-- 任一路径成立且有正额损失，即确认该项损失金额。 -/
theorem principal_amount_when_eligible (c : PrincipalLoss)
    (h : principalEligible c = true) :
    principalClaimCents c = c.lossCents := by
  simp [principalClaimCents, h]

theorem principal_amount_when_ineligible (c : PrincipalLoss)
    (h : principalEligible c = false) :
    principalClaimCents c = 0 := by
  simp [principalClaimCents, h]

/-- 在另一路径任意取值时，越权致损仍足以确认请求。 -/
theorem causal_excess_sufficient (c : PrincipalLoss)
    (hl : 0 < c.lossCents)
    (he : c.exceededAuthority = true)
    (hc : c.excessCausedLoss = true) :
    principalClaimCents c = c.lossCents := by
  simp [principalClaimCents, principalEligible, excessBasis,
    hl, he, hc]

/-- 在越权路径任意取值时，符合第1款也足以确认请求。 -/
theorem causal_qualifying_fault_sufficient (c : PrincipalLoss)
    (hl : 0 < c.lossCents)
    (hf : faultQualifies c.kind c.agentFault = true)
    (hc : c.faultCausedLoss = true) :
    principalClaimCents c = c.lossCents := by
  simp [principalClaimCents, principalEligible, faultBasis,
    hl, hf, hc]

/-- 同一项损失同时满足两款时不叠加赔偿金额。 -/
theorem overlapping_bases_no_double_count (c : PrincipalLoss)
    (hl : 0 < c.lossCents)
    (hf : faultBasis c = true)
    (he : excessBasis c = true) :
    principalClaimCents c = c.lossCents := by
  simp [principalClaimCents, principalEligible, hl, hf, he]

/-- 两条因果关系均不存在时，即使存在过错和越权，
    仍不能依第929条确认该项损失。 -/
theorem principal_no_causation_no_claim (c : PrincipalLoss)
    (hf : c.faultCausedLoss = false)
    (he : c.excessCausedLoss = false) :
    principalClaimCents c = 0 := by
  simp [principalClaimCents, principalEligible,
    faultBasis, excessBasis, hf, he]

/-- 零额及负额输入不产生正额请求。 -/
theorem principal_nonpositive_loss (c : PrincipalLoss)
    (h : c.lossCents ≤ 0) :
    principalClaimCents c = 0 := by
  have hn : ¬ 0 < c.lossCents := by omega
  simp [principalClaimCents, principalEligible, hn]

/-- 金额永不为负；对于合法非负损失，不超过输入金额。 -/
theorem principal_amount_bounds (c : PrincipalLoss) :
    0 ≤ principalClaimCents c ∧
      (0 ≤ c.lossCents → principalClaimCents c ≤ c.lossCents) := by
  by_cases h : principalEligible c = true
  · have hp : 0 < c.lossCents := ((article929_iff c).mp h).1
    rw [principal_amount_when_eligible c h]
    constructor
    · omega
    · intro _
      exact Int.le_refl _
  · simp [principalClaimCents, h]

-- ============================================================
-- 四、第930条：受托人的反向损失请求
-- ============================================================

/-- 第930条代表定理：四个要件缺一不可。
    不增加委托人有过错或者合同有偿的条件。 -/
theorem article930_iff (c : AgentLoss) :
    agentEligible c = true ↔
      0 < c.lossCents ∧
      c.handlingMandate = true ∧
      c.causeNotAttributableToAgent = true ∧
      c.eventCausedLoss = true := by
  simp [agentEligible, Bool.and_eq_true, and_assoc]

theorem agent_amount_when_eligible (c : AgentLoss)
    (h : agentEligible c = true) :
    agentClaimCents c = c.lossCents := by
  simp [agentClaimCents, h]

theorem agent_amount_when_ineligible (c : AgentLoss)
    (h : agentEligible c = false) :
    agentClaimCents c = 0 := by
  simp [agentClaimCents, h]

/-- 不可归责事由成立、发生损失且有因果关系时，
    不需要另行输入委托人的过错。 -/
theorem nonattributable_event_sufficient (c : AgentLoss)
    (hl : 0 < c.lossCents)
    (hh : c.handlingMandate = true)
    (hn : c.causeNotAttributableToAgent = true)
    (hc : c.eventCausedLoss = true) :
    agentClaimCents c = c.lossCents := by
  simp [agentClaimCents, agentEligible, hl, hh, hn, hc]

theorem agent_outside_handling_no_claim (c : AgentLoss)
    (h : c.handlingMandate = false) :
    agentClaimCents c = 0 := by
  simp [agentClaimCents, agentEligible, h]

theorem attributable_to_agent_no_claim (c : AgentLoss)
    (h : c.causeNotAttributableToAgent = false) :
    agentClaimCents c = 0 := by
  simp [agentClaimCents, agentEligible, h]

/-- 存在不可归责事由不等于该事由造成了损失。 -/
theorem agent_no_causation_no_claim (c : AgentLoss)
    (h : c.eventCausedLoss = false) :
    agentClaimCents c = 0 := by
  simp [agentClaimCents, agentEligible, h]

theorem agent_nonpositive_loss (c : AgentLoss)
    (h : c.lossCents ≤ 0) :
    agentClaimCents c = 0 := by
  have hn : ¬ 0 < c.lossCents := by omega
  simp [agentClaimCents, agentEligible, hn]

theorem agent_amount_bounds (c : AgentLoss) :
    0 ≤ agentClaimCents c ∧
      (0 ≤ c.lossCents → agentClaimCents c ≤ c.lossCents) := by
  by_cases h : agentEligible c = true
  · have hp : 0 < c.lossCents := ((article930_iff c).mp h).1
    rw [agent_amount_when_eligible c h]
    constructor
    · omega
    · intro _
      exact Int.le_refl _
  · simp [agentClaimCents, h]

-- ============================================================
-- 五、双方请求相互独立
-- ============================================================

theorem principal_independent_of_agent_loss
    (p : PrincipalLoss) (a b : AgentLoss) :
    (evaluate p a).1 = (evaluate p b).1 := by
  rfl

theorem agent_independent_of_principal_loss
    (p q : PrincipalLoss) (a : AgentLoss) :
    (evaluate p a).2 = (evaluate q a).2 := by
  rfl

/-- 两个请求均成立时，分别保留各自金额。 -/
theorem simultaneous_claims_not_offset
    (p : PrincipalLoss) (a : AgentLoss)
    (hp : principalEligible p = true)
    (ha : agentEligible a = true) :
    evaluate p a = (p.lossCents, a.lossCents) := by
  simp [evaluate, principalClaimCents, agentClaimCents, hp, ha]

-- ============================================================
-- 六、非空全称见证及边界反例
-- ============================================================

@[legal_auxiliary "非空全称见证过错案情构造夹具"]
def ordinaryCase (k : MandateKind) (n : Int) : PrincipalLoss :=
  ⟨k, .ordinary, true, false, false, n⟩

@[legal_auxiliary "非空全称见证越权案情构造夹具"]
def excessCase (k : MandateKind) (n : Int) : PrincipalLoss :=
  ⟨k, .none, false, true, true, n⟩

@[legal_auxiliary "非空全称见证反向求偿案情构造夹具"]
def reverseCase (n : Int) : AgentLoss :=
  ⟨true, true, true, n⟩

/-- 任意正额损失，仅改变有偿性质即切换普通
    过失路径；不借助越权。 -/
theorem ordinary_negligence_paid_switch (n : Int)
    (h : 0 < n) :
    principalClaimCents (ordinaryCase .paid n) = n ∧
    principalClaimCents (ordinaryCase .gratuitous n) = 0 := by
  simp [ordinaryCase, principalClaimCents, principalEligible,
    faultBasis, excessBasis, faultQualifies, h]

/-- 对任意正额损失和委托性质，重大过失与故意
    在具备因果关系时均通过第1款门槛。 -/
theorem serious_fault_both_contract_kinds
    (k : MandateKind) (n : Int) (h : 0 < n) :
    principalClaimCents
      { ordinaryCase k n with agentFault := .gross } = n ∧
    principalClaimCents
      { ordinaryCase k n with agentFault := .intentional } = n := by
  cases k <;>
    simp [ordinaryCase, principalClaimCents, principalEligible,
      faultBasis, excessBasis, faultQualifies, h]

/-- 第2款独立路径的非空见证：
    无第1款过错时，越权致损仍产生请求。 -/
theorem excess_without_fault_witness
    (k : MandateKind) (n : Int) (h : 0 < n) :
    faultBasis (excessCase k n) = false ∧
    excessBasis (excessCase k n) = true ∧
    principalClaimCents (excessCase k n) = n := by
  cases k <;>
    simp [excessCase, faultBasis, excessBasis, faultQualifies,
      principalClaimCents, principalEligible, h]

/-- 存在越权但该行为没有造成损失的反例族。 -/
theorem excess_noncausal_counterexample
    (k : MandateKind) (n : Int) :
    principalClaimCents
      { excessCase k n with excessCausedLoss := false } = 0 := by
  cases k <;>
    simp [excessCase, principalClaimCents, principalEligible,
      faultBasis, excessBasis, faultQualifies]

/-- 第930条非空见证及单因素边界：
    正常成立、事由可归责、无因果、不在处理事务中。 -/
theorem reverse_claim_single_factor_boundaries
    (n : Int) (h : 0 < n) :
    agentClaimCents (reverseCase n) = n ∧
    agentClaimCents
      { reverseCase n with causeNotAttributableToAgent := false } = 0 ∧
    agentClaimCents
      { reverseCase n with eventCausedLoss := false } = 0 ∧
    agentClaimCents
      { reverseCase n with handlingMandate := false } = 0 := by
  simp [reverseCase, agentClaimCents, agentEligible, h]

/-- 两方向同时成立的非空全称见证。
    两项损失属于不同主体及各自的致损事由。 -/
theorem simultaneous_positive_claims_witness
    (n m : Int) (hn : 0 < n) (hm : 0 < m) :
    evaluate (excessCase .gratuitous n) (reverseCase m) = (n, m) := by
  simp [evaluate, excessCase, reverseCase,
    principalClaimCents, principalEligible, faultBasis,
    excessBasis, faultQualifies, agentClaimCents, agentEligible,
    hn, hm]

/-- 金额临界点：负一分、零分、一分。 -/
theorem principal_cent_boundaries (k : MandateKind) :
    principalClaimCents (excessCase k (-1)) = 0 ∧
    principalClaimCents (excessCase k 0) = 0 ∧
    principalClaimCents (excessCase k 1) = 1 := by
  cases k <;> decide

theorem agent_cent_boundaries :
    agentClaimCents (reverseCase (-1)) = 0 ∧
    agentClaimCents (reverseCase 0) = 0 ∧
    agentClaimCents (reverseCase 1) = 1 := by
  decide

/-! ## NormVerify 类型化法条锚定与投影 -/

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive MandateLossNormClause where
  | art929p1PaidCond
  | art929p1PaidRight
  | art929p1GratCond
  | art929p1GratRight
  | art929p2Cond
  | art929p2Duty
  | art930Cond
  | art930Right
  deriving DecidableEq, Repr

@[legal_model]
def art929P1MandateKindModel : LegalModel (List MandateKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 929, "1"⟩,
      "有偿的委托合同，因受托人的过错造成委托人损失的，委托人可以请求赔偿损失。无偿的委托合同，因受托人的故意或者重大过失造成委托人损失的，委托人可以请求赔偿损失。"⟩
    "第929条第1款区分有偿的委托合同与无偿的委托合同两类委托性质。"
    "对应 MandateKind 枚举的法定列举范围。"
    [.paid, .gratuitous]

@[legal_model]
def art929P1MandateKindMapping : EnumerationMapping art929P1MandateKindModel :=
  art929P1MandateKindModel.mapAtoms
    [("有偿的委托合同", .paid),
     ("无偿的委托合同", .gratuitous)]

@[legal_model]
def art929P1PaidRuleModel :
    LegalModel
      ((MandateKind → FaultDegree → Bool) × (PrincipalLoss → Bool) ×
       (PrincipalLoss → Bool) × (PrincipalLoss → Int)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 929, "1"⟩,
      "有偿的委托合同，因受托人的过错造成委托人损失的，委托人可以请求赔偿损失。"⟩
    "第929条第1款第1句规定有偿委托合同因受托人过错造成委托人损失时委托人的赔偿请求权。"
    "对应本模块 faultQualifies、faultBasis、principalEligible 与 principalClaimCents。"
    (faultQualifies, faultBasis, principalEligible, principalClaimCents)

@[legal_model]
def art929P1GratuitousRuleModel :
    LegalModel ((MandateKind → FaultDegree → Bool) × (PrincipalLoss → Bool)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 929, "1"⟩,
      "无偿的委托合同，因受托人的故意或者重大过失造成委托人损失的，委托人可以请求赔偿损失。"⟩
    "第929条第1款第2句规定无偿委托合同因受托人故意或重大过失造成委托人损失时委托人的赔偿请求权。"
    "对应本模块 faultQualifies 与 faultBasis。"
    (faultQualifies, faultBasis)

@[legal_model]
def art929P2RuleModel :
    LegalModel ((PrincipalLoss → Bool) × (PrincipalLoss → Int)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 929, "2"⟩,
      "受托人超越权限造成委托人损失的，应当赔偿损失。"⟩
    "第929条第2款规定受托人超越权限造成委托人损失时的赔偿义务。"
    "对应本模块 excessBasis 与 principalClaimCents。"
    (excessBasis, principalClaimCents)

@[legal_model]
def art930RuleModel :
    LegalModel ((AgentLoss → Bool) × (AgentLoss → Int) × (PrincipalLoss → AgentLoss → Int × Int)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 930, "1"⟩,
      "受托人处理委托事务时，因不可归责于自己的事由受到损失的，可以向委托人请求赔偿损失。"⟩
    "第930条规定受托人处理委托事务因不可归责事由受损时向委托人请求赔偿的权利。"
    "对应本模块 agentEligible、agentClaimCents 与 evaluate。"
    (agentEligible, agentClaimCents, evaluate)

@[legal_model]
def art929P1PaidClauses : LegalModel (List MandateLossNormClause) :=
  art929P1PaidRuleModel.withExpected [.art929p1PaidCond, .art929p1PaidRight]
    "第929条第1款第1句有偿委托过错赔偿请求权条款。"
    "对应全国库第929条第1款第1条权利记录。"

@[legal_model]
def art929P1PaidMapping : EnumerationMapping art929P1PaidClauses :=
  art929P1PaidClauses.mapAtoms
    [("有偿的委托合同，因受托人的过错造成委托人损失的", .art929p1PaidCond),
     ("委托人可以请求赔偿损失", .art929p1PaidRight)]

@[norm_projection]
def art929P1PaidProjection : EnumerationProjection art929P1PaidClauses :=
  art929P1PaidMapping.statement .right "委托人"
    (prerequisites := ["有偿的委托合同", "因受托人的过错造成委托人损失"])
    (decode := fun text => do
      let core ← art929P1PaidMapping.decodeWrapped "委托人可以" "" text
      let cond ← art929P1PaidMapping.decode "有偿的委托合同，因受托人的过错造成委托人损失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "请求赔偿损失" "免除受托人赔偿责任", none)])
    (wrongActors := ["受托人"])

@[legal_model]
def art929P1GratuitousClauses : LegalModel (List MandateLossNormClause) :=
  art929P1GratuitousRuleModel.withExpected [.art929p1GratCond, .art929p1GratRight]
    "第929条第1款第2句无偿委托故意或重大过失赔偿请求权条款。"
    "对应全国库第929条第1款第2条权利记录。"

@[legal_model]
def art929P1GratuitousMapping : EnumerationMapping art929P1GratuitousClauses :=
  art929P1GratuitousClauses.mapAtoms
    [("无偿的委托合同，因受托人的故意或者重大过失造成委托人损失的", .art929p1GratCond),
     ("委托人可以请求赔偿损失", .art929p1GratRight)]

@[norm_projection]
def art929P1GratuitousProjection : EnumerationProjection art929P1GratuitousClauses :=
  art929P1GratuitousMapping.statement .right "委托人"
    (prerequisites := ["无偿的委托合同", "因受托人的故意或者重大过失造成委托人损失"])
    (decode := fun text => do
      let core ← art929P1GratuitousMapping.decodeWrapped "委托人可以" "" text
      let cond ← art929P1GratuitousMapping.decode "无偿的委托合同，因受托人的故意或者重大过失造成委托人损失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "请求赔偿损失" "免除受托人赔偿责任", none)])
    (wrongActors := ["受托人"])

@[legal_model]
def art929P2Clauses : LegalModel (List MandateLossNormClause) :=
  art929P2RuleModel.withExpected [.art929p2Cond, .art929p2Duty]
    "第929条第2款受托人越权致损赔偿责任条款。"
    "对应全国库第929条第2款义务记录。"

@[legal_model]
def art929P2Mapping : EnumerationMapping art929P2Clauses :=
  art929P2Clauses.mapAtoms
    [("受托人超越权限造成委托人损失的", .art929p2Cond),
     ("应当赔偿损失", .art929p2Duty)]

@[norm_projection]
def art929P2Projection : EnumerationProjection art929P2Clauses :=
  art929P2Mapping.statement .duty "受托人"
    (prerequisites := ["受托人超越权限造成委托人损失"])
    (decode := fun text => do
      let core ← art929P2Mapping.decodeWrapped "应当" "" text
      let cond ← art929P2Mapping.decode "受托人超越权限造成委托人损失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "赔偿损失" "免除赔偿责任", none)])
    (wrongActors := ["委托人"])

@[legal_model]
def art930Clauses : LegalModel (List MandateLossNormClause) :=
  art930RuleModel.withExpected [.art930Cond, .art930Right]
    "第930条受托人不可归责受损赔偿请求权条款。"
    "对应全国库第930条第1款权利记录。"

@[legal_model]
def art930Mapping : EnumerationMapping art930Clauses :=
  art930Clauses.mapAtoms
    [("受托人处理委托事务时，因不可归责于自己的事由受到损失的", .art930Cond),
     ("可以向委托人请求赔偿损失", .art930Right)]

@[norm_projection]
def art930Projection : EnumerationProjection art930Clauses :=
  art930Mapping.statement .right "受托人"
    (prerequisites := ["受托人处理委托事务时，因不可归责于自己的事由受到损失"])
    (decode := fun text => do
      let core ← art930Mapping.decodeWrapped "可以" "" text
      let cond ← art930Mapping.decode "受托人处理委托事务时，因不可归责于自己的事由受到损失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "请求赔偿损失" "自行承担全部损失", none)])
    (wrongActors := ["委托人"])

end CnLaw.Semantics.MandateLoss
