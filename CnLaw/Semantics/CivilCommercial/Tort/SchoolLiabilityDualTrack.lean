import Init
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# CnLaw.Semantics.SchoolLiabilityDualTrack — 《民法典》第 1199–1201 条教育机构双轨归责、第三人侵权补充责任与追偿权语义建模与守恒证明

版本与口径：本模块依据《民法典》（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行）侵权责任编
第三章第一千一百九十九条、第一千二百条、第一千二百零一条（语料 `corpus/civil_code_tort.md`
第 115–119 行），对无民事行为能力人与限制民事行为能力人在教育机构学习、生活期间受到人身损害的
双轨归责规则，以及机构以外第三人侵权时的直接责任、相应补充责任与追偿权进行 Lean 4 正面核验。
语料汉字条号在本模块注释中以阿拉伯数字第 1199 条、第 1200 条、第 1201 条简称指代。

计量口径：统一以分（fen）为货币计量单位（1 元 = 100 分）；总人身损害数额与教育机构相应补充责任限额
均以 `Option Nat` 承载（`none` 表示尚未核定具体数额，不静默归零）。

1. **无民事行为能力人与限制民事行为能力人双轨归责**（第 1199 条、第 1200 条）：
   第 1199 条规定：“无民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间受到人身损害的，
   幼儿园、学校或者其他教育机构应当承担侵权责任；但是，能够证明尽到教育、管理职责的，不承担侵权责任。”
   第 1200 条规定：“限制民事行为能力人在学校或者其他教育机构学习、生活期间受到人身损害，
   学校或者其他教育机构未尽到教育、管理职责的，应当承担侵权责任。”
   经证明，无民事行为能力人适用过错推定，仅在能够证明尽到职责时不担责，未尽职责或举证真伪不明均承担直接侵权责任
   （`art1199_no_capacity_proved_fulfilled_exempt`、`art1199_no_capacity_unproved_liable`、
   `art1199_no_capacity_breached_liable`）；限制民事行为能力人适用过错责任，仅在未尽职责时担责，
   举证真伪不明时不担责（`art1200_limited_capacity_breached_liable`、`art1200_limited_capacity_unproved_exempt`）；
   在职责履行状态真伪不明的同一事实前提下，两类行为能力人得出截然相反的归责结论
   （`art1199_art1200_unproved_dual_track_divergence`）。非学习、生活期间不适用本组条文
   （`art1199_art1200_outside_period_not_governed`）。

2. **机构以外第三人侵权、相应补充责任与追偿权**（第 1201 条）：
   “无民事行为能力人或者限制民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间，
   受到幼儿园、学校或者其他教育机构以外的第三人人身损害的，由第三人承担侵权责任；
   幼儿园、学校或者其他教育机构未尽到管理职责的，承担相应的补充责任。
   幼儿园、学校或者其他教育机构承担补充责任后，可以向第三人追偿。”
   经证明，无论受害人属无民事行为能力人抑或限制民事行为能力人，第三人恒承担直接侵权责任
   （`art1201_third_party_always_direct_liable`）；教育机构承担相应补充责任当且仅当未尽到管理职责
   （`art1201_school_supplementary_iff_breach`）；教育机构承担补充责任后方享有向第三人追偿的权利
   （`art1201_recourse_iff_paid_supplementary`）。

3. **赔付顺位守恒与 `Option Nat` 未核定分支**（第 1201 条）：
   在核定总人身损害数额与教育机构相应补充责任限额的前提下，第三人有效赔付额、教育机构实际补充赔付额
   与受害人未获赔余额三项之和恒等于核定总损害数额（`art1201_payment_waterfall_conserved`）；
   教育机构补充赔付额既不超过第三人赔付后的未获赔差额，也不超过其相应补充责任限额
   （`art1201_supplementary_bounded_by_gap_and_cap`）；追偿上限恒等于其实际承担的补充赔付额
   （`art1201_recourse_equals_supplementary_paid`）；总损害或补充责任限额任一未核定（`none`）时，
   计算结果保持 `none` 而不静默归零（`art1201_unspecified_total_or_cap_none`）。

4. **具体算例**（第 1199–1201 条）：
   以 100,000 元（10,000,000 分）人身损害为例，在举证真伪不明情形下，无民事行为能力人由教育机构承担直接侵权责任，
   限制民事行为能力人则不成立机构直接责任（`art1199_art1200_dual_track_concrete`）；
   在机构以外第三人致损 100,000 元且第三人仅赔付 40,000 元（4,000,000 分）、教育机构相应补充责任限额为
   30,000 元（3,000,000 分）时，未尽管理职责的教育机构补充赔付 30,000 元并享有 30,000 元追偿权，
   已尽管理职责的教育机构不承担补充责任且无追偿权，未核定数额（`none`）时保持 `none`
   （`art1201_third_party_supplementary_recourse_concrete`）。

建模边界：本模块不建模“学习、生活期间”的具体时空边界、是否“尽到教育、管理职责”的个案事实认定、
“相应补充责任”的具体比例裁量以及人身损害各项赔偿费用的核算标准——上述裁量事实由审理者认定。
与既有 `LiabilityBoundaries.lean`（第 1176 条自甘风险、第 1198 条安全保障义务、第 1217 条好意同乘）、
`MultipleTortfeasors.lean`（第 1168、1170–1172 条多数人侵权）及 `PersonalInjuryDamages.lean`
条文不重叠、分工互补。
-/

namespace CnLaw.Semantics.SchoolLiabilityDualTrack

/-! ## 一、学生行为能力类别与职责履行举证状态（第 1199–1200 条） -/

/-- 学生民事行为能力类别：第 1199 条“无民事行为能力人”与第 1200 条“限制民事行为能力人”。 -/
@[legal_model, legal_non_action]
inductive StudentCapacity where
  | noCapacity
  | limitedCapacity
  deriving Repr, DecidableEq

/-- 教育机构履行教育、管理职责的证明状态：已证明尽责、已证明未尽责、举证真伪不明。 -/
@[legal_auxiliary "教育管理职责举证证明状态载体，非条文明列实体类别"]
inductive DutyProofState where
  | provedFulfilled
  | provedBreached
  | unproved
  deriving Repr, DecidableEq

/-- 人身损害来源：机构内部一般人身损害（适用第 1199、1200 条）或机构以外第三人侵权（适用第 1201 条）。 -/
@[legal_auxiliary "人身损害来源分支开关，用于衔接第1199—1201条"]
inductive HarmSource where
  | internal
  | thirdParty
  deriving Repr, DecidableEq

/-- 教育机构责任形态。 -/
@[legal_auxiliary "教育机构归责评估输出状态，非条文明列封闭枚举"]
inductive SchoolLiabilityOutcome where
  | outsideScope
  | directLiability
  | supplementaryLiability
  | exempt
  deriving Repr, DecidableEq

/-- 教育机构侵权案件输入。 -/
@[legal_model]
structure SchoolInjuryCase where
  capacity : StudentCapacity
  duringStudyOrLiving : Bool
  harmSource : HarmSource
  dutyProof : DutyProofState
  deriving Repr, DecidableEq

/-- 《民法典》第 1199–1201 条：判定教育机构的责任形态。
非学习、生活期间返回 `outsideScope`；机构内部损害按第 1199 条过错推定与第 1200 条过错责任分轨判定；
机构以外第三人侵权按第 1201 条以“未尽到管理职责”（`provedBreached`）作为承担相应补充责任的前提。 -/
@[legal_model]
def evaluateSchoolLiability (c : SchoolInjuryCase) : SchoolLiabilityOutcome :=
  if !c.duringStudyOrLiving then
    .outsideScope
  else
    match c.harmSource with
    | .internal =>
        match c.capacity, c.dutyProof with
        | .noCapacity, .provedFulfilled => .exempt
        | .noCapacity, .provedBreached => .directLiability
        | .noCapacity, .unproved => .directLiability
        | .limitedCapacity, .provedBreached => .directLiability
        | .limitedCapacity, .provedFulfilled => .exempt
        | .limitedCapacity, .unproved => .exempt
    | .thirdParty =>
        match c.dutyProof with
        | .provedBreached => .supplementaryLiability
        | .provedFulfilled => .exempt
        | .unproved => .exempt

/-- 第 1201 条：在学习、生活期间受到机构以外第三人人身损害时，“由第三人承担侵权责任”。 -/
@[legal_model]
def thirdPartyDirectLiable (c : SchoolInjuryCase) : Bool :=
  c.duringStudyOrLiving && (c.harmSource == .thirdParty)

/-- 第 1199 条：“但是，能够证明尽到教育、管理职责的，不承担侵权责任。” -/
theorem art1199_no_capacity_proved_fulfilled_exempt :
    evaluateSchoolLiability
      { capacity := .noCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .provedFulfilled
      } = .exempt := by
  rfl

/-- 第 1199 条过错推定：无民事行为能力人受损害且教育机构未能证明尽到职责（真伪不明）时，承担直接侵权责任。 -/
theorem art1199_no_capacity_unproved_liable :
    evaluateSchoolLiability
      { capacity := .noCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .unproved
      } = .directLiability := by
  rfl

/-- 第 1199 条：无民事行为能力人受损害且证明教育机构未尽到教育、管理职责时，承担直接侵权责任。 -/
theorem art1199_no_capacity_breached_liable :
    evaluateSchoolLiability
      { capacity := .noCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .provedBreached
      } = .directLiability := by
  rfl

/-- 第 1200 条：“限制民事行为能力人在学校或者其他教育机构学习、生活期间受到人身损害，
学校或者其他教育机构未尽到教育、管理职责的，应当承担侵权责任。” -/
theorem art1200_limited_capacity_breached_liable :
    evaluateSchoolLiability
      { capacity := .limitedCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .provedBreached
      } = .directLiability := by
  rfl

/-- 第 1200 条过错责任：限制民事行为能力人受损害但未能证明教育机构未尽到职责（真伪不明）时，不承担侵权责任。 -/
theorem art1200_limited_capacity_unproved_exempt :
    evaluateSchoolLiability
      { capacity := .limitedCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .unproved
      } = .exempt := by
  rfl

/-- 第 1199 条与第 1200 条双轨分歧定理：在职责履行状态真伪不明的同一事实下，
无民事行为能力人适用过错推定致机构承担直接侵权责任，限制民事行为能力人适用过错责任致机构不承担侵权责任。 -/
theorem art1199_art1200_unproved_dual_track_divergence :
    evaluateSchoolLiability
      { capacity := .noCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .unproved
      } ≠
    evaluateSchoolLiability
      { capacity := .limitedCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .unproved
      } := by
  decide

/-- 第 1199–1201 条时空要件：非在教育机构学习、生活期间受到人身损害的，不适用本组条文。 -/
theorem art1199_art1200_outside_period_not_governed
    (cap : StudentCapacity) (src : HarmSource) (dp : DutyProofState) :
    evaluateSchoolLiability
      { capacity := cap
      , duringStudyOrLiving := false
      , harmSource := src
      , dutyProof := dp
      } = .outsideScope := by
  rfl

/-! ## 二、第三人侵权、相应补充责任与追偿权（第 1201 条） -/

/-- 第 1201 条：学习、生活期间受到机构以外第三人人身损害的，无论受害人行为能力类别与机构履职状态，
第三人恒承担直接侵权责任。 -/
theorem art1201_third_party_always_direct_liable
    (cap : StudentCapacity) (dp : DutyProofState) :
    thirdPartyDirectLiable
      { capacity := cap
      , duringStudyOrLiving := true
      , harmSource := .thirdParty
      , dutyProof := dp
      } = true := by
  rfl

/-- 第 1201 条：“幼儿园、学校或者其他教育机构未尽到管理职责的，承担相应的补充责任。”
在学习、生活期间第三人侵权情形下，教育机构承担相应补充责任当且仅当未尽到管理职责。 -/
theorem art1201_school_supplementary_iff_breach
    (cap : StudentCapacity) (dp : DutyProofState) :
    evaluateSchoolLiability
      { capacity := cap
      , duringStudyOrLiving := true
      , harmSource := .thirdParty
      , dutyProof := dp
      } = .supplementaryLiability ↔ dp = .provedBreached := by
  cases dp <;> simp [evaluateSchoolLiability]

/-! ## 三、第三人侵权赔付顺位守恒与追偿数额（`Option Nat`，单位：分） -/

/-- 第 1201 条第三人侵权赔付核算输入（单位：分）。
`totalDamageFen` 为核定总人身损害数额，`schoolSupplementaryCapFen` 为教育机构相应补充责任限额，
两者任一未核定时为 `none`，不静默归零。 -/
@[legal_model]
structure ThirdPartySettlement where
  injuryCase : SchoolInjuryCase
  totalDamageFen : Option Nat
  thirdPartyPaidFen : Nat
  schoolSupplementaryCapFen : Option Nat
  deriving Repr, DecidableEq

/-- 第三人在核定总损害范围内的有效赔付额（不超过核定总损害数额）。 -/
@[legal_model]
def effectiveThirdPartyPaidFen (total thirdPartyPaid : Nat) : Nat :=
  Nat.min total thirdPartyPaid

/-- 教育机构在核定总损害与补充责任限额下的应承担补充赔付额（单位：分）。 -/
@[legal_model]
def computeSchoolSupplementaryFen (s : ThirdPartySettlement) : Option Nat :=
  match s.totalDamageFen, s.schoolSupplementaryCapFen with
  | none, _ => none
  | _, none => none
  | some total, some cap =>
      if evaluateSchoolLiability s.injuryCase == .supplementaryLiability then
        let gap := total - effectiveThirdPartyPaidFen total s.thirdPartyPaidFen
        some (Nat.min gap cap)
      else
        some 0

/-- 受害人在第三人有效赔付及教育机构补充赔付后的未获赔余额（单位：分）。 -/
@[legal_model]
def computeRemainingLossFen (s : ThirdPartySettlement) : Option Nat :=
  match s.totalDamageFen, computeSchoolSupplementaryFen s with
  | some total, some supp =>
      some (total - effectiveThirdPartyPaidFen total s.thirdPartyPaidFen - supp)
  | _, _ => none

/-- 第 1201 条：“幼儿园、学校或者其他教育机构承担补充责任后，可以向第三人追偿。”
教育机构实际承担补充赔付额大于 0 时享有追偿权，否则不享有追偿权。 -/
@[legal_model]
def canSchoolRecourseThirdParty (s : ThirdPartySettlement) : Bool :=
  match computeSchoolSupplementaryFen s with
  | some supp => supp > 0
  | none => false

/-- 第 1201 条：教育机构承担补充责任后可向第三人追偿的上限数额（单位：分）。 -/
@[legal_model]
def schoolRecourseCeilingFen (s : ThirdPartySettlement) : Option Nat :=
  computeSchoolSupplementaryFen s

/-- 第 1201 条追偿权充要条件：教育机构享有对第三人的追偿权，当且仅当其核定承担的补充赔付额大于 0。 -/
theorem art1201_recourse_iff_paid_supplementary (s : ThirdPartySettlement) :
    canSchoolRecourseThirdParty s = true ↔
      ∃ supp, computeSchoolSupplementaryFen s = some supp ∧ supp > 0 := by
  unfold canSchoolRecourseThirdParty
  cases h : computeSchoolSupplementaryFen s with
  | none =>
      simp
  | some supp =>
      simp

/-- 第 1201 条守恒定理：在核定总损害数额与教育机构相应补充责任限额时，
第三人有效赔付额、教育机构补充赔付额与受害人未获赔余额之和恒等于核定总损害数额。 -/
theorem art1201_payment_waterfall_conserved (s : ThirdPartySettlement) (total cap : Nat)
    (hTotal : s.totalDamageFen = some total)
    (hCap : s.schoolSupplementaryCapFen = some cap) :
    ∃ supp rem,
      computeSchoolSupplementaryFen s = some supp ∧
      computeRemainingLossFen s = some rem ∧
      effectiveThirdPartyPaidFen total s.thirdPartyPaidFen + supp + rem = total := by
  by_cases hSupp : (evaluateSchoolLiability s.injuryCase == .supplementaryLiability) = true
  · refine ⟨Nat.min (total - Nat.min total s.thirdPartyPaidFen) cap,
      total - Nat.min total s.thirdPartyPaidFen - Nat.min (total - Nat.min total s.thirdPartyPaidFen) cap,
      ?_, ?_, ?_⟩
    · simp [computeSchoolSupplementaryFen, effectiveThirdPartyPaidFen, hTotal, hCap, hSupp]
    · simp [computeRemainingLossFen, computeSchoolSupplementaryFen, effectiveThirdPartyPaidFen, hTotal, hCap, hSupp]
    · have h1 : Nat.min total s.thirdPartyPaidFen ≤ total := Nat.min_le_left _ _
      have h2 : Nat.min (total - Nat.min total s.thirdPartyPaidFen) cap ≤ total - Nat.min total s.thirdPartyPaidFen :=
        Nat.min_le_left _ _
      simp [effectiveThirdPartyPaidFen]
      omega
  · refine ⟨0, total - Nat.min total s.thirdPartyPaidFen, ?_, ?_, ?_⟩
    · simp [computeSchoolSupplementaryFen, hTotal, hCap, hSupp]
    · simp [computeRemainingLossFen, computeSchoolSupplementaryFen, effectiveThirdPartyPaidFen, hTotal, hCap, hSupp]
    · have h1 : Nat.min total s.thirdPartyPaidFen ≤ total := Nat.min_le_left _ _
      simp [effectiveThirdPartyPaidFen]
      omega

/-- 第 1201 条界限不变量：教育机构补充赔付额既不超过第三人赔付后的未获赔差额，也不超过相应补充责任限额。 -/
theorem art1201_supplementary_bounded_by_gap_and_cap (s : ThirdPartySettlement) (total cap supp : Nat)
    (hTotal : s.totalDamageFen = some total)
    (hCap : s.schoolSupplementaryCapFen = some cap)
    (hSupp : computeSchoolSupplementaryFen s = some supp) :
    supp ≤ total - effectiveThirdPartyPaidFen total s.thirdPartyPaidFen ∧ supp ≤ cap := by
  unfold computeSchoolSupplementaryFen at hSupp
  rw [hTotal, hCap] at hSupp
  by_cases hLiab : (evaluateSchoolLiability s.injuryCase == .supplementaryLiability) = true
  · simp [hLiab] at hSupp
    subst hSupp
    exact ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩
  · simp [hLiab] at hSupp
    subst hSupp
    exact ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- 第 1201 条追偿等额定理：教育机构向第三人追偿的上限数额恒等于其实际承担的补充赔付额。 -/
theorem art1201_recourse_equals_supplementary_paid (s : ThirdPartySettlement) :
    schoolRecourseCeilingFen s = computeSchoolSupplementaryFen s := by
  rfl

/-- 第 1201 条未核定数额分支：核定总损害数额或教育机构补充责任限额任一为 `none` 时，
补充赔付额与追偿上限均保持 `none`，不静默归零。 -/
theorem art1201_unspecified_total_or_cap_none (s : ThirdPartySettlement)
    (h : s.totalDamageFen = none ∨ s.schoolSupplementaryCapFen = none) :
    computeSchoolSupplementaryFen s = none ∧ schoolRecourseCeilingFen s = none := by
  rcases h with hTotal | hCap
  · simp [computeSchoolSupplementaryFen, schoolRecourseCeilingFen, hTotal]
  · cases hT : s.totalDamageFen <;>
      simp [computeSchoolSupplementaryFen, schoolRecourseCeilingFen, hT, hCap]

/-! ## 四、具体算例核验（第 1199–1201 条） -/

/-- 第 1199–1200 条具体算例（一）：在学习、生活期间内部受损害情形下，
核验真伪不明时无民事行为能力人由机构承担直接责任、限制民事行为能力人机构不担责，
以及证明尽责（免责）与证明未尽责（担责）两侧边界。 -/
theorem art1199_art1200_dual_track_concrete :
    evaluateSchoolLiability
      { capacity := .noCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .unproved
      } = .directLiability ∧
    evaluateSchoolLiability
      { capacity := .limitedCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .unproved
      } = .exempt ∧
    evaluateSchoolLiability
      { capacity := .noCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .provedFulfilled
      } = .exempt ∧
    evaluateSchoolLiability
      { capacity := .limitedCapacity
      , duringStudyOrLiving := true
      , harmSource := .internal
      , dutyProof := .provedBreached
      } = .directLiability := by
  decide

/-- 第 1201 条具体算例（二）：机构以外第三人致损 100,000 元（10,000,000 分），
第三人赔付 40,000 元（4,000,000 分），教育机构相应补充责任限额 30,000 元（3,000,000 分）：
未尽管理职责时，教育机构补充赔付 30,000 元（3,000,000 分）、剩余未获赔 30,000 元并享有 30,000 元追偿权；
已尽管理职责时，教育机构补充赔付 0 元且无追偿权；未核定总损害（`none`）时保持 `none`。 -/
theorem art1201_third_party_supplementary_recourse_concrete :
    let breachedCase : SchoolInjuryCase :=
      { capacity := .limitedCapacity
      , duringStudyOrLiving := true
      , harmSource := .thirdParty
      , dutyProof := .provedBreached
      }
    let fulfilledCase : SchoolInjuryCase :=
      { breachedCase with dutyProof := .provedFulfilled }
    let sBreached : ThirdPartySettlement :=
      { injuryCase := breachedCase
      , totalDamageFen := some 10000000
      , thirdPartyPaidFen := 4000000
      , schoolSupplementaryCapFen := some 3000000
      }
    let sFulfilled : ThirdPartySettlement :=
      { sBreached with injuryCase := fulfilledCase }
    let sUnknownTotal : ThirdPartySettlement :=
      { sBreached with totalDamageFen := none }
    thirdPartyDirectLiable breachedCase = true ∧
    computeSchoolSupplementaryFen sBreached = some 3000000 ∧
    computeRemainingLossFen sBreached = some 3000000 ∧
    canSchoolRecourseThirdParty sBreached = true ∧
    schoolRecourseCeilingFen sBreached = some 3000000 ∧
    computeSchoolSupplementaryFen sFulfilled = some 0 ∧
    canSchoolRecourseThirdParty sFulfilled = false ∧
    computeSchoolSupplementaryFen sUnknownTotal = none := by
  decide

/-- Main.lean 演示输出入口：展示第 1199–1201 条双轨归责与第三人侵权补充责任及追偿权算例。 -/
@[legal_auxiliary "命令行演示输出入口，不构成法律规则判断"]
def demoOutput : IO Unit := do
  let noCapUnproved : SchoolInjuryCase :=
    { capacity := .noCapacity
    , duringStudyOrLiving := true
    , harmSource := .internal
    , dutyProof := .unproved
    }
  let limCapUnproved : SchoolInjuryCase :=
    { noCapUnproved with capacity := .limitedCapacity }
  let thirdPartyBreached : ThirdPartySettlement :=
    { injuryCase :=
        { capacity := .limitedCapacity
        , duringStudyOrLiving := true
        , harmSource := .thirdParty
        , dutyProof := .provedBreached
        }
    , totalDamageFen := some 10000000
    , thirdPartyPaidFen := 4000000
    , schoolSupplementaryCapFen := some 3000000
    }
  IO.println ""
  IO.println "《民法典》第1199-1201条教育机构双轨归责与第三人侵权补充责任"
  IO.println s!"    - 真伪不明(无民事行为能力/限制民事行为能力): {repr (evaluateSchoolLiability noCapUnproved)} / {repr (evaluateSchoolLiability limCapUnproved)}"
  IO.println s!"    - 第三人致损100000元(第三人赔40000元/机构补充限额30000元): 机构补充(分)={repr (computeSchoolSupplementaryFen thirdPartyBreached)} 追偿权={repr (canSchoolRecourseThirdParty thirdPartyBreached)}"

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 1199、1200、1201 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def schoolLiabilityModelBinding :
    LegalModel ((SchoolInjuryCase → SchoolLiabilityOutcome) × (SchoolInjuryCase → Bool) ×
      (Nat → Nat → Nat) × (ThirdPartySettlement → Option Nat) ×
      (ThirdPartySettlement → Option Nat) × (ThirdPartySettlement → Bool) ×
      (ThirdPartySettlement → Option Nat)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩,
      "无民事行为能力人或者限制民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间，受到幼儿园、学校或者其他教育机构以外的第三人人身损害的，由第三人承担侵权责任；幼儿园、学校或者其他教育机构未尽到管理职责的，承担相应的补充责任。幼儿园、学校或者其他教育机构承担补充责任后，可以向第三人追偿。"⟩
    "第1199—1201条区分无民事行为能力人过错推定、限制民事行为能力人过错责任，以及第三人侵权时第三人直接责任、教育机构相应补充责任与追偿权。"
    "相应补充责任限额与总损害由审理者核定；未核定数额以 none 保留，不静默归零。"
    (evaluateSchoolLiability, thirdPartyDirectLiable, effectiveThirdPartyPaidFen,
      computeSchoolSupplementaryFen, computeRemainingLossFen,
      canSchoolRecourseThirdParty, schoolRecourseCeilingFen)
    (methods := [.literal, .systematic])
    (supporting := [
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1199, "1"⟩,
        "无民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间受到人身损害的，幼儿园、学校或者其他教育机构应当承担侵权责任；但是，能够证明尽到教育、管理职责的，不承担侵权责任。"⟩ "第1199条无民事行为能力人过错推定。",
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1200, "1"⟩,
        "限制民事行为能力人在学校或者其他教育机构学习、生活期间受到人身损害，学校或者其他教育机构未尽到教育、管理职责的，应当承担侵权责任。"⟩ "第1200条限制民事行为能力人过错责任。"])
    (externalFacts := ["学习生活期间事实、管理职责履行举证、总损害与补充责任限额。"])

@[legal_model] def studentCapacityScope : LegalModel (List StudentCapacity) :=
  schoolLiabilityModelBinding.withExpected [.noCapacity, .limitedCapacity]
    "第1201条并列覆盖无民事行为能力人与限制民事行为能力人两类受害主体。"
    "对应本模块 StudentCapacity 枚举的两个法定构造子。"

@[legal_model] def studentCapacityMapping : EnumerationMapping studentCapacityScope :=
  studentCapacityScope.mapAtoms
    [("无民事行为能力人", .noCapacity),
     ("限制民事行为能力人", .limitedCapacity)]

/-- 《民法典》第 1199、1200、1201 条教育机构侵权责任与第三人补充责任规范要素。 -/
@[legal_model, legal_non_action]
inductive SchoolTortNormClause where
  | art1199InjuryCond
  | art1199DirectLiability
  | art1199Proviso
  | art1199ProvedDutyCond
  | art1199Exemption
  | art1200InjuryCond
  | art1200BreachCond
  | art1200DirectLiability
  | art1201Disjunction
  | art1201StudyLivingPlace
  | art1201ThirdPartyHarmCond
  | art1201ThirdPartyActorLead
  | art1201ThirdPartyTortDuty
  | art1201SchoolActorBeforeBreach
  | art1201ManagementBreachCond
  | art1201SupplementaryDuty
  | art1201SchoolAfterSupplementary
  | art1201MayPrefix
  | art1201RecourseRight
  deriving DecidableEq, Repr

@[legal_model] def art1199Clauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1199, "1"⟩,
      "无民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间受到人身损害的，幼儿园、学校或者其他教育机构应当承担侵权责任；但是，能够证明尽到教育、管理职责的，不承担侵权责任。"⟩
    "第1199条规定无民事行为能力人在教育机构期间受人身损害适用过错推定。"
    "对应全国库第1199条第1款记录。"
    [.art1199InjuryCond, .art1199DirectLiability, .art1199Proviso, .art1199ProvedDutyCond, .art1199Exemption]

@[legal_model] def art1199Mapping : EnumerationMapping art1199Clauses :=
  art1199Clauses.mapAtoms
    [("无民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间受到人身损害的", .art1199InjuryCond),
     ("幼儿园、学校或者其他教育机构应当承担侵权责任", .art1199DirectLiability),
     ("但是", .art1199Proviso),
     ("能够证明尽到教育、管理职责的", .art1199ProvedDutyCond),
     ("不承担侵权责任", .art1199Exemption)]

@[norm_projection] def art1199Projection : EnumerationProjection art1199Clauses :=
  art1199Mapping.statement .duty "幼儿园、学校或者其他教育机构"
    (prerequisites := ["无民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间受到人身损害"])
    (exceptions := ["能够证明尽到教育、管理职责的，不承担侵权责任"])
    (decode := fun text => do
      let core ← art1199Mapping.decodeWrapped "幼儿园、学校或者其他教育机构应当" "" text
      let cond ← art1199Mapping.decode "无民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间受到人身损害的"
      let prov ← art1199Mapping.decode "但是"
      let excC ← art1199Mapping.decode "能够证明尽到教育、管理职责的"
      let excR ← art1199Mapping.decode "不承担侵权责任"
      return cond ++ core ++ prov ++ excC ++ excR)
    (variants := [(fun t => t.replace "侵权责任" "刑事责任", none)])
    (wrongActors := ["监护人"])

@[legal_model] def art1200Clauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1200, "1"⟩,
      "限制民事行为能力人在学校或者其他教育机构学习、生活期间受到人身损害，学校或者其他教育机构未尽到教育、管理职责的，应当承担侵权责任。"⟩
    "第1200条规定限制民事行为能力人在教育机构期间受人身损害适用过错责任。"
    "对应全国库第1200条第1款记录。"
    [.art1200InjuryCond, .art1200BreachCond, .art1200DirectLiability]

@[legal_model] def art1200Mapping : EnumerationMapping art1200Clauses :=
  art1200Clauses.mapAtoms
    [("限制民事行为能力人在学校或者其他教育机构学习、生活期间受到人身损害", .art1200InjuryCond),
     ("学校或者其他教育机构未尽到教育、管理职责的", .art1200BreachCond),
     ("应当承担侵权责任", .art1200DirectLiability)]

@[norm_projection] def art1200Projection : EnumerationProjection art1200Clauses :=
  art1200Mapping.statement .duty "学校或者其他教育机构"
    (prerequisites := ["限制民事行为能力人在学校或者其他教育机构学习、生活期间受到人身损害", "未尽到教育、管理职责"])
    (decode := fun text => do
      let core ← art1200Mapping.decodeWrapped "应当" "" text
      let c1 ← art1200Mapping.decode "限制民事行为能力人在学校或者其他教育机构学习、生活期间受到人身损害"
      let c2 ← art1200Mapping.decode "学校或者其他教育机构未尽到教育、管理职责的"
      return c1 ++ c2 ++ core)
    (variants := [(fun t => t.replace "侵权责任" "无过错责任", none)])
    (wrongActors := ["监护人"])

@[legal_model] def art1201LeadClauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩,
      "或者限制民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间，受到幼儿园、学校或者其他教育机构以外的第三人人身损害的，"⟩
    "第1201条第1句前半段限定学习生活期间及机构以外第三人致损条件。"
    "补齐全国库节录之外的前置时空与加害人条件文本映射；两类行为能力主体由 studentCapacityMapping 映射。"
    [.art1201Disjunction, .art1201StudyLivingPlace, .art1201ThirdPartyHarmCond]

@[legal_model] def art1201LeadMapping : EnumerationMapping art1201LeadClauses :=
  art1201LeadClauses.mapAtoms
    [("或者", .art1201Disjunction),
     ("在幼儿园、学校或者其他教育机构学习、生活期间", .art1201StudyLivingPlace),
     ("受到幼儿园、学校或者其他教育机构以外的第三人人身损害的", .art1201ThirdPartyHarmCond)]

@[legal_model] def art1201r0Clauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩,
      "由第三人承担侵权责任"⟩
    "第1201条第1句规定由机构以外的第三人承担直接侵权责任。"
    "对应全国库第1201条第1条义务记录与 thirdPartyDirectLiable。"
    [.art1201ThirdPartyActorLead, .art1201ThirdPartyTortDuty]

@[legal_model] def art1201r0Mapping : EnumerationMapping art1201r0Clauses :=
  art1201r0Clauses.mapAtoms
    [("由第三人", .art1201ThirdPartyActorLead),
     ("承担侵权责任", .art1201ThirdPartyTortDuty)]

@[norm_projection] def art1201r0Projection : EnumerationProjection art1201r0Clauses :=
  art1201r0Mapping.statement .duty "第三人"
    (prerequisites := ["无民事行为能力人或者限制民事行为能力人在幼儿园、学校或者其他教育机构学习、生活期间受到第三人人身损害"])
    (decode := fun text => do
      let core ← art1201r0Mapping.decode text
      let actor ← art1201r0Mapping.decode "由第三人"
      return actor ++ core)
    (variants := [(fun t => t.replace "侵权责任" "补充责任", none)])
    (wrongActors := ["学校"])

@[legal_model] def art1201SchoolLeadClauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩,
      "幼儿园、学校或者其他教育机构未尽到管理职责的"⟩
    "第1201条第1句后半段限定补充责任主体为幼儿园、学校或者其他教育机构。"
    "补齐全国库节录之外的教育机构主体前缀映射。"
    [.art1201SchoolActorBeforeBreach]

@[legal_model] def art1201SchoolLeadMapping : EnumerationMapping art1201SchoolLeadClauses :=
  art1201SchoolLeadClauses.mapSingle "幼儿园、学校或者其他教育机构"

@[legal_model] def art1201r1Clauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩,
      "未尽到管理职责的，承担相应的补充责任"⟩
    "第1201条规定教育机构未尽到管理职责的承担相应的补充责任。"
    "对应全国库第1201条第2条义务记录与 computeSchoolSupplementaryFen。"
    [.art1201ManagementBreachCond, .art1201SupplementaryDuty]

@[legal_model] def art1201r1Mapping : EnumerationMapping art1201r1Clauses :=
  art1201r1Clauses.mapAtoms
    [("未尽到管理职责的", .art1201ManagementBreachCond),
     ("承担相应的补充责任", .art1201SupplementaryDuty)]

@[norm_projection] def art1201r1Projection : EnumerationProjection art1201r1Clauses :=
  art1201r1Mapping.statement .duty "幼儿园、学校或者其他教育机构"
    (prerequisites := ["未尽到管理职责"])
    (decode := fun text => do
      let core ← art1201r1Mapping.decode text
      let cond ← art1201r1Mapping.decode "未尽到管理职责的"
      return cond ++ core)
    (variants := [(fun t => t.replace "相应的补充责任" "连带责任", none)])
    (wrongActors := ["第三人"])

@[legal_model] def art1201RecourseLeadClauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩,
      "幼儿园、学校或者其他教育机构承担补充责任后，"⟩
    "第1201条第2句前半段限定追偿权前提为教育机构承担补充责任后。"
    "补齐全国库节录之外的追偿权前置主语与条件文本映射。"
    [.art1201SchoolAfterSupplementary]

@[legal_model] def art1201RecourseLeadMapping : EnumerationMapping art1201RecourseLeadClauses :=
  art1201RecourseLeadClauses.mapSingle "幼儿园、学校或者其他教育机构承担补充责任后"

@[legal_model] def art1201r2Clauses : LegalModel (List SchoolTortNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1201, "1"⟩,
      "可以向第三人追偿"⟩
    "第1201条第2句规定教育机构承担补充责任后可以向第三人追偿。"
    "对应全国库第1201条第3条权利记录与 canSchoolRecourseThirdParty。"
    [.art1201MayPrefix, .art1201RecourseRight]

@[legal_model] def art1201r2Mapping : EnumerationMapping art1201r2Clauses :=
  art1201r2Clauses.mapAtoms
    [("可以", .art1201MayPrefix),
     ("向第三人追偿", .art1201RecourseRight)]

@[norm_projection] def art1201r2Projection : EnumerationProjection art1201r2Clauses :=
  art1201r2Mapping.statement .right "幼儿园、学校或者其他教育机构"
    (prerequisites := ["承担补充责任后"])
    (decode := fun text => do
      let core ← art1201r2Mapping.decode text
      let mayP ← art1201r2Mapping.decode "可以"
      return mayP ++ core)
    (variants := [(fun t => t.replace "第三人" "监护人", none)])
    (wrongActors := ["第三人"])

end CnLaw.Semantics.SchoolLiabilityDualTrack
