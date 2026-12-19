import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国反恐怖主义法》安全防范、情报通报与现场处置
2018-04-27 修正版。第18至20条查服务和物流，第32、33条查重点目标，
第47、57、58条区分风险研判、事件发生与现场发现。逐次核对同一事项。
主体不符、未核或证据冲突均不输出该主体的履职结论。否定仅针对所问条件。
-/

namespace CnLaw.Semantics.Counterterrorism.Prevention
open CnLaw CnLaw.Organization

@[legal_auxiliary "对三值结果统一遮蔽未确证的输入域，不判定具体主体资格"]
private def withinDomain (domain result : FactStatus) : FactStatus :=
  if domain = .established then result else .undetermined

@[legal_auxiliary "通用三值运算的确证条件"]
private theorem withinDomain_yes (a b : FactStatus) :
    withinDomain a b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "通用三值析取的确证条件"]
private theorem either_yes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 同一经营者可兼营两类业务。 -/
@[legal_model] structure Provider where
  telecom : FactStatus
  internet : FactStatus

@[legal_model] def assistance : LegalModel (Provider → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 18 "1"
        "电信业务经营者、互联网服务提供者应当为公安机关、国家安全机关依法进行防范、调查恐怖活动提供技术接口和解密等技术支持和协助。"
     methods := [.literal]
     conclusion := "两类提供者均须协助公安机关或国家安全机关依法防范、调查恐怖活动。"
     scopeNote := "只判技术支持和协助义务的触发，不限定技术方式。"
     externalFacts := ["业务类别、受助机关类别和本次工作是否属于依法防范或调查恐怖活动。"] },
   fun p police security lawful =>
     withinDomain (p.telecom.or p.internet) ((police.or security).and lawful)⟩

theorem assistance_iff (p : Provider) (a b l : FactStatus) :
    assistance.expected p a b l = .established ↔
      (p.telecom = .established ∨ p.internet = .established) ∧
      (a = .established ∨ b = .established) ∧ l = .established := by
  simp only [assistance, withinDomain_yes, either_yes, FactStatus.and_eq_established_iff]

example (a b l : FactStatus) :
    assistance.expected ⟨.negated, .negated⟩ a b l = .undetermined := rfl

/-- 同一条已发现的信息。报告对象可二选一。 -/
@[legal_model] structure Response where
  stoppedImmediately : FactStatus
  preserved : FactStatus
  deleted : FactStatus
  policeReport : FactStatus
  departmentReport : FactStatus

@[legal_model] def contentResponse : LegalModel (Provider → FactStatus → Response → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 19 "1"
        "电信业务经营者、互联网服务提供者应当依照法律、行政法规规定，落实网络安全、信息内容监督制度和安全技术防范措施，防止含有恐怖主义、极端主义内容的信息传播；发现含有恐怖主义、极端主义内容的信息的，应当立即停止传输，保存相关记录，删除相关信息，并向公安机关或者有关部门报告。"
     methods := [.literal]
     conclusion := "发现指定内容后，立即停传、保存记录、删除信息和报告均须落实。"
     scopeNote := "仅查发现后的处置，不评价发现前的制度建设。"
     externalFacts := ["是否发现含有恐怖主义、极端主义内容的信息，各环节履行情况。"] },
   fun p found r => withinDomain ((p.telecom.or p.internet).and found)
     (r.stoppedImmediately.and (r.preserved.and (r.deleted.and (r.policeReport.or r.departmentReport))))⟩

theorem response_iff (p : Provider) (f : FactStatus) (r : Response) :
    contentResponse.expected p f r = .established ↔
      ((p.telecom = .established ∨ p.internet = .established) ∧ f = .established) ∧
      r.stoppedImmediately = .established ∧ r.preserved = .established ∧ r.deleted = .established ∧
      (r.policeReport = .established ∨ r.departmentReport = .established) := by
  simp only [contentResponse, withinDomain_yes, either_yes, FactStatus.and_eq_established_iff]

/-- 查验和登记按不同款分别核对。检查方式已按具体业务的适用规定核实。 -/
@[legal_model] structure Inspection where
  system : FactStatus
  identity : FactStatus
  checked : FactStatus
  opened : FactStatus

@[legal_model] def inspection : LegalModel (FactStatus → Inspection → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 20 "1"
        "铁路、公路、水上、航空的货运和邮政、快递等物流运营单位应当实行安全查验制度，对客户身份进行查验，依照规定对运输、寄递物品进行安全检查或者开封验视。"
     methods := [.literal]
     conclusion := "有制度仍须查验身份，并依法检查物品或开封验视。"
     scopeNote := "主体为本款物流运营单位，等字所及业务另核。"
     externalFacts := ["主体资格、查验制度和本件查验事实。"] },
   fun operator i => withinDomain operator (i.system.and (i.identity.and (i.checked.or i.opened)))⟩

theorem inspection_iff (o : FactStatus) (i : Inspection) :
    inspection.expected o i = .established ↔ o = .established ∧ i.system = .established ∧
      i.identity = .established ∧ (i.checked = .established ∨ i.opened = .established) := by
  simp only [inspection, withinDomain_yes, FactStatus.and_eq_established_iff, either_yes]

@[legal_model] def embargo : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 20 "1"
        "对禁止运输、寄递，存在重大安全隐患，或者客户拒绝安全查验的物品，不得运输、寄递。"
     methods := [.literal]
     conclusion := "禁运禁寄、重大安全隐患、客户拒绝安全查验各自足以阻止运输或寄递。"
     scopeNote := "只判本句禁令，未触发不等于准运。"
     externalFacts := ["物流运营单位资格、物品禁限属性、隐患程度、客户拒查事实。"] },
   fun operator banned hazard refused => withinDomain operator (banned.or (hazard.or refused))⟩

theorem embargo_iff (o b h r : FactStatus) :
    embargo.expected o b h r = .established ↔ o = .established ∧
      (b = .established ∨ h = .established ∨ r = .established) := by
  simp only [embargo, withinDomain_yes, either_yes]

example (o : FactStatus) :
    embargo.expected o .negated .negated .undetermined = .undetermined := by
  cases o <;> rfl

@[legal_model] def registration : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 20 "2"
        "前款规定的物流运营单位，应当实行运输、寄递客户身份、物品信息登记制度。"
     supporting := [⟨inspection.reading.source, .relatedProvision, "前款限定物流运营单位范围。"⟩]
     methods := [.literal]
     conclusion := "登记制度须同时覆盖客户身份和物品信息。"
     scopeNote := "核对制度覆盖，不从单件查验推定已经实行登记制度。"
     externalFacts := ["主体资格、两类信息登记制度的实行情况。"] },
   fun operator identity goods => withinDomain operator (identity.and goods)⟩

theorem registration_iff (o i g : FactStatus) :
    registration.expected o i g = .established ↔
      o = .established ∧ i = .established ∧ g = .established := by
  simp only [registration, withinDomain_yes, FactStatus.and_eq_established_iff]

theorem inspection_without_registration (check : FactStatus) :
    inspection.expected .established ⟨.established, .established, check, .established⟩ = .established ∧
    registration.expected .established .established .negated = .negated := by
  cases check <;> decide

/-- 第32条第1款逐项取证。定期报告分别核实两个去向。 -/
@[legal_model] structure Safeguards where
  plansAndMeasures : FactStatus
  regularTrainingAndDrills : FactStatus
  fundingSystem : FactStatus
  equipmentAndUpdates : FactStatus
  designatedBody : FactStatus
  assignedStaff : FactStatus
  definedDuties : FactStatus
  riskAssessment : FactStatus
  liveMonitoring : FactStatus
  internalManagement : FactStatus
  regularPoliceReport : FactStatus
  regularDepartmentReport : FactStatus

@[legal_model] def safeguards : LegalModel (FactStatus → Safeguards → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "1"
        "重点目标的管理单位应当履行下列职责："
     supporting := [
       ⟨.inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "1.1"
        "制定防范和应对处置恐怖活动的预案、措施，定期进行培训和演练；", .relatedProvision, "预案措施与培训演练。"⟩,
       ⟨.inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "1.2"
        "建立反恐怖主义工作专项经费保障制度，配备、更新防范和处置设备、设施；", .relatedProvision, "经费和设备设施。"⟩,
       ⟨.inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "1.3"
        "指定相关机构或者落实责任人员，明确岗位职责；", .relatedProvision, "机构或人员与岗位职责。"⟩,
       ⟨.inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "1.4"
        "实行风险评估，实时监测安全威胁，完善内部安全管理；", .relatedProvision, "风险、监测和内部管理。"⟩,
       ⟨.inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "1.5"
        "定期向公安机关和有关部门报告防范措施落实情况。", .relatedProvision, "报告对象。"⟩]
     methods := [.literal]
     conclusion := "五项累积。第三项的选择仅及机构与人员，仍须明确岗位职责。"
     scopeNote := "限重点目标管理单位第一款职责，不判断目标认定。"
     externalFacts := ["管理关系、各项履行及定期、实时等要求。"] },
   fun manager s => withinDomain manager (FactStatus.all [
     s.plansAndMeasures, s.regularTrainingAndDrills, s.fundingSystem, s.equipmentAndUpdates,
     s.designatedBody.or s.assignedStaff, s.definedDuties, s.riskAssessment, s.liveMonitoring,
     s.internalManagement, s.regularPoliceReport, s.regularDepartmentReport])⟩

theorem safeguards_iff (m : FactStatus) (s : Safeguards) :
    safeguards.expected m s = .established ↔
      m = .established ∧ s.plansAndMeasures = .established ∧ s.regularTrainingAndDrills = .established ∧
      s.fundingSystem = .established ∧ s.equipmentAndUpdates = .established ∧
      (s.designatedBody = .established ∨ s.assignedStaff = .established) ∧
      s.definedDuties = .established ∧ s.riskAssessment = .established ∧
      s.liveMonitoring = .established ∧ s.internalManagement = .established ∧
      s.regularPoliceReport = .established ∧ s.regularDepartmentReport = .established := by
  simp only [safeguards, withinDomain_yes, FactStatus.all, FactStatus.and_eq_established_iff,
    either_yes, and_true]

/-- 第三款明示的管理制度及系统运行情况。 -/
@[legal_model] def videoManagement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "3"
        "重点目标的管理单位应当建立公共安全视频图像信息系统值班监看、信息保存使用、运行维护等管理制度，保障相关系统正常运行。"
     methods := [.literal]
     conclusion := "值班监看、信息保存使用、运行维护制度与正常运行分别核对。"
     scopeNote := "只检查明示要求，等字所含其他制度另核。"
     externalFacts := ["重点目标管理单位身份、各制度建立及系统运行情况。"] },
   fun manager watch records maintenance running =>
     withinDomain manager (watch.and (records.and (maintenance.and running)))⟩

theorem video_iff (m w r u n : FactStatus) :
    videoManagement.expected m w r u n = .established ↔
      m = .established ∧ w = .established ∧ r = .established ∧ u = .established ∧ n = .established := by
  simp only [videoManagement, withinDomain_yes, FactStatus.and_eq_established_iff]

/-- 已采集的视频图像依法保存的完整日数。 -/
@[legal_model] def retention : LegalModel (FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 32 "3"
        "采集的视频图像信息保存期限不得少于九十日。"
     methods := [.literal]
     conclusion := "不得少于包含九十日当天，超过亦满足本句下限。"
     scopeNote := "仅核对重点目标管理单位保存期限下限，不授权无限期保存。"
     externalFacts := ["主体与采集资料的适用性、已核定保存日数。"] },
   fun covered days => withinDomain covered (match days with
     | none => .undetermined
     | some d => .ofBool (decide (90 ≤ d)))⟩

theorem retention_iff (m : FactStatus) (d : Nat) :
    retention.expected m (some d) = .established ↔ m = .established ∧ 90 ≤ d := by
  by_cases h : 90 ≤ d <;> simp [retention, withinDomain_yes, h, FactStatus.ofBool]

theorem retention_limits (m : FactStatus) :
    retention.expected m none = .undetermined ∧
    retention.expected .established (some 89) = .negated ∧
    retention.expected .established (some 90) = .established ∧
    retention.expected .established (some 91) = .established := by
  cases m <;> decide

theorem retention_short (d : Nat) :
    retention.expected .established (some d) = .negated ↔ d < 90 := by
  by_cases h : 90 ≤ d <;> simp [retention, withinDomain, h, FactStatus.ofBool] <;> omega

example : retention.expected .established (some 0) = .negated := by decide

/-- 第一分量查背景审查义务，第二分量查发现不适合情形后的两项履行。 -/
@[legal_model] def personnel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 33 "1"
        "重点目标的管理单位应当对重要岗位人员进行安全背景审查。对有不适合情形的人员，应当调整工作岗位，并将有关情况通报公安机关。"
     methods := [.literal]
     conclusion := "重要岗位即须审查。对有不适合情形者须同时调岗和通报公安机关。"
     scopeNote := "仅核重点目标管理单位的重要岗位，不据此判断其他岗位。"
     externalFacts := ["管理关系、岗位性质、不适合情形、调岗及通报。"] },
   fun manager key unsuitable moved informed =>
     (withinDomain manager key, withinDomain ((manager.and key).and unsuitable) (moved.and informed))⟩

theorem personnel_iff (m k u a b : FactStatus) :
    (personnel.expected m k u a b).2 = .established ↔
      ((m = .established ∧ k = .established) ∧ u = .established) ∧
      a = .established ∧ b = .established := by
  simp only [personnel, withinDomain_yes, FactStatus.and_eq_established_iff]

theorem review_before_finding (a b : FactStatus) :
    personnel.expected .established .established .undetermined a b =
      (.established, .undetermined) := rfl

/-- 第一分量为及时通报义务的触发，第二分量为结合情况可预警的依据。 -/
@[legal_model] def alert :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 47 "1"
        "国家反恐怖主义情报中心、地方反恐怖主义工作领导机构以及公安机关等有关部门应当对有关情报信息进行筛查、研判、核查、监控，认为有发生恐怖事件危险，需要采取相应的安全防范、应对处置措施的，应当及时通报有关部门和单位，并可以根据情况发出预警。有关部门和单位应当根据通报做好安全防范、应对处置工作。"
     methods := [.literal]
     conclusion := "认定有危险且需要措施即应及时通报。预警另看情况，属于可以采取的行动。"
     scopeNote := "只问研判后的通报和预警，不推定已经发生事件。"
     externalFacts := ["是否为本条研判主体、危险判断、措施需要及情况是否支持预警。"] },
   fun authority danger need circumstances =>
     let trigger := danger.and need
     (withinDomain authority trigger, withinDomain authority (trigger.and circumstances))⟩

theorem warning_iff (a d n c : FactStatus) :
    (alert.expected a d n c).2 = .established ↔
      a = .established ∧ (d = .established ∧ n = .established) ∧ c = .established := by
  simp only [alert, withinDomain_yes, FactStatus.and_eq_established_iff]

theorem notice_independent (c : FactStatus) :
    alert.expected .established .established .established c = (.established, c) := by
  cases c <;> rfl

/-- 发生地领导机构在事件发生后的履行情况。 -/
@[legal_model] def activation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 57 "1"
        "恐怖事件发生后，发生地反恐怖主义工作领导机构应当立即启动恐怖事件应对处置预案，确定指挥长。"
     methods := [.literal]
     conclusion := "发生地领导机构须立即启动预案并确定指挥长，两项分别查明。"
     scopeNote := "只核本句，不据此推定指挥长个人有权决定具体措施。"
     externalFacts := ["发生地领导机构身份、事件发生、立即启动、指挥长确定。"] },
   fun localBody occurred immediate appointed =>
     withinDomain (localBody.and occurred) (immediate.and appointed)⟩

theorem activation_iff (l e i a : FactStatus) :
    activation.expected l e i a = .established ↔
      (l = .established ∧ e = .established) ∧ i = .established ∧ a = .established := by
  simp only [activation, withinDomain_yes, FactStatus.and_eq_established_iff]

/-- 发现的对象可以只是疑似事件。 -/
@[legal_model] def policeResponse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 58 "1"
        "发现恐怖事件或者疑似恐怖事件后，公安机关应当立即进行处置，并向反恐怖主义工作领导机构报告"
     methods := [.literal]
     conclusion := "公安机关发现事件或疑似事件后，立即处置和向领导机构报告均不可缺。"
     scopeNote := "不以预案已经启动或指挥长已经确定为前提。"
     externalFacts := ["公安机关身份、发现事件或疑似事件、立即处置、向领导机构报告。"] },
   fun police detected suspected immediate reported =>
     withinDomain (police.and (detected.or suspected)) (immediate.and reported)⟩

theorem police_iff (p d s i r : FactStatus) :
    policeResponse.expected p d s i r = .established ↔
      (p = .established ∧ (d = .established ∨ s = .established)) ∧
      i = .established ∧ r = .established := by
  simp only [policeResponse, withinDomain_yes, FactStatus.and_eq_established_iff, either_yes]

theorem suspicion_only (i a : FactStatus) :
    policeResponse.expected .established .undetermined .established .established .negated = .negated ∧
    activation.expected .established .undetermined i a = .undetermined := by
  constructor <;> rfl

@[legal_model] def reporting :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_060", "2018-04-27"⟩ 58 "3"
        "指挥长确定后，现场指挥员应当向其请示、报告工作或者有关情况。"
     methods := [.literal]
     conclusion := "确定指挥长后，现场指挥员须向其请示并报告。"
     scopeNote := "只查确定后的履行，不推定现场指挥员人选。"
     externalFacts := ["现场指挥员身份、指挥长已确定、向其请示及报告工作或有关情况。"] },
   fun commander appointed asked reported =>
     withinDomain (commander.and appointed) (asked.and reported)⟩

theorem reporting_iff (c a q r : FactStatus) :
    reporting.expected c a q r = .established ↔
      (c = .established ∧ a = .established) ∧ q = .established ∧ r = .established := by
  simp only [reporting, withinDomain_yes, FactStatus.and_eq_established_iff]

theorem before_appointment (q r : FactStatus) :
    activation.expected .established .established .established .negated = .negated ∧
    reporting.expected .established .negated q r = .undetermined := by
  constructor <;> rfl

/-- 第33条：主体确证后，审查义务只取决于岗位性质。 -/
theorem counterterrorism_review_status (manager key unsuitable moved informed : FactStatus) :
    (personnel.expected manager key unsuitable moved informed).1 =
      if manager = .established then key else .undetermined := by
  cases manager <;> rfl

-- 已确认适合且未调岗、未通报，仍须审查。按适合结论改判为否会违反上式。
example :
    (personnel.expected .established .established .negated .negated .negated).1 =
      .established := rfl

/-- 第47条：通报取决于研判主体、危险和措施需要，预警情况不参与判断。 -/
theorem counterterrorism_notice_status (authority danger need circumstances : FactStatus) :
    (alert.expected authority danger need circumstances).1 =
      if authority ≠ .established then .undetermined
      else if danger = .negated ∨ need = .negated then .negated
      else if danger = .established ∧ need = .established then .established
      else .undetermined := by
  cases authority <;> cases danger <;> cases need <;> rfl

-- 即使主体适格且需要措施，危险已否定时也不触发通报。仅凭主体触发会违反上式。
example :
    (alert.expected .established .negated .established .established).1 = .negated := rfl

example (c : FactStatus) :
    (alert.expected .established .undetermined .established c).1 = .undetermined := rfl

-- 按原文顺序核对主引与列项定位，防止计算不变时误移条款。
example :
    [assistance.reading, contentResponse.reading, inspection.reading, embargo.reading,
     registration.reading, safeguards.reading, videoManagement.reading, retention.reading,
     personnel.reading, alert.reading, activation.reading, policeResponse.reading,
     reporting.reading].map (fun r => (r.source.provision.article, r.source.provision.paragraph)) =
    [(18,"1"), (19,"1"), (20,"1"), (20,"1"), (20,"2"), (32,"1"), (32,"3"), (32,"3"),
     (33,"1"), (47,"1"), (57,"1"), (58,"1"), (58,"3")] := by rfl

example :
    safeguards.reading.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)) =
    [(32,"1.1"), (32,"1.2"), (32,"1.3"), (32,"1.4"), (32,"1.5")] := by rfl

end CnLaw.Semantics.Counterterrorism.Prevention
