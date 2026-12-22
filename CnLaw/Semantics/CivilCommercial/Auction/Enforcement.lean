import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国拍卖法》违法行为与责任分流
2015-04-24 第二次修正施行，第60、62至66条。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html

每次核同一场拍卖、同一行为。转引条文的适用范围由外部确认。
先核触发条件，再独立检查拟处罚金额（整数分）。数额符合不决定是否处罚。
第65条只核首句，第66条不计算返还额。机关名称按原文，现行管辖另核。
-/

namespace CnLaw.Semantics.Auction.Enforcement
open CnLaw CnLaw.Organization

/-- 仅在主体及转引规范适用范围已核实时输出条件判断。 -/
@[legal_model] def withinScope (eligible test : FactStatus) : FactStatus :=
  if eligible = .established then test else .undetermined

/-- 一至五倍的纯数额检验。零基数只作算术比较。 -/
@[legal_model] def multiple (base : Option Nat) (fine : Nat) : FactStatus :=
  match base with
  | none => .undetermined
  | some b => .ofBool (decide (b ≤ fine ∧ fine ≤ 5 * b))

@[legal_model] def unlicensed : LegalModel (FactStatus → FactStatus → FactStatus → Option Nat → Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 60 "1"
        "违反本法第十一条的规定，未经许可从事拍卖业务的，由工商行政管理部门予以取缔，没收违法所得，并可以处违法所得一倍以上五倍以下的罚款。"
     methods := [.literal]
     conclusion := "经营且未经许可触发取缔、没收违法所得及可并处罚款。倍数上下限均含本数。"
     scopeNote := "第一项为共同触发条件，第二项仅比对违法所得与拟罚款。"
     externalFacts := ["适用范围、实际经营、有无许可、违法所得及拟罚款。"] },
   fun eligible trading licensed gains fine =>
     (withinScope eligible (trading.and licensed.not), multiple gains fine)⟩

theorem auction_permit_test (e t l g f) :
    let result := (unlicensed.expected e t l g f).1
    (result = .established ↔ e = .established ∧ t = .established ∧ l = .negated) ∧
    (result = .negated ↔ e = .established ∧ (t = .negated ∨ l = .established)) := by
  simp only [unlicensed]
  cases e <;> cases t <;> cases l <;> decide

/-- 拍卖人及其工作人员均可成为行为人。 -/
@[legal_model, legal_non_action] inductive Insider where
  | house | staff
  deriving DecidableEq, Repr

@[legal_model] def insiders : LegalModel (List Insider) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 62 "1"
        "拍卖人及其工作人员"
     methods := [.literal]
     conclusion := "拍卖人及其工作人员均可成为行为人。"
     scopeNote := "限本条所列范围。"
     externalFacts := ["个案归类另核。"] },
   [.house, .staff]⟩

@[legal_model] def insidersTerms : LegalModel.EnumerationMapping insiders :=
  { entries := [("拍卖人", [.house]), ("工作人员", [.staff])] }

/-- 直接参与和委托他人代为竞买各自足够。 -/
@[legal_model, legal_action] inductive Bid where
  | direct | proxy
  deriving DecidableEq, Repr

@[legal_model] def insideBids : LegalModel (List Bid) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 62 "1"
        "参与竞买或者委托他人代为竞买的"
     methods := [.literal]
     conclusion := "直接参与和委托他人代为竞买各自足够。"
     scopeNote := "限本条所列范围。"
     externalFacts := ["个案归类另核。"] },
   [.direct, .proxy]⟩

@[legal_model] def insideBidsTerms : LegalModel.EnumerationMapping insideBids :=
  { entries := [("参与竞买", [.direct]), ("委托他人代为竞买", [.proxy])] }

/-- 逐主体提供同一次拍卖中的竞买证据。身份不明的记录待核。 -/
@[legal_model] def bidding (forms : List Bid) (facts : Bid → FactStatus) : FactStatus :=
  forms.foldl (fun acc form => acc.or (facts form)) .negated

/-- 警告和可罚指向拍卖人。吊销另看严重情节。 -/
@[legal_model] def inside : LegalModel (FactStatus → (Insider → Bid → FactStatus) → FactStatus → Option Nat → Nat →
    FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 62 "1"
        "拍卖人及其工作人员违反本法第二十二条的规定，参与竞买或者委托他人代为竞买的，由工商行政管理部门对拍卖人给予警告，可以处拍卖佣金一倍以上五倍以下的罚款；情节严重的，吊销营业执照。"
     methods := [.literal]
     conclusion := "任一主体以任一方式竞买即可触发对拍卖人的警告和可罚，严重时吊销。"
     scopeNote := "依次核共同触发、吊销、以拍卖佣金为基数的一至五倍数额。"
     externalFacts := ["主体与适用范围、各主体竞买证据、情节严重性、佣金及拟罚款。"] },
   fun eligible facts serious commission fine =>
     let trigger := withinScope eligible (insiders.expected.foldl
       (fun acc actor => acc.or (bidding insideBids.expected (facts actor))) .negated)
     (trigger, withinScope eligible (trigger.and serious), multiple commission fine)⟩

theorem auction_insider_routes (e facts s c f) :
    let r := inside.expected e facts s c f
    (r.1 = .established ↔ e = .established ∧ ∃ a b, facts a b = .established) ∧
    (r.1 = .negated ↔ e = .established ∧ ∀ a b, facts a b = .negated) := by
  have ha : ∀ p : Insider → Prop, (∃ a, p a) ↔ p .house ∨ p .staff := by
    intro p
    constructor
    · rintro ⟨a,h⟩
      cases a <;> simp [h]
    · rintro (h|h)
      · exact ⟨.house,h⟩
      · exact ⟨.staff,h⟩
  have hb : ∀ p : Bid → Prop, (∃ b, p b) ↔ p .direct ∨ p .proxy := by
    intro p
    constructor
    · rintro ⟨b,h⟩
      cases b <;> simp [h]
    · rintro (h|h)
      · exact ⟨.direct,h⟩
      · exact ⟨.proxy,h⟩
  have ho (x y : FactStatus) : x.or y = .established ↔
      x = .established ∨ y = .established := by cases x <;> cases y <;> decide
  simp only [inside, insiders, insideBids, bidding, List.foldl_cons, List.foldl_nil, withinScope]
  cases e <;> simp only [ha, hb]
  all_goals simp [ho, FactStatus.or_eq_negated_iff]
  constructor
  · rintro ⟨⟨w,x⟩,y,z⟩ a b
    cases a <;> cases b <;> assumption
  · intro h
    exact ⟨⟨h _ _, h _ _⟩, h _ _, h _ _⟩

theorem auction_revocation_test (e facts s c f) :
    let r := inside.expected e facts s c f
    (r.2.1 = .established ↔ r.1 = .established ∧ s = .established) ∧
    (r.2.1 = .negated ↔ e = .established ∧ (r.1 = .negated ∨ s = .negated)) := by
  have h (x : FactStatus) : (x.and s = .established ↔ x = .established ∧ s = .established) ∧
      (x.and s = .negated ↔ x = .negated ∨ s = .negated) := by cases x <;> cases s <;> decide
  cases e
  · exact h (inside.expected .established facts s c f).1 |>.imp id (by simp only [true_and, eq_self] <;> exact id)
  · simp [inside, withinScope]
  · simp [inside, withinScope]

/-- 自己的物品与自己的财产权利均属本条对象。 -/
@[legal_model, legal_non_action] inductive Asset where
  | item | right
  deriving DecidableEq, Repr

@[legal_model] def assets : LegalModel (List Asset) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 63 "1"
        "自己的物品或者财产权利"
     methods := [.literal]
     conclusion := "自己的物品与自己的财产权利均属本条对象。"
     scopeNote := "限本条所列范围。"
     externalFacts := ["个案归类另核。"] },
   [.item, .right]⟩

@[legal_model] def assetsTerms : LegalModel.EnumerationMapping assets :=
  { entries := [("物品", [.item]), ("财产权利", [.right])] }

@[legal_model] def selfSale : LegalModel (FactStatus → FactStatus → (Asset → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 63 "1"
        "违反本法第二十三条的规定，拍卖人在自己组织的拍卖活动中拍卖自己的物品或者财产权利的，由工商行政管理部门没收拍卖所得。"
     methods := [.literal]
     conclusion := "组织该场拍卖且拍卖自有标的才触发没收拍卖所得。"
     scopeNote := "不以最高应价推算所得。"
     externalFacts := ["拍卖人身份与适用范围、是否自己组织、是否拍卖各类自有标的。"] },
   fun eligible organized own => withinScope eligible
     (organized.and (assets.expected.foldl (fun acc a => acc.or (own a)) .negated))⟩

theorem auction_own_asset_test (e o own) :
    let r := selfSale.expected e o own
    (r = .established ↔ e = .established ∧ o = .established ∧
      (own .item = .established ∨ own .right = .established)) ∧
    (r = .negated ↔ e = .established ∧ (o = .negated ∨
      own .item = .negated ∧ own .right = .negated)) := by
  simp only [selfSale, assets, List.foldl_cons, List.foldl_nil]
  generalize own .item = x, own .right = y
  cases e <;> cases o <;> cases x <;> cases y <;> decide

@[legal_model] def principalBids : LegalModel (List Bid) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 64 "1"
        "参与竞买或者委托他人代为竞买的"
     methods := [.literal]
     conclusion := "委托人亲自竞买或委托代买均计入。"
     scopeNote := "限本条所列范围。"
     externalFacts := ["个案归类另核。"] },
   [.direct, .proxy]⟩

@[legal_model] def principalBidsTerms : LegalModel.EnumerationMapping principalBids :=
  { entries := [("参与竞买", [.direct]), ("委托他人代为竞买", [.proxy])] }

@[legal_model] def bidActions : LegalModel (Bid → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := insideBids.reading.source
     methods := [.literal]
     conclusion := "参与竞买是实施竞买，委托代买另含委托成分。"
     scopeNote := "仅分解动作，不据此认定主体。"
     supporting := [⟨principalBids.reading.source, .relatedProvision, "委托人条款同列两种方式。"⟩] },
   fun b => match b with
   | .direct => [.conduct]
   | .proxy => [.assign, .conduct]⟩

@[legal_model] def principal : LegalModel (FactStatus → (Bid → FactStatus) → Option Nat → Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 64 "1"
        "违反本法第三十条的规定，委托人参与竞买或者委托他人代为竞买的，工商行政管理部门可以对委托人处拍卖成交价百分之三十以下的罚款。"
     methods := [.literal]
     conclusion := "委托人违规竞买即可进入可罚判断。以下含本数，以成交价交叉相乘。"
     scopeNote := "第二项仅核上限，不认定成交或决定处罚。"
     externalFacts := ["委托人身份与适用范围、竞买方式、成交价及拟罚款。"] },
   fun eligible facts price fine =>
     (withinScope eligible (bidding principalBids.expected facts), match price with
       | none => .undetermined
       | some p => .ofBool (decide (10 * fine ≤ 3 * p)))⟩

theorem auction_principal_routes (e facts p f) :
    let r := (principal.expected e facts p f).1
    (r = .established ↔ e = .established ∧
      (facts .direct = .established ∨ facts .proxy = .established)) ∧
    (r = .negated ↔ e = .established ∧ facts .direct = .negated ∧ facts .proxy = .negated) := by
  simp only [principal, bidding, principalBids, List.foldl_cons, List.foldl_nil]
  generalize facts .direct = x, facts .proxy = y
  cases e <;> cases x <;> cases y <;> decide

theorem auction_price_ceiling (e facts p f) :
    (principal.expected e facts (some p) f).2 =
      (if 100 * f ≤ 30 * p then .established else .negated) := by
  simp only [principal]
  by_cases h : 10 * f ≤ 3 * p
  · rw [ite_eq_left (by omega)]
    simp [h, FactStatus.ofBool]
  · rw [ite_eq_right (by omega)]
    simp [h, FactStatus.ofBool]

theorem auction_price_neighbors (e facts k) (h : 0 < k) :
    let test := fun f => (principal.expected e facts (some (10 * k)) f).2
    test (3 * k - 1) = .established ∧ test (3 * k) = .established ∧
    test (3 * k + 1) = .negated := by
  simp only [auction_price_ceiling]
  split <;> split <;> split <;> first | omega | decide

/-- 两类串通关系分别为竞买人之间及竞买人与拍卖人之间。 -/
@[legal_model, legal_non_action] inductive Link where
  | peers | mixed
  deriving DecidableEq, Repr

@[legal_model] def links : LegalModel (List Link) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 65 "1"
        "竞买人之间、竞买人与拍卖人之间恶意串通"
     methods := [.literal]
     conclusion := "两类串通关系分别为竞买人之间及竞买人与拍卖人之间。"
     scopeNote := "限本条所列范围。"
     externalFacts := ["个案归类另核。"] },
   [.peers, .mixed]⟩

@[legal_model] def linksTerms : LegalModel.EnumerationMapping links :=
  { entries := [("竞买人之间", [.peers]), ("竞买人与拍卖人之间", [.mixed])] }

@[legal_model] def collusion : LegalModel (FactStatus → (Link → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 65 "1"
        "违反本法第三十七条的规定，竞买人之间、竞买人与拍卖人之间恶意串通，给他人造成损害的，拍卖无效，应当依法承担赔偿责任。"
     methods := [.literal]
     conclusion := "任一所列关系中恶意串通，且因此损害他人，才触发首句的无效和赔偿。"
     scopeNote := "只核两项民事后果的共同条件，不向行政罚款移用损害要件。"
     externalFacts := ["主体及适用范围、各关系中的恶意串通、同一被调查行为致他人损害（与恶意定性分开查明）。"] },
   fun eligible malicious harm => withinScope eligible
     ((links.expected.foldl (fun acc a => acc.or (malicious a)) FactStatus.negated).and harm)⟩

theorem auction_collusion_harm (e malicious h) :
    let r := collusion.expected e malicious h
    (r = .established ↔ e = .established ∧ h = .established ∧
      (malicious .peers = .established ∨ malicious .mixed = .established)) ∧
    (r = .negated ↔ e = .established ∧ (h = .negated ∨
      malicious .peers = .negated ∧ malicious .mixed = .negated)) := by
  simp only [collusion, links, List.foldl_cons, List.foldl_nil]
  generalize malicious .peers = x, malicious .mixed = y
  cases e <;> cases h <;> cases x <;> cases y <;> decide

/-- 按委托人、买受人分别查明收取行为及费率，不拼接两人的事实。 -/
@[legal_model, legal_non_action] inductive Payer where
  | consignor | buyer
  deriving DecidableEq, Repr

@[legal_model] def payers : LegalModel (List Payer) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 66 "1"
        "拍卖人应当将超收部分返还委托人、买受人。"
     methods := [.literal]
     conclusion := "对两类相对人分别核查，不要求同时超收。"
     scopeNote := "不在此确定各方应付的佣金。"
     externalFacts := ["所查款项的支付人。"] },
   [.consignor, .buyer]⟩

@[legal_model] def payerTerms : LegalModel.EnumerationMapping payers :=
  { entries := [("委托人", [.consignor]), ("买受人", [.buyer])] }

@[legal_model] def commissionFine : LegalModel (FactStatus → (Payer → FactStatus) →
    (Payer → FactStatus) → Option Nat → Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 66 "1"
        "违反本法第四章第四节关于佣金比例的规定收取佣金的，拍卖人应当将超收部分返还委托人、买受人。物价管理部门可以对拍卖人处拍卖佣金一倍以上五倍以下的罚款。"
     methods := [.literal]
     conclusion := "实际收取且违反佣金比例规定才进入可罚判断。一至五倍按拍卖佣金比较。"
     scopeNote := "只核行政罚款，超收部分与佣金基数分开。"
     externalFacts := ["拍卖人身份与适用范围、是否实际收取、所用比例是否违规、核定佣金和拟罚款。"] },
   fun eligible received excessive commission fine =>
     (withinScope eligible (payers.expected.foldl (fun acc a =>
        acc.or ((received a).and (excessive a))) .negated), multiple commission fine)⟩

theorem auction_collection_test (e r x c f) :
    let t := (commissionFine.expected e r x c f).1
    (t = .established ↔ e = .established ∧
      ((r .consignor = .established ∧ x .consignor = .established) ∨
       (r .buyer = .established ∧ x .buyer = .established))) ∧
    (t = .negated ↔ e = .established ∧
      (r .consignor = .negated ∨ x .consignor = .negated) ∧
      (r .buyer = .negated ∨ x .buyer = .negated)) := by
  have ho (a b : FactStatus) : a.or b = .established ↔
      a = .established ∨ b = .established := by cases a <;> cases b <;> decide
  have hn (a b : FactStatus) : a.and b = .negated ↔
      a = .negated ∨ b = .negated := by cases a <;> cases b <;> decide
  cases e <;> simp [commissionFine, withinScope, payers, ho, hn,
    FactStatus.or_eq_negated_iff, FactStatus.and_eq_established_iff]

theorem auction_multiple_exact (e t l facts s r x b f) :
    let target : FactStatus := if f < b ∨ 5 * b < f then .negated else .established
    (unlicensed.expected e t l (some b) f).2 = target ∧
    (inside.expected e facts s (some b) f).2.2 = target ∧
    (commissionFine.expected e r x (some b) f).2 = target := by
  simp only [unlicensed, inside, commissionFine, multiple, and_self]
  split
  · simp [show ¬ (b ≤ f ∧ f ≤ 5 * b) by omega, FactStatus.ofBool]
  · simp [show b ≤ f ∧ f ≤ 5 * b by omega, FactStatus.ofBool]

theorem auction_multiple_neighbors (b : Nat) (h : 0 < b) :
    let check := multiple (some b)
    check (b - 1) = .negated ∧ check b = .established ∧ check (b + 1) = .established ∧
    check (5 * b - 1) = .established ∧ check (5 * b) = .established ∧
    check (5 * b + 1) = .negated := by
  have test (f : Nat) : multiple (some b) f = (if f < b ∨ 5 * b < f then .negated else .established) :=
    (auction_multiple_exact .established .established .established (fun _ _ => .negated)
      .negated (fun _ => .negated) (fun _ => .negated) b f).1
  simp only [test]
  repeat first | omega | decide | split

/-- 无证经营且违法所得核为零时，取缔条件仍成立，任何正额都超出倍数区间。
所得未核时则连数额判断也不能确定。 -/
theorem auction_zero_gains (f : Nat) (positive : 0 < f) :
    unlicensed.expected .established .established .negated (some 0) f =
      (.established, .negated) ∧
    unlicensed.expected .established .established .negated none f =
      (.established, .undetermined) := by
  have h : ¬ f ≤ 0 := Nat.not_le.mpr positive
  simp [unlicensed, multiple, h, FactStatus.ofBool]
  <;> rfl

theorem auction_missing_bases (e t l facts s bids r x f) :
    (unlicensed.expected e t l none f).2 = .undetermined ∧
    (inside.expected e facts s none f).2.2 = .undetermined ∧
    (principal.expected e bids none f).2 = .undetermined ∧
    (commissionFine.expected e r x none f).2 = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl⟩

-- 只向委托人收取，但只有买受人的报价比例违规，不能跨人合并。
example : (commissionFine.expected .established
    (fun a => .ofBool (a == .consignor)) (fun a => .ofBool (a == .buyer)) none 1).1 =
    .negated := by decide

example : inside.expected .established (fun a b =>
    if a = .staff ∧ b = .proxy then .established else .undetermined)
    .undetermined none 1 = (.established, .undetermined, .undetermined) := by decide

example : principal.expected .established (fun _ => .established) (some 3) 1 =
    (.established, .negated) := by decide

-- 按条文顺序同时锁定主引及辅引位置。
example :
    let loc := fun p : LawSource.Provision => (p.article, p.paragraph)
    [unlicensed.reading,
     insiders.reading,
     insideBids.reading,
     inside.reading,
     bidActions.reading,
     assets.reading,
     selfSale.reading,
     principalBids.reading,
     principal.reading,
     links.reading,
     collusion.reading,
     payers.reading,
     commissionFine.reading].map
      (fun r => (loc r.source.provision, r.supporting.map (fun s => loc s.source.provision))) =
    [((60, "1"), []),
     ((62, "1"), []),
     ((62, "1"), []),
     ((62, "1"), []),
     ((62, "1"), [(64, "1")]),
     ((63, "1"), []),
     ((63, "1"), []),
     ((64, "1"), []),
     ((64, "1"), []),
     ((65, "1"), []),
     ((65, "1"), []),
     ((66, "1"), []),
     ((66, "1"), [])] := rfl

end CnLaw.Semantics.Auction.Enforcement
