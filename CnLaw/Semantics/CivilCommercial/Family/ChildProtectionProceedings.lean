import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 抢夺、藏匿未成年子女后的三类救济与抚养考量

民法典婚姻家庭编解释（二）第12至14条，法释〔2025〕1号，
2024年11月25日通过，2025年2月1日起施行。原文见 corpus/civil_code_family_interp2.md。
以适用本解释的未成年子女案件为限。每次固定一个行为方和另一方，分别核实主体范围。
-/

namespace CnLaw.Semantics.Family.ChildProtectionProceedings

open CnLaw CnLaw.Organization

/-- 第12条第1款的两种申请各自产生相应的支持事由。 -/
@[legal_model] def protection : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 12, "1"⟩
                 quotation := "父母一方或者其近亲属等抢夺、藏匿未成年子女，另一方向人民法院申请人身安全保护令或者参照适用民法典第九百九十七条规定申请人格权侵害禁令的，人民法院依法予以支持。" }
     methods := [.literal]
     conclusion := "父母一方或其近亲属等抢夺、藏匿未成年子女时，分别核对另一方的保护令和人格权侵害禁令申请。"
     scopeNote := "核验第一款所列事由。人格权侵害禁令参照适用民法典第997条，具体程序及其他依据另核。"
     externalFacts := ["行为及主体归属、另一方向法院提出的各项申请。"] },
   fun taken order injunction => (taken.and order, taken.and injunction)⟩

/-- 第12条第2款。第一项为告知义务，第二项为本款明示转回第一款的事由。 -/
@[legal_model] def justification : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 12, "2"⟩
                 quotation := "抢夺、藏匿未成年子女一方以另一方存在赌博、吸毒、家庭暴力等严重侵害未成年子女合法权益情形，主张其抢夺、藏匿行为有合理事由的，人民法院应当告知其依法通过撤销监护人资格、中止探望或者变更抚养关系等途径解决。当事人对其上述主张未提供证据证明且未在合理期限内提出相关请求的，人民法院依照前款规定处理。" }
     methods := [.literal]
     conclusion := "行为方以另一方严重侵害子女权益为由主张正当事由，法院应告知法定解决途径。未提供证据证明且未及时提出相关请求时，依第一款处理。"
     scopeNote := "有一项不能认定为缺失时，不反推第一款失效、抗辩成立或法院应驳回申请。"
     externalFacts := ["行为方提出本款所指主张、提供证据证明该主张、在合理期限内提出相关请求。"] },
   fun claim proof timely => (claim, claim.and (proof.not.and timely.not))⟩

theorem protection_iff (t o i : FactStatus) :
    ((protection.expected t o i).1 = .established ↔ t = .established ∧ o = .established) ∧
    ((protection.expected t o i).2 = .established ↔ t = .established ∧ i = .established) ∧
    ((protection.expected t o i).1 = .negated ↔ t = .negated ∨ o = .negated) ∧
    ((protection.expected t o i).2 = .negated ↔ t = .negated ∨ i = .negated) := by
  cases t <;> cases o <;> cases i <;> decide

theorem justification_iff (c p t : FactStatus) :
    (justification.expected c p t).1 = c ∧
    ((justification.expected c p t).2 = .established ↔
      c = .established ∧ p = .negated ∧ t = .negated) ∧
    ((justification.expected c p t).2 = .negated ↔
      c = .negated ∨ p = .established ∨ t = .established) := by
  cases c <;> cases p <;> cases t <;> decide

/-- 第13条。法院实际作出本条临时安排才据此明确协助义务。 -/
@[legal_model] def temporaryCare : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 13, "1"⟩
                 quotation := "夫妻分居期间，一方或者其近亲属等抢夺、藏匿未成年子女，致使另一方无法履行监护职责，另一方请求行为人承担民事责任的，人民法院可以参照适用民法典第一千零八十四条关于离婚后子女抚养的有关规定，暂时确定未成年子女的抚养事宜，并明确暂时直接抚养未成年子女一方有协助另一方履行监护职责的义务。" }
     methods := [.literal]
     conclusion := "分居期间的抢夺、藏匿致另一方无法履行监护职责，该方请求行为人承担民事责任时，法院可以暂定抚养。作此安排时明确协助义务。"
     scopeNote := "第一项表示可以参照适用民法典第1084条，第二项表示本条下随安排明确协助义务的条件。"
     externalFacts := ["分居期间、行为与主体、监护不能及因果关系、另一方请求、法院实际暂定抚养。"] },
   fun separated taken prevented requested decided =>
     let basis := separated.and (taken.and (prevented.and requested))
     (basis, basis.and decided)⟩

theorem temporary_iff (s t p r d : FactStatus) :
    ((temporaryCare.expected s t p r d).1 = .established ↔
      s = .established ∧ t = .established ∧ p = .established ∧ r = .established) ∧
    ((temporaryCare.expected s t p r d).1 = .negated ↔
      s = .negated ∨ t = .negated ∨ p = .negated ∨ r = .negated) ∧
    ((temporaryCare.expected s t p r d).2 = .established ↔
      (temporaryCare.expected s t p r d).1 = .established ∧ d = .established) ∧
    ((temporaryCare.expected s t p r d).2 = .negated ↔
      (temporaryCare.expected s t p r d).1 = .negated ∨ d = .negated) := by
  simp only [temporaryCare, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

/-- 第14条第4项只考察父母一方自身的行为。另一方是否严重侵害子女权益须独立查明。 -/
@[legal_model] structure Grounds where
  violenceAbuseOrAbandonment : FactStatus
  vice : FactStatus
  seriousDisloyalty : FactStatus
  parentTookOrHid : FactStatus
  seriousHarmByOther : FactStatus
  otherDetriment : FactStatus

@[legal_model] def anyGround (g : Grounds) : FactStatus :=
  g.violenceAbuseOrAbandonment.or (g.vice.or (g.seriousDisloyalty.or
    ((g.parentTookOrHid.and g.seriousHarmByOther.not).or g.otherDetriment)))

/-- 仅输入已经确认未成年的子女的实足周岁。未知年龄时不得默认达到门槛。 -/
@[legal_model] def ageGate : Option Nat → FactStatus
  | none => .undetermined
  | some years => if 2 ≤ years then .established else .negated

@[legal_model] def priority : LegalModel (FactStatus → FactStatus → Option Nat → Grounds → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 14, "1"⟩
                 quotation := "离婚诉讼中，父母均要求直接抚养已满两周岁的未成年子女，一方有下列情形之一的，人民法院应当按照最有利于未成年子女的原则，优先考虑由另一方直接抚养：" }
     methods := [.literal]
     conclusion := "离婚诉讼中双方均要求直接抚养已满两周岁的未成年子女，一方具备任一列举事由，应按最有利于子女原则优先考虑另一方。"
     scopeNote := "双向分别核对，双方均有事由时不排序，不作最终抚养决定。"
     supporting := [
       { source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 14, "1.1"⟩
                     quotation := "（一）实施家庭暴力或者虐待、遗弃家庭成员；" }
         role := .relatedProvision
         scopeNote := "家庭暴力、虐待或遗弃。" },
       { source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 14, "1.2"⟩
                     quotation := "（二）有赌博、吸毒等恶习；" }
         role := .relatedProvision
         scopeNote := "赌博、吸毒等恶习。" },
       { source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 14, "1.3"⟩
                     quotation := "（三）重婚、与他人同居或者其他严重违反夫妻忠实义务情形；" }
         role := .relatedProvision
         scopeNote := "严重违反夫妻忠实义务。" },
       { source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 14, "1.4"⟩
                     quotation := "（四）抢夺、藏匿未成年子女且另一方不存在本条第一项或者第二项等严重侵害未成年子女合法权益情形；" }
         role := .relatedProvision
         scopeNote := "抢夺、藏匿与另一方的情况。" },
       { source := { provision := ⟨.registered "civil_code_family_interp2", "2024-11-25", .ordinary 14, "1.5"⟩
                     quotation := "（五）其他不利于未成年子女身心健康的情形。" }
         role := .relatedProvision
         scopeNote := "其他不利于子女身心健康的情形。" }]
     externalFacts := ["诉讼阶段、双方请求、未成年与实足年龄、五项事由及另一方严重侵害事实。"] },
   fun divorce both age g => divorce.and (both.and ((ageGate age).and (anyGround g)))⟩

theorem grounds_iff (g : Grounds) :
    (anyGround g = .established ↔ g.violenceAbuseOrAbandonment = .established ∨
      g.vice = .established ∨ g.seriousDisloyalty = .established ∨
      (g.parentTookOrHid = .established ∧ g.seriousHarmByOther = .negated) ∨
      g.otherDetriment = .established) ∧
    (anyGround g = .negated ↔ g.violenceAbuseOrAbandonment = .negated ∧
      g.vice = .negated ∧ g.seriousDisloyalty = .negated ∧
      (g.parentTookOrHid = .negated ∨ g.seriousHarmByOther = .established) ∧
      g.otherDetriment = .negated) := by
  simp only [anyGround, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

theorem age_iff (y : Nat) :
    (ageGate (some y) = .established ↔ 2 ≤ y) ∧
    (ageGate (some y) = .negated ↔ y < 2) := by
  by_cases h : 2 ≤ y
  · simp [ageGate, h, Nat.not_lt.mpr h]
  · simp [ageGate, h, Nat.not_le.mp h]

theorem priority_iff (d b : FactStatus) (a : Option Nat) (g : Grounds) :
    (priority.expected d b a g = .established ↔ d = .established ∧ b = .established ∧
      ageGate a = .established ∧ anyGround g = .established) ∧
    (priority.expected d b a g = .negated ↔ d = .negated ∨ b = .negated ∨
      ageGate a = .negated ∨ anyGround g = .negated) := by
  simp only [priority, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem taking_alone (harm : FactStatus) :
    let g : Grounds := ⟨.negated, .negated, .negated, .established, harm, .negated⟩
    priority.expected .established .established (some 1) g = .negated ∧
    priority.expected .established .established (some 2) g = harm.not ∧
    priority.expected .established .established none g = FactStatus.undetermined.and harm.not := by
  cases harm <;> decide

theorem provision_locations :
    ([protection.reading.source, justification.reading.source, temporaryCare.reading.source,
       priority.reading.source] ++ priority.supporting).map (fun s =>
        (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 12, "1"), (.ordinary 12, "2"), (.ordinary 13, "1"), (.ordinary 14, "1"),
       (.ordinary 14, "1.1"), (.ordinary 14, "1.2"), (.ordinary 14, "1.3"),
       (.ordinary 14, "1.4"), (.ordinary 14, "1.5")] := by decide

end CnLaw.Semantics.Family.ChildProtectionProceedings
