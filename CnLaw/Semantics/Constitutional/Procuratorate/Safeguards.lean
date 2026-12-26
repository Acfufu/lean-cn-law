import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国人民检察院组织法》第47、48条 办案受干预时的保障与责任

2018-10-26 修订，依第53条自 2019-01-01 施行。
https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml

逐次核查同一行为人、同一行为及所涉办案过程。违法性包括犯罪情形，两条共用该认定。
违法违纪、职权与职责范围、是否属于干预或过问等均须外部核定。待核用 undetermined。
-/

namespace CnLaw.Semantics.Constitutional.Procuratorate.Safeguards
open CnLaw CnLaw.Organization

/-- 各款的事实要件或履行标准。干预、插手和内部过问均含相应主体资格。 -/
@[legal_model, legal_non_action] inductive Criterion where
  | requestToProcurator | beyondDuties
  | intervention | meddling | internalInquiry
  | unlawful | disciplinary
  | necessaryProtection | impedes | lawfulExercise
  deriving DecidableEq

/-- 第47条第1款，要求对象为检察官且事项超出法定职责时命中禁止。 -/
@[legal_model] def demand : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_004", "2018-10-26"⟩ (.ordinary 47) "1"
    "任何单位或者个人不得要求检察官从事超出法定职责范围的事务").literalModel
    "要求对象为检察官且事项超出法定职责时命中禁止。" "不以实际照办为条件，职责范围另核。"
    [.requestToProcurator, .beyondDuties]

@[legal_model] def demandMap : LegalModel.EnumerationMapping demand :=
  demand.mapSingleExplicit "任何单位或者个人不得要求检察官从事超出法定职责范围的事务"
    [.requestToProcurator, .beyondDuties]

@[norm_projection] def demandProjection : LegalModel.EnumerationProjection demand :=
  demandMap.statement .prohibition "任何单位或者个人"
    (decode := demandMap.decodeExact
      "不得要求检察官从事超出法定职责范围的事务"
      "任何单位或者个人不得要求检察官从事超出法定职责范围的事务")
    (wrongActors := ["检察长"])
    (variants := [(fun _ => "不得要求检察官从事法定职责范围内的事务", none), (fun _ => "", none)])

/-- 第47条第2款，两类情形任一成立就须全面如实记录并报告。 -/
@[legal_model] def notice : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_004", "2018-10-26"⟩ (.ordinary 47) "2"
    "对于领导干部等干预司法活动、插手具体案件处理，或者人民检察院内部人员过问案件情况的，办案人员应当全面如实记录并报告").literalModel
    "两类情形任一成立就须全面如实记录并报告。" "第一类包括领导干部等干预司法活动或插手具体案件处理，等的外延由外部核定。"
    [.intervention, .meddling, .internalInquiry]

@[legal_model] def noticeMap : LegalModel.EnumerationMapping notice :=
  notice.mapSingleExplicit "对于领导干部等干预司法活动、插手具体案件处理，或者人民检察院内部人员过问案件情况的，办案人员应当全面如实记录并报告"
    [.intervention, .meddling, .internalInquiry]

@[norm_projection] def noticeProjection : LegalModel.EnumerationProjection notice :=
  noticeMap.statement .duty "办案人员"
    (decode := noticeMap.decodeExact
      "对于领导干部等干预司法活动、插手具体案件处理，或者人民检察院内部人员过问案件情况的，应当全面如实记录并报告"
      "对于领导干部等干预司法活动、插手具体案件处理，或者人民检察院内部人员过问案件情况的，办案人员应当全面如实记录并报告")
    (prerequisites := ["领导干部等干预司法活动、插手具体案件处理", "人民检察院内部人员过问案件情况"])
    (wrongActors := ["有关机关"])
    (variants := [(fun _ => "应当全面如实记录或者报告", none), (fun _ => "", none)])

/-- 第47条第2款，就本款所述干预、插手或过问，违法或违纪均进入有关机关按情节轻重追责的范围。 -/
@[legal_model] def misconduct : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_004", "2018-10-26"⟩ (.ordinary 47) "2"
    "有违法违纪情形的，由有关机关根据情节轻重追究行为人的责任").literalModel
    "就本款所述干预、插手或过问，违法或违纪均进入有关机关按情节轻重追责的范围。" "不从记录情况推定违法违纪或责任轻重。"
    [.unlawful, .disciplinary]

@[legal_model] def misconductMap : LegalModel.EnumerationMapping misconduct :=
  misconduct.mapSingleExplicit "有违法违纪情形的，由有关机关根据情节轻重追究行为人的责任"
    [.unlawful, .disciplinary]

@[norm_projection] def misconductProjection : LegalModel.EnumerationProjection misconduct :=
  misconductMap.statement .penalty "有关机关"
    (decode := misconductMap.decodeExact
      "有违法违纪情形的，根据情节轻重追究行为人的责任"
      "有违法违纪情形的，由有关机关根据情节轻重追究行为人的责任")
    (prerequisites := ["有违法违纪情形"])
    (wrongActors := ["办案人员"])
    (variants := [(fun _ => "有违法违纪情形的，一律免予追究行为人的责任", none), (fun _ => "", none)])

/-- 第48条第1款，检察院须采取维护办案安全的必要措施。 -/
@[legal_model] def safety : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_004", "2018-10-26"⟩ (.ordinary 48) "1"
    "人民检察院采取必要措施，维护办案安全").literalModel
    "检察院须采取维护办案安全的必要措施。" "核查措施是否到位，无须先发生妨碍，不以未出事故代替措施。"
    [.necessaryProtection]

@[legal_model] def safetyMap : LegalModel.EnumerationMapping safety :=
  safety.mapSingleExplicit "人民检察院采取必要措施，维护办案安全"
    [.necessaryProtection]

@[norm_projection] def safetyProjection : LegalModel.EnumerationProjection safety :=
  safetyMap.statement .duty "人民检察院"
    (decode := safetyMap.decodeExact
      "采取必要措施，维护办案安全"
      "人民检察院采取必要措施，维护办案安全")
    (wrongActors := ["办案人员"])
    (variants := [(fun _ => "发生妨碍后才采取必要措施，维护办案安全", none), (fun _ => "", none)])

/-- 第48条第1款，妨碍检察院依法行使职权的违法犯罪行为进入依法追责范围。 -/
@[legal_model] def obstruction : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_004", "2018-10-26"⟩ (.ordinary 48) "1"
    "对妨碍人民检察院依法行使职权的违法犯罪行为，依法追究法律责任").literalModel
    "妨碍检察院依法行使职权的违法犯罪行为进入依法追责范围。" "违法包括犯罪，不限于犯罪。单有违纪不足以证明违法。"
    [.impedes, .lawfulExercise, .unlawful]

@[legal_model] def obstructionMap : LegalModel.EnumerationMapping obstruction :=
  obstruction.mapSingleExplicit "对妨碍人民检察院依法行使职权的违法犯罪行为，依法追究法律责任"
    [.impedes, .lawfulExercise, .unlawful]

@[norm_projection] def obstructionProjection : LegalModel.EnumerationProjection obstruction :=
  obstructionMap.statement .penalty "妨碍人民检察院依法行使职权的违法犯罪行为人"
    (decode := obstructionMap.decodeExact
      "依法追究法律责任"
      "对妨碍人民检察院依法行使职权的违法犯罪行为，依法追究法律责任")
    (prerequisites := ["妨碍人民检察院依法行使职权的违法犯罪行为"])
    (wrongActors := ["人民检察院"])
    (variants := [(fun _ => "仅构成犯罪才追究法律责任", none), (fun _ => "", none)])

/-- 区分不触发、触发待核，以及触发后的三种履行证据状态。 -/
@[legal_model, legal_non_action] inductive Performance where
  | outside | scopePending | fulfilled | deficient | evidencePending
  deriving DecidableEq

-- 第47条第2款列出触发情形并规定义务。以下五项仅编码核验结果，不向原文增列情形。
attribute [legal_auxiliary "三项触发事实均已排除，本款记录报告义务不适用"]
  Performance.outside
attribute [legal_auxiliary "触发事实尚无一项成立且仍有待核项，暂不评价履行"]
  Performance.scopePending
attribute [legal_auxiliary "触发后全面记录、如实记录和报告三项均获证实的汇总结果"]
  Performance.fulfilled
attribute [legal_auxiliary "触发后至少一项履行要求明确未满足，不据此判定行为人责任"]
  Performance.deficient
attribute [legal_auxiliary "已触发且尚无明确缺项，但履行证据仍有待核项"]
  Performance.evidencePending

/-- 记录是否全面、是否如实及是否报告分别核验。无记录时，全面记录条件不成立。 -/
@[legal_model] structure FileEvidence where
  completeRecord : FactStatus
  truthfulRecord : FactStatus
  reported : FactStatus

@[legal_model] def performance (trigger : FactStatus) (e : FileEvidence) : Performance :=
  match trigger with
  | .negated => .outside
  | .undetermined => .scopePending
  | .established =>
    match e.completeRecord.and (e.truthfulRecord.and e.reported) with
    | .established => .fulfilled
    | .negated => .deficient
    | .undetermined => .evidencePending

/-- 两条追责输出均只判断相应追责条件，允许并存。安全措施字段表示实际履行。 -/
@[legal_model] structure Review where
  forbiddenDemand : FactStatus
  recordAndReport : Performance
  responsibilityBySeverity : FactStatus
  safetyMeasuresMet : FactStatus
  obstructionLiability : FactStatus
  deriving DecidableEq

/-- 第47条第2款按前后句同一事件理解。履行情况不决定行为人责任。 -/
@[legal_model] def review : LegalModel ((Criterion → FactStatus) → FileEvidence → Review) :=
  ⟨{ source := notice.reading.source
     supporting := [
       ⟨demand.reading.source, .relatedProvision, "第47条第1款另查超职责要求。"⟩,
       ⟨misconduct.reading.source, .relatedProvision, "有关机关根据情节轻重追究行为人责任。"⟩,
       ⟨safety.reading.source, .relatedProvision, "第48条首句另查必要措施。"⟩,
       ⟨obstruction.reading.source, .relatedProvision, "第48条后句另查妨碍依法行使职权。"⟩]
     methods := [.literal, .systematic]
     conclusion := "办案人员遇任一类情形均须全面如实记录并报告。另核两条追责要件。"
     scopeNote := "不推定违法违纪、责任形式或两条并用时的处罚结果。"
     externalFacts := ["各要件由外部按同一行为认定。办案人员记录与报告逐项取证。"] },
   fun f e =>
     let trigger := FactStatus.any (notice.expected.map f)
     { forbiddenDemand := FactStatus.all (demand.expected.map f)
       recordAndReport := performance trigger e
       responsibilityBySeverity := trigger.and (FactStatus.any (misconduct.expected.map f))
       safetyMeasuresMet := FactStatus.all (safety.expected.map f)
       obstructionLiability := FactStatus.all (obstruction.expected.map f) }⟩

/-- 第47条第1款。对象和事务范围缺一不可，已查明缺一项时其余待核不影响排除。 -/
theorem demand_limits (f : Criterion → FactStatus) (e : FileEvidence) :
    (review.expected f e).forbiddenDemand =
      (f .requestToProcurator).and (f .beyondDuties) := by
  change (f .requestToProcurator).and ((f .beyondDuties).and .established) = _
  rw [FactStatus.and_established]

/-- 第47条第2款。范围未核时不能因没有报告而径认未履行。 -/
theorem reporting_scope (f : Criterion → FactStatus) (e : FileEvidence) :
    (review.expected f e).recordAndReport =
      performance ((f .intervention).or ((f .meddling).or (f .internalInquiry))) e := by
  change performance ((f .intervention).or ((f .meddling).or ((f .internalInquiry).or .negated))) e = _
  rw [FactStatus.or_negated]

/-- 第47条第2款。完整履行同时要求两方面的记录质量和实际报告。 -/
theorem fulfillment_iff (f : Criterion → FactStatus) (e : FileEvidence) :
    (review.expected f e).recordAndReport = .fulfilled ↔
      (f .intervention = .established ∨ f .meddling = .established ∨ f .internalInquiry = .established) ∧
      e.completeRecord = .established ∧ e.truthfulRecord = .established ∧
      e.reported = .established := by
  rw [reporting_scope, ← FactStatus.or_eq_established_iff (f .meddling), ← FactStatus.or_eq_established_iff,
    ← FactStatus.and_eq_established_iff, ← FactStatus.and_eq_established_iff]
  unfold performance
  cases (f .intervention).or ((f .meddling).or (f .internalInquiry)) <;>
    cases e.completeRecord.and (e.truthfulRecord.and e.reported) <;> decide

/-- 第47条第2款。一项明确缺失即可确认不齐，其他凭证可以仍待核。 -/
theorem deficiency_iff (f : Criterion → FactStatus) (e : FileEvidence) :
    (review.expected f e).recordAndReport = .deficient ↔
      (f .intervention = .established ∨ f .meddling = .established ∨ f .internalInquiry = .established) ∧
      (e.completeRecord = .negated ∨ e.truthfulRecord = .negated ∨ e.reported = .negated) := by
  rw [reporting_scope, ← FactStatus.or_eq_established_iff (f .meddling), ← FactStatus.or_eq_established_iff,
    ← FactStatus.and_eq_negated_iff, ← FactStatus.and_eq_negated_iff]
  unfold performance
  cases (f .intervention).or ((f .meddling).or (f .internalInquiry)) <;>
    cases e.completeRecord.and (e.truthfulRecord.and e.reported) <;> decide

/-- 第47条第2款。定性待核不阻断记录报告，办案人员已经报告也不消灭追责条件。 -/
theorem severity_scope (f : Criterion → FactStatus) (e : FileEvidence) :
    (review.expected f e).responsibilityBySeverity =
      ((f .intervention).or ((f .meddling).or (f .internalInquiry))).and ((f .unlawful).or (f .disciplinary)) := by
  change ((f .intervention).or ((f .meddling).or ((f .internalInquiry).or .negated))).and
    ((f .unlawful).or ((f .disciplinary).or .negated)) = _
  rw [FactStatus.or_negated, FactStatus.or_negated]

/-- 第48条。是否已经妨碍行使职权不改变必要措施的履行标准。 -/
theorem protection_independent (f : Criterion → FactStatus) (e : FileEvidence) :
    (review.expected f e).safetyMeasuresMet = f .necessaryProtection := by
  exact FactStatus.and_established _

/-- 第48条。违法、妨碍及依法行使职权分别取证，任一明确排除均阻断本句追责。 -/
theorem obstruction_scope (f : Criterion → FactStatus) (e : FileEvidence) :
    (review.expected f e).obstructionLiability =
      (f .impedes).and ((f .lawfulExercise).and (f .unlawful)) := by
  change (f .impedes).and ((f .lawfulExercise).and ((f .unlawful).and .established)) = _
  rw [FactStatus.and_established]

/-- 同一妨碍行为已满足第48条后句时，第47条追责条件只剩干预或过问范围待查。 -/
theorem overlap_reduction (f : Criterion → FactStatus) (e : FileEvidence)
    (h : (review.expected f e).obstructionLiability = .established) :
    (review.expected f e).responsibilityBySeverity =
      (f .intervention).or ((f .meddling).or (f .internalInquiry)) := by
  rw [obstruction_scope, FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff] at h
  rw [severity_scope, h.2.2, FactStatus.established_or, FactStatus.and_established]

/-- 第47条第2款。未触发、范围未明、履行证据未明三种情形互不替代。 -/
theorem unresolved_paths (f : Criterion → FactStatus) (e : FileEvidence) :
    let scope := (f .intervention).or ((f .meddling).or (f .internalInquiry))
    let result := (review.expected f e).recordAndReport
    (result = .outside ↔ scope = .negated) ∧
    (result = .scopePending ↔ scope = .undetermined) ∧
    (result = .evidencePending ↔ scope = .established ∧
      e.completeRecord.and (e.truthfulRecord.and e.reported) = .undetermined) := by
  dsimp only
  rw [reporting_scope]
  unfold performance
  cases (f .intervention).or ((f .meddling).or (f .internalInquiry)) <;>
    cases e.completeRecord.and (e.truthfulRecord.and e.reported) <;> decide

/-- 已知内部过问，全面且如实记录，但报告证据待核时，不能按已履行或缺报处理。 -/
theorem pending_report (f : Criterion → FactStatus) (h : f .internalInquiry = .established) :
    (review.expected f ⟨.established, .established, .undetermined⟩).recordAndReport =
      .evidencePending := by
  rw [reporting_scope, h, FactStatus.or_established, FactStatus.or_established]
  rfl

/-- 违纪已核、违法已排除时，即使妨碍依法行使职权也不能以违纪替代第48条的违法条件。 -/
theorem discipline_only (f : Criterion → FactStatus) (e : FileEvidence)
    (hd : f .disciplinary = .established) (hu : f .unlawful = .negated) :
    (review.expected f e).responsibilityBySeverity =
      (f .intervention).or ((f .meddling).or (f .internalInquiry)) ∧
    (review.expected f e).obstructionLiability = .negated := by
  rw [severity_scope, obstruction_scope, hd, hu, FactStatus.or_established,
    FactStatus.and_established, FactStatus.and_negated, FactStatus.and_negated]
  exact ⟨rfl, rfl⟩

-- 仅内部过问，定性待核。明确没有报告与缺少报告凭证不同。
example :
    let f : Criterion → FactStatus := fun
      | .internalInquiry => .established
      | .intervention | .meddling | .impedes => .negated
      | _ => .undetermined
    review.expected f ⟨.established, .established, .negated⟩ =
      ⟨.undetermined, .deficient, .undetermined, .undetermined, .negated⟩ ∧
    (review.expected f ⟨.established, .established, .undetermined⟩).recordAndReport =
      .evidencePending := by decide

-- 插手具体案件并妨碍依法行使职权，违法已核实。已报告不排除并行追责条件。
example :
    let f : Criterion → FactStatus := fun
      | .meddling | .impedes | .lawfulExercise | .unlawful | .necessaryProtection => .established
      | _ => .negated
    review.expected f ⟨.established, .established, .established⟩ =
      ⟨.negated, .fulfilled, .established, .established, .established⟩ := by decide

-- 同一妨碍行为，干预等范围已排除或仍待查，均不据缺报认定违反报告义务。
example :
    let f : FactStatus → Criterion → FactStatus := fun scope => fun
      | .intervention => scope
      | .meddling | .internalInquiry | .necessaryProtection => .negated
      | _ => .established
    let e : FileEvidence := ⟨.negated, .negated, .negated⟩
    review.expected (f .negated) e =
      ⟨.established, .outside, .negated, .negated, .established⟩ ∧
    review.expected (f .undetermined) e =
      ⟨.established, .scopePending, .undetermined, .negated, .established⟩ := by decide

-- 固定内部过问、违纪和妨碍依法行使职权。只改变违法认定，第48条随之变化。
example :
    let f : FactStatus → Criterion → FactStatus := fun legality => fun
      | .internalInquiry | .disciplinary | .impedes | .lawfulExercise => .established
      | .unlawful => legality
      | _ => .negated
    let e : FileEvidence := ⟨.established, .negated, .undetermined⟩
    review.expected (f .undetermined) e =
      ⟨.negated, .deficient, .established, .negated, .undetermined⟩ ∧
    review.expected (f .negated) e =
      ⟨.negated, .deficient, .established, .negated, .negated⟩ := by decide

end CnLaw.Semantics.Constitutional.Procuratorate.Safeguards
