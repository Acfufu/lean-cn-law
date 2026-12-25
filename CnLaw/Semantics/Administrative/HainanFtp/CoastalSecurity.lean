import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Fault
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南省海岸治安管理规定》海岸治安管控、罚则阶梯与省级地方性法规权限桥接（第11、13–16条）

- **正式法名**：《海南省海岸治安管理规定》（**省级地方性法规**，非海南自由贸易港法规；待全国目录补充登记键 `hainan_prov_coastal_security_2024`）
- **效力位阶与制定机关**：省级地方性法规，海南省人民代表大会常务委员会制定（海南省第七届人民代表大会常务委员会第六次会议于2023年9月19日通过）
- **法源版本**：海南省人民代表大会常务委员会公告第32号公布，公布日期2024年4月1日，自公布之日起施行，版本 `"2024-04-01"`
- **官方公布来源**：海南省人民代表大会常务委员会公告第32号公布文本（输入原文逐字核对文件 `_texts/batch1/b1_4_coastal_security.txt`）
- **阅读导航**：
  1. 第16条：船舶广义界定（各类排水或者非排水的船、艇、筏、水上飞行器、潜水器、移动式平台以及其他移动式装置）与军用船舶、公务执法船舶及国家另有规定的法定除外；
  2. 第11条：五类紧急管控情形及“可以决定有关船舶停航、改变航向、停止作业或者驶向指定地点”与“以上情形消失后……应当立即解除有关措施”规则；
  3. 第13条：其他有关法律、法规有规定时转致上位法、未作规定时适用地方七项罚则阶梯的替补适用总闸门；
  4. 第13条第（一）至（七）项：七档罚款阶梯矩阵（含“五百元以下”开放式下限）、相邻档位端点含本数重叠（`100_000` 分、`500_000` 分、`1_000_000` 分）及没收违法所得配置；
  5. 第14条：无合法手续成品油没收、违法所得没收与走私成品油案件按有关规定处理的转致接口；
  6. 第15条：本规定未设定处罚时其他法律、法规另有规定的转致接口、构成犯罪依法追究刑事责任接口，以及《治安管理处罚法》与《刑法》的刑行分流接口；
  7. 点对点上位法桥接：《立法法》第80条省级地方性法规不抵触要件、`LocalUltraViresContract.checkPenaltyClause .provincialLocalRegulation` 备案审查契约与《行政处罚法》第14条 `DecisionRules.creation` 地方规章权限检查。

## 共用计算口径与模型边界
- 金额统一采用人民币整数**分**（`Nat`，零浮点误差）：500元 = `50_000`，1000元 = `100_000`，2000元 = `200_000`，5000元 = `500_000`，1万元 = `1_000_000`，3万元 = `3_000_000`。
- “以上”“以下”依中国制定法通例按含本数（`≤` / `≥`）处理；第13条第（四）项“五百元以下”未明定下限，模型以 `minFineFen := 0` 表示开放式下限。
- 第13条“其他有关法律、法规有规定的”属于跨法外部认定事实（`Option Bool`），未查明时保持 `none`（fail-closed）；仅在明确“法律、法规未作规定”且“是否情节严重”已查明时进入地方罚款阶梯。
- 第14条“走私成品油案件”与第15条“构成犯罪”涉及《海关法》《刑法》及《治安管理处罚法》的跨法认定，本模型只刻画转致与刑行分流接口，不代替个案定性。
- 本模型不替代具体执法机关的管辖划分、情节严重裁量或《中华人民共和国治安管理处罚法》的独立认定，仅刻画条文结构、数值临界与上位法权限边界。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.CoastalSecurity

open CnLaw CnLaw.LawSource CnLaw.Interpretation

/-! ## 一、法源与基础处罚结果结构 -/

@[legal_auxiliary "省级地方性法规《海南省海岸治安管理规定》（公告第32号，2024-04-01公布施行）标准待登记法源构造辅助"]
private def hainanCoastalProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_prov_coastal_security_2024" "海南省海岸治安管理规定",
   "2024-04-01", .ordinary article, paragraph⟩

/-- 第13条地方罚款阶梯裁量结果（金额单位：人民币分 `Nat`）。 -/
@[legal_auxiliary "第13条七项地方罚则的结构化处罚结果表示类型，非有限法条枚举"]
structure CoastalFineDisposition where
  minFineFen : Nat
  maxFineFen : Nat
  /-- `true` 表示法条用语为“可以处”或“并可处”，`false` 表示“处”（必罚）。 -/
  discretionary : Bool
  /-- 是否并处或前置“责令改正”。 -/
  orderCorrection : Bool
  /-- 是否给予或者并处警告。 -/
  warningRequired : Bool
  /-- `true` 表示“处警告或者……罚款”的警告与罚款择一结构。 -/
  warningOrFineChoice : Bool
  /-- 是否没收违法所得。 -/
  confiscateIllegalGains : Bool
  deriving DecidableEq, Repr

/-! ## 二、第16条：船舶广义界定与军用、公务执法船舶法定除外 -/

@[legal_model, legal_non_action] inductive VesselCategory where
  | displacementOrNonDisplacementCraft
  | watercraft
  | submersible
  | mobilePlatform
  | otherMobileDevice
  deriving DecidableEq, Repr

@[legal_model] def vesselCategories : List VesselCategory :=
  [.displacementOrNonDisplacementCraft, .watercraft, .submersible, .mobilePlatform,
   .otherMobileDevice]

@[legal_model] def vesselCategoriesBinding : LegalModel (List VesselCategory) :=
  ⟨{ source := ⟨hainanCoastalProvision 16 "1",
       "本规定所称船舶，是指各类排水或者非排水的船、艇、筏、水上飞行器、潜水器、移动式平台以及其他移动式装置。军用船舶、公务执法船舶及国家另有规定的除外。"⟩
     methods := [.literal]
     conclusion := "第16条采用广义船舶概念，涵盖排水或非排水船艇筏、水上飞行器、潜水器、移动式平台及其他移动式装置五类载体。"
     scopeNote := "军用船舶、公务执法船舶及国家另有规定的，不适用本规定所称船舶定义。" },
   vesselCategories⟩

