import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第四十九条：风险信息共享、监测预警与应急处置职责

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第四十九条。只核国家网信部门统筹协调有关主管部门
开展风险信息汇总研判共享发布、监测预警与应急处置三项职责；具体技术机制与事件分级由外部核定。
-/

namespace CnLaw.Semantics.NetworkData.RiskInfoResponse
open CnLaw CnLaw.Organization

@[legal_source] def art49Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 49, "1"⟩
  quotation := "第四十九条　国家网信部门统筹协调有关主管部门及时汇总、研判、共享、发布网络数据安全风险相关信息，加强网络数据安全信息共享、网络数据安全风险和威胁监测预警以及网络数据安全事件应急处置工作。"

@[legal_model] structure RiskInfoResponseFacts where
  coordinatesRiskInfoAggregationPublication : FactStatus
  strengthensMonitoringAndWarning : FactStatus
  strengthensEmergencyHandling : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art49Response : LegalModel (RiskInfoResponseFacts → FactStatus) :=
  ⟨{ source := art49Source
     methods := [.literal, .systematic]
     conclusion := "国家网信部门统筹协调有关主管部门及时汇总、研判、共享、发布网络数据安全风险相关信息，加强风险监测预警与网络数据安全事件应急处置。"
     scopeNote := "只核三项统筹职责；信息汇总研判共享发布的具体机制、风险监测预警能力与事件应急处置措施由外部依据核定。"
     externalFacts := ["是否统筹协调风险信息汇总研判共享发布，是否加强风险监测预警，是否加强事件应急处置。"] },
   fun f =>
     f.coordinatesRiskInfoAggregationPublication.and
       (f.strengthensMonitoringAndWarning.and f.strengthensEmergencyHandling)⟩

theorem art49_exact (f : RiskInfoResponseFacts) :
    art49Response.expected f =
      f.coordinatesRiskInfoAggregationPublication.and
        (f.strengthensMonitoringAndWarning.and f.strengthensEmergencyHandling) := rfl

theorem art49_established_iff (f : RiskInfoResponseFacts) :
    art49Response.expected f = .established ↔
      f.coordinatesRiskInfoAggregationPublication = .established ∧
      f.strengthensMonitoringAndWarning = .established ∧
      f.strengthensEmergencyHandling = .established := by
  rw [art49_exact]
  simp only [FactStatus.and_eq_established_iff, and_assoc]

theorem art49_negated_iff (f : RiskInfoResponseFacts) :
    art49Response.expected f = .negated ↔
      f.coordinatesRiskInfoAggregationPublication = .negated ∨
      f.strengthensMonitoringAndWarning = .negated ∨
      f.strengthensEmergencyHandling = .negated := by
  rw [art49_exact]
  simp only [FactStatus.and_eq_negated_iff, or_assoc]

theorem art49_edges :
    art49Response.expected ⟨.established, .established, .established⟩ = .established ∧
    art49Response.expected ⟨.negated, .established, .established⟩ = .negated ∧
    art49Response.expected ⟨.undetermined, .established, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive RiskInfoResponseNormClause where
  | art49RiskInfoResponse
  deriving DecidableEq, Repr

@[legal_model] def art49Clause : LegalModel (List RiskInfoResponseNormClause) :=
  art49Response.withExpected [.art49RiskInfoResponse]
    "第49条：国家网信部门统筹风险信息汇总研判共享发布、监测预警与应急处置。"
    "对照第49条原文投影；实体判断见 art49Response。"

@[legal_model] def art49ClauseMapping : LegalModel.EnumerationMapping art49Clause :=
  art49Clause.mapSingleExplicit "国家网信部门统筹协调有关主管部门及时汇总、研判、共享、发布网络数据安全风险相关信息，加强网络数据安全信息共享、网络数据安全风险和威胁监测预警以及网络数据安全事件应急处置工作。" [.art49RiskInfoResponse]

@[norm_projection] def art49Projection : LegalModel.EnumerationProjection art49Clause :=
  { relation := .authority
    actor := "国家网信部门"
    decode := fun text =>
      if text == "统筹协调有关主管部门及时汇总、研判、共享、发布网络数据安全风险相关信息" ||
         text == "加强网络数据安全信息共享、网络数据安全风险和威胁监测预警以及网络数据安全事件应急处置工作" then
        some [.art49RiskInfoResponse]
      else none }

end CnLaw.Semantics.NetworkData.RiskInfoResponse
