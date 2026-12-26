import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 对外贸易资料的提交、保密、工作人员责任与行政救济
《中华人民共和国对外贸易法》2025-12-27 修订，2026-03-01 施行。
https://www.mofcom.gov.cn/zfxxgk/gkml/art/2025/art_fdc193e921ce4a298fe46e85c242b54e.html

每次核对一份材料的一项属性、一次行为或一条救济路径。属性可重叠，须逐项核对。
outside 只指已确认不在相应列举内。分类待核用 none，不能填 outside。
-/

namespace CnLaw.Semantics.Economic.ForeignTrade.InvestigationConfidentiality
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Basis where
  | tradeAuthority | otherDepartment | outside
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Info where
  | stateSecret | workSecret | commercial | privacy | personal | outside
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Participant where
  | individual | organization | outside
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive PropertyCase where
  | demand | unlawfulReceipt | outside
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Route where
  | reconsideration | court | outside
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已确认规定制定者不属第15条两类部门的排除输入"] Basis.outside
attribute [legal_auxiliary "已确认不属本次所核信息类别的排除输入"] Info.outside
attribute [legal_auxiliary "第43条第一款列举范围外的对照输入"] Participant.outside
attribute [legal_auxiliary "已排除索取与非法收受两项的对照输入"] PropertyCase.outside
attribute [legal_auxiliary "第79条两条路径之外的对照输入"] Route.outside

@[legal_source] def submissionText : LawSource.SourceText :=
  .inEdition ⟨"cn_05_020", "2025-12-27"⟩ 15 "1"
    "对外贸易经营者应当按照国务院对外贸易主管部门或者国务院其他有关部门依法作出的规定，向有关部门提交与其对外贸易经营活动有关的文件及资料。有关部门应当为提供者保守商业秘密。"

@[legal_model] def submissionScope : LegalModel (List Basis) :=
  (submissionText.atPosition 15 "1"
    "对外贸易经营者应当按照国务院对外贸易主管部门或者国务院其他有关部门依法作出的规定，向有关部门提交与其对外贸易经营活动有关的文件及资料。").literalModel "提交义务所依据的规定可以来自两类部门。"
    "须另核规定依法作出并适用于所问经营资料。" [.tradeAuthority, .otherDepartment]

@[legal_model] def submissionMap : LegalModel.EnumerationMapping submissionScope :=
  submissionScope.mapSingle
    "对外贸易经营者应当按照国务院对外贸易主管部门或者国务院其他有关部门依法作出的规定，向有关部门提交与其对外贸易经营活动有关的文件及资料。"

@[norm_projection] def submissionProjection : LegalModel.EnumerationProjection submissionScope :=
  submissionMap.statement .duty "对外贸易经营者"
    (decode := submissionMap.decodeExact "向有关部门提交与其对外贸易经营活动有关的文件及资料"
      submissionScope.reading.source.quotation)
    (prerequisites := ["按照国务院对外贸易主管部门或者国务院其他有关部门依法作出的规定"])

/-- 两句同属一款。沿用保密条文的引用名，独立登记均指整款。 -/
@[legal_source] def confidenceText : LawSource.SourceText :=
  submissionText

@[legal_model] def confidenceScope : LegalModel (List Info) :=
  (confidenceText.atPosition 15 "1"
    "有关部门应当为提供者保守商业秘密。").literalModel "有关部门为提供者保守商业秘密。"
    "不以启动调查为前提。" [.commercial]

@[legal_model] def confidenceMap : LegalModel.EnumerationMapping confidenceScope :=
  confidenceScope.mapSingle
    "有关部门应当为提供者保守商业秘密。"

@[norm_projection] def confidenceProjection : LegalModel.EnumerationProjection confidenceScope :=
  confidenceMap.statement .duty "有关部门"
    (decode := confidenceMap.decodeExact "为提供者保守商业秘密"
      confidenceScope.reading.source.quotation)

@[legal_source] def assistanceText : LawSource.SourceText :=
  .inEdition ⟨"cn_05_020", "2025-12-27"⟩ 43 "1"
    "有关个人、组织应当对对外贸易调查给予配合、协助。"

@[legal_model] def assistanceScope : LegalModel (List Participant) :=
  assistanceText.literalModel "配合、协助义务涵盖有关个人和组织。"
    "相关性与调查状态另核。" [.individual, .organization]

@[legal_model] def assistanceMap : LegalModel.EnumerationMapping assistanceScope :=
  assistanceScope.mapSingle
    "有关个人、组织应当对对外贸易调查给予配合、协助。"

@[norm_projection] def assistanceProjection : LegalModel.EnumerationProjection assistanceScope :=
  assistanceMap.statement .duty "有关个人、组织"
    (decode := assistanceMap.decodeExact "对对外贸易调查给予配合、协助"
      assistanceScope.reading.source.quotation)
    (prerequisites := ["对外贸易调查进行中"])

@[legal_source] def investigationText : LawSource.SourceText :=
  .inEdition ⟨"cn_05_020", "2025-12-27"⟩ 43 "2"
    "国务院对外贸易主管部门和国务院其他有关部门及其工作人员不得泄露或者非法向他人提供在对外贸易调查过程中知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息。"

@[legal_model] def investigationScope : LegalModel (List Info) :=
  investigationText.literalModel "调查中知悉的五类信息均受禁止泄露或非法提供的保护。"
    "分别核定机关或人员身份、知悉来源与行为。" [.stateSecret, .workSecret, .commercial, .privacy, .personal]

@[legal_model] def investigationMap : LegalModel.EnumerationMapping investigationScope :=
  investigationScope.mapSingle
    "国务院对外贸易主管部门和国务院其他有关部门及其工作人员不得泄露或者非法向他人提供在对外贸易调查过程中知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息。"

@[norm_projection] def investigationProjection : LegalModel.EnumerationProjection investigationScope :=
  investigationMap.statement .prohibition "国务院对外贸易主管部门和国务院其他有关部门及其工作人员"
    (decode := investigationMap.decodeExact "泄露或者非法向他人提供在对外贸易调查过程中知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息"
      investigationScope.reading.source.quotation)
    (prerequisites := ["在对外贸易调查过程中知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息"])

@[legal_source] def misconductText : LawSource.SourceText :=
  .inEdition ⟨"cn_05_020", "2025-12-27"⟩ 78 "1"
    "依照本法负责对外贸易管理工作的部门的工作人员滥用职权、玩忽职守、徇私舞弊或者泄露、非法向他人提供所知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息的，依法给予处分；构成犯罪的，依法追究刑事责任。"

@[legal_model] def misconductScope : LegalModel (List Info) :=
  misconductText.literalModel "工作人员泄露或非法提供所知悉的五类信息是处分事由。"
    "不限定调查来源。其他失职行为和犯罪成立另核。" [.stateSecret, .workSecret, .commercial, .privacy, .personal]

@[legal_model] def misconductMap : LegalModel.EnumerationMapping misconductScope :=
  misconductScope.mapSingle
    "依照本法负责对外贸易管理工作的部门的工作人员滥用职权、玩忽职守、徇私舞弊或者泄露、非法向他人提供所知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息的，依法给予处分；构成犯罪的，依法追究刑事责任。"

@[norm_projection] def misconductProjection : LegalModel.EnumerationProjection misconductScope :=
  misconductMap.statement .penalty "依照本法负责对外贸易管理工作的部门的工作人员"
    (decode := misconductMap.decodeExact "滥用职权、玩忽职守、徇私舞弊或者泄露、非法向他人提供所知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息的，依法给予处分；构成犯罪的，依法追究刑事责任"
      misconductScope.reading.source.quotation)
    (prerequisites := ["滥用职权、玩忽职守、徇私舞弊或者泄露、非法向他人提供所知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息"])

@[legal_source] def propertyText : LawSource.SourceText :=
  .inEdition ⟨"cn_05_020", "2025-12-27"⟩ 78 "2"
    "依照本法负责对外贸易管理工作的部门的工作人员利用职务上的便利，索取他人财物，或者非法收受他人财物，为他人谋取利益的，依法给予处分；构成犯罪的，依法追究刑事责任。"

@[legal_model] def propertyScope : LegalModel (List PropertyCase) :=
  propertyText.literalModel "财物事项分为索取和非法收受。"
    "职务便利、谋利条件作用范围与犯罪成立分开核验。" [.demand, .unlawfulReceipt]

@[legal_model] def propertyMap : LegalModel.EnumerationMapping propertyScope :=
  propertyScope.mapSingle
    "依照本法负责对外贸易管理工作的部门的工作人员利用职务上的便利，索取他人财物，或者非法收受他人财物，为他人谋取利益的，依法给予处分；构成犯罪的，依法追究刑事责任。"

@[norm_projection] def propertyProjection : LegalModel.EnumerationProjection propertyScope :=
  propertyMap.statement .penalty "依照本法负责对外贸易管理工作的部门的工作人员"
    (decode := propertyMap.decodeExact "利用职务上的便利，索取他人财物，或者非法收受他人财物，为他人谋取利益的，依法给予处分；构成犯罪的，依法追究刑事责任"
      propertyScope.reading.source.quotation)
    (prerequisites := ["利用职务上的便利，索取他人财物，或者非法收受他人财物，为他人谋取利益"])

@[legal_source] def reviewText : LawSource.SourceText :=
  .inEdition ⟨"cn_05_020", "2025-12-27"⟩ 79 "1"
    "对外贸易活动当事人对依照本法负责对外贸易管理工作的部门作出的行政行为不服的，可以依法申请行政复议或者向人民法院提起行政诉讼。"

@[legal_model] def reviewScope : LegalModel (List Route) :=
  reviewText.literalModel "行政复议和向人民法院提起行政诉讼均为法定路径。"
    "各路径的依法办理条件分别由外部核定。" [.reconsideration, .court]

@[legal_model] def reviewMap : LegalModel.EnumerationMapping reviewScope :=
  reviewScope.mapSingle
    "对外贸易活动当事人对依照本法负责对外贸易管理工作的部门作出的行政行为不服的，可以依法申请行政复议或者向人民法院提起行政诉讼。"

@[norm_projection] def reviewProjection : LegalModel.EnumerationProjection reviewScope :=
  reviewMap.statement .right "对外贸易活动当事人"
    (decode := reviewMap.decodeExact "对依照本法负责对外贸易管理工作的部门作出的行政行为不服的，可以依法申请行政复议或者向人民法院提起行政诉讼"
      reviewScope.reading.source.quotation)
    (prerequisites := ["对依照本法负责对外贸易管理工作的部门作出的行政行为不服"])


/-- 在已核定的分类上检查明列范围。 -/
@[legal_auxiliary "各款共用的可选分类查表，保留待核状态"]
def listed {α : Type} [DecidableEq α] (xs : List α) : Option α → FactStatus
  | none => .undetermined
  | some x => .ofBool (decide (x ∈ xs))

@[legal_auxiliary "可选分类查表成立恰需已知且命中"]
private theorem listed_iff {α : Type} [DecidableEq α] (xs : List α) (x : Option α) :
    listed xs x = .established ↔ x ∈ xs.map some := by
  cases x <;> simp [listed, FactStatus.ofBool_eq_established_iff]

@[legal_model] def submit : LegalModel
    (Option Basis → FactStatus → FactStatus → FactStatus → FactStatus) :=
  submissionText.literalModel "经营者应按法定部门依法作出的规定向有关部门交付相关资料。"
    "按单项文件或资料判断，适用规定的合法性由外部核定。"
    (fun basis operator lawfulApplicable related =>
      (listed submissionScope.expected basis).and (operator.and (lawfulApplicable.and related)))

@[legal_model] def keep : LegalModel (Option Info → FactStatus → FactStatus) :=
  confidenceText.literalModel "有关部门负有为提供者保守商业秘密的义务。"
    "核对该部门与所提供资料的关系，不因提交是否强制而改变信息类别。"
    (fun info recipient => recipient.and (listed confidenceScope.expected info))

@[legal_model] def cooperate : LegalModel
    (Option Participant → FactStatus → FactStatus → FactStatus) :=
  assistanceText.literalModel "有关个人或组织须配合、协助对外贸易调查。"
    "仅核对本次调查与该主体的关联。"
    (fun who related active => (listed assistanceScope.expected who).and (related.and active))

/-- 按同一行为主体区分机关、工作人员与其他主体。各部门的职权范围另核。 -/
@[legal_model, legal_non_action] inductive Capacity where
  | department | staff | outsider
  deriving DecidableEq, Repr

/-- 对所问信息的知悉情况。来源未定但已知悉与知悉本身未定分开。 -/
@[legal_model, legal_non_action] inductive Knowledge where
  | during | elsewhere | sourcePending | unknown | never
  deriving DecidableEq, Repr

attribute [legal_auxiliary "排除机关和工作人员两种身份的对照输入"] Capacity.outsider
attribute [legal_auxiliary "已知悉但排除调查来源的对照输入"] Knowledge.elsewhere
attribute [legal_auxiliary "知悉已证实时的来源缺证状态"] Knowledge.sourcePending
attribute [legal_auxiliary "知悉本身缺证的状态"] Knowledge.unknown
attribute [legal_auxiliary "知悉要件明确不成立的对照输入"] Knowledge.never

@[legal_model] def capacityScope : LegalModel (List Capacity) :=
  investigationText.literalModel "本款同时约束所列部门和工作人员。"
    "部门资格另核。" [.department, .staff]

@[legal_model] def capacityMap : LegalModel.EnumerationMapping capacityScope :=
  capacityScope.mapAtoms [("国务院对外贸易主管部门和国务院其他有关部门", .department),
    ("其工作人员", .staff)]

@[legal_model] def knowledgeScope : LegalModel (List Knowledge) :=
  investigationText.literalModel "本款以在对外贸易调查过程中知悉为限。"
    "只列明肯定的来源，缺证另行处理。" [.during]

@[legal_model] def knowledgeMap : LegalModel.EnumerationMapping knowledgeScope :=
  knowledgeScope.mapSingle "在对外贸易调查过程中知悉"

@[legal_model] structure Disclosure where
  capacity : Option Capacity
  info : Option Info
  knowledge : Knowledge
  leak : FactStatus
  provisionToOthers : FactStatus
  unlawfulProvision : FactStatus
  deriving Repr

@[legal_model] def Disclosure.conduct (d : Disclosure) : FactStatus :=
  d.leak.or (d.provisionToOthers.and d.unlawfulProvision)

@[legal_model] def investigationBreach : LegalModel (Disclosure → FactStatus → FactStatus) :=
  investigationText.literalModel "所列部门或其工作人员泄露或非法向他人提供调查中知悉的受保护信息，落入本款禁止。"
    "departmentCovered 指所属部门属于本款范围。调查结束不改变知悉来源。"
    (fun d departmentCovered =>
      let during : FactStatus := match d.knowledge with
        | .unknown | .sourcePending => .undetermined
        | k => listed knowledgeScope.expected (some k)
      (listed capacityScope.expected d.capacity).and
        (departmentCovered.and (during.and ((listed investigationScope.expected d.info).and d.conduct))))

@[legal_model, legal_non_action] inductive Consequence where
  | discipline | criminal
  deriving DecidableEq, Repr

@[legal_model] def consequenceScope : LegalModel (List Consequence) :=
  misconductText.literalModel "第78条第一款分别规定处分和刑事追责。"
    "构成犯罪另核，第二款同样区分两种后果。" [.discipline, .criminal]

@[legal_model] def consequenceMap : LegalModel.EnumerationMapping consequenceScope :=
  consequenceScope.mapAtoms [("依法给予处分", .discipline), ("依法追究刑事责任", .criminal)]

@[legal_model] def consequence (ground crime : FactStatus) : Consequence → FactStatus
  | .discipline => ground
  | .criminal => ground.and crime

@[legal_model] def staffLiability : LegalModel
    (Disclosure → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      Consequence → FactStatus) :=
  misconductText.literalModel "工作人员失职舞弊等独立事由与违规披露择一即可处分，构成犯罪才追究刑责。"
    "管理部门资格按本法另核。犯罪判断须针对相应行为，不从处分推定。"
    (fun d responsible abuse neglect favoritism crime =>
      let known : FactStatus := match d.knowledge with
        | .during | .elsewhere | .sourcePending => .established
        | .never => .negated
        | .unknown => .undetermined
      let disclosure := known.and ((listed misconductScope.expected d.info).and d.conduct)
      consequence ((listed [.staff] d.capacity).and
        (responsible.and (abuse.or (neglect.or (favoritism.or disclosure))))) crime)

/-- 为他人谋取利益是否也修饰索取，保留两种断句，不选定司法口径。 -/
@[legal_model, legal_non_action] inductive BenefitReading where
  | receiptOnly | both
  deriving DecidableEq, Repr

attribute [legal_auxiliary "句法比较参数，谋利仅修饰非法收受"] BenefitReading.receiptOnly
attribute [legal_auxiliary "句法比较参数，谋利同时修饰索取与非法收受"] BenefitReading.both

@[legal_model] def propertyLiability : LegalModel
    (BenefitReading → Option PropertyCase → FactStatus → FactStatus → FactStatus →
      FactStatus → Consequence → FactStatus) :=
  propertyText.literalModel "两种读法均要求管理部门工作人员利用职务便利，非法收受时均须为他人谋利。"
    "财物属于他人，索取和非法收受分别核对。犯罪成立另核。"
    (fun reading kind staff usedOffice benefit crime =>
      let benefitGate := match reading with
        | .both => benefit
        | .receiptOnly => (listed [.demand] kind).or benefit
      consequence (staff.and (usedOffice.and
        ((listed propertyScope.expected kind).and benefitGate))) crime)

@[legal_model] def remedy : LegalModel
    (Route → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus) :=
  reviewText.literalModel "当事人不服管理部门行政行为，可依法选择复议或诉讼。"
    "分别输入复议、诉讼的其他法定条件，不推断可同时受理或免于复议前置。"
    (fun route party responsible administrative disputed reconsiderOK courtOK =>
      let procedure := match route with
        | .reconsideration => reconsiderOK
        | .court => courtOK
        | .outside => FactStatus.established
      (listed reviewScope.expected (some route)).and
        (party.and (responsible.and (administrative.and (disputed.and procedure)))))

open FactStatus

/-- 第15条两句各核各的要件。制定机关待核不影响已经查明的保密义务。 -/
theorem document_outcomes (basis : Option Basis) (info : Option Info)
    (operator lawfulApplicable related recipient : FactStatus) :
    let authority : FactStatus := match basis with
      | none => .undetermined
      | some .outside => .negated
      | some .tradeAuthority | some .otherDepartment => .established
    let secret : FactStatus := match info with
      | none => .undetermined
      | some .commercial => .established
      | some _ => .negated
    submit.expected basis operator lawfulApplicable related =
      FactStatus.all [authority, operator, lawfulApplicable, related] ∧
    keep.expected info recipient = recipient.and secret := by
  simp only [FactStatus.all, and_established]
  constructor
  · cases basis with
    | none => rfl
    | some b => cases b <;> rfl
  · cases info with
    | none => rfl
    | some i => cases i <;> rfl

/-- 第43条第一款按调查和关联事实核对个人、组织及范围外和待核情形。 -/
theorem cooperation_status (who : Option Participant) (related active : FactStatus) :
    let eligible : FactStatus := match who with
      | none => .undetermined
      | some .individual | some .organization => .established
      | some .outside => .negated
    cooperate.expected who related active = FactStatus.all [eligible, related, active] := by
  simp only [FactStatus.all, and_established]
  cases who with
  | none => rfl
  | some p => cases p <;> rfl

/-- 每次核对同一行为。两列身份、知悉分别对应调查禁令和人员责任。 -/
theorem disclosure_outcomes (d : Disclosure)
    (covered responsible abuse neglect favoritism crime : FactStatus) :
    let roles : FactStatus × FactStatus := match d.capacity with
      | none => (.undetermined, .undetermined)
      | some .department => (.established, .negated)
      | some .staff => (.established, .established)
      | some .outsider => (.negated, .negated)
    let knowledge : FactStatus × FactStatus := match d.knowledge with
      | .during => (.established, .established)
      | .elsewhere => (.negated, .established)
      | .sourcePending => (.undetermined, .established)
      | .unknown => (.undetermined, .undetermined)
      | .never => (.negated, .negated)
    let protectedInfo : FactStatus := match d.info with
      | none => .undetermined
      | some .outside => .negated
      | some .stateSecret | some .workSecret | some .commercial |
        some .privacy | some .personal => .established
    let act := FactStatus.any [d.leak, d.provisionToOthers.and d.unlawfulProvision]
    let disclosure := FactStatus.all [knowledge.2, protectedInfo, act]
    let ground := FactStatus.all [roles.2, responsible,
      FactStatus.any [abuse, neglect, favoritism, disclosure]]
    d.conduct = act ∧
    investigationBreach.expected d covered =
      FactStatus.all [roles.1, covered, knowledge.1, protectedInfo, act] ∧
    staffLiability.expected d responsible abuse neglect favoritism crime .discipline = ground ∧
    staffLiability.expected d responsible abuse neglect favoritism crime .criminal =
      ground.and crime := by
  intro roles knowledge protectedInfo
  have hi : listed investigationScope.expected d.info = protectedInfo := by
    unfold protectedInfo
    cases d.info with
    | none => rfl
    | some i => cases i <;> rfl
  have hm : listed misconductScope.expected d.info = listed investigationScope.expected d.info := rfl
  unfold roles knowledge
  simp only [FactStatus.all, FactStatus.any, and_established, or_negated,
    investigationBreach, staffLiability, LawSource.SourceText.literalModel,
    LegalModel.literal, consequence, Disclosure.conduct, hm, hi, true_and]
  cases d.capacity with
  | none => cases d.knowledge <;> exact ⟨rfl, rfl, rfl⟩
  | some role => cases role <;> cases d.knowledge <;> exact ⟨rfl, rfl, rfl⟩

/-- 第78条第二款按行为列出两种断句的处分事由。刑责均另需犯罪成立。 -/
theorem property_outcomes (reading : BenefitReading) (kind : Option PropertyCase)
    (staff office benefit crime : FactStatus) :
    let conduct : FactStatus := match kind, reading with
      | some .unlawfulReceipt, _ => benefit
      | some .demand, .receiptOnly => .established
      | some .demand, .both => benefit
      | some .outside, _ => .negated
      | none, .receiptOnly => .undetermined
      | none, .both => undetermined.and benefit
    let ground := FactStatus.all [staff, office, conduct]
    propertyLiability.expected reading kind staff office benefit crime .discipline = ground ∧
    propertyLiability.expected reading kind staff office benefit crime .criminal =
      ground.and crime := by
  simp only [FactStatus.all, and_established]
  cases kind with
  | none => cases reading <;> cases benefit <;> exact ⟨rfl, rfl⟩
  | some p => cases p <;> cases reading <;> cases benefit <;> exact ⟨rfl, rfl⟩

/-- 第79条共用四项事实，程序条件按路径分别核验。 -/
theorem remedy_outcomes (party responsible administrative disputed reconsider court : FactStatus) :
    let route := fun procedure =>
      FactStatus.all [party, responsible, administrative, disputed, procedure]
    remedy.expected .reconsideration party responsible administrative disputed reconsider court =
      route reconsider ∧
    remedy.expected .court party responsible administrative disputed reconsider court = route court ∧
    remedy.expected .outside party responsible administrative disputed reconsider court = .negated := by
  have hr : listed reviewScope.expected (some .reconsideration) = .established := rfl
  have hc : listed reviewScope.expected (some .court) = .established := rfl
  simp only [remedy, LawSource.SourceText.literalModel, LegalModel.literal, hr, hc,
    established_and, FactStatus.all, and_established, true_and]
  rfl

theorem submission_iff (b : Option Basis) (o l r : FactStatus) :
    submit.expected b o l r = .established ↔
      (b = some .tradeAuthority ∨ b = some .otherDepartment) ∧
      o = .established ∧ l = .established ∧ r = .established := by
  change (listed submissionScope.expected b).and (o.and (l.and r)) = _ ↔ _
  simp [and_eq_established_iff, listed_iff, submissionScope, LawSource.SourceText.literalModel,
    LegalModel.literal]

theorem provider_secret (i : Option Info) (r : FactStatus) :
    keep.expected i r = .established ↔ r = .established ∧ i = some .commercial := by
  change r.and (listed confidenceScope.expected i) = _ ↔ _
  simp [and_eq_established_iff, listed_iff, confidenceScope, LawSource.SourceText.literalModel,
    LegalModel.literal]

theorem cooperation_iff (p : Option Participant) (r a : FactStatus) :
    cooperate.expected p r a = .established ↔
      (p = some .individual ∨ p = some .organization) ∧ r = .established ∧ a = .established := by
  change (listed assistanceScope.expected p).and (r.and a) = _ ↔ _
  simp [and_eq_established_iff, listed_iff, assistanceScope, LawSource.SourceText.literalModel,
    LegalModel.literal]

theorem cooperation_pending (p : Participant) (hp : p ≠ .outside) (a : FactStatus) :
    cooperate.expected (some p) .undetermined a =
      if a = .negated then .negated else .undetermined := by
  cases p <;> cases a <;> first | rfl | contradiction

/-- 同一知悉来源下，泄露和非法提供各自足够。合法提供本身不在此列。 -/
theorem disclosure_iff (i : Info) (leak sent unlawful : FactStatus) :
    investigationBreach.expected ⟨some .staff, some i, .during, leak, sent, unlawful⟩
      .established = .established ↔
      i ≠ .outside ∧ (leak = .established ∨ sent = .established ∧ unlawful = .established) := by
  change established.and (established.and (established.and
    ((listed investigationScope.expected (some i)).and (leak.or (sent.and unlawful))))) = _ ↔ _
  have h : listed investigationScope.expected (some i) = .established ↔ i ≠ .outside := by
    cases i <;> decide
  simp only [established_and, and_eq_established_iff, or_eq_established_iff, h]

/-- 第43条第二款的机关与人员均需核对部门范围，身份不明与明确在外分别处理。 -/
theorem investigation_scope (d : Disclosure) (covered : FactStatus) :
    let role : FactStatus := match d.capacity with
      | some .department | some .staff => .established
      | some .outsider => .negated
      | none => .undetermined
    investigationBreach.expected d covered =
      role.and (covered.and (investigationBreach.expected
        { d with capacity := some .staff } .established)) := by
  have hs : listed capacityScope.expected (some .staff) = .established := rfl
  simp only [investigationBreach, LawSource.SourceText.literalModel, LegalModel.literal,
    hs, Disclosure.conduct, established_and]
  cases h : d.capacity with
  | none => rfl
  | some cap => cases cap <;> rfl

/-- 第78条第一款的处分和刑责均受工作人员身份及所属部门职责限制。 -/
theorem staff_scope (d : Disclosure) (responsible a n f c : FactStatus) (k : Consequence) :
    let role : FactStatus := match d.capacity with
      | some .staff => .established
      | some .department | some .outsider => .negated
      | none => .undetermined
    staffLiability.expected d responsible a n f c k =
      role.and (responsible.and (staffLiability.expected
        { d with capacity := some .staff } .established a n f c k)) := by
  simp only [staffLiability, LawSource.SourceText.literalModel, LegalModel.literal,
    Disclosure.conduct, established_and]
  generalize (a.or _) = ground
  cases h : d.capacity with
  | none => cases k <;> cases responsible <;> cases ground <;> cases c <;> rfl
  | some cap =>
    cases cap <;> cases k <;> cases responsible <;> cases ground <;> cases c <;> rfl

/-- 同一工作人员同时落入两条主体范围且无其他事由时，两条对调查中披露的判断一致。 -/
theorem investigation_to_discipline (i : Option Info) (l s u crime : FactStatus) :
    let d : Disclosure := ⟨some .staff, i, .during, l, s, u⟩
    investigationBreach.expected d .established =
      staffLiability.expected d .established .negated .negated .negated crime .discipline := by
  have during : listed knowledgeScope.expected (some .during) = .established := rfl
  simp only [investigationBreach, staffLiability, LawSource.SourceText.literalModel,
    LegalModel.literal, consequence, during, established_and, negated_or]
  <;> rfl

/-- 两条的部门范围均已核实且无其他失职时，分别核对调查来源、知悉、行为和犯罪。 -/
theorem knowledge_outcomes (i : Info) (hi : i ≠ .outside) (k : Knowledge)
    (leak sent unlawful crime : FactStatus) :
    let d : Disclosure := ⟨some .staff, some i, k, leak, sent, unlawful⟩
    let during : FactStatus := match k with
      | .during => .established
      | .sourcePending | .unknown => .undetermined
      | .elsewhere | .never => .negated
    let known : FactStatus := match k with
      | .during | .elsewhere | .sourcePending => .established
      | .unknown => .undetermined
      | .never => .negated
    let act := leak.or (sent.and unlawful)
    investigationBreach.expected d .established = during.and act ∧
    staffLiability.expected d .established .negated .negated .negated crime .discipline =
      known.and act ∧
    staffLiability.expected d .established .negated .negated .negated crime .criminal =
      (known.and act).and crime := by
  have h := (disclosure_outcomes ⟨some .staff, some i, k, leak, sent, unlawful⟩
    .established .established .negated .negated .negated crime).2
  cases i <;> first | contradiction | cases k <;>
    simpa only [FactStatus.all, FactStatus.any, and_established, or_negated,
      established_and, negated_or] using h

theorem source_pending_diverges (i : Info) (hi : i ≠ .outside) (crime : FactStatus) :
    let d : Disclosure := ⟨some .staff, some i, .sourcePending, .established, .negated, .negated⟩
    investigationBreach.expected d .established = .undetermined ∧
    staffLiability.expected d .established .negated .negated .negated crime .discipline =
      .established ∧
    staffLiability.expected d .established .negated .negated .negated crime .criminal = crime := by
  simpa only [established_or, and_established, established_and] using
    knowledge_outcomes i hi .sourcePending .established .negated .negated crime

theorem department_not_staff (d : Disclosure) (a b n f c : FactStatus) (k : Consequence) :
    staffLiability.expected { d with capacity := some .department } a b n f c k = .negated := by
  rw [staff_scope]
  rfl

theorem independent_misconduct (d : Disclosure) (a n f crime : FactStatus)
    (h : a = .established ∨ n = .established ∨ f = .established) :
    staffLiability.expected { d with capacity := some .staff } .established a n f crime
      .discipline = .established := by
  rcases h with h | h | h
  · subst a; rfl
  · subst n; cases a <;> rfl
  · subst f; cases a <;> cases n <;> rfl

/-- 两种断句下，管理部门工作人员身份和利用职务便利都约束财物行为的两项后果。 -/
theorem property_scope (r : BenefitReading) (p : Option PropertyCase)
    (staff office b c : FactStatus) (k : Consequence) :
    propertyLiability.expected r p staff office b c k =
      staff.and (office.and (propertyLiability.expected r p .established .established b c k)) := by
  simp only [propertyLiability, LawSource.SourceText.literalModel, LegalModel.literal,
    established_and]
  generalize ((listed propertyScope.expected p).and _) = ground
  cases k <;> cases staff <;> cases office <;> cases ground <;> cases c <;> rfl

theorem receipt_agreement (s u b c : FactStatus) (k : Consequence) :
    propertyLiability.expected .receiptOnly (some .unlawfulReceipt) s u b c k =
      propertyLiability.expected .both (some .unlawfulReceipt) s u b c k := by
  cases b <;> rfl

/-- 管理部门工作人员利用职务便利索取他人财物时，分别核对两种读法的处分与刑责。 -/
theorem demand_outcomes (b c : FactStatus) :
    propertyLiability.expected .receiptOnly (some .demand) .established .established b c
      .discipline = .established ∧
    propertyLiability.expected .both (some .demand) .established .established b c
      .discipline = b ∧
    propertyLiability.expected .receiptOnly (some .demand) .established .established b c
      .criminal = c ∧
    propertyLiability.expected .both (some .demand) .established .established b c
      .criminal = b.and c := by
  have h := property_outcomes .receiptOnly (some .demand) .established .established b c
  have k := property_outcomes .both (some .demand) .established .established b c
  simp only [FactStatus.all, established_and, and_established] at h k
  exact ⟨h.1, k.1, h.2, k.2⟩

theorem demand_difference (b c : FactStatus) :
    propertyLiability.expected .receiptOnly (some .demand) .established .established b c
      .discipline ≠
    propertyLiability.expected .both (some .demand) .established .established b c
      .discipline ↔ b ≠ .established := by
  obtain ⟨hReceipt, hBoth, _⟩ := demand_outcomes b c
  rw [hReceipt, hBoth, ne_comm]

theorem no_office_no_ground (r : BenefitReading) (p : Option PropertyCase)
    (s b c : FactStatus) (k : Consequence) :
    propertyLiability.expected r p s .negated b c k = .negated := by
  rw [property_scope, negated_and, and_negated]

theorem routes_iff (r : Route) (p a act dispute reconsider court : FactStatus) :
    remedy.expected r p a act dispute reconsider court = .established ↔
      p = .established ∧ a = .established ∧ act = .established ∧ dispute = .established ∧
      ((r = .reconsideration ∧ reconsider = .established) ∨
       (r = .court ∧ court = .established)) := by
  cases r
  · change established.and (p.and (a.and (act.and (dispute.and reconsider)))) = _ ↔ _
    simp [and_eq_established_iff]
  · change established.and (p.and (a.and (act.and (dispute.and court)))) = _ ↔ _
    simp [and_eq_established_iff]
  · change negated = established ↔ _
    simp

theorem act_pending (r : Route) (h : r ≠ .outside) :
    remedy.expected r .established .established .undetermined .established
      .established .established = .undetermined := by
  cases r <;> first | rfl | contradiction

/-- 两种断句下非法收受均须谋利。即使谋利成立，犯罪待核时刑责仍待核。 -/
theorem receipt_outcomes (r : BenefitReading) (b c : FactStatus) :
    propertyLiability.expected r (some .unlawfulReceipt) .established .established b c
      .discipline = b ∧
    propertyLiability.expected r (some .unlawfulReceipt) .established .established b c
      .criminal = b.and c := by
  simpa only [FactStatus.all, established_and, and_established] using
    property_outcomes r (some .unlawfulReceipt) .established .established b c

/-- 身份和职务便利已经确认时，非法收受一支的处分取决于谋利条件。 -/
theorem receipt_requires_benefit (r : BenefitReading) (b crime : FactStatus) :
    propertyLiability.expected r (some .unlawfulReceipt) .established .established b crime
      .discipline = b := by
  exact (receipt_outcomes r b crime).1

example (ground crime : FactStatus) :
    consequence ground crime .discipline = ground ∧
    consequence ground crime .criminal = ground.and crime := ⟨rfl, rfl⟩

example {α : Type} [DecidableEq α] (xs : List α) :
    listed xs none = .undetermined ∧
    ∀ x, listed xs (some x) = if x ∈ xs then .established else .negated := by
  refine ⟨rfl, fun x => ?_⟩
  by_cases h : x ∈ xs <;> simp [listed, h, FactStatus.ofBool]

/-- 两种法定后果在犯罪待核时分开，不能从处分推定刑责。 -/
example : consequenceScope.expected.map (consequence .established .undetermined) =
    [.established, .undetermined] := by decide

/-- 提交依据未核时，已收到资料的有关部门仍须保守提供者的商业秘密。 -/
example :
    submit.expected none .established .established .established = .undetermined ∧
    keep.expected (some .commercial) .established = .established ∧
    submit.expected (some .outside) .established .established .established = .negated := by
  decide

example :
    cooperate.expected (some .organization) .established .established = .established ∧
    cooperate.expected (some .individual) .established .negated = .negated ∧
    cooperate.expected none .established .established = .undetermined := by decide

/-- 仅知是个人信息时，不据此认定商业秘密。机关违反调查保密义务不自动定位到个人。 -/
example :
    let d : Disclosure := ⟨some .department, some .personal, .during,
      .negated, .established, .established⟩
    keep.expected (some .personal) .established = .negated ∧
    investigationBreach.expected d .established = .established ∧
    staffLiability.expected d .established .negated .negated .negated .negated
      .discipline = .negated := by decide

example :
    let d : Disclosure := ⟨some .staff, some .privacy, .during,
      .negated, .established, .negated⟩
    investigationBreach.expected d .established = .negated ∧
    investigationBreach.expected {d with unlawfulProvision := .undetermined}
      .established = .undetermined ∧
    investigationBreach.expected {d with leak := .established}
      .established = .established := by decide

example :
    let d : Disclosure := ⟨some .staff, some .workSecret, .elsewhere,
      .established, .negated, .negated⟩
    investigationBreach.expected d .established = .negated ∧
    staffLiability.expected d .established .negated .negated .negated .undetermined
      .discipline = .established ∧
    staffLiability.expected d .established .negated .negated .negated .undetermined
      .criminal = .undetermined := by decide

example :
    propertyLiability.expected .receiptOnly (some .demand) .established .established
      .negated .negated .discipline = .established ∧
    propertyLiability.expected .both (some .demand) .established .established
      .negated .negated .discipline = .negated ∧
    propertyLiability.expected .receiptOnly (some .unlawfulReceipt) .established .established
      .undetermined .established .criminal = .undetermined := by decide

example :
    remedy.expected .reconsideration .established .established .established .established
      .established .negated = .established ∧
    remedy.expected .court .established .established .established .established
      .established .negated = .negated ∧
    remedy.expected .court .established .established .negated .established
      .established .established = .negated := by decide

/-- 信息类别已证实但是否知悉尚未确认，和确认未曾知悉分别处理。 -/
example :
    let d : Disclosure := ⟨some .staff, some .stateSecret, .unknown,
      .undetermined, .negated, .negated⟩
    investigationBreach.expected d .established = .undetermined ∧
    staffLiability.expected d .established .negated .negated .negated .negated
      .discipline = .undetermined ∧
    investigationBreach.expected {d with knowledge := .never} .established = .negated ∧
    staffLiability.expected {d with knowledge := .never} .established .negated .negated
      .negated .negated .discipline = .negated := by decide

/-- 主体资格、商业秘密属性、财物行为和程序条件缺证时分别保留待核。 -/
example :
    let d : Disclosure := ⟨none, some .commercial, .during, .established, .negated, .negated⟩
    investigationBreach.expected d .established = .undetermined ∧
    staffLiability.expected d .established .negated .negated .negated .established
      .criminal = .undetermined ∧
    keep.expected none .established = .undetermined ∧
    propertyLiability.expected .both none .established .established .established .negated
      .discipline = .undetermined ∧
    remedy.expected .court .established .established .established .established
      .negated .undetermined = .undetermined := by decide

end CnLaw.Semantics.Economic.ForeignTrade.InvestigationConfidentiality
