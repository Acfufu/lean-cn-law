import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国原子能法》项目报批、物项管理与核事故响应
2025-09-12 通过，2026-01-15 施行。国家原子能机构公布的正文
https://www.caea.gov.cn/n6760338/n6760342/c10704020/content.html

第21、25、36、37、43、45、46、48条。先核项目权限，再核单位义务、
废旧源去向与退役、核材料许可，最后区分应急准备、事故响应与出口限制。
每次核同一对象、主体与事件。事实相互冲突时相应输入填未决。
仅判断所列条件，不直接推定违法、处罚或其他法上的许可效力。
-/

namespace CnLaw.Semantics.Ecology.AtomicEnergy.LicensingAndResponse
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans CnLaw.Semantics.Shared.ActionVocabulary

/-- 仅在适用范围已经确认时核验履行。范围外不评价个案。 -/
@[legal_auxiliary "通用三值证据门控，不设置具体主体或行为条件"]
def assess (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 核燃料循环设施建设项目按重大与否区分最终审批或核准机关。 -/
@[legal_model, legal_non_action] inductive DecisionMaker where
  | department | council
  deriving DecidableEq

@[legal_model] def authorities : LegalModel (List DecisionMaker) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 21 "1"
        "核燃料循环设施建设项目由国务院核工业主管部门依法审批或者核准，重大项目报国务院审批或者核准。"
     methods := [.literal]
     conclusion := "核燃料循环设施建设项目按重大与否区分最终审批或核准机关。"
     scopeNote := "不推定前置审查或实际批准。" },
   [.department, .council]⟩

@[legal_model] def authoritiesTerms : LegalModel.EnumerationMapping authorities :=
  { entries := [("国务院核工业主管部门", [.department]),
                ("国务院", [.council])] }

@[legal_model, legal_organization_use] def authorityRefs : OrganizationReferences authoritiesTerms :=
  ⟨fun | .council => some (.organization stateCouncilOrgId)
       | .department => none⟩

/-- 对候选机关核验最终权限。 -/
@[legal_model] def competent : LegalModel (FactStatus → DecisionMaker → FactStatus) :=
  ⟨{ authorities.reading with
     conclusion := "重大项目须报国务院，部门本身的决定不能替代。"
     externalFacts := ["项目是否重大，候选机关身份。"] },
   fun major who => match who with
     | .department => major.not
     | .council => major⟩

theorem project_split (m : FactStatus) :
    (competent.expected m .department = .established ↔ m = .negated) ∧
    (competent.expected m .council = .established ↔ m = .established) ∧
    (m = .undetermined → ∀ a, competent.expected m a = .undetermined) := by
  cases m <;> simp [competent, FactStatus.not]
  intro a
  cases a <;> rfl

/-- 尽可能减量、分类管理与安全处理处置均须核实。 -/
@[legal_model, legal_non_action] inductive WasteDuty where
  | minimize | classify | safeHandling
  deriving DecidableEq

@[legal_model] def wasteDuties : LegalModel (List WasteDuty) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 25 "1"
        "从事原子能研究、开发和利用活动的单位，应当尽可能减少放射性废物的产生量，严格按照有关法律、行政法规和标准的要求，对放射性废物实行分类管理和安全处理处置。"
     methods := [.literal]
     conclusion := "尽可能减量、分类管理与安全处理处置均须核实。"
     scopeNote := "尽可能减量按履行努力义务核定，不能等同于零产生。" },
   [.minimize, .classify, .safeHandling]⟩

@[legal_model] def wasteDutiesTerms : LegalModel.EnumerationMapping wasteDuties :=
  { entries := [("尽可能减少放射性废物的产生量", [.minimize]),
                ("分类管理", [.classify]),
                ("安全处理处置", [.safeHandling])] }

@[legal_model] def wasteCheck : LegalModel (FactStatus → (WasteDuty → FactStatus) → FactStatus) :=
  ⟨{ wasteDuties.reading with
     conclusion := "适用单位的三项义务同时满足才通过。"
     externalFacts := ["是否为从事原子能研究、开发或利用活动的单位，各项按适用规范核定的履行情况。"] },
   fun scope met => assess scope (FactStatus.all (wasteDuties.expected.map met))⟩

