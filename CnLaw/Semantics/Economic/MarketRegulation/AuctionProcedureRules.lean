import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》拍卖程序规则

2015 年 4 月 24 日第二次修正，原文取自 `corpus/auction_law.md`。
覆盖第 20、26、29、34、36、44 至 55 条：转委托、代理、撤回、应价约束、
委托合同与公告展示期限、保留价、落槌成交、成交确认与笔录、账簿保管、
证照变更与产权过户。

零 `sorry`、`admit`、`native_decide`、自定义 `axiom`；公理仅标准逻辑公理。
-/

namespace CnLaw.Semantics.AuctionProcedureRules

open CnLaw
open CnLaw.LegalModel
open CnLaw.LawSource
open CnLaw.Organization

/-! ## 法源 -/

@[legal_source] def art20Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 20, "1"⟩
  quotation := "拍卖人接受委托后，未经委托人同意，不得委托其他拍卖人拍卖。"

@[legal_source] def art26Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 26, "1"⟩
  quotation := "委托人可以自行办理委托拍卖手续，也可以由其代理人代为办理委托拍卖手续。"

@[legal_source] def art29Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 29, "1"⟩
  quotation := "委托人在拍卖开始前可以撤回拍卖标的。委托人撤回拍卖标的的，应当向拍卖人支付约定的费用；未作约定的，应当向拍卖人支付为拍卖支出的合理费用。"

@[legal_source] def art34Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 34, "1"⟩
  quotation := "竞买人可以自行参加竞买，也可以委托其代理人参加竞买。"

@[legal_source] def art36Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 36, "1"⟩
  quotation := "竞买人一经应价，不得撤回，当其他竞买人有更高应价时，其应价即丧失约束力。"

@[legal_source] def art44Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 44, "1"⟩
  quotation := "委托拍卖合同应当载明以下事项:\n（一）委托人、拍卖人的姓名或者名称、住所；\n（二）拍卖标的的名称、规格、数量、质量；\n（三）委托人提出的保留价；\n（四）拍卖的时间、地点；\n（五）拍卖标的交付或者转移的时间、方式；\n（六）佣金及其支付的方式、期限；\n（七）价款的支付方式、期限；\n（八）违约责任；\n（九）双方约定的其他事项。"

@[legal_source] def art45Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 45, "1"⟩
  quotation := "拍卖人应当于拍卖日七日前发布拍卖公告。"

@[legal_source] def art46Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 46, "1"⟩
  quotation := "拍卖公告应当载明下列事项:\n（一）拍卖的时间、地点；\n（二）拍卖标的；\n（三）拍卖标的展示时间、地点；\n（四）参与竞买应当办理的手续；\n（五）需要公告的其他事项。"

@[legal_source] def art47Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 47, "1"⟩
  quotation := "拍卖公告应当通过报纸或者其他新闻媒介发布。"

@[legal_source] def art48Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 48, "1"⟩
  quotation := "拍卖人应当在拍卖前展示拍卖标的，并提供查看拍卖标的的条件及有关资料。拍卖标的的展示时间不得少于两日。"

@[legal_source] def art49Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 49, "1"⟩
  quotation := "拍卖师应当于拍卖前宣布拍卖规则和注意事项。"

@[legal_source] def art50p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 50, "1"⟩
  quotation := "拍卖标的无保留价的，拍卖师应当在拍卖前予以说明。"

@[legal_source] def art50p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 50, "2"⟩
  quotation := "拍卖标的有保留价的，竞买人的最高应价未达到保留价时，该应价不发生效力，拍卖师应当停止拍卖标的的拍卖。"

@[legal_source] def art51Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 51, "1"⟩
  quotation := "竞买人的最高应价经拍卖师落槌或者以其他公开表示买定的方式确认后，拍卖成交。"

@[legal_source] def art52Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 52, "1"⟩
  quotation := "拍卖成交后，买受人和拍卖人应当签署成交确认书。"

@[legal_source] def art53Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 53, "1"⟩
  quotation := "拍卖人进行拍卖时，应当制作拍卖笔录。拍卖笔录应当由拍卖师、记录人签名；拍卖成交的，还应当由买受人签名。"

@[legal_source] def art54p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 54, "1"⟩
  quotation := "拍卖人应当妥善保管有关业务经营活动的完整账簿、拍卖笔录和其他有关资料。"

@[legal_source] def art54p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 54, "2"⟩
  quotation := "前款规定的账簿、拍卖笔录和其他有关资料的保管期限，自委托拍卖合同终止之日起计算，不得少于五年。"

@[legal_source] def art55Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 55, "1"⟩
  quotation := "拍卖标的需要依法办理证照变更、产权过户手续的，委托人、买受人应当持拍卖人出具的成交证明和有关材料，向有关行政管理机关办理手续。"

/-! ## 第 20 条 转委托须经同意 -/

@[legal_model] def reEntrustViolation (reEntrusted consent : FactStatus) : FactStatus :=
  reEntrusted.and consent.not

theorem reEntrustViolation_iff (e c : FactStatus) :
    reEntrustViolation e c = .established ↔
      e = .established ∧ c = .negated := by
  unfold reEntrustViolation
  rw [FactStatus.and_eq_established_iff]
  cases c <;> simp [FactStatus.not]

/-! ## 第 26、34 条 本人办理与代理 -/

@[legal_model] def principalRepresentation (inPerson agent : FactStatus) : FactStatus :=
  inPerson.or agent

theorem principalRepresentation_iff (p a : FactStatus) :
    principalRepresentation p a = .established ↔
      p = .established ∨ a = .established := by
  cases p <;> cases a <;> decide

@[legal_model] def bidderRepresentation (inPerson agent : FactStatus) : FactStatus :=
  inPerson.or agent

theorem bidderRepresentation_iff (p a : FactStatus) :
    bidderRepresentation p a = .established ↔
      p = .established ∨ a = .established := by
  cases p <;> cases a <;> decide

/-! ## 第 29 条 拍卖开始前撤回 -/

@[legal_model] def mayWithdraw (beforeStart : FactStatus) : FactStatus :=
  beforeStart

theorem mayWithdraw_iff (b : FactStatus) :
    mayWithdraw b = .established ↔ b = .established := Iff.rfl

/-- 有约定从约定，无约定支付合理费用。 -/
@[legal_model] def withdrawalCharge (agreed : Option Nat) (reasonable : Nat) : Nat :=
  match agreed with
  | some fee => fee
  | none => reasonable

theorem withdrawalCharge_agreed (fee reasonable : Nat) :
    withdrawalCharge (some fee) reasonable = fee := rfl

theorem withdrawalCharge_no_agreement (reasonable : Nat) :
    withdrawalCharge none reasonable = reasonable := rfl

/-! ## 第 36 条 应价的约束力 -/

/-- 其他竞买人的最高应价未超过本应价时仍受约束，超过时本应价丧失约束力。 -/
@[legal_model] def bidBinding (thisBid otherHighest : Nat) : FactStatus :=
  if otherHighest ≤ thisBid then .established else .negated

theorem bidBinding_iff (b h : Nat) :
    bidBinding b h = .established ↔ h ≤ b := by
  unfold bidBinding
  by_cases hh : h ≤ b <;> simp [hh]

theorem outbid_releases (b h : Nat) (hlt : b < h) :
    bidBinding b h = .negated := by
  unfold bidBinding
  have : ¬ h ≤ b := by omega
  simp [this]

/-- 应价一经作出即不得撤回，撤回不产生效力。 -/
@[legal_model] def withdrawalEffective (_attempt : FactStatus) : FactStatus :=
  .negated

theorem withdrawal_never_effective (w : FactStatus) :
    withdrawalEffective w = .negated := rfl

/-! ## 第 44 条 委托拍卖合同九项内容 -/

@[legal_model] structure ContractFacts where
  parties : FactStatus
  subject : FactStatus
  reserve : FactStatus
  timePlace : FactStatus
  delivery : FactStatus
  commission : FactStatus
  pricePayment : FactStatus
  breach : FactStatus
  other : FactStatus

@[legal_model] def contractComplete (f : ContractFacts) : FactStatus :=
  FactStatus.all
    [f.parties, f.subject, f.reserve, f.timePlace, f.delivery,
     f.commission, f.pricePayment, f.breach, f.other]

theorem contractComplete_iff (f : ContractFacts) :
    contractComplete f = .established ↔
      f.parties = .established ∧ f.subject = .established ∧
      f.reserve = .established ∧ f.timePlace = .established ∧
      f.delivery = .established ∧ f.commission = .established ∧
      f.pricePayment = .established ∧ f.breach = .established ∧
      f.other = .established := by
  simp [contractComplete, FactStatus.all_eq_established_iff]

/-- 任一项未成立时，合同内容不完整。 -/
theorem missing_commission_fails (f : ContractFacts) :
    contractComplete { f with commission := .negated } ≠ .established := by
  intro h
  rcases (contractComplete_iff _).mp h with ⟨_, _, _, _, _, hc, _⟩
  have : FactStatus.negated ≠ FactStatus.established := by decide
  exact this hc

/-! ## 第 45 条 拍卖日七日前公告 -/

@[legal_model] def announcementTimely (daysBefore : Nat) : FactStatus :=
  if 7 ≤ daysBefore then .established else .negated

theorem announcementTimely_iff (d : Nat) :
    announcementTimely d = .established ↔ 7 ≤ d := by
  unfold announcementTimely
  by_cases h : 7 ≤ d <;> simp [h]

theorem announcement_edges :
    announcementTimely 7 = .established ∧
    announcementTimely 6 = .negated := by
  unfold announcementTimely
  decide

@[legal_model] def announcementRequirement (announced : FactStatus) (daysBefore : Nat) :
    FactStatus :=
  announced.and (announcementTimely daysBefore)

theorem announcementRequirement_iff (a : FactStatus) (d : Nat) :
    announcementRequirement a d = .established ↔
      a = .established ∧ 7 ≤ d := by
  unfold announcementRequirement
  rw [FactStatus.and_eq_established_iff, announcementTimely_iff]

/-! ## 第 46 条 拍卖公告事项 -/

@[legal_model] structure AnnouncementFacts where
  timePlace : FactStatus
  subject : FactStatus
  displayTimePlace : FactStatus
  formalities : FactStatus
  other : FactStatus

@[legal_model] def announcementComplete (f : AnnouncementFacts) : FactStatus :=
  FactStatus.all [f.timePlace, f.subject, f.displayTimePlace, f.formalities, f.other]

theorem announcementComplete_iff (f : AnnouncementFacts) :
    announcementComplete f = .established ↔
      f.timePlace = .established ∧ f.subject = .established ∧
      f.displayTimePlace = .established ∧ f.formalities = .established ∧
      f.other = .established := by
  simp [announcementComplete, FactStatus.all_eq_established_iff]

/-! ## 第 47 条 公告渠道 -/

@[legal_model] def announcementChannel (newspaper otherMedia : FactStatus) : FactStatus :=
  newspaper.or otherMedia

theorem announcementChannel_iff (n o : FactStatus) :
    announcementChannel n o = .established ↔
      n = .established ∨ o = .established := by
  cases n <;> cases o <;> decide

/-! ## 第 48 条 展示期限不少于两日 -/

@[legal_model] def displayTimely (days : Nat) : FactStatus :=
  if 2 ≤ days then .established else .negated

theorem displayTimely_iff (d : Nat) :
    displayTimely d = .established ↔ 2 ≤ d := by
  unfold displayTimely
  by_cases h : 2 ≤ d <;> simp [h]

@[legal_model] def displayRequirement (displayed : FactStatus) (days : Nat) : FactStatus :=
  displayed.and (displayTimely days)

theorem displayRequirement_iff (d : FactStatus) (n : Nat) :
    displayRequirement d n = .established ↔
      d = .established ∧ 2 ≤ n := by
  unfold displayRequirement
  rw [FactStatus.and_eq_established_iff, displayTimely_iff]

theorem display_edges :
    displayTimely 2 = .established ∧
    displayTimely 1 = .negated := by
  unfold displayTimely
  decide

/-! ## 第 49 条 拍卖前宣布规则 -/

@[legal_model] def rulesAnnouncedOk (auctionHeld announced : FactStatus) : FactStatus :=
  auctionHeld.not.or announced

theorem rulesAnnouncedOk_iff (h a : FactStatus) :
    rulesAnnouncedOk h a = .established ↔
      h = .negated ∨ a = .established := by
  cases h <;> cases a <;> decide

/-! ## 第 50 条 保留价与应价效力 -/

/-- 有保留价时最高应价须达到保留价才发生效力；无保留价时最高应价有效。 -/
@[legal_model] def bidEffective (hasReserve : Bool) (highestBid reserve : Nat) :
    FactStatus :=
  if hasReserve then
    (if reserve ≤ highestBid then .established else .negated)
  else .established

theorem bidEffective_iff (h : Bool) (b r : Nat) :
    bidEffective h b r = .established ↔ (h = false ∨ r ≤ b) := by
  cases h <;> simp [bidEffective]

theorem bidEffective_with_reserve (b r : Nat) :
    bidEffective true b r = .established ↔ r ≤ b := by
  simp [bidEffective_iff]

/-- 最高应价未达保留价时，拍卖师应当停止拍卖该项标的。 -/
@[legal_model] def stopAuction (hasReserve : Bool) (highestBid reserve : Nat) : FactStatus :=
  (bidEffective hasReserve highestBid reserve).not

theorem stopAuction_iff (h : Bool) (b r : Nat) :
    stopAuction h b r = .established ↔
      (bidEffective h b r) = .negated := by
  unfold stopAuction
  cases bidEffective h b r <;> simp [FactStatus.not]

theorem stop_with_reserve (b r : Nat) (h : b < r) :
    stopAuction true b r = .established := by
  unfold stopAuction
  have : ¬ r ≤ b := by omega
  simp [bidEffective, this, FactStatus.not]

theorem no_stop_at_reserve (b : Nat) :
    stopAuction true b b = .negated := by
  unfold stopAuction
  simp [bidEffective, FactStatus.not]

@[legal_model] def noReserveAnnounced (noReserve announced : FactStatus) : FactStatus :=
  noReserve.not.or announced

theorem noReserveAnnounced_iff (n a : FactStatus) :
    noReserveAnnounced n a = .established ↔
      n = .negated ∨ a = .established := by
  cases n <;> cases a <;> decide

/-! ## 第 51、52 条 落槌成交与成交确认书 -/

@[legal_model] def saleConcluded (highestBid confirmed : FactStatus) : FactStatus :=
  highestBid.and confirmed

theorem saleConcluded_iff (b c : FactStatus) :
    saleConcluded b c = .established ↔
      b = .established ∧ c = .established :=
  FactStatus.and_eq_established_iff b c

theorem unconfirmed_no_sale (b : FactStatus) :
    saleConcluded b .negated = .negated := by
  cases b <;> rfl

@[legal_model] def saleConfirmation (concluded buyerSigns auctioneerSigns : FactStatus) :
    FactStatus :=
  concluded.not.or (buyerSigns.and auctioneerSigns)

theorem saleConfirmation_iff (c b a : FactStatus) :
    saleConfirmation c b a = .established ↔
      c = .negated ∨ (b = .established ∧ a = .established) := by
  unfold saleConfirmation
  cases c <;> cases b <;> cases a <;> decide

/-! ## 第 53 条 拍卖笔录签名 -/

@[legal_model] def recordSigned (sold : Bool) (auctioneerSigned recorderSigned buyerSigned :
    FactStatus) : FactStatus :=
  (auctioneerSigned.and recorderSigned).and
    (if sold then buyerSigned else .established)

theorem recordSigned_unsold_iff (a r b : FactStatus) :
    recordSigned false a r b = .established ↔
      a = .established ∧ r = .established := by
  simp [recordSigned, FactStatus.and_eq_established_iff]

theorem recordSigned_sold_iff (a r b : FactStatus) :
    recordSigned true a r b = .established ↔
      a = .established ∧ r = .established ∧ b = .established := by
  simp [recordSigned, FactStatus.and_eq_established_iff, FactStatus.and_established]
  constructor
  · intro h; exact ⟨h.1.1, h.1.2, h.2⟩
  · intro h; exact ⟨⟨h.1, h.2.1⟩, h.2.2⟩

/-! ## 第 54 条 账簿与资料的五年保管期限 -/

@[legal_model] def retentionMet (years : Nat) : FactStatus :=
  if 5 ≤ years then .established else .negated

theorem retentionMet_iff (y : Nat) :
    retentionMet y = .established ↔ 5 ≤ y := by
  unfold retentionMet
  by_cases h : 5 ≤ y <;> simp [h]

theorem retention_edges :
    retentionMet 5 = .established ∧
    retentionMet 4 = .negated := by
  unfold retentionMet
  decide

@[legal_model] def recordsRetention (complete : FactStatus) (years : Nat) : FactStatus :=
  complete.and (retentionMet years)

theorem recordsRetention_iff (c : FactStatus) (y : Nat) :
    recordsRetention c y = .established ↔
      c = .established ∧ 5 ≤ y := by
  unfold recordsRetention
  rw [FactStatus.and_eq_established_iff, retentionMet_iff]

/-! ## 第 55 条 证照变更与产权过户 -/

@[legal_model] def transferDocuments (auctionCertificate materials : FactStatus) : FactStatus :=
  auctionCertificate.and materials

theorem transferDocuments_iff (c m : FactStatus) :
    transferDocuments c m = .established ↔
      c = .established ∧ m = .established :=
  FactStatus.and_eq_established_iff c m

/-! ## 法源与模型登记 -/

@[legal_model] def moduleJudgments :=
  (reEntrustViolation, principalRepresentation, bidderRepresentation, mayWithdraw,
   withdrawalCharge, bidBinding, withdrawalEffective, contractComplete,
   announcementTimely, announcementRequirement, announcementComplete, announcementChannel,
   displayTimely, displayRequirement, rulesAnnouncedOk, bidEffective, stopAuction,
   noReserveAnnounced, saleConcluded, saleConfirmation, recordSigned,
   retentionMet, recordsRetention, transferDocuments)

@[legal_model] def statuteModel :=
  LegalModel.mk
    { source := art20Text, methods := [.literal, .systematic]
      supporting :=
        [⟨art26Text, .relatedProvision, "第二十六条允许委托人自行办理或由代理人办理委托手续。"⟩,
         ⟨art29Text, .relatedProvision, "第二十九条规定拍卖开始前撤回及费用负担。"⟩,
         ⟨art34Text, .relatedProvision, "第三十四条允许竞买人自行参加或委托代理人参加竞买。"⟩,
         ⟨art36Text, .relatedProvision, "第三十六条规定应价不得撤回及更高应价使原应价丧失约束力。"⟩,
         ⟨art44Text, .relatedProvision, "第四十四条列举委托拍卖合同应载明的九项事项。"⟩,
         ⟨art45Text, .relatedProvision, "第四十五条规定拍卖日七日前发布公告。"⟩,
         ⟨art46Text, .relatedProvision, "第四十六条列举拍卖公告应载明的事项。"⟩,
         ⟨art47Text, .relatedProvision, "第四十七条规定公告通过报纸或其他新闻媒介发布。"⟩,
         ⟨art48Text, .relatedProvision, "第四十八条规定展示期限不得少于两日。"⟩,
         ⟨art49Text, .relatedProvision, "第四十九条规定拍卖前宣布拍卖规则和注意事项。"⟩,
         ⟨art50p1Text, .relatedProvision, "第五十条第一款规定无保留价应于拍卖前说明。"⟩,
         ⟨art50p2Text, .relatedProvision, "第五十条第二款规定最高应价未达保留价不发生效力并应停止拍卖。"⟩,
         ⟨art51Text, .relatedProvision, "第五十一条规定落槌或其他公开表示买定确认后成交。"⟩,
         ⟨art52Text, .relatedProvision, "第五十二条规定成交后签署成交确认书。"⟩,
         ⟨art53Text, .relatedProvision, "第五十三条规定拍卖笔录及签名。"⟩,
         ⟨art54p1Text, .relatedProvision, "第五十四条第一款规定妥善保管完整账簿、拍卖笔录和其他资料。"⟩,
         ⟨art54p2Text, .relatedProvision, "第五十四条第二款规定自委托拍卖合同终止之日起不少于五年。"⟩,
         ⟨art55Text, .relatedProvision, "第五十五条规定持成交证明和有关材料办理证照变更、产权过户。"⟩]
      conclusion := "拍卖人接受委托后未经委托人同意不得转委托其他拍卖人；委托人、竞买人可以自行办理或由代理人办理。拍卖开始前委托人可以撤回标的，撤回时按约定支付费用，未约定的支付为拍卖支出的合理费用。竞买人一经应价不得撤回，仅在他人更高应价时原应价丧失约束力。委托拍卖合同应载明九项事项；拍卖人应于拍卖日七日前发布公告，公告应载明五项事项并通过报纸或其他新闻媒介发布；拍卖前应展示标的且展示时间不少于两日。拍卖前应宣布拍卖规则和注意事项；无保留价的应说明，有保留价而最高应价未达保留价时该应价不发生效力并应停止拍卖。最高应价经落槌或其他公开表示买定确认后成交；成交后签署成交确认书，笔录应由拍卖师、记录人签名，成交的还应由买受人签名；账簿、笔录和其他资料自委托拍卖合同终止之日起保管不少于五年；需要办理证照变更、产权过户的持成交证明和有关材料办理。"
      scopeNote := "只判程序要件的成立与期限边界，不判违反程序的具体制裁（除法律另有规定外），不涉及第 56、57、66 条佣金规则（由 AuctionCommission 模块覆盖）。"
      assumptions := ["期限按整数日计，起算与届满已折算为距拍卖日的日数", "撤回费用中的约定数额与合理费用为外部给定整数", "成交以最高应价已发生效力为前提输入"]
      externalFacts := ["是否接受委托、是否经委托人同意转委托", "是否在拍卖开始前撤回及约定费用", "其他竞买人的更高应价数额", "公告、合同、笔录、账簿等文件的实际内容与日期", "标的是否需要依法办理证照变更、产权过户"] }
    moduleJudgments

end CnLaw.Semantics.AuctionProcedureRules
