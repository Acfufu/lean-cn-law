import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国深海海底区域资源勘探开发法》申请、作业与监督
2016-02-26 通过，2016-05-01 施行。全国人大常委会公报 2016 年第 2 号
https://wb.flk.npc.gov.cn/flfg/PDF/05dbc586a70640e790362c06c15f6900.pdf

第7、9、11、13、18、20至22条。逐次核对同一申请、合同、事故或检查。
主体与适用场景须确证，证据冲突记未决。否定仅针对所问条件，不推断处罚。
-/

namespace CnLaw.Semantics.DeepSeabed.Activities
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值计算的作用域保护，仅在上下文确证时读取结果"]
private def withinScope (context result : FactStatus) : FactStatus :=
  if context = .established then result else .undetermined

@[legal_auxiliary "作用域保护的确证条件"]
private theorem scope_iff (c r : FactStatus) :
    withinScope c r = .established ↔ c = .established ∧ r = .established := by
  cases c <;> simp [withinScope]

@[legal_auxiliary "三值析取的确证条件"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 申请材料分五项，工作计划须含环境影响资料和应急预案。 -/
@[legal_model, legal_non_action] inductive Material where
  | profile | area | capacity | plan | supplementary
  deriving DecidableEq, Repr

@[legal_model] def materials : LegalModel (List Material) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1"
        "中华人民共和国的公民、法人或者其他组织在向国际海底管理局申请从事深海海底区域资源勘探、开发活动前，应当向国务院海洋主管部门提出申请，并提交下列材料："
     methods := [.literal, .systematic]
     conclusion := "申请材料分五项，工作计划须含环境影响资料和应急预案。"
     scopeNote := "第五项以主管部门规定为限。"
     supporting := [⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1.1"
        "（一）申请者基本情况；", .relatedProvision, "第1项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1.2"
        "（二）拟勘探、开发区域位置、面积、矿产种类等说明；", .relatedProvision, "第2项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1.3"
        "（三）财务状况、投资能力证明和技术能力说明；", .relatedProvision, "第3项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1.4"
        "（四）勘探、开发工作计划，包括勘探、开发活动可能对海洋环境造成影响的相关资料，海洋环境严重损害等的应急预案；", .relatedProvision, "第4项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1.5"
        "（五）国务院海洋主管部门规定的其他材料。", .relatedProvision, "第5项的具体范围。"⟩] },
   [.profile, .area, .capacity, .plan, .supplementary]⟩

@[legal_model] def materialsTerms : LegalModel.EnumerationMapping materials :=
  { entries := [("申请者基本情况", [.profile]),
                ("拟勘探、开发区域位置、面积、矿产种类等说明", [.area]),
                ("财务状况、投资能力证明和技术能力说明", [.capacity]),
                ("勘探、开发工作计划", [.plan]),
                ("国务院海洋主管部门规定的其他材料", [.supplementary])] }

/-- 三类申请者均受中华人民共和国这一限定。 -/
@[legal_model, legal_non_action] inductive Applicant where
  | citizen | legalPerson | otherOrg
  deriving DecidableEq, Repr

@[legal_model] def applicants : LegalModel (List Applicant) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1"
        "中华人民共和国的公民、法人或者其他组织"
     methods := [.literal]
     conclusion := "三类申请者均受中华人民共和国这一限定。"
     scopeNote := "只列主体类别，国别联系另核。" },
   [.citizen, .legalPerson, .otherOrg]⟩

@[legal_model] def applicantsTerms : LegalModel.EnumerationMapping applicants :=
  { entries := [("公民", [.citizen]),
                ("法人", [.legalPerson]),
                ("其他组织", [.otherOrg])] }

/-- 第四项按工作计划及其两类必含内容核定。同一计划的各材料均在国际申请前核查。 -/
@[legal_model] def workPlan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 7 "1.4"
        "（四）勘探、开发工作计划，包括勘探、开发活动可能对海洋环境造成影响的相关资料，海洋环境严重损害等的应急预案；"
     methods := [.literal]
     conclusion := "提交计划还须包含可能影响海洋环境的资料和规定的应急预案。"
     scopeNote := "只核材料，不判断预案是否已经实际启动。" },
   fun plan impacts emergencyPlan => .all [plan, impacts, emergencyPlan]⟩

@[legal_model] def application : LegalModel (Applicant → (Applicant → FactStatus) → FactStatus → (Material → FactStatus) → FactStatus) :=
  ⟨{ source := materials.reading.source
     methods := [.literal, .systematic]
     conclusion := "以向国际海底管理局提出该申请为界，国内申请与每一项材料都须在此前提交。"
     scopeNote := "国内受理、许可与获准作业另核。"
     supporting := [⟨applicants.reading.source, .relatedProvision, "适用主体。"⟩]
     externalFacts := ["已分类主体的中国身份、事前向国务院海洋主管部门申请和逐项完整提交情况。无另定要求经核实才视作该项满足。"] },
   fun kind chinese priorOceanApplication priorDelivery =>
     withinScope ((chinese kind).and (.ofBool (applicants.expected.contains kind)))
       (priorOceanApplication.and (.all (materials.expected.map priorDelivery)))⟩

/-- 各类申请者均须满足顺序与全部材料要求。 -/
theorem application_iff (k : Applicant) (c : Applicant → FactStatus) (d : FactStatus) (m : Material → FactStatus) :
    application.expected k c d m = .established ↔
      c k = .established ∧ d = .established ∧ ∀ item, m item = .established := by
  have h : applicants.expected.contains k = true := by cases k <;> decide
  simp only [application, scope_iff, FactStatus.and_eq_established_iff, h,
    FactStatus.all_eq_established_iff, List.forall_mem_map]
  have allItems (i : Material) : i ∈ materials.expected := by cases i <;> decide
  simp [allItems, FactStatus.ofBool]

/-- 第四项任一内容缺失即否定，未发现缺失但尚有未核内容时待核。 -/
theorem seabed_plan_status (plan impacts emergencyPlan : FactStatus) :
    workPlan.expected plan impacts emergencyPlan =
      if plan = .negated ∨ impacts = .negated ∨ emergencyPlan = .negated then .negated
      else if plan = .established ∧ impacts = .established ∧ emergencyPlan = .established
        then .established else .undetermined := by
  cases plan <;> cases impacts <;> cases emergencyPlan <;> decide

/-- 第四项取工作计划的核定结果，其他四项及申请顺序各按其自身证据判断。 -/
theorem seabed_application_plan_status (k : Applicant) (c : Applicant → FactStatus)
    (prior p i e : FactStatus) (m : Material → FactStatus) :
    application.expected k c prior
      (fun item => if item = .plan then workPlan.expected p i e else m item) =
      if c k = .established then
        FactStatus.all [prior, m .profile, m .area, m .capacity, workPlan.expected p i e,
          m .supplementary]
      else .undetermined := by
  have h : applicants.expected.contains k = true := by cases k <;> decide
  simp only [application, h, FactStatus.ofBool, FactStatus.and_established]
  rfl

-- 若漏查环境影响资料，只有该资料缺失时就会误判为通过。
example : application.expected .citizen (fun _ => .established) .established
    (fun item => if item = .plan then workPlan.expected .established .negated .established
      else .established) = .negated := by decide

theorem missing_emergency_plan (k : Applicant) (p i : FactStatus) :
    application.expected k (fun _ => .established) .established
      (fun item => if item = .plan then workPlan.expected p i .negated else .established) =
        .negated := by
  cases k <;> cases p <;> cases i <;> rfl

theorem late_application (k : Applicant) (m : Material → FactStatus) :
    application.expected k (fun _ => .established) .negated m = .negated := by
  cases k <;> rfl

example : application.expected .citizen (fun _ => .established) .established
    (fun i => if i = .plan then workPlan.expected .established .established .undetermined
      else .established) = .undetermined := by decide

@[legal_model] def exclusive : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 9 "1"
        "承包者对勘探、开发合同区域内特定资源享有相应的专属勘探、开发权。"
     methods := [.literal]
     conclusion := "合同区域与合同中特定资源共同限定相应专属权。"
     scopeNote := "逐一核对所主张的勘探或开发权，不推定资源所有权。" },
   fun contractor inContractArea specifiedForRight =>
     withinScope contractor (inContractArea.and specifiedForRight)⟩

theorem exclusive_iff (c a r : FactStatus) :
    exclusive.expected c a r = .established ↔
      c = .established ∧
      a = .established ∧
      r = .established := by
  simp [exclusive, scope_iff, FactStatus.and_eq_established_iff]

