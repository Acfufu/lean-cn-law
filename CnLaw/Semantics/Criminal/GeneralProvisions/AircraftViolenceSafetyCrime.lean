import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》第一百二十三条：暴力危及飞行安全罪

现行《中华人民共和国刑法》（`cn_08_001`，2023-12-29 修正，2024-03-01 施行）分则第二章：
对飞行中的航空器上的人员使用暴力，危及飞行安全，尚未造成严重后果的，
处五年以下有期徒刑或者拘役；造成严重后果的，处五年以上有期徒刑。

本模块按「基础构成要件 → 两档法定刑 → 有期徒刑幅度」建模：
- 基础构成要件两件并存：对飞行中的航空器上的人员使用暴力、危及飞行安全；
- 两档法定刑：基础构成要件成立且尚未造成严重后果 → 五年以下有期徒刑或者拘役；
  基础构成要件成立且造成严重后果 → 五年以上有期徒刑；两档互斥；
- 有期徒刑月数：基本档 6 至 60 个月（第45条六个月下限、第99条“以下”包括本数），
  加重档 60 至 180 个月（第45条十五年上限、第99条“以上”包括本数）；拘役不在本模型。

本模块不认定立法缺陷。“飞行中”的界定、“暴力”与“危及飞行安全”的实质认定、
“尚未造成严重后果”与“造成严重后果”的界限、与其他罪名的竞合、自首立功、数罪并罚
与宣告刑裁量，均由外部事实或有权解释核定。
-/

namespace CnLaw.Semantics.CriminalAircraftViolenceSafety

open CnLaw CnLaw.Organization

/-! ## 一、第123条：暴力危及飞行安全罪的基础构成要件 -/

@[legal_model] structure ViolenceAgainstAircraftElementFacts where
  /-- 对飞行中的航空器上的人员使用暴力。 -/
  violenceAgainstAircraftPersonnel : FactStatus
  /-- 危及飞行安全。 -/
  endangersFlightSafety : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art123ViolenceAgainstAircraftElements :
    LegalModel (ViolenceAgainstAircraftElementFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 123 "1"
       "对飞行中的航空器上的人员使用暴力，危及飞行安全，尚未造成严重后果的，处五年以下有期徒刑或者拘役；造成严重后果的，处五年以上有期徒刑。"
     methods := [.literal]
     conclusion := "对飞行中的航空器上的人员使用暴力且危及飞行安全的，第123条暴力危及飞行安全罪的基础构成要件成立；两要件之一不成立的不成立。"
     scopeNote := "只核第123条两档法定刑共用的基础构成要件：对飞行中的航空器上的人员使用暴力、危及飞行安全二者并存时成立；是否造成严重后果在两档法定刑模型中分档处理；“飞行中”的界定、暴力的对象与程度、危及飞行安全的判断由外部事实或有权解释核定。"
     externalFacts := ["是否对飞行中的航空器上的人员使用暴力，是否危及飞行安全。"] },
   fun f => f.violenceAgainstAircraftPersonnel.and f.endangersFlightSafety⟩

theorem art123_violence_against_aircraft_elements_iff (f : ViolenceAgainstAircraftElementFacts) :
    art123ViolenceAgainstAircraftElements.expected f = .established ↔
      f.violenceAgainstAircraftPersonnel = .established ∧
        f.endangersFlightSafety = .established := by
  unfold art123ViolenceAgainstAircraftElements
  simp only [FactStatus.and_eq_established_iff]

theorem art123_violence_against_aircraft_elements_negated_iff
    (f : ViolenceAgainstAircraftElementFacts) :
    art123ViolenceAgainstAircraftElements.expected f = .negated ↔
      f.violenceAgainstAircraftPersonnel = .negated ∨
        f.endangersFlightSafety = .negated := by
  unfold art123ViolenceAgainstAircraftElements
  simp only [FactStatus.and_eq_negated_iff]

theorem art123_violence_against_aircraft_elements_edges :
    art123ViolenceAgainstAircraftElements.expected ⟨.established, .established⟩ = .established ∧
    art123ViolenceAgainstAircraftElements.expected ⟨.established, .negated⟩ = .negated ∧
    art123ViolenceAgainstAircraftElements.expected ⟨.negated, .established⟩ = .negated ∧
    art123ViolenceAgainstAircraftElements.expected ⟨.established, .undetermined⟩ = .undetermined ∧
    art123ViolenceAgainstAircraftElements.expected ⟨.undetermined, .established⟩ = .undetermined := by
  decide

/-! ## 二、第123条：两档法定刑的选择 -/

@[legal_model] structure AircraftViolencePenaltyFacts where
  /-- 第123条基础构成要件成立（对飞行中的航空器上的人员使用暴力且危及飞行安全）。 -/
  elementsEstablished : FactStatus
  /-- 第123条后段“造成严重后果”成立。 -/
  seriousConsequence : FactStatus
  deriving DecidableEq, Repr

