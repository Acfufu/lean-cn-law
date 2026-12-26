import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 招标投标法第43、55、64条：定标前谈判与无效后的处理
2017-12-27 修正，2017-12-28 起施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_1f79dd79321441a0831f3aed697b4535.html
限本法这些规定适用的同一项目。投标人身份、谈判性质、项目范围、结果影响和
其他无效依据由外部核定。第39条的评标委员会澄清要求本身不充当招标人谈判。
-/

namespace CnLaw.Semantics.BiddingNegotiation
open CnLaw CnLaw.Organization

@[legal_source] def art43 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-27", 43, "1"⟩
  quotation := "在确定中标人前，招标人不得与投标人就投标价格、投标方案等实质性内容进行谈判。"

@[legal_source] def art55p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-27", 55, "1"⟩
  quotation := "依法必须进行招标的项目，招标人违反本法规定，与投标人就投标价格、投标方案等实质性内容进行谈判的，给予警告，对单位直接负责的主管人员和其他直接责任人员依法给予处分。"

@[legal_source] def art55p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-27", 55, "2"⟩
  quotation := "前款所列行为影响中标结果的，中标无效。"

@[legal_source] def art64 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-27", 64, "1"⟩
  quotation := "依法必须进行招标的项目违反本法规定，中标无效的，应当依照本法规定的中标条件从其余投标人中重新确定中标人或者依照本法重新进行招标。"

/-- 同一谈判事件和定标时刻的比较。无法判定先后单列。 -/
@[legal_model, legal_non_action] inductive Timing where
  | before | simultaneous | after | unknown
  deriving DecidableEq

attribute [legal_auxiliary "用于排除严格先于定标的同刻对照"] Timing.simultaneous
attribute [legal_auxiliary "用于排除严格先于定标的事后对照"] Timing.after
attribute [legal_auxiliary "记录不足以确定事件先后"] Timing.unknown

/-- 所涉事项可并存。其他事项须另查实质性。 -/
@[legal_model] structure Contact where
  timing : Timing
  tendererNegotiatedWithBidder : FactStatus
  price : FactStatus
  proposal : FactStatus
  otherMaterial : FactStatus

@[legal_model] def breach : LegalModel (Contact → FactStatus) :=
  LegalModel.literal art43 "招标人在定标前与投标人谈判任一实质事项即违反禁令"
    "仅判断第43条。相同时刻不属前，记录精度不足不能当作同时。" fun x =>
      let early : FactStatus := match x.timing with
        | .before => .established
        | .unknown => .undetermined
        | .simultaneous | .after => .negated
      early.and (x.tendererNegotiatedWithBidder.and
        (x.price.or (x.proposal.or x.otherMaterial)))

/-- 对一个人的两种直接责任资格分别核查。 -/
@[legal_model] structure Responsibility where
  directSupervisor : FactStatus
  otherDirect : FactStatus

@[legal_model] def warning : LegalModel (FactStatus → Contact → FactStatus) :=
  LegalModel.literal art55p1 "必须招标且违反谈判禁令时给予警告"
    "本款违反本法规定按第43条判断，无须证明影响中标结果。"
    (fun mandatory x => mandatory.and (breach.expected x))
    (supporting := [.related art43 "识别本款所指违法谈判"])

@[legal_model] def discipline : LegalModel (FactStatus → Contact → Responsibility → FactStatus) :=
  warning.withExpected (fun mandatory x r => (warning.expected mandatory x).and
    (r.directSupervisor.or r.otherDirect))
    (conclusion := "对单位直接负责的主管人员和其他直接责任人员依法处分")
    (scopeNote := "共用警告的行为要件，不要求已经实施警告，不决定处分种类。")

@[legal_model] def invalid : LegalModel (FactStatus → Contact → FactStatus → FactStatus) :=
  LegalModel.literal art55p2 "前款行为影响中标结果才由本款导致中标无效"
    "结果影响另证，不从处分对象或警告是否执行推断。"
    (fun mandatory x impact => (warning.expected mandatory x).and impact)
    (supporting := [.related art55p1 "前款的主体及项目限制", .related art43 "违法谈判"])

@[legal_model] def recovery : LegalModel (FactStatus → Contact → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art64 "必须招标项目因违反本法中标无效即须依法另选或重招"
    "otherGround 指其他违反本法导致中标无效的根据，不能只填其他违法或单纯无效。"
    (fun mandatory x impact otherGround =>
      (invalid.expected mandatory x impact).or (mandatory.and otherGround))
    (supporting := [.related art55p2 "谈判导致中标无效的一条路径"])

/-- 已采取的处理。另选须同时查来源与法定中标条件，重招须查是否依法。 -/
@[legal_model, legal_non_action] inductive Response where
  | replacement (remaining meetsAwardConditions : FactStatus)
  | newTender (underThisLaw : FactStatus)
  | neither
  | unknown
  deriving DecidableEq

attribute [legal_auxiliary "已查明两种处理均未采取的反面输入"] Response.neither
attribute [legal_auxiliary "尚不能确定采取何种处理"] Response.unknown

@[legal_model] def fulfillment : LegalModel (Response → FactStatus) :=
  LegalModel.literal art64 "两条处理路径择一履行"
    "在义务已触发时检查所采用的路径。不推定另选优先，也不由排名推出满足条件。" fun
      | .replacement remaining qualified => remaining.and qualified
      | .newTender lawful => lawful
      | .neither => .negated
      | .unknown => .undetermined

example (t : Timing) (n : FactStatus) :
    breach.expected ⟨t, n, .established, .negated, .negated⟩ =
      match t with
      | .before => n
      | .after | .simultaneous => .negated
      | .unknown => if n = .negated then .negated else .undetermined := by
  cases t <;> cases n <;> rfl

theorem breach_iff (x : Contact) :
    breach.expected x = .established ↔ x.timing = .before ∧
      x.tendererNegotiatedWithBidder = .established ∧
      (x.price = .established ∨ x.proposal = .established ∨ x.otherMaterial = .established) := by
  cases x with
  | mk t n p s o =>
    cases t <;> simp [breach, LegalModel.literal, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem breach_negated_iff (x : Contact) :
    breach.expected x = .negated ↔
      x.timing = .after ∨ x.timing = .simultaneous ∨
      x.tendererNegotiatedWithBidder = .negated ∨
      (x.price = .negated ∧ x.proposal = .negated ∧ x.otherMaterial = .negated) := by
  cases x with
  | mk t n p s o =>
    cases t <;> simp [breach, LegalModel.literal, FactStatus.and_eq_negated_iff,
      FactStatus.or_eq_negated_iff]

theorem discipline_iff (m : FactStatus) (x : Contact) (r : Responsibility) :
    discipline.expected m x r = .established ↔
      (m = .established ∧ breach.expected x = .established) ∧
      (r.directSupervisor = .established ∨ r.otherDirect = .established) := by
  simp only [discipline, LegalModel.withExpected, warning, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem impact_controls_invalidity (m : FactStatus) (x : Contact)
    (h : warning.expected m x = .established) (impact : FactStatus) :
    invalid.expected m x impact = impact := by
  change (warning.expected m x).and impact = impact
  rw [h]
  cases impact <;> rfl

/-- 第55条两款共用项目与违法行为要件，处分对象与结果影响各自判断。 -/
theorem consequences_eq (m impact : FactStatus) (x : Contact) (r : Responsibility) :
    warning.expected m x = m.and (breach.expected x) ∧
    discipline.expected m x r = (m.and (breach.expected x)).and
      (r.directSupervisor.or r.otherDirect) ∧
    invalid.expected m x impact = (m.and (breach.expected x)).and impact :=
  ⟨rfl, rfl, rfl⟩

/-- 两种无效根据共用必须招标这一限制，包括项目性质待核的情形。 -/
theorem recovery_eq (m impact other : FactStatus) (x : Contact) :
    recovery.expected m x impact other = m.and (((breach.expected x).and impact).or other) := by
  change ((m.and (breach.expected x)).and impact).or (m.and other) = _
  cases breach.expected x <;> cases m <;> cases impact <;> cases other <;> rfl

theorem recovery_iff (m impact other : FactStatus) (x : Contact) :
    recovery.expected m x impact other = .established ↔
      m = .established ∧ ((breach.expected x = .established ∧ impact = .established) ∨
        other = .established) := by
  simp only [recovery_eq, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem fulfillment_iff (r : Response) :
    fulfillment.expected r = .established ↔
      r = .replacement .established .established ∨ r = .newTender .established := by
  cases r <;> simp [fulfillment, LegalModel.literal, FactStatus.and_eq_established_iff]

theorem fulfillment_negated_iff (r : Response) :
    fulfillment.expected r = .negated ↔
      match r with
      | .replacement a b => a = .negated ∨ b = .negated
      | .newTender lawful => lawful = .negated
      | .neither => True
      | .unknown => False := by
  cases r <;> simp [fulfillment, LegalModel.literal, FactStatus.and_eq_negated_iff]

example :
    let x : Contact := ⟨.before, .established, .established, .negated, .negated⟩
    breach.expected x = .established ∧ warning.expected .negated x = .negated ∧
    warning.expected .established x = .established ∧
    invalid.expected .established x .negated = .negated ∧
    recovery.expected .established x .undetermined .negated = .undetermined ∧
    recovery.expected .established x .undetermined .established = .established ∧
    recovery.expected .established x .established .negated = .established := by decide

example :
    let x : Contact := ⟨.unknown, .established, .negated, .negated, .established⟩
    breach.expected x = .undetermined ∧
    breach.expected { x with timing := .simultaneous } = .negated ∧
    discipline.expected .established { x with timing := .before }
      ⟨.negated, .established⟩ = .established ∧
    fulfillment.expected (.replacement .negated .established) = .negated ∧
    fulfillment.expected (.replacement .established .undetermined) = .undetermined ∧
    fulfillment.expected (.newTender .established) = .established := by decide

/-- 第43条明定的时点范围。 -/
@[legal_model] def prohibitedTiming : LegalModel (List Timing) :=
  breach.withExpected [.before] (conclusion := "禁令的时间条件限于确定中标人前")

@[legal_model] def timingMap : LegalModel.EnumerationMapping prohibitedTiming :=
  prohibitedTiming.mapSingleExplicit "在确定中标人前" [.before]

/-- 第64条两种满足法定要求的履行事实。 -/
@[legal_model] def compliantResponses : LegalModel (List Response) :=
  fulfillment.withExpected [.replacement .established .established, .newTender .established]

@[legal_model] def responseMap : LegalModel.EnumerationMapping compliantResponses :=
  compliantResponses.mapEntries [
    ("依照本法规定的中标条件从其余投标人中重新确定中标人", [.replacement .established .established]),
    ("依照本法重新进行招标", [.newTender .established])]

example (r : Response) : fulfillment.expected r = .established ↔ r ∈ compliantResponses.expected := by
  rw [fulfillment_iff]
  simp [compliantResponses, LegalModel.withExpected]

/-- 对照四款抽取记录的规范成分。 -/
@[legal_model, legal_non_action] inductive Facet where
  | temporalLimit | materialTalks | unitWarning | supervisorLiability | otherLiability
  | awardInvalidity | remainingQualified | lawfulRetender
  deriving DecidableEq

@[legal_model] def prohibitionClause : LegalModel (List Facet) :=
  breach.withExpected [.temporalLimit, .materialTalks]

@[legal_model] def prohibitionMap : LegalModel.EnumerationMapping prohibitionClause :=
  prohibitionClause.mapEntries [("在确定中标人前", [.temporalLimit]),
    ("招标人不得与投标人就投标价格、投标方案等实质性内容进行谈判", [.materialTalks])]

@[norm_projection] def prohibitionProjection : LegalModel.EnumerationProjection prohibitionClause :=
  prohibitionMap.statement .prohibition "招标人"
    (decode := prohibitionMap.decodeParts "，" ["", "招标人"])
    (prerequisites := ["在确定中标人前"])

@[legal_model] def sanctionsClause : LegalModel (List Facet) :=
  discipline.withExpected [.unitWarning, .supervisorLiability, .otherLiability]
    (conclusion := "违反禁令的招标人受警告，两类直接责任人员受处分")

@[legal_model] def sanctionsMap : LegalModel.EnumerationMapping sanctionsClause :=
  sanctionsClause.mapEntries [
    ("依法必须进行招标的项目，招标人违反本法规定，与投标人就投标价格、投标方案等实质性内容进行谈判的，给予警告", [.unitWarning]),
    ("对单位直接负责的主管人员和其他直接责任人员依法给予处分", [.supervisorLiability, .otherLiability])]

-- N 的 cond 只录谈判事项。保留完整违法前提，不能把谈判本身当成违反本法。
@[norm_projection] def sanctionsProjection : LegalModel.EnumerationProjection sanctionsClause :=
  sanctionsMap.statement .penalty "依法必须进行招标的项目的招标人"
    (variants := [(fun _ => "给予警告，对单位直接负责的主管人员依法给予处分", none)])
    (wrongStatements := ["给予警告"])
    (decode := sanctionsMap.decodeHeadTail "，"
      "依法必须进行招标的项目，招标人违反本法规定，与投标人就投标价格、投标方案等实质性内容进行谈判的，")
    (prerequisites := ["与投标人就投标价格、投标方案等实质性内容进行谈判"])

@[legal_model] def effectClause : LegalModel (List Facet) :=
  invalid.withExpected [.awardInvalidity]

@[legal_model] def effectMap : LegalModel.EnumerationMapping effectClause :=
  effectClause.mapSingleExplicit "前款所列行为影响中标结果的，中标无效" [.awardInvalidity]

@[norm_projection] def effectProjection : LegalModel.EnumerationProjection effectClause :=
  effectMap.statement .effect "依法必须进行招标的项目的招标人"
    (decode := effectMap.decodeWrapped "前款所列行为影响中标结果的，")
    (prerequisites := ["前款所列行为影响中标结果"])

@[legal_model] def remedyClause : LegalModel (List Facet) :=
  recovery.withExpected [.remainingQualified, .lawfulRetender]

@[legal_model] def remedyMap : LegalModel.EnumerationMapping remedyClause :=
  remedyClause.mapEntries [
    ("依法必须进行招标的项目违反本法规定，中标无效的，应当依照本法规定的中标条件从其余投标人中重新确定中标人", [.remainingQualified]),
    ("或者依照本法重新进行招标", [.lawfulRetender])]

@[norm_projection] def remedyProjection : LegalModel.EnumerationProjection remedyClause :=
  remedyMap.statement .duty "依法必须进行招标的项目招标人"
    (variants := [(fun _ => "依照本法规定的中标条件从其余投标人中重新确定中标人并且依照本法重新进行招标", none)])
    (wrongStatements := ["依照本法规定的中标条件从其余投标人中重新确定中标人"])
    (decode := fun text =>
      let pre := "依法必须进行招标的项目违反本法规定，中标无效的，应当"
      remedyMap.decodeParts "或者" [pre, "或者"] text <|> remedyMap.decodeWrapped pre "" text)
    (prerequisites := ["依法必须进行招标的项目违反本法规定", "中标无效"])

/-- 无其他无效根据且警告要件成立，待核影响贯穿到第64条。 -/
theorem unresolved_recovery (m : FactStatus) (x : Contact)
    (h : warning.expected m x = .established) :
    recovery.expected m x .undetermined .negated = .undetermined := by
  change (invalid.expected m x .undetermined).or (m.and .negated) = _
  rw [impact_controls_invalidity m x h]
  cases m <;> rfl

example :
    let x : Contact := ⟨.before, .established, .negated, .established, .negated⟩
    discipline.expected .established x ⟨.established, .negated⟩ = .established ∧
    discipline.expected .established x ⟨.negated, .negated⟩ = .negated ∧
    fulfillment.expected (.replacement .established .established) = .established ∧
    fulfillment.expected (.newTender .negated) = .negated ∧
    fulfillment.expected .unknown = .undetermined ∧
    fulfillment.expected (.newTender .undetermined) = .undetermined ∧
    fulfillment.expected (.replacement .undetermined .established) = .undetermined ∧
    fulfillment.expected (.replacement .established .negated) = .negated ∧
    fulfillment.expected (.replacement .undetermined .undetermined) = .undetermined ∧
    fulfillment.expected (.replacement .negated .undetermined) = .negated ∧
    fulfillment.expected .neither = .negated := by decide

end CnLaw.Semantics.BiddingNegotiation
