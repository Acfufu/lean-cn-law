import CnLaw.Semantics.CivilCommercial.IntellectualProperty.CopyrightOwnership
import CnLaw.Semantics.CivilCommercial.IntellectualProperty.NeighbouringRights

/-!
《中华人民共和国著作权法》2020年第三次修正，2021-06-01施行。
https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html
同一作品按行为分开核验。第24条核免许可且免付酬的完整合规路径。
第49条只核已认定技术措施上的故意避开禁令。第50条可避开仍有独立限制。
-/
namespace CnLaw.Semantics.CopyrightAccess
open CnLaw CnLaw.Organization CnLaw.Semantics.CopyrightOwnership
open CnLaw.Semantics.NeighbouringRights

@[legal_model] def collectionCopy :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 24 "1.8"
        "（八）图书馆、档案馆、纪念馆、博物馆、美术馆、文化馆等为陈列或者保存版本的需要，复制本馆收藏的作品；"
     supporting := [⟨compliantUse.reading.source, .relatedProvision, "另核第一款共同条件。"⟩]
     methods := [.literal]
     conclusion := "所列等机构复制本馆收藏的作品，陈列需要或保存版本需要有其一即可。"
     scopeNote := "只判断第八项，不扩及向读者传播或避开技术措施。"
     externalFacts := ["机构是否属本项开放列举范围、本馆收藏、复制行为、陈列需要、保存版本需要。"] },
   fun institution held copying display preserve =>
     ((institution.and held).and copying).and (display.or preserve)⟩

theorem collection_compliant_iff (s h c d v a t n i : FactStatus) :
    compliantUse.expected (collectionCopy.expected s h c d v) a t n i = .established ↔
      s = .established ∧ h = .established ∧ c = .established ∧
      (d = .established ∨ v = .established) ∧ a = .established ∧ t = .established ∧
      n = .established ∧ i = .established := by
  simp [compliantUse, collectionCopy, FactStatus.all_eq_established_iff,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff, and_assoc]

theorem collection_route_iff (s h c d v : FactStatus) :
    collectionCopy.expected s h c d v = .established ↔
      s = .established ∧ h = .established ∧ c = .established ∧
      (d = .established ∨ v = .established) := by
  simp only [collectionCopy, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    and_assoc]

theorem collection_excluded_iff (s h c d v : FactStatus) :
    collectionCopy.expected s h c d v = .negated ↔
      s = .negated ∨ h = .negated ∨ c = .negated ∨ (d = .negated ∧ v = .negated) := by
  simp only [collectionCopy, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, or_assoc]

theorem collection_pending_iff (s h c d v : FactStatus) :
    collectionCopy.expected s h c d v = .undetermined ↔
      ¬ (s = .established ∧ h = .established ∧ c = .established ∧
        (d = .established ∨ v = .established)) ∧
      ¬ (s = .negated ∨ h = .negated ∨ c = .negated ∨ (d = .negated ∧ v = .negated)) :=
  FactStatus.eq_undetermined_iff_of_established_negated
    (collection_route_iff s h c d v) (collection_excluded_iff s h c d v)

/-- 只查馆藏复制，未另行向阅读障碍者提供。发表与正常获取均不改变此结论。 -/
theorem preservation_with_bar (p normal : FactStatus) :
    let x : BypassFacts := ⟨p, normal, .negated, .negated, .negated, .established,
      .negated, .negated, .negated, .negated⟩
    compliantUse.expected (collectionCopy.expected .established .established .established
      .negated .established) .established .established .established .established = .established ∧
    intentionalBypassBar.expected x .negated .established .negated = .established := by
  cases p <;> cases normal <;> decide

/-- 固定为无障碍提供，其他四项均排除。共用发表、受众和方式事实。 -/
theorem accessible_crossing (p audience format normal nonprofit a t n i : FactStatus) :
    let x : BypassFacts := ⟨p, normal, .negated, .negated, .negated, nonprofit,
      audience.and format, .negated, .negated, .negated⟩
    (compliantUse.expected (accessible.expected p audience format) a t n i = .established ∧
      bypassGrounds.expected x = .established) ↔
      p = .established ∧ audience = .established ∧ format = .established ∧
      a = .established ∧ t = .established ∧ n = .established ∧ i = .established ∧
      normal = .negated ∧ nonprofit = .established := by
  simp only [accessible_iff, five_bypass_grounds, FactStatus.and_eq_established_iff]
  have hn : (FactStatus.negated = .established) ↔ False := by decide
  simp only [hn, false_and, false_or, or_false]
  constructor
  · rintro ⟨⟨hp, hb, hf, ha, ht, hn', hi⟩, ⟨_, hm⟩, he, _⟩
    exact ⟨hp, hb, hf, ha, ht, hn', hi, hm, he⟩
  · rintro ⟨hp, hb, hf, ha, ht, hn', hi, hm, he⟩
    exact ⟨⟨hp, hb, hf, ha, ht, hn', hi⟩, ⟨hp, hm⟩, he, hb, hf⟩

/-- 发表、受众、方式及共同条件均满足时，正常获取与非营利证据逐态决定禁令。 -/
theorem accessible_bar_status (normal nonprofit : FactStatus) :
    let x : BypassFacts := ⟨.established, normal, .negated, .negated, .negated, nonprofit,
      .established, .negated, .negated, .negated⟩
    compliantUse.expected (accessible.expected x.published .established .established)
      .established .established .established .established = .established ∧
    intentionalBypassBar.expected x .negated .established .negated =
      normal.or nonprofit.not := by
  cases normal <;> cases nonprofit <;> decide

theorem bypass_without_credit (t n i : FactStatus) :
    let x : BypassFacts := ⟨.established, .negated, .negated, .negated, .negated, .established,
      .established, .negated, .negated, .negated⟩
    bypassGrounds.expected x = .established ∧
    compliantUse.expected (accessible.expected x.published .established .established)
      .negated t n i = .negated := by
  cases t <;> cases n <;> cases i <;> decide

-- 保持作品名称及两项限制为变量，核对否定的是作者标示。
example (title normal interests : FactStatus) :
    compliantUse.expected (accessible.expected .established .established .established)
      .negated title normal interests = .negated :=
  (bypass_without_credit title normal interests).2

-- 固定其余要件成立，完整路径随作者标示在成立、待核、排除之间变化。
example (credit : FactStatus) :
    compliantUse.expected (accessible.expected .established .established .established)
      credit .established .established .established = credit := by
  cases credit <;> decide

-- 陈列需要已证，保存需要未核。换为非本馆收藏即排除，陈列也未核则待定。
example :
    collectionCopy.expected .established .established .established .established .undetermined =
      .established ∧
    collectionCopy.expected .established .negated .established .established .undetermined =
      .negated ∧
    collectionCopy.expected .established .established .established .undetermined .undetermined =
      .undetermined := by decide

-- 非营利无障碍提供只改变正常获取证据，比较禁令三态。
example :
    let bar := fun normal =>
      intentionalBypassBar.expected
        ⟨.established, normal, .negated, .negated, .negated, .established,
          .established, .negated, .negated, .negated⟩ .negated .established .negated
    bar .negated = .negated ∧ bar .undetermined = .undetermined ∧
      bar .established = .established := by decide

end CnLaw.Semantics.CopyrightAccess
