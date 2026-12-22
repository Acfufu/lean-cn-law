import CnLaw.Semantics.Social.WorkplaceSafety.HazardResponse

/-!
# 安全生产法中隐患报告、恢复作业与停电通知的证据边界

[《中华人民共和国安全生产法》](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml)（2021-09-01 起施行的版本）。
分查隐患报告、撤人和暂停命令、恢复条件及停电措施。明确何时已有反证，何时仍须查证。只证明停电条件何时齐备，仍可能误把通知时间不明判作提前量不足，或把机关权限未明当作已经排除个案适用。
-/

namespace CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence
open CnLaw.Organization
open CnLaw.Semantics.WorkplaceSafety.HazardResponse

theorem internal_negated_iff (m found canHandle : FactStatus) :
    internalReport.expected m found canHandle = .negated ↔
      m = .established ∧ (found = .negated ∨ canHandle = .established) := by
  cases m <;> cases found <;> cases canHandle <;> decide

theorem escalation_negated_iff (m major reported timely : FactStatus) :
    escalation.expected m major reported timely = .negated ↔
      m = .established ∧
        ((major = .negated ∨ reported = .negated) ∨ timely = .established) := by
  by_cases h : m = .established <;>
    simp [escalation, h, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem worker_trigger (w h o s b : FactStatus) :
    ((workerReport.expected w h o s b).1 = .established ↔
      w = .established ∧ (h = .established ∨ o = .established)) ∧
    ((workerReport.expected w h o s b).1 = .negated ↔
      w = .established ∧ h = .negated ∧ o = .negated) := by
  by_cases hw : w = .established <;> simp [workerReport, hw,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem worker_report_result (w h o s b : FactStatus) :
    ((workerReport.expected w h o s b).2 = .established ↔
      w = .established ∧ (h = .established ∨ o = .established) ∧
        (s = .established ∨ b = .established)) ∧
    ((workerReport.expected w h o s b).2 = .negated ↔
      w = .established ∧ ((h = .negated ∧ o = .negated) ∨ (s = .negated ∧ b = .negated))) := by
  by_cases hw : w = .established <;> simp [workerReport, hw, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem site_report_changes_performance (hazard site : FactStatus) :
    workerReport.expected .established hazard .established site .negated =
      (.established, site) := by
  cases hazard <;> cases site <;> decide

theorem orders_negated_iff (c major safe : FactStatus) :
    orders.expected c major safe = .negated ↔
      c = .established ∧ (major = .negated ∨ safe = .established) := by
  cases c <;> cases major <;> cases safe <;> decide

theorem resumption_negated_iff (covered removed approved : FactStatus) :
    resumption.expected covered removed approved = .negated ↔
      covered = .established ∧ (approved = .negated ∨
        (removed = .negated ∧ approved ≠ .established)) := by
  cases covered <;> cases removed <;> cases approved <;> decide

theorem unresolved_order_and_resumption_scope :
    (∀ c major safe, c ≠ .established →
      orders.expected c major safe = .undetermined) ∧
    (∀ covered removed approved, covered ≠ .established →
      resumption.expected covered removed approved = .undetermined) := by
  constructor
  · intro c major safe h
    simp [orders, h]
  · intro covered removed approved h
    simp [resumption, h]

theorem power_negated_iff (e : Enforcement) :
    ((power.expected e).1 = .negated ↔
      (e.competent = .established ∧ e.lawfulOrder = .established) ∧
        ((e.refused = .negated ∨ e.realRisk = .negated) ∨
          (e.safe = .negated ∨ e.chiefApproval = .negated))) ∧
    ((power.expected e).2 = .negated ↔
      (e.competent = .established ∧ e.lawfulOrder = .established) ∧
        (((e.refused = .negated ∨ e.realRisk = .negated) ∨
          (e.safe = .negated ∨ e.chiefApproval = .negated)) ∨ e.writtenToSupplier = .negated)) := by
  by_cases h : e.competent = .established ∧ e.lawfulOrder = .established <;>
    simp [power, h, FactStatus.and_eq_negated_iff]

theorem supplier_notice_iff (e : Enforcement) :
    (power.expected e).2 = .established ↔
      (e.competent = .established ∧ e.lawfulOrder = .established) ∧
        (((e.refused = .established ∧ e.realRisk = .established) ∧
          (e.safe = .established ∧ e.chiefApproval = .established)) ∧
            e.writtenToSupplier = .established) := by
  by_cases h : e.competent = .established ∧ e.lawfulOrder = .established <;>
    simp [power, h, FactStatus.and_eq_established_iff]

theorem advance_negated_iff (u : FactStatus) (hours : Option Nat) :
    advance.expected u hours = .negated ↔
      u = .negated ∧ ∃ n, hours = some n ∧ n < 24 := by
  cases hours <;> simp [advance, FactStatus.or_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem cutoff_negated_iff (e : Enforcement) (u : FactStatus) (hours : Option Nat) :
    cutoff.expected e u hours = .negated ↔
      (e.competent = .established ∧ e.lawfulOrder = .established) ∧
        ((((e.refused = .negated ∨ e.realRisk = .negated) ∨
          (e.safe = .negated ∨ e.chiefApproval = .negated)) ∨ e.writtenToSupplier = .negated) ∨
            (u = .negated ∧ ∃ n, hours = some n ∧ n < 24)) := by
  by_cases h : e.competent = .established ∧ e.lawfulOrder = .established <;>
    simp [cutoff, h, FactStatus.and_eq_negated_iff, (power_negated_iff e).2,
      advance_negated_iff]

theorem missing_hours_iff (e : Enforcement) (u : FactStatus) :
    cutoff.expected e u none = .established ↔
      ((e.competent = .established ∧ e.lawfulOrder = .established) ∧
        (((e.refused = .established ∧ e.realRisk = .established) ∧
          (e.safe = .established ∧ e.chiefApproval = .established)) ∧
            e.writtenToSupplier = .established)) ∧ u = .established := by
  by_cases h : e.competent = .established ∧ e.lawfulOrder = .established <;>
    simp [cutoff, h, FactStatus.and_eq_established_iff, supplier_notice_iff,
      advance, FactStatus.or_eq_established_iff]

theorem urgent_cutoff_tracks_supplier_notice (notice : FactStatus) (hours : Option Nat) :
    let e : Enforcement := ⟨.established, .established, .established, .established,
      .established, .established, notice⟩
    power.expected e = (.established, notice) ∧
    cutoff.expected e .established hours = notice := by
  dsimp only
  rw [urgent_limit]
  cases notice <;> exact ⟨rfl, rfl⟩

end CnLaw.Semantics.Social.WorkplaceSafety.HazardResponseEvidence
