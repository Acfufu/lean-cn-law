import CnLaw.Kernel.Fault
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港旅游条例》高风险旅游项目经营安全义务、责任路径、罚则与施行边界
- **法源**：《海南自由贸易港旅游条例》（地方性法规，法源键 `hainan_ftp_tourism_2025`，版本 "2025-12-01"），2025-09-30 通过，省人大常委会公告第88号，2025-12-01 施行并同时废止《海南省旅游条例》（第68条）。
- **建模范围**：第54条第1款十四类高风险旅游项目枚举、九项经营安全义务枚举与三值合规判定，第（四）（五）（八）项分项合成，第2款政府名录公布义务与第3款县级政府确定安全监管部门；第55条第2款、第66条、第67条第1款责任路径与第54条无独立罚则定理；第65条、第66条、第62条罚则；第68条新旧法日期边界；《立法法》第84条第3款授权与地方性法规处罚权限桥接。
- **金额口径**：人民币整数分（`Nat`）：1千元 = `100_000`，5千元 = `500_000`，1万元 = `1_000_000`，5万元 = `5_000_000`。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.TourismRegulation
open CnLaw CnLaw.LawSource CnLaw.Interpretation
open CnLaw.Organization CnLaw.TimePeriod
open CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
open CnLaw.Semantics.AdministrativePenalty
open CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation
@[legal_auxiliary "地方性法规《海南自由贸易港旅游条例》（2025-12-01施行）待登记法源构造辅助"]
private def tourismProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_tourism_2025" "海南自由贸易港旅游条例", "2025-12-01", .ordinary article, paragraph⟩

/-! ## 一、第54条第1款：十四类高风险旅游项目有限枚举 -/
@[legal_model, legal_non_action] inductive HighRiskTourismProject where
  | sailing | windsurfing | diving | surfing | waterMoto | beachBuggy
  | helicopter | glider | hotAirBalloon | parachuting | paragliding
  | poweredParaglider | towedParachute | adventure
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def highRiskTourismProjects : LegalModel (List HighRiskTourismProject) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "经营帆船、帆板、潜水、冲浪、水上摩托艇、沙滩车、直升机、滑翔机、热气球、跳伞、滑翔伞、动力伞、牵引伞、探险等高风险旅游项目，应当遵守以下规定："⟩, methods := [.literal],
     conclusion := "第54条第1款首段明列帆船、帆板、潜水、冲浪、水上摩托艇、沙滩车、直升机、滑翔机、热气球、跳伞、滑翔伞、动力伞、牵引伞、探险十四类高风险旅游项目。",
     scopeNote := "明文列举十四项后以“等”字收尾，属例示加开放；其他旅游项目是否属于高风险须外部核定。", externalFacts := ["其他旅游项目是否属于高风险旅游项目（外部核定）。"] },
   [.sailing, .windsurfing, .diving, .surfing, .waterMoto, .beachBuggy, .helicopter, .glider, .hotAirBalloon, .parachuting, .paragliding, .poweredParaglider, .towedParachute, .adventure]⟩
@[legal_model] def highRiskTourismProjectsMapping : LegalModel.EnumerationMapping highRiskTourismProjects :=
  { entries := [("帆船、帆板", [.sailing, .windsurfing]), ("潜水、冲浪", [.diving, .surfing]), ("水上摩托艇、沙滩车", [.waterMoto, .beachBuggy]), ("直升机、滑翔机", [.helicopter, .glider]), ("热气球、跳伞", [.hotAirBalloon, .parachuting]), ("滑翔伞、动力伞", [.paragliding, .poweredParaglider]), ("牵引伞、探险", [.towedParachute, .adventure])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }

/-! ## 二、第54条第1款：九项经营安全义务枚举与合规判定 -/
/-- 第（一）至（九）项；第（九）项“法律、法规规定的其他要求”为兜底，其成立状态留作外部输入。 -/
@[legal_model, legal_non_action] inductive HighRiskOperatingDuty where
  | licensingOrFiling | withinDesignatedArea | equipmentStandardsAndInspection
  | emergencyRescueAndDevices | prominentPublicSignage | staffQualificationAndTraining
  | advanceNoticeAndSafetyTraining | liabilityInsuranceAndReminder | otherStatutoryRequirements
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def highRiskOperatingDuties : LegalModel (List HighRiskOperatingDuty) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "（一）按照有关规定取得经营许可或者实施强制性标准加备案制度。　　（二）在划定区域内开展活动。　　（三）设施、设备应当符合国家有关安全标准；按照国家有关规定需要向有关部门办理使用登记手续的，应当办理相应登记手续后方可投入使用；设施、设备应当定期依照法律、法规和国家有关规定进行安全检验、监测和评估。　　（四）具备相应的应急救援设施、设备，为旅游者配备方便快捷的智能定位和紧急呼叫设备。　　（五）在不影响航行安全的前提下，高风险旅游项目经营者应当通过悬挂、张贴或者喷涂等方式在设施、设备的显著位置公示标识号牌、核定载客数量和搜救电话号码。　　（六）从业人员应当依法持有符合规定要求的从业资格证明或者技能证书；高风险旅游项目经营者应当结合旅游项目维护保养标准、操作规程及使用说明等，定期对从业人员进行培训。　　（七）高风险旅游项目经营者应当事先明确告知旅游者参加高风险旅游项目的注意事项、参与风险和禁忌事项，并对旅游者进行必要的安全培训。旅游者应当遵守安全操作规程，遇到对人身安全构成威胁的意外情况时，应当按照安全服务人员的指示进行紧急处置。　　（八）高风险旅游项目经营者应当依法投保相关责任保险，并提示旅游者投保人身意外伤害保险。　　（九）法律、法规规定的其他要求。"⟩, methods := [.literal, .systematic],
     conclusion := "第54条第1款列举九项经营安全义务：（一）经营许可或强制性标准加备案；（二）在划定区域内活动；（三）设施设备安全标准、使用登记与定期检验监测；（四）应急救援设施设备与智能定位、紧急呼叫设备；（五）不影响航行安全前提下公示标识号牌、核定载客数量、搜救电话号码；（六）从业人员资格与培训；（七）事先告知与安全培训；（八）责任保险与意外险提示；（九）法律、法规规定的其他要求。",
     scopeNote := "第（九）项为开放兜底，其内容不由本条例本款具体化，留作外部输入；九项义务均可独立判定成立、否定或待定。", externalFacts := ["第（九）项法律、法规规定的其他要求的具体内容及是否成立（外部核定）。"] },
   [.licensingOrFiling, .withinDesignatedArea, .equipmentStandardsAndInspection, .emergencyRescueAndDevices, .prominentPublicSignage, .staffQualificationAndTraining, .advanceNoticeAndSafetyTraining, .liabilityInsuranceAndReminder, .otherStatutoryRequirements]⟩
