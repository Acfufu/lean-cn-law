import Std
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 融资租赁物收回后的价值返还与不能返还时的合理补偿

依据：《中华人民共和国民法典》第758条第1、2款。
2020年5月28日通过，2021年1月1日起施行。

金额采用非负整数分。已支付大部分租金、无力支付剩余租金、
解除及收回的因果关系、其他费用的合法范围、租赁物价值，
均以外部依法核定的事实为输入。

仅评价第758条的请求权，不代替合同解除合法性审查，
不推定所有权已经转移，不预设合理补偿金额。
-/

namespace CnLaw.Semantics.FinanceLeaseResidual

/-- 约定的租期届满归属，而非当前所有权。 -/
@[legal_model, legal_non_action]
inductive EndOwnership where
  | lessee
  | lessor
  | undetermined
  deriving DecidableEq, Repr

attribute [legal_auxiliary "归属约定尚未查明的证据状态，非第758条明列归属主体"] EndOwnership.undetermined

/--
第758条的事实输入。
布尔值 true 表示相应事实已经确认；
false 表示未确认成立，不区分反证与证据不足。
金额字段均为已经核定的非负整数分。
-/
@[legal_model]
structure Case where
  endOwner : EndOwnership
  mostRentPaid : Bool := false
  unableToPayRemaining : Bool := false
  terminatedBecauseUnable : Bool := false
  recoveredFollowingTermination : Bool := false
  unpaidRent : Nat := 0
  otherFees : Nat := 0
  recoveredValue : Nat := 0
  cannotReturn : Bool := false
  damageCaused : Bool := false
  lossCaused : Bool := false
  accessionCaused : Bool := false
  mixingCaused : Bool := false
  deriving Repr

/-- 欠付租金与依法核定的其他费用之和。 -/
@[legal_model]
def debt (c : Case) : Nat :=
  c.unpaidRent + c.otherFees

/--
第758条第1款的非金额要件。
terminatedBecauseUnable 表示出租人因此解除合同；
recoveredFollowingTermination 表示出租人据此实际收回租赁物。
-/
@[legal_model]
def RefundGate (c : Case) : Prop :=
  c.endOwner = .lessee ∧
  c.mostRentPaid = true ∧
  c.unableToPayRemaining = true ∧
  c.terminatedBecauseUnable = true ∧
  c.recoveredFollowingTermination = true

/-- 第758条第1款的返还请求权要件。 -/
@[legal_model]
def RefundRight (c : Case) : Prop :=
  RefundGate c ∧ debt c < c.recoveredValue

instance (c : Case) : Decidable (RefundRight c) := by
  unfold RefundRight RefundGate
  infer_instance

/--
相应返还的正差额模型。
some 表示已满足本款请求权要件及其相应金额；
none 表示本款请求权未获确认，并非实际返还零元。
-/
@[legal_model]
def refund (c : Case) : Option Nat :=
  if RefundRight c then
    some (c.recoveredValue - debt c)
  else
    none

/-- 第758条第1款：请求金额与权利要件的充要关系。 -/
theorem refund_some_iff (c : Case) (amount : Nat) :
    refund c = some amount ↔
      RefundRight c ∧ c.recoveredValue - debt c = amount := by
  by_cases h : RefundRight c
  · simp [refund, h]
  · simp [refund, h]

/-- 第758条第1款：未确认返还请求权的完整边界。 -/
theorem refund_none_iff (c : Case) :
    refund c = none ↔ ¬ RefundRight c := by
  by_cases h : RefundRight c <;> simp [refund, h]

/-- 第758条第1款：全部法定要件与存在返还金额的充要关系。 -/
theorem refund_available_iff (c : Case) :
    (∃ amount : Nat, refund c = some amount) ↔
      c.endOwner = .lessee ∧
      c.mostRentPaid = true ∧
      c.unableToPayRemaining = true ∧
      c.terminatedBecauseUnable = true ∧
      c.recoveredFollowingTermination = true ∧
      c.unpaidRent + c.otherFees < c.recoveredValue := by
  constructor
  · rintro ⟨amount, h⟩
    have hr := ((refund_some_iff c amount).mp h).1
    simpa [RefundRight, RefundGate, debt, and_assoc] using hr
  · intro h
    have hr : RefundRight c := by
      simpa [RefundRight, RefundGate, debt, and_assoc] using h
    exact ⟨c.recoveredValue - debt c,
      (refund_some_iff c _).mpr ⟨hr, rfl⟩⟩

/-- 第758条第1款：返还金额严格为正，且与全部扣除项精确平衡。 -/
theorem refund_positive_and_balanced
    (c : Case) (amount : Nat)
    (h : refund c = some amount) :
    0 < amount ∧
      amount + c.unpaidRent + c.otherFees = c.recoveredValue := by
  have hr := (refund_some_iff c amount).mp h
  have hlt : debt c < c.recoveredValue := hr.1.2
  have heq : c.recoveredValue - debt c = amount := hr.2
  unfold debt at hlt heq
  omega

/-- 第758条第1款：价值不超过欠租与其他费用时不触发。 -/
theorem refund_at_or_below_debt (c : Case)
    (h : c.recoveredValue ≤ debt c) :
    refund c = none := by
  apply (refund_none_iff c).mpr
  intro hr
  have hlt : debt c < c.recoveredValue := hr.2
  omega

/-- 第758条第1款：等值不满足严格超过条件。 -/
theorem refund_at_equality (c : Case)
    (h : c.recoveredValue = debt c) :
    refund c = none := by
  apply refund_at_or_below_debt
  omega

/-- 第758条第1款：其他要件成立，超过一分即产生一分返还请求。 -/
theorem refund_one_cent_above (c : Case)
    (hg : RefundGate c)
    (hv : c.recoveredValue = debt c + 1) :
    refund c = some 1 := by
  apply (refund_some_iff c 1).mpr
  constructor
  · exact ⟨hg, by omega⟩
  · omega

/-- 第758条第1款：其他任何非金额要件缺失均不能仅凭正差额触发。 -/
theorem refund_missing_gate (c : Case)
    (h : ¬ RefundGate c) :
    refund c = none := by
  exact (refund_none_iff c).mpr (fun hr => h hr.1)

/--
第758条第2款：四种法定原因可分别成立或共同成立。
每个 Caused 字段均表示对应原因与不能返还之间的因果关系，
而不只是发生了相关事件。
-/
@[legal_model]
def StatutoryReturnCause (c : Case) : Prop :=
  c.damageCaused = true ∨
  c.lossCaused = true ∨
  c.accessionCaused = true ∨
  c.mixingCaused = true

/-- 第758条第2款的合理补偿请求权要件。 -/
@[legal_model]
def CompensationRight (c : Case) : Prop :=
  c.endOwner = .lessor ∧
  c.cannotReturn = true ∧
  StatutoryReturnCause c

instance (c : Case) : Decidable (CompensationRight c) := by
  unfold CompensationRight StatutoryReturnCause
  infer_instance

/--
出租人是否具备本款合理补偿请求权。
不计算具体补偿额，不复用第1款的差额公式。
-/
@[legal_model]
def compensationClaim (c : Case) : Bool :=
  decide (CompensationRight c)

/-- 第758条第2款：归属约定、不能返还与四类原因的完整要件。 -/
theorem compensation_iff (c : Case) :
    compensationClaim c = true ↔
      c.endOwner = .lessor ∧
      c.cannotReturn = true ∧
      (c.damageCaused = true ∨
       c.lossCaused = true ∨
       c.accessionCaused = true ∨
       c.mixingCaused = true) := by
  simp [compensationClaim, CompensationRight, StatutoryReturnCause]

/-- 第758条第2款：任一法定原因足以满足原因要件。 -/
theorem compensation_each_cause (c : Case)
    (ho : c.endOwner = .lessor)
    (hi : c.cannotReturn = true) :
    (c.damageCaused = true → compensationClaim c = true) ∧
    (c.lossCaused = true → compensationClaim c = true) ∧
    (c.accessionCaused = true → compensationClaim c = true) ∧
    (c.mixingCaused = true → compensationClaim c = true) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro h
    exact (compensation_iff c).mpr ⟨ho, hi, Or.inl h⟩
  · intro h
    exact (compensation_iff c).mpr ⟨ho, hi, Or.inr (Or.inl h)⟩
  · intro h
    exact (compensation_iff c).mpr
      ⟨ho, hi, Or.inr (Or.inr (Or.inl h))⟩
  · intro h
    exact (compensation_iff c).mpr
      ⟨ho, hi, Or.inr (Or.inr (Or.inr h))⟩

/-- 第758条第2款：不能返还未获确认时，本款请求权未获确认。 -/
theorem compensation_return_not_impossible (c : Case)
    (h : c.cannotReturn = false) :
    compensationClaim c = false := by
  simp [compensationClaim, CompensationRight, h]

/-- 第758条第2款：缺少法定因果关系时不得仅凭不能返还触发。 -/
theorem compensation_missing_cause (c : Case)
    (hd : c.damageCaused = false)
    (hl : c.lossCaused = false)
    (ha : c.accessionCaused = false)
    (hm : c.mixingCaused = false) :
    compensationClaim c = false := by
  simp [compensationClaim, CompensationRight,
    StatutoryReturnCause, hd, hl, ha, hm]

/-- 第758条第2款：归出租人所有的约定不可省略。 -/
theorem compensation_wrong_owner (c : Case)
    (h : c.endOwner ≠ .lessor) :
    compensationClaim c = false := by
  simp [compensationClaim, CompensationRight, h]

/-- 第758条第2款：合理补偿资格不取决于第1款金额字段。 -/
theorem compensation_amount_independent
    (c : Case) (rent fees value : Nat) :
    compensationClaim
      { c with unpaidRent := rent, otherFees := fees, recoveredValue := value } =
      compensationClaim c := by
  rfl

/-- 第758条两款：同一归属约定下，两种特定请求权不能同时成立。 -/
theorem rights_disjoint (c : Case) (amount : Nat)
    (h : refund c = some amount) :
    compensationClaim c = false := by
  have hr := (refund_some_iff c amount).mp h
  have ho : c.endOwner = .lessee := hr.1.1.1
  apply compensation_wrong_owner
  rw [ho]
  decide

/-! ## 边界与反例 -/

@[legal_auxiliary "第758条第1款等值临界测试样本，不构成额外法律判断"]
private def refundFixture : Case where
  endOwner := .lessee
  mostRentPaid := true
  unableToPayRemaining := true
  terminatedBecauseUnable := true
  recoveredFollowingTermination := true
  unpaidRent := 10000
  otherFees := 500
  recoveredValue := 10500

-- 等值：不能将严格超过放宽为大于等于。
example : refund refundFixture = none := by decide

-- 超过一分：恰好产生一分返还请求。
example :
    refund { refundFixture with recoveredValue := 10501 } =
      some 1 := by decide

-- 低于总欠款一分：虽然价值超过欠租，仍不触发。
example :
    refund { refundFixture with recoveredValue := 10499 } =
      none := by decide

-- 其他费用改变严格比较的结果。
example :
    refund { refundFixture with otherFees := 499 } =
      some 1 := by decide

-- 正差额不能替代已支付大部分租金。
example :
    refund { refundFixture with recoveredValue := 10501, mostRentPaid := false } =
      none := by decide

-- 单纯欠租不能替代无力支付。
example :
    refund { refundFixture with recoveredValue := 10501, unableToPayRemaining := false } =
      none := by decide

-- 收回不能替代因此解除合同。
example :
    refund { refundFixture with recoveredValue := 10501, terminatedBecauseUnable := false } =
      none := by decide

-- 解除不能替代实际收回。
example :
    refund { refundFixture with recoveredValue := 10501, recoveredFollowingTermination := false } =
      none := by decide

-- 未确定归属约定，不自动进入任一请求权路径。
example :
    refund { refundFixture with endOwner := .undetermined, recoveredValue := 10501 } =
      none := by decide

example :
    refund { refundFixture with endOwner := .lessor, recoveredValue := 10501 } =
      none := by decide

@[legal_auxiliary "第758条第2款四类因果测试样本，不构成额外法律判断"]
private def compensationFixture : Case where
  endOwner := .lessor
  cannotReturn := true

-- 四类原因分别足够，无须同时成立。
example :
    compensationClaim { compensationFixture with damageCaused := true } =
      true := by decide

example :
    compensationClaim { compensationFixture with lossCaused := true } =
      true := by decide

example :
    compensationClaim { compensationFixture with accessionCaused := true } =
      true := by decide

