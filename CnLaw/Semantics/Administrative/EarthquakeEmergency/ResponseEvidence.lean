import CnLaw.Semantics.Administrative.EarthquakeEmergency.Response

/-!
# 地震监测保护、现场指挥与过渡安置的证据边界

[《中华人民共和国防震减灾法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201606/t20160602_780690.html)（2009-05-01 起施行的版本）。
第24、48、51、59至61条分别核查工程避害与补救、临震应急期宣布依据、特别重大灾害现场组织、过渡安置和用地交还。既有模型对工作组另查需要，对交还另查先后次序。
-/

namespace CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence
open CnLaw.Organization
open CnLaw.Semantics.EarthquakeEmergency.Response

/-- 工程类别已核定，设施或观测环境任一方面确定未能避害，才否定两方面均已避害。 -/
theorem avoidance_failed_iff (k : Option Project) (f e : FactStatus) :
    avoidance.expected k f e = .negated ↔ k ≠ none ∧ (f = .negated ∨ e = .negated) := by
  cases k with
  | none => simp [avoidance]
  | some p => cases p <;> simp [avoidance, projects, FactStatus.and_eq_negated_iff]

/-- 非国家重点工程、危害确实无法避免这一前提被排除、不能增建，任一即可排除增建路径。 -/
theorem addition_excluded_iff (k u f : FactStatus) :
    (remedy.expected k u f).1 = .negated ↔
      k = .negated ∨ u = .negated ∨ f = .negated := by
  simp [remedy, FactStatus.and_eq_negated_iff, or_assoc]

/-- 共同前提有一项被否定或确能增建时排除新建路径，未查清能否增建不能替代不能增建。 -/
theorem replacement_excluded_iff (k u f : FactStatus) :
    (remedy.expected k u f).2 = .negated ↔
      k = .negated ∨ u = .negated ∨ f = .established := by
  simp [remedy, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, or_assoc]

/-- 主体地域匹配后，未发布预报意见或未依据预报震情才排除本项宣布依据。 -/
theorem declaration_excluded_iff (g p b : FactStatus) :
    declaration.expected g p b = .negated ↔
      g = .established ∧ (p = .negated ∨ b = .negated) := by
  cases g <;> simp [declaration, FactStatus.and_eq_negated_iff]

/-- 仅在等级已核实且并非特别重大时，排除本款成立现场机构的条件。 -/
theorem field_excluded_iff (g : Option Grade) (n : FactStatus) :
    (fieldCommand.expected g n).1 = .negated ↔
      g = some .ordinary ∨ g = some .relativelyMajor ∨ g = some .major := by
  cases g with
  | none => cases n <;> decide
  | some k => cases k <;> cases n <;> decide

/-- 等级确属其他三级或确认没有设组需要，均足以排除本款工作组条件。 -/
theorem group_excluded_iff (g : Option Grade) (n : FactStatus) :
    (fieldCommand.expected g n).2 = .negated ↔
      g = some .ordinary ∨ g = some .relativelyMajor ∨ g = some .major ∨ n = .negated := by
  cases g with
  | none => cases n <;> decide
  | some k => cases k <;> cases n <;> decide

/-- 需要过渡安置与确保安全两项必须分别成立。 -/
theorem placement_ready_iff (n s : FactStatus) :
    placement.expected n s = .established ↔ n = .established ∧ s = .established :=
  FactStatus.and_eq_established_iff n s

/-- 确认无安置需要或确认安全未获保障，均可否定两项前提齐备。 -/
theorem placement_failed_iff (n s : FactStatus) :
    placement.expected n s = .negated ↔ n = .negated ∨ s = .negated :=
  FactStatus.and_eq_negated_iff n s

/-- 交通、恢复生产生活两项便利且活动断层和严重次生灾害风险区均排除，选址一项才为是。 -/
theorem site_ready_iff (s : Site) :
    siting.expected s = .established ↔
      (s.accessible = .established ∧ s.facilitatesRecovery = .established) ∧
      s.onActiveFault = .negated ∧ s.seriousSecondaryRisk = .negated := by
  simp [siting, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

/-- 任一便利条件被否定或任一危险区域被确认，选址即为否，即使其他事实未明。 -/
theorem site_failed_iff (s : Site) :
    siting.expected s = .negated ↔
      s.accessible = .negated ∨ s.facilitatesRecovery = .negated ∨
      s.onActiveFault = .established ∨ s.seriousSecondaryRisk = .established := by
  simp [siting, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, or_assoc]

/-- 尚未到期或已转为永久性用地，才否定本句交还义务的触发。 -/
theorem handback_not_due_iff (e p r b : FactStatus) :
    (handback.expected e p r b).1 = .negated ↔ e = .negated ∨ p = .established := by
  simp [handback, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 未到期、已转永久、未交还原使用者、未先复垦，逐项均能否定触发且履行这一合并判断。 -/
theorem handback_combined_failed_iff (e p r b : FactStatus) :
    (handback.expected e p r b).2 = .negated ↔
      e = .negated ∨ p = .established ∨ r = .negated ∨ b = .negated := by
  simp [handback, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, or_assoc]

/-- 到期未转永久且已交还时，复垦先后次序决定第二列，第一列仍肯定。 -/
theorem return_requires_prior_reclamation (b : FactStatus) :
    handback.expected .established .negated .established b = (.established, b) := by
  cases b <;> rfl

end CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence
