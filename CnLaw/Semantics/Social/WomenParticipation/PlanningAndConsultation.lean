import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国妇女权益保障法》保障职责、规范制定与意见参与
2022-10-30 修订公布，2023-01-01 施行。
https://gzca.miit.gov.cn/zwgk/zcwj/zcfg/art/2022/art_47b4c78a8f52484587e1b198c52fa909.html

第3、5、6条区分部门、政府与群团组织。第8、9、13条区分听取意见、
统计信息和提出意见。每次核同一事项，证据冲突或不足的事实填未定。
主体未经肯定时不判个案。否定只针对所问条件或缺项，不推出免责。
-/

namespace CnLaw.Semantics.WomenParticipation
open CnLaw CnLaw.Organization CnLaw.Semantics.Shared.ActionVocabulary

/-- 对已核为人民政府有关部门者，查所属政府层级、事项是否在职责内及应做未做。 -/
@[legal_model] def department :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 3 "4"
        "县级以上人民政府有关部门在各自的职责范围内做好妇女权益的保障工作。"
     methods := [.literal]
     conclusion := "县级本身在内。层级和职责范围共同限定本款任务，完成工作不消灭原有职责。"
     scopeNote := "首项核层级与职责条件，层级不符或未核不判缺项。不判断妇女儿童工作机构的协调职责。"
     externalFacts := ["有关部门身份、所属政府是否县级以上、事项在职责内、该项保障工作已做好。"] },
   fun actor level remit done =>
     if actor = .established then
       let duty := level.and remit
       (duty, if level = .established then remit.and done.not else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem department_remit_test (l r d : FactStatus) :
    let out := department.expected .established l r d
    (out.1 = .established ↔ l = .established ∧ r = .established) ∧
    (out.1 = .negated ↔ l = .negated ∨ r = .negated) ∧
    (out.2 = .established ↔ l = .established ∧ r = .established ∧ d = .negated) ∧
    (out.2 = .negated ↔ l = .established ∧ (r = .negated ∨ d = .established)) := by
  cases l <;> cases r <;> cases d <;> decide

theorem department_identity_pending (a l r d : FactStatus) (h : a ≠ .established) :
    department.expected a l r d = (.undetermined, .undetermined) := by
  simp only [department, ite_eq_right h]

/-- 第5条第2款。查本行政区域规划的三项工作是否齐备。 -/
@[legal_model] def districtPlan :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 5 "2"
        "县级以上地方各级人民政府根据中国妇女发展纲要，制定和组织实施本行政区域的妇女发展规划，将其纳入国民经济和社会发展规划。"
     methods := [.literal]
     conclusion := "县级及以上地方政府须依纲要制定、组织实施本地规划，并将该规划纳入国民经济和社会发展规划。"
     scopeNote := "只在层级与地方人民政府身份均确认后评价齐备性，逐项核同一规划。"
     externalFacts := ["地方人民政府身份、是否县级以上、依纲要制定、依纲要组织实施、纳入规划。"] },
   fun localGov level made implemented included =>
     if localGov.and level = .established then (made.and implemented).and included
     else .undetermined⟩

/-- 第5条第3款。核本级预算缺项，不以地方规划完成为前提。 -/
@[legal_model] def budgetGap : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 5 "3"
        "县级以上人民政府应当将妇女权益保障所需经费列入本级预算。"
     methods := [.literal]
     conclusion := "县级以上人民政府均须列入本级预算，其他层级的列支不能代替。"
     scopeNote := "只核所需经费是否列入，不核拨付和使用。"
     externalFacts := ["人民政府身份、是否县级以上、所需经费已列入本级预算。"] },
   fun gov level included =>
     if gov.and level = .established then included.not else .undetermined⟩

theorem district_plan_components (m i n : FactStatus) :
    let result := districtPlan.expected .established .established m i n
    (result = .established ↔ m = .established ∧ i = .established ∧ n = .established) ∧
    (result = .negated ↔ m = .negated ∨ i = .negated ∨ n = .negated) := by
  cases m <;> cases i <;> cases n <;> decide

-- 分别代入地方人民政府身份和人民政府身份，不从非地方推断非政府。
theorem planning_scope_pending (a l m i n b : FactStatus)
    (h : a ≠ .established ∨ l ≠ .established) :
    districtPlan.expected a l m i n = .undetermined ∧
    budgetGap.expected a l b = .undetermined := by
  have hn : a.and l ≠ .established := by
    rw [Ne, FactStatus.and_eq_established_iff]
    exact fun p => h.elim (· p.1) (· p.2)
  simp only [districtPlan, budgetGap, ite_eq_right hn, and_self]

theorem planning_budget_independent (m i n b : FactStatus) :
    (districtPlan.expected .established .established m i n = .established ∧
      budgetGap.expected .established .established b = .established ↔
      m = .established ∧ i = .established ∧ n = .established ∧ b = .negated) ∧
    (budgetGap.expected .established .established b = .negated ↔ b = .established) ∧
    (budgetGap.expected .established .established b = .undetermined ↔ b = .undetermined) := by
  simp only [(district_plan_components m i n).1, and_assoc]
  cases b <;> simp [budgetGap, FactStatus.not, FactStatus.established_and]

/-- 第6条第2款点名的工会、共青团和残联。 -/
@[legal_model, legal_non_action] inductive Group where
  | union | youthLeague | disabilityFederation
  deriving DecidableEq

@[legal_model] def namedGroups : LegalModel (List Group) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 6 "2"
        "工会、共产主义青年团、残疾人联合会"
     methods := [.literal]
     conclusion := "分别识别三类明示主体。"
     scopeNote := "仅取列举部分，其他群团组织另核。" },
   [.union, .youthLeague, .disabilityFederation]⟩

@[legal_model] def groupTerms : LegalModel.EnumerationMapping namedGroups where
  entries := [("工会", [.union]), ("共产主义青年团", [.youthLeague]),
    ("残疾人联合会", [.disabilityFederation])]

/-- 左支为已核明列主体，右支为另核是否属本款群团组织。 -/
@[legal_model] def groupWork :
    LegalModel (Sum Group FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 6 "2"
        "工会、共产主义青年团、残疾人联合会等群团组织应当在各自的工作范围内，做好维护妇女权益的工作。"
     methods := [.literal]
     conclusion := "等群团组织容纳其他经核定主体。仅在其工作范围内查维护工作缺项。"
     scopeNote := "不从名称类推资格，也不判断其他职责。"
     externalFacts := ["明列身份或群团组织资格、事项属其工作范围、已做好维护工作。"] },
   fun who remit done =>
     let eligible := match who with
       | .inl g => FactStatus.ofBool (namedGroups.expected.contains g)
       | .inr status => status
     if eligible = .established then remit.and done.not else .undetermined⟩

theorem group_work_open_scope (g : Group) (r d : FactStatus) :
    let gap := groupWork.expected (.inl g) r d
    gap = groupWork.expected (.inr .established) r d ∧
    (gap = .established ↔ r = .established ∧ d = .negated) ∧
    (gap = .negated ↔ r = .negated ∨ d = .established) := by
  cases g <;> cases r <;> cases d <;> decide

theorem group_work_uncertain (r d : FactStatus) :
    groupWork.expected (.inr .undetermined) r d = .undetermined ∧
    groupWork.expected (.inr .negated) r d = .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 第8条的文件种类。其他规范性文件须经独立定性。 -/
@[legal_model, legal_non_action] inductive Instrument where
  | law | regulation | rule | otherNormative
  deriving DecidableEq

@[legal_model] def instruments : LegalModel (List Instrument) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 8 "1"
        "法律、法规、规章和其他规范性文件"
     methods := [.literal]
     conclusion := "前三类之外仍有其他规范性文件。"
     scopeNote := "不将一般文件自动归入末类。" },
   [.law, .regulation, .rule, .otherNormative]⟩

@[legal_model] def instrumentTerms : LegalModel.EnumerationMapping instruments where
  entries := [("法律", [.law]), ("法规", [.regulation]), ("规章", [.rule]),
    ("其他规范性文件", [.otherNormative])]

@[legal_model] def processes : LegalModel (List Action) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 8 "1"
        "制定或者修改"
     methods := [.literal]
     conclusion := "制定和修改是各自独立的程序入口。"
     scopeNote := "仅指本条涉及妇女权益的规范制定程序。" },
   [.enact, .amend]⟩

@[legal_model] def processTerms : LegalModel.EnumerationMapping processes where
  entries := [("制定", [.enact]), ("修改", [.amend])]

/-- 第一项为听取妇联意见、充分考虑特殊权益的共同触发条件，第二项为评估义务。 -/
@[legal_model] def consultation :
    LegalModel (FactStatus → Option Action → Option Instrument → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 8 "1"
        "有关机关制定或者修改涉及妇女权益的法律、法规、规章和其他规范性文件，应当听取妇女联合会的意见，充分考虑妇女的特殊权益，必要时开展男女平等评估。"
     methods := [.literal]
     conclusion := "必要时只修饰开展男女平等评估，前两项义务不待必要性判断。"
     scopeNote := "仅核明列程序内的触发条件。不能归入该程序时不作判断，不推定文件效力。"
     externalFacts := ["有关机关身份、程序、文件类别、涉及妇女权益、评估必要性。"] },
   fun actor act doc rights necessary =>
     match act, doc with
     | some a, some k =>
       if actor = .established ∧ a ∈ processes.expected ∧ k ∈ instruments.expected then
         (rights, rights.and necessary)
       else (.undetermined, .undetermined)
     | _, _ => (.undetermined, .undetermined)⟩

theorem consultation_two_routes (k : Instrument) (r n : FactStatus) :
    let out := consultation.expected .established (some .enact) (some k) r n
    out = consultation.expected .established (some .amend) (some k) r n ∧
    out.1 = r ∧
    (out.2 = .established ↔ r = .established ∧ n = .established) ∧
    (out.2 = .negated ↔ r = .negated ∨ n = .negated) := by
  cases k <;> cases r <;> cases n <;> decide

theorem consultation_unknown_route (a r n : FactStatus) (p : Option Action) (k : Option Instrument) :
    consultation.expected a none k r n = (.undetermined, .undetermined) ∧
    consultation.expected a p none r n = (.undetermined, .undetermined) := by
  cases p <;> exact ⟨rfl, rfl⟩

theorem consultation_outside (a r n : FactStatus) (p : Action) (k : Instrument)
    (h : a ≠ .established ∨ (p ≠ .enact ∧ p ≠ .amend)) :
    consultation.expected a (some p) (some k) r n = (.undetermined, .undetermined) := by
  have no : ¬ (a = .established ∧ p ∈ processes.expected ∧ k ∈ instruments.expected) := by
    simp only [processes, List.mem_cons, List.not_mem_nil, or_false]
    intro ⟨ha, hp, _⟩
    exact h.elim (· ha) (fun x => hp.elim x.1 x.2)
  simp only [consultation, ite_eq_right no]

/-- 对已确认有关机关制定或修改本条文件的程序，分项查履行缺口。 -/
@[legal_model] def omissions :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := consultation.reading.source
     methods := [.literal]
     conclusion := "涉及妇女权益即须听取妇联意见并充分考虑特殊权益。必要的评估不能代替前两项。"
     scopeNote := "限主体、程序和文件类别已核实的情形。适用范围另由 consultation 核定。"
     externalFacts := ["涉及妇女权益、评估必要性、听取妇联意见、充分考虑特殊权益、开展男女平等评估。"] },
   fun rights necessary heard considered assessed =>
     (rights.and heard.not, rights.and considered.not, (rights.and necessary).and assessed.not)⟩

theorem consultation_distinct_steps (r n h c e : FactStatus) :
    let gaps := omissions.expected r n h c e
    (gaps.1 = .established ↔ r = .established ∧ h = .negated) ∧
    (gaps.1 = .negated ↔ r = .negated ∨ h = .established) ∧
    (gaps.2.1 = .established ↔ r = .established ∧ c = .negated) ∧
    (gaps.2.1 = .negated ↔ r = .negated ∨ c = .established) ∧
    (gaps.2.2 = .established ↔ r = .established ∧ n = .established ∧ e = .negated) ∧
    (gaps.2.2 = .negated ↔ r = .negated ∨ n = .negated ∨ e = .established) := by
  simp only [omissions]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · cases r <;> cases h <;> decide
  · cases r <;> cases h <;> decide
  · cases r <;> cases c <;> decide
  · cases r <;> cases c <;> decide
  · cases r <;> cases n <;> cases e <;> decide
  · cases r <;> cases n <;> cases e <;> decide

example : omissions.expected .established .undetermined .negated .established .negated =
    (.established, .negated, .undetermined) := rfl

/-- 第9条统计调查与分析的两个方面。 -/
@[legal_model, legal_non_action] inductive Subject where
  | development | protection
  deriving DecidableEq

@[legal_model] def subjects : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 9 "1"
        "妇女发展状况和权益保障"
     methods := [.literal]
     conclusion := "发展状况和权益保障均须覆盖。"
     scopeNote := "仅列调查分析主题，不规定统计指标。" },
   [.development, .protection]⟩

@[legal_model] def subjectTerms : LegalModel.EnumerationMapping subjects where
  entries := [("妇女发展状况", [.development]), ("权益保障", [.protection])]

/-- 国家统计工作。首项核两个主题的定期调查与分析，次项查信息发布缺项。 -/
@[legal_model] def statistics :
    LegalModel ((Subject → FactStatus) → (Subject → FactStatus) → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 9 "1"
        "国家建立健全妇女发展状况统计调查制度，完善性别统计监测指标体系，定期开展妇女发展状况和权益保障统计调查和分析，发布有关信息。"
     methods := [.literal]
     conclusion := "分别对妇女发展状况和权益保障核定期调查与分析，另查有关信息发布。"
     scopeNote := "限国家层面的这几项工作，不核制度和指标体系，不设固定周期或发布期限。"
     externalFacts := ["各主题定期调查、各主题定期分析、已发布有关信息。"] },
   fun survey analysis published =>
     (FactStatus.all (subjects.expected.map fun k => (survey k).and (analysis k)), published.not)⟩

theorem statistics_separate_publication (s a : Subject → FactStatus) (p : FactStatus) :
    let out := statistics.expected s a p
    (out.1 = .established ↔ s .development = .established ∧ a .development = .established ∧
      s .protection = .established ∧ a .protection = .established) ∧
    (out.1 = .negated ↔ s .development = .negated ∨ a .development = .negated ∨
      s .protection = .negated ∨ a .protection = .negated) ∧
    (out.2 = .established ↔ p = .negated) ∧ (out.2 = .negated ↔ p = .established) := by
  have neg (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp only [statistics, subjects, List.map, FactStatus.all, FactStatus.and_established,
    FactStatus.and_eq_established_iff, neg, and_assoc, or_assoc]
  cases p <;> simp [FactStatus.not]

/-- 第13条第2款的两类提议主体。 -/
@[legal_model, legal_non_action] inductive Speaker where
  | woman | womensOrganization
  deriving DecidableEq

@[legal_model] def speakers : LegalModel (List Speaker) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 13 "2"
        "妇女和妇女组织"
     methods := [.literal]
     conclusion := "妇女与妇女组织均可独立提出。"
     scopeNote := "不将妇女组织限定为妇联。" },
   [.woman, .womensOrganization]⟩

@[legal_model] def speakerTerms : LegalModel.EnumerationMapping speakers where
  entries := [("妇女", [.woman]), ("妇女组织", [.womensOrganization])]

/-- 第13条第2款分别允许提出意见和建议，无须同时提出两类。 -/
@[legal_model, legal_non_action] inductive Submission where
  | opinion | suggestion
  deriving DecidableEq

@[legal_model] def submissions : LegalModel (List Submission) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 13 "2"
        "意见和建议"
     methods := [.literal]
     conclusion := "意见和建议分别属于权利客体。"
     scopeNote := "按所提内容逐项核查。" },
   [.opinion, .suggestion]⟩

@[legal_model] def submissionTerms : LegalModel.EnumerationMapping submissions where
  entries := [("意见", [.opinion]), ("建议", [.suggestion])]

@[legal_model] def proposals :
    LegalModel (Option Speaker → Option Submission → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 13 "2"
        "妇女和妇女组织有权向各级国家机关提出妇女权益保障方面的意见和建议。"
     methods := [.literal]
     conclusion := "向各级国家机关提出意见或建议均可，内容须关乎妇女权益保障，不以正在制定文件为条件。"
     scopeNote := "只核本款权利范围，不判受理或采纳义务。"
     externalFacts := ["提议者类别、所提内容类别、收件方是否国家机关、意见或建议是否涉及妇女权益保障。"] },
   fun speaker item recipient topic =>
     match speaker, item with
     | some s, some i =>
       let pairs := speakers.expected.flatMap fun x => submissions.expected.map fun y => (x, y)
       if (s, i) ∈ pairs then recipient.and topic else .undetermined
     | _, _ => .undetermined⟩

theorem women_proposal_channels (s : Speaker) (i : Submission) (r t : FactStatus) :
    let out := proposals.expected (some s) (some i) r t
    (out = .established ↔ r = .established ∧ t = .established) ∧
    (out = .negated ↔ r = .negated ∨ t = .negated) := by
  cases s <;> cases i <;> cases r <;> cases t <;> decide

theorem women_proposal_unclassified (s : Option Speaker) (i : Option Submission) (r t : FactStatus) :
    proposals.expected none i r t = .undetermined ∧
    proposals.expected s none r t = .undetermined := by
  cases s <;> exact ⟨rfl, rfl⟩

-- 提议权成立不能证明机关已听取妇联意见。
theorem women_proposals_and_hearing (s : Speaker) (i : Submission) (n e : FactStatus) :
    proposals.expected (some s) (some i) .established .established = .established ∧
    (omissions.expected .established n .negated .established e).1 = .established := by
  cases s <;> cases i <;> exact ⟨rfl, rfl⟩

-- 按条文次序锁定各直接绑定及全部辅引位置。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let locations := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (pos r.source, r.supporting.map (fun e => pos e.source))
    [locations department.reading,
     locations districtPlan.reading,
     locations budgetGap.reading,
     locations namedGroups.reading,
     locations groupWork.reading,
     locations instruments.reading,
     locations processes.reading,
     locations consultation.reading,
     locations omissions.reading,
     locations subjects.reading,
     locations statistics.reading,
     locations speakers.reading,
     locations submissions.reading,
     locations proposals.reading] =
    [((3, "4"), []),
     ((5, "2"), []),
     ((5, "3"), []),
     ((6, "2"), []),
     ((6, "2"), []),
     ((8, "1"), []),
     ((8, "1"), []),
     ((8, "1"), []),
     ((8, "1"), []),
     ((9, "1"), []),
     ((9, "1"), []),
     ((13, "2"), []),
     ((13, "2"), []),
     ((13, "2"), [])] := rfl

end CnLaw.Semantics.WomenParticipation
