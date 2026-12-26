import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.FixedFine

/-!
# 国家公园界线标志的设置、保护与责任
《中华人民共和国国家公园法》2025-09-12 通过，依第63条自2026-01-01施行。
国家林草局全文 https://www.forestry.gov.cn/search/642163
一次审查一个行为类型。并存行为分别审查，不累加罚款。
-/
namespace CnLaw.Semantics.NationalPark.BoundaryMarkers
open CnLaw CnLaw.Organization CnLaw.Semantics.FixedFine

/-- 第17条第1款两项职责及第54条不同法律后果的索引。 -/
@[legal_model, legal_non_action] inductive Issue where
  | surveyDuty | markerDuty | stopOrder | remedyOrder | optionalFine | compensation
  deriving DecidableEq, Repr

@[legal_model] def survey : LegalModel (List Issue) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_07_026", "2025-09-12"⟩ (.ordinary 17) "1"
    "设立国家公园后，国家公园所在地省、自治区、直辖市人民政府应当及时组织完成国家公园勘界")
    "设立后所在地省级政府即负及时组织完成勘界的义务。"
    "不以管理机构确定设标需要为前提，不量化及时。" [.surveyDuty]

@[legal_model] def placement : LegalModel (List Issue) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_07_026", "2025-09-12"⟩ (.ordinary 17) "1"
    "国家公园管理机构应当根据保护和管理需要及时设置国家公园界碑界桩、电子标识或者电子围栏等界线标志。")
    "公园设立后管理机构按保护和管理需要及时设标，形式开放。"
    "针对具体设标需求，未核定需求不直接否定职责。" [.markerDuty]
    (supporting := [survey.asRelatedSupport "同款前半句给出设立后的时间前提。"])

@[legal_model] def duties : LegalModel (FactStatus → FactStatus → List (Issue × FactStatus)) :=
  placement.withExpected (fun park need =>
    survey.expected.map (fun i => (i, park)) ++
    placement.expected.map (fun i => (i, park.and need)))

theorem duties_spec (park need : FactStatus) :
    duties.expected park need =
      [(.surveyDuty, park), (.markerDuty,
        if park = .negated ∨ need = .negated then .negated
        else if park = .established ∧ need = .established then .established
        else .undetermined)] := by
  cases park <;> cases need <;> decide

/-- 第17条第2款的五类禁止事由，后两类须另核是否擅自。 -/
@[legal_model, legal_non_action] inductive Ground where
  | damage | alteration | obstruction | removal | relocation
  deriving DecidableEq, Repr

@[legal_model] def grounds : LegalModel (List Ground) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_07_026", "2025-09-12"⟩ (.ordinary 17) "2"
    "禁止损毁、涂改、遮挡或者擅自拆除、移动国家公园界线标志。")
    "擅自共同限定拆除与移动，前三项不附此限定。"
    "针对已识别的一类行为，标志属性和授权事实分别核实。"
    [.damage, .alteration, .obstruction, .removal, .relocation]

@[legal_model] def breach : LegalModel (Ground → FactStatus → FactStatus → FactStatus) :=
  grounds.withExpected (fun kind marker authorized =>
    match kind with
    | .removal | .relocation => marker.and authorized.not
    | _ => marker)

theorem breach_spec (k : Ground) (m a : FactStatus) :
    breach.expected k m a =
      if k = .damage ∨ k = .alteration ∨ k = .obstruction then m
      else if m = .negated ∨ a = .established then .negated
      else if m = .established ∧ a = .negated then .established
      else .undetermined := by
  cases k <;> cases m <;> cases a <;> decide

@[legal_model] def consequences : LegalModel (List Issue) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_07_026", "2025-09-12"⟩ (.ordinary 54) "1"
    "损毁、涂改、遮挡或者擅自拆除、移动国家公园界线标志的，由国家公园管理机构责令停止违法行为、采取补救措施，可以处二万元以下的罚款；造成损失的，依法承担赔偿责任")
    "管理机构责令停止和补救，罚款可选，行为人因该行为造成损失时依法赔偿。"
    "只审本条触发及拟罚金额，零表示不罚。损失须有因果联系，赔偿额另核。"
    [.stopOrder, .remedyOrder, .optionalFine, .compensation]
    (supporting := [grounds.asRelatedSupport "第54条重述第17条第2款的五类禁止事由。"])

/-- 逐项返回命令触发、罚款裁量权和赔偿触发。 -/
@[legal_model] def response :
    LegalModel (Ground → FactStatus → FactStatus → FactStatus → List (Issue × FactStatus)) :=
  consequences.withExpected (fun k m a loss =>
    let v := breach.expected k m a
    consequences.expected.map (fun i => (i, if i = .compensation then v.and loss else v)))

/-- 事实未决返回 none，明确不适用返回 some .outside。 -/
@[legal_model] def proposal :
    LegalModel (Ground → FactStatus → FactStatus → Nat → Option Result) :=
  consequences.withExpected (fun k m a amountFen =>
    match breach.expected k m a with
    | .negated => some .outside
    | .undetermined => none
    | .established => some (inspect (.band true 0 20000) amountFen))

theorem response_spec (k : Ground) (m a loss : FactStatus) :
    let v := breach.expected k m a
    response.expected k m a loss =
      [(.stopOrder, v), (.remedyOrder, v), (.optionalFine, v),
       (.compensation, if loss = .negated then .negated
        else if loss = .established then v
        else if v = .negated then .negated else .undetermined)] := by
  simp only [response, LegalModel.withExpected]
  cases breach.expected k m a <;> cases loss <;> decide

theorem proposal_spec (k : Ground) (m a : FactStatus) (n : Nat) :
    proposal.expected k m a n =
      match breach.expected k m a with
      | .negated => some .outside
      | .undetermined => none
      | .established => some (if n = 0 then .discretionaryOmission
          else if n ≤ 2000000 then .within else .above) := by
  simp only [proposal, LegalModel.withExpected]
  cases breach.expected k m a <;> simp [inspect] <;> (repeat' split) <;> first | rfl | omega

/-- 仅有移动授权时，另行遮挡仍独立评价。 -/
theorem authorization_contrast :
    proposal.expected .relocation .established .established 1 = some .outside ∧
    proposal.expected .relocation .established .undetermined 1 = none ∧
    proposal.expected .obstruction .established .established 1 = some .within ∧
    proposal.expected .removal .negated .undetermined 1 = some .outside := by
  decide

theorem relocation_limits :
    proposal.expected .relocation .established .negated 0 = some .discretionaryOmission ∧
    proposal.expected .relocation .established .negated 2000000 = some .within ∧
    proposal.expected .relocation .established .negated 2000001 = some .above ∧
    response.expected .relocation .established .negated .undetermined =
      [(.stopOrder, .established), (.remedyOrder, .established),
       (.optionalFine, .established), (.compensation, .undetermined)] := by
  decide

theorem loss_contrast :
    response.expected .damage .established .undetermined .established =
      [(.stopOrder, .established), (.remedyOrder, .established),
       (.optionalFine, .established), (.compensation, .established)] ∧
    response.expected .removal .established .undetermined .negated =
      [(.stopOrder, .undetermined), (.remedyOrder, .undetermined),
       (.optionalFine, .undetermined), (.compensation, .negated)] := by
  decide

@[legal_model] def surveyMap : LegalModel.EnumerationMapping survey :=
  survey.mapSingleExplicit "设立国家公园后，国家公园所在地省、自治区、直辖市人民政府应当及时组织完成国家公园勘界" [.surveyDuty]

-- 事项改写超出精确解码范围时返回待核。主体错配仍须在事项可解码时明确拒绝。
@[norm_projection] def surveyProjection : LegalModel.EnumerationProjection survey :=
  surveyMap.statement .duty "国家公园所在地省、自治区、直辖市人民政府"
    (decode := surveyMap.decodeExact "及时组织完成国家公园勘界"
      "设立国家公园后，国家公园所在地省、自治区、直辖市人民政府应当及时组织完成国家公园勘界")
    (prerequisites := ["设立国家公园后"]) (proceduralTiming := some "及时")
    (wrongActors := ["国家公园管理机构"])
    (variants := [(fun t => t.replace "及时" "", none)])

@[legal_model] def placementMap : LegalModel.EnumerationMapping placement :=
  placement.mapSingleExplicit
    "国家公园管理机构应当根据保护和管理需要及时设置国家公园界碑界桩、电子标识或者电子围栏等界线标志" [.markerDuty]

@[norm_projection] def placementProjection : LegalModel.EnumerationProjection placement :=
  placementMap.statement .duty "国家公园管理机构"
    (decode := placementMap.decodeExact
      "根据保护和管理需要及时设置国家公园界碑界桩、电子标识或者电子围栏等界线标志"
      "国家公园管理机构应当根据保护和管理需要及时设置国家公园界碑界桩、电子标识或者电子围栏等界线标志")
    (prerequisites := ["设立国家公园后"]) (proceduralTiming := some "及时")
    (wrongActors := ["国家公园所在地省、自治区、直辖市人民政府"])
    (variants := [(fun _ => "及时设置国家公园界碑界桩", none),
                  (fun t => t.replace "根据保护和管理需要" "", none)])

@[legal_model] def groundsMap : LegalModel.EnumerationMapping grounds :=
  grounds.mapSingleExplicit "禁止损毁、涂改、遮挡或者擅自拆除、移动国家公园界线标志"
    [.damage, .alteration, .obstruction, .removal, .relocation]

@[norm_projection] def groundsProjection : LegalModel.EnumerationProjection grounds :=
  groundsMap.statement .prohibition "任何单位和个人"
    (wrongActors := ["仅国家公园管理机构"])
    (variants := [(fun t => t.replace "擅自" "", none)])

@[legal_model] def consequencesMap : LegalModel.EnumerationMapping consequences :=
  consequences.mapSingleExplicit
    "损毁、涂改、遮挡或者擅自拆除、移动国家公园界线标志的，由国家公园管理机构责令停止违法行为、采取补救措施，可以处二万元以下的罚款；造成损失的，依法承担赔偿责任"
    [.stopOrder, .remedyOrder, .optionalFine, .compensation]

@[norm_projection] def consequencesProjection : LegalModel.EnumerationProjection consequences :=
  consequencesMap.statement .penalty
    "损毁、涂改、遮挡或者擅自拆除、移动国家公园界线标志的行为人"
    (decode := consequencesMap.decodeExact
      "由国家公园管理机构责令停止违法行为、采取补救措施，可以处二万元以下的罚款；造成损失的，依法承担赔偿责任"
      "损毁、涂改、遮挡或者擅自拆除、移动国家公园界线标志的，由国家公园管理机构责令停止违法行为、采取补救措施，可以处二万元以下的罚款；造成损失的，依法承担赔偿责任")
    (prerequisites := ["损毁、涂改、遮挡或者擅自拆除、移动国家公园界线标志"])
    (quantityConstraint := some "二万元以下罚款")
    (wrongActors := ["国家公园管理机构"])
    (variants := [(fun t => t.replace "可以处" "应当处", none),
                  (fun t => t.replace "造成损失的，" "", none)])

end CnLaw.Semantics.NationalPark.BoundaryMarkers
