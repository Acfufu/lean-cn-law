import CnLaw.Semantics.Constitutional.EthnicRegionalAutonomy.AutonomyGovernanceEconomy
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国民族区域自治法》第33、34条　财政措施的授权与手续

2001-02-28 修正施行。https://xzfy.moj.gov.cn/c/2021-01-06/487588.shtml
每次只查自治机关的一件措施。手续证据须对应本件，不能跨件借用。
-/

namespace CnLaw.Semantics.EthnicRegionalAutonomy.FiscalMeasures

open CnLaw CnLaw.Organization CnLaw.LegalModel
open CnLaw.Semantics.Constitutional.DeputiesAndRegionalAutonomy.AutonomyGovernanceEconomy
open CnLaw.Semantics.Shared.ActionVocabulary

/-- 第33条规定的文件形式。 -/
@[legal_model, legal_non_action] inductive Instrument where
  | supplementaryRules
  | specificMeasures
  deriving DecidableEq, Repr

/-- 第34条的税收优惠种类。 -/
@[legal_model, legal_non_action] inductive Relief where
  | reduction
  | exemption
  deriving DecidableEq, Repr

@[legal_model] def instruments : LegalModel (List Instrument) :=
  LegalModel.literal (.inEdition ⟨"cn_02_009", "2001-02-28"⟩ (.ordinary 33) "1"
    "民族自治地方的自治机关对本地方的各项开支标准、定员、定额，根据国家规定的原则，结合本地方的实际情况，可以制定补充规定和具体办法。")
    "授权涉及补充规定和具体办法两种形式。" "限本地方的各项开支标准、定员、定额。"
    [.supplementaryRules, .specificMeasures]

/-- 抽取记录将主体和部分条件另列。首项补回这些固定文字，次项保留连接词。
单独剩下首项时只解出该项，让核验器报告列举不全。 -/
@[legal_auxiliary "把两项列举的抽取字段还原为原文词组，供两个许可投影共用"]
private def decodePair {α : Type} {model : LegalModel (List α)}
    (mapping : EnumerationMapping model) (pre sep text : String) : Option (List α) :=
  mapping.decodeWrappedParts sep [(pre, ""), (sep, "")] text <|>
    mapping.decodeWrapped pre "" text

@[legal_model] def instrumentsMap : EnumerationMapping instruments :=
  instruments.mapAtoms
    [("民族自治地方的自治机关对本地方的各项开支标准、定员、定额，根据国家规定的原则，结合本地方的实际情况，可以制定补充规定", .supplementaryRules),
     ("和具体办法", .specificMeasures)]

@[norm_projection] def spendingPermission : EnumerationProjection instruments :=
  instrumentsMap.statement .permission "民族自治地方的自治机关"
    (decode := decodePair instrumentsMap
      "民族自治地方的自治机关对本地方的各项开支标准、定员、定额，根据国家规定的原则，结合本地方的实际情况，可以" "和")
    (prerequisites := ["根据国家规定的原则", "结合本地方的实际情况"])
    (territorialScope := some "对本地方的各项开支标准、定员、定额")
    (wrongActors := ["国务院"])
    (variants := [(fun s => s.replace "和具体办法" "", some false)])

@[legal_model] def reliefKinds : LegalModel (List Relief) :=
  LegalModel.literal (.inEdition ⟨"cn_02_009", "2001-02-28"⟩ (.ordinary 34) "1"
    "民族自治地方的自治机关在执行国家税法的时候，除应由国家统一审批的减免税收项目以外，对属于地方财政收入的某些需要从税收上加以照顾和鼓励的，可以实行减税或者免税。")
    "减税与免税是可选的优惠种类。" "不决定是否实际给予优惠或优惠幅度。"
    [.reduction, .exemption]

@[legal_model] def reliefMap : EnumerationMapping reliefKinds :=
  reliefKinds.mapAtoms
    [("民族自治地方的自治机关在执行国家税法的时候，除应由国家统一审批的减免税收项目以外，对属于地方财政收入的某些需要从税收上加以照顾和鼓励的，可以实行减税", .reduction),
     ("或者免税", .exemption)]

@[norm_projection] def taxPermission : EnumerationProjection reliefKinds :=
  reliefMap.statement .permission "民族自治地方的自治机关"
    (decode := decodePair reliefMap
      "民族自治地方的自治机关在执行国家税法的时候，除应由国家统一审批的减免税收项目以外，" "或者")
    (prerequisites := ["在执行国家税法的时候"])
    (exceptions := ["应由国家统一审批的减免税收项目除外"])
    (territorialScope := some "属于地方财政收入的某些需要从税收上加以照顾和鼓励的")
    (wrongActors := ["省人民政府"])
    (variants := [(fun s => s.replace "或者免税" "", some false),
                  (fun s => s.replace "可以" "应当", none)])

@[legal_model] def regionalFiling : LegalModel (List Action) :=
  LegalModel.literal (.inEdition ⟨"cn_02_009", "2001-02-28"⟩ (.ordinary 33) "1"
    "自治区制定的补充规定和具体办法，报国务院备案；")
    "自治区制定的补充规定和具体办法报国务院备案。" "仅核本条明列手续。" [.file]

@[legal_model] def regionalFilingMap : EnumerationMapping regionalFiling :=
  EnumerationMapping.single regionalFiling "自治区制定的补充规定和具体办法，报国务院备案"

@[norm_projection] def regionalFilingProjection : EnumerationProjection regionalFiling :=
  regionalFilingMap.statement .procedure "自治区"
    (decode := regionalFilingMap.decodeStripped "制定的补充规定和具体办法" ""
      "自治区制定的补充规定和具体办法，" "")
    (wrongActors := ["自治县"])
    (variants := [(fun s => s.replace "报国务院备案" "报国务院批准", none)])

@[legal_model] def lowerSpending : LegalModel (List Action) :=
  LegalModel.literal (.inEdition ⟨"cn_02_009", "2001-02-28"⟩ (.ordinary 33) "1"
    "自治州、自治县制定的补充规定和具体办法，须报省、自治区、直辖市人民政府批准。")
    "自治州、自治县制定的补充规定和具体办法须报省、自治区、直辖市人民政府批准。" "仅核本条明列手续。" [.approve]

@[legal_model] def lowerSpendingMap : EnumerationMapping lowerSpending :=
  EnumerationMapping.single lowerSpending "自治州、自治县制定的补充规定和具体办法，须报省、自治区、直辖市人民政府批准"

@[norm_projection] def lowerSpendingProjection : EnumerationProjection lowerSpending :=
  lowerSpendingMap.statement .procedure "自治州、自治县"
    (decode := lowerSpendingMap.decodeStripped "制定的补充规定和具体办法" ""
      "自治州、自治县制定的补充规定和具体办法，" "")
    (wrongActors := ["自治区"])
    (variants := [(fun s => s.replace "须报省、自治区、直辖市人民政府批准" "报国务院备案", none)])

@[legal_model] def lowerTax : LegalModel (List Action) :=
  LegalModel.literal (.inEdition ⟨"cn_02_009", "2001-02-28"⟩ (.ordinary 34) "1"
    "自治州、自治县决定减税或者免税，须报省、自治区、直辖市人民政府批准。")
    "自治州、自治县决定减税或者免税须报省、自治区、直辖市人民政府批准。" "仅核本条明列手续。" [.approve]

@[legal_model] def lowerTaxMap : EnumerationMapping lowerTax :=
  EnumerationMapping.single lowerTax "自治州、自治县决定减税或者免税，须报省、自治区、直辖市人民政府批准"

@[norm_projection] def lowerTaxProjection : EnumerationProjection lowerTax :=
  lowerTaxMap.statement .procedure "自治州、自治县"
    (decode := lowerTaxMap.decodeStripped "决定减税或者免税" ""
      "自治州、自治县决定减税或者免税，" "")
    (wrongActors := ["自治区"])
    (variants := [(fun s => s.replace "须报省、自治区、直辖市人民政府批准" "须报省、自治区、直辖市人民政府备案", none)])

/-- 同一件措施的手续证据。未查到材料时须区分待核与已证实没有办理。 -/
@[legal_model] structure Evidence where
  filedWithStateCouncil : FactStatus
  approvedByProvincialGov : FactStatus
  deriving DecidableEq, Repr

/-- 核实全部明列手续。空表仅表示本条未另列手续。 -/
@[legal_model] def Evidence.check (e : Evidence) (steps : List Action) : FactStatus :=
  FactStatus.all (steps.map fun
    | .file => e.filedWithStateCouncil
    | .approve => e.approvedByProvincialGov
    | _ => .undetermined)

/-- 可选范围仅在条件齐备时给出，待核与明确排除分开。 -/
@[legal_model, legal_non_action] inductive Options (α : Type) where
  | available (choices : List α)
  | pending
  | excluded
  deriving DecidableEq, Repr

@[legal_model] def classify {α : Type} (choices : List α) : FactStatus → Options α
  | .established => .available choices
  | .negated => .excluded
  | .undetermined => .pending

/-- 实质授权与本件手续分别取证。 -/
@[legal_model] structure Review (α : Type) where
  outcome : Options α
  authority : FactStatus
  procedure : List Action
  deriving DecidableEq, Repr

@[legal_model] def review {α : Type} (choices : List α) (authority : FactStatus)
    (steps : List Action) (e : Evidence) : Review α :=
  ⟨classify choices (authority.and (e.check steps)), authority, steps⟩

@[legal_model] def spending : LegalModel (FiscalTier → FactStatus → FactStatus → Evidence → Review Instrument) :=
  LegalModel.literal art33SpendingStandards.reading.source
    "两项实质条件共同限定制定权。自治区报国务院备案，州县须报省级政府批准。"
    "仅核自治机关制定本地方开支标准、定员、定额的补充规定和具体办法。"
    (fun t principles localFit =>
      review instruments.expected (principles.and localFit)
        (match t with
        | .autonomousRegion => regionalFiling.expected
        | _ => lowerSpending.expected))
    (externalFacts := ["层级、国家规定的原则与本地实际的符合情况及本件报备或批准证据。"])

@[legal_model] structure TaxCase where
  tier : FiscalTier
  executingNationalTaxLaw : FactStatus
  nationalReservation : FactStatus
  localRevenue : FactStatus
  needsPreference : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def tax : LegalModel (TaxCase → Evidence → Review Relief) :=
  LegalModel.literal art34LocalTaxExemption.reading.source
    "国家统一审批项目排除地方授权。执行国家税法时，地方财政收入中确需照顾鼓励者可减税或免税。"
    "州县决定须报省级政府批准。手续按拟查措施列出，不推断已作决定或其他税法要求。"
    (fun f =>
      review reliefKinds.expected ((f.executingNationalTaxLaw.and f.nationalReservation.not).and
        (f.localRevenue.and f.needsPreference))
        (match f.tier with
        | .autonomousRegion => []
        | _ => lowerTax.expected))
    (externalFacts := ["层级、执行国家税法、统一审批范围、地方收入归属、照顾鼓励需要及本件批准证据。"])

/-- 第33条对任意手续证据保留旧判定器的全部三态，并锁定两类文件和手续。 -/
theorem spending_review (t : FiscalTier) (p l : FactStatus) (e : Evidence) :
    let r := spending.expected t p l e
    r.authority = p.and l ∧
    r.procedure = (if t = .autonomousRegion then [.file] else [.approve]) ∧
    r.outcome =
      match art33SpendingStandards.expected t p l e.filedWithStateCouncil e.approvedByProvincialGov with
      | .established => .available [.supplementaryRules, .specificMeasures]
      | .negated => .excluded
      | .undetermined => .pending := by
  cases t <;>
    simp [LegalModel.literal, spending, regionalFiling, lowerSpending, review, Evidence.check, FactStatus.all,
      FactStatus.and_established, art33SpendingStandards, instruments] <;> rfl

/-- 第34条以任意收入、照顾需要、执行语境和保留状态核实两种选择及全部程序。 -/
theorem tax_review (f : TaxCase) (e : Evidence) :
    let r := tax.expected f e
    r.authority = (f.executingNationalTaxLaw.and f.nationalReservation.not).and
      (f.localRevenue.and f.needsPreference) ∧
    r.procedure = (if f.tier = .autonomousRegion then [] else [.approve]) ∧
    r.outcome =
      match (f.executingNationalTaxLaw.and f.nationalReservation.not).and
        ((f.localRevenue.and f.needsPreference).and
          (if f.tier = .autonomousRegion then .established else e.approvedByProvincialGov)) with
      | .established => .available [.reduction, .exemption]
      | .negated => .excluded
      | .undetermined => .pending := by
  have assoc (a b c : FactStatus) : (a.and b).and c = a.and (b.and c) := by
    cases a <;> cases b <;> cases c <;> decide
  rcases f with ⟨t, x, n, l, w⟩
  cases t <;>
    simp [LegalModel.literal, tax, lowerTax, review, Evidence.check, FactStatus.all,
      FactStatus.and_established, reliefKinds, assoc] <;> rfl

/-- 第34条执行语境已证实且统一审批范围已查清时，逐态回到既有模型。 -/
theorem tax_known (f : Art34TaxFacts) (filed : FactStatus) :
    (tax.expected ⟨f.tier, .established, FactStatus.ofBool f.reservedForNationalUnifiedApproval,
        f.belongsToLocalFiscalRevenue, f.warrantsTaxPreference⟩
        ⟨filed, f.approvedByProvincialGov⟩).outcome =
      classify [.reduction, .exemption] (art34LocalTaxExemption.expected f) := by
  rcases f with ⟨t, n, l, w, a⟩
  cases t <;> cases n <;>
    simp [LegalModel.literal, tax, lowerTax, review, Evidence.check, FactStatus.all, reliefKinds,
      art34LocalTaxExemption, FactStatus.ofBool, FactStatus.not, FactStatus.and_established,
      FactStatus.established_and, FactStatus.negated_and]

/-- 第34条统一审批范围待核时，省级批准不能消除疑问。
州县已明确缺少批准则本件手续不足，即便此时实质授权仍待核。 -/
theorem reservation_pending (t : FiscalTier) (e : Evidence) :
    let r := tax.expected ⟨t, .established, .undetermined, .established, .established⟩ e
    r.authority = .undetermined ∧
    r.outcome = (if t ≠ .autonomousRegion ∧ e.approvedByProvincialGov = .negated
      then .excluded else .pending) := by
  rcases e with ⟨filed, approval⟩
  cases t <;> cases approval <;> constructor <;> rfl

/-- 第34条国家统一审批项目不能凭地方手续进入可选范围。 -/
theorem national_reservation (t : FiscalTier) (x l w : FactStatus) (e : Evidence) :
    (tax.expected ⟨t, x, .established, l, w⟩ e).outcome = .excluded := by
  cases x <;> rfl

/-- 自治区有省级批准而国务院备案待核，不能据此通过第33条。 -/
example : (spending.expected .autonomousRegion .established .established
    ⟨.undetermined, .established⟩).outcome = .pending := by decide

/-- 自治县仅有备案且批准确定缺失。 -/
example : (spending.expected .autonomousCounty .established .established
    ⟨.established, .negated⟩).outcome = .excluded := by decide

/-- 自治州已获批准，执行国家税法的语境尚未查清。 -/
example : (tax.expected ⟨.autonomousPrefecture, .undetermined, .negated, .established, .established⟩
    ⟨.negated, .established⟩).outcome = .pending := by decide

/-- 自治区本条要件齐备，两种优惠均进入选择范围。 -/
example : (tax.expected ⟨.autonomousRegion, .established, .negated, .established, .established⟩
    ⟨.negated, .negated⟩).outcome = .available [.reduction, .exemption] := by decide

/-- 同一自治县的本件批准已核实，仅改变国家统一审批范围的认定。 -/
example :
    let result := fun reserved =>
      (tax.expected ⟨.autonomousCounty, .established, reserved, .established, .established⟩
        ⟨.undetermined, .established⟩).outcome
    result .negated = .available [.reduction, .exemption] ∧
    result .undetermined = .pending ∧ result .established = .excluded := by decide

end CnLaw.Semantics.EthnicRegionalAutonomy.FiscalMeasures
