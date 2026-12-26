import CnLaw.Semantics.Economic.Metrology.ProductionControl
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 计量监督与处罚决定机关
《中华人民共和国计量法》第4、18、19、29、30条，2018-10-26 第五次修正施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_53e03a5515914e73a65e2f370907271e.html
按同一事项、机关、检查和相对人核对。身份未明或证据冲突时填未定。
-/

namespace CnLaw.Semantics.Economic.Metrology.Supervision
open CnLaw CnLaw.Organization FactStatus

/-- 前三类均指相应政府计量行政部门。其他机关包括不具有该身份的同级部门。 -/
@[legal_model, legal_non_action] inductive Department where
  | central | higherLocal | county | belowCounty | other | unknown
  deriving DecidableEq, Repr

/-- 逐项判断，同一对象可以兼有多种活动。末项保留“等”的开放范围。 -/
@[legal_model] structure Activity where
  manufacture : FactStatus
  repair : FactStatus
  sale : FactStatus
  importation : FactStatus
  use : FactStatus
  verification : FactStatus
  otherRelated : FactStatus

/-- 已知两档以外与尚不能分档分开。 -/
@[legal_model, legal_non_action] inductive Circumstances where
  | serious | minor | other | unresolved
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Route where
  | criminalReference | discipline | unlisted | outside | pending
  deriving DecidableEq, Repr

/-- underThisLaw 专指本法规定的行政处罚。 -/
@[legal_model, legal_non_action] inductive Measure where
  | underThisLaw | personnelDiscipline | other | unclassified
  deriving DecidableEq, Repr

attribute [legal_auxiliary "低于县级，作为法定层级下界的反例"] Department.belowCounty
attribute [legal_auxiliary "已核明不属所列计量行政部门"] Department.other
attribute [legal_auxiliary "机关身份或层级尚待核实"] Department.unknown
attribute [legal_auxiliary "已排除严重与轻微两档，不增设法定情节"] Circumstances.other
attribute [legal_auxiliary "情节尚待认定"] Circumstances.unresolved
attribute [legal_auxiliary "无匹配的明列情节，未推导法律后果"] Route.unlisted
attribute [legal_auxiliary "身份或违法失职条件被排除"] Route.outside
attribute [legal_auxiliary "分流所需事实待核"] Route.pending
attribute [legal_auxiliary "已核明不属于本专题的两类措施"] Measure.other
attribute [legal_auxiliary "措施性质待核"] Measure.unclassified

@[legal_model] def national : LegalModel (Department → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 4 "1"
      "国务院计量行政部门对全国计量工作实施统一监督管理。")
    "全国统一监督管理由国务院计量行政部门实施。"
    "只识别全国主管机关。"
    (fun d => match d with
      | .central => .established
      | .unknown => .undetermined
      | _ => .negated)
    (externalFacts := ["机关法定身份与层级"])

@[legal_model] def localScope : LegalModel (Department → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 4 "2"
      "县级以上地方人民政府计量行政部门对本行政区域内的计量工作实施监督管理。")
    "地方监督要求县级以上且事项位于本行政区域。"
    "区域归属单独核实。不处理特别管辖。"
    (fun d inside => match d with
      | .county | .higherLocal => inside
      | .unknown => FactStatus.undetermined.and inside
      | _ => .negated)
    (externalFacts := ["机关身份、层级及本区域归属"])

@[legal_model] def inspection : LegalModel (Department → Activity → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 18 "1"
      "县级以上人民政府计量行政部门应当依法对制造、修理、销售、进口和使用计量器具，以及计量检定等相关计量活动进行监督检查。")
    "县级以上计量行政部门对列举及其他相关计量活动负有依法检查职责。"
    "只查层级和活动范围。其他活动关联性另核，不认定某次检查合法。"
    (fun d a =>
      let level := match d with
        | .central | .county | .higherLocal => FactStatus.established
        | .unknown => .undetermined
        | _ => .negated
      level.and (a.manufacture.or (a.repair.or (a.sale.or (a.importation.or
        (a.use.or (a.verification.or a.otherRelated)))))))
    (externalFacts := ["机关身份、层级及逐项活动事实"])

@[legal_model] def resistance : LegalModel (Department → Activity → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 18 "1"
      "有关单位和个人不得拒绝、阻挠。")
    "对依法实施的监督检查，有关单位或个人拒绝或阻挠任一成立即触及禁止。"
    "检查合法性含个案权限和程序，须另核。否定只排除本路径，不推出拒绝权或处罚。"
    (fun d a lawful concerned refusal obstruction =>
      (inspection.expected d a).and (lawful.and (concerned.and (refusal.or obstruction))))
    (externalFacts := ["机关、活动、检查合法性、相对人关联、拒绝及阻挠事实"])

@[legal_model] def appointment : LegalModel (Department → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 19 "1"
      "县级以上人民政府计量行政部门，根据需要设置计量监督员。")
    "县级以上计量行政部门按需要设置计量监督员。"
    "只查设员依据，需要由外部审查，不推定已设员。"
    (fun d need => match d with
      | .central | .county | .higherLocal => need
      | .unknown => FactStatus.undetermined.and need
      | _ => .negated)
    (externalFacts := ["机关层级与设员需要"])

@[legal_model] def management : LegalModel (Department → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 19 "1"
      "计量监督员管理办法，由国务院计量行政部门制定。")
    "计量监督员管理办法由国务院计量行政部门制定。"
    "只核制定主体，不判断办法内容。"
    (fun d => match d with
      | .central => .established
      | .unknown => .undetermined
      | _ => .negated)
    (externalFacts := ["制定机关身份"])

@[legal_model] def accountability : LegalModel (FactStatus → FactStatus → Circumstances → Route) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 29 "1"
      "计量监督人员违法失职，情节严重的，依照刑法有关规定追究刑事责任；情节轻微的，给予行政处分。")
    "监督人员违法失职，严重转引刑法，轻微给予行政处分。"
    "身份、违法失职与情节分别外核。未列情节不补档，不判犯罪。"
    (fun personnel breach degree => match personnel.and breach with
      | .negated => .outside
      | .undetermined => .pending
      | .established => match degree with
        | .serious => .criminalReference
        | .minor => .discipline
        | .other => .unlisted
        | .unresolved => .pending)
    (externalFacts := ["监督人员身份、违法失职、情节认定"])

@[legal_model] def decision : LegalModel (Department → Measure → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_05_005", "2018-10-26"⟩ 30 "1"
      "本法规定的行政处罚，由县级以上地方人民政府计量行政部门决定。")
    "本法行政处罚的决定机关限县级以上地方计量行政部门。"
    "仅查机关类别和措施性质，不判地域、处罚事由、幅度和具体案件管辖。"
    (fun d m =>
      let localLevel := match d with
        | .county | .higherLocal => FactStatus.established
        | .unknown => .undetermined
        | _ => .negated
      localLevel.and (match m with
        | .underThisLaw => .established
        | .unclassified => .undetermined
        | _ => .negated))
    (externalFacts := ["机关身份、层级与措施性质"])

/-- 只沿第4条第2款的一般地方权限核对。其余合法性条件不再重复输入地域。 -/
@[legal_model] def localResistance :
    LegalModel (Department → Activity → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus) :=
  resistance.withRelatedSources
    [(localScope.reading.source, "地方监督的层级和地域范围"),
     (inspection.reading.source, "依法监督检查的活动范围")]
    (fun d a inside otherwiseLawful concerned refusal obstruction =>
      resistance.expected d a ((localScope.expected d inside).and otherwiseLawful)
        concerned refusal obstruction)
    (conclusion := "同次地方检查须兼核本地权限、活动范围、其他合法性条件及有关相对人的拒阻。")
    (scopeNote := "限一般地域权限，不覆盖跨区协作或特别授权。")

@[legal_model] def nationalOffice : LegalModel (List Department) :=
  national.withExpected [.central]

@[legal_model] def nationalOfficeTerms : LegalModel.EnumerationMapping nationalOffice :=
  nationalOffice.mapSingleExplicit "国务院计量行政部门" [.central]

@[legal_model] def localOffices : LegalModel (List Department) :=
  localScope.withExpected [.county, .higherLocal]
    (conclusion := "县级以上包括县级和高于县级的地方人民政府计量行政部门。")

@[legal_model] def localOfficeTerms : LegalModel.EnumerationMapping localOffices :=
  localOffices.mapSingleExplicit "县级以上地方人民政府计量行政部门" [.county, .higherLocal]

/-- 同一分句绑定情节及其后果，防止两档错配。 -/
@[legal_model] def routes : LegalModel (List (Circumstances × Route)) :=
  accountability.withExpected [(.serious, .criminalReference), (.minor, .discipline)]

@[legal_model] def routeTerms : LegalModel.EnumerationMapping routes :=
  { entries := [("情节严重的，依照刑法有关规定追究刑事责任", [(.serious, .criminalReference)]),
                ("情节轻微的，给予行政处分", [(.minor, .discipline)])] }

@[legal_model] def measures : LegalModel (List Measure) :=
  decision.withRelatedSources [(accountability.reading.source, "轻微违法失职的处分")]
    [.underThisLaw, .personnelDiscipline]
    (conclusion := "区分第30条的行政处罚和第29条的行政处分。")

@[legal_model] def measureTerms : LegalModel.EnumerationMapping measures :=
  { entries := [("本法规定的行政处罚", [.underThisLaw]), ("行政处分", [.personnelDiscipline])] }

theorem supervision_iff (d : Department) (inside : FactStatus) :
    (national.expected d = .established ↔ d = .central) ∧
    (localScope.expected d inside = .established ↔
      (d = .county ∨ d = .higherLocal) ∧ inside = .established) := by
  cases d <;> cases inside <;> decide

theorem inspection_iff (d : Department) (a : Activity) :
    inspection.expected d a = .established ↔
      (d = .central ∨ d = .county ∨ d = .higherLocal) ∧
      (a.manufacture = .established ∨ a.repair = .established ∨
       a.sale = .established ∨ a.importation = .established ∨
       a.use = .established ∨ a.verification = .established ∨
       a.otherRelated = .established) := by
  cases d <;> simp [inspection, LegalModel.literal, and_eq_established_iff, or_eq_established_iff]

theorem resistance_iff (d : Department) (a : Activity) (lawful concerned r o : FactStatus) :
    resistance.expected d a lawful concerned r o = .established ↔
      inspection.expected d a = .established ∧ lawful = .established ∧
      concerned = .established ∧ (r = .established ∨ o = .established) := by
  simp only [resistance, LegalModel.literal, and_eq_established_iff, or_eq_established_iff]

theorem local_resistance_iff (d : Department) (a : Activity)
    (inside lawful concerned r o : FactStatus) :
    localResistance.expected d a inside lawful concerned r o = .established ↔
      inspection.expected d a = .established ∧
      (((d = .county ∨ d = .higherLocal) ∧ inside = .established) ∧ lawful = .established) ∧
      concerned = .established ∧ (r = .established ∨ o = .established) := by
  simp only [localResistance, LegalModel.withRelatedSources, resistance_iff,
    and_eq_established_iff, (supervision_iff d inside).2]

theorem import_locality (inside : FactStatus) :
    let imports : Activity :=
      ⟨.negated, .negated, .negated, .established, .negated, .negated, .negated⟩
    localResistance.expected .county imports inside .established .established
      .established .negated = inside := by
  cases inside <;> decide

theorem staffing_iff (d : Department) (need : FactStatus) :
    (appointment.expected d need = .established ↔
      (d = .central ∨ d = .county ∨ d = .higherLocal) ∧ need = .established) ∧
    (management.expected d = .established ↔ d = .central) := by
  cases d <;> cases need <;> decide

theorem responsibility_iff (p b : FactStatus) (c : Circumstances) :
    (accountability.expected p b c = .criminalReference ↔
      p = .established ∧ b = .established ∧ c = .serious) ∧
    (accountability.expected p b c = .discipline ↔
      p = .established ∧ b = .established ∧ c = .minor) := by
  cases p <;> cases b <;> cases c <;> decide

theorem decision_iff (d : Department) (m : Measure) :
    decision.expected d m = .established ↔
      (d = .county ∨ d = .higherLocal) ∧ m = .underThisLaw := by
  cases d <;> cases m <;> decide

/-- 已确认进口即使未销售也受查。中央主管机关并不因此成为本条处罚决定机关。 -/
theorem import_without_sale (a : Activity) (h : a.importation = .established) :
    inspection.expected .central a = .established ∧
    decision.expected .central .underThisLaw = .negated := by
  exact ⟨(inspection_iff _ _).2 ⟨Or.inl rfl, Or.inr (Or.inr (Or.inr (Or.inl h)))⟩, rfl⟩

theorem county_boundary :
    let a : Activity := ⟨.negated, .negated, .negated, .established, .negated, .negated, .negated⟩
    resistance.expected .county a .established .established .negated .established = .established ∧
    resistance.expected .county a .undetermined .established .established .negated = .undetermined ∧
    inspection.expected .belowCounty a = .negated ∧
    localScope.expected .county .negated = .negated ∧
    appointment.expected .county .undetermined = .undetermined ∧
    management.expected .county = .negated := by decide

theorem residual_activity (x : FactStatus) :
    inspection.expected .county
      ⟨.negated, .negated, .negated, .negated, .negated, .negated, x⟩ = x := by
  cases x <;> decide

theorem unresolved_misconduct :
    accountability.expected .established .undetermined .serious = .pending ∧
    accountability.expected .established .established .unresolved = .pending ∧
    accountability.expected .established .established .other = .unlisted ∧
    accountability.expected .negated .established .serious = .outside := by decide

theorem discipline_excluded (d : Department) :
    decision.expected d .personnelDiscipline = .negated := by
  cases d <;> decide

theorem decision_boundary :
    decision.expected .county .underThisLaw = .established ∧
    decision.expected .belowCounty .underThisLaw = .negated ∧
    decision.expected .other .underThisLaw = .negated ∧
    decision.expected .county .unclassified = .undetermined ∧
    decision.expected .unknown .underThisLaw = .undetermined := by decide

/-- 进口不合格器具且未制造、未修理，是否销售影响第24条路径，不改变第18条检查范围。 -/
theorem import_and_sale (sale : FactStatus) :
    let a : Activity := ⟨.negated, .negated, sale, .established, .negated, .negated, .negated⟩
    inspection.expected .county a = .established ∧
    ProductionControl.defectiveInstrument.expected
      ⟨⟨a.manufacture, a.repair⟩, a.sale⟩ .negated = sale := by
  cases sale <;> decide

theorem supervision_excluded (d : Department) (inside : FactStatus) :
    (national.expected d = .negated ↔ d ≠ .central ∧ d ≠ .unknown) ∧
    (localScope.expected d inside = .negated ↔
      d = .central ∨ d = .belowCounty ∨ d = .other ∨ inside = .negated) := by
  cases d <;> cases inside <;> decide

theorem inspection_excluded (d : Department) (a : Activity) :
    inspection.expected d a = .negated ↔
      d = .belowCounty ∨ d = .other ∨
      (a.manufacture = .negated ∧ a.repair = .negated ∧ a.sale = .negated ∧
       a.importation = .negated ∧ a.use = .negated ∧ a.verification = .negated ∧
       a.otherRelated = .negated) := by
  cases d <;> simp [inspection, LegalModel.literal, and_eq_negated_iff, or_eq_negated_iff]

theorem resistance_excluded (d : Department) (a : Activity) (lawful concerned r o : FactStatus) :
    resistance.expected d a lawful concerned r o = .negated ↔
      inspection.expected d a = .negated ∨ lawful = .negated ∨ concerned = .negated ∨
      (r = .negated ∧ o = .negated) := by
  simp only [resistance, LegalModel.literal, and_eq_negated_iff, or_eq_negated_iff]

theorem local_resistance_excluded (d : Department) (a : Activity)
    (inside lawful concerned r o : FactStatus) :
    localResistance.expected d a inside lawful concerned r o = .negated ↔
      inspection.expected d a = .negated ∨
      (localScope.expected d inside = .negated ∨ lawful = .negated) ∨
      concerned = .negated ∨ (r = .negated ∧ o = .negated) := by
  simp only [localResistance, LegalModel.withRelatedSources, resistance_excluded,
    and_eq_negated_iff]

theorem staffing_excluded (d : Department) (need : FactStatus) :
    (appointment.expected d need = .negated ↔
      d = .belowCounty ∨ d = .other ∨ need = .negated) ∧
    (management.expected d = .negated ↔ d ≠ .central ∧ d ≠ .unknown) := by
  cases d <;> cases need <;> decide

theorem responsibility_remainder (p b : FactStatus) (c : Circumstances) :
    (accountability.expected p b c = .outside ↔ p = .negated ∨ b = .negated) ∧
    (accountability.expected p b c = .unlisted ↔
      p = .established ∧ b = .established ∧ c = .other) ∧
    (accountability.expected p b c = .pending ↔
      p.and b = .undetermined ∨ (p.and b = .established ∧ c = .unresolved)) := by
  cases p <;> cases b <;> cases c <;> decide

theorem decision_excluded (d : Department) (m : Measure) :
    decision.expected d m = .negated ↔
      d = .central ∨ d = .belowCounty ∨ d = .other ∨
      m = .personnelDiscipline ∨ m = .other := by
  cases d <;> cases m <;> decide

@[legal_model, legal_non_action] inductive Clause where
  | national | localScope | inspection | resistance | appointment | management | accountability | decision
  deriving DecidableEq, Repr

@[legal_model] def nationalClause : LegalModel (List Clause) :=
  national.withExpected [.national]

@[legal_model] def nationalMapping : LegalModel.EnumerationMapping nationalClause :=
  nationalClause.mapSingleExplicit "国务院计量行政部门对全国计量工作实施统一监督管理" [.national]

@[norm_projection] def nationalProjection : LegalModel.EnumerationProjection nationalClause :=
  nationalMapping.statement .authority "国务院计量行政部门"
    (decode := nationalMapping.decodeWrapped "国务院计量行政部门")
    (territorialScope := some "全国")

@[legal_model] def localScopeClause : LegalModel (List Clause) :=
  localScope.withExpected [.localScope]

@[legal_model] def localScopeMapping : LegalModel.EnumerationMapping localScopeClause :=
  localScopeClause.mapSingleExplicit "县级以上地方人民政府计量行政部门对本行政区域内的计量工作实施监督管理" [.localScope]

@[norm_projection] def localScopeProjection : LegalModel.EnumerationProjection localScopeClause :=
  localScopeMapping.statement .authority "县级以上地方人民政府计量行政部门"
    (decode := localScopeMapping.decodeWrapped "县级以上地方人民政府计量行政部门")
    (territorialScope := some "本行政区域内")

@[legal_model] def inspectionClause : LegalModel (List Clause) :=
  inspection.withExpected [.inspection]

@[legal_model] def inspectionMapping : LegalModel.EnumerationMapping inspectionClause :=
  inspectionClause.mapSingleExplicit "县级以上人民政府计量行政部门应当依法对制造、修理、销售、进口和使用计量器具，以及计量检定等相关计量活动进行监督检查" [.inspection]

@[norm_projection] def inspectionProjection : LegalModel.EnumerationProjection inspectionClause :=
  inspectionMapping.statement .duty "县级以上人民政府计量行政部门"
    (decode := inspectionMapping.decodeWrapped "县级以上人民政府计量行政部门")

@[legal_model] def resistanceClause : LegalModel (List Clause) :=
  resistance.withExpected [.resistance]

@[legal_model] def resistanceMapping : LegalModel.EnumerationMapping resistanceClause :=
  resistanceClause.mapSingleExplicit "有关单位和个人不得拒绝、阻挠" [.resistance]

@[norm_projection] def resistanceProjection : LegalModel.EnumerationProjection resistanceClause :=
  resistanceMapping.statement .prohibition "有关单位和个人"
    (decode := resistanceMapping.decodeExact
      "不得拒绝、阻挠监督检查"
      "有关单位和个人不得拒绝、阻挠")

@[legal_model] def appointmentClause : LegalModel (List Clause) :=
  appointment.withExpected [.appointment]

@[legal_model] def appointmentMapping : LegalModel.EnumerationMapping appointmentClause :=
  appointmentClause.mapSingleExplicit "县级以上人民政府计量行政部门，根据需要设置计量监督员" [.appointment]

@[norm_projection] def appointmentProjection : LegalModel.EnumerationProjection appointmentClause :=
  appointmentMapping.statement .authority "县级以上人民政府计量行政部门"
    (decode := appointmentMapping.decodeExact
      "根据需要设置计量监督员"
      "县级以上人民政府计量行政部门，根据需要设置计量监督员")
    (prerequisites := ["根据需要"])

@[legal_model] def managementClause : LegalModel (List Clause) :=
  management.withExpected [.management]

@[legal_model] def managementMapping : LegalModel.EnumerationMapping managementClause :=
  managementClause.mapSingleExplicit "计量监督员管理办法，由国务院计量行政部门制定" [.management]

@[norm_projection] def managementProjection : LegalModel.EnumerationProjection managementClause :=
  managementMapping.statement .authority "国务院计量行政部门"
    (decode := managementMapping.decodeExact
      "制定计量监督员管理办法"
      "计量监督员管理办法，由国务院计量行政部门制定")

@[legal_model] def accountabilityClause : LegalModel (List Clause) :=
  accountability.withExpected [.accountability]

@[legal_model] def accountabilityMapping : LegalModel.EnumerationMapping accountabilityClause :=
  accountabilityClause.mapSingleExplicit "计量监督人员违法失职，情节严重的，依照刑法有关规定追究刑事责任；情节轻微的，给予行政处分" [.accountability]

@[norm_projection] def accountabilityProjection : LegalModel.EnumerationProjection accountabilityClause :=
  accountabilityMapping.statement .penalty "计量监督人员"
    (decode := accountabilityMapping.decodeExact
      "情节严重的，依照刑法有关规定追究刑事责任；情节轻微的，给予行政处分"
      "计量监督人员违法失职，情节严重的，依照刑法有关规定追究刑事责任；情节轻微的，给予行政处分")
    (prerequisites := ["违法失职"])

@[legal_model] def decisionClause : LegalModel (List Clause) :=
  decision.withExpected [.decision]

@[legal_model] def decisionMapping : LegalModel.EnumerationMapping decisionClause :=
  decisionClause.mapSingleExplicit "本法规定的行政处罚，由县级以上地方人民政府计量行政部门决定" [.decision]

@[norm_projection] def decisionProjection : LegalModel.EnumerationProjection decisionClause :=
  decisionMapping.statement .authority "县级以上地方人民政府计量行政部门"
    (decode := decisionMapping.decodeExact
      "决定本法规定的行政处罚"
      "本法规定的行政处罚，由县级以上地方人民政府计量行政部门决定")

end CnLaw.Semantics.Economic.Metrology.Supervision
