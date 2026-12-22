import CnLaw.Semantics.Administrative.Passport.Issuance

/-!
# 护照换补、宣布作废和两类限期拒发的证据边界

[《中华人民共和国护照法》](https://www.nia.gov.cn/n741440/n741547/c1014017/content.html)（2007-01-01 起施行的版本）。
把申请换补、依法应当宣布作废、已经发生无效事由分开核对。限期拒发则分别核刑罚执行完毕和被遣返回国两项起算事实，另查当前拒发事由。
-/

namespace CnLaw.Semantics.Administrative.Passport.IssuanceEvidence
open CnLaw.Organization
open CnLaw.Semantics.Passport.Issuance
open CnLaw.TimePeriod

theorem no_replacement_ground_iff (r : Replacement) :
    mayApply.expected r = .negated ↔
      (r.nearExpiry = .negated ∧ r.pagesNearlyUsed = .negated) ∧
      (r.damaged = .negated ∨ r.unusable = .negated) ∧
      (r.missing.lost = .negated ∧ r.missing.stolen = .negated) ∧
      r.otherJustifiedNeed = .negated := by
  simp only [mayApply, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem damage_requires_unusability (u : FactStatus) :
    mayApply.expected ⟨.negated, .negated, .established, u,
      ⟨.negated, .negated⟩, .negated⟩ = u := by
  cases u <;> rfl

theorem no_declaration_ground_iff (m : Missing) (n o : FactStatus) :
    declarationGround.expected m n o = .negated ↔
      (m.lost = .negated ∧ m.stolen = .negated) ∧ n = .negated ∧ o = .negated := by
  simp only [declarationGround, FactStatus.or_eq_negated_iff]

theorem invalidity_excluded_iff (f a b d : FactStatus) :
    invalid.expected f a b d = .negated ↔
      (f = .negated ∧ a = .negated) ∧ b = .negated ∧ d = .negated := by
  simp only [invalid, FactStatus.or_eq_negated_iff]

theorem missing_does_not_replace_declaration (r : Replacement) (n o declared : FactStatus)
    (h : r.missing.lost = .established ∨ r.missing.stolen = .established) :
    mayApply.expected r = .established ∧ declarationGround.expected r.missing n o = .established ∧
      invalid.expected .negated .negated .negated declared = declared := by
  obtain ⟨ha, hd⟩ := missing_routes r n o h
  exact ⟨ha, hd, by cases declared <;> rfl⟩

theorem unresolved_without_end_iff (d s lo hi : Ymd)
    (hd : d.valid = true) (hs : s.valid = true) (ord : d.lt s = false)
    (l : s.addMonthsInclusive? 6 = some lo) (u : s.addMonthsInclusive? 36 = some hi) :
    window d ⟨some s, none⟩ = .undetermined ↔ d.le lo = false ∧ hi.lt d = false := by
  obtain ⟨he, hn⟩ := unknown_end d s lo hi hd hs ord l u
  rw [FactStatus.eq_undetermined_iff_of_established_negated he hn]
  cases d.le lo <;> cases hi.lt d <;> decide

theorem expired_with_end_iff (d s lo hi e : Ymd)
    (hd : d.valid = true) (hs : s.valid = true) (ord : d.lt s = false)
    (l : s.addMonthsInclusive? 6 = some lo) (u : s.addMonthsInclusive? 36 = some hi) :
    window d ⟨some s, some e⟩ = .negated ↔
      e.valid = true ∧ lo.le e = true ∧ e.le hi = true ∧ d.le e = false := by
  rw [known_end d s lo hi e hd hs ord l u]
  split <;> simp [FactStatus.ofBool_eq_negated_iff] <;> grind

theorem temporary_excluded_iff (d : Ymd) (h : History) :
    temporary.expected d h = .negated ↔
      (h.borderCrimePunished = .negated ∨ window d h.completion = .negated) ∧
      (((h.returnedForExit = .negated ∧ h.returnedForStay = .negated) ∧
       h.returnedForWork = .negated) ∨ window d h.returnHome = .negated) := by
  simp only [temporary, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem completion_clock_alone (d : Ymd) (k r : Clock) :
    temporary.expected d ⟨.established, k, .negated, .negated, .negated, r⟩ =
      window d k := by
  simp [temporary, FactStatus.established_and,
    FactStatus.negated_and, FactStatus.or_negated]

theorem employment_return_clock (d : Ymd) (k r : Clock) (x y : FactStatus) :
    temporary.expected d ⟨.negated, k, x, y, .established, r⟩ =
      window d r := by
  simp [temporary, FactStatus.negated_and, FactStatus.or_established,
    FactStatus.established_and, FactStatus.negated_or]

theorem combined_pending_iff (c : Current) (d : Ymd) (h : History) :
    combined.expected c d h = .undetermined ↔
      (refusal.expected c = .undetermined ∧ temporary.expected d h ≠ .established) ∨
      (refusal.expected c ≠ .established ∧ temporary.expected d h = .undetermined) := by
  exact FactStatus.or_eq_undetermined_iff _ _

end CnLaw.Semantics.Administrative.Passport.IssuanceEvidence
