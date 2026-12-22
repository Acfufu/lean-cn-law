import CnLaw.Semantics.Constitutional.LocalOrganization.SessionThresholds
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》代表履职与监督
2022-03-11 第六次修正，2022-03-12 施行。
https://rd.yj.gov.cn/col/col1339764/art/2026/art_76f0d21e9956457486ce3d09fb00405c.html

第23、35、36条区分审议中的询问、专门委员会提案和特定问题调查。
第39至41条分别核对会议行为、强制措施的程序保障和旅费需要。
每次核对同一层级的一件事。主体不符、身份存疑或证据冲突时，主体资格不作肯定输入。
否定仅表示所查条件不满足，不推断其他依据下的权限或责任。
-/

namespace CnLaw.Semantics.LocalOrganization.DeputyOversight
open CnLaw CnLaw.Organization CnLaw.Semantics.Shared.ActionVocabulary

/-- 先核询问权，再核派人说明义务。实际提出询问是第二项独有的事实。 -/
@[legal_model] def inquiry : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 23 "1"
        "在地方各级人民代表大会审议议案的时候，代表可以向有关地方国家机关提出询问，由有关机关派人说明。"
     methods := [.literal]
     conclusion := "代表在审议议案时可询问有关地方国家机关。该询问提出后，有关机关应派人说明。"
     scopeNote := "只核本条询问，不核质询案，也不判断已否派人。"
     externalFacts := ["代表身份、是否正在审议议案、对象是否为有关地方国家机关、是否已向该对象提出询问。"] },
   fun deputy debating relevant asked =>
     if deputy = .established then
       let mayAsk := debating.and relevant
       (mayAsk, mayAsk.and asked)
     else (.undetermined, .undetermined)⟩

theorem deputy_inquiry_stages (d r q : FactStatus) :
    let result := inquiry.expected .established d r q
    (result.1 = .established ↔ d = .established ∧ r = .established) ∧
    (result.1 = .negated ↔ d = .negated ∨ r = .negated) ∧
    (result.2 = .established ↔ d = .established ∧ r = .established ∧ q = .established) ∧
    (result.2 = .negated ↔ d = .negated ∨ r = .negated ∨ q = .negated) := by
  cases d <;> cases r <;> cases q <;> decide

/-- 专门委员会拟向主席团或常委会提出议案时，单独核对议案的事项范围。 -/
@[legal_model] def motionSubject :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 35 "1.2"
        "向本级人民代表大会主席团或者常务委员会提出属于本级人民代表大会或者常务委员会职权范围内同本委员会有关的议案，"
     methods := [.literal]
     conclusion := "两种职权根据择一即可，均须与提案的专门委员会有关。"
     scopeNote := "只核事项，不判送交手续、起草或议程安排。"
     externalFacts := ["专门委员会身份、事项分别属于本级人大和常委会职权的情况、与该委员会的关联。"] },
   fun committee congress standing related =>
     if committee = .established then (congress.or standing).and related else .undetermined⟩

theorem special_committee_motion_scope (c s r : FactStatus) :
    (motionSubject.expected .established c s r = .established ↔
      (c = .established ∨ s = .established) ∧ r = .established) ∧
    (motionSubject.expected .established c s r = .negated ↔
      (c = .negated ∧ s = .negated) ∨ r = .negated) := by
  cases c <;> cases s <;> cases r <;> decide

/-- 全体代表数与同一提议的有效书面联名人数，按人去重。主席团提议另核。 -/
@[legal_model] def investigationProposal :
    LegalModel (FactStatus → FactStatus → Option (Nat × Nat) → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 36 "2"
        "主席团或者十分之一以上代表书面联名，可以向本级人民代表大会提议组织关于特定问题的调查委员会，由主席团提请全体会议决定。"
     methods := [.literal, .systematic]
     conclusion := "县级以上含县级。主席团可独立提议。代表书面联名以全体代表为分母，以上含本数。"
     scopeNote := "限特定问题。只查提议根据，不由此推出全体会议已决定。"
     supporting := [⟨localOrganizationFamily.source .amended2022 36 "1"
       "县级以上的地方各级人民代表大会可以组织关于特定问题的调查委员会。", .relatedProvision, "组织权限的层级。"⟩]
     externalFacts := ["本级人大是否在县级以上、主席团是否提议、全体代表与书面联名人数。缺证传空值。"] },
   fun eligible presidium counts =>
     if eligible = .established then
       presidium.or (SessionThresholds.proportion ⟨1, 10, .atLeast⟩ counts)
     else .undetermined⟩

theorem investigation_written_count (n k : Nat) (hn : 0 < n) (hk : k ≤ n) (p : FactStatus) :
    investigationProposal.expected .established p (some (n,k)) =
      if (n + 9) / 10 ≤ k then .established else p := by
  by_cases h : n ≤ 10*k
  · have h' : (n + 9) / 10 ≤ k := by omega
    cases p <;> simp [investigationProposal, SessionThresholds.proportion,
      VotingThreshold.RatioThreshold.meets, Nat.ne_of_gt hn, Nat.not_lt.mpr hk, h, h'] <;> rfl
  · have h' : ¬ (n + 9) / 10 ≤ k := by omega
    cases p <;> simp [investigationProposal, SessionThresholds.proportion,
      VotingThreshold.RatioThreshold.meets, Nat.ne_of_gt hn, Nat.not_lt.mpr hk, h, h'] <;> rfl

theorem investigation_tenth_neighbors (m : Nat) (hm : 0 < m) :
    let check := fun k => investigationProposal.expected .established .negated (some (10*m,k))
    check (m-1) = .negated ∧ check m = .established ∧ check (m+1) = .established := by
  dsimp only
  rw [investigation_written_count _ _ (by omega) (by omega),
      investigation_written_count _ _ (by omega) (by omega),
      investigation_written_count _ _ (by omega) (by omega)]
  simp [show (10*m+9)/10 = m by omega, show ¬ m ≤ m-1 by omega]

theorem investigation_unverified_count (p : FactStatus) (n k : Nat) (bad : n = 0 ∨ n < k) :
    investigationProposal.expected .established p none =
      (if p = .established then .established else .undetermined) ∧
    investigationProposal.expected .established p (some (n,k)) =
      investigationProposal.expected .established p none := by
  cases p <;> simp [investigationProposal, SessionThresholds.proportion, bad] <;> rfl

/-- 按同一提议的先后记录核对。即使主席团自行提议，仍须提请全体会议决定。 -/
@[legal_model] def investigationDecision : LegalModel
    (FactStatus → FactStatus → Option (Nat × Nat) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := investigationProposal.reading.source
     methods := [.literal, .systematic]
     conclusion := "提议有据、主席团提请且其后全体会议决定组织，才确认本路径走完。"
     scopeNote := "不审成员提名。全体会议表决效力外核，不从提请推定同意。"
     supporting := investigationProposal.reading.supporting
     externalFacts := ["提议事实、主席团是否提请、全体会议是否随后决定组织。"] },
   fun eligible p counts referred adopted =>
     if eligible = .established then
       ((investigationProposal.expected eligible p counts).and referred).and adopted
     else .undetermined⟩

theorem investigation_decision_steps (p r a : FactStatus) (counts : Option (Nat × Nat)) :
    let ground := investigationProposal.expected .established p counts
    let outcome := investigationDecision.expected .established p counts r a
    (outcome = .established ↔ ground = .established ∧ r = .established ∧ a = .established) ∧
    (outcome = .negated ↔ ground = .negated ∨ r = .negated ∨ a = .negated) := by
  simp only [investigationDecision, ↓reduceIte]
  cases investigationProposal.expected .established p counts <;> cases r <;> cases a <;> decide

/-- 会议发言、表决分别受保护，不要求同时发生。 -/
@[legal_model] def protectedActs : LegalModel (List Action) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 39 "1" "发言和表决"
     methods := [.literal]
     conclusion := "分别列入发言与表决。"
     scopeNote := "只列行为，不由行为直接推定主体和场合。" },
   [.speak, .vote]⟩

@[legal_model] def protectedTerms : LegalModel.EnumerationMapping protectedActs :=
  { entries := [("发言", [.speak]), ("表决", [.vote])] }

/-- 单查地方人大代表在人大会议上的行为。未知行为不推为名单外。 -/
@[legal_model] def meetingProtection :
    LegalModel (FactStatus → FactStatus → Option Action → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 39 "1"
        "地方各级人民代表大会代表、常务委员会组成人员，在人民代表大会和常务委员会会议上的发言和表决，不受法律追究。"
     methods := [.literal]
     conclusion := "代表在人大会议上发言或表决，各自满足本条不受法律追究的行为条件。"
     scopeNote := "仅核代表与人大会议这一组合。其他组合和其他行为的责任另查。"
     supporting := [⟨protectedActs.reading.source, .relatedProvision, "行为按本条明列词组识别。"⟩]
     externalFacts := ["代表身份、是否在人大会议上、所查具体行为。"] },
   fun deputy meeting act =>
     if deputy = .established then
       meeting.and (match act with
         | none => .undetermined
         | some a => FactStatus.ofBool (protectedActs.expected.contains a))
     else .undetermined⟩

theorem deputy_meeting_acts (m : FactStatus) (a : Action) :
    meetingProtection.expected .established m (some a) =
      if a = .speak ∨ a = .vote then m else .negated := by
  cases m <;> cases a <;> rfl

theorem deputy_missing_act (m : FactStatus) :
    meetingProtection.expected .established m none =
      if m = .negated then .negated else .undetermined := by
  cases m <;> rfl

/-- 每次核对同一项拟逮捕或刑事审判的许可。会期未明时只采两条路径的一致结果。 -/
@[legal_model] def measurePermission :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 40 "1"
        "县级以上的地方各级人民代表大会代表，非经本级人民代表大会主席团许可，在大会闭会期间，非经本级人民代表大会常务委员会许可，不受逮捕或者刑事审判。"
     methods := [.literal]
     conclusion := "大会开会时查本级主席团许可，闭会时查本级常委会许可。"
     scopeNote := "只核必要许可。许可成立也不判断逮捕或刑事审判合法。"
     assumptions := ["会期未核定时，对两种会期分别核对，结果不同则待核。"]
     externalFacts := ["县级以上地方人大代表身份、大会是否开会、两机关各自对该措施的许可事实。"] },
   fun deputy inSession presidium standing =>
     if deputy = .established then
       if inSession = .established then presidium
       else if inSession = .negated then standing
       else if presidium = standing then presidium else .undetermined
     else .undetermined⟩

theorem deputy_permission_by_session (p s : FactStatus) :
    measurePermission.expected .established .established p s = p ∧
    measurePermission.expected .established .negated p s = s ∧
    (measurePermission.expected .established .undetermined p s = .established ↔
      p = .established ∧ s = .established) ∧
    (measurePermission.expected .established .undetermined p s = .negated ↔
      p = .negated ∧ s = .negated) := by
  cases p <;> cases s <;> decide

/-- 现行犯拘留另查执行拘留的公安机关的立即报告义务及其未履行状态。 -/
@[legal_model] def detentionNotice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 40 "1"
        "如果因为是现行犯被拘留，执行拘留的公安机关应当立即向该级人民代表大会主席团或者常务委员会报告。"
     methods := [.literal, .systematic]
     conclusion := "因现行犯被拘留触发立即报告义务。已向任一所列机关立即报告即可满足本句。"
     scopeNote := "限执行拘留的公安机关。不以逮捕许可替代报告，不设固定小时数。"
     supporting := [⟨measurePermission.reading.source, .relatedProvision, "本条首句限定代表范围。"⟩]
     externalFacts := ["县级以上地方人大代表身份、因现行犯被拘留、执行机关向主席团和常委会立即报告的各自事实。"] },
   fun deputy detained presidium standing =>
     if deputy = .established then (detained, detained.and (presidium.or standing).not)
     else (.undetermined, .undetermined)⟩

theorem deputy_detention_reporting (d p s : FactStatus) :
    let result := detentionNotice.expected .established d p s
    result.1 = d ∧
    (result.2 = .established ↔ d = .established ∧ p = .negated ∧ s = .negated) ∧
    (result.2 = .negated ↔ d = .negated ∨ p = .established ∨ s = .established) := by
  cases d <;> cases p <;> cases s <;> decide

/-- 仅核国家给予往返旅费的条件，所需费用另核。 -/
@[legal_model] def returnTravel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 41 "1"
        "地方各级人民代表大会代表在出席人民代表大会会议和执行代表职务的时候，国家根据需要给予往返的旅费和必要的物质上的便利或者补贴。"
     methods := [.literal]
     conclusion := "出席会议和执行职务是并列场合，任一场合仍须核实往返旅费需要。"
     scopeNote := "不判断金额、其他物质便利或补贴，也不推定已经给付。"
     externalFacts := ["代表身份、出席人大会议、执行代表职务、本次往返旅费需要。"] },
   fun deputy attending serving need =>
     if deputy = .established then need.and (attending.or serving) else .undetermined⟩

theorem deputy_travel_need (a s n : FactStatus) :
    (returnTravel.expected .established a s n = .established ↔
      (a = .established ∨ s = .established) ∧ n = .established) ∧
    (returnTravel.expected .established a s n = .negated ↔
      (a = .negated ∧ s = .negated) ∨ n = .negated) := by
  cases a <;> cases s <;> cases n <;> decide

/-- 分别将各入口要求的主体身份置为不符或待核，不能据此判断责任或程序效力。 -/
theorem oversight_unverified_capacity (x a b c : FactStatus) (hx : x ≠ .established)
    (counts : Option (Nat × Nat)) (act : Option Action) :
    inquiry.expected x a b c = (.undetermined, .undetermined) ∧
    motionSubject.expected x a b c = .undetermined ∧
    investigationProposal.expected x a counts = .undetermined ∧
    investigationDecision.expected x a counts b c = .undetermined ∧
    meetingProtection.expected x a act = .undetermined ∧
    measurePermission.expected x a b c = .undetermined ∧
    detentionNotice.expected x a b c = (.undetermined, .undetermined) ∧
    returnTravel.expected x a b c = .undetermined := by
  simp [inquiry, motionSubject, investigationProposal, investigationDecision, meetingProtection,
    measurePermission, detentionNotice, returnTravel, hx]

example : inquiry.expected .established .established .established .negated =
    (.established, .negated) := by rfl
example : investigationDecision.expected .established .established none .negated .established =
    .negated := by rfl
example : investigationDecision.expected .established .negated (some (101,11))
    .established .established = .established := by rfl
example : measurePermission.expected .established .negated .established .negated = .negated ∧
    detentionNotice.expected .established .established .negated .undetermined =
      (.established, .undetermined) := by decide
example : returnTravel.expected .established .negated .established .established =
    .established := by rfl

-- 按正文顺序锁定每个直接模型的主引及各自辅引位置。
example :
    [inquiry.reading, motionSubject.reading, investigationProposal.reading,
     investigationDecision.reading, protectedActs.reading, meetingProtection.reading,
     measurePermission.reading, detentionNotice.reading, returnTravel.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [((23,"1"),[]), ((35,"1.2"),[]), ((36,"2"),[(36,"1")]), ((36,"2"),[(36,"1")]),
     ((39,"1"),[]), ((39,"1"),[(39,"1")]), ((40,"1"),[]), ((40,"1"),[(40,"1")]),
     ((41,"1"),[])] := by rfl

end CnLaw.Semantics.LocalOrganization.DeputyOversight
