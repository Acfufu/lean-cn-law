import CnLaw.Semantics.Economic.AgriProductQuality.OriginLabeling

/-!
# 农产品冷链、储运和销售标识的缺项判断

[《中华人民共和国农产品质量安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html)（2023-01-01 起施行的版本）。
第33、35、38、43、44条分别检查冷链、器具、混储混运、售前形式与标识。逐项区分已确认的缺项、尚缺证据和不在核查范围内的情形。器具检查问是否符合要求，混储混运检查问是否发生禁止行为，两列方向相反。
-/

namespace CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence
open CnLaw.Organization
open CnLaw.Semantics.AgriProductQuality.OriginLabeling

/-- 仅在主体已核实且明列对象或其他适用要求至少一项确定未履行时，检查结果为否。 -/
theorem cold_check_failed_iff (o : FactStatus) (f : ColdObject → FactStatus) (r : FactStatus) :
    coldChecks.expected o f r = .negated ↔
      o = .established ∧ ((∃ x, f x = .negated) ∨ r = .negated) := by
  have mem (x : ColdObject) : x ∈ coldObjects.expected := by cases x <;> decide
  cases o <;> simp [coldChecks, FactStatus.and_eq_negated_iff,
    FactStatus.all_eq_negated_iff, mem]

/-- 器具一列为是当且仅当各类均安全且无害，与是否混运无关。 -/
theorem gear_passed_iff (s h : Gear → FactStatus) (a b : FactStatus) :
    (handling.expected s h a b).1 = .established ↔
      ∀ x, s x = .established ∧ h x = .established := by
  have mem (x : Gear) : x ∈ gearList.expected := by cases x <;> decide
  simp [handling, FactStatus.all_eq_established_iff, FactStatus.and_eq_established_iff, mem]

/-- 任一类安全性或无害性确定为否，足以使器具一列为否，反之亦然。 -/
theorem gear_failed_iff (s h : Gear → FactStatus) (a b : FactStatus) :
    (handling.expected s h a b).1 = .negated ↔
      ∃ x, s x = .negated ∨ h x = .negated := by
  have mem (x : Gear) : x ∈ gearList.expected := by cases x <;> decide
  simp [handling, FactStatus.all_eq_negated_iff, FactStatus.and_eq_negated_iff, mem]

/-- 同储与同运都已否定才排除禁混行为，无需先证明器具合格。 -/
theorem mixing_excluded_iff (s h : Gear → FactStatus) (a b : FactStatus) :
    (handling.expected s h a b).2 = .negated ↔ a = .negated ∧ b = .negated :=
  FactStatus.or_eq_negated_iff a b

/-- 器具无已知缺项但有安全性待查时，首列待核。与有毒有害物质同储即使混运未核也使第二列为是。 -/
theorem gear_pending_with_storage (s h : Gear → FactStatus) (m : FactStatus)
    (clean : ∀ x, s x ≠ .negated ∧ h x ≠ .negated) (pending : ∃ x, s x = .undetermined) :
    handling.expected s h .established m = (.undetermined, .established) := by
  apply Prod.ext
  · apply (FactStatus.eq_undetermined_iff_not_established_and_not_negated _).2
    simp only [ne_eq, gear_passed_iff, gear_failed_iff]
    obtain ⟨x, hx⟩ := pending
    exact ⟨fun all => by have := (all x).1; simp [hx] at this,
      fun ⟨y, hy⟩ => hy.elim (clean y).1 (clean y).2⟩
  · rfl

/-- 主体与适用要求已核实，且两条适用路径均未完成，才明确否定售前形式。 -/
theorem presale_failed_iff (w : Option Seller) (r p m : FactStatus) :
    beforeSale.expected w r p m = .negated ↔
      w ≠ none ∧ r = .established ∧ p = .negated ∧ m = .negated := by
  cases w with
  | none => simp [beforeSale]
  | some s =>
    have mem : s ∈ sellers.expected := by cases s <;> decide
    cases r <;> simp [beforeSale, mem, FactStatus.or_eq_negated_iff]

/-- 明列六项中任一项确定缺失，信息齐备一列才为否。 -/
theorem particulars_failed_iff (f : Detail → FactStatus) (u n : FactStatus) :
    (labelCheck.expected f u n).1 = .negated ↔ ∃ x, f x = .negated := by
  have mem (x : Detail) : x ∈ details.expected := by cases x <;> decide
  simp [labelCheck, FactStatus.all_eq_negated_iff, mem]

/-- 确认没有使用或已按规定标名，即可排除这一遗漏。 -/
theorem additive_omission_excluded_iff (f : Detail → FactStatus) (u n : FactStatus) :
    (labelCheck.expected f u n).2 = .negated ↔ u = .negated ∨ n = .established := by
  simp [labelCheck, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 产地未核、其余五项齐备时，使用添加剂却确认未标名的结论仍为是。 -/
theorem origin_pending_additive_missing (f : Detail → FactStatus)
    (origin : f .origin = .undetermined) (others : ∀ x, x ≠ .origin → f x = .established) :
    labelCheck.expected f .established .negated = (.undetermined, .established) := by
  apply Prod.ext
  · apply (FactStatus.eq_undetermined_iff_not_established_and_not_negated _).2
    simp only [ne_eq, produce_label_details, particulars_failed_iff]
    constructor
    · intro h
      have := h .origin
      simp [origin] at this
    · rintro ⟨x, hx⟩
      by_cases e : x = .origin
      · simp [e, origin] at hx
      · simp [others x e] at hx
  · rfl

/-- 属性已否或已按规定标识，才排除这一专门标识遗漏。 -/
theorem bio_omission_excluded_iff (g l : FactStatus) :
    bioLabelOmission.expected g l = .negated ↔ g = .negated ∨ l = .established := by
  cases g <;> cases l <;> decide

/-- 确认无需检疫或标志与证明两者齐备，才排除附件遗漏。 -/
theorem quarantine_omission_excluded_iff (r : FactStatus) (f : Attachment → FactStatus) :
    quarantineOmission.expected r f = .negated ↔
      r = .negated ∨ (f .mark = .established ∧ f .certificate = .established) := by
  change r.and ((f .mark).and ((f .certificate).and .established)).not = .negated ↔ _
  cases r <;> cases f .mark <;> cases f .certificate <;> decide

end CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence
