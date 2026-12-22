import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》委托拍卖中的说明、保管、转委托、保密与撤回
2015-04-24 第二次修正施行。第18—21、27、29条。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html

每次核同一标的。各入口首项为该项所涉主体关系，未确证则不作实体判断。
先核说明的方向，再核受托阶段的义务，最后分开核对撤回权限及费用请求依据。
-/

namespace CnLaw.Semantics.Auction.Entrustment
open CnLaw CnLaw.Organization
open FactStatus

/-- 来源和瑕疵是两项不同的说明内容。 -/
@[legal_model, legal_non_action] inductive Matter where
  | origin | defect
  deriving DecidableEq, Repr

@[legal_model] def requestScope : LegalModel (List Matter) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 18 "1" "来源和瑕疵"
     methods := [.literal]
     conclusion := "两项均属拍卖人可要求委托人说明的内容。"
     scopeNote := "仅列明请求范围，不推定已提出要求。" },
   [.origin, .defect]⟩

@[legal_model] def requestTerms : LegalModel.EnumerationMapping requestScope :=
  { entries := [("来源", [.origin]), ("瑕疵", [.defect])] }

@[legal_model] def mayAsk : LegalModel (FactStatus → Matter → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 18 "1"
       "拍卖人有权要求委托人说明拍卖标的的来源和瑕疵。"
     methods := [.literal]
     conclusion := "按所问事项查拍卖人对委托人的请求权。"
     scopeNote := "不据此判定委托人是否已说明。"
     externalFacts := ["请求方与相对方是否分别为本次拍卖人、委托人。"] },
   fun parties m => if parties = established then .ofBool (requestScope.expected.contains m)
     else undetermined⟩

/-- 对竞买人的瑕疵说明有无遗漏。 -/
@[legal_model] def bidderOmission : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 18 "2"
       "拍卖人应当向竞买人说明拍卖标的的瑕疵。"
     methods := [.literal]
     conclusion := "拍卖人向竞买人说明瑕疵是独立义务，向委托人询问不能代替说明。"
     scopeNote := "针对应说明的瑕疵，不判损害赔偿。"
     externalFacts := ["拍卖人与竞买人关系", "拍卖人是否已向竞买人说明所涉瑕疵"] },
   fun parties told => if parties = established then told.not else undetermined⟩

theorem auction_bidder_omission_cases (p t : FactStatus) :
    (bidderOmission.expected p t = established ↔ p = established ∧ t = negated) ∧
    (bidderOmission.expected p t = negated ↔ p = established ∧ t = established) := by
  cases p <;> cases t <;> decide

/-- 物品属性与交付事实分别核实。 -/
@[legal_model] def custody : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 19 "1"
       "拍卖人对委托人交付拍卖的物品负有保管义务。"
     methods := [.literal]
     conclusion := "检查对象是物品且委托人已交付拍卖，两项同时具备即触发保管义务。"
     scopeNote := "只查本条触发，未推及单纯财产权利或判断保管是否妥善。"
     externalFacts := ["拍卖人与委托人关系", "是否为物品", "是否已由委托人交付拍卖"] },
   fun parties goods delivered =>
     if parties = established then goods.and delivered else undetermined⟩

theorem auction_custody_trigger (p g d : FactStatus) :
    (custody.expected p g d = established ↔ p = established ∧ g = established ∧ d = established) ∧
    (custody.expected p g d = negated ↔ p = established ∧ (g = negated ∨ d = negated)) := by
  cases p <;> cases g <;> cases d <;> decide

/-- 先查禁令是否适用，再查是否实施禁行行为。 -/
@[legal_model] def delegation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 20 "1"
       "拍卖人接受委托后，未经委托人同意，不得委托其他拍卖人拍卖。"
     methods := [.literal]
     conclusion := "在所查时点已接受委托且未经同意，转委托禁令适用。实际委托其他拍卖人拍卖才命中该禁令。"
     scopeNote := "同意仅排除本条禁令，不证明合同有效。"
     externalFacts := ["拍卖人与委托人身份", "当时是否已接受委托", "当时是否已获委托人同意",
       "此时是否委托其他拍卖人拍卖"] },
   fun parties accepted consent delegated =>
     if parties = established then
       let bar := accepted.and consent.not
       (bar, bar.and delegated)
     else (undetermined, undetermined)⟩

theorem auction_delegation_bar (p a c d : FactStatus) :
    ((delegation.expected p a c d).1 = established ↔
      p = established ∧ a = established ∧ c = negated) ∧
    ((delegation.expected p a c d).1 = negated ↔
      p = established ∧ (a = negated ∨ c = established)) := by
  cases p <;> cases a <;> cases c <;> cases d <;> decide

theorem auction_delegation_breach (p a c d : FactStatus) :
    ((delegation.expected p a c d).2 = established ↔
      p = established ∧ a = established ∧ c = negated ∧ d = established) ∧
    ((delegation.expected p a c d).2 = negated ↔
      p = established ∧ (a = negated ∨ c = established ∨ d = negated)) := by
  cases p <;> cases a <;> cases c <;> cases d <;> decide

/-- 保密请求仅针对请求者自己的身份。 -/
@[legal_model, legal_non_action] inductive Party where
  | principal | buyer
  deriving DecidableEq, Repr

@[legal_model] def protectedParties : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 21 "1" "委托人、买受人"
     methods := [.literal]
     conclusion := "委托人和买受人各可就自身身份提出要求。"
     scopeNote := "不把所有竞买人列作买受人。" },
   [.principal, .buyer]⟩

@[legal_model] def protectedTerms : LegalModel.EnumerationMapping protectedParties :=
  { entries := [("委托人", [.principal]), ("买受人", [.buyer])] }

@[legal_model] def secrecy :
    LegalModel (FactStatus → Party → (Party → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 21 "1"
       "委托人、买受人要求对其身份保密的，拍卖人应当为其保密。"
     methods := [.literal]
     conclusion := "只查所选一方是否要求保密，不能把另一方的要求算作其本人要求。"
     scopeNote := "仅查拍卖人对所选一方身份的保密义务。"
     externalFacts := ["拍卖人及所选当事人身份是否相符", "双方各自的身份保密要求"] },
   fun parties who requests =>
     if parties = established ∧ who ∈ protectedParties.expected then requests who else undetermined⟩

theorem auction_secrecy_personal (p : FactStatus) (r : Party → FactStatus) :
    (secrecy.expected p .principal r, secrecy.expected p .buyer r) =
      if p = established then (r .principal, r .buyer) else (undetermined, undetermined) := by
  cases p <;> rfl

example : secrecy.expected established .buyer
    (fun who => if who = .principal then established else undetermined) = undetermined := rfl

@[legal_model] def principalScope : LegalModel (List Matter) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 27 "1" "来源和瑕疵"
     methods := [.literal]
     conclusion := "委托人的说明范围同时包含来源和瑕疵。"
     scopeNote := "仅指向拍卖人说明的事项。" },
   [.origin, .defect]⟩

@[legal_model] def principalTerms : LegalModel.EnumerationMapping principalScope :=
  { entries := [("来源", [.origin]), ("瑕疵", [.defect])] }

@[legal_model] def principalDisclosure :
    LegalModel (FactStatus → (Matter → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 27 "1"
       "委托人应当向拍卖人说明拍卖标的的来源和瑕疵。"
     methods := [.literal, .systematic]
     supporting := [⟨mayAsk.reading.source, .relatedProvision, "第18条第1款赋予请求权，未把行使请求权列作说明前提。"⟩]
     conclusion := "无须先有请求，委托人须向拍卖人说明全部列明事项才满足本条。"
     scopeNote := "逐项核实说明情况，不代判拍卖人对竞买人的说明。"
     externalFacts := ["委托人与拍卖人关系", "委托人就各项是否已向拍卖人完成说明"] },
   fun parties told =>
     if parties = established then FactStatus.all (principalScope.expected.map told)
     else undetermined⟩

theorem auction_request_both_matters (p : FactStatus) (m : Matter) :
    mayAsk.expected p m = if p = established then established else undetermined := by
  cases p <;> cases m <;> rfl

theorem auction_principal_disclosure_cases (p : FactStatus) (t : Matter → FactStatus) :
    (principalDisclosure.expected p t = established ↔
      p = established ∧ t .origin = established ∧ t .defect = established) ∧
    (principalDisclosure.expected p t = negated ↔
      p = established ∧ (t .origin = negated ∨ t .defect = negated)) := by
  change ((if p = established then (t .origin).and ((t .defect).and established)
           else undetermined) = established ↔ _) ∧
         ((if p = established then (t .origin).and ((t .defect).and established)
           else undetermined) = negated ↔ _)
  cases p <;> cases t .origin <;> cases t .defect <;> decide

/-- 即使委托人已说全，拍卖人仍可能没有向竞买人说明瑕疵。 -/
theorem auction_disclosure_directions (t : Matter → FactStatus)
    (h : principalDisclosure.expected established t = established) :
    t .defect = established ∧ bidderOmission.expected established negated = established :=
  ⟨((auction_principal_disclosure_cases _ t).1.mp h).2.2, rfl⟩

/-- 相对开始时点的有符号顺序差。负为此前，零为同时，正为此后。 -/
@[legal_model] def withdrawalWindow : LegalModel (FactStatus → Option Int → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 29 "1"
       "委托人在拍卖开始前可以撤回拍卖标的。"
     methods := [.literal]
     conclusion := "开始前严格排除开始当时，窗口以拍卖开始为界。"
     scopeNote := "只查拟撤回时点是否在本句许可内，不判逾时行为效力。"
     assumptions := ["用有序事件序号相减，仅保留先后。无法区分顺序时缺值，不能视作同时。"]
     externalFacts := ["是否本标的委托人", "拟撤回相对本次拍卖开始的顺序"] },
   fun principal offset => if principal = established then
     match offset with
     | some n => .ofBool (decide (n < 0))
     | none => undetermined
     else undetermined⟩

theorem auction_withdrawal_strict (p : FactStatus) (n : Int) :
    (withdrawalWindow.expected p (some n) = established ↔ p = established ∧ n < 0) ∧
    (withdrawalWindow.expected p (some n) = negated ↔ p = established ∧ 0 ≤ n) := by
  cases p <;> by_cases h : n < 0 <;>
    simp [withdrawalWindow, FactStatus.ofBool, h] <;> omega

theorem auction_withdrawal_edges (p : FactStatus) :
    withdrawalWindow.expected p none = undetermined ∧
    [some (-1), some 0, some 1].map (withdrawalWindow.expected p) =
      if p = established then [established, negated, negated]
      else [undetermined, undetermined, undetermined] := by
  cases p <;> decide

/-- 依次返回支付义务、适用约定费用、适用为拍卖支出的合理费用。 -/
@[legal_model] def withdrawalFees :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 29 "1"
       "委托人撤回拍卖标的的，应当向拍卖人支付约定的费用；未作约定的，应当向拍卖人支付为拍卖支出的合理费用。"
     methods := [.literal]
     conclusion := "委托人实际撤回触发向拍卖人支付费用的义务。仅确证未约定时适用合理费用。"
     scopeNote := "仅判义务及计费依据，不推定有正额支出或已付款。"
     externalFacts := ["委托人与拍卖人关系", "是否已构成本条撤回，单有尝试且效力未明时待核",
       "是否有适用的费用约定"] },
   fun parties withdrawn agreed =>
     if parties = established then (withdrawn, withdrawn.and agreed, withdrawn.and agreed.not)
     else (undetermined, undetermined, undetermined)⟩

theorem auction_withdrawal_fee_cases (p w a : FactStatus) :
    withdrawalFees.expected p w a =
      if p ≠ established then (undetermined, undetermined, undetermined)
      else if w = negated then (negated, negated, negated)
      else if a = established then (w, w, negated)
      else if a = negated then (w, negated, w)
      else (w, undetermined, undetermined) := by
  cases p <;> cases w <;> cases a <;> decide

theorem auction_withdrawal_basis_known (p w a : FactStatus) :
    ((withdrawalFees.expected p w a).2.1 = established ∨
     (withdrawalFees.expected p w a).2.2 = established) ↔
      p = established ∧ w = established ∧ a ≠ undetermined := by
  cases p <;> cases w <;> cases a <;> decide

/-- 在许可时段内仍须区分没有撤回与已撤回但费用约定待查。 -/
theorem auction_withdrawal_not_payment (n : Int) (h : n < 0) (a : FactStatus) :
    withdrawalWindow.expected established (some n) = established ∧
    withdrawalFees.expected established negated a = (negated, negated, negated) ∧
    withdrawalFees.expected established established undetermined =
      (established, undetermined, undetermined) :=
  ⟨(auction_withdrawal_strict _ n).1.mpr ⟨rfl, h⟩, by cases a <;> decide, rfl⟩

-- 按法条顺序锁定各模型的主引与辅引。
example :
    [requestScope.reading, mayAsk.reading, bidderOmission.reading, custody.reading,
     delegation.reading, protectedParties.reading, secrecy.reading, principalScope.reading,
     principalDisclosure.reading, withdrawalWindow.reading, withdrawalFees.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [(18,"1",[]), (18,"1",[]), (18,"2",[]), (19,"1",[]), (20,"1",[]),
     (21,"1",[]), (21,"1",[]), (27,"1",[]), (27,"1",[(18,"1")]),
     (29,"1",[]), (29,"1",[])] := rfl

end CnLaw.Semantics.Auction.Entrustment
