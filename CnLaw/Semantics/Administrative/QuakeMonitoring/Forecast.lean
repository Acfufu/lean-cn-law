import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国防震减灾法》从台网建设到震情会商
2008-12-27 修订，2009-05-01 施行。https://www.fmx.gov.cn/content/2026/789409.html
第20、21、23条核建设、运行和保护，第25至28条核报送、接收和报前程序。
每次针对同一事项。事实缺证或相抵记未定。只核所列条件，不判断处罚或发布权。
-/
namespace CnLaw.Semantics.QuakeMonitoring.Forecast
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的成立条件，避免在各证明中展开内核模式匹配"]
private theorem anyKnown (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_model, legal_non_action] inductive ConstructionBasis where
  | law | regulation | nationalStandard
  deriving DecidableEq

@[legal_model] def bases : LegalModel (List ConstructionBasis) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 20 "1"
       "地震监测台网的建设，应当遵守法律、法规和国家有关标准，保证建设质量。"
     methods := [.literal]
     conclusion := "三类依据都要遵守，另须保证建设质量。"
     scopeNote := "仅核地震监测台网建设，不判断谁须建网。"
     externalFacts := ["各类适用规范的遵守情况及建设质量。"] },
   [.law, .regulation, .nationalStandard]⟩

@[legal_model] def basisTerms : LegalModel.EnumerationMapping bases :=
  { entries := [("法律", [.law]), ("法规", [.regulation]), ("国家有关标准", [.nationalStandard])] }

@[legal_model] def construction :
    LegalModel ((ConstructionBasis → FactStatus) → FactStatus → FactStatus) :=
  ⟨bases.reading, fun met quality => bases.expected.foldr (fun b rest => (met b).and rest) quality⟩

theorem quake_construction_iff (met : ConstructionBasis → FactStatus) (q : FactStatus) :
    construction.expected met q = .established ↔
      met .law = .established ∧ met .regulation = .established ∧
      met .nationalStandard = .established ∧ q = .established := by
  simp only [construction, bases, List.foldr, FactStatus.and_eq_established_iff]

/-- 中止和终止可能发生于不同时点，各自核实是否擅自。 -/
@[legal_model, legal_action] inductive Interruption where
  | suspend | terminate
  deriving DecidableEq

@[legal_model] def interruptions : LegalModel (List Interruption) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 21 "1"
       "地震监测台网不得擅自中止或者终止运行。"
     methods := [.literal]
     conclusion := "擅自同时限定中止和终止，分别核实后任一命中即可。"
     scopeNote := "限台网运行，不判断具体授权手续。"
     externalFacts := ["各行为是否发生及该次行为是否擅自。"] },
   [.suspend, .terminate]⟩

@[legal_model] def interruptionTerms : LegalModel.EnumerationMapping interruptions :=
  { entries := [("中止", [.suspend]), ("终止", [.terminate])] }

@[legal_model] def interruptionActions : LegalModel (Interruption → List Shared.ActionVocabulary.Action) :=
  ⟨interruptions.reading, fun _ => [.conduct]⟩

@[legal_model] def outage :
    LegalModel ((Interruption → FactStatus) → (Interruption → FactStatus) → FactStatus) :=
  ⟨interruptions.reading, fun occurred unauthorized =>
    interruptions.expected.foldr (fun i rest => ((occurred i).and (unauthorized i)).or rest) .negated⟩

theorem quake_outage_iff (o u : Interruption → FactStatus) :
    outage.expected o u = .established ↔
      (o .suspend = .established ∧ u .suspend = .established) ∨
      (o .terminate = .established ∧ u .terminate = .established) := by
  simp only [outage, interruptions, List.foldr, anyKnown, FactStatus.and_eq_established_iff,
    reduceCtorEq, or_false]

@[legal_model, legal_action] inductive FacilityAct where
  | seize | damage | dismantle | move
  deriving DecidableEq

@[legal_model] def acts : LegalModel (List FacilityAct) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 23 "2"
       "任何单位和个人不得侵占、毁损、拆除或者擅自移动地震监测设施。"
     methods := [.literal]
     conclusion := "擅自只限定移动。侵占、毁损、拆除各自命中禁令。"
     scopeNote := "任何单位和个人对地震监测设施的行为，仅查本句。"
     externalFacts := ["各行为及移动是否擅自。"] },
   [.seize, .damage, .dismantle, .move]⟩

@[legal_model] def actTerms : LegalModel.EnumerationMapping acts :=
  { entries := [("侵占", [.seize]), ("毁损", [.damage]), ("拆除", [.dismantle]), ("移动", [.move])] }

-- 共享词汇只标抽象行为。毁损、中止与终止的具体含义由本条的动作类型保留。
@[legal_model] def facilityActions : LegalModel (FacilityAct → List Shared.ActionVocabulary.Action) :=
  ⟨acts.reading, fun
    | .seize => [.encroach]
    | .damage => [.conduct]
    | .dismantle => [.remove]
    | .move => [.change]⟩

@[legal_model] def facilityBan : LegalModel ((FacilityAct → FactStatus) → FactStatus → FactStatus) :=
  ⟨acts.reading, fun occurred unauthorizedMove =>
    acts.expected.foldr (fun a rest =>
      (if a = .move then (occurred a).and unauthorizedMove else occurred a).or rest) .negated⟩

theorem quake_facility_ban_iff (f : FacilityAct → FactStatus) (u : FactStatus) :
    facilityBan.expected f u = .established ↔
      f .seize = .established ∨ f .damage = .established ∨ f .dismantle = .established ∨
      (f .move = .established ∧ u = .established) := by
  simp [facilityBan, acts, anyKnown, FactStatus.and_eq_established_iff]

theorem quake_move_only (u : FactStatus) :
    facilityBan.expected (fun a => if a = .move then .established else .negated) u = u := by
  cases u <;> decide

/-- 两项禁令的并集，保留各自的独立依据。 -/
@[legal_model] def protection : LegalModel ((FacilityAct → FactStatus) → FactStatus → FactStatus →
    FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 23 "3"
       "任何单位和个人不得危害地震观测环境。"
     methods := [.literal, .systematic]
     conclusion := "危害观测环境独立命中禁令，无须同时侵害设施。"
     scopeNote := "不判断保护区划定或工程补救。"
     supporting := [⟨acts.reading.source, .relatedProvision, "设施行为另受第二款限制。"⟩]
     externalFacts := ["设施行为、移动是否擅自及环境危害。"] },
   fun f u harm => harm.or (facilityBan.expected f u)⟩

theorem quake_environment_independent (f : FacilityAct → FactStatus) (u h : FactStatus) :
    protection.expected f u h = .established ↔
      h = .established ∨ facilityBan.expected f u = .established := by
  exact anyKnown _ _

/-- 同一份报送须同时满足去向和及时性。主体不明或不符时不评价该主体的履行。 -/
@[legal_model] def localRelay : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 25 "2"
       "县级以上地方人民政府负责管理地震工作的部门或者机构，应当将地震监测信息及时报送上一级人民政府负责管理地震工作的部门或者机构。"
     methods := [.literal]
     conclusion := "地方地震工作部门或机构向上一级对应部门或机构及时报送。"
     scopeNote := "地方限县级以上，不把上一级一律认作省级。"
     externalFacts := ["报送主体符合本款、报给上一级对应机关、报送及时。"] },
   fun actor nextLevel timely =>
     if actor = .established then nextLevel.and timely else .undetermined⟩

@[legal_model, legal_non_action] inductive Installation where
  | dedicatedNetwork | strongMotionFacility
  deriving DecidableEq

@[legal_model] def installations : LegalModel (List Installation) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 25 "3"
       "专用地震监测台网和强震动监测设施的管理单位，应当将地震监测信息及时报送所在地省、自治区、直辖市人民政府负责管理地震工作的部门或者机构。"
     methods := [.literal]
     conclusion := "管理任一种设施的单位都须及时报给所在地省级地震工作部门或机构。"
     scopeNote := "仅核本款报送履行，身份不符或不明时留待核实。"
     externalFacts := ["管理关系、是否向所在地省级对应机关报送、是否及时。"] },
   [.dedicatedNetwork, .strongMotionFacility]⟩

@[legal_model] def installationTerms : LegalModel.EnumerationMapping installations :=
  { entries := [("专用地震监测台网", [.dedicatedNetwork]), ("强震动监测设施", [.strongMotionFacility])] }

@[legal_model] def operatorRelay :
    LegalModel ((Installation → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨installations.reading, fun manages provincial timely =>
    let actor := installations.expected.foldr (fun i rest => (manages i).or rest) .negated
    if actor = .established then provincial.and timely else .undetermined⟩

theorem quake_local_relay_iff (a n t : FactStatus) :
    localRelay.expected a n t = .established ↔
      a = .established ∧ n = .established ∧ t = .established := by
  cases a <;> cases n <;> cases t <;> decide

theorem quake_operator_relay_iff (m : Installation → FactStatus) (p t : FactStatus) :
    operatorRelay.expected m p t = .established ↔
      (m .dedicatedNetwork = .established ∨ m .strongMotionFacility = .established) ∧
      p = .established ∧ t = .established := by
  simp [operatorRelay, installations, anyKnown]
  split <;> simp_all [FactStatus.and_eq_established_iff]

theorem quake_relay_unverified (a n p t : FactStatus) (m : Installation → FactStatus)
    (ha : a ≠ .established) (hd : m .dedicatedNetwork ≠ .established)
    (hs : m .strongMotionFacility ≠ .established) :
    localRelay.expected a n t = .undetermined ∧ operatorRelay.expected m p t = .undetermined := by
  simp [localRelay, operatorRelay, installations, ha, anyKnown, hd, hs]

/-- 例如县级机关的上一级是市级，向该市及时报送不能代替管理单位的省级报送。 -/
theorem quake_distinct_recipients (other : FactStatus) :
    localRelay.expected .established .established .established = .established ∧
    operatorRelay.expected (fun | .dedicatedNetwork => .established | _ => other)
      .negated .established = .negated := by
  cases other <;> decide

/-- 一次报告的去向。前两项可以重合，中央路径须直接报告。 -/
@[legal_model] structure Destination where
  home : FactStatus
  predicted : FactStatus
  directCentral : FactStatus

@[legal_model] def prediction : LegalModel (Destination → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 26 "2"
       "其他单位和个人通过研究提出的地震预测意见，应当向所在地或者所预测地的县级以上地方人民政府负责管理地震工作的部门或者机构书面报告，或者直接向国务院地震工作主管部门书面报告。"
     methods := [.literal]
     conclusion := "所在地、所预测地两条地方路径和直接向中央主管部门报告均须书面。"
     scopeNote := "只核其他单位和个人通过研究提出地震预测意见的报告形式和去向。"
     externalFacts := ["地方路径均须为相应地点县级以上地震工作部门或机构，中央路径为直接向国务院地震工作主管部门报告，另核书面形式。"] },
   fun d written => written.and (d.home.or (d.predicted.or d.directCentral))⟩

theorem quake_prediction_written_iff (d : Destination) (w : FactStatus) :
    prediction.expected d w = .established ↔ w = .established ∧
      (d.home = .established ∨ d.predicted = .established ∨ d.directCentral = .established) := by
  simp only [prediction, FactStatus.and_eq_established_iff, anyKnown]

/-- 对本款收件机关，核收到书面报告后有无遗漏。 -/
@[legal_model] def receipt : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 26 "2"
       "收到书面报告的部门或者机构应当进行登记并出具接收凭证。"
     methods := [.literal]
     conclusion := "收到书面报告触发登记与出具接收凭证两项义务，缺一即有遗漏。"
     scopeNote := "仅核本款所指部门或机构。送出不推定收到。"
     supporting := [⟨prediction.reading.source, .relatedProvision, "确定书面报告及接收机关。"⟩]
     externalFacts := ["收到该书面报告、登记、出具接收凭证。"] },
   fun received registered issued => received.and (registered.and issued).not⟩

theorem quake_receipt_omission_iff (r g i : FactStatus) :
    receipt.expected r g i = .established ↔
      r = .established ∧ (g = .negated ∨ i = .negated) := by
  cases r <;> cases g <;> cases i <;> decide

@[legal_model] def anomaly : LegalModel (Destination → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 27 "1"
       "观测到可能与地震有关的异常现象的单位和个人，可以向所在地县级以上地方人民政府负责管理地震工作的部门或者机构报告，也可以直接向国务院地震工作主管部门报告。"
     methods := [.literal]
     conclusion := "明示可向所在地县级以上地震工作部门或机构报告，也可直接向国务院地震工作主管部门报告。"
     scopeNote := "仅核观测到可能与地震有关的异常现象者的明示可选去向，不推导其他途径违法。"
     externalFacts := ["同一次报告的实际去向、地域和机关资格。"] },
   fun d => d.home.or d.directCentral⟩

theorem quake_anomaly_routes (d : Destination) :
    anomaly.expected d = .established ↔ d.home = .established ∨ d.directCentral = .established := by
  exact anyKnown _ _

/-- 所预测地单独成立可区分两条规定。两者都未列为向社会发布的授权。 -/
theorem quake_predicted_place_only (w : FactStatus) :
    let d : Destination := ⟨.negated, .established, .negated⟩
    prediction.expected d w = w ∧ anomaly.expected d = .negated := by
  cases w <;> decide

@[legal_model] def investigation : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 27 "2"
       "国务院地震工作主管部门和县级以上地方人民政府负责管理地震工作的部门或者机构接到报告后，应当进行登记并及时组织调查核实。"
     methods := [.literal]
     conclusion := "收到异常报告后须登记且及时组织调查核实，报告人可以选择是否报告。"
     scopeNote := "限本款机关，不以报告人书面提交或调查已有结论为前提。"
     supporting := [⟨anomaly.reading.source, .relatedProvision, "前款识别报告内容，不另设收件地域门槛。"⟩]
     externalFacts := ["机关接报、登记、及时组织调查核实。"] },
   fun received registered investigated => received.and (registered.and investigated)⟩

