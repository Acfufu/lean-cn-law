import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国专属经济区和大陆架法》第五条、第七条、第九条
1998-06-26 通过、公布并施行（第十六条）。全国目录编号 `cn_02_032`，权威版本 `"1998-06-26"`。
https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019568.shtml

同一主体、同一作业点分条判断。第五条第一款、第七条、第九条先看涉外主体与活动是否触发，
再核查各条明列的主管机关批准及守法要求；第五条第二款单独核验主管机关为确保专属经济区
生物资源不受过度开发危害而采取必要养护和管理措施的法定权限。
作业点可同时涉及专属经济区和大陆架。跨地点项目须分别输入，不能拼接事实。
-/

namespace CnLaw.Semantics.EEZContinentalShelf
open CnLaw CnLaw.Organization

/-- 各涉外审批条款共用的主体范围。其他主体仅排除本专题涉外审批的触发依据。 -/
@[legal_model, legal_non_action] inductive Actor where
  | internationalOrganization
  | foreignOrganization
  | foreignIndividual
  | other
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "排除非涉外列举主体并保留主体身份未核定状态"]
  Actor.other Actor.unknown

@[legal_model] def covered : Actor → FactStatus
  | .internationalOrganization | .foreignOrganization | .foreignIndividual => .established
  | .other => .negated
  | .unknown => .undetermined

/-- 区域指本次活动所涉的中国海域或资源所属区域。进入事实单独核定。
勘查、开发均专指自然资源，钻探包括非资源目的。 -/
@[legal_model] structure Facts where
  actor : Actor
  entersEEZ : FactStatus
  fishing : FactStatus
  eez : FactStatus
  shelf : FactStatus
  exploring : FactStatus
  developing : FactStatus
  drilling : FactStatus
  marineScience : FactStatus

/-- 每条分别输入覆盖该项活动的主管机关批准及守法情况。
条约、协定一栏表示全部适用要求的履行情况，适用范围不明时保留未定。 -/
@[legal_model] structure Evidence where
  approved : FactStatus
  domesticCompliance : FactStatus
  treatyCompliance : FactStatus

/-- 未触发、触发待定与已触发后的履行状态分开，未触发不授予许可。 -/
@[legal_auxiliary "区分条款未触发、触发待定与已触发后履行状态的三分支结果载体"]
inductive Review where
  | outside
  | unresolved
  | required (satisfied : FactStatus)
  deriving DecidableEq, Repr

@[legal_model] def review (trigger conditions : FactStatus) : Review :=
  match trigger with
  | .negated => .outside
  | .undetermined => .unresolved
  | .established => .required conditions

@[legal_model] def fishery (f : Facts) (e : Evidence) : Review :=
  review ((covered f.actor).and (f.entersEEZ.and f.fishing))
    ((e.approved.and e.domesticCompliance).and e.treatyCompliance)

@[legal_model] def fisheryModel : LegalModel (Facts → Evidence → Review) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 5) "1"
       "任何国际组织、外国的组织或者个人进入中华人民共和国的专属经济区从事渔业活动，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规及中华人民共和国与有关国家签订的条约、协定。"
     methods := [.literal]
     conclusion := "进入专属经济区从事渔业活动还须遵守中国与有关国家签订的条约、协定。主管机关批准与遵守中国法律、法规须并行满足。"
     scopeNote := "限国际组织、外国组织及外国个人，仅核对本款明列要求，不推定整体合法性。"
     assumptions := ["按同一作业点独立核查各活动，主体中的外国修饰组织和个人。"]
     externalFacts := ["主体身份、区域、主管机关批准范围及守法情况", "进入事实、渔业活动及相关条约和协定的适用与履行"] },
   fishery⟩

/-- 第五条第二款：主管机关针对专属经济区生物资源防止过度开发危害的养护管理措施输入。 -/
@[legal_model] structure BioConservationFacts where
  isCompetentAuthority : FactStatus
  inEEZ : FactStatus
  targetsBiologicalResources : FactStatus
  necessaryConservationManagementMeasure : FactStatus
  preventsOverexploitationHazard : FactStatus

@[legal_model] def bioConservationAuthority (c : BioConservationFacts) : FactStatus :=
  c.isCompetentAuthority.and
    (c.inEEZ.and
      (c.targetsBiologicalResources.and
        (c.necessaryConservationManagementMeasure.and c.preventsOverexploitationHazard)))

@[legal_model] def bioConservationModel : LegalModel (BioConservationFacts → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 5) "2"
    "中华人民共和国主管机关有权采取各种必要的养护和管理措施，确保专属经济区的生物资源不受过度开发的危害。").literalModel
    "中华人民共和国主管机关为确保专属经济区的生物资源不受过度开发危害，有权采取各种必要的养护和管理措施。"
    "客体限专属经济区的生物资源；非生物资源或超出专属经济区范围不适用本款。"
    bioConservationAuthority
    (externalFacts := ["实施主体是否为中华人民共和国主管机关、海域是否在专属经济区、对象是否为生物资源、措施是否属于确保不受过度开发危害的必要养护管理措施"])

@[legal_model] def resources (f : Facts) (e : Evidence) : Review :=
  let useResources := (f.eez.or f.shelf).and (f.exploring.or f.developing)
  review ((covered f.actor).and (useResources.or (f.shelf.and f.drilling)))
    (e.approved.and e.domesticCompliance)

@[legal_model] def resourcesModel : LegalModel (Facts → Evidence → Review) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 7) "1"
       "任何国际组织、外国的组织或者个人对中华人民共和国的专属经济区和大陆架的自然资源进行勘查、开发活动或者在中华人民共和国的大陆架上为任何目的进行钻探，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规。"
     methods := [.literal]
     conclusion := "任一区域的自然资源勘查或开发均可触发。大陆架钻探另成一支，不限目的。主管机关批准与遵守中国法律、法规须并行满足。"
     scopeNote := "限国际组织、外国组织及外国个人，仅核对本条明列要求，不推定整体合法性。"
     assumptions := ["按同一作业点独立核查各活动，主体中的外国修饰组织和个人。"]
     externalFacts := ["主体身份、区域、主管机关批准范围及守法情况", "资源归属、勘查、开发和钻探事实"] },
   resources⟩

@[legal_model] def research (f : Facts) (e : Evidence) : Review :=
  review ((covered f.actor).and ((f.eez.or f.shelf).and f.marineScience))
    (e.approved.and e.domesticCompliance)

@[legal_model] def researchModel : LegalModel (Facts → Evidence → Review) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 9) "1"
       "任何国际组织、外国的组织或者个人在中华人民共和国的专属经济区和大陆架进行海洋科学研究，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规。"
     methods := [.literal]
     conclusion := "在任一区域进行海洋科学研究即可触发，不要求同时开发资源。主管机关批准与遵守中国法律、法规须并行满足。"
     scopeNote := "限国际组织、外国组织及外国个人，仅核对本条明列要求，不推定整体合法性。"
     assumptions := ["按同一作业点独立核查各活动，主体中的外国修饰组织和个人。"]
     externalFacts := ["主体身份、区域、主管机关批准范围及守法情况", "海洋科学研究的定性"] },
   research⟩

/-- 三条的主体列举相同，保留身份未核定的情形。 -/
@[legal_model] def actorModel : LegalModel (Actor → FactStatus) :=
  ⟨{ source := fisheryModel.reading.source
     methods := [.literal]
     conclusion := "列举主体包括国际组织、外国组织和外国个人。"
     supporting := [⟨resourcesModel.reading.source, .relatedProvision, "资源活动和钻探的主体范围。"⟩,
                    ⟨researchModel.reading.source, .relatedProvision, "海洋科研的主体范围。"⟩]
     scopeNote := "限本法三条，不推断其他主体在其他规定下的义务。"
     assumptions := ["将外国的理解为同时限定组织和个人。"]
     externalFacts := ["组织性质、个人国籍及身份认定"] },
   covered⟩

@[legal_model] def actorListedModel : LegalModel (List Actor) :=
  actorModel.withExpected
    [.internationalOrganization, .foreignOrganization, .foreignIndividual]
    (conclusion := "涉外审批明列三类主体：国际组织、外国的组织、外国个人。")
    (scopeNote := "仅绑定原文明列的三类涉外主体，不含范围外或未定状态。")

@[legal_model] def actorListedMapping : LegalModel.EnumerationMapping actorListedModel :=
  actorListedModel.mapAtoms
    [("国际组织", .internationalOrganization),
     ("外国的组织", .foreignOrganization),
     ("个人", .foreignIndividual)]

@[legal_model] def reviewModel : LegalModel (FactStatus → FactStatus → Review) :=
  ⟨{ source := fisheryModel.reading.source
     methods := [.literal]
     conclusion := "必须经批准并守法分别涉及义务的触发与履行，未履行不能消灭触发依据。"
     supporting := [⟨resourcesModel.reading.source, .relatedProvision, "资源活动和钻探的批准及守法要求。"⟩,
                    ⟨researchModel.reading.source, .relatedProvision, "海洋科研的批准及守法要求。"⟩]
     scopeNote := "只判断各条所列义务，不判断处罚。"
     assumptions := ["触发依据未定时暂不评价履行。"]
     externalFacts := ["各条触发事实和履行证据"] },
   review⟩

private theorem required_iff (t c s : FactStatus) :
    review t c = .required s ↔ t = .established ∧ c = s := by
  cases t <;> simp [review]

/-- 即使批准材料齐全，触发事实待核也不能据此给出履行结论。 -/
theorem review_bounds (t c : FactStatus) :
    (review t c = .outside ↔ t = .negated) ∧
    (review t c = .unresolved ↔ t = .undetermined) := by
  cases t <;> simp [review]

theorem actor_iff (a : Actor) :
    covered a = .established ↔
      a = .internationalOrganization ∨ a = .foreignOrganization ∨ a = .foreignIndividual := by
  cases a <;> decide

/-- 仅获批准且遵守国内法，尚不足以证明第五条第一款的全部要求均满足。 -/
theorem fishery_satisfied_iff (f : Facts) (e : Evidence) :
    fishery f e = .required .established ↔
      covered f.actor = .established ∧ f.entersEEZ = .established ∧
      f.fishing = .established ∧ e.approved = .established ∧
      e.domesticCompliance = .established ∧ e.treatyCompliance = .established := by
  simp only [fishery, required_iff, FactStatus.and_eq_established_iff, and_assoc]

/-- 第五条第一款已触发后履行否定的完整充要条件：批准、遵守国内法律法规或遵守有关条约协定任一否定即违反。 -/
theorem fishery_unsatisfied_iff (f : Facts) (e : Evidence) :
    fishery f e = .required .negated ↔
      covered f.actor = .established ∧ f.entersEEZ = .established ∧
      f.fishing = .established ∧
      (e.approved = .negated ∨ e.domesticCompliance = .negated ∨ e.treatyCompliance = .negated) := by
  simp only [fishery, required_iff, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

/-- 第五条第二款：主管机关生物资源养护管理措施权限成立与否定的三值完整刻画。 -/
theorem bioConservation_iff (c : BioConservationFacts) :
    (bioConservationModel.expected c = .established ↔
      c.isCompetentAuthority = .established ∧
      c.inEEZ = .established ∧
      c.targetsBiologicalResources = .established ∧
      c.necessaryConservationManagementMeasure = .established ∧
      c.preventsOverexploitationHazard = .established) ∧
    (bioConservationModel.expected c = .negated ↔
      c.isCompetentAuthority = .negated ∨
      c.inEEZ = .negated ∨
      c.targetsBiologicalResources = .negated ∨
      c.necessaryConservationManagementMeasure = .negated ∨
      c.preventsOverexploitationHazard = .negated) := by
  constructor
  · change bioConservationAuthority c = .established ↔ _
    simp [bioConservationAuthority, FactStatus.and_eq_established_iff]
  · change bioConservationAuthority c = .negated ↔ _
    simp [bioConservationAuthority, FactStatus.and_eq_negated_iff]

/-- 第五条第二款客体边界：非生物资源不适用本款防止生物资源过度开发危害的养护管理授权。 -/
theorem bioConservation_non_biological_excluded
    (auth eez nec prev : FactStatus) :
    bioConservationModel.expected ⟨auth, eez, .negated, nec, prev⟩ = .negated := by
  cases auth <;> cases eez <;> cases nec <;> cases prev <;> rfl

/-- 第七条的两条路径可独立成立，保留包括未定在内的全部履行结果。 -/
theorem resources_required_iff (f : Facts) (e : Evidence) (s : FactStatus) :
    resources f e = .required s ↔
      covered f.actor = .established ∧
      (((f.eez = .established ∨ f.shelf = .established) ∧
        (f.exploring = .established ∨ f.developing = .established)) ∨
        (f.shelf = .established ∧ f.drilling = .established)) ∧
      e.approved.and e.domesticCompliance = s := by
  simp only [resources, required_iff, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, and_assoc]

/-- 任一适用区域即可。科研的明列要求不以渔业条约履行状态为条件。 -/
theorem research_satisfied_iff (f : Facts) (e : Evidence) :
    research f e = .required .established ↔
      covered f.actor = .established ∧
      (f.eez = .established ∨ f.shelf = .established) ∧
      f.marineScience = .established ∧ e.approved = .established ∧
      e.domesticCompliance = .established := by
  simp only [research, required_iff, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, and_assoc]

/-- 第九条已触发后履行否定的完整充要条件：欠缺主管机关批准或违反中国法律法规任一即不满足。 -/
theorem research_unsatisfied_iff (f : Facts) (e : Evidence) :
    research f e = .required .negated ↔
      covered f.actor = .established ∧
      (f.eez = .established ∨ f.shelf = .established) ∧
      f.marineScience = .established ∧
      (e.approved = .negated ∨ e.domesticCompliance = .negated) := by
  simp only [research, required_iff, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_negated_iff, and_assoc]

/-- 大陆架科研钻探同时触发两条。各自的批准范围与履行情况分别核查。 -/
theorem scientific_drilling (f : Facts) (d r : Evidence)
    (a : covered f.actor = .established) (h : f.shelf = .established)
    (hd : f.drilling = .established) (hr : f.marineScience = .established) :
    resources f d = .required (d.approved.and d.domesticCompliance) ∧
    research f r = .required (r.approved.and r.domesticCompliance) := by
  rw [resources_required_iff, research, required_iff]
  exact ⟨⟨a, Or.inr ⟨h, hd⟩, rfl⟩,
    ⟨(FactStatus.and_eq_established_iff ..).2 ⟨a,
      (FactStatus.and_eq_established_iff ..).2
        ⟨(FactStatus.or_eq_established_iff ..).2 (Or.inr h), hr⟩⟩, rfl⟩⟩

/- 合成对照。其余事实保持不变，分别调整条约履行、区域、批准或主体。 -/
section
open FactStatus

example : let f : Facts := ⟨.foreignIndividual, established, established, established,
    negated, negated, negated, negated, negated⟩
  fishery f ⟨established, established, negated⟩ = .required negated ∧
  fishery f ⟨established, established, undetermined⟩ = .required undetermined ∧
  fishery f ⟨established, established, established⟩ = .required established ∧
  fishery { f with entersEEZ := negated } ⟨established, established, established⟩ =
    .outside := by decide

example : let f : Facts := ⟨.internationalOrganization, negated, negated, negated,
    established, negated, negated, established, established⟩
  let e : Evidence := ⟨established, established, undetermined⟩
  resources f e = .required established ∧
  resources { f with shelf := negated } e = .outside ∧
  resources { f with shelf := undetermined } e = .unresolved ∧
  research f { e with approved := negated } = .required negated ∧
  research { f with actor := .other } e = .outside ∧
  research { f with actor := .unknown } e = .unresolved := by decide

example :
  bioConservationModel.expected ⟨established, established, established, established, established⟩ = established ∧
  bioConservationModel.expected ⟨established, established, undetermined, established, established⟩ = undetermined ∧
  bioConservationModel.expected ⟨established, established, negated, undetermined, established⟩ = negated := by
  decide

end

/-! ## 同点多项作业的批准范围
按已经核定的批准范围逐项检索。索引指向本次具体作业，不能以同类异地文书顶替。
同一有效批准可以覆盖多个索引。未查全与已查全而无覆盖分开处理。 -/

/-- 批准证据的范围栏位，记录文书所及的具体事项。 -/
@[legal_model, legal_non_action]
inductive ScopeKey where
  | fisheryEntry | exploration | development | drilling | research
  deriving DecidableEq, Repr

/-- 栏位只索引批准范围，触发所需的主体、地域与活动仍由各款规则核查。 -/
@[legal_model] def fisheryScopeModel : LegalModel (List ScopeKey) :=
  fisheryModel.withExpected [.fisheryEntry]
    (conclusion := "第五条第一款核对进入专属经济区从事渔业活动的批准范围。")

@[legal_model] def fisheryScopeMapping : LegalModel.EnumerationMapping fisheryScopeModel :=
  fisheryScopeModel.mapAtoms [("进入中华人民共和国的专属经济区从事渔业活动", .fisheryEntry)]

@[legal_model] def resourceScopeModel : LegalModel (List ScopeKey) :=
  resourcesModel.withExpected [.exploration, .development, .drilling]
    (conclusion := "第七条分别核对自然资源勘查、开发及大陆架上任何目的钻探的批准范围。")

@[legal_model] def resourceScopeMapping : LegalModel.EnumerationMapping resourceScopeModel :=
  resourceScopeModel.mapAtoms [("勘查", .exploration), ("开发", .development),
    ("在中华人民共和国的大陆架上为任何目的进行钻探", .drilling)]

@[legal_model] def researchScopeModel : LegalModel (List ScopeKey) :=
  researchModel.withExpected [.research]
    (conclusion := "第九条核对海洋科学研究的批准范围。")

@[legal_model] def researchScopeMapping : LegalModel.EnumerationMapping researchScopeModel :=
  researchScopeModel.mapAtoms [("进行海洋科学研究", .research)]

-- 原文出现性由 Conformance 核对，以下逐一固定各词项的批准范围。
example : fisheryScopeMapping.entries =
    [("进入中华人民共和国的专属经济区从事渔业活动", [.fisheryEntry])] := rfl
example : resourceScopeMapping.entries =
    [("勘查", [.exploration]), ("开发", [.development]),
     ("在中华人民共和国的大陆架上为任何目的进行钻探", [.drilling])] := rfl
example : researchScopeMapping.entries =
    [("进行海洋科学研究", [.research])] := rfl

/-- 每行代表一份批文对每项具体作业的覆盖认定，允许范围待定。
exhaustive 为真仅表示已经查全相关文书，不表示每份文书的范围已查明。 -/
@[legal_model] structure PermitFile where
  documents : List (ScopeKey → FactStatus)
  exhaustive : Bool

@[legal_model] def PermitFile.coverage (p : PermitFile) (k : ScopeKey) : FactStatus :=
  FactStatus.any ((if p.exhaustive then .negated else .undetermined) ::
    p.documents.map (fun d => d k))

/-- 第七条为主出处。分别审查勘查、开发和钻探时，只隔离同条其余作业，
不改变地点、主体或所查活动的认定。第五、九条仍调用各自的触发及履行规则。 -/
@[legal_model] def scopeReviewModel :
    LegalModel (Facts → PermitFile → (ScopeKey → FactStatus) → FactStatus → ScopeKey → Review) :=
  ⟨{ source := resourcesModel.reading.source
     supporting := [⟨fisheryModel.reading.source, .relatedProvision, "第五条第一款的渔业批准与条约要求。"⟩,
       ⟨researchModel.reading.source, .relatedProvision, "第九条的科研批准与守法要求。"⟩]
     methods := [.literal]
     conclusion := "批准按实际覆盖的作业核查。已触发的一项欠缺批准，不因另一项获批而满足。"
     scopeNote := "仅分项核查明列要求，不推定批文数量、发证程序或整体合法性。第五条第二款权限独立。"
     assumptions := ["各项限同一主体同一作业点，每份文书的效力与范围由外部核定。"]
     externalFacts := ["具体作业、主体与区域", "主管机关批准范围和文书是否查全", "各项国内法及渔业条约协定履行"] },
   fun f p domestic treaty k =>
     let e : Evidence := ⟨p.coverage k, domestic k, treaty⟩
     match k with
     | .fisheryEntry => fishery f e
     | .exploration => resources { f with developing := .negated, drilling := .negated } e
     | .development => resources { f with exploring := .negated, drilling := .negated } e
     | .drilling => resources { f with exploring := .negated, developing := .negated } e
     | .research => research f e⟩

section
open FactStatus

private theorem found_iff (p : PermitFile) (k : ScopeKey) :
    p.coverage k = established ↔ ∃ d ∈ p.documents, d k = established := by
  cases h : p.exhaustive <;>
    simp [PermitFile.coverage, h, any_eq_established_iff]

private theorem absent_iff (p : PermitFile) (k : ScopeKey) :
    p.coverage k = negated ↔ p.exhaustive = true ∧ ∀ d ∈ p.documents, d k = negated := by
  cases h : p.exhaustive <;>
    simp [PermitFile.coverage, h, any_eq_negated_iff]

variable (f : Facts) (p : PermitFile) (c : ScopeKey → FactStatus) (t : FactStatus)

/-- 对任一栏位，按其自身的活动和区域判断触发，再按该项批准及守法情况判断履行。 -/
theorem scope_review_eq (k : ScopeKey) :
    scopeReviewModel.expected f p c t k =
      let activity := match k with
        | .fisheryEntry => f.entersEEZ.and f.fishing
        | .exploration => (f.eez.or f.shelf).and f.exploring
        | .development => (f.eez.or f.shelf).and f.developing
        | .drilling => f.shelf.and f.drilling
        | .research => (f.eez.or f.shelf).and f.marineScience
      let conditions := (p.coverage k).and (c k)
      review ((covered f.actor).and activity)
        (if k = .fisheryEntry then conditions.and t else conditions) := by
  cases k <;> simp [scopeReviewModel, fishery, resources, research, and_negated,
    or_negated, negated_or]

/-- 即使渔业批准范围已查明，相关条约协定仍须单独核对。 -/
theorem fishery_file_iff :
    scopeReviewModel.expected f p c t .fisheryEntry = .required established ↔
      covered f.actor = established ∧ f.entersEEZ = established ∧ f.fishing = established ∧
      (∃ d ∈ p.documents, d .fisheryEntry = established) ∧ c .fisheryEntry = established ∧
      t = established := by
  simp only [scopeReviewModel, fishery_satisfied_iff, found_iff]

/-- 同时勘查和开发时，允许同一文书或不同文书分别覆盖两项。 -/
theorem resource_pair_iff :
    (scopeReviewModel.expected f p c t .exploration = .required established ∧
     scopeReviewModel.expected f p c t .development = .required established) ↔
      covered f.actor = established ∧ (f.eez = established ∨ f.shelf = established) ∧
      f.exploring = established ∧ f.developing = established ∧
      (∃ d ∈ p.documents, d .exploration = established) ∧
      (∃ d ∈ p.documents, d .development = established) ∧
      c .exploration = established ∧ c .development = established := by
  simp [scopeReviewModel, resources_required_iff, and_eq_established_iff, found_iff]
  grind

/-- 大陆架钻探的欠批须查全且逐份排除。违反国内法可独立导致不满足。 -/
theorem drilling_failure_iff :
    scopeReviewModel.expected f p c t .drilling = .required negated ↔
      covered f.actor = established ∧ f.shelf = established ∧ f.drilling = established ∧
      ((p.exhaustive = true ∧ ∀ d ∈ p.documents, d .drilling = negated) ∨
        c .drilling = negated) := by
  simp [scopeReviewModel, resources_required_iff, and_eq_negated_iff, absent_iff, and_assoc]

/-- 科研守法已确认时，没有肯定覆盖且案卷未齐或某份范围待核，才保留履行待核。 -/
theorem research_pending_iff (hc : c .research = established) :
    scopeReviewModel.expected f p c t .research = .required undetermined ↔
      covered f.actor = established ∧ (f.eez = established ∨ f.shelf = established) ∧
      f.marineScience = established ∧ (∀ d ∈ p.documents, d .research ≠ established) ∧
      (p.exhaustive = false ∨ ∃ d ∈ p.documents, d .research = undetermined) := by
  cases h : p.exhaustive <;>
    simp [scopeReviewModel, research, required_iff, hc, and_established, and_eq_established_iff,
      or_eq_established_iff, PermitFile.coverage, h, any_eq_undetermined_iff, and_assoc]

/-- 同份兼批与分份批准均可。重复提交勘查批文不能填补开发缺项。 -/
example :
    let site : Facts := ⟨.foreignOrganization, negated, negated, negated,
      established, established, established, negated, negated⟩
    let onlyExplore : ScopeKey → FactStatus := fun k =>
      if k = .exploration then established else negated
    let onlyDevelop : ScopeKey → FactStatus := fun k =>
      if k = .development then established else negated
    let joint := fun k => (onlyExplore k).or (onlyDevelop k)
    let check := fun docs => scopeReviewModel.expected site ⟨docs, true⟩
      (fun _ => established) negated
    check [joint] .exploration = .required established ∧
    check [joint] .development = .required established ∧
    check [onlyExplore, onlyDevelop] .exploration = .required established ∧
    check [onlyExplore, onlyDevelop] .development = .required established ∧
    check [onlyExplore, onlyExplore] .development = .required negated := by decide

/-- 科研钻探中，科研批准不能代替钻探批准。触发不明与已触发而履行待核有别。 -/
example :
    let site : Facts := ⟨.internationalOrganization, negated, negated, negated,
      established, negated, negated, established, established⟩
    let science : ScopeKey → FactStatus := fun k =>
      if k = .research then established else negated
    let check := fun f p law => scopeReviewModel.expected f p (fun _ => law) undetermined
    check site ⟨[fun _ => established], true⟩ established .research = .required established ∧
    check site ⟨[fun _ => established], true⟩ established .drilling = .required established ∧
    check site ⟨[science], false⟩ established .research = .required established ∧
    check site ⟨[science], false⟩ established .drilling = .required undetermined ∧
    check site ⟨[science], true⟩ established .drilling = .required negated ∧
    check site ⟨[science], false⟩ negated .drilling = .required negated ∧
    check site ⟨[fun _ => undetermined], true⟩ established .research = .required undetermined ∧
    check { site with shelf := undetermined } ⟨[], true⟩ established .drilling = .unresolved ∧
    check { site with shelf := negated, eez := established } ⟨[], true⟩ established
      .drilling = .outside := by decide

/-- 同点渔业兼科研时，条约待核只影响第五条第一款的履行结论。 -/
example :
    let site : Facts := ⟨.foreignIndividual, established, established, established,
      negated, negated, negated, negated, established⟩
    let check := scopeReviewModel.expected site ⟨[fun _ => established], true⟩
      (fun _ => established) undetermined
    check .fisheryEntry = .required undetermined ∧
    check .research = .required established := by decide

end

/-! ## 逐条机器核验投影（第5条第1—2款、第7条、第9条） -/

@[legal_model, legal_non_action] inductive ApprovalNormClause where
  | art5p1FisheryApproval
  | art5p2BioConservation
  | art7p1ResourcesAndDrillingApproval
  | art9p1MarineResearchApproval
  deriving DecidableEq, Repr

@[legal_model] def art5p1NormModel : LegalModel (List ApprovalNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 5) "1"
    "任何国际组织、外国的组织或者个人进入中华人民共和国的专属经济区从事渔业活动，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规及中华人民共和国与有关国家签订的条约、协定。").literalModel
    "国际组织、外国组织或个人进入专属经济区从事渔业活动须经中国主管机关批准并遵守中国法律法规及有关条约协定。"
    "仅核对第5条第1款抽取记录。"
    [.art5p1FisheryApproval]

@[legal_model] def art5p1NormMapping : LegalModel.EnumerationMapping art5p1NormModel :=
  art5p1NormModel.mapSingleExplicit
    "任何国际组织、外国的组织或者个人进入中华人民共和国的专属经济区从事渔业活动，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规及中华人民共和国与有关国家签订的条约、协定"
    [.art5p1FisheryApproval]

@[norm_projection] def art5p1NormProjection : LegalModel.EnumerationProjection art5p1NormModel :=
  art5p1NormMapping.statement .duty "任何国际组织、外国的组织或者个人"
    (decode := art5p1NormMapping.decodeExact
      "进入专属经济区从事渔业活动必须经主管机关批准，并遵守法律、法规及条约、协定"
      "任何国际组织、外国的组织或者个人进入中华人民共和国的专属经济区从事渔业活动，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规及中华人民共和国与有关国家签订的条约、协定")
    (prerequisites := ["进入专属经济区从事渔业活动"])
    (territorialScope := some "专属经济区")

@[legal_model] def art5p2NormModel : LegalModel (List ApprovalNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 5) "2"
    "中华人民共和国主管机关有权采取各种必要的养护和管理措施，确保专属经济区的生物资源不受过度开发的危害。").literalModel
    "中国主管机关有权采取各种必要的养护和管理措施，确保专属经济区生物资源不受过度开发危害。"
    "仅核对第5条第2款抽取记录。"
    [.art5p2BioConservation]

@[legal_model] def art5p2NormMapping : LegalModel.EnumerationMapping art5p2NormModel :=
  art5p2NormModel.mapSingleExplicit
    "中华人民共和国主管机关有权采取各种必要的养护和管理措施，确保专属经济区的生物资源不受过度开发的危害"
    [.art5p2BioConservation]

@[norm_projection] def art5p2NormProjection : LegalModel.EnumerationProjection art5p2NormModel :=
  art5p2NormMapping.statement .authority "中华人民共和国主管机关"
    (decode := art5p2NormMapping.decodeExact
      "有权采取各种必要的养护和管理措施，确保生物资源不受过度开发危害"
      "中华人民共和国主管机关有权采取各种必要的养护和管理措施，确保专属经济区的生物资源不受过度开发的危害")
    (territorialScope := some "专属经济区")

@[legal_model] def art7p1NormModel : LegalModel (List ApprovalNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 7) "1"
    "任何国际组织、外国的组织或者个人对中华人民共和国的专属经济区和大陆架的自然资源进行勘查、开发活动或者在中华人民共和国的大陆架上为任何目的进行钻探，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规。").literalModel
    "国际组织、外国组织或个人勘查开发专属经济区和大陆架自然资源或在大陆架为任何目的钻探须经主管机关批准并遵守中国法律法规。"
    "仅核对第7条抽取记录。"
    [.art7p1ResourcesAndDrillingApproval]

@[legal_model] def art7p1NormMapping : LegalModel.EnumerationMapping art7p1NormModel :=
  art7p1NormModel.mapSingleExplicit
    "任何国际组织、外国的组织或者个人对中华人民共和国的专属经济区和大陆架的自然资源进行勘查、开发活动或者在中华人民共和国的大陆架上为任何目的进行钻探，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规"
    [.art7p1ResourcesAndDrillingApproval]

@[norm_projection] def art7p1NormProjection : LegalModel.EnumerationProjection art7p1NormModel :=
  art7p1NormMapping.statement .duty "任何国际组织、外国的组织或者个人"
    (decode := art7p1NormMapping.decodeExact
      "对专属经济区和大陆架的自然资源进行勘查、开发活动或在大陆架上为任何目的进行钻探，必须经主管机关批准，并遵守法律、法规"
      "任何国际组织、外国的组织或者个人对中华人民共和国的专属经济区和大陆架的自然资源进行勘查、开发活动或者在中华人民共和国的大陆架上为任何目的进行钻探，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规")
    (prerequisites := ["对自然资源进行勘查、开发活动或在大陆架上为任何目的进行钻探"])
    (territorialScope := some "专属经济区和大陆架")

@[legal_model] def art9p1NormModel : LegalModel (List ApprovalNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_032", "1998-06-26"⟩ (.ordinary 9) "1"
    "任何国际组织、外国的组织或者个人在中华人民共和国的专属经济区和大陆架进行海洋科学研究，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规。").literalModel
    "国际组织、外国组织或个人在专属经济区和大陆架进行海洋科学研究须经主管机关批准并遵守中国法律法规。"
    "仅核对第9条抽取记录。"
    [.art9p1MarineResearchApproval]

@[legal_model] def art9p1NormMapping : LegalModel.EnumerationMapping art9p1NormModel :=
  art9p1NormModel.mapSingleExplicit
    "任何国际组织、外国的组织或者个人在中华人民共和国的专属经济区和大陆架进行海洋科学研究，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规"
    [.art9p1MarineResearchApproval]

@[norm_projection] def art9p1NormProjection : LegalModel.EnumerationProjection art9p1NormModel :=
  art9p1NormMapping.statement .duty "任何国际组织、外国的组织或者个人"
    (decode := art9p1NormMapping.decodeExact
      "在专属经济区和大陆架进行海洋科学研究，必须经主管机关批准，并遵守法律、法规"
      "任何国际组织、外国的组织或者个人在中华人民共和国的专属经济区和大陆架进行海洋科学研究，必须经中华人民共和国主管机关批准，并遵守中华人民共和国的法律、法规")
    (prerequisites := ["进行海洋科学研究"])
    (territorialScope := some "专属经济区和大陆架")

end CnLaw.Semantics.EEZContinentalShelf
