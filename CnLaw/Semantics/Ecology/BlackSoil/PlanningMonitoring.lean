import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Establishment

/-!
# 《中华人民共和国黑土地保护法》调查监测、质量提升和建设资金
2022-06-24 通过，2022-08-01 施行。2026-11-06 修改的第10条不在本专题。
https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019525.shtml

第9条查调查与监测，第12至14条查工程、农艺及防护林，第16、22条查县级计划与资金。
Level 仅借用县级上下的划分。各项层级均指已核实的相应主体，主体错误、层级不明或
记录冲突传 none。事实缺证或矛盾传未定。只核指定措施，不从单项结论推定全面履职。
-/
namespace CnLaw.Semantics.BlackSoil.PlanningMonitoring
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (Level)

@[legal_auxiliary "前提未获确认时不输出后续事实判断"]
private def checkWhen (premise result : FactStatus) : FactStatus :=
  if premise = .established then result else .undetermined

@[legal_auxiliary "三值条件求值的成立判据"]
private theorem checked (p r : FactStatus) :
    checkWhen p r = .established ↔ p = .established ∧ r = .established := by
  cases p <;> simp [checkWhen]

@[legal_auxiliary "三值析取的成立判据"]
private theorem eitherFact (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

@[legal_model, legal_non_action] inductive SurveyField where
  | kind | distribution | quantity | quality | protectionAndUse
  deriving DecidableEq

@[legal_model] def surveyFields :
    LegalModel (List SurveyField) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 9 "2"
        "类型、分布、数量、质量、保护和利用状况"
     methods := [.literal]
     conclusion := "列出本句明确列举的对象。"
     scopeNote := "只核明列部分，其他对象另查。" },
   [.kind, .distribution, .quantity, .quality, .protectionAndUse]⟩

@[legal_model] def surveyFieldsTerms : LegalModel.EnumerationMapping surveyFields where
  entries := [("类型", [.kind]),
    ("分布", [.distribution]),
    ("数量", [.quantity]),
    ("质量", [.quality]),
    ("保护和利用状况", [.protectionAndUse])]

@[legal_model] def survey :
    LegalModel (Option Level → FactStatus → (SurveyField → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 9 "2"
        "县级以上人民政府自然资源主管部门会同有关部门开展土地调查时，同步开展黑土地类型、分布、数量、质量、保护和利用状况等情况的调查，建立黑土地档案。"
     methods := [.literal]
     conclusion := "在会同开展土地调查时逐项检查同步调查及建档，县级包括在内。"
     scopeNote := "不设固定周期。保护和利用状况合为一项，两者均须核实。"
     externalFacts := ["自然资源主管部门所属政府层级、会同开展土地调查、各项同步调查、建档。"] },
   fun level joint timely archive =>
     if level = some .county ∨ level = some .aboveCounty then
       checkWhen joint ((FactStatus.all (surveyFields.expected.map timely)).and archive)
     else .undetermined⟩

theorem blackSurveySync (l : Option Level) (j r : FactStatus) (t : SurveyField → FactStatus) :
    survey.expected l j t r = .established ↔
      (l = some .county ∨ l = some .aboveCounty) ∧ j = .established ∧
      (∀ k ∈ surveyFields.expected, t k = .established) ∧ r = .established := by
  by_cases h : l = some .county ∨ l = some .aboveCounty <;>
    simp [survey, h, checked, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff]

theorem blackSurveyNoTrigger (l : Option Level) (j r : FactStatus) (t : SurveyField → FactStatus)
    (h : l = none ∨ l = some .belowCounty ∨ j ≠ .established) :
    survey.expected l j t r = .undetermined := by
  rcases h with h | h | h <;> simp [survey, h, checkWhen]

@[legal_model, legal_non_action] inductive Indicator where
  | properties | depth | water | wind
  deriving DecidableEq

@[legal_model] def indicators :
    LegalModel (List Indicator) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 9 "3"
        "土壤性状、黑土层厚度、水蚀、风蚀"
     methods := [.literal]
     conclusion := "列出本句明确列举的对象。"
     scopeNote := "只核明列部分，其他对象另查。" },
   [.properties, .depth, .water, .wind]⟩

@[legal_model] def indicatorsTerms : LegalModel.EnumerationMapping indicators where
  entries := [("土壤性状", [.properties]),
    ("黑土层厚度", [.depth]),
    ("水蚀", [.water]),
    ("风蚀", [.wind])]

@[legal_model] def monitor :
    LegalModel (FactStatus → FactStatus → (Indicator → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 9 "3"
        "国务院农业农村、水行政等主管部门会同四省区人民政府建立健全黑土地质量监测网络，加强对黑土地土壤性状、黑土层厚度、水蚀、风蚀等情况的常态化监测，建立黑土地质量动态变化数据库，并做好信息共享工作。"
     methods := [.literal]
     conclusion := "会同主体确定后，监测网络、明列指标常态化监测、动态数据库和共享分别取证。"
     scopeNote := "单次调查不能证明常态化监测。"
     externalFacts := ["国务院农业农村、水行政等主管部门会同四省区人民政府的主体关系及各环节事实。"] },
   fun joint network regular database sharing =>
     checkWhen joint (FactStatus.all [network, FactStatus.all (indicators.expected.map regular),
       database, sharing])⟩

theorem blackMonitoringChain (j n d s : FactStatus) (r : Indicator → FactStatus) :
    monitor.expected j n r d s = .established ↔
      j = .established ∧ n = .established ∧
      (∀ i ∈ indicators.expected, r i = .established) ∧ d = .established ∧ s = .established := by
  simp [monitor, checked, FactStatus.all_eq_established_iff]

example : monitor.expected .established .established
    (fun i => if i = .wind then .undetermined else .established)
    .established .established = .undetermined := by decide

@[legal_model, legal_non_action] inductive Terrain where
  | slope | gully
  deriving DecidableEq

@[legal_model] def terrains :
    LegalModel (List Terrain) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 12 "1.3"
        "坡耕地、侵蚀沟"
     methods := [.literal]
     conclusion := "列出本句明确列举的对象。"
     scopeNote := "只核明列部分，其他对象另查。" },
   [.slope, .gully]⟩

@[legal_model] def terrainsTerms : LegalModel.EnumerationMapping terrains where
  entries := [("坡耕地", [.slope]),
    ("侵蚀沟", [.gully])]

@[legal_model] def works :
    LegalModel (Option Level → (Terrain → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 12 "1"
        "县级以上人民政府应当采取以下措施加强黑土地农田基础设施建设："
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_07_021", "2022-08-01"⟩ 12 "1.3"
        "（三）加强坡耕地、侵蚀沟水土保持工程建设；", .relatedProvision, "两类水土保持工程。"⟩,
       ⟨.inEdition ⟨"cn_07_021", "2022-08-01"⟩ 12 "1.5"
        "（五）建设农田防护林网；", .relatedProvision, "防护林网。"⟩]
     conclusion := "坡耕地和侵蚀沟两类工程与防护林网分别检查。"
     scopeNote := "仅核第三、五项，不要求在同一地块施工。"
     externalFacts := ["政府层级及辖区内两类水土保持工程建设和防护林网建设。"] },
   fun level engineering forest =>
     if level = some .county ∨ level = some .aboveCounty then
       (FactStatus.all (terrains.expected.map engineering)).and forest
     else .undetermined⟩

theorem blackWorksCoverage (l : Option Level) (e : Terrain → FactStatus) (z : FactStatus) :
    works.expected l e z = .established ↔
      (l = some .county ∨ l = some .aboveCounty) ∧
      e .slope = .established ∧ e .gully = .established ∧ z = .established := by
  by_cases h : l = some .county ∨ l = some .aboveCounty <;>
    simp [works, terrains, h, FactStatus.all_eq_established_iff, FactStatus.and_eq_established_iff, and_assoc]

@[legal_model, legal_non_action] inductive Technique where
  | minimum | loosening
  deriving DecidableEq

@[legal_model] def techniques :
    LegalModel (List Technique) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 13 "1.2"
        "免（少）耕、深松"
     methods := [.literal]
     conclusion := "列出本句明确列举的对象。"
     scopeNote := "只核明列部分，其他对象另查。" },
   [.minimum, .loosening]⟩

@[legal_model] def techniquesTerms : LegalModel.EnumerationMapping techniques where
  entries := [("免（少）耕", [.minimum]),
    ("深松", [.loosening])]

@[legal_model] def cultivation :
    LegalModel (Option Level → FactStatus → (Technique → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 13 "1"
        "县级以上人民政府应当推广科学的耕作制度，采取以下措施提高黑土地质量："
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_07_021", "2022-08-01"⟩ 13 "1.2"
        "（二）因地制宜推广免（少）耕、深松等保护性耕作技术，推广适宜的农业机械；", .relatedProvision, "技术与机械推广。"⟩]
     conclusion := "推广科学耕作制度之外，因地制宜推广保护性耕作技术与推广适宜农机并列。"
     scopeNote := "仅核首句及第二项，不要求每种示例技术都采用。"
     externalFacts := ["政府层级、制度推广、逐项适地推广及其他适地保护性技术推广、适宜农机推广。"] },
   fun level system tillage other equipment =>
     if level = some .county ∨ level = some .aboveCounty then
       let promoted := techniques.expected.foldr (fun t r => (tillage t).or r) other
       FactStatus.all [system, promoted, equipment]
     else .undetermined⟩

theorem blackCultivationPair (l : Option Level) (t : Technique → FactStatus) (x y z : FactStatus) :
    cultivation.expected l x t y z = .established ↔
      (l = some .county ∨ l = some .aboveCounty) ∧
      x = .established ∧ (t .minimum = .established ∨ t .loosening = .established ∨
      y = .established) ∧ z = .established := by
  by_cases h : l = some .county ∨ l = some .aboveCounty <;>
    simp [cultivation, techniques, h, eitherFact, FactStatus.all_eq_established_iff]

@[legal_model] def gullyCare :
    LegalModel (Option Level → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 14 "2"
        "县级以上人民政府应当开展侵蚀沟治理，实施沟头沟坡沟底加固防护，因地制宜组织在侵蚀沟的沟坡和沟岸、黑土地周边河流两岸、湖泊和水库周边等区域营造植物保护带或者采取其他措施，防止侵蚀沟变宽变深变长。"
     methods := [.literal]
     conclusion := "沟头、沟坡、沟底均须加固防护。植物保护带与其他措施择一，不能替代加固。"
     scopeNote := "核所查侵蚀沟和适用区域的措施，不保证治理效果。"
     externalFacts := ["政府层级、三处加固、因地制宜组织营造植物保护带或采取其他防扩展措施。"] },
   fun level head side bed belt other =>
     if level = some .county ∨ level = some .aboveCounty then
       FactStatus.all [head, side, bed, belt.or other]
     else .undetermined⟩

theorem blackGullyAlternatives (l : Option Level) (h s b v o : FactStatus) :
    gullyCare.expected l h s b v o = .established ↔
      (l = some .county ∨ l = some .aboveCounty) ∧ h = .established ∧ s = .established ∧
      b = .established ∧ (v = .established ∨ o = .established) := by
  by_cases hl : l = some .county ∨ l = some .aboveCounty <;>
    simp [gullyCare, hl, FactStatus.all_eq_established_iff, eitherFact]

theorem blackGullyBedRequired (v o : FactStatus) :
    gullyCare.expected (some .county) .established .established .negated v o = .negated := by
  rfl

example : gullyCare.expected (some .county) .established .established .established
    .negated .established = .established := by decide

@[legal_model, legal_non_action] inductive CutKind where
  | tending | renewal
  deriving DecidableEq

@[legal_model] def cutKinds :
    LegalModel (List CutKind) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 14 "3"
        "抚育、更新"
     methods := [.literal]
     conclusion := "列出本句明确列举的对象。"
     scopeNote := "只核明列部分，其他对象另查。" },
   [.tending, .renewal]⟩

@[legal_model] def cutKindsTerms : LegalModel.EnumerationMapping cutKinds where
  entries := [("抚育", [.tending]),
    ("更新", [.renewal])]

@[legal_model] def shelterCut :
    LegalModel (FactStatus → (CutKind → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 14 "3"
        "农田防护林只能进行抚育、更新性质的采伐，确保防护林功能不减退。"
     methods := [.literal]
     conclusion := "核实所查采伐对象后，至少具有一种明列性质且功能不减退。"
     scopeNote := "只核本句限制，不授予采伐许可。"
     externalFacts := ["是否为农田防护林采伐、采伐性质、防护林功能是否保持。"] },
   fun target kind retained =>
     checkWhen target ((cutKinds.expected.foldr (fun k r => (kind k).or r) .negated).and retained)⟩

theorem blackShelterCutLimit (t r : FactStatus) (k : CutKind → FactStatus) :
    shelterCut.expected t k r = .established ↔
      t = .established ∧ (k .tending = .established ∨ k .renewal = .established) ∧
      r = .established := by
  simp [shelterCut, cutKinds, checked, FactStatus.and_eq_established_iff, eitherFact]

theorem blackShelterLoss (k : CutKind → FactStatus) :
    shelterCut.expected .established k .negated = .negated := by
  change ((k .tending).or ((k .renewal).or .negated)).and .negated = .negated
  cases k .tending <;> cases k .renewal <;> rfl

@[legal_model, legal_non_action] inductive LocalFactor where
  | soilAndGrade | climate | environment
  deriving DecidableEq

@[legal_model] def factors :
    LegalModel (List LocalFactor) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 16 "1"
        "土壤类型和质量等级、气候特点、环境状况"
     methods := [.literal]
     conclusion := "列出本句明确列举的对象。"
     scopeNote := "只核明列部分，其他对象另查。" },
   [.soilAndGrade, .climate, .environment]⟩

@[legal_model] def factorsTerms : LegalModel.EnumerationMapping factors where
  entries := [("土壤类型和质量等级", [.soilAndGrade]),
    ("气候特点", [.climate]),
    ("环境状况", [.environment])]

@[legal_model] def qualityPlan :
    LegalModel (Option Level → FactStatus → FactStatus → (LocalFactor → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 16 "1"
        "县级人民政府应当依据黑土地调查和监测数据，并结合土壤类型和质量等级、气候特点、环境状况等实际情况，对本行政区域内的黑土地进行科学分区，制定并组织实施黑土地质量提升计划，因地制宜合理采取保护、治理、修复和利用的精细化措施。"
     methods := [.literal]
     supporting := [⟨survey.reading.source, .relatedProvision, "调查数据来源。"⟩,
       ⟨monitor.reading.source, .relatedProvision, "监测数据来源。"⟩]
     conclusion := "县级政府须依据两类数据并结合实际，科学分区、制定并组织实施计划。"
     scopeNote := "核至组织实施。制定被否定而实施同一计划获确认时记录冲突，保留未定。"
     externalFacts := ["本辖区政府层级、调查和监测数据使用、明列实际情况逐项考量（土壤类型和质量等级须兼顾）、分区、制定、组织实施。"] },
   fun level surveyed monitored localFacts zoned drafted implemented =>
     if level = some .county then
       if drafted = .negated ∧ implemented = .established then .undetermined
       else FactStatus.all [surveyed, monitored, FactStatus.all (factors.expected.map localFacts),
         zoned, drafted, implemented]
     else .undetermined⟩

theorem blackCountyPlan (l : Option Level) (s m z d i : FactStatus) (f : LocalFactor → FactStatus) :
    qualityPlan.expected l s m f z d i = .established ↔
      l = some .county ∧ s = .established ∧ m = .established ∧
      (∀ k ∈ factors.expected, f k = .established) ∧
      z = .established ∧ d = .established ∧ i = .established := by
  by_cases h : l = some .county <;> cases d <;> cases i <;>
    simp [qualityPlan, h, FactStatus.all_eq_established_iff]

theorem blackPlanConflict (s m z : FactStatus) (f : LocalFactor → FactStatus) :
    qualityPlan.expected (some .county) s m f z .negated .established = .undetermined := by rfl

theorem blackPlanMissingData (s m : FactStatus) (h : s = .undetermined ∨ m = .undetermined)
    (hs : s ≠ .negated) (hm : m ≠ .negated) :
    qualityPlan.expected (some .county) s m (fun _ => .established) .established .established .established =
      .undetermined := by
  cases s <;> cases m <;> first | rfl | simp_all

@[legal_model, legal_non_action] inductive Project where
  | farmland | irrigation | conservation | desert | forest | reclamation
  deriving DecidableEq

@[legal_model] def projects :
    LegalModel (List Project) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 22 "4"
        "高标准农田、农田水利、水土保持、防沙治沙、农田防护林、土地复垦"
     methods := [.literal]
     conclusion := "列出本句明确列举的对象。"
     scopeNote := "只核明列部分，其他对象另查。" },
   [.farmland, .irrigation, .conservation, .desert, .forest, .reclamation]⟩

@[legal_model] def projectsTerms : LegalModel.EnumerationMapping projects where
  entries := [("高标准农田", [.farmland]),
    ("农田水利", [.irrigation]),
    ("水土保持", [.conservation]),
    ("防沙治沙", [.desert]),
    ("农田防护林", [.forest]),
    ("土地复垦", [.reclamation])]

@[legal_model] def projectSupport :
    LegalModel (FactStatus → (Project → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 22 "4"
        "国家组织开展高标准农田、农田水利、水土保持、防沙治沙、农田防护林、土地复垦等建设活动，在项目资金安排上积极支持黑土地保护需要。"
     methods := [.literal]
     conclusion := "国家组织的建设活动有明列类别或另经核实属同类范围时，核项目资金安排中的支持。"
     scopeNote := "不从项目名称推定获款或数额。"
     externalFacts := ["国家组织、各类别归属、其他适用依据、资金安排是否积极支持黑土地保护需要。"] },
   fun national kind other support =>
     let included := projects.expected.foldr (fun k r => (kind k).or r) other
     checkWhen (national.and included) support⟩

theorem blackProjectScope (n o s : FactStatus) (k : Project → FactStatus) :
    projectSupport.expected n k o s = .established ↔
      (n = .established ∧ (k .farmland = .established ∨ k .irrigation = .established ∨
       k .conservation = .established ∨ k .desert = .established ∨ k .forest = .established ∨
       k .reclamation = .established ∨ o = .established)) ∧ s = .established := by
  simp [projectSupport, projects, checked, FactStatus.and_eq_established_iff, eitherFact]

theorem blackFarmlandFunding (s o : FactStatus) (k : Project → FactStatus)
    (h : k .farmland = .established) :
    projectSupport.expected .established k o s = s := by
  simp only [projectSupport, projects, List.foldr_cons, h]
  rfl

@[legal_model] def finance :
    LegalModel (Option Level → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_021", "2022-08-01"⟩ 22 "4"
        "县级人民政府可以按照国家有关规定统筹使用涉农资金用于黑土地保护，提高财政资金使用效益。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_07_021", "2022-08-01"⟩ 22 "1"
        "县级以上人民政府应当将黑土地保护资金纳入本级预算。", .relatedProvision, "预算义务。"⟩]
     conclusion := "第一项查县级以上本级预算，第二项查县级统筹权限条件。县级以上包含县级。"
     scopeNote := "未符合主体范围的评价未定。权限条件未满足不推出其他依据下的禁令。"
     externalFacts := ["政府层级、纳入本级预算、符合国家规定、涉农资金、黑土地保护用途。"] },
   fun level budget compliant agricultural purpose =>
     (if level = some .county ∨ level = some .aboveCounty then budget else .undetermined,
      if level = some .county then FactStatus.all [compliant, agricultural, purpose]
      else .undetermined)⟩

theorem blackBudgetAndPooling (l : Option Level) (b c a p : FactStatus) :
    ((finance.expected l b c a p).1 = .established ↔
      (l = some .county ∨ l = some .aboveCounty) ∧ b = .established) ∧
    ((finance.expected l b c a p).2 = .established ↔
      l = some .county ∧ c = .established ∧ a = .established ∧ p = .established) := by
  cases l with
  | none => simp [finance]
  | some t => cases t <;> simp [finance, FactStatus.all_eq_established_iff]

/-- 高于县级时，预算评价保留原事实，统筹权限在任意预算及资金事实下均待核。 -/
theorem blackAboveCountyFinance (budget compliant agricultural purpose : FactStatus) :
    finance.expected (some .aboveCounty) budget compliant agricultural purpose =
      (budget, .undetermined) := by rfl

-- 三项资金事实均成立，仅将预算从已纳入改为未纳入。若统筹评价也变为否，上述等式即失效。
example : finance.expected (some .aboveCounty) .negated .established .established .established =
    (.negated, .undetermined) := by rfl

theorem blackAboveCountyBoundary (x y z d i j : FactStatus) :
    works.expected (some .aboveCounty) (fun _ => .established) .established = .established ∧
    qualityPlan.expected (some .aboveCounty) x y (fun _ => z) d i j = .undetermined ∧
    finance.expected (some .aboveCounty) .established x y z = (.established, .undetermined) := by
  exact ⟨rfl, rfl, rfl⟩

theorem blackUnknownAuthority (x y z h i j : FactStatus)
    (e : Terrain → FactStatus) (t : Technique → FactStatus) (f : LocalFactor → FactStatus) :
    works.expected none e z = .undetermined ∧
    cultivation.expected none x t y z = .undetermined ∧
    gullyCare.expected none x y z h i = .undetermined ∧
    qualityPlan.expected none x y f h i j = .undetermined ∧
    finance.expected none x y z h = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

-- 适地推广深松并推广适宜机械即可满足所核推广组合，缺机械则不能。
example : cultivation.expected (some .county) .established
    (fun t => if t = .loosening then .established else .negated)
    .negated .established = .established := by decide

example : cultivation.expected (some .county) .established
    (fun _ => .established) .negated .negated = .negated := by decide

example : survey.expected (some .county) .established
    (fun k => if k = .distribution then .negated else .established)
    .established = .negated := by decide

example : qualityPlan.expected (some .county) .established .established
    (fun k => if k = .climate then .undetermined else .established)
    .established .established .established = .undetermined := by decide

-- 按正文次序锁定每个模型的主引及辅引位置。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let refs := fun (r : Interpretation.Reading LawSource.SourceText) =>
      pos r.source :: r.supporting.map (fun t => pos t.source)
    [refs surveyFields.reading,
     refs survey.reading,
     refs indicators.reading,
     refs monitor.reading,
     refs terrains.reading,
     refs works.reading,
     refs techniques.reading,
     refs cultivation.reading,
     refs gullyCare.reading,
     refs cutKinds.reading,
     refs shelterCut.reading,
     refs factors.reading,
     refs qualityPlan.reading,
     refs projects.reading,
     refs projectSupport.reading,
     refs finance.reading] =
    [[(9, "2")],
     [(9, "2")],
     [(9, "3")],
     [(9, "3")],
     [(12, "1.3")],
     [(12, "1"), (12, "1.3"), (12, "1.5")],
     [(13, "1.2")],
     [(13, "1"), (13, "1.2")],
     [(14, "2")],
     [(14, "3")],
     [(14, "3")],
     [(16, "1")],
     [(16, "1"), (9, "2"), (9, "3")],
     [(22, "4")],
     [(22, "4")],
     [(22, "4"), (22, "1")]] := by rfl

end CnLaw.Semantics.BlackSoil.PlanningMonitoring
