import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 黑土地保护检查受阻后的责令改正与罚款
《中华人民共和国黑土地保护法》2022-06-24 通过，2022-08-01 施行。
https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019525.shtml
每次只查同一次检查、同一相对人及相应改正记录。第27条联合检查的完整性
与第34条所指依法检查保护情况共享事实，不将前者整体作为后者的必要条件。
-/
namespace CnLaw.Semantics.BlackSoil.Inspection
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive SubjectMatter where
  | protection | qualityConstruction
  deriving DecidableEq

@[legal_model] def subjects : LegalModel (List SubjectMatter) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_021", "2022-06-24"⟩ 27 "1"
    "县级以上人民政府自然资源、农业农村、水行政等有关部门按照职责，依法对黑土地保护和质量建设情况联合开展监督检查。").literalModel
    "核查联合监督检查覆盖的两类事项。" "仅核第27条所列整体范围。"
    [.protection, .qualityConstruction]

@[legal_model] def subjectTerms : LegalModel.EnumerationMapping subjects :=
  subjects.mapSingleExplicit "县级以上人民政府自然资源、农业农村、水行政等有关部门按照职责，依法对黑土地保护和质量建设情况联合开展监督检查"
    [.protection, .qualityConstruction]

@[norm_projection] def jointProjection : LegalModel.EnumerationProjection subjects :=
  subjectTerms.statement .authority "县级以上人民政府自然资源、农业农村、水行政等有关部门"
    (decode := subjectTerms.decodeExact "依法对黑土地保护和质量建设情况联合开展监督检查"
      "县级以上人民政府自然资源、农业农村、水行政等有关部门按照职责，依法对黑土地保护和质量建设情况联合开展监督检查")
    (prerequisites := ["按照职责"])

@[legal_model] structure Visit where
  /-- 自然资源、农业农村、水行政等有关部门，含县级。 -/
  relevantAtLeastCounty : FactStatus
  withinDuties : FactStatus
  joint : FactStatus
  lawful : FactStatus
  covers : SubjectMatter → FactStatus

@[legal_model] def jointReview : LegalModel (Visit → FactStatus) :=
  subjects.reading.source.literalModel
    "核实机关、职责、联合开展、合法性和两类事项。"
    "仅评价本次检查与整条描述的符合性，不推定其他检查无效。"
    (fun v => v.relevantAtLeastCounty.and (v.withinDuties.and (v.joint.and
      (v.lawful.and (FactStatus.all (subjects.expected.map v.covers))))))
    (externalFacts := ["部门范围开放，级别、职责与检查合法性由外部认定。"])

theorem joint_iff (v : Visit) :
    jointReview.expected v = .established ↔
      v.relevantAtLeastCounty = .established ∧ v.withinDuties = .established ∧
      v.joint = .established ∧ v.lawful = .established ∧
      v.covers .protection = .established ∧ v.covers .qualityConstruction = .established := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, jointReview, subjects, FactStatus.all, FactStatus.and_eq_established_iff]

@[legal_model, legal_non_action] inductive Stage where
  | interference | subsequentRefusal
  deriving DecidableEq

@[legal_model] def stages : LegalModel (List Stage) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_021", "2022-06-24"⟩ 34 "1"
    "拒绝、阻碍对黑土地保护情况依法进行监督检查的，由县级以上地方人民政府有关部门责令改正；拒不改正的，处二千元以上二万元以下罚款。").literalModel
    "区分引起责令改正的行为和后续拒不改正。" "只判断同一检查引起的两阶段事实。"
    [.interference, .subsequentRefusal]

@[legal_model] def stageTerms : LegalModel.EnumerationMapping stages :=
  stages.mapSingleExplicit
    "拒绝、阻碍对黑土地保护情况依法进行监督检查的，由县级以上地方人民政府有关部门责令改正；拒不改正的，处二千元以上二万元以下罚款"
    [.interference, .subsequentRefusal]

@[norm_projection] def responseProjection : LegalModel.EnumerationProjection stages :=
  stageTerms.statement .penalty "县级以上地方人民政府有关部门"
    (decode := stageTerms.decodeExact "责令改正；拒不改正的，处二千元以上二万元以下罚款"
      "拒绝、阻碍对黑土地保护情况依法进行监督检查的，由县级以上地方人民政府有关部门责令改正；拒不改正的，处二千元以上二万元以下罚款")
    (prerequisites := ["拒绝、阻碍对黑土地保护情况依法进行监督检查"])
    (quantityConstraint := some "二千元以上二万元以下罚款")

@[legal_model] structure Incident where
  visit : Visit
  refused : FactStatus
  obstructed : FactStatus

@[legal_model] def orderDue : LegalModel (Incident → FactStatus) :=
  stages.reading.source.literalModel
    "对依法开展的保护情况检查，拒绝或阻碍即应由县级以上地方人民政府有关部门责令改正。"
    "不以已作出命令为应责令改正的条件。"
    (fun i => i.visit.lawful.and ((i.visit.covers .protection).and (i.refused.or i.obstructed)))

theorem order_iff (i : Incident) :
    orderDue.expected i = .established ↔ i.visit.lawful = .established ∧
      i.visit.covers .protection = .established ∧
      (i.refused = .established ∨ i.obstructed = .established) := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, orderDue, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem joint_to_order (i : Incident) (h : jointReview.expected i.visit = .established) :
    orderDue.expected i = i.refused.or i.obstructed := by
  obtain ⟨_, _, _, hl, hp, _⟩ := (joint_iff _).mp h
  simp [LawSource.SourceText.literalModel, LegalModel.literal, orderDue, hl, hp, FactStatus.established_and]

/-- 责令记录专指县级以上地方人民政府有关部门针对该行为作出的责令改正。
后项专指拒不履行该命令，不能由单纯尚未改正推定。 -/
@[legal_model] structure FollowUp where
  competentOrder : FactStatus
  refusedAfter : FactStatus

@[legal_model] def persistence : LegalModel (FollowUp → FactStatus) :=
  stages.reading.source.literalModel
    "已核实责令后再查拒不改正。否认该命令却确认拒不履行它，须复核。"
    "未查明命令且后项未明时不推定拒不改正。"
    (fun r => match r.competentOrder, r.refusedAfter with
      | .negated, .established => .undetermined
      | a, b => a.and b)

theorem follow_up_cases (r : FollowUp) :
    persistence.expected r =
      if r.competentOrder = .established ∧ r.refusedAfter = .established then .established
      else if r.refusedAfter = .negated ∨
        (r.competentOrder = .negated ∧ r.refusedAfter ≠ .established) then .negated
      else .undetermined := by
  rcases r with ⟨a,b⟩
  cases a <;> cases b <;> decide

@[legal_model] def fineDue : LegalModel (Incident → FollowUp → FactStatus) :=
  stages.reading.source.literalModel
    "罚款须同时满足初次拒绝或阻碍和责令后拒不改正两个阶段。"
    "仅核本条罚款根据，不推定实际处罚决定。"
    (fun i r => FactStatus.all (stages.expected.map fun
      | .interference => orderDue.expected i
      | .subsequentRefusal => persistence.expected r))

theorem fine_status (i : Incident) (r : FollowUp) :
    fineDue.expected i r = (orderDue.expected i).and (persistence.expected r) := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, fineDue, stages, FactStatus.all, FactStatus.and_established]

theorem fine_iff (i : Incident) (r : FollowUp) :
    fineDue.expected i r = .established ↔
      (i.visit.lawful = .established ∧ i.visit.covers .protection = .established ∧
        (i.refused = .established ∨ i.obstructed = .established)) ∧
      r.competentOrder = .established ∧ r.refusedAfter = .established := by
  rw [fine_status, FactStatus.and_eq_established_iff, order_iff]
  rcases r with ⟨a,b⟩
  cases a <;> cases b <;> simp [LawSource.SourceText.literalModel, LegalModel.literal, persistence, FactStatus.and]

@[legal_model] def proposedFine : LegalModel (Incident → FollowUp → Nat → FactStatus) :=
  stages.reading.source.literalModel
    "按分核验具体罚款，二千元和二万元均包含。"
    "区间外仅否定此数额，不否定处罚根据。不替机关选择金额。"
    (fun i r fen => if 2000 * 100 ≤ fen ∧ fen ≤ 20000 * 100 then fineDue.expected i r
      else .negated)

theorem amount_cases (i : Incident) (r : FollowUp) (fen : Nat) :
    proposedFine.expected i r fen =
      if fen < 200000 ∨ 2000000 < fen then .negated else fineDue.expected i r := by
  simp only [proposedFine, LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> split <;> first | rfl | omega

theorem endpoints (i : Incident) (r : FollowUp) :
    proposedFine.expected i r 199999 = .negated ∧
    proposedFine.expected i r 200000 = fineDue.expected i r ∧
    proposedFine.expected i r 2000000 = fineDue.expected i r ∧
    proposedFine.expected i r 2000001 = .negated := by
  simp [amount_cases]

theorem joint_excluded (v : Visit) :
    jointReview.expected v = .negated ↔
      v.relevantAtLeastCounty = .negated ∨ v.withinDuties = .negated ∨
      v.joint = .negated ∨ v.lawful = .negated ∨
      v.covers .protection = .negated ∨ v.covers .qualityConstruction = .negated := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, jointReview, subjects,
    FactStatus.all, FactStatus.and_eq_negated_iff]

theorem order_excluded (i : Incident) :
    orderDue.expected i = .negated ↔ i.visit.lawful = .negated ∨
      i.visit.covers .protection = .negated ∨
      (i.refused = .negated ∧ i.obstructed = .negated) := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, orderDue,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem disputed_order (i : Incident) (h : orderDue.expected i = .established)
    (a : FactStatus) (ha : a ≠ .established) :
    fineDue.expected i ⟨a, .established⟩ = .undetermined := by
  rw [fine_status, h, FactStatus.established_and]
  cases a <;> first | rfl | contradiction

-- 仅拒绝检查。缺少后续记录与已确认没有责令改正，结论不同。
example :
    let i : Incident := ⟨⟨.established, .established, .established, .established,
      fun _ => .established⟩, .established, .negated⟩
    jointReview.expected i.visit = .established ∧
    orderDue.expected i = .established ∧
    fineDue.expected i ⟨.undetermined, .undetermined⟩ = .undetermined ∧
    fineDue.expected i ⟨.negated, .undetermined⟩ = .negated ∧
    fineDue.expected i ⟨.established, .negated⟩ = .negated := by decide

-- 保护检查另经核实合法。仅有阻碍也能触发，未联合不自动排除。
example :
    let i : Incident := ⟨⟨.established, .established, .negated, .established,
      fun _ => .established⟩, .negated, .established⟩
    let r : FollowUp := ⟨.established, .established⟩
    jointReview.expected i.visit = .negated ∧
    proposedFine.expected i r 200000 = .established ∧
    proposedFine.expected i r 2000001 = .negated := by decide

-- 仅查质量建设且明确未查保护情况。合法性未明与已否定也分开。
example :
    let test := fun (lawful protection : FactStatus) =>
      fineDue.expected ⟨⟨.established, .established, .established, lawful, fun
        | .qualityConstruction => .established
        | .protection => protection⟩, .established, .undetermined⟩
        ⟨.established, .established⟩
    test .established .negated = .negated ∧
    test .undetermined .established = .undetermined ∧
    test .negated .established = .negated ∧
    test .established .established = .established := by decide

end CnLaw.Semantics.BlackSoil.Inspection
