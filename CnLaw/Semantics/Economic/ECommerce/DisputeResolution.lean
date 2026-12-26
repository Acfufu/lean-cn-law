import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 电子商务争议中的协助、资料与查明事实
《中华人民共和国电子商务法》2018-08-31 通过，2019-01-01 施行，第61、62条。
https://www.samr.gov.cn/wljys/gzzd/art/2023/art_3e75434c954b4cb9bd14867dacff26d1.html

以本法适用范围内同一争议和受核电子商务经营者为单位。逐件核对资料事件，
一个事件固定同一行为、资料和查明事实的机构。未知事件保留待核候选。
-/

namespace CnLaw.Semantics.Economic.ECommerce.DisputeEvidence
open CnLaw CnLaw.Organization

@[legal_source] def art61 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_052", "2018-08-31", ArticleId.ordinary 61, "1"⟩
  quotation := "消费者在电子商务平台购买商品或者接受服务，与平台内经营者发生争议时，电子商务平台经营者应当积极协助消费者维护合法权益。"

@[legal_source] def art62 : LawSource.SourceText :=
  art61.atPosition (.ordinary 62) "1"
    "在电子商务争议处理中，电子商务经营者应当提供原始合同和交易记录。因电子商务经营者丢失、伪造、篡改、销毁、隐匿或者拒绝提供前述资料，致使人民法院、仲裁机构或者有关机关无法查明事实的，电子商务经营者应当承担相应的法律责任。"

@[legal_model] structure Dispute where
  isPlatformOperator : FactStatus
  consumer : FactStatus
  goodsOnPlatform : FactStatus
  serviceOnPlatform : FactStatus
  disputeWithMerchant : FactStatus
  inResolution : FactStatus

@[legal_model] def assistance : LegalModel (Dispute → FactStatus) :=
  ⟨{ source := art61
     methods := [.literal]
     conclusion := "消费者通过该平台购买商品或接受服务，与平台内经营者发生争议，平台经营者应积极协助消费者维护合法权益。"
     scopeNote := "协助义务自争议发生即核对，不以进入诉讼或已提供资料为限。"
     externalFacts := ["主体身份、平台交易内容及与平台内经营者的争议"] },
   fun d => d.isPlatformOperator.and (d.consumer.and
     ((d.goodsOnPlatform.or d.serviceOnPlatform).and d.disputeWithMerchant))⟩

@[legal_model] def production : LegalModel (Dispute → FactStatus) :=
  ⟨{ source := art62
     methods := [.literal]
     conclusion := "电子商务争议处理中，电子商务经营者负有提供原始合同和交易记录的义务。"
     scopeNote := "本条不以平台身份、消费者身份或特定争议处理方式为限。"
     externalFacts := ["是否正在处理电子商务争议"] },
   fun d => d.inResolution⟩

@[legal_model, legal_non_action] inductive Material where
  | originalContract | transactionRecord
  deriving DecidableEq, Repr

@[legal_model] def materials : LegalModel (List Material) :=
  production.withExpected [.originalContract, .transactionRecord] "应提供两类资料。"

@[legal_model] def materialMap : LegalModel.EnumerationMapping materials where
  entries := [("在电子商务争议处理中，电子商务经营者应当提供原始合同", [.originalContract]),
    ("和交易记录", [.transactionRecord])]

@[legal_model] def incompleteProduction :
    LegalModel (Dispute → (Material → FactStatus) → FactStatus) :=
  production.withExpected (fun (d : Dispute) (supplied : Material → FactStatus) => (production.expected d).and
    ((supplied .originalContract).and (supplied .transactionRecord)).not)
    "应当提供时，任一类资料缺失即未完整提供。"
    "在评价履行的时点核对，单凭缺件不能认定第二句责任。"

/-- 事件中资料受到何种妨碍。 -/
@[legal_model, legal_non_action] inductive Ground where
  | loss | forgery | alteration | destruction | concealment | refusal
  deriving DecidableEq, Repr

@[legal_model] def grounds : LegalModel (List Ground) :=
  production.withExpected [.loss, .forgery, .alteration, .destruction, .concealment, .refusal]
    "第二句列明六种事由，任一均需另核因果关系。"

@[legal_model] def groundMap : LegalModel.EnumerationMapping grounds where
  entries := [("丢失", [.loss]), ("伪造", [.forgery]), ("篡改", [.alteration]),
    ("销毁", [.destruction]), ("隐匿", [.concealment]), ("拒绝提供", [.refusal])]

@[legal_model, legal_non_action] inductive Forum where
  | court | arbitration | relevantAuthority
  deriving DecidableEq, Repr

@[legal_model] def forums : LegalModel (List Forum) :=
  production.withExpected [.court, .arbitration, .relevantAuthority]
    "无法查明事实的主体包括人民法院、仲裁机构或者有关机关。"

@[legal_model] def forumMap : LegalModel.EnumerationMapping forums where
  entries := [("人民法院", [.court]), ("仲裁机构", [.arbitration]), ("有关机关", [.relevantAuthority])]

/-- 第62条仅指定机构类别，具体管辖及其他机构资格另核。 -/
@[legal_model, legal_organization_use] def forumRefs : OrganizationReferences forumMap :=
  ⟨fun
    | .court => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtType)
    | .arbitration | .relevantAuthority => none⟩

/-- 对同一具体事件的分类证据。全否表示不属法定范围。 -/
@[legal_model] structure Incident where
  material : Material → FactStatus
  operatorConduct : Ground → FactStatus
  forum : Forum → FactStatus
  unableToFindFacts : FactStatus
  causedByConduct : FactStatus

@[legal_model] def obstruction (e : Incident) : FactStatus :=
  (FactStatus.any (materials.expected.map e.material)).and
    ((FactStatus.any (grounds.expected.map e.operatorConduct)).and
      ((FactStatus.any (forums.expected.map e.forum)).and (e.unableToFindFacts.and e.causedByConduct)))

@[legal_model] def liability : LegalModel (Dispute → List Incident → FactStatus) :=
  ⟨{ source := art62
     methods := [.literal, .systematic]
     conclusion := "处理争议时，经营者对前述资料有列明行为并因此使相应机构无法查明事实，承担相应法律责任。"
     scopeNote := "行为可早于处理。核对完整候选集，空表表示已排除事件。责任种类和程度另核。"
     externalFacts := ["争议处理阶段、经营者行为及所涉资料、查明事实的机构、不能查明事实及其原因"] },
   fun d events => (production.expected d).and (FactStatus.any (events.map obstruction))⟩

theorem assistance_yes (d : Dispute) :
    assistance.expected d = .established ↔
      d.isPlatformOperator = .established ∧ d.consumer = .established ∧
      (d.goodsOnPlatform = .established ∨ d.serviceOnPlatform = .established) ∧
      d.disputeWithMerchant = .established := by
  simp [assistance, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem assistance_no (d : Dispute) :
    assistance.expected d = .negated ↔
      d.isPlatformOperator = .negated ∨ d.consumer = .negated ∨
      (d.goodsOnPlatform = .negated ∧ d.serviceOnPlatform = .negated) ∨
      d.disputeWithMerchant = .negated := by
  simp [assistance, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem production_exact (d : Dispute) : production.expected d = d.inResolution := rfl

theorem incomplete_yes (d : Dispute) (s : Material → FactStatus) :
    incompleteProduction.expected d s = .established ↔ d.inResolution = .established ∧
      (s .originalContract = .negated ∨ s .transactionRecord = .negated) := by
  simp [incompleteProduction, LegalModel.withExpected, production, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem incomplete_no (d : Dispute) (s : Material → FactStatus) :
    incompleteProduction.expected d s = .negated ↔ d.inResolution = .negated ∨
      (s .originalContract = .established ∧ s .transactionRecord = .established) := by
  simp [incompleteProduction, LegalModel.withExpected, production, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

private theorem allMaterials (m : Material) : m ∈ materials.expected := by
  cases m <;> decide

private theorem allGrounds (g : Ground) : g ∈ grounds.expected := by
  cases g <;> decide

private theorem allForums (f : Forum) : f ∈ forums.expected := by
  cases f <;> decide

theorem liability_yes (d : Dispute) (es : List Incident) :
    liability.expected d es = .established ↔ d.inResolution = .established ∧
      ∃ e ∈ es, (∃ m, e.material m = .established) ∧
        (∃ g, e.operatorConduct g = .established) ∧ (∃ f, e.forum f = .established) ∧
        e.unableToFindFacts = .established ∧ e.causedByConduct = .established := by
  simp [liability, production_exact, FactStatus.and_eq_established_iff, FactStatus.any_eq_established_iff,
    List.mem_map, obstruction,
    allMaterials, allGrounds, allForums]

theorem liability_no (d : Dispute) (es : List Incident) :
    liability.expected d es = .negated ↔ d.inResolution = .negated ∨
      ∀ e ∈ es, (∀ m, e.material m = .negated) ∨
        (∀ g, e.operatorConduct g = .negated) ∨ (∀ f, e.forum f = .negated) ∨
        e.unableToFindFacts = .negated ∨ e.causedByConduct = .negated := by
  simp [liability, production_exact, FactStatus.and_eq_negated_iff, FactStatus.any_eq_negated_iff,
    List.mem_map, obstruction,
    allMaterials, allGrounds, allForums]

@[legal_auxiliary "构造仅接受服务、争议已发生但尚未进入处理的对照事实"]
private def serviceCase : Dispute :=
  ⟨.established, .established, .negated, .established, .established, .negated⟩

@[legal_auxiliary "复用非消费者交易中受核普通经营者的处理阶段事实"]
private def traderCase : Dispute :=
  { serviceCase with
    isPlatformOperator := .negated
    consumer := .negated
    inResolution := .established }

theorem different_triggers :
    assistance.expected serviceCase = .established ∧
    production.expected serviceCase = .negated ∧
    assistance.expected traderCase = .negated ∧
    production.expected traderCase = .established ∧
    assistance.expected { serviceCase with serviceOnPlatform := .undetermined } = .undetermined ∧
    assistance.expected { serviceCase with disputeWithMerchant := .negated } = .negated := by
  decide

@[legal_auxiliary "按因果证据构造仲裁中拒绝提供交易记录的候选事件"]
private def refusalCase (cause : FactStatus) : Incident :=
  ⟨(fun m => if m = .transactionRecord then .established else .negated),
   (fun g => if g = .refusal then .established else .negated),
   (fun f => if f = .arbitration then .established else .negated), .established, cause⟩

/-- 即使拒绝提供记录已妨碍仲裁机构查明事实，争议处理阶段仍须单独核实。 -/
theorem refusal_stage (d : Dispute) :
    liability.expected d [refusalCase .established] = d.inResolution := by
  change d.inResolution.and .established = d.inResolution
  cases d.inResolution <;> rfl

theorem missing_is_insufficient :
    incompleteProduction.expected traderCase
      (fun m => if m = .originalContract then .established else .negated) = .established ∧
    incompleteProduction.expected traderCase
      (fun m => if m = .originalContract then .undetermined else .established) = .undetermined ∧
    liability.expected traderCase [] = .negated ∧
    liability.expected traderCase [refusalCase .negated] = .negated ∧
    liability.expected traderCase [refusalCase .undetermined] = .undetermined ∧
    liability.expected traderCase [refusalCase .undetermined, refusalCase .established] =
      .established := by
  decide

/-- 另一事件所涉非法定资料，不能改变拒绝提供记录事件的因果判断。 -/
theorem no_splicing (cause : FactStatus) :
    liability.expected traderCase [refusalCase cause,
      { refusalCase .established with material := fun _ => .negated }] = cause := by
  cases cause <;> decide

@[legal_model, legal_non_action] inductive Consequence where
  | assistanceDuty | correspondingLiability
  deriving DecidableEq, Repr

@[legal_model] def assistanceScope : LegalModel (List Consequence) :=
  assistance.withExpected [.assistanceDuty]

@[legal_model] def assistanceMap : LegalModel.EnumerationMapping assistanceScope :=
  assistanceScope.mapSingleExplicit
    "消费者在电子商务平台购买商品或者接受服务，与平台内经营者发生争议时，电子商务平台经营者应当积极协助消费者维护合法权益" [.assistanceDuty]

@[norm_projection] def assistanceProjection : LegalModel.EnumerationProjection assistanceScope :=
  assistanceMap.statement .duty "电子商务平台经营者"
    (decode := assistanceMap.decodeWrapped
      "消费者在电子商务平台购买商品或者接受服务，与平台内经营者发生争议时，电子商务平台经营者应当")
    (prerequisites := ["消费者在电子商务平台购买商品或者接受服务，与平台内经营者发生争议"])

@[norm_projection] def productionProjection : LegalModel.EnumerationProjection materials :=
  materialMap.statement .duty "电子商务经营者"
    (decode := materialMap.decodeParts "和" ["在电子商务争议处理中，电子商务经营者应当", "和"])
    (prerequisites := ["在电子商务争议处理中"])
    (paragraphRelations := [.duty, .penalty])

@[legal_model] def liabilityScope : LegalModel (List Consequence) :=
  liability.withExpected [.correspondingLiability]

@[legal_model] def liabilityMap : LegalModel.EnumerationMapping liabilityScope :=
  liabilityScope.mapSingleExplicit
    "因电子商务经营者丢失、伪造、篡改、销毁、隐匿或者拒绝提供前述资料，致使人民法院、仲裁机构或者有关机关无法查明事实的，电子商务经营者应当承担相应的法律责任" [.correspondingLiability]

@[norm_projection] def liabilityProjection : LegalModel.EnumerationProjection liabilityScope :=
  liabilityMap.statement .penalty "电子商务经营者"
    (decode := liabilityMap.decodeWrapped
      "因电子商务经营者丢失、伪造、篡改、销毁、隐匿或者拒绝提供前述资料，致使人民法院、仲裁机构或者有关机关无法查明事实的，电子商务经营者应当")
    (prerequisites := ["因电子商务经营者丢失、伪造、篡改、销毁、隐匿或者拒绝提供前述资料，致使人民法院、仲裁机构或者有关机关无法查明事实"])
    (paragraphRelations := [.duty, .penalty])

end CnLaw.Semantics.Economic.ECommerce.DisputeEvidence
