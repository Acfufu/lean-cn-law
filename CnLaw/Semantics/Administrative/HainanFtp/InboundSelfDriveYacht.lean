import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Administrative.Customs.Guarantee
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港自驾游进境游艇管理若干规定》进境自驾游游艇免担保变通与监管闭环

- **正式法名**：《海南自由贸易港自驾游进境游艇管理若干规定》（海南自由贸易港法规，待补充全国目录键 `hainan_ftp_inbound_yacht_2025`）
- **法源版本**：2024年12月28日海南省第七届人民代表大会常务委员会第十五次会议通过，2025年1月27日国务院批准，海南省人民代表大会常务委员会公告第65号于2025年1月27日公布，自2025年1月27日起施行
- **规范依据**：依据《中华人民共和国海南自由贸易港法》，遵循《中华人民共和国海关法》《中华人民共和国海关事务担保条例》等法律、行政法规基本原则制定（第1条）
- **阅读导航**：
  1. 第2条：经核准从海南自由贸易港进境的自驾游游艇，免予为游艇向海关提供担保；未核准不豁免，核准事实未决返回 `none`（fail-closed）；
  2. 第4条至第6条、第8条：抵离口岸报告与航行线路申报、办结出境手续后直接出境及核准例外、规定区域停靠与不可抗力/临时停靠报告、封存物品与燃料备件监管、规定期限内复出境与逾期处置；
  3. 第9条至第10条：海关另有规定优先适用与违法行为处罚转致接口；
  4. 上位法点对点桥接：《海关法》第66、68条一般担保放行与法定担保形式（`Customs.Guarantee.dutyRule`、`formRule`）对照第2条免担保变通；《立法法》第84条第3款（`LocalLegislation.art84SpecialAuthorizedRegValid`）对照海南自由贸易港法规授权边界。

## 模型边界
- 第2条免除的是“为游艇”向海关提供的担保，不当然免除游艇所载物品、乘员或其他海关手续义务。
- 第4条至第6条、第8条中的“核准”“同意”“规定期限”“规定区域”“规定申报”等均由有权机关依配套规范个案核定；外部事实未查明时，例外分支不得推定成立。
- 第9条、第10条仅刻画特别规定优先与处罚转致接口，不另行设定处罚种类、幅度或管辖分工。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.InboundSelfDriveYacht

open CnLaw CnLaw.LawSource CnLaw.Interpretation CnLaw.Organization

/-! ## 一、法源定位、输出分类与监管节点 -/

@[legal_auxiliary "《海南自由贸易港自驾游进境游艇管理若干规定》（2025-01-27）待登记法源构造辅助"]
private def yachtProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_inbound_yacht_2025" "海南自由贸易港自驾游进境游艇管理若干规定",
   "2025-01-27", .ordinary article, paragraph⟩

@[legal_auxiliary "第2条经核准进境自驾游游艇担保地位分类结果"]
inductive YachtGuaranteePosition where
  | exempted | notExempted
  deriving DecidableEq, Repr

@[legal_auxiliary "第4条第2款办结出境手续后航行去向分类结果"]
inductive PostExitRouting where
  | directExit | approvedSpecialStop
  deriving DecidableEq, Repr

@[legal_auxiliary "第5条游艇停靠合规状态分类结果"]
inductive BerthingStatus where
  | prescribedArea | forceMajeureDesignatedArea | temporaryPublishedPoint | nonCompliant
  deriving DecidableEq, Repr

@[legal_auxiliary "第8条进境自驾游游艇复出境期限状态分类结果"]
inductive ReExportStatus where
  | timelyReExport | overdueHandled
  deriving DecidableEq, Repr

@[legal_auxiliary "第4至6、8条进境自驾游游艇监管闭环节点分类结果"]
inductive SupervisionDuty where
  | arrivalDepartureReport | routeAndCargoDeclaration | entryExitFormalities
  | postExitDirectDeparture | prescribedAreaBerthing | temporaryBerthingReport
  | sealedGoodsNoUnsealing | suppliesNoUndeclaredChange | timelyReExport
  deriving DecidableEq, Repr

/-! ## 二、第2条：经核准进境自驾游游艇免予提供游艇担保 -/

@[legal_model] def art2GuaranteePosition? (approved : Option Bool) : Option YachtGuaranteePosition :=
  match approved with
  | some true => some .exempted
  | some false => some .notExempted
  | none => none

@[legal_model] def art2GuaranteePositionModel :
    LegalModel (Option Bool → Option YachtGuaranteePosition) :=
  ⟨{ source := ⟨yachtProvision 2 "1", "经核准从海南自由贸易港进境的自驾游游艇，免予为游艇向海关提供担保。"⟩
     methods := [.literal]
     conclusion := "经核准从海南自由贸易港进境的自驾游游艇免予为游艇向海关提供担保；未核准不豁免，核准事实未决返回 none。"
     scopeNote := "豁免对象限于游艇本身的担保，不当然免除游艇所载物品、乘员或其他海关义务。"
     assumptions := ["“经核准”以有权机关核准事实经核定为前提。"]
     externalFacts := ["自驾游游艇是否经核准从海南自由贸易港进境。"] }, art2GuaranteePosition?⟩

theorem art2_guarantee_position_boundary :
    art2GuaranteePosition? (some true) = some .exempted ∧
    art2GuaranteePosition? (some false) = some .notExempted ∧
    art2GuaranteePosition? none = none := by
  decide

/-! ## 三、第4条至第6条、第8条：进境自驾游游艇监管闭环 -/

@[legal_model] def art4ArrivalClearance (reportTime declaration formalities inspection : FactStatus) : FactStatus :=
  FactStatus.all [reportTime, declaration, formalities, inspection]

@[legal_model] def art4ArrivalClearanceModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 4 "1", "自驾游进境游艇在抵达、离开口岸前，应当按照有关规定，向海关、边检、海事等口岸查验机构报告抵达、离开口岸的时间和停留地点，如实申报游艇、乘员、载运物品信息以及航行计划线路等，办理进出境手续，接受口岸查验机构检查和检疫。"⟩
     methods := [.literal]
     conclusion := "抵离口岸前须报告时间与停留地点、如实申报游艇乘员载运物品及航行计划线路、办理进出境手续并接受检查检疫，四项均为确立通关合规的必要条件。"
     scopeNote := "不替代口岸查验机构对申报内容真实性及检疫结果的实质认定。"
     externalFacts := ["抵离报告、信息申报、进出境手续办理及检查检疫配合的实际完成状态。"] }, art4ArrivalClearance⟩

theorem art4_arrival_clearance_boundary :
    art4ArrivalClearance .established .established .established .established = .established ∧
    art4ArrivalClearance .negated .established .established .established = .negated := by
  decide

@[legal_model] def art4PostExitRouting? (exitFormalitiesCompleted : Bool)
    (specialStopApproved : Option Bool) : Option PostExitRouting :=
  if !exitFormalitiesCompleted then none
  else match specialStopApproved with
  | some true => some .approvedSpecialStop
  | _ => some .directExit

@[legal_model] def art4PostExitRoutingModel :
    LegalModel (Bool → Option Bool → Option PostExitRouting) :=
  ⟨{ source := ⟨yachtProvision 4 "2", "自驾游进境游艇办理出境手续后应当直接出境，除口岸查验机构核准的特殊情况外，不得再停靠其他码头或者泊位。"⟩
     methods := [.literal]
     conclusion := "办结出境手续后默认直接出境；仅经口岸查验机构核准的特殊情况可停靠其他码头或泊位；未办结出境手续返回 none。"
     scopeNote := "未取得核准或核准事实不明时不推定例外，回归直接出境要求。"
     externalFacts := ["是否已办结出境手续；是否存在口岸查验机构核准的特殊情况。"] }, art4PostExitRouting?⟩

theorem art4_post_exit_boundary :
    art4PostExitRouting? true (some true) = some .approvedSpecialStop ∧
    art4PostExitRouting? true (some false) = some .directExit ∧
    art4PostExitRouting? true none = some .directExit ∧
    art4PostExitRouting? false (some true) = none := by
  decide

@[legal_model] def art5BerthingStatus (inPrescribedArea : Bool) (forceMajeure : Bool)
    (immediateReport : Bool) (agencyConsent : Bool) (temporary : Bool)
    (publishedPoint : Bool) (reportedToNearest : Bool) : BerthingStatus :=
  if inPrescribedArea then .prescribedArea
  else if forceMajeure then
    if immediateReport && agencyConsent then .forceMajeureDesignatedArea else .nonCompliant
  else if temporary then
    if publishedPoint && reportedToNearest then .temporaryPublishedPoint else .nonCompliant
  else .nonCompliant

@[legal_model] def art5BerthingModel :
    LegalModel (Bool → Bool → Bool → Bool → Bool → Bool → Bool → BerthingStatus) :=
  ⟨{ source := ⟨yachtProvision 5 "1", "自驾游进境游艇应当在规定的港口、游艇码头、停泊点、海上游览景点停靠，开展游览观光活动；但是，由于不可抗力等原因，无法在规定区域停靠的，应当立即报告口岸查验机构，经口岸查验机构同意后，可以在指定区域停靠。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨⟨yachtProvision 5 "2", "自驾游进境游艇在航行中需要临时停靠的，应当在海事管理机构公布的码头和停靠点停靠，并向就近的口岸查验机构报告。"⟩, .relatedProvision, "第2款规定航行中临时停靠须在公布码头停靠点并就近报告。"⟩]
     conclusion := "规定区域停靠为原则；因不可抗力无法在规定区域停靠时，须立即报告并经同意方可进入指定区域；航行中临时停靠须符合公布码头停靠点与就近报告要件，否则为非合规。"
     scopeNote := "两个例外分支均保留报告义务，并非免除报告；仅将“无法在规定区域停靠”例外限定于不可抗力等正当事由。"
     externalFacts := ["是否位于规定区域；是否存在不可抗力等正当事由；是否立即报告并获同意；是否属于临时停靠并符合公布点位与就近报告要求。"] }, art5BerthingStatus⟩

theorem art5_berthing_boundary :
    art5BerthingStatus true false false false false false false = .prescribedArea ∧
    art5BerthingStatus false true true true false false false = .forceMajeureDesignatedArea ∧
    art5BerthingStatus false true true false false false false = .nonCompliant ∧
    art5BerthingStatus false false false false true true true = .temporaryPublishedPoint ∧
    art5BerthingStatus false false false false true false true = .nonCompliant := by
  decide

@[legal_model] def art6Compliance (noUnsealing noSupplyChange cooperates : FactStatus) : FactStatus :=
  FactStatus.all [noUnsealing, noSupplyChange, cooperates]

@[legal_model] def art6ComplianceModel : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 6 "1", "自驾游进境游艇在规定水域航行、停泊期间，不得擅自拆封、使用口岸查验机构封存在游艇上的物品；未按规定申报的，不得添加、起卸、调拨游艇上燃料及备件等物料。口岸查验机构依法巡查、登艇检查时，应当予以配合。"⟩
     methods := [.literal]
     conclusion := "擅自拆封使用封存物品、未按规定申报而添卸调拨燃料备件或拒不配合巡查登艇检查，均阻断监管合规；三项合规事实须同时成立。"
     scopeNote := "是否构成“擅自”或“未按规定申报”由有权机关结合既定申报与封存记录认定。"
     externalFacts := ["是否存在擅自拆封使用封存物品；燃料备件添卸调拨是否按规定申报；是否配合依法巡查、登艇检查。"] }, art6Compliance⟩

theorem art6_unlawful_act_negates_compliance
    (a b c : FactStatus) (h : a = .negated) :
    art6Compliance a b c = .negated := by
  unfold art6Compliance
  rw [h]
  rfl

@[legal_model] def art8ReExportStatus? (withinPeriod : Option Bool) : Option ReExportStatus :=
  match withinPeriod with
  | some true => some .timelyReExport
  | some false => some .overdueHandled
  | none => none

@[legal_model] def art8ReExportModel : LegalModel (Option Bool → Option ReExportStatus) :=
  ⟨{ source := ⟨yachtProvision 8 "1", "自驾游进境游艇应当在规定期限内复出境；在规定期限内未复出境的，由海关、边检、海事等单位按照各自职责依法处置。省人民政府交通运输、公安等部门建立协作机制，协同做好自驾游进境游艇违法滞留相关处置工作。"⟩
     methods := [.literal, .systematic]
     conclusion := "进境自驾游游艇应在规定期限内复出境；明确逾期的转入有关部门依法处置轨道；是否在期限内未查明时返回 none。"
     scopeNote := "仅判定期限合规与逾期处置分流，不刻画具体处置措施、管辖分工及协作程序。"
     externalFacts := ["是否在规定期限内复出境；“规定期限”的个案起止日及逾期事实。"] }, art8ReExportStatus?⟩

