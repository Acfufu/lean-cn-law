import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政复议法》被申请人答复、举证及第三人例外

2023 年 9 月 1 日修订，2024 年 1 月 1 日施行。全国库行政法 S036。
按第 48 条、第 54 条第 1 款、第 88 条第 2 款分别审查书面答复与材料，
再判断第 70 条所定视为没有证据、依据的规则是否适用。
仅核已经收到申请书副本或申请笔录复印件并且答复期限已经届满的案件。
-/

namespace CnLaw.Semantics.Administrative.Reconsideration.EvidenceDefault
open CnLaw CnLaw.Organization

/-- 取已核定并持续适用的程序。true 为简易程序，false 为普通程序。 -/
@[legal_model] def replyLimit : LegalModel (Bool → Nat) :=
  ⟨{ source := .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 48 "1"
        "被申请人应当自收到行政复议申请书副本或者行政复议申请笔录复印件之日起十日内，提出书面答复，并提交作出行政行为的证据、依据和其他有关材料。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_04_036", "2024-01-01"⟩ 54 "1"
          "被申请人应当自收到行政复议申请书副本或者行政复议申请笔录复印件之日起五日内，提出书面答复，并提交作出行政行为的证据、依据和其他有关材料。",
          .relatedProvision, "简易程序适用五日。"⟩,
       ⟨.inEdition ⟨"cn_04_036", "2024-01-01"⟩ 88 "2"
          "本法关于行政复议期间有关“三日”、“五日”、“七日”、“十日”的规定是指工作日，不含法定休假日。",
          .relatedProvision, "两种期限均按工作日计算。"⟩]
     conclusion := "起点均为被申请人收到相应文书，普通程序十个工作日，简易程序五个工作日。"
     scopeNote := "不核机构从受理起的发送期限，不处理程序转换。"
     externalFacts := ["文书收讫、程序类别及工作日历。"] },
   fun summary => if summary then 5 else 10⟩

/-- 普通与简易程序适用各自的工作日限值。 -/
theorem limits : replyLimit.expected false = 10 ∧ replyLimit.expected true = 5 := by
  decide

/-- 一类材料的记录。filed 表示该类材料交齐，日数自收件起依法计算。
missing 表示期限届满后查明确未提交，unknown 包括是否已交齐尚待核查。 -/
@[legal_model, legal_non_action] inductive Record where
  | filed (workdays : Nat)
  | missing
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "期限届满未查到提交且经确认未提交的证据状态"] Record.missing
attribute [legal_auxiliary "提交记录的外核工作日数，不预判有无迟交"] Record.filed
attribute [legal_auxiliary "书面答复或材料提交情况尚未核定的证据状态"] Record.unknown

/-- 同一计日规则分别用于书面答复与作出行政行为的材料。 -/
@[legal_model] def onTime : LegalModel (Bool → Record → FactStatus) :=
  ⟨{ replyLimit.reading with
     conclusion := "期限内含最后一日。已证实未交或迟交为否，事实不明待核。"
     scopeNote := "只查在相应期限内有无提交该类文件，不裁断证明力。"
     externalFacts := ["书面答复或材料是否已提交、完成提交时依法计入的工作日数。"] },
   fun summary entry => match entry with
     | .filed d => .ofBool (decide (d ≤ replyLimit.expected summary))
     | .missing => .negated
     | .unknown => .undetermined⟩

theorem on_time_iff (s : Bool) (x : Record) :
    (onTime.expected s x = .established ↔ ∃ k, x = .filed k ∧ k ≤ (if s then 5 else 10)) ∧
    (onTime.expected s x = .negated ↔
      x = .missing ∨ ∃ k, x = .filed k ∧ (if s then 5 else 10) < k) ∧
    (onTime.expected s x = .undetermined ↔ x = .unknown) := by
  cases s <;> cases x <;> simp [onTime, replyLimit, FactStatus.ofBool_eq_established_iff,
    FactStatus.ofBool_eq_negated_iff, FactStatus.ofBool_ne_undetermined]

/-- 一行对应一人。affected 专指行政行为涉及该第三人的合法权益。
provided 指该人提供了本条所指证据，是否属于该类证据存疑时保留未定。 -/
@[legal_model] structure Party where
  affected : FactStatus
  provided : FactStatus
  deriving DecidableEq, Repr

/-- 把同一人的两项事实相与，再在人员间取或。仅当人员范围已核全时才能从无人符合推出例外不成立。 -/
@[legal_model] def exceptionApplies : LegalModel (Bool → List Party → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 70 "1"
        "但是行政行为涉及第三人合法权益，第三人提供证据的除外。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_04_036", "2024-01-01"⟩ 16 "1"
         "申请人以外的同被申请行政复议的行政行为或者行政复议案件处理结果有利害关系的公民、法人或者其他组织，可以作为第三人申请参加行政复议，或者由行政复议机构通知其作为第三人参加行政复议。",
         .relatedProvision, "仅与案件处理结果有利害关系，不能自动证明行政行为涉及其合法权益。"⟩]
     conclusion := "须由行政行为涉及其合法权益的第三人提供证据。将两次提及的第三人理解为同一人。"
     scopeNote := "只判断第七十条但书条件。申请参加或通知参加本身不能代替提供证据。"
     assumptions := ["逐人列出。人员范围已核全时输入 true，否则即使列表为空也保留未定。"]
     externalFacts := ["行政行为对各人合法权益的影响、各人提供证据的事实。"] },
   fun complete parties =>
     let known := FactStatus.any (parties.map fun p => p.affected.and p.provided)
     if complete then known else known.or .undetermined⟩

theorem exception_iff (complete : Bool) (ps : List Party) :
    (exceptionApplies.expected complete ps = .established ↔
      ∃ p ∈ ps, p.affected = .established ∧ p.provided = .established) ∧
    (exceptionApplies.expected complete ps = .negated ↔
      complete = true ∧ ∀ p ∈ ps, p.affected = .negated ∨ p.provided = .negated) := by
  cases complete <;> simp [exceptionApplies, FactStatus.any_eq_established_iff,
    FactStatus.any_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

@[legal_model] structure Assessment where
  answerOnTime : FactStatus
  materialsOnTime : FactStatus
  respondentDefault : FactStatus
  thirdPartyException : FactStatus
  deemedWithoutEvidenceOrBasis : FactStatus
  deriving DecidableEq, Repr

/-- 按第 48、54 条两项提交义务均应按期完成的读法审查第 70 条。 -/
@[legal_model] def assess :
    LegalModel (Bool → Record → Record → Bool → List Party → Assessment) :=
  ⟨{ source := .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 70 "1"
        "被申请人不按照本法第四十八条、第五十四条的规定提出书面答复、提交作出行政行为的证据、依据和其他有关材料的，视为该行政行为没有证据、依据，行政复议机关决定撤销、部分撤销该行政行为，确认该行政行为违法、无效或者决定被申请人在一定期限内履行，但是行政行为涉及第三人合法权益，第三人提供证据的除外。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨replyLimit.reading.source, .relatedProvision, "普通程序答复和举证须在共同期限内完成。"⟩,
       ⟨.inEdition ⟨"cn_04_036", "2024-01-01"⟩ 54 "1"
         "被申请人应当自收到行政复议申请书副本或者行政复议申请笔录复印件之日起五日内，提出书面答复，并提交作出行政行为的证据、依据和其他有关材料。",
         .relatedProvision, "简易程序也用“并”连接两项提交义务。"⟩]
     conclusion := "依两条的并列要求，任一项未按期完成即未按规定提交。但书阻断拟制，不改变被申请人的履行记录。"
     scopeNote := "仅核期限与拟制。不能据此选定撤销等具体决定，亦不推断人员处分或行政行为最终是否合法。"
     externalFacts := ["两类文件分开核实，第三人按人核实，未查明的事实保留待核。"] },
   fun s answer materials complete parties =>
     let a := onTime.expected s answer
     let m := onTime.expected s materials
     let late := (a.and m).not
     let excepted := exceptionApplies.expected complete parties
     ⟨a, m, late, excepted, late.and excepted.not⟩⟩

/-- 四个中间结果和最终拟制分别刻画。前两项的日数与第三人条件见 on_time_iff 和 exception_iff。 -/
theorem assessment_iff (s : Bool) (a m : Record) (complete : Bool) (ps : List Party) :
    let result := assess.expected s a m complete ps
    let missed := (a = .missing ∨ ∃ k, a = .filed k ∧ (if s then 5 else 10) < k) ∨
      (m = .missing ∨ ∃ k, m = .filed k ∧ (if s then 5 else 10) < k)
    let met := (∃ k, a = .filed k ∧ k ≤ (if s then 5 else 10)) ∧
      (∃ k, m = .filed k ∧ k ≤ (if s then 5 else 10))
    let supported := ∃ p ∈ ps, p.affected = .established ∧ p.provided = .established
    let excluded := complete = true ∧ ∀ p ∈ ps, p.affected = .negated ∨ p.provided = .negated
    result.answerOnTime = onTime.expected s a ∧
    result.materialsOnTime = onTime.expected s m ∧
    (result.respondentDefault = .established ↔ missed) ∧
    (result.respondentDefault = .negated ↔ met) ∧
    (result.thirdPartyException = .established ↔ supported) ∧
    (result.thirdPartyException = .negated ↔ excluded) ∧
    (result.deemedWithoutEvidenceOrBasis = .established ↔ missed ∧ excluded) ∧
    (result.deemedWithoutEvidenceOrBasis = .negated ↔ met ∨ supported) := by
  simp only [assess, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    (on_time_iff s a).1, (on_time_iff s a).2.1, (on_time_iff s m).1,
    (on_time_iff s m).2.1, (exception_iff complete ps).1, (exception_iff complete ps).2, and_self]

/-- 同一份第五日答复、第六日材料，换程序会改变结果。第三人提供证据只改变拟制。 -/
theorem sixth_day_materials :
    assess.expected false (.filed 5) (.filed 6) true [] =
      ⟨.established, .established, .negated, .negated, .negated⟩ ∧
    assess.expected true (.filed 5) (.filed 6) true [] =
      ⟨.established, .negated, .established, .negated, .established⟩ ∧
    assess.expected true (.filed 5) (.filed 6) true [⟨.established, .established⟩] =
      ⟨.established, .negated, .established, .established, .negated⟩ := by decide

/-- 甲受影响却没提交，乙提交但其合法权益不受该行为影响，不满足同一人要件。 -/
theorem different_people_do_not_combine :
    (assess.expected false (.filed 10) (.filed 11) true
      [⟨.established, .negated⟩, ⟨.negated, .established⟩]).deemedWithoutEvidenceOrBasis =
      .established ∧
    (assess.expected false (.filed 10) (.filed 11) true
      [⟨.established, .undetermined⟩, ⟨.negated, .established⟩]).deemedWithoutEvidenceOrBasis =
      .undetermined := by decide

/-- 未查全名单时，缺少已确认的正例只能待核。已有同一人符合则无需等待其余人。 -/
theorem incomplete_file :
    (assess.expected true .missing .missing false []).deemedWithoutEvidenceOrBasis =
      .undetermined ∧
    (assess.expected true .missing .missing false
      [⟨.established, .established⟩]).deemedWithoutEvidenceOrBasis = .negated := by decide

end CnLaw.Semantics.Administrative.Reconsideration.EvidenceDefault
