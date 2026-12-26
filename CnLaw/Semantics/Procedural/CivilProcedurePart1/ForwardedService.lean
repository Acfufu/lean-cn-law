import CnLaw.Semantics.Procedural.CivilProcedurePart1.PeriodsServiceAndMediation
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国民事诉讼法》第92–94条 转交送达的收文与签收
2023-09-01 修正，2024-01-01 施行，2026-12-26 核对。
https://ipc.court.gov.cn/zh-cn/news/view-6231.html
https://www.court.gov.cn/xinshidai/xiangqing/410562.html
-/

namespace CnLaw.Semantics.Procedural.CivilProcedurePart1.ForwardedService
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Procedural.CivilProcedurePart1.PeriodsServiceAndMediation

@[legal_model, legal_non_action] inductive Requirement where
  | armyPolitical | ownPrison | ownInstitution | immediateHandover | receiptDate
  deriving DecidableEq

@[legal_model] def armyRule : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_003", "2023-09-01"⟩ 92 "1"
    "受送达人是军人的，通过其所在部队团以上单位的政治机关转交。").literalModel
    "核对军人身份、所在部队、团级或以上及政治机关四项。"
    "限同一受送达人、同一文书和本次转交，不推定送达效力。"
    [.armyPolitical]

@[legal_model] def armyMapping : LegalModel.EnumerationMapping armyRule :=
  armyRule.mapSingleExplicit "受送达人是军人的，通过其所在部队团以上单位的政治机关转交"
    [.armyPolitical]

@[norm_projection] def armyProjection : LegalModel.EnumerationProjection armyRule :=
  armyMapping.statement .procedure "受送达人是军人的"
    (decode := armyMapping.decodeExact "通过其所在部队团以上单位的政治机关转交"
      "受送达人是军人的，通过其所在部队团以上单位的政治机关转交")
    (prerequisites := ["受送达人是军人"])

@[legal_model] def custodyRule : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_003", "2023-09-01"⟩ 93 "1"
    "受送达人被监禁的，通过其所在监所转交。").literalModel
    "核对被监禁事实和实际转交监所是否为本人所在监所。"
    "限同一受送达人、同一文书和本次转交，不推定送达效力。"
    [.ownPrison]

@[legal_model] def custodyMapping : LegalModel.EnumerationMapping custodyRule :=
  custodyRule.mapSingleExplicit "受送达人被监禁的，通过其所在监所转交"
    [.ownPrison]

@[norm_projection] def custodyProjection : LegalModel.EnumerationProjection custodyRule :=
  custodyMapping.statement .procedure "受送达人被监禁的"
    (decode := custodyMapping.decodeExact "通过其所在监所转交"
      "受送达人被监禁的，通过其所在监所转交")
    (prerequisites := ["受送达人被监禁"])

@[legal_model] def educationRule : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_003", "2023-09-01"⟩ 93 "2"
    "受送达人被采取强制性教育措施的，通过其所在强制性教育机构转交。").literalModel
    "核对强制性教育措施及实际转交机构是否为本人所在强制性教育机构。"
    "限同一受送达人、同一文书和本次转交，不推定送达效力。"
    [.ownInstitution]

@[legal_model] def educationMapping : LegalModel.EnumerationMapping educationRule :=
  educationRule.mapSingleExplicit "受送达人被采取强制性教育措施的，通过其所在强制性教育机构转交"
    [.ownInstitution]

@[norm_projection] def educationProjection : LegalModel.EnumerationProjection educationRule :=
  educationMapping.statement .procedure "受送达人被采取强制性教育措施的"
    (decode := educationMapping.decodeExact "通过其所在强制性教育机构转交"
      "受送达人被采取强制性教育措施的，通过其所在强制性教育机构转交")
    (prerequisites := ["受送达人被采取强制性教育措施"])

@[legal_model] def handoverRule : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_003", "2023-09-01"⟩ 94 "1"
    "代为转交的机关、单位收到诉讼文书后，必须立即交受送达人签收，以在送达回证上的签收日期，为送达日期。").literalModel
    "分别核对收文后立即交签义务与送达回证上的签收日期。"
    "限同一受送达人、同一文书和本次转交，不推定送达效力。"
    [.immediateHandover, .receiptDate]

@[legal_model] def handoverMapping : LegalModel.EnumerationMapping handoverRule :=
  handoverRule.mapSingleExplicit "代为转交的机关、单位收到诉讼文书后，必须立即交受送达人签收，以在送达回证上的签收日期，为送达日期"
    [.immediateHandover, .receiptDate]

@[norm_projection] def handoverProjection : LegalModel.EnumerationProjection handoverRule :=
  handoverMapping.statement .duty "代为转交的机关、单位"
    (decode := handoverMapping.decodeExact "收到诉讼文书后，必须立即交受送达人签收，以在送达回证上的签收日期，为送达日期"
      "代为转交的机关、单位收到诉讼文书后，必须立即交受送达人签收，以在送达回证上的签收日期，为送达日期")
    (proceduralTiming := some "立即")

@[legal_model, legal_non_action] inductive Grade where
  | belowRegiment | regiment | higher | unknown
  deriving DecidableEq

/-- 按实际渠道分别送核。组织隶属、级别与机关性质各自取证。 -/
@[legal_model, legal_non_action] inductive Channel where
  | military (soldier ownUnit political : FactStatus) (grade : Grade)
  | prison (imprisoned ownFacility : FactStatus)
  | compulsory (underMeasure ownInstitution : FactStatus)
  deriving DecidableEq

@[legal_model] def route : LegalModel (Channel → FactStatus) :=
  LegalModel.literal armyRule.reading.source
    "按本次转交路径核对身份与机关是否相符，团级本身计入。"
    "只评价所报路径，其他身份可另行核对。"
    (fun
      | .military s u p g => art92Model.expected ⟨s, u.and (p.and (match g with
          | .belowRegiment => .negated
          | .regiment | .higher => .established
          | .unknown => .undetermined))⟩
      | .prison i f =>
        (art93Model.expected ⟨i, f, .undetermined, .undetermined⟩).imprisonedForwardingValid
      | .compulsory m f =>
        (art93Model.expected ⟨.undetermined, .undetermined, m, f⟩).compulsoryEducationForwardingValid)
    (supporting := [
      ⟨custodyRule.reading.source, .relatedProvision, "监禁路径"⟩,
      ⟨educationRule.reading.source, .relatedProvision, "强制性教育路径"⟩])
    (externalFacts := ["受送达人身份、实际经办机关及其与本人关系、部队级别及机关性质。"])

theorem military_iff (s u p : FactStatus) (g : Grade) :
    (route.expected (.military s u p g) = .established ↔
      s = .established ∧ u = .established ∧ p = .established ∧
      (g = .regiment ∨ g = .higher)) ∧
    (route.expected (.military s u p g) = .negated ↔
      s = .negated ∨ u = .negated ∨ p = .negated ∨ g = .belowRegiment) ∧
    (route.expected (.military s u p g) = .undetermined ↔
      s ≠ .negated ∧ u ≠ .negated ∧ p ≠ .negated ∧ g ≠ .belowRegiment ∧
      (s = .undetermined ∨ u = .undetermined ∨ p = .undetermined ∨ g = .unknown)) := by
  cases s <;> cases u <;> cases p <;> cases g <;> decide

theorem institutions_iff (s f : FactStatus) (result : FactStatus) :
    (route.expected (.prison s f) = result ↔
      (result = .established ∧ s = .established ∧ f = .established) ∨
      (result = .negated ∧ (s = .negated ∨ f = .negated)) ∨
      (result = .undetermined ∧ s ≠ .negated ∧ f ≠ .negated ∧
        (s = .undetermined ∨ f = .undetermined))) ∧
    (route.expected (.compulsory s f) = result ↔
      (result = .established ∧ s = .established ∧ f = .established) ∨
      (result = .negated ∧ (s = .negated ∨ f = .negated)) ∨
      (result = .undetermined ∧ s ≠ .negated ∧ f ≠ .negated ∧
        (s = .undetermined ∨ f = .undetermined))) := by
  cases s <;> cases f <;> cases result <;> decide

/-- 同一历法基点的日序。收文已证而日期不明与收文本身不明分开。 -/
@[legal_model, legal_non_action] inductive Intake where
  | received (day : Option Nat)
  | notReceived | unknown
  deriving DecidableEq

/-- 仅受送达人在送达回证上的签收。 -/
@[legal_model, legal_non_action] inductive Receipt where
  | signed (day : Option Nat)
  | unsigned | unknown
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Finding where
  | otherRoute | pending | noIntake | unsigned | undated | inconsistent
  | dated (day : Nat)
  deriving DecidableEq

/- 原文列出转交路径与签收日规则。以下以各项事实均已证的输入绑定路径，
   第94条以签收日为日序原点，收文日留空。任意日序的结论见 dated_iff。 -/
@[legal_model] def militaryCases : LegalModel (List Channel) :=
  LegalModel.literal armyRule.reading.source
    "团级及高于团级的单位均符合级别条件。" "仅列本人所在部队政治机关转交的正例。"
    [.military .established .established .established .regiment,
     .military .established .established .established .higher]

@[legal_model] def militaryCasesMapping : LegalModel.EnumerationMapping militaryCases :=
  militaryCases.mapSingle "受送达人是军人的，通过其所在部队团以上单位的政治机关转交"

@[legal_model] def prisonCases : LegalModel (List Channel) :=
  LegalModel.literal custodyRule.reading.source
    "被监禁者由所在监所转交。" "仅列身份和所在监所均已核实的正例。"
    [.prison .established .established]

@[legal_model] def prisonCasesMapping : LegalModel.EnumerationMapping prisonCases :=
  prisonCases.mapSingle "受送达人被监禁的，通过其所在监所转交"

@[legal_model] def educationCases : LegalModel (List Channel) :=
  LegalModel.literal educationRule.reading.source
    "被采取强制性教育措施者由所在强制性教育机构转交。" "仅列措施与所在机构均已核实的正例。"
    [.compulsory .established .established]

@[legal_model] def educationCasesMapping : LegalModel.EnumerationMapping educationCases :=
  educationCases.mapSingle "受送达人被采取强制性教育措施的，通过其所在强制性教育机构转交"

@[legal_model] def signatureCases : LegalModel (List (Intake × Receipt × Finding)) :=
  LegalModel.literal handoverRule.reading.source
    "收文已证时从回证读取签收日。" "以签收日为第零日，仅作相对日序示例。"
    [(.received none, .signed (some 0), .dated 0)]

@[legal_model] def signatureCasesMapping : LegalModel.EnumerationMapping signatureCases :=
  signatureCases.mapSingle "代为转交的机关、单位收到诉讼文书后，必须立即交受送达人签收，以在送达回证上的签收日期，为送达日期"

attribute [legal_auxiliary "团以上范围的下界外负控"] Grade.belowRegiment
attribute [legal_auxiliary "单位级别证据不足"] Grade.unknown
attribute [legal_auxiliary "收文触发事实已排除"] Intake.notReceived
attribute [legal_auxiliary "收文事实仍待查"] Intake.unknown
attribute [legal_auxiliary "回证签收已排除"] Receipt.unsigned
attribute [legal_auxiliary "签收事实仍待查"] Receipt.unknown
attribute [legal_auxiliary "所报路径与身份或机关不符的核验提示"] Finding.otherRoute
attribute [legal_auxiliary "路径、收文或签收待查的核验提示"] Finding.pending
attribute [legal_auxiliary "未收文且无相反签收证据的核验提示"] Finding.noIntake
attribute [legal_auxiliary "已收文但未签回证的核验提示"] Finding.unsigned
attribute [legal_auxiliary "回证已签而日期不明的核验提示"] Finding.undated
attribute [legal_auxiliary "收文与签收证据冲突的核验提示"] Finding.inconsistent

/-- 以实际代转机关为对象。尚未收文时没有已触发的交签义务可核验。 -/
@[legal_model] def duty : LegalModel (Intake → FactStatus → Option FactStatus) :=
  LegalModel.literal handoverRule.reading.source
    "收文后核对是否立即交本人签收。收文待查时保留未定。"
    "只查代转机关行为，签收结果另核。"
    (fun i immediate => match i with
      | .received _ => some immediate
      | .unknown => some .undetermined
      | .notReceived => none)
    (externalFacts := ["收文事实及是否立即交受送达人签收。"])

@[legal_model] def serviceDay : LegalModel (Channel → Intake → Receipt → Finding) :=
  LegalModel.literal handoverRule.reading.source
    "在已核对的转交路径上提取回证签收日。签收早于已知收文日则提示复核。"
    "限本次转交证据。路径或收文未证时暂不输出日期，迟交的效力另核。"
    (fun c i r => match route.expected c with
      | .negated => .otherRoute
      | .undetermined => .pending
      | .established => match i, r with
        | .unknown, _ => .pending
        | .notReceived, .signed _ => .inconsistent
        | .notReceived, _ => .noIntake
        | .received _, .unknown => .pending
        | .received _, .unsigned => .unsigned
        | .received _, .signed none => .undated
        | .received none, .signed (some d) => .dated d
        | .received (some a), .signed (some d) =>
          if a ≤ d then .dated d else .inconsistent)
    (supporting := [
      ⟨armyRule.reading.source, .relatedProvision, "军人路径"⟩,
      ⟨custodyRule.reading.source, .relatedProvision, "监禁路径"⟩,
      ⟨educationRule.reading.source, .relatedProvision, "强制性教育路径"⟩])
    (externalFacts := ["实际转交路径、代转机关收文证据、受送达人在送达回证上的签收及日期。"])

/-- 逐一复验原文绑定的正例，涵盖收文日不详时的日期提取。 -/
theorem mapped_cases :
    ∀ c ∈ militaryCases.expected ++ prisonCases.expected ++ educationCases.expected,
      route.expected c = .established ∧
      ∀ t ∈ signatureCases.expected, serviceDay.expected c t.1 t.2.1 = t.2.2 := by
  simp only [militaryCases, prisonCases, educationCases, signatureCases, LegalModel.literal,
    List.cons_append, List.nil_append, List.forall_mem_cons]
  decide

theorem duty_iff (i : Intake) (immediate : FactStatus) :
    (duty.expected i immediate = none ↔ i = .notReceived) ∧
    (duty.expected i immediate = some .established ↔
      (∃ a, i = .received a) ∧ immediate = .established) ∧
    (duty.expected i immediate = some .negated ↔
      (∃ a, i = .received a) ∧ immediate = .negated) ∧
    (duty.expected i immediate = some .undetermined ↔
      i = .unknown ∨ ((∃ a, i = .received a) ∧ immediate = .undetermined)) := by
  cases i <;> simp [duty, LegalModel.literal]

theorem dated_iff (c : Channel) (i : Intake) (r : Receipt) (d : Nat) :
    serviceDay.expected c i r = .dated d ↔
      route.expected c = .established ∧ r = .signed (some d) ∧
      (i = .received none ∨ ∃ a, i = .received (some a) ∧ a ≤ d) := by
  simp only [serviceDay, LegalModel.literal]
  cases h : route.expected c <;> simp
  cases i with
  | unknown => simp
  | notReceived => cases r <;> simp
  | received a =>
    cases r with
    | unknown | unsigned => cases a <;> simp
    | signed b =>
      cases a <;> cases b <;> simp
      split <;> simp_all <;> omega

/-- 取到日期只说明收文和签收均已证。此时旧模型的合取结果仍取决于立即交签。 -/
theorem dated_duty_agreement (c : Channel) (i : Intake) (r : Receipt) (d : Nat)
    (immediate : FactStatus) (h : serviceDay.expected c i r = .dated d) :
    duty.expected i immediate =
      some (art94Model.expected ⟨.established, immediate, .established⟩) := by
  rcases ((dated_iff ..).mp h).2.2 with hi | ⟨_, hi, _⟩ <;>
    subst i <;> cases immediate <;> rfl

theorem conflict_iff (c : Channel) (i : Intake) (r : Receipt) :
    serviceDay.expected c i r = .inconsistent ↔
      route.expected c = .established ∧
      ((i = .notReceived ∧ ∃ t, r = .signed t) ∨
        ∃ a d, i = .received (some a) ∧ r = .signed (some d) ∧ d < a) := by
  simp only [serviceDay, LegalModel.literal]
  cases h : route.expected c <;> simp
  cases i with
  | unknown => simp
  | notReceived => cases r <;> simp
  | received a =>
    cases r with
    | unknown | unsigned => cases a <;> simp
    | signed b =>
      cases a <;> cases b <;> simp

theorem evidence_gaps (c : Channel) (i : Intake) (r : Receipt) :
    (serviceDay.expected c i r = .otherRoute ↔ route.expected c = .negated) ∧
    (serviceDay.expected c i r = .pending ↔ route.expected c = .undetermined ∨
      (route.expected c = .established ∧
        (i = .unknown ∨ ((∃ a, i = .received a) ∧ r = .unknown)))) ∧
    (serviceDay.expected c i r = .unsigned ↔ route.expected c = .established ∧
      (∃ a, i = .received a) ∧ r = .unsigned) ∧
    (serviceDay.expected c i r = .undated ↔ route.expected c = .established ∧
      (∃ a, i = .received a) ∧ r = .signed none) ∧
    (serviceDay.expected c i r = .noIntake ↔ route.expected c = .established ∧
      i = .notReceived ∧ (r = .unsigned ∨ r = .unknown)) := by
  simp only [serviceDay, LegalModel.literal]
  cases h : route.expected c <;> simp
  cases i with
  | unknown => simp
  | notReceived => cases r <;> simp
  | received a =>
    cases r with
    | unknown | unsigned => cases a <;> simp
    | signed b =>
      cases a <;> cases b <;> simp
      split <;> simp

theorem later_signature (c : Channel) (a d : Nat)
    (hc : route.expected c = .established) (hlt : a < d) :
    duty.expected (.received (some a)) .negated = some .negated ∧
    serviceDay.expected c (.received (some a)) (.signed (some d)) = .dated d ∧
    serviceDay.expected c (.received (some a)) (.signed (some d)) ≠ .dated a := by
  refine ⟨rfl, (dated_iff ..).2 ⟨hc, rfl, .inr ⟨a, rfl, Nat.le_of_lt hlt⟩⟩, ?_⟩
  intro h
  have he := ((dated_iff ..).1 h).2.1
  simp [Nat.ne_of_gt hlt] at he

theorem regiment_boundary :
    serviceDay.expected (.military .established .established .established .regiment)
      (.received (some 8)) (.signed (some 8)) = .dated 8 ∧
    serviceDay.expected (.military .established .established .established .belowRegiment)
      (.received (some 8)) (.signed (some 8)) = .otherRoute ∧
    serviceDay.expected (.military .established .established .established .unknown)
      (.received (some 8)) (.signed (some 8)) = .pending ∧
    serviceDay.expected (.military .established .established .negated .higher)
      (.received (some 8)) (.signed (some 8)) = .otherRoute := by decide

theorem facility_evidence :
    serviceDay.expected (.prison .established .established)
      (.received (some 8)) (.signed (some 10)) = .dated 10 ∧
    serviceDay.expected (.prison .established .negated)
      (.received (some 8)) (.signed (some 10)) = .otherRoute ∧
    serviceDay.expected (.compulsory .undetermined .established)
      (.received (some 8)) (.signed (some 10)) = .pending ∧
    serviceDay.expected (.compulsory .established .established)
      (.received none) (.signed (some 10)) = .dated 10 := by decide

theorem receipt_controls :
    let c := Channel.prison .established .established
    let i := Intake.received (some 8)
    duty.expected i .undetermined = some .undetermined ∧
    serviceDay.expected c i (.signed (some 7)) = .inconsistent ∧
    serviceDay.expected c i (.signed (some 8)) = .dated 8 ∧
    serviceDay.expected c i (.signed none) = .undated ∧
    serviceDay.expected c i .unsigned = .unsigned ∧
    serviceDay.expected c i .unknown = .pending ∧
    serviceDay.expected c .unknown (.signed (some 8)) = .pending ∧
    serviceDay.expected c .notReceived (.signed (some 8)) = .inconsistent := by decide

end CnLaw.Semantics.Procedural.CivilProcedurePart1.ForwardedService
