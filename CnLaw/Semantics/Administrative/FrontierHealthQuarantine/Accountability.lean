import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 国境卫生检疫中的配合、权益保护与追责

《中华人民共和国国境卫生检疫法》第6、49、50条，2024-06-28 修订，2025-01-01 施行。
https://wjw.fujian.gov.cn/xxgk/fgwj/flfg/202407/t20240701_6477180.htm
-/

namespace CnLaw.Semantics.FrontierHealthQuarantine.Accountability
open CnLaw CnLaw.Organization

/-- 原文记录的定位标识。 -/
@[legal_model, legal_non_action] inductive Clause where
  | cooperation | protection | misconduct | liability
  deriving DecidableEq, Repr

@[legal_model] def cooperationText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_009", "2024-06-28"⟩ (.ordinary 6) "1"
    "海关依法履行国境卫生检疫职责，有关单位和个人应当予以配合，不得拒绝或者阻碍。").literalModel
    "有关单位或个人未配合、拒绝或阻碍任一成立，即违反配合要求。"
    "固定同一有关单位或个人，核实海关履职及其合法性。" [.cooperation]

@[legal_model] def cooperationMap : LegalModel.EnumerationMapping cooperationText :=
  cooperationText.mapSingle "海关依法履行国境卫生检疫职责，有关单位和个人应当予以配合，不得拒绝或者阻碍。"

@[norm_projection] def cooperationProjection : LegalModel.EnumerationProjection cooperationText :=
  cooperationMap.statement .duty "有关单位和个人"
    (decode := cooperationMap.decodeExact "配合海关依法履行国境卫生检疫职责，不得拒绝或者阻碍"
      "海关依法履行国境卫生检疫职责，有关单位和个人应当予以配合，不得拒绝或者阻碍。")
    (wrongActors := ["海关"])
    (variants := [(fun _ => "不得拒绝或者阻碍", none)])

@[legal_model] def protectionText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_009", "2024-06-28"⟩ (.ordinary 6) "2"
    "海关履行国境卫生检疫职责，应当依法保护商业秘密、个人隐私和个人信息，不得侵犯有关单位和个人的合法权益。").literalModel
    "海关履职中任一保护义务未履行或侵犯合法权益，即违反本款。"
    "分项核实是否有保护义务违反，不以相对人先配合为条件。" [.protection]

@[legal_model] def protectionMap : LegalModel.EnumerationMapping protectionText :=
  protectionText.mapSingle "海关履行国境卫生检疫职责，应当依法保护商业秘密、个人隐私和个人信息，不得侵犯有关单位和个人的合法权益。"

@[norm_projection] def protectionProjection : LegalModel.EnumerationProjection protectionText :=
  protectionMap.statement .duty "海关"
    (decode := protectionMap.decodeExact "依法保护商业秘密、个人隐私和个人信息，不得侵犯有关单位和个人的合法权益"
      "海关履行国境卫生检疫职责，应当依法保护商业秘密、个人隐私和个人信息，不得侵犯有关单位和个人的合法权益。")
    (prerequisites := ["履行国境卫生检疫职责"])
    (wrongActors := ["有关单位和个人"])
    (variants := [(fun _ => "依法保护商业秘密和个人信息，不得侵犯有关单位和个人的合法权益", none)])

@[legal_model] def misconductText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_009", "2024-06-28"⟩ (.ordinary 49) "1"
    "海关等有关部门、地方人民政府及其工作人员在国境卫生检疫工作中玩忽职守、滥用职权、徇私舞弊的，由上级机关或者所在单位责令改正，对负有责任的领导人员和直接责任人员依法给予处分。").literalModel
    "三类行为择一触发改正，处分另查个人责任。"
    "主体范围、工作关联、行为定性、机关关系与个人归责均须外核。" [.misconduct]

@[legal_model] def misconductMap : LegalModel.EnumerationMapping misconductText :=
  misconductText.mapSingle "海关等有关部门、地方人民政府及其工作人员在国境卫生检疫工作中玩忽职守、滥用职权、徇私舞弊的，由上级机关或者所在单位责令改正，对负有责任的领导人员和直接责任人员依法给予处分。"

@[norm_projection] def misconductProjection : LegalModel.EnumerationProjection misconductText :=
  misconductMap.statement .penalty "海关等有关部门、地方人民政府及其工作人员"
    (decode := misconductMap.decodeExact "玩忽职守、滥用职权、徇私舞弊的，由上级机关或者所在单位责令改正，对负有责任的领导人员和直接责任人员依法给予处分"
      "海关等有关部门、地方人民政府及其工作人员在国境卫生检疫工作中玩忽职守、滥用职权、徇私舞弊的，由上级机关或者所在单位责令改正，对负有责任的领导人员和直接责任人员依法给予处分。")
    (prerequisites := ["在国境卫生检疫工作中玩忽职守、滥用职权、徇私舞弊"])
    (wrongActors := ["上级机关或者所在单位"])
    (variants := [(fun _ => "由上级机关或者所在单位责令改正，对领导人员依法给予处分", none)])

@[legal_model] def liabilityText : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_009", "2024-06-28"⟩ (.ordinary 50) "1"
    "违反本法规定，构成违反治安管理行为的，由公安机关依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。").literalModel
    "违反本法后，公安机关依法给予治安管理处罚和依法追究刑事责任各有构成条件。"
    "固定同一行为人和行为，两项构成分别由外部认定，不决定并罚或竞合。" [.liability]

@[legal_model] def liabilityMap : LegalModel.EnumerationMapping liabilityText :=
  liabilityText.mapSingle "违反本法规定，构成违反治安管理行为的，由公安机关依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。"

@[norm_projection] def liabilityProjection : LegalModel.EnumerationProjection liabilityText :=
  liabilityMap.statement .penalty "违反本法规定的行为人"
    (decode := liabilityMap.decodeExact "构成违反治安管理行为的，由公安机关依法给予治安管理处罚；构成犯罪的，依法追究刑事责任"
      "违反本法规定，构成违反治安管理行为的，由公安机关依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。")
    (prerequisites := ["违反本法规定", "构成违反治安管理行为或构成犯罪"])
    (wrongActors := ["公安机关"])
    (variants := [(fun _ => "构成犯罪的，依法追究刑事责任", none)])

/-- 同一履职事件。保护项指已认定的违反，缺少证据时填待核。 -/
@[legal_model] structure Encounter where
  performing : FactStatus
  lawful : FactStatus
  cooperated : FactStatus
  refused : FactStatus
  obstructed : FactStatus
  tradeSecretBreach : FactStatus
  privacyBreach : FactStatus
  personalInfoBreach : FactStatus
  rightsInfringed : FactStatus

@[legal_model] def partyBreach : LegalModel (Encounter → FactStatus) :=
  cooperationText.withExpected (fun e : Encounter =>
    e.performing.and (e.lawful.and (e.cooperated.not.or (e.refused.or e.obstructed))))

@[legal_model] def customsBreach : LegalModel (Encounter → FactStatus) :=
  protectionText.withExpected (fun e : Encounter =>
    e.performing.and (e.tradeSecretBreach.or
      (e.privacyBreach.or (e.personalInfoBreach.or e.rightsInfringed))))

theorem cooperation_test (e : Encounter) :
    (partyBreach.expected e = .established ↔
      e.performing = .established ∧ e.lawful = .established ∧
      (e.cooperated = .negated ∨ e.refused = .established ∨ e.obstructed = .established)) ∧
    (partyBreach.expected e = .negated ↔
      e.performing = .negated ∨ e.lawful = .negated ∨
      (e.cooperated = .established ∧ e.refused = .negated ∧ e.obstructed = .negated)) := by
  simp [partyBreach, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem protection_test (e : Encounter) :
    (customsBreach.expected e = .established ↔
      e.performing = .established ∧ (e.tradeSecretBreach = .established ∨
      e.privacyBreach = .established ∨ e.personalInfoBreach = .established ∨
      e.rightsInfringed = .established)) ∧
    (customsBreach.expected e = .negated ↔
      e.performing = .negated ∨ (e.tradeSecretBreach = .negated ∧
      e.privacyBreach = .negated ∧ e.personalInfoBreach = .negated ∧
      e.rightsInfringed = .negated)) := by
  simp [customsBreach, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 仅改变履职合法性的认定，不改变海关的保护责任。 -/
theorem refusal_and_privacy (lawful : FactStatus) :
    let e : Encounter := ⟨.established, lawful, .negated, .established, .negated,
      .negated, .established, .negated, .negated⟩
    partyBreach.expected e = lawful ∧ customsBreach.expected e = .established := by
  cases lawful <;> decide

/-- 核查同一事件的行为人、拟责令改正机关、拟处分人员。 -/
@[legal_model] structure Review where
  /-- 海关等有关部门、地方人民政府或其工作人员。 -/
  coveredActor : FactStatus
  inQuarantineWork : FactStatus
  neglect : FactStatus
  abuse : FactStatus
  favoritism : FactStatus
  superior : FactStatus
  ownUnit : FactStatus
  leader : FactStatus
  leadershipResponsibility : FactStatus
  directlyResponsible : FactStatus

@[legal_model] def officialBreach : LegalModel (Review → FactStatus) :=
  misconductText.withExpected (fun r : Review =>
    r.coveredActor.and (r.inQuarantineWork.and (r.neglect.or (r.abuse.or r.favoritism))))
    "列明主体在国境卫生检疫工作中有三类行为之一，触发责令改正。"

/-- 两项分别判断所选机关责令改正、所选个人依法受处分的条件。 -/
@[legal_model] def accountability : LegalModel (Review → FactStatus × FactStatus) :=
  misconductText.withExpected (fun r : Review =>
    let trigger := officialBreach.expected r
    (trigger.and (r.superior.or r.ownUnit),
     trigger.and ((r.leader.and r.leadershipResponsibility).or r.directlyResponsible)))

theorem misconduct_test (r : Review) :
    (officialBreach.expected r = .established ↔
      r.coveredActor = .established ∧ r.inQuarantineWork = .established ∧
      (r.neglect = .established ∨ r.abuse = .established ∨ r.favoritism = .established)) ∧
    (officialBreach.expected r = .negated ↔
      r.coveredActor = .negated ∨ r.inQuarantineWork = .negated ∨
      (r.neglect = .negated ∧ r.abuse = .negated ∧ r.favoritism = .negated)) := by
  simp [officialBreach, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem correction_authority (r : Review) :
    ((accountability.expected r).1 = .established ↔ officialBreach.expected r = .established ∧
      (r.superior = .established ∨ r.ownUnit = .established)) ∧
    ((accountability.expected r).1 = .negated ↔ officialBreach.expected r = .negated ∨
      (r.superior = .negated ∧ r.ownUnit = .negated)) := by
  simp [accountability, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem discipline_target (r : Review) :
    ((accountability.expected r).2 = .established ↔ officialBreach.expected r = .established ∧
      ((r.leader = .established ∧ r.leadershipResponsibility = .established) ∨
       r.directlyResponsible = .established)) ∧
    ((accountability.expected r).2 = .negated ↔ officialBreach.expected r = .negated ∨
      ((r.leader = .negated ∨ r.leadershipResponsibility = .negated) ∧
       r.directlyResponsible = .negated)) := by
  simp [accountability, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem leadership_alone_insufficient (responsibility : FactStatus) :
    let r : Review := ⟨.established, .established, .negated, .established, .negated,
      .negated, .established, .established, responsibility, .negated⟩
    accountability.expected r = (.established, responsibility) := by
  cases responsibility <;> decide

theorem direct_responsibility_independent (superior own : FactStatus) :
    let r : Review := ⟨.established, .established, .established, .undetermined, .negated,
      superior, own, .negated, .negated, .established⟩
    accountability.expected r = (superior.or own, .established) := by
  cases superior <;> cases own <;> decide

/-- 拒绝与隐私侵害同时成立。仅滥用职权可能成立时，分开核对行为和领导责任。 -/
theorem privacy_and_discipline (abuse responsibility : FactStatus) :
    let e : Encounter := ⟨.established, .established, .negated, .established, .negated,
      .negated, .established, .negated, .negated⟩
    let r : Review := ⟨.established, e.performing, .negated, abuse, .negated,
      .established, .negated, .established, responsibility, .negated⟩
    partyBreach.expected e = .established ∧ customsBreach.expected e = .established ∧
    accountability.expected r = (abuse, abuse.and responsibility) := by
  cases abuse <;> cases responsibility <;> decide

/-- 输入本法违反事实、治安违法构成、犯罪构成。依次问公安机关依法处罚、依法追究刑责。 -/
@[legal_model] def consequences :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  liabilityText.withExpected (fun breach publicOrder crime : FactStatus =>
    (breach.and publicOrder, breach.and crime))

theorem separate_grounds (b p c : FactStatus) :
    ((consequences.expected b p c).1 = .established ↔ b = .established ∧ p = .established) ∧
    ((consequences.expected b p c).1 = .negated ↔ b = .negated ∨ p = .negated) ∧
    ((consequences.expected b p c).2 = .established ↔ b = .established ∧ c = .established) ∧
    ((consequences.expected b p c).2 = .negated ↔ b = .negated ∨ c = .negated) := by
  simp [consequences, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff]

/-- 单就同一海关行为的两处违反根据求并集，不把相对人的拒绝归给海关。 -/
@[legal_model] def customsConsequences :
    LegalModel (Encounter → Review → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := liabilityText.reading.source
     supporting := [⟨protectionText.reading.source, .relatedProvision, "海关保护义务。"⟩,
       ⟨misconductText.reading.source, .relatedProvision, "另核海关行为是否构成列举失职。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第6条第二款保护义务违反或第49条列明行为任一成立，仍须分别核对治安违法和犯罪构成。"
     scopeNote := "海关身份已定，工作关联取本次履职事实。复核表仅取三种行为定性，不跨主体移用。"
     externalFacts := ["海关在本次履职中是否有第49条所列任一行为，治安违法和犯罪是否分别构成。"] },
   fun e r publicOrder crime =>
     let customs := {r with coveredActor := .established, inQuarantineWork := e.performing}
     consequences.expected ((customsBreach.expected e).or (officialBreach.expected customs))
       publicOrder crime⟩

theorem customs_grounds (e : Encounter) (r : Review) (p c : FactStatus) :
    let listed := r.neglect.or (r.abuse.or r.favoritism)
    let b := (customsBreach.expected e).or (e.performing.and listed)
    ((customsConsequences.expected e r p c).1 = .established ↔
      (customsBreach.expected e = .established ∨
       (e.performing = .established ∧ listed = .established)) ∧ p = .established) ∧
    ((customsConsequences.expected e r p c).1 = .negated ↔
      (customsBreach.expected e = .negated ∧
       (e.performing = .negated ∨ listed = .negated)) ∨ p = .negated) ∧
    ((customsConsequences.expected e r p c).2 = .established ↔
      b = .established ∧ c = .established) ∧
    ((customsConsequences.expected e r p c).2 = .negated ↔
      b = .negated ∨ c = .negated) := by
  simp [customsConsequences, consequences, officialBreach, LegalModel.withExpected,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem failure_to_assist (p c : FactStatus) :
    let e : Encounter := ⟨.established, .established, .negated, .negated, .negated,
      .negated, .negated, .negated, .negated⟩
    let r : Review := ⟨.established, .established, .negated, .negated, .negated,
      .undetermined, .undetermined, .undetermined, .undetermined, .undetermined⟩
    partyBreach.expected e = .established ∧
    consequences.expected (partyBreach.expected e) p c = (p, c) ∧
    customsConsequences.expected e r p c = (.negated, .negated) := by
  cases p <;> cases c <;> decide

theorem privacy_without_misconduct (r : Review) (p c : FactStatus) :
    let e : Encounter := ⟨.established, .undetermined, .established, .negated, .negated,
      .negated, .established, .negated, .negated⟩
    partyBreach.expected e = .negated ∧
    customsConsequences.expected e r p c = (p, c) := by
  cases p <;> cases c <;> constructor <;> rfl

/-- 没有第6条保护义务违反，滥用职权的认定仍会改变治安责任的判断。 -/
theorem abuse_and_pending_crime (abuse : FactStatus) :
    let e : Encounter := ⟨.established, .undetermined, .established, .negated, .negated,
      .negated, .negated, .negated, .negated⟩
    let r : Review := ⟨.established, .established, .negated, abuse, .negated,
      .established, .negated, .established, .undetermined, .negated⟩
    accountability.expected r = (abuse, abuse.and .undetermined) ∧
    customsConsequences.expected e r .established .undetermined =
      (abuse, abuse.and .undetermined) ∧
    customsConsequences.expected e r .negated .established = (.negated, abuse) := by
  cases abuse <;> decide

end CnLaw.Semantics.FrontierHealthQuarantine.Accountability
