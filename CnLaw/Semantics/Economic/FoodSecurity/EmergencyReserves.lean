import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Economic.FoodSecurity.Supply

/-!
# 《中华人民共和国粮食安全保障法》储备报告、市场投放与应急准备
2023-12-29 通过，2024-06-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_a42c9f9bfd5c4cdb9b7a4823a204f015.html

第34、38、40条区分报告、收储与投放，第44、47条核对应急能力，
第48、49条区分预案程序与异常报告。每次针对同一辖区、事项和时点。
身份不符或待核时沿用 Supply 的未定处理。证据冲突未解的事实输入未定。
-/

namespace CnLaw.Semantics.FoodSecurity.EmergencyReserves
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans (Level localGovernmentType)
open Supply (scopedFact)
open FactStatus

/-- 年度国有资产报告列入储备情况、将该情况报本级人大常委会，分别核对。 -/
@[legal_model] def annualReport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 34 "1"
       "县级以上人民政府应当将政府粮食储备情况列为年度国有资产报告内容，向本级人民代表大会常务委员会报告。"
     methods := [.literal]
     conclusion := "仅在年度报告列入且已向本级人大常委会报告时确认两项均完成。"
     scopeNote := "不以向上级报告替代本级报告。"
     externalFacts := ["县级以上人民政府身份、当年列入情况、向本级人大常委会报告的事实。"] },
   fun gov included reported => scopedFact gov (included.and reported)⟩

theorem annual_iff (g i r : FactStatus) :
    annualReport.expected g i r = established ↔
      g = established ∧ i = established ∧ r = established := by
  cases g <;> simp [annualReport, scopedFact.eq_1, scopedFact.eq_2, and_eq_established_iff]

example : annualReport.expected established established negated = negated := rfl

/-- 政策性收储的决定机关。 -/
@[legal_model] def purchaserAuthority : LegalModel (List OrgId) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 38 "1" "国务院"
     methods := [.literal]
     conclusion := "决定机关采用国务院的登记身份。"
     scopeNote := "不指定实际收储企业。" }, [stateCouncilOrgId]⟩

@[legal_model] def purchaserTerms : LegalModel.EnumerationMapping purchaserAuthority :=
  { entries := [("国务院", [stateCouncilOrgId])] }

@[legal_model, legal_organization_use] def purchaserRefs : OrganizationReferences purchaserTerms :=
  ⟨fun id => some (.organization id)⟩

/-- 同一次收储决定的目的、必要性、决策依据和适用对象。 -/
@[legal_model] structure Purchase where
  supplyGoal : FactStatus
  producerGoal : FactStatus
  necessary : FactStatus
  foodSituationConsidered : FactStatus
  financesConsidered : FactStatus
  keyGrain : FactStatus
  mainArea : FactStatus

@[legal_model] def policyPurchase : LegalModel (Option OrgId → Purchase → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 38 "1"
       "为了保障市场供应、保护粮食生产者利益，必要时国务院可以根据粮食安全形势和财政状况，决定对重点粮食品种在粮食主产区实行政策性收储。"
     methods := [.literal]
     conclusion := "检查决定是否同时符合两项目的、必要性、两项依据及品种和地域限制。"
     scopeNote := "目的并非实际效果。仅查本条裁量依据，不推出必须收储。"
     externalFacts := ["决定机关、目的、必要性、考虑因素、重点品种和主产区认定。"] },
   fun actor p => match actor with
     | none => undetermined
     | some id => scopedFact (ofBool (decide (id ∈ purchaserAuthority.expected)))
         (.all [p.supplyGoal, p.producerGoal, p.necessary, p.foodSituationConsidered,
           p.financesConsidered, p.keyGrain, p.mainArea])⟩

theorem purchase_iff (p : Purchase) :
    policyPurchase.expected (some stateCouncilOrgId) p = established ↔
      p.supplyGoal = established ∧ p.producerGoal = established ∧ p.necessary = established ∧
      p.foodSituationConsidered = established ∧ p.financesConsidered = established ∧
      p.keyGrain = established ∧ p.mainArea = established := by
  simp [policyPurchase, purchaserAuthority, ofBool, scopedFact.eq_1, all, and_eq_established_iff]

theorem purchase_authority (p : Purchase) (id : OrgId) (h : id ≠ stateCouncilOrgId) :
    policyPurchase.expected none p = undetermined ∧
    policyPurchase.expected (some id) p = undetermined := by
  simp [policyPurchase, purchaserAuthority, h, ofBool, scopedFact.eq_2]

/-- 第40条的市场条件与有权主体组织投放储备粮的依据分列。 -/
@[legal_model] def release :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 40 "1"
       "粮食供求关系和价格显著变化或者有可能显著变化时，县级以上人民政府及其有关部门可以按照权限采取下列措施调控粮食市场："
     supporting := [⟨.inEdition ⟨"cn_05_065", "2023-12-29"⟩ 40 "1.4" "（四）组织投放储备粮食；",
       .relatedProvision, "只核第4项的投放措施。"⟩]
     methods := [.literal]
     conclusion := "供求关系和价格的显著变化或其可能性均可触发市场条件。组织投放另查权限。"
     scopeNote := "不由市场条件推定某批储备已获动用批准或粮食应急状态已经确认。"
     externalFacts := ["县级以上人民政府或其有关部门、投放权限、供求关系和价格整体的实际变化及变化可能性。"] },
   fun actor power actual possible =>
     let market := actual.or possible
     (market, scopedFact actor (market.and power))⟩

/-- 市场条件只看实际变化或变化可能性，主体和权限不影响三值判断。 -/
theorem release_market_eq (actor power actual possible : FactStatus) :
    (release.expected actor power actual possible).1 = actual.or possible := rfl

-- 若首项只取预测，已发生显著变化而预测待核时，首项会误判为未定。
example : release.expected established established established undetermined =
    (established, established) := rfl

theorem release_iff (g p a b : FactStatus) :
    (release.expected g p a b).2 = established ↔
      g = established ∧ (a = established ∨ b = established) ∧ p = established := by
  cases g <;> cases a <;> cases b <;> cases p <;> decide

theorem forecast_only (p : FactStatus) :
    release.expected established p negated established = (established, p) ∧
    release.expected negated p negated established = (established, undetermined) := by
  cases p <;> decide

/-- 本条明列的地方政府层级，县级本身计入。 -/
@[legal_model] def planningActors : LegalModel (List (OrgType × Level)) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 44 "1" "县级以上地方人民政府"
     methods := [.literal]
     conclusion := "以上包括县级，并须为地方人民政府。"
     scopeNote := "只识别第44条的主体类别和层级。" },
   [(localGovernmentType, .county), (localGovernmentType, .aboveCounty)]⟩

@[legal_model] def planningTerms : LegalModel.EnumerationMapping planningActors :=
  { entries := [("县级以上地方人民政府", [(localGovernmentType, .county),
      (localGovernmentType, .aboveCounty)])] }

@[legal_model, legal_organization_use] def planningRefs : OrganizationReferences planningTerms :=
  ⟨fun x => some (.organizationType x.1)⟩

/-- 布局依据和布局合理性，与应急加工能力分别核定。 -/
@[legal_model] def processingPlan :
    LegalModel (Option (OrgType × Level) → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 44 "1"
       "县级以上地方人民政府应当根据本行政区域人口和经济社会发展水平，科学布局粮食加工业，确保本行政区域的粮食加工能力特别是应急状态下的粮食加工能力。"
     methods := [.literal]
     conclusion := "核对人口与发展水平两项依据，分别检查产业科学布局、一般加工能力和应急加工能力。"
     scopeNote := "不将已经发生粮食应急作为布局前提，不设产能定额。"
     externalFacts := ["机关及层级、两项依据是否纳入、产业科学布局、一般和应急加工能力保障情况。"] },
   fun actor population development layout general emergency =>
     match actor with
     | none => undetermined
     | some x => scopedFact (ofBool (decide (x ∈ planningActors.expected)))
         (.all [population, development, layout, general, emergency])⟩

theorem planning_levels (p d l g e : FactStatus) :
    processingPlan.expected (some (localGovernmentType, .county)) p d l g e = .all [p,d,l,g,e] ∧
    processingPlan.expected (some (localGovernmentType, .aboveCounty)) p d l g e = .all [p,d,l,g,e] ∧
    processingPlan.expected (some (localGovernmentType, .belowCounty)) p d l g e = undetermined ∧
    processingPlan.expected none p d l g e = undetermined := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem emergency_capacity (p d l g e : FactStatus) :
    processingPlan.expected (some (localGovernmentType, .county)) p d l g e = established ↔
      p = established ∧ d = established ∧ l = established ∧ g = established ∧ e = established := by
  rw [(planning_levels p d l g e).1]
  simp [all, and_eq_established_iff]

/-- 第47条第2款的网络环节。 -/
@[legal_model, legal_non_action] inductive Link where
  | storage -- 储存
  | transport -- 运输
  | processing -- 加工
  | supply -- 供应
  deriving DecidableEq

@[legal_model] def network : LegalModel (List Link) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 47 "2" "储存、运输、加工、供应"
     methods := [.literal]
     conclusion := "四个环节均在应急网络内。"
     scopeNote := "不包括另行规定的紧急疏运机制。" },
   [.storage, .transport, .processing, .supply]⟩

@[legal_model] def networkTerms : LegalModel.EnumerationMapping network :=
  { entries := [("储存", [.storage]), ("运输", [.transport]),
                ("加工", [.processing]), ("供应", [.supply])] }

/-- 常态建设要求的完成情况与必要时未建立疏运机制的缺口分别输出。 -/
@[legal_model] def readiness :
    LegalModel (FactStatus → (Link → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 47 "2"
       "县级以上人民政府应当加强粮食应急体系建设，健全布局合理、运转高效协调的粮食应急储存、运输、加工、供应网络，必要时建立粮食紧急疏运机制，确保具备与应急需求相适应的粮食应急能力，定期开展应急演练和培训。"
     methods := [.literal]
     conclusion := "必要时限定紧急疏运机制。网络、能力、定期演练和培训独立检查。"
     scopeNote := "只查所列建设事项，不指定周期，不据单项通过认定体系整体合格。"
     externalFacts := ["县级以上人民政府身份、各环节含布局及运转协调性、能力适配、定期演练和培训、疏运必要性及机制建立。"] },
   fun gov links adequate drills training necessary mechanism =>
     (scopedFact gov (.all ((network.expected.map links) ++ [adequate, drills, training])),
      scopedFact gov (necessary.and mechanism.not))⟩

theorem routine_iff (g : FactStatus) (f : Link → FactStatus) (a d t n m : FactStatus) :
    (readiness.expected g f a d t n m).1 = established ↔
      g = established ∧ (∀ l, f l = established) ∧
      a = established ∧ d = established ∧ t = established := by
  have expand : (∀ l, f l = established) ↔ f .storage = established ∧
      f .transport = established ∧ f .processing = established ∧ f .supply = established :=
    ⟨fun h => ⟨h _, h _, h _, h _⟩, fun ⟨w,x,y,z⟩ l => by cases l <;> assumption⟩
  cases g <;> simp [readiness, network, scopedFact.eq_1, scopedFact.eq_2, all, and_eq_established_iff, expand, and_assoc]

theorem dispatch_gap (g : FactStatus) (f : Link → FactStatus) (a d t n m : FactStatus) :
    (readiness.expected g f a d t n m).2 = established ↔
      g = established ∧ n = established ∧ m = negated := by
  change scopedFact g (n.and m.not) = established ↔ _
  cases g <;> cases n <;> cases m <;> decide

example : readiness.expected established (fun _ => established) established established
    established undetermined negated = (established, undetermined) := rfl

/-- 全国预案的报批对象，区别于联合制定的部门。 -/
@[legal_model] def approvalBody : LegalModel (List OrgId) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 48 "1" "报请国务院批准"
     methods := [.literal]
     conclusion := "报请批准的对象锁定国务院。"
     scopeNote := "不推断是否已获批准。" }, [stateCouncilOrgId]⟩

@[legal_model] def approvalTerms : LegalModel.EnumerationMapping approvalBody :=
  { entries := [("国务院", [stateCouncilOrgId])] }

@[legal_model, legal_organization_use] def approvalRefs : OrganizationReferences approvalTerms :=
  ⟨fun id => some (.organization id)⟩

/-- 对同一全国预案，分别核对法定牵头部门会同制定和随后向指定机关报批。 -/
@[legal_model] def nationalPlan :
    LegalModel (FactStatus → FactStatus → (OrgId → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 48 "1"
       "国务院发展改革、粮食和储备主管部门会同有关部门制定全国的粮食应急预案，报请国务院批准。"
     methods := [.literal]
     conclusion := "法定牵头部门须会同有关部门制定，并将所制定预案报请国务院批准。"
     scopeNote := "只核制定和报请程序，不核批准结果或应急响应级别。"
     externalFacts := ["国务院发展改革、粮食和储备主管部门身份、会同制定事实、按受报机关核定制定后的报批。"] },
   fun leads joint filed =>
     scopedFact leads (joint.and (.all (approvalBody.expected.map filed)))⟩

theorem national_steps (l j : FactStatus) (f : OrgId → FactStatus) :
    nationalPlan.expected l j f = established ↔
      l = established ∧ j = established ∧ f stateCouncilOrgId = established := by
  cases l <;> simp [nationalPlan, approvalBody, scopedFact.eq_1, scopedFact.eq_2, all, and_eq_established_iff]

/-- 省级自身的预案与辖区内设区的市、县预案分别判断。 -/
@[legal_model] def provincialPlan :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 48 "1"
       "省、自治区、直辖市人民政府应当根据本行政区域的实际情况，制定本行政区域的粮食应急预案。"
     methods := [.literal]
     conclusion := "省级政府制定本区域预案须立足本区域实际。"
     scopeNote := "不移用全国预案的报批步骤。"
     externalFacts := ["本区域省级政府身份、是否考虑当地实际、是否制定本区域预案。"] },
   fun province circumstances made => scopedFact province (circumstances.and made)⟩

/-- 所查预案所属的政府层级，市级限设区的市。 -/
@[legal_model, legal_non_action] inductive PlanTier where
  | districtCity
  | county
  deriving DecidableEq

@[legal_model] def planTiers : LegalModel (List PlanTier) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 48 "2" "设区的市级、县级人民政府"
     methods := [.literal]
     conclusion := "两类政府须分别查适用的省级决定。"
     scopeNote := "政府层级不表示应急响应级别。" }, [.districtCity, .county]⟩

@[legal_model] def tierTerms : LegalModel.EnumerationMapping planTiers :=
  { entries := [("设区的市级", [.districtCity]), ("县级人民政府", [.county])] }

@[legal_model, legal_organization_use] def tierRefs : OrganizationReferences tierTerms :=
  ⟨fun _ => some (.organizationType localGovernmentType)⟩

/-- 对同一辖区内各查一个设区的市与县。只判断是否有省级决定要求制定。 -/
@[legal_model] def subordinatePlan :
    LegalModel (FactStatus → (PlanTier → FactStatus) → PlanTier → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 48 "2"
       "设区的市级、县级人民政府粮食应急预案的制定，由省、自治区、直辖市人民政府决定。"
     methods := [.literal]
     conclusion := "按所查设区的市或县的适用省级决定核定制定要求。"
     scopeNote := "没有查到决定时未定，不推出免除制定义务。"
     externalFacts := ["所查政府身份及层级是否相符、本辖区省级决定对各自预案要求制定或明确不要求制定。"] },
   fun covered decision tier => scopedFact covered (decision tier)⟩

theorem local_routes (p c m s : FactStatus) (d : PlanTier → FactStatus) (k : PlanTier) :
    (provincialPlan.expected p c m = established ↔
      p = established ∧ c = established ∧ m = established) ∧
    (subordinatePlan.expected s d k = established ↔ s = established ∧ d k = established) := by
  constructor
  · cases p <;> simp [provincialPlan, scopedFact.eq_1, scopedFact.eq_2, and_eq_established_iff]
  · cases s <;> simp [subordinatePlan, scopedFact.eq_1, scopedFact.eq_2]

theorem city_does_not_settle_county (city : FactStatus) :
    let decision : PlanTier → FactStatus
      | .districtCity => city
      | .county => undetermined
    subordinatePlan.expected established decision .districtCity = city ∧
    subordinatePlan.expected established decision .county = undetermined := ⟨rfl, rfl⟩

/-- 同一突发事件分别引起供求关系、价格异常波动。输出事由、报告义务和未及时报齐。 -/
@[legal_model] def fluctuation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_065", "2023-12-29"⟩ 49 "1"
       "发生突发事件，引起粮食市场供求关系和价格异常波动时，县级以上地方人民政府发展改革、农业农村、粮食和储备、市场监督管理等主管部门应当及时将粮食市场有关情况向本级人民政府和上一级人民政府主管部门报告。"
     methods := [.literal]
     conclusion := "核对同一事件引起的两项异常。及时向本级政府和上一级政府主管部门报告缺一不可。"
     scopeNote := "等主管部门的范围另核，不限定于点名部门。及时性按各路径分别核定。"
     externalFacts := ["县级以上地方人民政府主管部门资格、两种异常及与事件的因果关系、向两个对象及时报告。"] },
   fun department balance price own upper =>
     let cause := balance.and price
     (cause, scopedFact department cause,
       scopedFact department (cause.and (own.and upper).not))⟩

/-- 事由只看同一事件所致的两项异常，部门资格和两路报告均不影响三值判断。 -/
theorem fluctuation_cause_eq (department balance price own upper : FactStatus) :
    (fluctuation.expected department balance price own upper).1 = balance.and price := rfl

-- 若对适格部门只查供求异常，价格确认正常时，首项会误判为肯定。
example : fluctuation.expected established established negated established established =
    (negated, negated, negated) := rfl

theorem reporting_duty (g b p x y : FactStatus) :
    (fluctuation.expected g b p x y).2.1 = established ↔
      g = established ∧ b = established ∧ p = established := by
  cases g <;> simp [fluctuation, scopedFact.eq_1, scopedFact.eq_2, and_eq_established_iff]

theorem report_gap (g b p x y : FactStatus) :
    (fluctuation.expected g b p x y).2.2 = established ↔
      g = established ∧ b = established ∧ p = established ∧
      (x = negated ∨ y = negated) := by
  have missing : (x.and y).not = established ↔ x = negated ∨ y = negated := by
    cases x <;> cases y <;> decide
  cases g <;> simp [fluctuation, scopedFact.eq_1, scopedFact.eq_2, and_eq_established_iff, missing, and_assoc]

theorem unverified_department (b p x y : FactStatus) :
    fluctuation.expected undetermined b p x y = (b.and p, undetermined, undetermined) ∧
    fluctuation.expected negated b p x y = (b.and p, undetermined, undetermined) := ⟨rfl, rfl⟩

/-- 仅有显著变化风险，尚无事件所致异常，投放依据和报告义务不同。 -/
theorem forecast_without_fluctuation (x y : FactStatus) :
    (release.expected established established negated established).2 = established ∧
    (fluctuation.expected established negated negated x y).2 = (negated, negated) := by
  cases x <;> cases y <;> decide

example : fluctuation.expected established established established established undetermined =
    (established, established, undetermined) := rfl

-- 核对条款定位和机关投影，防止计算不变而依据错位。
example :
    [annualReport.reading.source, purchaserAuthority.reading.source, policyPurchase.reading.source,
     release.reading.source, planningActors.reading.source, processingPlan.reading.source,
     network.reading.source, readiness.reading.source, approvalBody.reading.source,
     nationalPlan.reading.source, provincialPlan.reading.source, planTiers.reading.source,
     subordinatePlan.reading.source, fluctuation.reading.source].map (fun s => s.provision) =
    ([(34,"1"), (38,"1"), (38,"1"), (40,"1"), (44,"1"), (44,"1"), (47,"2"),
      (47,"2"), (48,"1"), (48,"1"), (48,"1"), (48,"2"), (48,"2"), (49,"1")] :
      List (ArticleId × String)).map
      (fun p => ⟨.registered "cn_05_065", "2023-12-29", p.1, p.2⟩) := rfl

example : release.reading.supporting.map (fun s => s.source.provision) =
    [⟨.registered "cn_05_065", "2023-12-29", 40, "1.4"⟩] := rfl

example : purchaserAuthority.expected.map purchaserRefs.referent =
    [some (.organization stateCouncilIdentity.expected)] ∧
    approvalBody.expected.map approvalRefs.referent =
    [some (.organization stateCouncilIdentity.expected)] := ⟨rfl, rfl⟩

example : planningActors.expected.map planningRefs.referent =
    [some (.organizationType localGovernmentType), some (.organizationType localGovernmentType)] ∧
    planTiers.expected.map tierRefs.referent =
    [some (.organizationType localGovernmentType), some (.organizationType localGovernmentType)] :=
  ⟨rfl, rfl⟩

end CnLaw.Semantics.FoodSecurity.EmergencyReserves
