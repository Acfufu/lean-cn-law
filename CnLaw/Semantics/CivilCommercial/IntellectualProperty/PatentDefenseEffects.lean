import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.CivilCommercial.IntellectualProperty.PatentEnforcement
import CnLaw.Semantics.CivilCommercial.IntellectualProperty.PatentLawfulSource

/-!
# 同一被诉行为的两项专利抗辩
《中华人民共和国专利法》2020年10月17日修正，2021年6月1日起施行。
https://www.cnipa.gov.cn/art/2020/11/23/art_97_155167.html

逐个评价同一专利侵权纠纷中尚可能成立的完整事实组合。现有技术或设计的
证明须针对被控侵权人实际实施的方案。来源、认识及对价沿用 PatentLawfulSource
的口径（专利侵权解释（二）第25条）。这里只问这两条能否排除本次侵权赔偿。
-/
namespace CnLaw.Semantics.PatentDefenseEffects

open CnLaw CnLaw.Organization
open CnLaw.Semantics.PatentEnforcement CnLaw.Semantics.PatentLawfulSource

@[legal_source] def priorText : LawSource.SourceText where
  provision := ⟨.registered "cn_03_003", "2020-10-17", .ordinary 67, "1"⟩
  quotation := "在专利侵权纠纷中，被控侵权人有证据证明其实施的技术或者设计属于现有技术或者现有设计的，不构成侵犯专利权。"

@[legal_source] def sourceText : LawSource.SourceText where
  provision := ⟨.registered "cn_03_003", "2020-10-17", .ordinary 77, "1"⟩
  quotation := "为生产经营目的使用、许诺销售或者销售不知道是未经专利权人许可而制造并售出的专利侵权产品，能证明该产品合法来源的，不承担赔偿责任。"

@[legal_model, legal_non_action] inductive Effect where
  | noInfringement
  | damagesExemption
  deriving DecidableEq, Repr

@[legal_model] def priorEffects : LegalModel (List Effect) :=
  priorText.literalModel "专利侵权纠纷中，被控侵权人有证据证明其实施的是现有技术或现有设计时不构成侵权。"
    "仅限争议中的技术或设计。" [.noInfringement]

@[legal_model] def sourceEffects : LegalModel (List Effect) :=
  sourceText.literalModel "为生产经营目的使用、许诺销售或销售该侵权产品，实际不知且不应知并能证明合法来源时免赔。"
    "免赔本身不排除停止侵害请求。" [.damagesExemption]

/-- 每条只规定一项有条件的效果。按整句映射，投影分别核对抽取的效果、主体与前提。
第67条的纠纷场景限定本模块的适用域，不另造抽取字段。 -/
@[legal_model] def priorMap : LegalModel.EnumerationMapping priorEffects :=
  priorEffects.mapSingleExplicit
    "在专利侵权纠纷中，被控侵权人有证据证明其实施的技术或者设计属于现有技术或者现有设计的，不构成侵犯专利权"
    [.noInfringement]

@[legal_model] def sourceMap : LegalModel.EnumerationMapping sourceEffects :=
  sourceEffects.mapSingleExplicit
    "为生产经营目的使用、许诺销售或者销售不知道是未经专利权人许可而制造并售出的专利侵权产品，能证明该产品合法来源的，不承担赔偿责任"
    [.damagesExemption]

@[norm_projection] def priorProjection : LegalModel.EnumerationProjection priorEffects :=
  priorMap.statement .exemption "被控侵权人"
    (decode := priorMap.decodeExact "不构成侵犯专利权"
      "在专利侵权纠纷中，被控侵权人有证据证明其实施的技术或者设计属于现有技术或者现有设计的，不构成侵犯专利权")
    (prerequisites := ["有证据证明其实施的技术或者设计属于现有技术或者现有设计"])

@[norm_projection] def sourceProjection : LegalModel.EnumerationProjection sourceEffects :=
  sourceMap.statement .exemption
    "为生产经营目的使用、许诺销售或者销售不知道是未经专利权人许可而制造并售出的专利侵权产品的人"
    (decode := sourceMap.decodeExact "不承担赔偿责任"
      "为生产经营目的使用、许诺销售或者销售不知道是未经专利权人许可而制造并售出的专利侵权产品，能证明该产品合法来源的，不承担赔偿责任")
    (prerequisites := ["能证明该产品合法来源"])

-- 抽取层均属免责关系，但两条的效果不能互换。
example :
    priorProjection.decode "不构成侵犯专利权" = some [.noInfringement] ∧
    sourceProjection.decode "不承担赔偿责任" = some [.damagesExemption] ∧
    priorProjection.decode "不承担赔偿责任" = none ∧
    sourceProjection.decode "不构成侵犯专利权" = none := by decide +kernel

/-- 一个备选认定。产品侵权属性按未考虑第67条时的认定填写。
证据未决时分别保留可能的认定，不以 false 代替未知。 -/
@[legal_model] structure Scenario where
  accusedEvidence : Bool
  priorMatch : Bool
  act : Act
  product : Facts

/-- 先判断是否构成侵权。空表只表示两条均未提供抗辩效果。 -/
@[legal_model] def effects (s : Scenario) : List Effect :=
  if patentInfringementNotConstituted
      ⟨.ofBool s.accusedEvidence, .ofBool s.priorMatch⟩ = .established then
    priorEffects.expected
  else if exempt s.act s.product then sourceEffects.expected
  else []

/-- 至少保留一个可能世界。逐案排除赔偿允许各案理由不同。 -/
@[legal_model] def barsDamages (first : Scenario) (others : List Scenario) : FactStatus :=
  let casesLeft := first :: others
  if casesLeft.all (fun s => !(effects s).isEmpty) then .established
  else if casesLeft.any (fun s => !(effects s).isEmpty) then .undetermined
  else .negated

@[legal_model] def defenseRule : LegalModel (Scenario → List Effect) :=
  priorText.literalModel "不侵权时无需再以侵权产品合法来源免赔，其他情形独立审查第77条。"
    "不设抗辩提出顺序，不由抗辩失败反推侵权。"
    effects (methods := [.literal, .systematic])
    (supporting := [⟨sourceText, .relatedProvision, "第77条以专利侵权产品为前提。"⟩])

@[legal_model] def damagesRule : LegalModel (Scenario → List Scenario → FactStatus) :=
  sourceText.literalModel "每个备选认定均排除赔偿时才能确定排除，部分排除时待核。"
    "否定仅指两条均不足以排除赔偿。候选组合的完整性及证据采信由外部核定。"
    barsDamages (methods := [.literal, .systematic])
    (supporting := [⟨priorText, .relatedProvision, "同一行为不构成侵权也排除该项侵权赔偿。"⟩])

theorem effects_exact (s : Scenario) :
    effects s =
      if s.accusedEvidence ∧ s.priorMatch then [.noInfringement]
      else if (s.act = .use ∨ s.act = .offerForSale ∨ s.act = .sell) ∧
        s.product.commercialPurpose ∧ s.product.infringingProduct ∧
        s.product.actuallyKnew = false ∧ s.product.shouldHaveKnown = false ∧
        s.product.ordinaryAcquisition ∧ s.product.sourceShown then [.damagesExemption]
      else [] := by
  simp only [effects, infringement_not_constituted_iff, exempt_iff]
  cases s.accusedEvidence <;> cases s.priorMatch <;>
    simp [FactStatus.ofBool] <;> rfl

theorem damages_exact (first : Scenario) (others : List Scenario) :
    let covered := fun s : Scenario => decide (
      (s.accusedEvidence ∧ s.priorMatch) ∨
      ((s.act = .use ∨ s.act = .offerForSale ∨ s.act = .sell) ∧
        s.product.commercialPurpose ∧ s.product.infringingProduct ∧
        s.product.actuallyKnew = false ∧ s.product.shouldHaveKnown = false ∧
        s.product.ordinaryAcquisition ∧ s.product.sourceShown))
    barsDamages first others =
      if (first :: others).all covered then .established
      else if (first :: others).any covered then .undetermined
      else .negated := by
  intro covered
  have point : (fun s : Scenario => !(effects s).isEmpty) = covered := by
    funext s
    apply Bool.eq_iff_iff.mpr
    dsimp only [covered]
    rw [effects_exact, decide_eq_true_eq]
    split
    · rename_i h
      simp [h]
    · rename_i h
      split <;> rename_i k <;> simp [h, k]
  unfold barsDamages
  rw [point]

/-- 分别靠现有技术与来源排除赔偿，增加应知的销售方案才使结论待核。 -/
example :
    let sale : Scenario := ⟨false, false, .sell, ⟨true, true, false, false, true, true, false⟩⟩
    let prior := { sale with
      accusedEvidence := true
      priorMatch := true
      product := { sale.product with sourceShown := false } }
    let warned := { sale with product := { sale.product with shouldHaveKnown := true } }
    effects prior = [.noInfringement] ∧ effects sale = [.damagesExemption] ∧
    barsDamages prior [sale] = .established ∧
    barsDamages prior [sale, warned] = .undetermined ∧
    barsDamages warned [] = .negated := by decide

example :
    let useCase : Scenario := ⟨true, true, .use, ⟨true, true, false, false, true, true, true⟩⟩
    effects useCase = [.noInfringement] ∧
    effects { useCase with priorMatch := false } = [.damagesExemption] ∧
    effects { useCase with accusedEvidence := false, act := .importProduct } = [] := by decide

end CnLaw.Semantics.PatentDefenseEffects
