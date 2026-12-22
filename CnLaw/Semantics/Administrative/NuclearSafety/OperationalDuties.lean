import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国核安全法》核设施营运中的安全义务
2017-09-01 通过并公布，2018-01-01 施行。
https://www.caea.gov.cn/n6760401/n6760402/c6827752/content.html

第17至20条、第35条第2、3款及第37条第2款。逐单位、逐事项核对履行，
证据冲突未排解填未定。各项独立取证，不由培训推定有证，不由报告推定监测齐备。
-/

namespace CnLaw.Semantics.NuclearSafety.OperationalDuties
open CnLaw CnLaw.Organization

@[legal_auxiliary "通用三值判断仅在适用范围已确证时输出结果"]
private def inScope (s x : FactStatus) : FactStatus :=
  if s = .established then x else .undetermined

@[legal_auxiliary "三值条件输出的肯定和否定判据"]
private theorem scopeFacts (s x : FactStatus) :
    (inScope s x = .established ↔ s = .established ∧ x = .established) ∧
    (inScope s x = .negated ↔ s = .established ∧ x = .negated) := by
  cases s <;> cases x <;> decide

@[legal_auxiliary "三值合取的否定判据"]
private theorem missing (x y : FactStatus) :
    x.and y = .negated ↔ x = .negated ∨ y = .negated := by
  cases x <;> cases y <;> decide

/-- 同一单位可以兼有多个身份。其他供给关系须另有认定依据。 -/
@[legal_model, legal_non_action] inductive QualityRole where
  | operator | equipment | works | services | otherSupply
  deriving DecidableEq

@[legal_model] def qualityRoles : LegalModel (List QualityRole) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 17 "1"
        "核设施营运单位和为其提供设备、工程以及服务等的单位"
     methods := [.literal]
     conclusion := "营运单位自身和向其供给的单位分别负担义务，等字保留其他供给关系。"
     scopeNote := "仅用于质量保证体系。" },
   [.operator, .equipment, .works, .services, .otherSupply]⟩

@[legal_model] def qualityTerms : LegalModel.EnumerationMapping qualityRoles :=
  { entries := [("核设施营运单位", [.operator]), ("设备", [.equipment]), ("工程", [.works]),
      ("服务", [.services]), ("等", [.otherSupply])] }

@[legal_model] def assurance :
    LegalModel ((QualityRole → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 17 "1"
        "核设施营运单位和为其提供设备、工程以及服务等的单位应当建立并实施质量保证体系"
     methods := [.literal]
     conclusion := "任一身份成立即核对建立和实施，两者缺一不可。"
     scopeNote := "不据此认定质量或性能达标。"
     assumptions := ["同一体系同时记录未建立和已实施时，证据冲突待核。"]
     externalFacts := ["各身份、体系建立和实际实施的证据。"] },
   fun role built used =>
     if built = .negated ∧ used = .established then .undetermined
     else inScope ((qualityRoles.expected.map role).foldr FactStatus.or .negated) (built.and used)⟩

@[legal_auxiliary "三值析取的肯定判据"]
private theorem anyYes (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

theorem nuclear17_assurance (r : QualityRole → FactStatus) (b u : FactStatus) :
    let applies := r .operator = .established ∨ r .equipment = .established ∨
      r .works = .established ∨ r .services = .established ∨ r .otherSupply = .established
    (assurance.expected r b u = .established ↔ applies ∧ b = .established ∧ u = .established) ∧
    (assurance.expected r b u = .negated ↔ applies ∧
      (u = .negated ∨ (b = .negated ∧ u ≠ .established))) := by
  cases b <;> cases u <;> simp [assurance, qualityRoles, scopeFacts, anyYes,
    FactStatus.and_eq_established_iff, missing]

theorem nuclear17_conflict (r : QualityRole → FactStatus) :
    assurance.expected r .negated .established = .undetermined := rfl

/-- 实测剂量与限值须对应同一人、期间、剂量种类，按共同精度换算为整数份。
缺少任一数值仅使比较待定。 -/
@[legal_model] def doseWithin : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 18 "1"
        "确保有关人员免受超过国家规定剂量限值的辐射照射"
     methods := [.literal]
     conclusion := "超过为严格大于，等于限值仍满足本项。"
     scopeNote := "只比较剂量，未引入具体限值。"
     externalFacts := ["可比的实际剂量与适用国家限值。"] },
   fun dose limit => match dose, limit with
    | some d, some l => if d ≤ l then .established else .negated
    | _, _ => .undetermined⟩

theorem nuclear18_comparison (d l : Nat) :
    (doseWithin.expected (some d) (some l) = .established ↔ d ≤ l) ∧
    (doseWithin.expected (some d) (some l) = .negated ↔ l < d) := by
  by_cases h : d ≤ l <;> simp [doseWithin, h] <;> omega

theorem nuclear18_edges (n : Nat) :
    doseWithin.expected (some n) (some (n+1)) = .established ∧
    doseWithin.expected (some n) (some n) = .established ∧
    doseWithin.expected (some (n+1)) (some n) = .negated := by
  simp [doseWithin]

theorem nuclear18_missing (d l : Option Nat) :
    doseWithin.expected d l = .undetermined ↔ d = none ∨ l = none := by
  cases d <;> cases l <;> simp [doseWithin] <;> split <;> simp

@[legal_model] def exposure : LegalModel (FactStatus → Option Nat → Option Nat →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 18 "1"
        "核设施营运单位应当严格控制辐射照射，确保有关人员免受超过国家规定剂量限值的辐射照射，确保辐射照射保持在合理、可行和尽可能低的水平。"
     methods := [.literal]
     conclusion := "在限值内仍须严格控制并达到合理、可行和尽可能低的水平。"
     scopeNote := "逐人核对，不从数值推断控制措施或优化水平。"
     externalFacts := ["营运单位身份、剂量及限值、严格控制、优化水平综合认定。"] },
   fun op d l control low => inScope op ((doseWithin.expected d l).and (control.and low))⟩

theorem nuclear18_control (o c a : FactStatus) (d l : Option Nat) :
    (exposure.expected o d l c a = .established ↔ o = .established ∧
      doseWithin.expected d l = .established ∧ c = .established ∧ a = .established) ∧
    (exposure.expected o d l c a = .negated ↔ o = .established ∧
      (doseWithin.expected d l = .negated ∨ c = .negated ∨ a = .negated)) := by
  simp [exposure, scopeFacts, FactStatus.and_eq_established_iff, missing]

theorem nuclear18_limit_alone (n : Nat) (a : FactStatus) :
    exposure.expected .established (some n) (some n) .established a = a := by
  simp [exposure, inScope, doseWithin, FactStatus.established_and]

/-- 前两项针对周围环境，末项针对流出物。 -/
@[legal_model, legal_non_action] inductive Indicator where
  | species | concentration | effluentTotal
  deriving DecidableEq

@[legal_model] def indicators : LegalModel (List Indicator) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 19 "1"
        "核设施周围环境中所含的放射性核素的种类、浓度以及核设施流出物中的放射性核素总量"
     methods := [.literal]
     conclusion := "按介质和指标区分三项监测对象。"
     scopeNote := "不设监测频次或阈值。" },
   [.species, .concentration, .effluentTotal]⟩

@[legal_model] def indicatorTerms : LegalModel.EnumerationMapping indicators :=
  { entries := [("种类", [.species]), ("浓度", [.concentration]),
      ("核设施流出物中的放射性核素总量", [.effluentTotal])] }

@[legal_model] def surveillance : LegalModel (FactStatus → (Indicator → FactStatus) →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 19 "1"
        "核设施营运单位应当对核设施周围环境中所含的放射性核素的种类、浓度以及核设施流出物中的放射性核素总量实施监测，并定期向国务院环境保护主管部门和所在地省、自治区、直辖市人民政府环境保护主管部门报告监测结果。"
     methods := [.literal]
     conclusion := "分别核对监测齐备和定期报告去向。中央和所在地省级两个去向均须覆盖。"
     scopeNote := "第二项仅核已取得结果的定期报送，不评价内容完整性。"
     externalFacts := ["营运单位身份、各项实际监测、是否分别定期向国务院和所在地省级环境保护主管部门报告结果。"] },
   fun op measured central localGov =>
     (inScope op (FactStatus.all (indicators.expected.map measured)), inScope op (central.and localGov))⟩

theorem nuclear19_monitoring (o c p : FactStatus) (m : Indicator → FactStatus) :
    let result := (surveillance.expected o m c p).1
    (result = .established ↔ o = .established ∧ m .species = .established ∧
      m .concentration = .established ∧ m .effluentTotal = .established) ∧
    (result = .negated ↔ o = .established ∧ (m .species = .negated ∨
      m .concentration = .negated ∨ m .effluentTotal = .negated)) := by
  simp [surveillance, indicators, scopeFacts, FactStatus.all, FactStatus.and_eq_established_iff, missing]

theorem nuclear19_reporting (o c p : FactStatus) (m : Indicator → FactStatus) :
    let result := (surveillance.expected o m c p).2
    (result = .established ↔ o = .established ∧ c = .established ∧ p = .established) ∧
    (result = .negated ↔ o = .established ∧ (c = .negated ∨ p = .negated)) := by
  simp [surveillance, scopeFacts, FactStatus.and_eq_established_iff, missing]

example : surveillance.expected .established (fun _ => .established) .established .undetermined =
    (.established, .undetermined) := rfl

/-- 每项均按国家有关规定核实，考核只查是否进行。 -/
@[legal_model] def training : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 20 "1"
        "核设施营运单位应当按照国家有关规定，制定培训计划，对从业人员进行核安全教育和技能培训并进行考核。"
     methods := [.literal]
     conclusion := "计划、核安全教育、技能培训、考核均须落实。"
     scopeNote := "就营运单位及其从业人员核对，不判断考核结果。"
     externalFacts := ["主体与从业关系、计划制定及其余三项的实际履行。"] },
   fun op plan education skills exam =>
     inScope op (plan.and (education.and (skills.and exam)))⟩

theorem nuclear20_training (o p e s x : FactStatus) :
    (training.expected o p e s x = .established ↔ o = .established ∧ p = .established ∧
      e = .established ∧ s = .established ∧ x = .established) ∧
    (training.expected o p e s x = .negated ↔ o = .established ∧
      (p = .negated ∨ e = .negated ∨ s = .negated ∨ x = .negated)) := by
  simp [training, scopeFacts, FactStatus.and_eq_established_iff, missing]

@[legal_model] def workforceCare : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 20 "2"
        "核设施营运单位应当为从业人员提供相应的劳动防护和职业健康检查，保障从业人员的安全和健康。"
     methods := [.literal]
     conclusion := "相应劳动防护和职业健康检查均须提供。"
     scopeNote := "只核提供行为，不推断健康结果。"
     externalFacts := ["营运单位与从业关系、两项提供情况。"] },
   fun op protection checks => inScope op (protection.and checks)⟩

theorem nuclear20_care (o p h : FactStatus) :
    (workforceCare.expected o p h = .established ↔ o = .established ∧
      p = .established ∧ h = .established) ∧
    (workforceCare.expected o p h = .negated ↔ o = .established ∧
      (p = .negated ∨ h = .negated)) := by
  simp [workforceCare, scopeFacts, FactStatus.and_eq_established_iff, missing]

@[legal_model] def departmentFeedback : LegalModel (FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 35 "2"
        "国务院有关部门应当建立核安全经验反馈制度，并及时处理核安全报告信息，实现信息共享。"
     methods := [.literal]
     conclusion := "有关部门有制度仍须及时处理报告信息并实现共享。"
     scopeNote := "针对已有核安全报告信息的情形，不设固定处理天数。"
     externalFacts := ["国务院有关部门身份、制度建立、及时处理、实现信息共享。"] },
   fun dept system timely shared => inScope dept (system.and (timely.and shared))⟩

theorem nuclear35_department (d s t h : FactStatus) :
    (departmentFeedback.expected d s t h = .established ↔ d = .established ∧
      s = .established ∧ t = .established ∧ h = .established) ∧
    (departmentFeedback.expected d s t h = .negated ↔ d = .established ∧
      (s = .negated ∨ t = .negated ∨ h = .negated)) := by
  simp [departmentFeedback, scopeFacts, FactStatus.and_eq_established_iff, missing]

@[legal_model] def operatorFeedback : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 35 "3"
        "核设施营运单位应当建立核安全经验反馈体系。"
     methods := [.literal]
     conclusion := "另查营运单位自身体系是否建立，不能以主管部门的制度替代。"
     scopeNote := "仅核建立情况。"
     externalFacts := ["营运单位身份及其核安全经验反馈体系建立情况。"] },
   fun op system => inScope op system⟩

theorem nuclear35_distinct_systems (o b : FactStatus) :
    departmentFeedback.expected .established .established .established .established = .established ∧
    (operatorFeedback.expected o b = .established ↔ o = .established ∧ b = .established) ∧
    (operatorFeedback.expected o b = .negated ↔ o = .established ∧ b = .negated) :=
  ⟨rfl, scopeFacts o b⟩

