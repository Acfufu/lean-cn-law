import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政诉讼法》地域管辖、移送与指定管辖
2017-07-01 施行版，第18条第1款、第19至24条。
https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf#page=3

逐院查地域联系，再就同案核对有权法院数、起诉与立案顺序，最后区分移送和报请。
地域联系不直接计作管辖权。各判断仅问本条依据是否成立，未核事实保留三态。
-/

namespace CnLaw.Semantics.AdministrativeLitigation.Jurisdiction
open CnLaw CnLaw.Organization

/-- 对候选法院，原机关所在地是独立依据。复议机关所在地须另查是否经复议。 -/
@[legal_model] def ordinaryVenue : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 18 "1"
       "行政案件由最初作出行政行为的行政机关所在地人民法院管辖。经复议的案件，也可以由复议机关所在地人民法院管辖。"
     methods := [.literal]
     conclusion := "复议增加可选地域，保留原机关所在地。"
     scopeNote := "仅一般地域联系，不决定跨区安排或特别管辖。"
     externalFacts := ["最初作出行为的机关所在地联系、经复议、复议机关所在地联系。"] },
   fun original reviewed reviewPlace => original.or (reviewed.and reviewPlace)⟩

theorem venue_review_basis (o r p : FactStatus) :
    (ordinaryVenue.expected o r p = .established ↔
      o = .established ∨ (r = .established ∧ p = .established)) ∧
    (ordinaryVenue.expected o r p = .negated ↔
      o = .negated ∧ (r = .negated ∨ p = .negated)) := by
  cases o <;> cases r <;> cases p <;> decide

/-- 原、被告两地均须以所诉措施符合本条为前提。 -/
@[legal_model] def libertyVenue : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 19 "1"
       "对限制人身自由的行政强制措施不服提起的诉讼，由被告所在地或者原告所在地人民法院管辖。"
     methods := [.literal]
     conclusion := "对该措施不服起诉时，任一地点即可提供本条联系。"
     scopeNote := "不从一般强制措施推定限制人身自由。"
     externalFacts := ["所诉是否为限制人身自由的行政强制措施、被告所在地联系、原告所在地联系。"] },
   fun challenge defendant plaintiff => challenge.and (defendant.or plaintiff)⟩

theorem venue_liberty_alternatives (c d p : FactStatus) :
    (libertyVenue.expected c d p = .established ↔
      c = .established ∧ (d = .established ∨ p = .established)) ∧
    (libertyVenue.expected c d p = .negated ↔
      c = .negated ∨ (d = .negated ∧ p = .negated)) := by
  cases c <;> cases d <;> cases p <;> decide

@[legal_model] def propertyVenue : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 20 "1"
       "因不动产提起的行政诉讼，由不动产所在地人民法院管辖。"
     methods := [.literal]
     conclusion := "须同时核实诉因和不动产所在地联系。"
     scopeNote := "仅判断本条联系，案件提及房屋不足以确定诉因。"
     externalFacts := ["是否因不动产起诉、候选法院是否在依法确定的不动产所在地。"] },
   fun cause location => cause.and location⟩

theorem venue_property_pair (c l : FactStatus) :
    (propertyVenue.expected c l = .established ↔ c = .established ∧ l = .established) ∧
    (propertyVenue.expected c l = .negated ↔ c = .negated ∨ l = .negated) := by
  cases c <;> cases l <;> decide

/-- 同院两项一般地域联系均成立，仍不能补足不动产所在地要件。 -/
theorem venue_distinct_grounds (cause : FactStatus) :
    ordinaryVenue.expected .established .established .established = .established ∧
    propertyVenue.expected cause .negated = .negated := by
  cases cause <;> decide

/-- 已向其起诉和其余有权法院分别去重计数。未核一组时仍可利用另一组的下界。 -/
@[legal_model] def concurrentVenue :
    LegalModel (Option Nat → Option Nat → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 21 "1"
       "两个以上人民法院都有管辖权的案件，原告可以选择其中一个人民法院提起诉讼。原告向两个以上有管辖权的人民法院提起诉讼的，由最先立案的人民法院管辖。"
     methods := [.literal]
     conclusion := "两个以上包含两个。选择权看全部有权法院，最先立案规则只数已向其起诉的有权法院。"
     scopeNote := "依次输出原告有选择权、候选法院依最先立案规则管辖。均不评价其他依据。"
     assumptions := ["两组互斥，按同案同一时点划分。最先立案确证至少一院被诉。零院与此冲突时两项待核。"]
     externalFacts := ["两组院数。候选院是否为所诉有权法院中最先立案者，顺序不清时待核。"] },
   fun sued other first =>
     let choice := match sued, other with
       | some n, some m => FactStatus.ofBool (decide (2 ≤ n + m))
       | none, some m =>
         let lower := if first = .established then 1 else 0
         if 2 ≤ lower + m then .established else .undetermined
       | some n, none => if 2 ≤ n then .established else .undetermined
       | none, none => .undetermined
     let multiple := match sued with
       | some n => FactStatus.ofBool (decide (2 ≤ n))
       | none => .undetermined
     if sued = some 0 ∧ first = .established then (.undetermined, .undetermined)
     else (choice, multiple.and first)⟩