theorem waste_iff (u : FactStatus) (f : WasteDuty → FactStatus) :
    wasteCheck.expected u f = .established ↔
      u = .established ∧ f .minimize = .established ∧ f .classify = .established ∧
      f .safeHandling = .established := by
  cases u <;> simp [wasteCheck, assess, wasteDuties, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 核技术应用中按六个环节分别核查管理要求。 -/
@[legal_model, legal_non_action] inductive Stage where
  | production | transport | sale | use | storage | disposal
  deriving DecidableEq

@[legal_model] def stages : LegalModel (List Stage) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 36 "1"
        "严格执行放射性同位素和射线装置在生产、运输、销售、使用、贮存、处置各环节的管理规定。"
     methods := [.literal]
     conclusion := "核技术应用中按六个环节分别核查管理要求。"
     scopeNote := "环节是核查维度，不要求同一单位从事全部环节。" },
   [.production, .transport, .sale, .use, .storage, .disposal]⟩

@[legal_model] def stagesTerms : LegalModel.EnumerationMapping stages :=
  { entries := [("生产", [.production]),
                ("运输", [.transport]),
                ("销售", [.sale]),
                ("使用", [.use]),
                ("贮存", [.storage]),
                ("处置", [.disposal])] }

/-- 分别核对放射性同位素和射线装置。 -/
@[legal_model, legal_non_action] inductive Equipment where
  | isotope | device
  deriving DecidableEq

@[legal_model] def equipment : LegalModel (List Equipment) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 36 "1"
        "严格执行放射性同位素和射线装置在生产、运输、销售、使用、贮存、处置各环节的管理规定。"
     methods := [.literal]
     conclusion := "分别核对放射性同位素和射线装置。"
     scopeNote := "不把一类对象上的资质延及另一类。" },
   [.isotope, .device]⟩

@[legal_model] def equipmentTerms : LegalModel.EnumerationMapping equipment :=
  { entries := [("放射性同位素", [.isotope]),
                ("射线装置", [.device])] }

/-- 对象与环节共同定位一项管理记录。 -/
@[legal_model] def technology :
    LegalModel (FactStatus → FactStatus → Equipment → Stage →
      (Equipment → Stage → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 36 "1"
        "从事核技术应用生产经营活动的单位，应当依法取得相应的资质，严格执行放射性同位素和射线装置在生产、运输、销售、使用、贮存、处置各环节的管理规定。"
     methods := [.literal]
     scopeNote := "核对一个实际环节，不推定其他环节已经合规。"
     conclusion := "从业单位的相应资质与本次活动的管理要求必须同时满足。"
     externalFacts := ["核技术应用生产经营单位身份，相应资质要求的满足情况，实际对象和环节及管理记录。",
         "如豁免范围或效力不明，对受影响的要件填未决。"] },
   fun unit qualified item stage met => assess unit (qualified.and (met item stage))⟩

theorem technology_iff (u q : FactStatus) (i : Equipment) (s : Stage)
    (f : Equipment → Stage → FactStatus) :
    technology.expected u q i s f = .established ↔
      u = .established ∧ q = .established ∧ f i s = .established := by
  cases u <;> simp [technology, assess, FactStatus.and_eq_established_iff]

/-- 交回生产单位、返回原出口方、送交相应资质单位贮存或处置是三种去向。 -/
@[legal_model, legal_non_action] inductive Recipient where
  | producer | exporter | service
  deriving DecidableEq

@[legal_model] def recipients : LegalModel (List Recipient) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 37 "1"
        "放射源使用单位应当按照国家规定将废旧放射源交回生产单位、返回原出口方或者送交取得相应资质的单位贮存、处置。"
     methods := [.literal]
     conclusion := "交回生产单位、返回原出口方、送交相应资质单位贮存或处置是三种去向。"
     scopeNote := "按实际交付途径核对，不排除同一机构具有多重身份。" },
   [.producer, .exporter, .service]⟩

@[legal_model] def recipientsTerms : LegalModel.EnumerationMapping recipients :=
  { entries := [("生产单位", [.producer]),
                ("原出口方", [.exporter]),
                ("取得相应资质的单位", [.service])] }

/-- 已按国家规定完成对应交付动作的事实与第三条路径的资质证据分开。 -/
@[legal_model] def recovery :
    LegalModel (FactStatus → Recipient → FactStatus → FactStatus → FactStatus) :=
  ⟨{ recipients.reading with
     conclusion := "仅第三种路径另核接收单位贮存或处置的相应资质。"
     scopeNote := "限废旧放射源。其他路径的管理要求仍须依国家规定核定。"
     externalFacts := ["放射源使用单位身份，交付路径与履行事实，第三种接收者的相应资质。"] },
   fun user route delivered qualified => assess user (match route with
     | .service => delivered.and qualified
     | _ => delivered)⟩

theorem recovery_iff (u d q : FactStatus) (r : Recipient) :
    recovery.expected u r d q = .established ↔
      u = .established ∧ d = .established ∧ (r = .service → q = .established) := by
  cases u <;> cases r <;> simp [recovery, assess, FactStatus.and_eq_established_iff]

theorem return_paths (q : FactStatus) :
    recovery.expected .established .producer .established q = .established ∧
    recovery.expected .established .exporter .established q = .established ∧
    recovery.expected .established .service .established q = q := by
  cases q <;> decide

/-- 退役对象分为两类场所与射线装置。 -/
@[legal_model, legal_non_action] inductive RetirementObject where
  | useSite | productionSite | device
  deriving DecidableEq

@[legal_model] def retirements : LegalModel (List RetirementObject) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 37 "2"
        "核技术应用生产经营单位使用放射源的场所和生产放射性同位素的场所，以及终结运行后产生放射性污染的射线装置，应当依法实施退役。"
     methods := [.literal]
     conclusion := "退役对象分为两类场所与射线装置。"
     scopeNote := "场所限本款指定用途，装置另核终结运行后的污染。" },
   [.useSite, .productionSite, .device]⟩

@[legal_model] def retirementsTerms : LegalModel.EnumerationMapping retirements :=
  { entries := [("使用放射源的场所", [.useSite]),
                ("生产放射性同位素的场所", [.productionSite]),
                ("射线装置", [.device])] }

@[legal_model] def retirement :
    LegalModel (FactStatus → RetirementObject → FactStatus → FactStatus → FactStatus) :=
  ⟨{ retirements.reading with
     conclusion := "终结运行后产生放射性污染的限定仅修饰射线装置。"
     externalFacts := ["核技术应用生产经营单位身份，对象类别，是否终结运行，终结后是否产生放射性污染。"] },
   fun unit obj ended pollutionAfter => assess unit (match obj with
     | .device => if ended = .negated ∧ pollutionAfter = .established then
         .undetermined else ended.and pollutionAfter
     | _ => .established)⟩

theorem retirement_iff (u e p : FactStatus) (obj : RetirementObject) :
    retirement.expected u obj e p = .established ↔ u = .established ∧
      (obj = .device → e = .established ∧ p = .established) := by
  cases u <;> cases obj <;> cases e <;> cases p <;> decide

theorem conflicting_sequence (u : FactStatus) :
    retirement.expected u .device .negated .established = .undetermined := by
  cases u <;> decide

/-- 列举六种独立的核材料活动，任一项即可进入许可核查。 -/
@[legal_model, legal_action] inductive MaterialActivity where
  | hold | use | produce | store | transport | dispose
  deriving DecidableEq

@[legal_model] def materialActivities : LegalModel (List MaterialActivity) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 43 "2"
        "持有、使用、生产、储存、运输和处置核材料的单位，应当依法取得核材料许可证。"
     methods := [.literal]
     conclusion := "列举六种独立的核材料活动，任一项即可进入许可核查。"
     scopeNote := "核材料依第61条认定，不能把核燃料经营批准直接视作许可证。" },
   [.hold, .use, .produce, .store, .transport, .dispose]⟩

@[legal_model] def materialActivitiesTerms : LegalModel.EnumerationMapping materialActivities :=
  { entries := [("持有", [.hold]),
                ("使用", [.use]),
                ("生产", [.produce]),
                ("储存", [.store]),
                ("运输", [.transport]),
                ("处置", [.dispose])] }

@[legal_model] def materialActivitiesActions : LegalModel (MaterialActivity → List Action) :=
  ⟨{ materialActivities.reading with
     conclusion := "保留具体行为分类，仅将行为成分投影到共享词汇。"
     scopeNote := "抽象动作不单独决定许可、义务或权限。" },
   fun | .transport => [.convey]
       | .store | .hold => [.manage]
       | .produce | .use | .dispose => [.conduct]⟩

/-- 六项分别取证。没有已证实的活动时，任一项待查就不能认定全部未发生。 -/
@[legal_model] def active : LegalModel ((MaterialActivity → FactStatus) → FactStatus) :=
  ⟨{ materialActivities.reading with
     conclusion := "至少一项成立即在列举内，只有全部否定才排除。"
     externalFacts := ["同一主体就同一材料从事各项活动的事实。"] },
   fun f => (FactStatus.all (materialActivities.expected.map fun a => (f a).not)).not⟩

theorem activities_absent (f : MaterialActivity → FactStatus) :
    active.expected f = .negated ↔ ∀ a, f a = .negated := by
  have neg (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  have pos (x : FactStatus) : x.not = .negated ↔ x = .established := by cases x <;> decide
  simp only [active, pos, FactStatus.all_eq_established_iff, List.mem_map]
  constructor
  · intro h a
    exact (neg _).mp (h _ ⟨a, by cases a <;> simp [materialActivities], rfl⟩)
  · rintro h _ ⟨a, _, rfl⟩
    exact (neg _).mpr (h a)

/-- 第一项是条文列举范围，第二项是该单位个案是否须办证。
免办输入须已有适用依据，未查明时不替个案决定规范衔接。 -/
@[legal_model] def materialPermit :
    LegalModel (FactStatus → FactStatus → (MaterialActivity → FactStatus) → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ materialActivities.reading with
     conclusion := "逐项核查单位从事的核材料活动，依法取得中的免办效力另核。"
     scopeNote := "范围外不评价办证。免办不能推出免登记。"
     externalFacts := ["单位身份、核材料属性、实际活动、依法可免办是否在本案生效。"] },
   fun unit material activities exempt =>
     let scope := unit.and (material.and (active.expected activities))
     (scope, assess scope exempt.not)⟩

theorem permit_scope (u m x : FactStatus) (f : MaterialActivity → FactStatus) :
    (materialPermit.expected u m f x).1 = .established ↔
      u = .established ∧ m = .established ∧ ∃ a, f a = .established := by
  have neg (v : FactStatus) : v.not = .negated ↔ v = .established := by cases v <;> decide
  have pos (v : FactStatus) : v.not = .established ↔ v = .negated := by cases v <;> decide
  have fail (xs : List FactStatus) : FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    induction xs with
    | nil => simp [FactStatus.all]
    | cons y ys ih =>
      rw [FactStatus.all, List.mem_cons, ← ih]
      cases y <;> cases FactStatus.all ys <;> decide
  simp only [materialPermit, FactStatus.and_eq_established_iff, active, pos, fail, List.mem_map, neg]
  have listed (a : MaterialActivity) : a ∈ materialActivities.expected := by cases a <;> decide
  simp [listed]

theorem permit_review (u m x : FactStatus) (f : MaterialActivity → FactStatus) :
    (materialPermit.expected u m f x).2 = .undetermined ↔
      (materialPermit.expected u m f x).1 ≠ .established ∨ x = .undetermined := by
  change assess (materialPermit.expected u m f x).1 x.not = _ ↔ _
  cases (materialPermit.expected u m f x).1 <;> cases x <;> decide

theorem permit_exception (a : MaterialActivity) :
    let only := fun b => FactStatus.ofBool (decide (b = a))
    materialPermit.expected .established .established only .negated = (.established, .established) ∧
    materialPermit.expected .established .established only .established = (.established, .negated) := by
  cases a <;> decide

/-- 预案和演练要求分别适用于三类主体。 -/
@[legal_model, legal_non_action] inductive Planner where
  | department | local | operator
  deriving DecidableEq

@[legal_model] def planners : LegalModel (List Planner) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 45 "3"
        "国务院有关部门、有关地方人民政府、核设施营运单位应当依法制定核事故应急预案，开展应急演练，做好核事故应急相关工作。"
     methods := [.literal]
     conclusion := "预案和演练要求分别适用于三类主体。"
     scopeNote := "有关部门不是国务院本身，有关地方政府的具体范围另核。" },
   [.department, .local, .operator]⟩

@[legal_model] def plannersTerms : LegalModel.EnumerationMapping planners :=
  { entries := [("国务院有关部门", [.department]),
                ("有关地方人民政府", [.local]),
                ("核设施营运单位", [.operator])] }

@[legal_model, legal_organization_use] def plannerRefs : OrganizationReferences plannersTerms :=
  ⟨fun | .local => some (.organizationType localGovernmentType)
       | _ => none⟩

@[legal_model] def readiness :
    LegalModel (Planner → (Planner → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ planners.reading with
     conclusion := "依法制定核事故应急预案和开展应急演练均须完成。"
     scopeNote := "只核两项明示工作，不据此判断其他应急工作或启动权限。"
     externalFacts := ["候选主体在所查类别的适用性、预案制定和演练情况。"] },
   fun role applies plan drill => assess (applies role) (plan.and drill)⟩

theorem readiness_iff (r : Planner) (f : Planner → FactStatus) (p d : FactStatus) :
    readiness.expected r f p d = .established ↔
      f r = .established ∧ p = .established ∧ d = .established := by
  cases h : f r <;> simp [readiness, h, assess, FactStatus.and_eq_established_iff]

/-- 事故时分别核对有关单位与有关个人。 -/
@[legal_model, legal_non_action] inductive Responder where
  | entity | person
  deriving DecidableEq

@[legal_model] def responders : LegalModel (List Responder) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 46 "1"
        "发生核事故时，有关单位和个人必须立即采取应急措施，"
     methods := [.literal]
     conclusion := "事故时分别核对有关单位与有关个人。"
     scopeNote := "有关性须按事故具体核定。" },
   [.entity, .person]⟩

@[legal_model] def respondersTerms : LegalModel.EnumerationMapping responders :=
  { entries := [("单位", [.entity]),
                ("个人", [.person])] }

/-- 三种禁止的报告情形分别检查。 -/
@[legal_model, legal_non_action] inductive ReportFault where
  | late | concealed | falseReport
  deriving DecidableEq

@[legal_model] def faults : LegalModel (List ReportFault) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 46 "1"
        "禁止缓报、瞒报、谎报核事故。"
     methods := [.literal]
     conclusion := "三种禁止的报告情形分别检查。"
     scopeNote := "未发现三种情形仍须核实报告手续和立即措施。" },
   [.late, .concealed, .falseReport]⟩

@[legal_model] def faultsTerms : LegalModel.EnumerationMapping faults :=
  { entries := [("缓报", [.late]),
                ("瞒报", [.concealed]),
                ("谎报", [.falseReport])] }

