import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 科技中介失实服务、欺骗与泄密
《中华人民共和国促进科技成果转化法》第30、48条，2015-08-29 修正，2015-10-01 施行。
https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/201512/t20151204_122621.html

一次查询针对同一主体、服务事件和相应后果。否定仅排除所查款的依据。
分别核实科技服务和科技中介身份，未决或矛盾的证据填 undetermined。
-/

namespace CnLaw.Semantics.TechnologyTransfer.ServiceIntegrity
open CnLaw CnLaw.Organization

/-- 第30条第1款明列的服务类别。“等”保留其他服务。 -/
@[legal_model, legal_non_action] inductive Service where
  | venue | platform | retrieval | processingAndAnalysis | evaluation | brokerage
  deriving DecidableEq

@[legal_model] def encouragement : LegalModel (List Service) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_028", "2015-08-29"⟩ (.ordinary 30) "1"
    "国家培育和发展技术市场，鼓励创办科技中介服务机构，为技术交易提供交易场所、信息平台以及信息检索、加工与分析、评估、经纪等服务。").literalModel
    "国家培育和发展市场，鼓励创办为技术交易提供这些服务的中介。"
    "列举不构成机构资格测试，也不要求每家机构兼营全部服务。"
    [.venue, .platform, .retrieval, .processingAndAnalysis, .evaluation, .brokerage]

@[legal_model] def encouragementMap : LegalModel.EnumerationMapping encouragement :=
  encouragement.mapSingle
    "国家培育和发展技术市场，鼓励创办科技中介服务机构，为技术交易提供交易场所、信息平台以及信息检索、加工与分析、评估、经纪等服务"

@[norm_projection] def encouragementProjection : LegalModel.EnumerationProjection encouragement :=
  encouragementMap.statement .purpose "国家"
    (decode := encouragementMap.decodeWrapped "国家" "")

@[legal_model] structure Subject where
  /-- 是否为机构本身。人员身份通过下列两个范围分别核对。 -/
  institution : FactStatus
  /-- 科技中介服务机构或其从业人员。 -/
  intermediary : FactStatus
  /-- 科技服务机构或其从业人员。 -/
  provider : FactStatus

/-- 各类秘密均指本次所查资料。第48条第2款另核违法泄露，不自设知悉渠道。 -/
@[legal_model] structure Secret where
  stateSecret : FactStatus
  partyTradeSecret : FactStatus
  learnedDuringService : FactStatus
  disclosed : FactStatus

@[legal_model] def protectedKind (s : Secret) : FactStatus :=
  s.stateSecret.or s.partyTradeSecret

@[legal_model] structure ServiceRecord where
  subject : Subject
  supplyingService : FactStatus
  impartial : FactStatus
  objective : FactStatus
  falseInformation : FactStatus
  falseCertificate : FactStatus
  secret : Secret

/-- 按问题返回违反原则、违反禁令或负有保密义务的依据。 -/
@[legal_model, legal_non_action] inductive Inquiry where
  | principleBreach | falseSupply | confidentiality
  deriving DecidableEq

@[legal_model] def standards : LegalModel (List Inquiry) :=
  (encouragement.reading.source.atPosition 30 "2"
    "科技中介服务机构提供服务，应当遵循公正、客观的原则，不得提供虚假的信息和证明，对其在服务过程中知悉的国家秘密和当事人的商业秘密负有保密义务。").literalModel
    "服务须公正且客观，信息与证明各自受禁令约束，两类秘密各自受保护。"
    "本款主体为机构。保密义务成立无需先有泄露。" [.principleBreach, .falseSupply, .confidentiality]

@[legal_model] def standardsMap : LegalModel.EnumerationMapping standards :=
  standards.mapSingle "科技中介服务机构提供服务，应当遵循公正、客观的原则，不得提供虚假的信息和证明，对其在服务过程中知悉的国家秘密和当事人的商业秘密负有保密义务"

@[norm_projection] def standardsProjection : LegalModel.EnumerationProjection standards :=
  standardsMap.statement .duty "科技中介服务机构"
    (decode := standardsMap.decodeExact
      "提供服务应当遵循公正、客观的原则，不得提供虚假的信息和证明，对其在服务过程中知悉的国家秘密和当事人的商业秘密负有保密义务"
      "科技中介服务机构提供服务，应当遵循公正、客观的原则，不得提供虚假的信息和证明，对其在服务过程中知悉的国家秘密和当事人的商业秘密负有保密义务")

@[legal_model] def review : LegalModel (ServiceRecord → Inquiry → FactStatus) :=
  standards.reading.source.literalModel
    "在机构提供服务的范围内分别核查原则、失实和保密，失实不以故意为条件。"
    "按第30条第2款核查服务，未对执法后果作推断。"
    (fun r q =>
      (r.subject.institution.and (r.subject.intermediary.and r.supplyingService)).and
        (match q with
        | .principleBreach => (r.impartial.and r.objective).not
        | .falseSupply => r.falseInformation.or r.falseCertificate
        | .confidentiality => r.secret.learnedDuringService.and (protectedKind r.secret)))

/-- “等”所涵盖的其他虚假材料须外核，不能从证明失实直接推定故意欺骗。 -/
@[legal_model] structure Deception where
  record : ServiceRecord
  violatesAct : FactStatus
  falseExperiment : FactStatus
  falseEvaluation : FactStatus
  otherCoveredFalseMaterial : FactStatus
  intentionalSupply : FactStatus
  deceivesPartyBySupply : FactStatus
  colludesWithOneSide : FactStatus
  deceivesOtherByCollusion : FactStatus

@[legal_model, legal_non_action] inductive Consequence where
  | correction | confiscation | fine | licenceRevocation | compensation | criminalLiability
  deriving DecidableEq

@[legal_model] def consequences : LegalModel (List Consequence) :=
  (encouragement.reading.source.atPosition 48 "1"
    "科技服务机构及其从业人员违反本法规定，故意提供虚假的信息、实验结果或者评估意见等欺骗当事人，或者与当事人一方串通欺骗另一方当事人的，由政府有关部门依照管理职责责令改正，没收违法所得，并处以罚款；情节严重的，由工商行政管理部门依法吊销营业执照。给他人造成经济损失的，依法承担民事赔偿责任；构成犯罪的，依法追究刑事责任。").literalModel
    "政府有关部门依职责责令改正、没收违法所得并处罚款。严重时另有吊照，损失与犯罪分别核实。"
    "保留工商行政管理部门原文。职权承继、可吊销的执照及归责、所得和罚款数额均须另核。"
    [.correction, .confiscation, .fine, .licenceRevocation, .compensation, .criminalLiability]

@[legal_model] def consequencesMap : LegalModel.EnumerationMapping consequences :=
  consequences.mapSingle
    "科技服务机构及其从业人员违反本法规定，故意提供虚假的信息、实验结果或者评估意见等欺骗当事人，或者与当事人一方串通欺骗另一方当事人的，由政府有关部门依照管理职责责令改正，没收违法所得，并处以罚款；情节严重的，由工商行政管理部门依法吊销营业执照。给他人造成经济损失的，依法承担民事赔偿责任；构成犯罪的，依法追究刑事责任"

@[norm_projection] def consequencesProjection : LegalModel.EnumerationProjection consequences :=
  consequencesMap.statement .penalty "科技服务机构及其从业人员"
    (decode := consequencesMap.decodeExact
      "由政府有关部门依照管理职责责令改正，没收违法所得，并处以罚款；情节严重的，由工商行政管理部门依法吊销营业执照；给他人造成经济损失的，依法承担民事赔偿责任；构成犯罪的，依法追究刑事责任"
      "科技服务机构及其从业人员违反本法规定，故意提供虚假的信息、实验结果或者评估意见等欺骗当事人，或者与当事人一方串通欺骗另一方当事人的，由政府有关部门依照管理职责责令改正，没收违法所得，并处以罚款；情节严重的，由工商行政管理部门依法吊销营业执照。给他人造成经济损失的，依法承担民事赔偿责任；构成犯罪的，依法追究刑事责任")
    (prerequisites := ["违反本法规定，故意提供虚假的信息、实验结果或者评估意见等欺骗当事人，或者与当事人一方串通欺骗另一方当事人"])

