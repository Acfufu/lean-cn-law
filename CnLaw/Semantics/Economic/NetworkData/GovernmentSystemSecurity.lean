import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第十七条：为国家机关服务信息系统的数据安全管理

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第十七条。为国家机关提供服务的信息系统，
应参照电子政务系统的管理要求加强网络数据安全管理；具体管理要求由外部依据核定。
-/

namespace CnLaw.Semantics.NetworkData.GovernmentSystemSecurity
open CnLaw CnLaw.Organization

@[legal_source] def art17Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 17, "1"⟩
  quotation := "第十七条　为国家机关提供服务的信息系统应当参照电子政务系统的管理要求加强网络数据安全管理，保障网络数据安全。"

@[legal_model] structure GovernmentSystemFacts where
  providesSystemForStateOrgan : FactStatus
  strengthensManagementPerEgovRequirements : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art17Compliance : LegalModel (GovernmentSystemFacts → FactStatus) :=
  ⟨{ source := art17Source
     methods := [.literal, .systematic]
     conclusion := "为国家机关提供服务的信息系统，应参照电子政务系统的管理要求加强网络数据安全管理，保障网络数据安全。"
     scopeNote := "只核为国家机关提供服务的信息系统及参照电子政务管理要求加强管理；具体技术管理标准由外部依据核定。"
     externalFacts := ["是否为向国家机关提供服务的信息系统，是否参照电子政务系统的管理要求加强网络数据安全管理。"] },
   fun f =>
     f.providesSystemForStateOrgan.not.or f.strengthensManagementPerEgovRequirements⟩

theorem art17_exact (f : GovernmentSystemFacts) :
    art17Compliance.expected f =
      f.providesSystemForStateOrgan.not.or f.strengthensManagementPerEgovRequirements := rfl

theorem art17_established_iff (f : GovernmentSystemFacts) :
    art17Compliance.expected f = .established ↔
      f.providesSystemForStateOrgan = .negated ∨
      f.strengthensManagementPerEgovRequirements = .established := by
  rw [art17_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art17_negated_iff (f : GovernmentSystemFacts) :
    art17Compliance.expected f = .negated ↔
      f.providesSystemForStateOrgan = .established ∧
      f.strengthensManagementPerEgovRequirements = .negated := by
  rw [art17_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art17_edges :
    art17Compliance.expected ⟨.negated, .negated⟩ = .established ∧
    art17Compliance.expected ⟨.established, .established⟩ = .established ∧
    art17Compliance.expected ⟨.established, .negated⟩ = .negated ∧
    art17Compliance.expected ⟨.established, .undetermined⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive GovernmentSystemNormClause where
  | art17GovernmentSystemSecurity
  deriving DecidableEq, Repr

@[legal_model] def art17Clause : LegalModel (List GovernmentSystemNormClause) :=
  art17Compliance.withExpected [.art17GovernmentSystemSecurity]
    "第17条：为国家机关服务的信息系统应参照电子政务管理要求加强数据安全管理。"
    "对照第17条原文投影；实体判断见 art17Compliance。"

@[legal_model] def art17ClauseMapping : LegalModel.EnumerationMapping art17Clause :=
  art17Clause.mapSingleExplicit "为国家机关提供服务的信息系统应当参照电子政务系统的管理要求加强网络数据安全管理，保障网络数据安全。" [.art17GovernmentSystemSecurity]

@[norm_projection] def art17Projection : LegalModel.EnumerationProjection art17Clause :=
  { relation := .duty
    actor := "为国家机关提供服务的信息系统运营者"
    decode := fun text =>
      if text == "应当参照电子政务系统的管理要求加强网络数据安全管理，保障网络数据安全" then
        some [.art17GovernmentSystemSecurity]
      else none }

end CnLaw.Semantics.NetworkData.GovernmentSystemSecurity
