import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
《中华人民共和国个人信息保护法》第55、56条，2021-11-01 起施行。
https://www.cac.gov.cn/2021-08/20/c_1631050028355286.htm
审查一次已实施的处理。第55条只判本条触发，第56条也可单独审查已有评估。
-/
namespace CnLaw.Semantics.PersonalInformation.ImpactAssessment
open CnLaw CnLaw.Organization

/-- 评估的触发条件、审查范围及保存年限。 -/
@[legal_model, legal_non_action] inductive Criterion where
  | priorAndRecord | sensitive | automated | entrusted | provided | publicDisclosure
  | overseas | otherMajor | content | purposeMethod | impactRisk | safeguards
  | minimumYears (years : Nat)
  deriving DecidableEq

@[legal_model] def dutyScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 55) "1"
    "有下列情形之一的，个人信息处理者应当事前进行个人信息保护影响评估，并对处理情况进行记录：").literalModel
    "任一项成立即须事前评估并记录处理情况。" "限第55条第1款。" [.priorAndRecord]

@[legal_model] def dutyMap : LegalModel.EnumerationMapping dutyScope :=
  dutyScope.mapSingleExplicit "有下列情形之一的，个人信息处理者应当事前进行个人信息保护影响评估，并对处理情况进行记录" [.priorAndRecord]

@[norm_projection] def dutyProjection : LegalModel.EnumerationProjection dutyScope :=
  dutyMap.statement .duty "个人信息处理者"
    (decode := dutyMap.decodeExact
      "事前进行个人信息保护影响评估，并对处理情况进行记录"
      "有下列情形之一的，个人信息处理者应当事前进行个人信息保护影响评估，并对处理情况进行记录")
    (prerequisites := ["有下列情形之一：处理敏感个人信息；利用个人信息进行自动化决策；委托处理个人信息、向其他个人信息处理者提供个人信息、公开个人信息；向境外提供个人信息；其他对个人权益有重大影响的个人信息处理活动"])
    (proceduralTiming := some "事前")

@[legal_model] def sensitiveScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 55) "1.1"
    "（一）处理敏感个人信息；").literalModel
    "敏感信息处理独立触发。" "限第55条第1款第1项。" [.sensitive]

@[legal_model] def sensitiveMap : LegalModel.EnumerationMapping sensitiveScope :=
  sensitiveScope.mapSingleExplicit "处理敏感个人信息" [.sensitive]

@[norm_projection] def sensitiveProjection : LegalModel.EnumerationProjection sensitiveScope :=
  sensitiveMap.statement .duty "个人信息处理者"
    (decode := sensitiveMap.decodeExact
      "对处理敏感个人信息进行个人信息保护影响评估并记录"
      "处理敏感个人信息")
    (prerequisites := ["处理敏感个人信息"])
    (proceduralTiming := some "事前")

@[legal_model] def automatedScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 55) "1.2"
    "（二）利用个人信息进行自动化决策；").literalModel
    "利用个人信息进行自动化决策独立触发。" "限第55条第1款第2项。" [.automated]

@[legal_model] def automatedMap : LegalModel.EnumerationMapping automatedScope :=
  automatedScope.mapSingleExplicit "利用个人信息进行自动化决策" [.automated]

@[norm_projection] def automatedProjection : LegalModel.EnumerationProjection automatedScope :=
  automatedMap.statement .duty "个人信息处理者"
    (decode := automatedMap.decodeExact
      "对利用个人信息进行自动化决策进行个人信息保护影响评估并记录"
      "利用个人信息进行自动化决策")
    (prerequisites := ["利用个人信息进行自动化决策"])
    (proceduralTiming := some "事前")

@[legal_model] def sharingScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 55) "1.3"
    "（三）委托处理个人信息、向其他个人信息处理者提供个人信息、公开个人信息；").literalModel
    "委托、向其他处理者提供或公开任一即足。" "限第55条第1款第3项。" [.entrusted, .provided, .publicDisclosure]

@[legal_model] def sharingMap : LegalModel.EnumerationMapping sharingScope :=
  sharingScope.mapSingleExplicit "委托处理个人信息、向其他个人信息处理者提供个人信息、公开个人信息" [.entrusted, .provided, .publicDisclosure]

@[norm_projection] def sharingProjection : LegalModel.EnumerationProjection sharingScope :=
  sharingMap.statement .duty "个人信息处理者"
    (decode := sharingMap.decodeExact
      "对委托处理个人信息、向其他个人信息处理者提供个人信息、公开个人信息进行个人信息保护影响评估并记录"
      "委托处理个人信息、向其他个人信息处理者提供个人信息、公开个人信息")
    (prerequisites := ["委托处理个人信息、向其他个人信息处理者提供个人信息、公开个人信息"])
    (proceduralTiming := some "事前")

@[legal_model] def overseasScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 55) "1.4"
    "（四）向境外提供个人信息；").literalModel
    "向境外提供独立触发。" "限第55条第1款第4项。" [.overseas]

@[legal_model] def overseasMap : LegalModel.EnumerationMapping overseasScope :=
  overseasScope.mapSingleExplicit "向境外提供个人信息" [.overseas]

@[norm_projection] def overseasProjection : LegalModel.EnumerationProjection overseasScope :=
  overseasMap.statement .duty "个人信息处理者"
    (decode := overseasMap.decodeExact
      "对向境外提供个人信息进行个人信息保护影响评估并记录"
      "向境外提供个人信息")
    (prerequisites := ["向境外提供个人信息"])
    (proceduralTiming := some "事前")

@[legal_model] def otherScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 55) "1.5"
    "（五）其他对个人权益有重大影响的个人信息处理活动。").literalModel
    "保留其他重大影响活动这一开放事由。" "限第55条第1款第5项。" [.otherMajor]

@[legal_model] def otherMap : LegalModel.EnumerationMapping otherScope :=
  otherScope.mapSingleExplicit "其他对个人权益有重大影响的个人信息处理活动" [.otherMajor]

@[norm_projection] def otherProjection : LegalModel.EnumerationProjection otherScope :=
  otherMap.statement .duty "个人信息处理者"
    (decode := otherMap.decodeExact
      "对其他对个人权益有重大影响的个人信息处理活动进行个人信息保护影响评估并记录"
      "其他对个人权益有重大影响的个人信息处理活动")
    (prerequisites := ["其他对个人权益有重大影响的个人信息处理活动"])
    (proceduralTiming := some "事前")

@[legal_model] def contentsScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 56) "1"
    "个人信息保护影响评估应当包括下列内容：").literalModel
    "三类评估内容均须覆盖。" "限第56条第1款。" [.content]

@[legal_model] def contentsMap : LegalModel.EnumerationMapping contentsScope :=
  contentsScope.mapSingleExplicit "个人信息保护影响评估应当包括下列内容" [.content]

@[norm_projection] def contentsProjection : LegalModel.EnumerationProjection contentsScope :=
  contentsMap.statement .duty "个人信息处理者"
    (decode := contentsMap.decodeExact
      "个人信息保护影响评估包括：处理目的、处理方式等是否合法、正当、必要；对个人权益的影响及安全风险；所采取的保护措施是否合法、有效并与风险程度相适应"
      "个人信息保护影响评估应当包括下列内容")

@[legal_model] def purposeScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 56) "1.1"
    "（一）个人信息的处理目的、处理方式等是否合法、正当、必要；").literalModel
    "评估目的、方式等的合法性、正当性和必要性。" "限第56条第1款第1项。" [.purposeMethod]

@[legal_model] def purposeMap : LegalModel.EnumerationMapping purposeScope :=
  purposeScope.mapSingleExplicit "个人信息的处理目的、处理方式等是否合法、正当、必要" [.purposeMethod]

@[norm_projection] def purposeProjection : LegalModel.EnumerationProjection purposeScope :=
  purposeMap.statement .duty "个人信息处理者"
    (decode := purposeMap.decodeExact
      "评估个人信息的处理目的、处理方式等是否合法、正当、必要"
      "个人信息的处理目的、处理方式等是否合法、正当、必要")

@[legal_model] def riskScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 56) "1.2"
    "（二）对个人权益的影响及安全风险；").literalModel
    "权益影响和安全风险均应评估。" "限第56条第1款第2项。" [.impactRisk]

@[legal_model] def riskMap : LegalModel.EnumerationMapping riskScope :=
  riskScope.mapSingleExplicit "对个人权益的影响及安全风险" [.impactRisk]

@[norm_projection] def riskProjection : LegalModel.EnumerationProjection riskScope :=
  riskMap.statement .duty "个人信息处理者"
    (decode := riskMap.decodeExact
      "评估对个人权益的影响及安全风险"
      "对个人权益的影响及安全风险")

@[legal_model] def measuresScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 56) "1.3"
    "（三）所采取的保护措施是否合法、有效并与风险程度相适应。").literalModel
    "评估保护措施的合法性、有效性和风险适配性。" "限第56条第1款第3项。" [.safeguards]

@[legal_model] def measuresMap : LegalModel.EnumerationMapping measuresScope :=
  measuresScope.mapSingleExplicit "所采取的保护措施是否合法、有效并与风险程度相适应" [.safeguards]

@[norm_projection] def measuresProjection : LegalModel.EnumerationProjection measuresScope :=
  measuresMap.statement .duty "个人信息处理者"
    (decode := measuresMap.decodeExact
      "评估所采取的保护措施是否合法、有效并与风险程度相适应"
      "所采取的保护措施是否合法、有效并与风险程度相适应")

@[legal_model] def retentionScope : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_064", "2021-08-20"⟩ (.ordinary 56) "2"
    "个人信息保护影响评估报告和处理情况记录应当至少保存三年。").literalModel
    "报告与处理情况记录各自至少保存三个周年。" "限第56条第2款。" [.minimumYears 3]

@[legal_model] def retentionMap : LegalModel.EnumerationMapping retentionScope :=
  retentionScope.mapSingleExplicit "个人信息保护影响评估报告和处理情况记录应当至少保存三年" [.minimumYears 3]

@[norm_projection] def retentionProjection : LegalModel.EnumerationProjection retentionScope :=
  retentionMap.statement .duty "个人信息处理者"
    (decode := retentionMap.decodeExact
      "保存个人信息保护影响评估报告和处理情况记录"
      "个人信息保护影响评估报告和处理情况记录应当至少保存三年")
    (proceduralTiming := some "至少保存三年")
    (quantityConstraint := some "三年")


/-- 各事由分开取证，重大影响仅限定第五项。 -/
@[legal_model] structure Activity where
  sensitive : FactStatus
  automated : FactStatus
  entrusted : FactStatus
  provided : FactStatus
  disclosed : FactStatus
  overseas : FactStatus
  otherMajor : FactStatus

@[legal_model] def required : LegalModel (Activity → FactStatus) :=
  dutyScope.reading.source.literalModel
    "五项任一成立即触发，第三项内也按任选。"
    "仅判断第55条的事前评估和处理情况记录义务。"
    (fun a => a.sensitive.or (a.automated.or
      ((a.entrusted.or (a.provided.or a.disclosed)).or (a.overseas.or a.otherMajor))))
    (supporting := [⟨sensitiveScope.reading.source, .relatedProvision, "敏感信息。"⟩,
      ⟨automatedScope.reading.source, .relatedProvision, "自动化决策。"⟩,
      ⟨sharingScope.reading.source, .relatedProvision, "委托、提供和公开。"⟩,
      ⟨overseasScope.reading.source, .relatedProvision, "向境外提供。"⟩,
      ⟨otherScope.reading.source, .relatedProvision, "其他重大影响。"⟩])
    (externalFacts := ["同一处理是否分别落入各事由，含其他重大影响的个案评价。"])

theorem required_iff (a : Activity) :
    required.expected a = .established ↔ a.sensitive = .established ∨
      a.automated = .established ∨ a.entrusted = .established ∨
      a.provided = .established ∨ a.disclosed = .established ∨
      a.overseas = .established ∨ a.otherMajor = .established := by
  simp [required, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.or_eq_established_iff, or_assoc]

theorem excluded_iff (a : Activity) :
    required.expected a = .negated ↔ a.sensitive = .negated ∧
      a.automated = .negated ∧ a.entrusted = .negated ∧
      a.provided = .negated ∧ a.disclosed = .negated ∧
      a.overseas = .negated ∧ a.otherMajor = .negated := by
  simp [required, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.or_eq_negated_iff, and_assoc]

/-- 已连续保存的完整周年。未满三年且仍在保存，只能待期满复查。
无法核实的期间用 none，已确认从未保存用 some (0, false)。 -/
@[legal_model] abbrev History := Option (Nat × Bool)

@[legal_model] def kept : LegalModel (History → FactStatus) :=
  retentionScope.reading.source.literalModel
    "已满三年即达下限，提前中断为缺项，仍在保存但未满三年或期间不明时待核。"
    "分别用于报告和处理情况记录，不判断三年后能否销毁。"
    (fun h => match h with
      | none => .undetermined
      | some (years, ongoing) =>
        if 3 ≤ years then .established else if ongoing then .undetermined else .negated)
    (externalFacts := ["各自起算点、连续保存的周年数与是否仍在保存。"])

/-- 第二个解码输入是故意缩短期间的负控，非条文引文。 -/
theorem retention_term :
    retentionMap.decode "个人信息保护影响评估报告和处理情况记录应当至少保存三年" =
      some [.minimumYears 3] ∧
    retentionMap.decode "个人信息保护影响评估报告和处理情况记录应当至少保存二年" = none ∧
    kept.expected none = .undetermined := by decide

theorem anniversary (y : Nat) (o : Bool) :
    (kept.expected (some (y,o)) = .established ↔ 3 ≤ y) ∧
    (kept.expected (some (y,o)) = .negated ↔ y < 3 ∧ o = false) ∧
    (kept.expected (some (y,o)) = .undetermined ↔ y < 3 ∧ o = true) := by
  by_cases h : 3 ≤ y <;> cases o <;>
    simp [kept, LawSource.SourceText.literalModel, LegalModel.literal, h, ← Nat.not_le]

/-- 每个内容字段表示整项是否经过审查。结论不利仍可满足内容要求。 -/
@[legal_model] structure FileEvidence where
  prior : FactStatus
  recorded : FactStatus
  purposeMethod : FactStatus
  impactRisk : FactStatus
  safeguards : FactStatus
  report : History
  record : History

@[legal_model] def reviewed : LegalModel (FileEvidence → FactStatus) :=
  contentsScope.reading.source.literalModel
    "三项均经审查，任一缺项即不满足。"
    "第56条第1款的内容完整性，不推断处理合法。"
    (fun f => f.purposeMethod.and (f.impactRisk.and f.safeguards))
    (supporting := [⟨purposeScope.reading.source, .relatedProvision, "目的、方式等。"⟩,
      ⟨riskScope.reading.source, .relatedProvision, "权益影响和安全风险。"⟩,
      ⟨measuresScope.reading.source, .relatedProvision, "保护措施。"⟩])
    (externalFacts := ["是否逐项审查了目的方式等是否合法正当必要、权益影响及安全风险、措施是否合法有效且与风险相适应。"])

@[legal_model] def completeFile (f : FileEvidence) : FactStatus :=
  f.prior.and (f.recorded.and ((reviewed.expected f).and
    ((kept.expected f.report).and (kept.expected f.record))))

theorem complete_iff (f : FileEvidence) :
    completeFile f = .established ↔ f.prior = .established ∧ f.recorded = .established ∧
      f.purposeMethod = .established ∧ f.impactRisk = .established ∧
      f.safeguards = .established ∧ kept.expected f.report = .established ∧
      kept.expected f.record = .established := by
  simp [completeFile, reviewed, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, and_assoc]

theorem missing_iff (f : FileEvidence) :
    completeFile f = .negated ↔ f.prior = .negated ∨ f.recorded = .negated ∨
      f.purposeMethod = .negated ∨ f.impactRisk = .negated ∨
      f.safeguards = .negated ∨ kept.expected f.report = .negated ∨
      kept.expected f.record = .negated := by
  simp [completeFile, reviewed, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff, or_assoc]

/-- none 表示本条不触发。触发未定时保留复核，不以材料缺失推定违法。 -/
@[legal_model] def audit (a : Activity) (f : FileEvidence) : Option FactStatus :=
  match required.expected a with
  | .negated => none
  | .undetermined => some .undetermined
  | .established => some (completeFile f)

/-- 联合核对已实施的同一次处理。触发与履行分别判断。 -/
@[legal_model] def auditModel : LegalModel (Activity → FileEvidence → Option FactStatus) :=
  dutyScope.reading.source.literalModel
    "第55条触发时，核对事前评估、记录、评估内容及两份材料各自的保存情况。"
    "仅核对第55、56条，未触发与证据待核分开返回。"
    audit
    (supporting := [⟨contentsScope.reading.source, .relatedProvision, "评估内容。"⟩,
      ⟨retentionScope.reading.source, .relatedProvision, "报告与记录的保存期限。"⟩])
    (externalFacts := ["适法及处理者身份已核实，事前评估、处理记录、内容和连续保存情况逐项取证。"])

theorem audit_cases (a : Activity) (f : FileEvidence) :
    (audit a f = none ↔ required.expected a = .negated) ∧
    (∀ s, audit a f = some s ↔
      (required.expected a = .undetermined ∧ s = .undetermined) ∨
      (required.expected a = .established ∧ completeFile f = s)) := by
  unfold audit
  cases required.expected a <;> simp [eq_comm]

theorem disclosure_gap (a : Activity) (f : FileEvidence) (h : a.disclosed = .established)
    (missing : f.prior = .negated ∨ f.recorded = .negated) :
    audit a f = some .negated := by
  apply (audit_cases a f).2 .negated |>.mpr
  exact Or.inr ⟨(required_iff a).mpr (by simp [h]),
    (missing_iff f).mpr (by rcases missing with m | m <;> simp [m])⟩

theorem early_loss (a : Activity) (f : FileEvidence) (y : Nat)
    (trigger : a.entrusted = .established ∨ a.provided = .established) (short : y < 3)
    (lost : f.report = some (y,false) ∨ f.record = some (y,false)) :
    audit a f = some .negated := by
  have fail := (anniversary y false).2.1.mpr ⟨short, rfl⟩
  apply (audit_cases a f).2 .negated |>.mpr
  exact Or.inr ⟨(required_iff a).mpr (by rcases trigger with t | t <;> simp [t]),
    (missing_iff f).mpr (by rcases lost with l | l <;> simp [l, fail])⟩

/-- 两份材料均已停止保存，合计恰为三年时必有一份未达下限。 -/
theorem pooled_three (a : Activity) (f : FileEvidence) (r c : Nat)
    (trigger : required.expected a = .established)
    (report : f.report = some (r, false)) (record : f.record = some (c, false))
    (total : r + c = 3) : auditModel.expected a f = some .negated := by
  apply (audit_cases a f).2 .negated |>.mpr
  refine Or.inr ⟨trigger, (missing_iff f).mpr ?_⟩
  have short : r < 3 ∨ c < 3 := by omega
  rcases short with hr | hc
  · have gap := (anniversary r false).2.1.mpr ⟨hr, rfl⟩
    simp [report, gap]
  · have gap := (anniversary c false).2.1.mpr ⟨hc, rfl⟩
    simp [record, gap]

-- 同一份材料分别改变处理事由、评估证据和保存状态。
example :
  let ordinaryCase : Activity :=
    ⟨.negated, .negated, .negated, .negated, .negated, .negated, .negated⟩
  let automatedCase : Activity :=
    { ordinaryCase with automated := .established, otherMajor := .undetermined }
  let dossier : FileEvidence :=
    ⟨.established, .established, .established, .established, .established,
      some (3,false), some (3,true)⟩
  audit ordinaryCase dossier = none ∧
  audit { ordinaryCase with otherMajor := .undetermined }
    { dossier with prior := .negated } = some .undetermined ∧
  audit automatedCase dossier = some .established ∧
  audit automatedCase { dossier with report := some (1,false), record := some (2,false) } =
    some .negated ∧
  audit automatedCase { dossier with record := some (2,true) } =
    some .undetermined ∧
  audit automatedCase { dossier with report := some (9,true), record := some (2,false) } =
    some .negated ∧
  audit { ordinaryCase with otherMajor := .established }
    { dossier with safeguards := .negated, report := none } = some .negated ∧
  audit automatedCase { dossier with report := none } = some .undetermined := by decide

end CnLaw.Semantics.PersonalInformation.ImpactAssessment
