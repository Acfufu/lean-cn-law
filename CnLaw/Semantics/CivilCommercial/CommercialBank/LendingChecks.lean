import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国商业银行法》贷款审查与关系人限制
2015年修正，2015-10-01施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html

第35至37条核审批制度、免担保及合同，第40至42条核关系人限制、强令与到期责任。
每次针对同一商业银行的一笔贷款或所受要求。事实均为三态，证据冲突且未解决时填未定。
信用贷款与担保贷款按同一笔已分类业务互斥处理，分类待核时保留两种可能。
-/

namespace CnLaw.Semantics.CommercialBank.LendingChecks
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Control where
  | separation | levels
  deriving DecidableEq, Repr

@[legal_model] def controls : LegalModel (List Control) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 35 "2"
        "商业银行贷款，应当实行审贷分离、分级审批的制度。"
     methods := [.literal]
     conclusion := "两项均为制度要求。"
     scopeNote := "仅列本句所涉对象，不从列举推断事实。"
     externalFacts := ["个案各项事实须另核。"] },
   [.separation, .levels]⟩

@[legal_model] def controlsTerms : LegalModel.EnumerationMapping controls where
  entries := [("审贷分离", [.separation]), ("分级审批", [.levels])]

@[legal_model] def approval : LegalModel ((Control → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 35 "2"
        "商业银行贷款，应当实行审贷分离、分级审批的制度。"
     methods := [.literal]
     conclusion := "两项并列，缺少任一制度即未满足本款。"
     scopeNote := "不据此推定借款人情况已经严格审查。"
     externalFacts := ["各制度是否实际实行。"] },
   fun f => (f .separation).and (f .levels)⟩

theorem bank_approval_controls (f : Control → FactStatus) :
    (approval.expected f = .established ↔ f .separation = .established ∧ f .levels = .established) ∧
    (approval.expected f = .negated ↔ f .separation = .negated ∨ f .levels = .negated) := by
  change ((f .separation).and (f .levels) = _ ↔ _) ∧ ((f .separation).and (f .levels) = _ ↔ _)
  cases f .separation <;> cases f .levels <;> decide

@[legal_model] def securityException : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 36 "2"
        "经商业银行审查、评估，确认借款人资信良好，确能偿还贷款的，可以不提供担保。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 36 "1"
        "商业银行贷款，借款人应当提供担保。",
       .relatedProvision, "借款人提供担保为一般要求。"⟩]
     conclusion := "银行完成审查和评估并作出两项肯定确认，借款人才可依本款免担保。"
     scopeNote := "仅核例外条件，不授予贷款请求权。"
     externalFacts := ["银行审查、评估以及对资信良好、确能还贷的确认。"] },
   fun review assessment credit capacity =>
     (review.and assessment).and (credit.and capacity)⟩

theorem bank_security_exception_tests (r a c p : FactStatus) :
    (securityException.expected r a c p = .established ↔
      r = .established ∧ a = .established ∧ c = .established ∧ p = .established) ∧
    (securityException.expected r a c p = .negated ↔
      r = .negated ∨ a = .negated ∨ c = .negated ∨ p = .negated) := by
  cases r <;> cases a <;> cases c <;> cases p <;> decide

@[legal_model, legal_non_action] inductive Term where
  | kind | purpose | amount | rate | period | method | breach | extra
  deriving DecidableEq, Repr

@[legal_model] def terms : LegalModel (List Term) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 37 "1"
        "合同应当约定贷款种类、借款用途、金额、利率、还款期限、还款方式、违约责任和双方认为需要约定的其他事项。"
     methods := [.literal]
     conclusion := "前七项始终检查，末项依双方共同判断确定范围。"
     scopeNote := "仅列本句所涉对象，不从列举推断事实。"
     externalFacts := ["个案各项事实须另核。"] },
   [.kind, .purpose, .amount, .rate, .period, .method, .breach, .extra]⟩

@[legal_model] def termsTerms : LegalModel.EnumerationMapping terms where
  entries := [("贷款种类", [.kind]), ("借款用途", [.purpose]), ("金额", [.amount]), ("利率", [.rate]), ("还款期限", [.period]), ("还款方式", [.method]), ("违约责任", [.breach]), ("双方认为需要约定的其他事项", [.extra])]

@[legal_model] def termCoverage : LegalModel ((Term → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 37 "1"
        "合同应当约定贷款种类、借款用途、金额、利率、还款期限、还款方式、违约责任和双方认为需要约定的其他事项。"
     methods := [.literal]
     conclusion := "逐项检查七项固定内容。若不存在双方认为必要的其他事项，末项无需另约。"
     scopeNote := "末项记录所有必要的额外事项是否均已约定，不判断形式和条款效力。"
     externalFacts := ["逐类约定情况以及是否存在双方认为必要的额外事项。"] },
   fun agreed needed =>
     terms.expected.foldr (fun t acc =>
       let covered := if t = .extra then needed.not.or (agreed t) else agreed t
       covered.and acc) .established⟩

theorem bank_loan_terms_complete (f : Term → FactStatus) (n : FactStatus) :
    (termCoverage.expected f n = .established ↔
      f .kind = .established ∧ f .purpose = .established ∧ f .amount = .established ∧
      f .rate = .established ∧ f .period = .established ∧ f .method = .established ∧
      f .breach = .established ∧ (n = .negated ∨ f .extra = .established)) ∧
    (termCoverage.expected f n = .negated ↔
      f .kind = .negated ∨ f .purpose = .negated ∨ f .amount = .negated ∨
      f .rate = .negated ∨ f .period = .negated ∨ f .method = .negated ∨
      f .breach = .negated ∨ (n = .established ∧ f .extra = .negated)) := by
  have fail (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  have extra (a b : FactStatus) :
      (a.not.or b = .established ↔ a = .negated ∨ b = .established) ∧
      (a.not.or b = .negated ↔ a = .established ∧ b = .negated) := by
    cases a <;> cases b <;> decide
  simp [termCoverage, terms, FactStatus.and_eq_established_iff, fail,
    (extra n (f .extra)).1, (extra n (f .extra)).2]

@[legal_model] def contractGap : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 37 "1"
        "商业银行贷款，应当与借款人订立书面合同。合同应当约定贷款种类、借款用途、金额、利率、还款期限、还款方式、违约责任和双方认为需要约定的其他事项。"
     methods := [.literal]
     conclusion := "分别检查书面形式和一项额外约定。双方认为需要而未约定时，即使有书面合同仍有缺项。"
     scopeNote := "只查形式和指定的其他事项，不判断七项固定内容及合同效力。"
     externalFacts := ["有无书面合同、双方是否认为该额外事项必要、是否约定该事项。"] },
   fun written needed included => written.not.or (needed.and included.not)⟩

theorem bank_contract_gap_tests (w n i : FactStatus) :
    (contractGap.expected w n i = .established ↔
      w = .negated ∨ n = .established ∧ i = .negated) ∧
    (contractGap.expected w n i = .negated ↔
      w = .established ∧ (n = .negated ∨ i = .established)) := by
  cases w <;> cases n <;> cases i <;> decide

@[legal_model] def relatedBar : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 40 "1"
        "商业银行不得向关系人发放信用贷款；向关系人发放担保贷款的条件不得优于其他借款人同类贷款的条件。"
     methods := [.literal]
     conclusion := "关系人信用贷款一律受禁。担保贷款仅在条件更优时落入本款禁止范围。"
     scopeNote := "只核拟议条件，不判已经发放。分类未定时，若担保方案也更优，两种分类均受禁。"
     externalFacts := ["关系人身份按第二款另核。信用为肯定，担保为否定。第三项为担保方案相对其他借款人同类贷款是否更优。"] },
   fun related credit better => related.and (credit.or better)⟩

theorem bank_related_bar_tests (r c b : FactStatus) :
    (relatedBar.expected r c b = .established ↔
      r = .established ∧ (c = .established ∨ b = .established)) ∧
    (relatedBar.expected r c b = .negated ↔
      r = .negated ∨ c = .negated ∧ b = .negated) := by
  cases r <;> cases c <;> cases b <;> decide

theorem bank_exception_with_credit_bar (b : FactStatus) :
    securityException.expected .established .established .established .established = .established ∧
    relatedBar.expected .established .established b = .established ∧
    relatedBar.expected .established .negated b = b := by
  cases b <;> decide

@[legal_model, legal_non_action] inductive Demand where
  | loan | security
  deriving DecidableEq, Repr

@[legal_model] def demands : LegalModel (List Demand) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 41 "1"
        "任何单位和个人不得强令商业银行发放贷款或者提供担保。"
     methods := [.literal]
     conclusion := "按强令的业务对象区分贷款与担保。"
     scopeNote := "仅列本句所涉对象，不从列举推断事实。"
     externalFacts := ["个案各项事实须另核。"] },
   [.loan, .security]⟩

@[legal_model] def demandsTerms : LegalModel.EnumerationMapping demands where
  entries := [("发放贷款", [.loan]), ("提供担保", [.security])]

@[legal_model] def mayRefuse : LegalModel ((Demand → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 41 "1"
        "任何单位和个人不得强令商业银行发放贷款或者提供担保。商业银行有权拒绝任何单位和个人强令要求其发放贷款或者提供担保。"
     methods := [.literal]
     conclusion := "强令任一业务均受禁止，银行有权拒绝相应强令。"
     scopeNote := "只核是否存在可拒绝的强令，不推定实际拒绝或可以拒绝其他请求。"
     externalFacts := ["单位或个人是否强令该行发放贷款、提供担保。"] },
   fun forced => (forced .loan).or (forced .security)⟩

theorem bank_forced_demand_tests (f : Demand → FactStatus) :
    (mayRefuse.expected f = .established ↔ f .loan = .established ∨ f .security = .established) ∧
    (mayRefuse.expected f = .negated ↔ f .loan = .negated ∧ f .security = .negated) := by
  change ((f .loan).or (f .security) = _ ↔ _) ∧ ((f .loan).or (f .security) = _ ↔ _)
  cases f .loan <;> cases f .security <;> decide

@[legal_model, legal_non_action] inductive Due where
  | principal | interest
  deriving DecidableEq, Repr

@[legal_model] def dues : LegalModel (List Due) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 42 "1"
        "借款人应当按期归还贷款的本金和利息。"
     methods := [.literal]
     conclusion := "本金与利息均为按期归还的对象。"
     scopeNote := "仅列本句所涉对象，不从列举推断事实。"
     externalFacts := ["个案各项事实须另核。"] },
   [.principal, .interest]⟩

@[legal_model] def duesTerms : LegalModel.EnumerationMapping dues where
  entries := [("本金", [.principal]), ("利息", [.interest])]

@[legal_model] def timelyPayment : LegalModel ((Due → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 42 "1"
        "借款人应当按期归还贷款的本金和利息。"
     methods := [.literal]
     conclusion := "按期归还要求本息兼备。"
     scopeNote := "核已届期应付本息，未从单项欠付推断整笔贷款到期不归还。"
     externalFacts := ["本金与利息各自是否按期归还。"] },
   fun f => (f .principal).and (f .interest)⟩

theorem bank_timely_components (f : Due → FactStatus) :
    (timelyPayment.expected f = .established ↔ f .principal = .established ∧ f .interest = .established) ∧
    (timelyPayment.expected f = .negated ↔ f .principal = .negated ∨ f .interest = .negated) := by
  change ((f .principal).and (f .interest) = _ ↔ _) ∧ ((f .principal).and (f .interest) = _ ↔ _)
  cases f .principal <;> cases f .interest <;> decide

@[legal_model] def creditLiability : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 42 "3"
        "借款人到期不归还信用贷款的，应当按照合同约定承担责任。"
     methods := [.literal]
     conclusion := "信用贷款到期且不归还，触发按合同约定承担责任的要求。"
     scopeNote := "只判本款触发，不计算责任金额或排除其他责任。"
     externalFacts := ["贷款分类同第40条模型、是否到期、是否归还。部分归还如何定性另核。"] },
   fun credit due repaid => credit.and (due.and repaid.not)⟩

theorem bank_credit_liability_tests (c d r : FactStatus) :
    (creditLiability.expected c d r = .established ↔
      c = .established ∧ d = .established ∧ r = .negated) ∧
    (creditLiability.expected c d r = .negated ↔
      c = .negated ∨ d = .negated ∨ r = .established) := by
  cases c <;> cases d <;> cases r <;> decide

theorem bank_interest_gap_pending_default (f : Due → FactStatus) (h : f .interest = .negated) :
    timelyPayment.expected f = .negated ∧
    creditLiability.expected .established .established .undetermined = .undetermined := by
  exact ⟨(bank_timely_components f).2.mpr (.inr h), rfl⟩

-- 固定各主引及辅引的条款位置。
example :
    ([controls.reading,
      approval.reading,
      securityException.reading,
      terms.reading,
      termCoverage.reading,
      contractGap.reading,
      relatedBar.reading,
      demands.reading,
      mayRefuse.reading,
      dues.reading,
      timelyPayment.reading,
      creditLiability.reading].map fun r =>
       let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
       (pos r.source, r.supporting.map fun e => pos e.source)) =
    [((35, "2"), []),
     ((35, "2"), []),
     ((36, "2"), [(36, "1")]),
     ((37, "1"), []),
     ((37, "1"), []),
     ((37, "1"), []),
     ((40, "1"), []),
     ((41, "1"), []),
     ((41, "1"), []),
     ((42, "1"), []),
     ((42, "1"), []),
     ((42, "3"), [])] := rfl

end CnLaw.Semantics.CommercialBank.LendingChecks
