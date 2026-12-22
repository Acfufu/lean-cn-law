import CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantine

/-!
# 畜牧法中销售附证、标识禁令与运输检查的否定条件

[《中华人民共和国畜牧法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_a0ccfd3dfa904c05833fbf9733c0f62d.html)（2023-03-01 起施行的版本）。
随附文件、标识禁令和检查依据各自采信不同的事实。只核对成立条件，会漏掉把标识要求未明误判为禁令不适用的情况。下表还区分进口材料互相矛盾、销售范围未确认与应备材料确定缺少。
-/

namespace CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence
open CnLaw.Organization
open CnLaw.Semantics.AnimalHusbandry.TradeQuarantine

theorem application_established_iff (licensed reason document : FactStatus) :
    application.expected licensed reason document = .established ↔
      (licensed = .established ∧ reason ≠ .established) ∨
      (licensed ≠ .established ∧ reason = .established ∧ document = .established) := by
  cases licensed <;> cases reason <;> cases document <;> decide

theorem application_negated_iff (licensed reason document : FactStatus) :
    application.expected licensed reason document = .negated ↔
      licensed = .negated ∧ (reason = .negated ∨ document = .negated) := by
  cases licensed <;> cases reason <;> cases document <;> decide

theorem import_checks_negated_iff (technical first assessed : FactStatus) :
    importChecks.expected technical first assessed = .negated ↔
      technical = .negated ∨ (first = .established ∧ assessed = .negated) := by
  cases technical <;> cases first <;> cases assessed <;> decide

theorem papers_negated_iff (c q l p : FactStatus) :
    breedingPapers.expected c q l p = .negated ↔
      (c = .negated ∨ q = .negated) ∨ (l = .established ∧ p = .negated) := by
  simp only [breedingPapers, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

theorem buyer_delivery_negated_iff (sale : FactStatus) (check : BuyerItem → FactStatus) :
    buyerDelivery.expected sale check = .negated ↔
      sale = .established ∧ ∃ i, check i = .negated := by
  cases sale <;> simp [buyerDelivery, FactStatus.all_eq_negated_iff]
  constructor
  · rintro ⟨i, _, hi⟩
    exact ⟨i, hi⟩
  · rintro ⟨i, hi⟩
    refine ⟨i, ?_, hi⟩
    cases i <;> simp [buyerItems]

theorem trade_standards_outcomes (quality technical : FactStatus) :
    (tradeStandards.expected quality technical = .established ↔
      quality = .established ∧ technical = .established) ∧
    (tradeStandards.expected quality technical = .negated ↔
      quality = .negated ∨ technical = .negated) := by
  exact ⟨FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _⟩

theorem mark_ban_outcomes (required present : FactStatus) :
    (markBan.expected required present = .established ↔
      required = .established ∧ present = .negated) ∧
    (markBan.expected required present = .negated ↔
      required = .negated ∨ present = .established) := by
  cases required <;> cases present <;> decide

theorem papers_fail_while_ban_pending (c l p : FactStatus) :
    saleChecks.expected c .negated l p .undetermined .negated =
      (.negated, .undetermined) := by
  cases c <;> cases l <;> cases p <;> decide

theorem transport_negated_iff (d s p f w : FactStatus) :
    transport.expected d s p f w = .negated ↔
      d = .negated ∨ s = .negated ∨ p = .negated ∨ f = .negated ∨ w = .negated := by
  simp [transport, FactStatus.all, FactStatus.and_eq_negated_iff]

theorem inspection_negated_iff (applicable law regulation : FactStatus) :
    inspection.expected applicable law regulation = .negated ↔
      applicable = .established ∧ law = .negated ∧ regulation = .negated := by
  cases applicable <;> cases law <;> cases regulation <;> decide

theorem bee_paper_outcomes (a p v : FactStatus) :
    ((beeTransit.expected a p v).1 = .established ↔
      a = .established ∧ p = .established) ∧
    ((beeTransit.expected a p v).1 = .negated ↔
      a = .established ∧ p = .negated) := by
  cases a <;> cases p <;> cases v <;> decide

theorem repeat_ban_negated_iff (a p v : FactStatus) :
    (beeTransit.expected a p v).2 = .negated ↔
      a = .established ∧ p = .established ∧ v = .negated := by
  cases a <;> cases p <;> cases v <;> decide

end CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence
