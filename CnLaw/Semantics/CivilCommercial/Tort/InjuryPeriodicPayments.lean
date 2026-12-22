import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import Init.Omega

/-!
# 人身损害赔偿的继续给付与定期金

《最高人民法院关于审理人身损害赔偿案件适用法律若干问题的解释》第19至21条，
法释〔2022〕14号修改决定，2022年2月15日通过，修正文本自5月1日起施行。
按第24条限定在施行后发生的侵权行为引起的人身损害赔偿案件。
见 corpus/personal_injury_interp.md。同一记录只核一项费用。
-/

namespace CnLaw.Semantics.Tort.InjuryPeriodicPayments

open CnLaw CnLaw.Organization

/-- 只输入第19条列举的同种费用和相应期限。计期单位为年。 -/
@[legal_model] def continuation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × Option (Nat × Nat)) :=
  ⟨{ source := { provision := ⟨.registered "personal_injury_interp", "2022-02-15", .ordinary 19, "1"⟩
                 quotation := "超过确定的护理期限、辅助器具费给付年限或者残疾赔偿金给付年限，赔偿权利人向人民法院起诉请求继续给付护理费、辅助器具费或者残疾赔偿金的，人民法院应予受理。赔偿权利人确需继续护理、配制辅助器具，或者没有劳动能力和生活来源的，人民法院应当判令赔偿义务人继续给付相关费用五至十年。" }
     methods := [.literal]
     conclusion := "原定期限已过，权利人起诉请求继续给付相应费用，应予受理。对应的实质条件成立，应判继续给付五至十年。"
     scopeNote := "护理费核对确需继续护理，辅助器具费核对确需配制，残疾赔偿金核对没有劳动能力和生活来源。具体年限不预选。"
     assumptions := ["按费用与相应实质要件一一对应核对，不把另一种费用的需要移用到本项。"]
     externalFacts := ["已超过原确定期限、起诉请求继续给付该项费用、该项实体条件。"] },
   fun elapsed sued needs =>
     let accept := elapsed.and sued
     (accept, if accept.and needs = .established then some (5, 10) else none)⟩

theorem continuation_iff (e s n : FactStatus) :
    ((continuation.expected e s n).1 = .established ↔ e = .established ∧ s = .established) ∧
    ((continuation.expected e s n).1 = .negated ↔ e = .negated ∨ s = .negated) ∧
    ((continuation.expected e s n).2 = some (5, 10) ↔
      e = .established ∧ s = .established ∧ n = .established) ∧
    ((continuation.expected e s n).2 = none ↔
      e ≠ .established ∨ s ≠ .established ∨ n ≠ .established) := by
  cases e <;> cases s <;> cases n <;> decide

theorem years_iff (y : Nat) :
    (∃ lo hi, (continuation.expected .established .established .established).2 = some (lo, hi) ∧
      lo ≤ y ∧ y ≤ hi) ↔ 5 ≤ y ∧ y ≤ 10 := by
  simp [continuation, FactStatus.and, and_assoc]

theorem acceptance_before_evidence :
    continuation.expected .established .established .undetermined = (.established, none) := by
  rfl

/-- 第20条。分别输入义务人对残疾赔偿金或辅助器具费的定期金请求和三类一次性事由。
担保是否相应与给付能力如何由法院评价。 -/
@[legal_model] structure Request where
  coveredRequest : FactStatus
  adequateSecurity : FactStatus
  incurredBeforeClose : FactStatus
  deathCompensation : FactStatus
  emotionalDistress : FactStatus

@[legal_model] def lumpSum (r : Request) : FactStatus :=
  r.incurredBeforeClose.or (r.deathCompensation.or r.emotionalDistress)

@[legal_model] structure PaymentRules where
  securityRequired : FactStatus
  mustPayOnce : FactStatus
  periodicForConsideration : FactStatus

@[legal_model] def payment : LegalModel (Request → PaymentRules) :=
  ⟨{ source := { provision := ⟨.registered "personal_injury_interp", "2022-02-15", .ordinary 20, "1"⟩
                 quotation := "赔偿义务人请求以定期金方式给付残疾赔偿金、辅助器具费的，应当提供相应的担保。人民法院可以根据赔偿义务人的给付能力和提供担保的情况，确定以定期金方式给付相关费用。但是，一审法庭辩论终结前已经发生的费用、死亡赔偿金以及精神损害抚慰金，应当一次性给付。" }
     methods := [.literal]
     conclusion := "请求以定期金给付残疾赔偿金或辅助器具费应提供担保。一审辩论终结前已发生费用、死亡赔偿金或精神损害抚慰金应一次给付。"
     scopeNote := "第三项仅表示可以进入定期金方式的裁量审查。法院仍须结合给付能力和担保情况决定。"
     assumptions := ["先列对应请求的提供担保义务，再以提供相应担保且排除一次性给付事由作为进入本路径的条件。"]
     externalFacts := ["同笔请求的费用类别、发生时间、相应担保及法定一次性给付情形。"] },
   fun r => ⟨r.coveredRequest, lumpSum r,
     r.coveredRequest.and (r.adequateSecurity.and (lumpSum r).not)⟩⟩

theorem once_iff (r : Request) :
    ((payment.expected r).mustPayOnce = .established ↔ r.incurredBeforeClose = .established ∨
      r.deathCompensation = .established ∨ r.emotionalDistress = .established) ∧
    ((payment.expected r).mustPayOnce = .negated ↔ r.incurredBeforeClose = .negated ∧
      r.deathCompensation = .negated ∧ r.emotionalDistress = .negated) := by
  simp only [payment, lumpSum, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    iff_self, and_self]

theorem consideration_iff (r : Request) :
    (payment.expected r).securityRequired = r.coveredRequest ∧
    ((payment.expected r).periodicForConsideration = .established ↔
      r.coveredRequest = .established ∧ r.adequateSecurity = .established ∧
      lumpSum r = .negated) ∧
    ((payment.expected r).periodicForConsideration = .negated ↔
      r.coveredRequest = .negated ∨ r.adequateSecurity = .negated ∨ lumpSum r = .established) := by
  simp [payment, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

theorem mandatory_overrides (r : Request) (h : (payment.expected r).mustPayOnce = .established) :
    (payment.expected r).periodicForConsideration = .negated :=
  (consideration_iff r).2.2.mpr (.inr (.inr h))

@[legal_model] def adjustment : LegalModel
    (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "personal_injury_interp", "2022-02-15", .ordinary 21, "1"⟩
                 quotation := "人民法院应当在法律文书中明确定期金的给付时间、方式以及每期给付标准。执行期间有关统计数据发生变化的，给付金额应当适时进行相应调整。" }
     methods := [.literal]
     conclusion := "已经采用定期金，法律文书应明确时间、方式和每期标准。执行期间相关统计数据变化时须适时调整金额。"
     scopeNote := "第一项为明确三项内容的义务，第二项为调整义务，均不指定具体数额或时间。"
     externalFacts := ["已经采用定期金、执行期间相关统计数据变化。"] },
   fun ordered change => (ordered, (ordered.and change))⟩

theorem adjustment_iff (ordered change : FactStatus) :
    ((adjustment.expected ordered change).1 = .established ↔ ordered = .established) ∧
    ((adjustment.expected ordered change).1 = .negated ↔ ordered = .negated) ∧
    ((adjustment.expected ordered change).2 = .established ↔
      (ordered = .established ∧ change = .established)) ∧
    ((adjustment.expected ordered change).2 = .negated ↔
      (ordered = .negated ∨ change = .negated)) := by
  cases ordered <;> cases change <;> decide

/-- 只核验本期是否仍在实际生存期内，不用第19条的年限截断。 -/
@[legal_model] def survival : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "personal_injury_interp", "2022-02-15", .ordinary 21, "2"⟩
                 quotation := "定期金按照赔偿权利人的实际生存年限给付，不受本解释有关赔偿期限的限制。" }
     methods := [.literal]
     conclusion := "定期金按赔偿权利人实际生存年限给付，不受本解释有关赔偿期限的限制。"
     scopeNote := "只核验已确定定期金的生存期间条件，不核算具体到期日或继承问题。"
     externalFacts := ["已确定使用定期金、对应给付时段处于赔偿权利人实际生存期内。"] },
   fun ordered alive => (ordered.and alive)⟩

theorem survival_iff (ordered alive : FactStatus) :
    (survival.expected ordered alive = .established ↔
      (ordered = .established ∧ alive = .established)) ∧
    (survival.expected ordered alive = .negated ↔
      (ordered = .negated ∨ alive = .negated)) := by
  cases ordered <;> cases alive <;> decide

theorem provision_locations :
    [continuation.provision, payment.provision, adjustment.provision, survival.provision].map
      (fun p => (p.article, p.paragraph)) =
    [(.ordinary 19, "1"), (.ordinary 20, "1"), (.ordinary 21, "1"), (.ordinary 21, "2")] := by decide

end CnLaw.Semantics.Tort.InjuryPeriodicPayments
