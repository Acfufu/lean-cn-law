import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第十六条第二款：未经委托方同意的数据活动与关联分析禁止

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第十六条第二款。只核前款所涉网络数据处理者
未经委托方同意访问、获取、留存、使用、泄露或向他人提供网络数据，以及对网络数据进行
关联分析的禁止；其中关联分析禁止（`conductsAssociationAnalysis`）按独立禁止建模，不因取得委托方同意（`commissioningPartyConsent`）而豁免（与 `art16p2_established_iff` 及 `art16p2_edges` 一致）；委托方同意真实性与具体行为认定由外部事实核定。
-/

namespace CnLaw.Semantics.NetworkData.CriticalServiceDataUse
open CnLaw CnLaw.Organization

@[legal_source] def art16p2Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 16, "2"⟩
  quotation := "前款规定的网络数据处理者未经委托方同意，不得访问、获取、留存、使用、泄露或者向他人提供网络数据，不得对网络数据进行关联分析。"

@[legal_model] structure CommissionedDataUseFacts where
  coveredProcessor : FactStatus
  commissioningPartyConsent : FactStatus
  performsCoveredDataAct : FactStatus
  conductsAssociationAnalysis : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art16p2Violation (f : CommissionedDataUseFacts) : FactStatus :=
  (f.commissioningPartyConsent.not.and f.performsCoveredDataAct).or
    f.conductsAssociationAnalysis

@[legal_model] def art16p2Compliance : LegalModel (CommissionedDataUseFacts → FactStatus) :=
  ⟨{ source := art16p2Source
     methods := [.literal, .systematic]
     conclusion := "前款所涉网络数据处理者未经委托方同意，不得访问、获取、留存、使用、泄露或向他人提供网络数据，并不得对网络数据进行关联分析。"
     scopeNote := "只核未经同意实施数据活动与关联分析两类禁止；本模型将关联分析禁止（conductsAssociationAnalysis）作为独立禁止建模，不因取得委托方同意（commissioningPartyConsent）而豁免（与 art16p2_established_iff 及 art16p2_edges 一致）；具体行为、同意真实有效性及数据范围由外部事实核定。"
     externalFacts := ["是否属于前款所涉处理者，是否取得委托方同意，是否实施访问获取留存使用泄露或提供行为，是否进行关联分析。"] },
   fun f => f.coveredProcessor.not.or (art16p2Violation f).not⟩

theorem art16p2Violation_exact (f : CommissionedDataUseFacts) :
    art16p2Violation f =
      (f.commissioningPartyConsent.not.and f.performsCoveredDataAct).or
        f.conductsAssociationAnalysis := rfl

theorem art16p2_exact (f : CommissionedDataUseFacts) :
    art16p2Compliance.expected f =
      f.coveredProcessor.not.or (art16p2Violation f).not := rfl

theorem art16p2_established_iff (f : CommissionedDataUseFacts) :
    art16p2Compliance.expected f = .established ↔
      f.coveredProcessor = .negated ∨
      (f.commissioningPartyConsent = .established ∨ f.performsCoveredDataAct = .negated) ∧
      f.conductsAssociationAnalysis = .negated := by
  rw [art16p2_exact, art16p2Violation_exact]
  simp only [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.not_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_negated_iff]

theorem art16p2_negated_iff (f : CommissionedDataUseFacts) :
    art16p2Compliance.expected f = .negated ↔
      f.coveredProcessor = .established ∧
      ((f.commissioningPartyConsent = .negated ∧ f.performsCoveredDataAct = .established) ∨
       f.conductsAssociationAnalysis = .established) := by
  rw [art16p2_exact, art16p2Violation_exact]
  simp only [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_established_iff]

theorem art16p2_edges :
    art16p2Compliance.expected ⟨.negated, .negated, .established, .established⟩ = .established ∧
    art16p2Compliance.expected ⟨.established, .established, .established, .negated⟩ = .established ∧
    art16p2Compliance.expected ⟨.established, .negated, .established, .negated⟩ = .negated ∧
    art16p2Compliance.expected ⟨.established, .established, .established, .established⟩ = .negated ∧
    art16p2Compliance.expected ⟨.established, .undetermined, .established, .negated⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive CommissionedDataUseNormClause where
  | art16p2DataUseProhibition
  deriving DecidableEq, Repr

@[legal_model] def art16p2Clause : LegalModel (List CommissionedDataUseNormClause) :=
  art16p2Compliance.withExpected [.art16p2DataUseProhibition]
    "第16条第2款：前款处理者未经委托方同意不得访问获取留存使用泄露或提供数据，不得关联分析。"
    "对照第16条第2款原文投影；实体判断见 art16p2Compliance。"

@[legal_model] def art16p2ClauseMapping : LegalModel.EnumerationMapping art16p2Clause :=
  art16p2Clause.mapSingleExplicit "前款规定的网络数据处理者未经委托方同意，不得访问、获取、留存、使用、泄露或者向他人提供网络数据，不得对网络数据进行关联分析。" [.art16p2DataUseProhibition]

@[norm_projection] def art16p2Projection : LegalModel.EnumerationProjection art16p2Clause :=
  { relation := .prohibition
    actor := "前款规定的网络数据处理者"
    decode := fun text =>
      if text == "不得访问、获取、留存、使用、泄露或者向他人提供网络数据" ||
         text == "不得对网络数据进行关联分析" then
        some [.art16p2DataUseProhibition]
      else none }

end CnLaw.Semantics.NetworkData.CriticalServiceDataUse
