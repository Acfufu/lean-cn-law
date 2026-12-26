import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Administrative.FoodSafety.LiabilityAndSupplementary
import CnLaw.Semantics.CivilCommercial.ConsumerProtection.FoodSafetyTenfold

/-!
# 《中华人民共和国食品安全法》第147、148条 · 消费者索赔、首负与追偿

2025-09-12 第三次修正，2025-12-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6bff4ef87291497fa72949e1fc88efb5.html

一次针对同一消费者、同一笔损害和同一被请求方。赔付与归责分别取证。
价款、损失及可清偿债务各有口径，请求额不能直接充当已确定的执行债权。
-/

namespace CnLaw.Semantics.Administrative.FoodSafety.ConsumerRecourse

open CnLaw CnLaw.Organization CnLaw.Semantics.FoodSafetyTenfold LiabilityAndSupplementary

@[legal_model] structure Claim where
  noncompliant : FactStatus
  causedHarm : FactStatus
  received : FactStatus
  compensated : FactStatus
  producerResponsible : FactStatus
  sellerResponsible : FactStatus

@[legal_model] structure Remedy where
  lossClaim : FactStatus
  advanceDuty : FactStatus
  recourseAgainst : DefendantRole
  recourse : FactStatus
  deriving DecidableEq, Repr

/-- 第148条第1款。追偿对象指可能的相对人，须另读追偿权状态。 -/
@[legal_model] def remedies : LegalModel (DefendantRole → Claim → Remedy) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "1"
    "消费者因不符合食品安全标准的食品受到损害的，可以向经营者要求赔偿损失，也可以向生产者要求赔偿损失。接到消费者赔偿要求的生产经营者，应当实行首负责任制，先行赔付，不得推诿；属于生产者责任的，经营者赔偿后有权向生产者追偿；属于经营者责任的，生产者赔偿后有权向经营者追偿。").literalModel
    "消费者可向任一方请求。该方接到本款请求即须先赔、不得推诿，赔后依对方责任追偿。"
    "在本款损害关系内判断。已赔指该方已就该损害赔偿，不以能否另证收件推断已赔。"
    (fun role f =>
      let claim := f.noncompliant.and f.causedHarm
      let other := match role with
        | .seller => DefendantRole.producer
        | .producer => DefendantRole.seller
      let liable := match other with
        | .producer => f.producerResponsible
        | .seller => f.sellerResponsible
      ⟨claim, claim.and f.received, other, claim.and (f.compensated.and liable)⟩)

theorem art148_request_before_allocation (r : DefendantRole) (f : Claim) :
    ((remedies.expected r f).lossClaim = .established ↔
      f.noncompliant = .established ∧ f.causedHarm = .established) ∧
    (remedies.expected r f).advanceDuty =
      (f.noncompliant.and f.causedHarm).and f.received ∧
    ((remedies.expected r f).advanceDuty = .established ↔
      f.noncompliant = .established ∧ f.causedHarm = .established ∧ f.received = .established) := by
  simp [remedies, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, and_assoc]

theorem art148_recourse_direction (f : Claim) (h : f.noncompliant = .established)
    (d : f.causedHarm = .established) :
    (remedies.expected .seller f).recourseAgainst = .producer ∧
    (remedies.expected .producer f).recourseAgainst = .seller ∧
    (remedies.expected .seller f).recourse = f.compensated.and f.producerResponsible ∧
    (remedies.expected .producer f).recourse = f.compensated.and f.sellerResponsible := by
  simp [remedies, LawSource.SourceText.literalModel, LegalModel.literal, h, d,
    FactStatus.established_and]

/-- 未证收件不等于未赔。损害请求基础未定时，确定未赔仍足以排除本款追偿。 -/
theorem art148_recourse_states (r : DefendantRole) (f : Claim) :
    let other := if r = .seller then f.producerResponsible else f.sellerResponsible
    let right := (remedies.expected r f).recourse
    (right = .established ↔ f.noncompliant = .established ∧ f.causedHarm = .established ∧
      f.compensated = .established ∧ other = .established) ∧
    (right = .negated ↔ f.noncompliant = .negated ∨ f.causedHarm = .negated ∨
      f.compensated = .negated ∨ other = .negated) ∧
    (right = .undetermined ↔
      let facts := [f.noncompliant, f.causedHarm, f.compensated, other]
      FactStatus.negated ∉ facts ∧ FactStatus.undetermined ∈ facts) := by
  have states (a b c d : FactStatus) :
      let y := (a.and b).and (c.and d)
      (y = .established ↔ a = .established ∧ b = .established ∧
        c = .established ∧ d = .established) ∧
      (y = .negated ↔ a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated) ∧
      (y = .undetermined ↔
        FactStatus.negated ∉ [a,b,c,d] ∧ FactStatus.undetermined ∈ [a,b,c,d]) := by
    cases a <;> cases b <;> cases c <;> cases d <;> decide
  cases r
  · exact states f.noncompliant f.causedHarm f.compensated f.sellerResponsible
  · exact states f.noncompliant f.causedHarm f.compensated f.producerResponsible

@[legal_model] structure IncreaseFacts where
  noncompliant : FactStatus
  sellerKnew : FactStatus
  /-- 本次增加赔偿所据瑕疵属于标签或说明书，独立事由另查。 -/
  labelOrInstructions : FactStatus
  noSafetyImpact : FactStatus
  notMisleading : FactStatus

@[legal_model] def entitlement : LegalModel (DefendantRole → IncreaseFacts → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "2"
    "生产不符合食品安全标准的食品或者经营明知是不符合食品安全标准的食品，消费者除要求赔偿损失外，还可以向生产者或者经营者要求支付价款十倍或者损失三倍的赔偿金；增加赔偿的金额不足一千元的，为一千元。但是，食品的标签、说明书存在不影响食品安全且不会对消费者造成误导的瑕疵的除外。").literalModel
    "按被请求方自身生产或经营行为判断。经营须明知，标签说明书例外须同时不影响安全且不会误导。"
    "增加赔偿独立于损失核价。消费者身份、行为归属、明知和瑕疵评价均外核。"
    (fun role f =>
      let conduct := match role with
        | .producer => f.noncompliant
        | .seller => f.noncompliant.and f.sellerKnew
      conduct.and (f.labelOrInstructions.and (f.noSafetyImpact.and f.notMisleading)).not)

theorem art148_exception_priority (r : DefendantRole) (f : IncreaseFacts)
    (h : f.labelOrInstructions = .established) (s : f.noSafetyImpact = .established) :
    (entitlement.expected r f = .established ↔
      f.noncompliant = .established ∧ (r = .seller → f.sellerKnew = .established) ∧
      f.notMisleading = .negated) ∧
    (f.notMisleading = .established → entitlement.expected r f = .negated) ∧
    (f.notMisleading = .undetermined → f.noncompliant = .established →
      (r = .seller → f.sellerKnew = .established) → entitlement.expected r f = .undetermined) := by
  rcases f with ⟨n,k,l,s',m⟩
  change l = _ at h
  change s' = _ at s
  subst l s'
  cases r <;> cases n <;> cases k <;> cases m <;> decide

/-- 分开保留无权、权利待核、基数待核和可计算四种结果。 -/
@[legal_model, legal_non_action] inductive Award where
  | excluded
  | pending
  | missingBase
  | payable (fen : Nat) (supplemented : Bool)
  deriving DecidableEq, Repr

-- 第148条第2款明列的补足结果及例外见 additionalRule 与 defectRule。
attribute [legal_auxiliary "请求要件证据待核，保留三值判断中的未定状态"] Award.pending
attribute [legal_auxiliary "请求要件成立但所选计算基数缺失，无法核价"] Award.missingBase

@[legal_model] def increase : LegalModel
    (DefendantRole → IncreaseFacts → PunitiveBasis → Option Nat → Option Nat → Award) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "2"
    "生产不符合食品安全标准的食品或者经营明知是不符合食品安全标准的食品，消费者除要求赔偿损失外，还可以向生产者或者经营者要求支付价款十倍或者损失三倍的赔偿金；增加赔偿的金额不足一千元的，为一千元。但是，食品的标签、说明书存在不影响食品安全且不会对消费者造成误导的瑕疵的除外。").literalModel
    "确定有权后仅用所选基数，原额严格不足千元时补足。"
    "输入价款和损失均按分独立核实。未知基数不得代入零。输出仅含增加额和是否补足。"
    (fun r f basis price loss =>
      match entitlement.expected r f with
      | .negated => .excluded
      | .undetermined => .pending
      | .established =>
        let raw := match basis with
          | .tenfoldPrice => price.map (10 * ·)
          | .threefoldLoss => loss.map (3 * ·)
        match raw with
        | none => .missingBase
        | some n => .payable (max n minPunitiveFloorFen) (decide (n < minPunitiveFloorFen)))

