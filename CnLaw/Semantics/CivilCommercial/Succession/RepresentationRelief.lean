import Init
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 直系晚辈代位继承、多分与适当分给

民法典第1125、1128、1129条及继承编解释（一）第16至18条。
适用2021年1月1日起施行的规则。

补充 Basic.lean 的代位继承深度模型，以及
Disqualification.lean 的继承权丧失模型。

失权状态须已综合第1125条的全部适用事由及宽恕例外。
区分代位资格、多分许可、适当分给许可与丧偶姻亲第一顺序资格。
不计算份额，不替代事实认定或司法裁量。
-/

namespace CnLaw.Semantics.Succession.RepresentationRelief

/-- 确认成立、确认不成立、缺证待核、证据冲突待核。 -/
@[legal_auxiliary "四值证据状态载体，不是民法典第1128—1129条明列法定类别"]
inductive Fact where
  | yes
  | no
  | unknown
  | conflict
  deriving DecidableEq, Repr

@[legal_auxiliary "四值证据合取运算，不自行创设法律要件或效果"]
def both : Fact → Fact → Fact
  | .no, _ => .no
  | _, .no => .no
  | .yes, .yes => .yes
  | .conflict, _ => .conflict
  | _, .conflict => .conflict
  | _, _ => .unknown

@[legal_auxiliary "四值证据析取运算，不自行创设法律路径"]
def either : Fact → Fact → Fact
  | .yes, _ => .yes
  | _, .yes => .yes
  | .no, .no => .no
  | .conflict, _ => .conflict
  | _, .conflict => .conflict
  | _, _ => .unknown

@[legal_auxiliary "四值证据否定运算，不自行创设法律否定"]
def negate : Fact → Fact
  | .yes => .no
  | .no => .yes
  | .unknown => .unknown
  | .conflict => .conflict

@[legal_auxiliary "四值证据合取的纯代数引理，不另设法律命题"]
private theorem both_yes_iff (a b : Fact) :
    both a b = .yes ↔ a = .yes ∧ b = .yes := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "四值证据合取的纯代数引理，不另设法律命题"]
private theorem both_no_iff (a b : Fact) :
    both a b = .no ↔ a = .no ∨ b = .no := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "四值证据析取的纯代数引理，不另设法律命题"]
private theorem either_yes_iff (a b : Fact) :
    either a b = .yes ↔ a = .yes ∨ b = .yes := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "四值证据析取的纯代数引理，不另设法律命题"]
private theorem either_no_iff (a b : Fact) :
    either a b = .no ↔ a = .no ∧ b = .no := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "四值证据否定的纯代数引理，不另设法律命题"]
private theorem negate_yes_iff (a : Fact) :
    negate a = .yes ↔ a = .no := by
  cases a <;> decide

@[legal_auxiliary "四值证据否定的纯代数引理，不另设法律命题"]
private theorem negate_no_iff (a : Fact) :
    negate a = .no ↔ a = .yes := by
  cases a <;> decide

/-- 同一被继承人、被代位人及直系晚辈申请人的事实。 -/
@[legal_model]
structure Case where
  -- 被继承人的子女先于被继承人死亡。
  predeceased : Fact
  -- 符合直系晚辈代位的法定亲属关系。
  directDescendant : Fact
  -- 涉及依法按法定继承处理的遗产。
  statutoryPart : Fact
  -- 其他适用资格已核实，不包含本模块判断的失权障碍。
  otherEligible : Fact
  -- 被代位人依第1125条最终丧失继承权。
  predecessorLost : Fact
  lacksWorkCapacity : Fact
  lacksLivelihoodSource : Fact
  -- 申请人对被继承人尽过主要赡养义务。
  mainSupport : Fact
  -- 申请人对被继承人尽赡养义务较多。
  substantialSupport : Fact
  deriving DecidableEq, Repr

/-- 共同适用前提，不要求被代位人尚保有继承权。 -/
@[legal_model]
def baseEligibility (c : Case) : Fact :=
  both c.predeceased
    (both c.directDescendant
      (both c.statutoryPart c.otherEligible))

/-- 解释第16、17条共同的困难条件。 -/
@[legal_model]
def hardship (c : Case) : Fact :=
  both c.lacksWorkCapacity c.lacksLivelihoodSource

/-- 第1128条第一款及解释第17条第一句。 -/
@[legal_model]
def representation (c : Case) : Fact :=
  both (baseEligibility c) (negate c.predecessorLost)

/-- 解释第16条：可以多分，不表示必须多分。 -/
@[legal_model]
def moreShare (c : Case) : Fact :=
  both (representation c)
    (either (hardship c) c.mainSupport)

/-- 解释第17条第二句：可以适当分给，不恢复代位资格。 -/
@[legal_model]
def appropriateGrant (c : Case) : Fact :=
  both (baseEligibility c)
    (both c.predecessorLost
      (either (hardship c) c.substantialSupport))

theorem base_yes_iff (c : Case) :
    baseEligibility c = .yes ↔
      c.predeceased = .yes ∧
      c.directDescendant = .yes ∧
      c.statutoryPart = .yes ∧
      c.otherEligible = .yes := by
  simp only [baseEligibility, both_yes_iff]

theorem base_no_iff (c : Case) :
    baseEligibility c = .no ↔
      c.predeceased = .no ∨
      c.directDescendant = .no ∨
      c.statutoryPart = .no ∨
      c.otherEligible = .no := by
  simp only [baseEligibility, both_no_iff]

theorem hardship_yes_iff (c : Case) :
    hardship c = .yes ↔
      c.lacksWorkCapacity = .yes ∧
      c.lacksLivelihoodSource = .yes := by
  simp only [hardship, both_yes_iff]

theorem hardship_no_iff (c : Case) :
    hardship c = .no ↔
      c.lacksWorkCapacity = .no ∨
      c.lacksLivelihoodSource = .no := by
  simp only [hardship, both_no_iff]

theorem representation_yes_iff (c : Case) :
    representation c = .yes ↔
      baseEligibility c = .yes ∧
      c.predecessorLost = .no := by
  simp only [representation, both_yes_iff, negate_yes_iff]

theorem representation_no_iff (c : Case) :
    representation c = .no ↔
      baseEligibility c = .no ∨
      c.predecessorLost = .yes := by
  simp only [representation, both_no_iff, negate_no_iff]

theorem more_yes_iff (c : Case) :
    moreShare c = .yes ↔
      representation c = .yes ∧
      (hardship c = .yes ∨ c.mainSupport = .yes) := by
  simp only [moreShare, both_yes_iff, either_yes_iff]

theorem more_no_iff (c : Case) :
    moreShare c = .no ↔
      representation c = .no ∨
      (hardship c = .no ∧ c.mainSupport = .no) := by
  simp only [moreShare, both_no_iff, either_no_iff]

theorem grant_yes_iff (c : Case) :
    appropriateGrant c = .yes ↔
      baseEligibility c = .yes ∧
      c.predecessorLost = .yes ∧
      (hardship c = .yes ∨ c.substantialSupport = .yes) := by
  simp only [appropriateGrant, both_yes_iff, either_yes_iff]

theorem grant_no_iff (c : Case) :
    appropriateGrant c = .no ↔
      baseEligibility c = .no ∨
      c.predecessorLost = .no ∨
      (hardship c = .no ∧ c.substantialSupport = .no) := by
  simp only [appropriateGrant, both_no_iff, either_no_iff]

/-- 已确定失权，不受申请人的困难或赡养事实影响。 -/
theorem loss_blocks_representation (c : Case)
    (h : c.predecessorLost = .yes) :
    representation c = .no := by
  exact (representation_no_iff c).2 (Or.inr h)

/-- 适当分给许可既不恢复代位资格，也不触发代位多分规则。 -/
theorem grant_never_restores_representation (c : Case)
    (h : appropriateGrant c = .yes) :
    representation c = .no ∧ moreShare c = .no := by
  have hl := ((grant_yes_iff c).1 h).2.1
  have hr := loss_blocks_representation c hl
  exact ⟨hr, (more_no_iff c).2 (Or.inl hr)⟩

/-- 共同前提成立时，失权缺证或证据冲突不得视为未失权。 -/
theorem unresolved_loss_preserved (c : Case)
    (h : baseEligibility c = .yes) :
    (c.predecessorLost = .unknown →
      representation c = .unknown) ∧
    (c.predecessorLost = .conflict →
      representation c = .conflict) := by
  constructor
  · intro hl
    simp [representation, h, hl, negate, both]
  · intro hl
    simp [representation, h, hl, negate, both]

/-- 同一被继承人的丧偶儿媳或丧偶女婿事实。 -/
@[legal_model]
structure WidowCase where
  -- 对应公婆或岳父母的丧偶姻亲关系。
  widowedInLaw : Fact
  mainSupport : Fact
  -- 其他独立资格，不包含是否再婚。
  otherEligible : Fact
  remarried : Fact
  deriving DecidableEq, Repr

/-- 第1129条及解释第18条。再婚不是排除条件。 -/
@[legal_model]
def firstOrder (w : WidowCase) : Fact :=
  both w.widowedInLaw
    (both w.mainSupport w.otherEligible)

theorem first_order_yes_iff (w : WidowCase) :
    firstOrder w = .yes ↔
      w.widowedInLaw = .yes ∧
      w.mainSupport = .yes ∧
      w.otherEligible = .yes := by
  simp only [firstOrder, both_yes_iff]

theorem first_order_no_iff (w : WidowCase) :
    firstOrder w = .no ↔
      w.widowedInLaw = .no ∨
      w.mainSupport = .no ∨
      w.otherEligible = .no := by
  simp only [firstOrder, both_no_iff]

theorem remarriage_invariant (w : WidowCase) (r : Fact) :
    firstOrder { w with remarried := r } = firstOrder w := by
  rfl

/-- 分别保留子女代位路径及丧偶姻亲自身继承路径。 -/
@[legal_model]
structure Outcome where
  childRepresentation : Fact
  childMoreShare : Fact
  childAppropriateGrant : Fact
  widowFirstOrder : Fact
  deriving DecidableEq, Repr

/-- c 对应 w 的子女，二者指向同一被继承人。 -/
@[legal_model]
def evaluate (c : Case) (w : WidowCase) : Outcome :=
  ⟨representation c, moreShare c, appropriateGrant c, firstOrder w⟩

/-- 解释第18条：姻亲自身资格及其事实变化不排斥子女路径。 -/
theorem widow_independent (c : Case) (w v : WidowCase) :
    (evaluate c w).childRepresentation =
      (evaluate c v).childRepresentation ∧
    (evaluate c w).childMoreShare =
      (evaluate c v).childMoreShare ∧
    (evaluate c w).childAppropriateGrant =
      (evaluate c v).childAppropriateGrant := by
  exact ⟨rfl, rfl, rfl⟩

theorem widow_and_child_coexist (c : Case) (w : WidowCase)
    (hc : representation c = .yes)
    (hw : firstOrder w = .yes) :
    (evaluate c w).childRepresentation = .yes ∧
    (evaluate c w).widowFirstOrder = .yes := by
  exact ⟨hc, hw⟩

@[legal_auxiliary "直系晚辈代位继承的固定测试样本输入，不构成额外法律判断"]
private def sample : Case :=
  ⟨.yes, .yes, .yes, .yes, .no, .no, .no, .no, .no⟩

@[legal_auxiliary "丧偶儿媳/女婿第一顺序继承的固定测试样本输入，不构成额外法律判断"]
private def widowSample : WidowCase :=
  ⟨.yes, .yes, .yes, .no⟩

/-- 两种赡养判断分别输入，不能相互代填。
    此处包括人为构造的证据状态错配，不断言其为已查明事实。 -/
theorem support_threshold_witness :
    moreShare { sample with mainSupport := .yes } = .yes ∧
    appropriateGrant { sample with predecessorLost := .yes, mainSupport := .yes } = .no ∧
    moreShare { sample with substantialSupport := .yes } = .no ∧
    appropriateGrant { sample with predecessorLost := .yes, substantialSupport := .yes } = .yes := by
  decide

/-- 困难条件须同时满足；单独一项不足以触发困难路径。 -/
theorem hardship_double_condition_witness :
    moreShare { sample with lacksWorkCapacity := .yes } = .no ∧
    appropriateGrant { sample with predecessorLost := .yes, lacksLivelihoodSource := .yes } = .no ∧
    moreShare { sample with lacksWorkCapacity := .yes, lacksLivelihoodSource := .yes } = .yes ∧
    appropriateGrant { sample with predecessorLost := .yes, lacksWorkCapacity := .yes, lacksLivelihoodSource := .yes } = .yes := by
  decide

/-- 失权待核时，两种利益均不能仅凭赡养事实确认为成立。 -/
theorem missing_and_conflict_witness :
    let a := { sample with predecessorLost := .unknown, mainSupport := .yes, substantialSupport := .yes }
    let b := { a with predecessorLost := .conflict }
    representation a = .unknown ∧
    moreShare a = .unknown ∧
    appropriateGrant a = .unknown ∧
    representation b = .conflict ∧
    moreShare b = .conflict ∧
    appropriateGrant b = .conflict := by
  decide

/-- 已确认的独立赡养路径不因困难证据缺失或冲突而失效。 -/
theorem decisive_support_witness :
    moreShare { sample with lacksWorkCapacity := .unknown, lacksLivelihoodSource := .conflict, mainSupport := .yes } = .yes ∧
    appropriateGrant { sample with predecessorLost := .yes, lacksWorkCapacity := .unknown, lacksLivelihoodSource := .conflict, substantialSupport := .yes } = .yes := by
  decide

/-- 明确不满足先死亡前提，不能借适当分给恢复本专题资格。 -/
theorem no_predecease_witness :
    let c := { sample with predeceased := .no, predecessorLost := .conflict, mainSupport := .yes, substantialSupport := .yes }
    representation c = .no ∧
    moreShare c = .no ∧
    appropriateGrant c = .no := by
  decide

/-- 再婚、再婚缺证或冲突均不改变已成立的第一顺序资格。 -/
theorem remarriage_witness :
    firstOrder widowSample = .yes ∧
    firstOrder { widowSample with remarried := .yes } = .yes ∧
    firstOrder { widowSample with remarried := .unknown } = .yes ∧
    firstOrder { widowSample with remarried := .conflict } = .yes := by
  decide

/-- 姻亲赡养缺证或冲突不传递给已确认的子女代位资格。 -/
theorem widow_evidence_witness :
    let a := evaluate sample { widowSample with mainSupport := .unknown }
    let b := evaluate sample { widowSample with mainSupport := .conflict }
    a.widowFirstOrder = .unknown ∧
    b.widowFirstOrder = .conflict ∧
    a.childRepresentation = .yes ∧
    b.childRepresentation = .yes := by
  decide

