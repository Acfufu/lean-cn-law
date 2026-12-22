import CnLaw.Semantics.Administrative.Notarization.EffectsAndReview

/-!
《公证法》第39条（2017年修正）与《公证程序规则》第63、64条
（司法部令第145号修正，2021-01-01施行）。仅核复查中的纠错与期限。
https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml
https://sf.yingkou.gov.cn/008/20260703/c4698972-0ca5-44a0-8b60-07bbf0d3077d.html
-/

namespace CnLaw.Semantics.Notarization.ReviewProcedure
open CnLaw CnLaw.Organization

@[legal_source] def disposition : LawSource.SourceText :=
  ⟨⟨.pending "moj-notary-procedure" "公证程序规则", "2021-01-01", 63, "1"⟩,
    "公证机构进行复查，应当对申请人提出的公证书的错误及其理由进行审查、核实，区别不同情况，按照以下规定予以处理：(一)公证书的内容合法、正确、办理程序无误的，作出维持公证书的处理决定;(二)公证书的内容合法、正确，仅证词表述或者格式不当的，应当收回公证书，更正后重新发给当事人;不能收回的，另行出具补正公证书;(三)公证书的基本内容违法或者与事实不符的，应当作出撤销公证书的处理决定;(四)公证书的部分内容违法或者与事实不符的，可以出具补正公证书，撤销对违法或者与事实不符部分的证明内容;也可以收回公证书，对违法或者与事实不符的部分进行删除、更正后，重新发给当事人;(五)公证书的内容合法、正确，但在办理过程中有违反程序规定、缺乏必要手续的情形，应当补办缺漏的程序和手续;无法补办或者严重违反公证程序的，应当撤销公证书。"⟩

@[legal_source] def periods : LawSource.SourceText :=
  ⟨⟨.pending "moj-notary-procedure" "公证程序规则", "2021-01-01", 64, "1"⟩,
    "公证机构应当自收到复查申请之日起三十日内完成复查，作出复查处理决定，发给申请人。需要对公证书作撤销或者更正、补正处理的，应当在作出复查处理决定后十日内完成。复查处理决定及处理后的公证书，应当存入原公证案卷。"⟩

@[legal_source] def exceptions : LawSource.SourceText :=
  ⟨⟨.pending "moj-notary-procedure" "公证程序规则", "2021-01-01", 64, "2"⟩,
    "公证机构办理复查，因不可抗力、补充证明材料或者需要核实有关情况的，所需时间不计算在前款规定的期限内，但补充证明材料或者需要核实有关情况的，最长不得超过六个月。"⟩

/-- 各项事实独立取证。部分与基本可能同时被认定，不能用先后匹配抹去一项。 -/
@[legal_model] structure Findings where
  basicIllegal : FactStatus
  basicFalse : FactStatus
  partialIllegal : FactStatus
  partialFalse : FactStatus
  lawfulCorrect : FactStatus
  wordingOrFormatOnly : FactStatus
  recoverable : FactStatus
  proceduralDefect : FactStatus
  repairable : FactStatus
  serious : FactStatus

/-- 前四项为应为措施，末两项为第（四）项并列许可。 -/
@[legal_model] structure Measures where
  revoke : FactStatus
  correctAndReissue : FactStatus
  separateCorrection : FactStatus
  completeProcedure : FactStatus
  mayWithdrawPartBySupplement : FactStatus
  mayRecallEditReissue : FactStatus

@[legal_model] def remedies : LegalModel (Findings → Measures) :=
  ⟨{ source := EffectsAndReview.correction.reading.source
     supporting := [⟨disposition, .relatedProvision, "区分整证撤销、部分纠错、形式错误和程序缺漏。"⟩]
     methods := [.literal, .systematic]
     conclusion := "基本错误或符合撤销条件的程序违法触发撤销。部分错误保留两种许可。"
     scopeNote := "仅列第63条第一款第二至五项触发条件。重叠时交人工判断，不推定同时执行。"
     externalFacts := ["错误范围、内容合法正确、是否仅形式错误、能否收回、程序缺漏及可补办性和严重程度。"] },
   fun f =>
     let basic := (EffectsAndReview.correction.expected f.basicIllegal f.basicFalse .undetermined).1
     let part := f.partialIllegal.or f.partialFalse
     let form := f.lawfulCorrect.and f.wordingOrFormatOnly
     let proc := f.lawfulCorrect.and f.proceduralDefect
     ⟨basic.or (proc.and (f.repairable.not.or f.serious)),
      form.and f.recoverable, form.and f.recoverable.not,
      proc.and (f.repairable.and f.serious.not), part, part⟩⟩

theorem revocation_iff (f : Findings) :
    (remedies.expected f).revoke = .established ↔
      (f.basicIllegal = .established ∨ f.basicFalse = .established) ∨
      ((f.lawfulCorrect = .established ∧ f.proceduralDefect = .established) ∧
        (f.repairable = .negated ∨ f.serious = .established)) := by
  simp only [remedies, EffectsAndReview.correction, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem no_revocation_ground_iff (f : Findings) :
    (remedies.expected f).revoke = .negated ↔
      (f.basicIllegal = .negated ∧ f.basicFalse = .negated) ∧
      ((f.lawfulCorrect = .negated ∨ f.proceduralDefect = .negated) ∨
        (f.repairable = .established ∧ f.serious = .negated)) := by
  simp only [remedies, EffectsAndReview.correction, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem repair_iff (f : Findings) :
    (remedies.expected f).completeProcedure = .established ↔
      (f.lawfulCorrect = .established ∧ f.proceduralDefect = .established) ∧
      (f.repairable = .established ∧ f.serious = .negated) := by
  simp only [remedies, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem repair_excluded_iff (f : Findings) :
    (remedies.expected f).completeProcedure = .negated ↔
      (f.lawfulCorrect = .negated ∨ f.proceduralDefect = .negated) ∨
      (f.repairable = .negated ∨ f.serious = .established) := by
  simp only [remedies, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem form_routes (f : Findings) :
    ((remedies.expected f).correctAndReissue, (remedies.expected f).separateCorrection) =
      match f.recoverable with
      | .established => (f.lawfulCorrect.and f.wordingOrFormatOnly, .negated)
      | .negated => (.negated, f.lawfulCorrect.and f.wordingOrFormatOnly)
      | .undetermined =>
        let s := (f.lawfulCorrect.and f.wordingOrFormatOnly).and .undetermined
        (s, s) := by
  dsimp only [remedies]
  cases f.recoverable <;> cases f.lawfulCorrect <;> cases f.wordingOrFormatOnly <;> rfl

theorem partial_options (f : Findings) :
    let p := f.partialIllegal.or f.partialFalse
    ((remedies.expected f).mayWithdrawPartBySupplement,
      (remedies.expected f).mayRecallEditReissue) = (p, p) := by rfl

theorem overlap_visible (f : Findings) (b : f.basicFalse = .established)
    (p : f.partialIllegal = .established) :
    (remedies.expected f).revoke = .established ∧
    (remedies.expected f).mayWithdrawPartBySupplement = .established ∧
    (remedies.expected f).mayRecallEditReissue = .established := by
  refine ⟨(revocation_iff f).2 (.inl (.inr b)), ?_⟩
  simp [remedies, FactStatus.or_eq_established_iff, p]

/-- 每行一个已核定的期间日，同日所需时间可重合。 -/
@[legal_model] structure Day where
  forceMajeure : Bool
  supplement : Bool
  verification : Bool

@[legal_model] def counted : LegalModel (Day → Bool) :=
  ⟨{ source := exceptions
     methods := [.literal]
     conclusion := "三种必要耗时按日取并集扣除。"
     scopeNote := "只计算申报扣时后的净日数，不认可超限扣时。"
     externalFacts := ["各日是否确属不可抗力、补充证明材料或核实所需。"] },
   fun d => !(d.forceMajeure || d.supplement || d.verification)⟩

@[legal_auxiliary "对已核定的逐日布尔结果计数。"]
def net (ds : List Day) : Nat := (ds.filter counted.expected).length

/-- 第二分量仅在需撤销、更正或补正时核验。 -/
@[legal_model] def deadlines : LegalModel (List Day → Option (List Day) → Bool × Option Bool) :=
  ⟨{ source := periods
     supporting := [⟨exceptions, .relatedProvision, "两段各按所需时间扣除。"⟩]
     methods := [.literal]
     conclusion := "收件起三十日内完成复查、决定并发给申请人。决定后十日内完成所需纠错。"
     scopeNote := "独立检查两个净日数。超限扣时效果另核。"
     externalFacts := ["从收件至完成三项义务的日序，需纠错时从决定后至处理完成的日序。"] },
   fun a b => (decide (net a ≤ 30), b.map fun ds => decide (net ds ≤ 10))⟩

/-- 补材、核实的期间与六个公历月的比较由外部核定。 -/
@[legal_model] def cap : LegalModel (List Day → Option Ordering → FactStatus) :=
  ⟨{ source := exceptions
     methods := [.literal]
     conclusion := "仅有不可抗力不触发六个月上限。补材或核实时另验有无超限。"
     scopeNote := "考察整次复查去重日序。间断期间合算口径及超限后如何扣时另核。"
     externalFacts := ["存在补材或核实时，该类所需时间与六个月的比较，未知则留空。"] },
   fun ds comparison =>
     if ds.any (fun d => d.supplement || d.verification) then
       match comparison with
       | none => .undetermined
       | some .gt => .negated
       | _ => .established
     else .established⟩

theorem counted_iff (d : Day) :
    counted.expected d = true ↔
      d.forceMajeure = false ∧ d.supplement = false ∧ d.verification = false := by
  simp [counted, and_assoc]

theorem net_append (a b : List Day) : net (a ++ b) = net a + net b := by
  simp [net]

theorem excluded_once (a b : List Day) (d : Day)
    (h : d.forceMajeure ∨ d.supplement ∨ d.verification) :
    net (a ++ d :: b) = net (a ++ b) := by
  have hn : counted.expected d = false := by
    rcases h with h | h | h <;> simp [counted, h]
  rw [net_append, net_append]
  simp [net, hn]

theorem review_bound (a b : List Day) :
    (deadlines.expected a (some b)).1 = true ↔ net a ≤ 30 := by
  simp [deadlines]

theorem correction_bound (a b : List Day) :
    (deadlines.expected a (some b)).2 = some true ↔ net b ≤ 10 := by
  simp [deadlines]

/-- 需纠错时，超过十个净日必定返回超期，不能与无需纠错混同。 -/
theorem correction_result (a b : List Day) :
    (deadlines.expected a (some b)).2 =
      if net b ≤ 10 then some true else some false := by
  by_cases h : net b ≤ 10 <;> simp [deadlines, h]

theorem no_correction (a : List Day) :
    deadlines.expected a none = (decide (net a ≤ 30), none) := by rfl

theorem cap_trigger (ds : List Day) (c : Option Ordering)
    (h : ∃ d ∈ ds, d.supplement ∨ d.verification) :
    cap.expected ds c = match c with
      | none => .undetermined
      | some .gt => .negated
      | _ => .established := by
  simp [cap, List.any_eq_true, h]

theorem no_material_delay (ds : List Day) (c : Option Ordering)
    (h : ∀ d ∈ ds, d.supplement = false ∧ d.verification = false) :
    cap.expected ds c = .established := by
  have hn : ds.any (fun d => d.supplement || d.verification) = false := by
    simpa [List.any_eq_false] using h
  simp only [cap, hn, Bool.false_eq_true, ↓reduceIte]

theorem separate_clocks :
    let days := fun n => List.replicate n (Day.mk false false false)
    let overlap := Day.mk true true true
    deadlines.expected (overlap :: days 30) (some (overlap :: days 10)) = (true, some true) ∧
    deadlines.expected (days 31) (some (days 9)) = (false, some true) ∧
    deadlines.expected (days 29) (some (days 11)) = (true, some false) ∧
    cap.expected [overlap] none = .undetermined := by decide

theorem serious_overrides_repair (f : Findings) (l : f.lawfulCorrect = .established)
    (d : f.proceduralDefect = .established) (s : f.serious = .established) :
    (remedies.expected f).revoke = .established ∧
    (remedies.expected f).completeProcedure = .negated := by
  rw [revocation_iff, repair_excluded_iff]
  exact ⟨.inr ⟨⟨l, d⟩, .inr s⟩, .inr (.inr s)⟩

theorem six_month_boundary (ds : List Day)
    (h : ∃ d ∈ ds, d.supplement ∨ d.verification) :
    cap.expected ds (some .eq) = .established ∧
    cap.expected ds (some .gt) = .negated ∧
    cap.expected ds none = .undetermined := by
  simp [cap_trigger ds _ h]

theorem partial_iff (f : Findings) :
    ((remedies.expected f).mayWithdrawPartBySupplement = .established ↔
      f.partialIllegal = .established ∨ f.partialFalse = .established) ∧
    ((remedies.expected f).mayRecallEditReissue = .negated ↔
      f.partialIllegal = .negated ∧ f.partialFalse = .negated) := by
  simp [remedies, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

end CnLaw.Semantics.Notarization.ReviewProcedure
