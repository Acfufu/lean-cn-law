import CnLaw.Semantics.Administrative.MaritimeTraffic.Common

/-!
# 海上交通安全法第75、76条　救助中的自身安全与退出搜救

2021-04-29 修订，2021-09-01 施行。
https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=bc74b6becf1848cd9688fe144a96576f

一次审查同一行动、同一主体及同一时点，退出按行为前的参救身份判断。
海域、期间、特别法与条约适用先行审查。第68条的中心身份、第117条的船舶和海上设施范围外核。
下列文字条件与军队转致分别输出。军队参救或未排除转致时，普通条件不作最终适用结论。
-/

namespace CnLaw.Semantics.MaritimeTraffic.RescueWithdrawal

open CnLaw CnLaw.Organization FactStatus
open CnLaw.Semantics.Administrative.MaritimeTrafficSafetyDisjoint

/-- 按被审查的角色取证。人员不因在船上即以船舶身份受审。 -/
@[legal_model, legal_non_action] inductive Subject where
  | vessel | facility | aircraft | person
  deriving DecidableEq, Repr

@[legal_model] def carriers : LegalModel (List Subject) :=
  LegalModel.literal
    (.inEdition ⟨"cn_04_005", "2021-04-29"⟩ (.ordinary 75) "1"
      "船舶、海上设施、航空器收到求救信号或者发现有人遭遇生命危险的，在不严重危及自身安全的情况下，应当尽力救助遇险人员。")
    "收信或发现生命危险的主体限三类载体。" "不要求先受调度。" [.vessel, .facility, .aircraft]

@[legal_model] def carrierMap : LegalModel.EnumerationMapping carriers :=
  carriers.mapAtoms [("船舶", .vessel), ("海上设施", .facility), ("航空器", .aircraft)]

@[norm_projection] def carrierProjection : LegalModel.EnumerationProjection carriers :=
  carrierMap.subject .duty "尽力救助遇险人员"
    (decode := carrierMap.decodeSplit "、")
    (prerequisites := ["收到求救信号或者发现有人遭遇生命危险"])
    (exceptions := ["不严重危及自身安全"])

@[legal_model] def reporters : LegalModel (List Subject) :=
  LegalModel.literal
    (.inEdition ⟨"cn_04_005", "2021-04-29"⟩ (.ordinary 76) "1"
      "参加搜救的船舶、海上设施、航空器及人员应当服从现场指挥，及时报告搜救动态和搜救结果。")
    "服从指挥和报告的主体包括人员。" "分别判断参救身份。" [.vessel, .facility, .aircraft, .person]

@[legal_model] def reporterMap : LegalModel.EnumerationMapping reporters :=
  reporters.mapEntries [("船舶", [.vessel]), ("海上设施", [.facility]), ("航空器及人员", [.aircraft, .person])]

@[norm_projection] def reporterProjection : LegalModel.EnumerationProjection reporters :=
  reporterMap.subject .duty "服从现场指挥，及时报告搜救动态和搜救结果"
    (decode := reporterMap.decodeStrippedSplit "、" "参加搜救的")
    (prerequisites := ["参加搜救"])

@[legal_model] def departing : LegalModel (List Subject) :=
  LegalModel.literal
    (.inEdition ⟨"cn_04_005", "2021-04-29"⟩ (.ordinary 76) "2"
      "未经海上搜救中心同意，参加搜救的船舶、海上设施、航空器及人员不得擅自退出搜救行动。")
    "禁令涵盖三类载体和人员。" "逐一核对本次退出。" [.vessel, .facility, .aircraft, .person]

@[legal_model] def departingMap : LegalModel.EnumerationMapping departing :=
  departing.mapEntries [("船舶", [.vessel]), ("海上设施", [.facility]), ("航空器及人员", [.aircraft, .person])]

@[norm_projection] def departingProjection : LegalModel.EnumerationProjection departing :=
  departingMap.subject .prohibition "擅自退出搜救行动"
    (decode := departingMap.decodeStrippedSplit "、" "参加搜救的")
    (prerequisites := ["未经海上搜救中心同意"])

/-- 规范中的条件、义务与转致条款，区分规范位置及其限定语。 -/
@[legal_model, legal_non_action] inductive Element where
  | signal | lifeDanger | safety | effort
  | receipt | immediateCheck | timelyOrganization | coordination | direction | designation
  | participation | obedience | progress | outcome
  | noConsent | ban | militaryService | referral
  deriving DecidableEq, Repr

@[legal_model] def rescueRule : LegalModel (List Element) :=
  carriers.reading.source.literalModel
    "收信和发现择一，另须符合安全条件。" "尽力程度外核。" [.signal, .lifeDanger, .safety, .effort]

@[legal_model] def rescueMap : LegalModel.EnumerationMapping rescueRule :=
  rescueRule.mapAtoms [("收到求救信号", .signal), ("或者发现有人遭遇生命危险的", .lifeDanger),
    ("在不严重危及自身安全的情况下", .safety), ("应当尽力救助遇险人员", .effort)]

@[norm_projection] def rescueProjection : LegalModel.EnumerationProjection rescueRule :=
  rescueMap.statement .duty "船舶、海上设施、航空器"
    (wrongActors := ["船舶、海上设施"])
    (variants := [(fun t => t.replace "尽力" "", none)])
    (decode := fun t => rescueMap.decodeChain
      ["收到求救信号", "或者发现有人遭遇生命危险的", "在不严重危及自身安全的情况下"]
      ("收到求救信号或者发现有人遭遇生命危险的在不严重危及自身安全的情况下应当" ++ t))
    (prerequisites := ["收到求救信号或者发现有人遭遇生命危险"])
    (exceptions := ["不严重危及自身安全"])

@[legal_model] def centerRule : LegalModel (List Element) :=
  LegalModel.literal
    (.inEdition ⟨"cn_04_005", "2021-04-29"⟩ (.ordinary 76) "1"
      "海上搜救中心接到险情报告后，应当立即进行核实，及时组织、协调、指挥政府有关部门、专业搜救队伍、社会有关单位等各方力量参加搜救，并指定现场指挥。")
    "中心接报后立即核实，及时组织、协调、指挥并指定现场指挥。" "等各方力量是开放列举。"
    [.receipt, .immediateCheck, .timelyOrganization, .coordination, .direction, .designation]

@[legal_model] def centerMap : LegalModel.EnumerationMapping centerRule :=
  centerRule.mapAtoms [("海上搜救中心接到险情报告后", .receipt), ("应当立即进行核实", .immediateCheck),
    ("及时组织", .timelyOrganization), ("、协调", .coordination),
    ("、指挥政府有关部门、专业搜救队伍、社会有关单位等各方力量参加搜救", .direction),
    ("并指定现场指挥", .designation)]

@[norm_projection] def centerProjection : LegalModel.EnumerationProjection centerRule :=
  centerMap.statement .duty "海上搜救中心"
    (decode := fun t => do
      let [check, mobilize, designate] := t.splitOn "，" | none
      let first ← centerMap.decodeChain ["海上搜救中心接到险情报告后"]
        ("海上搜救中心接到险情报告后应当" ++ check)
      let middle ← centerMap.decodeChain ["及时组织", "、协调"]
        mobilize
      let last ← centerMap.decode designate
      return first ++ middle ++ last)
    (wrongActors := ["现场指挥"])
    (variants := [(fun t => t.replace "及时组织" "立即组织", none)])
    (prerequisites := ["接到险情报告"]) (proceduralTiming := some "立即")

@[legal_model] def memberRule : LegalModel (List Element) :=
  reporters.reading.source.literalModel
    "服从现场指挥并及时报告动态和结果。" "报告内容分列。" [.participation, .obedience, .progress, .outcome]

@[legal_model] def memberMap : LegalModel.EnumerationMapping memberRule :=
  memberRule.mapAtoms [("参加搜救的", .participation), ("应当服从现场指挥", .obedience),
    ("及时报告搜救动态", .progress), ("和搜救结果", .outcome)]

@[norm_projection] def memberProjection : LegalModel.EnumerationProjection memberRule :=
  memberMap.statement .duty "参加搜救的船舶、海上设施、航空器及人员"
    (variants := [(fun t => t.replace "和搜救结果" "", none)])
    (decode := fun t => do
      let [order, reports] := t.splitOn "，" | none
      let a ← memberMap.decodeChain ["参加搜救的"] ("参加搜救的应当" ++ order)
      let b ← memberMap.decodeChain ["及时报告搜救动态"] reports
      return a ++ b)
    (prerequisites := ["参加搜救"])

/-- 全行动的三种决定事项。 -/
@[legal_model, legal_non_action] inductive Decision where
  | suspension | resumption | termination
  deriving DecidableEq, Repr

@[legal_model] def reserved : LegalModel (List Decision) :=
  LegalModel.literal
    (.inEdition ⟨"cn_04_005", "2021-04-29"⟩ (.ordinary 76) "2"
      "搜救行动的中止、恢复、终止决定由海上搜救中心作出。")
    "三类决定均归中心。" "不判断是否具备中止等实体事由。" [.suspension, .resumption, .termination]

@[legal_model] def decisionMap : LegalModel.EnumerationMapping reserved :=
  reserved.mapAtoms [("搜救行动的中止", .suspension), ("恢复", .resumption),
    ("终止决定由海上搜救中心作出", .termination)]

@[norm_projection] def decisionProjection : LegalModel.EnumerationProjection reserved :=
  decisionMap.statement .authority "海上搜救中心"
    (wrongActors := ["现场指挥"])
    (variants := [(fun t => t.replace "恢复、" "", some false)])
    (decode := fun t => do
      let kinds ← t.dropPrefix? "作出"
      decisionMap.decodeSplit "、" "" "" (kinds.toString ++ "由海上搜救中心作出"))

@[legal_model] def exitRule : LegalModel (List Element) :=
  departing.reading.source.literalModel
    "未经中心同意不得擅退。" "须区分限制与实际退出。" [.noConsent, .participation, .ban]

@[legal_model] def exitMap : LegalModel.EnumerationMapping exitRule :=
  exitRule.mapAtoms [("未经海上搜救中心同意", .noConsent), ("参加搜救的", .participation),
    ("不得擅自退出搜救行动", .ban)]

@[norm_projection] def exitProjection : LegalModel.EnumerationProjection exitRule :=
  exitMap.statement .prohibition "参加搜救的船舶、海上设施、航空器及人员"
    (wrongActors := ["参加搜救的船舶、海上设施、航空器"])
    (variants := [(fun t => t.replace "擅自" "", none)])
    (decode := fun t => exitMap.decodeChain ["未经海上搜救中心同意", "参加搜救的"]
      ("未经海上搜救中心同意参加搜救的不得" ++ t))
    (prerequisites := ["未经海上搜救中心同意"])

@[legal_model] def specialRule : LegalModel (List Element) :=
  LegalModel.literal
    (.inEdition ⟨"cn_04_005", "2021-04-29"⟩ (.ordinary 76) "3"
      "军队参加海上搜救，依照有关法律、行政法规的规定执行。")
    "军队参救转依有关法律、行政法规。" "转致后的具体规范另核。" [.militaryService, .referral]

@[legal_model] def specialMap : LegalModel.EnumerationMapping specialRule :=
  specialRule.mapAtoms [("军队参加海上搜救", .militaryService), ("依照有关法律、行政法规的规定执行", .referral)]

@[norm_projection] def specialProjection : LegalModel.EnumerationProjection specialRule :=
  specialMap.statement .other "军队"
    (decode := fun t => specialMap.decodeChain ["军队参加海上搜救"] ("军队" ++ t))
    (prerequisites := ["参加海上搜救"])

/-! ## 逐项审查。缺口成立表示该项已到履行阶段且未按要求完成，不评价责任。 -/

@[legal_model] structure Case where
  identity : Subject → FactStatus
  signal : FactStatus
  lifeDangerSeen : FactStatus
  seriousRisk : FactStatus
  participating : FactStatus
  military : FactStatus
  /-- 评估时行动仍在进行。中止期间、终止时点或效果不清时留待核。 -/
  exitContext : FactStatus
  /-- 本次退出已获中心同意。申请、现场指挥知情或无答复记录均不足以确定。 -/
  consent : FactStatus

/-- N 的 exceptions 保留“不严重危及自身安全”。正面安全条件只取一次否定。 -/
@[legal_model] def effort : LegalModel (Case → FactStatus) :=
  rescueRule.reading.source.literalModel
    "三类载体任一有线索且不严重危及自身安全时应尽力。" "不附加附近、碰撞、中心接报或参救条件。"
    (fun c => fsAnd3 (FactStatus.any (carriers.expected.map c.identity))
      (c.signal.or c.lifeDangerSeen) c.seriousRisk.not)
    (externalFacts := ["法定主体、信号、发现生命危险、该救助是否严重危及自身安全"])

@[legal_model] def effortGap : LegalModel (Case → FactStatus → FactStatus) :=
  rescueRule.reading.source.literalModel
    "应尽力而未尽力才出现履行缺口。" "结果未成功不能推出未尽力。"
    (fun c exerted => (effort.expected c).and exerted.not)
    (externalFacts := ["就具体条件认定是否尽力"])

@[legal_model] def referral : LegalModel (Case → FactStatus) :=
  specialRule.reading.source.literalModel
    "该主体属军队且参救时转致。" "军队身份与载体类型分别查证。"
    (fun c => c.military.and c.participating)
    (externalFacts := ["军队身份及参加海上搜救事实"])

/-- 文字要件之外，普通路径仅在排除转致后给出确定肯定判断。 -/
@[legal_model] def participation : LegalModel (Case → FactStatus) :=
  memberRule.reading.source.literalModel
    "列明主体参加即触发指挥报告要求；可能受军队特别规范调整时留待审查。"
    "军队参救不推定豁免。一般规则的否定也不判断特别法。"
    (fun c => fsAnd3 (FactStatus.any (reporters.expected.map c.identity)) c.participating
      (if referral.expected c = negated then established else undetermined))
    (supporting := [⟨specialRule.reading.source, .relatedProvision, "第3款转致"⟩])
    (externalFacts := ["参救者身份、参救状态"])

@[legal_model] def restriction : LegalModel (Case → FactStatus) :=
  exitRule.reading.source.literalModel
    "在仍涉及退出该次搜救的场景，未经中心同意的列明参救者不得擅退。"
    "先核普通文字要件。退出情境仅用于划定本次行动范围，不推定中止即退出。"
    (fun c => fsAnd4 (FactStatus.any (departing.expected.map c.identity))
      c.participating c.exitContext c.consent.not)
    (externalFacts := ["主体、参救及行动状态、该主体本次退出的中心同意"])

@[legal_model] def unauthorized : LegalModel (Case → FactStatus → FactStatus → FactStatus) :=
  exitRule.reading.source.literalModel
    "退出限制、实际退出和擅自性均成立且排除军队转致时，普通路径命中擅退。"
    "不将临时避险等同退出。转致成立或未排除时保留特别规范审查，不推导处罚。"
    (fun c left unilateral => fsAnd4 (restriction.expected c) left unilateral
      (if referral.expected c = negated then established else undetermined))
    (supporting := [⟨specialRule.reading.source, .relatedProvision, "军队参救的规范适用须另审"⟩])
    (externalFacts := ["实际退出、擅自性，含危险对行为性质的影响"])

@[legal_model] def competence : LegalModel (Decision → (Decision → FactStatus) → FactStatus) :=
  reserved.reading.source.literalModel
    "逐项查明决定人是否为海上搜救中心。" "仅评价所查决定的权限。未查明决定人不得推定越权。"
    (fun d byCenter => (ofBool (decide (d ∈ reserved.expected))).and (byCenter d))
    (externalFacts := ["被审查决定的种类与作出主体"])

/-- 同一事项的完成时间外评。未到核查时点的缺失证据用 pending。 -/
@[legal_model, legal_non_action] inductive Timing where
  | immediate | timelyOnly | late | omitted | pending
  deriving DecidableEq, Repr

-- 第76条第1款只规定时效要求，未列举履行证据的取值。法定用语由 centerMap、
-- memberMap 投影。以下记录事实评价，同一种证据在不同要求下可以产生不同结论。
attribute [legal_auxiliary "外核已立即完成，同时满足及时标准的履行记录"] Timing.immediate
attribute [legal_auxiliary "已证及时且已证未立即完成，区别于立即性证据不足"] Timing.timelyOnly
attribute [legal_auxiliary "有完成记录且经外核已经迟延"] Timing.late
attribute [legal_auxiliary "已确认到期未履行，不含缺少记录"] Timing.omitted
attribute [legal_auxiliary "按所查时效标准尚不能认定履行情况"] Timing.pending

@[legal_model] structure Response where
  received : FactStatus
  verification : Timing
  organization : Timing
  coordination : Timing
  direction : Timing
  designated : FactStatus

@[legal_model] structure CenterGaps where
  dutiesTriggered : FactStatus
  verification : FactStatus
  organization : FactStatus
  coordination : FactStatus
  direction : FactStatus
  designation : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def centerGaps : LegalModel (Response → CenterGaps) :=
  centerRule.reading.source.literalModel
    "接报即须立即核实、及时组织协调指挥各方参救，并指定现场指挥。各项独立核对。"
    "立即强于及时。指定未附固定时限。没有核实完毕才能组织的前置条件。"
    (fun r =>
      let gap := fun (strict : Bool) (t : Timing) => r.received.and (match t with
        | .immediate => negated
        | .timelyOnly => ofBool strict
        | .late | .omitted => established
        | .pending => undetermined)
      ⟨r.received, gap true r.verification, gap false r.organization, gap false r.coordination,
        gap false r.direction, r.received.and r.designated.not⟩)
    (externalFacts := ["中心接报、各方力量范围、核实及动员各项完成与时效、指定事实"])

@[legal_model] structure FieldRecord where
  instruction : FactStatus
  obeyed : FactStatus
  progressDue : FactStatus
  progress : Timing
  outcomeDue : FactStatus
  outcome : Timing

@[legal_model] structure FieldGaps where
  obedience : FactStatus
  progress : FactStatus
  outcome : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def fieldGaps : LegalModel (Case → FieldRecord → FieldGaps) :=
  memberRule.reading.source.literalModel
    "服从现场指挥、及时报告动态、及时报告结果各自审查。"
    "对特定指令和应报事项评价履行，未到报告阶段不作漏报结论。"
    (fun c r =>
      let duty := participation.expected c
      let missed := fun (due : FactStatus) (t : Timing) => fsAnd3 duty due (match t with
        | .immediate | .timelyOnly => negated
        | .late | .omitted => established
        | .pending => undetermined)
      ⟨fsAnd3 duty r.instruction r.obeyed.not, missed r.progressDue r.progress,
        missed r.outcomeDue r.outcome⟩)
    (externalFacts := ["现场指令、服从、动态与结果的可报告性及各自报告时效"])

/-! ## 对任意证据的判据。主体证据可以待核，不假定身份已经查明。 -/

theorem effort_spec (c : Case) :
    let yes := (c.identity .vessel = established ∨ c.identity .facility = established ∨
      c.identity .aircraft = established) ∧
      (c.signal = established ∨ c.lifeDangerSeen = established) ∧ c.seriousRisk = negated
    let no := (c.identity .vessel = negated ∧ c.identity .facility = negated ∧
      c.identity .aircraft = negated) ∨
      (c.signal = negated ∧ c.lifeDangerSeen = negated) ∨ c.seriousRisk = established
    (effort.expected c = established ↔ yes) ∧ (effort.expected c = negated ↔ no) ∧
      (effort.expected c = undetermined ↔ ¬yes ∧ ¬no) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [effort, carriers, LegalModel.literal, LawSource.SourceText.literalModel, fsAnd3,
      FactStatus.any, eq_undetermined_iff_not_established_and_not_negated,
      and_eq_established_iff, and_eq_negated_iff, or_eq_established_iff, or_eq_negated_iff,
      not_eq_established_iff, not_eq_negated_iff]

theorem restriction_spec (c : Case) :
    let yes := (c.identity .vessel = established ∨ c.identity .facility = established ∨
      c.identity .aircraft = established ∨ c.identity .person = established) ∧
      c.participating = established ∧ c.exitContext = established ∧ c.consent = negated
    let no := (c.identity .vessel = negated ∧ c.identity .facility = negated ∧
      c.identity .aircraft = negated ∧ c.identity .person = negated) ∨
      c.participating = negated ∨ c.exitContext = negated ∨ c.consent = established
    (restriction.expected c = established ↔ yes) ∧ (restriction.expected c = negated ↔ no) ∧
      (restriction.expected c = undetermined ↔ ¬yes ∧ ¬no) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [restriction, departing, LegalModel.literal, LawSource.SourceText.literalModel, fsAnd4,
      FactStatus.any, eq_undetermined_iff_not_established_and_not_negated,
      and_eq_established_iff, and_eq_negated_iff, or_eq_established_iff, or_eq_negated_iff,
      not_eq_established_iff, not_eq_negated_iff]

theorem withdrawal_spec (c : Case) (left unilateral : FactStatus) :
    let yes := restriction.expected c = established ∧ left = established ∧
      unilateral = established ∧ referral.expected c = negated
    let no := restriction.expected c = negated ∨ left = negated ∨ unilateral = negated
    (unauthorized.expected c left unilateral = established ↔ yes) ∧
    (unauthorized.expected c left unilateral = negated ↔ no) ∧
    (unauthorized.expected c left unilateral = undetermined ↔ ¬yes ∧ ¬no) := by
  simp only [unauthorized, LawSource.SourceText.literalModel, LegalModel.literal, fsAnd4,
    eq_undetermined_iff_not_established_and_not_negated, and_eq_established_iff, and_eq_negated_iff]
  generalize referral.expected c = m
  cases m <;> simp [and_eq_established_iff, and_eq_negated_iff]

theorem referral_spec (c : Case) :
    (referral.expected c = established ↔ c.military = established ∧ c.participating = established) ∧
    (referral.expected c = negated ↔ c.military = negated ∨ c.participating = negated) ∧
    (referral.expected c = undetermined ↔
      (c.military = undetermined ∧ c.participating ≠ negated) ∨
      (c.military ≠ negated ∧ c.participating = undetermined)) :=
  ⟨and_eq_established_iff _ _, and_eq_negated_iff _ _, and_eq_undetermined_iff _ _⟩

theorem authority_spec (d : Decision) (maker : Decision → FactStatus) :
    competence.expected d maker = maker d := by
  cases d <;> exact established_and _

/-- 固定实际退出、擅自性及证据。危险变化可能影响这些外部认定。 -/
theorem independence (c : Case) (risk consent left unilateral : FactStatus) (r : FieldRecord) :
    restriction.expected { c with seriousRisk := risk } = restriction.expected c ∧
    unauthorized.expected { c with seriousRisk := risk } left unilateral =
      unauthorized.expected c left unilateral ∧
    fieldGaps.expected { c with seriousRisk := risk } r = fieldGaps.expected c r ∧
    effort.expected { c with consent := consent } = effort.expected c :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem participant_spec (c : Case) :
    (participation.expected c = established ↔
      (c.identity .vessel = established ∨ c.identity .facility = established ∨
        c.identity .aircraft = established ∨ c.identity .person = established) ∧
        c.participating = established ∧ referral.expected c = negated) ∧
    (participation.expected c = negated ↔
      (c.identity .vessel = negated ∧ c.identity .facility = negated ∧
        c.identity .aircraft = negated ∧ c.identity .person = negated) ∨
        c.participating = negated) := by
  cases h : referral.expected c <;>
    simp [participation, reporters, LegalModel.literal, LawSource.SourceText.literalModel, h,
      fsAnd3, FactStatus.any, and_eq_established_iff, and_eq_negated_iff,
      or_eq_established_iff, or_eq_negated_iff]

theorem effort_gap_spec (c : Case) (exerted : FactStatus) :
    (effortGap.expected c exerted = established ↔ effort.expected c = established ∧ exerted = negated) ∧
    (effortGap.expected c exerted = negated ↔ effort.expected c = negated ∨ exerted = established) := by
  simp [effortGap, LegalModel.literal, LawSource.SourceText.literalModel, and_eq_established_iff,
    and_eq_negated_iff, not_eq_established_iff, not_eq_negated_iff]

theorem center_spec (r : Response) :
    let g := centerGaps.expected r
    g.dutiesTriggered = r.received ∧
    (g.verification = established ↔ r.received = established ∧
      (r.verification = .timelyOnly ∨ r.verification = .late ∨ r.verification = .omitted)) ∧
    (g.organization = established ↔ r.received = established ∧
      (r.organization = .late ∨ r.organization = .omitted)) ∧
    (g.coordination = established ↔ r.received = established ∧
      (r.coordination = .late ∨ r.coordination = .omitted)) ∧
    (g.direction = established ↔ r.received = established ∧
      (r.direction = .late ∨ r.direction = .omitted)) ∧
    (g.designation = established ↔ r.received = established ∧ r.designated = negated) := by
  simp only [centerGaps, LegalModel.literal, LawSource.SourceText.literalModel,
    and_eq_established_iff, not_eq_established_iff]
  refine ⟨trivial, ?_, ?_, ?_, ?_, trivial⟩
  · cases r.verification <;> simp [ofBool]
  · cases r.organization <;> simp [ofBool]
  · cases r.coordination <;> simp [ofBool]
  · cases r.direction <;> simp [ofBool]

theorem field_spec (c : Case) (r : FieldRecord) :
    let duty := participation.expected c = established
    let g := fieldGaps.expected c r
    (g.obedience = established ↔ duty ∧ r.instruction = established ∧ r.obeyed = negated) ∧
    (g.progress = established ↔ duty ∧ r.progressDue = established ∧
      (r.progress = .late ∨ r.progress = .omitted)) ∧
    (g.outcome = established ↔ duty ∧ r.outcomeDue = established ∧
      (r.outcome = .late ∨ r.outcome = .omitted)) := by
  simp only [fieldGaps, LawSource.SourceText.literalModel, LegalModel.literal, fsAnd3,
    and_eq_established_iff, not_eq_established_iff]
  refine ⟨trivial, ?_, ?_⟩
  · cases r.progress <;> simp
  · cases r.outcome <;> simp

/-- 与 center_spec、field_spec 的肯定判据配对，逐项区分缺口已排除和仍待核。 -/
theorem gaps_negated_iff (r : Response) (c : Case) (f : FieldRecord) :
    let g := centerGaps.expected r
    let h := fieldGaps.expected c f
    let absent := r.received = negated
    let outside := participation.expected c = negated
    let timely := fun t : Timing => t = .immediate ∨ t = .timelyOnly
    (g.verification = negated ↔ absent ∨ r.verification = .immediate) ∧
    (g.organization = negated ↔ absent ∨ timely r.organization) ∧
    (g.coordination = negated ↔ absent ∨ timely r.coordination) ∧
    (g.direction = negated ↔ absent ∨ timely r.direction) ∧
    (g.designation = negated ↔ absent ∨ r.designated = established) ∧
    (h.obedience = negated ↔ outside ∨ f.instruction = negated ∨ f.obeyed = established) ∧
    (h.progress = negated ↔ outside ∨ f.progressDue = negated ∨ timely f.progress) ∧
    (h.outcome = negated ↔ outside ∨ f.outcomeDue = negated ∨ timely f.outcome) := by
  simp only [centerGaps, fieldGaps, LawSource.SourceText.literalModel, LegalModel.literal,
    fsAnd3, and_eq_negated_iff, not_eq_negated_iff]
  refine ⟨?_, ?_, ?_, ?_, trivial, trivial, ?_, ?_⟩
  · cases r.verification <;> simp [ofBool]
  · cases r.organization <;> simp [ofBool]
  · cases r.coordination <;> simp [ofBool]
  · cases r.direction <;> simp [ofBool]
  · cases f.progress <;> simp
  · cases f.outcome <;> simp

/-- 参救船仅已收信。严重性与同意各取三态，九格均有见证。 -/
theorem risk_consent_grid (risk consent : FactStatus) :
    let ship : Case := ⟨fun s => ofBool (decide (s = .vessel)), established, undetermined,
      risk, established, negated, established, consent⟩
    effort.expected ship = risk.not ∧ restriction.expected ship = consent.not ∧
      participation.expected ship = established ∧
      unauthorized.expected ship negated undetermined = negated ∧
      unauthorized.expected ship established established = consent.not := by
  cases risk <;> cases consent <;> decide

/-- 航空器发现生命危险而未参救。中心是否接报不改变这两项判断。 -/
theorem aircraft_before_joining (received : FactStatus) :
    let plane : Case := ⟨fun s => ofBool (decide (s = .aircraft)), negated, established,
      negated, negated, negated, established, negated⟩
    let gaps := centerGaps.expected ⟨received, .timelyOnly, .timelyOnly, .late, .immediate, negated⟩
    effort.expected plane = established ∧ participation.expected plane = negated ∧
      restriction.expected plane = negated ∧
      gaps = ⟨received, received, negated, received, negated, received⟩ := by
  cases received <;> decide

/-- 个人只报动态，缺失结果是否构成缺口取决于可报告阶段。 -/
theorem person_reporting (due : FactStatus) :
    let p : Case := ⟨fun s => ofBool (decide (s = .person)), established, established,
      negated, established, negated, established, negated⟩
    effort.expected p = negated ∧ restriction.expected p = established ∧
      fieldGaps.expected p ⟨undetermined, negated, established, .timelyOnly, due, .omitted⟩ =
        ⟨undetermined, negated, due⟩ ∧
      unauthorized.expected p established undetermined = undetermined := by
  cases due <;> decide

/-- 暂离性质、行动状态及特别规范三种不同待核事由。 -/
theorem temporary_departure :
    let f : Case := ⟨fun s => ofBool (decide (s = .facility)), undetermined, established,
      established, established, negated, established, negated⟩
    effort.expected f = negated ∧ restriction.expected f = established ∧
      unauthorized.expected f undetermined established = undetermined ∧
      unauthorized.expected { f with exitContext := undetermined } established established = undetermined ∧
      unauthorized.expected { f with military := established } established established = undetermined ∧
      referral.expected { f with military := established } = established ∧
      participation.expected { f with military := undetermined } = undetermined ∧
      referral.expected { f with military := undetermined } = undetermined := by decide

/-- 参救者未接信号且未发现生命危险。中心未接报，不能据此排除现场义务。 -/
theorem separate_triggers :
    let c : Case := ⟨fun s => ofBool (decide (s = .vessel)), negated, negated,
      negated, established, negated, established, undetermined⟩
    effort.expected c = negated ∧
      effort.expected { c with signal := undetermined } = undetermined ∧
      effort.expected { c with lifeDangerSeen := established } = established ∧
      restriction.expected c = undetermined ∧
      unauthorized.expected c established established = undetermined ∧
      fieldGaps.expected c ⟨established, negated, established, .pending, negated, .omitted⟩ =
        ⟨established, undetermined, negated⟩ ∧
      centerGaps.expected ⟨negated, .omitted, .omitted, .omitted, .omitted, negated⟩ =
        ⟨negated, negated, negated, negated, negated, negated⟩ := by decide

/-- 只知接报，核实证据未齐。组织及时、协调迟延、指挥遗漏，指定另核。 -/
theorem independent_timing (designated : FactStatus) :
    centerGaps.expected ⟨established, .pending, .timelyOnly, .late, .omitted, designated⟩ =
      ⟨established, undetermined, negated, established, established, designated.not⟩ := by
  cases designated <;> decide

/-- 现场指挥单独决定中止、中心决定恢复、终止的作出人不明。 -/
example :
    let makers := fun d : Decision => match d with
      | .suspension => negated
      | .resumption => established
      | .termination => undetermined
    competence.expected .suspension makers = negated ∧
      competence.expected .resumption makers = established ∧
      competence.expected .termination makers = undetermined := by decide

end CnLaw.Semantics.MaritimeTraffic.RescueWithdrawal
