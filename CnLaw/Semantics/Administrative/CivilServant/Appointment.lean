import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国公务员法》第十六章 职位聘任（第100–105条）
2018-12-29 修订，2019-06-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_6af2e9cf52224593b4dc15258bb34860.html

限同一机关、职位与合同。逐句定位后沿用各句解释绑定计算。肯定表示所核条件成立，
否定仅排除该项依据。期限起点、日历换算、身份和实质事实由外部核实。
-/

namespace CnLaw.Semantics.CivilServant.Appointment
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Clause where
  | position
  | secrecy
  | recruitment
  | ceilings
  | signing
  | consent
  | filing
  | clauses
  | duration
  | trial
  | salary
  | management
  | arbitration
  | commission
  | membership
  | litigation
  | enforcement
  deriving DecidableEq, Repr

@[legal_model] def positionSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 100) "1"
    "机关根据工作需要，经省级以上公务员主管部门批准，可以对专业性较强的职位和辅助性职位实行聘任制。").literalModel
    "专业性较强或辅助性职位需有工作需要和省级以上主管部门批准。"
    "限第100条第1款所列情形，外部核实主体和事实。" [.position]
    (externalFacts := ["职位性质、工作需要及批准机关层级和批准事实。"])

@[legal_model] def positionMap : LegalModel.EnumerationMapping positionSource :=
  positionSource.mapSingle "机关根据工作需要，经省级以上公务员主管部门批准，可以对专业性较强的职位和辅助性职位实行聘任制。"

@[norm_projection] def positionProjection : LegalModel.EnumerationProjection positionSource :=
  positionMap.statement .authority "机关"
    (decode := positionMap.decodeExact "对专业性较强的职位和辅助性职位实行聘任制"
      "机关根据工作需要，经省级以上公务员主管部门批准，可以对专业性较强的职位和辅助性职位实行聘任制。")
    (prerequisites := ["根据工作需要", "经省级以上公务员主管部门批准"])

@[legal_model] def secrecySource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 100) "2"
    "前款所列职位涉及国家秘密的，不实行聘任制。").literalModel
    "所列职位涉密即排除聘任。"
    "限第100条第2款所列情形，外部核实主体和事实。" [.secrecy]
    (externalFacts := ["该职位是否涉及国家秘密。"])

@[legal_model] def secrecyMap : LegalModel.EnumerationMapping secrecySource :=
  secrecySource.mapSingle "前款所列职位涉及国家秘密的，不实行聘任制。"

@[norm_projection] def secrecyProjection : LegalModel.EnumerationProjection secrecySource :=
  secrecyMap.statement .exemption "机关"
    (decode := secrecyMap.decodeExact "不实行聘任制"
      "前款所列职位涉及国家秘密的，不实行聘任制。")
    (prerequisites := ["前款所列职位涉及国家秘密"])

@[legal_model] def recruitmentSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 101) "1"
    "机关聘任公务员可以参照公务员考试录用的程序进行公开招聘，也可以从符合条件的人员中直接选聘。").literalModel
    "公开招聘参照考录程序，直接选聘核人员条件。"
    "限第101条第1款所列情形，外部核实主体和事实。" [.recruitment]
    (assumptions := ["方式未知时，只在两条候选路径结论相同时沿用该结论。"])
    (externalFacts := ["选择的方式、参照程序及人员资格分别认定。"])

@[legal_model] def recruitmentMap : LegalModel.EnumerationMapping recruitmentSource :=
  recruitmentSource.mapSingle "机关聘任公务员可以参照公务员考试录用的程序进行公开招聘，也可以从符合条件的人员中直接选聘。"

@[norm_projection] def recruitmentProjection : LegalModel.EnumerationProjection recruitmentSource :=
  recruitmentMap.statement .permission "机关"
    (decode := recruitmentMap.decodeExact "参照公务员考试录用的程序进行公开招聘，或者从符合条件的人员中直接选聘"
      "机关聘任公务员可以参照公务员考试录用的程序进行公开招聘，也可以从符合条件的人员中直接选聘。")
    (prerequisites := ["聘任公务员"])

@[legal_model] def ceilingsSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 101) "2"
    "机关聘任公务员应当在规定的编制限额和工资经费限额内进行。").literalModel
    "两项限额须同时遵守。"
    "限第101条第2款所列情形，外部核实主体和事实。" [.ceilings]
    (assumptions := ["按同口径聘后总量比较，工资经费以分计。"])
    (externalFacts := ["聘后编制、工资经费和各自适用限额。"])

@[legal_model] def ceilingsMap : LegalModel.EnumerationMapping ceilingsSource :=
  ceilingsSource.mapSingle "机关聘任公务员应当在规定的编制限额和工资经费限额内进行。"

@[norm_projection] def ceilingsProjection : LegalModel.EnumerationProjection ceilingsSource :=
  ceilingsMap.statement .duty "机关"
    (decode := ceilingsMap.decodeExact "在规定的编制限额和工资经费限额内进行"
      "机关聘任公务员应当在规定的编制限额和工资经费限额内进行。")
    (prerequisites := ["聘任公务员"])

@[legal_model] def signingSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 102) "1"
    "机关聘任公务员，应当按照平等自愿、协商一致的原则，签订书面的聘任合同，确定机关与所聘公务员双方的权利、义务。").literalModel
    "签约核平等自愿、合意、书面与权义。"
    "限第102条第1款所列情形，外部核实主体和事实。" [.signing]
    (externalFacts := ["书面文本、平等自愿、合意及双方权义。"])

@[legal_model] def signingMap : LegalModel.EnumerationMapping signingSource :=
  signingSource.mapSingle "机关聘任公务员，应当按照平等自愿、协商一致的原则，签订书面的聘任合同，确定机关与所聘公务员双方的权利、义务。"

@[norm_projection] def signingProjection : LegalModel.EnumerationProjection signingSource :=
  signingMap.statement .duty "机关"
    (decode := signingMap.decodeExact "按照平等自愿、协商一致的原则，签订书面的聘任合同，确定机关与所聘公务员双方的权利、义务"
      "机关聘任公务员，应当按照平等自愿、协商一致的原则，签订书面的聘任合同，确定机关与所聘公务员双方的权利、义务。")
    (prerequisites := ["聘任公务员"])

@[legal_model] def consentSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 102) "1"
    "聘任合同经双方协商一致可以变更或者解除。").literalModel
    "合意变更和合意解除共用双方协商一致要件。"
    "限第102条第1款所列情形，外部核实主体和事实。" [.consent]
    (externalFacts := ["双方对此次变更或解除是否协商一致。"])

@[legal_model] def consentMap : LegalModel.EnumerationMapping consentSource :=
  consentSource.mapSingle "聘任合同经双方协商一致可以变更或者解除。"

@[norm_projection] def consentProjection : LegalModel.EnumerationProjection consentSource :=
  consentMap.statement .permission "机关与所聘公务员"
    (decode := consentMap.decodeExact "变更或者解除聘任合同"
      "聘任合同经双方协商一致可以变更或者解除。")
    (prerequisites := ["双方协商一致"])

@[legal_model] def filingSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 102) "2"
    "聘任合同的签订、变更或者解除，应当报同级公务员主管部门备案。").literalModel
    "三类已发生的合同事件均须向同级主管部门备案。"
    "限第102条第2款所列情形，外部核实主体和事实。" [.filing]
    (externalFacts := ["已发生的合同事件及向同级主管部门备案的记录。"])

@[legal_model] def filingMap : LegalModel.EnumerationMapping filingSource :=
  filingSource.mapSingle "聘任合同的签订、变更或者解除，应当报同级公务员主管部门备案。"

@[norm_projection] def filingProjection : LegalModel.EnumerationProjection filingSource :=
  filingMap.statement .duty "机关"
    (decode := filingMap.decodeExact "报同级公务员主管部门备案"
      "聘任合同的签订、变更或者解除，应当报同级公务员主管部门备案。")
    (prerequisites := ["聘任合同的签订、变更或者解除"])

@[legal_model] def clausesSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 103) "1"
    "聘任合同应当具备合同期限，职位及其职责要求，工资、福利、保险待遇，违约责任等条款。").literalModel
    "逐项核对明列条款，保留等字的开放性。"
    "限第103条第1款所列情形，外部核实主体和事实。" [.clauses]
    (externalFacts := ["逐项查明合同内容。"])

@[legal_model] def clausesMap : LegalModel.EnumerationMapping clausesSource :=
  clausesSource.mapSingle "聘任合同应当具备合同期限，职位及其职责要求，工资、福利、保险待遇，违约责任等条款。"

@[norm_projection] def clausesProjection : LegalModel.EnumerationProjection clausesSource :=
  clausesMap.statement .duty "机关"
    (decode := clausesMap.decodeExact "聘任合同应当具备合同期限，职位及其职责要求，工资、福利、保险待遇，违约责任等条款"
      "聘任合同应当具备合同期限，职位及其职责要求，工资、福利、保险待遇，违约责任等条款。")

@[legal_model] def durationSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 103) "2"
    "聘任合同期限为一年至五年。").literalModel
    "合同期限含一年和五年两个端点。"
    "限第103条第2款所列情形，外部核实主体和事实。" [.duration]
    (assumptions := ["一年以十二个日历月比较，余期单列。"])
    (externalFacts := ["按日历确认合同跨度。"])

@[legal_model] def durationMap : LegalModel.EnumerationMapping durationSource :=
  durationSource.mapSingle "聘任合同期限为一年至五年。"

@[norm_projection] def durationProjection : LegalModel.EnumerationProjection durationSource :=
  durationMap.statement .duty "机关"
    (decode := durationMap.decodeExact "聘任合同期限为一年至五年"
      "聘任合同期限为一年至五年。")
    (quantityConstraint := some "一年至五年")

@[legal_model] def trialSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 103) "2"
    "聘任合同可以约定试用期，试用期为一个月至十二个月。").literalModel
    "可不约定试用，约定时含一个月和十二个月。"
    "限第103条第2款所列情形，外部核实主体和事实。" [.trial]
    (assumptions := ["未约定无需核时长，是否约定未明时同时保留两种可能。"])
    (externalFacts := ["是否约定及约定的日历跨度。"])

@[legal_model] def trialMap : LegalModel.EnumerationMapping trialSource :=
  trialSource.mapSingle "聘任合同可以约定试用期，试用期为一个月至十二个月。"

@[norm_projection] def trialProjection : LegalModel.EnumerationProjection trialSource :=
  trialMap.statement .permission "机关"
    (decode := trialMap.decodeExact "约定试用期"
      "聘任合同可以约定试用期，试用期为一个月至十二个月。")
    (quantityConstraint := some "一个月至十二个月")

@[legal_model] def salarySource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 103) "3"
    "聘任制公务员实行协议工资制，具体办法由中央公务员主管部门规定。").literalModel
    "协议工资与中央主管部门制定具体办法分开核对。"
    "限第103条第3款所列情形，外部核实主体和事实。" [.salary]
    (externalFacts := ["是否实行协议工资及具体办法制定主体。"])

@[legal_model] def salaryMap : LegalModel.EnumerationMapping salarySource :=
  salarySource.mapSingle "聘任制公务员实行协议工资制，具体办法由中央公务员主管部门规定。"

@[norm_projection] def salaryProjection : LegalModel.EnumerationProjection salarySource :=
  salaryMap.statement .duty "聘任制公务员"
    (decode := salaryMap.decodeExact "实行协议工资制"
      "聘任制公务员实行协议工资制，具体办法由中央公务员主管部门规定。")

@[legal_model] def managementSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 104) "1"
    "机关依据本法和聘任合同对所聘公务员进行管理。").literalModel
    "管理同时依据本法和聘任合同。"
    "限第104条第1款所列情形，外部核实主体和事实。" [.management]
    (externalFacts := ["本法和合同各自是否构成管理依据。"])

@[legal_model] def managementMap : LegalModel.EnumerationMapping managementSource :=
  managementSource.mapSingle "机关依据本法和聘任合同对所聘公务员进行管理。"

@[norm_projection] def managementProjection : LegalModel.EnumerationProjection managementSource :=
  managementMap.statement .authority "机关"
    (decode := managementMap.decodeExact "依据本法和聘任合同对所聘公务员进行管理"
      "机关依据本法和聘任合同对所聘公务员进行管理。")

@[legal_model] def arbitrationSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 105) "1"
    "聘任制公务员与所在机关之间因履行聘任合同发生争议的，可以自争议发生之日起六十日内申请仲裁。").literalModel
    "本人和所在机关的履约争议从发生起算。"
    "限第105条第1款所列情形，外部核实主体和事实。" [.arbitration]
    (assumptions := ["输入已从争议发生起依法核算的经过日数。"])
    (externalFacts := ["争议性质、发生时间及经过日数。"])

@[legal_model] def arbitrationMap : LegalModel.EnumerationMapping arbitrationSource :=
  arbitrationSource.mapSingle "聘任制公务员与所在机关之间因履行聘任合同发生争议的，可以自争议发生之日起六十日内申请仲裁。"

@[norm_projection] def arbitrationProjection : LegalModel.EnumerationProjection arbitrationSource :=
  arbitrationMap.statement .right "聘任制公务员"
    (decode := arbitrationMap.decodeExact "自争议发生之日起六十日内申请仲裁"
      "聘任制公务员与所在机关之间因履行聘任合同发生争议的，可以自争议发生之日起六十日内申请仲裁。")
    (prerequisites := ["与所在机关之间因履行聘任合同发生争议"])
    (proceduralTiming := some "自争议发生之日起六十日内")
    (quantityConstraint := some "六十日")

@[legal_model] def commissionSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 105) "2"
    "省级以上公务员主管部门根据需要设立人事争议仲裁委员会，受理仲裁申请。").literalModel
    "按需由省级以上主管部门设委员会受理申请。"
    "限第105条第2款所列情形，外部核实主体和事实。" [.commission]
    (externalFacts := ["设立需要和设立者资格。"])

@[legal_model] def commissionMap : LegalModel.EnumerationMapping commissionSource :=
  commissionSource.mapSingle "省级以上公务员主管部门根据需要设立人事争议仲裁委员会，受理仲裁申请。"

@[norm_projection] def commissionProjection : LegalModel.EnumerationProjection commissionSource :=
  commissionMap.statement .authority "省级以上公务员主管部门"
    (decode := commissionMap.decodeExact "根据需要设立人事争议仲裁委员会，受理仲裁申请"
      "省级以上公务员主管部门根据需要设立人事争议仲裁委员会，受理仲裁申请。")
    (prerequisites := ["根据需要"])

@[legal_model] def membershipSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 105) "2"
    "人事争议仲裁委员会由公务员主管部门的代表、聘用机关的代表、聘任制公务员的代表以及法律专家组成。").literalModel
    "委员会须具备三方代表和法律专家。"
    "限第105条第2款所列情形，外部核实主体和事实。" [.membership]
    (externalFacts := ["核实三类代表身份及法律专家身份。"])

@[legal_model] def membershipMap : LegalModel.EnumerationMapping membershipSource :=
  membershipSource.mapSingle "人事争议仲裁委员会由公务员主管部门的代表、聘用机关的代表、聘任制公务员的代表以及法律专家组成。"

@[norm_projection] def membershipProjection : LegalModel.EnumerationProjection membershipSource :=
  membershipMap.statement .composition "人事争议仲裁委员会"
    (decode := membershipMap.decodeExact "由公务员主管部门的代表、聘用机关的代表、聘任制公务员的代表以及法律专家组成"
      "人事争议仲裁委员会由公务员主管部门的代表、聘用机关的代表、聘任制公务员的代表以及法律专家组成。")

@[legal_model] def litigationSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 105) "3"
    "当事人对仲裁裁决不服的，可以自接到仲裁裁决书之日起十五日内向人民法院提起诉讼。").literalModel
    "不服裁决的当事人从接到裁决书起算。"
    "限第105条第3款所列情形，外部核实主体和事实。" [.litigation]
    (assumptions := ["输入已从该方接到裁决书起依法核算的经过日数。"])
    (externalFacts := ["不服事实、收到裁决书的时间及经过日数。"])

@[legal_model] def litigationMap : LegalModel.EnumerationMapping litigationSource :=
  litigationSource.mapSingle "当事人对仲裁裁决不服的，可以自接到仲裁裁决书之日起十五日内向人民法院提起诉讼。"

@[norm_projection] def litigationProjection : LegalModel.EnumerationProjection litigationSource :=
  litigationMap.statement .right "当事人"
    (decode := litigationMap.decodeExact "自接到仲裁裁决书之日起十五日内向人民法院提起诉讼"
      "当事人对仲裁裁决不服的，可以自接到仲裁裁决书之日起十五日内向人民法院提起诉讼。")
    (prerequisites := ["对仲裁裁决不服"])
    (proceduralTiming := some "自接到仲裁裁决书之日起十五日内")
    (quantityConstraint := some "十五日")

@[legal_model] def enforcementSource : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_045", "2018-12-29"⟩ (.ordinary 105) "3"
    "仲裁裁决生效后，一方当事人不履行的，另一方当事人可以申请人民法院执行。").literalModel
    "生效后不履行的相对方可向法院申请执行。"
    "限第105条第3款所列情形，外部核实主体和事实。" [.enforcement]
    (externalFacts := ["裁决生效与双方生效后不履行事实。"])

@[legal_model] def enforcementMap : LegalModel.EnumerationMapping enforcementSource :=
  enforcementSource.mapSingle "仲裁裁决生效后，一方当事人不履行的，另一方当事人可以申请人民法院执行。"

@[norm_projection] def enforcementProjection : LegalModel.EnumerationProjection enforcementSource :=
  enforcementMap.statement .right "另一方当事人"
    (decode := enforcementMap.decodeExact "申请人民法院执行"
      "仲裁裁决生效后，一方当事人不履行的，另一方当事人可以申请人民法院执行。")
    (prerequisites := ["仲裁裁决生效后，一方当事人不履行"])

/-! ## 第100–101条 先核职位，再核一次拟聘方案 -/

@[legal_model] structure Post where
  specialized : FactStatus
  auxiliary : FactStatus
  needed : FactStatus
  provincialOrHigherApproval : FactStatus
  stateSecrets : FactStatus

@[legal_model] def listedAndApproved : LegalModel (Post → FactStatus) :=
  positionSource.withExpected fun p =>
    (p.specialized.or p.auxiliary).and (p.needed.and p.provincialOrHigherApproval)

@[legal_model] def mayAppoint : LegalModel (Post → FactStatus) :=
  secrecySource.withExpected fun p => p.stateSecrets.not.and (listedAndApproved.expected p)

@[legal_model, legal_non_action] inductive Method where
  | publicRecruitment
  | direct
  deriving DecidableEq, Repr

@[legal_model] def recruitmentKinds : LegalModel (List Method) :=
  recruitmentSource.withExpected [.publicRecruitment, .direct]

@[legal_model] def recruitmentTerms : LegalModel.EnumerationMapping recruitmentKinds :=
  recruitmentKinds.mapAtoms [("公开招聘", .publicRecruitment),
    ("直接选聘", .direct)]

@[legal_model] structure Selection where
  method : Option Method
  followsExamProcedure : FactStatus
  qualifiedForDirect : FactStatus

@[legal_model] def route : LegalModel (Selection → FactStatus) :=
  recruitmentSource.withExpected fun s =>
    match s.method with
    | some .publicRecruitment => s.followsExamProcedure
    | some .direct => s.qualifiedForDirect
    | none => if s.followsExamProcedure = s.qualifiedForDirect then
        s.followsExamProcedure else .undetermined

/-- 同口径的聘后总量和规定上限。编制按人，工资经费按分。 -/
@[legal_model] structure Limits where
  staff : Option (Nat × Nat)
  payroll : Option (Nat × Nat)

@[legal_auxiliary "同单位总量和上限的含端点比较"]
private def within : Option (Nat × Nat) → FactStatus
  | none => .undetermined
  | some (used, cap) => .ofBool (decide (used ≤ cap))

@[legal_model] def proposal : LegalModel (Post → Selection → Limits → FactStatus) :=
  ceilingsSource.withExpected fun p s l =>
    (mayAppoint.expected p).and ((route.expected s).and
      ((within l.staff).and (within l.payroll)))

theorem secret_blocks (p : Post) (s : Selection) (l : Limits) (h : p.stateSecrets = .established) :
    proposal.expected p s l = .negated := by
  simp [proposal, mayAppoint, LegalModel.withExpected, h, FactStatus.not, FactStatus.negated_and]

theorem proposal_test (p : Post) (s : Selection) (n cap pay budget : Nat) :
    let result := proposal.expected p s ⟨some (n, cap), some (pay, budget)⟩
    (result = .established ↔ p.stateSecrets = .negated ∧
      ((p.specialized = .established ∨ p.auxiliary = .established) ∧
        p.needed = .established ∧ p.provincialOrHigherApproval = .established) ∧
      route.expected s = .established ∧ n ≤ cap ∧ pay ≤ budget) ∧
    (result = .negated ↔ p.stateSecrets = .established ∨
      ((p.specialized = .negated ∧ p.auxiliary = .negated) ∨
        p.needed = .negated ∨ p.provincialOrHigherApproval = .negated) ∨
      route.expected s = .negated ∨ cap < n ∨ budget < pay) := by
  simp [proposal, mayAppoint, listedAndApproved, LegalModel.withExpected, within,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff, Nat.not_le,
    and_assoc, or_assoc]

/-! ## 第102条 协商和备案分别判断 -/

@[legal_model] structure Signing where
  equal : FactStatus
  voluntary : FactStatus
  agreement : FactStatus
  written : FactStatus
  mutualRights : FactStatus
  mutualDuties : FactStatus

@[legal_model] def signedProperly : LegalModel (Signing → FactStatus) :=
  signingSource.withExpected fun s =>
    .all [s.equal, s.voluntary, s.agreement, s.written, s.mutualRights, s.mutualDuties]

@[legal_model, legal_non_action] inductive Event where
  | sign
  | amend
  | terminate
  deriving DecidableEq, Repr

@[legal_model] def filingKinds : LegalModel (List Event) :=
  filingSource.withExpected [.sign, .amend, .terminate]

@[legal_model] def filingTerms : LegalModel.EnumerationMapping filingKinds :=
  filingKinds.mapAtoms [("签订", .sign),
    ("变更", .amend),
    ("解除", .terminate)]

@[legal_model] def byAgreement : LegalModel (Event → Signing → FactStatus) :=
  consentSource.withExpected fun e s =>
    match e with
    | .sign => signedProperly.expected s
    | .amend | .terminate => s.agreement

/-- 限已经发生的事件。分别报告合意路径要件及尚欠备案，后者不取决于前者。 -/
@[legal_model] structure EventReview where
  requirements : FactStatus
  filingOutstanding : FactStatus

@[legal_model] def reviewEvent : LegalModel (Event → Signing → FactStatus → EventReview) :=
  filingSource.withExpected fun event s filedWithPeerAuthority =>
    ⟨byAgreement.expected event s, filedWithPeerAuthority.not⟩

/-- 已发生的三类事件均单独报告欠备案状态。合意未明时，备案也不能补足合意。 -/
theorem event_review (s : Signing) (filed : FactStatus) :
    reviewEvent.expected .sign s filed = ⟨signedProperly.expected s, filed.not⟩ ∧
    reviewEvent.expected .amend s filed = ⟨s.agreement, filed.not⟩ ∧
    reviewEvent.expected .terminate s filed = ⟨s.agreement, filed.not⟩ :=
  ⟨rfl, rfl, rfl⟩

theorem filing_independent (s : Signing) :
    (reviewEvent.expected .sign s .negated).filingOutstanding = .established ∧
    (reviewEvent.expected .amend s .negated).filingOutstanding = .established ∧
    (reviewEvent.expected .terminate s .undetermined).filingOutstanding = .undetermined ∧
    (reviewEvent.expected .terminate s .established).requirements = s.agreement ∧
    (reviewEvent.expected .amend s .established).requirements = s.agreement := by
  rw [(event_review s .negated).1, (event_review s .negated).2.1,
    (event_review s .undetermined).2.2, (event_review s .established).2.2,
    (event_review s .established).2.1]
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 第103–104条 合同明列条款、期限及管理依据 -/

/-- 已按日历核算的完整月数及是否另有余期，避免把超过上限的零头舍去。 -/
@[legal_model] structure Span where
  months : Nat
  extra : Bool

@[legal_auxiliary "整月区间，右端恰好满月时才含该端点"]
private def inMonths (lo hi : Nat) : Option Span → FactStatus
  | none => .undetermined
  | some s => .ofBool (decide (lo ≤ s.months ∧
      (s.months < hi ∨ (s.months = hi ∧ s.extra = false))))

@[legal_model] structure Probation where
  agreed : FactStatus
  length : Option Span

@[legal_model] def termRange : LegalModel (Option Span → FactStatus) :=
  durationSource.withExpected (inMonths 12 60)

@[legal_model] def trialRange : LegalModel (Probation → FactStatus) :=
  trialSource.withExpected fun p =>
    p.agreed.not.or (inMonths 1 12 p.length)

@[legal_model] structure Contract where
  hasTerm : FactStatus
  post : FactStatus
  duties : FactStatus
  wages : FactStatus
  benefits : FactStatus
  insurance : FactStatus
  breachLiability : FactStatus
  length : Option Span
  probation : Probation

