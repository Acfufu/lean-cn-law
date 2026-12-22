import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import Init.Omega

/-!
# 工会经费支付令的受理、管辖与无异议部分

工会法司法解释第3至5条，法释〔2003〕11号，法释〔2020〕17号修正并重新公布，
语料版本2020年12月29日，修正文本自2021年1月1日起施行。
见 corpus/trade_union_law_interp.md。原引工会法第43条照录。
2021年修正的工会法自2022年1月1日起施行，支付令规定见第44条。
新旧条文衔接与主体范围另核，不将解释第5条自动扩展至社会组织。
-/

namespace CnLaw.Semantics.TradeUnions.UndisputedFunds

open CnLaw CnLaw.Organization

@[legal_model] def jurisdiction : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "trade_union_law_interp", "2020-12-29", .ordinary 3, "1"⟩
                 quotation := "基层工会或者上级工会依照工会法第四十三条规定向人民法院申请支付令的，由被申请人所在地的基层人民法院管辖。" }
     methods := [.literal]
     conclusion := "基层或上级工会提出本条支付令申请时，管辖法院为被申请人所在地的基层法院。"
     scopeNote := "限按本条提出的支付令申请。普通诉讼管辖另核。"
     externalFacts := ["基层或上级工会提出适格申请、法院层级、是否位于被申请人所在地。"] },
   fun application basic localCourt => (application.and (basic.and localCourt))⟩

theorem jurisdiction_iff (application basic localCourt : FactStatus) :
    (jurisdiction.expected application basic localCourt = .established ↔
      (application = .established ∧ (basic = .established ∧ localCourt = .established))) ∧
    (jurisdiction.expected application basic localCourt = .negated ↔
      (application = .negated ∨ (basic = .negated ∨ localCourt = .negated))) := by
  cases application <;> cases basic <;> cases localCourt <;> decide

/-- 仅计算有金额异议时已核定的正数无异议部分。缺值、矛盾或无余额不输出金额。 -/
@[legal_model] def remainder (total contested : Option Nat) : Option Nat :=
  match total, contested with
  | some n, some k => if 0 < k ∧ k < n then some (n - k) else none
  | _, _ => none

/-- 第4条按同一笔申请核实金额，单位为分。第一项为先行征询义务，第二项为本款可核算的发令额。 -/
@[legal_model] def order : LegalModel
    (FactStatus → FactStatus → FactStatus → Option Nat → Option Nat → FactStatus × Option Nat) :=
  ⟨{ source := { provision := ⟨.registered "trade_union_law_interp", "2020-12-29", .ordinary 4, "1"⟩
                 quotation := "人民法院根据工会法第四十三条的规定受理工会提出的拨缴工会经费的支付令申请后，应当先行征询被申请人的意见。被申请人仅对应拨缴经费数额有异议的，人民法院应当就无异议部分的工会经费数额发出支付令。" }
     methods := [.literal]
     conclusion := "法院受理后应先征询被申请人的意见。仅对金额有异议时，应就无异议部分发令。"
     scopeNote := "未征询或异议范围不明时不计算。完全没有异议、对义务本身有异议等情形的处理另核。"
     assumptions := ["同一笔金额可分割，已核定争议额之外的部分均无异议。只输出有正数余额的部分异议路径。"]
     externalFacts := ["受理、已经征询、异议仅及金额、申请总额和异议额。"] },
   fun accepted consulted onlyAmount total contested =>
     (accepted, if accepted.and (consulted.and onlyAmount) = .established
       then remainder total contested else none)⟩

theorem remainder_iff (total disputed : Option Nat) (x : Nat) :
    remainder total disputed = some x ↔
      ∃ n k, total = some n ∧ disputed = some k ∧ 0 < k ∧ k < n ∧ x + k = n := by
  cases total <;> cases disputed <;> simp [remainder]
  omega

theorem consultation (a c o : FactStatus) (n k : Option Nat) :
    (order.expected a c o n k).1 = a := rfl

theorem partial_order_iff (a c o : FactStatus) (n k : Option Nat) (x : Nat) :
    (order.expected a c o n k).2 = some x ↔
      a = .established ∧ c = .established ∧ o = .established ∧
      ∃ t d, n = some t ∧ k = some d ∧ 0 < d ∧ d < t ∧ x + d = t := by
  simp only [order, FactStatus.and_eq_established_iff]
  split
  · rename_i h
    simp [h.1, h.2.1, h.2.2, remainder_iff]
  · rename_i h
    constructor
    · intro e
      cases e
    · intro e
      exact (h ⟨e.1, e.2.1, e.2.2.1⟩).elim

theorem invalid_or_empty (a c o : FactStatus) (n k : Nat) (h : k = 0 ∨ n ≤ k) :
    (order.expected a c o (some n) (some k)).2 = none := by
  have hn : ¬(0 < k ∧ k < n) := by omega
  simp [order, remainder, hn]

theorem missing_amount (a c o : FactStatus) (v : Option Nat) :
    (order.expected a c o none v).2 = none ∧
    (order.expected a c o v none).2 = none := by
  cases v <;> simp [order, remainder]

theorem one_fen_left (k : Nat) (h : 0 < k) :
    (order.expected .established .established .established (some (k + 1)) (some k)).2 =
      some 1 := by
  exact (partial_order_iff ..).mpr
    ⟨rfl, rfl, rfl, k + 1, k, rfl, rfl, h, by omega, by omega⟩

theorem no_bypass (a o : FactStatus) (n k : Option Nat) :
    (order.expected a .undetermined o n k).2 = none := by
  cases a <;> cases o <;> rfl

/-- 按同一上级工会请求检查。第二项只给出允许基层工会共同参加的权限。 -/
@[legal_model] def participation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "trade_union_law_interp", "2020-12-29", .ordinary 5, "1"⟩
                 quotation := "根据工会法第四十三条和民事诉讼法的有关规定，上级工会向人民法院申请支付令或者提起诉讼，要求企业、事业单位拨缴工会经费的，人民法院应当受理。基层工会要求参加诉讼的，人民法院可以准许其作为共同申请人或者共同原告参加诉讼。" }
     methods := [.literal]
     conclusion := "上级工会申请支付令或起诉要求企业、事业单位拨缴经费，法院应受理。基层工会申请参加，可以准许其共同参加。"
     scopeNote := "支付令对应共同申请人，诉讼对应共同原告。不以有权准许推定已参加。"
     externalFacts := ["上级工会要求企业或事业单位拨缴经费、申请支付令、提起诉讼、基层工会要求参加。"] },
   fun higher petition suit request => ((higher.and (petition.or suit)), ((higher.and (petition.or suit)).and request))⟩

theorem participation_iff (higher petition suit request : FactStatus) :
    ((participation.expected higher petition suit request).1 = .established ↔
      (higher = .established ∧ (petition = .established ∨ suit = .established))) ∧
    ((participation.expected higher petition suit request).1 = .negated ↔
      (higher = .negated ∨ (petition = .negated ∧ suit = .negated))) ∧
    ((participation.expected higher petition suit request).2 = .established ↔
      ((higher = .established ∧ (petition = .established ∨ suit = .established)) ∧ request = .established)) ∧
    ((participation.expected higher petition suit request).2 = .negated ↔
      ((higher = .negated ∨ (petition = .negated ∧ suit = .negated)) ∨ request = .negated)) := by
  simp only [participation, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    iff_self, and_self]

theorem provision_locations :
    [jurisdiction.provision, order.provision, participation.provision].map
      (fun p => (p.article, p.paragraph)) =
    [(.ordinary 3, "1"), (.ordinary 4, "1"), (.ordinary 5, "1")] := by decide

end CnLaw.Semantics.TradeUnions.UndisputedFunds
