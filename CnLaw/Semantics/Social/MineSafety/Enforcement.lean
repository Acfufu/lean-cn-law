import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国矿山安全法》第42—45条（2009-08-27 修正）
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_a0a7d16765044801bd54f837b5303aa5.html
逐项查询条文规定的处置、提请范围或救济窗口。双证指采矿许可证和营业执照。
不以提请代替决定，不以本法期限推断现行法上的失权。
-/

namespace CnLaw.Semantics.MineSafety.Enforcement
open CnLaw CnLaw.Organization

/-- 同一案卷可分别查询的规范位置。第44条的两个选项表示进入选择范围。 -/
@[legal_model, legal_non_action] inductive Issue where
  | stopWork | mineReferral
  | stopProduction | fine | laborReferral
  | improvement | rectifyOption | revokeOption
  | review | directSuit
  | decision | decisionSuit | silenceSuit
  | courtApplication
  deriving DecidableEq, Repr

@[legal_source] def art42p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_06_008", "2009-08-27"⟩ 42 "1"
    "矿山建设工程安全设施的设计未经批准擅自施工的，由管理矿山企业的主管部门责令停止施工；拒不执行的，由管理矿山企业的主管部门提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照。"

@[legal_model] def art42p1r0Model : LegalModel (List Issue) :=
  art42p1.literalModel "主管部门责令停工，拒不执行才提请县级以上人民政府决定由有关主管部门吊销双证。"
    "第42条第1款，责令停止施工；拒不执行的，提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照。" [.stopWork, .mineReferral]

@[legal_model] def art42p1r0Map : LegalModel.EnumerationMapping art42p1r0Model :=
  art42p1r0Model.mapSingleExplicit
    "矿山建设工程安全设施的设计未经批准擅自施工的，由管理矿山企业的主管部门责令停止施工；拒不执行的，由管理矿山企业的主管部门提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照" [.stopWork, .mineReferral]

@[norm_projection] def art42p1r0Projection : LegalModel.EnumerationProjection art42p1r0Model :=
  art42p1r0Map.statement .penalty "管理矿山企业的主管部门"
    (decode := art42p1r0Map.decodeExact
      "责令停止施工；拒不执行的，提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照"
      "矿山建设工程安全设施的设计未经批准擅自施工的，由管理矿山企业的主管部门责令停止施工；拒不执行的，由管理矿山企业的主管部门提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照")
    (prerequisites := ["矿山建设工程安全设施的设计未经批准擅自施工"])

@[legal_source] def art43p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_06_008", "2009-08-27"⟩ 43 "1"
    "矿山建设工程的安全设施未经验收或者验收不合格擅自投入生产的，由劳动行政主管部门会同管理矿山企业的主管部门责令停止生产，并由劳动行政主管部门处以罚款；拒不停止生产的，由劳动行政主管部门提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照。"

@[legal_model] def art43p1r0Model : LegalModel (List Issue) :=
  art43p1.literalModel "劳动行政主管部门会同主管部门责令停产，劳动行政主管部门并处罚款，拒不停产再由其提请决定吊销双证。"
    "第43条第1款，责令停止生产，并由劳动行政主管部门处以罚款；拒不停止生产的，提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照。" [.stopProduction, .fine, .laborReferral]

@[legal_model] def art43p1r0Map : LegalModel.EnumerationMapping art43p1r0Model :=
  art43p1r0Model.mapSingleExplicit
    "矿山建设工程的安全设施未经验收或者验收不合格擅自投入生产的，由劳动行政主管部门会同管理矿山企业的主管部门责令停止生产，并由劳动行政主管部门处以罚款；拒不停止生产的，由劳动行政主管部门提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照" [.stopProduction, .fine, .laborReferral]

@[norm_projection] def art43p1r0Projection : LegalModel.EnumerationProjection art43p1r0Model :=
  art43p1r0Map.statement .penalty "劳动行政主管部门会同管理矿山企业的主管部门"
    (decode := art43p1r0Map.decodeExact
      "责令停止生产，并由劳动行政主管部门处以罚款；拒不停止生产的，提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照"
      "矿山建设工程的安全设施未经验收或者验收不合格擅自投入生产的，由劳动行政主管部门会同管理矿山企业的主管部门责令停止生产，并由劳动行政主管部门处以罚款；拒不停止生产的，由劳动行政主管部门提请县级以上人民政府决定由有关主管部门吊销其采矿许可证和营业执照")
    (prerequisites := ["矿山建设工程的安全设施未经验收或者验收不合格擅自投入生产"])

@[legal_source] def art44p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_06_008", "2009-08-27"⟩ 44 "1"
    "已经投入生产的矿山企业，不具备安全生产条件而强行开采的，由劳动行政主管部门会同管理矿山企业的主管部门责令限期改进；逾期仍不具备安全生产条件的，由劳动行政主管部门提请县级以上人民政府决定责令停产整顿或者由有关主管部门吊销其采矿许可证和营业执照。"

@[legal_model] def art44p1r0Model : LegalModel (List Issue) :=
  art44p1.literalModel "会同责令限期改进，逾期仍欠条件，劳动行政主管部门提请政府在停产整顿和吊销双证间选择。"
    "第44条第1款，责令限期改进；逾期仍不具备安全生产条件的，提请县级以上人民政府决定责令停产整顿或者由有关主管部门吊销其采矿许可证和营业执照。" [.improvement, .rectifyOption, .revokeOption]

@[legal_model] def art44p1r0Map : LegalModel.EnumerationMapping art44p1r0Model :=
  art44p1r0Model.mapSingleExplicit
    "已经投入生产的矿山企业，不具备安全生产条件而强行开采的，由劳动行政主管部门会同管理矿山企业的主管部门责令限期改进；逾期仍不具备安全生产条件的，由劳动行政主管部门提请县级以上人民政府决定责令停产整顿或者由有关主管部门吊销其采矿许可证和营业执照" [.improvement, .rectifyOption, .revokeOption]

@[norm_projection] def art44p1r0Projection : LegalModel.EnumerationProjection art44p1r0Model :=
  art44p1r0Map.statement .penalty "劳动行政主管部门会同管理矿山企业的主管部门"
    (decode := art44p1r0Map.decodeExact
      "责令限期改进；逾期仍不具备安全生产条件的，提请县级以上人民政府决定责令停产整顿或者由有关主管部门吊销其采矿许可证和营业执照"
      "已经投入生产的矿山企业，不具备安全生产条件而强行开采的，由劳动行政主管部门会同管理矿山企业的主管部门责令限期改进；逾期仍不具备安全生产条件的，由劳动行政主管部门提请县级以上人民政府决定责令停产整顿或者由有关主管部门吊销其采矿许可证和营业执照")
    (prerequisites := ["已经投入生产的矿山企业，不具备安全生产条件而强行开采"])
    (proceduralTiming := some "限期")

@[legal_source] def art45p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "1"
    "当事人对行政处罚决定不服的，可以在接到处罚决定通知之日起十五日内向作出处罚决定的机关的上一级机关申请复议；当事人也可以在接到处罚决定通知之日起十五日内直接向人民法院起诉。"

@[legal_model] def art45p1r0Model : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "1"
    "当事人对行政处罚决定不服的，可以在接到处罚决定通知之日起十五日内向作出处罚决定的机关的上一级机关申请复议；").literalModel
    "不服处罚，可在通知起十五日内向处罚机关的上一级机关申请复议。"
    "第45条第1款，向作出处罚决定的机关的上一级机关申请复议。" [.review]

@[legal_model] def art45p1r0Map : LegalModel.EnumerationMapping art45p1r0Model :=
  art45p1r0Model.mapSingleExplicit
    "当事人对行政处罚决定不服的，可以在接到处罚决定通知之日起十五日内向作出处罚决定的机关的上一级机关申请复议" [.review]

@[norm_projection] def art45p1r0Projection : LegalModel.EnumerationProjection art45p1r0Model :=
  art45p1r0Map.statement .right "当事人"
    (decode := art45p1r0Map.decodeExact
      "向作出处罚决定的机关的上一级机关申请复议"
      "当事人对行政处罚决定不服的，可以在接到处罚决定通知之日起十五日内向作出处罚决定的机关的上一级机关申请复议")
    (prerequisites := ["对行政处罚决定不服"])
    (proceduralTiming := some "接到处罚决定通知之日起十五日内")
    (quantityConstraint := some "十五日")

@[legal_model] def art45p1r1Model : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "1"
    "当事人也可以在接到处罚决定通知之日起十五日内直接向人民法院起诉。").literalModel
    "当事人也可在通知起十五日内直接向法院起诉。"
    "第45条第1款，直接向人民法院起诉。" [.directSuit]

@[legal_model] def art45p1r1Map : LegalModel.EnumerationMapping art45p1r1Model :=
  art45p1r1Model.mapSingleExplicit
    "当事人也可以在接到处罚决定通知之日起十五日内直接向人民法院起诉" [.directSuit]

@[norm_projection] def art45p1r1Projection : LegalModel.EnumerationProjection art45p1r1Model :=
  art45p1r1Map.statement .right "当事人"
    (decode := art45p1r1Map.decodeExact
      "直接向人民法院起诉"
      "当事人也可以在接到处罚决定通知之日起十五日内直接向人民法院起诉")
    (prerequisites := ["对行政处罚决定不服"])
    (proceduralTiming := some "接到处罚决定通知之日起十五日内")
    (quantityConstraint := some "十五日")

@[legal_source] def art45p2 : LawSource.SourceText :=
  .inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "2"
    "复议机关应当在接到复议申请之日起六十日内作出复议决定。当事人对复议决定不服的，可以在接到复议决定之日起十五日内向人民法院起诉。复议机关逾期不作出复议决定的，当事人可以在复议期满之日起十五日内向人民法院起诉。"

@[legal_model] def art45p2r0Model : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "2"
    "复议机关应当在接到复议申请之日起六十日内作出复议决定。").literalModel
    "复议机关接到申请后六十日内应作决定。"
    "第45条第2款，作出复议决定。" [.decision]

@[legal_model] def art45p2r0Map : LegalModel.EnumerationMapping art45p2r0Model :=
  art45p2r0Model.mapSingleExplicit
    "复议机关应当在接到复议申请之日起六十日内作出复议决定" [.decision]

@[norm_projection] def art45p2r0Projection : LegalModel.EnumerationProjection art45p2r0Model :=
  art45p2r0Map.statement .procedure "复议机关"
    (decode := art45p2r0Map.decodeExact
      "作出复议决定"
      "复议机关应当在接到复议申请之日起六十日内作出复议决定")
    (prerequisites := ["接到复议申请"])
    (proceduralTiming := some "接到复议申请之日起六十日内")
    (quantityConstraint := some "六十日")

@[legal_model] def art45p2r1Model : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "2"
    "当事人对复议决定不服的，可以在接到复议决定之日起十五日内向人民法院起诉。").literalModel
    "不服复议决定，接到决定起十五日内可起诉。"
    "第45条第2款，向人民法院起诉。" [.decisionSuit]

@[legal_model] def art45p2r1Map : LegalModel.EnumerationMapping art45p2r1Model :=
  art45p2r1Model.mapSingleExplicit
    "当事人对复议决定不服的，可以在接到复议决定之日起十五日内向人民法院起诉" [.decisionSuit]

@[norm_projection] def art45p2r1Projection : LegalModel.EnumerationProjection art45p2r1Model :=
  art45p2r1Map.statement .right "当事人"
    (decode := art45p2r1Map.decodeExact
      "向人民法院起诉"
      "当事人对复议决定不服的，可以在接到复议决定之日起十五日内向人民法院起诉")
    (prerequisites := ["对复议决定不服"])
    (proceduralTiming := some "接到复议决定之日起十五日内")
    (quantityConstraint := some "十五日")

@[legal_model] def art45p2r2Model : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "2"
    "复议机关逾期不作出复议决定的，当事人可以在复议期满之日起十五日内向人民法院起诉。").literalModel
    "逾期未作决定，复议期满起十五日内可起诉。"
    "第45条第2款，向人民法院起诉。" [.silenceSuit]

@[legal_model] def art45p2r2Map : LegalModel.EnumerationMapping art45p2r2Model :=
  art45p2r2Model.mapSingleExplicit
    "复议机关逾期不作出复议决定的，当事人可以在复议期满之日起十五日内向人民法院起诉" [.silenceSuit]

@[norm_projection] def art45p2r2Projection : LegalModel.EnumerationProjection art45p2r2Model :=
  art45p2r2Map.statement .right "当事人"
    (decode := art45p2r2Map.decodeExact
      "向人民法院起诉"
      "复议机关逾期不作出复议决定的，当事人可以在复议期满之日起十五日内向人民法院起诉")
    (prerequisites := ["复议机关逾期不作出复议决定"])
    (proceduralTiming := some "复议期满之日起十五日内")
    (quantityConstraint := some "十五日")

@[legal_source] def art45p3 : LawSource.SourceText :=
  .inEdition ⟨"cn_06_008", "2009-08-27"⟩ 45 "3"
    "当事人逾期不申请复议也不向人民法院起诉、又不履行处罚决定的，作出处罚决定的机关可以申请人民法院强制执行。"

@[legal_model] def art45p3r0Model : LegalModel (List Issue) :=
  art45p3.literalModel "逾期未复议、未起诉且不履行，处罚机关可申请法院强制执行。"
    "第45条第3款，申请人民法院强制执行。" [.courtApplication]

@[legal_model] def art45p3r0Map : LegalModel.EnumerationMapping art45p3r0Model :=
  art45p3r0Model.mapSingleExplicit
    "当事人逾期不申请复议也不向人民法院起诉、又不履行处罚决定的，作出处罚决定的机关可以申请人民法院强制执行" [.courtApplication]

@[norm_projection] def art45p3r0Projection : LegalModel.EnumerationProjection art45p3r0Model :=
  art45p3r0Map.statement .authority "作出处罚决定的机关"
    (decode := art45p3r0Map.decodeExact
      "申请人民法院强制执行"
      "当事人逾期不申请复议也不向人民法院起诉、又不履行处罚决定的，作出处罚决定的机关可以申请人民法院强制执行")
    (prerequisites := ["当事人逾期不申请复议也不向人民法院起诉、又不履行处罚决定"])

/-- 一项停止命令的下达与拒不执行分开取证。 -/
@[legal_model] structure StopOrder where
  issued : FactStatus
  refused : FactStatus

/-- 验收状态以外层 none 表示未知，some none 表示查明未验收，
some (some b) 表示已经验收且合格与否为 b。 -/
@[legal_model] def deficient : Option (Option Bool) → FactStatus
  | none => .undetermined
  | some none => .established
  | some (some passed) => .ofBool (!passed)

/-- 第44条只比较已核定限改命令的截止日与复查日，同一日序。 -/
@[legal_model] structure Recheck where
  deadline : Nat
  day : Nat
  safe : FactStatus

@[legal_model] def overdueUnsafe : Option Recheck → FactStatus
  | none => .undetermined
  | some r => (FactStatus.ofBool (decide (r.deadline < r.day))).and r.safe.not

/-- 同一工程。擅自施工、投产及强行开采均须另行认定，不能从手续缺失倒推。 -/
@[legal_model] structure Mine where
  designApproved : FactStatus
  unauthorizedWork : FactStatus
  workOrder : StopOrder
  acceptance : Option (Option Bool)
  unauthorizedStart : FactStatus
  productionOrder : StopOrder
  operating : FactStatus
  initiallySafe : FactStatus
  forcedMining : FactStatus
  improvementIssued : FactStatus
  recheck : Option Recheck

/-- 对已认定的行政处罚分别核实。日数以各自起点为零，缺起点或日数用 none。
reviewDay 是接到申请后经过日数，decisionDay 是当事人接到复议决定后经过日数。
逾期未决定之诉仅评估核查时仍未决定的情形。 -/
@[legal_model] structure Penalty where
  contestsPenalty : FactStatus
  noticeDay : Option Nat
  reviewDay : Option Nat
  decided : FactStatus
  contestsDecision : FactStatus
  decisionDay : Option Nat
  remediesExpired : FactStatus
  applied : FactStatus
  sued : FactStatus
  performed : FactStatus

@[legal_model] def withinDays (limit : Nat) : Option Nat → FactStatus
  | none => .undetermined
  | some day => .ofBool (decide (day ≤ limit))

/-- 先过决定期限，才核从期满起算的起诉窗口，避免自然数减法截断。 -/
@[legal_model] def silencePeriod : Option Nat → FactStatus
  | none => .undetermined
  | some day => .ofBool (decide (60 < day ∧ day ≤ 60 + 15))

@[legal_model] def refusal (trigger : FactStatus) (order : StopOrder) : FactStatus :=
  (trigger.and order.issued).and order.refused

/-- 查询同一规范位置。提请仅表示应提请决定，选择范围内的两项不累加。
处罚案卷须独立核实，不将停工命令等自动定性为行政处罚。 -/
@[legal_model] def assess (m : Mine) (p : Penalty) (issue : Issue) : FactStatus :=
  let work := m.designApproved.not.and m.unauthorizedWork
  let startup := (deficient m.acceptance).and m.unauthorizedStart
  let mining := (m.operating.and m.initiallySafe.not).and m.forcedMining
  match issue with
  | .stopWork => work
  | .mineReferral => refusal work m.workOrder
  | .stopProduction | .fine => startup
  | .laborReferral => refusal startup m.productionOrder
  | .improvement => mining
  | .rectifyOption | .revokeOption => (mining.and m.improvementIssued).and (overdueUnsafe m.recheck)
  | .review | .directSuit => p.contestsPenalty.and (withinDays 15 p.noticeDay)
  | .decision => p.applied.and (withinDays 60 p.reviewDay)
  | .decisionSuit => ((p.applied.and p.decided).and p.contestsDecision).and (withinDays 15 p.decisionDay)
  | .silenceSuit => (p.applied.and p.decided.not).and (silencePeriod p.reviewDay)
  | .courtApplication =>
    ((p.remediesExpired.and p.applied.not).and p.sued.not).and p.performed.not

@[legal_model] def enforcement : LegalModel (Mine → Penalty → Issue → FactStatus) :=
  art42p1.literalModel
    "先区分停工、停产并罚和限改，再核拒不执行或逾期未达标。处罚另核救济及申请执行。"
    "只核本法第42至45条文字。第45条须另有处罚决定，执行申请所需逾期由外部核定。"
    assess
    (supporting := [⟨art43p1, .relatedProvision, "投产时的验收与并罚。"⟩,
      ⟨art44p1, .relatedProvision, "强采限改与逾期选择。"⟩,
      ⟨art45p1, .relatedProvision, "复议或直接起诉。"⟩,
      ⟨art45p2, .relatedProvision, "复议决定期限及其后起诉。"⟩,
      ⟨art45p3, .relatedProvision, "申请法院强制执行。"⟩])
    (externalFacts := ["同一主体、工程或处罚程序的事实与日数须核实，争议事实未定。"])

/-- 第42条。分别核对停工与提请，缺审批资料时仍须看是否擅自施工。 -/
theorem workOutcomes (m : Mine) (p : Penalty) :
    let work := m.designApproved.not.and m.unauthorizedWork
    enforcement.expected m p .stopWork = work ∧
    enforcement.expected m p .mineReferral = (work.and m.workOrder.issued).and m.workOrder.refused := by
  exact ⟨rfl, rfl⟩

/-- 第43条。区分验收情况不明、查明未验收和已有验收结论。 -/
theorem startupOutcomes (m : Mine) (p : Penalty) :
    let defect : FactStatus := match m.acceptance with
      | none => .undetermined
      | some none => .established
      | some (some passed) => .ofBool (!passed)
    let start := defect.and m.unauthorizedStart
    let q := enforcement.expected m p
    q .stopProduction = start ∧ q .fine = start ∧
    q .laborReferral = (start.and m.productionOrder.issued).and m.productionOrder.refused := by
  rcases m with ⟨_, _, _, (_ | (_ | passed)), _, _, _, _, _, _, _⟩ <;> exact ⟨rfl, rfl, rfl⟩

/-- 第44条。缺少复查资料时，逾期仍不具备条件这一事实待核。 -/
theorem improvementOutcomes (m : Mine) (p : Penalty) :
    let forcedUnsafe := (m.operating.and m.initiallySafe.not).and m.forcedMining
    let later : FactStatus := match m.recheck with
      | none => .undetermined
      | some r => (FactStatus.ofBool (decide (r.deadline < r.day))).and r.safe.not
    let eligible := (forcedUnsafe.and m.improvementIssued).and later
    let q := enforcement.expected m p
    q .improvement = forcedUnsafe ∧ q .rectifyOption = eligible ∧ q .revokeOption = eligible := by
  rcases m with ⟨_, _, _, _, _, _, _, _, _, _, (_ | r)⟩ <;> exact ⟨rfl, rfl, rfl⟩

/-- 第45条。分别从通知、接到申请和收到决定起算，执行申请另核逾期。 -/
theorem penaltyOutcomes (m : Mine) (p : Penalty) :
    let within := fun (n : Nat) (d : Option Nat) => match d with
      | none => FactStatus.undetermined
      | some k => FactStatus.ofBool (decide (k ≤ n))
    let silent : FactStatus := match p.reviewDay with
      | none => .undetermined
      | some k => .ofBool (decide (60 < k ∧ k ≤ 75))
    let notice := p.contestsPenalty.and (within 15 p.noticeDay)
    let q := enforcement.expected m p
    q .review = notice ∧ q .directSuit = notice ∧
    q .decision = p.applied.and (within 60 p.reviewDay) ∧
    q .decisionSuit = ((p.applied.and p.decided).and p.contestsDecision).and
      (within 15 p.decisionDay) ∧
    q .silenceSuit = (p.applied.and p.decided.not).and silent ∧
    q .courtApplication = ((p.remediesExpired.and p.applied.not).and p.sued.not).and
      p.performed.not := by
  rcases p with ⟨_, (_ | b), (_ | c), _, _, (_ | f), _, _, _, _⟩ <;>
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem workReferral_iff (m : Mine) (p : Penalty) :
    enforcement.expected m p .mineReferral = .established ↔
      m.designApproved = .negated ∧ m.unauthorizedWork = .established ∧
      m.workOrder.issued = .established ∧ m.workOrder.refused = .established := by
  simp only [show enforcement.expected = assess from rfl, assess,
    refusal,
    FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff, and_assoc]

theorem approvalBlocks (m : Mine) (p : Penalty) :
    enforcement.expected { m with designApproved := .established } p .stopWork = .negated ∧
    enforcement.expected { m with designApproved := .established } p .mineReferral = .negated := by
  exact ⟨rfl, rfl⟩

theorem startup_iff (m : Mine) (p : Penalty) :
    enforcement.expected m p .fine = .established ↔
      (m.acceptance = some none ∨ m.acceptance = some (some false)) ∧
      m.unauthorizedStart = .established := by
  simp only [show enforcement.expected = assess from rfl, assess,
    FactStatus.and_eq_established_iff]
  rcases m.acceptance with _ | (_ | (_ | _)) <;> simp [deficient, FactStatus.ofBool]

theorem stopAndFine (m : Mine) (p : Penalty) :
    enforcement.expected m p .stopProduction = enforcement.expected m p .fine ∧
    (enforcement.expected m p .laborReferral = .established ↔ enforcement.expected m p .fine = .established ∧
      m.productionOrder.issued = .established ∧ m.productionOrder.refused = .established) := by
  refine ⟨rfl, ?_⟩
  change refusal (enforcement.expected m p .fine) m.productionOrder = _ ↔ _
  simp only [refusal, FactStatus.and_eq_established_iff, and_assoc]

theorem acceptanceUnknown (m : Mine) (p : Penalty) :
    enforcement.expected { m with acceptance := none, unauthorizedStart := .established } p .fine =
      .undetermined ∧
    enforcement.expected { m with acceptance := some (some true), unauthorizedStart := .established }
      p .fine = .negated := by
  exact ⟨rfl, rfl⟩

theorem options_iff (m : Mine) (p : Penalty) (r : Recheck) :
    let f := { m with recheck := some r }
    enforcement.expected f p .rectifyOption = enforcement.expected f p .revokeOption ∧
      (enforcement.expected f p .revokeOption = .established ↔
        m.operating = .established ∧ m.initiallySafe = .negated ∧
        m.forcedMining = .established ∧ m.improvementIssued = .established ∧
        r.deadline < r.day ∧ r.safe = .negated) := by
  refine ⟨rfl, ?_⟩
  simp [show enforcement.expected = assess from rfl, assess,
    overdueUnsafe, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.ofBool_eq_established_iff, and_assoc]

theorem recheckBoundary (m : Mine) (p : Penalty) (d : Nat) (safe : FactStatus)
    (h : enforcement.expected m p .improvement = .established) :
    let f := { m with improvementIssued := .established }
    enforcement.expected { f with recheck := some ⟨d, d, safe⟩ } p .revokeOption = .negated ∧
    enforcement.expected { f with recheck := some ⟨d, d+1, safe⟩ } p .revokeOption = safe.not := by
  simp only [show enforcement.expected = assess from rfl, assess] at h
  simp [show enforcement.expected = assess from rfl, assess,
    h, overdueUnsafe, FactStatus.ofBool, FactStatus.established_and, FactStatus.negated_and]

theorem noticeRoutes (m : Mine) (p : Penalty) (d : Nat) :
    let f := { p with noticeDay := some d }
    enforcement.expected m f .review = enforcement.expected m f .directSuit ∧
      (enforcement.expected m f .directSuit = .established ↔ p.contestsPenalty = .established ∧ d ≤ 15) := by
  refine ⟨rfl, ?_⟩
  simp [show enforcement.expected = assess from rfl, assess,
    withinDays, FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff]

theorem decisionDue (m : Mine) (p : Penalty) (d : Nat) :
    enforcement.expected m { p with reviewDay := some d } .decision = .established ↔
      p.applied = .established ∧ d ≤ 60 := by
  simp [show enforcement.expected = assess from rfl, assess,
    withinDays, FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff]

theorem silenceWindow (m : Mine) (p : Penalty) (d : Nat) :
    enforcement.expected m { p with reviewDay := some d } .silenceSuit = .established ↔
      p.applied = .established ∧ p.decided = .negated ∧ 60 < d ∧ d ≤ 75 := by
  simp [show enforcement.expected = assess from rfl, assess,
    silencePeriod, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.ofBool_eq_established_iff, and_assoc]

theorem decisionWindow (m : Mine) (p : Penalty) (d : Nat) :
    enforcement.expected m { p with decisionDay := some d } .decisionSuit = .established ↔
      p.applied = .established ∧ p.decided = .established ∧
      p.contestsDecision = .established ∧ d ≤ 15 := by
  simp [show enforcement.expected = assess from rfl, assess,
    withinDays, FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff, and_assoc]

theorem uncertainDecision (m : Mine) (p : Penalty) :
    let f := { p with
      applied := .established, decided := .undetermined,
      reviewDay := some 61, decisionDay := none, contestsDecision := .established }
    enforcement.expected m f .silenceSuit = .undetermined ∧ enforcement.expected m f .decisionSuit = .undetermined := by
  exact ⟨rfl, rfl⟩

theorem application_iff (m : Mine) (p : Penalty) :
    enforcement.expected m p .courtApplication = .established ↔
      p.remediesExpired = .established ∧ p.applied = .negated ∧
      p.sued = .negated ∧ p.performed = .negated := by
  simp only [show enforcement.expected = assess from rfl, assess,
    FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, and_assoc]

theorem expiryIndependent (m : Mine) (p : Penalty) (d : Nat) (hd : 15 < d) :
    let f := { p with
      contestsPenalty := .established, noticeDay := some d,
      remediesExpired := .undetermined, applied := .negated, sued := .negated,
      performed := .negated }
    enforcement.expected m f .review = .negated ∧ enforcement.expected m f .courtApplication = .undetermined := by
  refine ⟨?_, rfl⟩
  simp [show enforcement.expected = assess from rfl, assess,
    withinDays, FactStatus.ofBool, Nat.not_le.mpr hd, FactStatus.established_and]

