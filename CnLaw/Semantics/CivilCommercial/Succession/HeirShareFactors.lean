import CnLaw.Generated.CivilCommercial.CivilCodeSuccession
import CnLaw.Generated.CivilCommercial.CivilCodeSuccessionInterp1
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
民法典第1130条及继承编解释（一）第19、22、23条。
仅建模同一顺序法定继承中的份额调整因素。
分别保留一般规则、强制规范与裁量许可，不计算实际份额。
-/

namespace CnLaw.Semantics.HeirShareFactors

/-- 所有布尔值均表示已经核定的事实，不以缺证代替否定。 -/
@[legal_model]
structure Facts where
  inScope : Bool := false
  specialHardship : Bool := false
  lacksWorkAbility : Bool := false
  otherMainSupport : Bool := false
  mainEconomicSource : Bool := false
  mainLaborAssistance : Bool := false
  cohabits : Bool := false
  canSupport : Bool := false
  hasSupportConditions : Bool := false
  failsSupportDuty : Bool := false
  heirsAgreeUnequal : Bool := false
  willingToSupport : Bool := false
  deceasedFixedIncome : Bool := false
  deceasedWorkAbility : Bool := false
  expresslyDeclinesSupport : Bool := false
  refusalBecauseIncomeAndAbility : Bool := false
  deceasedNeedsSupport : Bool := false
  deriving DecidableEq, Repr

/--
各字段表示独立规范的触发，而非最终分配结果。
false 仅表示该字段对应的规则未触发。
-/
@[legal_model]
structure Norms where
  ordinarilyEqual : Bool := false
  mustCare : Bool := false
  mustRecognize19 : Bool := false
  mayMore : Bool := false
  mustReduceOrExclude1130 : Bool := false
  mayUnequal : Bool := false
  ordinarilyUnaffected22 : Bool := false
  mayReduceOrExclude23 : Bool := false
  deriving DecidableEq, Repr

/-- 解释第19条规定的充分认定条件。 -/
@[legal_model]
def evidence19 (c : Facts) : Bool :=
  c.mainEconomicSource || c.mainLaborAssistance

/-- 保留其他依法认定主要扶养义务已履行的路径。 -/
@[legal_model]
def mainSupport (c : Facts) : Bool :=
  c.otherMainSupport || evidence19 c

/-- 第1130条第4款的独立触发条件。 -/
@[legal_model]
def neglect (c : Facts) : Bool :=
  c.canSupport &&
    (c.hasSupportConditions && c.failsSupportDuty)

/-- 解释第22条：意愿、明确表示及表示原因均不可省略。 -/
@[legal_model]
def refusal22 (c : Facts) : Bool :=
  c.canSupport &&
    (c.hasSupportConditions &&
      (c.willingToSupport &&
        (c.deceasedFixedIncome &&
          (c.deceasedWorkAbility &&
            (c.expresslyDeclinesSupport &&
              c.refusalBecauseIncomeAndAbility)))))

/-- 并列输出各法源的规范强度，不设未经核定的优先级。 -/
@[legal_model]
def evaluate (c : Facts) : Norms :=
  { ordinarilyEqual := c.inScope
    mustCare :=
      c.inScope && (c.specialHardship && c.lacksWorkAbility)
    mustRecognize19 := c.inScope && evidence19 c
    mayMore := c.inScope && (mainSupport c || c.cohabits)
    mustReduceOrExclude1130 := c.inScope && neglect c
    mayUnequal := c.inScope && c.heirsAgreeUnequal
    ordinarilyUnaffected22 := c.inScope && refusal22 c
    mayReduceOrExclude23 :=
      c.inScope &&
        (c.canSupport &&
          (c.hasSupportConditions &&
            (c.failsSupportDuty &&
              (c.cohabits && c.deceasedNeedsSupport)))) }

/-- 第1130条第1款：一般均等原则。 -/
theorem ordinary_equal_iff (c : Facts) :
    (evaluate c).ordinarilyEqual = true ↔
      c.inScope = true := Iff.rfl

/-- 第1130条第2款：特殊困难与缺乏劳动能力须同时成立。 -/
theorem care_iff (c : Facts) :
    (evaluate c).mustCare = true ↔
      c.inScope = true ∧
      c.specialHardship = true ∧
      c.lacksWorkAbility = true := by
  simp [evaluate, Bool.and_eq_true]

/-- 解释第19条：充分条件触发应当认定的规范。 -/
theorem recognize19_iff (c : Facts) :
    (evaluate c).mustRecognize19 = true ↔
      c.inScope = true ∧
      (c.mainEconomicSource = true ∨
       c.mainLaborAssistance = true) := by
  simp [evaluate, evidence19, Bool.and_eq_true, Bool.or_eq_true]

/-- 第1130条第3款：主要扶养或共同生活触发多分许可。 -/
theorem more_iff (c : Facts) :
    (evaluate c).mayMore = true ↔
      c.inScope = true ∧
      (c.otherMainSupport = true ∨
       c.mainEconomicSource = true ∨
       c.mainLaborAssistance = true ∨
       c.cohabits = true) := by
  simp [evaluate, mainSupport, evidence19,
    Bool.and_eq_true, Bool.or_eq_true, or_assoc]

/-- 第1130条第4款：应当不分或者少分。 -/
theorem reduce1130_iff (c : Facts) :
    (evaluate c).mustReduceOrExclude1130 = true ↔
      c.inScope = true ∧
      c.canSupport = true ∧
      c.hasSupportConditions = true ∧
      c.failsSupportDuty = true := by
  simp [evaluate, neglect, Bool.and_eq_true]

/-- 第1130条第5款：协商同意触发不均等许可。 -/
theorem unequal_iff (c : Facts) :
    (evaluate c).mayUnequal = true ↔
      c.inScope = true ∧ c.heirsAgreeUnequal = true := by
  simp [evaluate, Bool.and_eq_true]

/-- 解释第22条：一般不应因此影响继承份额。 -/
theorem unaffected22_iff (c : Facts) :
    (evaluate c).ordinarilyUnaffected22 = true ↔
      c.inScope = true ∧
      c.canSupport = true ∧
      c.hasSupportConditions = true ∧
      c.willingToSupport = true ∧
      c.deceasedFixedIncome = true ∧
      c.deceasedWorkAbility = true ∧
      c.expresslyDeclinesSupport = true ∧
      c.refusalBecauseIncomeAndAbility = true := by
  simp [evaluate, refusal22, Bool.and_eq_true]

/-- 解释第23条：共同生活并不当然排除少分或不分。 -/
theorem reduce23_iff (c : Facts) :
    (evaluate c).mayReduceOrExclude23 = true ↔
      c.inScope = true ∧
      c.canSupport = true ∧
      c.hasSupportConditions = true ∧
      c.failsSupportDuty = true ∧
      c.cohabits = true ∧
      c.deceasedNeedsSupport = true := by
  simp [evaluate, Bool.and_eq_true]

/-- 专题适用域外不触发任何本模块规范。 -/
theorem outside_scope (c : Facts) :
    evaluate { c with inScope := false } = ({} : Norms) := rfl

/--
三项规范同时触发的精确条件。
不将可以多分、应当不分或少分、可以少分或不分
合并为单一裁量结果，也不预断其法学定性。
-/
theorem overlap_iff (c : Facts) :
    ((evaluate c).mayMore = true ∧
     (evaluate c).mustReduceOrExclude1130 = true ∧
     (evaluate c).mayReduceOrExclude23 = true) ↔
      c.inScope = true ∧
      c.canSupport = true ∧
      c.hasSupportConditions = true ∧
      c.failsSupportDuty = true ∧
      c.cohabits = true ∧
      c.deceasedNeedsSupport = true := by
  constructor
  · intro h
    exact (reduce23_iff c).mp h.2.2
  · intro h
    obtain ⟨hs, ha, hc, hf, hb, hn⟩ := h
    exact ⟨
      (more_iff c).mpr
        ⟨hs, Or.inr (Or.inr (Or.inr hb))⟩,
      (reduce1130_iff c).mpr ⟨hs, ha, hc, hf⟩,
      (reduce23_iff c).mpr ⟨hs, ha, hc, hf, hb, hn⟩⟩

@[legal_auxiliary "第1130条同顺序继承基准测试样本，不构成额外法律判断"]
private def baseline : Facts :=
  { inScope := true }

@[legal_auxiliary "第1130条不尽扶养义务测试样本，不构成额外法律判断"]
private def neglectCase : Facts :=
  { baseline with
    canSupport := true
    hasSupportConditions := true
    failsSupportDuty := true
    cohabits := true
    deceasedNeedsSupport := true }

@[legal_auxiliary "继承编解释（一）第22条拒绝扶养测试样本，不构成额外法律判断"]
private def refusalCase : Facts :=
  { baseline with
    canSupport := true
    hasSupportConditions := true
    willingToSupport := true
    deceasedFixedIncome := true
    deceasedWorkAbility := true
    expresslyDeclinesSupport := true
    refusalBecauseIncomeAndAbility := true }

