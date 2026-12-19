import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国非物质文化遗产法》调查、地方名录与区域性整体保护
2011-06-01 施行。https://whly.hebei.gov.cn/c/2024-04-08/576803.html
第11至13条从组织调查追到资料公开，第18条第2款核地方名录，第26条区分规划
与实行保护，第39条核处分条件。每次核同一事项，未知或证据冲突的事实记为未定。
-/

namespace CnLaw.Semantics.IntangibleHeritage.Survey
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (Level localGovernmentType)
open FactStatus

@[legal_auxiliary "三值判断的通用作用域限制，范围未获确认时不评价内部结果"]
private def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = established then result else undetermined

/-- 第一项为政府组织调查的需要条件，第二项为本次政府组织的调查是否由文化主管部门负责。 -/
@[legal_model] def organization : LegalModel
    (FactStatus → Option Level → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 11 "1"
       "县级以上人民政府根据非物质文化遗产保护、保存工作需要，组织非物质文化遗产调查。非物质文化遗产调查由文化主管部门负责进行。"
     methods := [.literal]
     conclusion := "县级以上含县级。按工作需要组织和由文化主管部门负责进行分开核对。"
     scopeNote := "第二项就已组织的调查核对分工，不以第一项事实已查清为前提。"
     externalFacts := ["人民政府身份、相对县级的层级、保护保存工作需要及文化主管部门负责情况。"] },
   fun government level need culture =>
     match level with
     | some .county | some .aboveCounty => (withinScope government need, withinScope government culture)
     | _ => (undetermined, undetermined)⟩

theorem heritage_county_endpoint (n c : FactStatus) :
    organization.expected established (some .county) n c = (n, c) ∧
    organization.expected established (some .aboveCounty) n c = (n, c) ∧
    organization.expected established (some .belowCounty) n c = (undetermined, undetermined) ∧
    organization.expected established none n c = (undetermined, undetermined) := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem heritage_wrong_organizer (g n c : FactStatus) (l : Option Level) (h : g ≠ established) :
    organization.expected g l n c = (undetermined, undetermined) := by
  cases l with
  | none => rfl
  | some level => cases level <;> simp [organization, withinScope, h]

@[legal_model] def departmentSurvey : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 11 "2"
       "县级以上人民政府其他有关部门可以对其工作领域内的非物质文化遗产进行调查。"
     methods := [.literal]
     conclusion := "其他有关部门调查权限定在其工作领域内。"
     scopeNote := "仅核本款许可，不推断领域外一概禁止。"
     externalFacts := ["是否为县级以上人民政府其他有关部门、是否在其工作领域内。"] },
   fun qualified field => withinScope qualified field⟩

theorem heritage_department_field (q f : FactStatus) :
    departmentSurvey.expected q f = established ↔ q = established ∧ f = established := by
  cases q <;> cases f <;> decide

/-- 针对文化主管部门或其他有关部门实际进行的调查。 -/
@[legal_model] structure SurveyRecord where
  identified : FactStatus
  recorded : FactStatus
  filed : FactStatus
  sharingMechanism : FactStatus

@[legal_model] def recordCheck : LegalModel (SurveyRecord → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 12 "1"
       "文化主管部门和其他有关部门进行非物质文化遗产调查，应当对非物质文化遗产予以认定、记录、建档，建立健全调查信息共享机制。"
     methods := [.literal]
     conclusion := "建档不能替代认定、记录或建立健全信息共享机制。"
     scopeNote := "核本款四项履行情况，不评价档案公开。"
     externalFacts := ["各项是否完成，共享机制是否健全。"] },
   fun r => (r.identified.and r.recorded).and (r.filed.and r.sharingMechanism)⟩

theorem heritage_record_requirements (r : SurveyRecord) :
    recordCheck.expected r = established ↔
      (r.identified = established ∧ r.recorded = established) ∧
      r.filed = established ∧ r.sharingMechanism = established := by
  simp only [recordCheck, and_eq_established_iff]

/-- 逐份核其他有关部门实际取得的实物图片或资料复制件。 -/
@[legal_model] def delivery : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 12 "2"
       "其他有关部门取得的实物图片、资料复制件，应当汇交给同级文化主管部门。"
     methods := [.literal]
     conclusion := "汇交须同时核对接收部门性质和层级。"
     scopeNote := "仅核汇交，未取得或取得主体不符时不评价履行。"
     externalFacts := ["其他有关部门已取得该件、已汇交文化主管部门、接收方与取得方同级。"] },
   fun acquired sentToCulture sameLevel => withinScope acquired (sentToCulture.and sameLevel)⟩

theorem heritage_transfer_recipient (a c l : FactStatus) :
    delivery.expected a c l = established ↔
      a = established ∧ c = established ∧ l = established := by
  cases a <;> cases c <;> cases l <;> decide

/-- 同一份档案或相关数据信息。依次返回公开义务及该义务已触发时的履行情况。 -/
@[legal_model] def disclosure : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 13 "1"
       "除依法应当保密的外，非物质文化遗产档案及相关数据信息应当公开，便于公众查阅。"
     methods := [.literal]
     conclusion := "依法应当保密是公开义务的例外。公开后还要便于公众查阅。"
     scopeNote := "例外成立时不在这里判断泄密责任。"
     externalFacts := ["依法应当保密、已公开、便于公众查阅。"] },
   fun secret published accessible =>
     (secret.not, withinScope secret.not (published.and accessible))⟩

theorem heritage_secrecy_boundary (p a : FactStatus) :
    disclosure.expected established p a = (negated, undetermined) ∧
    disclosure.expected undetermined p a = (undetermined, undetermined) ∧
    disclosure.expected negated p a = (established, p.and a) := by
  exact ⟨rfl, rfl, rfl⟩

theorem heritage_sharing_without_access (a : FactStatus) :
    recordCheck.expected ⟨established, established, established, established⟩ = established ∧
    disclosure.expected negated established a = (established, a) := by
  cases a <;> decide

example : delivery.expected established established negated = negated := by decide

@[legal_model] def listAuthorities : LegalModel (List OrgType) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 18 "2"
       "省、自治区、直辖市人民政府建立地方非物质文化遗产代表性项目名录"
     methods := [.literal]
     conclusion := "建立地方名录的三类省级人民政府同属地方人民政府。"
     scopeNote := "这里只取机关类别，省级限制另核。" },
   [localGovernmentType]⟩

@[legal_model] def authorityTerms : LegalModel.EnumerationMapping listAuthorities :=
  { entries := [("省、自治区、直辖市人民政府", [localGovernmentType])] }

@[legal_model, legal_organization_use] def authorityRefs : OrganizationReferences authorityTerms :=
  ⟨fun org => some (.organizationType org)⟩

/-- 先核建录机关，再核同一项目的属地、传统文化和价值条件。 -/
@[legal_model] def localEntry : LegalModel
    (Option OrgType → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 18 "2"
       "省、自治区、直辖市人民政府建立地方非物质文化遗产代表性项目名录，将本行政区域内体现中华民族优秀传统文化，具有历史、文学、艺术、科学价值的非物质文化遗产项目列入名录予以保护。"
     methods := [.literal]
     conclusion := "地方名录限本行政区域，要求体现中华民族优秀传统文化并符合本款价值标准。"
     scopeNote := "不追加重大程度或备案条件，不判实际已列入。"
     externalFacts := ["机关类别及是否省级，本行政区域归属，传统文化判断和历史、文学、艺术、科学价值的整体评价。"] },
   fun body provincial territorial tradition value =>
     match body with
     | some org => if org ∈ listAuthorities.expected then
         withinScope provincial (territorial.and (tradition.and value)) else undetermined
     | none => undetermined⟩

theorem heritage_local_criteria (p t c v : FactStatus) :
    localEntry.expected (some localGovernmentType) p t c v = established ↔
      p = established ∧ t = established ∧ c = established ∧ v = established := by
  change withinScope p (t.and (c.and v)) = established ↔ _
  cases p <;> simp [withinScope, and_eq_established_iff]

theorem heritage_list_authority_unknown (p t c v : FactStatus) :
    localEntry.expected none p t c v = undetermined ∧
    localEntry.expected (some localGovernmentType) negated t c v = undetermined := by
  exact ⟨rfl, rfl⟩

