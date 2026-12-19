import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国人口与计划生育法》人口发展规划与照护服务
2021-08-20 第二次修正并施行。第9至11条区分规划、方案与措施，第29、30条
核对政府照护职责，第37、38条区分机构和人员。只查所引分句，不推定处罚。
同一事实证据冲突或缺失填未定。主体不匹配时不评价履行。
-/
namespace CnLaw.Semantics.Administrative.PopulationDevelopment.PlanningAndCare
open CnLaw CnLaw.Organization CnLaw.Semantics.Constitution.LocalOrgans
open CnLaw.Semantics.OrganizationAuthority (stateCouncilOrgId)

/-- 地方层级仅用于地方政府。国务院附带地方层级视为矛盾。 -/
@[legal_model] structure Government where
  actor : OrgRef
  level : Option Level

@[legal_model] def nationalActor : LegalModel (List OrgRef) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 9 "1" "国务院"
     methods := [.literal]
     conclusion := "全国规划的编制主体指向国务院。"
     scopeNote := "不代指其工作部门。" }, [.organization stateCouncilOrgId]⟩

@[legal_model] def nationalTerms : LegalModel.EnumerationMapping nationalActor :=
  { entries := [("国务院", [.organization stateCouncilOrgId])] }

@[legal_model, legal_organization_use] def nationalRefs : OrganizationReferences nationalTerms :=
  ⟨fun org => some org⟩

@[legal_model] def central (g : Government) : Prop :=
  g.actor ∈ nationalActor.expected ∧ g.level = none

instance (g : Government) : Decidable (central g) := by unfold central; infer_instance

@[legal_model] def nationalPlan : LegalModel (Government → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 9 "1"
       "国务院编制人口发展规划，并将其纳入国民经济和社会发展计划。"
     methods := [.literal]
     conclusion := "并列要求编制和纳入，单有规划不足。"
     scopeNote := "仅核全国规划。"
     externalFacts := ["主体、编制、该规划纳入国民经济和社会发展计划的事实。"] },
   fun g drafted included => if central g then drafted.and included else .undetermined⟩

theorem national_plan_inclusion (g : Government) (d i : FactStatus) :
    nationalPlan.expected g d i = .established ↔
      g.actor = .organization stateCouncilOrgId ∧ g.level = none ∧
      d = .established ∧ i = .established := by
  by_cases h : central g <;> simp [nationalPlan, h, FactStatus.and_eq_established_iff] <;>
    simp [central, nationalActor] at * <;> grind

@[legal_model] def localActor : LegalModel (List OrgRef) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 9 "2" "县级以上地方各级人民政府"
     methods := [.literal]
     conclusion := "地方政府类别与县级以上层级须同时符合。"
     scopeNote := "此表只识别类别，另核层级。" }, [.organizationType localGovernmentType]⟩

@[legal_model] def localTerms : LegalModel.EnumerationMapping localActor :=
  { entries := [("县级以上地方各级人民政府", [.organizationType localGovernmentType])] }

@[legal_model, legal_organization_use] def localRefs : OrganizationReferences localTerms :=
  ⟨fun org => some org⟩

/-- “以上”含本级。类别不符或未核定不作层级判断。 -/
@[legal_model] def localScope (g : Government) : FactStatus :=
  if g.actor ∈ localActor.expected then
    match g.level with
    | some .belowCounty => .negated
    | some .county | some .aboveCounty => .established
    | none => .undetermined
  else .undetermined

/-- 同一地区的规划。全国与上一级可由同一文件满足，不要求两份不同文件。 -/
@[legal_model] structure LocalPlan where
  nationalBasis : FactStatus
  superiorBasis : FactStatus
  localConditions : FactStatus
  draftedForArea : FactStatus
  included : FactStatus

@[legal_model] def localPlan : LegalModel (Government → LocalPlan → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 9 "2"
       "县级以上地方各级人民政府根据全国人口发展规划以及上一级人民政府人口发展规划，结合当地实际情况编制本行政区域的人口发展规划，并将其纳入国民经济和社会发展计划。"
     methods := [.literal]
     conclusion := "以及连接两项规划依据，结合实际、编制和纳入也须逐项满足。"
     scopeNote := "仅核本行政区域，县级在内。"
     externalFacts := ["政府类别与层级、两项依据、结合当地实际、编制及纳入相应计划。"] },
   fun g p => if localScope g = .established then
     .all [p.nationalBasis, p.superiorBasis, p.localConditions, p.draftedForArea, p.included]
     else .undetermined⟩

theorem local_plan_bases (g : Government) (p : LocalPlan) :
    localPlan.expected g p = .established ↔ localScope g = .established ∧
      p.nationalBasis = .established ∧ p.superiorBasis = .established ∧
      p.localConditions = .established ∧ p.draftedForArea = .established ∧
      p.included = .established := by
  by_cases h : localScope g = .established <;>
    simp [localPlan, h, FactStatus.all, FactStatus.and_eq_established_iff]

theorem county_plan_superior_basis (s : FactStatus) :
    localPlan.expected ⟨.organizationType localGovernmentType, some .county⟩
      ⟨.established, s, .established, .established, .established⟩ = s := by
  cases s <;> rfl

/-! ## 方案的制定、组织实施与内容 -/

/-- 不限地方的县级以上政府，包括国务院。 -/
@[legal_model] def governmentScope (g : Government) : FactStatus :=
  if central g then .established else localScope g

@[legal_model] def implementation :
    LegalModel (Government → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 10 "1"
       "县级以上各级人民政府根据人口发展规划，制定人口与计划生育实施方案并组织实施。"
     methods := [.literal, .systematic]
     supporting := [⟨nationalPlan.reading.source, .relatedProvision, "对照全国规划主体。"⟩,
                    ⟨localPlan.reading.source, .relatedProvision, "对照地方规划主体。"⟩]
     conclusion := "本款未限地方。依据规划制定方案与组织实施均需核实。"
     scopeNote := "不把规划全部合规作为另加前提，不评价部门日常工作。"
     externalFacts := ["主体与层级、依据规划、制定方案、组织实施。"] },
   fun g basis made organized => if governmentScope g = .established then
     .all [basis, made, organized] else .undetermined⟩

theorem scheme_organization_iff (g : Government) (b m o : FactStatus) :
    implementation.expected g b m o = .established ↔ governmentScope g = .established ∧
      b = .established ∧ m = .established ∧ o = .established := by
  by_cases h : governmentScope g = .established <;>
    simp [implementation, h, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 措施涉及的对象。母婴保健与婴幼儿照护可由同一措施兼顾。 -/
@[legal_model, legal_non_action] inductive Focus where
  | populationSize | quality | fertility | structureGoal | maternal | infant | family
  deriving DecidableEq

@[legal_model] def focuses : LegalModel (List Focus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 11 "1"
       "人口与计划生育实施方案应当规定调控人口数量，提高人口素质，推动实现适度生育水平，优化人口结构，加强母婴保健和婴幼儿照护服务，促进家庭发展的措施。"
     methods := [.literal]
     conclusion := "并列目标均须有相应措施，和连接的两项也都要覆盖。"
     scopeNote := "核查内容，不规定条目数量或实施效果。" },
   [.populationSize, .quality, .fertility, .structureGoal, .maternal, .infant, .family]⟩

@[legal_model] def focusTerms : LegalModel.EnumerationMapping focuses :=
  { entries := [("调控人口数量", [.populationSize]), ("提高人口素质", [.quality]),
      ("推动实现适度生育水平", [.fertility]), ("优化人口结构", [.structureGoal]),
      ("母婴保健", [.maternal]), ("婴幼儿照护服务", [.infant]), ("促进家庭发展", [.family])] }

@[legal_model] def schemeContent : LegalModel ((Focus → FactStatus) → FactStatus) :=
  ⟨{ focuses.reading with externalFacts := ["同一方案对各目标是否规定相应措施。"] },
   fun f => .all (focuses.expected.map f)⟩

theorem scheme_all_focuses (f : Focus → FactStatus) :
    schemeContent.expected f = .established ↔ ∀ x, f x = .established := by
  simp only [schemeContent, FactStatus.all_eq_established_iff, List.forall_mem_map]
  constructor
  · intro h x
    exact h x (by cases x <;> decide)
  · exact fun h x _ => h x

/-- 组织实施已核实，也不能补足方案中缺失的婴幼儿照护措施。 -/
theorem scheme_infant_omission (g : Government) (h : governmentScope g = .established)
    (i : FactStatus) :
    implementation.expected g .established .established .established = .established ∧
    schemeContent.expected (fun | .infant => i | _ => .established) = i := by
  constructor
  · simp [implementation, h, FactStatus.all, FactStatus.established_and]
  · cases i <;> rfl

/-! ## 社区建设与家庭照护 -/

@[legal_model] def communityFacilities :
    LegalModel (Government → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 29 "1"
       "县级以上地方各级人民政府应当在城乡社区建设改造中，建设与常住人口规模相适应的婴幼儿活动场所及配套服务设施。"
     methods := [.literal]
     conclusion := "地方政府在社区建设改造中须兼顾场所、配套和规模适应性。"
     scopeNote := "未确认属于该场景时不评价履行，不另设人口比例。"
     externalFacts := ["主体层级、城乡社区建设改造场景、活动场所建设、配套建设、整体与常住人口规模相适应。"] },
   fun g project places facilities fit =>
     if (localScope g).and project = .established then .all [places, facilities, fit]
     else .undetermined⟩

theorem infant_facilities_iff (g : Government) (p a b s : FactStatus) :
    communityFacilities.expected g p a b s = .established ↔
      localScope g = .established ∧ p = .established ∧ a = .established ∧
      b = .established ∧ s = .established := by
  by_cases h : localScope g = .established ∧ p = .established <;>
    simp only [communityFacilities, FactStatus.and_eq_established_iff, h] <;>
    simp [FactStatus.all, FactStatus.and_eq_established_iff, ← and_assoc, h]

@[legal_model] def familyCare :
    LegalModel (Government → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 30 "1"
       "县级以上各级人民政府应当加强对家庭婴幼儿照护的支持和指导"
     methods := [.literal]
     conclusion := "本款不限定地方，也未以社区建设改造为前提，支持和指导分别核实。"
     scopeNote := "只核两项工作，不据此认定家庭能力变化。"
     externalFacts := ["主体层级、是否加强支持、是否加强指导。"] },
   fun g support guidance => if governmentScope g = .established then support.and guidance
     else .undetermined⟩

theorem infant_family_care_iff (g : Government) (s t : FactStatus) :
    familyCare.expected g s t = .established ↔
      governmentScope g = .established ∧ s = .established ∧ t = .established := by
  by_cases h : governmentScope g = .established <;>
    simp [familyCare, h, FactStatus.and_eq_established_iff]

/-- 国务院属于第30条第1款主体，不能据第29条第1款评价其设施建设。 -/
theorem central_care_limits (p a b f t : FactStatus) :
    let g : Government := ⟨.organization stateCouncilOrgId, none⟩
    communityFacilities.expected g p a b f = .undetermined ∧
    familyCare.expected g .established t = t := by
  cases p <;> cases t <;> exact ⟨rfl, rfl⟩

theorem planning_county_limits (p : LocalPlan) (b m o fit : FactStatus) :
    let gov := fun l => Government.mk (.organizationType localGovernmentType) l
    localScope (gov (some .belowCounty)) = .negated ∧
    localScope (gov (some .county)) = .established ∧
    localScope (gov (some .aboveCounty)) = .established ∧
    localPlan.expected (gov (some .belowCounty)) p = .undetermined ∧
    localPlan.expected (gov none) p = .undetermined ∧
    implementation.expected (gov none) b m o = .undetermined ∧
    familyCare.expected (gov none) b m = .undetermined ∧
    communityFacilities.expected (gov none) b m o fit = .undetermined := by
  cases b <;> exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem planning_actor_conflict (l : Level) (p : LocalPlan) (b m o fit : FactStatus) :
    let g : Government := ⟨.organization stateCouncilOrgId, some l⟩
    nationalPlan.expected g b m = .undetermined ∧ localPlan.expected g p = .undetermined ∧
    implementation.expected g b m o = .undetermined ∧
    familyCare.expected g b m = .undetermined ∧
    communityFacilities.expected g b m o fit = .undetermined := by
  cases b <;> exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- 第10条第1款和第30条第1款的主体范围直接按机关与层级刻画。 -/
theorem planning_government_scope_iff (g : Government) :
    governmentScope g = .established ↔
      (g.actor = .organization stateCouncilOrgId ∧ g.level = none) ∨
      (g.actor = .organizationType localGovernmentType ∧
        (g.level = some .county ∨ g.level = some .aboveCounty)) := by
  cases h : g.level with
  | none => simp [governmentScope, central, nationalActor, localScope, localActor, h] <;> grind
  | some l =>
    cases l <;> simp [governmentScope, central, nationalActor, localScope, localActor, h] <;> grind

theorem scheme_outside_government_scope (g : Government) (b m o : FactStatus)
    (h : ¬ ((g.actor = .organization stateCouncilOrgId ∧ g.level = none) ∨
      (g.actor = .organizationType localGovernmentType ∧
        (g.level = some .county ∨ g.level = some .aboveCounty)))) :
    implementation.expected g b m o = .undetermined := by
  simp [implementation, planning_government_scope_iff, h]

theorem family_care_outside_government_scope (g : Government) (s t : FactStatus)
    (h : ¬ ((g.actor = .organization stateCouncilOrgId ∧ g.level = none) ∨
      (g.actor = .organizationType localGovernmentType ∧
        (g.level = some .county ∨ g.level = some .aboveCounty)))) :
    familyCare.expected g s t = .undetermined := by
  simp [familyCare, planning_government_scope_iff, h]

-- 若把乡级政府纳入主体范围，五项工作均已确认时，两项履行就会从未定变为肯定。
example :
    let g : Government := ⟨.organizationType localGovernmentType, some .belowCounty⟩
    implementation.expected g .established .established .established = .undetermined ∧
    familyCare.expected g .established .established = .undetermined := by
  exact ⟨rfl, rfl⟩


/-! ## 机构服务与人员指导 -/

/-- 医疗卫生机构承担服务的领域及服务类别。 -/
@[legal_model, legal_non_action] inductive Field where
  | planning | parenting | reproductiveHealth
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Service where
  | consultation | guidance | technical
  deriving DecidableEq

@[legal_model] def fields : LegalModel (List Field) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 37 "1"
       "计划生育、优生优育、生殖保健"
     methods := [.literal]
     conclusion := "“的”字前并列的三个领域共同限定后面的服务。"
     scopeNote := "不扩展到其他诊疗领域。" },
   [.planning, .parenting, .reproductiveHealth]⟩

@[legal_model] def fieldTerms : LegalModel.EnumerationMapping fields :=
  { entries := [("计划生育", [.planning]), ("优生优育", [.parenting]),
      ("生殖保健", [.reproductiveHealth])] }

@[legal_model] def services : LegalModel (List Service) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 37 "1" "咨询、指导和技术服务"
     methods := [.literal]
     conclusion := "咨询、指导、技术服务并列，各类均须承担。"
     scopeNote := "不指定单项技术项目。" },
   [.consultation, .guidance, .technical]⟩

@[legal_model] def serviceTerms : LegalModel.EnumerationMapping services :=
  { entries := [("咨询", [.consultation]), ("指导", [.guidance]), ("技术服务", [.technical])] }

@[legal_model] def institutionServices :
    LegalModel (FactStatus → (Field → Service → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 37 "1"
       "医疗卫生机构应当针对育龄人群开展优生优育知识宣传教育，对育龄妇女开展围孕期、孕产期保健服务，承担计划生育、优生优育、生殖保健的咨询、指导和技术服务，规范开展不孕不育症诊疗。"
     methods := [.literal]
     conclusion := "承担一词统领各领域的各类服务，前两分句的人群限定不直接移入。"
     scopeNote := "仅核承担服务分句，不推定每人需要所有服务，也不判断免费资格。"
     externalFacts := ["医疗卫生机构身份及按领域、类别核实的承担情况。"] },
   fun institution f => if institution = .established then
     .all (fields.expected.map fun x => .all (services.expected.map (f x)))
     else .undetermined⟩

theorem institution_service_matrix (i : FactStatus) (f : Field → Service → FactStatus) :
    institutionServices.expected i f = .established ↔
      i = .established ∧ ∀ x y, f x y = .established := by
  by_cases h : i = .established
  · simp only [institutionServices, h, ite_true, FactStatus.all_eq_established_iff,
      List.forall_mem_map, true_and]
    constructor
    · intro hall x y
      exact hall x (by cases x <;> decide) y (by cases y <;> decide)
    · exact fun hall x _ y _ => hall x y
  · simp [institutionServices, h]

/-- 指导所选措施的质量条件，不以机构整体提供服务推定个案指导。 -/
@[legal_model, legal_non_action] inductive Criterion where
  | safe | effective | suitable
  deriving DecidableEq

@[legal_model] def criteria : LegalModel (List Criterion) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 38 "1" "安全、有效、适宜"
     methods := [.literal]
     conclusion := "三项要求共同修饰避孕措施。"
     scopeNote := "不规定医学判断标准。" }, [.safe, .effective, .suitable]⟩

@[legal_model] def criterionTerms : LegalModel.EnumerationMapping criteria :=
  { entries := [("安全", [.safe]), ("有效", [.effective]), ("适宜", [.suitable])] }

@[legal_model] def contraceptiveGuidance :
    LegalModel (FactStatus → FactStatus → FactStatus → (Criterion → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_039", "2021-08-20"⟩ 38 "1"
       "计划生育技术服务人员应当指导实行计划生育的公民选择安全、有效、适宜的避孕措施。"
     methods := [.literal]
     conclusion := "核实人员和服务对象后，既要有选择指导，也要核实所指导选择的措施满足全部条件。"
     scopeNote := "不要求公民已采纳，不以夫妻身份为条件。"
     externalFacts := ["人员身份、对象为实行计划生育的公民、已作选择指导、同一措施的各项评价。"] },
   fun worker citizen guided f => if worker = .established ∧ citizen = .established then
     guided.and (.all (criteria.expected.map f)) else .undetermined⟩

theorem contraceptive_guidance_iff (w c g : FactStatus) (f : Criterion → FactStatus) :
    contraceptiveGuidance.expected w c g f = .established ↔
      (w = .established ∧ c = .established) ∧ g = .established ∧
      f .safe = .established ∧ f .effective = .established ∧ f .suitable = .established := by
  by_cases h : w = .established ∧ c = .established <;>
    simp only [contraceptiveGuidance, h] <;>
    simp [criteria, FactStatus.all, FactStatus.and_eq_established_iff]

theorem care_provider_limits (i w c g : FactStatus) (f : Field → Service → FactStatus)
    (k : Criterion → FactStatus) :
    (i ≠ .established → institutionServices.expected i f = .undetermined) ∧
    (¬ (w = .established ∧ c = .established) →
      contraceptiveGuidance.expected w c g k = .undetermined) := by
  constructor <;> intro h
  · simp [institutionServices, h]
  · simp only [contraceptiveGuidance, ite_eq_right h]

theorem service_and_suitability (s : FactStatus) :
    institutionServices.expected .established (fun _ _ => .established) = .established ∧
    contraceptiveGuidance.expected .established .established .established
      (fun | .suitable => s | _ => .established) = s := by
  cases s <;> exact ⟨rfl, rfl⟩

example (org : OrgRef) :
    nationalRefs.referent org = some org ∧ localRefs.referent org = some org := ⟨rfl, rfl⟩

example (p : LocalPlan) (b m o : FactStatus) :
    let g : Government := ⟨.unidentified, none⟩
    nationalPlan.expected g b m = .undetermined ∧
    localPlan.expected g p = .undetermined ∧
    implementation.expected g b m o = .undetermined := ⟨rfl, rfl, rfl⟩

example : institutionServices.expected .established
    (fun x y => if x = .planning ∧ y = .technical then .negated else .established) =
    .negated := rfl

-- 按原文次序核对每个模型的主引及全部辅引位置。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    let positions := fun r : Interpretation.Reading LawSource.SourceText =>
      (loc r.source, r.supporting.map fun x => loc x.source)
    [nationalActor.reading, nationalPlan.reading, localActor.reading, localPlan.reading,
     implementation.reading, focuses.reading, schemeContent.reading, communityFacilities.reading,
     familyCare.reading, fields.reading, services.reading, institutionServices.reading,
     criteria.reading, contraceptiveGuidance.reading].map positions =
    [((9,"1"), []), ((9,"1"), []), ((9,"2"), []), ((9,"2"), []),
     ((10,"1"), [(9,"1"), (9,"2")]), ((11,"1"), []), ((11,"1"), []), ((29,"1"), []),
     ((30,"1"), []), ((37,"1"), []), ((37,"1"), []), ((37,"1"), []),
     ((38,"1"), []), ((38,"1"), [])] := rfl

end CnLaw.Semantics.Administrative.PopulationDevelopment.PlanningAndCare
