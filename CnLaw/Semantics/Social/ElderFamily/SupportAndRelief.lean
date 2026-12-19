import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国老年人权益保障法》家庭义务与纠纷救济
2018-12-29 第三次修正并施行。第17、18、19、21、23、75条节选。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html

对象为已核属本法老年人的当事人。每次查同一关系、同一履行事项。
先查履行方式与拒养，再区分婚姻变化、亲属扶养及纠纷处理。
否定仅指所查条件不成立。身份不符、未明或证据冲突时不作主体归责。
-/

namespace CnLaw.Semantics.Social.ElderFamily.SupportAndRelief
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值结果的通用适用域检查，仅在输入域已核定时传递结果"]
private def inScope (domain result : FactStatus) : FactStatus :=
  if domain = .established then result else .undetermined

@[legal_auxiliary "三值适用域检查的成立条件"]
private theorem inScope_iff (d x : FactStatus) :
    inScope d x = .established ↔ d = .established ∧ x = .established := by
  cases d <;> simp [inScope]

@[legal_auxiliary "三值析取的成立条件"]
private theorem either_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第17条。分别核耕种方式和收益归属，收益归属不随赡养人履行与否改变。 -/
@[legal_model] def farmland :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 17 "1"
        "赡养人有义务耕种或者委托他人耕种老年人承包的田地，照管或者委托他人照管老年人的林木和牲畜等，收益归老年人所有。"
     methods := [.literal]
     conclusion := "老年人承包田地可由赡养人亲自或委托他人耕种。该田地收益归老年人。"
     scopeNote := "仅查田地。第二项是应有归属，不推定实际产生收益或已交付。"
     externalFacts := ["赡养人身份、是否为老年人承包田地、本人耕种、委托他人耕种。"] },
   fun supporter land personal delegated =>
     (inScope supporter (land.and (personal.or delegated)), land)⟩

theorem cultivation_iff (s l p d : FactStatus) :
    (farmland.expected s l p d).1 = .established ↔
      s = .established ∧ l = .established ∧ (p = .established ∨ d = .established) := by
  simp only [farmland, inScope_iff, FactStatus.and_eq_established_iff, either_iff]

theorem yield_despite_default (s : FactStatus) :
    (farmland.expected s .established .negated .negated).2 = .established ∧
    (farmland.expected s .established .negated .negated).1 ≠ .established := by
  cases s <;> decide

theorem yield_eq_contracted_land (s l p d : FactStatus) :
    (farmland.expected s l p d).2 = l := by
  rfl

-- 仅委托也已履行。若据此否定收益归属，第二项就会与承包地状态相反。
example : farmland.expected .established .established .negated .established =
    (.established, .established) := by rfl

/-- 第18条第2款。先核分居联系义务，再核是否欠缺经常联系。 -/
@[legal_model] def contact :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 18 "2"
        "与老年人分开居住的家庭成员，应当经常看望或者问候老年人。"
     methods := [.literal]
     conclusion := "分开居住触发家庭成员的联系义务。看望与问候可结合评价是否经常。"
     scopeNote := "只查本款。共同居住不据此免除其他义务，不设固定次数。"
     externalFacts := ["家庭成员身份、是否分开居住、综合看望或问候记录是否达到经常。"] },
   fun family apart regular => (inScope family apart, inScope family (apart.and regular.not))⟩

theorem contact_lapse_iff (f a r : FactStatus) :
    (contact.expected f a r).2 = .established ↔
      f = .established ∧ a = .established ∧ r = .negated := by
  cases r <;> simp [contact, inScope_iff, FactStatus.and_eq_established_iff, FactStatus.not]

theorem frequency_open (a : FactStatus) :
    (contact.expected .established a .undetermined).1 = a ∧
    ((contact.expected .established a .undetermined).2 = .negated ↔ a = .negated) := by
  cases a <;> decide

theorem contact_duty_eq_apart (a r : FactStatus) :
    (contact.expected .established a r).1 = a := by
  rfl

-- 分居且经常联系时，消除的是履行欠缺，联系义务仍在。
example : contact.expected .established .established .established =
    (.established, .negated) := by rfl

/-- 第19条第1款按所持理由区分拒养事实。其他理由包含以再婚为由的拒养。 -/
@[legal_model, legal_non_action] inductive Ground where
  | waiver
  | other
  deriving DecidableEq, Repr

@[legal_model] def grounds : LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 19 "1"
        "赡养人不得以放弃继承权或者其他理由，拒绝履行赡养义务。"
     methods := [.literal]
     conclusion := "放弃继承权与开放的其他理由均在禁止拒养的范围内。"
     scopeNote := "理由本身不构成拒养。" },
   [.waiver, .other]⟩

@[legal_model] def groundsMapping : LegalModel.EnumerationMapping grounds where
  entries := [("放弃继承权", [.waiver]), ("其他理由", [.other])]

@[legal_model] def refusal : LegalModel (FactStatus → (Ground → FactStatus) → FactStatus) :=
  ⟨{ source := grounds.reading.source
     methods := [.literal]
     conclusion := "任一类理由下查实拒绝履行即命中禁止。"
     scopeNote := "限具体赡养义务，不能从未履行倒推拒绝，也不把放弃继承本身认作拒养。"
     externalFacts := ["对该老年人的赡养人身份、分别以各类理由拒绝履行的事实。"] },
   fun supporter refused =>
     inScope supporter (grounds.expected.foldr (fun g acc => (refused g).or acc) .negated)⟩

theorem refusal_iff (s : FactStatus) (r : Ground → FactStatus) :
    refusal.expected s r = .established ↔
      s = .established ∧ (r .waiver = .established ∨ r .other = .established) := by
  simp [refusal, grounds, inScope_iff, either_iff]

theorem incomplete_grounds (r : Ground → FactStatus) :
    refusal.expected .established r = .negated ↔
      r .waiver = .negated ∧ r .other = .negated := by
  simp [refusal, grounds, inScope, FactStatus.or_eq_negated_iff]

@[legal_model] def labor : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 19 "3"
        "赡养人不得要求老年人承担力不能及的劳动。"
     methods := [.literal]
     conclusion := "要求承担的劳动超出老年人能力即触及禁止，无须等到实际劳动。"
     scopeNote := "不判断损害或责任承担。"
     externalFacts := ["赡养人身份、提出要求、该劳动是否超出该老年人的能力。"] },
   fun supporter demand beyond => inScope supporter (demand.and beyond)⟩

theorem labor_iff (s d b : FactStatus) :
    labor.expected s d b = .established ↔
      s = .established ∧ d = .established ∧ b = .established := by
  simp only [labor, inScope_iff, FactStatus.and_eq_established_iff]

theorem outside_supporter (s d b : FactStatus) (h : s ≠ .established)
    (r : Ground → FactStatus) :
    labor.expected s d b = .undetermined ∧ refusal.expected s r = .undetermined := by
  simp [labor, refusal, inScope, h]

/-- 第21条第1款单查婚后生活，干涉人未必是赡养人。 -/
@[legal_model] def marriedLife :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 21 "1"
        "子女或者其他亲属不得干涉老年人离婚、再婚及婚后的生活。"
     methods := [.literal]
     conclusion := "子女及其他亲属干涉婚后生活也在禁止之列。"
     scopeNote := "只核婚后生活，无须另证干涉结婚决定。"
     externalFacts := ["是否为子女或其他亲属、所涉事项是否属于婚后生活、是否干涉。"] },
   fun kin postMarriage interference => inScope kin (postMarriage.and interference)⟩

/-- 两项输出分别为婚变不能消除原义务、以该变化为由拒养触及禁止。 -/
@[legal_model] def continuity :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 21 "2"
        "赡养人的赡养义务不因老年人的婚姻关系变化而消除。"
     methods := [.literal, .systematic]
     supporting := [⟨grounds.reading.source, .relatedProvision, "婚变属于放弃继承权之外的理由。"⟩]
     conclusion := "原赡养义务不因婚变消除。赡养人据此拒养时另触及禁止拒养规定。"
     scopeNote := "只判断发生婚变时的效果。未发生婚变时不论断义务消灭。"
     externalFacts := ["原赡养人身份、婚姻关系变化、以该变化为由拒养。"] },
   fun existing changed refused =>
     let applies := inScope existing changed
     (applies, inScope applies refused)⟩

theorem kin_interference_iff (k p i : FactStatus) :
    marriedLife.expected k p i = .established ↔
      k = .established ∧ p = .established ∧ i = .established := by
  simp only [marriedLife, inScope_iff, FactStatus.and_eq_established_iff]

theorem change_and_refusal (s c r : FactStatus) :
    ((continuity.expected s c r).1 = .established ↔ s = .established ∧ c = .established) ∧
    ((continuity.expected s c r).2 = .established ↔
      (s = .established ∧ c = .established) ∧ r = .established) := by
  simp only [continuity, inScope_iff, and_self]

theorem inconsistent_change (s : FactStatus) :
    (continuity.expected s .negated .established).2 = .undetermined := by
  cases s <;> decide

/-- 婚后生活受干涉与赡养义务延续是两个问题。 -/
example : marriedLife.expected .established .established .negated = .negated ∧
    continuity.expected .established .established .established =
      (.established, .established) := by decide

/-- 第23条第2款，弟妹与曾扶养自己的兄姐逐对核查。 -/
@[legal_model] structure SiblingFacts where
  youngerSibling : FactStatus
  raisedByElder : FactStatus
  adult : FactStatus
  able : FactStatus
  noSupporter : FactStatus

@[legal_model] def siblingDuty : LegalModel (SiblingFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 23 "2"
        "由兄、姐扶养的弟、妹成年后，有负担能力的，对年老无赡养人的兄、姐有扶养的义务。"
     methods := [.literal]
     conclusion := "弟妹曾受该兄姐扶养，成年且有负担能力，该年老兄姐无赡养人时，弟妹负扶养义务。"
     scopeNote := "仅查已年老的兄姐。存在赡养人但拒养不能直接写成无赡养人。"
     externalFacts := ["弟妹身份、曾受该兄姐扶养、成年、负担能力、年老兄姐是否无赡养人。"] },
   fun f => inScope f.youngerSibling
     (f.raisedByElder.and (f.adult.and (f.able.and f.noSupporter)))⟩

theorem sibling_iff (f : SiblingFacts) :
    siblingDuty.expected f = .established ↔
      f.youngerSibling = .established ∧ f.raisedByElder = .established ∧
      f.adult = .established ∧ f.able = .established ∧ f.noSupporter = .established := by
  simp only [siblingDuty, inScope_iff, FactStatus.and_eq_established_iff]

/-- 其他条件齐备时，只改变有无赡养人的证据即可改变结果。 -/
theorem supporter_evidence (n : FactStatus) :
    siblingDuty.expected ⟨.established, .established, .established, .established, n⟩ = n ∧
    siblingDuty.expected ⟨.established, .established, .established, .negated, n⟩ = .negated := by
  cases n <;> decide

/-- 反例：有赡养人但拒养，不能仅凭拒养认定弟妹的本款义务。 -/
theorem refusal_not_absence (r : Ground → FactStatus) (h : r .other = .established)
    (a : FactStatus) :
    refusal.expected .established r = .established ∧
    siblingDuty.expected ⟨.established, .established, .established, a, .negated⟩ = .negated := by
  exact ⟨(refusal_iff _ _).2 ⟨rfl, Or.inr h⟩, by cases a <;> decide⟩

/-- 第75条第1款。其他事项必须另核是否属于“等”的范围。 -/
@[legal_model, legal_non_action] inductive Dispute where
  | support
  | maintenance
  | housing
  | property
  | otherCovered
  deriving DecidableEq, Repr

@[legal_model] def subjects : LegalModel (List Dispute) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 75 "1"
        "老年人与家庭成员因赡养、扶养或者住房、财产等发生纠纷"
     methods := [.literal]
     conclusion := "赡养、扶养、住房和财产分别列明，等字保留其他经核属于本款的纠纷。"
     scopeNote := "不将任意家庭争执自动列入。" },
   [.support, .maintenance, .housing, .property, .otherCovered]⟩

@[legal_model] def subjectsMapping : LegalModel.EnumerationMapping subjects where
  entries := [("赡养", [.support]), ("扶养", [.maintenance]), ("住房", [.housing]),
    ("财产", [.property]), ("等", [.otherCovered])]

@[legal_model] structure Routes where
  mayRequestMediation : FactStatus
  maySueDirectly : FactStatus
  mustEducate : FactStatus

@[legal_model] def relief :
    LegalModel (FactStatus → (Dispute → FactStatus) → FactStatus → FactStatus → Routes) :=
  ⟨{ source := .inEdition ⟨"cn_06_012", "2018-12-29"⟩ 75 "1"
        "老年人与家庭成员因赡养、扶养或者住房、财产等发生纠纷，可以申请人民调解委员会或者其他有关组织进行调解，也可以直接向人民法院提起诉讼。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_06_012", "2018-12-29"⟩ 75 "2"
        "人民调解委员会或者其他有关组织调解前款纠纷时，应当通过说服、疏导等方式化解矛盾和纠纷；对有过错的家庭成员，应当给予批评教育。",
        .relatedProvision, "调解时批评教育以该家庭成员有过错为条件。"⟩]
     conclusion := "任一适格纠纷均可申请调解或直接起诉。调解组织对有过错的家庭成员应给予批评教育。"
     scopeNote := "仅查途径与调解中的批评教育。不判断法院受理、胜诉或先予执行。"
     externalFacts := ["相对人家庭成员身份、各类纠纷成立情况、人民调解委员会或其他有关组织正在调解、该成员过错。"] },
   fun family disputes mediating fault =>
     let covered := subjects.expected.foldr (fun d acc => (disputes d).or acc) .negated
     let access := inScope family covered
     ⟨access, access, inScope access (mediating.and fault)⟩⟩

theorem direct_suit_iff (f m e : FactStatus) (d : Dispute → FactStatus) :
    (relief.expected f d m e).maySueDirectly = .established ↔
      f = .established ∧ (d .support = .established ∨ d .maintenance = .established ∨
        d .housing = .established ∨ d .property = .established ∨ d .otherCovered = .established) := by
  simp [relief, subjects, inScope_iff, either_iff]

theorem mediation_fault (f m e : FactStatus) (d : Dispute → FactStatus) :
    (relief.expected f d m e).mustEducate = .established ↔
      (relief.expected f d m e).mayRequestMediation = .established ∧
      m = .established ∧ e = .established := by
  unfold relief
  exact (inScope_iff _ _).trans (and_congr_right fun _ => FactStatus.and_eq_established_iff m e)

theorem no_prior_mediation (d : Dispute → FactStatus) (h : d .support = .established)
    (e : FactStatus) :
    let r := relief.expected .established d .negated e
    r.mayRequestMediation = .established ∧ r.maySueDirectly = .established ∧
      r.mustEducate = .negated := by
  have access := (direct_suit_iff .established .negated e d).2 ⟨rfl, Or.inl h⟩
  refine ⟨access, access, ?_⟩
  change inScope (relief.expected .established d .negated e).maySueDirectly
    (FactStatus.negated.and e) = .negated
  rw [access]
  cases e <;> rfl

theorem mediation_eq_direct_suit (f m e : FactStatus) (d : Dispute → FactStatus) :
    (relief.expected f d m e).mayRequestMediation =
      (relief.expected f d m e).maySueDirectly := by
  rfl

theorem family_routes_negated_iff (f m e : FactStatus) (d : Dispute → FactStatus) :
    (relief.expected f d m e).maySueDirectly = .negated ↔
      f = .established ∧ d .support = .negated ∧ d .maintenance = .negated ∧
        d .housing = .negated ∧ d .property = .negated ∧ d .otherCovered = .negated := by
  cases f <;> simp [relief, subjects, inScope, FactStatus.or_eq_negated_iff]

-- 身份未确认，或没有一类成立且仍有待核事项时，两条途径均待核。
theorem family_routes_unresolved (f m e : FactStatus) (d : Dispute → FactStatus)
    (h : f ≠ .established ∨ ((∀ k, d k ≠ .established) ∧ ∃ k, d k = .undetermined)) :
    (relief.expected f d m e).mayRequestMediation = .undetermined ∧
      (relief.expected f d m e).maySueDirectly = .undetermined := by
  rw [mediation_eq_direct_suit, and_self]
  have pos := direct_suit_iff f m e d
  have neg := family_routes_negated_iff f m e d
  cases hr : (relief.expected f d m e).maySueDirectly with
  | established =>
    obtain ⟨hf, hd⟩ := pos.mp hr
    have none := (h.resolve_left (fun hn => hn hf)).1
    simp [none] at hd
  | negated =>
    obtain ⟨hf, hs, hm, hh, hp, ho⟩ := neg.mp hr
    obtain ⟨k, hk⟩ := (h.resolve_left (fun hn => hn hf)).2
    cases k <;> simp [hs, hm, hh, hp, ho] at hk
  | undetermined => rfl

theorem education_from_disputes_iff (f m e : FactStatus) (d : Dispute → FactStatus) :
    (relief.expected f d m e).mustEducate = .established ↔
      (f = .established ∧ (d .support = .established ∨ d .maintenance = .established ∨
        d .housing = .established ∨ d .property = .established ∨ d .otherCovered = .established)) ∧
      m = .established ∧ e = .established := by
  rw [mediation_fault, mediation_eq_direct_suit, direct_suit_iff]

theorem education_without_access (f m e : FactStatus) (d : Dispute → FactStatus)
    (h : f ≠ .established ∨ ∀ k, d k ≠ .established) :
    (relief.expected f d m e).mustEducate = .undetermined := by
  have unavailable : (relief.expected f d m e).maySueDirectly ≠ .established := by
    rw [Ne, direct_suit_iff]
    rcases h with hf | hd
    · simp [hf]
    · simp [hd]
  change inScope (relief.expected f d m e).maySueDirectly (m.and e) = _
  simp only [inScope, unavailable, ↓reduceIte]

theorem education_with_access (m e : FactStatus) (d : Dispute → FactStatus)
    (h : ∃ k, d k = .established) :
    (relief.expected .established d m e).mustEducate = m.and e := by
  have access := (direct_suit_iff .established m e d).mpr (by
    refine ⟨rfl, ?_⟩
    obtain ⟨k, hk⟩ := h
    cases k <;> simp [hk])
  change inScope (relief.expected .established d m e).maySueDirectly (m.and e) = _
  rw [access]
  rfl

-- 若调解限于赡养纠纷，仅住房纠纷在调解中就会同时漏掉调解资格与批评教育。
example : relief.expected .established (fun k => if k = .housing then .established else .negated)
    .established .established = ⟨.established, .established, .established⟩ := by rfl

-- 仅住房或仅其他经核事项，均无需先调解。调解尚未开始，批评教育义务为否。
example (k : Dispute) (h : k = .housing ∨ k = .otherCovered) (e : FactStatus) :
    relief.expected .established (fun j => if j = k then .established else .negated)
      .negated e = ⟨.established, .established, .negated⟩ := by
  rcases h with rfl | rfl <;> cases e <;> rfl

-- 条号变化不会改变计算结果，另核各模型主引及调解中批评教育的辅引位置。
example :
    let position := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    ([farmland.reading.source, contact.reading.source, grounds.reading.source,
      labor.reading.source, marriedLife.reading.source, continuity.reading.source,
      siblingDuty.reading.source, subjects.reading.source, relief.reading.source] ++
      relief.reading.supporting.map (·.source)).map position =
      [(17, "1"), (18, "2"), (19, "1"), (19, "3"), (21, "1"), (21, "2"),
       (23, "2"), (75, "1"), (75, "1"), (75, "2")] := by decide

end CnLaw.Semantics.Social.ElderFamily.SupportAndRelief
