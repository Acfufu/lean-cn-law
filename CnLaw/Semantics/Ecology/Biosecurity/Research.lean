import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国生物安全法》研发分级与风险应对
2024-04-26 修正施行。https://www.mee.gov.cn/ywgz/fgbz/fl/202612/t20261209_1189054.shtml
第35至39条分查单位制度、研发一般要求、中高风险特别要求和清单管理。
第41、50条另查应用跟踪与实验室事件。每次只核同一活动或事件。
各项事实缺证或证据矛盾时填未定。否定只针对所查条件，不表示免责。
-/

namespace CnLaw.Semantics.Biosecurity.Research
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的确证条件"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 单位应制定的明列工作制度，其他制度不在此有限表内。 -/
@[legal_model, legal_non_action] inductive Policy where
  | training | followUp | periodicReport
  deriving DecidableEq

@[legal_model] def policies : LegalModel (List Policy) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 35 "1"
        "制定生物安全培训、跟踪检查、定期报告等工作制度"
     methods := [.literal]
     conclusion := "等字前列举三类制度，逐项核对。"
     scopeNote := "只列明示部分，不穷尽过程管理。" },
   [.training, .followUp, .periodicReport]⟩

@[legal_model] def policyTerms : LegalModel.EnumerationMapping policies :=
  { entries := [("生物安全培训", [.training]), ("跟踪检查", [.followUp]), ("定期报告", [.periodicReport])] }

@[legal_model] def safeguards :
    LegalModel (FactStatus → FactStatus → (Policy → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 35 "1"
        "从事生物技术研究、开发与应用活动的单位应当对本单位生物技术研究、开发与应用的安全负责，采取生物安全风险防控措施，制定生物安全培训、跟踪检查、定期报告等工作制度，强化过程管理。"
     methods := [.literal]
     supporting := [⟨policies.reading.source, .relatedProvision, "明列工作制度。"⟩]
     conclusion := "对从事研发或应用的单位，风险防控措施与明列制度需要同时具备。"
     scopeNote := "只核所列措施和制度，不能证明单位已尽全部安全责任。"
     externalFacts := ["是否为本条单位、是否采取风险防控措施、各类制度是否制定。"] },
   fun unit measures has =>
     if unit = .established then measures.and (FactStatus.all (policies.expected.map has))
     else .undetermined⟩

theorem safeguards_iff (u m : FactStatus) (h : Policy → FactStatus) :
    safeguards.expected u m h = .established ↔
      u = .established ∧ m = .established ∧ h .training = .established ∧
      h .followUp = .established ∧ h .periodicReport = .established := by
  cases u <;> simp [safeguards, policies, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 法定研发风险类别。无唯一可靠分类时用 none，不增设第四级。 -/
@[legal_model, legal_non_action] inductive Risk where
  | high | medium | low
  deriving DecidableEq

@[legal_model] def classes : LegalModel (List Risk) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 36 "1"
        "将生物技术研究、开发活动分为高风险、中风险、低风险三类。"
     methods := [.literal]
     conclusion := "按危害风险程度分三类。"
     scopeNote := "不代替分类标准和名录进行专业判断。" },
   [.high, .medium, .low]⟩

@[legal_model] def classTerms : LegalModel.EnumerationMapping classes :=
  { entries := [("高风险", [.high]), ("中风险", [.medium]), ("低风险", [.low])] }

/-- 一般要求的履行不依赖是否另有特别手续。 -/
@[legal_model] def ordinary :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 37 "2"
        "从事生物技术研究、开发活动，应当进行风险类别判断，密切关注风险变化，及时采取应对措施。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_07_018", "2024-04-26"⟩ 37 "1"
        "从事生物技术研究、开发活动，应当遵守国家生物技术研究开发安全管理规范。", .relatedProvision, "安全管理规范另须遵守。"⟩]
     conclusion := "遵守规范、判断类别、密切关注风险变化、及时应对均须核实。"
     scopeNote := "限已确定的研发活动。不从及时应对推导一律停研或报告。"
     externalFacts := ["遵守规范、作出分类判断、持续关注和及时应对各自是否符合要求。"] },
   fun standards judged watch respond => standards.and (judged.and (watch.and respond))⟩

theorem ordinary_iff (s j w r : FactStatus) :
    ordinary.expected s j w r = .established ↔
      s = .established ∧ j = .established ∧ w = .established ∧ r = .established := by
  simp only [ordinary, FactStatus.and_eq_established_iff]

