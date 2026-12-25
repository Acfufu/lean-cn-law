import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence

/-!
# 成员资格终止后的合同与内部结算

[《中华人民共和国农民专业合作社法》第27条、第28条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_dcc36bd37f5d461d9a6b92618059b212.html)
2017-12-27 修订，2018-07-01 施行。固定全文以修订日标识版本。
第25、26条的年度节点沿用普通合作社模型。须独立查明退社或除名，
不得从申请推出终止，另核第51条办理限制。第62条联合社退社不在本路径内。
-/

namespace CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement
open CnLaw CnLaw.Organization CnLaw.Semantics.Cooperative.MembershipExit
open CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence

/-- 规范中的条件、例外和财务项目，按各款分别组合。 -/
@[legal_model, legal_non_action] inductive ExitElement where
  | priorContract | performanceRule | charterException | agreementException
  | accountScope | contribution | reserve | priorSurplus | article44
  | memberScope | loss | debt
  deriving DecidableEq, Repr

@[legal_model] def contractTerms : LegalModel (List ExitElement) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_021", "2017-12-27"⟩ (.ordinary 27) "1"
    "成员在其资格终止前与农民专业合作社已订立的合同，应当继续履行；章程另有规定或者与本社另有约定的除外。").literalModel
    "终止前与本社已订合同原则上继续履行，适用的章程另规或与本社的另约均足以排除默认义务。"
    "限资格已终止。抽取的成员一侧不决定本社免责，排除默认义务不推出合同消灭。"
    [.priorContract, .performanceRule, .charterException, .agreementException]

@[legal_model] def contractMap : LegalModel.EnumerationMapping contractTerms :=
  contractTerms.mapAtoms [
    ("成员在其资格终止前与农民专业合作社已订立的合同，", .priorContract),
    ("应当继续履行；", .performanceRule),
    ("章程另有规定", .charterException),
    ("或者与本社另有约定的除外。", .agreementException)]

/-- 抽取将宾语后置。先核行为，再用原文定位合同和两种例外。主体、条件和例外由适配器另核。 -/
@[norm_projection] def contractProjection : LegalModel.EnumerationProjection contractTerms :=
  contractMap.statement .duty "成员"
    (decode := fun text => do
      guard (text == "继续履行合同")
      contractMap.decodeChain ["成员在其资格终止前与农民专业合作社已订立的合同，",
        "应当继续履行；", "章程另有规定"] contractTerms.quotation)
    (prerequisites := ["成员资格终止前与农民专业合作社已订立合同"])
    (exceptions := ["章程另有规定或者与本社另有约定"])
    (variants := [(fun s => s.replace "继续" "停止", none)])
    (wrongActors := ["农民专业合作社"])

@[legal_model] def refundTerms : LegalModel (List ExitElement) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_021", "2017-12-27"⟩ (.ordinary 28) "1"
    "成员资格终止的，农民专业合作社应当按照章程规定的方式和期限，退还记载在该成员账户内的出资额和公积金份额；对成员资格终止前的可分配盈余，依照本法第四十四条的规定向其返还。").literalModel
    "资格终止后合作社依章程方式和期限退还成员账户内出资额及公积金份额，终止前可分配盈余依第44条返还该成员。"
    "分项查明同一成员账户及盈余归属和期间，不推算第44条分配额、转出资或实际到期。"
    [.accountScope, .contribution, .reserve, .priorSurplus, .article44]

@[legal_model] def refundMap : LegalModel.EnumerationMapping refundTerms :=
  refundTerms.mapAtoms [
    ("成员资格终止的，农民专业合作社应当按照章程规定的方式和期限，退还记载在该成员账户内的", .accountScope),
    ("出资额", .contribution), ("和公积金份额；", .reserve),
    ("对成员资格终止前的可分配盈余，", .priorSurplus),
    ("依照本法第四十四条的规定向其返还。", .article44)]

@[norm_projection] def refundProjection : LegalModel.EnumerationProjection refundTerms :=
  refundMap.statement .duty "农民专业合作社"
    (decode := fun text => refundMap.decodeChain
      ["成员资格终止的，农民专业合作社应当按照章程规定的方式和期限，退还记载在该成员账户内的",
       "出资额", "和公积金份额；", "对成员资格终止前的可分配盈余，"]
      ("成员资格终止的，农民专业合作社应当" ++ text ++ "。"))
    (prerequisites := ["成员资格终止"])
    (variants := [(fun s => s.replace "第四十四条" "第四十三条", none),
      (fun s => s.replace "终止前" "终止后", none), (fun s => s.replace "和公积金份额" "", none)])
    (wrongActors := ["资格终止的成员"])

@[legal_model] def burdenTerms : LegalModel (List ExitElement) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_021", "2017-12-27"⟩ (.ordinary 28) "2"
    "资格终止的成员应当按照章程规定分摊资格终止前本社的亏损及债务。").literalModel
    "资格终止的成员按章程分摊终止前本社亏损和债务。"
    "分别核对归属和期间。只判内部负担范围，不判抵销或向债权人清偿。"
    [.memberScope, .loss, .debt]

@[legal_model] def burdenMap : LegalModel.EnumerationMapping burdenTerms :=
  burdenTerms.mapAtoms [
    ("资格终止的成员应当按照章程规定分摊资格终止前本社的", .memberScope),
    ("亏损", .loss), ("及债务。", .debt)]

@[norm_projection] def burdenProjection : LegalModel.EnumerationProjection burdenTerms :=
  burdenMap.statement .duty "资格终止的成员"
    (decode := fun text => burdenMap.decodeChain
      ["资格终止的成员应当按照章程规定分摊资格终止前本社的", "亏损"]
      ("资格终止的成员应当" ++ text ++ "。"))
    (prerequisites := ["成员资格终止"])
    (variants := [(fun s => s.replace "及债务" "", none),
      (fun s => s.replace "按照章程规定" "", none)])
    (wrongActors := ["农民专业合作社"])

/-- 第27条，已确认终止后，将另约强置为否会在哪些情形多确认默认义务。 -/
theorem agreement_false_confirmation (p c b : FactStatus) :
    (continued.expected p c .negated = .established ∧
      continued.expected p c b ≠ .established) ↔
      p = .established ∧ c = .negated ∧ b ≠ .negated := by
  simp only [ne_eq, continuation_iff]
  grind

/-- 第27、28条，普通社退社或除名路径成立且年度终了时，另约未明的合同待核边界及结算范围。 -/
theorem pending_agreement_at_exit (r x y p c : FactStatus) (f : Settlement)
    (h : r = .established ∨ x = .established) (hy : y = .established) :
    (continued.expected p c .undetermined = .undetermined ↔
      p ≠ .negated ∧ c ≠ .established) ∧
    allocation.expected (yearEnd.expected r x y) f = f := by
  have he := (year_end_conditions r x y).1.mpr ⟨h, hy⟩
  constructor
  · have hn := continuation_negated_iff p c .undetermined
    have hp := continuation_iff p c .undetermined
    cases hs : continued.expected p c .undetermined <;> simp_all <;> grind
  · rw [he]
    exact allocation_at_close .established f

/-- 第28条，终止待核时每项恰在其自身范围未被排除时待核。 -/
theorem settlement_pending_iff (f : Settlement) :
    let a := allocation.expected .undetermined f
    (a.contribution = .undetermined ↔ f.contribution ≠ .negated) ∧
    (a.reserve = .undetermined ↔ f.reserve ≠ .negated) ∧
    (a.surplus = .undetermined ↔ f.surplus ≠ .negated) ∧
    (a.loss = .undetermined ↔ f.loss ≠ .negated) ∧
    (a.debt = .undetermined ↔ f.debt ≠ .negated) := by
  have item (v : FactStatus) : FactStatus.undetermined.and v = .undetermined ↔ v ≠ .negated := by
    cases v <;> decide
  exact ⟨item _, item _, item _, item _, item _⟩

end CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement
