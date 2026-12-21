import CnLaw.Semantics.Constitutional.Procuratorate.Personnel

/-!
# 人民检察院组织法中任免程序、员额管理与初任审核的否定条件

[《中华人民共和国人民检察院组织法》](https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml)（2019-01-01 起施行的版本）。
把院别和职务的适用范围与各项程序分别核对。原有成立条件无法单独区分资料待核与已确认缺少必要步骤。这里还分别核对最高检与地方员额管理、任职条件与初任审核，防止从一项结果推断另一项。
-/

namespace CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence
open CnLaw.Organization
open CnLaw.Semantics.Procuratorate.Personnel

theorem national_negated_iff (p : Post) (r : Record) :
    national.expected (some p) r = .negated ↔
      r.scope = .established ∧
        ((p = .chief ∧ r.congress = .negated) ∨
          (p ≠ .chief ∧ (r.proposal = .negated ∨ r.standingDecision = .negated))) := by
  cases p <;> by_cases h : r.scope = .established <;>
    simp [national, nationalPosts, h, FactStatus.and_eq_negated_iff]

theorem local_chief_negated_iff (r : Record) (a : Approval) :
    localProcedure.expected (some .chief) r a = .negated ↔
      r.scope = .established ∧ (r.congress = .negated ∨ a.reported = .negated ∨
        a.superiorProposal = .negated ∨ a.superiorApproval = .negated) := by
  by_cases h : r.scope = .established <;>
    simp [localProcedure, localPosts, h, FactStatus.and_eq_negated_iff]

theorem local_nonchief_negated_iff (p : Post) (hp : p ≠ .chief) (r : Record) (a : Approval) :
    localProcedure.expected (some p) r a = .negated ↔
      r.scope = .established ∧ (r.proposal = .negated ∨ r.standingDecision = .negated) := by
  cases p <;> by_cases h : r.scope = .established <;>
    simp [localProcedure, localPosts, h, FactStatus.and_eq_negated_iff] at *

theorem branch_negated_iff (p : Post) (s t d : FactStatus) :
    branchProcedure.expected (some p) s t d = .negated ↔
      s = .established ∧ (t = .negated ∨ d = .negated) := by
  cases p <;> by_cases h : s = .established <;>
    simp [branchProcedure, branchPosts, h, FactStatus.and_eq_negated_iff]

theorem report_and_approval_gap (p d : FactStatus) :
    let r : Record := ⟨.established, .established, p, d⟩
    localProcedure.expected (some .chief) r ⟨.negated, .undetermined, .undetermined⟩ = .negated ∧
    localProcedure.expected (some .chief) r ⟨.undetermined, .undetermined, .undetermined⟩ =
      .undetermined := by
  exact ⟨rfl, rfl⟩

theorem replacement_negated_iff (p : Post) (c s a : FactStatus) :
    replacement.expected (some p) c s a = .negated ↔
      c = .established ∧ s = .established ∧ (p = .prosecutor ∨ a = .negated) := by
  cases p <;> by_cases h : c = .established ∧ s = .established <;>
    simp [replacement, replacementPosts, h, ← and_assoc]

theorem quota_negated_iff (r : QuotaRecord) :
    ((quota.expected r).1 = .negated ↔ r.supremeScope = .established ∧
      (r.consulted = .negated ∨ r.determined = .negated)) ∧
    ((quota.expected r).2 = .negated ↔ r.localScope = .established ∧
      (r.provincialTotalControl = .negated ∨ r.dynamicManagement = .negated)) := by
  constructor
  · by_cases h : r.supremeScope = .established <;> simp [quota, h, FactStatus.and_eq_negated_iff]
  · by_cases h : r.localScope = .established <;> simp [quota, h, FactStatus.and_eq_negated_iff]

theorem independent_quota_failures (dynamic : FactStatus) :
    quota.expected ⟨.established, .established, .established,
      .established, .negated, dynamic⟩ = (.established, .negated) := by
  cases dynamic <;> rfl

theorem selection_negated_iff (q o f r : FactStatus) :
    ((selection.expected q o f r).1 = .negated ↔ q = .negated ∨ o = .negated) ∧
    ((selection.expected q o f r).2 = .negated ↔ f = .established ∧ r = .negated) := by
  simp only [selection, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, and_self]

theorem unresolved_first_appointment (q o : FactStatus) :
    selection.expected q o .undetermined .negated = (q.and o, .undetermined) ∧
    selection.expected q o .undetermined .established = (q.and o, .established) := by
  exact ⟨rfl, rfl⟩

end CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence
