import CnLaw.Semantics.Administrative.CulturalRelics.Discovery

open CnLaw.Organization CnLaw.Semantics.CulturalRelics.Discovery

-- 条号属于来源定位，不能从业务函数的输出推得。
example : discoveryText.provision.article = 46 ∧ ownershipText.provision.article = 46 ∧
    sortingText.provision.article = 76 ∧ sanctionText.provision.article = 91 := by decide

-- 第46条：仅疑似时，是否报告与确认为文物是两个不同问题。
example (s : FactStatus) : discovery .established .negated s = (s, .negated) := by
  cases s <;> decide

-- 第76条：主体已确认，混入事实单独待核。
example (m : FactStatus) :
    jointSorting .negated .negated .negated .established m = m := by
  cases m <;> decide

-- 第91条：分别隔离拒不交出、违反移交规定两条路径。
example (x : FactStatus) :
    consequences .established .negated x .negated .established = (x, x) ∧
    sortingConsequences .negated .negated .negated x .negated = (x, .negated) ∧
    sortingConsequences .established .established .established x .established =
      (.negated, .negated) := by
  cases x <;> decide

-- 履行移交与否仅影响补偿分量。改变它无法改变这里读取的移交义务。
example (h n r x y : FactStatus) :
    (disposition h n r x).2.1 = (disposition h n r y).2.1 := by rfl
