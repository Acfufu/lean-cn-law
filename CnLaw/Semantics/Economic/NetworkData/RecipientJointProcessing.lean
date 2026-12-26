import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第十二条第二至三款：数据接收方义务与共同处理约定

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第十二条第二、三款。只核接收方履行安全保护义务并
按约定目的方式范围处理，以及两个以上处理者共同决定处理目的和处理方式时约定各自权利和义务。
-/

namespace CnLaw.Semantics.NetworkData.RecipientJointProcessing
open CnLaw CnLaw.Organization

@[legal_source] def art12p2Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 12, "2"⟩
  quotation := "网络数据接收方应当履行网络数据安全保护义务，并按照约定的目的、方式、范围等处理个人信息和重要数据。"

@[legal_source] def art12p3Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 12, "3"⟩
  quotation := "两个以上的网络数据处理者共同决定个人信息和重要数据的处理目的和处理方式的，应当约定各自的权利和义务。"

@[legal_model] structure RecipientObligationsFacts where
  receivesPersonalOrImportantData : FactStatus
  fulfillsSecurityObligations : FactStatus
  processesPerAgreedPurposeMethodScope : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art12p2Compliance : LegalModel (RecipientObligationsFacts → FactStatus) :=
  ⟨{ source := art12p2Source
     methods := [.literal]
     conclusion := "网络数据接收方应履行网络数据安全保护义务，并按约定目的、方式、范围等处理个人信息和重要数据。"
     scopeNote := "只核接收方安全保护义务与按约定处理两项；约定内容合法有效性、具体处理事实由外部依据核定。"
     externalFacts := ["是否接收个人信息或重要数据，是否履行安全保护义务，是否按约定目的方式范围处理。"] },
   fun f =>
     f.receivesPersonalOrImportantData.not.or
       (f.fulfillsSecurityObligations.and f.processesPerAgreedPurposeMethodScope)⟩

theorem art12p2_exact (f : RecipientObligationsFacts) :
    art12p2Compliance.expected f =
      f.receivesPersonalOrImportantData.not.or
        (f.fulfillsSecurityObligations.and f.processesPerAgreedPurposeMethodScope) := rfl

theorem art12p2_established_iff (f : RecipientObligationsFacts) :
    art12p2Compliance.expected f = .established ↔
      f.receivesPersonalOrImportantData = .negated ∨
      (f.fulfillsSecurityObligations = .established ∧
       f.processesPerAgreedPurposeMethodScope = .established) := by
  rw [art12p2_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_established_iff]

theorem art12p2_negated_iff (f : RecipientObligationsFacts) :
    art12p2Compliance.expected f = .negated ↔
      f.receivesPersonalOrImportantData = .established ∧
      (f.fulfillsSecurityObligations = .negated ∨
       f.processesPerAgreedPurposeMethodScope = .negated) := by
  rw [art12p2_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_negated_iff]

theorem art12p2_edges :
    art12p2Compliance.expected ⟨.negated, .negated, .negated⟩ = .established ∧
    art12p2Compliance.expected ⟨.established, .established, .established⟩ = .established ∧
    art12p2Compliance.expected ⟨.established, .negated, .established⟩ = .negated ∧
    art12p2Compliance.expected ⟨.established, .undetermined, .established⟩ = .undetermined := by
  decide

@[legal_model] structure JointProcessingFacts where
  jointlyDecidesPurposeAndMethod : FactStatus
  agreesRightsAndObligations : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art12p3Compliance : LegalModel (JointProcessingFacts → FactStatus) :=
  ⟨{ source := art12p3Source
     methods := [.literal]
     conclusion := "两个以上处理者共同决定个人信息和重要数据的处理目的和处理方式的，应约定各自的权利和义务。"
     scopeNote := "只核共同决定处理目的和处理方式与约定各自权利义务；共同处理内部责任分配与对外责任另依法律处理。"
     externalFacts := ["是否两个以上处理者共同决定个人信息和重要数据的处理目的和处理方式，是否约定各自的权利和义务。"] },
   fun f =>
     f.jointlyDecidesPurposeAndMethod.not.or f.agreesRightsAndObligations⟩

theorem art12p3_exact (f : JointProcessingFacts) :
    art12p3Compliance.expected f =
      f.jointlyDecidesPurposeAndMethod.not.or f.agreesRightsAndObligations := rfl

theorem art12p3_established_iff (f : JointProcessingFacts) :
    art12p3Compliance.expected f = .established ↔
      f.jointlyDecidesPurposeAndMethod = .negated ∨
      f.agreesRightsAndObligations = .established := by
  rw [art12p3_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art12p3_negated_iff (f : JointProcessingFacts) :
    art12p3Compliance.expected f = .negated ↔
      f.jointlyDecidesPurposeAndMethod = .established ∧
      f.agreesRightsAndObligations = .negated := by
  rw [art12p3_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art12p3_edges :
    art12p3Compliance.expected ⟨.negated, .negated⟩ = .established ∧
    art12p3Compliance.expected ⟨.established, .established⟩ = .established ∧
    art12p3Compliance.expected ⟨.established, .negated⟩ = .negated ∧
    art12p3Compliance.expected ⟨.established, .undetermined⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive RecipientJointNormClause where
  | art12p2RecipientDuty
  | art12p3JointAgreement
  deriving DecidableEq, Repr

@[legal_model] def art12p2Clause : LegalModel (List RecipientJointNormClause) :=
  art12p2Compliance.withExpected [.art12p2RecipientDuty]
    "第12条第2款：接收方履行网络数据安全保护义务并按约定目的方式范围处理。"
    "对照第12条第2款原文投影；实体判断见 art12p2Compliance。"

@[legal_model] def art12p3Clause : LegalModel (List RecipientJointNormClause) :=
  art12p3Compliance.withExpected [.art12p3JointAgreement]
    "第12条第3款：两个以上处理者共同决定处理目的和处理方式时约定各自权利和义务。"
    "对照第12条第3款原文投影；实体判断见 art12p3Compliance。"

@[legal_model] def art12p2ClauseMapping : LegalModel.EnumerationMapping art12p2Clause :=
  art12p2Clause.mapSingleExplicit "网络数据接收方应当履行网络数据安全保护义务，并按照约定的目的、方式、范围等处理个人信息和重要数据。" [.art12p2RecipientDuty]

@[norm_projection] def art12p2Projection : LegalModel.EnumerationProjection art12p2Clause :=
  { relation := .duty
    actor := "网络数据接收方"
    decode := fun text =>
      if text == "应当履行网络数据安全保护义务，并按照约定的目的、方式、范围等处理个人信息和重要数据" then
        some [.art12p2RecipientDuty]
      else none }

@[legal_model] def art12p3ClauseMapping : LegalModel.EnumerationMapping art12p3Clause :=
  art12p3Clause.mapSingleExplicit "两个以上的网络数据处理者共同决定个人信息和重要数据的处理目的和处理方式的，应当约定各自的权利和义务。" [.art12p3JointAgreement]

@[norm_projection] def art12p3Projection : LegalModel.EnumerationProjection art12p3Clause :=
  { relation := .duty
    actor := "两个以上的网络数据处理者"
    decode := fun text =>
      if text == "应当约定各自的权利和义务" then some [.art12p3JointAgreement] else none }

end CnLaw.Semantics.NetworkData.RecipientJointProcessing
