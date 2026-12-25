import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第四十八条：行业主管部门网络数据安全监督管理职责

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第四十八条。只核有关主管部门明确工作机构、
制定实施应急预案、组织风险评估、监督检查与指导督促整改五项职责；具体监管措施由外部依据核定。
-/

namespace CnLaw.Semantics.NetworkData.SectorSupervision
open CnLaw CnLaw.Organization

@[legal_source] def art48Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 48, "1"⟩
  quotation := "第四十八条　各有关主管部门承担本行业、本领域网络数据安全监督管理职责，应当明确本行业、本领域网络数据安全保护工作机构，统筹制定并组织实施本行业、本领域网络数据安全事件应急预案，定期组织开展本行业、本领域网络数据安全风险评估，对网络数据处理者履行网络数据安全保护义务情况进行监督检查，指导督促网络数据处理者及时对存在的风险隐患进行整改。"

@[legal_model] structure SectorSupervisionFacts where
  designatesSecurityWorkBody : FactStatus
  formulatesAndImplementsEmergencyPlan : FactStatus
  conductsRegularRiskAssessment : FactStatus
  supervisesCompliance : FactStatus
  guidesTimelyRectification : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art48Supervision : LegalModel (SectorSupervisionFacts → FactStatus) :=
  ⟨{ source := art48Source
     methods := [.literal]
     conclusion := "有关主管部门应明确本行业本领域网络数据安全保护工作机构，统筹制定并实施应急预案，定期组织风险评估，监督检查数据处理者义务履行，并指导督促及时整改风险隐患。"
     scopeNote := "只核五项行业监管职责是否落实；工作机构形式、预案内容、评估标准与整改期限由外部依据核定。"
     externalFacts := ["是否明确工作机构，是否制定并组织实施应急预案，是否定期组织风险评估，是否开展监督检查，是否指导督促及时整改。"] },
   fun f =>
     f.designatesSecurityWorkBody.and
       (f.formulatesAndImplementsEmergencyPlan.and
         (f.conductsRegularRiskAssessment.and
           (f.supervisesCompliance.and f.guidesTimelyRectification)))⟩

theorem art48_exact (f : SectorSupervisionFacts) :
    art48Supervision.expected f =
      f.designatesSecurityWorkBody.and
        (f.formulatesAndImplementsEmergencyPlan.and
          (f.conductsRegularRiskAssessment.and
            (f.supervisesCompliance.and f.guidesTimelyRectification))) := rfl

theorem art48_established_iff (f : SectorSupervisionFacts) :
    art48Supervision.expected f = .established ↔
      f.designatesSecurityWorkBody = .established ∧
      f.formulatesAndImplementsEmergencyPlan = .established ∧
      f.conductsRegularRiskAssessment = .established ∧
      f.supervisesCompliance = .established ∧
      f.guidesTimelyRectification = .established := by
  rw [art48_exact]
  simp only [FactStatus.and_eq_established_iff, and_assoc]

theorem art48_negated_iff (f : SectorSupervisionFacts) :
    art48Supervision.expected f = .negated ↔
      f.designatesSecurityWorkBody = .negated ∨
      f.formulatesAndImplementsEmergencyPlan = .negated ∨
      f.conductsRegularRiskAssessment = .negated ∨
      f.supervisesCompliance = .negated ∨
      f.guidesTimelyRectification = .negated := by
  rw [art48_exact]
  simp only [FactStatus.and_eq_negated_iff, or_assoc]

theorem art48_edges :
    art48Supervision.expected ⟨.established, .established, .established, .established, .established⟩ = .established ∧
    art48Supervision.expected ⟨.established, .established, .established, .negated, .established⟩ = .negated ∧
    art48Supervision.expected ⟨.undetermined, .established, .established, .established, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive SectorSupervisionNormClause where
  | art48SectorSupervision
  deriving DecidableEq, Repr

@[legal_model] def art48Clause : LegalModel (List SectorSupervisionNormClause) :=
  art48Supervision.withExpected [.art48SectorSupervision]
    "第48条：行业主管部门承担五项网络数据安全监督管理职责。"
    "对照第48条原文投影；实体判断见 art48Supervision。"

@[legal_model] def art48ClauseMapping : LegalModel.EnumerationMapping art48Clause :=
  art48Clause.mapSingleExplicit "各有关主管部门承担本行业、本领域网络数据安全监督管理职责，应当明确本行业、本领域网络数据安全保护工作机构，统筹制定并组织实施本行业、本领域网络数据安全事件应急预案，定期组织开展本行业、本领域网络数据安全风险评估，对网络数据处理者履行网络数据安全保护义务情况进行监督检查，指导督促网络数据处理者及时对存在的风险隐患进行整改。" [.art48SectorSupervision]

@[norm_projection] def art48Projection : LegalModel.EnumerationProjection art48Clause :=
  { relation := .authority
    actor := "有关主管部门"
    decode := fun text =>
      if text == "明确本行业、本领域网络数据安全保护工作机构" ||
         text == "统筹制定并组织实施本行业、本领域网络数据安全事件应急预案" ||
         text == "定期组织开展本行业、本领域网络数据安全风险评估" ||
         text == "对网络数据处理者履行网络数据安全保护义务情况进行监督检查" ||
         text == "指导督促网络数据处理者及时对存在的风险隐患进行整改" then
        some [.art48SectorSupervision]
      else none }

end CnLaw.Semantics.NetworkData.SectorSupervision
