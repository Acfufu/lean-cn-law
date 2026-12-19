import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国人民防空法》城市防护规划与疏散（2009-08-27 修正）
https://gdb.fujian.gov.cn/xxgk/zfxxgk/zc/flfg/202301/t20230106_6087841.htm

第11至13条核对规定机关、城市方案与工程规划。第37至40条分开核对统一组织、
命令、计划、选址、安置物资准备及农村实施。每项事实指向同一事项和阶段，
证据不足或冲突填未定。只核各条所列条件，不判断文书效力、责任或处罚。
-/

namespace CnLaw.Semantics.AirDefensePlanning.Evacuation
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans (Level)
open FactStatus

@[legal_auxiliary "仅在适用范围已确证时返回待评价的三值结果"]
private def inScope (scope result : FactStatus) : FactStatus :=
  if scope = established then result else undetermined

/-! ## 城市防护的规定机关与地方规划 -/

@[legal_model] def issuers : LegalModel (List OrgId) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 11 "2"
       "城市的防护类别、防护标准，由国务院、中央军事委员会规定。"
     methods := [.literal]
     conclusion := "两机关并列，核对规定依据时须查两者。"
     scopeNote := "不推断联合行文形式或审批顺序。" },
   [stateCouncilOrgId, centralMilitaryCommissionOrgId]⟩

@[legal_model] def issuerTerms : LegalModel.EnumerationMapping issuers :=
  { entries := [("国务院", [stateCouncilOrgId]), ("中央军事委员会", [centralMilitaryCommissionOrgId])] }

@[legal_model, legal_organization_use] def issuerRefs : OrganizationReferences issuerTerms :=
  ⟨fun id => some (.organization id)⟩

@[legal_model, legal_non_action] inductive CityMatter where
  | category -- 城市防护类别
  | standard -- 城市防护标准
  deriving DecidableEq

@[legal_model] def cityMatters : LegalModel (List CityMatter) :=
  ⟨{ source := issuers.reading.source
     methods := [.literal]
     conclusion := "防护类别和防护标准均在规定范围内。"
     scopeNote := "只列城市防护事项，不延伸到具体工程验收。" },
   [.category, .standard]⟩

@[legal_model] def matterTerms : LegalModel.EnumerationMapping cityMatters :=
  { entries := [("防护类别", [.category]), ("防护标准", [.standard])] }

@[legal_model] def cityBasis : LegalModel ((OrgId → CityMatter → FactStatus) → FactStatus) :=
  ⟨{ source := issuers.reading.source
     methods := [.literal]
     conclusion := "逐机关核对两事项的规定依据，不能以类别依据替代标准依据。"
     scopeNote := "只查两事项的法定机关依据是否齐备，不决定城市属于哪一类。"
     externalFacts := ["逐项核定该机关是否参与规定该事项。"] },
   fun basis => all (issuers.expected.map fun org => all (cityMatters.expected.map (basis org)))⟩

theorem city_defense_basis_iff (b : OrgId → CityMatter → FactStatus) :
    cityBasis.expected b = established ↔
      (b stateCouncilOrgId .category = established ∧ b stateCouncilOrgId .standard = established) ∧
      (b centralMilitaryCommissionOrgId .category = established ∧
       b centralMilitaryCommissionOrgId .standard = established) := by
  simp [cityBasis, issuers, cityMatters, FactStatus.all, and_eq_established_iff]

/-- 分别输出两项内容是否齐备、组织演习的必要性条件是否具备。 -/
@[legal_model] def drill :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 12 "1"
       "城市人民政府应当制定防空袭方案及实施计划，必要时可以组织演习。"
     methods := [.literal]
     conclusion := "必要时只修饰组织演习，制定方案及实施计划的义务独立。"
     scopeNote := "仅核城市人民政府，不从可以推出必须演习。"
     externalFacts := ["城市人民政府身份、防空袭方案及实施计划是否制定、演习必要性。"] },
   fun city scheme plan need => (inScope city (scheme.and plan), inScope city need)⟩

theorem city_drill_independence (s p n : FactStatus) :
    ((drill.expected established s p n).1 = established ↔ s = established ∧ p = established) ∧
    (drill.expected established s p n).2 = n := by
  exact ⟨and_eq_established_iff s p, rfl⟩

/-- 已纳入同一规划却确认未制定时，两项记录矛盾。 -/
@[legal_model] def worksPlan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 13 "1"
       "城市人民政府应当制定人民防空工程建设规划，并纳入城市总体规划。"
     methods := [.literal]
     conclusion := "制定和纳入须兼具。已制定不能代替纳入。"
     scopeNote := "只核城市人民政府两项要求，不推断规划审批效力。"
     assumptions := ["纳入指将同一已制定规划纳入，记录冲突留待核实。"]
     externalFacts := ["城市人民政府身份、制定及纳入事实。"] },
   fun city made included =>
     inScope city (if made = negated ∧ included = established then undetermined
                  else made.and included)⟩

theorem defense_works_plan_iff (c m i : FactStatus) :
    worksPlan.expected c m i = established ↔
      c = established ∧ m = established ∧ i = established := by
  cases c <;> cases m <;> cases i <;> decide

theorem defense_plans_unresolved (c s p n : FactStatus) :
    worksPlan.expected c negated established = undetermined ∧
    (c ≠ established → drill.expected c s p n = (undetermined, undetermined) ∧
      worksPlan.expected c s p = undetermined) := by
  cases c <;> simp [worksPlan, drill, inScope]

/-! ## 统一组织、国家命令与城市计划 -/

/-- 人民政府身份独立核实。县级以上包含县级，层级缺证用 none。 -/
@[legal_model] def atCounty (government : FactStatus) (level : Option Level) : FactStatus :=
  match level with
  | some .county | some .aboveCounty => government
  | some .belowCounty => negated
  | none => undetermined

@[legal_model] def coordination :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 37 "1"
       "人民防空疏散由县级以上人民政府统一组织。"
     methods := [.literal]
     conclusion := "须由县级或更高层级的人民政府统一组织。"
     scopeNote := "候选机关不合或层级不明时，不能据此判断整体组织情况。"
     externalFacts := ["候选人民政府身份、层级及其统一组织事实。"] },
   fun g l organized => inScope (atCounty g l) organized⟩

/-- 对同一次疏散中某组织的行动，核对组织与命令，并单列命令依据及擅动情况。 -/
@[legal_model] def execution :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 37 "2"
       "人民防空疏散必须根据国家发布的命令实施，任何组织不得擅自行动。"
     methods := [.literal, .systematic]
     supporting := [⟨coordination.reading.source, .relatedProvision, "另查统一组织要求。"⟩]
     conclusion := "首项合查统一组织和按国家命令实施，另列命令依据与所查组织擅自行动情况。"
     scopeNote := "统一组织与具体组织的行动分属不同判断，不从有命令推定无人擅动。"
     externalFacts := ["组织机关身份、层级、统一组织、是否依据国家命令实施及所查组织是否擅动。"] },
   fun g l organized order unilateral =>
     (inScope (atCounty g l) ((coordination.expected g l organized).and order), order, unilateral)⟩

theorem evacuation_command_iff (g o d u : FactStatus) (l : Option Level) :
    (execution.expected g l o d u).1 = established ↔
      g = established ∧ (l = some .county ∨ l = some .aboveCounty) ∧
      o = established ∧ d = established := by
  cases l with
  | none => simp [execution, inScope, atCounty]
  | some l => cases l <;> cases g <;>
      simp [execution, coordination, inScope, atCounty, and_eq_established_iff]

/-- 输出按需组织制定的触发条件、在该条件下组织有关部门制定的履行情况。 -/
@[legal_model] def evacuationPlan :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 38 "1"
       "城市人民防空疏散计划，由县级以上人民政府根据需要组织有关部门制定。"
     methods := [.literal]
     conclusion := "按需启动，核对法定层级及组织有关部门制定的事实。"
     scopeNote := "仅限城市疏散计划，不以计划替代实施命令。"
     externalFacts := ["人民政府身份、层级、需要、是否组织有关部门制定计划。"] },
   fun g l need prepared =>
     let trigger := inScope (atCounty g l) need
     (trigger, inScope trigger prepared)⟩

theorem evacuation_plan_trigger (g n p : FactStatus) (l : Option Level) :
    (evacuationPlan.expected g l n p).2 = established ↔
      g = established ∧ (l = some .county ∨ l = some .aboveCounty) ∧
      n = established ∧ p = established := by
  cases l with
  | none => simp [evacuationPlan, inScope, atCounty]
  | some l => cases l <;> cases g <;> cases n <;> simp [evacuationPlan, inScope, atCounty]

/-- 按需组织制定计划与统一组织均已确认，命令依据仍须单查。 -/
theorem evacuation_plan_not_order (d u : FactStatus) :
    evacuationPlan.expected established (some .county) established established =
      (established, established) ∧
    execution.expected established (some .county) established d u = (d, d, u) := by
  cases d <;> exact ⟨rfl, rfl⟩

/-- 预定地区相对于本行政区域的位置及其对应的决定层级。 -/
@[legal_model, legal_non_action] inductive DistrictRule where
  | withinSame -- 区内由本级人民政府确定
  | crossingHigher -- 跨区由上一级人民政府确定
  deriving DecidableEq

@[legal_model] def districtRules : LegalModel (List DistrictRule) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 38 "2"
       "预定的疏散地区，在本行政区域内的，由本级人民政府确定；跨越本行政区域的，由上一级人民政府确定。"
     methods := [.literal]
     conclusion := "同一区域基准下，区内和跨区分别对应本级和上一级人民政府。"
     scopeNote := "只指确定预定疏散地区，不能据此改换计划制定机关。" },
   [.withinSame, .crossingHigher]⟩

@[legal_model] def districtTerms : LegalModel.EnumerationMapping districtRules :=
  { entries := [("在本行政区域内的，由本级人民政府确定", [.withinSame]),
                ("跨越本行政区域的，由上一级人民政府确定", [.crossingHigher])] }

/-- 输出该地区应由本级、上一级人民政府确定的两个判断。 -/
@[legal_model] def district : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := districtRules.reading.source
     methods := [.literal]
     conclusion := "两种位置互斥。要求对应位置有正面证据，不能仅凭否定另一位置推定。"
     scopeNote := "只判断应由谁确定，不判断实际决定是否有效。"
     assumptions := ["两项均肯定或均否定时，不能可靠地定位地区。"]
     externalFacts := ["同一预定地区在区内、跨区的证据状态。"] },
   fun inside across =>
     let evidence := fun rule => match rule with
       | DistrictRule.withinSame => inside
       | .crossingHigher => across
     match districtRules.expected.filter (fun rule => evidence rule == established) with
     | [.withinSame] => (established, negated)
     | [.crossingHigher] => (negated, established)
     | _ => (undetermined, undetermined)⟩

theorem evacuation_district_split (i a : FactStatus) :
    (district.expected i a = (established, negated) ↔ i = established ∧ a ≠ established) ∧
    (district.expected i a = (negated, established) ↔ a = established ∧ i ≠ established) := by
  cases i <;> cases a <;> decide

theorem evacuation_district_unresolved (i a : FactStatus) :
    district.expected i a = (undetermined, undetermined) ↔
      (i = established ↔ a = established) := by
  cases i <;> cases a <;> decide

/-! ## 城市疏散准备与农村实施 -/

@[legal_model, legal_non_action] inductive Preparation where
  | settlement -- 城市疏散人口安置
  | logistics -- 物资储运
  | supply -- 物资供应
  deriving DecidableEq

@[legal_model] def preparations : LegalModel (List Preparation) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 39 "1"
       "县级以上人民政府应当组织有关部门和单位，做好城市疏散人口安置和物资储运、供应的准备工作。"
     methods := [.literal]
     conclusion := "储运和供应共用物资这一限定，另有人口安置。"
     scopeNote := "核对准备事项，不要求已实际疏散。" },
   [.settlement, .logistics, .supply]⟩

@[legal_model] def preparationTerms : LegalModel.EnumerationMapping preparations :=
  { entries := [("城市疏散人口安置", [.settlement]), ("物资储运", [.logistics]), ("供应", [.supply])] }

@[legal_model] def readiness :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → (Preparation → FactStatus) →
      FactStatus) :=
  ⟨{ source := preparations.reading.source
     methods := [.literal]
     conclusion := "县级以上人民政府须组织有关部门和单位，且各项准备均须做好。"
     scopeNote := "不把第38条计划的需要条件移到本条。"
     externalFacts := ["人民政府身份、层级、是否分别组织有关部门和单位、各项准备情况。"] },
   fun g l departments units ready =>
     inScope (atCounty g l) (departments.and (units.and (all (preparations.expected.map ready))))⟩

theorem evacuation_readiness_iff (g d u : FactStatus) (l : Option Level) (r : Preparation → FactStatus) :
    readiness.expected g l d u r = established ↔
      g = established ∧ (l = some .county ∨ l = some .aboveCounty) ∧
      d = established ∧ u = established ∧ r .settlement = established ∧
      r .logistics = established ∧ r .supply = established := by
  cases l with
  | none => simp [readiness, atCounty, inScope]
  | some l => cases l <;> cases g <;>
      simp [readiness, preparations, atCounty, inScope, FactStatus.all, and_eq_established_iff]

theorem evacuation_actor_unresolved (g o n d u : FactStatus) (l : Option Level)
    (r : Preparation → FactStatus)
    (h : g ≠ established ∨ l = none ∨ l = some .belowCounty) :
    coordination.expected g l o = undetermined ∧
    execution.expected g l o d u = (undetermined, d, u) ∧
    evacuationPlan.expected g l n o = (undetermined, undetermined) ∧
    readiness.expected g l d u r = undetermined := by
  have hs : atCounty g l ≠ established := by
    cases l with
    | none => simp [atCounty]
    | some l => cases l <;> simp_all [atCounty]
  simp [coordination, execution, evacuationPlan, readiness, inScope, hs]

/-- 已核为农村人口。就近原则和当地组织实施另查，不把统一组织层级移给当地政府。 -/
@[legal_model] def rural :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_031", "2009-08-27"⟩ 40 "1"
       "农村人口在有必要疏散时，由当地人民政府按照就近的原则组织实施。"
     methods := [.literal, .systematic]
     supporting := [⟨coordination.reading.source, .relatedProvision, "统一组织与当地组织实施分别核查。"⟩]
     conclusion := "必要时由当地人民政府组织实施，另核是否符合就近原则。"
     scopeNote := "首项为当地政府的实施条件，次项为该条件下的履行。不判断统一组织和国家命令。"
     externalFacts := ["当地人民政府身份、疏散必要性、组织实施、是否符合就近原则。"] },
   fun government need organized nearby =>
     let trigger := inScope government need
     (trigger, inScope trigger (organized.and nearby))⟩

theorem rural_evacuation_iff (g n o p : FactStatus) :
    (rural.expected g n o p).2 = established ↔
      g = established ∧ n = established ∧ o = established ∧ p = established := by
  cases g <;> cases n <;> simp [rural, inScope, and_eq_established_iff]

/-- 当地政府已组织就近实施，也不能由县级以下机关的情况证明统一组织。 -/
theorem rural_coordination_distinct (o p : FactStatus) :
    coordination.expected established (some .belowCounty) o = undetermined ∧
    rural.expected established established established p = (established, p) ∧
    rural.expected established undetermined o p = (undetermined, undetermined) := by
  exact ⟨rfl, by cases p <;> rfl, rfl⟩

/-! ## 第37、38、40条各项输出的三值边界 -/

/-- 所有层级分别保留命令和擅动事实。高于县级的政府已组织且有令时，
把命令填入末项会将下例的未擅动误报为擅动。 -/
theorem evacuation_execution_facts (g o d u : FactStatus) (l : Option Level) :
    (execution.expected g l o d u).2.1 = d ∧
    (execution.expected g l o d u).2.2 = u := by
  exact ⟨rfl, rfl⟩

example : execution.expected established (some .aboveCounty) established established negated =
    (established, established, negated) := by rfl

/-- 县级及以上政府的统一组织事实原样保留，合查结果只取组织与命令的三值合取。 -/
theorem evacuation_coordination_values (o d u : FactStatus) (l : Option Level)
    (h : l = some .county ∨ l = some .aboveCounty) :
    coordination.expected established l o = o ∧
    (execution.expected established l o d u).1 = o.and d := by
  rcases h with rfl | rfl <;> exact ⟨rfl, rfl⟩

/-- 城市计划仅在合格政府确有需要时评价履行。下例无需启动，改为未定、未履行会同时错判两项。 -/
theorem evacuation_plan_values (g n p : FactStatus) (l : Option Level) :
    evacuationPlan.expected g l n p =
      if g = established ∧ (l = some .county ∨ l = some .aboveCounty) then
        (n, if n = established then p else undetermined)
      else (undetermined, undetermined) := by
  cases l with
  | none => simp [evacuationPlan, inScope, atCounty]
  | some l => cases l <;> cases g <;> simp [evacuationPlan, inScope, atCounty]

example : evacuationPlan.expected established (some .county) negated established =
    (negated, undetermined) := by rfl

/-- 当地政府确需疏散时才合查组织与就近。下例无需疏散，改为未定、未履行会同时错判两项。 -/
theorem rural_evacuation_values (g n o p : FactStatus) :
    rural.expected g n o p =
      if g = established then
        (n, if n = established then o.and p else undetermined)
      else (undetermined, undetermined) := by
  cases g <;> simp [rural, inScope]

example : rural.expected established negated established established =
    (negated, undetermined) := by rfl

example : evacuationPlan.expected established (some .county) established established =
    (established, established) ∧
    execution.expected established (some .county) established negated established =
      (negated, negated, established) := by decide

example : readiness.expected established (some .county) established established
    (fun p => if p = .supply then undetermined else established) = undetermined := by decide

-- 两个明列机关的引用均须保留具体身份。
example : issuers.expected.map issuerRefs.referent =
    [some (.organization stateCouncilOrgId), some (.organization centralMilitaryCommissionOrgId)] := by
  rfl

-- 按正文顺序列出每个模型的主引及其紧随的辅引，锁定条款位置。
example :
    let citations := [issuers.reading, cityMatters.reading, cityBasis.reading, drill.reading,
      worksPlan.reading, coordination.reading, execution.reading, evacuationPlan.reading,
      districtRules.reading, district.reading, preparations.reading, readiness.reading, rural.reading]
    (citations.flatMap fun r => r.source :: r.supporting.map (·.source)).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(11, "2"), (11, "2"), (11, "2"), (12, "1"), (13, "1"), (37, "1"),
       (37, "2"), (37, "1"), (38, "1"), (38, "2"), (38, "2"), (39, "1"),
       (39, "1"), (40, "1"), (37, "1")] := by rfl

end CnLaw.Semantics.AirDefensePlanning.Evacuation
