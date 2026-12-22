import CnLaw.Semantics.Constitutional.LocalOrganization.DispatchedOrgans

/-!
# 《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》会议分工与人事决定
2022年3月11日第六次修正，3月12日起施行。全国人大常委会公报第2号，第274至275页。
https://wb.flk.npc.gov.cn/flfg/PDF/44f2b4433377411b91c4ea4e29ef34df.pdf

依次核第11、13条检察长选举和罢免的报批，第15、17条召集与主持，第12、18条
乡级主席、副主席的选举、设置和兼职。每次核同一事项，未核实或相互冲突的证据
输入未定。主体范围未确认时不作个案判断。分项符合不能推出整个会议或任免有效。
-/

namespace CnLaw.Semantics.LocalOrganization.SessionOfficers
open CnLaw CnLaw.Organization

/-! ## 检察长。分别核对须报批的事由和手续是否齐备。 -/

/-- 每项只记本案相应行为的证据。提请与批准分别核实，另核三步先后。 -/
@[legal_model] structure ApprovalRecord where
  reported : FactStatus  -- 向上一级人民检察院检察长报送
  submitted : FactStatus -- 上一级人民检察院检察长向该级人大常委会提请
  approved : FactStatus  -- 该级人大常委会批准
  ordered : FactStatus   -- 只核所报三个动作的先后，行为人是否正确由前三项核定，缺动作时填未定

/-- 首项为报批要求是否触发，次项为已触发且手续齐备。 -/
@[legal_model] def electionReview :
    LegalModel (FactStatus → FactStatus → ApprovalRecord → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 11 "1.6"
       "选出的人民检察院检察长，须报经上一级人民检察院检察长提请该级人民代表大会常务委员会批准；"
     methods := [.literal]
     conclusion := "选出即须报批，批准不能代替上一级检察长提请。"
     scopeNote := "县级以上地方人大选举本级检察长，不判断任职起算。"
     supporting := [⟨localOrganizationFamily.source .amended2022 11 "1"
       "县级以上的地方各级人民代表大会行使下列职权：", .relatedProvision, "确定行使职权的主体。"⟩]
     externalFacts := ["主体及事项适格、是否已选出、各步骤的行为人和先后。"] },
   fun scope elected r =>
     if scope = .established then
       (elected, elected.and (r.reported.and (r.submitted.and (r.approved.and r.ordered))))
     else (.undetermined, .undetermined)⟩

@[legal_model] def removalReview :
    LegalModel (FactStatus → FactStatus → FactStatus → ApprovalRecord → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 13 "1"
       "罢免人民检察院检察长，须报经上一级人民检察院检察长提请该级人民代表大会常务委员会批准。"
     methods := [.literal, .systematic]
     conclusion := "限本大会选出的检察长。罢免另须履行同样报批步骤，不能沿用选举时的批准。"
     scopeNote := "仅核罢免报批，原选举归属不符时不据此判断其他机关的权限。"
     supporting := [⟨localOrganizationFamily.source .amended2022 13 "1"
       "县级以上的地方各级人民代表大会有权罢免本级人民代表大会常务委员会的组成人员和由它选出的监察委员会主任、人民法院院长、人民检察院检察长。",
       .relatedProvision, "限定罢免主体和选举归属。"⟩]
     externalFacts := ["县级以上地方人大及本级检察长、由该大会选出、已作罢免决定、本次报批记录。"] },
   fun scope electedHere removed r =>
     electionReview.expected (scope.and electedHere) removed r⟩

theorem chief_election_steps (e : FactStatus) (r : ApprovalRecord) :
    (electionReview.expected .established e r).1 = e ∧
    ((electionReview.expected .established e r).2 = .established ↔
      e = .established ∧ r.reported = .established ∧ r.submitted = .established ∧
      r.approved = .established ∧ r.ordered = .established) := by
  exact ⟨rfl, by simp [electionReview, FactStatus.and_eq_established_iff]⟩

theorem chief_review_incomplete (e : FactStatus) (r : ApprovalRecord) :
    (electionReview.expected .established e r).2 = .negated ↔
      e = .negated ∨ r.reported = .negated ∨ r.submitted = .negated ∨
      r.approved = .negated ∨ r.ordered = .negated := by
  have h (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp [electionReview, h]

theorem chief_election_outside (s e : FactStatus) (r : ApprovalRecord) (h : s ≠ .established) :
    electionReview.expected s e r = (.undetermined, .undetermined) := by
  simp [electionReview, h]

theorem chief_removal_scope (s e d : FactStatus) (r : ApprovalRecord) :
    removalReview.expected s e d r =
      if s = .established ∧ e = .established then electionReview.expected .established d r
      else (.undetermined, .undetermined) := by
  cases s <;> cases e <;> rfl

theorem chief_removal_fresh_submission (a b : FactStatus) :
    removalReview.expected .established .established .established
      ⟨a, .negated, .established, b⟩ = (.established, .negated) := by
  cases a <;> rfl

/-! ## 县级以上会议。召集、预备会议主持、大会主持是三个不同判断。 -/

@[legal_model] def convening : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 15 "1"
       "县级以上的地方各级人民代表大会会议由本级人民代表大会常务委员会召集。"
     methods := [.literal]
     conclusion := "召集者须同时具备人大常委会身份和本级关系。"
     scopeNote := "县级包括在内。本条未单列首次会议召集者的届次。"
     externalFacts := ["是否县级以上地方人大会议、召集者是否人大常委会、是否属于本级。"] },
   fun scope committee localBody =>
     if scope = .established then committee.and localBody else .undetermined⟩

@[legal_model] def preparatory :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 17 "2"
       "预备会议由本级人民代表大会常务委员会主持。每届人民代表大会第一次会议的预备会议，由上届本级人民代表大会常务委员会主持。"
     methods := [.literal, .systematic]
     conclusion := "第一次会议增加上届限定，其他会议查本级常委会。"
     scopeNote := "仅核明示身份条件。本级常委会的现实存续另核。"
     supporting := [⟨localOrganizationFamily.source .amended2022 17 "1"
       "县级以上的地方各级人民代表大会每次会议举行预备会议", .relatedProvision, "预备会议的层级范围。"⟩]
     externalFacts := ["会议层级、主持者的机关类别及本级关系、是否本届首次会议、主持者是否上届。"] },
   fun scope committee localBody first previous =>
     if scope = .established then (committee.and localBody).and (first.not.or previous)
     else .undetermined⟩

@[legal_model] def plenaryChair : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 17 "3"
       "县级以上的地方各级人民代表大会举行会议的时候，由主席团主持会议。"
     methods := [.literal]
     conclusion := "大会由主席团主持，预备会议的主持身份不能代替主席团身份。"
     scopeNote := "不判断主席团选举程序。"
     externalFacts := ["是否县级以上地方人大会议、是否由本次大会主席团主持。"] },
   fun scope presidium => if scope = .established then presidium else .undetermined⟩

theorem local_convener_identity (c l : FactStatus) :
    (convening.expected .established c l = .established ↔ c = .established ∧ l = .established) ∧
    (convening.expected .established c l = .negated ↔ c = .negated ∨ l = .negated) := by
  cases c <;> cases l <;> decide

theorem preparatory_first_session (c l f p : FactStatus) :
    preparatory.expected .established c l f p =
      if c = .negated ∨ l = .negated ∨ (f = .established ∧ p = .negated) then .negated
      else if c = .established ∧ l = .established ∧ (f = .negated ∨ p = .established)
        then .established else .undetermined := by
  cases c <;> cases l <;> cases f <;> cases p <;> decide

theorem local_chairs_distinct (p : FactStatus) :
    convening.expected .established .established .established = .established ∧
    preparatory.expected .established .established .established .established p = p ∧
    plenaryChair.expected .established .negated = .negated ∧
    plenaryChair.expected .established .established = .established ∧
    plenaryChair.expected .established .undetermined = .undetermined := by
  cases p <;> decide

theorem local_session_scope (s c l f p : FactStatus) (h : s ≠ .established) :
    convening.expected s c l = .undetermined ∧ preparatory.expected s c l f p = .undetermined ∧
    plenaryChair.expected s c = .undetermined := by
  simp [preparatory, convening, plenaryChair, h]

/-! ## 乡级主席与副主席。先核选举机关和代表资格，再分别核职数与任职冲突。 -/

@[legal_model, legal_non_action] inductive ChairOffice where
  | chair -- 主席
  | vice  -- 副主席
  deriving DecidableEq

@[legal_model] def electingAreas : LegalModel (List Constitution.LocalOrgans.Unit) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 12 "1" "乡、民族乡、镇"
     methods := [.literal]
     conclusion := "三类区划均在乡级职权范围内。"
     scopeNote := "只识别区划类别，人大身份另核。" }, [.township, .ethnicTownship, .town]⟩

@[legal_model] def areaWords : LegalModel.EnumerationMapping electingAreas :=
  { entries := [("乡", [.township]), ("民族乡", [.ethnicTownship]), ("镇", [.town])] }

@[legal_model] def electedOffices : LegalModel (List ChairOffice) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 12 "1.6"
       "选举本级人民代表大会主席、副主席；"
     methods := [.literal]
     conclusion := "主席与副主席均由本级人大选举。"
     scopeNote := "仅列本项职务，不能据此推断副主席必设。"
     supporting := [⟨electingAreas.reading.source, .relatedProvision, "本款统领句的区划范围。"⟩] },
   [.chair, .vice]⟩

@[legal_model] def officeWords : LegalModel.EnumerationMapping electedOffices :=
  { entries := [("主席", [.chair]), ("副主席", [.vice])] }

@[legal_model] def chairElection :
    LegalModel (Option Constitution.LocalOrgans.Unit → Option ChairOffice → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 18 "1"
       "主席、副主席由本级人民代表大会从代表中选出"
     methods := [.literal, .systematic]
     conclusion := "两职均须由本级人大选举，且人选须为本级代表。"
     scopeNote := "只验选举主体与人选来源。区划或职务不适用或不明时未定。"
     supporting := [⟨electingAreas.reading.source, .relatedProvision, "乡级区划。"⟩,
       ⟨electedOffices.reading.source, .relatedProvision, "两职选举权归属。"⟩]
     externalFacts := ["区划、所选职务、是否由本级人大选出、当选人是否为本级代表。"] },
   fun area office byCongress deputy =>
     if (area.any fun a => electingAreas.expected.contains a) &&
        (office.any fun o => electedOffices.expected.contains o)
     then byCongress.and deputy else .undetermined⟩

theorem township_elector_and_deputy (a : Constitution.LocalOrgans.Unit) (o : ChairOffice) (c d : FactStatus) :
    chairElection.expected (some a) (some o) c d =
      if a = .township ∨ a = .ethnicTownship ∨ a = .town then
        if c = .negated ∨ d = .negated then .negated
        else if c = .established ∧ d = .established then .established else .undetermined
      else .undetermined := by
  have h : c.and d = (if c = .negated ∨ d = .negated then .negated
      else if c = .established ∧ d = .established then .established else .undetermined) := by
    cases c <;> cases d <;> decide
  rw [← h]
  cases a <;> cases o <;> rfl

theorem township_election_missing (a : Option Constitution.LocalOrgans.Unit) (o : Option ChairOffice) (c d : FactStatus) :
    chairElection.expected none o c d = .undetermined ∧
    chairElection.expected a none c d = .undetermined := by
  simp [chairElection]

@[legal_model] def planAreas : LegalModel (List Constitution.LocalOrgans.Unit) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 18 "1" "乡、民族乡、镇"
     methods := [.literal]
     conclusion := "三类区划均在职务设置范围内。"
     scopeNote := "只识别区划类别，人大身份另核。" }, [.township, .ethnicTownship, .town]⟩

@[legal_model] def planAreaWords : LegalModel.EnumerationMapping planAreas :=
  { entries := [("乡", [.township]), ("民族乡", [.ethnicTownship]), ("镇", [.town])] }

/-- 核对设置方案，人数指拟设职数，零指不设，缺失与零分开。 -/
@[legal_model] def chairPlan : LegalModel (Option Constitution.LocalOrgans.Unit → FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 18 "1"
       "乡、民族乡、镇的人民代表大会设主席，并可以设副主席一人至二人。"
     methods := [.literal]
     conclusion := "须设主席。可以不设副主席，选择设置时一人和二人均可。"
     scopeNote := "限人大职务设置，不以在职实有人数判断缺额。"
     supporting := [⟨planAreas.reading.source, .relatedProvision, "本款设置职务的区划。"⟩]
     externalFacts := ["人大区划、是否设主席、拟设副主席人数。"] },
   fun area chair count =>
     if area.any (fun a => planAreas.expected.contains a) then
       chair.and (match count with
         | none => .undetermined
         | some n => if n ≤ 2 then .established else .negated)
     else .undetermined⟩

theorem township_plan_scope (a : Constitution.LocalOrgans.Unit) (c : FactStatus) (n : Option Nat)
    (h : a ≠ .township ∧ a ≠ .ethnicTownship ∧ a ≠ .town) :
    chairPlan.expected (some a) c n = .undetermined := by
  cases a <;> first | rfl | simp at h

theorem township_plan_limit (a : Constitution.LocalOrgans.Unit)
    (h : a = .township ∨ a = .ethnicTownship ∨ a = .town) (c : FactStatus) (n : Nat) :
    chairPlan.expected (some a) c (some n) = if n < 3 then c else .negated := by
  have ha : a ∈ planAreas.expected := by rcases h with rfl | rfl | rfl <;> decide
  by_cases hn : n ≤ 2
  · have ht : n < 3 := by omega
    cases c <;> simp [chairPlan, ha, hn, ht] <;> rfl
  · have ht : ¬n < 3 := by omega
    cases c <;> simp [chairPlan, ha, hn, ht] <;> rfl

theorem township_plan_edges (a : Constitution.LocalOrgans.Unit)
    (h : a = .township ∨ a = .ethnicTownship ∨ a = .town) (c : FactStatus) :
    chairPlan.expected (some a) c (some 0) = c ∧
    chairPlan.expected (some a) c (some 1) = c ∧
    chairPlan.expected (some a) c (some 2) = c ∧
    chairPlan.expected (some a) c (some 3) = .negated := by
  simp [township_plan_limit a h]

theorem township_plan_unknown (a : Constitution.LocalOrgans.Unit)
    (h : a = .township ∨ a = .ethnicTownship ∨ a = .town)
    (c : FactStatus) (n : Option Nat) :
    chairPlan.expected none c n = .undetermined ∧
    chairPlan.expected (some a) c none = (if c = .negated then .negated else .undetermined) := by
  rcases h with rfl | rfl | rfl <;> cases c <;> exact ⟨rfl,rfl⟩

@[legal_model] def serviceAreas : LegalModel (List Constitution.LocalOrgans.Unit) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 18 "2" "乡、民族乡、镇"
     methods := [.literal]
     conclusion := "三类区划均在任职限制范围内。"
     scopeNote := "只识别区划类别，人大身份另核。" }, [.township, .ethnicTownship, .town]⟩

@[legal_model] def serviceAreaWords : LegalModel.EnumerationMapping serviceAreas :=
  { entries := [("乡", [.township]), ("民族乡", [.ethnicTownship]), ("镇", [.town])] }

@[legal_model] def incompatibleOffices : LegalModel (List ChairOffice) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 18 "2" "人民代表大会主席、副主席"
     methods := [.literal]
     conclusion := "兼职限制同时及于正副职。"
     scopeNote := "限乡、民族乡、镇的人大。" }, [.chair, .vice]⟩

@[legal_model] def incompatibilityWords : LegalModel.EnumerationMapping incompatibleOffices :=
  { entries := [("主席", [.chair]), ("副主席", [.vice])] }

@[legal_model] def resignationTargets : LegalModel (List ChairOffice) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 18 "2" "辞去主席、副主席的职务"
     methods := [.literal]
     conclusion := "辞去的是本人所任的主席或副主席职务。"
     scopeNote := "辞去行政机关职务不能作为辞去人大职务的记录。" }, [.chair, .vice]⟩

@[legal_model] def resignationWords : LegalModel.EnumerationMapping resignationTargets :=
  { entries := [("主席", [.chair]), ("副主席", [.vice])] }

/-- 按当事人的实任职务查询向本级人大辞职的记录，首项为义务，次项为仍待履行。 -/
@[legal_model] def resignation :
    LegalModel (Option Constitution.LocalOrgans.Unit → Option ChairOffice → FactStatus →
      (ChairOffice → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 18 "2"
       "乡、民族乡、镇的人民代表大会主席、副主席不得担任国家行政机关的职务；如果担任国家行政机关的职务，必须向本级人民代表大会辞去主席、副主席的职务。"
     methods := [.literal]
     conclusion := "兼任即触发向本级人大辞去相应职务的义务，事后履行不抹去原触发事实。"
     scopeNote := "仅查本款义务及尚未履行状态，不推断自动去职或辞职获接受。"
     supporting := [⟨serviceAreas.reading.source, .relatedProvision, "本款禁止兼任的区划。"⟩,
       ⟨incompatibleOffices.reading.source, .relatedProvision, "核对实际担任的职务。"⟩,
       ⟨resignationTargets.reading.source, .relatedProvision, "按职务查辞职记录。"⟩]
     externalFacts := ["区划、当时实任职务、是否同时任国家行政机关职务、随后向本级人大辞职的分职务记录。"] },
   fun area office admin resigned =>
     match office with
     | none => (.undetermined, .undetermined)
     | some o =>
       if (area.any fun a => serviceAreas.expected.contains a) && incompatibleOffices.expected.contains o
       then (admin, admin.and (if resignationTargets.expected.contains o then (resigned o).not
                              else .undetermined))
       else (.undetermined, .undetermined)⟩

theorem township_resignation_pending (a : Constitution.LocalOrgans.Unit) (o : ChairOffice)
    (x : FactStatus) (r : ChairOffice → FactStatus) :
    resignation.expected (some a) (some o) x r =
      if a = .township ∨ a = .ethnicTownship ∨ a = .town then
        (x, if x = .negated ∨ r o = .established then .negated
            else if x = .established ∧ r o = .negated then .established else .undetermined)
      else (.undetermined, .undetermined) := by
  have h : x.and (r o).not = (if x = .negated ∨ r o = .established then .negated
      else if x = .established ∧ r o = .negated then .established else .undetermined) := by
    cases x <;> cases r o <;> decide
  rw [← h]
  cases a <;> cases o <;> rfl

theorem township_resignation_missing (a : Option Constitution.LocalOrgans.Unit) (o : Option ChairOffice)
    (x : FactStatus) (r : ChairOffice → FactStatus) :
    resignation.expected none o x r = (.undetermined, .undetermined) ∧
    resignation.expected a none x r = (.undetermined, .undetermined) := by
  cases o <;> exact ⟨rfl,rfl⟩

example :
    electionReview.expected .established .established
      ⟨.established, .established, .established, .negated⟩ = (.established, .negated) ∧
    removalReview.expected .established .established .established
      ⟨.established, .established, .undetermined, .undetermined⟩ = (.established, .undetermined) ∧
    chairPlan.expected (some .ethnicTownship) .established (some 2) = .established ∧
    chairElection.expected (some .town) (some .vice) .established .negated = .negated ∧
    resignation.expected (some .township) (some .chair) .established
      (fun o => if o = .chair then .established else .negated) =
      (.established, .negated) := by decide

-- 依条款顺序同时锁定各主引与辅引，防止条号改动后计算仍能通过。
example :
    let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [(pos electionReview.reading.source, electionReview.reading.supporting.map (fun x => pos x.source)),
     (pos electingAreas.reading.source, electingAreas.reading.supporting.map (fun x => pos x.source)),
     (pos electedOffices.reading.source, electedOffices.reading.supporting.map (fun x => pos x.source)),
     (pos removalReview.reading.source, removalReview.reading.supporting.map (fun x => pos x.source)),
     (pos convening.reading.source, convening.reading.supporting.map (fun x => pos x.source)),
     (pos preparatory.reading.source, preparatory.reading.supporting.map (fun x => pos x.source)),
     (pos plenaryChair.reading.source, plenaryChair.reading.supporting.map (fun x => pos x.source)),
     (pos chairElection.reading.source, chairElection.reading.supporting.map (fun x => pos x.source)),
     (pos planAreas.reading.source, planAreas.reading.supporting.map (fun x => pos x.source)),
     (pos chairPlan.reading.source, chairPlan.reading.supporting.map (fun x => pos x.source)),
     (pos serviceAreas.reading.source, serviceAreas.reading.supporting.map (fun x => pos x.source)),
     (pos incompatibleOffices.reading.source, incompatibleOffices.reading.supporting.map (fun x => pos x.source)),
     (pos resignationTargets.reading.source, resignationTargets.reading.supporting.map (fun x => pos x.source)),
     (pos resignation.reading.source, resignation.reading.supporting.map (fun x => pos x.source))] =
      [((11, "1.6"), [(11, "1")]),
       ((12, "1"), []),
       ((12, "1.6"), [(12, "1")]),
       ((13, "1"), [(13, "1")]),
       ((15, "1"), []),
       ((17, "2"), [(17, "1")]),
       ((17, "3"), []),
       ((18, "1"), [(12, "1"), (12, "1.6")]),
       ((18, "1"), []),
       ((18, "1"), [(18, "1")]),
       ((18, "2"), []),
       ((18, "2"), []),
       ((18, "2"), []),
       ((18, "2"), [(18, "2"), (18, "2"), (18, "2")])] := by rfl

end CnLaw.Semantics.LocalOrganization.SessionOfficers
