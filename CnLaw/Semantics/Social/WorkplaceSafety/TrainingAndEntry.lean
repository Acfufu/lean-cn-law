import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国安全生产法》安全培训与上岗条件
第21条第1款第3项、第25条第1款第2项、第27至30条第1款选段。
按2021-09-01施行的修正内容定位，2026-11-06修改决定未改变所引文字。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

先核同一单位内各主体的履职，再核同一人拟上岗时的限制及单位采用新事物的义务。
身份不符或未明时不判断该主体的履职。证据冲突的事实输入未定。
-/

namespace CnLaw.Semantics.WorkplaceSafety.TrainingAndEntry
open CnLaw CnLaw.Organization

/-- 主要负责人组织制定计划和实施计划，分别取证。 -/
@[legal_model] def trainingPlan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 21 "1.3"
        "（三）组织制定并实施本单位安全生产教育和培训计划；"
     supporting := [⟨.inEdition ⟨"cn_06_016", "2021-09-01"⟩ 21 "1"
        "生产经营单位的主要负责人对本单位安全生产工作负有下列职责", .relatedProvision, "限定职责主体。"⟩]
     methods := [.literal]
     conclusion := "组织制定和实施均须落实，只有计划文件不足以证明实施。"
     scopeNote := "仅核主要负责人对本单位培训计划的履职。"
     externalFacts := ["主要负责人身份、组织制定和实施事实。"] },
   fun chief drafted implemented =>
     if chief = .established then drafted.and implemented else .undetermined⟩

theorem training_plan_evidence (c d i : FactStatus) :
    (trainingPlan.expected c d i = .established ↔
      c = .established ∧ d = .established ∧ i = .established) ∧
    (trainingPlan.expected c d i = .negated ↔
      c = .established ∧ (d = .negated ∨ i = .negated)) := by
  cases c <;> cases d <;> cases i <;> decide

/-- 每次核一家安全生产管理机构或一名安全生产管理人员自身的履职。 -/
@[legal_model] def trainingRecord :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 25 "1.2"
        "（二）组织或者参与本单位安全生产教育和培训，如实记录安全生产教育和培训情况；"
     supporting := [⟨.inEdition ⟨"cn_06_016", "2021-09-01"⟩ 25 "1"
        "生产经营单位的安全生产管理机构以及安全生产管理人员履行下列职责", .relatedProvision, "逐一核对履职主体。"⟩]
     methods := [.literal]
     conclusion := "组织、参与至少有一项，且须如实记录。"
     scopeNote := "不由个人履职推定单位已经建档。"
     externalFacts := ["主体身份、组织、参与、如实记录。"] },
   fun responsible organized joined recorded =>
     if responsible = .established then (organized.or joined).and recorded else .undetermined⟩

theorem training_record_evidence (s o j r : FactStatus) :
    (trainingRecord.expected s o j r = .established ↔
      s = .established ∧ (o = .established ∨ j = .established) ∧ r = .established) ∧
    (trainingRecord.expected s o j r = .negated ↔
      s = .established ∧ ((o = .negated ∧ j = .negated) ∨ r = .negated)) := by
  cases s <;> cases o <;> cases j <;> cases r <;> decide

/-- 只核个人。两种身份允许兼具，知识和能力分别与本单位业务比对。 -/
@[legal_model] def safetyCompetence :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 27 "1"
        "生产经营单位的主要负责人和安全生产管理人员必须具备与本单位所从事的生产经营活动相应的安全生产知识和管理能力。"
     methods := [.literal]
     conclusion := "任一身份成立即核两方面是否均相应。"
     scopeNote := "不判断主管部门考核或注册安全工程师配备。"
     externalFacts := ["主要负责人和安全生产管理人员身份、知识和管理能力与业务的匹配情况。"] },
   fun chief manager knowledge ability =>
     if chief.or manager = .established then knowledge.and ability else .undetermined⟩

theorem safety_competence_evidence (c m k a : FactStatus) :
    (safetyCompetence.expected c m k a = .established ↔
      (c = .established ∨ m = .established) ∧ k = .established ∧ a = .established) ∧
    (safetyCompetence.expected c m k a = .negated ↔
      (c = .established ∨ m = .established) ∧ (k = .negated ∨ a = .negated)) := by
  cases c <;> cases m <;> cases k <;> cases a <;> decide

/-- 即使同一人兼任两职，参与培训且如实记录也不能补足未实施的计划或欠缺的管理能力。 -/
theorem training_roles_distinct (draft organized knowledge : FactStatus) :
    trainingRecord.expected .established organized .established .established = .established ∧
    trainingPlan.expected .established draft .negated = .negated ∧
    safetyCompetence.expected .established .established knowledge .negated = .negated := by
  cases draft <;> cases organized <;> cases knowledge <;> decide

/-- 查询一般上岗禁令是否命中。合格指已经过本款教育和培训且合格。 -/
@[legal_model] def generalBar : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 28 "1"
        "未经安全生产教育和培训合格的从业人员，不得上岗作业。"
     methods := [.literal]
     conclusion := "已确认从业人员未经培训合格时命中禁令。"
     scopeNote := "不从缺少合格证明直接推定未合格，也不推定上岗许可。"
     externalFacts := ["从业人员身份、上岗前教育和培训合格情况。"] },
   fun worker passed => if worker = .established then passed.not else .undetermined⟩

theorem worker_training_bar (w p : FactStatus) :
    (generalBar.expected w p = .established ↔ w = .established ∧ p = .negated) ∧
    (generalBar.expected w p = .negated ↔ w = .established ∧ p = .established) := by
  cases w <;> cases p <;> decide

/-- 同一单位可能同时采用多项。每项核定是否属于本条所称的“新”及是否采用或使用。 -/
@[legal_model, legal_non_action] inductive Innovation where
  | process -- 新工艺
  | technology -- 新技术
  | material -- 新材料
  | equipment -- 新设备
  deriving DecidableEq

@[legal_model] def innovations : LegalModel (List Innovation) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 29 "1"
        "生产经营单位采用新工艺、新技术、新材料或者使用新设备"
     methods := [.literal]
     conclusion := "前三项查采用，设备查使用。"
     scopeNote := "不以购买设备代替使用。" },
   [.process, .technology, .material, .equipment]⟩

@[legal_model] def innovationTerms : LegalModel.EnumerationMapping innovations :=
  { entries := [("新工艺", [.process]), ("新技术", [.technology]),
                ("新材料", [.material]), ("新设备", [.equipment])] }

/-- 第一项为专门教育培训义务触发，第二项为已触发且未履行。 -/
@[legal_model] def innovationTraining :
    LegalModel (FactStatus → (Innovation → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 29 "1"
        "生产经营单位采用新工艺、新技术、新材料或者使用新设备，必须了解、掌握其安全技术特性，采取有效的安全防护措施，并对从业人员进行专门的安全生产教育和培训。"
     methods := [.literal]
     conclusion := "任一情形成立即须对从业人员专门教育培训，另查有无遗漏。"
     scopeNote := "只核培训，不核技术特性掌握或防护措施。"
     externalFacts := ["生产经营单位身份、各项采用或使用情况、是否已就相关变化完成专门教育培训。"] },
   fun unit uses trained =>
     if unit = .established then
       let duty := innovations.expected.foldr (fun i acc => (uses i).or acc) .negated
       (duty, duty.and trained.not)
     else (.undetermined, .undetermined)⟩

theorem innovation_training_trigger (u : FactStatus) (f : Innovation → FactStatus) (t : FactStatus) :
    ((innovationTraining.expected u f t).1 = .established ↔
      u = .established ∧ ∃ i, f i = .established) ∧
    ((innovationTraining.expected u f t).1 = .negated ↔
      u = .established ∧ ∀ i, f i = .negated) := by
  have disj (a b : FactStatus) :
      a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  have allCases (P : Innovation → Prop) :
      (∀ i, P i) ↔ P .process ∧ P .technology ∧ P .material ∧ P .equipment :=
    ⟨fun h => ⟨h _, h _, h _, h _⟩, fun ⟨a,b,c,d⟩ i => by cases i <;> assumption⟩
  have someCase (P : Innovation → Prop) :
      (∃ i, P i) ↔ P .process ∨ P .technology ∨ P .material ∨ P .equipment := by
    constructor
    · rintro ⟨i,h⟩
      cases i <;> simp [h]
    · rintro (h|h|h|h) <;> exact ⟨_, h⟩
  cases u <;> simp [innovationTraining, innovations, disj, FactStatus.or_eq_negated_iff,
    allCases, someCase]

theorem innovation_training_scope (u : FactStatus) (hu : u ≠ .established)
    (f : Innovation → FactStatus) (t : FactStatus) :
    innovationTraining.expected u f t = (.undetermined, .undetermined) := by
  simp [innovationTraining, hu]

theorem innovation_training_omission (f : Innovation → FactStatus) (t : FactStatus) :
    ((innovationTraining.expected .established f t).2 = .established ↔
      (∃ i, f i = .established) ∧ t = .negated) ∧
    ((innovationTraining.expected .established f t).2 = .negated ↔
      (∀ i, f i = .negated) ∨ t = .established) := by
  have h := innovation_training_trigger .established f t
  simp only [true_and] at h
  change let d := (innovationTraining.expected .established f t).1
         (d.and t.not = .established ↔ _) ∧ (d.and t.not = .negated ↔ _)
  rw [← h.1, ← h.2]
  cases (innovationTraining.expected .established f t).1 <;> cases t <;> decide

/-- 仅针对已核定的特种作业人员，检查上岗前两项必要条件。 -/
@[legal_model] def specialBar : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 30 "1"
        "生产经营单位的特种作业人员必须按照国家有关规定经专门的安全作业培训，取得相应资格，方可上岗作业。"
     methods := [.literal]
     conclusion := "专门安全作业培训与相应资格缺一即受限。"
     scopeNote := "只核本款限制，不从资格倒推具体培训事实。"
     externalFacts := ["特种作业人员身份、按国家有关规定经专门培训、已取得相应资格。"] },
   fun special trained qualified =>
     if special = .established then (trained.and qualified).not else .undetermined⟩

theorem special_work_bar (s t q : FactStatus) :
    (specialBar.expected s t q = .established ↔
      s = .established ∧ (t = .negated ∨ q = .negated)) ∧
    (specialBar.expected s t q = .negated ↔
      s = .established ∧ t = .established ∧ q = .established) := by
  cases s <;> cases t <;> cases q <;> decide

/-- 对同属从业人员的特种作业人员，合并两条的限制，不判断其他上岗条件。 -/
@[legal_model] def combinedBar :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := specialBar.reading.source
     supporting := [⟨generalBar.reading.source, .relatedProvision, "同为从业人员时另核一般禁令。"⟩]
     methods := [.systematic]
     conclusion := "双重身份核实后，任一条命中即受限，两条均不命中才否定这两项限制。"
     scopeNote := "身份交集未确认时只可另查单条。"
     externalFacts := ["同一人员同时属于两类主体、一般培训合格、专门培训、相应资格。"] },
   fun both passed trained qualified =>
     if both = .established then
       (generalBar.expected both passed).or (specialBar.expected both trained qualified)
     else .undetermined⟩

theorem combined_training_bar (b p t q : FactStatus) :
    (combinedBar.expected b p t q = .established ↔
      b = .established ∧ (p = .negated ∨ t = .negated ∨ q = .negated)) ∧
    (combinedBar.expected b p t q = .negated ↔
      b = .established ∧ p = .established ∧ t = .established ∧ q = .established) := by
  cases b <;> cases p <;> cases t <;> cases q <;> decide

theorem combined_training_unresolved (p t q : FactStatus) :
    combinedBar.expected .established p t q = .undetermined ↔
      p ≠ .negated ∧ t ≠ .negated ∧ q ≠ .negated ∧
      (p = .undetermined ∨ t = .undetermined ∨ q = .undetermined) := by
  cases p <;> cases t <;> cases q <;> decide

/-- 使用新设备时，即使单位已完成相应培训，也不能替代特种作业资格。 -/
theorem equipment_training_no_substitute (f : Innovation → FactStatus)
    (h : f .equipment = .established) (p t : FactStatus) :
    innovationTraining.expected .established f .established = (.established, .negated) ∧
    combinedBar.expected .established p t .negated = .established := by
  refine ⟨Prod.ext ?_ ?_, (combined_training_bar ..).1.mpr ⟨rfl, Or.inr (Or.inr rfl)⟩⟩
  · exact (innovation_training_trigger ..).1.mpr ⟨rfl, .equipment, h⟩
  · exact (innovation_training_omission ..).2.mpr (Or.inr rfl)

example : combinedBar.expected .established .established .established .negated = .established := rfl
example : combinedBar.expected .established .undetermined .established .established = .undetermined := rfl
example : innovationTraining.expected .established
    (fun i => if i = .equipment then .established else .undetermined) .negated =
    (.established, .established) := rfl

example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [trainingPlan.reading, trainingRecord.reading, safetyCompetence.reading, generalBar.reading,
     innovations.reading, innovationTraining.reading, specialBar.reading, combinedBar.reading].map
       (fun r => (loc r.source, r.supporting.map (fun s => loc s.source))) =
    [((21,"1.3"), [(21,"1")]), ((25,"1.2"), [(25,"1")]), ((27,"1"), []),
     ((28,"1"), []), ((29,"1"), []), ((29,"1"), []), ((30,"1"), []),
     ((30,"1"), [(28,"1")])] := rfl

end CnLaw.Semantics.WorkplaceSafety.TrainingAndEntry
