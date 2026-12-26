import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 海警追捕中的通缉、协助和技术侦查
《中华人民共和国海警法》第39、40条，2021-01-22 通过，2021-02-01 施行。
https://wb.flk.npc.gov.cn/flfg/PDF/93b84b8fd97340bf86392e9d320131c3.pdf#page=5

各款只查本款依据。主体、案件适用性及材料一致性未确认则保留待核。
同一人同一时点的被通缉状态与海警实际发布行为分开取证。
-/

namespace CnLaw.Semantics.Administrative.CoastGuard.Pursuit
open CnLaw CnLaw.Organization

/-- 四款原文的索引，按核查事项命名。 -/
@[legal_model, legal_non_action] inductive Paragraph where
  | investigation | capture | warrant | assistance
  deriving DecidableEq, Repr

@[legal_model] def investigationText : LegalModel (List Paragraph) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_073", "2021-01-22"⟩ (.ordinary 39) "1"
    "海警机构在立案后，对于危害国家安全犯罪、恐怖活动犯罪、黑社会性质的组织犯罪、重大毒品犯罪或者其他严重危害社会的犯罪案件，依照《中华人民共和国刑事诉讼法》和有关规定，经过严格的批准手续，可以采取技术侦查措施，按照规定交由有关机关执行。").literalModel
    "立案后特定案件的技术侦查和交由有关机关执行。" "第39条第1款。" [.investigation]

@[legal_model] def investigationMap : LegalModel.EnumerationMapping investigationText :=
  investigationText.mapSingle "海警机构在立案后，对于危害国家安全犯罪、恐怖活动犯罪、黑社会性质的组织犯罪、重大毒品犯罪或者其他严重危害社会的犯罪案件，依照《中华人民共和国刑事诉讼法》和有关规定，经过严格的批准手续，可以采取技术侦查措施，按照规定交由有关机关执行。"

@[norm_projection] def investigationProjection : LegalModel.EnumerationProjection investigationText :=
  investigationMap.statement .permission "海警机构"
    (decode := investigationMap.decodeExact "可以采取技术侦查措施，按照规定交由有关机关执行"
      "海警机构在立案后，对于危害国家安全犯罪、恐怖活动犯罪、黑社会性质的组织犯罪、重大毒品犯罪或者其他严重危害社会的犯罪案件，依照《中华人民共和国刑事诉讼法》和有关规定，经过严格的批准手续，可以采取技术侦查措施，按照规定交由有关机关执行。")
    (prerequisites := ["在立案后", "对于危害国家安全犯罪、恐怖活动犯罪、黑社会性质的组织犯罪、重大毒品犯罪或者其他严重危害社会的犯罪案件", "经过严格的批准手续"])
    (territorialScope := some "技术侦查措施")

@[legal_model] def captureText : LegalModel (List Paragraph) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_073", "2021-01-22"⟩ (.ordinary 39) "2"
    "追捕被通缉或者批准、决定逮捕的在逃的犯罪嫌疑人、被告人，经过批准，可以采取追捕所必需的技术侦查措施。").literalModel
    "追捕中经批准采取必需的技术侦查措施。" "第39条第2款。" [.capture]

@[legal_model] def captureMap : LegalModel.EnumerationMapping captureText :=
  captureText.mapSingle "追捕被通缉或者批准、决定逮捕的在逃的犯罪嫌疑人、被告人，经过批准，可以采取追捕所必需的技术侦查措施。"

@[norm_projection] def captureProjection : LegalModel.EnumerationProjection captureText :=
  captureMap.statement .permission "海警机构"
    (decode := captureMap.decodeExact "可以采取追捕所必需的技术侦查措施"
      "追捕被通缉或者批准、决定逮捕的在逃的犯罪嫌疑人、被告人，经过批准，可以采取追捕所必需的技术侦查措施。")
    (prerequisites := ["追捕被通缉或者批准、决定逮捕的在逃的犯罪嫌疑人、被告人", "经过批准"])
    (territorialScope := some "追捕技术侦查措施")

@[legal_model] def warrantText : LegalModel (List Paragraph) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_073", "2021-01-22"⟩ (.ordinary 40) "1"
    "应当逮捕的犯罪嫌疑人在逃，海警机构可以按照规定发布通缉令，采取有效措施，追捕归案。").literalModel
    "按规定发布通缉令，采取有效措施追捕归案。" "第40条第1款。" [.warrant]

@[legal_model] def warrantMap : LegalModel.EnumerationMapping warrantText :=
  warrantText.mapSingle "应当逮捕的犯罪嫌疑人在逃，海警机构可以按照规定发布通缉令，采取有效措施，追捕归案。"

@[norm_projection] def warrantProjection : LegalModel.EnumerationProjection warrantText :=
  warrantMap.statement .permission "海警机构"
    (decode := warrantMap.decodeExact "可以按照规定发布通缉令，采取有效措施，追捕归案"
      "应当逮捕的犯罪嫌疑人在逃，海警机构可以按照规定发布通缉令，采取有效措施，追捕归案。")
    (prerequisites := ["应当逮捕的犯罪嫌疑人在逃"])
    (territorialScope := some "通缉")

@[legal_model] def assistanceText : LegalModel (List Paragraph) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_073", "2021-01-22"⟩ (.ordinary 40) "2"
    "海警机构对犯罪嫌疑人发布通缉令的，可以商请公安机关协助追捕。").literalModel
    "海警已发布通缉令后商请公安协助。" "第40条第2款。" [.assistance]

@[legal_model] def assistanceMap : LegalModel.EnumerationMapping assistanceText :=
  assistanceText.mapSingle "海警机构对犯罪嫌疑人发布通缉令的，可以商请公安机关协助追捕。"

@[norm_projection] def assistanceProjection : LegalModel.EnumerationProjection assistanceText :=
  assistanceMap.statement .permission "海警机构"
    (decode := assistanceMap.decodeExact "可以商请公安机关协助追捕"
      "海警机构对犯罪嫌疑人发布通缉令的，可以商请公安机关协助追捕。")
    (prerequisites := ["对犯罪嫌疑人发布通缉令"])
    (territorialScope := some "协助追捕")

@[legal_auxiliary "适用性或材料一致性未经确认时暂停个案判断"]
private def check (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_model, legal_non_action] inductive CaseKind where
  | security | terror | gangland | majorDrug | otherSerious
  deriving DecidableEq, Repr

@[legal_model] def kinds : LegalModel (List CaseKind) :=
  investigationText.reading.source.literalModel "五类案件择一。" "各类可重合。"
    [.security, .terror, .gangland, .majorDrug, .otherSerious]

@[legal_model] def kindTerms : LegalModel.EnumerationMapping kinds where
  entries := [("危害国家安全犯罪", [.security]), ("恐怖活动犯罪", [.terror]),
    ("黑社会性质的组织犯罪", [.gangland]), ("重大毒品犯罪", [.majorDrug]),
    ("其他严重危害社会的犯罪案件", [.otherSerious])]

/-- “其他”限于其他严重危害社会的犯罪，重大毒品犯罪的重大性须经核定。 -/
@[legal_model] structure Investigation where
  filed : FactStatus
  nationalSecurity : FactStatus
  terrorism : FactStatus
  organizedCrimeOfGanglandNature : FactStatus
  majorDrugCrime : FactStatus
  otherSeriouslyHarmfulCrime : FactStatus
  criminalProcedureAndRelatedRules : FactStatus
  strictApproval : FactStatus
  referredAsPrescribed : FactStatus

/-- 分开判断采取措施的依据与包括交由有关机关执行在内的整个方案。 -/
@[legal_model] structure Review where
  permission : FactStatus
  includingReferral : FactStatus

@[legal_model] def investigation : LegalModel (FactStatus → Investigation → Review) :=
  investigationText.reading.source.literalModel
    "五类事由可并存。具备依据与执行交接分别核查。" "仅限立案后案件技术侦查。"
    (fun scope i =>
      let category := FactStatus.any (kinds.expected.map (fun k => match k with
        | .security => i.nationalSecurity
        | .terror => i.terrorism
        | .gangland => i.organizedCrimeOfGanglandNature
        | .majorDrug => i.majorDrugCrime
        | .otherSerious => i.otherSeriouslyHarmfulCrime))
      let grounds := FactStatus.all [i.filed, category, i.criminalProcedureAndRelatedRules,
        i.strictApproval]
      ⟨check scope grounds, check scope (grounds.and i.referredAsPrescribed)⟩)

/-- either 表示已证实属于二者之一，unknown 表示连这一点亦待核。 -/
@[legal_model, legal_non_action] inductive Role where
  | suspect | defendant | either | outside | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已知属于两类之一但无法再细分的证据状态"] Role.either
attribute [legal_auxiliary "排除两类身份的范围外状态"] Role.outside
attribute [legal_auxiliary "对象身份待核的证据状态"] Role.unknown

@[legal_model] def roles : LegalModel (List Role) :=
  captureText.reading.source.literalModel "两类对象均可。" "第39条第2款。"
    [.suspect, .defendant]

@[legal_model] def roleTerms : LegalModel.EnumerationMapping roles where
  entries := [("犯罪嫌疑人", [.suspect]), ("被告人", [.defendant])]

@[legal_model] def suspect : LegalModel (Role → FactStatus) :=
  warrantText.reading.source.literalModel "仅列犯罪嫌疑人。" "第40条对象身份。"
    (fun r => match r with
      | .suspect => .established
      | .defendant | .outside => .negated
      | .either | .unknown => .undetermined)

@[legal_model] def target : LegalModel (Role → FactStatus) :=
  captureText.reading.source.literalModel "犯罪嫌疑人或被告人均在列。" "仅查追捕对象身份。"
    (fun r => match r with
      | .suspect | .defendant | .either => .established
      | .outside => .negated
      | .unknown => .undetermined)

/-- 应当逮捕、逮捕批准或决定、技侦批准各有独立证据。 -/
@[legal_model] structure File where
  role : Role
  atLarge : FactStatus
  arrestRequired : FactStatus
  issuedByCoastGuard : FactStatus
  wanted : FactStatus
  arrestApproved : FactStatus
  arrestDecided : FactStatus
  pursuing : FactStatus
  technicalApproval : FactStatus
  indispensable : FactStatus

@[legal_model] def capture : LegalModel (FactStatus → File → FactStatus) :=
  captureText.reading.source.literalModel
    "在逃对象具备三项身份依据之一，追捕中经批准方可采取必需的技术侦查措施。"
    "仅查第2款，追捕目的和所选具体措施的必要性分别取证。"
    (fun scope f => check scope (FactStatus.all [target.expected f.role, f.atLarge, f.pursuing,
      FactStatus.any [f.wanted, f.arrestApproved, f.arrestDecided],
      f.technicalApproval, f.indispensable]))

@[legal_model] def warrant : LegalModel (FactStatus → File → FactStatus) :=
  warrantText.reading.source.literalModel
    "应当逮捕的在逃犯罪嫌疑人可成为通缉追捕对象。"
    "仅查对象，发布方式与措施另由 warrantPlan 核查。"
    (fun scope f => check scope (FactStatus.all [suspect.expected f.role, f.atLarge, f.arrestRequired]))

@[legal_model] def warrantPlan :
    LegalModel (FactStatus → File → FactStatus → FactStatus → FactStatus) :=
  warrantText.reading.source.literalModel
    "对象、按规定发布、采取有效措施追捕归案分别核查。"
    "末两参审核拟议方案，不要求已经归案，也不推定已经发布。"
    (fun scope f prescribed effective =>
      check scope ((warrant.expected scope f).and (prescribed.and effective)))

@[legal_model] def assistance : LegalModel (FactStatus → File → FactStatus) :=
  assistanceText.reading.source.literalModel
    "核查海警实际对犯罪嫌疑人发布通缉令的事实。"
    "只查商请权，不推定公安机关必须协助。"
    (fun scope f => check scope ((suspect.expected f.role).and f.issuedByCoastGuard))

@[legal_auxiliary "把适用性检查还原为两个证据条件"]
private theorem checked_iff (s r : FactStatus) :
    (check s r = .established ↔ s = .established ∧ r = .established) ∧
    (check s r = .negated ↔ s = .established ∧ r = .negated) := by
  cases s <;> cases r <;> decide

open FactStatus

theorem investigation_iff (s : FactStatus) (i : Investigation) :
    ((investigation.expected s i).permission = .established ↔
      s = .established ∧ i.filed = .established ∧
      (i.nationalSecurity = .established ∨ i.terrorism = .established ∨
       i.organizedCrimeOfGanglandNature = .established ∨ i.majorDrugCrime = .established ∨
       i.otherSeriouslyHarmfulCrime = .established) ∧
      i.criminalProcedureAndRelatedRules = .established ∧ i.strictApproval = .established) ∧
    ((investigation.expected s i).permission = .negated ↔
      s = .established ∧ (i.filed = .negated ∨
      (i.nationalSecurity = .negated ∧ i.terrorism = .negated ∧
       i.organizedCrimeOfGanglandNature = .negated ∧ i.majorDrugCrime = .negated ∧
       i.otherSeriouslyHarmfulCrime = .negated) ∨
      i.criminalProcedureAndRelatedRules = .negated ∨ i.strictApproval = .negated)) := by
  simp [investigation, kinds, LawSource.SourceText.literalModel, LegalModel.literal, checked_iff,
    FactStatus.all, FactStatus.any, and_eq_established_iff, and_eq_negated_iff,
    or_eq_established_iff, or_eq_negated_iff]

theorem referral_review (i : Investigation) :
    (investigation.expected .established i).includingReferral =
      (investigation.expected .established i).permission.and i.referredAsPrescribed := by
  rfl

/-- 适用范围未确认时，即使交接条件已被否定，含交接的方案仍待核。 -/
theorem referral_pending_scope (s : FactStatus) (i : Investigation) (h : s ≠ .established) :
    (investigation.expected s i).includingReferral = .undetermined := by
  cases s <;> first | contradiction | rfl

theorem capture_iff (s : FactStatus) (f : File) :
    (capture.expected s f = .established ↔ s = .established ∧
      target.expected f.role = .established ∧ f.atLarge = .established ∧
      f.pursuing = .established ∧ (f.wanted = .established ∨
      f.arrestApproved = .established ∨ f.arrestDecided = .established) ∧
      f.technicalApproval = .established ∧ f.indispensable = .established) ∧
    (capture.expected s f = .negated ↔ s = .established ∧
      (target.expected f.role = .negated ∨ f.atLarge = .negated ∨
      f.pursuing = .negated ∨ (f.wanted = .negated ∧
      f.arrestApproved = .negated ∧ f.arrestDecided = .negated) ∨
      f.technicalApproval = .negated ∨ f.indispensable = .negated)) := by
  simp [capture, LawSource.SourceText.literalModel, LegalModel.literal, checked_iff,
    FactStatus.all, FactStatus.any, and_eq_established_iff, and_eq_negated_iff,
    or_eq_established_iff, or_eq_negated_iff]

theorem warrant_iff (s : FactStatus) (f : File) :
    (warrant.expected s f = .established ↔ s = .established ∧
      suspect.expected f.role = .established ∧ f.atLarge = .established ∧
      f.arrestRequired = .established) ∧
    (warrant.expected s f = .negated ↔ s = .established ∧
      (suspect.expected f.role = .negated ∨ f.atLarge = .negated ∨
       f.arrestRequired = .negated)) := by
  simp [warrant, LawSource.SourceText.literalModel, LegalModel.literal, checked_iff,
    FactStatus.all, and_eq_established_iff, and_eq_negated_iff]

theorem assistance_iff (s : FactStatus) (f : File) :
    (assistance.expected s f = .established ↔ s = .established ∧
      suspect.expected f.role = .established ∧ f.issuedByCoastGuard = .established) ∧
    (assistance.expected s f = .negated ↔ s = .established ∧
      (suspect.expected f.role = .negated ∨ f.issuedByCoastGuard = .negated)) := by
  simp [assistance, LawSource.SourceText.literalModel, LegalModel.literal, checked_iff,
    and_eq_established_iff, and_eq_negated_iff]

theorem plan_iff (s : FactStatus) (f : File) (p e : FactStatus) :
    (warrantPlan.expected s f p e = .established ↔
      warrant.expected s f = .established ∧ p = .established ∧ e = .established) ∧
    (warrantPlan.expected s f p e = .negated ↔ s = .established ∧
      (warrant.expected s f = .negated ∨ p = .negated ∨ e = .negated)) := by
  cases s <;> simp [warrantPlan, warrant, LawSource.SourceText.literalModel,
    LegalModel.literal, check, and_eq_established_iff, and_eq_negated_iff]

theorem role_boundary (r : Role) :
    (target.expected r = .established ↔ r = .suspect ∨ r = .defendant ∨ r = .either) ∧
    (target.expected r = .negated ↔ r = .outside) ∧
    (suspect.expected r = .established ↔ r = .suspect) ∧
    (suspect.expected r = .negated ↔ r = .defendant ∨ r = .outside) := by
  cases r <;> decide

/-- 即使通缉方案符合条件，实际发布与否仍单独决定商请权。 -/
theorem issuance_controls (f : File) (issued : FactStatus) :
    let g := { f with
      role := .suspect, atLarge := .established,
      arrestRequired := .established, issuedByCoastGuard := issued }
    warrantPlan.expected .established g .established .established = .established ∧
    assistance.expected .established g = issued := by
  cases issued <;> exact ⟨rfl, rfl⟩

/-- 逮捕决定足以解决三选一，不代替技侦批准。对在逃被告人，第40条的对象限制仍在。 -/
theorem decision_path (wanted approved tech : FactStatus) :
    let f : File := ⟨.defendant, .established, .established, .negated, wanted,
      approved, .established, .established, tech, .established⟩
    capture.expected .established f = tech ∧
    warrant.expected .established f = .negated := by
  cases wanted <;> cases approved <;> cases tech <;> decide

/-- 若唯一可能的依据是被通缉，必要性已排除时无需等待通缉核实。 -/
theorem pending_warrant (need : FactStatus) :
    let f : File := ⟨.either, .established, .undetermined, .undetermined, .undetermined,
      .negated, .negated, .established, .established, need⟩
    capture.expected .established f =
      if need = .negated then .negated else .undetermined := by
  cases need <;> decide

/-- 对是否按规定交由有关机关执行尚无结论时，独立保留已确认的采取依据。 -/
theorem referral_distinct (lawful strict referral : FactStatus) :
    let i : Investigation := ⟨.established, .undetermined, .negated, .negated,
      .negated, .established, lawful, strict, referral⟩
    (investigation.expected .established i).permission = lawful.and strict ∧
    (investigation.expected .established i).includingReferral =
      (lawful.and strict).and referral := by
  cases lawful <;> cases strict <;> cases referral <;> decide

-- 同一重大毒品案件未按规定交接。范围确认后，采取依据成立，含交接的方案不成立。
example :
    let i : Investigation := ⟨.established, .negated, .negated, .negated,
      .established, .negated, .established, .established, .negated⟩
    (investigation.expected .undetermined i).includingReferral = .undetermined ∧
    (investigation.expected .established i).permission = .established ∧
    (investigation.expected .established i).includingReferral = .negated := by decide

-- 仅应当逮捕，尚未被通缉也无批准、决定逮捕。
example :
    let f : File := ⟨.suspect, .established, .established, .negated, .negated,
      .negated, .negated, .established, .established, .established⟩
    warrant.expected .established f = .established ∧
    assistance.expected .established f = .negated ∧
    capture.expected .established f = .negated := by decide

-- 已被其他机关通缉，海警未发布，追捕技侦已批准且必需。
example :
    let f : File := ⟨.suspect, .established, .established, .negated, .established,
      .undetermined, .negated, .established, .established, .established⟩
    capture.expected .established f = .established ∧
    assistance.expected .established f = .negated ∧
    capture.expected .undetermined f = .undetermined := by decide

end CnLaw.Semantics.Administrative.CoastGuard.Pursuit