example :
    compensationClaim { compensationFixture with mixingCaused := true } =
      true := by decide

-- 多种原因共同成立不排除请求权。
example :
    compensationClaim { compensationFixture with damageCaused := true, mixingCaused := true } =
      true := by decide

-- 不能返还但无已确认法定原因。
example : compensationClaim compensationFixture = false := by decide

-- 不能返还这一结果未获确认。
example :
    compensationClaim { compensationFixture with cannotReturn := false, damageCaused := true } =
      false := by decide

-- 承租人归属约定不能代替出租人归属约定。
example :
    compensationClaim { compensationFixture with endOwner := .lessee, lossCaused := true } =
      false := by decide

example :
    compensationClaim { compensationFixture with endOwner := .undetermined, lossCaused := true } =
      false := by decide

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 758 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def financeLeaseArt758p1Binding :
    LegalModel ((Case → Nat) × (Case → Prop) × (Case → Prop) × (Case → Option Nat)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "1"⟩,
      "当事人约定租赁期限届满租赁物归承租人所有，承租人已经支付大部分租金，但是无力支付剩余租金，出租人因此解除合同收回租赁物，收回的租赁物的价值超过承租人欠付的租金以及其他费用的，承租人可以请求相应返还。"⟩
    "第758条第1款规定约定租期届满租赁物归承租人所有且收回价值严格超过欠付租金及其他费用时承租人可请求相应返还。"
    "金额按整数分精确核算，等值不触发；合同解除合法性与租赁物估值由外部核定。"
    (debt, RefundGate, RefundRight, refund)
    (methods := [.literal])
    (externalFacts := ["归属约定、已付大部分租金、无力支付剩余租金、解除收回因果及估值与欠款。"])

@[legal_model] def financeLeaseArt758p2Binding :
    LegalModel ((Case → Prop) × (Case → Prop) × (Case → Bool)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "2"⟩,
      "当事人约定租赁期限届满租赁物归出租人所有，因租赁物毁损、灭失或者附合、混合于他物致使承租人不能返还的，出租人有权请求承租人给予合理补偿。"⟩
    "第758条第2款规定约定租期届满租赁物归出租人所有且因毁损、灭失、附合或混合致不能返还时出租人有权请求合理补偿。"
    "仅核验请求权成立要件，不预设合理补偿具体金额。"
    (StatutoryReturnCause, CompensationRight, compensationClaim)
    (methods := [.literal])
    (externalFacts := ["归属约定、不能返还事实及四类法定因果关系。"])

@[legal_model] def endOwnershipLesseeScope : LegalModel (List EndOwnership) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "1"⟩,
      "当事人约定租赁期限届满租赁物归承租人所有，"⟩
    "第758条第1款明示租期届满租赁物归承租人所有的约定情形。"
    "对应 EndOwnership.lessee。"
    [.lessee]

@[legal_model] def endOwnershipLesseeMapping : EnumerationMapping endOwnershipLesseeScope :=
  endOwnershipLesseeScope.mapSingle "当事人约定租赁期限届满租赁物归承租人所有"

@[legal_model] def endOwnershipLessorScope : LegalModel (List EndOwnership) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "2"⟩,
      "当事人约定租赁期限届满租赁物归出租人所有，"⟩
    "第758条第2款明示租期届满租赁物归出租人所有的约定情形。"
    "对应 EndOwnership.lessor。"
    [.lessor]

@[legal_model] def endOwnershipLessorMapping : EnumerationMapping endOwnershipLessorScope :=
  endOwnershipLessorScope.mapSingle "当事人约定租赁期限届满租赁物归出租人所有"

/-- 《民法典》第 758 条两款（融资租赁残值返还与不能返还合理补偿）规范要素。 -/
@[legal_model, legal_non_action]
inductive Art758NormClause where
  | p1ConditionsLead
  | p1LesseeCanPrefix
  | p1RequestRefundRight
  | p2CannotReturnCauseLead
  | p2LessorEntitledPrefix
  | p2RequestCompensationRight
  deriving DecidableEq, Repr

@[legal_model] def art758p1LeadClauses : LegalModel (List Art758NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "1"⟩,
      "承租人已经支付大部分租金，但是无力支付剩余租金，出租人因此解除合同收回租赁物，收回的租赁物的价值超过承租人欠付的租金以及其他费用的，"⟩
    "第758条第1款条件分句：已付大部分租金、无力支付剩余租金、解除收回及收回价值超过欠款费用。"
    "补齐全国库节录之外的第1款条件文本映射。"
    [.p1ConditionsLead]

@[legal_model] def art758p1LeadMapping : EnumerationMapping art758p1LeadClauses :=
  art758p1LeadClauses.mapSingle
    "承租人已经支付大部分租金，但是无力支付剩余租金，出租人因此解除合同收回租赁物，收回的租赁物的价值超过承租人欠付的租金以及其他费用的"

@[legal_model] def art758p1Clauses : LegalModel (List Art758NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "1"⟩,
      "承租人可以请求相应返还"⟩
    "第758条第1款结论句规定承租人可以请求相应返还。"
    "对应全国库第758条第1款权利记录与本模块 refund。"
    [.p1LesseeCanPrefix, .p1RequestRefundRight]

@[legal_model] def art758p1Mapping : EnumerationMapping art758p1Clauses :=
  art758p1Clauses.mapAtoms
    [("承租人可以", .p1LesseeCanPrefix),
     ("请求相应返还", .p1RequestRefundRight)]

@[norm_projection] def art758p1Projection : EnumerationProjection art758p1Clauses :=
  art758p1Mapping.statement .right "承租人"
    (prerequisites := [
      "当事人约定租赁期限届满租赁物归承租人所有",
      "承租人已经支付大部分租金",
      "承租人无力支付剩余租金",
      "出租人因此解除合同收回租赁物",
      "收回的租赁物的价值超过承租人欠付的租金以及其他费用"])
    (proceduralTiming := some "租赁期限届满后解除合同收回租赁物时")
    (quantityConstraint := some "相应返还（超出欠付租金及其他费用的部分）")
    (decode := fun text => do
      let core ← art758p1Mapping.decode text
      let lead ← art758p1Mapping.decode "承租人可以"
      return lead ++ core)
    (variants := [(fun t => t.replace "相应返还" "全部租金返还", none)])
    (wrongActors := ["出租人"])

@[legal_model] def art758p2LeadClauses : LegalModel (List Art758NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "2"⟩,
      "因租赁物毁损、灭失或者附合、混合于他物致使承租人不能返还的，"⟩
    "第758条第2款条件分句：因毁损、灭失或附合、混合于他物致承租人不能返还。"
    "补齐全国库节录之外的第2款条件文本映射。"
    [.p2CannotReturnCauseLead]

@[legal_model] def art758p2LeadMapping : EnumerationMapping art758p2LeadClauses :=
  art758p2LeadClauses.mapSingle "因租赁物毁损、灭失或者附合、混合于他物致使承租人不能返还的"

@[legal_model] def art758p2Clauses : LegalModel (List Art758NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 758, "2"⟩,
      "出租人有权请求承租人给予合理补偿"⟩
    "第758条第2款结论句规定出租人有权请求承租人给予合理补偿。"
    "对应全国库第758条第2款权利记录与本模块 compensationClaim。"
    [.p2LessorEntitledPrefix, .p2RequestCompensationRight]

@[legal_model] def art758p2Mapping : EnumerationMapping art758p2Clauses :=
  art758p2Clauses.mapAtoms
    [("出租人有权", .p2LessorEntitledPrefix),
     ("请求承租人给予合理补偿", .p2RequestCompensationRight)]

@[norm_projection] def art758p2Projection : EnumerationProjection art758p2Clauses :=
  art758p2Mapping.statement .right "出租人"
    (prerequisites := [
      "当事人约定租赁期限届满租赁物归出租人所有",
      "因租赁物毁损、灭失或者附合、混合于他物致使承租人不能返还"])
    (proceduralTiming := some "租赁期限届满后")
    (quantityConstraint := some "合理补偿")
    (decode := fun text => do
      let core ← art758p2Mapping.decode text
      let lead ← art758p2Mapping.decode "出租人有权"
      return lead ++ core)
    (variants := [(fun t => t.replace "合理补偿" "惩罚性赔偿", none)])
    (wrongActors := ["承租人"])

end CnLaw.Semantics.FinanceLeaseResidual
