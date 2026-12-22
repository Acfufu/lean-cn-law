import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国公路法》公路建设项目的程序和保障要求
2017-11-05 施行文本。第23至26条分查制度、选任与持证、施工报批和质量管理。
第28、30条核对现场作业保护和设计施工要求。
https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml

每次针对同一公路建设项目。事实按对应角色或事项核定，缺证或证据矛盾填未定。
分项结论不决定整个项目的合法性。明列单位按所承担的工作区分，同一单位可兼有多项工作。
-/

namespace CnLaw.Semantics.HighwayConstruction
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值合取的否定判据，供多项核验共用"]
private theorem andNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-- 第23条按项目查制度实施，招标要求的具体适用由国家有关规定确定。 -/
@[legal_model, legal_non_action] inductive SystemKind where
  | corporateResponsibility | tender | supervision
  deriving DecidableEq

@[legal_model] def systems : LegalModel (List SystemKind) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 23 "1"
       "公路建设项目应当按照国家有关规定实行法人负责制度、招标投标制度和工程监理制度。"
     methods := [.literal]
     conclusion := "三项制度并列，实行其中一项不能替代其余两项。"
     scopeNote := "只列制度，不推定每一合同必须公开招标。" },
   [.corporateResponsibility, .tender, .supervision]⟩

@[legal_model] def systemTerms : LegalModel.EnumerationMapping systems :=
  { entries := [("法人负责制度", [.corporateResponsibility]), ("招标投标制度", [.tender]),
                ("工程监理制度", [.supervision])] }

@[legal_model] def implementation : LegalModel ((SystemKind → FactStatus) → FactStatus) :=
  ⟨{ source := systems.reading.source
     methods := [.literal]
     conclusion := "逐项检查是否按国家有关规定实行，任一项确认不符合即可否定合取。"
     scopeNote := "不审查中标效力。"
     externalFacts := ["按适用规定核定各制度落实情况。"] },
   fun f => FactStatus.all (systems.expected.map f)⟩

theorem highway_systems_test (f : SystemKind → FactStatus) :
    (implementation.expected f = .established ↔
      f .corporateResponsibility = .established ∧ f .tender = .established ∧
      f .supervision = .established) ∧
    (implementation.expected f = .negated ↔
      f .corporateResponsibility = .negated ∨ f .tender = .negated ∨
      f .supervision = .negated) := by
  change ((FactStatus.all [_, _, _] = _ ↔ _) ∧ (FactStatus.all [_, _, _] = _ ↔ _))
  simp [FactStatus.all, FactStatus.and_established, FactStatus.and_eq_established_iff, andNo]

/-- 第24条按本条称谓区分工作。可行性研究单位仅在第二款列出。 -/
@[legal_model, legal_non_action] inductive Contractor where
  | feasibility | surveyDesign | construction | supervision
  deriving DecidableEq

@[legal_model] def selectionRoles : LegalModel (List Contractor) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 24 "1"
       "选择具有相应资格的勘查设计单位、施工单位和工程监理单位"
     methods := [.literal]
     conclusion := "相应资格随所选工作分别判断。"
     scopeNote := "只列本款选任对象。" },
   [.surveyDesign, .construction, .supervision]⟩

@[legal_model] def selectionTerms : LegalModel.EnumerationMapping selectionRoles :=
  { entries := [("勘查设计单位", [.surveyDesign]), ("施工单位", [.construction]),
                ("工程监理单位", [.supervision])] }

@[legal_model] def certificateRoles : LegalModel (List Contractor) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 24 "2"
       "承担公路建设项目的可行性研究单位、勘查设计单位、施工单位和工程监理单位，必须持有国家规定的资质证书。"
     methods := [.literal]
     conclusion := "持证要求另及可行性研究单位。"
     scopeNote := "只列本款承接工作的单位类别。" },
   [.feasibility, .surveyDesign, .construction, .supervision]⟩

@[legal_model] def certificateTerms : LegalModel.EnumerationMapping certificateRoles :=
  { entries := [("可行性研究单位", [.feasibility]), ("勘查设计单位", [.surveyDesign]),
                ("施工单位", [.construction]), ("工程监理单位", [.supervision])] }

/-- 同一工作分别检查建设单位选择对象的资格和承担单位的持证情况。 -/
@[legal_model] def qualificationChecks :
    LegalModel (Contractor → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := certificateRoles.reading.source
     supporting := [⟨selectionRoles.reading.source, .relatedProvision, "选任资格的明列对象。"⟩]
     methods := [.literal, .systematic]
     conclusion := "两款主体和范围不同。未列入选任范围不影响持证核查。"
     scopeNote := "分别核指定单位。未选任或未承担工作时，相应一项未决。不审查合同内容。"
     externalFacts := ["建设单位是否选任、该单位是否实际承担该工作、相应资格、国家规定的资质证书。"] },
   fun role selected engaged qualified certified =>
     (if selected = .established ∧ role ∈ selectionRoles.expected then qualified else .undetermined,
      if engaged = .established ∧ role ∈ certificateRoles.expected then certified else .undetermined)⟩

theorem highway_feasibility_certificate (s e q c : FactStatus) :
    qualificationChecks.expected .feasibility s e q c =
      (.undetermined, if e = .established then c else .undetermined) := by
  cases s <;> cases e <;> rfl

theorem highway_selected_roles (r : Contractor) (h : r ≠ .feasibility) (s e q c : FactStatus) :
    qualificationChecks.expected r s e q c =
      (if s = .established then q else .undetermined,
       if e = .established then c else .undetermined) := by
  cases r <;> first | contradiction | (cases s <;> cases e <;> rfl)

theorem highway_unverified_contractor (r : Contractor) (s e q c : FactStatus)
    (h : e ≠ .established) :
    (qualificationChecks.expected r s e q c).2 = .undetermined := by
  cases e <;> first | contradiction | rfl

/-- 第25条同一报批事项。分别核对程序、受报机关属性和层级、批准结果。 -/
@[legal_model] def constructionApproval :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 25 "1"
       "公路建设项目的施工，须按国务院交通主管部门的规定报请县级以上地方人民政府交通主管部门批准。"
     methods := [.literal]
     conclusion := "国务院交通主管部门规定报批程序。地方交通主管部门的层级包括县级，仅报请不等于获批。"
     scopeNote := "仅核本条报批条件，不据层级单独确定具体项目管辖。"
     externalFacts := ["依规定报请、受报者属地方人民政府交通主管部门、达到县级或更高、该机关批准。"] },
   fun procedure localTransport countyOrAbove granted =>
     procedure.and (localTransport.and (countyOrAbove.and granted))⟩

theorem highway_approval_test (p l k g : FactStatus) :
    (constructionApproval.expected p l k g = .established ↔
      p = .established ∧ l = .established ∧ k = .established ∧ g = .established) ∧
    (constructionApproval.expected p l k g = .negated ↔
      p = .negated ∨ l = .negated ∨ k = .negated ∨ g = .negated) := by
  cases p <;> cases l <;> cases k <;> cases g <;> decide

/-- 第26条第二款用“设计单位”，不由第24条的“勘查设计单位”自动推定。 -/
@[legal_model, legal_non_action] inductive QualityRole where
  | design | construction | supervision
  deriving DecidableEq

@[legal_model] def qualityRoles : LegalModel (List QualityRole) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 26 "2"
       "承担公路建设项目的设计单位、施工单位和工程监理单位，应当按照国家有关规定建立健全质量保证体系，落实岗位责任制"
     methods := [.literal]
     conclusion := "三类承担单位各负质量管理义务。"
     scopeNote := "仅列本款前两项要求的主体。" },
   [.design, .construction, .supervision]⟩

@[legal_model] def qualityTerms : LegalModel.EnumerationMapping qualityRoles :=
  { entries := [("设计单位", [.design]), ("施工单位", [.construction]),
                ("工程监理单位", [.supervision])] }

@[legal_model] def qualityManagement :
    LegalModel (QualityRole → (QualityRole → FactStatus) → (QualityRole → FactStatus) →
      (QualityRole → FactStatus) → FactStatus) :=
  ⟨{ source := qualityRoles.reading.source
     methods := [.literal]
     conclusion := "建立健全质量保证体系与落实岗位责任制须同时做到。"
     scopeNote := "仅核指定承担单位的两项管理要求，不推断工程质量。"
     externalFacts := ["承担该工作、按国家有关规定建立健全体系及落实责任制。"] },
   fun role engaged assurance responsibility =>
     if role ∈ qualityRoles.expected ∧ engaged role = .established then
       (assurance role).and (responsibility role)
     else .undetermined⟩

theorem highway_quality_controls (r : QualityRole) (e a b : QualityRole → FactStatus)
    (h : e r = .established) :
    (qualityManagement.expected r e a b = .established ↔
      a r = .established ∧ b r = .established) ∧
    (qualityManagement.expected r e a b = .negated ↔
      a r = .negated ∨ b r = .negated) := by
  have mem : r ∈ qualityRoles.expected := by cases r <;> decide
  simp only [qualityManagement, mem, h, and_self, ite_true,
    FactStatus.and_eq_established_iff, andNo, iff_self]

theorem highway_quality_outside (r : QualityRole) (e a b : QualityRole → FactStatus)
    (h : e r ≠ .established) :
    qualityManagement.expected r e a b = .undetermined := by
  simp [qualityManagement, h]

/-- 第28条两段列举的地类。权属及是否落入原文相应范围另核。 -/
@[legal_model, legal_non_action] inductive Site where
  | barrenHill | wasteLand | riverBeach | tidalFlat
  deriving DecidableEq

@[legal_model] def useSites : LegalModel (List Site) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 28 "1"
       "公路建设需要使用国有荒山、荒地"
     methods := [.literal]
     conclusion := "一般使用分支仅列前两类。"
     scopeNote := "地类本身不能证明权属。" },
   [.barrenHill, .wasteLand]⟩

@[legal_model] def useTerms : LegalModel.EnumerationMapping useSites :=
  { entries := [("荒山", [.barrenHill]), ("荒地", [.wasteLand])] }

@[legal_model] def extractionSites : LegalModel (List Site) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 28 "1"
       "需要在国有荒山、荒地、河滩、滩涂上挖砂、采石、取土"
     methods := [.literal]
     conclusion := "取料分支另列河滩和滩涂。"
     scopeNote := "仅列地类，取料限挖砂、采石、取土。" },
   [.barrenHill, .wasteLand, .riverBeach, .tidalFlat]⟩

@[legal_model] def extractionTerms : LegalModel.EnumerationMapping extractionSites :=
  { entries := [("荒山", [.barrenHill]), ("荒地", [.wasteLand]),
                ("河滩", [.riverBeach]), ("滩涂", [.tidalFlat])] }

/-- 第28条按一次具体使用或取料行为核查。“办理后”以拟阻挠或收费时为准。 -/
@[legal_model] def siteProtection :
    LegalModel (Site → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 28 "1"
       "公路建设需要使用国有荒山、荒地或者需要在国有荒山、荒地、河滩、滩涂上挖砂、采石、取土的，依照有关法律、行政法规的规定办理后，任何单位和个人不得阻挠或者非法收取费用。"
     methods := [.literal]
     conclusion := "两类需要择一即可，但均须事先依法办理，方触发对任何单位和个人的两项禁止。"
     scopeNote := "只查共同触发条件。未触发不授予阻挠或收费权，不判定具体收费是否合法。"
     externalFacts := ["地类、符合权属要求的使用需要及取料需要、此前是否已依法办理本次事项。"] },
   fun site useNeeded extractionNeeded handledBefore =>
     let use := if site ∈ useSites.expected then useNeeded else FactStatus.negated
     let take := if site ∈ extractionSites.expected then extractionNeeded else FactStatus.negated
     (use.or take).and handledBefore⟩

theorem highway_site_trigger (s : Site) (u x b : FactStatus) :
    let generalSite := s = .barrenHill ∨ s = .wasteLand
    (siteProtection.expected s u x b = .established ↔
      ((generalSite ∧ u = .established) ∨ x = .established) ∧ b = .established) ∧
    (siteProtection.expected s u x b = .negated ↔
      ((¬generalSite ∨ u = .negated) ∧ x = .negated) ∨ b = .negated) := by
  cases s <;> cases u <;> cases x <;> cases b <;> decide

/-- 即便取料需要成立，事后补办也无法改变此前时点的判断。 -/
theorem highway_extraction_timing (s : Site) (u : FactStatus) :
    siteProtection.expected s u .established .negated = .negated ∧
    siteProtection.expected s u .established .undetermined = .undetermined ∧
    siteProtection.expected s u .established .established = .established := by
  cases s <;> cases u <;> decide

