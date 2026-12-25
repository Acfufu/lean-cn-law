import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》拍卖当事人行为规则与法律责任

2015 年 4 月 24 日第二次修正，原文取自 `corpus/auction_law.md`。
覆盖第 21 至 24、30、31、37、39、40、60、62 至 65 条：身份保密、拍卖人及
其工作人员竞买禁止、拍卖人自拍自有物禁止、价款交付与标的移交、委托人竞买
禁止、约定由委托人移交、恶意串通禁止、买受人违约与再拍卖、买受人救济与
保管费，以及无证经营、违法竞买、自拍自有物、委托人竞买、恶意串通的行政
责任与民事后果。

零 `sorry`、`admit`、`native_decide`、自定义 `axiom`；公理仅标准逻辑公理。
-/

namespace CnLaw.Semantics.AuctionConductLiability

open CnLaw
open CnLaw.LegalModel
open CnLaw.LawSource
open CnLaw.Organization

/-! ## 法源 -/

@[legal_source] def art21Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 21, "1"⟩
  quotation := "委托人、买受人要求对其身份保密的，拍卖人应当为其保密。"

@[legal_source] def art22Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 22, "1"⟩
  quotation := "拍卖人及其工作人员不得以竞买人的身份参与自己组织的拍卖活动，并不得委托他人代为竞买。"

@[legal_source] def art23Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 23, "1"⟩
  quotation := "拍卖人不得在自己组织的拍卖活动中拍卖自己的物品或者财产权利。"

@[legal_source] def art24Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 24, "1"⟩
  quotation := "拍卖成交后，拍卖人应当按照约定向委托人交付拍卖标的的价款，并按照约定将拍卖标的移交给买受人。"

@[legal_source] def art30Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 30, "1"⟩
  quotation := "委托人不得参与竞买，也不得委托他人代为竞买。"

@[legal_source] def art31Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 31, "1"⟩
  quotation := "按照约定由委托人移交拍卖标的的，拍卖成交后，委托人应当将拍卖标的移交给买受人。"

@[legal_source] def art37Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 37, "1"⟩
  quotation := "竞买人之间、竞买人与拍卖人之间不得恶意串通，损害他人利益。"

@[legal_source] def art39p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 39, "1"⟩
  quotation := "买受人应当按照约定支付拍卖标的的价款，未按照约定支付价款的，应当承担违约责任，或者由拍卖人征得委托人的同意，将拍卖标的再行拍卖。"

@[legal_source] def art39p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 39, "2"⟩
  quotation := "拍卖标的再行拍卖的，原买受人应当支付第一次拍卖中本人及委托人应当支付的佣金。再行拍卖的价款低于原拍卖价款的，原买受人应当补足差额。"

@[legal_source] def art40p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 40, "1"⟩
  quotation := "买受人未能按照约定取得拍卖标的的，有权要求拍卖人或者委托人承担违约责任。"

@[legal_source] def art40p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 40, "2"⟩
  quotation := "买受人未按照约定受领拍卖标的的，应当支付由此产生的保管费用。"

@[legal_source] def art60Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 60, "1"⟩
  quotation := "违反本法第十一条的规定，未经许可从事拍卖业务的，由工商行政管理部门予以取缔，没收违法所得，并可以处违法所得一倍以上五倍以下的罚款。"

@[legal_source] def art62Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 62, "1"⟩
  quotation := "拍卖人及其工作人员违反本法第二十二条的规定，参与竞买或者委托他人代为竞买的，由工商行政管理部门对拍卖人给予警告，可以处拍卖佣金一倍以上五倍以下的罚款；情节严重的，吊销营业执照。"

@[legal_source] def art63Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 63, "1"⟩
  quotation := "违反本法第二十三条的规定，拍卖人在自己组织的拍卖活动中拍卖自己的物品或者财产权利的，由工商行政管理部门没收拍卖所得。"

@[legal_source] def art64Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 64, "1"⟩
  quotation := "违反本法第三十条的规定，委托人参与竞买或者委托他人代为竞买的，工商行政管理部门可以对委托人处拍卖成交价百分之三十以下的罚款。"

@[legal_source] def art65Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 65, "1"⟩
  quotation := "违反本法第三十七条的规定，竞买人之间、竞买人与拍卖人之间恶意串通，给他人造成损害的，拍卖无效，应当依法承担赔偿责任。由工商行政管理部门对参与恶意串通的竞买人处最高应价百分之十以上百分之三十以下的罚款；对参与恶意串通的拍卖人处最高应价百分之十以上百分之五十以下的罚款。"

/-! ## 共同引理 -/

@[legal_auxiliary "三值析取成立的充要条件，用于合并禁止事由与救济选择"]
theorem or_eq_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> simp [FactStatus.or]

/-! ## 第 21 条 身份保密 -/

@[legal_model] def confidentialityDuty (requested : FactStatus) : FactStatus := requested

theorem confidentialityDuty_iff (r : FactStatus) :
    confidentialityDuty r = .established ↔ r = .established := Iff.rfl

/-- 要求保密且拍卖人披露身份的，保密义务被违反。 -/
@[legal_model] def confidentialityBreach (requested disclosed : FactStatus) : FactStatus :=
  requested.and disclosed

theorem confidentialityBreach_iff (r d : FactStatus) :
    confidentialityBreach r d = .established ↔
      r = .established ∧ d = .established := by
  unfold confidentialityBreach
  cases r <;> cases d <;> simp [FactStatus.and]

/-! ## 第 22 条 拍卖人及其工作人员竞买禁止 -/

/-- 以竞买人身份参与自己组织的拍卖，或委托他人代为竞买，二者有一即落入禁止。 -/
@[legal_model] def auctioneerBidProhibition (personal proxy : FactStatus) : FactStatus :=
  personal.or proxy

theorem auctioneerBidProhibition_iff (p q : FactStatus) :
    auctioneerBidProhibition p q = .established ↔
      p = .established ∨ q = .established := by
  unfold auctioneerBidProhibition
  exact or_eq_established_iff p q

/-! ## 第 23 条 拍卖人自拍自有物禁止 -/

@[legal_model] def auctioneerSelfSale (ownProperty : FactStatus) : FactStatus := ownProperty

theorem auctioneerSelfSale_iff (o : FactStatus) :
    auctioneerSelfSale o = .established ↔ o = .established := Iff.rfl

/-! ## 第 24 条 成交后交付价款与移交标的 -/

@[legal_model] def priceHandoverDuty (sold agreed paidOver : FactStatus) : FactStatus :=
  sold.and (agreed.and paidOver.not)

theorem priceHandoverDuty_iff (s a p : FactStatus) :
    priceHandoverDuty s a p = .established ↔
      s = .established ∧ a = .established ∧ p = .negated := by
  unfold priceHandoverDuty
  cases s <;> cases a <;> cases p <;> simp [FactStatus.and, FactStatus.not]

@[legal_model] def itemHandoverDuty (sold agreed handedOver : FactStatus) : FactStatus :=
  sold.and (agreed.and handedOver.not)

theorem itemHandoverDuty_iff (s a h : FactStatus) :
    itemHandoverDuty s a h = .established ↔
      s = .established ∧ a = .established ∧ h = .negated := by
  unfold itemHandoverDuty
  cases s <;> cases a <;> cases h <;> simp [FactStatus.and, FactStatus.not]

/-- 价款交付与标的移交两项义务，违反其中任一项即构成交付义务违反。 -/
@[legal_model] def auctioneerDutiesBreach (sold : FactStatus)
    (agreedPrice : FactStatus) (paidOver : FactStatus)
    (agreedItem : FactStatus) (handedOver : FactStatus) : FactStatus :=
  (priceHandoverDuty sold agreedPrice paidOver).or
    (itemHandoverDuty sold agreedItem handedOver)

theorem auctioneerDutiesBreach_iff (sold ap po ai ho : FactStatus) :
    auctioneerDutiesBreach sold ap po ai ho = .established ↔
      (sold = .established ∧ ap = .established ∧ po = .negated) ∨
      (sold = .established ∧ ai = .established ∧ ho = .negated) := by
  unfold auctioneerDutiesBreach
  rw [or_eq_established_iff, priceHandoverDuty_iff, itemHandoverDuty_iff]

/-! ## 第 30 条 委托人竞买禁止 -/

@[legal_model] def principalBidProhibition (personal proxy : FactStatus) : FactStatus :=
  personal.or proxy

theorem principalBidProhibition_iff (p q : FactStatus) :
    principalBidProhibition p q = .established ↔
      p = .established ∨ q = .established := by
  unfold principalBidProhibition
  exact or_eq_established_iff p q

/-! ## 第 31 条 约定由委托人移交标的 -/

@[legal_model] def principalItemHandover (agreed sold handedOver : FactStatus) : FactStatus :=
  agreed.and (sold.and handedOver.not)

theorem principalItemHandover_iff (a s h : FactStatus) :
    principalItemHandover a s h = .established ↔
      a = .established ∧ s = .established ∧ h = .negated := by
  unfold principalItemHandover
  cases a <;> cases s <;> cases h <;> simp [FactStatus.and, FactStatus.not]

/-! ## 第 37 条 恶意串通禁止 -/

/-- 恶意串通并损害他人利益；第 65 条以同一要件作为无效与罚款的前提。 -/
@[legal_model] def maliciousCollusion (collusion harm : FactStatus) : FactStatus :=
  collusion.and harm

theorem maliciousCollusion_iff (c h : FactStatus) :
    maliciousCollusion c h = .established ↔
      c = .established ∧ h = .established := by
  unfold maliciousCollusion
  cases c <;> cases h <;> simp [FactStatus.and]

/-! ## 第 39 条 买受人付款违约与再拍卖 -/

/-- 成交后未按照约定支付价款。约定与付款均为待查事实。 -/
@[legal_model] def buyerPaymentBreach (sold agreedPrice paidAsAgreed : FactStatus) : FactStatus :=
  sold.and (agreedPrice.and paidAsAgreed.not)

theorem buyerPaymentBreach_iff (sold ap paid : FactStatus) :
    buyerPaymentBreach sold ap paid = .established ↔
      sold = .established ∧ ap = .established ∧ paid = .negated := by
  unfold buyerPaymentBreach
  cases sold <;> cases ap <;> cases paid <;> simp [FactStatus.and, FactStatus.not]

/-- 再行拍卖须以原买受人违约并经委托人同意为前提。 -/
@[legal_model] def resalePermitted (defaulted consent : FactStatus) : FactStatus :=
  defaulted.and consent

theorem resalePermitted_iff (d c : FactStatus) :
    resalePermitted d c = .established ↔
      d = .established ∧ c = .established := by
  unfold resalePermitted
  cases d <;> cases c <;> simp [FactStatus.and]

theorem resalePermitted_default (d c : FactStatus)
    (h : resalePermitted d c = .established) : d = .established :=
  ((resalePermitted_iff d c).mp h).1

/-- 违约已定时，再拍卖许可与委托人同意的三态逐一相同：
同意、待查、不同意分别对应许可、待定、不许可，不把待查折为拒绝。 -/
theorem resalePermitted_default_states (d : FactStatus) (hd : d = .established) :
    resalePermitted d .established = .established ∧
    resalePermitted d .undetermined = .undetermined ∧
    resalePermitted d .negated = .negated := by
  subst d
  decide

/-- 违约已定时，同意三态原样传递为再拍卖许可；待定不等于否定。 -/
theorem resalePermitted_default_eq (c : FactStatus) :
    resalePermitted .established c = c := by
  cases c <;> rfl

/-- 原买受人应支付的第一次拍卖佣金为本人佣金额与委托人佣金额之和。 -/
@[legal_model] def resaleOriginalCommission (buyerCommission principalCommission : Nat) : Nat :=
  buyerCommission + principalCommission

theorem resaleOriginalCommission_eq (b p : Nat) :
    resaleOriginalCommission b p = b + p := rfl

/-- 再拍卖价款低于原拍卖价款时的补差；不低于时为零。 -/
@[legal_model] def resaleShortfall (firstPrice secondPrice : Nat) : Nat :=
  if secondPrice < firstPrice then firstPrice - secondPrice else 0

theorem resaleShortfall_lower (a b : Nat) (h : b < a) :
    resaleShortfall a b = a - b := by
  unfold resaleShortfall
  simp [h]

theorem resaleShortfall_not_lower (a b : Nat) (h : ¬ b < a) :
    resaleShortfall a b = 0 := by
  unfold resaleShortfall
  simp [h]

theorem resaleShortfall_eq (a b : Nat) (h : b ≤ a) :
    resaleShortfall a b = a - b := by
  unfold resaleShortfall
  by_cases hlt : b < a
  · simp [hlt]
  · simp [hlt]
    omega

theorem resaleShortfall_zero_iff (a b : Nat) :
    resaleShortfall a b = 0 ↔ a ≤ b := by
  unfold resaleShortfall
  by_cases h : b < a
  · simp [h]
    omega
  · simp [h]
    omega

theorem resaleShortfall_add (a b : Nat) (h : b ≤ a) :
    resaleShortfall a b + b = a := by
  rw [resaleShortfall_eq a b h]
  omega

theorem resaleShortfall_le_first (a b : Nat) :
    resaleShortfall a b ≤ a := by
  by_cases h : b < a
  · rw [resaleShortfall_lower a b h]
    omega
  · rw [resaleShortfall_not_lower a b h]
    exact Nat.zero_le a

theorem resaleShortfall_edges :
    resaleShortfall 100 60 = 40 ∧
    resaleShortfall 100 100 = 0 ∧
    resaleShortfall 100 140 = 0 := by
  unfold resaleShortfall
  decide

/-- 原买受人在再拍卖下的总责任：第一次拍卖佣金与再拍卖补差之和。 -/
@[legal_model] def resaleLiability (firstPrice secondPrice : Nat)
    (buyerCommission principalCommission : Nat) : Nat :=
  resaleOriginalCommission buyerCommission principalCommission +
    resaleShortfall firstPrice secondPrice

theorem resaleLiability_lower (a b c d : Nat) (h : b < a) :
    resaleLiability a b c d = c + d + (a - b) := by
  unfold resaleLiability resaleOriginalCommission resaleShortfall
  simp [h]

theorem resaleLiability_not_lower (a b c d : Nat) (h : ¬ b < a) :
    resaleLiability a b c d = c + d := by
  unfold resaleLiability resaleOriginalCommission resaleShortfall
  simp [h]

theorem resaleLiability_example :
    resaleLiability 100 60 5 3 = 48 ∧
    resaleLiability 100 100 5 3 = 8 := by
  unfold resaleLiability resaleOriginalCommission resaleShortfall
  decide

/-! ## 第 40 条 买受人取得不能的救济与受领迟延的保管费 -/

@[legal_model] def deliveryFailure (agreedToObtain obtained : FactStatus) : FactStatus :=
  agreedToObtain.and obtained.not

theorem deliveryFailure_iff (a o : FactStatus) :
    deliveryFailure a o = .established ↔
      a = .established ∧ o = .negated := by
  unfold deliveryFailure
  cases a <;> cases o <;> simp [FactStatus.and, FactStatus.not]

/-- 实际请求的对象：拍卖人或者委托人。 -/
@[legal_auxiliary "仅类型化标识第40条第1款可被请求的两个对象，不单独作法律判断"]
inductive DeliveryClaimTarget where
  | auctioneer
  | principal
  deriving Repr, DecidableEq

/-- 实际选择请求对象的事实：两字段分别记录是否已向拍卖人、委托人提出请求。
两字段均为假表示尚未选择；仅一真表示只向该对象行使。 -/
@[legal_auxiliary "承载实际请求对象的输入事实，与请求权是否成立分开记录"]
structure DeliveryClaimChoice where
  againstAuctioneer : Bool
  againstPrincipal : Bool
  deriving Repr, DecidableEq

@[legal_auxiliary "未选对象的合成输入，仅用于对照权利不变"]
def DeliveryClaimChoice.unselected : DeliveryClaimChoice :=
  ⟨false, false⟩

@[legal_auxiliary "仅选拍卖人的合成输入，仅用于对照权利不变"]
def DeliveryClaimChoice.onlyAuctioneer : DeliveryClaimChoice :=
  ⟨true, false⟩

@[legal_auxiliary "仅选委托人的合成输入，仅用于对照权利不变"]
def DeliveryClaimChoice.onlyPrincipal : DeliveryClaimChoice :=
  ⟨false, true⟩

/-- 第 40 条第 1 款的请求权本身：以买受人未能按照约定取得拍卖标的为要件，
不由是否提出请求或者选择请求对象创设、变更或消灭。 -/
@[legal_model] def deliveryClaimRight (failedToObtain : FactStatus) : FactStatus :=
  failedToObtain

theorem deliveryClaimRight_iff (f : FactStatus) :
    deliveryClaimRight f = .established ↔ f = .established := Iff.rfl

/-- 可主张的对象：本条明定拍卖人或者委托人；权利成立时两者均为法定可主张对象。 -/
@[legal_model] def deliveryClaimAvailableAgainst (right : FactStatus)
    (target : DeliveryClaimTarget) : FactStatus :=
  match target with
  | .auctioneer => right
  | .principal => right

theorem deliveryClaimAvailableAgainst_auctioneer (r : FactStatus) :
    deliveryClaimAvailableAgainst r .auctioneer = r := rfl

theorem deliveryClaimAvailableAgainst_principal (r : FactStatus) :
    deliveryClaimAvailableAgainst r .principal = r := rfl

/-- 仅记录买受人实际向哪一对象提出请求，不判断请求权是否成立。 -/
@[legal_model] def deliveryClaimExercised (choice : DeliveryClaimChoice)
    (target : DeliveryClaimTarget) : Bool :=
  match target with
  | .auctioneer => choice.againstAuctioneer
  | .principal => choice.againstPrincipal

/-- 将可主张的权利、法定可主张对象与实际选择/行使分列的结果。 -/
@[legal_auxiliary "将权利、对象与行使三个分量并列承载，不新增独立法律判断"]
structure DeliveryClaimOutcome where
  right : FactStatus
  againstAuctioneer : Bool
  againstPrincipal : Bool
  deriving Repr, DecidableEq

@[legal_model] def deliveryClaimOutcome (failedToObtain : FactStatus)
    (choice : DeliveryClaimChoice) : DeliveryClaimOutcome :=
  { right := deliveryClaimRight failedToObtain
    againstAuctioneer := deliveryClaimExercised choice .auctioneer
    againstPrincipal := deliveryClaimExercised choice .principal }

theorem deliveryClaimRight_unchanged (failedToObtain : FactStatus)
    (choice : DeliveryClaimChoice) :
    (deliveryClaimOutcome failedToObtain choice).right = failedToObtain := by
  rfl

/-- 未选中任何对象时，请求权仍等于未按约取得事实，不因未行使而降为否定。 -/
theorem deliveryClaimRight_unselected (f : FactStatus) :
    (deliveryClaimOutcome f DeliveryClaimChoice.unselected).right = f := by
  rfl

/-- 仅选拍卖人时，请求权保持不变。 -/
theorem deliveryClaimRight_onlyAuctioneer (f : FactStatus) :
    (deliveryClaimOutcome f DeliveryClaimChoice.onlyAuctioneer).right = f := by
  rfl

/-- 仅选委托人时，请求权保持不变。 -/
theorem deliveryClaimRight_onlyPrincipal (f : FactStatus) :
    (deliveryClaimOutcome f DeliveryClaimChoice.onlyPrincipal).right = f := by
  rfl

/-- 三种实际选择分别只对所选对象行使，不重复行使于另一对象。 -/
theorem deliveryClaimExercise_states :
    deliveryClaimExercised .unselected .auctioneer = false ∧
    deliveryClaimExercised .unselected .principal = false ∧
    deliveryClaimExercised .onlyAuctioneer .auctioneer = true ∧
    deliveryClaimExercised .onlyAuctioneer .principal = false ∧
    deliveryClaimExercised .onlyPrincipal .auctioneer = false ∧
    deliveryClaimExercised .onlyPrincipal .principal = true := by
  decide

/-- 对任意未取得事实与任意对象选择，结果的两个行使字段都精确等于输入选择；
权利事实是否成立、是否已确定，不影响实际行使的记录。 -/
theorem deliveryClaimOutcome_exercise_eq_choice (failedToObtain : FactStatus)
    (choice : DeliveryClaimChoice) :
    (deliveryClaimOutcome failedToObtain choice).againstAuctioneer =
        choice.againstAuctioneer ∧
      (deliveryClaimOutcome failedToObtain choice).againstPrincipal =
        choice.againstPrincipal := by
  rcases choice with ⟨againstAuctioneer, againstPrincipal⟩
  exact ⟨rfl, rfl⟩

/-- 未取得事实未定、仅向拍卖人提出请求：权利事实仍未定，实际行使字段如实记真、假。 -/
theorem deliveryClaim_undetermined_onlyAuctioneer :
    let outcome := deliveryClaimOutcome .undetermined .onlyAuctioneer
    outcome.right = .undetermined ∧
      outcome.againstAuctioneer = true ∧ outcome.againstPrincipal = false := by
  decide

/-- 已按约付款、到期未交付且尚未请求：权利已成立但两对象均未实际行使。 -/
theorem deliveryClaim_paid_not_delivered_unselected :
    let outcome :=
      deliveryClaimOutcome (deliveryFailure .established .negated)
        .unselected
    outcome.right = .established ∧
      outcome.againstAuctioneer = false ∧ outcome.againstPrincipal = false := by
  decide

/-- 同一未取得事实仅选择拍卖人：权利仍成立，仅对拍卖人的行使标志为真。 -/
theorem deliveryClaim_paid_not_delivered_onlyAuctioneer :
    let outcome :=
      deliveryClaimOutcome (deliveryFailure .established .negated) .onlyAuctioneer
    outcome.right = .established ∧
      outcome.againstAuctioneer = true ∧ outcome.againstPrincipal = false := by
  decide

/-- 同一未取得事实仅选择委托人：权利仍成立，仅对委托人的行使标志为真。 -/
theorem deliveryClaim_paid_not_delivered_onlyPrincipal :
    let outcome :=
      deliveryClaimOutcome (deliveryFailure .established .negated) .onlyPrincipal
    outcome.right = .established ∧
      outcome.againstAuctioneer = false ∧ outcome.againstPrincipal = true := by
  decide

/-- 未按约受领是保管费责任的前提；具体费用还须确因迟延受领而产生。 -/
@[legal_model] def custodyFeeLiability (failedToAcceptAsAgreed feeArisingFromDelay : FactStatus) :
    FactStatus :=
  failedToAcceptAsAgreed.and feeArisingFromDelay

theorem custodyFeeLiability_iff (f c : FactStatus) :
    custodyFeeLiability f c = .established ↔
      f = .established ∧ c = .established := by
  unfold custodyFeeLiability
  cases f <;> cases c <;> simp [FactStatus.and]

theorem custodyFeeLiability_requires_failure (f c : FactStatus)
    (h : custodyFeeLiability f c = .established) : f = .established :=
  ((custodyFeeLiability_iff f c).mp h).1

theorem custodyFeeLiability_requires_fee (f c : FactStatus)
    (h : custodyFeeLiability f c = .established) : c = .established :=
  ((custodyFeeLiability_iff f c).mp h).2

/-- 未按约受领已成立，但费用发生或因果关系待查、否定时，不得认定具体费用责任。 -/
theorem custodyFee_not_inferred_from_failure_alone :
    custodyFeeLiability .established .undetermined = .undetermined ∧
    custodyFeeLiability .established .negated = .negated := by
  decide

/-! ## 第 60 条 无证经营的取缔、没收与罚款 -/

/-- 整数百分比换算辅助：`base * low ≤ 100 * value ≤ base * high`。 -/
@[legal_auxiliary "仅将百分比上下限改写为整数线性不等式，不作独立法律判断"]
def percentInInterval (base low high value : Nat) : Prop :=
  base * low ≤ 100 * value ∧ 100 * value ≤ base * high

@[legal_model] def unlicensedOperation (engaged licensed : FactStatus) : FactStatus :=
  engaged.and licensed.not

theorem unlicensedOperation_iff (e l : FactStatus) :
    unlicensedOperation e l = .established ↔
      e = .established ∧ l = .negated := by
  unfold unlicensedOperation
  cases e <;> cases l <;> simp [FactStatus.and, FactStatus.not]

@[legal_model] def confiscatedIllegalGain (gain : Nat) : Nat := gain

theorem confiscatedIllegalGain_eq (g : Nat) :
    confiscatedIllegalGain g = g := rfl

/-- 违法所得一倍以上五倍以下，含本数。 -/
@[legal_model] def penaltyRangeValid (base fine : Nat) : Prop :=
  base ≤ fine ∧ fine ≤ 5 * base

theorem penaltyRangeValid_iff (b f : Nat) :
    penaltyRangeValid b f ↔ b ≤ f ∧ f ≤ 5 * b := Iff.rfl

theorem penaltyRange_valid_self (b : Nat) : penaltyRangeValid b b := by
  unfold penaltyRangeValid
  omega

theorem penaltyRange_valid_five (b : Nat) : penaltyRangeValid b (5 * b) := by
  unfold penaltyRangeValid
  omega

theorem penaltyRange_edges (b : Nat) (hb : 0 < b) :
    ¬ penaltyRangeValid b (b - 1) ∧ ¬ penaltyRangeValid b (5 * b + 1) := by
  unfold penaltyRangeValid
  omega

theorem penaltyRange_zero (f : Nat) :
    penaltyRangeValid 0 f ↔ f = 0 := by
  unfold penaltyRangeValid
  omega

/-! ## 第 62 条 拍卖人违法竞买的警告、罚款与吊销 -/

@[legal_model] def warningIssued (violation : FactStatus) : FactStatus := violation

theorem warningIssued_iff (v : FactStatus) :
    warningIssued v = .established ↔ v = .established := Iff.rfl

@[legal_model] def licenseRevocation (violation serious : FactStatus) : FactStatus :=
  violation.and serious

theorem licenseRevocation_iff (v s : FactStatus) :
    licenseRevocation v s = .established ↔
      v = .established ∧ s = .established := by
  unfold licenseRevocation
  cases v <;> cases s <;> simp [FactStatus.and]

/-- 罚款以拍卖佣金为一倍至五倍的基数区间。 -/
@[legal_model] def auctioneerBidFineValid (commission fine : Nat) : Prop :=
  penaltyRangeValid commission fine

theorem auctioneerBidFineValid_iff (c f : Nat) :
    auctioneerBidFineValid c f ↔ c ≤ f ∧ f ≤ 5 * c := Iff.rfl

theorem auctioneerBidPenalty_requires_violation (p q : FactStatus)
    (h : auctioneerBidProhibition p q = .established) :
    p = .established ∨ q = .established :=
  (auctioneerBidProhibition_iff p q).mp h

/-! ## 第 63 条 自拍自有物的拍卖所得没收 -/

@[legal_model] def proceedsConfiscated (auctioneerOwnAuction : FactStatus) : FactStatus :=
  auctioneerOwnAuction

theorem proceedsConfiscated_iff (o : FactStatus) :
    proceedsConfiscated o = .established ↔ o = .established := Iff.rfl

theorem proceedsConfiscated_requires_selfSale (o : FactStatus)
    (h : proceedsConfiscated o = .established) : o = .established :=
  (proceedsConfiscated_iff o).mp h

theorem proceedsConfiscated_selfSale_iff (o : FactStatus) :
    proceedsConfiscated o = .established ↔
      auctioneerSelfSale o = .established := Iff.rfl

/-! ## 第 64 条 委托人违法竞买的成交价百分之三十以下罚款 -/

@[legal_model] def principalBidFineValid (salePrice fine : Nat) : Prop :=
  percentInInterval salePrice 0 30 fine

theorem principalBidFineValid_iff (p f : Nat) :
    principalBidFineValid p f ↔ 100 * f ≤ p * 30 := by
  unfold principalBidFineValid percentInInterval
  omega

/-- 可用罚款的最大整数为成交价的 30% 向下取整。 -/
@[legal_model] def principalBidFineMax (salePrice : Nat) : Nat :=
  salePrice * 30 / 100

theorem principalBidFineMax_valid (p : Nat) :
    principalBidFineValid p (principalBidFineMax p) := by
  unfold principalBidFineValid principalBidFineMax percentInInterval
  constructor
  · simp
  · rw [Nat.mul_comm 100 (p * 30 / 100)]
    exact Nat.div_mul_le_self (p * 30) 100

theorem principalBidFineMax_succ_invalid (p : Nat) :
    ¬ principalBidFineValid p (principalBidFineMax p + 1) := by
  have h := Nat.div_add_mod (p * 30) 100
  have hmod := Nat.mod_lt (p * 30) (by decide : 0 < 100)
  unfold principalBidFineValid principalBidFineMax percentInInterval
  omega

theorem principalBidFine_zero_valid (p : Nat) :
    principalBidFineValid p 0 := by
  unfold principalBidFineValid percentInInterval
  simp

theorem principalBidFine_example :
    principalBidFineValid 100 30 ∧
    ¬ principalBidFineValid 100 31 ∧
    principalBidFineValid 100 0 := by
  unfold principalBidFineValid percentInInterval
  decide

theorem principalBidFineMax_example :
    principalBidFineMax 100 = 30 ∧ principalBidFineMax 101 = 30 := by
  unfold principalBidFineMax
  decide

theorem principalBidPenalty_requires_violation (p q : FactStatus)
    (h : principalBidProhibition p q = .established) :
    p = .established ∨ q = .established :=
  (principalBidProhibition_iff p q).mp h

/-! ## 第 65 条 恶意串通的无效后果与不对称罚款 -/

@[legal_model] def collusionInvalid (collusion harm : FactStatus) : FactStatus :=
  maliciousCollusion collusion harm

theorem collusionInvalid_iff (c h : FactStatus) :
    collusionInvalid c h = .established ↔
      c = .established ∧ h = .established := by
  unfold collusionInvalid
  exact maliciousCollusion_iff c h

theorem collusionInvalid_harm (c h : FactStatus)
    (hv : collusionInvalid c h = .established) : h = .established :=
  ((collusionInvalid_iff c h).mp hv).2

/-- 竞买人罚款：最高应价的百分之十以上百分之三十以下。 -/
@[legal_model] def collusionBidderFine (highestBid fine : Nat) : Prop :=
  percentInInterval highestBid 10 30 fine

/-- 拍卖人罚款：最高应价的百分之十以上百分之五十以下。 -/
@[legal_model] def collusionAuctioneerFine (highestBid fine : Nat) : Prop :=
  percentInInterval highestBid 10 50 fine

theorem collusionBidderFine_iff (p f : Nat) :
    collusionBidderFine p f ↔ p ≤ 10 * f ∧ 10 * f ≤ 3 * p := by
  unfold collusionBidderFine percentInInterval
  omega

theorem collusionAuctioneerFine_iff (p f : Nat) :
    collusionAuctioneerFine p f ↔ p ≤ 10 * f ∧ 10 * f ≤ 5 * p := by
  unfold collusionAuctioneerFine percentInInterval
  omega

theorem collusionBidderFine_imp_auctioneerFine (p f : Nat) :
    collusionBidderFine p f → collusionAuctioneerFine p f := by
  unfold collusionBidderFine collusionAuctioneerFine percentInInterval
  intro h
  omega

theorem collusionFine_common_lower (p f : Nat)
    (h : collusionBidderFine p f) : p ≤ 10 * f :=
  ((collusionBidderFine_iff p f).mp h).1

theorem collusionAuctioneerFine_wider_example :
    collusionAuctioneerFine 100 40 ∧ ¬ collusionBidderFine 100 40 := by
  unfold collusionBidderFine collusionAuctioneerFine percentInInterval
  decide

theorem collusionFine_edges :
    collusionBidderFine 100 10 ∧ collusionBidderFine 100 30 ∧
    ¬ collusionBidderFine 100 9 ∧ ¬ collusionBidderFine 100 31 ∧
    collusionAuctioneerFine 100 10 ∧ collusionAuctioneerFine 100 50 ∧
    ¬ collusionAuctioneerFine 100 9 ∧ ¬ collusionAuctioneerFine 100 51 := by
  unfold collusionBidderFine collusionAuctioneerFine percentInInterval
  decide

/-! ## 法源与模型登记 -/

@[legal_model] def moduleJudgments :=
  (confidentialityDuty, confidentialityBreach, auctioneerBidProhibition,
   auctioneerSelfSale, priceHandoverDuty, itemHandoverDuty, auctioneerDutiesBreach,
   principalBidProhibition, principalItemHandover, maliciousCollusion,
   buyerPaymentBreach, resalePermitted, resaleOriginalCommission, resaleShortfall,
   resaleLiability, deliveryFailure, deliveryClaimRight, deliveryClaimAvailableAgainst,
   deliveryClaimExercised, deliveryClaimOutcome, custodyFeeLiability,
   unlicensedOperation, confiscatedIllegalGain, penaltyRangeValid,
   warningIssued, licenseRevocation, auctioneerBidFineValid, proceedsConfiscated,
   principalBidFineValid, principalBidFineMax, collusionInvalid,
   collusionBidderFine, collusionAuctioneerFine)

@[legal_model] def statuteModel :=
  LegalModel.mk
    { source := art21Text, methods := [.literal, .systematic]
      supporting :=
        [⟨art22Text, .relatedProvision, "第二十二条规定拍卖人及其工作人员不得参与自己组织的拍卖，也不得委托他人代为竞买。"⟩,
         ⟨art23Text, .relatedProvision, "第二十三条规定拍卖人不得在自己的拍卖活动中拍卖自己的物品或财产权利。"⟩,
         ⟨art24Text, .relatedProvision, "第二十四条规定成交后拍卖人按约定交付价款并向买受人移交标的。"⟩,
         ⟨art30Text, .relatedProvision, "第三十条规定委托人不得参与竞买，也不得委托他人代为竞买。"⟩,
         ⟨art31Text, .relatedProvision, "第三十一条规定约定由委托人移交标的时的移交义务。"⟩,
         ⟨art37Text, .relatedProvision, "第三十七条规定竞买人之间、竞买人与拍卖人之间不得恶意串通损害他人利益。"⟩,
         ⟨art39p1Text, .relatedProvision, "第三十九条第一款规定买受人应按约付款，未按约付款承担违约责任或经委托人同意再拍卖。"⟩,
         ⟨art39p2Text, .relatedProvision, "第三十九条第二款规定再拍卖时原买受人支付第一次拍卖双方佣金并补足差额。"⟩,
         ⟨art40p1Text, .relatedProvision, "第四十条第一款规定买受人未能按约取得标的时有权要求拍卖人或委托人承担违约责任。"⟩,
         ⟨art40p2Text, .relatedProvision, "第四十条第二款规定买受人未按约受领标的应支付保管费用。"⟩,
         ⟨art60Text, .relatedProvision, "第六十条规定未经许可从事拍卖业务的取缔、没收违法所得与一倍至五倍罚款。"⟩,
         ⟨art62Text, .relatedProvision, "第六十二条规定拍卖人违法竞买的警告、佣金一倍至五倍罚款与情节严重时吊销营业执照。"⟩,
         ⟨art63Text, .relatedProvision, "第六十三条规定拍卖人自拍自有物的，没收拍卖所得。"⟩,
         ⟨art64Text, .relatedProvision, "第六十四条规定委托人违法竞买的，可处成交价百分之三十以下罚款。"⟩,
         ⟨art65Text, .relatedProvision, "第六十五条规定恶意串通致损害的拍卖无效、赔偿责任与竞买人、拍卖人的不对称罚款。"⟩]
      conclusion := "委托人、买受人要求身份保密的，拍卖人应当保密；拍卖人及其工作人员不得以竞买人身份参与自己组织的拍卖，也不得委托他人代为竞买；拍卖人不得在自己的拍卖活动中拍卖自有物。成交后拍卖人应按约定向委托人交付价款并将标的移交给买受人。委托人不得参与竞买或委托他人代为竞买；约定由委托人移交标的的，成交后委托人应向买受人移交。竞买人之间、竞买人与拍卖人之间不得恶意串通损害他人利益。买受人未按约定支付价款的，承担违约责任，或经委托人同意将标的再行拍卖；再拍卖时原买受人应支付第一次拍卖中本人及委托人应支付的佣金，再拍卖价款低于原价款的，补足差额。买受人未能按约定取得标的的，可要求拍卖人或委托人承担违约责任；未按约定受领的，应支付由此产生的保管费用。未经许可从事拍卖业务的，予以取缔、没收违法所得并可处违法所得一倍至五倍罚款；拍卖人及其工作人员违法参与竞买的，警告、可处佣金一倍至五倍罚款，情节严重的吊销营业执照；拍卖人自拍自有物的，没收拍卖所得；委托人违法参与竞买的，可处成交价百分之三十以下罚款；恶意串通损害他人利益的，拍卖无效并承担赔偿责任，竞买人处最高应价百分之十至百分之三十罚款，拍卖人处最高应价百分之十至百分之五十罚款。"
      scopeNote := "只判定本批十四条的构成要件、义务违反、后果成立与罚款比例边界，不涉及行政机关的裁量幅度、取缔与行政处罚程序、赔偿数额的民事责任计算，也不重建第 9、56、57、66 条佣金规则（由 AuctionCommission 模块覆盖）或第 11 条许可条件（由 AuctionMarketAccess 模块覆盖）。第 39 条在违约已定时逐态保留委托人同意的待查状态；第 40 条区分可主张的请求权、拍卖人或委托人的法定可主张对象与实际选择/行使，未选对象不否定权利；第 40 条第 2 款的具体保管费用另需实际发生及因果事实。"
      assumptions := [
        "第22、30条中的“参与竞买”“委托他人代为竞买”作为已经查明的外部事实输入",
        "第39条再拍卖以原买受人已违约且委托人同意为前提，佣金与差额均以整数金额计",
        "第39条违约已定时，委托人同意为待查即再拍卖许可待定，不折为拒绝",
        "第40条第1款的请求权仅以未按约取得标的为要件；实际请求对象只记录是否以及向谁行使，不反向决定权利",
        "第40条第2款须另行查明具体保管费用确因未按约受领而产生，不能仅从未按约受领推出费用责任",
        "第60、62条的罚款倍数按整数金额判定并含一倍与五倍本数",
        "第64、65条的成交价、最高应价与拟处罚款均以同类整数金额输入，按 100 倍比例的不等式判定",
        "情节严重、是否明知与是否披露主体身份由外部事实认定"]
      externalFacts := [
        "委托人、买受人是否要求身份保密及拍卖人是否披露",
        "拍卖人及其工作人员是否参与竞买或委托他人代为竞买",
        "拍卖人是否拍卖自己的物品或财产权利",
        "拍卖成交、价款支付、标的交付与移交的实际履行情况",
        "委托人是否参与竞买或委托他人代为竞买，以及是否约定由委托人移交标的",
        "竞买人之间、竞买人与拍卖人之间是否恶意串通及是否损害他人利益",
        "买受人是否实际向拍卖人、委托人提出请求以及所选择的对象",
        "是否产生具体保管费用以及该费用与未按约受领之间的因果关系",
        "是否取得从事拍卖业务的许可、违法所得数额、拍卖佣金数额、成交价与最高应价"]
    }
    moduleJudgments

end CnLaw.Semantics.AuctionConductLiability
