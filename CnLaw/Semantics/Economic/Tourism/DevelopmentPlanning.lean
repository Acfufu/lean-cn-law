import CnLaw.Semantics.Economic.Tourism.ScenicEntry
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Establishment

/-!
# 《中华人民共和国旅游法》发展规划与地方职责
2018-10-26 第二次修正并施行。https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202105/t20210526_924763.html
第18条第2款和第25条第2款共用县级界限。第19、20条分别查两种编制方向。
第21条末句与第22条分查主管部门和政府的履行情况。只复用行政层级分类。
-/
namespace CnLaw.Semantics.Tourism.DevelopmentPlanning
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (Level)

/-- 仅在主体核实时评价所问事项。否认主体身份也不能据此认定事项已经履行。 -/
@[legal_model] def verifiedActor (actor result : FactStatus) : FactStatus :=
  if actor = .established then result else .undetermined

/-- 单独记录县级以上这一条件。 -/
@[legal_model] def countyThreshold : Option Level → FactStatus
  | some .belowCounty => .negated
  | some .county | some .aboveCounty => .established
  | none => .undetermined

@[legal_model] def specialPlan :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 18 "2"
        "根据旅游发展规划，县级以上地方人民政府可以编制重点旅游资源开发利用的专项规划，对特定区域内的旅游项目、设施和服务功能配套提出专门要求。"
     methods := [.literal]
     conclusion := "地方政府须达到县级，依据旅游发展规划且对象为重点旅游资源开发利用，才落入本款编制授权。"
     scopeNote := "只核专项规划编制权限，不判必须编制或具体要求是否妥当。"
     externalFacts := ["地方政府身份、层级、规划依据及专项对象。"] },
   fun gov level basis key =>
     verifiedActor gov ((countyThreshold level).and (basis.and key))⟩

theorem tourism_special_authority (g b k : FactStatus) (l : Option Level) :
    specialPlan.expected g l b k =
      if g ≠ .established then .undetermined
      else if l = some .belowCounty ∨ b = .negated ∨ k = .negated then .negated
      else if l ≠ none ∧ b = .established ∧ k = .established then .established
      else .undetermined := by
  cases l with
  | none => cases g <;> cases b <;> cases k <;> decide
  | some l => cases l <;> cases g <;> cases b <;> cases k <;> decide

/-- 末类合并表示该分句所指其余资源规划，内部逐项查证后才可报齐。 -/
@[legal_model, legal_non_action] inductive Plan where
  | land | urbanRural | environment | resources
  deriving DecidableEq

@[legal_model] def relatedPlans :
    LegalModel (List Plan) :=
  ⟨{ source := ScenicEntry.family.source .v2018 19 "1"
        "旅游发展规划应当与土地利用总体规划、城乡规划、环境保护规划以及其他自然资源和文物等人文资源的保护和利用规划相衔接。"
     methods := [.literal]
     conclusion := "前三类及末尾资源保护利用规划均须衔接。"
     scopeNote := "末类保留文物等人文资源的开放范围。" },
   [.land, .urbanRural, .environment, .resources]⟩

@[legal_model] def relatedMap : LegalModel.EnumerationMapping relatedPlans where
  entries := [("土地利用总体规划", [.land]), ("城乡规划", [.urbanRural]),
    ("环境保护规划", [.environment]), ("其他自然资源和文物等人文资源的保护和利用规划", [.resources])]

@[legal_model] def alignment :
    LegalModel ((Plan → FactStatus) → FactStatus) :=
  ⟨{ source := relatedPlans.reading.source
     methods := [.literal]
     conclusion := "按类别合取衔接结果，单一否定足以否定全部衔接。"
     scopeNote := "限旅游发展规划，不推定相反方向也已考虑旅游需求。"
     externalFacts := ["每类所涉规划的衔接情况，适用范围不明时待核。"] },
   fun linked => FactStatus.all (relatedPlans.expected.map linked)⟩

theorem tourism_alignment_complete (f : Plan → FactStatus) :
    alignment.expected f = .established ↔ ∀ p, f p = .established := by
  change FactStatus.all [f .land, f .urbanRural, f .environment, f .resources] = _ ↔ _
  rw [FactStatus.all_eq_established_iff]
  constructor
  · intro h p
    cases p <;> apply h <;> simp
  · intro h x hx
    simp [h] at hx
    exact hx

theorem tourism_alignment_failed (f : Plan → FactStatus) :
    alignment.expected f = .negated ↔ ∃ p, f p = .negated := by
  have h : (∃ p, f p = .negated) ↔ f .land = .negated ∨ f .urbanRural = .negated ∨
      f .environment = .negated ∨ f .resources = .negated := by
    constructor
    · rintro ⟨p, hp⟩
      cases p <;> simp [hp]
    · rintro (h | h | h | h)
      · exact ⟨.land, h⟩
      · exact ⟨.urbanRural, h⟩
      · exact ⟨.environment, h⟩
      · exact ⟨.resources, h⟩
  rw [h]
  change FactStatus.all [f .land, f .urbanRural, f .environment, f .resources] = _ ↔ _
  cases f .land <;> cases f .urbanRural <;> cases f .environment <;> cases f .resources <;> decide

@[legal_model] def spatialPlans :
    LegalModel (List Plan) :=
  ⟨{ source := ScenicEntry.family.source .v2018 20 "1"
        "各级人民政府编制土地利用总体规划、城乡规划，应当充分考虑相关旅游项目、设施的空间布局和建设用地要求。"
     methods := [.literal]
     conclusion := "首句只列两类编制对象。"
     scopeNote := "不从第19条反推其他规划也在此列。" },
   [.land, .urbanRural]⟩

@[legal_model] def spatialMap : LegalModel.EnumerationMapping spatialPlans where
  entries := [("土地利用总体规划", [.land]), ("城乡规划", [.urbanRural])]

@[legal_model] def consideration :
    LegalModel (FactStatus → Plan → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := spatialPlans.reading.source
     methods := [.literal]
     conclusion := "政府编制所列任一规划时，空间布局和建设用地要求均须充分考虑。"
     scopeNote := "核首句履行，其他规划不在本判断内。"
     externalFacts := ["各级人民政府编制身份、规划种类、对相关旅游项目和设施两方面的考虑程度。"] },
   fun gov p layout land =>
     if p ∈ spatialPlans.expected then verifiedActor gov (layout.and land) else .undetermined⟩

theorem tourism_spatial_review (g a b : FactStatus) (p : Plan) :
    consideration.expected g p a b =
      if g = .established ∧ (p = .land ∨ p = .urbanRural) then
        if a = .negated ∨ b = .negated then .negated
        else if a = .established ∧ b = .established then .established else .undetermined
      else .undetermined := by
  cases p <;> cases g <;> cases a <;> cases b <;> decide

theorem tourism_planning_directions (g a b : FactStatus) :
    alignment.expected (fun p => if p = .environment then .negated else .established) = .negated ∧
    consideration.expected g .environment a b = .undetermined := by
  exact ⟨rfl, rfl⟩

@[legal_model] def oversight :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 21 "1"
        "有关主管部门应当加强对资源保护和旅游利用状况的监督检查。"
     methods := [.literal]
     conclusion := "分别核主管部门是否加强两方面监督检查。"
     scopeNote := "不评价资源利用者自身是否合法。"
     externalFacts := ["有关主管部门身份、资源保护和旅游利用两方面是否分别加强监督检查。"] },
   fun agency protection use =>
     (verifiedActor agency protection, verifiedActor agency use)⟩

theorem tourism_inspection_tracks (g a b : FactStatus) :
    oversight.expected g a b =
      if g = .established then (a, b) else (.undetermined, .undetermined) := by
  cases g <;> rfl

@[legal_model] def evaluation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 22 "1"
        "各级人民政府应当组织对本级政府编制的旅游发展规划的执行情况进行评估，并向社会公布。"
     methods := [.literal]
     conclusion := "本级政府编制的旅游发展规划，组织评估执行情况与向社会公布分别核实。"
     scopeNote := "公布指公布该执行情况的评估信息，不推定公布即已履行组织职责。"
     externalFacts := ["政府身份、本级编制、组织评估及向社会公布。"] },
   fun gov own assessed published =>
     let actor := gov.and own
     (verifiedActor actor assessed, verifiedActor actor published)⟩

theorem tourism_own_plan_review (g own a b : FactStatus) :
    evaluation.expected g own a b =
      if g = .established ∧ own = .established then (a, b)
      else (.undetermined, .undetermined) := by
  cases g <;> cases own <;> rfl

@[legal_model] def promotion :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 25 "2"
        "县级以上地方人民政府统筹组织本地的旅游形象推广工作。"
     methods := [.literal]
     conclusion := "本地旅游形象推广由县级以上地方政府统筹组织，分别核职责范围与履行。"
     scopeNote := "不评价国家境外推广。范围未成立时履行待核。"
     externalFacts := ["地方政府身份、层级、推广是否属本地、是否统筹组织。"] },
   fun gov level localImage organized =>
     let duty := verifiedActor gov ((countyThreshold level).and localImage)
     (duty, verifiedActor duty organized)⟩

theorem tourism_local_image (g i o : FactStatus) (l : Option Level) :
    promotion.expected g l i o =
      if g ≠ .established then (.undetermined, .undetermined)
      else if l = some .belowCounty ∨ i = .negated then (.negated, .undetermined)
      else if l ≠ none ∧ i = .established then (.established, o)
      else (.undetermined, .undetermined) := by
  cases l with
  | none => cases g <;> cases i <;> rfl
  | some l => cases l <;> cases g <;> cases i <;> rfl

/-- 县级以下仍须评估和公布本级规划，不能套用另两款的门槛。 -/
theorem tourism_below_county_review (a p : FactStatus) :
    specialPlan.expected .established (some .belowCounty) .established .established = .negated ∧
    (promotion.expected .established (some .belowCounty) .established p).1 = .negated ∧
    evaluation.expected .established .established a p = (a, p) := by
  exact ⟨rfl, rfl, rfl⟩

example : evaluation.expected .established .established .established .negated =
    (.established, .negated) := rfl

example : specialPlan.expected .established (some .county) .established .established =
    .established := rfl

example :
    [specialPlan.reading,
     relatedPlans.reading,
     alignment.reading,
     spatialPlans.reading,
     consideration.reading,
     oversight.reading,
     evaluation.reading,
     promotion.reading].map (fun r =>
      let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
      (pos r.source, r.supporting.map fun s => pos s.source)) =
    [((18, "2"), []),
     ((19, "1"), []),
     ((19, "1"), []),
     ((20, "1"), []),
     ((20, "1"), []),
     ((21, "1"), []),
     ((22, "1"), []),
     ((25, "2"), [])] := rfl

end CnLaw.Semantics.Tourism.DevelopmentPlanning
