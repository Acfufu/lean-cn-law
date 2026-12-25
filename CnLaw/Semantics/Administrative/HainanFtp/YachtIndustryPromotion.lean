import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Fault
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation
/-! # 《海南自由贸易港游艇产业促进条例》游艇范围、登记航行、租赁监管与法律责任
依据海南省人民代表大会常务委员会公告第 116 号公布、2022 年 3 月 25 日通过、自 2022 年 7 月 1 日起施行的《海南自由贸易港游艇产业促进条例》建模（法源键 `hainan_ftp_yacht_industry_2022`，版本字样 `2022-07-01`）。金额一律换算为人民币整数分（`Nat`）。 -/
namespace CnLaw.Semantics.Administrative.HainanFtp.YachtIndustryPromotion
open CnLaw
open CnLaw.LawSource
open CnLaw.Organization
open CnLaw.Interpretation
open CnLaw.TimePeriod
open CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
open CnLaw.Semantics.AdministrativePenalty
open CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation
@[legal_auxiliary "地方性法规《海南自由贸易港游艇产业促进条例》（2022-07-01施行）待登记法源构造辅助"]
private def yachtProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_yacht_industry_2022" "海南自由贸易港游艇产业促进条例", "2022-07-01", .ordinary article, paragraph⟩
/-! ## 一、第2条、第55条第1项：游艇范围与法定排除 -/
@[legal_model, legal_non_action] inductive YachtExclusion where
  | militaryVessel | fisheryVessel | sportsBoat | ordinaryPassengerShip
  | motorboat | kayak | assaultBoat | nonMechanicallyPoweredSailboat | vesselUnderFiveMetres
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def art2Art55ExclusionList : LegalModel (List YachtExclusion) :=
  ⟨{ source := ⟨yachtProvision 55 "1", "（一）“游艇”是指用于游览观光、休闲娱乐、商务等活动且具备机械推进动力装置的船舶（含具有机械辅助动力的帆艇），不包括普通客船、摩托艇、皮划艇、冲锋舟、无机械动力帆船以及长度小于五米船艇等船舶。"⟩,
     supporting := [⟨⟨yachtProvision 2 "1", "海南自由贸易港内游艇产业发展及相关活动适用本条例。军事船舶、渔业船舶和体育运动船艇除外。"⟩, .relatedProvision, "第2条除外军事船舶、渔业船舶和体育运动船艇。"⟩],
     methods := [.literal, .systematic], conclusion := "第55条第1项以机械推进动力装置界定游艇并排除六类船舶；第2条另行排除军事、渔业和体育运动船艇。", scopeNote := "排除类别由外部事实核定；第55条第1项“等船舶”不扩张至未列明且不符合定义要件的船舶。" },
   [.militaryVessel, .fisheryVessel, .sportsBoat, .ordinaryPassengerShip, .motorboat, .kayak, .assaultBoat, .nonMechanicallyPoweredSailboat, .vesselUnderFiveMetres]⟩
