import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港极简审批条例》审批分类简化、承诺即入与信用约束（第12、16、18–20、28、30、36条）

- **正式法名**：《海南自由贸易港极简审批条例》（待补充全国目录登记键 `hainan_ftp_minimal_approval_2025`）
- **法源版本**：海南省第七届人民代表大会常务委员会第十三次会议于2024年9月27日通过，海南省人民代表大会常务委员会公告第48号公布，自2025年1月1日起施行（第38条同时废止《中国（海南）自由贸易试验区重点园区极简审批条例》）。
- **核心规则**：第16条承诺即入制（取消许可审批、书面承诺＋备案）；第12条告知承诺书七个工作日内公开；第18–20条重点园区工程建设项目按“不再审批／改为备案管理／区域审核审批替代”分类简化；第28条许可或备案后二个月内联合核查，经两次核查仍未通过依法撤销许可或取消备案；第30条经营异常名录、严重失信主体名单排除适用；第36条虚假材料或逾期未补正且拒不改正的，撤销许可或取消备案、记入诚信档案，并在二年内禁止适用告知承诺制和容缺办理。
- **计算口径**：第12条“七个工作日”按工作日数计，不折算自然日；第28条“二个月”按月数计（含第2个月）；第36条“二年”严格以 `24` 个月计，不使用 `730` 日近似。
- **模型边界**：区域范围、规划符合性、名录状态、联合核查结果与拒不改正等事实由外部核定；不满足前置条件或事实未决时相应返回 `none`。模型仅刻画条文结构与期限边界，不替代配套目录及个案行政程序。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.MinimalApproval

open CnLaw CnLaw.LawSource CnLaw.Interpretation
/-! ## 一、法源定位与市场准入承诺即入（第16条） -/

@[legal_auxiliary "《海南自由贸易港极简审批条例》（2025-01-01施行）标准待登记法源定位辅助，仅返回Provision"]
private def minimalApprovalProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_minimal_approval_2025" "海南自由贸易港极简审批条例",
   "2025-01-01", .ordinary article, paragraph⟩

@[legal_model] def commitmentEntryOperable
    (inCommitmentEntryField writtenCommitment filingMaterialsSubmitted : Bool) : Bool :=
  inCommitmentEntryField && writtenCommitment && filingMaterialsSubmitted

@[legal_model] def commitmentEntryOperableModel :
    LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨minimalApprovalProvision 16 "1",
       "实施市场准入承诺即入制的领域，依法取消许可和审批，经营主体书面承诺符合相关要求并提交相关材料进行备案，即可开展投资经营活动。实施市场准入承诺即入制的相关管理服务活动，按照本省有关规定执行。"⟩
     methods := [.literal]
     conclusion := "在市场准入承诺即入制领域，取消许可和审批；经营主体须同时作出书面承诺并提交备案材料，方可开展投资经营活动。"
     scopeNote := "适用领域限于依法实施市场准入承诺即入制的领域，具体行业事项及配套管理服务依本省有关规定确定。"
     externalFacts := ["拟从事事项是否属于市场准入承诺即入制实施领域；书面承诺与备案材料是否齐备。"] },
   commitmentEntryOperable⟩

/-- 第16条承诺即入的门槛定理：承诺或备案材料任一欠缺均不能进入承诺即入轨道。 -/
theorem commitmentEntry_requires_all_three :
    commitmentEntryOperableModel.expected true true true = true ∧
    commitmentEntryOperableModel.expected true true false = false ∧
    commitmentEntryOperableModel.expected true false true = false ∧
    commitmentEntryOperableModel.expected false true true = false := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-! ## 二、告知承诺书七个工作日公开（第12条） -/

@[legal_model] def commitmentDisclosureTimely : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨minimalApprovalProvision 12 "3",
       "经营主体应当将告知承诺书和应当当场提交的材料同时提交行政审批服务部门或者重点园区管理机构，对基于承诺可以减省的材料不再提供。行政审批服务部门或者重点园区管理机构应当自经营主体提交告知承诺书之日起七个工作日内依法公开告知承诺书。"⟩
     methods := [.literal]
     conclusion := "自经营主体提交告知承诺书之日起七个工作日内依法公开；以法定工作日计数，第7个工作日为时限末端。"
     scopeNote := "仅比较工作日数；提交当日是否计入以及法定节假日顺延依期间计算规则核定，不折算为自然日。"
     externalFacts := ["提交告知承诺书之日；期间内法定工作日日历。"] },
   fun workingDaysElapsed => workingDaysElapsed ≤ 7⟩

/-- 第12条七个工作日公开边界：第7个工作日在期限内，第8个工作日逾期。 -/
theorem commitment_disclosure_seven_working_day_boundary :
    commitmentDisclosureTimely.expected 7 = true ∧
    commitmentDisclosureTimely.expected 8 = false := by
  decide

/-! ## 三、第18–20条工程建设项目三类简化轨道 -/

@[legal_model, legal_non_action] inductive ProjectSimplificationTrack where
  | exemptFromApproval
  | filingManagement
  | regionalReviewSubstitution
  deriving DecidableEq, Repr

@[legal_model] def projectSimplificationTracks :
    LegalModel (List ProjectSimplificationTrack) :=
  ⟨{ source := ⟨minimalApprovalProvision 19 "1",
       "重点园区和其他条件成熟区域内的工程建设项目，符合省和市、县、自治县国土空间总体规划以及本园区（区域）国土空间详细规划等规划的，下列事项不再审批，改为备案管理："⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨minimalApprovalProvision 18 "1",
          "重点园区和其他条件成熟区域内的工程建设项目，符合省和市、县、自治县国土空间总体规划以及本园区（区域）国土空间详细规划等规划的，下列事项不再审批："⟩,
         .relatedProvision, "第18条列举用地预审与选址意见书、建设用地规划许可两类不再审批事项。"⟩,
        ⟨⟨minimalApprovalProvision 20 "1",
          "重点园区和其他条件成熟区域内的工程建设项目，符合省和市、县、自治县国土空间总体规划以及本园区（区域）国土空间详细规划等规划的，下列事项以区域审核审批替代单个项目审核审批："⟩,
         .relatedProvision, "第20条列举使用林地、压覆重要矿床、节能评估、水土保持及其他经省政府批准事项的区域审核替代。"⟩]
     conclusion := "重点园区及条件成熟区域内符合条件的工程建设项目形成“不再审批—改为备案管理—区域审核审批替代单个项目审核审批”三类简化轨道。"
     scopeNote := "第20条第2款对固定资产投资项目节能评估审查、水土保持评估审查另要求按规定办理单个项目备案，分类函数以附随字段标注。"
     externalFacts := ["项目是否位于重点园区或条件成熟区域；是否符合国土空间总体规划及详细规划等规划。"] },
   [.exemptFromApproval, .filingManagement, .regionalReviewSubstitution]⟩

@[legal_model] def projectSimplificationTracksMapping :
    LegalModel.EnumerationMapping projectSimplificationTracks :=
  { entries :=
      [("不再审批", [.exemptFromApproval]),
       ("改为备案管理", [.filingManagement]),
       ("区域审核审批", [.regionalReviewSubstitution])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_auxiliary "第18至20条工程建设项目分类结果及附随单项备案要求的结构载体"]
structure ProjectDisposition where
  track : ProjectSimplificationTrack
  requiresIndividualFiling : Bool
  deriving DecidableEq, Repr

@[legal_auxiliary "第18至20条工程建设项目具体事项分类输入，共14项法定列举事项"]
inductive ProjectMatter where
  | landPreReviewSiteSelection
  | constructionLandPlanningPermit
  | riverConstructionPlanReview
  | tenderMattersApproval
  | culturalRelicsDesignPlan
  | civilAirDefenseBasement
  | lightningProtectionDesign
  | urbanRoadExcavation
  | sewageDrainage
  | forestLandUse
  | importantMineralDeposit
  | fixedAssetEnergyAssessment
  | soilConservation
  | otherProvincialApprovedRegionalReview
  deriving DecidableEq, Repr

@[legal_model] def classifyProjectMatter? (inKeyParkOrMatureArea conformsToPlans : Bool)
    (matter : ProjectMatter) : Option ProjectDisposition :=
  if !(inKeyParkOrMatureArea && conformsToPlans) then none
  else
    match matter with
    | .landPreReviewSiteSelection | .constructionLandPlanningPermit =>
        some ⟨.exemptFromApproval, false⟩
    | .riverConstructionPlanReview | .tenderMattersApproval
    | .culturalRelicsDesignPlan | .civilAirDefenseBasement
    | .lightningProtectionDesign | .urbanRoadExcavation | .sewageDrainage =>
        some ⟨.filingManagement, false⟩
    | .forestLandUse | .importantMineralDeposit
    | .otherProvincialApprovedRegionalReview =>
        some ⟨.regionalReviewSubstitution, false⟩
    | .fixedAssetEnergyAssessment | .soilConservation =>
        some ⟨.regionalReviewSubstitution, true⟩

@[legal_model] def classifyProjectMatterModel :
    LegalModel (Bool → Bool → ProjectMatter → Option ProjectDisposition) :=
  ⟨{ source := projectSimplificationTracks.reading.source
     methods := [.literal, .systematic]
     supporting := projectSimplificationTracks.reading.supporting
     conclusion := "符合区域与规划条件时：用地预审与选址意见书、建设用地规划许可不再审批；河道管理范围内工程方案审查等七项改为备案管理；使用林地审核等五项以区域审核审批替代，其中节能评估审查与水土保持评估审查仍须办理单个项目备案。"
     scopeNote := "区域范围、规划符合性和事项归类均由主管机关依法核定；不满足区域或规划前置条件时返回 none，不推定适用简化轨道。"
     externalFacts := ["是否位于重点园区或条件成熟区域；项目是否符合国土空间总体规划及详细规划；项目事项是否属于第18–20条列明范围。"] },
   classifyProjectMatter?⟩

/-- 区域或规划前置条件缺失时，工程建设项目不得适用本章简化分类。 -/
theorem projectSimplification_outside_scope_none (m : ProjectMatter) :
    classifyProjectMatter? false true m = none ∧
    classifyProjectMatter? true false m = none := by
  exact ⟨rfl, rfl⟩

/-- 第18–20条代表性事项的轨道映射与第20条第2款单项备案附随要求。 -/
theorem art18_art19_art20_tracks :
    classifyProjectMatter? true true .landPreReviewSiteSelection =
      some ⟨.exemptFromApproval, false⟩ ∧
    classifyProjectMatter? true true .riverConstructionPlanReview =
      some ⟨.filingManagement, false⟩ ∧
    classifyProjectMatter? true true .forestLandUse =
      some ⟨.regionalReviewSubstitution, false⟩ ∧
    classifyProjectMatter? true true .fixedAssetEnergyAssessment =
      some ⟨.regionalReviewSubstitution, true⟩ ∧
    classifyProjectMatter? true true .soilConservation =
      some ⟨.regionalReviewSubstitution, true⟩ := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 四、第28条二个月联合核查与两次未通过处置 -/

@[legal_auxiliary "第28条两次核查处分状态输出分类，非有限法条枚举"] inductive JointVerificationDisposition where
  | passed
  | orderRectification
  | revokeLicenseOrCancelFiling
  deriving DecidableEq, Repr

@[legal_model] def jointVerificationTimely : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨minimalApprovalProvision 28 "1",
       "县级以上人民政府有关行业主管部门或者重点园区管理机构应当组织其他相关部门结合经营主体信用等级和风险状况，在作出行政许可决定或者备案登记后二个月内对经营主体的承诺内容及法定事项中需要进行现场核查的内容进行联合核查。"⟩
     methods := [.literal]
     conclusion := "联合核查应在作出行政许可决定或者备案登记后二个月内组织；以月数计，经过2个月仍在法定期间内。"
     scopeNote := "法条未细化按月折算规则、起算日或逾期核查对许可/备案效力的影响；本模型仅判断二个月期间边界。"
     externalFacts := ["作出行政许可决定或备案登记之日；实际组织联合核查之日。"] },
   fun monthsAfterDecision => monthsAfterDecision ≤ 2⟩

@[legal_model] def jointVerificationDisposition? (passed : Bool) (failedRounds : Nat) :
    Option JointVerificationDisposition :=
  if passed then some .passed
  else if failedRounds = 0 then none
  else if failedRounds = 1 then some .orderRectification
  else some .revokeLicenseOrCancelFiling

@[legal_model] def jointVerificationDispositionModel :
    LegalModel (Bool → Nat → Option JointVerificationDisposition) :=
  ⟨{ source := ⟨minimalApprovalProvision 28 "3",
       "联合核查未通过的，县级以上人民政府有关行业主管部门或者重点园区管理机构应当在规定时限内提出整改要求，并一次性书面告知经营主体。经营主体可重新申请核查，由未通过事项的相关部门在规定期限内组织核查。经营主体经两次核查仍未通过的，行政审批服务部门或者重点园区管理机构应当依法撤销相关行政许可或者取消备案。"⟩
     methods := [.literal]
     conclusion := "核查通过即出具核查意见；首次未通过应责令整改并一次性书面告知，经营主体可申请重新核查；累计两次核查仍未通过的，依法撤销行政许可或取消备案。"
     scopeNote := "“经两次核查仍未通过”按累计两次未通过建模，包括首次核查与重新核查；若解释为两次重新核查，则撤销或取消的触发轮次相应后移，属解释待核事项。"
     assumptions := ["未通过轮次按累计未通过次数计；未开始核查或事实未决时返回 none。"]
     externalFacts := ["联合核查是否通过；累计未通过核查次数及是否已完成整改。"] },
   jointVerificationDisposition?⟩

/-- 第28条二个月联合核查期限边界。 -/
theorem joint_verification_two_month_boundary :
    jointVerificationTimely.expected 2 = true ∧
    jointVerificationTimely.expected 3 = false := by
  decide

/-- 第28条两次未通过撤销/取消规则及核查通过后的阻断效果。 -/
theorem joint_verification_second_failure_triggers_revocation :
    jointVerificationDisposition? false 1 = some .orderRectification ∧
    jointVerificationDisposition? false 2 = some .revokeLicenseOrCancelFiling ∧
    jointVerificationDisposition? true 2 = some .passed ∧
    jointVerificationDisposition? false 0 = none := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-! ## 五、第30条经营异常名录与严重失信主体排除（fail-closed） -/

@[legal_model] def simplifiedApprovalEligible?
    (inAbnormalList inSeriousDishonestList : Option Bool) : Option Bool :=
  match inAbnormalList with
  | some true => some false
  | none =>
      match inSeriousDishonestList with
      | some true => some false
      | _ => none
  | some false =>
      match inSeriousDishonestList with
      | some true => some false
      | some false => some true
      | none => none

@[legal_model] def simplifiedApprovalEligibleModel :
    LegalModel (Option Bool → Option Bool → Option Bool) :=
  ⟨{ source := ⟨minimalApprovalProvision 30 "2",
       "依法依规列入经营异常名录或者严重失信主体名单的经营主体，不适用极简审批。"⟩
     methods := [.literal]
     supporting :=
       [⟨⟨minimalApprovalProvision 30 "1",
          "省人民政府社会信用管理部门应当加强经营主体公共信用信息的归集、共享等工作。行政审批服务部门或者重点园区管理机构应当会同县级以上人民政府有关行业主管部门，把极简审批过程中产生的信用承诺信息和信用承诺履约情况等全面纳入信用记录，并依法归集至同级信用信息共享平台。"⟩,
         .relatedProvision, "第30条第1款建立极简审批信用信息归集与共享基础。"⟩]
     conclusion := "列为经营异常名录或严重失信主体名单之一即排除适用极简审批；仅当两项均明确未列入时返回 true；任一事实未核定时返回 none。"
     scopeNote := "以“依法依规列入”且名录状态有效为前提，不审查信用名录列入、移出及异议程序的实质合法性。"
     externalFacts := ["经营主体是否被依法列入经营异常名录；是否被依法列入严重失信主体名单。"] },
   simplifiedApprovalEligible?⟩

/-- 第30条排除规则：任一负面名录命中即不得适用，事实不明时保持 fail-closed。 -/
theorem art30_listed_entities_excluded :
    simplifiedApprovalEligible? (some true) none = some false ∧
    simplifiedApprovalEligible? none (some true) = some false ∧
    simplifiedApprovalEligible? (some false) (some true) = some false ∧
    simplifiedApprovalEligible? (some false) (some false) = some true ∧
    simplifiedApprovalEligible? none (some false) = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 六、第36条虚假材料或逾期未补正拒不改正的处置与24个月禁限 -/

@[legal_auxiliary "第36条第1项、第2项两类违法情形的内部输入分类"]
inductive Art36Ground where
  | falseMaterials
  | overdueOrNonConformingMaterials
  deriving DecidableEq, Repr

@[legal_auxiliary "第36条拒不改正后的撤销/取消、信用档案记录及告知承诺制与容缺办理禁限结果"]
structure Art36Sanction where
  revokeLicenseOrCancelFiling : Bool
  recordInCreditArchive : Bool
  banCommitmentOption : Bool
  banToleranceHandling : Bool
  banMonths : Nat
  deriving DecidableEq, Repr

@[legal_model] def art36Sanction? (ground : Art36Ground) (refusesToRectify : Option Bool) :
    Option Art36Sanction :=
  match ground, refusesToRectify with
  | _, some true =>
      some { revokeLicenseOrCancelFiling := true
             recordInCreditArchive := true
             banCommitmentOption := true
             banToleranceHandling := true
             banMonths := 24 }
  | _, _ => none

@[legal_model] def art36SanctionModel :
    LegalModel (Art36Ground → Option Bool → Option Art36Sanction) :=
  ⟨{ source := ⟨minimalApprovalProvision 36 "1",
       "经营主体有下列情形之一的，县级以上人民政府有关行业主管部门或者重点园区管理机构责令限期改正；拒不改正的，行政审批服务部门或者重点园区管理机构依法撤销行政许可或者取消备案，将其违法违规信息记入企业和个人诚信档案，并禁止其在二年内选择适用告知承诺制和容缺办理等规定；情节严重、造成严重后果的，依法列入严重违法失信名单，实施失信惩戒：（一）提交虚假材料办理审批或者备案的；（二）经营主体办理审批或者备案后，在承诺的期限内未提交材料或者提交的材料不符合要求的。"⟩
     methods := [.literal]
     conclusion := "存在提交虚假材料，或逾期未提交/提交材料不符合要求情形，经责令限期改正而拒不改正的，撤销行政许可或取消备案、记入诚信档案，并在二年（24个月）内禁止选择适用告知承诺制和容缺办理。"
     scopeNote := "第36条以“责令限期改正；拒不改正”为处置前置；“二年”按24个月整数建模，不以730日近似。情节严重列入严重违法失信名单另依第36条后段及信用惩戒规定处理。"
     assumptions := ["拒不改正事实未核定或已改正时返回 none；禁限期限采用月数口径。"]
     externalFacts := ["是否存在提交虚假材料或承诺期限内未提交、材料不符合要求情形；是否经责令限期改正而拒不改正。"] },
   art36Sanction?⟩

/-- 第36条处置全称定理：两类违法情形下，只有明确拒不改正才触发撤销/取消及24个月禁限，
且禁限月数严格为24而非730日近似。 -/
theorem art36_refusal_triggers_24_month_ban (ground : Art36Ground) :
    (∀ s, art36Sanction? ground (some true) = some s →
      s.revokeLicenseOrCancelFiling = true ∧
      s.recordInCreditArchive = true ∧
      s.banCommitmentOption = true ∧
      s.banToleranceHandling = true ∧
      s.banMonths = 24 ∧ s.banMonths ≠ 730) ∧
    art36Sanction? ground none = none ∧
    art36Sanction? ground (some false) = none := by
  cases ground <;>
    exact ⟨by
      intro s hs
      cases hs
      exact ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩, rfl, rfl⟩

/-! ## 七、法条级点对点上位法桥接（《立法法》第84条第3款、《行政许可法》第15条） -/

@[legal_auxiliary "第16条取消许可和审批后，按《行政许可法》第15条审查“不创设新许可”的输入载体"]
private def simplifiedLicensingClause :
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalLicensingClause :=
  { createsNewLicense := false
    upperLawOrAdminExists := true
    upperLocalRegExists := true
    temporaryMonthsElapsed := 0
    nationalUnifiedQualification := false
    enterpriseEstablishmentOrPreApproval := false
    restrictsNonLocalOperators := false
    restrictsNonLocalGoods := false }

@[legal_auxiliary "对照情形：省级地方性法规在上位法律或行政法规已存在时另设新许可"]
private def parallelLicenseCreationClause :
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalLicensingClause :=
  { simplifiedLicensingClause with createsNewLicense := true }

@[legal_model] def minimalApprovalLicensingClause :
    LegalModel CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalLicensingClause :=
  ⟨{ source := ⟨minimalApprovalProvision 16 "1",
       "实施市场准入承诺即入制的领域，依法取消许可和审批，经营主体书面承诺符合相关要求并提交相关材料进行备案，即可开展投资经营活动。"⟩
     methods := [.literal, .systematic]
     conclusion := "第16条以书面承诺加备案替代许可与审批，属于取消而非新设地方行政许可，与《行政许可法》第15条禁止越权设定许可的审查方向一致。"
     scopeNote := "备案审查契约未单列海南自由贸易港法规载体，本桥接以省级地方性法规为载体检视“不创设新许可”与“越权创设新许可”的对照效果。"
     externalFacts := ["该事项领域是否已实施市场准入承诺即入制；上位法律、行政法规对原许可事项是否另有规定。"] },
   simplifiedLicensingClause⟩

/-- 点对点桥接定理（第16条 ↔ 《立法法》第84条第3款 ↔ 《行政许可法》第15条）：
1. 海南自由贸易港法规以法律规定为授权依据且仅在自贸港范围内实施时，满足第84条第3款特殊授权要件；
2. 第16条取消许可、改为书面承诺备案的条款不创设新行政许可，通过《行政许可法》第15条许可设定审查（零越权缺陷）；
3. 与之对照，省级地方性法规在上位法律或行政法规已有规定时另设新许可，触发 `exceedsLocalCompetence`；
4. 承诺即入在法律上须同时满足领域、书面承诺与备案材料三项要件。 -/
theorem art16_art84_licensing_authority_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkLicensingClause
      .provincialLocalRegulation minimalApprovalLicensingClause.expected = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkLicensingClause
      .provincialLocalRegulation parallelLicenseCreationClause = [.exceedsLocalCompetence] ∧
    commitmentEntryOperable true true true = true := by
  decide

end CnLaw.Semantics.Administrative.HainanFtp.MinimalApproval