theorem heritage_list_other_body (org : OrgType) (h : org ≠ localGovernmentType)
    (p t c v : FactStatus) :
    localEntry.expected (some org) p t c v = undetermined := by
  simp [localEntry, listAuthorities, h]

example : localEntry.expected (some localGovernmentType) established negated established established =
    negated := by decide

/-- 第26条的特定区域。形式、内涵各自核实。 -/
@[legal_model] structure Area where
  concentrated : FactStatus
  distinctive : FactStatus
  intactForm : FactStatus
  intactContent : FactStatus

/-- 当地文化主管部门可制定规划的区域条件，以及实行保护的区域与先行审批条件。 -/
@[legal_model] def regionalRoute : LegalModel (Area → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 26 "1"
       "对非物质文化遗产代表性项目集中、特色鲜明、形式和内涵保持完整的特定区域，当地文化主管部门可以制定专项保护规划，报经本级人民政府批准后，实行区域性整体保护。"
     methods := [.literal]
     conclusion := "可制定专项保护规划不等于可直接实行保护，后者还须先报经本级人民政府批准。"
     scopeNote := "只核区域和审批，不判断是否实际决定保护。"
     externalFacts := ["代表性项目集中、特色鲜明、形式完整、内涵完整、实行前规划已报经本级人民政府批准。"] },
   fun a priorApproval =>
     let eligible := (a.concentrated.and a.distinctive).and (a.intactForm.and a.intactContent)
     (eligible, eligible.and priorApproval)⟩

/-- 制定只看区域四项事实，实行另须先批。 -/
theorem heritage_regional_route_status (a : Area) (p : FactStatus) :
    regionalRoute.expected a p =
      let area := (a.concentrated.and a.distinctive).and (a.intactForm.and a.intactContent)
      (area, area.and p) := by rfl

-- 若制定也要求先批，四项齐备但未批准时首项会误报否定。
example : regionalRoute.expected ⟨established, established, established, established⟩ negated =
    (established, negated) := by decide

theorem heritage_region_approval (a : Area) (p : FactStatus) :
    (regionalRoute.expected a p).2 = established ↔
      ((a.concentrated = established ∧ a.distinctive = established) ∧
      a.intactForm = established ∧ a.intactContent = established) ∧ p = established := by
  simp only [regionalRoute, and_eq_established_iff]

theorem heritage_plan_before_approval (a : Area) (h : (regionalRoute.expected a negated).1 = established)
    (p : FactStatus) : regionalRoute.expected a p = (established, p) := by
  change ((a.concentrated.and a.distinctive).and (a.intactForm.and a.intactContent)) = _ at h
  simp only [regionalRoute, h, established_and]

@[legal_model] def safeguards : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 26 "1"
       "确定对非物质文化遗产实行区域性整体保护，应当尊重当地居民的意愿，并保护属于非物质文化遗产组成部分的实物和场所，避免遭受破坏。"
     methods := [.literal]
     conclusion := "尊重居民意愿和保护有关实物、场所均须核实。"
     scopeNote := "限已确定实行区域性整体保护，不推定居民表决门槛。"
     externalFacts := ["尊重当地居民意愿、保护组成部分中的实物和场所以避免破坏的各项履行情况。"] },
   fun residents objects sites => residents.and (objects.and sites)⟩

theorem heritage_regional_safeguards (r o s : FactStatus) :
    safeguards.expected r o s = established ↔
      r = established ∧ o = established ∧ s = established := by
  simp only [safeguards, and_eq_established_iff]

/-- 实行区域性整体保护时，分别核专门职责是否触发、规划是否按要求制定。 -/
@[legal_model] def spatialPlan : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 26 "2"
       "实行区域性整体保护涉及非物质文化遗产集中地村镇或者街区空间规划的，应当由当地城乡规划主管部门依据相关法规制定专项保护规划。"
     methods := [.literal]
     conclusion := "涉及集中地村镇或街区任一空间规划即触发当地城乡规划主管部门依法制定专项规划的职责。"
     scopeNote := "不据此免除其他保护要求。"
     externalFacts := ["涉及集中地村镇、街区空间规划的情况，是否由当地城乡规划主管部门制定专项保护规划、是否依据相关法规。"] },
   fun village block planner lawful =>
     let duty := village.or block
     (duty, withinScope duty (planner.and lawful))⟩

theorem heritage_spatial_duty (v b p l : FactStatus) :
    (spatialPlan.expected v b p l).1 = v.or b := by rfl

theorem heritage_spatial_performance (v b p l : FactStatus) :
    (spatialPlan.expected v b p l).2 =
      (if v.or b = established then p.and l else undetermined) := by rfl

-- 仅街区触发而法定机关未制定，若用履行判断替代职责，首项会误报否定。
example : spatialPlan.expected negated established negated established =
    (established, negated) := by decide

theorem heritage_spatial_trigger (v b p l : FactStatus) :
    (spatialPlan.expected v b p l).2 = established ↔
      (v = established ∨ b = established) ∧ p = established ∧ l = established := by
  cases v <;> cases b <;> cases p <;> cases l <;> decide

example : spatialPlan.expected undetermined negated negated established =
    (undetermined, undetermined) := by decide

/-- 第一项单核调查中侵俗及其严重后果，第二项再限两类部门工作人员。 -/
@[legal_model] def surveyDiscipline : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_056", "2011-06-01"⟩ 39 "1"
       "文化主管部门和其他有关部门的工作人员进行非物质文化遗产调查时侵犯调查对象风俗习惯，造成严重后果的，依法给予处分。"
     methods := [.literal]
     conclusion := "处分须有调查时侵犯调查对象风俗习惯的行为，并由此造成严重后果。"
     scopeNote := "否认侵俗却肯定该行为造成严重后果时证据冲突。仅核本条处分条件。"
     externalFacts := ["文化主管部门或其他有关部门工作人员身份、调查时侵俗、该行为造成严重后果的因果事实。"] },
   fun staff infringement causedSerious =>
     let grounds := if infringement = negated ∧ causedSerious = established then
       undetermined else infringement.and causedSerious
     (grounds, withinScope staff grounds)⟩

theorem heritage_discipline_grounds (s i c : FactStatus) :
    (surveyDiscipline.expected s i c).1 =
      (if i = negated ∧ c = established then undetermined else i.and c) := by rfl

theorem heritage_discipline_confirmed_staff (i c : FactStatus) :
    (surveyDiscipline.expected established i c).2 =
      (surveyDiscipline.expected established i c).1 := by rfl

-- 若行为判断也要求身份确证，身份待核会使已查明的侵俗及严重因果一起变为待核。
example : surveyDiscipline.expected undetermined established established =
    (established, undetermined) := by decide

theorem heritage_discipline_conditions (s i c : FactStatus) :
    (surveyDiscipline.expected s i c).2 = established ↔
      s = established ∧ i = established ∧ c = established := by
  cases s <;> cases i <;> cases c <;> decide

theorem heritage_discipline_outside (s i c : FactStatus) (h : s ≠ established) :
    (surveyDiscipline.expected s i c).2 = undetermined := by
  simp [surveyDiscipline, withinScope, h]

theorem heritage_discipline_conflict (s : FactStatus) :
    surveyDiscipline.expected s negated established = (undetermined, undetermined) := by
  cases s <;> decide

example : surveyDiscipline.expected established established undetermined =
    (undetermined, undetermined) := by decide

example : authorityRefs.referent localGovernmentType =
    some (.organizationType localGovernmentType) := by rfl

example :
    [organization.reading, departmentSurvey.reading, recordCheck.reading, delivery.reading,
     disclosure.reading, listAuthorities.reading, localEntry.reading, regionalRoute.reading,
     safeguards.reading, spatialPlan.reading, surveyDiscipline.reading].map
      (fun r => (r.source :: r.supporting.map (·.source)).map
        (fun s => (s.provision.article, s.provision.paragraph))) =
    [[(11,"1")], [(11,"2")], [(12,"1")], [(12,"2")], [(13,"1")], [(18,"2")],
     [(18,"2")], [(26,"1")], [(26,"1")], [(26,"2")], [(39,"1")]] := by rfl

end CnLaw.Semantics.IntangibleHeritage.Survey