@[legal_model] def deceptionGround : LegalModel (Deception → FactStatus) :=
  consequences.reading.source.literalModel
    "故意提供虚假材料欺骗当事人和串通欺骗对方是两条独立路径。"
    "故意、欺骗及违反本法由外部就同一行为认定。"
    (fun d =>
      let material := d.record.falseInformation.or
        (d.falseExperiment.or (d.falseEvaluation.or d.otherCoveredFalseMaterial))
      let supply := material.and (d.intentionalSupply.and d.deceivesPartyBySupply)
      let collusion := d.colludesWithOneSide.and d.deceivesOtherByCollusion
      (d.record.subject.provider.and d.violatesAct).and (supply.or collusion))

@[legal_model] structure Findings where
  serious : FactStatus
  causedEconomicLossToAnother : FactStatus
  constitutesCrime : FactStatus

@[legal_model] def basis : LegalModel (Deception → Findings → Consequence → FactStatus) :=
  consequences.reading.source.literalModel
    "三项基本措施并列，另按严重性、因果损失与犯罪分别分流。"
    "仅回答第48条第1款的法定依据，未推定已有可供没收的所得或实际执行结果。"
    (fun d f c =>
      let g := deceptionGround.expected d
      match c with
      | .correction | .confiscation | .fine => g
      | .licenceRevocation => g.and f.serious
      | .compensation => g.and f.causedEconomicLossToAnother
      | .criminalLiability => g.and f.constitutesCrime)

@[legal_model, legal_non_action] inductive Reference where
  | lawsAndAdministrativeRegulations
  deriving DecidableEq

@[legal_model] def referral : LegalModel (List Reference) :=
  (encouragement.reading.source.atPosition 48 "2"
    "科技中介服务机构及其从业人员违反本法规定泄露国家秘密或者当事人的商业秘密的，依照有关法律、行政法规的规定承担相应的法律责任。").literalModel
    "中介机构或其从业人员违法泄密时转致有关法律、行政法规。"
    "本款未直接指定第1款的处罚。" [.lawsAndAdministrativeRegulations]

@[legal_model] def referralMap : LegalModel.EnumerationMapping referral :=
  referral.mapSingle "科技中介服务机构及其从业人员违反本法规定泄露国家秘密或者当事人的商业秘密的，依照有关法律、行政法规的规定承担相应的法律责任"

@[norm_projection] def referralProjection : LegalModel.EnumerationProjection referral :=
  referralMap.statement .penalty "科技中介服务机构及其从业人员"
    (decode := referralMap.decodeWrapped "科技中介服务机构及其从业人员违反本法规定泄露国家秘密或者当事人的商业秘密的，" "")
    (prerequisites := ["违反本法规定泄露国家秘密或者当事人的商业秘密"])

@[legal_model] def disclosure : LegalModel (ServiceRecord → FactStatus → FactStatus) :=
  referral.reading.source.literalModel
    "两类秘密任一成立，仍须核对中介主体、泄露及违反本法。"
    "第二个参数专指泄露违反本法，独立于欺骗的违法判断。"
    (fun r unlawful => (r.subject.intermediary.and unlawful).and
      (r.secret.disclosed.and (protectedKind r.secret)))

/- 四个 N.what 字段，i_44、i_45、i_72、i_73。检验补标点与分段不会漏掉尾句。 -/
theorem paragraph_decoding :
    encouragementProjection.decode
    "培育和发展技术市场，鼓励创办科技中介服务机构，为技术交易提供交易场所、信息平台以及信息检索、加工与分析、评估、经纪等服务" =
    some [.venue, .platform, .retrieval, .processingAndAnalysis, .evaluation, .brokerage] ∧
    standardsProjection.decode
    "提供服务应当遵循公正、客观的原则，不得提供虚假的信息和证明，对其在服务过程中知悉的国家秘密和当事人的商业秘密负有保密义务" =
    some [.principleBreach, .falseSupply, .confidentiality] ∧
    consequencesProjection.decode
    "由政府有关部门依照管理职责责令改正，没收违法所得，并处以罚款；情节严重的，由工商行政管理部门依法吊销营业执照；给他人造成经济损失的，依法承担民事赔偿责任；构成犯罪的，依法追究刑事责任" =
    some [.correction, .confiscation, .fine, .licenceRevocation, .compensation, .criminalLiability] ∧
    consequencesProjection.decode
    "由政府有关部门依照管理职责责令改正，没收违法所得，并处以罚款；情节严重的，由工商行政管理部门依法吊销营业执照；给他人造成经济损失的，依法承担民事赔偿责任" =
    none ∧
    referralProjection.decode "依照有关法律、行政法规的规定承担相应的法律责任" =
    some [.lawsAndAdministrativeRegulations] := by
  simp [encouragementProjection, encouragementMap, standardsProjection, standardsMap,
    consequencesProjection, consequencesMap, referralProjection, referralMap,
    LegalModel.EnumerationMapping.statement, LegalModel.EnumerationProjection.statement,
    LegalModel.EnumerationMapping.decodeWrapped, LegalModel.EnumerationMapping.decodeExact, LegalModel.EnumerationMapping.decode,
    LegalModel.mapSingle, LegalModel.EnumerationMapping.single, guard, encouragement,
    standards, consequences, referral, LawSource.SourceText.literalModel, LegalModel.literal]

theorem principles_iff (r : ServiceRecord) :
    review.expected r .principleBreach = .established ↔
      (r.subject.institution = .established ∧ r.subject.intermediary = .established ∧
        r.supplyingService = .established) ∧
      (r.impartial = .negated ∨ r.objective = .negated) := by
  have h (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  simp only [review, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, h, FactStatus.and_eq_negated_iff]

theorem false_supply_iff (r : ServiceRecord) :
    review.expected r .falseSupply = .established ↔
      (r.subject.institution = .established ∧ r.subject.intermediary = .established ∧
        r.supplyingService = .established) ∧
      (r.falseInformation = .established ∨ r.falseCertificate = .established) := by
  simp only [review, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem confidentiality_iff (r : ServiceRecord) :
    review.expected r .confidentiality = .established ↔
      (r.subject.institution = .established ∧ r.subject.intermediary = .established ∧
        r.supplyingService = .established) ∧ r.secret.learnedDuringService = .established ∧
      (r.secret.stateSecret = .established ∨ r.secret.partyTradeSecret = .established) := by
  simp only [review, LawSource.SourceText.literalModel, LegalModel.literal, protectedKind,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem fine_iff (d : Deception) (f : Findings) :
    basis.expected d f .fine = .established ↔
      (d.record.subject.provider = .established ∧ d.violatesAct = .established) ∧
      (((d.record.falseInformation = .established ∨ d.falseExperiment = .established ∨
         d.falseEvaluation = .established ∨ d.otherCoveredFalseMaterial = .established) ∧
        d.intentionalSupply = .established ∧ d.deceivesPartyBySupply = .established) ∨
       (d.colludesWithOneSide = .established ∧ d.deceivesOtherByCollusion = .established)) := by
  simp only [basis, deceptionGround, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem sanctions (d : Deception) (f : Findings) :
    basis.expected d f .correction = basis.expected d f .fine ∧
    basis.expected d f .confiscation = basis.expected d f .fine ∧
    (basis.expected d f .licenceRevocation = .established ↔
      basis.expected d f .fine = .established ∧ f.serious = .established) ∧
    (basis.expected d f .compensation = .established ↔
      basis.expected d f .fine = .established ∧ f.causedEconomicLossToAnother = .established) ∧
    (basis.expected d f .criminalLiability = .established ↔
      basis.expected d f .fine = .established ∧ f.constitutesCrime = .established) := by
  exact ⟨rfl, rfl, FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_established_iff _ _,
    FactStatus.and_eq_established_iff _ _⟩

theorem referral_iff (r : ServiceRecord) (v : FactStatus) :
    disclosure.expected r v = .established ↔
      (r.subject.intermediary = .established ∧ v = .established) ∧
      r.secret.disclosed = .established ∧
      (r.secret.stateSecret = .established ∨ r.secret.partyTradeSecret = .established) := by
  simp only [disclosure, LawSource.SourceText.literalModel, LegalModel.literal, protectedKind,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 主体或服务范围已排除时三问均否。范围待核时，仍可由各自的事实排除。 -/
theorem review_negated_iff (r : ServiceRecord) (q : Inquiry) :
    review.expected r q = .negated ↔
      (r.subject.institution = .negated ∨ r.subject.intermediary = .negated ∨
        r.supplyingService = .negated) ∨
      match q with
      | .principleBreach => r.impartial = .established ∧ r.objective = .established
      | .falseSupply => r.falseInformation = .negated ∧ r.falseCertificate = .negated
      | .confidentiality => r.secret.learnedDuringService = .negated ∨
          (r.secret.stateSecret = .negated ∧ r.secret.partyTradeSecret = .negated) := by
  have h (x : FactStatus) : x.not = .negated ↔ x = .established := by cases x <;> decide
  cases q <;> simp only [review, LawSource.SourceText.literalModel, LegalModel.literal,
    protectedKind, h, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff]

/-- 两条欺骗路径都被排除才足以否定行为要件。另三项后果各有独立排除条件。 -/
theorem basis_negated_iff (d : Deception) (f : Findings) (k : Consequence) :
    basis.expected d f k = .negated ↔
      ((d.record.subject.provider = .negated ∨ d.violatesAct = .negated) ∨
       (((d.record.falseInformation = .negated ∧ d.falseExperiment = .negated ∧
          d.falseEvaluation = .negated ∧ d.otherCoveredFalseMaterial = .negated) ∨
         d.intentionalSupply = .negated ∨ d.deceivesPartyBySupply = .negated) ∧
        (d.colludesWithOneSide = .negated ∨ d.deceivesOtherByCollusion = .negated))) ∨
      match k with
      | .correction | .confiscation | .fine => False
      | .licenceRevocation => f.serious = .negated
      | .compensation => f.causedEconomicLossToAnother = .negated
      | .criminalLiability => f.constitutesCrime = .negated := by
  cases k <;> simp only [basis, deceptionGround, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, or_false]

theorem disclosure_negated_iff (r : ServiceRecord) (v : FactStatus) :
    disclosure.expected r v = .negated ↔
      (r.subject.intermediary = .negated ∨ v = .negated) ∨ r.secret.disclosed = .negated ∨
      (r.secret.stateSecret = .negated ∧ r.secret.partyTradeSecret = .negated) := by
  simp only [disclosure, LawSource.SourceText.literalModel, LegalModel.literal, protectedKind,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第30条失实禁令已触发，但排除故意和串通后，严重或有损失都不能补足欺骗。 -/
theorem false_without_intent (d : Deception) (f : Findings)
    (a : d.record.subject.institution = .established) (m : d.record.subject.intermediary = .established)
    (s : d.record.supplyingService = .established) (b : d.record.falseCertificate = .established)
    (i : d.intentionalSupply = .negated) (c : d.colludesWithOneSide = .negated) :
    review.expected d.record .falseSupply = .established ∧
      ∀ k, basis.expected d f k = .negated := by
  have g : deceptionGround.expected d = .negated := by
    simp only [deceptionGround, LawSource.SourceText.literalModel, LegalModel.literal,
      i, c, FactStatus.negated_and, FactStatus.and_negated, FactStatus.negated_or]
  refine ⟨(false_supply_iff _).mpr ⟨⟨a, m, s⟩, Or.inr b⟩, fun k => ?_⟩
  cases k <;> simp only [basis, LawSource.SourceText.literalModel, LegalModel.literal, g,
    FactStatus.negated_and]

/-- 串通欺骗已查明时无需等候虚假材料核实。严重程度不明只悬置吊照依据。 -/
theorem collusion_pending_severity (d : Deception) (loss crime : FactStatus)
    (p : d.record.subject.provider = .established) (v : d.violatesAct = .established)
    (c : d.colludesWithOneSide = .established) (o : d.deceivesOtherByCollusion = .established) :
    let f : Findings := ⟨.undetermined, loss, crime⟩
    basis.expected d f .fine = .established ∧
    basis.expected d f .licenceRevocation = .undetermined ∧
    basis.expected d f .compensation = loss ∧ basis.expected d f .criminalLiability = crime := by
  simp [basis, deceptionGround, LawSource.SourceText.literalModel, LegalModel.literal,
    p, v, c, o, FactStatus.established_and, FactStatus.or_established]

/-- 已知服务中知悉受保护秘密，披露有待查证时，义务与转致不可合并。 -/
theorem secrecy_pending_disclosure (r : ServiceRecord)
    (h : review.expected r .confidentiality = .established)
    (u : r.secret.disclosed = .undetermined) :
    disclosure.expected r .established = .undetermined := by
  obtain ⟨⟨_, m, _⟩, _, s⟩ := (confidentiality_iff r).mp h
  have k : protectedKind r.secret = .established := (FactStatus.or_eq_established_iff _ _).mpr s
  simp only [disclosure, LawSource.SourceText.literalModel, LegalModel.literal, m, u, k,
    FactStatus.and_established, FactStatus.established_and]

/-- 非机构的中介从业人员同样可能触发泄密转致。 -/
theorem worker_disclosure (r : ServiceRecord)
    (a : r.subject.institution = .negated) (m : r.subject.intermediary = .established)
    (s : r.secret.partyTradeSecret = .established) (d : r.secret.disclosed = .established) :
    review.expected r .confidentiality = .negated ∧
    disclosure.expected r .established = .established := by
  refine ⟨?_, (referral_iff _ _).mpr ⟨⟨m, rfl⟩, d, Or.inr s⟩⟩
  simp only [review, LawSource.SourceText.literalModel, LegalModel.literal, a, FactStatus.negated_and]

/- 示例输入为中介机构提供失实证明，另有泄露当事人商业秘密的事实。
    即便该证明属于第48条第1款的“等”，也须查故意。 -/
example :
    let r : ServiceRecord :=
      { subject := ⟨.established, .established, .established⟩
        supplyingService := .established
        impartial := .established
        objective := .negated
        falseInformation := .negated
        falseCertificate := .established
        secret := ⟨.negated, .established, .established, .established⟩ }
    let d : Deception :=
      { record := r
        violatesAct := .established
        falseExperiment := .negated
        falseEvaluation := .negated
        otherCoveredFalseMaterial := .established
        intentionalSupply := .negated
        deceivesPartyBySupply := .established
        colludesWithOneSide := .negated
        deceivesOtherByCollusion := .negated }
    let f : Findings := ⟨.established, .established, .negated⟩
    review.expected r .falseSupply = .established ∧
    disclosure.expected r .established = .established ∧
    basis.expected d f .fine = .negated ∧
    basis.expected { d with intentionalSupply := .undetermined } f .fine = .undetermined ∧
    basis.expected { d with intentionalSupply := .established } f .licenceRevocation = .established := by
  decide

/- 非中介的科技服务机构，无虚假材料。只在串通并欺骗对方时命中第二路径。 -/
example :
    let r : ServiceRecord :=
      { subject := ⟨.established, .negated, .established⟩
        supplyingService := .established
        impartial := .negated
        objective := .undetermined
        falseInformation := .negated
        falseCertificate := .negated
        secret := ⟨.established, .negated, .established, .established⟩ }
    let d : Deception :=
      { record := r
        violatesAct := .established
        falseExperiment := .negated
        falseEvaluation := .negated
        otherCoveredFalseMaterial := .negated
        intentionalSupply := .negated
        deceivesPartyBySupply := .negated
        colludesWithOneSide := .established
        deceivesOtherByCollusion := .established }
    let f : Findings := ⟨.negated, .established, .undetermined⟩
    disclosure.expected r .established = .negated ∧
    basis.expected d f .fine = .established ∧
    basis.expected d f .licenceRevocation = .negated ∧
    basis.expected d f .compensation = .established ∧
    basis.expected d f .criminalLiability = .undetermined ∧
    basis.expected { d with deceivesOtherByCollusion := .undetermined } f .fine = .undetermined := by
  decide

/-- 故意提供失实评估意见尚待查明时，若已排除串通，严重事实也不能使罚款依据成立。
    此处只将故意提供这一要素设为未定。 -/
theorem pending_intent (d : Deception) (f : Findings)
    (p : d.record.subject.provider = .established) (v : d.violatesAct = .established)
    (e : d.falseEvaluation = .established) (i : d.intentionalSupply = .undetermined)
    (b : d.deceivesPartyBySupply = .established) (c : d.colludesWithOneSide = .negated) :
    basis.expected d f .fine = .undetermined ∧
    (basis.expected d f .licenceRevocation = .negated ↔ f.serious = .negated) := by
  have g : deceptionGround.expected d = .undetermined := by
    simp only [deceptionGround, LawSource.SourceText.literalModel, LegalModel.literal,
      p, v, e, i, b, c, FactStatus.established_or, FactStatus.or_established,
      FactStatus.established_and, FactStatus.negated_and, FactStatus.and_established,
      FactStatus.or_negated]
  refine ⟨g, ?_⟩
  change (deceptionGround.expected d).and f.serious = .negated ↔ _
  simp [g, FactStatus.and_eq_negated_iff]

end CnLaw.Semantics.TechnologyTransfer.ServiceIntegrity
