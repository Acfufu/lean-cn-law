import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》第十八、十九条：刑事责任能力与特定主体从宽

2023 年修正、2024-03-01 施行的现行《中华人民共和国刑法》总则文本
（`cn_08_001`，`corpus/criminal_law_general.md`）第十八条与第十九条：
精神病人不能辨认或者不能控制时的免责及看管医疗、间歇性精神病人精神正常时的责任、
尚未完全丧失辨认或者控制能力时的责任与从宽、醉酒人的责任，
以及又聋又哑的人或者盲人犯罪的可以从宽。

本模块只核上述条文明列的精神状态、程序确认、醉酒、感官障碍与法定后果；
是否患有精神病、行为时的辨认控制能力、法定程序鉴定、间歇性状态、醉酒程度、
“必要的时候”的强制医疗、又聋又哑或盲目的具体认定及个案从宽幅度由外部核定。
本模块不认定立法缺陷；不确定事实保留为 `.undetermined`。
-/

namespace CnLaw.Semantics.CriminalCapacityLeniency

open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取成立的通用展开"]
private theorem either_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定成立的通用展开"]
private theorem not_established_iff (s : FactStatus) :
    s.not = .established ↔ s = .negated := by
  cases s <;> decide

/-! ## 一、第十八条第一款：不能辨认或者不能控制时的无刑事责任能力 -/

@[legal_model] structure NoCapacityFacts where
  /-- 行为人是否属于精神病人。 -/
  mentalIllness : FactStatus
  /-- 行为时不能辨认自己的行为。 -/
  cannotRecognize : FactStatus
  /-- 行为时不能控制自己的行为。 -/
  cannotControl : FactStatus
  /-- 是否经法定程序鉴定确认。 -/
  confirmedByStatutoryProcedure : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art18NoLiability :
    LegalModel (NoCapacityFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 18 "1"
       "精神病人在不能辨认或者不能控制自己行为的时候造成危害结果，经法定程序鉴定确认的，不负刑事责任，但是应当责令他的家属或者监护人严加看管和医疗；在必要的时候，由政府强制医疗。"
     methods := [.literal]
     conclusion := "精神病人行为时不能辨认或者不能控制自己行为，且经法定程序鉴定确认的，不负刑事责任；精神病人身份、不能辨认或不能控制、法定程序确认三者缺一不成立。"
     scopeNote := "仅核第十八条第一款不负刑事责任的前提；“造成危害结果”作为该款适用场景由外部事实提供；不等于民事、行政责任或强制医疗程序结论。"
     assumptions := ["“不能辨认”与“不能控制”取并列选择关系，任一成立即为不能辨认或者不能控制。"],
     externalFacts := ["是否属于精神病人，行为时是否不能辨认或不能控制自己行为，是否经法定程序鉴定确认。"] },
   fun f =>
     f.mentalIllness.and
       ((f.cannotRecognize.or f.cannotControl).and f.confirmedByStatutoryProcedure)⟩

theorem art18_no_liability_exact (f : NoCapacityFacts) :
    art18NoLiability.expected f =
      f.mentalIllness.and
        ((f.cannotRecognize.or f.cannotControl).and
          f.confirmedByStatutoryProcedure) := rfl

theorem art18_no_liability_undetermined_edges :
    art18NoLiability.expected
      ⟨.established, .established, .undetermined, .established⟩ = .established ∧
    art18NoLiability.expected
      ⟨.established, .undetermined, .undetermined, .established⟩ = .undetermined := by
  decide

theorem art18_no_liability_iff (f : NoCapacityFacts) :
    art18NoLiability.expected f = .established ↔
      f.mentalIllness = .established ∧
        (f.cannotRecognize = .established ∨ f.cannotControl = .established) ∧
        f.confirmedByStatutoryProcedure = .established := by
  unfold art18NoLiability
  simp only [FactStatus.and_eq_established_iff, either_iff]

/-- 第十八条第一款后段：不负刑事责任时，应当责令家属或监护人严加看管和医疗；
必要时，由政府强制医疗。 -/
@[legal_model] def art18Measures :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 18 "1"
       "但是应当责令他的家属或者监护人严加看管和医疗；在必要的时候，由政府强制医疗。"
     methods := [.literal]
     conclusion := "不负刑事责任的精神病人，应当责令其家属或者监护人严加看管和医疗；必要的时候，由政府强制医疗。"
     scopeNote := "只核第十八条第一款后段的两项措施；家属、监护人的确定与“必要的时候”的认定由外部核定，不涉及强制医疗决定程序。"
     externalFacts := ["是否已确认不负刑事责任，是否属于必要的时候由政府强制医疗。"] },
   fun noLiability necessary =>
     (noLiability, noLiability.and necessary)⟩

theorem art18_measures_exact (noLiability necessary : FactStatus) :
    art18Measures.expected noLiability necessary =
      (noLiability, noLiability.and necessary) := rfl

theorem art18_measures_iff (noLiability necessary : FactStatus) :
    ((art18Measures.expected noLiability necessary).1 = .established ↔
      noLiability = .established) ∧
    ((art18Measures.expected noLiability necessary).2 = .established ↔
      noLiability = .established ∧ necessary = .established) := by
  cases noLiability <;> cases necessary <;>
    simp [art18Measures, FactStatus.and_eq_established_iff]

/-! ## 二、第十八条第二款：间歇性精神病人精神正常时的责任 -/

@[legal_model] structure IntermittentFacts where
  intermittentMentalIllness : FactStatus
  inNormalMentalState : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art18Intermittent :
    LegalModel (IntermittentFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 18 "2"
       "间歇性的精神病人在精神正常的时候犯罪，应当负刑事责任。"
     methods := [.literal]
     conclusion := "间歇性的精神病人在精神正常的时候犯罪，应当负刑事责任；间歇性精神病与精神正常两项须同时成立。"
     scopeNote := "只核第十八条第二款的责任成立；精神正常时点的认定、是否处于发病期及与第一款、第三款的关系另核。"
     externalFacts := ["是否属于间歇性精神病人，犯罪时是否处于精神正常状态。"] },
   fun f => f.intermittentMentalIllness.and f.inNormalMentalState⟩

theorem art18_intermittent_iff (f : IntermittentFacts) :
    art18Intermittent.expected f = .established ↔
      f.intermittentMentalIllness = .established ∧
        f.inNormalMentalState = .established := by
  simp [art18Intermittent, FactStatus.and_eq_established_iff]

theorem art18_intermittent_edges :
    art18Intermittent.expected ⟨.established, .established⟩ = .established ∧
    art18Intermittent.expected ⟨.established, .negated⟩ = .negated ∧
    art18Intermittent.expected ⟨.negated, .established⟩ = .negated := by
  decide

/-! ## 三、第十八条第三款：尚未完全丧失辨认或者控制能力的责任与从宽 -/

@[legal_model] structure DiminishedFacts where
  mentalIllness : FactStatus
  /-- 尚未完全丧失辨认或者控制自己行为能力。 -/
  notFullyLostCapacity : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art18Diminished :
    LegalModel (DiminishedFacts → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 18 "3"
       "尚未完全丧失辨认或者控制自己行为能力的精神病人犯罪的，应当负刑事责任，但是可以从轻或者减轻处罚。"
     methods := [.literal]
     conclusion := "尚未完全丧失辨认或者控制自己行为能力的精神病人犯罪的，应当负刑事责任，并可以从轻或者减轻处罚；责任成立与从宽许可均以精神病人及尚未完全丧失辨认控制能力为前提。"
     scopeNote := "第一分量表示应当负刑事责任，第二、三分量分别表示可以从轻许可、可以减轻许可是否成立；不表示必须从宽，也不判断具体幅度。"
     externalFacts := ["是否属于精神病人，是否尚未完全丧失辨认或者控制自己行为能力。"] },
   fun f =>
     let base := f.mentalIllness.and f.notFullyLostCapacity
     (base, base, base)⟩

theorem art18_diminished_iff (f : DiminishedFacts) :
    ((art18Diminished.expected f).1 = .established ↔
      f.mentalIllness = .established ∧ f.notFullyLostCapacity = .established) ∧
    ((art18Diminished.expected f).2.1 = .established ↔
      f.mentalIllness = .established ∧ f.notFullyLostCapacity = .established) ∧
    ((art18Diminished.expected f).2.2 = .established ↔
      f.mentalIllness = .established ∧ f.notFullyLostCapacity = .established) := by
  unfold art18Diminished
  simp only [FactStatus.and_eq_established_iff]
  grind

/-! ## 四、第十八条第四款：醉酒人的责任 -/

@[legal_model] structure IntoxicationFacts where
  intoxicatedAtOffense : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art18Intoxicated :
    LegalModel (IntoxicationFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 18 "4"
       "醉酒的人犯罪，应当负刑事责任。"
     methods := [.literal]
     conclusion := "醉酒的人犯罪，应当负刑事责任；醉酒事实成立时，不因醉酒本身免除或减轻该款责任。"
     scopeNote := "只核第十八条第四款醉酒人的责任；醉酒程度、病理性醉酒与精神病态的关系、具体量刑影响由外部规范与事实核定。"
     externalFacts := ["犯罪时是否醉酒，以及犯罪事实是否成立。"] },
   fun f => f.intoxicatedAtOffense⟩

theorem art18_intoxicated_iff (f : IntoxicationFacts) :
    art18Intoxicated.expected f = .established ↔
      f.intoxicatedAtOffense = .established := by
  simp [art18Intoxicated]

theorem art18_intoxicated_edges :
    art18Intoxicated.expected ⟨.established⟩ = .established ∧
    art18Intoxicated.expected ⟨.undetermined⟩ = .undetermined ∧
    art18Intoxicated.expected ⟨.negated⟩ = .negated := by
  decide

/-! ## 五、第十九条：又聋又哑的人或者盲人的可以从宽 -/

@[legal_model] structure SensoryFacts where
  /-- 又聋又哑（同时符合聋与哑，而非仅聋或仅哑）。 -/
  deafMute : FactStatus
  /-- 盲人。 -/
  blind : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art19Eligible :
    LegalModel (SensoryFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 19 "1"
       "又聋又哑的人或者盲人犯罪，可以从轻、减轻或者免除处罚。"
     methods := [.literal]
     conclusion := "又聋又哑的人或者盲人犯罪的，属于第十九条规定的可以从宽主体；又聋又哑与盲人任一成立即属于该主体范围。"
     scopeNote := "“又聋又哑”按同时聋且哑的并列要件处理；仅聋、仅哑或视力障碍分级是否属于本条，由外部事实核对。"
     externalFacts := ["行为人是否又聋又哑，是否为盲人。"] },
   fun f => f.deafMute.or f.blind⟩

theorem art19_eligible_iff (f : SensoryFacts) :
    art19Eligible.expected f = .established ↔
      f.deafMute = .established ∨ f.blind = .established := by
  simp [art19Eligible, either_iff]

@[legal_model] def art19Leniency :
    LegalModel (SensoryFacts → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 19 "1"
       "又聋又哑的人或者盲人犯罪，可以从轻、减轻或者免除处罚。"
     methods := [.literal]
     conclusion := "又聋又哑的人或者盲人犯罪的，可以从轻、减轻或者免除处罚；三项均为裁量许可，而不是应当从宽。"
     scopeNote := "只核第十九条的从宽许可范围，不决定个案选择哪一项；其他法定、酌定情节不在本模型内。"
     externalFacts := ["是否又聋又哑或为盲人，以及个案从宽选择。"] },
   fun f =>
     let base := f.deafMute.or f.blind
     (base, base, base)⟩

theorem art19_leniency_iff (f : SensoryFacts) :
    ((art19Leniency.expected f).1 = .established ↔
      f.deafMute = .established ∨ f.blind = .established) ∧
    ((art19Leniency.expected f).2.1 = .established ↔
      f.deafMute = .established ∨ f.blind = .established) ∧
    ((art19Leniency.expected f).2.2 = .established ↔
      f.deafMute = .established ∨ f.blind = .established) := by
  unfold art19Leniency
  simp only [either_iff]
  grind

theorem art19_eligible_exact (f : SensoryFacts) :
    art19Eligible.expected f = f.deafMute.or f.blind := rfl

theorem art19_leniency_exact (f : SensoryFacts) :
    art19Leniency.expected f =
      (f.deafMute.or f.blind, f.deafMute.or f.blind, f.deafMute.or f.blind) := rfl

/-- 仅盲人资格待核而聋哑已否时，三项从宽许可均为未定。 -/
theorem art19_blind_undetermined_edges :
    let x := art19Leniency.expected ⟨.negated, .undetermined⟩
    art19Eligible.expected ⟨.negated, .undetermined⟩ = .undetermined ∧
    x.1 = .undetermined ∧ x.2.1 = .undetermined ∧ x.2.2 = .undetermined := by
  decide

theorem art19_edges :
    art19Eligible.expected ⟨.established, .negated⟩ = .established ∧
    art19Eligible.expected ⟨.negated, .established⟩ = .established ∧
    art19Eligible.expected ⟨.negated, .negated⟩ = .negated ∧
    (art19Leniency.expected ⟨.negated, .negated⟩).2.2 = .negated := by
  decide

-- 逐模型核对主法源条号与款号，防止条文错位。
example :
    [(art18NoLiability.reading.source.provision.article.base,
        art18NoLiability.reading.source.provision.paragraph),
      (art18Measures.reading.source.provision.article.base,
        art18Measures.reading.source.provision.paragraph),
      (art18Intermittent.reading.source.provision.article.base,
        art18Intermittent.reading.source.provision.paragraph),
      (art18Diminished.reading.source.provision.article.base,
        art18Diminished.reading.source.provision.paragraph),
      (art18Intoxicated.reading.source.provision.article.base,
        art18Intoxicated.reading.source.provision.paragraph),
      (art19Eligible.reading.source.provision.article.base,
        art19Eligible.reading.source.provision.paragraph),
      (art19Leniency.reading.source.provision.article.base,
        art19Leniency.reading.source.provision.paragraph)].map (fun p => (p.1, p.2)) =
      [(18, "1"), (18, "1"), (18, "2"), (18, "3"), (18, "4"), (19, "1"), (19, "1")] := rfl

end CnLaw.Semantics.CriminalCapacityLeniency
