import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 采伐许可证的补充材料、年度限额与禁发事由

《中华人民共和国森林法》2019-12-28 修订，2020-07-01 施行。
https://www.forestry.gov.cn/c/www/gklcfl/300102.jhtml
2026-11-06 修改第25条和第74条第三款，未改本专题第58至60条。

限依法需要申领采伐许可证的同一申请。第58条查附加材料的提交义务。
第59、60条对已进入核发审查的申请查禁发与及时核发，两项均不推断实际发证。
-/

namespace CnLaw.Semantics.Ecology.ForestLaw.FellingPermit
open CnLaw CnLaw.Organization

/-- 实测量和适用于该量的门槛按同一单位精确换算。无法核对任一数时，整组传 none。 -/
@[legal_model] structure Measurement where
  actual : Nat
  threshold : Nat

@[legal_auxiliary "比较同一单位下的两个量，缺测不补零"]
private def exceeds : Option Measurement → FactStatus
  | none => .undetermined
  | some m => .ofBool (decide (m.threshold < m.actual))

/-- 面积、蓄积量分开比较，各自的门槛来自省级以上人民政府林业主管部门。 -/
@[legal_model] def surveyRequired :
    LegalModel (Option Measurement → Option Measurement → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_002", "2020-07-01"⟩ 58 "1"
        "超过省级以上人民政府林业主管部门规定面积或者蓄积量的，还应当提交伐区调查设计材料。"
     methods := [.literal]
     conclusion := "任一项严格超标即须另交伐区调查设计材料，两项均未超标才排除此项义务。"
     scopeNote := "不判断一般申请材料是否齐备，也不把应当提交等同于已提交。"
     externalFacts := ["本案面积和蓄积量及分别适用的规定值。"] },
   fun area volume => (exceeds area).or (exceeds volume)⟩

theorem survey_trigger (area volume : Option Measurement) :
    surveyRequired.expected area volume = .established ↔
      (∃ a, area = some a ∧ a.actual > a.threshold) ∨
      (∃ v, volume = some v ∧ v.actual > v.threshold) := by
  cases area <;> cases volume <;>
    simp [surveyRequired, exceeds, FactStatus.or_eq_established_iff,
      FactStatus.ofBool_eq_established_iff]

theorem survey_exclusion (area volume : Option Measurement) :
    surveyRequired.expected area volume = .negated ↔
      (∃ a, area = some a ∧ a.actual ≤ a.threshold) ∧
      (∃ v, volume = some v ∧ v.actual ≤ v.threshold) := by
  cases area <;> cases volume <;>
    simp [surveyRequired, exceeds, FactStatus.or_eq_negated_iff,
      FactStatus.ofBool_eq_negated_iff]

/-- 第60条第一项按原文整体核定。第三项的措施只核针对本项所涉上年度事件的措施。 -/
@[legal_model] structure History where
  closedForest : FactStatus
  felledLastYear : FactStatus
  renewalCompleted : FactStatus
  majorOvercutLastYear : FactStatus
  fireLastYear : FactStatus
  pestDisasterLastYear : FactStatus
  preventiveAndCorrectiveMeasures : FactStatus
  otherProhibition : FactStatus

@[legal_model] def statutoryBar : LegalModel (History → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_002", "2020-07-01"⟩ 60 "1"
        "有下列情形之一的，不得核发采伐许可证："
     supporting := [
       ⟨.inEdition ⟨"cn_07_002", "2020-07-01"⟩ 60 "1.1"
          "（一）采伐封山育林期、封山育林区内的林木；", .relatedProvision, "本次采伐的对象。"⟩,
       ⟨.inEdition ⟨"cn_07_002", "2020-07-01"⟩ 60 "1.2"
          "（二）上年度采伐后未按照规定完成更新造林任务；", .relatedProvision, "上年度采伐后的更新任务。"⟩,
       ⟨.inEdition ⟨"cn_07_002", "2020-07-01"⟩ 60 "1.3"
          "（三）上年度发生重大滥伐案件、森林火灾或者林业有害生物灾害，未采取预防和改进措施；",
          .relatedProvision, "上年度事件与相关措施一并核查。"⟩,
       ⟨.inEdition ⟨"cn_07_002", "2020-07-01"⟩ 60 "1.4"
          "（四）法律法规和国务院林业主管部门规定的禁止采伐的其他情形。",
          .relatedProvision, "保留其他法定禁伐情形。"⟩]
     methods := [.literal]
     conclusion := "四项择一。第二项须有上年度采伐，第三项须有上年度所列事件且未采取预防和改进措施。"
     scopeNote := "不自行界定封山育林范围、重大滥伐标准或措施充分性。"
     externalFacts := ["各项调查结果。更新完成指按规定完成，第四项依适用规范核对。"] },
   fun h =>
     let event := h.majorOvercutLastYear.or (h.fireLastYear.or h.pestDisasterLastYear)
     let renewal := h.felledLastYear.and h.renewalCompleted.not
     let response := event.and h.preventiveAndCorrectiveMeasures.not
     h.closedForest.or (renewal.or (response.or h.otherProhibition))⟩

theorem bar_trigger (h : History) :
    statutoryBar.expected h = .established ↔
      h.closedForest = .established ∨
      (h.felledLastYear = .established ∧ h.renewalCompleted = .negated) ∨
      ((h.majorOvercutLastYear = .established ∨ h.fireLastYear = .established ∨
         h.pestDisasterLastYear = .established) ∧ h.preventiveAndCorrectiveMeasures = .negated) ∨
      h.otherProhibition = .established := by
  simp only [statutoryBar, FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff]

theorem bar_exclusion (h : History) :
    statutoryBar.expected h = .negated ↔
      h.closedForest = .negated ∧
      (h.felledLastYear = .negated ∨ h.renewalCompleted = .established) ∧
      ((h.majorOvercutLastYear = .negated ∧ h.fireLastYear = .negated ∧
        h.pestDisasterLastYear = .negated) ∨ h.preventiveAndCorrectiveMeasures = .established) ∧
      h.otherProhibition = .negated := by
  simp only [statutoryBar, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 同一年度、同一限额核算范围，已占用量不含本次拟新增量。 -/
@[legal_model] structure Quota where
  used : Nat
  requested : Nat
  annual : Nat

@[legal_model] def overQuota : LegalModel (Option Quota → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_002", "2020-07-01"⟩ 59 "1"
        "符合林木采伐技术规程的，审核发放采伐许可证的部门应当及时核发采伐许可证。但是，审核发放采伐许可证的部门不得超过年采伐限额发放采伐许可证。"
     methods := [.literal]
     conclusion := "将拟发证新增量并入已占用量后比较，等于限额不属超过。"
     scopeNote := "只核本次拟发证是否超限。按统一精度计数，缺失或口径冲突传 none。"
     externalFacts := ["适用的年采伐限额、已占用量、本次拟计入量。"] },
   fun q => match q with
     | none => .undetermined
     | some a => .ofBool (decide (a.annual < a.used + a.requested))⟩

theorem quota_boundary (used requested annual : Nat) :
    overQuota.expected (some ⟨used, requested, annual⟩) =
      if used ≤ annual ∧ requested ≤ annual - used then .negated else .established := by
  simp only [overQuota]
  split <;> simp [FactStatus.ofBool_eq_negated_iff, FactStatus.ofBool_eq_established_iff] <;> omega

theorem quota_missing (q : Option Quota) :
    overQuota.expected q = .undetermined ↔ q = none := by
  cases q <;> simp [overQuota, FactStatus.ofBool_ne_undetermined]

/-- 依次为不得核发、应当及时核发。技术规程未满足本身不列入第60条。 -/
@[legal_model] def issuance :
    LegalModel (Option Quota → History → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := overQuota.reading.source
     supporting := [⟨statutoryBar.reading.source, .relatedProvision, "第60条四项独立限制核发。"⟩]
     methods := [.literal, .systematic]
     conclusion := "超限或命中第60条均不得核发。两类禁止均排除且符合技术规程时，应及时核发。"
     scopeNote := "限已进入核发审查的申请。只查本两条，不设及时的固定天数。"
     externalFacts := ["技术规程符合性、年度限额数据及第60条各项事实。"] },
   fun q h technical =>
     let barred := (overQuota.expected q).or (statutoryBar.expected h)
     (barred, technical.and barred.not)⟩

theorem prohibition_test (q : Option Quota) (h : History) (t : FactStatus) :
    ((issuance.expected q h t).1 = .established ↔
      (∃ a, q = some a ∧ a.annual < a.used + a.requested) ∨ statutoryBar.expected h = .established) ∧
    ((issuance.expected q h t).1 = .negated ↔
      (∃ a, q = some a ∧ a.used + a.requested ≤ a.annual) ∧ statutoryBar.expected h = .negated) := by
  cases q <;> simp [issuance, overQuota, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]

theorem timely_test (q : Option Quota) (h : History) (t : FactStatus) :
    ((issuance.expected q h t).2 = .established ↔
      t = .established ∧ (∃ a, q = some a ∧ a.used + a.requested ≤ a.annual) ∧
        statutoryBar.expected h = .negated) ∧
    ((issuance.expected q h t).2 = .negated ↔
      t = .negated ∨ (∃ a, q = some a ∧ a.annual < a.used + a.requested) ∨
        statutoryBar.expected h = .established) := by
  cases q <;> simp [issuance, overQuota, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, FactStatus.not_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]

theorem excess_blocks (a : Quota) (h : History) (t : FactStatus)
    (excess : a.annual < a.used + a.requested) :
    issuance.expected (some a) h t = (.established, .negated) := by
  simp [issuance, overQuota, excess, FactStatus.ofBool, FactStatus.or,
    FactStatus.not, FactStatus.and_negated]

/-- 在刚好用满限额且其余事由均排除时，火灾后的措施证据直接改变两项结论。 -/
theorem fire_at_limit (used extra : Nat) (measures : FactStatus) :
    issuance.expected (some ⟨used, extra, used + extra⟩)
      ⟨.negated, .negated, .undetermined, .negated, .established, .negated, measures, .negated⟩
      .established =
      match measures with
      | .established => (.negated, .established)
      | .negated => (.established, .negated)
      | .undetermined => (.undetermined, .undetermined) := by
  cases measures <;>
    simp [issuance, overQuota, statutoryBar, FactStatus.ofBool, FactStatus.not, FactStatus.or, FactStatus.and]

end CnLaw.Semantics.Ecology.ForestLaw.FellingPermit
