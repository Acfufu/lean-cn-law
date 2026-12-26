import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国家庭教育促进法》第六至八条的公共协作
2021-10-23 通过，依第五十五条自 2022-01-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_5e7f62e58b53493da4a434e840eef947.html

仅处理已确认适用该版的单一主体、身份、事项和期间。先按六个规范核对原文，
再查职能或义务范围及本项证据。否定须有反证，材料不足或冲突填未定。
第六条的职能记录不推导违法，第七、八条也不据此裁断责任或全年履职。
-/

namespace CnLaw.Semantics.Social.FamilyEducation.PublicCoordination
open CnLaw CnLaw.Organization FactStatus

/-- 按原文顺序区分核查项。鼓励和支持分别取证，不要求购买成交。 -/
@[legal_model, legal_action] inductive Task where
  | guide | mechanism
  | organize | coordinate | instruct | supervise
  | resources | network | daily | departmental
  | plan | system | catalogue | budget | encourage | support
  | functions | linkage | jointly
  deriving DecidableEq

@[legal_source] def firstParagraph : LawSource.SourceText where
  provision := ⟨.registered "cn_06_028", "2021-10-23", .ordinary 6, "1"⟩
  quotation := "各级人民政府指导家庭教育工作，建立健全家庭学校社会协同育人机制。县级以上人民政府负责妇女儿童工作的机构，组织、协调、指导、督促有关部门做好家庭教育工作。"

@[legal_model] def government : LegalModel (List Task) :=
  firstParagraph.literalModel "指导工作和建立健全机制分查。" "各级政府均在范围内。" [.guide, .mechanism]

@[legal_model] def governmentMap : LegalModel.EnumerationMapping government :=
  government.mapSingleExplicit "指导家庭教育工作，建立健全家庭学校社会协同育人机制" [.guide, .mechanism]

@[norm_projection] def governmentProjection : LegalModel.EnumerationProjection government :=
  governmentMap.statement .authority "各级人民政府"
    (paragraphRelations := [.authority, .authority])

@[legal_model] def office : LegalModel (List Task) :=
  firstParagraph.literalModel "四项均指向有关部门的家庭教育工作。" "层级取所属政府，不能用妇联身份替代。"
    [.organize, .coordinate, .instruct, .supervise]

@[legal_model] def officeMap : LegalModel.EnumerationMapping office :=
  office.mapSingleExplicit "组织、协调、指导、督促有关部门做好家庭教育工作"
    [.organize, .coordinate, .instruct, .supervise]

@[norm_projection] def officeProjection : LegalModel.EnumerationProjection office :=
  officeMap.statement .authority "县级以上人民政府负责妇女儿童工作的机构"
    (paragraphRelations := [.authority, .authority])

@[legal_source] def serviceText : LawSource.SourceText where
  provision := ⟨.registered "cn_06_028", "2021-10-23", .ordinary 6, "2"⟩
  quotation := "教育行政部门、妇女联合会统筹协调社会资源，协同推进覆盖城乡的家庭教育指导服务体系建设，并按照职责分工承担家庭教育工作的日常事务。"

@[legal_model] def service : LegalModel (List Task) :=
  serviceText.literalModel "两类主体分别核对，分工限定日常事务。" "协同推进不要求体系已经建成。"
    [.resources, .network, .daily]

@[legal_model] def serviceMap : LegalModel.EnumerationMapping service :=
  service.mapSingleExplicit
    "统筹协调社会资源，协同推进覆盖城乡的家庭教育指导服务体系建设，并按照职责分工承担家庭教育工作的日常事务"
    [.resources, .network, .daily]

@[norm_projection] def serviceProjection : LegalModel.EnumerationProjection service :=
  serviceMap.statement .authority "教育行政部门、妇女联合会"
    (variants := [(fun t => t.replace "覆盖城乡" "覆盖城市", none),
      (fun t => t.replace "按照职责分工" "", none)])

@[legal_source] def departmentText : LawSource.SourceText where
  provision := ⟨.registered "cn_06_028", "2021-10-23", .ordinary 6, "3"⟩
  quotation := "县级以上精神文明建设部门和县级以上人民政府公安、民政、司法行政、人力资源和社会保障、文化和旅游、卫生健康、市场监督管理、广播电视、体育、新闻出版、网信等有关部门在各自的职责范围内做好家庭教育工作。"

@[legal_model] def department : LegalModel (List Task) :=
  departmentText.literalModel "两类部门各查层级及自身职责。" "未列部门须另核有关性。" [.departmental]

@[legal_model] def departmentMap : LegalModel.EnumerationMapping department :=
  department.mapSingleExplicit "在各自的职责范围内做好家庭教育工作" [.departmental]

@[norm_projection] def departmentProjection : LegalModel.EnumerationProjection department :=
  departmentMap.statement .authority
    "县级以上精神文明建设部门和县级以上人民政府公安、民政、司法行政、人力资源和社会保障、文化和旅游、卫生健康、市场监督管理、广播电视、体育、新闻出版、网信等有关部门"

/-- 第三款政府部门明列部分，按原文次序。精神文明建设部门另有独立层级。 -/
@[legal_model, legal_non_action] inductive Sector where
  | police | civil | justice | labour | culture | health | market | broadcasting | sports | press | cyberspace
  deriving DecidableEq

@[legal_model] def sectors : LegalModel (List Sector) :=
  departmentText.literalModel "逐项识别政府部门所属领域。" "仅取明列部分，不从等字推定其余部门相关。"
    [.police, .civil, .justice, .labour, .culture, .health, .market, .broadcasting, .sports, .press, .cyberspace]

@[legal_model] def sectorMap : LegalModel.EnumerationMapping sectors :=
  { entries := [("公安", [.police]), ("民政", [.civil]), ("司法行政", [.justice]),
      ("人力资源和社会保障", [.labour]), ("文化和旅游", [.culture]), ("卫生健康", [.health]),
      ("市场监督管理", [.market]), ("广播电视", [.broadcasting]), ("体育", [.sports]),
      ("新闻出版", [.press]), ("网信", [.cyberspace])] }

@[norm_projection] def sectorProjection : LegalModel.EnumerationProjection sectors :=
  sectorMap.subject .authority "在各自的职责范围内做好家庭教育工作"
    (decode := sectorMap.decodeStrippedSplit "、" "县级以上精神文明建设部门和县级以上人民政府" "等有关部门" "" "")

@[legal_source] def planningText : LawSource.SourceText where
  provision := ⟨.registered "cn_06_028", "2021-10-23", .ordinary 7, "1"⟩
  quotation := "县级以上人民政府应当制定家庭教育工作专项规划，将家庭教育指导服务纳入城乡公共服务体系和政府购买服务目录，将相关经费列入财政预算，鼓励和支持以政府购买服务的方式提供家庭教育指导。"

@[legal_model] def planning : LegalModel (List Task) :=
  planningText.literalModel "专项规划、体系、目录、相关经费预算及鼓励与支持购买方式逐项核实。"
    "共用政府层级，各项无先后门槛。" [.plan, .system, .catalogue, .budget, .encourage, .support]

@[legal_model] def planningMap : LegalModel.EnumerationMapping planning :=
  planning.mapSingleExplicit
    "应当制定家庭教育工作专项规划，将家庭教育指导服务纳入城乡公共服务体系和政府购买服务目录，将相关经费列入财政预算，鼓励和支持以政府购买服务的方式提供家庭教育指导"
    [.plan, .system, .catalogue, .budget, .encourage, .support]

@[norm_projection] def planningProjection : LegalModel.EnumerationProjection planning :=
  planningMap.statement .duty "县级以上人民政府"
    (decode := planningMap.decodeExact
      "制定家庭教育工作专项规划，将家庭教育指导服务纳入城乡公共服务体系和政府购买服务目录，将相关经费列入财政预算，鼓励和支持以政府购买服务的方式提供家庭教育指导"
      "应当制定家庭教育工作专项规划，将家庭教育指导服务纳入城乡公共服务体系和政府购买服务目录，将相关经费列入财政预算，鼓励和支持以政府购买服务的方式提供家庭教育指导")
    (wrongActors := ["各级人民政府"])
    (variants := [(fun t => t.replace "和政府购买服务目录" "", none),
      (fun t => t.replace "将相关经费列入财政预算，" "", none)])

@[legal_source] def judicialText : LawSource.SourceText where
  provision := ⟨.registered "cn_06_028", "2021-10-23", .ordinary 8, "1"⟩
  quotation := "人民法院、人民检察院发挥职能作用，配合同级人民政府及其有关部门建立家庭教育工作联动机制，共同做好家庭教育工作。"

@[legal_model] def judicial : LegalModel (List Task) :=
  judicialText.literalModel "法院、检察院分别核对三项，同级限定配合对象。"
    "仅查本次建机制配合，不以办理案件、机制建成或达到县级为条件。" [.functions, .linkage, .jointly]

@[legal_model] def judicialMap : LegalModel.EnumerationMapping judicial :=
  judicial.mapSingleExplicit
    "发挥职能作用，配合同级人民政府及其有关部门建立家庭教育工作联动机制，共同做好家庭教育工作"
    [.functions, .linkage, .jointly]

@[norm_projection] def judicialProjection : LegalModel.EnumerationProjection judicial :=
  judicialMap.statement .duty "人民法院、人民检察院"
    (variants := [(fun t => t.replace "同级" "", none),
      (fun t => t.replace "及其有关部门" "", none)])