/-- 两条继承路径同时成立的非空见证。 -/
theorem coexistence_witness :
    let o := evaluate sample { widowSample with remarried := .yes }
    o.childRepresentation = .yes ∧
    o.widowFirstOrder = .yes := by
  decide

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 1128、1129 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def representationRulesBinding :
    LegalModel ((Case → Fact) × (Case → Fact) × (Case → Fact) × (Case → Fact) × (Case → Fact)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1128, "1"⟩,
      "被继承人的子女先于被继承人死亡的，由被继承人的子女的直系晚辈血亲代位继承。"⟩
    "第1128条第1款结合继承编解释（一）第16、17条区分直系晚辈代位继承资格、多分许可与失权后的适当分给许可。"
    "不计算具体份额；第1125条失权与司法解释困难/赡养事实由外部查明。"
    (baseEligibility, hardship, representation, moreShare, appropriateGrant)
    (methods := [.literal, .systematic])
    (assumptions := ["四值证据逻辑保留缺证与冲突状态，不以未查明代替否定。"])
    (externalFacts := ["先于死亡、直系晚辈血亲、法定继承范围、失权及困难/赡养事实。"])

@[legal_model] def widowFirstOrderBinding : LegalModel (WidowCase → Fact) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1129, "1"⟩,
      "丧偶儿媳对公婆，丧偶女婿对岳父母，尽了主要赡养义务的，作为第一顺序继承人。"⟩
    "第1129条及继承编解释（一）第18条明确尽主要赡养义务的丧偶儿媳/女婿作为第一顺序继承人，不受是否再婚影响。"
    "仅核验本条第一顺序资格路径，不计算具体继承份额。"
    firstOrder
    (methods := [.literal, .systematic])
    (externalFacts := ["丧偶姻亲关系、主要赡养义务及独立继承资格。"])

@[legal_model] def evaluatePathsBinding : LegalModel (Case → WidowCase → Outcome) :=
  representationRulesBinding.withExpected evaluate
    "并列输出子女直系晚辈代位/多分/适当分给路径与丧偶姻亲第一顺序路径，二者互不排斥。"
    "两条路径独立评估，分别锚定第1128条与第1129条。"

/-- 《民法典》第 1128、1129 条（代位继承与丧偶儿媳/女婿第一顺序继承）规范要素。 -/
@[legal_model, legal_non_action]
inductive SuccessionRepClause where
  | childPredeceasedCond
  | childDirectDescendantActor
  | childRepresentationAction
  | siblingPredeceasedCond
  | siblingChildActor
  | siblingRepresentationAction
  | subrogatedHeirActor
  | predecessorShareLimit
  | widowedDaughterInLaw
  | widowedSonInLaw
  | mainSupportDutyCond
  | firstOrderHeirStatus
  deriving DecidableEq, Repr

@[legal_model] def art1128p1Clauses : LegalModel (List SuccessionRepClause) :=
  representationRulesBinding.withExpected
    [.childPredeceasedCond, .childDirectDescendantActor, .childRepresentationAction]
    "第1128条第1款规定子女先于被继承人死亡时由其直系晚辈血亲代位继承。"
    "对应全国库第1128条第1款程序记录。"

@[legal_model] def art1128p1Mapping : EnumerationMapping art1128p1Clauses :=
  art1128p1Clauses.mapAtoms
    [("被继承人的子女先于被继承人死亡的", .childPredeceasedCond),
     ("由被继承人的子女的直系晚辈血亲", .childDirectDescendantActor),
     ("代位继承", .childRepresentationAction)]

@[norm_projection] def art1128p1Projection : EnumerationProjection art1128p1Clauses :=
  art1128p1Mapping.statement .procedure "被继承人的子女的直系晚辈血亲"
    (prerequisites := ["被继承人的子女先于被继承人死亡"])
    (decode := fun text => do
      let core ← art1128p1Mapping.decode text
      let cond ← art1128p1Mapping.decode "被继承人的子女先于被继承人死亡的"
      let actor ← art1128p1Mapping.decode "由被继承人的子女的直系晚辈血亲"
      return cond ++ actor ++ core)
    (variants := [(fun t => t.replace "代位继承" "转继承", none)])
    (wrongActors := ["被继承人的兄弟姐妹"])

@[legal_model] def art1128p2Clauses : LegalModel (List SuccessionRepClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1128, "2"⟩,
      "被继承人的兄弟姐妹先于被继承人死亡的，由被继承人的兄弟姐妹的子女代位继承。"⟩
    "第1128条第2款规定兄弟姐妹先于被继承人死亡时由其子女代位继承。"
    "对应全国库第1128条第2款程序记录。"
    [.siblingPredeceasedCond, .siblingChildActor, .siblingRepresentationAction]

@[legal_model] def art1128p2Mapping : EnumerationMapping art1128p2Clauses :=
  art1128p2Clauses.mapAtoms
    [("被继承人的兄弟姐妹先于被继承人死亡的", .siblingPredeceasedCond),
     ("由被继承人的兄弟姐妹的子女", .siblingChildActor),
     ("代位继承", .siblingRepresentationAction)]

@[norm_projection] def art1128p2Projection : EnumerationProjection art1128p2Clauses :=
  art1128p2Mapping.statement .procedure "被继承人的兄弟姐妹的子女"
    (prerequisites := ["被继承人的兄弟姐妹先于被继承人死亡"])
    (decode := fun text => do
      let core ← art1128p2Mapping.decode text
      let cond ← art1128p2Mapping.decode "被继承人的兄弟姐妹先于被继承人死亡的"
      let actor ← art1128p2Mapping.decode "由被继承人的兄弟姐妹的子女"
      return cond ++ actor ++ core)
    (variants := [(fun t => t.replace "代位继承" "放弃继承", none)])
    (wrongActors := ["被继承人的父母"])

@[legal_model] def art1128p3Clauses : LegalModel (List SuccessionRepClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1128, "3"⟩,
      "代位继承人一般只能继承被代位继承人有权继承的遗产份额。"⟩
    "第1128条第3款规定代位继承人一般只能继承被代位继承人有权继承的遗产份额。"
    "对应全国库第1128条第3款份额限度程序记录。"
    [.subrogatedHeirActor, .predecessorShareLimit]

@[legal_model] def art1128p3Mapping : EnumerationMapping art1128p3Clauses :=
  art1128p3Clauses.mapAtoms
    [("代位继承人", .subrogatedHeirActor),
     ("一般只能继承被代位继承人有权继承的遗产份额", .predecessorShareLimit)]

@[norm_projection] def art1128p3Projection : EnumerationProjection art1128p3Clauses :=
  art1128p3Mapping.statement .procedure "代位继承人"
    (decode := fun text => do
      let core ← art1128p3Mapping.decode text
      let actor ← art1128p3Mapping.decode "代位继承人"
      return actor ++ core)
    (variants := [(fun t => t.replace "遗产份额" "全部遗产", none)])
    (wrongActors := ["遗嘱执行人"])

@[legal_model] def art1129Clauses : LegalModel (List SuccessionRepClause) :=
  widowFirstOrderBinding.withExpected
    [.widowedDaughterInLaw, .widowedSonInLaw, .mainSupportDutyCond, .firstOrderHeirStatus]
    "第1129条规定对公婆或岳父母尽了主要赡养义务的丧偶儿媳/女婿作为第一顺序继承人。"
    "对应全国库第1129条第1款权利记录。"

@[legal_model] def art1129Mapping : EnumerationMapping art1129Clauses :=
  art1129Clauses.mapAtoms
    [("丧偶儿媳对公婆", .widowedDaughterInLaw),
     ("丧偶女婿对岳父母", .widowedSonInLaw),
     ("尽了主要赡养义务的", .mainSupportDutyCond),
     ("作为第一顺序继承人", .firstOrderHeirStatus)]

@[norm_projection] def art1129Projection : EnumerationProjection art1129Clauses :=
  art1129Mapping.statement .right "丧偶儿媳、丧偶女婿"
    (prerequisites := ["对公婆或岳父母尽了主要赡养义务"])
    (decode := fun text => do
      let core ← art1129Mapping.decode text
      let a ← art1129Mapping.decode "丧偶儿媳对公婆"
      let b ← art1129Mapping.decode "丧偶女婿对岳父母"
      let cond ← art1129Mapping.decode "尽了主要赡养义务的"
      return a ++ b ++ cond ++ core)
    (variants := [(fun t => t.replace "第一顺序" "第二顺序", none)])
    (wrongActors := ["兄弟姐妹"])

end CnLaw.Semantics.Succession.RepresentationRelief
