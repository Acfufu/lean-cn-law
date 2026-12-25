import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Administrative.DrugControl.Definitions
import CnLaw.Semantics.Administrative.DrugControl.Release
import CnLaw.Semantics.Administrative.DrugControl.Treatment
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港禁毒条例》临时管制物质、口岸与寄递防控、戒毒期限与罚则阶梯（第2、21、25–27、29、44、47–51、53–56、60条）

- **正式法名**：《海南自由贸易港禁毒条例》（海南自由贸易港法规，待全国目录补充登记键 `hainan_ftp_anti_drug_2026`）
- **法源版本**：2026年1月23日海南省第七届人民代表大会常务委员会第二十二次会议通过，2026年1月23日海南省人民代表大会常务委员会公告第100号公布，自2026年3月1日起施行（第60条同时废止《海南经济特区禁毒条例》）
- **阅读导航**：
  1. 第21条、第51条：临时管制物质的临时监控清单准入边界，及个人吸食注射、教唆诱导强迫、提供场所器具条件和违规销售四类处罚阶梯；
  2. 第2条、第25–27条、第29条、第53条：口岸与非设关地涉毒风险防控的查缉主体配置、跨关进出管制物质与依法使用许可桥接、物流寄递禁毒安全保障及20万–50万元罚款；
  3. 第44条、第47–48条：社区康复不超过三年（以36个日历月计，不折算为固定天数）、三年内吸毒或解除强制隔离戒毒未满三年人员的从业禁止与驾驶证申请不受理/依法注销；
  4. 第49–50条、第54–56条：涉毒行为、少量罂粟壳、服务场所、出租房屋与交通运输企业的行政罚款及停业整顿阶梯；
  5. 第60条：2026年3月1日新旧条例交替边界；
  6. 与《禁毒法》期限/妊娠哺乳例外及《行政处罚法》《立法法》第84条第3款的点对点桥接。

## 共用计算口径与模型边界
- 金额统一采用人民币整数**分**（`Nat`，零浮点误差）：200元 = `20_000`，2000元 = `200_000`，5千元 = `500_000`，1万元 = `1_000_000`，2万元 = `2_000_000`，3万元 = `3_000_000`，5万元 = `5_000_000`，10万元 = `10_000_000`，20万元 = `20_000_000`，30万元 = `30_000_000`，50万元 = `50_000_000`。
- “以上”“以下”按含本数（`≤` / `≥`）处理；“未满三年”按不足36个日历月（`m < 36`）处理，不折算为固定天数；“三年内”“情节严重”“少量”等属外部核定事实或配套口径。
- 未决事实以 `FactStatus` 或 `Option` 保留，fail-closed 不推定成立；本模型不替代公安机关等机关的个案裁量与刑事构成要件认定。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.AntiDrug

open CnLaw CnLaw.LawSource CnLaw.Interpretation CnLaw.Organization CnLaw.TimePeriod

/-! ## 一、法源与结构化处罚结果 -/

@[legal_auxiliary "地方性法规《海南自由贸易港禁毒条例》（2026-03-01施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_anti_drug_2026" "海南自由贸易港禁毒条例",
   "2026-03-01", .ordinary article, paragraph⟩

/-- 罚款与附随行政处罚裁量结果（金额单位：人民币分 `Nat`）。 -/
@[legal_auxiliary "结构化行政处罚结果表示类型（金额单位：人民币分），非有限法条枚举"]
structure FineDisposition where
  minFineFen : Nat
  maxFineFen : Nat
  /-- `true` 表示法条用语为“可以并处”，`false` 表示必罚。 -/
  discretionary : Bool
  warning : Bool
  confiscateIllegalProperty : Bool
  confiscateIllegalGains : Bool
  suspensionMonthsMin : Nat
  suspensionMonthsMax : Nat
  revokesLicense : Bool
  deriving DecidableEq, Repr

/-! ## 二、第21条、第51条：临时管制物质与处罚阶梯 -/

@[legal_model, legal_non_action] inductive TempControlViolation where
  | personalUse
  | instigateInduceForce
  | provideVenueOrEquipment
  | unlawfulSale
  deriving DecidableEq, Repr

@[legal_model] def tempControlViolations : List TempControlViolation :=
  [.personalUse, .instigateInduceForce, .provideVenueOrEquipment, .unlawfulSale]

@[legal_model] def tempControlViolationsBinding : LegalModel (List TempControlViolation) :=
  ⟨{ source := ⟨hainanProvision 51 "1",
       "违反临时管制物质管理规定，由县级以上人民政府公安机关没收非法财物，有违法所得的，没收违法所得，并按照下列规定予以处罚：（一）个人吸食、注射相关物质的，予以警告，可以并处二百元以上二千元以下罚款；（二）教唆、诱导、强迫他人吸食、注射相关物质的，处二千元以上一万元以下罚款；情节严重的，处一万元以上五万元以下罚款；（三）为个人吸食、注射相关物质提供场所、器具等条件的，对个人处二千元以上二万元以下罚款；对单位处三千元以上三万元以下罚款；情节严重的，责令停业整顿一个月至三个月；（四）违反临时管制规定销售相关物质的，处一万元以上五万元以下罚款。"⟩
     methods := [.literal]
     conclusion := "第51条对四类违反临时管制物质管理规定的行为分设处罚阶梯，并统一规定没收非法财物和违法所得。"
     scopeNote := "“个人”与“单位”在提供场所器具情形下罚款幅度不同；单位情节严重另责令停业整顿1–3个月。" },
   tempControlViolations⟩

@[legal_model] def tempControlViolationsMapping :
    LegalModel.EnumerationMapping tempControlViolationsBinding :=
  { entries :=
      [("个人吸食", [.personalUse]),
       ("强迫他人吸食", [.instigateInduceForce]),
       ("提供场所", [.provideVenueOrEquipment]),
       ("违反临时管制规定销售", [.unlawfulSale])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第51条罚款阶梯（金额单位：分）。
  - 第（一）项个人吸食、注射与第（四）项违法销售的罚款区间不依情节严重分档，`serious = none` 仍返回确定处罚记录；
  - 第（二）项教唆、诱导、强迫与第（三）项单位提供场所、器具的结果依赖“情节严重”核定，`serious = none` 时 fail-closed 返回 `none`；
  - 第（三）项个人提供场所、器具的罚款区间不依情节严重分档，当前模型仅对单位赋予“情节严重责令停业整顿 1–3 个月”后果，故个人情形下 `serious = none` 仍返回罚款记录（条文本句未明写停业整顿仅限单位，对有经营活动的个人是否适用停业整顿保留待法学核定）。 -/
@[legal_model] def tempControlSubstanceFine? (violation : TempControlViolation)
    (isUnit : Bool) (serious : Option Bool) : Option FineDisposition :=
  match violation with
  | .personalUse =>
      some { minFineFen := 20_000, maxFineFen := 200_000, discretionary := true, warning := true,
             confiscateIllegalProperty := true, confiscateIllegalGains := true,
             suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
  | .instigateInduceForce =>
      match serious with
      | none => none
      | some false =>
          some { minFineFen := 200_000, maxFineFen := 1_000_000, discretionary := false, warning := false,
                 confiscateIllegalProperty := true, confiscateIllegalGains := true,
                 suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
      | some true =>
          some { minFineFen := 1_000_000, maxFineFen := 5_000_000, discretionary := false, warning := false,
                 confiscateIllegalProperty := true, confiscateIllegalGains := true,
                 suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
  | .provideVenueOrEquipment =>
      if isUnit then
        match serious with
        | none => none
        | some false =>
            some { minFineFen := 300_000, maxFineFen := 3_000_000, discretionary := false, warning := false,
                   confiscateIllegalProperty := true, confiscateIllegalGains := true,
                   suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
        | some true =>
            some { minFineFen := 300_000, maxFineFen := 3_000_000, discretionary := false, warning := false,
                   confiscateIllegalProperty := true, confiscateIllegalGains := true,
                   suspensionMonthsMin := 1, suspensionMonthsMax := 3, revokesLicense := false }
      else
        some { minFineFen := 200_000, maxFineFen := 2_000_000, discretionary := false, warning := false,
               confiscateIllegalProperty := true, confiscateIllegalGains := true,
               suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
  | .unlawfulSale =>
      some { minFineFen := 1_000_000, maxFineFen := 5_000_000, discretionary := false, warning := false,
             confiscateIllegalProperty := true, confiscateIllegalGains := true,
             suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }

@[legal_model] def tempControlSubstanceFineModel :
    LegalModel (TempControlViolation → Bool → Option Bool → Option FineDisposition) :=
  ⟨{ source := tempControlViolationsBinding.reading.source
     methods := [.literal]
     conclusion := "个人吸食注射：警告并可以并处200元以上2000元以下罚款；教唆诱导强迫：2000–1万元，情节严重1万–5万元；提供场所器具：个人2000–2万元、单位3000–3万元，单位情节严重的责令停业整顿1–3个月；违规销售：1万–5万元。"
     scopeNote := "第（一）（四）项及第（三）项个人情形的罚款区间不依“情节严重”分档，`serious = none` 仍返回确定罚款记录；第（二）项及第（三）项单位情形依赖“情节严重”核定，`serious = none` 返回 `none`。“情节严重”未由条例定义，属外部核定。此外，第（三）项条文本句未明写停业整顿仅限单位，当前模型仅对单位赋予停业整顿后果，对从事经营活动的个人是否适用停业整顿保留待法学核定。"
     externalFacts := ["违反行为类别、行为人是否为单位、情节是否严重。"] },
   tempControlSubstanceFine?⟩

@[legal_model] def tempControlEligible (stateControlled addictiveOrPrecursor : FactStatus) : FactStatus :=
  stateControlled.not.and addictiveOrPrecursor

@[legal_model] def tempControlEligibleModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨hainanProvision 21 "1",
       "对国家尚未规定管制、具有成瘾性且易被滥用的或者可能用于制造毒品的物质，由省人民政府公安机关会同卫生健康、药品监督管理、应急管理等部门以及专家进行风险评估，编制临时监控清单，加强流向监控和预警，防止其流向涉毒渠道。"⟩
     methods := [.literal]
     conclusion := "临时监控清单的前提是国家尚未规定管制，且具有成瘾性易被滥用或者可能用于制造毒品。"
     scopeNote := "国家管制状态与成瘾性/制毒风险均为外部核定事实；具体列入清单的物质及临时管制期限由省人民政府配套办法确定。"
     externalFacts := ["是否已被国家规定管制、是否具有成瘾性及可能用于制造毒品的风险。"] },
   tempControlEligible⟩

theorem tempControlSubstanceFine_exact
    (violation : TempControlViolation) (isUnit : Bool) (serious : Option Bool) :
    tempControlSubstanceFineModel.expected violation isUnit serious =
      match violation with
      | .personalUse =>
          some { minFineFen := 20_000, maxFineFen := 200_000, discretionary := true, warning := true,
                 confiscateIllegalProperty := true, confiscateIllegalGains := true,
                 suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
      | .instigateInduceForce =>
          match serious with
          | none => none
          | some false =>
              some { minFineFen := 200_000, maxFineFen := 1_000_000, discretionary := false, warning := false,
                     confiscateIllegalProperty := true, confiscateIllegalGains := true,
                     suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
          | some true =>
              some { minFineFen := 1_000_000, maxFineFen := 5_000_000, discretionary := false, warning := false,
                     confiscateIllegalProperty := true, confiscateIllegalGains := true,
                     suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
      | .provideVenueOrEquipment =>
          if isUnit then
            match serious with
            | none => none
            | some false =>
                some { minFineFen := 300_000, maxFineFen := 3_000_000, discretionary := false, warning := false,
                       confiscateIllegalProperty := true, confiscateIllegalGains := true,
                       suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
            | some true =>
                some { minFineFen := 300_000, maxFineFen := 3_000_000, discretionary := false, warning := false,
                       confiscateIllegalProperty := true, confiscateIllegalGains := true,
                       suspensionMonthsMin := 1, suspensionMonthsMax := 3, revokesLicense := false }
          else
            some { minFineFen := 200_000, maxFineFen := 2_000_000, discretionary := false, warning := false,
                   confiscateIllegalProperty := true, confiscateIllegalGains := true,
                   suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
      | .unlawfulSale =>
          some { minFineFen := 1_000_000, maxFineFen := 5_000_000, discretionary := false, warning := false,
                 confiscateIllegalProperty := true, confiscateIllegalGains := true,
                 suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false } := by
  cases violation <;> cases isUnit <;> cases serious with
  | none => rfl
  | some b => cases b <;> rfl

theorem tempControl_ladder_boundaries :
    (∃ d, tempControlSubstanceFine? .personalUse false none = some d ∧
      d.minFineFen = 20_000 ∧ d.maxFineFen = 200_000 ∧ d.discretionary = true ∧ d.warning = true) ∧
    (∃ d0 d1, tempControlSubstanceFine? .instigateInduceForce false (some false) = some d0 ∧
      tempControlSubstanceFine? .instigateInduceForce false (some true) = some d1 ∧
      d0.minFineFen = 200_000 ∧ d0.maxFineFen = 1_000_000 ∧
      d1.minFineFen = 1_000_000 ∧ d1.maxFineFen = 5_000_000) ∧
    tempControlSubstanceFine? .instigateInduceForce false none = none ∧
    tempControlSubstanceFine? .provideVenueOrEquipment true none = none ∧
    (∃ dp, tempControlSubstanceFine? .provideVenueOrEquipment false none = some dp ∧
      dp.minFineFen = 200_000 ∧ dp.maxFineFen = 2_000_000 ∧
      dp.suspensionMonthsMin = 0 ∧ dp.suspensionMonthsMax = 0) ∧
    (∃ d, tempControlSubstanceFine? .provideVenueOrEquipment true (some true) = some d ∧
      d.minFineFen = 300_000 ∧ d.maxFineFen = 3_000_000 ∧
      d.suspensionMonthsMin = 1 ∧ d.suspensionMonthsMax = 3) ∧
    (∃ ds, tempControlSubstanceFine? .unlawfulSale false none = some ds ∧
      ds.minFineFen = 1_000_000 ∧ ds.maxFineFen = 5_000_000) := by
  refine ⟨⟨_, rfl, rfl, rfl, rfl, rfl⟩, ⟨_, _, rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, rfl,
    ⟨_, rfl, rfl, rfl, rfl, rfl⟩, ⟨_, rfl, rfl, rfl, rfl, rfl⟩, ⟨_, rfl, rfl, rfl⟩⟩

theorem art21_tempControl_vs_drugStatus_bridge :
    tempControlEligible .negated .established = .established ∧
    tempControlEligible .established .established = .negated ∧
    CnLaw.Semantics.DrugControlDefinitions.drugStatus
      { named := some .opium,
        other := { stateControlled := .negated, addictionForming := .negated,
                   narcoticOrPsychotropic := .negated } } = .established := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 三、第2、25–27、29、53条：口岸与非设关地查缉及寄递物流安全义务 -/

@[legal_auxiliary "口岸、非设关地与海上查缉场景结构分类，非有限法条枚举"]
inductive InspectionVenue where
  | openPort
  | secondLinePort
  | nonCustomsArea
  | seaArea
  deriving DecidableEq, Repr

@[legal_auxiliary "依法承担毒品查缉或查验职责的机关结构分类"]
inductive InspectionAgency where
  | customs
  | borderInspection
  | maritime
  | publicSecurity
  | coastGuard
  deriving DecidableEq, Repr

@[legal_model] def inspectionAgencyAuthorized (venue : InspectionVenue)
    (agency : InspectionAgency) : Bool :=
  match venue with
  | .openPort | .secondLinePort =>
      agency == .customs || agency == .borderInspection || agency == .maritime
  | .nonCustomsArea => agency == .publicSecurity
  | .seaArea => agency == .coastGuard

@[legal_model] def inspectionAgencyAuthorizedModel :
    LegalModel (InspectionVenue → InspectionAgency → Bool) :=
  ⟨{ source := ⟨hainanProvision 26 "1",
       "海关、边检、海事等口岸查验机构按照各自职责，在对外开放口岸和“二线口岸”对相关货物、物品、交通运输工具和人员依法进行查验。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 2 "2",
          "海南自由贸易港建立健全毒品风险预警和防控体系，加强对口岸、非设关地的毒品管控，防范和化解跨境毒品走私、毒品扩散蔓延等涉毒风险。"⟩,
         .relatedProvision, "第2条第2款确立口岸与非设关地毒品风险防控体系。"⟩,
        ⟨⟨hainanProvision 27 "1",
          "公安机关应当在非设关地的机场、港口、码头、火车站、长途汽车站、物流集散地等场所对相关货物、物品、交通运输工具和人员依法开展毒品查缉工作。"⟩,
         .relatedProvision, "第27条第1款将非设关地场所的毒品查缉职责配置给公安机关。"⟩,
        ⟨⟨hainanProvision 27 "2",
          "海警机构应当在管辖范围内对海上相关货物、物品、交通运输工具和人员进行检查，依法加强海上毒品查缉。"⟩,
         .relatedProvision, "第27条第2款将海上毒品查缉职责配置给海警机构。"⟩]
     conclusion := "对外开放口岸和“二线口岸”由海关、边检、海事等口岸查验机构依法查验；非设关地场所由公安机关查缉；海上由海警机构查缉。"
     scopeNote := "仅刻画第26条第1款与第27条明文点名的主责查验/查缉机关；第25条联合执法机制不排除其他部门协同。"
     externalFacts := ["查验场所是否属于对外开放口岸、“二线口岸”、非设关地或海上，以及执法机关身份。"] },
   inspectionAgencyAuthorized⟩

theorem portInspection_venue_agency_matrix :
    inspectionAgencyAuthorized .openPort .customs = true ∧
    inspectionAgencyAuthorized .secondLinePort .maritime = true ∧
    inspectionAgencyAuthorized .nonCustomsArea .publicSecurity = true ∧
    inspectionAgencyAuthorized .nonCustomsArea .customs = false ∧
    inspectionAgencyAuthorized .seaArea .coastGuard = true := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

@[legal_model] def crossBorderControlledMovementAllowed
    (f : CnLaw.Semantics.DrugControlDefinitions.LawfulUseFacts) :
    CnLaw.Semantics.DrugControlDefinitions.ActivityPermissions :=
  CnLaw.Semantics.DrugControlDefinitions.permissions2p2 f

@[legal_model] def crossBorderControlledMovementModel :
    LegalModel (CnLaw.Semantics.DrugControlDefinitions.LawfulUseFacts →
      CnLaw.Semantics.DrugControlDefinitions.ActivityPermissions) :=
  ⟨{ source := ⟨hainanProvision 25 "1",
       "境外与海南自由贸易港之间、海南自由贸易港与内地之间，麻醉药品、精神药品和易制毒化学品应当按照国家和本省有关规定进出。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 25 "2",
          "海关、边检、公安机关、海警机构等有关部门和单位应当根据海南自由贸易港涉毒风险防控要求，运用信息化、智能化等科技手段对进出海南自由贸易港的货物、物品、交通运输工具和人员进行精准识别、依法查验和快速处置，加大对高风险对象的日常监管和查验力度，建立健全联合执法机制，加强信息共享和协同联动，联合打击环海岸线和海上涉毒违法犯罪活动，防止毒品经海南自由贸易港流入和流出。"⟩,
         .relatedProvision, "第25条第2款要求对进出自贸港的货物、物品、交通运输工具和人员精准识别、依法查验和快速处置。"⟩]
     conclusion := "麻醉药品、精神药品和易制毒化学品跨关进出仍须依照国家和本省有关规定办理，与《禁毒法》第2条第2款依法使用许可衔接。"
     scopeNote := "不替代海关、药监等许可、备案与进出口审批要件。"
     externalFacts := ["医疗、教学、科研目的、行为合法性及对象是否属于麻醉药品或精神药品。"] },
   crossBorderControlledMovementAllowed⟩

theorem art25_controlledMovement_permissions_bridge
    (f : CnLaw.Semantics.DrugControlDefinitions.LawfulUseFacts) :
    crossBorderControlledMovementAllowed f =
      CnLaw.Semantics.DrugControlDefinitions.permissions2p2 f := rfl

@[legal_auxiliary "邮政快递物流企业类型结构分类"]
inductive LogisticsEnterpriseKind where
  | logistics
  | postalOrExpress
  deriving DecidableEq, Repr

@[legal_auxiliary "寄递物流企业违反禁毒安全保障义务情形结构分类"]
inductive LogisticsViolation where
  | failsSafetySystem
  | failsToReportSuspected
  deriving DecidableEq, Repr

@[legal_model] def logisticsPenalty? (kind : LogisticsEnterpriseKind)
    (violation : LogisticsViolation) (causedCase : Option Bool) : Option FineDisposition :=
  match violation with
  | .failsSafetySystem =>
      match causedCase with
      | some true =>
          match kind with
          | .logistics =>
              some { minFineFen := 20_000_000, maxFineFen := 50_000_000, discretionary := false, warning := false,
                     confiscateIllegalProperty := false, confiscateIllegalGains := false,
                     suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
          | .postalOrExpress => none
      | _ => none
  | .failsToReportSuspected =>
      some { minFineFen := 3_000_000, maxFineFen := 5_000_000, discretionary := false, warning := true,
             confiscateIllegalProperty := false, confiscateIllegalGains := false,
             suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }

@[legal_model] def logisticsPenaltyModel :
    LegalModel (LogisticsEnterpriseKind → LogisticsViolation → Option Bool →
      Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 53 "1",
       "物流企业未实行禁毒安全保障制度的，由相关主管部门责令改正；导致发生涉毒案件的，由公安机关处二十万元以上五十万元以下罚款。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 29 "1",
          "邮政、快递、物流企业应当按照有关规定落实收寄验视、实名收寄、安全检查、报告协查和从业人员禁毒培训等禁毒安全保障制度，配备必要的硬件设施和技术装备，加强对寄递、运输物品的禁毒安全检查；发现寄递、运输疑似毒品、毒品原植物及其种子、幼苗或者非法寄递、运输易制毒化学品的，应当立即停止服务，及时向行业主管部门和公安机关报告。"⟩,
         .relatedProvision, "第29条第1款规定寄递物流企业禁毒安全保障制度及发现疑似毒品后的停止服务和报告义务。"⟩,
        ⟨⟨hainanProvision 53 "2",
          "邮政、快递企业未建立健全或者未严格执行禁毒安全保障制度的，由相关主管部门责令改正；导致发生涉毒案件的，依照有关法律法规予以处罚。"⟩,
         .relatedProvision, "第53条第2款对邮政、快递企业导致涉毒案件转致有关法律法规处罚，不设本地固定罚款额。"⟩,
        ⟨⟨hainanProvision 53 "3",
          "物流、邮政、快递企业发现收寄疑似毒品或者非法寄递麻醉药品、精神药品和易制毒化学品未向相关部门报告的，由相关主管部门予以警告，并处三万元以上五万元以下罚款。"⟩,
         .relatedProvision, "第53条第3款规定未报告疑似毒品或非法寄递的警告并处3万–5万元罚款。"⟩]
     conclusion := "物流企业未实行禁毒安全保障制度并导致涉毒案件的，处20万–50万元罚款；邮政、快递企业同类情形转致其他法律法规（本地固定幅度返回 none）；三类企业发现疑似毒品或非法寄递未报告的，警告并处3万–5万元罚款。"
     scopeNote := "“未实行安全制度”与“导致涉毒案件”须同时成立方触发20万–50万元罚款；未导致案件仅责令改正，不产生本条罚款。"
     externalFacts := ["企业类型、是否实行禁毒安全保障制度、是否导致涉毒案件、是否发现并应报告。"] },
   logisticsPenalty?⟩

theorem art53_logistics_ladder_boundaries :
    (∃ d, logisticsPenalty? .logistics .failsSafetySystem (some true) = some d ∧
      d.minFineFen = 20_000_000 ∧ d.maxFineFen = 50_000_000) ∧
    logisticsPenalty? .postalOrExpress .failsSafetySystem (some true) = none ∧
    logisticsPenalty? .logistics .failsSafetySystem none = none ∧
    (∃ d, logisticsPenalty? .postalOrExpress .failsToReportSuspected (some false) = some d ∧
      d.minFineFen = 3_000_000 ∧ d.maxFineFen = 5_000_000 ∧ d.warning = true) := by
  refine ⟨⟨_, rfl, rfl, rfl⟩, rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩⟩

/-! ## 四、第44、47–48条：社区康复期限、从业禁止与驾驶证处理 -/

@[legal_model] def art44CommunityRehab (released competent : FactStatus) (months : Nat) : FactStatus :=
  if 0 < months ∧ months ≤ 36 then released.and competent else .negated

@[legal_model] def art44CommunityRehabModel : LegalModel (FactStatus → FactStatus → Nat → FactStatus) :=
  ⟨{ source := ⟨hainanProvision 44 "1",
       "对被解除强制隔离戒毒的人员，作出强制隔离戒毒决定的公安机关可以责令其在户籍所在地或者现居住地接受不超过三年的社区康复，并出具戒毒人员社区康复决定书。"⟩
     methods := [.literal]
     conclusion := "解除强制隔离戒毒后，原决定公安机关可以责令不超过三年的社区康复；三年以36个日历月计量，与《禁毒法》第48条第1款上限一致。"
     scopeNote := "核对拟责令期间是否为正且不超过36个月，不推算起算日、实际届满日或当然责令。"
     assumptions := ["一年按十二个日历月计，不使用固定天数换算。"]
     externalFacts := ["是否实际被解除强制隔离戒毒、作出决定且有权责令的公安机关身份、拟定社区康复月数。"] },
   art44CommunityRehab⟩

theorem art44_rehab_three_year_boundary :
    art44CommunityRehab .established .established 36 = .established ∧
    art44CommunityRehab .established .established 37 = .negated ∧
    art44CommunityRehab .established .established 0 = .negated := by
  decide

theorem art44_communityRehab_mayOrder_bridge (r c : FactStatus) (m : Nat) :
    art44CommunityRehab r c m = CnLaw.Semantics.DrugControl.mayOrder r c m := by
  rfl

@[legal_model] def art47EmploymentRestriction (usedWithinThreeYears : FactStatus)
    (monthsSinceRelease : Option Nat) : FactStatus :=
  let releaseBar :=
    match monthsSinceRelease with
    | none => FactStatus.undetermined
    | some m => FactStatus.ofBool (decide (m < 36))
  usedWithinThreeYears.or releaseBar

@[legal_model] def art47EmploymentRestrictionModel : LegalModel (FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := ⟨hainanProvision 47 "1",
       "三年内有吸食、注射毒品行为或者解除强制隔离戒毒措施未满三年的人员，用人单位不得安排其从事下列工作："⟩
     methods := [.literal]
     conclusion := "三年内有吸食、注射毒品行为，或者解除强制隔离戒毒措施未满三年（不足36个月）的人员，用人单位不得安排其从事第47条第1款所列七类岗位。"
     scopeNote := "本函数只刻画从业禁止触发条件，不逐一展开七类岗位及录用前查询、录用后检测程序；用人单位违反的处罚另见第49条等规定。"
     assumptions := ["未满三年按不足36个日历月（m < 36）判断；满36个月解除限制。"]
     externalFacts := ["三年内是否有吸食、注射毒品行为；解除强制隔离戒毒至拟录用时的完整月数。"] },
   art47EmploymentRestriction⟩

theorem art47_three_year_employment_boundary :
    art47EmploymentRestriction .negated (some 35) = .established ∧
    art47EmploymentRestriction .negated (some 36) = .negated ∧
    art47EmploymentRestriction .negated none = .undetermined ∧
    art47EmploymentRestriction .established (some 36) = .established := by
  decide

@[legal_model] def art48LicenseAction (usedWithinThreeYears : FactStatus)
    (monthsSinceRelease : Option Nat) (longTermDependencyUnresolved caughtDrivingAfterUse
    inCommunityOrIsolation : FactStatus) : FactStatus × FactStatus :=
  let releaseBar :=
    match monthsSinceRelease with
    | none => FactStatus.undetermined
    | some m => FactStatus.ofBool (decide (m < 36))
  (usedWithinThreeYears.or (releaseBar.or longTermDependencyUnresolved),
   caughtDrivingAfterUse.or (inCommunityOrIsolation.or longTermDependencyUnresolved))

@[legal_model] def art48LicenseActionModel :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := ⟨hainanProvision 48 "1",
       "对三年内有吸毒行为，解除强制隔离戒毒措施未满三年，或者长期服用依赖性精神药品成瘾尚未戒除的人员，不得驾驶交通运输工具，其机动车驾驶证的申请依法不予受理。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 48 "2",
          "被查获有吸食、注射毒品后驾驶机动车行为，吸毒成瘾人员正在被执行社区戒毒、社区康复、强制隔离戒毒的，或者长期服用依赖性精神药品成瘾尚未戒除的人员，已取得的机动车驾驶证应当依法注销。"⟩,
         .relatedProvision, "第48条第2款规定已取得驾驶证的注销情形。"⟩]
     conclusion := "返回二元状态：第一项为驾驶证申请依法不予受理（三年内吸毒、解除强制隔离戒毒未满三年或长期服用依赖性精神药品成瘾未戒除）；第二项为已取得驾驶证依法注销（毒驾被查获、正在接受社区戒毒/康复/强制隔离戒毒或长期依赖未戒除）。"
     scopeNote := "两分支可同时成立；`inCommunityOrIsolation` 专指法条所限的吸毒成瘾人员正在被执行社区戒毒、社区康复、强制隔离戒毒三种措施之一；只判断法定处理条件，不替代公安机关行政决定及驾驶证注销程序。"
     assumptions := ["未满三年按不足36个日历月判断。"]
     externalFacts := ["吸毒行为发生时间、解除强制隔离戒毒月数、长期服用依赖性精神药品成瘾状态、毒驾查获及（吸毒成瘾人员）社区戒毒/社区康复/强制隔离戒毒措施执行状态。"] },
   art48LicenseAction⟩

theorem art48_license_actions_exact
    (usedWithinThreeYears : FactStatus) (monthsSinceRelease : Option Nat)
    (longTermDependencyUnresolved caughtDrivingAfterUse inCommunityOrIsolation : FactStatus) :
    let releaseBar :=
      match monthsSinceRelease with
      | none => FactStatus.undetermined
      | some m => FactStatus.ofBool (decide (m < 36))
    art48LicenseAction usedWithinThreeYears monthsSinceRelease longTermDependencyUnresolved
        caughtDrivingAfterUse inCommunityOrIsolation =
      (usedWithinThreeYears.or (releaseBar.or longTermDependencyUnresolved),
       caughtDrivingAfterUse.or (inCommunityOrIsolation.or longTermDependencyUnresolved)) := by
  rfl

theorem art48_refusal_established_iff
    (usedWithinThreeYears : FactStatus) (monthsSinceRelease : Option Nat)
    (longTermDependencyUnresolved caughtDrivingAfterUse inCommunityOrIsolation : FactStatus) :
    (art48LicenseAction usedWithinThreeYears monthsSinceRelease longTermDependencyUnresolved
        caughtDrivingAfterUse inCommunityOrIsolation).1 = .established ↔
      usedWithinThreeYears = .established ∨
      (∃ m, monthsSinceRelease = some m ∧ m < 36) ∨
      longTermDependencyUnresolved = .established := by
  cases usedWithinThreeYears <;> cases longTermDependencyUnresolved <;>
    cases monthsSinceRelease with
    | none => simp [art48LicenseAction, FactStatus.or]
    | some m =>
      by_cases hm : m < 36 <;>
        simp [art48LicenseAction, FactStatus.ofBool, FactStatus.or, hm]

theorem art48_refusal_negated_iff
    (usedWithinThreeYears : FactStatus) (monthsSinceRelease : Option Nat)
    (longTermDependencyUnresolved caughtDrivingAfterUse inCommunityOrIsolation : FactStatus) :
    (art48LicenseAction usedWithinThreeYears monthsSinceRelease longTermDependencyUnresolved
        caughtDrivingAfterUse inCommunityOrIsolation).1 = .negated ↔
      usedWithinThreeYears = .negated ∧
      (∃ m, monthsSinceRelease = some m ∧ 36 ≤ m) ∧
      longTermDependencyUnresolved = .negated := by
  cases usedWithinThreeYears <;> cases longTermDependencyUnresolved <;>
    cases monthsSinceRelease with
    | none => simp [art48LicenseAction, FactStatus.or]
    | some m =>
      by_cases hm : m < 36 <;>
        simp [art48LicenseAction, FactStatus.ofBool, FactStatus.or, hm, Nat.le_of_not_lt]

theorem art48_cancellation_established_iff
    (usedWithinThreeYears : FactStatus) (monthsSinceRelease : Option Nat)
    (longTermDependencyUnresolved caughtDrivingAfterUse inCommunityOrIsolation : FactStatus) :
    (art48LicenseAction usedWithinThreeYears monthsSinceRelease longTermDependencyUnresolved
        caughtDrivingAfterUse inCommunityOrIsolation).2 = .established ↔
      caughtDrivingAfterUse = .established ∨
      inCommunityOrIsolation = .established ∨
      longTermDependencyUnresolved = .established := by
  cases caughtDrivingAfterUse <;> cases inCommunityOrIsolation <;>
    cases longTermDependencyUnresolved <;>
    simp [art48LicenseAction, FactStatus.or]

theorem art48_cancellation_negated_iff
    (usedWithinThreeYears : FactStatus) (monthsSinceRelease : Option Nat)
    (longTermDependencyUnresolved caughtDrivingAfterUse inCommunityOrIsolation : FactStatus) :
    (art48LicenseAction usedWithinThreeYears monthsSinceRelease longTermDependencyUnresolved
        caughtDrivingAfterUse inCommunityOrIsolation).2 = .negated ↔
      caughtDrivingAfterUse = .negated ∧
      inCommunityOrIsolation = .negated ∧
      longTermDependencyUnresolved = .negated := by
  cases caughtDrivingAfterUse <;> cases inCommunityOrIsolation <;>
    cases longTermDependencyUnresolved <;>
    simp [art48LicenseAction, FactStatus.or]

theorem art48_license_actions_boundary :
    art48LicenseAction .negated (some 36) .negated .negated .negated = (.negated, .negated) ∧
    art48LicenseAction .negated (some 36) .undetermined .negated .negated = (.undetermined, .undetermined) ∧
    art48LicenseAction .negated (some 35) .negated .negated .negated = (.established, .negated) ∧
    art48LicenseAction .negated (some 36) .negated .established .negated = (.negated, .established) ∧
    art48LicenseAction .negated (some 36) .negated .negated .established = (.negated, .established) ∧
    art48LicenseAction .negated (some 36) .established .negated .negated = (.established, .established) ∧
    art48LicenseAction .established (some 36) .negated .negated .negated = (.established, .negated) := by
  decide

/-! ## 五、第49–50、54–56条：涉毒行政罚款与停业整顿阶梯 -/

@[legal_model] def art49Fine? (notCriminal : Option Bool) : Option FineDisposition :=
  match notCriminal with
  | some true =>
      some { minFineFen := 1_000_000, maxFineFen := 5_000_000, discretionary := false, warning := false,
             confiscateIllegalProperty := true, confiscateIllegalGains := true,
             suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
  | _ => none

@[legal_model] def art49FineModel : LegalModel (Option Bool → Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 49 "1",
       "有下列行为之一，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，由县级以上人民政府公安机关依法给予行政拘留，没收非法财物，有违法所得的，没收违法所得，并处一万元以上五万元以下罚款："⟩
     methods := [.literal]
     conclusion := "第49条第1款所列八类涉毒行为尚不构成犯罪的，行政拘留、没收非法财物及违法所得，并处1万–5万元罚款；构成犯罪的转刑事责任。第2款为他人吸毒提供器具或便利的，同幅度罚款。"
     scopeNote := "模型只刻画“尚不构成犯罪”下的罚款幅度及没收项目，行政拘留与刑事责任由其他规范衔接。"
     externalFacts := ["是否构成犯罪及具体行为类型。"] },
   art49Fine?⟩

@[legal_model] def art50PoppyShellFine : LegalModel FineDisposition :=
  ⟨{ source := ⟨hainanProvision 50 "1",
       "非法买卖、运输、携带、持有、使用少量罂粟壳的，由县级以上人民政府公安机关依法给予行政拘留，没收非法财物，有违法所得的，没收违法所得，并处五千元以上三万元以下罚款。"⟩
     methods := [.literal]
     conclusion := "非法买卖、运输、携带、持有、使用少量罂粟壳的，行政拘留、没收非法财物及违法所得，并处5千–3万元罚款。"
     scopeNote := "“少量”的数量标准条例未界定，由配套执法口径核定；本模型仅刻画法定罚款幅度。" },
   { minFineFen := 500_000, maxFineFen := 3_000_000, discretionary := false, warning := false,
     confiscateIllegalProperty := true, confiscateIllegalGains := true,
     suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }⟩

@[legal_model] def art54VenueFine? (notCriminal serious : Option Bool) : Option FineDisposition :=
  match notCriminal with
  | some true =>
      match serious with
      | none => none
      | some false =>
          some { minFineFen := 10_000_000, maxFineFen := 30_000_000, discretionary := false, warning := false,
                 confiscateIllegalProperty := true, confiscateIllegalGains := true,
                 suspensionMonthsMin := 3, suspensionMonthsMax := 6, revokesLicense := false }
      | some true =>
          some { minFineFen := 30_000_000, maxFineFen := 50_000_000, discretionary := false, warning := false,
                 confiscateIllegalProperty := true, confiscateIllegalGains := true,
                 suspensionMonthsMin := 3, suspensionMonthsMax := 6, revokesLicense := true }
  | _ => none

@[legal_model] def art54VenueFineModel :
    LegalModel (Option Bool → Option Bool → Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 54 "1",
       "旅馆、会所、茶艺馆、咖啡厅、酒吧、歌舞娱乐、互联网上网等服务场所的经营者、管理者及其从业人员为进入其场所的人员实施毒品违法犯罪行为提供条件，构成犯罪的，依法追究刑事责任，由原发证部门依法吊销经营许可证；尚不构成犯罪的，由县级以上人民政府公安机关没收违法所得和非法财物，责令停业整顿三个月至六个月，并处十万元以上三十万元以下罚款；情节严重的，处三十万元以上五十万元以下罚款，由原发证部门依法吊销经营许可证。对法定代表人、直接负责的主管人员和其他直接责任人员处五万元以上十万元以下罚款。"⟩
     methods := [.literal]
     conclusion := "服务场所提供条件尚不构成犯罪的：停业整顿3–6个月并处10万–30万元罚款；情节严重的处30万–50万元罚款并吊销经营许可证。"
     scopeNote := "对法定代表人、直接负责的主管人员和其他直接责任人员的5万–10万元另项罚款未并入本函数，留待扩展；吊销“经营许可证”归入 revokesLicense 字段。"
     externalFacts := ["是否构成犯罪、情节是否严重。"] },
   art54VenueFine?⟩

@[legal_model] def art54OmissionFines : LegalModel (FineDisposition × FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 54 "2",
       "旅馆、会所、茶艺馆、咖啡厅、酒吧、歌舞娱乐、互联网上网等服务场所，未按照规定落实禁毒防范措施，由公安机关予以警告并责令改正；致使在其场所内发生毒品违法犯罪活动的，或者发现本场所内有贩卖、吸食、注射毒品等违法犯罪活动，不报告公安机关或者协助调查取证的，由县级以上人民政府公安机关对单位处五万元以上十万元以下罚款，对直接负责的主管人员和其他直接责任人员处一万元以上三万元以下罚款，由原发证部门依法吊销经营许可证。"⟩
     methods := [.literal]
     conclusion := "服务场所未落实禁毒防范措施并致使场所内发生毒品违法犯罪活动，或发现不报告/不协助调查取证的：单位处5万–10万元罚款并可吊销经营许可证，直接责任人员处1万–3万元罚款。"
     scopeNote := "组成项依次为单位罚款与直接责任人员罚款；前置的警告并责令改正阶段不在本函数返回结果内。" },
   ({ minFineFen := 5_000_000, maxFineFen := 10_000_000, discretionary := false, warning := false,
      confiscateIllegalProperty := false, confiscateIllegalGains := false,
      suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := true },
    { minFineFen := 1_000_000, maxFineFen := 3_000_000, discretionary := false, warning := false,
      confiscateIllegalProperty := false, confiscateIllegalGains := false,
      suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false })⟩

@[legal_model] def art55RentalFine? (isUnit : Bool) (serious : Option Bool) : Option FineDisposition :=
  if !isUnit then none
  else match serious with
    | none => none
    | some false =>
        some { minFineFen := 100_000, maxFineFen := 300_000, discretionary := false, warning := true,
               confiscateIllegalProperty := false, confiscateIllegalGains := false,
               suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
    | some true =>
        some { minFineFen := 300_000, maxFineFen := 3_000_000, discretionary := false, warning := true,
               confiscateIllegalProperty := false, confiscateIllegalGains := false,
               suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }

@[legal_model] def art55RentalFineModel : LegalModel (Bool → Option Bool → Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 55 "1",
       "房屋出租人、管理人、物业服务企业发现出租房屋内有毒品违法犯罪活动，未向公安机关报告的，对个人按照《中华人民共和国治安管理处罚法》的相关规定予以处罚；对单位由公安机关予以警告，处一千元以上三千元以下罚款，情节严重的处三千元以上三万元以下罚款，并对其直接负责的主管人员和其他直接责任人员依法处罚。"⟩
     methods := [.literal]
     conclusion := "单位未报告出租房屋内毒品违法犯罪活动的，警告并处1千–3千元罚款，情节严重的3千–3万元；个人依《治安管理处罚法》另行处罚，本地条例不设固定罚款额。"
     scopeNote := "个人情形返回 none 表示不在本条例固定罚款幅度内，不表示不予处罚。"
     externalFacts := ["主体是否为单位、是否发现未报告、情节是否严重。"] },
   art55RentalFine?⟩

@[legal_auxiliary "道路运输企业违反驾驶人员涉毒筛查义务情形结构分类"]
inductive TransportViolation where
  | failsScreeningSystem
  | failsStopOrReport
  deriving DecidableEq, Repr

@[legal_model] def art56TransportFine? (violation : TransportViolation)
    (overdueUncorrected : Bool) (serious : Option Bool) : Option FineDisposition :=
  match violation with
  | .failsScreeningSystem =>
      if !overdueUncorrected then none
      else some { minFineFen := 500_000, maxFineFen := 2_000_000, discretionary := false, warning := true,
                  confiscateIllegalProperty := false, confiscateIllegalGains := false,
                  suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
  | .failsStopOrReport =>
      match serious with
      | none => none
      | some false =>
          some { minFineFen := 1_000_000, maxFineFen := 5_000_000, discretionary := false, warning := true,
                 confiscateIllegalProperty := false, confiscateIllegalGains := false,
                 suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }
      | some true =>
          some { minFineFen := 5_000_000, maxFineFen := 10_000_000, discretionary := false, warning := true,
                 confiscateIllegalProperty := false, confiscateIllegalGains := false,
                 suspensionMonthsMin := 0, suspensionMonthsMax := 0, revokesLicense := false }

@[legal_model] def art56TransportFineModel :
    LegalModel (TransportViolation → Bool → Option Bool → Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 56 "1",
       "交通运输企业未建立健全驾驶人员涉毒筛查制度，未将吸毒筛查纳入驾驶人员体检项目的，由交通运输主管部门予以警告并责令改正，逾期不改正的，处五千元以上二万元以下罚款；发现驾驶人员有吸毒行为，未责令其停止驾驶并向有关部门报告的，由交通运输主管部门予以警告，处一万元以上五万元以下罚款；情节严重的，处五万元以上十万元以下罚款，并可以吊销相关许可证。"⟩
     methods := [.literal]
     conclusion := "未建立筛查制度或未纳入体检：警告并责令改正，逾期不改正处5千–2万元；发现吸毒未责令停止驾驶并报告：警告并处1万–5万元，情节严重5万–10万元并可吊销相关许可证。"
     scopeNote := "“可以吊销相关许可证”为裁量性后果，未并入 revokesLicense 必然后果字段；逾期不改正才触发第一项罚款。"
     externalFacts := ["违反情形、是否逾期不改正、情节是否严重。"] },
   art56TransportFine?⟩

theorem art49_art50_fine_ladders :
    (∃ d, art49Fine? (some true) = some d ∧ d.minFineFen = 1_000_000 ∧
      d.maxFineFen = 5_000_000 ∧ d.confiscateIllegalProperty = true) ∧
    art49Fine? (some false) = none ∧ art49Fine? none = none ∧
    art50PoppyShellFine.expected.minFineFen = 500_000 ∧
    art50PoppyShellFine.expected.maxFineFen = 3_000_000 := by
  refine ⟨⟨_, rfl, rfl, rfl, rfl⟩, rfl, rfl, rfl, rfl⟩

theorem art54_art55_art56_ladders :
    (∃ d0 d1, art54VenueFine? (some true) (some false) = some d0 ∧
      art54VenueFine? (some true) (some true) = some d1 ∧
      d0.minFineFen = 10_000_000 ∧ d0.maxFineFen = 30_000_000 ∧
      d0.suspensionMonthsMin = 3 ∧ d0.suspensionMonthsMax = 6 ∧
      d1.minFineFen = 30_000_000 ∧ d1.maxFineFen = 50_000_000 ∧ d1.revokesLicense = true) ∧
    art54OmissionFines.expected.1.minFineFen = 5_000_000 ∧
    art54OmissionFines.expected.1.maxFineFen = 10_000_000 ∧
    art54OmissionFines.expected.2.minFineFen = 1_000_000 ∧
    art54OmissionFines.expected.2.maxFineFen = 3_000_000 ∧
    art55RentalFine? false (some false) = none ∧
    art55RentalFine? false (some true) = none ∧
    art55RentalFine? false none = none ∧
    art55RentalFine? true none = none ∧
    (∃ r0 r1, art55RentalFine? true (some false) = some r0 ∧
      art55RentalFine? true (some true) = some r1 ∧
      r0.warning = true ∧ r0.minFineFen = 100_000 ∧ r0.maxFineFen = 300_000 ∧
      r1.warning = true ∧ r1.minFineFen = 300_000 ∧ r1.maxFineFen = 3_000_000) ∧
    art56TransportFine? .failsScreeningSystem false (some false) = none ∧
    (∃ t0 t1, art56TransportFine? .failsScreeningSystem true (some false) = some t0 ∧
      art56TransportFine? .failsStopOrReport true (some false) = some t1 ∧
      t0.minFineFen = 500_000 ∧ t0.maxFineFen = 2_000_000 ∧
      t1.minFineFen = 1_000_000 ∧ t1.maxFineFen = 5_000_000) := by
  refine ⟨⟨_, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, rfl, rfl, rfl,
    rfl, rfl, rfl, rfl,
    ⟨_, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, ⟨_, _, rfl, rfl, rfl, rfl, rfl, rfl⟩⟩

theorem art55_rental_fine_exact
    (isUnit : Bool) (serious : Option Bool) :
    art55RentalFine? isUnit serious =
      if !isUnit then none
      else match serious with
      | none => none
      | some false =>
          some { minFineFen := 100_000, maxFineFen := 300_000, discretionary := false,
                 warning := true, confiscateIllegalProperty := false,
                 confiscateIllegalGains := false, suspensionMonthsMin := 0,
                 suspensionMonthsMax := 0, revokesLicense := false }
      | some true =>
          some { minFineFen := 300_000, maxFineFen := 3_000_000, discretionary := false,
                 warning := true, confiscateIllegalProperty := false,
                 confiscateIllegalGains := false, suspensionMonthsMin := 0,
                 suspensionMonthsMax := 0, revokesLicense := false } := by
  cases isUnit <;> cases serious with
  | none => rfl
  | some b => cases b <;> rfl

theorem art56_transport_fine_exact
    (v : TransportViolation) (overdueUncorrected : Bool) (serious : Option Bool) :
    art56TransportFine? v overdueUncorrected serious =
      match v with
      | .failsScreeningSystem =>
          if overdueUncorrected then
            some { minFineFen := 500_000, maxFineFen := 2_000_000, discretionary := false,
                   warning := true, confiscateIllegalProperty := false,
                   confiscateIllegalGains := false, suspensionMonthsMin := 0,
                   suspensionMonthsMax := 0, revokesLicense := false }
          else none
      | .failsStopOrReport =>
          match serious with
          | none => none
          | some false =>
              some { minFineFen := 1_000_000, maxFineFen := 5_000_000, discretionary := false,
                     warning := true, confiscateIllegalProperty := false,
                     confiscateIllegalGains := false, suspensionMonthsMin := 0,
                     suspensionMonthsMax := 0, revokesLicense := false }
          | some true =>
              some { minFineFen := 5_000_000, maxFineFen := 10_000_000, discretionary := false,
                     warning := true, confiscateIllegalProperty := false,
                     confiscateIllegalGains := false, suspensionMonthsMin := 0,
                     suspensionMonthsMax := 0, revokesLicense := false } := by
  cases v <;> cases overdueUncorrected <;> cases serious <;> rfl

/-! ## 六、第60条：施行日与旧条例废止边界 -/

@[legal_auxiliary "新旧条例交替时间效力状态结构分类"]
inductive ValidityTransition where
  | oldRegimeBeforeEffective
  | newRegimeFromEffective
  deriving DecidableEq, Repr

@[legal_model] def art60ValidityAt (day : Ymd) : ValidityTransition :=
  if day.lt ⟨2026, 3, 1⟩ then .oldRegimeBeforeEffective else .newRegimeFromEffective

@[legal_model] def art60ValidityModel : LegalModel (Ymd → ValidityTransition) :=
  ⟨{ source := ⟨hainanProvision 60 "1",
       "本条例自2026年3月1日起施行。《海南经济特区禁毒条例》同时废止。"⟩
     methods := [.literal]
     conclusion := "2026年3月1日之前适用原《海南经济特区禁毒条例》；自2026年3月1日起适用本条例且原条例同时废止。"
     scopeNote := "仅以施行日作新旧交替边界，不追溯评价既往行为，不处理过渡衔接细则。"
     assumptions := ["日期以公历年月日比较。"] },
   art60ValidityAt⟩

@[legal_model] def art60ValidityAt? (day : Ymd) : Option ValidityTransition :=
  if day.valid then
    some (art60ValidityAt day)
  else
    none

@[legal_model] def art60ValidityAtOptModel : LegalModel (Ymd → Option ValidityTransition) :=
  ⟨{ source := ⟨hainanProvision 60 "1",
       "本条例自2026年3月1日起施行。《海南经济特区禁毒条例》同时废止。"⟩
     methods := [.literal]
     conclusion := "有效公历日在2026年3月1日之前为旧制度期，自2026年3月1日起适用本条例且原条例同时废止；无效公历日 fail-closed 返回 none。"
     scopeNote := "仅刻画本条例是否已至施行日（旧制度期不单独推定任意早年均适用原条例），不追溯评价既往行为；无效公历日不得归入任一制度期。"
     assumptions := ["日期以有效公历年月日比较。"] },
   art60ValidityAt?⟩

theorem art60_validity_at_iff (day : Ymd) :
    art60ValidityAt? day = none ↔ day.valid = false := by
  unfold art60ValidityAt?
  cases h : day.valid <;> simp

theorem art60_effective_and_repeal_boundary :
    art60ValidityAt ⟨2026, 2, 28⟩ = .oldRegimeBeforeEffective ∧
    art60ValidityAt ⟨2026, 3, 1⟩ = .newRegimeFromEffective ∧
    art60ValidityAt ⟨2026, 3, 2⟩ = .newRegimeFromEffective ∧
    art60ValidityAt? ⟨2026, 2, 28⟩ = some .oldRegimeBeforeEffective ∧
    art60ValidityAt? ⟨2026, 3, 1⟩ = some .newRegimeFromEffective ∧
    art60ValidityAt? ⟨2026, 2, 29⟩ = none ∧
    art60ValidityAt? ⟨2026, 13, 1⟩ = none := by
  decide

/-! ## 七、上位法点对点桥接定理 -/

/-- 点对点桥接 1（第44条、第47–48条 ↔ 《禁毒法》第33、39、47、48条）：
社区康复三年上限与《禁毒法》第48条第1款一致；社区戒毒固定三年期间与妊娠、哺乳及不满十六周岁例外不因本条例未复述而排除。 -/
theorem national_treatment_duration_and_exceptions_bridge :
    CnLaw.Semantics.DrugControl.ordinaryMonths = 24 ∧
    CnLaw.Semantics.DrugControl.extension 12 .established .established .established .established = .established ∧
    CnLaw.Semantics.DrugControl.Treatment.communityTerm.expected (some (36, false)) = .established ∧
    CnLaw.Semantics.DrugControl.Treatment.communityTerm.expected (some (35, false)) = .negated ∧
    (CnLaw.Semantics.DrugControl.Treatment.protection.expected
      ⟨.negated, .established, some 11, none⟩).1 = .established ∧
    (CnLaw.Semantics.DrugControl.Treatment.protection.expected
      ⟨.negated, .established, some 12, none⟩).1 = .negated ∧
    CnLaw.Semantics.DrugControl.Treatment.redirect.expected .established
      ⟨.established, .negated, none, none⟩ .negated = .established ∧
    CnLaw.Semantics.DrugControl.Treatment.redirect.expected .established
      ⟨.negated, .negated, none, some 15⟩ .established = .established ∧
    CnLaw.Semantics.DrugControl.Treatment.redirect.expected .established
      ⟨.negated, .negated, none, some 16⟩ .established = .negated ∧
    art44CommunityRehab .established .established 36 = .established ∧
    art44CommunityRehab .established .established 37 = .negated := by
  decide

/-- 点对点桥接 2（第51、54条罚则 ↔ 《行政处罚法》第12条及地方备案审查契约）：
地方性法规补充设定罚款、责令停业整顿及吊销其他许可证可合法通过审查，但不得设定吊销营业执照；补充程序未履行则触发缺失程序缺陷。 -/
theorem penalty_setting_authority_bridge :
    let upperNone : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UpperPenaltyFrame :=
      { upperAlreadyPrescribes := false, allowedKinds := [], upperFineMinFen := 0,
        upperFineMaxFen := 0, ruleFineCapFen := none }
    let fineClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .fine, behaviorWithinUpper := true, localFineMinFen := 10_000_000,
        localFineMaxFen := 30_000_000, supplementalProcedureOk := true }
    let suspensionClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .businessOrPracticeRestriction, behaviorWithinUpper := true,
        localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true }
    let permitClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .revokeOtherPermit, behaviorWithinUpper := true,
        localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true }
    let forbiddenClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .revokeBusinessLicense, behaviorWithinUpper := true,
        localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true }
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone fineClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone suspensionClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone permitClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone forbiddenClause = [.prohibitedLocalPenaltyKind] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.localRegPenaltyKindAllowed
      .revokeBusinessLicense = false ∧
    (∃ d, art54VenueFine? (some true) (some false) = some d ∧
      d.minFineFen = fineClause.localFineMinFen ∧ d.maxFineFen = fineClause.localFineMaxFen) := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, ⟨_, rfl, rfl, rfl⟩⟩

/-- 点对点桥接 3（《海南自由贸易港禁毒条例》 ↔ 《立法法》第84条第3款）：
海南自由贸易港法规须以法律规定为依据并限于海南自由贸易港范围内实施；仅有全国人大或全国人大常委会授权决定而欠缺法律规定依据时不成立。 -/
theorem hainan_ftp_legislation_law_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    art60ValidityAt ⟨2026, 3, 1⟩ = .newRegimeFromEffective := by
  exact ⟨rfl, rfl, by decide⟩

end CnLaw.Semantics.Administrative.HainanFtp.AntiDrug
