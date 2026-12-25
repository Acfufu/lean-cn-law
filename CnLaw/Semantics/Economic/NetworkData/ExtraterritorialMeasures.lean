import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第五十四条：境外组织、个人危害数据安全时必要措施的触发要件

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第五十四条。只核境外组织、个人从事危害国家安全、
公共利益或侵害境内公民个人信息权益的数据处理活动时，采取相应必要措施的触发条件；
具体措施种类与合法性由外部依据核定。
-/

namespace CnLaw.Semantics.NetworkData.ExtraterritorialMeasures
open CnLaw CnLaw.Organization

@[legal_source] def art54Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 54, "1"⟩
  quotation := "第五十四条　境外的组织、个人从事危害中华人民共和国国家安全、公共利益，或者侵害中华人民共和国公民的个人信息权益的网络数据处理活动的，国家网信部门会同有关主管部门可以依法采取相应的必要措施。"

@[legal_model] structure ExtraterritorialHarmsFacts where
  overseasActorConductsDataActivity : FactStatus
  harmsNationalSecurity : FactStatus
  harmsPublicInterest : FactStatus
  infringesCitizenPersonalInfo : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art54MeasureTrigger : LegalModel (ExtraterritorialHarmsFacts → FactStatus) :=
  ⟨{ source := art54Source
     methods := [.literal, .systematic]
     conclusion := "境外组织、个人从事危害国家安全、公共利益或侵害境内公民个人信息权益的网络数据处理活动的，国家网信部门会同有关主管部门可以依法采取相应必要措施。"
     scopeNote := "只核采取必要措施的触发条件，不决定具体措施种类、比例与程序；措施合法性由外部依据核定。"
     externalFacts := ["是否境外组织或个人从事网络数据处理活动，是否危害国家安全，是否危害公共利益，是否侵害境内公民个人信息权益。"] },
   fun f =>
     f.overseasActorConductsDataActivity.and
       (f.harmsNationalSecurity.or
         (f.harmsPublicInterest.or f.infringesCitizenPersonalInfo))⟩

theorem art54_exact (f : ExtraterritorialHarmsFacts) :
    art54MeasureTrigger.expected f =
      f.overseasActorConductsDataActivity.and
        (f.harmsNationalSecurity.or
          (f.harmsPublicInterest.or f.infringesCitizenPersonalInfo)) := rfl

theorem art54_established_iff (f : ExtraterritorialHarmsFacts) :
    art54MeasureTrigger.expected f = .established ↔
      f.overseasActorConductsDataActivity = .established ∧
      (f.harmsNationalSecurity = .established ∨
       f.harmsPublicInterest = .established ∨
       f.infringesCitizenPersonalInfo = .established) := by
  rw [art54_exact]
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff, or_assoc]

theorem art54_negated_iff (f : ExtraterritorialHarmsFacts) :
    art54MeasureTrigger.expected f = .negated ↔
      f.overseasActorConductsDataActivity = .negated ∨
      (f.harmsNationalSecurity = .negated ∧
       f.harmsPublicInterest = .negated ∧
       f.infringesCitizenPersonalInfo = .negated) := by
  rw [art54_exact]
  simp only [FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, and_assoc]

theorem art54_edges :
    art54MeasureTrigger.expected ⟨.established, .established, .negated, .negated⟩ = .established ∧
    art54MeasureTrigger.expected ⟨.established, .negated, .established, .negated⟩ = .established ∧
    art54MeasureTrigger.expected ⟨.established, .negated, .negated, .established⟩ = .established ∧
    art54MeasureTrigger.expected ⟨.negated, .established, .negated, .negated⟩ = .negated ∧
    art54MeasureTrigger.expected ⟨.established, .undetermined, .negated, .negated⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive ExtraterritorialMeasuresNormClause where
  | art54NecessaryMeasures
  deriving DecidableEq, Repr

@[legal_model] def art54Clause : LegalModel (List ExtraterritorialMeasuresNormClause) :=
  art54MeasureTrigger.withExpected [.art54NecessaryMeasures]
    "第54条：境外组织个人从事危害国家安全、公共利益或侵害公民个人信息权益的数据活动时，可依法采取必要措施。"
    "对照第54条原文投影；触发判断见 art54MeasureTrigger。"

@[legal_model] def art54ClauseMapping : LegalModel.EnumerationMapping art54Clause :=
  art54Clause.mapSingleExplicit "境外的组织、个人从事危害中华人民共和国国家安全、公共利益，或者侵害中华人民共和国公民的个人信息权益的网络数据处理活动的，国家网信部门会同有关主管部门可以依法采取相应的必要措施。" [.art54NecessaryMeasures]

@[norm_projection] def art54Projection : LegalModel.EnumerationProjection art54Clause :=
  { relation := .authority
    actor := "国家网信部门会同有关主管部门"
    decode := fun text =>
      if text == "可以依法采取相应的必要措施" then some [.art54NecessaryMeasures] else none }

end CnLaw.Semantics.NetworkData.ExtraterritorialMeasures
