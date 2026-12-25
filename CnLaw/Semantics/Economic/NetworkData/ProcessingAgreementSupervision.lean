import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第十二条第一款：提供委托处理合同、监督与三年记录保存

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第十二条第一款。只核向其他处理者提供、委托处理
个人信息和重要数据时的合同约定、接收方履约监督及处理情况记录至少保存三年三项义务；
第二、三款接收方义务与共同处理约定另行核验。
-/

namespace CnLaw.Semantics.NetworkData.ProcessingAgreementSupervision
open CnLaw CnLaw.Organization

@[legal_source] def art12p1Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 12, "1"⟩
  quotation := "网络数据处理者向其他网络数据处理者提供、委托处理个人信息和重要数据的，应当通过合同等与网络数据接收方约定处理目的、方式、范围以及安全保护义务等，并对网络数据接收方履行义务的情况进行监督。向其他网络数据处理者提供、委托处理个人信息和重要数据的处理情况记录，应当至少保存3年。"

@[legal_model] structure ProcessingAgreementFacts where
  providesOrEntrustsData : FactStatus
  contractSetsPurposeMethodScopeAndSecurity : FactStatus
  supervisesRecipientPerformance : FactStatus
  retainsRecordsAtLeast3Years : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art12p1Compliance : LegalModel (ProcessingAgreementFacts → FactStatus) :=
  ⟨{ source := art12p1Source
     methods := [.literal, .systematic]
     conclusion := "向其他处理者提供、委托处理个人信息和重要数据的，应通过合同等约定处理目的、方式、范围及安全保护义务并监督接收方履约，处理情况记录至少保存三年。"
     scopeNote := "只核第一款三项义务；合同形式与具体条款充分性、监督方式及记录保存起算由外部依据核定；第二、三款另行核验。"
     externalFacts := ["是否向其他处理者提供或委托处理个人信息和重要数据，合同是否约定目的方式范围及安全保护义务，是否监督接收方履约，处理情况记录是否保存至少三年。"] },
   fun f =>
     f.providesOrEntrustsData.not.or
       (f.contractSetsPurposeMethodScopeAndSecurity.and
         (f.supervisesRecipientPerformance.and f.retainsRecordsAtLeast3Years))⟩

theorem art12p1_exact (f : ProcessingAgreementFacts) :
    art12p1Compliance.expected f =
      f.providesOrEntrustsData.not.or
        (f.contractSetsPurposeMethodScopeAndSecurity.and
          (f.supervisesRecipientPerformance.and f.retainsRecordsAtLeast3Years)) := rfl

theorem art12p1_established_iff (f : ProcessingAgreementFacts) :
    art12p1Compliance.expected f = .established ↔
      f.providesOrEntrustsData = .negated ∨
      (f.contractSetsPurposeMethodScopeAndSecurity = .established ∧
       f.supervisesRecipientPerformance = .established ∧
       f.retainsRecordsAtLeast3Years = .established) := by
  rw [art12p1_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_established_iff, and_assoc]

theorem art12p1_negated_iff (f : ProcessingAgreementFacts) :
    art12p1Compliance.expected f = .negated ↔
      f.providesOrEntrustsData = .established ∧
      (f.contractSetsPurposeMethodScopeAndSecurity = .negated ∨
       f.supervisesRecipientPerformance = .negated ∨
       f.retainsRecordsAtLeast3Years = .negated) := by
  rw [art12p1_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

theorem art12p1_edges :
    art12p1Compliance.expected ⟨.negated, .negated, .negated, .negated⟩ = .established ∧
    art12p1Compliance.expected ⟨.established, .established, .established, .established⟩ = .established ∧
    art12p1Compliance.expected ⟨.established, .established, .negated, .established⟩ = .negated ∧
    art12p1Compliance.expected ⟨.established, .undetermined, .established, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive ProcessingAgreementNormClause where
  | art12p1AgreementSupervision
  deriving DecidableEq, Repr

@[legal_model] def art12p1Clause : LegalModel (List ProcessingAgreementNormClause) :=
  art12p1Compliance.withExpected [.art12p1AgreementSupervision]
    "第12条第1款：提供委托处理数据应合同约定、监督接收方并至少保存记录三年。"
    "对照第12条第1款原文投影；实体判断见 art12p1Compliance。"

@[legal_model] def art12p1ClauseMapping : LegalModel.EnumerationMapping art12p1Clause :=
  art12p1Clause.mapSingleExplicit "网络数据处理者向其他网络数据处理者提供、委托处理个人信息和重要数据的，应当通过合同等与网络数据接收方约定处理目的、方式、范围以及安全保护义务等，并对网络数据接收方履行义务的情况进行监督。向其他网络数据处理者提供、委托处理个人信息和重要数据的处理情况记录，应当至少保存3年。" [.art12p1AgreementSupervision]

@[norm_projection] def art12p1Projection : LegalModel.EnumerationProjection art12p1Clause :=
  { relation := .duty
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "应当通过合同等与网络数据接收方约定处理目的、方式、范围以及安全保护义务等，并对网络数据接收方履行义务的情况进行监督" ||
         text == "应当至少保存3年" then
        some [.art12p1AgreementSupervision]
      else none }

end CnLaw.Semantics.NetworkData.ProcessingAgreementSupervision