theorem art8_re_export_boundary :
    art8ReExportStatus? (some true) = some .timelyReExport ∧
    art8ReExportStatus? (some false) = some .overdueHandled ∧
    art8ReExportStatus? none = none := by
  decide

/-! ## 四、第9条至第10条：特别规定优先与处罚转致接口 -/

@[legal_model] def art9CustomsOtherRulePrevails (hasOtherCustomsRule : Bool) : Bool :=
  hasOtherCustomsRule

@[legal_model] def art9RulePrecedenceModel : LegalModel (Bool → Bool) :=
  ⟨{ source := ⟨yachtProvision 9 "1", "海关对海南自由贸易港进出境游艇的管理及其所载物品另有规定的，从其规定。"⟩
     methods := [.literal]
     conclusion := "海关对海南自由贸易港进出境游艇管理及其所载物品另有规定时，优先适用该特别规定；否则适用本规定。"
     scopeNote := "仅建立特别规定优先接口，不判断具体特别规定的内容或适用范围。"
     externalFacts := ["海关是否已就海南自由贸易港进出境游艇管理及其所载物品另作规定。"] }, art9CustomsOtherRulePrevails⟩

theorem art9_other_rule_interface :
    art9CustomsOtherRulePrevails true = true ∧ art9CustomsOtherRulePrevails false = false := by
  decide

@[legal_model] def art10ReferralOutcome (violates otherLawSanction : FactStatus) : FactStatus :=
  violates.and otherLawSanction

@[legal_model] def art10ReferralModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 10 "1", "违反本规定的行为，依照有关法律、法规的规定处罚。"⟩
     methods := [.literal, .systematic]
     conclusion := "违反本规定的行为不设独立罚则，须转致有关法律、法规处罚；仅当违规事实与相应处罚依据均成立时，转致处罚接口成立。"
     scopeNote := "不替代有关法律、法规对处罚种类、幅度、裁量基准及处罚机关的适用。"
     externalFacts := ["行为是否违反本规定；有关法律、法规是否对该行为设定处罚及具体责任。"] }, art10ReferralOutcome⟩

theorem art10_referral_established_iff (v o : FactStatus) :
    art10ReferralOutcome v o = .established ↔ v = .established ∧ o = .established := by
  simp [art10ReferralOutcome, FactStatus.and_eq_established_iff]

/-! ## 五、第4至6、8条监管闭环的原文术语映射 -/

@[legal_model] def supervisionDuties : List SupervisionDuty :=
  [.arrivalDepartureReport, .routeAndCargoDeclaration, .entryExitFormalities,
   .postExitDirectDeparture, .prescribedAreaBerthing, .temporaryBerthingReport,
   .sealedGoodsNoUnsealing, .suppliesNoUndeclaredChange, .timelyReExport]

@[legal_model] def supervisionDutiesBinding : LegalModel (List SupervisionDuty) :=
  ⟨{ source := ⟨yachtProvision 4 "1", "自驾游进境游艇在抵达、离开口岸前，应当按照有关规定，向海关、边检、海事等口岸查验机构报告抵达、离开口岸的时间和停留地点，如实申报游艇、乘员、载运物品信息以及航行计划线路等，办理进出境手续，接受口岸查验机构检查和检疫。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨yachtProvision 4 "2", "自驾游进境游艇办理出境手续后应当直接出境，除口岸查验机构核准的特殊情况外，不得再停靠其他码头或者泊位。"⟩, .relatedProvision, "第4条第2款直接出境要求。"⟩,
        ⟨⟨yachtProvision 5 "1", "自驾游进境游艇应当在规定的港口、游艇码头、停泊点、海上游览景点停靠，开展游览观光活动；但是，由于不可抗力等原因，无法在规定区域停靠的，应当立即报告口岸查验机构，经口岸查验机构同意后，可以在指定区域停靠。"⟩, .relatedProvision, "第5条第1款规定区域停靠及不可抗力例外。"⟩,
        ⟨⟨yachtProvision 5 "2", "自驾游进境游艇在航行中需要临时停靠的，应当在海事管理机构公布的码头和停靠点停靠，并向就近的口岸查验机构报告。"⟩, .relatedProvision, "第5条第2款临时停靠报告要求。"⟩,
        ⟨⟨yachtProvision 6 "1", "自驾游进境游艇在规定水域航行、停泊期间，不得擅自拆封、使用口岸查验机构封存在游艇上的物品；未按规定申报的，不得添加、起卸、调拨游艇上燃料及备件等物料。口岸查验机构依法巡查、登艇检查时，应当予以配合。"⟩, .relatedProvision, "第6条封存物品与物料监管要求。"⟩,
        ⟨⟨yachtProvision 8 "1", "自驾游进境游艇应当在规定期限内复出境；在规定期限内未复出境的，由海关、边检、海事等单位按照各自职责依法处置。省人民政府交通运输、公安等部门建立协作机制，协同做好自驾游进境游艇违法滞留相关处置工作。"⟩, .relatedProvision, "第8条复出境期限与逾期处置要求。"⟩]
     conclusion := "第4至6、8条共同构成抵离报告与线路申报、进出境手续、出境后直接出境、规定区域停靠、临时停靠报告、封存物品管理、燃料备件申报及限期复出境的监管闭环节点。"
     scopeNote := "仅抽取原文明确规则的节点术语，不代替各节点具体合规判断。"
     externalFacts := ["各监管节点对应的实际履行状态及核准、同意、申报情况。"] }, supervisionDuties⟩

@[legal_model] def supervisionDutiesMapping :
    LegalModel.EnumerationMapping supervisionDutiesBinding :=
  { entries :=
      [("报告抵达", [.arrivalDepartureReport]), ("航行计划线路", [.routeAndCargoDeclaration]),
       ("办理进出境手续", [.entryExitFormalities]), ("直接出境", [.postExitDirectDeparture]),
       ("规定区域停靠", [.prescribedAreaBerthing]), ("临时停靠", [.temporaryBerthingReport]),
       ("不得擅自拆封", [.sealedGoodsNoUnsealing]), ("不得添加", [.suppliesNoUndeclaredChange]),
       ("规定期限内复出境", [.timelyReExport])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-! ## 六、点对点上位法桥接定理 -/

/-- 桥接定理1（第2条 ↔ 《海关法》第66、68条海关事务担保）：经核准进境的海南自驾游游艇落入《海关法》第66条第1款免保及第2款“另有规定从其规定”的特别边界，不再触发一般担保放行路径；未获核准者不享有第2条豁免，在无其他免保或特别规定且其他要件成立时回归一般担保放行路径，第68条明列的银行或者非银行金融机构保函等形式得作为法定担保形式；担保形式未核定时保持待定。 -/
theorem art2_customs_guarantee_bridge :
    art2GuaranteePosition? (some true) = some .exempted ∧
    CnLaw.Semantics.Customs.Guarantee.dutyRule.expected
      { restrictions := ⟨.negated, .negated, .negated, .negated⟩, beforeCompletion := .established,
        goodsRequestedByConsignorOrConsignee := .established, adequateSecurityProvided := .established,
        exemptionApplies := .established, specialRuleApplies := .established } = .negated ∧
    art2GuaranteePosition? (some false) = some .notExempted ∧
    CnLaw.Semantics.Customs.Guarantee.dutyRule.expected
      { restrictions := ⟨.negated, .negated, .negated, .negated⟩, beforeCompletion := .established,
        goodsRequestedByConsignorOrConsignee := .established, adequateSecurityProvided := .established,
        exemptionApplies := .negated, specialRuleApplies := .negated } = .established ∧
    CnLaw.Semantics.Customs.Guarantee.formRule.expected .bankGuarantee = .established ∧
    CnLaw.Semantics.Customs.Guarantee.formRule.expected .unknown = .undetermined := by
  decide

/-- 桥接定理2（第2条、第10条 ↔ 《立法法》第84条第3款）：本规定作为海南自由贸易港法规，以《海南自由贸易港法》为法律规定依据且限于海南自由贸易港范围内实施，满足《立法法》第84条第3款特殊授权要件（不要求另行具备全国人大或全国人大常委会授权决定）；欠缺法律规定依据或者在海南自由贸易港范围外实施时，不满足该特殊授权要件；在该授权边界内，第2条免担保变通与第10条处罚转致接口成立。 -/
theorem art2_legislation_law_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .negated, .established⟩ = .negated ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .negated⟩ = .negated ∧
    art2GuaranteePosition? (some true) = some .exempted ∧
    art10ReferralOutcome .established .established = .established := by
  decide

end CnLaw.Semantics.Administrative.HainanFtp.InboundSelfDriveYacht
