import CnLaw.Semantics.Constitutional.ForeignRelations.ForeignRelationsTasksRegimesGuarantees

/-!
# 《中华人民共和国对外关系法》第37、38条的保护对象与管辖界限

2023年6月28日通过，依第45条自2023年7月1日起施行。
第37条按国家措施组合核对明列保护目的，第38条区分权益、管理权限和行为规范。
海外、境内和权益性质均由外部认定，不作互补推定。
-/

namespace CnLaw.Semantics.Constitutional.ForeignRelations.ProtectionAndJurisdiction

open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitutional.ForeignRelationsTreaties.ForeignRelationsTasksRegimesGuarantees

@[legal_model, legal_non_action] inductive Interest where
  | citizenSafety | citizenRights | organizationSafety | organizationRights
  | stateThreat | stateInfringement
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Capacity where
  | system | mechanism | capability
  deriving DecidableEq, Repr

/-- 第38条第2款的权限范围。前六项分别表示可作出的决定类型。 -/
@[legal_model, legal_non_action] inductive Competence where
  | entryApproval | entryRefusal | stayApproval | stayRefusal
  | residenceApproval | residenceRefusal | organizationSupervision
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive ConductIssue where
  | observance | security | publicInterest | publicOrder
  deriving DecidableEq, Repr

@[legal_model] def overseas : LegalModel (List Interest) :=
  LegalModel.literal (.inEdition ⟨"cn_02_051", "2023-06-28"⟩ (.ordinary 37) "1"
    "国家依法采取必要措施，保护中国公民和组织在海外的安全和正当权益，保护国家的海外利益不受威胁和侵害。")
    "分列公民和组织的安全、正当权益及国家海外利益所受威胁、侵害。" "仅核对保护目的，不指定每一措施须覆盖全部对象。"
    [.citizenSafety, .citizenRights, .organizationSafety, .organizationRights, .stateThreat, .stateInfringement]

@[legal_model] def overseasTerms : LegalModel.EnumerationMapping overseas :=
  overseas.mapSingleExplicit
    "国家依法采取必要措施，保护中国公民和组织在海外的安全和正当权益，保护国家的海外利益不受威胁和侵害"
    [.citizenSafety, .citizenRights, .organizationSafety, .organizationRights, .stateThreat, .stateInfringement]

@[norm_projection] def overseasProjection :=
  overseasTerms.statement .duty "国家"
    (decode := overseasTerms.decodeWrapped "国家")
    (variants := [(fun _ => "只保护国家的海外利益", none)])
    (wrongActors := ["外国政府"])

@[legal_model] def capacity : LegalModel (List Capacity) :=
  LegalModel.literal (.inEdition ⟨"cn_02_051", "2023-06-28"⟩ (.ordinary 37) "2"
    "国家加强海外利益保护体系、工作机制和能力建设。")
    "保护体系、工作机制与能力建设分别核对。" "不以单次保护行动推定长期建设情况。"
    [.system, .mechanism, .capability]

@[legal_model] def capacityTerms : LegalModel.EnumerationMapping capacity :=
  capacity.mapEntries
    [("国家加强海外利益保护体系", [.system]),
     ("工作机制和能力建设", [.mechanism, .capability])]

@[norm_projection] def capacityProjection :=
  capacityTerms.statement .duty "国家"
    (decode := capacityTerms.decodeHeadTail "、" "国家")
    (variants := [(fun _ => "加强海外利益保护体系建设", none)])
    (wrongStatements := ["加强海外利益保护体系"])
    (wrongActors := ["外国政府"])

@[legal_model] def beneficiaries : LegalModel (List Art38ForeignSubject) :=
  LegalModel.literal (.inEdition ⟨"cn_02_051", "2023-06-28"⟩ (.ordinary 38) "1"
    "中华人民共和国依法保护在中国境内的外国人和外国组织的合法权利和利益。")
    "外国人和外国组织均在明列范围内。" "仍须核实境内联系及权利利益合法性。"
    art38ForeignSubjects.expected

@[legal_model] def beneficiariesTerms : LegalModel.EnumerationMapping beneficiaries :=
  beneficiaries.mapSingleExplicit
    "中华人民共和国依法保护在中国境内的外国人和外国组织的合法权利和利益"
    [.foreignIndividual, .foreignOrganization]

@[norm_projection] def beneficiariesProjection :=
  beneficiariesTerms.statement .duty "中华人民共和国"
    (decode := beneficiariesTerms.decodeWrapped "中华人民共和国")
    (variants := [(fun _ => "依法保护外国人的一切利益", none)])
    (wrongActors := ["外国政府"])

@[legal_model] def powers : LegalModel (List Competence) :=
  LegalModel.literal (.inEdition ⟨"cn_02_051", "2023-06-28"⟩ (.ordinary 38) "2"
    "国家有权准许或者拒绝外国人入境、停留居留，依法对外国组织在境内的活动进行管理。")
    "外国人三类事项各有准许和拒绝两种选项，外国组织按活动地划界。" "只描述权限，不判断行使权限的具体合法性。"
    [.entryApproval, .entryRefusal, .stayApproval, .stayRefusal, .residenceApproval, .residenceRefusal, .organizationSupervision]

@[legal_model] def powersTerms : LegalModel.EnumerationMapping powers :=
  powers.mapEntries
    [("国家有权准许或者拒绝外国人入境、停留居留", [.entryApproval, .entryRefusal, .stayApproval, .stayRefusal, .residenceApproval, .residenceRefusal]),
     ("依法对外国组织在境内的活动进行管理", [.organizationSupervision])]

@[norm_projection] def powersProjection :=
  powersTerms.statement .authority "国家"
    (decode := powersTerms.decodeHeadTail "，" "国家")
    (variants := [(fun _ => "应当拒绝外国人入境", none)])
    (wrongStatements := ["有权准许或者拒绝外国人入境、停留居留"])
    (wrongActors := ["外国政府"])

@[legal_model] def observance : LegalModel (List ConductIssue) :=
  LegalModel.literal (.inEdition ⟨"cn_02_051", "2023-06-28"⟩ (.ordinary 38) "3"
    "在中国境内的外国人和外国组织应当遵守中国法律，不得危害中国国家安全、损害社会公共利益、破坏社会公共秩序。")
    "境内两类主体均负守法义务。" "一般守法情况须另核。"
    [.observance]

@[legal_model] def observanceTerms : LegalModel.EnumerationMapping observance :=
  observance.mapSingleExplicit
    "在中国境内的外国人和外国组织应当遵守中国法律"
    [.observance]

@[norm_projection] def observanceProjection :=
  observanceTerms.statement .duty "在中国境内的外国人和外国组织"
    (decode := observanceTerms.decodeWrapped "在中国境内的外国人和外国组织")
    (paragraphRelations := [.duty, .prohibition])
    (recordSeparators := ["，"])
    (variants := [(fun _ => "可以不遵守中国法律", none)])
    (wrongActors := ["外国政府"])

@[legal_model] def prohibitions : LegalModel (List ConductIssue) :=
  LegalModel.literal (.inEdition ⟨"cn_02_051", "2023-06-28"⟩ (.ordinary 38) "3"
    "在中国境内的外国人和外国组织应当遵守中国法律，不得危害中国国家安全、损害社会公共利益、破坏社会公共秩序。")
    "三项禁止各自成立，任一触犯均须标出。" "承接同款前段主体，不推断处罚或权益消灭。"
    [.security, .publicInterest, .publicOrder]

@[legal_model] def prohibitionsTerms : LegalModel.EnumerationMapping prohibitions :=
  prohibitions.mapEntries
    [("不得危害中国国家安全", [.security]),
     ("损害社会公共利益", [.publicInterest]),
     ("破坏社会公共秩序", [.publicOrder])]

@[norm_projection] def prohibitionsProjection :=
  prohibitionsTerms.statement .prohibition "在中国境内的外国人和外国组织"
    (decode := prohibitionsTerms.decodeSplit "、")
    (paragraphRelations := [.duty, .prohibition])
    (recordSeparators := ["，"])
    (wrongStatements := ["不得危害中国国家安全"])
    (wrongActors := ["外国政府"])

/-! ## 第37条。每一目标可由不同措施覆盖，不能拼接两项措施的合法性和必要性。 -/

@[legal_model] structure Measure where
  lawful : FactStatus
  necessary : FactStatus
  protects : Interest → FactStatus

/-- 沿用单项措施判断，每次只查询指定的一个保护目标。 -/
@[legal_model] def supportFor (m : Measure) (i : Interest) : FactStatus :=
  let qualified := m.lawful.and m.necessary
  match i with
  | .stateThreat | .stateInfringement =>
    art37ProtectionPermitted ⟨.negated, m.protects i, qualified⟩
  | _ => art37ProtectionPermitted ⟨m.protects i, .negated, qualified⟩

/-- 未封闭的措施清单还可能有其他支持证据。只有确认清单穷尽才可据遗漏作否定。 -/
@[legal_model] structure Program where
  measures : List Measure
  exhaustive : FactStatus
  strengthened : Capacity → FactStatus

@[legal_model] def covered (p : Program) (i : Interest) : FactStatus :=
  let remainder : FactStatus :=
    if p.exhaustive = .established then .negated else .undetermined
  (FactStatus.any (p.measures.map (supportFor · i))).or remainder

@[legal_model] def protectionReview : LegalModel (Program → FactStatus) :=
  LegalModel.literal overseas.reading.source
    "按目标核对所列措施整体是否覆盖全部保护目的，同一措施须依法且必要。"
    "核对的是措施组合的覆盖面，不认定个案不作为或实际损害。"
    (fun p => FactStatus.all (overseas.expected.map (covered p)))
    (externalFacts := ["措施清单是否穷尽，各项措施的合法性、必要性与保护目的。"])

@[legal_model] def constructionReview : LegalModel (Program → FactStatus) :=
  LegalModel.literal capacity.reading.source
    "三方面建设须分别有依据，单项行动不替代制度建设。"
    "加强与否依外部评估，不设法外量化指标。"
    (fun p => FactStatus.all (capacity.expected.map p.strengthened))

theorem support_exact (m : Measure) (i : Interest) :
    supportFor m i = (m.lawful.and m.necessary).and (m.protects i) := by
  cases i <;> simp [supportFor, art37ProtectionPermitted, FactStatus.or_negated,
    FactStatus.negated_or]

theorem covered_iff (p : Program) (i : Interest) :
    (covered p i = .established ↔ ∃ m ∈ p.measures,
      m.lawful = .established ∧ m.necessary = .established ∧ m.protects i = .established) ∧
    (covered p i = .negated ↔ p.exhaustive = .established ∧ ∀ m ∈ p.measures,
      m.lawful = .negated ∨ m.necessary = .negated ∨ m.protects i = .negated) := by
  by_cases h : p.exhaustive = .established <;>
    simp [covered, h, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.any_eq_established_iff, FactStatus.any_eq_negated_iff, support_exact,
      FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

private theorem all_interests (i : Interest) : i ∈ overseas.expected := by cases i <;> decide

theorem portfolio_iff (p : Program) :
    (protectionReview.expected p = .established ↔ ∀ i, ∃ m ∈ p.measures,
      m.lawful = .established ∧ m.necessary = .established ∧ m.protects i = .established) ∧
    (protectionReview.expected p = .negated ↔ p.exhaustive = .established ∧
      ∃ i, ∀ m ∈ p.measures,
        m.lawful = .negated ∨ m.necessary = .negated ∨ m.protects i = .negated) := by
  change (FactStatus.all _ = .established ↔ _) ∧ (FactStatus.all _ = .negated ↔ _)
  rw [FactStatus.all_eq_established_iff, FactStatus.all_eq_negated_iff]
  constructor
  · constructor
    · exact fun h i => (covered_iff p i).1.mp (h _ (List.mem_map_of_mem (all_interests i)))
    · intro h x hx
      obtain ⟨i, _, rfl⟩ := List.mem_map.mp hx
      exact (covered_iff p i).1.mpr (h i)
  · constructor
    · rintro ⟨x, hx, hn⟩
      obtain ⟨i, _, rfl⟩ := List.mem_map.mp hx
      obtain ⟨he, hm⟩ := (covered_iff p i).2.mp hn
      exact ⟨he, i, hm⟩
    · rintro ⟨he, i, hm⟩
      exact ⟨_, List.mem_map_of_mem (all_interests i), (covered_iff p i).2.mpr ⟨he, hm⟩⟩

theorem construction_exact (p : Program) :
    constructionReview.expected p =
      (p.strengthened .system).and
        ((p.strengthened .mechanism).and (p.strengthened .capability)) := by
  simp [constructionReview, capacity, LegalModel.literal, FactStatus.all, FactStatus.and_established]

/-- 只要没有确认遗漏且仍有目标待核，整体就待核。反之亦然。 -/
theorem portfolio_pending_iff (p : Program) :
    protectionReview.expected p = .undetermined ↔
      (∀ i, covered p i ≠ .negated) ∧ ∃ i, covered p i = .undetermined := by
  change FactStatus.all (overseas.expected.map (covered p)) = .undetermined ↔ _
  rw [FactStatus.all_eq_undetermined_iff]
  simp [all_interests]

/-- 未穷尽时，全覆盖以外的结果只能是待定。 -/
theorem open_program_pending (p : Program) (ho : p.exhaustive ≠ .established)
    (hi : ∃ i, covered p i ≠ .established) :
    protectionReview.expected p = .undetermined := by
  obtain ⟨i, h⟩ := hi
  cases e : protectionReview.expected p with
  | established => exact (h ((covered_iff p i).1.mpr ((portfolio_iff p).1.mp e i))).elim
  | negated => exact (ho ((portfolio_iff p).2.mp e).1).elim
  | undetermined => rfl

/-! ## 第38条。保护、管理、守法分别回答，不因违反禁止而推定丧失其他合法权益。 -/

@[legal_model] def rightsReview : LegalModel (Art38Facts → FactStatus) :=
  LegalModel.literal beneficiaries.reading.source
    "境内主体的合法权益受依法保护，守法情况不另作前提。"
    "按所涉具体权益判断，不推定有入境权。"
    (fun f => if f.subject ∈ beneficiaries.expected then
      (art38Evaluate f).para1LawfulRightsProtected else .negated)

@[legal_model] def jurisdiction : LegalModel (Art38Facts → Competence → FactStatus) :=
  LegalModel.literal powers.reading.source
    "逐项判断法定权限范围，准许和拒绝均为备选决定。"
    "不要求申请人已经入境。组织仅核其活动在境内与否。"
    (fun f k => if k ∈ powers.expected then
      match k with
      | .organizationSupervision => (art38Evaluate f).para2DomesticOrgManagementApplies
      | _ => (art38Evaluate f).para2EntryStayAuthorityApplies
      else .negated)

@[legal_model] def adverse (f : Art38Facts) : ConductIssue → FactStatus
  | .observance => f.compliesChineseLaw.not
  | .security => f.endangersNationalSecurity
  | .publicInterest => f.harmsPublicInterest
  | .publicOrder => f.disruptsPublicOrder

/-- 先区分主体是否受约束，再区分可确认的违反与履行。适用状态为否时，其余两项均否。 -/
@[legal_model] structure ConductReview where
  applicable : FactStatus
  breach : FactStatus
  compliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def conduct : LegalModel (Art38Facts → ConductReview) :=
  LegalModel.literal observance.reading.source
    "境内两类主体须守法并遵守三项禁止，任一确认违反足以否定本款整体遵守。"
    "境外排除本款适用，不据此肯定守法。不判断其他法源的适用或责任。"
    (fun f =>
      let issues := observance.expected ++ prohibitions.expected
      let violation := FactStatus.any (issues.map (adverse f))
      ⟨f.inChinaTerritory, f.inChinaTerritory.and violation,
        (art38Evaluate f).para3DomesticComplianceMet⟩)

theorem rights_exact (f : Art38Facts) :
    rightsReview.expected f = f.inChinaTerritory.and f.rightsAreLawful := by
  cases f with
  | mk s _ _ _ _ _ _ _ => cases s <;> rfl

theorem jurisdiction_exact (f : Art38Facts) (k : Competence) :
    jurisdiction.expected f k =
      if k = .organizationSupervision then
        if f.subject = .foreignOrganization then f.activityInChinaTerritory else .negated
      else if f.subject = .foreignIndividual then .established else .negated := by
  cases f with
  | mk s _ _ _ _ _ _ _ => cases s <;> cases k <;> rfl

/-- 第38条前两款可同时适用，境内主体与境内活动须独立查明。 -/
theorem protection_and_supervision_iff (f : Art38Facts) :
    (rightsReview.expected f = .established ∧
      jurisdiction.expected f .organizationSupervision = .established) ↔
    f.inChinaTerritory = .established ∧ f.rightsAreLawful = .established ∧
      f.subject = .foreignOrganization ∧ f.activityInChinaTerritory = .established := by
  rw [rights_exact, jurisdiction_exact, FactStatus.and_eq_established_iff]
  by_cases h : f.subject = .foreignOrganization <;> simp [h, and_assoc]

theorem breach_iff (f : Art38Facts) :
    ((conduct.expected f).breach = .established ↔ f.inChinaTerritory = .established ∧
      (f.compliesChineseLaw = .negated ∨ f.endangersNationalSecurity = .established ∨
        f.harmsPublicInterest = .established ∨ f.disruptsPublicOrder = .established)) ∧
    ((conduct.expected f).breach = .negated ↔ f.inChinaTerritory = .negated ∨
      (f.compliesChineseLaw = .established ∧ f.endangersNationalSecurity = .negated ∧
        f.harmsPublicInterest = .negated ∧ f.disruptsPublicOrder = .negated)) := by
  simp [conduct, LegalModel.literal, observance, prohibitions, adverse, FactStatus.any,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

theorem conduct_exact (f : Art38Facts) :
    (conduct.expected f).applicable = f.inChinaTerritory ∧
    (conduct.expected f).compliant =
      f.inChinaTerritory.and (FactStatus.any
        [f.compliesChineseLaw.not, f.endangersNationalSecurity,
          f.harmsPublicInterest, f.disruptsPublicOrder]).not := by
  refine ⟨rfl, ?_⟩
  change (art38Evaluate f).para3DomesticComplianceMet = _
  simp only [art38Evaluate, FactStatus.all, FactStatus.any]
  generalize f.compliesChineseLaw = c
  generalize f.endangersNationalSecurity = s
  generalize f.harmsPublicInterest = i
  generalize f.disruptsPublicOrder = o
  cases c <;> cases s <;> cases i <;> cases o <;> rfl

/-- 即使已确认损害公共利益，合法权益保护仍可成立，且组织境外活动不随主体位置纳入。 -/
theorem protection_with_breach (f : Art38Facts)
    (ht : f.inChinaTerritory = .established) (hr : f.rightsAreLawful = .established)
    (hi : f.harmsPublicInterest = .established) (ha : f.activityInChinaTerritory = .negated) :
    rightsReview.expected f = .established ∧ (conduct.expected f).breach = .established ∧
    jurisdiction.expected f .organizationSupervision = .negated := by
  rw [rights_exact, jurisdiction_exact, (breach_iff f).1]
  simp [ht, hr, hi, ha, FactStatus.and]

/-- 境内联系待核时，已查明的禁止行为也不直接产生本款下的肯定结论。 -/
theorem pending_location (f : Art38Facts) (ht : f.inChinaTerritory = .undetermined)
    (hs : f.endangersNationalSecurity = .established) :
    (conduct.expected f).breach = .undetermined ∧
    (conduct.expected f).compliant = .negated := by
  have h : (conduct.expected f).breach = .undetermined := by
    rw [FactStatus.eq_undetermined_iff_not_established_and_not_negated]
    simp [ne_eq, (breach_iff f).1, (breach_iff f).2, ht, hs]
  refine ⟨h, ?_⟩
  change (art38Evaluate f).para3DomesticComplianceMet = .negated
  simp [art38Evaluate, FactStatus.all_eq_negated_iff, hs, FactStatus.not]

/-! ## 区分相近情形的回归 -/

-- 两项措施分担保护目标，尚有建设环节待核。
example :
    let a : Measure := ⟨.established, .established, fun i => match i with
      | .stateThreat | .stateInfringement => .negated
      | _ => .established⟩
    let b : Measure := ⟨.established, .established, fun i => (a.protects i).not⟩
    let p : Program := ⟨[a, b], .established,
      fun x => if x = .mechanism then .undetermined else .established⟩
    protectionReview.expected p = .established ∧
    protectionReview.expected { p with measures := [a] } = .negated ∧
    constructionReview.expected p = .undetermined := by decide

-- 两项措施均涉及全部对象，但合法性和必要性仅分属不同措施。
example :
    let a : Measure := ⟨.established, .negated, fun _ => .established⟩
    let b : Measure := ⟨.negated, .established, fun _ => .established⟩
    let p : Program := ⟨[a, b], .established, fun _ => .established⟩
    protectionReview.expected p = .negated ∧
    constructionReview.expected p = .established ∧
    protectionReview.expected { p with exhaustive := .undetermined } = .undetermined ∧
    protectionReview.expected { p with measures := [{ a with necessary := .undetermined }] }
      = .undetermined := by decide

-- 境外申请人仍属入境决定对象，两种选项均在权限内，境内行为义务未触发。
example :
    let f : Art38Facts := ⟨.foreignIndividual, .negated, .negated, .established,
      .undetermined, .undetermined, .undetermined, .undetermined⟩
    jurisdiction.expected f .entryApproval = .established ∧
    jurisdiction.expected f .entryRefusal = .established ∧
    conduct.expected f = ⟨.negated, .negated, .negated⟩ := by decide

-- 外国组织在境内开展活动，主体所在地未明。确认主体在境内后另核守法和三项禁止。
example :
    let f : Art38Facts := ⟨.foreignOrganization, .undetermined, .established, .established,
      .established, .negated, .negated, .undetermined⟩
    let g := { f with inChinaTerritory := FactStatus.established }
    jurisdiction.expected f .organizationSupervision = .established ∧
    jurisdiction.expected f .residenceApproval = .negated ∧
    rightsReview.expected f = .undetermined ∧
    rightsReview.expected g = .established ∧
    jurisdiction.expected g .organizationSupervision = .established ∧
    jurisdiction.expected { g with activityInChinaTerritory := .undetermined }
      .organizationSupervision = .undetermined ∧
    conduct.expected g = ⟨.established, .undetermined, .undetermined⟩ ∧
    conduct.expected { g with disruptsPublicOrder := .negated } =
      ⟨.established, .negated, .established⟩ ∧
    conduct.expected { g with compliesChineseLaw := .negated } =
      ⟨.established, .established, .negated⟩ := by decide

end CnLaw.Semantics.Constitutional.ForeignRelations.ProtectionAndJurisdiction