theorem quake_anomaly_response_iff (r g t : FactStatus) :
    investigation.expected r g t = .established ↔
      r = .established ∧ g = .established ∧ t = .established := by
  simp only [investigation, FactStatus.and_eq_established_iff]

/-- 对已报本级政府的一次会商，后三项分别查报送前的完成情况，事后补作不算。 -/
@[legal_model] def beforeSubmission :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_033", "2009-05-01"⟩ 28 "1"
       "国务院地震工作主管部门和省、自治区、直辖市人民政府负责管理地震工作的部门或者机构，应当组织召开震情会商会，必要时邀请有关部门、专家和其他有关人员参加，对地震预测意见和可能与地震有关的异常现象进行综合分析研究，形成震情会商意见，报本级人民政府；经震情会商形成地震预报意见的，在报本级人民政府前，应当进行评审，作出评审结果，并提出对策建议。"
     methods := [.literal]
     conclusion := "会商形成地震预报意见才触发本句报前要求，另查报前是否缺评审、评审结果或对策建议。"
     scopeNote := "限国务院地震工作主管部门和省级地震工作部门或机构的会商，不判断会议组成或发布。"
     assumptions := ["同一次评审若报前已出结果却确认未评审，履行证据相抵，遗漏判断未定。"]
     externalFacts := ["形成预报意见、报前进行评审、报前作出评审结果、报前提出对策建议。"] },
   fun forecast reviewed result advice =>
     let missing := (reviewed.and (result.and advice)).not
     (forecast, if reviewed = .negated ∧ result = .established then .undetermined
                else forecast.and missing)⟩

theorem quake_pre_submission_omission (f r s a : FactStatus) :
    (beforeSubmission.expected f r s a).2 = .established ↔
      ¬ (r = .negated ∧ s = .established) ∧
      f = .established ∧ (r = .negated ∨ s = .negated ∨ a = .negated) := by
  cases f <;> cases r <;> cases s <;> cases a <;> decide

/-- 报前手续是否完成，不改变预报意见是否已经形成。 -/
theorem quake_pre_submission_trigger (f r s a : FactStatus) :
    (beforeSubmission.expected f r s a).1 = f := by
  rfl

theorem quake_pre_submission_omission_negated (f r s a : FactStatus) :
    (beforeSubmission.expected f r s a).2 = .negated ↔
      ¬ (r = .negated ∧ s = .established) ∧
      (f = .negated ∨ (r = .established ∧ s = .established ∧ a = .established)) := by
  cases f <;> cases r <;> cases s <;> cases a <;> decide

/-- 评审记录相抵，或既不能确认遗漏也不能排除遗漏时，结论待核。 -/
theorem quake_pre_submission_omission_undetermined (f r s a : FactStatus) :
    (beforeSubmission.expected f r s a).2 = .undetermined ↔
      (r = .negated ∧ s = .established) ∨
      (f ≠ .negated ∧ ¬ (r = .established ∧ s = .established ∧ a = .established) ∧
        ¬ (f = .established ∧ (r = .negated ∨ s = .negated ∨ a = .negated))) := by
  cases f <;> cases r <;> cases s <;> cases a <;> decide

-- 三项齐备时仍有义务，若把已履行误记为未触发，第一列会变成否定。
example : beforeSubmission.expected .established .established .established .established =
    (.established, .negated) := by rfl

-- 仅建议待核时，若把证据不足误记为无遗漏，第二列会变成否定。
example : beforeSubmission.expected .established .established .established .undetermined =
    (.established, .undetermined) := by rfl

theorem quake_review_conflict (f a : FactStatus) :
    beforeSubmission.expected f .negated .established a = (f, .undetermined) := by
  rfl

theorem quake_review_uncertain (a : FactStatus) :
    beforeSubmission.expected .undetermined .established .negated a =
      (.undetermined, .undetermined) := by
  cases a <;> decide

example : beforeSubmission.expected .established .established .established .negated =
    (.established, .established) := by rfl
example : beforeSubmission.expected .negated .negated .negated .negated =
    (.negated, .negated) := by rfl

-- 按条文顺序分别固定主引和辅引位置。
example :
    let readings := [bases.reading, construction.reading, interruptions.reading,
      interruptionActions.reading, outage.reading, acts.reading, facilityActions.reading,
      facilityBan.reading, protection.reading, localRelay.reading, installations.reading,
      operatorRelay.reading, prediction.reading, receipt.reading, anomaly.reading,
      investigation.reading, beforeSubmission.reading]
    readings.map (fun r => (r.source :: r.supporting.map (·.source)).map
      (fun s => (s.provision.article, s.provision.paragraph))) =
      [[(20,"1")], [(20,"1")], [(21,"1")], [(21,"1")], [(21,"1")],
       [(23,"2")], [(23,"2")], [(23,"2")], [(23,"3"), (23,"2")],
       [(25,"2")], [(25,"3")], [(25,"3")], [(26,"2")], [(26,"2"), (26,"2")],
       [(27,"1")], [(27,"2"), (27,"1")], [(28,"1")]] := by rfl

end CnLaw.Semantics.QuakeMonitoring.Forecast