/-- 分别输出事故下的义务触发条件、履行核验。报告手续只记其他要求，避免与三种禁止情形重复。 -/
@[legal_model] def response :
    LegalModel (FactStatus → Responder → (Responder → FactStatus) → FactStatus → FactStatus →
      (ReportFault → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 46 "1"
        "发生核事故时，有关单位和个人必须立即采取应急措施，并按照有关法律、行政法规的规定报告，禁止缓报、瞒报、谎报核事故。"
     methods := [.literal]
     conclusion := "核事故发生时有关单位和个人即负义务。立即措施、依规报告与三项禁止须同时核验。"
     scopeNote := "不以正式宣布应急状态或已完成演练为启动前提。"
     externalFacts := ["核事故发生、有关单位或个人身份、立即采取措施、报告的其他法定要求、各项禁止行为是否发生。"] },
   fun accident actor concerned immediate procedure fault =>
     let trigger := accident.and (concerned actor)
     let clean := FactStatus.all (faults.expected.map fun f => (fault f).not)
     (trigger, assess trigger (immediate.and (procedure.and clean)))⟩

theorem accident_trigger (a i p : FactStatus) (r : Responder) (c : Responder → FactStatus)
    (f : ReportFault → FactStatus) :
    (response.expected a r c i p f).1 = .established ↔
      a = .established ∧ c r = .established := FactStatus.and_eq_established_iff _ _

theorem response_iff (a i p : FactStatus) (r : Responder) (c : Responder → FactStatus)
    (f : ReportFault → FactStatus) :
    (response.expected a r c i p f).2 = .established ↔
      (a = .established ∧ c r = .established) ∧ i = .established ∧ p = .established ∧
      ∀ k, f k = .negated := by
  have neg (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  have all : (∀ k, f k = .negated) ↔ f .late = .negated ∧ f .concealed = .negated ∧
      f .falseReport = .negated := by
    exact ⟨fun h => ⟨h _, h _, h _⟩, fun ⟨l, h, b⟩ k => by cases k <;> assumption⟩
  rw [all]
  simp only [response, assess, faults, List.map_cons, List.map_nil, FactStatus.all,
    FactStatus.and_eq_established_iff]
  split <;> simp_all [FactStatus.and_eq_established_iff]

/-- 核与核两用物项出口均纳入许可制度。 -/
@[legal_model, legal_non_action] inductive ExportItem where
  | nuclear | dualUse
  deriving DecidableEq

@[legal_model] def exports : LegalModel (List ExportItem) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 48 "1"
        "国家依法对核以及核两用物项出口进行严格管制，实行许可制度。"
     methods := [.literal]
     conclusion := "核与核两用物项出口均纳入许可制度。"
     scopeNote := "仅核出口，具体物项归类及许可效力另查。" },
   [.nuclear, .dualUse]⟩

@[legal_model] def exportsTerms : LegalModel.EnumerationMapping exports :=
  { entries := [("核", [.nuclear]),
                ("核两用物项", [.dualUse])] }

@[legal_model] def restrictedItems : LegalModel (List ExportItem) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 48 "2"
        "核以及核两用物项出口，应当遵守国家有关法律、行政法规的规定，不得损害国家安全或者社会公共利益。"
     methods := [.literal]
     conclusion := "两类出口均受不得损害国家安全或社会公共利益的约束。"
     scopeNote := "不据此判断许可已取得。" },
   [.nuclear, .dualUse]⟩

@[legal_model] def restrictedItemsTerms : LegalModel.EnumerationMapping restrictedItems :=
  { entries := [("核", [.nuclear]),
                ("核两用物项", [.dualUse])] }

@[legal_model] def exportChecks :
    LegalModel (ExportItem → (ExportItem → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_025", "2026-01-15"⟩ 48 "2"
        "核以及核两用物项出口，应当遵守国家有关法律、行政法规的规定，不得损害国家安全或者社会公共利益。"
     methods := [.literal, .systematic]
     supporting := [⟨exports.reading.source, .relatedProvision, "第一款规定许可制度。"⟩]
     conclusion := "许可核验与不得损害国家安全或社会公共利益的要求独立。"
     scopeNote := "针对已确认的出口类别，不推断全面合规或具体责任。"
     externalFacts := ["相应物项的许可要求是否满足、是否分别损害国家安全和社会公共利益。"] },
   fun item licensed security publicInterest =>
     (assess (.ofBool (decide (item ∈ exports.expected))) (licensed item),
      assess (.ofBool (decide (item ∈ restrictedItems.expected))) (security.or publicInterest).not)⟩

theorem export_harm (i : ExportItem) (f : ExportItem → FactStatus) (s p : FactStatus) :
    (exportChecks.expected i f s p).1 = f i ∧
    ((exportChecks.expected i f s p).2 = .negated ↔
      s = .established ∨ p = .established) := by
  have harm : (s.or p).not = .negated ↔ s = .established ∨ p = .established := by
    cases s <;> cases p <;> decide
  cases i <;> exact ⟨rfl, harm⟩

theorem export_no_harm_iff (i : ExportItem) (f : ExportItem → FactStatus) (s p : FactStatus) :
    (exportChecks.expected i f s p).2 = .established ↔
      s = .negated ∧ p = .negated := by
  have clear : (s.or p).not = .established ↔ s = .negated ∧ p = .negated := by
    cases s <;> cases p <;> decide
  cases i <;> exact clear

theorem export_harm_undetermined_iff (i : ExportItem) (f : ExportItem → FactStatus)
    (s p : FactStatus) :
    (exportChecks.expected i f s p).2 = .undetermined ↔
      s ≠ .established ∧ p ≠ .established ∧ (s = .undetermined ∨ p = .undetermined) := by
  have pending : (s.or p).not = .undetermined ↔
      s ≠ .established ∧ p ≠ .established ∧ (s = .undetermined ∨ p = .undetermined) := by
    cases s <;> cases p <;> decide
  cases i <;> exact pending

-- 只证实运输，其他活动未知。即使缺少其余活动的证据，仍进入许可审查。
example : materialPermit.expected .established .established
    (fun | .transport => .established | _ => .undetermined) .undetermined =
      (.established, .undetermined) := by decide

example : materialPermit.expected .established .established
    (fun | .dispose => .undetermined | _ => .negated) .negated =
      (.undetermined, .undetermined) := by decide

-- 核实两类对象的不同条件。
example : retirement.expected .established .useSite .negated .negated = .established ∧
    retirement.expected .established .device .established .negated = .negated ∧
    retirement.expected .established .device .established .undetermined = .undetermined := by decide

example : readiness.expected .operator (fun _ => .established) .established .negated = .negated ∧
    response.expected .established .person (fun _ => .established) .established .established
      (fun | .late => .established | _ => .negated) = (.established, .negated) ∧
    response.expected .established .entity (fun _ => .negated) .negated .negated
      (fun _ => .negated) = (.negated, .undetermined) := by decide

example : exportChecks.expected .dualUse (fun _ => .established) .negated .established =
    (.established, .negated) := by decide

-- 若把未证实损害一律视为无损，第二项会误判为肯定。国家安全损害仍待核。
example : exportChecks.expected .dualUse (fun _ => .established) .undetermined .negated =
    (.established, .undetermined) := by decide

-- 相邻条号不能互换，尤其要区分同条的回收与退役、许可与禁止。
example :
    let position := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source.provision.article, r.source.provision.paragraph)
    [competent.reading, wasteCheck.reading, stages.reading, equipment.reading, technology.reading,
      recovery.reading, retirement.reading, materialPermit.reading, readiness.reading,
      responders.reading, faults.reading, response.reading, exports.reading,
      restrictedItems.reading, exportChecks.reading].map position =
      [(21, "1"), (25, "1"), (36, "1"), (36, "1"), (36, "1"), (37, "1"), (37, "2"),
       (43, "2"), (45, "3"), (46, "1"), (46, "1"), (46, "1"), (48, "1"), (48, "2"),
       (48, "2")] := by decide

example : authorityRefs.referent .council = some (.organization stateCouncilOrgId) ∧
    plannerRefs.referent .local = some (.organizationType localGovernmentType) := by decide

end CnLaw.Semantics.Ecology.AtomicEnergy.LicensingAndResponse
