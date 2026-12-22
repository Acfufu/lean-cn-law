import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国学前教育法》入园支持与残疾儿童入园争议评估
2024-11-08 通过，2025-06-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html

第6条查保障对象，第8、9条区分县政府和教育行政部门，第14、16条分别核对
教育实施与家庭义务，第17条第2款查争议处理。每次只查同一事项、同一时点。
单项缺证或证据矛盾录为未定。履行判断限所引要求，主体不符时不评价其履行。
-/

namespace CnLaw.Semantics.Administrative.Preschool.AdmissionSupport
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值合取明确为否的充要条件"]
private theorem failed (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取确证的充要条件"]
private theorem found (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 仅在主体和事项已确认适用时评价履行。 -/
@[legal_model] def assess (scope performance : FactStatus) : FactStatus :=
  if scope = .established then performance else .undetermined

/-- 第6条第3款明列的儿童类别，同一儿童可以兼属多类。 -/
@[legal_model, legal_non_action] inductive Group where
  | hardship | orphan | disability | ruralLeftBehind
  deriving DecidableEq

@[legal_model] def groups : LegalModel (List Group) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 6 "3"
       "家庭经济困难儿童、孤儿、残疾儿童和农村留守儿童"
     methods := [.literal]
     conclusion := "逐类核对明列对象，末尾的等另查依据。"
     scopeNote := "仅列举部分，不含适龄判断。" },
   [.hardship, .orphan, .disability, .ruralLeftBehind]⟩

@[legal_model] def groupTerms : LegalModel.EnumerationMapping groups :=
  { entries := [("家庭经济困难儿童", [.hardship]), ("孤儿", [.orphan]),
                ("残疾儿童", [.disability]), ("农村留守儿童", [.ruralLeftBehind])] }

@[legal_model] def guarantee :
    LegalModel (FactStatus → (Group → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 6 "3"
       "保障适龄的家庭经济困难儿童、孤儿、残疾儿童和农村留守儿童等接受普惠性学前教育。"
     methods := [.literal]
     conclusion := "适龄限定各类。明列任一类或经核定属于等所及对象，均纳入国家保障。"
     scopeNote := "只查本分句，不决定某园是否必须接收。"
     externalFacts := ["适龄、各类归属及其他对象的适用依据。未查清其他依据时保持未定。"] },
   fun age g other => age.and
     (groups.expected.foldr (fun k rest => (g k).or rest) other)⟩

/-- 任一明列身份成立便无须等到其他类别查清。 -/
theorem preschool_guarantee_scope (a : FactStatus) (g : Group → FactStatus) (o : FactStatus) :
    guarantee.expected a g o = .established ↔ a = .established ∧
      (g .hardship = .established ∨ g .orphan = .established ∨ g .disability = .established ∨
       g .ruralLeftBehind = .established ∨ o = .established) := by
  simp only [guarantee, groups, List.foldr, FactStatus.and_eq_established_iff, found]

theorem preschool_guarantee_exclusion (a : FactStatus) (g : Group → FactStatus) (o : FactStatus) :
    guarantee.expected a g o = .negated ↔ a = .negated ∨
      (g .hardship = .negated ∧ g .orphan = .negated ∧ g .disability = .negated ∧
       g .ruralLeftBehind = .negated ∧ o = .negated) := by
  simp only [guarantee, groups, List.foldr, failed, FactStatus.or_eq_negated_iff]

/-- 第8条第3款的责任主体，类别与实际层级分别核实。 -/
@[legal_model, legal_non_action] inductive Principal where
  | countyGovernment
  deriving DecidableEq

@[legal_model] def principals : LegalModel (List Principal) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 8 "3"
       "县级人民政府对本行政区域内学前教育发展负主体责任"
     methods := [.literal]
     conclusion := "主体责任在县级人民政府。"
     scopeNote := "限本行政区域内学前教育发展。" },
   [.countyGovernment]⟩

@[legal_model] def principalTerms : LegalModel.EnumerationMapping principals :=
  { entries := [("县级人民政府", [.countyGovernment])] }

@[legal_model, legal_organization_use] def principalRefs : OrganizationReferences principalTerms :=
  ⟨fun _ => some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.localGovernmentType)⟩

@[legal_model] def localPlan :
    LegalModel ((Principal → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 8 "3"
       "县级人民政府对本行政区域内学前教育发展负主体责任，负责制定本地学前教育发展规划，统筹幼儿园建设、运行"
     methods := [.literal]
     conclusion := "属地县政府制定规划与统筹建设、运行三项均须核实。"
     scopeNote := "只核这三项履行，不评价其他职责。"
     externalFacts := ["是否为该地县级人民政府，规划制定、建设统筹与运行统筹情况。"] },
   fun localGov plan build operate =>
     assess (localGov .countyGovernment) (plan.and (build.and operate))⟩

theorem preschool_county_planning (g : Principal → FactStatus) (p b r : FactStatus) :
    (localPlan.expected g p b r = .established ↔ g .countyGovernment = .established ∧
      p = .established ∧ b = .established ∧ r = .established) ∧
    (localPlan.expected g p b r = .negated ↔ g .countyGovernment = .established ∧
      (p = .negated ∨ b = .negated ∨ r = .negated)) := by
  by_cases h : g .countyGovernment = .established <;>
    simp [localPlan, assess, h, FactStatus.and_eq_established_iff, failed]

/-- 同一机关同一时点，县本级和高于县级互斥。两项都肯定须重新核实。 -/
@[legal_model] structure Department where
  /-- 是否为所查区域的人民政府教育行政部门，含属地核定，不含层级。 -/
  education : FactStatus
  county : FactStatus
  higher : FactStatus

@[legal_model] def generalManagement : LegalModel (Department → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 9 "1"
       "县级以上人民政府教育行政部门负责学前教育管理和业务指导工作"
     methods := [.literal]
     conclusion := "县级以上含县本级。管理与业务指导分别查证。"
     scopeNote := "只评价所查部门两项工作的履行。一般管理职责不证明有权替代县级部门处理入园争议。"
     externalFacts := ["教育行政部门身份、层级及两项工作是否履行。"] },
   fun d manage guide =>
     if d.county.and d.higher = .established then .undetermined
     else assess (d.education.and (d.county.or d.higher)) (manage.and guide)⟩

theorem preschool_management_levels (e c h m g : FactStatus) :
    generalManagement.expected ⟨e,c,h⟩ m g =
      if e = .established ∧ ((c = .established ∧ h ≠ .established) ∨
          (h = .established ∧ c ≠ .established)) then
        (if m = .negated ∨ g = .negated then .negated
         else if m = .established ∧ g = .established then .established else .undetermined)
      else .undetermined := by
  cases e <;> cases c <;> cases h <;> cases m <;> cases g <;> decide

/-- 第14条。实际倾听、了解意见、平等对待分别取证，了解也可能来自其他渠道。 -/
@[legal_model] def childVoice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 14 "1"
       "倾听、了解学前儿童的意见，平等对待每一个学前儿童"
     methods := [.literal]
     conclusion := "倾听和了解均须落实，平等对待也须独立核实。"
     scopeNote := "仅查实施学前教育时对该儿童的三项要求，不推定必须采纳意见。"
     externalFacts := ["实施学前教育的适用场景、倾听、了解及平等对待的事实。"] },
   fun context listen understand equal => assess context ((listen.and understand).and equal)⟩

theorem preschool_voice_checks (s l u e : FactStatus) :
    (childVoice.expected s l u e = .established ↔ s = .established ∧
      (l = .established ∧ u = .established) ∧ e = .established) ∧
    (childVoice.expected s l u e = .negated ↔ s = .established ∧
      ((l = .negated ∨ u = .negated) ∨ e = .negated)) := by
  cases s <;> simp [childVoice, assess, FactStatus.and_eq_established_iff, failed]

/-- 第16条与第17条的家庭一方。每次核对一名当事人。 -/
@[legal_model, legal_non_action] inductive FamilyRole where
  | parent | otherGuardian
  deriving DecidableEq

@[legal_model] def family : LegalModel (List FamilyRole) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 16 "1" "父母或者其他监护人"
     methods := [.literal]
     conclusion := "父母和其他监护人是可分别适用的身份。"
     scopeNote := "仅查同一儿童的家庭一方。" },
   [.parent, .otherGuardian]⟩

@[legal_model] def familyTerms : LegalModel.EnumerationMapping family :=
  { entries := [("父母", [.parent]), ("其他监护人", [.otherGuardian])] }

@[legal_model] def familyScope (f : FamilyRole → FactStatus) : FactStatus :=
  if (f .parent).and (f .otherGuardian) = .established then .undetermined
  else (f .parent).or (f .otherGuardian)

/-- 前项抚养与教育不附加后项的适龄限制。 -/
@[legal_model] def homeSupport :
    LegalModel ((FamilyRole → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 16 "1"
       "父母或者其他监护人应当依法履行抚养与教育儿童的义务，为适龄儿童接受学前教育提供必要条件。"
     methods := [.literal]
     conclusion := "分查依法抚养与教育、提供必要条件。只在后一项核适龄。"
     scopeNote := "限本款。单人同时被确认为父母和其他监护人时退回核实。"
     externalFacts := ["身份、适龄、依法抚养、依法教育和提供必要条件的履行事实。"] },
   fun f age care teach provide =>
     (assess (familyScope f) (care.and teach), assess ((familyScope f).and age) provide)⟩

theorem preschool_family_identity (f : FamilyRole → FactStatus) :
    familyScope f = .established ↔
      (f .parent = .established ∧ f .otherGuardian ≠ .established) ∨
      (f .otherGuardian = .established ∧ f .parent ≠ .established) := by
  unfold familyScope
  cases f .parent <;> cases f .otherGuardian <;> decide

theorem preschool_home_obligations (f : FamilyRole → FactStatus) (a c t p : FactStatus) :
    homeSupport.expected f a c t p =
      if familyScope f = .established then
        ((if c = .negated ∨ t = .negated then .negated
          else if c = .established ∧ t = .established then .established else .undetermined),
         if a = .established then p else .undetermined)
      else (.undetermined, .undetermined) := by
  by_cases h : familyScope f = .established
  · simp only [homeSupport, assess, h, FactStatus.established_and, ite_true]
    cases c <;> cases t <;> rfl
  · simp [homeSupport, assess, FactStatus.and_eq_established_iff, h]

/-- 第17条第2款。争议相对方与事项单独核定，不以评估结果作为启动前提。 -/
@[legal_model] def disputeScope :
    LegalModel ((FamilyRole → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 17 "2"
       "父母或者其他监护人与幼儿园就残疾儿童入园发生争议的"
     methods := [.literal, .systematic]
     supporting := [⟨family.reading.source, .relatedProvision, "同一家庭一方的身份分类。"⟩]
     conclusion := "核对家庭一方、幼儿园相对方、残疾儿童入园争议三项。"
     scopeNote := "只判本款事项，另查承办机关和实际履行。"
     externalFacts := ["同一争议的当事人身份及是否就残疾儿童入园发生争议。"] },
   fun f kindergarten dispute => (familyScope f).and (kindergarten.and dispute)⟩

@[legal_model] def parties : LegalModel (List FamilyRole) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 17 "2"
       "父母或者其他监护人"
     methods := [.literal]
     conclusion := "其他监护人也可以是争议当事人。"
     scopeNote := "入园争议的家庭一方。" },
   [.parent, .otherGuardian]⟩

@[legal_model] def partyTerms : LegalModel.EnumerationMapping parties :=
  { entries := [("父母", [.parent]), ("其他监护人", [.otherGuardian])] }

theorem preschool_dispute_parties (f : FamilyRole → FactStatus) (k d : FactStatus) :
    (disputeScope.expected f k d = .established ↔ familyScope f = .established ∧
      k = .established ∧ d = .established) ∧
    (disputeScope.expected f k d = .negated ↔
      (f .parent = .negated ∧ f .otherGuardian = .negated) ∨ k = .negated ∨ d = .negated) := by
  simp only [disputeScope, FactStatus.and_eq_established_iff, failed, familyScope]
  cases f .parent <;> cases f .otherGuardian <;> cases k <;> cases d <;> decide

/-- 第17条第2款明列的评估内容。查是否评估，不查能力结论是否肯定。 -/
@[legal_model, legal_non_action] inductive Aspect where
  | physical | education | adaptation
  deriving DecidableEq

@[legal_model] def aspects : LegalModel (List Aspect) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 17 "2"
       "身体状况、接受教育和适应幼儿园生活能力"
     methods := [.literal]
     conclusion := "身体状况、接受教育和适应幼儿园生活均须覆盖。"
     scopeNote := "列出明示方面，全面性另核。" },
   [.physical, .education, .adaptation]⟩

@[legal_model] def aspectTerms : LegalModel.EnumerationMapping aspects :=
  { entries := [("身体状况", [.physical]), ("接受教育", [.education]),
                ("适应幼儿园生活能力", [.adaptation])] }

/-- 组织、卫健部门会同、其他应会同单位参与情况、各方面的评估、
其余全面性要求、妥善解决。两项剩余要求经核无额外事项时才可据此记为满足。 -/
@[legal_model] structure Record where
  organized : FactStatus
  healthJoined : FactStatus
  remainingUnits : FactStatus
  reviewed : Aspect → FactStatus
  remainingCoverage : FactStatus
  resolved : FactStatus

@[legal_model] def reviewSteps : LegalModel (Record → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 17 "2"
       "县级人民政府教育行政部门应当会同卫生健康行政部门等单位组织对残疾儿童的身体状况、接受教育和适应幼儿园生活能力等进行全面评估"
     methods := [.literal]
     conclusion := "组织、会同、明列方面及其余应核要求均须满足。"
     scopeNote := "只判评估步骤，不推定争议已解决或应予入园。"
     externalFacts := ["组织事实、会同情况、实际评估内容和等所涉及的其他要求。"] },
   fun r => (r.organized.and (r.healthJoined.and r.remainingUnits)).and
     (aspects.expected.foldr (fun k rest => (r.reviewed k).and rest) r.remainingCoverage)⟩

theorem preschool_review_complete (r : Record) :
    reviewSteps.expected r = .established ↔
      (r.organized = .established ∧ r.healthJoined = .established ∧
       r.remainingUnits = .established) ∧ r.reviewed .physical = .established ∧
       r.reviewed .education = .established ∧ r.reviewed .adaptation = .established ∧
       r.remainingCoverage = .established := by
  simp only [reviewSteps, aspects, List.foldr, FactStatus.and_eq_established_iff]

theorem preschool_review_missing (r : Record) :
    reviewSteps.expected r = .negated ↔
      (r.organized = .negated ∨ r.healthJoined = .negated ∨
       r.remainingUnits = .negated) ∨ r.reviewed .physical = .negated ∨
       r.reviewed .education = .negated ∨ r.reviewed .adaptation = .negated ∨
       r.remainingCoverage = .negated := by
  simp only [reviewSteps, aspects, List.foldr, failed]

/-- 同一争议下依次返回该部门的处理义务、组织评估履行、妥善解决履行。
第一项记录是否触发，不判断是否仍欠履行。 -/
@[legal_model] def handling :
    LegalModel ((FamilyRole → FactStatus) → FactStatus → FactStatus → Department → Record →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 17 "2"
       "父母或者其他监护人与幼儿园就残疾儿童入园发生争议的，县级人民政府教育行政部门应当会同卫生健康行政部门等单位组织对残疾儿童的身体状况、接受教育和适应幼儿园生活能力等进行全面评估，并妥善解决。"
     methods := [.literal, .systematic]
     supporting := [⟨generalManagement.reading.source, .relatedProvision, "对照一般管理层级。"⟩]
     conclusion := "限有管辖权的县级教育行政部门。评估和妥善解决分别评价。"
     scopeNote := "未确认机关或同一人身份矛盾时三项均未定。未确认争议时不评价履行。"
     externalFacts := ["机关身份及属地管辖、争议事实、评估记录与是否已妥善解决。"] },
   fun f k dispute d r =>
     let competent := d.education.and d.county = .established ∧ d.higher ≠ .established ∧
       (f .parent).and (f .otherGuardian) ≠ .established
     let duty := if competent then disputeScope.expected f k dispute else .undetermined
     (duty, assess duty (reviewSteps.expected r), assess duty r.resolved)⟩

theorem preschool_handling_route (f : FamilyRole → FactStatus) (k t : FactStatus)
    (d : Department) (r : Record) :
    handling.expected f k t d r =
      if d.education = .established ∧ d.county = .established ∧ d.higher ≠ .established ∧
          ¬ (f .parent = .established ∧ f .otherGuardian = .established) then
        match disputeScope.expected f k t with
        | .established => (.established, reviewSteps.expected r, r.resolved)
        | .negated => (.negated, .undetermined, .undetermined)
        | .undetermined => (.undetermined, .undetermined, .undetermined)
      else (.undetermined, .undetermined, .undetermined) := by
  simp only [handling, ne_eq, FactStatus.and_eq_established_iff, and_assoc]
  split <;> cases disputeScope.expected f k t <;> rfl

/-- 即使上级部门完成一般管理和指导，也不能凭此认定其履行本款县级职责。 -/
theorem preschool_higher_authority (f : FamilyRole → FactStatus) (k t : FactStatus) (r : Record) :
    let higher : Department := ⟨.established, .negated, .established⟩
    generalManagement.expected higher .established .established = .established ∧
    handling.expected f k t higher r = (.undetermined, .undetermined, .undetermined) :=
  ⟨rfl, rfl⟩

/-- 其他监护人提出争议。评估完成后，解决情况仍取决于独立事实。 -/
theorem preschool_resolution_independent (s : FactStatus) :
    handling.expected (fun role => if role = .parent then .negated else .established)
      .established .established ⟨.established, .established, .negated⟩
      ⟨.established, .established, .established, fun _ => .established, .established, s⟩ =
        (.established, .established, s) := rfl

example : guarantee.expected .established (fun _ => .negated) .undetermined = .undetermined := rfl

example : handling.expected (fun _ => .established) .established .established
    ⟨.established, .established, .negated⟩
    ⟨.established, .established, .established, fun _ => .established, .established, .established⟩ =
      (.undetermined, .undetermined, .undetermined) := rfl

example : principalRefs.referent .countyGovernment =
    some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.localGovernmentType) := rfl

/-! 主法源与支持依据按条款顺序锁定。 -/
example :
    [groups.reading, guarantee.reading, principals.reading, localPlan.reading,
     generalManagement.reading, childVoice.reading, family.reading, homeSupport.reading,
     disputeScope.reading, parties.reading, aspects.reading, reviewSteps.reading, handling.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((6,"3"), []), ((6,"3"), []), ((8,"3"), []), ((8,"3"), []), ((9,"1"), []),
     ((14,"1"), []), ((16,"1"), []), ((16,"1"), []), ((17,"2"), [(16,"1")]),
     ((17,"2"), []), ((17,"2"), []), ((17,"2"), []), ((17,"2"), [(9,"1")])] := rfl

end CnLaw.Semantics.Administrative.Preschool.AdmissionSupport
