import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国核安全法》营运单位与供应单位的责任及安全保障
2017-09-01 通过，2018-01-01 施行。https://www.mee.gov.cn/ywgz/fgbz/fl/202110/t20211028_958223.shtml

第5、9、10条先核同一单位的不同身份。第12、15、16条分别核安全保卫、
运行能力、纵深防御及定期评价。按同一设施和考察期间取证，事实有争议时
该项填未定。仅核所列要求，不判断许可、处罚或赔偿责任。
-/

namespace CnLaw.Semantics.NuclearSafety.OperatorDuties
open CnLaw CnLaw.Organization

@[legal_auxiliary "通用的三值析取成立条件"]
private theorem eitherYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "通用的三值合取否定条件"]
private theorem eitherNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "按已确认的适用域汇总任意三值列表"]
private def checkAll (scope : FactStatus) (xs : List FactStatus) : FactStatus :=
  if scope = .established then FactStatus.all xs else .undetermined

@[legal_auxiliary "三值列表汇总的肯定与否定条件"]
private theorem checkSpec (s : FactStatus) (xs : List FactStatus) :
    (checkAll s xs = .established ↔ s = .established ∧ ∀ x ∈ xs, x = .established) ∧
    (checkAll s xs = .negated ↔ s = .established ∧ .negated ∈ xs) := by
  have h : FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    induction xs with
    | nil => decide
    | cons x xs ih => simp only [FactStatus.all, eitherNo, ih, List.mem_cons, eq_comm (a := x)]
  cases s <;> simp [checkAll, FactStatus.all_eq_established_iff, h]

@[legal_model, legal_non_action] inductive Supply where
  | equipment | engineering | services
  deriving DecidableEq, Repr

@[legal_model] def supplies : LegalModel (List Supply) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 5 "2"
       "设备、工程以及服务等"
     methods := [.literal]
     conclusion := "三类供给均可单独成立，等字所及其他供给另核。"
     scopeNote := "仅列本款明示类别。" },
   [.equipment, .engineering, .services]⟩

@[legal_model] def suppliesMapping : LegalModel.EnumerationMapping supplies :=
  { entries := [("设备", [.equipment]), ("工程", [.engineering]), ("服务", [.services])] }

/-- 各项均指单位向核设施营运单位供给。其他供给须另核是否属于“等”。 -/
@[legal_model] structure Roles where
  operator : FactStatus
  provides : Supply → FactStatus
  otherSupply : FactStatus

/-- 两个分量分别标出全面责任和相应责任的主体依据，允许兼具身份。 -/
@[legal_model] def responsibility : LegalModel (Roles → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 5 "1"
         "核设施营运单位对核安全负全面责任。"
     supporting := [⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 5 "2"
         "为核设施营运单位提供设备、工程以及服务等的单位，应当负相应责任。", .relatedProvision, "供应单位另负相应责任。"⟩]
     methods := [.literal]
     conclusion := "全面责任随营运身份确定，任一供给关系成立即可确定相应责任的主体。"
     scopeNote := "否定只表示该身份依据不成立，不判断免责或责任份额。"
     externalFacts := ["营运单位身份及各项供给关系，包括其他供给的法律归类。"] },
   fun r => (r.operator, supplies.expected.foldr (fun x acc => (r.provides x).or acc) r.otherSupply)⟩

theorem nuclear_responsibility_routes (r : Roles) :
    (responsibility.expected r).1 = r.operator ∧
    ((responsibility.expected r).2 = .established ↔
      r.provides .equipment = .established ∨ r.provides .engineering = .established ∨
      r.provides .services = .established ∨ r.otherSupply = .established) ∧
    ((responsibility.expected r).2 = .negated ↔
      r.provides .equipment = .negated ∧ r.provides .engineering = .negated ∧
      r.provides .services = .negated ∧ r.otherSupply = .negated) := by
  simp [responsibility, supplies, eitherYes, FactStatus.or_eq_negated_iff]

@[legal_model, legal_non_action] inductive Domain where
  | production | business | research | management
  deriving DecidableEq, Repr

@[legal_model] def domains : LegalModel (List Domain) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 9 "3"
       "生产、经营、科研和管理的各个环节"
     methods := [.literal]
     conclusion := "四个领域均核其各个适用环节。"
     scopeNote := "仅列本款明示类别。" },
   [.production, .business, .research, .management]⟩

@[legal_model] def domainsMapping : LegalModel.EnumerationMapping domains :=
  { entries := [("生产", [.production]), ("经营", [.business]), ("科研", [.research]), ("管理", [.management])] }

/-- 各领域取其全部适用环节的核查结果，范围未明时不能据缺少记录填已满足。 -/
@[legal_model] structure Culture where
  cultivationAndBuilding : FactStatus
  integrated : Domain → FactStatus

@[legal_model] def culture : LegalModel (Roles → Culture → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 9 "3"
         "核设施营运单位和为其提供设备、工程以及服务等的单位应当积极培育和建设核安全文化，将核安全文化融入生产、经营、科研和管理的各个环节。"
     supporting := [⟨responsibility.reading.source, .relatedProvision, "同一营运身份。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 5 "2"
         "为核设施营运单位提供设备、工程以及服务等的单位，应当负相应责任。", .relatedProvision, "同一供给关系。"⟩]
     methods := [.literal, .systematic]
     conclusion := "任一类单位均须积极培育和建设，并在各领域全部适用环节融入核安全文化。"
     scopeNote := "仅评价本款履行，主体不符或待核时不作评价。"
     externalFacts := ["主体身份、积极培育和建设情况、各领域融入情况。"] },
   fun r c =>
     let (o, p) := responsibility.expected r
     checkAll (o.or p) (c.cultivationAndBuilding :: domains.expected.map c.integrated)⟩

theorem nuclear_culture_all_stages (r : Roles) (c : Culture) :
    let applies := r.operator = .established ∨ (responsibility.expected r).2 = .established
    (culture.expected r c = .established ↔ applies ∧ c.cultivationAndBuilding = .established ∧
      c.integrated .production = .established ∧ c.integrated .business = .established ∧ c.integrated .research = .established ∧
      c.integrated .management = .established) ∧
    (culture.expected r c = .negated ↔ applies ∧
      (.negated = c.cultivationAndBuilding ∨ .negated = c.integrated .production ∨ .negated = c.integrated .business ∨
       .negated = c.integrated .research ∨ .negated = c.integrated .management)) := by
  simp [culture, domains, (checkSpec _ _).1, (checkSpec _ _).2, eitherYes, responsibility]

/-- additional 覆盖有关科研机构及其他经核实属于本款的单位。 -/
@[legal_model] def technology :
    LegalModel (Roles → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 10 "3"
         "核设施营运单位和为其提供设备、工程以及服务等的单位、与核安全有关的科研机构等单位，应当持续开发先进、可靠的核安全技术，充分利用先进的科学技术成果，提高核安全水平。"
     supporting := [⟨responsibility.reading.source, .relatedProvision, "营运身份。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 5 "2"
         "为核设施营运单位提供设备、工程以及服务等的单位，应当负相应责任。", .relatedProvision, "供给关系。"⟩]
     methods := [.literal, .systematic]
     conclusion := "主体还包括有关科研机构等单位，持续开发与充分利用均须核实。"
     scopeNote := "只核两项行为，不推定核安全水平实际提高。"
     externalFacts := ["另属与核安全有关的科研机构等单位、持续开发先进可靠技术、充分利用先进科技成果。"] },
   fun r additional develop useResults =>
     let (o, p) := responsibility.expected r
     checkAll (o.or (p.or additional)) [develop, useResults]⟩

theorem nuclear_technology_two_tasks (r : Roles) (a d u : FactStatus) :
    let applies := r.operator = .established ∨
      (responsibility.expected r).2 = .established ∨ a = .established
    (technology.expected r a d u = .established ↔ applies ∧ d = .established ∧ u = .established) ∧
    (technology.expected r a d u = .negated ↔ applies ∧ (.negated = d ∨ .negated = u)) := by
  simp [technology, (checkSpec _ _).1, (checkSpec _ _).2, eitherYes, responsibility]

/-- 仅凭科研机构身份可以评价技术行为，不能据此评价第9条第3款履行。 -/
theorem nuclear_research_only (c : Culture) (d u : FactStatus) :
    let r : Roles := ⟨.negated, fun _ => .negated, .negated⟩
    culture.expected r c = .undetermined ∧ technology.expected r .established d u = d.and u := by
  cases d <;> cases u <;> exact ⟨rfl, rfl⟩

/-- 分别核查保卫制度的建立、完善及保卫措施的采取。 -/
@[legal_model] def protection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 12 "2"
         "核设施营运单位应当建立和完善安全保卫制度，采取安全保卫措施，防范对核设施、核材料的破坏、损害和盗窃。"
     methods := [.literal]
     conclusion := "制度建设与实际措施并列，不能以制度替代措施。"
     scopeNote := "核对防范核设施、核材料遭破坏、损害和盗窃的行为，不推断风险消失。"
     externalFacts := ["营运身份、制度是否已建立、制度完善、采取相应措施。"]
     assumptions := ["同一制度已完善却从未建立的记录相互矛盾，整体待查。"] },
   fun o created improved measures =>
     if created = .negated ∧ improved = .established then .undetermined
     else checkAll o [created, improved, measures]⟩

theorem nuclear_protection_requirements (o c i m : FactStatus) :
    (protection.expected o c i m = .established ↔
      o = .established ∧ c = .established ∧ i = .established ∧ m = .established) ∧
    (protection.expected o c i m = .negated ↔ o = .established ∧
      ¬ (c = .negated ∧ i = .established) ∧ (c = .negated ∨ i = .negated ∨ m = .negated)) := by
  cases o <;> cases c <;> cases i <;> cases m <;> decide

theorem nuclear_protection_conflict (o m : FactStatus) :
    protection.expected o .negated .established m = .undetermined := rfl

/-- 统领句的安全运行能力独立核定。各项均核其全部法定限定，其他条件须查明
适用法律和行政法规，只有确认无附加条件或全部满足时方可填已满足。 -/
@[legal_model] structure Capacity where
  safeOperation : FactStatus
  systems : FactStatus
  qualifiedStaffInRequiredNumbers : FactStatus
  evaluationResourcesAndFinance : FactStatus
  technicalSupportAndImprovement : FactStatus
  emergencyResponse : FactStatus
  compensationSecurity : FactStatus
  otherRequirements : FactStatus

@[legal_model] def capacity : LegalModel (FactStatus → Capacity → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 15 "1"
         "核设施营运单位应当具备保障核设施安全运行的能力，并符合下列条件："
     supporting := [
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 15 "1.1"
         "（一）有满足核安全要求的组织管理体系和质量保证、安全管理、岗位责任等制度；", .relatedProvision, "组织管理体系和制度。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 15 "1.2"
         "（二）有规定数量、合格的专业技术人员和管理人员；", .relatedProvision, "两类人员的数量与资格。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 15 "1.3"
         "（三）具备与核设施安全相适应的安全评价、资源配置和财务能力；", .relatedProvision, "与设施安全相适应的三方面能力。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 15 "1.4"
         "（四）具备必要的核安全技术支撑和持续改进能力；", .relatedProvision, "技术支撑和持续改进。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 15 "1.5"
         "（五）具备应急响应能力和核损害赔偿财务保障能力；", .relatedProvision, "应急响应和赔偿财务保障分别核对。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 15 "1.6"
         "（六）法律、行政法规规定的其他条件。", .relatedProvision, "其他法定条件。"⟩]
     methods := [.literal]
     conclusion := "并列要求安全运行能力及六项条件，第五项两种能力缺一不可。"
     scopeNote := "不设人员数量或财务门槛，不据此发证。"
     externalFacts := ["营运身份、运行能力及各项要求的符合情况。"] },
   fun o c => checkAll o [c.safeOperation, c.systems, c.qualifiedStaffInRequiredNumbers,
     c.evaluationResourcesAndFinance, c.technicalSupportAndImprovement,
     c.emergencyResponse, c.compensationSecurity, c.otherRequirements]⟩

theorem nuclear_capacity_complete (o : FactStatus) (c : Capacity) :
    capacity.expected o c = .established ↔ o = .established ∧
      c.safeOperation = .established ∧ c.systems = .established ∧
      c.qualifiedStaffInRequiredNumbers = .established ∧
      c.evaluationResourcesAndFinance = .established ∧
      c.technicalSupportAndImprovement = .established ∧ c.emergencyResponse = .established ∧
      c.compensationSecurity = .established ∧ c.otherRequirements = .established := by
  simp [capacity, (checkSpec _ _).1]

theorem nuclear_capacity_shortfall (o : FactStatus) (c : Capacity) :
    capacity.expected o c = .negated ↔ o = .established ∧
      (.negated = c.safeOperation ∨ .negated = c.systems ∨
       .negated = c.qualifiedStaffInRequiredNumbers ∨
       .negated = c.evaluationResourcesAndFinance ∨
       .negated = c.technicalSupportAndImprovement ∨ .negated = c.emergencyResponse ∨
       .negated = c.compensationSecurity ∨ .negated = c.otherRequirements) := by
  simp [capacity, (checkSpec _ _).2]

/-- 只改变赔偿财务保障与其他法定条件，区分缺证和明确欠缺。 -/
theorem nuclear_capacity_financial_boundary (f other : FactStatus) :
    capacity.expected .established ⟨.established, .established, .established, .established,
      .established, .established, f, other⟩ = f.and other := by
  cases f <;> cases other <;> rfl

@[legal_model, legal_non_action] inductive ThreatOrigin where
  | technical | human | disaster
  deriving DecidableEq, Repr

@[legal_model] def origins : LegalModel (List ThreatOrigin) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 16 "1"
       "有效防范技术原因、人为原因和自然灾害造成的威胁"
     methods := [.literal]
     conclusion := "按威胁成因分别核查防范效果。"
     scopeNote := "仅列本款明示的三类成因。" },
   [.technical, .human, .disaster]⟩

@[legal_model] def originsMapping : LegalModel.EnumerationMapping origins :=
  { entries := [("技术原因", [.technical]), ("人为原因", [.human]), ("自然灾害", [.disaster])] }

@[legal_model] def defence :
    LegalModel (FactStatus → FactStatus → (ThreatOrigin → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 16 "1"
         "核设施营运单位应当依照法律、行政法规和标准的要求，设置核设施纵深防御体系，有效防范技术原因、人为原因和自然灾害造成的威胁，确保核设施安全。"
     methods := [.literal]
     conclusion := "既查依法依规依标准设置体系，又查三类威胁的有效防范。"
     scopeNote := "只核设置和防范，不推断设施绝对安全。"
     externalFacts := ["营运身份、按要求设置纵深防御体系、各类威胁实际防范效果。"] },
   fun o installed effective => checkAll o (installed :: origins.expected.map effective)⟩

theorem nuclear_defence_all_origins (o i : FactStatus) (f : ThreatOrigin → FactStatus) :
    (defence.expected o i f = .established ↔ o = .established ∧ i = .established ∧
      f .technical = .established ∧ f .human = .established ∧ f .disaster = .established) ∧
    (defence.expected o i f = .negated ↔ o = .established ∧
      (.negated = i ∨ .negated = f .technical ∨ .negated = f .human ∨ .negated = f .disaster)) := by
  simp [defence, origins, (checkSpec _ _).1, (checkSpec _ _).2]

/-- 分量依次为定期评价、接受指定部门审查。 -/
@[legal_model] def periodic :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 16 "2"
         "核设施营运单位应当对核设施进行定期安全评价，并接受国务院核安全监督管理部门的审查。"
     methods := [.literal]
     conclusion := "定期评价与接受审查是两项要求，单独核对履行。"
     scopeNote := "不设评价周期，不以接受审查推定审查通过。"
     externalFacts := ["营运身份、实际定期安全评价、接受国务院核安全监督管理部门审查。"] },
   fun o evaluated reviewed => (checkAll o [evaluated], checkAll o [reviewed])⟩

theorem nuclear_periodic_independent (o e r : FactStatus) :
    periodic.expected o e r =
      if o = .established then (e, r) else (.undetermined, .undetermined) := by
  cases o <;> cases e <;> cases r <;> rfl

/-- 供应身份即使确定，也不能替代营运身份。 -/
theorem nuclear_supplier_scope (r : Roles) (c : Capacity) (b i m e v : FactStatus)
    (f : ThreatOrigin → FactStatus) (h : r.operator ≠ .established) :
    protection.expected r.operator b i m = .undetermined ∧
    capacity.expected r.operator c = .undetermined ∧
    defence.expected r.operator b f = .undetermined ∧
    periodic.expected r.operator e v = (.undetermined, .undetermined) := by
  simp [protection, capacity, defence, nuclear_periodic_independent, checkAll, h]

example : culture.expected ⟨.negated,
    fun x => if x = .services then .established else .undetermined, .negated⟩
    ⟨.established, fun x => if x = .research then .negated else .established⟩ = .negated := rfl

example : protection.expected .established .established .established .negated = .negated := rfl

example : defence.expected .established .established
    (fun x => if x = .disaster then .undetermined else .established) = .undetermined := rfl

-- 逐一固定主引和辅引的条款项位置。
example :
    [responsibility.reading, supplies.reading, domains.reading, culture.reading,
     technology.reading, protection.reading,
     capacity.reading, origins.reading, defence.reading, periodic.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((5,"1"), [(5,"2")]), ((5,"2"), []), ((9,"3"), []),
     ((9,"3"), [(5,"1"), (5,"2")]),
     ((10,"3"), [(5,"1"), (5,"2")]), ((12,"2"), []),
     ((15,"1"), [(15,"1.1"), (15,"1.2"), (15,"1.3"), (15,"1.4"), (15,"1.5"), (15,"1.6")]),
     ((16,"1"), []), ((16,"1"), []), ((16,"2"), [])] := rfl

end CnLaw.Semantics.NuclearSafety.OperatorDuties
