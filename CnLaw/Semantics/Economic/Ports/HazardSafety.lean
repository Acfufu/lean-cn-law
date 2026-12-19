import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国港口法》危险货物与监督检查
2018-12-29 第三次修正并施行。第17、47条联查场所，第32、33条区分预案，
第34、54条区分船舶和作业，第36、42、43条跟踪巡查至拒签。
https://jtyst.fujian.gov.cn/mzwgk/zcfg/fl/201910/t20191018_5070002.htm

每次核一个已识别的场所、主体或事件。事实未明用 undetermined。
否定限于所查条件。除明示的配套规则外，不推断其他许可、责任或处罚。
-/

namespace CnLaw.Semantics.Ports.HazardSafety
open CnLaw CnLaw.Organization
open FactStatus

@[legal_model, legal_non_action] inductive SiteCheck where
  | plan | safety | fire | quarantine | environment | population | passengers
  deriving DecidableEq

@[legal_model] def siteChecks : LegalModel (List SiteCheck) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 17 "1"
        "港口的危险货物作业场所、实施卫生除害处理的专用场所，应当符合港口总体规划和国家有关安全生产、消防、检验检疫和环境保护的要求，其与人口密集区和港口客运设施的距离应当符合国务院有关部门的规定"
     methods := [.literal]
     conclusion := "前五项核规划和国家要求，后两项分别核距离合规。"
     scopeNote := "适用于港口危险货物作业场所和实施卫生除害处理的专用场所。" },
   [.plan, .safety, .fire, .quarantine, .environment, .population, .passengers]⟩

@[legal_model] def siteChecksTerms : LegalModel.EnumerationMapping siteChecks where
  entries := [("港口总体规划", [.plan]),
    ("安全生产", [.safety]),
    ("消防", [.fire]),
    ("检验检疫", [.quarantine]),
    ("环境保护", [.environment]),
    ("人口密集区", [.population]),
    ("港口客运设施", [.passengers])]

@[legal_model] def beforeBuilding : LegalModel ((SiteCheck → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 17 "1"
        "港口的危险货物作业场所、实施卫生除害处理的专用场所，应当符合港口总体规划和国家有关安全生产、消防、检验检疫和环境保护的要求，其与人口密集区和港口客运设施的距离应当符合国务院有关部门的规定；经依法办理有关手续后，方可建设。"
     methods := [.literal]
     conclusion := "检查项目均须符合，开工前还须依法办妥有关手续。"
     scopeNote := "只核本条建设必要条件，不签发许可。"
     externalFacts := ["同一场所各项合规情况及开工前手续。"] },
   fun f prior => (FactStatus.all (siteChecks.expected.map f)).and prior⟩

theorem port_site_prerequisites (f : SiteCheck → FactStatus) (p : FactStatus) :
    beforeBuilding.expected f p = .established ↔
      (∀ i, f i = .established) ∧ p = .established := by
  simp only [beforeBuilding, and_eq_established_iff, all_eq_established_iff]
  apply and_congr_left
  intro _
  constructor
  · intro h i
    exact h _ (List.mem_map.mpr ⟨i, by cases i <;> decide, rfl⟩)
  · intro h x hx
    obtain ⟨i, _, rfl⟩ := List.mem_map.mp hx
    exact h i

@[legal_model] def distanceOrder : LegalModel ((SiteCheck → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 47 "1"
        "在港口建设的危险货物作业场所、实施卫生除害处理的专用场所与人口密集区或者港口客运设施的距离不符合国务院有关部门的规定的，由港口行政管理部门责令停止建设或者使用，限期改正"
     methods := [.literal, .systematic]
     supporting := [⟨siteChecks.reading.source, .relatedProvision, "沿用第17条两项距离。"⟩]
     conclusion := "任一距离不合规即触发港口行政管理部门责令停止建设或者使用并限期改正。"
     scopeNote := "限在港口建设的两类场所，不裁断罚款。"
     externalFacts := ["两项距离按适用规定分别核实。"] },
   fun f => (f .population).not.or (f .passengers).not⟩

theorem port_distance_order_iff (f : SiteCheck → FactStatus) :
    distanceOrder.expected f = .established ↔
      f .population = .negated ∨ f .passengers = .negated := by
  change (f .population).not.or (f .passengers).not = .established ↔ _
  cases f .population <;> cases f .passengers <;> decide

/-- 缺手续不能代替距离不合规证据。 -/
theorem port_missing_papers (f : SiteCheck → FactStatus)
    (hp : f .population = .established) (ht : f .passengers = .established) :
    beforeBuilding.expected f .negated = .negated ∧ distanceOrder.expected f = .negated := by
  constructor
  · change (FactStatus.all _).and .negated = .negated
    cases FactStatus.all (siteChecks.expected.map f) <;> rfl
  · simp only [distanceOrder, hp, ht]
    rfl

@[legal_model] def operatorSafety : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 32 "1"
        "港口经营人必须依照《中华人民共和国安全生产法》等有关法律、法规和国务院交通主管部门有关港口安全作业规则的规定，加强安全生产管理，建立健全安全生产责任制等规章制度，完善安全生产条件，采取保障安全生产的有效措施，确保安全生产。"
     methods := [.literal]
     conclusion := "管理、责任制等制度、条件完善和有效措施均须落实。"
     scopeNote := "只核四项履职事实，不以无事故反推履职。"
     externalFacts := ["按适用法律法规和作业规则分别核实四项。"] },
   fun management system conditions measures =>
     (management.and system).and (conditions.and measures)⟩

theorem port_safety_duties (m s c e : FactStatus) :
    operatorSafety.expected m s c e = .established ↔
      (m = .established ∧ s = .established) ∧ c = .established ∧ e = .established := by
  simp only [operatorSafety, and_eq_established_iff]

@[legal_model, legal_non_action] inductive Plan where
  | cargo | rescue | disaster
  deriving DecidableEq

@[legal_model] def unitPlans : LegalModel (List Plan) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 32 "2"
        "港口经营人应当依法制定本单位的危险货物事故应急预案、重大生产安全事故的旅客紧急疏散和救援预案以及预防自然灾害预案"
     methods := [.literal]
     conclusion := "经营人本单位的三类预案均须依法制定。"
     scopeNote := "逐类核对，允许合并成文。" },
   [.cargo, .rescue, .disaster]⟩

@[legal_model] def unitPlansTerms : LegalModel.EnumerationMapping unitPlans where
  entries := [("危险货物事故应急预案", [.cargo]),
    ("重大生产安全事故的旅客紧急疏散和救援预案", [.rescue]),
    ("预防自然灾害预案", [.disaster])]

@[legal_model] def unitReady : LegalModel ((Plan → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 32 "2"
        "港口经营人应当依法制定本单位的危险货物事故应急预案、重大生产安全事故的旅客紧急疏散和救援预案以及预防自然灾害预案，保障组织实施。"
     methods := [.literal]
     conclusion := "经营人还须保障组织实施。"
     scopeNote := "仅核本款，不评价全部安全生产责任。"
     externalFacts := ["本单位各预案的制定及组织实施保障。"] },
   fun f secured => (FactStatus.all (unitPlans.expected.map f)).and secured⟩

@[legal_model] def publicPlans : LegalModel (List Plan) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 33 "1"
        "港口行政管理部门应当依法制定可能危及社会公共利益的港口危险货物事故应急预案、重大生产安全事故的旅客紧急疏散和救援预案以及预防自然灾害预案"
     methods := [.literal]
     conclusion := "另核港口行政管理部门的三类预案，危险货物项限可能危及社会公共利益的事故。"
     scopeNote := "共用类别索引，制定主体和预案范围分别核实。" },
   [.cargo, .rescue, .disaster]⟩

@[legal_model] def publicPlanTerms : LegalModel.EnumerationMapping publicPlans where
  entries := [("可能危及社会公共利益的港口危险货物事故应急预案", [.cargo]),
    ("重大生产安全事故的旅客紧急疏散和救援预案", [.rescue]), ("预防自然灾害预案", [.disaster])]

@[legal_model] def authorityReady : LegalModel ((Plan → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 33 "1"
        "港口行政管理部门应当依法制定可能危及社会公共利益的港口危险货物事故应急预案、重大生产安全事故的旅客紧急疏散和救援预案以及预防自然灾害预案，建立健全港口重大生产安全事故的应急救援体系。"
     methods := [.literal]
     conclusion := "行政部门还须建立健全港口重大生产安全事故应急救援体系。"
     scopeNote := "仅核主管部门一侧。"
     externalFacts := ["部门各类预案及救援体系的建立健全情况。"] },
   fun f system => (FactStatus.all (publicPlans.expected.map f)).and system⟩

theorem port_preparedness_iff (u a : Plan → FactStatus) (s r : FactStatus) :
    (unitReady.expected u s = .established ↔
      (u .cargo = .established ∧ u .rescue = .established ∧ u .disaster = .established) ∧
      s = .established) ∧
    (authorityReady.expected a r = .established ↔
      (a .cargo = .established ∧ a .rescue = .established ∧ a .disaster = .established) ∧
      r = .established) := by
  simp [unitReady, unitPlans, authorityReady, publicPlans, List.map, FactStatus.all,
    and_eq_established_iff]

theorem port_plans_cannot_substitute (u a : Plan → FactStatus) :
    unitReady.expected u .negated = .negated ∧
    authorityReady.expected (fun _ => .established) .established = .established ∧
    authorityReady.expected a .negated = .negated ∧
    unitReady.expected (fun _ => .established) .established = .established := by
  simp only [unitReady, authorityReady]
  cases FactStatus.all (unitPlans.expected.map u) <;>
    cases FactStatus.all (publicPlans.expected.map a) <;> decide

-- 《港口危险货物安全管理规定》2017-10-15 施行，2023-08-03 第二次修正。
-- https://xxgk.mot.gov.cn/2020/gz/202308/t20230818_3892685.html
@[legal_model] def training : LegalModel (Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
        "2023-08-03", 60, "1"⟩,
        "每半年至少组织一次应急救援培训和演练并如实记录"⟩
     methods := [.literal]
     conclusion := "核定的每个半年内，至少一次培训和演练且如实记录。"
     scopeNote := "限危险货物港口经营人。未核定次数时保留次数条件未决。"
     externalFacts := ["半年区间和同时满足培训与演练要求的次数、记录真实性。"] },
   fun count recorded =>
     let enough := match count with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (1 ≤ n))
     enough.and recorded⟩

theorem port_half_year_drills (n : Nat) (r : FactStatus) :
    (training.expected (some n) r = .established ↔ 1 ≤ n ∧ r = .established) ∧
    training.expected (some 0) r = .negated ∧
    training.expected (some 1) r = r ∧ training.expected (some 2) r = r ∧
    training.expected none r = (if r = .negated then .negated else .undetermined) := by
  cases n <;> cases r <;> simp [training, ofBool] <;> decide

/-- 逐项传入一般条件、管理机构或专职人员、制度组合、作业设施设备、
经审查的应急条件、是否从事危险化学品作业及是否有持证装卸管理人员。 -/
@[legal_model] def cargoQualification : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
        "2023-08-03", 21, "1"⟩,
        "从事危险货物港口作业的经营人（以下简称危险货物港口经营人）除满足《港口经营管理规定》规定的经营许可条件外，还应当具备以下条件："⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
           "2023-08-03", 21, "1.1"⟩, "（一）设有安全生产管理机构或者配备专职安全生产管理人员；"⟩,
         .relatedProvision, "管理力量择一。"⟩,
       ⟨⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
           "2023-08-03", 21, "1.2"⟩, "（二）具有健全的安全管理制度、岗位安全责任制度和操作规程；"⟩,
         .relatedProvision, "制度与规程。"⟩,
       ⟨⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
           "2023-08-03", 21, "1.3"⟩, "（三）有符合国家规定的危险货物港口作业设施设备；"⟩,
         .relatedProvision, "作业设施设备。"⟩,
       ⟨⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
           "2023-08-03", 21, "1.4"⟩, "（四）有符合国家规定且经专家审查通过的事故应急预案和应急设施设备；"⟩,
         .relatedProvision, "应急条件。"⟩,
       ⟨⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
           "2023-08-03", 21, "1.5"⟩, "（五）从事危险化学品作业的，还应当具有取得从业资格证书的装卸管理人员。"⟩,
         .relatedProvision, "危险化学品附加条件。"⟩]
     conclusion := "一般条件外，机构与专职人员择一。制度、设施、应急条件累加，危险化学品作业再核持证人员。"
     scopeNote := "只核申请条件。制度及应急项各按该项全部要求输入。"
     externalFacts := ["是否从事危险化学品作业及各项适格事实。"] },
   fun base office staff rules facilities emergency chemical qualified =>
     (((((base.and (office.or staff)).and rules).and facilities).and emergency).and
       (chemical.not.or qualified))⟩

@[legal_model] def siteDocuments : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "mot-port-dangerous-goods-2023" "港口危险货物安全管理规定",
        "2023-08-03", 23, "1"⟩,
        "符合许可条件的，应当颁发《港口经营许可证》，并对每个具体的危险货物作业场所配发《港口危险货物作业附证》（见附件）。"⟩
     methods := [.literal]
     conclusion := "对符合条件的经营人，核发证是否兼有经营许可证与该具体场所附证。"
     scopeNote := "逐场所检查发证内容，不推定个别作业已获批。"
     externalFacts := ["经营许可证和该场所附证的配发事实。"] },
   fun permit endorsement => permit.and endorsement⟩

theorem port_chemical_staff (base office staff rules facilities emergency chem q : FactStatus) :
    cargoQualification.expected base office staff rules facilities emergency chem q =
      .established ↔
    ((((base = .established ∧ (office = .established ∨ staff = .established)) ∧
      rules = .established) ∧ facilities = .established) ∧ emergency = .established) ∧
      (chem = .negated ∨ q = .established) := by
  have alt (x y : FactStatus) : x.or y = .established ↔ x = .established ∨ y = .established := by
    cases x <;> cases y <;> decide
  have hn : chem.not = .established ↔ chem = .negated := by cases chem <;> decide
  simp only [cargoQualification, and_eq_established_iff, alt, hn]

example : cargoQualification.expected .established .negated .established .established
    .established .established .undetermined .negated = .undetermined := by decide

theorem port_site_documents_established_iff (permit endorsement : FactStatus) :
    siteDocuments.expected permit endorsement = .established ↔
      permit = .established ∧ endorsement = .established := by
  cases permit <;> cases endorsement <;> decide

theorem port_site_documents_negated_iff (permit endorsement : FactStatus) :
    siteDocuments.expected permit endorsement = .negated ↔
      permit = .negated ∨ endorsement = .negated := by
  cases permit <;> cases endorsement <;> decide

theorem port_site_documents_undetermined_iff (permit endorsement : FactStatus) :
    siteDocuments.expected permit endorsement = .undetermined ↔
      permit ≠ .negated ∧ endorsement ≠ .negated ∧
        (permit = .undetermined ∨ endorsement = .undetermined) := by
  cases permit <;> cases endorsement <;> decide

-- 若只返回场所附证的状态，以下两例都会误判为齐备。
example : siteDocuments.expected .undetermined .established = .undetermined := by decide
example : siteDocuments.expected .negated .established = .negated := by decide

@[legal_model, legal_non_action] inductive ShipDetail where
  | name | properties | packaging | time
  deriving DecidableEq

@[legal_model] def shipFields : LegalModel (List ShipDetail) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 34 "2"
        "船舶载运危险货物进出港口，应当按照国务院交通主管部门的规定将危险货物的名称、特性、包装和进出港口的时间报告海事管理机构。"
     methods := [.literal]
     conclusion := "向海事管理机构报告货物三项信息及进出港时间。"
     scopeNote := "限载运危险货物进出港口，只列本款明示内容。" },
   [.name, .properties, .packaging, .time]⟩

@[legal_model] def shipFieldsTerms : LegalModel.EnumerationMapping shipFields where
  entries := [("名称", [.name]),
    ("特性", [.properties]),
    ("包装", [.packaging]),
    ("进出港口的时间", [.time])]

@[legal_model] def periodic : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 34 "2"
        "但是，定船舶、定航线、定货种的船舶可以定期报告。"
     methods := [.literal]
     conclusion := "三项固定才有本款定期报告选项。"
     scopeNote := "不豁免报告或审批，也不判定具体申报期限。"
     externalFacts := ["船舶、航线、货种是否各自固定。"] },
   fun vessel route goods => (vessel.and route).and goods⟩