/-- 按法定身份核查，区分政府自身层级、机构所属政府层级和两类部门各自的层级。 -/
@[legal_model, legal_non_action] inductive Capacity where
  | anyGovernment | womenChildrenOffice | education | federation
  | civilization | relatedDepartment | countyGovernment | court | procuratorate
  deriving DecidableEq

@[legal_model] def governmentActors : LegalModel (List Capacity) :=
  government.withExpected [.anyGovernment] "各级政府均可适用。"

@[legal_model] def governmentActorsMap : LegalModel.EnumerationMapping governmentActors :=
  governmentActors.mapSingleExplicit "各级人民政府" [.anyGovernment]

@[norm_projection] def governmentActorsProjection : LegalModel.EnumerationProjection governmentActors :=
  governmentActorsMap.subject .authority "指导家庭教育工作，建立健全家庭学校社会协同育人机制"
    (paragraphRelations := [.authority, .authority])

@[legal_model] def officeActors : LegalModel (List Capacity) :=
  office.withExpected [.womenChildrenOffice] "核查机构及其所属政府的层级。"

@[legal_model] def officeActorsMap : LegalModel.EnumerationMapping officeActors :=
  officeActors.mapSingleExplicit "县级以上人民政府负责妇女儿童工作的机构" [.womenChildrenOffice]

@[norm_projection] def officeActorsProjection : LegalModel.EnumerationProjection officeActors :=
  officeActorsMap.subject .authority "组织、协调、指导、督促有关部门做好家庭教育工作"
    (paragraphRelations := [.authority, .authority])

@[legal_model] def serviceActors : LegalModel (List Capacity) :=
  service.withExpected [.education, .federation] "两类主体分别适用。"

@[legal_model] def serviceActorsMap : LegalModel.EnumerationMapping serviceActors :=
  { entries := [("教育行政部门", [.education]), ("妇女联合会", [.federation])] }

@[norm_projection] def serviceActorsProjection : LegalModel.EnumerationProjection serviceActors :=
  serviceActorsMap.subject .authority "统筹协调社会资源，协同推进覆盖城乡的家庭教育指导服务体系建设，并按照职责分工承担家庭教育工作的日常事务"
    (decode := serviceActorsMap.decodeSplit "、" "" "")

@[legal_model] def departmentActors : LegalModel (List Capacity) :=
  department.withExpected [.civilization, .relatedDepartment] "两类部门独立核对，政府有关部门保留开放范围。"

@[legal_model] def departmentActorsMap : LegalModel.EnumerationMapping departmentActors :=
  departmentActors.mapSingleExplicit "县级以上精神文明建设部门和县级以上人民政府公安、民政、司法行政、人力资源和社会保障、文化和旅游、卫生健康、市场监督管理、广播电视、体育、新闻出版、网信等有关部门" [.civilization, .relatedDepartment]

@[norm_projection] def departmentActorsProjection : LegalModel.EnumerationProjection departmentActors :=
  departmentActorsMap.subject .authority "在各自的职责范围内做好家庭教育工作"

@[legal_model] def planningActors : LegalModel (List Capacity) :=
  planning.withExpected [.countyGovernment] "仅限县级以上人民政府。"

@[legal_model] def planningActorsMap : LegalModel.EnumerationMapping planningActors :=
  planningActors.mapSingleExplicit "县级以上人民政府" [.countyGovernment]

@[norm_projection] def planningActorsProjection : LegalModel.EnumerationProjection planningActors :=
  planningActorsMap.subject .duty "制定家庭教育工作专项规划，将家庭教育指导服务纳入城乡公共服务体系和政府购买服务目录，将相关经费列入财政预算，鼓励和支持以政府购买服务的方式提供家庭教育指导"

@[legal_model] def judicialActors : LegalModel (List Capacity) :=
  judicial.withExpected [.court, .procuratorate] "法院和检察院各自适用。"

@[legal_model] def judicialActorsMap : LegalModel.EnumerationMapping judicialActors :=
  { entries := [("人民法院", [.court]), ("人民检察院", [.procuratorate])] }

open CnLaw.Semantics.OrganizationAuthority in
@[legal_model, legal_organization_use] def judicialActorRefs :
    OrganizationReferences judicialActorsMap :=
  ⟨fun
    | .court => some (.organizationType peopleCourtType)
    | .procuratorate => some (.organizationType peopleProcuratorateType)
    | _ => none⟩

open CnLaw.Semantics.OrganizationAuthority in
example :
    judicialActorRefs.referent .court = some (.organizationType peopleCourtType) ∧
    judicialActorRefs.referent .procuratorate = some (.organizationType peopleProcuratorateType) := by
  decide

@[norm_projection] def judicialActorsProjection : LegalModel.EnumerationProjection judicialActors :=
  judicialActorsMap.subject .duty "发挥职能作用，配合同级人民政府及其有关部门建立家庭教育工作联动机制，共同做好家庭教育工作"
    (decode := judicialActorsMap.decodeSplit "、" "" "")

/-- 共享词汇只取较宽的动作成分。指导、鼓励、支持的具体方式和对象以本法原句为准。 -/
@[legal_model] def vocabulary : LegalModel (Task → List Shared.ActionVocabulary.Action) :=
  government.withRelatedSources
    [(serviceText, "资源、体系与日常事务"),
     (departmentText, "部门职责"), (planningText, "专项规划与服务保障"), (judicialText, "法检协作")]
    (fun
      | .guide | .instruct => [.lead]
      | .mechanism => [.establish, .implement]
      | .organize => [.organize]
      | .coordinate | .resources => [.organize, .cooperate]
      | .supervise => [.supervise]
      | .network | .jointly => [.cooperate, .conduct]
      | .daily => [.beResponsible]
      | .departmental | .functions => [.conduct]
      | .plan => [.prepare]
      | .system | .catalogue | .budget => [.implement]
      | .encourage | .support => [.takeMeasure]
      | .linkage => [.cooperate, .establish])
    "仅索引抽象动作，不推出额外的领导权或机制建成结果。" "限本法第六至八条。"

/-- 主体含本次所查身份，期间为已审核档期的标识。 -/
@[legal_model] structure Scope where
  actor : String
  matter : String
  period : String
  deriving DecidableEq

/-- 只表达相对法定门槛的位置。同级对应关系另行核实。 -/
@[legal_model, legal_non_action] inductive Tier where
  | below | county | higher | unknown
  deriving DecidableEq

attribute [legal_auxiliary "县级以下用于检验第七条门槛外的输入，第六条各级政府职能仍须核对"] Tier.below
attribute [legal_auxiliary "层级证据不足时保留待核，原文没有另设行政层级"] Tier.unknown

@[legal_model] def coveredTiers : LegalModel (List Tier) :=
  planningText.literalModel "县级以上含本级和高于县级两种情形。" "只区分相对门槛，不据此认定同级。"
    [.county, .higher]

@[legal_model] def coveredTiersMap : LegalModel.EnumerationMapping coveredTiers :=
  coveredTiers.mapSingleExplicit "县级以上" [.county, .higher]

@[legal_model] def countyThreshold : LegalModel (Tier → FactStatus) :=
  LegalModel.literal planningText "县级以上包含县级本级。" "未知层级不排除适用。"
    (fun t => if t = .unknown then undetermined
      else FactStatus.ofBool (decide (t ∈ coveredTiers.expected)))
    (supporting := [office.asRelatedSupport "所属政府层级", department.asRelatedSupport "分别核层级"])

/-- 同一主体按身份核实。已知明列领域时仍须核政府部门身份、所属层级与职责范围。
未确认领域时由 relevant 单独记录有关性，包括有依据的未列情形。 -/
@[legal_model] structure Roles where
  govt : FactStatus
  governmentTier : Tier
  womenChildrenOffice : FactStatus
  parentTier : Tier
  education : FactStatus
  federation : FactStatus
  assigned : FactStatus
  civilization : FactStatus
  civilizationTier : Tier
  civilizationScope : FactStatus
  governmentDept : FactStatus
  deptTier : Tier
  sector : Option Sector
  relevant : FactStatus
  deptScope : FactStatus
  court : FactStatus
  procuratorate : FactStatus

/-- 每一行限一个具体部门，就当前政府、法检主体、机制和期间分别查证。 -/
@[legal_model] structure DepartmentContact where
  belongs : FactStatus
  relevant : FactStatus
  cooperated : FactStatus

@[legal_model] structure Cooperation where
  peer : FactStatus
  withGov : FactStatus
  departments : List DepartmentContact
  closed : Option { ref : String // ref ≠ "" }

@[legal_model] def departmentEvidence : LegalModel (Cooperation → FactStatus) :=
  LegalModel.literal judicialText "其有关部门须归属所配合的政府。" "只判断能否找到一条匹配记录。"
    (fun p =>
      (FactStatus.any (p.departments.map fun x =>
        x.belongs.and (x.relevant.and x.cooperated))).or
        (if p.closed.isSome then negated else undetermined))
    (externalFacts := ["部门身份及归属、有关性、配合建机制的事实与该政府下的穷尽凭据。"])

theorem same_department (p : Cooperation) :
    departmentEvidence.expected p = established ↔
      ∃ x ∈ p.departments, x.belongs = established ∧ x.relevant = established ∧
        x.cooperated = established := by
  cases h : p.closed <;>
    simp [departmentEvidence, LegalModel.literal, h, or_eq_established_iff,
      any_eq_established_iff, and_eq_established_iff]

theorem departments_excluded (p : Cooperation) :
    departmentEvidence.expected p = negated ↔
      p.closed.isSome = true ∧ ∀ x ∈ p.departments, x.belongs = negated ∨
        x.relevant = negated ∨ x.cooperated = negated := by
  cases h : p.closed <;>
    simp [departmentEvidence, LegalModel.literal, h, or_eq_negated_iff,
      any_eq_negated_iff, and_eq_negated_iff]

/-- 候选政府按标识查同一归并结果。穷尽凭据须经人工核实涵盖本事项所有可能对象。
无凭据时，即使表空也保留未定。 -/
@[legal_model] structure Search where
  governments : List String
  record : String → Cooperation
  exhaustion : Option { ref : String // ref ≠ "" }

@[legal_model] def linkageEvidence : LegalModel (Search → FactStatus) :=
  LegalModel.literal judicialText "配合证据须在同一政府及其有关部门上同时成立。"
    "限一次配合。穷尽只用于排除全部候选，不能替代逐项证据。"
    (fun s =>
      (FactStatus.any (s.governments.map fun g =>
        let p := s.record g
        p.peer.and (p.withGov.and (departmentEvidence.expected p)))).or
          (if s.exhaustion.isSome then .negated else .undetermined))
    (externalFacts := ["按政府归并多份材料，核实同级、部门归属、配合内容与穷尽凭据。"])

/-- 同一事项下的证据。conduct 只用于联动以外的项目。 -/
@[legal_model] structure Dossier where
  roles : Scope → Roles
  conduct : Scope → Task → FactStatus
  search : Scope → Search

/-- 依次给出适用、适用且有本项行为、适用且本项行为确定缺失。 -/
@[legal_model] structure Finding where
  applies : FactStatus
  present : FactStatus
  absent : FactStatus

@[legal_model] def review : LegalModel (Dossier → Scope → Task → Finding) :=
  LegalModel.literal firstParagraph "按主体及各自层级和分工筛选，用本项证据分别判断有无行为。"
    "六条只核职能，七、八条核义务。适用被排除时后两项均否。"
    (fun d k t =>
      let a := d.roles k
      let check : Capacity → FactStatus := fun
        | .anyGovernment => a.govt
        | .womenChildrenOffice => a.womenChildrenOffice.and (countyThreshold.expected a.parentTier)
        | .education => a.education
        | .federation => a.federation
        | .civilization => (a.civilization.and (countyThreshold.expected a.civilizationTier)).and a.civilizationScope
        | .relatedDepartment =>
          let related := match a.sector with
            | some x => FactStatus.ofBool (decide (x ∈ sectors.expected))
            | none => a.relevant
          ((a.governmentDept.and (countyThreshold.expected a.deptTier)).and related).and a.deptScope
        | .countyGovernment => a.govt.and (countyThreshold.expected a.governmentTier)
        | .court => a.court
        | .procuratorate => a.procuratorate
      let applies := fun (actors : List Capacity) => match actors with
        | [] => undetermined
        | x :: xs => xs.foldl (fun r y => r.or (check y)) (check x)
      let eligible := match t with
        | .guide | .mechanism => applies governmentActors.expected
        | .organize | .coordinate | .instruct | .supervise => applies officeActors.expected
        | .resources | .network => applies serviceActors.expected
        | .daily => (applies serviceActors.expected).and a.assigned
        | .departmental => applies departmentActors.expected
        | .plan | .system | .catalogue | .budget | .encourage | .support => applies planningActors.expected
        | .functions | .linkage | .jointly => applies judicialActors.expected
      let proofStatus := if t = .linkage then linkageEvidence.expected (d.search k) else d.conduct k t
      ⟨eligible, eligible.and proofStatus, eligible.and proofStatus.not⟩)
    (supporting := [service.asRelatedSupport "职责分工",
      department.asRelatedSupport "两类部门各自职责", planning.asRelatedSupport "县级以上政府六项",
      judicial.asRelatedSupport "分别核对法院和检察院"])
    (externalFacts := ["经核实的主体、期间、事项、层级、部门领域及职责、分工和各项行为证据。",
      "领域冲突时不填明列值，有关性未明填未定。联动按同一事项及政府核实。"])

/-- 第六条第一款同一款内的两组主体分开核对。 -/
theorem government_and_office (d : Dossier) (k : Scope) :
    let a := d.roles k
    let row := fun (s : FactStatus) (t : Task) =>
      Finding.mk s (s.and (d.conduct k t)) (s.and (d.conduct k t).not)
    let o := a.womenChildrenOffice.and (countyThreshold.expected a.parentTier)
    (government.expected ++ office.expected).map (review.expected d k) =
      [row a.govt .guide, row a.govt .mechanism, row o .organize, row o .coordinate,
       row o .instruct, row o .supervise] := rfl

theorem service_assignment (d : Dossier) (k : Scope) :
    let s := (d.roles k).education.or (d.roles k).federation
    let row := fun (z : FactStatus) (t : Task) =>
      Finding.mk z (z.and (d.conduct k t)) (z.and (d.conduct k t).not)
    service.expected.map (review.expected d k) =
      [row s .resources, row s .network, row (s.and (d.roles k).assigned) .daily] := rfl

/-- 已核明列领域时无需再推定有关性。两类部门不能互借层级或职责。 -/
theorem separate_departments (d : Dossier) (k : Scope) :
    let a := d.roles k
    let r := match a.sector with | some _ => established | none => a.relevant
    let s := ((a.civilization.and (countyThreshold.expected a.civilizationTier)).and a.civilizationScope).or
      (((a.governmentDept.and (countyThreshold.expected a.deptTier)).and r).and a.deptScope)
    let e := d.conduct k .departmental
    department.expected.map (review.expected d k) = [⟨s, s.and e, s.and e.not⟩] := by
  cases h : (d.roles k).sector with
  | none => simp [review, LegalModel.literal, departmentActors, LegalModel.withExpected,
      department, LawSource.SourceText.literalModel, h]
  | some x => cases x <;> simp [review, LegalModel.literal, departmentActors, LegalModel.withExpected,
      department, LawSource.SourceText.literalModel, h, sectors, ofBool]

/-- 第六条第三款。排除精神文明建设部门身份后，政府部门未核明列领域时，
即使层级、职责均成立，有关性仍须独立取证，未定不会被当成否定。 -/
theorem open_department (d : Dossier) (k : Scope)
    (other : (d.roles k).civilization = negated)
    (gov : (d.roles k).governmentDept = established)
    (level : (countyThreshold.expected (d.roles k).deptTier) = established)
    (scope : (d.roles k).deptScope = established)
    (unlisted : (d.roles k).sector = none) :
    let r := (d.roles k).relevant
    let e := d.conduct k .departmental
    review.expected d k .departmental = ⟨r, r.and e, r.and e.not⟩ := by
  have h := separate_departments d k
  simp [department, LawSource.SourceText.literalModel, LegalModel.literal, other, gov,
    level, scope, unlisted, negated_and, negated_or, established_and, and_established] at h
  exact h

theorem planning_items (d : Dossier) (k : Scope) :
    let s := (d.roles k).govt.and (countyThreshold.expected (d.roles k).governmentTier)
    let row := fun (t : Task) => Finding.mk s (s.and (d.conduct k t)) (s.and (d.conduct k t).not)
    planning.expected.map (review.expected d k) =
      [row .plan, row .system, row .catalogue, row .budget, row .encourage, row .support] := rfl

theorem level_boundary (d : Dossier) (k : Scope) (g : (d.roles k).govt = established) :
    (review.expected d k .guide).applies = established ∧
    (review.expected d k .mechanism).applies = established ∧
    (review.expected d k .budget).applies = (countyThreshold.expected (d.roles k).governmentTier) := by
  simp [review, LegalModel.literal, governmentActors, planningActors, LegalModel.withExpected, g, established_and]

/-- 县级本级与更高层级均适用六项。即使已经有行动，层级待核仍不能确认适用。 -/
theorem inclusive_planning (d : Dossier) (k : Scope) (g : (d.roles k).govt = established)
    (t : Task) (member : t ∈ planning.expected) :
    let e := d.conduct k t
    review.expected d k t = match (d.roles k).governmentTier with
      | .below => ⟨negated, negated, negated⟩
      | .county | .higher => ⟨established, e, e.not⟩
      | .unknown => ⟨undetermined, undetermined.and e, undetermined.and e.not⟩ := by
  have h : review.expected d k t =
      let a := (d.roles k).govt.and (countyThreshold.expected (d.roles k).governmentTier)
      let e := d.conduct k t
      Finding.mk a (a.and e) (a.and e.not) := by
    simp [planning, LawSource.SourceText.literalModel, LegalModel.literal] at member
    rcases member with rfl | rfl | rfl | rfl | rfl | rfl <;> rfl
  rw [h, g]
  cases (d.roles k).governmentTier <;>
    simp [countyThreshold, coveredTiers, LawSource.SourceText.literalModel, FactStatus.ofBool,
      LegalModel.literal, established_and, negated_and]

/-- 第七条前四项的合并取证结果。鼓励和支持仍各自报告，不评价采购结果。 -/
@[legal_model] def planningEvidence : LegalModel (Dossier → Scope → FactStatus) :=
  LegalModel.literal planningText "对同一政府合查规划、两处纳入和经费预算。"
    "只汇总适用且有行为的证据，不能据否定结论直接追责。"
    (fun d k =>
      let hit := fun t => (review.expected d k t).present
      (hit .plan).and ((hit .system).and ((hit .catalogue).and (hit .budget))))

theorem planning_complete (d : Dossier) (k : Scope) :
    planningEvidence.expected d k = established ↔
      (d.roles k).govt = established ∧
      ((d.roles k).governmentTier = .county ∨ (d.roles k).governmentTier = .higher) ∧
      d.conduct k .plan = established ∧ d.conduct k .system = established ∧
      d.conduct k .catalogue = established ∧ d.conduct k .budget = established := by
  cases h : (d.roles k).governmentTier <;>
    simp [planningEvidence, review, LegalModel.literal, planningActors, LegalModel.withExpected,
      countyThreshold, coveredTiers, LawSource.SourceText.literalModel, FactStatus.ofBool, h,
      and_eq_established_iff] <;> grind

/-- 合查被排除须有确定的反面事实。层级或材料待核本身不足以排除。 -/
theorem planning_excluded (d : Dossier) (k : Scope) :
    planningEvidence.expected d k = negated ↔
      (d.roles k).govt = negated ∨ (d.roles k).governmentTier = .below ∨
      d.conduct k .plan = negated ∨ d.conduct k .system = negated ∨
      d.conduct k .catalogue = negated ∨ d.conduct k .budget = negated := by
  cases h : (d.roles k).governmentTier <;>
    simp [planningEvidence, review, LegalModel.literal, planningActors, LegalModel.withExpected,
      countyThreshold, coveredTiers, LawSource.SourceText.literalModel, FactStatus.ofBool, h,
      and_eq_negated_iff] <;> grind

/-- 身份、层级、规划和公共服务体系已核实后，目录与预算仍须分别核查。 -/
theorem catalogue_and_budget (d : Dossier) (k : Scope)
    (gov : (d.roles k).govt = established)
    (level : (d.roles k).governmentTier = .county ∨ (d.roles k).governmentTier = .higher)
    (p : d.conduct k .plan = established) (s : d.conduct k .system = established) :
    planningEvidence.expected d k = (d.conduct k .catalogue).and (d.conduct k .budget) := by
  rcases level with level | level <;>
    simp [planningEvidence, review, LegalModel.literal, planningActors, LegalModel.withExpected,
      countyThreshold, coveredTiers, LawSource.SourceText.literalModel, FactStatus.ofBool,
      gov, level, p, s, established_and]

theorem catalogue_decides (d : Dossier) (k : Scope)
    (gov : (d.roles k).govt = established)
    (level : (d.roles k).governmentTier = .county)
    (p : d.conduct k .plan = established) (s : d.conduct k .system = established)
    (b : d.conduct k .budget = established) :
    planningEvidence.expected d k = d.conduct k .catalogue := by
  rw [catalogue_and_budget d k gov (.inl level) p s, b, and_established]

/-- 只改一个主体、事项和期间的目录证据。其余项目及其他档期保留全部输出。 -/
theorem catalogue_update (d : Dossier) (k : Scope) (v : FactStatus)
    (g : (d.roles k).govt = established) (c : (countyThreshold.expected (d.roles k).governmentTier) = established) :
    let next := { d with conduct := fun j t =>
      if j = k ∧ t = .catalogue then v else d.conduct j t }
    review.expected next k .catalogue = ⟨established, v, v.not⟩ ∧
    ∀ j t, ¬ (j = k ∧ t = .catalogue) → review.expected next j t = review.expected d j t := by
  constructor
  · simp [review, LegalModel.literal, planningActors, LegalModel.withExpected, g, c, established_and]
  · intro j t h
    simp only [review, LegalModel.literal, ite_eq_right h]

theorem judicial_items (d : Dossier) (k : Scope) :
    let s := (d.roles k).court.or (d.roles k).procuratorate
    let row := fun (e : FactStatus) => Finding.mk s (s.and e) (s.and e.not)
    judicial.expected.map (review.expected d k) =
      [row (d.conduct k .functions), row (linkageEvidence.expected (d.search k)),
       row (d.conduct k .jointly)] := rfl

/-- 第八条。即使两份档案的共同工作材料不同，同一身份及配合记录给出相同的联动判断。 -/
theorem linkage_independent (d d' : Dossier) (k : Scope)
    (court : (d.roles k).court = (d'.roles k).court)
    (proc : (d.roles k).procuratorate = (d'.roles k).procuratorate)
    (same : d.search k = d'.search k) :
    review.expected d k .linkage = review.expected d' k .linkage := by
  simp only [review, LegalModel.literal, judicialActors, LegalModel.withExpected,
    List.foldl_cons, List.foldl_nil, ite_true, court, proc, same]

theorem same_government (s : Search) :
    linkageEvidence.expected s = established ↔
      ∃ g ∈ s.governments, (s.record g).peer = established ∧
        (s.record g).withGov = established ∧ departmentEvidence.expected (s.record g) = established := by
  cases h : s.exhaustion <;>
    simp [linkageEvidence, LegalModel.literal, h, or_eq_established_iff,
      any_eq_established_iff, and_eq_established_iff]

theorem exhausted_search (s : Search) :
    linkageEvidence.expected s = negated ↔
      s.exhaustion.isSome = true ∧ ∀ g ∈ s.governments, (s.record g).peer = negated ∨
        (s.record g).withGov = negated ∨ departmentEvidence.expected (s.record g) = negated := by
  cases h : s.exhaustion <;>
    simp [linkageEvidence, LegalModel.literal, h, or_eq_negated_iff, any_eq_negated_iff,
      and_eq_negated_iff]

theorem unresolved_search (s : Search) :
    linkageEvidence.expected s = undetermined ↔
      (¬ ∃ g ∈ s.governments, (s.record g).peer = established ∧
        (s.record g).withGov = established ∧ departmentEvidence.expected (s.record g) = established) ∧
      ¬ (s.exhaustion.isSome = true ∧ ∀ g ∈ s.governments, (s.record g).peer = negated ∨
        (s.record g).withGov = negated ∨ departmentEvidence.expected (s.record g) = negated) :=
  eq_undetermined_iff_of_established_negated (same_government s) (exhausted_search s)

/-- 已核法院或检察院身份，同一政府的部门配合补齐后，本次配合成立。
不要求其他候选已穷尽，也不以另一机关的身份为条件。 -/
theorem complete_partner (d : Dossier) (k : Scope) (g : String)
    (role : (d.roles k).court = established ∨ (d.roles k).procuratorate = established)
    (member : g ∈ (d.search k).governments)
    (peer : ((d.search k).record g).peer = established)
    (gov : ((d.search k).record g).withGov = established)
    (depts : departmentEvidence.expected ((d.search k).record g) = established) :
    review.expected d k .linkage = ⟨established, established, negated⟩ := by
  have hit : linkageEvidence.expected (d.search k) = established :=
    (same_government (d.search k)).mpr ⟨g, member, peer, gov, depts⟩
  have eligible : (d.roles k).court.or (d.roles k).procuratorate = established :=
    (or_eq_established_iff _ _).mpr role
  let a := (d.roles k).court.or (d.roles k).procuratorate
  let e := linkageEvidence.expected (d.search k)
  change Finding.mk a (a.and e) (a.and e.not) = ⟨established, established, negated⟩
  dsimp only [a, e]
  rw [eligible, hit]
  rfl

/-- 政府的查询顺序与重复记录不影响任一三态结论。 -/
theorem government_membership (s : Search) (xs : List String)
    (same : ∀ x, x ∈ xs ↔ x ∈ s.governments) :
    linkageEvidence.expected {s with governments := xs} = linkageEvidence.expected s := by
  have yes := same_government {s with governments := xs}
  have no := exhausted_search {s with governments := xs}
  simp only [same, ← same_government s, ← exhausted_search s] at yes no
  cases h : linkageEvidence.expected s <;> cases h' : linkageEvidence.expected {s with governments := xs} <;>
    simp_all

/-- 已进公共服务体系、明确未进目录、预算材料缺失。层级变化不改变指导职能。 -/
example :
    let k : Scope := ⟨"政府甲", "指导服务", "本期"⟩
    let test := fun tier =>
      let d : Dossier :=
        ⟨fun _ => ⟨established, tier, negated, .unknown, negated, negated, undetermined,
          negated, .unknown, undetermined, negated, .unknown, none, undetermined,
          undetermined, negated, negated⟩,
         fun _ t => match t with
           | .system | .plan => established
           | .catalogue => negated
           | _ => undetermined,
         fun _ => ⟨[], fun _ => ⟨undetermined, undetermined, [], none⟩, none⟩⟩
      let row := review.expected d k
      [(row .guide).applies, (row .system).present, (row .catalogue).absent,
       (row .budget).absent, (row .plan).applies]
    test .county = [established, established, established, undetermined, established] ∧
    test .below = [established, negated, negated, negated, negated] ∧
    test .unknown = [established, undetermined, undetermined, undetermined, undetermined] := by decide

/-- 同级甲只配合了政府，乙只配合了部门。分别改变甲的部门证据和穷尽情况。 -/
example :
    let ref := some (⟨"穷尽记录", by decide⟩ : {r : String // r ≠ ""})
    let test := fun v closed =>
      linkageEvidence.expected ⟨["甲", "乙"], fun g =>
        if g = "甲" then ⟨established, established,
          [⟨established, established, v⟩, ⟨negated, established, established⟩], closed⟩
        else ⟨established, negated, [⟨established, established, established⟩], ref⟩, ref⟩
    test negated ref = negated ∧ test undetermined ref = undetermined ∧
      test negated none = undetermined ∧ test established none = established := by decide

example :
    let test := fun peer closed =>
      linkageEvidence.expected ⟨["乙"], fun _ =>
        ⟨peer, established, [⟨established, established, established⟩], none⟩, closed⟩
    test negated none = undetermined ∧
    test negated (some ⟨"已穷尽", by decide⟩) = negated ∧
    test established none = established := by decide

end CnLaw.Semantics.Social.FamilyEducation.PublicCoordination
