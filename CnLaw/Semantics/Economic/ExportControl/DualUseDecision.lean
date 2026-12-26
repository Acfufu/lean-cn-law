import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 两用物项出口的决定期限、发证与行政复议
《中华人民共和国出口管制法》2020-10-17 通过，2020-12-01 施行。
https://www.mofcom.gov.cn/zfxxgk/gkml/art/2020/art_76b5fa416a4c42afa8af295eefffdffc.html
同一出口经营者向主管部门申请出口两用物项。分别检查申请、主管部门收到申请后的程序、
发证义务及第41条的特定复议路径。日期为同一历法下外部核定的日序，截止日含当日。
-/

namespace CnLaw.Semantics.Economic.ExportControl.DualUseDecision
open CnLaw CnLaw.Organization

@[legal_source] def filingSource : LawSource.SourceText :=
  .inEdition ⟨"cn_05_059", "2020-10-17"⟩ (.ordinary 21) "1"
    "出口经营者向国家两用物项出口管制管理部门申请出口两用物项时，应当依照法律、行政法规的规定如实提交相关材料。"

@[legal_source] def procedureSource : LawSource.SourceText :=
  filingSource.atPosition (.ordinary 22) "1"
    "国家两用物项出口管制管理部门受理两用物项出口申请，单独或者会同有关部门依照本法和有关法律、行政法规的规定对两用物项出口申请进行审查，并在法定期限内作出准予或者不予许可的决定。作出准予许可决定的，由发证机关统一颁发出口许可证。"

/-- 核查要素。后两个要素仅对应第41条的复议。 -/
@[legal_model, legal_non_action] inductive Element where
  | materialsAtFiling | prescribedForm | truthful
  | accepted | soloOrJoint | lawfulBasis | timelyDecision | uniformIssueOnGrant
  | contestedRefusal | finalReconsideration
  deriving DecidableEq, Repr

@[legal_model] def filing : LegalModel (List Element) :=
  filingSource.literalModel "申请时须依法律、行政法规如实提交相关材料。"
    "对本次两用物项申请核查，不据此决定是否许可。"
    [.materialsAtFiling, .prescribedForm, .truthful]

@[legal_model] def filingMap : LegalModel.EnumerationMapping filing :=
  filing.mapSingleExplicit
    "出口经营者向国家两用物项出口管制管理部门申请出口两用物项时，应当依照法律、行政法规的规定如实提交相关材料"
    [.materialsAtFiling, .prescribedForm, .truthful]

@[norm_projection] def filingProjection : LegalModel.EnumerationProjection filing :=
  filingMap.statement .duty "出口经营者"
    (decode := filingMap.decodeExact
      "向国家两用物项出口管制管理部门申请出口两用物项时，依照法律、行政法规的规定如实提交相关材料"
      "出口经营者向国家两用物项出口管制管理部门申请出口两用物项时，应当依照法律、行政法规的规定如实提交相关材料")
    (prerequisites := ["申请出口两用物项"])
    (wrongActors := ["进口商"])
    (variants := [(fun _ => "向国家两用物项出口管制管理部门申请出口两用物项时，提交相关材料", none)])

@[legal_model] def procedure : LegalModel (List Element) :=
  procedureSource.literalModel "受理后可单独或会同审查，须依法审查、按期决定，准予才触发统一发证。"
    "同一已收申请。抽取事项缩写审查依据，依法审查仍须单独核实。"
    [.accepted, .soloOrJoint, .lawfulBasis, .timelyDecision, .uniformIssueOnGrant]

@[legal_model] def procedureMap : LegalModel.EnumerationMapping procedure :=
  procedure.mapSingleExplicit
    "国家两用物项出口管制管理部门受理两用物项出口申请，单独或者会同有关部门依照本法和有关法律、行政法规的规定对两用物项出口申请进行审查，并在法定期限内作出准予或者不予许可的决定。作出准予许可决定的，由发证机关统一颁发出口许可证"
    [.accepted, .soloOrJoint, .lawfulBasis, .timelyDecision, .uniformIssueOnGrant]

@[norm_projection] def procedureProjection : LegalModel.EnumerationProjection procedure :=
  procedureMap.statement .procedure "国家两用物项出口管制管理部门"
    (decode := procedureMap.decodeExact
      "受理两用物项出口申请，单独或者会同有关部门进行审查，在法定期限内作出准予或者不予许可的决定；准予许可的，由发证机关统一颁发出口许可证"
      "国家两用物项出口管制管理部门受理两用物项出口申请，单独或者会同有关部门依照本法和有关法律、行政法规的规定对两用物项出口申请进行审查，并在法定期限内作出准予或者不予许可的决定。作出准予许可决定的，由发证机关统一颁发出口许可证")
    (prerequisites := ["收到两用物项出口申请"])
    (proceduralTiming := some "在法定期限内")
    (wrongActors := ["发证机关"])
    (variants := [(fun _ => "受理两用物项出口申请后直接颁发出口许可证", none)])

@[legal_source] def reviewSource : LawSource.SourceText :=
  filingSource.atPosition (.ordinary 41) "1"
    "有关组织或者个人对国家出口管制管理部门的不予许可决定不服的，可以依法申请行政复议。行政复议决定为最终裁决。"

@[legal_model] def remedy : LegalModel (List Element) :=
  reviewSource.literalModel "有关组织或个人不服不予许可决定，可以依法申请复议。"
    "只核本条明示路径，不判断其他救济。" [.contestedRefusal]

@[legal_model] def remedyMap : LegalModel.EnumerationMapping remedy :=
  remedy.mapSingleExplicit
    "有关组织或者个人对国家出口管制管理部门的不予许可决定不服的，可以依法申请行政复议"
    [.contestedRefusal]

@[norm_projection] def remedyProjection : LegalModel.EnumerationProjection remedy :=
  remedyMap.statement .right "有关组织或者个人"
    (decode := remedyMap.decodeWrapped "有关组织或者个人对国家出口管制管理部门的不予许可决定不服的，")
    (prerequisites := ["对国家出口管制管理部门的不予许可决定不服"])
    (paragraphRelations := [.right, .effect])
    (variants := [(fun _ => "应当依法申请行政复议", none)])

@[legal_model] def finality : LegalModel (List Element) :=
  reviewSource.literalModel "本条复议决定为最终裁决。" "限前句所涉复议。" [.finalReconsideration]

@[legal_model] def finalityMap : LegalModel.EnumerationMapping finality :=
  finality.mapSingleExplicit "行政复议决定为最终裁决" [.finalReconsideration]

@[norm_projection] def finalityProjection : LegalModel.EnumerationProjection finality :=
  finalityMap.statement .effect "行政复议机关"
    (paragraphRelations := [.right, .effect])
    (variants := [(fun _ => "不予许可决定为最终裁决", none)])

/-- 同一申请的决定状态。未决附观察日，决定附作出日，日期可待核。 -/
@[legal_model, legal_non_action] inductive Decision where
  | pending (asOf : Option Nat)
  | granted (onDay : Option Nat)
  | refused (onDay : Option Nat)
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "截至观察日尚未作出决定的过程状态，不属于第22条明列的决定结果"] Decision.pending
attribute [legal_auxiliary "有无决定或结果待核的证据状态，不属于第22条明列的决定结果"] Decision.unknown

/-- 第22条只列两种结果。词表中 none 表示原文未指定个案日期。 -/
@[legal_model] def decisionKinds : LegalModel (List Decision) :=
  procedureSource.literalModel "准予和不予许可是两种备选决定。"
    "只比较决定种类，作出日期留给期限核验。" [.granted none, .refused none]

@[legal_model] def decisionKindsMap : LegalModel.EnumerationMapping decisionKinds :=
  decisionKinds.mapSingleExplicit "准予或者不予许可" [.granted none, .refused none]

@[norm_projection] def decisionKindsProjection : LegalModel.EnumerationProjection decisionKinds :=
  decisionKindsMap.statement .procedure "国家两用物项出口管制管理部门"
    (decode := decisionKindsMap.decodeStripped
      "受理两用物项出口申请，单独或者会同有关部门进行审查，在法定期限内作出"
      "的决定；准予许可的，由发证机关统一颁发出口许可证")
    (prerequisites := ["收到两用物项出口申请"])
    (proceduralTiming := some "在法定期限内")
    (variants := [(fun s => s.replace "准予或者不予许可" "准予许可", none),
      (fun s => s.replace "准予或者不予许可" "不予许可", none)])

@[legal_model] def timely : LegalModel (Decision → Option Nat → FactStatus) :=
  procedureSource.literalModel "已决定比较决定日，仍未决定仅在查明逾期后否定按期完成。"
    "以外部依法核定的末日作包含比较。尚在期限内未决不预判。"
    (fun decision deadline =>
      match decision, deadline with
      | .granted (some d), some last | .refused (some d), some last =>
        FactStatus.ofBool (decide (d ≤ last))
      | .pending (some d), some last => if last < d then .negated else .undetermined
      | _, _ => .undetermined)
    (externalFacts := ["决定状态、决定日或观察日、法定末日。"])

@[legal_model] structure Application where
  materials : FactStatus
  prescribed : FactStatus
  truthful : FactStatus
  accepted : FactStatus
  solo : FactStatus
  joint : FactStatus
  lawfulReview : FactStatus
  decision : Decision
  deadline : Option Nat
  issuedByLicensingBody : FactStatus

/-- 核查义务履行。拒绝或尚未准予时发证条件未触发，条件义务这一项不扣减程序评价。 -/
@[legal_model] def compliance : LegalModel (Application → FactStatus × FactStatus) :=
  procedureSource.literalModel "申请材料与收件后程序分别评价。准予后的统一发证也属程序要求。"
    "评价同一份已收申请，单独或会同均可。未知决定不推定已发证或免发证。"
    (fun a =>
      let evidence : Element → FactStatus
        | .materialsAtFiling => a.materials
        | .prescribedForm => a.prescribed
        | .truthful => a.truthful
        | .accepted => a.accepted
        | .soloOrJoint => a.solo.or a.joint
        | .lawfulBasis => a.lawfulReview
        | .timelyDecision => timely.expected a.decision a.deadline
        | .uniformIssueOnGrant =>
          match a.decision with
          | .granted _ => a.issuedByLicensingBody
          | .unknown => .undetermined
          | _ => .established
        | _ => .undetermined
      (FactStatus.all (filing.expected.map evidence), FactStatus.all (procedure.expected.map evidence)))
    (methods := [.literal, .systematic])
    (supporting := [⟨filingSource, .relatedProvision, "另核经营者提交义务。"⟩])
    (externalFacts := ["申请时材料、法定提交要求及真实性，受理、单独或会同审查及法律依据，决定、末日、统一发证。"])

@[legal_model] structure Consequences where
  issueDue : FactStatus
  maySeekReview : FactStatus
  finalRuling : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def consequences :
    LegalModel (Decision → FactStatus → FactStatus → FactStatus → Consequences) :=
  reviewSource.literalModel "准予触发统一发证，不服拒绝可依法申请复议，终局性限于相应复议决定。"
    "同一申请及同一争议。未决截至观察时，否定仅指未触发所列条款。"
    (fun d concerned objects ruled =>
      let issue := match d with
        | .granted _ => FactStatus.established
        | .unknown => .undetermined
        | _ => .negated
      let refusal := match d with
        | .refused _ => FactStatus.established
        | .unknown => .undetermined
        | _ => .negated
      let right := refusal.and (concerned.and objects)
      ⟨issue, right, right.and ruled⟩)
    (methods := [.literal, .systematic])
    (supporting := [⟨procedureSource, .relatedProvision, "两用物项许可决定及发证。"⟩])
    (externalFacts := ["决定状态、有关组织或个人身份、不服、同一争议已有行政复议决定。"])

/-- 申请三项分别取证，明确缺项优先于其余待核项。 -/
theorem filing_status (a : Application) :
    (compliance.expected a).1 = a.materials.and (a.prescribed.and a.truthful) := by
  simp [compliance, filing, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.all, FactStatus.and_established]

/-- 申请时提交、依法提交、内容真实均不可少。 -/
theorem filing_iff (a : Application) :
    (compliance.expected a).1 = .established ↔
      a.materials = .established ∧ a.prescribed = .established ∧ a.truthful = .established := by
  simp [filing_status, FactStatus.and_eq_established_iff]

theorem filing_unknown (a : Application) :
    (compliance.expected { a with materials := .established, prescribed := .established, truthful := .undetermined }).1 = .undetermined := by rfl

/-- 程序中任一必要项明确缺失即未齐备，其余项待核不能掩盖该缺失。 -/
theorem procedure_status (a : Application) :
    (compliance.expected a).2 =
      FactStatus.all [a.accepted, a.solo.or a.joint, a.lawfulReview,
        timely.expected a.decision a.deadline,
        match a.decision with
        | .granted _ => a.issuedByLicensingBody
        | .pending _ | .refused _ => .established
        | .unknown => .undetermined] := by
  cases a with
  | mk _ _ _ _ _ _ _ d _ _ => cases d <;> rfl

