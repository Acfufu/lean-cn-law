import CnLaw.Semantics.Constitution.StateInstitutions.IndependentPowers

/-!
# 《中华人民共和国行政诉讼法》一审管辖与审判权行使
2017-07-01 施行版，第4条第1款、第5、6、10、11、17条。
https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf

对同一行政案件，核查外部干涉、裁判依据和被诉行为的合法性审查，
分开判断当事人辩论与检察监督，另查最高人民法院一审管辖依据。
三态事实分别表示已证实、已否定、待核。审理记录不足时不推定已经履行。
-/

namespace CnLaw.Semantics.AdministrativeLitigation.TrialSafeguards
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.IndependentPowers (socialGroupType)

/-- 仅复用机关和团体类别，干涉行为须针对本案法院依法独立行使审判权。 -/
@[legal_model, legal_non_action] inductive SourceKind where
  | agency | association | person
  deriving DecidableEq, Repr

@[legal_model] def listedSources : LegalModel (List SourceKind) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 4 "1" "行政机关、社会团体和个人"
     methods := [.literal]
     conclusion := "三类来源分别核查，包括以个人身份实施的干涉。"
     scopeNote := "仅列本款明示来源，未列者不据此取得干涉许可。" },
   [.agency, .association, .person]⟩

@[legal_model] def sourceTerms : LegalModel.EnumerationMapping listedSources :=
  { entries := [("行政机关", [.agency]), ("社会团体", [.association]), ("个人", [.person])] }

@[legal_model, legal_organization_use] def sourceOrganizations : OrganizationReferences sourceTerms :=
  ⟨fun
    | .agency => some (.organizationType stateAdministrativeType)
    | .association => some (.organizationType socialGroupType)
    | .person => none⟩

/-- 对每类来源分别查明是否有干涉。仅有接触、辩论或监督记录不能直接填为干涉。 -/
@[legal_model] def interference : LegalModel ((SourceKind → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 4 "1"
       "人民法院依法对行政案件独立行使审判权，不受行政机关、社会团体和个人的干涉。"
     methods := [.literal]
     conclusion := "任一明列来源的干涉成立即可发现干涉，只有逐类排除才能否定这三类干涉。"
     scopeNote := "限人民法院依法审理行政案件，不据此判断裁判效力。"
     externalFacts := ["各类主体有无干涉本案独立审判，来源或行为性质未明时相应项待核。"] },
   fun evidence => listedSources.expected.foldr (fun s acc => (evidence s).or acc) .negated⟩

theorem trial_interference_sources (f : SourceKind → FactStatus) :
    (interference.expected f = .established ↔ ∃ s, f s = .established) ∧
    (interference.expected f = .negated ↔ ∀ s, f s = .negated) := by
  have ex : (∃ s, f s = .established) ↔ f .agency = .established ∨
      f .association = .established ∨ f .person = .established := by
    constructor
    · rintro ⟨s, h⟩
      cases s <;> simp [h]
    · rintro (h | h | h)
      · exact ⟨.agency, h⟩
      · exact ⟨.association, h⟩
      · exact ⟨.person, h⟩
  have all : (∀ s, f s = .negated) ↔ f .agency = .negated ∧
      f .association = .negated ∧ f .person = .negated := by
    exact ⟨fun h => ⟨h _, h _, h _⟩, fun h s => by cases s; exact h.1; exact h.2.1; exact h.2.2⟩
  rw [ex, all]
  simp only [interference, listedSources, List.foldr]
  cases f .agency <;> cases f .association <;> cases f .person <;> decide

/-- 裁判是否以事实为根据、以法律为准绳。单纯在卷中出现证据或条文不能证明已采用。 -/
@[legal_model] def judgmentBasis : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 5 "1"
       "人民法院审理行政案件，以事实为根据，以法律为准绳。"
     methods := [.literal]
     conclusion := "事实根据与法律准绳须同时具备，任何一项已证实缺失即可否定两项兼具。"
     scopeNote := "只核两项是否兼具，不评价单份证据的证明力或具体法律选择。"
     externalFacts := ["本案裁判是否以事实为根据、是否以法律为准绳。"] },
   fun facts law => facts.and law⟩

theorem trial_basis_both (f l : FactStatus) :
    (judgmentBasis.expected f l = .established ↔ f = .established ∧ l = .established) ∧
    (judgmentBasis.expected f l = .negated ↔ f = .negated ∨ l = .negated) := by
  cases f <;> cases l <;> decide

/-- 逐项核对被诉行政行为。分别给出第5条两项兼具、该行为合法性已受审查、
两条均满足的状态。审查了别的行为不能填补本项。 -/
@[legal_model] def actReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 6 "1"
       "人民法院审理行政案件，对行政行为是否合法进行审查。"
     methods := [.literal, .systematic]
     supporting := [⟨judgmentBasis.reading.source, .relatedProvision, "分别核裁判依据和审查对象。"⟩]
     conclusion := "审查须指向该被诉行政行为，且涉及其合法性。裁判依据齐备不能替代这一审查。"
     scopeNote := "对已确定应审查的行为核对本次审理记录，不从实施审查推出行为合法。"
     externalFacts := ["裁判的事实与法律依据、法院是否审查该行为、审查是否涉及合法性。"] },
   fun facts law sameAct legality =>
     let basis := judgmentBasis.expected facts law
     let checked := sameAct.and legality
     (basis, checked, basis.and checked)⟩

theorem trial_review_components (f l a q : FactStatus) :
    actReview.expected f l a q =
      (f.and l, a.and q, FactStatus.all [f, l, a, q]) := by
  cases f <;> cases l <;> cases a <;> cases q <;> decide

theorem trial_wrong_object (q : FactStatus) :
    actReview.expected .established .established .negated q =
      (.established, .negated, .negated) ∧
    actReview.expected .established .established .established q =
      (.established, q, q) := by
  cases q <;> decide

/-- 就同一次辩论机会分别核对权利、未获机会和有机会却未行使。
已完成该次辩论却记载同一机会从未提供，标记事实冲突，保留权利。 -/
@[legal_model] def debateRight :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 10 "1"
       "当事人在行政诉讼中有权进行辩论。"
     methods := [.literal]
     conclusion := "当事人有辩论权，未实际辩论不能单独证明没有机会，也不消灭权利。"
     scopeNote := "只核一次具体辩论机会，不判断限制是否合法或未行使是否构成放弃。"
     assumptions := ["同一次机会的提供与行使记录矛盾时，两项事实结论均待核。"]
     externalFacts := ["是否为本案当事人、有无该次机会、是否实际行使。"] },
   fun party opportunity exercised =>
     if party ≠ .established then (.undetermined, .undetermined, .undetermined)
     else if opportunity = .negated ∧ exercised = .established then
       (.established, .undetermined, .undetermined)
     else (.established, opportunity.not, opportunity.and exercised.not)⟩

theorem trial_debate_denial (o e : FactStatus) :
    let result := debateRight.expected .established o e
    result.1 = .established ∧
    (result.2.1 = .established ↔ o = .negated ∧ e ≠ .established) ∧
    (result.2.1 = .negated ↔ o = .established) ∧
    (result.2.2 = .established ↔ o = .established ∧ e = .negated) ∧
    (result.2.2 = .negated ↔
      (o = .negated ∧ e ≠ .established) ∨ (o ≠ .negated ∧ e = .established)) := by
  cases o <;> cases e <;> decide

theorem trial_debate_unconfirmed_party (p o e : FactStatus) (h : p ≠ .established) :
    debateRight.expected p o e = (.undetermined, .undetermined, .undetermined) := by
  cases p <;> first | contradiction | rfl

example : debateRight.expected .established .negated .established =
    (.established, .undetermined, .undetermined) := by decide

/-- 核查人民检察院的监督权限与一项具体监督活动的对象。
第一项是本条授权，第二项核该活动是否针对行政诉讼。 -/
@[legal_model] def procuratorialReview :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 11 "1"
       "人民检察院有权对行政诉讼实行法律监督。"
     methods := [.literal]
     conclusion := "检察院有法律监督权，针对行政诉讼的监督区别于仅针对原行政行为的监督。"
     scopeNote := "本条不直接确认具体监督手段合法，也不要求人民检察院必须在个案行使。其他主体另核。"
     externalFacts := ["行为人是否人民检察院、所查法律监督活动是否以行政诉讼为对象。"] },
   fun procuratorate litigation =>
     if procuratorate = .established then (.established, litigation) else (.undetermined, .undetermined)⟩

theorem trial_supervision_object (p s : FactStatus) :
    (procuratorialReview.expected p s = (.established, s) ↔ p = .established) ∧
    (procuratorialReview.expected p s = (.undetermined, .undetermined) ↔ p ≠ .established) := by
  cases p <;> cases s <;> decide

/-- 同一案件可同时存在辩论权和检察监督权。是否有个人另行干涉仍须查证。 -/
theorem trial_supervision_not_interference (o e i : FactStatus) :
    (debateRight.expected .established o e).1 = .established ∧
    procuratorialReview.expected .established .established = (.established, .established) ∧
    interference.expected (fun s => if s = .person then i else .negated) = i := by
  cases o <;> cases e <;> cases i <;> decide

/-- 同一行政案件的一审属性与全国范围内重大、复杂的综合认定。 -/
@[legal_model] def nationalInstance : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 17 "1"
       "最高人民法院管辖全国范围内重大、复杂的第一审行政案件。"
     methods := [.literal]
     conclusion := "第一审与全国范围内重大、复杂的认定须兼具。一审属性不能由影响范围替代。"
     scopeNote := "仅核最高人民法院依本条管辖的依据，否定不排除其他依据。"
     externalFacts := ["是否第一审、是否经核定属于全国范围内重大、复杂的案件。"] },
   fun first national => first.and national⟩

theorem trial_national_conditions (f n : FactStatus) :
    (nationalInstance.expected f n = .established ↔ f = .established ∧ n = .established) ∧
    (nationalInstance.expected f n = .negated ↔ f = .negated ∨ n = .negated) := by
  cases f <;> cases n <;> decide

-- 对每一类核查组织引用，个人没有组织标识。
example : listedSources.expected.map sourceOrganizations.referent =
    [some (.organizationType stateAdministrativeType), some (.organizationType socialGroupType),
     none] := by rfl

-- 按法条顺序核对所有模型的主引、辅引条款。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [listedSources.reading, interference.reading, judgmentBasis.reading, actReview.reading,
     debateRight.reading, procuratorialReview.reading, nationalInstance.reading].map
      (fun r => (loc r.source, r.supporting.map (fun e => loc e.source))) =
      [((4,"1"),[]), ((4,"1"),[]), ((5,"1"),[]), ((6,"1"),[(5,"1")]),
       ((10,"1"),[]), ((11,"1"),[]), ((17,"1"),[])] := by rfl

end CnLaw.Semantics.AdministrativeLitigation.TrialSafeguards