@[legal_model] def highRiskOperatingDutiesMapping : LegalModel.EnumerationMapping highRiskOperatingDuties :=
  { entries := [("取得经营许可", [.licensingOrFiling]), ("在划定区域内开展活动", [.withinDesignatedArea]), ("办理使用登记手续", [.equipmentStandardsAndInspection]), ("应急救援设施、设备", [.emergencyRescueAndDevices]), ("公示标识号牌", [.prominentPublicSignage]), ("从业资格证明", [.staffQualificationAndTraining]), ("进行必要的安全培训", [.advanceNoticeAndSafetyTraining]), ("依法投保相关责任保险", [.liabilityInsuranceAndReminder]), ("其他要求", [.otherStatutoryRequirements])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }
/-- 九项义务的强 Kleene 合规合成：九项均成立才合规；任一项否定即不合规；无否定但有未决则待定。 -/
@[legal_model] def art54OperatingCompliance : LegalModel ((HighRiskOperatingDuty → FactStatus) → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "经营帆船、帆板、潜水、冲浪、水上摩托艇、沙滩车、直升机、滑翔机、热气球、跳伞、滑翔伞、动力伞、牵引伞、探险等高风险旅游项目，应当遵守以下规定："⟩, methods := [.literal, .systematic],
     supporting := [⟨highRiskOperatingDuties.reading.source, .relatedProvision, "第54条第1款第（一）至（九）项为该款九项经营安全义务。"⟩],
     conclusion := "九项义务全部成立时合规；任一项被否定即不合规；无否定但存在未决事项时保持待定，不推定成立。",
     scopeNote := "第（九）项兜底义务作为外部输入的 `FactStatus`，不自行填充其他法律、法规的要求；未决不等于否定。", externalFacts := ["第（九）项兜底义务的成立状态由外部输入（外部核定）。"] },
   fun duty => FactStatus.all (highRiskOperatingDuties.expected.map duty)⟩
theorem art54_compliance_three_valued (duty : HighRiskOperatingDuty → FactStatus) :
    (art54OperatingCompliance.expected duty = .established ↔ ∀ k : HighRiskOperatingDuty, duty k = .established) ∧
    (art54OperatingCompliance.expected duty = .negated ↔ ∃ k : HighRiskOperatingDuty, duty k = .negated) ∧
    (art54OperatingCompliance.expected duty = .undetermined ↔
      ¬ (∀ k : HighRiskOperatingDuty, duty k = .established) ∧ ¬ (∃ k : HighRiskOperatingDuty, duty k = .negated)) := by
  have hmem : ∀ k : HighRiskOperatingDuty, k ∈ highRiskOperatingDuties.expected := by intro k; cases k <;> decide
  have hneg : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ ∃ x ∈ xs, x = .negated := by
    intro xs
    induction xs with
    | nil => simp [FactStatus.all]
    | cons x xs ih =>
        cases x with
        | negated => simp [FactStatus.all, FactStatus.and]
        | established =>
            cases h : FactStatus.all xs with
            | negated =>
                have ⟨y, hy, hyeq⟩ := ih.mp h
                have hmem' : FactStatus.negated ∈ xs := by rw [← hyeq]; exact hy
                simp [FactStatus.all, h, FactStatus.and, hmem']
            | established =>
                have hnot : ¬ (FactStatus.negated ∈ xs) := by
                  intro hm; have := ih.mpr ⟨FactStatus.negated, hm, rfl⟩; rw [h] at this; exact absurd this (by decide)
                simp [FactStatus.all, h, FactStatus.and, hnot]
            | undetermined =>
                have hnot : ¬ (FactStatus.negated ∈ xs) := by
                  intro hm; have := ih.mpr ⟨FactStatus.negated, hm, rfl⟩; rw [h] at this; exact absurd this (by decide)
                simp [FactStatus.all, h, FactStatus.and, hnot]
        | undetermined =>
            cases h : FactStatus.all xs with
            | negated =>
                have ⟨y, hy, hyeq⟩ := ih.mp h
                have hmem' : FactStatus.negated ∈ xs := by rw [← hyeq]; exact hy
                simp [FactStatus.all, h, FactStatus.and, hmem']
            | established =>
                have hnot : ¬ (FactStatus.negated ∈ xs) := by
                  intro hm; have := ih.mpr ⟨FactStatus.negated, hm, rfl⟩; rw [h] at this; exact absurd this (by decide)
                simp [FactStatus.all, h, FactStatus.and, hnot]
            | undetermined =>
                have hnot : ¬ (FactStatus.negated ∈ xs) := by
                  intro hm; have := ih.mpr ⟨FactStatus.negated, hm, rfl⟩; rw [h] at this; exact absurd this (by decide)
                simp [FactStatus.all, h, FactStatus.and, hnot]
  have hred : art54OperatingCompliance.expected duty = FactStatus.all (highRiskOperatingDuties.expected.map duty) := rfl
  have h1 : art54OperatingCompliance.expected duty = .established ↔ ∀ k, duty k = .established := by
    rw [hred, FactStatus.all_eq_established_iff]
    constructor
    · intro h k; exact h (duty k) (List.mem_map.mpr ⟨k, hmem k, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨k, _, rfl⟩; exact h k
  have h2 : art54OperatingCompliance.expected duty = .negated ↔ ∃ k, duty k = .negated := by
    rw [hred, hneg]
    constructor
    · intro h; rcases h with ⟨x, hx, hxeq⟩; rcases List.mem_map.mp hx with ⟨k, _, rfl⟩; exact ⟨k, hxeq⟩
    · intro ⟨k, hk⟩; exact ⟨duty k, List.mem_map.mpr ⟨k, hmem k, rfl⟩, hk⟩
  refine ⟨h1, h2, ?_⟩
  have hc := art54OperatingCompliance.expected duty
  constructor
  · intro h3
    refine ⟨fun hall => ?_, fun hex => ?_⟩
    · have h := h1.mpr hall; rw [h3] at h; exact absurd h (by decide)
    · have h := h2.mpr hex; rw [h3] at h; exact absurd h (by decide)
  · intro ⟨hna, hne⟩
    cases h3 : art54OperatingCompliance.expected duty with
    | established => exact absurd (h1.mp h3) hna
    | negated => exact absurd (h2.mp h3) hne
    | undetermined => rfl

/-! ## 三、第54条第1款第（四）（五）（八）项：分项事实合成 -/
/-- 第（四）项三元组：应急救援设施设备、智能定位设备、紧急呼叫设备各自的事实状态。 -/
@[legal_model] def art54Item4Compliance : LegalModel ((FactStatus × FactStatus × FactStatus) → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "（四）具备相应的应急救援设施、设备，为旅游者配备方便快捷的智能定位和紧急呼叫设备。"⟩, methods := [.literal],
     conclusion := "具备应急救援设施、设备，为旅游者配备智能定位设备及紧急呼叫设备三项均成立，第（四）项义务方成立；任一项否定即否定；无否定但有未决则待定。",
     scopeNote := "“相应的”“方便快捷”原文未量化，作为外部事实核定；三项以强 Kleene 合取合成。", externalFacts := ["应急救援设施设备是否“相应”、智能定位与紧急呼叫设备是否“方便快捷”（外部核定）。"] },
   fun p => match p with | (facilities, positioning, call) => facilities.and (positioning.and call)⟩
theorem art54_item4_all_three_required :
    art54Item4Compliance.expected (.established, .established, .established) = .established ∧
    art54Item4Compliance.expected (.established, .negated, .established) = .negated ∧
    art54Item4Compliance.expected (.established, .established, .negated) = .negated ∧
    art54Item4Compliance.expected (.undetermined, .established, .established) = .undetermined := by decide
/-- 第（五）项五元组：不影响航行安全、显著位置、标识号牌、核定载客数量、搜救电话号码。 -/
@[legal_model] def art54Item5Compliance : LegalModel ((FactStatus × FactStatus × FactStatus × FactStatus × FactStatus) → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "（五）在不影响航行安全的前提下，高风险旅游项目经营者应当通过悬挂、张贴或者喷涂等方式在设施、设备的显著位置公示标识号牌、核定载客数量和搜救电话号码。"⟩, methods := [.literal],
     conclusion := "在不影响航行安全的前提下，于设施、设备显著位置公示标识号牌、核定载客数量、搜救电话号码三项公示内容及前置条件、显著位置要求全部成立时，第（五）项义务方成立；三项公示内容任一否定即否定。",
     scopeNote := "公示方式（悬挂、张贴或者喷涂等）原文为择一方式，不单独设为独立必然要素；三项公示内容逐一核查，缺一不可。", externalFacts := ["公示方式、显著位置、是否影响航行安全及三项公示内容的事实状态（外部核定）。"] },
   fun p => match p with | (nav, pos, plate, capacity, phone) => nav.and (pos.and (plate.and (capacity.and phone)))⟩
theorem art54_item5_three_public_contents_all_required :
    art54Item5Compliance.expected (.established, .established, .established, .established, .established) = .established ∧
    art54Item5Compliance.expected (.established, .established, .negated, .established, .established) = .negated ∧
    art54Item5Compliance.expected (.established, .established, .established, .negated, .established) = .negated ∧
    art54Item5Compliance.expected (.established, .established, .established, .established, .negated) = .negated ∧
    art54Item5Compliance.expected (.established, .established, .established, .established, .undetermined) = .undetermined := by decide
/-- 第（八）项二元组：依法投保相关责任保险、提示旅游者投保人身意外伤害保险。 -/
@[legal_model] def art54Item8Compliance : LegalModel ((FactStatus × FactStatus) → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "（八）高风险旅游项目经营者应当依法投保相关责任保险，并提示旅游者投保人身意外伤害保险。"⟩, methods := [.literal],
     conclusion := "第（八）项由两项并列义务构成：依法投保相关责任保险，并提示旅游者投保人身意外伤害保险；两项均成立方合规，任一项否定即否定，未决则待定。",
     scopeNote := "仅要求提示旅游者投保人身意外伤害保险，未要求经营者为旅游者投保该险；“依法”的具体险种与保额依有关法律法规核定。", externalFacts := ["相关责任保险是否依法投保及是否已提示旅游者投保人身意外伤害保险（外部核定）。"] },
   fun p => match p with | (insured, reminded) => insured.and reminded⟩
theorem art54_item8_insurance_and_reminder_both_required :
    art54Item8Compliance.expected (.established, .established) = .established ∧
    art54Item8Compliance.expected (.negated, .established) = .negated ∧
    art54Item8Compliance.expected (.established, .negated) = .negated ∧
    art54Item8Compliance.expected (.established, .undetermined) = .undetermined := by decide

/-! ## 四、第54条第2款、第3款：政府义务与安全监督管理部门确定 -/
/-- 第54条第2款四元组：定期公布、许可与备案企业均涵盖、线上线下多渠道、引导旅游者。属政府主管部门义务，与经营者义务分开建模。 -/
@[legal_model] def art54DirectoryPublicationDuty : LegalModel ((FactStatus × FactStatus × FactStatus × FactStatus) → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 54 "2", "市、县、自治县人民政府旅游主管部门应当定期通过政府网站、旅游咨询平台、景区、旅行社等线上线下渠道向社会公布依法取得经营许可或者备案的企业名录，引导旅游者选择合法合规的高风险旅游经营者提供服务。"⟩, methods := [.literal],
     conclusion := "市、县、自治县人民政府旅游主管部门应当定期通过线上线下渠道公布依法取得经营许可或者备案的企业名录并引导旅游者选择合法合规的高风险旅游经营者；四项要素全部成立方视为履行该政府义务。",
     scopeNote := "本款义务主体为市、县、自治县人民政府旅游主管部门，属政府义务，与第1款经营者九项义务分开建模，不能以政府未公布名录倒推经营者违反第1款义务；“定期”的具体周期原文未定，由外部核定。", externalFacts := ["“定期”的具体周期及发布渠道履行情况（外部核定）。"] },
   fun p => match p with | (periodic, enterprises, channels, guidance) => periodic.and (enterprises.and (channels.and guidance))⟩
theorem art54_directory_publication_is_government_duty :
    art54DirectoryPublicationDuty.expected (.established, .established, .established, .established) = .established ∧
    art54DirectoryPublicationDuty.expected (.negated, .established, .established, .established) = .negated ∧
    art54DirectoryPublicationDuty.expected (.established, .negated, .established, .established) = .negated := by decide
/-- 第54条第3款：输入为“法律、法规已明确规定安全监督管理部门”的事实状态。 -/
@[legal_model] def art54SafetyRegulatorDetermination : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 54 "3", "法律、法规未明确规定安全监督管理部门的，由高风险旅游项目所在地县级人民政府确定。"⟩, methods := [.literal],
     conclusion := "法律、法规未明确规定安全监督管理部门时，由高风险旅游项目所在地县级人民政府确定；法律、法规已明确规定的，不适用本款；是否已明确规定未决时保持待定。",
     scopeNote := "本款仅确定“由谁确定”安全监督管理部门，不直接确定具体部门；具体确定结果由外部核定。", externalFacts := ["法律、法规是否已明确安全监督管理部门及县级人民政府确定的具体部门（外部核定）。"] },
   fun lawSpecifies => match lawSpecifies with | .negated => .established | .established => .negated | .undetermined => .undetermined⟩
theorem art54_regulator_determination_boundary :
    art54SafetyRegulatorDetermination.expected .negated = .established ∧
    art54SafetyRegulatorDetermination.expected .established = .negated ∧
    art54SafetyRegulatorDetermination.expected .undetermined = .undetermined := by decide

/-! ## 五、第54条义务违法的法律责任路径：本条例无独立罚则，第67条第1款转致须核双重前提 -/
/-- 第54条九项义务在本条例内均无独立罚则。经逐条核对原文：第七章第56—59条为监督管理与投诉、信用规定，不含罚则；
第八章第60条针对第46条，第61条、第64条针对第47条，第62条、第63条为吊销后资格限制与严重失信名单，
第65条针对不文明旅游行为，第66条针对拒绝、阻碍监督检查或隐瞒相关事实，第67条为转致与相对集中执法衔接；
第八章无任何条文直接引用第54条，故九项义务自身均无独立罚则。注：若具体越界等行为同时构成第46条等其他禁止情形（如依法禁止开展旅游活动的区域），则可能竞合第60条等本条例其他罚则，须在外部核定。 -/
@[legal_model] def art54IndependentPenalty? : LegalModel (HighRiskOperatingDuty → Bool) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "经营帆船、帆板、潜水、冲浪、水上摩托艇、沙滩车、直升机、滑翔机、热气球、跳伞、滑翔伞、动力伞、牵引伞、探险等高风险旅游项目，应当遵守以下规定："⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨tourismProvision 67 "1", "违反本条例的行为，本条例未设定处罚但有关法律、法规已有处罚规定的，从其规定。"⟩, .relatedProvision, "第67条第1款为转致条款，不新设本条例独立罚则。"⟩],
     conclusion := "逐条核对第七章与第八章：无任何条文直接引用第54条；第54条九项经营安全义务在本条例内均无独立罚则条文。",
     scopeNote := "仅核查本条例内部的独立罚则；有关法律、法规已有处罚规定的，依第67条第1款从其规定，不在本条例内设罚。", externalFacts := ["有关法律、法规是否已有处罚规定及其具体条文（外部核定）。"] },
   fun _ => false⟩
theorem art54_no_independent_penalty (duty : HighRiskOperatingDuty) : art54IndependentPenalty?.expected duty = false := rfl
/-- 第54条义务违背后可能对应的法律责任路径（按原文逐个枚举）。 -/
@[legal_model, legal_non_action] inductive Art54ConsequenceRoute where
  | art55RescueCost | art66InspectionObstruction | art67Referral
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def art54ConsequenceRoutes : LegalModel (List Art54ConsequenceRoute) :=
  ⟨{ source := ⟨tourismProvision 67 "1", "违反本条例的行为，本条例未设定处罚但有关法律、法规已有处罚规定的，从其规定。"⟩, methods := [.literal, .systematic],
     supporting :=
       [⟨⟨tourismProvision 55 "2", "违反前款规定，发生旅游意外事故，产生旅游事故救援费用的，旅游活动组织者、被救助人应当承担实际产生的救援费用。"⟩, .relatedProvision, "第55条第2款为特定区域组织高风险旅游活动的救援费用承担规则。"⟩,
        ⟨⟨tourismProvision 66 "1", "旅游经营者及其从业人员拒绝、阻碍旅游主管部门和有关部门依法实施的监督检查或者隐瞒相关事实的，由旅游主管部门或者其他有关部门责令改正；逾期未改正的，处五千元以上五万元以下罚款；情节严重的，由旅游主管部门吊销旅行社业务经营许可证；构成违反治安管理行为的，由公安机关依法给予治安管理处罚。"⟩, .relatedProvision, "第66条为拒绝、阻碍监督检查或者隐瞒相关事实的罚则，仅适用于该等行为。"⟩],
     conclusion := "第54条义务违背后可重点核查的候选条文路径包括：第55条第2款（在禁止通行、不具备通行条件或者景区未开放区域组织高风险活动的救援费用承担）、第66条（拒绝、阻碍监督检查或者隐瞒相关事实的处罚）、第67条第1款（本条例未设定处罚且有关法律、法规已有处罚规定的转致）；此清单不排除具体行为并存触发第46、60条等其他本条例罚则。",
     scopeNote := "各路径均以各自独立的行为要件为前提，并非第54条九项义务的当然罚则或穷尽清单；第55条第2款为费用承担而非行政处罚。旅行社在划定区域外组织活动若同时进入法律、法规明令禁止旅游的区域，可能同时满足第46、60条，此时不得直接落入第67条第1款转致。", externalFacts := ["违反第54条的具体行为是否另外符合第46、60条、第55条第2款、第66条或有关法律、法规的处罚要件（外部核定）。"] },
   [.art55RescueCost, .art66InspectionObstruction, .art67Referral]⟩
@[legal_model] def art54ConsequenceRoutesMapping : LegalModel.EnumerationMapping art54ConsequenceRoutes :=
  { entries := [("实际产生的救援费用", [.art55RescueCost]), ("逾期未改正", [.art66InspectionObstruction]), ("从其规定", [.art67Referral])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }
/-- 第67条第1款转致条件三态判定：违反第54条义务、本条例其他条文未就该行为设定处罚（如不构成第46/60条竞合），且有关法律、法规已有处罚规定时方成立；任一前提否定即否定，无否定而有待核时保持待定。 -/
@[legal_model] def art67ReferralApplies : LegalModel (HighRiskOperatingDuty → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 67 "1", "违反本条例的行为，本条例未设定处罚但有关法律、法规已有处罚规定的，从其规定。"⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨tourismProvision 54 "1", "经营帆船、帆板、潜水、冲浪、水上摩托艇、沙滩车、直升机、滑翔机、热气球、跳伞、滑翔伞、动力伞、牵引伞、探险等高风险旅游项目，应当遵守以下规定："⟩, .relatedProvision, "第54条自身无独立罚则，但具体行为可能竞合第46/60条等其他条款。"⟩],
     conclusion := "第67条第1款转致须同时满足三项三态前提：违反行为成立、本条例其他条文未就该行为设定处罚（`thisRegOtherwisePenalizes = .negated`）、有关法律、法规已有处罚规定（`externalLawPenalizes = .established`）；任一前提否定即否定，无否定但有未决时返回 `undetermined`。",
     scopeNote := "例如旅行社在划定区域外组织活动且该区域依法禁止开展旅游活动的，可能并存触发第46条、第60条，此时 `thisRegOtherwisePenalizes` 为 `established` 或 `undetermined`，不得当然转致第67条第1款；本模型不替代对第46/60条及外法具体条文的实质核定。",
     externalFacts := ["违反第54条的具体行为是否同时满足第46/60条等本条例其他罚则要件；有关法律、法规是否已有处罚规定（外部核定）。"] },
   fun _duty violated thisRegOtherwisePenalizes externalLawPenalizes =>
     violated.and (thisRegOtherwisePenalizes.not.and externalLawPenalizes)⟩
/-- 输出三元组：（转致路径, 第54条本身是否设独立罚款, 第54条本身是否设独立吊销许可）；仅当 `art67ReferralApplies` 成立时返回 `some (.art67Referral, false, false)`。 -/
@[legal_model] def art54ViolationConsequence? : LegalModel (HighRiskOperatingDuty → FactStatus → FactStatus → FactStatus → Option (Art54ConsequenceRoute × Bool × Bool)) :=
  ⟨{ source := ⟨tourismProvision 54 "1", "经营帆船、帆板、潜水、冲浪、水上摩托艇、沙滩车、直升机、滑翔机、热气球、跳伞、滑翔伞、动力伞、牵引伞、探险等高风险旅游项目，应当遵守以下规定："⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨tourismProvision 67 "1", "违反本条例的行为，本条例未设定处罚但有关法律、法规已有处罚规定的，从其规定。"⟩, .relatedProvision, "第67条第1款将本条例未设处罚且外法已有处罚规定的行为转致有关法律、法规。"⟩],
     conclusion := "仅在违反第54条义务、本条例其他条文未设处罚且有关法律、法规已有处罚规定三项前提均成立时，返回候选转致结果 `some (.art67Referral, false, false)`；否则返回 `none`（其中否定与待核状态由 `art67ReferralApplies` 严格区分）。",
     scopeNote := "第54条本身无独立罚款或吊销许可，但不排除并存触发第46/60条等本条例其他罚则；第55条第2款救援费用承担与第66条拒绝监督检查罚则须各自满足其行为要件，不因违反第54条自动触发。", externalFacts := ["违反第54条的具体行为是否另外符合第46/60条、第55条第2款、第66条或有关法律、法规的处罚要件（外部核定）。"] },
   fun duty violated thisRegOtherwisePenalizes externalLawPenalizes =>
     if art67ReferralApplies.expected duty violated thisRegOtherwisePenalizes externalLawPenalizes == .established then
       some (.art67Referral, false, false)
     else none⟩
