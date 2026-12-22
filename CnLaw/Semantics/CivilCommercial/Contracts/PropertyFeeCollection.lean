import Init
import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-! 《民法典》第 944 条（2021-01-01 起），corpus/civil_code_contracts.md。
只核验拒付理由、约定的逾期欠费和催告阶段。其他抗辩及程序资格另核。 -/
namespace CnLaw.Semantics.PropertyFeeCollection

@[legal_auxiliary "物业费拒付理由分类载体：含法定排除理由与保留审查的其他理由"]
inductive Ground where
  | nonReceipt | noNeed | otherOrMixed
  deriving DecidableEq, Repr

@[legal_auxiliary "第944条第1款物业费拒付抗辩核验结果载体"]
inductive Objection where
  | cannotRefuseOnThisGround | review
  deriving DecidableEq, Repr

/-- Compliance covers both the agreement and applicable regulations. -/
@[legal_model]
def objection (compliant : Option Bool) (soleGround : Option Ground) : Objection :=
  match compliant, soleGround with
  | some true, some .nonReceipt | some true, some .noNeed => .cannotRefuseOnThisGround
  | _, _ => .review

@[legal_auxiliary "第944条第2款催告与合理期限程序阶段载体"]
inductive Stage where
  | beforeDemand | withinReasonablePeriod | periodExpired
  deriving DecidableEq, Repr

@[legal_auxiliary "第944条第2款物业费催收路径核验结果载体"]
inductive Route where
  | noCurrentArrears | demand | awaitDeadline | suitOrArbitration | review
  deriving DecidableEq, Repr

/-- Arrears are verified, overdue and in breach of contract, net of payments.
A known running or expired period presupposes a valid demand. -/
@[legal_model]
def route (arrearsFen : Option Nat) (stage : Option Stage) : Route :=
  match arrearsFen with
  | none => .review
  | some 0 => .noCurrentArrears
  | some (_ + 1) =>
    match stage with
    | none => .review
    | some .beforeDemand => .demand
    | some .withinReasonablePeriod => .awaitDeadline
    | some .periodExpired => .suitOrArbitration

@[legal_model, legal_non_action]
inductive Utility where
  | power | water | heat | gas
  deriving DecidableEq, Repr

/-- Only discontinuation by the property service provider to collect fees. -/
@[legal_model]
def cutoffAllowed (_route : Route) (_service : Utility) : Bool := false

theorem sole_ground_iff (c g) :
    objection c g = .cannotRefuseOnThisGround ↔
      c = some true ∧ (g = some .nonReceipt ∨ g = some .noNeed) := by
  cases c with
  | none => simp [objection]
  | some c =>
    cases c <;> cases g with
    | none => decide
    | some g => cases g <;> decide

theorem missing_service (g) : objection none g = .review := rfl

theorem escalation_iff (a s) :
    route a s = .suitOrArbitration ↔
      (∃ n, a = some (n + 1)) ∧ s = some .periodExpired := by
  cases a with
  | none => simp [route]
  | some a =>
    cases a with
    | zero => simp [route]
    | succ n =>
      cases s with
      | none => simp [route]
      | some s => cases s <;> simp [route]

theorem unpaid_timeline (n : Nat) :
    route (some (n + 1)) (some .beforeDemand) = .demand ∧
    route (some (n + 1)) (some .withinReasonablePeriod) = .awaitDeadline ∧
    route (some (n + 1)) (some .periodExpired) = .suitOrArbitration ∧
    route (some (n + 1)) none = .review := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem paid_in_full (s) : route (some 0) s = .noCurrentArrears := rfl

theorem unknown_arrears (s) : route none s = .review := rfl

theorem cutoff_never_authorized (a s u) : cutoffAllowed (route a s) u = false := rfl

theorem one_fen_examples :
    route (some 1) (some .periodExpired) = .suitOrArbitration ∧
    route (some 0) (some .periodExpired) = .noCurrentArrears ∧
    objection (some true) (some .noNeed) = .cannotRefuseOnThisGround ∧
    objection (some true) (some .otherOrMixed) = .review := by decide

@[legal_auxiliary "演示输出入口"]
def demoOutput : IO Unit := do
  let r := route (some 1) (some .periodExpired)
  IO.println s!"《民法典》第944条：期限届满欠1分 {repr r}，可停水催费 {cutoffAllowed r .water}"

/-! ## NormVerify 类型化法条锚定与投影 -/

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive PropertyFeeNormClause where
  | art944p1PayDuty
  | art944p1RefusalCond
  | art944p1RefusalBar
  | art944p2DemandCond
  | art944p2DemandPerm
  | art944p2SuitCond
  | art944p2SuitPerm
  | art944p3NoCutoff
  deriving DecidableEq, Repr

@[legal_model]
def art944P1PayRuleModel : LegalModel (Option Nat → Option Stage → Route) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 944, "1"⟩,
      "业主应当按照约定向物业服务人支付物业费。"⟩
    "第944条第1款第1句规定业主应当按照约定向物业服务人支付物业费。"
    "对应本模块 route。"
    route

@[legal_model]
def art944P1RefusalRuleModel : LegalModel (Option Bool → Option Ground → Objection) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 944, "1"⟩,
      "物业服务人已经按照约定和有关规定提供服务的，业主不得以未接受或者无需接受相关物业服务为由拒绝支付物业费。"⟩
    "第944条第1款第2句规定物业服务人依约依规提供服务时业主不得以未接受或无需接受服务为由拒付物业费。"
    "对应本模块 objection。"
    objection

@[legal_model]
def art944P2DemandRuleModel : LegalModel (Option Nat → Option Stage → Route) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 944, "2"⟩,
      "业主违反约定逾期不支付物业费的，物业服务人可以催告其在合理期限内支付；"⟩
    "第944条第2款前段规定业主违约逾期不支付物业费时物业服务人可以催告其在合理期限内支付。"
    "对应本模块 route 催告阶段。"
    route

@[legal_model]
def art944P2SuitRuleModel : LegalModel (Option Nat → Option Stage → Route) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 944, "2"⟩,
      "合理期限届满仍不支付的，物业服务人可以提起诉讼或者申请仲裁。"⟩
    "第944条第2款后段规定合理期限届满仍不支付时物业服务人可以提起诉讼或者申请仲裁。"
    "对应本模块 route 诉讼或仲裁阶段。"
    route

@[legal_model]
def art944P3RuleModel : LegalModel (Route → Utility → Bool) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 944, "3"⟩,
      "物业服务人不得采取停止供电、供水、供热、供燃气等方式催交物业费。"⟩
    "第944条第3款禁止物业服务人采取停止供电、供水、供热、供燃气等方式催交物业费。"
    "对应本模块 cutoffAllowed。"
    cutoffAllowed

@[legal_model]
def art944P3UtilityModel : LegalModel (List Utility) :=
  art944P3RuleModel.withExpected [.power, .water, .heat, .gas]
    "第944条第3款列举禁止用于催交物业费的四类公用事业：供电、供水、供热、供燃气。"
    "对应 Utility 枚举的法定列举范围。"

@[legal_model]
def art944P3UtilityMapping : EnumerationMapping art944P3UtilityModel :=
  art944P3UtilityModel.mapAtoms
    [("供电", .power),
     ("供水", .water),
     ("供热", .heat),
     ("供燃气", .gas)]

@[legal_model]
def art944P1PayClauses : LegalModel (List PropertyFeeNormClause) :=
  art944P1PayRuleModel.withExpected [.art944p1PayDuty]
    "第944条第1款第1句按约支付物业费义务条款。"
    "对应全国库第944条第1款第1条义务记录。"

@[legal_model]
def art944P1PayMapping : EnumerationMapping art944P1PayClauses :=
  art944P1PayClauses.mapSingle "业主应当按照约定向物业服务人支付物业费"

@[norm_projection]
def art944P1PayProjection : EnumerationProjection art944P1PayClauses :=
  art944P1PayMapping.statement .duty "业主"
    (decode := art944P1PayMapping.decodeWrapped "业主应当" "")
    (variants := [(fun t => t.replace "支付物业费" "免付物业费", none)])
    (wrongActors := ["物业服务人"])

@[legal_model]
def art944P1RefusalClauses : LegalModel (List PropertyFeeNormClause) :=
  art944P1RefusalRuleModel.withExpected [.art944p1RefusalCond, .art944p1RefusalBar]
    "第944条第1款第2句禁止以未接受或无需接受服务为由拒付物业费条款。"
    "对应全国库第944条第1款第2条禁止记录。"

@[legal_model]
def art944P1RefusalMapping : EnumerationMapping art944P1RefusalClauses :=
  art944P1RefusalClauses.mapAtoms
    [("物业服务人已经按照约定和有关规定提供服务的", .art944p1RefusalCond),
     ("业主不得以未接受或者无需接受相关物业服务为由拒绝支付物业费", .art944p1RefusalBar)]

@[norm_projection]
def art944P1RefusalProjection : EnumerationProjection art944P1RefusalClauses :=
  art944P1RefusalMapping.statement .prohibition "业主"
    (prerequisites := ["物业服务人已经按照约定和有关规定提供服务"])
    (decode := fun text => do
      let core ← art944P1RefusalMapping.decodeWrapped "业主" "" text
      let cond ← art944P1RefusalMapping.decode "物业服务人已经按照约定和有关规定提供服务的"
      return cond ++ core)
    (variants := [(fun t => t.replace "不得以" "可以以", none)])
    (wrongActors := ["物业服务人"])

@[legal_model]
def art944P2DemandClauses : LegalModel (List PropertyFeeNormClause) :=
  art944P2DemandRuleModel.withExpected [.art944p2DemandCond, .art944p2DemandPerm]
    "第944条第2款前段催告在合理期限内支付物业费条款。"
    "对应全国库第944条第2款第1条许可记录。"

@[legal_model]
def art944P2DemandMapping : EnumerationMapping art944P2DemandClauses :=
  art944P2DemandClauses.mapAtoms
    [("业主违反约定逾期不支付物业费的", .art944p2DemandCond),
     ("物业服务人可以催告其在合理期限内支付", .art944p2DemandPerm)]

@[norm_projection]
def art944P2DemandProjection : EnumerationProjection art944P2DemandClauses :=
  art944P2DemandMapping.statement .permission "物业服务人"
    (prerequisites := ["业主违反约定逾期不支付物业费"])
    (proceduralTiming := some "逾期不支付时")
    (decode := fun text => do
      let core ← art944P2DemandMapping.decodeExact
        "催告业主在合理期限内支付物业费" "物业服务人可以催告其在合理期限内支付" text
      let cond ← art944P2DemandMapping.decode "业主违反约定逾期不支付物业费的"
      return cond ++ core)
    (variants := [(fun t => t.replace "合理期限内支付" "立即强制停水停电", none)])
    (wrongActors := ["业主"])

@[legal_model]
def art944P2SuitClauses : LegalModel (List PropertyFeeNormClause) :=
  art944P2SuitRuleModel.withExpected [.art944p2SuitCond, .art944p2SuitPerm]
    "第944条第2款后段合理期限届满提起诉讼或申请仲裁条款。"
    "对应全国库第944条第2款第2条许可记录。"

@[legal_model]
def art944P2SuitMapping : EnumerationMapping art944P2SuitClauses :=
  art944P2SuitClauses.mapAtoms
    [("合理期限届满仍不支付的", .art944p2SuitCond),
     ("物业服务人可以提起诉讼或者申请仲裁", .art944p2SuitPerm)]

@[norm_projection]
def art944P2SuitProjection : EnumerationProjection art944P2SuitClauses :=
  art944P2SuitMapping.statement .permission "物业服务人"
    (prerequisites := ["合理期限届满仍不支付物业费"])
    (proceduralTiming := some "合理期限届满后")
    (decode := fun text => do
      let core ← art944P2SuitMapping.decodeWrapped "物业服务人可以" "" text
      let cond ← art944P2SuitMapping.decode "合理期限届满仍不支付的"
      return cond ++ core)
    (variants := [(fun t => t.replace "提起诉讼或者申请仲裁" "强行扣押业主房屋", none)])
    (wrongActors := ["业主"])

@[legal_model]
def art944P3Clauses : LegalModel (List PropertyFeeNormClause) :=
  art944P3RuleModel.withExpected [.art944p3NoCutoff]
    "第944条第3款禁止停止供电供水供热供燃气催交物业费条款。"
    "对应全国库第944条第3款禁止记录。"

@[legal_model]
def art944P3Mapping : EnumerationMapping art944P3Clauses :=
  art944P3Clauses.mapSingle "物业服务人不得采取停止供电、供水、供热、供燃气等方式催交物业费"

@[norm_projection]
def art944P3Projection : EnumerationProjection art944P3Clauses :=
  art944P3Mapping.statement .prohibition "物业服务人"
    (decode := art944P3Mapping.decodeWrapped "物业服务人" "")
    (variants := [(fun t => t.replace "不得采取" "可以采取", none)])
    (wrongActors := ["业主"])

end CnLaw.Semantics.PropertyFeeCollection
