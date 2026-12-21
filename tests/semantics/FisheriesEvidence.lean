import CnLaw.Semantics.Ecology.Fisheries.Licensing

open CnLaw.Organization CnLaw.Semantics.Fisheries.Licensing

-- 第31、32条：触发条件已确认时，逐一核对许可事实的三种状态。
example (x : FactStatus) :
    let result : FactStatus := match x with
      | .established => .negated
      | .negated => .established
      | .undetermined => .undetermined
    premature.expected .established x = result ∧
    foreignBreach.expected .established x = result ∧
    premature.expected .negated x = .negated ∧
    foreignBreach.expected .negated x = .negated := by
  cases x <;> decide

-- 第35条：航行、作业任一已越界即足。另一项未越界时保留待核事实。
example (x : FactStatus) :
    zoneBreach.expected x .negated = x ∧ zoneBreach.expected .negated x = x ∧
    zoneBreach.expected x .established = .established ∧
    zoneBreach.expected .established x = .established := by
  cases x <;> decide
