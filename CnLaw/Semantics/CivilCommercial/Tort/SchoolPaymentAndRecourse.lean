import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import Init.Omega

/-!
# 校外第三人侵权后的执行顺序与学校实付追偿

民法典第1201条，2020年5月28日通过，2021年1月1日起施行。
侵权责任编解释（一）第14条，法释〔2024〕12号，2023年12月18日通过，
2024年9月27日起施行。见 corpus/civil_code_tort.md 和 corpus/civil_code_tort_interp1.md。

限无民事行为能力人或限制民事行为能力人在教育机构学习、生活期间受到机构外
第三人人身损害的案件。先核对判决应明确的顺序，再核算符合该顺序的同一笔赔付。
金额用整数分，按同一时点记录，只计第三人和教育机构向受害人实际支付的款项。
-/

namespace CnLaw.Semantics.Tort.SchoolPaymentAndRecourse

open CnLaw CnLaw.Organization

/-- 仅起诉学校时应释明追加，与实际追加、双方依法担责分开。 -/
@[legal_model] def procedure : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_tort_interp1", "2023-12-18", .ordinary 14, "1"⟩
                 quotation := "无民事行为能力人或者限制民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间，受到教育机构以外的第三人人身损害，第三人、教育机构作为共同被告且依法应承担侵权责任的，人民法院应当在判决中明确，教育机构在人民法院就第三人的财产依法强制执行后仍不能履行的范围内，承担与其过错相应的补充责任。" }
     methods := [.literal]
     conclusion := "共同被告且双方依法担责时，判决应明确先执行第三人财产，学校按过错在仍不能履行的范围内承担补充责任。仅诉学校时应释明申请追加第三人。"
     scopeNote := "第一项核对判决内容，第二项核对释明义务。分别输入共同被告阶段和最初仅诉学校的事实。"
     supporting := [
       { source := { provision := ⟨.registered "civil_code_tort_interp1", "2023-12-18", .ordinary 14, "2"⟩
                     quotation := "被侵权人仅起诉教育机构的，人民法院应当向原告释明申请追加实施侵权行为的第三人为共同被告。" }
         role := .relatedProvision
         scopeNote := "仅诉教育机构时释明申请追加。" }]
     externalFacts := ["共同被告、双方依法应当承担侵权责任、被侵权人最初仅起诉教育机构。"] },
   fun joint liable schoolOnly => (joint.and liable, schoolOnly)⟩

theorem procedure_iff (j l s : FactStatus) :
    ((procedure.expected j l s).1 = .established ↔ j = .established ∧ l = .established) ∧
    ((procedure.expected j l s).1 = .negated ↔ j = .negated ∨ l = .negated) ∧
    (procedure.expected j l s).2 = s := by
  cases j <;> cases l <;> cases s <;> decide

/-- 假设执行后确认不能履行的差额为总损失减第三人实付，过错限额另经核定。 -/
@[legal_model] structure Account where
  due : Nat
  remaining : Nat
  recourseCeiling : Nat
  mayRecourse : FactStatus
  deriving DecidableEq

@[legal_model] def reconcile (loss third cap paid : Nat) : Option Account :=
  let due := min (loss - third) cap
  if third ≤ loss ∧ paid ≤ due then
    some ⟨due, loss - third - paid, paid, if 0 < paid then .established else .negated⟩
  else none

/-- 有效记录中才区分是否可追偿。缺记录或金额矛盾均返回空值，不作为拒绝追偿的事实。 -/
@[legal_model] def afterExecution : LegalModel
    (FactStatus → FactStatus → Option Nat → Option Nat → Option Nat → Option Nat → Option Account) :=
  ⟨{ source := { provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩
                 quotation := "无民事行为能力人或者限制民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间，受到幼儿园、学校或者其他教育机构以外的第三人人身损害的，由第三人承担侵权责任；幼儿园、学校或者其他教育机构未尽到管理职责的，承担相应的补充责任。幼儿园、学校或者其他教育机构承担补充责任后，可以向第三人追偿。" }
     methods := [.literal, .systematic]
     conclusion := "学校实际承担补充责任后才可向第三人追偿，按已承担的补充责任核对追偿上限，未付部分不冲减受害人未获赔余额。"
     scopeNote := "限解释第14条共同被告路径。缺证、超额及执行顺序不明留待复核，未涵盖其他受偿、第三人后续清偿或已获追偿情形。"
     supporting := [
       { source := { provision := ⟨.registered "civil_code_tort_interp1", "2023-12-18", .ordinary 14, "1"⟩
                     quotation := "无民事行为能力人或者限制民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间，受到教育机构以外的第三人人身损害，第三人、教育机构作为共同被告且依法应承担侵权责任的，人民法院应当在判决中明确，教育机构在人民法院就第三人的财产依法强制执行后仍不能履行的范围内，承担与其过错相应的补充责任。" }
         role := .relatedProvision
         scopeNote := "判决应明确的顺序与补充范围。" }]
     assumptions := ["以强制执行后确定不能履行的差额和过错限额较小者为应付上限。学校实付均为有效补充赔付，追偿上限按该实付计算。"]
     externalFacts := ["共同被告且依法担责、依法强制执行并核清不能履行范围、总损失、第三人实付、学校过错限额和学校实付。"] },
   fun applicable enforced total third cap paid =>
     if applicable.and enforced = .established then
       match total, third, cap, paid with
       | some n, some t, some c, some p => reconcile n t c p
       | _, _, _, _ => none
     else none⟩

theorem account_iff (n t c p : Nat) (a : Account) :
    reconcile n t c p = some a ↔ t ≤ n ∧ p ≤ min (n - t) c ∧
      a = ⟨min (n - t) c, n - t - p, p, if 0 < p then .established else .negated⟩ := by
  simp only [reconcile]
  split <;> simp_all [eq_comm]
  intro ht hp
  exact (Nat.not_lt.mpr hp (by solve_by_elim)).elim

theorem execution_iff (b e : FactStatus) (n t c p : Option Nat) (a : Account) :
    afterExecution.expected b e n t c p = some a ↔
      b = .established ∧ e = .established ∧
      ∃ l x y z, n = some l ∧ t = some x ∧ c = some y ∧ p = some z ∧
        reconcile l x y z = some a := by
  simp only [afterExecution, FactStatus.and_eq_established_iff]
  split
  · rename_i h
    cases n <;> cases t <;> cases c <;> cases p <;> simp [h.1, h.2]
  · rename_i h
    constructor
    · intro he
      cases he
    · intro he
      exact (h ⟨he.1, he.2.1⟩).elim

theorem amounts_conserved {n t c p : Nat} {a : Account} (h : reconcile n t c p = some a) :
    t + p + a.remaining = n ∧ a.recourseCeiling = p ∧
    a.recourseCeiling ≤ a.due ∧ a.due ≤ c ∧ a.due ≤ n - t := by
  obtain ⟨ht, hp, rfl⟩ := (account_iff ..).mp h
  refine ⟨?_, rfl, hp, Nat.min_le_right _ _, Nat.min_le_left _ _⟩
  have hp2 : p ≤ n - t := Nat.le_trans hp (Nat.min_le_left _ _)
  change t + p + (n - t - p) = n
  rw [Nat.add_assoc, Nat.add_sub_of_le hp2, Nat.add_sub_of_le ht]

theorem recourse_iff {n t c p : Nat} {a : Account} (h : reconcile n t c p = some a) :
    (a.mayRecourse = .established ↔ 0 < p) ∧ (a.mayRecourse = .negated ↔ p = 0) := by
  obtain ⟨_, _, rfl⟩ := (account_iff ..).mp h
  cases p <;> simp

theorem inconsistent_iff (n t c p : Nat) :
    reconcile n t c p = none ↔ n < t ∨ n - t < p ∨ c < p := by
  simp only [reconcile]
  split <;> simp <;> omega

theorem missing_or_premature (n t c p : Option Nat) :
    afterExecution.expected .established .undetermined n t c p = none ∧
    afterExecution.expected .established .established n t none p = none ∧
    afterExecution.expected .established .established n t c none = none := by
  cases n <;> cases t <;> cases c <;> exact ⟨rfl, rfl, rfl⟩

/-- 总损失十万元、第三人赔四万元、学校限额三万元。学校未付、付一万元、付清。 -/
theorem actual_payments :
    let run := afterExecution.expected .established .established
      (some 10000000) (some 4000000) (some 3000000)
    run (some 0) = some ⟨3000000, 6000000, 0, .negated⟩ ∧
    run (some 1000000) = some ⟨3000000, 5000000, 1000000, .established⟩ ∧
    run (some 3000000) = some ⟨3000000, 3000000, 3000000, .established⟩ ∧
    run (some 3000001) = none := by decide

theorem provision_locations :
    ((procedure.reading.source :: procedure.supporting) ++
      (afterExecution.reading.source :: afterExecution.supporting)).map
        (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 14, "1"), (.ordinary 14, "2"), (.ordinary 1201, "1"), (.ordinary 14, "1")] := by decide

end CnLaw.Semantics.Tort.SchoolPaymentAndRecourse
