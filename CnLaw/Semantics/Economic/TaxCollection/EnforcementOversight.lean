import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国税收征收管理法》执法监督、回避与检举人保护
2015-04-24 修正施行。https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html

第5、8、9条区分阻挠、控告检举与多征。第10、12、13条分别检查上级监督、
人员回避和机关保密。每次针对同一事件。身份不符或未明时不作个案归责。
否定只针对所问条件，不推断免责、处罚或其他救济。证据冲突的事实输入未定。
-/

namespace CnLaw.Semantics.TaxCollection.EnforcementOversight
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的通用真值表引理，不涉及法律判断"]
private theorem either (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 禁止阻挠的两类主体，不以纳税身份为限。 -/
@[legal_model, legal_non_action] inductive Addressee where
  | unit | individual
  deriving DecidableEq

@[legal_model] def addressees : LegalModel (List Addressee) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 5 "4"
        "税务机关依法执行职务，任何单位和个人不得阻挠。"
     methods := [.literal]
     conclusion := "任何单位和个人均受该禁令约束。"
     scopeNote := "不区分是否为纳税人。" },
   [.unit, .individual]⟩

@[legal_model] def addresseeTerms : LegalModel.EnumerationMapping addressees :=
  { entries := [("单位", [.unit]), ("个人", [.individual])] }

/-- 对单位或个人，分别判断禁止阻挠的前提和实际阻挠是否触及该禁令。 -/
@[legal_model] def obstruction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := addressees.reading.source
     methods := [.literal]
     conclusion := "须有税务机关执行职务且执行合法。是否发生阻挠另查。"
     scopeNote := "面向任何单位或个人。不能从提出异议本身认定阻挠。"
     externalFacts := ["税务机关执行职务、执行的合法性、针对该活动的阻挠行为。"] },
   fun acting lawful blocked =>
     let trigger := acting.and lawful
     (trigger, trigger.and blocked)⟩

theorem tax_obstruction_conditions (a l b : FactStatus) :
    (∀ x : Addressee, x ∈ addressees.expected) ∧
    obstruction.expected a l b =
      if a = .negated ∨ l = .negated then (.negated, .negated)
      else if a = .established ∧ l = .established then (.established, b)
      else (.undetermined, if b = .negated then .negated else .undetermined) := by
  constructor
  · intro x
    cases x <;> decide
  cases a <;> cases l <;> cases b <;> decide

/-- 前两种身份属于权利人，后两种属于被控告、检举的对象。 -/
@[legal_model, legal_non_action] inductive Party where
  | taxpayer | withholdingAgent | authority | officer
  deriving DecidableEq

@[legal_model] def complaintParties : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 8 "5"
        "纳税人、扣缴义务人有权控告和检举税务机关、税务人员的违法违纪行为。"
     methods := [.literal]
     conclusion := "按句中位置区分权利人和被指行为的主体。"
     scopeNote := "同一方可具有多种身份。" },
   [.taxpayer, .withholdingAgent, .authority, .officer]⟩

@[legal_model] def complaintTerms : LegalModel.EnumerationMapping complaintParties :=
  { entries := [("纳税人", [.taxpayer]), ("扣缴义务人", [.withholdingAgent]),
                ("税务机关", [.authority]), ("税务人员", [.officer])] }

/-- 只问第8条第5款的控告和检举权依据。身份与被指行为的性质分别核定。 -/
@[legal_model] def complaint :
    LegalModel ((Party → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := complaintParties.reading.source
     methods := [.literal]
     conclusion := "两侧各有一种身份即可，违法或违纪任一即可。身份未落入本款时留待另查。"
     scopeNote := "不设事前查实或受理门槛，不判断检举是否属实或第13条的一般检举权。"
     externalFacts := ["按双方分别核定身份，被指行为是否违法、是否违纪。"] },
   fun party illegal disciplinary =>
     if (party .taxpayer).or (party .withholdingAgent) = .established ∧
        (party .authority).or (party .officer) = .established then
       illegal.or disciplinary
     else .undetermined⟩

theorem tax_complaint_parties (p : Party → FactStatus) (i d : FactStatus) :
    complaint.expected p i d = .established ↔
      (p .taxpayer = .established ∨ p .withholdingAgent = .established) ∧
      (p .authority = .established ∨ p .officer = .established) ∧
      (i = .established ∨ d = .established) := by
  simp only [complaint, either]
  split <;> simp_all [either] <;> grind

theorem tax_complaint_negative (p : Party → FactStatus) (i d : FactStatus) :
    complaint.expected p i d = .negated ↔
      ((p .taxpayer = .established ∨ p .withholdingAgent = .established) ∧
       (p .authority = .established ∨ p .officer = .established)) ∧
      i = .negated ∧ d = .negated := by
  simp only [complaint, either]
  split <;> simp_all [FactStatus.or_eq_negated_iff] <;> grind

/-- 核查税务人员滥用职权多征税款这一项。 -/
@[legal_model] def excessCollection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 9 "3"
        "税务人员不得索贿受贿、徇私舞弊、玩忽职守、不征或者少征应征税款；不得滥用职权多征税款或者故意刁难纳税人和扣缴义务人。"
     methods := [.literal]
     conclusion := "多征事实与造成该多征的职权滥用须分查。"
     scopeNote := "只核本款分号后的第一项禁止，不计算应征税额。"
     externalFacts := ["税务人员身份、本次征收滥用职权、同一征收多征税款。"] },
   fun officer abuse excess =>
     if officer = .established then abuse.and excess else .undetermined⟩

theorem tax_excess_abuse (o a e : FactStatus) :
    excessCollection.expected o a e =
      if o ≠ .established then .undetermined
      else if a = .negated ∨ e = .negated then .negated
      else if a = .established ∧ e = .established then .established
      else .undetermined := by
  cases o <;> cases a <;> cases e <;> decide

/-- 扣缴义务人单独具备权利人身份即可，无须同时证明自己是纳税人。 -/
theorem tax_excess_complaint (p : Party → FactStatus) (a e d : FactStatus)
    (h : p .withholdingAgent = .established)
    (v : excessCollection.expected (p .officer) a e = .established) :
    complaint.expected p (excessCollection.expected (p .officer) a e) d = .established := by
  have officer : p .officer = .established := by
    by_cases hn : p .officer = .established
    · exact hn
    simp [excessCollection, hn] at v
  exact (tax_complaint_parties _ _ _).2 ⟨.inr h, .inr officer, .inl v⟩

/-- 先核上下级关系，再区分监督义务与尚未依法履行。 -/
@[legal_model] def oversight :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 10 "2"
        "上级税务机关应当对下级税务机关的执法活动依法进行监督。"
     methods := [.literal]
     conclusion := "上下级关系确定后，执法活动即为监督对象，不以已认定违法为条件。"
     scopeNote := "未履行状态不判定逾期或责任。"
     externalFacts := ["两税务机关的上下级关系、下级活动是否执法、上级是否已依法监督。"] },
   fun hierarchy enforcement supervised =>
     if hierarchy = .established then (enforcement, enforcement.and supervised.not)
     else (.undetermined, .undetermined)⟩

theorem tax_supervision_outcomes (h e s : FactStatus) :
    oversight.expected h e s =
      if h ≠ .established then (.undetermined, .undetermined)
      else (e, if e = .negated ∨ s = .established then .negated
               else if e = .established ∧ s = .negated then .established
               else .undetermined) := by
  cases h <;> cases e <;> cases s <;> decide

/-- 利害关系所指向的人或案件，可同时涉及多项。 -/
@[legal_model, legal_non_action] inductive Interest where
  | taxpayer | withholdingAgent | taxCase
  deriving DecidableEq

@[legal_model] def interests : LegalModel (List Interest) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 12 "1"
        "税务人员征收税款和查处税收违法案件，与纳税人、扣缴义务人或者税收违法案件有利害关系的，应当回避。"
     methods := [.literal]
     conclusion := "案件本身也是利害关系的对象。"
     scopeNote := "限正在处理的事项，关系性质由外部核实。" },
   [.taxpayer, .withholdingAgent, .taxCase]⟩

@[legal_model] def interestTerms : LegalModel.EnumerationMapping interests :=
  { entries := [("纳税人", [.taxpayer]), ("扣缴义务人", [.withholdingAgent]),
                ("税收违法案件", [.taxCase])] }

/-- 对同一人员分别核查两类工作，不要求兼任。 -/
@[legal_model] def recusal :
    LegalModel (FactStatus → FactStatus → FactStatus → (Interest → FactStatus) → FactStatus) :=
  ⟨{ source := interests.reading.source
     methods := [.literal]
     conclusion := "征收和查处并列列出适用场合。在任一场合与任一对象有利害关系即须回避。"
     scopeNote := "只核本条回避义务，不排除实施细则另有规定。"
     externalFacts := ["税务人员身份、征收税款、查处税收违法案件、与各对象的利害关系。"] },
   fun officer collecting investigating link =>
     if officer = .established then
       (collecting.or investigating).and ((interests.expected.map link).foldr FactStatus.or .negated)
     else .undetermined⟩

theorem tax_recusal_trigger (o c i : FactStatus) (f : Interest → FactStatus) :
    recusal.expected o c i f = .established ↔
      o = .established ∧ (c = .established ∨ i = .established) ∧
      (f .taxpayer = .established ∨ f .withholdingAgent = .established ∨
        f .taxCase = .established) := by
  by_cases h : o = .established <;>
    simp [recusal, interests, h, FactStatus.and_eq_established_iff, either]

theorem tax_recusal_negative (o c i : FactStatus) (f : Interest → FactStatus) :
    recusal.expected o c i f = .negated ↔
      o = .established ∧ ((c = .negated ∧ i = .negated) ∨
      (f .taxpayer = .negated ∧ f .withholdingAgent = .negated ∧ f .taxCase = .negated)) := by
  have failed (x y : FactStatus) :
      x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  by_cases h : o = .established <;>
    simp [recusal, interests, h, failed, FactStatus.or_eq_negated_iff]

/-- 同一机关可以兼具收件与负责查处两种身份。 -/
@[legal_model, legal_non_action] inductive ReportRole where
  | recipient | investigator
  deriving DecidableEq

@[legal_model] def reportRoles : LegalModel (List ReportRole) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 13 "1"
        "收到检举的机关和负责查处的机关应当为检举人保密。"
     methods := [.literal]
     conclusion := "保密义务的主体包括两类机关。"
     scopeNote := "不限于最终查处者。" },
   [.recipient, .investigator]⟩

@[legal_model] def reportTerms : LegalModel.EnumerationMapping reportRoles :=
  { entries := [("收到检举的机关", [.recipient]), ("负责查处的机关", [.investigator])] }

/-- 对同一检举、同一机关，区分保密义务和违反该义务的泄密事实。 -/
@[legal_model] def reporterProtection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := reportRoles.reading.source
     methods := [.literal]
     conclusion := "分别约束收件机关和查处机关，任一身份足够。不能从未查实违法推出不保密。"
     scopeNote := "限本条所指检举。两种身份均未确认时只报告角色条件，不判断泄密责任或奖励。"
     externalFacts := ["该机关收到检举、负责查处、泄露应为检举人保密的信息。"] },
   fun received responsible disclosed =>
     let duty := received.or responsible
     (duty, if duty = .established then disclosed else .undetermined)⟩

theorem tax_reporter_confidentiality (r i d : FactStatus) :
    (∀ x : ReportRole, x ∈ reportRoles.expected) ∧
    reporterProtection.expected r i d =
      if r = .established ∨ i = .established then (.established, d)
      else if r = .negated ∧ i = .negated then (.negated, .undetermined)
      else (.undetermined, .undetermined) := by
  constructor
  · intro x
    cases x <;> decide
  cases r <;> cases i <;> cases d <;> decide

/-- 收件机关的保密义务不因第8条特定权利人身份尚待查明而推迟。 -/
theorem tax_reporter_before_verification (p : Party → FactStatus) (i d r l : FactStatus)
    (h : p .taxpayer ≠ .established) (k : p .withholdingAgent ≠ .established) :
    complaint.expected p i d = .undetermined ∧
    reporterProtection.expected .established r l = (.established, l) := by
  exact ⟨by simp [complaint, either, h, k], rfl⟩

-- 只查处案件，与案件有利害关系，即使与双方均无利害关系也要回避。
example : recusal.expected .established .negated .established
    (fun x => if x = .taxCase then .established else .negated) = .established := by decide

-- 只收到检举、未负责查处，仍应保密。是否泄密尚待查明。
example : reporterProtection.expected .established .negated .undetermined =
    (.established, .undetermined) := by decide

-- 逐项锁定主引和辅引的位置。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [addressees.reading, obstruction.reading, complaintParties.reading, complaint.reading, excessCollection.reading,
      oversight.reading, interests.reading, recusal.reading, reportRoles.reading,
      reporterProtection.reading].map positions =
      [[(5,"4")], [(5,"4")], [(8,"5")], [(8,"5")], [(9,"3")], [(10,"2")], [(12,"1")],
       [(12,"1")], [(13,"1")], [(13,"1")]] := by rfl

end CnLaw.Semantics.TaxCollection.EnforcementOversight