/-- 两个门槛分别按总数与起诉所及院数计算，达到后仍须核对立案次序。 -/
theorem venue_two_counts (n m : Nat) (f : FactStatus) :
    concurrentVenue.expected (some n) (some m) f =
      if n = 0 ∧ f = .established then (.undetermined, .undetermined)
      else (if n + m < 2 then .negated else .established,
       if n < 2 then .negated else f) := by
  by_cases h : n < 2 <;> by_cases k : n + m < 2 <;>
    cases f <;> simp [concurrentVenue, h, k, ← Nat.not_lt] <;> (try split) <;> decide

theorem venue_partial_counts (n : Nat) (f : FactStatus) :
    concurrentVenue.expected (some n) none f =
      (if n = 0 ∧ f = .established then (.undetermined, .undetermined)
       else (if n < 2 then .undetermined else .established, if n < 2 then .negated else f)) ∧
    concurrentVenue.expected none (some n) f =
      (if n ≥ 2 ∨ (n ≥ 1 ∧ f = .established) then .established else .undetermined,
       if f = .negated then .negated else .undetermined) ∧
    concurrentVenue.expected none none f =
      (.undetermined, if f = .negated then .negated else .undetermined) := by
  match n with
  | 0 | 1 => cases f <;> decide
  | n + 2 =>
    have a : 2 ≤ n + 2 := by omega
    have b : 2 ≤ 1 + (n + 2) := by omega
    cases f <;> simp [concurrentVenue, a, b, Nat.not_lt.mpr a] <;> decide

theorem venue_inconsistent_register (m : Option Nat) :
    concurrentVenue.expected (some 0) m .established = (.undetermined, .undetermined) := rfl

theorem venue_one_two_three (f : FactStatus) :
    concurrentVenue.expected (some 1) (some 0) f = (.negated, .negated) ∧
    concurrentVenue.expected (some 1) (some 1) f = (.established, .negated) ∧
    concurrentVenue.expected (some 2) (some 0) f = (.established, f) ∧
    concurrentVenue.expected (some 3) (some 0) f = (.established, f) := by
  cases f <;> decide

example : concurrentVenue.expected (some 0) (some 0) .undetermined = (.negated, .negated) := rfl

/-- 同一法院可以已受移送且已受理。只在非受移送路径适用首次移送义务。 -/
@[legal_model] def transferDuties :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 22 "1"
       "人民法院发现受理的案件不属于本院管辖的，应当移送有管辖权的人民法院，受移送的人民法院应当受理。受移送的人民法院认为受移送的案件按照规定不属于本院管辖的，应当报请上级人民法院指定管辖，不得再自行移送。"
     methods := [.literal, .systematic]
     conclusion := "受移送院负受理义务。该院认为无管辖权时须报请上级指定且不得自行再移送。"
     scopeNote := "依次为应移送有权院、应受理、应报请且禁止自行再移送。只查义务触发，不判履行。"
     externalFacts := ["本院是否受移送、是否已受理、是否依规定认定本院无管辖权。"] },
   fun received accepted lacks =>
     (received.not.and (accepted.and lacks), received, received.and lacks)⟩

theorem venue_initial_transfer (r a l : FactStatus) :
    ((transferDuties.expected r a l).1 = .established ↔
      r = .negated ∧ a = .established ∧ l = .established) ∧
    ((transferDuties.expected r a l).1 = .negated ↔
      r = .established ∨ a = .negated ∨ l = .negated) := by
  cases r <;> cases a <;> cases l <;> decide

theorem venue_recipient_duties (r a l : FactStatus) :
    (transferDuties.expected r a l).2.1 = r ∧
    ((transferDuties.expected r a l).2.2 = .established ↔
      r = .established ∧ l = .established) ∧
    ((transferDuties.expected r a l).2.2 = .negated ↔
      r = .negated ∨ l = .negated) := by
  cases r <;> cases a <;> cases l <;> decide

/-- 只改变是否受移送，已受理且认为无权的法院应走不同程序。 -/
theorem venue_no_second_transfer :
    transferDuties.expected .negated .established .established =
      (.established, .negated, .negated) ∧
    transferDuties.expected .established .established .established =
      (.negated, .established, .established) ∧
    transferDuties.expected .undetermined .established .established =
      (.undetermined, .undetermined, .undetermined) := by decide

@[legal_model] def specialDesignation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 23 "1"
       "有管辖权的人民法院由于特殊原因不能行使管辖权的，由上级人民法院指定管辖。"
     methods := [.literal]
     conclusion := "上级法院指定管辖须有管辖权且因特殊原因不能行使。"
     scopeNote := "只查特殊原因路径，不以发生争议为条件。"
     externalFacts := ["本院管辖权、特殊原因导致不能行使的事实。"] },
   fun competent prevented => competent.and prevented⟩

theorem venue_special_inability (c p : FactStatus) :
    (specialDesignation.expected c p = .established ↔ c = .established ∧ p = .established) ∧
    (specialDesignation.expected c p = .negated ↔ c = .negated ∨ p = .negated) := by
  cases c <;> cases p <;> decide

/-- 协商不成指双方已协商且未能解决。尚未协商时该条件不成立。 -/
@[legal_model] def disputedVenue :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 23 "2"
       "人民法院对管辖权发生争议，由争议双方协商解决。协商不成的，报它们的共同上级人民法院指定管辖。"
     methods := [.literal]
     conclusion := "争议触发双方协商，协商不成才报共同上级指定。"
     scopeNote := "依次核对协商与报请的触发，不判断争议实体归属。"
     assumptions := ["否认争议却确认该争议协商不成时，两项均待核。"]
     externalFacts := ["法院间有管辖争议、该争议下双方协商不成。"] },
   fun dispute failed =>
     if dispute = .negated ∧ failed = .established then (.undetermined, .undetermined)
     else (dispute, dispute.and failed)⟩

theorem venue_common_superior (d f : FactStatus) :
    if d = .negated ∧ f = .established then
      disputedVenue.expected d f = (.undetermined, .undetermined)
    else (disputedVenue.expected d f).1 = d ∧
    ((disputedVenue.expected d f).2 = .established ↔ d = .established ∧ f = .established) ∧
    ((disputedVenue.expected d f).2 = .negated ↔ d = .negated ∨ f = .negated) := by
  cases d <;> cases f <;> decide

theorem venue_consultation_before_referral :
    disputedVenue.expected .established .negated = (.established, .negated) ∧
    disputedVenue.expected .established .undetermined = (.established, .undetermined) ∧
    disputedVenue.expected .established .established = (.established, .established) := by decide

/-- 固定一对上下级法院。上级审理权不以下级报请为条件。 -/
@[legal_model] def superiorHearing : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 24 "1"
       "上级人民法院有权审理下级人民法院管辖的第一审行政案件。"
     methods := [.literal]
     conclusion := "下级有管辖权且属一审行政案件时，上级有权审理。"
     scopeNote := "不推定已经提级审理。"
     externalFacts := ["下级管辖权、是否第一审行政案件。"] },
   fun competent initial => competent.and initial⟩

theorem venue_superior_power (c i : FactStatus) :
    (superiorHearing.expected c i = .established ↔ c = .established ∧ i = .established) ∧
    (superiorHearing.expected c i = .negated ↔ c = .negated ∨ i = .negated) := by
  cases c <;> cases i <;> decide

@[legal_model] def lowerRequest :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 24 "2"
       "下级人民法院对其管辖的第一审行政案件，认为需要由上级人民法院审理或者指定管辖的，可以报请上级人民法院决定。"
     methods := [.literal, .systematic]
     supporting := [⟨superiorHearing.reading.source, .relatedProvision, "复用下级管辖的一审行政案件范围。"⟩]
     conclusion := "下级认为需要上级审理或指定管辖，任一需要均可支持报请上级决定。"
     scopeNote := "仅核报请许可，不推定必须报请或上级应当同意。"
     externalFacts := ["下级管辖权、是否第一审行政案件、下级对上级审理和指定管辖两种需要的判断。"] },
   fun competent initial hear designate =>
     (superiorHearing.expected competent initial).and (hear.or designate)⟩

theorem venue_lower_request (c i h d : FactStatus) :
    (lowerRequest.expected c i h d = .established ↔
      (c = .established ∧ i = .established) ∧ (h = .established ∨ d = .established)) ∧
    (lowerRequest.expected c i h d = .negated ↔
      c = .negated ∨ i = .negated ∨ (h = .negated ∧ d = .negated)) := by
  cases c <;> cases i <;> cases h <;> cases d <;> decide

theorem venue_independent_hearing (d : FactStatus) :
    superiorHearing.expected .established .established = .established ∧
    lowerRequest.expected .established .established .negated d = d := by
  cases d <;> decide

-- 按正文顺序锁定各主引及全部辅引的条、款。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [ordinaryVenue.reading, libertyVenue.reading, propertyVenue.reading, concurrentVenue.reading,
     transferDuties.reading, specialDesignation.reading, disputedVenue.reading,
     superiorHearing.reading, lowerRequest.reading].map
       (fun r => (loc r.source, r.supporting.map (fun s => loc s.source))) =
      [((18,"1"), []), ((19,"1"), []), ((20,"1"), []), ((21,"1"), []), ((22,"1"), []),
       ((23,"1"), []), ((23,"2"), []), ((24,"1"), []), ((24,"2"), [(24,"1")])] := rfl

end CnLaw.Semantics.AdministrativeLitigation.Jurisdiction
