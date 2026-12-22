import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预算法》征收、拨付与国库退付
2018-12-29 第二次修正并施行。第55、56、57、59、60、63条节选。
https://sjj.beijing.gov.cn/zwxx/zcwj/xflfg/202611/t20261103_4930559.html

逐笔检查。各问的首项主体事实包括身份及管辖，否定或未查明均不评价该人的履行。
第60条另列不依赖经办人身份的两项客观条件。事实冲突的字段按未核定输入。
及时、足额和依据适用性由外部核定，不从支付日期或金额猜测。
-/

namespace CnLaw.Semantics.Budget.TreasuryExecution
open CnLaw CnLaw.Organization

/-- 征收主体须依法、及时且足额征收，任一项明确欠缺即不满足这组要求。 -/
@[legal_model] def collection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 55 "1"
        "预算收入征收部门和单位，必须依照法律、行政法规的规定，及时、足额征收应征的预算收入。"
     methods := [.literal]
     conclusion := "征收主体须依法、及时且足额征收，任一项明确欠缺即不满足这组要求。"
     scopeNote := "限应征预算收入的积极征收义务，不判具体违规征收类型。"
     externalFacts := ["征收部门或单位身份、符合法律和行政法规、及时、足额。"] },
   fun collector lawful timely full =>
     if collector = .established then lawful.and (timely.and full) else .undetermined⟩

theorem budget_collection_test (c l t f : FactStatus) :
    collection.expected c l t f =
      if c ≠ .established then .undetermined
      else if l = .negated ∨ t = .negated ∨ f = .negated then .negated
      else if l = .established ∧ t = .established ∧ f = .established then .established
      else .undetermined := by
  cases c <;> cases l <;> cases t <;> cases f <;> decide

/-- 特定专用资金须有法律明文或国务院批准，并依国务院规定设户。 -/
@[legal_model] def specialAccount :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 56 "2"
        "对于法律有明确规定或者经国务院批准的特定专用资金，可以依照国务院的规定设立财政专户。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "budget-regulations-2020" "中华人民共和国预算法实施条例", "2020-10-01", 52, "1"⟩,
       "预算法第五十六条第二款所称财政专户，是指财政部门为履行财政管理职能，根据法律规定或者经国务院批准开设的用于管理核算特定专用资金的银行结算账户"⟩,
       .companionNorm, "仅据此限定财政部门身份，核准手续另查。"⟩]
     conclusion := "特定专用资金须有法律明文或国务院批准，并依国务院规定设户。"
     scopeNote := "仅核财政部门拟设户的条件，不推定已经开户或免除缴库义务。"
     externalFacts := ["财政部门身份、特定专用资金、法律明确规定、国务院批准、设户符合国务院规定。"] },
   fun finance dedicated express approval conforms =>
     if finance = .established then dedicated.and ((express.or approval).and conforms)
     else .undetermined⟩

theorem budget_account_basis (d l a r : FactStatus) :
    specialAccount.expected .established d l a r =
      if d = .negated ∨ r = .negated ∨ (l = .negated ∧ a = .negated) then .negated
      else if d = .established ∧ r = .established ∧ (l = .established ∨ a = .established)
        then .established else .undetermined := by
  cases d <;> cases l <;> cases a <;> cases r <;> decide

theorem budget_account_actor (c d l a r : FactStatus) (h : c ≠ .established) :
    specialAccount.expected c d l a r = .undetermined := by
  simp [specialAccount, h]

/-- 财政部门拨付须同时满足规定依据、及时和足额。 -/
@[legal_model] def disbursement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 57 "1"
        "各级政府财政部门必须依照法律、行政法规和国务院财政部门的规定，及时、足额地拨付预算支出资金"
     methods := [.literal]
     conclusion := "财政部门拨付须同时满足规定依据、及时和足额。"
     scopeNote := "仅查预算支出资金拨付，不评价监督工作。"
     externalFacts := ["财政部门身份、符合法律及行政法规和国务院财政部门规定、及时、足额。"] },
   fun finance prescribed timely full =>
     if finance = .established then (prescribed.and timely).and full else .undetermined⟩

theorem budget_disbursement_test (c p t f : FactStatus) :
    disbursement.expected c p t f =
      if c ≠ .established then .undetermined
      else if p = .negated ∨ t = .negated ∨ f = .negated then .negated
      else if p = .established ∧ t = .established ∧ f = .established then .established
      else .undetermined := by
  cases c <;> cases p <;> cases t <;> cases f <;> decide

/-- 征收及时足额不补正拨付迟延，拨付足额与否也不消除迟延。 -/
theorem budget_late_release (f : FactStatus) :
    collection.expected .established .established .established .established = .established ∧
    disbursement.expected .established .established .negated f = .negated := by
  cases f <;> decide

/-- 未获本级财政同意且无法律或行政法规另作规定，才由本句推出无权支配。 -/
@[legal_model] def controlBar :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 59 "4"
        "各级国库库款的支配权属于本级政府财政部门。除法律、行政法规另有规定外，未经本级政府财政部门同意，任何部门、单位和个人都无权冻结、动用国库库款或者以其他方式支配已入国库的库款。"
     methods := [.literal]
     conclusion := "未获本级财政同意且无法律或行政法规另作规定，才由本句推出无权支配。"
     scopeNote := "限任何部门、单位或个人支配已入库库款。阻却此结论不授予支配权。"
     externalFacts := ["本级政府财政部门同意、法律另有规定、行政法规另有规定。"] },
   fun consent statute regulation =>
     consent.not.and (statute.or regulation).not⟩

theorem treasury_control_denial (c l r : FactStatus) :
    controlBar.expected c l r =
      if c = .established ∨ l = .established ∨ r = .established then .negated
      else if c = .negated ∧ l = .negated ∧ r = .negated then .established
      else .undetermined := by
  cases c <;> cases l <;> cases r <;> decide

/-- 已入库且任一适用依据要求退付，满足首句客观条件。 -/
@[legal_model] def refundGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 60 "1"
        "已经缴入国库的资金，依照法律、行政法规的规定或者国务院的决定需要退付的，各级政府财政部门或者其授权的机构应当及时办理退付。"
     methods := [.literal]
     conclusion := "已入库且任一适用依据要求退付，满足首句客观条件。"
     scopeNote := "分别核法律、行政法规、国务院决定对该笔资金的要求。"
     externalFacts := ["已缴入国库、三种依据各自要求退付。"] },
   fun deposited statute regulation decision =>
     deposited.and ((statute.or regulation).or decision)⟩

theorem treasury_refund_basis (i l r d : FactStatus) :
    refundGround.expected i l r d =
      if i = .negated ∨ (l = .negated ∧ r = .negated ∧ d = .negated) then .negated
      else if i = .established ∧ (l = .established ∨ r = .established ∨ d = .established)
        then .established else .undetermined := by
  cases i <;> cases l <;> cases r <;> cases d <;> decide

/-- 分别核经办人的及时退付义务与用退库代替财政支出的禁令违反。 -/
@[legal_model] def refundReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 60 "1"
        "已经缴入国库的资金，依照法律、行政法规的规定或者国务院的决定需要退付的，各级政府财政部门或者其授权的机构应当及时办理退付。按照规定应当由财政支出安排的事项，不得用退库处理。"
     methods := [.literal]
     conclusion := "分别核经办人的及时退付义务与用退库代替财政支出的禁令违反。"
     scopeNote := "经办身份未确认时待核。首句条件未被否定且财政支出属性未排除时，保留客观条件，经办义务待核。"
     externalFacts := ["首句四项事实、是否主管财政部门、是否其授权机构、按规定应由财政支出安排、实际用了退库。"] },
   fun deposited statute regulation decision finance authorized expense used =>
     let ground := refundGround.expected deposited statute regulation decision
     let duty := if (finance.or authorized) = .established then
         if ground = .negated then .negated
         else if expense = .negated then ground else .undetermined
       else .undetermined
     (duty, expense.and used)⟩

theorem treasury_refund_handler (i l r d f a e u : FactStatus) :
    (refundReview.expected i l r d f a e u).1 =
      let g := refundGround.expected i l r d
      if f ≠ .established ∧ a ≠ .established then .undetermined
      else if e = .negated ∨ g = .negated then g else .undetermined := by
  dsimp only [refundReview]
  generalize refundGround.expected i l r d = g
  cases f <;> cases a <;> cases e <;> cases g <;> decide

theorem treasury_expense_substitution (i l r d f a e u : FactStatus) :
    (refundReview.expected i l r d f a e u).2 =
      if e = .negated ∨ u = .negated then .negated
      else if e = .established ∧ u = .established then .established
      else .undetermined := by
  cases e <;> cases u <;> rfl

/-- 合成的双重肯定记录。不能用首句依据消除后句禁止，也不能据此确认存在真实规范冲突。 -/
theorem treasury_refund_overlap (l r f a : FactStatus) :
    refundGround.expected .established l r .established = .established ∧
    refundReview.expected .established l r .established f a .established .established =
      (.undetermined, .established) := by
  cases l <;> cases r <;> cases f <;> cases a <;> decide

/-- 授权机构可以是经办主体。国务院决定要求退付与财政支配禁令中的例外分属两问。 -/
theorem treasury_decision_alone (f : FactStatus) :
    refundReview.expected .established .negated .negated .established
      f .established .negated .negated = (.established, .negated) ∧
    controlBar.expected .negated .negated .negated = .established := by
  cases f <;> decide

/-- 部门或单位截留、动用应上缴预算收入，任一行为即可触及禁令。 -/
@[legal_model] def remittanceBreach :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 63 "1"
        "各部门、各单位应当加强对预算收入和支出的管理，不得截留或者动用应当上缴的预算收入，不得擅自改变预算支出的用途。"
     methods := [.literal]
     conclusion := "部门或单位截留、动用应上缴预算收入，任一行为即可触及禁令。"
     scopeNote := "只核收入端，不据此判定其他资金的使用是否合法。"
     externalFacts := ["部门或单位身份、收入应上缴、截留、动用。"] },
   fun unit due withheld used =>
     if unit = .established then due.and (withheld.or used) else .undetermined⟩

theorem treasury_remittance_breach (s d w u : FactStatus) :
    remittanceBreach.expected s d w u =
      if s ≠ .established then .undetermined
      else if d = .negated ∨ (w = .negated ∧ u = .negated) then .negated
      else if d = .established ∧ (w = .established ∨ u = .established) then .established
      else .undetermined := by
  cases s <;> cases d <;> cases w <;> cases u <;> decide

/-- 同一征收单位即使足额及时征收，仍可能动用应缴收入。 -/
theorem treasury_collection_before_remittance (w : FactStatus) :
    collection.expected .established .established .established .established = .established ∧
    remittanceBreach.expected .established .established w .established = .established := by
  cases w <;> decide

example : specialAccount.expected .established .established .undetermined
    .established .negated = .negated := by decide

example : refundReview.expected .established .established .negated .negated
    .negated .negated .negated .negated = (.undetermined, .negated) := by decide

example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [collection.reading, specialAccount.reading, disbursement.reading, controlBar.reading,
     refundGround.reading, refundReview.reading, remittanceBreach.reading].map
      (fun r => (loc r.source, r.supporting.map fun e => loc e.source)) =
      [((55,"1"), []), ((56,"2"), [(52,"1")]), ((57,"1"), []), ((59,"4"), []),
       ((60,"1"), []), ((60,"1"), []), ((63,"1"), [])] := by rfl

end CnLaw.Semantics.Budget.TreasuryExecution
