import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政许可法》两类听证义务及通知期限
2019 年 4 月 23 日修正，适用该日施行的版本。全国库行政法 S043。
先看第 46、47 条的义务来源，再对已经组织的听证查实际用时。
不因没有收到申请而略过应主动举行的听证，不把实际举办记录反用作义务前提。
-/

namespace CnLaw.Semantics.Administrative.Licensing.HearingRoutes
open CnLaw CnLaw.Organization

/-- 以一名申请人或利害关系人自己的告知日期为准。
截至观察时没有申请，与有无申请或计日未核分开记录。 -/
@[legal_model, legal_non_action] inductive RequestRecord where
  | absent
  | filed (countedDays : Nat)
  | unresolved
  deriving DecidableEq, Repr

attribute [legal_auxiliary "观察时点未提出申请的事实记录"] RequestRecord.absent
attribute [legal_auxiliary "申请记录所载外部核定日数，五日判断另由 timely 执行"] RequestRecord.filed
attribute [legal_auxiliary "申请事实或计日尚未查明的证据状态"] RequestRecord.unresolved

/-- 按所核个人的听证权告知日起算。计日口径及先后顺序待核时用 unresolved。 -/
@[legal_model] def timely :
    LegalModel (RequestRecord → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_043", "2019-04-23"⟩ 47 "1"
        "申请人、利害关系人在被告知听证权利之日起五日内提出听证申请的，行政机关应当在二十日内组织听证。"
     methods := [.literal]
     conclusion := "五日内包括第五日。只核一人的申请有无在期限内提出。"
     scopeNote := "无申请指截至观察时确认没有提出。不能据此推定已丧失申请权。"
     externalFacts := ["个人申请事实及从本人被告知起依法计入的日数，不自行决定申请人的假日口径。"] },
   fun request => match request with
     | .absent => .negated
     | .filed days => .ofBool (decide (days ≤ 5))
     | .unresolved => .undetermined⟩

theorem timely_iff (q : RequestRecord) :
    (timely.expected q = .established ↔ ∃ d, q = .filed d ∧ d ≤ 5) ∧
    (timely.expected q = .negated ↔ q = .absent ∨ ∃ d, q = .filed d ∧ 5 < d) ∧
    (timely.expected q = .undetermined ↔ q = .unresolved) := by
  cases q <;> simp [timely, FactStatus.ofBool_eq_established_iff,
    FactStatus.ofBool_eq_negated_iff, FactStatus.ofBool_ne_undetermined]

/-- 第 46 条的社会公告与举行听证共用同一法定条件。 -/
@[legal_model] def publicRoute :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_043", "2019-04-23"⟩ 46 "1"
        "法律、法规、规章规定实施行政许可应当听证的事项，或者行政机关认为需要听证的其他涉及公共利益的重大行政许可事项，行政机关应当向社会公告，并举行听证。"
     methods := [.literal]
     conclusion := "有法律、法规、规章明确要求即触发。其余事项须重大、涉及公共利益且机关认为需要听证。"
     scopeNote := "只审查公告并举行的义务，不以申请人提出要求为条件。"
     externalFacts := ["有无明文听证要求，事项是否重大、涉及公共利益及机关必要性判断。"] },
   fun mandated major publicInterest necessary =>
     mandated.or (major.and (publicInterest.and necessary))⟩

theorem public_route_iff (m g p n : FactStatus) :
    (publicRoute.expected m g p n = .established ↔
      m = .established ∨ (g = .established ∧ p = .established ∧ n = .established)) ∧
    (publicRoute.expected m g p n = .negated ↔
      m = .negated ∧ (g = .negated ∨ p = .negated ∨ n = .negated)) := by
  simp only [publicRoute, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

@[legal_model] structure Duties where
  announceAndHold : FactStatus
  adviseOfRight : FactStatus
  organizeWithinTwenty : FactStatus
  hearingRequired : FactStatus
  deriving DecidableEq, Repr

/-- 申请人与一名利害关系人分别提出要求的情形。两个来源可以并存。 -/
@[legal_model] def duties :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      RequestRecord → RequestRecord → Duties) :=
  ⟨{ source := .inEdition ⟨"cn_04_043", "2019-04-23"⟩ 47 "1"
        "行政许可直接涉及申请人与他人之间重大利益关系的，行政机关在作出行政许可决定前，应当告知申请人、利害关系人享有要求听证的权利；申请人、利害关系人在被告知听证权利之日起五日内提出听证申请的，行政机关应当在二十日内组织听证。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨publicRoute.reading.source, .relatedProvision, "保留与申请无关的公告听证义务。"⟩]
     conclusion := "直接涉及双方重大利益关系即须在决定前告知。任一方及时申请再触发二十日组织义务。两条任一触发即可要求举行听证。"
     scopeNote := "限一名申请人、一名利害关系人。两个来源均成立不推断要举行两次。"
     externalFacts := ["第 46 条的四项事实、许可是否直接涉及双方重大利益关系及双方各自的申请记录。"] },
   fun m g p n direct applicant interested =>
     let byLaw := publicRoute.expected m g p n
     let byRequest := direct.and ((timely.expected applicant).or (timely.expected interested))
     ⟨byLaw, direct, byRequest, byLaw.or byRequest⟩⟩

/-- 逐项锁定四个输出。申请记录由 timely_iff 独立刻画。 -/
theorem duties_iff (m g p n d : FactStatus) (a b : RequestRecord) :
    let result := duties.expected m g p n d a b
    let auto := m = .established ∨ (g = .established ∧ p = .established ∧ n = .established)
    let noAuto := m = .negated ∧ (g = .negated ∨ p = .negated ∨ n = .negated)
    let req := d = .established ∧ ((∃ k, a = .filed k ∧ k ≤ 5) ∨ (∃ k, b = .filed k ∧ k ≤ 5))
    let noReq := d = .negated ∨ ((a = .absent ∨ ∃ k, a = .filed k ∧ 5 < k) ∧
      (b = .absent ∨ ∃ k, b = .filed k ∧ 5 < k))
    (result.announceAndHold = .established ↔ auto) ∧
    (result.announceAndHold = .negated ↔ noAuto) ∧
    result.adviseOfRight = d ∧
    (result.organizeWithinTwenty = .established ↔ req) ∧
    (result.organizeWithinTwenty = .negated ↔ noReq) ∧
    (result.hearingRequired = .established ↔ auto ∨ req) ∧
    (result.hearingRequired = .negated ↔ noAuto ∧ noReq) := by
  simp only [duties, (public_route_iff m g p n).1, (public_route_iff m g p n).2,
    (timely_iff a).1, (timely_iff a).2.1, (timely_iff b).1, (timely_iff b).2.1,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

/-- 行政机关期限。每段外核日历给出经过日数及其中不计入的非工作日数。 -/
@[legal_model] def workdays : LegalModel (Option (Nat × Nat) → Option Nat) :=
  ⟨{ source := .inEdition ⟨"cn_04_043", "2019-04-23"⟩ 82 "1"
        "本法规定的行政机关实施行政许可的期限以工作日计算，不含法定节假日。"
     methods := [.literal]
     conclusion := "自经过日数扣除不计入日数。缺记录或不计入日数超过总数时不作判断。"
     scopeNote := "只用于行政机关组织和通知的期限，不能把申请人申请的五日直接套入。"
     externalFacts := ["日序、依法确定的起止口径、法定节假日及调休安排已经核对。"] },
   fun span => match span with
     | none => none
     | some (total, excluded) => if excluded ≤ total then some (total - excluded) else none⟩

theorem workdays_exact (t e : Nat) :
    (workdays.expected (some (t, e)) = none ↔ t < e) ∧
    (∀ w, workdays.expected (some (t, e)) = some w ↔ t = w + e) ∧
    workdays.expected none = none := by
  refine ⟨?_, ?_, rfl⟩
  · by_cases h : e ≤ t <;> simp [workdays, h] <;> omega
  · intro w
    by_cases h : e ≤ t <;> simp [workdays, h] <;> omega

/-- 已组织听证的一次期限复核。第三列单独保留第 48 条必要时公告的义务。 -/
@[legal_model] structure Timing where
  organizedOnTime : FactStatus
  noticeLeadSufficient : FactStatus
  scheduleAnnouncementDue : FactStatus
  deriving DecidableEq, Repr

/-- 仅在已经触发第 47 条的组织义务，且已经发出含时间、地点的通知后比较实际间隔。 -/
@[legal_model] def timing :
    LegalModel (Option (Nat × Nat) → Option (Nat × Nat) → FactStatus → Timing) :=
  ⟨{ source := .inEdition ⟨"cn_04_043", "2019-04-23"⟩ 48 "1.1"
        "（一）行政机关应当于举行听证的七日前将举行听证的时间、地点通知申请人、利害关系人，必要时予以公告；"
     methods := [.literal, .systematic]
     supporting := [
       ⟨timely.reading.source, .relatedProvision, "依申请组织听证的二十日期限。"⟩,
       ⟨workdays.reading.source, .relatedProvision, "机关两段期限按工作日计算。"⟩]
     conclusion := "组织用时至多二十个工作日。听证前提前通知至少七个工作日，必要时另行公告。"
     scopeNote := "检查已经发生的一次组织和对一名应通知者的通知。未通知不能作为未知间隔输入以代替履行审查。"
     externalFacts := ["从依法核定起点至组织的区间、从通知至举行的区间及公告必要性。"] },
   fun organization lead necessary =>
     ⟨match workdays.expected organization with
       | none => .undetermined
       | some k => .ofBool (decide (k ≤ 20)),
      match workdays.expected lead with
       | none => .undetermined
       | some k => .ofBool (decide (7 ≤ k)),
      necessary⟩⟩

theorem timing_exact (organization lead : Option (Nat × Nat)) (necessary : FactStatus) :
    timing.expected organization lead necessary =
      ⟨match organization with
        | none => .undetermined
        | some (t, e) => if t < e then .undetermined else if t ≤ e + 20 then .established else .negated,
       match lead with
        | none => .undetermined
        | some (t, e) => if t < e then .undetermined else if e + 7 ≤ t then .established else .negated,
       necessary⟩ := by
  have upper : ∀ x : Option (Nat × Nat),
      (match workdays.expected x with
        | none => FactStatus.undetermined
        | some k => .ofBool (decide (k ≤ 20))) =
      (match x with
        | none => .undetermined
        | some (t, e) => if t < e then .undetermined else if t ≤ e + 20 then .established else .negated) := by
    rintro (_ | ⟨t,e⟩)
    · rfl
    · by_cases h : t < e
      · simp [workdays, h, Nat.not_le.mpr h]
      · by_cases u : t ≤ e + 20
        · simp [workdays, h, Nat.le_of_not_gt h, u, show t - e ≤ 20 by omega, FactStatus.ofBool]
        · simp [workdays, h, Nat.le_of_not_gt h, u, show ¬ t - e ≤ 20 by omega, FactStatus.ofBool]
  have lower : ∀ x : Option (Nat × Nat),
      (match workdays.expected x with
        | none => FactStatus.undetermined
        | some k => .ofBool (decide (7 ≤ k))) =
      (match x with
        | none => .undetermined
        | some (t, e) => if t < e then .undetermined else if e + 7 ≤ t then .established else .negated) := by
    rintro (_ | ⟨t,e⟩)
    · rfl
    · by_cases h : t < e
      · simp [workdays, h, Nat.not_le.mpr h]
      · by_cases u : e + 7 ≤ t
        · simp [workdays, h, Nat.le_of_not_gt h, u, show 7 ≤ t - e by omega, FactStatus.ofBool]
        · simp [workdays, h, Nat.le_of_not_gt h, u, show ¬ 7 ≤ t - e by omega, FactStatus.ofBool]
  simp only [timing, upper, lower]

theorem request_and_notice_boundaries :
    duties.expected .established .negated .negated .negated .established (.filed 6) .absent =
      ⟨.established, .established, .negated, .established⟩ ∧
    duties.expected .negated .negated .negated .negated .established (.filed 6) (.filed 5) =
      ⟨.negated, .established, .established, .established⟩ ∧
    timing.expected (some (22, 2)) (some (8, 2)) .established =
      ⟨.established, .negated, .established⟩ ∧
    timing.expected (some (23, 2)) (some (9, 2)) .negated =
      ⟨.negated, .established, .negated⟩ := by
  decide

end CnLaw.Semantics.Administrative.Licensing.HearingRoutes
