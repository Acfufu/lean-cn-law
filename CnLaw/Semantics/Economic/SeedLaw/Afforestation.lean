import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国种子法》第44、84条 林木良种造林与逾期改正
2021-12-24 第三次修正，2022-03-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_3c122cd0aad3449ba5db0d64302f43c4.html
同一造林事项按有效计划核对。区分责令条件、实际下令及逾期事实。
-/

namespace CnLaw.Semantics.Economic.SeedLaw.Afforestation
open CnLaw CnLaw.Organization

/-- 第44条仅一款。两项规则共享完整法源，投影再按原句定位。 -/
@[legal_source] def planText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_031", "2021-12-24"⟩ 44 "1"
    "国家对推广使用林木良种造林给予扶持。国家投资或者国家投资为主的造林项目和国有林业单位造林，应当根据林业草原主管部门制定的计划使用林木良种。"

@[legal_source] def supportText : LawSource.SourceText := planText

@[legal_source] def sanctionText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_031", "2021-12-24"⟩ 84 "1"
    "违反本法第四十四条规定，未根据林业草原主管部门制定的计划使用林木良种的，由同级人民政府林业草原主管部门责令限期改正；逾期未改正的，处三千元以上三万元以下罚款。"

/-- 三项资格均就本次造林核定。用种是否符合主管部门制定的计划另查，
计划适用或履行有争议时保留未定。 -/
@[legal_model] structure Project where
  stateInvested : FactStatus
  mainlyStateInvested : FactStatus
  stateForestryUnit : FactStatus
  followedPlan : FactStatus

@[legal_model] def duty : LegalModel (Project → FactStatus) :=
  ({ planText with quotation := "国家投资或者国家投资为主的造林项目和国有林业单位造林，应当根据林业草原主管部门制定的计划使用林木良种。" } : LawSource.SourceText).literalModel "三类情形任一成立，须按计划使用林木良种。"
    "不从国家扶持推出国家投资，不设投资比例。"
    (fun p => (p.stateInvested.or p.mainlyStateInvested).or p.stateForestryUnit)
    (externalFacts := ["造林项目的投资性质、造林单位身份。"])

@[legal_model] def orderDue : LegalModel (Project → FactStatus) :=
  sanctionText.literalModel "负有义务且未依计划使用林木良种，同级人民政府林业草原主管部门应责令限期改正。"
    "仅判断责令条件，不推定已经下令。"
    (fun p => (duty.expected p).and p.followedPlan.not)
    (methods := [.literal, .systematic])
    (supporting := [⟨planText, .relatedProvision, "第84条明引第44条的用种义务。"⟩])
    (externalFacts := ["适用的主管部门计划及实际用种情况。"])

/-- 均为同一时间轴上的核定时点。recorded 的时间可供回看以往时点。
missing 指截至观察时仍未改正，待查用 unknown。 -/
@[legal_model, legal_non_action] inductive Correction where
  | missing
  | recorded (firstCorrection : Nat)
  | unknown
  deriving DecidableEq

/-- absent 是确认无责令。责令或期限待核用 unresolved。
fixed 使用同级主管部门有效责令中依法核定的最后允许时点。 -/
@[legal_model, legal_non_action] inductive Order where
  | absent
  | unresolved
  | fixed (deadline : Nat) (correction : Correction)
  deriving DecidableEq

-- 两组输入编码卷宗证据。第84条未列举证据状态，逾期与否须结合观察时点另算。
attribute [legal_auxiliary "截至观察时查明尚未改正，未必已过期限"] Correction.missing
attribute [legal_auxiliary "记录首次有效改正的时点，及时性另算"] Correction.recorded
attribute [legal_auxiliary "改正事实待查，不能据此认定未改正"] Correction.unknown
attribute [legal_auxiliary "已核实没有有效责令，区别于证据不足"] Order.absent
attribute [legal_auxiliary "责令效力或期限尚待核实"] Order.unresolved
attribute [legal_auxiliary "存放已核定的截止时点和改正记录，未预判逾期"] Order.fixed

@[legal_model] def overdue : LegalModel (Order → Nat → FactStatus) :=
  sanctionText.literalModel "观察时已超过期限，且期限内未改正。"
    "记录逾期事实是否发生。事后补正对处罚执行或减免的影响另审。"
    (fun o t => match o with
      | .absent => .negated
      | .unresolved => .undetermined
      | .fixed d c =>
        if t ≤ d then .negated else
          match c with
          | .unknown => .undetermined
          | .missing => .established
          | .recorded k => FactStatus.ofBool (decide (d < k)))
    (externalFacts := ["责令是否作出、期限、观察时点和首次有效改正时点。"])

@[legal_model] def fineDue : LegalModel (Project → Order → Nat → FactStatus) :=
  sanctionText.literalModel "违反用种义务且逾期未改正才触发罚款条款。"
    "仅核第84条的特别要件。"
    (fun p o t => (orderDue.expected p).and (overdue.expected o t))

@[legal_model] def fineRange : LegalModel (Project → Order → Nat → Option (Nat × Nat)) :=
  sanctionText.literalModel "罚款条件确认时返回三千元至三万元闭区间。"
    "单位为分。无区间时由 fineDue 区分排除与待核。"
    (fun p o t => if fineDue.expected p o t = .established then some (300000, 3000000) else none)

theorem duty_scope (p : Project) :
    (duty.expected p = .established ↔
      (p.stateInvested = .established ∨ p.mainlyStateInvested = .established) ∨
        p.stateForestryUnit = .established) ∧
    (duty.expected p = .negated ↔
      (p.stateInvested = .negated ∧ p.mainlyStateInvested = .negated) ∧
        p.stateForestryUnit = .negated) := by
  change (((p.stateInvested.or p.mainlyStateInvested).or p.stateForestryUnit = _ ↔ _) ∧
    ((p.stateInvested.or p.mainlyStateInvested).or p.stateForestryUnit = _ ↔ _))
  simp only [FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, iff_self, and_self]

theorem order_conditions (p : Project) :
    (orderDue.expected p = .established ↔
      duty.expected p = .established ∧ p.followedPlan = .negated) ∧
    (orderDue.expected p = .negated ↔
      duty.expected p = .negated ∨ p.followedPlan = .established) := by
  simp [orderDue, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

theorem elapsed_cases (o : Order) (t : Nat) :
    overdue.expected o t = match o with
      | .absent => .negated
      | .unresolved => .undetermined
      | .fixed d .missing => FactStatus.ofBool (decide (d < t))
      | .fixed d .unknown => if d < t then .undetermined else .negated
      | .fixed d (.recorded k) => FactStatus.ofBool (decide (d < min t k)) := by
  cases o with
  | absent | unresolved => rfl
  | fixed d c =>
    cases c <;> simp [overdue, LawSource.SourceText.literalModel, LegalModel.literal,
      Nat.lt_min, FactStatus.ofBool] <;> split <;> simp_all [Nat.not_le, Nat.not_lt_of_ge]

theorem penalty_conditions (p : Project) (o : Order) (t : Nat) :
    (fineDue.expected p o t = .established ↔
      orderDue.expected p = .established ∧ overdue.expected o t = .established) ∧
    (fineDue.expected p o t = .negated ↔
      orderDue.expected p = .negated ∨ overdue.expected o t = .negated) :=
  ⟨FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _⟩

theorem range_exact (p : Project) (o : Order) (t lo hi : Nat) :
    (fineRange.expected p o t = some (lo, hi) ↔
      fineDue.expected p o t = .established ∧ lo = 300000 ∧ hi = 3000000) ∧
    (fineRange.expected p o t = none ↔ fineDue.expected p o t ≠ .established) := by
  by_cases h : fineDue.expected p o t = .established <;>
    simp [fineRange, LawSource.SourceText.literalModel, LegalModel.literal, h] <;> simp [eq_comm]

/-- 拟罚金额以分计。即使案情待核，也能直接排除超出法定幅度的金额。 -/
@[legal_model] def candidate : LegalModel (Project → Order → Nat → Nat → FactStatus) :=
  sanctionText.literalModel "核对本条罚款要件和拟罚金额，不代选金额。"
    "对幅度内的金额保留要件的待核状态。"
    (fun p o t amount =>
      if 300000 ≤ amount ∧ amount ≤ 3000000 then fineDue.expected p o t else .negated)

theorem amount_test (p : Project) (o : Order) (t a : Nat) :
    candidate.expected p o t a =
      if a < 300000 ∨ 3000000 < a then .negated else fineDue.expected p o t := by
  simp only [candidate, LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> split <;> first | rfl | omega

/-- 已查明首次改正时点时，直接从项目、时间及金额判断，无须另给违法或逾期结论。 -/
theorem recorded_fine_iff (p : Project) (d k t a : Nat) :
    candidate.expected p (.fixed d (.recorded k)) t a = .established ↔
      ((p.stateInvested = .established ∨ p.mainlyStateInvested = .established) ∨
        p.stateForestryUnit = .established) ∧
      p.followedPlan = .negated ∧ d < t ∧ d < k ∧ 300000 ≤ a ∧ a ≤ 3000000 := by
  rw [amount_test]
  split
  · simp only [reduceCtorEq, false_iff]
    omega
  · rw [(penalty_conditions ..).1, (order_conditions p).1, (duty_scope p).1, elapsed_cases]
    simp [FactStatus.ofBool_eq_established_iff, Nat.lt_min, and_assoc]
    grind

/-- 期限后的首次补正与到期仍未改正在历史触发条件上相同。 -/
theorem late_correction (p : Project) (d k t : Nat) (hk : d < k) :
    fineRange.expected p (.fixed d (.recorded k)) t =
      fineRange.expected p (.fixed d .missing) t := by
  simp [fineRange, fineDue, LawSource.SourceText.literalModel, LegalModel.literal,
    elapsed_cases, Nat.lt_min, hk]

/-- 观察到期当刻不算逾期。此后未能查清是否改正，不能据此直接处罚。 -/
theorem deadline_transition (p : Project) (d : Nat) (h : orderDue.expected p = .established) :
    fineDue.expected p (.fixed d .unknown) d = .negated ∧
    fineDue.expected p (.fixed d .unknown) (d + 1) = .undetermined ∧
    fineRange.expected p (.fixed d .missing) (d + 1) = some (300000, 3000000) := by
  simp [fineRange, fineDue, LawSource.SourceText.literalModel, LegalModel.literal, h,
    elapsed_cases, FactStatus.established_and, FactStatus.ofBool]

section Examples
@[legal_auxiliary "仅作国有林业单位造林的合成测试输入。"]
private def unitCase : Project := ⟨.negated, .negated, .established, .negated⟩

example : candidate.expected unitCase (.fixed 10 .missing) 11 299999 = .negated := by decide
example : candidate.expected unitCase (.fixed 10 .missing) 11 300000 = .established := by decide
example : candidate.expected unitCase (.fixed 10 .missing) 11 3000000 = .established := by decide
example : candidate.expected unitCase (.fixed 10 .missing) 11 3000001 = .negated := by decide
example : fineDue.expected unitCase (.fixed 10 (.recorded 10)) 15 = .negated := by decide
example : fineDue.expected unitCase (.fixed 10 (.recorded 11)) 15 = .established := by decide
example : fineDue.expected unitCase .absent 15 = .negated := by decide
example : fineDue.expected unitCase .unresolved 15 = .undetermined := by decide
example : fineDue.expected { unitCase with followedPlan := .undetermined }
    (.fixed 10 .missing) 11 = .undetermined := by decide
example : fineDue.expected { unitCase with stateForestryUnit := .negated }
    (.fixed 10 .missing) 11 = .negated := by decide
example : fineDue.expected ⟨.undetermined, .established, .negated, .negated⟩
    (.fixed 10 .missing) 11 = .established := by decide
example : fineDue.expected { unitCase with followedPlan := .established }
    (.fixed 10 .missing) 11 = .negated := by decide
example : candidate.expected unitCase (.fixed 10 .unknown) 11 300000 = .undetermined := by decide
example : candidate.expected unitCase (.fixed 10 .unknown) 11 299999 = .negated := by decide
end Examples

@[legal_model, legal_non_action] inductive Rule where
  | support | plannedUse | correctionAndFine
  deriving DecidableEq, Repr

@[legal_model] def supportScope : LegalModel (List Rule) :=
  ({ supportText with quotation := "国家对推广使用林木良种造林给予扶持。" } : LawSource.SourceText).literalModel
    "国家扶持推广使用林木良种造林。" "第44条第1款第1句，不推定补助额度。" [.support]

@[legal_model] def supportMapping : LegalModel.EnumerationMapping supportScope :=
  supportScope.mapSingleExplicit "国家对推广使用林木良种造林给予扶持" [.support]

@[norm_projection] def supportProjection : LegalModel.EnumerationProjection supportScope :=
  supportMapping.statement .purpose "国家"
    (decode := supportMapping.decodeWrapped "国家")

@[legal_model] def planScope : LegalModel (List Rule) :=
  ({ planText with quotation := "国家投资或者国家投资为主的造林项目和国有林业单位造林，应当根据林业草原主管部门制定的计划使用林木良种。" } : LawSource.SourceText).literalModel
    "指定项目和单位应按计划使用林木良种。" "第44条第1款第2句。" [.plannedUse]

@[legal_model] def planMapping : LegalModel.EnumerationMapping planScope :=
  planScope.mapSingleExplicit "国家投资或者国家投资为主的造林项目和国有林业单位造林，应当根据林业草原主管部门制定的计划使用林木良种" [.plannedUse]

@[norm_projection] def planProjection : LegalModel.EnumerationProjection planScope :=
  planMapping.statement .duty "国家投资或者国家投资为主的造林项目和国有林业单位造林"
    (decode := planMapping.decodeWrapped "国家投资或者国家投资为主的造林项目和国有林业单位造林，应当")

@[legal_model] def sanctionScope : LegalModel (List Rule) :=
  sanctionText.literalModel "未按计划用种应责令限期改正，逾期未改正才罚款。"
    "第84条第1款全段。" [.correctionAndFine]

@[legal_model] def sanctionMapping : LegalModel.EnumerationMapping sanctionScope :=
  sanctionScope.mapSingleExplicit "违反本法第四十四条规定，未根据林业草原主管部门制定的计划使用林木良种的，由同级人民政府林业草原主管部门责令限期改正；逾期未改正的，处三千元以上三万元以下罚款" [.correctionAndFine]

@[norm_projection] def sanctionProjection : LegalModel.EnumerationProjection sanctionScope :=
  sanctionMapping.statement .penalty "同级人民政府林业草原主管部门"
    (decode := sanctionMapping.decodeExact
      "对未根据林业草原主管部门制定的计划使用林木良种的，责令限期改正；逾期未改正的，处以罚款"
      "违反本法第四十四条规定，未根据林业草原主管部门制定的计划使用林木良种的，由同级人民政府林业草原主管部门责令限期改正；逾期未改正的，处三千元以上三万元以下罚款")
    (prerequisites := ["违反本法第四十四条规定，未根据林业草原主管部门制定的计划使用林木良种"])
    (proceduralTiming := some "逾期未改正的")
    (quantityConstraint := some "处三千元以上三万元以下罚款")
    (wrongActors := ["县级以上人民政府林业草原主管部门"])
    -- 径行罚款不在精确词表内，须拒绝解码。错级机关则可解码事项并判定主体不符。
    (variants := [(fun _ => "对未根据林业草原主管部门制定的计划使用林木良种的，直接处以罚款", none)])

example : supportScope.quotation ++ planScope.quotation = planText.quotation := by decide +kernel

example : supportProjection.decode "对推广使用林木良种造林给予扶持" = some [.support] := by decide +kernel

example : planProjection.decode "根据林业草原主管部门制定的计划使用林木良种" =
    some [.plannedUse] := by decide +kernel

example : sanctionProjection.decode
    "对未根据林业草原主管部门制定的计划使用林木良种的，责令限期改正；逾期未改正的，处以罚款" =
    some [.correctionAndFine] := by decide +kernel

example : sanctionProjection.decode
    "对未根据林业草原主管部门制定的计划使用林木良种的，直接处以罚款" = none := by decide +kernel

end CnLaw.Semantics.Economic.SeedLaw.Afforestation
