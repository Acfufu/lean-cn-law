import CnLaw.Semantics.Ecology.Fisheries.Licensing

/-!
# 捕捞发证、持证作业与船检顺序的否定条件

[《中华人民共和国渔业法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202609/t20260908_1165306.shtml)（2026-05-01 起施行的版本）。
第31至36条区分船网工具指标、发证层级、他国管辖海域批准、许可条件、地方限额、证载要求、核定航区与下水前检验。无船例外只涉及船证。无证和发证情况未查明分别处理。
-/

namespace CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Fisheries.Licensing

/-- 确认无需指标或申请检验前已取得指标，才排除此项顺序违反。 -/
theorem early_application_excluded_iff (r p : FactStatus) :
    premature.expected r p = .negated ↔ r = .negated ∨ p = .established := by
  cases r <;> cases p <;> decide

/-- 确无证、县级证遇规定渔场或公海、省级证遇公海，恰好穷尽层级检查为否的情形。 -/
theorem issuer_insufficient_iff (a : Option (Option Tier)) (g h : FactStatus) :
    issuer.expected a g h = .negated ↔
      a = some none ∨
      (a = some (some .county) ∧ (g = .established ∨ h = .established)) ∨
      (a = some (some .province) ∧ h = .established) := by
  rcases a with _ | _ | t
  · cases g <;> cases h <;> decide
  · cases g <;> cases h <;> decide
  · cases t <;> cases g <;> cases h <;> decide

/-- 中央证满足本项，省级证须排除公海，县级证还须排除规定渔场。 -/
theorem issuer_sufficient_iff (a : Option (Option Tier)) (g h : FactStatus) :
    issuer.expected a g h = .established ↔
      a = some (some .central) ∨
      (a = some (some .province) ∧ h = .negated) ∨
      (a = some (some .county) ∧ g = .negated ∧ h = .negated) := by
  rcases a with _ | _ | t
  · cases g <;> cases h <;> decide
  · cases g <;> cases h <;> decide
  · cases t <;> cases g <;> cases h <;> decide

/-- 排除在他国管辖海域作业或确认已获法定批准，才排除此项违反。 -/
theorem foreign_breach_excluded_iff (f a : FactStatus) :
    foreignBreach.expected f a = .negated ↔ f = .negated ∨ a = .established := by
  cases f <;> cases a <;> decide

/-- 确认不用船或三证齐备，另须渔具、方法和其他条件全部符合。 -/
theorem eligibility_passed_iff (b o : FactStatus) (d : Document → FactStatus)
    (s : Standard → FactStatus) :
    eligibility.expected b d s o = .established ↔
      (b = .negated ∨ (d .ownership = .established ∧ d .nationality = .established ∧
        d .inspection = .established)) ∧ s .gear = .established ∧
        s .method = .established ∧ o = .established := by
  simp [eligibility, documents, standards, FactStatus.all, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff, and_assoc]

/-- 船证欠缺只有确认用船时才足以否定。渔具、方法或其他条件不符均可独立否定。 -/
theorem eligibility_failed_iff (b o : FactStatus) (d : Document → FactStatus)
    (s : Standard → FactStatus) :
    eligibility.expected b d s o = .negated ↔
      (b = .established ∧ (d .ownership = .negated ∨ d .nationality = .negated ∨
        d .inspection = .negated)) ∨ s .gear = .negated ∨ s .method = .negated ∨
        o = .negated := by
  simp [eligibility, documents, standards, FactStatus.all, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff, or_assoc]

/-- 上级限额不符独立否定地方检查，不依赖用船或材料能否查清。 -/
theorem local_check_failed_iff (b o q : FactStatus) (d : Document → FactStatus)
    (s : Standard → FactStatus) :
    localCheck.expected b d s o q = .negated ↔
      (b = .established ∧ (d .ownership = .negated ∨ d .nationality = .negated ∨
        d .inspection = .negated)) ∨ s .gear = .negated ∨ s .method = .negated ∨
        o = .negated ∨ q = .negated := by
  simp [localCheck, FactStatus.and_eq_negated_iff, eligibility_failed_iff, or_assoc]

/-- 用船待查、国籍证书确认欠缺、其余非船证条件满足时，许可条件待核，限额不符仍否定地方检查。 -/
theorem missing_nationality_pending (d : Document → FactStatus) (h : d .nationality = .negated) :
    eligibility.expected .undetermined d (fun _ => .established) .established = .undetermined ∧
    localCheck.expected .undetermined d (fun _ => .established) .established .negated = .negated := by
  simp [localCheck, eligibility, standards, documents, h, FactStatus.all]
  cases d .ownership <;> cases d .inspection <;> decide

/-- 含其他证载要求在内，任一项确认违反就否定本项符合性，反之亦然。 -/
theorem terms_failed_iff (ok : Term → FactStatus) :
    compliance.expected ok = .negated ↔ ∃ t, ok t = .negated := by
  have mem (t : Term) : t ∈ terms.expected := by cases t <;> decide
  simp [compliance, FactStatus.all_eq_negated_iff, mem]

/-- 航行、作业两方面均确认未越区才排除这项违反。 -/
theorem outside_zone_excluded_iff (s w : FactStatus) :
    zoneBreach.expected s w = .negated ↔ s = .negated ∧ w = .negated :=
  FactStatus.or_eq_negated_iff s w

/-- 至少命中一类船舶且事前已经检验合格，才否定检验顺序违反。 -/
theorem inspection_breach_excluded_iff (f : VesselCase → FactStatus) (p : FactStatus) :
    inspectionBreach.expected f p = .negated ↔
      (f .built = .established ∨ f .modified = .established ∨
       f .purchased = .established ∨ f .imported = .established) ∧ p = .established := by
  simp [inspectionBreach, vessels, eq_comm (a := FactStatus.established)]
  split <;> cases p <;> simp_all [FactStatus.not]

end CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence
