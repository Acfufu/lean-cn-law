import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 民间借贷中举证的主体和对象

《最高人民法院关于审理民间借贷案件适用法律若干问题的规定》第14至17条，
2020年12月23日第二次修正，修正文本自2021年1月1日起施行。
原文见 corpus/private_lending_interp.md。个案适用版本及过渡规定另核。
仅判断具体程序规则的触发，不认定借贷成立、存续、清偿或最终胜败。
-/

namespace CnLaw.Semantics.PrivateLendingEvidence

open CnLaw CnLaw.Organization

/-! ## 第14条 基础法律关系与特定协议例外 -/

/-- 凭证包括借据、收据、欠条等，本条首款不要求原告仅有该类凭证。
最后一项为通过调解、和解或清算达成的债权债务协议。 -/
@[legal_model] def underlying : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "private_lending_interp", "2020-12-23", .ordinary 14, "1"⟩
                 quotation := "原告以借据、收据、欠条等债权凭证为依据提起民间借贷诉讼，被告依据基础法律关系提出抗辩或者反诉，并提供证据证明债权纠纷非民间借贷行为引起的，人民法院应当依据查明的案件事实，按照基础法律关系审理。" }
     methods := [.literal]
     conclusion := "凭债权凭证起诉，被告依基础关系抗辩或反诉并证明纠纷另有成因时，按查明的基础关系审理，但排除第2款所列协议。"
     scopeNote := "只判断本条审理路径，不判断基础法律关系的种类或协议的效力。"
     supporting := [{ source := { provision := ⟨.registered "private_lending_interp", "2020-12-23", .ordinary 14, "2"⟩
                                  quotation := "当事人通过调解、和解或者清算达成的债权债务协议，不适用前款规定。" }
                      role := .relatedProvision
                      scopeNote := "调解、和解、清算达成的债权债务协议均排除前款路径。" }]
     externalFacts := ["起诉依据、抗辩、反诉、证明纠纷非借贷引起的证据评价、例外协议。"] },
   fun instrument defence counterclaim proved agreement =>
     instrument.and ((defence.or counterclaim).and (proved.and agreement.not))⟩

theorem underlying_iff (i d c p a : FactStatus) :
    underlying.expected i d c p a = .established ↔
      i = .established ∧ (d = .established ∨ c = .established) ∧
      p = .established ∧ a = .negated := by
  simp only [underlying, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem underlying_negated_iff (i d c p a : FactStatus) :
    underlying.expected i d c p a = .negated ↔
      i = .negated ∨ (d = .negated ∧ c = .negated) ∨
      p = .negated ∨ a = .established := by
  simp only [underlying, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-! ## 第15条第1款与第16条 先后举证的对象 -/

/-- 三项分别指本条要求被告举证、原告仍须证明借贷关系存续、原告仍须证明关系成立。
某项否定只代表本条没有触发该项要求，不免除其他规则下的证明责任。 -/
@[legal_model] structure Burdens where
  defendant : FactStatus
  continuation : FactStatus
  formation : FactStatus
  deriving DecidableEq

@[legal_model] def instrumentOnly : LegalModel (FactStatus → FactStatus → FactStatus → Burdens) :=
  ⟨{ source := { provision := ⟨.registered "private_lending_interp", "2020-12-23", .ordinary 15, "1"⟩
                 quotation := "原告仅依据借据、收据、欠条等债权凭证提起民间借贷诉讼，被告抗辩已经偿还借款的，被告应当对其主张提供证据证明。被告提供相应证据证明其主张后，原告仍应就借贷关系的存续承担举证责任。" }
     methods := [.literal]
     conclusion := "仅凭债权凭证起诉时，被告主张已经偿还即应举证。其提供相应证据证明后，原告仍须证明借贷关系存续。"
     scopeNote := "以偿还本案借款为抗辩，区别于第16条对转账用途的抗辩。"
     externalFacts := ["是否仅凭债权凭证起诉、是否抗辩已经还款、被告是否已提供相应证据证明。"] },
   fun onlyNote repaid supported =>
     let first := onlyNote.and repaid
     ⟨first, first.and supported, .negated⟩⟩

@[legal_model] def transferOnly : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → Burdens) :=
  ⟨{ source := { provision := ⟨.registered "private_lending_interp", "2020-12-23", .ordinary 16, "1"⟩
                 quotation := "原告仅依据金融机构的转账凭证提起民间借贷诉讼，被告抗辩转账系偿还双方之前借款或者其他债务的，被告应当对其主张提供证据证明。被告提供相应证据证明其主张后，原告仍应就借贷关系的成立承担举证责任。" }
     methods := [.literal]
     conclusion := "仅凭金融机构转账凭证起诉，抗辩转账是偿还双方之前借款或其他债务，被告应举证。提供相应证据证明后，原告仍须证明借贷关系成立。"
     scopeNote := "不把一笔既往债务的成立直接视为本次转账系还债。"
     externalFacts := ["原告唯一凭证类型、被告对本笔转账的两种抗辩、对相应抗辩的举证评价。"] },
   fun onlyTransfer priorLoan otherDebt supported =>
     let first := onlyTransfer.and (priorLoan.or otherDebt)
     ⟨first, .negated, first.and supported⟩⟩

theorem instrument_burdens (i r p : FactStatus) :
    let b := instrumentOnly.expected i r p
    (b.defendant = .established ↔ i = .established ∧ r = .established) ∧
    (b.defendant = .negated ↔ i = .negated ∨ r = .negated) ∧
    (b.continuation = .established ↔ (i = .established ∧ r = .established) ∧ p = .established) ∧
    (b.continuation = .negated ↔ (i = .negated ∨ r = .negated) ∨ p = .negated) ∧
    b.formation = .negated := by
  simp only [instrumentOnly, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, iff_self, and_self]

theorem transfer_burdens (t l d p : FactStatus) :
    let b := transferOnly.expected t l d p
    let defence := l = .established ∨ d = .established
    let absent := l = .negated ∧ d = .negated
    (b.defendant = .established ↔ t = .established ∧ defence) ∧
    (b.defendant = .negated ↔ t = .negated ∨ absent) ∧
    b.continuation = .negated ∧
    (b.formation = .established ↔ (t = .established ∧ defence) ∧ p = .established) ∧
    (b.formation = .negated ↔ (t = .negated ∨ absent) ∨ p = .negated) := by
  simp [transferOnly, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 同样是抗辩已经提出，被告举证待核的影响落在两个不同的待证事实上。 -/
theorem distinct_objects (p : FactStatus) :
    instrumentOnly.expected .established .established p = ⟨.established, p, .negated⟩ ∧
    transferOnly.expected .established .negated .established p = ⟨.established, .negated, p⟩ := by
  cases p <;> decide

/-! ## 第15条第2款与第17条 法院查证及无法确认的主要事实 -/

@[legal_model] def investigation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "private_lending_interp", "2020-12-23", .ordinary 15, "2"⟩
                 quotation := "被告抗辩借贷行为尚未实际发生并能作出合理说明的，人民法院应当结合借贷金额、款项交付、当事人的经济能力、当地或者当事人之间的交易方式、交易习惯、当事人财产变动情况以及证人证言等事实和因素，综合判断查证借贷事实是否发生。" }
     methods := [.literal]
     conclusion := "被告抗辩借贷未实际发生并能合理说明时，应综合查证借贷事实。"
     scopeNote := "仅测试本款明示的抗辩与合理说明，不裁断其与其他证据规则的适用范围，也不把列举的查证因素变为必备条件。"
     externalFacts := ["否认实际发生的抗辩、对说明是否合理的评价。"] },
   fun denied reasonable => denied.and reasonable⟩

theorem investigation_iff (d r : FactStatus) :
    (investigation.expected d r = .established ↔ d = .established ∧ r = .established) ∧
    (investigation.expected d r = .negated ↔ d = .negated ∨ r = .negated) := by
  cases d <;> cases r <;> decide

@[legal_model] def nonRecognition : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "private_lending_interp", "2020-12-23", .ordinary 17, "1"⟩
                 quotation := "依据《最高人民法院关于适用〈中华人民共和国民事诉讼法〉的解释》第一百七十四条第二款之规定，负有举证责任的原告无正当理由拒不到庭，经审查现有证据无法确认借贷行为、借贷金额、支付方式等案件主要事实的，人民法院对原告主张的事实不予认定。" }
     methods := [.literal]
     conclusion := "负有举证责任的原告无正当理由拒不到庭，审查现有证据仍无法确认主要事实，才依本条不认定其所主张事实。"
     scopeNote := "不将未到庭直接当作拒不到庭，也不据此驳回全部诉讼请求。"
     externalFacts := ["原告负举证责任、拒不到庭、存在正当理由、经审查现有证据仍无法确认主要事实。"] },
   fun burden refuses justified unresolved =>
     burden.and (refuses.and (justified.not.and unresolved))⟩

theorem non_recognition_iff (b r j u : FactStatus) :
    nonRecognition.expected b r j u = .established ↔
      b = .established ∧ r = .established ∧ j = .negated ∧ u = .established := by
  simp only [nonRecognition, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem non_recognition_negated_iff (b r j u : FactStatus) :
    nonRecognition.expected b r j u = .negated ↔
      b = .negated ∨ r = .negated ∨ j = .established ∨ u = .negated := by
  simp only [nonRecognition, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem provision_locations :
    ((underlying.reading.source :: underlying.supporting) ++
      [instrumentOnly.reading.source, investigation.reading.source,
       transferOnly.reading.source, nonRecognition.reading.source]).map
        (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 14, "1"), (.ordinary 14, "2"), (.ordinary 15, "1"), (.ordinary 15, "2"),
       (.ordinary 16, "1"), (.ordinary 17, "1")] := by decide

end CnLaw.Semantics.PrivateLendingEvidence
