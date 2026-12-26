import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《涉外民事关系法律适用法》第二章 民事主体（第 11 至 18 条）

版本：2010-10-28 通过，2011-04-01 施行（`corpus/foreign_related_civil_law.md`，法律标识
`cn_03_022`）。本模块覆盖第 11 至 18 条。

## 建模口径

- 第 11、13、15 条：自然人民事权利能力、宣告失踪或宣告死亡、人格权内容，直接适用
  经常居所地法律；经常居所地是外部核定的连结点，本模块只表达「取该连结点之法」。
- 第 12 条：以经常居所地法为原则；依经常居所地法无行为能力而依行为地法有行为能力，
  且不涉及婚姻家庭、继承时，改适用行为地法。婚姻家庭、继承除外由外部定性。
- 第 14 条：法人及其分支机构的能力、组织机构、股东权利义务等适用登记地法；主营业地
  与登记地不一致时，可以适用主营业地法。法人的经常居所地为其主营业地。
- 第 16 条：代理行为适用代理行为地法，被代理人与代理人的民事关系适用代理关系
  发生地法；委托代理可由当事人协议选择准据法。
- 第 17、18 条：信托与仲裁协议均先依当事人协议选择；没有选择时，法律并列给出两个
  候选（信托财产所在地或信托关系发生地；仲裁机构所在地或仲裁地），本模块以候选
  集合表达，不臆造顺位。
- 第 19、20 条已由 `CnLaw.Semantics.Procedural.ForeignRelated.Succession` 覆盖，本模块不重复。

零 `sorry`、`admit`、`native_decide`、自定义 `axiom`；公理仅
`{propext, Classical.choice, Quot.sound}`。
-/

namespace CnLaw.Semantics.Procedural.ForeignRelated.PersonalStatus

open CnLaw
open CnLaw.LawSource
open CnLaw.LegalModel

variable {Law : Type}

/-! ## 法源 -/

@[legal_source] def statuteText : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 11, "0"⟩
  quotation := "自然人的民事权利能力，适用经常居所地法律。"

@[legal_source] def art12 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 12, "0"⟩
  quotation := "自然人的民事行为能力，适用经常居所地法律。\n自然人从事民事活动，依照经常居所地法律为无民事行为能力，依照行为地法律为有民事行为能力的，适用行为地法律，但涉及婚姻家庭、继承的除外。"

@[legal_source] def art13 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 13, "0"⟩
  quotation := "宣告失踪或者宣告死亡，适用自然人经常居所地法律。"

@[legal_source] def art14 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 14, "0"⟩
  quotation := "法人及其分支机构的民事权利能力、民事行为能力、组织机构、股东权利义务等事项，适用登记地法律。\n法人的主营业地与登记地不一致的，可以适用主营业地法律。法人的经常居所地，为其主营业地。"

@[legal_source] def art15 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 15, "0"⟩
  quotation := "人格权的内容，适用权利人经常居所地法律。"

@[legal_source] def art16 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 16, "0"⟩
  quotation := "代理适用代理行为地法律，但被代理人与代理人的民事关系，适用代理关系发生地法律。\n当事人可以协议选择委托代理适用的法律。"

@[legal_source] def art17 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 17, "0"⟩
  quotation := "当事人可以协议选择信托适用的法律。当事人没有选择的，适用信托财产所在地法律或者信托关系发生地法律。"

@[legal_source] def art18 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 18, "0"⟩
  quotation := "当事人可以协议选择仲裁协议适用的法律。当事人没有选择的，适用仲裁机构所在地法律或者仲裁地法律。"

/-! ## 通用工具 -/

/-- 依序取第一个已核定的候选法域。 -/
@[legal_auxiliary "候选法域优先级工具，本身不作法律判断"]
def firstSome (a b : Option Law) : Option Law :=
  match a with
  | some l => some l
  | none => b

/-! ## 第 11 条：自然人的民事权利能力 -/

/-- 第 11 条：自然人的民事权利能力适用经常居所地法律。 -/
@[legal_model] def rightCapacityLaw (habitualResidence : Option Law) : Option Law :=
  habitualResidence

theorem rightCapacityLaw_eq (h : Option Law) : rightCapacityLaw h = h := rfl

theorem rightCapacityLaw_some_iff (h : Option Law) (l : Law) :
    rightCapacityLaw h = some l ↔ h = some l := Iff.rfl

theorem rightCapacityLaw_none_iff (h : Option Law) :
    rightCapacityLaw h = none ↔ h = none := Iff.rfl

/-! ## 第 12 条：自然人的民事行为能力 -/

/-- 第 12 条：原则上适用经常居所地法；经常居所地法为无能力而行为地法为有能力，
且不涉及婚姻家庭、继承的，适用行为地法。 -/
@[legal_model] def capacityLaw (habitualResidence actPlace : Option Law)
    (capableAtResidence capableAtActPlace inFamilyOrSuccession : Bool) : Option Law :=
  if (!capableAtResidence && capableAtActPlace && !inFamilyOrSuccession) then
    actPlace
  else
    habitualResidence

/-- 依经常居所地法无能力、依行为地法有能力且非婚姻家庭继承事项时切换行为地法。 -/
theorem capacityLaw_switch (h a : Option Law) :
    capacityLaw h a false true false = a := by simp [capacityLaw]

/-- 依经常居所地法有能力时，行为地法的能力不影响准据法。 -/
theorem capacityLaw_homeCapable (h a : Option Law) (able family : Bool) :
    capacityLaw h a true able family = h := by simp [capacityLaw]

/-- 依行为地法无能力时不触发第 12 条第 2 款的切换。 -/
theorem capacityLaw_actIncapable (h a : Option Law) (home family : Bool) :
    capacityLaw h a home false family = h := by simp [capacityLaw]

/-- 涉及婚姻家庭、继承的，排除行为地法的例外适用。 -/
theorem capacityLaw_familyExcluded (h a : Option Law) (home able : Bool) :
    capacityLaw h a home able true = h := by simp [capacityLaw]

theorem capacityLaw_iff (h a : Option Law) (home able family : Bool) (l : Law) :
    capacityLaw h a home able family = some l ↔
      ((!home && able && !family) = true ∧ a = some l) ∨
        ((!home && able && !family) = false ∧ h = some l) := by
  by_cases hc : (!home && able && !family) = true <;>
    simp [capacityLaw, hc]

/-! ## 第 13 条：宣告失踪、宣告死亡 -/

/-- 第 13 条：宣告失踪或者宣告死亡适用自然人经常居所地法律。 -/
@[legal_model] def declarationLaw (habitualResidence : Option Law) : Option Law :=
  habitualResidence

theorem declarationLaw_eq (h : Option Law) : declarationLaw h = h := rfl

theorem declarationLaw_some_iff (h : Option Law) (l : Law) :
    declarationLaw h = some l ↔ h = some l := Iff.rfl

theorem declarationLaw_none_iff (h : Option Law) :
    declarationLaw h = none ↔ h = none := Iff.rfl

/-! ## 第 14 条：法人的能力、组织机构与股东权利义务 -/

/-- 第 14 条：法人及其分支机构的事项适用登记地法；主营业地与登记地不一致时，
可以适用主营业地法。 -/
@[legal_model] def legalPersonLaw (registered principalPlace : Option Law)
    (principalDiffers choosePrincipal : Bool) : Option Law :=
  if principalDiffers && choosePrincipal then principalPlace else registered

/-- 主营业地与登记地不一致且选择适用主营业地法时，以主营业地法为准。 -/
theorem legalPersonLaw_choice (r p : Option Law) :
    legalPersonLaw r p true true = p := by simp [legalPersonLaw]

/-- 主营业地与登记地一致时，仍适用登记地法。 -/
theorem legalPersonLaw_sameRegistered (r p : Option Law) (c : Bool) :
    legalPersonLaw r p false c = r := by simp [legalPersonLaw]

/-- 主营业地与登记地不一致但未选择适用主营业地法时，适用登记地法。 -/
theorem legalPersonLaw_noChoice (r p : Option Law) :
    legalPersonLaw r p true false = r := by simp [legalPersonLaw]

theorem legalPersonLaw_iff (r p : Option Law) (d c : Bool) (l : Law) :
    legalPersonLaw r p d c = some l ↔
      ((d && c) = true ∧ p = some l) ∨ ((d && c) = false ∧ r = some l) := by
  by_cases h : (d && c) = true <;> simp [legalPersonLaw, h]

/-- 第 14 条第 2 款：法人的经常居所地为其主营业地。 -/
@[legal_model] def legalPersonHabitual (principalPlace : Option Law) : Option Law :=
  principalPlace

theorem legalPersonHabitual_eq (p : Option Law) : legalPersonHabitual p = p := rfl

theorem legalPersonHabitual_some_iff (p : Option Law) (l : Law) :
    legalPersonHabitual p = some l ↔ p = some l := Iff.rfl

theorem legalPersonHabitual_none_iff (p : Option Law) :
    legalPersonHabitual p = none ↔ p = none := Iff.rfl

/-! ## 第 15 条：人格权的内容 -/

/-- 第 15 条：人格权的内容适用权利人经常居所地法律。 -/
@[legal_model] def personalityContentLaw (holderResidence : Option Law) : Option Law :=
  holderResidence

theorem personalityContentLaw_eq (h : Option Law) : personalityContentLaw h = h := rfl

theorem personalityContentLaw_some_iff (h : Option Law) (l : Law) :
    personalityContentLaw h = some l ↔ h = some l := Iff.rfl

theorem personalityContentLaw_none_iff (h : Option Law) :
    personalityContentLaw h = none ↔ h = none := Iff.rfl

/-! ## 第 16 条：代理 -/

/-- 第 16 条：代理适用代理行为地法；被代理人与代理人的民事关系适用代理关系发生地法。 -/
@[legal_model] def agencyLaw (actPlace relationOccurrence : Option Law)
    (internalRelationship : Bool) : Option Law :=
  if internalRelationship then relationOccurrence else actPlace

theorem agencyLaw_internal (a r : Option Law) : agencyLaw a r true = r := by simp [agencyLaw]

theorem agencyLaw_external (a r : Option Law) : agencyLaw a r false = a := by simp [agencyLaw]

theorem agencyLaw_iff (a r : Option Law) (b : Bool) (l : Law) :
    agencyLaw a r b = some l ↔ (b = true ∧ r = some l) ∨ (b = false ∧ a = some l) := by
  by_cases h : b = true <;> simp [agencyLaw, h]

/-- 第 16 条第 2 款：委托代理的准据法可以由当事人协议选择。 -/
@[legal_model] def entrustedAgencyLaw (chosen statutory : Option Law) : Option Law :=
  firstSome chosen statutory

theorem entrustedAgencyLaw_choice (l : Law) (statutory : Option Law) :
    entrustedAgencyLaw (some l) statutory = some l := rfl

theorem entrustedAgencyLaw_noChoice (statutory : Option Law) :
    entrustedAgencyLaw none statutory = statutory := rfl

theorem entrustedAgencyLaw_some_iff (chosen statutory : Option Law) (l : Law) :
    entrustedAgencyLaw chosen statutory = some l ↔
      chosen = some l ∨ (chosen = none ∧ statutory = some l) := by
  cases chosen <;> simp [entrustedAgencyLaw, firstSome]

/-! ## 第 17 条：信托 -/

/-- 第 17 条：信托准据法由当事人协议选择；未选择时，财产所在地法与关系发生地法并列候选。 -/
@[legal_model] def trustCandidates (chosen : Option Law)
    (propertySitus relationOccurrence : Law) : List Law :=
  match chosen with
  | some l => [l]
  | none => [propertySitus, relationOccurrence]

theorem trustCandidates_chosen_eq (l a b : Law) :
    trustCandidates (some l) a b = [l] := rfl

theorem trustCandidates_none_eq (a b : Law) :
    trustCandidates none a b = [a, b] := rfl

theorem trustCandidates_chosen_mem_iff (l a b x : Law) :
    x ∈ trustCandidates (some l) a b ↔ x = l := by simp [trustCandidates]

theorem trustCandidates_none_mem_iff (a b x : Law) :
    x ∈ trustCandidates none a b ↔ x = a ∨ x = b := by simp [trustCandidates]

theorem trustCandidates_chosen_length (l a b : Law) :
    (trustCandidates (some l) a b).length = 1 := rfl

theorem trustCandidates_none_length (a b : Law) :
    (trustCandidates none a b).length = 2 := rfl

/-! ## 第 18 条：仲裁协议 -/

/-- 第 18 条：仲裁协议准据法由当事人协议选择；未选择时，仲裁机构所在地法与仲裁地法并列候选。 -/
@[legal_model] def arbitrationCandidates (chosen : Option Law)
    (institutionSeat arbitrationSeat : Law) : List Law :=
  match chosen with
  | some l => [l]
  | none => [institutionSeat, arbitrationSeat]

theorem arbitrationCandidates_chosen_eq (l a b : Law) :
    arbitrationCandidates (some l) a b = [l] := rfl

theorem arbitrationCandidates_none_eq (a b : Law) :
    arbitrationCandidates none a b = [a, b] := rfl

theorem arbitrationCandidates_chosen_mem_iff (l a b x : Law) :
    x ∈ arbitrationCandidates (some l) a b ↔ x = l := by simp [arbitrationCandidates]

theorem arbitrationCandidates_none_mem_iff (a b x : Law) :
    x ∈ arbitrationCandidates none a b ↔ x = a ∨ x = b := by simp [arbitrationCandidates]

theorem arbitrationCandidates_chosen_length (l a b : Law) :
    (arbitrationCandidates (some l) a b).length = 1 := rfl

theorem arbitrationCandidates_none_length (a b : Law) :
    (arbitrationCandidates none a b).length = 2 := rfl

/-! ## 模块判断统一登记与完整模型 -/

/-- 本模块全部实质判断的统一登记。 -/
@[legal_model] def moduleJudgments {Law : Type} :=
  (@rightCapacityLaw Law, @capacityLaw Law, @declarationLaw Law, @legalPersonLaw Law,
   @legalPersonHabitual Law, @personalityContentLaw Law, @agencyLaw Law,
   @entrustedAgencyLaw Law, @trustCandidates Law, @arbitrationCandidates Law)

/-- 完整法律模型：模型值即 `moduleJudgments` 登记的判断元组，法源、解释方法与外部事实分层登记。 -/
@[legal_model] def statuteModel :=
  LegalModel.mk
    { source := statuteText, methods := [.literal, .systematic]
      conclusion := "民事主体：自然人的权利能力、行为能力、宣告失踪与死亡、人格权内容以经常居所地法为原则，第 12 条在特定能力差异下切换行为地法；法人事项以登记地法为原则并可择主营业地法，其经常居所地为主营业地；代理依行为地与关系发生地法，委托代理可协议选择；信托与仲裁协议先依协议选择，未选择时并列两个候选法域。"
      scopeNote := "只建模第二章属人连结点与选择结构；连结点均为外部核定的法域输入，不判断个案识别，也不将并列候选强行排序。"
      supporting :=
        [⟨art12, .relatedProvision, "第 12 条承接第 11 条的自然人属人连结点，并规定能力差异的例外。"⟩,
         ⟨art13, .relatedProvision, "第 13 条以自然人经常居所地法为连结点。"⟩,
         ⟨art14, .relatedProvision, "第 14 条规定法人的登记地、主营业地连结点。"⟩,
         ⟨art15, .relatedProvision, "第 15 条规定人格权内容的权利人经常居所地连结点。"⟩,
         ⟨art16, .relatedProvision, "第 16 条规定代理行为地、代理关系发生地及协议选择。"⟩,
         ⟨art17, .relatedProvision, "第 17 条规定信托的协议选择与并列候选连结点。"⟩,
         ⟨art18, .relatedProvision, "第 18 条规定仲裁协议的协议选择与并列候选连结点。"⟩]
      assumptions :=
        ["经常居所地、登记地、主营业地、行为地、信托财产所在地、仲裁机构所在地与仲裁地均为外部核定的法域。",
         "第 12 条的能力判断与婚姻家庭、继承定性由外部提供；第 14 条是否选择主营业地法由外部提供。",
         "第 17、18 条未选择时的两个连结点仅为并列候选，不设优先顺位。"]
      externalFacts :=
        ["自然人经常居所地", "经常居所地法下的行为能力", "行为地法下的行为能力", "是否涉及婚姻家庭或继承",
         "法人登记地", "法人主营业地", "是否选择适用主营业地法", "权利人经常居所地", "代理行为地",
         "代理关系发生地", "是否为被代理人与代理人的内部关系", "委托代理的协议选择", "信托的协议选择",
         "信托财产所在地", "信托关系发生地", "仲裁协议的协议选择", "仲裁机构所在地", "仲裁地"] }
    (@moduleJudgments String)

end CnLaw.Semantics.Procedural.ForeignRelated.PersonalStatus
