import CnLaw.Semantics.Ecology.Energy.Disclosure

/-!
# 能源信息义务的逐项排除与拒不改正罚款

[《中华人民共和国能源法》](https://www.nea.gov.cn/2024-11/09/c_1310787187.htm)（2025-01-01 起施行的版本）。
分别核对供应公示、管网公开、价格成本和部门报送。四项中任一成立可以触发处理，但罚款仍按同一项核对拒不改正及金额，不能借用其他项的违法事实。
-/

namespace CnLaw.Semantics.Ecology.Energy.DisclosureEvidence
open CnLaw.Organization
open CnLaw.Semantics.Energy

/-- 第36条，供应企业公示和查询。主体不符，或完整公示和公共查询均已落实，才排除该项违反。 -/
theorem supply_negated_iff (s p q : FactStatus) :
    supply.expected s p q = .negated ↔
      s = .negated ∨ (p = .established ∧ q = .established) := by
  simp [supply, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_established_iff]

/-- 第43条，管网信息。运营主体不符，或接入和输送能力信息、运行情况都已按规定公开，才排除该项违反。 -/
theorem network_negated_iff (o c r : FactStatus) :
    network.expected o c r = .negated ↔
      o = .negated ∨ (c = .established ∧ r = .established) := by
  simp [network, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_established_iff]

/-- 第45条，价格成本数据。无该项义务或已提供且及时、真实、准确，才能排除该项违反。 -/
theorem costs_negated_iff (b s t h a : FactStatus) :
    costs.expected b s t h a = .negated ↔
      b = .negated ∨ (s = .established ∧ t = .established ∧
        h = .established ∧ a = .established) := by
  simp [costs, FactStatus.all, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

/-- 第65条，两类报送对象。每一类都须查明无报送义务或已按规定报送。 -/
theorem reporting_negated_iff (e s o t : FactStatus) :
    reporting.expected e s o t = .negated ↔
      (e = .negated ∨ s = .established) ∧ (o = .negated ∨ t = .established) := by
  simp [reporting, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 第65条，一方已报而另一方未报。能源主管部门已收报时，另一类部门未收报的结论只取决于是否应报该部门。 -/
theorem second_recipient_controls (e o : FactStatus) :
    reporting.expected e .established o .negated = o := by
  cases e <;> cases o <;> decide

/-- 第72条，逐项触发初始处理。分别证明四个条目的成立条件，防止同一组事实指向错误条目而总体仍有违反。 -/
theorem initial_confirmations (f : Facts) :
    (initial.expected f .supplier = .established ↔
      f.supplier = .established ∧ (f.published = .negated ∨ f.query = .negated)) ∧
    (initial.expected f .operator = .established ↔
      f.operator = .established ∧ (f.capacity = .negated ∨ f.operation = .negated)) ∧
    (initial.expected f .enterprise = .established ↔
      f.costDuty = .established ∧ (f.supplied = .negated ∨ f.timely = .negated ∨
        f.truthful = .negated ∨ f.accurate = .negated)) ∧
    (initial.expected f .reportingUnit = .established ↔
      (f.dueEnergy = .established ∧ f.sentEnergy = .negated) ∨
      (f.dueOther = .established ∧ f.sentOther = .negated)) := by
  simp [initial, supply_iff, network_iff, costs_iff, reporting_iff]

/-- 第72条，逐项排除初始处理。供应、管网、成本、报送四类分别核对，不因其他项未明而改变本项排除条件。 -/
theorem initial_negations (f : Facts) :
    ((initial.expected f .supplier = .negated) ↔
      f.supplier = .negated ∨ (f.published = .established ∧ f.query = .established)) ∧
    ((initial.expected f .operator = .negated) ↔
      f.operator = .negated ∨ (f.capacity = .established ∧ f.operation = .established)) ∧
    ((initial.expected f .enterprise = .negated) ↔
      f.costDuty = .negated ∨ (f.supplied = .established ∧ f.timely = .established ∧
        f.truthful = .established ∧ f.accurate = .established)) ∧
    ((initial.expected f .reportingUnit = .negated) ↔
      (f.dueEnergy = .negated ∨ f.sentEnergy = .established) ∧
      (f.dueOther = .negated ∨ f.sentOther = .established)) := by
  simp [initial, supply_negated_iff, network_negated_iff, costs_negated_iff, reporting_negated_iff]

/-- 第72条，拟罚款的否定条件。低于十万元、高于二十万元、该项违反被排除或拒不改正被否定，任一足够。 -/
theorem fine_negated_iff (f : Facts) (s : Subject) (r : FactStatus) (fen : Nat) :
    fine.expected f s r fen = .negated ↔
      fen < 10000000 ∨ 20000000 < fen ∨ initial.expected f s = .negated ∨ r = .negated := by
  by_cases h : 10000000 ≤ fen ∧ fen ≤ 20000000
  · simp [fine, h, FactStatus.and_eq_negated_iff, Nat.not_lt.mpr h.1, Nat.not_lt.mpr h.2]
  · have out : fen < 10000000 ∨ 20000000 < fen := by omega
    simp only [fine, ite_eq_right h, true_iff]
    exact out.elim Or.inl (fun k => Or.inr (Or.inl k))

/-- 第72条，违法待核且拒不改正已确认。金额在法定幅度内且拒不改正已确认时，罚款判断保留对应违法事实的三态。 -/
theorem fine_tracks_own_ground (f : Facts) (s : Subject) (fen : Nat)
    (h : 10000000 ≤ fen ∧ fen ≤ 20000000) :
    fine.expected f s .established fen = initial.expected f s := by
  simp only [fine, ite_eq_left h]
  cases initial.expected f s <;> rfl

/-- 第72条，供应与管网不能互代。供应未公示但管网两类信息均公开时，同一金额、同样拒不改正，两项判断不同。 -/
theorem supplier_cannot_supply_network_ground (f : Facts) (fen : Nat)
    (h : 10000000 ≤ fen ∧ fen ≤ 20000000)
    (s : f.supplier = .established) (p : f.published = .negated)
    (c : f.capacity = .established) (o : f.operation = .established) :
    fine.expected f .supplier .established fen = .established ∧
    fine.expected f .operator .established fen = .negated := by
  rw [fine_tracks_own_ground f _ _ h, fine_tracks_own_ground f _ _ h]
  simp [initial, supply_iff, network_negated_iff, s, p, c, o]

end CnLaw.Semantics.Ecology.Energy.DisclosureEvidence
