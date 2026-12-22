import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.OpenEnumeration

/-!
# 《中华人民共和国民法典》第一千二百五十五条至第一千二百五十八条的物件致害责任

法源为 2020-05-28 通过、2021-01-01 施行的《中华人民共和国民法典》侵权责任编
（`cn_03_001`，`corpus/civil_code_tort.md`）。每次只核对同一事件、同一损害。
各项举证结果均区分审查后未能证明与仍待审查。输出只表示该条责任是否成立。
-/

namespace CnLaw.Semantics.CivilCommercial.Tort.ObjectHazards

open CnLaw CnLaw.Organization
open CnLaw.Semantics.ComparisonConditions (Residual)

/-! ## 第一千二百五十五条　堆放物致害 -/

@[legal_model] structure StackFacts where
  /-- 堆放物倒塌造成该损害。 -/
  collapse : FactStatus
  /-- 堆放物滚落造成该损害。 -/
  rolling : FactStatus
  /-- 堆放物滑落造成该损害。 -/
  sliding : FactStatus
  /-- 堆放人能够证明自己没有过错。 -/
  noFaultProved : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1255Stack : LegalModel (StackFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1255 "1"
       "堆放物倒塌、滚落或者滑落造成他人损害，堆放人不能证明自己没有过错的，应当承担侵权责任。"
     methods := [.literal]
     conclusion := "倒塌、滚落、滑落中任一情形造成损害，且堆放人不能证明自己没有过错的，堆放人承担侵权责任。"
     scopeNote := "以涉案堆放人为判断对象。须有相应致害事实，仅发生位移不足以成立。"
     externalFacts := ["各类堆放物事故与本次损害的因果关系", "堆放人的无过错举证结果"] },
   fun f =>
     let moved : FactStatus := f.rolling.or f.sliding
     let harm : FactStatus := f.collapse.or moved
     harm.and f.noFaultProved.not⟩

theorem art1255_stack_iff (f : StackFacts) :
    art1255Stack.expected f = .established ↔
      (f.collapse = .established ∨ f.rolling = .established ∨ f.sliding = .established) ∧
        f.noFaultProved = .negated := by
  simp only [art1255Stack, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff]

theorem art1255_stack_negated_iff (f : StackFacts) :
    art1255Stack.expected f = .negated ↔
      (f.collapse = .negated ∧ f.rolling = .negated ∧ f.sliding = .negated) ∨
        f.noFaultProved = .established := by
  simp only [art1255Stack, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 滚落已致害时，是否另有倒塌或滑落不影响判断。 -/
theorem art1255_rolling_suffices (a b proof : FactStatus) :
    art1255Stack.expected ⟨a, .established, b, proof⟩ = proof.not := by
  cases a <;> cases b <;> cases proof <;> rfl

/-! ## 第一千二百五十六条　公共道路上的妨碍通行物 -/

@[legal_model] structure RoadFacts where
  /-- 事发地点是公共道路。 -/
  publicRoad : FactStatus
  /-- 行为人堆放、倾倒或遗撒涉案物品。 -/
  placedDumpedOrSpilled : FactStatus
  /-- 涉案物品妨碍通行。 -/
  obstructsPassage : FactStatus
  /-- 上述行为造成他人损害。 -/
  causedHarm : FactStatus
  /-- 道路管理人能证明已经尽到清理、防护、警示等本案适用的义务。 -/
  dutiesProved : FactStatus
  deriving DecidableEq, Repr

@[legal_model] structure RoadLiability where
  /-- 行为人的侵权责任。 -/
  actor : FactStatus
  /-- 公共道路管理人的相应责任。 -/
  manager : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1256Road : LegalModel (RoadFacts → RoadLiability) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1256 "1"
       "在公共道路上堆放、倾倒、遗撒妨碍通行的物品造成他人损害的，由行为人承担侵权责任。公共道路管理人不能证明已经尽到清理、防护、警示等义务的，应当承担相应的责任。"
     methods := [.literal]
     conclusion := "在公共道路上堆放、倾倒、遗撒妨碍通行的物品致害时，行为人承担侵权责任。管理人不能证明已尽相关义务时承担相应责任。"
     scopeNote := "管理人的举证只影响其相应责任。对清理、防护、警示等义务作个案整体评价，不推定责任份额或连带关系。"
     externalFacts := ["公共道路属性", "堆放、倾倒或遗撒行为", "妨碍通行与致害事实", "管理人履行相关义务的举证结果"] },
   fun f =>
     let conduct : FactStatus := f.publicRoad.and f.placedDumpedOrSpilled
     let injury : FactStatus := f.obstructsPassage.and f.causedHarm
     let basis : FactStatus := conduct.and injury
     ⟨basis, basis.and f.dutiesProved.not⟩⟩

theorem art1256_actor_iff (f : RoadFacts) :
    (art1256Road.expected f).actor = .established ↔
      (f.publicRoad = .established ∧ f.placedDumpedOrSpilled = .established) ∧
        (f.obstructsPassage = .established ∧ f.causedHarm = .established) := by
  simp only [art1256Road, FactStatus.and_eq_established_iff]

theorem art1256_actor_negated_iff (f : RoadFacts) :
    (art1256Road.expected f).actor = .negated ↔
      (f.publicRoad = .negated ∨ f.placedDumpedOrSpilled = .negated) ∨
        (f.obstructsPassage = .negated ∨ f.causedHarm = .negated) := by
  simp only [art1256Road, FactStatus.and_eq_negated_iff]

theorem art1256_manager_iff (f : RoadFacts) :
    (art1256Road.expected f).manager = .established ↔
      ((f.publicRoad = .established ∧ f.placedDumpedOrSpilled = .established) ∧
        (f.obstructsPassage = .established ∧ f.causedHarm = .established)) ∧
        f.dutiesProved = .negated := by
  simp only [art1256Road, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art1256_manager_negated_iff (f : RoadFacts) :
    (art1256Road.expected f).manager = .negated ↔
      ((f.publicRoad = .negated ∨ f.placedDumpedOrSpilled = .negated) ∨
        (f.obstructsPassage = .negated ∨ f.causedHarm = .negated)) ∨
        f.dutiesProved = .established := by
  simp only [art1256Road, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 改变管理人的举证结果不改变行为人责任。 -/
theorem art1256_actor_independent (f : RoadFacts) (p : FactStatus) :
    (art1256Road.expected { f with dutiesProved := p }).actor =
      (art1256Road.expected f).actor := by
  rfl

theorem art1256_proof_effect (p : FactStatus) :
    art1256Road.expected ⟨.established, .established, .established, .established, p⟩ =
      ⟨.established, p.not⟩ := by
  cases p <;> rfl

/-! ## 第一千二百五十七条　林木致害 -/

@[legal_model] structure TreeFacts where
  /-- 林木折断、倾倒或者果实坠落造成该损害。 -/
  listedCause : FactStatus
  /-- 本案其他致害情形落入本条“等”的范围。 -/
  otherCause : FactStatus
  /-- 被审查人是该林木的所有人或者管理人。 -/
  ownerOrManager : FactStatus
  /-- 该人能够证明自己没有过错。 -/
  noFaultProved : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1257Tree : LegalModel (TreeFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1257 "1"
       "因林木折断、倾倒或者果实坠落等造成他人损害，林木的所有人或者管理人不能证明自己没有过错的，应当承担侵权责任。"
     methods := [.literal]
     conclusion := "林木折断、倾倒、果实坠落等造成损害，林木所有人或者管理人不能证明自己没有过错的，承担侵权责任。"
     scopeNote := "逐人审查身份和无过错举证。其他致害情形是否属于本条由外部评价，尚未认定时保留待定。"
     externalFacts := ["列明情形或其他适用情形与损害的因果关系", "林木所有人或者管理人身份", "该人的无过错举证结果"] },
   fun f =>
     let harm := (Residual.explicit TreeFacts.otherCause).assess f.listedCause f
     let basis : FactStatus := harm.and f.ownerOrManager
     basis.and f.noFaultProved.not⟩

theorem art1257_tree_iff (f : TreeFacts) :
    art1257Tree.expected f = .established ↔
      ((f.listedCause = .established ∨ f.otherCause = .established) ∧
        f.ownerOrManager = .established) ∧ f.noFaultProved = .negated := by
  simp only [art1257Tree, Residual.assess, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art1257_tree_negated_iff (f : TreeFacts) :
    art1257Tree.expected f = .negated ↔
      ((f.listedCause = .negated ∧ f.otherCause = .negated) ∨
        f.ownerOrManager = .negated) ∨ f.noFaultProved = .established := by
  simp only [art1257Tree, Residual.assess, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art1257_other_cause (other : FactStatus) :
    art1257Tree.expected ⟨.negated, other, .established, .negated⟩ = other := by
  cases other <;> rfl

theorem art1257_personal_proof (p other : FactStatus) :
    art1257Tree.expected ⟨.established, other, .established, p⟩ = p.not := by
  cases p <;> cases other <;> rfl

/-! ## 第一千二百五十八条第一款　施工人的两项举证 -/

@[legal_model] structure WorkFacts where
  /-- 施工地点为公共场所。 -/
  publicPlace : FactStatus
  /-- 施工地点为道路。 -/
  road : FactStatus
  /-- 条文明列的挖掘、修缮安装地下设施作业造成该损害。 -/
  listedWork : FactStatus
  /-- 其他造成该损害的作业经评价属于本款“等”的范围。 -/
  otherWork : FactStatus
  /-- 施工人能证明已设置明显标志。 -/
  signsProved : FactStatus
  /-- 施工人能证明已采取安全措施。 -/
  precautionsProved : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1258Work : LegalModel (WorkFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1258 "1"
       "在公共场所或者道路上挖掘、修缮安装地下设施等造成他人损害，施工人不能证明已经设置明显标志和采取安全措施的，应当承担侵权责任。"
     methods := [.literal]
     conclusion := "公共场所或者道路上的相关作业致害，施工人不能证明已设置明显标志并采取安全措施的，承担侵权责任。"
     scopeNote := "两种地点任一符合即可。明显标志和安全措施须一并证明。其他作业的适用性由审理者核定。"
     externalFacts := ["公共场所或道路属性", "列明作业或其他适用作业与该损害的因果关系", "明显标志和安全措施各自的举证结果"] },
   fun f =>
     let place : FactStatus := f.publicPlace.or f.road
     let harm := (Residual.explicit WorkFacts.otherWork).assess f.listedWork f
     let basis : FactStatus := place.and harm
     let both : FactStatus := f.signsProved.and f.precautionsProved
     basis.and both.not⟩

theorem art1258_work_iff (f : WorkFacts) :
    art1258Work.expected f = .established ↔
      ((f.publicPlace = .established ∨ f.road = .established) ∧
        (f.listedWork = .established ∨ f.otherWork = .established)) ∧
        (f.signsProved = .negated ∨ f.precautionsProved = .negated) := by
  simp only [art1258Work, Residual.assess, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem art1258_work_negated_iff (f : WorkFacts) :
    art1258Work.expected f = .negated ↔
      ((f.publicPlace = .negated ∧ f.road = .negated) ∨
        (f.listedWork = .negated ∧ f.otherWork = .negated)) ∨
        (f.signsProved = .established ∧ f.precautionsProved = .established) := by
  simp only [art1258Work, Residual.assess, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

/-- 只证明一项时，另一项的举证结果决定本款责任。两个方向分别核对。 -/
theorem art1258_one_proof (p : FactStatus) :
    art1258Work.expected ⟨.established, .negated, .established, .negated, .established, p⟩ =
      p.not ∧
    art1258Work.expected ⟨.negated, .established, .established, .negated, p, .established⟩ =
      p.not := by
  cases p <;> decide

theorem art1258_other_work (other : FactStatus) :
    art1258Work.expected ⟨.negated, .established, .negated, other, .negated, .undetermined⟩ =
      other := by
  cases other <;> rfl

/-! ## 第一千二百五十八条第二款　地下设施管理人的举证 -/

@[legal_model] structure FacilityFacts where
  /-- 窨井造成该损害。 -/
  manhole : FactStatus
  /-- 其他属于本款的地下设施造成该损害。 -/
  otherFacility : FactStatus
  /-- 设施管理人能证明已尽到管理职责。 -/
  dutiesProved : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1258Facility : LegalModel (FacilityFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1258 "2"
       "窨井等地下设施造成他人损害，管理人不能证明尽到管理职责的，应当承担侵权责任。"
     methods := [.literal]
     conclusion := "窨井等地下设施致害，管理人不能证明尽到管理职责的，承担侵权责任。"
     scopeNote := "单独核对设施致害和管理人的举证。第二款没有将第一款的场所、作业和施工人举证条件列为前提。"
     externalFacts := ["窨井或其他适用的地下设施与本次损害的因果关系", "设施管理人的履职举证结果"] },
   fun f =>
     let harm := (Residual.explicit FacilityFacts.otherFacility).assess f.manhole f
     harm.and f.dutiesProved.not⟩

theorem art1258_facility_iff (f : FacilityFacts) :
    art1258Facility.expected f = .established ↔
      (f.manhole = .established ∨ f.otherFacility = .established) ∧ f.dutiesProved = .negated := by
  simp only [art1258Facility, Residual.assess, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem art1258_facility_negated_iff (f : FacilityFacts) :
    art1258Facility.expected f = .negated ↔
      (f.manhole = .negated ∧ f.otherFacility = .negated) ∨ f.dutiesProved = .established := by
  simp only [art1258Facility, Residual.assess, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem art1258_other_facility (other : FactStatus) :
    art1258Facility.expected ⟨.negated, other, .negated⟩ = other := by
  cases other <;> rfl

/-- 施工人已证明两项措施，仍须单独审查设施管理人的履职证据。 -/
theorem art1258_separate_proofs (p : FactStatus) :
    art1258Work.expected
      ⟨.negated, .established, .established, .negated, .established, .established⟩ = .negated ∧
    art1258Facility.expected ⟨.established, .negated, p⟩ = p.not := by
  cases p <;> decide

example :
    [(art1255Stack.reading.source.provision.article.base, art1255Stack.reading.source.provision.paragraph),
     (art1256Road.reading.source.provision.article.base, art1256Road.reading.source.provision.paragraph),
     (art1257Tree.reading.source.provision.article.base, art1257Tree.reading.source.provision.paragraph),
     (art1258Work.reading.source.provision.article.base, art1258Work.reading.source.provision.paragraph),
     (art1258Facility.reading.source.provision.article.base, art1258Facility.reading.source.provision.paragraph)] =
      [(1255, "1"), (1256, "1"), (1257, "1"), (1258, "1"), (1258, "2")] := rfl

end CnLaw.Semantics.CivilCommercial.Tort.ObjectHazards
