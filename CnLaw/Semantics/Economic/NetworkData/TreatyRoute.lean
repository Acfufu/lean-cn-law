import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第三十六条：国际条约、协定对个人信息出境条件的适用

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第三十六条。只核中国缔结或参加的国际条约、
协定对向境外提供个人信息的条件等有规定时，可以按照其规定执行的条约路线可用要件。
-/

namespace CnLaw.Semantics.NetworkData.TreatyRoute
open CnLaw CnLaw.Organization

@[legal_source] def art36Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 36, "1"⟩
  quotation := "第三十六条　中华人民共和国缔结或者参加的国际条约、协定对向中华人民共和国境外提供个人信息的条件等有规定的，可以按照其规定执行。"

@[legal_model] structure TreatyRouteFacts where
  chinaPartyToTreaty : FactStatus
  treatySetsExportConditions : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art36TreatyRoute : LegalModel (TreatyRouteFacts → FactStatus) :=
  ⟨{ source := art36Source
     methods := [.literal, .systematic]
     conclusion := "中华人民共和国缔结或者参加的国际条约、协定对向境外提供个人信息的条件等有规定的，可以按照其规定执行。"
     scopeNote := "只核条约路线两项可用要件；条约与国内法冲突时的适用选择、条约生效范围与具体条件由外部法律判断。"
     externalFacts := ["中国是否缔结或参加相关国际条约、协定，该条约协定是否对个人信息出境条件等作出规定。"] },
   fun f => f.chinaPartyToTreaty.and f.treatySetsExportConditions⟩

theorem art36_exact (f : TreatyRouteFacts) :
    art36TreatyRoute.expected f =
      f.chinaPartyToTreaty.and f.treatySetsExportConditions := rfl

theorem art36_established_iff (f : TreatyRouteFacts) :
    art36TreatyRoute.expected f = .established ↔
      f.chinaPartyToTreaty = .established ∧ f.treatySetsExportConditions = .established := by
  rw [art36_exact]
  simp only [FactStatus.and_eq_established_iff]

theorem art36_negated_iff (f : TreatyRouteFacts) :
    art36TreatyRoute.expected f = .negated ↔
      f.chinaPartyToTreaty = .negated ∨ f.treatySetsExportConditions = .negated := by
  rw [art36_exact]
  simp only [FactStatus.and_eq_negated_iff]

theorem art36_edges :
    art36TreatyRoute.expected ⟨.established, .established⟩ = .established ∧
    art36TreatyRoute.expected ⟨.negated, .established⟩ = .negated ∧
    art36TreatyRoute.expected ⟨.established, .undetermined⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive TreatyRouteNormClause where
  | art36TreatyRoute
  deriving DecidableEq, Repr

@[legal_model] def art36Clause : LegalModel (List TreatyRouteNormClause) :=
  art36TreatyRoute.withExpected [.art36TreatyRoute]
    "第36条：国际条约协定对个人信息出境条件等有规定时，可按其规定执行。"
    "对照第36条原文投影；可用要件见 art36TreatyRoute。"

@[legal_model] def art36ClauseMapping : LegalModel.EnumerationMapping art36Clause :=
  art36Clause.mapSingleExplicit "中华人民共和国缔结或者参加的国际条约、协定对向中华人民共和国境外提供个人信息的条件等有规定的，可以按照其规定执行。" [.art36TreatyRoute]

@[norm_projection] def art36Projection : LegalModel.EnumerationProjection art36Clause :=
  { relation := .permission
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "可以按照其规定执行" then some [.art36TreatyRoute] else none }

end CnLaw.Semantics.NetworkData.TreatyRoute
