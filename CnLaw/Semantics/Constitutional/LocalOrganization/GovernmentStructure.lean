import CnLaw.Semantics.Constitutional.LocalOrganization.CommitteeTermination
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》地方政府的组织与决策
2022-03-11 修正，2022-03-12 施行。全国人大常委会公报第284至286页
https://wb.flk.npc.gov.cn/flfg/PDF/44f2b4433377411b91c4ea4e29ef34df.pdf

第70、72条核乡镇职位与政府任期，第77、78条联查首长主持和会议决定，
第79、83条分开核工作部门变动和业务关系，第85条复用三款既有许可判断。
每次核同一机关、事项和届次。区划指已核定的政府属地，无法确认或事实冲突时
相应证据填未定。否定仅表示所核要件不满足，不评价行为整体效力。
-/

namespace CnLaw.Semantics.LocalOrganization.GovernmentStructure

open CnLaw CnLaw.Organization CnLaw.Semantics.Constitution.LocalOrgans
open CnLaw.Semantics.OrganizationAuthority CnLaw.Semantics.Shared.ActionVocabulary

/-- 同一款的两组正副职，用区划和职务名称共同定位。 -/
@[legal_model] def townshipTitles : LegalModel (List (Constitution.LocalOrgans.Unit × String)) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 70 "3" "乡、民族乡的人民政府设乡长、副乡长。"
     methods := [.literal]
     conclusion := "乡和民族乡同设两种职务。"
     scopeNote := "只核设职，不计算副职人数。" },
   [(.township,"乡长"),(.ethnicTownship,"乡长"),(.township,"副乡长"),(.ethnicTownship,"副乡长")]⟩

@[legal_model] def townshipTitlesMapping : LegalModel.EnumerationMapping townshipTitles :=
  { entries := [("乡长",[(.township,"乡长"),(.ethnicTownship,"乡长")]),
                ("副乡长",[(.township,"副乡长"),(.ethnicTownship,"副乡长")])] }

@[legal_model] def townTitles : LegalModel (List (Constitution.LocalOrgans.Unit × String)) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 70 "3" "镇人民政府设镇长、副镇长。"
     methods := [.literal]
     conclusion := "镇设镇长和副镇长。"
     scopeNote := "不以乡的职名称呼镇的正副职。" },
   [(.town,"镇长"),(.town,"副镇长")]⟩

@[legal_model] def townTitlesMapping : LegalModel.EnumerationMapping townTitles :=
  { entries := [("镇长",[(.town,"镇长")]),("副镇长",[(.town,"副镇长")])] }

/-- 按职名查本级设职事实。资格仅问乡长是否为建立民族乡的少数民族公民。 -/
@[legal_model] def ruralPosts : LegalModel
    (Constitution.LocalOrgans.Unit → (String → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 70 "3"
       "民族乡的乡长由建立民族乡的少数民族公民担任。"
     methods := [.literal]
     conclusion := "正副职均须设置，民族乡另核乡长的特定资格。"
     scopeNote := "该资格不扩及副乡长，也不据此判定一般任职资格。"
     supporting := [⟨townshipTitles.reading.source,.relatedProvision,"乡和民族乡的职位。"⟩,
                    ⟨townTitles.reading.source,.relatedProvision,"镇的职位。"⟩]
     externalFacts := ["区划、相应职务设置及民族乡乡长身份"] },
   fun area post eligible =>
     let titles := (townshipTitles.expected ++ townTitles.expected).filter (·.1 == area)
     let offices := FactStatus.all (titles.map fun x => post x.2)
     if titles.isEmpty then .undetermined
     else if area = .ethnicTownship then offices.and eligible else offices⟩

theorem ethnicTownship_posts_iff (post : String → FactStatus) (q : FactStatus) :
    ruralPosts.expected .ethnicTownship post q = .established ↔
      (post "乡长" = .established ∧ post "副乡长" = .established) ∧ q = .established := by
  change (FactStatus.all [post "乡长", post "副乡长"]).and q = _ ↔ _
  simp [FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff]

theorem rural_qualification_boundary (q : FactStatus) :
    ruralPosts.expected .ethnicTownship (fun _ => .established) q = q ∧
    ruralPosts.expected .township (fun _ => .established) q = .established ∧
    ruralPosts.expected .town (fun _ => .established) q = .established := by
  cases q <;> decide

/-- 普通乡只核正副职设置。两职中任一明确未设则否，其余证据不足时待核。 -/
theorem ordinary_township_posts_status (post : String → FactStatus) (q : FactStatus) :
    ruralPosts.expected .township post q = (post "乡长").and (post "副乡长") := by
  change FactStatus.all [post "乡长", post "副乡长"] = _
  generalize post "乡长" = h
  generalize post "副乡长" = d
  cases h <;> cases d <;> rfl

-- 忽略副乡长会把明确未设和未查明都误判为已满足。
example (q : FactStatus) (d : FactStatus) :
    ruralPosts.expected .township (fun t => if t = "副乡长" then d else .established) q = d := by
  cases d <;> rfl

theorem town_posts_iff (post : String → FactStatus) (q : FactStatus) :
    ruralPosts.expected .town post q = .established ↔
      post "镇长" = .established ∧ post "副镇长" = .established := by
  change FactStatus.all [post "镇长", post "副镇长"] = _ ↔ _
  simp [FactStatus.all_eq_established_iff]

example (post : String → FactStatus) (q : FactStatus) :
    ruralPosts.expected .county post q = .undetermined := by rfl

/-- 核对所报整年数。第72条直接给出年数，第9条只用于比较。 -/
@[legal_model] def governmentTerm : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 72 "1" "地方各级人民政府每届任期五年。"
     methods := [.literal]
     conclusion := "以五个自然年为一届的法定长度。"
     scopeNote := "不计算具体届满日或人员离任日。"
     supporting := [⟨CommitteeTermination.termModel.reading.source, .relatedProvision,
       "对照本级人民代表大会的法定任期长度。"⟩] },
   fun years => match years with
     | none => .undetermined
     | some n => FactStatus.ofBool (n == 5)⟩

theorem government_term_matches_congress (n : Nat) :
    governmentTerm.expected (some n) = .established ↔
      n = CommitteeTermination.termModel.expected := by
  simp [governmentTerm, FactStatus.ofBool, CommitteeTermination.termModel, CommitteeTermination.termYears]
  split <;> simp_all

theorem government_term_edges (y : Option Nat) :
    (governmentTerm.expected y = .undetermined ↔ y = none) ∧
    governmentTerm.expected (some 4) = .negated ∧
    governmentTerm.expected (some 5) = .established ∧
    governmentTerm.expected (some 6) = .negated := by
  cases y with
  | none => decide
  | some n => simp [governmentTerm, FactStatus.ofBool]; split <;> simp

/-! ## 首长负责与重大问题集体决定 -/

/-- 用第70条的区划配对解释第77条的“分别”。 -/
@[legal_model] def heads : LegalModel (List (Constitution.LocalOrgans.Unit × String)) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 77 "1"
       "省长、自治区主席、市长、州长、县长、区长、乡长、镇长"
     methods := [.literal, .systematic]
     conclusion := "同一职名可对应多个区划，直辖市和一般市均对应市长。"
     scopeNote := "仅对应负责的正职，不确定具体任职人。"
     supporting := [
       ⟨localOrganizationFamily.source .amended2022 70 "1"
         "省、自治区、直辖市、自治州、设区的市的人民政府分别由省长、副省长，自治区主席、副主席，市长、副市长，州长、副州长和秘书长、厅长、局长、委员会主任等组成。",
         .relatedProvision, "核对省级、自治州、设区的市的正职。"⟩,
       ⟨localOrganizationFamily.source .amended2022 70 "2"
         "县、自治县、不设区的市、市辖区的人民政府分别由县长、副县长，市长、副市长，区长、副区长和局长、科长等组成。",
         .relatedProvision, "核对县级正职。"⟩,
       ⟨townshipTitles.reading.source, .relatedProvision, "核对乡长。"⟩,
       ⟨townTitles.reading.source, .relatedProvision, "核对镇长。"⟩] },
   [(.province,"省长"), (.autonomousRegion,"自治区主席"), (.municipality,"市长"), (.city,"市长"),
    (.autonomousPrefecture,"州长"), (.county,"县长"), (.autonomousCounty,"县长"),
    (.municipalDistrict,"区长"), (.township,"乡长"), (.ethnicTownship,"乡长"), (.town,"镇长")]⟩

@[legal_model] def headsMapping : LegalModel.EnumerationMapping heads :=
  { entries := [("省长",[(.province,"省长")]), ("自治区主席",[(.autonomousRegion,"自治区主席")]),
      ("市长",[(.municipality,"市长"),(.city,"市长")]), ("州长",[(.autonomousPrefecture,"州长")]),
      ("县长",[(.county,"县长"),(.autonomousCounty,"县长")]), ("区长",[(.municipalDistrict,"区长")]),
      ("乡长",[(.township,"乡长"),(.ethnicTownship,"乡长")]), ("镇长",[(.town,"镇长")])] }

/-- 传入本级实际负责、主持政府工作的职务名称，均按法定称谓核实。 -/
@[legal_model] def responsibleChair : LegalModel
    (Constitution.LocalOrgans.Unit → Option String → Option String → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 77 "1"
       "地方各级人民政府分别实行省长、自治区主席、市长、州长、县长、区长、乡长、镇长负责制。"
     methods := [.literal, .systematic]
     conclusion := "负责及主持政府工作均对应本级正职。"
     scopeNote := "仅核通常分工，不处理代理。"
     supporting := [⟨localOrganizationFamily.source .amended2022 77 "2"
       "省长、自治区主席、市长、州长、县长、区长、乡长、镇长分别主持地方各级人民政府的工作。",
       .relatedProvision, "主持工作的职务。"⟩, ⟨heads.reading.source, .relatedProvision, "正职对应表。"⟩] },
   fun area accountable chair =>
     match heads.expected.lookup area, accountable, chair with
     | some title, some a, some c => FactStatus.ofBool (a == title && c == title)
     | _, _, _ => .undetermined⟩

theorem county_chief_both_roles (a c : String) :
    responsibleChair.expected .autonomousCounty (some a) (some c) = .established ↔
      a = "县长" ∧ c = "县长" := by
  change FactStatus.ofBool (a == "县长" && c == "县长") = _ ↔ _
  simp [FactStatus.ofBool]
  split <;> simp_all

/-- 独立列出各区划的正职。两项职名齐备时，任一不符即否。 -/
theorem local_head_roles_by_unit (u : Constitution.LocalOrgans.Unit) (a c : String) :
    let checkTitle := fun title : String => FactStatus.ofBool (a == title && c == title)
    responsibleChair.expected u (some a) (some c) =
      match u with
      | .province => checkTitle "省长"
      | .autonomousRegion => checkTitle "自治区主席"
      | .municipality | .city => checkTitle "市长"
      | .autonomousPrefecture => checkTitle "州长"
      | .county | .autonomousCounty => checkTitle "县长"
      | .municipalDistrict => checkTitle "区长"
      | .township | .ethnicTownship => checkTitle "乡长"
      | .town => checkTitle "镇长"
      | _ => .undetermined := by
  cases u <;> rfl

example : responsibleChair.expected .province (some "省长") (some "副省长") = .negated := by
  decide

theorem head_evidence_missing (u : Constitution.LocalOrgans.Unit) (x : Option String) :
    responsibleChair.expected u none x = .undetermined ∧
    responsibleChair.expected u x none = .undetermined := by
  cases u <;> cases x <;> exact ⟨rfl,rfl⟩

@[legal_model, legal_non_action] inductive Meeting where
  | executive | plenary
  deriving DecidableEq

@[legal_model] def forums : LegalModel (List Meeting) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 78 "1" "政府常务会议或者全体会议"
     methods := [.literal]
     conclusion := "常务会议与全体会议是可选择的两种会议。"
     scopeNote := "不把首长个人决定列入会议。" }, [.executive,.plenary]⟩

@[legal_model] def forumsMapping : LegalModel.EnumerationMapping forums :=
  { entries := [("政府常务会议",[.executive]),("全体会议",[.plenary])] }

/-- 仅对已核为县级以上政府的重大问题比较两种会议。
两项会议证据各指该会议已讨论并决定同一问题。 -/
@[legal_model] def majorDecision : LegalModel
    (FactStatus → FactStatus → (Meeting → FactStatus) → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 78 "1"
       "政府工作中的重大问题，须经政府常务会议或者全体会议讨论决定。"
     methods := [.literal, .systematic]
     conclusion := "在本条会议制度内，两种会议任一讨论决定即可满足此项要求。"
     scopeNote := "层级或重大性不成立时不据此免除其他集体讨论义务。"
     supporting := [⟨localOrganizationFamily.source .amended2022 78 "1"
       "县级以上的地方各级人民政府会议分为全体会议和常务会议。", .relatedProvision, "会议制度范围，含县级。"⟩] },
   fun level major decided =>
     if level = .established ∧ major = .established then
       (forums.expected.map decided).foldr FactStatus.or .negated
     else .undetermined⟩

theorem major_decision_meeting_iff (l m e p : FactStatus) :
    majorDecision.expected l m (fun | .executive => e | .plenary => p) = .established ↔
      (l = .established ∧ m = .established) ∧ (e = .established ∨ p = .established) := by
  cases l <;> cases m <;> cases e <;> cases p <;> decide

theorem county_chief_cannot_replace_meeting (p : FactStatus) :
    responsibleChair.expected .county (some "县长") (some "县长") = .established ∧
    majorDecision.expected .established .established (fun | .executive => .negated | .plenary => p) = p := by
  cases p <;> decide

/-! ## 工作部门变动及业务关系 -/

/-- 动作保留原词，避免将增加、减少、合并都折叠为同一个变更。 -/
@[legal_model] def changes : LegalModel (List (Action × String)) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 79 "3" "设立、增加、减少或者合并"
     methods := [.literal]
     conclusion := "四种变动择一适用相同程序。"
     scopeNote := "不把撤销一词直接替换为减少。" },
   [(.establish,"设立"),(.change,"增加"),(.change,"减少"),(.change,"合并")]⟩

@[legal_model] def changesMapping : LegalModel.EnumerationMapping changes :=
  { entries := [("设立",[(.establish,"设立")]), ("增加",[(.change,"增加")]),
      ("减少",[(.change,"减少")]), ("合并",[(.change,"合并")])] }

/-- scope 指已核定为本款所列政府的工作部门，含依法确认属于“等”的部门。
request 核依规定程序报请批准，filed 核向本级人大常委会备案。 -/
@[legal_model] def departmentProcedure : LegalModel
    (FactStatus → String → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 79 "3"
       "省、自治区、直辖市的人民政府的厅、局、委员会等工作部门和自治州、县、自治县、市、市辖区的人民政府的局、科等工作部门的设立、增加、减少或者合并，按照规定程序报请批准，并报本级人民代表大会常务委员会备案。"
     methods := [.literal]
     conclusion := "两组政府适用共同程序，备案与报请批准须分别满足。"
     scopeNote := "不从报请推出已获批准，不从本款推定批准机关。"
     externalFacts := ["工作部门归属、变动类型、报批程序和备案对象"] },
   fun scope change request filed =>
     if scope = .established ∧ (changes.expected.map Prod.snd).contains change then
       request.and filed
     else .undetermined⟩

theorem department_change_requirements (s r f : FactStatus) (x : String) :
    departmentProcedure.expected s x r f = .established ↔
      (s = .established ∧ (x = "设立" ∨ x = "增加" ∨ x = "减少" ∨ x = "合并")) ∧
      (r = .established ∧ f = .established) := by
  simp [departmentProcedure, changes]
  split <;> simp_all [FactStatus.and_eq_established_iff]

theorem department_merger_filing (f : FactStatus) :
    departmentProcedure.expected .established "合并" .established f = f ∧
    departmentProcedure.expected .undetermined "合并" .established f = .undetermined := by
  cases f <;> decide

@[legal_model] def centralRoute : LegalModel (List Constitution.LocalOrgans.Unit) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 83 "1" "省、自治区、直辖市"
     methods := [.literal]
     conclusion := "这三类政府的工作部门核国务院主管部门一线。"
     scopeNote := "直辖市单列，不归入下一款的市。" },
   [.province,.autonomousRegion,.municipality]⟩

@[legal_model] def centralRouteMapping : LegalModel.EnumerationMapping centralRoute :=
  { entries := [("省",[.province]),("自治区",[.autonomousRegion]),("直辖市",[.municipality])] }

@[legal_model] def upperRoute : LegalModel (List Constitution.LocalOrgans.Unit) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 83 "2" "自治州、县、自治县、市、市辖区"
     methods := [.literal]
     conclusion := "这些政府的工作部门核上级人民政府主管部门一线。"
     scopeNote := "上级不限为直接上一级。" },
   [.autonomousPrefecture,.county,.autonomousCounty,.city,.municipalDistrict]⟩

@[legal_model] def upperRouteMapping : LegalModel.EnumerationMapping upperRoute :=
  { entries := [("自治州",[.autonomousPrefecture]),("县",[.county]),("自治县",[.autonomousCounty]),
      ("市",[.city]),("市辖区",[.municipalDistrict])] }

/-- 同一工作部门接受的业务指导或领导。每条线的证据均须与适用规范指定的
主管部门及业务关系相符。不能把存在任意指导当作已满足法定领导要求。 -/
@[legal_model] structure Direction where
  department : FactStatus
  unified : FactStatus
  statutoryBasis : FactStatus
  councilDepartment : FactStatus
  superiorDepartment : FactStatus

@[legal_model] def departmentDirection : LegalModel
    (Constitution.LocalOrgans.Unit → Direction → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 83 "1"
       "省、自治区、直辖市的人民政府的各工作部门受人民政府统一领导，并且依照法律或者行政法规的规定受国务院主管部门的业务指导或者领导。"
     methods := [.literal, .systematic]
     conclusion := "统一领导与有法定依据的业务关系并存，按所属政府选主管部门。"
     scopeNote := "仅在部门身份和业务关系的法律或行政法规依据均已核实时判断落实情况。"
     supporting := [⟨localOrganizationFamily.source .amended2022 83 "2"
       "自治州、县、自治县、市、市辖区的人民政府的各工作部门受人民政府统一领导，并且依照法律或者行政法规的规定受上级人民政府主管部门的业务指导或者领导。",
       .relatedProvision, "第二组政府的业务关系。"⟩]
     externalFacts := ["所属工作部门身份、统一领导、适用依据及相应主管部门的业务指导或领导"] },
   fun area d =>
     if d.department = .established ∧ d.statutoryBasis = .established then
       if centralRoute.expected.contains area then d.unified.and d.councilDepartment
       else if upperRoute.expected.contains area then d.unified.and d.superiorDepartment
       else .undetermined
     else .undetermined⟩

theorem municipality_city_directions (u c s : FactStatus) :
    let d : Direction := ⟨.established,u,.established,c,s⟩
    (departmentDirection.expected .municipality d = .established ↔
      u = .established ∧ c = .established) ∧
    (departmentDirection.expected .city d = .established ↔
      u = .established ∧ s = .established) := by
  cases u <;> cases c <;> cases s <;> decide

/-- 身份和依据已核实后，按两款逐项指定主管部门，另一条线的证据不影响结果。 -/
theorem department_direction_by_unit (a : Constitution.LocalOrgans.Unit) (u c s : FactStatus) :
    let d : Direction := ⟨.established,u,.established,c,s⟩
    departmentDirection.expected a d =
      match a with
      | .province | .autonomousRegion | .municipality => u.and c
      | .autonomousPrefecture | .county | .autonomousCounty | .city | .municipalDistrict => u.and s
      | _ => .undetermined := by
  cases a <;> rfl

-- 县若误读国务院主管部门的肯定证据，就会把上级主管部门的否定证据误判为肯定。
example : departmentDirection.expected .county
    ⟨.established,.established,.established,.established,.negated⟩ = .negated := by rfl

theorem department_direction_scope (a : Constitution.LocalOrgans.Unit) (d : Direction)
    (h : d.department ≠ .established ∨ d.statutoryBasis ≠ .established) :
    departmentDirection.expected a d = .undetermined := by
  rcases h with h | h <;> simp [departmentDirection,h]

example (d : Direction) : departmentDirection.expected .town d = .undetermined := by
  simp [departmentDirection,centralRoute,upperRoute]

/-! ## 第85条沿用既有模型。固定其余证据为已核实，分别改变决定性的事实。 -/

theorem province_dispatch_necessity (n approval : FactStatus) :
    provincialPermission.expected
      ⟨localGovernmentType,dispatchedOrganType,.province,.undetermined,.established,n,
       some stateCouncilOrgId,none,none,.established,.undetermined,approval⟩ = .established ↔
      n = .established ∧ approval = .established := by
  cases n <;> cases approval <;> decide

theorem region_dispatch_approver (actor : Option OrgId) :
    let facts : DispatchFacts :=
      ⟨localGovernmentType,dispatchedOrganType,.autonomousRegion,.undetermined,.established,.established,
       actor,none,none,if actor.isSome then .established else .undetermined,.undetermined,.established⟩
    (provincialPermission.expected facts = .established ↔ actor = some stateCouncilOrgId) ∧
    (provincialPermission.expected facts = .undetermined ↔ actor = none) := by
  cases actor with
  | none => decide
  | some id =>
    by_cases h : id = stateCouncilOrgId
    · subst id; decide
    · simp [provincialPermission, provincialDispatch, dispatchAllowed, h, FactStatus.ofBool,
        localGovernmentType, dispatchedOrganType, show (id == stateCouncilOrgId) = false by simp [h]]
      decide

theorem county_office_approval_area (id : OrgId) (n : FactStatus) :
    let facts : DispatchFacts :=
      ⟨localGovernmentType,districtOfficeType,.county,.undetermined,.established,n,
       some id,some localGovernmentType,some .province,.established,.undetermined,.established⟩
    countyPermission.expected facts = n ∧
    countyPermission.expected { facts with approvalArea := some .city } = .negated := by
  cases n <;> exact ⟨rfl,rfl⟩

theorem street_office_direct_superior (id : OrgId) (n districtless upper : FactStatus) :
    streetPermission.expected
      ⟨localGovernmentType,streetOfficeType,.city,districtless,.established,n,
       some id,some localGovernmentType,none,.established,upper,.established⟩ = .established ↔
      districtless = .established ∧ upper = .established := by
  cases n <;> cases districtless <;> cases upper <;> simp [streetPermission,streetDispatch,dispatchAllowed,
    FactStatus.all_eq_established_iff, FactStatus.ofBool,localGovernmentType,streetOfficeType]

-- 主引后紧跟相应辅引。另锁定复用的第85条三款。
example :
    let citations := [townshipTitles.reading.source, townTitles.reading.source, ruralPosts.reading.source] ++
      ruralPosts.reading.supporting.map (·.source) ++ [governmentTerm.reading.source] ++
      governmentTerm.reading.supporting.map (·.source) ++ [heads.reading.source] ++
      heads.reading.supporting.map (·.source) ++ [responsibleChair.reading.source] ++
      responsibleChair.reading.supporting.map (·.source) ++ [forums.reading.source, majorDecision.reading.source] ++
      majorDecision.reading.supporting.map (·.source) ++
      [changes.reading.source, departmentProcedure.reading.source, centralRoute.reading.source,
       upperRoute.reading.source, departmentDirection.reading.source] ++
      departmentDirection.reading.supporting.map (·.source) ++
      [provincialPermission.reading.source, countyPermission.reading.source, streetPermission.reading.source]
    citations.map (fun s => (s.provision.article, s.provision.paragraph)) =
      [(70,"3"),(70,"3"),(70,"3"),(70,"3"),(70,"3"),(72,"1"),(9,"1"),(77,"1"),(70,"1"),(70,"2"),(70,"3"),(70,"3"),(77,"1"),(77,"2"),
       (77,"1"),(78,"1"),(78,"1"),(78,"1"),(79,"3"),(79,"3"),(83,"1"),(83,"2"),(83,"1"),(83,"2"),
       (85,"1"),(85,"2"),(85,"3")] := by rfl

end CnLaw.Semantics.LocalOrganization.GovernmentStructure
