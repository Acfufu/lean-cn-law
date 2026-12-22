import CnLaw.Semantics.Administrative.Preschool.FundingAndFees

/-!
# 学前教育普惠身份、收费监管与经费缺口的证据边界

[《中华人民共和国学前教育法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html)（2025-06-01 起施行的版本）。
区分申请路径、普惠服务义务与指导价依据。再从经费标准的制定和落实追到限期改正与处分，单独核对收费标准权限、成本调查和民办园年度报告。
-/

namespace CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence
open CnLaw.Organization
open CnLaw.Semantics.Administrative.Preschool.FundingAndFees
open CnLaw.Organization.FactStatus

theorem service_excluded_iff (k : Provider → FactStatus) :
    service.expected k = .negated ↔ k .publicGarden = .negated ∧ k .inclusivePrivate = .negated := by
  unfold service
  dsimp only
  cases k .publicGarden <;> cases k .inclusivePrivate <;> decide

theorem application_excluded_iff (n c a : FactStatus) (m : Option Maker) :
    (recognition.expected n c m a).1 = .negated ↔ n = .negated ∨ c = .negated :=
  and_eq_negated_iff n c

theorem guidance_excluded_iff (k : Provider → FactStatus) :
    guidance.expected k = .negated ↔ k .inclusivePrivate = .negated := by
  unfold guidance
  dsimp only
  cases k .publicGarden <;> cases k .inclusivePrivate <;> decide

theorem public_service_without_private_guidance (k : Provider → FactStatus) :
    (service.expected k = .established ∧ guidance.expected k = .negated) ↔
      k .publicGarden = .established ∧ k .inclusivePrivate = .negated := by
  rw [service_iff, guidance_excluded_iff]
  cases k .publicGarden <;> cases k .inclusivePrivate <;> decide

theorem funding_failed_iff (x : Standard → Record) :
    funding.expected x = .negated ↔
      ((x .appropriation).adopted = .negated ∨ (x .appropriation).implemented = .negated) ∧
      ((x .operating).adopted = .negated ∨ (x .operating).implemented = .negated) ∨
      (x .subsidy).adopted = .negated ∨ (x .subsidy).implemented = .negated := by
  simp [funding, and_eq_negated_iff, or_eq_negated_iff]

theorem price_scope_excluded_iff (k : Option Garden) (m : Option Maker) (a : FactStatus) :
    (price.expected k m a).1 = .negated ↔ k = some .forProfit := by
  cases k with
  | none => simp [price]
  | some g => cases g <;> simp [price, regulated, FactStatus.ofBool]

theorem price_authority_excluded_iff (k : Option Garden) (m : Option Maker) (a : FactStatus) :
    (price.expected k m a).2 = .negated ↔ m = some .districtCity ∧ a = .negated := by
  cases m with
  | none => simp [price, competent]
  | some b => cases b <;> simp [price, competent]

theorem investigation_ground_excluded_iff (g : Garden) (p n a : FactStatus) :
    (investigation.expected (some g) p n a).1 = .negated ↔
      g ≠ .forProfit ∨ p = .negated ∨ n = .negated := by
  cases g <;> simp [investigation, investigable, FactStatus.ofBool, and_eq_negated_iff]

theorem investigator_excluded_iff (k : Option Garden) (p n a : FactStatus) :
    (investigation.expected k p n a).2 = .negated ↔
      a = .established ∧ k ≠ none ∧
      (k ≠ some .forProfit ∨ p = .negated ∨ n = .negated) := by
  cases k with
  | none => cases a <;> simp [investigation]
  | some g => cases g <;> cases a <;>
      simp [investigation, investigable, FactStatus.ofBool, and_eq_negated_iff]

theorem annual_failed_iff (k : Option Garden) (a r : FactStatus) :
    annual.expected k a r = .negated ↔ (k = some .nonprofit ∨ k = some .forProfit) ∧
      (a = .negated ∨ r = .negated) := by
  cases k with
  | none => simp [annual]
  | some g => cases g <;> simp [annual, and_eq_negated_iff]

theorem correction_excluded_iff (x : Standard → Record) (a s p : FactStatus) :
    (response.expected x a s p).1 = .negated ↔
      a = .established ∧ funding.expected x = .established := by
  cases a <;> simp [response, shortfall, not_eq_negated_iff]

theorem discipline_excluded_iff (x : Standard → Record) (a s p : FactStatus) :
    (response.expected x a s p).2 = .negated ↔
      a = .established ∧ (funding.expected x = .established ∨ s = .negated ∨ p = .negated) := by
  cases a <;> simp [response, shortfall, and_eq_negated_iff, not_eq_negated_iff]

theorem subsidy_pending_without_seriousness (x : Standard → Record) (p : FactStatus)
    (h : x .operating = ⟨.established, .established⟩)
    (d : (x .subsidy).adopted = .established) (u : (x .subsidy).implemented = .undetermined) :
    response.expected x .established .negated p = (.undetermined, .negated) := by
  simp [response, subsidy_pivotal x h d, u, FactStatus.not, FactStatus.and]

end CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence
