import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》上市公司收购与重组
2019 年修订，2020-03-01 施行。第67、70、72条区分要约与协议安排，
第74、76、77条区分期限届满、收购完成和公司重组。各判断针对同一笔交易的相应阶段。
主体资格须逐项核实，否定只针对所问要件。证据冲突须先标为未核定。
-/

namespace CnLaw.Semantics.SecuritiesTakeover
open CnLaw CnLaw.Organization
open FactStatus

/-- 输入经核定的约定日数，缺证时不作合规判断。 -/
@[legal_model] def offerLength : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 67 "1"
       "收购要约约定的收购期限不得少于三十日，并不得超过六十日。"
     methods := [.literal]
     conclusion := "不得少于和不得超过均允许本数，两个限制须同时满足。"
     scopeNote := "只查要约约定长度，不推算起止日期或变更效力。"
     externalFacts := ["输入经核定的约定日数，缺证时不作合规判断。"] },
   fun days => match days with
   | none => .undetermined
   | some n => if 30 ≤ n ∧ n ≤ 60 then .established else .negated⟩

theorem takeover_length_range (n : Nat) :
    (offerLength.expected (some n) = established ↔ 30 ≤ n ∧ n ≤ 60) ∧
    (offerLength.expected (some n) = negated ↔ n < 30 ∨ 60 < n) := by
  simp [offerLength]
  omega

theorem takeover_missing_days (d : Option Nat) :
    offerLength.expected d = undetermined ↔ d = none := by
  cases d <;> simp [offerLength]
  split <;> decide

theorem takeover_length_edges (n : Nat) :
    (n = 29 ∨ n = 61 → offerLength.expected (some n) = negated) ∧
    (n = 30 ∨ n = 31 ∨ n = 59 ∨ n = 60 → offerLength.expected (some n) = established) := by
  rw [(takeover_length_range n).1, (takeover_length_range n).2]
  omega

/-- 依次核实收购人身份、要约方式及所查时点是否在该收购期限内。 -/
@[legal_model] def saleBan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 70 "1"
       "采取要约收购方式的，收购人在收购期限内，不得卖出被收购公司的股票"
     methods := [.literal]
     conclusion := "收购人在要约收购期限内受卖出禁令约束，无须先证明约定期限合法。"
     scopeNote := "仅问被收购公司股票的卖出禁令，不判断买入或实际卖出。"
     externalFacts := ["依次核实收购人身份、要约方式及所查时点是否在该收购期限内。"] },
   fun buyer tender during => if buyer = established then tender.and during else undetermined⟩

theorem takeover_saleBan_criteria (buyer tender during : FactStatus) :
    (saleBan.expected buyer tender during = established ↔ buyer = established ∧ tender = established ∧ during = established) ∧
    (saleBan.expected buyer tender during = negated ↔ buyer = established ∧ (tender = negated ∨ during = negated)) := by
  cases buyer <;> cases tender <;> cases during <;> decide

/-- 约定长度不合规本身不能消除已经核实的期内禁令。 -/
theorem takeover_short_offer_sale (n : Nat) (hs : n < 30) :
    offerLength.expected (some n) = negated ∧
    saleBan.expected established established established = established := by
  exact ⟨(takeover_length_range n).2.mpr (.inl hs), rfl⟩

/-- 依次核实协议双方身份、协议收购方式、拟临时委托证券登记结算机构保管协议转让股票及拟将资金存入指定银行。 -/
@[legal_model] def custodyPlan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 72 "1"
       "采取协议收购方式的，协议双方可以临时委托证券登记结算机构保管协议转让的股票，并将资金存放于指定的银行。"
     methods := [.literal]
     conclusion := "“可以”赋予选择权，核验双方拟采用的整套安排是否落入明示许可。"
     scopeNote := "不推定必须采用，也不判定仅采取其中一项是否合法。"
     externalFacts := ["依次核实协议双方身份、协议收购方式、拟临时委托证券登记结算机构保管协议转让股票及拟将资金存入指定银行。"] },
   fun parties agreement stock funds => if parties = established then agreement.and (stock.and funds) else undetermined⟩

theorem takeover_custodyPlan_criteria (parties agreement stock funds : FactStatus) :
    (custodyPlan.expected parties agreement stock funds = established ↔ parties = established ∧ agreement = established ∧ stock = established ∧ funds = established) ∧
    (custodyPlan.expected parties agreement stock funds = negated ↔ parties = established ∧ (agreement = negated ∨ stock = negated ∨ funds = negated)) := by
  cases parties <;> cases agreement <;> cases stock <;> cases funds <;> decide

/-- 依次核实期限届满、股权分布不符合交易所上市交易要求、所查者为其余仍持股股东、是否按要约同等条件向收购人提出出售。 -/
@[legal_model] def exitRights : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 74 "1"
       "收购期限届满，被收购公司股权分布不符合证券交易所规定的上市交易要求的，该上市公司的股票应当由证券交易所依法终止上市交易；其余仍持有被收购公司股票的股东，有权向收购人以收购要约的同等条件出售其股票，收购人应当收购。"
     methods := [.literal]
     conclusion := "期限届满且股权分布不符合上市交易要求时，交易所须依法终止上市交易。其余仍持股者可按要约同等条件出售，收购人须相应收购。"
     scopeNote := "第一项为交易所义务触发，第二项为剩余股东出售权，第三项为就该次出售的收购义务。未确认持股身份不对该人作判断。"
     externalFacts := ["依次核实期限届满、股权分布不符合交易所上市交易要求、所查者为其余仍持股股东、是否按要约同等条件向收购人提出出售。"] },
   fun expired failed holder exercise =>
     let delist := expired.and failed
     if holder = established then (delist, delist, delist.and exercise)
     else (delist, undetermined, undetermined)⟩

theorem takeover_delisting_trigger (e f h x : FactStatus) :
    ((exitRights.expected e f h x).1 = established ↔ e = established ∧ f = established) ∧
    ((exitRights.expected e f h x).1 = negated ↔ e = negated ∨ f = negated) := by
  cases e <;> cases f <;> cases h <;> cases x <;> decide

theorem takeover_remaining_holder (e f h x : FactStatus) :
    (exitRights.expected e f h x).2.1 =
      if h = established then (exitRights.expected e f h x).1 else undetermined := by
  cases e <;> cases f <;> cases h <;> cases x <;> decide

/-- 剩余股东可选择是否行权，具体收购义务须另查同等条件出售。 -/
theorem takeover_purchase_request (e f h x : FactStatus) :
    ((exitRights.expected e f h x).2.2 = established ↔
      h = established ∧ e = established ∧ f = established ∧ x = established) ∧
    ((exitRights.expected e f h x).2.2 = negated ↔
      h = established ∧ (e = negated ∨ f = negated ∨ x = negated)) := by
  cases e <;> cases f <;> cases h <;> cases x <;> decide

example : exitRights.expected established established established negated =
    (established, established, negated) := by decide

/-- 依次核实收购已完成及被收购公司不再具备股份有限公司条件。 -/
@[legal_model] def formChange : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 74 "2"
       "收购行为完成后，被收购公司不再具备股份有限公司条件的，应当依法变更企业形式。"
     methods := [.literal]
     conclusion := "收购完成后还须判断被收购公司是否丧失股份有限公司条件。"
     scopeNote := "不以股权分布不符合上市要求代替企业形式判断。"
     externalFacts := ["依次核实收购已完成及被收购公司不再具备股份有限公司条件。"] },
   fun completed lost => completed.and lost⟩

theorem takeover_formChange_criteria (completed lost : FactStatus) :
    (formChange.expected completed lost = established ↔ completed = established ∧ lost = established) ∧
    (formChange.expected completed lost = negated ↔ completed = negated ∨ lost = negated) := by
  cases completed <;> cases lost <;> decide

/-- 依次核实收购人身份、所查阶段开始前收购是否已完成、该阶段双方是否合并及是否解散被收购公司。 -/
@[legal_model] def replacement : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 76 "1"
       "收购行为完成后，收购人与被收购公司合并，并将该公司解散的，被解散公司的原有股票由收购人依法更换。"
     methods := [.literal]
     conclusion := "完成收购后，合并且解散被收购公司才触发收购人依法更换原有股票的义务。"
     scopeNote := "仅查换股义务，不判断合并程序或报告。"
     externalFacts := ["依次核实收购人身份、所查阶段开始前收购是否已完成、该阶段双方是否合并及是否解散被收购公司。"] },
   fun buyer completed merged dissolved => if buyer = established then completed.and (merged.and dissolved) else undetermined⟩

theorem takeover_replacement_criteria (buyer completed merged dissolved : FactStatus) :
    (replacement.expected buyer completed merged dissolved = established ↔ buyer = established ∧ completed = established ∧ merged = established ∧ dissolved = established) ∧
    (replacement.expected buyer completed merged dissolved = negated ↔ buyer = established ∧ (completed = negated ∨ merged = negated ∨ dissolved = negated)) := by
  cases buyer <;> cases completed <;> cases merged <;> cases dissolved <;> decide

/-- 期满时尚未完成，不能仅凭应终止上市交易推导出完成后的两项义务。 -/
theorem takeover_expiry_before_completion (lost : FactStatus) :
    exitRights.expected established established established undetermined =
      (established, established, undetermined) ∧
    formChange.expected negated lost = negated ∧
    replacement.expected established negated undetermined undetermined = negated := by
  cases lost <;> decide

/-- 依次核实上市公司身份、分立及被其他公司合并。 -/
@[legal_model] def reorganizationNotice : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 77 "2"
       "上市公司分立或者被其他公司合并，应当向国务院证券监督管理机构报告，并予公告。"
     methods := [.literal]
     conclusion := "上市公司分立或被其他公司合并，任一路径均触发向国务院证券监督管理机构报告并公告的义务。"
     scopeNote := "仅问两项义务的共同触发，不把收购完成当成前置条件。"
     externalFacts := ["依次核实上市公司身份、分立及被其他公司合并。"] },
   fun listed splitUp absorbed => if listed = established then splitUp.or absorbed else undetermined⟩

theorem takeover_reorganizationNotice_criteria (listed splitUp absorbed : FactStatus) :
    (reorganizationNotice.expected listed splitUp absorbed = established ↔ listed = established ∧ (splitUp = established ∨ absorbed = established)) ∧
    (reorganizationNotice.expected listed splitUp absorbed = negated ↔ listed = established ∧ splitUp = negated ∧ absorbed = negated) := by
  cases listed <;> cases splitUp <;> cases absorbed <;> decide

/-- 分立已经核实即足够，合并情况未明不妨碍报告和公告。 -/
theorem takeover_split_suffices (absorbed : FactStatus) :
    reorganizationNotice.expected established established absorbed = established := by
  cases absorbed <;> decide

-- 逐项锁定主法源和辅助依据的位置。
example :
    [offerLength.reading,
     saleBan.reading,
     custodyPlan.reading,
     exitRights.reading,
     formChange.reading,
     replacement.reading,
     reorganizationNotice.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [(67, "1", []), (70, "1", []), (72, "1", []), (74, "1", []), (74, "2", []), (76, "1", []), (77, "2", [])] := by rfl

end CnLaw.Semantics.SecuritiesTakeover
