import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax
import CnLaw.Semantics.Administrative.Customs.Clearance
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港口岸管理服务条例（试行）》口岸设立验收、“二线口岸”以外管理活动与收费公开

- **正式法名**：《海南自由贸易港口岸管理服务条例（试行）》（海南自由贸易港法规，待全国目录补充登记键 `hainan_ftp_port_service_2025`）
- **法源版本**：2025年7月30日海南省第七届人民代表大会常务委员会第十九次会议通过，2025年7月30日海南省人民代表大会常务委员会公告第83号公布，自2025年12月18日起施行（第29条同时废止《海南经济特区口岸管理条例》）
- **官方公布来源**：海南省人民代表大会常务委员会公告第83号公布文本
- **阅读导航**：第2条（口岸封闭二分）；第6—14条（设立或者扩大开放报国务院批准、省级预验收与国家口岸管理部门正式验收，以及新建、改（扩）建码头泊位对外开放、临时开放、临时启用和退出管理的审批路径差异）；第16条第2款（“二线口岸”以外区域的动植物检疫检测、出岛农产品质量安全检验检测、附加费征收与减免等管理活动）；第20条（口岸收费目录清单在口岸现场与海南国际贸易“单一窗口”公布并动态管理）；跨法桥接《海南自由贸易港法》第13、14条、《海关法》第6、28条与《立法法》第84条第3款。

## 共用计算口径与模型边界
- 第2条口岸类别采封闭二分；第16条第2款以“等管理活动”收尾，属开放列举，四项列名仅作辅助分类，不作封闭枚举映射。
- 第7条第1款与第12条第1款预验收主体差异以布尔字段显式区分：“省人民政府有关部门和单位”仅第7条列明；直属海事、边检机构“协同验收”仅第12条列明。
- 不可抗力除外、国家关于口岸准入退出管理的具体规定、查验基础设施建设标准及收费目录清单具体内容属外部核定事项。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.PortManagementService

open CnLaw CnLaw.LawSource CnLaw.Interpretation
open CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax

/-! ## 一、法源与基础规范状态 -/

@[legal_auxiliary "海南自由贸易港法规《海南自由贸易港口岸管理服务条例（试行）》（2025-12-18施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_port_service_2025" "海南自由贸易港口岸管理服务条例（试行）",
   "2025-12-18", .ordinary article, paragraph⟩

/-! ## 二、第2条：口岸类别封闭二分 -/

@[legal_model, legal_non_action] inductive PortCategory where
  | openPort | secondLinePort
  deriving DecidableEq, Repr

@[legal_model] def portCategories : List PortCategory :=
  [.openPort, .secondLinePort]

@[legal_model] def portCategoriesBinding : LegalModel (List PortCategory) :=
  ⟨{ source := ⟨hainanProvision 2 "2",
       "本条例所称的口岸，包括对外开放口岸、“二线口岸”。"⟩
     methods := [.literal]
     conclusion := "第2条第2款以“包括”将口岸封闭区分为对外开放口岸与“二线口岸”两类。"
     scopeNote := "两类口岸均以经国务院批准为前提（第2条第3、4款）；具体口岸名录与开放范围属外部核定事实。" },
   portCategories⟩

@[legal_model] def portCategoriesMapping :
    LegalModel.EnumerationMapping portCategoriesBinding :=
  { entries :=
      [("对外开放口岸", [.openPort]),
       ("二线口岸", [.secondLinePort])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-! ## 三、第6—14条：设立验收、临时开放启用与退出的审批路径 -/

@[legal_auxiliary "第6至14条口岸管理事项的阶段分类（非原文封闭清单），仅用于映射审批与验收路径"]
inductive PortMatter where
  | establishmentOrExpansion | facilityAcceptance | wharfBerthOpen
  | temporaryOpenOrBreakthrough | temporaryUse | portExitSuspend | wharfBerthExit
  deriving DecidableEq, Repr

@[legal_auxiliary "第6至14条法定审批与验收结果的机关层级输出分类（非原文封闭清单）"]
inductive PortApprovalOutcome where
  | stateCouncilApproval | nationalPortDeptFormalAcceptance
  | provincialGovernmentApproval | provincialPortDeptApproval
  | nationalDepartmentApproval | nationalRulesApply
  deriving DecidableEq, Repr

@[legal_model] def portApprovalOutcome : PortCategory → PortMatter → PortApprovalOutcome
  | _, .establishmentOrExpansion => .stateCouncilApproval
  | _, .facilityAcceptance => .nationalPortDeptFormalAcceptance
  | .openPort, .wharfBerthOpen => .provincialGovernmentApproval
  | .secondLinePort, .wharfBerthOpen => .nationalRulesApply
  | _, .temporaryOpenOrBreakthrough => .nationalDepartmentApproval
  | .openPort, .temporaryUse => .provincialPortDeptApproval
  | .secondLinePort, .temporaryUse => .nationalRulesApply
  | _, .portExitSuspend => .nationalRulesApply
  | _, .wharfBerthExit => .provincialGovernmentApproval

@[legal_model] def portApprovalOutcomeModel :
    LegalModel (PortCategory → PortMatter → PortApprovalOutcome) :=
  ⟨{ source := ⟨hainanProvision 6 "1",
       "对外开放口岸的设立或者扩大开放，由所在地市、县、自治县人民政府根据有关规定向省人民政府提出设立或者扩大开放的建议，省人民政府按照国家关于对外开放口岸准入退出管理的规定报国务院批准。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 7 "2", "已运行的水运对外开放口岸开放范围内新建、改（扩）建码头、泊位的对外开放，由对外开放口岸所在地市、县、自治县人民政府报省人民政府批准。新建、改（扩）建码头、泊位查验基础设施建成后，由市县承担口岸管理职责的部门征求属地口岸查验机构意见后报请省口岸管理部门验收，经省口岸管理部门会同直属口岸查验机构、省人民政府有关部门和单位验收合格的，报省人民政府批准后启用，并报国家口岸管理部门备案。"⟩, .relatedProvision, "第7条第2款水运对外开放口岸新建、改（扩）建码头、泊位对外开放报省人民政府批准后启用并报备案。"⟩,
        ⟨⟨hainanProvision 8 "1", "非对外开放口岸区域需要临时开放或者限制性对外开放口岸需要临时突破限制性条件，供货物、物品、交通运输工具和人员出入境的，由市县承担口岸管理职责的部门征求属地口岸查验机构意见后，向省口岸管理部门提出建议。省口岸管理部门经征求直属口岸查验机构、省人民政府有关部门和单位意见后，按照国家关于非口岸区域和限制性口岸临时开放管理的规定报国家有关部门批准。"⟩, .relatedProvision, "第8条非口岸区域临时开放或限制性口岸临时突破限制性条件，报国家有关部门批准。"⟩,
        ⟨⟨hainanProvision 9 "1", "已运行的水运对外开放口岸开放范围内尚未正式启用的水域、码头、泊位，需要临时启用供货物、物品、交通运输工具和人员出入境的，由市县承担口岸管理职责的部门征求属地口岸查验机构意见后向省口岸管理部门提出申请，省口岸管理部门经征求直属口岸查验机构、省人民政府有关部门和单位意见后批准。"⟩, .relatedProvision, "第9条对外开放口岸尚未正式启用的水域、码头、泊位临时启用，由省口岸管理部门批准。"⟩,
        ⟨⟨hainanProvision 10 "1", "对外开放口岸退出、暂时关闭和暂停部分功能按照国家有关规定执行。"⟩, .relatedProvision, "第10条第1款对外开放口岸退出、暂时关闭和暂停部分功能按照国家有关规定执行。"⟩,
        ⟨⟨hainanProvision 10 "2", "除不可抗力外，水运对外开放口岸开放范围内部分码头、泊位存在国家规定的退出情形之一的，由对外开放口岸所在地市、县、自治县人民政府征求属地口岸查验机构意见后，向省人民政府提出退出申请，省人民政府结合实际，参照国家关于已运行的水运对外开放口岸开放范围内新建、改（扩）建码头、泊位启用的规定程序，对相应码头、泊位实施退出管理。"⟩, .relatedProvision, "第10条第2款水运对外开放口岸部分码头、泊位退出由省人民政府实施退出管理。"⟩,
        ⟨⟨hainanProvision 11 "1", "“二线口岸”的设立，由所在地市、县、自治县人民政府根据有关规定向省人民政府提出设立建议，省人民政府参照国家关于对外开放口岸准入退出管理的规定报国务院批准。"⟩, .relatedProvision, "第11条“二线口岸”设立由省人民政府参照对外开放口岸准入退出管理规定报国务院批准。"⟩,
        ⟨⟨hainanProvision 12 "1", "“二线口岸”查验基础设施建成后，由市县承担口岸管理职责的部门征求属地口岸查验机构意见后报请省口岸管理部门预验收，省口岸管理部门会同直属海关进行预验收，直属海事、边检机构协同验收。预验收合格后，由省口岸管理部门报请国家口岸管理部门正式验收。"⟩, .relatedProvision, "第12条第1款“二线口岸”预验收合格后由省口岸管理部门报请国家口岸管理部门正式验收。"⟩,
        ⟨⟨hainanProvision 12 "2", "已运行的“二线口岸”内新建、改（扩）建码头、泊位、航站楼等，需要增设“二线口岸”功能的，由“二线口岸”所在地市、县、自治县人民政府向省人民政府提出增设“二线口岸”功能的申请，增设“二线口岸”功能的批准和查验基础设施的验收按照国家有关规定执行。"⟩, .relatedProvision, "第12条第2款已运行“二线口岸”增设功能及验收按照国家有关规定执行。"⟩,
        ⟨⟨hainanProvision 13 "1", "尚未设立“二线口岸”的港口、机场等和已运行的“二线口岸”内尚未启用的码头、泊位、航站楼等根据实际需要临时启用的，按照国家有关规定执行。"⟩, .relatedProvision, "第13条尚未设立或尚未启用的“二线口岸”设施临时启用按照国家有关规定执行。"⟩,
        ⟨⟨hainanProvision 14 "1", "“二线口岸”的退出管理参照本条例第十条的规定执行。"⟩, .relatedProvision, "第14条“二线口岸”退出管理参照第10条执行。"⟩]
     conclusion := "两类口岸设立或者扩大开放均须报国务院批准，查验基础设施预验收合格后均报请国家口岸管理部门正式验收；分岔在于已运行口岸新建、改（扩）建码头泊位对外开放与尚未启用水域、码头、泊位临时启用：对外开放口岸分别由省人民政府批准、省口岸管理部门批准，“二线口岸”均按照国家有关规定执行；临时开放或者临时突破限制性条件一律报国家有关部门批准。"
     scopeNote := "仅按条例明文区分最终审批与验收层级，不判断国家口岸准入退出管理规定中的具体条件与程序；“按照国家有关规定执行”保持转致口径，不可抗力除外未单独分支。"
     externalFacts := ["待核定具体口岸类别、所涉事项以及国家有关规定中的准入退出、验收和临时开放条件。"] },
   portApprovalOutcome⟩

@[legal_auxiliary "第7条与第12条查验基础设施预验收及正式验收组织架构的布尔结构（非原文封闭清单）"]
structure AcceptancePanel where
  localConsultation : Bool
  provincialPreliminary : Bool
  directInspectionJoint : Bool
  maritimeEntryExitExplicitAssist : Bool
  provincialDepartmentsJoint : Bool
  nationalFormalAcceptance : Bool
  deriving DecidableEq, Repr

@[legal_model] def facilityAcceptancePanel : PortCategory → AcceptancePanel
  | .openPort =>
      { localConsultation := true, provincialPreliminary := true, directInspectionJoint := true,
        maritimeEntryExitExplicitAssist := false, provincialDepartmentsJoint := true,
        nationalFormalAcceptance := true }
  | .secondLinePort =>
      { localConsultation := true, provincialPreliminary := true, directInspectionJoint := true,
        maritimeEntryExitExplicitAssist := true, provincialDepartmentsJoint := false,
        nationalFormalAcceptance := true }

@[legal_model] def facilityAcceptancePanelModel :
    LegalModel (PortCategory → AcceptancePanel) :=
  ⟨{ source := ⟨hainanProvision 7 "1",
       "对外开放口岸查验基础设施建成后，由市县承担口岸管理职责的部门征求属地口岸查验机构意见后报请省口岸管理部门预验收，经省口岸管理部门会同直属口岸查验机构、省人民政府有关部门和单位预验收合格的，由省口岸管理部门按照国家关于对外开放口岸验收管理的规定报请国家口岸管理部门正式验收。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 12 "1", "“二线口岸”查验基础设施建成后，由市县承担口岸管理职责的部门征求属地口岸查验机构意见后报请省口岸管理部门预验收，省口岸管理部门会同直属海关进行预验收，直属海事、边检机构协同验收。预验收合格后，由省口岸管理部门报请国家口岸管理部门正式验收。"⟩, .relatedProvision, "第12条第1款“二线口岸”预验收由直属海关会同、直属海事与边检协同，预验收合格后直接报请国家口岸管理部门正式验收，不另列省人民政府有关部门和单位。"⟩]
     conclusion := "两类口岸均须经属地口岸查验机构意见、省口岸管理部门预验收及国家口岸管理部门正式验收；对外开放口岸预验收会同直属口岸查验机构及省人民政府有关部门和单位，“二线口岸”预验收会同直属海关并由直属海事、边检机构协同验收。"
     scopeNote := "仅刻画条文列明的参与组织差异（localConsultation/provincialPreliminary/directInspectionJoint/maritimeEntryExitExplicitAssist/provincialDepartmentsJoint/nationalFormalAcceptance），不推定实际验收中的议事规则或表决方式。"
     externalFacts := ["具体验收申请材料、验收标准及参与单位实际派员情况。"] },
   facilityAcceptancePanel⟩

theorem secondLinePort_acceptancePanel_differs_from_openPort :
    (facilityAcceptancePanel .openPort).provincialDepartmentsJoint = true ∧
    (facilityAcceptancePanel .openPort).maritimeEntryExitExplicitAssist = false ∧
    (facilityAcceptancePanel .secondLinePort).directInspectionJoint = true ∧
    (facilityAcceptancePanel .secondLinePort).maritimeEntryExitExplicitAssist = true ∧
    (facilityAcceptancePanel .secondLinePort).provincialDepartmentsJoint = false := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem portApprovalOutcome_establishment_acceptance_uniform (c : PortCategory) :
    portApprovalOutcome c .establishmentOrExpansion = .stateCouncilApproval ∧
    portApprovalOutcome c .facilityAcceptance = .nationalPortDeptFormalAcceptance ∧
    portApprovalOutcome c .temporaryOpenOrBreakthrough = .nationalDepartmentApproval ∧
    portApprovalOutcome c .portExitSuspend = .nationalRulesApply := by
  cases c <;> exact ⟨rfl, rfl, rfl, rfl⟩

theorem portApprovalOutcome_wharfBerthOpen_and_temporaryUse_diverge :
    portApprovalOutcome .openPort .wharfBerthOpen = .provincialGovernmentApproval ∧
    portApprovalOutcome .secondLinePort .wharfBerthOpen = .nationalRulesApply ∧
    portApprovalOutcome .openPort .temporaryUse = .provincialPortDeptApproval ∧
    portApprovalOutcome .secondLinePort .temporaryUse = .nationalRulesApply ∧
    portApprovalOutcome .openPort .wharfBerthExit = .provincialGovernmentApproval := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 四、第16条第2款：“二线口岸”以外区域管理活动 -/

@[legal_auxiliary "第16条第2款所列四项“二线口岸”以外区域管理活动的辅助分类（该款以“等”收尾，属开放列举，不作封闭枚举）"]
inductive OffPortActivity where
  | animalPlantQuarantineTesting | islandProduceQualitySafetyTesting
  | passageSurchargeCollection | greenChannelSurchargeRelief
  deriving DecidableEq, Repr

@[legal_auxiliary "第16条第2款“二线口岸”以内与以外区域的二分辅助分类（非原文封闭枚举）"]
inductive ActivityZone where
  | insideSecondLinePort | outsideSecondLinePort
  deriving DecidableEq, Repr

@[legal_model] def offPortActivityMandate : ActivityZone → OffPortActivity → Bool
  | .outsideSecondLinePort, _ => true
  | .insideSecondLinePort, _ => false

@[legal_model] def offPortActivityMandateModel :
    LegalModel (ActivityZone → OffPortActivity → Bool) :=
  ⟨{ source := ⟨hainanProvision 16 "2",
       "省人民政府农业农村、林业、交通运输等部门应当在“二线口岸”以外区域开展动植物检疫检测、出岛农产品质量安全检验检测、通行附加费征收、绿色通道车辆通行附加费减免等管理活动。"⟩
     methods := [.literal]
     supporting :=
       [⟨⟨hainanProvision 16 "1", "省人民政府应当协同国家有关部门优化“二线口岸”通关模式，保障“二线口岸”通关便捷高效。"⟩, .relatedProvision, "第16条第1款优化“二线口岸”通关模式，第2款则将四类检验检测与附加费征管活动部署在“二线口岸”以外区域。"⟩]
     conclusion := "第16条第2款所列动植物检疫检测、出岛农产品质量安全检验检测、通行附加费征收、绿色通道车辆通行附加费减免四项管理活动在“二线口岸”以外区域实施，不落在“二线口岸”区域内。"
     scopeNote := "该款以“等管理活动”收尾，属开放列举；四项列名不构成封闭清单，其余活动有待配套规定与法学复核。"
     externalFacts := ["具体管理活动的实施区域与法定部门职责分工。"] },
   offPortActivityMandate⟩

theorem offPortActivity_outsideSecondLinePort_mandated (a : OffPortActivity) :
    offPortActivityMandate .outsideSecondLinePort a = true ∧
    offPortActivityMandate .insideSecondLinePort a = false := by
  cases a <;> exact ⟨rfl, rfl⟩

/-! ## 五、第20条：口岸收费目录清单公布渠道与动态管理 -/

@[legal_model, legal_non_action] inductive FeeListChannel where
  | portSite | singleWindow
  deriving DecidableEq, Repr

@[legal_model] def feeListChannels : List FeeListChannel :=
  [.portSite, .singleWindow]

@[legal_model] def feeListChannelsBinding : LegalModel (List FeeListChannel) :=
  ⟨{ source := ⟨hainanProvision 20 "1",
       "省人民政府市场监督管理、发展改革、交通运输、商务等有关部门应当加强口岸合规收费管理，在口岸现场和海南国际贸易“单一窗口”公布口岸收费目录清单并实行动态管理，提升口岸收费透明度，推动降低进出口环节合规成本，并依法查处各类违法违规收费行为，保障企业合法权益。"⟩
     methods := [.literal]
     conclusion := "第20条明定口岸收费目录清单应当在口岸现场与海南国际贸易“单一窗口”两个渠道公布。"
     scopeNote := "条文同时要求对清单实行动态管理并依法查处违法违规收费；具体清单内容与动态更新频次属外部核定事实。" },
   feeListChannels⟩

@[legal_model] def feeListChannelsMapping :
    LegalModel.EnumerationMapping feeListChannelsBinding :=
  { entries :=
      [("口岸现场", [.portSite]),
       ("单一窗口", [.singleWindow])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_auxiliary "第20条口岸收费目录清单公开与动态管理合规性判定输入结构（非原文封闭枚举）"]
structure FeeListDisclosureInput where
  atPortSite : Bool
  onSingleWindow : Bool
  dynamicallyManaged : Bool
  deriving DecidableEq, Repr

@[legal_model] def feeListDisclosureCompliant (x : FeeListDisclosureInput) : Bool :=
  x.atPortSite && x.onSingleWindow && x.dynamicallyManaged

@[legal_model] def feeListDisclosureCompliantModel :
    LegalModel (FeeListDisclosureInput → Bool) :=
  ⟨{ source := feeListChannelsBinding.reading.source
     methods := [.literal]
     conclusion := "第20条要求口岸收费目录清单在口岸现场与海南国际贸易“单一窗口”公布并实行动态管理，缺一不满足。"
     scopeNote := "仅刻画公开渠道与动态管理三项义务的合取结构，不判断收费项目本身是否合规或是否属于违规收费。" },
   feeListDisclosureCompliant⟩

theorem feeListDisclosureCompliant_iff (x : FeeListDisclosureInput) :
    feeListDisclosureCompliant x = true ↔
      x.atPortSite = true ∧ x.onSingleWindow = true ∧ x.dynamicallyManaged = true := by
  cases x with
  | mk a b c => cases a <;> cases b <;> cases c <;> decide

theorem feeList_disclosure_channels_are_port_and_singleWindow :
    FeeListChannel.portSite ∈ feeListChannels ∧
    FeeListChannel.singleWindow ∈ feeListChannels := by
  simp [feeListChannels]

/-! ## 六、法条级点对点上位法桥接定理 -/

@[legal_auxiliary "口岸类别与《海南自由贸易港法》第13、14条“一线放开、二线管住”功能定位对应关系的辅助分类"]
inductive PortBoundaryLink where
  | overseasToPortLine | portToMainlandLine
  deriving DecidableEq, Repr

@[legal_model] def portBoundaryLink : PortCategory → PortBoundaryLink
  | .openPort => .overseasToPortLine
  | .secondLinePort => .portToMainlandLine

@[legal_model] def portBoundaryLinkModel : LegalModel (PortCategory → PortBoundaryLink) :=
  ⟨{ source := portCategoriesBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 2 "4", "“二线口岸”，是指经国务院批准，供货物、物品、交通运输工具和人员在海南自由贸易港与中华人民共和国关境内的其他地区之间进出的港口、机场等。"⟩, .relatedProvision, "第2条第4款界定“二线口岸”服务于海南自由贸易港与关境内其他地区之间的进出，与第2条第3款对外开放口岸直接出入国（关）境形成对应。"⟩]
     conclusion := "对外开放口岸对应境外与海南自由贸易港之间的“一线”，“二线口岸”对应海南自由贸易港与关境内其他地区之间的“二线”。"
     scopeNote := "仅作口岸功能定位对应，不改变《海南自由贸易港法》第13、14条对货物、物品、运输工具的具体监管口径。" },
   portBoundaryLink⟩

/-- 点对点桥接定理 1（第2、6、11条 ↔ 《海南自由贸易港法》第13、14条）：
对外开放口岸对应“一线”自由进出与清单例外；“二线口岸”对应“二线”货物进口手续、物品监管、运输工具简化进口管理及内地入港国内流通；两类口岸设立或者扩大开放均须报国务院批准。 -/
theorem openPort_firstLine_secondLine_port_bridge (obj : SecondLineObject) :
    portBoundaryLink .openPort = .overseasToPortLine ∧
    portBoundaryLink .secondLinePort = .portToMainlandLine ∧
    firstLineAccess .goods .notListed = .freeEntryExitUnderSupervision ∧
    firstLineAccess .articles .restrictedOrProhibited = .restrictedByList ∧
    secondLineRegime .goods .portToMainland = .importProceduresInPrinciple ∧
    secondLineRegime obj .mainlandToPort = .domesticCirculation ∧
    portApprovalOutcome .openPort .establishmentOrExpansion = .stateCouncilApproval ∧
    portApprovalOutcome .secondLinePort .establishmentOrExpansion = .stateCouncilApproval := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, ?_, rfl, rfl⟩
  cases obj <;> rfl

/-- 点对点桥接定理 2（第4、7、12条 ↔ 《海关法》第28条查验措施与第6条批准扣留）：
“二线口岸”查验基础设施预验收由省口岸管理部门会同直属海关进行、直属海事、边检机构协同，并报请国家口岸管理部门正式验收；口岸查验机构依法行使的开验、复验、提取货样等措施，构成口岸检查、检验、检疫与监督管理的法定权限基础。 -/
theorem secondLinePort_acceptancePanel_and_customs_powers_bridge :
    (facilityAcceptancePanel .secondLinePort).provincialPreliminary = true ∧
    (facilityAcceptancePanel .secondLinePort).directInspectionJoint = true ∧
    (facilityAcceptancePanel .secondLinePort).maritimeEntryExitExplicitAssist = true ∧
    (facilityAcceptancePanel .secondLinePort).nationalFormalAcceptance = true ∧
    CnLaw.Semantics.Customs.Clearance.measures.expected = [.openGoods, .recheck, .sample] ∧
    CnLaw.Semantics.Customs.Clearance.inspection.expected .established .established
        (fun _ => .established) .openGoods = (.established, .established) ∧
    CnLaw.Semantics.Customs.Clearance.approval.expected (fun _ => .established) .established = .established := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, by decide, by decide⟩

/-- 点对点桥接定理 3（第1、29条 ↔ 《立法法》第84条第3款）：
本条例作为海南自由贸易港法规，须以法律规定为依据且在海南自由贸易港范围内实施，方满足《立法法》第84条第3款特殊授权要件；仅有全国人大或全国人大常委会授权决定而欠缺法律规定依据时不成立；第29条同时废止《海南经济特区口岸管理条例》。 -/
theorem hainan_ftp_port_service_legislation_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    portApprovalOutcome .secondLinePort .temporaryUse = .nationalRulesApply := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.Administrative.HainanFtp.PortManagementService
