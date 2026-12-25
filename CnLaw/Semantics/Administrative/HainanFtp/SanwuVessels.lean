import CnLaw.Kernel.Fault
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Interpretation
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港“三无”船舶综合治理规定》

依据海南省人民代表大会常务委员会公告第 25 号公布的《海南自由贸易港“三无”船舶综合治理规定》
（2023 年 11 月 24 日海南省第七届人民代表大会常务委员会第七次会议通过并公布，
自 2023 年 12 月 1 日起施行）建模。金额一律换算为人民币整数分（`Nat`）。

本模块覆盖：
- 第 2 条“三无”船舶定义与船舶证书范围；
- 第 6 条七项法定认定情形及其枚举映射；
- 第 7 条五项禁止行为与海上紧急救援情形对维修、供油供水供冰供电的法定豁免；
- 第 9、10、11 条三元罚款阶梯及“可以处”与“并处”分化，第 11 条“十万元以下”是否含零元的
  解释分歧边界；
- 第 12 条村（居）民家庭自用船舶过渡期备案接口；
- 第 14 条三类不适用本规定的船舶、载具；
- 与 `LocalUltraViresContract.checkPenaltyClause`、`DecisionRules.creation` 及
  `LocalLegislation.art84SpecialAuthorizedRegValid` 的点对点上位法桥接。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.SanwuVessels

open CnLaw
open CnLaw.LawSource
open CnLaw.Organization
open CnLaw.Interpretation
open CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
open CnLaw.Semantics.AdministrativePenalty
open CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-- 待登记法源标识：海南省人民代表大会常务委员会公告第 25 号公布的
《海南自由贸易港“三无”船舶综合治理规定》。 -/
@[legal_auxiliary "地方性法规《海南自由贸易港“三无”船舶综合治理规定》（2023-12-01施行）待登记法源标识"]
private def sanwuVesselsLaw : LawIdentity :=
  .pending "hainan_ftp_sanwu_vessels_2023" "海南自由贸易港“三无”船舶综合治理规定"

/-- 统一版本键：2023-12-01（施行日）。 -/
@[legal_auxiliary "《海南自由贸易港“三无”船舶综合治理规定》施行日版本键常量"]
private def sanwuVesselsEdition : String := "2023-12-01"

/-- 构造本规定某条某款的原文法源。 -/
@[legal_auxiliary "构造本规定某条某款待登记法源定位的内部辅助函数"]
private def sanwuProvision (article : ArticleId) (paragraph : String) : Provision :=
  ⟨sanwuVesselsLaw, sanwuVesselsEdition, article, paragraph⟩

/-! ## 一、第 2 条：“三无”船舶定义与船舶证书范围 -/

/-- 第 2 条“三无”船舶构成的核查输入。 -/
@[legal_model] structure VesselAttributes where
  /-- 是否在水上航行、停泊、作业。 -/
  onWaterNavigationBerthOperation : Bool
  /-- 是否属于各类机动、非机动船舶以及其他按照船舶管理的水上移动或漂浮设施、装置。 -/
  vesselOrManagedFloatingFacility : Bool
  /-- 是否依法取得船名船号。 -/
  hasVesselNameAndNumber : Bool
  /-- 是否依法取得船舶证书。 -/
  hasVesselCertificate : Bool
  /-- 是否依法取得船籍港。 -/
  hasVesselRegistryPort : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 第 2 条“三无”船舶定义：在水上航行、停泊、作业的各类机动、非机动船舶以及其他按照
船舶管理的水上移动或漂浮设施、装置，具有无船名船号、无船舶证书、无船籍港情形的，
属于本规定所称“三无”船舶。 -/
@[legal_model] def art2SanwuVesselDefinition :
    LegalModel (VesselAttributes → FactStatus) :=
  ⟨{ source := ⟨sanwuProvision 2 "1",
       "本规定所称“三无”船舶，是指具有无船名船号、无船舶证书、无船籍港等情形，在水上航行、停泊、作业的各类机动、非机动船舶以及其他按照船舶管理的水上移动或漂浮设施、装置。"⟩
     supporting := [
       ⟨⟨sanwuProvision 2 "2",
         "前款所称的船舶证书，是指船舶检验证书和船舶登记证书以及从事相关活动的船舶依法应当持有的其他证书证件。"⟩,
         .relatedProvision,
         "第 2 款规定船舶证书包括船舶检验证书、船舶登记证书以及从事相关活动依法应当持有的其他证书证件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "在水上航行、停泊、作业的船舶或按船舶管理的水上移动、漂浮设施装置，同时缺乏船名船号、船舶证书、船籍港的，构成第 2 条“三无”船舶。"
     scopeNote := "第 2 条“等情形”的开放外延由第 6 条七项认定情形具体化；本模型以三项缺失刻画核心要件，证书范围依第 2 款。"
     assumptions := ["“船舶证书”包括船舶检验证书、船舶登记证书及从事相关活动依法应持有的其他证书证件。"]
     externalFacts := ["是否在水上航行、停泊、作业及设施装置属性，船名船号、船舶证书与船籍港取得状态。"] },
   fun f =>
     if f.onWaterNavigationBerthOperation && f.vesselOrManagedFloatingFacility &&
        !f.hasVesselNameAndNumber && !f.hasVesselCertificate && !f.hasVesselRegistryPort then
       .established
     else .negated⟩

/-- 第 2 条核心三缺失要件成立的充要条件。 -/
theorem art2_sanwu_definition_iff (f : VesselAttributes) :
    art2SanwuVesselDefinition.expected f = .established ↔
      f.onWaterNavigationBerthOperation = true ∧ f.vesselOrManagedFloatingFacility = true ∧
        f.hasVesselNameAndNumber = false ∧ f.hasVesselCertificate = false ∧
        f.hasVesselRegistryPort = false := by
  rcases f with ⟨a, b, c, d, e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide

/-! ## 二、第 6 条：七项“三无”船舶认定情形 -/

/-- 第 6 条第 1 款七项法定认定情形。 -/
@[legal_model, legal_non_action] inductive SanwuBasis where
  /-- （一）船舶未依法取得船名船号、船舶证书和船籍港的。 -/
  | noNameCertificateOrRegistryPort
  /-- （二）所有船舶证书均已被注销、撤销、撤回、吊销或者有效期届满未依法延续的。 -/
  | allCertificatesInvalidated
  /-- （三）船舶所有权登记已注销，且注销原因为船舶灭失、失踪、沉没、拆解、销毁或者自行终止生产的。 -/
  | ownershipDeregisteredForLoss
  /-- （四）船舶系未经审批或者未经建造检验擅自非法建造的。 -/
  | builtWithoutApprovalOrInspection
  /-- （五）伪造、变造、套用其他船舶的船名船号、船舶证书、船籍港的。 -/
  | forgedAlteredOrAppropriated
  /-- （六）船舶主尺度、船体结构、重要机电设备等与船舶证书记载严重不符的。 -/
  | majorParticularsInconsistent
  /-- （七）其他依法可以认定为“三无”船舶的情形。 -/
  | otherLawfulIdentification
  deriving DecidableEq, Repr, Inhabited

/-- 第 6 条七项认定情形的法定枚举清单。 -/
@[legal_model] def art6SanwuBases : LegalModel (List SanwuBasis) :=
  ⟨{ source := ⟨sanwuProvision 6 "1",
       "具有以下情形之一的，认定为“三无”船舶：　　（一）船舶未依法取得船名船号、船舶证书和船籍港的；　　（二）所有船舶证书均已被注销、撤销、撤回、吊销或者有效期届满未依法延续的；　　（三）船舶所有权登记已注销，且注销原因为船舶灭失、失踪、沉没、拆解、销毁或者自行终止生产的；　　（四）船舶系未经审批或者未经建造检验擅自非法建造的；　　（五）伪造、变造、套用其他船舶的船名船号、船舶证书、船籍港的；　　（六）船舶主尺度、船体结构、重要机电设备等与船舶证书记载严重不符的；　　（七）其他依法可以认定为“三无”船舶的情形。"⟩
     methods := [.literal]
     conclusion := "第 6 条以七项法定情形列举“三无”船舶认定依据，任一情形成立即应认定为“三无”船舶。"
     scopeNote := "第 7 项为开放兜底情形；联合认定标准与程序按国家和本省相关规定执行，属外部程序事实。" },
   [.noNameCertificateOrRegistryPort, .allCertificatesInvalidated,
    .ownershipDeregisteredForLoss, .builtWithoutApprovalOrInspection,
    .forgedAlteredOrAppropriated, .majorParticularsInconsistent,
    .otherLawfulIdentification]⟩

/-- 第 6 条七项认定情形的逐字枚举映射（词条均为行为或客体表述）。 -/
@[legal_model] def art6SanwuBasesMapping :
    LegalModel.EnumerationMapping art6SanwuBases :=
  { entries := [
      ("船舶未依法取得船名船号、船舶证书和船籍港", [.noNameCertificateOrRegistryPort]),
      ("所有船舶证书均已被注销、撤销、撤回、吊销或者有效期届满未依法延续", [.allCertificatesInvalidated]),
      ("船舶所有权登记已注销", [.ownershipDeregisteredForLoss]),
      ("未经审批或者未经建造检验擅自非法建造", [.builtWithoutApprovalOrInspection]),
      ("伪造、变造、套用其他船舶的船名船号、船舶证书、船籍港", [.forgedAlteredOrAppropriated]),
      ("船舶主尺度、船体结构、重要机电设备等与船舶证书记载严重不符", [.majorParticularsInconsistent]),
      ("其他依法可以认定为", [.otherLawfulIdentification])
    ] }

/-- 第 6 条认定状态：任一法定情形成立即认定；未取得七项依据时保持未定，
不将举证不足静默转为否定的认定结论。 -/
@[legal_model] def art6SanwuIdentificationStatus :
    LegalModel (Option SanwuBasis → FactStatus) :=
  ⟨{ source := art6SanwuBases.reading.source
     methods := [.literal, .systematic]
     supporting := art6SanwuBases.reading.supporting
     conclusion := "具备第 6 条七项任一情形的，认定为“三无”船舶；未列明任何情形时不作否定认定，保持待定。"
     scopeNote := "仅对应第 6 条第 1 款认定依据，不替代第 7 条禁止行为或第 8 条没收条款的判断。" },
   fun basis => match basis with
     | some _ => .established
     | none => .undetermined⟩

/-- 第 6 条七项任一情形成立即认定为“三无”船舶。 -/
theorem art6_any_listed_basis_establishes (b : SanwuBasis) :
    art6SanwuIdentificationStatus.expected (some b) = .established := by
  cases b <;> rfl

/-- 第 6 条未列明任何情形时不为否定，保持未定。 -/
theorem art6_unlisted_basis_undetermined :
    art6SanwuIdentificationStatus.expected none = .undetermined := by
  rfl

/-- 第 6 条七项法定情形均在枚举清单中。 -/
theorem art6_all_seven_bases_listed (b : SanwuBasis) :
    art6SanwuBases.expected.contains b = true := by
  cases b <;> decide

/-! ## 三、第 7 条：五项禁止行为与海上紧急救援豁免 -/

/-- 第 7 条五项禁止行为类别。 -/
@[legal_model, legal_non_action] inductive Art7Conduct where
  /-- （一）非法制造船舶或者更新改造“三无”船舶。 -/
  | illegalBuildOrUpdateSanwu
  /-- （二）维修“三无”船舶。 -/
  | repairSanwu
  /-- （三）向“三无”船舶供油、供水、供冰、供电。 -/
  | supplyOilWaterIceElectricityToSanwu
  /-- （四）代冻、转载、收购、加工、销售“三无”船舶捕捞的渔获物和其他物品。 -/
  | freezeTransshipBuyProcessSellSanwuCatch
  /-- （五）买卖、转让、租借“三无”船舶。 -/
  | tradeTransferLeaseSanwu
  deriving DecidableEq, Repr, Inhabited

/-- 第 7 条五项禁止行为枚举清单。 -/
@[legal_model] def art7ProhibitedConducts : LegalModel (List Art7Conduct) :=
  ⟨{ source := ⟨sanwuProvision 7 "1",
       "任何单位和个人不得有下列行为：　　（一）非法制造船舶或者更新改造“三无”船舶；　　（二）维修“三无”船舶，因海上紧急救援情况除外；　　（三）向“三无”船舶供油、供水、供冰、供电，因海上紧急救援情况除外；　　（四）代冻、转载、收购、加工、销售“三无”船舶捕捞的渔获物和其他物品；　　（五）买卖、转让、租借“三无”船舶。"⟩
     methods := [.literal]
     conclusion := "任何单位和个人不得实施第 7 条列举的五项行为；其中第（二）（三）项设有海上紧急救援情形除外规定。"
     scopeNote := "除外规定仅明文指向第（二）项维修与第（三）项供油、供水、供冰、供电，不及于其余三项。" },
   [.illegalBuildOrUpdateSanwu, .repairSanwu, .supplyOilWaterIceElectricityToSanwu,
    .freezeTransshipBuyProcessSellSanwuCatch, .tradeTransferLeaseSanwu]⟩

/-- 第 7 条五项禁止行为的逐字枚举映射（词条均为行为表述）。 -/
@[legal_model] def art7ProhibitedConductsMapping :
    LegalModel.EnumerationMapping art7ProhibitedConducts :=
  { entries := [
      ("非法制造船舶或者更新改造“三无”船舶", [.illegalBuildOrUpdateSanwu]),
      ("维修“三无”船舶", [.repairSanwu]),
      ("向“三无”船舶供油、供水、供冰、供电", [.supplyOilWaterIceElectricityToSanwu]),
      ("代冻、转载、收购、加工、销售“三无”船舶捕捞的渔获物和其他物品", [.freezeTransshipBuyProcessSellSanwuCatch]),
      ("买卖、转让、租借“三无”船舶", [.tradeTransferLeaseSanwu])
    ] }

/-- 第 7 条行为禁止状态：参数依次为行为类别与是否属于海上紧急救援情况；
返回 `true` 表示该行为被禁止。 -/
@[legal_model] def art7ProhibitionStatus :
    LegalModel (Art7Conduct → Bool → Bool) :=
  ⟨{ source := art7ProhibitedConducts.reading.source
     methods := [.literal, .systematic]
     supporting := art7ProhibitedConducts.reading.supporting
     conclusion := "维修“三无”船舶及向“三无”船舶供油、供水、供冰、供电，因海上紧急救援情况除外；其余三项禁止行为不因海上紧急救援而豁免。"
     scopeNote := "海上紧急救援情况须作为外部事实核定；本条不含对救助组织者或实施者的行政许可豁免判断。" },
   fun conduct emergencyRescue =>
     match conduct with
     | .repairSanwu | .supplyOilWaterIceElectricityToSanwu => !emergencyRescue
     | _ => true⟩

/-- 非海上紧急救援情形下，第 7 条五项行为均属禁止。 -/
theorem art7_no_emergency_all_prohibited (c : Art7Conduct) :
    art7ProhibitionStatus.expected c false = true := by
  cases c <;> rfl

/-- 第 7 条海上紧急救援豁免定理：维修与供油、供水、供冰、供电在海上紧急救援情形下不属禁止行为；
非法制造或更新改造、代冻转载收购加工销售渔获物、买卖转让租借三类行为仍属禁止，豁免不及于该三类。 -/
theorem art7_emergency_rescue_exemption :
    art7ProhibitionStatus.expected .repairSanwu true = false ∧
    art7ProhibitionStatus.expected .supplyOilWaterIceElectricityToSanwu true = false ∧
    art7ProhibitionStatus.expected .illegalBuildOrUpdateSanwu true = true ∧
    art7ProhibitionStatus.expected .freezeTransshipBuyProcessSellSanwuCatch true = true ∧
    art7ProhibitionStatus.expected .tradeTransferLeaseSanwu true = true := by
  decide

/-- 第 7 条五项禁止行为均在法定清单中。 -/
theorem art7_all_five_conducts_listed (c : Art7Conduct) :
    art7ProhibitedConducts.expected.contains c = true := by
  cases c <;> decide

/-! ## 四、第 12 条：村（居）民家庭自用船舶过渡期备案接口 -/

/-- 第 12 条村（居）民家庭自用船舶过渡期备案核查事实。 -/
@[legal_model] structure FamilySelfUseFilingFacts where
  /-- 是否属于村（居）民家庭。 -/
  villageOrResidentFamily : Bool
  /-- 是否自用。 -/
  selfUse : Bool
  /-- 是否符合相关条件（具体条件由省人民政府办法规定）。 -/
  meetsRelevantConditions : FactStatus
  /-- 是否已经提出备案申请。 -/
  appliedForFiling : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 第 12 条备案阶段。 -/
@[legal_auxiliary "第12条家庭自用船舶过渡期备案程序阶段输出分类，具体办法待省政府制定"]
inductive FamilyFilingStage where
  | notEligible
  | eligibleToApply
  | conditionsUndetermined
  | applicationPendingProvincialMeasures
  deriving DecidableEq, Repr, Inhabited

/-- 第 12 条家庭自用船舶过渡期备案接口：村（居）民家庭自用且符合相关条件的船舶，
可以申请备案并实行过渡期管理；具体办法由省人民政府制定，故具体条件与备案后管理措施不在本规定明文内。 -/
@[legal_model] def art12FamilySelfUseFiling :
    LegalModel (FamilySelfUseFilingFacts → FamilyFilingStage) :=
  ⟨{ source := ⟨sanwuProvision 12 "0",
       "村（居）民家庭自用且符合相关条件的船舶，可以申请备案，实行过渡期管理。具体办法由省人民政府制定。"⟩
     methods := [.literal, .systematic]
     conclusion := "村（居）民家庭自用且符合相关条件的船舶可申请备案、实行过渡期管理；具体办法授权省人民政府制定。"
     scopeNote := "“相关条件”与“具体办法”由省人民政府制定，原文未列明，本模型仅输出可申请资格与待省人民政府办法状态，不自行填充条件。"
     externalFacts := ["是否村（居）民家庭、是否自用、是否符合相关条件、是否已提出备案申请以及省人民政府具体办法内容。"] },
   fun f =>
     if !f.villageOrResidentFamily || !f.selfUse then .notEligible
     else match f.meetsRelevantConditions with
       | .negated => .notEligible
       | .undetermined => .conditionsUndetermined
       | .established =>
           if f.appliedForFiling then .applicationPendingProvincialMeasures
           else .eligibleToApply⟩

/-- 第 12 条：非村（居）民家庭自用船舶不适用备案接口。 -/
theorem art12_only_family_self_use_eligible (f : FamilySelfUseFilingFacts)
    (h : f.villageOrResidentFamily = false ∨ f.selfUse = false) :
    art12FamilySelfUseFiling.expected f = .notEligible := by
  rcases h with h | h <;> simp [art12FamilySelfUseFiling, h]

/-- 第 12 条：具备申请备案资格的充要条件为村（居）民家庭自用、条件已成立且尚未提出申请。 -/
theorem art12_eligible_iff (f : FamilySelfUseFilingFacts) :
    art12FamilySelfUseFiling.expected f = .eligibleToApply ↔
      f.villageOrResidentFamily = true ∧ f.selfUse = true ∧
        f.meetsRelevantConditions = .established ∧ f.appliedForFiling = false := by
  rcases f with ⟨fam, self, cond, applied⟩
  cases fam <;> cases self <;> cases cond <;> cases applied <;> decide

/-- 第 12 条：条件是否符合未核实时保持待定，不推定具备备案资格。 -/
theorem art12_conditions_undetermined_stays_pending :
    art12FamilySelfUseFiling.expected
      ⟨true, true, .undetermined, false⟩ = .conditionsUndetermined := by
  rfl

/-! ## 五、第 14 条：三类不适用本规定的船舶、载具 -/

/-- 第 14 条三类不适用本规定的船舶、载具。 -/
@[legal_model, legal_non_action] inductive Art14Exclusion where
  /-- （一）城市园林水域水上船舶。 -/
  | urbanGardenWatersVessel
  /-- （二）水上摩托艇、橡皮艇、香蕉船、皮划艇、帆船、帆板、冲浪板、水上飞机、拖伞等
  用于水上体育运动和旅游经营活动的各类载具。 -/
  | waterSportsTourismCraft
  /-- （三）法律法规未明确应当持有证书证件的其他船舶。 -/
  | otherVesselWithoutCertificateRequirement
  deriving DecidableEq, Repr, Inhabited

/-- 第 14 条三类法定排除情形枚举清单。 -/
@[legal_model] def art14ExcludedVessels : LegalModel (List Art14Exclusion) :=
  ⟨{ source := ⟨sanwuProvision 14 "0",
       "下列船舶、载具适用有关法律法规和国家、本省有关规定，不适用本规定：　　（一）城市园林水域水上船舶；　　（二）水上摩托艇、橡皮艇、香蕉船、皮划艇、帆船、帆板、冲浪板、水上飞机、拖伞等用于水上体育运动和旅游经营活动的各类载具；　　（三）法律法规未明确应当持有证书证件的其他船舶。"⟩
     methods := [.literal]
     conclusion := "城市园林水域水上船舶、用于水上体育运动和旅游经营活动的各类载具、法律法规未明确应当持有证书证件的其他船舶，适用其他有关法律法规和国家、本省规定，不适用本规定。"
     scopeNote := "第 14 条排除适用本规定，但仍适用有关法律法规和国家、本省有关规定，不表示完全不受任何监管。" },
   [.urbanGardenWatersVessel, .waterSportsTourismCraft, .otherVesselWithoutCertificateRequirement]⟩

/-- 第 14 条三类法定排除的逐字枚举映射（词条均为客体表述）。 -/
@[legal_model] def art14ExcludedVesselsMapping :
    LegalModel.EnumerationMapping art14ExcludedVessels :=
  { entries := [
      ("城市园林水域水上船舶", [.urbanGardenWatersVessel]),
      ("用于水上体育运动和旅游经营活动的各类载具", [.waterSportsTourismCraft]),
      ("法律法规未明确应当持有证书证件的其他船舶", [.otherVesselWithoutCertificateRequirement])
    ] }

/-- 第 14 条排除适用判断：三类船舶、载具均不适用本规定（`true` 表示本规定不适用）。 -/
@[legal_model] def art14ExcludedFromThisRegulation :
    LegalModel (Art14Exclusion → Bool) :=
  ⟨{ source := art14ExcludedVessels.reading.source
     methods := [.literal, .systematic]
     supporting := art14ExcludedVessels.reading.supporting
     conclusion := "属于第 14 条三类船舶、载具之一的，不适用本规定，转适用有关法律法规和国家、本省有关规定。"
     scopeNote := "仅判断本规定适用性，不判断该船舶、载具在其他规范下的义务或责任。" },
   fun _ => true⟩

/-- 第 14 条三类船舶、载具均被排除适用本规定。 -/
theorem art14_all_three_categories_excluded (e : Art14Exclusion) :
    art14ExcludedFromThisRegulation.expected e = true := by
  cases e <;> rfl

/-- 第 14 条三类排除情形均在法定清单中。 -/
theorem art14_all_three_categories_listed (e : Art14Exclusion) :
    art14ExcludedVessels.expected.contains e = true := by
  cases e <;> decide

/-! ## 六、第 9、10、11 条：三元罚款阶梯与“可以处/并处”分化 -/

/-- 罚款裁量模式：“可以处”（可处可不处）与“并处”（应并处罚款）区分。 -/
@[legal_auxiliary "区分条文罚款裁量模式（可以处/并处/不适用）的结构辅助类型"]
inductive FineMode where
  | notApplicable
  | discretionary
  | mandatory
  deriving DecidableEq, Repr, Inhabited

/-- 罚款模式是否属于必处（“并处”）。 -/
@[legal_auxiliary "判断FineMode是否属必处模式的布尔辅助谓词"]
def FineMode.isMandatory : FineMode → Bool
  | .mandatory => true
  | _ => false

/-- 单条罚则的法定制裁结构（金额单位为人民币分）。 -/
@[legal_model] structure SanwuPenaltySpec where
  /-- 是否责令停止违法行为。 -/
  orderStopIllegalAct : Bool
  /-- 是否没收船舶。 -/
  confiscateVessel : Bool
  /-- 是否没收违法所得。 -/
  confiscateIllegalGains : Bool
  /-- 是否没收渔获物和其他物品。 -/
  confiscateCatchAndOtherItems : Bool
  /-- 罚款模式：“可以处”“并处”或不适用。 -/
  fineMode : FineMode
  /-- 罚款下限（分，含本数）。 -/
  fineMinFen : Nat
  /-- 罚款上限（分，含本数）。 -/
  fineMaxFen : Nat
  /-- 是否转致《中华人民共和国市场主体登记管理条例》处罚。 -/
  referToBusinessRegistrationRegulation : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 未触发罚则时的空制裁结构。 -/
@[legal_auxiliary "未触发罚则时返回的默认空制裁结构体"]
private def noSanwuPenalty : SanwuPenaltySpec :=
  { orderStopIllegalAct := false
    confiscateVessel := false
    confiscateIllegalGains := false
    confiscateCatchAndOtherItems := false
    fineMode := .notApplicable
    fineMinFen := 0
    fineMaxFen := 0
    referToBusinessRegistrationRegulation := false }

/-! ### 第 9 条：船舶所有人或实际使用人自造、委造或更新改造 -/

/-- 第 9 条处罚核查事实。 -/
@[legal_model] structure Art9Facts where
  /-- 是否为船舶所有人或者实际使用人。 -/
  ownerOrActualUser : Bool
  /-- 是否未依法取得制造、更新改造手续。 -/
  lacksManufactureOrUpdateProcedure : Bool
  /-- 是否自行或者委托他人制造、更新改造船舶。 -/
  selfOrEntrustedManufactureOrUpdate : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 第 9 条罚则：没收制造、更新改造的船舶，并可以处二万元以上十万元以下罚款。
“可以处”表明罚款为裁量处罚，没收船舶为必处。 -/
@[legal_model] def art9Penalty : LegalModel (Art9Facts → SanwuPenaltySpec) :=
  ⟨{ source := ⟨sanwuProvision 9 "0",
       "船舶所有人或者实际使用人未依法取得制造、更新改造手续，自行或者委托他人制造、更新改造船舶的，由县级以上人民政府渔政监督管理机构、海事等有关部门和单位按照职责没收制造、更新改造的船舶，并可以处二万元以上十万元以下罚款。"⟩
     methods := [.literal, .systematic]
     conclusion := "船舶所有人或实际使用人未依法取得制造、更新改造手续，自行或委托他人制造、更新改造船舶的，没收制造、更新改造的船舶，并可以处二万元以上十万元以下罚款（可以处：罚款裁量，没收船舶为必处）。"
     scopeNote := "执法机关分工不在本模型枚举；罚款上下限均含本数，换算为 2,000,000 分至 10,000,000 分。"
     externalFacts := ["主体是否为船舶所有人或实际使用人、是否未依法取得制造更新改造手续、是否自行或委托他人制造更新改造。"] },
   fun f =>
     if f.ownerOrActualUser && f.lacksManufactureOrUpdateProcedure &&
        f.selfOrEntrustedManufactureOrUpdate then
       { noSanwuPenalty with
           confiscateVessel := true
           fineMode := .discretionary
           fineMinFen := 2_000_000
           fineMaxFen := 10_000_000 }
     else noSanwuPenalty⟩

/-- 第 9 条：触发时没收船舶必处、罚款为“可以处”裁量模式，幅度为 2,000,000 至 10,000,000 分。 -/
theorem art9_confiscation_mandatory_fine_discretionary :
    (art9Penalty.expected ⟨true, true, true⟩).confiscateVessel = true ∧
    (art9Penalty.expected ⟨true, true, true⟩).fineMode = .discretionary ∧
    (art9Penalty.expected ⟨true, true, true⟩).fineMode.isMandatory = false ∧
    (art9Penalty.expected ⟨true, true, true⟩).fineMinFen = 2_000_000 ∧
    (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen = 10_000_000 := by
  decide

/-- 第 9 条触发条件：没收船舶当且仅当三项法定事实均成立。 -/
theorem art9_trigger_iff (f : Art9Facts) :
    (art9Penalty.expected f).confiscateVessel = true ↔
      f.ownerOrActualUser = true ∧ f.lacksManufactureOrUpdateProcedure = true ∧
        f.selfOrEntrustedManufactureOrUpdate = true := by
  rcases f with ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> simp [art9Penalty, noSanwuPenalty]

/-! ### 第 10 条：船舶修造厂点违法制造、更新改造 -/

/-- 第 10 条第 1 款四项违法行为。 -/
@[legal_model, legal_non_action] inductive Art10Conduct where
  /-- （一）制造、更新改造未取得法律法规规定相关手续的船舶的。 -/
  | buildOrUpdateWithoutRequiredProcedures
  /-- （二）未按照船舶检验机构审查批准或者签发的检验证书、设计图纸、技术文件制造、更新改造船舶的。 -/
  | deviateFromApprovedInspectionDocuments
  /-- （三）更新改造、维修“三无”船舶的。 -/
  | updateOrRepairSanwuVessel
  /-- （四）有其他非法制造、更新改造船舶行为的。 -/
  | otherIllegalBuildOrUpdate
  deriving DecidableEq, Repr, Inhabited

/-- 第 10 条第 1 款四项违法行为枚举清单。 -/
@[legal_model] def art10Conducts : LegalModel (List Art10Conduct) :=
  ⟨{ source := ⟨sanwuProvision 10 "1",
       "船舶修造厂点有下列行为之一的，由市、县、自治县人民政府指定的部门责令停止违法行为，没收违法所得，并处十万元以上二十万元以下罚款：　　（一）制造、更新改造未取得法律法规规定相关手续的船舶的；　　（二）未按照船舶检验机构审查批准或者签发的检验证书、设计图纸、技术文件制造、更新改造船舶的；　　（三）更新改造、维修“三无”船舶的；　　（四）有其他非法制造、更新改造船舶行为的。"⟩
     methods := [.literal]
     conclusion := "船舶修造厂点实施第 10 条第 1 款四项行为之一的，责令停止违法行为、没收违法所得，并处十万元以上二十万元以下罚款。"
     scopeNote := "四项为并列违法行为；第 2 款无营业执照经营另有转致规定。" },
   [.buildOrUpdateWithoutRequiredProcedures, .deviateFromApprovedInspectionDocuments,
    .updateOrRepairSanwuVessel, .otherIllegalBuildOrUpdate]⟩

/-- 第 10 条四项违法行为的逐字枚举映射（词条均为行为表述）。 -/
@[legal_model] def art10ConductsMapping :
    LegalModel.EnumerationMapping art10Conducts :=
  { entries := [
      ("制造、更新改造未取得法律法规规定相关手续的船舶", [.buildOrUpdateWithoutRequiredProcedures]),
      ("未按照船舶检验机构审查批准或者签发的检验证书、设计图纸、技术文件", [.deviateFromApprovedInspectionDocuments]),
      ("更新改造、维修“三无”船舶", [.updateOrRepairSanwuVessel]),
      ("有其他非法制造、更新改造船舶行为", [.otherIllegalBuildOrUpdate])
    ] }

/-- 第 10 条处罚核查事实。 -/
@[legal_model] structure Art10Facts where
  /-- 是否属于船舶修造厂点。 -/
  shipyard : Bool
  /-- 实施了哪一项第 10 条第 1 款违法行为；`none` 表示未实施或未查明。 -/
  conduct : Option Art10Conduct
  /-- 是否已取得营业执照。 -/
  hasBusinessLicense : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 第 10 条罚则：船舶修造厂点有四项行为之一的，责令停止违法行为、没收违法所得，
并处十万元以上二十万元以下罚款；未取得营业执照从事经营活动的，另转致
《中华人民共和国市场主体登记管理条例》处罚。 -/
@[legal_model] def art10Penalty : LegalModel (Art10Facts → SanwuPenaltySpec) :=
  ⟨{ source := ⟨sanwuProvision 10 "1",
       "船舶修造厂点有下列行为之一的，由市、县、自治县人民政府指定的部门责令停止违法行为，没收违法所得，并处十万元以上二十万元以下罚款：　　（一）制造、更新改造未取得法律法规规定相关手续的船舶的；　　（二）未按照船舶检验机构审查批准或者签发的检验证书、设计图纸、技术文件制造、更新改造船舶的；　　（三）更新改造、维修“三无”船舶的；　　（四）有其他非法制造、更新改造船舶行为的。"⟩
     supporting := [
       ⟨⟨sanwuProvision 10 "2",
         "船舶修造厂点未取得营业执照从事经营活动的，由县级以上人民政府市场监督管理部门依照《中华人民共和国市场主体登记管理条例》的有关规定予以处罚。"⟩,
         .relatedProvision,
         "第 10 条第 2 款对无营业执照经营转致《中华人民共和国市场主体登记管理条例》处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "船舶修造厂点实施第 10 条第 1 款任一行为的，责令停止违法行为、没收违法所得、并处十万元以上二十万元以下罚款；未取得营业执照经营的，并转致市场主体登记管理法规处罚。"
     scopeNote := "罚款为“并处”必处模式，幅度 10,000,000 至 20,000,000 分；无营业执照转致与第 1 款处罚可并行适用。"
     externalFacts := ["是否为船舶修造厂点、实施何种行为、是否取得营业执照。"] },
   fun f =>
     let main : SanwuPenaltySpec :=
       if f.shipyard && f.conduct.isSome then
         { noSanwuPenalty with
             orderStopIllegalAct := true
             confiscateIllegalGains := true
             fineMode := .mandatory
             fineMinFen := 10_000_000
             fineMaxFen := 20_000_000 }
       else noSanwuPenalty
     { main with
         referToBusinessRegistrationRegulation := f.shipyard && !f.hasBusinessLicense }⟩

/-- 第 10 条：触发时责令停止、没收违法所得、并处 10,000,000 至 20,000,000 分罚款。 -/
theorem art10_mandatory_fine_and_stop :
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).orderStopIllegalAct = true ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).confiscateIllegalGains = true ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMode = .mandatory ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMode.isMandatory = true ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen = 10_000_000 ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMaxFen = 20_000_000 := by
  decide

/-- 第 10 条第 2 款：船舶修造厂点未取得营业执照从事经营活动的，触发转致市场主体登记管理法规处罚；
已取得营业执照的不触发转致。 -/
theorem art10_unlicensed_referral (c : Option Art10Conduct) :
    (art10Penalty.expected ⟨true, c, false⟩).referToBusinessRegistrationRegulation = true ∧
    (art10Penalty.expected ⟨true, c, true⟩).referToBusinessRegistrationRegulation = false := by
  cases c with
  | none => decide
  | some a => cases a <;> decide

/-- 第 10 条触发条件：并处必处罚款当且仅当属于船舶修造厂点且实施四项行为之一。 -/
theorem art10_trigger_iff (f : Art10Facts) :
    (art10Penalty.expected f).fineMode = .mandatory ↔
      f.shipyard = true ∧ f.conduct.isSome = true := by
  rcases f with ⟨yard, conduct, lic⟩
  cases yard <;> cases conduct <;> simp [art10Penalty, noSanwuPenalty]

/-- 第 10 条四项违法行为均在法定清单中。 -/
theorem art10_all_conducts_listed (c : Art10Conduct) :
    art10Conducts.expected.contains c = true := by
  cases c <;> decide

/-! ### 第 11 条：明知而供油水冰电或收销渔获物 -/

/-- 第 11 条两类违法行为。 -/
@[legal_model, legal_non_action] inductive Art11Conduct where
  /-- 违法向“三无”船舶供油、供水、供冰、供电。 -/
  | supplyOilWaterIceElectricity
  /-- 代冻、转载、收购、加工、销售“三无”船舶捕捞的渔获物和其他物品。 -/
  | freezeTransshipBuyProcessSellCatch
  deriving DecidableEq, Repr, Inhabited

/-- 第 11 条两类违法行为枚举清单。 -/
@[legal_model] def art11Conducts : LegalModel (List Art11Conduct) :=
  ⟨{ source := ⟨sanwuProvision 11 "0",
       "单位或者个人知道或者应当知道船舶属于“三无”船舶，违法向其供油、供水、供冰、供电或者代冻、转载、收购、加工、销售其捕捞的渔获物和其他物品的，由县级以上人民政府渔政监督管理机构等部门没收违法所得、渔获物和其他物品，并处十万元以下罚款。"⟩
     methods := [.literal]
     conclusion := "单位或者个人知道或者应当知道船舶属于“三无”船舶，实施供油、供水、供冰、供电或代冻、转载、收购、加工、销售渔获物和其他物品之一的，没收违法所得、渔获物和其他物品，并处十万元以下罚款。"
     scopeNote := "以“知道或者应当知道”为主观要件；两类行为均适用同一没收与罚款幅度。" },
   [.supplyOilWaterIceElectricity, .freezeTransshipBuyProcessSellCatch]⟩

/-- 第 11 条两类违法行为的逐字枚举映射（词条均为行为表述）。 -/
@[legal_model] def art11ConductsMapping :
    LegalModel.EnumerationMapping art11Conducts :=
  { entries := [
      ("供油、供水、供冰、供电", [.supplyOilWaterIceElectricity]),
      ("代冻、转载、收购、加工、销售其捕捞的渔获物和其他物品", [.freezeTransshipBuyProcessSellCatch])
    ] }

/-- 第 11 条处罚核查事实。 -/
@[legal_model] structure Art11Facts where
  /-- 是否为单位或者个人。 -/
  unitOrIndividual : Bool
  /-- 是否知道或者应当知道船舶属于“三无”船舶。 -/
  knewOrShouldKnowSanwu : Bool
  /-- 实施了哪一类第 11 条违法行为；`none` 表示未实施或未查明。 -/
  conduct : Option Art11Conduct
  deriving DecidableEq, Repr, Inhabited

/-- 第 11 条罚则：没收违法所得、渔获物和其他物品，并处十万元以下罚款。
“十万元以下”在文义上含 10,000,000 分上限；是否含零元作为罚款数额的边界解释分歧
由 `art11_zero_boundary_disagreement` 显性呈现。 -/
@[legal_model] def art11Penalty : LegalModel (Art11Facts → SanwuPenaltySpec) :=
  ⟨{ source := ⟨sanwuProvision 11 "0",
       "单位或者个人知道或者应当知道船舶属于“三无”船舶，违法向其供油、供水、供冰、供电或者代冻、转载、收购、加工、销售其捕捞的渔获物和其他物品的，由县级以上人民政府渔政监督管理机构等部门没收违法所得、渔获物和其他物品，并处十万元以下罚款。"⟩
     methods := [.literal, .systematic]
     conclusion := "单位或者个人知道或者应当知道船舶属于“三无”船舶，实施供油、供水、供冰、供电或代冻、转载、收购、加工、销售其捕捞的渔获物和其他物品的，没收违法所得、渔获物和其他物品，并处十万元以下罚款。"
     scopeNote := "“并处”表明罚款为必处模式；幅度上限为 10,000,000 分并含本数。罚款是否可为零元为显性解释分歧，另见 `art11_zero_boundary_disagreement`。"
     assumptions := ["“知道或者应当知道”作为主观要件事实输入；“违法所得、渔获物和其他物品”没收范围以查明事实为准。"]
     externalFacts := ["主体属性、主观明知或应知、实施供油水冰电或代冻转载收购加工销售行为及标的价值。"] },
   fun f =>
     if f.unitOrIndividual && f.knewOrShouldKnowSanwu && f.conduct.isSome then
       { noSanwuPenalty with
           confiscateIllegalGains := true
           confiscateCatchAndOtherItems := true
           fineMode := .mandatory
           fineMinFen := 0
           fineMaxFen := 10_000_000 }
     else noSanwuPenalty⟩

/-- 第 11 条：触发时没收违法所得、渔获物和其他物品，并处上限 10,000,000 分罚款。 -/
theorem art11_confiscation_and_mandatory_fine :
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).confiscateIllegalGains = true ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).confiscateCatchAndOtherItems = true ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMode = .mandatory ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMinFen = 0 ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMaxFen = 10_000_000 := by
  decide

/-- 第 11 条主观明知或应知要件：不明知或应知时不适用本罚则；未实施该类行为时亦不适用。 -/
theorem art11_knowledge_required (u : Bool) (c : Option Art11Conduct) :
    (art11Penalty.expected ⟨u, false, c⟩).fineMode = .notApplicable ∧
    (art11Penalty.expected ⟨true, true, none⟩).fineMode = .notApplicable := by
  cases u <;> (cases c with
    | none => decide
    | some a => cases a <;> decide)

/-- 第 11 条触发条件：必处罚款当且仅当主体、明知或应知及行为三类要件均成立。 -/
theorem art11_trigger_iff (f : Art11Facts) :
    (art11Penalty.expected f).fineMode = .mandatory ↔
      f.unitOrIndividual = true ∧ f.knewOrShouldKnowSanwu = true ∧ f.conduct.isSome = true := by
  rcases f with ⟨unit, knew, conduct⟩
  cases unit <;> cases knew <;> cases conduct <;> simp [art11Penalty, noSanwuPenalty]

/-- 第 11 条两类违法行为均在法定清单中。 -/
theorem art11_all_conducts_listed (c : Art11Conduct) :
    art11Conducts.expected.contains c = true := by
  cases c <;> decide

/-- 第 11 条“十万元以下”零元含本数文义读法（`0 ≤ n ≤ 10_000_000` 分）。 -/
@[legal_model] def art11ZeroInclusiveReading (n : Nat) : Prop :=
  n ≤ (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMaxFen

/-- 第 11 条“十万元以下”正数底限体系读法（`1 ≤ n ≤ 10_000_000` 分）。 -/
@[legal_model] def art11PositiveFloorReading (n : Nat) : Prop :=
  1 ≤ n ∧ n ≤ (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMaxFen

@[legal_model] def art11ZeroInclusiveReadingModel : LegalModel (Nat → Prop) :=
  ⟨{ source := ⟨sanwuProvision 11 "0",
       "单位或者个人知道或者应当知道船舶属于“三无”船舶，违法向其供油、供水、供冰、供电或者代冻、转载、收购、加工、销售其捕捞的渔获物和其他物品的，由县级以上人民政府渔政监督管理机构等部门没收违法所得、渔获物和其他物品，并处十万元以下罚款。"⟩
     methods := [.literal]
     conclusion := "按“以下”含本数及零基数文义读法，允许的合法区间为 0 ≤ n ≤ 10_000_000 分。"
     scopeNote := "仅刻画文义上未设正数下限的候选读法。" },
   art11ZeroInclusiveReading⟩

@[legal_model] def art11PositiveFloorReadingModel : LegalModel (Nat → Prop) :=
  ⟨{ source := ⟨sanwuProvision 11 "0",
       "单位或者个人知道或者应当知道船舶属于“三无”船舶，违法向其供油、供水、供冰、供电或者代冻、转载、收购、加工、销售其捕捞的渔获物和其他物品的，由县级以上人民政府渔政监督管理机构等部门没收违法所得、渔获物和其他物品，并处十万元以下罚款。"⟩
     methods := [.systematic]
     conclusion := "结合“并处”之必处惩罚性质，按体系解释将可科处罚款底线限缩为 1 ≤ n ≤ 10_000_000 分。"
     scopeNote := "与零基数文义读法共同构成第11条零元边界解释分歧。" },
   art11PositiveFloorReading⟩

/-- 第 11 条“十万元以下”是否含零元的两种解释在共同适用域上存在真实分歧：
文义解释将“以下”按含本数及零基数理解为 `0 ≤ n ≤ 10,000,000`；
体系解释结合“并处”之必处性质，将可实际科处的罚款数额理解为 `1 ≤ n ≤ 10,000,000`。
二者在 `n = 0` 处分歧，故构成本解释边界而非模型笔误。 -/
theorem art11_zero_boundary_disagreement :
    DisagreeOn
      (fun n => n ≤ 10_000_000)
      art11ZeroInclusiveReading
      art11PositiveFloorReading := by
  refine ⟨0, by decide, Or.inl ⟨?_, ?_⟩⟩
  · unfold art11ZeroInclusiveReading
    decide
  · intro h
    unfold art11PositiveFloorReading at h
    omega

/-- 第 11 条零元边界显性归类为 `interpretiveGap`（有待有权解释或应用细则明确），
同时固定法定罚款上限为 10,000,000 分。 -/
@[legal_auxiliary "第11条零元边界分歧的法律分类标签常量（interpretiveGap）"]
def art11ZeroBoundaryTaxonomy : LegalTaxonomy := .interpretiveGap

/-- 第 11 条零元边界解释分歧归类为 `interpretiveGap`，且上限为 10,000,000 分。 -/
theorem art11_zero_boundary_is_interpretive_gap :
    art11ZeroBoundaryTaxonomy = .interpretiveGap ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMaxFen = 10_000_000 := by
  exact ⟨rfl, by decide⟩

/-! ### 三元罚款阶梯与第 9、10 条含本数端点衔接 -/

/-- 第 9、10、11 条三元罚款阶梯总览：
第 9 条为“可以处”裁量罚 2,000,000 至 10,000,000 分；
第 10 条为“并处”必处 10,000,000 至 20,000,000 分；
第 11 条为“并处”必处 0 至 10,000,000 分（上限含本数）。 -/
theorem three_tier_fine_ladder :
    (art9Penalty.expected ⟨true, true, true⟩).fineMode = .discretionary ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMode = .mandatory ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMode = .mandatory ∧
    (art9Penalty.expected ⟨true, true, true⟩).fineMinFen = 2_000_000 ∧
    (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen = 10_000_000 ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen = 10_000_000 ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMaxFen = 20_000_000 ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMinFen = 0 ∧
    (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMaxFen = 10_000_000 := by
  decide

/-- 第 9 条罚款上限（十万元）与第 10 条罚款下限（十万元）均为 10,000,000 分，含本数端点衔接。 -/
theorem art9_upper_equals_art10_lower :
    (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen =
      (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen ∧
    (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen = 10_000_000 ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen = 10_000_000 := by
  decide

/-- 第 9 条与第 10 条罚款幅度在 10,000,000 分含本数端点处同时成立，验证端点衔接无断点。 -/
theorem art9_art10_shared_inclusive_endpoint :
    let n := 10_000_000
    (art9Penalty.expected ⟨true, true, true⟩).fineMinFen ≤ n ∧
    n ≤ (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen ∧
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen ≤ n ∧
    n ≤ (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMaxFen := by
  decide

/-! ## 七、地方性法规处罚权限与上位法接口桥接 -/

/-- 用于桥接核验的处罚上位法框架：地方性法规补充设定罚款、没收时，
须履行《行政处罚法》第十二条第三款程序（`supplementalProcedureOk` 由外部立法卷宗核实）。 -/
@[legal_auxiliary "供地方备案审查合约调用的上位法处罚参照框架常量"]
private def hainanFtpPenaltyUpper : UpperPenaltyFrame :=
  { upperAlreadyPrescribes := false
    allowedKinds := [.fine, .confiscation]
    upperFineMinFen := 0
    upperFineMaxFen := 0
    ruleFineCapFen := none }

/-- 第 9 条罚款条款接入 `checkPenaltyClause .provincialLocalRegulation`：
在已履行补充设定程序的条件下，罚款种类与幅度不触发越权瑕疵。 -/
theorem art9_fine_clause_no_ultra_vires (proc : Bool) (hProc : proc = true) :
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := (art9Penalty.expected ⟨true, true, true⟩).fineMinFen
        localFineMaxFen := (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen
        supplementalProcedureOk := proc } = [] := by
  subst hProc
  decide

/-- 第 9 条没收船舶条款接入 `checkPenaltyClause .provincialLocalRegulation`：
在已履行补充设定程序的条件下，没收种类不触发越权瑕疵。 -/
theorem art9_confiscation_clause_no_ultra_vires (proc : Bool) (hProc : proc = true) :
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .confiscation
        behaviorWithinUpper := true
        localFineMinFen := (art9Penalty.expected ⟨true, true, true⟩).fineMinFen
        localFineMaxFen := (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen
        supplementalProcedureOk := proc } = [] := by
  subst hProc
  decide

/-- 第 10 条罚款条款接入 `checkPenaltyClause .provincialLocalRegulation`：
在已履行补充设定程序的条件下，罚款种类与幅度不触发越权瑕疵。 -/
theorem art10_fine_clause_no_ultra_vires (proc : Bool) (hProc : proc = true) :
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen
        localFineMaxFen := (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMaxFen
        supplementalProcedureOk := proc } = [] := by
  subst hProc
  decide

/-- 第 10 条没收违法所得条款接入 `checkPenaltyClause .provincialLocalRegulation`：
在已履行补充设定程序的条件下，没收种类不触发越权瑕疵。 -/
theorem art10_confiscation_clause_no_ultra_vires (proc : Bool) (hProc : proc = true) :
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .confiscation
        behaviorWithinUpper := true
        localFineMinFen := (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen
        localFineMaxFen := (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMaxFen
        supplementalProcedureOk := proc } = [] := by
  subst hProc
  decide

/-- 第 11 条罚款条款接入 `checkPenaltyClause .provincialLocalRegulation`：
在已履行补充设定程序的条件下，罚款种类与幅度不触发越权瑕疵。 -/
theorem art11_fine_clause_no_ultra_vires (proc : Bool) (hProc : proc = true) :
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMinFen
        localFineMaxFen := (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMaxFen
        supplementalProcedureOk := proc } = [] := by
  subst hProc
  decide

/-- 第 11 条没收违法所得、渔获物和其他物品条款接入 `checkPenaltyClause .provincialLocalRegulation`：
在已履行补充设定程序的条件下，没收种类不触发越权瑕疵。 -/
theorem art11_confiscation_clause_no_ultra_vires (proc : Bool) (hProc : proc = true) :
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .confiscation
        behaviorWithinUpper := true
        localFineMinFen := (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMinFen
        localFineMaxFen := (art11Penalty.expected ⟨true, true, some .supplyOilWaterIceElectricity⟩).fineMaxFen
        supplementalProcedureOk := proc } = [] := by
  subst hProc
  decide

/-- 地方性法规不得设定限制人身自由或者吊销营业执照的行政处罚：
即使以本规定第 9 条罚则的幅度参数构造条款，将处罚种类改为限制人身自由或吊销营业执照，
均被 `checkPenaltyClause .provincialLocalRegulation` 检出 `prohibitedLocalPenaltyKind`。 -/
theorem local_reg_cannot_set_freedom_or_revoke_business_license :
    let base : LocalPenaltyClause :=
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := (art9Penalty.expected ⟨true, true, true⟩).fineMinFen
        localFineMaxFen := (art9Penalty.expected ⟨true, true, true⟩).fineMaxFen
        supplementalProcedureOk := true }
    UltraViresDefect.prohibitedLocalPenaltyKind ∈
      checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
        { base with kind := .restrictPersonalFreedom } ∧
    UltraViresDefect.prohibitedLocalPenaltyKind ∈
      checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
        { base with kind := .revokeBusinessLicense } := by
  decide

/-- 部门规章与地方政府规章的处罚种类接口仅包含警告、通报批评与罚款三类，
不含没收违法所得、没收非法财物、暂扣或者吊销许可证件等其他处罚种类；
故规章不得经由 `DecisionRules.creation` 独立设定没收处罚。 -/
theorem decision_rules_kinds_exclude_confiscation (k : DecisionRules.Kind) :
    k = .warning ∨ k = .criticism ∨ k = .fine := by
  cases k <;> simp

/-- 第 10 条罚款上限 20,000,000 分与 `DecisionRules.creation` 地方规章罚款限额边界衔接：
地方规章在上位规范未制定且地方性法规未制定时，罚款不超过省级人大常委会限额方得独立设定；
超过限额即被 `DecisionRules.creation` 否定。 -/
theorem art10_rule_creation_cap_boundary :
    (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMaxFen = 20_000_000 ∧
    DecisionRules.creation.expected .negated .negated .established .fine (some 20_000_000) none (some 20_000_000) =
      (.undetermined, .established) ∧
    DecisionRules.creation.expected .negated .negated .established .fine (some 20_000_001) none (some 20_000_000) =
      (.undetermined, .negated) := by
  decide

/-- 第 84 条海南自由贸易港法规授权接口：本规定属于海南省人民代表大会及其常务委员会
根据法律规定制定的海南自由贸易港法规，在海南自由贸易港范围内实施，故
`art84SpecialAuthorizedRegValid` 返回成立；若缺乏法律规定授权则返回否定。 -/
theorem hainan_ftp_sanwu_art84_authorized :
    let f : Art84AuthorizedRegFacts :=
      { kind := .hainanFreeTradePort
        hasNpcAuthorizationDecision := .negated
        hasNpcscAuthorizationDecision := .negated
        hasStatutoryAuthorization := .established
        appliedOnlyInDesignatedZone := .established }
    art84SpecialAuthorizedRegValid.expected f = .established ∧
    art84SpecialAuthorizedRegValid.expected { f with hasStatutoryAuthorization := .negated } = .negated := by
  decide

/-- 点对点上位法桥接总定理：
（1）本规定属《立法法》第 84 条第 3 款海南自由贸易港法规授权路径；
（2）其罚款与没收条款在`checkPenaltyClause .provincialLocalRegulation`下不构成越权
（补充设定程序已履行时），且不得设定限制人身自由或吊销营业执照；
（3）作为地方性法规而非规章，其处罚设定不依赖 `DecisionRules.creation` 的规章独立设定路径；
`DecisionRules.creation` 的规章处罚种类接口仅限警告、通报批评与罚款，不含没收，且罚款受省级
人大常委会限额约束。 -/
theorem sanwu_upper_law_bridge :
    let authFacts : Art84AuthorizedRegFacts :=
      { kind := .hainanFreeTradePort
        hasNpcAuthorizationDecision := .negated
        hasNpcscAuthorizationDecision := .negated
        hasStatutoryAuthorization := .established
        appliedOnlyInDesignatedZone := .established }
    art84SpecialAuthorizedRegValid.expected authFacts = .established ∧
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMinFen
        localFineMaxFen := (art10Penalty.expected ⟨true, some .buildOrUpdateWithoutRequiredProcedures, true⟩).fineMaxFen
        supplementalProcedureOk := true } = [] ∧
    checkPenaltyClause .provincialLocalRegulation hainanFtpPenaltyUpper
      { kind := .confiscation
        behaviorWithinUpper := true
        localFineMinFen := 0
        localFineMaxFen := 0
        supplementalProcedureOk := true } = [] ∧
    DecisionRules.creation.expected .negated .negated .established .fine (some 20_000_001) none (some 20_000_000) =
      (.undetermined, .negated) := by
  decide

end CnLaw.Semantics.Administrative.HainanFtp.SanwuVessels