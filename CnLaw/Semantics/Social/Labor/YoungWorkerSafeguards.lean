import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 未成年工的岗位限制与定期健康检查

《中华人民共和国劳动法》（2018-12-29 修正）第58条第2款、第64、65条。
限劳动者身份、用人单位和适用版本已确定的场景。每次核对同一人、同一时点。
核对以往检查时使用当期年龄，满十八周岁时的配套检查另核。
年龄按已核实的周岁输入。定期检查和岗位限制分别判断。
-/

namespace CnLaw.Semantics.Social.Labor.YoungWorkerSafeguards

open CnLaw CnLaw.Organization

@[legal_source] def ageProvision : LawSource.SourceText :=
  .inEdition ⟨"cn_06_010", "2018-12-29"⟩ 58 "2"
    "未成年工是指年满十六周岁未满十八周岁的劳动者。"

/-- 只判定第58条所称未成年工。低于下限时不对能否招用作判断。 -/
@[legal_model] def youngWorker : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := ageProvision
     methods := [.literal]
     conclusion := "满十六周岁当天进入本条范围，满十八周岁当天退出。"
     scopeNote := "只处理已确定劳动者身份的人员，不判定招用是否合法。"
     externalFacts := ["相关时点已满的周岁数。年龄未查明用 none。"] },
   fun age => match age with
     | none => .undetermined
     | some years => if 16 ≤ years ∧ years < 18 then .established else .negated⟩

/-- 分别核实同一个岗位的四类禁忌，最后一项保留其他禁忌劳动。 -/
@[legal_model] structure Job where
  undergroundMine : FactStatus
  toxicOrHarmful : FactStatus
  intensityIV : FactStatus
  otherForbidden : FactStatus

/-- 拟安排的岗位是否受禁令约束，以及单位是否已经违反这项禁令。 -/
@[legal_model] structure AssignmentReview where
  prohibited : FactStatus
  breached : FactStatus

@[legal_model] def assignment : LegalModel (Option Nat → Job → FactStatus → AssignmentReview) :=
  ⟨{ source := .inEdition ⟨"cn_06_010", "2018-12-29"⟩ 64 "1"
       "不得安排未成年工从事矿山井下、有毒有害、国家规定的第四级体力劳动强度的劳动和其他禁忌从事的劳动。"
     methods := [.literal, .systematic]
     conclusion := "对未成年工，任一禁忌类别成立即不得安排。实际安排该项劳动才构成本条违反。"
     scopeNote := "只核该岗位的安排。其他法律的用工限制及处罚另核。"
     supporting := [⟨ageProvision, .relatedProvision, "适用未成年工的年龄定义。"⟩]
     externalFacts := ["周岁、四类劳动性质及实际安排事实分别取证。劳动强度和其他禁忌依适用标准认定。"] },
   fun age job assigned =>
     let restricted := job.undergroundMine.or
       (job.toxicOrHarmful.or (job.intensityIV.or job.otherForbidden))
     let prohibited := (youngWorker.expected age).and restricted
     ⟨prohibited, prohibited.and assigned⟩⟩

/-- 仅论劳动法第65条未成年工期间的检查。区分当期义务和当期漏检。 -/
@[legal_model] structure MinorPeriodReview where
  dutyDuringMinority : FactStatus
  missedDuringMinority : FactStatus

@[legal_model] def minorPeriodExamination :
    LegalModel (Option Nat → FactStatus → FactStatus → MinorPeriodReview) :=
  ⟨{ source := .inEdition ⟨"cn_06_010", "2018-12-29"⟩ 65 "1"
       "用人单位应当对未成年工定期进行健康检查。"
     methods := [.literal, .systematic]
     conclusion := "劳动法第65条规定用人单位应为未成年工定期检查。在未成年工期间，某期已到期且未按期检查，才就该期认定漏检。"
     scopeNote := "否定只排除未成年工期间的本期判断。年满十八周岁时的专门检查另核，不用当前年龄排除过去的漏检。不推算周期或判断补检效果与处罚。"
     supporting := [⟨ageProvision, .relatedProvision, "适用对象不以从事禁忌劳动为限。"⟩]
     externalFacts := ["劳动者在被核查的当期时点已满的周岁数、该期履行期限是否已届满、是否已按期完成检查。"] },
   fun age due checked =>
     let duty := youngWorker.expected age
     ⟨duty, duty.and (due.and checked.not)⟩⟩

/-- 用两个离散周岁数检验上下限，避免把十八岁算入或漏掉十六岁。 -/
theorem young_iff (age : Option Nat) :
    youngWorker.expected age = .established ↔ age = some 16 ∨ age = some 17 := by
  cases age with
  | none => decide
  | some n => simp [youngWorker]; omega

theorem outside_iff (age : Option Nat) :
    youngWorker.expected age = .negated ↔
      ∃ n, age = some n ∧ (n < 16 ∨ 18 ≤ n) := by
  cases age with
  | none => simp [youngWorker]
  | some n => simp [youngWorker]; omega

theorem unknown_age_iff (age : Option Nat) :
    youngWorker.expected age = .undetermined ↔ age = none := by
  cases age <;> simp [youngWorker]
  split <;> decide

/-- 对每个分量同时给出确认和否定的充要条件，剩余情况为未定。 -/
theorem prohibition_exact (age : Option Nat) (j : Job) (assigned : FactStatus) :
    ((assignment.expected age j assigned).prohibited = .established ↔
       (age = some 16 ∨ age = some 17) ∧
       (j.undergroundMine = .established ∨ j.toxicOrHarmful = .established ∨
        j.intensityIV = .established ∨ j.otherForbidden = .established)) ∧
    ((assignment.expected age j assigned).prohibited = .negated ↔
       (∃ n, age = some n ∧ (n < 16 ∨ 18 ≤ n)) ∨
       (j.undergroundMine = .negated ∧ j.toxicOrHarmful = .negated ∧
        j.intensityIV = .negated ∧ j.otherForbidden = .negated)) := by
  simp only [assignment, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, young_iff, outside_iff, and_self]

theorem breach_exact (age : Option Nat) (j : Job) (assigned : FactStatus) :
    ((assignment.expected age j assigned).breached = .established ↔
       ((age = some 16 ∨ age = some 17) ∧
        (j.undergroundMine = .established ∨ j.toxicOrHarmful = .established ∨
         j.intensityIV = .established ∨ j.otherForbidden = .established)) ∧
       assigned = .established) ∧
    ((assignment.expected age j assigned).breached = .negated ↔
       ((∃ n, age = some n ∧ (n < 16 ∨ 18 ≤ n)) ∨
        (j.undergroundMine = .negated ∧ j.toxicOrHarmful = .negated ∧
         j.intensityIV = .negated ∧ j.otherForbidden = .negated)) ∨ assigned = .negated) := by
  simp only [assignment, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, young_iff, outside_iff, and_self]

theorem duty_exact (age : Option Nat) (due checked : FactStatus) :
    ((minorPeriodExamination.expected age due checked).dutyDuringMinority = .established ↔
       age = some 16 ∨ age = some 17) ∧
    ((minorPeriodExamination.expected age due checked).dutyDuringMinority = .negated ↔
       ∃ n, age = some n ∧ (n < 16 ∨ 18 ≤ n)) := by
  exact ⟨young_iff age, outside_iff age⟩

theorem missed_exact (age : Option Nat) (due checked : FactStatus) :
    ((minorPeriodExamination.expected age due checked).missedDuringMinority = .established ↔
       (age = some 16 ∨ age = some 17) ∧ due = .established ∧ checked = .negated) ∧
    ((minorPeriodExamination.expected age due checked).missedDuringMinority = .negated ↔
       (∃ n, age = some n ∧ (n < 16 ∨ 18 ≤ n)) ∨ due = .negated ∨ checked = .established) := by
  simp only [minorPeriodExamination, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, young_iff, outside_iff,
    and_self]

/-- 年满十六周岁，禁忌类别已证实但没有实际安排。即使未安排，漏检仍可能成立。 -/
theorem no_assignment_still_missed :
    let j : Job := ⟨.undetermined, .negated, .established, .undetermined⟩
    (assignment.expected (some 16) j .negated).prohibited = .established ∧
    (assignment.expected (some 16) j .negated).breached = .negated ∧
    (minorPeriodExamination.expected (some 16) .established .negated).missedDuringMinority = .established := by
  decide

/-- 其他禁忌劳动待核、检查期限已届满但检查记录待核，分别保留未定。 -/
theorem pending_evidence :
    let j : Job := ⟨.negated, .negated, .negated, .undetermined⟩
    (assignment.expected (some 17) j .established).breached = .undetermined ∧
    (minorPeriodExamination.expected (some 17) .established .undetermined).dutyDuringMinority = .established ∧
    (minorPeriodExamination.expected (some 17) .established .undetermined).missedDuringMinority = .undetermined := by
  decide

end CnLaw.Semantics.Social.Labor.YoungWorkerSafeguards
