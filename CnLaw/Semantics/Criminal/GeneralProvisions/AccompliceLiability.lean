import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》第二十七至二十九条：从犯、胁从犯与教唆犯的处罚边界

2023 年修正、2024-03-01 施行的现行《中华人民共和国刑法》总则文本
（`cn_08_001`，`corpus/criminal_law_general.md`）第二十七条至第二十九条：
从犯的认定与“应当从轻、减轻处罚或者免除处罚”、胁从犯的“应当减轻处罚或者免除处罚”、
教唆犯按共同犯罪中的作用处罚、教唆不满十八周岁的人犯罪应当从重，
以及被教唆的人没有犯被教唆的罪时可以从轻或者减轻处罚。

本模块只核第二十七至二十九条明列的处罚条件、法定选项与竞合关系；
共同犯罪前提（第二十五条）、主犯与犯罪集团首要分子的归责范围（第二十六条）
另见既有 `CnLaw.Semantics.CriminalPrincipalScope`。具体作用大小、是否被胁迫、
年龄、被教唆人是否实施犯罪及个案裁量由外部核定；不认定立法漏洞。
-/

namespace CnLaw.Semantics.CriminalAccompliceLiability

open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取成立的通用展开"]
private theorem either_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定成立的通用展开"]
private theorem not_established_iff (s : FactStatus) :
    s.not = .established ↔ s = .negated := by
  cases s <;> decide

@[legal_auxiliary "三值合取否定的通用展开"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定为否定的通用展开"]
private theorem not_negated_iff (s : FactStatus) :
    s.not = .negated ↔ s = .established := by
  cases s <;> decide

@[legal_auxiliary "三值合取被否定项吸收的通用展开"]
private theorem and_negated_right (a : FactStatus) :
    a.and .negated = .negated := by
  cases a <;> rfl

@[legal_auxiliary "三值布尔提升成立的充要条件"]
private theorem ofBool_established_iff (b : Bool) :
    FactStatus.ofBool b = .established ↔ b = true := by
  cases b <;> decide

/-! ## 一、第二十七条：从犯的认定与应当从宽的三种选项 -/

@[legal_model] structure AccessoryFacts where
  /-- 是否属于第二十五条意义上的共同犯罪。 -/
  jointCrime : FactStatus
  /-- 是否在共同犯罪中起次要或者辅助作用。 -/
  secondaryOrAuxiliaryRole : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art27Accessory :
    LegalModel (AccessoryFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 27 "1"
       "在共同犯罪中起次要或者辅助作用的，是从犯。"
     methods := [.literal]
     conclusion := "共同犯罪中起次要或者辅助作用的，是从犯；共同犯罪前提或次要、辅助作用要件不成立，即不成立从犯。"
     scopeNote := "仅核第二十七条第一款从犯身份；主犯与犯罪集团首要分子的归责范围见既有 CriminalPrincipalScope，第二十八、二十九条另见本模块后文。"
     externalFacts := ["是否二人以上共同故意犯罪，是否在共同犯罪中起次要或者辅助作用。"] },
   fun f => f.jointCrime.and f.secondaryOrAuxiliaryRole⟩

theorem art27_accessory_iff (f : AccessoryFacts) :
    art27Accessory.expected f = .established ↔
      f.jointCrime = .established ∧ f.secondaryOrAuxiliaryRole = .established := by
  simp [art27Accessory, FactStatus.and_eq_established_iff]

/-- 从犯的法定从宽范围：从轻、减轻处罚或者免除处罚三者均在“应当”选择范围内；
不是同时适用三种，而是必须在该三项中选择。 -/
@[legal_model] def art27Disposition :
    LegalModel (FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 27 "2"
       "对于从犯，应当从轻、减轻处罚或者免除处罚。"
     methods := [.literal]
     conclusion := "从犯成立的，应当在从轻处罚、减轻处罚或者免除处罚三者中选择；三项均在法定应当从宽范围内。"
     scopeNote := "只表达第二十七条第二款的法定选项范围，不决定个案选择哪一项；其他法定、酌定量刑情节不在本模型内。"
     externalFacts := ["从犯身份是否成立，以及个案在三种法定选项中的具体选择。"] },
   fun accessory => (accessory, accessory, accessory)⟩

theorem art27_range_iff (s : FactStatus) :
    ((art27Disposition.expected s).1 = .established ↔ s = .established) ∧
    ((art27Disposition.expected s).2.1 = .established ↔ s = .established) ∧
    ((art27Disposition.expected s).2.2 = .established ↔ s = .established) := by
  cases s <;> decide

theorem art27_range_exact (s : FactStatus) :
    art27Disposition.expected s = (s, s, s) := rfl

theorem art27_disposition_undetermined_exact :
    let x := art27Disposition.expected .undetermined
    x.1 = .undetermined ∧ x.2.1 = .undetermined ∧ x.2.2 = .undetermined := by
  decide

theorem art27_range_edges :
    (art27Disposition.expected .established).1 = .established ∧
    (art27Disposition.expected .established).2.1 = .established ∧
    (art27Disposition.expected .established).2.2 = .established ∧
    (art27Disposition.expected .negated).1 = .negated ∧
    (art27Disposition.expected .negated).2.1 = .negated ∧
    (art27Disposition.expected .negated).2.2 = .negated := by
  decide

/-! ## 二、第二十八条：胁从犯的处罚范围（不含从轻） -/

@[legal_model] structure CoercedFacts where
  /-- 是否被胁迫参加犯罪。 -/
  coercedParticipation : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art28Coerced :
    LegalModel (CoercedFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 28 "1"
       "对于被胁迫参加犯罪的，应当按照他的犯罪情节减轻处罚或者免除处罚。"
     methods := [.literal]
     conclusion := "被胁迫参加犯罪的，属于第二十八条规定的胁从犯情形；未达到被胁迫参加犯罪要件的，不适用本条。"
     scopeNote := "仅核被胁迫参加犯罪这一法定前提；被胁迫的程度、是否同时符合从犯或紧急避险、与共同犯罪前提的关系由外部认定。"
     externalFacts := ["行为人是否被胁迫参加犯罪。"] },
   fun f => f.coercedParticipation⟩

theorem art28_coerced_iff (f : CoercedFacts) :
    art28Coerced.expected f = .established ↔
      f.coercedParticipation = .established := by
  simp [art28Coerced]

/-- 胁从犯的法定处罚范围只列减轻处罚或者免除处罚，不列从轻处罚。 -/
@[legal_model] def art28Disposition :
    LegalModel (FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 28 "1"
       "对于被胁迫参加犯罪的，应当按照他的犯罪情节减轻处罚或者免除处罚。"
     methods := [.literal]
     conclusion := "被胁迫参加犯罪的，应当根据犯罪情节在减轻处罚或者免除处罚之间选择；第二十八条未将从轻处罚列入本条法定范围。"
     scopeNote := "只列第二十八条的法定处罚范围；不排除其他条文规定的从轻情节，也不判断犯罪情节轻重与个案选择。"
     externalFacts := ["被胁迫参加犯罪是否成立、犯罪情节以及减轻或免除的选择。"] },
   fun coerced => (.negated, coerced, coerced)⟩

theorem art28_disposition_iff (s : FactStatus) :
    (art28Disposition.expected s).1 = .negated ∧
    ((art28Disposition.expected s).2.1 = .established ↔ s = .established) ∧
    ((art28Disposition.expected s).2.2 = .established ↔ s = .established) := by
  cases s <;> decide

/-- 第28条对任意状态 s 的完整向量：从轻位恒否，减轻与免除位均精确等于 s。 -/
theorem art28_disposition_exact (s : FactStatus) :
    art28Disposition.expected s = (.negated, s, s) := rfl

theorem art28_disposition_undetermined_exact :
    let x := art28Disposition.expected .undetermined
    x.1 = .negated ∧ x.2.1 = .undetermined ∧ x.2.2 = .undetermined := by
  decide

/-- 同时被胁迫参加犯罪并起次要、辅助作用时，第二十七条与第二十八条的
法定选项在“从轻”上不同：第二十七条包含从轻，第二十八条不包含从轻。 -/
theorem art27_art28_range_comparison :
    let a := art27Disposition.expected .established
    let c := art28Disposition.expected .established
    a.1 = .established ∧ c.1 = .negated ∧
      a.2.1 = .established ∧ c.2.1 = .established ∧
      a.2.2 = .established ∧ c.2.2 = .established := by
  decide

/-! ## 三、第二十九条：教唆犯、教唆未成年人从重与教唆未遂从宽 -/

@[legal_model] structure InstigatorFacts where
  /-- 教唆他人犯罪。 -/
  instigatedOther : FactStatus
  /-- 被教唆人犯罪时的周岁年龄。 -/
  instigatedAgeYears : Nat
  /-- 被教唆的人是否犯了被教唆的罪。 -/
  committedInstigatedCrime : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art29Instigator :
    LegalModel (InstigatorFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 29 "1"
       "教唆他人犯罪的，应当按照他在共同犯罪中所起的作用处罚。教唆不满十八周岁的人犯罪的，应当从重处罚。"
     methods := [.literal]
     conclusion := "教唆他人犯罪的，按照他在共同犯罪中所起的作用处罚；教唆不满十八周岁的人犯罪的，应当从重处罚。"
     scopeNote := "只核教唆犯的适用前提与从重条件；按共同犯罪中所起作用确定具体处罚档次属外部量刑判断，不表示教唆犯固定按主犯或从犯处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 29 "2"
         "如果被教唆的人没有犯被教唆的罪，对于教唆犯，可以从轻或者减轻处罚。",
         .relatedProvision, "第二十九条第二款另设被教唆人未犯被教唆罪时的从宽许可。"⟩]
     externalFacts := ["是否教唆他人犯罪、被教唆人年龄及被教唆人是否实施被教唆的罪。"] },
   fun f => f.instigatedOther⟩

theorem art29_instigator_iff (f : InstigatorFacts) :
    art29Instigator.expected f = .established ↔
      f.instigatedOther = .established := by
  simp [art29Instigator]

@[legal_model] def art29MinorAggravation :
    LegalModel (InstigatorFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 29 "1"
       "教唆不满十八周岁的人犯罪的，应当从重处罚。"
     methods := [.literal]
     conclusion := "教唆不满十八周岁的人犯罪的，应当从重处罚；被教唆人年满十八周岁的不适用本句，年龄恰为十七周岁仍属不满十八周岁。"
     scopeNote := "仅核第二十九条第一款后段从重条件；从重幅度、与从轻或减轻情节竞合时的适用顺序由外部裁量。"
     externalFacts := ["是否教唆他人犯罪、被教唆人犯罪时的周岁年龄。"] },
   fun f =>
     let under18 := FactStatus.ofBool (decide (f.instigatedAgeYears < 18))
     f.instigatedOther.and under18⟩

theorem art29_minor_aggravation_iff (f : InstigatorFacts) :
    art29MinorAggravation.expected f = .established ↔
      f.instigatedOther = .established ∧ f.instigatedAgeYears < 18 := by
  unfold art29MinorAggravation
  simp only [FactStatus.and_eq_established_iff, ofBool_established_iff,
    decide_eq_true_eq]

theorem art29_age_boundary :
    art29MinorAggravation.expected ⟨.established, 17, .established⟩ = .established ∧
    art29MinorAggravation.expected ⟨.established, 18, .established⟩ = .negated := by
  decide

/-- 教唆事实未定时，未满十八周岁从重位为未定，已满十八周岁为否定。 -/
theorem art29_minor_aggravation_undetermined_edges :
    art29MinorAggravation.expected ⟨.undetermined, 17, .negated⟩ = .undetermined ∧
    art29MinorAggravation.expected ⟨.undetermined, 18, .negated⟩ = .negated := by
  decide

/-- 被教唆的人没有犯被教唆的罪的，可以从轻或者减轻处罚；两项均属许可而非必须。 -/
@[legal_model] def art29NoCrimeLeniency :
    LegalModel (InstigatorFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 29 "2"
       "如果被教唆的人没有犯被教唆的罪，对于教唆犯，可以从轻或者减轻处罚。"
     methods := [.literal]
     conclusion := "被教唆的人没有犯被教唆的罪的，对于教唆犯，可以从轻或者减轻处罚；从轻、减轻均属裁量许可。"
     scopeNote := "只核被教唆人没有犯被教唆的罪这一从宽许可前提；被教唆人犯其他罪、犯罪未完成形态及是否实际从宽另核。"
     externalFacts := ["是否教唆他人犯罪、被教唆的人是否犯被教唆的罪。"] },
   fun f =>
     let permitted := f.instigatedOther.and f.committedInstigatedCrime.not
     (permitted, permitted)⟩

theorem art29_no_crime_iff (f : InstigatorFacts) :
    ((art29NoCrimeLeniency.expected f).1 = .established ↔
      f.instigatedOther = .established ∧
        f.committedInstigatedCrime = .negated) ∧
    ((art29NoCrimeLeniency.expected f).2 = .established ↔
      f.instigatedOther = .established ∧
        f.committedInstigatedCrime = .negated) := by
  unfold art29NoCrimeLeniency
  simp only [FactStatus.and_eq_established_iff, not_established_iff]
  constructor <;> grind

/-- 第29条第2款两位从宽许可的完整三值等式及否定充要条件。 -/
theorem art29_no_crime_exact (f : InstigatorFacts) :
    (art29NoCrimeLeniency.expected f).1 =
      f.instigatedOther.and f.committedInstigatedCrime.not ∧
    (art29NoCrimeLeniency.expected f).2 =
      f.instigatedOther.and f.committedInstigatedCrime.not := by
  simp [art29NoCrimeLeniency]

theorem art29_no_crime_negated_iff (f : InstigatorFacts) :
    ((art29NoCrimeLeniency.expected f).1 = .negated ↔
      f.instigatedOther = .negated ∨
        f.committedInstigatedCrime = .established) ∧
    ((art29NoCrimeLeniency.expected f).2 = .negated ↔
      f.instigatedOther = .negated ∨
        f.committedInstigatedCrime = .established) := by
  simp [art29NoCrimeLeniency, and_negated_iff, not_negated_iff]

/-- 教唆不满十八周岁的人犯罪且被教唆人没有犯被教唆的罪时，
从重处罚与可以从轻、减轻的许可可以同时成立，法条未规定二者自动抵消。 -/
theorem art29_aggravation_and_leniency_coexist :
    art29MinorAggravation.expected ⟨.established, 17, .negated⟩ = .established ∧
    (art29NoCrimeLeniency.expected ⟨.established, 17, .negated⟩).1 = .established ∧
    (art29NoCrimeLeniency.expected ⟨.established, 17, .negated⟩).2 = .established := by
  decide

-- 逐模型核对主法源条号与款号，防止条文错位。
example :
    [(art27Accessory.reading.source.provision.article.base,
        art27Accessory.reading.source.provision.paragraph),
      (art27Disposition.reading.source.provision.article.base,
        art27Disposition.reading.source.provision.paragraph),
      (art28Coerced.reading.source.provision.article.base,
        art28Coerced.reading.source.provision.paragraph),
      (art28Disposition.reading.source.provision.article.base,
        art28Disposition.reading.source.provision.paragraph),
      (art29Instigator.reading.source.provision.article.base,
        art29Instigator.reading.source.provision.paragraph),
      (art29MinorAggravation.reading.source.provision.article.base,
        art29MinorAggravation.reading.source.provision.paragraph),
      (art29NoCrimeLeniency.reading.source.provision.article.base,
        art29NoCrimeLeniency.reading.source.provision.paragraph)].map
        (fun p => (p.1, p.2)) =
      [(27, "1"), (27, "2"), (28, "1"), (28, "1"), (29, "1"), (29, "1"), (29, "2")] := rfl

example :
    [art27Accessory.reading, art27Disposition.reading, art28Coerced.reading,
      art28Disposition.reading, art29Instigator.reading,
      art29MinorAggravation.reading, art29NoCrimeLeniency.reading].map
        (fun r => r.supporting.map
          (fun s => (s.source.provision.article.base, s.source.provision.paragraph))) =
      [[], [], [], [], [(29, "2")], [], []] := rfl

end CnLaw.Semantics.CriminalAccompliceLiability
