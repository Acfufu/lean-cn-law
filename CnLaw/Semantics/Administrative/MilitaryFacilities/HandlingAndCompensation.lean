import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国军事设施保护法》第66、67条　处理分工和损失赔偿

2021-06-10 修订，依第72条自 2021-08-01 起施行。
https://www.mod.gov.cn/gfbw/fgwx/flfg/4887217.html

同一行为、同一时点。只判断本款依据是否成立，不裁断具体职权、处罚或数额。
-/

namespace CnLaw.Semantics.Administrative.MilitaryFacilities.HandlingAndCompensation
open CnLaw CnLaw.Organization FactStatus

@[legal_source] def coastSource : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-06-10", 66, "1"⟩
  quotation := "违反本法规定，破坏、危害军事设施的，属海警机构职权范围的，由海警机构依法处理。"

@[legal_source] def departmentSource : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-06-10", 66, "2"⟩
  quotation := "违反本法规定，有其他破坏、危害军事设施行为的，由有关主管部门依法处理。"

@[legal_source] def compensationSource : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-06-10", 67, "1"⟩
  quotation := "违反本法规定，造成军事设施损失的，依法承担赔偿责任。"

/-- 三款各自提供的法律依据。两种处理依据不等同于赔偿请求依据。 -/
@[legal_model, legal_non_action] inductive Ground where
  | coast | department | compensation
  deriving DecidableEq, Repr

@[legal_model] def coastRule : LegalModel (List Ground) :=
  coastSource.literalModel "违法破坏或危害且属海警职权，由海警机构依法处理。"
    "仅第66条第一款，职权归属外部认定。" [.coast]

@[legal_model] def coastMap : LegalModel.EnumerationMapping coastRule :=
  coastRule.mapSingle "违反本法规定，破坏、危害军事设施的，属海警机构职权范围的，由海警机构依法处理"

@[norm_projection] def coastProjection : LegalModel.EnumerationProjection coastRule :=
  coastMap.statement .authority "海警机构"
    (prerequisites := ["违反本法规定，破坏、危害军事设施", "属海警机构职权范围"])
    (decode := coastMap.decodeExact "依法处理破坏、危害军事设施的行为"
      "违反本法规定，破坏、危害军事设施的，属海警机构职权范围的，由海警机构依法处理")
    (wrongActors := ["有关主管部门"])

@[legal_model] def departmentRule : LegalModel (List Ground) :=
  departmentSource.literalModel "其他违法破坏或危害行为由有关主管部门依法处理。"
    "第66条第二款的其他范围分别按上下款分工或外部个案认定评估。" [.department]

@[legal_model] def departmentMap : LegalModel.EnumerationMapping departmentRule :=
  departmentRule.mapSingle "违反本法规定，有其他破坏、危害军事设施行为的，由有关主管部门依法处理"

@[norm_projection] def departmentProjection : LegalModel.EnumerationProjection departmentRule :=
  departmentMap.statement .authority "有关主管部门"
    (prerequisites := ["违反本法规定，有其他破坏、危害军事设施行为"])
    (decode := departmentMap.decodeExact "依法处理其他破坏、危害军事设施的行为"
      "违反本法规定，有其他破坏、危害军事设施行为的，由有关主管部门依法处理")
    (wrongActors := ["海警机构"])

@[legal_model] def compensationRule : LegalModel (List Ground) :=
  compensationSource.literalModel "违法造成损失的，依法承担赔偿责任。"
    "第67条只核责任基础，赔偿数额与程序另核。" [.compensation]

@[legal_model] def compensationMap : LegalModel.EnumerationMapping compensationRule :=
  compensationRule.mapSingle "违反本法规定，造成军事设施损失的，依法承担赔偿责任"

@[norm_projection] def compensationProjection : LegalModel.EnumerationProjection compensationRule :=
  compensationMap.statement .penalty "违反本法规定，造成军事设施损失的人"
    (prerequisites := ["违反本法规定，造成军事设施损失"])
    (decode := compensationMap.decodeExact "依法承担赔偿责任"
      "违反本法规定，造成军事设施损失的，依法承担赔偿责任")
    -- “可以”改写无法精确解码。保留原行为而错置主体时才得到明确不符。
    (variants := [(fun _ => "可以承担赔偿责任", none)])
    (wrongActors := ["海警机构"])

/-- 个案同一行为。损失指军事设施损失，因果指该行为与所称损失之间的归因。 -/
@[legal_model] structure CaseFacts where
  breach : FactStatus
  damage : FactStatus
  danger : FactStatus
  coastPower : FactStatus
  loss : FactStatus
  causation : FactStatus

/-- 剩余分工读法，或由外部单独核定该行为是否属于“其他”。 -/
@[legal_auxiliary "比较两种解释的输入选择器，构造子并非法定类别"] inductive OtherScope where
  | residual
  | assessed (other : FactStatus)
  deriving DecidableEq, Repr

/-- 第二种读法保留重叠或缺口供复核，不以程序选择消解分歧。 -/
@[legal_model] def assess : LegalModel (CaseFacts → OtherScope → Ground → FactStatus) :=
  LegalModel.literal departmentSource
    "处理以违法且破坏或危害为共同门槛。赔偿另查违法致损。"
    "仅剩余分工读法将其他理解为第一款职权以外，不推定具体主管机关。"
    (fun f reading ground =>
      let conduct := f.breach.and (f.damage.or f.danger)
      match ground with
      | .coast => conduct.and f.coastPower
      | .department => conduct.and (match reading with
        | .residual => f.coastPower.not
        | .assessed other => other)
      | .compensation => f.breach.and (f.loss.and f.causation))
    (methods := [.literal, .systematic])
    (supporting := [.related coastSource "第一款列明海警职权条件。",
      .related compensationSource "第67条另以违法致损为赔偿依据。"])
    (externalFacts := ["违法、破坏、危害、海警职权、其他行为归类、设施损失和因果关系均待个案认定。"])

/-- 各款投影所列依据中，是否有成立者。 -/
@[legal_model] def applies (f : CaseFacts) (r : OtherScope) (grounds : List Ground) : FactStatus :=
  FactStatus.any (grounds.map (assess.expected f r))

@[legal_model] structure Outcome where
  coast : FactStatus
  department : FactStatus
  compensation : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def resolve : LegalModel (CaseFacts → OtherScope → Outcome) :=
  assess.withExpected (fun f r =>
    ⟨applies f r coastRule.expected, applies f r departmentRule.expected,
     applies f r compensationRule.expected⟩)

private theorem resolve_eq (f : CaseFacts) (r : OtherScope) :
    resolve.expected f r =
      ⟨(f.breach.and (f.damage.or f.danger)).and f.coastPower,
       (f.breach.and (f.damage.or f.danger)).and
         (match r with | .residual => f.coastPower.not | .assessed other => other),
       f.breach.and (f.loss.and f.causation)⟩ := by
  cases r <;>
    simp [resolve, LegalModel.withExpected, applies, coastRule, departmentRule, compensationRule,
      LawSource.SourceText.literalModel, LegalModel.literal, assess, FactStatus.any, or_negated]

/-- 第66条第一款中破坏与危害任一足够，职权仍须肯定。 -/
theorem art66_coast_iff (f : CaseFacts) (r : OtherScope) :
    (resolve.expected f r).coast = established ↔
      (f.breach = established ∧ (f.damage = established ∨ f.danger = established)) ∧
        f.coastPower = established := by
  simp [resolve_eq, and_eq_established_iff, or_eq_established_iff]

/-- 第66条第二款按剩余分工理解时，不能用“职权尚未证实”代替否定。 -/
theorem art66_department_iff (f : CaseFacts) :
    (resolve.expected f .residual).department = established ↔
      (f.breach = established ∧ (f.damage = established ∨ f.danger = established)) ∧
        f.coastPower = negated := by
  simp [resolve_eq, and_eq_established_iff, or_eq_established_iff, not_eq_established_iff]

/-- 共同门槛满足时，两款恰一成立当且仅当职权已定。未定时两款均待核。 -/
theorem art66_allocation (f : CaseFacts) (b : f.breach = established)
    (h : f.damage = established ∨ f.danger = established) :
    let out := resolve.expected f .residual
    ((out.coast = established ∧ out.department = negated) ∨
     (out.coast = negated ∧ out.department = established) ↔ f.coastPower ≠ undetermined) ∧
    (out.coast = undetermined ∧ out.department = undetermined ↔ f.coastPower = undetermined) := by
  have harm := (or_eq_established_iff _ _).mpr h
  rw [resolve_eq, b, harm]
  cases f.coastPower <;> simp [FactStatus.and, FactStatus.not]

