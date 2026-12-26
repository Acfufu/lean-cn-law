import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国献血法》第15、16条　应急采血与临床用血
1997-12-29 公布，1998-10-01 施行。https://www.nhc.gov.cn/zwgk/falv/200804/060ad0954f5340dfbf1043c83d5d1239.shtml
-/

namespace CnLaw.Semantics.BloodDonation.EmergencyUse
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Measure where
  | selfStorage | family | relativesAndFriends | unit | society
  | managementRules | research | dissemination
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Check where
  | collectionSafety | useSafety | plan | rational | scientific | waste | abuse | components
  deriving DecidableEq, Repr

@[legal_model] def mobilization : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 15 "1"
    "为保障公民临床急救用血的需要，国家提倡并指导择期手术的患者自身储血，动员家庭、亲友、所在单位以及社会互助献血").literalModel
    "自身储血的提倡与指导针对择期手术患者，互助动员另列四类。"
    "第15条第1款，限国家。"
    [.selfStorage, .family, .relativesAndFriends, .unit, .society]

@[legal_model] def mobilizationMap : LegalModel.EnumerationMapping mobilization :=
  mobilization.mapSingleExplicit "为保障公民临床急救用血的需要，国家提倡并指导择期手术的患者自身储血，动员家庭、亲友、所在单位以及社会互助献血"
    [.selfStorage, .family, .relativesAndFriends, .unit, .society]

@[norm_projection] def mobilizationProjection : LegalModel.EnumerationProjection mobilization :=
  mobilizationMap.statement .purpose "国家"
    (decode := mobilizationMap.decodeExact "提倡并指导择期手术的患者自身储血，动员家庭、亲友、所在单位以及社会互助献血"
      "为保障公民临床急救用血的需要，国家提倡并指导择期手术的患者自身储血，动员家庭、亲友、所在单位以及社会互助献血")
    (prerequisites := ["为保障公民临床急救用血的需要"])

/-- 已发生临床用血。区分本机构临时采集、其他方式自行采集、外供和来源待核。 -/
@[legal_model, legal_non_action] inductive Origin where
  | temporary | otherCollection | supplied | unresolved
  deriving DecidableEq, Repr

attribute [legal_auxiliary "本机构自行采集但已确认并非临时采集，用于检验第15条第2款的方式限制"]
  Origin.otherCollection
attribute [legal_auxiliary "外部供血用作本机构未自行采集的对照，仍须核临床用血要求"]
  Origin.supplied
attribute [legal_auxiliary "尚不能确定本机构是否临时采集，保留来源证据待核状态"]
  Origin.unresolved

@[legal_model] def permission : LegalModel (List Origin) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 15 "2"
    "为保证应急用血，医疗机构可以临时采集血液").literalModel
    "仅核应急目的下临时采集的许可依据，不推导必须采集。"
    "第15条第2款，限医疗机构。"
    [.temporary]

@[legal_model] def permissionMap : LegalModel.EnumerationMapping permission :=
  permission.mapSingleExplicit "为保证应急用血，医疗机构可以临时采集血液"
    [.temporary]

@[norm_projection] def permissionProjection : LegalModel.EnumerationProjection permission :=
  permissionMap.statement .permission "医疗机构"
    (decode := permissionMap.decodeExact "临时采集血液"
      "为保证应急用血，医疗机构可以临时采集血液")
    (prerequisites := ["为保证应急用血"])

@[legal_model] def safety : LegalModel (List Check) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 15 "2"
    "但应当依照本法规定，确保采血用血安全").literalModel
    "实际临时采集时采血与用血安全都须核查。"
    "第15条第2款，限医疗机构。"
    [.collectionSafety, .useSafety]

@[legal_model] def safetyMap : LegalModel.EnumerationMapping safety :=
  safety.mapSingleExplicit "但应当依照本法规定，确保采血用血安全"
    [.collectionSafety, .useSafety]

@[norm_projection] def safetyProjection : LegalModel.EnumerationProjection safety :=
  safetyMap.statement .duty "医疗机构"
    (decode := safetyMap.decodeExact "确保采血用血安全"
      "但应当依照本法规定，确保采血用血安全")
    (prerequisites := ["临时采集血液"])
    (territorialScope := some "依照本法规定")

@[legal_model] def planning : LegalModel (List Check) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 16 "1"
    "医疗机构临床用血应当制定用血计划，遵循合理、科学的原则").literalModel
    "制定计划与合理、科学原则分别核查。"
    "第16条第1款，限医疗机构。"
    [.plan, .rational, .scientific]

@[legal_model] def planningMap : LegalModel.EnumerationMapping planning :=
  planning.mapSingleExplicit "医疗机构临床用血应当制定用血计划，遵循合理、科学的原则"
    [.plan, .rational, .scientific]

@[norm_projection] def planningProjection : LegalModel.EnumerationProjection planning :=
  planningMap.statement .duty "医疗机构"
    (decode := planningMap.decodeExact "制定用血计划，遵循合理、科学的原则"
      "医疗机构临床用血应当制定用血计划，遵循合理、科学的原则")
    (prerequisites := ["临床用血"])

@[legal_model] def prohibited : LegalModel (List Check) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 16 "1"
    "不得浪费和滥用血液").literalModel
    "分别禁止浪费与滥用，任一即可构成对应问题。"
    "第16条第1款，限医疗机构。"
    [.waste, .abuse]

@[legal_model] def prohibitedMap : LegalModel.EnumerationMapping prohibited :=
  prohibited.mapSingleExplicit "不得浪费和滥用血液"
    [.waste, .abuse]

@[norm_projection] def prohibitedProjection : LegalModel.EnumerationProjection prohibited :=
  prohibitedMap.statement .prohibition "医疗机构"
    (decode := prohibitedMap.decodeExact "浪费和滥用血液"
      "不得浪费和滥用血液")

@[legal_model] def promotion : LegalModel (List Check) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 16 "2"
    "医疗机构应当积极推行按血液成份针对医疗实际需要输血").literalModel
    "核机构积极推行按需成份输血的情况，不强制每例使用成份血。"
    "第16条第2款，限医疗机构。"
    [.components]

@[legal_model] def promotionMap : LegalModel.EnumerationMapping promotion :=
  promotion.mapSingleExplicit "医疗机构应当积极推行按血液成份针对医疗实际需要输血"
    [.components]

@[norm_projection] def promotionProjection : LegalModel.EnumerationProjection promotion :=
  promotionMap.statement .duty "医疗机构"
    (decode := promotionMap.decodeExact "积极推行按血液成份针对医疗实际需要输血"
      "医疗机构应当积极推行按血液成份针对医疗实际需要输血")

@[legal_model] def rulemaking : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 16 "2"
    "具体管理办法由国务院卫生行政部门制定").literalModel
    "制定具体管理办法的职权属于国务院卫生行政部门。"
    "第16条第2款，限国务院卫生行政部门。"
    [.managementRules]

@[legal_model] def rulemakingMap : LegalModel.EnumerationMapping rulemaking :=
  rulemaking.mapSingleExplicit "具体管理办法由国务院卫生行政部门制定"
    [.managementRules]

@[norm_projection] def rulemakingProjection : LegalModel.EnumerationProjection rulemaking :=
  rulemakingMap.statement .authority "国务院卫生行政部门"
    (decode := rulemakingMap.decodeExact "制定具体管理办法"
      "具体管理办法由国务院卫生行政部门制定")

@[legal_model] def innovation : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_032", "1997-12-29"⟩ 16 "3"
    "国家鼓励临床用血新技术的研究和推广").literalModel
    "研究和推广均属国家鼓励范围，不给医疗机构增加采用义务。"
    "第16条第3款，限国家。"
    [.research, .dissemination]

@[legal_model] def innovationMap : LegalModel.EnumerationMapping innovation :=
  innovation.mapSingleExplicit "国家鼓励临床用血新技术的研究和推广"
    [.research, .dissemination]

@[norm_projection] def innovationProjection : LegalModel.EnumerationProjection innovation :=
  innovationMap.statement .purpose "国家"
    (decode := innovationMap.decodeExact "鼓励临床用血新技术的研究和推广"
      "国家鼓励临床用血新技术的研究和推广")


/-- 逐项证据按原句的肯定方向输入，例如 waste 成立即确有浪费。 -/
@[legal_model] structure Episode where
  origin : Origin
  emergencyPurpose : FactStatus
  evidence : Check → FactStatus

/-- 只问能否援引本款临采许可。外供不援引，不能据此推断外供违法。 -/
@[legal_model] def basis (e : Episode) : FactStatus :=
  let covered := match e.origin with
    | .unresolved => FactStatus.undetermined
    | o => FactStatus.ofBool (decide (o ∈ permission.expected))
  covered.and e.emergencyPurpose

