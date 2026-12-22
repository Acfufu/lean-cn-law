import Std
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
《中华人民共和国民法典》第724、731条。
2020-05-28通过，2021-01-01施行。

第724条：三项法定事由、无法使用、非因承租人原因及因果关系。
第731条：安全或健康危险产生独立解除权，订约时知情不阻却。

本模块仅判断两条规定下的实体解除权，
不判断合同效力、解除通知效力、赔偿及租金结算。
-/

namespace CnLaw.Semantics.LeaseHazard

/-- Each Boolean represents an established factual or legal finding.
    Unknown findings require external review. -/
@[legal_model]
structure Facts where
  unusable : Bool
  nonTenantCause : Bool
  sealed : Bool
  detained : Bool
  judicialOrAdministrative : Bool
  lawfulMeasure : Bool
  measureCausesUnusable : Bool
  titleDisputed : Bool
  titleCausesUnusable : Bool
  mandatoryUseViolation : Bool
  lawOrAdministrativeRegulation : Bool
  violationCausesUnusable : Bool
  safetyRisk : Bool
  healthRisk : Bool
  qualityNonconforming : Bool
  knewQualityAtFormation : Bool
  deriving DecidableEq, Repr

/-- Article 724(1): lawful sealing or detention by the relevant
    public authority, causally preventing use. -/
@[legal_model]
def measureGround (f : Facts) : Bool :=
  ((f.sealed || f.detained) &&
    f.judicialOrAdministrative) &&
    (f.lawfulMeasure && f.measureCausesUnusable)

/-- Article 724(2): a title dispute causally preventing use. -/
@[legal_model]
def titleGround (f : Facts) : Bool :=
  f.titleDisputed && f.titleCausesUnusable

/-- Article 724(3): violation of mandatory use conditions
    prescribed by law or administrative regulation. -/
@[legal_model]
def violationGround (f : Facts) : Bool :=
  f.mandatoryUseViolation &&
    (f.lawOrAdministrativeRegulation &&
      f.violationCausesUnusable)

/-- Entitlement under Article 724, not automatic termination. -/
@[legal_model]
def art724 (f : Facts) : Bool :=
  (f.unusable && f.nonTenantCause) &&
    (measureGround f ||
      (titleGround f || violationGround f))

/-- Independent entitlement under Article 731.
    Knowledge and ordinary quality defects are not gates. -/
@[legal_model]
def art731 (f : Facts) : Bool :=
  f.safetyRisk || f.healthRisk

/-- Entitlement under at least one of the two articles. -/
@[legal_model]
def canTerminate (f : Facts) : Bool :=
  art724 f || art731 f

/-- Complete characterization of Article 724. -/
theorem art724_iff (f : Facts) :
    art724 f = true ↔
      (f.unusable = true ∧ f.nonTenantCause = true) ∧
        ((((f.sealed = true ∨ f.detained = true) ∧
            f.judicialOrAdministrative = true) ∧
            (f.lawfulMeasure = true ∧
              f.measureCausesUnusable = true)) ∨
          ((f.titleDisputed = true ∧
              f.titleCausesUnusable = true) ∨
            (f.mandatoryUseViolation = true ∧
              (f.lawOrAdministrativeRegulation = true ∧
                f.violationCausesUnusable = true)))) := by
  simp only [art724, measureGround, titleGround,
    violationGround, Bool.and_eq_true, Bool.or_eq_true]

/-- Complete characterization of Article 731. -/
theorem art731_iff (f : Facts) :
    art731 f = true ↔
      f.safetyRisk = true ∨ f.healthRisk = true := by
  simp only [art731, Bool.or_eq_true]

theorem either_article_iff (f : Facts) :
    canTerminate f = true ↔
      art724 f = true ∨ art731 f = true := by
  simp only [canTerminate, Bool.or_eq_true]

/-- Article 724 does not apply when use remains possible. -/
theorem art724_usable_excluded (f : Facts) :
    art724 { f with unusable := false } = false := by
  simp [art724]

/-- Article 724 requires the non-tenant-cause finding. -/
theorem art724_tenant_cause_excluded (f : Facts) :
    art724 { f with nonTenantCause := false } = false := by
  simp [art724]

/-- Mere coexistence of a statutory circumstance and inability
    to use does not establish the necessary causal relation. -/
theorem art724_no_causal_ground (f : Facts) :
    art724 {
      f with
      measureCausesUnusable := false
      titleCausesUnusable := false
      violationCausesUnusable := false
    } = false := by
  simp [art724, measureGround, titleGround, violationGround]

/-- Either safety or health danger suffices independently. -/
theorem art731_each_risk_sufficient (f : Facts) :
    art731 { f with safetyRisk := true } = true ∧
    art731 { f with healthRisk := true } = true := by
  simp [art731]

/-- Knowledge of the quality defect at contract formation
    cannot defeat Article 731. -/
theorem art731_knowledge_irrelevant (f : Facts) :
    art731 { f with knewQualityAtFormation := true } =
    art731 { f with knewQualityAtFormation := false } :=
  rfl

/-- A separate formal quality-defect finding is neither
    necessary nor sufficient for Article 731. -/
theorem art731_quality_irrelevant (f : Facts) :
    art731 { f with qualityNonconforming := true } =
    art731 { f with qualityNonconforming := false } :=
  rfl

theorem art731_no_risk (f : Facts) :
    art731 {
      f with safetyRisk := false, healthRisk := false
    } = false :=
  rfl

/-- The non-tenant-cause and inability-to-use gates of Article
    724 are not imported into Article 731. -/
theorem art731_independent_gates (f : Facts) :
    art731 {
      f with unusable := false, nonTenantCause := false
    } = art731 f :=
  rfl

/-- Minimal negative fixture. -/
@[legal_auxiliary "全假基线测试样本，不构成额外法律判断"]
def emptyFacts : Facts where
  unusable := false
  nonTenantCause := false
  sealed := false
  detained := false
  judicialOrAdministrative := false
  lawfulMeasure := false
  measureCausesUnusable := false
  titleDisputed := false
  titleCausesUnusable := false
  mandatoryUseViolation := false
  lawOrAdministrativeRegulation := false
  violationCausesUnusable := false
  safetyRisk := false
  healthRisk := false
  qualityNonconforming := false
  knewQualityAtFormation := false

@[legal_auxiliary "第724条第1项查封情形测试样本，不构成额外法律判断"]
def sealCase : Facts :=
  { emptyFacts with
    unusable := true
    nonTenantCause := true
    sealed := true
    judicialOrAdministrative := true
    lawfulMeasure := true
    measureCausesUnusable := true }

@[legal_auxiliary "第724条第1项扣押情形测试样本，不构成额外法律判断"]
def detentionCase : Facts :=
  { sealCase with sealed := false, detained := true }

@[legal_auxiliary "第724条第2项权属争议情形测试样本，不构成额外法律判断"]
def titleCase : Facts :=
  { emptyFacts with
    unusable := true
    nonTenantCause := true
    titleDisputed := true
    titleCausesUnusable := true }

@[legal_auxiliary "第724条第3项违反强制性规定情形测试样本，不构成额外法律判断"]
def violationCase : Facts :=
  { emptyFacts with
    unusable := true
    nonTenantCause := true
    mandatoryUseViolation := true
    lawOrAdministrativeRegulation := true
    violationCausesUnusable := true }

@[legal_auxiliary "第731条订约明知质量不合格情形测试样本，不构成额外法律判断"]
def knownDefectCase : Facts :=
  { emptyFacts with
    qualityNonconforming := true
    knewQualityAtFormation := true }

/-- Positive witnesses for all three statutory grounds,
    including both forms of the first ground. -/
theorem art724_positive_witnesses :
    art724 sealCase = true ∧
    art724 detentionCase = true ∧
    art724 titleCase = true ∧
    art724 violationCase = true := by
  decide

/-- Single-variable counterexamples for sealing. -/
theorem art724_seal_boundaries :
    art724 { sealCase with sealed := false } = false ∧
    art724 {
      sealCase with judicialOrAdministrative := false
    } = false ∧
    art724 { sealCase with lawfulMeasure := false } = false ∧
    art724 {
      sealCase with measureCausesUnusable := false
    } = false ∧
    art724 { sealCase with unusable := false } = false ∧
    art724 { sealCase with nonTenantCause := false } = false := by
  decide

theorem art724_detention_boundary :
    art724 { detentionCase with detained := false } = false ∧
    art724 {
      detentionCase with measureCausesUnusable := false
    } = false := by
  decide

/-- A title dispute without causation does not suffice. -/
theorem art724_title_boundaries :
    art724 { titleCase with titleDisputed := false } = false ∧
    art724 {
      titleCase with titleCausesUnusable := false
    } = false ∧
    art724 { titleCase with unusable := false } = false ∧
    art724 { titleCase with nonTenantCause := false } = false := by
  decide

/-- A wrong source level, absent mandatory violation or absent
    causation defeats the isolated third ground. -/
theorem art724_violation_boundaries :
    art724 {
      violationCase with mandatoryUseViolation := false
    } = false ∧
    art724 {
      violationCase with lawOrAdministrativeRegulation := false
    } = false ∧
    art724 {
      violationCase with violationCausesUnusable := false
    } = false ∧
    art724 { violationCase with unusable := false } = false ∧
    art724 { violationCase with nonTenantCause := false } = false := by
  decide

/-- Known nonconformity alone is insufficient; introducing
    either statutory danger changes the result. -/
theorem art731_known_defect_boundary :
    art731 knownDefectCase = false ∧
    art731 { knownDefectCase with safetyRisk := true } = true ∧
    art731 { knownDefectCase with healthRisk := true } = true := by
  decide

/-- Neither article entails the other; both can coexist. -/
theorem articles_independent_witnesses :
    (art724 sealCase = true ∧ art731 sealCase = false) ∧
    (art724 { emptyFacts with safetyRisk := true } = false ∧
      art731 { emptyFacts with safetyRisk := true } = true) ∧
    (art724 { titleCase with healthRisk := true } = true ∧
      art731 { titleCase with healthRisk := true } = true) := by
  decide

/-- Failure to establish Article 724 does not extinguish
    independently established Article 731 entitlement. -/
theorem art731_survives_art724_failure :
    art724 {
      titleCase with nonTenantCause := false, safetyRisk := true
    } = false ∧
    art731 {
      titleCase with nonTenantCause := false, safetyRisk := true
    } = true ∧
    canTerminate {
      titleCase with nonTenantCause := false, safetyRisk := true
    } = true := by
  decide

theorem empty_facts_no_ground :
    art724 emptyFacts = false ∧
    art731 emptyFacts = false ∧
    canTerminate emptyFacts = false := by
  decide

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 724、731 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def leaseArt724Binding :
    LegalModel ((Facts → Bool) × (Facts → Bool) × (Facts → Bool) × (Facts → Bool) × (Facts → Bool)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 724, "1"⟩,
      "有下列情形之一，非因承租人原因致使租赁物无法使用的，承租人可以解除合同："⟩
    "第724条规定三项法定情形之一且非因承租人原因致使租赁物无法使用时承租人可以解除合同。"
    "三项列举原文在下方 1.1–1.3 逐项映射；不替代合同效力与解除通知审查。"
    (measureGround, titleGround, violationGround, art724, canTerminate)
    (methods := [.literal, .systematic])
    (supporting := [
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 731, "1"⟩,
        "租赁物危及承租人的安全或者健康的，即使承租人订立合同时明知该租赁物质量不合格，承租人仍然可以随时解除合同。"⟩ "第731条独立危及安全健康解除权。"])
    (externalFacts := ["无法使用、非因承租人原因、查封扣押/权属争议/违法强制规定及因果关系。"])

@[legal_model] def leaseArt731Binding : LegalModel (Facts → Bool) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 731, "1"⟩,
      "租赁物危及承租人的安全或者健康的，即使承租人订立合同时明知该租赁物质量不合格，承租人仍然可以随时解除合同。"⟩
    "第731条规定租赁物危及安全或健康时承租人可随时解除合同，订约时明知质量不合格不阻却解除权。"
    "独立于第724条非因承租人原因及无法使用要件。"
    art731
    (methods := [.literal])
    (externalFacts := ["租赁物危及安全或健康的客观危险事实。"])

/-- 《民法典》第 724、731 条（租赁物无法使用三项解除事由与危及安全健康随时解除权）规范要素。 -/
@[legal_model, legal_non_action]
inductive LeaseHazardNormClause where
  | art724LeadListedGrounds
  | art724NonTenantUnusableCond
  | art724LesseeCanLead
  | art724TerminateRight
  | art724Item1SeizureDetention
  | art724Item2TitleDispute
  | art724Item3MandatoryUseViolation
  | art731SafetyOrHealthRiskCond
  | art731EvenIfKnewDefectCond
  | art731LesseeStillCanLead
  | art731TerminateAnytimeRight
  deriving DecidableEq, Repr

@[legal_model] def art724p1Clauses : LegalModel (List LeaseHazardNormClause) :=
  leaseArt724Binding.withExpected
    [.art724LeadListedGrounds, .art724NonTenantUnusableCond, .art724LesseeCanLead, .art724TerminateRight]
    "第724条第1款统领句规定具备三项情形之一且非因承租人原因致无法使用时承租人可以解除合同。"
    "对应全国库第724条第1款权利记录；三项列举在下方 1.1–1.3 分别映射。"

@[legal_model] def art724p1Mapping : EnumerationMapping art724p1Clauses :=
  art724p1Clauses.mapAtoms
    [("有下列情形之一", .art724LeadListedGrounds),
     ("非因承租人原因致使租赁物无法使用的", .art724NonTenantUnusableCond),
     ("承租人可以", .art724LesseeCanLead),
     ("解除合同", .art724TerminateRight)]

@[norm_projection] def art724p1Projection : EnumerationProjection art724p1Clauses :=
  art724p1Mapping.statement .right "承租人"
    (prerequisites := [
      "有下列情形之一，非因承租人原因致使租赁物无法使用",
      "租赁物被司法机关或者行政机关依法查封、扣押",
      "租赁物权属有争议",
      "租赁物具有违反法律、行政法规关于使用条件的强制性规定情形"])
    (decode := fun text => do
      let core ← art724p1Mapping.decode text
      let l1 ← art724p1Mapping.decode "有下列情形之一"
      let l2 ← art724p1Mapping.decode "非因承租人原因致使租赁物无法使用的"
      let l3 ← art724p1Mapping.decode "承租人可以"
      return l1 ++ l2 ++ l3 ++ core)
    (variants := [(fun t => t.replace "解除合同" "强行续租", none)])
    (wrongActors := ["出租人"])

@[legal_model] def art724i1Clauses : LegalModel (List LeaseHazardNormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 724, "1.1"⟩, "（一）租赁物被司法机关或者行政机关依法查封、扣押；"⟩
    "第724条第1项：租赁物被司法机关或者行政机关依法查封、扣押。" "对应本模块 measureGround。" [.art724Item1SeizureDetention]

@[legal_model] def art724i1Mapping : EnumerationMapping art724i1Clauses :=
  art724i1Clauses.mapSingle "租赁物被司法机关或者行政机关依法查封、扣押"

@[legal_model] def art724i2Clauses : LegalModel (List LeaseHazardNormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 724, "1.2"⟩, "（二）租赁物权属有争议；"⟩
    "第724条第2项：租赁物权属有争议。" "对应本模块 titleGround。" [.art724Item2TitleDispute]

@[legal_model] def art724i2Mapping : EnumerationMapping art724i2Clauses :=
  art724i2Clauses.mapSingle "租赁物权属有争议"

@[legal_model] def art724i3Clauses : LegalModel (List LeaseHazardNormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 724, "1.3"⟩, "（三）租赁物具有违反法律、行政法规关于使用条件的强制性规定情形。"⟩
    "第724条第3项：租赁物具有违反法律、行政法规关于使用条件的强制性规定情形。" "对应本模块 violationGround。" [.art724Item3MandatoryUseViolation]

@[legal_model] def art724i3Mapping : EnumerationMapping art724i3Clauses :=
  art724i3Clauses.mapSingle "租赁物具有违反法律、行政法规关于使用条件的强制性规定情形"

@[legal_model] def art731Clauses : LegalModel (List LeaseHazardNormClause) :=
  leaseArt731Binding.withExpected
    [.art731SafetyOrHealthRiskCond, .art731EvenIfKnewDefectCond, .art731LesseeStillCanLead, .art731TerminateAnytimeRight]
    "第731条规定租赁物危及承租人安全或者健康时，即使订约时明知质量不合格仍可随时解除合同。"
    "对应全国库第731条第1款权利记录。"

@[legal_model] def art731Mapping : EnumerationMapping art731Clauses :=
  art731Clauses.mapAtoms
    [("租赁物危及承租人的安全或者健康的", .art731SafetyOrHealthRiskCond),
     ("即使承租人订立合同时明知该租赁物质量不合格", .art731EvenIfKnewDefectCond),
     ("承租人仍然可以", .art731LesseeStillCanLead),
     ("随时解除合同", .art731TerminateAnytimeRight)]

@[norm_projection] def art731Projection : EnumerationProjection art731Clauses :=
  art731Mapping.statement .right "承租人"
    (prerequisites := ["租赁物危及承租人的安全或者健康", "即使承租人订立合同时明知该租赁物质量不合格"])
    (proceduralTiming := some "随时")
    (decode := fun text => do
      let core ← art731Mapping.decode text
      let c1 ← art731Mapping.decode "租赁物危及承租人的安全或者健康的"
      let c2 ← art731Mapping.decode "即使承租人订立合同时明知该租赁物质量不合格"
      let l3 ← art731Mapping.decode "承租人仍然可以"
      return c1 ++ c2 ++ l3 ++ core)
    (variants := [(fun t => t.replace "随时解除" "期满解除", none)])
    (wrongActors := ["出租人"])

end CnLaw.Semantics.LeaseHazard
