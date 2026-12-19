import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国石油天然气管道保护法》运行安全
2010-06-25 通过，2010-10-01 施行。https://www.bjhr.gov.cn/zt/xzzfxxgs/ztqzfbm/bjhrcsglw/cgwzfyj/202606/t20260630_4739471.html
第6、22、23、25、38、39条。先查巡护、检测和隐患分工，再查紧急抢修及事故响应。
一次核同一管道、事件和指定主体。主体参数包括本法适用性、身份及相应地域权限，
不符、矛盾或待查均不评价该主体。其余证据冲突的单项输入未定。
触发条件、履行事实和部门收件分别核实，不从单项否定推出免责。
-/

namespace CnLaw.Semantics.Economic.PipelineProtection.OperationSafety
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (localGovernmentType)

@[legal_auxiliary "三值析取确证条件的通用逻辑引理"]
private theorem eitherEstablished (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第6条只取组织排除重大外部隐患的职责。 -/
@[legal_model] def localBodies : LegalModel (List OrgType) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 6 "1"
        "县级以上地方人民政府"
     methods := [.literal]
     conclusion := "所称主体包括县级地方人民政府。"
     scopeNote := "机构类别与层级、辖区分别核对，不评价一般领导监督工作。" },
   [localGovernmentType]⟩

@[legal_model] def localTerms : LegalModel.EnumerationMapping localBodies :=
  { entries := [("地方人民政府", [localGovernmentType])] }

@[legal_model, legal_organization_use] def localRefs : OrganizationReferences localTerms :=
  ⟨fun t => some (.organizationType t)⟩

@[legal_model] def organizeRemoval :
    LegalModel (OrgType → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 6 "1"
        "县级以上地方人民政府应当加强对本行政区域管道保护工作的领导，督促、检查有关部门依法履行管道保护职责，组织排除管道的重大外部安全隐患。"
     methods := [.literal]
     scopeNote := "仅核本辖区组织排除义务，不评价一般领导监督工作。"
     conclusion := "本辖区的外部安全隐患达到重大程度即须组织排除，无须等待企业报告。"
     externalFacts := ["机关类别、本辖区且县级以上、外部安全隐患、重大程度。"] },
   fun body countyInArea outside major =>
     if body ∈ localBodies.expected ∧ countyInArea = .established then outside.and major
     else .undetermined⟩

theorem pipeline_local_mandate (body : OrgType) (level ext major : FactStatus) :
    organizeRemoval.expected body level ext major = .established ↔
    (body = localGovernmentType ∧ level = .established) ∧
    ext = .established ∧ major = .established := by
  simp only [organizeRemoval, localBodies, List.mem_singleton]
  split <;> simp_all [FactStatus.and_eq_established_iff]

theorem pipeline_local_scope (body : OrgType) (level ext major : FactStatus)
    (h : body ≠ localGovernmentType ∨ level ≠ .established) :
    organizeRemoval.expected body level ext major = .undetermined := by
  simp only [organizeRemoval, localBodies, List.mem_singleton]
  rw [ite_eq_right (by intro p; exact h.elim (· p.1) (· p.2))]

@[legal_model] def dailyPatrol :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 22 "1"
        "管道企业应当建立、健全管道巡护制度，配备专门人员对管道线路进行日常巡护。"
     methods := [.literal]
     conclusion := "巡护制度与专门人员日常巡护须同时落实。"
     scopeNote := "仅核企业的巡护安排，不推定巡护人员已发现具体隐患。"
     externalFacts := ["管道企业身份、建立健全巡护制度、配备专门人员进行线路日常巡护。"] },
   fun firm system staffed =>
     if firm = .established then system.and staffed else .undetermined⟩

theorem pipeline_daily_patrol (s p : FactStatus) :
    dailyPatrol.expected .established s p = .established ↔
    s = .established ∧ p = .established := FactStatus.and_eq_established_iff s p

/-- 巡护人员发现任一种情形后，分别返回义务触发与该次处理和报告均已完成的状态。 -/
@[legal_model] def patrol :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 22 "1"
        "管道巡护人员发现危害管道安全的情形或者隐患，应当按照规定及时处理和报告。"
     methods := [.literal]
     conclusion := "发现危害情形或隐患即须处理并报告，两项均须按规定及时完成。"
     scopeNote := "仅查巡护人员，不将人员发现直接当作企业已知。"
     externalFacts := ["巡护人员身份、发现危害情形、发现隐患、按规定及时处理、按规定及时报告。"] },
   fun staff danger hazard handled reported =>
     if staff = .established then
       let trigger := danger.or hazard
       (trigger, trigger.and (handled.and reported))
     else (.undetermined, .undetermined)⟩

theorem pipeline_patrol_response (d h p r : FactStatus) :
    (patrol.expected .established d h p r).2 = .established ↔
    (d = .established ∨ h = .established) ∧ p = .established ∧ r = .established := by
  simp only [patrol, ite_true, FactStatus.and_eq_established_iff, eitherEstablished]

theorem pipeline_patrol_report_alone (d : FactStatus) :
    patrol.expected .established d .established .negated .established =
      (.established, .negated) := by cases d <;> decide

/-- 分别核对常规措施、重点防护的触发条件和触发后两项措施的落实。 -/
@[legal_model] structure Maintenance where
  enterprise : FactStatus
  regularTest : FactStatus
  regularRepair : FactStatus
  goodCondition : FactStatus
  higherRisk : FactStatus
  focusedMonitoring : FactStatus
  effectivePrevention : FactStatus

@[legal_model] def upkeep : LegalModel (Maintenance → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 23 "1"
        "管道企业应当定期对管道进行检测、维修，确保其处于良好状态；对管道安全风险较大的区段和场所应当进行重点监测，采取有效措施防止管道事故的发生。"
     methods := [.literal]
     conclusion := "定期检测、维修及良好状态单独核查，风险较大的区段和场所另加重点监测与有效预防。"
     scopeNote := "不自行规定检测周期或风险分值。"
     externalFacts := ["企业身份、定期检测维修及状态、风险认定和两项防护事实。"] },
   fun f => if f.enterprise = .established then
      (f.regularTest.and (f.regularRepair.and f.goodCondition), f.higherRisk,
       f.higherRisk.and (f.focusedMonitoring.and f.effectivePrevention))
     else (.undetermined, .undetermined, .undetermined)⟩

theorem pipeline_upkeep_risk_status (f : Maintenance) :
    (upkeep.expected f).2.1 =
      if f.enterprise = .established then f.higherRisk else .undetermined := by
  by_cases h : f.enterprise = .established <;> simp only [upkeep, h, ite_true, ite_false]

theorem pipeline_upkeep_protection_status (f : Maintenance) :
    (upkeep.expected f).2.2 =
      if f.enterprise = .established then
        f.higherRisk.and (f.focusedMonitoring.and f.effectivePrevention)
      else .undetermined := by
  by_cases h : f.enterprise = .established <;> simp only [upkeep, h, ite_true, ite_false]

-- 高风险且漏监测。若用防护履行替代风险认定，中列会从肯定变为否定。
example :
    upkeep.expected ⟨.established, .established, .established, .established,
      .established, .negated, .established⟩ = (.established, .established, .negated) := rfl

theorem pipeline_upkeep_layers (f : Maintenance) (h : f.enterprise = .established) :
    ((upkeep.expected f).1 = .established ↔ f.regularTest = .established ∧
      f.regularRepair = .established ∧ f.goodCondition = .established) ∧
    ((upkeep.expected f).2.2 = .established ↔ f.higherRisk = .established ∧
      f.focusedMonitoring = .established ∧ f.effectivePrevention = .established) := by
  simp only [upkeep, h, ite_true, FactStatus.and_eq_established_iff, iff_self, and_self]

@[legal_model] def unsafeResponse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 23 "2"
        "对不符合安全使用条件的管道，管道企业应当及时更新、改造或者停止使用。"
     methods := [.literal]
     conclusion := "不符合安全使用条件触发及时处置，三种方式满足任一即可。"
     scopeNote := "分别返回触发与触发后有及时处置，不判断停用后的备案。"
     externalFacts := ["管道企业、不符合安全使用条件、及时更新、及时改造、及时停止使用。"] },
   fun firm unsafeUse renew alter stop =>
     if firm = .established then (unsafeUse, unsafeUse.and (renew.or (alter.or stop)))
     else (.undetermined, .undetermined)⟩

theorem pipeline_unsafe_trigger_status (firm u renew alter stop : FactStatus) :
    (unsafeResponse.expected firm u renew alter stop).1 =
      if firm = .established then u else .undetermined := by
  by_cases h : firm = .established <;> simp only [unsafeResponse, h, ite_true, ite_false]

theorem pipeline_unsafe_alternatives (u a b c : FactStatus) :
    (unsafeResponse.expected .established u a b c).2 = .established ↔
    u = .established ∧ (a = .established ∨ b = .established ∨ c = .established) := by
  simp only [unsafeResponse, ite_true, FactStatus.and_eq_established_iff, eitherEstablished]

/-- 发现安全隐患与外部隐患排除确有困难分别取证。 -/
@[legal_model] def hazardDuties :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 25 "1"
        "管道企业发现管道存在安全隐患，应当及时排除。对管道存在的外部安全隐患，管道企业自身排除确有困难的，应当向县级以上地方人民政府主管管道保护工作的部门报告。"
     methods := [.literal]
     conclusion := "发现即须及时排除。另有外部安全隐患且自身排除确有困难时须向县级以上地方政府管道保护主管部门报告。"
     scopeNote := "报告不抵销排除义务，第二句未另列重大程度或发现程序。"
     externalFacts := ["企业身份、发现隐患、存在外部安全隐患、自行排除确有困难。"] },
   fun firm found ext difficult =>
     if firm = .established then (found, ext.and difficult)
     else (.undetermined, .undetermined)⟩

theorem pipeline_hazard_report (f e d : FactStatus) :
    (hazardDuties.expected .established f e d).2 = .established ↔
    e = .established ∧ d = .established :=
  FactStatus.and_eq_established_iff e d

theorem pipeline_removal_pending_difficulty (e : FactStatus) :
    hazardDuties.expected .established .established .established e =
      (.established, e) := by cases e <;> rfl

/-- 同一外部隐患的重大程度和企业处理困难不能相互替代。 -/
theorem pipeline_distinct_triggers (found : FactStatus) :
    (organizeRemoval.expected localGovernmentType .established .established .established,
     (hazardDuties.expected .established found .established .negated).2) =
       (.established, .negated) ∧
    (organizeRemoval.expected localGovernmentType .established .established .negated,
     (hazardDuties.expected .established found .established .established).2) =
       (.negated, .established) := by exact ⟨rfl, rfl⟩

@[legal_model] def hazardReceipt :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 25 "1"
        "接到报告的主管管道保护工作的部门应当及时协调排除或者报请人民政府及时组织排除安全隐患。"
     methods := [.literal]
     conclusion := "主管部门接报后可及时协调排除或报请政府及时组织排除，两路择一。"
     scopeNote := "先核实际接报，再核接报后是否走了法定路径。"
     externalFacts := ["主管部门身份、接报、及时协调排除、报请政府及时组织排除。"] },
   fun dept received coordinate request =>
     if dept = .established then (received, received.and (coordinate.or request))
     else (.undetermined, .undetermined)⟩

theorem pipeline_hazard_followup (r c g : FactStatus) :
    (hazardReceipt.expected .established r c g).2 = .established ↔
    r = .established ∧ (c = .established ∨ g = .established) := by
  simp only [hazardReceipt, ite_true, FactStatus.and_eq_established_iff, eitherEstablished]

/-- 先行使用的许可、实际行使后的及时告知义务、造成损失后的依法赔偿义务。 -/
@[legal_model] def urgentRepair :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 38 "1"
        "管道企业在紧急情况下进行管道抢修作业，可以先行使用他人土地或者设施，但应当及时告知土地或者设施的所有权人或者使用权人。给土地或者设施的所有权人或者使用权人造成损失的，管道企业应当依法给予赔偿。"
     methods := [.literal]
     conclusion := "紧急且抢修才有本条先行使用权。实际使用他人土地或设施须及时告知权利人，造成损失另须依法赔偿。"
     scopeNote := "只核本条紧急抢修路径，否认使用却确认该使用致损时，告知与赔偿未定。"
     externalFacts := ["企业身份、紧急情况、管道抢修、先行使用他人土地或设施、该使用给所有权人或使用权人造成损失。"] },
   fun firm urgent repair used loss =>
     if firm = .established then
       let permission := urgent.and repair
       if used = .negated ∧ loss = .established then
         (permission, .undetermined, .undetermined)
       else
         let notify := permission.and used
         (permission, notify, notify.and loss)
     else (.undetermined, .undetermined, .undetermined)⟩

example (u r : FactStatus) :
    (urgentRepair.expected .established u r .negated .established).2 =
      (.undetermined, .undetermined) := rfl

theorem pipeline_repair_permission (u r a l : FactStatus) :
    (urgentRepair.expected .established u r a l).1 = .established ↔
    u = .established ∧ r = .established := by
  cases a <;> cases l <;> exact FactStatus.and_eq_established_iff u r

theorem pipeline_repair_notice_loss (l : FactStatus) :
    urgentRepair.expected .established .established .established .established l =
      (.established, .established, l) := by cases l <;> rfl

/-- 本企业预案、管道所在地县级主管部门备案、抢险救援人员和设备、定期演练。 -/
@[legal_model] structure Preparation where
  enterprise : FactStatus
  plan : FactStatus
  localFiling : FactStatus
  personnel : FactStatus
  equipment : FactStatus
  drills : FactStatus

@[legal_model] def readiness : LegalModel (Preparation → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 39 "1"
        "管道企业应当制定本企业管道事故应急预案，并报管道所在地县级人民政府主管管道保护工作的部门备案；配备抢险救援人员和设备，并定期进行管道事故应急救援演练。"
     methods := [.literal]
     conclusion := "预案制定和备案、人员设备配备及定期演练均须落实，不以事故发生为条件。"
     scopeNote := "备案指报管道所在地县级人民政府主管管道保护工作的部门备案。否认制定却确认同一预案已备案时未定。"
     externalFacts := ["企业身份与各项准备工作的完成情况。"] },
   fun f => if f.enterprise = .established ∧
       ¬ (f.plan = .negated ∧ f.localFiling = .established) then
      f.plan.and (f.localFiling.and (f.personnel.and (f.equipment.and f.drills)))
     else .undetermined⟩

theorem pipeline_preparedness (f : Preparation) (h : f.enterprise = .established) :
    readiness.expected f = .established ↔ f.plan = .established ∧
    f.localFiling = .established ∧ f.personnel = .established ∧
    f.equipment = .established ∧ f.drills = .established := by
  simp only [readiness, h, true_and]
  split <;> simp_all [FactStatus.and_eq_established_iff]

example (p e d : FactStatus) :
    readiness.expected ⟨.established, .negated, .established, p, e, d⟩ = .undetermined := rfl

/-- 事故报告的三类接收部门，最后一类按个案核实全部有关部门。 -/
@[legal_model, legal_non_action] inductive Recipient where
  | protection | safety | otherRelevant
  deriving DecidableEq

@[legal_model] def destinations : LegalModel (List Recipient) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 39 "2"
        "向事故发生地县级人民政府主管管道保护工作的部门、安全生产监督管理部门和其他有关部门报告。"
     methods := [.literal]
     conclusion := "三类报告对象并列，主管管道保护工作的部门按事故发生地县级确定。"
     scopeNote := "保留其他有关部门这一开放类别，不指定现行机构承继关系。" },
   [.protection, .safety, .otherRelevant]⟩

@[legal_model] def destinationTerms : LegalModel.EnumerationMapping destinations :=
  { entries := [("事故发生地县级人民政府主管管道保护工作的部门", [.protection]),
                ("安全生产监督管理部门", [.safety]), ("其他有关部门", [.otherRelevant])] }

/-- 对每个可能受害的单位或居民单独查询通报义务。报告逐类核对依法履行的事实。 -/
@[legal_model] structure Accident where
  enterprise : FactStatus
  occurred : FactStatus
  exposed : FactStatus
  immediateStart : FactStatus
  eliminated : FactStatus
  mitigated : FactStatus
  reported : Recipient → FactStatus

/-- 应否立即启动、处置和报告，是否须向所查对象及时通报，以及各项履行的核查结果。 -/
@[legal_model] structure Response where
  triggered : FactStatus
  noticeDue : FactStatus
  started : FactStatus
  controlled : FactStatus
  reportsComplete : FactStatus

@[legal_model] def accidentResponse : LegalModel (Accident → Response) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 39 "2"
        "发生管道事故，管道企业应当立即启动本企业管道事故应急预案，按照规定及时通报可能受到事故危害的单位和居民，采取有效措施消除或者减轻事故危害，并依照有关事故调查处理的法律、行政法规的规定，向事故发生地县级人民政府主管管道保护工作的部门、安全生产监督管理部门和其他有关部门报告。"
     methods := [.literal]
     conclusion := "事故发生即须立即启动企业预案、有效消除或减轻危害并依法报告。对可能受害的单位和居民还须按规定及时通报。"
     scopeNote := "区分通报义务和部门报告履行。立即限定启动，报告依有关事故调查处理规定核实。"
     externalFacts := ["企业身份、发生事故、对象可能受害、立即启动、有效消除或减轻危害的措施、各类依法报告情况。"] },
   fun f => if f.enterprise = .established then
     ⟨f.occurred, f.occurred.and f.exposed, f.occurred.and f.immediateStart,
      f.occurred.and (f.eliminated.or f.mitigated),
      f.occurred.and (FactStatus.all (destinations.expected.map f.reported))⟩
    else ⟨.undetermined, .undetermined, .undetermined, .undetermined, .undetermined⟩⟩

theorem pipeline_accident_trigger_status (f : Accident) :
    (accidentResponse.expected f).triggered =
      if f.enterprise = .established then f.occurred else .undetermined := by
  by_cases h : f.enterprise = .established <;> simp only [accidentResponse, h, ite_true, ite_false]

theorem pipeline_accident_start_status (f : Accident) :
    (accidentResponse.expected f).started =
      if f.enterprise = .established then f.occurred.and f.immediateStart else .undetermined := by
  by_cases h : f.enterprise = .established <;> simp only [accidentResponse, h, ite_true, ite_false]

theorem pipeline_accident_control_status (f : Accident) :
    (accidentResponse.expected f).controlled =
      if f.enterprise = .established then f.occurred.and (f.eliminated.or f.mitigated) else .undetermined := by
  by_cases h : f.enterprise = .established <;> simp only [accidentResponse, h, ite_true, ite_false]

-- 迟启动但有效减轻危害。若控制还要求立即启动，第二项会误判为否定。
example (r : Recipient → FactStatus) :
    let a := accidentResponse.expected
      ⟨.established, .established, .established, .negated, .negated, .established, r⟩
    (a.started, a.controlled) = (.negated, .established) := rfl

-- 立即启动却未消除或减轻危害。若控制复制启动，第二项会误判为肯定。
example (r : Recipient → FactStatus) :
    let a := accidentResponse.expected
      ⟨.established, .established, .established, .established, .negated, .negated, r⟩
    (a.started, a.controlled) = (.established, .negated) := rfl

theorem pipeline_accident_notice (f : Accident) (h : f.enterprise = .established) :
    (accidentResponse.expected f).noticeDue = .established ↔
    f.occurred = .established ∧ f.exposed = .established := by
  simp only [accidentResponse, h, ite_true, FactStatus.and_eq_established_iff]

theorem pipeline_accident_control (f : Accident) (h : f.enterprise = .established) :
    ((accidentResponse.expected f).started = .established ∧
     (accidentResponse.expected f).controlled = .established) ↔
    f.occurred = .established ∧ f.immediateStart = .established ∧
      (f.eliminated = .established ∨ f.mitigated = .established) := by
  simp only [accidentResponse, h, ite_true, FactStatus.and_eq_established_iff, eitherEstablished]
  grind

theorem pipeline_accident_reports (f : Accident) (h : f.enterprise = .established) :
    (accidentResponse.expected f).reportsComplete = .established ↔
    f.occurred = .established ∧ f.reported .protection = .established ∧
    f.reported .safety = .established ∧ f.reported .otherRelevant = .established := by
  simp [accidentResponse, h, destinations, FactStatus.all, FactStatus.and_eq_established_iff]

theorem pipeline_exposure_unknown (s e m : FactStatus) (r : Recipient → FactStatus) :
    let a := accidentResponse.expected ⟨.established, .established, .undetermined, s, e, m, r⟩
    a.triggered = .established ∧ a.noticeDue = .undetermined ∧ a.started = s := by
  cases s <;> exact ⟨rfl, rfl, rfl⟩

/-- 上报须与符合事故实际的处置路径并行。 -/
@[legal_model] def accidentReceipt :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_043", "2010-10-01"⟩ 39 "3"
        "接到报告的主管管道保护工作的部门应当按照规定及时上报事故情况，并根据管道事故的实际情况组织采取事故处置措施或者报请人民政府及时启动本行政区域管道事故应急预案，组织进行事故应急处置与救援。"
     methods := [.literal]
     conclusion := "主管部门接报后须按规定及时上报，并根据实际情况组织处置或报请政府及时启动区域预案并组织处置与救援。"
     scopeNote := "分别返回接报触发、接报后上报和处置路径齐备。报请不等于政府已启动。"
     externalFacts := ["主管部门身份、接报、按规定及时上报、符合实际的组织处置、符合实际的报请政府启动区域预案并组织处置救援。"] },
   fun dept received upward direct request =>
     if dept = .established then (received, received.and (upward.and (direct.or request)))
     else (.undetermined, .undetermined)⟩

theorem pipeline_accident_escalation (r u d g : FactStatus) :
    (accidentReceipt.expected .established r u d g).2 = .established ↔
    r = .established ∧ u = .established ∧ (d = .established ∨ g = .established) := by
  simp only [accidentReceipt, ite_true, FactStatus.and_eq_established_iff, eitherEstablished]

theorem pipeline_receipt_difference (c g : FactStatus) :
    (hazardReceipt.expected .established .established .established g).2 = .established ∧
    (accidentReceipt.expected .established .established .negated c g).2 = .negated := by
  exact ⟨rfl, rfl⟩

example : patrol.expected .negated .established .established .established .established =
    (.undetermined, .undetermined) := rfl
example : (accidentReceipt.expected .established .undetermined .established
    .established .negated).2 = .undetermined := rfl

example (t : OrgType) : localRefs.referent t = some (.organizationType t) := rfl

-- 按条款顺序锁定全部主引及辅引位置。
example :
    [localBodies.reading, organizeRemoval.reading, dailyPatrol.reading, patrol.reading, upkeep.reading,
     unsafeResponse.reading, hazardDuties.reading, hazardReceipt.reading, urgentRepair.reading,
     readiness.reading, destinations.reading, accidentResponse.reading, accidentReceipt.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((6,"1"),[]), ((6,"1"),[]), ((22,"1"),[]), ((22,"1"),[]), ((23,"1"),[]), ((23,"2"),[]),
     ((25,"1"),[]), ((25,"1"),[]), ((38,"1"),[]), ((39,"1"),[]), ((39,"2"),[]),
     ((39,"2"),[]), ((39,"3"),[])] := rfl

end CnLaw.Semantics.Economic.PipelineProtection.OperationSafety
