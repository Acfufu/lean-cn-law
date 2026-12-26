import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国城市房地产管理法》土地使用权出让与划拨（第8—24条）

1994-07-05 通过，2007/2009/2019 三次修正；现行 2019-08-26 第三次修正，
2020-01-01 施行，全法 73 条。本模块覆盖第二章「房地产开发用地」第8—24条
（第一节土地使用权出让第8—22条、第二节土地使用权划拨第23—24条）。

官方逐字原文核对自中国人大网现行全文，并与仓库固定镜像
`CnLawNational.N.Administrative.S021`（i_11—i_33）双向逐字一致。

建模口径：所有输出为 `CnLaw.Organization.FactStatus` 强克莱尼三值语义，
negated 主导 and、established 主导 or；「应当」羁束义务与「可以」裁量授权分列；
许可审批作必要条件 fail-closed，范围外与开放列举项外保持未定而不编码禁止；
金额统一以整数「分」比较；第22条「届满前一年」复用 `CnLaw.Kernel.TimePeriod.Ymd`
的 `subMonthsClamped?` 按公历月回溯，不硬编码天数。
-/

namespace CnLaw.Semantics.Administrative.UrbanRealEstate.LandUseGrantAndAllocation
open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_auxiliary "三值否定的确证条件"]
private theorem not_yes (a : FactStatus) : a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三值析取成立的确证条件"]
private theorem either_yes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取否决的确证条件"]
private theorem either_no (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取成立的确证条件"]
private theorem both_yes (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取否决的确证条件"]
private theorem both_no (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-! ## 第8条 土地使用权出让的定义 -/

/-- 本条是术语相对性锚点：仅指国家在国有土地上一定年限出让并收取出让金的行为。 -/
@[legal_model] def grantDefinition : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 8) "1"
        "土地使用权出让，是指国家将国有土地使用权（以下简称土地使用权）在一定年限内出让给土地使用者，由土地使用者向国家支付土地使用权出让金的行为。"
     methods := [.literal]
     conclusion := "出让以国有土地、一定年限与土地使用者支付出让金为定义要素。"
     scopeNote := "仅界定本法的土地使用权出让，不与划拨或集体土地经营性流转混同。" },
   fun stateLand fixedTerm premium => stateLand.and (fixedTerm.and premium)⟩

theorem grantDefinition_iff (s f p : FactStatus) :
    grantDefinition.expected s f p = .established ↔
      s = .established ∧ f = .established ∧ p = .established := by
  simp [grantDefinition, both_yes]

theorem grantDefinition_negated (s f p : FactStatus) (h : s = .negated) :
    grantDefinition.expected s f p = .negated := by
  cases s <;> cases f <;> cases p <;> simp [grantDefinition, FactStatus.and] at *

/-! ## 第9条 集体土地有偿出让的前置条件 -/

/-- 城市规划区内集体土地须经依法征收转为国有土地后方可有偿出让；法律另有规定或是否另有规定尚未查明时本条前置保持未定。 -/
@[legal_model] def collectiveGrantPermission : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 9) "1"
        "城市规划区内的集体所有的土地，经依法征收转为国有土地后，该幅国有土地的使用权方可有偿出让，但法律另有规定的除外。"
     methods := [.literal, .systematic]
     conclusion := "城市规划区内集体土地在法律无另有规定时，依法征收转为国有土地是有偿出让的必要条件；法律另有规定或是否另有规定尚未查明时保持未定。"
     scopeNote := "只核对本条前置，不认定征收决定合法性、补偿到位或例外条文（如《土地管理法》第63条集体经营性建设用地入市）的具体内容。"
     externalFacts := ["是否属于城市规划区内集体所有土地、是否已依法征收转为国有土地、法律是否另有规定。"] },
   fun urbanCollective expropriated otherLaw =>
     if urbanCollective = .established ∧ otherLaw = .negated then
       expropriated
     else .undetermined⟩

theorem collectiveGrantPermission_iff (u e o : FactStatus) :
    collectiveGrantPermission.expected u e o = .established ↔
      u = .established ∧ e = .established ∧ o = .negated := by
  cases u <;> cases e <;> cases o <;> decide

theorem collectiveGrantPermission_except (e : FactStatus) :
    collectiveGrantPermission.expected .established e .established = .undetermined := rfl

theorem collectiveGrantPermission_unknown_expropriation :
    collectiveGrantPermission.expected .established .undetermined .negated = .undetermined := rfl

theorem collectiveGrantPermission_unknown_other_law :
    collectiveGrantPermission.expected .established .negated .undetermined = .undetermined := rfl

theorem collectiveGrantPermission_negated :
    collectiveGrantPermission.expected .established .negated .negated = .negated := rfl

/-! ## 第10条 出让与三项规划的符合 -/

/-- 三项规划须同时符合，任一否决即否决，缺证保持未定。 -/
@[legal_model] def planningCompliance : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 10) "1"
        "土地使用权出让，必须符合土地利用总体规划、城市规划和年度建设用地计划。"
     methods := [.literal]
     conclusion := "土地利用总体规划、城市规划、年度建设用地计划三项为并列必要条件。"
     scopeNote := "规划内容合法性由外部核定；本模型不推定三项规划之间无冲突。" },
   fun landUsePlan cityPlan annualPlan =>
     landUsePlan.and (cityPlan.and annualPlan)⟩

theorem planningCompliance_iff (a b c : FactStatus) :
    planningCompliance.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established := by
  cases a <;> cases b <;> cases c <;> decide

theorem planningCompliance_negated (a b c : FactStatus) (h : b = .negated) :
    planningCompliance.expected a b c = .negated := by
  cases a <;> cases b <;> cases c <;> simp [planningCompliance, FactStatus.and] at *

/-! ## 第11条 房地产开发用地的年度出让总面积方案 -/

/-- 用于房地产开发时，须依省级以上控制指标拟订年度总面积方案并报国务院或省级人民政府批准。 -/
@[legal_model] def annualPlanApproval : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 11) "1"
        "县级以上地方人民政府出让土地使用权用于房地产开发的，须根据省级以上人民政府下达的控制指标拟订年度出让土地使用权总面积方案，按照国务院规定，报国务院或者省级人民政府批准。"
     methods := [.literal]
     conclusion := "拟订年度总面积方案与二择一批准机关共同构成开发用地出让的前置程序。"
     scopeNote := "仅用于房地产开发用地；报批层级按国务院规定确定，不预设具体层级。"
     externalFacts := ["控制指标、年度总面积方案内容及批准决定。"] },
   fun developmentUse indicatorPlan stateCouncil province =>
     if developmentUse = .established then
       indicatorPlan.and (stateCouncil.or province)
     else .undetermined⟩

theorem annualPlanApproval_iff (d i s p : FactStatus) :
    annualPlanApproval.expected d i s p = .established ↔
      d = .established ∧ i = .established ∧ (s = .established ∨ p = .established) := by
  cases d <;> cases i <;> cases s <;> cases p <;> decide

theorem annualPlanApproval_outside_scope (i s p : FactStatus) :
    annualPlanApproval.expected .negated i s p = .undetermined := rfl

/-! ## 第12条 出让方案拟定、批准与实施 -/

/-- 市、县土地管理部门会同三部门拟定方案，报有批准权的人民政府批准后实施。 -/
@[legal_model] def grantSchemeImplementation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 12) "1"
        "土地使用权出让，由市、县人民政府有计划、有步骤地进行。出让的每幅地块、用途、年限和其他条件，由市、县人民政府土地管理部门会同城市规划、建设、房产管理部门共同拟定方案，按照国务院规定，报经有批准权的人民政府批准后，由市、县人民政府土地管理部门实施。"
     methods := [.literal]
     conclusion := "会同拟定、有权政府批准与土地管理部门实施依原文顺序合取。"
     scopeNote := "不评价方案内容是否妥当，也不认定批准机关已依法确定。" },
   fun jointDraft approval implementation =>
     jointDraft.and (approval.and implementation)⟩

theorem grantSchemeImplementation_iff (j a m : FactStatus) :
    grantSchemeImplementation.expected j a m = .established ↔
      j = .established ∧ a = .established ∧ m = .established := by
  cases j <;> cases a <;> cases m <;> decide

/-- 第12条第2款将直辖县的权限配置转致直辖市人民政府规定，本模型不臆造其内容。 -/
@[legal_model] def municipalAuthorityRule : LegalModel FactStatus :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 12) "2"
        "直辖市的县人民政府及其有关部门行使前款规定的权限，由直辖市人民政府规定。"
     methods := [.literal]
     conclusion := "具体权限配置由直辖市人民政府规定，不在本条给出。"
     scopeNote := "授权转致条款恒为未定，须查直辖市人民政府现行规定后另行核定。" },
   .undetermined⟩

theorem municipalAuthorityRule_undetermined :
    municipalAuthorityRule.expected = .undetermined := rfl

/-! ## 第13条 出让方式、强制方式与协议最低价 -/

/-- 一般出让方式：拍卖、招标或者双方协议，三者为裁量许可的择一列举。 -/
@[legal_model] def grantMethodPermission : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "1"
        "土地使用权出让，可以采取拍卖、招标或者双方协议的方式。"
     methods := [.literal]
     conclusion := "一般情形下三种方式择一即可，属于「可以」的裁量授权而非强制义务。"
     scopeNote := "四类特定用地仍受本条第2款限制。" },
   fun auction tender agreement => (auction.or tender).or agreement⟩

theorem grantMethodPermission_iff (a t g : FactStatus) :
    grantMethodPermission.expected a t g = .established ↔
      a = .established ∨ t = .established ∨ g = .established := by
  cases a <;> cases t <;> cases g <;> decide

theorem grantMethodPermission_negated (a t g : FactStatus)
    (ha : a = .negated) (ht : t = .negated) (hg : g = .negated) :
    grantMethodPermission.expected a t g = .negated := by
  cases a <;> cases t <;> cases g <;> simp [grantMethodPermission, FactStatus.or] at *

/-- 商业、旅游、娱乐和豪华住宅用地有条件时必须采取拍卖或招标方式。 -/
@[legal_model] def restrictedUseMandatoryMethod : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "2"
        "商业、旅游、娱乐和豪华住宅用地，有条件的，必须采取拍卖、招标方式；没有条件，不能采取拍卖、招标方式的，可以采取双方协议的方式。"
     methods := [.literal]
     conclusion := "四类用地且具备条件时，拍卖或招标为羁束要求。"
     scopeNote := "「有条件」由外部核定；不具备条件时不由此推出协议出让必然合法。"
     externalFacts := ["地块是否属于四类用地、是否具备拍卖或招标条件。"] },
   fun restricted available auctionOrTender =>
     if restricted = .established ∧ available = .established then auctionOrTender else .undetermined⟩

theorem restrictedUseMandatoryMethod_iff (r a m : FactStatus) :
    restrictedUseMandatoryMethod.expected r a m = .established ↔
      r = .established ∧ a = .established ∧ m = .established := by
  cases r <;> cases a <;> cases m <;> decide

/-- 四类用地没有条件且不能采取拍卖、招标方式时，方可裁量采取双方协议方式。 -/
@[legal_model] def restrictedUseAgreementPermission : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "2"
        "商业、旅游、娱乐和豪华住宅用地，有条件的，必须采取拍卖、招标方式；没有条件，不能采取拍卖、招标方式的，可以采取双方协议的方式。"
     methods := [.literal]
     conclusion := "协议例外须同时具备没有条件与不能拍卖招标两项事实，且仍属裁量许可。"
     scopeNote := "只核本款协议例外前提，不代替本条第3款最低价与第12条批准程序。" },
   fun restricted noCondition cannotAuctionTender agreementChosen =>
     if (restricted.and (noCondition.and cannotAuctionTender)) = .established
     then agreementChosen else .undetermined⟩

theorem restrictedUseAgreementPermission_iff (r n c g : FactStatus) :
    restrictedUseAgreementPermission.expected r n c g = .established ↔
      r = .established ∧ n = .established ∧ c = .established ∧ g = .established := by
  cases r <;> cases n <;> cases c <;> cases g <;> decide

/-- 协议出让金低于国家规定最低价的禁止成立；金额以整数分精确比较，未核定保持未定。禁止规范恒等映射，不用 .not 倒置。 -/
@[legal_model] def agreementMinimumPriceBar : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "3"
        "采取双方协议方式出让土地使用权的出让金不得低于按国家规定所确定的最低价。"
     methods := [.literal]
     conclusion := "以协议出让金低于国家最低价为禁止成立触发器，等于最低价不触发禁止。"
     scopeNote := "只核本款价格下限，不核定国家规定的最低价具体数额，也不推定合同效力。"
     externalFacts := ["双方协议出让金与国家规定的最低价，统一折算为整数分。"] },
   fun premiumCents floorCents => match premiumCents, floorCents with
     | some premium, some floor =>
       if premium < floor then .established else .negated
     | _, _ => .undetermined⟩

theorem agreementMinimumPriceBar_iff (p f : Nat) :
    agreementMinimumPriceBar.expected (some p) (some f) = .established ↔ p < f := by
  by_cases h : p < f <;> simp [agreementMinimumPriceBar, h]

theorem agreementMinimumPriceBar_negated (p f : Nat) (h : f ≤ p) :
    agreementMinimumPriceBar.expected (some p) (some f) = .negated := by
  have hnot : ¬ p < f := by omega
  simp [agreementMinimumPriceBar, hnot]

theorem agreementMinimumPriceBar_unknown (f : Nat) :
    agreementMinimumPriceBar.expected none (some f) = .undetermined := rfl

/-! ## 第14条 出让最高年限的授权转致 -/

/-- 最高年限由国务院规定，本条不给定具体数值，恒为未定。 -/
@[legal_model] def maximumGrantTerm : LegalModel FactStatus :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 14) "1"
        "土地使用权出让最高年限由国务院规定。"
     methods := [.literal]
     conclusion := "具体最高年限由国务院规定，条文自身不提供可计算的年限。"
     scopeNote := "不得按住宅七十年、商业四十年等下位规则臆造本条数值。" },
   .undetermined⟩

theorem maximumGrantTerm_undetermined :
    maximumGrantTerm.expected = .undetermined := rfl

/-! ## 第15条 书面出让合同与法定签约主体 -/

/-- 出让须签订书面合同，且签约主体为市、县人民政府土地管理部门与土地使用者。 -/
@[legal_model] def writtenGrantContract : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 15) "1"
        "土地使用权出让，应当签订书面出让合同。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 15) "2"
       "土地使用权出让合同由市、县人民政府土地管理部门与土地使用者签订。",
       .relatedProvision, "第15条第2款限定法定签约主体。"⟩]
     conclusion := "书面形式与法定签约主体分别为羁束要求，二者合取决定合规。"
     scopeNote := "仅核合同形式与主体，不评价合同条款效力、登记或违约责任。" },
   fun grantApplicable writtenForm authorizedParties =>
     if grantApplicable = .established then writtenForm.and authorizedParties else .undetermined⟩

theorem writtenGrantContract_iff (g w p : FactStatus) :
    writtenGrantContract.expected g w p = .established ↔
      g = .established ∧ w = .established ∧ p = .established := by
  cases g <;> cases w <;> cases p <;> decide

/-! ## 第16条 土地使用者支付出让金与土地管理部门救济 -/

/-- 按合同约定支付出让金为土地使用者羁束义务。 -/
@[legal_model] def premiumPaymentDuty : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 16) "1"
        "土地使用者必须按照出让合同约定，支付土地使用权出让金；未按照出让合同约定支付土地使用权出让金的，土地管理部门有权解除合同，并可以请求违约赔偿。"
     methods := [.literal]
     conclusion := "本函数输出支付义务的履行合规状态；未按约支付是第16条救济的触发事实。"
     scopeNote := "不核定违约赔偿数额，也不代替第17条对向义务。" },
   fun contractDue paidAsAgreed =>
     if contractDue = .established then paidAsAgreed else .undetermined⟩

theorem premiumPaymentDuty_iff (d p : FactStatus) :
    premiumPaymentDuty.expected d p = .established ↔
      d = .established ∧ p = .established := by
  cases d <;> cases p <;> decide

theorem premiumPaymentDuty_outside_scope (p : FactStatus) :
    premiumPaymentDuty.expected .negated p = .undetermined := rfl

/-- 未按约支付时，解除权成立；违约赔偿请求权另以违约事实成立为条件，两项分列锁死。 -/
@[legal_model] def grantorRemedies : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 16) "1"
        "未按照出让合同约定支付土地使用权出让金的，土地管理部门有权解除合同，并可以请求违约赔偿。"
     methods := [.literal]
     conclusion := "解除权与违约赔偿请求权均以未按约支付为触发，但赔偿另须核定违约事实。"
     scopeNote := "「可以请求」为裁量授权，不编码为国家必须索赔。" },
   fun unpaidAsAgreed breach => (unpaidAsAgreed, unpaidAsAgreed.and breach)⟩

theorem grantorRemedies_components (u b : FactStatus) :
    (grantorRemedies.expected u b).1 = u ∧
    (grantorRemedies.expected u b).2 = u.and b := by
  exact ⟨rfl, rfl⟩

theorem grantorRemedies_damages_iff (u b : FactStatus) :
    (grantorRemedies.expected u b).2 = .established ↔
      u = .established ∧ b = .established := by
  cases u <;> cases b <;> decide

/-! ## 第17条 交付土地与土地使用者救济 -/

/-- 土地使用者按约支付后，土地管理部门按约交付土地的履行合规状态。 -/
@[legal_model] def landDeliveryCompliance : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 17) "1"
        "土地使用者按照出让合同约定支付土地使用权出让金的，市、县人民政府土地管理部门必须按照出让合同约定，提供出让的土地；未按照出让合同约定提供出让的土地的，土地使用者有权解除合同，由土地管理部门返还土地使用权出让金，土地使用者并可以请求违约赔偿。"
     methods := [.literal]
     conclusion := "按约支付是交付土地义务的前提，交付义务属羁束义务。"
     scopeNote := "不评价交付是否办理权属登记或存在权利瑕疵。" },
   fun paidAsAgreed deliveredAsAgreed =>
     if paidAsAgreed = .established then deliveredAsAgreed else .undetermined⟩

theorem landDeliveryCompliance_iff (p d : FactStatus) :
    landDeliveryCompliance.expected p d = .established ↔
      p = .established ∧ d = .established := by
  cases p <;> cases d <;> decide

/-- 已按约支付且未按约交付时，解除与返还成立；违约赔偿另须核定违约事实。 -/
@[legal_model] def userRemedies : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 17) "1"
        "未按照出让合同约定提供出让的土地的，土地使用者有权解除合同，由土地管理部门返还土地使用权出让金，土地使用者并可以请求违约赔偿。"
     methods := [.literal]
     conclusion := "解除与返还为一项羁束结果，违约赔偿为另一项裁量请求权，分别锁定。"
     scopeNote := "前提须同时具备按约支付与未按约交付，缺证保持未定。" },
   fun paidAsAgreed landNotDelivered breach =>
     let trigger := paidAsAgreed.and landNotDelivered
     (trigger, trigger.and breach)⟩

theorem userRemedies_components (p l b : FactStatus) :
    (userRemedies.expected p l b).1 = p.and l ∧
    (userRemedies.expected p l b).2 = (p.and l).and b := by
  exact ⟨rfl, rfl⟩

theorem userRemedies_rescission_iff (p l : FactStatus) :
    (userRemedies.expected p l .established).1 = .established ↔
      p = .established ∧ l = .established := by
  cases p <;> cases l <;> decide

/-! ## 第18条 改变出让合同约定土地用途 -/

/-- 改变用途须取得出让方与规划主管部门双方同意，签订变更协议或重签合同，并相应调整出让金。 -/
@[legal_model] def useChangeCondition : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 18) "1"
        "土地使用者需要改变土地使用权出让合同约定的土地用途的，必须取得出让方和市、县人民政府城市规划行政主管部门的同意，签订土地使用权出让合同变更协议或者重新签订土地使用权出让合同，相应调整土地使用权出让金。"
     methods := [.literal]
     conclusion := "双同意、变更或重签择一、出让金相应调整三项合取。"
     scopeNote := "不评价调整数额是否公允，也不推定城乡规划许可另行程序已满足。" },
   fun grantorConsent planningConsent amendment renewed premiumAdjusted =>
     grantorConsent.and
       (planningConsent.and ((amendment.or renewed).and premiumAdjusted))⟩

theorem useChangeCondition_iff (g p a r m : FactStatus) :
    useChangeCondition.expected g p a r m = .established ↔
      g = .established ∧ p = .established ∧
      (a = .established ∨ r = .established) ∧ m = .established := by
  cases g <;> cases p <;> cases a <;> cases r <;> cases m <;> decide

theorem useChangeCondition_missing_consent (p a r m : FactStatus) :
    useChangeCondition.expected .negated p a r m = .negated := by
  cases p <;> cases a <;> cases r <;> cases m <;> rfl

/-! ## 第19条 出让金上缴财政与用途 -/

/-- 出让金应当全部上缴财政、列入预算，投向限于城市基础设施建设与土地开发两类法定专项用途（可单投其一或兼投两者，且不得挪作两类以外用途）。 -/
@[legal_model] def premiumFiscalCompliance : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 19) "1"
        "土地使用权出让金应当全部上缴财政，列入预算，用于城市基础设施建设和土地开发。土地使用权出让金上缴和使用的具体办法由国务院规定。"
     methods := [.literal]
     conclusion := "全额上缴财政、列入预算，且资金投向城市基础设施建设或土地开发两类法定用途之一（或兼投两者）且无范围外挪用时，财政流向合规成立。"
     scopeNote := "「用于城市基础设施建设和土地开发」刻画允许投向的法定专项用途范围，不要求每笔出让金同时投入两项；具体预算科目与国务院具体办法由外部核定。"
     externalFacts := ["出让金是否全部上缴财政、是否列入预算、是否用于城市基础设施建设、是否用于土地开发、是否存在挪作上述两类以外用途的情形。"] },
   fun fullRemittance budgetIncluded infrastructure landDevelopment divertedOutside =>
     fullRemittance.and
       (budgetIncluded.and ((infrastructure.or landDevelopment).and divertedOutside.not))⟩

theorem premiumFiscalCompliance_iff (f b i l d : FactStatus) :
    premiumFiscalCompliance.expected f b i l d = .established ↔
      f = .established ∧ b = .established ∧
      (i = .established ∨ l = .established) ∧ d = .negated := by
  simp [premiumFiscalCompliance, both_yes, either_yes, not_yes]

theorem premiumFiscalCompliance_single_authorized_use :
    premiumFiscalCompliance.expected .established .established .established .negated .negated = .established ∧
    premiumFiscalCompliance.expected .established .established .negated .established .negated = .established := by
  decide

theorem premiumFiscalCompliance_diverted_negated (f b i l : FactStatus) :
    premiumFiscalCompliance.expected f b i l .established = .negated := by
  simp [premiumFiscalCompliance, FactStatus.not, both_no]

theorem premiumFiscalCompliance_undetermined_witness :
    premiumFiscalCompliance.expected .established .established .established .negated .undetermined = .undetermined := rfl

/-- 出让金上缴和使用具体办法转致国务院规定，本条不臆造其内容。 -/
@[legal_model] def premiumUseRegulation : LegalModel FactStatus :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 19) "1"
        "土地使用权出让金上缴和使用的具体办法由国务院规定。"
     methods := [.literal]
     conclusion := "具体办法由国务院规定，须另查现行有效规定。"
     scopeNote := "授权转致条款恒未定。" },
   .undetermined⟩

theorem premiumUseRegulation_undetermined :
    premiumUseRegulation.expected = .undetermined := rfl

/-! ## 第20条 届满前不收回原则与提前收回例外 -/

/-- 依法取得且在约定年限届满前，适用不收回原则；本函数输出原则范围是否成立。 -/
@[legal_model] def noEarlyRecoveryScope : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 20) "1"
        "国家对土地使用者依法取得的土地使用权，在出让合同约定的使用年限届满前不收回；在特殊情况下，根据社会公共利益的需要，可以依照法律程序提前收回，并根据土地使用者使用土地的实际年限和开发土地的实际情况给予相应的补偿。"
     methods := [.literal]
     conclusion := "不收回原则以依法取得且处于约定年限届满前为范围。"
     scopeNote := "本函数不否定后段例外；例外权限另由 earlyRecoveryAuthority 建模。" },
   fun lawfullyGranted withinTerm => lawfullyGranted.and withinTerm⟩

theorem noEarlyRecoveryScope_iff (g w : FactStatus) :
    noEarlyRecoveryScope.expected g w = .established ↔
      g = .established ∧ w = .established := by
  cases g <;> cases w <;> decide

/-- 提前收回权限：特殊情况、社会公共利益需要与依照法律程序三项合取，「可以」为裁量授权。 -/
@[legal_model] def earlyRecoveryAuthority : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 20) "1"
        "在特殊情况下，根据社会公共利益的需要，可以依照法律程序提前收回，并根据土地使用者使用土地的实际年限和开发土地的实际情况给予相应的补偿。"
     methods := [.literal]
     conclusion := "三项法定前提合取时提前收回权限成立，仍属裁量授权。"
     scopeNote := "「特殊情况」为开放概念，由外部核定；不推定必然作出收回决定。" },
   fun special publicInterest dueProcess =>
     special.and (publicInterest.and dueProcess)⟩

theorem earlyRecoveryAuthority_iff (s p d : FactStatus) :
    earlyRecoveryAuthority.expected s p d = .established ↔
      s = .established ∧ p = .established ∧ d = .established := by
  cases s <;> cases p <;> cases d <;> decide

/-- 提前收回时相应补偿以实际使用年限与开发实际情况两项外部核定事实为计算基础。 -/
@[legal_model] def earlyRecoveryCompensation : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 20) "1"
        "在特殊情况下，根据社会公共利益的需要，可以依照法律程序提前收回，并根据土地使用者使用土地的实际年限和开发土地的实际情况给予相应的补偿。"
     methods := [.literal]
     conclusion := "补偿基础由实际使用年限与开发实际情况两项并列事实构成。"
     scopeNote := "仅核本款补偿基础两要素，不代替提前收回权限判断；本条未给定补偿公式或数额，计算由外部规范核定，不臆造比例。" },
   fun actualYears developmentStatus => actualYears.and developmentStatus⟩

theorem earlyRecoveryCompensation_iff (y d : FactStatus) :
    earlyRecoveryCompensation.expected y d = .established ↔
      y = .established ∧ d = .established := by
  cases y <;> cases d <;> decide

/-! ## 第21条 土地灭失导致使用权终止 -/

/-- 以土地灭失事实为触发的终止效果：土地使用权存续时按土地是否灭失判断，不在存续范围内保持未定而不推定终止或不终止。 -/
@[legal_model] def terminationOnLandLoss : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 21) "1"
        "土地使用权因土地灭失而终止。"
     methods := [.literal]
     conclusion := "土地使用权存续时，土地灭失则本条终止效果成立，土地未灭失则不因本条终止；土地使用权未存续或存续未明时保持未定。"
     scopeNote := "仅在土地使用权存续范围内判断因土地灭失导致的终止；范围外保持未定，不处理征收、届满收回、注销登记等其他终止原因。"
     externalFacts := ["土地使用权是否依法存续、该幅土地是否已发生灭失。"] },
   fun grantActive landLost =>
     if grantActive = .established then landLost else .undetermined⟩

theorem terminationOnLandLoss_iff (g l : FactStatus) :
    terminationOnLandLoss.expected g l = .established ↔
      g = .established ∧ l = .established := by
  cases g <;> cases l <;> decide

theorem terminationOnLandLoss_outside_scope (l : FactStatus) :
    terminationOnLandLoss.expected .negated l = .undetermined := rfl

theorem terminationOnLandLoss_not_lost :
    terminationOnLandLoss.expected .established .negated = .negated := rfl

/-! ## 第22条 续期申请、批准、重新签约与无偿收回 -/

/-- 至迟于届满前一年申请续期：按公历月回溯十二个月，不折算固定天数；日期非法或缺证返回未定。 -/
@[legal_model] def renewalApplicationDeadline : LegalModel
    (Option Ymd → Option Ymd → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "1"
        "土地使用权出让合同约定的使用年限届满，土地使用者需要继续使用土地的，应当至迟于届满前一年申请续期，除根据社会公共利益需要收回该幅土地的，应当予以批准。"
     methods := [.literal]
     conclusion := "申请日不得晚于届满日按公历月回溯十二个月所得日期。"
     scopeNote := "仅核「至迟于届满前一年」的时点界限；节假日顺延、受理时点等由外部规范核定；住宅建设用地使用权届满自动续期另依后法《民法典》第359条第1款处理。"
     assumptions := ["一年按十二个完整公历月回溯，使用 TimePeriod.Ymd.subMonthsClamped?。"]
     externalFacts := ["出让合同约定年限届满日与续期申请日，均为合法公历日期。"] },
   fun expiry application needsContinued =>
     if needsContinued = .established then
       match expiry, application with
       | some e, some a =>
         if e.valid = true ∧ a.valid = true then
           match e.subMonthsClamped? 12 with
           | some d => FactStatus.ofBool (d.valid = true && Ymd.le a d)
           | none => .undetermined
         else .undetermined
       | _, _ => .undetermined
     else .undetermined⟩

theorem renewalApplicationDeadline_iff (expiry deadline application : Ymd)
    (he : expiry.valid = true) (hd : deadline.valid = true) (ha : application.valid = true)
    (hsub : expiry.subMonthsClamped? 12 = some deadline) :
    renewalApplicationDeadline.expected (some expiry) (some application) .established = .established ↔
      Ymd.le application deadline = true := by
  have hb (b : Bool) : FactStatus.ofBool b = .established ↔ b = true := by
    cases b <;> decide
  simp [renewalApplicationDeadline, he, ha, hsub, hd, hb]

/-- 具体边界：届满日 2040-06-30，至迟申请日 2039-06-30；次日 2039-07-01 即逾期。 -/
theorem renewalApplicationDeadline_boundary :
    renewalApplicationDeadline.expected
      (some { year := 2040, month := 6, day := 30 })
      (some { year := 2039, month := 6, day := 30 }) .established = .established ∧
    renewalApplicationDeadline.expected
      (some { year := 2040, month := 6, day := 30 })
      (some { year := 2039, month := 7, day := 1 }) .established = .negated := by
  decide

theorem renewalApplicationDeadline_missing_date (e : Ymd) :
    renewalApplicationDeadline.expected (some e) none .established = .undetermined := rfl

/-- 依时申请且非因社会公共利益需要收回时，续期批准义务成立；例外成立时本条不适用而保持未定。 -/
@[legal_model] def renewalApprovalDuty : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "1"
        "除根据社会公共利益需要收回该幅土地的，应当予以批准。"
     methods := [.literal]
     conclusion := "及时申请且无公共利益收回情形时，批准续期为羁束义务。"
     scopeNote := "公共利益收回例外成立时，本条批准义务不适用，保持未定而不编码为不批准。" },
   fun timelyApplication publicInterestRecovery =>
     if timelyApplication = .established ∧ publicInterestRecovery = .negated
     then .established else .undetermined⟩

theorem renewalApprovalDuty_iff (t p : FactStatus) :
    renewalApprovalDuty.expected t p = .established ↔
      t = .established ∧ p = .negated := by
  cases t <;> cases p <;> decide

theorem renewalApprovalDuty_public_interest_except (t : FactStatus) :
    renewalApprovalDuty.expected t .established = .undetermined := by
  cases t <;> rfl

/-- 经批准准予续期后，重新签订出让合同并依照规定支付出让金两项合取。 -/
@[legal_model] def renewalContractDuty : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "1"
        "经批准准予续期的，应当重新签订土地使用权出让合同，依照规定支付土地使用权出让金。"
     methods := [.literal]
     conclusion := "准予续期后重签合同与按规定支付出让金均为羁束义务。"
     scopeNote := "不核定续期出让金具体数额，亦不推定按规定支付已完成。" },
   fun approvalGranted newContract premiumPaid =>
     if approvalGranted = .established then newContract.and premiumPaid else .undetermined⟩

theorem renewalContractDuty_iff (a n p : FactStatus) :
    renewalContractDuty.expected a n p = .established ↔
      a = .established ∧ n = .established ∧ p = .established := by
  cases a <;> cases n <;> cases p <;> decide

/-- 非住宅建设用地出让合同约定的使用年限届满后，未申请续期或者申请续期未获批准的，二者择一触发国家无偿收回；
未届满、属于住宅建设用地（依后法《民法典》第359条第1款自动续期）或用途/届满未明时，本款不直接导出无偿收回而保持未定。 -/
@[legal_model] def stateFreeRecovery : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "2"
        "土地使用权出让合同约定的使用年限届满，土地使用者未申请续期或者虽申请续期但依照前款规定未获批准的，土地使用权由国家无偿收回。"
     methods := [.literal, .systematic]
     conclusion := "仅在出让合同约定年限已届满且属于非住宅建设用地时，未申请续期或申请未获批准二择一成立即触发无偿收回；住宅建设用地届满依后法《民法典》第359条第1款自动续期，本款保持未定。"
     scopeNote := "显式限定适用边界为已届满的非住宅建设用地：未届满（提前收回另见第20条）、住宅建设用地（依《民法典》第359条第1款自动续期，参见仓内 UsufructHabitationPossession 模块）及用途或届满未明情形均返回未定，避免单法条文直接导出与后法冲突的无偿收回结论。"
     externalFacts := ["出让合同约定的使用年限是否已届满、是否属于非住宅建设用地（住宅建设用地适用《民法典》第359条第1款自动续期）、土地使用者是否未申请续期、虽申请续期是否未获批准。"] },
   fun expired nonResidential noApplication denied =>
     if expired = .established ∧ nonResidential = .established then
       noApplication.or denied
     else .undetermined⟩

theorem stateFreeRecovery_iff (e nr n d : FactStatus) :
    stateFreeRecovery.expected e nr n d = .established ↔
      e = .established ∧ nr = .established ∧ (n = .established ∨ d = .established) := by
  cases e <;> cases nr <;> cases n <;> cases d <;> decide

theorem stateFreeRecovery_negated (n d : FactStatus)
    (hn : n = .negated) (hd : d = .negated) :
    stateFreeRecovery.expected .established .established n d = .negated := by
  cases n <;> cases d <;> simp [stateFreeRecovery, FactStatus.or] at *

theorem stateFreeRecovery_residential_undetermined (n d : FactStatus) :
    stateFreeRecovery.expected .established .negated n d = .undetermined := rfl

theorem stateFreeRecovery_nonresidential_unapplied :
    stateFreeRecovery.expected .established .established .established .negated = .established := rfl

theorem stateFreeRecovery_unknown_use (n d : FactStatus) :
    stateFreeRecovery.expected .established .undetermined n d = .undetermined := rfl

theorem stateFreeRecovery_not_expired (nr n d : FactStatus) :
    stateFreeRecovery.expected .negated nr n d = .undetermined := rfl

theorem stateFreeRecovery_undetermined_witness :
    stateFreeRecovery.expected .established .established .negated .undetermined = .undetermined := rfl

/-! ## 第23条 划拨定义与无使用期限限制 -/

/-- 划拨以县级以上人民政府依法批准为前提，交付方式为缴纳补偿安置等费用后交付或无偿交付的择一。 -/
@[legal_model] def allocationDefinition : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 23) "1"
        "土地使用权划拨，是指县级以上人民政府依法批准，在土地使用者缴纳补偿、安置等费用后将该幅土地交付其使用，或者将土地使用权无偿交付给土地使用者使用的行为。"
     methods := [.literal]
     conclusion := "县级以上政府依法批准与两种交付方式择一构成划拨定义。"
     scopeNote := "补偿安置费用具体标准不在本条给定，须外部核定。" },
   fun approval paidDelivery freeDelivery =>
     approval.and (paidDelivery.or freeDelivery)⟩

theorem allocationDefinition_iff (a p f : FactStatus) :
    allocationDefinition.expected a p f = .established ↔
      a = .established ∧ (p = .established ∨ f = .established) := by
  cases a <;> cases p <;> cases f <;> decide

/-- 依法以划拨方式取得且法律、行政法规无另行规定时，无使用期限限制；例外成立时本条保持未定。 -/
@[legal_model] def allocationNoTermLimit : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 23) "2"
        "依照本法规定以划拨方式取得土地使用权的，除法律、行政法规另有规定外，没有使用期限的限制。"
     methods := [.literal]
     conclusion := "无期限限制是划拨取得的默认属性，但以法律、行政法规无另行规定为条件。"
     scopeNote := "另有规定成立时本条不适用而保持未定，不反向编码为有期限。" },
   fun allocatedLawfully otherLawTermLimit =>
     if allocatedLawfully = .established then
       if otherLawTermLimit = .established then .undetermined else otherLawTermLimit.not
     else .undetermined⟩

theorem allocationNoTermLimit_iff (a o : FactStatus) :
    allocationNoTermLimit.expected a o = .established ↔
      a = .established ∧ o = .negated := by
  cases a <;> cases o <;> decide

theorem allocationNoTermLimit_other_law_except :
    allocationNoTermLimit.expected .established .established = .undetermined := rfl

/-! ## 第24条 划拨用地范围（开放列举） -/

/-- 四类列明用地及法律、行政法规规定的其他用地，均须确属必需并经县级以上人民政府依法批准。开放列举项外保持未定。 -/
@[legal_model] def allocationPermission : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 24) "1"
        "下列建设用地的土地使用权，确属必需的，可以由县级以上人民政府依法批准划拨："
     methods := [.literal, .systematic]
     conclusion := "法定用地范围、确属必需与县级以上政府批准三项合取，划拨许可属裁量授权。"
     scopeNote := "第（一）至（四）项及第（四）项「法律、行政法规规定的其他用地」属开放列举，不建封闭枚举；具体归类由外部核定。"
     externalFacts := ["用地是否属于第24条列举或法律、行政法规规定的其他用地、是否确属必需、批准决定。"] },
   fun statutoryCategory genuineNecessity approval =>
     (statutoryCategory.and genuineNecessity).and approval⟩

theorem allocationPermission_iff (c n a : FactStatus) :
    allocationPermission.expected c n a = .established ↔
      c = .established ∧ n = .established ∧ a = .established := by
  cases c <;> cases n <;> cases a <;> decide

theorem allocationPermission_unknown_category :
    allocationPermission.expected .undetermined .established .established = .undetermined := rfl

theorem allocationPermission_negated_necessity (c a : FactStatus) :
    allocationPermission.expected c .negated a = .negated := by
  cases c <;> cases a <;> rfl

/-! ## NormVerify 法条对照投影（第8—24条） -/

/-! ## 条号锁定与未定传播见证（抗变异校验） -/

theorem grantDefinition_provision_article : grantDefinition.provision.article = .ordinary 8 := by decide
theorem collectiveGrantPermission_provision_article : collectiveGrantPermission.provision.article = .ordinary 9 := by decide
theorem planningCompliance_provision_article : planningCompliance.provision.article = .ordinary 10 := by decide
theorem annualPlanApproval_provision_article : annualPlanApproval.provision.article = .ordinary 11 := by decide
theorem grantSchemeImplementation_provision_article : grantSchemeImplementation.provision.article = .ordinary 12 := by decide
theorem municipalAuthorityRule_provision_article : municipalAuthorityRule.provision.article = .ordinary 12 := by decide
theorem grantMethodPermission_provision_article : grantMethodPermission.provision.article = .ordinary 13 := by decide
theorem restrictedUseMandatoryMethod_provision_article : restrictedUseMandatoryMethod.provision.article = .ordinary 13 := by decide
theorem restrictedUseAgreementPermission_provision_article : restrictedUseAgreementPermission.provision.article = .ordinary 13 := by decide
theorem agreementMinimumPriceBar_provision_article : agreementMinimumPriceBar.provision.article = .ordinary 13 := by decide
theorem maximumGrantTerm_provision_article : maximumGrantTerm.provision.article = .ordinary 14 := by decide
theorem writtenGrantContract_provision_article : writtenGrantContract.provision.article = .ordinary 15 := by decide
theorem premiumPaymentDuty_provision_article : premiumPaymentDuty.provision.article = .ordinary 16 := by decide
theorem grantorRemedies_provision_article : grantorRemedies.provision.article = .ordinary 16 := by decide
theorem landDeliveryCompliance_provision_article : landDeliveryCompliance.provision.article = .ordinary 17 := by decide
theorem userRemedies_provision_article : userRemedies.provision.article = .ordinary 17 := by decide
theorem useChangeCondition_provision_article : useChangeCondition.provision.article = .ordinary 18 := by decide
theorem premiumFiscalCompliance_provision_article : premiumFiscalCompliance.provision.article = .ordinary 19 := by decide
theorem premiumUseRegulation_provision_article : premiumUseRegulation.provision.article = .ordinary 19 := by decide
theorem noEarlyRecoveryScope_provision_article : noEarlyRecoveryScope.provision.article = .ordinary 20 := by decide
theorem earlyRecoveryAuthority_provision_article : earlyRecoveryAuthority.provision.article = .ordinary 20 := by decide
theorem earlyRecoveryCompensation_provision_article : earlyRecoveryCompensation.provision.article = .ordinary 20 := by decide
theorem terminationOnLandLoss_provision_article : terminationOnLandLoss.provision.article = .ordinary 21 := by decide
theorem renewalApplicationDeadline_provision_article : renewalApplicationDeadline.provision.article = .ordinary 22 := by decide
theorem renewalApprovalDuty_provision_article : renewalApprovalDuty.provision.article = .ordinary 22 := by decide
theorem renewalContractDuty_provision_article : renewalContractDuty.provision.article = .ordinary 22 := by decide
theorem stateFreeRecovery_provision_article : stateFreeRecovery.provision.article = .ordinary 22 := by decide
theorem allocationDefinition_provision_article : allocationDefinition.provision.article = .ordinary 23 := by decide
theorem allocationNoTermLimit_provision_article : allocationNoTermLimit.provision.article = .ordinary 23 := by decide
theorem allocationPermission_provision_article : allocationPermission.provision.article = .ordinary 24 := by decide

theorem planningCompliance_undetermined_witness :
    planningCompliance.expected .undetermined .established .established = .undetermined := rfl

theorem grantSchemeImplementation_undetermined_witness :
    grantSchemeImplementation.expected .undetermined .established .established = .undetermined := rfl

theorem restrictedUseMandatoryMethod_undetermined_witness :
    restrictedUseMandatoryMethod.expected .undetermined .established .established = .undetermined := rfl

theorem restrictedUseAgreementPermission_undetermined_witness :
    restrictedUseAgreementPermission.expected .undetermined .established .established .established = .undetermined := rfl

theorem writtenGrantContract_undetermined_witness :
    writtenGrantContract.expected .undetermined .established .established = .undetermined := rfl

-- PROJECTION_BLOCK_START

@[legal_model, legal_non_action] inductive LandUseGrantNormClause where
  | art8p1s0
  | art9p1s0
  | art10p1s0
  | art11p1s0
  | art12p1s0
  | art12p2s0
  | art13p1s0
  | art13p2s0
  | art13p2s1
  | art13p3s0
  | art14p1s0
  | art15p1s0
  | art15p2s0
  | art16p1s0
  | art16p1s1
  | art17p1s0
  | art17p1s1
  | art18p1s0
  | art19p1s0
  | art19p1s1
  | art20p1s0
  | art20p1s1
  | art21p1s0
  | art22p1s0
  | art22p1s1
  | art22p1s2
  | art22p2s0
  | art23p1s0
  | art23p2s0
  | art24p1s0
  | art24p1i1
  | art24p1i2
  | art24p1i3
  | art24p1i4
  deriving DecidableEq

@[legal_model] def art8p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 8) "1" "土地使用权出让，是指国家将国有土地使用权（以下简称土地使用权）在一定年限内出让给土地使用者，由土地使用者向国家支付土地使用权出让金的行为。").literalModel
    "核对第8条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art8p1s0]

@[legal_model] def art8p1s0Mapping : LegalModel.EnumerationMapping art8p1s0Model :=
  art8p1s0Model.mapSingleExplicit "土地使用权出让，是指国家将国有土地使用权（以下简称土地使用权）在一定年限内出让给土地使用者，由土地使用者向国家支付土地使用权出让金的行为" [.art8p1s0]

@[norm_projection] def art8p1s0Projection : LegalModel.EnumerationProjection art8p1s0Model :=
  art8p1s0Mapping.statement .composition "国家"
    (decode := art8p1s0Mapping.decodeExact "土地使用权出让是指国家将国有土地使用权在一定年限内出让给土地使用者，由土地使用者向国家支付土地使用权出让金的行为" "土地使用权出让，是指国家将国有土地使用权（以下简称土地使用权）在一定年限内出让给土地使用者，由土地使用者向国家支付土地使用权出让金的行为")
    (proceduralTiming := some "一定年限内")

@[legal_model] def art9p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 9) "1" "城市规划区内的集体所有的土地，经依法征收转为国有土地后，该幅国有土地的使用权方可有偿出让，但法律另有规定的除外。").literalModel
    "核对第9条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art9p1s0]

@[legal_model] def art9p1s0Mapping : LegalModel.EnumerationMapping art9p1s0Model :=
  art9p1s0Model.mapSingleExplicit "城市规划区内的集体所有的土地，经依法征收转为国有土地后，该幅国有土地的使用权方可有偿出让，但法律另有规定的除外" [.art9p1s0]

@[norm_projection] def art9p1s0Projection : LegalModel.EnumerationProjection art9p1s0Model :=
  art9p1s0Mapping.statement .permission "国家"
    (decode := art9p1s0Mapping.decodeExact "城市规划区内的集体所有的土地，经依法征收转为国有土地后，该幅国有土地的使用权方可有偿出让" "城市规划区内的集体所有的土地，经依法征收转为国有土地后，该幅国有土地的使用权方可有偿出让，但法律另有规定的除外")
    (prerequisites := ["城市规划区内的集体所有的土地", "经依法征收转为国有土地后"])
    (exceptions := ["法律另有规定的除外"])

@[legal_model] def art10p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 10) "1" "土地使用权出让，必须符合土地利用总体规划、城市规划和年度建设用地计划。").literalModel
    "核对第10条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art10p1s0]

@[legal_model] def art10p1s0Mapping : LegalModel.EnumerationMapping art10p1s0Model :=
  art10p1s0Model.mapSingleExplicit "土地使用权出让，必须符合土地利用总体规划、城市规划和年度建设用地计划" [.art10p1s0]

@[norm_projection] def art10p1s0Projection : LegalModel.EnumerationProjection art10p1s0Model :=
  art10p1s0Mapping.statement .duty "土地使用权出让方"
    (decode := art10p1s0Mapping.decodeExact "土地使用权出让，必须符合土地利用总体规划、城市规划和年度建设用地计划" "土地使用权出让，必须符合土地利用总体规划、城市规划和年度建设用地计划")

@[legal_model] def art11p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 11) "1" "县级以上地方人民政府出让土地使用权用于房地产开发的，须根据省级以上人民政府下达的控制指标拟订年度出让土地使用权总面积方案，按照国务院规定，报国务院或者省级人民政府批准。").literalModel
    "核对第11条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art11p1s0]

@[legal_model] def art11p1s0Mapping : LegalModel.EnumerationMapping art11p1s0Model :=
  art11p1s0Model.mapSingleExplicit "县级以上地方人民政府出让土地使用权用于房地产开发的，须根据省级以上人民政府下达的控制指标拟订年度出让土地使用权总面积方案，按照国务院规定，报国务院或者省级人民政府批准" [.art11p1s0]

@[norm_projection] def art11p1s0Projection : LegalModel.EnumerationProjection art11p1s0Model :=
  art11p1s0Mapping.statement .procedure "县级以上地方人民政府"
    (decode := art11p1s0Mapping.decodeExact "出让土地使用权用于房地产开发的，须根据省级以上人民政府下达的控制指标拟订年度出让土地使用权总面积方案，按照国务院规定，报国务院或者省级人民政府批准" "县级以上地方人民政府出让土地使用权用于房地产开发的，须根据省级以上人民政府下达的控制指标拟订年度出让土地使用权总面积方案，按照国务院规定，报国务院或者省级人民政府批准")
    (prerequisites := ["出让土地使用权用于房地产开发的"])

@[legal_model] def art12p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 12) "1" "土地使用权出让，由市、县人民政府有计划、有步骤地进行。出让的每幅地块、用途、年限和其他条件，由市、县人民政府土地管理部门会同城市规划、建设、房产管理部门共同拟定方案，按照国务院规定，报经有批准权的人民政府批准后，由市、县人民政府土地管理部门实施。").literalModel
    "核对第12条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art12p1s0]

@[legal_model] def art12p1s0Mapping : LegalModel.EnumerationMapping art12p1s0Model :=
  art12p1s0Model.mapSingleExplicit "土地使用权出让，由市、县人民政府有计划、有步骤地进行。出让的每幅地块、用途、年限和其他条件，由市、县人民政府土地管理部门会同城市规划、建设、房产管理部门共同拟定方案，按照国务院规定，报经有批准权的人民政府批准后，由市、县人民政府土地管理部门实施" [.art12p1s0]

@[norm_projection] def art12p1s0Projection : LegalModel.EnumerationProjection art12p1s0Model :=
  art12p1s0Mapping.statement .procedure "市、县人民政府"
    (decode := art12p1s0Mapping.decodeExact "土地使用权出让，由市、县人民政府有计划、有步骤地进行。出让的每幅地块、用途、年限和其他条件，由市、县人民政府土地管理部门会同城市规划、建设、房产管理部门共同拟定方案，按照国务院规定，报经有批准权的人民政府批准后，由市、县人民政府土地管理部门实施" "土地使用权出让，由市、县人民政府有计划、有步骤地进行。出让的每幅地块、用途、年限和其他条件，由市、县人民政府土地管理部门会同城市规划、建设、房产管理部门共同拟定方案，按照国务院规定，报经有批准权的人民政府批准后，由市、县人民政府土地管理部门实施")

@[legal_model] def art12p2s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 12) "2" "直辖市的县人民政府及其有关部门行使前款规定的权限，由直辖市人民政府规定。").literalModel
    "核对第12条第2款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art12p2s0]

@[legal_model] def art12p2s0Mapping : LegalModel.EnumerationMapping art12p2s0Model :=
  art12p2s0Model.mapSingleExplicit "直辖市的县人民政府及其有关部门行使前款规定的权限，由直辖市人民政府规定" [.art12p2s0]

@[norm_projection] def art12p2s0Projection : LegalModel.EnumerationProjection art12p2s0Model :=
  art12p2s0Mapping.statement .authority "直辖市人民政府"
    (decode := art12p2s0Mapping.decodeExact "规定直辖市的县人民政府及其有关部门行使前款规定的权限" "直辖市的县人民政府及其有关部门行使前款规定的权限，由直辖市人民政府规定")

@[legal_model] def art13p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "1" "土地使用权出让，可以采取拍卖、招标或者双方协议的方式。").literalModel
    "核对第13条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art13p1s0]

@[legal_model] def art13p1s0Mapping : LegalModel.EnumerationMapping art13p1s0Model :=
  art13p1s0Model.mapSingleExplicit "土地使用权出让，可以采取拍卖、招标或者双方协议的方式" [.art13p1s0]

@[norm_projection] def art13p1s0Projection : LegalModel.EnumerationProjection art13p1s0Model :=
  art13p1s0Mapping.statement .permission "土地使用权出让方"
    (decode := art13p1s0Mapping.decodeExact "采取拍卖、招标或者双方协议的方式出让土地使用权" "土地使用权出让，可以采取拍卖、招标或者双方协议的方式")

@[legal_model] def art13p2s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "2" "商业、旅游、娱乐和豪华住宅用地，有条件的，必须采取拍卖、招标方式；").literalModel
    "核对第13条第2款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art13p2s0]

@[legal_model] def art13p2s0Mapping : LegalModel.EnumerationMapping art13p2s0Model :=
  art13p2s0Model.mapSingleExplicit "商业、旅游、娱乐和豪华住宅用地，有条件的，必须采取拍卖、招标方式；" [.art13p2s0]

@[norm_projection] def art13p2s0Projection : LegalModel.EnumerationProjection art13p2s0Model :=
  art13p2s0Mapping.statement .duty "商业、旅游、娱乐和豪华住宅用地出让方"
    (decode := art13p2s0Mapping.decodeExact "有条件的必须采取拍卖、招标方式" "商业、旅游、娱乐和豪华住宅用地，有条件的，必须采取拍卖、招标方式；")
    (prerequisites := ["有条件的"])
    (territorialScope := some "商业、旅游、娱乐和豪华住宅用地")

@[legal_model] def art13p2s1Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "2" "没有条件，不能采取拍卖、招标方式的，可以采取双方协议的方式。").literalModel
    "核对第13条第2款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art13p2s1]

@[legal_model] def art13p2s1Mapping : LegalModel.EnumerationMapping art13p2s1Model :=
  art13p2s1Model.mapSingleExplicit "没有条件，不能采取拍卖、招标方式的，可以采取双方协议的方式" [.art13p2s1]

@[norm_projection] def art13p2s1Projection : LegalModel.EnumerationProjection art13p2s1Model :=
  art13p2s1Mapping.statement .permission "商业、旅游、娱乐和豪华住宅用地出让方"
    (decode := art13p2s1Mapping.decodeExact "采取双方协议的方式" "没有条件，不能采取拍卖、招标方式的，可以采取双方协议的方式")
    (prerequisites := ["没有条件，不能采取拍卖、招标方式的"])
    (territorialScope := some "商业、旅游、娱乐和豪华住宅用地")

@[legal_model] def art13p3s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 13) "3" "采取双方协议方式出让土地使用权的出让金不得低于按国家规定所确定的最低价。").literalModel
    "核对第13条第3款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art13p3s0]

@[legal_model] def art13p3s0Mapping : LegalModel.EnumerationMapping art13p3s0Model :=
  art13p3s0Model.mapSingleExplicit "采取双方协议方式出让土地使用权的出让金不得低于按国家规定所确定的最低价" [.art13p3s0]

@[norm_projection] def art13p3s0Projection : LegalModel.EnumerationProjection art13p3s0Model :=
  art13p3s0Mapping.statement .prohibition "出让方"
    (decode := art13p3s0Mapping.decodeExact "出让金不得低于按国家规定所确定的最低价" "采取双方协议方式出让土地使用权的出让金不得低于按国家规定所确定的最低价")
    (prerequisites := ["采取双方协议方式出让土地使用权"])
    (quantityConstraint := some "不得低于按国家规定所确定的最低价")

@[legal_model] def art14p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 14) "1" "土地使用权出让最高年限由国务院规定。").literalModel
    "核对第14条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art14p1s0]

@[legal_model] def art14p1s0Mapping : LegalModel.EnumerationMapping art14p1s0Model :=
  art14p1s0Model.mapSingleExplicit "土地使用权出让最高年限由国务院规定" [.art14p1s0]

@[norm_projection] def art14p1s0Projection : LegalModel.EnumerationProjection art14p1s0Model :=
  art14p1s0Mapping.statement .authority "国务院"
    (decode := art14p1s0Mapping.decodeExact "规定土地使用权出让最高年限" "土地使用权出让最高年限由国务院规定")

@[legal_model] def art15p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 15) "1" "土地使用权出让，应当签订书面出让合同。").literalModel
    "核对第15条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art15p1s0]

@[legal_model] def art15p1s0Mapping : LegalModel.EnumerationMapping art15p1s0Model :=
  art15p1s0Model.mapSingleExplicit "土地使用权出让，应当签订书面出让合同" [.art15p1s0]

@[norm_projection] def art15p1s0Projection : LegalModel.EnumerationProjection art15p1s0Model :=
  art15p1s0Mapping.statement .duty "土地使用权出让方与受让方"
    (decode := art15p1s0Mapping.decodeExact "签订书面出让合同" "土地使用权出让，应当签订书面出让合同")
    (prerequisites := ["土地使用权出让"])

@[legal_model] def art15p2s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 15) "2" "土地使用权出让合同由市、县人民政府土地管理部门与土地使用者签订。").literalModel
    "核对第15条第2款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art15p2s0]

@[legal_model] def art15p2s0Mapping : LegalModel.EnumerationMapping art15p2s0Model :=
  art15p2s0Model.mapSingleExplicit "土地使用权出让合同由市、县人民政府土地管理部门与土地使用者签订" [.art15p2s0]

@[norm_projection] def art15p2s0Projection : LegalModel.EnumerationProjection art15p2s0Model :=
  art15p2s0Mapping.statement .duty "市、县人民政府土地管理部门与土地使用者"
    (decode := art15p2s0Mapping.decodeExact "签订土地使用权出让合同" "土地使用权出让合同由市、县人民政府土地管理部门与土地使用者签订")

@[legal_model] def art16p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 16) "1" "土地使用者必须按照出让合同约定，支付土地使用权出让金；").literalModel
    "核对第16条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art16p1s0]

@[legal_model] def art16p1s0Mapping : LegalModel.EnumerationMapping art16p1s0Model :=
  art16p1s0Model.mapSingleExplicit "土地使用者必须按照出让合同约定，支付土地使用权出让金；" [.art16p1s0]

@[norm_projection] def art16p1s0Projection : LegalModel.EnumerationProjection art16p1s0Model :=
  art16p1s0Mapping.statement .duty "土地使用者"
    (decode := art16p1s0Mapping.decodeExact "按照出让合同约定支付土地使用权出让金" "土地使用者必须按照出让合同约定，支付土地使用权出让金；")

@[legal_model] def art16p1s1Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 16) "1" "未按照出让合同约定支付土地使用权出让金的，土地管理部门有权解除合同，并可以请求违约赔偿。").literalModel
    "核对第16条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art16p1s1]

@[legal_model] def art16p1s1Mapping : LegalModel.EnumerationMapping art16p1s1Model :=
  art16p1s1Model.mapSingleExplicit "未按照出让合同约定支付土地使用权出让金的，土地管理部门有权解除合同，并可以请求违约赔偿" [.art16p1s1]

@[norm_projection] def art16p1s1Projection : LegalModel.EnumerationProjection art16p1s1Model :=
  art16p1s1Mapping.statement .authority "土地管理部门"
    (decode := art16p1s1Mapping.decodeExact "解除合同并请求违约赔偿" "未按照出让合同约定支付土地使用权出让金的，土地管理部门有权解除合同，并可以请求违约赔偿")
    (prerequisites := ["土地使用者未按照出让合同约定支付土地使用权出让金"])

@[legal_model] def art17p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 17) "1" "土地使用者按照出让合同约定支付土地使用权出让金的，市、县人民政府土地管理部门必须按照出让合同约定，提供出让的土地；").literalModel
    "核对第17条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art17p1s0]

@[legal_model] def art17p1s0Mapping : LegalModel.EnumerationMapping art17p1s0Model :=
  art17p1s0Model.mapSingleExplicit "土地使用者按照出让合同约定支付土地使用权出让金的，市、县人民政府土地管理部门必须按照出让合同约定，提供出让的土地；" [.art17p1s0]

@[norm_projection] def art17p1s0Projection : LegalModel.EnumerationProjection art17p1s0Model :=
  art17p1s0Mapping.statement .duty "市、县人民政府土地管理部门"
    (decode := art17p1s0Mapping.decodeExact "按照出让合同约定提供出让的土地" "土地使用者按照出让合同约定支付土地使用权出让金的，市、县人民政府土地管理部门必须按照出让合同约定，提供出让的土地；")
    (prerequisites := ["土地使用者按照出让合同约定支付土地使用权出让金"])

@[legal_model] def art17p1s1Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 17) "1" "未按照出让合同约定提供出让的土地的，土地使用者有权解除合同，由土地管理部门返还土地使用权出让金，土地使用者并可以请求违约赔偿。").literalModel
    "核对第17条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art17p1s1]

@[legal_model] def art17p1s1Mapping : LegalModel.EnumerationMapping art17p1s1Model :=
  art17p1s1Model.mapSingleExplicit "未按照出让合同约定提供出让的土地的，土地使用者有权解除合同，由土地管理部门返还土地使用权出让金，土地使用者并可以请求违约赔偿" [.art17p1s1]

@[norm_projection] def art17p1s1Projection : LegalModel.EnumerationProjection art17p1s1Model :=
  art17p1s1Mapping.statement .right "土地使用者"
    (decode := art17p1s1Mapping.decodeExact "解除合同、请求返还出让金并请求违约赔偿" "未按照出让合同约定提供出让的土地的，土地使用者有权解除合同，由土地管理部门返还土地使用权出让金，土地使用者并可以请求违约赔偿")
    (prerequisites := ["土地管理部门未按照出让合同约定提供出让的土地"])

@[legal_model] def art18p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 18) "1" "土地使用者需要改变土地使用权出让合同约定的土地用途的，必须取得出让方和市、县人民政府城市规划行政主管部门的同意，签订土地使用权出让合同变更协议或者重新签订土地使用权出让合同，相应调整土地使用权出让金。").literalModel
    "核对第18条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art18p1s0]

@[legal_model] def art18p1s0Mapping : LegalModel.EnumerationMapping art18p1s0Model :=
  art18p1s0Model.mapSingleExplicit "土地使用者需要改变土地使用权出让合同约定的土地用途的，必须取得出让方和市、县人民政府城市规划行政主管部门的同意，签订土地使用权出让合同变更协议或者重新签订土地使用权出让合同，相应调整土地使用权出让金" [.art18p1s0]

@[norm_projection] def art18p1s0Projection : LegalModel.EnumerationProjection art18p1s0Model :=
  art18p1s0Mapping.statement .duty "土地使用者"
    (decode := art18p1s0Mapping.decodeExact "取得同意、签订变更协议或重新签订合同并调整出让金" "土地使用者需要改变土地使用权出让合同约定的土地用途的，必须取得出让方和市、县人民政府城市规划行政主管部门的同意，签订土地使用权出让合同变更协议或者重新签订土地使用权出让合同，相应调整土地使用权出让金")
    (prerequisites := ["需要改变土地使用权出让合同约定的土地用途"])

@[legal_model] def art19p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 19) "1" "土地使用权出让金应当全部上缴财政，列入预算，用于城市基础设施建设和土地开发。").literalModel
    "核对第19条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art19p1s0]

@[legal_model] def art19p1s0Mapping : LegalModel.EnumerationMapping art19p1s0Model :=
  art19p1s0Model.mapSingleExplicit "土地使用权出让金应当全部上缴财政，列入预算，用于城市基础设施建设和土地开发" [.art19p1s0]

@[norm_projection] def art19p1s0Projection : LegalModel.EnumerationProjection art19p1s0Model :=
  art19p1s0Mapping.statement .duty "土地使用权出让金收取机关"
    (decode := art19p1s0Mapping.decodeExact "将出让金全部上缴财政，列入预算，用于城市基础设施建设和土地开发" "土地使用权出让金应当全部上缴财政，列入预算，用于城市基础设施建设和土地开发")
    (quantityConstraint := some "全部上缴")

@[legal_model] def art19p1s1Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 19) "1" "土地使用权出让金上缴和使用的具体办法由国务院规定。").literalModel
    "核对第19条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art19p1s1]

@[legal_model] def art19p1s1Mapping : LegalModel.EnumerationMapping art19p1s1Model :=
  art19p1s1Model.mapSingleExplicit "土地使用权出让金上缴和使用的具体办法由国务院规定" [.art19p1s1]

@[norm_projection] def art19p1s1Projection : LegalModel.EnumerationProjection art19p1s1Model :=
  art19p1s1Mapping.statement .authority "国务院"
    (decode := art19p1s1Mapping.decodeExact "规定土地使用权出让金上缴和使用的具体办法" "土地使用权出让金上缴和使用的具体办法由国务院规定")

@[legal_model] def art20p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 20) "1" "国家对土地使用者依法取得的土地使用权，在出让合同约定的使用年限届满前不收回；").literalModel
    "核对第20条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art20p1s0]

@[legal_model] def art20p1s0Mapping : LegalModel.EnumerationMapping art20p1s0Model :=
  art20p1s0Model.mapSingleExplicit "国家对土地使用者依法取得的土地使用权，在出让合同约定的使用年限届满前不收回；" [.art20p1s0]

@[norm_projection] def art20p1s0Projection : LegalModel.EnumerationProjection art20p1s0Model :=
  art20p1s0Mapping.statement .duty "国家"
    (decode := art20p1s0Mapping.decodeExact "在出让合同约定的使用年限届满前不收回土地使用权" "国家对土地使用者依法取得的土地使用权，在出让合同约定的使用年限届满前不收回；")
    (prerequisites := ["土地使用者依法取得土地使用权"])
    (exceptions := ["在特殊情况下，根据社会公共利益的需要，可以依照法律程序提前收回"])
    (proceduralTiming := some "出让合同约定的使用年限届满前")

@[legal_model] def art20p1s1Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 20) "1" "在特殊情况下，根据社会公共利益的需要，可以依照法律程序提前收回，并根据土地使用者使用土地的实际年限和开发土地的实际情况给予相应的补偿。").literalModel
    "核对第20条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art20p1s1]

@[legal_model] def art20p1s1Mapping : LegalModel.EnumerationMapping art20p1s1Model :=
  art20p1s1Model.mapSingleExplicit "在特殊情况下，根据社会公共利益的需要，可以依照法律程序提前收回，并根据土地使用者使用土地的实际年限和开发土地的实际情况给予相应的补偿" [.art20p1s1]

@[norm_projection] def art20p1s1Projection : LegalModel.EnumerationProjection art20p1s1Model :=
  art20p1s1Mapping.statement .authority "国家"
    (decode := art20p1s1Mapping.decodeExact "依照法律程序提前收回土地使用权并给予补偿" "在特殊情况下，根据社会公共利益的需要，可以依照法律程序提前收回，并根据土地使用者使用土地的实际年限和开发土地的实际情况给予相应的补偿")
    (prerequisites := ["在特殊情况下，根据社会公共利益的需要"])
    (quantityConstraint := some "根据土地使用者使用土地的实际年限和开发土地的实际情况给予相应的补偿")

@[legal_model] def art21p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 21) "1" "土地使用权因土地灭失而终止。").literalModel
    "核对第21条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art21p1s0]

@[legal_model] def art21p1s0Mapping : LegalModel.EnumerationMapping art21p1s0Model :=
  art21p1s0Model.mapSingleExplicit "土地使用权因土地灭失而终止" [.art21p1s0]

@[norm_projection] def art21p1s0Projection : LegalModel.EnumerationProjection art21p1s0Model :=
  art21p1s0Mapping.statement .effect "土地使用权"
    (decode := art21p1s0Mapping.decodeExact "因土地灭失而终止" "土地使用权因土地灭失而终止")
    (prerequisites := ["土地灭失"])

@[legal_model] def art22p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "1" "土地使用权出让合同约定的使用年限届满，土地使用者需要继续使用土地的，应当至迟于届满前一年申请续期，").literalModel
    "核对第22条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art22p1s0]

@[legal_model] def art22p1s0Mapping : LegalModel.EnumerationMapping art22p1s0Model :=
  art22p1s0Model.mapSingleExplicit "土地使用权出让合同约定的使用年限届满，土地使用者需要继续使用土地的，应当至迟于届满前一年申请续期，" [.art22p1s0]

@[norm_projection] def art22p1s0Projection : LegalModel.EnumerationProjection art22p1s0Model :=
  art22p1s0Mapping.statement .duty "土地使用者"
    (decode := art22p1s0Mapping.decodeExact "至迟于届满前一年申请续期" "土地使用权出让合同约定的使用年限届满，土地使用者需要继续使用土地的，应当至迟于届满前一年申请续期，")
    (prerequisites := ["需要继续使用土地"])
    (proceduralTiming := some "至迟于届满前一年")

@[legal_model] def art22p1s1Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "1" "除根据社会公共利益需要收回该幅土地的，应当予以批准。").literalModel
    "核对第22条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art22p1s1]

@[legal_model] def art22p1s1Mapping : LegalModel.EnumerationMapping art22p1s1Model :=
  art22p1s1Model.mapSingleExplicit "除根据社会公共利益需要收回该幅土地的，应当予以批准" [.art22p1s1]

@[norm_projection] def art22p1s1Projection : LegalModel.EnumerationProjection art22p1s1Model :=
  art22p1s1Mapping.statement .duty "批准机关"
    (decode := art22p1s1Mapping.decodeExact "应当予以批准续期" "除根据社会公共利益需要收回该幅土地的，应当予以批准")
    (prerequisites := ["土地使用者申请续期"])
    (exceptions := ["根据社会公共利益需要收回该幅土地的"])

@[legal_model] def art22p1s2Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "1" "经批准准予续期的，应当重新签订土地使用权出让合同，依照规定支付土地使用权出让金。").literalModel
    "核对第22条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art22p1s2]

@[legal_model] def art22p1s2Mapping : LegalModel.EnumerationMapping art22p1s2Model :=
  art22p1s2Model.mapSingleExplicit "经批准准予续期的，应当重新签订土地使用权出让合同，依照规定支付土地使用权出让金" [.art22p1s2]

@[norm_projection] def art22p1s2Projection : LegalModel.EnumerationProjection art22p1s2Model :=
  art22p1s2Mapping.statement .duty "土地使用者"
    (decode := art22p1s2Mapping.decodeExact "重新签订土地使用权出让合同，依照规定支付土地使用权出让金" "经批准准予续期的，应当重新签订土地使用权出让合同，依照规定支付土地使用权出让金")
    (prerequisites := ["经批准准予续期"])

@[legal_model] def art22p2s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 22) "2" "土地使用权出让合同约定的使用年限届满，土地使用者未申请续期或者虽申请续期但依照前款规定未获批准的，土地使用权由国家无偿收回。").literalModel
    "核对第22条第2款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art22p2s0]

@[legal_model] def art22p2s0Mapping : LegalModel.EnumerationMapping art22p2s0Model :=
  art22p2s0Model.mapSingleExplicit "土地使用权出让合同约定的使用年限届满，土地使用者未申请续期或者虽申请续期但依照前款规定未获批准的，土地使用权由国家无偿收回" [.art22p2s0]

@[norm_projection] def art22p2s0Projection : LegalModel.EnumerationProjection art22p2s0Model :=
  art22p2s0Mapping.statement .effect "国家"
    (decode := art22p2s0Mapping.decodeExact "无偿收回土地使用权" "土地使用权出让合同约定的使用年限届满，土地使用者未申请续期或者虽申请续期但依照前款规定未获批准的，土地使用权由国家无偿收回")
    (prerequisites := ["土地使用者未申请续期或者虽申请续期但依照前款规定未获批准"])
    (proceduralTiming := some "土地使用权出让合同约定的使用年限届满")

@[legal_model] def art23p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 23) "1" "土地使用权划拨，是指县级以上人民政府依法批准，在土地使用者缴纳补偿、安置等费用后将该幅土地交付其使用，或者将土地使用权无偿交付给土地使用者使用的行为。").literalModel
    "核对第23条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art23p1s0]

@[legal_model] def art23p1s0Mapping : LegalModel.EnumerationMapping art23p1s0Model :=
  art23p1s0Model.mapSingleExplicit "土地使用权划拨，是指县级以上人民政府依法批准，在土地使用者缴纳补偿、安置等费用后将该幅土地交付其使用，或者将土地使用权无偿交付给土地使用者使用的行为" [.art23p1s0]

@[norm_projection] def art23p1s0Projection : LegalModel.EnumerationProjection art23p1s0Model :=
  art23p1s0Mapping.statement .composition "县级以上人民政府"
    (decode := art23p1s0Mapping.decodeExact "土地使用权划拨是指县级以上人民政府依法批准，在土地使用者缴纳补偿、安置等费用后将该幅土地交付其使用，或者将土地使用权无偿交付给土地使用者使用的行为" "土地使用权划拨，是指县级以上人民政府依法批准，在土地使用者缴纳补偿、安置等费用后将该幅土地交付其使用，或者将土地使用权无偿交付给土地使用者使用的行为")

@[legal_model] def art23p2s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 23) "2" "依照本法规定以划拨方式取得土地使用权的，除法律、行政法规另有规定外，没有使用期限的限制。").literalModel
    "核对第23条第2款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art23p2s0]

@[legal_model] def art23p2s0Mapping : LegalModel.EnumerationMapping art23p2s0Model :=
  art23p2s0Model.mapSingleExplicit "依照本法规定以划拨方式取得土地使用权的，除法律、行政法规另有规定外，没有使用期限的限制" [.art23p2s0]

@[norm_projection] def art23p2s0Projection : LegalModel.EnumerationProjection art23p2s0Model :=
  art23p2s0Mapping.statement .exemption "以划拨方式取得土地使用权的土地使用者"
    (decode := art23p2s0Mapping.decodeExact "没有使用期限的限制" "依照本法规定以划拨方式取得土地使用权的，除法律、行政法规另有规定外，没有使用期限的限制")
    (prerequisites := ["依照本法规定以划拨方式取得土地使用权"])
    (exceptions := ["法律、行政法规另有规定"])

@[legal_model] def art24p1s0Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 24) "1" "下列建设用地的土地使用权，确属必需的，可以由县级以上人民政府依法批准划拨：").literalModel
    "核对第24条第1款抽取记录。"
    "仅覆盖本条本款对应抽取记录，不扩张原文外内容。"
    [.art24p1s0]

@[legal_model] def art24p1s0Mapping : LegalModel.EnumerationMapping art24p1s0Model :=
  art24p1s0Model.mapSingleExplicit "下列建设用地的土地使用权，确属必需的，可以由县级以上人民政府依法批准划拨：" [.art24p1s0]

@[norm_projection] def art24p1s0Projection : LegalModel.EnumerationProjection art24p1s0Model :=
  art24p1s0Mapping.statement .permission "县级以上人民政府"
    (decode := art24p1s0Mapping.decodeExact "依法批准划拨建设用地土地使用权" "下列建设用地的土地使用权，确属必需的，可以由县级以上人民政府依法批准划拨：")
    (prerequisites := ["确属必需"])
    (territorialScope := some "国家机关用地和军事用地；城市基础设施用地和公益事业用地；国家重点扶持的能源、交通、水利等项目用地；法律、行政法规规定的其他用地")

@[legal_model] def art24p1i1Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 24) "1" "国家机关用地和军事用地").literalModel
    "核对第24条第1款列举项抽取记录。"
    "仅覆盖本条本款对应列举项，不扩张原文外内容。"
    [.art24p1i1]

@[legal_model] def art24p1i1Mapping : LegalModel.EnumerationMapping art24p1i1Model :=
  art24p1i1Model.mapSingleExplicit "国家机关用地和军事用地" [.art24p1i1]

@[legal_model] def art24p1i2Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 24) "1" "城市基础设施用地和公益事业用地").literalModel
    "核对第24条第1款列举项抽取记录。"
    "仅覆盖本条本款对应列举项，不扩张原文外内容。"
    [.art24p1i2]

@[legal_model] def art24p1i2Mapping : LegalModel.EnumerationMapping art24p1i2Model :=
  art24p1i2Model.mapSingleExplicit "城市基础设施用地和公益事业用地" [.art24p1i2]

@[legal_model] def art24p1i3Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 24) "1" "国家重点扶持的能源、交通、水利等项目用地").literalModel
    "核对第24条第1款列举项抽取记录。"
    "仅覆盖本条本款对应列举项，不扩张原文外内容。"
    [.art24p1i3]

@[legal_model] def art24p1i3Mapping : LegalModel.EnumerationMapping art24p1i3Model :=
  art24p1i3Model.mapSingleExplicit "国家重点扶持的能源、交通、水利等项目用地" [.art24p1i3]

@[legal_model] def art24p1i4Model : LegalModel (List LandUseGrantNormClause) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_021", "2019-08-26"⟩ (.ordinary 24) "1" "法律、行政法规规定的其他用地").literalModel
    "核对第24条第1款列举项抽取记录。"
    "仅覆盖本条本款对应列举项，不扩张原文外内容。"
    [.art24p1i4]

@[legal_model] def art24p1i4Mapping : LegalModel.EnumerationMapping art24p1i4Model :=
  art24p1i4Model.mapSingleExplicit "法律、行政法规规定的其他用地" [.art24p1i4]

-- PROJECTION_BLOCK_END
