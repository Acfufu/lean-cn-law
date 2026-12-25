import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第三十九条：跨境安全风险防范与技术措施规避禁止

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第三十九条后两句。只核任何个人、组织
不得提供专门用于破坏、避开技术措施的程序工具，以及明知他人从事相关活动不得提供技术支持或帮助；
国家层面防范处置措施不在本模型范围内。
-/

namespace CnLaw.Semantics.NetworkData.CrossBorderRiskTools
open CnLaw CnLaw.Organization

@[legal_source] def art39Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 39, "1"⟩
  quotation := "第三十九条　国家采取措施，防范、处置网络数据跨境安全风险和威胁。任何个人、组织不得提供专门用于破坏、避开技术措施的程序、工具等；明知他人从事破坏、避开技术措施等活动的，不得为其提供技术支持或者帮助。"

@[legal_model] structure CircumventionToolFacts where
  providesSpecialCircumventionProgramOrTool : FactStatus
  knowsOthersCircumventing : FactStatus
  providesTechnicalSupportOrHelp : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art39Compliance : LegalModel (CircumventionToolFacts → FactStatus) :=
  ⟨{ source := art39Source
     methods := [.literal]
     conclusion := "任何个人、组织不得提供专门用于破坏、避开技术措施的程序、工具等；明知他人从事破坏、避开技术措施等活动，不得为其提供技术支持或帮助。"
     scopeNote := "只核两类禁止行为；程序工具是否专门用于破坏避开技术措施、是否明知及支持帮助行为由外部认定；国家层面风险防范处置措施不建模。"
     externalFacts := ["是否提供专门用于破坏避开技术措施的程序工具，是否明知他人从事相关活动，是否为其提供技术支持或帮助。"] },
   fun f =>
     f.providesSpecialCircumventionProgramOrTool.not.and
       (f.knowsOthersCircumventing.and f.providesTechnicalSupportOrHelp).not⟩

theorem art39_exact (f : CircumventionToolFacts) :
    art39Compliance.expected f =
      f.providesSpecialCircumventionProgramOrTool.not.and
        (f.knowsOthersCircumventing.and f.providesTechnicalSupportOrHelp).not := rfl

theorem art39_established_iff (f : CircumventionToolFacts) :
    art39Compliance.expected f = .established ↔
      f.providesSpecialCircumventionProgramOrTool = .negated ∧
      (f.knowsOthersCircumventing = .negated ∨ f.providesTechnicalSupportOrHelp = .negated) := by
  rw [art39_exact]
  simp only [FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_negated_iff]

theorem art39_negated_iff (f : CircumventionToolFacts) :
    art39Compliance.expected f = .negated ↔
      f.providesSpecialCircumventionProgramOrTool = .established ∨
      (f.knowsOthersCircumventing = .established ∧ f.providesTechnicalSupportOrHelp = .established) := by
  rw [art39_exact]
  simp only [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_established_iff]

theorem art39_edges :
    art39Compliance.expected ⟨.negated, .negated, .established⟩ = .established ∧
    art39Compliance.expected ⟨.negated, .established, .negated⟩ = .established ∧
    art39Compliance.expected ⟨.established, .negated, .negated⟩ = .negated ∧
    art39Compliance.expected ⟨.negated, .established, .established⟩ = .negated ∧
    art39Compliance.expected ⟨.negated, .undetermined, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive CrossBorderRiskNormClause where
  | art39CircumventionProhibition
  deriving DecidableEq, Repr

@[legal_model] def art39Clause : LegalModel (List CrossBorderRiskNormClause) :=
  art39Compliance.withExpected [.art39CircumventionProhibition]
    "第39条：禁止提供专门破坏避开技术措施的程序工具，禁止明知他人规避而提供技术支持帮助。"
    "对照第39条原文投影；实体判断见 art39Compliance。"

@[legal_model] def art39ClauseMapping : LegalModel.EnumerationMapping art39Clause :=
  art39Clause.mapSingleExplicit "国家采取措施，防范、处置网络数据跨境安全风险和威胁。任何个人、组织不得提供专门用于破坏、避开技术措施的程序、工具等；明知他人从事破坏、避开技术措施等活动的，不得为其提供技术支持或者帮助。" [.art39CircumventionProhibition]

@[norm_projection] def art39Projection : LegalModel.EnumerationProjection art39Clause :=
  { relation := .prohibition
    actor := "任何个人、组织"
    decode := fun text =>
      if text == "不得提供专门用于破坏、避开技术措施的程序、工具等" ||
         text == "明知他人从事破坏、避开技术措施等活动的，不得为其提供技术支持或者帮助" then
        some [.art39CircumventionProhibition]
      else none }

end CnLaw.Semantics.NetworkData.CrossBorderRiskTools
