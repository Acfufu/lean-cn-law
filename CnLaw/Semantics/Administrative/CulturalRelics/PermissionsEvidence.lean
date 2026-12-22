import CnLaw.Semantics.Administrative.CulturalRelics.Permissions

/-!
# 文物出境禁令、展览审批层级和复出境查验

[《中华人民共和国文物保护法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_65ed6618f18940419446ca4e4b23b5bf.html)（2025-03-01 起施行的版本）。
同时核对120件（套）和20%两项门槛。一级文物为1至120件（套）时，恰占五分之一仍查国务院文物行政部门批文，总数减少一件（套）就改查国务院批文。两条路径都要另核审核登记。
-/

namespace CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence
open CnLaw.Organization
open CnLaw.Semantics.CulturalRelics.Permissions

theorem embargo_excluded_iff (m : Restricted → FactStatus) (e s c : FactStatus) :
    embargo.expected m e s c = .negated ↔
      ¬ (m .stateOwned = .established ∧ m .privatePrecious = .established) ∧
      ((m .stateOwned = .negated ∧ m .privatePrecious = .negated ∧
        m .otherListed = .negated) ∨ e = .established ∨
        (s = .established ∧ c = .established)) := by
  simp only [embargo]
  split
  · rename_i h
    simp [h]
  · rename_i h
    simp only [h, not_false_eq_true, true_and]
    simp [categories, FactStatus.all, FactStatus.and_eq_negated_iff,
      FactStatus.not_eq_negated_iff, FactStatus.not_eq_established_iff,
      FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem special_need_after_approval (m : Restricted → FactStatus) (s : FactStatus)
    (ho : m .stateOwned = .established) (hp : m .privatePrecious = .negated) :
    embargo.expected m .negated s .established = s.not := by
  cases s <;> simp [embargo, categories, ho, hp, FactStatus.all, FactStatus.not,
    FactStatus.and, FactStatus.or]

theorem ordinary_exit_defect_iff (a i p d r : FactStatus) :
    ordinaryExit.expected a i p d r = .negated ↔
      a = .negated ∨ i = .negated ∨ p = .negated ∨ d = .negated ∨ r = .negated := by
  simp [ordinaryExit, FactStatus.all, FactStatus.and_eq_negated_iff]

theorem declaration_still_required (d : FactStatus) :
    ordinaryExit.expected .established .established .established d .established = d := by
  cases d <;> rfl

theorem department_route_iff (n t : Nat) :
    escalation.expected (some n) (some t) = .negated ↔
      0 < t ∧ n ≤ t ∧ n ≤ 120 ∧ n * 100 ≤ t * 20 := by
  simp only [escalation, FactStatus.ofBool]
  split
  · simp; omega
  · split <;> simp_all <;> omega

theorem at_share_limit (n : Nat) (hp : 0 < n) (hm : n ≤ 120) (r d c : FactStatus) :
    showExit.expected (some n) (some (5 * n)) .negated .negated r d c = r.and d := by
  have h := (department_route_iff n (5 * n)).mpr (by omega)
  rw [showExit_review_and_selected_approval _ _ _ _ _ (by simp [h])]
  simp [h]

theorem one_fewer_other_exhibit (n : Nat) (hp : 0 < n) (r d c : FactStatus) :
    showExit.expected (some n) (some (5 * n - 1)) .negated .negated r d c = r.and c := by
  have h := (escalation_iff n (5 * n - 1)).mpr (by omega)
  rw [showExit_review_and_selected_approval _ _ _ _ _ (by simp [h])]
  simp [h]

theorem count_overrides_equal_share (n : Nat) (hn : 120 < n) (r d c : FactStatus) :
    showExit.expected (some n) (some (5 * n)) .negated .negated r d c = r.and c := by
  have h := (escalation_iff n (5 * n)).mpr (by omega)
  rw [showExit_review_and_selected_approval _ _ _ _ _ (by simp [h])]
  simp [h]

theorem exhibition_defect_iff (n t : Nat) (hp : 0 < n) (ht : n ≤ t)
    (u f r d c : FactStatus) :
    showExit.expected (some n) (some t) u f r d c = .negated ↔
      u = .established ∨ f = .established ∨ r = .negated ∨
        (if n > 120 ∨ n * 100 > t * 20 then c else d) = .negated := by
  have valid : escalation.expected (some n) (some t) ≠ .undetermined := by
    rw [Ne, (invalid_counts none n t).2.2]
    omega
  have pos : n ≠ 0 := by omega
  cases h : escalation.expected (some n) (some t) with
  | undetermined => contradiction
  | established =>
    have switch := ((escalation_iff n t).mp h).2.2
    simp [showExit, h, pos, switch, FactStatus.all, FactStatus.and_eq_negated_iff,
      FactStatus.not_eq_negated_iff]
  | negated =>
    have switch : ¬ (n > 120 ∨ n * 100 > t * 20) := by
      have := (department_route_iff n t).mp h
      omega
    simp [showExit, h, pos, switch, FactStatus.all, FactStatus.and_eq_negated_iff,
      FactStatus.not_eq_negated_iff]

theorem reexport_defect_iff (o v i r : FactStatus) :
    reExport.expected o v i r = .negated ↔
      o = .negated ∨ v = .negated ∨ i = .negated ∨ r = .negated := by
  simp [reExport, FactStatus.all, FactStatus.and_eq_negated_iff]

theorem examiner_identity_controls (o : FactStatus) :
    reExport.expected o .established .established .established = o := by
  cases o <;> rfl

end CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence
