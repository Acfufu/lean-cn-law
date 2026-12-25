import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港“二线口岸”通关信用管理若干规定》通关信用分级、异议期限与严重失信主体名单

- **正式法名**：《海南自由贸易港“二线口岸”通关信用管理若干规定》（待补充登记键 `hainan_ftp_second_line_credit_2025`）
- **法源版本**：2025年7月30日海南省第七届人民代表大会常务委员会第十九次会议通过，2025年7月31日海南省人民代表大会常务委员会公告第82号公布，自2025年12月18日起施行（`2025-12-18`）。
- **官方来源**：海南省人民代表大会常务委员会公告第82号公布文本；北大法宝 CLI.10.9056235 核对一致。
- **建模范围**：
  1. 第5—9条：经营主体三级分类（高级认证企业 / 白名单 / 重点关注名单）、个人二级分类（白名单 / 重点关注名单）、高级认证企业认定要件及自动移出条件分化；
  2. 第10条：异议处理期限链（1个工作日标注、7个工作日核查告知、复杂情形经批准累计不超过15个工作日）；
  3. 第11—14条：高级认证企业、白名单经营主体、重点关注名单经营主体与个人的激励及重点监管措施；
  4. 第17—24条：反走私、海事严重失信主体名单认定（24个月内两次以上、较重行政处罚五类）、公示期三年、届满处置、满一年提前移出与三个工作日撤销决定；
  5. 第2条 ↔ 《海南自由贸易港法》第14条“二线”监管方向不对称桥接；第1条 ↔ 《立法法》第84条第3款海南自由贸易港法规特殊授权桥接。

期限口径以月/年直接计量：一年=`12`个月，三年=`36`个月，二十四个月=`24`个月；不将年、月折算为固定天数近似值。工作日与自然日、月、年分别使用各自的计量单位。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.SecondLineCustomsCredit

open CnLaw
open CnLaw.LawSource
open CnLaw.Interpretation
open CnLaw.Organization
open CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax
open CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-! ## 零、法源构造与期限常量 -/

