import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港免税购物失信惩戒若干规定》免税购物严重失信认定、二元惩戒矩阵与跨法衔接

- **正式法名**：《海南自由贸易港免税购物失信惩戒若干规定》
- **法源版本**：海南省第六届人民代表大会常务委员会第三十一次会议于2021年12月1日通过，海南省人民代表大会常务委员会公告第97号同日公布，自2022年1月1日起施行（`2022-01-01`）
- **阅读导航**：
  1. 第1条、第3条：以《中华人民共和国海南自由贸易港法》《海南自由贸易港社会信用条例》为上位法依据，明确自然人、法人和非法人组织三类主体及三类列入严重失信主体名单情形；
  2. 第4条：行政处罚决定书或者司法裁判文书生效之日起十五日内推送相关信息，期间按日历日经 `CnLaw.Kernel.TimePeriod` 计算；
  3. 第5条第2款：严重失信主体名单公示期三年，以 `PeriodSpec.years 3` 建模，不作按日折算；
  4. 第6—7条：法人和非法人组织与自然人的二元不对称惩戒矩阵，惩戒仅在公示期内适用；
  5. 第8条：征信机构采集与查询、金融机构风险定价（提高贷款利率、财产保险费率、交易佣金或者限制服务）；
  6. 第9条：归集、共享、公开、异议处理和信用修复转致《海南自由贸易港社会信用条例》；
  7. 第1条上位法桥接：离岛免税封关前后制度接口（《海南自由贸易港法》第29条第3款模型）与《立法法》第84条第3款海南自由贸易港法规授权有效性模型。

## 共用计算口径与模型边界
- “十五日”“三年”均导入 `CnLaw.Kernel.TimePeriod` 的 `PeriodSpec` 与 `computePeriodEnd` 计算；期间起算采用法定通例排除起算当日（`StartRule.excludeStartDay`），不将三年静默折算为固定天数。
- 自然人与法人和非法人组织的惩戒措施分别限定于第7条与第6条，不将两类措施合并为同一全局枚举，以免抹平条文针对不同主体设定的差异化后果。
- 是否构成犯罪、是否属于情节严重、行政处罚次数、公示起算日与具体日历工作日安排均属外部核定事实；公示期未开始、已届满或者结束日无法确定时，惩戒适用函数保持 fail-closed。
- 本模型仅刻画法定条件、期间边界、主体分流与跨法接口，不替代个案裁量或者配套规范对“情节严重”的认定。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.DutyFreeDiscredit

open CnLaw CnLaw.LawSource CnLaw.Interpretation
open CnLaw.TimePeriod
open CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax
open CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-! ## 一、法源与原文锚点 -/

@[legal_auxiliary "《海南自由贸易港免税购物失信惩戒若干规定》待登记法源定位辅助"]
private def dutyFreeProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_duty_free_discredit_2022"
      "海南自由贸易港免税购物失信惩戒若干规定",
   "2022-01-01", .ordinary article, paragraph⟩

@[legal_source] def srcArt1 : SourceText where
  provision := dutyFreeProvision 1 "0"
  quotation := "为了预防和惩戒海南自由贸易港免税购物严重失信行为，根据《中华人民共和国海南自由贸易港法》《海南自由贸易港社会信用条例》等法律、法规和国家有关规定，结合海南自由贸易港实际，制定本规定。"

@[legal_source] def srcArt3 : SourceText where
  provision := dutyFreeProvision 3 "0"
  quotation := "自然人、法人和非法人组织违反海南离岛旅客免税购物、海南岛内居民消费的“零关税”进境商品等有关监管规定，有下列情形之一的，列入免税购物严重失信主体名单：　　（一）构成犯罪，被处以刑罚或者免予刑事处罚的；　　（二）被处以行政处罚且情节严重或者被处以两次及以上行政处罚的；　　（三）其他违反免税购物监管规定，依照法律、法规以及国家相关政策规定应当列入免税购物严重失信主体名单的。"

@[legal_source] def srcArt4 : SourceText where
  provision := dutyFreeProvision 4 "0"
  quotation := "因违反免税购物监管规定被处以行政处罚或者刑罚以及免予刑事处罚的，海关、海警、市场监督管理、交通运输和人民法院等部门和单位，应当在行政处罚决定书或者司法裁判文书生效之日起十五日内将相关信息推送至县级以上人民政府反走私综合治理工作牵头部门。"

@[legal_source] def srcArt5p2 : SourceText where
  provision := dutyFreeProvision 5 "2"
  quotation := "县级以上人民政府发展改革、市场监督管理部门应当在信用中国（海南）、国家企业信用信息公示系统（海南）等网站上公示严重失信主体名单，公示期三年。"

@[legal_source] def srcArt6 : SourceText where
  provision := dutyFreeProvision 6 "0"
  quotation := "对列入免税购物严重失信主体名单的法人和非法人组织，有关机关和单位应当在公示期内对其实施以下惩戒措施：　　（一）约谈其主要负责人；　　（二）列为重点监管对象，加大日常监管和查验力度，提高随机抽查的比例和频次；　　（三）限制参与政府投资或者政府与社会资本合作的建设项目，或者予以提高保证金比例；　　（四）在行政管理和公共服务中，不适用告知承诺制等便利措施、不享受守信激励措施；　　（五）限制享受政府优惠政策支持、限制申请财政性资金项目；　　（六）在公共资源交易中予以信用减分、降低信用等次；　　（七）限制参与表彰奖励，取消参加评先评优资格，撤销相关荣誉；　　（八）依照国家纳税信用管理的有关规定进行税收管控；　　（九）法律、法规规定的其他措施。"

@[legal_source] def srcArt7 : SourceText where
  provision := dutyFreeProvision 7 "0"
  quotation := "对列入免税购物严重失信主体名单的自然人，有关机关和单位应当在公示期内对其实施以下惩戒措施：　　（一）不得享受免税购物政策；　　（二）在日常监管中列为重点监管对象，在其离开海南自由贸易港时作为重点查验对象；　　（三）不得从事免税商品经营相关工作；　　（四）取消其评优、评奖、获得荣誉称号、推荐保送升学等资格，并按照所在单位有关规定予以处理；　　（五）在行政管理和公共服务中，不适用告知承诺制等便利措施、不享受守信激励措施；　　（六）法律、法规规定的其他措施。"

@[legal_source] def srcArt8p1 : SourceText where
  provision := dutyFreeProvision 8 "1"
  quotation := "征信机构可以依法采集免税购物严重失信行为信息，并向金融机构提供查询。"

@[legal_source] def srcArt8p2 : SourceText where
  provision := dutyFreeProvision 8 "2"
  quotation := "商业银行、保险公司和证券公司等金融机构可以按照风险定价原则，对免税购物严重失信主体提高贷款利率、财产保险费率和交易佣金，或者依法限制向其提供贷款、保险、保荐、承销等服务。"

@[legal_source] def srcArt9 : SourceText where
  provision := dutyFreeProvision 9 "0"
  quotation := "免税购物失信信息归集、共享、公开、异议处理和信用修复等工作，按照《海南自由贸易港社会信用条例》有关规定办理。"

/-! ## 二、第3条：三类主体与三项列入严重失信主体名单情形 -/

/-- 第3条明列的失信规制对象：自然人、法人和非法人组织。 -/
@[legal_model, legal_non_action] inductive SubjectKind where
  | naturalPerson
  | legalPerson
  | unincorporatedOrganization
  deriving DecidableEq, Repr

@[legal_model] def art3Subjects : List SubjectKind :=
  [.naturalPerson, .legalPerson, .unincorporatedOrganization]

@[legal_model] def art3SubjectsBinding : LegalModel (List SubjectKind) :=
  ⟨{ source := srcArt3
     methods := [.literal]
     conclusion := "第3条将免税购物严重失信主体名单的适用对象明列为自然人、法人和非法人组织三类。"
     scopeNote := "三类主体均受第3条列入条件约束；具体惩戒措施依第6条、第7条分别适用于法人和非法人组织与自然人。" },
   art3Subjects⟩

@[legal_model] def art3SubjectsMapping :
    LegalModel.EnumerationMapping art3SubjectsBinding :=
  { entries :=
      [("自然人", [.naturalPerson]),
       ("法人", [.legalPerson]),
       ("非法人组织", [.unincorporatedOrganization])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第3条明列的三项列入严重失信主体名单情形。 -/
@[legal_model, legal_non_action] inductive ListingGround where
  | criminalPunishmentOrExemption
  | seriousOrRepeatAdministrativePenalty
  | otherStatutoryGround
  deriving DecidableEq, Repr

@[legal_model] def art3ListingGrounds : List ListingGround :=
  [.criminalPunishmentOrExemption,
   .seriousOrRepeatAdministrativePenalty,
   .otherStatutoryGround]

@[legal_model] def art3ListingGroundsBinding : LegalModel (List ListingGround) :=
  ⟨{ source := srcArt3
     methods := [.literal]
     conclusion := "第3条封闭列举三类列入免税购物严重失信主体名单情形：构成犯罪被处以刑罚或者免予刑事处罚；被处以行政处罚且情节严重或者被处以两次及以上行政处罚；其他依法应当列入情形。"
     scopeNote := "是否构成犯罪、行政处罚是否达到情节严重、行政处罚次数以及其他法定列入依据均需外部事实核定。" },
   art3ListingGrounds⟩

@[legal_model] def art3ListingGroundsMapping :
    LegalModel.EnumerationMapping art3ListingGroundsBinding :=
  { entries :=
      [("构成犯罪，被处以刑罚或者免予刑事处罚", [.criminalPunishmentOrExemption]),
       ("被处以行政处罚且情节严重或者被处以两次及以上行政处罚", [.seriousOrRepeatAdministrativePenalty]),
       ("其他违反免税购物监管规定", [.otherStatutoryGround])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第3条列入判断的事实输入。 -/
@[legal_model] structure Art3Input where
  /-- 主体类别，仅用于确认三类主体均适用同一列入条件。 -/
  subject : SubjectKind
  /-- 是否构成犯罪并被处以刑罚或者免予刑事处罚。 -/
  criminalPunishmentOrExemption : Bool
  /-- 被处以行政处罚的次数。 -/
  administrativePenaltyCount : Nat
  /-- 是否至少存在一次达到情节严重程度的行政处罚。 -/
  seriousAdministrativePenalty : Bool
  /-- 是否存在其他依法应当列入严重失信主体名单的依据。 -/
  otherStatutoryBasis : Bool
  deriving DecidableEq, Repr

/-- 第3条：根据事实输入列出成立的列入情形。 -/
@[legal_model] def art3Grounds (x : Art3Input) : List ListingGround :=
  let criminalPart :=
    if x.criminalPunishmentOrExemption then [.criminalPunishmentOrExemption] else []
  let seriousAdmin :=
    x.seriousAdministrativePenalty && decide (0 < x.administrativePenaltyCount)
  let repeatAdmin := decide (2 ≤ x.administrativePenaltyCount)
  let adminPart :=
    if seriousAdmin || repeatAdmin then [.seriousOrRepeatAdministrativePenalty] else []
  let otherPart :=
    if x.otherStatutoryBasis then [.otherStatutoryGround] else []
  criminalPart ++ adminPart ++ otherPart

@[legal_model] def art3GroundsModel : LegalModel (Art3Input → List ListingGround) :=
  ⟨{ source := srcArt3
     methods := [.literal]
     conclusion := "第3条三项列入情形分别对应刑罚或免予刑事处罚、情节严重或者两次及以上行政处罚、其他法定列入依据；任一情形成立即产生列入基础。"
     scopeNote := "第3条仅规定列入严重失信主体名单的实体情形；名单认定、告知与公示另依第5条办理。"
     externalFacts :=
       ["是否构成犯罪并被处以刑罚或者免予刑事处罚。",
        "行政处罚次数及其中是否存在情节严重情形。",
        "是否存在其他法律、法规以及国家相关政策规定的列入依据。"] },
   art3Grounds⟩

/-- 第3条：是否满足至少一项列入情形。 -/
@[legal_model] def art3Listed (x : Art3Input) : Bool :=
  !(art3Grounds x).isEmpty

@[legal_model] def art3ListedModel : LegalModel (Art3Input → Bool) :=
  ⟨{ source := srcArt3
     methods := [.literal]
     conclusion := "三类主体只要满足第3条三项情形之一，即应列入免税购物严重失信主体名单。"
     scopeNote := "以情形列表非空作为列入基础；具体名单认定与公示程序不在本判定中替代。" },
   art3Listed⟩

theorem art3_listed_iff_grounds (x : Art3Input) :
    art3Listed x = true ↔ (art3Grounds x).isEmpty = false := by
  simp [art3Listed]

theorem art3_listed_iff_raw_facts (x : Art3Input) :
    art3Listed x = true ↔
      x.criminalPunishmentOrExemption = true ∨
      (x.seriousAdministrativePenalty = true ∧ 0 < x.administrativePenaltyCount) ∨
      2 ≤ x.administrativePenaltyCount ∨
      x.otherStatutoryBasis = true := by
  unfold art3Listed art3Grounds
  cases x.criminalPunishmentOrExemption <;>
    cases x.seriousAdministrativePenalty <;>
    cases x.otherStatutoryBasis <;>
    by_cases hPos : 0 < x.administrativePenaltyCount <;>
    by_cases hRep : 2 ≤ x.administrativePenaltyCount <;>
    simp [hPos, hRep]

theorem art3_single_serious_vs_ordinary_boundary (s : SubjectKind) :
    art3Listed ⟨s, false, 1, true, false⟩ = true ∧
    art3Listed ⟨s, false, 1, false, false⟩ = false ∧
    art3Listed ⟨s, false, 2, false, false⟩ = true ∧
    art3Listed ⟨s, false, 0, true, false⟩ = false := by
  cases s <;> decide

theorem art3_criminal_ground_lists (x : Art3Input)
    (h : x.criminalPunishmentOrExemption = true) :
    art3Listed x = true := by
  simp [art3Listed, art3Grounds, h]

theorem art3_repeat_penalty_lists (x : Art3Input)
    (h : 2 ≤ x.administrativePenaltyCount) :
    art3Listed x = true := by
  have hb : decide (2 ≤ x.administrativePenaltyCount) = true := by
    simp [h]
  simp [art3Listed, art3Grounds, hb]

theorem art3_no_ground_not_listed (x : Art3Input)
    (hCriminal : x.criminalPunishmentOrExemption = false)
    (hNoSerious : x.seriousAdministrativePenalty = false)
    (hCount : x.administrativePenaltyCount = 0 ∨ x.administrativePenaltyCount = 1)
    (hOther : x.otherStatutoryBasis = false) :
    art3Listed x = false := by
  rcases hCount with h0 | h1
  · simp [art3Listed, art3Grounds, hCriminal, hNoSerious, h0, hOther]
  · simp [art3Listed, art3Grounds, hCriminal, hNoSerious, h1, hOther]

/-! ## 三、第4条：文书生效之日起十五日内推送信息 -/

@[legal_model] def art4PushPeriod : PeriodSpec := .days 15

@[legal_model] def art4PushPeriodBinding : LegalModel PeriodSpec :=
  ⟨{ source := srcArt4
     methods := [.literal]
     conclusion := "第4条以行政处罚决定书或者司法裁判文书生效之日为起点，设十五日的信息推送期间。"
     scopeNote := "十五日为日历日口径；起算当日与法定节假日顺延依期间通则处理。" },
   art4PushPeriod⟩

/-- 第4条：文书生效之日起十五日内的信息推送截止日。 -/
@[legal_model] def infoPushDeadline (instrumentEffectiveDate : Ymd) : TimeOutcome Ymd :=
  computePeriodEnd instrumentEffectiveDate art4PushPeriod .excludeStartDay
    .rolloverToNextWorkday (fun _ => .workday)

@[legal_model] def infoPushDeadlineModel : LegalModel (Ymd → TimeOutcome Ymd) :=
  ⟨{ source := srcArt4
     methods := [.literal, .systematic]
     conclusion := "以文书生效日次日起算十五个日历日，计算信息推送最后一日；无效日期保持未定。"
     scopeNote := "本模型仅计算十五日终点，不替代文书生效日认定或者推送机关职责划分。"
     assumptions :=
       ["依期间通则排除生效当日，生效日次日为第一日。",
        "示例采用全工作日日程以核对纯日数终点；涉及法定节假日的顺延须接入具体官方日历。"]
     externalFacts := ["行政处罚决定书或者司法裁判文书的实际生效日期。"] },
   infoPushDeadline⟩

theorem art4_push_deadline_2022 :
    infoPushDeadline ⟨2022, 1, 1⟩ = .determined ⟨2022, 1, 16⟩ := by
  decide

theorem art4_invalid_date_fail_closed (day : Ymd) (h : day.valid = false) :
    infoPushDeadline day = .unknown .invalidDate := by
  unfold infoPushDeadline computePeriodEnd computeRawPeriodEnd
  simp [h]

/-! ## 四、第5条第2款：严重失信主体名单公示期三年 -/

@[legal_model] def publicityPeriod : PeriodSpec := .years 3

@[legal_model] def publicityPeriodBinding : LegalModel PeriodSpec :=
  ⟨{ source := srcArt5p2
     methods := [.literal]
     conclusion := "第5条第2款规定严重失信主体名单公示期为三年。"
     scopeNote := "以公历年年期间建模，保持“三年”法定单位，不以固定日数替代。" },
   publicityPeriod⟩

/-- 第5条第2款：自公示起算日起三年的公示期结束日。 -/
@[legal_model] def publicityEnd (publicityStart : Ymd) : TimeOutcome Ymd :=
  computePeriodEnd publicityStart publicityPeriod .excludeStartDay
    .rolloverToNextWorkday (fun _ => .workday)

@[legal_model] def publicityEndModel : LegalModel (Ymd → TimeOutcome Ymd) :=
  ⟨{ source := srcArt5p2
     methods := [.literal, .systematic]
     conclusion := "公示期自起算日次日起算三年，按公历年对应日确定结束日；无效起算日保持未定。"
     scopeNote := "公示期结束日与具体公示网站操作分离；节假日顺延需结合具体官方日历核定。"
     assumptions := ["以年为单位计算期间，排除起算当日。"] },
   publicityEnd⟩

/-- 第5条第2款：给定日期是否处于三年公示期内（含首尾日；待查日或起算日无效时 fail-closed 返回 false，不作已恢复资格解）。 -/
@[legal_model] def withinPublicityPeriod (publicityStart day : Ymd) : Bool :=
  if day.valid then
    match publicityEnd publicityStart with
    | .determined endDay => publicityStart.le day && day.le endDay
    | .unknown _ => false
  else
    false

@[legal_model] def withinPublicityPeriodModel : LegalModel (Ymd → Ymd → Bool) :=
  ⟨{ source := srcArt5p2
     methods := [.literal, .systematic]
     conclusion := "公示期内指有效公历日期落于公示起算日至三年期间结束日之间的期间；起算日无效导致结束日未定，或待查日期本身非有效公历日期时，均 fail-closed 返回 false。"
     scopeNote := "仅判断期间范围，不判断名单认定是否合法或者公示程序是否完成；无效日期输入返回 false 仅表示不能肯定触发惩戒，不得解释为已恢复资格或公示期已届满。",
     externalFacts := ["名单公示的实际起算日期与待判断的有效公历日期。"] },
   withinPublicityPeriod⟩

theorem publicity_period_three_years :
    publicityEnd ⟨2022, 1, 1⟩ = .determined ⟨2025, 1, 1⟩ := by
  decide

theorem publicity_boundary_inclusive :
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2022, 1, 1⟩ = true ∧
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2025, 1, 1⟩ = true ∧
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2025, 1, 2⟩ = false := by
  decide

theorem withinPublicityPeriod_invalid_day_false (publicityStart day : Ymd)
    (hInv : day.valid = false) :
    withinPublicityPeriod publicityStart day = false := by
  simp [withinPublicityPeriod, hInv]

theorem publicity_invalid_and_leap_day_checks :
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2023, 2, 28⟩ = true ∧
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2023, 2, 29⟩ = false ∧
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2024, 2, 29⟩ = true := by
  decide

/-! ## 五、第6—7条：二元不对称惩戒矩阵与公示期 fail-closed -/

/-- 第6条针对法人和非法人组织的九项惩戒措施。 -/
@[legal_model, legal_non_action] inductive Article6Sanction where
  | interviewPrincipal
  | keySupervisionEnhancedInspection
  | restrictInvestmentOrPPPOrRaiseDeposit
  | restrictConvenienceAndTrustIncentive
  | restrictFiscalSupportAndFunds
  | creditDeductionOrClassReduction
  | restrictCommendationAndRevokeHonors
  | taxCreditControl
  | otherStatutoryMeasure
  deriving DecidableEq, Repr

@[legal_model] def art6Sanctions : List Article6Sanction :=
  [.interviewPrincipal,
   .keySupervisionEnhancedInspection,
   .restrictInvestmentOrPPPOrRaiseDeposit,
   .restrictConvenienceAndTrustIncentive,
   .restrictFiscalSupportAndFunds,
   .creditDeductionOrClassReduction,
   .restrictCommendationAndRevokeHonors,
   .taxCreditControl,
   .otherStatutoryMeasure]

@[legal_model] def art6SanctionsBinding : LegalModel (List Article6Sanction) :=
  ⟨{ source := srcArt6
     methods := [.literal]
     conclusion := "第6条对列入名单的法人和非法人组织在公示期内设定约谈负责人、重点监管、限制政府投资或政府与社会资本合作项目、限制便利与财政支持、公共资源交易信用减分、限制表彰奖励、税收管控等九项惩戒。"
     scopeNote := "仅适用于法人和非法人组织；各项措施以第6条明文为限，具体实施依职责分工。" },
   art6Sanctions⟩

@[legal_model] def art6SanctionsMapping :
    LegalModel.EnumerationMapping art6SanctionsBinding :=
  { entries :=
      [("约谈其主要负责人", [.interviewPrincipal]),
       ("列为重点监管对象，加大日常监管和查验力度", [.keySupervisionEnhancedInspection]),
       ("建设项目，或者予以提高保证金比例", [.restrictInvestmentOrPPPOrRaiseDeposit]),
       ("不适用告知承诺制等便利措施、不享受守信激励措施", [.restrictConvenienceAndTrustIncentive]),
       ("限制申请财政性资金项目", [.restrictFiscalSupportAndFunds]),
       ("在公共资源交易中予以信用减分、降低信用等次", [.creditDeductionOrClassReduction]),
       ("取消参加评先评优资格，撤销相关荣誉", [.restrictCommendationAndRevokeHonors]),
       ("依照国家纳税信用管理的有关规定进行税收管控", [.taxCreditControl]),
       ("法律、法规规定的其他措施", [.otherStatutoryMeasure])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第7条针对自然人的六项惩戒措施。 -/
@[legal_model, legal_non_action] inductive Article7Sanction where
  | noDutyFreePolicy
  | keySupervisionAndEnhancedExitInspection
  | noDutyFreeGoodsBusinessWork
  | cancelHonorsAndRecommendationEligibility
  | restrictConvenienceAndTrustIncentive
  | otherStatutoryMeasure
  deriving DecidableEq, Repr

@[legal_model] def art7Sanctions : List Article7Sanction :=
  [.noDutyFreePolicy,
   .keySupervisionAndEnhancedExitInspection,
   .noDutyFreeGoodsBusinessWork,
   .cancelHonorsAndRecommendationEligibility,
   .restrictConvenienceAndTrustIncentive,
   .otherStatutoryMeasure]

@[legal_model] def art7SanctionsBinding : LegalModel (List Article7Sanction) :=
  ⟨{ source := srcArt7
     methods := [.literal]
     conclusion := "第7条对列入名单的自然人在公示期内设定不得享受免税购物政策、重点监管与离港重点查验、禁止从事免税商品经营相关工作、取消评优评奖及推荐保送升学资格、限制便利与守信激励、其他法定措施等六项惩戒。"
     scopeNote := "仅适用于自然人；不将第6条针对组织的约谈、政府投资项目限制、纳税信用管控等措施移用于自然人。" },
   art7Sanctions⟩

@[legal_model] def art7SanctionsMapping :
    LegalModel.EnumerationMapping art7SanctionsBinding :=
  { entries :=
      [("不得享受免税购物政策", [.noDutyFreePolicy]),
       ("在其离开海南自由贸易港时作为重点查验对象", [.keySupervisionAndEnhancedExitInspection]),
       ("不得从事免税商品经营相关工作", [.noDutyFreeGoodsBusinessWork]),
       ("取消其评优、评奖、获得荣誉称号、推荐保送升学等资格", [.cancelHonorsAndRecommendationEligibility]),
       ("不适用告知承诺制等便利措施、不享受守信激励措施", [.restrictConvenienceAndTrustIncentive]),
       ("法律、法规规定的其他措施", [.otherStatutoryMeasure])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 主体二元归类：自然人返回 false，法人和非法人组织返回 true。 -/
@[legal_model] def isOrganizationSubject : SubjectKind → Bool
  | .naturalPerson => false
  | .legalPerson => true
  | .unincorporatedOrganization => true

@[legal_model] def isOrganizationSubjectModel : LegalModel (SubjectKind → Bool) :=
  ⟨{ source := srcArt6
     methods := [.literal, .systematic]
     supporting :=
       [⟨srcArt7, .relatedProvision, "第7条单独规定针对自然人的惩戒措施，与第6条形成二元主体分流。"⟩]
     conclusion := "法人和非法人组织归入组织惩戒轨道，自然人归入自然人惩戒轨道，两类措施分别适用。"
     scopeNote := "二元归类仅用于第6条与第7条的适用分流，不改变第3条三类主体的枚举。" },
   isOrganizationSubject⟩

/-- 第6条对法人和非法人组织的惩戒适用（仅在列入且在公示期内时返回完整措施列表）。 -/
@[legal_model] def applicableOrganizationSanctions
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd) :
    List Article6Sanction :=
  if listed && isOrganizationSubject subject &&
      withinPublicityPeriod publicityStart publicityDay then
    art6Sanctions
  else
    []

@[legal_model] def applicableOrganizationSanctionsModel :
    LegalModel (SubjectKind → Bool → Ymd → Ymd → List Article6Sanction) :=
  ⟨{ source := srcArt6
     methods := [.literal, .systematic]
     conclusion := "只有列入名单的法人和非法人组织在公示期内适用第6条九项惩戒，其余情形返回空列表。"
     scopeNote := "空列表表示第6条惩戒不可适用，不表示其他法律后果当然不存在。",
     externalFacts := ["主体是否为法人和非法人组织；是否列入名单；公示起算日与判断日期。"] },
   applicableOrganizationSanctions⟩

/-- 第7条对自然人的惩戒适用（仅在列入且在公示期内时返回完整措施列表）。 -/
@[legal_model] def applicableNaturalPersonSanctions
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd) :
    List Article7Sanction :=
  if listed && !isOrganizationSubject subject &&
      withinPublicityPeriod publicityStart publicityDay then
    art7Sanctions
  else
    []

@[legal_model] def applicableNaturalPersonSanctionsModel :
    LegalModel (SubjectKind → Bool → Ymd → Ymd → List Article7Sanction) :=
  ⟨{ source := srcArt7
     methods := [.literal, .systematic]
     conclusion := "只有列入名单的自然人在公示期内适用第7条六项惩戒，其余情形返回空列表。"
     scopeNote := "空列表表示第7条惩戒不可适用，不表示其他法律后果当然不存在。",
     externalFacts := ["主体是否为自然人；是否列入名单；公示起算日与判断日期。"] },
   applicableNaturalPersonSanctions⟩

/-- 惩戒程序准入的函数式表达：未列入或者不在公示期内的，返回 none。 -/
@[legal_model] def sanctionAccess? (subject : SubjectKind) (listed : Bool)
    (publicityStart publicityDay : Ymd) : Option SubjectKind :=
  if listed && withinPublicityPeriod publicityStart publicityDay then
    some subject
  else
    none

@[legal_model] def sanctionAccessModel :
    LegalModel (SubjectKind → Bool → Ymd → Ymd → Option SubjectKind) :=
  ⟨{ source := srcArt6
     methods := [.literal, .systematic]
     supporting :=
       [⟨srcArt7, .relatedProvision, "第7条同样要求有关机关和单位在公示期内实施惩戒。"⟩]
     conclusion := "第6条与第7条的惩戒均以列入名单且在公示期内为共同前提；任一前提不满足即返回 none。"
     scopeNote := "本函数仅控制公开惩戒准入，不涵盖第8条征信机构与金融机构的独立规则。" },
   sanctionAccess?⟩

theorem subject_category_asymmetry :
    isOrganizationSubject .naturalPerson = false ∧
    isOrganizationSubject .legalPerson = true ∧
    isOrganizationSubject .unincorporatedOrganization = true := by
  decide

theorem sanction_matrix_subject_asymmetry
    (listed : Bool) (publicityStart publicityDay : Ymd)
    (hListed : listed = true)
    (hPublicity : withinPublicityPeriod publicityStart publicityDay = true) :
    applicableOrganizationSanctions .naturalPerson listed publicityStart publicityDay = [] ∧
    applicableNaturalPersonSanctions .naturalPerson listed publicityStart publicityDay =
      art7Sanctions ∧
    applicableOrganizationSanctions .legalPerson listed publicityStart publicityDay =
      art6Sanctions ∧
    applicableNaturalPersonSanctions .legalPerson listed publicityStart publicityDay = [] ∧
    applicableOrganizationSanctions .unincorporatedOrganization listed publicityStart publicityDay =
      art6Sanctions ∧
    applicableNaturalPersonSanctions .unincorporatedOrganization listed publicityStart publicityDay = [] := by
  simp [applicableOrganizationSanctions, applicableNaturalPersonSanctions,
    isOrganizationSubject, hListed, hPublicity]

theorem nonPublicity_no_sanctions_fail_closed
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd)
    (hNotInPeriod : withinPublicityPeriod publicityStart publicityDay = false) :
    applicableOrganizationSanctions subject listed publicityStart publicityDay = [] ∧
    applicableNaturalPersonSanctions subject listed publicityStart publicityDay = [] ∧
    sanctionAccess? subject listed publicityStart publicityDay = none := by
  simp [applicableOrganizationSanctions, applicableNaturalPersonSanctions,
    sanctionAccess?, hNotInPeriod]

theorem unlisted_no_sanctions_fail_closed
    (subject : SubjectKind) (publicityStart publicityDay : Ymd) :
    applicableOrganizationSanctions subject false publicityStart publicityDay = [] ∧
    applicableNaturalPersonSanctions subject false publicityStart publicityDay = [] ∧
    sanctionAccess? subject false publicityStart publicityDay = none := by
  simp [applicableOrganizationSanctions, applicableNaturalPersonSanctions, sanctionAccess?]

theorem art6_art7_sanction_exits_exact
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd) :
    applicableOrganizationSanctions subject listed publicityStart publicityDay =
      (if listed && isOrganizationSubject subject &&
          withinPublicityPeriod publicityStart publicityDay then art6Sanctions else []) ∧
    applicableNaturalPersonSanctions subject listed publicityStart publicityDay =
      (if listed && !isOrganizationSubject subject &&
          withinPublicityPeriod publicityStart publicityDay then art7Sanctions else []) ∧
    sanctionAccess? subject listed publicityStart publicityDay =
      (if listed && withinPublicityPeriod publicityStart publicityDay then some subject else none) := by
  exact ⟨rfl, rfl, rfl⟩

theorem art6_art7_listed_vs_unlisted_in_window :
    applicableOrganizationSanctions .legalPerson true ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = art6Sanctions ∧
    applicableNaturalPersonSanctions .legalPerson true ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = [] ∧
    sanctionAccess? .legalPerson true ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = some .legalPerson ∧
    applicableOrganizationSanctions .legalPerson false ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = [] ∧
    applicableNaturalPersonSanctions .legalPerson false ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = [] ∧
    sanctionAccess? .legalPerson false ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = none := by
  decide

/-! ## 六、第8条：征信采集、查询与金融机构风险定价 -/

/-- 第8条第1款明列的两类征信信息活动。 -/
@[legal_model, legal_non_action] inductive CreditInfoUse where
  | collectSeriousDiscreditBehaviorInfo
  | provideQueryToFinancialInstitution
  deriving DecidableEq, Repr

@[legal_model] def creditInfoUses : List CreditInfoUse :=
  [.collectSeriousDiscreditBehaviorInfo, .provideQueryToFinancialInstitution]

@[legal_model] def creditInfoUsesBinding : LegalModel (List CreditInfoUse) :=
  ⟨{ source := srcArt8p1
     methods := [.literal]
     conclusion := "第8条第1款允许征信机构依法采集免税购物严重失信行为信息并向金融机构提供查询。"
     scopeNote := "以存在免税购物严重失信行为信息为前提；采集与查询的具体程序依征信法律法规执行。" },
   creditInfoUses⟩

@[legal_model] def creditInfoUsesMapping :
    LegalModel.EnumerationMapping creditInfoUsesBinding :=
  { entries :=
      [("采集免税购物严重失信行为信息", [.collectSeriousDiscreditBehaviorInfo]),
       ("向金融机构提供查询", [.provideQueryToFinancialInstitution])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第8条第1款：存在严重失信行为信息时，两类征信信息活动均获许可。 -/
@[legal_model] def creditInfoPermitted (seriousDiscreditBehaviorInfo : Bool)
    (_use : CreditInfoUse) : Bool :=
  seriousDiscreditBehaviorInfo

@[legal_model] def creditInfoPermittedModel :
    LegalModel (Bool → CreditInfoUse → Bool) :=
  ⟨{ source := srcArt8p1
     methods := [.literal]
     conclusion := "存在免税购物严重失信行为信息的，征信机构可依法采集并向金融机构提供查询；不存在该信息的，本款两项活动不适用。"
     scopeNote := "本模型仅刻画第8条第1款的许可前提，不替代个人信息保护与征信合规审查。" },
   creditInfoPermitted⟩

/-- 第8条第2款明列的金融机构风险定价与限制服务措施。 -/
@[legal_model, legal_non_action] inductive CreditRiskPricingMeasure where
  | raiseLoanRate
  | raisePropertyInsuranceRate
  | raiseTransactionCommission
  | restrictLoanService
  | restrictInsuranceService
  | restrictSponsorshipService
  | restrictUnderwritingService
  deriving DecidableEq, Repr

@[legal_model] def creditRiskPricingMeasures : List CreditRiskPricingMeasure :=
  [.raiseLoanRate,
   .raisePropertyInsuranceRate,
   .raiseTransactionCommission,
   .restrictLoanService,
   .restrictInsuranceService,
   .restrictSponsorshipService,
   .restrictUnderwritingService]

@[legal_model] def creditRiskPricingMeasuresBinding :
    LegalModel (List CreditRiskPricingMeasure) :=
  ⟨{ source := srcArt8p2
     methods := [.literal]
     conclusion := "第8条第2款列出金融机构可按风险定价原则提高贷款利率、财产保险费率和交易佣金，或者依法限制提供贷款、保险、保荐、承销等服务的措施。"
     scopeNote := "以风险定价原则为共同前提；各措施的最终适用可依金融监管规则与合同约定进一步细化。" },
   creditRiskPricingMeasures⟩

@[legal_model] def creditRiskPricingMeasuresMapping :
    LegalModel.EnumerationMapping creditRiskPricingMeasuresBinding :=
  { entries :=
      [("提高贷款利率", [.raiseLoanRate]),
       ("财产保险费率", [.raisePropertyInsuranceRate]),
       ("交易佣金", [.raiseTransactionCommission]),
       ("限制向其提供贷款、保险、保荐、承销等服务",
         [.restrictLoanService,
          .restrictInsuranceService,
          .restrictSponsorshipService,
          .restrictUnderwritingService])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第8条第2款：列入名单且遵循风险定价原则时，七类风险定价与限制服务措施均获许可。 -/
@[legal_model] def creditRiskPricingPermitted
    (listed riskPricingPrinciple : Bool) (measure : CreditRiskPricingMeasure) : Bool :=
  listed && riskPricingPrinciple && decide (measure ∈ creditRiskPricingMeasures)

@[legal_model] def creditRiskPricingPermittedModel :
    LegalModel (Bool → Bool → CreditRiskPricingMeasure → Bool) :=
  ⟨{ source := srcArt8p2
     methods := [.literal]
     conclusion := "对列入名单的主体，金融机构在遵循风险定价原则时，可采取第8条第2款所列提高利率、费率、佣金或者限制相关服务的措施。"
     scopeNote := "本条使用“可以”，不强制金融机构必须采取某项措施；风险定价原则由外部金融监管与个案核定。" },
   creditRiskPricingPermitted⟩

theorem art8_credit_info_authorized_iff
    (seriousInfo : Bool) (use : CreditInfoUse) :
    creditInfoPermitted seriousInfo use = true ↔ seriousInfo = true := by
  cases seriousInfo <;> cases use <;> simp [creditInfoPermitted]

theorem art8_riskPricing_permitted_iff
    (listed riskPricingPrinciple : Bool) (measure : CreditRiskPricingMeasure) :
    creditRiskPricingPermitted listed riskPricingPrinciple measure = true ↔
      listed = true ∧ riskPricingPrinciple = true ∧
        measure ∈ creditRiskPricingMeasures := by
  cases listed <;> cases riskPricingPrinciple <;>
    simp [creditRiskPricingPermitted]

/-! ## 七、第9条：社会信用治理事项转致接口 -/

/-- 第9条转致《海南自由贸易港社会信用条例》办理的五类工作事项。 -/
@[legal_model, legal_non_action] inductive SocialCreditMatter where
  | informationCollection
  | informationSharing
  | informationDisclosure
  | objectionHandling
  | creditRepair
  deriving DecidableEq, Repr

@[legal_model] def art9Matters : List SocialCreditMatter :=
  [.informationCollection,
   .informationSharing,
   .informationDisclosure,
   .objectionHandling,
   .creditRepair]

@[legal_model] def art9MattersBinding : LegalModel (List SocialCreditMatter) :=
  ⟨{ source := srcArt9
     methods := [.literal]
     conclusion := "第9条将免税购物失信信息归集、共享、公开、异议处理和信用修复五项工作转致《海南自由贸易港社会信用条例》办理。"
     scopeNote := "本规定不另行设定上述五项程序规则，统一以社会信用条例为接口。" },
   art9Matters⟩

@[legal_model] def art9MattersMapping :
    LegalModel.EnumerationMapping art9MattersBinding :=
  { entries :=
      [("归集", [.informationCollection]),
       ("共享", [.informationSharing]),
       ("公开", [.informationDisclosure]),
       ("异议处理", [.objectionHandling]),
       ("信用修复", [.creditRepair])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第9条转致目标规范。 -/
@[legal_model, legal_non_action] inductive CreditReferralDestination where
  | hainanFtpSocialCreditRegulations
  deriving DecidableEq, Repr

@[legal_model] def art9Destinations : List CreditReferralDestination :=
  [.hainanFtpSocialCreditRegulations]

@[legal_model] def art9DestinationsBinding : LegalModel (List CreditReferralDestination) :=
  ⟨{ source := srcArt9
     methods := [.literal]
     conclusion := "第9条的五项社会信用工作统一指向《海南自由贸易港社会信用条例》这一转致规范。"
     scopeNote := "具体办理规则以该条例及其配套规定为准。" },
   art9Destinations⟩

@[legal_model] def art9DestinationsMapping :
    LegalModel.EnumerationMapping art9DestinationsBinding :=
  { entries :=
      [("《海南自由贸易港社会信用条例》", [.hainanFtpSocialCreditRegulations])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第9条：任一五类事项均转致《海南自由贸易港社会信用条例》。 -/
@[legal_model] def art9Referral (_matter : SocialCreditMatter) : CreditReferralDestination :=
  .hainanFtpSocialCreditRegulations

@[legal_model] def art9ReferralModel :
    LegalModel (SocialCreditMatter → CreditReferralDestination) :=
  ⟨{ source := srcArt9
     methods := [.literal, .systematic]
     conclusion := "归集、共享、公开、异议处理和信用修复均不发生本规定独立程序规则，而统一转致《海南自由贸易港社会信用条例》。"
     scopeNote := "显性接口供下游社会信用条例模型承接，不在本模块重述其程序要件。" },
   art9Referral⟩

theorem art9_all_matters_complete (matter : SocialCreditMatter) :
    matter ∈ art9Matters := by
  cases matter <;> simp [art9Matters]

theorem art9_referral_uniform (matter : SocialCreditMatter) :
    art9Referral matter = .hainanFtpSocialCreditRegulations := by
  rfl

/-! ## 八、第7条第1项本地禁止与第1条上位法点对点桥接 -/

/-- 第7条第1项：列入名单的自然人在公示期内不得享受免税购物政策。 -/
@[legal_model] def localDutyFreeShoppingBan
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd) : Bool :=
  listed && !isOrganizationSubject subject &&
    withinPublicityPeriod publicityStart publicityDay

@[legal_model] def localDutyFreeShoppingBanModel :
    LegalModel (SubjectKind → Bool → Ymd → Ymd → Bool) :=
  ⟨{ source := srcArt7
     methods := [.literal]
     conclusion := "只有列入名单的自然人在公示期内触发“不得享受免税购物政策”的本地禁止。"
     scopeNote := "该禁止与第8条金融机构风险定价、第6条组织惩戒相互独立。" },
   localDutyFreeShoppingBan⟩

/-- 第1条上位法桥接：《海南自由贸易港法》第29条第3款离岛免税封关前后制度接口。 -/
@[legal_model] def offshoreDutyFreePolicyInterface
    (stage : ClosureStage) (isDepartingTraveler picksUpAndLeavesIsland : Bool) :
    OffshoreDutyFreeOutcome :=
  offshoreDutyFreeTax stage isDepartingTraveler picksUpAndLeavesIsland

@[legal_model] def offshoreDutyFreePolicyInterfaceModel :
    LegalModel (ClosureStage → Bool → Bool → OffshoreDutyFreeOutcome) :=
  ⟨{ source := srcArt1
     methods := [.literal, .systematic]
     conclusion := "第1条明列《中华人民共和国海南自由贸易港法》为上位法依据；离岛免税政策在封关简并税制前适用离岛旅客购买免税物品并提货离岛的三税免征规则，封关后转由国务院有关部门会同海南省制定的办法调整。"
     scopeNote := "直接桥接《海南自由贸易港法》第29条第3款既有模型，不改变其法定构成要件与封关后授权边界。" },
   offshoreDutyFreePolicyInterface⟩

/-- 第1条上位法桥接：《立法法》第84条第3款海南自由贸易港法规授权有效性。 -/
@[legal_model] def hainanFtpRegulationAuthorityValid (facts : Art84AuthorizedRegFacts) : Bool :=
  decide (art84SpecialAuthorizedRegValid.expected facts = .established)

@[legal_model] def hainanFtpRegulationAuthorityValidModel :
    LegalModel (Art84AuthorizedRegFacts → Bool) :=
  ⟨{ source := srcArt1
     methods := [.literal, .systematic]
     conclusion := "第1条将制定本规定锚定于《中华人民共和国海南自由贸易港法》；海南自由贸易港法规须有法律规定依据并仅在海南自由贸易港范围内实施，方可确认授权有效性。"
     scopeNote := "直接桥接《立法法》第84条第3款授权模型；经济特区授权决定与浦东新区授权决定均不能替代海南自由贸易港法规的法律规定授权。" },
   hainanFtpRegulationAuthorityValid⟩

/-- 第1条综合桥接：离岛免税制度接口与海南自贸港法规授权同时成立。 -/
@[legal_model] def upperLawBridgeCheck
    (stage : ClosureStage) (isDepartingTraveler picksUpAndLeavesIsland : Bool)
    (facts : Art84AuthorizedRegFacts) : Bool :=
  decide (offshoreDutyFreePolicyInterface stage isDepartingTraveler
      picksUpAndLeavesIsland = .exemptImportTariffVatConsumption) &&
    hainanFtpRegulationAuthorityValid facts

@[legal_model] def upperLawBridgeCheckModel :
    LegalModel (ClosureStage → Bool → Bool → Art84AuthorizedRegFacts → Bool) :=
  ⟨{ source := srcArt1
     methods := [.literal, .systematic]
     supporting :=
       [⟨srcArt3, .relatedProvision, "第3条以离岛旅客免税购物与岛内居民“零关税”进境商品监管规定为适用前提。"⟩,
        ⟨srcArt7, .relatedProvision, "第7条第1项以不得享受免税购物政策为自然人惩戒措施之一。"⟩]
     conclusion := "本规定对免税购物严重失信主体的惩戒，以海南自由贸易港法规有效授权为前提，并与封关前后离岛免税制度接口点对点衔接。"
     scopeNote := "桥接核对不改变上位法构成要件；封关后离岛免税制度仍依国务院有关部门会同海南省制定的办法具体化。" },
   upperLawBridgeCheck⟩

theorem art7_dutyFreeBan_iff
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd) :
    localDutyFreeShoppingBan subject listed publicityStart publicityDay = true ↔
      listed = true ∧ isOrganizationSubject subject = false ∧
        withinPublicityPeriod publicityStart publicityDay = true := by
  cases listed <;> cases hOrg : isOrganizationSubject subject <;>
    cases hPub : withinPublicityPeriod publicityStart publicityDay <;>
    simp [localDutyFreeShoppingBan, hOrg, hPub]

theorem art7_dutyFreeBan_implies_sanction
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd)
    (hBan : localDutyFreeShoppingBan subject listed publicityStart publicityDay = true) :
    Article7Sanction.noDutyFreePolicy ∈
      applicableNaturalPersonSanctions subject listed publicityStart publicityDay := by
  cases listed <;> cases hOrg : isOrganizationSubject subject <;>
    cases hPub : withinPublicityPeriod publicityStart publicityDay <;>
    simp_all [localDutyFreeShoppingBan, applicableNaturalPersonSanctions, art7Sanctions]

theorem invalid_day_never_triggers_sanction
    (subject : SubjectKind) (listed : Bool) (publicityStart publicityDay : Ymd)
    (hInv : publicityDay.valid = false) :
    localDutyFreeShoppingBan subject listed publicityStart publicityDay = false ∧
    applicableNaturalPersonSanctions subject listed publicityStart publicityDay = [] ∧
    applicableOrganizationSanctions subject listed publicityStart publicityDay = [] ∧
    sanctionAccess? subject listed publicityStart publicityDay = none := by
  have hPub : withinPublicityPeriod publicityStart publicityDay = false :=
    withinPublicityPeriod_invalid_day_false publicityStart publicityDay hInv
  simp [localDutyFreeShoppingBan, applicableNaturalPersonSanctions,
    applicableOrganizationSanctions, sanctionAccess?, hPub]

theorem art7_invalid_date_and_leap_day_counterexamples :
    localDutyFreeShoppingBan .naturalPerson true ⟨2022, 1, 1⟩ ⟨2023, 2, 28⟩ = true ∧
    localDutyFreeShoppingBan .naturalPerson true ⟨2022, 1, 1⟩ ⟨2023, 2, 29⟩ = false ∧
    applicableNaturalPersonSanctions .naturalPerson true ⟨2022, 1, 1⟩ ⟨2023, 2, 29⟩ = [] ∧
    sanctionAccess? .naturalPerson true ⟨2022, 1, 1⟩ ⟨2023, 2, 29⟩ = none ∧
    localDutyFreeShoppingBan .naturalPerson true ⟨2022, 1, 1⟩ ⟨2024, 2, 29⟩ = true ∧
    localDutyFreeShoppingBan .naturalPerson true ⟨2022, 1, 1⟩ ⟨2022, 1, 1⟩ = true ∧
    localDutyFreeShoppingBan .naturalPerson true ⟨2022, 1, 1⟩ ⟨2025, 1, 1⟩ = true ∧
    localDutyFreeShoppingBan .naturalPerson true ⟨2022, 1, 1⟩ ⟨2025, 1, 2⟩ = false := by
  decide

theorem hainanFtpRegulation_art84_valid (facts : Art84AuthorizedRegFacts)
    (hKind : facts.kind = .hainanFreeTradePort)
    (hAuth : facts.hasStatutoryAuthorization = .established)
    (hZone : facts.appliedOnlyInDesignatedZone = .established) :
    hainanFtpRegulationAuthorityValid facts = true := by
  unfold hainanFtpRegulationAuthorityValid art84SpecialAuthorizedRegValid
  simp [hKind, hAuth, hZone, CnLaw.Organization.FactStatus.and]

theorem upperLaw_bridge_preClosure_departingTraveler
    (isDepartingTraveler picksUpAndLeavesIsland : Bool)
    (hTraveler : isDepartingTraveler = true)
    (hPickup : picksUpAndLeavesIsland = true) :
    offshoreDutyFreePolicyInterface .beforeClosureAndSimplification
        isDepartingTraveler picksUpAndLeavesIsland =
      .exemptImportTariffVatConsumption ∧
    offshoreDutyFreePolicyInterface .afterClosureAndSimplification
        isDepartingTraveler picksUpAndLeavesIsland =
      .governedByPostClosureMeasures := by
  simp [offshoreDutyFreePolicyInterface, offshoreDutyFreeTax, hTraveler, hPickup]

theorem upperLaw_bridge_offshoreDutyFree_and_art84
    (stage : ClosureStage) (isDepartingTraveler picksUpAndLeavesIsland : Bool)
    (facts : Art84AuthorizedRegFacts) :
    upperLawBridgeCheck stage isDepartingTraveler picksUpAndLeavesIsland facts = true ↔
      offshoreDutyFreePolicyInterface stage isDepartingTraveler picksUpAndLeavesIsland =
          .exemptImportTariffVatConsumption ∧
        art84SpecialAuthorizedRegValid.expected facts = .established := by
  unfold upperLawBridgeCheck hainanFtpRegulationAuthorityValid
  simp

theorem upperLaw_bridge_integrated
    (isDepartingTraveler picksUpAndLeavesIsland : Bool)
    (hTraveler : isDepartingTraveler = true)
    (hPickup : picksUpAndLeavesIsland = true)
    (facts : Art84AuthorizedRegFacts)
    (hKind : facts.kind = .hainanFreeTradePort)
    (hAuth : facts.hasStatutoryAuthorization = .established)
    (hZone : facts.appliedOnlyInDesignatedZone = .established)
    (listed : Bool) (publicityStart publicityDay : Ymd)
    (hListed : listed = true)
    (hPublicity : withinPublicityPeriod publicityStart publicityDay = true) :
    offshoreDutyFreePolicyInterface .beforeClosureAndSimplification
        isDepartingTraveler picksUpAndLeavesIsland =
      .exemptImportTariffVatConsumption ∧
    art84SpecialAuthorizedRegValid.expected facts = .established ∧
    localDutyFreeShoppingBan .naturalPerson listed publicityStart publicityDay = true := by
  refine ⟨?_, ?_, ?_⟩
  · simp [offshoreDutyFreePolicyInterface, offshoreDutyFreeTax, hTraveler, hPickup]
  · have hv := hainanFtpRegulation_art84_valid facts hKind hAuth hZone
    unfold hainanFtpRegulationAuthorityValid at hv
    simpa using hv
  · simp [localDutyFreeShoppingBan, isOrganizationSubject, hListed, hPublicity]

/-! ## 九、匿名回归样例 -/

-- 第3条：刑罚情形、两次行政处罚情形列入；无任何情形不列入
example : art3Listed ⟨.naturalPerson, true, 0, false, false⟩ = true ∧
    art3Listed ⟨.legalPerson, false, 2, false, false⟩ = true ∧
    art3Listed ⟨.unincorporatedOrganization, false, 1, false, false⟩ = false := by
  decide

-- 第4条：2022年1月1日生效的文书，十五日推送截止日为2022年1月16日
example : infoPushDeadline ⟨2022, 1, 1⟩ = .determined ⟨2022, 1, 16⟩ := by
  decide

-- 第5条第2款：三年公示期首尾日均在内，起算三年后的次日已超出
example : withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2022, 1, 1⟩ = true ∧
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2025, 1, 1⟩ = true ∧
    withinPublicityPeriod ⟨2022, 1, 1⟩ ⟨2025, 1, 2⟩ = false := by
  decide

-- 第6—7条：主体分流与公示期外空列表
example : applicableOrganizationSanctions .naturalPerson true ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = [] ∧
    applicableNaturalPersonSanctions .naturalPerson true ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ =
      art7Sanctions ∧
    applicableOrganizationSanctions .legalPerson true ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ =
      art6Sanctions ∧
    applicableNaturalPersonSanctions .unincorporatedOrganization true ⟨2022, 1, 1⟩ ⟨2022, 6, 1⟩ = [] := by
  decide

example : applicableOrganizationSanctions .legalPerson true ⟨2022, 1, 1⟩ ⟨2026, 1, 1⟩ = [] ∧
    applicableNaturalPersonSanctions .naturalPerson true ⟨2022, 1, 1⟩ ⟨2026, 1, 1⟩ = [] := by
  decide

-- 第8条：征信采集与查询以严重失信信息存在为前提；风险定价以列入和风险定价原则为前提
example : creditInfoPermitted true .collectSeriousDiscreditBehaviorInfo = true ∧
    creditInfoPermitted false .provideQueryToFinancialInstitution = false ∧
    creditRiskPricingPermitted true true .raiseLoanRate = true ∧
    creditRiskPricingPermitted false true .restrictLoanService = false := by
  decide

-- 第9条：五类事项均转致社会信用条例
example : art9Referral .informationCollection = .hainanFtpSocialCreditRegulations ∧
    art9Referral .creditRepair = .hainanFtpSocialCreditRegulations := by
  decide

-- 第84条第3款：海南自由贸易港法规具备法律规定授权并限定在自贸港范围内实施时有效
example : hainanFtpRegulationAuthorityValid
      { kind := .hainanFreeTradePort
        hasNpcAuthorizationDecision := .negated
        hasNpcscAuthorizationDecision := .negated
        hasStatutoryAuthorization := .established
        appliedOnlyInDesignatedZone := .established } = true := by
  decide

end CnLaw.Semantics.Administrative.HainanFtp.DutyFreeDiscredit