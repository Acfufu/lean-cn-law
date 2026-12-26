import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第二十一条第一款：个人信息处理规则的展示与必备内容

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第二十一条第一款。只核通过制定个人信息处理规则
方式告知时，规则的集中展示、可访问性、内容清晰性与四项必备内容；第二款清单列明与
未成年人专门规则另行核验。
-/

namespace CnLaw.Semantics.NetworkData.PrivacyRulesDisclosure
open CnLaw CnLaw.Organization

@[legal_source] def art21p1Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 21, "1"⟩
  quotation := "网络数据处理者在处理个人信息前，通过制定个人信息处理规则的方式依法向个人告知的，个人信息处理规则应当集中公开展示、易于访问并置于醒目位置，内容明确具体、清晰易懂，包括但不限于下列内容：\n（一）网络数据处理者的名称或者姓名和联系方式；\n（二）处理个人信息的目的、方式、种类，处理敏感个人信息的必要性以及对个人权益的影响；\n（三）个人信息保存期限和到期后的处理方式，保存期限难以确定的，应当明确保存期限的确定方法；\n（四）个人查阅、复制、转移、更正、补充、删除、限制处理个人信息以及注销账号、撤回同意的方法和途径等。"

@[legal_model] structure PrivacyRulesFacts where
  usesProcessingRulesNotification : FactStatus
  centrallyDisplayedAccessibleProminent : FactStatus
  contentClearSpecificUnderstandable : FactStatus
  includesIdentityAndContact : FactStatus
  includesPurposeMethodTypeSensitiveImpact : FactStatus
  includesRetentionAndPostExpiry : FactStatus
  includesRightsMethodsAndChannels : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art21p1Compliance : LegalModel (PrivacyRulesFacts → FactStatus) :=
  ⟨{ source := art21p1Source
     methods := [.literal]
     conclusion := "通过制定个人信息处理规则方式告知的，规则应集中公开展示、易于访问并置于醒目位置，内容明确具体、清晰易懂，并包括处理者名称联系方式、处理目的方式种类及敏感信息必要性与影响、保存期限及到期处理方式、个人行权方法与途径等四项内容。"
     scopeNote := "只核第一款规则展示、清晰性与四项必备内容；第二款提供清单与未成年人专门规则另行核验；具体内容真实性与充分性由外部事实核定。"
     externalFacts := ["是否通过处理规则方式告知，规则是否集中公开展示易于访问置于醒目位置，内容是否明确具体清晰易懂，是否载明四项法定内容。"] },
   fun f =>
     f.usesProcessingRulesNotification.not.or
       (f.centrallyDisplayedAccessibleProminent.and
         (f.contentClearSpecificUnderstandable.and
           (f.includesIdentityAndContact.and
             (f.includesPurposeMethodTypeSensitiveImpact.and
               (f.includesRetentionAndPostExpiry.and f.includesRightsMethodsAndChannels)))))⟩

theorem art21p1_exact (f : PrivacyRulesFacts) :
    art21p1Compliance.expected f =
      f.usesProcessingRulesNotification.not.or
        (f.centrallyDisplayedAccessibleProminent.and
          (f.contentClearSpecificUnderstandable.and
            (f.includesIdentityAndContact.and
              (f.includesPurposeMethodTypeSensitiveImpact.and
                (f.includesRetentionAndPostExpiry.and f.includesRightsMethodsAndChannels))))) := rfl

theorem art21p1_established_iff (f : PrivacyRulesFacts) :
    art21p1Compliance.expected f = .established ↔
      f.usesProcessingRulesNotification = .negated ∨
      (f.centrallyDisplayedAccessibleProminent = .established ∧
       f.contentClearSpecificUnderstandable = .established ∧
       f.includesIdentityAndContact = .established ∧
       f.includesPurposeMethodTypeSensitiveImpact = .established ∧
       f.includesRetentionAndPostExpiry = .established ∧
       f.includesRightsMethodsAndChannels = .established) := by
  rw [art21p1_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_established_iff, and_assoc]

theorem art21p1_negated_iff (f : PrivacyRulesFacts) :
    art21p1Compliance.expected f = .negated ↔
      f.usesProcessingRulesNotification = .established ∧
      (f.centrallyDisplayedAccessibleProminent = .negated ∨
       f.contentClearSpecificUnderstandable = .negated ∨
       f.includesIdentityAndContact = .negated ∨
       f.includesPurposeMethodTypeSensitiveImpact = .negated ∨
       f.includesRetentionAndPostExpiry = .negated ∨
       f.includesRightsMethodsAndChannels = .negated) := by
  rw [art21p1_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

theorem art21p1_edges :
    art21p1Compliance.expected ⟨.negated, .negated, .negated, .negated, .negated, .negated, .negated⟩ = .established ∧
    art21p1Compliance.expected ⟨.established, .established, .established, .established, .established, .established, .established⟩ = .established ∧
    art21p1Compliance.expected ⟨.established, .established, .established, .negated, .established, .established, .established⟩ = .negated ∧
    art21p1Compliance.expected ⟨.established, .undetermined, .established, .established, .established, .established, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive PrivacyRulesNormClause where
  | art21p1RulesDisclosure
  deriving DecidableEq, Repr

@[legal_model] def art21p1Clause : LegalModel (List PrivacyRulesNormClause) :=
  art21p1Compliance.withExpected [.art21p1RulesDisclosure]
    "第21条第1款：个人信息处理规则应集中公开展示、易于访问、醒目清晰并载明四项法定内容。"
    "对照第21条第1款原文投影；实体判断见 art21p1Compliance。"

@[legal_model] def art21p1ClauseMapping : LegalModel.EnumerationMapping art21p1Clause :=
  art21p1Clause.mapSingleExplicit "网络数据处理者在处理个人信息前，通过制定个人信息处理规则的方式依法向个人告知的，个人信息处理规则应当集中公开展示、易于访问并置于醒目位置，内容明确具体、清晰易懂，包括但不限于下列内容：\n（一）网络数据处理者的名称或者姓名和联系方式；\n（二）处理个人信息的目的、方式、种类，处理敏感个人信息的必要性以及对个人权益的影响；\n（三）个人信息保存期限和到期后的处理方式，保存期限难以确定的，应当明确保存期限的确定方法；\n（四）个人查阅、复制、转移、更正、补充、删除、限制处理个人信息以及注销账号、撤回同意的方法和途径等。" [.art21p1RulesDisclosure]

@[norm_projection] def art21p1Projection : LegalModel.EnumerationProjection art21p1Clause :=
  { relation := .duty
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "个人信息处理规则应当集中公开展示、易于访问并置于醒目位置，内容明确具体、清晰易懂，包括但不限于下列内容" then
        some [.art21p1RulesDisclosure]
      else none }

end CnLaw.Semantics.NetworkData.PrivacyRulesDisclosure
