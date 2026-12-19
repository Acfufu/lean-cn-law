import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国突发公共卫生事件应对法》预案、监测预警与物资保障
2025-09-12 通过，2025-11-01 施行。国家市场监督管理总局刊载全文
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_e8dee9361eaa4d83a63f0c603dbf2df1.html

第19、20、23条检查预案与人员准备，第28、33、35条区分监测、报告、建议与发布，
第44、54条区分临时征用、补偿返还和常态储备。各环节独立取证，不以应为推定已为。
同一事项事实缺证或相互冲突填未定。即时性、必要性、管辖及特别法适用另核。
-/

namespace CnLaw.Semantics.PublicHealthEmergency.PreparednessWarning
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的确证条件，供并列事实证明复用"]
private theorem confirmedEither (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 每次查三份不同层次的预案。制定行为含所列机关身份，缺少该机关的记录填未定。 -/
@[legal_model] structure Plans where
  stateCouncil : FactStatus -- 国务院组织制定国家预案
  localGov : FactStatus -- 县级以上地方政府组织制定本地预案
  upperPlan : FactStatus -- 以上级预案为据
  localFacts : FactStatus -- 依本地实际
  localFiled : FactStatus -- 地方预案按规定报送备案
  department : FactStatus -- 县级以上政府卫生健康、疾控等部门制定部门预案
  withinDuties : FactStatus -- 依据本部门职责
  deptFiled : FactStatus -- 部门预案按规定报送备案

@[legal_model] def planChecks : LegalModel (Plans → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 19 "2"
       "国务院组织制定国家突发公共卫生事件应急预案。县级以上地方人民政府根据上级人民政府的突发公共卫生事件应急预案和本行政区域的实际情况，组织制定本行政区域的突发公共卫生事件应急预案，并按照国家有关规定报送备案。县级以上人民政府卫生健康、疾病预防控制等部门依据各自职责制定本部门的突发公共卫生事件应急预案，并按照国家有关规定报送备案。"
     methods := [.literal]
     conclusion := "分别核查国务院组织制定、地方组织制定及备案、部门按职责制定及备案。"
     scopeNote := "只检查本款列出的手续，不判断预案效力或国家预案有无其他备案要求。"
     externalFacts := ["各机关实际制定行为、依据及是否依国家规定报送备案。"] },
   fun f => (f.stateCouncil, (f.localGov.and f.upperPlan).and (f.localFacts.and f.localFiled),
     f.department.and (f.withinDuties.and f.deptFiled))⟩

theorem health_plan_state_council (f : Plans) :
    (planChecks.expected f).1 = f.stateCouncil := rfl

theorem health_plan_local_government (f : Plans) :
    (planChecks.expected f).2.1 =
      (f.localGov.and f.upperPlan).and (f.localFacts.and f.localFiled) := rfl

theorem health_plan_department (f : Plans) :
    (planChecks.expected f).2.2 = f.department.and (f.withinDuties.and f.deptFiled) := rfl

-- 仅部门未备案。交换后两项会把地方误判为否、部门误判为是。
example :
    planChecks.expected ⟨.established, .established, .established, .established,
      .established, .established, .established, .negated⟩ =
      (.established, .established, .negated) := rfl

theorem health_plan_levels (f : Plans) :
    planChecks.expected f = (.established, .established, .established) ↔
      f.stateCouncil = .established ∧
      ((f.localGov = .established ∧ f.upperPlan = .established) ∧
       f.localFacts = .established ∧ f.localFiled = .established) ∧
      f.department = .established ∧ f.withinDuties = .established ∧ f.deptFiled = .established := by
  simp only [planChecks, Prod.mk.injEq, FactStatus.and_eq_established_iff]

/-- 逐项核实是否构成需修订的依据，不以一次演练或任何变化自动替代判断。 -/
@[legal_model] def revisionDue :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 19 "3"
       "应急预案制定机关应当广泛听取有关部门、单位、专家和社会各方面意见，增强应急预案的科学性、针对性和可操作性，并根据实际需要、情势变化、应急演练中发现的问题等及时修订。"
     methods := [.literal]
     conclusion := "对制定机关，实际需要、情势变化、演练问题等有一项已足以要求修订，即应及时修订。"
     scopeNote := "只判及时修订事由，不设周期。未查清其他事由时不能从前三项均否推出无需修订。"
     externalFacts := ["制定机关身份、各情形是否足以要求修订及其他依据，含综合评估。"] },
   fun maker need change drill other => if maker = .established then
     (need.or change).or (drill.or other) else .undetermined⟩

theorem health_revision_grounds (m n c d o : FactStatus) :
    revisionDue.expected m n c d o = .established ↔ m = .established ∧
      ((n = .established ∨ c = .established) ∨ d = .established ∨ o = .established) := by
  by_cases h : m = .established <;> simp [revisionDue, h, confirmedEither]

theorem health_revision_open (o : FactStatus) :
    revisionDue.expected .established .negated .negated .negated o = o := by
  cases o <;> rfl

@[legal_model] def facilityPlan :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 20 "1"
       "下列单位应当评估本单位发生突发公共卫生事件的风险，针对可能发生的突发公共卫生事件，制定相应的应急预案，并组织开展演练："
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 20 "1.1"
       "（一）医疗卫生机构；", .relatedProvision, "只取医疗卫生机构一项。"⟩]
     conclusion := "医疗卫生机构须评估本单位风险、针对可能事件制订预案并组织演练。"
     scopeNote := "其他单位另查其余各项。"
     externalFacts := ["医疗卫生机构身份、风险评估、针对性预案、组织演练。"] },
   fun medical risk plan drill => if medical = .established then risk.and (plan.and drill)
     else .undetermined⟩

theorem health_facility_drills (m r p d : FactStatus) :
    facilityPlan.expected m r p d = .established ↔
      m = .established ∧ r = .established ∧ p = .established ∧ d = .established := by
  by_cases h : m = .established <;> simp [facilityPlan, h, FactStatus.and_eq_established_iff]

/-- 二级以上包含二级。两类身份各自核定，基层不从等级反推。 -/
@[legal_model] def staffing :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 23 "1"
       "二级以上医疗机构应当指定科室、配备专职人员承担卫生应急工作，组建本机构的卫生应急队伍。基层医疗卫生机构应当指定人员负责卫生应急工作。"
     methods := [.literal]
     conclusion := "二级以上医疗机构核科室、专职人员及队伍，基层医疗卫生机构另核指定人员。"
     scopeNote := "分别检查履行。身份未确认的分支未定，不能由另一分支替代。"
     externalFacts := ["两类资格、指定科室、配备专职人员、组队和指定负责人事实。"] },
   fun graded primary office staff team person =>
     (if graded = .established then office.and (staff.and team) else .undetermined,
      if primary = .established then person else .undetermined)⟩

theorem health_staffing_graded (g b o s t p : FactStatus) :
    (staffing.expected g b o s t p).1 =
      if g = .established then o.and (s.and t) else .undetermined := rfl

theorem health_staffing_primary (g b o s t p : FactStatus) :
    (staffing.expected g b o s t p).2 =
      if b = .established then p else .undetermined := rfl

-- 基层已指定人员。给第二项加等级限制会误判为双待核。
example (o s t : FactStatus) :
    staffing.expected .negated .established o s t .established =
      (.undetermined, .established) := rfl

theorem health_staffing_parallel (g b o s t p : FactStatus) :
    staffing.expected g b o s t p = (.established, .established) ↔
      (g = .established ∧ o = .established ∧ s = .established ∧ t = .established) ∧
      b = .established ∧ p = .established := by
  by_cases hg : g = .established <;> by_cases hb : b = .established <;>
    simp [staffing, hg, hb, FactStatus.and_eq_established_iff]

example (s : FactStatus) :
    facilityPlan.expected .established .established .established .established = .established ∧
    (staffing.expected .established .undetermined .established s .negated .undetermined).1 =
      .negated := by cases s <;> decide

/-- 网络建设和哨点履职分开。网络覆盖范围交由外部核对，不能从单位类别推定已设哨点。 -/
@[legal_model] def sentinel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 28 "2"
       "县级以上地方人民政府组织建立覆盖医疗卫生机构、学校、托育机构、养老机构、检验检测机构、药品经营企业、互联网健康服务企业、车站、港口、机场、饮用水供水单位、食品集中交易市场、物流仓储中心、医疗和生活污水处理单位、医疗废物处置单位等的突发公共卫生事件监测哨点网络，收集患者就医症状、群体性不明原因疾病、异常健康事件等突发公共卫生事件相关信息。监测哨点应当按照规定报告信息，配合疾病预防控制机构开展突发公共卫生事件监测工作。"
     methods := [.literal]
     conclusion := "县级以上地方政府组织建网并收集信息，哨点按规定报告并配合监测。"
     scopeNote := "分别核查建网方和具体哨点，不判定某单位当然取得哨点身份。"
     externalFacts := ["属地政府身份、建网及法定覆盖、收集相关信息、哨点身份、按规定报告、配合疾控机构。"] },
   fun localGov network collect site report cooperate =>
     (if localGov = .established then network.and collect else .undetermined,
      if site = .established then report.and cooperate else .undetermined)⟩

theorem health_sentinel_independent (g n c r k : FactStatus) :
    (sentinel.expected g n c .established r k).2 = .established ↔
      r = .established ∧ k = .established := FactStatus.and_eq_established_iff _ _

theorem health_network_no_site_inference (n c r k : FactStatus) :
    ((sentinel.expected .established n c .undetermined r k).1 = .established ↔
      n = .established ∧ c = .established) ∧
    (sentinel.expected .established n c .undetermined r k).2 = .undetermined :=
  ⟨FactStatus.and_eq_established_iff _ _, rfl⟩

/-- 核查同一疾控机构。后两项发现均包括已经发生或可能发生，报告路径须在核实后发现。 -/
@[legal_model] structure Detection where
  agency : FactStatus
  monitoring : FactStatus -- 监测中发现
  received : FactStatus -- 接报
  verifiedFinding : FactStatus -- 就该报告调查、核实后发现

@[legal_model] def escalation : LegalModel (Detection → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 33 "2"
       "疾病预防控制机构在监测中发现或者接到报告并开展调查、核实后发现发生或者可能发生突发公共卫生事件的，应当立即向同级卫生健康主管部门、疾病预防控制部门和上级疾病预防控制机构报告。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 33 "1"
       "疾病预防控制机构接到突发公共卫生事件报告后，应当立即进行调查、核实。", .relatedProvision, "接报即须立即调查、核实。"⟩]
     conclusion := "先列立即调查核实义务，再列立即向同级卫健、疾控部门和上级疾控机构报告的义务。监测发现可独立触发后者。"
     scopeNote := "接报被否定却确认就该报告核实后发现时，两项待核。未核实接报不从后续记录倒推。"
     externalFacts := ["疾控机构资格、监测发现、接报及调查核实后的发现。"] },
   fun f => if f.agency ≠ .established ∨
     (f.received = .negated ∧ f.verifiedFinding = .established) then
       (.undetermined, .undetermined)
     else (f.received, f.monitoring.or (f.received.and f.verifiedFinding))⟩

theorem health_detection_routes (f : Detection) :
    (escalation.expected f).2 = .established ↔
      ¬ (f.agency ≠ .established ∨ (f.received = .negated ∧ f.verifiedFinding = .established)) ∧
      (f.monitoring = .established ∨
        f.received = .established ∧ f.verifiedFinding = .established) := by
  unfold escalation
  simp only
  split <;> simp_all [confirmedEither, FactStatus.and_eq_established_iff]

theorem health_inquiry_first (v : FactStatus) :
    escalation.expected ⟨.established, .negated, .established, v⟩ = (.established, v) := by
  cases v <;> rfl

theorem health_detection_conflict (m : FactStatus) :
    escalation.expected ⟨.established, m, .negated, .established⟩ =
      (.undetermined, .undetermined) := rfl

/-- 只查两部门立即报告本级人民政府这一环节。 -/
@[legal_model] def reportOnReceipt : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 33 "2"
       "卫生健康主管部门、疾病预防控制部门接到报告后，应当立即报告本级人民政府"
     methods := [.literal]
     conclusion := "卫生健康、疾控部门收到事件报告即须立即报告本级政府，不以预警建议为条件。"
     scopeNote := "仅查本级路径，其他同时报告和通报义务另核。"
     externalFacts := ["两部门主体资格及实际收到报告的事实。"] },
   fun departments received => if departments = .established then received else .undetermined⟩

/-- 各环节针对不同主体的实际记录。收到建议不等于专家已研判，也不推定政府已发布。 -/
@[legal_model] def warningAdvice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → (FactStatus × FactStatus) →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 35 "1"
       "疾病预防控制机构发现可能发生突发公共卫生事件，经评估认为需要发布预警的，向同级卫生健康主管部门、疾病预防控制部门报告时应当同时提出发布预警的建议。卫生健康主管部门、疾病预防控制部门收到建议后，应当立即组织专家进行分析研判；需要发布预警的，应当立即报告本级人民政府。"
     methods := [.literal]
     conclusion := "疾控机构发现可能发生且评估需预警，向同级两部门报告时须同时建议。两部门收到建议须立即组织专家研判，需要发布时须立即报告本级政府。"
     scopeNote := "依次判建议、研判及本建议程序内报告的触发。其他报告途径另核。"
     externalFacts := ["机构身份、可能发生的发现、评估结论、两部门身份、实际收件和研判后是否需发布。"] },
   fun agency possible assessed departments receiptAndNeed =>
     (if agency = .established then possible.and assessed else .undetermined,
      if departments = .established then receiptAndNeed.1 else .undetermined,
      if departments = .established then receiptAndNeed.1.and receiptAndNeed.2 else .undetermined)⟩

theorem health_advice_stages (p a r n : FactStatus) :
    warningAdvice.expected .established p a .established (r,n) =
      (.established, .established, .established) ↔
      (p = .established ∧ a = .established) ∧ r = .established ∧ n = .established := by
  simp [warningAdvice, FactStatus.and_eq_established_iff]

/-- 两部门收到事件报告即有报告义务，不能等待预警建议或研判结论。 -/
theorem health_report_before_warning (r n : FactStatus) :
    (escalation.expected ⟨.established,.established,.negated,.negated⟩).2 = .established ∧
    reportOnReceipt.expected .established .established = .established ∧
    warningAdvice.expected .established .established .undetermined .established (r,n) =
      (.undetermined,r,r.and n) ∧
    reportOnReceipt.expected .negated r = .undetermined := by
  cases r <;> cases n <;> decide

/-- 同一政府决定环节。前一项查及时决定是否发布，后三项查发布所生义务及许可。 -/
@[legal_model] structure Publication where
  government : FactStatus -- 有权决定的本级人民政府
  decidedInTime : FactStatus -- 已及时作出是否发布的决定
  issued : FactStatus -- 实际发布
  superior : FactStatus -- 同时报告上一级
  peers : FactStatus -- 已履行对可能受影响地区同级政府的通报要求
  higherPrevention : FactStatus -- 需上级采取防范措施
  leapNecessary : FactStatus -- 越级上报必要性

@[legal_model] def publicationChecks :
    LegalModel (Publication → FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 35 "1"
       "人民政府应当及时决定是否发布预警；发布预警的，应当同时报告上一级人民政府，必要时可以越级上报，并通报可能受到影响地区的同级人民政府；需要上级人民政府采取防范措施的，应当同时提出建议。"
     methods := [.literal]
     conclusion := "分别核及时决定、发布后的同时上报和通报履行、同时建议上级防范的义务、可越级上报的条件。"
     scopeNote := "就已进入决定程序且有上一级的政府核查。未确认发布时不评价发布后的履行。越级不能代替逐级。"
     externalFacts := ["政府权限、决定及时性、发布、上报和通报、上级防范需要、越级必要性。"] },
   fun f => if f.government = .established then
     (f.decidedInTime, if f.issued = .established then f.superior.and f.peers else .undetermined,
      f.issued.and f.higherPrevention, f.issued.and f.leapNecessary)
     else (.undetermined, .undetermined, .undetermined, .undetermined)⟩

theorem health_publication_duties (f : Publication) :
    (publicationChecks.expected f).2.1 = .established ↔
      f.government = .established ∧ f.issued = .established ∧
      f.superior = .established ∧ f.peers = .established := by
  by_cases g : f.government = .established <;> by_cases i : f.issued = .established <;>
    simp [publicationChecks, g, i, FactStatus.and_eq_established_iff]

theorem health_leap_no_cure (d p h : FactStatus) :
    publicationChecks.expected ⟨.established,d,.established,.negated,p,h,.established⟩ =
      (d,.negated,h,.established) := by cases h <;> rfl

theorem health_decision_without_issue (s p h l : FactStatus) :
    publicationChecks.expected ⟨.established,.established,.negated,s,p,h,l⟩ =
      (.established,.undetermined,.negated,.negated) := rfl

/-- 对同一次临时征用，中央和地方身份指同一行为人。地域与身份分开核实。 -/
@[legal_model] structure Taking where
  central : FactStatus -- 国务院及其有关部门
  localAuthority : FactStatus -- 县级以上地方人民政府及其有关部门
  nationalOrCross : FactStatus -- 全国或者跨省级行政区域范围
  ownArea : FactStatus -- 本行政区域内
  occurred : FactStatus
  needed : FactStatus -- 应急处置需要
  covered : FactStatus -- 本款所列财物，含其他物资

@[legal_model] def takingPower : LegalModel (Taking → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 44 "1"
       "突发公共卫生事件发生后，国务院及其有关部门有权在全国或者跨省级行政区域范围内，县级以上地方人民政府及其有关部门有权在本行政区域内，根据突发公共卫生事件应急处置需要，临时征用房屋、交通工具以及相关设施、设备、场地和其他物资"
     methods := [.literal]
     conclusion := "发生后且有处置需要，对本款财物分别适用中央全国或跨省级区域、地方本区域的权限。"
     scopeNote := "仅判断本款授权条件。双重身份冲突或主体未确认时未定，不判断征用程序和补偿。"
     externalFacts := ["同一行为人的机关身份和所涉地域、事件发生、处置需要及财物范围。"] },
   fun f =>
     let conditions := f.occurred.and (f.needed.and f.covered)
     if f.central = .established ∧ f.localAuthority = .established then .undetermined
     else if f.central = .established then f.nationalOrCross.and conditions
     else if f.localAuthority = .established then f.ownArea.and conditions
     else .undetermined⟩

theorem health_taking_jurisdiction (f : Taking) :
    takingPower.expected f = .established ↔
      ((f.central = .established ∧ f.localAuthority ≠ .established ∧ f.nationalOrCross = .established) ∨
       (f.localAuthority = .established ∧ f.central ≠ .established ∧ f.ownArea = .established)) ∧
      f.occurred = .established ∧ f.needed = .established ∧ f.covered = .established := by
  by_cases c : f.central = .established <;> by_cases l : f.localAuthority = .established <;>
    simp [takingPower, c, l, FactStatus.and_eq_established_iff]

theorem health_taking_no_actor (f : Taking) (h : f.central = f.localAuthority) :
    takingPower.expected f = .undetermined := by
  by_cases l : f.localAuthority = .established <;> simp [takingPower, h, l]

/-- 以已实际发生的行为为据，不以前款权限检查通过为补偿前提。 -/
@[legal_model] def redress :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 44 "2"
       "县级以上人民政府及其有关部门临时征用房屋、交通工具以及相关设施、设备、场地和其他物资，要求有关单位和个人提供技术支持的，应当依法及时给予公平、合理的补偿；能返还的，应当及时返还。"
     methods := [.literal]
     conclusion := "临时征用或要求技术支持均须依法及时给予公平合理补偿。对能返还的已征财物另查及时返还义务，返还不抵销补偿。"
     scopeNote := "第二项只判能返还时及时返还义务的触发。未征用时不评价财物可返还性，不计算金额。"
     externalFacts := ["县级以上政府及其有关部门身份、实际征用本款财物、要求提供技术支持、财物可返还性。"] },
   fun actor taken support returnable => if actor = .established then
     (taken.or support, taken.and returnable) else (.undetermined,.undetermined)⟩

theorem health_compensation_basis (g t s r : FactStatus) :
    (redress.expected g t s r).1 = .established ↔
      g = .established ∧ (t = .established ∨ s = .established) := by
  by_cases h : g = .established <;> simp [redress, h, confirmedEither]

theorem health_return_additive (s r : FactStatus) :
    redress.expected .established .established s r = (.established,r) := by
  cases r <;> rfl

/-- 医药储备的层次，不表示行政机关身份。 -/
@[legal_model, legal_non_action] inductive ReserveTier where
  | central -- 中央储备
  | localTier -- 地方储备
  deriving DecidableEq

@[legal_model] def reserveTiers : LegalModel (List ReserveTier) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 54 "2"
       "实行中央和地方两级储备。"
     methods := [.literal]
     conclusion := "医药储备的两级均须纳入。"
     scopeNote := "只列储备层次，不把家庭储备计入。" },
   [.central, .localTier]⟩

@[legal_model] def reserveMapping : LegalModel.EnumerationMapping reserveTiers :=
  { entries := [("中央", [.central]), ("地方", [.localTier])] }

@[legal_model] def reserveChecks :
    LegalModel ((ReserveTier → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_081", "2025-09-12"⟩ 54 "2"
       "国务院工业和信息化部门会同国务院有关部门，根据应对突发公共卫生事件的需要，加强国家医药储备，指导地方开展医药储备工作，完善储备调整、调用和轮换机制。"
     methods := [.literal]
     supporting := [⟨reserveTiers.reading.source, .relatedProvision, "区分储备层次和机制建设。"⟩]
     conclusion := "分别查两级医药储备和国务院工业和信息化部门会同有关部门完善调整、调用和轮换机制。"
     scopeNote := "只查储备层次和三项机制，不据此判断具体调用权限或征用权限。"
     externalFacts := ["两级储备情况、牵头部门身份、依需要会同有关部门完善各项机制的情况。"] },
   fun tier lead adjust dispatch rotate =>
     (FactStatus.all (reserveTiers.expected.map tier),
      if lead = .established then adjust.and (dispatch.and rotate) else .undetermined)⟩

theorem health_reserve_tiers (t : ReserveTier → FactStatus) (l a d r : FactStatus) :
    (reserveChecks.expected t l a d r).1 = (t .central).and (t .localTier) := by
  simp only [reserveChecks, reserveTiers, List.map, FactStatus.all, FactStatus.and_established]

theorem health_reserve_mechanism_status (t : ReserveTier → FactStatus) (l a d r : FactStatus) :
    (reserveChecks.expected t l a d r).2 =
      if l = .established then a.and (d.and r) else .undetermined := rfl

-- 两级储备齐备但轮换机制明确欠缺，交换两项会倒置判断。
example : reserveChecks.expected (fun _ => .established) .established .established
    .established .negated = (.established, .negated) := rfl

theorem health_reserve_mechanisms (t : ReserveTier → FactStatus) (l a d r : FactStatus) :
    reserveChecks.expected t l a d r = (.established,.established) ↔
      (t .central = .established ∧ t .localTier = .established) ∧
      l = .established ∧ a = .established ∧ d = .established ∧ r = .established := by
  by_cases h : l = .established <;>
    simp [reserveChecks, reserveTiers, h, FactStatus.all, FactStatus.and_eq_established_iff]

example : reserveChecks.expected (fun _ => .established) .established .established
    .undetermined .established = (.established, .undetermined) := rfl

-- 按条文顺序锁定主引和全部辅引，防止相邻款项错位。
example :
    [planChecks.reading, revisionDue.reading, facilityPlan.reading, staffing.reading,
     sentinel.reading, escalation.reading, reportOnReceipt.reading, warningAdvice.reading, publicationChecks.reading,
     takingPower.reading, redress.reading, reserveTiers.reading, reserveChecks.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    [((19,"2"),[]), ((19,"3"),[]), ((20,"1"),[(20,"1.1")]), ((23,"1"),[]),
     ((28,"2"),[]), ((33,"2"),[(33,"1")]), ((33,"2"),[]), ((35,"1"),[]), ((35,"1"),[]),
     ((44,"1"),[]), ((44,"2"),[]), ((54,"2"),[]), ((54,"2"),[(54,"2")])] := rfl

end CnLaw.Semantics.PublicHealthEmergency.PreparednessWarning