/-- 就已发生的临床用血检查问题。临采事实决定安全条款的适用，许可依据另核。 -/
@[legal_model] def issue (e : Episode) (c : Check) : FactStatus :=
  if c ∈ safety.expected then
    match e.origin with
    | .temporary => (e.evidence c).not
    | .unresolved => FactStatus.undetermined.and (e.evidence c).not
    | _ => .negated
  else if c ∈ prohibited.expected then e.evidence c
  else (e.evidence c).not

@[legal_model] def findings (e : Episode) (status : FactStatus) : List Check :=
  (safety.expected ++ planning.expected ++ prohibited.expected ++ promotion.expected).filter
    fun c => decide (issue e c = status)

/-- 国家备血动员范围。择期手术待核只影响自身储血一支。 -/
@[legal_model] def preparation (elective : FactStatus) (m : Measure) : FactStatus :=
  if m ∈ mobilization.expected then
    if m = .selfStorage then elective else .established
  else .negated

@[legal_model] def preparationModel : LegalModel (FactStatus → Measure → FactStatus) :=
  ⟨{ mobilization.reading with
     externalFacts := ["患者是否接受择期手术。"] }, preparation⟩

@[legal_model] def basisModel : LegalModel (Episode → FactStatus) :=
  ⟨{ permission.reading with
     externalFacts := ["实际采集方式与应急用血目的。"] }, basis⟩

@[legal_model] def reviewModel :
    LegalModel ((Episode → Check → FactStatus) × (Episode → FactStatus → List Check)) :=
  ⟨{ source := planning.reading.source, methods := [.literal]
     conclusion := "应急目的不免除临床用血要求。临采安全另依实际来源核验。"
     scopeNote := "限已发生临床用血的医疗机构，分别列出问题与待核事项。"
     supporting := [
       ⟨permission.reading.source, .relatedProvision, "临采许可仅指应急目的。"⟩,
       ⟨safety.reading.source, .relatedProvision, "对临时采集另核采血和用血安全。"⟩,
       ⟨prohibited.reading.source, .relatedProvision, "两种禁行分别检查。"⟩,
       ⟨promotion.reading.source, .relatedProvision, "查机构积极推行的情况。"⟩]
     externalFacts := ["来源、安全、用血计划、合理与科学、浪费与滥用及成份输血推行情况。"] },
    (issue, findings)⟩

theorem preparation_iff (f : FactStatus) (m : Measure) :
    preparation f m = .established ↔
      (m = .selfStorage ∧ f = .established) ∨ m = .family ∨
      m = .relativesAndFriends ∨ m = .unit ∨ m = .society := by
  cases m <;> cases f <;> decide

theorem preparation_pending (f : FactStatus) (m : Measure) :
    preparation f m = .undetermined ↔ m = .selfStorage ∧ f = .undetermined := by
  cases m <;> cases f <;> decide

theorem basis_iff (e : Episode) :
    basis e = .established ↔ e.origin = .temporary ∧ e.emergencyPurpose = .established := by
  rcases e with ⟨o, p, _⟩
  dsimp only [basis]
  cases o <;> cases p <;> decide

theorem basis_pending (e : Episode) :
    basis e = .undetermined ↔
      (e.origin = .temporary ∧ e.emergencyPurpose = .undetermined) ∨
      (e.origin = .unresolved ∧ e.emergencyPurpose ≠ .negated) := by
  rcases e with ⟨o, p, _⟩
  dsimp only [basis]
  cases o <;> cases p <;> decide

theorem findings_iff (e : Episode) (s : FactStatus) (c : Check) :
    c ∈ findings e s ↔ issue e c = s := by
  unfold findings
  rw [List.mem_filter, decide_eq_true_eq, and_iff_right_iff_imp]
  intro _
  cases c <;> decide

theorem safety_iff (e : Episode) (c : Check) (hc : c = .collectionSafety ∨ c = .useSafety) :
    c ∈ findings e .established ↔ e.origin = .temporary ∧ e.evidence c = .negated := by
  rw [findings_iff]
  have mem : c ∈ safety.expected := by rcases hc with rfl | rfl <;> decide
  unfold issue
  simp only [mem, ↓reduceIte]
  cases e.origin <;> simp [FactStatus.not_eq_established_iff, FactStatus.and_eq_established_iff]

theorem either_prohibited (e : Episode) :
    (.waste ∈ findings e .established ∨ .abuse ∈ findings e .established) ↔
      e.evidence .waste = .established ∨ e.evidence .abuse = .established := by
  rw [findings_iff, findings_iff]
  rfl

theorem clinical_iff (e : Episode) (c : Check)
    (hc : c = .plan ∨ c = .rational ∨ c = .scientific ∨ c = .components) :
    c ∈ findings e .established ↔ e.evidence c = .negated := by
  rw [findings_iff]
  rcases hc with rfl | rfl | rfl | rfl <;> exact FactStatus.not_eq_established_iff _

theorem clinical_status (e : Episode) (s : FactStatus) (c : Check)
    (h₁ : c ≠ .collectionSafety) (h₂ : c ≠ .useSafety) :
    c ∈ findings e s ↔
      (if c = .waste ∨ c = .abuse then e.evidence c else (e.evidence c).not) = s := by
  rw [findings_iff]
  cases c <;> first | contradiction | rfl

theorem purpose_no_waiver (e : Episode) (p : FactStatus) (s : FactStatus) :
    findings { e with emergencyPurpose := p } s = findings e s := by
  rfl

theorem policy_separate (m : Measure) :
    (m ∈ innovation.expected ↔ m = .research ∨ m = .dissemination) ∧
    (m ∈ rulemaking.expected ↔ m = .managementRules) := by
  cases m <;> decide

theorem pending_safety (e : Episode) (c : Check) (hc : c = .collectionSafety ∨ c = .useSafety) :
    c ∈ findings e .undetermined ↔
      (e.origin = .temporary ∧ e.evidence c = .undetermined) ∨
      (e.origin = .unresolved ∧ e.evidence c ≠ .established) := by
  rw [findings_iff]
  have mem : c ∈ safety.expected := by rcases hc with rfl | rfl <;> decide
  unfold issue
  simp only [mem, ↓reduceIte]
  cases e.origin <;> cases e.evidence c <;> decide

/- 合成对照。已确认应急临采，采血安全与计划欠缺，滥用待核。 -/
example :
    let e : Episode := ⟨.temporary, .established, fun
      | .collectionSafety | .plan | .waste => .negated
      | .abuse => .undetermined
      | _ => .established⟩
    basis e = .established ∧
    findings e .established = [.collectionSafety, .plan] ∧
    findings e .undetermined = [.abuse] := by decide

/- 来源待核与目的待核影响不同。浪费成立，无需同时证明滥用。 -/
example :
    let e : Episode := ⟨.unresolved, .established, fun
      | .useSafety | .abuse => .negated
      | _ => .established⟩
    let t := { e with origin := .temporary, emergencyPurpose := .undetermined }
    basis e = .undetermined ∧ findings e .established = [.waste] ∧
    findings e .undetermined = [.useSafety] ∧ basis t = .undetermined ∧
    findings t .established = [.useSafety, .waste] := by decide

/- 来源不明且已排除应急目的。计划确实欠缺，科学性待核，采血安全已确认。 -/
example :
    let e : Episode := ⟨.unresolved, .negated, fun
      | .plan | .waste | .abuse => .negated
      | .scientific => .undetermined
      | _ => .established⟩
    basis e = .negated ∧ findings e .established = [.plan] ∧
    findings e .undetermined = [.scientific] := by decide

/- 外供与非临时采集均不能援引第15条临采许可。 -/
example :
    let e : Episode := ⟨.supplied, .established, fun
      | .collectionSafety | .useSafety | .waste | .components => .negated
      | _ => .established⟩
    basis e = .negated ∧ basis { e with origin := .otherCollection } = .negated ∧
    findings e .established = [.abuse, .components] ∧
    findings { e with origin := .otherCollection } .established = [.abuse, .components] := by decide

/- 非应急临采不能援引许可。即使许可依据不足，安全与计划可逐项查明。 -/
example :
    let e : Episode := ⟨.temporary, .negated, fun
      | .waste | .abuse => .negated
      | _ => .established⟩
    basis e = .negated ∧ findings e .established = [] ∧ findings e .undetermined = [] ∧
    preparation .undetermined .selfStorage = .undetermined ∧
    preparation .undetermined .family = .established := by decide

end CnLaw.Semantics.BloodDonation.EmergencyUse
