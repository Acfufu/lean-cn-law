import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国节约能源法》部门节能规划与公共机构履责

2018-10-26 第二次修正并施行。第34、41条查规划与监管分工，第46条查营运限制与检测监管，
第47至49条查公共机构资格、规划、报告及定额。按同一事项输入，单项证据冲突或缺失记未定。
主体、地域或事项不在本项核查范围时，不对该主体的履行情况作结论。独立要件仍可核对。
-/

namespace CnLaw.Semantics.Ecology.EnergyPlanning.SectorDuties
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans

/-- 限定某项履职评价的适用范围。 -/
@[legal_model] def assess (scope evidence : FactStatus) : FactStatus :=
  if scope = .established then evidence else .undetermined

/-- 同一地方建设主管部门的辖区监管依据、会同编制情况、规划内容分别核对。 -/
@[legal_model] def buildingPlan : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 34 "3"
       "县级以上地方各级人民政府建设主管部门会同同级管理节能工作的部门编制本行政区域内的建筑节能规划。建筑节能规划应当包括既有建筑节能改造计划。"
     supporting := [⟨.inEdition ⟨"cn_07_011", "2018-10-26"⟩ 34 "2"
       "县级以上地方各级人民政府建设主管部门负责本行政区域内建筑节能的监督管理工作。", .relatedProvision, "同一主体在辖区内另负监管职责。"⟩]
     methods := [.literal, .systematic]
     conclusion := "监管职责不以会同为前提。单独编制不满足会同要求，内容另查。"
     scopeNote := "针对本次送核的建筑节能规划。首项只查第2款职责范围，后两项评价履行。"
     externalFacts := ["县级以上地方建设主管部门、辖区相符、实际编制、同级节能部门参与编制、列入既有建筑节能改造计划。"] },
   fun dept localArea drafted peer retrofit =>
     let scope := dept.and localArea
     (scope, assess scope (drafted.and peer), assess scope retrofit)⟩

theorem building_energy_plan_checks (d a w p r : FactStatus) :
    buildingPlan.expected d a w p r =
      (d.and a, if d = .established ∧ a = .established then w.and p else .undetermined,
       if d = .established ∧ a = .established then r else .undetermined) := by
  cases d <;> cases a <;> rfl

theorem building_energy_solo_draft (r : FactStatus) :
    buildingPlan.expected .established .established .established .negated r =
      (.established, .negated, r) := rfl

@[legal_model] def transportPlan : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 41 "2"
       "国务院有关交通运输主管部门会同国务院管理节能工作的部门分别制定相关领域的节能规划。"
     supporting := [⟨.inEdition ⟨"cn_07_011", "2018-10-26"⟩ 41 "1"
       "国务院有关交通运输主管部门按照各自的职责负责全国交通运输相关领域的节能监督管理工作。", .relatedProvision, "按各自职责识别对应领域。"⟩]
     methods := [.literal, .systematic]
     conclusion := "逐领域返回监管职责依据与会同制定情况。只有后者要求国务院管理节能工作的部门参加。"
     scopeNote := "其他领域的规划不能替代本领域的规划。"
     externalFacts := ["国务院有关交通运输主管部门、领域属其职责、本领域规划制定、国务院节能部门共同制定。"] },
   fun dept field made joint =>
     let scope := dept.and field
     (scope, assess scope (made.and joint))⟩

theorem transport_energy_competence (d f m j : FactStatus) :
    transportPlan.expected d f m j =
      (d.and f, if d = .established ∧ f = .established then m.and j else .undetermined) := by
  cases d <;> cases f <;> rfl

theorem transport_energy_joint_requirement (j : FactStatus) :
    transportPlan.expected .established .established .established j = (.established, j) ∧
    transportPlan.expected .established .established .negated j = (.established, .negated) := by
  cases j <;> decide

/-- 分别返回不达标事实、用于营运的禁令及检测监管职责依据。 -/
@[legal_model] def fuelLimit : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 46 "1"
       "国务院有关部门制定交通运输营运车船的燃料消耗量限值标准；不符合标准的，不得用于营运。"
     supporting := [⟨.inEdition ⟨"cn_07_011", "2018-10-26"⟩ 46 "2"
       "国务院有关交通运输主管部门应当加强对交通运输营运车船燃料消耗检测的监督管理。", .relatedProvision, "检测监管不限于已查明超限的车船。"⟩]
     methods := [.literal, .systematic]
     conclusion := "检测监管按对象和主管部门核定，不以检测不合格为前提。营运禁令不取决于监管者身份。"
     scopeNote := "不合格按适用标准另核。禁令否定不授予营运许可。不确定具体标准制定机关。"
     externalFacts := ["属交通运输营运车船、符合适用限值标准、属国务院有关交通运输主管部门。"] },
   fun vehicle meets dept => (meets.not, assess vehicle meets.not, dept.and vehicle)⟩

theorem carrier_fuel_bar_and_oversight (v m d : FactStatus) :
    fuelLimit.expected v m d =
      (m.not, if v = .established then m.not else .undetermined, v.and d) := by
  cases v <;> cases d <;> rfl

theorem carrier_fuel_unknown_test (d : FactStatus) :
    fuelLimit.expected .established .undetermined d = (.undetermined, .undetermined, d) ∧
    fuelLimit.expected .established .negated d = (.established, .established, d) ∧
    fuelLimit.expected .established .established d = (.negated, .negated, d) := by
  cases d <;> decide

/-- 第47条第2款的组织类别。 -/
@[legal_model, legal_non_action] inductive BodyKind where
  | organ
  | institution
  | group
  deriving DecidableEq, Repr

@[legal_model] def bodies : LegalModel (List BodyKind) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 47 "2" "国家机关、事业单位和团体组织"
     methods := [.literal]
     conclusion := "三类组织任选其一。"
     scopeNote := "只列本法公共机构定义中的组织，不推定资金来源。" },
   [.organ, .institution, .group]⟩

@[legal_model] def bodyTerms : LegalModel.EnumerationMapping bodies :=
  { entries := [("国家机关", [.organ]), ("事业单位", [.institution]), ("团体组织", [.group])] }

/-- 同一经费口径下财政性资金的使用范围。 -/
@[legal_model, legal_non_action] inductive Funding where
  | full
  | part
  deriving DecidableEq, Repr

@[legal_model] def fundingModes : LegalModel (List Funding) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 47 "2" "全部或者部分使用财政性资金"
     methods := [.literal]
     conclusion := "部分使用也符合资金要求。"
     scopeNote := "部分指部分而非全部，不设比例下限。" }, [.full, .part]⟩

@[legal_model] def fundingTerms : LegalModel.EnumerationMapping fundingModes :=
  { entries := [("全部", [.full]), ("部分", [.part])] }

@[legal_model] def publicBody : LegalModel
    ((BodyKind → FactStatus) → (Funding → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 47 "2"
       "本法所称公共机构，是指全部或者部分使用财政性资金的国家机关、事业单位和团体组织。"
     methods := [.literal]
     conclusion := "组织与资金两组条件均须满足。全部与部分同时肯定时留待核实。"
     scopeNote := "仅判断本法资格。资金冲突优先退回核查是证据处理约定。"
     externalFacts := ["组织类别和同一口径下财政性资金使用情况。"] },
   fun b f =>
     if f .full = .established ∧ f .part = .established then .undetermined
     else (bodies.expected.foldr (fun k s => (b k).or s) FactStatus.negated).and
       (fundingModes.expected.foldr (fun k s => (f k).or s) FactStatus.negated)⟩

theorem energy_public_body_criteria (b : BodyKind → FactStatus) (f : Funding → FactStatus) :
    publicBody.expected b f =
      (if f .part = .established ∧ f .full = .established then .undetermined
       else ((f .full).or (f .part)).and (((b .organ).or (b .institution)).or (b .group))) := by
  unfold publicBody bodies fundingModes
  dsimp only [List.foldr]
  cases b .organ <;> cases b .institution <;> cases b .group <;>
    cases f .full <;> cases f .part <;> rfl

theorem energy_partial_funding (b : BodyKind → FactStatus) (h : b .institution = .established)
    (x : FactStatus) :
    publicBody.expected b (fun k => if k = .part then .established else x) =
      if x = .established then .undetermined else .established := by
  rw [energy_public_body_criteria, h]
  cases b .organ <;> cases b .group <;> cases x <;> rfl

/-- 机关事务管理机构所属政府。地方分支仅含县级及以上。 -/
@[legal_model, legal_non_action] inductive ParentGov where
  | central
  | countyOrAbove
  deriving DecidableEq, Repr

@[legal_model] def planLevels : LegalModel (List ParentGov) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 48 "1"
       "国务院和县级以上地方各级人民政府管理机关事务工作的机构"
     methods := [.literal]
     conclusion := "机关事务管理机构所属政府有中央和地方两路，地方包括县级。"
     scopeNote := "只列所属政府，实际履职主体仍为管理机关事务工作的机构。" },
   [.central, .countyOrAbove]⟩

@[legal_model] def planTerms : LegalModel.EnumerationMapping planLevels :=
  { entries := [("国务院", [.central]), ("县级以上地方各级人民政府", [.countyOrAbove])] }

@[legal_model, legal_organization_use] def planRefs : OrganizationReferences planTerms :=
  ⟨fun | .central => some (.organization stateCouncilOrgId)
       | .countyOrAbove => some (.organizationType localGovernmentType)⟩

/-- 对同一机构核所属政府。两路同时肯定表示归属记录冲突。 -/
@[legal_model] def officeScope (levels : List ParentGov) (o : ParentGov → FactStatus) : FactStatus :=
  if o .central = .established ∧ o .countyOrAbove = .established then .undetermined
  else levels.foldr (fun k s => (o k).or s) .negated

/-- 对同一份本级规划，分别记录制定、组织实施和改造计划内容。 -/
@[legal_model] structure PlanReview where
  preparation : FactStatus
  implementation : FactStatus
  retrofit : FactStatus
  deriving DecidableEq

@[legal_model] def institutionPlan : LegalModel
    ((ParentGov → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus → PlanReview) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 48 "1"
       "国务院和县级以上地方各级人民政府管理机关事务工作的机构会同同级有关部门制定和组织实施本级公共机构节能规划。公共机构节能规划应当包括公共机构既有建筑节能改造计划。"
     methods := [.literal]
     conclusion := "制定和组织实施各查一次会同。规划内容可独立检查。"
     scopeNote := "只评价送核的本级公共机构节能规划，不能用一般建筑改造计划推定本项内容齐备。"
     externalFacts := ["国务院或县级以上地方政府机关事务管理机构、本级相符、会同同级有关部门制定、会同同级有关部门组织实施、列入公共机构既有建筑节能改造计划。"] },
   fun affiliation level made implemented retrofit =>
     let office := officeScope planLevels.expected affiliation
     let scope := office.and level
     ⟨assess scope made, assess scope implemented, assess scope retrofit⟩⟩

theorem institution_energy_plan_scope (org : ParentGov → FactStatus) (l m i r : FactStatus) :
    institutionPlan.expected org l m i r =
      if officeScope planLevels.expected org = .established ∧ l = .established then ⟨m, i, r⟩
      else ⟨.undetermined, .undetermined, .undetermined⟩ := by
  simp only [institutionPlan]
  cases officeScope planLevels.expected org <;> cases l <;> rfl

theorem distinct_energy_retrofits (general specific : FactStatus) :
    (buildingPlan.expected .established .established .established .established general).2.2 = general ∧
    institutionPlan.expected (fun k => FactStatus.ofBool (k == .countyOrAbove)) .established .established .negated specific =
      ⟨.established, .negated, specific⟩ := by
  exact ⟨rfl, rfl⟩

/-- 年度目标与实施方案的制定、计量与监测管理的加强、报告报送分别取证。
年度和去向针对同一份报告，未报时可核草稿和拟送对象。 -/
@[legal_model] structure AnnualFile where
  target : FactStatus
  scheme : FactStatus
  metering : FactStatus
  monitoring : FactStatus
  submitted : FactStatus
  previousYear : FactStatus
  sameLevelOffice : FactStatus

@[legal_model] structure Duties where
  target : FactStatus
  scheme : FactStatus
  metering : FactStatus
  monitoring : FactStatus
  report : FactStatus
  deriving DecidableEq

@[legal_model] def annualReview : LegalModel
    ((BodyKind → FactStatus) → (Funding → FactStatus) → AnnualFile → Duties) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 49 "1"
       "公共机构应当制定年度节能目标和实施方案，加强能源消费计量和监测管理，向本级人民政府管理机关事务工作的机构报送上年度的能源消费状况报告。"
     supporting := [⟨publicBody.reading.source, .relatedProvision, "按第47条第2款核定公共机构。"⟩]
     methods := [.literal, .systematic]
     conclusion := "上年度和本级机关事务管理机构同时限定报送。其他工作完成不能替代报送。"
     scopeNote := "仅评价本次年度工作及该份能源消费状况报告，未核定资格时各项未决。不判断是否逾期。"
     externalFacts := ["组织与资金情况、年度目标、实施方案、计量、监测、实际报送、报告所属年度和收件对象。"] },
   fun b f a =>
     if publicBody.expected b f = .established then
       ⟨a.target, a.scheme, a.metering, a.monitoring,
         a.submitted.and (a.previousYear.and a.sameLevelOffice)⟩
     else ⟨.undetermined, .undetermined, .undetermined, .undetermined, .undetermined⟩⟩

theorem energy_annual_outside (b : BodyKind → FactStatus) (f : Funding → FactStatus)
    (a : AnnualFile) (h : publicBody.expected b f ≠ .established) :
    annualReview.expected b f a =
      ⟨.undetermined, .undetermined, .undetermined, .undetermined, .undetermined⟩ := by
  simp [annualReview, h]

theorem energy_annual_components (b : BodyKind → FactStatus) (f : Funding → FactStatus)
    (a : AnnualFile) (h : publicBody.expected b f = .established) :
    annualReview.expected b f a =
      ⟨a.target, a.scheme, a.metering, a.monitoring,
       if a.submitted = .negated ∨ a.previousYear = .negated ∨ a.sameLevelOffice = .negated
       then .negated
       else if a.submitted = .established ∧ a.previousYear = .established ∧
         a.sameLevelOffice = .established then .established else .undetermined⟩ := by
  simp only [annualReview, h, ite_true]
  cases a.submitted <;> cases a.previousYear <;> cases a.sameLevelOffice <;> rfl

theorem energy_partial_wrong_recipient (a : AnnualFile) :
    (annualReview.expected (fun k => FactStatus.ofBool (k == .institution))
      (fun k => FactStatus.ofBool (k == .part))
      { a with submitted := .established, previousYear := .established,
               sameLevelOffice := .negated }) =
      ⟨a.target, a.scheme, a.metering, a.monitoring, .negated⟩ := rfl

@[legal_model] def quotaLevels : LegalModel (List ParentGov) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 49 "2"
       "国务院和县级以上地方各级人民政府管理机关事务工作的机构"
     methods := [.literal]
     conclusion := "机关事务管理机构所属政府有中央和地方两路，地方包括县级。"
     scopeNote := "只列所属政府，实际履职主体仍为管理机关事务工作的机构。" },
   [.central, .countyOrAbove]⟩

@[legal_model] def quotaTerms : LegalModel.EnumerationMapping quotaLevels :=
  { entries := [("国务院", [.central]), ("县级以上地方各级人民政府", [.countyOrAbove])] }

@[legal_model, legal_organization_use] def quotaRefs : OrganizationReferences quotaTerms :=
  ⟨fun | .central => some (.organization stateCouncilOrgId)
       | .countyOrAbove => some (.organizationType localGovernmentType)⟩

/-- 核查同一份本级定额及支出标准。履职主体分开取证。 -/
@[legal_model] def quotaReview : LegalModel
    ((ParentGov → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 49 "2"
       "国务院和县级以上地方各级人民政府管理机关事务工作的机构会同同级有关部门按照管理权限，制定本级公共机构的能源消耗定额，财政部门根据该定额制定能源消耗支出标准。"
     methods := [.literal]
     conclusion := "分别核对定额制定程序、财政部门对该定额的实际使用和两环节衔接。"
     scopeNote := "核本级定额和支出标准，草案也可核其依据。程序欠缺不推断定额无效，也不抹去实际引用。"
     externalFacts := ["法定层级机关事务管理机构、管理权限、会同同级有关部门制定、财政部门、已制定支出标准、送核文本以该定额为依据。"] },
   fun affiliation power joint finance issued based =>
     let office := officeScope quotaLevels.expected affiliation
     let quota := assess office (power.and joint)
     let spending := assess finance (issued.and based)
     (quota, spending, assess (office.and finance) (quota.and spending))⟩

theorem energy_quota_two_roles (org : ParentGov → FactStatus) (p j f i b : FactStatus) :
    let o := officeScope quotaLevels.expected org
    quotaReview.expected org p j f i b =
      (if o = .established then p.and j else .undetermined,
       if f = .established then i.and b else .undetermined,
       if o = .established ∧ f = .established then (p.and j).and (i.and b) else .undetermined) := by
  simp only [quotaReview]
  cases officeScope quotaLevels.expected org <;> cases f <;> rfl

theorem energy_quota_missing_peer (b : FactStatus) :
    quotaReview.expected (fun k => FactStatus.ofBool (k == .central)) .established .negated .established .established b =
      (.negated, b, .negated) := by
  cases b <;> rfl

theorem energy_office_affiliation (o : ParentGov → FactStatus) :
    let expected := if o .central = .established ∧ o .countyOrAbove = .established then
        FactStatus.undetermined else (o .countyOrAbove).or (o .central)
    officeScope planLevels.expected o = expected ∧ officeScope quotaLevels.expected o = expected := by
  simp only [officeScope, planLevels, quotaLevels, List.foldr]
  cases o .central <;> cases o .countyOrAbove <;> exact ⟨rfl, rfl⟩

-- 两处所属政府都须链接到登记的机关或类别。
example :
    [planRefs.referent .central, planRefs.referent .countyOrAbove,
     quotaRefs.referent .central, quotaRefs.referent .countyOrAbove] =
    [some (.organization stateCouncilOrgId), some (.organizationType localGovernmentType),
     some (.organization stateCouncilOrgId), some (.organizationType localGovernmentType)] := rfl

-- 按条款顺序锁定主引和辅引位置，包括没有辅引的模型。
example :
    [buildingPlan.reading, transportPlan.reading, fuelLimit.reading, bodies.reading,
     fundingModes.reading, publicBody.reading, planLevels.reading, institutionPlan.reading,
     annualReview.reading, quotaLevels.reading, quotaReview.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
      [((34,"3"),[(34,"2")]), ((41,"2"),[(41,"1")]), ((46,"1"),[(46,"2")]),
       ((47,"2"),[]), ((47,"2"),[]), ((47,"2"),[]), ((48,"1"),[]), ((48,"1"),[]),
       ((49,"1"),[(47,"2")]), ((49,"2"),[]), ((49,"2"),[])] := rfl

end CnLaw.Semantics.Ecology.EnergyPlanning.SectorDuties
