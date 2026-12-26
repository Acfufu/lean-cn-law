import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 乡镇农技推广机构人员考核、聘用和晋升的听取意见程序与失职责任
《中华人民共和国农业技术推广法》2024-04-26 第二次修正并施行，第12、32、34、35条。
https://wb.flk.npc.gov.cn/flfg/PDF/2f1f34b6043243eb9ebb4e97771b0a6e.pdf
逐款核对。抽取中的管理主体只用于辨认体制。下文按同一事项查程序，另查失职归属。
-/

namespace CnLaw.Semantics.Economic.AgriculturalTechExtension.PersonnelReview

open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Site where
  | county | township | region
  deriving DecidableEq, Repr

@[legal_model] def art12p1 : LegalModel (List Site) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 12 "1"
    "根据科学合理、集中力量的原则以及县域农业特色、森林资源、水系和水利设施分布等情况，因地制宜设置县、乡镇或者区域国家农业技术推广机构。").literalModel
    "县、乡镇、区域三类设置须因地制宜。"
    "考虑科学合理、集中力量及当地农业、森林、水系和水利设施等情况，不按层级自动选址。"
    [.county, .township, .region]

@[legal_model] def art12p1Terms : LegalModel.EnumerationMapping art12p1 :=
  art12p1.mapSingleExplicit
    "根据科学合理、集中力量的原则以及县域农业特色、森林资源、水系和水利设施分布等情况，因地制宜设置县、乡镇或者区域国家农业技术推广机构"
    [.county, .township, .region]

@[norm_projection] def art12p1Projection : LegalModel.EnumerationProjection art12p1 :=
  art12p1Terms.statement .procedure "国家"
    (decode := art12p1Terms.decodeExact
      "根据科学合理、集中力量的原则以及县域农业特色、森林资源、水系和水利设施分布等情况，因地制宜设置县、乡镇或者区域国家农业技术推广机构"
      "根据科学合理、集中力量的原则以及县域农业特色、森林资源、水系和水利设施分布等情况，因地制宜设置县、乡镇或者区域国家农业技术推广机构")
    (territorialScope := some "县、乡镇或者区域")

@[legal_model, legal_non_action] inductive Management where
  | countyLead | townshipWithGuidance
  deriving DecidableEq, Repr

@[legal_model] def art12p2 : LegalModel (List Management) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 12 "2"
    "乡镇国家农业技术推广机构，可以实行县级人民政府农业技术推广部门管理为主或者乡镇人民政府管理为主、县级人民政府农业技术推广部门业务指导的体制，具体由省、自治区、直辖市人民政府确定。").literalModel
    "两种管理体制由省、自治区、直辖市人民政府具体确定。"
    "乡管路径含县级部门业务指导，指导本身不等同管理。"
    [.countyLead, .townshipWithGuidance]

@[legal_model] def art12p2Terms : LegalModel.EnumerationMapping art12p2 :=
  art12p2.mapSingleExplicit
    "乡镇国家农业技术推广机构，可以实行县级人民政府农业技术推广部门管理为主或者乡镇人民政府管理为主、县级人民政府农业技术推广部门业务指导的体制，具体由省、自治区、直辖市人民政府确定"
    [.countyLead, .townshipWithGuidance]

@[norm_projection] def art12p2Projection : LegalModel.EnumerationProjection art12p2 :=
  art12p2Terms.statement .procedure "乡镇国家农业技术推广机构"
    (decode := art12p2Terms.decodeExact
      "可以实行县级人民政府农业技术推广部门管理为主或者乡镇人民政府管理为主、县级人民政府农业技术推广部门业务指导的体制，具体由省、自治区、直辖市人民政府确定"
      "乡镇国家农业技术推广机构，可以实行县级人民政府农业技术推广部门管理为主或者乡镇人民政府管理为主、县级人民政府农业技术推广部门业务指导的体制，具体由省、自治区、直辖市人民政府确定")

@[legal_model, legal_non_action] inductive Oversight where
  | supervision | evaluation
  deriving DecidableEq, Repr

@[legal_model] def art32p1 : LegalModel (List Oversight) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 32 "1"
    "县级以上农业技术推广部门、乡镇人民政府应当对其管理的国家农业技术推广机构履行公益性职责的情况进行监督、考评。").literalModel
    "对其管理的机构履行公益性职责的情况兼有监督和考评义务。"
    "仅针对所管理机构，不因提供业务指导而推定管理。"
    [.supervision, .evaluation]