/-- 在共同门槛成立时，两读整个输出不同恰因单独认定与职权补集不合。 -/
theorem art66_other_divergence_iff (f : CaseFacts) (other : FactStatus)
    (b : f.breach = established) (h : f.damage = established ∨ f.danger = established) :
    resolve.expected f .residual ≠ resolve.expected f (.assessed other) ↔
      other ≠ f.coastPower.not := by
  have harm := (or_eq_established_iff _ _).mpr h
  simp [resolve_eq, b, harm, established_and, eq_comm]

/-- 海警职权与“其他”归类均为肯定时，分列读法只报告两项依据重叠，不选择实际机关。 -/
theorem art66_independent_overlap (f : CaseFacts) :
    let out := resolve.expected f (.assessed established)
    out.coast = established ∧ out.department = established ↔
      (f.breach = established ∧ (f.damage = established ∨ f.danger = established)) ∧
        f.coastPower = established := by
  simp [resolve_eq, and_established, and_eq_established_iff, or_eq_established_iff]
  exact fun b h _ => ⟨b, h⟩

/-- 两个处理依据同时被排除，恰在共同门槛被否定时。职权不明并不足以排除。 -/
theorem art66_exclusion_iff (f : CaseFacts) :
    let out := resolve.expected f .residual
    out.coast = negated ∧ out.department = negated ↔
      f.breach = negated ∨ (f.damage = negated ∧ f.danger = negated) := by
  cases hp : f.coastPower <;>
    simp [resolve_eq, hp, FactStatus.not, and_eq_negated_iff, or_eq_negated_iff]

/-- 第67条责任基础的正反两面。未定且无否定项时两者均不成立。 -/
theorem art67_liability_iff (f : CaseFacts) (r : OtherScope) :
    let result := (resolve.expected f r).compensation
    (result = established ↔ f.breach = established ∧ f.loss = established ∧
      f.causation = established) ∧
    (result = negated ↔ f.breach = negated ∨ f.loss = negated ∨ f.causation = negated) := by
  simp [resolve_eq, and_eq_established_iff, and_eq_negated_iff]

/-- 职权未明不阻断已查明的违法致损。两项分工仍同时待核。 -/
theorem art66_art67_pending_power (f : CaseFacts)
    (p : f.coastPower = undetermined) (h : f.damage = established ∨ f.danger = established)
    (b : f.breach = established) (l : f.loss = established) (c : f.causation = established) :
    resolve.expected f .residual = ⟨undetermined, undetermined, established⟩ := by
  rw [resolve_eq, p, (or_eq_established_iff _ _).mpr h, b, l, c]
  rfl

/-- 违法性未定时，即使其余要件均已肯定，仍须保留未定。 -/
example :
    resolve.expected ⟨undetermined, established, negated, negated, established, established⟩
      .residual = ⟨negated, undetermined, undetermined⟩ := by decide

/-- 第67条赔偿依据成立，两项处理依据仍待核。 -/
example :
    resolve.expected ⟨established, negated, established, undetermined, established, established⟩
      .residual = ⟨undetermined, undetermined, established⟩ := by decide

/-- 仅危害已成立，损失被否定，不论因果材料如何均不触发本条赔偿。 -/
example (c : FactStatus) :
    resolve.expected ⟨established, negated, established, negated, negated, c⟩ .residual =
      ⟨negated, established, negated⟩ := by
  cases c <;> decide

/-- 已有损失，因果待核与否定给出不同结论。 -/
example :
    let f : CaseFacts := ⟨established, established, negated, established, established, undetermined⟩
    resolve.expected f .residual = ⟨established, negated, undetermined⟩ ∧
    resolve.expected { f with causation := negated } .residual = ⟨established, negated, negated⟩ := by
  decide

/-- 两读分歧的见证。职权已肯定，另行认定也为肯定时须显露重叠。 -/
example :
    let f : CaseFacts := ⟨established, established, negated, established, established, established⟩
    resolve.expected f .residual = ⟨established, negated, established⟩ ∧
    resolve.expected f (.assessed established) = ⟨established, established, established⟩ := by
  decide

end CnLaw.Semantics.Administrative.MilitaryFacilities.HandlingAndCompensation
