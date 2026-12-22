import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国安全生产法》监督检查与批准后的处置
2021-09-01 施行的修正文本。2026-11-06 修改决定未涉及第62、63、66至69条。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

每次核对同一事项、同一阶段。首参是法定主体及相应关系，未确认时全部待核。
事实证据冲突填未定。条件性履行或违反只在义务已触发时判断，未触发不等于免责。
-/

namespace CnLaw.Semantics.SafetyInspection.FieldDuties
open CnLaw CnLaw.Organization

/-- 应急管理部门按年度计划检查与发现隐患后及时处理。 -/
@[legal_model] def planFollowUp :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 62 "2"
        "应急管理部门应当按照分类分级监督管理的要求，制定安全生产年度监督检查计划，并按照年度监督检查计划进行监督检查，发现事故隐患，应当及时处理。"
     methods := [.literal]
     conclusion := "分别查按分类分级要求制定计划并依计划检查的整体履行和及时处理义务的触发。未按计划检查也可能发现隐患。"
     scopeNote := "不评价处理是否及时。未制定计划却称依该计划检查，计划相关证据冲突时两项均填未定。"
     externalFacts := ["应急管理部门身份、是否按分类分级要求制定年度计划、是否按年度计划检查、是否发现事故隐患。"] },
   fun agency compliant onPlan found =>
     if agency = .established then
       (compliant.and onPlan, found)
     else (.undetermined, .undetermined)⟩

theorem annual_hazard_independence (plan checked found : FactStatus) :
    let result := planFollowUp.expected .established plan checked found
    result.2 = found ∧
    (result.1 = .established ↔ plan = .established ∧ checked = .established) ∧
    (result.1 = .negated ↔ plan = .negated ∨ checked = .negated) := by
  cases plan <;> cases checked <;> cases found <;> decide

/-- 对同一项活动，依适用准入制度核定是否欠缺法定批准或验收合格。
举报与发现均针对该事项，接报本身不证明举报内容属实。 -/
@[legal_model] def suppression :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 63 "1"
        "对未依法取得批准或者验收合格的单位擅自从事有关活动的，负责行政审批的部门发现或者接到举报后应当立即予以取缔，并依法予以处理。"
     methods := [.literal]
     conclusion := "欠缺法定准入且擅自开展活动，审批部门发现或接报任一途径即可触发立即取缔义务。"
     scopeNote := "部门称已发现该违法事实却与准入或活动核定相冲突时，取缔待核。未查明实际活动时不以举报代替核实，不评价接报后的调查义务。"
     externalFacts := ["负责审批的部门、准入欠缺、擅自开展活动、部门发现、接到举报。"] },
   fun agency missing activity found report =>
     let conduct := missing.and activity
     if agency ≠ .established then .undetermined
     else if found = .established ∧ conduct = .negated then .undetermined
     else conduct.and (found.or report)⟩

theorem suppression_notice_routes (m a f r : FactStatus) :
    let duty := suppression.expected .established m a f r
    (duty = .established ↔ m = .established ∧ a = .established ∧
      (f = .established ∨ r = .established)) ∧
    (duty = .negated ↔ f ≠ .established ∧
      (m = .negated ∨ a = .negated ∨ (f = .negated ∧ r = .negated))) := by
  cases m <;> cases a <;> cases f <;> cases r <;> decide

theorem suppression_conflicting_discovery (m a r : FactStatus)
    (h : m = .negated ∨ a = .negated) :
    suppression.expected .established m a .established r = .undetermined := by
  rcases h with h | h
  · subst m
    cases a <;> rfl
  · subst a
    cases m <;> rfl

theorem suppression_report_unverified (found : FactStatus) :
    suppression.expected .established .undetermined .established found .established =
      .undetermined := by
  cases found <;> decide

/-- 负责行政审批的部门撤销原批准。 -/
@[legal_model] def withdrawal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 63 "1"
        "对已经依法取得批准的单位，负责行政审批的部门发现其不再具备安全生产条件的，应当撤销原批准。"
     methods := [.literal]
     conclusion := "原批准合法且该部门发现条件丧失时，应撤销原批准。仅有客观变化不足以证明部门已发现。"
     scopeNote := "仅查撤销义务，不推断未经批准活动的处置。"
     externalFacts := ["审批部门身份、曾依法取得本项批准、该部门发现单位已不再具备安全生产条件。"] },
   fun agency approved discoveredLoss =>
     if agency = .established then
       approved.and discoveredLoss
     else .undetermined⟩

theorem approval_loss_trigger (agency approved loss : FactStatus) :
    (withdrawal.expected agency approved loss = .established ↔
      agency = .established ∧ approved = .established ∧ loss = .established) ∧
    (withdrawal.expected agency approved loss = .negated ↔
      agency = .established ∧ (approved = .negated ∨ loss = .negated)) := by
  cases agency <;> cases approved <;> cases loss <;> decide

/-- 生产经营单位配合义务与拒绝、阻挠禁令。 -/
@[legal_model] def cooperation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 66 "1"
        "生产经营单位对负有安全生产监督管理职责的部门的监督检查人员（以下统称安全生产监督检查人员）依法履行监督检查职责，应当予以配合，不得拒绝、阻挠。"
     methods := [.literal]
     conclusion := "依法履职触发配合义务。此时拒绝或阻挠任一行为即违反相应禁令。"
     scopeNote := "未见拒绝或阻挠不证明已积极配合。依法履职另核。"
     externalFacts := ["单位和检查人员的主体关系、依法履职、拒绝行为、阻挠行为。"] },
   fun parties lawful refused obstructed =>
     if parties = .established then
       (lawful, if lawful = .established then refused.or obstructed else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem lawful_cooperation_test (x y : FactStatus) :
    let result := cooperation.expected .established .established x y
    result.1 = .established ∧
    (result.2 = .established ↔ x = .established ∨ y = .established) ∧
    (result.2 = .negated ↔ x = .negated ∧ y = .negated) := by
  cases x <;> cases y <;> decide

/-- 执行检查任务时出示有效行政执法证件。 -/
@[legal_model] def credentials :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 67 "2"
        "安全生产监督检查人员执行监督检查任务时，必须出示有效的行政执法证件"
     methods := [.literal]
     conclusion := "执行任务触发出示义务。履行须实际出示且证件有效，未出示即未履行。"
     scopeNote := "不从出示情况直接推定整个检查是否合法。"
     externalFacts := ["检查人员身份、执行检查任务、是否出示、本次待核行政执法证件本身是否有效。"] },
   fun inspector onDuty shown valid =>
     if inspector = .established then
       (onDuty, if onDuty = .established then shown.and valid else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem credential_display_test (x y : FactStatus) :
    let result := credentials.expected .established .established x y
    result.1 = .established ∧
    (result.2 = .established ↔ x = .established ∧ y = .established) ∧
    (result.2 = .negated ↔ x = .negated ∨ y = .negated) := by
  cases x <;> cases y <;> decide

/-- 被检查单位负责人拒签后的记录与报告。 -/
@[legal_model] def refusalFollowUp :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 68 "1"
        "被检查单位的负责人拒绝签字的，检查人员应当将情况记录在案，并向负有安全生产监督管理职责的部门报告。"
     methods := [.literal]
     conclusion := "负责人拒签触发后续义务。记录拒签情况和向监管部门报告必须同时满足，缺一即未全部履行。"
     scopeNote := "仅缺签名不能推定拒签。一般书面记录和签字要求另核。"
     externalFacts := ["检查人员身份、负责人拒签、拒签情况记录在案、向负有安全生产监督管理职责的部门报告。"] },
   fun inspector refused recorded reported =>
     if inspector = .established then
       (refused, if refused = .established then recorded.and reported else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem signature_refusal_test (x y : FactStatus) :
    let result := refusalFollowUp.expected .established .established x y
    result.1 = .established ∧
    (result.2 = .established ↔ x = .established ∧ y = .established) ∧
    (result.2 = .negated ↔ x = .negated ∨ y = .negated) := by
  cases x <;> cases y <;> decide

/-- 联合检查原则与确需分别检查时的互通义务。 -/
@[legal_model] def coordination :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 69 "1"
        "负有安全生产监督管理职责的部门在监督检查中，应当互相配合，实行联合检查；确需分别进行检查的，应当互通情况"
     methods := [.literal]
     conclusion := "确需分别检查是联合检查原则的例外，触发互通义务。仅实际分开不足以证明必要性。"
     scopeNote := "依次查联合检查义务、互通义务及其履行。不判断移送或接收处理。"
     externalFacts := ["监管部门在监督检查中的主体关系、是否确需分别检查、是否实际互通情况。"] },
   fun departments necessary exchanged =>
     if departments = .established then
       (necessary.not, necessary, if necessary = .established then exchanged else .undetermined)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem separate_inspections_routes (info : FactStatus) :
    coordination.expected .established .negated info = (.established, .negated, .undetermined) ∧
    coordination.expected .established .established info = (.negated, .established, info) ∧
    coordination.expected .established .undetermined info =
      (.undetermined, .undetermined, .undetermined) := by
  cases info <;> decide

/-- 未核实依法履职、执行任务或拒签时，不从后续行为倒推义务。 -/
theorem inspection_conditional_assessment (d x y : FactStatus) (h : d ≠ .established) :
    cooperation.expected .established d x y = (d, .undetermined) ∧
    credentials.expected .established d x y = (d, .undetermined) ∧
    refusalFollowUp.expected .established d x y = (d, .undetermined) := by
  cases d <;> simp_all [cooperation, credentials, refusalFollowUp]

/-- 逐项核对各条自己的主体资格，任一项缺乏主体依据时该项不作判断。 -/
theorem inspection_subject_unconfirmed (s x y z w : FactStatus) (h : s ≠ .established) :
    planFollowUp.expected s x y z = (.undetermined, .undetermined) ∧
    suppression.expected s x y z w = .undetermined ∧
    withdrawal.expected s x y = .undetermined ∧
    cooperation.expected s x y z = (.undetermined, .undetermined) ∧
    credentials.expected s x y z = (.undetermined, .undetermined) ∧
    refusalFollowUp.expected s x y z = (.undetermined, .undetermined) ∧
    coordination.expected s x y = (.undetermined, .undetermined, .undetermined) := by
  simp [planFollowUp, suppression, withdrawal, cooperation, credentials, refusalFollowUp, coordination, h, Ne]

-- 已出示证件不替代依法履职的独立认定。
theorem credentials_alone_insufficient (x y : FactStatus) :
    credentials.expected .established .established .established .established =
      (.established, .established) ∧
    cooperation.expected .established .undetermined x y = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl⟩

example : refusalFollowUp.expected .established .established .established .negated =
    (.established, .negated) := by decide

-- 按原文顺序同时核对主引文和全部辅助依据的位置。
example :
    [planFollowUp.reading,
     suppression.reading,
     withdrawal.reading,
     cooperation.reading,
     credentials.reading,
     refusalFollowUp.reading,
     coordination.reading].map
      (fun r =>
        let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
        (loc r.source, r.supporting.map fun e => loc e.source)) =
    [((62, "2"), []), ((63, "1"), []), ((63, "1"), []), ((66, "1"), []), ((67, "2"), []), ((68, "1"), []), ((69, "1"), [])] := by rfl

end CnLaw.Semantics.SafetyInspection.FieldDuties