@[legal_model] def art32p1Terms : LegalModel.EnumerationMapping art32p1 :=
  art32p1.mapSingleExplicit
    "县级以上农业技术推广部门、乡镇人民政府应当对其管理的国家农业技术推广机构履行公益性职责的情况进行监督、考评"
    [.supervision, .evaluation]

@[norm_projection] def art32p1Projection : LegalModel.EnumerationProjection art32p1 :=
  art32p1Terms.statement .duty "县级以上农业技术推广部门、乡镇人民政府"
    (decode := art32p1Terms.decodeExact
      "对其管理的国家农业技术推广机构履行公益性职责的情况进行监督、考评"
      "县级以上农业技术推广部门、乡镇人民政府应当对其管理的国家农业技术推广机构履行公益性职责的情况进行监督、考评")

@[legal_model, legal_non_action] inductive SystemKind where
  | workResponsibility | appraisal
  deriving DecidableEq, Repr

@[legal_model] def art32p2 : LegalModel (List SystemKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 32 "2"
    "各级农业技术推广部门和国家农业技术推广机构，应当建立国家农业技术推广机构的专业技术人员工作责任制度和考评制度。").literalModel
    "两类主体都须建立专业技术人员工作责任制度和考评制度。"
    "不限于县级以上，制度建设与具体人员考核分开。"
    [.workResponsibility, .appraisal]

@[legal_model] def art32p2Terms : LegalModel.EnumerationMapping art32p2 :=
  art32p2.mapSingleExplicit
    "各级农业技术推广部门和国家农业技术推广机构，应当建立国家农业技术推广机构的专业技术人员工作责任制度和考评制度"
    [.workResponsibility, .appraisal]

@[norm_projection] def art32p2Projection : LegalModel.EnumerationProjection art32p2 :=
  art32p2Terms.statement .duty "各级农业技术推广部门和国家农业技术推广机构"
    (decode := art32p2Terms.decodeExact
      "建立国家农业技术推广机构的专业技术人员工作责任制度和考评制度"
      "各级农业技术推广部门和国家农业技术推广机构，应当建立国家农业技术推广机构的专业技术人员工作责任制度和考评制度")

@[legal_model, legal_non_action] inductive Matter where
  | businessAssessment | appointment | promotion
  deriving DecidableEq, Repr

@[legal_model] def art32p3 : LegalModel (List Matter) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 32 "3"
    "县级人民政府农业技术推广部门管理为主的乡镇国家农业技术推广机构的人员，其业务考核、岗位聘用以及晋升，应当充分听取所服务区域的乡镇人民政府和服务对象的意见。").literalModel
    "县管为主时三类事项须充分听取所服务区域乡镇政府与服务对象意见。"
    "抽取主体标识管理体制，不由此认定具体经办或失职主体。"
    [.businessAssessment, .appointment, .promotion]

@[legal_model] def art32p3Terms : LegalModel.EnumerationMapping art32p3 :=
  art32p3.mapSingleExplicit
    "县级人民政府农业技术推广部门管理为主的乡镇国家农业技术推广机构的人员，其业务考核、岗位聘用以及晋升，应当充分听取所服务区域的乡镇人民政府和服务对象的意见"
    [.businessAssessment, .appointment, .promotion]

@[norm_projection] def art32p3Projection : LegalModel.EnumerationProjection art32p3 :=
  art32p3Terms.statement .duty "县级人民政府农业技术推广部门"
    (decode := art32p3Terms.decodeExact
      "对管理为主的乡镇国家农业技术推广机构的人员进行业务考核、岗位聘用以及晋升时，应当充分听取所服务区域的乡镇人民政府和服务对象的意见"
      "县级人民政府农业技术推广部门管理为主的乡镇国家农业技术推广机构的人员，其业务考核、岗位聘用以及晋升，应当充分听取所服务区域的乡镇人民政府和服务对象的意见")

@[legal_model] def art32p4 : LegalModel (List Matter) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 32 "4"
    "乡镇人民政府管理为主、县级人民政府农业技术推广部门业务指导的乡镇国家农业技术推广机构的人员，其业务考核、岗位聘用以及晋升，应当充分听取所在地的县级人民政府农业技术推广部门和服务对象的意见。").literalModel
    "乡管县指导时三类事项须充分听取所在地县级推广部门与服务对象意见。"
    "县级业务指导不能代替听取该部门意见。"
    [.businessAssessment, .appointment, .promotion]

@[legal_model] def art32p4Terms : LegalModel.EnumerationMapping art32p4 :=
  art32p4.mapSingleExplicit
    "乡镇人民政府管理为主、县级人民政府农业技术推广部门业务指导的乡镇国家农业技术推广机构的人员，其业务考核、岗位聘用以及晋升，应当充分听取所在地的县级人民政府农业技术推广部门和服务对象的意见"
    [.businessAssessment, .appointment, .promotion]

@[norm_projection] def art32p4Projection : LegalModel.EnumerationProjection art32p4 :=
  art32p4Terms.statement .duty "乡镇人民政府"
    (decode := art32p4Terms.decodeExact
      "对管理为主的乡镇国家农业技术推广机构的人员进行业务考核、岗位聘用以及晋升时，应当充分听取所在地的县级人民政府农业技术推广部门和服务对象的意见"
      "乡镇人民政府管理为主、县级人民政府农业技术推广部门业务指导的乡镇国家农业技术推广机构的人员，其业务考核、岗位聘用以及晋升，应当充分听取所在地的县级人民政府农业技术推广部门和服务对象的意见")

@[legal_model, legal_non_action] inductive Consequence where
  | timedCorrection | publicCriticism | discipline
  deriving DecidableEq, Repr

@[legal_model] def art34p1 : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 34 "1"
    "各级人民政府有关部门及其工作人员未依照本法规定履行职责的，对直接负责的主管人员和其他直接责任人员依法给予处分。").literalModel
    "有关部门及其工作人员失职时对直接负责的主管人员和其他直接责任人员依法处分。"
    "不从本条推出机构限期改正或通报批评。"
    [.discipline]

@[legal_model] def art34p1Terms : LegalModel.EnumerationMapping art34p1 :=
  art34p1.mapSingleExplicit
    "各级人民政府有关部门及其工作人员未依照本法规定履行职责的，对直接负责的主管人员和其他直接责任人员依法给予处分"
    [.discipline]

@[norm_projection] def art34p1Projection : LegalModel.EnumerationProjection art34p1 :=
  art34p1Terms.statement .penalty "各级人民政府有关部门及其工作人员"
    (decode := art34p1Terms.decodeExact
      "未依照本法规定履行职责的，对直接负责的主管人员和其他直接责任人员依法给予处分"
      "各级人民政府有关部门及其工作人员未依照本法规定履行职责的，对直接负责的主管人员和其他直接责任人员依法给予处分")
    (prerequisites := ["未依照本法规定履行职责"])

@[legal_model] def art35p1 : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_014", "2024-04-26"⟩ 35 "1"
    "国家农业技术推广机构及其工作人员未依照本法规定履行职责的，由主管机关责令限期改正，通报批评；对直接负责的主管人员和其他直接责任人员依法给予处分。").literalModel
    "机构及其工作人员失职时由主管机关责令限期改正、通报批评，直接责任人员依法受处分。"
    "限期长短及处分种类另核，不以已有个人归责作为机构纠正的条件。"
    [.timedCorrection, .publicCriticism, .discipline]

@[legal_model] def art35p1Terms : LegalModel.EnumerationMapping art35p1 :=
  art35p1.mapSingleExplicit
    "国家农业技术推广机构及其工作人员未依照本法规定履行职责的，由主管机关责令限期改正，通报批评；对直接负责的主管人员和其他直接责任人员依法给予处分"
    [.timedCorrection, .publicCriticism, .discipline]

@[norm_projection] def art35p1Projection : LegalModel.EnumerationProjection art35p1 :=
  art35p1Terms.statement .penalty "国家农业技术推广机构及其工作人员"
    (decode := art35p1Terms.decodeExact
      "未依照本法规定履行职责的，由主管机关责令限期改正，通报批评；对直接负责的主管人员和其他直接责任人员依法给予处分"
      "国家农业技术推广机构及其工作人员未依照本法规定履行职责的，由主管机关责令限期改正，通报批评；对直接负责的主管人员和其他直接责任人员依法给予处分")
    (prerequisites := ["未依照本法规定履行职责"])

/-! ## 设置与日常履职。每次核对同一机构、同一责任主体。 -/

/-- 设置方案在所选层级的当地适配性须由外部查明。 -/
@[legal_model] def siting : LegalModel
    (Site → FactStatus → FactStatus → (Site → FactStatus) → FactStatus) :=
  art12p1.reading.source.literalModel
    "科学合理、集中力量和所选设置方案适应具体情况均须考虑。"
    "以县域农业特色、森林资源、水系和水利设施分布等为开放评价因素。"
    (fun site scientific concentrated fit => scientific.and (concentrated.and (fit site)))

/-- 逐个核对拟用的乡镇管理体制。实际体制与确定权限是否合规分别审查。 -/
@[legal_model] def managementBasis : LegalModel
    (Management → (Management → FactStatus) → FactStatus → FactStatus) :=
  art12p2.reading.source.literalModel
    "查省级人民政府对该体制的具体确定，乡管还须县级部门业务指导。"
    "只查所报主导关系的明文依据，不由权限瑕疵自动免除人员程序。"
    (fun mode designated guidance => match mode with
      | .countyLead => designated .countyLead
      | .townshipWithGuidance => (designated .townshipWithGuidance).and guidance)

/-- 县管不额外要求指导证据。乡管即使已获确定仍须查业务指导。 -/
theorem guidance_boundary (g : FactStatus) :
    managementBasis.expected .countyLead (fun _ => .established) g = .established ∧
    managementBasis.expected .townshipWithGuidance (fun _ => .established) g = g := by
  cases g <;> decide

/-- 入选方案须同时符合两项原则和本地适配评价。 -/
theorem siting_iff (s : Site) (r c : FactStatus) (fit : Site → FactStatus) :
    siting.expected s r c fit = .established ↔
      r = .established ∧ c = .established ∧ fit s = .established := by
  change r.and (c.and (fit s)) = .established ↔ _
  simp only [FactStatus.and_eq_established_iff]

/-- 同一拟设地点不能把区域层级的适配证据移作乡镇层级使用。 -/
example : siting.expected .township .established .established
    (fun s => if s = .region then .established else .undetermined) = .undetermined := by decide

@[legal_model] structure Office where
  extensionDepartment : FactStatus
  countyOrAbove : FactStatus
  townshipGovernment : FactStatus
  stateExtensionInstitution : FactStatus

/-- 公益性职责监督、考评中的漏项。 -/
@[legal_model] def oversightFailure :
    LegalModel (Office → FactStatus → (Oversight → FactStatus) → FactStatus) :=
  art32p1.reading.source.literalModel
    "县级以上推广部门或乡镇政府对其管理的机构须同时监督和考评。"
    "管理关系按被审机构另查。"
    (fun o manages done =>
      (((o.extensionDepartment.and o.countyOrAbove).or o.townshipGovernment).and manages).and
        ((done .supervision).and (done .evaluation)).not)

/-- 专业技术人员制度建设中的漏项。 -/
@[legal_model] def systemFailure : LegalModel (Office → (SystemKind → FactStatus) → FactStatus) :=
  art32p2.reading.source.literalModel
    "各级推广部门和国家推广机构均须建立两项制度。"
    "只检查专业技术人员工作责任制度和考评制度。"
    (fun o built => (o.extensionDepartment.or o.stateExtensionInstitution).and
      ((built .workResponsibility).and (built .appraisal)).not)

