import CnLaw.Semantics.Economic.RuralRevitalization.LandUse

/-!
# 耕地保护、村庄撤并与落户条件的否定证据

[《中华人民共和国乡村振兴促进法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=88908)（2021-06-01 起施行的版本）。
第14、38、51、55、61、67条分别检查土地转换、耕地保护目标、建房、村庄撤并、进城落户、投入比例和地块资格。撤并沿用现有模型的解释，首列按意愿或程序任一违反判断，次列用两项同时违反的假设作对照。
-/

namespace CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence
open CnLaw.Organization
open CnLaw.Semantics.RuralRevitalization.LandUse

/-- 原地类非农用地或去向非建设用地，即可排除该项转换。 -/
theorem construction_excluded_iff (a b : FactStatus) :
    construction.expected a b = .negated ↔ a = .negated ∨ b = .negated :=
  FactStatus.and_eq_negated_iff a b

/-- 来源确非耕地，或林地、园地与其余转入用途全被排除，才排除此项管制。 -/
theorem conversion_excluded_iff (c r : FactStatus) (f : FarmUse → FactStatus) :
    controls.expected c f r = .negated ↔ c = .negated ∨
      (f .forest = .negated ∧ f .garden = .negated ∧ r = .negated) := by
  simp [controls, farmUses, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 同口径面积减少或质量确认未提高，任一项即使另一项待核也足以否定双目标。 -/
theorem preservation_failed_iff (areas : Option (Nat × Nat)) (q : FactStatus) :
    preservation.expected areas q = .negated ↔
      (match areas with | some (a,b) => b < a | none => False) ∨ q = .negated := by
  rcases areas with _ | ⟨a,b⟩
  · cases q <;> decide
  · by_cases h : a ≤ b
    · simp [preservation, FactStatus.and_eq_negated_iff, h, Nat.not_lt.mpr h]
    · simp [preservation, FactStatus.and_eq_negated_iff, h, Nat.lt_of_not_ge h]

/-- 建房、占用耕地、违法性中任一确定为否，才排除该行为特征。 -/
theorem housing_excluded_iff (b c u : FactStatus) :
    housing.expected b c u = .negated ↔ b = .negated ∨ c = .negated ∨ u = .negated := by
  simp [housing, FactStatus.and_eq_negated_iff]

/-- 确认没有撤并，或意愿与程序两项违反都已排除，才否定行为层面的禁令条件。 -/
theorem merger_conduct_excluded_iff (m w p : FactStatus) :
    mergerConduct.expected m w p = .negated ↔
      m = .negated ∨ (w = .negated ∧ p = .negated) := by
  simp [mergerConduct, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 首列肯定要求主体、本地撤并成立，违背意愿与程序违法只需确证一项。 -/
theorem merger_triggered_iff (s m w p : FactStatus) :
    (merger.expected s m w p).1 = .established ↔
      s = .established ∧ m = .established ∧ (w = .established ∨ p = .established) := by
  cases s <;> cases m <;> simp [merger, FactStatus.and, merger_notice]

/-- 首列为否要求主体、本地撤并成立且两项违反均已排除。 -/
theorem merger_excluded_iff (s m w p : FactStatus) :
    (merger.expected s m w p).1 = .negated ↔
      s = .established ∧ m = .established ∧ w = .negated ∧ p = .negated := by
  cases s <;> cases m <;> simp [merger, FactStatus.and, merger_conduct_excluded_iff]

/-- 对照列只在主体、本地撤并与两项违反全部确证时肯定。 -/
theorem both_defects_iff (s m w p : FactStatus) :
    (merger.expected s m w p).2 = .established ↔
      s = .established ∧ m = .established ∧ w = .established ∧ p = .established := by
  cases s <;> cases m <;> simp [merger, FactStatus.and_eq_established_iff]

/-- 对照列只要在范围内排除一项违反就为否，即使另一项待查。 -/
theorem both_defects_excluded_iff (s m w p : FactStatus) :
    (merger.expected s m w p).2 = .negated ↔
      s = .established ∧ m = .established ∧ (w = .negated ∨ p = .negated) := by
  cases s <;> cases m <;> simp [merger, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 主体和落户场景已核，明列三权与其余权利都未被要求退出，才排除此项禁令。 -/
theorem settlement_excluded_iff (s m r : FactStatus) (d : Right → FactStatus) :
    settlement.expected s m d r = .negated ↔ s = .established ∧ m = .established ∧
      d .contract = .negated ∧ d .homestead = .negated ∧
      d .distribution = .negated ∧ r = .negated := by
  cases s <;> cases m <;> simp [settlement, rights, FactStatus.and, FactStatus.or_eq_negated_iff]

/-- 两期按同一正分母精确计量，比例有效且后期不高于前期才为否。 -/
theorem investment_not_increased_iff (a b d : Nat) :
    investment.expected (some (a,b,d)) = .negated ↔ 0 < d ∧ b ≤ a ∧ a ≤ d := by
  simp [investment]
  split <;> simp <;> omega

/-- 地类不符、三类经营用途全被排除、未依法登记，任一足以否定地块条件。 -/
theorem parcel_excluded_iff (c o r : FactStatus) (p : Use → FactStatus) :
    parcel.expected c p o r = .negated ↔ c = .negated ∨
      (p .industry = .negated ∧ p .commerce = .negated ∧ o = .negated) ∨ r = .negated := by
  simp [parcel, uses, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

end CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence
