import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》第48至53条：拍前展示、应价与成交文书
2015-04-24 第二次修正并施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_d43e5c5380444abb9b2e4522e2e6fbcf.html

逐一核对同一场拍卖的同一标的。展示与宣布检查履行，保留价分流检查义务触发。
对已有最高应价的拍卖，先查该应价是否因未达保留价而不生效，再查拍卖师的确认。
末两条分别查询成交确认书和拍卖笔录的签署义务，不以签名反推成交。
-/

namespace CnLaw.Semantics.Auction.SaleProcedure
open CnLaw CnLaw.Organization

/-- 拍卖人拍前展示的计入日数、提供查看条件和有关资料三个要件。 -/
@[legal_model] def exhibition : LegalModel (Option Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 48 "1"
        "拍卖人应当在拍卖前展示拍卖标的，并提供查看拍卖标的的条件及有关资料。拍卖标的的展示时间不得少于两日。"
     methods := [.literal]
     conclusion := "只计拍前展示，满两日即达时长下限，另须提供查看条件及有关资料。"
     scopeNote := "仅查三项是否全部履行，不推断拍卖效力。"
     externalFacts := ["拍前依法计入的展示日数，未展示计零，日数待核用 none。", "拍卖人提供条件及资料的事实。"] },
   fun days access materials =>
     let duration := match days with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (2 ≤ n))
     duration.and (access.and materials)⟩

theorem auction_display_known (n : Nat) (a m : FactStatus) :
    exhibition.expected (some n) a m =
      if n < 2 ∨ a = .negated ∨ m = .negated then .negated
      else if a = .established ∧ m = .established then .established else .undetermined := by
  cases a <;> cases m <;> by_cases h : 2 ≤ n <;>
    simp [exhibition, h, ← Nat.not_le, FactStatus.ofBool] <;> rfl

theorem auction_display_missing (a m : FactStatus) :
    exhibition.expected none a m =
      if a = .negated ∨ m = .negated then .negated else .undetermined := by
  cases a <;> cases m <;> decide

theorem auction_display_margin (a m : FactStatus) :
    exhibition.expected (some 1) a m = .negated ∧
    exhibition.expected (some 2) a m = a.and m ∧
    exhibition.expected (some 3) a m = a.and m := by
  cases a <;> cases m <;> decide

/-- 只计拍卖师在拍卖开始前作出的宣布，分别核实两项内容。 -/
@[legal_model] def briefing : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 49 "1"
        "拍卖师应当于拍卖前宣布拍卖规则和注意事项。"
     methods := [.literal]
     conclusion := "两项均须在拍卖前宣布，事后补充不能满足拍前要求。"
     scopeNote := "只核拍卖师的宣布，不以拍卖人的展示代替。"
     externalFacts := ["规则、注意事项是否分别由拍卖师于拍前宣布。"] },
   fun rules cautions => rules.and cautions⟩

theorem auction_briefing_both (r c : FactStatus) :
    briefing.expected r c =
      if r = .negated ∨ c = .negated then .negated
      else if r = .established ∧ c = .established then .established else .undetermined := by
  cases r <;> cases c <;> decide

/-- 无保留价用 some (.inl ())，有保留价用 some (.inr 金额)，
金额可待核。外层 none 表示有无保留价尚待查明。 -/
@[legal_model] abbrev Reserve := Option (Unit ⊕ Option Nat)

/-- 拍卖师拍前说明无保留价的义务。 -/
@[legal_model] def disclose : LegalModel (Reserve → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 50 "1"
        "拍卖标的无保留价的，拍卖师应当在拍卖前予以说明。"
     methods := [.literal]
     conclusion := "明确无保留价才触发本款说明义务；金额待核不等于无保留价。"
     scopeNote := "不判断是否已说明或是否有其他告知义务。"
     externalFacts := ["是否设有保留价。"] },
   fun reserve => match reserve with
     | none => .undetermined
     | some (.inl _) => .established
     | some (.inr _) => .negated⟩

/-- 两个分量分别为该应价不生效、拍卖师应停止该标的拍卖。 -/
@[legal_model] def shortfall : LegalModel (Reserve → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 50 "2"
        "拍卖标的有保留价的，竞买人的最高应价未达到保留价时，该应价不发生效力，拍卖师应当停止拍卖标的的拍卖。"
     methods := [.literal]
     conclusion := "两项后果共用严格低于的条件，等价不触发。"
     scopeNote := "已有最高应价。未触发只排除本款事由，不保证成交。"
     externalFacts := ["是否有保留价、保留价与最高应价的整数分数额，缺金额用 none。"] },
   fun reserve bid =>
     let below := match reserve, bid with
       | some (.inl _), _ => FactStatus.negated
       | some (.inr (some r)), some b => FactStatus.ofBool (decide (b < r))
       | some (.inr (some 0)), none => FactStatus.negated
       | _, _ => FactStatus.undetermined
     (below, below)⟩

theorem auction_reserve_routes (b p : Option Nat) :
    disclose.expected (some (.inl ())) = .established ∧
    shortfall.expected (some (.inl ())) b = (.negated, .negated) ∧
    disclose.expected (some (.inr p)) = .negated ∧
    disclose.expected none = .undetermined ∧
    shortfall.expected none b = (.undetermined, .undetermined) ∧
    shortfall.expected (some (.inr none)) b = (.undetermined, .undetermined) ∧
    shortfall.expected (some (.inr p)) none =
      (if p = some 0 then (.negated, .negated) else (.undetermined, .undetermined)) := by
  cases b <;> rcases p with (_ | (_ | n)) <;> exact ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem auction_below_effects (r b : Nat) :
    shortfall.expected (some (.inr (some r))) (some b) =
      if r ≤ b then (.negated, .negated) else (.established, .established) := by
  by_cases h : b < r <;> simp [shortfall, h, Nat.le_of_not_gt, ← Nat.not_lt, FactStatus.ofBool]

theorem auction_reserve_cent (n : Nat) :
    let check := shortfall.expected (some (.inr (some (n+1))))
    check (some n) = (.established, .established) ∧
    check (some (n+1)) = (.negated, .negated) ∧
    check (some (n+2)) = (.negated, .negated) := by
  simp [auction_below_effects]

/-- 两种确认事实均指拍卖师针对同一最高应价的行为。 -/
@[legal_model] structure Bid where
  reserve : Reserve
  highestFen : Option Nat
  hammer : FactStatus
  otherPublic : FactStatus

@[legal_model] def sale : LegalModel (Bid → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 51 "1"
        "竞买人的最高应价经拍卖师落槌或者以其他公开表示买定的方式确认后，拍卖成交。"
     methods := [.literal, .systematic]
     supporting := [⟨shortfall.reading.source, .relatedProvision, "未达保留价的应价不发生效力。"⟩]
     conclusion := "落槌与其他公开表示买定择一即可确认，但不能使未达保留价的应价生效。"
     scopeNote := "判断两条联读下的成交，不处理其他效力障碍或错误落槌的责任。"
     externalFacts := ["同一最高应价、保留价事实和拍卖师两种确认行为。"] },
   fun x => (shortfall.expected x.reserve x.highestFen).1.not.and (x.hammer.or x.otherPublic)⟩

theorem auction_sale_conditions (x : Bid) :
    sale.expected x = .established ↔
      (x.reserve = some (.inl ()) ∨ x.reserve = some (.inr (some 0)) ∨ ∃ r b : Nat,
        x.reserve = some (.inr (some r)) ∧ x.highestFen = some b ∧ r ≤ b) ∧
      (x.hammer = .established ∨ x.otherPublic = .established) := by
  have alt (a b : FactStatus) : a.or b = .established ↔
      a = .established ∨ b = .established := by cases a <;> cases b <;> decide
  simp only [sale, FactStatus.and_eq_established_iff, alt]
  rcases x with ⟨(_ | (u | (_ | r))), (_ | b), h, o⟩ <;>
    simp [shortfall, FactStatus.ofBool, FactStatus.not]
  · cases r <;> simp
  · by_cases hbr : b < r
    · have hn : r ≠ 0 := by omega
      simp [hbr, hn, Nat.not_le.mpr hbr]
    · simp [hbr, Nat.le_of_not_gt hbr]

theorem auction_sale_negative (x : Bid) :
    sale.expected x = .negated ↔
      (shortfall.expected x.reserve x.highestFen).1 = .established ∨
      (x.hammer = .negated ∧ x.otherPublic = .negated) := by
  simp only [sale]
  generalize (shortfall.expected x.reserve x.highestFen).1 = t
  cases t <;> cases x.hammer <;> cases x.otherPublic <;> decide

/-- 本次拍卖中的签署身份。拍卖企业和主持拍卖的拍卖师分列。 -/
@[legal_model, legal_non_action] inductive Signer where
  | buyer | enterprise | auctioneer | recorder
  deriving DecidableEq

@[legal_model] def certificateParties : LegalModel (List Signer) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 52 "1"
        "拍卖成交后，买受人和拍卖人应当签署成交确认书。"
     methods := [.literal]
     conclusion := "签署双方为买受人与拍卖人。"
     scopeNote := "只列本条指定的身份，不判断代理权限。" },
   [.buyer, .enterprise]⟩

@[legal_model] def certificateTerms : LegalModel.EnumerationMapping certificateParties :=
  { entries := [("买受人", [.buyer]), ("拍卖人", [.enterprise])] }

/-- 从同一最高应价推导成交后签署义务。 -/
@[legal_model] def certificate : LegalModel (Bid → Signer → FactStatus) :=
  ⟨{ source := certificateParties.reading.source
     methods := [.systematic]
     supporting := [⟨sale.reading.source, .relatedProvision, "签署义务以成交为前提。"⟩]
     conclusion := "成交后双方均应签署，签署本身不作为本模型的成交条件。"
     scopeNote := "仅查本条在该身份下的义务，否定不表示禁止签字。" },
   fun x who => if who ∈ certificateParties.expected then sale.expected x else .negated⟩

theorem auction_certificate_roles (x : Bid) :
    certificate.expected x .buyer = sale.expected x ∧
    certificate.expected x .enterprise = sale.expected x ∧
    certificate.expected x .auctioneer = .negated ∧
    certificate.expected x .recorder = .negated := ⟨rfl,rfl,rfl,rfl⟩

@[legal_model] def minutesParties : LegalModel (List Signer) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 53 "1"
        "拍卖笔录应当由拍卖师、记录人签名；拍卖成交的，还应当由买受人签名。"
     methods := [.literal]
     conclusion := "拍卖师与记录人为基本签名人，买受人为成交时追加的签名人。"
     scopeNote := "名单涵盖两种情形，具体触发条件另判。" },
   [.auctioneer, .recorder, .buyer]⟩

@[legal_model] def minutesTerms : LegalModel.EnumerationMapping minutesParties :=
  { entries := [("拍卖师", [.auctioneer]), ("记录人", [.recorder]), ("买受人", [.buyer])] }

/-- 已在进行拍卖。按身份分别返回制作义务、签名义务，成交状态可独立核定。
即使无人应价，也可以对未成交的拍卖直接核查笔录。 -/
@[legal_model] def minutes : LegalModel (FactStatus → Signer → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 53 "1"
        "拍卖人进行拍卖时，应当制作拍卖笔录。拍卖笔录应当由拍卖师、记录人签名；拍卖成交的，还应当由买受人签名。"
     methods := [.literal, .systematic]
     supporting := [⟨sale.reading.source, .relatedProvision, "有最高应价时可接入成交判断。"⟩]
     conclusion := "进行拍卖即须制作和基本签名，仅买受人的追加签名取决于成交。"
     scopeNote := "只判本条指定身份的义务，不推定已经制作或签名。"
     externalFacts := ["本场是否成交。"] },
   fun sold who =>
     (FactStatus.ofBool (decide (who = .enterprise)),
      if who ∈ minutesParties.expected then
        if who = .buyer then sold else .established
      else .negated)⟩

theorem auction_minutes_roles (sold : FactStatus) :
    minutes.expected sold .enterprise = (.established, .negated) ∧
    minutes.expected sold .auctioneer = (.negated, .established) ∧
    minutes.expected sold .recorder = (.negated, .established) ∧
    minutes.expected sold .buyer = (.negated, sold) := ⟨rfl,rfl,rfl,rfl⟩

/-- 错误落槌不能补足价差，但未成交不解除基本笔录义务。 -/
theorem auction_hammer_short (r b : Nat) (other : FactStatus) (h : b < r) :
    let x : Bid := ⟨some (.inr (some r)), some b, .established, other⟩
    sale.expected x = .negated ∧ certificate.expected x .enterprise = .negated ∧
    minutes.expected (sale.expected x) .buyer = (.negated, .negated) ∧
    minutes.expected (sale.expected x) .recorder = (.negated, .established) := by
  dsimp only
  rw [(auction_certificate_roles _).2.1, (auction_minutes_roles _).2.2.2,
      (auction_minutes_roles _).2.2.1]
  simp [sale, auction_below_effects, Nat.not_le.mpr h]
  cases other <;> decide

/-- 等价时，其他公开确认即足，一并触发两份文书上的买受人义务。 -/
theorem auction_public_at_reserve (r : Nat) (hammer : FactStatus) :
    let x : Bid := ⟨some (.inr (some r)), some r, hammer, .established⟩
    certificate.expected x .buyer = .established ∧
    (minutes.expected (sale.expected x) .buyer).2 = .established := by
  dsimp only
  rw [(auction_certificate_roles _).1, (auction_minutes_roles _).2.2.2]
  simp [sale, auction_below_effects]
  cases hammer <;> decide

theorem auction_missing_price (n : Nat) (hammer : FactStatus) :
    let x : Bid := ⟨some (.inr (some (n+1))), none, hammer, .established⟩
    certificate.expected x .enterprise = .undetermined ∧
    (minutes.expected (sale.expected x) .buyer).2 = .undetermined ∧
    (minutes.expected (sale.expected x) .auctioneer).2 = .established := by
  cases hammer <;> exact ⟨rfl,rfl,rfl⟩

example : sale.expected ⟨some (.inr (some 100)), some 100, .negated, .negated⟩ = .negated := rfl
example : sale.expected ⟨some (.inl ()), none, .established, .undetermined⟩ = .established := rfl

-- 按法条顺序分别锁定主引和辅引的条、款。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [exhibition.reading, briefing.reading, disclose.reading, shortfall.reading, sale.reading,
     certificateParties.reading, certificate.reading, minutesParties.reading, minutes.reading].map
      (fun r => (loc r.source, r.supporting.map (fun s => loc s.source))) =
    [((48,"1"), []), ((49,"1"), []), ((50,"1"), []), ((50,"2"), []),
     ((51,"1"), [(50,"2")]), ((52,"1"), []), ((52,"1"), [(51,"1")]),
     ((53,"1"), []), ((53,"1"), [(51,"1")])] := rfl

end CnLaw.Semantics.Auction.SaleProcedure
