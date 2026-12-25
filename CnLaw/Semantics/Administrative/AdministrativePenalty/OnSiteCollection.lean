import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《行政处罚法》第 71 条：当场收缴罚款的交款起算点

《中华人民共和国行政处罚法》（2021-07-15 施行，全国骨架 `cn_04_026`）第 71 条：

> 执法人员当场收缴的罚款，应当自收缴罚款之日起二日内，交至行政机关；在水上当场收缴的罚款，
> 应当自抵岸之日起二日内交至行政机关；行政机关应当在二日内将罚款缴付指定的银行。

第 51、53、67–70 条的当场处罚与当场收缴要件已由 `OnSiteFine.lean` 建模（金额以分计）。
本模块只补它未覆盖的交款环节，核对三点：

1. 陆上交款的截止日由收缴日决定，与抵岸无关；
2. 水上交款的截止日由抵岸日决定，抵岸日不早于收缴日时只会推后、不会提前；
3. 抵岸日未定时，水上交款的截止日不能仅由收缴日推出——这是本条的起算点依赖外部事实，不是算术缺口。

同款第三分句的「行政机关应当在二日内将罚款缴付指定的银行」未写明二日自何日起算，本模块以外部给定的起算日
`agencyStartDay` 表示，不推定其为执法人员交款的次日。

边界：不判断个案是否在水上收缴、抵岸日如何认定，也不评价该起算点是否为立法有意设计。
依《行政处罚法》第 85 条，本条的二日属于该条列举的「二日、三日、五日、七日」期间，按工作日计算、不含法定节假日（区别于第 67 条第 3 款十五日缴款期等未列入该列举的按日期间）；本模型整数日序号按统一工作日序理解，不换算具体公历节假日。
-/

namespace CnLaw.Semantics.AdministrativePenalty.OnSiteCollection

open CnLaw CnLaw.Interpretation

@[legal_source] def art71 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_026", "2021-07-15", ArticleId.ordinary 71, "1"⟩
  quotation := "执法人员当场收缴的罚款，应当自收缴罚款之日起二日内，交至行政机关；在水上当场收缴的罚款，应当自抵岸之日起二日内交至行政机关；行政机关应当在二日内将罚款缴付指定的银行。"

/-- 执法人员交至行政机关的截止日：陆上自收缴日起二日，水上自抵岸日起二日。 -/
@[legal_model] def officerRemitDeadline (onWater : Bool) (collectedDay landingDay : Nat) : Nat :=
  if onWater then landingDay + 2 else collectedDay + 2

@[legal_model] def officerRemitModel : LegalModel (Bool → Nat → Nat → Nat) :=
  ⟨{ source := art71
     methods := [.literal]
     conclusion := "执法人员当场收缴罚款后，陆上自收缴之日起二日内、水上自抵岸之日起二日内交至行政机关。"
     scopeNote := "只核对执法人员交至行政机关的二日起算点，不涵盖行政机关缴付银行的二日。"
     externalFacts := ["是否在水上收缴、收缴日、抵岸日。"] },
   officerRemitDeadline⟩

/-- 行政机关缴付银行的截止日：条文未写二日自何日起算，起算日由外部给定。 -/
@[legal_model] def agencyRemitDeadline (agencyStartDay : Nat) : Nat :=
  agencyStartDay + 2

@[legal_model] def agencyRemitModel : LegalModel (Nat → Nat) :=
  ⟨{ source := art71
     methods := [.literal]
     conclusion := "行政机关应当自本条未写明的起算日起二日内将罚款缴付指定银行。"
     scopeNote := "只核对二日长度；起算日由外部核定，本条未规定其为何日。"
     externalFacts := ["行政机关缴付银行二日的起算日。"] },
   agencyRemitDeadline⟩

/-! ## 一、精确两日等式与水上分支推后性质 -/

/-- 陆上交款截止日精确等于收缴日加 2 日，且独立于抵岸日。防误报；不作为缺陷入库；待法学复核。 -/
theorem officer_remit_land_eq (collectedDay landingDay : Nat) :
    officerRemitDeadline false collectedDay landingDay = collectedDay + 2 := rfl

/-- 水上交款截止日精确等于抵岸日加 2 日。防误报；不作为缺陷入库；待法学复核。 -/
theorem officer_remit_water_eq (collectedDay landingDay : Nat) :
    officerRemitDeadline true collectedDay landingDay = landingDay + 2 := rfl

/-- 行政机关缴付指定银行的截止日精确等于外部起算日加 2 日。防误报；不作为缺陷入库；待法学复核。 -/
theorem agency_remit_eq (agencyStartDay : Nat) :
    agencyRemitDeadline agencyStartDay = agencyStartDay + 2 := rfl

/-- 抵岸不早于收缴时，水上截止日不早于陆上截止日：水上分支只会推后、不会提前。
防误报；不作为缺陷入库；待法学复核。 -/
theorem water_never_shortens (collectedDay landingDay : Nat)
    (h : collectedDay ≤ landingDay) :
    officerRemitDeadline false collectedDay landingDay ≤
      officerRemitDeadline true collectedDay landingDay := by
  unfold officerRemitDeadline
  simp
  omega

/-- 抵岸晚于收缴时，水上截止日严格晚于陆上截止日。防误报；不作为缺陷入库；待法学复核。 -/
theorem water_strictly_later (collectedDay landingDay : Nat)
    (h : collectedDay < landingDay) :
    officerRemitDeadline false collectedDay landingDay <
      officerRemitDeadline true collectedDay landingDay := by
  unfold officerRemitDeadline
  simp
  omega

/-- 抵岸日未定时，水上交款截止日不能由收缴日推出：同一收缴日下，
抵岸日每相差一日，截止日就相差一日，故不存在与抵岸日无关的唯一定值。
防误报；不作为缺陷入库；待法学复核。 -/
theorem water_deadline_not_determined_by_collection (collectedDay bound : Nat) :
    ∃ landingDay landingDay', collectedDay ≤ landingDay ∧ collectedDay ≤ landingDay' ∧
      officerRemitDeadline true collectedDay landingDay ≠
        officerRemitDeadline true collectedDay landingDay' ∧
      officerRemitDeadline true collectedDay landingDay' > bound := by
  refine ⟨collectedDay, max collectedDay bound + 1, Nat.le_refl _,
    Nat.le_trans (Nat.le_max_left _ _) (Nat.le_succ _), ?_, ?_⟩
  · unfold officerRemitDeadline
    simp
    omega
  · unfold officerRemitDeadline
    simp
    omega

end CnLaw.Semantics.AdministrativePenalty.OnSiteCollection