@[legal_model] def performance : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 9 "2"
        "承包者应当履行勘探、开发合同义务，保障从事勘探、开发作业人员的人身安全，保护海洋环境。"
     methods := [.literal]
     conclusion := "合同履行、作业人员人身安全和海洋环境保护须分别落实。"
     scopeNote := "只核第二款，不代判安全生产法律责任。" },
   fun contractor contract safety environment =>
     withinScope contractor (.all [contract, safety, environment])⟩

theorem performance_iff (c d s e : FactStatus) :
    performance.expected c d s e = .established ↔
      c = .established ∧
      d = .established ∧
      s = .established ∧
      e = .established := by
  simp [performance, scope_iff, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 作业区域内明列保护对象为文物和铺设物。 -/
@[legal_model, legal_non_action] inductive ProtectedObject where
  | relic | installation
  deriving DecidableEq, Repr

@[legal_model] def objects : LegalModel (List ProtectedObject) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 9 "3"
        "作业区域内的文物、铺设物等"
     methods := [.literal]
     conclusion := "作业区域内明列保护对象为文物和铺设物。"
     scopeNote := "其他对象由外部核定。" },
   [.relic, .installation]⟩

@[legal_model] def objectsTerms : LegalModel.EnumerationMapping objects :=
  { entries := [("文物", [.relic]),
                ("铺设物", [.installation])] }

@[legal_model] def protection : LegalModel (FactStatus → FactStatus → FactStatus → (ProtectedObject → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 9 "3"
        "承包者从事勘探、开发作业应当保护作业区域内的文物、铺设物等。"
     methods := [.literal, .systematic]
     conclusion := "作业中的保护范围取决于作业区域及对象，不以该对象属于合同资源为条件。"
     scopeNote := "仅判保护义务的触发。"
     supporting := [⟨objects.reading.source, .relatedProvision, "明列对象。"⟩]
     externalFacts := ["其他对象是否有依据纳入等字范围。"] },
   fun contractor operating inWorkArea identified other =>
     withinScope contractor (operating.and (inWorkArea.and
       ((objects.expected.map identified).foldr FactStatus.or other)))⟩

/-- 即使文物不属于特定资源，也可同时成立保护义务。 -/
theorem relic_without_exclusivity (area other : FactStatus) :
    exclusive.expected .established area .negated = .negated ∧
    protection.expected .established .established .established
      (fun i => if i = .relic then .established else .negated) other = .established := by
  cases area <;> constructor <;> rfl

theorem protection_iff (c w a extra : FactStatus) (f : ProtectedObject → FactStatus) :
    protection.expected c w a f extra = .established ↔
      c = .established ∧ w = .established ∧ a = .established ∧
      (f .relic = .established ∨ f .installation = .established ∨ extra = .established) := by
  simp [protection, objects, scope_iff, FactStatus.and_eq_established_iff, either]

/-- 分别核对承包者的警报、报告和防损措施。 -/
@[legal_model, legal_action] inductive ResponseAction where
  | alarm | report | precautions
  deriving DecidableEq, Repr

@[legal_model] def responses : LegalModel (List ResponseAction) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 11 "1"
        "发生或者可能发生严重损害海洋环境等事故，承包者应当立即启动应急预案，并采取下列措施："
     methods := [.literal, .systematic]
     conclusion := "分别核对承包者的警报、报告和防损措施。"
     scopeNote := "第二项只计承包者立即报告，主管部门通报另核。"
     supporting := [⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 11 "1.1"
        "（一）立即发出警报；", .relatedProvision, "第1项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 11 "1.2"
        "（二）立即报告国务院海洋主管部门，国务院海洋主管部门应当及时通报有关机关；", .relatedProvision, "第2项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 11 "1.3"
        "（三）采取一切实际可行与合理的措施，防止、减少、控制对人身、财产、海洋环境的损害。", .relatedProvision, "第3项的具体范围。"⟩] },
   [.alarm, .report, .precautions]⟩

@[legal_model] def responsesTerms : LegalModel.EnumerationMapping responses :=
  { entries := [("立即发出警报", [.alarm]),
                ("立即报告国务院海洋主管部门", [.report]),
                ("采取一切实际可行与合理的措施", [.precautions])] }

@[legal_model] def responseActions :
    LegalModel (ResponseAction → List CnLaw.Semantics.Shared.ActionVocabulary.Action) :=
  ⟨{ source := responses.reading.source
     methods := [.literal]
     conclusion := "发出警报对应发出行为，报告与采取措施各有独立要求。"
     scopeNote := "只映射承包者的动作，不含部门通报。"
     supporting := responses.reading.supporting },
   fun | .alarm => [.issue] | .report => [.report] | .precautions => [.takeMeasure]⟩

@[legal_model] def emergency : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → (ResponseAction → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := responses.reading.source
     methods := [.literal]
     conclusion := "事故发生或可能发生任一确证即触发。另核立即启动及三项是否全部落实。"
     scopeNote := "未触发时不评履行。第三项涵盖一切实际可行与合理的防损、减损和控制措施。"
     externalFacts := ["事故范围，启动、警报和向国务院海洋主管部门报告是否立即，措施是否涵盖人身、财产、海洋环境。"] },
   fun contractor occurred possible immediateStart evidence =>
     let trigger := withinScope contractor (occurred.or possible)
     (trigger, withinScope trigger (immediateStart.and (.all (responses.expected.map evidence))))⟩

@[legal_model] def notice : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 11 "1.2"
        "（二）立即报告国务院海洋主管部门，国务院海洋主管部门应当及时通报有关机关；"
     methods := [.literal]
     conclusion := "主管部门收到该项报告后另查是否及时通报有关机关。"
     scopeNote := "只检查已收报告场景，不判断其他获知渠道。" },
   fun oceanAuthority received timelyNotice =>
     withinScope (oceanAuthority.and received) timelyNotice⟩

/-- 首分量独立于启动与各项措施。两种事故事实均被否定时才在适用范围内否定触发。 -/
theorem seabed_trigger_status (c actual risk start : FactStatus) (e : ResponseAction → FactStatus) :
    (emergency.expected c actual risk start e).1 =
      if c ≠ .established then .undetermined
      else if actual = .established ∨ risk = .established then .established
      else if actual = .negated ∧ risk = .negated then .negated else .undetermined := by
  cases c <;> cases actual <;> cases risk <;> rfl

-- 只按未来风险触发会把首分量改为否定，即使第二分量仍为肯定。
example : emergency.expected .established .established .negated .established
    (fun _ => .established) = (.established, .established) := by decide

theorem emergency_iff (c actual risk start : FactStatus) (e : ResponseAction → FactStatus) :
    (emergency.expected c actual risk start e).2 = .established ↔
      c = .established ∧ (actual = .established ∨ risk = .established) ∧
      start = .established ∧ e .alarm = .established ∧ e .report = .established ∧
      e .precautions = .established := by
  simp [emergency, responses, scope_iff, either, FactStatus.all,
    FactStatus.and_eq_established_iff, and_assoc]

/-- 风险已确证时，立即报告仍不能替代警报，部门及时通报也不能补足。 -/
theorem missing_alarm (start precautions : FactStatus) :
    emergency.expected .established .negated .established start
      (fun | .alarm => .negated | .report => .established | .precautions => precautions) =
        (.established, .negated) ∧
    notice.expected .established .established .established = .established := by
  cases start <;> constructor <;> rfl

theorem notice_iff (a r n : FactStatus) :
    notice.expected a r n = .established ↔
      a = .established ∧ r = .established ∧ n = .established := by
  simp [notice, scope_iff, FactStatus.and_eq_established_iff, and_assoc]

/-- 分别核合同与部门标准、海况调查至影响评估、方案制定至原始记录保存。 -/
@[legal_model] structure Monitoring where
  contractStandard : FactStatus
  authorityStandard : FactStatus
  survey : FactStatus
  baseline : FactStatus
  assessment : FactStatus
  plan : FactStatus
  execution : FactStatus
  impactTracking : FactStatus
  equipment : FactStatus
  originals : FactStatus

@[legal_model] def monitoring : LegalModel (FactStatus → Monitoring → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 13 "1"
        "承包者应当按照勘探、开发合同的约定和要求、国务院海洋主管部门规定，调查研究勘探、开发区域的海洋状况，确定环境基线，评估勘探、开发活动可能对海洋环境的影响；制定和执行环境监测方案，监测勘探、开发活动对勘探、开发区域海洋环境的影响，并保证监测设备正常运行，保存原始监测记录。"
     methods := [.literal]
     conclusion := "两类依据和分号两侧工作均须满足。制定方案不能代替执行。"
     scopeNote := "核查同一承包者应完成的工作，不推定具体频率。" },
   fun contractor m => withinScope contractor (.all [
     m.contractStandard, m.authorityStandard, m.survey, m.baseline, m.assessment,
     m.plan, m.execution, m.impactTracking, m.equipment, m.originals])⟩

theorem monitoring_iff (c : FactStatus) (m : Monitoring) :
    monitoring.expected c m = .established ↔
      c = .established ∧
      m.contractStandard = .established ∧
      m.authorityStandard = .established ∧
      m.survey = .established ∧
      m.baseline = .established ∧
      m.assessment = .established ∧
      m.plan = .established ∧
      m.execution = .established ∧
      m.impactTracking = .established ∧
      m.equipment = .established ∧
      m.originals = .established := by
  simp [monitoring, scope_iff, FactStatus.all, FactStatus.and_eq_established_iff]

example : monitoring.expected .established
    ⟨.established, .established, .established, .established, .established,
     .established, .established, .established, .established, .undetermined⟩ =
    .undetermined := by decide

/-- 按规定应汇交的载体可能包括资料副本、实物样本或目录。 -/
@[legal_model, legal_non_action] inductive DepositForm where
  | copy | sample | catalogue
  deriving DecidableEq, Repr

@[legal_model] def forms : LegalModel (List DepositForm) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 18 "1"
        "有关资料副本、实物样本或者目录"
     methods := [.literal]
     conclusion := "按规定应汇交的载体可能包括资料副本、实物样本或目录。"
     scopeNote := "由适用规定核定组合。" },
   [.copy, .sample, .catalogue]⟩

@[legal_model] def formsTerms : LegalModel.EnumerationMapping forms :=
  { entries := [("有关资料副本", [.copy]),
                ("实物样本", [.sample]),
                ("目录", [.catalogue])] }

/-- 同一载体按规定向海洋主管部门、其他相关部门汇交的落实情况。 -/
@[legal_model] structure Delivery where
  oceanAuthority : FactStatus
  otherDepartments : FactStatus

@[legal_model] def deposit : LegalModel (FactStatus → (DepositForm → FactStatus) → (DepositForm → Delivery) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 18 "1"
        "从事深海海底区域资源调查活动的公民、法人或者其他组织，应当按照有关规定将有关资料副本、实物样本或者目录汇交国务院海洋主管部门和其他相关部门。"
     methods := [.literal, .systematic]
     conclusion := "对已核定的汇交方案，逐种查应交载体是否按规定交齐两类部门。"
     scopeNote := "只核有汇交对象的调查批次。空方案或方案不明留待核实。"
     supporting := [⟨forms.reading.source, .relatedProvision, "载体范围。"⟩]
     externalFacts := ["调查主体资格，适用规定允许的本次方案及收件范围。每一交付事实按该载体适用的部门要求核定。"] },
   fun surveyor required delivered =>
     let selected := forms.expected.filter (fun i => required i == .established)
     let known := forms.expected.all (fun i => required i != .undetermined)
     withinScope (surveyor.and (.ofBool (known && !selected.isEmpty)))
       (.all (selected.map fun i =>
         (delivered i).oceanAuthority.and (delivered i).otherDepartments))⟩

@[legal_model] def contractDeposit : LegalModel (FactStatus → FactStatus → (DepositForm → FactStatus) → (DepositForm → Delivery) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 18 "2"
        "承包者从事深海海底区域资源勘探、开发活动取得的有关资料、实物样本等的汇交，适用前款规定。"
     methods := [.literal, .systematic]
     conclusion := "承包者从勘探、开发取得有关成果时适用同一汇交规则。"
     scopeNote := "其他成果是否纳入按规定外核。"
     supporting := [⟨deposit.reading.source, .relatedProvision, "前款的汇交要求。"⟩] },
   fun contractor obtained =>
     deposit.expected (contractor.and obtained)⟩

@[legal_model] def custody : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 18 "1"
        "负责接受汇交的部门应当对汇交的资料和实物样本进行登记、保管，并按照有关规定向社会提供利用。"
     methods := [.literal]
     conclusion := "负责接收的部门对已交资料和实物样本须登记、保管并按规定提供利用。"
     scopeNote := "目录单独处理及个案保密条件不由本句确定。"
     externalFacts := ["是否收到资料或样本，向社会提供利用是否符合适用规定。"] },
   fun responsible received registration safekeeping regulatedAccess =>
     withinScope (responsible.and received) (.all [registration, safekeeping, regulatedAccess])⟩

@[legal_auxiliary "三值合取中任一项否定即否定"]
private theorem and_negative (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "逐项合取的否定条件"]
private theorem all_negative (xs : List FactStatus) :
    FactStatus.all xs = .negated ↔ FactStatus.negated ∈ xs := by
  induction xs with
  | nil => simp [FactStatus.all]
  | cons x xs ih => rw [FactStatus.all, and_negative, ih, List.mem_cons, eq_comm (a := x)]

@[legal_auxiliary "仅在适用范围确证时给出否定结果"]
private theorem scope_negative (c r : FactStatus) :
    withinScope c r = .negated ↔ c = .established ∧ r = .negated := by
  cases c <;> simp [withinScope]

/-- 调查者的方案须已核清且非空。逐项查两类部门，任一应交端确证漏交即否定。 -/
theorem seabed_survey_deposit_iff (s : FactStatus) (r : DepositForm → FactStatus)
    (d : DepositForm → Delivery) :
    let applicable := s = .established ∧ (∀ i, r i ≠ .undetermined) ∧ ∃ i, r i = .established
    (deposit.expected s r d = .established ↔ applicable ∧
      ∀ i, r i = .established →
        (d i).oceanAuthority = .established ∧ (d i).otherDepartments = .established) ∧
    (deposit.expected s r d = .negated ↔ applicable ∧
      ∃ i, r i = .established ∧
        ((d i).oceanAuthority = .negated ∨ (d i).otherDepartments = .negated)) := by
  have mem (i : DepositForm) : i ∈ forms.expected := by cases i <;> decide
  have ofBool (b : Bool) : FactStatus.ofBool b = .established ↔ b = true := by
    cases b <;> decide
  simp [deposit, scope_iff, scope_negative, FactStatus.and_eq_established_iff, ofBool,
    FactStatus.all_eq_established_iff, all_negative, List.mem_map,
    and_negative, List.mem_filter, List.filter_eq_nil_iff, Classical.not_forall, mem, and_assoc]

/-- 承包者还须确证取得成果，随后对任意方案逐项核对两类部门。 -/
theorem seabed_contract_deposit_iff (c o : FactStatus) (r : DepositForm → FactStatus)
    (d : DepositForm → Delivery) :
    let applicable := c = .established ∧ o = .established ∧
      (∀ i, r i ≠ .undetermined) ∧ ∃ i, r i = .established
    (contractDeposit.expected c o r d = .established ↔ applicable ∧
      ∀ i, r i = .established →
        (d i).oceanAuthority = .established ∧ (d i).otherDepartments = .established) ∧
    (contractDeposit.expected c o r d = .negated ↔ applicable ∧
      ∃ i, r i = .established ∧
        ((d i).oceanAuthority = .negated ∨ (d i).otherDepartments = .negated)) := by
  simpa only [contractDeposit, FactStatus.and_eq_established_iff, and_assoc] using
    seabed_survey_deposit_iff (c.and o) r d

/-- 任一载体要求未明时，即使其他载体已选且有漏交，两类主体的结果也都待核。 -/
theorem seabed_schedule_pending (s c o : FactStatus) (r : DepositForm → FactStatus)
    (d : DepositForm → Delivery) (h : ∃ i, r i = .undetermined) :
    deposit.expected s r d = .undetermined ∧ contractDeposit.expected c o r d = .undetermined := by
  obtain ⟨i, hi⟩ := h
  have pending (a : FactStatus) : deposit.expected a r d = .undetermined := by
    have unknown : forms.expected.all (fun j => r j != .undetermined) = false := by
      apply Bool.eq_false_iff.mpr
      intro known
      have mem : i ∈ forms.expected := by cases i <;> decide
      have := List.all_eq_true.mp known i mem
      simp [hi] at this
    simp only [deposit, unknown, Bool.false_and]
    cases a <;> rfl
  exact ⟨pending s, pending (c.and o)⟩

-- 仅要求目录且只送海洋主管部门。漏查其他相关部门会使两条路径都误判为通过。
example :
    let r : DepositForm → FactStatus := fun | .catalogue => .established | _ => .negated
    let d : DepositForm → Delivery := fun _ => ⟨.established, .negated⟩
    deposit.expected .established r d = .negated ∧
      contractDeposit.expected .established .established r d = .negated := by decide

/-- 已核定要求副本和样本时，交目录不能替代任一载体或收件部门。 -/
theorem two_forms_iff (c o : FactStatus) (d : DepositForm → Delivery) :
    contractDeposit.expected c o
      (fun | .catalogue => .negated | _ => .established) d = .established ↔
      c = .established ∧ o = .established ∧
      (d .copy).oceanAuthority = .established ∧ (d .copy).otherDepartments = .established ∧
      (d .sample).oceanAuthority = .established ∧ (d .sample).otherDepartments = .established := by
  change withinScope ((c.and o).and .established)
    (.all [(d .copy).oceanAuthority.and (d .copy).otherDepartments,
           (d .sample).oceanAuthority.and (d .sample).otherDepartments]) = .established ↔ _
  simp [scope_iff, FactStatus.all, FactStatus.and_eq_established_iff, and_assoc]

theorem uncertain_schedule (d : DepositForm → Delivery) (s : FactStatus) :
    deposit.expected s (fun _ => .undetermined) d = .undetermined ∧
    deposit.expected s (fun _ => .negated) d = .undetermined := by
  cases s <;> constructor <;> rfl

theorem custody_iff (a b r k u : FactStatus) :
    custody.expected a b r k u = .established ↔
      a = .established ∧ b = .established ∧ r = .established ∧
      k = .established ∧ u = .established := by
  simp [custody, scope_iff, FactStatus.all, FactStatus.and_eq_established_iff, and_assoc]

/-- 定期报告分四项，年度投资是报告内容。 -/
@[legal_model, legal_non_action] inductive ReportItem where
  | operations | monitoring | annualInvestment | additional
  deriving DecidableEq, Repr

@[legal_model] def reportItems : LegalModel (List ReportItem) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 20 "1"
        "承包者应当定期向国务院海洋主管部门报告下列履行勘探、开发合同的事项："
     methods := [.literal, .systematic]
     conclusion := "定期报告分四项，年度投资是报告内容。"
     scopeNote := "不由年度投资推导报告周期。"
     supporting := [⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 20 "1.1"
        "（一）勘探、开发活动情况；", .relatedProvision, "第1项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 20 "1.2"
        "（二）环境监测情况；", .relatedProvision, "第2项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 20 "1.3"
        "（三）年度投资情况；", .relatedProvision, "第3项的具体范围。"⟩,
       ⟨.inEdition ⟨"cn_07_017", "2016-05-01"⟩ 20 "1.4"
        "（四）国务院海洋主管部门要求的其他事项。", .relatedProvision, "第4项的具体范围。"⟩] },
   [.operations, .monitoring, .annualInvestment, .additional]⟩

@[legal_model] def reportItemsTerms : LegalModel.EnumerationMapping reportItems :=
  { entries := [("勘探、开发活动情况", [.operations]),
                ("环境监测情况", [.monitoring]),
                ("年度投资情况", [.annualInvestment]),
                ("国务院海洋主管部门要求的其他事项", [.additional])] }

@[legal_model] def report : LegalModel (FactStatus → FactStatus → FactStatus → (ReportItem → FactStatus) → FactStatus) :=
  ⟨{ source := reportItems.reading.source
     methods := [.literal]
     conclusion := "定期向国务院海洋主管部门报告，逐项核内容。"
     scopeNote := "限同一应报告期。其他事项仅及主管部门要求范围。"
     externalFacts := ["是否符合定期要求、收件机关及逐项覆盖情况。核实无其他要求时第四项满足。"] },
   fun contractor periodic toOcean coverage =>
     withinScope contractor (.all (periodic :: toOcean :: reportItems.expected.map coverage))⟩

theorem report_iff (c p a : FactStatus) (f : ReportItem → FactStatus) :
    report.expected c p a f = .established ↔
      c = .established ∧ p = .established ∧ a = .established ∧
      f .operations = .established ∧ f .monitoring = .established ∧
      f .annualInvestment = .established ∧ f .additional = .established := by
  simp [report, reportItems, scope_iff, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 监测工作全部完成，也不能补足定期报告遗漏的监测情况。 -/
theorem monitoring_without_report (m : Monitoring)
    (h : monitoring.expected .established m = .established) :
    m.originals = .established ∧
    report.expected .established .established .established
      (fun i => if i = .monitoring then .negated else .established) = .negated := by
  rw [monitoring_iff] at h
  obtain ⟨_, _, _, _, _, _, _, _, _, _, last⟩ := h
  exact ⟨last, rfl⟩

/-- 明列检查对象包括实物和航海日志、记录、数据。 -/
@[legal_model, legal_non_action] inductive InspectionObject where
  | ship | facility | equipment | log | record | data
  deriving DecidableEq, Repr

@[legal_model] def targets : LegalModel (List InspectionObject) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 21 "1"
        "船舶、设施、设备以及航海日志、记录、数据等"
     methods := [.literal]
     conclusion := "明列检查对象包括实物和航海日志、记录、数据。"
     scopeNote := "等字范围另核。" },
   [.ship, .facility, .equipment, .log, .record, .data]⟩

@[legal_model] def targetsTerms : LegalModel.EnumerationMapping targets :=
  { entries := [("船舶", [.ship]),
                ("设施", [.facility]),
                ("设备", [.equipment]),
                ("航海日志", [.log]),
                ("记录", [.record]),
                ("数据", [.data])] }

@[legal_model] def inspect : LegalModel (FactStatus → FactStatus → FactStatus → (InspectionObject → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 21 "1"
        "国务院海洋主管部门可以检查承包者用于勘探、开发活动的船舶、设施、设备以及航海日志、记录、数据等。"
     methods := [.literal, .systematic]
     conclusion := "该部门可以检查承包者用于相应活动的对象，列名本身不足。"
     scopeNote := "仅核本条权限，不判断是否必须检查某物。"
     supporting := [⟨targets.reading.source, .relatedProvision, "六类明列对象。"⟩]
     externalFacts := ["用于勘探开发的事实、对象分类以及其他纳入依据。"] },
   fun oceanAuthority contractor activityUse identified extra =>
     withinScope (oceanAuthority.and contractor)
       (activityUse.and ((targets.expected.map identified).foldr FactStatus.or extra))⟩

theorem inspect_iff (a c u extra : FactStatus) (f : InspectionObject → FactStatus) :
    inspect.expected a c u f extra = .established ↔
      a = .established ∧ c = .established ∧ u = .established ∧
      (f .ship = .established ∨ f .facility = .established ∨ f .equipment = .established ∨
       f .log = .established ∨ f .record = .established ∨ f .data = .established ∨
       extra = .established) := by
  simp [inspect, targets, scope_iff, FactStatus.and_eq_established_iff, either, and_assoc]

theorem unlisted_pending (f : InspectionObject → FactStatus) (h : ∀ i, f i = .negated) :
    inspect.expected .established .established .established f .undetermined =
      .undetermined := by
  rw [show f = fun _ => .negated from funext h]
  rfl

@[legal_model] def cooperation : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_017", "2016-05-01"⟩ 22 "1"
        "承包者应当对国务院海洋主管部门的监督检查予以协助、配合。"
     methods := [.literal]
     conclusion := "承包者面对该部门实际监督检查时，协助与配合均须履行。"
     scopeNote := "检查权限本身不能证明检查已经发生。对检查性质有争议时留待核实。" },
   fun contractor actualOceanInspection assistance cooperationGiven =>
     withinScope (contractor.and actualOceanInspection) (assistance.and cooperationGiven)⟩

theorem cooperation_iff (c i a k : FactStatus) :
    cooperation.expected c i a k = .established ↔
      c = .established ∧ i = .established ∧ a = .established ∧ k = .established := by
  simp [cooperation, scope_iff, FactStatus.and_eq_established_iff, and_assoc]

theorem power_without_inspection (a k : FactStatus) :
    inspect.expected .established .established .established
      (fun i => if i = .log then .established else .negated) .undetermined = .established ∧
    cooperation.expected .established .undetermined a k = .undetermined := by
  constructor <;> rfl

example (a k : FactStatus) :
    cooperation.expected .negated .established a k = .undetermined := by rfl

-- 防止主引与分项错挂到相邻条文。此回归只检查定位，不代替正文核对。
example :
    [materials.provision, applicants.provision, workPlan.provision, exclusive.provision,
     performance.provision, objects.provision, protection.provision, responses.provision,
     notice.provision, monitoring.provision, forms.provision, deposit.provision,
     contractDeposit.provision, custody.provision, reportItems.provision,
     targets.provision, inspect.provision, cooperation.provision].map (·.article) =
      [7, 7, 7, 9, 9, 9, 9, 11, 11, 13, 18, 18, 18, 18, 20, 21, 21, 22] := by decide

example :
    (materials.supporting ++ responses.supporting ++ reportItems.supporting).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(7, "1.1"), (7, "1.2"), (7, "1.3"), (7, "1.4"), (7, "1.5"),
       (11, "1.1"), (11, "1.2"), (11, "1.3"),
       (20, "1.1"), (20, "1.2"), (20, "1.3"), (20, "1.4")] := by decide

end CnLaw.Semantics.DeepSeabed.Activities
