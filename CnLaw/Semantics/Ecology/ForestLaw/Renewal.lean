import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 采伐后的更新造林任务与逾期责任

《中华人民共和国森林法》第61、79条（各一款）。2019-12-28 修订，2020-07-01 施行。
https://www.mee.gov.cn/ywgz/fgbz/fl/202106/t20210608_836755.shtml
2026-11-06 修改决定第七部分未改这两条。仅核同一采伐组织或个人的同一任务。
第61条核履行。第79条的违法、未完成仍由外部定性，另列按履行结果认定的条件推演。
-/

namespace CnLaw.Semantics.Ecology.ForestLaw.Renewal
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Criterion where
  | applicableRules | areaFloor | technicalStandard
  deriving DecidableEq, Repr

@[legal_model] def duty : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_002", "2019-12-28"⟩ (.ordinary 61) "1"
    "采伐林木的组织和个人应当按照有关规定完成更新造林。").literalModel
    "采伐林木的组织和个人负有按规定完成更新造林的义务。"
    "其他有关规定的适用与履行另核。" [.applicableRules]

@[legal_model] def dutyTerms : LegalModel.EnumerationMapping duty :=
  duty.mapSingleExplicit "采伐林木的组织和个人应当按照有关规定完成更新造林。" [.applicableRules]

@[norm_projection] def dutyProjection : LegalModel.EnumerationProjection duty :=
  dutyTerms.statement .duty "采伐林木的组织和个人"
    (decode := dutyTerms.decodeWrapped "采伐林木的组织和个人应当" "。")
    (prerequisites := ["采伐林木"])

@[legal_model] def standards : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_002", "2019-12-28"⟩ (.ordinary 61) "1"
    "更新造林的面积不得少于采伐的面积，更新造林应当达到相关技术规程规定的标准。").literalModel
    "面积下限含相等，技术标准另查，两项须同时满足。"
    "面积须同口径精确折成同一单位，规程及其适用不在此推定。"
    [.areaFloor, .technicalStandard]
    (supporting := [duty.asRelatedSupport "第一句确定主体和按规定完成的义务。"])

@[legal_model] def standardTerms : LegalModel.EnumerationMapping standards :=
  standards.mapEntries
    [("更新造林的面积不得少于采伐的面积", [.areaFloor]),
     ("更新造林应当达到相关技术规程规定的标准。", [.technicalStandard])]

/-- i_111[1] 的事项只到逗号前。后半句独立取自同一记录须精确匹配的原文。 -/
@[norm_projection] def standardProjection : LegalModel.EnumerationProjection standards :=
  standardTerms.statement .duty "采伐林木的组织和个人"
    (decode := fun text => do
      let [area, tech] := standards.reading.source.quotation.splitOn "，" | none
      guard (text == area)
      return (← standardTerms.decode text) ++ (← standardTerms.decode tech))
    (prerequisites := ["采伐林木"])

@[legal_model] structure Inspection where
  renewed : Option Nat
  technical : FactStatus
  otherRequirements : FactStatus

@[legal_auxiliary "面积缺测或不能换算时不推定为零"]
private def enough (cut renewed : Option Nat) : FactStatus :=
  match cut, renewed with
  | some c, some r => .ofBool (decide (c ≤ r))
  | _, _ => .undetermined

@[legal_model] def fulfilled : LegalModel (Option Nat → Inspection → FactStatus) :=
  standards.withExpected (fun cut x =>
    FactStatus.all ((duty.expected ++ standards.expected).map fun
      | .applicableRules => x.otherRequirements
      | .areaFloor => enough cut x.renewed
      | .technicalStandard => x.technical))
    (conclusion := "同一检查时点的面积、技术及其余履行要求逐一核实。")

theorem fulfillment_test (cut : Option Nat) (x : Inspection) :
    (fulfilled.expected cut x = .established ↔
      x.otherRequirements = .established ∧
      (∃ c r, cut = some c ∧ x.renewed = some r ∧ c ≤ r) ∧ x.technical = .established) ∧
    (fulfilled.expected cut x = .negated ↔
      x.otherRequirements = .negated ∨
      (∃ c r, cut = some c ∧ x.renewed = some r ∧ r < c) ∨ x.technical = .negated) := by
  change (FactStatus.all [x.otherRequirements, enough cut x.renewed, x.technical] = _ ↔ _) ∧
    (FactStatus.all [x.otherRequirements, enough cut x.renewed, x.technical] = _ ↔ _)
  cases x with
  | mk r t o =>
    cases cut <;> cases r <;>
      simp [FactStatus.all, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
        enough, FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]

theorem exact_area (cut : Nat) (t : FactStatus) :
    fulfilled.expected (some cut) ⟨some cut, t, .established⟩ = t := by
  change FactStatus.all [.established, enough (some cut) (some cut), t] = t
  simp [enough, FactStatus.ofBool, FactStatus.all, FactStatus.established_and,
    FactStatus.and_established]

theorem missing_measure (cut : Option Nat) (t : FactStatus) :
    fulfilled.expected cut ⟨none, t, .established⟩ = .undetermined ↔ t ≠ .negated := by
  change FactStatus.all [.established, enough cut none, t] = .undetermined ↔ _
  cases cut <;> cases t <;> simp [enough, FactStatus.all, FactStatus.and]

@[legal_model, legal_non_action] inductive Consequence where
  | violationAndNoncompletion | completionOrder | optionalFine (multiple : Nat)
  | responsibleSupervisor | otherDirectlyResponsible
  deriving DecidableEq, Repr

@[legal_model] def liability : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_002", "2019-12-28"⟩ (.ordinary 79) "1"
    "违反本法规定，未完成更新造林任务的，由县级以上人民政府林业主管部门责令限期完成；逾期未完成的，可以处未完成造林任务所需费用二倍以下的罚款；对直接负责的主管人员和其他直接责任人员，依法给予处分。").literalModel
    "县级以上人民政府林业主管部门责令限期完成。逾期仍未完成才可罚。处分另核两类直接责任人员。"
    "只核本条依据。是否实际处罚、具体罚额、处分机关及其他程序另核。"
    [.violationAndNoncompletion, .completionOrder, .optionalFine 2,
     .responsibleSupervisor, .otherDirectlyResponsible]
    (supporting := [standards.asRelatedSupport "第61条履行检查供核定未完成时参考。"])
    (externalFacts := ["违法和未完成的定性、有效责令及期限、未完成部分费用、直接责任身份。"])

@[legal_model] def liabilityTerms : LegalModel.EnumerationMapping liability :=
  liability.mapEntries
    [("违反本法规定，未完成更新造林任务的，由县级以上人民政府林业主管部门", [.violationAndNoncompletion]),
     ("责令限期完成", [.completionOrder]),
     ("逾期未完成的，可以处未完成造林任务所需费用二倍以下的罚款", [.optionalFine 2]),
     ("对直接负责的主管人员和其他直接责任人员，依法给予处分。",
       [.responsibleSupervisor, .otherDirectlyResponsible])]

@[norm_projection] def liabilityProjection : LegalModel.EnumerationProjection liability :=
  liabilityTerms.statement .penalty "县级以上人民政府林业主管部门"
    (decode := fun text => do
      let [order, fine, discipline] := text.splitOn "；" | none
      let context ← liabilityTerms.decode "违反本法规定，未完成更新造林任务的，由县级以上人民政府林业主管部门"
      return context ++ (← liabilityTerms.decode order) ++ (← liabilityTerms.decode fine) ++
        (← liabilityTerms.decodeWrapped "" "。" discipline))
    (prerequisites := ["未完成更新造林任务"])
    (proceduralTiming := some "限期；逾期")
    (quantityConstraint := some "未完成造林任务所需费用二倍以下")

/-- 适用期限的最后时点与检查时点用同一离散刻度。无有效责令与证据不明分开。 -/
@[legal_model, legal_non_action] inductive Limit where
  | noEffectiveOrder
  | unknown
  | dated (last review : Nat)
  deriving DecidableEq, Repr

-- 第79条只规定限期、逾期。以下区分证据输入，两个时点由个案提供。
attribute [legal_auxiliary "已查明无有效责令，处于本次期限比较范围外"] Limit.noEffectiveOrder
attribute [legal_auxiliary "有效责令或时点证据不足，不能据此排除逾期"] Limit.unknown
attribute [legal_auxiliary "承载个案最后允许时点与检查时点，法条未列举具体时点组合"] Limit.dated

@[legal_model] def passed : LegalModel (Limit → FactStatus) :=
  liability.withExpected (fun l => match l with
    | .dated last review => .ofBool (decide (last < review))
    | .noEffectiveOrder => .negated
    | .unknown => .undetermined)
    (conclusion := "以有效责令最后允许履行的时点为界，检查时点严格在后才算逾期。")

/-- 逾期未完成按届满时任务状态核定，事后补做不倒推按期完成。 -/
@[legal_model] structure Record where
  violation : FactStatus
  initialFailure : FactStatus
  limit : Limit
  failureAtLimit : FactStatus

@[legal_model] def orderBasis : LegalModel (Record → FactStatus) :=
  liability.withExpected (fun r =>
    match liability.expected with
    | .violationAndNoncompletion :: .completionOrder :: _ => r.violation.and r.initialFailure
    | _ => .undetermined)
    (conclusion := "初查违法且未完成时应责令限期完成，不据此推定已作出责令。")

@[legal_model] def mayFine : LegalModel (Record → FactStatus) :=
  liability.withExpected (fun r =>
    (orderBasis.expected r).and ((passed.expected r.limit).and r.failureAtLimit))
    (conclusion := "本条罚款权限还须逾期且任务未按期完成。")

theorem order_test (r : Record) :
    (orderBasis.expected r = .established ↔
      r.violation = .established ∧ r.initialFailure = .established) ∧
    (orderBasis.expected r = .negated ↔
      r.violation = .negated ∨ r.initialFailure = .negated) :=
  ⟨FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _⟩

theorem fine_test (r : Record) :
    (mayFine.expected r = .established ↔
      (r.violation = .established ∧ r.initialFailure = .established) ∧
      (∃ d t, r.limit = .dated d t ∧ d < t) ∧ r.failureAtLimit = .established) ∧
    (mayFine.expected r = .negated ↔
      (r.violation = .negated ∨ r.initialFailure = .negated) ∨
      (r.limit = .noEffectiveOrder ∨ (∃ d t, r.limit = .dated d t ∧ t ≤ d)) ∨
      r.failureAtLimit = .negated) := by
  change ((orderBasis.expected r).and ((passed.expected r.limit).and r.failureAtLimit) = _ ↔ _) ∧
    ((orderBasis.expected r).and ((passed.expected r.limit).and r.failureAtLimit) = _ ↔ _)
  cases h : r.limit <;>
    simp [passed, LegalModel.withExpected, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
      FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff,
      (order_test r).1, (order_test r).2, or_assoc, and_assoc]

/-- 可选择不罚。若提出金额，仅比较上限，零分也只表示算术测试。 -/
@[legal_model] def withinCeiling : LegalModel (Record → Option Nat → Nat → FactStatus) :=
  liability.withExpected (fun r cost proposed =>
    match liability.expected with
    | _ :: _ :: .optionalFine k :: _ =>
      (mayFine.expected r).and (match cost with
        | some fen => .ofBool (decide (proposed ≤ k * fen))
        | none => if proposed = 0 then .established else .undetermined)
    | _ => .undetermined)
    (conclusion := "以分计，核对可罚依据与未完成部分所需费用的倍数上限，不决定具体金额。")

theorem ceiling_test (r : Record) (c n : Nat) :
    (withinCeiling.expected r (some c) n = .established ↔
      mayFine.expected r = .established ∧ n ≤ 2 * c) ∧
    (withinCeiling.expected r (some c) n = .negated ↔
      mayFine.expected r = .negated ∨ 2 * c < n) ∧
    (withinCeiling.expected r (some c) n = .undetermined ↔
      mayFine.expected r = .undetermined ∧ n ≤ 2 * c) := by
  have eq : withinCeiling.expected r (some c) n =
      (mayFine.expected r).and (.ofBool (decide (n ≤ 2 * c))) := rfl
  rw [eq]
  cases mayFine.expected r <;> by_cases h : n ≤ 2 * c <;>
    simp [h, FactStatus.ofBool, FactStatus.and] <;> omega

theorem missing_cost (r : Record) (n : Nat) :
    withinCeiling.expected r none 0 = mayFine.expected r ∧
    (withinCeiling.expected r none (n+1) = .undetermined ↔ mayFine.expected r ≠ .negated) := by
  refine ⟨FactStatus.and_established _, ?_⟩
  change (mayFine.expected r).and .undetermined = .undetermined ↔ _
  cases mayFine.expected r <;> decide

/-- 末句是否承接逾期条件，分别按起句及按紧邻分句核对。身份均须依法外核。 -/
@[legal_model, legal_non_action] inductive DisciplineScope where
  | initial | overdue
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于检验处分分句承接起句的语法假设"] DisciplineScope.initial
attribute [legal_auxiliary "用于检验处分分句承接逾期条件的语法假设"] DisciplineScope.overdue

@[legal_model] def discipline :
    LegalModel (DisciplineScope → Record → FactStatus → FactStatus → FactStatus) :=
  liability.withExpected (fun scope r supervisor other =>
    let basis := match scope with
      | .initial => orderBasis.expected r
      | .overdue => mayFine.expected r
    match liability.expected with
    | [_, _, _, .responsibleSupervisor, .otherDirectlyResponsible] =>
      basis.and (supervisor.or other)
    | _ => .undetermined)
    (conclusion := "对直接负责的主管人员或其他直接责任人员核对依法处分依据。两读法都不要求实际罚款。")

/-- 按候选解释分别取依据。任一直接责任身份成立即满足身份条件，两者均否才排除。 -/
theorem discipline_test (scope : DisciplineScope) (r : Record) (s o : FactStatus) :
    let basis := match scope with
      | .initial => orderBasis.expected r
      | .overdue => mayFine.expected r
    (discipline.expected scope r s o = .established ↔
      basis = .established ∧ (s = .established ∨ o = .established)) ∧
    (discipline.expected scope r s o = .negated ↔
      basis = .negated ∨ (s = .negated ∧ o = .negated)) := by
  intro basis
  have h : discipline.expected scope r s o = basis.and (s.or o) := by cases scope <;> rfl
  rw [h]
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, and_self]

theorem discipline_difference (r : Record) (s o : FactStatus) :
    (discipline.expected .initial r s o = .established ∧
      discipline.expected .overdue r s o ≠ .established) ↔
    (r.violation = .established ∧ r.initialFailure = .established) ∧
      (s = .established ∨ o = .established) ∧
      (passed.expected r.limit ≠ .established ∨ r.failureAtLimit ≠ .established) := by
  simp only [ne_eq, (discipline_test .initial r s o).1, (discipline_test .overdue r s o).1]
  change (orderBasis.expected r = .established ∧ _) ∧
    ¬ ((orderBasis.expected r).and ((passed.expected r.limit).and r.failureAtLimit) =
      .established ∧ _) ↔ _
  simp only [FactStatus.and_eq_established_iff, (order_test r).1]
  grind

@[legal_model] def readings :
    LegalModel (DisciplineScope → Interpretation.Candidate (Record × FactStatus × FactStatus)) :=
  discipline.withExpected (fun scope => {
    id := match scope with
      | .initial => "forest-79-initial"
      | .overdue => "forest-79-overdue"
    provisionId := "cn_07_002#art79"
    methods := [.literal]
    basis := {
      kind := .statutoryText
      sourceTitle := "《中华人民共和国森林法》第79条（2019年修订）"
      scopeNote := match scope with
        | .initial => "处分分句与罚款分句并列，均承接起句。"
        | .overdue => "处分分句承接相邻分句的逾期未完成条件。" }
    status := .unverified
    applies := fun x => discipline.expected scope x.1 x.2.1 x.2.2 ≠ .undetermined
    holds := fun x => discipline.expected scope x.1 x.2.1 x.2.2 = .established })
    (conclusion := "只在相应判断确定时比较候选，未核实任何一种为权威解释。")

theorem readings_diverge (d : Nat) (o : FactStatus) :
    let x : Record × FactStatus × FactStatus :=
      (⟨.established, .established, .dated d d, .undetermined⟩, .established, o)
    (readings.expected .initial).applies x ∧ (readings.expected .overdue).applies x ∧
    (readings.expected .initial).holds x ∧ ¬ (readings.expected .overdue).holds x := by
  intro x
  have h : mayFine.expected x.1 = .negated := by
    rw [(fine_test x.1).2]
    exact .inr (.inl (.inr ⟨d, d, rfl, Nat.le_refl _⟩))
  change FactStatus.established.and (FactStatus.established.or o) ≠ .undetermined ∧
    (mayFine.expected x.1).and (FactStatus.established.or o) ≠ .undetermined ∧
    FactStatus.established.and (FactStatus.established.or o) = .established ∧
    ¬ (mayFine.expected x.1).and (FactStatus.established.or o) = .established
  rw [h]
  cases o <;> decide

/-- 条件推演。仅在已确认两次均按第61条全部要求判断任务完成与否时使用。
初查与限期届满共用采伐面积，不用后一次的履行情况覆盖初查。 -/
@[legal_model] def byInspection :
    LegalModel (FactStatus → Option Nat → Inspection → Limit → Inspection → Record) :=
  liability.withExpected (fun violation cut first limit final =>
    ⟨violation, (fulfilled.expected cut first).not, limit, (fulfilled.expected cut final).not⟩)
    (conclusion := "在确认任务与履行标准对应后，分别按两次检查核定未完成。")

-- 两次履行分别取反，违法认定和期限证据原样传入。
example (v : FactStatus) (cut : Option Nat) (a b : Inspection) (l : Limit) :
    byInspection.expected v cut a l b =
      (⟨v, (fulfilled.expected cut a).not, l, (fulfilled.expected cut b).not⟩ : Record) := by
  rfl

-- 两次等面积且技术不达标，逾期已知。独立违法认定必须原样传递。
example (v : FactStatus) :
    let x : Inspection := ⟨some 10, .negated, .established⟩
    let r := byInspection.expected v (some 10) x (.dated 30 31) x
    orderBasis.expected r = v ∧ mayFine.expected r = v := by
  cases v <;> decide

/-- 初查少造，限期内补足面积且其他要求满足。即使可责令，也不再满足逾期未完成。 -/
theorem cured (cut first final : Nat) (h : first < cut) (hf : cut ≤ final) (l : Limit) :
    let r := byInspection.expected .established (some cut)
      ⟨some first, .established, .established⟩ l ⟨some final, .established, .established⟩
    orderBasis.expected r = .established ∧ mayFine.expected r = .negated := by
  intro r
  constructor
  · rw [(order_test r).1]
    refine ⟨rfl, ?_⟩
    change (fulfilled.expected (some cut) _).not = .established
    rw [FactStatus.not_eq_established_iff, (fulfillment_test _ _).2]
    exact .inr (.inl ⟨cut, first, rfl, rfl, h⟩)
  · rw [(fine_test r).2]
    apply Or.inr
    apply Or.inr
    change (fulfilled.expected (some cut) _).not = .negated
    rw [FactStatus.not_eq_negated_iff, (fulfillment_test _ _).1]
    exact ⟨rfl, ⟨cut, final, rfl, rfl, hf⟩, rfl⟩

/-- 两次面积均等于采伐面积，初查技术不合格。最后时点尚未逾期，过后由技术证据决定。 -/
theorem quality_at_deadline (cut d : Nat) (t : FactStatus) :
    let check := fun time => byInspection.expected .established (some cut)
      ⟨some cut, .negated, .established⟩ (.dated d time) ⟨some cut, t, .established⟩
    mayFine.expected (check d) = .negated ∧ mayFine.expected (check (d+1)) = t.not := by
  intro check
  have eq (time : Nat) : mayFine.expected (check time) =
      (FactStatus.ofBool (decide (d < time))).and t.not := by
    change (FactStatus.established.and
      (fulfilled.expected (some cut) ⟨some cut, .negated, .established⟩).not).and
      ((passed.expected (.dated d time)).and
        (fulfilled.expected (some cut) ⟨some cut, t, .established⟩).not) = _
    rw [exact_area, exact_area, FactStatus.established_and]
    exact FactStatus.established_and _
  simp [eq, FactStatus.ofBool, FactStatus.established_and, FactStatus.negated_and]

/-- 费用为 125 分时，分别测试上限和多一分。 -/
example :
    let r := byInspection.expected .established (some 10)
      ⟨some 10, .negated, .established⟩ (.dated 30 31) ⟨some 10, .negated, .established⟩
    withinCeiling.expected r (some 125) 250 = .established ∧
    withinCeiling.expected r (some 125) 251 = .negated := by decide

example :
    let r := byInspection.expected .established (some 10)
      ⟨some 9, .established, .established⟩ (.dated 30 31) ⟨some 10, .undetermined, .established⟩
    mayFine.expected r = .undetermined ∧ withinCeiling.expected r (some 0) 1 = .negated := by
  decide

example :
    let r : Record := ⟨.established, .established, .noEffectiveOrder, .undetermined⟩
    discipline.expected .initial r .negated .established = .established ∧
    discipline.expected .overdue r .negated .established = .negated ∧
    discipline.expected .initial r .negated .negated = .negated := by decide

example :
    let r : Record := ⟨.established, .established, .unknown, .established⟩
    mayFine.expected r = .undetermined ∧
    discipline.expected .overdue r .established .negated = .undetermined ∧
    discipline.expected .initial r .negated .undetermined = .undetermined ∧
    discipline.expected .overdue r .negated .negated = .negated ∧
    mayFine.expected { r with failureAtLimit := .negated } = .negated := by decide

end CnLaw.Semantics.Ecology.ForestLaw.Renewal
