import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第十六条：为机关、关基运营者或公共基础设施提供服务时的保护义务

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第十六条。只核服务或参与建设运行维护情形触发时，
依照法律、法规规定和合同约定履行网络数据安全保护义务；具体法律法规与合同内容由外部核定。
-/

namespace CnLaw.Semantics.NetworkData.CriticalServiceObligations
open CnLaw CnLaw.Organization

@[legal_source] def art16Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 16, "1"⟩
  quotation := "第十六条　网络数据处理者为国家机关、关键信息基础设施运营者提供服务，或者参与其他公共基础设施、公共服务系统建设、运行、维护的，应当依照法律、法规的规定和合同约定履行网络数据安全保护义务，提供安全、稳定、持续的服务。"

@[legal_model] structure CriticalServiceFacts where
  servesStateOrganOrCiiOperator : FactStatus
  participatesInPublicInfrastructureOrService : FactStatus
  fulfillsSecurityObligationsPerLawAndContract : FactStatus
  providesSafeStableContinuousService : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art16Trigger (f : CriticalServiceFacts) : FactStatus :=
  f.servesStateOrganOrCiiOperator.or f.participatesInPublicInfrastructureOrService

@[legal_model] def art16Compliance : LegalModel (CriticalServiceFacts → FactStatus) :=
  ⟨{ source := art16Source
     methods := [.literal, .systematic]
     conclusion := "为国家机关、关键信息基础设施运营者提供服务，或参与其他公共基础设施、公共服务系统建设运行维护的网络数据处理者，应依照法律法规规定和合同约定履行网络数据安全保护义务，并提供安全、稳定、持续的服务。"
     scopeNote := "只核第一款服务/参与情形触发、依法依约履行保护义务及提供安全稳定持续服务；第二款未经同意访问获取留存使用泄露提供与关联分析禁止另核；具体履行程度由外部依据核定。"
     externalFacts := ["是否为国家机关或关基运营者提供服务，是否参与公共基础设施或公共服务系统建设运行维护，是否依照法律法规和合同履行数据安全保护义务，是否提供安全稳定持续服务。"] },
   fun f => (art16Trigger f).not.or
     (f.fulfillsSecurityObligationsPerLawAndContract.and f.providesSafeStableContinuousService)⟩

theorem art16Trigger_exact (f : CriticalServiceFacts) :
    art16Trigger f =
      f.servesStateOrganOrCiiOperator.or f.participatesInPublicInfrastructureOrService := rfl

theorem art16_exact (f : CriticalServiceFacts) :
    art16Compliance.expected f =
      (art16Trigger f).not.or
        (f.fulfillsSecurityObligationsPerLawAndContract.and f.providesSafeStableContinuousService) := rfl

theorem art16_established_iff (f : CriticalServiceFacts) :
    art16Compliance.expected f = .established ↔
      (f.servesStateOrganOrCiiOperator = .negated ∧
       f.participatesInPublicInfrastructureOrService = .negated) ∨
      (f.fulfillsSecurityObligationsPerLawAndContract = .established ∧
       f.providesSafeStableContinuousService = .established) := by
  rw [art16_exact, art16Trigger_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem art16_negated_iff (f : CriticalServiceFacts) :
    art16Compliance.expected f = .negated ↔
      (f.servesStateOrganOrCiiOperator = .established ∨
       f.participatesInPublicInfrastructureOrService = .established) ∧
      (f.fulfillsSecurityObligationsPerLawAndContract = .negated ∨
       f.providesSafeStableContinuousService = .negated) := by
  rw [art16_exact, art16Trigger_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff]

theorem art16_edges :
    art16Compliance.expected ⟨.negated, .negated, .negated, .negated⟩ = .established ∧
    art16Compliance.expected ⟨.established, .negated, .established, .established⟩ = .established ∧
    art16Compliance.expected ⟨.negated, .established, .established, .established⟩ = .established ∧
    art16Compliance.expected ⟨.established, .negated, .negated, .established⟩ = .negated ∧
    art16Compliance.expected ⟨.established, .negated, .established, .negated⟩ = .negated ∧
    art16Compliance.expected ⟨.undetermined, .negated, .negated, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive CriticalServiceNormClause where
  | art16CriticalServiceSecurity
  deriving DecidableEq, Repr

@[legal_model] def art16Clause : LegalModel (List CriticalServiceNormClause) :=
  art16Compliance.withExpected [.art16CriticalServiceSecurity]
    "第16条：为机关、关基运营者或公共基础设施提供服务时依法依约履行数据安全保护义务。"
    "对照第16条原文投影；实体判断见 art16Compliance。"

@[legal_model] def art16ClauseMapping : LegalModel.EnumerationMapping art16Clause :=
  art16Clause.mapSingleExplicit "网络数据处理者为国家机关、关键信息基础设施运营者提供服务，或者参与其他公共基础设施、公共服务系统建设、运行、维护的，应当依照法律、法规的规定和合同约定履行网络数据安全保护义务，提供安全、稳定、持续的服务。" [.art16CriticalServiceSecurity]

@[norm_projection] def art16Projection : LegalModel.EnumerationProjection art16Clause :=
  { relation := .duty
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "应当依照法律、法规的规定和合同约定履行网络数据安全保护义务" then
        some [.art16CriticalServiceSecurity]
      else none }

end CnLaw.Semantics.NetworkData.CriticalServiceObligations