@[legal_auxiliary "地方性法规《海南自由贸易港“二线口岸”通关信用管理若干规定》（2025-12-18施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_second_line_credit_2025" "海南自由贸易港“二线口岸”通关信用管理若干规定",
   "2025-12-18", .ordinary article, paragraph⟩

@[legal_auxiliary "第7条、第9条、第21条“三年”期间按月直接计量的精确月数常量（不折算为天数）"]
def threeYearMonths : Nat := 36

@[legal_auxiliary "第23条“一年”期间按月直接计量的精确月数常量（不折算为天数）"]
def oneYearMonths : Nat := 12

@[legal_auxiliary "第17条、第18条“二十四个月”处罚计数窗口的精确月数常量"]
def twentyFourMonths : Nat := 24

/-! ## 一、第5—9条：经营主体与个人通关信用分类及自动移出 -/

/-- 第5条经营主体三级通关信用分类。 -/
@[legal_model, legal_non_action]
inductive EntityCreditClass where
  | seniorCertified
  | whitelist
  | keyAttention
  deriving DecidableEq, Repr

@[legal_model] def entityCreditClassesBinding : LegalModel (List EntityCreditClass) :=
  ⟨{ source := ⟨hainanProvision 5 "1",
        "省人民政府营商环境建设主管部门、海口海关依据相关经营主体和个人的信用状况，将经营主体分别列入高级认证企业、白名单、重点关注名单，将个人分别列入白名单、重点关注名单，实施信用管理。"⟩
     methods := [.literal]
     conclusion := "第5条将经营主体通关信用分类限定为高级认证企业、白名单、重点关注名单三级。"
     scopeNote := "本条仅确定经营主体的三级类别名称；高级认证企业要件见第6条，列入与移出条件见第7—8条。" },
   [.seniorCertified, .whitelist, .keyAttention]⟩

@[legal_model] def entityCreditClassesMapping :
    LegalModel.EnumerationMapping entityCreditClassesBinding :=
  { entries :=
      [("高级认证企业", [.seniorCertified]),
       ("白名单", [.whitelist]),
       ("重点关注名单", [.keyAttention])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第5条个人二级通关信用分类。 -/
@[legal_model, legal_non_action]
inductive IndividualCreditClass where
  | whitelist
  | keyAttention
  deriving DecidableEq, Repr

@[legal_model] def individualCreditClassesBinding : LegalModel (List IndividualCreditClass) :=
  ⟨{ source := ⟨hainanProvision 5 "1",
        "省人民政府营商环境建设主管部门、海口海关依据相关经营主体和个人的信用状况，将经营主体分别列入高级认证企业、白名单、重点关注名单，将个人分别列入白名单、重点关注名单，实施信用管理。"⟩
     methods := [.literal]
     conclusion := "第5条将个人通关信用分类限定为白名单、重点关注名单二级，不设高级认证企业类别。"
     scopeNote := "个人列入与移出条件见第9条，个人分类对应的措施见第14条。" },
   [.whitelist, .keyAttention]⟩

@[legal_model] def individualCreditClassesMapping :
    LegalModel.EnumerationMapping individualCreditClassesBinding :=
  { entries :=
      [("白名单", [.whitelist]),
       ("重点关注名单", [.keyAttention])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第6条高级认证企业认定要件的外部事实输入。 -/
@[legal_auxiliary "第6条高级认证企业认定要件的外部事实输入，非有限法条枚举"]
structure SeniorCertifiedFacts where
  enterpriseApplied : Bool
  certifiedUnderNationalStandardsAndProcedure : Bool
  deriving DecidableEq, Repr

/-- 第6条高级认证企业认定要件：企业申请 + 按国家有关标准和程序认证。 -/
@[legal_model] def isSeniorCertifiedEnterprise (f : SeniorCertifiedFacts) : Bool :=
  f.enterpriseApplied && f.certifiedUnderNationalStandardsAndProcedure

@[legal_model] def seniorCertifiedDefinitionModel : LegalModel (SeniorCertifiedFacts → Bool) :=
  ⟨{ source := ⟨hainanProvision 6 "1",
        "本规定第五条所称的高级认证企业，是指海关根据企业申请，按照国家有关标准和程序认证的海关高级认证企业。"⟩
     methods := [.literal]
     conclusion := "高级认证企业须同时满足企业申请与依据国家有关标准和程序认证两项要件。"
     scopeNote := "本条界定第5条高级认证企业的资格来源；认证机关与具体标准程序由上位规定细化，本模型仅提取可计算的要件合取。" },
   isSeniorCertifiedEnterprise⟩

theorem seniorCertified_iff (f : SeniorCertifiedFacts) :
    isSeniorCertifiedEnterprise f = true ↔
      f.enterpriseApplied = true ∧ f.certifiedUnderNationalStandardsAndProcedure = true := by
  simp [isSeniorCertifiedEnterprise, Bool.and_eq_true]

/-- 第7条第1款经营主体列入重点关注名单的四类法定情形。 -/
@[legal_model, legal_non_action]
inductive EntityAttentionGround where
  | lowestIndustryCredit
  | smugglingAdministrativePenalty
  | seriousDishonestyListed
  | otherStatutoryGround
  deriving DecidableEq, Repr

@[legal_model] def entityAttentionGroundsBinding : LegalModel (List EntityAttentionGround) :=
  ⟨{ source := ⟨hainanProvision 7 "1",
        "经营主体有下列情形之一的，列入重点关注名单：（一）被海关、海事、反走私综合治理、交通运输、邮政管理、农业农村、林业、市场监督管理、税务等部门和单位列入本行业信用评价最低等级的；（二）构成走私行为被处以行政处罚的；（三）依照法律、法规以及国家有关规定被列入严重失信主体名单的；（四）其他依法应当列入重点关注名单的情形。"⟩
     methods := [.literal]
     conclusion := "第7条第1款列举经营主体列入重点关注名单的四类情形。"
     scopeNote := "第（一）项行业信用评价最低等级情形与第（二）至（四）项情形在第7条第2款、第3款适用不同的自动移出规则。"
     supporting :=
       [⟨⟨hainanProvision 7 "2",
          "经营主体不再具有前款第一项规定情形且不存在第二项至第四项列入情形的，自动移出重点关注名单。"⟩,
         .relatedProvision, "第7条第2款规定第（一）项情形的即刻自动移出条件。"⟩,
        ⟨⟨hainanProvision 7 "3",
          "经营主体因存在前款第二项至第四项规定情形被列入重点关注名单满三年，未发生前款规定情形的，自动移出重点关注名单。"⟩,
         .relatedProvision, "第7条第3款规定第（二）至（四）项情形满三年的自动移出条件。"⟩] },
   [.lowestIndustryCredit, .smugglingAdministrativePenalty, .seriousDishonestyListed, .otherStatutoryGround]⟩

@[legal_model] def entityAttentionGroundsMapping :
    LegalModel.EnumerationMapping entityAttentionGroundsBinding :=
  { entries :=
      [("列入本行业信用评价最低等级", [.lowestIndustryCredit]),
       ("构成走私行为被处以行政处罚", [.smugglingAdministrativePenalty]),
       ("依照法律、法规以及国家有关规定被列入严重失信主体名单", [.seriousDishonestyListed]),
       ("其他依法应当列入重点关注名单的情形", [.otherStatutoryGround])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第9条第1款个人列入重点关注名单的三类法定情形。 -/
@[legal_model, legal_non_action]
inductive IndividualAttentionGround where
  | smugglingAdministrativePenalty
  | antiSmugglingOrMaritimeSeriousDishonestyListed
  | otherStatutoryGround
  deriving DecidableEq, Repr

@[legal_model] def individualAttentionGroundsBinding : LegalModel (List IndividualAttentionGround) :=
  ⟨{ source := ⟨hainanProvision 9 "1",
        "个人有下列情形之一的，列入重点关注名单：（一）构成走私行为被处以行政处罚的；（二）依照本规定被列入反走私、海事严重失信主体名单的；（三）其他依法应当列入重点关注名单的情形。"⟩
     methods := [.literal]
     conclusion := "第9条第1款列举个人列入重点关注名单的三类情形。"
     scopeNote := "个人被列入重点关注名单满三年且未发生新情形的自动移出，规则见第9条第2款；重点关注名单以外个人列入白名单，见第9条第3款。" },
   [.smugglingAdministrativePenalty, .antiSmugglingOrMaritimeSeriousDishonestyListed, .otherStatutoryGround]⟩

@[legal_model] def individualAttentionGroundsMapping :
    LegalModel.EnumerationMapping individualAttentionGroundsBinding :=
  { entries :=
      [("构成走私行为被处以行政处罚", [.smugglingAdministrativePenalty]),
       ("依照本规定被列入反走私、海事严重失信主体名单", [.antiSmugglingOrMaritimeSeriousDishonestyListed]),
       ("其他依法应当列入重点关注名单的情形", [.otherStatutoryGround])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第7—8条：经营主体通关信用分类判定。
第7条“有下列情形之一的，列入重点关注名单”按强制列入处理；第8条将高级认证企业和重点关注名单以外的经营主体兜底列入白名单。 -/
@[legal_model] def classifyEntityCredit (isSeniorCertifiedEnterprise : Bool)
    (hasAttentionGround : Bool) : EntityCreditClass :=
  if hasAttentionGround then .keyAttention
  else if isSeniorCertifiedEnterprise then .seniorCertified
  else .whitelist

@[legal_model] def classifyEntityCreditModel : LegalModel (Bool → Bool → EntityCreditClass) :=
  ⟨{ source := entityCreditClassesBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "经营主体存在第7条重点关注情形的列入重点关注名单；无重点关注情形且属于第6条高级认证企业的列入高级认证企业；其余经营主体依第8条兜底列入白名单。"
     scopeNote := "第8条“高级认证企业和重点关注名单以外的经营主体，列入白名单”构成兜底规则；本函数将第7条强制列入置于第8条兜底之前。"
     assumptions := ["同时具备高级认证企业资格与第7条重点关注情形的，模型依第7条强制列入规则作重点关注名单优先处理（解释选择，待法学复核）。"]
     supporting :=
       [⟨⟨hainanProvision 8 "1",
          "高级认证企业和重点关注名单以外的经营主体，列入白名单。"⟩,
         .relatedProvision, "第8条规定高级认证企业与重点关注名单之外的经营主体兜底列入白名单。"⟩] },
   classifyEntityCredit⟩

theorem entityCredit_whitelist_iff (senior attention : Bool) :
    classifyEntityCredit senior attention = .whitelist ↔ senior = false ∧ attention = false := by
  cases senior <;> cases attention <;> simp [classifyEntityCredit]

theorem entityCredit_senior_iff (senior attention : Bool) :
    classifyEntityCredit senior attention = .seniorCertified ↔
      senior = true ∧ attention = false := by
  cases senior <;> cases attention <;> simp [classifyEntityCredit]

theorem entityCredit_attention_iff (senior attention : Bool) :
    classifyEntityCredit senior attention = .keyAttention ↔ attention = true := by
  cases senior <;> cases attention <;> simp [classifyEntityCredit]

/-- 第9条：个人通关信用分类判定（重点关注名单以外个人兜底列入白名单）。 -/
@[legal_model] def classifyIndividualCredit (hasAttentionGround : Bool) : IndividualCreditClass :=
  if hasAttentionGround then .keyAttention else .whitelist

@[legal_model] def classifyIndividualCreditModel : LegalModel (Bool → IndividualCreditClass) :=
  ⟨{ source := individualCreditClassesBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "个人存在第9条第1款情形的列入重点关注名单；其余个人依第9条第3款列入白名单。"
     scopeNote := "第9条第2款规定满三年且未发生新情形的自动移出；第3款规定重点关注名单以外个人兜底列入白名单。"
     supporting :=
       [⟨⟨hainanProvision 9 "3",
          "重点关注名单以外的个人，列入白名单。"⟩,
         .relatedProvision, "第9条第3款明确个人白名单的兜底规则。"⟩] },
   classifyIndividualCredit⟩

theorem individualCredit_whitelist_iff (attention : Bool) :
    classifyIndividualCredit attention = .whitelist ↔ attention = false := by
  cases attention <;> simp [classifyIndividualCredit]

/-- 第7条第2—3款：经营主体重点关注名单自动移出判定。
第（一）项行业信用评价最低等级情形：不再具有该情形且不存在第（二）至（四）项情形时即刻自动移出；
第（二）至（四）项情形：列入满三年（36个月）且未发生新情形的自动移出。 -/
@[legal_model] def entityAttentionAutoRemoved (ground : EntityAttentionGround)
    (lowestRatingCeased anyOtherGround : Bool) (monthsListed : Nat)
    (newGroundDuringListing : Bool) : Bool :=
  match ground with
  | .lowestIndustryCredit => lowestRatingCeased && !anyOtherGround
  | .smugglingAdministrativePenalty
  | .seriousDishonestyListed
  | .otherStatutoryGround =>
      decide (threeYearMonths ≤ monthsListed) && !newGroundDuringListing

@[legal_model] def entityAttentionAutoRemovedModel :
    LegalModel (EntityAttentionGround → Bool → Bool → Nat → Bool → Bool) :=
  ⟨{ source := entityAttentionGroundsBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "经营主体因第7条第1款第（一）项被列入重点关注名单的，不再具有该情形且无第（二）至（四）项情形时即刻自动移出；因第（二）至（四）项被列入的，满三年（36个月）且未发生新情形时自动移出。"
     scopeNote := "期限以月直接计量，“满三年”=36个月，不使用固定天数近似值；移出条件按列入情形类型分化。"
     supporting :=
       [⟨⟨hainanProvision 7 "2",
          "经营主体不再具有前款第一项规定情形且不存在第二项至第四项列入情形的，自动移出重点关注名单。"⟩,
         .relatedProvision, "第（一）项情形的立即移出规则。"⟩,
        ⟨⟨hainanProvision 7 "3",
          "经营主体因存在前款第二项至第四项规定情形被列入重点关注名单满三年，未发生前款规定情形的，自动移出重点关注名单。"⟩,
         .relatedProvision, "第（二）至（四）项情形的三年期满移出规则。"⟩] },
   entityAttentionAutoRemoved⟩

theorem entityAttention_lowestRating_immediate
    (lowestRatingCeased anyOtherGround : Bool) :
    entityAttentionAutoRemoved .lowestIndustryCredit lowestRatingCeased anyOtherGround 0 false = true ↔
      lowestRatingCeased = true ∧ anyOtherGround = false := by
  cases lowestRatingCeased <;> cases anyOtherGround <;> simp [entityAttentionAutoRemoved]

theorem entityAttention_smuggling_threeYear_iff
    (monthsListed : Nat) (newGroundDuringListing : Bool) :
    entityAttentionAutoRemoved .smugglingAdministrativePenalty true true monthsListed
        newGroundDuringListing = true ↔
      threeYearMonths ≤ monthsListed ∧ newGroundDuringListing = false := by
  cases newGroundDuringListing
  case false =>
    simp [entityAttentionAutoRemoved]
  case true =>
    simp [entityAttentionAutoRemoved]

theorem entityAttention_lowest_vs_threeYear_differentiated :
    entityAttentionAutoRemoved .lowestIndustryCredit true false 0 false = true ∧
    entityAttentionAutoRemoved .smugglingAdministrativePenalty true true 35 false = false ∧
    entityAttentionAutoRemoved .smugglingAdministrativePenalty true true 36 false = true ∧
    entityAttentionAutoRemoved .seriousDishonestyListed true true 36 true = false := by
  decide

/-- 第9条第2款：个人被列入重点关注名单满三年（36个月）且未发生新情形的自动移出。 -/
@[legal_model] def individualAttentionAutoRemoved (monthsListed : Nat)
    (newGroundDuringListing : Bool) : Bool :=
  decide (threeYearMonths ≤ monthsListed) && !newGroundDuringListing

@[legal_model] def individualAttentionAutoRemovedModel : LegalModel (Nat → Bool → Bool) :=
  ⟨{ source := individualAttentionGroundsBinding.reading.source
     methods := [.literal]
     conclusion := "个人被列入重点关注名单满三年（36个月）且未发生第9条第1款规定情形的，自动移出重点关注名单。"
     scopeNote := "期限以月直接计量，“满三年”=36个月，不折算为天数。"
     supporting :=
       [⟨⟨hainanProvision 9 "2",
          "个人被列入重点关注名单满三年，未发生前款规定情形的，自动移出重点关注名单。"⟩,
         .relatedProvision, "第9条第2款明确个人重点关注名单的三年期满自动移出规则。"⟩] },
   individualAttentionAutoRemoved⟩

theorem individualAttention_removed_iff (monthsListed : Nat) (newGroundDuringListing : Bool) :
    individualAttentionAutoRemoved monthsListed newGroundDuringListing = true ↔
      threeYearMonths ≤ monthsListed ∧ newGroundDuringListing = false := by
  cases newGroundDuringListing
  case false =>
    simp [individualAttentionAutoRemoved]
  case true =>
    simp [individualAttentionAutoRemoved]

/-! ## 二、第10条：通关信用分类异议处理期限链 -/

/-- 第10条第3款异议处理期限链的计算结果（单位：工作日）。 -/
@[legal_auxiliary "第10条异议处理期限链的计算结果（单位：工作日），属结构化输出而非有限法条枚举"]
structure ObjectionDeadline where
  annotationDays : Nat
  baseDays : Nat
  totalDays : Nat
  deriving DecidableEq, Repr

/-- 第10条第3款异议处理期限计算：
收到异议申请之日起1个工作日内作出异议标注，7个工作日内核查告知；情况复杂经负责人批准的，异议处理期限累计不得超过15个工作日；国家另有规定的从其规定（本模型返回 `none` 交由上位规定处理）。 -/
@[legal_model] def computeObjectionDeadline (stateOtherRule : Bool) (complexCase : Bool)
    (approvedByAuthorityHead : Bool) : Option ObjectionDeadline :=
  if stateOtherRule then none
  else if complexCase && approvedByAuthorityHead then
    some { annotationDays := 1, baseDays := 7, totalDays := 15 }
  else
    some { annotationDays := 1, baseDays := 7, totalDays := 7 }

@[legal_model] def computeObjectionDeadlineModel :
    LegalModel (Bool → Bool → Bool → Option ObjectionDeadline) :=
  ⟨{ source := ⟨hainanProvision 10 "3",
        "省人民政府营商环境建设主管部门或者公共信用信息提供单位应当在收到异议申请之日起一个工作日内作出异议标注，并在七个工作日内将核查情况及处理结果告知申请人。情况复杂的，经省人民政府营商环境建设主管部门或者公共信用信息提供单位负责人批准，可以延长核查期限，但异议处理期限累计不得超过十五个工作日。国家另有规定的，从其规定。"⟩
     methods := [.literal]
     conclusion := "异议标注期限恒为1个工作日，核查告知基准期限为7个工作日；仅情况复杂且经负责人批准可延长，但异议处理期限累计不得超过15个工作日。"
     scopeNote := "国家另有规定的，从其规定：模型以 `stateOtherRule = true` 返回 `none`，不擅自以地方期限覆盖国家规定；延长核查期限的批准主体与内部审批流程不在数值模型中细化。"
     supporting :=
       [⟨⟨hainanProvision 10 "4",
          "经核查确认有误的，应当及时予以纠正，并告知申请人；作出不予变更决定的，应当告知申请人并说明理由。"⟩,
         .relatedProvision, "第10条第4款规定核查后的纠正或不予变更说明理由义务，与核查期限届满后的处理结果相衔接。"⟩] },
   computeObjectionDeadline⟩

theorem objectionDeadline_constraints
    (complexCase approvedExtension : Bool) (d : ObjectionDeadline)
    (h : computeObjectionDeadline false complexCase approvedExtension = some d) :
    d.annotationDays = 1 ∧ d.baseDays = 7 ∧ d.totalDays ≤ 15 := by
  simp [computeObjectionDeadline] at h
  split at h
  · cases h
    exact ⟨rfl, rfl, by decide⟩
  · cases h
    exact ⟨rfl, rfl, by decide⟩

theorem objectionDeadline_baseDays_eq_7
    (stateOtherRule complexCase approvedExtension : Bool) (d : ObjectionDeadline)
    (h : computeObjectionDeadline stateOtherRule complexCase approvedExtension = some d) :
    d.baseDays = 7 := by
  by_cases hs : stateOtherRule = true
  · simp [computeObjectionDeadline, hs] at h
  · have hs' : stateOtherRule = false := by cases stateOtherRule <;> simp_all
    simp [computeObjectionDeadline, hs'] at h
    split at h <;> (cases h; rfl)

theorem objectionDeadline_total_le_15
    (stateOtherRule complexCase approvedExtension : Bool) (d : ObjectionDeadline)
    (h : computeObjectionDeadline stateOtherRule complexCase approvedExtension = some d) :
    d.totalDays ≤ 15 := by
  by_cases hs : stateOtherRule = true
  · simp [computeObjectionDeadline, hs] at h
  · have hs' : stateOtherRule = false := by cases stateOtherRule <;> simp_all
    simp [computeObjectionDeadline, hs'] at h
    split at h <;> (cases h; decide)

theorem objectionDeadline_extension_condition :
    computeObjectionDeadline false true false = some ⟨1, 7, 7⟩ ∧
    computeObjectionDeadline false true true = some ⟨1, 7, 15⟩ ∧
    computeObjectionDeadline false false true = some ⟨1, 7, 7⟩ ∧
    computeObjectionDeadline true true true = none := by
  decide

/-! ## 三、第11—14条：激励措施与重点监管措施映射 -/

/-- 第11—14条通关信用分类对应的激励与重点监管措施枚举。 -/
@[legal_model, legal_non_action]
inductive CreditMeasure where
  | seniorNationalConvenience
  | seniorReducePortInspection
  | whitelistReducePortInspectionAppropriately
  | whitelistReduceAuditInspectionAppropriately
  | batchDeclarationFacilitation
  | otherNationalOrFtpIncentive
  | keyAttentionIncreasePortInspection
  | keyAttentionIncreaseAuditInspection
  | otherStatutoryManagementMeasure
  | individualClearanceFacilitation
  | individualNoInspectionWithoutRiskAlert
  | individualKeyAttentionIncreaseInspection
  deriving DecidableEq, Repr

@[legal_model] def seniorCertifiedMeasuresBinding : LegalModel (List CreditMeasure) :=
  ⟨{ source := ⟨hainanProvision 11 "1",
        "对列入高级认证企业的经营主体，采取下列激励措施：（一）海关按照国家有关规定实施便利措施；（二）海事管理机构等部门和单位根据实际情况减少“二线口岸”出岛货物查验频次；（三）可以适用分批出岛、集中申报等通关便利措施；（四）国家和海南自由贸易港规定的其他激励措施。"⟩
     methods := [.literal]
     conclusion := "高级认证企业经营主体可适用国家规定的便利措施、减少“二线口岸”出岛货物查验频次、分批出岛集中申报等便利措施及其他激励措施。"
     scopeNote := "枚举词条仅摘取不包含机关名称的措施短语，其原文均逐字出现在第11条引文中。" },
   [.seniorNationalConvenience, .seniorReducePortInspection,
    .batchDeclarationFacilitation, .otherNationalOrFtpIncentive]⟩

@[legal_model] def seniorCertifiedMeasuresMapping :
    LegalModel.EnumerationMapping seniorCertifiedMeasuresBinding :=
  { entries :=
      [("按照国家有关规定实施便利措施", [.seniorNationalConvenience]),
       ("根据实际情况减少“二线口岸”出岛货物查验频次", [.seniorReducePortInspection]),
       ("可以适用分批出岛、集中申报等通关便利措施", [.batchDeclarationFacilitation]),
       ("国家和海南自由贸易港规定的其他激励措施", [.otherNationalOrFtpIncentive])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def whitelistEntityMeasuresBinding : LegalModel (List CreditMeasure) :=
  ⟨{ source := ⟨hainanProvision 12 "1",
        "对列入白名单的经营主体，采取下列激励措施：（一）海关、海事管理机构等部门和单位根据实际情况适当减少“二线口岸”出岛货物查验频次；（二）海关适当减少对经营主体稽查、核查频次；（三）可以适用分批出岛、集中申报等通关便利措施；（四）国家和海南自由贸易港规定的其他激励措施。"⟩
     methods := [.literal]
     conclusion := "白名单经营主体可适用适当减少“二线口岸”出岛货物查验频次、适当减少稽查核查频次、分批出岛集中申报等便利措施及其他激励措施。"
     scopeNote := "高级认证企业与白名单经营主体均可适用分批出岛、集中申报等通关便利措施；白名单的查验、稽查核查频次表述为“适当减少”。" },
   [.whitelistReducePortInspectionAppropriately, .whitelistReduceAuditInspectionAppropriately,
    .batchDeclarationFacilitation, .otherNationalOrFtpIncentive]⟩

@[legal_model] def whitelistEntityMeasuresMapping :
    LegalModel.EnumerationMapping whitelistEntityMeasuresBinding :=
  { entries :=
      [("根据实际情况适当减少“二线口岸”出岛货物查验频次", [.whitelistReducePortInspectionAppropriately]),
       ("适当减少对经营主体稽查、核查频次", [.whitelistReduceAuditInspectionAppropriately]),
       ("可以适用分批出岛、集中申报等通关便利措施", [.batchDeclarationFacilitation]),
       ("国家和海南自由贸易港规定的其他激励措施", [.otherNationalOrFtpIncentive])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def keyAttentionEntityMeasuresBinding : LegalModel (List CreditMeasure) :=
  ⟨{ source := ⟨hainanProvision 13 "1",
        "对列入重点关注名单的经营主体，采取下列管理措施：（一）海关、海事管理机构等部门和单位按照规定提高“二线口岸”出岛货物查验频次；（二）海关按照规定提高对经营主体稽查、核查频次；（三）法律、法规规定的其他管理措施。"⟩
     methods := [.literal]
     conclusion := "重点关注名单经营主体适用提高“二线口岸”出岛货物查验频次、提高稽查核查频次及其他法定管理措施。"
     scopeNote := "与第11条、第12条激励措施相对，本条为提高查验、稽查核查频次的重点监管措施。" },
   [.keyAttentionIncreasePortInspection, .keyAttentionIncreaseAuditInspection,
    .otherStatutoryManagementMeasure]⟩

@[legal_model] def keyAttentionEntityMeasuresMapping :
    LegalModel.EnumerationMapping keyAttentionEntityMeasuresBinding :=
  { entries :=
      [("按照规定提高“二线口岸”出岛货物查验频次", [.keyAttentionIncreasePortInspection]),
       ("按照规定提高对经营主体稽查、核查频次", [.keyAttentionIncreaseAuditInspection]),
       ("法律、法规规定的其他管理措施", [.otherStatutoryManagementMeasure])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def individualMeasuresBinding : LegalModel (List CreditMeasure) :=
  ⟨{ source := ⟨hainanProvision 14 "1",
        "对列入白名单的个人，海关等部门和单位可以采取通关便利等激励措施，无风险提示情况下一般不实施查验。对列入重点关注名单的个人，海关、海事管理机构等部门和单位按照规定提高查验频次。"⟩
     methods := [.literal]
     conclusion := "白名单个人可适用通关便利等激励措施，无风险提示情况下一般不实施查验；重点关注名单个人按规定提高查验频次。"
     scopeNote := "“无风险提示情况下一般不实施查验”为带风险提示例外的默认规则，模型将其记录为白名单个人的措施项而非绝对禁止查验。" },
   [.individualClearanceFacilitation, .individualNoInspectionWithoutRiskAlert,
    .individualKeyAttentionIncreaseInspection]⟩

@[legal_model] def individualMeasuresMapping :
    LegalModel.EnumerationMapping individualMeasuresBinding :=
  { entries :=
      [("通关便利等激励措施", [.individualClearanceFacilitation]),
       ("无风险提示情况下一般不实施查验", [.individualNoInspectionWithoutRiskAlert]),
       ("按照规定提高查验频次", [.individualKeyAttentionIncreaseInspection])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第11—13条：经营主体通关信用分类对应的措施集合。 -/
@[legal_model] def entityCreditMeasures (c : EntityCreditClass) : List CreditMeasure :=
  match c with
  | .seniorCertified =>
      [.seniorNationalConvenience, .seniorReducePortInspection,
       .batchDeclarationFacilitation, .otherNationalOrFtpIncentive]
  | .whitelist =>
      [.whitelistReducePortInspectionAppropriately, .whitelistReduceAuditInspectionAppropriately,
       .batchDeclarationFacilitation, .otherNationalOrFtpIncentive]
  | .keyAttention =>
      [.keyAttentionIncreasePortInspection, .keyAttentionIncreaseAuditInspection,
       .otherStatutoryManagementMeasure]

@[legal_model] def entityCreditMeasuresModel : LegalModel (EntityCreditClass → List CreditMeasure) :=
  ⟨{ source := seniorCertifiedMeasuresBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "高级认证企业与白名单经营主体均包含分批出岛、集中申报等通关便利措施，但白名单采用“适当减少”查验及稽查核查频次；重点关注名单经营主体适用提高查验及稽查核查频次等措施。"
     scopeNote := "“可以适用”的分批出岛、集中申报措施保留裁量性质，模型仅记录其属于可适用措施集合，不自动视为必然适用。"
     supporting :=
       [⟨⟨hainanProvision 12 "1",
          "对列入白名单的经营主体，采取下列激励措施：（一）海关、海事管理机构等部门和单位根据实际情况适当减少“二线口岸”出岛货物查验频次；（二）海关适当减少对经营主体稽查、核查频次；（三）可以适用分批出岛、集中申报等通关便利措施；（四）国家和海南自由贸易港规定的其他激励措施。"⟩,
         .relatedProvision, "第12条规定白名单经营主体的激励措施。"⟩,
        ⟨⟨hainanProvision 13 "1",
          "对列入重点关注名单的经营主体，采取下列管理措施：（一）海关、海事管理机构等部门和单位按照规定提高“二线口岸”出岛货物查验频次；（二）海关按照规定提高对经营主体稽查、核查频次；（三）法律、法规规定的其他管理措施。"⟩,
         .relatedProvision, "第13条规定重点关注名单经营主体的管理措施。"⟩] },
   entityCreditMeasures⟩

/-- 第14条：个人通关信用分类对应的措施集合。 -/
@[legal_model] def individualCreditMeasures (c : IndividualCreditClass) : List CreditMeasure :=
  match c with
  | .whitelist => [.individualClearanceFacilitation, .individualNoInspectionWithoutRiskAlert]
  | .keyAttention => [.individualKeyAttentionIncreaseInspection]

@[legal_model] def individualCreditMeasuresModel :
    LegalModel (IndividualCreditClass → List CreditMeasure) :=
  ⟨{ source := individualMeasuresBinding.reading.source
     methods := [.literal]
     conclusion := "白名单个人对应通关便利等激励措施及无风险提示一般不查验；重点关注名单个人对应提高查验频次。"
     scopeNote := "白名单个人的查验规则附有“无风险提示情况下”与“一般”两项限定，保留风险提示触发查验的例外空间。" },
   individualCreditMeasures⟩

theorem entity_senior_and_whitelist_share_batch_declaration :
    CreditMeasure.batchDeclarationFacilitation ∈ entityCreditMeasures .seniorCertified ∧
    CreditMeasure.batchDeclarationFacilitation ∈ entityCreditMeasures .whitelist := by
  decide

theorem entity_keyAttention_increases_inspection_not_facilitation :
    CreditMeasure.keyAttentionIncreasePortInspection ∈
        entityCreditMeasures .keyAttention ∧
    CreditMeasure.batchDeclarationFacilitation ∉ entityCreditMeasures .keyAttention := by
  decide

theorem individual_whitelist_default_no_inspection :
    CreditMeasure.individualNoInspectionWithoutRiskAlert ∈
        individualCreditMeasures .whitelist ∧
    CreditMeasure.individualKeyAttentionIncreaseInspection ∉
        individualCreditMeasures .whitelist := by
  decide

theorem individual_keyAttention_increased_inspection :
    individualCreditMeasures .keyAttention = [.individualKeyAttentionIncreaseInspection] := rfl

/-! ## 四、第17—18条：反走私与海事严重失信主体名单认定 -/

/-- 第17条反走私严重失信主体名单认定的四类法定情形。 -/
@[legal_model, legal_non_action]
inductive AntiSmugglingDiscreditGround where
  | smugglingCrimePunishedOrExempt
  | smugglingSeriousOrTwiceWithin24Months
  | otherAntiSmugglingViolationTwiceWithin24Months
  | otherStatutoryGround
  deriving DecidableEq, Repr

@[legal_model] def antiSmugglingDiscreditGroundsBinding : LegalModel (List AntiSmugglingDiscreditGround) :=
  ⟨{ source := ⟨hainanProvision 17 "1",
        "单位和个人违反反走私相关规定，有下列情形之一的，由县级以上反走私综合治理机构依法列入反走私严重失信主体名单：（一）构成走私犯罪，被判处刑罚或者免予刑事处罚的；（二）构成走私行为且情节严重被处以行政处罚，或者构成走私行为二十四个月内被处以两次以上行政处罚的；（三）违反海南自由贸易港反走私相关法规规定，构成除走私以外的其他违法行为且情节严重，二十四个月内被处以两次以上行政处罚的；（四）其他依照法律、法规以及国家有关规定应当列入反走私严重失信主体名单的情形。"⟩
     methods := [.literal]
     conclusion := "第17条列举反走私严重失信主体名单的四类认定情形，其中第（二）项、第（三）项均含二十四个月内被处以两次以上行政处罚的量化条件。"
     scopeNote := "“二十四个月”按月直接计量，不使用天数近似；是否构成犯罪、情节严重与行政处罚次数属外部事实输入。" },
   [.smugglingCrimePunishedOrExempt, .smugglingSeriousOrTwiceWithin24Months,
    .otherAntiSmugglingViolationTwiceWithin24Months, .otherStatutoryGround]⟩

@[legal_model] def antiSmugglingDiscreditGroundsMapping :
    LegalModel.EnumerationMapping antiSmugglingDiscreditGroundsBinding :=
  { entries :=
      [("被判处刑罚或者免予刑事处罚", [.smugglingCrimePunishedOrExempt]),
       ("构成走私行为且情节严重被处以行政处罚",
        [.smugglingSeriousOrTwiceWithin24Months]),
       ("构成除走私以外的其他违法行为且情节严重",
        [.otherAntiSmugglingViolationTwiceWithin24Months]),
       ("应当列入反走私严重失信主体名单的情形",
        [.otherStatutoryGround])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第17条反走私严重失信主体名单认定事实输入。 -/
@[legal_auxiliary "第17条反走私严重失信主体名单认定的外部事实输入，非有限法条枚举"]
structure AntiSmugglingListingFacts where
  smugglingCriminalPunishmentOrExemption : Bool
  smugglingSeriousAdministrativePenalty : Bool
  smugglingTwiceWithin24Months : Bool
  otherAntiSmugglingViolationSeriousTwiceWithin24Months : Bool
  otherStatutoryGroundRecognized : Bool
  deriving DecidableEq, Repr

/-- 第17条反走私严重失信主体名单认定条件判定。 -/
@[legal_model] def antiSmugglingListingCondition
    (ground : AntiSmugglingDiscreditGround) (f : AntiSmugglingListingFacts) : Bool :=
  match ground with
  | .smugglingCrimePunishedOrExempt => f.smugglingCriminalPunishmentOrExemption
  | .smugglingSeriousOrTwiceWithin24Months =>
      f.smugglingSeriousAdministrativePenalty || f.smugglingTwiceWithin24Months
  | .otherAntiSmugglingViolationTwiceWithin24Months =>
      f.otherAntiSmugglingViolationSeriousTwiceWithin24Months
  | .otherStatutoryGround => f.otherStatutoryGroundRecognized

@[legal_model] def antiSmugglingListingConditionModel :
    LegalModel (AntiSmugglingDiscreditGround → AntiSmugglingListingFacts → Bool) :=
  ⟨{ source := antiSmugglingDiscreditGroundsBinding.reading.source
     methods := [.literal]
     conclusion := "第（二）项“情节严重被处以行政处罚”与“二十四个月内被处以两次以上行政处罚”为析取关系；其余各项按对应法定要件判定。"
     scopeNote := "本函数不替代刑事判决、行政处罚决定或主管机关对“情节严重”的认定，仅将要件组合为可计算条件。" },
   antiSmugglingListingCondition⟩

/-- “二十四个月内被处以两次以上行政处罚”的次数条件：以窗口内处罚次数是否达到2次计算。 -/
@[legal_model] def punishedTwiceWithin24Months (penaltyCountWithin24Months : Nat) : Bool :=
  decide (2 ≤ penaltyCountWithin24Months)

@[legal_model] def punishedTwiceWithin24MonthsModel : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 17 "1",
        "单位和个人违反反走私相关规定，有下列情形之一的，由县级以上反走私综合治理机构依法列入反走私严重失信主体名单：（一）构成走私犯罪，被判处刑罚或者免予刑事处罚的；（二）构成走私行为且情节严重被处以行政处罚，或者构成走私行为二十四个月内被处以两次以上行政处罚的；（三）违反海南自由贸易港反走私相关法规规定，构成除走私以外的其他违法行为且情节严重，二十四个月内被处以两次以上行政处罚的；（四）其他依照法律、法规以及国家有关规定应当列入反走私严重失信主体名单的情形。"⟩
     methods := [.literal]
     conclusion := "在二十四个月窗口内行政处罚次数达到2次以上的，满足“两次以上”的次数门槛。"
     scopeNote := "月份窗口由外部事实限定为二十四个月内；本函数仅计算处罚次数是否大于等于2，包含本数2。" },
   punishedTwiceWithin24Months⟩

/-- 二十四个月窗口与两次以上处罚的同步判定。 -/
@[legal_model] def within24MonthsAndTwice (elapsedMonths penaltyCount : Nat) : Bool :=
  decide (elapsedMonths ≤ twentyFourMonths) && decide (2 ≤ penaltyCount)

@[legal_model] def within24MonthsAndTwiceModel : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := punishedTwiceWithin24MonthsModel.reading.source
     methods := [.literal]
     conclusion := "处罚次数发生在二十四个月窗口内（含第二十四个月）且达到两次以上的，满足量化条件。"
     scopeNote := "窗口边缘采用闭区间（elapsedMonths ≤ 24），与“二十四个月内”的包含本数口径一致。" },
   within24MonthsAndTwice⟩

theorem punishedTwiceWithin24Months_iff (n : Nat) :
    punishedTwiceWithin24Months n = true ↔ 2 ≤ n := by
  unfold punishedTwiceWithin24Months
  rw [decide_eq_true_eq]

theorem within24MonthsAndTwice_iff (elapsedMonths penaltyCount : Nat) :
    within24MonthsAndTwice elapsedMonths penaltyCount = true ↔
      elapsedMonths ≤ twentyFourMonths ∧ 2 ≤ penaltyCount := by
  unfold within24MonthsAndTwice
  rw [Bool.and_eq_true]
  simp only [decide_eq_true_eq]

theorem antiSmuggling_listing_second_item_disjunctive
    (f : AntiSmugglingListingFacts) :
    antiSmugglingListingCondition .smugglingSeriousOrTwiceWithin24Months f = true ↔
      f.smugglingSeriousAdministrativePenalty = true ∨
      f.smugglingTwiceWithin24Months = true := by
  simp [antiSmugglingListingCondition]

/-- 第18条海事严重失信主体名单认定的六类法定情形。 -/
@[legal_model, legal_non_action]
inductive MaritimeDiscreditGround where
  | forgedShipCertificates
  | concealedShipMarkings
  | forgedCrewCertificates
  | dangerousGoodsInOrdinaryCargo
  | escapeAfterMaritimeAccident
  | otherStatutoryGround
  deriving DecidableEq, Repr

@[legal_model] def maritimeDiscreditGroundsBinding : LegalModel (List MaritimeDiscreditGround) :=
  ⟨{ source := ⟨hainanProvision 18 "1",
        "单位和个人违反海上交通安全等相关规定，有下列情形之一的，由海事管理机构依法列入海事严重失信主体名单：（一）伪造、变造、买卖、租借、冒用或者以欺骗、贿赂等不正当手段获得船舶检验证书、船舶登记证书、船舶最低安全配员证书，被处以较重行政处罚的；（二）故意隐匿、遮挡、涂改船名、船舶识别号、船籍港、载重线等标识，被处以较重行政处罚的；（三）伪造、变造、买卖、涂改、冒用或者以欺骗、贿赂等不正当手段获得船员证书，被处以较重行政处罚的；（四）托运人在托运的普通货物中夹带危险货物或者将危险货物谎报为普通货物托运，被处以较重行政处罚的；（五）船舶发生海上交通事故后逃逸，被处以较重行政处罚的；（六）其他依照法律、法规以及国家有关规定应当列入海事严重失信主体名单的情形。"⟩
     methods := [.literal]
     conclusion := "第18条第1款列举海事严重失信主体名单的六类情形，前五项均以“被处以较重行政处罚”为要件，第六项为兜底情形。"
     scopeNote := "较重行政处罚的五类范围见第18条第2款；本模型将前五类情形的处罚要件通过措施函数与第2款五类枚举对接。" },
   [.forgedShipCertificates, .concealedShipMarkings, .forgedCrewCertificates,
    .dangerousGoodsInOrdinaryCargo, .escapeAfterMaritimeAccident, .otherStatutoryGround]⟩

@[legal_model] def maritimeDiscreditGroundsMapping :
    LegalModel.EnumerationMapping maritimeDiscreditGroundsBinding :=
  { entries :=
      [("获得船舶检验证书、船舶登记证书、船舶最低安全配员证书",
        [.forgedShipCertificates]),
       ("故意隐匿、遮挡、涂改船名、船舶识别号、船籍港、载重线等标识",
        [.concealedShipMarkings]),
       ("获得船员证书",
        [.forgedCrewCertificates]),
       ("托运人在托运的普通货物中夹带危险货物",
        [.dangerousGoodsInOrdinaryCargo]),
       ("船舶发生海上交通事故后逃逸",
        [.escapeAfterMaritimeAccident]),
       ("应当列入海事严重失信主体名单的情形",
        [.otherStatutoryGround])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第18条第2款“较重行政处罚”的五类列举。 -/
@[legal_model, legal_non_action]
inductive HeavierAdministrativePenalty where
  | severeFineUnderDiscretionStandard
  | confiscateIllegalProperty
  | suspendOrRevokeLicense
  | restrictPractice
  | otherStatutoryHeavierPenalty
  deriving DecidableEq, Repr

@[legal_model] def heavierAdministrativePenaltiesBinding : LegalModel (List HeavierAdministrativePenalty) :=
  ⟨{ source := ⟨hainanProvision 18 "2",
        "前款所称的较重行政处罚包括：（一）依照行政处罚裁量标准，按照从重处罚原则处以罚款；（二）没收非法财物；（三）暂扣、吊销许可证件；（四）限制从业；（五）法律、法规规定的其他较重行政处罚。"⟩
     methods := [.literal]
     conclusion := "第18条第2款将“较重行政处罚”限定为从重罚款、没收非法财物、暂扣或者吊销许可证件、限制从业以及法律、法规规定的其他较重行政处罚五类。"
     scopeNote := "五类为封闭列举加一项法定兜底；是否属于第（五）项由法律、法规规定。" },
   [.severeFineUnderDiscretionStandard, .confiscateIllegalProperty, .suspendOrRevokeLicense,
    .restrictPractice, .otherStatutoryHeavierPenalty]⟩

@[legal_model] def heavierAdministrativePenaltiesMapping :
    LegalModel.EnumerationMapping heavierAdministrativePenaltiesBinding :=
  { entries :=
      [("依照行政处罚裁量标准，按照从重处罚原则处以罚款", [.severeFineUnderDiscretionStandard]),
       ("没收非法财物", [.confiscateIllegalProperty]),
       ("暂扣、吊销许可证件", [.suspendOrRevokeLicense]),
       ("限制从业", [.restrictPractice]),
       ("法律、法规规定的其他较重行政处罚", [.otherStatutoryHeavierPenalty])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第18条第1款前五项情形均要求“被处以较重行政处罚”，第六项兜底情形不限定为较重行政处罚。 -/
@[legal_model] def maritimeGroundRequiresHeavierPenalty
    (ground : MaritimeDiscreditGround) : Bool :=
  match ground with
  | .forgedShipCertificates
  | .concealedShipMarkings
  | .forgedCrewCertificates
  | .dangerousGoodsInOrdinaryCargo
  | .escapeAfterMaritimeAccident => true
  | .otherStatutoryGround => false

@[legal_model] def maritimeGroundRequiresHeavierPenaltyModel :
    LegalModel (MaritimeDiscreditGround → Bool) :=
  ⟨{ source := maritimeDiscreditGroundsBinding.reading.source
     methods := [.literal]
     conclusion := "第18条第1款第（一）至（五）项以被处以较重行政处罚为列入要件，第（六）项为其他法定兜底情形。"
     scopeNote := "“较重行政处罚”的具体范围由第18条第2款五类列举限定。" },
   maritimeGroundRequiresHeavierPenalty⟩

theorem maritime_first_five_require_heavier_penalty :
    maritimeGroundRequiresHeavierPenalty .forgedShipCertificates = true ∧
    maritimeGroundRequiresHeavierPenalty .concealedShipMarkings = true ∧
    maritimeGroundRequiresHeavierPenalty .forgedCrewCertificates = true ∧
    maritimeGroundRequiresHeavierPenalty .dangerousGoodsInOrdinaryCargo = true ∧
    maritimeGroundRequiresHeavierPenalty .escapeAfterMaritimeAccident = true ∧
    maritimeGroundRequiresHeavierPenalty .otherStatutoryGround = false := by
  decide

theorem heavierPenalty_categories_count :
    heavierAdministrativePenaltiesBinding.expected.length = 5 := by
  decide

/-! ## 五、第19—24条：失信惩戒措施、公示期、提前移出与撤销决定 -/

/-- 第19条对列入严重失信主体名单单位的七类失信惩戒措施。 -/
@[legal_model, legal_non_action]
inductive EntityDiscreditSanction where
  | noCreditCommitmentFacilitation
  | keySupervisionTarget
  | creditDeductionOrClassReduction
  | restrictGovernmentInvestmentProject
  | restrictFiscalFundsAndPreferentialPolicy
  | restrictCommendationAndAwards
  | otherStatutoryMeasure
  deriving DecidableEq, Repr

@[legal_model] def entityDiscreditSanctionsBinding : LegalModel (List EntityDiscreditSanction) :=
  ⟨{ source := ⟨hainanProvision 19 "1",
        "对依照本规定被列入严重失信主体名单的单位，在移出严重失信主体名单前，有关部门和单位应当实施以下失信惩戒措施：（一）在行政管理和公共服务中，不适用信用承诺制等便利措施；（二）在日常监管中，列为重点监管对象；（三）在公共资源交易中，予以信用减分、降低信用等次；（四）限制参与政府投资或者政府与社会资本合作的建设项目；（五）限制享受政府优惠政策支持，限制申请财政性资金项目；（六）限制参与表彰奖励，取消参加评先评优资格；（七）法律、法规规定的其他措施。"⟩
     methods := [.literal]
     conclusion := "单位被列入严重失信主体名单后、移出前，应实施七类失信惩戒措施。"
     scopeNote := "惩戒措施适用于被列入严重失信主体名单的单位，适用期间为列入后至移出前。" },
   [.noCreditCommitmentFacilitation, .keySupervisionTarget, .creditDeductionOrClassReduction,
    .restrictGovernmentInvestmentProject, .restrictFiscalFundsAndPreferentialPolicy,
    .restrictCommendationAndAwards, .otherStatutoryMeasure]⟩

@[legal_model] def entityDiscreditSanctionsMapping :
    LegalModel.EnumerationMapping entityDiscreditSanctionsBinding :=
  { entries :=
      [("在行政管理和公共服务中，不适用信用承诺制等便利措施", [.noCreditCommitmentFacilitation]),
       ("在日常监管中，列为重点监管对象", [.keySupervisionTarget]),
       ("在公共资源交易中，予以信用减分、降低信用等次", [.creditDeductionOrClassReduction]),
       ("限制参与政府投资或者政府与社会资本合作的建设项目", [.restrictGovernmentInvestmentProject]),
       ("限制享受政府优惠政策支持，限制申请财政性资金项目", [.restrictFiscalFundsAndPreferentialPolicy]),
       ("限制参与表彰奖励，取消参加评先评优资格", [.restrictCommendationAndAwards]),
       ("法律、法规规定的其他措施", [.otherStatutoryMeasure])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第20条对列入严重失信主体名单个人的五类失信惩戒措施。 -/
@[legal_model, legal_non_action]
inductive IndividualDiscreditSanction where
  | keyInspectionWhenLeavingFtp
  | cancelAwardsAndNotifyEmployer
  | noCreditCommitmentFacilitation
  | restrictPreferentialPolicySupport
  | otherStatutoryMeasure
  deriving DecidableEq, Repr

@[legal_model] def individualDiscreditSanctionsBinding : LegalModel (List IndividualDiscreditSanction) :=
  ⟨{ source := ⟨hainanProvision 20 "1",
        "对依照本规定被列入严重失信主体名单的个人，在移出严重失信主体名单前，有关部门和单位应当实施以下失信惩戒措施：（一）在离开海南自由贸易港时作为重点查验对象；（二）取消参加评优、评奖等资格，并通报所在单位按照规定予以处理；（三）在行政管理和公共服务中，不适用信用承诺制等便利措施；（四）限制享受政府优惠政策支持；（五）法律、法规规定的其他措施。"⟩
     methods := [.literal]
     conclusion := "个人被列入严重失信主体名单后、移出前，应实施五类失信惩戒措施。"
     scopeNote := "个人惩戒措施与单位惩戒措施存在项目差异，例如离开海南自由贸易港时作为重点查验对象为个人专有措施。" },
   [.keyInspectionWhenLeavingFtp, .cancelAwardsAndNotifyEmployer, .noCreditCommitmentFacilitation,
    .restrictPreferentialPolicySupport, .otherStatutoryMeasure]⟩

@[legal_model] def individualDiscreditSanctionsMapping :
    LegalModel.EnumerationMapping individualDiscreditSanctionsBinding :=
  { entries :=
      [("在离开海南自由贸易港时作为重点查验对象", [.keyInspectionWhenLeavingFtp]),
       ("取消参加评优、评奖等资格，并通报所在单位按照规定予以处理", [.cancelAwardsAndNotifyEmployer]),
       ("在行政管理和公共服务中，不适用信用承诺制等便利措施", [.noCreditCommitmentFacilitation]),
       ("限制享受政府优惠政策支持", [.restrictPreferentialPolicySupport]),
       ("法律、法规规定的其他措施", [.otherStatutoryMeasure])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第21条严重失信主体信息公示期限的起算基准。 -/
@[legal_model, legal_non_action]
inductive PublicityStartBasis where
  | listingDecisionDate
  | dishonestConductEndDate
  | newOccurrenceRecognitionDate
  deriving DecidableEq, Repr

@[legal_model] def publicityStartBasisBinding : LegalModel (List PublicityStartBasis) :=
  ⟨{ source := ⟨hainanProvision 21 "2",
        "公示期限自作出列入决定之日起计算；据以作出列入决定的严重失信行为处于持续状态的，公示期限自严重失信行为终止之日起计算。在公示期间再次发生应当被列入严重失信主体名单情形的，公示期限自新发生情形认定之日起重新计算。公示期限届满后不得再行公示。"⟩
     methods := [.literal]
     conclusion := "公示期限原则自作出列入决定之日起计算；严重失信行为持续的，自行为终止之日起计算；公示期间再次发生应列入情形的，自新发生情形认定之日起重新计算。"
     scopeNote := "公示期三年（36个月）按月直接计量，不折算为天数；第1款另定作出列入决定后二十个工作日内公示的初始公示期限。" },
   [.listingDecisionDate, .dishonestConductEndDate, .newOccurrenceRecognitionDate]⟩

@[legal_model] def publicityStartBasisMapping :
    LegalModel.EnumerationMapping publicityStartBasisBinding :=
  { entries :=
      [("自作出列入决定之日起计算", [.listingDecisionDate]),
       ("自严重失信行为终止之日起计算", [.dishonestConductEndDate]),
       ("自新发生情形认定之日起重新计算", [.newOccurrenceRecognitionDate])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第21条第2款公示起算基准选择。 -/
@[legal_model] def publicityStartBasis (behaviorContinuous repeatedDuringPublicity : Bool) :
    PublicityStartBasis :=
  if repeatedDuringPublicity then .newOccurrenceRecognitionDate
  else if behaviorContinuous then .dishonestConductEndDate
  else .listingDecisionDate

@[legal_model] def publicityStartBasisModel : LegalModel (Bool → Bool → PublicityStartBasis) :=
  ⟨{ source := publicityStartBasisBinding.reading.source
     methods := [.literal]
     conclusion := "公示起算按情形依次为：公示期间再次发生应列入情形的从新发生情形认定日重新计算；严重失信行为持续的从行为终止日计算；否则从作出列入决定之日计算。"
     scopeNote := "再次发生与行为持续同时存在时，模型优先适用第21条第2款后半句“再次发生”的重新计算规则（解释选择，待法学复核）。" },
   publicityStartBasis⟩

/-- 第21条公示期限届满判定：公示期三年（36个月）。 -/
@[legal_model] def publicityExpired (elapsedMonths : Nat) : Bool :=
  decide (threeYearMonths ≤ elapsedMonths)

@[legal_model] def publicityExpiredModel : LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 21 "1",
        "有关部门和单位应当自作出列入严重失信主体名单决定之日起二十个工作日内，在信用中国（海南）等网站上公示严重失信主体信息，公示期三年。"⟩
     methods := [.literal]
     conclusion := "严重失信主体信息公示期为三年，以月直接计量为36个月，届满后不得再行公示。"
     scopeNote := "公示期按年/月直接计，不将三年折算为固定天数；初始公示行为另受二十个工作日期间约束。" },
   publicityExpired⟩

theorem publicityStartBasis_priority (behaviorContinuous repeatedDuringPublicity : Bool) :
    (repeatedDuringPublicity = true →
        publicityStartBasis behaviorContinuous repeatedDuringPublicity =
          .newOccurrenceRecognitionDate) ∧
    (repeatedDuringPublicity = false → behaviorContinuous = true →
        publicityStartBasis behaviorContinuous repeatedDuringPublicity =
          .dishonestConductEndDate) ∧
    (repeatedDuringPublicity = false → behaviorContinuous = false →
        publicityStartBasis behaviorContinuous repeatedDuringPublicity = .listingDecisionDate) := by
  cases behaviorContinuous <;> cases repeatedDuringPublicity <;> simp [publicityStartBasis]

theorem publicityExpired_iff (elapsedMonths : Nat) :
    publicityExpired elapsedMonths = true ↔ threeYearMonths ≤ elapsedMonths := by
  unfold publicityExpired
  rw [decide_eq_true_eq]

theorem publicity_three_year_boundary :
    publicityExpired 35 = false ∧ publicityExpired 36 = true := by
  decide

/-- 第22条公示期限届满后的处置效果。 -/
@[legal_auxiliary "第22条公示期限届满后的处置效果：是否移出并停止公示、是否解除失信惩戒措施"]
structure ExpiryEffects where
  removeAndStopPublicity : Bool
  releaseSanctionMeasures : Bool
  deriving DecidableEq, Repr

/-- 第22条：公示期限届满的移出、停止公示与惩戒措施解除；惩戒措施期限尚未届满的按实际期限执行。 -/
@[legal_model] def expiryEffects (publicityExpired : Bool)
    (sanctionMeasurePeriodUnexpired : Bool) : ExpiryEffects :=
  if publicityExpired then
    { removeAndStopPublicity := true
      releaseSanctionMeasures := !sanctionMeasurePeriodUnexpired }
  else
    { removeAndStopPublicity := false
      releaseSanctionMeasures := false }

@[legal_model] def expiryEffectsModel : LegalModel (Bool → Bool → ExpiryEffects) :=
  ⟨{ source := ⟨hainanProvision 22 "1",
        "单位和个人被列入严重失信主体名单的公示期限届满，由作出列入决定的有关部门和单位移出，停止公示相关信息，并按照程序解除相关失信惩戒措施。依照法律、法规规定，实施相应失信惩戒措施期限尚未届满的，按照实际期限执行。"⟩
     methods := [.literal]
     conclusion := "公示期限届满即移出并停止公示；失信惩戒措施在公示届满时解除，但法律、法规规定的惩戒措施期限尚未届满的，按实际期限继续执行。"
     scopeNote := "本函数将“移出并停止公示”与“解除惩戒措施”分离建模，以体现惩戒措施实际期限尚未届满时的继续执行。" },
   expiryEffects⟩

theorem expiryEffects_actualPeriod_rule (unexpired : Bool) :
    expiryEffects true unexpired =
        { removeAndStopPublicity := true, releaseSanctionMeasures := !unexpired } ∧
    expiryEffects false unexpired =
        { removeAndStopPublicity := false, releaseSanctionMeasures := false } := by
  cases unexpired <;> decide

/-- 第23条提前移出申请条件的外部事实输入。 -/
@[legal_auxiliary "第23条提前移出申请条件的外部事实输入，非有限法条枚举"]
structure EarlyRemovalFacts where
  monthsListed : Nat
  obligationsFulfilled : Bool
  noFurtherPenaltyOrCriminalLiability : Bool
  /-- 依照法律、法规规定，实施相应失信惩戒措施期限尚未届满。 -/
  sanctionMeasurePeriodUnexpired : Bool
  deriving DecidableEq, Repr

/-- 第23条：列入严重失信主体名单满一年（12个月）、责任义务履行完毕、未再受处罚或追究刑事责任，且惩戒措施期限已届满的，可申请提前移出；惩戒措施期限尚未届满的不得申请提前移出。 -/
@[legal_model] def eligibleForEarlyRemoval (f : EarlyRemovalFacts) : Bool :=
  decide (oneYearMonths ≤ f.monthsListed) && f.obligationsFulfilled &&
    f.noFurtherPenaltyOrCriminalLiability && !f.sanctionMeasurePeriodUnexpired

@[legal_model] def eligibleForEarlyRemovalModel : LegalModel (EarlyRemovalFacts → Bool) :=
  ⟨{ source := ⟨hainanProvision 23 "1",
        "单位和个人被列入严重失信主体名单满一年，且同时符合下列条件的，可以向作出列入决定的有关部门和单位申请提前移出：（一）相关责任义务已经履行完毕；（二）未再因违反反走私或者海上交通安全等相关规定受到行政处罚或者被追究刑事责任。"⟩
     methods := [.literal]
     conclusion := "提前移出申请须同时满足列入满一年（12个月）、相关责任义务履行完毕、未再因违反反走私或海上交通安全规定受行政处罚或被追究刑事责任，且惩戒措施期限尚未届满时不得申请。"
     scopeNote := "期限以月直接计量，“满一年”=12个月，不折算为天数；申请材料提交与政务信息共享免重复提供属程序要求，未纳入本布尔条件。"
     supporting :=
       [⟨⟨hainanProvision 23 "2",
          "依照法律、法规规定，实施相应失信惩戒措施期限尚未届满的，不得申请提前移出。"⟩,
         .relatedProvision, "第23条第2款明确惩戒措施期限尚未届满时禁止申请提前移出。"⟩] },
   eligibleForEarlyRemoval⟩

theorem earlyRemoval_eligible_iff (f : EarlyRemovalFacts) :
    eligibleForEarlyRemoval f = true ↔
      oneYearMonths ≤ f.monthsListed ∧
        f.obligationsFulfilled = true ∧
        f.noFurtherPenaltyOrCriminalLiability = true ∧
        f.sanctionMeasurePeriodUnexpired = false := by
  cases hExp : f.sanctionMeasurePeriodUnexpired <;>
    simp [eligibleForEarlyRemoval, hExp, and_assoc]

theorem earlyRemoval_prohibited_while_sanction_period_unexpired
    (monthsListed : Nat) (obligationsFulfilled noFurtherPenalty : Bool) :
    eligibleForEarlyRemoval
      ⟨monthsListed, obligationsFulfilled, noFurtherPenalty, true⟩ = false := by
  simp [eligibleForEarlyRemoval]

theorem earlyRemoval_one_year_boundary :
    eligibleForEarlyRemoval ⟨11, true, true, false⟩ = false ∧
    eligibleForEarlyRemoval ⟨12, true, true, false⟩ = true := by
  decide

/-- 第24条严重失信主体名单列入决定的法定撤销情形。 -/
@[legal_model, legal_non_action]
inductive ListingRevocationGround where
  | penaltyDecisionChangedNoLongerQualifies
  | penaltyDecisionStayed
  | penaltyDecisionRevoked
  | penaltyDecisionConfirmedIllegalOrInvalid
  | criminalJudgmentRevoked
  deriving DecidableEq, Repr

@[legal_model] def listingRevocationGroundsBinding : LegalModel (List ListingRevocationGround) :=
  ⟨{ source := ⟨hainanProvision 24 "1",
        "列入严重失信主体名单所依据的行政处罚决定被变更导致不再具有列入情形、停止执行、被撤销、被确认违法或者无效，或者所依据的刑事判决被撤销的，作出列入决定的有关部门和单位应当自收到相关生效法律文书之日起三个工作日内撤销对单位和个人的列入决定，停止公示相关信息，按照程序解除相关失信惩戒措施，并将相关情况以书面形式（含电子文书）告知单位和个人。"⟩
     methods := [.literal]
     conclusion := "列入严重失信主体名单所依据的行政处罚决定被变更导致不再具有列入情形、停止执行、被撤销、被确认违法或者无效，或者所依据的刑事判决被撤销的，应在收到生效法律文书之日起三个工作日内撤销列入决定。"
     scopeNote := "五类撤销情形均触发同一三个工作日撤销决定期限，并同时停止公示、解除失信惩戒措施及书面告知。" },
   [.penaltyDecisionChangedNoLongerQualifies, .penaltyDecisionStayed,
    .penaltyDecisionRevoked, .penaltyDecisionConfirmedIllegalOrInvalid,
    .criminalJudgmentRevoked]⟩

@[legal_model] def listingRevocationGroundsMapping :
    LegalModel.EnumerationMapping listingRevocationGroundsBinding :=
  { entries :=
      [("行政处罚决定被变更导致不再具有列入情形", [.penaltyDecisionChangedNoLongerQualifies]),
       ("停止执行", [.penaltyDecisionStayed]),
       ("被撤销", [.penaltyDecisionRevoked]),
       ("被确认违法或者无效", [.penaltyDecisionConfirmedIllegalOrInvalid]),
       ("所依据的刑事判决被撤销", [.criminalJudgmentRevoked])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第24条：自收到相关生效法律文书之日起三个工作日内撤销列入决定。 -/
@[legal_model] def listingRevocationDeadline (ground : ListingRevocationGround)
    (receivedEffectiveLegalDocument : Bool) : Option Nat :=
  match ground with
  | _ => if receivedEffectiveLegalDocument then some 3 else none

@[legal_model] def listingRevocationDeadlineModel :
    LegalModel (ListingRevocationGround → Bool → Option Nat) :=
  ⟨{ source := listingRevocationGroundsBinding.reading.source
     methods := [.literal]
     conclusion := "存在第24条任一撤销情形且已收到相关生效法律文书的，撤销列入决定的期限为三个工作日；未收到生效法律文书的，不启动该三个工作日撤销期限。"
     scopeNote := "期间按工作日计；被告知方式含纸质与电子文书，不改变期限计算。" },
   listingRevocationDeadline⟩

theorem listingRevocation_threeWorkingDays (g : ListingRevocationGround) :
    listingRevocationDeadline g true = some 3 ∧
    listingRevocationDeadline g false = none := by
  cases g <;> decide

/-! ## 六、法条级点对点上位法桥接定理 -/

/-- 第2条“二线口岸”通关信用管理对象对应的《海南自由贸易港法》第14条对象类型。 -/
@[legal_model, legal_non_action]
inductive CreditScopeObject where
  | goods
  | articles
  | transportMeans
  deriving DecidableEq, Repr

@[legal_model] def creditScopeObjectsBinding : LegalModel (List CreditScopeObject) :=
  ⟨{ source := ⟨hainanProvision 2 "1",
        "对经“二线口岸”从海南自由贸易港进入中华人民共和国关境内其他地区的货物、物品、交通运输工具相关的经营主体和个人的信用管理，适用本规定。"⟩
     methods := [.literal]
     conclusion := "第2条将通关信用管理的适用对象限定为经“二线口岸”从海南自由贸易港进入关境内其他地区的货物、物品、交通运输工具相关的经营主体和个人。"
     scopeNote := "方向限定为“从海南自由贸易港进入中华人民共和国关境内其他地区”，即自贸港→内地；对象范围为货物、物品、交通运输工具。" },
   [.goods, .articles, .transportMeans]⟩

@[legal_model] def creditScopeObjectsMapping :
    LegalModel.EnumerationMapping creditScopeObjectsBinding :=
  { entries :=
      [("货物", [.goods]),
       ("物品", [.articles]),
       ("交通运输工具", [.transportMeans])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第2条信用管理对象的经营主体/个人两类主体。 -/
@[legal_model, legal_non_action]
inductive CreditSubject where
  | businessEntity
  | individual
  deriving DecidableEq, Repr

@[legal_model] def creditSubjectsBinding : LegalModel (List CreditSubject) :=
  ⟨{ source := ⟨hainanProvision 2 "1",
        "对经“二线口岸”从海南自由贸易港进入中华人民共和国关境内其他地区的货物、物品、交通运输工具相关的经营主体和个人的信用管理，适用本规定。"⟩
     methods := [.literal]
     conclusion := "第2条通关信用管理的相对主体包括相关经营主体和个人。"
     scopeNote := "经营主体与个人的分类规则分别见第5—8条与第9条。" },
   [.businessEntity, .individual]⟩

@[legal_model] def creditSubjectsMapping :
    LegalModel.EnumerationMapping creditSubjectsBinding :=
  { entries :=
      [("经营主体", [.businessEntity]),
       ("个人", [.individual])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第2条对象类型到《海南自由贸易港法》第14条 `SecondLineObject` 的对应。 -/
@[legal_auxiliary "第2条货物/物品/交通运输工具与《海南自由贸易港法》第14条SecondLineObject的跨法类型对应"]
def creditScopeToSecondLineObject : CreditScopeObject → SecondLineObject
  | .goods => .goods
  | .articles => .articles
  | .transportMeans => .transportMeans

/-- 第2条适用范围方向：自贸港进入关境内其他地区（`portToMainland`）。 -/
@[legal_model] def art2CreditScopeDirection : LegalModel SecondLineDirection :=
  ⟨{ source := creditScopeObjectsBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "第2条仅适用于经“二线口岸”从海南自由贸易港进入中华人民共和国关境内其他地区的方向，即自贸港→内地，不覆盖内地→自贸港方向。"
     scopeNote := "本方向限定与《海南自由贸易港法》第14条“二线”监管中自贸港→内地适用进口管理规定、内地→自贸港适用国内流通规定的非对称结构点对点衔接。" },
   .portToMainland⟩

theorem art2_credit_scope_single_direction :
    art2CreditScopeDirection.expected = .portToMainland ∧
    art2CreditScopeDirection.expected ≠ .mainlandToPort := by
  decide

/-- 点对点桥接定理 1（本规定第2条 ↔ 《海南自由贸易港法》第14条）：
第2条的信用管理适用方向为自贸港→内地（`portToMainland`），对货物、物品、交通运输工具均与内地→自贸港（`mainlandToPort`）的监管口径严格不对称；
自贸港→内地不落入内地→自贸港的国内流通口径，体现“二线”单向监管与信用管理适用范围的对应关系。 -/
theorem art2_scope_bridge_asymmetry (o : CreditScopeObject) :
    art2CreditScopeDirection.expected = .portToMainland ∧
    secondLineRegime (creditScopeToSecondLineObject o) .portToMainland ≠
      secondLineRegime (creditScopeToSecondLineObject o) .mainlandToPort ∧
    secondLineRegime (creditScopeToSecondLineObject o) .portToMainland ≠
      .domesticCirculation := by
  cases o <;>
    simp [art2CreditScopeDirection, creditScopeToSecondLineObject, secondLineRegime]

/-- 第1条制定依据与海南自由贸易港法规属性的法源模型，与《立法法》第84条第3款特殊授权要件对接。 -/
@[legal_model] def hainanFtpCreditRegValid :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨hainanProvision 1 "1",
        "为了促进海南自由贸易港“二线口岸”通关便利，规范“二线口岸”通关信用管理，完善守信激励和失信惩戒机制，根据《中华人民共和国海南自由贸易港法》等有关法律、行政法规，结合海南自由贸易港实际，制定本规定。"⟩
     methods := [.literal, .systematic]
     conclusion := "本规定由海南省人民代表大会常务委员会根据《中华人民共和国海南自由贸易港法》等有关法律、行政法规制定，属于海南自由贸易港法规，其效力以法律规定授权为前提且限于海南自由贸易港范围内实施。"
     scopeNote := "《立法法》第84条第3款对海南自由贸易港法规要求“根据法律规定”并“在海南自由贸易港范围内实施”，区别于经济特区法规的全国人大授权决定与浦东新区法规的全国人大常委会授权决定。"
     supporting :=
       [⟨⟨hainanProvision 27 "1", "本规定自2025年12月18日起施行。"⟩,
         .relatedProvision, "第27条明确施行日期为2025年12月18日，与公告第82号一致。"⟩]
     externalFacts := ["海南省人民代表大会常务委员会的立法主体资格及《中华人民共和国海南自由贸易港法》第14条等法律依据。"] },
   fun statutoryAuthorization appliedOnlyInDesignatedZone =>
     art84SpecialAuthorizedRegValid.expected
       { kind := .hainanFreeTradePort
         hasNpcAuthorizationDecision := .negated
         hasNpcscAuthorizationDecision := .negated
         hasStatutoryAuthorization := statutoryAuthorization
         appliedOnlyInDesignatedZone := appliedOnlyInDesignatedZone }⟩

/-- 点对点桥接定理 2（本规定第1条、第27条 ↔ 《立法法》第84条第3款）：
本规定作为海南自由贸易港法规，在具备法律规定授权且仅在海南自由贸易港范围内实施时，满足《立法法》第84条第3款特殊授权有效性要件；
缺少法律规定授权或超出海南自由贸易港范围实施时无效（否定或未决状态不成立为有效）。 -/
theorem art1_art84_hainanFtp_statutory_authorization_iff
    (statutoryAuthorization appliedOnlyInDesignatedZone : FactStatus) :
    hainanFtpCreditRegValid.expected statutoryAuthorization appliedOnlyInDesignatedZone = .established ↔
      statutoryAuthorization = .established ∧ appliedOnlyInDesignatedZone = .established := by
  simp [hainanFtpCreditRegValid, art84SpecialAuthorizedRegValid, FactStatus.and_eq_established_iff]

end CnLaw.Semantics.Administrative.HainanFtp.SecondLineCustomsCredit