/-- 管理关系与主体资格各自不可省略。监督和考评任一缺失即可。 -/
theorem oversight_failure_iff (o : Office) (manages : FactStatus)
    (done : Oversight → FactStatus) :
    oversightFailure.expected o manages done = .established ↔
      (((o.extensionDepartment = .established ∧ o.countyOrAbove = .established) ∨
        o.townshipGovernment = .established) ∧ manages = .established) ∧
      (done .supervision = .negated ∨ done .evaluation = .negated) := by
  simp only [oversightFailure, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 单有业务指导且无管理关系时，第1款不触发，仍可独立缺少第2款考评制度。 -/
theorem guidance_without_management (rank : FactStatus) (done : Oversight → FactStatus) :
    let dept : Office := ⟨.established, rank, .negated, .negated⟩
    oversightFailure.expected dept .negated done = .negated ∧
    systemFailure.expected dept (fun k => if k = .appraisal then .negated else .established)
      = .established := by
  dsimp [oversightFailure, systemFailure, LawSource.SourceText.literalModel, LegalModel.literal]
  simp [FactStatus.and_negated, FactStatus.negated_and]
  <;> decide

/-- 县级本级在内。监督已经履行时，漏考评仍可独立成立。 -/
example : oversightFailure.expected ⟨.established, .established, .negated, .negated⟩
    .established (fun k => if k = .supervision then .established else .negated) =
    .established := by decide

/-! ## 按同一人员、同一事项分别查听取情况 -/

@[legal_model] structure Hearing where
  servedTownship : FactStatus
  localCountyDepartment : FactStatus
  serviceUsers : FactStatus

/-- 已知属于两种体制之一，尚未分清时仅保留两条路径共同支持的结论。 -/
@[legal_auxiliary "两个候选事实场景的三值共识，无实体法推定"]
private def consensus (a b : FactStatus) : FactStatus :=
  if a = b then a else .undetermined

@[legal_model] def missingOpinion : LegalModel (Option Management → Hearing → FactStatus) :=
  art32p3.reading.source.literalModel
    "县管听所服务区域乡镇政府，乡管县指导听所在地县级推广部门，两者都听服务对象。"
    "仅在两种明列体制的范围内比较，未分清时分别求值。充分听取不要求赞成。"
    (fun mode h =>
      let county := (h.servedTownship.and h.serviceUsers).not
      let township := (h.localCountyDepartment.and h.serviceUsers).not
      match mode with
      | some .countyLead => county
      | some .townshipWithGuidance => township
      | none => consensus county township)
    (supporting := [art12p2.asRelatedSupport "两种体制的确定权限和业务指导关系。",
      art32p4.asRelatedSupport "乡管县指导所对应的听取对象。"])

/-- 逐事项记录，不能以考核时听过意见推定晋升时也已听取。 -/
@[legal_model] structure PersonnelFile where
  townshipStaffInListedRegime : FactStatus
  mode : Option Management
  occurs : Matter → FactStatus
  heard : Matter → Hearing

@[legal_model] def omission : LegalModel (PersonnelFile → Matter → FactStatus) :=
  art32p4.reading.source.literalModel
    "限两种明列体制下乡镇国家推广机构人员的业务考核、岗位聘用、晋升，逐项检查。"
    "人员范围单独核定。范围待核且事项已发生、漏听已证实时，结论待核。区域机构不径归乡镇。"
    (fun f m => (f.townshipStaffInListedRegime.and (f.occurs m)).and
      (missingOpinion.expected f.mode (f.heard m)))
    (supporting := [art32p3.asRelatedSupport "县管路径的三项人事事项。",
      art12p2.asRelatedSupport "两种管理体制。"])

/-- 已确定体制时，仅相对方与服务对象均已充分听取才能排除漏听。 -/
theorem complete_hearing_iff (mode : Management) (h : Hearing) :
    missingOpinion.expected (some mode) h = .negated ↔
      (match mode with
       | .countyLead => h.servedTownship
       | .townshipWithGuidance => h.localCountyDepartment) = .established ∧
      h.serviceUsers = .established := by
  cases mode <;> simp only [missingOpinion, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

/-- 已知体制时，任一法定听取对象确定未获充分听取，即使另一方待核也有遗漏。 -/
theorem known_omission_iff (mode : Management) (h : Hearing) :
    missingOpinion.expected (some mode) h = .established ↔
      (match mode with
       | .countyLead => h.servedTownship
       | .townshipWithGuidance => h.localCountyDepartment) = .negated ∨
      h.serviceUsers = .negated := by
  cases mode <;> simp only [missingOpinion, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 仅在两路都确定漏听时，即使尚未分清体制也能肯定漏听。 -/
theorem unresolved_omission_iff (h : Hearing) :
    missingOpinion.expected none h = .established ↔
      h.serviceUsers = .negated ∨
      (h.servedTownship = .negated ∧ h.localCountyDepartment = .negated) := by
  rcases h with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;> decide

/-- 两制待分时，只有两条路径都听全才可排除漏听。这是证据判断，不增设第三项义务。 -/
theorem unresolved_no_omission_iff (h : Hearing) :
    missingOpinion.expected none h = .negated ↔
      h.servedTownship = .established ∧
      h.localCountyDepartment = .established ∧
      h.serviceUsers = .established := by
  rcases h with ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> decide

/-- 对所有三个事项，未听服务对象即有漏项，前提是人员范围和事项发生均成立。 -/
theorem users_indispensable (f : PersonnelFile) (m : Matter)
    (hu : (f.heard m).serviceUsers = .negated) :
    omission.expected f m = .established ↔
      f.townshipStaffInListedRegime = .established ∧ f.occurs m = .established := by
  have hm : missingOpinion.expected f.mode (f.heard m) = .established := by
    cases f.mode with
    | none => exact (unresolved_omission_iff _).mpr (.inl hu)
    | some mode => exact (known_omission_iff mode _).mpr (.inr hu)
  change FactStatus.and _ (missingOpinion.expected f.mode (f.heard m)) = _ ↔ _
  rw [hm, FactStatus.and_established, FactStatus.and_eq_established_iff]

/-- 同一份已听乡镇和服务对象、未听县级部门的记录足以区分三种信息状态。 -/
theorem hearing_switch :
    let h : Hearing := ⟨.established, .negated, .established⟩
    missingOpinion.expected (some .countyLead) h = .negated ∧
    missingOpinion.expected (some .townshipWithGuidance) h = .established ∧
    missingOpinion.expected none h = .undetermined := by decide

/-! ## 同一项本法职责的归责与后果 -/

/-- 对同一事件、同一待查人员逐项核定。前两项含各自工作人员，归属还须查明
该义务是否由相应主体承担。后两项区分两类直接责任人员。 -/
@[legal_model] structure Attribution where
  departmentOrStaff : FactStatus
  institutionOrStaff : FactStatus
  directlyResponsibleSupervisor : FactStatus
  otherDirectlyResponsible : FactStatus

/-- 查询两条合计是否规定某后果。否定不排除其他规范。 -/
@[legal_model] def response :
    LegalModel (FactStatus → Attribution → Consequence → FactStatus) :=
  art35p1.reading.source.literalModel
    "对本法职责的违反分别核定部门与机构归属。处分另须直接责任，主管机关责令限期改正和通报批评只走机构路径。"
    "每次核对一个失职事件和一名待查人员，不将乡镇政府当然等同于有关部门。"
    (fun breach a effect =>
      let department := if effect ∈ art34p1.expected then a.departmentOrStaff else .negated
      let institution := if effect ∈ art35p1.expected then a.institutionOrStaff else .negated
      let trigger := breach.and (department.or institution)
      match effect with
      | .discipline => trigger.and
          (a.directlyResponsibleSupervisor.or a.otherDirectlyResponsible)
      | _ => trigger)
    (supporting := [art34p1.asRelatedSupport "有关部门及其工作人员失职的处分依据。"])
    (externalFacts := ["违反本法职责、该职责和失职行为的主体归属、被查人员的直接责任身份。"])

/-- 部门或机构任一路归责均可进入处分判断，但仅有主管身份不足。 -/
theorem discipline_iff (breach : FactStatus) (a : Attribution) :
    response.expected breach a .discipline = .established ↔
      (breach = .established ∧
        (a.departmentOrStaff = .established ∨ a.institutionOrStaff = .established)) ∧
      (a.directlyResponsibleSupervisor = .established ∨
        a.otherDirectlyResponsible = .established) := by
  change ((breach.and (a.departmentOrStaff.or a.institutionOrStaff)).and
    (a.directlyResponsibleSupervisor.or a.otherDirectlyResponsible)) = .established ↔ _
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 第35条的两项主管机关措施同进同退，个人直接责任未明不阻断。 -/
theorem corrective_measures (breach : FactStatus) (a : Attribution) :
    response.expected breach a .timedCorrection = breach.and a.institutionOrStaff ∧
    response.expected breach a .publicCriticism = breach.and a.institutionOrStaff := by
  change breach.and (FactStatus.negated.or a.institutionOrStaff) = _ ∧
    breach.and (FactStatus.negated.or a.institutionOrStaff) = _
  rw [FactStatus.negated_or]
  exact ⟨rfl, rfl⟩

/-- 体制在两种明列情形间未定时，何时仍能就该事项启动第35条限期改正？ -/
theorem correction_for_unresolved_case (f : PersonnelFile) (m : Matter)
    (a : Attribution) (hm : f.mode = none) :
    response.expected (omission.expected f m) a .timedCorrection = .established ↔
      ((f.townshipStaffInListedRegime = .established ∧ f.occurs m = .established) ∧
        ((f.heard m).serviceUsers = .negated ∨
          ((f.heard m).servedTownship = .negated ∧
           (f.heard m).localCountyDepartment = .negated))) ∧
      a.institutionOrStaff = .established := by
  rw [(corrective_measures _ _).1, FactStatus.and_eq_established_iff]
  change (((f.townshipStaffInListedRegime.and (f.occurs m)).and
    (missingOpinion.expected f.mode (f.heard m))) = .established ∧ _) ↔ _
  rw [hm, FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff,
    unresolved_omission_iff]

/-- 同一乡管机构，业务考核已听全，晋升只听乡镇和服务对象，聘用未发生。
归责于推广部门并确定其他直接责任人员时，依法给予处分，本例不触发第35条的限期改正。 -/
example :
    let f : PersonnelFile :=
      ⟨.established, some .townshipWithGuidance,
        fun m => if m = .appointment then .negated else .established,
        fun m => ⟨.established,
          if m = .businessAssessment then .established else .negated, .established⟩⟩
    let a : Attribution := ⟨.established, .negated, .negated, .established⟩
    omission.expected f .businessAssessment = .negated ∧
    omission.expected f .appointment = .negated ∧
    response.expected (omission.expected f .promotion) a .discipline = .established ∧
    response.expected (omission.expected f .promotion) a .timedCorrection = .negated := by decide

/-- 两制均漏听服务对象。人员范围待核时尚不能认定违反听取意见义务。
范围核实后，若只查明个人直接责任身份，仍须核定机构或部门对该事项的职责。 -/
example :
    let f : PersonnelFile :=
      ⟨.undetermined, none, fun _ => .established,
        fun _ => ⟨.established, .established, .negated⟩⟩
    let breach := omission.expected { f with townshipStaffInListedRegime := .established } .promotion
    let a : Attribution := ⟨.negated, .undetermined, .established, .negated⟩
    omission.expected f .promotion = .undetermined ∧
    breach = .established ∧
    response.expected breach a .timedCorrection = .undetermined ∧
    response.expected breach a .discipline = .undetermined := by decide

/-- 晋升时已充分听取县级部门和服务对象，乡镇政府未听或待核。
即使机构职责和个人直接责任身份明确，两制待分时仍不能排除或肯定三项后果。 -/
example (town : FactStatus) (ht : town ≠ .established) :
    let f : PersonnelFile :=
      ⟨.established, none, fun m => if m = .promotion then .established else .negated,
        fun _ => ⟨town, .established, .established⟩⟩
    let a : Attribution := ⟨.negated, .established, .negated, .established⟩
    let breach := omission.expected f .promotion
    breach = .undetermined ∧
    response.expected breach a .timedCorrection = .undetermined ∧
    response.expected breach a .publicCriticism = .undetermined ∧
    response.expected breach a .discipline = .undetermined := by
  cases town <;> first | contradiction | decide

/-- 机构漏建工作责任制度，人员直接责任未查清。 -/
example :
    let breach := systemFailure.expected ⟨.negated, .negated, .negated, .established⟩
      (fun k => if k = .workResponsibility then .negated else .established)
    let a : Attribution := ⟨.negated, .established, .undetermined, .negated⟩
    response.expected breach a .publicCriticism = .established ∧
    response.expected breach a .discipline = .undetermined := by decide

/-- 两路均听全时无需猜测体制。归责信息待定也不能凭空产生处分。 -/
example : response.expected
    (missingOpinion.expected none ⟨.established, .established, .established⟩)
    ⟨.undetermined, .undetermined, .established, .negated⟩ .discipline = .negated := by decide

end CnLaw.Semantics.Economic.AgriculturalTechExtension.PersonnelReview
