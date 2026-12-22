import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》应价、再拍与交付（2015-04-24 第二次修正）
第31、32、36、38至40条。先核委托人移交，再分辨竞买人、单次应价和买受人，
最后分查未付款、实际再拍、取得与受领。各判断针对同一标的，金额为整数分。
除身份判断外，各接口按所述角色分别使用。角色未核实时不能把条件判断当作个案结论。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html
-/

namespace CnLaw.Semantics.Auction.BidAndResale
open CnLaw CnLaw.Organization

@[legal_model] def transfer : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 31 "1"
       "按照约定由委托人移交拍卖标的的，拍卖成交后，委托人应当将拍卖标的移交给买受人。"
     methods := [.literal]
     conclusion := "约定由委托人移交且已成交，才触发委托人向买受人移交的义务。"
     scopeNote := "只核义务发生，不判断已否履行。"
     externalFacts := ["约定的移交主体、是否已成交。"] },
   fun assigned sold => assigned.and sold⟩

theorem auction_transfer_trigger (x y : FactStatus) :
    (transfer.expected x y = .established ↔ x = .established ∧ y = .established) ∧
    (transfer.expected x y = .negated ↔ x = .negated ∨ y = .negated) := by
  cases x <;> cases y <;> decide

/-- 参加竞购者的法定类别，按所查主体分别核定。 -/
@[legal_model, legal_non_action] inductive Participant where
  | citizen | legalPerson | otherOrganization
  deriving DecidableEq, Repr

@[legal_model] def categories : LegalModel (List Participant) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 32 "1"
       "公民、法人或者其他组织"
     methods := [.literal]
     conclusion := "三类主体中任一类即可。"
     scopeNote := "只列主体类别，另核是否参加竞购。"
     externalFacts := ["主体的法律性质。"] },
   [.citizen, .legalPerson, .otherOrganization]⟩

@[legal_model] def categoryTerms : LegalModel.EnumerationMapping categories :=
  { entries := [("公民", [.citizen]), ("法人", [.legalPerson]), ("其他组织", [.otherOrganization])] }

@[legal_model] def bidder : LegalModel (Option (Option Participant) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 32 "1"
       "竞买人是指参加竞购拍卖标的的公民、法人或者其他组织。"
     supporting := [⟨categories.reading.source, .relatedProvision, "沿用该款明列范围。"⟩]
     methods := [.literal]
     conclusion := "参加竞购与属于明列主体范围须同时成立。"
     scopeNote := "不核特定标的买卖条件。"
     externalFacts := ["主体类别及实际参与情况。外层缺值指类别未核或证据冲突，内层缺值指已确认不属三类。"] },
   fun kind joined =>
     joined.and (match kind with
       | none => .undetermined
       | some none => .negated
       | some (some k) => FactStatus.ofBool (categories.expected.contains k))⟩

theorem auction_bidder_scope (k : Participant) (j : FactStatus) :
    bidder.expected (some (some k)) j = j ∧
    bidder.expected (some none) j = .negated ∧
    bidder.expected none j = (if j = .negated then .negated else .undetermined) := by
  cases k <;> cases j <;> decide

/-- 对已作出的应价，分别记录作出时禁止撤回和所查后续应价是否使其失去约束力。 -/
@[legal_model] structure BidEffect where
  withdrawalBarred : FactStatus
  releasedByOffer : FactStatus

@[legal_model] def offer : LegalModel (Nat → Nat → FactStatus → BidEffect) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 36 "1"
       "竞买人一经应价，不得撤回，当其他竞买人有更高应价时，其应价即丧失约束力。"
     methods := [.literal]
     conclusion := "禁止撤回自应价时发生。所查后续应价须出自他人且严格更高才能解除原应价的约束。"
     scopeNote := "逐对应价比较，单次未触发不排除另有更高应价。"
     externalFacts := ["两次已核应价金额及后者是否来自其他竞买人。"] },
   fun first later other =>
     ⟨.established, if first < later then other else .negated⟩⟩

theorem auction_offer_effect (a b : Nat) (other : FactStatus) :
    (offer.expected a b other).withdrawalBarred = .established ∧
    ((offer.expected a b other).releasedByOffer = .established ↔ other = .established ∧ b > a) ∧
    ((offer.expected a b other).releasedByOffer = .negated ↔ other = .negated ∨ b ≤ a) := by
  simp only [offer]
  split <;> cases other <;> simp_all <;> omega

theorem auction_offer_neighbors (n : Nat) (who : FactStatus) :
    (offer.expected (n+1) n who).releasedByOffer = .negated ∧
    (offer.expected n n who).releasedByOffer = .negated ∧
    (offer.expected n (n+1) who).releasedByOffer = who := by
  simp [offer] <;> omega

@[legal_model] def buyer : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 38 "1"
       "买受人是指以最高应价购得拍卖标的的竞买人。"
     methods := [.literal]
     conclusion := "竞买人须以最高应价实际购得标的，单有最高报价不足。"
     scopeNote := "只核身份，不由报价推断成交。"
     externalFacts := ["竞买人身份、是否以最高应价购得。"] },
   fun isBidder acquiredAtTop => isBidder.and acquiredAtTop⟩

theorem auction_buyer_scope (x y : FactStatus) :
    (buyer.expected x y = .established ↔ x = .established ∧ y = .established) ∧
    (buyer.expected x y = .negated ↔ x = .negated ∨ y = .negated) := by
  cases x <;> cases y <;> decide

/-- 最高报价者尚未购得时，不能仅以竞买人身份认定买受人。 -/
theorem auction_participant_to_buyer (k : Participant) (j acquired : FactStatus) :
    (buyer.expected (bidder.expected (some (some k)) j) acquired = .established ↔
      j = .established ∧ acquired = .established) ∧
    buyer.expected (bidder.expected (some (some k)) j) .negated = .negated := by
  rw [(auction_bidder_scope k j).1, (auction_buyer_scope j acquired).1]
  exact ⟨Iff.rfl, (auction_buyer_scope j .negated).2.mpr (.inr rfl)⟩

/-- 未按约付款时的两条路径。各字段表示该路径的明文条件，不表示已选择或已执行。 -/
@[legal_model] structure DefaultRoutes where
  paymentDue : FactStatus
  breachRoute : FactStatus
  resaleRoute : FactStatus

@[legal_model] def payment : LegalModel (FactStatus → FactStatus → DefaultRoutes) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 39 "1"
       "买受人应当按照约定支付拍卖标的的价款，未按照约定支付价款的，应当承担违约责任，或者由拍卖人征得委托人的同意，将拍卖标的再行拍卖。"
     methods := [.literal]
     conclusion := "买受人应按约付款。未按约付款引出违约责任路径，拍卖人再拍还须征得委托人同意。"
     scopeNote := "针对已确定的买受人，不裁断救济竞合。"
     externalFacts := ["未按约付款、拍卖人是否已征得委托人同意。"] },
   fun failed consent => ⟨.established, failed, failed.and consent⟩⟩

theorem auction_default_routes (f c : FactStatus) :
    (payment.expected f c).paymentDue = .established ∧
    (payment.expected f c).breachRoute = f ∧
    ((payment.expected f c).resaleRoute = .established ↔ f = .established ∧ c = .established) ∧
    ((payment.expected f c).resaleRoute = .negated ↔ f = .negated ∨ c = .negated) := by
  cases f <;> cases c <;> decide

/-- 再拍事实与再拍价格分开。无可比价格时仍能判断首次佣金负担。 -/
@[legal_model] structure ResaleEffect where
  bothFirstCommissions : FactStatus
  shortfallDue : FactStatus

@[legal_model] def resale : LegalModel (FactStatus → Option (Nat × Nat) → ResaleEffect) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 39 "2"
       "拍卖标的再行拍卖的，原买受人应当支付第一次拍卖中本人及委托人应当支付的佣金。再行拍卖的价款低于原拍卖价款的，原买受人应当补足差额。"
     methods := [.literal]
     conclusion := "原买受人承担首次双方佣金以实际再拍为条件，补差还要求再拍价严格较低。"
     scopeNote := "仅核本条再拍。价格对指首次及本次再拍成交价，若与再拍事实相冲突则两项待核。"
     externalFacts := ["是否实际再拍、可核定的两次成交价。"] },
   fun occurred prices =>
     match prices with
     | none => ⟨occurred, occurred.and .undetermined⟩
     | some (original, next) =>
       if occurred = .established then
         ⟨.established, if next < original then .established else .negated⟩
       else ⟨.undetermined, .undetermined⟩⟩

theorem auction_resale_missing (r : FactStatus) :
    (resale.expected r none).bothFirstCommissions = r ∧
    (resale.expected r none).shortfallDue =
      (if r = .negated then .negated else .undetermined) := by
  cases r <;> decide

theorem auction_resale_unconfirmed (r : FactStatus) (h : r ≠ .established) (a b : Nat) :
    (resale.expected r (some (a,b))).bothFirstCommissions = .undetermined ∧
    (resale.expected r (some (a,b))).shortfallDue = .undetermined := by
  simp [resale, h]

theorem auction_resale_duties (a b : Nat) :
    (resale.expected .established (some (a,b))).bothFirstCommissions = .established ∧
    ((resale.expected .established (some (a,b))).shortfallDue = .established ↔ b < a) ∧
    ((resale.expected .established (some (a,b))).shortfallDue = .negated ↔ a ≤ b) := by
  simp [resale] <;> omega

@[legal_model] def difference : LegalModel (Nat → Nat → Nat) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 39 "2"
       "再行拍卖的价款低于原拍卖价款的，原买受人应当补足差额。"
     methods := [.literal]
     conclusion := "按首次价格减再拍价计算，非低价时补差额为零。"
     scopeNote := "只算已再拍且两价已核的差额，不含佣金。"
     externalFacts := ["首次与再拍成交价。"] },
   fun original next => original - next⟩

theorem auction_shortfall_exact (a b : Nat) :
    difference.expected a b + b = max a b ∧
    (difference.expected a b > 0 ↔
      (resale.expected .established (some (a,b))).shortfallDue = .established) := by
  rw [(auction_resale_duties a b).2.1]
  simp only [difference]
  omega

theorem auction_shortfall_neighbors (n : Nat) :
    difference.expected (n+1) n = 1 ∧ difference.expected n n = 0 ∧
    difference.expected n (n+1) = 0 := by
  simp [difference]

/-- 买受人可提出请求的对象。 -/
@[legal_model, legal_non_action] inductive Respondent where
  | auctioneer | consignor
  deriving DecidableEq, Repr

@[legal_model] def targets : LegalModel (List Respondent) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 40 "1"
       "拍卖人或者委托人"
     methods := [.literal]
     conclusion := "请求对象可为拍卖人或委托人。"
     scopeNote := "不推定连带责任。"
     externalFacts := ["须核实实际角色。"] },
   [.auctioneer, .consignor]⟩

@[legal_model] def targetTerms : LegalModel.EnumerationMapping targets :=
  { entries := [("拍卖人", [.auctioneer]), ("委托人", [.consignor])] }

@[legal_model] def claim : LegalModel (FactStatus → Respondent → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 40 "1"
       "买受人未能按照约定取得拍卖标的的，有权要求拍卖人或者委托人承担违约责任。"
     supporting := [⟨targets.reading.source, .relatedProvision, "沿用该款明列范围。"⟩]
     methods := [.literal]
     conclusion := "未能按约取得时，买受人可向列明对象要求承担违约责任。"
     scopeNote := "判断请求权，不判最终责任。"
     externalFacts := ["买受人未能按约取得的事实及拟请求对象。"] },
   fun failed party => if party ∈ targets.expected then failed else .undetermined⟩

@[legal_model] def storage : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 40 "2"
       "买受人未按照约定受领拍卖标的的，应当支付由此产生的保管费用。"
     methods := [.literal]
     conclusion := "买受人未按约受领且所查保管费用由此产生时负担该费用。"
     scopeNote := "逐笔核费，不以未取得推定未受领。"
     externalFacts := ["未按约受领、该笔费用的因果归属。"] },
   fun missed caused => missed.and caused⟩

theorem auction_storage_causation (x y : FactStatus) :
    (storage.expected x y = .established ↔ x = .established ∧ y = .established) ∧
    (storage.expected x y = .negated ↔ x = .negated ∨ y = .negated) := by
  cases x <;> cases y <;> decide

theorem auction_claim_independent (f m c : FactStatus) (p : Respondent) :
    claim.expected f p = f ∧
    (storage.expected m c = .undetermined ↔
      (m = .undetermined ∧ c ≠ .negated) ∨ (c = .undetermined ∧ m ≠ .negated)) := by
  cases p <;> cases f <;> cases m <;> cases c <;> decide

example : (payment.expected .established .undetermined).resaleRoute = .undetermined ∧
    (payment.expected .established .undetermined).breachRoute = .established := by decide

/-- 同一标的首次拍卖的个案。再拍是否属于本条情形须另核，不能从同意直接推出。 -/
@[legal_model] structure BuyerCase where
  isBidder : FactStatus
  acquiredAtTop : FactStatus
  failedPayment : FactStatus
  consent : FactStatus
  resold : FactStatus
  prices : Option (Nat × Nat)
  failedToObtain : FactStatus
  missedReceipt : FactStatus
  causedExpense : FactStatus

/-- 身份已核后的各项条件判断，不以其中一项替代另一项。 -/
@[legal_model] structure BuyerReview where
  routes : DefaultRoutes
  resaleDuties : ResaleEffect
  demand : Respondent → FactStatus
  storageDue : FactStatus

@[legal_model] def review : LegalModel (BuyerCase → Option BuyerReview) :=
  ⟨{ source := buyer.reading.source
     supporting := [
       ⟨payment.reading.source, .relatedProvision, "买受人的付款义务与未付款路径。"⟩,
       ⟨resale.reading.source, .relatedProvision, "再拍时的原买受人负担。"⟩,
       ⟨claim.reading.source, .relatedProvision, "未能取得时的请求权。"⟩,
       ⟨storage.reading.source, .relatedProvision, "未按约受领的保管费用。"⟩]
     methods := [.literal, .systematic]
     conclusion := "后两条均以买受人身份为基础，先核竞买人是否以最高应价购得，再逐项核对条件。"
     scopeNote := "购得指拍卖成交，区别于实际取得。身份不成立或未明时不作个案判断，不能据此免责。"
     externalFacts := ["首次竞买及购得情况、付款、同意、再拍及价格、取得与受领、费用因果关系。"] },
   fun x =>
     if buyer.expected x.isBidder x.acquiredAtTop = .established then
       some ⟨payment.expected x.failedPayment x.consent, resale.expected x.resold x.prices,
         claim.expected x.failedToObtain, storage.expected x.missedReceipt x.causedExpense⟩
     else none⟩

theorem auction_review_unresolved (x : BuyerCase) :
    review.expected x = none ↔
      x.isBidder ≠ .established ∨ x.acquiredAtTop ≠ .established := by
  simp only [review, (auction_buyer_scope _ _).1]
  split <;> simp_all <;> grind

theorem auction_review_routes (x : BuyerCase)
    (h : x.isBidder = .established) (k : x.acquiredAtTop = .established) :
    review.expected x = some ⟨payment.expected x.failedPayment x.consent,
      resale.expected x.resold x.prices, claim.expected x.failedToObtain,
      storage.expected x.missedReceipt x.causedExpense⟩ := by
  simp [review, h, k, (auction_buyer_scope _ _).1]

-- 按正文顺序固定主引及辅引位置。
example :
    let pos := fun (t : LawSource.SourceText) => (t.provision.article, t.provision.paragraph)
    (pos transfer.reading.source, transfer.reading.supporting.map (fun e => pos e.source)) =
      ((31, "1"), []) ∧
    (pos categories.reading.source, categories.reading.supporting.map (fun e => pos e.source)) =
      ((32, "1"), []) ∧
    (pos bidder.reading.source, bidder.reading.supporting.map (fun e => pos e.source)) =
      ((32, "1"), [(32, "1")]) ∧
    (pos offer.reading.source, offer.reading.supporting.map (fun e => pos e.source)) =
      ((36, "1"), []) ∧
    (pos buyer.reading.source, buyer.reading.supporting.map (fun e => pos e.source)) =
      ((38, "1"), []) ∧
    (pos review.reading.source, review.reading.supporting.map (fun e => pos e.source)) =
      ((38, "1"), [(39, "1"), (39, "2"), (40, "1"), (40, "2")]) ∧
    (pos payment.reading.source, payment.reading.supporting.map (fun e => pos e.source)) =
      ((39, "1"), []) ∧
    (pos resale.reading.source, resale.reading.supporting.map (fun e => pos e.source)) =
      ((39, "2"), []) ∧
    (pos difference.reading.source, difference.reading.supporting.map (fun e => pos e.source)) =
      ((39, "2"), []) ∧
    (pos targets.reading.source, targets.reading.supporting.map (fun e => pos e.source)) =
      ((40, "1"), []) ∧
    (pos claim.reading.source, claim.reading.supporting.map (fun e => pos e.source)) =
      ((40, "1"), [(40, "1")]) ∧
    (pos storage.reading.source, storage.reading.supporting.map (fun e => pos e.source)) =
      ((40, "2"), []) := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end CnLaw.Semantics.Auction.BidAndResale
