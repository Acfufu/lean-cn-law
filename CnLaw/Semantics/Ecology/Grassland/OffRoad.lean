import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国草原法》第55、70条  离路行驶和植被损害

2021-04-29 修正本 https://www.forestry.gov.cn/c/www/gkbmgz/300097.jhtml
以同一事件为单位。否定仅排除此处所问的依据。第70条的修饰范围留待复核。
-/

namespace CnLaw.Semantics.Ecology.Grassland.OffRoad
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Position where
  | breach | reportDuty | followDuty | stop | restore | mayFine | compensate
  deriving Repr, DecidableEq

@[legal_model] def ban : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ 55 "1"
    "除抢险救灾和牧民搬迁的机动车辆外，禁止机动车辆离开道路在草原上行驶，破坏草原植被；").literalModel
    "抢险救灾、牧民搬迁车辆除外。" "核离路行驶破坏植被。" [.breach]

@[legal_model] def banTerms : LegalModel.EnumerationMapping ban :=
  ban.mapSingleExplicit "除抢险救灾和牧民搬迁的机动车辆外，禁止机动车辆离开道路在草原上行驶，破坏草原植被；"
    [.breach]

@[norm_projection] def banProjection : LegalModel.EnumerationProjection ban :=
  banTerms.statement .prohibition "机动车辆驾驶人"
    (decode := banTerms.decodeExact "离开道路在草原上行驶，破坏草原植被"
      "除抢险救灾和牧民搬迁的机动车辆外，禁止机动车辆离开道路在草原上行驶，破坏草原植被；")
    (exceptions := ["抢险救灾和牧民搬迁的机动车辆"])

@[legal_model] def survey : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ 55 "1"
    "因从事地质勘探、科学考察等活动确需离开道路在草原上行驶的，应当事先向所在地县级人民政府草原行政主管部门报告行驶区域和行驶路线，并按照报告的行驶区域和行驶路线在草原上行驶。").literalModel
    "确需离路时事先报告区域和路线，并遵照行驶。" "限地质勘探、科学考察等活动。" [.reportDuty, .followDuty]

@[legal_model] def surveyTerms : LegalModel.EnumerationMapping survey :=
  survey.mapSingleExplicit "因从事地质勘探、科学考察等活动确需离开道路在草原上行驶的，应当事先向所在地县级人民政府草原行政主管部门报告行驶区域和行驶路线，并按照报告的行驶区域和行驶路线在草原上行驶。"
    [.reportDuty, .followDuty]

@[norm_projection] def surveyProjection : LegalModel.EnumerationProjection survey :=
  surveyTerms.statement .duty "因从事地质勘探、科学考察等活动确需离开道路在草原上行驶的单位或个人"
    (decode := surveyTerms.decodeExact "事先向所在地县级人民政府草原行政主管部门报告行驶区域和行驶路线，并按照报告的行驶区域和行驶路线在草原上行驶"
      "因从事地质勘探、科学考察等活动确需离开道路在草原上行驶的，应当事先向所在地县级人民政府草原行政主管部门报告行驶区域和行驶路线，并按照报告的行驶区域和行驶路线在草原上行驶。")
    (prerequisites := ["因从事地质勘探、科学考察等活动确需离开道路在草原上行驶"])
    (proceduralTiming := some "事先")

@[legal_model] def remedies : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ 70 "1"
    "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶，破坏草原植被的，由县级人民政府草原行政主管部门责令停止违法行为，限期恢复植被，可以并处草原被破坏前三年平均产值三倍以上九倍以下的罚款；给草原所有者或者使用者造成损失的，依法承担赔偿责任。").literalModel
    "停止违法、限期恢复、可并罚及有因果损失时赔偿。" "限本条的县级人民政府草原行政主管部门及有关行为人。" [.stop, .restore, .mayFine, .compensate]

@[legal_model] def remediesTerms : LegalModel.EnumerationMapping remedies :=
  remedies.mapSingleExplicit "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶，破坏草原植被的，由县级人民政府草原行政主管部门责令停止违法行为，限期恢复植被，可以并处草原被破坏前三年平均产值三倍以上九倍以下的罚款；给草原所有者或者使用者造成损失的，依法承担赔偿责任。"
    [.stop, .restore, .mayFine, .compensate]

