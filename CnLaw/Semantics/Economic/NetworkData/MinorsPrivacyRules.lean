import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第二十一条第二款：清单列明与未成年人专门处理规则

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第二十一条第二款（共两句）：第一句清单列明义务及
第二句不满十四周岁未成年人专门个人信息处理规则义务。
-/

namespace CnLaw.Semantics.NetworkData.MinorsPrivacyRules
open CnLaw CnLaw.Organization

@[legal_source] def art21p2Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 21, "2"⟩
  quotation := "网络数据处理者按照前款规定向个人告知收集和向其他网络数据处理者提供个人信息的目的、方式、种类以及网络数据接收方信息的，应当以清单等形式予以列明。网络数据处理者处理不满十四周岁未成年人个人信息的，还应当制定专门的个人信息处理规则。"

@[legal_model] structure CollectionProvisionChecklistFacts where
  informsPurposeMethodTypeAndRecipient : FactStatus
  listsInChecklistForm : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art21p2ChecklistCompliance :
    LegalModel (CollectionProvisionChecklistFacts → FactStatus) :=
  ⟨{ source := art21p2Source
     methods := [.literal]
     conclusion := "按照第二十一条第一款向个人告知收集和向其他网络数据处理者提供个人信息的目的、方式、种类及接收方信息的，应以清单等形式予以列明。"
     scopeNote := "只核告知内容与清单形式要件；告知内容的真实性与充分性、清单具体样式由外部依据核定。"
     externalFacts := ["是否告知收集和对外提供个人信息的目的方式种类及接收方信息，是否以清单等形式列明。"] },
   fun f =>
     f.informsPurposeMethodTypeAndRecipient.not.or f.listsInChecklistForm⟩

theorem art21p2_exact (f : CollectionProvisionChecklistFacts) :
    art21p2ChecklistCompliance.expected f =
      f.informsPurposeMethodTypeAndRecipient.not.or f.listsInChecklistForm := rfl

theorem art21p2_established_iff (f : CollectionProvisionChecklistFacts) :
    art21p2ChecklistCompliance.expected f = .established ↔
      f.informsPurposeMethodTypeAndRecipient = .negated ∨
      f.listsInChecklistForm = .established := by
  rw [art21p2_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art21p2_negated_iff (f : CollectionProvisionChecklistFacts) :
    art21p2ChecklistCompliance.expected f = .negated ↔
      f.informsPurposeMethodTypeAndRecipient = .established ∧
      f.listsInChecklistForm = .negated := by
  rw [art21p2_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art21p2_edges :
    art21p2ChecklistCompliance.expected ⟨.negated, .negated⟩ = .established ∧
    art21p2ChecklistCompliance.expected ⟨.established, .established⟩ = .established ∧
    art21p2ChecklistCompliance.expected ⟨.established, .negated⟩ = .negated ∧
    art21p2ChecklistCompliance.expected ⟨.established, .undetermined⟩ = .undetermined := by
  decide

@[legal_model] structure MinorsSpecialRulesFacts where
  processesUnder14PersonalInfo : FactStatus
  formulatesSpecialRules : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art21p3MinorsCompliance :
    LegalModel (MinorsSpecialRulesFacts → FactStatus) :=
  ⟨{ source := art21p2Source
     methods := [.literal]
     conclusion := "网络数据处理者处理不满十四周岁未成年人个人信息的，应制定专门的个人信息处理规则。"
     scopeNote := "只核处理不满十四周岁未成年人个人信息与制定专门规则两项要件；监护人同意等义务另依第二十二条等核验。"
     externalFacts := ["是否处理不满十四周岁未成年人个人信息，是否制定专门的个人信息处理规则。"] },
   fun f =>
     f.processesUnder14PersonalInfo.not.or f.formulatesSpecialRules⟩

theorem art21p3_exact (f : MinorsSpecialRulesFacts) :
    art21p3MinorsCompliance.expected f =
      f.processesUnder14PersonalInfo.not.or f.formulatesSpecialRules := rfl

theorem art21p3_established_iff (f : MinorsSpecialRulesFacts) :
    art21p3MinorsCompliance.expected f = .established ↔
      f.processesUnder14PersonalInfo = .negated ∨ f.formulatesSpecialRules = .established := by
  rw [art21p3_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art21p3_negated_iff (f : MinorsSpecialRulesFacts) :
    art21p3MinorsCompliance.expected f = .negated ↔
      f.processesUnder14PersonalInfo = .established ∧ f.formulatesSpecialRules = .negated := by
  rw [art21p3_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art21p3_edges :
    art21p3MinorsCompliance.expected ⟨.negated, .negated⟩ = .established ∧
    art21p3MinorsCompliance.expected ⟨.established, .established⟩ = .established ∧
    art21p3MinorsCompliance.expected ⟨.established, .negated⟩ = .negated ∧
    art21p3MinorsCompliance.expected ⟨.established, .undetermined⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive MinorsPrivacyNormClause where
  | art21p2Checklist
  | art21p3MinorsRules
  deriving DecidableEq, Repr

@[legal_model] def art21p23Clause : LegalModel (List MinorsPrivacyNormClause) :=
  art21p2ChecklistCompliance.withExpected [.art21p2Checklist, .art21p3MinorsRules]
    "第21条第2款：收集对外提供信息以清单列明；处理不满14周岁未成年人信息应制定专门规则。"
    "对照第21条第2款两句原文投影；实体判断见 art21p2ChecklistCompliance 与 art21p3MinorsCompliance。"

@[legal_model] def art21p23ClauseMapping : LegalModel.EnumerationMapping art21p23Clause :=
  art21p23Clause.mapSingleExplicit "网络数据处理者按照前款规定向个人告知收集和向其他网络数据处理者提供个人信息的目的、方式、种类以及网络数据接收方信息的，应当以清单等形式予以列明。网络数据处理者处理不满十四周岁未成年人个人信息的，还应当制定专门的个人信息处理规则。" [.art21p2Checklist, .art21p3MinorsRules]

@[norm_projection] def art21p23Projection : LegalModel.EnumerationProjection art21p23Clause :=
  { relation := .duty
    paragraphRelations := [.duty, .duty]
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "应当以清单等形式予以列明" then some [.art21p2Checklist]
      else if text == "还应当制定专门的个人信息处理规则" then some [.art21p3MinorsRules]
      else none }

end CnLaw.Semantics.NetworkData.MinorsPrivacyRules
