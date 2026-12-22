import CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFiling

/-!
# 车船税减免事由、纳税地点与车辆证明核查的否定条件

[《中华人民共和国车船税法》](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/ccs/202110/t460471.html)（2019-04-23 起施行的版本）。
该情形下三项依次为成立、待查、不成立。分别证明每项何时可以排除，并追溯减免授权事由及纳税地点的各个备选条件，防止一项待查掩盖另一项已经查实的事实。
-/

namespace CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFiling

theorem national_ground_negated_iff (s a d h p n : FactStatus) :
    nationalGround.expected s a d h p n = .negated ↔
      (s = .negated ∧ a = .negated) ∧
      (d = .negated ∨ h = .negated) ∧ (p = .negated ∨ n = .negated) := by
  simp only [nationalGround, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem provincial_class_negated_iff (t r u m w l : FactStatus) :
    provincialClass.expected t r u m w l = .negated ↔
      t = .negated ∧ (r = .negated ∨ u = .negated ∨
        (m = .negated ∧ w = .negated ∧ l = .negated)) := by
  simp only [provincialClass, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem unlisted_tracks_public_transport (t r u : FactStatus) :
    provincialClass.expected t r u .negated .negated .negated = t := by
  cases r <;> cases u <;> cases t <;> rfl

theorem location_established_iff (waived r a o m : FactStatus) :
    taxLocation.expected waived r a o m = .established ↔
      (waived = .established ∧ (o = .established ∨ m = .established)) ∨
      (waived = .negated ∧ (r = .established ∨ a = .established)) ∨
      (waived = .undetermined ∧ (r = .established ∨ a = .established) ∧
        (o = .established ∨ m = .established)) := by
  cases waived <;> simp [taxLocation, FactStatus.or_eq_established_iff]
  rw [← FactStatus.or_eq_established_iff, ← FactStatus.or_eq_established_iff]
  cases r.or a <;> cases o.or m <;> decide

theorem location_negated_iff (waived r a o m : FactStatus) :
    taxLocation.expected waived r a o m = .negated ↔
      (waived = .established ∧ o = .negated ∧ m = .negated) ∨
      (waived = .negated ∧ r = .negated ∧ a = .negated) ∨
      (waived = .undetermined ∧ (r = .negated ∧ a = .negated) ∧
        (o = .negated ∧ m = .negated)) := by
  cases waived <;> simp [taxLocation, FactStatus.or_eq_negated_iff]
  rw [← FactStatus.or_eq_negated_iff, ← FactStatus.or_eq_negated_iff]
  cases r.or a <;> cases o.or m <;> decide

theorem duty_negated_iff (r i p e c : FactStatus) :
    (vehicleProcedure.expected r i p e c).1 = .negated ↔
      r = .negated ∧ i = .negated := by
  exact FactStatus.or_eq_negated_iff r i

theorem provided_established_iff (r i p e c : FactStatus) :
    (vehicleProcedure.expected r i p e c).2.1 = .established ↔
      (r = .established ∨ i = .established) ∧ (p = .established ∨ e = .established) := by
  simp only [vehicleProcedure, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem provided_negated_iff (r i p e c : FactStatus) :
    (vehicleProcedure.expected r i p e c).2.1 = .negated ↔
      (r = .negated ∧ i = .negated) ∨ (p = .negated ∧ e = .negated) := by
  simp only [vehicleProcedure, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem checked_negated_iff (r i p e c : FactStatus) :
    (vehicleProcedure.expected r i p e c).2.2 = .negated ↔
      ((r = .negated ∧ i = .negated) ∨ (p = .negated ∧ e = .negated)) ∨ c = .negated := by
  simp only [vehicleProcedure, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem exemption_changes_submission_only (i e : FactStatus) :
    vehicleProcedure.expected .established i .negated e .negated =
      (.established, e, .negated) := by
  cases i <;> cases e <;> rfl

end CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence
