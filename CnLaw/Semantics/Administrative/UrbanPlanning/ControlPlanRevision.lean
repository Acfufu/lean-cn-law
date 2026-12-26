import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Administrative.PlanSubmission.Participation

/-!
# 《中华人民共和国城乡规划法》控制性详细规划修改与报批
2019-04-23 第二次修正并施行。https://www.mee.gov.cn/ywgz/fgbz/fl/201906/t20190605_705768.shtml

对同一轮已进入事后核查的修改，分查编制前同意、修改前置事项与报批备案。
顺位按可证实的事件先后编号，不是日期。未核或冲突用 pending，确证未发生才用 absent。
-/

namespace CnLaw.Semantics.UrbanPlanning.ControlPlanRevision

open CnLaw CnLaw.Organization
open CnLaw.Semantics.PlanSubmission.Participation (Route Draft participation villageChecks)

/-- 城市、一般镇、县政府所在地镇分别对应三组机关与程序。 -/
@[legal_model, legal_non_action] inductive Track where
  | city | ordinaryTown | countySeat
  deriving DecidableEq, Repr

@[legal_model] def city : LegalModel (List Track) :=
  LegalModel.literal ⟨⟨.registered "cn_04_050", "2019-04-23", 19, "1"⟩,
    "城市人民政府城乡规划主管部门根据城市总体规划的要求，组织编制城市的控制性详细规划，经本级人民政府批准后，报本级人民代表大会常务委员会和上一级人民政府备案。"⟩
    "城市规划主管部门依城市总体规划组织编制，本级政府批准后分报两机关备案。"
    "限城市控制性详细规划。" [.city]

@[legal_model] def towns : LegalModel (List Track) :=
  LegalModel.literal ⟨⟨.registered "cn_04_050", "2019-04-23", 20, "1"⟩,
    "镇人民政府根据镇总体规划的要求，组织编制镇的控制性详细规划，报上一级人民政府审批。县人民政府所在地镇的控制性详细规划，由县人民政府城乡规划主管部门根据镇总体规划的要求组织编制，经县人民政府批准后，报本级人民代表大会常务委员会和上一级人民政府备案。"⟩
    "一般镇由镇政府组织编制并报上一级审批。县政府所在地镇依第二句适用县级程序。"
    "两种镇均依据镇总体规划。一般镇只核本条明列的报批要求。" [.ordinaryTown, .countySeat]

@[legal_model] def cityMap : LegalModel.EnumerationMapping city :=
  city.mapSingle "城市人民政府城乡规划主管部门根据城市总体规划的要求，组织编制城市的控制性详细规划，经本级人民政府批准后，报本级人民代表大会常务委员会和上一级人民政府备案"

@[norm_projection] def cityProjection : LegalModel.EnumerationProjection city :=
  cityMap.statement .procedure "城市人民政府城乡规划主管部门"
    (decode := cityMap.decodeWrapped "城市人民政府城乡规划主管部门")

@[legal_model] def townMap : LegalModel.EnumerationMapping towns :=
  towns.mapAtoms
    [("镇人民政府根据镇总体规划的要求，组织编制镇的控制性详细规划，报上一级人民政府审批", .ordinaryTown),
     ("县人民政府所在地镇的控制性详细规划，由县人民政府城乡规划主管部门根据镇总体规划的要求组织编制，经县人民政府批准后，报本级人民代表大会常务委员会和上一级人民政府备案", .countySeat)]

@[norm_projection] def townProjection : LegalModel.EnumerationProjection towns :=
  townMap.statement .procedure "镇人民政府、县人民政府城乡规划主管部门"
    (decode := townMap.decodeHeadTail "；" "")
    (wrongStatements := ["镇人民政府根据镇总体规划的要求，组织编制镇的控制性详细规划，报上一级人民政府审批"])

/-- 事件顺位相等表示确证同时。只知同日而未明先后的，顺位待核。 -/
@[legal_auxiliary "核查事件是否发生及其顺位的证据状态，不是法定列举。"] inductive Event where
  | absent | pending | occurred (order : Nat)
  deriving DecidableEq, Repr

@[legal_auxiliary "比较两个必要事件的严格先后，不推断未查明的顺位。"]
def precedes : Event → Event → FactStatus
  | .absent, _ | _, .absent => .negated
  | .occurred i, .occurred j => FactStatus.ofBool (decide (i < j))
  | _, _ => .undetermined

@[legal_auxiliary "只刻画两项事件的严格先后三态，不涉及机关或法定程序。由双备案定理用于核对待核顺位。"]
theorem precedes_status (a b : Event) :
    precedes a b = (match a, b with
      | .absent, _ | _, .absent => .negated
      | .pending, _ | _, .pending => .undetermined
      | .occurred i, .occurred j => if i < j then .established else .negated) := by
  cases a <;> cases b <;> simp [precedes, FactStatus.ofBool]
  case occurred.occurred i j => by_cases h : i < j <;> simp [h]

/-- 本级按城市或县分别取证。备案取向对应机关报备的行为顺位。 -/
@[legal_model] structure LocalRecord where
  byPlanningDepartment : FactStatus
  governmentApproval : Event
  standingCommitteeFiling : Event
  higherGovernmentFiling : Event
  deriving DecidableEq, Repr

@[legal_model] def localCheck : LegalModel (LocalRecord → FactStatus) :=
  LegalModel.literal city.reading.source
    "组织编制机关须匹配，两处报备均须在本级政府批准之后。"
    "城市用市级记录，县政府所在地镇用县级记录。只核已完成程序，不从尚未备案推断逾期。"
    (fun r => r.byPlanningDepartment.and
      ((precedes r.governmentApproval r.standingCommitteeFiling).and
       (precedes r.governmentApproval r.higherGovernmentFiling)))
    (supporting := [towns.asRelatedSupport "第20条第二句具有同样的批准后双备案要求。"])

theorem local_status (r : LocalRecord) :
    localCheck.expected r = r.byPlanningDepartment.and
      ((precedes r.governmentApproval r.standingCommitteeFiling).and
       (precedes r.governmentApproval r.higherGovernmentFiling)) := rfl

theorem dual_filing_iff (a b c : Nat) (d : FactStatus) :
    localCheck.expected ⟨d, .occurred a, .occurred b, .occurred c⟩ = .established ↔
      d = .established ∧ a < b ∧ a < c := by
  simp only [local_status, FactStatus.and_eq_established_iff, precedes_status]
  by_cases h : a < b <;> by_cases k : a < c <;> simp [h, k]

/-- 编制主体已核实，一处备案已证在批准后，另一处待核时，两种情形均待定。 -/
theorem one_filing_pending (a b : Nat) (h : a < b) :
    localCheck.expected ⟨.established, .occurred a, .pending, .occurred b⟩ = .undetermined ∧
    localCheck.expected ⟨.established, .occurred a, .occurred b, .pending⟩ = .undetermined := by
  simp [local_status, precedes_status, h, FactStatus.and]

theorem one_filing_missing (r : LocalRecord) :
    localCheck.expected { r with standingCommitteeFiling := .absent } = .negated ∧
    localCheck.expected { r with higherGovernmentFiling := .absent } = .negated := by
  simp only [local_status, FactStatus.and_eq_negated_iff]
  cases r.governmentApproval <;> simp [precedes]

/-- 地点待核时保留两条独立路径。只在两个候选结果一致时给出该共同结果。 -/
@[legal_model] def townCheck : LegalModel (FactStatus → Route → LocalRecord → FactStatus) :=
  LegalModel.literal towns.reading.source
    "县政府所在地镇专用县级程序，一般镇查镇政府组织编制和报上一级审批。"
    "所在地是待查事实。不得用镇政府组织编制拼接县级备案。"
    (fun seat t c =>
      let ordinary := t.organized.and t.sentUp
      let special := localCheck.expected c
      match seat with
      | .established => special
      | .negated => ordinary
      | .undetermined => if special = ordinary then special else .undetermined)

/-- 所在地不明时，只有两路都否定才能判定未满足。 -/
theorem town_status (s : FactStatus) (t : Route) (c : LocalRecord) :
    let regular := t.organized.and t.sentUp
    let county := localCheck.expected c
    townCheck.expected s t c = (match s with
      | .established => county
      | .negated => regular
      | .undetermined => if regular = county then regular else .undetermined) := by
  cases s
  · rfl
  · rfl
  · change (if localCheck.expected c = t.organized.and t.sentUp then localCheck.expected c
      else FactStatus.undetermined) = _
    split <;> simp_all [eq_comm]

theorem seat_priority (t : Route) (c : LocalRecord) :
    townCheck.expected .established t c = localCheck.expected c ∧
    (townCheck.expected .negated t c = .established ↔
      t.organized = .established ∧ t.sentUp = .established) := by
  exact ⟨rfl, FactStatus.and_eq_established_iff _ _⟩

theorem uncertain_seat (t : Route) (c : LocalRecord) :
    townCheck.expected .undetermined t c = .established ↔
      localCheck.expected c = .established ∧
      t.organized = .established ∧ t.sentUp = .established := by
  change (if localCheck.expected c = t.organized.and t.sentUp then localCheck.expected c
    else FactStatus.undetermined) = .established ↔ _
  rw [← FactStatus.and_eq_established_iff]
  split <;> grind

example (n : Nat) :
    let county : LocalRecord := ⟨.established, .occurred n, .occurred n, .occurred (n+1)⟩
    let regular : Route := ⟨.established, .established⟩
    townCheck.expected .negated regular county = .established ∧
    townCheck.expected .established regular county = .negated ∧
    townCheck.expected .undetermined regular county = .undetermined := by
  simp [LegalModel.literal, townCheck, localCheck, precedes, FactStatus.ofBool, FactStatus.and]

/-- 第48条第1款的控规核查项目。 -/
@[legal_model, legal_non_action] inductive Checkpoint where
  | necessity | affectedParties | specialReport | priorConsent
  | renewedSubmission | masterFirst
  deriving DecidableEq, Repr

@[legal_model] def preparation : LegalModel (List Checkpoint) :=
  LegalModel.literal ⟨⟨.registered "cn_04_050", "2019-04-23", 48, "1"⟩,
    "修改控制性详细规划的，组织编制机关应当对修改的必要性进行论证，征求规划地段内利害关系人的意见，并向原审批机关提出专题报告"⟩
    "三项工作并列，均须核查。" "征求意见不等于取得全体同意。"
    [.necessity, .affectedParties, .specialReport]

@[legal_model] def preparationMap : LegalModel.EnumerationMapping preparation :=
  preparation.mapAtoms
    [("修改控制性详细规划的，组织编制机关应当对修改的必要性进行论证", .necessity),
     ("征求规划地段内利害关系人的意见", .affectedParties),
     ("并向原审批机关提出专题报告", .specialReport)]

@[norm_projection] def preparationProjection : LegalModel.EnumerationProjection preparation :=
  preparationMap.statement .duty "组织编制机关"
    (decode := preparationMap.decodeHeadTail "，" "修改控制性详细规划的，组织编制机关应当")
    (prerequisites := ["修改控制性详细规划的"])

@[legal_model] def consent : LegalModel (List Checkpoint) :=
  LegalModel.literal ⟨⟨.registered "cn_04_050", "2019-04-23", 48, "1"⟩,
    "经原审批机关同意后，方可编制修改方案"⟩
    "同意须先于编制修改方案。" "只核原审批机关对本次修改的同意。" [.priorConsent]

@[legal_model] def consentMap : LegalModel.EnumerationMapping consent :=
  consent.mapSingle "经原审批机关同意后，方可编制修改方案"

@[norm_projection] def consentProjection : LegalModel.EnumerationProjection consent :=
  consentMap.statement .procedure "组织编制机关" (prerequisites := ["修改控制性详细规划的"])

@[legal_model] def resubmit : LegalModel (List Checkpoint) :=
  LegalModel.literal ⟨⟨.registered "cn_04_050", "2019-04-23", 48, "1"⟩,
    "修改后的控制性详细规划，应当依照本法第十九条、第二十条规定的审批程序报批"⟩
    "修改后按相应控规路径报批。" "原审批机关先前同意不能替代本轮报批。" [.renewedSubmission]
    (supporting := [city.asRelatedSupport "城市路径。", towns.asRelatedSupport "镇的两种路径。"])

@[legal_model] def resubmitMap : LegalModel.EnumerationMapping resubmit :=
  resubmit.mapSingle "修改后的控制性详细规划，应当依照本法第十九条、第二十条规定的审批程序报批"

@[norm_projection] def resubmitProjection : LegalModel.EnumerationProjection resubmit :=
  resubmitMap.statement .procedure "组织编制机关"
    (decode := resubmitMap.decodeWrapped "修改后的控制性详细规划，应当")
    (prerequisites := ["修改后的控制性详细规划"])

@[legal_model] def master : LegalModel (List Checkpoint) :=
  LegalModel.literal ⟨⟨.registered "cn_04_050", "2019-04-23", 48, "1"⟩,
    "控制性详细规划修改涉及城市总体规划、镇总体规划的强制性内容的，应当先修改总体规划"⟩
    "涉及强制性内容时核对总体规划是否已先修改。" "与控规修改比较，不额外限定在论证之前。" [.masterFirst]

@[legal_model] def masterMap : LegalModel.EnumerationMapping master :=
  master.mapSingle "控制性详细规划修改涉及城市总体规划、镇总体规划的强制性内容的，应当先修改总体规划"

@[norm_projection] def masterProjection : LegalModel.EnumerationProjection master :=
  masterMap.statement .procedure "组织编制机关"
    (decode := masterMap.decodeWrapped "控制性详细规划修改涉及城市总体规划、镇总体规划的强制性内容的，应当")
    (prerequisites := ["控制性详细规划修改涉及城市总体规划、镇总体规划的强制性内容的"])

@[legal_model, legal_non_action] inductive Referral where
  | article22
  deriving DecidableEq, Repr

@[legal_model] def rural : LegalModel (List Referral) :=
  LegalModel.literal ⟨⟨.registered "cn_04_050", "2019-04-23", 48, "2"⟩,
    "修改乡规划、村庄规划的，应当依照本法第二十二条规定的审批程序报批"⟩
    "乡规划、村庄规划修改转第22条。" "不套用控规的原审批机关同意要求。" [.article22]
    (supporting := [⟨⟨⟨.registered "cn_04_050", "2019-04-23", 22, "1"⟩,
      "乡、镇人民政府组织编制乡规划、村庄规划，报上一级人民政府审批。村庄规划在报送审批前，应当经村民会议或者村民代表会议讨论同意。"⟩,
      .relatedProvision, "第22条仅村庄规划另查报送前讨论同意。"⟩])

@[legal_model] def ruralMap : LegalModel.EnumerationMapping rural :=
  rural.mapSingle "修改乡规划、村庄规划的，应当依照本法第二十二条规定的审批程序报批"

@[norm_projection] def ruralProjection : LegalModel.EnumerationProjection rural :=
  ruralMap.statement .procedure "组织编制机关"
    (decode := ruralMap.decodeWrapped "修改乡规划、村庄规划的，应当")
    (prerequisites := ["修改乡规划、村庄规划的"])

/-- 一轮控规修改的事实。部门、总体规划及报告对象均相对于本轮待核路径。 -/
@[legal_model] structure Revision where
  necessityShown : FactStatus
  partiesConsulted : FactStatus
  reportedToOriginal : FactStatus
  consentByOriginal : Event
  drafting : Event
  mandatoryContent : FactStatus
  masterAmended : Event
  controlAmended : Event
  basedOnMaster : FactStatus
  deriving DecidableEq, Repr

/-- 逐项返回结果，乡村路径另查。 -/
@[legal_model] def review :
    LegalModel (Revision → FactStatus → Checkpoint → FactStatus) :=
  LegalModel.literal resubmit.reading.source
    "在同一案卷分别查准备工作、同意顺序、总体规划先改和修改后的报批程序。"
    "第二参数为第19或20条对应机关程序的核查结果。强制性内容性质由外部认定。"
    (fun r path item => match item with
      | .necessity => r.necessityShown
      | .affectedParties => r.partiesConsulted
      | .specialReport => r.reportedToOriginal
      | .priorConsent => precedes r.consentByOriginal r.drafting
      | .masterFirst => r.mandatoryContent.not.or (precedes r.masterAmended r.controlAmended)
      | .renewedSubmission => r.basedOnMaster.and path)
    (supporting := [preparation.asRelatedSupport "论证、征求意见、专题报告。",
      consent.asRelatedSupport "原审批机关同意在先。", master.asRelatedSupport "强制性内容前置条件。",
      city.asRelatedSupport "城市总体规划要求。", towns.asRelatedSupport "镇总体规划要求。"])

/-- 对控规按实际投影的核查项目逐一求值。 -/
@[legal_model] def control : LegalModel (Revision → FactStatus → FactStatus) :=
  review.withExpected (fun r path =>
    FactStatus.all ((preparation.expected ++ consent.expected ++ master.expected ++
      resubmit.expected).map (review.expected r path)))

/-- 核对六个分项的取证字段，含待核和否定。 -/
theorem review_status (r : Revision) (p : FactStatus) (item : Checkpoint) :
    review.expected r p item = (match item with
      | .necessity => r.necessityShown
      | .affectedParties => r.partiesConsulted
      | .specialReport => r.reportedToOriginal
      | .priorConsent => precedes r.consentByOriginal r.drafting
      | .masterFirst => r.mandatoryContent.not.or (precedes r.masterAmended r.controlAmended)
      | .renewedSubmission => r.basedOnMaster.and p) := by
  cases item <;> rfl

theorem control_status (r : Revision) (p : FactStatus) :
    control.expected r p = FactStatus.all
      [review.expected r p .necessity, review.expected r p .affectedParties,
       review.expected r p .specialReport, review.expected r p .priorConsent,
       review.expected r p .masterFirst, review.expected r p .renewedSubmission] := rfl

theorem control_iff (r : Revision) (p : FactStatus) :
    control.expected r p = .established ↔
    r.necessityShown = .established ∧ r.partiesConsulted = .established ∧
    r.reportedToOriginal = .established ∧ precedes r.consentByOriginal r.drafting = .established ∧
    (r.mandatoryContent.not = .established ∨
      precedes r.masterAmended r.controlAmended = .established) ∧
    r.basedOnMaster = .established ∧ p = .established := by
  simp [control_status, review_status, FactStatus.all, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

theorem no_cure (r : Revision) (p : FactStatus) (a b : Nat) (h : b ≤ a) :
    control.expected { r with consentByOriginal := .occurred a, drafting := .occurred b } p =
      .negated := by
  simp [control_status, review_status, FactStatus.all_eq_negated_iff, precedes, FactStatus.ofBool, Nat.not_lt.mpr h]

theorem master_order (r : Revision) (p : FactStatus) (i j : Nat) :
    review.expected { r with masterAmended := .occurred i, controlAmended := .occurred j }
      p .masterFirst = .established ↔ r.mandatoryContent = .negated ∨ i < j := by
  cases r.mandatoryContent <;> by_cases e : i < j <;>
    simp [review_status, precedes, e, FactStatus.ofBool, FactStatus.not, FactStatus.or]

/-- 仅第22条转引范围。乡、镇政府报上一级审批，村庄规划另查两种会议之一。 -/
@[legal_model] def ruralCheck :
    LegalModel (FactStatus → Route → FactStatus → FactStatus → FactStatus) :=
  rural.withExpected (fun village t meeting delegates =>
    (t.organized.and t.sentUp).and (village.not.or (meeting.or delegates)))

theorem rural_status (village : FactStatus) (t : Route) (v w : FactStatus) :
    ruralCheck.expected village t v w =
      (t.organized.and t.sentUp).and (village.not.or (v.or w)) := rfl

theorem rural_split (t : Route) (v w : FactStatus) :
    ruralCheck.expected .negated t v w = t.organized.and t.sentUp ∧
    (ruralCheck.expected .established t v w = .established ↔
      (t.organized = .established ∧ t.sentUp = .established) ∧
      (v = .established ∨ w = .established)) := by
  constructor
  · change (t.organized.and t.sentUp).and .established = _
    cases t.organized.and t.sentUp <;> rfl
  · simp [rural_status, FactStatus.and_eq_established_iff,
      FactStatus.or_eq_established_iff, FactStatus.not]

/-- 村庄规划叠加第26条的一般参与核查后，与既有村庄规划模型对所有证据状态一致。 -/
theorem village_alignment (d : Draft) (t : Route) (v w : FactStatus) :
    (participation.expected d).and (ruralCheck.expected .established t v w) =
      villageChecks.expected d t v w := by
  change (participation.expected d).and ((t.organized.and t.sentUp).and
    (FactStatus.negated.or (v.or w))) = (participation.expected d).and
    ((t.organized.and t.sentUp).and (v.or w))
  cases v.or w <;> rfl

/-- 城市、镇分别取证。镇的所在地未明时不要求调用方预选一条路径。 -/
@[legal_auxiliary "按案卷类型组织证据，包内字段是现场取证值。"] inductive ControlFile where
  | cityFile (municipal : LocalRecord)
  | townFile (seat : FactStatus) (ordinary : Route) (county : LocalRecord)

/-- 另列出待查路径，即使两种镇程序都满足，也不推断县政府所在地。 -/
@[legal_model] def candidates : LegalModel (ControlFile → List Track) :=
  LegalModel.literal resubmit.reading.source
    "按城市或镇选取控规程序，所在地未明保留两种镇路径。"
    "只列候选，不从手续推定行政区划。"
    (fun file => match file with
      | .cityFile _ => city.expected
      | .townFile .established _ _ => towns.expected.filter (· == .countySeat)
      | .townFile .negated _ _ => towns.expected.filter (· == .ordinaryTown)
      | .townFile .undetermined _ _ => towns.expected)
    (supporting := [city.asRelatedSupport "第19条。", towns.asRelatedSupport "第20条。"])

theorem candidate_tracks (t : Route) (c : LocalRecord) :
    candidates.expected (.cityFile c) = [.city] ∧
    candidates.expected (.townFile .negated t c) = [.ordinaryTown] ∧
    candidates.expected (.townFile .established t c) = [.countySeat] ∧
    candidates.expected (.townFile .undetermined t c) = [.ordinaryTown, .countySeat] := by
  exact ⟨rfl, rfl, rfl, rfl⟩

@[legal_model] def audit : LegalModel (Revision → ControlFile → FactStatus) :=
  control.withExpected (fun r file => control.expected r (match file with
    | .cityFile municipal => localCheck.expected municipal
    | .townFile seat ordinary county => townCheck.expected seat ordinary county))
    (conclusion := "核查控规修改全部列明环节。第48条第一款的报批依第19、20条按规划所在地分流。")
    (scopeNote := "城市和县分别核实本级部门依对应总体规划组织编制及批准后双备案。一般镇报上一级审批。")

theorem audit_routes (r : Revision) (s : FactStatus) (t : Route) (c : LocalRecord) :
    audit.expected r (.cityFile c) = control.expected r (localCheck.expected c) ∧
    audit.expected r (.townFile s t c) = control.expected r (townCheck.expected s t c) :=
  ⟨rfl, rfl⟩

theorem missing_consultation (r : Revision) (f : ControlFile) :
    audit.expected { r with partiesConsulted := .negated } f = .negated := by
  simp [audit, LegalModel.withExpected, control_status, review_status, FactStatus.all_eq_negated_iff]

/-- 即使准备工作、事先同意及总体规划要求都满足，县级批准仍不能代替两处备案。 -/
theorem seat_filing_required (r : Revision) (t : Route) (c : LocalRecord) :
    audit.expected r (.townFile .established t { c with higherGovernmentFiling := .absent }) =
      .negated := by
  change control.expected r (localCheck.expected _) = _
  rw [(one_filing_missing c).2]
  simp [control_status, review_status, FactStatus.all_eq_negated_iff]
  cases r.basedOnMaster <;> simp [FactStatus.and]

-- 同一轮手续，普通镇材料完备，县级另一处备案在批准后。
example :
    let r : Revision := ⟨.established, .established, .established, .occurred 1,
      .occurred 2, .negated, .absent, .occurred 3, .established⟩
    let t : Route := ⟨.established, .established⟩
    let check := fun seat filing => audit.expected r (.townFile seat t
      ⟨.established, .occurred 4, .occurred 5, filing⟩)
    check .established (.occurred 5) = .established ∧
    check .established .absent = .negated ∧
    check .established .pending = .undetermined ∧
    check .negated .pending = .established ∧
    check .undetermined .pending = .undetermined := by decide

/-- 完整案卷。县政府所在地镇的县级程序完备，镇政府未报送不妨碍核查。 -/
example :
    let r : Revision := ⟨.established, .established, .established, .occurred 1, .occurred 2,
      .established, .occurred 3, .occurred 4, .established⟩
    let c : LocalRecord := ⟨.established, .occurred 5, .occurred 6, .occurred 6⟩
    let t : Route := ⟨.negated, .negated⟩
    let f := ControlFile.townFile .established t c
    audit.expected r f = .established ∧
    audit.expected r (.cityFile c) = .established ∧
    audit.expected r (.townFile .negated t c) = .negated ∧
    audit.expected r (.townFile .undetermined t c) = .undetermined ∧
    audit.expected { r with consentByOriginal := .occurred 2 } f = .negated ∧
    audit.expected { r with consentByOriginal := .pending } f = .undetermined ∧
    audit.expected { r with reportedToOriginal := .negated } f = .negated ∧
    audit.expected { r with necessityShown := .negated } f = .negated ∧
    audit.expected { r with basedOnMaster := .negated } f = .negated ∧
    audit.expected { r with masterAmended := .occurred 4 } f = .negated ∧
    audit.expected { r with mandatoryContent := .undetermined, masterAmended := .absent } f =
      .undetermined ∧
    audit.expected { r with mandatoryContent := .negated, masterAmended := .absent } f =
      .established := by decide

example :
    let t : Route := ⟨.established, .established⟩
    ruralCheck.expected .negated t .negated .negated = .established ∧
    ruralCheck.expected .established t .negated .negated = .negated ∧
    ruralCheck.expected .established t .negated .undetermined = .undetermined ∧
    ruralCheck.expected .established t .negated .established = .established := by decide

/-- 两种镇路径都会通过时，手续核查与所在地认定仍是两个问题。 -/
example :
    let t : Route := ⟨.established, .established⟩
    let c : LocalRecord := ⟨.established, .occurred 1, .occurred 2, .occurred 3⟩
    townCheck.expected .undetermined t c = .established ∧
    candidates.expected (.townFile .undetermined t c) = [.ordinaryTown, .countySeat] ∧
    townCheck.expected .undetermined { t with sentUp := .negated }
      { c with byPlanningDepartment := .negated } = .negated := by decide

-- 词项负控。征求意见不能改作取得同意。
example :
    preparationMap.decode "取得规划地段内利害关系人的同意" = none ∧
    preparationMap.decode "征求规划地段内利害关系人的意见" = some [.affectedParties] := by decide

end CnLaw.Semantics.UrbanPlanning.ControlPlanRevision
