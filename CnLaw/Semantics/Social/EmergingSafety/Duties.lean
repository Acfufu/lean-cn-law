import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国安全生产法》新兴行业的单位义务与监管分工
2021-09-01 施行的修正文本，2026-11-06 修改决定未涉及以下条款。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

第4、7条看单位内部制度，第10条看监管职责，第11、15条看标准与委托，
第17条结合第10条核对清单。各次输入限同一事项和相应阶段。
冲突证据记未定，主体不符不评价。否定仅针对所问条件，不判免责。
-/

namespace CnLaw.Semantics.EmergingSafety.Duties
open CnLaw CnLaw.Organization CnLaw.Semantics.Constitution.LocalOrgans
open CnLaw.Semantics.Shared.ActionVocabulary

@[legal_auxiliary "三值合取的否定条件，与具体法律无关"]
private theorem failsAnd (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定条件，与具体法律无关"]
private theorem holdsOr (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第4条。分别核对责任制和教育培训。建立健全与实际落实分开取证。 -/
@[legal_model] def emergingPerformance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 4 "2"
        "平台经济等新兴行业、领域的生产经营单位应当根据本行业、领域的特点，建立健全并落实全员安全生产责任制，加强从业人员安全生产教育和培训，履行本法和其他法律、法规规定的有关安全生产义务。"
     methods := [.literal]
     conclusion := "责任制须建立健全且落实，教育和培训均须加强。两组履行分别评价。"
     scopeNote := "平台经济是例示。只核新兴行业、领域生产经营单位的这两组要求。"
     externalFacts := ["主体归属、是否依行业特点建立健全、实际落实、加强教育、加强培训。"] },
   fun emerging sound implemented education training =>
     if emerging = .established then (sound.and implemented, education.and training)
     else (.undetermined, .undetermined)⟩

theorem emerging_performance_tests (s a b c d : FactStatus) :
    let r := emergingPerformance.expected s a b c d
    (r.1 = .established ↔ s = .established ∧ a = .established ∧ b = .established) ∧
    (r.1 = .negated ↔ s = .established ∧ (a = .negated ∨ b = .negated)) ∧
    (r.2 = .established ↔ s = .established ∧ c = .established ∧ d = .established) ∧
    (r.2 = .negated ↔ s = .established ∧ (c = .negated ∨ d = .negated)) := by
  cases s <;> simp [emergingPerformance, FactStatus.and_eq_established_iff, failsAnd]

/-- 第7条。制定与修改是独立触发事由。 -/
@[legal_model] def ruleChanges : LegalModel (List Action) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 7 "2"
        "生产经营单位制定或者修改有关安全生产的规章制度，应当听取工会的意见。"
     methods := [.literal]
     conclusion := "制定、修改任一行为即可，不以两者兼有为条件。"
     scopeNote := "仅指生产经营单位有关安全生产的规章制度。" },
   [.enact, .amend]⟩

@[legal_model] def changeTerms : LegalModel.EnumerationMapping ruleChanges :=
  { entries := [("制定", [.enact]), ("修改", [.amend])] }

/-- 首项为听取意见义务，次项为已触发而未听取。 -/
@[legal_model] def consultation :
    LegalModel (FactStatus → FactStatus → (Action → FactStatus) → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ ruleChanges.reading with
     conclusion := "涉及安全生产且发生任一所列行为即应听取工会意见。实际听取另核，本句未要求工会批准。"
     scopeNote := "不判制度效力。未建工会时如何履行留待核实。"
     externalFacts := ["单位身份、制度内容、行为及听取事实。"] },
   fun unit safety acts heard =>
     if unit = .established then
       let duty := safety.and ((ruleChanges.expected.map acts).foldr FactStatus.or .negated)
       (duty, duty.and heard.not)
     else (.undetermined, .undetermined)⟩

theorem union_consultation_tests (u s : FactStatus) (f : Action → FactStatus) (h : FactStatus) :
    let r := consultation.expected u s f h
    (r.1 = .established ↔ u = .established ∧ s = .established ∧
      (f .enact = .established ∨ f .amend = .established)) ∧
    (r.1 = .negated ↔ u = .established ∧ (s = .negated ∨
      (f .enact = .negated ∧ f .amend = .negated))) ∧
    (r.2 = .established ↔ r.1 = .established ∧ h = .negated) ∧
    (r.2 = .negated ↔ r.1 = .negated ∨ (u = .established ∧ h = .established)) := by
  cases u <;> cases h <;>
    simp [consultation, ruleChanges, FactStatus.and_eq_established_iff, failsAnd,
      holdsOr, FactStatus.or_eq_negated_iff, FactStatus.not]

