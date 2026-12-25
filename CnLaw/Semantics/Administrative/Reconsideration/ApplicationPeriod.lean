import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《行政复议法》第 20、21 条：申请期限的三层结构与两个上限的交互

《中华人民共和国行政复议法》（2023-09-01 修订，2024-01-01 施行），全国骨架 `cn_04_036`。

- 第 20 条第 1 款：自知道或者应当知道行政行为之日起**六十日**内提出申请；法律规定超过六十日的除外。
- 第 20 条第 2 款：因不可抗力或者其他正当理由耽误的，申请期限自障碍消除之日起继续计算。
- 第 20 条第 3 款：行政机关**未告知**申请复议的权利、复议机关和申请期限的，申请期限自知道或者应当知道这些事项之日起计算，
  但**自知道或者应当知道行政行为内容之日起最长不得超过一年**。
- 第 21 条：因不动产提出的申请自行政行为**作出之日**起超过二十年，其他申请自作出之日起超过五年的，不予受理。

本模块核验三层期限的结构与两个上限的交互：

1. 一般期限自「知道行为之日」起算，第 21 条的绝对上限自「作出之日」起算，两个起算点不同；
2. 未告知救济权利时，第 20 条第 3 款把起算点后移到「知道权利之日」，但用一年封顶，且该一年同样自「知道行为内容之日」起算；
3. 三层叠加后，实际可申请的最后一日取三者的最早值；任一层先到即关闭。

边界：不判断个案是否确知、告知是否实际作出、障碍是否成立，也不判断「法律规定超过六十日」的特别期限。
日期以同一时基的整数日序号表示，不换算日历，不使用工作日规则。
-/

namespace CnLaw.Semantics.ReconsiderationApplicationPeriod

open CnLaw

@[legal_source] def art20p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_036", "2024-01-01", ArticleId.ordinary 20, "1"⟩
  quotation := "公民、法人或者其他组织认为行政行为侵犯其合法权益的，可以自知道或者应当知道该行政行为之日起六十日内提出行政复议申请；但是法律规定的申请期限超过六十日的除外。"

@[legal_source] def art20p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_036", "2024-01-01", ArticleId.ordinary 20, "3"⟩
  quotation := "行政机关作出行政行为时，未告知公民、法人或者其他组织申请行政复议的权利、行政复议机关和申请期限的，申请期限自公民、法人或者其他组织知道或者应当知道申请行政复议的权利、行政复议机关和申请期限之日起计算，但是自知道或者应当知道行政行为内容之日起最长不得超过一年。"

@[legal_source] def art21 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_036", "2024-01-01", ArticleId.ordinary 21, "1"⟩
  quotation := "因不动产提出的行政复议申请自行政行为作出之日起超过二十年，其他行政复议申请自行政行为作出之日起超过五年的，行政复议机关不予受理。"

/-! ## 一、一般期限与绝对上限的起算点 -/

/-- 一般期限：自知道行为之日起六十日。 -/
@[legal_model] def ordinaryDeadline (knowDay : Nat) : Nat :=
  knowDay + 60

@[legal_model] def art20p1Model : LegalModel (Nat → Nat) :=
  ⟨{ source := art20p1
     methods := [.literal]
     conclusion := "一般申请期限自知道或者应当知道行为之日起六十日。"
     scopeNote := "只核对起算点与六十日，不涵盖法律另有更长期限的除外规定，也不涵盖障碍顺延。"
     externalFacts := ["知道或者应当知道行政行为的日期。"] },
   ordinaryDeadline⟩

/-- 第 20 条第 1 款一般期限的全称精确刻画：任意知情日下均等于 `knowDay + 60`。
防误报；不作为缺陷入库；待法学复核。 -/
theorem ordinaryDeadline_eq (knowDay : Nat) :
    ordinaryDeadline knowDay = knowDay + 60 := rfl

/-- 第 21 条的绝对上限：自作出之日起，不动产二十年，其他五年。 -/
@[legal_model] def absoluteDeadline (realEstate : Bool) (madeDay : Nat) : Nat := -- time-period-approx-ok: 只比较起算点与取小关系，年按 365 日折算；日历末日由 CnLaw.Kernel.TimePeriod 另行处理
  madeDay + if realEstate then 20 * 365 else 5 * 365

@[legal_model] def art21Model : LegalModel (Bool → Nat → Nat) :=
  ⟨{ source := art21
     methods := [.literal]
     conclusion := "绝对上限自作出之日起算，不动产二十年，其他五年。"
     scopeNote := "只核对起算点与年数，不判断案件是否涉及不动产。"
     externalFacts := ["行政行为作出之日、是否因不动产提出。"] },
   absoluteDeadline⟩

/-- 第 21 条绝对上限的全称精确刻画：不动产为作出之日起二十年（`20 * 365` 日），其他为五年（`5 * 365` 日）。
防误报；不作为缺陷入库；待法学复核。 -/
theorem absoluteDeadline_eq (realEstate : Bool) (madeDay : Nat) :
    absoluteDeadline realEstate madeDay =
      madeDay + if realEstate then 20 * 365 else 5 * 365 := rfl

/-- 一般期限起算点后移：知道行为之日晚于作出之日时，一般期限严格后移。
防误报；不作为缺陷入库；待法学复核。 -/
theorem starts_differ (madeDay offset : Nat) (h : 0 < offset) :
    ordinaryDeadline (madeDay + offset) > ordinaryDeadline madeDay := by
  unfold ordinaryDeadline
  omega

/-! ## 二、未告知时的起算点与一年封顶 -/

/-- 未告知时：起算点后移至知道权利之日，但不超过知道行为内容之日起一年。 -/
@[legal_model] def undisclosedDeadline (knowContentDay knowRightDay : Nat) : Nat := -- time-period-approx-ok: 同上，一年按 365 日折算，只核验一年封顶与六十日的先后
  min (knowRightDay + 60) (knowContentDay + 365)

@[legal_model] def art20p3Model : LegalModel (Nat → Nat → Nat) :=
  ⟨{ source := art20p3
     methods := [.literal]
     conclusion := "未告知时申请期限自知道权利之日起算，但以知道行为内容之日起一年为上限。"
     scopeNote := "只核对起算点与一年封顶，不判断告知是否实际作出、当事人是否确知。"
     externalFacts := ["知道行为内容的日期与知道复议权利、机关、期限的日期。"] },
   undisclosedDeadline⟩

/-- 一年封顶确实可能先到：知道权利之日距知道内容之日超过 305 日时，封顶早于六十日届满。
防误报；不作为缺陷入库；待法学复核。 -/
theorem cap_binds (knowContentDay knowRightDay : Nat)
    (h : knowContentDay + 365 < knowRightDay + 60) :
    undisclosedDeadline knowContentDay knowRightDay = knowContentDay + 365 := by
  unfold undisclosedDeadline
  exact Nat.min_eq_right (Nat.le_of_lt h)

/-- 知道权利之日不晚于 305 日时，六十日期限先到。防误报；不作为缺陷入库；待法学复核。 -/
theorem sixty_binds (knowContentDay knowRightDay : Nat)
    (h : knowRightDay + 60 ≤ knowContentDay + 365) :
    undisclosedDeadline knowContentDay knowRightDay = knowRightDay + 60 := by
  unfold undisclosedDeadline
  exact Nat.min_eq_left h

/-- 边界算例：知道内容后第 305 日知道权利，两者同日届满；第 306 日则封顶先到。
防误报；不作为缺陷入库；待法学复核。 -/
theorem cap_boundary_witness :
    undisclosedDeadline 0 305 = 365 ∧ undisclosedDeadline 0 306 = 365 := by
  decide

/-- 未告知时，可申请的最后一日不会晚于知道内容之日起一年。防误报；不作为缺陷入库；待法学复核。 -/
theorem undisclosed_never_beyond_one_year (knowContentDay knowRightDay : Nat) :
    undisclosedDeadline knowContentDay knowRightDay ≤ knowContentDay + 365 := by
  unfold undisclosedDeadline
  exact Nat.min_le_right _ _

/-- 起算点对照：知道内容之日与知道权利之日同步后移 `offset > 0` 日时，
一般期限与未告知期限均严格后移，而第 21 条绝对上限仅由作出之日决定、保持不变。
防误报；不作为缺陷入库；待法学复核。 -/
theorem start_points_contrast (k r m offset : Nat) (re : Bool) (h : 0 < offset) :
    ordinaryDeadline (k + offset) > ordinaryDeadline k ∧
    undisclosedDeadline (k + offset) (r + offset) > undisclosedDeadline k r ∧
    absoluteDeadline re m = m + (if re then 20 * 365 else 5 * 365) := by
  unfold ordinaryDeadline undisclosedDeadline absoluteDeadline
  refine ⟨by omega, ?_, rfl⟩
  omega

/-! ## 三、三层叠加取最早 -/

/-- 实际最后一日：一般期限、未告知封顶与绝对上限三者取最小。 -/
@[legal_model] def lastDay (knowContentDay knowRightDay madeDay : Nat) (realEstate disclosed : Bool) : Nat :=
  let ordinary := ordinaryDeadline knowContentDay
  let undisclosed := if disclosed then ordinary else undisclosedDeadline knowContentDay knowRightDay
  min undisclosed (absoluteDeadline realEstate madeDay)

@[legal_model] def lastDayModel : LegalModel (Nat → Nat → Nat → Bool → Bool → Nat) :=
  ⟨{ source := art20p3
     methods := [.literal, .systematic]
     supporting := [⟨art20p1, .relatedProvision, "一般期限自知道行为之日起六十日。"⟩,
       ⟨art21, .relatedProvision, "绝对上限自作出之日起二十年或五年。"⟩]
     conclusion := "三层期限同时适用，实际最后一日取三者中最早者。"
     scopeNote := "只核对三层期限的取小关系，不判断各层的适用事实。"
     externalFacts := ["知道行为内容之日、知道复议权利之日、作出之日、是否不动产、是否已告知。"] },
   lastDay⟩

/-- 三层叠加的全称精确刻画：已告知取一般期限与绝对上限的较小者，未告知取未告知期限与绝对上限的较小者。
防误报；不作为缺陷入库；待法学复核。 -/
theorem lastDay_eq (k r m : Nat) (re d : Bool) :
    lastDay k r m re d =
      min (if d then ordinaryDeadline k else undisclosedDeadline k r)
        (absoluteDeadline re m) := rfl

/-- 已告知时，第 20 条第 3 款的一年封顶不适用。防误报；不作为缺陷入库；待法学复核。 -/
theorem disclosed_ignores_cap (k r m : Nat) (re : Bool) :
    lastDay k r m re true = min (ordinaryDeadline k) (absoluteDeadline re m) := by
  unfold lastDay
  rfl

/-- 绝对上限可能先到：作出之日极早而知道之日极晚时，第 21 条关闭申请。
防误报；不作为缺陷入库；待法学复核。 -/
theorem absolute_can_bind (k r m : Nat) (h : absoluteDeadline false m < undisclosedDeadline k r) :
    lastDay k r m false false = absoluteDeadline false m := by
  unfold lastDay
  simp only
  exact Nat.min_eq_right (Nat.le_of_lt h)

/-- 最后一日永不超过第 21 条的绝对上限。防误报；不作为缺陷入库；待法学复核。 -/
theorem last_day_le_absolute (k r m : Nat) (re d : Bool) :
    lastDay k r m re d ≤ absoluteDeadline re m := by
  dsimp only [lastDay]
  exact Nat.min_le_right _ _

/-- 已告知时，最后一日不超过六十日期限。防误报；不作为缺陷入库；待法学复核。 -/
theorem disclosed_last_day_le_sixty (k r m : Nat) (re : Bool) :
    lastDay k r m re true ≤ ordinaryDeadline k := by
  rw [disclosed_ignores_cap]
  exact Nat.min_le_left _ _

/-- 未告知时，最后一日不超过「知道权利之日起六十日」与「知道内容之日起一年」的较小者。
防误报；不作为缺陷入库；待法学复核。 -/
theorem undisclosed_last_day_le_cap (k r m : Nat) (re : Bool) :
    lastDay k r m re false ≤ undisclosedDeadline k r := by
  dsimp only [lastDay]
  exact Nat.min_le_left _ _

/-- 三层全部适用时的算例：知道内容第 0 日、知道权利第 100 日、作出第 0 日、非不动产、未告知，
最后一日为 160（六十日期限先到，一年封顶未触及）。防误报；不作为缺陷入库；待法学复核。 -/
theorem layered_witness :
    lastDay 0 100 0 false false = 160 ∧
    ordinaryDeadline 0 = 60 ∧
    undisclosedDeadline 0 100 = 160 := by
  decide

end CnLaw.Semantics.ReconsiderationApplicationPeriod