@[legal_model] def specialClasses : LegalModel (List Risk) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 38 "1"
        "从事高风险、中风险生物技术研究、开发活动"
     methods := [.literal]
     conclusion := "第一款同时列入高风险和中风险。"
     scopeNote := "只确定本款范围。" }, [.high, .medium]⟩

@[legal_model] def specialTerms : LegalModel.EnumerationMapping specialClasses :=
  { entries := [("高风险", [.high]), ("中风险", [.medium])] }

@[legal_model] def planningClasses : LegalModel (List Risk) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 38 "2"
        "从事高风险、中风险生物技术研究、开发活动"
     methods := [.literal]
     conclusion := "第二款对高风险和中风险均要求评估与计划。"
     scopeNote := "只确定第二款范围。" }, [.high, .medium]⟩

@[legal_model] def planningTerms : LegalModel.EnumerationMapping planningClasses :=
  { entries := [("高风险", [.high]), ("中风险", [.medium])] }

/-- 分别输出两款是否适用。 -/
@[legal_model] def scope : LegalModel (Option Risk → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 36 "1"
        "国家对生物技术研究、开发活动实行分类管理。根据对公众健康、工业农业、生态环境等造成危害的风险程度，将生物技术研究、开发活动分为高风险、中风险、低风险三类。"
     methods := [.systematic]
     supporting := [⟨specialClasses.reading.source, .relatedProvision, "主体及手续范围。"⟩,
       ⟨planningClasses.reading.source, .relatedProvision, "评估与计划范围。"⟩]
     conclusion := "将已核类别分别与两款范围比对，低风险仍在三类之内。"
     scopeNote := "只查研发活动，不推定低风险获许可。"
     externalFacts := ["按适用标准及名录核定的风险类别。"] },
   fun grade => match grade with
   | none => (.undetermined, .undetermined)
   | some g =>
     if g ∈ classes.expected then
       (.ofBool (specialClasses.expected.contains g), .ofBool (planningClasses.expected.contains g))
     else (.undetermined, .undetermined)⟩

theorem scope_iff (g : Option Risk) :
    scope.expected g = (.established, .established) ↔
      g = some .high ∨ g = some .medium := by
  cases g with
  | none => decide
  | some g => cases g <;> decide

/-- 分开核对境内依法成立的法人组织与依法完成的手续。 -/
@[legal_model] structure Entry where
  domestic : FactStatus
  lawfullyFormed : FactStatus
  legalPerson : FactStatus
  lawfulApproval : FactStatus
  lawfulFiling : FactStatus

@[legal_model] def entryCheck : LegalModel (Option Risk → Entry → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 38 "1"
        "从事高风险、中风险生物技术研究、开发活动，应当由在我国境内依法成立的法人组织进行，并依法取得批准或者进行备案。"
     methods := [.literal]
     supporting := [⟨scope.reading.source, .relatedProvision, "风险类别。"⟩]
     conclusion := "主体三个条件并列，另须依法取得批准或依法备案。"
     scopeNote := "低风险或类别未明时不评价特别要求的履行。手续是否适用于本活动须另核。"
     externalFacts := ["成立地、依法成立、法人资格、适用于本活动且已依法完成的批准或备案。"] },
   fun g e => if (scope.expected g).1 = .established then
     e.domestic.and (e.lawfullyFormed.and (e.legalPerson.and (e.lawfulApproval.or e.lawfulFiling)))
   else .undetermined⟩

theorem entry_iff (g : Option Risk) (e : Entry) :
    entryCheck.expected g e = .established ↔
      (g = some .high ∨ g = some .medium) ∧ e.domestic = .established ∧
      e.lawfullyFormed = .established ∧ e.legalPerson = .established ∧
      (e.lawfulApproval = .established ∨ e.lawfulFiling = .established) := by
  cases g with
  | none => simp [entryCheck, scope]
  | some g => cases g <;>
      simp [entryCheck, scope, classes, specialClasses, FactStatus.ofBool,
        FactStatus.and_eq_established_iff, either]

theorem filing_cannot_replace_person (a : FactStatus) :
    entryCheck.expected (some .medium) ⟨.established, .established, .negated, a, .established⟩ =
      .negated := by rfl

/-- 只核降低风险所要求的三项工作，不以计划推定风险已降低。 -/
@[legal_model] def planning :
    LegalModel (Option Risk → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 38 "2"
        "从事高风险、中风险生物技术研究、开发活动，应当进行风险评估，制定风险防控计划和生物安全事件应急预案，降低研究、开发活动实施的风险。"
     methods := [.literal]
     supporting := [⟨scope.reading.source, .relatedProvision, "按第二款独立核定范围。"⟩]
     conclusion := "风险评估、风险防控计划和事件应急预案缺一不可。"
     scopeNote := "不以第一款手续齐备替代第二款要求。"
     externalFacts := ["已评估、已制定防控计划、已制定应急预案。"] },
   fun g assessed plan emergency => if (scope.expected g).2 = .established then
     assessed.and (plan.and emergency) else .undetermined⟩

theorem planning_iff (g : Option Risk) (a p e : FactStatus) :
    planning.expected g a p e = .established ↔
      (g = some .high ∨ g = some .medium) ∧ a = .established ∧
      p = .established ∧ e = .established := by
  cases g with
  | none => simp [planning, scope]
  | some g => cases g <;>
      simp [planning, scope, classes, planningClasses, FactStatus.ofBool, FactStatus.and_eq_established_iff]

theorem unclassified (x : Entry) (a p e : FactStatus) :
    scope.expected none = (.undetermined, .undetermined) ∧
    entryCheck.expected none x = .undetermined ∧ planning.expected none a p e = .undetermined :=
  ⟨rfl, rfl, rfl⟩

theorem low_still_requires_response (x : Entry) (a p e s j w : FactStatus) :
    scope.expected (some .low) = (.negated, .negated) ∧
    entryCheck.expected (some .low) x = .undetermined ∧
    planning.expected (some .low) a p e = .undetermined ∧
    ordinary.expected s j w .negated = .negated := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  cases s <;> cases j <;> cases w <;> rfl

/-- 同一对象是否为清单内重要设备或特殊生物因子。 -/
@[legal_model, legal_non_action] inductive ObjectKind where
  | equipment | factor
  deriving DecidableEq
@[legal_model] def traceObjects : LegalModel (List ObjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 39 "1"
        "列入管控清单的重要设备和特殊生物因子"
     methods := [.literal]
     conclusion := "两类对象均须另核是否列入管控清单。"
     scopeNote := "购买或引进时的追溯要求。" }, [.equipment, .factor]⟩

@[legal_model] def traceObjectTerms : LegalModel.EnumerationMapping traceObjects :=
  { entries := [("重要设备", [.equipment]), ("特殊生物因子", [.factor])] }

@[legal_model] def banObjects : LegalModel (List ObjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 39 "2"
        "列入管控清单的重要设备和特殊生物因子"
     methods := [.literal]
     conclusion := "两类对象均须另核是否列入管控清单。"
     scopeNote := "个人购买或持有禁令。" }, [.equipment, .factor]⟩

@[legal_model] def banObjectTerms : LegalModel.EnumerationMapping banObjects :=
  { entries := [("重要设备", [.equipment]), ("特殊生物因子", [.factor])] }

/-- 首项为追溯手续的行为与对象条件，次项为个人禁令命中情况。 -/
@[legal_model] def listedActs :
    LegalModel (ObjectKind → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 39 "1"
        "国家对涉及生物安全的重要设备和特殊生物因子实行追溯管理。购买或者引进列入管控清单的重要设备和特殊生物因子，应当进行登记，确保可追溯，并报国务院有关部门备案。"
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_07_018", "2024-04-26"⟩ 39 "2"
        "个人不得购买或者持有列入管控清单的重要设备和特殊生物因子。", .relatedProvision, "个人禁令另查持有。"⟩]
     conclusion := "购买同时出现于两款。引进与持有分别出现，办理手续不能解除个人禁令。"
     scopeNote := "只比对两款条件，不裁断禁止购买后的补办问题。"
     externalFacts := ["已确认的对象种类、列入清单、个人身份、购买、引进、持有。"] },
   fun k listed personal buy bring hold =>
     (if k ∈ traceObjects.expected then listed.and (buy.or bring) else .undetermined,
      if k ∈ banObjects.expected then personal.and (listed.and (buy.or hold)) else .undetermined)⟩

theorem listed_iff (k : ObjectKind) (l p b i h : FactStatus) :
    ((listedActs.expected k l p b i h).1 = .established ↔
      l = .established ∧ (b = .established ∨ i = .established)) ∧
    ((listedActs.expected k l p b i h).2 = .established ↔
      p = .established ∧ l = .established ∧ (b = .established ∨ h = .established)) := by
  cases k <;> simp [listedActs, traceObjects, banObjects, FactStatus.and_eq_established_iff, either]

theorem personal_purchase (k : ObjectKind) (i h : FactStatus) :
    listedActs.expected k .established .established .established i h =
      (.established, .established) := by cases k <;> rfl

@[legal_model] def traceSteps :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := listedActs.reading.source
     methods := [.literal]
     conclusion := "登记、确保可追溯、报国务院有关部门备案三项并查。"
     scopeNote := "仅核手续本身，不认定购买合法或已取得研发批准。"
     externalFacts := ["登记、可追溯、向指定部门备案。"] },
   fun register trace file => register.and (trace.and file)⟩

theorem trace_iff (r t f : FactStatus) :
    traceSteps.expected r t f = .established ↔
      r = .established ∧ t = .established ∧ f = .established := by
  simp only [traceSteps, FactStatus.and_eq_established_iff]

/-- 输出发现风险后应对义务的触发与履行情况。 -/
@[legal_model] def application :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 41 "1"
        "国务院有关部门依法对生物技术应用活动进行跟踪评估，发现存在生物安全风险的，应当及时采取有效补救和管控措施。"
     methods := [.literal]
     conclusion := "国务院有关部门发现应用风险后，应及时采取有效补救和管控措施。"
     scopeNote := "只查应用活动的跟踪评估场景。主体不符或未明不作归责。"
     externalFacts := ["是否为国务院有关部门、发现风险、及时性、补救有效、管控有效。"] },
   fun competent found timely remedy control =>
     if competent = .established then
       (found, if found = .established then timely.and (remedy.and control) else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem application_iff (c f t r m : FactStatus) :
    (application.expected c f t r m).2 = .established ↔
      c = .established ∧ f = .established ∧ t = .established ∧
      r = .established ∧ m = .established := by
  cases c <;> cases f <;> simp [application, FactStatus.and_eq_established_iff]

theorem wrong_authority (f t r m : FactStatus) :
    application.expected .negated f t r m = (.undetermined, .undetermined) := rfl

/-- 前四类限高致病性病原微生物，其他风险由外部核定。 -/
@[legal_model, legal_non_action] inductive Incident where
  | leak | loss | theft | robbery | other
  deriving DecidableEq

@[legal_model] def incidents : LegalModel (List Incident) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 50 "1"
        "发生高致病性病原微生物泄漏、丢失和被盗、被抢或者其他生物安全风险的"
     methods := [.literal]
     conclusion := "列举各风险事件，其他风险单独保留。"
     scopeNote := "仅限病原微生物实验室设立单位的风险处置。" },
   [.leak, .loss, .theft, .robbery, .other]⟩

@[legal_model] def incidentTerms : LegalModel.EnumerationMapping incidents :=
  { entries := [("泄漏", [.leak]), ("丢失", [.loss]), ("被盗", [.theft]),
    ("被抢", [.robbery]), ("其他生物安全风险", [.other])] }

/-- 先查事件，再分别查设立单位是否尚欠及时控制、尚欠报告。 -/
@[legal_model] def incidentCheck :
    LegalModel (FactStatus → (Incident → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_018", "2024-04-26"⟩ 50 "1"
        "病原微生物实验室的设立单位应当制定生物安全事件应急预案，定期组织开展人员培训和应急演练。发生高致病性病原微生物泄漏、丢失和被盗、被抢或者其他生物安全风险的，应当按照应急预案的规定及时采取控制措施，并按照国家规定报告。"
     methods := [.literal]
     supporting := [⟨incidents.reading.source, .relatedProvision, "包括其他生物安全风险。"⟩]
     conclusion := "发生任一风险即须依预案及时控制，并按国家规定报告。两项独立核对。"
     scopeNote := "首项只查事件，后两项限设立单位。常态准备及具体报告期限另查。"
     externalFacts := ["设立单位身份、各风险事实、是否依预案及时控制、是否按国家规定报告。"] },
   fun founder occurred controlled reported =>
     let risk := (incidents.expected.map occurred).foldr FactStatus.or .negated
     if founder = .established then (risk, risk.and controlled.not, risk.and reported.not)
     else (risk, .undetermined, .undetermined)⟩

theorem incident_iff (u : FactStatus) (o : Incident → FactStatus) (c r : FactStatus) :
    (incidentCheck.expected u o c r).1 = .established ↔
      o .leak = .established ∨ o .loss = .established ∨ o .theft = .established ∨
      o .robbery = .established ∨ o .other = .established := by
  cases u <;> simp [incidentCheck, incidents, either]

theorem other_risk (o : Incident → FactStatus) (h : o .other = .established) :
    incidentCheck.expected .established o .established .negated =
      (.established, .negated, .established) := by
  have hr := (incident_iff .established o .established .negated).2 (by simp [h])
  simp only [incidentCheck, ite_true] at hr ⊢
  rw [hr]
  rfl

theorem missing_control (o : Incident → FactStatus) (h : o .loss = .established) :
    incidentCheck.expected .established o .negated .undetermined =
      (.established, .established, .undetermined) := by
  have hr := (incident_iff .established o .negated .undetermined).2 (by simp [h])
  simp only [incidentCheck, ite_true] at hr ⊢
  rw [hr]
  rfl

/-- 主管部门的触发结果保留发现事实的三值，不受应对情况影响。 -/
theorem application_trigger_status (competent found timely remedy control : FactStatus) :
    (application.expected competent found timely remedy control).1 =
      if competent = .established then found else .undetermined := by
  cases competent <;> rfl

-- 若触发恒为否，已发现风险但未补救时首项就会出错。
example : application.expected .established .established .established .negated .established =
    (.established, .negated) := rfl

/-- 风险已证且未履行才肯定欠履行。排除风险或已履行则否定，其余待核。 -/
@[legal_auxiliary "三值风险与履行事实的否定合取真值表"]
private theorem outstanding_status (risk performed : FactStatus) :
    risk.and performed.not =
      if risk = .established ∧ performed = .negated then .established
      else if risk = .negated ∨ performed = .established then .negated
      else .undetermined := by
  cases risk <;> cases performed <;> decide

/-- 设立单位是否欠控制只取决于五类事件和控制事实。 -/
theorem incident_control_status (o : Incident → FactStatus) (controlled reported : FactStatus) :
    let risk := ([Incident.leak, .loss, .theft, .robbery, .other].map o).foldr FactStatus.or .negated
    (incidentCheck.expected .established o controlled reported).2.1 =
      if risk = .established ∧ controlled = .negated then .established
      else if risk = .negated ∨ controlled = .established then .negated
      else .undetermined := by
  intro risk
  exact outstanding_status risk controlled

/-- 设立单位是否欠报告只取决于五类事件和报告事实。 -/
theorem incident_report_status (o : Incident → FactStatus) (controlled reported : FactStatus) :
    let risk := ([Incident.leak, .loss, .theft, .robbery, .other].map o).foldr FactStatus.or .negated
    (incidentCheck.expected .established o controlled reported).2.2 =
      if risk = .established ∧ reported = .negated then .established
      else if risk = .negated ∨ reported = .established then .negated
      else .undetermined := by
  intro risk
  exact outstanding_status risk reported

/-- 非设立单位或身份未明时仍查事件，两项欠履行均待核。 -/
theorem incident_outside_founder (u : FactStatus) (h : u ≠ .established)
    (o : Incident → FactStatus) (c r : FactStatus) :
    incidentCheck.expected u o c r =
      ((incidents.expected.map o).foldr FactStatus.or .negated, .undetermined, .undetermined) := by
  simp only [incidentCheck, ite_eq_right h]

-- 仅被盗且已控制。若以控制代替报告，末项会把漏报或待核都误判为否。
example : incidentCheck.expected .established
    (fun i => if i = .theft then .established else .negated) .established .negated =
    (.established, .negated, .established) := rfl

example : incidentCheck.expected .established
    (fun i => if i = .theft then .established else .negated) .established .undetermined =
    (.established, .negated, .undetermined) := rfl

example : entryCheck.expected (some .medium)
    ⟨.established, .established, .established, .negated, .established⟩ = .established := rfl

example : listedActs.expected .factor .established .established .negated .negated .established =
    (.negated, .established) := rfl

-- 按法条顺序核对每个模型的主引和全部辅助引文，防止判定值不变时误移条款。
example :
    [policies.reading, safeguards.reading, classes.reading, scope.reading,
     ordinary.reading, specialClasses.reading, entryCheck.reading,
     planningClasses.reading, planning.reading, traceObjects.reading,
     listedActs.reading, traceSteps.reading, banObjects.reading,
     application.reading, incidents.reading, incidentCheck.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((35, "1"), []), ((35, "1"), [(35, "1")]),
     ((36, "1"), []), ((36, "1"), [(38, "1"), (38, "2")]),
     ((37, "2"), [(37, "1")]),
     ((38, "1"), []), ((38, "1"), [(36, "1")]),
     ((38, "2"), []), ((38, "2"), [(36, "1")]),
     ((39, "1"), []), ((39, "1"), [(39, "2")]), ((39, "1"), []), ((39, "2"), []),
     ((41, "1"), []), ((50, "1"), []), ((50, "1"), [(50, "1")])] := rfl

end CnLaw.Semantics.Biosecurity.Research
