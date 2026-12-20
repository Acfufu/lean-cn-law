import CnLaw.Semantics.Constitutional.ResidentsCommittee.Governance

open CnLaw.Organization CnLaw.Semantics.ResidentsCommittee.Governance
open CnLaw.Semantics.LocalOrganization CnLaw.Semantics.Constitution.LocalOrgans

-- 第3条、第42条：超出所建模的机关范围时，不给出否定结论。
example (u p a : FactStatus) :
    adjustment.expected residentCommitteeType localGovernmentType .city u p a = .undetermined := by
  cases u <;> cases p <;> cases a <;> decide

example (p w b : FactStatus) :
    collection.expected streetOfficeType p .resident w b = .undetermined := by
  cases p <;> cases w <;> cases b <;> decide

-- 第24条：两种法定会议均不改变对出缺事实的判断。
example (v : FactStatus) (f : Forum) : replacement.expected v (some f) = v := by
  cases v <;> cases f <;> decide

-- 第26条：提前九日，特殊情况和临时通知仍需分别核实。
example : notice.expected (some 9) .undetermined .established = .undetermined ∧
    notice.expected (some 9) .established .undetermined = .undetermined ∧
    notice.expected (some 9) .undetermined .negated = .negated := by decide
