import Std
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# CustodyClaims — 民法典第896条

法源：
* 《中华人民共和国民法典》第896条，两款。
  2020-05-28通过，2021-01-01施行。
  https://www.court.gov.cn/zixun/xiangqing/233181.html
* 第899、900、903条：一般返还义务及留置权背景。
* 《中华人民共和国民事诉讼法》2023年修正，第103—106条。
* 民事诉讼法司法解释2022年修正，第154—156、165—168条。
* 民事执行中查封、扣押、冻结财产的规定2020年修正。

本模块分别处理：
1. 第三人主张权利对返还义务的影响。
2. 依法采取保全或执行措施的法定例外。
3. 相关诉讼或扣押申请触发的及时通知义务。

不裁判第三人实体权利归属，不自行认定司法措施违法，
不推定返还义务提前到期，不将例外解释为债务消灭。
-/

namespace CnLaw.Semantics.CustodyClaims

/-- 针对同一保管物、同一评价时点的程序措施状态。
ineffective 指已经依法确认不具有当前适用效力，
包括依法解除、失效或者不涉及本保管物的措施。
存在事实或法律争议时使用 unresolved。 -/
@[legal_model, legal_non_action] inductive MeasureState where
  | absent
  | pending
  | ineffective
  | effective
  | unresolved
  deriving DecidableEq, Repr

/-- 第896条第1款的局部规范效果。
preserved 不表示无条件立即返还。
exception 不表示返还债务消灭。
outside 不表示其他法律规则允许返还。 -/
@[legal_model, legal_non_action] inductive ReturnEffect where
  | outside
  | preserved
  | exception
  | review
  deriving DecidableEq, Repr

/-- 不考虑第三人主张这一抗辩时，
一般返还义务的当前履行条件是否成立。
由第899、900、903条及其他适用规范独立认定。 -/
@[legal_model, legal_non_action] inductive ReturnBasis where
  | due
  | notEstablished
  | unresolved
  deriving DecidableEq, Repr

/-- 当前返还义务的局部评价结果。 -/
@[legal_model, legal_non_action] inductive PresentReturn where
  | outside
  | required
  | notEstablished
  | exception
  | review
  deriving DecidableEq, Repr

/-- 第896条第1款。

claim 表示第三人针对保管物的权利主张已经认定。
effective 表示依法采取、当前有效且适用于该保管物
的保全或执行措施。

单纯申请、尚未采取的措施以及已确认失效的措施，
均不构成本款法定例外。 -/
@[legal_model] def returnEffect
    (claim : Bool)
    (preservation execution : MeasureState) :
    ReturnEffect :=
  if claim then
    if preservation == .effective ||
        execution == .effective then
      .exception
    else if preservation == .unresolved ||
        execution == .unresolved then
      .review
    else
      .preserved
  else
    .outside

/-- 第896条第2款。
诉讼限于本条语境下第三人对保管人提起的相关诉讼。
application 指第三人针对该保管物提出的扣押申请。
布尔值表示相应触发事实是否已经认定。

本函数只评价通知义务的触发，
不认定实际通知是否及时。 -/
@[legal_model] def noticeRequired
    (suit application : Bool) : Bool :=
  suit || application

/-- 并列输出返还义务影响和通知义务触发结果。
两个规范路径不互相吞并。 -/
@[legal_model] def assess
    (claim : Bool)
    (preservation execution : MeasureState)
    (suit application : Bool) :
    ReturnEffect × Bool :=
  (returnEffect claim preservation execution,
   noticeRequired suit application)

/-- 不从第896条推导一般返还条件已经成立。
例外状态也不代表永久免除返还债务。 -/
@[legal_model] def presentReturn
    (claim : Bool)
    (preservation execution : MeasureState)
    (base : ReturnBasis) : PresentReturn :=
  match returnEffect claim preservation execution with
  | .outside => .outside
  | .exception => .exception
  | .review => .review
  | .preserved =>
    match base with
    | .due => .required
    | .notEstablished => .notEstablished
    | .unresolved => .review

/-! ## 版本化法源及解释绑定

绑定保留上面的实际规则。以下枚举切片只映射条文明示的正面
规范内容，不把事实未决、适用域外或否定状态伪造为法定列举。
-/

@[legal_source] def source2020Art896p1 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 896, "1"⟩
  quotation := "第三人对保管物主张权利的，除依法对保管物采取保全或者执行措施外，保管人应当履行向寄存人返还保管物的义务。"

@[legal_source] def source2020Art896p2 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 896, "2"⟩
  quotation := "第三人对保管人提起诉讼或者对保管物申请扣押的，保管人应当及时通知寄存人。"

@[legal_source] def source2020Art899p1 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 899, "1"⟩
  quotation := "寄存人可以随时领取保管物。"

@[legal_source] def source2020Art899p2 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 899, "2"⟩
  quotation := "当事人对保管期限没有约定或者约定不明确的，保管人可以随时请求寄存人领取保管物；约定保管期限的，保管人无特别事由，不得请求寄存人提前领取保管物。"

@[legal_source] def source2020Art900p1 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 900, "1"⟩
  quotation := "保管期限届满或者寄存人提前领取保管物的，保管人应当将原物及其孳息归还寄存人。"

@[legal_source] def source2020Art903p1 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 903, "1"⟩
  quotation := "寄存人未按照约定支付保管费或者其他费用的，保管人对保管物享有留置权，但是当事人另有约定的除外。"

@[legal_model] def returnEffectModelBinding :
    CnLaw.LegalModel (Bool → MeasureState → MeasureState → ReturnEffect) :=
  ⟨{ source := source2020Art896p1, methods := [.literal]
     conclusion := "第三人主张本身不阻却返还；依法采取的保全或执行措施构成本款例外。"
     scopeNote := "只判断第896条第1款的局部返还效果，不决定实体权属、一般返还条件或债务消灭。"
     assumptions := ["保全与执行独立输入，限定于同一保管物和同一评价时点。",
       "已确认有效的任一措施足以触发例外；无有效措施而存在未决状态时保留复核。",
       "域外仅表示本款第三人主张路径不适用，不产生返还许可。"]
     externalFacts := ["第三人主张及司法措施的存在、合法性、当前效力和标的范围由外部认定。"] },
    returnEffect⟩

@[legal_model] def noticeRequiredModelBinding : CnLaw.LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := source2020Art896p2, methods := [.literal]
     conclusion := "第三人对保管人提起相关诉讼或对保管物申请扣押，任一成立即触发及时通知寄存人的义务。"
     scopeNote := "仅判断通知义务触发，不判断通知是否及时或已履行，也不排除其他法源的通知义务。"
     assumptions := ["两个布尔输入为已认定事实；未知不能充作已证实的反面事实。"]
     externalFacts := ["诉讼对象、扣押申请的标的及程序事实由外部认定；扣押申请不等于已依法采取措施。"] },
    noticeRequired⟩

@[legal_model] def assessModelBinding :
    CnLaw.LegalModel (Bool → MeasureState → MeasureState → Bool → Bool → ReturnEffect × Bool) :=
  ⟨{ source := source2020Art896p1, methods := [.literal, .systematic]
     conclusion := "返还义务影响与及时通知义务按两款独立评价，诉讼或申请不当然阻却返还。"
     scopeNote := "两项结果并列；不从措施例外推定通知义务免除。"
     supporting := [⟨source2020Art896p2, .relatedProvision, "第2款独立规定诉讼或扣押申请触发通知。"⟩]
     assumptions := returnEffectModelBinding.reading.assumptions ++ noticeRequiredModelBinding.reading.assumptions
     externalFacts := returnEffectModelBinding.reading.externalFacts ++ noticeRequiredModelBinding.reading.externalFacts },
    assess⟩

@[legal_model] def presentReturnModelBinding :
    CnLaw.LegalModel (Bool → MeasureState → MeasureState → ReturnBasis → PresentReturn) :=
  ⟨{ source := source2020Art896p1, methods := [.literal, .systematic]
     conclusion := "第三人主张不阻却返还时，仍须独立认定一般返还条件；例外、域外及未决状态不被吞并。"
     scopeNote := "只衔接一般返还条件，不在本条重作领取期限、留置权或其他抗辩判断。"
     supporting := [⟨source2020Art899p1, .relatedProvision, "寄存人领取保管物的规则。"⟩,
       ⟨source2020Art899p2, .relatedProvision, "保管人请求领取与约定期限的规则。"⟩,
       ⟨source2020Art900p1, .relatedProvision, "一般返还义务的履行条件。"⟩,
       ⟨source2020Art903p1, .relatedProvision, "留置权及约定例外。"⟩]
     assumptions := returnEffectModelBinding.reading.assumptions ++
       ["一般返还条件作为独立输入；本款保留义务不等于无条件立即返还。"]
     externalFacts := returnEffectModelBinding.reading.externalFacts ++
       ["一般返还条件、保管期限、领取事实、留置权及其他适用抗辩由外部认定。"] },
    presentReturn⟩

/-- 措施状态的正面法定例外切片：从原规则的两路分别计算，
不将申请、失效、未决等状态误映为依法采取措施。 -/
@[legal_model] def effectiveMeasureBinding : CnLaw.LegalModel (List MeasureState) :=
  ⟨{ returnEffectModelBinding.reading with
     conclusion := "在第三人主张成立、另一路不存在措施时，正面例外状态为当前依法有效。"
     scopeNote := "两路分别计算；此切片不是全部程序状态的法定列举。" },
    ([.absent, .pending, .ineffective, .effective, .unresolved] : List MeasureState).filter
      (fun state => (returnEffectModelBinding.expected true state .absent == .exception) &&
        (returnEffectModelBinding.expected true .absent state == .exception))⟩

@[legal_model] def effectiveMeasureMapping : CnLaw.LegalModel.EnumerationMapping effectiveMeasureBinding :=
  { entries := [("依法对保管物采取保全或者执行措施", [.effective])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 条文明示的义务与例外分别由原规则的对应场景求值。 -/
@[legal_model] def returnEffectEnumerationBinding : CnLaw.LegalModel (List ReturnEffect) :=
  ⟨{ returnEffectModelBinding.reading with
     conclusion := "第三人主张场景下分别保留返还义务或适用措施例外。"
     scopeNote := "只取已认定的正面规范效果；域外、未决仍由完整规则评价。" },
    [returnEffectModelBinding.expected true .absent .absent,
     returnEffectModelBinding.expected true .effective .absent]⟩

@[legal_model] def returnEffectMapping : CnLaw.LegalModel.EnumerationMapping returnEffectEnumerationBinding :=
  { entries := [("应当履行向寄存人返还保管物的义务", [.preserved]),
      ("除依法对保管物采取保全或者执行措施外", [.exception])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 在主张成立而无措施时，筛出原规则认定当前应返还的
一般返还条件状态；第900条并不排除第903条等独立抗辩。 -/
@[legal_model] def returnBasisEnumerationBinding : CnLaw.LegalModel (List ReturnBasis) :=
  ⟨{ presentReturnModelBinding.reading with
     conclusion := "一般返还义务当前履行条件已独立成立时，原规则输出应返还。"
     scopeNote := "第900条的归还义务为正面依据，不能单凭该词组断定个案条件已成立。" },
    ([.due, .notEstablished, .unresolved] : List ReturnBasis).filter
      (fun base => presentReturnModelBinding.expected true .absent .absent base == .required)⟩

@[legal_model] def returnBasisMapping : CnLaw.LegalModel.EnumerationMapping returnBasisEnumerationBinding :=
  { entries := [("保管人应当将原物及其孳息归还寄存人", [.due])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 固定一般返还条件成立，对照原规则的当前应返还与措施例外。 -/
@[legal_model] def presentReturnEnumerationBinding : CnLaw.LegalModel (List PresentReturn) :=
  ⟨{ presentReturnModelBinding.reading with
     conclusion := "一般返还条件已成立时，无措施对应应返还，有效措施对应本款例外。"
     scopeNote := "固定一般返还条件，仅取正面规范效果；完整规则保留所有输入和输出状态。" },
    [presentReturnModelBinding.expected true .absent .absent .due,
     presentReturnModelBinding.expected true .effective .absent .due]⟩

@[legal_model] def presentReturnMapping : CnLaw.LegalModel.EnumerationMapping presentReturnEnumerationBinding :=
  { entries := [("应当履行向寄存人返还保管物的义务", [.required]),
      ("除依法对保管物采取保全或者执行措施外", [.exception])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/- 这些构造器是完整规则所需的否定、证据状态或域外结果，
并非条文明列的正面术语值。只分类构造器，不排除任何模型或定理。 -/
attribute [legal_auxiliary "没有措施的对照状态，不是本款明列的措施"] MeasureState.absent
attribute [legal_auxiliary "尚未依法采取有效措施的程序对照状态，不等同于第2款申请事件"] MeasureState.pending
attribute [legal_auxiliary "已认定措施无当前适用效力的对照状态，不是本款措施例外"] MeasureState.ineffective
attribute [legal_auxiliary "措施事实、效力或范围未决的证据状态，不是法定措施类别"] MeasureState.unresolved
attribute [legal_auxiliary "第三人主张路径域外的局部结果，不代表返还许可"] ReturnEffect.outside
attribute [legal_auxiliary "保留措施未决的复核结果，不是法定例外或免除"] ReturnEffect.review
attribute [legal_auxiliary "一般返还条件未成立的外部输入对照，不是明列的归还义务"] ReturnBasis.notEstablished
attribute [legal_auxiliary "一般返还条件未决的外部证据状态"] ReturnBasis.unresolved
attribute [legal_auxiliary "本款路径域外的局部评价，不判断其他规范的效果"] PresentReturn.outside
attribute [legal_auxiliary "一般履行条件未成立的局部结果，不表示债务消灭"] PresentReturn.notEstablished
attribute [legal_auxiliary "措施或一般返还条件尚待认定的复核结果"] PresentReturn.review

/-! ## 原规则绑定的回归（保留后续所有全称定理和反例） -/
example : assessModelBinding.expected true .absent .absent false false =
    (.preserved, false) := by decide
example : assessModelBinding.expected true .absent .absent true false =
    (.preserved, true) := by decide
example : assessModelBinding.expected true .pending .absent false true =
    (.preserved, true) := by decide
example : assessModelBinding.expected true .effective .absent false true =
    (.exception, true) := by decide
example : assessModelBinding.expected true .absent .effective false false =
    (.exception, false) := by decide
example : presentReturnModelBinding.expected true .absent .absent .notEstablished =
    .notEstablished := by decide

/-- 第1款：权利主张已认定，且不存在已认定有效
或者尚待认定的措施时，第三人主张不阻却返还义务。 -/
theorem return_preserved_iff
    (claim : Bool)
    (p e : MeasureState) :
    returnEffect claim p e = .preserved ↔
      claim = true ∧
      p ≠ .effective ∧
      e ≠ .effective ∧
      p ≠ .unresolved ∧
      e ≠ .unresolved := by
  cases claim <;> cases p <;> cases e <;> decide

/-- 第1款：依法采取有效保全或者有效执行，
任何一路均足以构成本款例外。 -/
theorem return_exception_iff
    (claim : Bool)
    (p e : MeasureState) :
    returnEffect claim p e = .exception ↔
      claim = true ∧
      (p = .effective ∨ e = .effective) := by
  cases claim <;> cases p <;> cases e <;> decide

/-- 未确认任何有效措施，但至少一路效力未定时，
保留复核状态，不将未知当作没有措施。 -/
theorem return_review_iff
    (claim : Bool)
    (p e : MeasureState) :
    returnEffect claim p e = .review ↔
      claim = true ∧
      p ≠ .effective ∧
      e ≠ .effective ∧
      (p = .unresolved ∨ e = .unresolved) := by
  cases claim <;> cases p <;> cases e <;> decide

/-- 未认定第三人主张时，不适用第1款主张规则。
不因此产生一般返还许可。 -/
theorem return_outside_iff
    (claim : Bool)
    (p e : MeasureState) :
    returnEffect claim p e = .outside ↔
      claim = false := by
  cases claim <;> cases p <;> cases e <;> decide

/-- 第2款：相关诉讼与扣押申请是独立的择一条件。 -/
theorem notice_iff
    (suit application : Bool) :
    noticeRequired suit application = true ↔
      suit = true ∨ application = true := by
  cases suit <;> cases application <;> decide

/-- 第896条代表定理：覆盖两款的独立规范路径，
而非仅对某一具体样例给出计算结果。 -/
theorem art896_rules
    (claim : Bool)
    (p e : MeasureState)
    (suit application : Bool) :
    (returnEffect claim p e = .preserved ↔
      claim = true ∧
      p ≠ .effective ∧
      e ≠ .effective ∧
      p ≠ .unresolved ∧
      e ≠ .unresolved) ∧
    (returnEffect claim p e = .exception ↔
      claim = true ∧
      (p = .effective ∨ e = .effective)) ∧
    (noticeRequired suit application = true ↔
      suit = true ∨ application = true) := by
  exact
    ⟨return_preserved_iff claim p e,
     return_exception_iff claim p e,
     notice_iff suit application⟩

/-- 在权利主张与措施状态固定时，
单独改变诉讼或扣押申请只改变通知义务，
不改变第1款返还义务影响。 -/
theorem procedures_independent
    (claim : Bool)
    (p e : MeasureState) :
    assess claim p e false false =
      (returnEffect claim p e, false) ∧
    assess claim p e true false =
      (returnEffect claim p e, true) ∧
    assess claim p e false true =
      (returnEffect claim p e, true) ∧
    assess claim p e true true =
      (returnEffect claim p e, true) := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 返还条件成立与否不因第三人主张规则而改变。
措施例外、待复核和条款适用域外分别保留。 -/
theorem present_return_rules
    (claim : Bool)
    (p e : MeasureState)
    (base : ReturnBasis) :
    (returnEffect claim p e = .preserved →
      presentReturn claim p e .due = .required ∧
      presentReturn claim p e .notEstablished =
        .notEstablished ∧
      presentReturn claim p e .unresolved = .review) ∧
    (returnEffect claim p e = .exception →
      presentReturn claim p e base = .exception) ∧
    (returnEffect claim p e = .review →
      presentReturn claim p e base = .review) ∧
    (returnEffect claim p e = .outside →
      presentReturn claim p e base = .outside) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro h
    simp [presentReturn, h]
  · intro h
    simp [presentReturn, h]
  · intro h
    simp [presentReturn, h]
  · intro h
    simp [presentReturn, h]

/-- 关键反例与非空见证。
包括单改措施状态、单改程序事件及未知状态。 -/
theorem boundary_witnesses :
    assess true .absent .absent false false =
      (.preserved, false) ∧
    assess true .absent .absent true false =
      (.preserved, true) ∧
    assess true .absent .absent false true =
      (.preserved, true) ∧
    assess true .pending .absent false true =
      (.preserved, true) ∧
    assess true .effective .absent false true =
      (.exception, true) ∧
    assess true .pending .effective false true =
      (.exception, true) ∧
    assess true .ineffective .absent false true =
      (.preserved, true) ∧
    assess true .unresolved .absent false true =
      (.review, true) ∧
    assess true .unresolved .effective false true =
      (.exception, true) ∧
    assess true .effective .absent false false =
      (.exception, false) ∧
    assess false .absent .absent true false =
      (.outside, true) ∧
    assess false .effective .absent false false =
      (.outside, false) ∧
    assess true .absent .absent true true =
      (.preserved, true) := by
  decide

/-- 一般返还条件的单变量反例：
不因第896条保留返还义务而推定即时履行。 -/
theorem baseline_witnesses :
    presentReturn true .absent .absent .due =
      .required ∧
    presentReturn true .absent .absent .notEstablished =
      .notEstablished ∧
    presentReturn true .absent .absent .unresolved =
      .review := by
  decide

/-! ## 逐条原文—规则机器核验投影（NormVerify：《民法典》第 896 条） -/

open CnLaw.LegalModel

/-- 《民法典》第 896 条两款（第三人主张权利不阻却返还及诉讼/扣押通知义务）的规范要素。 -/
@[legal_model, legal_non_action]
inductive Art896NormClause where
  | thirdPartyClaimCond
  | preservationOrExecutionExc
  | keeperReturnDuty
  | suitOrSeizureApplicationCond
  | keeperTimelyNoticeDuty
  deriving DecidableEq, Repr

@[legal_model] def art896p1Clauses : CnLaw.LegalModel (List Art896NormClause) :=
  source2020Art896p1.literalModel
    "第896条第1款规定第三人对保管物主张权利时，除依法采取保全或执行措施外，保管人仍应当向寄存人返还保管物。"
    "对应本模块 returnEffectModelBinding 与 presentReturnModelBinding。"
    [.thirdPartyClaimCond, .preservationOrExecutionExc, .keeperReturnDuty]

@[legal_model] def art896p1Mapping : EnumerationMapping art896p1Clauses :=
  art896p1Clauses.mapAtoms
    [("第三人对保管物主张权利的", .thirdPartyClaimCond),
     ("除依法对保管物采取保全或者执行措施外", .preservationOrExecutionExc),
     ("保管人应当履行向寄存人返还保管物的义务", .keeperReturnDuty)]

@[norm_projection] def art896p1Projection : EnumerationProjection art896p1Clauses :=
  art896p1Mapping.statement .duty "保管人"
    (prerequisites := ["第三人对保管物主张权利"])
    (exceptions := ["依法对保管物采取保全或者执行措施"])
    (decode := fun text => do
      let core ← art896p1Mapping.decodeWrapped "保管人应当" "" text
      let cond ← art896p1Mapping.decode "第三人对保管物主张权利的"
      let exc ← art896p1Mapping.decode "除依法对保管物采取保全或者执行措施外"
      return cond ++ exc ++ core)
    (variants := [(fun t => t.replace "返还保管物" "提存保管物", none)])
    (wrongActors := ["寄存人"])

@[legal_model] def art896p2Clauses : CnLaw.LegalModel (List Art896NormClause) :=
  source2020Art896p2.literalModel
    "第896条第2款规定第三人对保管人提起诉讼或对保管物申请扣押时，保管人应当及时通知寄存人。"
    "对应本模块 noticeRequiredModelBinding。"
    [.suitOrSeizureApplicationCond, .keeperTimelyNoticeDuty]

@[legal_model] def art896p2Mapping : EnumerationMapping art896p2Clauses :=
  art896p2Clauses.mapAtoms
    [("第三人对保管人提起诉讼或者对保管物申请扣押的", .suitOrSeizureApplicationCond),
     ("保管人应当及时通知寄存人", .keeperTimelyNoticeDuty)]

@[norm_projection] def art896p2Projection : EnumerationProjection art896p2Clauses :=
  art896p2Mapping.statement .duty "保管人"
    (prerequisites := ["第三人对保管人提起诉讼", "第三人对保管物申请扣押"])
    (proceduralTiming := some "及时")
    (decode := fun text => do
      let core ← art896p2Mapping.decodeWrapped "保管人应当" "" text
      let cond ← art896p2Mapping.decode "第三人对保管人提起诉讼或者对保管物申请扣押的"
      return cond ++ core)
    (variants := [(fun t => t.replace "通知寄存人" "返还第三人", none)])
    (wrongActors := ["寄存人"])

end CnLaw.Semantics.CustodyClaims
