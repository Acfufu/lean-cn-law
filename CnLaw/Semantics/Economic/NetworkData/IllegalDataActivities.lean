import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》第八条第一款：禁止非法网络数据处理活动

《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，
已入库 `network_data_security_regulation`）第八条第一款。仅核第一款明列的三类禁止行为
（三项均未发生仅表示不落入明列三类，不排除条文“等非法网络数据处理活动”兜底情形）；
第二款关于禁止提供专门程序工具及明知而提供技术支持、广告推广、支付结算等帮助的规定不在本模型范围内。
-/

namespace CnLaw.Semantics.NetworkData.IllegalDataActivities
open CnLaw CnLaw.Organization

@[legal_source] def art8Source : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24", ArticleId.ordinary 8, "1"⟩
  quotation := "第八条　任何个人、组织不得利用网络数据从事非法活动，不得从事窃取或者以其他非法方式获取网络数据、非法出售或者非法向他人提供网络数据等非法网络数据处理活动。"

@[legal_model] structure IllegalDataActivityFacts where
  usesNetworkDataForIllegalActivity : FactStatus
  stealsOrIllegallyObtainsData : FactStatus
  illegallySellsOrProvidesData : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art8Compliance : LegalModel (IllegalDataActivityFacts → FactStatus) :=
  ⟨{ source := art8Source
     methods := [.literal]
     conclusion := "任何个人、组织不得利用网络数据从事非法活动，不得窃取或以其他非法方式获取网络数据，不得非法出售或非法向他人提供网络数据。"
     scopeNote := "只核第八条第一款明列的三类禁止行为，三项均未发生仅表示不落入明列三类，不排除条文「等非法网络数据处理活动」兜底情形；第二款禁止提供专门程序工具及技术支持、帮助等规定不在本模型范围内；活动非法性、窃取或其他非法方式及出售提供非法性由外部依据核定。"
     externalFacts := ["是否利用网络数据从事非法活动，是否窃取或以其他非法方式获取数据，是否非法出售或非法向他人提供数据。"] },
   fun f =>
     f.usesNetworkDataForIllegalActivity.not.and
       (f.stealsOrIllegallyObtainsData.not.and f.illegallySellsOrProvidesData.not)⟩

theorem art8_exact (f : IllegalDataActivityFacts) :
    art8Compliance.expected f =
      f.usesNetworkDataForIllegalActivity.not.and
        (f.stealsOrIllegallyObtainsData.not.and f.illegallySellsOrProvidesData.not) := rfl

theorem art8_established_iff (f : IllegalDataActivityFacts) :
    art8Compliance.expected f = .established ↔
      f.usesNetworkDataForIllegalActivity = .negated ∧
      f.stealsOrIllegallyObtainsData = .negated ∧
      f.illegallySellsOrProvidesData = .negated := by
  rw [art8_exact]
  simp only [FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff, and_assoc]

theorem art8_negated_iff (f : IllegalDataActivityFacts) :
    art8Compliance.expected f = .negated ↔
      f.usesNetworkDataForIllegalActivity = .established ∨
      f.stealsOrIllegallyObtainsData = .established ∨
      f.illegallySellsOrProvidesData = .established := by
  rw [art8_exact]
  simp only [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, or_assoc]

theorem art8_edges :
    art8Compliance.expected ⟨.negated, .negated, .negated⟩ = .established ∧
    art8Compliance.expected ⟨.established, .negated, .negated⟩ = .negated ∧
    art8Compliance.expected ⟨.negated, .established, .negated⟩ = .negated ∧
    art8Compliance.expected ⟨.undetermined, .negated, .negated⟩ = .undetermined := by
  decide

@[legal_model, legal_non_action] inductive IllegalDataNormClause where
  | art8IllegalDataProhibition
  deriving DecidableEq, Repr

@[legal_model] def art8Clause : LegalModel (List IllegalDataNormClause) :=
  art8Compliance.withExpected [.art8IllegalDataProhibition]
    "第8条第1款：禁止利用网络数据从事非法活动、非法获取、非法出售提供数据。"
    "对照第8条第1款原文投影；实体判断见 art8Compliance。"

@[legal_model] def art8ClauseMapping : LegalModel.EnumerationMapping art8Clause :=
  art8Clause.mapSingleExplicit "任何个人、组织不得利用网络数据从事非法活动，不得从事窃取或者以其他非法方式获取网络数据、非法出售或者非法向他人提供网络数据等非法网络数据处理活动。" [.art8IllegalDataProhibition]

@[norm_projection] def art8Projection : LegalModel.EnumerationProjection art8Clause :=
  { relation := .prohibition
    actor := "任何个人、组织"
    decode := fun text =>
      if text == "不得利用网络数据从事非法活动" ||
         text == "不得从事窃取或者以其他非法方式获取网络数据、非法出售或者非法向他人提供网络数据等非法网络数据处理活动" then
        some [.art8IllegalDataProhibition]
      else none }

end CnLaw.Semantics.NetworkData.IllegalDataActivities
