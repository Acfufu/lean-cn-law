import CnLaw.Semantics.Economic.Price.RegulationAndSupervision

/-!
《中华人民共和国价格法》（1997-12-29 通过，1998-05-01 施行）第42、43条。
沿用同版逐款投影的法源。输入限定为本法调整的经营者，按各条分别审查；
不计算合并处罚，不由检查机关有权采取措施推定已采取措施。
-/

namespace CnLaw.Semantics.Economic.Price.FineChoice
open CnLaw CnLaw.Organization CnLaw.Semantics.Economic.Price.RegulationAndSupervision

/-- 对一个拟处理方案作判断。罚款填零表示不并处，没收额指拟没收的违法所得。 -/
@[legal_model] structure MarkingPlan where
  violation : FactStatus
  illegalGainFen : Option Nat
  ordersCorrection : Bool
  confiscationFen : Nat
  fineFen : Nat

@[legal_model] def markingPlanSupported : LegalModel (MarkingPlan → FactStatus) :=
  art42p1Model.reading.source.literalModel
    "第42条要求责令改正、没收违法所得，允许不并处罚款或并处不超过五千元的罚款。"
    "审查本条能否支持整个拟案。所得为依法确定的没收对象金额，未知与确无所得分开。"
    (fun p =>
      if p.ordersCorrection && decide (p.fineFen ≤ 500_000) then
        match p.illegalGainFen with
        | none => p.violation.and .undetermined
        | some g => p.violation.and (FactStatus.ofBool (decide (p.confiscationFen = g)))
      else .negated)
    (externalFacts := ["明码标价违规事实与依法应没收的违法所得数额。"])

theorem marking_known (v : FactStatus) (g c f : Nat) (order : Bool) :
    markingPlanSupported.expected ⟨v, some g, order, c, f⟩ =
      if order = true ∧ c = g ∧ f ≤ 500_000 then v else .negated := by
  cases order <;> cases v <;> by_cases hc : c = g <;> by_cases hf : f ≤ 500_000 <;>
    simp [markingPlanSupported, LawSource.SourceText.literalModel, LegalModel.literal,
      hc, hf, FactStatus.ofBool, FactStatus.and]

theorem marking_missing (v : FactStatus) (c f : Nat) (order : Bool) :
    markingPlanSupported.expected ⟨v, none, order, c, f⟩ =
      if order = false ∨ ¬ f ≤ 500_000 ∨ v = .negated then .negated else .undetermined := by
  cases order <;> cases v <;> by_cases hf : f ≤ 500_000 <;>
    simp [markingPlanSupported, LawSource.SourceText.literalModel, LegalModel.literal,
      hf, FactStatus.and]

/-- 两类事实与金额分别取证。继续营业指在相关时段内未停止该项营业。 -/
@[legal_model] structure InspectionCase where
  suspensionOrdered : FactStatus
  continued : FactStatus
  lawfullyRegisteredAndPreserved : FactStatus
  transferred : FactStatus
  concealed : FactStatus
  destroyed : FactStatus
  businessIncomeFen : Option Nat
  affectedPropertyValueFen : Option Nat

/-- 罚款是否触发，与各路径能否支持拟议正额分开。两路径均成立时不代作竞合选择。 -/
@[legal_model] structure Assessment where
  fineRequired : FactStatus
  supportedByIncome : FactStatus
  supportedByProperty : FactStatus
  deriving DecidableEq

/-- 数学可行性，零不是正额。即使金额未知，也可排除零元方案。 -/
@[legal_model] def positiveBand : LegalModel (Option Nat → Nat → FactStatus) :=
  art43p1Model.reading.source.literalModel
    "已知基数时，正额须同时达到一倍且不超过三倍。"
    "只判断正额能否落在区间，零基数不推导免罚或替代罚额。"
    (fun baseFen fineFen =>
      if fineFen = 0 then .negated else
        match baseFen with
        | none => .undetermined
        | some b => FactStatus.ofBool (decide (b ≤ fineFen ∧ fineFen ≤ 3 * b)))

@[legal_model] def assess : LegalModel (InspectionCase → Nat → Assessment) :=
  art43p1Model.reading.source.literalModel
    "拒停对应相关营业所得，转移、隐匿、销毁依法登记保存财物对应所涉财物价值。任一路径成立即触发罚款。"
    "各路径分别判断同一拟议正额，不相加，不用另一项的基数填缺。"
    (fun r fineFen =>
      let refusal := r.suspensionOrdered.and r.continued
      let disposal := r.lawfullyRegisteredAndPreserved.and
        (r.transferred.or (r.concealed.or r.destroyed))
      { fineRequired := refusal.or disposal
        supportedByIncome := refusal.and (positiveBand.expected r.businessIncomeFen fineFen)
        supportedByProperty := disposal.and (positiveBand.expected r.affectedPropertyValueFen fineFen) })
    (externalFacts := ["实际暂停命令与拒停、依法登记保存及所涉行为、两种基数分别核定。"])

theorem band_known (b f : Nat) :
    positiveBand.expected (some b) f =
      if 0 < f ∧ b ≤ f ∧ f ≤ 3 * b then .established else .negated := by
  by_cases hz : f = 0
  · subst f
    rfl
  · have hp : 0 < f := by omega
    by_cases hl : b ≤ f <;> by_cases hu : f ≤ 3 * b <;>
      simp [positiveBand, LawSource.SourceText.literalModel, LegalModel.literal,
        hz, hp, hl, hu, FactStatus.ofBool]

theorem band_unknown (f : Nat) :
    positiveBand.expected none f = if f = 0 then .negated else .undetermined := by
  by_cases h : f = 0 <;>
    simp [positiveBand, LawSource.SourceText.literalModel, LegalModel.literal, h]

theorem assessment_spec (r : InspectionCase) (f : Nat) :
    (assess.expected r f).fineRequired =
      (r.suspensionOrdered.and r.continued).or
        (r.lawfullyRegisteredAndPreserved.and (r.transferred.or (r.concealed.or r.destroyed))) ∧
    (assess.expected r f).supportedByIncome =
      (r.suspensionOrdered.and r.continued).and (positiveBand.expected r.businessIncomeFen f) ∧
    (assess.expected r f).supportedByProperty =
      (r.lawfullyRegisteredAndPreserved.and (r.transferred.or (r.concealed.or r.destroyed))).and
        (positiveBand.expected r.affectedPropertyValueFen f) :=
  ⟨rfl, rfl, rfl⟩

/-- 同时成立也不能用较大的财物价值抬高拒停路径的上限。 -/
theorem separate_bases (b p f : Nat) (above : 3 * b < f) (lo : p ≤ f) (hi : f ≤ 3 * p) :
    assess.expected ⟨.established, .established, .established, .negated, .established,
      .negated, some b, some p⟩ f = ⟨.established, .negated, .established⟩ := by
  have hp : 0 < f := by omega
  have hn : ¬ f ≤ 3 * b := by omega
  simp [assess, LawSource.SourceText.literalModel, LegalModel.literal, band_known,
    hp, hn, lo, hi, FactStatus.and, FactStatus.or]

/-- 零所得下仍触发罚款，不能从零基数构造正额。若所得未查明则仍可补证。 -/
theorem zero_vs_missing (f : Nat) (h : 0 < f) (p : Option Nat) :
    assess.expected ⟨.established, .established, .negated, .established, .undetermined,
      .undetermined, some 0, p⟩ f = ⟨.established, .negated, .negated⟩ ∧
    assess.expected ⟨.established, .established, .negated, .established, .undetermined,
      .undetermined, none, p⟩ f = ⟨.established, .undetermined, .negated⟩ := by
  simp [assess, LawSource.SourceText.literalModel, LegalModel.literal, band_known,
    band_unknown, h, Nat.ne_of_gt h, FactStatus.and, FactStatus.or]

theorem optional_vs_required (g : Nat) :
    markingPlanSupported.expected ⟨.established, some g, true, g, 0⟩ = .established ∧
    assess.expected ⟨.negated, .established, .established, .negated, .negated, .established,
      none, some g⟩ 0 = ⟨.established, .negated, .negated⟩ := by
  constructor
  · simp [marking_known]
  · rfl

example :
    markingPlanSupported.expected ⟨.established, some 1, true, 1, 500_000⟩ = .established ∧
    markingPlanSupported.expected ⟨.established, some 1, true, 0, 500_000⟩ = .negated ∧
    markingPlanSupported.expected ⟨.established, none, true, 0, 500_001⟩ = .negated ∧
    markingPlanSupported.expected ⟨.established, none, true, 0, 500_000⟩ = .undetermined := by
  decide

example :
    assess.expected ⟨.undetermined, .established, .established, .established, .negated,
      .negated, some 1, some 3⟩ 3 = ⟨.established, .undetermined, .established⟩ ∧
    assess.expected ⟨.established, .established, .established, .negated, .negated,
      .established, some 1, some 4⟩ 3 = ⟨.established, .established, .negated⟩ ∧
    assess.expected ⟨.established, .established, .established, .negated, .established,
      .negated, some 1, some 4⟩ 4 = ⟨.established, .negated, .established⟩ := by
  decide

end CnLaw.Semantics.Economic.Price.FineChoice
