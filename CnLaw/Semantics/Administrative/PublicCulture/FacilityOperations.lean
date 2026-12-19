import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国公共文化服务保障法》设施运行与基层服务
2016-12-25 通过，2017-03-01 施行。https://zwfw.mct.gov.cn/flagship/zcfg/zcfgDetail?uuid=3
第20至23条查管理单位的运行、安全和评价改进，另查政府的评价制度。
第33条第3款、第34、36条查地方政府的数字、流动与特定地点服务。
每次针对同一事项和考察期。各字段是独立证据判断，缺证或相互抵触处记未定。
只判断列明要求的履行，不推断行政责任或因果关系。
-/

namespace CnLaw.Semantics.Administrative.PublicCulture.FacilityOperations
open CnLaw CnLaw.Organization

@[legal_auxiliary "仅在索引已确证时读出三值结果，其他索引均不作判断"]
private def whenKnown (index result : FactStatus) : FactStatus :=
  if index = .established then result else .undetermined

@[legal_auxiliary "拆解三值索引与结果同时确证的条件"]
private theorem whenKnown_ok (i r : FactStatus) :
    whenKnown i r = .established ↔ i = .established ∧ r = .established := by
  cases i <;> cases r <;> decide

/-- 首项核管理单位身份。前两项各自包含按国家标准配置和更新必需的服务内容、设备。后三项查经常性维护管理、正常使用和正常运转。 -/
@[legal_model] structure Upkeep where
  manager : FactStatus
  content : FactStatus
  equipment : FactStatus
  maintenance : FactStatus
  normalUse : FactStatus
  operation : FactStatus

@[legal_model] def operation : LegalModel (Upkeep → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 20 "1"
       "公共文化设施管理单位应当按照国家规定的标准，配置和更新必需的服务内容和设备，加强公共文化设施经常性维护管理工作，保障公共文化设施的正常使用和运转。"
     methods := [.literal]
     conclusion := "正常运转不能替代按标准更新或经常维护。"
     scopeNote := "只查该单位管理的公共文化设施，适用标准另核。"
     externalFacts := ["管理单位身份。前两项各自包含按国家标准配置和更新必需的服务内容、设备。后三项查经常性维护管理、正常使用和正常运转。"] },
   fun f => whenKnown f.manager (FactStatus.all
     [f.content, f.equipment, f.maintenance, f.normalUse, f.operation])⟩

theorem culture_operation_iff (f : Upkeep) :
    operation.expected f = .established ↔
      f.manager = .established ∧
      f.content = .established ∧
      f.equipment = .established ∧
      f.maintenance = .established ∧
      f.normalUse = .established ∧
      f.operation = .established := by
  simp only [operation, whenKnown_ok, FactStatus.all, FactStatus.and_eq_established_iff, and_true]

/-- 首项核管理单位身份。管理制度和服务规范分别查建立健全。另查资产统计报告制度和服务开展情况年报制度。 -/
@[legal_model] structure Systems where
  manager : FactStatus
  management : FactStatus
  serviceRules : FactStatus
  assetReports : FactStatus
  serviceAnnual : FactStatus

@[legal_model] def governance : LegalModel (Systems → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 21 "1"
       "公共文化设施管理单位应当建立健全管理制度和服务规范，建立公共文化设施资产统计报告制度和公共文化服务开展情况的年报制度。"
     methods := [.literal]
     conclusion := "两种报告制度的对象不同，管理制度和服务规范也须分别具备。"
     scopeNote := "只查制度建设，不从提交一次报告推定制度健全。"
     externalFacts := ["管理单位身份。管理制度和服务规范分别查建立健全。另查资产统计报告制度和服务开展情况年报制度。"] },
   fun f => whenKnown f.manager (FactStatus.all
     [f.management, f.serviceRules, f.assetReports, f.serviceAnnual])⟩

theorem culture_governance_iff (f : Systems) :
    governance.expected f = .established ↔
      f.manager = .established ∧
      f.management = .established ∧
      f.serviceRules = .established ∧
      f.assetReports = .established ∧
      f.serviceAnnual = .established := by
  simp only [governance, whenKnown_ok, FactStatus.all, FactStatus.and_eq_established_iff, and_true]

/-- 首项核管理单位身份。依次核安全制度、设施与公众活动两项安全评价、依法配备的设备与人员、设施与活动两方面安全保障。 -/
@[legal_model] structure Safety where
  manager : FactStatus
  system : FactStatus
  facilityReview : FactStatus
  activityReview : FactStatus
  equipment : FactStatus
  personnel : FactStatus
  facilitySafety : FactStatus
  activitySafety : FactStatus

@[legal_model] def protection : LegalModel (Safety → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 22 "1"
       "公共文化设施管理单位应当建立健全安全管理制度，开展公共文化设施及公众活动的安全评价，依法配备安全保护设备和人员，保障公共文化设施和公众活动安全。"
     methods := [.literal]
     conclusion := "评价须覆盖设施与公众活动，设备和人员缺一不可。"
     scopeNote := "同一设施及其公众活动，不以未发生事故代替安全保障。"
     externalFacts := ["管理单位身份。依次核安全制度、设施与公众活动两项安全评价、依法配备的设备与人员、设施与活动两方面安全保障。"] },
   fun f => whenKnown f.manager (FactStatus.all
     [f.system, f.facilityReview, f.activityReview, f.equipment, f.personnel, f.facilitySafety, f.activitySafety])⟩

theorem culture_protection_iff (f : Safety) :
    protection.expected f = .established ↔
      f.manager = .established ∧
      f.system = .established ∧
      f.facilityReview = .established ∧
      f.activityReview = .established ∧
      f.equipment = .established ∧
      f.personnel = .established ∧
      f.facilitySafety = .established ∧
      f.activitySafety = .established := by
  simp only [protection, whenKnown_ok, FactStatus.all, FactStatus.and_eq_established_iff, and_true]

theorem culture_manager_scope (m : FactStatus) (h : m ≠ .established)
    (u : Upkeep) (g : Systems) (s : Safety) :
    operation.expected {u with manager := m} = .undetermined ∧
    governance.expected {g with manager := m} = .undetermined ∧
    protection.expected {s with manager := m} = .undetermined := by
  simp [operation, governance, protection, whenKnown, h]

/-- 单独改变活动评价证据，设施评价和其他保障均已落实。 -/
theorem culture_activity_review_pivotal (a : FactStatus) :
    protection.expected ⟨.established, .established, .established, a,
      .established, .established, .established, .established⟩ = a := by
  cases a <;> rfl

/-- 政府与管理单位是分开审查的两个主体。评价结果是否已具备另行核实。 -/
@[legal_model] structure Evaluation where
  government : FactStatus
  system : FactStatus
  publicParticipation : FactStatus
  manager : FactStatus
  resultsAvailable : FactStatus
  improvedFromResults : FactStatus
  qualityRaised : FactStatus

@[legal_model] def evaluation : LegalModel (Evaluation → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 23 "1"
       "各级人民政府应当建立有公众参与的公共文化设施使用效能考核评价制度，公共文化设施管理单位应当根据评价结果改进工作，提高服务质量。"
     methods := [.literal]
     conclusion := "政府的使用效能考核评价制度须有公众参与。管理单位依据评价结果改进工作和提高服务质量另查。"
     scopeNote := "分别输出政府和管理单位的履行情况，不从制度有无推断某次结果是否可用。"
     assumptions := ["无可核用结果时，暂不判断依据该结果改进的履行情况。"]
     externalFacts := ["两方身份、制度建立及公众参与、评价结果可用性、据此改进工作和提高服务质量的事实。"] },
   fun e => (whenKnown e.government (e.system.and e.publicParticipation),
     whenKnown e.manager (whenKnown e.resultsAvailable (e.improvedFromResults.and e.qualityRaised)))⟩

theorem culture_evaluation_roles (e : Evaluation) :
    ((evaluation.expected e).1 = .established ↔
      e.government = .established ∧ e.system = .established ∧ e.publicParticipation = .established) ∧
    ((evaluation.expected e).2 = .established ↔
      e.manager = .established ∧ e.resultsAvailable = .established ∧
      e.improvedFromResults = .established ∧ e.qualityRaised = .established) := by
  simp only [evaluation, whenKnown_ok, FactStatus.and_eq_established_iff, and_self]

theorem culture_no_evaluation_result (e : Evaluation) (h : e.resultsAvailable ≠ .established) :
    evaluation.expected {e with government := .established, system := .established, publicParticipation := .established} = (.established, .undetermined) := by
  simp [evaluation, whenKnown, h, FactStatus.established_and]

/-- 管理单位身份或评价结果可用性未确证，政府是否履行均不影响待核结论。 -/
theorem culture_evaluation_manager_pending (e : Evaluation)
    (h : e.manager ≠ .established ∨ e.resultsAvailable ≠ .established) :
    (evaluation.expected e).2 = .undetermined := by
  rcases h with hm | hr
  · simp [evaluation, whenKnown, hm]
  · simp [evaluation, whenKnown, hr]

theorem culture_evaluation_government_pending (e : Evaluation) (h : e.government ≠ .established) :
    (evaluation.expected e).1 = .undetermined := by
  simp [evaluation, whenKnown, h]

/-- 政府身份确证后，只看制度和公众参与。任一项明确欠缺即否定。 -/
theorem culture_evaluation_government_status (e : Evaluation) (hg : e.government = .established) :
    (evaluation.expected e).1 =
      if e.system = .negated ∨ e.publicParticipation = .negated then .negated
      else if e.system = .established ∧ e.publicParticipation = .established then .established
      else .undetermined := by
  simp only [evaluation, whenKnown, hg, ite_true]
  cases e.system <;> cases e.publicParticipation <;> decide

/-- 管理单位身份与结果可用性确证后，只看据结果改进工作和提高服务质量。 -/
theorem culture_evaluation_manager_status (e : Evaluation)
    (hm : e.manager = .established) (hr : e.resultsAvailable = .established) :
    (evaluation.expected e).2 =
      if e.improvedFromResults = .negated ∨ e.qualityRaised = .negated then .negated
      else if e.improvedFromResults = .established ∧ e.qualityRaised = .established then .established
      else .undetermined := by
  simp only [evaluation, whenKnown, hm, hr, ite_true]
  cases e.improvedFromResults <;> cases e.qualityRaised <;> decide

-- 双方身份确证、制度已建，但无公众参与且无可用结果。若将第二列改判否定，
-- 就违反 culture_evaluation_manager_pending，即使改进与质量两项也都记为否定。
example : evaluation.expected ⟨.established, .established, .negated, .established,
    .negated, .negated, .negated⟩ = (.negated, .undetermined) := by
  decide

/-- 首项核地方各级人民政府身份。依次查加强基层设施数字化和网络建设，以及提高数字化和网络服务能力。 -/
@[legal_model] structure Digital where
  localGov : FactStatus
  digitization : FactStatus
  network : FactStatus
  digitalCapacity : FactStatus
  networkCapacity : FactStatus

@[legal_model] def digitalService : LegalModel (Digital → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 33 "3"
       "地方各级人民政府应当加强基层公共文化设施的数字化和网络建设，提高数字化和网络服务能力。"
     methods := [.literal]
     conclusion := "建设措施与服务能力分别核定，建网不能替代能力提高。"
     scopeNote := "限地方政府的基层职责，不处理国家层面的规划和支持。"
     externalFacts := ["地方各级人民政府身份。依次查加强基层设施数字化和网络建设，以及提高数字化和网络服务能力。"] },
   fun f => whenKnown f.localGov (FactStatus.all
     [f.digitization, f.network, f.digitalCapacity, f.networkCapacity])⟩

theorem culture_digital_service_iff (f : Digital) :
    digitalService.expected f = .established ↔
      f.localGov = .established ∧
      f.digitization = .established ∧
      f.network = .established ∧
      f.digitalCapacity = .established ∧
      f.networkCapacity = .established := by
  simp only [digitalService, whenKnown_ok, FactStatus.all, FactStatus.and_eq_established_iff, and_true]

/-- 首项核地方各级人民政府身份。多种方式、因地制宜和实际提供流动文化服务各自取证。 -/
@[legal_model] structure Mobile where
  localGov : FactStatus
  multipleMethods : FactStatus
  localFit : FactStatus
  provided : FactStatus

@[legal_model] def mobileService : LegalModel (Mobile → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 34 "1"
       "地方各级人民政府应当采取多种方式，因地制宜提供流动文化服务。"
     methods := [.literal]
     conclusion := "方式多样仍须适合当地并实际提供服务。"
     scopeNote := "不设方式数量阈值，不从数字化建设推定流动服务。"
     externalFacts := ["地方各级人民政府身份。多种方式、因地制宜和实际提供流动文化服务各自取证。"] },
   fun f => whenKnown f.localGov (FactStatus.all
     [f.multipleMethods, f.localFit, f.provided])⟩

theorem culture_mobile_service_iff (f : Mobile) :
    mobileService.expected f = .established ↔
      f.localGov = .established ∧
      f.multipleMethods = .established ∧
      f.localFit = .established ∧
      f.provided = .established := by
  simp only [mobileService, whenKnown_ok, FactStatus.all, FactStatus.and_eq_established_iff, and_true]

/-- 即使数字建设与能力提升均已核实，流动服务仍须另查当地适宜性。 -/
theorem culture_digital_mobile_independent (fit : FactStatus) :
    digitalService.expected ⟨.established, .established, .established,
      .established, .established⟩ = .established ∧
    mobileService.expected ⟨.established, .established, fit, .established⟩ = fit := by
  cases fit <;> decide

/-- 按原文先后，依次为大客流公共场所、务工人员集中区和留守妇女儿童集中农村地区。 -/
@[legal_model, legal_non_action] inductive Place where
  | busyPublic | workerArea | ruralLeftBehind
  deriving DecidableEq, Repr

@[legal_model] def places : LegalModel (List Place) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 36 "1"
       "人员流动量较大的公共场所、务工人员较为集中的区域以及留守妇女儿童较为集中的农村地区"
     methods := [.literal]
     conclusion := "分别列出地点类别，一地可兼属多类。"
     scopeNote := "农村限定随第三类，不移至前两类。"
     externalFacts := ["流动量较大和较为集中均由外部核定。"] },
   [.busyPublic, .workerArea, .ruralLeftBehind]⟩

@[legal_model] def placeTerms : LegalModel.EnumerationMapping places :=
  { entries := [("人员流动量较大的公共场所", [.busyPublic]),
                ("务工人员较为集中的区域", [.workerArea]),
                ("留守妇女儿童较为集中的农村地区", [.ruralLeftBehind])] }

/-- 对一个地点取证。后四项分别指根据当地实际、配备必要设施、采取多种形式和提供便利可及的服务。 -/
@[legal_model] structure Site where
  localGov : FactStatus
  publicPlace : FactStatus
  highTraffic : FactStatus
  workersConcentrated : FactStatus
  rural : FactStatus
  leftBehindConcentrated : FactStatus
  localConditions : FactStatus
  facilities : FactStatus
  variedForms : FactStatus
  accessibleService : FactStatus

@[legal_model] def siteService : LegalModel (Site → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_064", "2017-03-01"⟩ 36 "1"
       "地方各级人民政府应当根据当地实际情况，在人员流动量较大的公共场所、务工人员较为集中的区域以及留守妇女儿童较为集中的农村地区，配备必要的设施，采取多种形式，提供便利可及的公共文化服务。"
     methods := [.literal]
     conclusion := "逐地查是否属于任一列明类别，再查地方政府是否落实各项要求。"
     scopeNote := "首项只查地点。主体或地点未确证时第二项未定，不能推断其他服务义务。"
     externalFacts := ["地方政府身份、各地点特征、结合实际、必要设施、多种形式与服务便利可及性。"] },
   fun s =>
     let matchesPlace : Place → FactStatus
       | .busyPublic => s.publicPlace.and s.highTraffic
       | .workerArea => s.workersConcentrated
       | .ruralLeftBehind => s.rural.and s.leftBehindConcentrated
     let covered := places.expected.foldr (fun p acc => (matchesPlace p).or acc) .negated
     (covered, whenKnown s.localGov (whenKnown covered
       (FactStatus.all [s.localConditions, s.facilities, s.variedForms, s.accessibleService])))⟩

@[legal_auxiliary "三值析取确证条件"]
private theorem either_ok (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

theorem culture_site_scope_iff (s : Site) :
    (siteService.expected s).1 = .established ↔
      (s.publicPlace = .established ∧ s.highTraffic = .established) ∨
      s.workersConcentrated = .established ∨
      (s.rural = .established ∧ s.leftBehindConcentrated = .established) := by
  simp [siteService, places, either_ok, FactStatus.and_eq_established_iff]

theorem culture_site_service_iff (s : Site) :
    (siteService.expected s).2 = .established ↔
      s.localGov = .established ∧ (siteService.expected s).1 = .established ∧
      s.localConditions = .established ∧ s.facilities = .established ∧
      s.variedForms = .established ∧ s.accessibleService = .established := by
  simp only [siteService, whenKnown_ok, FactStatus.all, FactStatus.and_eq_established_iff, and_true]

theorem culture_site_pending (s : Site) (h : (siteService.expected s).1 ≠ .established) :
    (siteService.expected s).2 = .undetermined := by
  simp only [siteService] at h ⊢
  simp [whenKnown, h]

theorem culture_local_scope (d : Digital) (m : Mobile) (s : Site)
    (g : FactStatus) (h : g ≠ .established) :
    digitalService.expected {d with localGov := g} = .undetermined ∧
    mobileService.expected {m with localGov := g} = .undetermined ∧
    (siteService.expected {s with localGov := g}).2 = .undetermined := by
  simp [digitalService, mobileService, siteService, whenKnown, h]

/-- 非农村的务工人员集中区也在范围内。设施缺失不能靠其他条件抵销。 -/
theorem culture_worker_area_facilities (s : Site) :
    siteService.expected {s with
      localGov := .established
      workersConcentrated := .established
      rural := .negated
      facilities := .negated} = (.established, .negated) := by
  dsimp only [siteService, places, List.foldr_cons, List.foldr_nil, FactStatus.all]
  cases s.localConditions <;> cases (s.publicPlace.and s.highTraffic) <;> rfl

/-- 同一管理单位维持正常运行，也不能据此补足服务年报制度的证据。 -/
theorem culture_operation_without_annual_system (annual : FactStatus) :
    operation.expected ⟨.established, .established, .established, .established,
      .established, .established⟩ = .established ∧
    governance.expected ⟨.established, .established, .established,
      .established, annual⟩ = annual := by
  cases annual <;> decide

example : operation.expected ⟨.established, .established, .negated, .established,
    .established, .established⟩ = .negated := by rfl

-- 同时符合前两类，服务可及性尚未核清。
example : siteService.expected ⟨.established, .established, .established, .established,
    .negated, .undetermined, .established, .established, .established, .undetermined⟩ =
    (.established, .undetermined) := by rfl

-- 按条文顺序锁定每个主引及其全部辅引位置。
example :
    [operation.reading, governance.reading, protection.reading, evaluation.reading,
     digitalService.reading, mobileService.reading, places.reading, siteService.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun e => (e.source.provision.article, e.source.provision.paragraph))) =
    [((20,"1"), []), ((21,"1"), []), ((22,"1"), []), ((23,"1"), []),
     ((33,"3"), []), ((34,"1"), []), ((36,"1"), []), ((36,"1"), [])] := by rfl

end CnLaw.Semantics.Administrative.PublicCulture.FacilityOperations