@[norm_projection] def remediesProjection : LegalModel.EnumerationProjection remedies :=
  remediesTerms.statement .penalty "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶，破坏草原植被的行为人"
    (decode := remediesTerms.decodeExact "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶，破坏草原植被的，由县级人民政府草原行政主管部门责令停止违法行为，限期恢复植被，可以并处草原被破坏前三年平均产值三倍以上九倍以下的罚款；给草原所有者或者使用者造成损失的，依法承担赔偿责任"
      "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶，破坏草原植被的，由县级人民政府草原行政主管部门责令停止违法行为，限期恢复植被，可以并处草原被破坏前三年平均产值三倍以上九倍以下的罚款；给草原所有者或者使用者造成损失的，依法承担赔偿责任。")
    (prerequisites := ["非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动",
      "未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶", "破坏草原植被"])
    (quantityConstraint := some "草原被破坏前三年平均产值三倍以上九倍以下")

/-- 报告指事先向所在地县级人民政府草原行政主管部门报告。未报告时
无从比对的区域、路线填待核。损失须与本案行为有因果关系。 -/
@[legal_model] structure Incident where
  motorOffRoad : FactStatus
  rescue : FactStatus
  herderMove : FactStatus
  fieldActivity : FactStatus
  needsOffRoad : FactStatus
  areaReported : FactStatus
  routeReported : FactStatus
  withinArea : FactStatus
  onRoute : FactStatus
  vegetationDamage : FactStatus
  ownerLoss : FactStatus
  userLoss : FactStatus

@[legal_model, legal_non_action] inductive Reading where
  | common
  | activityOnly
  deriving DecidableEq, Repr

/-- 同一段条件文字的两种修饰范围，列出供比较的解释，不主张法条明列两种选择。 -/
@[legal_model] def modifierReadings : LegalModel (List Reading) :=
  remedies.reading.source.literalModel
    "报告或遵行瑕疵可以统摄前两路，也可以仅修饰紧邻的活动一路。"
    "比较第70条前段的句法与第55条后段的报告义务，暂不选定解释。"
    [.common, .activityOnly]
    (methods := [.literal, .systematic])
    (supporting := [⟨survey.reading.source, .relatedProvision, "第55条后段限定报告义务的主体。"⟩])

@[legal_model] def modifierTerms : LegalModel.EnumerationMapping modifierReadings :=
  modifierReadings.mapSingleExplicit
    "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶"
    [.common, .activityOnly]

@[legal_model] def response : LegalModel (Reading → Incident → Position → FactStatus) :=
  remedies.reading.source.literalModel
    "两路均须破坏植被。共同修饰读法对两路均核报告瑕疵，分路读法只对活动一路核此项。"
    "赔偿核同一违法事件造成的所有者或使用者损失。两种读法均供复核。"
    (fun r e =>
      let vehicle := e.motorOffRoad.and (e.rescue.or e.herderMove).not
      let duty := e.fieldActivity.and e.needsOffRoad
      let failure := (e.areaReported.and e.routeReported).not.or (e.withinArea.and e.onRoute).not
      let conduct := match r with
        | .common => (vehicle.or e.fieldActivity).and failure
        | .activityOnly => vehicle.or (e.fieldActivity.and failure)
      let trigger := conduct.and e.vegetationDamage
      fun
        | .breach => vehicle.and e.vegetationDamage
        | .reportDuty | .followDuty => duty
        | .stop | .restore | .mayFine => trigger
        | .compensate => trigger.and (e.ownerLoss.or e.userLoss))
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨ban.reading.source, .relatedProvision, "第55条前段的车辆例外。"⟩,
      ⟨survey.reading.source, .relatedProvision, "后段明列报告对象、内容及遵行义务。"⟩])
    (externalFacts := ["车辆用途、行为及活动性质、确需离路、报告和实际轨迹、植被破坏及因果损失"])

/-- 第70条，none 表示决定不并罚。some f 表示拟并罚 f 分。
产值按被破坏草原前三年合计分数输入，缺证时不推断为零。 -/
@[legal_model] def fineChoice :
    LegalModel (Reading → Incident → Option Nat → Option Nat → FactStatus) :=
  remedies.reading.source.literalModel
    "在本条处置路径内，不并罚或并罚三至九倍均在选择范围内。"
    "只核本条的数额和并罚依据，不审查裁量理由或实际处罚。"
    (fun r e total choice =>
      (response.expected r e .mayFine).and (match choice, total with
        | none, _ => .established
        | some _, none => .undetermined
        | some f, some s => .ofBool (decide (s ≤ f ∧ f ≤ 3 * s))))
    (externalFacts := ["同一受损草原被破坏前三年的产值合计（分）"])

private theorem ban_decode :
    banProjection.decode "离开道路在草原上行驶，破坏草原植被" =
      some [.breach] := by decide +kernel

private theorem survey_decode :
    surveyProjection.decode "事先向所在地县级人民政府草原行政主管部门报告行驶区域和行驶路线，并按照报告的行驶区域和行驶路线在草原上行驶" =
      some [.reportDuty, .followDuty] := by decide +kernel

