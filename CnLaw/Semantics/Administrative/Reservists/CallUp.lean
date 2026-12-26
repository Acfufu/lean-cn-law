import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预备役人员法》第30至33条 动态报告、登记与召集
2022-12-30 通过，2023-03-01 施行。
https://tyjrswj.beijing.gov.cn/fwzl/yjyf/202301/t20230103_2889927.html

每次核对一名预备役人员的一次事项。未核实和证据冲突用 undetermined。
召集不与第36条征召混用。未满足特定程序不自动消灭其他义务。
-/

namespace CnLaw.Semantics.Reservists.CallUp

open CnLaw CnLaw.Organization

/-- 以整款为单位的规范位置，区分报告路线、审批权限和履行阶段。 -/
@[legal_model, legal_non_action] inductive Clause where
  | personalReport
  | localReport
  | exchange
  | register
  | notification
  | clearance
  | support
  | arrival
  | control
  deriving DecidableEq, Repr

@[legal_model] def personalReportText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 30 "1"
    "预备役人员有单位变更、迁居、出国（境）、患严重疾病、身体残疾等重要事项以及联系方式发生变化的，应当及时向部队报告。").literalModel
    "本人及时向部队报告重要事项和联系方式变化。" "仅第30条第1款。" [.personalReport]

@[legal_model] def personalReportMap : LegalModel.EnumerationMapping personalReportText :=
  personalReportText.mapSingleExplicit
    "预备役人员有单位变更、迁居、出国（境）、患严重疾病、身体残疾等重要事项以及联系方式发生变化的，应当及时向部队报告" [.personalReport]

@[norm_projection] def personalReportProjection : LegalModel.EnumerationProjection personalReportText :=
  personalReportMap.statement .duty "预备役人员"
    (decode := personalReportMap.decodeExact
      "及时向部队报告"
      "预备役人员有单位变更、迁居、出国（境）、患严重疾病、身体残疾等重要事项以及联系方式发生变化的，应当及时向部队报告")
    (prerequisites := ["有单位变更、迁居、出国（境）、患严重疾病、身体残疾等重要事项以及联系方式发生变化"])
    (proceduralTiming := some "及时")

@[legal_model] def localReportText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 30 "2"
    "预备役人员有前款规定情况或者严重违纪违法、失踪、死亡的，预备役人员所在单位和乡镇人民政府、街道办事处应当及时报告县、自治县、不设区的市、市辖区人民政府兵役机关。").literalModel
    "单位及乡镇政府、街道办及时向兵役机关报告，另含严重违纪违法、失踪、死亡。" "仅第30条第2款。" [.localReport]

@[legal_model] def localReportMap : LegalModel.EnumerationMapping localReportText :=
  localReportText.mapSingleExplicit
    "预备役人员有前款规定情况或者严重违纪违法、失踪、死亡的，预备役人员所在单位和乡镇人民政府、街道办事处应当及时报告县、自治县、不设区的市、市辖区人民政府兵役机关" [.localReport]

@[norm_projection] def localReportProjection : LegalModel.EnumerationProjection localReportText :=
  localReportMap.statement .duty "预备役人员所在单位和乡镇人民政府、街道办事处"
    (decode := localReportMap.decodeExact
      "及时报告县、自治县、不设区的市、市辖区人民政府兵役机关"
      "预备役人员有前款规定情况或者严重违纪违法、失踪、死亡的，预备役人员所在单位和乡镇人民政府、街道办事处应当及时报告县、自治县、不设区的市、市辖区人民政府兵役机关")
    (prerequisites := ["预备役人员有前款规定情况或者严重违纪违法、失踪、死亡"])
    (proceduralTiming := some "及时")

@[legal_model] def exchangeText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 30 "3"
    "部队应当与县、自治县、不设区的市、市辖区人民政府兵役机关建立相互通报制度，准确掌握预备役人员动态情况。").literalModel
    "部队与兵役机关常设相互通报制度并准确掌握动态。" "仅第30条第3款。" [.exchange]

@[legal_model] def exchangeMap : LegalModel.EnumerationMapping exchangeText :=
  exchangeText.mapSingleExplicit
    "部队应当与县、自治县、不设区的市、市辖区人民政府兵役机关建立相互通报制度，准确掌握预备役人员动态情况" [.exchange]

@[norm_projection] def exchangeProjection : LegalModel.EnumerationProjection exchangeText :=
  exchangeMap.statement .duty "部队"
    (decode := exchangeMap.decodeExact
      "与县、自治县、不设区的市、市辖区人民政府兵役机关建立相互通报制度，准确掌握预备役人员动态情况"
      "部队应当与县、自治县、不设区的市、市辖区人民政府兵役机关建立相互通报制度，准确掌握预备役人员动态情况")

@[legal_model] def registerText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 31 "1"
    "预备役人员因迁居等原因需要变更预备役登记地的，相关县、自治县、不设区的市、市辖区人民政府兵役机关应当及时变更其预备役登记信息。").literalModel
    "需要变更登记地的由相关兵役机关及时更新。" "仅第31条第1款。" [.register]

@[legal_model] def registerMap : LegalModel.EnumerationMapping registerText :=
  registerText.mapSingleExplicit
    "预备役人员因迁居等原因需要变更预备役登记地的，相关县、自治县、不设区的市、市辖区人民政府兵役机关应当及时变更其预备役登记信息" [.register]

@[norm_projection] def registerProjection : LegalModel.EnumerationProjection registerText :=
  registerMap.statement .duty "相关县、自治县、不设区的市、市辖区人民政府兵役机关"
    (decode := registerMap.decodeExact
      "及时变更预备役人员的预备役登记信息"
      "预备役人员因迁居等原因需要变更预备役登记地的，相关县、自治县、不设区的市、市辖区人民政府兵役机关应当及时变更其预备役登记信息")
    (prerequisites := ["预备役人员因迁居等原因需要变更预备役登记地"])
    (proceduralTiming := some "及时")

@[legal_model] def notificationText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 32 "1"
    "预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等的召集，由部队通知本人，并通报其所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关。").literalModel
    "部队通知本人并通报所在单位和登记地兵役机关。" "仅第32条第1款。" [.notification]

@[legal_model] def notificationMap : LegalModel.EnumerationMapping notificationText :=
  notificationText.mapSingleExplicit
    "预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等的召集，由部队通知本人，并通报其所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关" [.notification]

@[norm_projection] def notificationProjection : LegalModel.EnumerationProjection notificationText :=
  notificationMap.statement .procedure "部队"
    (decode := notificationMap.decodeExact
      "通知本人，并通报其所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关"
      "预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等的召集，由部队通知本人，并通报其所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关")
    (prerequisites := ["召集预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等"])

@[legal_model] def clearanceText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 32 "2"
    "召集预备役人员担负战备勤务、执行非战争军事行动任务，应当经战区级以上军事机关批准。").literalModel
    "战备勤务、非战争军事行动任务召集须经战区级以上军事机关批准。" "仅第32条第2款。" [.clearance]

@[legal_model] def clearanceMap : LegalModel.EnumerationMapping clearanceText :=
  clearanceText.mapSingleExplicit
    "召集预备役人员担负战备勤务、执行非战争军事行动任务，应当经战区级以上军事机关批准" [.clearance]

@[norm_projection] def clearanceProjection : LegalModel.EnumerationProjection clearanceText :=
  clearanceMap.statement .procedure "战区级以上军事机关"
    (decode := clearanceMap.decodeExact
      "批准召集预备役人员担负战备勤务、执行非战争军事行动任务"
      "召集预备役人员担负战备勤务、执行非战争军事行动任务，应当经战区级以上军事机关批准")
    (prerequisites := ["召集预备役人员担负战备勤务、执行非战争军事行动任务"])

@[legal_model] def supportText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 32 "3"
    "预备役人员所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关，应当协助召集预备役人员。").literalModel
    "所在单位和登记地兵役机关均须协助。" "仅第32条第3款。" [.support]

@[legal_model] def supportMap : LegalModel.EnumerationMapping supportText :=
  supportText.mapSingleExplicit
    "预备役人员所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关，应当协助召集预备役人员" [.support]

@[norm_projection] def supportProjection : LegalModel.EnumerationProjection supportText :=
  supportMap.statement .duty "预备役人员所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关"
    (decode := supportMap.decodeExact
      "协助召集预备役人员"
      "预备役人员所在单位和预备役登记地县、自治县、不设区的市、市辖区人民政府兵役机关，应当协助召集预备役人员")

@[legal_model] def arrivalText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 32 "4"
    "预备役人员应当按照召集规定时间到指定地点报到。").literalModel
    "按召集规定时间到指定地点报到。" "仅第32条第4款。" [.arrival]

@[legal_model] def arrivalMap : LegalModel.EnumerationMapping arrivalText :=
  arrivalText.mapSingleExplicit
    "预备役人员应当按照召集规定时间到指定地点报到" [.arrival]

@[norm_projection] def arrivalProjection : LegalModel.EnumerationProjection arrivalText :=
  arrivalMap.statement .duty "预备役人员"
    (decode := arrivalMap.decodeExact
      "按照召集规定时间到指定地点报到"
      "预备役人员应当按照召集规定时间到指定地点报到")
    (proceduralTiming := some "按照召集规定时间")

@[legal_model] def controlText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_078", "2022-12-30"⟩ 33 "1"
    "预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等期间，由部队按照军队有关规定管理。").literalModel
    "任务期间由部队按军队规定管理。" "仅第33条第1款。" [.control]

@[legal_model] def controlMap : LegalModel.EnumerationMapping controlText :=
  controlText.mapSingleExplicit
    "预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等期间，由部队按照军队有关规定管理" [.control]

@[norm_projection] def controlProjection : LegalModel.EnumerationProjection controlText :=
  controlMap.statement .other "部队"
    (decode := controlMap.decodeExact
      "按照军队有关规定管理预备役人员"
      "预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等期间，由部队按照军队有关规定管理")
    (prerequisites := ["预备役人员参加军事训练、担负战备勤务、执行非战争军事行动任务等期间"])

/-- 两列依次表示将“以及”读作并列列举、读作同时具备。 -/
@[legal_model] structure Routes where
  listed : FactStatus
  cumulative : FactStatus
  deriving DecidableEq

/-- important 包含迁居以外的明列重要事项及经核定的其他重要事项。 -/
@[legal_model] def personal : LegalModel (FactStatus → FactStatus → FactStatus → Routes) :=
  personalReportText.reading.source.literalModel
    "向部队及时报告。比较联系方式单独变更和仅有重要事项两类案件。"
    "两种读法供复核。重要性及及时性由外部核定。"
    (fun moved important contact =>
      let event := moved.or important
      ⟨event.or contact, event.and contact⟩)

/-- 前款两种解释分别传递到第二款，不以本人实际报告为条件。 -/
@[legal_model] def localDuty :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Routes) :=
  localReportText.reading.source.literalModel
    "所在单位和属地乡镇政府、街道办事处及时向法定兵役机关报告。"
    "分别查严重违纪违法、失踪、死亡。仅对适用的主体计算。"
    (fun moved important contact serious missing dead =>
      let prior := personal.expected moved important contact
      let extra := (serious.or missing).or dead
      ⟨prior.listed.or extra, prior.cumulative.or extra⟩)

/-- 核对常设机制及动态掌握两方面的缺口，不因个案没有变化而免除。 -/
@[legal_model] def exchangeGap : LegalModel (FactStatus → FactStatus → FactStatus) :=
  exchangeText.reading.source.literalModel
    "未建立相互通报制度或未准确掌握动态均有缺口。"
    "逐一核实制度建立及动态准确掌握情况。" (fun system accurate => (system.and accurate).not)

/-- 迁居或其他已经核定的原因与变更必要性分开。 -/
@[legal_model] def updateGap :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  registerText.reading.source.literalModel
    "因迁居等原因确需变更登记地时，核对相关兵役机关及时更新的缺口。"
    "必要性针对所查原因。未及时更新须独立核实，不以报告与否代替。"
    (fun moved other needsChange timely => ((moved.or other).and needsChange).and timely.not)

/-- 重要事项已确定时，并列读法成立，累计读法仍取决于联系方式。 -/
theorem personal_routes (m i c : FactStatus) :
    personal.expected m i c =
      match m.or i with
      | .established => ⟨.established, c⟩
      | .negated => ⟨c, .negated⟩
      | .undetermined => ⟨c.or .undetermined, c.and .undetermined⟩ := by
  cases m <;> cases i <;> cases c <;> decide

theorem report_readings :
    Interpretation.DisagreeOn
      (fun c : FactStatus => c ≠ .undetermined)
      (fun c => (personal.expected .negated .negated c).listed = .established)
      (fun c => (personal.expected .negated .negated c).cumulative = .established) := by
  exact ⟨.established, by decide, Or.inl (by decide)⟩

theorem missing_triggers_both (m i c s d : FactStatus) :
    localDuty.expected m i c s .established d = ⟨.established, .established⟩ := by
  have absorb (x : FactStatus) : x.or .established = .established := by cases x <;> rfl
  change Routes.mk ((personal.expected m i c).listed.or ((s.or .established).or d))
    ((personal.expected m i c).cumulative.or ((s.or .established).or d)) = _
  rw [absorb s, show FactStatus.established.or d = .established from rfl, absorb, absorb]

theorem routing (m i c : FactStatus) :
    localDuty.expected m i c .negated .negated .negated = personal.expected m i c ∧
    exchangeGap.expected .negated c = .established := by
  cases m <;> cases i <;> cases c <;> decide

/-- 迁居已确定且第二款无其他事由时，联系方式的三态逐列传递。 -/
theorem move_reports (i c : FactStatus) :
    personal.expected .established i c = ⟨.established, c⟩ ∧
    localDuty.expected .established i c .negated .negated .negated =
      ⟨.established, c⟩ := by
  rw [(routing .established i c).1, personal_routes]
  exact ⟨rfl, rfl⟩

/-- 第二款对前款两列分别追加三项独立事由，待核事由也逐列保留。 -/
theorem local_causes (m i c s missing dead : FactStatus) :
    localDuty.expected m i c s missing dead =
      let prior := personal.expected m i c
      let extra := s.or (missing.or dead)
      ⟨prior.listed.or extra, prior.cumulative.or extra⟩ := by
  cases s <;> cases missing <;> cases dead <;> rfl

example (s d : FactStatus) :
    localDuty.expected .negated .negated .negated s .negated d =
      ⟨s.or d, s.or d⟩ := by
  cases s <;> cases d <;> decide

theorem exchange_conditions (system accurate : FactStatus) :
    exchangeGap.expected system accurate = system.not.or accurate.not := by
  cases system <;> cases accurate <;> decide

theorem update_conditions (m other need timely : FactStatus) :
    updateGap.expected m other need timely =
      (m.or other).and (need.and timely.not) := by
  cases m <;> cases other <;> cases need <;> cases timely <;> decide

theorem move_boundary (other timely : FactStatus) :
    (personal.expected .established other .negated).listed = .established ∧
    updateGap.expected .established other .negated timely = .negated ∧
    updateGap.expected .established other .established timely = timely.not ∧
    updateGap.expected .established other .undetermined .negated = .undetermined := by
  cases other <;> cases timely <;> decide

example : updateGap.expected .negated .established .established .negated = .established ∧
    updateGap.expected .negated .negated .established .negated = .negated ∧
    exchangeGap.expected .established .undetermined = .undetermined := by decide

/-- 各任务可以并存。other 仅指经核实落入“等”的其他任务。 -/
@[legal_model] structure Tasks where
  training : FactStatus
  readiness : FactStatus
  nonWar : FactStatus
  other : FactStatus
  deriving DecidableEq

/-- 针对已核定的召集对象，分别查三路通知、通报有无缺口。 -/
@[legal_model] structure Notices where
  toPerson : FactStatus
  toEmployer : FactStatus
  toOffice : FactStatus
  deriving DecidableEq

@[legal_model] def notificationGaps :
    LegalModel (Tasks → FactStatus → FactStatus → FactStatus → FactStatus → Notices) :=
  notificationText.reading.source.literalModel
    "部队通知本人，分别通报所在单位和登记地兵役机关。"
    "输入召集事由、有无所在单位、本人通知及两路通报事实。"
    (fun t employed person employer office =>
      let active := ((t.training.or t.readiness).or t.nonWar).or t.other
      ⟨active.and person.not, (active.and employed).and employer.not, active.and office.not⟩)

/-- 一个召集事项的全部批准记录。complete 表示已查全，层级相对战区级。
none 是军事机关批准已知但层级未核，空表结合查全才能认定没有批准。 -/
@[legal_model] def approvalGap :
    LegalModel (Tasks → FactStatus → List (Option Ordering) → FactStatus) :=
  clearanceText.reading.source.literalModel
    "召集担负战备勤务或执行非战争军事行动任务，须有战区级或更高军事机关批准。"
    "只纳入本次召集的军事机关批准。未查全或层级不明不径认缺批。"
    (fun t complete levels =>
      let initial := if complete = .established then FactStatus.negated else .undetermined
      let found := levels.foldr (fun level acc =>
        match level with
        | some .lt => acc
        | some .eq | some .gt => .established
        | none => FactStatus.undetermined.or acc) initial
      (t.readiness.or t.nonWar).and found.not)

/-- 在本条召集范围内，协助不以通报实际到达为附加法定要件。 -/
@[legal_model] def assistanceGap :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  supportText.reading.source.literalModel
    "核对所在单位和登记地兵役机关有无一方未协助。"
    "依次输入有无所在单位、该单位协助、登记地兵役机关协助。"
    (fun employed employer office => (employed.and employer.not).or office.not)

/-- 仅处理召集明确给出含两端时段的情形。同一时间轴，单一时点可令两端相等。
none 表示时刻不明。地点另核。 -/
@[legal_model] def arrivalGap :
    LegalModel (Nat → Nat → Option Nat → FactStatus → FactStatus) :=
  arrivalText.reading.source.literalModel
    "已经确定适用报到义务时，逐次检验该次报到是否不符合时地要求。"
    "倒置时段不能判断时间。法律未规定统一时长，不拟制宽限。"
    (fun first last actual place =>
      let onTime := match actual with
        | none => FactStatus.undetermined
        | some n => if first ≤ last then FactStatus.ofBool (decide (first ≤ n ∧ n ≤ last))
                    else .undetermined
      (onTime.and place).not)

/-- 此处输入实际正在参加的任务，不复用计划召集事实。 -/
@[legal_model] def managed : LegalModel (Tasks → FactStatus) :=
  controlText.reading.source.literalModel
    "任一所列任务或经核定的其他同类任务期间，由部队按军队规定管理。"
    "只判定本条管理范围，不推定具体措施。"
    (fun t => (t.training.or t.readiness).or (t.nonWar.or t.other))

/-- 批准清单中先查有无合格记录，再查层级未知或清单未查全。 -/
theorem approval_status (t : Tasks) (complete : FactStatus) (levels : List (Option Ordering)) :
    approvalGap.expected t complete levels =
      (t.readiness.or t.nonWar).and
        (if levels.any (fun x => x == some .eq || x == some .gt) then .negated
         else if levels.any Option.isNone || complete != .established then .undetermined
         else .established) := by
  let step := fun (level : Option Ordering) (acc : FactStatus) =>
    match level with
    | some .lt => acc
    | some .eq | some .gt => FactStatus.established
    | none => FactStatus.undetermined.or acc
  let init := if complete = .established then FactStatus.negated else .undetermined
  have found : levels.foldr step init =
      (if levels.any (fun x => x == some .eq || x == some .gt) then .established
       else if levels.any Option.isNone || complete != .established then .undetermined
       else .negated) := by
    induction levels with
    | nil => cases complete <;> rfl
    | cons x xs ih =>
      rw [List.foldr_cons, ih, List.any_cons, List.any_cons]
      cases x with
      | some o => cases o <;> rfl
      | none =>
        change FactStatus.undetermined.or _ = _
        cases xs.any (fun x => x == some .eq || x == some .gt) <;>
          cases (xs.any Option.isNone || complete != .established) <;> rfl
  change (t.readiness.or t.nonWar).and (levels.foldr step init).not = _
  rw [found]
  split <;> first | rfl | split <;> rfl

theorem approval_threshold (t : Tasks) (complete : FactStatus) (rest : List (Option Ordering)) :
    approvalGap.expected t complete (some .eq :: rest) = .negated ∧
    approvalGap.expected t complete (some .gt :: rest) = .negated ∧
    approvalGap.expected t complete (some .lt :: rest) = approvalGap.expected t complete rest := by
  rcases t with ⟨a,b,c,d⟩
  cases b <;> cases c <;> exact ⟨rfl, rfl, rfl⟩

theorem approval_scope (train other : FactStatus) :
    approvalGap.expected ⟨train,.negated,.negated,other⟩ .undetermined [] = .negated ∧
    approvalGap.expected ⟨train,.established,.undetermined,other⟩ .established [some .lt] = .established ∧
    approvalGap.expected ⟨train,.negated,.established,other⟩ .established [] = .established ∧
    approvalGap.expected ⟨train,.negated,.established,other⟩ .negated [] = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl⟩

example : approvalGap.expected ⟨.negated,.established,.negated,.negated⟩
    .established [none, some .lt] = .undetermined ∧
    approvalGap.expected ⟨.negated,.established,.negated,.negated⟩
    .undetermined [none, some .lt, some .eq] = .negated := by decide

/-- 分别判断本人、单位、机关三路，单位是否存在只影响第二路。 -/
theorem notice_routes (t : Tasks) (employed person employer office : FactStatus) :
    notificationGaps.expected t employed person employer office =
      let active := (t.training.or t.readiness).or (t.nonWar.or t.other)
      ⟨active.and person.not, active.and (employed.and employer.not), active.and office.not⟩ := by
  have assoc (a b c : FactStatus) : (a.or b).or c = a.or (b.or c) := by
    cases a <;> cases b <;> cases c <;> decide
  have unit (a : FactStatus) : (a.and employed).and employer.not =
      a.and (employed.and employer.not) := by
    cases a <;> cases employed <;> cases employer <;> decide
  dsimp only
  rw [← assoc, ← unit]
  rfl

theorem assistance_conditions (employed employer office : FactStatus) :
    assistanceGap.expected employed employer office =
      office.not.or (employed.and employer.not) := by
  cases employed <;> cases employer <;> cases office <;> decide

theorem training_routes (employed : FactStatus) :
    notificationGaps.expected ⟨.established,.negated,.negated,.negated⟩
      employed .established .negated .undetermined = ⟨.negated,employed,.undetermined⟩ ∧
    assistanceGap.expected employed .negated .established = employed ∧
    assistanceGap.expected employed .established .negated = .established := by
  cases employed <;> decide

/-- 已知错址独立构成缺口。没有时刻或时段倒置时，仅时间分量待核。 -/
theorem arrival_status (a b : Nat) (actual : Option Nat) (p : FactStatus) :
    arrivalGap.expected a b actual p =
      p.not.or (match actual with
        | none => .undetermined
        | some n => if a ≤ b then
            (if a ≤ n ∧ n ≤ b then .negated else .established)
          else .undetermined) := by
  cases actual with
  | none => cases p <;> rfl
  | some n =>
    change ((if a ≤ b then FactStatus.ofBool (decide (a ≤ n ∧ n ≤ b))
      else FactStatus.undetermined).and p).not = _
    by_cases h : a ≤ b
    · by_cases k : a ≤ n ∧ n ≤ b <;> simp only [ite_eq_left h, k, decide_false, ite_false] <;> cases p <;> decide
    · simp only [ite_eq_right h]
      cases p <;> decide

theorem arrival_compliant_iff (a b n : Nat) (p : FactStatus) :
    arrivalGap.expected a b (some n) p = .negated ↔
      a ≤ n ∧ n ≤ b ∧ p = .established := by
  by_cases h : a ≤ n ∧ n ≤ b
  · have hab := Nat.le_trans h.1 h.2
    change ((if a ≤ b then FactStatus.ofBool (decide (a ≤ n ∧ n ≤ b))
      else FactStatus.undetermined).and p).not = .negated ↔ _
    simp only [ite_eq_left hab, h.1, h.2]
    cases p <;> decide
  · change ((if a ≤ b then FactStatus.ofBool (decide (a ≤ n ∧ n ≤ b))
      else FactStatus.undetermined).and p).not = .negated ↔ _
    rw [iff_false_intro (show ¬ (a ≤ n ∧ n ≤ b ∧ p = .established) from
      fun e => h ⟨e.1, e.2.1⟩)]
    simp only [decide_eq_false h]
    split <;> cases p <;> decide

example : arrivalGap.expected 8 10 (some 8) .established = .negated ∧
    arrivalGap.expected 8 10 (some 10) .established = .negated ∧
    arrivalGap.expected 8 10 (some 11) .undetermined = .established ∧
    arrivalGap.expected 8 10 (some 7) .established = .established ∧
    arrivalGap.expected 8 10 (some 9) .negated = .established ∧
    arrivalGap.expected 8 10 none .established = .undetermined ∧
    arrivalGap.expected 10 8 (some 9) .established = .undetermined := by decide

theorem management_status (t : Tasks) :
    managed.expected t = ((t.training.or t.readiness).or t.nonWar).or t.other := by
  rcases t with ⟨a,b,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem management_iff (t : Tasks) :
    managed.expected t = .established ↔
      (t.training = .established ∨ t.readiness = .established) ∨
      (t.nonWar = .established ∨ t.other = .established) := by
  have disj (x y : FactStatus) : x.or y = .established ↔
      x = .established ∨ y = .established := by cases x <;> cases y <;> decide
  change ((t.training.or t.readiness).or (t.nonWar.or t.other)) = .established ↔ _
  simp only [disj]

example : notificationGaps.expected ⟨.negated,.negated,.negated,.established⟩
    .negated .negated .negated .negated = ⟨.established,.negated,.established⟩ ∧
    managed.expected ⟨.negated,.negated,.negated,.negated⟩ = .negated ∧
    managed.expected ⟨.negated,.negated,.negated,.undetermined⟩ = .undetermined := by decide

/-- 合格批准存在时，其他低级别或层级未明的记录不能推翻它。 -/
theorem approval_anywhere (t : Tasks) (complete : FactStatus)
    (before after : List (Option Ordering)) :
    approvalGap.expected t complete (before ++ some .eq :: after) = .negated ∧
    approvalGap.expected t complete (before ++ some .gt :: after) = .negated := by
  rw [approval_status, approval_status]
  simp only [List.any_append, List.any_cons]
  cases t.readiness.or t.nonWar <;>
    cases before.any (fun x => x == some .eq || x == some .gt) <;> exact ⟨rfl, rfl⟩

end CnLaw.Semantics.Reservists.CallUp
