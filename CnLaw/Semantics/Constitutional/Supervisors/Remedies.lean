import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国监察官法》第63至65条　控告、申诉与纠错
2021-08-20 通过，第68条规定自 2022-01-01 施行。
https://jjw.bjmtg.gov.cn/jjw/c101692/202603/496ccfc1032c40b58db32f2b5e358717.shtml

以适用本法的监察官为观察对象。按同一事件、同一处理分别核证。
否定只排除本条所查条件。未核事实和有争议的定性保留未定。
-/

namespace CnLaw.Semantics.Supervisors.Remedies
open CnLaw CnLaw.Organization

/-- 被控主体类别。 -/
@[legal_model, legal_non_action] inductive Respondent where
  | organ | staff | outside
  deriving DecidableEq

attribute [legal_auxiliary "确认不属两类被控主体的范围外状态"] Respondent.outside

@[legal_model] def respondents : LegalModel (List Respondent) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_049", "2021-08-20"⟩ (.ordinary 63) "1"
    "对于国家机关及其工作人员侵犯监察官权利的行为，监察官有权提出控告。")
    "国家机关或其工作人员侵犯监察官权利时，监察官享有控告权。"
    "核实被控主体与侵权事实，不以机关受理为前提。" [.organ, .staff]

@[legal_model] def respondentTerms :=
  respondents.mapSingleExplicit "对于国家机关及其工作人员侵犯监察官权利的行为，监察官有权提出控告。"
    [.organ, .staff]

@[norm_projection] def complaintProjection : LegalModel.EnumerationProjection respondents :=
  respondentTerms.statement .right "监察官"
    (decode := respondentTerms.decodeExact "有权提出控告"
      "对于国家机关及其工作人员侵犯监察官权利的行为，监察官有权提出控告。")
    (prerequisites := ["国家机关及其工作人员侵犯监察官权利"])

@[legal_auxiliary "把待核分类与已核但不在明列范围中的分类分开"]
private def listed {α : Type} [DecidableEq α] (xs : List α) : Option α → FactStatus
  | none => .undetermined
  | some x => FactStatus.ofBool (decide (x ∈ xs))

@[legal_model] def complaint : LegalModel (Option Respondent → FactStatus → FactStatus) :=
  respondents.withExpected fun who infringement =>
    (listed respondents.expected who).and infringement

theorem complaint_iff (who : Option Respondent) (i : FactStatus) :
    complaint.expected who i = .established ↔
      (who = some .organ ∨ who = some .staff) ∧ i = .established := by
  cases who with
  | none => cases i <;> decide
  | some w => cases w <;> cases i <;> decide

/-- 受理机关的两类履行凭据。通知须针对调查处理结果，及时且送达本人。 -/
@[legal_model, legal_non_action] inductive Receipt where
  | lawfulHandling | timelyPersonalNotice
  deriving DecidableEq

@[legal_model] def receipts : LegalModel (List Receipt) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_049", "2021-08-20"⟩ (.ordinary 63) "2"
    "受理控告的机关应当依法调查处理，并将调查处理结果及时告知本人。")
    "受理后即负调查处理和结果告知两项义务，缺一项即未全部履行。"
    "只查受理后的履行缺项，不从尚未完成推断逾期。" [.lawfulHandling, .timelyPersonalNotice]

@[legal_model] def receiptTerms : LegalModel.EnumerationMapping receipts :=
  receipts.mapEntries [("受理控告的机关应当依法调查处理", [.lawfulHandling]),
    ("并将调查处理结果及时告知本人。", [.timelyPersonalNotice])]

@[norm_projection] def handlingProjection : LegalModel.EnumerationProjection receipts :=
  receiptTerms.statement .duty "受理控告的机关"
    (decode := fun text => do
      guard (text == "依法调查处理，并将调查处理结果及时告知本人")
      let handling ← receiptTerms.decode "受理控告的机关应当依法调查处理"
      let notice ← receiptTerms.decode "并将调查处理结果及时告知本人。"
      return handling ++ notice)
    (prerequisites := ["受理控告"]) (proceduralTiming := some "及时")

@[legal_auxiliary "对给定清单核算是否有尚缺的履行凭据，未核不当作缺失"]
private def missing {α : Type} (trigger : FactStatus) (items : List α)
    (done : α → FactStatus) : FactStatus :=
  trigger.and (FactStatus.all (items.map done)).not

@[legal_model] def handlingGap : LegalModel (FactStatus → (Receipt → FactStatus) → FactStatus) :=
  receipts.withExpected fun accepted => missing accepted receipts.expected

theorem handling_gap_iff (a : FactStatus) (done : Receipt → FactStatus) :
    handlingGap.expected a done = .established ↔ a = .established ∧
      (done .lawfulHandling = .negated ∨ done .timelyPersonalNotice = .negated) := by
  change a.and (FactStatus.all [done .lawfulHandling, done .timelyPersonalNotice]).not =
    .established ↔ _
  simp [FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.all_eq_negated_iff]
  simp [eq_comm (a := FactStatus.negated)]

/-- 第64条和第65条共同列举的处理类别。 -/
@[legal_model, legal_non_action] inductive Measure where
  | governmentSanction | sanction | personnel | outside
  deriving DecidableEq

attribute [legal_auxiliary "已核实不属本条列举处理的比较状态"] Measure.outside

@[legal_model] def contested : LegalModel (List Measure) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_049", "2021-08-20"⟩ (.ordinary 64) "1"
    "监察官对涉及本人的政务处分、处分和人事处理不服的，可以依照规定的程序申请复审、复核，提出申诉。")
    "对其中任一涉及本人的处理不服即可进入本条救济范围。"
    "不要求先确认错误，具体途径与先后依规定程序。" [.governmentSanction, .sanction, .personnel]

@[legal_model] def contestedTerms : LegalModel.EnumerationMapping contested :=
  contested.mapEntries [("政务处分", [.governmentSanction]), ("、处分", [.sanction]), ("人事处理", [.personnel])]

/-- 法定程序类别。 -/
@[legal_model, legal_non_action] inductive Route where
  | reconsideration | review | appeal
  deriving DecidableEq

@[legal_model] def routes : LegalModel (List Route) :=
  contested.withExpected [.reconsideration, .review, .appeal]

@[legal_model] def routeTerms :=
  routes.mapSingleExplicit "监察官对涉及本人的政务处分、处分和人事处理不服的，可以依照规定的程序申请复审、复核，提出申诉。"
    [.reconsideration, .review, .appeal]

@[norm_projection] def challengeProjection : LegalModel.EnumerationProjection routes :=
  routeTerms.statement .permission "监察官"
    (decode := routeTerms.decodeExact "可以依照规定的程序申请复审、复核，提出申诉"
      "监察官对涉及本人的政务处分、处分和人事处理不服的，可以依照规定的程序申请复审、复核，提出申诉。")
    (prerequisites := ["对涉及本人的政务处分、处分和人事处理不服"])

/-- 同一处理与所查监察官的联系，错误和异议均须单独核定。 -/
@[legal_model] structure Decision where
  kind : Option Measure
  personal : FactStatus
  objection : FactStatus
  erroneous : FactStatus

@[legal_model] def challenge : LegalModel (Decision → FactStatus) :=
  contested.withExpected fun d =>
    (listed contested.expected d.kind).and (d.personal.and d.objection)

@[legal_model] def available : LegalModel (Decision → (Route → FactStatus) → Route → FactStatus) :=
  routes.withExpected (fun d procedure r =>
    (challenge.expected d).and ((listed routes.expected (some r)).and (procedure r)))
    (conclusion := "核对本人的异议后，再按所选途径核其规定程序。")

theorem route_iff (d : Decision) (p : Route → FactStatus) (r : Route) :
    available.expected d p r = .established ↔
      (d.kind = some .governmentSanction ∨ d.kind = some .sanction ∨ d.kind = some .personnel) ∧
      d.personal = .established ∧ d.objection = .established ∧ p r = .established := by
  change ((listed contested.expected d.kind).and (d.personal.and d.objection)).and
    ((listed routes.expected (some r)).and (p r)) = .established ↔ _
  have hr : listed routes.expected (some r) = .established := by cases r <;> decide
  simp only [hr, FactStatus.established_and, FactStatus.and_eq_established_iff, and_assoc]
  cases d.kind with
  | none => simp [listed]
  | some k => cases k <;> simp [listed, contested, LegalModel.literal, FactStatus.ofBool]

@[legal_model] def correctable : LegalModel (List Measure) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_049", "2021-08-20"⟩ (.ordinary 65) "1"
    "对监察官的政务处分、处分或者人事处理错误的，应当及时予以纠正")
    "涉及该监察官的三类处理任一错误即须及时纠正，无须其先提出异议。"
    "及时性另核，不设天数。抽取中的有关机关不用于指派具体机关。"
    [.governmentSanction, .sanction, .personnel]

@[legal_model] def correctionTerms :=
  correctable.mapSingleExplicit "对监察官的政务处分、处分或者人事处理错误的，应当及时予以纠正"
    [.governmentSanction, .sanction, .personnel]

@[norm_projection] def correctionProjection : LegalModel.EnumerationProjection correctable :=
  correctionTerms.statement .duty "有关机关"
    (decode := correctionTerms.decodeExact "及时予以纠正"
      "对监察官的政务处分、处分或者人事处理错误的，应当及时予以纠正")
    (prerequisites := ["对监察官的政务处分、处分或者人事处理错误"])
    (proceduralTiming := some "及时")

@[legal_model] def correction : LegalModel (Decision → FactStatus) :=
  correctable.withExpected fun d =>
    (listed correctable.expected d.kind).and (d.personal.and d.erroneous)

/-- 在本人处理范围内，两问分别由不服和错误决定，包含二者未定的组合。 -/
theorem objection_vs_error (d : Decision) (k : Measure) (hk : d.kind = some k)
    (inside : k ≠ .outside) (hp : d.personal = .established) :
    challenge.expected d = d.objection ∧ correction.expected d = d.erroneous := by
  have hc : listed contested.expected d.kind = .established := by
    rw [hk]
    cases k <;> first | contradiction | decide
  change (listed contested.expected d.kind).and (d.personal.and d.objection) = _ ∧
    (listed contested.expected d.kind).and (d.personal.and d.erroneous) = _
  simp only [hc, hp, FactStatus.established_and, and_self]

theorem correction_iff (d : Decision) :
    correction.expected d = .established ↔
      (d.kind = some .governmentSanction ∨ d.kind = some .sanction ∨ d.kind = some .personnel) ∧
        d.personal = .established ∧ d.erroneous = .established := by
  change (listed correctable.expected d.kind).and (d.personal.and d.erroneous) = .established ↔ _
  simp only [FactStatus.and_eq_established_iff]
  cases d.kind with
  | none => simp [listed]
  | some k => cases k <;> simp [listed, correctable, LegalModel.literal, FactStatus.ofBool]

/-- 逐笔核实损害种类。损害发生与归因于本笔处理分别记录。 -/
@[legal_model, legal_non_action] inductive Harm where
  | reputation | economic
  deriving DecidableEq

@[legal_model] structure Injury where
  occurred : FactStatus
  causedByDecision : FactStatus

/-- 名誉救济的三种履行凭据。 -/
@[legal_model, legal_non_action] inductive RedressEvidence where
  | restored | effectsRemoved | apology
  deriving DecidableEq

@[legal_model] def redress : LegalModel (List RedressEvidence) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_049", "2021-08-20"⟩ (.ordinary 65) "1"
    "造成名誉损害的，应当恢复名誉、消除影响、赔礼道歉")
    "承接同句的错误处理，造成名誉损害时三项均须履行。"
    "名誉损害及因果关系须核实，不以经济损失为条件。"
    [.restored, .effectsRemoved, .apology]

@[legal_model] def redressTerms : LegalModel.EnumerationMapping redress :=
  redress.mapEntries [("造成名誉损害的，应当恢复名誉", [.restored]),
    ("消除影响", [.effectsRemoved]), ("赔礼道歉", [.apology])]

@[norm_projection] def reputationProjection : LegalModel.EnumerationProjection redress :=
  redressTerms.statement .duty "有关机关"
    (decode := fun text => do
      if text == "赔礼道歉" then return ← redressTerms.decode text
      guard (text == "恢复名誉、消除影响、赔礼道歉")
      let restoration ← redressTerms.decode "造成名誉损害的，应当恢复名誉"
      let removal ← redressTerms.decode "消除影响"
      let apology ← redressTerms.decode "赔礼道歉"
      return restoration ++ removal ++ apology)
    (prerequisites := ["造成名誉损害"])
    -- 删掉末项的截断句未登记，解码待定。单独的道歉可辨认，但与三项全列不符。
    (variants := [(fun _ => "恢复名誉、消除影响", none)])
    (wrongStatements := ["赔礼道歉"])

@[legal_model] def losses : LegalModel (List Harm) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_049", "2021-08-20"⟩ (.ordinary 65) "1"
    "造成经济损失的，应当赔偿。")
    "同一错误处理造成经济损失时须赔偿。"
    "不以名誉受损为条件，不计算赔偿金额。" [.economic]

@[legal_model] def lossTerms :=
  losses.mapSingleExplicit "造成经济损失的，应当赔偿。" [.economic]

@[norm_projection] def compensationProjection : LegalModel.EnumerationProjection losses :=
  lossTerms.statement .duty "有关机关"
    (decode := lossTerms.decodeExact "赔偿" "造成经济损失的，应当赔偿。")
    (prerequisites := ["造成经济损失"])

@[legal_model] def reputationHarm : LegalModel (List Harm) :=
  redress.withExpected [.reputation]

@[legal_model] def reputationTerm :=
  reputationHarm.mapSingleExplicit "名誉损害" [.reputation]

@[legal_auxiliary "仅在同一损害记录内合取发生和原因两项事实"]
private def linked (i : Injury) : FactStatus :=
  i.occurred.and i.causedByDecision

@[legal_model] def reputationDuty : LegalModel (Decision → (Harm → Injury) → FactStatus) :=
  redress.withExpected fun d injuries =>
    (correction.expected d).and (linked (injuries .reputation))

@[legal_model] def compensation : LegalModel (Decision → (Harm → Injury) → FactStatus) :=
  losses.withExpected fun d injuries =>
    (correction.expected d).and (linked (injuries .economic))

@[legal_model] def redressGap : LegalModel
    (Decision → (Harm → Injury) → (RedressEvidence → FactStatus) → FactStatus) :=
  redress.withExpected fun d injuries =>
    missing (reputationDuty.expected d injuries) redress.expected

theorem redress_gap_iff (d : Decision) (i : Harm → Injury) (done : RedressEvidence → FactStatus) :
    redressGap.expected d i done = .established ↔
      (correction.expected d = .established ∧ (i .reputation).occurred = .established ∧
        (i .reputation).causedByDecision = .established) ∧
      (done .restored = .negated ∨ done .effectsRemoved = .negated ∨ done .apology = .negated) := by
  change ((correction.expected d).and (linked (i .reputation))).and
    (FactStatus.all [done .restored, done .effectsRemoved, done .apology]).not = .established ↔ _
  simp [linked, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.all_eq_negated_iff]
  simp [eq_comm (a := FactStatus.negated)]

theorem compensation_iff (d : Decision) (i : Harm → Injury) :
    compensation.expected d i = .established ↔ correction.expected d = .established ∧
      (i .economic).occurred = .established ∧ (i .economic).causedByDecision = .established := by
  change (correction.expected d).and (linked (i .economic)) = .established ↔ _
  simp only [linked, FactStatus.and_eq_established_iff]

theorem cumulative_remedies (d : Decision) (i : Harm → Injury)
    (h : correction.expected d = .established) :
    reputationDuty.expected d i = (i .reputation).occurred.and (i .reputation).causedByDecision ∧
    compensation.expected d i = (i .economic).occurred.and (i .economic).causedByDecision := by
  change (correction.expected d).and (linked (i .reputation)) = _ ∧
    (correction.expected d).and (linked (i .economic)) = _
  rw [h, FactStatus.established_and, FactStatus.established_and]
  exact ⟨rfl, rfl⟩

/-- 被追责者的责任归属，不代表追责机关。 -/
@[legal_model, legal_non_action] inductive Attribution where
  | direct | nonDirect
  deriving DecidableEq

attribute [legal_auxiliary "排除直接责任后的比较状态，不判断其他责任"] Attribution.nonDirect

@[legal_model] def accountable : LegalModel (List Attribution) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_049", "2021-08-20"⟩ (.ordinary 65) "1"
    "对打击报复的直接责任人员，应当依法追究其责任。")
    "对打击报复负直接责任的人依法被追责，不要求前句的错误处理或损失。"
    "是否属于本句打击报复由外部核定。抽取仅对照向监察官报复的场景，追责机关和责任形式另核。" [.direct]

@[legal_model] def accountableTerms :=
  accountable.mapSingleExplicit "对打击报复的直接责任人员，应当依法追究其责任。" [.direct]

-- .penalty 的人员栏指被追责者。前提沿用抽取的场景限定，不作为逐字引文。
@[norm_projection] def retaliationProjection : LegalModel.EnumerationProjection accountable :=
  accountableTerms.statement .penalty "打击报复的直接责任人员"
    (decode := accountableTerms.decodeExact "依法追究其责任"
      "对打击报复的直接责任人员，应当依法追究其责任。")
    (prerequisites := ["对监察官进行打击报复"])

@[legal_model] def liability : LegalModel (FactStatus → Option Attribution → FactStatus) :=
  accountable.withExpected fun retaliation role =>
    retaliation.and (listed accountable.expected role)

theorem liability_iff (r : FactStatus) (role : Option Attribution) :
    liability.expected r role = .established ↔ r = .established ∧ role = some .direct := by
  cases role with
  | none => cases r <;> decide
  | some a => cases a <;> cases r <;> decide

/-- 已受理、已依法调查处理时，是否缺项仅取决于结果通知的核实状态。 -/
theorem notice_decides (done : Receipt → FactStatus) (h : done .lawfulHandling = .established) :
    handlingGap.expected .established done = (done .timelyPersonalNotice).not := by
  change FactStatus.established.and
    (FactStatus.all [done .lawfulHandling, done .timelyPersonalNotice]).not = _
  rw [h]
  cases done .timelyPersonalNotice <;> rfl

/-- 尚无处理分类时，不能仅凭异议或错误认定本条适用，也不能据此排除。 -/
theorem unclassified (o e : FactStatus) :
    challenge.expected ⟨none, .established, o, e⟩ = FactStatus.undetermined.and o ∧
    correction.expected ⟨none, .established, o, e⟩ = FactStatus.undetermined.and e := by
  cases o <;> cases e <;> decide

/-- 已确认两项名誉救济，第三项未核时，不能认定已尽义务或认定确有缺项。 -/
theorem apology_pending (d : Decision) (i : Harm → Injury) (done : RedressEvidence → FactStatus)
    (h : reputationDuty.expected d i = .established)
    (hr : done .restored = .established) (he : done .effectsRemoved = .established)
    (ha : done .apology = .undetermined) :
    redressGap.expected d i done = .undetermined := by
  change (reputationDuty.expected d i).and
    (FactStatus.all [done .restored, done .effectsRemoved, done .apology]).not = _
  rw [h, hr, he, ha]
  rfl

theorem uncertain_attribution (role : Option Attribution) :
    liability.expected .undetermined role =
      if role = some .nonDirect then .negated else .undetermined := by
  cases role with
  | none => rfl
  | some a => cases a <;> rfl

/-- 明确排除控告条件或履行缺项的情形。两问不共用侵权认定。 -/
theorem complaint_exclusions (who : Option Respondent) (i a : FactStatus) (done : Receipt → FactStatus) :
    (complaint.expected who i = .negated ↔ who = some .outside ∨ i = .negated) ∧
    (handlingGap.expected a done = .negated ↔ a = .negated ∨
      (done .lawfulHandling = .established ∧ done .timelyPersonalNotice = .established)) := by
  constructor
  · cases who with
    | none => cases i <;> decide
    | some w => cases w <;> cases i <;> decide
  · change a.and (FactStatus.all [done .lawfulHandling, done .timelyPersonalNotice]).not =
      .negated ↔ _
    simp [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
      FactStatus.all_eq_established_iff]

/-- 同一处理不涉及本人或明确在范围外时，两条均排除。其余否定条件各自独立。 -/
theorem decision_exclusions (d : Decision) (p : Route → FactStatus) (r : Route) :
    (challenge.expected d = .negated ↔ d.kind = some .outside ∨ d.personal = .negated ∨
      d.objection = .negated) ∧
    (available.expected d p r = .negated ↔ d.kind = some .outside ∨ d.personal = .negated ∨
      d.objection = .negated ∨ p r = .negated) ∧
    (correction.expected d = .negated ↔ d.kind = some .outside ∨ d.personal = .negated ∨
      d.erroneous = .negated) := by
  have hr : listed routes.expected (some r) = .established := by cases r <;> decide
  have hk : listed contested.expected d.kind = .negated ↔ d.kind = some .outside := by
    cases d.kind with
    | none => decide
    | some k => cases k <;> decide
  have he : correctable.expected = contested.expected := rfl
  simp only [available, challenge, correction, LegalModel.withExpected, he, hr,
    FactStatus.established_and, FactStatus.and_eq_negated_iff, hk, or_assoc, iff_self, and_self]

/-- 损害、归因和三项履行凭据分别待核时，不把未知事实本身当作排除理由。 -/
theorem damage_exclusions (d : Decision) (i : Harm → Injury) (done : RedressEvidence → FactStatus) :
    (reputationDuty.expected d i = .negated ↔ correction.expected d = .negated ∨
      (i .reputation).occurred = .negated ∨ (i .reputation).causedByDecision = .negated) ∧
    (compensation.expected d i = .negated ↔ correction.expected d = .negated ∨
      (i .economic).occurred = .negated ∨ (i .economic).causedByDecision = .negated) ∧
    (redressGap.expected d i done = .negated ↔ reputationDuty.expected d i = .negated ∨
      (done .restored = .established ∧ done .effectsRemoved = .established ∧
       done .apology = .established)) := by
  change ((correction.expected d).and (linked (i .reputation)) = .negated ↔ _) ∧
    ((correction.expected d).and (linked (i .economic)) = .negated ↔ _) ∧
    ((reputationDuty.expected d i).and
      (FactStatus.all [done .restored, done .effectsRemoved, done .apology]).not = .negated ↔ _)
  simp [linked, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.all_eq_established_iff]

theorem liability_excluded (r : FactStatus) (role : Option Attribution) :
    liability.expected r role = .negated ↔ r = .negated ∨ role = some .nonDirect := by
  cases role with
  | none => cases r <;> decide
  | some a => cases a <;> cases r <;> decide

-- 权利侵害尚未核实，已经受理的机关仍缺本人结果通知。
example : complaint.expected (some .staff) .undetermined = .undetermined ∧
    handlingGap.expected .established
      (fun r => if r = .lawfulHandling then .established else .negated) = .established := by decide

-- 个人不服且程序允许申诉，错误已排除。复核程序未核。
example :
    let d : Decision := ⟨some .sanction, .established, .established, .negated⟩
    let p : Route → FactStatus := fun r => if r = .appeal then .established else .undetermined
    available.expected d p .appeal = .established ∧
    available.expected d p .review = .undetermined ∧ correction.expected d = .negated := by decide

-- 他人的处理、范围外处理分别排除，不得借用其错误。
example :
    correction.expected ⟨some .personnel, .negated, .established, .established⟩ = .negated ∧
    challenge.expected ⟨some .outside, .established, .established, .established⟩ = .negated := by decide

-- 无异议也应纠错。两种损害并存，仅道歉不足。
example :
    let d : Decision := ⟨some .personnel, .established, .negated, .established⟩
    let i : Harm → Injury := fun _ => ⟨.established, .established⟩
    challenge.expected d = .negated ∧ compensation.expected d i = .established ∧
    redressGap.expected d i (fun x => if x = .apology then .established else .negated) =
      .established := by decide

-- 两种损害均发生，经济损失来自别处，名誉损害归因未核。
example :
    let d : Decision := ⟨some .governmentSanction, .established, .undetermined, .established⟩
    let i : Harm → Injury := fun x =>
      ⟨.established, if x = .economic then .negated else .undetermined⟩
    compensation.expected d i = .negated ∧ reputationDuty.expected d i = .undetermined := by decide

-- 两种损害及归因均已查实，错误仍待核，不能仅凭损害判定救济义务。
example :
    let d : Decision := ⟨some .sanction, .established, .established, .undetermined⟩
    let i : Harm → Injury := fun _ => ⟨.established, .established⟩
    reputationDuty.expected d i = .undetermined ∧ compensation.expected d i = .undetermined := by decide

example : liability.expected .established (some .direct) = .established ∧
    liability.expected .established none = .undetermined ∧
    liability.expected .established (some .nonDirect) = .negated := by decide

example : handlingProjection.decode "依法调查处理，并将调查处理结果及时告知本人" =
    some [.lawfulHandling, .timelyPersonalNotice] ∧
    handlingProjection.decode "依法调查处理" = none := by decide

example : reputationProjection.decode "恢复名誉、消除影响、赔礼道歉" =
    some [.restored, .effectsRemoved, .apology] ∧
    reputationProjection.decode "恢复名誉、消除影响" = none := by decide

-- 直接检验投影中登记的改写及其期望结果。
example : reputationProjection.variants.all (fun (edit, expected) =>
    let original := "恢复名誉、消除影响、赔礼道歉"
    edit original != original &&
      (reputationProjection.decode (edit original)).map
        (fun actual => decide (actual.Perm redress.expected)) == expected) = true := by decide

example : (reputationProjection.decode "赔礼道歉").map
    (fun actual => decide (actual.Perm redress.expected)) = some false := by decide

end CnLaw.Semantics.Supervisors.Remedies
