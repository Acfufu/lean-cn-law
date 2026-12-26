import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
《中华人民共和国长江保护法》第46、89条，2020-12-26 通过，2021-03-01 施行。
https://www.mee.gov.cn/ywgz/fgbz/fl/202012/t20201227_814985.shtml
-/
namespace CnLaw.Semantics.YangtzeRiver.Phosphorus
open CnLaw CnLaw.Organization

/-- 第46条履行审查的对象。 -/
@[legal_model, legal_non_action] inductive Duty where
  | plan | implementation | stricterLimits | effectiveTotalControl
  | permitConcentration | permitTotal | outletMonitoring | ambientMonitoring | publication
  deriving DecidableEq, Repr

@[legal_model] def ordinary : LegalModel (List Duty) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_019", "2020-12-26"⟩ (.ordinary 46) "1"
    "长江流域省级人民政府制定本行政区域的总磷污染控制方案，并组织实施。").literalModel
    "省级方案与组织实施均须核查。" "限本行政区域。" [.plan, .implementation]

@[legal_model] def ordinaryMap : LegalModel.EnumerationMapping ordinary :=
  .ofEntries [("长江流域省级人民政府制定本行政区域的总磷污染控制方案", [.plan]), ("并组织实施", [.implementation])]

@[norm_projection] def ordinaryProjection : LegalModel.EnumerationProjection ordinary :=
  ordinaryMap.statement .duty "长江流域省级人民政府"
    (decode := ordinaryMap.decodeWrappedParts "，" [("长江流域省级人民政府", ""), ("", "")]) (territorialScope := some "长江流域")

@[legal_model] def enhanced : LegalModel (List Duty) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_019", "2020-12-26"⟩ (.ordinary 46) "1"
    "对磷矿、磷肥生产集中的长江干支流，有关省级人民政府应当制定更加严格的总磷排放管控要求，有效控制总磷排放总量。").literalModel
    "另查加严要求及总量实控。" "限有关省份及生产集中的干支流。"
    [.stricterLimits, .effectiveTotalControl]

@[legal_model] def enhancedMap : LegalModel.EnumerationMapping enhanced :=
  .ofEntries [("对磷矿、磷肥生产集中的长江干支流，有关省级人民政府应当制定更加严格的总磷排放管控要求", [.stricterLimits]),
    ("有效控制总磷排放总量", [.effectiveTotalControl])]

@[norm_projection] def enhancedProjection : LegalModel.EnumerationProjection enhanced :=
  enhancedMap.statement .duty "有关省级人民政府"
    -- 抽取的行为字段保留河段条件，只将主体与“应当”分离。
    (decode := fun text => do
      guard (text == "对磷矿、磷肥生产集中的长江干支流，制定更加严格的总磷排放管控要求，有效控制总磷排放总量")
      let limits ← enhancedMap.decode "对磷矿、磷肥生产集中的长江干支流，有关省级人民政府应当制定更加严格的总磷排放管控要求"
      let control ← enhancedMap.decode "有效控制总磷排放总量"
      return limits ++ control)
    (prerequisites := ["磷矿、磷肥生产集中的长江干支流"]) (territorialScope := some "长江干支流")

example : enhancedProjection.decode
    "对磷矿、磷肥生产集中的长江干支流，制定更加严格的总磷排放管控要求，有效控制总磷排放总量" =
    some [.stricterLimits, .effectiveTotalControl] := by decide +kernel

example : enhancedProjection.decode
    "制定更加严格的总磷排放管控要求，有效控制总磷排放总量" = none := by decide +kernel

example : enhancedProjection.decode
    "对磷矿、磷肥生产集中的长江干支流，制定更加严格的总磷排放管控要求" = none := by decide +kernel

@[legal_model] def enterprise : LegalModel (List Duty) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_019", "2020-12-26"⟩ (.ordinary 46) "2"
    "磷矿开采加工、磷肥和含磷农药制造等企业，应当按照排污许可要求，采取有效措施控制总磷排放浓度和排放总量；对排污口和周边环境进行总磷监测，依法公开监测信息。").literalModel
    "两项许可控制、两处监测和公开分别审查。" "企业范围保留等字。"
    [.permitConcentration, .permitTotal, .outletMonitoring, .ambientMonitoring, .publication]

@[legal_model] def enterpriseMap : LegalModel.EnumerationMapping enterprise :=
  .ofEntries [("磷矿开采加工、磷肥和含磷农药制造等企业，应当按照排污许可要求，采取有效措施控制总磷排放浓度和排放总量",
      [.permitConcentration, .permitTotal]),
    ("对排污口和周边环境进行总磷监测", [.outletMonitoring, .ambientMonitoring]),
    ("依法公开监测信息", [.publication])]

@[norm_projection] def enterpriseProjection : LegalModel.EnumerationProjection enterprise :=
  enterpriseMap.statement .duty "磷矿开采加工、磷肥和含磷农药制造等企业"
    (decode := fun text => do
      let [controls, monitoring] := text.splitOn "；" | none
      let a ← enterpriseMap.decode ("磷矿开采加工、磷肥和含磷农药制造等企业，应当" ++ controls)
      let b ← enterpriseMap.decodeSplit "，" "" "" monitoring
      return a ++ b)

/-- 对流域省政府核查是否有未履行事项。集中河段事实待核时，已履行加严两项仍可排除该处缺漏。 -/
@[legal_model] def provincialGap : LegalModel (FactStatus → (Duty → FactStatus) → FactStatus) :=
  ⟨{ source := ordinary.reading.source
     supporting := [⟨enhanced.reading.source, .relatedProvision, "同款第二句加严要求。"⟩]
     methods := [.literal]
     conclusion := "一般义务始终核查，有关集中河段另加两项。"
     scopeNote := "集中河段含该省与河段有关的认定。"
     externalFacts := ["是否属于有关集中河段，各项履行证据。"] },
   fun concentrated done =>
     (FactStatus.all (ordinary.expected.map done)).not.or
       (concentrated.and (FactStatus.all (enhanced.expected.map done)).not)⟩

@[legal_model] def enterpriseGap : LegalModel (FactStatus → (Duty → FactStatus) → FactStatus) :=
  ⟨{ source := enterprise.reading.source
     methods := [.literal]
     conclusion := "适用企业任一义务未履行即有缺漏。"
     scopeNote := "单独缺漏不推定排放超限。" },
   fun covered done => covered.and (FactStatus.all (enterprise.expected.map done)).not⟩

theorem provincial_review (c : FactStatus) (d : Duty → FactStatus) :
    provincialGap.expected c d =
      ((d .plan).and (d .implementation)).not.or
        (c.and ((d .stricterLimits).and (d .effectiveTotalControl)).not) := by
  change (FactStatus.all [d .plan, d .implementation]).not.or
    (c.and (FactStatus.all [d .stricterLimits, d .effectiveTotalControl]).not) = _
  simp only [FactStatus.all, FactStatus.and_established]

theorem enterprise_review (c : FactStatus) (d : Duty → FactStatus) :
    enterpriseGap.expected c d = c.and (FactStatus.all
      [d .permitConcentration, d .permitTotal, d .outletMonitoring, d .ambientMonitoring,
       d .publication]).not := by rfl

/-- 第89条分别核对两类罚款与严重情节下的备选措施。 -/
@[legal_model, legal_non_action] inductive Consequence where
  | stopOrder
  | companyBand (lowFen highFen : Nat)
  | personalBand (lowFen highFen : Nat)
  | suspensionOption
  | approvedClosureOption
  deriving DecidableEq, Repr

@[legal_model] def sanctions : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_019", "2020-12-26"⟩ (.ordinary 89) "1"
    "长江流域磷矿开采加工、磷肥和含磷农药制造等企业违反本法规定，超过排放标准或者总量控制指标排放含磷水污染物的，由县级以上人民政府生态环境主管部门责令停止违法行为，并处二十万元以上二百万元以下罚款，对直接负责的主管人员和其他直接责任人员处五万元以上十万元以下罚款；情节严重的，责令停产整顿，或者报经有批准权的人民政府批准，责令关闭。").literalModel
    "两个罚款区间按分计，严重时停产整顿与经批准关闭择一。"
    "个人按每位直接负责的主管人员或其他直接责任人员核查。"
    [.stopOrder, .companyBand 20000000 200000000, .personalBand 5000000 10000000,
     .suspensionOption, .approvedClosureOption]

@[legal_model] def sanctionMap : LegalModel.EnumerationMapping sanctions :=
  .ofEntries [("长江流域磷矿开采加工、磷肥和含磷农药制造等企业违反本法规定，超过排放标准或者总量控制指标排放含磷水污染物的，由县级以上人民政府生态环境主管部门责令停止违法行为", [.stopOrder]),
    ("并处二十万元以上二百万元以下罚款", [.companyBand 20000000 200000000]),
    ("对直接负责的主管人员和其他直接责任人员处五万元以上十万元以下罚款",
      [.personalBand 5000000 10000000]),
    ("情节严重的，责令停产整顿", [.suspensionOption]),
    ("或者报经有批准权的人民政府批准，责令关闭", [.approvedClosureOption])]

@[norm_projection] def sanctionProjection : LegalModel.EnumerationProjection sanctions :=
  sanctionMap.statement .penalty "县级以上人民政府生态环境主管部门"
    (decode := fun text => do
      let [base, severe] := text.splitOn "；" | none
      let a ← sanctionMap.decodeWrappedParts "，"
        [("长江流域磷矿开采加工、磷肥和含磷农药制造等企业违反本法规定，超过排放标准或者总量控制指标排放含磷水污染物的，由县级以上人民政府生态环境主管部门", ""),
         ("", ""), ("", "")] base
      let [s, t] := severe.splitOn "，或者" | none
      let b ← sanctionMap.decode s
      let c ← sanctionMap.decode ("或者" ++ t)
      return a ++ b ++ c)
    (prerequisites := ["长江流域磷矿开采加工、磷肥和含磷农药制造等企业违反本法规定，超过排放标准或者总量控制指标排放含磷水污染物"])
    (quantityConstraint := some "二十万元以上二百万元以下；五万元以上十万元以下")

/-- 实测量和适用限值同尺度精确表示，缺任一数记待核。 -/
@[legal_model] def excess : LegalModel (Option (Nat × Nat) → FactStatus) :=
  ⟨{ source := sanctions.reading.source
     methods := [.literal]
     conclusion := "严格超过才命中该项。"
     scopeNote := "每对按独立的共同单位表示，可先通分，不能截尾。" },
   fun pair => match pair with
     | none => .undetermined
     | some (actual, limit) => FactStatus.ofBool (decide (limit < actual))⟩

/-- 同一企业同次排放。是否属于法定企业不以行业举例封闭。 -/
@[legal_model] structure Discharge where
  basinEnterprise : FactStatus
  phosphorusInWater : FactStatus
  standard : Option (Nat × Nat)
  total : Option (Nat × Nat)

@[legal_model] def violation : LegalModel (Discharge → FactStatus) :=
  ⟨{ source := sanctions.reading.source
     supporting := [⟨enterprise.reading.source, .relatedProvision, "第46条第2款的企业控制要求。"⟩]
     methods := [.literal]
     conclusion := "适用企业排放含磷水污染物，超标或超总量任一即构成本条超限。"
     scopeNote := "仅核本条违法构成，不把监测缺漏当作超限。"
     externalFacts := ["主体地域、排放性质、适用标准和总量指标及相应实测值。"] },
   fun x => x.basinEnterprise.and (x.phosphorusInWater.and
     ((excess.expected x.standard).or (excess.expected x.total)))⟩

theorem excess_status (pair : Option (Nat × Nat)) :
    excess.expected pair = match pair with
      | none => FactStatus.undetermined
      | some (a, l) => if a ≤ l then .negated else .established := by
  cases pair with
  | none => rfl
  | some p =>
    rcases p with ⟨a, l⟩
    change FactStatus.ofBool (decide (l < a)) = if a ≤ l then _ else _
    by_cases h : a ≤ l
    · simp [h, Nat.not_lt_of_ge h, FactStatus.ofBool]
    · simp [h, Nat.lt_of_not_ge h, FactStatus.ofBool]

theorem violation_status (x : Discharge) :
    (violation.expected x = .established ↔
      x.basinEnterprise = .established ∧ x.phosphorusInWater = .established ∧
      (excess.expected x.standard = .established ∨ excess.expected x.total = .established)) ∧
    (violation.expected x = .negated ↔
      x.basinEnterprise = .negated ∨ x.phosphorusInWater = .negated ∨
      (excess.expected x.standard = .negated ∧ excess.expected x.total = .negated)) := by
  simp only [violation, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

/-- 输出依次核对停止违法、两笔拟罚金额及两条备选路径的条件。后两项成立只表示可选。 -/
@[legal_model] def review : LegalModel (Discharge → FactStatus → FactStatus → FactStatus →
    Nat → Nat → List FactStatus) :=
  ⟨{ source := sanctions.reading.source
     methods := [.literal]
     conclusion := "责令停止并罚，责任人另罚。严重才进入择一路径，关闭还须有权政府批准。"
     scopeNote := "县级以上人民政府生态环境主管部门适用本条。罚额为分，审查拟罚额是否在档。"
     externalFacts := ["个人直接责任身份、情节严重、有权政府已批准关闭。"] },
   fun x responsible severe approval companyFen personalFen =>
     let v := violation.expected x
     sanctions.expected.map fun consequence => match consequence with
       | .stopOrder => v
       | .companyBand l h => v.and (FactStatus.ofBool (decide (l ≤ companyFen ∧ companyFen ≤ h)))
       | .personalBand l h => (v.and responsible).and
           (FactStatus.ofBool (decide (l ≤ personalFen ∧ personalFen ≤ h)))
       | .suspensionOption => v.and severe
       | .approvedClosureOption => (v.and severe).and approval⟩

theorem review_all (x : Discharge) (r s a : FactStatus) (cFen pFen : Nat) :
    review.expected x r s a cFen pFen =
      let v := violation.expected x
      [v, if 20000000 ≤ cFen ∧ cFen ≤ 200000000 then v else .negated,
       if 5000000 ≤ pFen ∧ pFen ≤ 10000000 then v.and r else .negated,
       v.and s, (v.and s).and a] := by
  change [violation.expected x, (violation.expected x).and (FactStatus.ofBool
    (decide (20000000 ≤ cFen ∧ cFen ≤ 200000000))), ((violation.expected x).and r).and
    (FactStatus.ofBool (decide (5000000 ≤ pFen ∧ pFen ≤ 10000000))),
    (violation.expected x).and s, ((violation.expected x).and s).and a] = _
  by_cases hc : 20000000 ≤ cFen ∧ cFen ≤ 200000000 <;>
    by_cases hp : 5000000 ≤ pFen ∧ pFen ≤ 10000000 <;>
    simp only [hc, hp, decide_true, decide_false, FactStatus.ofBool,
      FactStatus.and_established, FactStatus.and_negated, ite_true, ite_false, and_self]

theorem total_alone (limit : Nat) :
    review.expected ⟨.established, .established, none, some (limit + 1, limit)⟩
      .negated .established .undetermined 20000000 10000000 =
      [.established, .established, .negated, .established, .undetermined] := by
  rw [review_all]
  have h : ¬limit + 1 ≤ limit := by omega
  simp [h, violation, excess_status, FactStatus.and, FactStatus.or]

theorem publication_without_excess (m n : Nat) :
    enterpriseGap.expected .established
      (fun d => if d = .publication then .negated else .established) = .established ∧
    review.expected ⟨.established, .established, some (m, m), some (n, n)⟩
      .established .established .established 20000000 5000000 =
      [.negated, .negated, .negated, .negated, .negated] := by
  constructor
  · decide
  · rw [review_all]
    simp [violation, excess_status, FactStatus.and, FactStatus.or]

example : (let d : Duty → FactStatus := fun t =>
             if t = .stricterLimits then .negated else .established
           [provincialGap.expected .negated d, provincialGap.expected .undetermined d,
            provincialGap.expected .established d]) = [.negated, .undetermined, .established] := by decide

example : review.expected ⟨.established, .established, some (1, 1), none⟩
    .established .undetermined .negated 19999999 5000000 =
    [.undetermined, .negated, .undetermined, .undetermined, .negated] := by decide

example : (let check := review.expected ⟨.established, .established, some (2, 1), none⟩
             .established .established .established
           [check 200000000 4999999, check 200000001 10000000, check 20000000 10000001]) =
    [[.established, .established, .negated, .established, .established],
     [.established, .negated, .established, .established, .established],
     [.established, .established, .negated, .established, .established]] := by decide

/-- 单查拟加处的严重情节措施是否合于第89条。两种措施各自可选不等于可并处。 -/
@[legal_model] def additionalOrder :
    LegalModel (Discharge → FactStatus → FactStatus → Bool → Bool → FactStatus) :=
  ⟨{ source := sanctions.reading.source
     methods := [.literal]
     conclusion := "严重时择一，选关闭另须批准；其余情形不加处这两项。"
     scopeNote := "末两参数是拟决定是否含停产整顿、关闭。只核本条额外措施部分。" },
   fun x severe approval suspend close =>
     let trigger := (violation.expected x).and severe
     match suspend, close with
     | true, true => .negated
     | false, false => trigger.not
     | true, false => trigger
     | false, true => trigger.and approval⟩

theorem order_choices (x : Discharge) (s a : FactStatus) :
    let test := additionalOrder.expected x s a
    let serious := (violation.expected x).and s
    [test false false, test true false, test false true, test true true] =
      [serious.not, serious, serious.and a, .negated] := by rfl

example : (let test := additionalOrder.expected
             ⟨.established, .established, some (2, 1), none⟩ .established .undetermined
           [test false false, test true false, test false true, test true true]) =
    [.negated, .established, .undetermined, .negated] := by decide

-- 仅超排放标准，情节严重但未获批准。停产整顿可选，直接关闭不合条件。
example : (let test := additionalOrder.expected
             ⟨.established, .established, some (2, 1), some (1, 1)⟩ .established .negated
           [test true false, test false true, test true true]) =
    [.established, .negated, .negated] := by decide

theorem missing_duty_iff (covered : FactStatus) (d : Duty → FactStatus) :
    enterpriseGap.expected covered d = .established ↔
      covered = .established ∧ (d .permitConcentration = .negated ∨ d .permitTotal = .negated ∨
        d .outletMonitoring = .negated ∨ d .ambientMonitoring = .negated ∨
        d .publication = .negated) := by
  rw [enterprise_review]
  simp [FactStatus.all, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_negated_iff]

example : review.expected ⟨.established, .established, some (101, 100), some (0, 0)⟩
    .undetermined .negated .established 20000000 5000000 =
    [.established, .established, .undetermined, .negated, .negated] := by decide

example : review.expected ⟨.undetermined, .negated, some (101, 100), none⟩
    .established .established .established 20000000 5000000 =
    [.negated, .negated, .negated, .negated, .negated] := by decide

end CnLaw.Semantics.YangtzeRiver.Phosphorus
