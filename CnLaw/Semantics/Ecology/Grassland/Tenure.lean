import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 草原权属、登记与争议处理

《中华人民共和国草原法》第二章第9至12条、第16条。第13至15条见同目录 ContractAdjustment。
以 2021-04-29 修正文本逐款核对。2026-11-06 修改第17条第二款，未改本章。

只判断本章规定的权利、职责和程序。输入均针对同一地块及同一审查时点。
未查清的事实保留待核。取得权源、具体机关的地域管辖、行政复议前置和起诉条件另查。
-/

namespace CnLaw.Semantics.Ecology.Grassland.Tenure

open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans

/-! ## 所有权与使用权 -/

/-- 只在法律规定集体所有的例外已排除时，肯定国家所有。 -/
@[legal_model] def stateTitle : LegalModel (FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 9) "1"
      "草原属于国家所有，由法律规定属于集体所有的除外。国家所有的草原，由国务院代表国家行使所有权。")
    "集体所有须有法律规定。国家所有的草原由国务院代表国家行使所有权。"
    "核国家所有及其代表规则，缺少集体所有的调查结果时不能直接认定国有。"
    FactStatus.not
    (externalFacts := ["是否有法律规定该草原属于集体所有。"])

theorem state_title_iff (collective : FactStatus) :
    (stateTitle.expected collective = .established ↔ collective = .negated) ∧
    (stateTitle.expected collective = .negated ↔ collective = .established) := by
  cases collective <;> decide

/-- 三种行为分别取证。依法转让承包经营权不等同于买卖草原本身。 -/
@[legal_model] def disposition : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 9) "2"
      "任何单位或者个人不得侵占、买卖或者以其他形式非法转让草原。")
    "任一单位或个人均不得侵占、买卖或以其他形式非法转让草原。"
    "只核草原本身。其他形式的转让是否违法须有独立依据。"
    (fun occupation sale other => occupation.or (sale.or other))

theorem disposition_iff (a b c : FactStatus) :
    (disposition.expected a b c = .established ↔
      a = .established ∨ b = .established ∨ c = .established) ∧
    (disposition.expected a b c = .negated ↔
      a = .negated ∧ b = .negated ∧ c = .negated) := by
  simp only [disposition, LegalModel.literal, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, and_self]

/-- 第10条列举的使用单位未封闭。法定使用资格与已经取得使用权分开记录。 -/
@[legal_model] def designation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 10) "1"
      "国家所有的草原，可以依法确定给全民所有制单位、集体经济组织等使用。")
    "国家所有的草原可以依法确定给全民所有制单位、集体经济组织等使用。"
    "输出仅为可以依法确定使用权，不推断已经确定，亦不限制为两类单位。"
    (fun collective lawful => (stateTitle.expected collective).and lawful)
    (externalFacts := ["该主体取得使用权的资格和其他法定条件。"])

theorem designation_iff (collective lawful : FactStatus) :
    (designation.expected collective lawful = .established ↔
      collective = .negated ∧ lawful = .established) ∧
    (designation.expected collective lawful = .negated ↔
      collective = .established ∨ lawful = .negated) := by
  cases collective <;> cases lawful <;> decide

/-- 核对使用单位的三项义务。承包和转让时合理利用还受合同约定的用途约束。 -/
@[legal_model] structure Care where
  protection : FactStatus
  development : FactStatus
  rationalUse : FactStatus

@[legal_model] def unitDuties : LegalModel (Care → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 10) "2"
      "使用草原的单位，应当履行保护、建设和合理利用草原的义务。")
    "使用草原的单位须保护、建设和合理利用草原。"
    "以实际使用单位为对象，核对三项义务是否全部履行，不核行政责任。"
    (fun c => c.protection.and (c.development.and c.rationalUse))

theorem care_iff (c : Care) :
    (unitDuties.expected c = .established ↔ c.protection = .established ∧
      c.development = .established ∧ c.rationalUse = .established) ∧
    (unitDuties.expected c = .negated ↔ c.protection = .negated ∨
      c.development = .negated ∨ c.rationalUse = .negated) := by
  simp only [unitDuties, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, and_self]

/-! ## 三种登记分工 -/

/-- 以下均指已核对地域的地方人民政府。未能查明层级传 none。 -/
@[legal_model, legal_non_action] inductive Level where
  | township | county | aboveCounty
  deriving DecidableEq, Repr

@[legal_model] def atLeastCounty : Option Level → FactStatus
  | none => .undetermined
  | some .township => .negated
  | some .county | some .aboveCounty => .established

@[legal_model] def countyOnly : Option Level → FactStatus
  | none => .undetermined
  | some .county => .established
  | some .township | some .aboveCounty => .negated

@[legal_model] structure Parcel where
  collectiveByLaw : FactStatus
  stateUseAssigned : FactStatus

@[legal_model] def useCertificate : LegalModel (Parcel → Option Level → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 11) "1"
      "依法确定给全民所有制单位、集体经济组织等使用的国家所有的草原，由县级以上人民政府登记，核发使用权证，确认草原使用权。")
    "国家所有且已依法确定使用单位的，由县级以上人民政府登记、发使用权证并确认使用权。"
    "核本机关是否承担本款登记职责。尚可申请并不等于已经取得使用权。"
    (fun p g => (stateTitle.expected p.collectiveByLaw).and
      (p.stateUseAssigned.and (atLeastCounty g)))

@[legal_model] def inventory : LegalModel (Parcel → Option Level → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 11) "2"
      "未确定使用权的国家所有的草原，由县级以上人民政府登记造册，并负责保护管理。")
    "未确定使用权的国有草原，由县级以上人民政府登记造册并负责保护管理。"
    "区分确认未设定与未查清是否设定。后者对本项职责保留待核。"
    (fun p g => (stateTitle.expected p.collectiveByLaw).and
      (p.stateUseAssigned.not.and (atLeastCounty g)))

@[legal_model] def titleCertificate : LegalModel (Parcel → Option Level → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 11) "3"
      "集体所有的草原，由县级人民政府登记，核发所有权证，确认草原所有权。")
    "集体草原由县级人民政府登记、发所有权证并确认所有权。"
    "只核本款指定的县级人民政府。其他机关能否基于别的规范办理另查。"
    (fun p g => p.collectiveByLaw.and (countyOnly g))

/-- 同一登记机关分别核使用权证、造册管理、所有权证。 -/
@[legal_model] structure Registration where
  useRight : FactStatus
  registerAndManage : FactStatus
  ownership : FactStatus
  deriving DecidableEq

@[legal_model] def registration : LegalModel (Parcel → Option Level → Registration) :=
  useCertificate.withRelatedSources
    [(inventory.reading.source, "使用权未确定时造册并管理。"),
     (titleCertificate.reading.source, "集体草原由县级人民政府办理所有权登记。")]
    (fun p g => ⟨useCertificate.expected p g, inventory.expected p g, titleCertificate.expected p g⟩)
    "将两类国有草原与集体草原的登记职责并列核对。"
    "只核本章的登记分工，不判断特定机关有无其他授权。"

/-- 直接以原始权属和机关层级刻画三项输出。层级未查清时，已经排除的权属仍能否定相应职责。 -/
theorem registration_exact (p : Parcel) (g : Option Level) :
    registration.expected p g =
      let upper := match g with
        | none => FactStatus.undetermined
        | some l => FactStatus.ofBool (decide (l ≠ .township))
      let county := match g with
        | none => FactStatus.undetermined
        | some l => FactStatus.ofBool (decide (l = .county))
      ⟨p.collectiveByLaw.not.and (p.stateUseAssigned.and upper),
        p.collectiveByLaw.not.and (p.stateUseAssigned.not.and upper),
        p.collectiveByLaw.and county⟩ := by
  cases g with
  | none => rfl
  | some l => cases l <;> rfl

theorem registration_exclusive (p : Parcel) (g : Option Level) :
    let r := registration.expected p g
    (r.useRight = .established → r.registerAndManage = .negated ∧ r.ownership = .negated) ∧
    (r.registerAndManage = .established → r.useRight = .negated ∧ r.ownership = .negated) ∧
    (r.ownership = .established → r.useRight = .negated ∧ r.registerAndManage = .negated) := by
  obtain ⟨c, u⟩ := p
  cases g with
  | none => cases c <;> cases u <;> decide
  | some l => cases l <;> cases c <;> cases u <;> decide

