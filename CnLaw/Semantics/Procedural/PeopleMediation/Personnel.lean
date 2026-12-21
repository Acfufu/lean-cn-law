import CnLaw.Semantics.Procedural.PeopleMediation.Organization

/-!
# 《中华人民共和国人民调解法》委员、调解员与个案参与
2010-08-28 通过并公布，2011-01-01 施行。第8、9、13–15、19、24条选段。
https://www.audit.gov.cn/n7/n34/n58/c109685/content.html

先核委员人数、推选和单届任期，再核个人身份、条件和个案人选，最后区分双方义务。
同一案件同一时点逐项核实。缺证或相互冲突的同一事实输入未定。
-/
namespace CnLaw.Semantics.PeopleMediation.Personnel
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (villageCommitteeType residentCommitteeType)

@[legal_auxiliary "三值析取的肯定条件"]
private theorem or_yes (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 分别核对全体委员人数和主任人数。两者都已核定时先检查子集计数。 -/
@[legal_model] def headcount : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 8 "2"
        "人民调解委员会由委员三至九人组成，设主任一人，"
     methods := [.literal]
     conclusion := "三至九含两端，主任一人计入委员总数。"
     assumptions := ["主任数超过委员总数时，两项统计不相容，退回核实。"]
     scopeNote := "只核人数与主任，不核副主任设置及成员代表性。"
     externalFacts := ["同一委员会的委员总数和其中主任人数。"] },
   fun total chairs => match total, chairs with
   | some n, some c =>
     if c > n then .undetermined else .ofBool (decide (3 ≤ n ∧ n ≤ 9 ∧ c = 1))
   | some n, none => if n < 3 ∨ n > 9 then .negated else .undetermined
   | none, some c => if c = 1 then .undetermined else .negated
   | none, none => .undetermined⟩

theorem count_iff (n c : Nat) :
    headcount.expected (some n) (some c) = .established ↔
      2 < n ∧ n < 10 ∧ c = 1 := by
  simp only [headcount]
  split
  · simp; omega
  · by_cases h : 3 ≤ n ∧ n ≤ 9 ∧ c = 1
    · simp [h, FactStatus.ofBool]; omega
    · rw [decide_eq_false h]; simp [FactStatus.ofBool]; omega

example : [2, 3, 4, 8, 9, 10].map (fun n => headcount.expected (some n) (some 1)) =
    [.negated, .established, .established, .established, .established, .negated] := by decide

theorem count_conflict (n c : Nat) :
    headcount.expected (some n) (some c) = .undetermined ↔ n < c := by
  by_cases h : n < c
  · simp [headcount, h]
  · simp only [headcount, ite_eq_right h]
    cases decide (3 ≤ n ∧ n ≤ 9 ∧ c = 1) <;> simp [FactStatus.ofBool, h]

theorem incomplete_count (n c : Nat) :
    headcount.expected (some n) none = (if 2 < n ∧ n < 10 then .undetermined else .negated) ∧
    headcount.expected none (some c) = (if c ≠ 1 then .negated else .undetermined) ∧
    headcount.expected none none = .undetermined := by
  simp only [headcount]
  constructor
  · split <;> split <;> first | rfl | omega
  · by_cases h : c = 1 <;> simp [h]

/-- 按设立方区分村、居和企业事业单位的委员会。 -/
@[legal_model, legal_non_action] inductive Sponsor where
  | village | residential | workplace
  deriving DecidableEq, Repr

/-- 依次为村民会议、村民代表会议、居民会议、职工大会、职工代表大会、工会组织。 -/
@[legal_model, legal_non_action] inductive Elector where
  | villagers | villageDelegates | residents | staff | staffDelegates | union
  deriving DecidableEq, Repr

@[legal_model] def routes : LegalModel (List (Sponsor × Elector)) :=
  ⟨{ source := mediationFamily.source .enacted2010 9 "1"
        "村民委员会、居民委员会的人民调解委员会委员由村民会议或者村民代表会议、居民会议推选产生；企业事业单位设立的人民调解委员会委员由职工大会、职工代表大会或者工会组织推选产生。"
     methods := [.literal, .systematic]
     conclusion := "按村、居各自会议对应理解前半句。职工两类会议与工会组织是企业事业单位的替代途径。"
     scopeNote := "仅核本款明列配对，其他组织参照设立另核。" },
   [(.village, .villagers), (.village, .villageDelegates), (.residential, .residents),
    (.workplace, .staff), (.workplace, .staffDelegates), (.workplace, .union)]⟩

@[legal_model] def routeTerms : LegalModel.EnumerationMapping routes where
  entries := [("村民会议", [(.village, .villagers)]),
              ("村民代表会议", [(.village, .villageDelegates)]),
              ("居民会议", [(.residential, .residents)]),
              ("职工大会", [(.workplace, .staff)]),
              ("职工代表大会", [(.workplace, .staffDelegates)]),
              ("工会组织", [(.workplace, .union)])]

/-- 从配对表取设立方。村民委员会与村民会议分属不同角色。 -/
@[legal_model] def sponsors : LegalModel (List Sponsor) :=
  ⟨{ routes.reading with conclusion := "取各组推选途径对应的设立方。" },
   (routes.expected.map Prod.fst).eraseDups⟩

@[legal_model] def sponsorTerms : LegalModel.EnumerationMapping sponsors where
  entries := [("村民委员会", [.village]), ("居民委员会", [.residential]), ("企业事业单位", [.workplace])]

@[legal_model, legal_organization_use] def sponsorRefs : OrganizationReferences sponsorTerms :=
  ⟨fun
    | .village => some (.organizationType villageCommitteeType)
    | .residential => some (.organizationType residentCommitteeType)
    | .workplace => none⟩

example : sponsorRefs.referent .village = some (.organizationType villageCommitteeType) ∧
    sponsorRefs.referent .residential = some (.organizationType residentCommitteeType) := by decide

/-- 未核定或不属本款的设立方或推选方用 none。 -/
@[legal_model] def election : LegalModel (Option Sponsor → Option Elector → FactStatus) :=
  ⟨{ routes.reading with
     conclusion := "核实双方身份后按配对表核推选主体，不能跨组替代。"
     externalFacts := ["设立方及实际推选者所属类别。"] },
   fun s e => match s, e with
   | some a, some b => .ofBool (decide ((a,b) ∈ routes.expected))
   | _, _ => .undetermined⟩

theorem election_iff (s : Sponsor) (e : Elector) :
    election.expected (some s) (some e) = .established ↔
      (s = .village ∧ (e = .villagers ∨ e = .villageDelegates)) ∨
      (s = .residential ∧ e = .residents) ∨
      (s = .workplace ∧ (e = .staff ∨ e = .staffDelegates ∨ e = .union)) := by
  cases s <;> cases e <;> decide

theorem election_unknown (s : Option Sponsor) (e : Option Elector) :
    election.expected s e = .undetermined ↔ s = none ∨ e = none := by
  cases s with
  | none => simp [election]
  | some a =>
    cases e with
    | none => simp [election]
    | some b => cases a <;> cases b <;> decide

example : election.expected (some .residential) (some .villageDelegates) = .negated ∧
    election.expected (some .workplace) (some .union) = .established := by decide

/-- 核对拟定的单届年数，连任时仍按本届计算。 -/
@[legal_model] def mandate : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 9 "2"
        "人民调解委员会委员每届任期三年，可以连选连任。"
     methods := [.literal]
     conclusion := "连任不合并届次，每一届均为三年。"
     scopeNote := "只核单届设置，不算届满日，也不推定实际连任。"
     externalFacts := ["拟定单届任期的整年数。"] },
   fun years => match years with
   | some n => .ofBool (decide (n = 3))
   | none => .undetermined⟩

theorem term_exact (years : Option Nat) :
    (mandate.expected years = .established ↔ years = some 3) ∧
    (mandate.expected years = .undetermined ↔ years = none) := by
  cases years with
  | none => decide
  | some n => by_cases h : n = 3 <;> simp [mandate, h, FactStatus.ofBool]

/-- 同一委员会中的身份来源。是否符合个人条件另查。 -/
@[legal_model] structure Role where
  member : FactStatus
  hired : FactStatus

@[legal_model] def status : LegalModel (Role → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 13 "1"
        "人民调解员由人民调解委员会委员和人民调解委员会聘任的人员担任。"
     methods := [.literal]
     conclusion := "两类人员并列，对个人有任一身份即符合来源要求。"
     scopeNote := "不从个人资质或个案指定反推委员或聘任身份。"
     externalFacts := ["委员身份、该委员会聘任事实。"] },
   fun r => r.member.or r.hired⟩

theorem role_iff (r : Role) :
    (status.expected r = .established ↔ r.member = .established ∨ r.hired = .established) ∧
    (status.expected r = .negated ↔ r.member = .negated ∧ r.hired = .negated) :=
  ⟨or_yes .., FactStatus.or_eq_negated_iff ..⟩

/-- 第14条第一款的个人条件逐项取证。 -/
@[legal_model] structure Qualifications where
  adult : FactStatus
  citizen : FactStatus
  fairAndUpright : FactStatus
  dedicated : FactStatus
  education : FactStatus
  policy : FactStatus
  legalKnowledge : FactStatus

@[legal_model] def eligible : LegalModel (Role → Qualifications → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 14 "1"
        "人民调解员应当由公道正派、热心人民调解工作，并具有一定文化水平、政策水平和法律知识的成年公民担任。"
     supporting := [⟨status.reading.source, .relatedProvision, "先核任职来源。"⟩]
     methods := [.literal, .systematic]
     conclusion := "两类人员都须同时满足各项个人条件。"
     scopeNote := "核对担任条件，不推断聘任无效或免除行为责任。"
     externalFacts := ["成年、公民身份、品行、热心程度及三方面素养。不另设学历门槛。"] },
   fun r q => (status.expected r).and (q.adult.and (q.citizen.and (q.fairAndUpright.and
     (q.dedicated.and (q.education.and (q.policy.and q.legalKnowledge))))))⟩

theorem eligible_iff (r : Role) (q : Qualifications) :
    eligible.expected r q = .established ↔
      (r.member = .established ∨ r.hired = .established) ∧
      q.adult = .established ∧ q.citizen = .established ∧ q.fairAndUpright = .established ∧
      q.dedicated = .established ∧ q.education = .established ∧ q.policy = .established ∧
      q.legalKnowledge = .established := by
  simp only [eligible, FactStatus.and_eq_established_iff, (role_iff r).1]

theorem hired_knowledge (m k : FactStatus) :
    eligible.expected ⟨m, .established⟩
      ⟨.established, .established, .established, .established, .established, .established, k⟩ = k := by
  cases m <;> cases k <;> decide

/-- 仅核对一份完整人选名单的产生途径与身份。空名单表示确认无人，缺卷用 none。 -/
@[legal_model] def panel :
    LegalModel (FactStatus → FactStatus → FactStatus → Option (List Role) → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 19 "1"
        "人民调解委员会根据调解纠纷的需要，可以指定一名或者数名人民调解员进行调解，也可以由当事人选择一名或者数名人民调解员进行调解。"
     methods := [.literal, .systematic]
     supporting := [⟨status.reading.source, .relatedProvision, "逐人核对调解员来源。"⟩]
     conclusion := "依调解需要，整份名单可由委员会指定或当事人选择。至少一人，逐人核身份。"
     scopeNote := "仅核上述要件，不判断混合选任、个人素养或当事人是否同意调解。"
     externalFacts := ["调解需要、整份名单采用的选任方式（可核对拟议方案）、按人去重的名单及各人身份。"] },
   fun need designated chosen roster =>
     need.and ((designated.or chosen).and (match roster with
       | none => .undetermined
       | some [] => .negated
       | some (r :: rs) => (status.expected r).and (FactStatus.all (rs.map status.expected))))⟩

theorem panel_iff (n d c : FactStatus) (rs : List Role) :
    panel.expected n d c (some rs) = .established ↔
      n = .established ∧ (d = .established ∨ c = .established) ∧ rs ≠ [] ∧
      ∀ r ∈ rs, r.member = .established ∨ r.hired = .established := by
  cases rs <;> simp [panel, FactStatus.and_eq_established_iff, or_yes,
    FactStatus.all_eq_established_iff, status]

theorem roster_missing (n d c : FactStatus) :
    panel.expected n d c none = (if n = .negated ∨ (d = .negated ∧ c = .negated)
      then .negated else .undetermined) ∧ panel.expected n d c (some []) = .negated := by
  cases n <;> cases d <;> cases c <;> decide

example : panel.expected .established .negated .established
    (some [⟨.negated, .established⟩]) = .established ∧
    panel.expected .established .negated .established
    (some [⟨.negated, .established⟩, ⟨.negated, .undetermined⟩]) = .undetermined := by decide

/-- 调解员责任的待证要件。各值索引相应事实是否成立，不代表处理动作。 -/
@[legal_model, legal_non_action] inductive Ground where
  | partiality | insult | solicitedProperty | receivedProperty | otherImproperBenefit | disclosedPrivacy | disclosedTradeSecret
  deriving DecidableEq, Repr

@[legal_model] def bias : LegalModel (List Ground) :=
  ⟨{ source := mediationFamily.source .enacted2010 15 "1.1" "（一）偏袒一方当事人的；"
     methods := [.literal]
     conclusion := "偏袒一方单独成项。"
     scopeNote := "限第15条第一款第一项的事实范围。" },
   [.partiality]⟩

@[legal_model] def biasTerms : LegalModel.EnumerationMapping bias where
  entries := [("偏袒一方当事人", [.partiality])]

@[legal_model] def insult : LegalModel (List Ground) :=
  ⟨{ source := mediationFamily.source .enacted2010 15 "1.2" "（二）侮辱当事人的；"
     methods := [.literal]
     conclusion := "侮辱当事人单独成项。"
     scopeNote := "限第15条第一款第二项的事实范围。" },
   [.insult]⟩

@[legal_model] def insultTerms : LegalModel.EnumerationMapping insult where
  entries := [("侮辱当事人", [.insult])]

@[legal_model] def benefit : LegalModel (List Ground) :=
  ⟨{ source := mediationFamily.source .enacted2010 15 "1.3" "（三）索取、收受财物或者牟取其他不正当利益的；"
     methods := [.literal]
     conclusion := "索取与收受分别核定，其他不正当利益不限于财物。"
     scopeNote := "限第15条第一款第三项的事实范围。" },
   [.solicitedProperty, .receivedProperty, .otherImproperBenefit]⟩

@[legal_model] def benefitTerms : LegalModel.EnumerationMapping benefit where
  entries := [("索取", [.solicitedProperty]),
              ("收受财物", [.receivedProperty]),
              ("牟取其他不正当利益", [.otherImproperBenefit])]

@[legal_model] def disclosure : LegalModel (List Ground) :=
  ⟨{ source := mediationFamily.source .enacted2010 15 "1.4" "（四）泄露当事人的个人隐私、商业秘密的。"
     methods := [.literal]
     conclusion := "按泄露对象区分两项。"
     scopeNote := "限第15条第一款第四项的事实范围。" },
   [.disclosedPrivacy, .disclosedTradeSecret]⟩

@[legal_model] def disclosureTerms : LegalModel.EnumerationMapping disclosure where
  entries := [("个人隐私", [.disclosedPrivacy]),
              ("商业秘密", [.disclosedTradeSecret])]

@[legal_model] def listed : LegalModel ((Ground → FactStatus) → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 15 "1"
        "人民调解员在调解工作中有下列行为之一的，由其所在的人民调解委员会给予批评教育、责令改正，情节严重的，由推选或者聘任单位予以罢免或者解聘："
     supporting := [⟨bias.reading.source, .relatedProvision, "偏袒"⟩, ⟨insult.reading.source, .relatedProvision, "侮辱"⟩,
       ⟨benefit.reading.source, .relatedProvision, "财物或其他不正当利益"⟩,
       ⟨disclosure.reading.source, .relatedProvision, "泄露隐私或商业秘密"⟩]
     methods := [.literal]
     conclusion := "各项为选择关系，第三、四项内部也分别核实任一行为。"
     scopeNote := "单查行为，身份、工作关联与严重程度另核。"
     externalFacts := ["同一人各项行为是否发生。"] },
   fun f => (bias.expected ++ insult.expected ++ benefit.expected ++ disclosure.expected).foldr
     (fun g acc => (f g).or acc) .negated⟩

theorem conduct_iff (f : Ground → FactStatus) :
    listed.expected f = .established ↔
      f .partiality = .established ∨ f .insult = .established ∨ f .solicitedProperty = .established ∨
      f .receivedProperty = .established ∨ f .otherImproperBenefit = .established ∨
      f .disclosedPrivacy = .established ∨ f .disclosedTradeSecret = .established := by
  simp [listed, bias, insult, benefit, disclosure, or_yes]

/-- 前项核所在委员会批评教育、责令改正的触发条件，后项核推选或聘任单位
罢免或解聘的严重情节条件。不给出具体人事决定。 -/
@[legal_model] def response :
    LegalModel (Role → FactStatus → (Ground → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ listed.reading with
     methods := [.literal, .systematic]
     supporting := ⟨status.reading.source, .relatedProvision, "调解员身份。"⟩ :: listed.reading.supporting
     conclusion := "在调解工作中命中一项即触发委员会处理，严重时另触发推选或聘任单位处理。"
     scopeNote := "身份或工作范围未确立、行为全否却认定该行为情节严重时不评价。只核触发条件，不推定两类处理的执行次序。"
     externalFacts := ["身份、工作关联、行为及情节严重程度。"] },
   fun r work f serious =>
     if status.expected r = .established ∧ work = .established then
       if listed.expected f = .negated ∧ serious = .established then (.undetermined, .undetermined)
       else (listed.expected f, (listed.expected f).and serious)
     else (.undetermined, .undetermined)⟩

/-- 一般处理的触发条件不含严重程度。 -/
theorem mediation_committee_response_iff (r : Role) (w : FactStatus) (f : Ground → FactStatus) (s : FactStatus) :
    (response.expected r w f s).1 = .established ↔
      (r.member = .established ∨ r.hired = .established) ∧ w = .established ∧
      listed.expected f = .established := by
  simp only [response, (role_iff r).1]
  split <;> try split
  all_goals grind

/-- 在工作中有任一所列行为时，一般处理成立，人事处置条件随严重程度取三值。 -/
theorem mediation_response_on_conduct (r : Role) (f : Ground → FactStatus) (s : FactStatus)
    (hr : status.expected r = .established) (hf : listed.expected f = .established) :
    response.expected r .established f s = (.established, s) := by
  simp [response, hr, hf, FactStatus.established_and]

-- 受聘的非委员在工作中仅偏袒一方。若不严重时取消一般处理，首组结果就会变成（否，否）。
example :
    let check := response.expected ⟨.negated, .established⟩ .established
      (fun g => if g = .partiality then .established else .negated)
    check .negated = (.established, .negated) ∧
    check .undetermined = (.established, .undetermined) ∧
    check .established = (.established, .established) := by decide

theorem serious_iff (r : Role) (w : FactStatus) (f : Ground → FactStatus) (s : FactStatus) :
    (response.expected r w f s).2 = .established ↔
      (r.member = .established ∨ r.hired = .established) ∧ w = .established ∧
      listed.expected f = .established ∧ s = .established := by
  simp only [response, (role_iff r).1]
  split <;> try split
  all_goals simp only [FactStatus.and_eq_established_iff] <;> grind

theorem outside_work (r : Role) (w : FactStatus) (f : Ground → FactStatus) (s : FactStatus)
    (h : status.expected r ≠ .established ∨ w ≠ .established) :
    response.expected r w f s = (.undetermined, .undetermined) := by
  simp only [response]
  split <;> grind

theorem severity_conflict (r : Role) (f : Ground → FactStatus)
    (h : listed.expected f = .negated) :
    response.expected r .established f .established = (.undetermined, .undetermined) := by
  simp [response, h]

theorem severity_pending (r : Role) (f : Ground → FactStatus) (hr : status.expected r = .established)
    (hf : listed.expected f = .established) :
    response.expected r .established f .undetermined = (.established, .undetermined) := by
  simp [response, hr, hf, FactStatus.established_and]

/-- 当事人履行义务的核查维度。两项尊重义务的对象不同。 -/
@[legal_model, legal_non_action] inductive Duty where
  | truthfulness | order | respectMediator | respectOther
  deriving DecidableEq, Repr

@[legal_model] def truthful : LegalModel (List Duty) :=
  ⟨{ source := mediationFamily.source .enacted2010 24 "1.1" "（一）如实陈述纠纷事实；"
     methods := [.literal]
     conclusion := "只核纠纷事实的陈述。"
     scopeNote := "限第24条第一款第一项的事实范围。" },
   [.truthfulness]⟩

@[legal_model] def truthfulTerms : LegalModel.EnumerationMapping truthful where
  entries := [("如实陈述纠纷事实", [.truthfulness])]

@[legal_model] def orderly : LegalModel (List Duty) :=
  ⟨{ source := mediationFamily.source .enacted2010 24 "1.2" "（二）遵守调解现场秩序，尊重人民调解员；"
     methods := [.literal]
     conclusion := "同项中的现场秩序和对调解员的尊重分别核对。"
     scopeNote := "限第24条第一款第二项的事实范围。" },
   [.order, .respectMediator]⟩

@[legal_model] def orderlyTerms : LegalModel.EnumerationMapping orderly where
  entries := [("遵守调解现场秩序", [.order]),
              ("尊重人民调解员", [.respectMediator])]

@[legal_model] def respect : LegalModel (List Duty) :=
  ⟨{ source := mediationFamily.source .enacted2010 24 "1.3" "（三）尊重对方当事人行使权利。"
     methods := [.literal]
     conclusion := "核对是否尊重对方当事人行使权利。"
     scopeNote := "限第24条第一款第三项的事实范围。" },
   [.respectOther]⟩

@[legal_model] def respectTerms : LegalModel.EnumerationMapping respect where
  entries := [("尊重对方当事人行使权利", [.respectOther])]

/-- 第二项拆为现场秩序和尊重调解员，不能相互替代。 -/
@[legal_model] def duties :
    LegalModel (FactStatus → (Duty → FactStatus) → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 24 "1" "当事人在人民调解活动中履行下列义务："
     methods := [.literal]
     supporting := [⟨truthful.reading.source, .relatedProvision, "据实陈述。"⟩, ⟨orderly.reading.source, .relatedProvision, "两项均须履行。"⟩,
       ⟨respect.reading.source, .relatedProvision, "尊重对方行使权利。"⟩]
     conclusion := "当事人在调解活动中须履行全部义务。"
     scopeNote := "不推定违反义务导致协议无效或丧失调解权利。"
     externalFacts := ["是否为调解中的当事人、陈述、秩序及两项尊重义务的履行。"] },
   fun party evidence =>
     if party = .established then
       FactStatus.all ((truthful.expected ++ orderly.expected ++ respect.expected).map evidence)
     else .undetermined⟩

theorem duties_iff (p : FactStatus) (f : Duty → FactStatus) :
    duties.expected p f = .established ↔
      p = .established ∧ f .truthfulness = .established ∧ f .order = .established ∧
      f .respectMediator = .established ∧ f .respectOther = .established := by
  cases p <;> simp [duties, truthful, orderly, respect, FactStatus.all, FactStatus.and_eq_established_iff]

theorem mediation_duties_pending (p : FactStatus) (f : Duty → FactStatus) (hp : p ≠ .established) :
    duties.expected p f = .undetermined := by
  simp only [duties, ite_eq_right hp]

/-- 正面核查条款定位，防止计算未变但引文错挂到相邻条款。 -/
example :
    ([headcount.reading.source, routes.reading.source, mandate.reading.source,
      status.reading.source, eligible.reading.source, listed.reading.source, panel.reading.source,
      duties.reading.source].map fun s => (s.provision.article, s.provision.paragraph)) =
    [(8,"2"), (9,"1"), (9,"2"), (13,"1"), (14,"1"), (15,"1"), (19,"1"), (24,"1")] := by decide

example :
    ((listed.reading.supporting ++ duties.reading.supporting).map fun item =>
      (item.source.provision.article, item.source.provision.paragraph)) =
    [(15,"1.1"), (15,"1.2"), (15,"1.3"), (15,"1.4"), (24,"1.1"), (24,"1.2"), (24,"1.3")] := by decide

end CnLaw.Semantics.PeopleMediation.Personnel
