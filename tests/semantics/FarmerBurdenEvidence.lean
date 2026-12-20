import CnLaw.Semantics.Economic.Agriculture.FarmerBurdens

open CnLaw.Organization CnLaw.Semantics.Economic.Agriculture.FarmerBurdens

-- 第98、67条：组织进入扩大范围，不能替代农民个人。
example : subjectScopeBinding.expected.1 (some .agriculturalOrganization) = .negated ∧
    subjectScopeBinding.expected.2 (some .agriculturalOrganization) = .established := by decide

-- 对外绑定的槽位须与各自接口一致，包括类型相同而用途不同的函数。
example : art67RulesBinding.expected =
    (hasArt67Basis, art67Violation, art67RefusalRightLiteral, art67RefusalRightSystematic) := by rfl
example : art93LiabilityBinding.expected =
    (art93StopAndNotice, art93RestitutionFen, art93DisciplineClauseBound,
      art93DisciplineBroad, art93CriminalReferral) := by rfl
example : art73And95Binding.expected =
    (art73MajorityVote, art73WithinCap, art73LawfulFundAndLabor, art95TownshipRefundFen) := by rfl
example : art74And96Binding.expected =
    (art74Violation, art96RefundFen, art96Discipline, art96Damages) := by rfl

-- 第67条：区分无依据、依据待核，以及有依据但未公示。
example :
    art67Violation .adminFee (some .farmer) (some .law) .established = .negated ∧
    art67Violation .adminFee (some .farmer) (some .law) .negated = .established ∧
    art67Violation .adminFee (some .farmer) none .established = .undetermined ∧
    art67Violation .adminFee (some .farmer) (some .none) .established = .established ∧
    art67Violation .adminFee (some .otherParty) (some .none) .negated = .negated ∧
    art67Violation .fine (some .farmer) (some .rule) .negated = .negated ∧
    art67Violation .fine (some .otherParty) (some .none) .established = .negated ∧
    art67Violation .exaction (some .farmer) none .negated = .undetermined ∧
    art67RefusalRightLiteral .fine none (some .none) = .undetermined ∧
    art67RefusalRightLiteral .fine (some .otherParty) (some .none) = .negated := by decide

-- 第93条：两种解释分别验证。任一责任人身份成立即足，不能丢弃违法前提。
example (v : FactStatus) :
    art93DisciplineClauseBound v .established .negated .established = v ∧
    art93DisciplineClauseBound v .established .established .negated = v ∧
    art93DisciplineClauseBound .established .established v .negated = v ∧
    art93DisciplineBroad v .established .negated = v ∧
    art93DisciplineBroad .established .negated v = v ∧
    art93CriminalReferral .established v .established = v := by
  cases v <;> decide

-- 第73条：已过多数且未超限，也无法补足主体或目的证据。
example :
    art73LawfulFundAndLabor none (some .publicWelfare) (some true) .established .negated =
      .undetermined ∧
    art73LawfulFundAndLabor (some .villagersCommittee) none (some true) .established .negated =
      .undetermined := by decide

-- 第96条：主管人员资格与损失因果关系分别进入处分、赔偿判定。
example (x : FactStatus) :
    art96Discipline .established .established x .negated = x ∧
    art96Damages .established x = x := by
  cases x <;> decide
