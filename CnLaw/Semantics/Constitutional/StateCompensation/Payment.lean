import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国国家赔偿法》第三十二、三十七、四十一条
[2012-10-26 第二次修正](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c51fa794e71343f2b1ff9f42502df99a.html)，
[2013-01-01 起施行](https://www.audit.gov.cn/n7/n34/n58/c109673/content.html)。
仅核对赔偿方式、支付依据、分段履行与费税保护。经过日数由外部按相应起点核定。
-/

namespace CnLaw.Semantics.StateCompensation.Payment
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Rule where
  | primaryMoney | returnOrRestore | budgetAllLevels | applyToObligor
  | submitWithin (days : Nat) | payWithin (days : Nat)
  | stateCouncilMeasures | noClaimFee | taxExemptReceipt
  deriving DecidableEq, Repr

@[legal_source] def art32p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 32, "1"⟩
  quotation := "国家赔偿以支付赔偿金为主要方式。"

@[legal_model] def art32p1Rules : LegalModel (List Rule) :=
  art32p1.literalModel "支付赔偿金是主要方式。"
    "不从主要方式直接推导个案金钱请求权。" [.primaryMoney]

@[legal_model] def art32p1Map : LegalModel.EnumerationMapping art32p1Rules :=
  art32p1Rules.mapSingleExplicit "国家赔偿以支付赔偿金为主要方式" [.primaryMoney]

@[norm_projection] def art32p1Projection : LegalModel.EnumerationProjection art32p1Rules :=
  art32p1Map.statement .other "国家"
    (decode := art32p1Map.decodeExact
      "以支付赔偿金为主要方式承担国家赔偿"
      "国家赔偿以支付赔偿金为主要方式")

@[legal_source] def art32p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 32, "2"⟩
  quotation := "能够返还财产或者恢复原状的，予以返还财产或者恢复原状。"

@[legal_model] def art32p2Rules : LegalModel (List Rule) :=
  art32p2.literalModel "任一方式可行即应予实物救济。"
    "两者均可行时不代选，保留另一方式待核的可能。" [.returnOrRestore]

@[legal_model] def art32p2Map : LegalModel.EnumerationMapping art32p2Rules :=
  art32p2Rules.mapSingleExplicit "能够返还财产或者恢复原状的，予以返还财产或者恢复原状" [.returnOrRestore]

@[norm_projection] def art32p2Projection : LegalModel.EnumerationProjection art32p2Rules :=
  art32p2Map.statement .other "赔偿义务机关"
    (decode := art32p2Map.decodeExact
      "返还财产或者恢复原状"
      "能够返还财产或者恢复原状的，予以返还财产或者恢复原状")
    (prerequisites := ["能够返还财产或者恢复原状"])

@[legal_source] def art37p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 37, "1"⟩
  quotation := "赔偿费用列入各级财政预算。"

@[legal_model] def art37p1Rules : LegalModel (List Rule) :=
  art37p1.literalModel "各级财政预算均应列入赔偿费用。"
    "不指定预算数额。" [.budgetAllLevels]

@[legal_model] def art37p1Map : LegalModel.EnumerationMapping art37p1Rules :=
  art37p1Rules.mapSingleExplicit "赔偿费用列入各级财政预算" [.budgetAllLevels]

@[norm_projection] def art37p1Projection : LegalModel.EnumerationProjection art37p1Rules :=
  art37p1Map.statement .duty "各级财政"
    (decode := art37p1Map.decodeExact
      "将赔偿费用列入财政预算"
      "赔偿费用列入各级财政预算")

@[legal_source] def art37p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 37, "2"⟩
  quotation := "赔偿请求人凭生效的判决书、复议决定书、赔偿决定书或者调解书，向赔偿义务机关申请支付赔偿金。"

@[legal_model] def art37p2Rules : LegalModel (List Rule) :=
  art37p2.literalModel "四类生效文书中有一份支持该笔赔偿金即可向赔偿义务机关申请。"
    "只核对支付依据，不推定收件或受理。" [.applyToObligor]

@[legal_model] def art37p2Map : LegalModel.EnumerationMapping art37p2Rules :=
  art37p2Rules.mapSingleExplicit "赔偿请求人凭生效的判决书、复议决定书、赔偿决定书或者调解书，向赔偿义务机关申请支付赔偿金" [.applyToObligor]

@[norm_projection] def art37p2Projection : LegalModel.EnumerationProjection art37p2Rules :=
  art37p2Map.statement .permission "赔偿请求人"
    (decode := art37p2Map.decodeExact
      "凭生效法律文书向赔偿义务机关申请支付赔偿金"
      "赔偿请求人凭生效的判决书、复议决定书、赔偿决定书或者调解书，向赔偿义务机关申请支付赔偿金")
    (prerequisites := ["持有生效的判决书、复议决定书、赔偿决定书或者调解书"])

/-- 同款两项义务的抽取记录之间缺原文逗号。两个投影均还原整款，再按主体各取一项。 -/
@[legal_source] def art37p3Submit : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 37, "3"⟩
  quotation := "赔偿义务机关应当自收到支付赔偿金申请之日起七日内，依照预算管理权限向有关的财政部门提出支付申请，财政部门应当自收到支付申请之日起十五日内支付赔偿金。"

@[legal_model] def art37p3SubmitRules : LegalModel (List Rule) :=
  art37p3Submit.literalModel "赔偿义务机关收件起七日内依预算管理权限向有关财政部门提出支付申请。"
    "另核预算权限和去向，日期只计已核定经过日数。" [.submitWithin 7]

@[legal_model] def art37p3SubmitMap : LegalModel.EnumerationMapping art37p3SubmitRules :=
  art37p3SubmitRules.mapSingleExplicit "赔偿义务机关应当自收到支付赔偿金申请之日起七日内，依照预算管理权限向有关的财政部门提出支付申请" [.submitWithin 7]

@[norm_projection] def art37p3SubmitProjection : LegalModel.EnumerationProjection art37p3SubmitRules :=
  art37p3SubmitMap.statement .duty "赔偿义务机关"
    (paragraphRelations := [.duty, .duty])
    (recordSeparators := ["，"])
    (decode := art37p3SubmitMap.decodeExact
      "自收到支付赔偿金申请之日起七日内向有关财政部门提出支付申请"
      "赔偿义务机关应当自收到支付赔偿金申请之日起七日内，依照预算管理权限向有关的财政部门提出支付申请")
    (prerequisites := ["收到支付赔偿金申请"])
    (proceduralTiming := some "自收到支付赔偿金申请之日起七日内")
    (wrongActors := ["财政部门"])

@[legal_source] def art37p3Pay : LawSource.SourceText := art37p3Submit

@[legal_model] def art37p3PayRules : LegalModel (List Rule) :=
  art37p3Pay.literalModel "财政部门收到支付申请另起十五日支付赔偿金。"
    "以财政收件为起点，前段迟延不扣减本段期限。" [.payWithin 15]

@[legal_model] def art37p3PayMap : LegalModel.EnumerationMapping art37p3PayRules :=
  art37p3PayRules.mapSingleExplicit "财政部门应当自收到支付申请之日起十五日内支付赔偿金" [.payWithin 15]

@[norm_projection] def art37p3PayProjection : LegalModel.EnumerationProjection art37p3PayRules :=
  art37p3PayMap.statement .duty "财政部门"
    (paragraphRelations := [.duty, .duty])
    (recordSeparators := ["，"])
    (decode := art37p3PayMap.decodeExact
      "自收到支付申请之日起十五日内支付赔偿金"
      "财政部门应当自收到支付申请之日起十五日内支付赔偿金")
    (prerequisites := ["收到支付申请"])
    (proceduralTiming := some "自收到支付申请之日起十五日内")
    (wrongActors := ["赔偿义务机关"])

@[legal_source] def art37p4 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 37, "4"⟩
  quotation := "赔偿费用预算与支付管理的具体办法由国务院规定。"

@[legal_model] def art37p4Rules : LegalModel (List Rule) :=
  art37p4.literalModel "国务院规定预算与支付管理的具体办法。"
    "仅识别本款指定机关，不判其他文件效力。" [.stateCouncilMeasures]

@[legal_model] def art37p4Map : LegalModel.EnumerationMapping art37p4Rules :=
  art37p4Rules.mapSingleExplicit "赔偿费用预算与支付管理的具体办法由国务院规定" [.stateCouncilMeasures]

@[norm_projection] def art37p4Projection : LegalModel.EnumerationProjection art37p4Rules :=
  art37p4Map.statement .authority "国务院"
    (wrongActors := ["财政部门"])
    (decode := art37p4Map.decodeExact
      "规定赔偿费用预算与支付管理的具体办法"
      "赔偿费用预算与支付管理的具体办法由国务院规定")

@[legal_source] def art41p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 41, "1"⟩
  quotation := "赔偿请求人要求国家赔偿的，赔偿义务机关、复议机关和人民法院不得向赔偿请求人收取任何费用。"

@[legal_model] def art41p1Rules : LegalModel (List Rule) :=
  art41p1.literalModel "请求国家赔偿时三类机关均不得向请求人收费。"
    "不以取得赔偿金为条件。" [.noClaimFee]

@[legal_model] def art41p1Map : LegalModel.EnumerationMapping art41p1Rules :=
  art41p1Rules.mapSingleExplicit "赔偿请求人要求国家赔偿的，赔偿义务机关、复议机关和人民法院不得向赔偿请求人收取任何费用" [.noClaimFee]

@[norm_projection] def art41p1Projection : LegalModel.EnumerationProjection art41p1Rules :=
  art41p1Map.statement .prohibition "赔偿义务机关、复议机关和人民法院"
    (decode := art41p1Map.decodeExact
      "不得向赔偿请求人收取任何费用"
      "赔偿请求人要求国家赔偿的，赔偿义务机关、复议机关和人民法院不得向赔偿请求人收取任何费用")
    (prerequisites := ["赔偿请求人要求国家赔偿"])

@[legal_source] def art41p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_025", "2012-10-26", .ordinary 41, "2"⟩
  quotation := "对赔偿请求人取得的赔偿金不予征税。"

@[legal_model] def art41p2Rules : LegalModel (List Rule) :=
  art41p2.literalModel "请求人取得的赔偿金免税。"
    "请求人是免税受益人，本款未指定征税机关。" [.taxExemptReceipt]

@[legal_model] def art41p2Map : LegalModel.EnumerationMapping art41p2Rules :=
  art41p2Rules.mapSingleExplicit "对赔偿请求人取得的赔偿金不予征税" [.taxExemptReceipt]

@[norm_projection] def art41p2Projection : LegalModel.EnumerationProjection art41p2Rules :=
  art41p2Map.statement .exemption "赔偿请求人"
    (wrongActors := ["赔偿义务机关"])


/-! ## 赔偿方式和支付凭据 -/

@[legal_model, legal_non_action] inductive Remedy where
  | moneyPrincipal | inKindRequired | checkFeasibility
  deriving DecidableEq, Repr

attribute [legal_auxiliary "两种可行性均未证实且尚未全部排除时的核查状态"] Remedy.checkFeasibility

@[legal_model] def principalRemedy : LegalModel (List Remedy) :=
  art32p1Rules.withExpected [.moneyPrincipal]

@[legal_model] def principalRemedyMap : LegalModel.EnumerationMapping principalRemedy :=
  principalRemedy.mapSingleExplicit "以支付赔偿金为主要方式" [.moneyPrincipal]

@[legal_model] def feasibleRemedy : LegalModel (List Remedy) :=
  art32p2Rules.withExpected [.inKindRequired]

@[legal_model] def feasibleRemedyMap : LegalModel.EnumerationMapping feasibleRemedy :=
  feasibleRemedy.mapSingleExplicit "予以返还财产或者恢复原状" [.inKindRequired]

/-- 每次核对同一损害。返还、恢复各自可行性独立输入。 -/
@[legal_model] def remedy : LegalModel (FactStatus → FactStatus → Remedy) :=
  art32p2Rules.atSource art32p2 (fun giveBack restore =>
    match giveBack.or restore with
    | .established => .inKindRequired
    | .negated => .moneyPrincipal
    | .undetermined => .checkFeasibility)
    (supporting := [art32p1Rules.asRelatedSupport "支付赔偿金为主要方式。"])

theorem remedy_cases (r s : FactStatus) :
    (remedy.expected r s = .inKindRequired ↔ r = .established ∨ s = .established) ∧
    (remedy.expected r s = .moneyPrincipal ↔ r = .negated ∧ s = .negated) ∧
    (remedy.expected r s = .checkFeasibility ↔
      r ≠ .established ∧ s ≠ .established ∧ (r = .undetermined ∨ s = .undetermined)) := by
  cases r <;> cases s <;> decide

@[legal_model, legal_non_action] inductive Instrument where
  | judgment | reconsideration | compensation | mediation | other | unclassified
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已识别为第三十七条第二款列举以外的材料"] Instrument.other
attribute [legal_auxiliary "文书种类尚待查明"] Instrument.unclassified

@[legal_model] def instruments : LegalModel (List Instrument) :=
  art37p2Rules.withExpected [.judgment, .reconsideration, .compensation, .mediation]

@[legal_model] def instrumentMap : LegalModel.EnumerationMapping instruments :=
  instruments.mapAtoms [("判决书", .judgment), ("复议决定书", .reconsideration),
    ("赔偿决定书", .compensation), ("调解书", .mediation)]

/-- 所持文书是否生效、是否涉及该笔金钱给付分别核定。 -/
@[legal_model] structure ProofOfPayment where
  kind : Instrument
  effective : FactStatus
  awardsMoney : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def qualifies (d : ProofOfPayment) : FactStatus :=
  let listed : FactStatus := match d.kind with
    | .unclassified => .undetermined
    | k => if k ∈ instruments.expected then .established else .negated
  listed.and (d.effective.and d.awardsMoney)

/-- 按所持材料集合核对本款依据。未识别材料以 unclassified 录入。 -/
@[legal_model] def application : LegalModel (List ProofOfPayment → FactStatus) :=
  art37p2Rules.withExpected (fun ds => ds.foldr (fun d rest => (qualifies d).or rest) .negated)

theorem instrument_cases (d : ProofOfPayment) :
    (qualifies d = .established ↔
      d.kind ∈ [Instrument.judgment, .reconsideration, .compensation, .mediation] ∧
      d.effective = .established ∧ d.awardsMoney = .established) ∧
    (qualifies d = .negated ↔ d.kind = .other ∨
      d.effective = .negated ∨ d.awardsMoney = .negated) := by
  obtain ⟨k, e, m⟩ := d
  cases k <;> cases e <;> cases m <;> decide

theorem documents_suffice (ds : List ProofOfPayment) :
    application.expected ds = .established ↔ ∃ d ∈ ds, qualifies d = .established := by
  induction ds with
  | nil => simp [application, LegalModel.withExpected]
  | cons d ds ih =>
    change (qualifies d).or (application.expected ds) = .established ↔ _
    simp only [List.mem_cons, or_and_right, exists_or, exists_eq_left, ← ih]
    cases qualifies d <;> cases application.expected ds <;> decide

theorem documents_excluded (ds : List ProofOfPayment) :
    application.expected ds = .negated ↔ ∀ d ∈ ds, qualifies d = .negated := by
  induction ds with
  | nil => simp [application, LegalModel.withExpected]
  | cons d ds ih =>
    change (qualifies d).or (application.expected ds) = .negated ↔ _
    simp only [List.forall_mem_cons, ← ih]
    cases qualifies d <;> cases application.expected ds <;> decide

/-- 既有金钱给付文书与可返还的其他财产可并存。 -/
example : remedy.expected .established .undetermined = .inKindRequired ∧
    application.expected [⟨.judgment, .undetermined, .established⟩,
      ⟨.mediation, .established, .established⟩] = .established ∧
    application.expected [⟨.judgment, .established, .negated⟩] = .negated ∧
    application.expected [⟨.unclassified, .established, .established⟩] = .undetermined := by decide

/-! ## 两次收件与两项义务 -/

/-- 经过日数以该机关自己的收件为零点。未收件、事实不清和到期日尚在办理分开。 -/
@[legal_model, legal_non_action] inductive Progress where
  | notReceived | unknown | waiting (elapsed : Nat) | performed (elapsed : Nat)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "区分尚未收件与收件事实不明，均无可用计时起点"]
  Progress.notReceived Progress.unknown
attribute [legal_auxiliary "经过日数是外部核定的个案输入，分别表示观察时仍在办理或已完成"]
  Progress.waiting Progress.performed

@[legal_model, legal_non_action] inductive Finding where
  | notStarted | unresolved | openPeriod | compliant | overdue | wrongRoute | lateAndWrong | lateRouteUnknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "核查输出，区分未起算、证据不足和期限内仍在办理"]
  Finding.notStarted Finding.unresolved Finding.openPeriod
attribute [legal_auxiliary "比较经过日数与法定期限并核对去向所得的履行评价"]
  Finding.compliant Finding.overdue Finding.wrongRoute
attribute [legal_auxiliary "超过七日时同时保留错送或权限去向未明的复合核查结果"]
  Finding.lateAndWrong Finding.lateRouteUnknown

/-- 对已提出的支付申请另查其是否依预算管理权限送往有关财政部门。
迟延已确定时不因去向未核而丢失该结论。 -/
@[legal_model] def assess (limit : Nat) (route : FactStatus) : Progress → Finding
  | .notReceived => .notStarted
  | .unknown => .unresolved
  | .waiting n => if n ≤ limit then .openPeriod else .overdue
  | .performed n =>
    if n > limit then
      match route with
      | .negated => .lateAndWrong
      | .undetermined => .lateRouteUnknown
      | .established => .overdue
    else match route with
      | .established => .compliant
      | .negated => .wrongRoute
      | .undetermined => .unresolved

@[legal_model] def submission : LegalModel (FactStatus → Progress → Finding) :=
  art37p3SubmitRules.withExpected (fun route p => assess 7 route p)

@[legal_model] def payment : LegalModel (Progress → Finding) :=
  art37p3PayRules.withExpected (assess 15 .established)

/-- 两段都完结且均合规的充要条件。 -/
theorem both_compliant (route : FactStatus) (first second : Progress) :
    (submission.expected route first = .compliant ∧ payment.expected second = .compliant) ↔
      route = .established ∧ (∃ n ≤ 7, first = .performed n) ∧
        (∃ n ≤ 15, second = .performed n) := by
  cases first <;> cases second <;> cases route <;>
    simp [submission, payment, LegalModel.withExpected, assess] <;>
    (repeat split) <;> simp_all

theorem route_results (n : Nat) :
    submission.expected .negated (.performed n) =
      (if n ≤ 7 then .wrongRoute else .lateAndWrong) ∧
    submission.expected .undetermined (.performed n) =
      (if n ≤ 7 then .unresolved else .lateRouteUnknown) ∧
    submission.expected .established (.performed n) =
      (if n ≤ 7 then .compliant else .overdue) := by
  by_cases h : n ≤ 7 <;>
    simp [submission, LegalModel.withExpected, assess, h, ← Nat.not_le]

theorem finance_results (n : Nat) :
    payment.expected (.performed n) = (if n ≤ 15 then .compliant else .overdue) := by
  by_cases h : n ≤ 15 <;>
    simp [payment, LegalModel.withExpected, assess, h, ← Nat.not_le]

theorem pending_results (r : FactStatus) (n : Nat) :
    submission.expected r (.waiting n) = (if n ≤ 7 then .openPeriod else .overdue) ∧
    payment.expected (.waiting n) = (if n ≤ 15 then .openPeriod else .overdue) ∧
    submission.expected r .unknown = .unresolved ∧
    submission.expected r .notReceived = .notStarted ∧
    payment.expected .unknown = .unresolved ∧ payment.expected .notReceived = .notStarted :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 即使两段恰合二十二日，一段节省的日数也不能借给另一段。 -/
theorem no_transfer (a b : Nat) (total : a + b = 22) :
    (submission.expected .established (.performed a) = .compliant ∧
      payment.expected (.performed b) = .compliant) ↔ a = 7 ∧ b = 15 := by
  rw [both_compliant]
  simp
  omega

/-- 收到与受理相隔正日数时，若从受理算恰在末日，从收到算则已越界。
只比较两个输入，不裁断补正案件起点。 -/
theorem different_origins (gap : Nat) (positive : 0 < gap) :
    submission.expected .established (.performed (gap + 7)) = .overdue ∧
    submission.expected .established (.performed 7) = .compliant ∧
    payment.expected (.performed (gap + 15)) = .overdue ∧
    payment.expected (.performed 15) = .compliant := by
  rw [(route_results _).2.2, finance_results]
  simp [Nat.ne_of_gt positive]
  decide

example : submission.expected .established (.performed 8) = .overdue ∧
    payment.expected (.performed 14) = .compliant ∧
    submission.expected .established (.performed 6) = .compliant ∧
    payment.expected (.performed 16) = .overdue ∧
    submission.expected .negated (.performed 7) = .wrongRoute ∧
    payment.expected (.waiting 15) = .openPeriod := by decide

/-! ## 请求阶段的禁费与实际取得后的免税 -/

@[legal_model, legal_non_action] inductive Collector where
  | obligor | reviewingAuthority | court | other | unidentified
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定在第四十一条第一款三类机关以外"] Collector.other
attribute [legal_auxiliary "收费主体身份待核"] Collector.unidentified

@[legal_model] def collectors : LegalModel (List Collector) :=
  art41p1Rules.withExpected [.obligor, .reviewingAuthority, .court]

@[legal_model] def collectorMap : LegalModel.EnumerationMapping collectors :=
  collectors.mapAtoms [("赔偿义务机关", .obligor), ("复议机关", .reviewingAuthority),
    ("人民法院", .court)]

@[legal_model, legal_organization_use] def collectorRefs : OrganizationReferences collectorMap :=
  collectorMap.orgRefs fun
    | .court => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtType)
    | _ => none

/-- 对向请求人所收的费用逐笔检查。零分没有实际收费。 -/
@[legal_model] def feeBreach : LegalModel (FactStatus → Collector → Nat → FactStatus) :=
  art41p1Rules.withExpected (fun claimed actor fen =>
    if fen = 0 then .negated else
    match actor with
    | .unidentified => claimed.and .undetermined
    | c => if c ∈ collectors.expected then claimed else .negated)

/-- 仅检查对该笔已取得赔偿金的征税，取得事实独立于财政办理时限。 -/
@[legal_model] def taxBreach : LegalModel (FactStatus → Nat → FactStatus) :=
  art41p2Rules.withExpected (fun received fen => if fen = 0 then .negated else received)

theorem fee_cases (claimed : FactStatus) (c : Collector) (fen : Nat) :
    (feeBreach.expected claimed c fen = .established ↔
      claimed = .established ∧ c ∈ [Collector.obligor, .reviewingAuthority, .court] ∧ 0 < fen) ∧
    (feeBreach.expected claimed c fen = .negated ↔
      claimed = .negated ∨ c = .other ∨ fen = 0) := by
  cases fen <;> cases claimed <;> cases c <;>
    simp [feeBreach, collectors, LegalModel.withExpected, FactStatus.and]

theorem tax_cases (received : FactStatus) (fen : Nat) :
    (taxBreach.expected received fen = .established ↔ received = .established ∧ 0 < fen) ∧
    (taxBreach.expected received fen = .negated ↔ received = .negated ∨ fen = 0) ∧
    (taxBreach.expected received fen = .undetermined ↔ received = .undetermined ∧ 0 < fen) := by
  cases fen <;> cases received <;> simp [taxBreach, LegalModel.withExpected]

/-- 已提出国家赔偿请求时，即便付款文书尚待核定，向请求人收费也可单独判断。
此处只检查法院收费和取得款项后的税款两项中是否至少有一项违反第四十一条。 -/
@[legal_model] def fiscalBreach : LegalModel (FactStatus → Nat → Nat → FactStatus) :=
  art41p1Rules.withRelatedSources [(art41p2, "取得赔偿金时另核免税。")]
    (fun received fee tax =>
      (feeBreach.expected .established .court fee).or (taxBreach.expected received tax))
    (conclusion := "法院收费或对已取得赔偿金征税，任一成立即命中。")
    (scopeNote := "国家赔偿请求已提出。只审两种扣收，不推定已付款。")

theorem independent_protections (received : FactStatus) (fee tax : Nat) :
    (fiscalBreach.expected received fee tax = .established ↔
      0 < fee ∨ (received = .established ∧ 0 < tax)) ∧
    (fiscalBreach.expected received fee tax = .undetermined ↔
      fee = 0 ∧ received = .undetermined ∧ 0 < tax) := by
  cases fee <;> cases tax <;> cases received <;>
    simp [fiscalBreach, LegalModel.withRelatedSources, feeBreach, collectors, taxBreach,
      LegalModel.withExpected, FactStatus.or]

example : fiscalBreach.expected .undetermined 1 1 = .established ∧
    fiscalBreach.expected .undetermined 0 1 = .undetermined ∧
    fiscalBreach.expected .established 0 0 = .negated ∧
    fiscalBreach.expected .established 0 1 = .established ∧
    feeBreach.expected .established .unidentified 1 = .undetermined := by decide

/-- 针对已提出国家赔偿请求的案件，核对凭据和两项扣收。
凭据不足与存在违法扣收分开处理，扣收疑点不会因文书无效而消失。 -/
@[legal_model, legal_non_action] inductive Review where
  | chargeViolation | investigateCharges | verifyInstrument | noListedBasis | checksPassed
  deriving DecidableEq, Repr

attribute [legal_auxiliary "工具先报告费税核查命中或待查，次序不代表法定优先权"]
  Review.chargeViolation Review.investigateCharges
attribute [legal_auxiliary "未发现扣收问题后区分文书待核、无列举依据和本组检查通过"]
  Review.verifyInstrument Review.noListedBasis Review.checksPassed

/-- 先报告已经确认或尚待查清的收费征税问题，是核查次序，不是法定清偿顺序。 -/
@[legal_model] def review : LegalModel (List ProofOfPayment → FactStatus → Nat → Nat → Review) :=
  art37p2Rules.withRelatedSources
    [(art41p1, "法院不得向请求人收费。"), (art41p2, "取得的赔偿金免税。")]
    (fun ds received fee tax =>
      match fiscalBreach.expected received fee tax with
      | .established => .chargeViolation
      | .undetermined => .investigateCharges
      | .negated =>
        match application.expected ds with
        | .undetermined => .verifyInstrument
        | .negated => .noListedBasis
        | .established => .checksPassed)
    (conclusion := "先检查费税问题，再检查文书能否支持该笔支付。")
    (scopeNote := "仅限法院收费和赔偿金征税，不判材料是否齐备或实际受理。")

/-- 对任意金额和取得状态，区分已违反、需查明扣收及三种文书结果。 -/
theorem review_outcomes (ds : List ProofOfPayment) (received : FactStatus) (fee tax : Nat) :
    review.expected ds received fee tax =
      if 0 < fee ∨ (received = .established ∧ 0 < tax) then .chargeViolation
      else if received = .undetermined ∧ 0 < tax then .investigateCharges
      else match application.expected ds with
        | .established => .checksPassed
        | .negated => .noListedBasis
        | .undetermined => .verifyInstrument := by
  obtain ⟨violation, pending⟩ := independent_protections received fee tax
  simp only [← violation]
  cases fee with
  | succ n =>
    simp [review, LegalModel.withRelatedSources, violation.mpr (Or.inl (Nat.succ_pos n))]
  | zero =>
    simp only [true_and, eq_self] at pending
    simp only [← pending]
    cases h : fiscalBreach.expected received 0 tax <;> cases k : application.expected ds <;>
      simp [review, LegalModel.withRelatedSources, h, k]

theorem review_passes (ds : List ProofOfPayment) (received : FactStatus) (fee tax : Nat) :
    review.expected ds received fee tax = .checksPassed ↔
      fee = 0 ∧ (tax = 0 ∨ received = .negated) ∧ ∃ d ∈ ds, qualifies d = .established := by
  rw [← documents_suffice, review_outcomes]
  cases application.expected ds <;> cases fee <;> cases tax <;> cases received <;> simp

theorem charge_priority (ds : List ProofOfPayment) (received : FactStatus) (fee tax : Nat) :
    review.expected ds received (fee + 1) tax = .chargeViolation := by
  simp [review_outcomes]

theorem unresolved_review (ds : List ProofOfPayment) (tax : Nat) :
    review.expected ds .undetermined 0 (tax + 1) = .investigateCharges ∧
    (review.expected ds .undetermined 0 0 = .verifyInstrument ↔
      application.expected ds = .undetermined) ∧
    (review.expected ds .undetermined 0 0 = .noListedBasis ↔
      application.expected ds = .negated) := by
  simp only [review_outcomes]
  cases application.expected ds <;> simp

example : review.expected [⟨.judgment, .undetermined, .established⟩] .undetermined 1 1 =
      .chargeViolation ∧
    review.expected [] .undetermined 0 1 = .investigateCharges ∧
    review.expected [] .undetermined 0 0 = .noListedBasis ∧
    review.expected [⟨.judgment, .undetermined, .established⟩] .negated 0 0 =
      .verifyInstrument := by decide

end CnLaw.Semantics.StateCompensation.Payment