/-- 第10、17条的政府层级。地方限县级及以上，中央指中央人民政府。 -/
@[legal_model, legal_non_action] inductive Government where
  | central | localCountyOrHigher
  deriving DecidableEq

@[legal_model] def selectors : LegalModel (List Government) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 10 "2"
        "对新兴行业、领域的安全生产监督管理职责不明确的，由县级以上地方各级人民政府按照业务相近的原则确定监督管理部门。"
     methods := [.literal]
     conclusion := "确定部门的主体限地方，县级在内。"
     scopeNote := "仅核职责不明确时的确定程序。" }, [.localCountyOrHigher]⟩

@[legal_model] def selectorTerms : LegalModel.EnumerationMapping selectors :=
  { entries := [("县级以上地方各级人民政府", [.localCountyOrHigher])] }

@[legal_model, legal_organization_use] def selectorRefs : OrganizationReferences selectorTerms :=
  ⟨fun | .central => none | .localCountyOrHigher => some (.organizationType localGovernmentType)⟩

/-- 先独立核对是否需要确定部门，再核对拟作决定的主体与业务相近原则。 -/
@[legal_model] def designation :
    LegalModel (FactStatus → FactStatus → Government → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ selectors.reading with
     conclusion := "新兴行业且职责不明确才触发本句。拟定方案另查政府身份和业务相近原则。"
     scopeNote := "不明确须有事实依据。未查明分工不等于已证实职责不明确。"
     externalFacts := ["行业性质、职责不明确、所报政府类别及辖区是否属实、是否符合业务相近原则。"] },
   fun emerging unclear gov verified similar =>
     let trigger := emerging.and unclear
     (trigger, if gov ∈ selectors.expected ∧ verified = .established then trigger.and similar
       else .undetermined)⟩

theorem safety_designation_trigger (e c : FactStatus) (g : Government) (v s : FactStatus) :
    let r := (designation.expected e c g v s).1
    (r = .established ↔ e = .established ∧ c = .established) ∧
    (r = .negated ↔ e = .negated ∨ c = .negated) := by
  simp [designation, FactStatus.and_eq_established_iff, failsAnd]

theorem safety_designation_plan (e c : FactStatus) (g : Government) (v s : FactStatus) :
    let r := (designation.expected e c g v s).2
    (r = .established ↔ g = .localCountyOrHigher ∧ v = .established ∧
      (e = .established ∧ c = .established) ∧ s = .established) ∧
    (r = .negated ↔ g = .localCountyOrHigher ∧ v = .established ∧
      ((e = .negated ∨ c = .negated) ∨ s = .negated)) := by
  cases g <;> cases v <;>
    simp [designation, selectors, FactStatus.and_eq_established_iff, failsAnd]

/-- 职责分工未查明时仍能查出责任制只建未行。 -/
theorem emerging_duties_before_assignment (a b s : FactStatus) :
    (designation.expected .established .undetermined .localCountyOrHigher .established s).1 =
      .undetermined ∧
    (emergingPerformance.expected .established .established .negated a b).1 = .negated := by
  exact ⟨rfl, rfl⟩


/-- 两类负有监管职责的部门，身份按实际职责核实。 -/
@[legal_model, legal_non_action] inductive Regulator where
  | emergency | sector
  deriving DecidableEq

@[legal_model] def regulators : LegalModel (List Regulator) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 10 "3"
        "应急管理部门和对有关行业、领域的安全生产工作实施监督管理的部门，统称负有安全生产监督管理职责的部门。"
     methods := [.literal]
     conclusion := "两类均在统称范围内，行业部门须实际具有所指监管职责。"
     scopeNote := "不由部门名称推断具体权限。" }, [.emergency, .sector]⟩

@[legal_model] def regulatorTerms : LegalModel.EnumerationMapping regulators :=
  { entries := [("应急管理部门", [.emergency]),
      ("对有关行业、领域的安全生产工作实施监督管理的部门", [.sector])] }

/-- 第11条。每次只核一份标准。 -/
@[legal_model, legal_non_action] inductive Standard where
  | national | industry
  deriving DecidableEq

@[legal_model] def standards : LegalModel (List Standard) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 11 "2"
        "生产经营单位必须执行依法制定的保障安全生产的国家标准或者行业标准。"
     methods := [.literal]
     conclusion := "两种标准均可能成为执行对象。"
     scopeNote := "一份标准的类别由外部认定，不赋予单位任选权。" }, [.national, .industry]⟩

@[legal_model] def standardTerms : LegalModel.EnumerationMapping standards :=
  { entries := [("国家标准", [.national]), ("行业标准", [.industry])] }

/-- 适用范围包括具体标准对该业务的约束力。 -/
@[legal_model] def executionDuty :
    LegalModel (FactStatus → Standard → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ standards.reading with
     conclusion := "对适用于该单位的标准，须依法制定且保障安全生产才命中本款执行要求。"
     scopeNote := "不裁断标准冲突、推荐性标准的约束力或实际执行。"
     externalFacts := ["单位身份、标准类别、个案适用性、制定合法性及保障对象。"] },
   fun unit kind applies lawful safety =>
     if unit = .established ∧ kind ∈ standards.expected then applies.and (lawful.and safety)
     else .undetermined⟩

theorem safety_standard_tests (u : FactStatus) (k : Standard) (a l s : FactStatus) :
    let r := executionDuty.expected u k a l s
    (r = .established ↔ u = .established ∧ a = .established ∧
      l = .established ∧ s = .established) ∧
    (r = .negated ↔ u = .established ∧ (a = .negated ∨ l = .negated ∨ s = .negated)) := by
  cases u <;> cases k <;> simp [executionDuty, standards, FactStatus.and_eq_established_iff, failsAnd]

/-- 第15条。按同一受托机构实际受托的业务取证。 -/
@[legal_model, legal_non_action] inductive Service where
  | technical | managerial
  deriving DecidableEq

@[legal_model] def services : LegalModel (List Service) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 15 "1"
        "依法设立的为安全生产提供技术、管理服务的机构，"
     methods := [.literal]
     conclusion := "按技术、管理两类识别机构服务范围。"
     scopeNote := "只列机构业务，另核依法设立与本次委托。" }, [.technical, .managerial]⟩

@[legal_model] def serviceTerms : LegalModel.EnumerationMapping services :=
  { entries := [("技术", [.technical]), ("管理", [.managerial])] }

@[legal_model] def commissions : LegalModel (List Service) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 15 "2"
        "生产经营单位委托前款规定的机构提供安全生产技术、管理服务的，保证安全生产的责任仍由本单位负责。"
     methods := [.literal, .systematic]
     supporting := [⟨services.reading.source, .relatedProvision, "前款限定机构身份和业务。"⟩]
     conclusion := "本款列出的委托事项对应前款两类服务。"
     scopeNote := "仅限安全生产服务。" }, services.expected⟩

@[legal_model] def commissionTerms : LegalModel.EnumerationMapping commissions :=
  { entries := [("技术", [.technical]), ("管理", [.managerial])] }

@[legal_model] def retainedResponsibility :
    LegalModel (FactStatus → FactStatus → (Service → FactStatus) → FactStatus) :=
  ⟨{ commissions.reading with
     conclusion := "向前款机构委托任一所列安全生产业务即适用责任保留规定。"
     scopeNote := "只判断本款明示情形。未命中不能推定单位责任转移，不判断机构责任。"
     externalFacts := ["单位身份、机构依法设立及业务资格、同一委托所涉各类服务。"] },
   fun unit qualified commissioned =>
     if unit = .established then
       qualified.and ((commissions.expected.map commissioned).foldr FactStatus.or .negated)
     else .undetermined⟩

theorem commissioning_retention_tests (u q : FactStatus) (f : Service → FactStatus) :
    let r := retainedResponsibility.expected u q f
    (r = .established ↔ u = .established ∧ q = .established ∧
      (f .technical = .established ∨ f .managerial = .established)) ∧
    (r = .negated ↔ u = .established ∧ (q = .negated ∨
      (f .technical = .negated ∧ f .managerial = .negated))) := by
  cases u <;> simp [retainedResponsibility, commissions, services, FactStatus.and_eq_established_iff,
    failsAnd, holdsOr, FactStatus.or_eq_negated_iff]

/-- 已委托技术服务仍可能同时负有行业标准执行义务。 -/
theorem safety_commission_and_standard (management : FactStatus) :
    retainedResponsibility.expected .established .established
      (fun | .technical => .established | .managerial => management) = .established ∧
    executionDuty.expected .established .industry .established .established .established =
      .established := by
  cases management <;> decide

/-- 第17条未限地方。 -/
@[legal_model] def organizers : LegalModel (List Government) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 17 "1"
        "县级以上各级人民政府应当组织负有安全生产监督管理职责的部门依法编制安全生产权力和责任清单，公开并接受社会监督。"
     methods := [.literal]
     conclusion := "按县级以上各级理解，含县级、较高地方层级及中央人民政府。"
     scopeNote := "只列组织主体，不指定某份清单的管辖。" }, [.central, .localCountyOrHigher]⟩

@[legal_model] def organizerTerms : LegalModel.EnumerationMapping organizers :=
  { entries := [("县级以上各级人民政府", [.central, .localCountyOrHigher])] }

@[legal_model, legal_organization_use] def organizerRefs : OrganizationReferences organizerTerms :=
  ⟨fun
    | .central => some (.organization OrganizationAuthority.stateCouncilOrgId)
    | .localCountyOrHigher => some (.organizationType localGovernmentType)⟩

/-- 分别核对拟组织的部门是否属于法定类别，以及清单公开和接受监督两项履行。 -/
@[legal_model] def listReview :
    LegalModel (Government → FactStatus → (Regulator → FactStatus) → FactStatus →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ organizers.reading with
     methods := [.literal, .systematic]
     supporting := [⟨regulators.reading.source, .relatedProvision, "统称确定被组织的部门范围。"⟩]
     conclusion := "对有权政府，任一类监管部门都在组织对象范围内。公开与接受社会监督须分别完成。"
     scopeNote := "逐个核对部门，另核同一政府清单的两项履行。不判断是否已组织全部部门或编制是否合法。"
     externalFacts := ["政府身份及管辖、部门职责归类、公开及接受监督事实。"] },
   fun gov verified role disclosed supervised =>
     if gov ∈ organizers.expected ∧ verified = .established then
       ((regulators.expected.map role).foldr FactStatus.or .negated, disclosed.and supervised)
     else (.undetermined, .undetermined)⟩

theorem safety_list_department_tests (g : Government) (v : FactStatus)
    (f : Regulator → FactStatus) (d s : FactStatus) :
    let r := (listReview.expected g v f d s).1
    (r = .established ↔ v = .established ∧
      (f .emergency = .established ∨ f .sector = .established)) ∧
    (r = .negated ↔ v = .established ∧ f .emergency = .negated ∧ f .sector = .negated) := by
  cases g <;> cases v <;> simp [listReview, organizers, regulators, holdsOr,
    FactStatus.or_eq_negated_iff]

theorem safety_list_publicity_tests (g : Government) (v : FactStatus)
    (f : Regulator → FactStatus) (d s : FactStatus) :
    let r := (listReview.expected g v f d s).2
    (r = .established ↔ v = .established ∧ d = .established ∧ s = .established) ∧
    (r = .negated ↔ v = .established ∧ (d = .negated ∨ s = .negated)) := by
  cases g <;> cases v <;> simp [listReview, organizers, FactStatus.and_eq_established_iff, failsAnd]

theorem central_list_local_designation (f : Regulator → FactStatus) :
    (designation.expected .established .established .central .established .established).2 =
      .undetermined ∧
    (designation.expected .established .established .localCountyOrHigher .established
      .established).2 = .established ∧
    (listReview.expected .central .established f .established .negated).2 = .negated := by
  exact ⟨rfl, rfl, rfl⟩

example : consultation.expected .established .established
    (fun a => if a = .amend then .established else .negated) .undetermined =
    (.established, .undetermined) := by decide

example : selectorRefs.referent .central = none ∧
    selectorRefs.referent .localCountyOrHigher = some (.organizationType localGovernmentType) ∧
    organizerRefs.referent .central = some (.organization OrganizationAuthority.stateCouncilOrgId) ∧
    organizerRefs.referent .localCountyOrHigher = some (.organizationType localGovernmentType) := by
  exact ⟨rfl, rfl, rfl, rfl⟩

example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [emergingPerformance.reading, ruleChanges.reading, consultation.reading, selectors.reading,
     designation.reading, regulators.reading, standards.reading, executionDuty.reading,
     services.reading, commissions.reading, retainedResponsibility.reading,
     organizers.reading, listReview.reading].map
      positions =
      [[(4, "2")], [(7, "2")], [(7, "2")], [(10, "2")], [(10, "2")], [(10, "3")],
       [(11, "2")], [(11, "2")], [(15, "1")], [(15, "2"), (15, "1")],
       [(15, "2"), (15, "1")], [(17, "1")],
       [(17, "1"), (10, "3")]] := by rfl

end CnLaw.Semantics.EmergingSafety.Duties
