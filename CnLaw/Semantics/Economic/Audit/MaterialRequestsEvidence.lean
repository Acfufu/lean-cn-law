import CnLaw.Semantics.Economic.Audit.MaterialRequests

/-!
# 审计资料重复索取与责令改正的证据边界

[《中华人民共和国审计法》](https://www.audit.gov.cn/n10018889/n10137162/n10137201/c10191187/content.html)（2022-01-01 起施行的版本）。
把资料范围、重复要求的禁止条件和四类改正事由连起来核对。若资料够用与否待核，仅凭拒绝重复提供不能直接排除改正事由。
-/

namespace CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.Audit.MaterialRequests

theorem scope_excluded (x : Material) :
    withinScope.expected x = .negated ↔
    x.financialOrAccounting = .negated ∧
      (x.operationsOrManagement = .negated ∨ x.linkedToReceiptsOrSpending = .negated) := by
  simp only [withinScope, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem bar_excluded (x : Material) :
    duplicateBar.expected x = .negated ↔
    x.fromPublicSystems = .negated ∨ x.sufficient = .negated ∨ x.repeated = .negated := by
  simp only [duplicateBar, FactStatus.and_eq_negated_iff]

theorem request_excluded (x : Material) :
    requestGround.expected x = .negated ↔
    (x.financialOrAccounting = .negated ∧
      (x.operationsOrManagement = .negated ∨ x.linkedToReceiptsOrSpending = .negated)) ∨
    (x.fromPublicSystems = .established ∧ x.sufficient = .established ∧ x.repeated = .established) := by
  simp only [requestGround, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    scope_excluded, bar_iff]

theorem cooperation_excluded (a n : FactStatus) :
    cooperation.expected a n = .negated ↔ a = .negated ∨ n = .negated := by
  simp only [cooperation, FactStatus.and_eq_negated_iff]

theorem inspection_excluded (a s r e : FactStatus) :
    systemInspection.expected a s r e = .negated ↔
    a = .negated ∨ (s = .negated ∧ r = .negated ∧ e = .negated) := by
  simp only [systemInspection, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem correction_excluded (x : Material) (y : Conduct) :
    correction.expected x y = .negated ↔
    (((x.financialOrAccounting = .negated ∧
        (x.operationsOrManagement = .negated ∨ x.linkedToReceiptsOrSpending = .negated)) ∨
      (x.fromPublicSystems = .established ∧ x.sufficient = .established ∧ x.repeated = .established)) ∨
      (y.refused = .negated ∧ y.delayed = .negated)) ∧
      y.untrue = .negated ∧ y.incomplete = .negated ∧ y.obstructed = .negated := by
  simp only [correction, request_excluded, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem refusal_tracks_sufficiency (s op link : FactStatus) :
    correction.expected ⟨.established, op, link, .established, s, .established⟩
      ⟨.established, .negated, .negated, .negated, .negated⟩ = s.not := by
  cases s <;> rfl

theorem bar_preserves_obstruction (x : Material) (h : x.fromPublicSystems = .established ∧
    x.sufficient = .established ∧ x.repeated = .established)
    (r d o : FactStatus) :
    correction.expected x ⟨r, d, .negated, .negated, o⟩ = o := by
  simp only [correction, requestGround, (bar_iff x).mpr h, show FactStatus.established.not = .negated by rfl,
    FactStatus.and_negated, FactStatus.negated_and, FactStatus.negated_or]

theorem separate_verification (a b c s : FactStatus) :
    (duplicateBar.expected ⟨a, b, c, .established, s, .established⟩,
      cooperation.expected .established .established) = (s, .established) := by
  cases s <;> rfl

end CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence
