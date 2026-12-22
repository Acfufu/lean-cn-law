import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.OpenEnumeration

/-!
# 《中华人民共和国民法典》第1180、1181条的死亡赔偿金与侵权请求权

法源为2020年5月28日通过、2021年1月1日施行的《中华人民共和国民法典》
侵权责任编第二章（`cn_03_001`，`corpus/civil_code_tort.md`）。
第1180条判断能否采用同一数额。第1181条分别核对近亲属、承继权利的组织
和实际支付费用的人。侵权责任本身的成立、金额及清偿范围另行认定。
-/

namespace CnLaw.Semantics.CivilCommercial.Tort.DeathCompensationClaims

open CnLaw CnLaw.Organization
open CnLaw.Semantics.ComparisonConditions (Residual)

/-! ## 同一数额确定死亡赔偿金的许可 -/

@[legal_model] structure DeathGroup where
  /-- 本次核对的死亡人数是否达到条文所称的“多人”。 -/
  multipleDeaths : FactStatus
  /-- 这组死亡是否均由同一侵权行为造成。 -/
  sameTortCausedDeaths : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1180EqualAmount : LegalModel (DeathGroup → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1180 "1"
       "因同一侵权行为造成多人死亡的，可以以相同数额确定死亡赔偿金。"
     methods := [.literal]
     conclusion := "同一侵权行为造成多人死亡时，可以相同数额确定死亡赔偿金。"
     scopeNote := "只判断采用相同数额的许可。是否采用、具体金额及其他赔偿项目另行确定。"
     externalFacts := ["是否有多人死亡", "各人的死亡是否均由同一侵权行为造成"] },
   fun f => f.multipleDeaths.and f.sameTortCausedDeaths⟩

theorem art1180_equal_amount_iff (f : DeathGroup) :
    art1180EqualAmount.expected f = .established ↔
      f.multipleDeaths = .established ∧ f.sameTortCausedDeaths = .established := by
  simp only [art1180EqualAmount, FactStatus.and_eq_established_iff]

theorem art1180_equal_amount_negated_iff (f : DeathGroup) :
    art1180EqualAmount.expected f = .negated ↔
      f.multipleDeaths = .negated ∨ f.sameTortCausedDeaths = .negated := by
  simp only [art1180EqualAmount, FactStatus.and_eq_negated_iff]

/-- 已有多人死亡，尚未查明是否源于同一行为时，采用相同数额的许可仍待核。 -/
theorem art1180_common_cause (cause : FactStatus) :
    art1180EqualAmount.expected ⟨.established, cause⟩ = cause := by
  cases cause <;> rfl

/-! ## 近亲属与实际支付费用的人可以是不同的人 -/

@[legal_model] structure DeathClaim where
  /-- 被侵权人死亡。 -/
  victimDied : FactStatus
  /-- 本次请求人是被侵权人的近亲属。 -/
  closeRelative : FactStatus
  /-- 本次请求人实际支付了所核对的这笔费用。 -/
  paidByClaimant : FactStatus
  /-- 这笔费用是被侵权人的医疗费或丧葬费。 -/
  medicalOrFuneral : FactStatus
  /-- 个案认定该费用属于“等”涵盖的其他费用。 -/
  otherCoveredExpense : FactStatus
  /-- 这笔费用合理。 -/
  reasonable : FactStatus
  /-- 侵权人已经支付本次请求涉及的同一笔费用。 -/
  paidByTortfeasor : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1181Relative : LegalModel (DeathClaim → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1181 "1"
       "被侵权人死亡的，其近亲属有权请求侵权人承担侵权责任。被侵权人为组织，该组织分立、合并的，承继权利的组织有权请求侵权人承担侵权责任。"
     methods := [.literal]
     conclusion := "被侵权人死亡，其近亲属有权请求侵权人承担侵权责任。"
     scopeNote := "仅核对第一款第一句的请求主体。该人是否支付费用由第二款另行判断。"
     externalFacts := ["被侵权人是否死亡", "请求人是否属于其近亲属"] },
   fun f => f.victimDied.and f.closeRelative⟩

theorem art1181_relative_iff (f : DeathClaim) :
    art1181Relative.expected f = .established ↔
      f.victimDied = .established ∧ f.closeRelative = .established := by
  simp only [art1181Relative, FactStatus.and_eq_established_iff]

theorem art1181_relative_negated_iff (f : DeathClaim) :
    art1181Relative.expected f = .negated ↔
      f.victimDied = .negated ∨ f.closeRelative = .negated := by
  simp only [art1181Relative, FactStatus.and_eq_negated_iff]

/-! ## 组织分立或合并后的权利承继 -/

@[legal_model] structure SuccessionClaim where
  /-- 被侵权人为组织。 -/
  injuredOrganization : FactStatus
  /-- 该组织发生分立。 -/
  division : FactStatus
  /-- 该组织发生合并。 -/
  merger : FactStatus
  /-- 提出请求的组织承继了所涉权利。 -/
  successorToRight : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1181Successor : LegalModel (SuccessionClaim → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1181 "1"
       "被侵权人死亡的，其近亲属有权请求侵权人承担侵权责任。被侵权人为组织，该组织分立、合并的，承继权利的组织有权请求侵权人承担侵权责任。"
     methods := [.literal]
     conclusion := "被侵权的组织发生分立或者合并，承继所涉权利的组织有权请求侵权人承担侵权责任。"
     scopeNote := "仅核对第一款第二句。应分别查明组织变动和所涉权利的归属。"
     externalFacts := ["被侵权人的组织身份", "分立、合并的事实", "请求组织对所涉权利的承继"] },
   fun f =>
     let change : FactStatus := f.division.or f.merger
     let basis : FactStatus := f.injuredOrganization.and change
     basis.and f.successorToRight⟩

theorem art1181_successor_iff (f : SuccessionClaim) :
    art1181Successor.expected f = .established ↔
      (f.injuredOrganization = .established ∧
        (f.division = .established ∨ f.merger = .established)) ∧
        f.successorToRight = .established := by
  simp only [art1181Successor, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem art1181_successor_negated_iff (f : SuccessionClaim) :
    art1181Successor.expected f = .negated ↔
      (f.injuredOrganization = .negated ∨
        (f.division = .negated ∧ f.merger = .negated)) ∨
        f.successorToRight = .negated := by
  simp only [art1181Successor, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem art1181_succession_required (right : FactStatus) :
    art1181Successor.expected ⟨.established, .established, .negated, right⟩ = right ∧
    art1181Successor.expected ⟨.established, .negated, .established, right⟩ = right := by
  cases right <;> decide

/-! ## 支付合理费用者的请求与侵权人已支付该费用的例外 -/

@[legal_model] def art1181Expense : LegalModel (DeathClaim → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1181 "2"
       "被侵权人死亡的，支付被侵权人医疗费、丧葬费等合理费用的人有权请求侵权人赔偿费用，但是侵权人已经支付该费用的除外。"
     methods := [.literal]
     conclusion := "被侵权人死亡，支付其医疗费、丧葬费等合理费用的人有权请求侵权人赔偿该费用，但侵权人已经支付该费用的除外。"
     scopeNote := "按请求人和同一费用逐笔核对。其他费用的范围、合理性、部分付款的归属与余额由外部认定。"
     externalFacts := ["被侵权人死亡", "请求人的实际支付", "费用类别和合理性", "侵权人是否已付该笔费用"] },
   fun f =>
     let covered : FactStatus := (Residual.explicit DeathClaim.otherCoveredExpense).assess f.medicalOrFuneral f
     let paid : FactStatus := f.victimDied.and f.paidByClaimant
     let eligible : FactStatus := covered.and f.reasonable
     let basis : FactStatus := paid.and eligible
     basis.and f.paidByTortfeasor.not⟩

theorem art1181_expense_iff (f : DeathClaim) :
    art1181Expense.expected f = .established ↔
      ((f.victimDied = .established ∧ f.paidByClaimant = .established) ∧
        ((f.medicalOrFuneral = .established ∨ f.otherCoveredExpense = .established) ∧
          f.reasonable = .established)) ∧ f.paidByTortfeasor = .negated := by
  simp only [art1181Expense, Residual.assess, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art1181_expense_negated_iff (f : DeathClaim) :
    art1181Expense.expected f = .negated ↔
      ((f.victimDied = .negated ∨ f.paidByClaimant = .negated) ∨
        ((f.medicalOrFuneral = .negated ∧ f.otherCoveredExpense = .negated) ∨
          f.reasonable = .negated)) ∨ f.paidByTortfeasor = .established := by
  simp only [art1181Expense, Residual.assess, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 被侵权人已经死亡。近亲属身份与是否支付合理医疗费各自决定一条请求路径。 -/
theorem art1181_independent_claims (kin payer : FactStatus) :
    let f : DeathClaim :=
      ⟨.established, kin, payer, .established, .negated, .established, .negated⟩
    art1181Relative.expected f = kin ∧ art1181Expense.expected f = payer := by
  cases kin <;> cases payer <;> decide

/-- 支付者不属于近亲属，费用也未被点名时，保留对其他费用的个案评价。 -/
theorem art1181_other_expense (other : FactStatus) :
    art1181Expense.expected
      ⟨.established, .negated, .established, .negated, other, .established, .negated⟩ =
      other := by
  cases other <;> rfl

/-- 侵权人已付同一笔费用时，即使其他事实待核，也能确定第二款的例外适用。 -/
theorem art1181_already_paid (f : DeathClaim) :
    art1181Expense.expected { f with paidByTortfeasor := .established } = .negated := by
  rw [art1181_expense_negated_iff]
  exact Or.inr rfl

/-- 付款待核时，在其余条件成立的前提下保留待核。第一款的身份判断不受影响。 -/
theorem art1181_payment_status (status : FactStatus) :
    let f : DeathClaim :=
      ⟨.established, .established, .established, .established, .negated, .established, status⟩
    art1181Relative.expected f = .established ∧ art1181Expense.expected f = status.not := by
  cases status <;> decide

example :
    [art1180EqualAmount.reading, art1181Relative.reading, art1181Successor.reading,
      art1181Expense.reading].map (fun r =>
        (r.source.provision.article.base, r.source.provision.paragraph)) =
      [(1180, "1"), (1181, "1"), (1181, "1"), (1181, "2")] := rfl

end CnLaw.Semantics.CivilCommercial.Tort.DeathCompensationClaims