theorem art148_choice_thresholds (r : DefendantRole) (f : IncreaseFacts)
    (h : entitlement.expected r f = .established) (p l : Nat) (unused : Option Nat) :
    increase.expected r f .tenfoldPrice (some p) unused =
      .payable (max (10*p) 100000) (decide (p < 10000)) ∧
    increase.expected r f .threefoldLoss unused (some l) =
      .payable (max (3*l) 100000) (decide (l ≤ 33333)) ∧
    increase.expected r f .tenfoldPrice none unused = .missingBase ∧
    increase.expected r f .threefoldLoss unused none = .missingBase := by
  have hp : 10*p < 100000 ↔ p < 10000 := by omega
  have hl : 3*l < 100000 ↔ l ≤ 33333 := by omega
  simp [increase, LawSource.SourceText.literalModel, LegalModel.literal, h,
    minPunitiveFloorFen, hp, hl]

@[legal_model] def priority : LegalModel (FactStatus → FactStatus → Nat → Nat → Nat → Nat →
    FactStatus × Bool × Nat × Nat) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 147) "1"
    "违反本法规定，造成人身、财产或者其他损害的，依法承担赔偿责任。生产经营者财产不足以同时承担民事赔偿责任和缴纳罚款、罚金时，先承担民事赔偿责任。").literalModel
    "违法并造成损害才发生本条赔偿责任。对生产经营者已核定的竞合债务，财产不足时民事优先。"
    "依次输入违法、因果损害、资产、已定民赔、罚款、罚金。输出责任、总额短缺、民赔及两罚合计可付额，均以分计。"
    (fun breach harm assets civil fine criminalFine =>
      let due := fine + criminalFine
      let paid := art147CivilPriorityModel.expected ⟨breach.and harm, assets, civil, due⟩
      (paid.civilLiabilityTriggered, decide (assets < civil + due), paid.civilPaidFen, paid.finePaidFen))

theorem art147_shortfall (b h : FactStatus) (a c f g : Nat) :
    (priority.expected b h a c f g).1 = b.and h ∧
    ((priority.expected b h a c f g).2.1 = true ↔ a < c + f + g) ∧
    (priority.expected b h a c f g).2.2.1 = min a c ∧
    (priority.expected b h a c f g).2.2.2 = min (a - c) (f + g) ∧
    (priority.expected b h a c f g).2.2.1 + (priority.expected b h a c f g).2.2.2 =
      min a (c + f + g) := by
  simp [priority, art147CivilPriorityModel, LawSource.SourceText.literalModel, LegalModel.literal]
  omega

/-- 仅当损失与所选增加额都已核定为本案应清偿的民事债务时，检验执行余额。 -/
theorem art147_confirmed_price_claim (r : DefendantRole) (x : IncreaseFacts)
    (h : entitlement.expected r x = .established) (p loss assets fine criminalFine : Nat)
    (inc : Nat) (topUp : Bool)
    (award : increase.expected r x .tenfoldPrice (some p) (some loss) = .payable inc topUp) :
    (priority.expected .established .established assets (loss + inc) fine criminalFine).2.2.1 =
      min assets (loss + max (10*p) 100000) ∧
    ((priority.expected .established .established assets (loss + inc) fine criminalFine).2.2.2 > 0 ↔
      loss + max (10*p) 100000 < assets ∧ 0 < fine + criminalFine) := by
  rw [(art148_choice_thresholds r x h p loss (some loss)).1] at award
  cases award
  have a := art147_shortfall .established .established assets
    (loss + max (10*p) 100000) fine criminalFine
  exact ⟨a.2.2.1, by rw [a.2.2.2.1]; omega⟩

theorem art148_pending_and_excluded (r : DefendantRole) (x : IncreaseFacts)
    (basis : PunitiveBasis) (p l : Option Nat) :
    (increase.expected r x basis p l = .pending ↔ entitlement.expected r x = .undetermined) ∧
    (increase.expected r x basis p l = .excluded ↔ entitlement.expected r x = .negated) := by
  cases he : entitlement.expected r x <;> cases basis <;> cases p <;> cases l <;>
    simp [increase, LawSource.SourceText.literalModel, LegalModel.literal, he]

theorem art148_conduct_and_exception (r : DefendantRole) (x : IncreaseFacts) :
    (entitlement.expected r x = .established ↔
      x.noncompliant = .established ∧ (r = .seller → x.sellerKnew = .established) ∧
      (x.labelOrInstructions = .negated ∨ x.noSafetyImpact = .negated ∨ x.notMisleading = .negated)) ∧
    (entitlement.expected r x = .negated ↔
      x.noncompliant = .negated ∨ (r = .seller ∧ x.sellerKnew = .negated) ∨
      (x.labelOrInstructions = .established ∧ x.noSafetyImpact = .established ∧
        x.notMisleading = .established)) := by
  have neg (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  have yes (a : FactStatus) : a.not = .established ↔ a = .negated := by cases a <;> decide
  have no (a : FactStatus) : a.not = .negated ↔ a = .established := by cases a <;> decide
  cases r <;> simp [entitlement, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, neg, yes, no, and_assoc, or_assoc]

/-- 既有二值模型的例外位只在三项事实合取已核清时接入。 -/
theorem art148_resolved_agreement (c : FoodSafetyCase) (x : IncreaseFacts)
    (hn : x.noncompliant = .ofBool c.nonCompliantFood)
    (hk : x.sellerKnew = .ofBool c.sellerKnowinglyOperated)
    (hd : x.labelOrInstructions.and (x.noSafetyImpact.and x.notMisleading) =
      .ofBool c.harmlessLabelDefectOnly) :
    entitlement.expected c.role x = .ofBool (punitiveTriggered c) ∧
    (match increase.expected c.role x c.basis c.priceFen c.actualLossFen with
      | .payable n _ => some n
      | _ => none) = increasedCompensationFen c := by
  have resolved : entitlement.expected c.role x = .ofBool (punitiveTriggered c) := by
    simp only [entitlement, LawSource.SourceText.literalModel, LegalModel.literal, hn, hk, hd,
      punitiveTriggered]
    cases c.role <;> cases c.nonCompliantFood <;> cases c.sellerKnowinglyOperated <;>
      cases c.harmlessLabelDefectOnly <;> rfl
  refine ⟨resolved, ?_⟩
  simp only [increase, LawSource.SourceText.literalModel, LegalModel.literal, resolved,
    increasedCompensationFen, rawPunitiveFen]
  cases punitiveTriggered c <;> cases c.basis <;> cases c.priceFen <;>
    cases c.actualLossFen <;> rfl

theorem art147_liability_states (b h : FactStatus) (a c f g : Nat) :
    ((priority.expected b h a c f g).1 = .established ↔
      b = .established ∧ h = .established) ∧
    ((priority.expected b h a c f g).1 = .negated ↔ b = .negated ∨ h = .negated) ∧
    ((priority.expected b h a c f g).1 = .undetermined ↔
      b ≠ .negated ∧ h ≠ .negated ∧ (b = .undetermined ∨ h = .undetermined)) := by
  rw [(art147_shortfall b h a c f g).1]
  cases b <;> cases h <;> decide

example :
    let x : Claim := ⟨.established, .established, .established, .negated, .undetermined, .negated⟩
    remedies.expected .seller x = ⟨.established, .established, .producer, .negated⟩ ∧
    (remedies.expected .seller { x with compensated := .established }).recourse = .undetermined ∧
    (remedies.expected .seller { x with compensated := .established, producerResponsible := .established }).recourse = .established := by decide

example :
    let x : IncreaseFacts := ⟨.established, .undetermined, .established, .established, .negated⟩
    increase.expected .seller x .tenfoldPrice (some 10000) none = .pending ∧
    increase.expected .producer x .tenfoldPrice (some 10000) none = .payable 100000 false ∧
    increase.expected .producer x .threefoldLoss none (some 33333) = .payable 100000 true ∧
    increase.expected .producer x .threefoldLoss none (some 33334) = .payable 100002 false ∧
    increase.expected .seller { x with notMisleading := .established } .threefoldLoss none none =
      .excluded := by decide

example :
    priority.expected .established .established 100099 100000 60 40 =
      (.established, true, 100000, 99) ∧
    priority.expected .established .established 100100 100000 60 40 =
      (.established, false, 100000, 100) := by decide

/-! 逐记录对照。主体和条件照录抽取字段，原句另核。第148条第2款第1句的
“除要求赔偿损失外，还可以向生产者或者经营者”只在原句完整出现。
末句的抽取例外字段是免责限定，法律运算取两项合取。 -/

@[legal_model, legal_non_action] inductive Element where
  | violation | causalHarm | civilLiability | shortage | civilFirst
  | injuredConsumer | lossFrom (role : DefendantRole)
  | receipt | advance | noDeflection
  | paidBy (role : DefendantRole)
  | liableParty (role : DefendantRole)
  | target (role : DefendantRole)
  | production | knowingSale | inAddition
  | alternative (basis : PunitiveBasis) (multiple : Nat)
  | floorFen (fen : Nat)
  /-- 本句给出的具体结果。补足时的给付额与启动补足的门槛分别登记。 -/
  | outcome (award : Award)
  | labelDefect | safe | nonMisleading | increaseExcluded
  deriving DecidableEq, Repr

@[legal_model] def damageRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 147) "1"
    "违反本法规定，造成人身、财产或者其他损害的，依法承担赔偿责任。").literalModel
    "第一句按违法与损害因果关系核责。抽取主体仅用于匹配生产经营者场景。"
    "第147条第1款，责任与分配见 priority。"
    [.violation, .causalHarm, .civilLiability]

@[legal_model] def damageRuleMap : LegalModel.EnumerationMapping damageRule :=
  damageRule.mapSingleExplicit "违反本法规定，造成人身、财产或者其他损害的，依法承担赔偿责任。"
    [.violation, .causalHarm, .civilLiability]

@[norm_projection] def damageRuleProjection : LegalModel.EnumerationProjection damageRule :=
  damageRuleMap.statement .penalty "违反本法规定的生产经营者"
    (decode := damageRuleMap.decodeExact "造成人身、财产或者其他损害的，依法承担赔偿责任"
      "违反本法规定，造成人身、财产或者其他损害的，依法承担赔偿责任。")
    (prerequisites := ["违反本法规定", "造成人身、财产或者其他损害"])
    (wrongActors := ["消费者"])

@[legal_model] def rankingRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 147) "1"
    "生产经营者财产不足以同时承担民事赔偿责任和缴纳罚款、罚金时，先承担民事赔偿责任。").literalModel
    "两类公法金钱义务合计后判断不足，民赔在先。"
    "第147条第1款，责任与分配见 priority。"
    [.shortage, .civilFirst]

@[legal_model] def rankingRuleMap : LegalModel.EnumerationMapping rankingRule :=
  rankingRule.mapSingleExplicit "生产经营者财产不足以同时承担民事赔偿责任和缴纳罚款、罚金时，先承担民事赔偿责任。"
    [.shortage, .civilFirst]

@[norm_projection] def rankingRuleProjection : LegalModel.EnumerationProjection rankingRule :=
  rankingRuleMap.statement .procedure "生产经营者"
    (decode := rankingRuleMap.decodeExact "财产不足以同时承担民事赔偿责任和缴纳罚款、罚金时，先承担民事赔偿责任"
      "生产经营者财产不足以同时承担民事赔偿责任和缴纳罚款、罚金时，先承担民事赔偿责任。")
    (prerequisites := ["财产不足以同时承担民事赔偿责任和缴纳罚款、罚金"])
    (wrongActors := ["消费者"])

@[legal_model] def lossRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "1"
    "消费者因不符合食品安全标准的食品受到损害的，可以向经营者要求赔偿损失，也可以向生产者要求赔偿损失。").literalModel
    "受损消费者可选择任一方主张同一损失。"
    "第148条第1款，请求、首负与追偿见 remedies。"
    [.injuredConsumer, .lossFrom .seller, .lossFrom .producer]

@[legal_model] def lossRuleMap : LegalModel.EnumerationMapping lossRule :=
  lossRule.mapSingleExplicit "消费者因不符合食品安全标准的食品受到损害的，可以向经营者要求赔偿损失，也可以向生产者要求赔偿损失。"
    [.injuredConsumer, .lossFrom .seller, .lossFrom .producer]

@[norm_projection] def lossRuleProjection : LegalModel.EnumerationProjection lossRule :=
  lossRuleMap.statement .right "消费者"
    (decode := lossRuleMap.decodeExact "向经营者要求赔偿损失，也可以向生产者要求赔偿损失"
      "消费者因不符合食品安全标准的食品受到损害的，可以向经营者要求赔偿损失，也可以向生产者要求赔偿损失。")
    (prerequisites := ["因不符合食品安全标准的食品受到损害"])
    (wrongActors := ["生产者"])

@[legal_model] def receiptRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "1"
    "接到消费者赔偿要求的生产经营者，应当实行首负责任制，先行赔付，不得推诿").literalModel
    "接到本款赔偿要求即须先赔，不得要求消费者先找责任方。"
    "第148条第1款，请求、首负与追偿见 remedies。"
    [.receipt, .advance, .noDeflection]

@[legal_model] def receiptRuleMap : LegalModel.EnumerationMapping receiptRule :=
  receiptRule.mapSingleExplicit "接到消费者赔偿要求的生产经营者，应当实行首负责任制，先行赔付，不得推诿"
    [.receipt, .advance, .noDeflection]

@[norm_projection] def receiptRuleProjection : LegalModel.EnumerationProjection receiptRule :=
  receiptRuleMap.statement .duty "接到消费者赔偿要求的生产经营者"
    (decode := receiptRuleMap.decodeExact "实行首负责任制，先行赔付，不得推诿"
      "接到消费者赔偿要求的生产经营者，应当实行首负责任制，先行赔付，不得推诿")
    (prerequisites := ["接到消费者赔偿要求"])
    (wrongActors := ["消费者"])

@[legal_model] def sellerRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "1"
    "属于生产者责任的，经营者赔偿后有权向生产者追偿").literalModel
    "经营者已赔且属于生产者责任才可向生产者追偿。"
    "第148条第1款，请求、首负与追偿见 remedies。"
    [.paidBy .seller, .liableParty .producer, .target .producer]

@[legal_model] def sellerRuleMap : LegalModel.EnumerationMapping sellerRule :=
  sellerRule.mapSingleExplicit "属于生产者责任的，经营者赔偿后有权向生产者追偿"
    [.paidBy .seller, .liableParty .producer, .target .producer]

@[norm_projection] def sellerRuleProjection : LegalModel.EnumerationProjection sellerRule :=
  sellerRuleMap.statement .right "经营者"
    (decode := sellerRuleMap.decodeExact "赔偿后有权向生产者追偿"
      "属于生产者责任的，经营者赔偿后有权向生产者追偿")
    (prerequisites := ["属于生产者责任", "经营者已赔偿"])
    (wrongActors := ["消费者"])

@[legal_model] def producerRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "1"
    "属于经营者责任的，生产者赔偿后有权向经营者追偿。").literalModel
    "生产者已赔且属于经营者责任才可向经营者追偿。"
    "第148条第1款，请求、首负与追偿见 remedies。"
    [.paidBy .producer, .liableParty .seller, .target .seller]

@[legal_model] def producerRuleMap : LegalModel.EnumerationMapping producerRule :=
  producerRule.mapSingleExplicit "属于经营者责任的，生产者赔偿后有权向经营者追偿。"
    [.paidBy .producer, .liableParty .seller, .target .seller]

@[norm_projection] def producerRuleProjection : LegalModel.EnumerationProjection producerRule :=
  producerRuleMap.statement .right "生产者"
    (decode := producerRuleMap.decodeExact "赔偿后有权向经营者追偿"
      "属于经营者责任的，生产者赔偿后有权向经营者追偿。")
    (prerequisites := ["属于经营者责任", "生产者已赔偿"])
    (wrongActors := ["消费者"])

@[legal_model] def additionalRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "2"
    "生产不符合食品安全标准的食品或者经营明知是不符合食品安全标准的食品，消费者除要求赔偿损失外，还可以向生产者或者经营者要求支付价款十倍或者损失三倍的赔偿金；增加赔偿的金额不足一千元的，为一千元。").literalModel
    "损失外向生产者或经营者主张增加赔偿，两个基数择一，严格不足千元补足。"
    "第148条第2款，适用要件与金额见 entitlement 和 increase。"
    [.production, .knowingSale, .inAddition, .target .producer, .target .seller,
      .alternative .tenfoldPrice 10, .alternative .threefoldLoss 3, .floorFen 100000,
      .outcome (.payable 100000 true)]

@[legal_model] def additionalRuleMap : LegalModel.EnumerationMapping additionalRule :=
  additionalRule.mapSingleExplicit "生产不符合食品安全标准的食品或者经营明知是不符合食品安全标准的食品，消费者除要求赔偿损失外，还可以向生产者或者经营者要求支付价款十倍或者损失三倍的赔偿金；增加赔偿的金额不足一千元的，为一千元。"
    [.production, .knowingSale, .inAddition, .target .producer, .target .seller,
      .alternative .tenfoldPrice 10, .alternative .threefoldLoss 3, .floorFen 100000,
      .outcome (.payable 100000 true)]

@[norm_projection] def additionalRuleProjection : LegalModel.EnumerationProjection additionalRule :=
  additionalRuleMap.statement .right "消费者"
    (decode := additionalRuleMap.decodeExact "要求支付价款十倍或者损失三倍的赔偿金"
      "生产不符合食品安全标准的食品或者经营明知是不符合食品安全标准的食品，消费者除要求赔偿损失外，还可以向生产者或者经营者要求支付价款十倍或者损失三倍的赔偿金；增加赔偿的金额不足一千元的，为一千元。")
    (prerequisites := ["生产不符合食品安全标准的食品或者经营明知是不符合食品安全标准的食品"])
    (exceptions := ["食品的标签、说明书存在不影响食品安全且不会对消费者造成误导的瑕疵"])
    (quantityConstraint := some "价款十倍或者损失三倍；增加赔偿的金额不足一千元的，为一千元")
    (wrongActors := ["生产者"])

@[legal_model] def defectRule : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_052", "2025-09-12"⟩ (.ordinary 148) "2"
    "但是，食品的标签、说明书存在不影响食品安全且不会对消费者造成误导的瑕疵的除外。").literalModel
    "两个限定并存才排除增加赔偿，不排除独立的损害赔偿请求。"
    "第148条第2款，适用要件与金额见 entitlement 和 increase。"
    [.labelDefect, .safe, .nonMisleading, .increaseExcluded, .outcome .excluded]

@[legal_model] def defectRuleMap : LegalModel.EnumerationMapping defectRule :=
  defectRule.mapSingleExplicit "但是，食品的标签、说明书存在不影响食品安全且不会对消费者造成误导的瑕疵的除外。"
    [.labelDefect, .safe, .nonMisleading, .increaseExcluded, .outcome .excluded]

@[norm_projection] def defectRuleProjection : LegalModel.EnumerationProjection defectRule :=
  defectRuleMap.statement .exemption "生产者、经营者"
    (decode := defectRuleMap.decodeExact "不承担支付价款十倍或者损失三倍赔偿金的责任"
      "但是，食品的标签、说明书存在不影响食品安全且不会对消费者造成误导的瑕疵的除外。")
    (prerequisites := ["食品的标签、说明书存在瑕疵"])
    (exceptions := ["瑕疵不影响食品安全且不会对消费者造成误导"])
    (wrongActors := ["消费者"])

/-- 任一基数下，实际补足或排除时的结果必须与相应原句登记的结果一致。
恰满千元而未补足不进入补足分支。 -/
theorem art148_mapped_outcomes (r : DefendantRole) (x : IncreaseFacts)
    (basis : PunitiveBasis) (p l : Option Nat) :
    let result := increase.expected r x basis p l
    (∀ n, result = .payable n true →
      Element.outcome result ∈ additionalRule.expected) ∧
    (x.labelOrInstructions = .established → x.noSafetyImpact = .established →
      x.notMisleading = .established → Element.outcome result ∈ defectRule.expected) := by
  constructor
  · intro n hn
    have floor : n = 100000 := by
      cases he : entitlement.expected r x <;> cases basis <;> cases p <;> cases l <;>
        simp [increase, LawSource.SourceText.literalModel, LegalModel.literal, he,
          minPunitiveFloorFen] at hn <;>
        exact hn.1.symm.trans (Nat.max_eq_right (Nat.le_of_lt (of_decide_eq_true hn.2)))
    rw [hn, floor]
    decide
  · intro label safe clear
    have excluded := (art148_pending_and_excluded r x basis p l).2.mpr
      ((art148_exception_priority r x label safe).2.1 clear)
    rw [excluded]
    decide

end CnLaw.Semantics.Administrative.FoodSafety.ConsumerRecourse