/-- 第19条的两个充分条件均有效，但不能倒推其必要性。 -/
theorem recognition_boundaries :
    (evaluate { baseline with mainEconomicSource := true }).mustRecognize19 = true ∧
    (evaluate { baseline with mainEconomicSource := true }).mayMore = true ∧
    (evaluate { baseline with mainLaborAssistance := true }).mustRecognize19 = true ∧
    (evaluate { baseline with mainLaborAssistance := true }).mayMore = true ∧
    (evaluate { baseline with otherMainSupport := true }).mustRecognize19 = false ∧
    (evaluate { baseline with otherMainSupport := true }).mayMore = true := by
  decide

/-- 仅改变共同生活：解释第23条与多分许可改变，法条第4款不变。 -/
theorem cohabitation_boundary :
    (evaluate neglectCase).mayMore = true ∧
    (evaluate neglectCase).mustReduceOrExclude1130 = true ∧
    (evaluate neglectCase).mayReduceOrExclude23 = true ∧
    (evaluate { neglectCase with cohabits := false }).mayMore = false ∧
    (evaluate { neglectCase with cohabits := false }).mustReduceOrExclude1130 = true ∧
    (evaluate { neglectCase with cohabits := false }).mayReduceOrExclude23 = false := by
  decide

/-- 分别仅改变扶养能力或条件，两项减份规范均不再触发。 -/
theorem support_conditions_boundary :
    (evaluate { neglectCase with canSupport := false }).mustReduceOrExclude1130 = false ∧
    (evaluate { neglectCase with canSupport := false }).mayReduceOrExclude23 = false ∧
    (evaluate { neglectCase with canSupport := false }).mayMore = true ∧
    (evaluate { neglectCase with hasSupportConditions := false }).mustReduceOrExclude1130 = false ∧
    (evaluate { neglectCase with hasSupportConditions := false }).mayReduceOrExclude23 = false ∧
    (evaluate { neglectCase with hasSupportConditions := false }).mayMore = true := by
  decide

/-- 仅改变被继承人需要扶养的事实，保留两法源的触发差异。 -/
theorem need_boundary :
    (evaluate { neglectCase with deceasedNeedsSupport := false }).mayReduceOrExclude23 = false ∧
    (evaluate { neglectCase with deceasedNeedsSupport := false }).mustReduceOrExclude1130 = true ∧
    (evaluate { neglectCase with deceasedNeedsSupport := false }).mayMore = true := by
  decide

/-- 解释第22条任一必要条件缺失均不触发该规则。 -/
theorem refusal_boundary :
    (evaluate refusalCase).ordinarilyUnaffected22 = true ∧
    (evaluate { refusalCase with expresslyDeclinesSupport := false }).ordinarilyUnaffected22 = false ∧
    (evaluate { refusalCase with refusalBecauseIncomeAndAbility := false }).ordinarilyUnaffected22 = false ∧
    (evaluate { refusalCase with deceasedFixedIncome := false }).ordinarilyUnaffected22 = false ∧
    (evaluate { refusalCase with deceasedWorkAbility := false }).ordinarilyUnaffected22 = false ∧
    (evaluate { refusalCase with willingToSupport := false }).ordinarilyUnaffected22 = false ∧
    (evaluate { refusalCase with canSupport := false }).ordinarilyUnaffected22 = false ∧
    (evaluate { refusalCase with hasSupportConditions := false }).ordinarilyUnaffected22 = false := by
  decide

/-- 特殊困难与缺乏劳动能力均不可单独触发应当照顾。 -/
theorem hardship_boundary :
    (evaluate { baseline with specialHardship := true, lacksWorkAbility := true }).mustCare = true ∧
    (evaluate { baseline with specialHardship := true }).mustCare = false ∧
    (evaluate { baseline with lacksWorkAbility := true }).mustCare = false := by
  decide

/-- 协商同意产生不均等许可，不删除一般均等原则。 -/
theorem agreement_boundary :
    (evaluate baseline).mayUnequal = false ∧
    (evaluate { baseline with heirsAgreeUnequal := true }).mayUnequal = true ∧
    (evaluate { baseline with heirsAgreeUnequal := true }).ordinarilyEqual = true := by
  decide

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 1130 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def heirShareFactorsBinding :
    LegalModel ((Facts → Bool) × (Facts → Bool) × (Facts → Bool) × (Facts → Bool) × (Facts → Norms)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "1"⟩,
      "同一顺序继承人继承遗产的份额，一般应当均等。"⟩
    "第1130条五款并列确立一般均等、应当照顾、可以多分、应当不分或少分与协商不均等五项规则，并结合继承编解释（一）第19、22、23条识别扶养事实。"
    "仅并列输出各法源规范触发状态，不计算最终分配比例，不预设未核定优先关系。"
    (evidence19, mainSupport, neglect, refusal22, evaluate)
    (methods := [.literal, .systematic])
    (supporting := [
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "2"⟩,
        "对生活有特殊困难又缺乏劳动能力的继承人，分配遗产时，应当予以照顾。"⟩ "第1130条第2款强制照顾规范。",
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "3"⟩,
        "对被继承人尽了主要扶养义务或者与被继承人共同生活的继承人，分配遗产时，可以多分。"⟩ "第1130条第3款多分许可规范。",
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "4"⟩,
        "有扶养能力和有扶养条件的继承人，不尽扶养义务的，分配遗产时，应当不分或者少分。"⟩ "第1130条第4款不分或少分规范。",
      .related ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "5"⟩,
        "继承人协商同意的，也可以不均等。"⟩ "第1130条第5款协商不均等许可规范。"])
    (externalFacts := ["同顺序法定继承适用域及各项扶养、困难、共同生活、协商同意事实。"])

/-- 《民法典》第 1130 条五款（遗产份额分配因素）的规范要素。 -/
@[legal_model, legal_non_action]
inductive Art1130NormClause where
  | sameOrderHeirs
  | inheritanceShareSubject
  | ordinarilyEqualDuty
  | hardshipAndNoWorkCond
  | p2DistributionTiming
  | mustCareDuty
  | mainSupportOrCohabitCond
  | p3DistributionTiming
  | mayMorePermission
  | capableHeirActor
  | failsSupportCond
  | p4DistributionTiming
  | mustReduceOrExcludeDuty
  | heirsAgreementCond
  | mayUnequalPermission
  deriving DecidableEq, Repr

@[legal_model] def art1130p1Clauses : LegalModel (List Art1130NormClause) :=
  heirShareFactorsBinding.withExpected
    [.sameOrderHeirs, .inheritanceShareSubject, .ordinarilyEqualDuty]
    "第1130条第1款规定同一顺序继承人继承遗产的份额一般应当均等。"
    "对应全国库第1130条第1款记录。"

@[legal_model] def art1130p1Mapping : EnumerationMapping art1130p1Clauses :=
  art1130p1Clauses.mapAtoms
    [("同一顺序继承人", .sameOrderHeirs),
     ("继承遗产的份额", .inheritanceShareSubject),
     ("一般应当均等", .ordinarilyEqualDuty)]

@[norm_projection] def art1130p1Projection : EnumerationProjection art1130p1Clauses :=
  art1130p1Mapping.statement .duty "同一顺序继承人"
    (decode := fun text => do
      let core ← art1130p1Mapping.decodeChain ["继承遗产的份额"] text
      let actor ← art1130p1Mapping.decode "同一顺序继承人"
      return actor ++ core)
    (variants := [(fun t => t.replace "一般应当均等" "绝对禁止调整", none)])
    (wrongActors := ["不同顺序继承人"])

@[legal_model] def art1130p2Clauses : LegalModel (List Art1130NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "2"⟩,
      "对生活有特殊困难又缺乏劳动能力的继承人，分配遗产时，应当予以照顾。"⟩
    "第1130条第2款规定分配遗产时对生活有特殊困难又缺乏劳动能力的继承人应当予以照顾。"
    "对应全国库第1130条第2款记录。"
    [.hardshipAndNoWorkCond, .p2DistributionTiming, .mustCareDuty]

@[legal_model] def art1130p2Mapping : EnumerationMapping art1130p2Clauses :=
  art1130p2Clauses.mapAtoms
    [("对生活有特殊困难又缺乏劳动能力的继承人", .hardshipAndNoWorkCond),
     ("分配遗产时", .p2DistributionTiming),
     ("应当予以照顾", .mustCareDuty)]

@[norm_projection] def art1130p2Projection : EnumerationProjection art1130p2Clauses :=
  art1130p2Mapping.statement .duty "分配遗产的继承人"
    (prerequisites := ["对生活有特殊困难又缺乏劳动能力的继承人"])
    (proceduralTiming := some "分配遗产时")
    (decode := fun text => do
      let core ← art1130p2Mapping.decode text
      let cond ← art1130p2Mapping.decode "对生活有特殊困难又缺乏劳动能力的继承人"
      let whenC ← art1130p2Mapping.decode "分配遗产时"
      return cond ++ whenC ++ core)
    (variants := [(fun t => t.replace "予以照顾" "排除继承", none)])
    (wrongActors := ["债权人"])

@[legal_model] def art1130p3Clauses : LegalModel (List Art1130NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "3"⟩,
      "对被继承人尽了主要扶养义务或者与被继承人共同生活的继承人，分配遗产时，可以多分。"⟩
    "第1130条第3款规定对尽主要扶养义务或共同生活的继承人分配遗产时可以多分。"
    "对应全国库第1130条第3款记录。"
    [.mainSupportOrCohabitCond, .p3DistributionTiming, .mayMorePermission]

@[legal_model] def art1130p3Mapping : EnumerationMapping art1130p3Clauses :=
  art1130p3Clauses.mapAtoms
    [("对被继承人尽了主要扶养义务或者与被继承人共同生活的继承人", .mainSupportOrCohabitCond),
     ("分配遗产时", .p3DistributionTiming),
     ("可以多分", .mayMorePermission)]

@[norm_projection] def art1130p3Projection : EnumerationProjection art1130p3Clauses :=
  art1130p3Mapping.statement .permission "分配遗产的继承人"
    (prerequisites := ["对被继承人尽了主要扶养义务或者与被继承人共同生活的继承人"])
    (proceduralTiming := some "分配遗产时")
    (decode := fun text => do
      let core ← art1130p3Mapping.decode text
      let cond ← art1130p3Mapping.decode "对被继承人尽了主要扶养义务或者与被继承人共同生活的继承人"
      let whenC ← art1130p3Mapping.decode "分配遗产时"
      return cond ++ whenC ++ core)
    (variants := [(fun t => t.replace "可以多分" "应当少分", none)])
    (wrongActors := ["债权人"])

@[legal_model] def art1130p4Clauses : LegalModel (List Art1130NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "4"⟩,
      "有扶养能力和有扶养条件的继承人，不尽扶养义务的，分配遗产时，应当不分或者少分。"⟩
    "第1130条第4款规定有扶养能力和条件却不尽扶养义务的继承人分配遗产时应当不分或者少分。"
    "对应全国库第1130条第4款记录。"
    [.capableHeirActor, .failsSupportCond, .p4DistributionTiming, .mustReduceOrExcludeDuty]

@[legal_model] def art1130p4Mapping : EnumerationMapping art1130p4Clauses :=
  art1130p4Clauses.mapAtoms
    [("有扶养能力和有扶养条件的继承人", .capableHeirActor),
     ("不尽扶养义务的", .failsSupportCond),
     ("分配遗产时", .p4DistributionTiming),
     ("应当不分或者少分", .mustReduceOrExcludeDuty)]

@[norm_projection] def art1130p4Projection : EnumerationProjection art1130p4Clauses :=
  art1130p4Mapping.statement .duty "有扶养能力和有扶养条件的继承人"
    (prerequisites := ["不尽扶养义务"])
    (proceduralTiming := some "分配遗产时")
    (decode := fun text => do
      let core ← art1130p4Mapping.decode text
      let actor ← art1130p4Mapping.decode "有扶养能力和有扶养条件的继承人"
      let cond ← art1130p4Mapping.decode "不尽扶养义务的"
      let whenC ← art1130p4Mapping.decode "分配遗产时"
      return actor ++ cond ++ whenC ++ core)
    (variants := [(fun t => t.replace "不分或者少分" "强制多分", none)])
    (wrongActors := ["无扶养能力的继承人"])

@[legal_model] def art1130p5Clauses : LegalModel (List Art1130NormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1130, "5"⟩,
      "继承人协商同意的，也可以不均等。"⟩
    "第1130条第5款规定继承人协商同意的也可以不均等分配遗产。"
    "对应全国库第1130条第5款记录。"
    [.heirsAgreementCond, .mayUnequalPermission]

@[legal_model] def art1130p5Mapping : EnumerationMapping art1130p5Clauses :=
  art1130p5Clauses.mapAtoms
    [("继承人协商同意的", .heirsAgreementCond),
     ("也可以不均等", .mayUnequalPermission)]

@[norm_projection] def art1130p5Projection : EnumerationProjection art1130p5Clauses :=
  art1130p5Mapping.statement .permission "继承人"
    (prerequisites := ["继承人协商同意"])
    (decode := fun text => do
      let core ← art1130p5Mapping.decode text
      let cond ← art1130p5Mapping.decode "继承人协商同意的"
      return cond ++ core)
    (variants := [(fun t => t.replace "不均等" "剥夺遗嘱权", none)])
    (wrongActors := ["债权人"])

end CnLaw.Semantics.HeirShareFactors
