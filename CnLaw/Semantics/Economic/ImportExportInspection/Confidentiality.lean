import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 商检人员泄露商业秘密时的控告、检举与责任
《中华人民共和国进出口商品检验法》第10、31、35条，2021-04-29 第五次修正施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_c7eb1ede24c3424795bbcf3c7e6bb60a.html
-/

namespace CnLaw.Semantics.Economic.ImportExportInspection.Confidentiality
open CnLaw CnLaw.Organization

/-- 条文赋予的权利、义务及法律后果的索引。 -/
@[legal_model, legal_non_action] inductive Effect where
  | collectTimely | provideToRelevantParties
  | protectSecret
  | complaint | report
  | investigate | protectReporter
  | discipline | confiscate
  | prosecute
  deriving DecidableEq

@[legal_model] def informationNorm : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_008", "2021-04-29"⟩ 10 "1"
    "国家商检部门和商检机构应当及时收集和向有关方面提供进出口商品检验方面的信息。").literalModel
    "分别核对及时收集及向有关方面提供检验信息的履行情况。"
    "只考察本款两类机关的检验信息，不由提供行为推定泄密或免责。"
    [.collectTimely, .provideToRelevantParties]
    (externalFacts := ["收集和提供的及时性、提供对象是否属于有关方面"])

@[legal_model] def informationMapping : LegalModel.EnumerationMapping informationNorm :=
  informationNorm.mapSingleExplicit "国家商检部门和商检机构应当及时收集和向有关方面提供进出口商品检验方面的信息" [.collectTimely, .provideToRelevantParties]

@[norm_projection] def informationProjection : LegalModel.EnumerationProjection informationNorm :=
  informationMapping.statement .duty "国家商检部门和商检机构"
    (decode := informationMapping.decodeExact "应当及时收集和向有关方面提供进出口商品检验方面的信息"
      "国家商检部门和商检机构应当及时收集和向有关方面提供进出口商品检验方面的信息")
    (proceduralTiming := some "及时")

@[legal_model] def secrecyNorm : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_008", "2021-04-29"⟩ 10 "2"
    "国家商检部门和商检机构的工作人员在履行进出口商品检验的职责中，对所知悉的商业秘密负有保密义务。").literalModel
    "两类机关工作人员履行进出口商品检验职责中，对所知悉的商业秘密负保密义务。"
    "只判断义务是否适用，尚未泄露也可负有义务。"
    [.protectSecret]
    (externalFacts := ["人员身份、履职情境、信息性质及知悉情况"])

@[legal_model] def secrecyMapping : LegalModel.EnumerationMapping secrecyNorm :=
  secrecyNorm.mapSingleExplicit "国家商检部门和商检机构的工作人员在履行进出口商品检验的职责中，对所知悉的商业秘密负有保密义务" [.protectSecret]

@[norm_projection] def secrecyProjection : LegalModel.EnumerationProjection secrecyNorm :=
  secrecyMapping.statement .duty "国家商检部门和商检机构的工作人员"
    (decode := secrecyMapping.decodeExact "对所知悉的商业秘密负有保密义务"
      "国家商检部门和商检机构的工作人员在履行进出口商品检验的职责中，对所知悉的商业秘密负有保密义务")
    (prerequisites := ["在履行进出口商品检验的职责中"])

@[legal_model] def reportNorm : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_008", "2021-04-29"⟩ 31 "1"
    "任何单位和个人均有权对国家商检部门、商检机构及其工作人员的违法、违纪行为进行控告、检举。").literalModel
    "控告和检举均向任何单位和个人开放，所指违法或违纪任一即可。"
    "按反映事项判断权利范围，不预断指控属实，不要求本人受损。"
    [.complaint, .report]
    (externalFacts := ["被指对象是否在列、指控内容是否涉及违法或违纪"])

@[legal_model] def reportMapping : LegalModel.EnumerationMapping reportNorm :=
  reportNorm.mapSingleExplicit "任何单位和个人均有权对国家商检部门、商检机构及其工作人员的违法、违纪行为进行控告、检举" [.complaint, .report]

@[norm_projection] def reportProjection : LegalModel.EnumerationProjection reportNorm :=
  reportMapping.statement .right "任何单位和个人"
    (decode := reportMapping.decodeExact "对国家商检部门、商检机构及其工作人员的违法、违纪行为进行控告、检举"
      "任何单位和个人均有权对国家商检部门、商检机构及其工作人员的违法、违纪行为进行控告、检举")

@[legal_model] def receptionNorm : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_008", "2021-04-29"⟩ 31 "1"
    "收到控告、检举的机关应当依法按照职责分工及时查处，并为控告人、检举人保密。").literalModel
    "机关收到本条控告或检举即须依法按分工及时查处并为提出人保密。"
    "分项判断履行缺口。未收到只排除本句触发，不推断事项真伪。"
    [.investigate, .protectReporter]
    (externalFacts := ["本条控告或检举的收悉、依法按分工及时查处及保密情况"])

@[legal_model] def receptionMapping : LegalModel.EnumerationMapping receptionNorm :=
  receptionNorm.mapSingleExplicit "收到控告、检举的机关应当依法按照职责分工及时查处，并为控告人、检举人保密" [.investigate, .protectReporter]

@[norm_projection] def receptionProjection : LegalModel.EnumerationProjection receptionNorm :=
  receptionMapping.statement .duty "收到控告、检举的机关"
    (decode := receptionMapping.decodeExact "依法按照职责分工及时查处，并为控告人、检举人保密"
      "收到控告、检举的机关应当依法按照职责分工及时查处，并为控告人、检举人保密")
    (prerequisites := ["收到控告、检举"])
    (proceduralTiming := some "及时")

@[legal_model] def sanctionNorm : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_008", "2021-04-29"⟩ 35 "1"
    "国家商检部门、商检机构的工作人员违反本法规定，泄露所知悉的商业秘密的，依法给予行政处分，有违法所得的，没收违法所得").literalModel
    "所列工作人员违反本法泄露所知悉的商业秘密须受行政处分，有违法所得才另予没收。"
    "只计算本条应没收的已核定货币所得。金额用分表示，零表示确认无所得，不推断处分种类。"
    [.discipline, .confiscate]
    (externalFacts := ["人员身份、商业秘密、知悉、泄露、违反本法及该行为违法所得"])

@[legal_model] def sanctionMapping : LegalModel.EnumerationMapping sanctionNorm :=
  sanctionNorm.mapSingleExplicit "国家商检部门、商检机构的工作人员违反本法规定，泄露所知悉的商业秘密的，依法给予行政处分，有违法所得的，没收违法所得" [.discipline, .confiscate]

@[norm_projection] def sanctionProjection : LegalModel.EnumerationProjection sanctionNorm :=
  sanctionMapping.statement .penalty "国家商检部门、商检机构的工作人员"
    (decode := sanctionMapping.decodeExact "依法给予行政处分，有违法所得的，没收违法所得"
      "国家商检部门、商检机构的工作人员违反本法规定，泄露所知悉的商业秘密的，依法给予行政处分，有违法所得的，没收违法所得")
    (prerequisites := ["违反本法规定，泄露所知悉的商业秘密"])

@[legal_model] def criminalNorm : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_008", "2021-04-29"⟩ 35 "1"
    "构成犯罪的，依法追究刑事责任。").literalModel
    "承接前句同一违法泄密行为，另须构成犯罪才依法追究刑事责任。"
    "不从泄露事实或所得数额推断犯罪，不计算刑罚。"
    [.prosecute]
    (externalFacts := ["本条违法泄密要件与该行为是否构成犯罪"])

@[legal_model] def criminalMapping : LegalModel.EnumerationMapping criminalNorm :=
  criminalNorm.mapSingleExplicit "构成犯罪的，依法追究刑事责任" [.prosecute]

@[norm_projection] def criminalProjection : LegalModel.EnumerationProjection criminalNorm :=
  criminalMapping.statement .penalty "构成犯罪的"
    (decode := criminalMapping.decodeExact "依法追究刑事责任"
      "构成犯罪的，依法追究刑事责任")
    (prerequisites := ["构成犯罪"])

/-- 同一条检验信息的收集、提供和提供对象分别核实。 -/
@[legal_model] def informationPerformance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  informationNorm.withExpected fun collectedTimely suppliedTimely relevant =>
    collectedTimely.and (suppliedTimely.and relevant)

/-- 第10条和第35条共用同一人及同一信息。staff 覆盖国家商检部门和商检机构的工作人员。 -/
@[legal_model] structure Knowledge where
  staff : FactStatus
  tradeSecret : FactStatus
  known : FactStatus

@[legal_model] def knownSecret (k : Knowledge) : FactStatus :=
  k.staff.and (k.tradeSecret.and k.known)

@[legal_model] def secrecyDuty : LegalModel (Knowledge → FactStatus → FactStatus) :=
  secrecyNorm.withExpected fun k performingInspection => (knownSecret k).and performingInspection

theorem performance_status (collected supplied relevant : FactStatus) :
    informationPerformance.expected collected supplied relevant =
      collected.and (supplied.and relevant) := by rfl

theorem performance_iff (collected supplied relevant : FactStatus) :
    informationPerformance.expected collected supplied relevant = .established ↔
    collected = .established ∧ supplied = .established ∧ relevant = .established := by
  simp only [performance_status, FactStatus.and_eq_established_iff]

theorem secrecy_status (k : Knowledge) (onDuty : FactStatus) :
    secrecyDuty.expected k onDuty =
      (k.staff.and (k.tradeSecret.and k.known)).and onDuty := by rfl

theorem secrecy_iff (k : Knowledge) (onDuty : FactStatus) :
    secrecyDuty.expected k onDuty = .established ↔
    k.staff = .established ∧ k.tradeSecret = .established ∧ k.known = .established ∧
      onDuty = .established := by
  simp only [secrecy_status,
    FactStatus.and_eq_established_iff, and_assoc]

theorem information_edges :
    informationPerformance.expected .established .established .negated = .negated ∧
    informationPerformance.expected .undetermined .established .established = .undetermined ∧
    secrecyDuty.expected ⟨.established, .undetermined, .established⟩ .established =
      .undetermined := by decide

/-- 任何单位或个人均可提出。listedTarget 指两类机关或其工作人员，后两项指控告或检举的内容。 -/
@[legal_model] def reportingScope :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  reportNorm.withExpected fun listedTarget allegedIllegal allegedIndiscipline =>
    listedTarget.and (allegedIllegal.or allegedIndiscipline)

/-- 两项缺口分别为未依法按职责分工及时查处、未为控告人或检举人保密。 -/
@[legal_model] structure ResponseGaps where
  handling : FactStatus
  confidentiality : FactStatus
  deriving DecidableEq

/-- 前两项是机关收到第31条所指控告、检举的事实。后两项是两项义务的履行事实。 -/
@[legal_model] def response :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → ResponseGaps) :=
  receptionNorm.withExpected fun complaint report handled protectedIdentity =>
    let received := complaint.or report
    ⟨received.and handled.not, received.and protectedIdentity.not⟩

theorem reporting_status (target illegal disciplinary : FactStatus) :
    reportingScope.expected target illegal disciplinary =
      target.and (illegal.or disciplinary) := by rfl

theorem reporting_iff (target illegal disciplinary : FactStatus) :
    reportingScope.expected target illegal disciplinary = .established ↔
    target = .established ∧ (illegal = .established ∨ disciplinary = .established) := by
  simp only [reporting_status, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

theorem receipt_gaps (c r h p : FactStatus) :
    ((response.expected c r h p).handling = .established ↔
      (c = .established ∨ r = .established) ∧ h = .negated) ∧
    ((response.expected c r h p).confidentiality = .established ↔
      (c = .established ∨ r = .established) ∧ p = .negated) := by
  simp only [response, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff, and_self]

/-- 收悉待核且未确认履行，或已收悉而履行待核时，相应缺口待定。 -/
theorem pending_gaps (c r h p : FactStatus) :
    let received := c.or r
    ((response.expected c r h p).handling = .undetermined ↔
      (received = .undetermined ∧ h ≠ .established) ∨
      (received = .established ∧ h = .undetermined)) ∧
    ((response.expected c r h p).confidentiality = .undetermined ↔
      (received = .undetermined ∧ p ≠ .established) ∨
      (received = .established ∧ p = .undetermined)) := by
  cases c <;> cases r <;> cases h <;> cases p <;> decide

theorem independent_protection (c h : FactStatus) :
    (response.expected c .established h .negated).confidentiality = .established ∧
    (response.expected .established c .negated h).handling = .established := by
  exact ⟨(receipt_gaps c .established h .negated).2.mpr ⟨Or.inr rfl, rfl⟩,
    (receipt_gaps .established c .negated h).1.mpr ⟨Or.inl rfl, rfl⟩⟩

theorem report_edges :
    reportingScope.expected .established .negated .established = .established ∧
    reportingScope.expected .negated .established .established = .negated ∧
    response.expected .negated .undetermined .negated .negated =
      ⟨.undetermined, .undetermined⟩ ∧
    response.expected .negated .negated .negated .negated = ⟨.negated, .negated⟩ := by decide

/-- 第35条单独审查违反本法的定性，不由第10条有保密义务或已收到检举反推。 -/
@[legal_model] structure Disclosure where
  person : Knowledge
  disclosed : FactStatus
  contraryToLaw : FactStatus

@[legal_model] def unlawfulLeak (d : Disclosure) : FactStatus :=
  (knownSecret d.person).and (d.disclosed.and d.contraryToLaw)

/-- 存在性待查、确认有所得但未计量、已核定分值（含零）。 -/
@[legal_model, legal_non_action] inductive Proceeds where
  | unresolved
  | presentUnvalued
  | assessed (fen : Nat)
  deriving DecidableEq

-- 第35条的没收条件是有违法所得。以下仅记录该事实的核实与计量进度。
attribute [legal_auxiliary "所得是否存在尚未查清，保留证据缺口"] Proceeds.unresolved
attribute [legal_auxiliary "所得存在已确认，计量结果暂缺"] Proceeds.presentUnvalued
attribute [legal_auxiliary "承载外部核定的分值，零专指确认无所得"] Proceeds.assessed

/-- 数额仅在没收条件成立且已计量时给出。 -/
@[legal_model] structure Administrative where
  discipline : FactStatus
  confiscate : FactStatus
  amountFen : Option Nat
  deriving DecidableEq

@[legal_model] def administrative : LegalModel (Disclosure → Proceeds → Administrative) :=
  sanctionNorm.withExpected fun d gain =>
    let basis := unlawfulLeak d
    match gain with
    | .unresolved => ⟨basis, basis.and .undetermined, none⟩
    | .presentUnvalued => ⟨basis, basis, none⟩
    | .assessed 0 => ⟨basis, .negated, none⟩
    | .assessed (n+1) =>
      ⟨basis, basis, if basis = .established then some (n+1) else none⟩

@[legal_model] def prosecution : LegalModel (Disclosure → FactStatus → FactStatus) :=
  criminalNorm.withExpected fun d crime => (unlawfulLeak d).and crime

theorem discipline_status (d : Disclosure) (g : Proceeds) :
    (administrative.expected d g).discipline =
    (d.person.staff.and (d.person.tradeSecret.and d.person.known)).and
      (d.disclosed.and d.contraryToLaw) := by
  cases g with
  | assessed n => cases n <;> rfl
  | _ => rfl

theorem discipline_iff (d : Disclosure) (g : Proceeds) :
    (administrative.expected d g).discipline = .established ↔
    d.person.staff = .established ∧ d.person.tradeSecret = .established ∧
    d.person.known = .established ∧ d.disclosed = .established ∧
    d.contraryToLaw = .established := by
  simp only [discipline_status, FactStatus.and_eq_established_iff, and_assoc]

theorem confiscation_iff (d : Disclosure) (g : Proceeds) :
    (administrative.expected d g).confiscate = .established ↔
    unlawfulLeak d = .established ∧
      (g = .presentUnvalued ∨ ∃ n, g = .assessed (n+1)) := by
  cases g with
  | assessed n => cases n <;> simp [administrative, LegalModel.withExpected]
  | _ => simp [administrative, LegalModel.withExpected, FactStatus.and_eq_established_iff]

theorem amount_iff (d : Disclosure) (g : Proceeds) (n : Nat) :
    (administrative.expected d g).amountFen = some n ↔
    unlawfulLeak d = .established ∧ g = .assessed n ∧ 0 < n := by
  cases g with
  | assessed k =>
    cases k <;> cases n <;> simp [administrative, LegalModel.withExpected]
  | _ => simp [administrative, LegalModel.withExpected]

theorem assessed_status (d : Disclosure) (n : Nat) :
    (administrative.expected d (.assessed n)).confiscate =
      (unlawfulLeak d).and (FactStatus.ofBool (decide (0 < n))) := by
  cases n with
  | zero => exact (FactStatus.and_negated _).symm
  | succ n => exact (FactStatus.and_established _).symm

theorem pending_proceeds (d : Disclosure) :
    administrative.expected d .unresolved =
      ⟨unlawfulLeak d, (unlawfulLeak d).and .undetermined, none⟩ ∧
    administrative.expected d .presentUnvalued =
      ⟨unlawfulLeak d, unlawfulLeak d, none⟩ := by
  exact ⟨rfl, rfl⟩

theorem prosecution_pending (d : Disclosure) (crime : FactStatus) :
    prosecution.expected d crime = .undetermined ↔
      (unlawfulLeak d = .undetermined ∧ crime ≠ .negated) ∨
      (crime = .undetermined ∧ unlawfulLeak d ≠ .negated) := by
  change (unlawfulLeak d).and crime = .undetermined ↔ _
  cases unlawfulLeak d <;> cases crime <;> decide

theorem prosecution_iff (d : Disclosure) (crime : FactStatus) (g : Proceeds) :
    prosecution.expected d crime = .established ↔
      (administrative.expected d g).discipline = .established ∧ crime = .established := by
  rw [discipline_status]
  exact FactStatus.and_eq_established_iff _ _

theorem duty_and_liability (k : Knowledge) (disclosed violation : FactStatus) (g : Proceeds) :
    (administrative.expected ⟨k, disclosed, violation⟩ g).discipline =
      (secrecyDuty.expected k .established).and (disclosed.and violation) := by
  rw [discipline_status]
  rw [secrecy_status, FactStatus.and_established]

theorem zero_and_one :
    let d : Disclosure := ⟨⟨.established, .established, .established⟩, .established, .established⟩
    administrative.expected d (.assessed 0) = ⟨.established, .negated, none⟩ ∧
    administrative.expected d (.assessed 1) = ⟨.established, .established, some 1⟩ ∧
    administrative.expected d .unresolved = ⟨.established, .undetermined, none⟩ ∧
    prosecution.expected d .undetermined = .undetermined ∧
    prosecution.expected d .negated = .negated ∧
    prosecution.expected d .established = .established := by decide

theorem reported_but_unverified :
    let k : Knowledge := ⟨.established, .established, .established⟩
    let d : Disclosure := ⟨k, .undetermined, .established⟩
    informationPerformance.expected .established .established .established = .established ∧
    secrecyDuty.expected k .established = .established ∧
    response.expected .negated .established .established .negated = ⟨.negated, .established⟩ ∧
    administrative.expected d (.assessed 1) = ⟨.undetermined, .undetermined, none⟩ ∧
    prosecution.expected d .established = .undetermined ∧
    administrative.expected ⟨k, .established, .negated⟩ .presentUnvalued =
      ⟨.negated, .negated, none⟩ := by decide

end CnLaw.Semantics.Economic.ImportExportInspection.Confidentiality