@[legal_model] def vesselCategoriesMapping :
    LegalModel.EnumerationMapping vesselCategoriesBinding :=
  { entries :=
      [("排水或者非排水的船、艇、筏", [.displacementOrNonDisplacementCraft]),
       ("水上飞行器", [.watercraft]),
       ("潜水器", [.submersible]),
       ("移动式平台", [.mobilePlatform]),
       ("其他移动式装置", [.otherMobileDevice])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model, legal_non_action] inductive VesselExclusion where
  | militaryVessel
  | officialLawEnforcementVessel
  | stateOtherwiseProvided
  deriving DecidableEq, Repr

@[legal_model] def vesselExclusions : List VesselExclusion :=
  [.militaryVessel, .officialLawEnforcementVessel, .stateOtherwiseProvided]

@[legal_model] def vesselExclusionsBinding : LegalModel (List VesselExclusion) :=
  ⟨{ source := ⟨hainanCoastalProvision 16 "1",
       "本规定所称船舶，是指各类排水或者非排水的船、艇、筏、水上飞行器、潜水器、移动式平台以及其他移动式装置。军用船舶、公务执法船舶及国家另有规定的除外。"⟩
     methods := [.literal]
     conclusion := "军用船舶、公务执法船舶及国家另有规定的，属于第16条船舶定义的法定除外情形。"
     scopeNote := "除外仅针对船舶定义适用范围，不排除其他法律、法规对该类船舶的治安或刑事管辖。" },
   vesselExclusions⟩

@[legal_model] def vesselExclusionsMapping :
    LegalModel.EnumerationMapping vesselExclusionsBinding :=
  { entries :=
      [("军用船舶", [.militaryVessel]),
       ("公务执法船舶", [.officialLawEnforcementVessel]),
       ("国家另有规定的除外", [.stateOtherwiseProvided])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第16条船舶定义适用范围判定：落入五类船舶载体且不存在法定除外情形时为 `true`；
军用、公务执法船舶或国家另有规定（`some _`）时恒为 `false`。 -/
@[legal_model] def vesselCoveredByDefinition (category : VesselCategory)
    (exclusion : Option VesselExclusion) : Bool :=
  match exclusion with
  | some _ => false
  | none =>
      match category with
      | .displacementOrNonDisplacementCraft => true
      | .watercraft => true
      | .submersible => true
      | .mobilePlatform => true
      | .otherMobileDevice => true

@[legal_model] def vesselCoveredByDefinitionModel :
    LegalModel (VesselCategory → Option VesselExclusion → Bool) :=
  ⟨{ source := vesselCategoriesBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨vesselExclusionsBinding.reading.source, .relatedProvision,
         "军用船舶、公务执法船舶及国家另有规定的除外构成船舶定义的反向排除要件。"⟩]
     conclusion := "第16条五类移动载体在无除外情形时全部纳入“船舶”范围；只要属于军用船舶、公务执法船舶或国家另有规定之一，即绝对排除于本规定所称船舶之外。"
     scopeNote := "是否属于军用、公务执法船舶或国家另有规定属外部核定事实，以 `Option VesselExclusion` 表示。"
     externalFacts := ["涉案移动装置是否属于军用船舶、公务执法船舶，或国家是否另有规定。"] },
   vesselCoveredByDefinition⟩

theorem vessel_all_five_categories_covered (c : VesselCategory) :
    vesselCoveredByDefinition c none = true := by
  cases c <;> rfl

theorem vessel_exclusions_override_definition (c : VesselCategory) (e : VesselExclusion) :
    vesselCoveredByDefinition c (some e) = false := by
  rfl

/-! ## 三、第11条：五类紧急管控情形与情形消失后立即解除规则 -/

@[legal_model, legal_non_action] inductive EmergencyGround where
  | counterTerrorism
  | seriousViolenceOrMajorCriminalCase
  | majorPublicSecurityIncident
  | majorSecurityGuardingTask
  | otherStatutoryGrounds
  deriving DecidableEq, Repr

@[legal_model] def emergencyGrounds : List EmergencyGround :=
  [.counterTerrorism, .seriousViolenceOrMajorCriminalCase, .majorPublicSecurityIncident,
   .majorSecurityGuardingTask, .otherStatutoryGrounds]

@[legal_model] def emergencyGroundsBinding : LegalModel (List EmergencyGround) :=
  ⟨{ source := ⟨hainanCoastalProvision 11 "1",
       "有下列情形之一的，公安机关海岸管理部门可以决定有关船舶停航、改变航向、停止作业或者驶向指定地点，并通知农业农村、交通运输等部门和海事、海警等机构予以协助：（一）反恐怖活动；（二）处置严重暴力犯罪行为、保护重大刑事案件犯罪现场、追捕重大犯罪嫌疑人；（三）处理重大治安事件或者保护重大治安事件现场；（四）重大安全保卫任务；（五）法律、法规规定的其他情形。以上情形消失后，公安机关海岸管理部门应当立即解除有关措施，并通知农业农村、交通运输等部门和海事、海警等机构。"⟩
     methods := [.literal]
     conclusion := "第11条第1款以五项封闭列举限定可采取紧急管控措施的情形，包括反恐怖活动、严重暴力犯罪与重大刑事案件处置、重大治安事件处置、重大安全保卫任务及法律、法规规定的其他情形。"
     scopeNote := "第五项为空白授权项，须由其他法律、法规另行锁定具体情形；本模型仅穷举前四项与第五项接口。" },
   emergencyGrounds⟩

@[legal_model] def emergencyGroundsMapping :
    LegalModel.EnumerationMapping emergencyGroundsBinding :=
  { entries :=
      [("反恐怖活动", [.counterTerrorism]),
       ("处置严重暴力犯罪行为、保护重大刑事案件犯罪现场、追捕重大犯罪嫌疑人",
         [.seriousViolenceOrMajorCriminalCase]),
       ("处理重大治安事件或者保护重大治安事件现场", [.majorPublicSecurityIncident]),
       ("重大安全保卫任务", [.majorSecurityGuardingTask]),
       ("法律、法规规定的其他情形", [.otherStatutoryGrounds])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model, legal_non_action] inductive EmergencyDirective where
  | suspendNavigation
  | changeCourse
  | stopOperations
  | proceedToDesignatedPlace
  deriving DecidableEq, Repr

@[legal_model] def emergencyDirectives : List EmergencyDirective :=
  [.suspendNavigation, .changeCourse, .stopOperations, .proceedToDesignatedPlace]

@[legal_model] def emergencyDirectivesBinding : LegalModel (List EmergencyDirective) :=
  ⟨{ source := ⟨hainanCoastalProvision 11 "1",
       "有下列情形之一的，公安机关海岸管理部门可以决定有关船舶停航、改变航向、停止作业或者驶向指定地点，并通知农业农村、交通运输等部门和海事、海警等机构予以协助：（一）反恐怖活动；（二）处置严重暴力犯罪行为、保护重大刑事案件犯罪现场、追捕重大犯罪嫌疑人；（三）处理重大治安事件或者保护重大治安事件现场；（四）重大安全保卫任务；（五）法律、法规规定的其他情形。以上情形消失后，公安机关海岸管理部门应当立即解除有关措施，并通知农业农村、交通运输等部门和海事、海警等机构。"⟩
     methods := [.literal]
     conclusion := "第11条第1款明列四类可选紧急管控指令：有关船舶停航、改变航向、停止作业或者驶向指定地点。"
     scopeNote := "“可以决定”属法定裁量，不等于必须采取；采取措施是否适当由个案裁量决定。" },
   emergencyDirectives⟩

@[legal_model] def emergencyDirectivesMapping :
    LegalModel.EnumerationMapping emergencyDirectivesBinding :=
  { entries :=
      [("停航", [.suspendNavigation]),
       ("改变航向", [.changeCourse]),
       ("停止作业", [.stopOperations]),
       ("驶向指定地点", [.proceedToDesignatedPlace])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第11条紧急管控措施存续状态判定（fail-closed）：
- `groundPresent = some true` 且情形未消失时返回 `some true`（措施可继续）；
- `groundPresent = some true` 但情形消失时返回 `some false`（应当立即解除）；
- 无情形或事实未决时分别返回 `some false` 与 `none`。 -/
@[legal_model] def emergencyMeasuresStatus? (groundPresent : Option Bool) (ceased : Bool) :
    Option Bool :=
  match groundPresent with
  | none => none
  | some false => some false
  | some true => if ceased then some false else some true

@[legal_model] def emergencyMeasuresStatusModel :
    LegalModel (Option Bool → Bool → Option Bool) :=
  ⟨{ source := emergencyGroundsBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨emergencyDirectivesBinding.reading.source, .relatedProvision,
         "第11条第1款列举四种紧急管控指令。"⟩]
     conclusion := "五类法定情形之一存在且未消失时，紧急管控措施方处于可存续状态；情形一旦消失，必须立即解除并通知有关部门和机构；情形存在与否未查明时 fail-closed 返回 none。"
     scopeNote := "第11条第2款“立即解除”为羁束性义务，不得以裁量继续维持；本模型只判断措施存续状态，不替代个案中情形是否消失的核定。"
     externalFacts := ["是否属于五类法定情形之一；该情形是否已经消失。"] },
   emergencyMeasuresStatus?⟩

theorem art11_five_grounds_and_immediate_release :
    emergencyGrounds.length = 5 ∧
    emergencyMeasuresStatus? (some true) true = some false ∧
    emergencyMeasuresStatus? (some true) false = some true ∧
    emergencyMeasuresStatus? (some false) false = some false ∧
    emergencyMeasuresStatus? none false = none := by
  decide

theorem art11_ceased_ground_forces_immediate_release (hi : Bool) :
    emergencyMeasuresStatus? (some hi) true = some false := by
  cases hi <;> rfl

/-! ## 四、第13条：替补适用总闸门、七项违法行为与罚款阶梯矩阵 -/

@[legal_model, legal_non_action] inductive CoastalViolation where
  | failureToReportVesselInfo
  | operatorIdentityCheckOrSafetyCheckFailure
  | hireOrCarryPersonWithoutValidId
  | moorOrOperateOutsideDesignatedPoint
  | unauthorizedPilotForeignVesselToClosedPort
  | illegalCarryTouristsToSea
  | endangerCoastalPublicSafety
  deriving DecidableEq, Repr

@[legal_model] def coastalViolations : List CoastalViolation :=
  [.failureToReportVesselInfo, .operatorIdentityCheckOrSafetyCheckFailure,
   .hireOrCarryPersonWithoutValidId, .moorOrOperateOutsideDesignatedPoint,
   .unauthorizedPilotForeignVesselToClosedPort, .illegalCarryTouristsToSea,
   .endangerCoastalPublicSafety]

@[legal_model] def coastalViolationsBinding : LegalModel (List CoastalViolation) :=
  ⟨{ source := ⟨hainanCoastalProvision 13 "1",
       "违反本规定，有下列情形之一的，其他有关法律、法规有规定的，依照法律、法规的规定执行；法律、法规未作规定的，由公安机关海岸管理部门按照下列规定处罚：（一）出海船舶未报告或者未如实报告信息的，责令改正，处警告或者五百元以上一千元以下罚款；情节严重的，处一千元以上五千元以下罚款；（二）从事旅游观光、休闲渔业等经营性活动的船舶经营者未查验、如实登记乘船人员身份或者未对随船携带的物品进行安全检查的，责令改正，给予警告，并可处二千元以上一万元以下罚款；（三）雇用或者载运未持有有效身份证件的人员出海的，处五百元以上一千元以下罚款；情节严重的，处一千元以上五千元以下罚款；有违法所得的，没收违法所得；（四）出海船舶在划定的停泊点外停泊、装卸货物和上下人员的，责令改正，给予警告，并可处五百元以下罚款；情节严重的，处五百元以上一千元以下罚款；（五）擅自将外国籍（含无国籍）或者香港及澳门特别行政区、台湾地区的船舶引领到非指定或者未对上述船舶开放的港口、锚地停靠的，处五千元以上一万元以下罚款；情节严重的，处一万元以上三万元以下罚款；（六）非法接载、运输游客出海的，处五千元以上一万元以下罚款；情节严重的，处一万元以上三万元以下罚款；有违法所得的，没收违法所得；（七）实施妨害海岸公共安全行为的，处一千元以上五千元以下罚款；情节严重的，处五千元以上一万元以下罚款。"⟩
     methods := [.literal]
     conclusion := "第13条以七项封闭列举界定本规定可处罚的违反海岸治安管理规定行为，涵盖信息报告、身份查验与安检、无证人员出海、停泊点外作业、擅自引领特定船舶、非法接载游客及妨害海岸公共安全七类。"
     scopeNote := "各项行为构成要件须结合第5条至第10条的前置义务条款认定；本模型只刻画罚则阶梯的行为类型索引。" },
   coastalViolations⟩

set_option maxRecDepth 4096 in
@[legal_model] def coastalViolationsMapping :
    LegalModel.EnumerationMapping coastalViolationsBinding :=
  { entries :=
      [("出海船舶未报告或者未如实报告信息", [.failureToReportVesselInfo]),
       ("从事旅游观光、休闲渔业等经营性活动的船舶经营者未查验、如实登记乘船人员身份或者未对随船携带的物品进行安全检查",
         [.operatorIdentityCheckOrSafetyCheckFailure]),
       ("雇用或者载运未持有有效身份证件的人员出海", [.hireOrCarryPersonWithoutValidId]),
       ("出海船舶在划定的停泊点外停泊、装卸货物和上下人员", [.moorOrOperateOutsideDesignatedPoint]),
       ("擅自将外国籍（含无国籍）或者香港及澳门特别行政区、台湾地区的船舶引领到非指定或者未对上述船舶开放的港口、锚地停靠",
         [.unauthorizedPilotForeignVesselToClosedPort]),
       ("非法接载、运输游客出海", [.illegalCarryTouristsToSea]),
       ("实施妨害海岸公共安全行为", [.endangerCoastalPublicSafety])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model, legal_non_action] inductive Art13Track where
  | upperLawReferral
  | localPenaltyLadder
  deriving DecidableEq, Repr

@[legal_model] def art13Tracks : List Art13Track :=
  [.upperLawReferral, .localPenaltyLadder]

@[legal_model] def art13TracksBinding : LegalModel (List Art13Track) :=
  ⟨{ source := ⟨hainanCoastalProvision 13 "1",
       "违反本规定，有下列情形之一的，其他有关法律、法规有规定的，依照法律、法规的规定执行；法律、法规未作规定的，由公安机关海岸管理部门按照下列规定处罚：（一）出海船舶未报告或者未如实报告信息的，责令改正，处警告或者五百元以上一千元以下罚款；情节严重的，处一千元以上五千元以下罚款；（二）从事旅游观光、休闲渔业等经营性活动的船舶经营者未查验、如实登记乘船人员身份或者未对随船携带的物品进行安全检查的，责令改正，给予警告，并可处二千元以上一万元以下罚款；（三）雇用或者载运未持有有效身份证件的人员出海的，处五百元以上一千元以下罚款；情节严重的，处一千元以上五千元以下罚款；有违法所得的，没收违法所得；（四）出海船舶在划定的停泊点外停泊、装卸货物和上下人员的，责令改正，给予警告，并可处五百元以下罚款；情节严重的，处五百元以上一千元以下罚款；（五）擅自将外国籍（含无国籍）或者香港及澳门特别行政区、台湾地区的船舶引领到非指定或者未对上述船舶开放的港口、锚地停靠的，处五千元以上一万元以下罚款；情节严重的，处一万元以上三万元以下罚款；（六）非法接载、运输游客出海的，处五千元以上一万元以下罚款；情节严重的，处一万元以上三万元以下罚款；有违法所得的，没收违法所得；（七）实施妨害海岸公共安全行为的，处一千元以上五千元以下罚款；情节严重的，处五千元以上一万元以下罚款。"⟩
     methods := [.literal, .systematic]
     conclusion := "第13条确立替补适用总闸门：其他有关法律、法规有规定时，依照法律、法规的规定执行（转致上位法）；法律、法规未作规定时，方由地方按第13条七项阶梯处罚。"
     scopeNote := "闸门判断优先于地方罚则适用；“其他有关法律、法规有规定”属外部规范检索事实。" },
   art13Tracks⟩

@[legal_model] def art13TracksMapping :
    LegalModel.EnumerationMapping art13TracksBinding :=
  { entries :=
      [("其他有关法律、法规有规定的，依照法律、法规的规定执行", [.upperLawReferral]),
       ("法律、法规未作规定的", [.localPenaltyLadder])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第13条替补适用闸门（fail-closed）：`some true` 转致上位法，`some false` 进入地方罚则阶梯，未查明返回 `none`。 -/
@[legal_model] def art13Track? (upperProvision : Option Bool) : Option Art13Track :=
  match upperProvision with
  | some true => some .upperLawReferral
  | some false => some .localPenaltyLadder
  | none => none

@[legal_model] def art13TrackModel :
    LegalModel (Option Bool → Option Art13Track) :=
  ⟨{ source := art13TracksBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "上位法已有处罚规定的，地方罚则转致适用；仅有明确不存在上位法规定时才进入地方七项罚款阶梯；规范检索事实未决时 fail-closed 返回 none。"
     scopeNote := "“其他有关法律、法规”包括法律、行政法规及同位阶地方性法规等，须由执法机关检索核定。" },
   art13Track?⟩

/-- 第13条七项违法行为两档罚款矩阵查表（金额单位：分）。 -/
@[legal_auxiliary "第13条七项违法行为一般档与情节严重档罚款矩阵的查表辅助函数"]
def art13Band (v : CoastalViolation) (serious : Bool) : CoastalFineDisposition :=
  match v, serious with
  | .failureToReportVesselInfo, false =>
      { minFineFen := 50_000, maxFineFen := 100_000, discretionary := false,
        orderCorrection := true, warningRequired := false, warningOrFineChoice := true,
        confiscateIllegalGains := false }
  | .failureToReportVesselInfo, true =>
      { minFineFen := 100_000, maxFineFen := 500_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := false }
  | .operatorIdentityCheckOrSafetyCheckFailure, _ =>
      { minFineFen := 200_000, maxFineFen := 1_000_000, discretionary := true,
        orderCorrection := true, warningRequired := true, warningOrFineChoice := false,
        confiscateIllegalGains := false }
  | .hireOrCarryPersonWithoutValidId, false =>
      { minFineFen := 50_000, maxFineFen := 100_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := true }
  | .hireOrCarryPersonWithoutValidId, true =>
      { minFineFen := 100_000, maxFineFen := 500_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := true }
  | .moorOrOperateOutsideDesignatedPoint, false =>
      { minFineFen := 0, maxFineFen := 50_000, discretionary := true,
        orderCorrection := true, warningRequired := true, warningOrFineChoice := false,
        confiscateIllegalGains := false }
  | .moorOrOperateOutsideDesignatedPoint, true =>
      { minFineFen := 50_000, maxFineFen := 100_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := false }
  | .unauthorizedPilotForeignVesselToClosedPort, false =>
      { minFineFen := 500_000, maxFineFen := 1_000_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := false }
  | .unauthorizedPilotForeignVesselToClosedPort, true =>
      { minFineFen := 1_000_000, maxFineFen := 3_000_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := false }
  | .illegalCarryTouristsToSea, false =>
      { minFineFen := 500_000, maxFineFen := 1_000_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := true }
  | .illegalCarryTouristsToSea, true =>
      { minFineFen := 1_000_000, maxFineFen := 3_000_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := true }
  | .endangerCoastalPublicSafety, false =>
      { minFineFen := 100_000, maxFineFen := 500_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := false }
  | .endangerCoastalPublicSafety, true =>
      { minFineFen := 500_000, maxFineFen := 1_000_000, discretionary := false,
        orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
        confiscateIllegalGains := false }

/-- 第13条地方罚款阶梯适用函数（fail-closed）：
仅在 `upperProvision = some false` 且 `serious` 已查明时返回对应档位；
上位法有规定（`some true`）或任一事实未决（`none`）时返回 `none`。 -/
@[legal_model] def art13LocalFine? (upperProvision : Option Bool) (v : CoastalViolation)
    (serious : Option Bool) : Option CoastalFineDisposition :=
  match upperProvision, serious with
  | some false, some isSerious => some (art13Band v isSerious)
  | _, _ => none

@[legal_model] def art13LocalFineModel :
    LegalModel (Option Bool → CoastalViolation → Option Bool → Option CoastalFineDisposition) :=
  ⟨{ source := art13TracksBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨coastalViolationsBinding.reading.source, .relatedProvision,
         "第13条七项行为分别配置一般档与情节严重档罚款阶梯。"⟩]
     conclusion := "仅在明确法律、法规未作规定且情节是否严重已查明时，按第13条七项对应档位计算罚款区间；上位法有规定时地方罚则不适用，规范或情节事实未决时 fail-closed 返回 none。"
     scopeNote := "第（二）项未区分情节严重，两档共用 200_000—1_000_000 分区间；第（四）项“五百元以下”以 0—50_000 分表示；金额端点按含本数处理。"
     externalFacts := ["其他有关法律、法规是否已有处罚规定；各项违法行为是否成立及是否属于情节严重。"] },
   art13LocalFine?⟩

/-- 第13条上位法规定优先定理：上位法已有规定时，转致上位法且地方罚款阶梯一律返回 `none`。 -/
theorem art13_upper_provision_preempts_local (v : CoastalViolation) (s : Option Bool) :
    art13Track? (some true) = some .upperLawReferral ∧
    art13LocalFine? (some true) v s = none := by
  exact ⟨rfl, rfl⟩

/-- 第13条事实未决 fail-closed 定理：上位法有无规定未查明时，不进入任何轨道。 -/
theorem art13_unknown_upper_provision_fail_closed (v : CoastalViolation) (s : Option Bool) :
    art13Track? none = none ∧ art13LocalFine? none v s = none := by
  exact ⟨rfl, rfl⟩

/-- 第13条地方罚则适用前提：明确无上位法规定，且情节严重与否已查明（未查明返回 `none`）。 -/
theorem art13_local_fine_requires_known_seriousness (v : CoastalViolation) :
    art13Track? (some false) = some .localPenaltyLadder ∧
    art13LocalFine? (some false) v none = none ∧
    (∀ b : Bool, art13LocalFine? (some false) v (some b) = some (art13Band v b)) := by
  exact ⟨rfl, rfl, fun b => rfl⟩

/-- 第13条七项罚款阶梯完整矩阵定理（金额单位：分）：逐一锁定 7 项 ×（一般档/情节严重档，第（二）项不分档）的
罚款上下限、裁量属性、责令改正/警告配置与没收违法所得配置。 -/
theorem art13_seven_item_fine_matrix :
    art13LocalFine? (some false) .failureToReportVesselInfo (some false) =
      some { minFineFen := 50_000, maxFineFen := 100_000, discretionary := false,
             orderCorrection := true, warningRequired := false, warningOrFineChoice := true,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .failureToReportVesselInfo (some true) =
      some { minFineFen := 100_000, maxFineFen := 500_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .operatorIdentityCheckOrSafetyCheckFailure (some false) =
      some { minFineFen := 200_000, maxFineFen := 1_000_000, discretionary := true,
             orderCorrection := true, warningRequired := true, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .operatorIdentityCheckOrSafetyCheckFailure (some true) =
      some { minFineFen := 200_000, maxFineFen := 1_000_000, discretionary := true,
             orderCorrection := true, warningRequired := true, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .hireOrCarryPersonWithoutValidId (some false) =
      some { minFineFen := 50_000, maxFineFen := 100_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := true } ∧
    art13LocalFine? (some false) .hireOrCarryPersonWithoutValidId (some true) =
      some { minFineFen := 100_000, maxFineFen := 500_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := true } ∧
    art13LocalFine? (some false) .moorOrOperateOutsideDesignatedPoint (some false) =
      some { minFineFen := 0, maxFineFen := 50_000, discretionary := true,
             orderCorrection := true, warningRequired := true, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .moorOrOperateOutsideDesignatedPoint (some true) =
      some { minFineFen := 50_000, maxFineFen := 100_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .unauthorizedPilotForeignVesselToClosedPort (some false) =
      some { minFineFen := 500_000, maxFineFen := 1_000_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .unauthorizedPilotForeignVesselToClosedPort (some true) =
      some { minFineFen := 1_000_000, maxFineFen := 3_000_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .illegalCarryTouristsToSea (some false) =
      some { minFineFen := 500_000, maxFineFen := 1_000_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := true } ∧
    art13LocalFine? (some false) .illegalCarryTouristsToSea (some true) =
      some { minFineFen := 1_000_000, maxFineFen := 3_000_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := true } ∧
    art13LocalFine? (some false) .endangerCoastalPublicSafety (some false) =
      some { minFineFen := 100_000, maxFineFen := 500_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := false } ∧
    art13LocalFine? (some false) .endangerCoastalPublicSafety (some true) =
      some { minFineFen := 500_000, maxFineFen := 1_000_000, discretionary := false,
             orderCorrection := false, warningRequired := false, warningOrFineChoice := false,
             confiscateIllegalGains := false } := by
  decide

/-- 第13条全部档位结构良序与罚款上限定理：任一可执行档位均满足 `minFineFen ≤ maxFineFen`，
且最高罚款不超过 3,000,000 分（3万元）。 -/
theorem art13_bands_ordered_and_capped (v : CoastalViolation) (b : Bool)
    (d : CoastalFineDisposition)
    (hd : art13LocalFine? (some false) v (some b) = some d) :
    d.minFineFen ≤ d.maxFineFen ∧ d.maxFineFen ≤ 3_000_000 := by
  cases v <;> cases b <;> simp [art13LocalFine?, art13Band] at hd <;>
    (cases hd; decide)

/-- 第13条相邻档位端点重叠定理：六项设有两档的违法行为在一般档上限与情节严重档下限处均发生含本数重叠，
包括 `100_000` 分（第（一）（三）项）、`50_000` 分（第（四）项）、`1_000_000` 分（第（五）（六）项）
及 `500_000` 分（第（七）项）。 -/
theorem art13_adjacent_tier_endpoint_overlaps :
    (∃ a b : CoastalFineDisposition,
      art13LocalFine? (some false) .failureToReportVesselInfo (some false) = some a ∧
      art13LocalFine? (some false) .failureToReportVesselInfo (some true) = some b ∧
      a.maxFineFen = 100_000 ∧ b.minFineFen = 100_000) ∧
    (∃ a b : CoastalFineDisposition,
      art13LocalFine? (some false) .hireOrCarryPersonWithoutValidId (some false) = some a ∧
      art13LocalFine? (some false) .hireOrCarryPersonWithoutValidId (some true) = some b ∧
      a.maxFineFen = 100_000 ∧ b.minFineFen = 100_000) ∧
    (∃ a b : CoastalFineDisposition,
      art13LocalFine? (some false) .moorOrOperateOutsideDesignatedPoint (some false) = some a ∧
      art13LocalFine? (some false) .moorOrOperateOutsideDesignatedPoint (some true) = some b ∧
      a.maxFineFen = 50_000 ∧ b.minFineFen = 50_000) ∧
    (∃ a b : CoastalFineDisposition,
      art13LocalFine? (some false) .unauthorizedPilotForeignVesselToClosedPort (some false) = some a ∧
      art13LocalFine? (some false) .unauthorizedPilotForeignVesselToClosedPort (some true) = some b ∧
      a.maxFineFen = 1_000_000 ∧ b.minFineFen = 1_000_000) ∧
    (∃ a b : CoastalFineDisposition,
      art13LocalFine? (some false) .illegalCarryTouristsToSea (some false) = some a ∧
      art13LocalFine? (some false) .illegalCarryTouristsToSea (some true) = some b ∧
      a.maxFineFen = 1_000_000 ∧ b.minFineFen = 1_000_000) ∧
    (∃ a b : CoastalFineDisposition,
      art13LocalFine? (some false) .endangerCoastalPublicSafety (some false) = some a ∧
      art13LocalFine? (some false) .endangerCoastalPublicSafety (some true) = some b ∧
      a.maxFineFen = 500_000 ∧ b.minFineFen = 500_000) := by
  refine ⟨⟨_, _, rfl, rfl, rfl, rfl⟩, ⟨_, _, rfl, rfl, rfl, rfl⟩, ⟨_, _, rfl, rfl, rfl, rfl⟩,
    ⟨_, _, rfl, rfl, rfl, rfl⟩, ⟨_, _, rfl, rfl, rfl, rfl⟩, ⟨_, _, rfl, rfl, rfl, rfl⟩⟩

/-! ## 五、第14条：无合法手续成品油没收与走私成品油转致接口 -/

@[legal_model, legal_non_action] inductive RefinedOilTrack where
  | localConfiscation
  | smugglingReferral
  deriving DecidableEq, Repr

@[legal_model] def refinedOilTracks : List RefinedOilTrack :=
  [.localConfiscation, .smugglingReferral]

@[legal_model] def refinedOilTracksBinding : LegalModel (List RefinedOilTrack) :=
  ⟨{ source := ⟨hainanCoastalProvision 14 "1",
       "违反本规定，运输、储存、买卖无合法手续成品油的，由公安机关海岸管理部门对成品油予以没收；有违法所得的，没收违法所得。查获的走私成品油案件，应当按照有关规定处理。"⟩
     methods := [.literal, .systematic]
     conclusion := "第14条区分两条处置轨道：一般无合法手续成品油由地方没收成品油（有违法所得并没收违法所得）；查获的走私成品油案件按有关规定处理（转致走私规范）。"
     scopeNote := "“走私成品油案件”的定性属《海关法》《刑法》等跨法认定事实，本模型只判断轨道归属。" },
   refinedOilTracks⟩

@[legal_model] def refinedOilTracksMapping :
    LegalModel.EnumerationMapping refinedOilTracksBinding :=
  { entries :=
      [("对成品油予以没收", [.localConfiscation]),
       ("查获的走私成品油案件，应当按照有关规定处理", [.smugglingReferral])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第14条成品油处置函数（fail-closed）：返回（处置轨道，是否没收违法所得）。
走私案件未查明时返回 `none`；明确为走私案件时转致并按有关规定处理（地方没收规则不适用，第二项返回 `false`）；
明确非走私案件时地方没收成品油，违法所得按 `hasIllegalGains` 没收。 -/
@[legal_model] def art14RefinedOil? (smugglingCase : Option Bool) (hasIllegalGains : Bool) :
    Option (RefinedOilTrack × Bool) :=
  match smugglingCase with
  | none => none
  | some true => some (.smugglingReferral, false)
  | some false => some (.localConfiscation, hasIllegalGains)

@[legal_model] def art14RefinedOilModel :
    LegalModel (Option Bool → Bool → Option (RefinedOilTrack × Bool)) :=
  ⟨{ source := refinedOilTracksBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "非走私成品油案件进入地方没收轨道，成品油必予没收，违法所得按有无分别是否没收；走私成品油案件转致有关走私规范处理；走私属性未决时 fail-closed 返回 none。"
     scopeNote := "第14条未设罚款，仅设没收；走私成品油案件处理应衔接《海关法》《海南自由贸易港反走私条例（试行）》等有关规定。"
     externalFacts := ["查获成品油案件是否属于走私案件；是否存在违法所得。"] },
   art14RefinedOil?⟩

theorem art14_nonSmuggling_confiscates_refined_oil (haveGains : Bool) :
    art14RefinedOil? (some false) haveGains = some (.localConfiscation, haveGains) := by
  rfl

theorem art14_smuggling_refers_to_smuggling_rules (haveGains : Bool) :
    art14RefinedOil? (some true) haveGains = some (.smugglingReferral, false) := by
  rfl

theorem art14_unknown_case_fail_closed (haveGains : Bool) :
    art14RefinedOil? none haveGains = none := by
  rfl

/-! ## 六、第15条：其他法律、法规转致、刑事责任接口与《治安管理处罚法》—《刑法》分流 -/

@[legal_model, legal_non_action] inductive Art15Referral where
  | otherLawRegulationReferral
  | criminalProsecution
  deriving DecidableEq, Repr

@[legal_model] def art15Referrals : List Art15Referral :=
  [.otherLawRegulationReferral, .criminalProsecution]

@[legal_model] def art15ReferralsBinding : LegalModel (List Art15Referral) :=
  ⟨{ source := ⟨hainanCoastalProvision 15 "1",
       "违反本规定的行为，本规定未设定处罚，其他法律、法规另有规定的，依照其规定；构成犯罪的，依法追究刑事责任。"⟩
     methods := [.literal, .systematic]
     conclusion := "第15条设置两项外部衔接：本规定未设定处罚而其他法律、法规另有规定的转致其规定；构成犯罪的依法追究刑事责任。"
     scopeNote := "两项接口可以并行适用（如构成犯罪同时涉及行政责任），本模型分别标记适用状态。" },
   art15Referrals⟩

@[legal_model] def art15ReferralsMapping :
    LegalModel.EnumerationMapping art15ReferralsBinding :=
  { entries :=
      [("其他法律、法规另有规定的，依照其规定", [.otherLawRegulationReferral]),
       ("构成犯罪的，依法追究刑事责任", [.criminalProsecution])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第15条外部责任衔接函数（fail-closed）：返回（是否转致其他法律、法规，是否追究刑事责任）。
两项外部事实任一未查明即返回 `none`，以免在事实不清时推定无责任或排除责任。 -/
@[legal_model] def art15LiabilityChannels? (otherLawPrescribes : Option Bool)
    (constitutesCrime : Option Bool) : Option (Bool × Bool) :=
  match otherLawPrescribes, constitutesCrime with
  | some o, some c => some (o, c)
  | _, _ => none

@[legal_model] def art15LiabilityChannelsModel :
    LegalModel (Option Bool → Option Bool → Option (Bool × Bool)) :=
  ⟨{ source := art15ReferralsBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanCoastalProvision 1 "1",
          "为了加强海岸治安管理，维护沿海治安秩序，保障公民、法人和其他组织的合法权益，根据《中华人民共和国治安管理处罚法》等法律、法规，结合本省实际，制定本规定。"⟩,
         .relatedProvision, "第1条明确以《中华人民共和国治安管理处罚法》等法律、法规为制定依据。"⟩]
     conclusion := "当其他法律、法规另有处罚规定时转致适用；构成犯罪时依法追究刑事责任；任一外部事实未查明时 fail-closed 返回 none。"
     scopeNote := "本模型只建立转致与刑事责任接口，不替代对具体罪行构成要件或治安管理处罚情形的认定。" },
   art15LiabilityChannels?⟩

/-- 《治安管理处罚法》与《刑法》刑行分流接口（fail-closed）：返回（是否按治安管理处罚法处理，是否追究刑事责任）。
构成犯罪时仅标记刑事责任接口；明确不构成犯罪且构成违反治安管理行为时标记治安管理处罚；事实未决返回 `none`。 -/
@[legal_model] def publicSecurityCrimeRoute? (publicSecurityViolation : Option Bool)
    (constitutesCrime : Option Bool) : Option (Bool × Bool) :=
  match constitutesCrime, publicSecurityViolation with
  | some true, _ => some (false, true)
  | some false, some true => some (true, false)
  | some false, some false => some (false, false)
  | _, _ => none

@[legal_model] def publicSecurityCrimeRouteModel :
    LegalModel (Option Bool → Option Bool → Option (Bool × Bool)) :=
  ⟨{ source := art15ReferralsBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanCoastalProvision 1 "1",
          "为了加强海岸治安管理，维护沿海治安秩序，保障公民、法人和其他组织的合法权益，根据《中华人民共和国治安管理处罚法》等法律、法规，结合本省实际，制定本规定。"⟩,
         .relatedProvision, "第1条确立《中华人民共和国治安管理处罚法》作为海岸治安管理的基础法律依据。"⟩]
     conclusion := "构成犯罪时进入《刑法》刑事责任追诉接口，不再按治安管理处罚接口重复处理；不构成犯罪且属于违反治安管理行为的进入《治安管理处罚法》行政处罚接口；两项事实未查明时 fail-closed 返回 none。"
     scopeNote := "“构成犯罪”与“违反治安管理行为”的实质认定属外部司法/执法事实；本模型不排除法律规定的其他法律责任并行适用。"
     externalFacts := ["行为是否构成犯罪；是否构成违反治安管理行为。"] },
   publicSecurityCrimeRoute?⟩

theorem art15_other_law_and_criminal_interfaces :
    art15LiabilityChannels? (some true) (some false) = some (true, false) ∧
    art15LiabilityChannels? (some false) (some true) = some (false, true) ∧
    art15LiabilityChannels? (some true) (some true) = some (true, true) ∧
    art15LiabilityChannels? none (some true) = none ∧
    art15LiabilityChannels? (some true) none = none := by
  decide

theorem art15_unknown_fact_fail_closed (a b : Option Bool) :
    art15LiabilityChannels? a b = none ↔ a = none ∨ b = none := by
  cases a with
  | none => simp [art15LiabilityChannels?]
  | some x =>
    cases b with
    | none => simp [art15LiabilityChannels?]
    | some y => simp [art15LiabilityChannels?]

theorem publicSecurity_crime_route_bridge :
    publicSecurityCrimeRoute? (some true) (some true) = some (false, true) ∧
    publicSecurityCrimeRoute? (some true) (some false) = some (true, false) ∧
    publicSecurityCrimeRoute? (some false) (some false) = some (false, false) ∧
    publicSecurityCrimeRoute? (some true) none = none ∧
    publicSecurityCrimeRoute? none (some true) = some (false, true) ∧
    publicSecurityCrimeRoute? none (some false) = none := by
  decide

/-! ## 七、法条级点对点上位法桥接定理（《立法法》第80条、《行政处罚法》第14条、地方备案审查契约） -/

/-- 点对点桥接定理 1（《海南省海岸治安管理规定》第13条 ↔ 《立法法》第80条）：
本规定由海南省人民代表大会常务委员会制定，属于省级地方性法规，满足第80条第1款“根据本行政区域的具体情况和实际需要，
在不同宪法、法律、行政法规相抵触的前提下”的制定权要件时为 `established`；一旦抵触上位法即归入 `negated`。
同时第13条替补适用闸门在明确无上位法处罚规定时进入地方罚款阶梯。 -/
theorem art80_provincial_local_regulation_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art80ProvincialLocalRegulation.expected
      ⟨.established, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art80ProvincialLocalRegulation.expected
      ⟨.established, .established, .negated⟩ = .negated ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art80ProvincialLocalRegulation.expected
      ⟨.negated, .established, .established⟩ = .negated ∧
    art13Track? (some false) = some .localPenaltyLadder := by
  decide

/-- 点对点桥接定理 2（第13条第（五）项最高档罚则 ↔ 《行政处罚法》第12条与地方备案审查契约）：
海南省地方性法规在不抵触上位法（`upperAlreadyPrescribes = false`）且已履行补充设定程序时，
第13条设定的罚款与没收违法所得属于地方性法规可补充设定的处罚种类，`checkPenaltyClause .provincialLocalRegulation` 返回空缺陷清单；
若补充设定程序未履行则检出 `missingSupplementalPenaltyProc`；地方性法规绝对不得设定限制人身自由或吊销营业执照。 -/
theorem art13_penalty_clause_filing_review_bridge (d : CoastalFineDisposition)
    (hd : art13LocalFine? (some false) .unauthorizedPilotForeignVesselToClosedPort (some true) = some d) :
    let upperNone : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UpperPenaltyFrame :=
      { upperAlreadyPrescribes := false
        allowedKinds := []
        upperFineMinFen := 0
        upperFineMaxFen := 0
        ruleFineCapFen := none }
    let fineClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := d.minFineFen
        localFineMaxFen := d.maxFineFen
        supplementalProcedureOk := true }
    let confiscationClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .confiscation
        behaviorWithinUpper := true
        localFineMinFen := 0
        localFineMaxFen := 0
        supplementalProcedureOk := true }
    let badProcedureClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := d.minFineFen
        localFineMaxFen := d.maxFineFen
        supplementalProcedureOk := false }
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone fineClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone confiscationClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone badProcedureClause = [.missingSupplementalPenaltyProc] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.localRegPenaltyKindAllowed
      .restrictPersonalFreedom = false ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.localRegPenaltyKindAllowed
      .revokeBusinessLicense = false ∧
    art13Track? (some false) = some .localPenaltyLadder := by
  simp [art13LocalFine?, art13Band] at hd
  cases hd
  decide

/-- 点对点桥接定理 3（第13条地方性法规已制定 ↔ 《行政处罚法》第14条第2款与 `DecisionRules.creation`）：
在海南省地方性法规已就海岸治安罚则作出规定（`regional = established`）后，地方政府规章不得再以“尚未制定法律、法规”为由
独立设定罚款，`DecisionRules.creation.expected` 的当地结果项恒为 `negated`；仅在上位国家规范与地方性法规均未制定时，
地方规章才可在省级人大常委会限额内独立设定警告、通报批评或罚款。 -/
theorem art13_local_rule_creation_precluded_bridge (d : CoastalFineDisposition)
    (hd : art13LocalFine? (some false) .unauthorizedPilotForeignVesselToClosedPort (some true) = some d) :
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .established .established .fine (some d.maxFineFen) none (some d.maxFineFen) =
      (.undetermined, .negated) ∧
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .negated .established .fine (some d.maxFineFen) (some d.maxFineFen) (some d.maxFineFen) =
      (.established, .established) ∧
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .established .established .warning none none none =
      (.established, .negated) := by
  simp [art13LocalFine?, art13Band] at hd
  cases hd
  decide

/-- 综合点对点桥接定理（第13条、第14—15条 ↔ 《立法法》第80条 + `checkPenaltyClause .provincialLocalRegulation` +
`DecisionRules.creation`）：将省级地方性法规权限、罚则备案审查与地方规章不得重复创设罚款三项约束与地方罚则、
成品油转致及刑事责任接口结合为单一合取定理。 -/
theorem coastal_security_pointwise_upper_law_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art80ProvincialLocalRegulation.expected
      ⟨.established, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation
      { upperAlreadyPrescribes := false
        allowedKinds := []
        upperFineMinFen := 0
        upperFineMaxFen := 0
        ruleFineCapFen := none }
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := 500_000
        localFineMaxFen := 3_000_000
        supplementalProcedureOk := true } = [] ∧
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .established .established .fine (some 3_000_000) none (some 3_000_000) =
      (.undetermined, .negated) ∧
    art13Track? (some true) = some .upperLawReferral ∧
    art13Track? (some false) = some .localPenaltyLadder ∧
    art14RefinedOil? (some true) true = some (.smugglingReferral, false) ∧
    art15LiabilityChannels? (some false) (some true) = some (false, true) := by
  decide

end CnLaw.Semantics.Administrative.HainanFtp.CoastalSecurity