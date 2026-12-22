import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国道路交通安全法》驾驶证定期审验、累积记分与发还
2021-04-29 第三次修正并施行。第23条、第24条第一款第二句和第二款首句。
先核同一驾驶证本期的审验义务及履行，再核同一驾驶人本次记分处置及延长资格。
事实限机动车驾驶人及其驾驶证，取证矛盾或主体未确认时相应事实待核。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html
-/

namespace CnLaw.Semantics.Administrative.DriverSafety.ReviewAndPoints
open CnLaw CnLaw.Organization

/-- 依适用规范核实本期是否应审、是否已到审验时点和交管部门是否已实施本次审验。 -/
@[legal_model] def periodicReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 23 "1"
       "公安机关交通管理部门依照法律、行政法规的规定，定期对机动车驾驶证实施审验。"
     methods := [.literal]
     conclusion := "本期属应审范围且已到期时，公安机关交通管理部门应实施审验。另查届时是否尚未实施。"
     scopeNote := "按实际适用周期核查，不从尚未实施推断违法或推定所有证件每年应审。"
     externalFacts := ["适用范围含免审核查、实际审验时点含已生效的延期、本次审验实施情况。"] },
   fun covered due performed =>
     let duty := covered.and due
     (duty, duty.and performed.not)⟩

theorem licence_review_due (c d p : FactStatus) :
    ((periodicReview.expected c d p).1 = .established ↔ c = .established ∧ d = .established) ∧
    ((periodicReview.expected c d p).1 = .negated ↔ c = .negated ∨ d = .negated) := by
  cases c <;> cases d <;> cases p <;> decide

theorem licence_review_outstanding (c d p : FactStatus) :
    ((periodicReview.expected c d p).2 = .established ↔
      c = .established ∧ d = .established ∧ p = .negated) ∧
    ((periodicReview.expected c d p).2 = .negated ↔
      c = .negated ∨ d = .negated ∨ p = .established) := by
  cases c <;> cases d <;> cases p <;> decide

/-- 第一项是扣留、教育、重新考试的共同触发条件，第二项是本句发还条件。
分值以分计，取本次处置时的累积值。合格专指该次处置所涉重新考试。 -/
@[legal_model] def pointDisposition :
    LegalModel (Option Nat → Option Nat → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 24 "1"
       "公安机关交通管理部门对累积记分达到规定分值的机动车驾驶人，扣留机动车驾驶证，对其进行道路交通安全法律、法规教育，重新考试；考试合格的，发还其机动车驾驶证。"
     methods := [.literal]
     conclusion := "达到包括等于。合格只影响本句的发还条件，不撤销已经触发的扣留、教育和重新考试要求。"
     scopeNote := "仅核本法条件，不判断是否已扣留、实际可领取日或其他暂扣事由。"
     assumptions := ["零门槛按无有效分值资料处理。未达门槛却报本次满分考试合格时，保留比较结果，发还待核。"]
     externalFacts := ["规定的正分值、累积记分、本次重新考试是否合格。"] },
   fun limit total passed =>
     match limit, total with
     | some (n + 1), some score =>
       if n + 1 ≤ score then (.established, passed)
       else (.negated, if passed = .established then .undetermined else .negated)
     | _, _ => (.undetermined, .undetermined)⟩

theorem licence_points_reached (n score : Nat) (p : FactStatus) :
    pointDisposition.expected (some (n+1)) (some score) p = (.established, p) ↔
      n < score := by
  simp only [pointDisposition]
  split <;> simp_all <;> omega

theorem licence_below_limit (n score : Nat) (h : score ≤ n) :
    let check := pointDisposition.expected (some (n+1)) (some score)
    check .established = (.negated, .undetermined) ∧
    check .negated = (.negated, .negated) ∧
    check .undetermined = (.negated, .negated) := by
  simp [pointDisposition, Nat.not_le.mpr (Nat.lt_succ_of_le h)]
  <;> decide

theorem licence_points_edges (n : Nat) (p : FactStatus) :
    let check := fun score => pointDisposition.expected (some (n+1)) (some score) p
    (check n).1 = .negated ∧ check (n+1) = (.established, p) ∧
    check (n+2) = (.established, p) := by
  simp [pointDisposition, Nat.not_succ_le_self]

theorem licence_points_missing (x : Option Nat) (p : FactStatus) :
    pointDisposition.expected none x p = (.undetermined, .undetermined) ∧
    pointDisposition.expected x none p = (.undetermined, .undetermined) ∧
    pointDisposition.expected (some 0) x p = (.undetermined, .undetermined) := by
  cases x with
  | none => exact ⟨rfl, rfl, rfl⟩
  | some n => cases n <;> exact ⟨rfl, rfl, rfl⟩

/-- 以外部核定的一年观察窗为准。月数是向同一终点连续核清的完整公历月数，
有记分只看窗内。记录不足一年且尚未发现记分，不能证明全年无记分。 -/
@[legal_model] def extensionEligible :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 24 "2"
       "对遵守道路交通安全法律、法规，在一年内无累积记分的机动车驾驶人，可以延长机动车驾驶证的审验期。"
     methods := [.literal]
     conclusion := "守法与全年无累积记分须同时具备。可能延长不表示已获延期。"
     scopeNote := "只查资格，不自行确定一年从何日起算，不将清分后余额当成全年记录。"
     assumptions := ["一年按十二个公历月核查。月数仅度量证据覆盖，不把不足一年视为不合格。"]
     externalFacts := ["是否守法、截至观察窗终点连续核清的完整月数、是否查得窗内累积记分。"] },
   fun lawful months found =>
     let complete : FactStatus := match months with
       | some n => if 12 ≤ n then .established else .undetermined
       | none => .undetermined
     lawful.and (complete.and found.not)⟩

theorem licence_extension_record (l f : FactStatus) (n : Nat) :
    (extensionEligible.expected l (some n) f = .established ↔
      l = .established ∧ 11 < n ∧ f = .negated) ∧
    (extensionEligible.expected l (some n) f = .negated ↔
      l = .negated ∨ f = .established) := by
  by_cases h : 12 ≤ n
  · have t : 11 < n := h
    simp only [extensionEligible, ite_eq_left h, t]
    cases l <;> cases f <;> decide
  · have t : ¬ 11 < n := h
    simp only [extensionEligible, ite_eq_right h, t]
    cases l <;> cases f <;> decide

theorem licence_extension_missing (l f : FactStatus) :
    extensionEligible.expected l none f =
      if l = .negated ∨ f = .established then .negated else .undetermined := by
  cases l <;> cases f <;> decide

theorem licence_extension_months (l f : FactStatus) :
    let eligibility := fun n => extensionEligible.expected l (some n) f
    eligibility 11 = extensionEligible.expected l none f ∧
    eligibility 12 = l.and f.not ∧ eligibility 13 = l.and f.not := by
  cases l <;> cases f <;> decide

/-- 以已核定本期应审且原定时点已到为场景。只在没有其他时点调整时，
用实际生效且仍覆盖当日的延期核对到期状态。资格和延期证据矛盾时另核。 -/
@[legal_model] def reviewAtOriginalDate :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := periodicReview.reading.source
     methods := [.literal, .systematic]
     conclusion := "分别返回可延长资格和原定日的审验义务。仅有资格不自动改变审验时点。"
     scopeNote := "限定第24条第二款为本次唯一可能的延期依据，延期事实待核时不推定期限未变。"
     supporting := [⟨extensionEligible.reading.source, .relatedProvision, "可以延长审验期的条件。"⟩]
     externalFacts := ["守法、记录覆盖月数、窗内记分、本次延期是否生效并覆盖原定日。"] },
   fun lawful months found extended =>
     let eligible := extensionEligible.expected lawful months found
     let due := if extended = .negated then FactStatus.established
       else if eligible = .established then extended.not else .undetermined
     (eligible, (periodicReview.expected .established due .undetermined).1)⟩

theorem licence_extension_not_automatic (l f : FactStatus) (m : Option Nat) :
    let e := extensionEligible.expected l m f
    reviewAtOriginalDate.expected l m f .negated = (e, .established) ∧
    reviewAtOriginalDate.expected l m f .undetermined = (e, .undetermined) ∧
    reviewAtOriginalDate.expected l m f .established =
      (e, if e = .established then .negated else .undetermined) := by
  simp only [reviewAtOriginalDate]
  cases extensionEligible.expected l m f <;> decide

example : reviewAtOriginalDate.expected .established (some 12) .negated .negated =
    (.established, .established) := by decide

example : reviewAtOriginalDate.expected .negated (some 12) .negated .established =
    (.negated, .undetermined) := by decide

-- 逐项锁定主引和辅引，含同一条的不同款。
example :
    [periodicReview.reading, pointDisposition.reading, extensionEligible.reading,
      reviewAtOriginalDate.reading].map (fun r =>
        (r.source.provision.article, r.source.provision.paragraph,
          r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [(23, "1", []), (24, "1", []), (24, "2", []), (23, "1", [(24, "2")])] := rfl

end CnLaw.Semantics.Administrative.DriverSafety.ReviewAndPoints