private theorem remedies_decode :
    remediesProjection.decode "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶，破坏草原植被的，由县级人民政府草原行政主管部门责令停止违法行为，限期恢复植被，可以并处草原被破坏前三年平均产值三倍以上九倍以下的罚款；给草原所有者或者使用者造成损失的，依法承担赔偿责任" =
      some [.stop, .restore, .mayFine, .compensate] := by decide +kernel

/-- 前段的两种例外均不移入后段，后段也不以既成损害为必要条件。 -/
theorem prevention (r : Reading) (e : Incident) :
    (banProjection.decode "离开道路在草原上行驶，破坏草原植被").map (List.map (response.expected r e)) =
      some [(e.motorOffRoad.and (e.rescue.or e.herderMove).not).and e.vegetationDamage] ∧
    (surveyProjection.decode "事先向所在地县级人民政府草原行政主管部门报告行驶区域和行驶路线，并按照报告的行驶区域和行驶路线在草原上行驶").map
      (List.map (response.expected r e)) =
      some [e.fieldActivity.and e.needsOffRoad, e.fieldActivity.and e.needsOffRoad] :=
  by
    rw [ban_decode, survey_decode]
    exact ⟨rfl, rfl⟩

theorem ban_test (r : Reading) (e : Incident) :
    (response.expected r e .breach = .established ↔
      (e.motorOffRoad = .established ∧ e.rescue = .negated ∧ e.herderMove = .negated) ∧
        e.vegetationDamage = .established) ∧
    (response.expected r e .breach = .negated ↔
      (e.motorOffRoad = .negated ∨ e.rescue = .established ∨ e.herderMove = .established) ∨
        e.vegetationDamage = .negated) := by
  simp only [response, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.or_eq_established_iff, and_self]

theorem consequences (r : Reading) (e : Incident) :
    let vehicle := e.motorOffRoad.and (e.rescue.or e.herderMove).not
    let fault := (e.areaReported.and e.routeReported).not.or (e.withinArea.and e.onRoute).not
    let basis := (match r with
      | .common => (vehicle.or e.fieldActivity).and fault
      | .activityOnly => vehicle.or (e.fieldActivity.and fault)).and e.vegetationDamage
    (remediesProjection.decode "非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶，破坏草原植被的，由县级人民政府草原行政主管部门责令停止违法行为，限期恢复植被，可以并处草原被破坏前三年平均产值三倍以上九倍以下的罚款；给草原所有者或者使用者造成损失的，依法承担赔偿责任").map
      (List.map (response.expected r e)) =
      some [basis, basis, basis, basis.and (e.ownerLoss.or e.userLoss)] := by
  rw [remedies_decode]
  cases r <;> rfl

theorem exact_range (r : Reading) (e : Incident) (s f : Nat) :
    fineChoice.expected r e (some s) (some f) =
      if 3 * s ≤ 3 * f ∧ 3 * f ≤ 9 * s then response.expected r e .mayFine else .negated := by
  change (response.expected r e .mayFine).and (.ofBool (decide (s ≤ f ∧ f ≤ 3 * s))) = _
  split
  · rw [decide_eq_true (by omega : s ≤ f ∧ f ≤ 3 * s)]
    exact FactStatus.and_established _
  · rw [decide_eq_false (by omega : ¬ (s ≤ f ∧ f ≤ 3 * s))]
    exact FactStatus.and_negated _

theorem discretion (r : Reading) (e : Incident) (s : Option Nat) (f : Nat) :
    fineChoice.expected r e s none = response.expected r e .mayFine ∧
    (fineChoice.expected r e none (some f) = .undetermined ↔
      response.expected r e .mayFine ≠ .negated) := by
  refine ⟨FactStatus.and_established _, ?_⟩
  change ((response.expected r e .mayFine).and .undetermined = .undetermined ↔ _)
  cases response.expected r e .mayFine <;> decide

/-- 不论车辆是否另属勘探一路，共同修饰读法下成立的并罚依据在分路读法下也成立。 -/
theorem common_sufficient (e : Incident)
    (h : response.expected .common e .mayFine = .established) :
    response.expected .activityOnly e .mayFine = .established := by
  simp only [response, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff] at h ⊢
  exact ⟨h.1.1.elim Or.inl (fun a => Or.inr ⟨a, h.1.2⟩), h.2⟩

