import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国证券法》上市公司收购方式、交易限制和退出
2019-12-28 修订公布，2020-03-01 施行。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html

第62、67、70、72条逐阶段核方式与交易，第74、75条分开期限届满和收购完成。
每次只核一宗交易中的一个阶段。冲突证据填未定。除明示者外，否定仅指
本项条件不满足，不表示交易获准。主体和股票范围不能确认时不作个案处置。
-/

namespace CnLaw.Semantics.ListedAcquisition.OfferAndExit
open CnLaw CnLaw.Organization CnLaw.TimePeriod CnLaw.Interpretation

/-- 当前阶段的收购方式类别。其他方式的合法性另行核定。 -/
@[legal_model, legal_non_action] inductive Route where
  | offer
  | agreement
  | other
  deriving DecidableEq, Repr

@[legal_model] def routes : LegalModel (List Route) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 62 "1" "投资者可以采取要约收购、协议收购及其他合法方式收购上市公司。"
     methods := [.literal]
     conclusion := "要约和协议均明列，其他方式须有合法性依据。"
     scopeNote := "只列投资者收购上市公司的方式，不推定个案满足全部条件。" },
   [.offer, .agreement, .other]⟩

@[legal_model] def routeTerms : LegalModel.EnumerationMapping routes where
  entries := [("要约收购", [.offer]), ("协议收购", [.agreement]), ("其他合法方式", [.other])]

@[legal_model] def available : LegalModel (Option Route → FactStatus → FactStatus) :=
  ⟨{ routes.reading with
     externalFacts := ["当前方式及未明列方式的合法性。"] },
   fun route lawful => match route with
   | none => .undetermined
   | some .other => lawful
   | some r => .ofBool (routes.expected.contains r)⟩

theorem acquisition_route_scope (r : Option Route) (l : FactStatus) :
    (available.expected r l = .established ↔
       r = some .offer ∨ r = some .agreement ∨ (r = some .other ∧ l = .established)) ∧
    (available.expected r l = .negated ↔ r = some .other ∧ l = .negated) := by
  cases r with
  | none => cases l <;> decide
  | some r => cases r <;> cases l <;> decide

/-- 只检查要约本身约定的日数。实际期间及其是否经过另核。 -/
@[legal_model] def duration : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 67 "1" "收购要约约定的收购期限不得少于三十日，并不得超过六十日。"
     methods := [.literal]
     conclusion := "不得少于和不得超过都允许本数，两项同时满足才合限。"
     scopeNote := "只检查约定日数，不判变更、延期或实际起止。"
     externalFacts := ["要约约定的收购期限（日），未核定时为空。"] },
   fun days => match days with
   | none => .undetermined
   | some n => .ofBool (decide (30 ≤ n ∧ n ≤ 60))⟩

theorem offer_days_range (d : Option Nat) :
    (duration.expected d = .established ↔ ∃ n, d = some n ∧ 29 < n ∧ n < 61) ∧
    (duration.expected d = .undetermined ↔ d = none) := by
  cases d with
  | none => simp [duration]
  | some n =>
    have eq : (29 < n ∧ n < 61) ↔ (30 ≤ n ∧ n ≤ 60) := by omega
    simp only [Option.some.injEq, exists_eq_left', eq]
    by_cases lo : 30 ≤ n <;> by_cases hi : n ≤ 60 <;> simp [duration, lo, hi, FactStatus.ofBool]

theorem offer_days_neighbors (n : Nat) (h : n = 30 ∨ n = 60) :
    duration.expected n = .established ∧
    duration.expected (some (n - 1)) = (if n = 30 then .negated else .established) ∧
    duration.expected (some (n + 1)) = (if n = 60 then .negated else .established) := by
  rcases h with rfl | rfl <;> decide

/-- 同一要约收购阶段，主体指收购人，标的限被收购公司的股票。
两个偏离事实分别针对拟买入的形式和条件，不适用于卖出。 -/
@[legal_model] structure Deal where
  route : Option Route
  acquirer : FactStatus
  inPeriod : FactStatus
  outsideForm : FactStatus
  excessTerms : FactStatus

/-- 第一项为卖出禁令，后两项为买入禁令的并列读法与累积读法。 -/
@[legal_model] def bans : LegalModel (Deal → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 70 "1" "采取要约收购方式的，收购人在收购期限内，不得卖出被收购公司的股票，也不得采取要约规定以外的形式和超出要约的条件买入被收购公司的股票。"
     supporting := [⟨routes.reading.source, .relatedProvision, "按当前阶段识别要约收购。"⟩]
     methods := [.literal, .systematic]
     conclusion := "卖出只查主体、方式和期间。买入时，和可连接两个受禁止的偏离，也可连接同一次买入的两个必要特征。"
     scopeNote := "仅核本条禁令，非要约阶段或主体未确认时不作判断。"
     externalFacts := ["阶段方式、收购人身份、是否在收购期限内、形式是否在要约外、条件是否超出要约。"] },
   fun d =>
     if d.route = some .offer ∧ d.acquirer = .established then
       (d.inPeriod, d.inPeriod.and (d.outsideForm.or d.excessTerms),
        d.inPeriod.and (d.outsideForm.and d.excessTerms))
     else (.undetermined, .undetermined, .undetermined)⟩

theorem takeover_bans_scope (d : Deal)
    (h : d.route ≠ some .offer ∨ d.acquirer ≠ .established) :
    bans.expected d = (.undetermined, .undetermined, .undetermined) := by
  simp [bans, show ¬(d.route = some .offer ∧ d.acquirer = .established) by grind]

theorem takeover_bans_active (f t : FactStatus) :
    let b := bans.expected ⟨some .offer, .established, .established, f, t⟩
    b.1 = .established ∧
    (b.2.1 = .established ↔ f = .established ∨ t = .established) ∧
    (b.2.1 = .negated ↔ f = .negated ∧ t = .negated) ∧
    (b.2.2 = .established ↔ f = .established ∧ t = .established) ∧
    (b.2.2 = .negated ↔ f = .negated ∨ t = .negated) := by
  cases f <;> cases t <;> decide

theorem takeover_bans_timing (f t : FactStatus) :
    bans.expected ⟨some .offer, .established, .negated, f, t⟩ =
      (.negated, .negated, .negated) ∧
    bans.expected ⟨some .offer, .established, .undetermined, f, t⟩ =
      (.undetermined, if f = .negated ∧ t = .negated then .negated else .undetermined,
       if f = .negated ∨ t = .negated then .negated else .undetermined) := by
  cases f <;> cases t <;> decide

@[legal_model] def purchaseReadings : LegalModel (Candidate Deal × Candidate Deal) :=
  ⟨{ bans.reading with scopeNote := "比较同一收购人期内拟买入的两种文义，不预判采纳。" },
   let parallelBan : Candidate Deal :=
     { id := "offer-independent"
       provisionId := "cn_03_013#70.1"
       methods := [.literal, .systematic]
       basis := { kind := .statutoryText, sourceTitle := "中华人民共和国证券法第七十条"
                  scopeNote := "分别约束形式和条件，避免只偏离其中一项即可规避要约。" }
       status := .admissibleOpen
       applies := fun d => d.route = some .offer ∧ d.acquirer = .established ∧ d.inPeriod = .established
       holds := fun d => (bans.expected d).2.1 = .established }
   (parallelBan, { parallelBan with
      id := "offer-cumulative"
      methods := [.literal]
      basis := { parallelBan.basis with scopeNote := "把和连接的两项合读为一次买入的复合限定。" }
      holds := fun d => (bans.expected d).2.2 = .established })⟩

theorem takeover_purchase_divergence :
    DisagreeOn (fun d => purchaseReadings.expected.1.applies d ∧ purchaseReadings.expected.2.applies d)
      purchaseReadings.expected.1.holds purchaseReadings.expected.2.holds := by
  exact ⟨⟨some .offer, .established, .established, .established, .negated⟩,
    ⟨⟨rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩, Or.inl ⟨rfl, by intro h; cases h⟩⟩

/-- 两项偏离事实均已查明时，恰有一项偏离才会改变买入禁令结论。 -/
theorem takeover_single_departure (f t : FactStatus)
    (hf : f ≠ .undetermined) (ht : t ≠ .undetermined) :
    let b := bans.expected ⟨some .offer, .established, .established, f, t⟩
    b.2.1 ≠ b.2.2 ↔ f ≠ t := by
  cases f <;> cases t <;> first | contradiction | decide

/-- 拟议组合是否落入本条许可。否定不能推出分开办理违法。 -/
@[legal_model] def custody :
    LegalModel (Option Route → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 72 "1" "采取协议收购方式的，协议双方可以临时委托证券登记结算机构保管协议转让的股票，并将资金存放于指定的银行。"
     supporting := [⟨routes.reading.source, .relatedProvision, "识别协议收购阶段。"⟩]
     methods := [.literal]
     conclusion := "协议双方可选用临时保管和指定银行存款的组合，并不因此负有采用义务。"
     scopeNote := "只核整套安排。不判断单独一项另有何依据。"
     externalFacts := ["当前方式、是否协议双方、是否临时委托证券登记结算机构保管协议转让的股票、是否将资金存放于指定银行。"] },
   fun r parties shares funds =>
     if r = some .agreement ∧ parties = .established then shares.and funds else .undetermined⟩

theorem takeover_custody_package (r : Option Route) (p s f : FactStatus) :
    let c := custody.expected r p s f
    (c = .established ↔ r = some .agreement ∧ p = .established ∧ s = .established ∧ f = .established) ∧
    (c = .negated ↔ r = some .agreement ∧ p = .established ∧ (s = .negated ∨ f = .negated)) := by
  by_cases h : r = some .agreement ∧ p = .established
  · rcases h with ⟨rfl, rfl⟩
    cases s <;> cases f <;> decide
  · simp [custody, h]
    grind

/-- 输出为交易所终止上市义务、剩余股东向收购人按要约同等条件出售的权利。
第三项核某一拟售条件是否匹配该权利，参照不明时不推定同等。 -/
@[legal_model] def expiry :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 74 "1" "收购期限届满，被收购公司股权分布不符合证券交易所规定的上市交易要求的，该上市公司的股票应当由证券交易所依法终止上市交易；其余仍持有被收购公司股票的股东，有权向收购人以收购要约的同等条件出售其股票，收购人应当收购。"
     methods := [.literal]
     conclusion := "届满与股权分布不符合上市交易要求共同触发依法终止上市。仍持股者享有同条件出售权，收购人负对应承购义务。"
     scopeNote := "第二项表示权利和对应义务的关系，不判断实际行权、支付或已经退市。缺少要约参照时不拟制价格。"
     externalFacts := ["收购期限届满、股权分布不符合交易所上市交易要求、属于其余仍持股的股东、拟售条件与要约相同（无可比要约时未定）。"] },
   fun elapsed fails remaining equalTerms =>
     let delist := elapsed.and fails
     if remaining = .established then (delist, delist, delist.and equalTerms)
     else (delist, .undetermined, .undetermined)⟩

theorem takeover_delisting_trigger (e f r a : FactStatus) :
    let x := (expiry.expected e f r a).1
    (x = .established ↔ e = .established ∧ f = .established) ∧
    (x = .negated ↔ e = .negated ∨ f = .negated) := by
  cases e <;> cases f <;> cases r <;> cases a <;> decide

theorem takeover_residual_right (e f r a : FactStatus) :
    let x := (expiry.expected e f r a).2
    (x.1 = .established ↔ r = .established ∧ e = .established ∧ f = .established) ∧
    (x.1 = .negated ↔ r = .established ∧ (e = .negated ∨ f = .negated)) ∧
    (x.2 = .established ↔ r = .established ∧ e = .established ∧ f = .established ∧ a = .established) ∧
    (x.2 = .negated ↔ r = .established ∧ (e = .negated ∨ f = .negated ∨ a = .negated)) := by
  cases a <;> cases e <;> cases f <;> cases r <;> decide

@[legal_model] def conversion : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 74 "2" "收购行为完成后，被收购公司不再具备股份有限公司条件的，应当依法变更企业形式。"
     methods := [.literal]
     conclusion := "完成收购后，不再具备股份有限公司条件才触发依法变更企业形式义务。"
     scopeNote := "股权分布不符合上市要求不能代替公司形态判断。"
     externalFacts := ["收购已完成、被收购公司仍具备股份有限公司条件。"] },
   fun done retains => done.and retains.not⟩

theorem takeover_conversion_trigger (c r : FactStatus) :
    (conversion.expected c r = .established ↔ c = .established ∧ r = .negated) ∧
    (conversion.expected c r = .negated ↔ c = .negated ∨ r = .established) := by
  cases c <;> cases r <;> decide

theorem takeover_delist_without_conversion (r a : FactStatus) :
    (expiry.expected .established .established r a).1 = .established ∧
    conversion.expected .established .established = .negated := by
  cases r <;> exact ⟨rfl, rfl⟩

/-- 第75条原始日历窗口。covered 表示收购人持有目标上市公司股票。
完成当日不明先后，不判当日交易。只检查本条，不推导窗口外可自由转让。 -/
@[legal_model] def lockup :
    LegalModel (FactStatus → Option Ymd → Option Ymd → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 75 "1" "在上市公司收购中，收购人持有的被收购的上市公司的股票，在收购行为完成后的十八个月内不得转让。"
     methods := [.literal]
     conclusion := "从收购完成后计算十八个公历月，期间内收购人持有的目标股票不得转让。"
     scopeNote := "只查完成日以后的原始限售窗口，未判顺延、例外或其他限售依据。"
     assumptions := ["不计完成日，末月对应日计入，无对应日取月末。完成日及更早日期不作结论。"]
     externalFacts := ["主体及标的相符、收购完成日期、拟转让日期。"] },
   fun covered completed proposed =>
     match completed, proposed with
     | some c, some p =>
       if covered = .established ∧ p.valid = true ∧ c.toOrdinal < p.toOrdinal then
         match c.addMonthsClamped? 18 with
         | some last => .ofBool (decide (p.toOrdinal ≤ last.toOrdinal))
         | none => .undetermined
       else .undetermined
     | _, _ => .undetermined⟩

theorem takeover_lock_missing (s : FactStatus) (c p : Option Ymd)
    (h : c = none ∨ p = none ∨ s ≠ .established) :
    lockup.expected s c p = .undetermined := by
  cases c <;> cases p <;> simp [lockup] at * <;> simp [h]

theorem takeover_lock_invalid (s : FactStatus) (c p : Ymd)
    (h : c.valid = false ∨ p.valid = false ∨ p.toOrdinal ≤ c.toOrdinal) :
    lockup.expected s c p = .undetermined := by
  rcases h with h | h | h
  · simp [lockup, Ymd.addMonthsClamped?, h]
  · simp [lockup, h]
  · simp [lockup, Nat.not_lt.mpr h]

theorem takeover_lock_window (c p last : Ymd) (hc : c.addMonthsClamped? 18 = some last)
    (hp : p.valid = true) (after : c.toOrdinal < p.toOrdinal) :
    (lockup.expected .established c p = .established ↔ p.toOrdinal ≤ last.toOrdinal) ∧
    (lockup.expected .established c p = .negated ↔ last.toOrdinal < p.toOrdinal) := by
  by_cases h : p.toOrdinal ≤ last.toOrdinal <;>
    simp [lockup, hc, hp, after, h, FactStatus.ofBool] <;> omega

theorem takeover_lock_neighbors (c before last next : Ymd)
    (hc : c.addMonthsClamped? 18 = some last)
    (hb : before.valid = true) (hn : next.valid = true)
    (after : c.toOrdinal < before.toOrdinal)
    (prev : before.toOrdinal + 1 = last.toOrdinal) (succ : last.toOrdinal + 1 = next.toOrdinal) :
    lockup.expected .established c before = .established ∧
    lockup.expected .established c last = .established ∧
    lockup.expected .established c next = .negated := by
  have hv := (addMonthsClamped?_valid hc).2
  exact ⟨(takeover_lock_window c before last hc hb after).1.mpr (by omega),
    (takeover_lock_window c last last hc hv (by omega)).1.mpr (by omega),
    (takeover_lock_window c next last hc hn (by omega)).2.mpr (by omega)⟩

example : lockup.expected .established (some ⟨2022,8,31⟩) (some ⟨2024,2,29⟩) = .established ∧
    lockup.expected .established (some ⟨2022,8,31⟩) (some ⟨2024,3,1⟩) = .negated := by decide

example : expiry.expected .established .established .established .undetermined =
    (.established, .established, .undetermined) := by rfl

example :
    [routes.reading, available.reading, duration.reading, bans.reading, purchaseReadings.reading,
     custody.reading, expiry.reading, conversion.reading, lockup.reading].map
      (fun r => (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)) =
      [[(62,"1")], [(62,"1")], [(67,"1")], [(70,"1"), (62,"1")], [(70,"1"), (62,"1")],
       [(72,"1"), (62,"1")], [(74,"1")], [(74,"2")], [(75,"1")]] := by rfl

end CnLaw.Semantics.ListedAcquisition.OfferAndExit