theorem art54_obligation_violation_routes_to_art67_without_local_fine (duty : HighRiskOperatingDuty) :
    art67ReferralApplies.expected duty .established .negated .established = .established ∧
    art67ReferralApplies.expected duty .established .established .established = .negated ∧
    art67ReferralApplies.expected duty .established .negated .negated = .negated ∧
    art67ReferralApplies.expected duty .established .negated .undetermined = .undetermined ∧
    art67ReferralApplies.expected duty .established .undetermined .established = .undetermined ∧
    art54ViolationConsequence?.expected duty .established .negated .established = some (.art67Referral, false, false) ∧
    art54ViolationConsequence?.expected duty .established .established .established = none ∧
    art54ViolationConsequence?.expected duty .established .negated .negated = none ∧
    art54ViolationConsequence?.expected duty .established .negated .undetermined = none ∧
    art54ViolationConsequence?.expected duty .established .undetermined .established = none ∧
    art54ViolationConsequence?.expected duty .undetermined .negated .established = none ∧
    art54ViolationConsequence?.expected duty .negated .negated .established = none := by
  cases duty <;> decide
theorem art67_referral_established_iff (duty : HighRiskOperatingDuty) (v r e : FactStatus) :
    art67ReferralApplies.expected duty v r e = .established ↔
      v = .established ∧ r = .negated ∧ e = .established := by
  unfold art67ReferralApplies
  cases v <;> cases r <;> cases e <;> simp [FactStatus.and, FactStatus.not]
theorem art67_referral_negated_iff (duty : HighRiskOperatingDuty) (v r e : FactStatus) :
    art67ReferralApplies.expected duty v r e = .negated ↔
      v = .negated ∨ r = .established ∨ e = .negated := by
  unfold art67ReferralApplies
  cases v <;> cases r <;> cases e <;> simp [FactStatus.and, FactStatus.not]
theorem art67_referral_undetermined_iff (duty : HighRiskOperatingDuty) (v r e : FactStatus) :
    art67ReferralApplies.expected duty v r e = .undetermined ↔
      (v ≠ .negated ∧ r ≠ .established ∧ e ≠ .negated) ∧
      (v = .undetermined ∨ r = .undetermined ∨ e = .undetermined) := by
  unfold art67ReferralApplies
  cases v <;> cases r <;> cases e <;> simp [FactStatus.and, FactStatus.not]
theorem art54_final_consequence_iff (duty : HighRiskOperatingDuty) (v r e : FactStatus) :
    art54ViolationConsequence?.expected duty v r e = some (.art67Referral, false, false) ↔
      v = .established ∧ r = .negated ∧ e = .established := by
  unfold art54ViolationConsequence? art67ReferralApplies
  cases v <;> cases r <;> cases e <;> simp [FactStatus.and, FactStatus.not]
theorem art54_final_consequence_none_iff (duty : HighRiskOperatingDuty) (v r e : FactStatus) :
    art54ViolationConsequence?.expected duty v r e = none ↔
      ¬ (v = .established ∧ r = .negated ∧ e = .established) := by
  unfold art54ViolationConsequence? art67ReferralApplies
  cases v <;> cases r <;> cases e <;> simp [FactStatus.and, FactStatus.not]
/-- 第55条第2款：`false` 代表旅游活动组织者，`true` 代表被救助人；两者均承担实际产生的救援费用。 -/
@[legal_model] def art55RescueCostLiability : LegalModel (FactStatus → FactStatus → FactStatus → Bool → FactStatus) :=
  ⟨{ source := ⟨tourismProvision 55 "2", "违反前款规定，发生旅游意外事故，产生旅游事故救援费用的，旅游活动组织者、被救助人应当承担实际产生的救援费用。"⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨tourismProvision 55 "1", "在禁止通行、不具备通行条件或者景区未开放的区域，旅行社等单位或者旅游者不得违反规定组织登山、穿越等风险性较高的旅游活动。"⟩, .relatedProvision, "第55条第2款以“违反前款规定”为前提，即违反第1款在禁止通行、不具备通行条件或者景区未开放区域组织高风险旅游活动。"⟩],
     conclusion := "违反第55条第1款组织高风险旅游活动，发生旅游意外事故并产生旅游事故救援费用的，旅游活动组织者与被救助人均应当承担实际产生的救援费用；前提任一否定即否定，未决则待定。",
     scopeNote := "第2款为法定费用承担规则而非行政处罚；实际救援费用数额与合理必要性由外部核定。", externalFacts := ["是否违反第55条第1款、是否发生旅游意外事故、是否产生救援费用及费用数额与合理必要性（外部核定）。"] },
   fun violation accident rescueCost _bearer => violation.and (accident.and rescueCost)⟩
theorem art55_rescue_cost_exact (v a c : FactStatus) (bearer : Bool) :
    art55RescueCostLiability.expected v a c bearer = v.and (a.and c) := rfl
theorem art55_rescue_cost_established_iff (v a c : FactStatus) (bearer : Bool) :
    art55RescueCostLiability.expected v a c bearer = .established ↔
      v = .established ∧ a = .established ∧ c = .established := by
  unfold art55RescueCostLiability
  cases v <;> cases a <;> cases c <;> simp [FactStatus.and]
theorem art55_rescue_cost_negated_iff (v a c : FactStatus) (bearer : Bool) :
    art55RescueCostLiability.expected v a c bearer = .negated ↔
      v = .negated ∨ a = .negated ∨ c = .negated := by
  unfold art55RescueCostLiability
  cases v <;> cases a <;> cases c <;> simp [FactStatus.and]
theorem art55_rescue_cost_undetermined_iff (v a c : FactStatus) (bearer : Bool) :
    art55RescueCostLiability.expected v a c bearer = .undetermined ↔
      (v ≠ .negated ∧ a ≠ .negated ∧ c ≠ .negated) ∧
      (v = .undetermined ∨ a = .undetermined ∨ c = .undetermined) := by
  unfold art55RescueCostLiability
  cases v <;> cases a <;> cases c <;> simp [FactStatus.and]
theorem art55_rescue_cost_both_bearers :
    art55RescueCostLiability.expected .established .established .established false = .established ∧
    art55RescueCostLiability.expected .established .established .established true = .established ∧
    art55RescueCostLiability.expected .established .established .negated false = .negated ∧
    art55RescueCostLiability.expected .established .established .negated true = .negated ∧
    art55RescueCostLiability.expected .established .established .undetermined false = .undetermined ∧
    art55RescueCostLiability.expected .established .established .undetermined true = .undetermined ∧
    art55RescueCostLiability.expected .negated .established .established false = .negated ∧
    art55RescueCostLiability.expected .established .undetermined .established true = .undetermined := by decide

/-! ### 第66条：拒绝、阻碍监督检查或者隐瞒相关事实 -/
@[legal_auxiliary "第66条违法行为主体类别，区分旅行社、其他旅游经营者与从业人员"]
inductive Art66Subject where
  | travelAgency | otherTourismOperator | practitioner
  deriving DecidableEq, Repr, Inhabited
@[legal_auxiliary "第66条阻碍监督检查处罚三态输出结构，分别保留责令改正、罚款与吊销旅行社许可证的未决状态"]
structure Art66Disposition where
  orderRectification : Bool
  fineStatus : FactStatus
  fineMinFen : Option Nat
  fineMaxFen : Option Nat
  revokeTravelAgencyLicense : FactStatus
  deriving DecidableEq, Repr
/-- 输出 `Art66Disposition`：确认阻碍检查时保留责令改正，罚款与吊销旅行社业务经营许可证分别保持三态 `FactStatus`（未决不坍缩为否定）。 -/
@[legal_model] def art66InspectionObstruction? :
    LegalModel (Art66Subject → FactStatus → FactStatus → FactStatus → Option Art66Disposition) :=
  ⟨{ source := ⟨tourismProvision 66 "1", "旅游经营者及其从业人员拒绝、阻碍旅游主管部门和有关部门依法实施的监督检查或者隐瞒相关事实的，由旅游主管部门或者其他有关部门责令改正；逾期未改正的，处五千元以上五万元以下罚款；情节严重的，由旅游主管部门吊销旅行社业务经营许可证；构成违反治安管理行为的，由公安机关依法给予治安管理处罚。"⟩, methods := [.literal],
     conclusion := "旅游经营者及其从业人员拒绝、阻碍监督检查或者隐瞒相关事实的，责令改正；逾期未改正的，处五千元以上五万元以下罚款（500,000—5,000,000 分），未核定时保持 `undetermined` 且金额栏返回 `none`；情节严重的，吊销旅行社业务经营许可证，该吊销仅对旅行社主体适用（非旅行社恒为 `negated`，旅行社在情节严重未核定时保持 `undetermined`）；构成违反治安管理行为的另行给予治安管理处罚。",
     scopeNote := "吊销旅行社业务经营许可证仅对旅行社适用，其他旅游经营者与从业人员无该证可吊销；治安管理处罚依《中华人民共和国治安管理处罚法》外部衔接；“逾期未改正”与“情节严重”未核定时保留 `undetermined`，不与明确否定混同。", externalFacts := ["是否“逾期未改正”、是否“情节严重”、是否构成违反治安管理行为及具体治安处罚（外部核定）。"] },
   fun subject obstructed overdue serious =>
     if obstructed == .established then
       let fineMin := match overdue with
         | .established => some 500_000
         | .negated => some 0
         | .undetermined => none
       let fineMax := match overdue with
         | .established => some 5_000_000
         | .negated => some 0
         | .undetermined => none
       let revoke := if subject == .travelAgency then serious else .negated
       some ⟨true, overdue, fineMin, fineMax, revoke⟩
     else none⟩
theorem art66_subject_distinction_and_fine_band :
    art66InspectionObstruction?.expected .travelAgency .established .established .established =
      some ⟨true, .established, some 500_000, some 5_000_000, .established⟩ ∧
    art66InspectionObstruction?.expected .practitioner .established .established .established =
      some ⟨true, .established, some 500_000, some 5_000_000, .negated⟩ ∧
    art66InspectionObstruction?.expected .otherTourismOperator .established .established .established =
      some ⟨true, .established, some 500_000, some 5_000_000, .negated⟩ ∧
    art66InspectionObstruction?.expected .travelAgency .established .negated .established =
      some ⟨true, .negated, some 0, some 0, .established⟩ ∧
    art66InspectionObstruction?.expected .travelAgency .negated .established .established = none := by
  decide
theorem art66_undetermined_distinct_from_negated :
    art66InspectionObstruction?.expected .travelAgency .established .undetermined .undetermined =
      some ⟨true, .undetermined, none, none, .undetermined⟩ ∧
    art66InspectionObstruction?.expected .travelAgency .established .negated .negated =
      some ⟨true, .negated, some 0, some 0, .negated⟩ ∧
    art66InspectionObstruction?.expected .travelAgency .established .undetermined .undetermined ≠
      art66InspectionObstruction?.expected .travelAgency .established .negated .negated ∧
    art66InspectionObstruction?.expected .travelAgency .established .undetermined .established =
      some ⟨true, .undetermined, none, none, .established⟩ ∧
    art66InspectionObstruction?.expected .travelAgency .established .established .undetermined =
      some ⟨true, .established, some 500_000, some 5_000_000, .undetermined⟩ ∧
    art66InspectionObstruction?.expected .travelAgency .established .negated .undetermined =
      some ⟨true, .negated, some 0, some 0, .undetermined⟩ ∧
    art66InspectionObstruction?.expected .practitioner .established .undetermined .undetermined =
      some ⟨true, .undetermined, none, none, .negated⟩ := by
  decide

theorem art66_all_subjects_exact (subject : Art66Subject) (overdue serious : FactStatus) :
    art66InspectionObstruction?.expected subject .established overdue serious =
      some ⟨true, overdue,
        (match overdue with | .established => some 500_000 | .negated => some 0 | .undetermined => none),
        (match overdue with | .established => some 5_000_000 | .negated => some 0 | .undetermined => none),
        (if subject == .travelAgency then serious else .negated)⟩ := by
  cases subject <;> cases overdue <;> cases serious <;> rfl

/-! ## 六、第65条罚款、第62条五年资格限制与第68条施行边界 -/
/-- 第65条输出四元组：（罚款下限分, 罚款上限分, 是否可罚款, 是否可实施不文明行为记录管理）。 -/
@[legal_model] def art65UncivilPenalty? : LegalModel (Bool → Bool → Bool → Option (Nat × Nat × Bool × Bool)) :=
  ⟨{ source := ⟨tourismProvision 65 "1", "旅游者和旅游从业人员存在不文明旅游行为，并造成严重社会不良影响的，旅游主管部门或者其他有关部门可以采取必要的劝阻、制止措施，实施旅游不文明行为记录管理，并可以处一千元以上一万元以下罚款。"⟩, methods := [.literal],
     conclusion := "旅游者或旅游从业人员存在不文明旅游行为并造成严重社会不良影响的，可以采取必要的劝阻、制止措施，实施旅游不文明行为记录管理，并可以处一千元以上一万元以下罚款（100,000—1,000,000 分）。",
     scopeNote := "三要件（主体适格、不文明旅游行为、严重社会不良影响）缺一即不适用；“可以处”为裁量罚，一千元与一万元的“以上”“以下”均含本数；“不文明旅游行为”“严重社会不良影响”原文未界定，由外部核定。", externalFacts := ["是否存在不文明旅游行为及是否造成严重社会不良影响（外部核定）。"] },
   fun eligible uncivil seriousImpact =>
     if eligible && uncivil && seriousImpact then some (100_000, 1_000_000, true, true) else none⟩
theorem art65_fine_band_and_trigger :
    art65UncivilPenalty?.expected true true true = some (100_000, 1_000_000, true, true) ∧
    art65UncivilPenalty?.expected true true false = none ∧ art65UncivilPenalty?.expected false true true = none ∧
    art65UncivilPenalty?.expected true false true = none := by decide
@[legal_model, legal_non_action] inductive Art62RevocationTarget where
  | travelAgencyLicense | tourGuideCertificate
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def art62RevocationTargets : LegalModel (List Art62RevocationTarget) :=
  ⟨{ source := ⟨tourismProvision 62 "1", "违反本条例规定被吊销旅行社业务经营许可证的旅行社，其法定代表人、主要负责人、控股股东、实际控制人自处罚之日起五年内不得从事旅行社经营管理及相关业务。"⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨tourismProvision 62 "2", "违反本条例规定被吊销导游证的导游，自处罚之日起五年内，不得重新申请导游证或者从事导游业务。"⟩, .relatedProvision, "第2款规定被吊销导游证的导游同样适用自处罚之日起五年内不得重新申请导游证或者从事导游业务的限制。"⟩],
     conclusion := "第62条对旅行社被吊销旅行社业务经营许可证后的法定代表人、主要负责人、控股股东、实际控制人，以及被吊销导游证的导游，均设自处罚之日起五年内不得从事相关业务的资格限制。",
     scopeNote := "仅识别两类吊销对象；具体责任人员范围与起算处罚决定由有关机关作出，属外部事实。", externalFacts := ["具体责任人员范围及处罚决定日期（外部核定）。"] },
   [.travelAgencyLicense, .tourGuideCertificate]⟩
@[legal_model] def art62RevocationTargetsMapping : LegalModel.EnumerationMapping art62RevocationTargets :=
  { entries := [("旅行社业务经营许可证", [.travelAgencyLicense]), ("被吊销导游证", [.tourGuideCertificate])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }
/-- 第62条资格限制期限按整年建模：两类吊销对象均为 5 个整年。 -/
@[legal_model] def art62BarYears : LegalModel (Art62RevocationTarget → Nat) :=
  ⟨{ source := ⟨tourismProvision 62 "1", "违反本条例规定被吊销旅行社业务经营许可证的旅行社，其法定代表人、主要负责人、控股股东、实际控制人自处罚之日起五年内不得从事旅行社经营管理及相关业务。"⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨tourismProvision 62 "2", "违反本条例规定被吊销导游证的导游，自处罚之日起五年内，不得重新申请导游证或者从事导游业务。"⟩, .relatedProvision, "第2款亦为五年整年限制。"⟩],
     conclusion := "第62条第1款、第2款均规定自处罚之日起五年为禁止从业或重新申请期间，按整年 5 建模，不折算为日数。",
     scopeNote := "“五年”为整年期间；期间届满日及是否含处罚当日留待复核。" },
   fun _ => 5⟩
@[legal_model] def art62DisqualificationEnd? : LegalModel (Art62RevocationTarget → Ymd → Option Ymd) :=
  ⟨{ source := ⟨tourismProvision 62 "1", "违反本条例规定被吊销旅行社业务经营许可证的旅行社，其法定代表人、主要负责人、控股股东、实际控制人自处罚之日起五年内不得从事旅行社经营管理及相关业务。"⟩, methods := [.literal],
     conclusion := "自处罚之日起加五个整年得到资格限制届满日；处罚日为无效公历日时 fail-closed 返回 none。",
     scopeNote := "以处罚日为起算日按整年加 5，闰日在目标年份按当月最后一日钳制；“五年内”是否包含处罚当日及届满日当日留待复核。", externalFacts := ["处罚决定日期（外部核定）。"] },
   fun target d => d.addYearsClamped? (art62BarYears.expected target)⟩
theorem art62_five_whole_years_and_end_dates :
    (∀ t : Art62RevocationTarget, art62BarYears.expected t = 5) ∧
    art62DisqualificationEnd?.expected .travelAgencyLicense ⟨2026, 1, 15⟩ = some ⟨2031, 1, 15⟩ ∧
    art62DisqualificationEnd?.expected .tourGuideCertificate ⟨2024, 2, 29⟩ = some ⟨2029, 2, 28⟩ ∧
    art62DisqualificationEnd?.expected .travelAgencyLicense ⟨2026, 2, 30⟩ = none := by
  refine ⟨?_, by decide, by decide, by decide⟩
  intro t; cases t <;> rfl
@[legal_auxiliary "第68条施行日期常量（2025年12月1日）"]
private def art68EffectiveDate : Ymd := ⟨2025, 12, 1⟩
/-- 第68条：2025-12-01 起本条例施行并同时废止《海南省旅游条例》；此前仅表明本条例尚未施行，不由单个布尔值推定任意早年均适用原条例。 -/
@[legal_model] def art68RegimeInForce : LegalModel (Ymd → Bool) :=
  ⟨{ source := ⟨tourismProvision 68 "1", "本条例自2025年12月1日起施行。《海南省旅游条例》同时废止。"⟩, methods := [.literal],
     conclusion := "自2025年12月1日起《海南自由贸易港旅游条例》施行，《海南省旅游条例》同时废止；2025年11月30日及以前本条例尚未施行；无效日期返回 false。",
     scopeNote := "仅刻画本条例是否已至施行日，不单独推定施行前任意早年均适用原《海南省旅游条例》，亦不处理溯及力与既得权利保护。" },
   fun d => d.valid && art68EffectiveDate.le d⟩
theorem art68_boundary_nov30_old_dec1_new :
    art68RegimeInForce.expected ⟨2025, 11, 30⟩ = false ∧ art68RegimeInForce.expected ⟨2025, 12, 1⟩ = true ∧
    art68RegimeInForce.expected ⟨2025, 12, 2⟩ = true ∧ art68RegimeInForce.expected ⟨2025, 13, 1⟩ = false := by decide

/-! ## 七、上位法点对点桥接：《立法法》第84条第3款与地方性法规处罚权限 -/
@[legal_auxiliary "第65、66条罚款与吊销旅行社业务经营许可证桥接核验用的地方性法规处罚上位法框架常量"]
private def hainanFtpTourismUpper : UpperPenaltyFrame :=
  { upperAlreadyPrescribes := false, allowedKinds := [], upperFineMinFen := 0, upperFineMaxFen := 0, ruleFineCapFen := none }
/-- 桥接定理 1：作为海南省人大常委会制定的海南自由贸易港法规，具有法律规定授权且仅在海南自由贸易港范围内实施时，
符合《立法法》第84条第3款特殊授权要件；欠缺法律规定授权则不成立。 -/
theorem hainan_ftp_tourism_art84_authorization_bridge :
    let authFacts : Art84AuthorizedRegFacts :=
      { kind := .hainanFreeTradePort, hasNpcAuthorizationDecision := .negated, hasNpcscAuthorizationDecision := .negated,
        hasStatutoryAuthorization := .established, appliedOnlyInDesignatedZone := .established }
    art84SpecialAuthorizedRegValid.expected authFacts = .established ∧
    art84SpecialAuthorizedRegValid.expected { authFacts with hasStatutoryAuthorization := .negated } = .negated ∧
    art68RegimeInForce.expected art68EffectiveDate = true := by decide
/-- 桥接定理 2：第65条罚款（1千–1万元）、第66条罚款（5千–5万元）及吊销旅行社业务经营许可证（`.revokeOtherPermit`），
在已履行补充设定程序的条件下，经 `checkPenaltyClause .provincialLocalRegulation` 核验不触发任何越权瑕疵。 -/
theorem art65_art66_penalty_clauses_no_ultra_vires :
    art65UncivilPenalty?.expected true true true = some (100_000, 1_000_000, true, true) ∧
    checkPenaltyClause .provincialLocalRegulation hainanFtpTourismUpper
      { kind := .fine, behaviorWithinUpper := true, localFineMinFen := 100_000, localFineMaxFen := 1_000_000, supplementalProcedureOk := true } = [] ∧
    checkPenaltyClause .provincialLocalRegulation hainanFtpTourismUpper
      { kind := .fine, behaviorWithinUpper := true, localFineMinFen := 500_000, localFineMaxFen := 5_000_000, supplementalProcedureOk := true } = [] ∧
    checkPenaltyClause .provincialLocalRegulation hainanFtpTourismUpper
      { kind := .revokeOtherPermit, behaviorWithinUpper := true, localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true } = [] ∧
    art66InspectionObstruction?.expected .travelAgency .established .established .established =
      some ⟨true, .established, some 500_000, some 5_000_000, .established⟩ := by decide
/-- 桥接定理 3：地方性法规不得设定吊销营业执照；以第66条处罚幅度参数构造的吊销营业执照条款被
`checkPenaltyClause .provincialLocalRegulation` 检出 `prohibitedLocalPenaltyKind`，而吊销旅行社业务经营许可证（`.revokeOtherPermit`）合法。 -/
theorem local_regulation_cannot_set_business_license_revocation :
    checkPenaltyClause .provincialLocalRegulation hainanFtpTourismUpper
      { kind := .revokeBusinessLicense, behaviorWithinUpper := true, localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true } = [.prohibitedLocalPenaltyKind] ∧
    localRegPenaltyKindAllowed .revokeBusinessLicense = false ∧
    art66InspectionObstruction?.expected .travelAgency .established .established .established =
      some ⟨true, .established, some 500_000, some 5_000_000, .established⟩ := by decide
end CnLaw.Semantics.Administrative.HainanFtp.TourismRegulation