/-- 单独或会同均可，不能省略受理、审查依据或决定期限。 -/
theorem procedure_iff (a : Application) :
    (compliance.expected a).2 = .established ↔
      a.accepted = .established ∧ (a.solo = .established ∨ a.joint = .established) ∧
      a.lawfulReview = .established ∧ timely.expected a.decision a.deadline = .established ∧
      (match a.decision with
       | .granted _ => a.issuedByLicensingBody
       | .unknown => FactStatus.undetermined
       | _ => FactStatus.established) = .established := by
  rw [procedure_status]
  cases a.decision <;>
    simp [FactStatus.all, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 日期齐全时，已决定与未决在末日及之前的结论不同。 -/
theorem dated_status (d last : Nat) :
    timely.expected (.granted (some d)) (some last) =
        (if last < d then .negated else .established) ∧
    timely.expected (.refused (some d)) (some last) =
        (if last < d then .negated else .established) ∧
    timely.expected (.pending (some d)) (some last) =
        (if d ≤ last then .undetermined else .negated) := by
  by_cases h : d ≤ last
  · simp [timely, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool, h,
      Nat.not_lt.mpr h]
  · simp [timely, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool, h,
      Nat.lt_of_not_ge h]

theorem decision_window (d last : Nat) :
    (timely.expected (.granted (some d)) (some last) = .established ↔ d ≤ last) ∧
    (timely.expected (.refused (some d)) (some last) = .negated ↔ last < d) := by
  obtain ⟨grant, refuse, _⟩ := dated_status d last
  rw [grant, refuse]
  split <;> simp_all <;> omega

theorem deadline_missing (d : Decision) :
    timely.expected d none = .undetermined := by
  cases d with
  | unknown => rfl
  | pending t | granted t | refused t => cases t <;> rfl

theorem missing_dates (last : Option Nat) :
    timely.expected (.granted none) last = .undetermined ∧
    timely.expected (.refused none) last = .undetermined ∧
    timely.expected (.pending none) last = .undetermined ∧
    timely.expected .unknown last = .undetermined := by
  cases last <;> exact ⟨rfl, rfl, rfl, rfl⟩

theorem last_day (n : Nat) :
    timely.expected (.pending (some n)) (some n) = .undetermined ∧
    timely.expected (.granted (some n)) (some n) = .established ∧
    timely.expected (.refused (some (n+1))) (some n) = .negated := by
  simp [timely, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool, Nat.not_succ_le_self]

/-- 逾期未决定不拟制拒绝。 -/
theorem overdue_pending (n d : Nat) (h : n < d) (c o r : FactStatus) :
    timely.expected (.pending (some d)) (some n) = .negated ∧
    consequences.expected (.pending (some d)) c o r = ⟨.negated, .negated, .negated⟩ := by
  constructor
  · change (if n < d then FactStatus.negated else .undetermined) = _
    simp [h]
  · rfl

theorem grant_effect (date : Option Nat) (c o r : FactStatus) :
    consequences.expected (.granted date) c o r = ⟨.established, .negated, .negated⟩ := by rfl

theorem issue_iff (d : Decision) (c o r : FactStatus) :
    (consequences.expected d c o r).issueDue = .established ↔
      ∃ day, d = .granted day := by
  cases d <;> simp [consequences, LawSource.SourceText.literalModel, LegalModel.literal]

/-- 第41条仅适用于不服拒绝的有关主体。区分主体待核、明确无关及尚无复议决定。 -/
theorem review_status (d : Decision) (c o r : FactStatus) :
    consequences.expected d c o r =
      match d with
      | .refused _ => ⟨.negated, c.and o, (c.and o).and r⟩
      | .pending _ => ⟨.negated, .negated, .negated⟩
      | .granted _ => ⟨.established, .negated, .negated⟩
      | .unknown =>
        let right := FactStatus.undetermined.and (c.and o)
        ⟨.undetermined, right, right.and r⟩ := by
  cases d <;> simp [consequences, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.established_and, FactStatus.negated_and]

theorem review_iff (d : Decision) (c o r : FactStatus) :
    (consequences.expected d c o r).maySeekReview = .established ↔
      (∃ day, d = .refused day) ∧ c = .established ∧ o = .established := by
  cases d <;> simp [consequences, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff]

theorem finality_iff (d : Decision) (c o r : FactStatus) :
    (consequences.expected d c o r).finalRuling = .established ↔
      (∃ day, d = .refused day) ∧ c = .established ∧ o = .established ∧ r = .established := by
  change FactStatus.and (consequences.expected d c o r).maySeekReview r = _ ↔ _
  rw [FactStatus.and_eq_established_iff, review_iff, and_assoc, and_assoc]

theorem unresolved_decision (r : FactStatus) :
    consequences.expected .unknown .established .established r =
      ⟨.undetermined, .undetermined, FactStatus.undetermined.and r⟩ := by rfl

theorem refusal_alone (date : Option Nat) :
    consequences.expected (.refused date) .established .established .negated =
      ⟨.negated, .established, .negated⟩ := by rfl

/-- 即使个案日期不明，明列的两种决定也分别对应发证与不服时的复议路径。 -/
example :
    decisionKinds.expected.map (fun d => consequences.expected d .established .established .negated) =
      [⟨.established, .negated, .negated⟩, ⟨.negated, .established, .negated⟩] := by decide

/-- 同在第12日决定，拒绝无须发证，准予而未发证则程序尚不齐备。 -/
example :
    let a : Application := ⟨.established, .established, .established, .established,
      .negated, .established, .established, .refused (some 12), some 12, .negated⟩
    compliance.expected a = (.established, .established) ∧
    (compliance.expected { a with decision := .granted (some 12) }).2 = .negated ∧
    (compliance.expected { a with lawfulReview := .negated }).2 = .negated ∧
    (compliance.expected { a with solo := .established, joint := .negated, truthful := .negated }) = (.negated, .established) := by decide

example :
    consequences.expected (.refused (some 13)) .established .established .established =
      ⟨.negated, .established, .established⟩ ∧
    consequences.expected (.refused (some 13)) .established .undetermined .negated =
      ⟨.negated, .undetermined, .negated⟩ := by decide

end CnLaw.Semantics.Economic.ExportControl.DualUseDecision