@[legal_model] def maritimeReply : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 34 "2"
        "海事管理机构接到报告后，应当在国务院交通主管部门规定的时间内作出是否同意的决定，通知报告人，并通报港口行政管理部门。"
     methods := [.literal]
     conclusion := "同意与否均须按期决定、通知报告人并通报港口行政管理部门。"
     scopeNote := "海事管理机构接报后核三项履职，不以按期决定推定批准。"
     externalFacts := ["依适用规则核定是否按期决定及两项通知事实。"] },
   fun timely reporter port => timely.and (reporter.and port)⟩

theorem port_maritime_notice (t r p : FactStatus) :
    maritimeReply.expected t r p = .established ↔
      t = .established ∧ r = .established ∧ p = .established := by
  simp only [maritimeReply, and_eq_established_iff]

-- 《船舶载运危险货物安全监督管理规定》2024-12-31 公布，2025-03-01 施行。
-- https://xxgk.mot.gov.cn/2020/jigou/fgs/202501/t20250120_4162806.html
@[legal_model] def shipClearance : LegalModel ((ShipDetail → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "mot-ship-dangerous-goods-2024" "船舶载运危险货物安全监督管理规定",
        "2024-12-31", 21, "1"⟩,
        "船舶载运危险货物进出港口，应当符合下列条件，经海事管理机构批准后，方可进出港口："⟩
     methods := [.literal, .systematic]
     supporting := [⟨shipFields.reading.source, .relatedProvision, "第34条第2款的报告事项。"⟩]
     conclusion := "联查本法明示报告内容和进出港前海事批准。"
     scopeNote := "限该规章适用船舶。只核两项必要条件，不推导全部适航条件。"
     externalFacts := ["各项是否已报海事管理机构及事前批准。"] },
   fun sent approval => (FactStatus.all (shipFields.expected.map sent)).and approval⟩

theorem port_periodic_reporting (v r g : FactStatus) (f : ShipDetail → FactStatus) :
    (periodic.expected v r g = .established ↔
      (v = .established ∧ r = .established) ∧ g = .established) ∧
    shipClearance.expected f .negated = .negated := by
  simp only [periodic, and_eq_established_iff, iff_self, true_and, shipClearance]
  cases FactStatus.all (shipFields.expected.map f) <;> rfl

theorem port_ship_report_iff (f : ShipDetail → FactStatus) (approval : FactStatus) :
    shipClearance.expected f approval = .established ↔
    (∀ i, f i = .established) ∧ approval = .established := by
  simp only [shipClearance, and_eq_established_iff, all_eq_established_iff]
  apply and_congr_left
  intro _
  constructor
  · intro h i
    exact h _ (List.mem_map.mpr ⟨i, by cases i <;> decide, rfl⟩)
  · intro h x hx
    obtain ⟨i, _, rfl⟩ := List.mem_map.mp hx
    exact h i

@[legal_model] def stopWork : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 54 "1"
        "未依法向港口行政管理部门报告并经其同意，在港口内进行危险货物的装卸、过驳作业的，由港口行政管理部门责令停止作业"
     methods := [.literal]
     conclusion := "已经实施港内危险货物装卸或过驳，依法报告和取得同意缺一即有责令停止作业的事由。"
     scopeNote := "只查港口行政管理部门的停止作业事由，报告不合法包括实际报告有瑕疵。"
     externalFacts := ["实际作业、开工前是否依法报告、是否有涵盖本次作业的该部门同意。"] },
   fun performed reported approved => performed.and (reported.and approved).not⟩

theorem port_stop_work_iff (done sent consent : FactStatus) :
    stopWork.expected done sent consent = .established ↔
    done = .established ∧ (sent = .negated ∨ consent = .negated) := by
  cases done <;> cases sent <;> cases consent <;> decide

/-- 证照齐备、船舶获准且已报作业，作业同意仍须单独核实。 -/
theorem port_distinct_consents (c : FactStatus) :
    siteDocuments.expected .established .established = .established ∧
    siteDocuments.expected .established .negated = .negated ∧
    shipClearance.expected (fun _ => .established) .established = .established ∧
    stopWork.expected .established .established c = c.not := by
  cases c <;> decide

@[legal_model, legal_non_action] inductive WharfGround where
  | passengers | volume | special
  deriving DecidableEq

@[legal_model] def wharfGrounds : LegalModel (List WharfGround) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 36 "1"
        "对旅客上下集中、货物装卸量较大或者有特殊用途的码头进行重点巡查"
     methods := [.literal]
     conclusion := "任一特征足以要求港口行政管理部门重点巡查。"
     scopeNote := "只列重点巡查事由，不设客货量阈值。" },
   [.passengers, .volume, .special]⟩

@[legal_model] def wharfGroundsTerms : LegalModel.EnumerationMapping wharfGrounds where
  entries := [("旅客上下集中", [.passengers]),
    ("货物装卸量较大", [.volume]),
    ("有特殊用途", [.special])]

@[legal_model] def priorityPatrol : LegalModel ((WharfGround → FactStatus) → FactStatus) :=
  ⟨{ source := wharfGrounds.reading.source
     methods := [.literal]
     conclusion := "三个特征取析取，均否定也不免除一般监督。"
     scopeNote := "只核码头。"
     externalFacts := ["各项特征按实况认定。"] },
   fun f => wharfGrounds.expected.foldr (fun i acc => (f i).or acc) .negated⟩

@[legal_model] def hazardResponse : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 36 "1"
        "检查中发现安全隐患的，应当责令被检查人立即排除或者限期排除。"
     methods := [.literal]
     conclusion := "发现隐患且两种责令均未作出，才肯定漏令。"
     scopeNote := "仅检查港口行政管理部门是否遗漏责令，不判断排除是否完成。"
     externalFacts := ["检查发现隐患及立即、限期排除命令。"] },
   fun found immediate timed => found.and (immediate.or timed).not⟩

theorem port_patrol_grounds (f : WharfGround → FactStatus) :
    priorityPatrol.expected f = .established ↔
      f .passengers = .established ∨ f .volume = .established ∨ f .special = .established := by
  simp only [priorityPatrol, wharfGrounds, List.foldr]
  cases f .passengers <;> cases f .volume <;> cases f .special <;> decide

theorem port_hazard_omission (found now later : FactStatus) :
    hazardResponse.expected found now later = .established ↔
      found = .established ∧ now = .negated ∧ later = .negated := by
  cases found <;> cases now <;> cases later <;> decide

example : priorityPatrol.expected (fun _ => .negated) = .negated ∧
    hazardResponse.expected .established .negated .negated = .established := by decide

@[legal_model] def recordsAccess : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 42 "2"
        "港口行政管理部门的监督检查人员依法实施监督检查时，有权向被检查单位和有关人员了解有关情况，并可查阅、复制有关资料。"
     methods := [.literal]
     conclusion := "在依法实施的检查中，检查人员对有关资料享有查阅、复制权限。"
     scopeNote := "仅核资料权限。主体不符或未核明时不评价其权限。"
     externalFacts := ["是否为港口行政管理部门的监督检查人员、检查合法性和资料关联性。"] },
   fun inspector lawful relevant =>
     if inspector = .established then lawful.and relevant else .undetermined⟩

theorem port_inspection_access (i l r : FactStatus) :
    (recordsAccess.expected i l r = .established ↔
      i = .established ∧ l = .established ∧ r = .established) ∧
    (i ≠ .established → recordsAccess.expected i l r = .undetermined) := by
  cases i <;> cases l <;> cases r <;> decide

@[legal_model, legal_non_action] inductive Entry where
  | time | place | content | problems | outcome
  deriving DecidableEq

@[legal_model] def writtenFields : LegalModel (List Entry) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 43 "1"
        "监督检查人员应当将监督检查的时间、地点、内容、发现的问题及处理情况作出书面记录"
     methods := [.literal]
     conclusion := "五项均应有书面记录。"
     scopeNote := "只检查所记事项，未发现问题时核是否如实记载该情况。" },
   [.time, .place, .content, .problems, .outcome]⟩

@[legal_model] def writtenFieldsTerms : LegalModel.EnumerationMapping writtenFields where
  entries := [("时间", [.time]),
    ("地点", [.place]),
    ("内容", [.content]),
    ("发现的问题", [.problems]),
    ("处理情况", [.outcome])]

@[legal_model] def inspectionFile : LegalModel ((Entry → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 43 "1"
        "监督检查人员应当将监督检查的时间、地点、内容、发现的问题及处理情况作出书面记录，并由监督检查人员和被检查单位的负责人签字"
     methods := [.literal]
     conclusion := "检查人员须签署完整书面记录，单位负责人一侧另查。"
     scopeNote := "仅核书面内容和检查人员签字。"
     externalFacts := ["每项书面记载与检查人员签署。"] },
   fun f signed => (FactStatus.all (writtenFields.expected.map f)).and signed⟩

@[legal_model] def signatureFollowup : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_034", "2018-12-29"⟩ 43 "1"
        "监督检查人员应当将监督检查的时间、地点、内容、发现的问题及处理情况作出书面记录，并由监督检查人员和被检查单位的负责人签字；被检查单位的负责人拒绝签字的，监督检查人员应当将情况记录在案，并向港口行政管理部门报告。"
     methods := [.literal]
     conclusion := "负责人签字与拒签分开核实。拒签时检查人员须记录并向港口行政管理部门报告。"
     scopeNote := "只核负责人签字环节的办理情况，不把履行拒签手续当作本人签字。"
     externalFacts := ["同一签字时点是否签字、是否拒签、是否记载拒签及报告。"] },
   fun signed refused logged reported =>
     if signed = .established ∧ refused = .established then .undetermined
     else signed.or (refused.and (logged.and reported))⟩

theorem port_inspector_record_iff (f : Entry → FactStatus) (s : FactStatus) :
    inspectionFile.expected f s = .established ↔
      (∀ i, f i = .established) ∧ s = .established := by
  simp only [inspectionFile, and_eq_established_iff, all_eq_established_iff]
  apply and_congr_left
  intro _
  constructor
  · intro h i
    exact h _ (List.mem_map.mpr ⟨i, by cases i <;> decide, rfl⟩)
  · intro h x hx
    obtain ⟨i, _, rfl⟩ := List.mem_map.mp hx
    exact h i

theorem port_refusal_steps (l r : FactStatus) :
    (signatureFollowup.expected .negated .established l r = .established ↔
      l = .established ∧ r = .established) ∧
    signatureFollowup.expected .established .established l r = .undetermined ∧
    signatureFollowup.expected .negated .negated l r = .negated ∧
    signatureFollowup.expected .established .negated l r = .established := by
  cases l <;> cases r <;> decide

example : signatureFollowup.expected .negated .undetermined .established .established =
    .undetermined := by decide

-- 区分容易混淆的主法条款与配套规章，防止修改位置后计算仍通过。
example :
    [siteChecks.reading.source, beforeBuilding.reading.source, distanceOrder.reading.source,
     operatorSafety.reading.source, unitPlans.reading.source, unitReady.reading.source,
     publicPlans.reading.source, authorityReady.reading.source, shipFields.reading.source,
     periodic.reading.source, maritimeReply.reading.source, stopWork.reading.source,
     wharfGrounds.reading.source, hazardResponse.reading.source, recordsAccess.reading.source,
     writtenFields.reading.source, inspectionFile.reading.source, signatureFollowup.reading.source].map
        (fun s => (s.provision.article, s.provision.paragraph)) =
      [(17, "1"), (17, "1"), (47, "1"), (32, "1"), (32, "2"), (32, "2"),
       (33, "1"), (33, "1"), (34, "2"), (34, "2"), (34, "2"), (54, "1"),
       (36, "1"), (36, "1"), (42, "2"), (43, "1"), (43, "1"), (43, "1")] := by decide

example :
    [training.reading.source, cargoQualification.reading.source, siteDocuments.reading.source,
     shipClearance.reading.source].map (fun s => s.provision.article) = [60, 21, 23, 21] ∧
    cargoQualification.reading.supporting.map (fun s => s.source.provision.article) =
      [21, 21, 21, 21, 21] := by decide

end CnLaw.Semantics.Ports.HazardSafety
