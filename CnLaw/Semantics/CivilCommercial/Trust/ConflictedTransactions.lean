import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 信托法第26至28条 • 自利行为的财产后果
《中华人民共和国信托法》2001-04-28通过，2001-10-01施行。
https://www.shanghai.gov.cn/nw4198/20200813/0001-4198_206.html
每次核对同一受托人的同一事项。分别判断所得归入、原状恢复和两项赔偿依据。
-/

namespace CnLaw.Semantics.Trust.ConflictedTransactions
open CnLaw CnLaw.Organization

/-- 原文中的禁止、义务与效果，按各自的触发条件分列。 -/
@[legal_model, legal_non_action] inductive Rule where
  | privateUse | allocation | conversion | restoration | conversionLoss
  | restrictedDeal | dealLoss
  deriving DecidableEq, Repr

@[legal_model] def privateUse : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_016", "2001-04-28"⟩ 26 "1"
    "受托人除依照本法规定取得报酬外，不得利用信托财产为自己谋取利益。").literalModel
    "除依法取得报酬外，受托人不得利用信托财产为自己谋利。" "只核同一笔利益的法定例外。" [.privateUse]

@[legal_model] def privateUseTerms : LegalModel.EnumerationMapping privateUse :=
  privateUse.mapSingleExplicit
    "受托人除依照本法规定取得报酬外，不得利用信托财产为自己谋取利益。" [.privateUse]

@[norm_projection] def privateUseProjection : LegalModel.EnumerationProjection privateUse :=
  privateUseTerms.statement .prohibition "受托人"
    (privateUseTerms.decodeExact "不得利用信托财产为自己谋取利益" privateUse.quotation)
    (exceptions := ["依照本法规定取得报酬"])

@[legal_model] def allocation : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_016", "2001-04-28"⟩ 26 "2"
    "受托人违反前款规定，利用信托财产为自己谋取利益的，所得利益归入信托财产。").literalModel
    "违反前款所得利益归入信托财产。" "逐项核对违法谋利所得。" [.allocation]

@[legal_model] def allocationTerms : LegalModel.EnumerationMapping allocation :=
  allocation.mapSingleExplicit
    "受托人违反前款规定，利用信托财产为自己谋取利益的，所得利益归入信托财产。" [.allocation]

@[norm_projection] def allocationProjection : LegalModel.EnumerationProjection allocation :=
  allocationTerms.statement .effect "受托人"
    (allocationTerms.decodeExact "所得利益归入信托财产" allocation.quotation)
    (prerequisites := ["违反前款规定，利用信托财产为自己谋取利益"])

@[legal_model] def conversion : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_016", "2001-04-28"⟩ 27 "1"
    "受托人不得将信托财产转为其固有财产。").literalModel
    "受托人不得把信托财产转为固有财产。" "区别于与固有财产交易。" [.conversion]

@[legal_model] def conversionTerms : LegalModel.EnumerationMapping conversion :=
  conversion.mapSingleExplicit
    "受托人不得将信托财产转为其固有财产。" [.conversion]

@[norm_projection] def conversionProjection : LegalModel.EnumerationProjection conversion :=
  conversionTerms.statement .prohibition "受托人"
    (conversionTerms.decodeExact "不得将信托财产转为其固有财产" conversion.quotation)

@[legal_model] def restoration : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_016", "2001-04-28"⟩ 27 "1"
    "受托人将信托财产转为其固有财产的，必须恢复该信托财产的原状；").literalModel
    "受托人转为固有财产后必须恢复原状。" "无需另证损失。" [.restoration]

@[legal_model] def restorationTerms : LegalModel.EnumerationMapping restoration :=
  restoration.mapSingleExplicit
    "受托人将信托财产转为其固有财产的，必须恢复该信托财产的原状；" [.restoration]

@[norm_projection] def restorationProjection : LegalModel.EnumerationProjection restoration :=
  restorationTerms.statement .duty "受托人"
    (restorationTerms.decodeExact "必须恢复该信托财产的原状" restoration.quotation)
    (prerequisites := ["将信托财产转为其固有财产"])

@[legal_model] def conversionLoss : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_016", "2001-04-28"⟩ 27 "1"
    "造成信托财产损失的，应当承担赔偿责任。").literalModel
    "转为固有财产造成信托财产损失时，受托人承担赔偿责任。" "承接同款转为固有财产的行为。" [.conversionLoss]

@[legal_model] def conversionLossTerms : LegalModel.EnumerationMapping conversionLoss :=
  conversionLoss.mapSingleExplicit
    "造成信托财产损失的，应当承担赔偿责任。" [.conversionLoss]

@[norm_projection] def conversionLossProjection : LegalModel.EnumerationProjection conversionLoss :=
  conversionLossTerms.statement .penalty "受托人"
    (conversionLossTerms.decodeExact "应当承担赔偿责任" conversionLoss.quotation)
    (prerequisites := ["造成信托财产损失"])

@[legal_model] def restrictedDeal : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_016", "2001-04-28"⟩ 28 "1"
    "受托人不得将其固有财产与信托财产进行交易或者将不同委托人的信托财产进行相互交易，但信托文件另有规定或者经委托人或者受益人同意，并以公平的市场价格进行交易的除外。").literalModel
    "固有财产与信托财产交易、不同委托人的信托财产相互交易均受禁止，法定例外除外。" "例外中公平市价的适用范围另行比较。" [.restrictedDeal]

@[legal_model] def restrictedDealTerms : LegalModel.EnumerationMapping restrictedDeal :=
  restrictedDeal.mapSingleExplicit
    "受托人不得将其固有财产与信托财产进行交易或者将不同委托人的信托财产进行相互交易，但信托文件另有规定或者经委托人或者受益人同意，并以公平的市场价格进行交易的除外。" [.restrictedDeal]

@[norm_projection] def restrictedDealProjection : LegalModel.EnumerationProjection restrictedDeal :=
  restrictedDealTerms.statement .prohibition "受托人"
    (restrictedDealTerms.decodeExact "不得将其固有财产与信托财产进行交易或者将不同委托人的信托财产进行相互交易" restrictedDeal.quotation)
    (exceptions := ["信托文件另有规定或者经委托人或者受益人同意，并以公平的市场价格进行交易的除外"])

@[legal_model] def dealLoss : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_016", "2001-04-28"⟩ 28 "2"
    "受托人违反前款规定，造成信托财产损失的，应当承担赔偿责任。").literalModel
    "违反前款造成信托财产损失时，受托人承担赔偿责任。" "只查违反前款造成的损失。" [.dealLoss]

@[legal_model] def dealLossTerms : LegalModel.EnumerationMapping dealLoss :=
  dealLoss.mapSingleExplicit
    "受托人违反前款规定，造成信托财产损失的，应当承担赔偿责任。" [.dealLoss]

@[norm_projection] def dealLossProjection : LegalModel.EnumerationProjection dealLoss :=
  dealLossTerms.statement .penalty "受托人"
    (dealLossTerms.decodeExact "应当承担赔偿责任" dealLoss.quotation)
    (prerequisites := ["违反前款规定，造成信托财产损失"])

/-- 第26条第1款。核查的是这一项谋利行为，其他已依法取得的报酬不影响本项。 -/
@[legal_model] def breach : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := privateUse.reading.source
     methods := [.literal]
     conclusion := "利用信托财产为自己谋利且不属法定报酬例外，即违反禁止。"
     scopeNote := "不要求已经取得利益。"
     externalFacts := ["自利目的及利用行为、该项是否属于依法取得报酬。"] },
   fun use fee => use.and fee.not⟩

@[legal_model] def toTrust : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := allocation.reading.source
     supporting := [⟨privateUse.reading.source, .relatedProvision, "违反前款须先排除同项报酬例外。"⟩]
     methods := [.literal, .systematic]
     conclusion := "每项因该违规行为取得的利益都归入信托财产。"
     scopeNote := "按单项所得判断归属，不以信托财产受损为条件。"
     externalFacts := ["谋利行为、法定例外及所查利益是否由此实际取得。"] },
   fun use fee gain => (breach.expected use fee).and gain⟩

theorem art26_gain (u f g : FactStatus) :
    (breach.expected u f = .established ↔ u = .established ∧ f = .negated) ∧
    (toTrust.expected u f g = .established ↔
      (u = .established ∧ f = .negated) ∧ g = .established) ∧
    (toTrust.expected u f g = .negated ↔
      (u = .negated ∨ f = .established) ∨ g = .negated) := by
  simp only [toTrust, breach, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

/-- 第27条。两种义务可以并存，各自核对，不表示双重填补。 -/
@[legal_model] structure ConversionDuties where
  restore : FactStatus
  compensate : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def convertedProperty : LegalModel (FactStatus → FactStatus → ConversionDuties) :=
  ⟨{ source := restoration.reading.source
     supporting := [⟨conversion.reading.source, .relatedProvision, "承接转为固有财产的禁令。"⟩,
       ⟨conversionLoss.reading.source, .relatedProvision, "同一行为造成损失另触发赔偿。"⟩]
     methods := [.literal, .systematic]
     conclusion := "转为固有财产须恢复原状，造成信托财产损失还须赔偿。"
     scopeNote := "不适用第28条的交易例外。"
     externalFacts := ["是否转为固有财产、该行为是否造成信托财产损失。"] },
   fun converted loss => ⟨converted, converted.and loss⟩⟩

theorem art27_cumulative (c l : FactStatus) :
    (convertedProperty.expected c l).restore = c ∧
    ((convertedProperty.expected c l).compensate = .established ↔
      c = .established ∧ l = .established) ∧
    ((convertedProperty.expected c l).compensate = .negated ↔
      c = .negated ∨ l = .negated) := by
  exact ⟨rfl, c.and_eq_established_iff l, c.and_eq_negated_iff l⟩

/-- 两类交易均针对该受托人。不同信托不直接推出委托人不同。 -/
@[legal_model] structure Deal where
  ownWithTrust : FactStatus
  differentSettlors : FactStatus
  instrument : FactStatus
  settlorConsent : FactStatus
  beneficiaryConsent : FactStatus
  fairMarketPrice : FactStatus

/-- 只标识句法范围，保留两种读法供复核。 -/
@[legal_model, legal_non_action] inductive PriceScope where
  | bothRoutes | consentOnly
  deriving DecidableEq, Repr

/-- 同一例外的两种修饰范围假设，原文没有分别列出两种规则。 -/
@[legal_model] def priceScopes : LegalModel (List PriceScope) :=
  restrictedDeal.reading.source.literalModel
    "比较公平市价条件同时修饰文件与同意、仅修饰同意这两种读法。"
    "两者共用第28条第1款的完整例外，均为待复核的解释假设。"
    [.bothRoutes, .consentOnly]

@[legal_model] def priceScopeTerms : LegalModel.EnumerationMapping priceScopes :=
  priceScopes.mapSingleExplicit
    "信托文件另有规定或者经委托人或者受益人同意，并以公平的市场价格进行交易的除外"
    [.bothRoutes, .consentOnly]

@[legal_model] def violation : LegalModel (PriceScope → Deal → FactStatus) :=
  ⟨{ source := restrictedDeal.reading.source
     methods := [.literal]
     conclusion := "命中任一交易类型且例外不成立才违反禁止。"
     scopeNote := "比较公平市价约束全部路径或只约束同意路径的读法，不选择裁判口径。"
     externalFacts := ["交易双方财产性质、委托人身份、文件另有规定、各方有效同意与公平市价。"] },
   fun scope x =>
     let consent := x.settlorConsent.or x.beneficiaryConsent
     let exception := match scope with
       | .bothRoutes => (x.instrument.or consent).and x.fairMarketPrice
       | .consentOnly => x.instrument.or (consent.and x.fairMarketPrice)
     (x.ownWithTrust.or x.differentSettlors).and exception.not⟩

@[legal_model] def damages : LegalModel (PriceScope → Deal → FactStatus → FactStatus) :=
  ⟨{ source := dealLoss.reading.source
     supporting := [⟨restrictedDeal.reading.source, .relatedProvision, "违反前款须按相应读法核对例外。"⟩]
     methods := [.literal, .systematic]
     conclusion := "违反交易禁止并由该交易造成信托财产损失，触发赔偿。"
     scopeNote := "损失须与该行为有因果联系，单凭价格不公平不推定有损失。"
     externalFacts := ["前款交易及例外各事实、该交易是否造成信托财产损失。"] },
   fun scope x loss => (violation.expected scope x).and loss⟩

theorem art28_both (x : Deal) :
    violation.expected .bothRoutes x = .established ↔
      (x.ownWithTrust = .established ∨ x.differentSettlors = .established) ∧
      ((x.instrument = .negated ∧ x.settlorConsent = .negated ∧
        x.beneficiaryConsent = .negated) ∨ x.fairMarketPrice = .negated) := by
  simp only [violation, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem art28_consent (x : Deal) :
    violation.expected .consentOnly x = .established ↔
      (x.ownWithTrust = .established ∨ x.differentSettlors = .established) ∧
      x.instrument = .negated ∧ ((x.settlorConsent = .negated ∧
        x.beneficiaryConsent = .negated) ∨ x.fairMarketPrice = .negated) := by
  simp only [violation, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 明确排除违规须排除两类交易，或确认相应读法下的例外。 -/
theorem art28_noViolation (s : PriceScope) (x : Deal) :
    violation.expected s x = .negated ↔
      (x.ownWithTrust = .negated ∧ x.differentSettlors = .negated) ∨
      (let consent := x.settlorConsent = .established ∨ x.beneficiaryConsent = .established
       match s with
       | .bothRoutes => (x.instrument = .established ∨ consent) ∧ x.fairMarketPrice = .established
       | .consentOnly => x.instrument = .established ∨ (consent ∧ x.fairMarketPrice = .established)) := by
  cases s <;> simp only [violation, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem art28_causation (s : PriceScope) (x : Deal) (l : FactStatus) :
    (damages.expected s x l = .established ↔
      violation.expected s x = .established ∧ l = .established) ∧
    (damages.expected s x l = .negated ↔
      violation.expected s x = .negated ∨ l = .negated) := by
  exact ⟨FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _⟩

/-- 两种读法得出一肯一否赔偿结论的精确条件。未定与确定之间的差别另核。 -/
theorem art28_opposite (x : Deal) (l : FactStatus) :
    (damages.expected .bothRoutes x l = .established ∧
      damages.expected .consentOnly x l = .negated) ↔
    (x.ownWithTrust = .established ∨ x.differentSettlors = .established) ∧
      x.instrument = .established ∧ x.fairMarketPrice = .negated ∧ l = .established := by
  simp only [damages, violation, ← FactStatus.or_eq_established_iff]
  generalize x.ownWithTrust.or x.differentSettlors = covered
  generalize x.settlorConsent.or x.beneficiaryConsent = consent
  generalize x.instrument = doc
  generalize x.fairMarketPrice = price
  cases covered <;> cases doc <;> cases price <;> cases consent <;> cases l <;> decide

/-- 只对同意路径要求市价，不能使原先不成立的赔偿依据转为成立。 -/
theorem art28_direction (x : Deal) (l : FactStatus)
    (h : damages.expected .consentOnly x l = .established) :
    damages.expected .bothRoutes x l = .established := by
  obtain ⟨v, loss⟩ := (art28_causation _ _ _).1.mp h
  obtain ⟨covered, noDoc, noConsent | price⟩ := (art28_consent x).mp v
  · exact (art28_causation _ _ _).1.mpr
      ⟨(art28_both x).mpr ⟨covered, .inl ⟨noDoc, noConsent⟩⟩, loss⟩
  · exact (art28_causation _ _ _).1.mpr
      ⟨(art28_both x).mpr ⟨covered, .inr price⟩, loss⟩

/-- 文件无特别规定时，两种读法都保留单方同意但公平市价待查的情形。 -/
theorem art28_pricePending (s : PriceScope) (other : FactStatus) :
    damages.expected s
      ⟨.negated, .established, .negated, other, .established, .undetermined⟩
      .established = .undetermined := by
  cases s <;> cases other <;> decide

/-- 有效同意和公平市价排除本条交易禁令，不消灭另经查实的私利归入依据。 -/
theorem art28_independentGain (s : PriceScope) (loss doc : FactStatus)
    (u f g : FactStatus) (hu : u = .established) (hf : f = .negated)
    (hg : g = .established) :
    damages.expected s ⟨.established, .negated, doc, .established, .negated, .established⟩
      loss = .negated ∧ toTrust.expected u f g = .established := by
  refine ⟨?_, (art26_gain u f g).2.1.mpr ⟨⟨hu, hf⟩, hg⟩⟩
  cases s <;> cases doc <;> cases loss <;> decide

example (u f : FactStatus) :
    breach.expected u f = .negated ↔ u = .negated ∨ f = .established := by
  simp only [breach, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

example : breach.expected .established .negated = .established ∧
    toTrust.expected .established .negated .negated = .negated ∧
    toTrust.expected .established .undetermined .established = .undetermined ∧
    toTrust.expected .established .established .established = .negated := by decide

example : convertedProperty.expected .established .negated = ⟨.established, .negated⟩ ∧
    convertedProperty.expected .established .established = ⟨.established, .established⟩ ∧
    convertedProperty.expected .established .undetermined = ⟨.established, .undetermined⟩ := by
  decide

example : let x : Deal := ⟨.established, .negated, .established, .negated, .negated, .negated⟩
          damages.expected .bothRoutes x .established = .established ∧
          damages.expected .consentOnly x .established = .negated ∧
          damages.expected .bothRoutes x .negated = .negated ∧
          damages.expected .bothRoutes x .undetermined = .undetermined := by decide

example : let x : Deal := ⟨.established, .negated, .established, .negated, .negated, .undetermined⟩
          damages.expected .bothRoutes x .established = .undetermined ∧
          damages.expected .consentOnly x .established = .negated := by decide

example (s : PriceScope) :
    violation.expected s ⟨.negated, .negated, .negated, .negated, .negated, .negated⟩ = .negated ∧
    violation.expected s ⟨.negated, .established, .negated, .negated, .negated, .established⟩ =
      .established ∧
    violation.expected s ⟨.negated, .established, .negated, .negated, .established, .established⟩ =
      .negated := by cases s <;> decide

end CnLaw.Semantics.Trust.ConflictedTransactions
