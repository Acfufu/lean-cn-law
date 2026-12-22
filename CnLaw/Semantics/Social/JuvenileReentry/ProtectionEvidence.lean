import CnLaw.Semantics.Social.JuvenileReentry.Protection

/-!
# 未成年人心理测评、安置帮教与反歧视的证据边界

[《中华人民共和国预防未成年人犯罪法》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2021/art_9e4015c0908a45d1ae98d0bc6bc95899.html)（2021-06-01 起施行的版本）。
分开核验办案机关的两项许可、分别执行与继续教育、接回通知与帮教义务、同等权利与违反禁止。对歧视另查责令改正和个人处分的不同要件。
-/

namespace CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence
open CnLaw.Organization
open CnLaw.Semantics.Social.JuvenileReentry.Protection

theorem survey_scope_exact (a n p r : FactStatus) :
    (assessment.expected a n p r).1 =
      if a = .established then .established else .undetermined := by
  cases a <;> rfl

theorem testing_negated_iff (a n p r : FactStatus) :
    (assessment.expected a n p r).2 = .negated ↔
      a = .established ∧ (n = .negated ∨ p = .negated ∨ r = .negated) := by
  cases a <;> simp [assessment, FactStatus.and_eq_negated_iff]

theorem custody_exclusion_and_community (e : Execution) :
    ((separation.expected e).1 = .negated ↔ e.detained = .negated ∧
      e.arrested = .negated ∧ e.servingInJuvenileFacility = .negated) ∧
    (separation.expected e).2 = e.community := by
  exact ⟨by simp only [separation, FactStatus.or_eq_negated_iff], rfl⟩

theorem custody_gap_negated_iff (e : Execution) (h m t : FactStatus) :
    custodyGap.expected e h m t = .negated ↔
      (e.detained = .negated ∧ e.arrested = .negated ∧ e.servingInJuvenileFacility = .negated) ∨
      h = .established ∧ m = .established ∧ t = .established := by
  simp only [custodyGap, separation, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

theorem schooling_negated_iff (e : Execution) (completed : FactStatus) :
    continuedSchooling.expected e completed = .negated ↔
      ((e.detained = .negated ∧ e.arrested = .negated ∧ e.servingInJuvenileFacility = .negated) ∧
        e.community = .negated) ∨ completed = .established := by
  simp only [continuedSchooling, separation, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem support_gaps_negated_iff (r n i a : FactStatus) :
    ((communitySupport.expected r n i a).1 = .negated ↔
      r = .established ∧ n = .established) ∧
    ((communitySupport.expected r n i a).2 = .negated ↔
      r = .established ∧ (i = .negated ∨ a = .established)) := by
  cases r <;> simp [communitySupport, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem release_routes_negated_iff (r a u : FactStatus) :
    ((releaseNotice.expected r a u).1 = .negated ↔
      r = .established ∧ (a = .established ∨ u = .established)) ∧
    ((releaseNotice.expected r a u).2.1 = .negated ↔
      r = .established ∧ a = .negated ∧ u = .negated) ∧
    (releaseNotice.expected r a u).2.2 =
      (if r = .established then .established else .undetermined) := by
  cases r <;> simp [releaseNotice, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem pickup_gap_negated_iff (r a u h l : FactStatus) :
    pickupNotice.expected r a u h l = .negated ↔
      r = .established ∧ ((a = .negated ∧ u = .negated) ∨
        h = .established ∨ l = .established) := by
  cases r <;> simp [pickupNotice, releaseNotice, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff, FactStatus.or_eq_established_iff]

theorem local_support_gap_negated_iff (s c r e a : FactStatus) :
    localSupport.expected s c r e a = .negated ↔
      s = .established ∧ ((c = .negated ∧ r = .negated) ∨
        e = .established ∧ a = .established) := by
  cases s <;> simp [localSupport, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

theorem equality_scope_negated_iff (t : Treatment) :
    (equality.expected t).1 = .negated ↔
      (t.released = .negated ∧ t.community = .negated) ∨
      t.inField .resumption = .negated ∧ t.inField .advancement = .negated ∧
      t.inField .employment = .negated ∧ t.coveredElsewhere = .negated := by
  simp [equality, namedFields, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem discrimination_negated_iff (t : Treatment) :
    (equality.expected t).2 = .negated ↔
      ((t.released = .negated ∧ t.community = .negated) ∨
       t.inField .resumption = .negated ∧ t.inField .advancement = .negated ∧
       t.inField .employment = .negated ∧ t.coveredElsewhere = .negated) ∨
      t.discrimination = .negated := by
  change ((equality.expected t).1.and t.discrimination) = .negated ↔ _
  rw [FactStatus.and_eq_negated_iff, equality_scope_negated_iff]

theorem discipline_negated_and_order_ground (t : Treatment) (o f p : FactStatus) :
    (redress.expected t o f p).1 = (equality.expected t).2 ∧
    ((redress.expected t o f p).2 = .negated ↔
      (o = .established ∧ p = .established) ∧
      ((((t.released = .negated ∧ t.community = .negated) ∨
        t.inField .resumption = .negated ∧ t.inField .advancement = .negated ∧
        t.inField .employment = .negated ∧ t.coveredElsewhere = .negated) ∨
        t.discrimination = .negated) ∨ f = .negated)) := by
  refine ⟨rfl, ?_⟩
  by_cases h : o = .established ∧ p = .established <;>
    simp [redress, h, FactStatus.and_eq_negated_iff, discrimination_negated_iff]

end CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence
