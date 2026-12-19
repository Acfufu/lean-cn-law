import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国海事诉讼特别程序法》一般责任限制基金
1999-12-25 通过，2000-07-01 施行。第101、102、105至108、112、117、118条选段。
https://www.sh.msa.gov.cn/flfg/88248.jhtml
固定一个事故、一次申请。依次核时间地点、通知和异议、设立方式、登记和分配。
日数是从指定事件依法折算的期间日序，顺延等由外部核定。未知或证据矛盾填未定。
-/

namespace CnLaw.Semantics.Maritime.LimitationFund
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的真值表"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "把含端点的自然数比较提升到可缺测输入"]
private def withinDays (limit : Nat) (elapsed : Option Nat) : FactStatus :=
  match elapsed with
  | none => .undetermined
  | some n => if n ≤ limit then .established else .negated

@[legal_model, legal_non_action] inductive Stage where
  | pre | pending
  deriving DecidableEq

@[legal_model] def stages : LegalModel (List Stage) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 101 "3"
       "起诉前或者诉讼中"
     methods := [.literal]
     conclusion := "按原文分别列出起诉前、诉讼中。"
     scopeNote := "仅列本款明示类别，实际归类另核。" },
   [.pre, .pending]⟩

@[legal_model] def stagesTerms : LegalModel.EnumerationMapping stages where
  entries := [("起诉前", [.pre]), ("诉讼中", [.pending])]

@[legal_model] def window : LegalModel (Option Stage → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 101 "3"
       "设立责任限制基金的申请可以在起诉前或者诉讼中提出，但最迟应当在一审判决作出前提出。"
     methods := [.literal]
     conclusion := "诉前可提，诉中须仍在一审判决作出前。"
     scopeNote := "第二输入仅在诉中核对。阶段不明或不属两阶段时不作判断。" },
   fun stage before =>
     match stage with
     | some .pre => .established
     | some .pending => before
     | none => .undetermined⟩

theorem cutoff (b : FactStatus) :
    window.expected (some .pre) b = .established ∧
    window.expected (some .pending) .negated = .negated ∧
    window.expected (some .pending) .undetermined = .undetermined ∧
    window.expected none b = .undetermined := by cases b <;> decide

@[legal_model, legal_non_action] inductive Place where
  | accident | performance | arrest
  deriving DecidableEq

@[legal_model] def places : LegalModel (List Place) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 102 "1"
       "事故发生地、合同履行地或者船舶扣押地"
     methods := [.literal]
     conclusion := "按原文分别列出事故发生地、合同履行地、船舶扣押地。"
     scopeNote := "仅列本款明示类别，实际归类另核。" },
   [.accident, .performance, .arrest]⟩

@[legal_model] def placesTerms : LegalModel.EnumerationMapping places where
  entries := [("事故发生地", [.accident]), ("合同履行地", [.performance]), ("船舶扣押地", [.arrest])]

@[legal_model] def forum : LegalModel (Option Stage → FactStatus → (Place → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 102 "1"
       "当事人在起诉前申请设立海事赔偿责任限制基金的，应当向事故发生地、合同履行地或者船舶扣押地海事法院提出。"
     methods := [.literal]
     supporting := [⟨⟨⟨.pending "spc-maritime-limitation-2020"
       "最高人民法院关于审理海事赔偿责任限制相关纠纷案件的若干规定", "2021-01-01", 3, "1"⟩,
       "责任人在诉讼中申请设立海事赔偿责任限制基金的，应当向受理相关海事纠纷案件的海事法院提出。"⟩,
       .authoritativeInterpretation, "按2020年修正文本核定诉中受理法院。"⟩]
     conclusion := "同时核对申请时间和目标海事法院。诉前三地择一，诉中核受理相关纠纷的法院。"
     scopeNote := "诉中最后一项由外部依相关受理、协议和最先立案情况核定。只判断申请去向，不处理移送。" },
   fun stage before localCourt hearing =>
     match stage with
     | some .pre => (localCourt .accident).or ((localCourt .performance).or (localCourt .arrest))
     | some .pending => (window.expected stage before).and hearing
     | none => .undetermined⟩

theorem pre_venue (b h : FactStatus) (f : Place → FactStatus) :
    forum.expected (some .pre) b f h = .established ↔
    f .accident = .established ∨ f .performance = .established ∨ f .arrest = .established := by
  simp only [forum, either]

theorem pending_venue (b h : FactStatus) (f : Place → FactStatus) :
    (forum.expected (some .pending) b f h = .established ↔
      b = .established ∧ h = .established) ∧
    forum.expected none b f h = .undetermined := by
  exact ⟨FactStatus.and_eq_established_iff b h, rfl⟩

@[legal_model, legal_non_action] inductive Medium where
  | newspaper | otherNews
  deriving DecidableEq

@[legal_model] def channels : LegalModel (List Medium) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 105 "1" "报纸或者其他新闻媒体"
     methods := [.literal]
     conclusion := "报纸与其他新闻媒体可择一。"
     scopeNote := "其他新闻媒体的认定由外部核实。" },
   [.newspaper, .otherNews]⟩

@[legal_model] def channelTerms : LegalModel.EnumerationMapping channels where
  entries := [("报纸", [.newspaper]), ("其他新闻媒体", [.otherNews])]

@[legal_model] def publicity : LegalModel (Option Nat → (Medium → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 105 "1"
       "海事法院受理设立海事赔偿责任限制基金申请后，应当在七日内向已知的利害关系人发出通知，同时通过报纸或者其他新闻媒体发布公告。"
     methods := [.literal]
     conclusion := "受理后七日内发通知，且同时经法定媒体公告。"
     scopeNote := "输入为向已知利害关系人发通知的日序、各类媒体是否同时公告。只核有已知对象的情形。" },
   fun sent published =>
     (withinDays 7 sent).and ((published .newspaper).or (published .otherNews))⟩

theorem publicity_iff (n : Nat) (f : Medium → FactStatus) :
    publicity.expected (some n) f = .established ↔
      n ≤ 7 ∧ (f .newspaper = .established ∨ f .otherNews = .established) := by
  simp only [publicity, either, FactStatus.and_eq_established_iff, withinDays]
  split <;> simp_all <;> grind

@[legal_model] def objection : LegalModel (FactStatus → Option Nat → Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 106 "1"
       "利害关系人对申请人申请设立海事赔偿责任限制基金有异议的，应当在收到通知之日起七日内或者未收到通知的在公告之日起三十日内，以书面形式向海事法院提出。"
     methods := [.literal]
     conclusion := "收到通知用收悉后七日，确认未收用公告后三十日，两路均须书面向海事法院提出。"
     scopeNote := "依次输入收悉状态、两路法定日序及书面向该院提出的事实。未核收悉不选路径。" },
   fun received personal announced written =>
     match received with
     | .established => (withinDays 7 personal).and written
     | .negated => (withinDays 30 announced).and written
     | .undetermined => .undetermined⟩

theorem objection_limits (n : Nat) (other : Option Nat) (w : FactStatus) :
    (objection.expected .established (some n) other w = .established ↔
      n ≤ 7 ∧ w = .established) ∧
    (objection.expected .negated other (some n) w = .established ↔
      n ≤ 30 ∧ w = .established) := by
  simp only [objection, FactStatus.and_eq_established_iff, withinDays]
  split <;> split <;> simp_all <;> grind

theorem missing_dates (a b : Option Nat) (w : FactStatus) :
    publicity.expected none (fun _ => .established) = .undetermined ∧
    objection.expected .undetermined a b w = .undetermined ∧
    objection.expected .established none b .established = .undetermined ∧
    objection.expected .negated a none .established = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl⟩

@[legal_model] def review : LegalModel (Nat → (Nat → Option Nat) → Nat × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 106 "2"
       "海事法院收到利害关系人提出的书面异议后，应当进行审查，在十五日内作出裁定。"
     methods := [.literal]
     supporting := [⟨⟨⟨.pending "spc-maritime-limitation-2020"
       "最高人民法院关于审理海事赔偿责任限制相关纠纷案件的若干规定", "2021-01-01", 5, "1"⟩,
       "海事诉讼特别程序法第一百零六条第二款规定的海事法院在十五日内作出裁定的期间，自海事法院受理设立海事赔偿责任限制基金申请的最后一次公告发布之次日起第三十日开始计算。"⟩,
       .authoritativeInterpretation, "按2020年修正文本核定裁定期间起点。"⟩]
     conclusion := "取最后公告日序加三十为起算点，由此核十五日期限。"
     scopeNote := "已收到书面异议。外部计期函数按指定起点返回依法计入的日数，未起算或无法核定返回空。" },
   fun lastPublication counted =>
     let start := lastPublication + 30
     (start, withinDays 15 (counted start))⟩

theorem ruling_limits (last n : Nat) (counted : Nat → Option Nat)
    (h : counted (last + 30) = some n) :
    (review.expected last counted).1 = last + 30 ∧
    ((review.expected last counted).2 = .established ↔ n ≤ 15) := by
  simp only [review, h, withinDays]
  split <;> simp_all <;> omega

theorem ruling_unknown (last : Nat) (counted : Nat → Option Nat)
    (h : counted (last + 30) = none) :
    (review.expected last counted).2 = .undetermined := by
  simp [review, h, withinDays]

@[legal_model] def contested : LegalModel (FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 106 "2"
       "异议成立的，裁定驳回申请人的申请；异议不成立的，裁定准予申请人设立海事赔偿责任限制基金。"
     methods := [.literal]
     conclusion := "按审查结论分别输出驳回申请和准予设立。"
     scopeNote := "只看所审异议的结论，未核定不推定异议不成立。" },
   fun upheld => (upheld, upheld.not)⟩

@[legal_model] def unopposed : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 107 "1"
       "利害关系人在规定的期间内没有提出异议的，海事法院裁定准予申请人设立海事赔偿责任限制基金。"
     methods := [.literal]
     conclusion := "全部适用期间已过且无人期内提出异议，触发无异议准予路径。"
     scopeNote := "核全体利害关系人。该路径未触发不等于驳回。" },
   fun closed anyTimely => closed.and anyTimely.not⟩

theorem distinct_routes (c t : FactStatus) :
    (unopposed.expected c t = .established ↔ c = .established ∧ t = .negated) ∧
    contested.expected .established = (.established, .negated) ∧
    contested.expected .negated = (.negated, .established) ∧
    contested.expected .undetermined = (.undetermined, .undetermined) := by
  cases c <;> cases t <;> decide

@[legal_model, legal_non_action] inductive Form where
  | cash | security
  deriving DecidableEq

@[legal_model] def forms : LegalModel (List Form) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 108 "2"
       "现金，也可以提供经海事法院认可的担保"
     methods := [.literal]
     conclusion := "按原文分别列出现金、经海事法院认可的担保。"
     scopeNote := "仅列本款明示类别，实际归类另核。" },
   [.cash, .security]⟩

@[legal_model] def formsTerms : LegalModel.EnumerationMapping forms where
  entries := [("现金", [.cash]), ("也可以提供经海事法院认可的担保", [.security])]

@[legal_model] def permitted : LegalModel (Option Form → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 108 "2"
       "设立海事赔偿责任限制基金可以提供现金，也可以提供经海事法院认可的担保。"
     methods := [.literal]
     conclusion := "现金无担保认可要求，担保须经海事法院认可。"
     scopeNote := "按拟提供的方式核条件，担保类输入尚须查明认可事实。" },
   fun form recognized =>
     match form with
     | some .cash => .established
     | some .security => recognized
     | none => .undetermined⟩

@[legal_model] def constituted : LegalModel (Option Form → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 108 "4"
       "以现金设立基金的，基金到达海事法院指定帐户之日为基金设立之日。以担保设立基金的，海事法院接受担保之日为基金设立之日。"
     methods := [.literal]
     conclusion := "现金查指定账户到账，担保查法院认可并接受。"
     scopeNote := "分别核方式、认可、到账和接受。只判断设立事件是否具备，矛盾的认可与接受记录待核。" },
   fun form recognized credited accepted =>
     match form with
     | some .cash => credited
     | some .security =>
       if recognized = .negated ∧ accepted = .established then .undetermined
       else (permitted.expected form recognized).and accepted
     | none => .undetermined⟩

