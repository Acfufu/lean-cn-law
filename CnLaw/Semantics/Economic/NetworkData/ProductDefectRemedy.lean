import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第十条：产品服务标准、安全缺陷补救告知与24小时报告

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第十条。只核产品服务符合强制性国家标准、
发现安全缺陷漏洞后立即补救、及时告知用户并报告主管部门，以及涉及危害国家安全公共利益时
24小时内报告；是否符合标准、缺陷漏洞与危害认定由外部依据核定。
-/

namespace CnLaw.Semantics.NetworkData.ProductDefectRemedy
open CnLaw CnLaw.Organization

@[legal_source] def art10Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 10, "1"⟩
  quotation := "第十条　网络数据处理者提供的网络产品、服务应当符合相关国家标准的强制性要求；发现网络产品、服务存在安全缺陷、漏洞等风险时，应当立即采取补救措施，按照规定及时告知用户并向有关主管部门报告；涉及危害国家安全、公共利益的，网络数据处理者还应当在24小时内向有关主管部门报告。"

@[legal_model] structure ProductDefectFacts where
  providesNetworkProductOrService : FactStatus
  meetsMandatoryNationalStandards : FactStatus
  discoversDefectOrVulnerability : FactStatus
  takesImmediateRemedy : FactStatus
  notifiesUsersTimely : FactStatus
  reportsToCompetentDepartment : FactStatus
  harmsNationalSecurityOrPublicInterest : FactStatus
  reportsWithin24Hours : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art10Compliance : LegalModel (ProductDefectFacts → FactStatus) :=
  ⟨{ source := art10Source
     methods := [.literal, .systematic]
     conclusion := "提供的网络产品服务应符合强制性国家标准；发现缺陷漏洞风险应立即补救、及时告知用户并报告主管部门；涉及危害国家安全公共利益的还应在24小时内报告主管部门。"
     scopeNote := "只核标准符合、补救告知报告与24小时报告三组条件义务；标准适用、缺陷漏洞与危害认定由外部依据核定。"
     externalFacts := ["是否提供网络产品或服务，是否符合相关国家标准强制性要求，是否发现安全缺陷漏洞，是否立即补救，是否及时告知用户并报告主管部门，是否涉及危害国家安全公共利益，是否24小时内报告。"] },
   fun f =>
     (f.providesNetworkProductOrService.not.or f.meetsMandatoryNationalStandards).and
       ((f.discoversDefectOrVulnerability.not.or
           (f.takesImmediateRemedy.and (f.notifiesUsersTimely.and f.reportsToCompetentDepartment))).and
         ((f.discoversDefectOrVulnerability.and f.harmsNationalSecurityOrPublicInterest).not.or
           f.reportsWithin24Hours))⟩

theorem art10_exact (f : ProductDefectFacts) :
    art10Compliance.expected f =
      (f.providesNetworkProductOrService.not.or f.meetsMandatoryNationalStandards).and
        ((f.discoversDefectOrVulnerability.not.or
            (f.takesImmediateRemedy.and (f.notifiesUsersTimely.and f.reportsToCompetentDepartment))).and
          ((f.discoversDefectOrVulnerability.and f.harmsNationalSecurityOrPublicInterest).not.or
            f.reportsWithin24Hours)) := rfl

theorem art10_established_iff (f : ProductDefectFacts) :
    art10Compliance.expected f = .established ↔
      (f.providesNetworkProductOrService = .negated ∨
        f.meetsMandatoryNationalStandards = .established) ∧
      (f.discoversDefectOrVulnerability = .negated ∨
        (f.takesImmediateRemedy = .established ∧
         f.notifiesUsersTimely = .established ∧
         f.reportsToCompetentDepartment = .established)) ∧
      (f.discoversDefectOrVulnerability = .negated ∨
        f.harmsNationalSecurityOrPublicInterest = .negated ∨
        f.reportsWithin24Hours = .established) := by
  rw [art10_exact]
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

theorem art10_negated_iff (f : ProductDefectFacts) :
    art10Compliance.expected f = .negated ↔
      (f.providesNetworkProductOrService = .established ∧
        f.meetsMandatoryNationalStandards = .negated) ∨
      (f.discoversDefectOrVulnerability = .established ∧
        (f.takesImmediateRemedy = .negated ∨
         f.notifiesUsersTimely = .negated ∨
         f.reportsToCompetentDepartment = .negated)) ∨
      (f.discoversDefectOrVulnerability = .established ∧
        f.harmsNationalSecurityOrPublicInterest = .established ∧
        f.reportsWithin24Hours = .negated) := by
  rw [art10_exact]
  simp only [FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff, and_assoc, or_assoc]

theorem art10_edges :
    art10Compliance.expected ⟨.negated, .negated, .negated, .negated, .negated, .negated, .negated, .negated⟩ = .established ∧
    art10Compliance.expected ⟨.established, .established, .established, .established, .established, .established, .negated, .negated⟩ = .established ∧
    art10Compliance.expected ⟨.established, .established, .established, .established, .established, .established, .established, .established⟩ = .established ∧
    art10Compliance.expected ⟨.established, .negated, .negated, .negated, .negated, .negated, .negated, .negated⟩ = .negated ∧
    art10Compliance.expected ⟨.established, .established, .established, .established, .negated, .established, .negated, .negated⟩ = .negated ∧
    art10Compliance.expected ⟨.established, .established, .established, .established, .established, .established, .established, .negated⟩ = .negated ∧
    art10Compliance.expected ⟨.established, .established, .established, .undetermined, .established, .established, .established, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive ProductDefectNormClause where
  | art10ProductDefectRemedy
  deriving DecidableEq, Repr

@[legal_model] def art10Clause : LegalModel (List ProductDefectNormClause) :=
  art10Compliance.withExpected [.art10ProductDefectRemedy]
    "第10条：产品服务符合强制标准，发现缺陷应立即补救、告知用户、报告主管部门，涉国安公益24小时内报告。"
    "对照第10条原文投影；实体判断见 art10Compliance。"

@[legal_model] def art10ClauseMapping : LegalModel.EnumerationMapping art10Clause :=
  art10Clause.mapSingleExplicit "网络数据处理者提供的网络产品、服务应当符合相关国家标准的强制性要求；发现网络产品、服务存在安全缺陷、漏洞等风险时，应当立即采取补救措施，按照规定及时告知用户并向有关主管部门报告；涉及危害国家安全、公共利益的，网络数据处理者还应当在24小时内向有关主管部门报告。" [.art10ProductDefectRemedy]

@[norm_projection] def art10Projection : LegalModel.EnumerationProjection art10Clause :=
  { relation := .duty
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "应当立即采取补救措施，按照规定及时告知用户并向有关主管部门报告" ||
         text == "还应当在24小时内向有关主管部门报告" then
        some [.art10ProductDefectRemedy]
      else none }

end CnLaw.Semantics.NetworkData.ProductDefectRemedy
