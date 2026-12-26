import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 中华人民共和国电力法 · 用电安全与秩序（2018-12-29 第三次修正并施行）
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_c219d97d97a348d9b08b36c3a8a2485e.html

同一行为，第32条两款分别核用户禁令、供电企业制止权，第65条核电力管理部门方案。
输出否定仅排除本条路径，待定包括事实待查和并处组合待复核。
-/

namespace CnLaw.Semantics.ElectricPower.UnsafeUse
open CnLaw CnLaw.Organization

@[legal_source] def art32p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_025", "2018-12-29", .ordinary 32, "1"⟩
  quotation := "用户用电不得危害供电、用电安全和扰乱供电、用电秩序。"

@[legal_source] def art32p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_025", "2018-12-29", .ordinary 32, "2"⟩
  quotation := "对危害供电、用电安全和扰乱供电、用电秩序的，供电企业有权制止。"

@[legal_source] def art65 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_025", "2018-12-29", .ordinary 65, "1"⟩
  quotation := "违反本法第三十二条规定，危害供电、用电安全或者扰乱供电、用电秩序的，由电力管理部门责令改正，给予警告；情节严重或者拒绝改正的，可以中止供电，可以并处五万元以下的罚款。"

/-- 四项分别指危害供电安全、危害用电安全、扰乱供电秩序、扰乱用电秩序。 -/
@[legal_model] structure Conduct where
  supplyRisk : FactStatus
  useRisk : FactStatus
  supplyDisorder : FactStatus
  useDisorder : FactStatus

@[legal_model] def supplierMayStop : LegalModel (Conduct → FactStatus) :=
  art32p2.literalModel "供电企业可制止任一类行为。"
    "结合第65条的或者理解并列行为。只查制止对象，不授权中止供电。"
    (fun c => (c.supplyRisk.or c.useRisk).or (c.supplyDisorder.or c.useDisorder))

@[legal_model] def breach : LegalModel (FactStatus → Conduct → FactStatus) :=
  art32p1.literalModel "用户用电触及任一禁令即违反本款。"
    "首参核是否属于用户用电。复用第二款的行为范围，不要求企业已行使制止权。"
    (fun userUse c => userUse.and (supplierMayStop.expected c))

theorem intervention_status (c : Conduct) :
    (supplierMayStop.expected c = .established ↔
      (c.supplyRisk = .established ∨ c.useRisk = .established) ∨
      (c.supplyDisorder = .established ∨ c.useDisorder = .established)) ∧
    (supplierMayStop.expected c = .negated ↔
      (c.supplyRisk = .negated ∧ c.useRisk = .negated) ∧
      (c.supplyDisorder = .negated ∧ c.useDisorder = .negated)) := by
  change (((c.supplyRisk.or c.useRisk).or (c.supplyDisorder.or c.useDisorder) = _) ↔ _) ∧
    (((c.supplyRisk.or c.useRisk).or (c.supplyDisorder.or c.useDisorder) = _) ↔ _)
  simp only [FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

theorem breach_status (u : FactStatus) (c : Conduct) :
    (breach.expected u c = .established ↔ u = .established ∧
      ((c.supplyRisk = .established ∨ c.useRisk = .established) ∨
       (c.supplyDisorder = .established ∨ c.useDisorder = .established))) ∧
    (breach.expected u c = .negated ↔ u = .negated ∨
      ((c.supplyRisk = .negated ∧ c.useRisk = .negated) ∧
       (c.supplyDisorder = .negated ∧ c.useDisorder = .negated))) := by
  change (u.and (supplierMayStop.expected c) = _ ↔ _) ∧
    (u.and (supplierMayStop.expected c) = _ ↔ _)
  rw [FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
      (intervention_status c).1, (intervention_status c).2]
  exact ⟨Iff.rfl, Iff.rfl⟩

/-- 已提出的完整处理方案。none 表示明确不罚，some 的单位为分。 -/
@[legal_model] structure Proposal where
  orderCorrection : Bool
  warn : Bool
  suspend : Bool
  fine : Option Nat

/-- 严重、拒改均由外部核实。并处对象有争议时，单独传入该组合的复核结论。 -/
@[legal_model] def review : LegalModel
    (FactStatus → Conduct → FactStatus → FactStatus → FactStatus → Proposal → FactStatus) :=
  art65.literalModel "责令改正和警告缺一不可。严重或拒改时才开放中止和并罚裁量。"
    "末项事实仅用于未中止而在基础措施上并罚的组合。未知时保留未决，不自行裁断。"
    (fun userUse c serious refused pairing p =>
      let base := breach.expected userUse c
      let enhanced := base.and (serious.or refused)
      if p.orderCorrection && p.warn then
        match p.fine with
        | none => if p.suspend then enhanced else base
        | some cents =>
          if cents = 0 ∨ cents > 5000000 then .negated
          else if p.suspend then enhanced else enhanced.and pairing
      else .negated)

/-- 不选择任何加重措施时，严重、拒改及组合争议均不影响基本方案。
漏掉任一必需措施时，无论如何加罚都不能补足。 -/
theorem basic_measures (u s r k : FactStatus) (c : Conduct) (b : Bool) (f : Option Nat) :
    review.expected u c s r k ⟨true, true, false, none⟩ = breach.expected u c ∧
    review.expected u c s r k ⟨false, true, b, f⟩ = .negated ∧
    review.expected u c s r k ⟨true, false, b, f⟩ = .negated ∧
    review.expected u c s r k ⟨false, false, b, f⟩ = .negated := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem suspension_status (u s r k : FactStatus) (c : Conduct) :
    (review.expected u c s r k ⟨true, true, true, none⟩ = .established ↔
      breach.expected u c = .established ∧ (s = .established ∨ r = .established)) ∧
    (review.expected u c s r k ⟨true, true, true, none⟩ = .negated ↔
      breach.expected u c = .negated ∨ (s = .negated ∧ r = .negated)) := by
  change ((breach.expected u c).and (s.or r) = _ ↔ _) ∧
    ((breach.expected u c).and (s.or r) = _ ↔ _)
  simp only [FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

/-- 对所有分值和两种中止选择刻画并罚。区间外即使事实未定也排除方案。 -/
theorem fine_status (u s r k : FactStatus) (c : Conduct) (b : Bool) (n : Nat) :
    review.expected u c s r k ⟨true, true, b, some n⟩ =
      if 1 ≤ n ∧ n ≤ 50000 * 100 then
        (review.expected u c s r k ⟨true, true, true, none⟩).and
          (if b then .established else k)
      else .negated := by
  have h : (n = 0 ∨ n > 5000000) ↔ ¬ (1 ≤ n ∧ n ≤ 50000 * 100) := by omega
  change (if n = 0 ∨ n > 5000000 then FactStatus.negated
          else if b then (breach.expected u c).and (s.or r)
          else ((breach.expected u c).and (s.or r)).and k) = _
  simp only [h, ite_not]
  cases b <;> simp only [Bool.false_eq_true, ↓reduceIte, FactStatus.and_established] <;> rfl

/-- 只扰乱用电秩序、非严重但拒改。制止、可中止与必须中止相区分。 -/
theorem refusal_edges :
    let c : Conduct := ⟨.negated, .negated, .negated, .established⟩
    let check := review.expected .established c .negated .established .undetermined
    supplierMayStop.expected c = .established ∧
    check ⟨true, true, false, none⟩ = .established ∧
    review.expected .established c .negated .negated .undetermined
      ⟨true, true, true, some 5000000⟩ = .negated ∧
    review.expected .established c .negated .undetermined .undetermined
      ⟨true, true, true, some 5000000⟩ = .undetermined ∧
    check ⟨true, true, true, some 0⟩ = .negated ∧
    check ⟨true, true, true, some 1⟩ = .established ∧
    check ⟨true, true, true, some 5000000⟩ = .established ∧
    check ⟨true, true, true, some 5000001⟩ = .negated ∧
    check ⟨true, true, false, some 1⟩ = .undetermined := by decide

/-- 仅供电安全受危害。未拒改时逐次改变严重程度，另核用户身份待定。 -/
theorem risk_cases :
    let c : Conduct := ⟨.established, .negated, .negated, .negated⟩
    let check := fun u s => review.expected u c s .negated .established
      ⟨true, true, true, none⟩
    supplierMayStop.expected c = .established ∧
    check .established .negated = .negated ∧
    check .established .undetermined = .undetermined ∧
    check .established .established = .established ∧
    check .undetermined .established = .undetermined ∧
    check .negated .established = .negated := by decide

/-- 未中止而并罚时，即使组合本身获认可，也不能免除加重条件。 -/
theorem pairing_boundary (k : FactStatus) (n : Nat) (lo : 0 < n) (hi : n ≤ 5000000) :
    let c : Conduct := ⟨.negated, .established, .negated, .negated⟩
    let p : Proposal := ⟨true, true, false, some n⟩
    review.expected .established c .negated .negated k p = .negated ∧
    review.expected .established c .established .undetermined k p = k := by
  dsimp only
  simp only [fine_status, ite_eq_left (show 1 ≤ n ∧ n ≤ 50000 * 100 from ⟨lo, hi⟩)]
  cases k <;> exact ⟨rfl, rfl⟩

/-- 各款的规范作用，供逐款对照。 -/
@[legal_model, legal_non_action] inductive Clause where
  | userProhibition | supplierIntervention | administrativeMeasures
  deriving DecidableEq, Repr

@[legal_model] def userScope : LegalModel (List Clause) :=
  art32p1.literalModel "用户用电须遵守安全与秩序禁令。" "第32条第1款，见 breach。"
    [.userProhibition]

@[legal_model] def userMapping : LegalModel.EnumerationMapping userScope :=
  userScope.mapSingle "用户用电不得危害供电、用电安全和扰乱供电、用电秩序。"

-- 精确解码遇到陌生谓词返回 none。主体错配时谓词仍能解码，比较返回 some false。
@[norm_projection] def userProjection : LegalModel.EnumerationProjection userScope :=
  userMapping.statement .prohibition "用户"
    (decode := userMapping.decodeExact "用电不得危害供电、用电安全和扰乱供电、用电秩序"
      "用户用电不得危害供电、用电安全和扰乱供电、用电秩序。")
    (wrongActors := ["供电企业"])
    (variants := [(fun _ => "用电可以扰乱供电、用电秩序", none),
      (fun t => t.replace "不得" "可以", none)])

@[legal_model] def supplierScope : LegalModel (List Clause) :=
  art32p2.literalModel "供电企业有权制止。" "第32条第2款，见 supplierMayStop。"
    [.supplierIntervention]

@[legal_model] def supplierMapping : LegalModel.EnumerationMapping supplierScope :=
  supplierScope.mapSingle "对危害供电、用电安全和扰乱供电、用电秩序的，供电企业有权制止。"

@[norm_projection] def supplierProjection : LegalModel.EnumerationProjection supplierScope :=
  supplierMapping.statement .authority "供电企业"
    (decode := supplierMapping.decodeExact "制止危害供电、用电安全和扰乱供电、用电秩序的行为"
      "对危害供电、用电安全和扰乱供电、用电秩序的，供电企业有权制止。")
    (prerequisites := ["对危害供电、用电安全和扰乱供电、用电秩序"])
    (wrongActors := ["电力管理部门"])
    (variants := [(fun _ => "中止供电", none),
      (fun t => t.replace "和扰乱供电、用电秩序" "", none)])

@[legal_model] def measuresScope : LegalModel (List Clause) :=
  art65.literalModel "电力管理部门责令改正、警告，严重或拒改时可中止供电、可并罚。"
    "第65条，时点字段记录加重条件，非基础措施前提。具体方案见 review。"
    [.administrativeMeasures]

@[legal_model] def measuresMapping : LegalModel.EnumerationMapping measuresScope :=
  measuresScope.mapSingle
    "违反本法第三十二条规定，危害供电、用电安全或者扰乱供电、用电秩序的，由电力管理部门责令改正，给予警告；情节严重或者拒绝改正的，可以中止供电，可以并处五万元以下的罚款。"

@[norm_projection] def measuresProjection : LegalModel.EnumerationProjection measuresScope :=
  measuresMapping.statement .penalty "电力管理部门"
    (decode := measuresMapping.decodeExact
      "责令改正，给予警告；情节严重或者拒绝改正的，可以中止供电，可以并处五万元以下的罚款"
      "违反本法第三十二条规定，危害供电、用电安全或者扰乱供电、用电秩序的，由电力管理部门责令改正，给予警告；情节严重或者拒绝改正的，可以中止供电，可以并处五万元以下的罚款。")
    (prerequisites := ["违反本法第三十二条规定", "危害供电、用电安全或者扰乱供电、用电秩序"])
    (proceduralTiming := some "情节严重或者拒绝改正时")
    (quantityConstraint := some "五万元以下")
    (wrongActors := ["供电企业"])
    (variants := [(fun t => t.replace "或者" "并且", none),
      (fun t => t.replace "可以中止" "应当中止", none),
      (fun t => t.replace "五万元以下" "五万元以上", none)])

end CnLaw.Semantics.ElectricPower.UnsafeUse
