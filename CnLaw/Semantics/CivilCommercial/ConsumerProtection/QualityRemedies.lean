import CnLaw.Semantics.CivilCommercial.ConsumerProtection.Editions
import CnLaw.Kernel.Organization
import CnLaw.Semantics.CivilCommercial.GeneralProvisions.CivilTimeLimits

/-!
# 消费商品的质量保证、七日有因退货与必要费用

《中华人民共和国消费者权益保护法》第23条第1、2款和第24条。
2013 年 10 月 25 日第二次修正，2014 年 3 月 15 日施行。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_615af9ed6bcd4974bf853dd2e02bc663.html

限为生活消费需要购买并已收取的同一商品。第23条核对同一瑕疵及经营者明示，
第24条另核不符合质量要求的事实。第23条第3款举证责任见 ConsumerDefect。
-/

namespace CnLaw.Semantics.ConsumerProtection.QualityRemedies
open CnLaw CnLaw.Organization CnLaw.Semantics

open CnLaw.Semantics.ConsumerProtection.Editions (family)

/-! ## 第23条 一般保证的例外与明示质量 -/

@[legal_source] def ordinaryText : LawSource.SourceText where
  provision := .fromFamily family .v2013 23 "1"
  quotation := "经营者应当保证在正常使用商品或者接受服务的情况下其提供的商品或者服务应当具有的质量、性能、用途和有效期限；但消费者在购买该商品或者接受该服务前已经知道其存在瑕疵，且存在该瑕疵不违反法律强制性规定的除外。"

/-- 第一项核验正常使用下应具备的质量、性能、用途和有效期限的保证义务。
第二项核验该保证落空。四项中任何应有属性未达到均可录入缺失。 -/
@[legal_model] def ordinary :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ordinaryText
     methods := [.literal]
     conclusion := "正常使用范围内，仅当消费者购买前已经知道该瑕疵且瑕疵不违反法律强制性规定时，排除该项保证。"
     scopeNote := "针对同一商品的特定瑕疵逐项核验。未知不推定为消费者已知，也不推定为瑕疵合法。"
     externalFacts := ["正常使用、购买前已知、违反法律强制性规定、应有属性缺失。"] },
   fun normal known violates missing =>
     let due := normal.and (known.and violates.not).not
     (due, due.and missing)⟩

theorem ordinary_iff (n k v m : FactStatus) :
    (ordinary.expected n k v m).1 = .established ↔
      n = .established ∧ (k = .negated ∨ v = .established) := by
  simp only [ordinary, FactStatus.and_eq_established_iff]
  cases k <;> cases v <;> simp [FactStatus.and, FactStatus.not]

theorem known_violation (m : FactStatus) :
    ordinary.expected .established .established .established m = (.established, m) ∧
    ordinary.expected .established .established .negated m = (.negated, .negated) := by
  cases m <;> exact ⟨rfl, rfl⟩

theorem unresolved_legality (k : FactStatus) :
    ordinary.expected .established k .undetermined .established =
      (if k = .negated then (.established, .established)
       else (.undetermined, .undetermined)) := by
  cases k <;> decide

@[legal_source] def representationText : LawSource.SourceText where
  provision := .fromFamily family .v2013 23 "2"
  quotation := "经营者以广告、产品说明、实物样品或者其他方式表明商品或者服务的质量状况的，应当保证其提供的商品或者服务的实际质量与表明的质量状况相符。"

/-- 第一项为按所表明质量供货的义务，第二项为实际质量不符。两项只问同一明示。 -/
@[legal_model] def representation : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := representationText
     methods := [.literal]
     conclusion := "经营者以广告、产品说明、实物样品或者其他方式表明质量状况，实际质量须与其相符。"
     scopeNote := "表明方式开放。另查经营者实际表明的内容，不把消费者知情例外移到本款。"
     externalFacts := ["经营者表明了质量状况、实际质量符合该明示。"] },
   fun stated matchesStatement => (stated, stated.and matchesStatement.not)⟩

theorem mismatch_iff (s m : FactStatus) :
    (representation.expected s m).2 = .established ↔ s = .established ∧ m = .negated := by
  simp only [representation, FactStatus.and_eq_established_iff]
  cases m <;> simp [FactStatus.not]

theorem independent_assurance (m : FactStatus) :
    (ordinary.expected .established .established .negated m).2 = .negated ∧
    representation.expected .established .negated = (.established, .established) := by
  exact ⟨rfl, rfl⟩

/-! ## 第24条 质量不符时的救济与必要费用 -/

@[legal_source] def remediesText : LawSource.SourceText where
  provision := .fromFamily family .v2013 24 "1"
  quotation := "经营者提供的商品或者服务不符合质量要求的，消费者可以依照国家规定、当事人约定退货，或者要求经营者履行更换、修理等义务。没有国家规定和当事人约定的，消费者可以自收到商品之日起七日内退货；七日后符合法定解除合同条件的，消费者可以及时退货，不符合法定解除合同条件的，可以要求经营者履行更换、修理等义务。"

/-- 同一收货日起算的公历日序。last 含依法顺延，afterClosing 指末日已过截止时点。
收货当天行使的先后顺序须另核，日期或次序无从核定时相应字段填 none。 -/
@[legal_model] structure Dates where
  receipt : Option Nat
  action : Option Nat
  last : Option Nat
  afterClosing : Option Bool

/-- 未查明顺延不能直接认定超期。若连通常第七日的截止都未过，则无须假定顺延。 -/
@[legal_model] def withinSeven (d : Dates) : FactStatus :=
  match d.receipt, d.action with
  | some start, some event =>
    let last := d.last.getD (start + 7)
    if last < start + 7 then .undetermined else
    match CivilTimeLimits.afterCutoff start last event d.afterClosing with
    | some false => .established
    | some true => if d.last.isSome then .negated else .undetermined
    | none => .undetermined
  | _, _ => .undetermined

/-- 以所争救济事项为单位。两项依据分别查适用于本事项的国家规定和有效约定。 -/
@[legal_model] structure Claim where
  qualityFails : FactStatus
  nationalRule : FactStatus
  effectiveAgreement : FactStatus
  statutoryRescission : FactStatus

/-- 分别显示依国家规定或约定处理、默认期内退货、期后及时退货、
期后要求更换修理等四条路径。末项保留“等”的开放范围。 -/
@[legal_model] structure Routes where
  consultTerms : FactStatus
  returnInTime : FactStatus
  returnPromptly : FactStatus
  requirePerformance : FactStatus
  deriving DecidableEq

@[legal_model] def remedies : LegalModel (Claim → Dates → Routes) :=
  ⟨{ source := remediesText
     methods := [.literal, .systematic]
     supporting := [⟨ordinaryText, .relatedProvision, "分别查正常使用下保证的范围及例外。"⟩,
       ⟨representationText, .relatedProvision, "另查实际质量与明示是否相符。"⟩]
     conclusion := "质量不符，先查国家规定、当事人约定中的退货或更换、修理等救济。两者皆无时，七日内可退，七日后依法定解除条件区分及时退货和要求更换、修理等。"
     scopeNote := "限商品，收货起通常七日且不缩短。首项指转查适用依据，不推定其具体内容。各项仅表示相应路径，不裁判退货行为是否及时。"
     externalFacts := ["商品质量不符合要求、所争事项上国家规定和约定的适用性、法定解除条件。", "收货、行使时点、顺延和末日截止。"] },
   fun c d =>
     let governing := c.nationalRule.or c.effectiveAgreement
     let fallback := c.qualityFails.and governing.not
     let within := withinSeven d
     let later := fallback.and within.not
     ⟨c.qualityFails.and governing, fallback.and within,
      later.and c.statutoryRescission, later.and c.statutoryRescission.not⟩⟩

theorem default_return_iff (c : Claim) (d : Dates) :
    (remedies.expected c d).returnInTime = .established ↔
      (c.qualityFails = .established ∧ c.nationalRule = .negated ∧
        c.effectiveAgreement = .negated) ∧ withinSeven d = .established := by
  have h : (c.nationalRule.or c.effectiveAgreement).not = .established ↔
      c.nationalRule = .negated ∧ c.effectiveAgreement = .negated := by
    cases c.nationalRule <;> cases c.effectiveAgreement <;> decide
  simp only [remedies, FactStatus.and_eq_established_iff, h]

theorem governing_basis (c : Claim) (d : Dates)
    (h : c.nationalRule = .established ∨ c.effectiveAgreement = .established) :
    remedies.expected c d = ⟨c.qualityFails, .negated, .negated, .negated⟩ := by
  have hg : c.nationalRule.or c.effectiveAgreement = .established := by
    rcases h with h | h
    · rw [h]; rfl
    · rw [h]; cases c.nationalRule <;> rfl
  simp only [remedies, hg]
  cases c.qualityFails <;> rfl

theorem no_quality_failure (c : Claim) (d : Dates) (h : c.qualityFails = .negated) :
    remedies.expected c d = ⟨.negated, .negated, .negated, .negated⟩ := by
  simp only [remedies, h]
  rfl

theorem seventh_day (s : Nat) (r : FactStatus) :
    remedies.expected ⟨.established, .negated, .negated, r⟩
      ⟨some s, some (s + 7), some (s + 7), some false⟩ =
    ⟨.negated, .established, .negated, .negated⟩ := by
  simp [show ¬ (s + 7 < s ∨ s + 7 ≤ s) by omega, remedies, withinSeven, CivilTimeLimits.afterCutoff, FactStatus.or,
    FactStatus.not, FactStatus.and]

theorem after_deadline (s a last : Nat) (r : FactStatus) (clock : Option Bool)
    (hl : s + 7 ≤ last) (ha : last < a) :
    remedies.expected ⟨.established, .negated, .negated, r⟩
      ⟨some s, some a, some last, clock⟩ = ⟨.negated, .negated, r, r.not⟩ := by
  have h : withinSeven ⟨some s, some a, some last, clock⟩ = .negated := by
    simp [withinSeven, Nat.not_lt.mpr hl, CivilTimeLimits.after_cutoff_later s last a clock
      (by omega) ha]
  simp only [remedies, h]
  cases r <;> rfl

theorem rescission_fork (s : Nat) :
    let d : Dates := ⟨some s, some (s + 8), some (s + 7), none⟩
    remedies.expected ⟨.established, .negated, .negated, .established⟩ d =
      ⟨.negated, .negated, .established, .negated⟩ ∧
    remedies.expected ⟨.established, .negated, .negated, .negated⟩ d =
      ⟨.negated, .negated, .negated, .established⟩ ∧
    remedies.expected ⟨.established, .negated, .negated, .undetermined⟩ d =
      ⟨.negated, .negated, .undetermined, .undetermined⟩ := by
  exact ⟨after_deadline s _ _ .established _ (by omega) (by omega),
    after_deadline s _ _ .negated _ (by omega) (by omega),
    after_deadline s _ _ .undetermined _ (by omega) (by omega)⟩

theorem extension_matters (s : Nat) :
    withinSeven ⟨some s, some (s + 8), some (s + 8), some false⟩ = .established ∧
    withinSeven ⟨some s, some (s + 8), none, some false⟩ = .undetermined ∧
    withinSeven ⟨some s, some (s + 6), none, none⟩ = .established := by
  simp [show ¬ (s + 6 < s ∨ s + 7 ≤ s) by omega, show ¬ (s + 8 < s ∨ s + 8 ≤ s) by omega,
    show ¬ (s + 8 < s ∨ s + 7 ≤ s) by omega, withinSeven, CivilTimeLimits.afterCutoff]

theorem cutoff_matters (s : Nat) :
    withinSeven ⟨some s, some (s + 7), some (s + 7), none⟩ = .undetermined ∧
    withinSeven ⟨some s, some (s + 7), some (s + 7), some true⟩ = .negated := by
  simp [show ¬ (s + 7 < s ∨ s + 7 ≤ s) by omega, withinSeven, CivilTimeLimits.afterCutoff]

theorem invalid_dates (s a l : Nat) (clock : Option Bool) (h : a < s ∨ l < s + 7) :
    withinSeven ⟨some s, some a, some l, clock⟩ = .undetermined := by
  rcases h with h | h <;> simp [withinSeven, h, CivilTimeLimits.afterCutoff]

theorem unproved_terms (s : Nat) (r : FactStatus) :
    remedies.expected ⟨.established, .negated, .undetermined, r⟩
      ⟨some s, some (s + 7), some (s + 7), some false⟩ =
    ⟨.undetermined, .undetermined, .negated, .negated⟩ := by
  simp [show ¬ (s + 7 < s ∨ s + 7 ≤ s) by omega, remedies, withinSeven, CivilTimeLimits.afterCutoff, FactStatus.or,
    FactStatus.not, FactStatus.and]

@[legal_source] def costsText : LawSource.SourceText where
  provision := .fromFamily family .v2013 24 "2"
  quotation := "依照前款规定进行退货、更换、修理的，经营者应当承担运输等必要费用。"

/-- 三项行为均指实际依第一款进行的对应救济。就一笔开支另核必要性。 -/
@[legal_model] def expense :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := costsText
     methods := [.literal, .systematic]
     supporting := [⟨remediesText, .relatedProvision, "由前款取得相应救济依据，另核行为是否已依前款进行。"⟩]
     conclusion := "依第一款进行退货、更换、修理，经营者须负担运输等必要费用。"
     scopeNote := "仅获救济资格不能填作已实施。先查依据、行为及及时性，不限运输一种费用。"
     externalFacts := ["依第一款实际进行退货、换货、修理。", "具体费用与救济的关联和必要性。"] },
   fun returned replaced repaired necessary =>
     necessary.and (returned.or (replaced.or repaired))⟩

theorem cost_iff (ret replacement repair needed : FactStatus) :
    expense.expected ret replacement repair needed = .established ↔
    needed = .established ∧ (ret = .established ∨ replacement = .established ∨
      repair = .established) := by
  simp only [expense, FactStatus.and_eq_established_iff]
  cases ret <;> cases replacement <;> cases repair <;> simp [FactStatus.or]

theorem eligibility_alone (n : FactStatus) :
    expense.expected .negated .negated .negated n = .negated ∧
    expense.expected .negated .negated .established n = n := by
  cases n <;> exact ⟨rfl, rfl⟩

end CnLaw.Semantics.ConsumerProtection.QualityRemedies
