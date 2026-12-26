import CnLaw.Semantics.Constitutional.NpcscRules.Proceedings

/-!
# 《中华人民共和国全国人民代表大会常务委员会议事规则》第12至14条
2022-06-24 第二次修正，2022-06-25 施行。分组审议、及时报告与联组主持。
https://www.hmo.gov.cn/2026/08/21/ARTIN8oeMqeizcyhnc952f5I260821.shtml
-/

namespace CnLaw.Semantics.NpcscRules.GroupMeetings
open CnLaw CnLaw.Organization

/-- 第12条第1款。全体与分组为常规形式，联组取决于需要。 -/
@[legal_model, legal_non_action] inductive Meeting where
  | plenary | group | joint
  deriving DecidableEq, Repr

@[legal_model] def forms : LegalModel (List Meeting) :=
  LegalModel.literal (family.source .amended2022 (.ordinary 12) "1"
    "常务委员会举行会议的时候，召开全体会议和分组会议，根据需要召开联组会议。")
    "全体与分组为常规形式，联组取决于需要。" "限第12条第1款的常务委员会相关程序。" [.plenary, .group, .joint]

@[legal_model] def formsMap : LegalModel.EnumerationMapping forms :=
  forms.mapAtoms [
    ("常务委员会举行会议的时候，召开全体会议", .plenary),
    ("和分组会议", .group),
    ("根据需要召开联组会议", .joint)]

@[norm_projection] def formsProjection : LegalModel.EnumerationProjection forms :=
  formsMap.statement .procedure "常务委员会"
    (prerequisites := ["常务委员会举行会议的时候"])
    (decode := fun text => do
      let [regular, joint] := text.splitOn "，" | none
      let regularForms ← formsMap.decodeChain ["常务委员会举行会议的时候，召开全体会议"]
        ("常务委员会举行会议的时候，" ++ regular)
      let conditional ← formsMap.decode joint
      return regularForms ++ conditional)

/-- 第13条第1款。委员长会议确定召集人，轮流主持的是召集人。 -/
@[legal_model, legal_non_action] inductive Convening where
  | designation | turn
  deriving DecidableEq, Repr

@[legal_model] def rotation : LegalModel (List Convening) :=
  LegalModel.literal (family.source .amended2022 (.ordinary 13) "1"
    "常务委员会分组会议由委员长会议确定若干名召集人，轮流主持会议。")
    "委员长会议确定召集人，轮流主持的是召集人。" "限第13条第1款的委员长会议相关程序。" [.designation, .turn]

@[legal_model] def rotationMap : LegalModel.EnumerationMapping rotation :=
  rotation.mapAtoms [
    ("常务委员会分组会议由委员长会议确定若干名召集人", .designation),
    ("轮流主持会议", .turn)]

@[norm_projection] def rotationProjection : LegalModel.EnumerationProjection rotation :=
  rotationMap.statement .procedure "委员长会议"
    (prerequisites := ["常务委员会分组会议"])
    (decode := fun text => do
      let [p0, p1] := text.splitOn "，" | none
      let v0 ← rotationMap.decodeExact "确定若干名召集人" "常务委员会分组会议由委员长会议确定若干名召集人" p0
      let v1 ← rotationMap.decodeExact "轮流主持分组会议" "轮流主持会议" p1
      return v0 ++ v1)

/-- 第13条第2款。两种情况各自触发召集人向秘书长及时报告的义务。 -/
@[legal_model, legal_non_action] inductive Occasion where
  | majorDifference | otherImportant
  deriving DecidableEq, Repr

@[legal_model] def alerts : LegalModel (List Occasion) :=
  LegalModel.literal (family.source .amended2022 (.ordinary 13) "2"
    "分组会议审议过程中有重大意见分歧或者其他重要情况的，召集人应当及时向秘书长报告。")
    "两种情况各自触发召集人向秘书长及时报告的义务。" "限第13条第2款的召集人相关程序。" [.majorDifference, .otherImportant]

@[legal_model] def alertsMap : LegalModel.EnumerationMapping alerts :=
  alerts.mapAtoms [
    ("分组会议审议过程中有重大意见分歧", .majorDifference),
    ("或者其他重要情况的，召集人应当及时向秘书长报告", .otherImportant)]

@[norm_projection] def alertsProjection : LegalModel.EnumerationProjection alerts :=
  alertsMap.statement .duty "召集人"
    (prerequisites := ["分组会议审议过程中有重大意见分歧或者其他重要情况"])
    (proceduralTiming := some "及时")
    (decode := fun text => do
      let [p0, p1] := text.splitOn "或" | none
      let v0 ← alertsMap.decodeExact "及时向秘书长报告重大意见分歧" "分组会议审议过程中有重大意见分歧" p0
      let v1 ← alertsMap.decodeExact "其他重要情况" "或者其他重要情况的，召集人应当及时向秘书长报告" p1
      return v0 ++ v1)

/-- 第13条第3款。办事机构拟订名单并报秘书长审定，另须定期调整。 -/
@[legal_model, legal_non_action] inductive RosterStep where
  | officeDraft | secretaryReview | periodicAdjustment
  deriving DecidableEq, Repr

@[legal_model] def roster : LegalModel (List RosterStep) :=
  LegalModel.literal (family.source .amended2022 (.ordinary 13) "3"
    "分组名单由常务委员会办事机构拟订，报秘书长审定，并定期调整。")
    "办事机构拟订名单并报秘书长审定，另须定期调整。" "限第13条第3款的常务委员会办事机构相关程序。" [.officeDraft, .secretaryReview, .periodicAdjustment]

@[legal_model] def rosterMap : LegalModel.EnumerationMapping roster :=
  roster.mapAtoms [
    ("分组名单由常务委员会办事机构拟订", .officeDraft),
    ("报秘书长审定", .secretaryReview),
    ("并定期调整", .periodicAdjustment)]

@[norm_projection] def rosterProjection : LegalModel.EnumerationProjection roster :=
  rosterMap.statement .procedure "常务委员会办事机构"
    (proceduralTiming := some "定期")
    (decode := fun text => do
      let [p0, p1, p2] := text.splitOn "，" | none
      let v0 ← rosterMap.decodeExact "拟订分组名单" "分组名单由常务委员会办事机构拟订" p0
      let v1 ← rosterMap.decode p1
      let v2 ← rosterMap.decode p2
      return v0 ++ v1 ++ v2)

/-- 第14条第1款。委员长可自行主持或委托副委员长主持。 -/
@[legal_model, legal_non_action] inductive Chair where
  | chairperson | viceChairperson
  deriving DecidableEq, Repr

@[legal_model] def chairs : LegalModel (List Chair) :=
  LegalModel.literal (family.source .amended2022 (.ordinary 14) "1"
    "常务委员会举行联组会议，由委员长主持。委员长可以委托副委员长主持会议。")
    "委员长可自行主持或委托副委员长主持。" "限第14条第1款的委员长相关程序。" [.chairperson, .viceChairperson]

@[legal_model] def chairsMap : LegalModel.EnumerationMapping chairs :=
  chairs.mapAtoms [
    ("常务委员会举行联组会议，由委员长主持", .chairperson),
    ("委员长可以委托副委员长主持会议", .viceChairperson)]

@[norm_projection] def chairsProjection : LegalModel.EnumerationProjection chairs :=
  chairsMap.statement .procedure "委员长"
    (prerequisites := ["常务委员会举行联组会议"])
    (decode := fun text => do
      let [p0, p1] := text.splitOn "；" | none
      let v0 ← chairsMap.decodeExact "主持联组会议" "常务委员会举行联组会议，由委员长主持" p0
      let v1 ← chairsMap.decodeExact "可以委托副委员长主持会议" "委员长可以委托副委员长主持会议" p1
      return v0 ++ v1)

/-- 第14条第2款。各组联合与分别联合为两条路径，后者每场至少两个组。 -/
@[legal_model, legal_non_action] inductive Format where
  | allGroups | separate
  deriving DecidableEq, Repr

@[legal_model] def formats : LegalModel (List Format) :=
  LegalModel.literal (family.source .amended2022 (.ordinary 14) "2"
    "联组会议可以由各组联合召开，也可以分别由两个以上的组联合召开。")
    "各组联合与分别联合为两条路径，后者每场至少两个组。" "限第14条第2款的联组会议相关程序。" [.allGroups, .separate]

@[legal_model] def formatsMap : LegalModel.EnumerationMapping formats :=
  formats.mapAtoms [
    ("联组会议可以由各组联合召开", .allGroups),
    ("也可以分别由两个以上的组联合召开", .separate)]

@[norm_projection] def formatsProjection : LegalModel.EnumerationProjection formats :=
  formatsMap.statement .permission "联组会议"
    (decode := fun text => do
      let [p0, p1] := text.splitOn "，" | none
      let v0 ← formatsMap.decodeExact "由各组联合召开" "联组会议可以由各组联合召开" p0
      let v1 ← formatsMap.decodeExact "或分别由两个以上的组联合召开" "也可以分别由两个以上的组联合召开" p1
      return v0 ++ v1)

/-- 已举行常委会会议时，检查一种会议形式是否列入常规安排或有按需召开的依据。 -/
@[legal_model] def convene : LegalModel (Meeting → FactStatus → FactStatus) :=
  LegalModel.literal forms.reading.source
    "全体会议和分组会议均须安排，只有联组会议另查需要。"
    "不从分组出现分歧推定联组需要。"
    (fun form need => match form with
      | .joint => need
      | .plenary | .group => .established)

theorem meeting_basis (m : Meeting) (need : FactStatus) :
    convene.expected m need = .established ↔ m ≠ .joint ∨ need = .established := by
  cases m <;> cases need <;> decide

/-- 当值表与实际主持人按同一身份编号核对。 -/
@[legal_model] def rotatingHost :
    LegalModel (Option (List Nat) → Option Nat → Option Nat → FactStatus) :=
  LegalModel.literal rotation.reading.source
    "主持人须在委员长会议确定的召集人中且是本次轮值者。"
    "核对一场分组会议，不自定若干名的数目、排序或轮换周期。"
    (fun designated turn actual => match actual with
      | none => .undetermined
      | some person =>
        let member := match designated with
          | none => FactStatus.undetermined
          | some ids => FactStatus.ofBool (ids.contains person)
        member.and (match turn with
          | none => .undetermined
          | some due => FactStatus.ofBool (decide (person = due))))
    (externalFacts := ["委员长会议确定的完整名单、按轮值安排本次应主持者、实际主持者。"])

theorem rotation_iff (ids : List Nat) (due actual : Nat) :
    rotatingHost.expected (some ids) (some due) (some actual) = .established ↔
      actual ∈ ids ∧ actual = due := by
  simp [rotatingHost, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

theorem wrong_turn (ids : Option (List Nat)) (due actual : Nat) (h : actual ≠ due) :
    rotatingHost.expected ids (some due) (some actual) = .negated := by
  simp [rotatingHost, LegalModel.literal, h, FactStatus.ofBool, FactStatus.and_negated]

/-- 限分组审议过程中。分别判断义务发生与已证实的履行缺口。 -/
@[legal_model] def reportDue : LegalModel ((Occasion → FactStatus) → FactStatus) :=
  LegalModel.literal alerts.reading.source
    "发生重大意见分歧或其他重要情况，任一即须报告。"
    "重大、重要由外部认定，普通意见不一致本身不足。"
    (fun evidence => (evidence .majorDifference).or (evidence .otherImportant))

@[legal_model] def reportGap :
    LegalModel ((Occasion → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal alerts.reading.source
    "已触发义务而召集人未向秘书长报告或报告不及时，才确认缺口。"
    "不设固定日数。未报告时无须先确定及时性。"
    (fun evidence delivered timely => (reportDue.expected evidence).and (delivered.and timely).not)

theorem report_gap_iff (e : Occasion → FactStatus) (sent timely : FactStatus) :
    reportGap.expected e sent timely = .established ↔
      (e .majorDifference = .established ∨ e .otherImportant = .established) ∧
      (sent = .negated ∨ timely = .negated) := by
  simp only [reportGap, reportDue, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem report_pending (e : Occasion → FactStatus) (h : e .otherImportant = .established) :
    reportDue.expected e = .established ∧
    reportGap.expected e .established .undetermined = .undetermined := by
  change (e .majorDifference).or (e .otherImportant) = _ ∧
    ((e .majorDifference).or (e .otherImportant)).and _ = _
  rw [h, FactStatus.or_established]
  decide

/-- 对同一版名单核对拟订与报审先后。定期调整另由外部按实际周期评价。 -/
@[legal_model] def rosterProcess :
    LegalModel ((RosterStep → FactStatus) → Option (Nat × Nat) → FactStatus) :=
  LegalModel.literal roster.reading.source
    "办事机构拟订后报秘书长审定，定期调整另行核对。"
    "序号是拟订和报审在完整事件流中的位置，同日也可先后完成。"
    (fun evidence order =>
      let ordered := match order with
        | none => FactStatus.undetermined
        | some (draft, submit) => FactStatus.ofBool (decide (draft < submit))
      FactStatus.all [evidence .officeDraft, evidence .secretaryReview,
        evidence .periodicAdjustment, ordered])
    (externalFacts := ["办事机构拟订、报秘书长审定及定期调整三项事实和事件顺序。"])

theorem roster_iff (e : RosterStep → FactStatus) (d s : Nat) :
    rosterProcess.expected e (some (d,s)) = .established ↔
      e .officeDraft = .established ∧ e .secretaryReview = .established ∧
      e .periodicAdjustment = .established ∧ d < s := by
  by_cases h : d < s <;>
    simp [rosterProcess, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff,
      h, FactStatus.ofBool]

/-- “分别”按单场核对。各组联合另核实际是否全体联合，不移植分别召开的数量条件。 -/
@[legal_model] def grouping :
    LegalModel (Format → FactStatus → Option (List Nat) → FactStatus) :=
  LegalModel.literal formats.reading.source
    "各组联合看是否各组共同召开；分别联合按每场不同组数核验两个以上。"
    "编号仅代表已核实的组。缺少完整记录与确认空名单分开。"
    (fun mode allTogether groups => match mode with
      | .allGroups => allTogether
      | .separate => match groups with
        | none => .undetermined
        | some ids => FactStatus.ofBool (decide (2 ≤ ids.eraseDups.length)))

@[legal_model] def preside : LegalModel (Option Chair → FactStatus → FactStatus) :=
  LegalModel.literal chairs.reading.source
    "委员长本人主持无需委托，副委员长主持另查委员长委托。"
    "只查这两种身份。身份未核或未能归入这两类时留待复核。"
    (fun host delegated => match host with
      | some .chairperson => .established
      | some .viceChairperson => delegated
      | none => .undetermined)

/-- 联组方案能否同时得到召开需要、组别组合与主持权限三方面的支持。 -/
@[legal_model] def jointPlan :
    LegalModel (FactStatus → Format → FactStatus → Option (List Nat) →
      Option Chair → FactStatus → FactStatus) :=
  LegalModel.literal formats.reading.source
    "联组的组织方式满足后，仍须分别核对实际需要及主持依据。"
    "限拟召开的这一场联组会议，不对决议效力下结论。"
    (fun need mode allTogether groups host delegated =>
      (convene.expected .joint need).and
        ((grouping.expected mode allTogether groups).and (preside.expected host delegated)))
    (methods := [.literal, .systematic])
    (supporting := [⟨forms.reading.source, .relatedProvision, "第12条按需召开。"⟩,
      ⟨chairs.reading.source, .relatedProvision, "第14条第1款主持及委托。"⟩])

theorem separate_vice_iff (need allTogether delegated : FactStatus) (ids : List Nat) :
    jointPlan.expected need .separate allTogether (some ids) (some .viceChairperson)
      delegated = .established ↔
    need = .established ∧ 2 ≤ ids.eraseDups.length ∧ delegated = .established := by
  simp [jointPlan, convene, grouping, preside, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff]

theorem all_chair_iff (need together delegated : FactStatus) (ids : Option (List Nat)) :
    jointPlan.expected need .allGroups together ids (some .chairperson) delegated = .established ↔
      need = .established ∧ together = .established := by
  simp [jointPlan, convene, grouping, preside, LegalModel.literal,
    FactStatus.and_eq_established_iff]

theorem single_group_fails (id : Nat) (need together delegated : FactStatus) (host : Option Chair) :
    jointPlan.expected need .separate together (some [id]) host delegated = .negated := by
  change need.and (FactStatus.negated.and _) = _
  rw [FactStatus.negated_and, FactStatus.and_negated]

theorem missing_groups (together delegated : FactStatus) :
    jointPlan.expected .established .separate together none (some .chairperson) delegated =
      .undetermined := by
  rfl

theorem vice_pending (ids : List Nat) (h : 2 ≤ ids.eraseDups.length) (together : FactStatus) :
    jointPlan.expected .established .separate together (some ids)
      (some .viceChairperson) .undetermined = .undetermined := by
  simp [jointPlan, convene, grouping, preside, LegalModel.literal, h, FactStatus.ofBool, FactStatus.established_and]

/-- 两种联组方式均核对需要和主持权限。各组联合不能豁免副委员长的委托。 -/
theorem joint_plan_status (need : FactStatus) (mode : Format) (together : FactStatus)
    (ids : Option (List Nat)) (host : Option Chair) (delegated : FactStatus) :
    jointPlan.expected need mode together ids host delegated =
      FactStatus.all [need,
        match mode, ids with
        | .allGroups, _ => together
        | .separate, none => .undetermined
        | .separate, some xs => FactStatus.ofBool (decide (2 ≤ xs.eraseDups.length)),
        match host with
        | some .chairperson => .established
        | some .viceChairperson => delegated
        | none => .undetermined] := by
  simp only [FactStatus.all, FactStatus.and_established]
  cases mode <;> cases ids <;> cases host with
  | none => rfl
  | some chair => cases chair <;> rfl

-- 无触发事由或已经及时报告可以排除履行缺口。证据不全不能直接排除。
example (e : Occasion → FactStatus) (sent timely : FactStatus) :
    (reportDue.expected e = .established ↔
      e .majorDifference = .established ∨ e .otherImportant = .established) ∧
    (reportDue.expected e = .negated ↔
      e .majorDifference = .negated ∧ e .otherImportant = .negated) ∧
    (reportGap.expected e sent timely = .negated ↔
      (e .majorDifference = .negated ∧ e .otherImportant = .negated) ∨
      (sent = .established ∧ timely = .established)) := by
  simp [reportGap, reportDue, LegalModel.literal, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

-- 名单或轮值缺证时，已确认的另一项不符仍有决定性。
example (ids : Option (List Nat)) (turn actual : Option Nat) :
    rotatingHost.expected ids turn actual =
      match actual with
      | none => .undetermined
      | some person => FactStatus.and
          (match ids with
           | none => .undetermined
           | some xs => FactStatus.ofBool (decide (person ∈ xs)))
          (match turn with
           | none => .undetermined
           | some due => FactStatus.ofBool (decide (person = due))) := by
  cases actual <;> cases ids <;> simp [rotatingHost, LegalModel.literal]

-- 顺序不明与已确认未先拟订分开处理。
example (e : RosterStep → FactStatus) (order : Option (Nat × Nat)) :
    rosterProcess.expected e order =
      FactStatus.all [e .officeDraft, e .secretaryReview, e .periodicAdjustment,
        match order with
        | none => .undetermined
        | some (d, s) => if s ≤ d then .negated else .established] := by
  cases order with
  | none => rfl
  | some pair =>
    obtain ⟨d,s⟩ := pair
    by_cases h : s ≤ d <;>
      simp [rosterProcess, LegalModel.literal, FactStatus.ofBool, ← Nat.not_le, h]

-- 未证实是否存在其他重要情况时，不因普通分歧和未报告推定已违规。
example : reportGap.expected (fun | .majorDifference => .negated | _ => .undetermined)
    .negated .undetermined = .undetermined ∧
    reportGap.expected (fun _ => .established) .established .negated = .established ∧
    reportGap.expected (fun _ => .established) .established .established = .negated := by decide

-- 同一分组审议中，轮值正确也不免除另行报告。普通分歧未达重大且无其他重要情况则不触发。
example : rotatingHost.expected (some [3, 5]) (some 5) (some 5) = .established ∧
    reportGap.expected (fun | .majorDifference => .established | _ => .undetermined)
      .negated .undetermined = .established ∧
    reportDue.expected (fun _ => .negated) = .negated := by decide

example : rotatingHost.expected (some [3, 5]) (some 5) (some 3) = .negated ∧
    rotatingHost.expected (some [3, 5]) (some 7) (some 7) = .negated ∧
    rotatingHost.expected none (some 5) (some 5) = .undetermined := by decide

example : rosterProcess.expected (fun _ => .established) (some (1,2)) = .established ∧
    rosterProcess.expected (fun _ => .established) (some (2,1)) = .negated ∧
    rosterProcess.expected (fun | .periodicAdjustment => .undetermined | _ => .established)
      (some (1,2)) = .undetermined := by decide

-- 组数与委托均已核实也不能替代召开需要。未核实主持身份时不能推定主持依据成立。
example :
    let plan := fun need host => jointPlan.expected need .separate .negated
      (some [1,2]) host .established
    plan .negated (some .viceChairperson) = .negated ∧
    plan .undetermined (some .viceChairperson) = .undetermined ∧
    plan .established none = .undetermined ∧
    jointPlan.expected .established .allGroups .undetermined none
      (some .chairperson) .negated = .undetermined := by decide

-- 两个不同组恰好合限，重复登记不能补足；同一副委员长的委托证据分三态。
example :
    let plan := fun ids => jointPlan.expected .established .separate .negated
      (some ids) (some .viceChairperson)
    plan [1,2] .established = .established ∧ plan [1,1] .established = .negated ∧
    plan [1,2] .negated = .negated ∧ plan [1,2] .undetermined = .undetermined ∧
    plan [1,2,3] .established = .established ∧ plan [] .undetermined = .negated := by decide

end CnLaw.Semantics.NpcscRules.GroupMeetings