@[legal_model] def art2Art55ExclusionMapping : LegalModel.EnumerationMapping art2Art55ExclusionList :=
  { entries := [("军事船舶", [.militaryVessel]), ("渔业船舶", [.fisheryVessel]), ("体育运动船艇", [.sportsBoat]), ("普通客船", [.ordinaryPassengerShip]), ("摩托艇、皮划艇、冲锋舟", [.motorboat, .kayak, .assaultBoat]), ("无机械动力帆船", [.nonMechanicallyPoweredSailboat]), ("长度小于五米船艇", [.vesselUnderFiveMetres])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }
@[legal_model] def art2Art55YachtScope :
    LegalModel (FactStatus → FactStatus → (YachtExclusion → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := art2Art55ExclusionList.reading.source, supporting := art2Art55ExclusionList.reading.supporting, methods := [.literal, .systematic],
     conclusion := "用于游览观光、休闲娱乐、商务等规定用途，具备机械推进动力装置，且全部九类列举排除情形及“等船舶”未列明排除情形均不成立的，属于本条例所称游艇；任一排除成立或用途、动力不成立即否定，无否定但存在未决要件时保持待定。",
     scopeNote := "用途（`eligiblePurpose`）、机械推进动力装置（`powered`）、九类列举排除项（`excluded`）及“等船舶”未列明排除事实（`otherExclusion`）均作为三态 `FactStatus` 外部事实输入。" },
   fun eligiblePurpose powered excluded otherExclusion =>
     eligiblePurpose.and (powered.and
       ((FactStatus.all (art2Art55ExclusionList.expected.map (fun k => (excluded k).not))).and otherExclusion.not))⟩
theorem art2_any_exclusion_established_negates (purpose power otherEx : FactStatus) (e : YachtExclusion) :
    art2Art55YachtScope.expected purpose power (fun k => if k = e then .established else .negated) otherEx = .negated := by
  cases e <;> cases purpose <;> cases power <;> cases otherEx <;> decide
theorem art2_exclusion_undetermined_stays_pending (e : YachtExclusion) :
    art2Art55YachtScope.expected .established .established (fun k => if k = e then .undetermined else .negated) .negated = .undetermined := by
  cases e <;> decide
theorem art2_no_exclusion_power_boundary :
    art2Art55YachtScope.expected .established .established (fun _ => .negated) .negated = .established ∧
    art2Art55YachtScope.expected .negated .established (fun _ => .negated) .negated = .negated ∧
    art2Art55YachtScope.expected .undetermined .established (fun _ => .negated) .negated = .undetermined ∧
    art2Art55YachtScope.expected .established .negated (fun _ => .negated) .negated = .negated ∧
    art2Art55YachtScope.expected .established .undetermined (fun _ => .negated) .negated = .undetermined ∧
    art2Art55YachtScope.expected .established .established (fun _ => .negated) .established = .negated ∧
    art2Art55YachtScope.expected .established .established (fun _ => .negated) .undetermined = .undetermined := by decide
theorem art2_yacht_scope_established_iff
    (purpose power otherEx : FactStatus) (excluded : YachtExclusion → FactStatus) :
    art2Art55YachtScope.expected purpose power excluded otherEx = .established ↔
      purpose = .established ∧ power = .established ∧
      (∀ k : YachtExclusion, excluded k = .negated) ∧ otherEx = .negated := by
  unfold art2Art55YachtScope art2Art55ExclusionList
  constructor
  · intro h
    have h1 := (FactStatus.and_eq_established_iff _ _).mp h
    have h2 := (FactStatus.and_eq_established_iff _ _).mp h1.2
    have h3 := (FactStatus.and_eq_established_iff _ _).mp h2.2
    refine ⟨h1.1, h2.1, ?_, ?_⟩
    · intro k
      have hList := h3.1
      simp only [List.map, FactStatus.all, FactStatus.and_eq_established_iff] at hList
      rcases hList with ⟨h1', h2', h3', h4', h5', h6', h7', h8', h9', _⟩
      cases k <;>
        first
        | (cases hEx : excluded .militaryVessel <;> simp [hEx, FactStatus.not] at h1'; rfl)
        | (cases hEx : excluded .fisheryVessel <;> simp [hEx, FactStatus.not] at h2'; rfl)
        | (cases hEx : excluded .sportsBoat <;> simp [hEx, FactStatus.not] at h3'; rfl)
        | (cases hEx : excluded .ordinaryPassengerShip <;> simp [hEx, FactStatus.not] at h4'; rfl)
        | (cases hEx : excluded .motorboat <;> simp [hEx, FactStatus.not] at h5'; rfl)
        | (cases hEx : excluded .kayak <;> simp [hEx, FactStatus.not] at h6'; rfl)
        | (cases hEx : excluded .assaultBoat <;> simp [hEx, FactStatus.not] at h7'; rfl)
        | (cases hEx : excluded .nonMechanicallyPoweredSailboat <;> simp [hEx, FactStatus.not] at h8'; rfl)
        | (cases hEx : excluded .vesselUnderFiveMetres <;> simp [hEx, FactStatus.not] at h9'; rfl)
    · cases otherEx <;> simp_all [FactStatus.not]
  · rintro ⟨hp, hpw, hex, ho⟩
    simp [hp, hpw, ho,
      hex .militaryVessel, hex .fisheryVessel, hex .sportsBoat, hex .ordinaryPassengerShip,
      hex .motorboat, hex .kayak, hex .assaultBoat, hex .nonMechanicallyPoweredSailboat,
      hex .vesselUnderFiveMetres, FactStatus.all, FactStatus.not, FactStatus.and]
/-! ## 二、第22条、第24条、第25条、第26条：登记资格、船龄、操作人员与定额 -/
@[legal_model] def art22RegistrationEligibility :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 22 "1", "中国公民、法人和组织以及在海南工作并取得居留许可证的境外人员所有的游艇，可以在海南自由贸易港申请办理游艇登记。"⟩,
     methods := [.literal, .systematic], conclusion := "中国公民、法人和组织，或在海南工作并取得居留许可证的境外人员所有的游艇，可以申请办理游艇登记。", scopeNote := "境外人员须同时满足在海南工作与取得居留许可证两项要件；登记尚须符合第22条第2款规范标准。" },
   fun ownsYacht chineseSubject overseasWorkingInHainan hasResidencePermit =>
     ownsYacht.and (chineseSubject.or (overseasWorkingInHainan.and hasResidencePermit))⟩
theorem art22_registration_eligibility_boundary :
    art22RegistrationEligibility.expected .established .established .negated .negated = .established ∧
    art22RegistrationEligibility.expected .established .negated .established .established = .established ∧
    art22RegistrationEligibility.expected .established .negated .established .undetermined = .undetermined ∧
    art22RegistrationEligibility.expected .established .negated .negated .negated = .negated := by decide
@[legal_model] def art24AgeRelaxation : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨yachtProvision 24 "1", "从境外购买或者通过其他合法途径取得且拟申请办理登记的游艇，船龄可以放宽至五年。"⟩,
     methods := [.literal], conclusion := "拟申请办理登记的游艇，船龄可以放宽至五年（含本数）；超过五年的不适用放宽上限。", scopeNote := "仅以整年 Nat 判断船龄是否在五年放宽上限内；原文未规定基准船龄，故不设基准船龄比较。" },
   fun ageYears => decide (ageYears ≤ 5)⟩
theorem art24_age_relaxation_iff (ageYears : Nat) :
    art24AgeRelaxation.expected ageYears = true ↔ ageYears ≤ 5 := by
  simp [art24AgeRelaxation]
theorem art24_age_boundary :
    art24AgeRelaxation.expected 0 = true ∧ art24AgeRelaxation.expected 4 = true ∧
    art24AgeRelaxation.expected 5 = true ∧ art24AgeRelaxation.expected 6 = false := by decide
@[legal_model] def art25LeasingOperatorQualification : LegalModel (Nat → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 25 "2", "租赁游艇的操作人员除持有海事管理机构签发的游艇操作人员适任证书外，还应当参加海南海事管理机构要求的相应特殊培训，且年龄不得超过六十五周岁。"⟩,
     methods := [.literal], conclusion := "租赁游艇操作人员须参加相应特殊培训且年龄不超过六十五周岁（含六十五周岁）。", scopeNote := "持有适任证书为前提条件；本模型聚焦第2款叠加的特殊培训与年龄上限。" },
   fun ageYears specialTraining => specialTraining.and (FactStatus.ofBool (decide (ageYears ≤ 65)))⟩
theorem art25_leasing_operator_age_boundary :
    art25LeasingOperatorQualification.expected 65 .established = .established ∧
    art25LeasingOperatorQualification.expected 66 .established = .negated ∧
    art25LeasingOperatorQualification.expected 40 .undetermined = .undetermined ∧
    art25LeasingOperatorQualification.expected 66 .undetermined = .negated := by decide
@[legal_model] def art25CertificateReplacement : LegalModel (Bool → Bool) :=
  ⟨{ source := ⟨yachtProvision 25 "3", "持有海事管理机构认可的国家或者地区游艇操作人员证书的，可直接向海事管理机构申请换发核定期限的游艇操作人员适任证书；在规定水域短期内驾驶游艇的，依照有关规定，无需换证。"⟩,
     methods := [.literal], conclusion := "持有认可的国家或者地区游艇操作人员证书的，可直接申请换发核定期限的适任证书。", scopeNote := "仅判断“可直接申请换发”资格；换发审查与核定期限仍由海事管理机构依法办理。" },
   fun recognizedCert => recognizedCert⟩
@[legal_model] def art25ShortTermNoReplacement : LegalModel (Bool → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 25 "3", "持有海事管理机构认可的国家或者地区游艇操作人员证书的，可直接向海事管理机构申请换发核定期限的游艇操作人员适任证书；在规定水域短期内驾驶游艇的，依照有关规定，无需换证。"⟩,
     methods := [.literal, .systematic], conclusion := "在规定水域短期驾驶游艇且短期事实成立时，仍须先核验其他“有关规定”配套适用条件后方可免换证；不在规定水域即不适用；短期未决时待定。", scopeNote := "“短期”及“依照有关规定”的配套适用主体与条件未在本条封闭界定，均须在外部核定；不推定免换证当然成立。" },
   fun inPrescribedWaters shortTerm => if !inPrescribedWaters then .negated else shortTerm⟩
theorem art25_certificate_route_boundary :
    art25CertificateReplacement.expected true = true ∧ art25CertificateReplacement.expected false = false ∧
    art25ShortTermNoReplacement.expected true .established = .established ∧
    art25ShortTermNoReplacement.expected true .undetermined = .undetermined ∧
    art25ShortTermNoReplacement.expected false .established = .negated := by decide
@[legal_model] def art26PassengerShipRegimeRequired : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨yachtProvision 26 "2", "超过二十九人乘员定额限制的游艇，按照国家有关客船的规定管理。"⟩,
     supporting := [⟨⟨yachtProvision 26 "1", "游艇应当按适航证书或者适航性证明文件确定乘员人数。核定的乘员定额数可以放宽至二十九人。"⟩, .relatedProvision, "第1款规定乘员定额可以放宽至二十九人。"⟩],
     methods := [.literal, .systematic], conclusion := "乘员定额不超过二十九人的可按放宽限额核定；超过二十九人的，按国家有关客船的规定管理。", scopeNote := "“超过”为严格大于二十九人；客船具体管理规则不在本条例内。" },
   fun approvedCapacity => decide (29 < approvedCapacity)⟩
theorem art26_quota_boundary :
    art26PassengerShipRegimeRequired.expected 28 = false ∧
    art26PassengerShipRegimeRequired.expected 29 = false ∧
    art26PassengerShipRegimeRequired.expected 30 = true := by decide
/-! ## 三、第27条、第28条：实名制与航行规则 -/
@[legal_model] def art27RealNameCompliance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 27 "1", "游艇乘员实行实名制管理。游艇所有人、游艇俱乐部和游艇租赁业务经营人应当按照规定核实乘员身份、记录有关信息，并向有关部门报送信息。"⟩,
     methods := [.literal], conclusion := "游艇所有人、游艇俱乐部和游艇租赁业务经营人应核实乘员身份、记录有关信息并向有关部门报送信息。", scopeNote := "责任主体属于三类法定主体之一；核实、记录、报送三项义务均成立方为合规。" },
   fun responsibleSubject verifyPassengerIdentity recordPassengerInfo reportInfoToAuthorities =>
     FactStatus.all [responsibleSubject, verifyPassengerIdentity, recordPassengerInfo, reportInfoToAuthorities]⟩
theorem art27_real_name_compliance_iff (a b c d : FactStatus) :
    art27RealNameCompliance.expected a b c d = .established ↔
      a = .established ∧ b = .established ∧ c = .established ∧ d = .established := by
  simp [art27RealNameCompliance, FactStatus.all, FactStatus.and_eq_established_iff]
@[legal_model, legal_non_action] inductive Art28Rule where
  | keepCertificatesAndCrew | stayWithinPublishedWatersOrApprovedArea | notExceedApprovedCapacity
  | keepPositioningAndIdentificationOn | berthOrBoardAtDesignatedPlace | nightNavigationInQualifyingWaters
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def art28NavigationRules : LegalModel (List Art28Rule) :=
  ⟨{ source := ⟨yachtProvision 28 "1", "游艇停泊、航行期间，除应当遵守避碰规则和当地海事管理机构发布的特别航行规定外，还应当遵守下列规定：　　（一）持有船舶登记证书、游艇适航证书或者适航性证明文件以及必备的航行资料，配备持有合格有效证书的游艇操作人员；　　（二）不得超过公布的活动水域或者核定航区航行；　　（三）不得超过乘员定额载员；　　（四）航行期间，保持船舶定位和识别装置处于开启和可用状态；　　（五）在指定的码头或者水域停泊、上下人员；　　（六）具备夜航条件的游艇，应当在符合条件的水域内开展夜航活动，游艇所有人、游艇俱乐部或者游艇租赁业务经营人应当完善夜航管理制度和应急预案，加强夜间救援保障。"⟩,
     methods := [.literal], conclusion := "游艇停泊、航行应遵守避碰规则、特别航行规定及六项法定航行规则。", scopeNote := "六项规则并列；第（六）项另见夜航专项模型。" },
   [.keepCertificatesAndCrew, .stayWithinPublishedWatersOrApprovedArea, .notExceedApprovedCapacity, .keepPositioningAndIdentificationOn, .berthOrBoardAtDesignatedPlace, .nightNavigationInQualifyingWaters]⟩
@[legal_model] def art28NavigationRulesMapping : LegalModel.EnumerationMapping art28NavigationRules :=
  { entries := [("持有船舶登记证书", [.keepCertificatesAndCrew]), ("公布的活动水域", [.stayWithinPublishedWatersOrApprovedArea]), ("不得超过乘员定额载员", [.notExceedApprovedCapacity]), ("定位和识别装置", [.keepPositioningAndIdentificationOn]), ("指定的码头或者水域", [.berthOrBoardAtDesignatedPlace]), ("符合条件的水域内", [.nightNavigationInQualifyingWaters])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }
@[legal_model] def art28NavigationCompliance : LegalModel (FactStatus → (Art28Rule → FactStatus) → FactStatus) :=
  ⟨{ source := art28NavigationRules.reading.source, methods := [.literal, .systematic], conclusion := "遵守避碰规则与特别航行规定，并同时满足第28条六项航行规则，方为航行合规；任一规则否定即否定，未决则待定。", scopeNote := "避碰规则与当地特别航行规定作为外部 FactStatus 输入。" },
   fun baseline rule => baseline.and (FactStatus.all [rule .keepCertificatesAndCrew, rule .stayWithinPublishedWatersOrApprovedArea, rule .notExceedApprovedCapacity, rule .keepPositioningAndIdentificationOn, rule .berthOrBoardAtDesignatedPlace, rule .nightNavigationInQualifyingWaters])⟩
theorem art28_navigation_compliance_iff (baseline : FactStatus) (rule : Art28Rule → FactStatus) :
    art28NavigationCompliance.expected baseline rule = .established ↔
      baseline = .established ∧ rule .keepCertificatesAndCrew = .established ∧
      rule .stayWithinPublishedWatersOrApprovedArea = .established ∧
      rule .notExceedApprovedCapacity = .established ∧
      rule .keepPositioningAndIdentificationOn = .established ∧
      rule .berthOrBoardAtDesignatedPlace = .established ∧
      rule .nightNavigationInQualifyingWaters = .established := by
  simp [art28NavigationCompliance, FactStatus.all, FactStatus.and_eq_established_iff]
@[legal_model] def art28NightNavigation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 28 "1", "（六）具备夜航条件的游艇，应当在符合条件的水域内开展夜航活动，游艇所有人、游艇俱乐部或者游艇租赁业务经营人应当完善夜航管理制度和应急预案，加强夜间救援保障。"⟩,
     methods := [.literal], conclusion := "具备夜航条件的游艇仅在符合条件的水域内开展夜航活动，两项条件均须成立。", scopeNote := "夜航管理制度、应急预案与夜间救援保障另属经营人义务，未并入本二元条件判定。" },
   fun nightCapable inQualifyingWaters => nightCapable.and inQualifyingWaters⟩
theorem art28_night_navigation_boundary :
    art28NightNavigation.expected .established .established = .established ∧
    art28NightNavigation.expected .established .undetermined = .undetermined ∧
    art28NightNavigation.expected .established .negated = .negated ∧
    art28NightNavigation.expected .negated .established = .negated := by decide
@[legal_model] def art28EntryExitProhibited : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨yachtProvision 28 "2", "入境游艇在入境后至办结入境相关手续前，出境游艇在办结出境申报手续后实际出境前，未经海关、出入境边防检查机关同意，不得上下人员、装卸货物或者物品。"⟩,
     methods := [.literal], conclusion := "入境后至办结入境手续前，或出境办结申报手续后至实际出境前，未经同意的上下人员、装卸货物或物品行为被禁止。", scopeNote := "两个时间窗口与是否取得同意作为外部 Bool 输入；不区分同意机关的具体分工。" },
   fun inEntryWindow inExitWindow consentObtained => (inEntryWindow || inExitWindow) && !consentObtained⟩
theorem art28_entry_exit_prohibited_boundary :
    art28EntryExitProhibited.expected true false false = true ∧
    art28EntryExitProhibited.expected false true false = true ∧
    art28EntryExitProhibited.expected true true true = false ∧
    art28EntryExitProhibited.expected false false false = false := by decide
/-! ## 四、第31条、第38条第2款：租赁义务、距岸限制与登艇检查 -/
@[legal_model, legal_non_action] inductive Art31LeaseDuty where
  | discloseServiceInfo | equipSeaworthyYachtAndCrew | establishRescueSystem | establishLeaseInfoSystem | otherStatutoryDuties
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def art31LeaseDuties : LegalModel (List Art31LeaseDuty) :=
  ⟨{ source := ⟨yachtProvision 31 "2", "开展游艇租赁业务应当履行下列义务：　　（一）在服务场所以显著方式明示服务项目、租赁游艇信息、收费标准与监督电话等事项；　　（二）配齐适航的游艇、适任的游艇操作人员，并依约提供租赁服务；　　（三）建立救援服务体系，游艇在租赁期间出现故障、事故和险情的，提供救援、换艇服务；　　（四）建立租赁信息管理系统，保存租赁信息；　　（五）法律、法规规定的其他义务。"⟩,
     methods := [.literal], conclusion := "游艇租赁业务经营人应当履行明示信息、配齐适航游艇与适任操作人员并依约服务、建立救援服务体系、建立租赁信息管理系统及法定其他义务。", scopeNote := "第1款租赁合同义务与第2款五项义务并列；本枚举抽取第2款五项。" },
   [.discloseServiceInfo, .equipSeaworthyYachtAndCrew, .establishRescueSystem, .establishLeaseInfoSystem, .otherStatutoryDuties]⟩
@[legal_model] def art31LeaseDutiesMapping : LegalModel.EnumerationMapping art31LeaseDuties :=
  { entries := [("显著方式明示", [.discloseServiceInfo]), ("配齐适航的游艇", [.equipSeaworthyYachtAndCrew]), ("建立救援服务体系", [.establishRescueSystem]), ("建立租赁信息管理系统", [.establishLeaseInfoSystem]), ("法规规定的其他义务", [.otherStatutoryDuties])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }
@[legal_model] def art31DutyCompliance : LegalModel ((Art31LeaseDuty → FactStatus) → FactStatus) :=
  ⟨{ source := art31LeaseDuties.reading.source, methods := [.literal, .systematic], conclusion := "第31条第2款五项义务须同时履行；任一义务否定即不合规，未决则待定。", scopeNote := "仅核五项法定义务的履行状态，不替代合同履行争议的民事判断。" },
   fun done => FactStatus.all [done .discloseServiceInfo, done .equipSeaworthyYachtAndCrew, done .establishRescueSystem, done .establishLeaseInfoSystem, done .otherStatutoryDuties]⟩
theorem art31_five_duties_compliance_iff (done : Art31LeaseDuty → FactStatus) :
    art31DutyCompliance.expected done = .established ↔
      done .discloseServiceInfo = .established ∧ done .equipSeaworthyYachtAndCrew = .established ∧
      done .establishRescueSystem = .established ∧ done .establishLeaseInfoSystem = .established ∧
      done .otherStatutoryDuties = .established := by
  simp [art31DutyCompliance, FactStatus.all, FactStatus.and_eq_established_iff]
@[legal_model] def art31BeyondTwentyNmProhibited : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨yachtProvision 31 "3", "用于租赁的游艇不得在距岸二十海里以外水域航行。"⟩,
     methods := [.literal], conclusion := "距岸海里数严格大于二十海里的，属于禁止航行水域；恰好二十海里不在“以外”。", scopeNote := "“以外”按严格大于二十建模，距岸海里数为外部 Nat 输入。" },
   fun distanceFromShoreNm => decide (20 < distanceFromShoreNm)⟩
theorem art31_coastal_distance_boundary :
    art31BeyondTwentyNmProhibited.expected 20 = false ∧ art31BeyondTwentyNmProhibited.expected 21 = true ∧ art31BeyondTwentyNmProhibited.expected 0 = false := by decide
@[legal_model] def art38BoardingInspectionPrinciple : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨yachtProvision 38 "2", "完成入境联检或者已持有我国国籍证书的游艇，除海事、海警等机构以及出入境边防检查机关认为有特殊必要外，原则上不登艇检查，通过采取大数据等措施实现无感管理。"⟩,
     methods := [.literal], conclusion := "完成入境联检或已持有我国国籍证书的游艇，在无相关机关认为有特殊必要的情形下，原则上不登艇检查。", scopeNote := "“认为有特殊必要”作为外部 Bool 输入；本模型仅判定原则上是否登艇检查。" },
   fun completedEntryJointInspection holdsChineseNationalityCertificate specialNecessity => (completedEntryJointInspection || holdsChineseNationalityCertificate) && !specialNecessity⟩
theorem art38_boarding_inspection_boundary :
    art38BoardingInspectionPrinciple.expected true false false = true ∧
    art38BoardingInspectionPrinciple.expected false true false = true ∧
    art38BoardingInspectionPrinciple.expected true true true = false ∧
    art38BoardingInspectionPrinciple.expected false false false = false := by decide
/-! ## 五、第46条至第51条：罚款梯度与端点边界 -/
@[legal_auxiliary "第46条对租赁经营人与操作人员双主体罚则输出结构（金额单位：分）"]
structure Art46Penalty where
  lessorFineMinFen : Nat
  lessorFineMaxFen : Nat
  operatorFineMinFen : Nat
  operatorFineMaxFen : Nat
  operatorCertificateSanction : Bool
  suspensionMinMonths : Nat
  suspensionMaxMonths : Nat
  mayRevokeCertificate : Bool
@[legal_model] def art46Penalty : LegalModel (Bool → Art46Penalty) :=
  ⟨{ source := ⟨yachtProvision 46 "1", "违反本条例规定，租赁游艇操作人员未参加特殊培训或者年龄超过六十五周岁的，由海事管理机构对游艇租赁业务经营人处一万元以上十万元以下的罚款，对游艇操作人员处三千元以上三万元以下的罚款；情节严重的，对游艇租赁业务经营人处三万元以上三十万元以下的罚款，对游艇操作人员暂扣游艇操作人员适任证书六个月至十二个月，直至吊销游艇操作人员适任证书。"⟩,
     methods := [.literal], conclusion := "一般档：经营人 1 万–10 万元、操作人员 3 千–3 万元；情节严重档：经营人 3 万–30 万元，操作人员暂扣适任证书 6–12 个月直至吊销。", scopeNote := "金额换算为分；情节严重档对操作人员明文规定证书暂扣至吊销，未同时另列操作人员罚款，按文义操作人员罚款栏置零。" },
   fun serious => if serious then
     { lessorFineMinFen := 3_000_000, lessorFineMaxFen := 30_000_000, operatorFineMinFen := 0, operatorFineMaxFen := 0, operatorCertificateSanction := true, suspensionMinMonths := 6, suspensionMaxMonths := 12, mayRevokeCertificate := true }
     else { lessorFineMinFen := 1_000_000, lessorFineMaxFen := 10_000_000, operatorFineMinFen := 300_000, operatorFineMaxFen := 3_000_000, operatorCertificateSanction := false, suspensionMinMonths := 0, suspensionMaxMonths := 0, mayRevokeCertificate := false }⟩
theorem art46_penalty_boundary :
    (art46Penalty.expected false).lessorFineMinFen = 1_000_000 ∧ (art46Penalty.expected false).lessorFineMaxFen = 10_000_000 ∧
    (art46Penalty.expected false).operatorFineMinFen = 300_000 ∧ (art46Penalty.expected false).operatorFineMaxFen = 3_000_000 ∧
    (art46Penalty.expected true).lessorFineMinFen = 3_000_000 ∧ (art46Penalty.expected true).lessorFineMaxFen = 30_000_000 ∧
    (art46Penalty.expected true).operatorCertificateSanction = true ∧ (art46Penalty.expected true).suspensionMinMonths = 6 ∧
    (art46Penalty.expected true).suspensionMaxMonths = 12 ∧ (art46Penalty.expected true).mayRevokeCertificate = true := by decide
@[legal_auxiliary "第47至51条罚款、警告、没收、停业整顿与收回标识号牌输出结构（金额单位：分；不含单独的“责令限期改正”指令字段）"]
structure ArticlePenalty where
  warning : Bool
  fineMinFen : Nat
  fineMaxFen : Nat
  confiscateIllegalGains : Bool
  orderSuspension : Bool
  revokeLeaseYachtPlate : Bool
@[legal_auxiliary "未触发第47至51条罚则时的空处罚结构"]
private def noArticlePenalty : ArticlePenalty :=
  { warning := false, fineMinFen := 0, fineMaxFen := 0, confiscateIllegalGains := false, orderSuspension := false, revokeLeaseYachtPlate := false }
@[legal_model] def art47Penalty : LegalModel (Bool → Bool → Bool → ArticlePenalty) :=
  ⟨{ source := ⟨yachtProvision 47 "1", "违反本条例规定，用于租赁的游艇距岸超过二十海里航行的，由县级以上人民政府交通运输主管部门责令改正，给予警告；拒不改正的，对游艇租赁业务经营人处二万元以上二十万元以下的罚款；情节严重的，责令停业整顿。"⟩,
     methods := [.literal], conclusion := "距岸超过二十海里航行给予警告；拒不改正处 2 万–20 万元罚款；情节严重的责令停业整顿。", scopeNote := "violation 表示存在距岸超过二十海里航行的违法事实；罚款以拒不改正为前置；“责令改正”未在 `ArticlePenalty` 中单独建模。" },
   fun violation refusalToCorrect serious => if !violation then noArticlePenalty else
     { noArticlePenalty with warning := true, fineMinFen := if refusalToCorrect then 2_000_000 else 0, fineMaxFen := if refusalToCorrect then 20_000_000 else 0, orderSuspension := serious }⟩
theorem art47_penalty_boundary :
    (art47Penalty.expected true false false).warning = true ∧ (art47Penalty.expected true false false).fineMinFen = 0 ∧
    (art47Penalty.expected true true false).fineMinFen = 2_000_000 ∧ (art47Penalty.expected true true false).fineMaxFen = 20_000_000 ∧
    (art47Penalty.expected true true true).orderSuspension = true ∧ (art47Penalty.expected false true true).warning = false := by decide
@[legal_model] def art48Penalty : LegalModel (Bool → Bool → Bool → ArticlePenalty) :=
  ⟨{ source := ⟨yachtProvision 48 "1", "违反本条例第二十九条第一款规定，不具备所列游艇租赁经营条件开展经营活动的，由县级以上人民政府交通运输主管部门责令限期改正，给予警告，并处三万元以上十五万元以下的罚款；逾期不改正或改正后仍达不到条件的，责令停业整顿。"⟩,
     methods := [.literal], conclusion := "不具备第29条第1款条件开展经营活动的，警告并处 3 万–15 万元罚款；逾期不改正或改正后仍达不到条件的，责令停业整顿。", scopeNote := "警告与罚款并用；停业整顿以逾期不改正或改正后仍达不到条件为触发；“责令限期改正”未在 `ArticlePenalty` 中单独建模。" },
   fun violatesConditions overdueNoCorrection stillNotQualified => if !violatesConditions then noArticlePenalty else
     { noArticlePenalty with warning := true, fineMinFen := 3_000_000, fineMaxFen := 15_000_000, orderSuspension := overdueNoCorrection || stillNotQualified }⟩
theorem art48_penalty_boundary :
    (art48Penalty.expected true false false).warning = true ∧
    (art48Penalty.expected true false false).fineMinFen = 3_000_000 ∧ (art48Penalty.expected true false false).fineMaxFen = 15_000_000 ∧
    (art48Penalty.expected true false false).orderSuspension = false ∧
    (art48Penalty.expected true true false).orderSuspension = true ∧ (art48Penalty.expected true false true).orderSuspension = true := by decide
@[legal_model] def art49Penalty : LegalModel (Bool → Bool → ArticlePenalty) :=
  ⟨{ source := ⟨yachtProvision 49 "1", "违反本条例规定，游艇租赁业务经营人、游艇俱乐部未按照规定办理备案、变更备案的，由县级以上人民政府交通运输主管部门、海事管理机构依据各自职责，责令限期改正；逾期不改正的，处三万元以上五万元以下的罚款。"⟩,
     methods := [.literal], conclusion := "未按规定办理备案、变更备案的，责令限期改正；逾期不改正处 3 万–5 万元罚款。", scopeNote := "本函数仅计算罚款，以逾期不改正为前置（未逾期改正不进入罚款档）；“责令限期改正”义务未在 `ArticlePenalty` 中单独建模，故 `(true, false)` 与 `(false, false)` 均返回空处罚结构。" },
   fun violation overdueNoCorrection => if violation && overdueNoCorrection then { noArticlePenalty with fineMinFen := 3_000_000, fineMaxFen := 5_000_000 } else noArticlePenalty⟩
theorem art49_penalty_boundary :
    (art49Penalty.expected true false).fineMinFen = 0 ∧ (art49Penalty.expected true true).fineMinFen = 3_000_000 ∧
    (art49Penalty.expected true true).fineMaxFen = 5_000_000 ∧ (art49Penalty.expected false true).fineMaxFen = 0 := by decide
@[legal_model] def art50Penalty : LegalModel (Bool → Bool → Bool → ArticlePenalty) :=
  ⟨{ source := ⟨yachtProvision 50 "1", "违反本条例规定，游艇租赁业务经营人有下列行为之一的，由县级以上人民政府交通运输主管部门责令限期改正，给予警告；逾期不改正的，处五千元以上三万元以下的罚款；情节严重的，责令停业整顿。　　（一）未在服务场所以显著方式明示相关信息；　　（二）未配适航的游艇、适任的游艇操作人员；　　（三）未建立救援服务体系；　　（四）未制定应急预案，未定期组织应急培训演练；　　（五）未建立租赁信息管理系统并保存游艇租赁信息。"⟩,
     methods := [.literal], conclusion := "有第50条五项行为之一的，警告；逾期不改正处 5 千–3 万元罚款；情节严重的责令停业整顿。", scopeNote := "五项行为作为外部违法事实输入；罚款以逾期不改正为前置；“责令限期改正”未在 `ArticlePenalty` 中单独建模。" },
   fun violation overdueNoCorrection serious => if !violation then noArticlePenalty else
     { noArticlePenalty with warning := true, fineMinFen := if overdueNoCorrection then 500_000 else 0, fineMaxFen := if overdueNoCorrection then 3_000_000 else 0, orderSuspension := serious }⟩
theorem art50_penalty_boundary :
    (art50Penalty.expected true false false).warning = true ∧ (art50Penalty.expected true false false).fineMaxFen = 0 ∧
    (art50Penalty.expected true true false).fineMinFen = 500_000 ∧ (art50Penalty.expected true true false).fineMaxFen = 3_000_000 ∧
    (art50Penalty.expected true true true).orderSuspension = true := by decide
@[legal_model] def art51Penalty : LegalModel (Bool → Nat → Bool → ArticlePenalty) :=
  ⟨{ source := ⟨yachtProvision 51 "1", "违反本条例规定，游艇租赁业务经营人转让、出租、出借租赁游艇标识号牌的，由县级以上人民政府交通运输主管部门责令改正，没收违法所得，违法所得不足一万元的，并处三万元以上十万元以下的罚款；违法所得一万元以上的，并处违法所得五倍以上十倍以下的罚款；情节严重的，收回租赁游艇标识号牌。"⟩,
     methods := [.literal], conclusion := "转让、出租、出借租赁游艇标识号牌的，没收违法所得；违法所得不足 1 万元的并处 3 万–10 万元，1 万元以上的并处违法所得 5–10 倍；情节严重的收回标识号牌。", scopeNote := "违法所得以分计，1 万元 = 1_000_000 分；“不足一万元”按严格小于 1_000_000 分，“一万元以上”含本数；“责令改正”未在 `ArticlePenalty` 中单独建模。" },
   fun violation illegalGainsFen serious => if !violation then noArticlePenalty else
     let lowGain := decide (illegalGainsFen < 1_000_000)
     { noArticlePenalty with confiscateIllegalGains := true, fineMinFen := if lowGain then 3_000_000 else 5 * illegalGainsFen, fineMaxFen := if lowGain then 10_000_000 else 10 * illegalGainsFen, revokeLeaseYachtPlate := serious }⟩
theorem art51_gain_boundary :
    (art51Penalty.expected true 999_999 false).confiscateIllegalGains = true ∧
    (art51Penalty.expected true 999_999 false).fineMinFen = 3_000_000 ∧ (art51Penalty.expected true 999_999 false).fineMaxFen = 10_000_000 ∧
    (art51Penalty.expected true 1_000_000 false).fineMinFen = 5_000_000 ∧ (art51Penalty.expected true 1_000_000 false).fineMaxFen = 10_000_000 ∧
    (art51Penalty.expected true 1_000_001 false).fineMinFen = 5_000_005 ∧ (art51Penalty.expected true 1_000_001 false).fineMaxFen = 10_000_010 ∧
    (art51Penalty.expected true 1_000_000 true).revokeLeaseYachtPlate = true := by decide
theorem art51_gain_bands_exact (g : Nat) (serious : Bool) :
    (art51Penalty.expected true g serious).confiscateIllegalGains = true ∧
    (art51Penalty.expected true g serious).revokeLeaseYachtPlate = serious ∧
    (g < 1_000_000 →
      (art51Penalty.expected true g serious).fineMinFen = 3_000_000 ∧
      (art51Penalty.expected true g serious).fineMaxFen = 10_000_000) ∧
    (1_000_000 ≤ g →
      (art51Penalty.expected true g serious).fineMinFen = 5 * g ∧
      (art51Penalty.expected true g serious).fineMaxFen = 10 * g) := by
  refine ⟨by simp [art51Penalty, noArticlePenalty], by simp [art51Penalty, noArticlePenalty], ?_, ?_⟩
  · intro hg; simp [art51Penalty, noArticlePenalty, hg]
  · intro hg
    have hnot : ¬ g < 1_000_000 := Nat.not_lt_of_ge hg
    simp [art51Penalty, noArticlePenalty, hnot]
theorem penalty_tiers_share_30000_yuan_endpoints :
    (art46Penalty.expected false).operatorFineMaxFen = 3_000_000 ∧ (art46Penalty.expected true).lessorFineMinFen = 3_000_000 ∧
    (art48Penalty.expected true false false).fineMinFen = 3_000_000 ∧ (art49Penalty.expected true true).fineMinFen = 3_000_000 ∧
    (art50Penalty.expected true true false).fineMaxFen = 3_000_000 := by decide
/-! ## 六、第52条、第53条、第56条：责任主体、转致与施行日 -/
@[legal_model, legal_non_action] inductive Art52Subject where
  | administrativeOrgan | authorizedPublicAffairsOrg | staffMember | yachtOwner | leasingOperator | operator
  deriving DecidableEq, Repr, Inhabited
@[legal_model] def art52Subjects : LegalModel (List Art52Subject) :=
  ⟨{ source := ⟨yachtProvision 52 "1", "行政机关和法律、法规授权的具有管理公共事务职能的组织及其工作人员在促进游艇产业发展及相关监督管理工作中滥用职权、玩忽职守、徇私舞弊的，依法给予处分；构成犯罪的，依法追究刑事责任。"⟩,
     supporting := [⟨⟨yachtProvision 27 "1", "游艇乘员实行实名制管理。游艇所有人、游艇俱乐部和游艇租赁业务经营人应当按照规定核实乘员身份、记录有关信息，并向有关部门报送信息。"⟩, .relatedProvision, "第27条列明游艇所有人、游艇俱乐部和游艇租赁业务经营人。"⟩, ⟨⟨yachtProvision 25 "2", "租赁游艇的操作人员除持有海事管理机构签发的游艇操作人员适任证书外，还应当参加海南海事管理机构要求的相应特殊培训，且年龄不得超过六十五周岁。"⟩, .relatedProvision, "第25条第2款列明游艇操作人员。"⟩],
     methods := [.literal, .systematic], conclusion := "第52条责任主体为行政机关、法律、法规授权的具有管理公共事务职能的组织及其工作人员；私人经营主体不在该条文义范围内。", scopeNote := "主体枚举用于比较第52条公共责任范围与游艇所有人、租赁经营人、操作人员等私人经营主体。" },
   [.administrativeOrgan, .authorizedPublicAffairsOrg, .staffMember, .yachtOwner, .leasingOperator, .operator]⟩
@[legal_model] def art52SubjectsMapping : LegalModel.EnumerationMapping art52Subjects :=
  { entries := [("行政机关", [.administrativeOrgan]), ("具有管理公共事务职能", [.authorizedPublicAffairsOrg]), ("工作人员", [.staffMember]), ("游艇所有人", [.yachtOwner]), ("游艇租赁业务经营人", [.leasingOperator]), ("游艇操作人员", [.operator])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }
@[legal_model] def art52LiabilityScope : LegalModel (Art52Subject → Bool) :=
  ⟨{ source := art52Subjects.reading.source, supporting := art52Subjects.reading.supporting, methods := [.literal, .systematic], conclusion := "第52条处分与刑事责任仅及于行政机关、授权具有管理公共事务职能的组织及其工作人员。", scopeNote := "私人经营主体不因第52条直接承担处分或刑事责任；其他法定责任另依相关条款判断。" },
   fun s => match s with | .administrativeOrgan | .authorizedPublicAffairsOrg | .staffMember => true | _ => false⟩
theorem art52_only_public_subjects (s : Art52Subject) :
    art52LiabilityScope.expected s = true ↔ s = .administrativeOrgan ∨ s = .authorizedPublicAffairsOrg ∨ s = .staffMember := by
  cases s <;> decide
theorem art52_private_operators_excluded :
    art52LiabilityScope.expected .yachtOwner = false ∧ art52LiabilityScope.expected .leasingOperator = false ∧ art52LiabilityScope.expected .operator = false := by decide
@[legal_model] def art53ReferralStatus : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨yachtProvision 53 "1", "违反本条例规定的行为，本条例未设定处罚，其他法律、法规另有规定的，依照其规定。"⟩,
     methods := [.literal, .systematic], conclusion := "违反本条例的行为，本条例未设定处罚而其他法律、法规另有规定的，转致其他法律、法规处罚。", scopeNote := "仅建立转致条件接口，不另行设定处罚种类、幅度或管辖分工。" },
   fun violation noPenaltyInRegulation otherLawProvision => violation.and (noPenaltyInRegulation.and otherLawProvision)⟩
theorem art53_referral_established_iff (v n o : FactStatus) :
    art53ReferralStatus.expected v n o = .established ↔ v = .established ∧ n = .established ∧ o = .established := by
  simp [art53ReferralStatus, FactStatus.and_eq_established_iff]
@[legal_model] def art56EffectiveDate : LegalModel Ymd :=
  ⟨{ source := ⟨yachtProvision 56 "0", "本条例自2022年7月1日起施行。"⟩, methods := [.literal], conclusion := "本条例自2022年7月1日起施行。", scopeNote := "以公历日期 Ymd 固定施行日，不推定此前期间效力。" }, ⟨2022, 7, 1⟩⟩
theorem art56_effective_date : art56EffectiveDate.expected = ⟨2022, 7, 1⟩ ∧ art56EffectiveDate.expected.valid = true := by decide
/-! ## 七、地方性法规处罚权限与上位法桥接 -/
@[legal_auxiliary "桥接核验用上位法处罚参照框架：上位法未规定、补充程序由立法卷宗核实"]
private def yachtUpperPenaltyFrame : UpperPenaltyFrame :=
  { upperAlreadyPrescribes := false, allowedKinds := [.fine, .confiscation], upperFineMinFen := 0, upperFineMaxFen := 0, ruleFineCapFen := none }
theorem yacht_art84_authorized :
    let f : Art84AuthorizedRegFacts := { kind := .hainanFreeTradePort, hasNpcAuthorizationDecision := .negated, hasNpcscAuthorizationDecision := .negated, hasStatutoryAuthorization := .established, appliedOnlyInDesignatedZone := .established }
    art84SpecialAuthorizedRegValid.expected f = .established ∧ art84SpecialAuthorizedRegValid.expected { f with hasStatutoryAuthorization := .negated } = .negated := by decide
theorem yacht_penalty_no_ultra_vires (proc : Bool) (hProc : proc = true) :
    (art46Penalty.expected true).suspensionMinMonths = 6 ∧ (art46Penalty.expected true).suspensionMaxMonths = 12 ∧
    checkPenaltyClause .provincialLocalRegulation yachtUpperPenaltyFrame { kind := .fine, behaviorWithinUpper := true, localFineMinFen := (art48Penalty.expected true false false).fineMinFen, localFineMaxFen := (art48Penalty.expected true false false).fineMaxFen, supplementalProcedureOk := proc } = [] ∧
    checkPenaltyClause .provincialLocalRegulation yachtUpperPenaltyFrame { kind := .suspendLicenseOrDowngrade, behaviorWithinUpper := true, localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := proc } = [] ∧
    checkPenaltyClause .provincialLocalRegulation yachtUpperPenaltyFrame { kind := .revokeOtherPermit, behaviorWithinUpper := true, localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := proc } = [] ∧
    checkPenaltyClause .provincialLocalRegulation yachtUpperPenaltyFrame { kind := .businessOrPracticeRestriction, behaviorWithinUpper := true, localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := proc } = [] := by
  subst hProc; decide
theorem yacht_revoke_business_license_defect :
    (art46Penalty.expected true).mayRevokeCertificate = true ∧
    UltraViresDefect.prohibitedLocalPenaltyKind ∈ checkPenaltyClause .provincialLocalRegulation yachtUpperPenaltyFrame { kind := .revokeBusinessLicense, behaviorWithinUpper := true, localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true } := by decide
/-- 注：`yachtUpperPenaltyFrame.ruleFineCapFen := none` 仅演示规章罚款限额未配置时合约返回 `.exceedsRuleFineCap`，不单独证明实际超出某特定省级规章限额数值。 -/
theorem yacht_rule_fine_cap_defect (proc : Bool) (hProc : proc = true) :
    (art48Penalty.expected true false false).fineMinFen = 3_000_000 ∧ (art48Penalty.expected true false false).fineMaxFen = 15_000_000 ∧
    checkPenaltyClause .provincialGovRule yachtUpperPenaltyFrame { kind := .fine, behaviorWithinUpper := true, localFineMinFen := (art48Penalty.expected true false false).fineMinFen, localFineMaxFen := (art48Penalty.expected true false false).fineMaxFen, supplementalProcedureOk := proc } = [.exceedsRuleFineCap] := by
  subst hProc; decide
end CnLaw.Semantics.Administrative.HainanFtp.YachtIndustryPromotion
