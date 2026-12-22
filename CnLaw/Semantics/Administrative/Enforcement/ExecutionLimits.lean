import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政强制法》立即决定、实际执行与追责

2011 年 6 月 30 日通过，2012 年 1 月 1 日施行。全国库行政法 S057。
第 37 条第 3 款审查决定时的事实。第 43 条、第 61 条第 4、5 项
回看行政机关实际实施的一次行政强制执行，各项事实均取自同一次执行。
-/

namespace CnLaw.Semantics.Administrative.Enforcement.ExecutionLimits
open CnLaw CnLaw.Organization

/-- 已有相应强制执行权的行政机关。两个迹象分别以有证据证明为准。 -/
@[legal_model] def immediate :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_057", "2012-01-01"⟩ 37 "3"
        "在催告期间，对有证据证明有转移或者隐匿财物迹象的，行政机关可以作出立即强制执行决定。"
     methods := [.literal]
     conclusion := "须在催告期间，两种迹象有一项获证实即可。该款授权作出立即强制执行决定。"
     scopeNote := "仅核本款授权。不能据此认定已作出决定或执行时情况紧急。"
     externalFacts := ["催告期间及转移、隐匿财物迹象的证据。"] },
   fun duringDemand transfer conceal => duringDemand.and (transfer.or conceal)⟩

theorem immediate_grounds (d t c : FactStatus) :
    (immediate.expected d t c = .established ↔
      d = .established ∧ (t = .established ∨ c = .established)) ∧
    (immediate.expected d t c = .negated ↔
      d = .negated ∨ (t = .negated ∧ c = .negated)) := by
  simp only [immediate, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

/-- 时段违法取决于实施时刻及当时的紧急情况。 -/
@[legal_model] def timeBreach :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_057", "2012-01-01"⟩ 43 "1"
        "行政机关不得在夜间或者法定节假日实施行政强制执行。但是，情况紧急的除外。"
     methods := [.literal]
     conclusion := "夜间和法定节假日任一满足即受限制，情况紧急排除本款时段禁止。"
     scopeNote := "不推导其他方面是否合法。"
     externalFacts := ["夜间、法定节假日、情况紧急分别核定。"] },
   fun night holiday urgent => (night.or holiday).and urgent.not⟩

theorem time_breach_iff (n h u : FactStatus) :
    (timeBreach.expected n h u = .established ↔
      (n = .established ∨ h = .established) ∧ u = .negated) ∧
    (timeBreach.expected n h u = .negated ↔
      (n = .negated ∧ h = .negated) ∨ u = .established) := by
  simp only [timeBreach, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, and_self]

/-- 方式违法。明列四种停供方式任一出现即属明列，其他同类方式另行核定。 -/
@[legal_model] def utilityBreach :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_057", "2012-01-01"⟩ 43 "2"
        "行政机关不得对居民生活采取停止供水、供电、供热、供燃气等方式迫使当事人履行相关行政决定。"
     methods := [.literal]
     conclusion := "针对居民生活、采用明列或同类方式、以此迫使履行相关行政决定，三者须同时满足。"
     scopeNote := "本款未援引前款紧急例外。单有居民停电事实不足以认定本款违法。"
     externalFacts := ["是否针对居民生活，是否有四种停供之一、其他同类方式及迫使当事人履行的目的。"] },
   fun resident listed other compel => resident.and ((listed.or other).and compel)⟩

theorem utility_breach_iff (r l o p : FactStatus) :
    (utilityBreach.expected r l o p = .established ↔
      r = .established ∧ (l = .established ∨ o = .established) ∧ p = .established) ∧
    (utilityBreach.expected r l o p = .negated ↔
      r = .negated ∨ (l = .negated ∧ o = .negated) ∨ p = .negated) := by
  simp only [utilityBreach, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

/-- 第 61 条只核第 4、5 项。两个触发事由共用法定后果，分别保留各自的判定。 -/
@[legal_model] structure Consequences where
  byTime : FactStatus
  byMethod : FactStatus
  correction : FactStatus
  disciplineOfPerson : FactStatus
  deriving DecidableEq, Repr

/-- 最后一项是所核人员是否属于直接负责的主管人员或其他直接责任人员。 -/
@[legal_model] def examine :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus → Consequences) :=
  ⟨{ source := .inEdition ⟨"cn_04_057", "2012-01-01"⟩ 61 "1"
        "行政机关实施行政强制，有下列情形之一的，由上级行政机关或者有关部门责令改正，对直接负责的主管人员和其他直接责任人员依法给予处分"
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_04_057", "2012-01-01"⟩ 61 "1.4"
          "（四）违反本法规定，在夜间或者法定节假日实施行政强制执行的；",
          .relatedProvision, "违反时段限制才触发第（四）项。"⟩,
       ⟨.inEdition ⟨"cn_04_057", "2012-01-01"⟩ 61 "1.5"
          "（五）对居民生活采取停止供水、供电、供热、供燃气等方式迫使当事人履行相关行政决定的；",
          .relatedProvision, "第（五）项独立列举违法方式。"⟩,
       ⟨timeBreach.reading.source, .relatedProvision, "确定时段限制和例外。"⟩,
       ⟨utilityBreach.reading.source, .relatedProvision, "确定强迫履行的禁止方式。"⟩]
     conclusion := "任一事由成立即应由上级行政机关或有关部门责令改正。处分还要核定具体人员的责任身份。"
     scopeNote := "只输出基于这两项的法定义务，不判断其他追责事由、处分种类或是否已落实。"
     externalFacts := ["第 43 条事实及所查人员在已查明违法行为中的责任身份。"] },
   fun n h u r l o p responsible =>
     let t := timeBreach.expected n h u
     let m := utilityBreach.expected r l o p
     let anyBreach := t.or m
     ⟨t, m, anyBreach, anyBreach.and responsible⟩⟩

/-- 从原始事实定义每一列的成立和否定。任一违法已确认时，另一项待核不妨碍责令改正。 -/
theorem consequences_iff (n h u r l o p a : FactStatus) :
    let result := examine.expected n h u r l o p a
    let t := (n = .established ∨ h = .established) ∧ u = .negated
    let noT := (n = .negated ∧ h = .negated) ∨ u = .established
    let m := r = .established ∧ (l = .established ∨ o = .established) ∧ p = .established
    let noM := r = .negated ∨ (l = .negated ∧ o = .negated) ∨ p = .negated
    (result.byTime = .established ↔ t) ∧ (result.byTime = .negated ↔ noT) ∧
    (result.byMethod = .established ↔ m) ∧ (result.byMethod = .negated ↔ noM) ∧
    (result.correction = .established ↔ t ∨ m) ∧
    (result.correction = .negated ↔ noT ∧ noM) ∧
    (result.disciplineOfPerson = .established ↔ (t ∨ m) ∧ a = .established) ∧
    (result.disciplineOfPerson = .negated ↔ (noT ∧ noM) ∨ a = .negated) := by
  simp only [examine, timeBreach, utilityBreach, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_established_iff,
    FactStatus.not_eq_negated_iff, and_self]

/-- 催告期间有隐匿迹象的证据。即使可作立即决定，夜间的紧急情况仍须单独审查。
紧急情况成立也不会排除对居民生活停电逼履行的追责。 -/
theorem immediate_decision_and_night_execution :
    immediate.expected .established .negated .established = .established ∧
    examine.expected .established .negated .negated .established .negated .negated
      .negated .established = ⟨.established, .negated, .established, .established⟩ ∧
    examine.expected .established .negated .established .established .negated .negated
      .negated .established = ⟨.negated, .negated, .negated, .negated⟩ ∧
    examine.expected .established .negated .established .established .established .negated
      .established .undetermined = ⟨.negated, .established, .established, .undetermined⟩ := by
  decide

end CnLaw.Semantics.Administrative.Enforcement.ExecutionLimits
