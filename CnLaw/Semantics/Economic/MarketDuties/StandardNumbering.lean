import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
《中华人民共和国标准化法》（2017-11-04 修订，2018-01-01 施行）
第24条、第42条。限改前后的同一标准分两次核对。逾期时只报告
条文所列措施及撤号标的缺口，不裁定无编号时能否单独公示。
-/

namespace CnLaw.Semantics.MarketDuties.StandardNumbering
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Requirement where
  | numberByRules
  | stateCouncilDepartmentSetsAndPublishesRules
  deriving DecidableEq, Repr

@[legal_model] def numbering : LegalModel (List Requirement) :=
  (⟨⟨.registered "cn_05_007", "2017-11-04", .ordinary 24, "1"⟩,
    "标准应当按照编号规则进行编号。标准的编号规则由国务院标准化行政主管部门制定并公布。"⟩ :
    LawSource.SourceText).literalModel
    "标准须按规则编号。"
    "第24条第1句适用于标准，不限于第42条的两类标准。"
    [.numberByRules]

@[legal_model] def numberingTerms : LegalModel.EnumerationMapping numbering :=
  numbering.mapAtoms [("标准应当按照编号规则进行编号", .numberByRules)]

@[norm_projection] def numberingProjection : LegalModel.EnumerationProjection numbering :=
  numberingTerms.statement .duty "标准制定者"
    (decode := numberingTerms.decodeWrapped "标准应当")
    (paragraphRelations := [.duty, .authority])
    (wrongActors := ["国务院标准化行政主管部门"])
    (variants := [((fun _ => "进行编号"), none)])

@[legal_model] def rulemaking : LegalModel (List Requirement) :=
  numbering.reading.source.literalModel
    "国务院标准化行政主管部门制定并公布编号规则。"
    "第24条第2句的职权归属。具体规则内容另核。"
    [.stateCouncilDepartmentSetsAndPublishesRules]

@[legal_model] def ruleTerms : LegalModel.EnumerationMapping rulemaking :=
  rulemaking.mapAtoms [("标准的编号规则由国务院标准化行政主管部门制定并公布",
    .stateCouncilDepartmentSetsAndPublishesRules)]

@[norm_projection] def ruleProjection : LegalModel.EnumerationProjection rulemaking :=
  ruleTerms.statement .authority "国务院标准化行政主管部门"
    (decode := ruleTerms.decodeExact "制定并公布标准的编号规则"
      "标准的编号规则由国务院标准化行政主管部门制定并公布")
    (paragraphRelations := [.duty, .authority])
    (wrongActors := ["省级人民政府标准化行政主管部门"])
    (variants := [((fun _ => "制定标准的编号规则"), none)])

/-- 查不到资料不同于查明从未编号。breachObjectUnknown 表示已证违规但标的存在性未明。 -/
@[legal_model, legal_non_action] inductive RecordState where
  | conforming
  | irregularNumber
  | noNumber
  | numberUnderReview
  | breachObjectUnknown
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第24条履行情况的合规对照，亦用于记录按期改正"] RecordState.conforming
attribute [legal_auxiliary "已核有号但不符规则，用于区分同一违反下的撤号标的"] RecordState.irregularNumber
attribute [legal_auxiliary "已查明没有编号，与有号但不合规则分别检验第42条的可执行性"] RecordState.noNumber
attribute [legal_auxiliary "已查到编号，尚待核验其是否符合规则"] RecordState.numberUnderReview
attribute [legal_auxiliary "已证未依法编号，仅缺有无号码的证据"] RecordState.breachObjectUnknown
attribute [legal_auxiliary "编号存在性及是否违反义务均未查清"] RecordState.unknown

@[legal_model] def breach : LegalModel (RecordState → FactStatus) :=
  numbering.reading.source.literalModel
    "未编号或编号不合规则均未履行编号义务。"
    "只核第24条第1句。已有号码而合规性待核时不认定违反。"
    (fun s => match s with
      | .conforming => .negated
      | .irregularNumber | .noNumber | .breachObjectUnknown => .established
      | .numberUnderReview | .unknown => .undetermined)
    (externalFacts := ["是否有编号及是否符合适用的编号规则"])

theorem breach_classification (s : RecordState) :
    (breach.expected s = .established ↔
      s = .noNumber ∨ s = .irregularNumber ∨ s = .breachObjectUnknown) ∧
    (breach.expected s = .negated ↔ s = .conforming) ∧
    (breach.expected s = .undetermined ↔ s = .unknown ∨ s = .numberUnderReview) := by
  cases s <;> decide

@[legal_model, legal_non_action] inductive Measure where
  | departmentOrdersCorrection
  | provincialOrHigherRevocation
  | platformPublication
  deriving DecidableEq, Repr

@[legal_model] def measures : LegalModel (List Measure) :=
  (⟨⟨.registered "cn_05_007", "2017-11-04", .ordinary 42, "1"⟩,
    "社会团体、企业未依照本法规定对团体标准或者企业标准进行编号的，由标准化行政主管部门责令限期改正；逾期不改正的，由省级以上人民政府标准化行政主管部门撤销相关标准编号，并在标准信息公共服务平台上公示。"⟩ :
    LawSource.SourceText).literalModel
    "标准化行政主管部门责令限期改正。逾期不改正的，省级以上人民政府标准化行政主管部门撤销相关标准编号并在标准信息公共服务平台上公示。"
    "第42条列出两个阶段，第二阶段两项并列，不推定已有编号。"
    [.departmentOrdersCorrection, .provincialOrHigherRevocation, .platformPublication]

@[legal_model] def measureTerms : LegalModel.EnumerationMapping measures :=
  measures.mapAtoms
    [("社会团体、企业未依照本法规定对团体标准或者企业标准进行编号的，由标准化行政主管部门责令限期改正",
       .departmentOrdersCorrection),
     ("逾期不改正的，由省级以上人民政府标准化行政主管部门撤销相关标准编号",
       .provincialOrHigherRevocation),
     ("并在标准信息公共服务平台上公示", .platformPublication)]

@[norm_projection] def measureProjection : LegalModel.EnumerationProjection measures :=
  measureTerms.statement .penalty "社会团体、企业"
    (decode := fun text => do
      let [first, later] := text.splitOn "；" | none
      let order ← measureTerms.decodeWrapped
        "社会团体、企业未依照本法规定对团体标准或者企业标准进行编号的，" "" first
      let [revocation, publication] := later.splitOn "，并" | none
      let revoke ← measureTerms.decode revocation
      let publish ← measureTerms.decodeWrapped "并" "" publication
      return order ++ revoke ++ publish)
    (prerequisites := ["未依照本法规定对团体标准或者企业标准进行编号"])
    (proceduralTiming := some "逾期不改正")
    (wrongActors := ["国务院有关行政主管部门"])
    (variants := [((fun _ => "由标准化行政主管部门责令限期改正"), none),
      ((fun _ => "由标准化行政主管部门责令限期改正；逾期不改正的，由市级以上人民政府标准化行政主管部门撤销相关标准编号，并在标准信息公共服务平台上公示"), none)])

/-- 第42条未规定统一日数。已核限令用同一时间轴的最后允许时点。 -/
@[legal_model, legal_non_action] inductive Order where
  | absent
  | verified (lastAllowed : Nat)
  | unresolved
  deriving DecidableEq, Repr

attribute [legal_auxiliary "查明没有有效限改令，用于排除逾期的对照"] Order.absent
attribute [legal_auxiliary "外部核定的个案末时点，第42条没有列出固定期限值"] Order.verified
attribute [legal_auxiliary "限改令效力或期限证据待核"] Order.unresolved

@[legal_model] def overdue : LegalModel (Order → Nat → FactStatus) :=
  measures.reading.source.literalModel
    "有有效限改令且核查时点严格晚于末时点才确认逾期。"
    "第42条后段。时间单位、送达、顺延与期限效力由外部核定。"
    (fun order now => match order with
      | .absent => .negated
      | .unresolved => .undetermined
      | .verified last => FactStatus.ofBool (decide (last < now)))
    (externalFacts := ["限改令及末时点", "核查时点"])

@[legal_model] structure File where
  /-- 已核为社会团体或企业，且本案涉及其相应的团体标准或企业标准。 -/
  inScope : FactStatus
  initial : RecordState
  order : Order
  now : Nat
  /-- 同一瑕疵连续未改时记录其状态，已按期改正用 conforming。
  逾期后补正和复发另案判断。 -/
  followUp : RecordState
  deriving DecidableEq, Repr

/-- 初段记是否应责令限改，不表示应重复下令。后段为条文触发，非执行结果。 -/
@[legal_model] def trigger : LegalModel (File → Measure → FactStatus) :=
  measures.reading.source.literalModel
    "先核适格主体及标准的编号违反。撤号与公示还须逾期未改。"
    "第42条两段分别输出。限改令的存在不替代对原违反的认定。"
    (fun f m =>
      let base := f.inScope.and (breach.expected f.initial)
      match m with
      | .departmentOrdersCorrection => base
      | .provincialOrHigherRevocation | .platformPublication =>
        (base.and (overdue.expected f.order f.now)).and (breach.expected f.followUp))
    (externalFacts := ["主体与标准归属", "原编号状态", "有效限改令与核查时间", "同一违反是否持续"])

@[legal_model, legal_non_action] inductive Target where
  | notTriggered
  | triggerPending
  | numberPresent
  | noObject
  | objectPending
  deriving DecidableEq, Repr

attribute [legal_auxiliary "撤号条件已被排除，无需检查标的"] Target.notTriggered
attribute [legal_auxiliary "撤号条件未查清，暂不作标的判断"] Target.triggerPending
attribute [legal_auxiliary "触发后查明有号，仅报告标的存在"] Target.numberPresent
attribute [legal_auxiliary "触发后查明无号，报告执行障碍，不增设免责条件"] Target.noObject
attribute [legal_auxiliary "触发后仍缺少编号存在性证据"] Target.objectPending

@[legal_model] def target : LegalModel (File → Target) :=
  measures.reading.source.literalModel
    "撤号条件已确立后，区分确有编号、没有编号与标的待核。"
    "第42条后段的执行前提检查。无号不推出免于公示或废止标准。"
    (fun f => match trigger.expected f .provincialOrHigherRevocation with
      | .negated => .notTriggered
      | .undetermined => .triggerPending
      | .established => match f.followUp with
        | .noNumber => .noObject
        | .breachObjectUnknown | .unknown => .objectPending
        | _ => .numberPresent)
    (externalFacts := ["复查时有无相关编号"])

theorem deadline_boundary (last now : Nat) :
    (overdue.expected (.verified last) now = .established ↔ last < now) ∧
    (overdue.expected (.verified last) now = .negated ↔ now ≤ last) := by
  change (FactStatus.ofBool (decide (last < now)) = _ ↔ _) ∧
    (FactStatus.ofBool (decide (last < now)) = _ ↔ _)
  by_cases h : last < now <;> simp [h, FactStatus.ofBool] <;> omega

theorem order_evidence (now : Nat) :
    overdue.expected .absent now = .negated ∧
    overdue.expected .unresolved now = .undetermined := by
  exact ⟨rfl, rfl⟩

theorem order_and_publication (f : File) :
    trigger.expected f .departmentOrdersCorrection =
      f.inScope.and (breach.expected f.initial) ∧
    trigger.expected f .platformPublication =
      trigger.expected f .provincialOrHigherRevocation := by
  exact ⟨rfl, rfl⟩

theorem escalation_iff (f : File) :
    (trigger.expected f .provincialOrHigherRevocation = .established ↔
      ((f.inScope = .established ∧ breach.expected f.initial = .established) ∧
        overdue.expected f.order f.now = .established) ∧
        breach.expected f.followUp = .established) ∧
    (trigger.expected f .provincialOrHigherRevocation = .negated ↔
      ((f.inScope = .negated ∨ breach.expected f.initial = .negated) ∨
        overdue.expected f.order f.now = .negated) ∨
        breach.expected f.followUp = .negated) := by
  change (((f.inScope.and (breach.expected f.initial)).and
    (overdue.expected f.order f.now)).and (breach.expected f.followUp) = _ ↔ _) ∧
    (((f.inScope.and (breach.expected f.initial)).and
    (overdue.expected f.order f.now)).and (breach.expected f.followUp) = _ ↔ _)
  simp only [FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, and_self]

theorem target_status (f : File) :
    (target.expected f = .notTriggered ↔
      trigger.expected f .provincialOrHigherRevocation = .negated) ∧
    (target.expected f = .triggerPending ↔
      trigger.expected f .provincialOrHigherRevocation = .undetermined) ∧
    (target.expected f = .objectPending ↔
      trigger.expected f .provincialOrHigherRevocation = .established ∧
      f.followUp = .breachObjectUnknown) ∧
    (target.expected f = .numberPresent ↔
      trigger.expected f .provincialOrHigherRevocation = .established ∧
      f.followUp = .irregularNumber) := by
  unfold target LawSource.SourceText.literalModel LegalModel.literal
  dsimp only
  cases h : trigger.expected f .provincialOrHigherRevocation with
  | negated | undetermined => simp
  | established =>
    have hs := (breach_classification f.followUp).1.mp (((escalation_iff f).1.mp h).2)
    rcases hs with hs | hs | hs <;> rw [hs] <;> decide

theorem missing_object_iff (f : File) :
    target.expected f = .noObject ↔
      trigger.expected f .provincialOrHigherRevocation = .established ∧
      f.followUp = .noNumber := by
  unfold target LawSource.SourceText.literalModel LegalModel.literal
  dsimp only
  cases trigger.expected f .provincialOrHigherRevocation <;> cases f.followUp <;> decide

theorem never_numbered (last now : Nat) :
    let f : File := ⟨.established, .noNumber, .verified last, now, .noNumber⟩
    target.expected f = .noObject ↔ last < now := by
  intro f
  rw [missing_object_iff, (escalation_iff f).1]
  simp [f, (deadline_boundary last now).1, show breach.expected .noNumber = .established by rfl]

/-- 任意末时点之后，查明从未编号、改编了违规号、只知违反与未查清违反
分别产生不同输出。 -/
theorem follow_up_partition (last now : Nat) (late : last < now) (s : RecordState) :
    target.expected ⟨.established, .noNumber, .verified last, now, s⟩ =
      match s with
      | .conforming => .notTriggered
      | .irregularNumber => .numberPresent
      | .noNumber => .noObject
      | .breachObjectUnknown => .objectPending
      | .unknown | .numberUnderReview => .triggerPending := by
  have h := (deadline_boundary last now).1.mpr late
  let f : File := ⟨.established, .noNumber, .verified last, now, s⟩
  have ht : trigger.expected f .provincialOrHigherRevocation = breach.expected s := by
    change FactStatus.and (.and .established (overdue.expected (.verified last) now)) (breach.expected s) = _
    rw [h]
    cases s <;> rfl
  change target.expected f = _
  unfold target LawSource.SourceText.literalModel LegalModel.literal
  simp only [ht]
  cases s <;> rfl

example : numberingProjection.decode "按照编号规则进行编号" = some numbering.expected ∧
    ruleProjection.decode "制定并公布标准的编号规则" = some rulemaking.expected ∧
    ruleProjection.decode "制定标准的编号规则" = none := by decide

example : trigger.expected ⟨.negated, .noNumber, .verified 10, 11, .noNumber⟩
    .departmentOrdersCorrection = .negated ∧
    trigger.expected ⟨.undetermined, .noNumber, .verified 10, 11, .noNumber⟩
    .platformPublication = .undetermined ∧
    trigger.expected ⟨.established, .conforming, .verified 10, 11, .noNumber⟩
    .platformPublication = .negated := by decide

example : target.expected ⟨.established, .noNumber, .verified 10, 10, .noNumber⟩ =
    .notTriggered := by decide

example : target.expected ⟨.established, .noNumber, .verified 10, 11, .irregularNumber⟩ =
    .numberPresent := by decide

example : target.expected ⟨.established, .noNumber, .verified 10, 11, .breachObjectUnknown⟩ =
    .objectPending := by decide

example : target.expected ⟨.established, .noNumber, .verified 10, 11, .numberUnderReview⟩ =
    .triggerPending := by decide

example : target.expected ⟨.undetermined, .noNumber, .unresolved, 11, .conforming⟩ =
    .notTriggered := by decide

example : target.expected ⟨.established, .noNumber, .absent, 11, .noNumber⟩ =
    .notTriggered := by decide

example : target.expected ⟨.established, .noNumber, .unresolved, 11, .noNumber⟩ =
    .triggerPending := by decide

end CnLaw.Semantics.MarketDuties.StandardNumbering
