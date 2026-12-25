import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第十三条：影响国家安全的网络数据处理活动审查

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第十三条。只核数据处理活动影响或可能影响国家安全时
按国家有关规定进行国家安全审查；具体审查程序由外部依据核定。
-/

namespace CnLaw.Semantics.NetworkData.NationalSecurityReview
open CnLaw CnLaw.Organization

@[legal_source] def art13Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 13, "1"⟩
  quotation := "第十三条　网络数据处理者开展网络数据处理活动，影响或者可能影响国家安全的，应当按照国家有关规定进行国家安全审查。"

@[legal_model] structure NationalSecurityReviewFacts where
  affectsOrMayAffectNationalSecurity : FactStatus
  conductsNationalSecurityReview : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art13Compliance : LegalModel (NationalSecurityReviewFacts → FactStatus) :=
  ⟨{ source := art13Source
     methods := [.literal]
     conclusion := "网络数据处理者开展影响或者可能影响国家安全的网络数据处理活动的，应当按照国家有关规定进行国家安全审查。"
     scopeNote := "只核影响或可能影响国家安全触发与开展国家安全审查；影响认定与具体审查程序由外部依据核定。"
     externalFacts := ["网络数据处理活动是否影响或可能影响国家安全，是否按国家有关规定进行国家安全审查。"] },
   fun f =>
     f.affectsOrMayAffectNationalSecurity.not.or f.conductsNationalSecurityReview⟩

theorem art13_exact (f : NationalSecurityReviewFacts) :
    art13Compliance.expected f =
      f.affectsOrMayAffectNationalSecurity.not.or f.conductsNationalSecurityReview := rfl

theorem art13_established_iff (f : NationalSecurityReviewFacts) :
    art13Compliance.expected f = .established ↔
      f.affectsOrMayAffectNationalSecurity = .negated ∨
      f.conductsNationalSecurityReview = .established := by
  rw [art13_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art13_negated_iff (f : NationalSecurityReviewFacts) :
    art13Compliance.expected f = .negated ↔
      f.affectsOrMayAffectNationalSecurity = .established ∧
      f.conductsNationalSecurityReview = .negated := by
  rw [art13_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art13_edges :
    art13Compliance.expected ⟨.negated, .negated⟩ = .established ∧
    art13Compliance.expected ⟨.established, .established⟩ = .established ∧
    art13Compliance.expected ⟨.established, .negated⟩ = .negated ∧
    art13Compliance.expected ⟨.established, .undetermined⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive NationalSecurityReviewNormClause where
  | art13NationalSecurityReview
  deriving DecidableEq, Repr

@[legal_model] def art13Clause : LegalModel (List NationalSecurityReviewNormClause) :=
  art13Compliance.withExpected [.art13NationalSecurityReview]
    "第13条：影响或可能影响国家安全的网络数据处理活动应进行国家安全审查。"
    "对照第13条原文投影；实体判断见 art13Compliance。"

@[legal_model] def art13ClauseMapping : LegalModel.EnumerationMapping art13Clause :=
  art13Clause.mapSingleExplicit "网络数据处理者开展网络数据处理活动，影响或者可能影响国家安全的，应当按照国家有关规定进行国家安全审查。" [.art13NationalSecurityReview]

@[norm_projection] def art13Projection : LegalModel.EnumerationProjection art13Clause :=
  { relation := .procedure
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "应当按照国家有关规定进行国家安全审查" then some [.art13NationalSecurityReview] else none }

end CnLaw.Semantics.NetworkData.NationalSecurityReview
