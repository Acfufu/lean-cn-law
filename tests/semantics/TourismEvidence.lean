import CnLaw.Semantics.Economic.Tourism.ContractPerformance

open CnLaw.Organization CnLaw.Semantics.Tourism.ContractPerformance

-- 第35条：仅请求有关联不足以成立。直接把低价招徕结果传给请求模型。
example (x : FactStatus) :
    let first := lowPrice.expected .established .established x .negated
    first = x ∧ requestGround.expected first .established .negated =
      (match x with
       | .established => some true
       | .negated => some false
       | .undetermined => none) := by
  cases x <;> decide

-- 第70条：已确认活动时段及损害且无自身原因，单独改变义务违反事实。
example (x : FactStatus) :
    selfActivity.expected .established x .established .negated = x := by
  cases x <;> decide

-- 第71条：归责基础未定，已承担与未承担对追偿分量有不同影响。
example (x : FactStatus) :
    breach.expected .negated x .established = (x, x) ∧
    breach.expected x .negated .negated = (x, .negated) := by
  cases x <;> decide
