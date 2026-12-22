import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import Init.Omega

/-!
# 医疗保障经办机构的履职责任与骗取基金支出的罚款区间

《医疗保障基金使用监督管理条例》第36、37条，国务院令第735号，
2021年1月15日公布，2021年5月1日起施行。见 corpus/medical_security_fund_regulation.md。
仅适用于经办机构。金额单位为分，是否骗取、因果及直接责任人员范围另核。
-/

namespace CnLaw.Semantics.MedicalInsurance.AgencySanctions

open CnLaw CnLaw.Organization

/-- 第36条逐项核验。不能以经办机构履职不当直接认定骗取基金。 -/
@[legal_model] def correct : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "medical_security_fund_regulation", "2021-01-15", .ordinary 36, "1"⟩
                 quotation := "医疗保障经办机构有下列情形之一的，由医疗保障行政部门责令改正，对直接负责的主管人员和其他直接责任人员依法给予处分：" }
     methods := [.literal]
     conclusion := "经办机构有制度、职责或定期公开中的任一法定缺失，医保行政部门责令改正，直接负责的主管人员和其他直接责任人员依法受处分。"
     scopeNote := "仅判断本条共同事由，不核定具体人员或处分。"
     supporting := [
       { source := { provision := ⟨.registered "medical_security_fund_regulation", "2021-01-15", .ordinary 36, "1.1"⟩
                     quotation := "（一）未建立健全业务、财务、安全和风险管理制度；" }
         role := .relatedProvision
         scopeNote := "管理制度。" },
       { source := { provision := ⟨.registered "medical_security_fund_regulation", "2021-01-15", .ordinary 36, "1.2"⟩
                     quotation := "（二）未履行服务协议管理、费用监控、基金拨付、待遇审核及支付等职责；" }
         role := .relatedProvision
         scopeNote := "经办职责。" },
       { source := { provision := ⟨.registered "medical_security_fund_regulation", "2021-01-15", .ordinary 36, "1.3"⟩
                     quotation := "（三）未定期向社会公开医疗保障基金的收入、支出、结余等情况。" }
         role := .relatedProvision
         scopeNote := "定期公开。" }]
     externalFacts := ["管理制度缺失、未履行经办职责、未定期向社会公开基金收支结余等情况。"] },
   fun systems duties disclosure => systems.or (duties.or disclosure)⟩

theorem correction_iff (s d p : FactStatus) :
    (correct.expected s d p = .established ↔
      s = .established ∨ d = .established ∨ p = .established) ∧
    (correct.expected s d p = .negated ↔
      s = .negated ∧ d = .negated ∧ p = .negated) := by
  simp only [correct, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    iff_self, and_self]

/-- 金额只用依法核定的骗取金额。零与未提供都不能据此给出正数罚款区间。 -/
@[legal_model] def band (basis : FactStatus) (amount : Option Nat) : Option (Nat × Nat) :=
  match basis, amount with
  | .established, some (n + 1) => some (2 * (n + 1), 5 * (n + 1))
  | _, _ => none

/-- 第一项为第37条责令退回、罚款和人员处分的共同事由，第二项为可计算的法定罚款范围。 -/
@[legal_model] def sanctions : LegalModel
    (FactStatus → FactStatus → Option Nat → FactStatus × Option (Nat × Nat)) :=
  ⟨{ source := { provision := ⟨.registered "medical_security_fund_regulation", "2021-01-15", .ordinary 37, "1"⟩
                 quotation := "医疗保障经办机构通过伪造、变造、隐匿、涂改、销毁医学文书、医学证明、会计凭证、电子信息等有关资料或者虚构医药服务项目等方式，骗取医疗保障基金支出的，由医疗保障行政部门责令退回，处骗取金额2倍以上5倍以下的罚款，对直接负责的主管人员和其他直接责任人员依法给予处分。" }
     methods := [.literal]
     conclusion := "以本条方式骗取基金支出时，责令退回并处骗取金额二至五倍罚款，直接负责的主管人员和其他直接责任人员依法受处分。"
     scopeNote := "不把退回款加进罚款区间。骗取事实已定而金额缺失或报为零，保留责任事由并要求复核金额。"
     assumptions := ["计算以分计的正数骗取金额，区间含端点，不确定具体罚款。"]
     externalFacts := ["本条列举或其他符合本条的方式、通过该方式骗取基金支出的事实、核定骗取金额。"] },
   fun means obtained amount =>
     let basis := means.and obtained
     (basis, band basis amount)⟩

theorem sanctions_iff (m o : FactStatus) (amount : Option Nat) :
    ((sanctions.expected m o amount).1 = .established ↔ m = .established ∧ o = .established) ∧
    ((sanctions.expected m o amount).1 = .negated ↔ m = .negated ∨ o = .negated) := by
  cases m <;> cases o <;> simp [sanctions, FactStatus.and]

theorem band_iff (m o : FactStatus) (a : Option Nat) (l u : Nat) :
    (sanctions.expected m o a).2 = some (l, u) ↔
    m = .established ∧ o = .established ∧
      ∃ n, a = some n ∧ 0 < n ∧ l = 2 * n ∧ u = 5 * n := by
  cases a with
  | none => cases m <;> cases o <;> simp [sanctions, band, FactStatus.and]
  | some n =>
    cases n <;> cases m <;> cases o <;> simp [sanctions, band, FactStatus.and, eq_comm]

theorem unavailable_iff (m o : FactStatus) (a : Option Nat) :
    (sanctions.expected m o a).2 = none ↔
    m ≠ .established ∨ o ≠ .established ∨ a = none ∨ a = some 0 := by
  cases a with
  | none => cases m <;> cases o <;> decide
  | some n => cases n <;> cases m <;> cases o <;> simp [sanctions, band, FactStatus.and]

theorem inclusive_endpoints (n : Nat) (h : 0 < n) :
    (sanctions.expected .established .established (some n)).2 = some (2 * n, 5 * n) ∧
    0 < 2 * n ∧ 2 * n < 5 * n ∧ 2 * n - 1 < 2 * n ∧ 5 * n < 5 * n + 1 := by
  refine ⟨(band_iff ..).mpr ⟨rfl, rfl, n, rfl, h, rfl, rfl⟩, ?_⟩
  omega

theorem higher_base (x y : Nat) (hx : 0 < x) (h : x < y) :
    ∃ l u l' u', (sanctions.expected .established .established (some x)).2 = some (l, u) ∧
      (sanctions.expected .established .established (some y)).2 = some (l', u') ∧
      l < l' ∧ u < u' := by
  refine ⟨_, _, _, _, (inclusive_endpoints x hx).1,
    (inclusive_endpoints y (Nat.lt_trans hx h)).1, ?_⟩
  omega

theorem one_fen_and_missing :
    sanctions.expected .established .established (some 1) = (.established, some (2, 5)) ∧
    sanctions.expected .established .established none = (.established, none) ∧
    sanctions.expected .established .established (some 0) = (.established, none) := by decide

theorem nonperformance_without_fraud (n : Option Nat) :
    correct.expected .undetermined .established .undetermined = .established ∧
    sanctions.expected .undetermined .negated n = (.negated, none) := by
  exact ⟨rfl, rfl⟩

theorem provision_locations :
    ((correct.reading.source :: correct.supporting) ++ [sanctions.reading.source]).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 36, "1"), (.ordinary 36, "1.1"), (.ordinary 36, "1.2"),
       (.ordinary 36, "1.3"), (.ordinary 37, "1")] := by decide

end CnLaw.Semantics.MedicalInsurance.AgencySanctions
