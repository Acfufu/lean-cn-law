import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第五十九条：从轻、减轻或者不予行政处罚情形

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第五十九条。只核本条明列三类法定情形的资格判断
（条文“等情形的”兜底及其他法定减免事由不在本模型判定范围内），具体从轻、减轻或者不予行政处罚
的种类与幅度依《行政处罚法》另行处理。
-/

namespace CnLaw.Semantics.NetworkData.PenaltyMitigation
open CnLaw CnLaw.Organization

@[legal_source] def art59Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 59, "1"⟩
  quotation := "第五十九条　网络数据处理者存在主动消除或者减轻违法行为危害后果、违法行为轻微并及时改正且没有造成危害后果或者初次违法且危害后果轻微并及时改正等情形的，依照《中华人民共和国行政处罚法》的规定从轻、减轻或者不予行政处罚。"

@[legal_model] structure PenaltyMitigationFacts where
  proactivelyEliminatesOrMitigatesHarm : FactStatus
  minorViolationTimelyCorrectedNoHarm : FactStatus
  firstViolationMinorHarmTimelyCorrected : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art59Eligibility : LegalModel (PenaltyMitigationFacts → FactStatus) :=
  ⟨{ source := art59Source
     methods := [.literal, .systematic]
     conclusion := "网络数据处理者主动消除或减轻危害后果、违法行为轻微并及时改正且无危害后果，或初次违法且危害后果轻微并及时改正的，依照行政处罚法从轻、减轻或者不予行政处罚。"
     scopeNote := "只核本条明列三类法定情形的资格成立；三项均否定时仅表示不落入明列三类情形，不排除条文「等情形的」兜底或其他法定减免事由；从轻、减轻或者不予行政处罚的具体种类与幅度依行政处罚法及相关裁量规则处理。"
     externalFacts := ["是否主动消除或减轻危害后果，是否违法行为轻微及时改正且无危害后果，是否初次违法危害后果轻微且及时改正。"] },
   fun f =>
     f.proactivelyEliminatesOrMitigatesHarm.or
       (f.minorViolationTimelyCorrectedNoHarm.or f.firstViolationMinorHarmTimelyCorrected)⟩

theorem art59_exact (f : PenaltyMitigationFacts) :
    art59Eligibility.expected f =
      f.proactivelyEliminatesOrMitigatesHarm.or
        (f.minorViolationTimelyCorrectedNoHarm.or f.firstViolationMinorHarmTimelyCorrected) := rfl

theorem art59_established_iff (f : PenaltyMitigationFacts) :
    art59Eligibility.expected f = .established ↔
      f.proactivelyEliminatesOrMitigatesHarm = .established ∨
      f.minorViolationTimelyCorrectedNoHarm = .established ∨
      f.firstViolationMinorHarmTimelyCorrected = .established := by
  rw [art59_exact]
  simp only [FactStatus.or_eq_established_iff, or_assoc]

theorem art59_negated_iff (f : PenaltyMitigationFacts) :
    art59Eligibility.expected f = .negated ↔
      f.proactivelyEliminatesOrMitigatesHarm = .negated ∧
      f.minorViolationTimelyCorrectedNoHarm = .negated ∧
      f.firstViolationMinorHarmTimelyCorrected = .negated := by
  rw [art59_exact]
  simp only [FactStatus.or_eq_negated_iff, and_assoc]

theorem art59_edges :
    art59Eligibility.expected ⟨.established, .negated, .negated⟩ = .established ∧
    art59Eligibility.expected ⟨.negated, .established, .negated⟩ = .established ∧
    art59Eligibility.expected ⟨.negated, .negated, .negated⟩ = .negated ∧
    art59Eligibility.expected ⟨.undetermined, .negated, .negated⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive PenaltyMitigationNormClause where
  | art59MitigationEligibility
  deriving DecidableEq, Repr

@[legal_model] def art59Clause : LegalModel (List PenaltyMitigationNormClause) :=
  art59Eligibility.withExpected [.art59MitigationEligibility]
    "第59条：三类法定情形之一成立时，依照行政处罚法从轻、减轻或者不予行政处罚。"
    "对照第59条原文投影；资格判断见 art59Eligibility。"

@[legal_model] def art59ClauseMapping : LegalModel.EnumerationMapping art59Clause :=
  art59Clause.mapSingleExplicit "网络数据处理者存在主动消除或者减轻违法行为危害后果、违法行为轻微并及时改正且没有造成危害后果或者初次违法且危害后果轻微并及时改正等情形的，依照《中华人民共和国行政处罚法》的规定从轻、减轻或者不予行政处罚。" [.art59MitigationEligibility]

@[norm_projection] def art59Projection : LegalModel.EnumerationProjection art59Clause :=
  { relation := .effect
    actor := "网络数据处理者"
    decode := fun text =>
      if text == "依照《中华人民共和国行政处罚法》的规定从轻、减轻或者不予行政处罚" then some [.art59MitigationEligibility] else none }

end CnLaw.Semantics.NetworkData.PenaltyMitigation
