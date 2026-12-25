import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Fault
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港违反市场准入承诺即入制失信惩戒若干规定》严重失信名单、联合惩戒与移出规则（第3–8条）

- **法源**：2023年11月24日海南省第七届人大常委会第七次会议通过，海南省人大常委会公告第17号公布，自2024年1月1日施行（待登记键 `hainan_ftp_promise_entry_discredit_2024`，版本 `2024-01-01`）
- **覆盖**：第3条三类列入情形与“拒不改正＋行政处罚”前置；第4条 20 个工作日公示；第5条 8 项联合惩戒及移出前任职禁止；第6条征信采集与金融机构风险定价；第7–8条满 `36` 个月移出、实际限制期限优先与满 `12` 个月提前移出；《立法法》第84条第3款、第91/93条桥接。
- **口径**：年/月以月数 `12`/`36` 直接计量，不用 365/1095 日近似；工作日不折算自然日；拒不改正、行政处罚、履行义务等外部事实未决时 fail-closed 返回 `none`。
- **边界**：不替代行政主管部门对个案严重失信行为、风险定价幅度或任职禁止人员范围的实质认定。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.PromiseEntryDiscredit

open CnLaw CnLaw.LawSource CnLaw.Interpretation

/-! ## 一、法源定位辅助 -/

@[legal_auxiliary "海南自由贸易港法规《海南自由贸易港违反市场准入承诺即入制失信惩戒若干规定》（2024-01-01施行）待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_promise_entry_discredit_2024" "海南自由贸易港违反市场准入承诺即入制失信惩戒若干规定",
   "2024-01-01", .ordinary article, paragraph⟩
/-! ## 二、第3条：列入严重失信主体名单的三类情形 -/

@[legal_model, legal_non_action] inductive ListingGround where
  | noFilingOrFalseFiling
  | overdueOrNonconformingMaterials
  | otherStatutoryGrounds
  deriving DecidableEq, Repr

@[legal_model] def listingGrounds : List ListingGround :=
  [.noFilingOrFalseFiling, .overdueOrNonconformingMaterials, .otherStatutoryGrounds]

@[legal_model] def listingGroundsBinding : LegalModel (List ListingGround) :=
  ⟨{ source := ⟨hainanProvision 3 "1",
       "经营者违反市场准入承诺即入制管理规定，有下列情形之一的，由县级以上人民政府有关部门将其列入市场准入承诺即入制严重失信主体名单（以下简称严重失信主体名单）：（一）未办理备案或者提交虚假材料办理备案开展投资经营活动，经有关部门责令改正而拒不改正，受到行政处罚的；（二）办理备案后，在约定的期限内未提交材料或者提交的材料不符合要求，开展投资经营活动，经有关部门责令改正而拒不改正，受到行政处罚的；（三）其他违反市场准入承诺即入制管理规定，依照法律、法规和国家有关规定应当列入严重失信主体名单的。"⟩
     methods := [.literal]
     conclusion := "第3条封闭列举三类列入严重失信主体名单情形，前两项均以“经责令改正而拒不改正，受到行政处罚”为共同前置，第三项为法定兜底转致。"
     scopeNote := "仅刻画列入依据类型，拒不改正与行政处罚等属外部核定事实。" },
   listingGrounds⟩

@[legal_model] def listingGroundsMapping :
    LegalModel.EnumerationMapping listingGroundsBinding :=
  { entries :=
      [("提交虚假材料办理备案", [.noFilingOrFalseFiling]),
       ("提交的材料不符合要求", [.overdueOrNonconformingMaterials]),
       ("其他违反市场准入", [.otherStatutoryGrounds])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def isListable? (ground : ListingGround)
    (refusedToCorrect administrativelyPenalized : Bool)
    (otherStatutoryBasis : Option Bool) : Option Bool :=
  match ground with
  | .noFilingOrFalseFiling | .overdueOrNonconformingMaterials =>
      if refusedToCorrect && administrativelyPenalized then some true else some false
  | .otherStatutoryGrounds =>
      match otherStatutoryBasis with
      | none => none
      | some b => some b

@[legal_model] def isListableModel :
    LegalModel (ListingGround → Bool → Bool → Option Bool → Option Bool) :=
  ⟨{ source := ⟨hainanProvision 3 "1",
       "经营者违反市场准入承诺即入制管理规定，有下列情形之一的，由县级以上人民政府有关部门将其列入市场准入承诺即入制严重失信主体名单（以下简称严重失信主体名单）：（一）未办理备案或者提交虚假材料办理备案开展投资经营活动，经有关部门责令改正而拒不改正，受到行政处罚的；（二）办理备案后，在约定的期限内未提交材料或者提交的材料不符合要求，开展投资经营活动，经有关部门责令改正而拒不改正，受到行政处罚的；（三）其他违反市场准入承诺即入制管理规定，依照法律、法规和国家有关规定应当列入严重失信主体名单的。"⟩
     methods := [.literal]
     conclusion := "第3条第1、2项须同时满足拒不改正与受到行政处罚方列入；第3项在法定依据未核定时返回 none（fail-closed）。"
     scopeNote := "不替代行政机关对拒不改正及行政处罚的个案认定。"
     externalFacts := ["是否经责令改正而拒不改正；是否受到行政处罚；其他法定列入依据是否存在。"] },
   isListable?⟩

theorem listing_first_two_require_refusal_and_penalty :
    isListable? .noFilingOrFalseFiling false true none = some false ∧
    isListable? .noFilingOrFalseFiling true true none = some true ∧
    isListable? .overdueOrNonconformingMaterials false true none = some false ∧
    isListable? .overdueOrNonconformingMaterials true true none = some true := by
  decide

theorem listing_third_ground_fail_closed :
    isListable? .otherStatutoryGrounds true true none = none ∧
    isListable? .otherStatutoryGrounds true true (some true) = some true ∧
    isListable? .otherStatutoryGrounds true true (some false) = some false := by
  decide
/-! ## 三、第4条：20 个工作日内公示 -/

@[legal_model] def publicityWithin20WorkingDays (workingDaysAfterDecision : Nat) : Bool :=
  decide (workingDaysAfterDecision ≤ 20)

@[legal_model] def publicityDeadlineModel : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 4 "1",
       "县级以上人民政府有关部门应当自作出列入严重失信主体名单决定之日起二十个工作日内，将严重失信主体名单通过信用中国（海南）、国家企业信用信息公示系统（海南）向社会公示。"⟩
     methods := [.literal]
     conclusion := "自列入决定作出之日起 20 个工作日内，通过信用中国（海南）和国家企业信用信息公示系统（海南）向社会公示严重失信主体名单。"
     scopeNote := "以工作日计量，不折算为固定自然日数；起算日与节假日顺延依通用期间规则处理。" },
   publicityWithin20WorkingDays⟩

theorem publicity_20_working_day_boundary :
    publicityWithin20WorkingDays 0 = true ∧
    publicityWithin20WorkingDays 20 = true ∧
    publicityWithin20WorkingDays 21 = false := by decide
/-! ## 四、第5条：八项失信联合惩戒措施与移出前任职禁止 -/

@[legal_model, legal_non_action] inductive DiscreditMeasure where
  | prohibitEngagedBusiness
  | keySupervisionObject
  | noNotificationCommitmentConvenience
  | publicResourceCreditDeduction
  | restrictGovernmentInvestedProjects
  | restrictGovernmentSupportAndFunds
  | restrictCommendationAndHonors
  | otherStatutoryMeasures
  deriving DecidableEq, Repr

@[legal_model] def discreditMeasures : List DiscreditMeasure :=
  [.prohibitEngagedBusiness, .keySupervisionObject, .noNotificationCommitmentConvenience,
   .publicResourceCreditDeduction, .restrictGovernmentInvestedProjects,
   .restrictGovernmentSupportAndFunds, .restrictCommendationAndHonors,
   .otherStatutoryMeasures]

@[legal_model] def discreditMeasuresBinding : LegalModel (List DiscreditMeasure) :=
  ⟨{ source := ⟨hainanProvision 5 "1",
       "县级以上人民政府有关部门对列入严重失信主体名单的经营者实施以下失信惩戒措施：（一）禁止从事所违反市场准入承诺即入制领域的经营活动；（二）列为重点监管对象，加大日常监管和查验力度，提高随机抽检比例和检查频次，依法严格监管；（三）在行政管理和公共服务中，不适用告知承诺制等便利措施；（四）在公共资源交易中予以信用减分、降低信用等次；（五）限制参与政府投资或者政府与社会资本合作的建设项目，或者予以提高保证金比例；（六）限制享受政府优惠政策支持，限制申请财政性资金项目；（七）限制参与表彰奖励，取消参加评先评优资格，撤销相关荣誉；（八）法律、法规规定的其他措施。"⟩
     methods := [.literal]
     conclusion := "第5条第1款并列设定 8 项失信联合惩戒措施，涵盖经营禁止、重点监管、便利措施排除、信用减分、公共资源交易限制、财政优惠与资金限制、表彰奖励限制及法定兜底。"
     scopeNote := "各项措施由有关部门按照各自职责实施；兜底项转致其他法律、法规。" },
   discreditMeasures⟩

@[legal_model] def discreditMeasuresMapping :
    LegalModel.EnumerationMapping discreditMeasuresBinding :=
  { entries :=
      [("禁止从事所违反", [.prohibitEngagedBusiness]),
       ("列为重点监管对象", [.keySupervisionObject]),
       ("不适用告知承诺制", [.noNotificationCommitmentConvenience]),
       ("予以信用减分", [.publicResourceCreditDeduction]),
       ("提高保证金比例", [.restrictGovernmentInvestedProjects]),
       ("限制申请财政性资金", [.restrictGovernmentSupportAndFunds]),
       ("限制参与表彰奖励", [.restrictCommendationAndHonors]),
       ("法规规定的其他措施", [.otherStatutoryMeasures])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def personnelBanActive (listed removed : Bool) : Bool :=
  listed && !removed

@[legal_model] def personnelBanModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 5 "2",
       "被列入严重失信主体名单的经营者，在移出严重失信主体名单前，其法定代表人、负责人和其他直接责任人不得新任适用市场准入承诺即入制的经营者的法定代表人、负责人、董事、监事、高级管理人员。"⟩
     methods := [.literal]
     conclusion := "列入名单期间（移出前），经营者的法定代表人、负责人和其他直接责任人不得新任适用承诺即入制经营者的法定代表人、负责人、董事、监事、高级管理人员。"
     scopeNote := "任职限制与名单状态同步，移出后解除；人员范围与任职事实属外部核定。" },
   personnelBanActive⟩

theorem discredit_measures_count : discreditMeasures.length = 8 := by decide

theorem personnel_ban_until_removal :
    personnelBanActive true false = true ∧
    personnelBanActive true true = false ∧
    personnelBanActive false false = false := by decide
/-! ## 五、第6条：征信采集与金融机构风险定价接口 -/

@[legal_model, legal_non_action] inductive FinancialDisincentive where
  | priceIncrease
  | serviceRestriction
  deriving DecidableEq, Repr

@[legal_model] def financialDisincentives : List FinancialDisincentive :=
  [.priceIncrease, .serviceRestriction]

@[legal_model] def financialDisincentivesBinding : LegalModel (List FinancialDisincentive) :=
  ⟨{ source := ⟨hainanProvision 6 "2",
       "商业银行、保险公司和证券公司等金融机构可以按照风险定价原则，对违反市场准入承诺即入制的严重失信主体提高贷款利率、财产保险费率和交易佣金，或者依法限制向其提供贷款、保险、保荐、承销等服务。"⟩
     methods := [.literal]
     supporting :=
       [⟨⟨hainanProvision 6 "1",
          "征信机构可以依法采集违反市场准入承诺即入制的严重失信行为信息，并向金融机构提供查询。"⟩,
         .relatedProvision, "第6条第1款允许征信机构依法采集严重失信信息并向金融机构提供查询，构成风险定价信息基础。"⟩]
     conclusion := "金融机构可按风险定价原则对严重失信主体提高贷款利率、财产保险费率和交易佣金，或者依法限制向其提供贷款、保险、保荐、承销等服务。"
     scopeNote := "条文为“可以”授权性规范，具体定价幅度由金融机构依法自主确定，不设统一数值幅度。" },
   financialDisincentives⟩

@[legal_model] def financialDisincentivesMapping :
    LegalModel.EnumerationMapping financialDisincentivesBinding :=
  { entries :=
      [("提高贷款利率", [.priceIncrease]),
       ("限制向其提供贷款", [.serviceRestriction])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def financialPricingPermitted (isFinancialInstitution riskPricingPrinciple : Bool) : Bool :=
  isFinancialInstitution && riskPricingPrinciple

@[legal_model] def financialPricingModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 6 "2",
       "商业银行、保险公司和证券公司等金融机构可以按照风险定价原则，对违反市场准入承诺即入制的严重失信主体提高贷款利率、财产保险费率和交易佣金，或者依法限制向其提供贷款、保险、保荐、承销等服务。"⟩
     methods := [.literal]
     conclusion := "仅金融机构且按风险定价原则时允许实施第6条第2款定价提高或服务限制措施。"
     scopeNote := "刻画主体与原则双重要件，不替代具体风险定价合规审查。" },
   financialPricingPermitted⟩

theorem financial_discentives_and_pricing_conditions :
    FinancialDisincentive.priceIncrease ∈ financialDisincentives ∧
    FinancialDisincentive.serviceRestriction ∈ financialDisincentives ∧
    financialPricingPermitted true true = true ∧
    financialPricingPermitted true false = false ∧
    financialPricingPermitted false true = false := by decide
/-! ## 六、第7–8条：满 36 个月移出、实际限制期限优先与提前移出 -/

@[legal_model] def autoRemovalEligible (monthsListed : Nat) : Bool :=
  decide (36 ≤ monthsListed)

@[legal_model] def autoRemovalModel : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 7 "1",
       "经营者被列入严重失信主体名单满三年的，由作出列入严重失信主体名单决定的县级以上人民政府有关部门移出，并解除相关失信惩戒措施。依照法律、法规实施限制开展经营活动、限制从业等措施超过三年的，按照实际限制期限执行。"⟩
     methods := [.literal]
     conclusion := "列入满 36 个月（三年）应移出名单并解除失信惩戒措施；其他法律、法规规定限制开展经营活动、限制从业等措施超过三年的，按照实际限制期限执行。"
     scopeNote := "以月数 36 直接计量，不作 1095 天近似；实际限制期限超过三年时由该期限优先。" },
   autoRemovalEligible⟩

@[legal_model] def effectiveRestrictionMonths (statutoryLongerMonths : Option Nat) : Nat :=
  match statutoryLongerMonths with
  | none => 36
  | some longer => max 36 longer

@[legal_model] def effectiveRestrictionModel : LegalModel (Option Nat → Nat) :=
  ⟨{ source := ⟨hainanProvision 7 "1",
       "依照法律、法规实施限制开展经营活动、限制从业等措施超过三年的，按照实际限制期限执行。"⟩
     methods := [.literal]
     conclusion := "无更长法定限制期时为 36 个月；存在更长法定限制期时取实际期限（max 36 longer）。"
     scopeNote := "仅覆盖实际期限不低于 36 个月的情形；更短期限不影响名单满三年移出规则。" },
   effectiveRestrictionMonths⟩

@[legal_model] def earlyRemovalEligible (monthsListed : Nat)
    (obligationsPerformed harmfulEffectsEliminated noRepeatHeavyPenalty measurePeriodExpired : Bool) : Bool :=
  decide (12 ≤ monthsListed) && obligationsPerformed && harmfulEffectsEliminated &&
    noRepeatHeavyPenalty && measurePeriodExpired

@[legal_model] def earlyRemovalModel :
    LegalModel (Nat → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 8 "1",
       "经营者被列入严重失信主体名单满一年，且符合下列条件的，可以依照本规定向作出列入严重失信主体名单决定的县级以上人民政府有关部门申请提前移出：（一）已经自觉履行行政处罚决定中规定的义务；（二）已经主动消除危害后果和不良影响；（三）未再因违反市场准入承诺即入制管理规定，或者因违法从事市场准入承诺即入制领域经营活动受到较重行政处罚。"⟩
     methods := [.literal]
     supporting :=
       [⟨⟨hainanProvision 8 "2",
          "依照法律、法规规定，实施相应失信惩戒措施期限尚未届满的，不得申请提前移出。"⟩,
         .relatedProvision, "第8条第2款以“实施相应失信惩戒措施期限尚未届满”为提前移出的禁止要件。"⟩]
     conclusion := "提前移出须同时满足列入满 12 个月（一年）、履行处罚义务、消除危害后果及不良影响、未再受较重行政处罚，且相应失信惩戒措施期限已届满。"
     scopeNote := "以月数 12 直接计量；第8条第2款期限未届满时不得申请提前移出（硬性前置）。" },
   earlyRemovalEligible⟩

theorem art7_art8_longer_period_priority :
    autoRemovalEligible 36 = true ∧
    autoRemovalEligible 35 = false ∧
    effectiveRestrictionMonths none = 36 ∧
    effectiveRestrictionMonths (some 48) = 48 ∧
    effectiveRestrictionMonths (some 24) = 36 := by decide

theorem art8_early_removal_boundary :
    earlyRemovalEligible 11 true true true true = false ∧
    earlyRemovalEligible 12 true true true true = true ∧
    earlyRemovalEligible 12 false true true true = false ∧
    earlyRemovalEligible 12 true true false true = false ∧
    earlyRemovalEligible 12 true true true false = false := by decide

theorem art8_measure_expiry_blocks_early_removal_at_12 :
    decide (effectiveRestrictionMonths (some 48) ≤ 12) = false ∧
    earlyRemovalEligible 12 true true true
      (decide (effectiveRestrictionMonths (some 48) ≤ 12)) = false ∧
    earlyRemovalEligible 48 true true true
      (decide (effectiveRestrictionMonths (some 48) ≤ 48)) = true := by decide
/-! ## 七、点对点上位法桥接（《立法法》第84条第3款、第91/93条） -/

theorem art84_and_rights_restriction_bridge :
    let c : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.RightsAndHukouClause :=
      { reducesRightsOrAddsObligations := true
        hasUpperStatutoryBasis := false
        addsHukouOnlyBarrier := false
        hukouExplicitlyAuthorizedByUpperLaw := false }
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkRightsAndHukouClause
      .provincialLocalRegulation c = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkRightsAndHukouClause
      .provincialGovRule c = [.unbackedRightsRestriction] ∧
    personnelBanActive true false = true := by
  decide

/-! ## 八、全称防变异充要刻画（第3–8条核心入口） -/

theorem art3_is_listable_exact
    (g : ListingGround) (r p : Bool) (o : Option Bool) :
    isListable? g r p o =
      match g with
      | .noFilingOrFalseFiling | .overdueOrNonconformingMaterials => some (r && p)
      | .otherStatutoryGrounds => o := by
  cases g <;> cases r <;> cases p <;> cases o <;> rfl

theorem art4_publicity_within_20_iff (d : Nat) :
    publicityWithin20WorkingDays d = true ↔ d ≤ 20 := by
  simp [publicityWithin20WorkingDays]

theorem art5_personnel_ban_iff (listed removed : Bool) :
    personnelBanActive listed removed = true ↔ listed = true ∧ removed = false := by
  cases listed <;> cases removed <;> simp [personnelBanActive]

theorem art6_financial_pricing_iff (isFin risk : Bool) :
    financialPricingPermitted isFin risk = true ↔ isFin = true ∧ risk = true := by
  cases isFin <;> cases risk <;> simp [financialPricingPermitted]

theorem art7_auto_removal_iff (m : Nat) :
    autoRemovalEligible m = true ↔ 36 ≤ m := by
  simp [autoRemovalEligible]

theorem art7_effective_restriction_exact (longer : Option Nat) :
    effectiveRestrictionMonths longer =
      match longer with
      | none => 36
      | some l => max 36 l := by
  cases longer <;> rfl

theorem art8_early_removal_iff (m : Nat) (ob h nr me : Bool) :
    earlyRemovalEligible m ob h nr me = true ↔
      12 ≤ m ∧ ob = true ∧ h = true ∧ nr = true ∧ me = true := by
  cases ob <;> cases h <;> cases nr <;> cases me <;> simp [earlyRemovalEligible]

end CnLaw.Semantics.Administrative.HainanFtp.PromiseEntryDiscredit