/- 同一工程，拒不停工但已按令停产。投产时验收不合格仍须并罚。 -/
example (p : Penalty) :
    let m : Mine :=
      { designApproved := .negated, unauthorizedWork := .established
        workOrder := ⟨.established, .established⟩, acceptance := some (some false)
        unauthorizedStart := .established, productionOrder := ⟨.established, .negated⟩
        operating := .established, initiallySafe := .negated, forcedMining := .established
        improvementIssued := .established, recheck := some ⟨30, 31, .established⟩ }
    enforcement.expected m p .mineReferral = .established ∧
    enforcement.expected m p .fine = .established ∧
    enforcement.expected m p .laborReferral = .negated ∧
    enforcement.expected m p .revokeOption = .negated ∧
    enforcement.expected { m with recheck := some ⟨30, 31, .negated⟩ } p .rectifyOption =
      .established := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/- 已申请复议，改变申请后日数。收到决定后切换至独立的送达时钟。 -/
example (m : Mine) :
    let p : Penalty :=
      { contestsPenalty := .established, noticeDay := none, reviewDay := some 60
        decided := .negated, contestsDecision := .undetermined, decisionDay := none
        remediesExpired := .undetermined, applied := .established, sued := .negated
        performed := .negated }
    enforcement.expected m { p with applied := .negated, reviewDay := none, noticeDay := some 15 }
      .directSuit = .established ∧
    enforcement.expected m p .decision = .established ∧
    enforcement.expected m p .silenceSuit = .negated ∧
    enforcement.expected m { p with reviewDay := some 75 } .silenceSuit = .established ∧
    enforcement.expected m { p with reviewDay := some 76 } .silenceSuit = .negated ∧
    enforcement.expected m { p with
      decided := .established, contestsDecision := .established,
      decisionDay := some 15 } .decisionSuit = .established ∧
    enforcement.expected m p .courtApplication = .negated := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 对政府拟决定的内容核对选项。双证吊销作为整体，空选、并选和其他事项均不匹配。 -/
@[legal_model] def proposal : LegalModel (Mine → Penalty → List Issue → FactStatus) :=
  art44p1.literalModel
    "本条的或者连接两种备选内容。进入提请程序后，拟选内容须恰为其中一项。"
    "仅检查本条的选项及提请门槛，不决定哪项适当，也不推断政府已决定。"
    (fun m p choices => match choices with
      | [.rectifyOption] => enforcement.expected m p .rectifyOption
      | [.revokeOption] => enforcement.expected m p .revokeOption
      | _ => .negated)

/-- 合法的单项清单保留提请条件的三态，其余清单均排除。 -/
theorem proposedOutcome (m : Mine) (p : Penalty) (xs : List Issue) :
    proposal.expected m p xs =
      if xs = [.rectifyOption] ∨ xs = [.revokeOption] then
        enforcement.expected m p .revokeOption else .negated := by
  rcases xs with _ | ⟨x, _ | ⟨y, ys⟩⟩
  · rfl
  · cases x <;> rfl
  · cases x <;> rfl

theorem singleChoice (m : Mine) (p : Penalty) (xs : List Issue) :
    proposal.expected m p xs = .established ↔
      enforcement.expected m p .revokeOption = .established ∧
      (xs = [.rectifyOption] ∨ xs = [.revokeOption]) := by
  rw [proposedOutcome]
  split <;> simp_all

-- 已投产、初始不安全且强采、已令限改。没有复查材料时两种选项均待核。
example (m : Mine) (p : Penalty) :
    let f := { m with
      operating := .established, initiallySafe := .negated, forcedMining := .established,
      improvementIssued := .established, recheck := none }
    enforcement.expected f p .rectifyOption = .undetermined ∧
    enforcement.expected f p .revokeOption = .undetermined ∧
    proposal.expected f p [.revokeOption] = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.MineSafety.Enforcement
