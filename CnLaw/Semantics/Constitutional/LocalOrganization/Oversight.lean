import CnLaw.Semantics.Constitutional.LocalOrganization.SessionThresholds

/-!
# 《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》地方人大监督与报告
2022-03-11 修正，2022-03-12 施行。https://www.hnrd.gov.cn/content/2022/03/15/11012496.html

第57至60条核代表选举审查、特定问题调查和代表联系，第66、69条核政府公开与闭会报告。
每次核同一主体和事项。主体或案卷一致性未获确认时，适用参数传未定或否，输出未定。
各项履职证据独立取值，不从未查明推断未履行。
-/

namespace CnLaw.Semantics.LocalOrganization.Oversight
open CnLaw CnLaw.Organization CnLaw.VotingThreshold
open SessionThresholds (proportion)

/-- 将未通过适用性校验的记录保留为未定。 -/
@[legal_auxiliary "供各输出共用的三值输入校验，不决定具体适用条件"]
def checked (scope value : FactStatus) : FactStatus :=
  if scope = .established then value else .undetermined

/-- 审查对象与审查标准分别取证，选举本身的合法性不参与履职判断。 -/
@[legal_model] def electionReview : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 57 "1"
        "代表资格审查委员会审查代表的选举是否符合法律规定。"
     methods := [.literal]
     conclusion := "审查须针对代表的选举并核查其合法性，仅清点选举材料不足以证明已审查合法性。"
     scopeNote := "只核审查事项，不确认代表资格。"
     externalFacts := ["代表资格审查委员会身份、是否审查代表选举、是否以法律规定为标准。"] },
   fun committee election legality => checked committee (election.and legality)⟩

theorem credentials_review_scope (s e l : FactStatus) :
    electionReview.expected s e l =
      if s ≠ .established then .undetermined
      else if e = .negated ∨ l = .negated then .negated
      else if e = .established ∧ l = .established then .established else .undetermined := by
  cases s <;> cases e <;> cases l <;> decide

/-- 核本级常委会收到的特定问题提议。人数为全体组成人员与其中书面联名的不同成员数。
第一项核提议途径，第二项另核全体会议决定组织，均不推定调查委员会已成立。 -/
@[legal_model] def inquiry :
    LegalModel (FactStatus → Option (Nat × Nat) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 58 "1"
        "主任会议或者五分之一以上的常务委员会组成人员书面联名，可以向本级人民代表大会常务委员会提议组织关于特定问题的调查委员会，由全体会议决定。"
     methods := [.literal]
     conclusion := "主任会议提议独立于书面联名。以上含本数，分母取全体组成人员。组织与否留给全体会议。"
     scopeNote := "仅核提议来源与其后决定，不核人选和表决程序。"
     externalFacts := ["主任会议是否提议、全体人数和书面联名人数、全体会议是否随后决定组织。"] },
   fun chair counts agreed =>
     let route := chair.or (proportion ⟨1, 5, .atLeast⟩ counts)
     (route, route.and agreed)⟩

theorem inquiry_written_fifth (n k : Nat) (hn : 0 < n) (hk : k ≤ n) (a : FactStatus) :
    inquiry.expected .negated (some (n,k)) a =
      if (n + 4) / 5 ≤ k then (.established, a) else (.negated, .negated) := by
  by_cases h : n ≤ 5*k
  · have he : (n + 4) / 5 ≤ k := by omega
    cases a <;> simp [inquiry, proportion, RatioThreshold.meets, Nat.ne_of_gt hn,
      Nat.not_lt.mpr hk, h, he] <;> decide
  · have he : ¬ (n + 4) / 5 ≤ k := by omega
    cases a <;> simp [inquiry, proportion, RatioThreshold.meets, Nat.ne_of_gt hn,
      Nat.not_lt.mpr hk, h, he] <;> decide

theorem inquiry_unverified_chair (n k : Nat) (hn : 0 < n) (hk : k ≤ n) (a : FactStatus) :
    inquiry.expected .undetermined (some (n,k)) a =
      if n ≤ 5*k then (.established,a)
      else (.undetermined, if a = .negated then .negated else .undetermined) := by
  by_cases h : n ≤ 5*k <;> cases a <;>
    simp [inquiry, proportion, RatioThreshold.meets, Nat.ne_of_gt hn,
      Nat.not_lt.mpr hk, h] <;> decide

theorem inquiry_adjacent_counts (k : Nat) (h : 0 < k) (a : FactStatus) :
    inquiry.expected .negated (some (5*k,k-1)) a = (.negated,.negated) ∧
    inquiry.expected .negated (some (5*k,k)) a = (.established,a) ∧
    inquiry.expected .negated (some (5*k,k+1)) a = (.established,a) := by
  rw [inquiry_written_fifth _ _ (by omega) (by omega),
      inquiry_written_fifth _ _ (by omega) (by omega),
      inquiry_written_fifth _ _ (by omega) (by omega)]
  simp [show (5*k+4)/5 = k by omega, show ¬ k ≤ k-1 by omega]

theorem inquiry_chair_independent (c : Option (Nat × Nat)) (a : FactStatus) :
    inquiry.expected .established c a = (.established,a) := by cases a <;> rfl

theorem inquiry_missing_counts (s a : FactStatus) :
    inquiry.expected s none a =
      if s = .established then (.established,a) else
        (.undetermined, if a = .negated then .negated else .undetermined) := by
  cases s <;> cases a <;> decide

theorem inquiry_inconsistent_counts (n k : Nat) (bad : n = 0 ∨ n < k) (s a : FactStatus) :
    inquiry.expected s (some (n,k)) a = inquiry.expected s none a := by
  simp [inquiry, proportion, bad]

/-- 报告是否已向本级常委会提出，以及拟议决议是否具备本款所指报告依据。 -/
@[legal_model] def inquiryReport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 58 "3"
        "调查委员会应当向本级人民代表大会常务委员会提出调查报告。常务委员会根据调查委员会的报告，可以作出相应的决议。"
     methods := [.literal]
     conclusion := "报告是调查委员会的义务，常委会依据报告作相应决议属于选择。"
     scopeNote := "不推断实际作出决议。"
     externalFacts := ["调查委员会和本级常委会身份、是否已向后者提出报告、决议内容是否依据该报告。"] },
   fun scope filed based => (checked scope filed, checked scope (filed.and based))⟩

theorem inquiry_resolution_basis (s f b : FactStatus) :
    inquiryReport.expected s f b =
      if s = .established then (f, if f = .negated ∨ b = .negated then .negated
        else if f = .established then b else .undetermined)
      else (.undetermined,.undetermined) := by
  cases s <;> cases f <;> cases b <;> decide

/-- 仅核第三款街道工作机构的两项履职记录。 -/
@[legal_model] def streetDuties :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 59 "3"
        "市辖区、不设区的市的人民代表大会常务委员会可以在街道设立工作机构。工作机构负责联系街道辖区内的人民代表大会代表，组织代表开展活动，反映代表和群众的建议、批评和意见，办理常务委员会交办的监督、选举以及其他工作，并向常务委员会报告工作。"
     methods := [.literal]
     conclusion := "设立属可选，机构成立后联系辖区代表与向常委会报告各自核验。"
     scopeNote := "不核其他职责或第四款比照适用。"
     externalFacts := ["是否为本款已设机构、是否联系辖区代表、是否向所属常委会报告工作。"] },
   fun body contact report => (checked body contact, checked body report)⟩

theorem street_contact_and_report (s c r : FactStatus) :
    streetDuties.expected s c r =
      if s = .established then (c,r) else (.undetermined,.undetermined) := by
  cases s <;> rfl

/-- 就县级以上地方人大常委会的工作机构核验联系代表机制。 -/
@[legal_model] def liaison :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 60 "1"
        "县级以上的地方各级人民代表大会常务委员会和各专门委员会、工作机构应当建立健全常务委员会组成人员和各专门委员会、工作机构联系代表的工作机制，支持和保障代表依法履职，扩大代表对各项工作的参与，充分发挥代表作用。"
     methods := [.literal]
     conclusion := "建立与健全均须有依据，单次联系记录不能替代机制建设。"
     scopeNote := "只取工作机构一类主体，不评价履职支持效果。"
     externalFacts := ["工作机构身份、机制已建立、健全要求已满足。健全标准由外部评价。"] },
   fun body created adequate => checked body (created.and adequate)⟩

theorem liaison_mechanism_test (s c a : FactStatus) :
    liaison.expected s c a =
      if s ≠ .established then .undetermined
      else if c = .negated ∨ a = .negated then .negated
      else if c = .established then a else .undetermined := by
  cases s <;> cases c <;> cases a <;> decide

theorem street_contact_without_mechanism (r : FactStatus) :
    streetDuties.expected .established .established r = (.established,r) ∧
    liaison.expected .established .undetermined .undetermined = .undetermined := by
  exact ⟨rfl,rfl⟩

/-- 同一次政府信息公开的三项要求。 -/
@[legal_model] def disclosure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 66 "1"
        "依法、及时、准确公开政府信息"
     methods := [.literal]
     conclusion := "公开政府信息须同时满足合法性、及时性与准确性。"
     scopeNote := "只核实际公开行为，不决定某项信息是否应公开，不设固定时限。"
     externalFacts := ["地方政府公开行为、依法性、及时性和准确性。"] },
   fun scope lawful timely accurate => checked scope ((lawful.and timely).and accurate)⟩

theorem local_disclosure_criteria (s l t a : FactStatus) :
    disclosure.expected s l t a =
      if s ≠ .established then .undetermined
      else if l = .negated ∨ t = .negated ∨ a = .negated then .negated
      else if l = .established ∧ t = .established then a else .undetermined := by
  cases s <;> cases l <;> cases t <;> cases a <;> decide

/-- 第一项核闭会期间特别报告义务是否触发，第二项核触发且尚未报告。 -/
@[legal_model] def recessReport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 69 "1"
        "县级以上的地方各级人民政府在本级人民代表大会闭会期间，对本级人民代表大会常务委员会负责并报告工作。"
     methods := [.literal]
     conclusion := "县级包括在内，层级和本级人大闭会须同时成立，已报告不消除义务触发事实。"
     scopeNote := "仅核向本级常委会报告，不判断负责关系、一般报告或逾期责任。"
     externalFacts := ["地方政府身份、县级以上、本级人大闭会、已向本级常委会报告工作。"] },
   fun govt level recess filed =>
     let duty := level.and recess
     (checked govt duty, checked govt (duty.and filed.not))⟩

theorem recess_reporting_trigger (s l r f : FactStatus) :
    (recessReport.expected s l r f).1 =
      if s ≠ .established then .undetermined
      else if l = .negated ∨ r = .negated then .negated
      else if l = .established then r else .undetermined := by
  cases s <;> cases l <;> cases r <;> rfl

theorem recess_reporting_outstanding (s l r f : FactStatus) :
    (recessReport.expected s l r f).2 =
      if s ≠ .established then .undetermined
      else if l = .negated ∨ r = .negated ∨ f = .established then .negated
      else if l = .established ∧ r = .established ∧ f = .negated then .established
      else .undetermined := by
  cases s <;> cases l <;> cases r <;> cases f <;> decide

example : [electionReview.reading, inquiry.reading, inquiryReport.reading, streetDuties.reading,
    liaison.reading, disclosure.reading, recessReport.reading].map
    (fun r => (r.source :: r.supporting.map (·.source)).map
      (fun s => (s.provision.article, s.provision.paragraph))) =
    [[(57,"1")], [(58,"1")], [(58,"3")], [(59,"3")], [(60,"1")], [(66,"1")], [(69,"1")]] := by rfl

end CnLaw.Semantics.LocalOrganization.Oversight
