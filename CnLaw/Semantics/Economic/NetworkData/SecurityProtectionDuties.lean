import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第九条：网络数据安全防护、管理制度与技术措施

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第九条。只核网络数据处理者在本条列明的安全防护、
管理制度、技术及其他必要措施、保护数据、安全事件处置与犯罪防范等义务；具体等级保护与
技术标准由外部依据核定。
-/

namespace CnLaw.Semantics.NetworkData.SecurityProtectionDuties
open CnLaw CnLaw.Organization

@[legal_source] def art9Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 9, "1"⟩
  quotation := "第九条　网络数据处理者应当依照法律、行政法规的规定和国家标准的强制性要求，在网络安全等级保护的基础上，加强网络数据安全防护，建立健全网络数据安全管理制度，采取加密、备份、访问控制、安全认证等技术措施和其他必要措施，保护网络数据免遭篡改、破坏、泄露或者非法获取、非法利用，处置网络数据安全事件，防范针对和利用网络数据实施的违法犯罪活动，并对所处理网络数据的安全承担主体责任。"

@[legal_model] structure SecurityProtectionFacts where
  strengthensProtectionOnMLPSBasis : FactStatus
  establishesSecurityManagementSystem : FactStatus
  adoptsTechnicalAndOtherMeasures : FactStatus
  protectsAgainstAlterationDestructionDisclosureIllegalUse : FactStatus
  handlesSecurityIncidents : FactStatus
  preventsCrimeAgainstAndUsingData : FactStatus
  bearsPrimaryResponsibilityForSecurity : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art9Compliance : LegalModel (SecurityProtectionFacts → FactStatus) :=
  ⟨{ source := art9Source
     methods := [.literal]
     conclusion := "网络数据处理者应在网络安全等级保护基础上加强防护，建立健全数据安全管理制度，采取加密备份访问控制认证等技术及其他必要措施，保护数据免遭篡改破坏泄露非法获取利用，处置安全事件、防范相关违法犯罪活动，并对所处理网络数据安全承担主体责任。"
     scopeNote := "只核七项列明安全保护义务；等级保护具体等级、国家强制标准、技术措施充分性及事件处置效果由外部依据核定。"
     externalFacts := ["是否在等级保护基础上加强防护，是否建立健全管理制度，是否采取技术及其他必要措施，是否保护数据免遭法定风险，是否处置安全事件，是否防范相关违法犯罪活动，是否承担数据安全主体责任。"] },
   fun f =>
     f.strengthensProtectionOnMLPSBasis.and
       (f.establishesSecurityManagementSystem.and
         (f.adoptsTechnicalAndOtherMeasures.and
           (f.protectsAgainstAlterationDestructionDisclosureIllegalUse.and
             (f.handlesSecurityIncidents.and
               (f.preventsCrimeAgainstAndUsingData.and f.bearsPrimaryResponsibilityForSecurity)))))⟩

theorem art9_exact (f : SecurityProtectionFacts) :
    art9Compliance.expected f =
      f.strengthensProtectionOnMLPSBasis.and
        (f.establishesSecurityManagementSystem.and
          (f.adoptsTechnicalAndOtherMeasures.and
            (f.protectsAgainstAlterationDestructionDisclosureIllegalUse.and
              (f.handlesSecurityIncidents.and
                (f.preventsCrimeAgainstAndUsingData.and f.bearsPrimaryResponsibilityForSecurity))))) := rfl

theorem art9_established_iff (f : SecurityProtectionFacts) :
    art9Compliance.expected f = .established ↔
      f.strengthensProtectionOnMLPSBasis = .established ∧
      f.establishesSecurityManagementSystem = .established ∧
      f.adoptsTechnicalAndOtherMeasures = .established ∧
      f.protectsAgainstAlterationDestructionDisclosureIllegalUse = .established ∧
      f.handlesSecurityIncidents = .established ∧
      f.preventsCrimeAgainstAndUsingData = .established ∧
      f.bearsPrimaryResponsibilityForSecurity = .established := by
  rw [art9_exact]
  simp only [FactStatus.and_eq_established_iff, and_assoc]

theorem art9_negated_iff (f : SecurityProtectionFacts) :
    art9Compliance.expected f = .negated ↔
      f.strengthensProtectionOnMLPSBasis = .negated ∨
      f.establishesSecurityManagementSystem = .negated ∨
      f.adoptsTechnicalAndOtherMeasures = .negated ∨
      f.protectsAgainstAlterationDestructionDisclosureIllegalUse = .negated ∨
      f.handlesSecurityIncidents = .negated ∨
      f.preventsCrimeAgainstAndUsingData = .negated ∨
      f.bearsPrimaryResponsibilityForSecurity = .negated := by
  rw [art9_exact]
  simp only [FactStatus.and_eq_negated_iff, or_assoc]

theorem art9_edges :
    art9Compliance.expected ⟨.established, .established, .established, .established, .established, .established, .established⟩ = .established ∧
    art9Compliance.expected ⟨.established, .established, .established, .established, .negated, .established, .established⟩ = .negated ∧
    art9Compliance.expected ⟨.undetermined, .established, .established, .established, .established, .established, .established⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive SecurityProtectionNormClause where
  | art9SecurityProtection
  deriving DecidableEq, Repr

@[legal_model] def art9Clause : LegalModel (List SecurityProtectionNormClause) :=
  art9Compliance.withExpected [.art9SecurityProtection]
    "第9条：网络数据处理者应履行七项列明网络数据安全保护义务。"
    "对照第9条原文投影；实体判断见 art9Compliance。"

@[legal_model] def art9ClauseMapping : LegalModel.EnumerationMapping art9Clause :=
  art9Clause.mapSingleExplicit "网络数据处理者应当依照法律、行政法规的规定和国家标准的强制性要求，在网络安全等级保护的基础上，加强网络数据安全防护，建立健全网络数据安全管理制度，采取加密、备份、访问控制、安全认证等技术措施和其他必要措施，保护网络数据免遭篡改、破坏、泄露或者非法获取、非法利用，处置网络数据安全事件，防范针对和利用网络数据实施的违法犯罪活动，并对所处理网络数据的安全承担主体责任。" [.art9SecurityProtection]

@[norm_projection] def art9Projection : LegalModel.EnumerationProjection art9Clause :=
  { relation := .duty
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "在网络安全等级保护的基础上，加强网络数据安全防护，建立健全网络数据安全管理制度，采取加密、备份、访问控制、安全认证等技术措施和其他必要措施" ||
         text == "保护网络数据免遭篡改、破坏、泄露或者非法获取、非法利用，处置网络数据安全事件，防范针对和利用网络数据实施的违法犯罪活动，并对所处理网络数据的安全承担主体责任" then
        some [.art9SecurityProtection]
      else none }

end CnLaw.Semantics.NetworkData.SecurityProtectionDuties