@[legal_model] def missingChangeEntry : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 11) "4"
      "依法改变草原权属的，应当办理草原权属变更登记手续。")
    "草原权属依法改变时应办理变更登记。"
    "只提示已发生法定变更而未办理登记的情形，不以登记遗漏反推变更无效。"
    (fun change filed => change.and filed.not)

theorem missing_change_iff (change filed : FactStatus) :
    (missingChangeEntry.expected change filed = .established ↔
      change = .established ∧ filed = .negated) ∧
    (missingChangeEntry.expected change filed = .negated ↔
      change = .negated ∨ filed = .established) := by
  cases change <;> cases filed <;> decide

@[legal_model] def registeredProtection : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 12) "1"
      "依法登记的草原所有权和使用权受法律保护，任何单位或者个人不得侵犯。")
    "依法登记的草原所有权和使用权均受法律保护。"
    "判断所涉权利是否落入本条登记保护范围。其他保护依据另核。"
    FactStatus.or

theorem registered_protection_iff (title useRight : FactStatus) :
    (registeredProtection.expected title useRight = .established ↔
      title = .established ∨ useRight = .established) ∧
    (registeredProtection.expected title useRight = .negated ↔
      title = .negated ∧ useRight = .negated) := by
  cases title <;> cases useRight <;> decide

@[legal_model] def registeredRights : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 12) "1"
      "依法登记的草原所有权和使用权受法律保护，任何单位或者个人不得侵犯。")
    "依法登记的所有权或使用权受保护，任何单位和个人均不得侵犯。"
    "针对同一被侵害权利核查本条。不能从未登记推断该行为合法。"
    (fun title useRight infringement => (registeredProtection.expected title useRight).and infringement)
    (externalFacts := ["被侵害的所有权或使用权是否依法登记、是否存在针对该权利的侵害。"])

theorem registered_rights_iff (title useRight injury : FactStatus) :
    (registeredRights.expected title useRight injury = .established ↔
      (title = .established ∨ useRight = .established) ∧ injury = .established) ∧
    (registeredRights.expected title useRight injury = .negated ↔
      (title = .negated ∧ useRight = .negated) ∨ injury = .negated) := by
  simp only [registeredRights, registeredProtection, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, and_self]

/-! ## 权属争议 -/

/-- 权属争议已发生。争议双方均为单位，或至少一方为个人。 -/
@[legal_model, legal_non_action] inductive Parties where
  | twoUnits | twoPersons | personAndUnit
  deriving DecidableEq, Repr

@[legal_model] def afterNegotiation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 16) "1"
      "草原所有权、使用权的争议，由当事人协商解决；协商不成的，由有关人民政府处理。")
    "先由当事人协商，协商不成才由有关人民政府处理。"
    "分别核对已经协商和协商是否成功。未协商或协商结果不明时，不推断协商不成。"
    (fun held success => held.and success.not)

/-- 协商不成时，分别核对乡镇和县级以上人民政府的处理权限。 -/
@[legal_model] def governmentLevel : LegalModel (Option Parties → Level → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 16) "2"
      "单位之间的争议，由县级以上人民政府处理；个人之间、个人与单位之间的争议，由乡（镇）人民政府或者县级以上人民政府处理。")
    "县级以上人民政府可以处理两类争议。只有个人参与时，乡镇人民政府也可处理。"
    "以协商不成为前提，不将乡镇办理权限解释为必经的下级程序。"
    (fun parties g => match g, parties with
      | .township, none => .undetermined
      | .township, some .twoUnits => .negated
      | _, _ => .established)

@[legal_model] def partyKinds : LegalModel (List Parties) :=
  governmentLevel.withExpected [.twoUnits, .twoPersons, .personAndUnit]
    "核对争议双方是单位、个人还是个人与单位。"

@[legal_model] def partyKindsMapping : LegalModel.EnumerationMapping partyKinds :=
  partyKinds.mapAtoms [("单位之间", .twoUnits), ("个人之间", .twoPersons),
    ("个人与单位之间", .personAndUnit)]

@[legal_model] def governmentLevels : LegalModel (List Level) :=
  governmentLevel.withExpected [.township, .county, .aboveCounty]
    "乡镇人民政府与县级以上人民政府。后者包括县级人民政府。"
    "只标记本条机关层级，不推断具体机关对某地的管辖。"

@[legal_model] def levelTerms : LegalModel.EnumerationMapping governmentLevels :=
  governmentLevels.mapEntries [("乡（镇）人民政府", [.township]),
    ("县级以上人民政府", [.county, .aboveCounty])]

@[legal_model, legal_organization_use] def levelBodies : OrganizationReferences levelTerms :=
  ⟨fun _ => some (.organizationType localGovernmentType)⟩

@[legal_model] def forum :
    LegalModel (FactStatus → FactStatus → Option Parties → Level → FactStatus) :=
  governmentLevel.withRelatedSources [(afterNegotiation.reading.source, "协商不成才转入政府处理。")]
    (fun held success parties g =>
      (afterNegotiation.expected held success).and (governmentLevel.expected parties g))
    "政府处理须核对协商经过、当事人类型和政府层级。"
    "限草原所有权、使用权争议。处理决定后的救济程序另核。"

theorem forum_exact (held success : FactStatus) (parties : Option Parties) (g : Level) :
    forum.expected held success parties g = (held.and success.not).and
      (if g ≠ .township then .established else
        match parties with
        | none => .undetermined
        | some p => FactStatus.ofBool (decide (p ≠ .twoUnits))) := by
  cases g <;> cases parties with
  | none => rfl
  | some p => cases p <;> rfl

@[legal_model] def suitRoute : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 16) "3"
      "当事人对有关人民政府的处理决定不服的，可以依法向人民法院起诉。")
    "对有关人民政府的处理决定不服的当事人可依法起诉。"
    "只标示本款的诉讼救济入口。是否先申请行政复议、期限及其他程序条件仍须核对。"
    (fun decision objection => decision.and objection)

theorem suit_route_iff (decision objection : FactStatus) :
    (suitRoute.expected decision objection = .established ↔
      decision = .established ∧ objection = .established) ∧
    (suitRoute.expected decision objection = .negated ↔
      decision = .negated ∨ objection = .negated) := by
  cases decision <;> cases objection <;> decide

@[legal_model] def standstill : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 16) "4"
      "在草原权属争议解决前，任何一方不得改变草原利用现状，不得破坏草原和草原上的设施。")
    "争议解决前，任一方不得改变利用现状，也不得破坏草原或其设施。"
    "只核本款禁止行为。争议解决后是否仍有其他禁止依据另查。"
    (fun resolved change grass facilities => resolved.not.and (change.or (grass.or facilities)))

theorem standstill_iff (resolved change grass facilities : FactStatus) :
    (standstill.expected resolved change grass facilities = .established ↔
      resolved = .negated ∧ (change = .established ∨ grass = .established ∨
        facilities = .established)) ∧
    (standstill.expected resolved change grass facilities = .negated ↔
      resolved = .established ∨ (change = .negated ∧ grass = .negated ∧
        facilities = .negated)) := by
  simp only [standstill, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_established_iff,
    FactStatus.not_eq_negated_iff, and_self]

-- 同一个县级以上机关，已知未设定使用权和暂时未查明，结论不同。
example :
    registration.expected ⟨.negated, .negated⟩ (some .aboveCounty) = ⟨.negated, .established, .negated⟩ ∧
    registration.expected ⟨.negated, .undetermined⟩ (some .aboveCounty) = ⟨.undetermined, .undetermined, .negated⟩ ∧
    registration.expected ⟨.established, .undetermined⟩ (some .county) = ⟨.negated, .negated, .established⟩ ∧
    registration.expected ⟨.established, .undetermined⟩ (some .aboveCounty) = ⟨.negated, .negated, .negated⟩ ∧
    registration.expected ⟨.negated, .established⟩ (some .county) = ⟨.established, .negated, .negated⟩ := by
  decide

-- 当事人身份待核影响乡镇权限。协商无果且争议未解决时，单独破坏设施也受禁止。
example :
    forum.expected .negated .negated none .county = .negated ∧
    forum.expected .established .negated none .township = .undetermined ∧
    forum.expected .established .negated none .county = .established ∧
    forum.expected .established .negated (some .twoUnits) .township = .negated ∧
    forum.expected .established .negated (some .personAndUnit) .township = .established ∧
    standstill.expected .negated .negated .negated .established = .established := by
  decide

/-! ## 逐款核对法条与抽取记录

同款的不同事项分别核对。下列要素标明各事项涵盖的条件、权利和义务。
抽取事项有改述时，先精确比对改述，再从原文映射取值。机关身份与具体权限分开。
-/

@[legal_model, legal_non_action] inductive TenureElement where
  | stateOwnership | collectiveException | stateCouncilRepresentation
  | occupation | sale | otherIllegalTransfer
  | stateLand | eligibleUsers
  | protection | development | rationalUse
  | assignedStateLand | countyOrHigher | useCertificate
  | unassignedStateLand | registerAndManage
  | collectiveLand | countyOnly | titleCertificate
  | lawfulChange | amendmentRegistration
  | registeredTitle | registeredUse | nonInfringement
  | partyNegotiation | failedNegotiation
  | unitDispute | personDispute
  | dissatisfaction | judicialRemedy
  | pendingDispute | existingUse | landIntegrity | facilityIntegrity
  deriving DecidableEq, Repr

@[legal_model] def titleElements : LegalModel (List TenureElement) :=
  stateTitle.withExpected [.stateOwnership, .collectiveException, .stateCouncilRepresentation]

@[legal_model] def titleTerms : LegalModel.EnumerationMapping titleElements :=
  titleElements.mapSingleExplicit
    "草原属于国家所有，由法律规定属于集体所有的除外。国家所有的草原，由国务院代表国家行使所有权。"
    [.stateOwnership, .collectiveException, .stateCouncilRepresentation]

@[legal_model, legal_organization_use] def titleBodies : OrganizationReferences titleTerms :=
  ⟨fun
    | .stateCouncilRepresentation => some (.organization stateCouncilOrgId)
    | _ => none⟩

@[norm_projection] def titleProjection : LegalModel.EnumerationProjection titleElements :=
  { relation := .composition
    actor := "草原"
    exceptions := ["由法律规定属于集体所有的除外"]
    decode := titleTerms.decodeExact
        "草原属于国家所有，由法律规定属于集体所有的除外；国家所有的草原由国务院代表国家行使所有权"
        "草原属于国家所有，由法律规定属于集体所有的除外。国家所有的草原，由国务院代表国家行使所有权。"
    auditModelOmissions := true }

@[legal_model] def dispositionElements : LegalModel (List TenureElement) :=
  disposition.withExpected [.occupation, .sale, .otherIllegalTransfer]

@[legal_model] def dispositionTerms : LegalModel.EnumerationMapping dispositionElements :=
  dispositionElements.mapSingleExplicit
    "任何单位或者个人不得侵占、买卖或者以其他形式非法转让草原。"
    [.occupation, .sale, .otherIllegalTransfer]

@[norm_projection] def dispositionProjection : LegalModel.EnumerationProjection dispositionElements :=
  { relation := .prohibition
    actor := "任何单位或者个人"
    decode := dispositionTerms.decodeExact
        "不得侵占、买卖或者以其他形式非法转让草原"
        "任何单位或者个人不得侵占、买卖或者以其他形式非法转让草原。"
    auditModelOmissions := true }

@[legal_model] def designationElements : LegalModel (List TenureElement) :=
  designation.withExpected [.stateLand, .eligibleUsers]

@[legal_model] def designationTerms : LegalModel.EnumerationMapping designationElements :=
  designationElements.mapSingleExplicit
    "国家所有的草原，可以依法确定给全民所有制单位、集体经济组织等使用。"
    [.stateLand, .eligibleUsers]

@[norm_projection] def designationProjection : LegalModel.EnumerationProjection designationElements :=
  { relation := .permission
    actor := "国家"
    prerequisites := ["依法"]
    decode := designationTerms.decodeExact
        "可以依法确定给全民所有制单位、集体经济组织等使用国家所有的草原"
        "国家所有的草原，可以依法确定给全民所有制单位、集体经济组织等使用。"
    auditModelOmissions := true }

@[legal_model] def userElements : LegalModel (List TenureElement) :=
  unitDuties.withExpected [.protection, .development, .rationalUse]

@[legal_model] def userTerms : LegalModel.EnumerationMapping userElements :=
  userElements.mapSingleExplicit
    "使用草原的单位，应当履行保护、建设和合理利用草原的义务。"
    [.protection, .development, .rationalUse]

@[norm_projection] def userProjection : LegalModel.EnumerationProjection userElements :=
  { relation := .duty
    actor := "使用草原的单位"
    decode := userTerms.decodeExact
        "履行保护、建设和合理利用草原的义务"
        "使用草原的单位，应当履行保护、建设和合理利用草原的义务。"
    auditModelOmissions := true }

@[legal_model] def useCertificateElements : LegalModel (List TenureElement) :=
  useCertificate.withExpected [.assignedStateLand, .countyOrHigher, .useCertificate]

@[legal_model] def useCertificateTerms : LegalModel.EnumerationMapping useCertificateElements :=
  useCertificateElements.mapSingleExplicit
    "依法确定给全民所有制单位、集体经济组织等使用的国家所有的草原，由县级以上人民政府登记，核发使用权证，确认草原使用权。"
    [.assignedStateLand, .countyOrHigher, .useCertificate]

@[legal_model, legal_organization_use] def useCertificateBodies : OrganizationReferences useCertificateTerms :=
  ⟨fun
    | .countyOrHigher => some (.organizationType localGovernmentType)
    | _ => none⟩

@[norm_projection] def useCertificateProjection : LegalModel.EnumerationProjection useCertificateElements :=
  { relation := .procedure
    actor := "县级以上人民政府"
    prerequisites := ["依法确定给全民所有制单位、集体经济组织等使用"]
    decode := useCertificateTerms.decodeExact
        "对依法确定给全民所有制单位、集体经济组织等使用的国家所有的草原进行登记，核发使用权证，确认草原使用权"
        "依法确定给全民所有制单位、集体经济组织等使用的国家所有的草原，由县级以上人民政府登记，核发使用权证，确认草原使用权。"
    auditModelOmissions := true }

@[legal_model] def inventoryElements : LegalModel (List TenureElement) :=
  inventory.withExpected [.unassignedStateLand, .countyOrHigher, .registerAndManage]

@[legal_model] def inventoryTerms : LegalModel.EnumerationMapping inventoryElements :=
  inventoryElements.mapSingleExplicit
    "未确定使用权的国家所有的草原，由县级以上人民政府登记造册，并负责保护管理。"
    [.unassignedStateLand, .countyOrHigher, .registerAndManage]

@[legal_model, legal_organization_use] def inventoryBodies : OrganizationReferences inventoryTerms :=
  ⟨fun
    | .countyOrHigher => some (.organizationType localGovernmentType)
    | _ => none⟩

@[norm_projection] def inventoryProjection : LegalModel.EnumerationProjection inventoryElements :=
  { relation := .procedure
    actor := "县级以上人民政府"
    prerequisites := ["未确定使用权的国家所有的草原"]
    decode := inventoryTerms.decodeExact
        "对未确定使用权的国家所有的草原进行登记造册，并负责保护管理"
        "未确定使用权的国家所有的草原，由县级以上人民政府登记造册，并负责保护管理。"
    auditModelOmissions := true }

@[legal_model] def titleCertificateElements : LegalModel (List TenureElement) :=
  titleCertificate.withExpected [.collectiveLand, .countyOnly, .titleCertificate]

@[legal_model] def titleCertificateTerms : LegalModel.EnumerationMapping titleCertificateElements :=
  titleCertificateElements.mapSingleExplicit
    "集体所有的草原，由县级人民政府登记，核发所有权证，确认草原所有权。"
    [.collectiveLand, .countyOnly, .titleCertificate]

@[legal_model, legal_organization_use] def titleCertificateBodies : OrganizationReferences titleCertificateTerms :=
  ⟨fun
    | .countyOnly => some (.organizationType localGovernmentType)
    | _ => none⟩

@[norm_projection] def titleCertificateProjection : LegalModel.EnumerationProjection titleCertificateElements :=
  { relation := .procedure
    actor := "县级人民政府"
    prerequisites := ["集体所有的草原"]
    decode := titleCertificateTerms.decodeExact
        "对集体所有的草原进行登记，核发所有权证，确认草原所有权"
        "集体所有的草原，由县级人民政府登记，核发所有权证，确认草原所有权。"
    auditModelOmissions := true }

@[legal_model] def changeEntryElements : LegalModel (List TenureElement) :=
  missingChangeEntry.withExpected [.lawfulChange, .amendmentRegistration]

@[legal_model] def changeEntryTerms : LegalModel.EnumerationMapping changeEntryElements :=
  changeEntryElements.mapSingleExplicit
    "依法改变草原权属的，应当办理草原权属变更登记手续。"
    [.lawfulChange, .amendmentRegistration]

@[norm_projection] def changeEntryProjection : LegalModel.EnumerationProjection changeEntryElements :=
  { relation := .procedure
    actor := "依法改变草原权属的单位或个人"
    prerequisites := ["依法改变草原权属"]
    decode := changeEntryTerms.decodeExact
        "办理草原权属变更登记手续"
        "依法改变草原权属的，应当办理草原权属变更登记手续。"
    auditModelOmissions := true }

-- 第12条的抽取记录只单列权利。后半句另做原文映射，不把禁止义务塞进权利事项的解码。
@[legal_model] def noInfringement : LegalModel (List TenureElement) :=
  registeredRights.atSource
    (.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 12) "1" "任何单位或者个人不得侵犯。")
    [.nonInfringement] "任何单位和个人均负有不侵犯上述已登记权利的义务。"
    "与本款前半句合读。此项只有原文映射，现有抽取未单列禁止规范。"

@[legal_model] def noInfringementTerms : LegalModel.EnumerationMapping noInfringement :=
  noInfringement.mapSingleExplicit "任何单位或者个人不得侵犯" [.nonInfringement]

@[legal_model] def registeredRightsElements : LegalModel (List TenureElement) :=
  registeredProtection.withExpected [.registeredTitle, .registeredUse]

@[legal_model] def registeredRightsTerms : LegalModel.EnumerationMapping registeredRightsElements :=
  registeredRightsElements.mapSingleExplicit
    "依法登记的草原所有权和使用权受法律保护"
    [.registeredTitle, .registeredUse]

@[norm_projection] def registeredRightsProjection : LegalModel.EnumerationProjection registeredRightsElements :=
  { relation := .right
    actor := "依法登记的草原所有权人和使用权人"
    prerequisites := ["依法登记"]
    decode := registeredRightsTerms.decodeExact
        "草原所有权和使用权受法律保护"
        "依法登记的草原所有权和使用权受法律保护"
    auditModelOmissions := true }

@[legal_model] def negotiationElements : LegalModel (List TenureElement) :=
  afterNegotiation.withExpected [.partyNegotiation, .failedNegotiation]

@[legal_model] def negotiationTerms : LegalModel.EnumerationMapping negotiationElements :=
  negotiationElements.mapSingleExplicit
    "草原所有权、使用权的争议，由当事人协商解决；协商不成的，由有关人民政府处理。"
    [.partyNegotiation, .failedNegotiation]

@[norm_projection] def negotiationProjection : LegalModel.EnumerationProjection negotiationElements :=
  { relation := .procedure
    actor := "当事人"
    prerequisites := ["发生草原所有权、使用权争议"]
    decode := negotiationTerms.decodeExact
        "草原所有权、使用权的争议，由当事人协商解决；协商不成的，由有关人民政府处理"
        "草原所有权、使用权的争议，由当事人协商解决；协商不成的，由有关人民政府处理。"
    auditModelOmissions := true }

@[legal_model] def forumElements : LegalModel (List TenureElement) :=
  governmentLevel.withExpected [.unitDispute, .personDispute]

@[legal_model] def forumTerms : LegalModel.EnumerationMapping forumElements :=
  forumElements.mapSingleExplicit
    "单位之间的争议，由县级以上人民政府处理；个人之间、个人与单位之间的争议，由乡（镇）人民政府或者县级以上人民政府处理。"
    [.unitDispute, .personDispute]

@[legal_model, legal_organization_use] def forumBodies : OrganizationReferences forumTerms :=
  ⟨fun
    | .unitDispute => some (.organizationType localGovernmentType)
    | .personDispute => some (.organizationType localGovernmentType)
    | _ => none⟩

@[norm_projection] def forumProjection : LegalModel.EnumerationProjection forumElements :=
  { relation := .procedure
    actor := "有关人民政府"
    prerequisites := ["草原所有权、使用权争议协商不成"]
    decode := forumTerms.decodeExact
        "单位之间的争议，由县级以上人民政府处理；个人之间、个人与单位之间的争议，由乡（镇）人民政府或者县级以上人民政府处理"
        "单位之间的争议，由县级以上人民政府处理；个人之间、个人与单位之间的争议，由乡（镇）人民政府或者县级以上人民政府处理。"
    auditModelOmissions := true }

@[legal_model] def suitElements : LegalModel (List TenureElement) :=
  suitRoute.withExpected [.dissatisfaction, .judicialRemedy]

@[legal_model] def suitTerms : LegalModel.EnumerationMapping suitElements :=
  suitElements.mapSingleExplicit
    "当事人对有关人民政府的处理决定不服的，可以依法向人民法院起诉。"
    [.dissatisfaction, .judicialRemedy]

@[norm_projection] def suitProjection : LegalModel.EnumerationProjection suitElements :=
  { relation := .right
    actor := "当事人"
    prerequisites := ["对有关人民政府的处理决定不服"]
    decode := suitTerms.decodeExact
        "对有关人民政府的处理决定不服的，可以依法向人民法院起诉"
        "当事人对有关人民政府的处理决定不服的，可以依法向人民法院起诉。"
    auditModelOmissions := true }

@[legal_model] def standstillElements : LegalModel (List TenureElement) :=
  standstill.withExpected [.pendingDispute, .existingUse, .landIntegrity, .facilityIntegrity]

@[legal_model] def standstillTerms : LegalModel.EnumerationMapping standstillElements :=
  standstillElements.mapSingleExplicit
    "在草原权属争议解决前，任何一方不得改变草原利用现状，不得破坏草原和草原上的设施。"
    [.pendingDispute, .existingUse, .landIntegrity, .facilityIntegrity]

@[norm_projection] def standstillProjection : LegalModel.EnumerationProjection standstillElements :=
  { relation := .prohibition
    actor := "任何一方"
    prerequisites := ["在草原权属争议解决前"]
    proceduralTiming := some "草原权属争议解决前"
    decode := standstillTerms.decodeExact
        "改变草原利用现状，破坏草原和草原上的设施"
        "在草原权属争议解决前，任何一方不得改变草原利用现状，不得破坏草原和草原上的设施。"
    auditModelOmissions := true }

/-! ## 条款位置、机关与抽取边界 -/

-- 除计算结果外，核对各项结论真正援引的版本、条款及机关类别。
example :
    let ref : ArticleId → String → LawSource.Provision := fun a p =>
      ⟨.registered "cn_07_003", "2021-04-29", a, p⟩
    [stateTitle.provision, disposition.provision, designation.provision, unitDuties.provision,
      useCertificate.provision, inventory.provision, titleCertificate.provision, missingChangeEntry.provision,
      registeredProtection.provision, registeredRights.provision, noInfringement.provision,
      afterNegotiation.provision, governmentLevel.provision, suitRoute.provision, standstill.provision] =
    [ref 9 "1", ref 9 "2", ref 10 "1", ref 10 "2",
      ref 11 "1", ref 11 "2", ref 11 "3", ref 11 "4",
      ref 12 "1", ref 12 "1", ref 12 "1",
      ref 16 "1", ref 16 "2", ref 16 "3", ref 16 "4"] := by
  rfl

example :
    let localGov := some (OrgRef.organizationType localGovernmentType)
    titleBodies.referent .stateCouncilRepresentation = some (.organization stateCouncilOrgId) ∧
    useCertificateBodies.referent .countyOrHigher = localGov ∧
    inventoryBodies.referent .countyOrHigher = localGov ∧
    titleCertificateBodies.referent .countyOnly = localGov ∧
    forumBodies.referent .unitDispute = localGov ∧ forumBodies.referent .personDispute = localGov ∧
    levelBodies.referent .township = localGov := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

-- 权利记录只解出受保护的两类权利。后半句的禁止义务另从原文读取。
example :
    registeredRightsProjection.decode "草原所有权和使用权受法律保护" =
      some [.registeredTitle, .registeredUse] ∧
    registeredRightsProjection.decode "任何单位或者个人不得侵犯" = none ∧
    noInfringementTerms.decode "任何单位或者个人不得侵犯" = some [.nonInfringement] ∧
    levelTerms.decode "县级以上人民政府" = some [.county, .aboveCounty] ∧
    partyKindsMapping.decode "个人与单位之间" = some [.personAndUnit] := by
  decide +kernel

end CnLaw.Semantics.Ecology.Grassland.Tenure
