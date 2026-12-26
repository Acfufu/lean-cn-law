import CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTiming
import CnLaw.Semantics.Economic.Taxation.UrbanMaintenanceTaxRates

/-!
# 城建税两税分别核对时，区分时点缺失、错配与扣缴缺口

[《中华人民共和国城市维护建设税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193055/content.html)（2021-09-01 起施行的版本）。
两项均适用时，任一项已证发生时点不同或未同时缴纳，就能排除合并符合。时点缺失本身不足以排除。证明把原来要求时点齐全的肯定条件扩展到任意证据，并分别刻画主体、授权、报备及扣缴缺口何时可排除。
-/

namespace CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTiming

theorem taxpayer_negated_iff (v c : FactStatus) :
    taxpayer.expected v c = .negated ↔ v = .negated ∧ c = .negated := by
  exact FactStatus.or_eq_negated_iff v c

theorem discretion_negated_iff (n c i r : FactStatus) :
    (relief.expected n c i r).mayPrescribe = .negated ↔
      n = .negated ∨ c = .negated := by
  exact FactStatus.and_eq_negated_iff n c

theorem reporting_gap_negated_iff (n c i r : FactStatus) :
    (relief.expected n c i r).reportingGap = .negated ↔
      i = .negated ∨ r = .established := by
  simp only [relief, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem timing_established_iff (x : PairEvidence) :
    timing.expected x = .established ↔
      (∃ t, x.principalAccrual = some t ∧ x.localAccrual = some t) ∧
      x.paidTogether = .established := by
  rcases x with ⟨_ | a, _ | b, p⟩ <;> simp [timing, FactStatus.and_eq_established_iff]
  simp [eq_comm]

theorem timing_negated_iff (x : PairEvidence) :
    timing.expected x = .negated ↔
      (∃ a b, x.principalAccrual = some a ∧ x.localAccrual = some b ∧ a ≠ b) ∨
      x.paidTogether = .negated := by
  rcases x with ⟨_ | a, _ | b, p⟩ <;> simp [timing, FactStatus.and_eq_negated_iff]

theorem paired_established_iff (v c : PairEvidence) :
    bothTaxes.expected v c = .established ↔
      ((∃ t, v.principalAccrual = some t ∧ v.localAccrual = some t) ∧
        v.paidTogether = .established) ∧
      ((∃ t, c.principalAccrual = some t ∧ c.localAccrual = some t) ∧
        c.paidTogether = .established) := by
  simp only [bothTaxes, FactStatus.and_eq_established_iff, timing_established_iff]

theorem paired_negated_iff (v c : PairEvidence) :
    bothTaxes.expected v c = .negated ↔
      ((∃ a b, v.principalAccrual = some a ∧ v.localAccrual = some b ∧ a ≠ b) ∨
        v.paidTogether = .negated) ∨
      ((∃ a b, c.principalAccrual = some a ∧ c.localAccrual = some b ∧ a ≠ b) ∨
        c.paidTogether = .negated) := by
  simp only [bothTaxes, FactStatus.and_eq_negated_iff, timing_negated_iff]

theorem partial_dates_reveal_failure (a b : Nat) (h : a ≠ b) (d : Option Nat) :
    bothTaxes.expected ⟨some a, none, .undetermined⟩
      ⟨none, d, .undetermined⟩ = .undetermined ∧
    bothTaxes.expected ⟨some a, some b, .undetermined⟩
      ⟨none, d, .undetermined⟩ = .negated := by
  constructor
  · cases d <;> rfl
  · exact (paired_negated_iff _ _).mpr (.inl (.inl ⟨a, b, rfl, rfl, h⟩))

theorem agent_negated_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).agent = .negated ↔ v = .negated ∧ c = .negated := by
  exact FactStatus.or_eq_negated_iff v c

theorem vat_gap_established_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).vatGap = .established ↔
      v = .established ∧ x = .negated := by
  simp only [withholding, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem vat_gap_negated_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).vatGap = .negated ↔
      v = .negated ∨ x = .established := by
  simp only [withholding, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem consumption_gap_negated_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).consumptionGap = .negated ↔
      c = .negated ∨ y = .established := by
  simp only [withholding, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-! ### 第三、七、八条各第一款：一笔主税的缴纳和扣缴分开核验

国家税务总局公告2021年第26号第五项（2021-09-01施行）
https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194992/content.html
缴纳期限的起止日由外部核定。第三项免抵税额另核。
-/

open CnLaw CnLaw.Semantics.UrbanMaintenanceTaxRates

@[legal_source] def exclusionSource : LawSource.SourceText :=
  ⟨⟨.registered "cn_05_057", "2020-08-11", .ordinary 3, "1"⟩,
    "对进口货物或者境外单位和个人向境内销售劳务、服务、无形资产缴纳的增值税、消费税税额，不征收城市维护建设税。"⟩

@[legal_model] def chargeable : LegalModel (Option TaxSourceKind → FactStatus → FactStatus) :=
  ⟨{ source := exclusionSource
     methods := [.literal]
     conclusion := "本笔有对应应缴城建税，须通过来源筛选且其他应缴条件成立。"
     scopeNote := "按每笔税额判断，来源未明时仍可据其他条件排除。"
     externalFacts := ["业务来源及除第三条外的应缴条件，含计税与减免结论。"] },
   fun src due =>
     let scope : FactStatus := match src with
       | none => .undetermined
       | some k => if isSubjectToUmct k then .established else .negated
     scope.and due⟩

/-- 已核定的缴纳期限用首日及首末日之差表示。零跨度包括首日。 -/
@[legal_auxiliary "在已核定的闭区间内核对单个日序，缺证保留待定"]
def inWindow (period : Option (Nat × Nat)) (day : Option Nat) : FactStatus :=
  match period, day with
  | some (first, span), some d =>
    if first ≤ d ∧ d ≤ first + span then .established else .negated
  | _, _ => .undetermined

@[legal_model] structure PaymentRecord where
  principalAccrual : Option Nat
  localAccrual : Option Nat
  period : Option (Nat × Nat)
  principalDay : Option Nat
  localDay : Option Nat
  samePlace : FactStatus
  bundled : FactStatus

@[legal_model] def paymentGap :
    LegalModel (Option TaxSourceKind → FactStatus → PaymentRecord → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_057", "2020-08-11", .ordinary 7, "1"⟩,
       "城市维护建设税的纳税义务发生时间与增值税、消费税的纳税义务发生时间一致，分别与增值税、消费税同时缴纳。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨exclusionSource,
       .relatedProvision, "不征收的税额无本笔同时缴纳缺口。"⟩]
     conclusion := "对应城建税应缴且发生时点不一致或未按同地、同期限一并缴纳要求办理，方确认缺口。"
     scopeNote := "逐笔核验普通缴纳。国家税务总局公告2021年第26号第五项口径，不推算期限，不处理免抵税额专门申报。"
     externalFacts := ["两项义务发生时点，同地及一并办理事实，主税适用缴纳期限和两笔缴纳日序。"] },
   fun src due x =>
     let joint := (x.samePlace.and x.bundled).and
       ((inWindow x.period x.principalDay).and (inWindow x.period x.localDay))
     (chargeable.expected src due).and
       (timing.expected ⟨x.principalAccrual, x.localAccrual, joint⟩).not⟩

@[legal_model] def eventGap :
    LegalModel (Option TaxSourceKind → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_057", "2020-08-11", .ordinary 8, "1"⟩,
       "城市维护建设税的扣缴义务人为负有增值税、消费税扣缴义务的单位和个人，在扣缴增值税、消费税的同时扣缴城市维护建设税。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨exclusionSource,
       .relatedProvision, "有主税扣缴义务仍须先排除本笔不征。"⟩]
     conclusion := "仅核本项主税已经发生的扣缴事件中是否漏掉同步扣缴城建税。"
     scopeNote := "未发生主税扣缴即无该事件中的同步缺口，不评价主税违法或将来履行。"
     externalFacts := ["来源、其他应缴条件、本税种扣缴义务、实际扣缴事件及同步扣缴证据。"] },
   fun src due duty occurred joint =>
     (chargeable.expected src due).and (duty.and (occurred.and joint.not))⟩

theorem chargeable_iff (s : Option TaxSourceKind) (d : FactStatus) :
    chargeable.expected s d = .established ↔ s = some .domesticTaxable ∧ d = .established := by
  cases s with
  | none => cases d <;> decide
  | some k => cases k <;> cases d <;> decide

theorem excluded_gaps (s : TaxSourceKind)
    (h : s = .importedGoods ∨ s = .overseasToDomesticSupply)
    (d a e j : FactStatus) (x : PaymentRecord) :
    paymentGap.expected (some s) d x = .negated ∧
    eventGap.expected (some s) d a e j = .negated := by
  rcases h with rfl | rfl <;>
    simp [paymentGap, eventGap, chargeable, isSubjectToUmct, FactStatus.negated_and]

theorem payment_gap_iff (s : Option TaxSourceKind) (d : FactStatus) (x : PaymentRecord) :
    paymentGap.expected s d x = .established ↔
      (s = some .domesticTaxable ∧ d = .established) ∧
      ((∃ a b, x.principalAccrual = some a ∧ x.localAccrual = some b ∧ a ≠ b) ∨
       ((x.samePlace = .negated ∨ x.bundled = .negated) ∨
        (inWindow x.period x.principalDay = .negated ∨
         inWindow x.period x.localDay = .negated))) := by
  simp only [paymentGap, FactStatus.and_eq_established_iff, chargeable_iff,
    FactStatus.not_eq_established_iff, timing_negated_iff, FactStatus.and_eq_negated_iff]

theorem window_clear_iff (first span p q t : Nat) :
    paymentGap.expected (some .domesticTaxable) .established
      ⟨some t, some t, some (first, span), some p, some q, .established, .established⟩ =
        .negated ↔
      (first ≤ p ∧ p ≤ first + span) ∧ (first ≤ q ∧ q ≤ first + span) := by
  simp [paymentGap, chargeable, isSubjectToUmct, FactStatus.established_and,
    FactStatus.not_eq_negated_iff, timing_established_iff, FactStatus.and_eq_established_iff,
    inWindow]

theorem event_gap_iff (s : Option TaxSourceKind) (d a e j : FactStatus) :
    eventGap.expected s d a e j = .established ↔
      (s = some .domesticTaxable ∧ d = .established) ∧
      a = .established ∧ e = .established ∧ j = .negated := by
  simp only [eventGap, FactStatus.and_eq_established_iff, chargeable_iff,
    FactStatus.not_eq_established_iff]

theorem vat_agent_without_local_gap (c d : FactStatus) :
    (withholding.expected .established c .undetermined .undetermined).agent = .established ∧
    eventGap.expected (some .overseasToDomesticSupply) d .established .established .negated =
      .negated ∧
    eventGap.expected none .established .established .established .negated = .undetermined ∧
    eventGap.expected (some .domesticTaxable) .established .established .established .negated =
      .established := by
  cases c <;> cases d <;> decide

theorem event_gap_excluded_iff (s : Option TaxSourceKind) (d a e j : FactStatus) :
    eventGap.expected s d a e j = .negated ↔
      ((s = some .importedGoods ∨ s = some .overseasToDomesticSupply) ∨ d = .negated) ∨
      a = .negated ∨ e = .negated ∨ j = .established := by
  simp only [eventGap, chargeable, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]
  cases s with
  | none => simp
  | some k => cases k <;> simp [isSubjectToUmct]

theorem payment_pending_or_wrong_place (t : Nat) (p : Option Nat) :
    paymentGap.expected (some .domesticTaxable) .established
      ⟨some t, some t, none, p, none, .established, .established⟩ = .undetermined ∧
    paymentGap.expected (some .domesticTaxable) .established
      ⟨some t, some t, none, p, none, .negated, .undetermined⟩ = .established := by
  simp [paymentGap, chargeable, isSubjectToUmct, timing, inWindow, FactStatus.and,
    FactStatus.not]

theorem last_day_and_next (first span t : Nat) :
    paymentGap.expected (some .domesticTaxable) .established
      ⟨some t, some t, some (first, span), some (first + span), some (first + span),
        .established, .established⟩ = .negated ∧
    paymentGap.expected (some .domesticTaxable) .established
      ⟨some t, some t, some (first, span), some (first + span + 1), some (first + span + 1),
        .established, .established⟩ = .established := by
  constructor
  · rw [window_clear_iff]
    omega
  · rw [payment_gap_iff]
    simp [inWindow]

example :
    paymentGap.expected (some .domesticTaxable) .established
      ⟨some 7, some 7, some (10, 5), some 10, some 10, .established, .established⟩ = .negated ∧
    paymentGap.expected (some .domesticTaxable) .established
      ⟨some 7, some 7, some (10, 5), some 10, some 10, .established, .negated⟩ = .established ∧
    eventGap.expected (some .domesticTaxable) .established .established .undetermined .negated =
      .undetermined := by decide

theorem payment_gap_excluded_iff (s : Option TaxSourceKind) (d : FactStatus) (x : PaymentRecord) :
    paymentGap.expected s d x = .negated ↔
      chargeable.expected s d = .negated ∨
      ((∃ t, x.principalAccrual = some t ∧ x.localAccrual = some t) ∧
        ((x.samePlace = .established ∧ x.bundled = .established) ∧
          (inWindow x.period x.principalDay = .established ∧
           inWindow x.period x.localDay = .established))) := by
  simp only [paymentGap, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    timing_established_iff, FactStatus.and_eq_established_iff]

theorem unknown_source_payment (t : Nat) :
    paymentGap.expected none .established
      ⟨some t, some t, some (t, 0), some t, some t, .established, .established⟩ = .negated ∧
    paymentGap.expected none .established
      ⟨some t, some t, some (t, 0), some t, some t, .established, .negated⟩ = .undetermined := by
  simp [paymentGap, chargeable, timing, inWindow, FactStatus.and, FactStatus.not]

-- 一并办理尚待核实时，任一缴纳日已越界仍能确认缺口。无越界证据且日期不全则保留待定。
example :
    let gap := fun p q => paymentGap.expected (some .domesticTaxable) .established
      ⟨some 7, some 7, some (10, 5), p, q, .established, .undetermined⟩
    gap (some 9) (some 10) = .established ∧
    gap (some 15) (some 16) = .established ∧
    gap (some 10) none = .undetermined ∧
    gap none (some 15) = .undetermined := by decide

-- 由原始期限和日序分别刻画期内与越界。缺任一证据时，两者均不能成立。
example (w : Option (Nat × Nat)) (d : Option Nat) :
    (inWindow w d = .established ↔
      ∃ a n b, w = some (a, n) ∧ d = some b ∧ a ≤ b ∧ b ≤ a + n) ∧
    (inWindow w d = .negated ↔
      ∃ a n b, w = some (a, n) ∧ d = some b ∧ (b < a ∨ a + n < b)) := by
  rcases w with _ | ⟨a, n⟩ <;> cases d <;> simp [inWindow, and_assoc, exists_and_left]
  omega

-- 同地、一并办理均已证，单独改变缴纳日证据。
example :
    let gap := fun p q => paymentGap.expected (some .domesticTaxable) .established
      ⟨some 7, some 7, some (10, 5), p, q, .established, .established⟩
    gap (some 10) (some 15) = .negated ∧
    gap (some 10) (some 16) = .established ∧
    gap (some 10) none = .undetermined ∧
    gap none (some 15) = .undetermined ∧
    gap none (some 16) = .established := by decide

end CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence
