import CnLaw.Semantics.Economic.AgriProductQuality.OriginLabeling
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国农产品质量安全法》第42、74条：质量标志冒用与销售责任
2022-09-02 修订，2023-01-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html

同一经营者和涉案产品。申请条件、冒用及所售产品上标志的性质各自取证。
只核本条责任组合与拟罚金额，不决定个案处罚或其他法的适用。
-/

namespace CnLaw.Semantics.Economic.AgriProductQuality.MarkSanctions
open CnLaw CnLaw.Organization FactStatus
open CnLaw.Semantics.AgriProductQuality.OriginLabeling

/-- 销售事实和产品冒用标志分别取证，销售者未必亲自冒用。 -/
@[legal_model] structure Evidence where
  operator : FactStatus
  premium : FactStatus
  ownMisuse : FactStatus
  sold : FactStatus
  productMisuse : FactStatus
  geographicalIndication : FactStatus

/-- 地理标志产品保护范围独立于申请资格。最后一项同时指向改正、没收和并处罚款。 -/
@[legal_model] structure Assessment where
  mayApply : FactStatus
  prohibitedMisuse : FactStatus
  stateProtection : FactStatus
  correctionConfiscationAndFine : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def assess : LegalModel (Evidence → Assessment) :=
  ⟨{ source := .inEdition ⟨"cn_05_038", "2022-09-02"⟩ (.ordinary 74) "1"
       "农产品生产经营者冒用农产品质量标志，或者销售冒用农产品质量标志的农产品的，由县级以上地方人民政府农业农村主管部门按照职责责令改正，没收违法所得；"
     methods := [.literal]
     conclusion := "生产经营者本人冒用或销售冒用标志的产品，触发县级以上地方政府农业农村主管部门按职责处理的组合。"
     scopeNote := "结合第42条两款。国家加强地理标志产品保护管理不产生本条独立罚由。"
     externalFacts := ["生产经营者身份、优质标准、本人冒用、销售、产品上冒用标志、地理标志产品身份。"] },
   fun e =>
     let m := qualityMark.expected e.operator e.premium e.ownMisuse
     ⟨m.1, m.2, e.geographicalIndication,
       e.operator.and (m.2.or (e.sold.and e.productMisuse))⟩⟩

theorem assessment_exact (e : Evidence) :
    assess.expected e =
      ⟨if e.operator = .established then e.premium else .undetermined,
       e.ownMisuse, e.geographicalIndication,
       e.operator.and (e.ownMisuse.or (e.sold.and e.productMisuse))⟩ := rfl

theorem trigger_iff (e : Evidence) :
    (assess.expected e).correctionConfiscationAndFine = .established ↔
      e.operator = .established ∧ (e.ownMisuse = .established ∨
        e.sold = .established ∧ e.productMisuse = .established) := by
  simp only [assessment_exact, and_eq_established_iff, or_eq_established_iff]

theorem exclusion_iff (e : Evidence) :
    (assess.expected e).correctionConfiscationAndFine = .negated ↔
      e.operator = .negated ∨ (e.ownMisuse = .negated ∧
        (e.sold = .negated ∨ e.productMisuse = .negated)) := by
  simp only [assessment_exact, and_eq_negated_iff, or_eq_negated_iff]

/-- 即使符合申请条件且本人未冒用，已销售时仍须核实产品上的标志。 -/
theorem eligible_seller (mark gi : FactStatus) :
    assess.expected ⟨.established, .established, .negated, .established, mark, gi⟩ =
      ⟨.established, .negated, gi, mark⟩ := by cases mark <;> rfl

/-- 生产经营者身份被排除，只排除第74条路径。第42条禁止冒用仍可独立命中。 -/
theorem general_ban_survives (q s m g : FactStatus) :
    assess.expected ⟨.negated, q, .established, s, m, g⟩ =
      ⟨.undetermined, .established, g, .negated⟩ := rfl

/-- 所有金额均为分。 -/
@[legal_model] structure Band where
  lowerFen : Nat
  upperFen : Nat
  deriving DecidableEq, Repr

@[legal_model] def tariff : LegalModel (Nat → Band) :=
  ⟨{ source := .inEdition ⟨"cn_05_038", "2022-09-02"⟩ (.ordinary 74) "1"
       "违法生产经营的农产品货值金额不足五千元的，并处五千元以上五万元以下罚款，货值金额五千元以上的，并处货值金额十倍以上二十倍以下罚款。"
     methods := [.literal]
     conclusion := "货值不足五千元用固定闭区间，否则用货值十至二十倍的闭区间。"
     scopeNote := "以违法生产经营的农产品货值计，不扣除或加上没收的违法所得。"
     externalFacts := ["已认定的货值金额（分）。"] },
   fun v => if v < 500000 then ⟨500000, 5000000⟩ else ⟨10 * v, 20 * v⟩⟩

/-- 提案金额是否满足本条的并罚要求。货值待查不代入零，不影响独立的责任事由。 -/
@[legal_model] def checkFine : LegalModel (Evidence → Option Nat → Nat → FactStatus) :=
  ⟨{ source := tariff.reading.source
     methods := [.literal]
     conclusion := "责任事由成立且拟罚金额在区间内才肯定。任一项确定排除则否定。"
     scopeNote := "只检验本条罚款提案，不核算违法所得，不指定裁量点。"
     externalFacts := ["同案事实、可缺失的货值与拟罚金额（分）。"] },
   fun e value fine =>
     (assess.expected e).correctionConfiscationAndFine.and
       (match value with
        | none => if fine < 500000 then .negated else .undetermined
        | some v =>
          let b := tariff.expected v
          if b.lowerFen ≤ fine ∧ fine ≤ b.upperFen then .established else .negated)⟩

theorem bands_exact (v : Nat) :
    (v < 500000 → tariff.expected v = ⟨500000, 5000000⟩) ∧
    (500000 ≤ v → tariff.expected v = ⟨10 * v, 20 * v⟩) := by
  simp only [tariff]
  split <;> constructor <;> intro h <;> first | rfl | omega

theorem fine_iff (e : Evidence) (v f : Nat) :
    checkFine.expected e (some v) f = .established ↔
      (e.operator = .established ∧ (e.ownMisuse = .established ∨
        e.sold = .established ∧ e.productMisuse = .established)) ∧
      ((v < 500000 ∧ 500000 ≤ f ∧ f ≤ 5000000) ∨
       (500000 ≤ v ∧ 10 * v ≤ f ∧ f ≤ 20 * v)) := by
  simp only [checkFine, and_eq_established_iff, trigger_iff]
  by_cases h : v < 500000
  · simp [tariff, h, Nat.not_le.mpr h]
  · simp [tariff, h, Nat.le_of_not_gt h]

theorem missing_value (e : Evidence) (f : Nat) :
    checkFine.expected e none f =
      if (assess.expected e).correctionConfiscationAndFine = .negated ∨ f < 500000
      then .negated else .undetermined := by
  simp only [checkFine]
  by_cases h : f < 500000 <;> cases (assess.expected e).correctionConfiscationAndFine <;> simp [h] <;> rfl

/-- 从低档跨到高档，同一拟罚额在两档都可用只可能是五万元，且高档恰好踩线。 -/
theorem common_fine_iff (e : Evidence) (low high f : Nat)
    (hl : low < 500000) (hh : 500000 ≤ high) :
    (checkFine.expected e (some low) f = .established ∧
     checkFine.expected e (some high) f = .established) ↔
    (assess.expected e).correctionConfiscationAndFine = .established ∧
      high = 500000 ∧ f = 5000000 := by
  rw [fine_iff, fine_iff, ← trigger_iff]
  generalize (assess.expected e).correctionConfiscationAndFine = t
  cases t <;> simp <;> omega

/-- 即使没有货值证据，所有可能的法定区间仍共同排除不足五千元的提案。 -/
theorem below_floor (e : Evidence) (value : Option Nat) (f : Nat) (hf : f < 500000) :
    checkFine.expected e value f = .negated := by
  cases value with
  | none => simp [missing_value, hf]
  | some v =>
    simp only [checkFine, and_eq_negated_iff]
    right
    by_cases h : v < 500000
    · simp [tariff, h, Nat.not_le.mpr hf]
    · have hn : ¬ 10 * v ≤ f := by omega
      simp [tariff, h, hn]

theorem known_value_status (e : Evidence) (v f : Nat) :
    checkFine.expected e (some v) f =
      if (v < 500000 ∧ 500000 ≤ f ∧ f ≤ 5000000) ∨
         (500000 ≤ v ∧ 10 * v ≤ f ∧ f ≤ 20 * v)
      then (assess.expected e).correctionConfiscationAndFine else .negated := by
  simp only [checkFine]
  by_cases h : v < 500000
  · simp [tariff, h, Nat.not_le.mpr h]
    split <;> cases (assess.expected e).correctionConfiscationAndFine <;> rfl
  · simp [tariff, h, Nat.le_of_not_gt h]
    split <;> cases (assess.expected e).correctionConfiscationAndFine <;> rfl

/-- 责任已明而货值待查时，待定恰表示有相反的两种货值补证结果。 -/
theorem pending_completions (e : Evidence) (f : Nat)
    (h : (assess.expected e).correctionConfiscationAndFine = .established) :
    checkFine.expected e none f = .undetermined ↔
      (∃ v, checkFine.expected e (some v) f = .established) ∧
      (∃ w, checkFine.expected e (some w) f = .negated) := by
  constructor
  · intro pending
    have hf : 500000 ≤ f := by
      apply Nat.le_of_not_gt
      intro hlt
      rw [below_floor e none f (by omega)] at pending
      contradiction
    constructor
    · by_cases hu : f ≤ 5000000
      · exact ⟨499999, by rw [fine_iff, ← trigger_iff]; exact ⟨h, .inl ⟨by decide, hf, hu⟩⟩⟩
      · refine ⟨f / 10, ?_⟩
        rw [fine_iff, ← trigger_iff]
        exact ⟨h, .inr (by omega)⟩
    · refine ⟨f + 500000, ?_⟩
      rw [known_value_status, ite_eq_right (by omega)]
  · rintro ⟨⟨v, yes⟩, _⟩
    rw [fine_iff] at yes
    rw [missing_value, h, ite_eq_right]
    simp
    omega

/-- 未亲自冒用的销售者。货值一分之差，原可处的五千元不再位于区间内。 -/
theorem seller_threshold :
    let e : Evidence := ⟨.established, .established, .negated, .established, .established, .negated⟩
    checkFine.expected e (some 499999) 500000 = .established ∧
    checkFine.expected e (some 500000) 500000 = .negated ∧
    checkFine.expected e (some 500000) 10000000 = .established ∧
    checkFine.expected e (some 500000) 10000001 = .negated ∧
    checkFine.expected e (some 500001) 5000000 = .negated ∧
    checkFine.expected e none 500000 = .undetermined := by decide

theorem distinct_evidence :
    let e : Evidence := ⟨.established, .established, .negated, .undetermined, .established, .established⟩
    checkFine.expected e (some 0) 500000 = .undetermined ∧
    checkFine.expected {e with sold := .negated} (some 0) 500000 = .negated ∧
    checkFine.expected {e with ownMisuse := .established} (some 0) 500000 = .established ∧
    checkFine.expected {e with operator := .undetermined, sold := .established}
      (some 500000) 5000000 = .undetermined := by decide

/-! 依次核对第42条第1款两句、第2款和第74条。 -/
@[legal_model, legal_non_action] inductive MarkRule where
  | application | misuseBan | geographicalProtection | combinedSanction
  deriving DecidableEq, Repr

@[legal_model] def application : LegalModel (List MarkRule) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_038", "2022-09-02"⟩ (.ordinary 42) "1"
    "农产品质量符合国家规定的有关优质农产品标准的，农产品生产经营者可以申请使用农产品质量标志。").literalModel
    "达标的生产经营者可申请。" "只核申请，不推定授权。" [.application]

@[legal_model] def applicationMap : LegalModel.EnumerationMapping application :=
  application.mapSingleExplicit
    "农产品质量符合国家规定的有关优质农产品标准的，农产品生产经营者可以申请使用农产品质量标志" [.application]

@[norm_projection] def applicationProjection : LegalModel.EnumerationProjection application :=
  applicationMap.statement .permission "农产品生产经营者"
    (decode := applicationMap.decodeWrapped
      "农产品质量符合国家规定的有关优质农产品标准的，农产品生产经营者可以" "")
    (prerequisites := ["农产品质量符合国家规定的有关优质农产品标准的"])

@[legal_model] def misuseBan : LegalModel (List MarkRule) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_038", "2022-09-02"⟩ (.ordinary 42) "1"
    "禁止冒用农产品质量标志。").literalModel
    "禁止冒用。" "第42条禁令的表述没有第74条的主体限定。" [.misuseBan]

@[legal_model] def misuseMap : LegalModel.EnumerationMapping misuseBan :=
  misuseBan.mapSingleExplicit "禁止冒用农产品质量标志" [.misuseBan]

@[norm_projection] def misuseProjection : LegalModel.EnumerationProjection misuseBan :=
  misuseMap.statement .prohibition "任何单位或个人"
    (decode := misuseMap.decodeWrapped "禁止" "")

@[legal_model] def protection : LegalModel (List MarkRule) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_038", "2022-09-02"⟩ (.ordinary 42) "2"
    "国家加强地理标志农产品保护和管理。").literalModel
    "国家加强保护和管理。" "只识别保护对象。" [.geographicalProtection]

@[legal_model] def protectionMap : LegalModel.EnumerationMapping protection :=
  protection.mapSingleExplicit "国家加强地理标志农产品保护和管理" [.geographicalProtection]

@[norm_projection] def protectionProjection : LegalModel.EnumerationProjection protection :=
  protectionMap.statement .other "国家" (decode := protectionMap.decodeWrapped "国家" "")

@[legal_model] def sanction : LegalModel (List MarkRule) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_038", "2022-09-02"⟩ (.ordinary 74) "1"
    "农产品生产经营者冒用农产品质量标志，或者销售冒用农产品质量标志的农产品的，由县级以上地方人民政府农业农村主管部门按照职责责令改正，没收违法所得；违法生产经营的农产品货值金额不足五千元的，并处五千元以上五万元以下罚款，货值金额五千元以上的，并处货值金额十倍以上二十倍以下罚款。").literalModel
    "两种行为择一，改正、没收与罚款并用。" "并罚区间见 tariff。" [.combinedSanction]

@[legal_model] def sanctionMap : LegalModel.EnumerationMapping sanction :=
  sanction.mapSingleExplicit
    "农产品生产经营者冒用农产品质量标志，或者销售冒用农产品质量标志的农产品的，由县级以上地方人民政府农业农村主管部门按照职责责令改正，没收违法所得；违法生产经营的农产品货值金额不足五千元的，并处五千元以上五万元以下罚款，货值金额五千元以上的，并处货值金额十倍以上二十倍以下罚款"
    [.combinedSanction]

@[norm_projection] def sanctionProjection : LegalModel.EnumerationProjection sanction :=
  sanctionMap.statement .penalty "县级以上地方人民政府农业农村主管部门"
    (decode := sanctionMap.decodeExact "按照职责责令改正，没收违法所得；并处罚款"
      "农产品生产经营者冒用农产品质量标志，或者销售冒用农产品质量标志的农产品的，由县级以上地方人民政府农业农村主管部门按照职责责令改正，没收违法所得；违法生产经营的农产品货值金额不足五千元的，并处五千元以上五万元以下罚款，货值金额五千元以上的，并处货值金额十倍以上二十倍以下罚款")
    (prerequisites := ["农产品生产经营者冒用农产品质量标志，或者销售冒用农产品质量标志的农产品"])
    (quantityConstraint := some "违法生产经营的农产品货值金额不足五千元的，并处五千元以上五万元以下罚款；货值金额五千元以上的，并处货值金额十倍以上二十倍以下罚款")

end CnLaw.Semantics.Economic.AgriProductQuality.MarkSanctions
