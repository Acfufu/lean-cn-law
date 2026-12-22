import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国公路法》公路使用与监督检查
2017-11-05 施行文本。第51、53至55条查行为及后续义务，第71条第3款和
第72条查人员履职与所属机关的监督、纠正和处理。
https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml

每次核同一事件、同一候选主体。未查明或证据冲突的单项事实填未定。
主体类别只是待核选项，身份不符或不明时不对该人作结论。未触发不推出免责。
-/

namespace CnLaw.Semantics.HighwayInspection
open CnLaw CnLaw.Organization

/-- 制造厂以外的其他单位也在试车禁令主体范围内。 -/
@[legal_model, legal_non_action] inductive TestUnit where
  | manufacturer | otherUnit
  deriving DecidableEq, Repr

@[legal_model] def testUnits : LegalModel (List TestUnit) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 51 "1" "机动车制造厂和其他单位"
     methods := [.literal]
     conclusion := "制造厂以外的其他单位也在试车禁令主体范围内。"
     scopeNote := "仅列主体类别，具体身份另核。" },
   [.manufacturer, .otherUnit]⟩

@[legal_model] def testUnitsTerms : LegalModel.EnumerationMapping testUnits :=
  { entries := [("机动车制造厂", [.manufacturer]), ("其他单位", [.otherUnit])] }

/-- 先核公路用途，再核所选单位是否受本条禁止。 -/
@[legal_model] def brakeTest :
    LegalModel (TestUnit → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 51 "1"
       "机动车制造厂和其他单位不得将公路作为检验机动车制动性能的试车场地。"
     methods := [.literal]
     conclusion := "公路被用作试车场地且为检验机动车制动性能时，两类单位均受禁止。"
     scopeNote := "单纯行车制动不当然是试车，不判个人责任。"
     externalFacts := ["所选单位身份、把公路作为试车场地、试车的制动性能检验目的。"] },
   fun unit verified roadTest brake =>
     let use := roadTest.and brake
     (use, if unit ∈ testUnits.expected ∧ verified = .established then use else .undetermined)⟩

theorem highway_brake_scope (u : TestUnit) (v r b : FactStatus) :
    brakeTest.expected u v r b =
      let use : FactStatus := if r = .negated ∨ b = .negated then .negated
        else if r = .established ∧ b = .established then .established else .undetermined
      (use, if v = .established then use else .undetermined) := by
  cases u <;> cases v <;> cases r <;> cases b <;> decide

/-- 三项依次表示义务触发、第一项履行欠缺、第二项履行欠缺。
欠缺须先有义务，并查明对应履行事实为否。 -/
@[legal_model] structure DualDuty where
  due : FactStatus
  firstMissing : FactStatus
  secondMissing : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def assess (trigger first second : FactStatus) : DualDuty :=
  ⟨trigger, trigger.and first.not, trigger.and second.not⟩

/-- 公路损坏是客观条件。对责任者分别查及时报告和接受现场调查。 -/
@[legal_model] def damageResponse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → DualDuty) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 53 "1"
       "造成公路损坏的，责任者应当及时报告公路管理机构，并接受公路管理机构的现场调查。"
     methods := [.literal]
     conclusion := "并列义务共用损坏条件，已报告仍须接受现场调查。"
     scopeNote := "无调查机会时不得径记拒绝，及时性不折算成小时。"
     externalFacts := ["就所查行为核定的责任主体身份（不预设损害结果）、公路损坏、及时向公路管理机构报告、接受该机构现场调查。"] },
   fun responsible damage report cooperate =>
     if responsible = .established then assess damage report cooperate
     else ⟨.undetermined, .undetermined, .undetermined⟩⟩

theorem highway_damage_response (d r c : FactStatus) :
    damageResponse.expected .established d r c =
      ⟨d, if d = .negated ∨ r = .established then .negated
          else if d = .established ∧ r = .negated then .established else .undetermined,
          if d = .negated ∨ c = .established then .negated
          else if d = .established ∧ c = .negated then .established else .undetermined⟩ := by
  cases d <;> cases r <;> cases c <;> decide

theorem highway_responsibility_unverified (v d r c : FactStatus) (h : v ≠ .established) :
    damageResponse.expected v d r c = ⟨.undetermined, .undetermined, .undetermined⟩ := by
  cases v <;> first | contradiction | rfl

/-- 设置标志的主体包括单位和个人。 -/
@[legal_model, legal_non_action] inductive SignSetter where
  | unit | individual
  deriving DecidableEq, Repr

@[legal_model] def signSetters : LegalModel (List SignSetter) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 54 "1" "任何单位和个人"
     methods := [.literal]
     conclusion := "设置标志的主体包括单位和个人。"
     scopeNote := "仅列主体类别，具体身份另核。" },
   [.unit, .individual]⟩

@[legal_model] def signSettersTerms : LegalModel.EnumerationMapping signSetters :=
  { entries := [("单位", [.unit]), ("个人", [.individual])] }

/-- 核设置行为范围与未经批准的禁令。批准须对应本次设置。 -/
@[legal_model] def roadsideSign :
    LegalModel (SignSetter → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 54 "1"
       "任何单位和个人未经县级以上地方人民政府交通主管部门批准，不得在公路用地范围内设置公路标志以外的其他标志。"
     methods := [.literal]
     conclusion := "用地内设置非公路标志才查未批禁令。县级以上含县级，批准机关限相应地方人民政府交通主管部门。"
     scopeNote := "不判断其他手续或标志本身是否合法。"
     externalFacts := ["主体身份、在公路用地内设置标志、所设为公路标志、设置时县级及高于县级的有权地方人民政府交通主管部门各自有无批准。"] },
   fun actor verified inside highwaySign county higher =>
     let approved := county.or higher
     let covered := inside.and highwaySign.not
     (covered, if actor ∈ signSetters.expected ∧ verified = .established then
       covered.and approved.not else .undetermined)⟩

theorem highway_sign_prohibition (a : SignSetter) (i s p q : FactStatus) :
    (roadsideSign.expected a .established i s p q).2 =
      if i = .negated ∨ s = .established ∨ p = .established ∨ q = .established then .negated
      else if i = .established ∧ s = .negated ∧ p = .negated ∧ q = .negated then .established
      else .undetermined := by
  cases a <;> cases i <;> cases s <;> cases p <;> cases q <;> decide

theorem highway_sign_scope (a : SignSetter) (v i s p q : FactStatus) :
    (roadsideSign.expected a v i s p q).1 =
      (if i = .negated ∨ s = .established then .negated
       else if i = .established ∧ s = .negated then .established else .undetermined) ∧
    (v ≠ .established → (roadsideSign.expected a v i s p q).2 = .undetermined) := by
  constructor
  · change i.and s.not = _
    cases i <;> cases s <;> decide
  · intro h
    simp [roadsideSign, h]

/-- 对同一增设平面交叉道口项目，分别查批准和按标准建设。 -/
@[legal_model] def newCrossing : LegalModel (FactStatus → FactStatus → FactStatus → DualDuty) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 55 "1"
       "在公路上增设平面交叉道口，必须按照国家有关规定经过批准，并按照国家规定的技术标准建设。"
     methods := [.literal]
     conclusion := "批准与技术标准并列，欠缺批准不消除技术要求。"
     scopeNote := "只查项目，不指定审批机关或推定审批顺序。"
     externalFacts := ["在公路上增设平面交叉道口、按国家有关规定经过批准、按国家规定的技术标准建设。"] },
   assess⟩

theorem highway_crossing_requirements (n p t : FactStatus) :
    newCrossing.expected n p t =
      ⟨n, if n = .negated ∨ p = .established then .negated
          else if n = .established ∧ p = .negated then .established else .undetermined,
          if n = .negated ∨ t = .established then .negated
          else if n = .established ∧ t = .negated then .established else .undetermined⟩ := by
  cases n <;> cases p <;> cases t <;> decide

/-- 以同一次公务为单位。分别查佩戴标志与持证上岗。 -/
@[legal_model] def inspectorDuty :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → DualDuty) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 71 "3"
       "公路监督检查人员执行公务，应当佩戴标志，持证上岗。"
     methods := [.literal]
     conclusion := "执行公务触发两项要求，佩戴标志不能代替持证。"
     scopeNote := "不据此推定检查整体违法或可以阻挠检查。"
     externalFacts := ["公路监督检查人员身份、执行公务、佩戴标志、持证上岗。"] },
   fun inspector onDuty badge credentials =>
     if inspector = .established then assess onDuty badge credentials
     else ⟨.undetermined, .undetermined, .undetermined⟩⟩

theorem highway_inspector_credentials (d b c : FactStatus) :
    inspectorDuty.expected .established d b c =
      ⟨d, if d = .negated ∨ b = .established then .negated
          else if d = .established ∧ b = .negated then .established else .undetermined,
          if d = .negated ∨ c = .established then .negated
          else if d = .established ∧ c = .negated then .established else .undetermined⟩ := by
  cases d <;> cases b <;> cases c <;> decide

theorem highway_inspector_unverified (v d b c : FactStatus) (h : v ≠ .established) :
    inspectorDuty.expected v d b c = ⟨.undetermined, .undetermined, .undetermined⟩ := by
  cases v <;> first | contradiction | rfl

/-- 两类机关分别对所属公路监督检查人员履行监督职责。 -/
@[legal_model, legal_non_action] inductive Supervisor where
  | transport | administration
  deriving DecidableEq, Repr

@[legal_model] def supervisors : LegalModel (List Supervisor) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 72 "1" "交通主管部门、公路管理机构"
     methods := [.literal]
     conclusion := "两类机关分别对所属公路监督检查人员履行监督职责。"
     scopeNote := "仅列主体类别，具体身份另核。" },
   [.transport, .administration]⟩

@[legal_model] def supervisorsTerms : LegalModel.EnumerationMapping supervisors :=
  { entries := [("交通主管部门", [.transport]), ("公路管理机构", [.administration])] }

/-- 对同一所属人员，首项查执法行为监督义务，后项查违法后的纠正与处理。
所属关系由机关类别和具体人员共同确定，违法行为须独立核定。 -/
@[legal_model] def inspectorOversight :
    LegalModel (Supervisor → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × DualDuty) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 72 "1"
       "交通主管部门、公路管理机构应当加强对所属公路监督检查人员的管理和教育，要求公路监督检查人员熟悉国家有关法律和规定，公正廉洁，热情服务，秉公执法，对公路监督检查人员的执法行为应当加强监督检查，对其违法行为应当及时纠正，依法处理。"
     methods := [.literal]
     conclusion := "监督执法行为无须先证明违法。违法行为触发及时纠正与依法处理两项要求。"
     scopeNote := "只核后两分句。执法行为与违法行为各自取证，不限定违法必须发生在某次执法中。"
     externalFacts := ["法定机关与所属检查人员关系、执法行为、违法行为、及时纠正、依法处理。"] },
   fun body affiliated enforcement unlawful corrected handled =>
     if body ∈ supervisors.expected ∧ affiliated = .established then
       (enforcement, assess unlawful corrected handled)
     else (.undetermined, ⟨.undetermined, .undetermined, .undetermined⟩)⟩

theorem highway_oversight_duties (a : Supervisor) (e u c h : FactStatus) :
    inspectorOversight.expected a .established e u c h =
      (e, ⟨u, if u = .negated ∨ c = .established then .negated
              else if u = .established ∧ c = .negated then .established else .undetermined,
              if u = .negated ∨ h = .established then .negated
              else if u = .established ∧ h = .negated then .established else .undetermined⟩) := by
  cases a <;> cases u <;> cases c <;> cases h <;> rfl

theorem highway_oversight_affiliation (a : Supervisor) (v e u c h : FactStatus)
    (hv : v ≠ .established) :
    inspectorOversight.expected a v e u c h =
      (.undetermined, ⟨.undetermined, .undetermined, .undetermined⟩) := by
  cases v <;> first | contradiction | cases a <;> rfl

/-- 即使持证欠缺已明，仍须另核违法事实，不能跳过执法监督或直接判定处理义务。 -/
theorem highway_credentials_and_oversight (a : Supervisor) (b c h : FactStatus) :
    (inspectorDuty.expected .established .established b .negated).secondMissing = .established ∧
    (inspectorOversight.expected a .established .established .undetermined c h).1 = .established ∧
    (inspectorOversight.expected a .established .established .undetermined c h).2.due =
      .undetermined := by
  cases a <;> exact ⟨rfl, rfl, rfl⟩

example (a : SignSetter) :
    (roadsideSign.expected a .established .established .negated .established .undetermined).2 =
      .negated := by cases a <;> rfl

example : newCrossing.expected .established .negated .established =
    ⟨.established, .established, .negated⟩ := rfl

example : damageResponse.expected .established .established .established .undetermined =
    ⟨.established, .negated, .undetermined⟩ := rfl

-- 逐个锁定主引与全部辅引位置。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [testUnits.reading, brakeTest.reading, damageResponse.reading, signSetters.reading,
     roadsideSign.reading, newCrossing.reading, inspectorDuty.reading, supervisors.reading,
     inspectorOversight.reading].map (fun r =>
       (loc r.source, r.supporting.map (fun s => loc s.source))) =
      [((51,"1"), []), ((51,"1"), []), ((53,"1"), []), ((54,"1"), []),
       ((54,"1"), []), ((55,"1"), []), ((71,"3"), []), ((72,"1"), []), ((72,"1"), [])] := rfl

end CnLaw.Semantics.HighwayInspection
