import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第六十三条第一款：核心数据网络数据处理活动特别规则

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第六十三条第一款。只核开展核心数据的网络数据
处理活动按照国家有关规定执行；第二款（自然人因个人或者家庭事务处理个人信息不适用本条例）
与第三款（涉及国家秘密、工作秘密的网络数据处理活动适用保密法等规定）不在本模型范围内；
核心数据认定与具体国家规定由外部依据核定。
-/

namespace CnLaw.Semantics.NetworkData.CoreDataRule
open CnLaw CnLaw.Organization

@[legal_source] def art63Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 63, "1"⟩
  quotation := "第六十三条　开展核心数据的网络数据处理活动，按照国家有关规定执行。"

@[legal_model] structure CoreDataActivityFacts where
  conductsCoreDataActivity : FactStatus
  compliesNationalRules : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art63Compliance : LegalModel (CoreDataActivityFacts → FactStatus) :=
  ⟨{ source := art63Source
     methods := [.literal, .systematic]
     conclusion := "开展核心数据的网络数据处理活动的，按照国家有关规定执行。"
     scopeNote := "只核第六十三条第一款是否开展核心数据处理活动及是否按国家有关规定执行；第二款自然人因个人或者家庭事务处理个人信息不适用本条例，以及第三款涉及国家秘密、工作秘密的网络数据处理活动适用保密法等规定，均不在本模型范围内；核心数据认定与具体国家规定由外部依据核定。"
     externalFacts := ["是否开展核心数据的网络数据处理活动，是否按照国家有关规定执行。"] },
   fun f => f.conductsCoreDataActivity.not.or f.compliesNationalRules⟩

theorem art63_exact (f : CoreDataActivityFacts) :
    art63Compliance.expected f =
      f.conductsCoreDataActivity.not.or f.compliesNationalRules := rfl

theorem art63_established_iff (f : CoreDataActivityFacts) :
    art63Compliance.expected f = .established ↔
      f.conductsCoreDataActivity = .negated ∨ f.compliesNationalRules = .established := by
  rw [art63_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art63_negated_iff (f : CoreDataActivityFacts) :
    art63Compliance.expected f = .negated ↔
      f.conductsCoreDataActivity = .established ∧ f.compliesNationalRules = .negated := by
  rw [art63_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art63_edges :
    art63Compliance.expected ⟨.negated, .negated⟩ = .established ∧
    art63Compliance.expected ⟨.established, .established⟩ = .established ∧
    art63Compliance.expected ⟨.established, .negated⟩ = .negated ∧
    art63Compliance.expected ⟨.established, .undetermined⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive CoreDataNormClause where
  | art63CoreDataRule
  deriving DecidableEq, Repr

@[legal_model] def art63Clause : LegalModel (List CoreDataNormClause) :=
  art63Compliance.withExpected [.art63CoreDataRule]
    "第63条第1款：开展核心数据处理活动按国家有关规定执行。"
    "对照第63条第1款原文投影；实体判断见 art63Compliance。"

@[legal_model] def art63ClauseMapping : LegalModel.EnumerationMapping art63Clause :=
  art63Clause.mapSingleExplicit "开展核心数据的网络数据处理活动，按照国家有关规定执行。" [.art63CoreDataRule]

@[norm_projection] def art63Projection : LegalModel.EnumerationProjection art63Clause :=
  { relation := .duty
    actor := "开展核心数据网络数据处理活动的处理者"
    decode := fun text =>
      if text == "按照国家有关规定执行" then some [.art63CoreDataRule] else none }

end CnLaw.Semantics.NetworkData.CoreDataRule