/-- 明列条款和期限合查。期限条款欠缺与条款存在但时长待查分开。 -/
@[legal_model] def contractCheck : LegalModel (Contract → FactStatus) :=
  clausesSource.withExpected fun c =>
    .all [c.hasTerm, c.post, c.duties, c.wages, c.benefits, c.insurance, c.breachLiability,
      termRange.expected c.length, trialRange.expected c.probation]

/-- 对同时给出工资制度与具体办法的方案，合查协议工资和制定主体。 -/
@[legal_model] def payCheck : LegalModel (FactStatus → FactStatus → FactStatus) :=
  salarySource.withExpected fun negotiated centralCivilServiceIssuer =>
    negotiated.and centralCivilServiceIssuer

@[legal_model] def managementBasis : LegalModel (FactStatus → FactStatus → FactStatus) :=
  managementSource.withExpected fun underLaw underContract => underLaw.and underContract

theorem duration_limits (n : Nat) :
    (termRange.expected (some ⟨n, false⟩) = .established ↔ 12 ≤ n ∧ n ≤ 60) ∧
    (termRange.expected (some ⟨n, false⟩) = .negated ↔ n < 12 ∨ 60 < n) ∧
    (trialRange.expected ⟨.established, some ⟨n, false⟩⟩ = .established ↔ 1 ≤ n ∧ n ≤ 12) ∧
    (trialRange.expected ⟨.established, some ⟨n, false⟩⟩ = .negated ↔ n = 0 ∨ 12 < n) ∧
    (termRange.expected (some ⟨n, true⟩) = .established ↔ 12 ≤ n ∧ n < 60) ∧
    (trialRange.expected ⟨.established, some ⟨n, true⟩⟩ = .established ↔ 1 ≤ n ∧ n < 12) := by
  simp [termRange, trialRange, LegalModel.withExpected, inMonths, FactStatus.not, FactStatus.negated_or,
    FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff] <;> omega

/-- 未核实合同期限时保留待核。试用约定与候选时长分别取证，余期也参与判断。 -/
theorem span_evidence (agreed : FactStatus) (n : Nat) (extra : Bool) :
    termRange.expected none = .undetermined ∧
    trialRange.expected ⟨agreed, none⟩ = agreed.not.or .undetermined ∧
    termRange.expected (some ⟨n, extra⟩) =
      .ofBool (decide (12 ≤ n ∧ (n < 60 ∨ n = 60 ∧ extra = false))) ∧
    trialRange.expected ⟨agreed, some ⟨n, extra⟩⟩ =
      agreed.not.or (.ofBool (decide (1 ≤ n ∧ (n < 12 ∨ n = 12 ∧ extra = false)))) :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem omitted_or_unknown (span : Option Span) :
    let draft := fun trial => contractCheck.expected
      ⟨.established, .established, .established, .established, .established,
       .established, .established, span, trial⟩
    draft ⟨.negated, none⟩ = termRange.expected span ∧
    draft ⟨.undetermined, none⟩ = (termRange.expected span).and .undetermined ∧
    draft ⟨.established, none⟩ = draft ⟨.undetermined, none⟩ ∧
    draft ⟨.established, some ⟨12, true⟩⟩ = .negated := by
  simp [contractCheck, trialRange, LegalModel.withExpected, FactStatus.all,
    FactStatus.established_and, FactStatus.and_established, FactStatus.not, FactStatus.or, inMonths, FactStatus.ofBool,
    FactStatus.and_negated]

theorem dual_basis (law contract : FactStatus) :
    (managementBasis.expected law contract = .established ↔
      law = .established ∧ contract = .established) ∧
    (managementBasis.expected law contract = .negated ↔
      law = .negated ∨ contract = .negated) :=
  ⟨FactStatus.and_eq_established_iff law contract, FactStatus.and_eq_negated_iff law contract⟩

/-! ## 第105条 履行聘任合同的争议

限聘任制公务员与所在机关。仲裁看争议发生；诉讼看该当事人接到裁决书。
已核算的经过日数从各自事件起算，未查明用 none。执行不从经过日数推定生效。
-/

@[legal_auxiliary "分别核算各起点后的经过日数"]
private def timely (limit : Nat) (days : Option Nat) : FactStatus :=
  within (days.map fun d => (d, limit))

@[legal_model] def applyForArbitration : LegalModel (FactStatus → Option Nat → FactStatus) :=
  arbitrationSource.withExpected fun performanceDispute sinceDispute =>
    performanceDispute.and (timely 60 sinceDispute)

@[legal_model] structure Panel where
  serviceAuthorityRep : FactStatus
  hiringAgencyRep : FactStatus
  appointedServantRep : FactStatus
  legalExpert : FactStatus

@[legal_model] def represented : LegalModel (Panel → FactStatus) :=
  membershipSource.withExpected fun p =>
    .all [p.serviceAuthorityRep, p.hiringAgencyRep, p.appointedServantRep, p.legalExpert]

/-- 核对为受理申请而设的委员会的设立和组成，不预断个案受理结果。 -/
@[legal_model] def receivingPanel : LegalModel (FactStatus → FactStatus → Panel → FactStatus) :=
  commissionSource.withExpected fun need provincialOrHigherAuthority panel =>
    need.and (provincialOrHigherAuthority.and (represented.expected panel))

@[legal_model] def sue : LegalModel (FactStatus → Option Nat → FactStatus) :=
  litigationSource.withExpected fun dissatisfied sinceReceipt =>
    dissatisfied.and (timely 15 sinceReceipt)

@[legal_model, legal_non_action] inductive Party where
  | servant
  | agency
  deriving DecidableEq, Repr

@[legal_model] def arbitrationKinds : LegalModel (List Party) :=
  arbitrationSource.withExpected [.servant, .agency]

@[legal_model] def arbitrationTerms : LegalModel.EnumerationMapping arbitrationKinds :=
  arbitrationKinds.mapAtoms [("聘任制公务员", .servant),
    ("所在机关", .agency)]

/-- 对同一裁决，按拟申请方选择相对方在生效后的不履行事实。 -/
@[legal_model] def seekExecution : LegalModel
    (FactStatus → FactStatus → FactStatus → Party → FactStatus) :=
  enforcementSource.withExpected fun effective servantDefault agencyDefault applicant =>
    effective.and (match applicant with
      | .servant => agencyDefault
      | .agency => servantDefault)

theorem independent_windows (d r : Nat) (performance dissatisfied : FactStatus) :
    (applyForArbitration.expected performance (some d) = .established ↔
      performance = .established ∧ d ≤ 60) ∧
    (applyForArbitration.expected performance (some d) = .negated ↔
      performance = .negated ∨ 60 < d) ∧
    (sue.expected dissatisfied (some r) = .established ↔
      dissatisfied = .established ∧ r ≤ 15) ∧
    (sue.expected dissatisfied (some r) = .negated ↔
      dissatisfied = .negated ∨ 15 < r) := by
  simp [applyForArbitration, sue, LegalModel.withExpected, timely, within,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff, Nat.not_le]

/-- 缺少经过日数不等于逾期，已否定的实体前提仍能排除该路径。 -/
theorem missing_days (performance dissatisfied : FactStatus) :
    applyForArbitration.expected performance none = performance.and .undetermined ∧
    sue.expected dissatisfied none = dissatisfied.and .undetermined :=
  ⟨rfl, rfl⟩

theorem other_party (effective servant agency : FactStatus) :
    (seekExecution.expected effective servant agency .servant = .established ↔
      effective = .established ∧ agency = .established) ∧
    (seekExecution.expected effective servant agency .agency = .established ↔
      effective = .established ∧ servant = .established) ∧
    (seekExecution.expected effective servant agency .servant = .negated ↔
      effective = .negated ∨ agency = .negated) ∧
    (seekExecution.expected effective servant agency .agency = .negated ↔
      effective = .negated ∨ servant = .negated) := by
  simp [seekExecution, LegalModel.withExpected,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem missing_representative (need authority a b expert : FactStatus) :
    receivingPanel.expected need authority ⟨a, b, .negated, expert⟩ = .negated := by
  simp [receivingPanel, represented, LegalModel.withExpected, FactStatus.all,
    FactStatus.negated_and, FactStatus.and_negated]

theorem method_choice (exam qualified : FactStatus) :
    route.expected ⟨some .publicRecruitment, exam, qualified⟩ = exam ∧
    route.expected ⟨some .direct, exam, qualified⟩ = qualified ∧
    (exam ≠ qualified → route.expected ⟨none, exam, qualified⟩ = .undetermined) ∧
    route.expected ⟨none, exam, exam⟩ = exam := by
  simp [route, LegalModel.withExpected]
  intro h
  simp [h]

theorem signing_test (s : Signing) (filed : FactStatus) :
    let result := (reviewEvent.expected .sign s filed).requirements
    (result = .established ↔ s.equal = .established ∧ s.voluntary = .established ∧
      s.agreement = .established ∧ s.written = .established ∧
      s.mutualRights = .established ∧ s.mutualDuties = .established) ∧
    (result = .negated ↔ s.equal = .negated ∨ s.voluntary = .negated ∨
      s.agreement = .negated ∨ s.written = .negated ∨
      s.mutualRights = .negated ∨ s.mutualDuties = .negated) := by
  simp [(event_review s filed).1, signedProperly, LegalModel.withExpected,
    FactStatus.all, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem listed_terms (c : Contract) :
    (contractCheck.expected c = .established ↔ c.hasTerm = .established ∧
      c.post = .established ∧ c.duties = .established ∧ c.wages = .established ∧
      c.benefits = .established ∧ c.insurance = .established ∧
      c.breachLiability = .established ∧ termRange.expected c.length = .established ∧
      trialRange.expected c.probation = .established) ∧
    (contractCheck.expected c = .negated ↔ c.hasTerm = .negated ∨
      c.post = .negated ∨ c.duties = .negated ∨ c.wages = .negated ∨
      c.benefits = .negated ∨ c.insurance = .negated ∨
      c.breachLiability = .negated ∨ termRange.expected c.length = .negated ∨
      trialRange.expected c.probation = .negated) := by
  simp [contractCheck, LegalModel.withExpected, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem pay_rules (pay issuer : FactStatus) :
    (payCheck.expected pay issuer = .established ↔
      pay = .established ∧ issuer = .established) ∧
    (payCheck.expected pay issuer = .negated ↔
      pay = .negated ∨ issuer = .negated) :=
  ⟨FactStatus.and_eq_established_iff pay issuer, FactStatus.and_eq_negated_iff pay issuer⟩

theorem panel_test (need authority : FactStatus) (p : Panel) :
    (receivingPanel.expected need authority p = .established ↔
      need = .established ∧ authority = .established ∧
      p.serviceAuthorityRep = .established ∧ p.hiringAgencyRep = .established ∧
      p.appointedServantRep = .established ∧ p.legalExpert = .established) ∧
    (receivingPanel.expected need authority p = .negated ↔
      need = .negated ∨ authority = .negated ∨
      p.serviceAuthorityRep = .negated ∨ p.hiringAgencyRep = .negated ∨
      p.appointedServantRep = .negated ∨ p.legalExpert = .negated) := by
  simp [receivingPanel, represented, LegalModel.withExpected, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem uncertain_trial (n : Nat) :
    trialRange.expected ⟨.undetermined, some ⟨n, false⟩⟩ =
      if 1 ≤ n ∧ n ≤ 12 then .established else .undetermined := by
  rw [(span_evidence .undetermined n false).2.2.2]
  split
  · have h : 1 ≤ n ∧ (n < 12 ∨ n = 12 ∧ false = false) := by simp; omega
    rw [decide_eq_true h]
    rfl
  · have h : ¬ (1 ≤ n ∧ (n < 12 ∨ n = 12 ∧ false = false)) := by simp; omega
    rw [decide_eq_false h]
    rfl

/-- 任一限额信息缺失时，另一项已超额仍阻断，均未查明时保留待核。 -/
theorem missing_limits (p : Post) (s : Selection) (used cap : Nat) :
    let prior := (mayAppoint.expected p).and (route.expected s)
    let result := prior.and (if used ≤ cap then .undetermined else .negated)
    proposal.expected p s ⟨none, some (used, cap)⟩ = result ∧
    proposal.expected p s ⟨some (used, cap), none⟩ = result ∧
    proposal.expected p s ⟨none, none⟩ = prior.and .undetermined := by
  dsimp only [proposal, LegalModel.withExpected]
  generalize mayAppoint.expected p = a
  generalize route.expected s = b
  by_cases hcap : used ≤ cap <;>
    simp [within, hcap, FactStatus.ofBool] <;>
    cases a <;> cases b <;> decide

theorem unknown_staff (p : Post) (s : Selection) (pay cap : Nat)
    (hp : mayAppoint.expected p = .established) (hs : route.expected s = .established) :
    proposal.expected p s ⟨none, some (pay, cap)⟩ =
      if pay ≤ cap then .undetermined else .negated := by
  rw [(missing_limits p s pay cap).1, hp, hs, FactStatus.established_and,
    FactStatus.established_and]

-- 仅核第100、101条。辅助职位直接选聘例未核配套规定的额外限制。
example :
    let p : Post := ⟨.negated, .established, .established, .established, .negated⟩
    let s : Selection := ⟨some .direct, .negated, .established⟩
    let test := fun post staff pay => proposal.expected post s ⟨staff, pay⟩
    test p (some (3, 3)) (some (80000, 80000)) = .established ∧
    test p (some (4, 3)) none = .negated ∧
    test p (some (3, 3)) (some (80001, 80000)) = .negated ∧
    test p none (some (80000, 80000)) = .undetermined ∧
    test { p with stateSecrets := .undetermined } (some (3, 3)) (some (1, 2)) = .undetermined ∧
    test { p with stateSecrets := .established } none none = .negated := by decide

-- 一年合同约定十二个月试用只核本条区间，未推定其他制度也允许。
example :
    let c : Contract := ⟨.established, .established, .established, .established,
      .established, .established, .established, some ⟨12, false⟩,
      ⟨.established, some ⟨12, false⟩⟩⟩
    contractCheck.expected c = .established ∧
    contractCheck.expected { c with insurance := .negated } = .negated ∧
    contractCheck.expected { c with length := some ⟨60, true⟩ } = .negated ∧
    contractCheck.expected { c with probation := ⟨.established, some ⟨0, false⟩⟩ } = .negated ∧
    contractCheck.expected { c with probation := ⟨.undetermined, none⟩ } = .undetermined ∧
    contractCheck.expected { c with probation := ⟨.negated, none⟩ } = .established := by decide

example :
    applyForArbitration.expected .established (some 60) = .established ∧
    applyForArbitration.expected .established (some 61) = .negated ∧
    applyForArbitration.expected .established none = .undetermined ∧
    sue.expected .established (some 15) = .established ∧
    sue.expected .established (some 16) = .negated ∧
    sue.expected .undetermined (some 15) = .undetermined ∧
    seekExecution.expected .undetermined .negated .established .servant = .undetermined ∧
    seekExecution.expected .established .negated .established .agency = .negated ∧
    seekExecution.expected .established .negated .established .servant = .established := by decide

end CnLaw.Semantics.CivilServant.Appointment