/-- 车辆一路已排除时，只要有活动且损害确定，两种读法都只问四项中有无一项不符。 -/
theorem field_test (r : Reading) (e : Incident)
    (hv : e.motorOffRoad = .negated) (ha : e.fieldActivity = .established)
    (hd : e.vegetationDamage = .established) :
    (response.expected r e .stop = .established ↔
      (e.areaReported = .negated ∨ e.routeReported = .negated) ∨
      (e.withinArea = .negated ∨ e.onRoute = .negated)) ∧
    (response.expected r e .stop = .negated ↔
      (e.areaReported = .established ∧ e.routeReported = .established) ∧
      (e.withinArea = .established ∧ e.onRoute = .established)) := by
  cases r <;>
    simp only [response, LawSource.SourceText.literalModel, LegalModel.literal, hv, ha, hd,
      FactStatus.negated_and, FactStatus.negated_or, FactStatus.established_and,
      FactStatus.and_established, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
      FactStatus.and_eq_negated_iff, FactStatus.and_eq_established_iff, and_self]

/-- 普通车辆自愿事先报告且全程遵行，仍造成植被破坏。 -/
@[legal_auxiliary "仅为解释分歧证明和边界算例复用的假设事实输入，不判断任何法律要件"]
private def trip : Incident :=
  ⟨.established, .negated, .negated, .negated, .negated,
   .established, .established, .established, .established, .established,
   .negated, .established⟩

theorem modifier_scope :
    Interpretation.DisagreeOn
      (fun e => response.expected .common e .breach = .established ∧ e.fieldActivity = .negated)
      (fun e => response.expected .common e .mayFine = .established)
      (fun e => response.expected .activityOnly e .mayFine = .established) := by
  exact ⟨trip, ⟨rfl, rfl⟩, Or.inr ⟨rfl, by decide⟩⟩

example : modifierTerms.entries =
    [("非抢险救灾和牧民搬迁的机动车辆离开道路在草原上行驶，或者从事地质勘探、科学考察等活动，未事先向所在地县级人民政府草原行政主管部门报告或者未按照报告的行驶区域和行驶路线在草原上行驶",
      [.common, .activityOnly])] := by decide +kernel

example :
    let e := { trip with onRoute := .undetermined }
    response.expected .common e .mayFine = .undetermined ∧
    response.expected .activityOnly e .mayFine = .established ∧
    response.expected .common { e with areaReported := .negated, withinArea := .undetermined }
      .mayFine = .established := by decide

example :
    modifierReadings.expected.map (fun r => response.expected r trip .mayFine) =
      [.negated, .established] ∧
    response.expected .common trip .stop = .negated ∧
    response.expected .activityOnly trip .compensate = .established ∧
    response.expected .activityOnly { trip with rescue := .established } .stop = .negated ∧
    response.expected .activityOnly { trip with herderMove := .undetermined } .stop =
      .undetermined := by decide

example :
    let e := { trip with
      fieldActivity := .established
      needsOffRoad := .established
      onRoute := .negated
      userLoss := .undetermined }
    response.expected .common e .restore = .established ∧
    response.expected .common e .compensate = .undetermined ∧
    response.expected .common { e with vegetationDamage := .negated } .stop = .negated ∧
    response.expected .common { e with vegetationDamage := .negated } .reportDuty = .established ∧
    response.expected .common { e with onRoute := .undetermined } .stop = .undetermined := by
  decide

example :
    let test := fineChoice.expected .activityOnly trip (some 100)
    test none = .established ∧ test (some 99) = .negated ∧
    test (some 100) = .established ∧ test (some 300) = .established ∧
    test (some 301) = .negated ∧
    fineChoice.expected .activityOnly trip (some 0) (some 0) = .established ∧
    fineChoice.expected .activityOnly trip none (some 0) = .undetermined := by decide

/-- 非例外车辆一路违反禁令时，分路读法肯定并罚依据。
共同读法明确排除这一依据，当且仅当报告及遵行四项全部查实。 -/
theorem scope_boundary (e : Incident)
    (h : response.expected .common e .breach = .established) :
    response.expected .activityOnly e .mayFine = .established ∧
    (response.expected .common e .mayFine = .negated ↔
      (e.areaReported = .established ∧ e.routeReported = .established) ∧
      (e.withinArea = .established ∧ e.onRoute = .established)) := by
  change (e.motorOffRoad.and (e.rescue.or e.herderMove).not).and e.vegetationDamage =
    .established at h
  obtain ⟨hv, hd⟩ := (FactStatus.and_eq_established_iff _ _).mp h
  simp only [response, LawSource.SourceText.literalModel, LegalModel.literal, hv, hd,
    FactStatus.established_or, FactStatus.established_and, FactStatus.and_established,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.and_eq_established_iff, and_self]

end CnLaw.Semantics.Ecology.Grassland.OffRoad
