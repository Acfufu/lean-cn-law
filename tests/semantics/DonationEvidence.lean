import CnLaw.Semantics.Social.PublicWelfareDonation.AcceptanceAndUse

open CnLaw.Organization CnLaw.Semantics.PublicWelfareDonation

-- 第11、14、15、21条：主体或适用条件未定时，所有返回分量都应保留未定。
example (q : Recipient → FactStatus) (a b c : FactStatus) :
    disposition.expected .undetermined q a b = (.undetermined, .undetermined) ∧
    naming.expected .undetermined a b c = (.undetermined, .undetermined, .undetermined) ∧
    entry.expected .undetermined a b = (.undetermined, .undetermined, .undetermined) ∧
    inquiry.expected .undetermined a b c = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl, rfl, rfl⟩

-- 第28条：许可已确认却同时标为擅改用途，不能因未擅改性质就忽略输入冲突。
example (c : Change) :
    response.expected { c with
      recipient := .established
      permission := .established
      nature := .negated
      purpose := .established } = (.undetermined, .undetermined) := by
  rfl