/-- 第30条第一款的三个保护对象或目标。 -/
@[legal_model, legal_non_action] inductive Safeguard where
  | environment | heritage | erosionControl
  deriving DecidableEq

@[legal_model] def safeguards : LegalModel (List Safeguard) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 30 "1"
       "公路建设项目的设计和施工，应当符合依法保护环境、保护文物古迹和防止水土流失的要求。"
     methods := [.literal]
     conclusion := "三项保护要求同时约束设计和施工。"
     scopeNote := "只列本款要求，具体标准另核。" },
   [.environment, .heritage, .erosionControl]⟩

@[legal_model] def safeguardTerms : LegalModel.EnumerationMapping safeguards :=
  { entries := [("保护环境", [.environment]), ("保护文物古迹", [.heritage]),
                ("防止水土流失", [.erosionControl])] }

@[legal_model] def projectProtection :
    LegalModel ((Safeguard → FactStatus) → (Safeguard → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := safeguards.reading.source
     methods := [.literal]
     conclusion := "设计和施工分开核查，各自须满足所有保护要求。"
     scopeNote := "不由设计符合推定施工符合。"
     externalFacts := ["分别核定设计、施工对每项法定要求的符合情况。"] },
   fun design build => (FactStatus.all (safeguards.expected.map design),
                        FactStatus.all (safeguards.expected.map build))⟩

theorem highway_dual_protection (d b : Safeguard → FactStatus) :
    let result := projectProtection.expected d b
    ((result.1 = .established ↔ d .environment = .established ∧
      d .heritage = .established ∧ d .erosionControl = .established) ∧
     (result.1 = .negated ↔ d .environment = .negated ∨
      d .heritage = .negated ∨ d .erosionControl = .negated)) ∧
    ((result.2 = .established ↔ b .environment = .established ∧
      b .heritage = .established ∧ b .erosionControl = .established) ∧
     (result.2 = .negated ↔ b .environment = .negated ∨
      b .heritage = .negated ∨ b .erosionControl = .negated)) := by
  simp [projectProtection, safeguards, FactStatus.all, FactStatus.and_established,
    FactStatus.and_eq_established_iff, andNo]

/-- 第二款仅查有国防要求的规划下是否仍欠严格按规划建设。 -/
@[legal_model] def defenceDeviation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 30 "2"
       "公路规划中贯彻国防要求的公路建设项目，应当严格按照规划进行建设，以保证国防交通的需要。"
     methods := [.literal]
     conclusion := "规划中贯彻国防要求且未严格按规划建设，才肯定本款所指偏离。"
     scopeNote := "仅查本款特定问题，不推断其他项目可以偏离规划。"
     externalFacts := ["规划是否贯彻国防要求、建设是否严格按规划进行。"] },
   fun defence follows => defence.and follows.not⟩

theorem highway_defence_deviation (d f : FactStatus) :
    (defenceDeviation.expected d f = .established ↔ d = .established ∧ f = .negated) ∧
    (defenceDeviation.expected d f = .negated ↔ d = .negated ∨ f = .established) := by
  cases d <;> cases f <;> decide

example : qualificationChecks.expected .construction .undetermined .established
    .established .negated = (.undetermined, .negated) := rfl

example : projectProtection.expected (fun _ => .established)
    (fun k => if k = .heritage then .negated else .established) =
    (.established, .negated) := rfl

-- 按条文顺序单独锁定主引与辅引，避免条款定位变化逃过计算回归。
example :
    let sources := [systems.reading, implementation.reading, selectionRoles.reading,
      certificateRoles.reading, qualificationChecks.reading, constructionApproval.reading,
      qualityRoles.reading, qualityManagement.reading, useSites.reading,
      extractionSites.reading, siteProtection.reading,
      safeguards.reading, projectProtection.reading, defenceDeviation.reading]
    let position := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    sources.map (fun r => (position r.source, r.supporting.map (fun t => position t.source))) =
      [((23, "1"), []), ((23, "1"), []), ((24, "1"), []), ((24, "2"), []),
       ((24, "2"), [(24, "1")]), ((25, "1"), []), ((26, "2"), []), ((26, "2"), []),
       ((28, "1"), []), ((28, "1"), []), ((28, "1"), []), ((30, "1"), []), ((30, "1"), []), ((30, "2"), [])] := rfl

end CnLaw.Semantics.HighwayConstruction