/-- 第123条两档法定刑分量：第一分量为“五年以下有期徒刑或者拘役”基本档，
第二分量为“五年以上有期徒刑”加重档。 -/
@[legal_model] def art123PenaltyTiers :
    LegalModel (AircraftViolencePenaltyFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 123 "1"
       "对飞行中的航空器上的人员使用暴力，危及飞行安全，尚未造成严重后果的，处五年以下有期徒刑或者拘役；造成严重后果的，处五年以上有期徒刑。"
     methods := [.literal, .systematic]
     conclusion := "基础构成要件成立且尚未造成严重后果的，处五年以下有期徒刑或者拘役；基础构成要件成立且造成严重后果的，处五年以上有期徒刑。"
     scopeNote := "只核第123条文字规定的两档法定刑选择；“尚未造成严重后果”与“造成严重后果”的界限与宣告刑在档内裁量由外部核定。"
     externalFacts := ["暴力危及飞行安全罪的基础构成要件是否成立，是否造成严重后果。"] },
   fun f =>
     (f.elementsEstablished.and f.seriousConsequence.not,
      f.elementsEstablished.and f.seriousConsequence)⟩

theorem art123_penalty_tiers_iff (f : AircraftViolencePenaltyFacts) :
    ((art123PenaltyTiers.expected f).1 = .established ↔
      f.elementsEstablished = .established ∧ f.seriousConsequence = .negated) ∧
    ((art123PenaltyTiers.expected f).2 = .established ↔
      f.elementsEstablished = .established ∧ f.seriousConsequence = .established) := by
  unfold art123PenaltyTiers
  simp only [FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]
  grind

theorem art123_penalty_tiers_negated_iff (f : AircraftViolencePenaltyFacts) :
    ((art123PenaltyTiers.expected f).1 = .negated ↔
      f.elementsEstablished = .negated ∨ f.seriousConsequence = .established) ∧
    ((art123PenaltyTiers.expected f).2 = .negated ↔
      f.elementsEstablished = .negated ∨ f.seriousConsequence = .negated) := by
  unfold art123PenaltyTiers
  simp only [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]
  grind

theorem art123_penalty_tiers_exclusive (f : AircraftViolencePenaltyFacts) :
    ¬ ((art123PenaltyTiers.expected f).1 = .established ∧
        (art123PenaltyTiers.expected f).2 = .established) := by
  cases f with
  | mk e s => cases e <;> cases s <;> decide

theorem art123_penalty_tiers_edges :
    (art123PenaltyTiers.expected ⟨.established, .negated⟩).1 = .established ∧
    (art123PenaltyTiers.expected ⟨.established, .negated⟩).2 = .negated ∧
    (art123PenaltyTiers.expected ⟨.established, .established⟩).1 = .negated ∧
    (art123PenaltyTiers.expected ⟨.established, .established⟩).2 = .established ∧
    (art123PenaltyTiers.expected ⟨.negated, .established⟩).1 = .negated ∧
    (art123PenaltyTiers.expected ⟨.negated, .established⟩).2 = .negated ∧
    (art123PenaltyTiers.expected ⟨.established, .undetermined⟩).1 = .undetermined ∧
    (art123PenaltyTiers.expected ⟨.established, .undetermined⟩).2 = .undetermined := by
  decide

/-! ## 三、第123条有期徒刑幅度：基本档 6–60 月、加重档 60–180 月（第45条、第99条） -/

@[legal_model] structure AircraftViolenceFixedTermFacts where
  /-- 拟宣告的有期徒刑月数（1 年 = 12 个月）。 -/
  sentencedMonths : Nat
  deriving DecidableEq, Repr

@[legal_model] def art123BasicFixedTermBounds :
    LegalModel (AircraftViolenceFixedTermFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 123 "1"
       "处五年以下有期徒刑或者拘役"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
         "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。",
         .relatedProvision,
         "第45条设定有期徒刑六个月以上十五年以下的总则幅度，本档五年以下有期徒刑的下限为六个月（6个月）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
         "本法所称以上、以下、以内，包括本数。",
         .relatedProvision,
         "第99条明定“以下”包括本数，故五年以下以60个月为上界且包括60个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第123条基本档“五年以下有期徒刑”的宣告刑月数须在 6 至 60 个月之间（含本数）；“或者拘役”的拘役（1至6个月）不在本模型。"
     scopeNote := "只核第123条基本档有期徒刑的闭区间（第45条六个月下限、第99条以下包括本数）；拘役等主刑不在本模型。"
     assumptions := ["一年按12个月折算，有期徒刑以整月表示。"]
     externalFacts := ["法院拟宣告的有期徒刑月数。"] },
   fun f => FactStatus.ofBool (decide (6 ≤ f.sentencedMonths ∧ f.sentencedMonths ≤ 60))⟩

theorem art123_basic_fixed_term_bounds_iff (f : AircraftViolenceFixedTermFacts) :
    art123BasicFixedTermBounds.expected f = .established ↔
      6 ≤ f.sentencedMonths ∧ f.sentencedMonths ≤ 60 := by
  unfold art123BasicFixedTermBounds
  simp only [FactStatus.ofBool_eq_established_iff, decide_eq_true_eq]

theorem art123_basic_fixed_term_bounds_negated_iff (f : AircraftViolenceFixedTermFacts) :
    art123BasicFixedTermBounds.expected f = .negated ↔
      f.sentencedMonths < 6 ∨ 60 < f.sentencedMonths := by
  unfold art123BasicFixedTermBounds
  simp only [FactStatus.ofBool_eq_negated_iff, decide_eq_false_iff_not]
  omega

theorem art123_basic_fixed_term_bounds_edges :
    art123BasicFixedTermBounds.expected ⟨5⟩ = .negated ∧
    art123BasicFixedTermBounds.expected ⟨6⟩ = .established ∧
    art123BasicFixedTermBounds.expected ⟨60⟩ = .established ∧
    art123BasicFixedTermBounds.expected ⟨61⟩ = .negated := by
  decide

@[legal_model] def art123AggravatedFixedTermBounds :
    LegalModel (AircraftViolenceFixedTermFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 123 "1"
       "造成严重后果的，处五年以上有期徒刑"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
         "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。",
         .relatedProvision,
         "第45条设定有期徒刑六个月以上十五年以下的总则幅度，加重档“五年以上”的上限为十五年（180个月）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
         "本法所称以上、以下、以内，包括本数。",
         .relatedProvision,
         "第99条明定“以上”包括本数，故五年以上以60个月为下限并包括60个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第123条加重档“五年以上有期徒刑”的宣告刑月数须在 60 至 180 个月之间（第45条十五年上限、第99条“以上”包括本数）。"
     scopeNote := "只核第123条加重档有期徒刑的下限与第45条上限；减轻处罚、数罪并罚及其他总则量刑规则不在本模型。"
     assumptions := ["一年按12个月折算，有期徒刑以整月表示。"]
     externalFacts := ["法院拟宣告的有期徒刑月数。"] },
   fun f => FactStatus.ofBool (decide (60 ≤ f.sentencedMonths ∧ f.sentencedMonths ≤ 180))⟩

theorem art123_aggravated_fixed_term_bounds_iff (f : AircraftViolenceFixedTermFacts) :
    art123AggravatedFixedTermBounds.expected f = .established ↔
      60 ≤ f.sentencedMonths ∧ f.sentencedMonths ≤ 180 := by
  unfold art123AggravatedFixedTermBounds
  simp only [FactStatus.ofBool_eq_established_iff, decide_eq_true_eq]

theorem art123_aggravated_fixed_term_bounds_negated_iff (f : AircraftViolenceFixedTermFacts) :
    art123AggravatedFixedTermBounds.expected f = .negated ↔
      f.sentencedMonths < 60 ∨ 180 < f.sentencedMonths := by
  unfold art123AggravatedFixedTermBounds
  simp only [FactStatus.ofBool_eq_negated_iff, decide_eq_false_iff_not]
  omega

theorem art123_aggravated_fixed_term_bounds_edges :
    art123AggravatedFixedTermBounds.expected ⟨59⟩ = .negated ∧
    art123AggravatedFixedTermBounds.expected ⟨60⟩ = .established ∧
    art123AggravatedFixedTermBounds.expected ⟨180⟩ = .established ∧
    art123AggravatedFixedTermBounds.expected ⟨181⟩ = .negated := by
  decide

-- 逐模型核对主法源条号、款号，防止条文错位。
example :
    [(art123ViolenceAgainstAircraftElements.reading.source.provision.article.base,
        art123ViolenceAgainstAircraftElements.reading.source.provision.paragraph),
      (art123PenaltyTiers.reading.source.provision.article.base,
        art123PenaltyTiers.reading.source.provision.paragraph),
      (art123BasicFixedTermBounds.reading.source.provision.article.base,
        art123BasicFixedTermBounds.reading.source.provision.paragraph),
      (art123AggravatedFixedTermBounds.reading.source.provision.article.base,
        art123AggravatedFixedTermBounds.reading.source.provision.paragraph)].map
        (fun p => (p.1, p.2)) =
      [(123, "1"), (123, "1"), (123, "1"), (123, "1")] := rfl

end CnLaw.Semantics.CriminalAircraftViolenceSafety