/-- 按聘用单位的业务身份核对，不把所有供应商都当成这里的聘用单位。 -/
@[legal_model, legal_non_action] inductive Employer where
  | operator | manufacturer | installer | tester
  deriving DecidableEq

@[legal_model] def employers : LegalModel (List Employer) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 37 "2"
        "核设施营运单位以及核安全设备制造、安装和无损检验单位"
     methods := [.literal]
     conclusion := "并列的后三类单位均以核安全设备为业务对象。"
     scopeNote := "限本款聘用义务。" },
   [.operator, .manufacturer, .installer, .tester]⟩

@[legal_model] def employerTerms : LegalModel.EnumerationMapping employers :=
  { entries := [("核设施营运单位", [.operator]), ("制造", [.manufacturer]),
      ("安装", [.installer]), ("无损检验单位", [.tester])] }

/-- 就拟核查的同一岗位与人选，先查是否要求持证聘用，再查该次聘用是否满足要求。 -/
@[legal_model] def qualifiedHire : LegalModel ((Employer → FactStatus) → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 37 "2"
        "核设施营运单位以及核安全设备制造、安装和无损检验单位应当聘用取得相应资格证书的人员从事与核设施安全专业技术有关的工作。"
     methods := [.literal]
     conclusion := "列明单位安排相关专业技术工作须聘用已取得相应资格证书的人员。"
     scopeNote := "第二项仅在要求确定适用时核对该人选，不判断其他岗位或处罚。"
     externalFacts := ["单位各项身份、工作与核设施安全专业技术的关联、实际聘用、相应资格证书。"] },
   fun role work hired certified =>
     let duty := inScope ((employers.expected.map role).foldr FactStatus.or .negated) work
     (duty, inScope duty (hired.and certified))⟩

theorem nuclear37_work_scope (r : Employer → FactStatus) (w h c : FactStatus) :
    let applies := r .operator = .established ∨ r .manufacturer = .established ∨
      r .installer = .established ∨ r .tester = .established
    let duty := (qualifiedHire.expected r w h c).1
    (duty = .established ↔ applies ∧ w = .established) ∧
    (duty = .negated ↔ applies ∧ w = .negated) := by
  simp [qualifiedHire, employers, scopeFacts, anyYes]

theorem nuclear37_hire (r : Employer → FactStatus) (w h c : FactStatus) :
    let result := qualifiedHire.expected r w h c
    (result.2 = .established ↔ result.1 = .established ∧ h = .established ∧ c = .established) ∧
    (result.2 = .negated ↔ result.1 = .established ∧ (h = .negated ∨ c = .negated)) := by
  simp only [qualifiedHire, scopeFacts, FactStatus.and_eq_established_iff, missing, and_self]

/-- 同一营运单位，即使四项培训要求齐备，相关岗位已聘人员的证书仍须另核。 -/
theorem nuclear37_training_no_substitute (r : Employer → FactStatus)
    (op : r .operator = .established) (cert : FactStatus) :
    training.expected (r .operator) .established .established .established .established = .established ∧
    qualifiedHire.expected r .established .established cert = (.established, cert) := by
  simp [training, qualifiedHire, employers, inScope, op, anyYes, FactStatus.established_and]

example : qualifiedHire.expected (fun _ => .negated) .established .negated .negated =
    (.undetermined, .undetermined) := rfl


-- 按正文顺序锁定主引和辅助依据，防止定位漂移。
example :
    [qualityRoles.reading,
     assurance.reading,
     doseWithin.reading,
     exposure.reading,
     indicators.reading,
     surveillance.reading,
     training.reading,
     workforceCare.reading,
     departmentFeedback.reading,
     operatorFeedback.reading,
     employers.reading,
     qualifiedHire.reading].map (fun r =>
      ((r.source.provision.article, r.source.provision.paragraph),
       r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((17, "1"), []),
     ((17, "1"), []),
     ((18, "1"), []),
     ((18, "1"), []),
     ((19, "1"), []),
     ((19, "1"), []),
     ((20, "1"), []),
     ((20, "2"), []),
     ((35, "2"), []),
     ((35, "3"), []),
     ((37, "2"), []),
     ((37, "2"), [])] := rfl

end CnLaw.Semantics.NuclearSafety.OperationalDuties
