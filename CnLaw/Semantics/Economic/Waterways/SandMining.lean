import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.FixedFine

/-!
# 《中华人民共和国航道法》第36、43条的采砂责任
2016年7月2日修正并施行的文本
https://jtyst.fujian.gov.cn/mzwgk/zcfg/fl/201910/t20191018_5070010.htm
-/
namespace CnLaw.Semantics.Waterways.SandMining
open CnLaw CnLaw.Organization CnLaw.Semantics.FixedFine

@[legal_model, legal_non_action] inductive Clause where
  | riverDuty | riverBan | navigationBan | referral | sanctions
  deriving DecidableEq

@[legal_model] def riverDutyModel : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_046", "2016-07-02"⟩ 36 "1"
    "在河道内采砂，应当依照有关法律、行政法规的规定进行。").literalModel
    "河道内采砂触发依法作业义务。" "限第36条第1款的首句。" [.riverDuty]

@[legal_model] def riverDutyMap : LegalModel.EnumerationMapping riverDutyModel :=
  riverDutyModel.mapSingleExplicit "在河道内采砂，应当依照有关法律、行政法规的规定进行" [.riverDuty]

@[norm_projection] def riverDutyProjection : LegalModel.EnumerationProjection riverDutyModel :=
  riverDutyMap.statement .duty "采砂单位或个人"
    (decode := riverDutyMap.decodeExact "依照有关法律、行政法规的规定进行" "在河道内采砂，应当依照有关法律、行政法规的规定进行")
    (prerequisites := ["在河道内采砂"])

@[legal_model] def riverBanModel : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_046", "2016-07-02"⟩ 36 "1"
    "禁止在河道内依法划定的砂石禁采区采砂、无证采砂、未按批准的范围和作业方式采砂等非法采砂行为。").literalModel
    "禁止列举及其他依法认定的非法采砂行为。" "限第36条第1款的第二句。" [.riverBan]

@[legal_model] def riverBanMap : LegalModel.EnumerationMapping riverBanModel :=
  riverBanModel.mapSingleExplicit "禁止在河道内依法划定的砂石禁采区采砂、无证采砂、未按批准的范围和作业方式采砂等非法采砂行为" [.riverBan]

@[norm_projection] def riverBanProjection : LegalModel.EnumerationProjection riverBanModel :=
  riverBanMap.statement .prohibition "任何单位或个人"

@[legal_model] def navigationBanModel : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_046", "2016-07-02"⟩ 36 "2"
    "在航道和航道保护范围内采砂，不得损害航道通航条件。").literalModel
    "在任一区域采砂均受不得损害通航条件的约束。" "限第36条第2款的通航保护。" [.navigationBan]

@[legal_model] def navigationBanMap : LegalModel.EnumerationMapping navigationBanModel :=
  navigationBanModel.mapSingleExplicit "在航道和航道保护范围内采砂，不得损害航道通航条件" [.navigationBan]

@[norm_projection] def navigationBanProjection : LegalModel.EnumerationProjection navigationBanModel :=
  navigationBanMap.statement .prohibition "采砂单位或个人"
    (decode := navigationBanMap.decodeExact "不得损害航道通航条件" "在航道和航道保护范围内采砂，不得损害航道通航条件")
    (prerequisites := ["在航道和航道保护范围内采砂"])

@[legal_model] def referralModel : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_046", "2016-07-02"⟩ 43 "1"
    "在河道内依法划定的砂石禁采区采砂、无证采砂、未按批准的范围和作业方式采砂等非法采砂的，依照有关法律、行政法规的规定处罚。").literalModel
    "非法采砂转致其他法源确定处罚。" "限第43条第1款的处罚转致。" [.referral]

@[legal_model] def referralMap : LegalModel.EnumerationMapping referralModel :=
  referralModel.mapSingleExplicit "在河道内依法划定的砂石禁采区采砂、无证采砂、未按批准的范围和作业方式采砂等非法采砂的，依照有关法律、行政法规的规定处罚" [.referral]

@[norm_projection] def referralProjection : LegalModel.EnumerationProjection referralModel :=
  referralMap.statement .penalty "有关法律、行政法规规定的处罚机关"
    (decode := referralMap.decodeExact "依照有关法律、行政法规的规定处罚" "在河道内依法划定的砂石禁采区采砂、无证采砂、未按批准的范围和作业方式采砂等非法采砂的，依照有关法律、行政法规的规定处罚")
    (prerequisites := ["在河道内依法划定的砂石禁采区采砂、无证采砂、未按批准的范围和作业方式采砂等非法采砂"])

@[legal_model] def sanctionsModel : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_046", "2016-07-02"⟩ 43 "2"
    "违反本法规定，在航道和航道保护范围内采砂，损害航道通航条件的，由负责航道管理的部门责令停止违法行为，没收违法所得，可以扣押或者没收非法采砂船舶，并处五万元以上三十万元以下罚款；造成损失的，依法承担赔偿责任。").literalModel
    "行政处理由负责航道管理的部门实施，损失赔偿由责任人依法承担。" "限第43条第2款的专项责任。" [.sanctions]

@[legal_model] def sanctionsMap : LegalModel.EnumerationMapping sanctionsModel :=
  sanctionsModel.mapSingleExplicit "违反本法规定，在航道和航道保护范围内采砂，损害航道通航条件的，由负责航道管理的部门责令停止违法行为，没收违法所得，可以扣押或者没收非法采砂船舶，并处五万元以上三十万元以下罚款；造成损失的，依法承担赔偿责任" [.sanctions]

@[norm_projection] def sanctionsProjection : LegalModel.EnumerationProjection sanctionsModel :=
  sanctionsMap.statement .penalty "负责航道管理的部门"
    (decode := sanctionsMap.decodeExact "责令停止违法行为，没收违法所得，可以扣押或者没收非法采砂船舶，并处五万元以上三十万元以下罚款；造成损失的，依法承担赔偿责任" "违反本法规定，在航道和航道保护范围内采砂，损害航道通航条件的，由负责航道管理的部门责令停止违法行为，没收违法所得，可以扣押或者没收非法采砂船舶，并处五万元以上三十万元以下罚款；造成损失的，依法承担赔偿责任")
    (prerequisites := ["违反本法规定，在航道和航道保护范围内采砂，损害航道通航条件"])
    (quantityConstraint := some "五万元以上三十万元以下")

/-- 同一作业。区域字段分别表示在相应区域采砂，禁采区须依法划定。
deviation 是对“未按批准的范围和作业方式”的整体认定。 -/
@[legal_model] structure Mining where
  river : FactStatus
  closedZone : FactStatus
  unlicensed : FactStatus
  deviation : FactStatus
  otherIllegal : FactStatus
  channel : FactStatus
  protectedArea : FactStatus
  impairs : FactStatus

@[legal_model] structure Duties where
  followRiverLaw : FactStatus
  illegalRiverMining : FactStatus
  protectNavigation : FactStatus
  navigationBreach : FactStatus

@[legal_model] def duties : LegalModel (Mining → Duties) :=
  ⟨{ source := .inEdition ⟨"cn_05_046", "2016-07-02"⟩ 36 "1"
        "在河道内采砂，应当依照有关法律、行政法规的规定进行。禁止在河道内依法划定的砂石禁采区采砂、无证采砂、未按批准的范围和作业方式采砂等非法采砂行为。"
     supporting := [⟨navigationBanModel.reading.source, .relatedProvision, "第二款独立保护通航条件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "河道内作业即须依法进行。河道非法采砂与损害通航条件分别认定。"
     assumptions := ["航道与航道保护范围按适用地域的并集理解。"]
     externalFacts := ["各区域内作业、各项非法情形及采砂对通航条件的损害分别核实。"]
     scopeNote := "限本法适用范围内的同一次采砂。其他非法情形须有独立依据。" },
   fun m =>
     let area := m.channel.or m.protectedArea
     { followRiverLaw := m.river
       illegalRiverMining := m.river.and (FactStatus.any
         [m.closedZone, m.unlicensed, m.deviation, m.otherIllegal])
       protectNavigation := area
       navigationBreach := area.and m.impairs }⟩

theorem river_iff (m : Mining) :
    (duties.expected m).followRiverLaw = m.river ∧
    ((duties.expected m).illegalRiverMining = .established ↔
      m.river = .established ∧ (m.closedZone = .established ∨ m.unlicensed = .established ∨
        m.deviation = .established ∨ m.otherIllegal = .established)) ∧
    ((duties.expected m).illegalRiverMining = .negated ↔
      m.river = .negated ∨ (m.closedZone = .negated ∧ m.unlicensed = .negated ∧
        m.deviation = .negated ∧ m.otherIllegal = .negated)) := by
  simp [duties, FactStatus.any, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem navigation_status (m : Mining) :
    (duties.expected m).protectNavigation = FactStatus.any [m.channel, m.protectedArea] ∧
    (duties.expected m).navigationBreach =
      FactStatus.all [FactStatus.any [m.channel, m.protectedArea], m.impairs] := by
  simp [duties, FactStatus.all, FactStatus.any, FactStatus.and_established, FactStatus.or_negated]

/-- 拟作的一次行政处理。两个船舶字段针对同一艘船的同次选择。
takeProceeds 表示包含没收违法所得的处理要求，不预设有正额所得。 -/
@[legal_model] structure Proposal where
  orderStop : Bool
  takeProceeds : Bool
  detain : Bool
  confiscate : Bool
  fen : Nat

/-- 本款普通处理方案的内容检验。船舶措施可不选，选择时另核对象。 -/
@[legal_model] def plan : LegalModel (Proposal → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_046", "2016-07-02"⟩ 43 "2"
        "违反本法规定，在航道和航道保护范围内采砂，损害航道通航条件的，由负责航道管理的部门责令停止违法行为，没收违法所得，可以扣押或者没收非法采砂船舶，并处五万元以上三十万元以下罚款；造成损失的，依法承担赔偿责任。"
     methods := [.literal]
     conclusion := "责停、没收违法所得与并处罚款均须列入。可以扣押或者没收非法采砂船舶。"
     assumptions := ["以分计，零为漏罚。单次选择不从或者推出可同时选两项。"]
     scopeNote := "检验法定内容，不判断执行可能性、先后处置、减免或个案裁量。"
     externalFacts := ["所涉船舶是否属于非法采砂船舶。"] },
   fun p vessel =>
     let required := p.orderStop && p.takeProceeds && accepts (.band false 50000 300000) p.fen
     let choice := match p.detain, p.confiscate with
       | false, false => FactStatus.established
       | true, true => FactStatus.negated
       | _, _ => vessel
     (FactStatus.ofBool required).and choice⟩

@[legal_model] structure Review where
  refer : FactStatus
  special : FactStatus
  supportedPlan : FactStatus
  compensate : FactStatus

@[legal_model] def review : LegalModel (Mining → Proposal → FactStatus → FactStatus → Review) :=
  ⟨{ source := .inEdition ⟨"cn_05_046", "2016-07-02"⟩ 43 "2"
        "违反本法规定，在航道和航道保护范围内采砂，损害航道通航条件的，由负责航道管理的部门责令停止违法行为，没收违法所得，可以扣押或者没收非法采砂船舶，并处五万元以上三十万元以下罚款；造成损失的，依法承担赔偿责任。"
     supporting := [⟨referralModel.reading.source, .relatedProvision, "第一款转致处罚。"⟩,
       ⟨duties.reading.source, .relatedProvision, "第三十六条第一款列明非法采砂。"⟩,
       ⟨navigationBanModel.reading.source, .relatedProvision, "违反第二款即满足本处违反本法规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "分别核对转致、专项责任和负责航道管理的部门拟作的处理。有因果关系的损失另触发赔偿。"
     scopeNote := "不合计处罚，不计算赔偿额。方案未获本款支持不表示免除责任。"
     externalFacts := ["同次采砂事实、船舶属性和由该行为造成的损失。"] },
   fun m p vessel loss =>
     let d := duties.expected m
     { refer := d.illegalRiverMining
       special := d.navigationBreach
       supportedPlan := d.navigationBreach.and (plan.expected p vessel)
       compensate := d.navigationBreach.and loss }⟩

theorem plan_iff (p : Proposal) (v : FactStatus) :
    plan.expected p v = .established ↔
      ((p.orderStop = true ∧ p.takeProceeds = true) ∧
        5000000 ≤ p.fen ∧ p.fen ≤ 30000000) ∧
      ((p.detain = false ∧ p.confiscate = false) ∨
        (p.detain ≠ p.confiscate ∧ v = .established)) := by
  obtain ⟨s, g, d, c, n⟩ := p
  cases d <;> cases c <;>
    simp [plan, FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff, accepts_band]

theorem review_status (m : Mining) (p : Proposal) (v l : FactStatus) :
    let r := review.expected m p v l
    let harm := FactStatus.all [FactStatus.any [m.channel, m.protectedArea], m.impairs]
    r.refer = (duties.expected m).illegalRiverMining ∧
    r.special = harm ∧ r.supportedPlan = harm.and (plan.expected p v) ∧
    r.compensate = harm.and l := by
  simp [review, (navigation_status m).2]

theorem no_harm (m : Mining) (p : Proposal) (v l : FactStatus) (h : m.impairs = .negated) :
    let r := review.expected m p v l
    r.special = .negated ∧ r.supportedPlan = .negated ∧ r.compensate = .negated := by
  simp [review, duties, h, FactStatus.and_negated, FactStatus.negated_and]

theorem compensation_iff (m : Mining) (p : Proposal) (v l : FactStatus) :
    (review.expected m p v l).compensate = .established ↔
      ((m.channel = .established ∨ m.protectedArea = .established) ∧
        m.impairs = .established) ∧ l = .established := by
  simp only [review, duties, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem plan_pending_iff (p : Proposal) (v : FactStatus) :
    plan.expected p v = .undetermined ↔
      ((p.orderStop = true ∧ p.takeProceeds = true) ∧
        5000000 ≤ p.fen ∧ p.fen ≤ 30000000) ∧
      p.detain ≠ p.confiscate ∧ v = .undetermined := by
  obtain ⟨s, g, d, c, n⟩ := p
  cases d <;> cases c <;>
    simp [plan, FactStatus.and_eq_undetermined_iff, FactStatus.ofBool_ne_undetermined,
      FactStatus.ofBool_eq_negated_iff, accepts_band, and_assoc]

/-- 即使转致事由已成立，能否依第二款处理仍取决于通航条件受损与否。 -/
theorem independent_routes (p : Proposal) (v l h : FactStatus) :
    let m : Mining := ⟨.established, .undetermined, .established, .undetermined,
      .undetermined, .negated, .established, h⟩
    let r := review.expected m p v l
    r.refer = .established ∧ r.special = h ∧ r.compensate = h.and l := by
  cases h <;> exact ⟨rfl, rfl, rfl⟩

theorem fine_edges (v : FactStatus) :
    let check := fun n => plan.expected ⟨true, true, false, false, n⟩ v
    check 0 = .negated ∧ check 4999999 = .negated ∧ check 5000000 = .established ∧
    check 30000000 = .established ∧ check 30000001 = .negated := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- 未认定任何第一款事由，仍可能违反第二款。损失未定不阻却行政处理。 -/
example :
    let m : Mining := ⟨.established, .negated, .negated, .negated, .negated,
      .established, .undetermined, .established⟩
    let p : Proposal := ⟨true, true, false, false, 5000000⟩
    let r := review.expected m p .undetermined .undetermined
    r.refer = .negated ∧ r.special = .established ∧ r.supportedPlan = .established ∧
    r.compensate = .undetermined ∧
    (review.expected m { p with takeProceeds := false } .established .established).supportedPlan =
      .negated := by decide

example :
    let p : Proposal := ⟨true, true, true, false, 30000000⟩
    plan.expected p .undetermined = .undetermined ∧
    plan.expected p .negated = .negated ∧ plan.expected p .established = .established ∧
    plan.expected { p with detain := false, confiscate := true } .established = .established ∧
    plan.expected { p with confiscate := true } .established = .negated ∧
    plan.expected { p with orderStop := false } .undetermined = .negated := by decide

end CnLaw.Semantics.Waterways.SandMining
