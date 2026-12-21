import CnLaw.Semantics.Economic.StampDuty.PriceAndVenue

/-!
# 印花税替代计价的金额来源与免税、申报证据边界

[《中华人民共和国印花税法》](https://jiangsu.chinatax.gov.cn/art/2021/6/10/art_23636_1288.html)（2022-07-01 起施行的版本）。
对每个输出金额追溯计价顺位，并用两个不同金额验证定价规则选取。再给出两类免税凭证、境内申报地点与境外扣缴分流的排除条件，防止把待查一律当成不符合。
-/

namespace CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.StampDuty.PriceAndVenue

theorem settlement_amount_iff (s : Option (Option Nat)) (c : FactStatus)
    (g m : Option Nat) (n : Nat) :
    settlementBasis.expected s c g m = some n ↔
      s = some (some n) ∨ (s = some none ∧
        ((c = .established ∧ g = some n) ∨ (c = .negated ∧ m = some n))) := by
  rcases s with _ | (_ | k) <;> cases c <;> simp [settlementBasis]

theorem different_prices_distinguish_control (g m : Nat) (h : g ≠ m) :
    (settlementBasis.expected (some none) .established (some g) (some m) = some g ∧
     settlementBasis.expected (some none) .established (some g) (some m) ≠ some m) ∧
    (settlementBasis.expected (some none) .negated (some g) (some m) = some m ∧
     settlementBasis.expected (some none) .negated (some g) (some m) ≠ some g) ∧
    settlementBasis.expected (some none) .undetermined (some g) (some m) = none := by
  simp [settlementBasis, h, Ne.symm h]

theorem securities_amount_iff (close : Option (Option Nat)) (face : Option Nat) (n : Nat) :
    securitiesBasis.expected close face = some n ↔
      close = some (some n) ∨ (close = some none ∧ face = some n) := by
  rcases close with _ | (_ | k) <;> simp [securitiesBasis]

theorem medical_excluded_iff (eligible buyer drugs materials : FactStatus) :
    medicalPurchase.expected eligible buyer drugs materials = .negated ↔
      eligible = .negated ∨ buyer = .negated ∨
      (drugs = .negated ∧ materials = .negated) := by
  simp only [medicalPurchase, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem supplies_after_medicine_check (m : FactStatus) :
    medicalPurchase.expected .established .established .negated m = m ∧
    medicalPurchase.expected .established .established .established m = .established := by
  cases m <;> exact ⟨rfl, rfl⟩

theorem electronic_order_excluded_iff (i o d : FactStatus) :
    electronicOrder.expected i o d = .negated ↔
      i = .negated ∨ o = .negated ∨ d = .negated := by
  simp only [electronicOrder, FactStatus.and_eq_negated_iff]

theorem domestic_venue_excluded_iff (realty individual : Bool)
    (site office signing residence : FactStatus) :
    domesticVenue.expected realty individual site office signing residence = .negated ↔
      (realty = true ∧ site = .negated) ∨
      (realty = false ∧ individual = false ∧ office = .negated) ∨
      (realty = false ∧ individual = true ∧ signing = .negated ∧ residence = .negated) := by
  cases realty <;> cases individual <;> simp [domesticVenue, FactStatus.or_eq_negated_iff]

theorem residence_and_realty_diverge (site office signing : FactStatus) :
    domesticVenue.expected false true site office signing .established = .established ∧
    domesticVenue.expected true true site office signing .established = site := by
  exact ⟨FactStatus.or_established signing, rfl⟩

theorem overseas_routes_excluded_iff (agent : FactStatus) :
    ((overseasRoute.expected agent).1 = .negated ↔ agent = .negated) ∧
    ((overseasRoute.expected agent).2 = .negated ↔ agent = .established) := by
  exact ⟨Iff.rfl, FactStatus.not_eq_negated_iff agent⟩

end CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence
