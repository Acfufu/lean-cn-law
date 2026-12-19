import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国国防交通法》民用资源征用、运输优先与目标保障
2016年9月3日通过，2017年1月1日起施行。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230724_3205417.html

第7、12条核征用明示条件及动员措施转引，第35、36条核任务承担者的义务，
第41、43、44条由方案追到目标响应，第48条核生活福利待遇的参照范围。
每次输入对应同一对象和事项。相互抵触且未经核定的证据记未定。
否定只表示所查条件不齐，不判断免责、处罚或征用效力。
-/

namespace CnLaw.Semantics.Administrative.DefenseTransport.Mobilization
open CnLaw CnLaw.Organization

/-- 仅对已确认属于所查范围的对象评价。 -/
@[legal_auxiliary "通用三值证据筛选，不指定主体或法律效果"]
def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 第7条的明列对象，依次为民用运载工具、交通设施和交通物资。 -/
@[legal_model, legal_non_action] inductive Resource where
  | carrier | facility | supplies
  deriving DecidableEq, Repr

@[legal_model] def listedResources :
    LegalModel (List Resource) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 7 "1"
        "民用运载工具、交通设施、交通物资"
     methods := [.literal]
     conclusion := "逐项列出等字前的三类资源。"
     scopeNote := "其他资源须另核民用交通资源属性。"
     externalFacts := ["具体对象所属类别。"] },
   [.carrier, .facility, .supplies]⟩

@[legal_model] def resourceTerms : LegalModel.EnumerationMapping listedResources :=
  { entries := [("民用运载工具", [.carrier]), ("交通设施", [.facility]), ("交通物资", [.supplies])] }

/-- 左支为已核明列类别，右支为其余对象的民用交通资源属性（含未定）。
层级事实只对已核实为人民政府者判断，县级计入。 -/
@[legal_model] def requisition :
    LegalModel (FactStatus → FactStatus → FactStatus → (Resource ⊕ FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 7 "1"
        "县级以上人民政府根据国防需要，可以依法征用民用运载工具、交通设施、交通物资等民用交通资源"
     methods := [.literal]
     conclusion := "人民政府须达县级并有国防需要。明列以外仍可依据民用交通资源属性判断。"
     scopeNote := "只筛主体、需要与资源，不推定其他法定手续已齐或已实际征用。"
     supporting := [⟨.inEdition ⟨"cn_04_061", "2017-01-01"⟩ 7 "2"
        "民用交通资源征用的组织实施和补偿，依照有关法律、行政法规执行。", .relatedProvision, "组织实施、补偿另循有关法律和行政法规。"⟩]
     externalFacts := ["人民政府身份、县级以上层级、国防需要和资源归类。"] },
   fun government level need item =>
     withinScope government (level.and (need.and (match item with
       | .inl r => FactStatus.ofBool (listedResources.expected.contains r)
       | .inr status => status)))⟩

theorem requisition_listed_threshold (g l n : FactStatus) (r : Resource) :
    requisition.expected g l n (.inl r) = .established ↔
      g = .established ∧ l = .established ∧ n = .established := by
  cases r <;> cases g <;> cases l <;> cases n <;> decide

theorem requisition_open_resource (s : FactStatus) :
    requisition.expected .established .established .established (.inr s) = s := by
  cases s <;> rfl

/-- 第7条第1款。若确认政府身份后直接返回资源属性，乡级政府有国防需要且
对象确属其他民用交通资源时会误得肯定，本等式要求否定。 -/
theorem requisition_open_status (g l n s : FactStatus) :
    requisition.expected g l n (.inr s) =
      if g = .established then l.and (n.and s) else .undetermined := by rfl

theorem requisition_wrong_actor (l n : FactStatus) (r : Resource ⊕ FactStatus) :
    requisition.expected .negated l n r = .undetermined := rfl

@[legal_model] def mobilizationReferral :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 12 "1"
        "战时和平时特殊情况下，需要在交通领域采取行业管制、为武装力量优先提供交通保障等国防动员措施的，依照《中华人民共和国国防法》、《中华人民共和国国防动员法》等有关法律执行。"
     methods := [.literal]
     conclusion := "时局条件与交通领域的动员措施需要并存，才触发依有关法律执行的指引。"
     scopeNote := "只查第1款转引，未授予具体管制权。"
     externalFacts := ["是否处于战时或平时特殊情况、是否需要采取本款交通领域国防动员措施。"] },
   fun situation needed => situation.and needed⟩

theorem transport_referral_iff (s n : FactStatus) :
    mobilizationReferral.expected s n = .established ↔
      s = .established ∧ n = .established := FactStatus.and_eq_established_iff _ _

@[legal_model] def priorityArrangement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 35 "2"
        "承担国防运输任务的公民和组织应当优先安排国防运输任务。"
     methods := [.literal]
     conclusion := "以承担任务为条件，核对公民或组织是否尚未优先安排。"
     scopeNote := "仅查优先安排义务未履行的事实组合，不推断故意或责任。"
     externalFacts := ["公民或组织身份、承担国防运输任务、已优先安排该任务。"] },
   fun actor assigned prioritized => withinScope (actor.and assigned) prioritized.not⟩

theorem transport_priority_omission (a t p : FactStatus) :
    priorityArrangement.expected a t p = .established ↔
      a = .established ∧ t = .established ∧ p = .negated := by
  cases a <;> cases t <;> cases p <;> decide

/-- 第35条第2款。已确认公民承担任务时，若把优先安排情况未知判成
确定无遗漏，就会得到否定，本等式要求未定。 -/
theorem transport_priority_omission_status (a t p : FactStatus) :
    priorityArrangement.expected a t p =
      if a = .established ∧ t = .established then p.not else .undetermined := by
  cases a <;> cases t <;> rfl

theorem priority_assignment_unconfirmed (a t p : FactStatus) (h : t ≠ .established) :
    priorityArrangement.expected a t p = .undetermined := by
  cases t <;> cases a <;> first | rfl | contradiction

/-- 平时一般情况下，第12条第1款转引不启动，仍可查出第35条的优先安排缺失。 -/
theorem priority_without_mobilization (n : FactStatus) :
    mobilizationReferral.expected .negated n = .negated ∧
    priorityArrangement.expected .established .established .negated = .established :=
  ⟨rfl, rfl⟩

@[legal_model] def deploymentReadiness :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 36 "2"
        "承担战略投送支援任务的企业负责编组人员和装备，根据有关规定制定实施预案，进行必要的训练、演练，提高执行战略投送任务的能力。"
     methods := [.literal]
     conclusion := "人员和装备均须编组，另查实施预案及必要训练、演练。"
     scopeNote := "按任务核必要性，不将企业规模作为义务条件，不评估实际能力增幅。"
     externalFacts := ["企业承担战略投送支援任务、人员编组、装备编组、依规定制定实施预案、必要训练和必要演练要求各自满足。"] },
   fun enterprise personnel equipment plan training drill =>
     withinScope enterprise (FactStatus.all [personnel, equipment, plan, training, drill])⟩

theorem deployment_preparation_iff (a p e s t d : FactStatus) :
    deploymentReadiness.expected a p e s t d = .established ↔
      a = .established ∧ p = .established ∧ e = .established ∧
      s = .established ∧ t = .established ∧ d = .established := by
  cases a <;> simp [deploymentReadiness, withinScope, FactStatus.all,
    FactStatus.and_eq_established_iff]

theorem deployment_equipment_missing (s t d : FactStatus) :
    deploymentReadiness.expected .established .established .negated s t d = .negated := rfl

/-- 第41条方案应明确的六项内容。 -/
@[legal_model, legal_non_action] inductive PlanField where
  | target | route | principle | task | technical | organizational
  deriving DecidableEq, Repr

@[legal_model] def planFields :
    LegalModel (List PlanField) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 41 "1"
        "重点交通目标、线路以及保障原则、任务、技术措施和组织措施"
     methods := [.literal]
     conclusion := "目标、线路及保障原则、任务、技术措施、组织措施分别核查。"
     scopeNote := "只列内容，组织制定另核。"
     externalFacts := ["方案各项记载。"] },
   [.target, .route, .principle, .task, .technical, .organizational]⟩

@[legal_model] def planTerms : LegalModel.EnumerationMapping planFields :=
  { entries := [("重点交通目标", [.target]), ("线路", [.route]), ("保障原则", [.principle]),
      ("任务", [.task]), ("技术措施", [.technical]), ("组织措施", [.organizational])] }

@[legal_model] def supportPlan :
    LegalModel (FactStatus → FactStatus → FactStatus → (PlanField → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 41 "1"
        "各级国防交通主管机构组织人民政府有关部门和有关军事机关制定国防交通保障方案，明确重点交通目标、线路以及保障原则、任务、技术措施和组织措施。"
     methods := [.literal]
     conclusion := "由各级国防交通主管机构组织政府有关部门和有关军事机关制定，逐项查内容。"
     scopeNote := "不另设县级门槛，不推断审批或效力。"
     externalFacts := ["牵头机构身份、是否组织政府有关部门和有关军事机关参加制定、各项内容是否明确。"] },
   fun lead civil military clear =>
     withinScope lead (civil.and (military.and (FactStatus.all (planFields.expected.map clear))))⟩

theorem transport_plan_complete (a c m : FactStatus) (f : PlanField → FactStatus) :
    supportPlan.expected a c m f = .established ↔
      a = .established ∧ c = .established ∧ m = .established ∧
      ∀ x, f x = .established := by
  cases a <;> simp [supportPlan, withinScope, FactStatus.and_eq_established_iff,
    FactStatus.all_eq_established_iff]
  have h : ∀ x : PlanField, x ∈ planFields.expected := by intro x; cases x <;> decide
  simp [h]

@[legal_model] def targetPreparation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 43 "1"
        "国防交通保障方案确定的重点交通目标的管理单位和预定承担保障任务的单位，应当根据有关规定编制重点交通目标保障预案，并做好相关准备。"
     methods := [.literal]
     conclusion := "查方案确定的重点目标。管理单位与预定承担保障任务的单位均须依规定编预案并做好准备。"
     scopeNote := "以具体目标是否由方案确定为准，不以整份方案已查齐为前提。"
     externalFacts := ["方案确定该目标、管理单位身份、预定承担保障任务的单位身份、依规定编预案、做好相关准备。"] },
   fun designated manager assigned drafted ready =>
     withinScope (designated.and (manager.or assigned)) (drafted.and ready)⟩

theorem target_preparation_iff (s m a p r : FactStatus) :
    targetPreparation.expected s m a p r = .established ↔
      (m = .established ∨ a = .established) ∧ s = .established ∧
      p = .established ∧ r = .established := by
  cases m <;> cases a <;> cases s <;> cases p <;> cases r <;> decide

/-- 整份方案尚缺组织措施的证据，仍可单独核实目标和预定承担单位的准备。 -/
theorem transport_plan_partial_evidence :
    supportPlan.expected .established .established .established
      (fun x => if x = .organizational then .undetermined else .established) = .undetermined ∧
    targetPreparation.expected .established .negated .established .established .established =
      .established := by decide

/-- 两项依次为立即启动预案并准备、按分工迅速组织工程处置并尽快恢复交通的触发状态。 -/
@[legal_model] def targetResponse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 44 "1"
        "重点交通目标的管理单位和预定承担保障任务的单位，在重点交通目标受到破坏威胁时，应当立即启动保障预案，做好相应准备；在重点交通目标遭受破坏时，应当按照任务分工，迅速组织实施工程加固和抢修、抢建，尽快恢复交通。"
     methods := [.literal]
     conclusion := "对两类单位分查破坏威胁、实际破坏。两者可并存，后者不以此前预警为条件。"
     scopeNote := "只判断所列义务是否触发，重点目标资格独立核实，不以预案已编为条件。"
     externalFacts := ["重点目标资格、管理单位身份、预定承担保障任务的单位身份、受到破坏威胁、遭受破坏。"] },
   fun key manager assigned threat damage =>
     let scope := key.and (manager.or assigned)
     (withinScope scope threat, withinScope scope damage)⟩

theorem key_target_response_pair (k m a t d : FactStatus) :
    targetResponse.expected k m a t d =
      if k = .established ∧ (m = .established ∨ a = .established)
      then (t, d) else (.undetermined, .undetermined) := by
  cases k <;> cases m <;> cases a <;> rfl

/-- 未编预案不会消除目标受威胁和遭破坏时的响应要求。 -/
theorem unprepared_target_both_triggers (ready : FactStatus) :
    targetPreparation.expected .established .established .negated .negated ready = .negated ∧
    targetResponse.expected .established .established .negated .established .established =
      (.established, .established) := ⟨rfl, rfl⟩

theorem target_damage_without_warning (t : FactStatus) :
    targetResponse.expected .established .negated .established t .established =
      (t, .established) := rfl

@[legal_model] def otherFacility :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 44 "2"
        "与国防运输有关的其他交通工程设施遭到破坏的，其管理单位应当及时按照管理关系向上级报告，同时组织修复。"
     methods := [.literal]
     conclusion := "其他相关设施受损，管理单位应及时按管理关系向上级报告，同时组织修复。"
     scopeNote := "核对受损及履行组合，不对重点目标套用本款。"
     externalFacts := ["其他与国防运输有关的交通工程设施、管理单位、受损、及时按管理关系向上级报告、同时组织修复。"] },
   fun other manager damage report repair =>
     withinScope (other.and manager) (damage.and (report.and repair))⟩

theorem other_facility_both_steps (o m d r p : FactStatus) :
    otherFacility.expected o m d r p = .established ↔
      (o = .established ∧ m = .established) ∧ d = .established ∧
      r = .established ∧ p = .established := by
  cases o <;> cases m <;> simp [otherFacility, withinScope, FactStatus.and_eq_established_iff]

@[legal_model] def welfareReference :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2017-01-01"⟩ 48 "3"
        "参加训练、演练的国防交通专业保障队伍人员的生活福利待遇，参照民兵参加军事训练的有关规定执行。"
     methods := [.literal]
     conclusion := "专业保障队伍人员参加训练或演练，生活福利待遇参照民兵参加军事训练的有关规定。"
     scopeNote := "只查参照条件，不判定民兵身份、金额或其他任务待遇。"
     externalFacts := ["专业保障队伍人员身份、参加训练、参加演练。"] },
   fun member training drill => withinScope member (training.or drill)⟩

theorem support_welfare_participation (m t d : FactStatus) :
    welfareReference.expected m t d = .established ↔
      m = .established ∧ (t = .established ∨ d = .established) := by
  cases m <;> cases t <;> cases d <;> decide

theorem support_welfare_membership_unconfirmed (m t d : FactStatus) (h : m ≠ .established) :
    welfareReference.expected m t d = .undetermined := by
  simp [welfareReference, withinScope, h]

example : welfareReference.expected .established .negated .undetermined = .undetermined := rfl

-- 逐一固定主引和辅引位置。词项表直接依赖相应的明列模型。
example :
    [listedResources.reading,
     requisition.reading,
     mobilizationReferral.reading,
     priorityArrangement.reading,
     deploymentReadiness.reading,
     planFields.reading,
     supportPlan.reading,
     targetPreparation.reading,
     targetResponse.reading,
     otherFacility.reading,
     welfareReference.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((7, "1"), []),
     ((7, "1"), [(7, "2")]),
     ((12, "1"), []),
     ((35, "2"), []),
     ((36, "2"), []),
     ((41, "1"), []),
     ((41, "1"), []),
     ((43, "1"), []),
     ((44, "1"), []),
     ((44, "2"), []),
     ((48, "3"), [])] := rfl

end CnLaw.Semantics.Administrative.DefenseTransport.Mobilization