theorem fund_permitted_forms (recognized : FactStatus) :
    permitted.expected (some .cash) recognized = .established ∧
    permitted.expected (some .security) recognized = recognized ∧
    permitted.expected none recognized = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

-- 若现金也取认可状态，认可未知且尚未到账时，第一项会从肯定变为未定。
example : permitted.expected (some .cash) .undetermined = .established ∧
    constituted.expected (some .cash) .undetermined .negated .undetermined = .negated := by
  decide

theorem fund_events (r c a : FactStatus) :
    constituted.expected (some .cash) r c a = c ∧
    (constituted.expected (some .security) r c a = .established ↔
      r = .established ∧ a = .established) ∧
    constituted.expected (some .security) .negated c .established = .undetermined ∧
    constituted.expected none r c a = .undetermined ∧
    permitted.expected none r = .undetermined := by
  cases r <;> cases c <;> cases a <;> decide

@[legal_model] def registration : LegalModel (FactStatus → Option Nat → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 112 "1"
       "海事法院受理设立海事赔偿责任限制基金的公告发布后，债权人应当在公告期间就与特定场合发生的海事事故有关的债权申请登记。公告期间届满不登记的，视为放弃债权。"
     methods := [.literal]
     supporting := [⟨⟨⟨.pending "spc-maritime-limitation-2020"
       "最高人民法院关于审理海事赔偿责任限制相关纠纷案件的若干规定", "2021-01-01", 6, "1"⟩,
       "海事诉讼特别程序法第一百一十二条规定的申请债权登记期间的届满之日，为海事法院受理设立海事赔偿责任限制基金申请的最后一次公告发布之次日起第六十日。"⟩,
       .authoritativeInterpretation, "按2020年修正文本核定登记末日。"⟩]
     conclusion := "最后公告次日起第六十日仍可申请。期满未登记才触发本条的视为放弃债权。"
     scopeNote := "限一般基金受理公告发布后。输入为本次事故相关性、观察日序、截至观察时已在期内登记。输出期间尚开及放弃拟制。" },
   fun related day registered =>
     if related = .established then
       let openPeriod := withinDays 60 day
       (openPeriod, openPeriod.not.and registered.not)
     else (.undetermined, .undetermined)⟩

theorem registration_limits (n : Nat) (r : FactStatus) :
    ((registration.expected .established (some n) r).1 = .established ↔ n ≤ 60) ∧
    ((registration.expected .established (some n) r).2 = .established ↔
      60 < n ∧ r = .negated) := by
  by_cases h : n ≤ 60
  · cases r <;> simp [registration, withinDays, h, Nat.not_lt.mpr h] <;> decide
  · cases r <;> simp [registration, withinDays, h, Nat.lt_of_not_ge h] <;> decide

theorem uncertain_claim (d : Option Nat) (r : FactStatus) :
    registration.expected .undetermined d r = (.undetermined, .undetermined) ∧
    registration.expected .negated d r = (.undetermined, .undetermined) ∧
    registration.expected .established none .negated = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl, rfl⟩

/-- 单次对照取两种期间日序相同的场景。异议已迟，仍在登记期内。 -/
theorem different_clocks (n : Nat) (late : 30 < n) (stillOpen : n ≤ 60) :
    objection.expected .negated none (some n) .established = .negated ∧
    registration.expected .established (some n) .negated = (.established, .negated) := by
  simp [objection, registration, withinDays, Nat.not_le.mpr late, stillOpen]
  constructor <;> rfl

@[legal_model] def meeting : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 117 "1"
       "海事法院审理并确认债权后，应当向债权人发出债权人会议通知书，组织召开债权人会议。"
     methods := [.literal]
     conclusion := "审理并确认债权后，发会议通知书和组织会议两项均须履行。"
     scopeNote := "首项为审理并确认，后两项为此后发通知书、组织会议。只核履行齐备。" },
   fun confirmed notified convened => confirmed.and (notified.and convened)⟩

theorem meeting_iff (c n m : FactStatus) :
    meeting.expected c n m = .established ↔
    c = .established ∧ n = .established ∧ m = .established := by
  simp only [meeting, FactStatus.and_eq_established_iff]

@[legal_model] def agreement : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 118 "2"
       "受偿协议经海事法院裁定认可，具有法律效力。"
     methods := [.literal]
     conclusion := "已签受偿协议经裁定认可，满足本款效力条件。"
     scopeNote := "未签却有认可记录时待核。" },
   fun signed approved =>
     if signed = .negated ∧ approved = .established then .undetermined
     else signed.and approved⟩

@[legal_model] def distribution : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_005", "2000-07-01"⟩ 118 "3"
       "债权人会议协商不成的，由海事法院依照《中华人民共和国海商法》以及其他有关法律规定的受偿顺序，裁定船舶价款或者海事赔偿责任限制基金的分配方案。"
     methods := [.literal]
     conclusion := "协商不成由海事法院依法定受偿顺序裁定。并列输出协议效力条件与法院依顺序裁定的触发状态。"
     scopeNote := "同一轮会议。输入协商失败、签约和裁定认可。相互抵触时两项待核，不排具体顺位。" },
   fun failed signed approved =>
     if (failed = .established ∧ (signed = .established ∨ approved = .established)) ∨
        (signed = .negated ∧ approved = .established) then (.undetermined, .undetermined)
     else (agreement.expected signed approved, failed)⟩

theorem distribution_routes (s a : FactStatus) :
    ((distribution.expected .negated s a).1 = .established ↔
      s = .established ∧ a = .established) ∧
    distribution.expected .established .negated .negated = (.negated, .established) ∧
    distribution.expected .established .established a = (.undetermined, .undetermined) ∧
    distribution.expected s .negated .established = (.undetermined, .undetermined) := by
  cases s <;> cases a <;> decide

theorem fund_distribution_consistent (failed signed approved : FactStatus) :
    ¬ ((failed = .established ∧ (signed = .established ∨ approved = .established)) ∨
       (signed = .negated ∧ approved = .established)) →
    (distribution.expected failed signed approved).1 = signed.and approved ∧
    (distribution.expected failed signed approved).2 = failed := by
  cases failed <;> cases signed <;> cases approved <;> decide

theorem fund_distribution_conflict (failed signed approved : FactStatus) :
    (failed = .established ∧ (signed = .established ∨ approved = .established)) ∨
    (signed = .negated ∧ approved = .established) →
    distribution.expected failed signed approved = (.undetermined, .undetermined) := by
  cases failed <;> cases signed <;> cases approved <;> decide

-- 若签约获认可就触发裁定分配，协商未失败时第二项会从否定变为肯定。
example : distribution.expected .negated .established .established =
    (.established, .negated) := by decide

example : objection.expected .established (some 8) (some 12) .established = .negated ∧
    objection.expected .negated none (some 12) .established = .established := by decide

example : review.expected 10 (fun start => some (55 - start)) = (40, .established) ∧
    review.expected 10 (fun start => some (56 - start)) = (40, .negated) ∧
    registration.expected .established (some 61) .undetermined = (.negated, .undetermined) := by
  decide

-- 同一程序有多种期间，独立核对条号及配套解释的对应关系。
example :
    [stages.reading, window.reading, places.reading, forum.reading, channels.reading,
     publicity.reading, objection.reading, review.reading, contested.reading,
     unopposed.reading, forms.reading, permitted.reading, constituted.reading,
     registration.reading, meeting.reading, agreement.reading, distribution.reading].map
      (fun r => r.source.provision.article) =
      [101, 101, 102, 102, 105, 105, 106, 106, 106, 107, 108, 108, 108, 112, 117, 118, 118] ∧
    [forum.reading, review.reading, registration.reading].flatMap
      (fun r => r.supporting.map (fun x => x.source.provision.article)) = [3, 5, 6] := by
  exact ⟨rfl, rfl⟩

end CnLaw.Semantics.Maritime.LimitationFund
