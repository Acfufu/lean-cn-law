import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Fault
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation
/-!
# 《海南自由贸易港公平竞争条例》平等准入、审查前置闸门、行为分类与上位法桥接
- **正式法名**：《海南自由贸易港公平竞争条例》（海南自由贸易港法规，待全国目录补充登记键 `hainan_ftp_fair_competition_2022`）
- **法源版本**：2021年9月29日海南省第六届人民代表大会常务委员会第三十次会议通过，海南省人民代表大会常务委员会公告第91号于2021年9月30日公布，自2022年1月1日起施行（第35条）
- **阅读导航**：
  1. 第13条、第15条：放宽市场准入特别清单（特别措施）、外商投资准入负面清单、跨境服务贸易负面清单三类负面清单外依法平等进入、公平竞争，及准入许可、经营运营、要素获取、标准制定、优惠政策五方面平等待遇；
  2. 第13条第2款：无法律、法规或者国务院决定和命令依据，不得制定减损市场主体合法权益或者增加其义务的政策措施，不得滥用行政权力制定含有排除、限制竞争内容的政策措施；
  3. 第17条、第25条：公平竞争审查前置闸门（草案未经审查不得提交政府审议，提交前还应当向同级部门征求公平竞争审查意见），及向备案审查机关提出审查要求或者审查建议的接口；
  4. 第21–23条：八项不正当竞争、四项垄断、六项滥用行政权力排除限制竞争的封闭分类；
  5. 第34条：本条例未设定处罚而其他法律、法规已设定处罚的转致，以及其他法律、法规规定严于本条例时的优先适用；
  6. 点对点上位法桥接：《立法法》第84条第3款海南自由贸易港法规特殊授权，以及《立法法》第91、93条与备案审查契约对无上位法依据减损权利条款的拦截。
## 建模口径
- 是否处于负面清单内、草案是否完成公平竞争审查及征求审查意见、其他法律是否设定处罚及是否更严，均属外部核定事实（`Option Bool`），未查明时 fail-closed 返回 `none` 或拦截提交。
- 本模型仅刻画条文结构、封闭分类与程序闸门，不替代竞争执法机构对具体行为竞争效果的实质认定或备案审查机关裁断。
-/
namespace CnLaw.Semantics.Administrative.HainanFtp.FairCompetition
open CnLaw CnLaw.LawSource CnLaw.Interpretation
/-! ## 一、法源定位辅助 -/
@[legal_auxiliary "海南自由贸易港法规《海南自由贸易港公平竞争条例》（2022-01-01施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_fair_competition_2022" "海南自由贸易港公平竞争条例",
   "2022-01-01", .ordinary article, paragraph⟩
/-! ## 二、第15条三类负面清单与第13条第1款平等待遇维度 -/
@[legal_model, legal_non_action] inductive NegativeListKind where
  | marketAccessSpecialList | foreignInvestmentNegativeList | crossBorderServicesNegativeList
  deriving DecidableEq, Repr
@[legal_model] def negativeListKinds : List NegativeListKind :=
  [.marketAccessSpecialList, .foreignInvestmentNegativeList, .crossBorderServicesNegativeList]
@[legal_model] def negativeListKindsBinding : LegalModel (List NegativeListKind) :=
  ⟨{ source := ⟨hainanProvision 15 "1",
       "海南自由贸易港实行放宽市场准入特别清单（特别措施）、外商投资准入负面清单等管理制度。负面清单以外的领域，各类市场主体均可以依法平等进入、公平竞争。"⟩
     methods := [.literal]
     supporting :=
       [⟨⟨hainanProvision 15 "2",
         "海南自由贸易港实行跨境服务贸易负面清单管理制度。负面清单以外的领域，境内外服务提供者依法平等参与市场竞争。"⟩,
         .relatedProvision, "第15条第2款单列跨境服务贸易负面清单管理制度。"⟩]
     conclusion := "第15条并列三类负面清单：放宽市场准入特别清单（特别措施）、外商投资准入负面清单与跨境服务贸易负面清单；清单以外领域各类市场主体及境内外服务提供者依法平等进入、公平竞争。"
     scopeNote := "三类清单的具体目录及动态调整依据授予立法权限的特别措施与管理目录另行核定。" },
   negativeListKinds⟩
@[legal_model] def negativeListKindsMapping :
    LegalModel.EnumerationMapping negativeListKindsBinding :=
  { entries :=
      [("放宽市场准入特别清单", [.marketAccessSpecialList]),
       ("外商投资准入负面清单", [.foreignInvestmentNegativeList]),
       ("跨境服务贸易负面清单", [.crossBorderServicesNegativeList])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_auxiliary "第15条负面清单内外准入地位输出分类，非有限法条枚举"] inductive AccessPosition where
  | equalAccess | subjectToNegativeListRegime
  deriving DecidableEq, Repr
@[legal_model] def art15AccessPosition? (_kind : NegativeListKind) (insideList : Option Bool) :
    Option AccessPosition :=
  match insideList with
  | none => none
  | some true => some .subjectToNegativeListRegime
  | some false => some .equalAccess
@[legal_model] def art15AccessPositionModel :
    LegalModel (NegativeListKind → Option Bool → Option AccessPosition) :=
  ⟨{ source := negativeListKindsBinding.reading.source
     methods := [.literal, .systematic]
     supporting := negativeListKindsBinding.reading.supporting
     conclusion := "负面清单以外的领域（insideList = false）一律归入平等准入；列入负面清单的领域适用相应特别管理制度；清单归属未核定时返回 none。"
     scopeNote := "仅确定清单内外资格效果，不判断具体准入许可条件是否已经满足。"
     externalFacts := ["市场主体拟进入的领域是否属于相应负面清单。"] },
   art15AccessPosition?⟩
theorem art15_negative_list_equal_access_and_regime :
    art15AccessPosition? .marketAccessSpecialList (some false) = some .equalAccess ∧
    art15AccessPosition? .foreignInvestmentNegativeList (some false) = some .equalAccess ∧
    art15AccessPosition? .crossBorderServicesNegativeList (some false) = some .equalAccess ∧
    art15AccessPosition? .crossBorderServicesNegativeList (some true) = some .subjectToNegativeListRegime ∧
    art15AccessPosition? .marketAccessSpecialList none = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩
@[legal_model, legal_non_action] inductive EqualTreatmentAspect where
  | accessLicense | businessOperation | factorAcquisition | standardSetting | preferentialPolicy
  deriving DecidableEq, Repr
@[legal_model] def equalTreatmentAspects : List EqualTreatmentAspect :=
  [.accessLicense, .businessOperation, .factorAcquisition, .standardSetting, .preferentialPolicy]
@[legal_model] def equalTreatmentAspectsBinding : LegalModel (List EqualTreatmentAspect) :=
  ⟨{ source := ⟨hainanProvision 13 "1",
       "政府及有关部门应当依法平等对待各类市场主体，保障各类市场主体在准入许可、经营运营、要素获取、标准制定、优惠政策等方面享受平等待遇。"⟩
     methods := [.literal]
     conclusion := "第13条第1款在准入许可、经营运营、要素获取、标准制定、优惠政策五个方面确立各类市场主体平等待遇。"
     scopeNote := "“等”表明该列举为示例性列举，本条映射仅收列明文五项，不封闭其他待遇领域。" },
   equalTreatmentAspects⟩
@[legal_model] def equalTreatmentAspectsMapping :
    LegalModel.EnumerationMapping equalTreatmentAspectsBinding :=
  { entries :=
      [("准入许可", [.accessLicense]), ("经营运营", [.businessOperation]),
       ("要素获取", [.factorAcquisition]), ("标准制定", [.standardSetting]),
       ("优惠政策", [.preferentialPolicy])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
/-! ## 三、第13条第2款权利减损禁止与备案审查契约桥接谓词 -/
/-- 第13条第2款“没有法律、法规或者国务院决定和命令依据的，不得制定减损市场主体合法权益或者增加其义务的政策措施”，
接入 `LocalUltraViresContract.checkRightsAndHukouClause` 的无上位法依据权利减损拦截项。 -/
@[legal_model] def art13RestrictionFlagged
    (inst : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.ReviewedInstrument)
    (c : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.RightsAndHukouClause) : Prop :=
  CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UltraViresDefect.unbackedRightsRestriction ∈
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkRightsAndHukouClause inst c
@[legal_model] def art13RestrictionFlaggedModel :
    LegalModel (CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.ReviewedInstrument →
      CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.RightsAndHukouClause → Prop) :=
  ⟨{ source := ⟨hainanProvision 13 "2",
       "没有法律、法规或者国务院决定和命令依据的，政府及有关部门不得制定减损市场主体合法权益或者增加其义务的政策措施；政府及有关部门不得滥用行政权力，制定含有排除、限制竞争内容的政策措施。"⟩
     methods := [.literal, .systematic]
     conclusion := "存在减损权利或增加义务且欠缺法律、法规或者国务院决定和命令依据的，落入《立法法》第91、93条对应的无依据权利限制拦截项。"
     scopeNote := "契约检查对规章与规范性文件生效；地方性法规载体另由地方立法权限审查处理。" },
   art13RestrictionFlagged⟩
/-! ## 四、第17条公平竞争审查前置闸门与第25条备案审查救济接口 -/
@[legal_auxiliary "第17条公平竞争审查前置闸门裁决结果分类，非有限法条枚举"] inductive ReviewGateDecision where
  | outsideScope | submissionBarred | opinionPending | maySubmit
  deriving DecidableEq, Repr
/-- 第17条第2款提交政府审议前的必要条件：完成公平竞争审查且向同级部门征求公平竞争审查意见；
属于规制范围但审查未完成或结论未知的，一律拦截提交（fail-closed）。 -/
@[legal_model] def art17SubmissionGate (withinScope : Bool)
    (reviewCompleted opinionSought : Option Bool) : ReviewGateDecision :=
  if !withinScope then .outsideScope
  else
    match reviewCompleted with
    | some true =>
        match opinionSought with
        | some true => .maySubmit
        | _ => .opinionPending
    | _ => .submissionBarred
@[legal_model] def art17SubmissionGateModel :
    LegalModel (Bool → Option Bool → Option Bool → ReviewGateDecision) :=
  ⟨{ source := ⟨hainanProvision 17 "2",
       "涉及市场主体经济活动的地方性法规、政府规章和以政府名义印发的行政规范性文件草案，未经公平竞争审查的，不得提交政府审议；在提交政府审议前还应当向同级市场监督管理部门征求公平竞争审查意见。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 17 "1",
         "行政机关以及法律、法规授权的具有管理公共事务职能的组织，在起草市场准入和退出、产业发展、招商引资、招标投标、政府采购、经营行为规范、资质标准等涉及市场主体经济活动的地方性法规、政府规章、行政规范性文件、其他政策性文件以及“一事一议”形式的具体政策措施时，应当体现和贯彻公平竞争原则，按照国家和本省的有关规定进行公平竞争审查，并形成书面审查结论。"⟩,
         .relatedProvision, "第17条第1款界定应开展公平竞争审查的起草范围并形成书面审查结论。"⟩]
     conclusion := "非涉及市场主体经济活动的草案不适用该前置闸门；范围内草案未经公平竞争审查（含未核定）不得提交政府审议；已完成审查但尚未征求同级审查意见的，仍不得进入完整提交状态。"
     scopeNote := "审查完成与征求同级意见均为程序要件，实体竞争评估由第17条第1款书面审查结论及第18条实施后评估承担。"
     externalFacts := ["草案是否涉及市场主体经济活动；公平竞争审查是否完成及书面结论状态；是否已向同级部门征求意见。"] },
   art17SubmissionGate⟩
theorem art17_unreviewed_draft_barred (opinion : Option Bool) :
    art17SubmissionGate true (some false) opinion = .submissionBarred ∧
    art17SubmissionGate true none opinion = .submissionBarred := ⟨rfl, rfl⟩
theorem art17_reviewed_draft_needs_opinion :
    art17SubmissionGate true (some true) none = .opinionPending ∧
    art17SubmissionGate true (some true) (some false) = .opinionPending := ⟨rfl, rfl⟩
theorem art17_review_complete_may_submit :
    art17SubmissionGate true (some true) (some true) = .maySubmit ∧
    art17SubmissionGate false none none = .outsideScope := ⟨rfl, rfl⟩
@[legal_auxiliary "第25条地方性法规与政策文件审查异议及举报通道分类，非独立法定枚举清单"] inductive ReviewChallengeChannel where
  | reflectToMaker | requestFilingReview | suggestFilingReview
  | reportToSuperior | reportToMarketRegulator
  deriving DecidableEq, Repr
@[legal_auxiliary "第25条第2款针对地方性法规开放的审查通道列表"] def art25ChannelsForLocalRegulation : List ReviewChallengeChannel :=
  [.requestFilingReview, .suggestFilingReview]
@[legal_model] def art25LocalRegulationChannelAllowed (c : ReviewChallengeChannel) : Bool :=
  art25ChannelsForLocalRegulation.contains c
@[legal_model] def art25LocalRegulationChannelAllowedModel : LegalModel (ReviewChallengeChannel → Bool) :=
  ⟨{ source := ⟨hainanProvision 25 "2",
       "单位和个人认为地方性法规违反公平竞争原则的，可以依法向备案审查机关提出审查要求或者审查建议。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 25 "1",
         "单位和个人认为政府规章、行政规范性文件、其他政策性文件以及“一事一议”形式的具体政策措施未进行公平竞争审查或者违反审查标准出台的，可以向制定机关反映，也可以向备案审查机关提出审查要求或者审查建议，或者向制定机关的上级机关、市场监督管理部门举报，有关部门应当及时处理。"⟩,
         .relatedProvision, "第25条第1款对政府规章、行政规范性文件及具体政策措施提供向制定机关反映、向备案审查机关提出审查要求或者审查建议及举报通道。"⟩]
     conclusion := "针对地方性法规，第25条第2款仅开放向备案审查机关提出审查要求或者审查建议两类通道；第1款向制定机关反映及举报通道仅适用于非立法性政策文件。"
     scopeNote := "审查要求或者审查建议的受理、移送与纠正程序依备案审查规范执行。" },
   art25LocalRegulationChannelAllowed⟩
theorem art25_local_regulation_channels_exclusive :
    art25LocalRegulationChannelAllowed .requestFilingReview = true ∧
    art25LocalRegulationChannelAllowed .suggestFilingReview = true ∧
    art25LocalRegulationChannelAllowed .reportToMarketRegulator = false ∧
    art17SubmissionGate true (some false) (some true) = .submissionBarred := by
  exact ⟨rfl, rfl, rfl, rfl⟩
/-! ## 五、第21–23条影响公平竞争行为的封闭分类 -/
@[legal_model, legal_non_action] inductive UnfairCompetitionType where
  | confusion | bribery | falseCommercialPromotion | tradeSecretInfringement
  | illegalPrizeSale | commercialDisparagement | networkInterference | otherUnfairCompetition
  deriving DecidableEq, Repr
@[legal_model] def unfairCompetitionTypes : List UnfairCompetitionType :=
  [.confusion, .bribery, .falseCommercialPromotion, .tradeSecretInfringement,
   .illegalPrizeSale, .commercialDisparagement, .networkInterference, .otherUnfairCompetition]
@[legal_model] def unfairCompetitionTypesBinding : LegalModel (List UnfairCompetitionType) :=
  ⟨{ source := ⟨hainanProvision 21 "1",
       "禁止经营者实施下列法律法规规定的扰乱市场竞争秩序，损害其他经营者或者消费者合法权益的不正当竞争行为：（一）实施混淆行为，引人误认为是他人商品、服务或者与他人存在特定联系；（二）采用财物或者其他手段贿赂以谋取交易机会或者竞争优势；（三）直接或者帮助其他经营者对商品、服务作虚假或者引人误解的商业宣传，欺骗、误导消费者；（四）侵犯商业秘密；（五）从事违法有奖销售；（六）编造、传播虚假信息或者误导性信息，损害竞争对手的商业信誉、商品声誉；（七）利用技术手段，通过影响用户选择或者其他方式，妨碍、破坏其他经营者合法提供的网络产品或者服务正常运行；（八）其他扰乱市场竞争秩序，损害其他经营者或者消费者合法权益的不正当竞争行为。"⟩
     methods := [.literal]
     conclusion := "第21条封闭列举八项不正当竞争行为，第八项为其他不正当竞争兜底条款。"
     scopeNote := "各项行为的行为要件与合法抗辩依《反不正当竞争法》及配套规范认定。" },
   unfairCompetitionTypes⟩
@[legal_model] def unfairCompetitionTypesMapping :
    LegalModel.EnumerationMapping unfairCompetitionTypesBinding :=
  { entries :=
      [("实施混淆行为", [.confusion]), ("其他手段贿赂", [.bribery]),
       ("引人误解的商业宣传", [.falseCommercialPromotion]), ("侵犯商业秘密", [.tradeSecretInfringement]),
       ("违法有奖销售", [.illegalPrizeSale]), ("竞争对手的商业信誉", [.commercialDisparagement]),
       ("网络产品或者服务", [.networkInterference]), ("其他扰乱市场竞争秩序", [.otherUnfairCompetition])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model, legal_non_action] inductive MonopolyConductType where
  | monopolyAgreement | abuseOfDominance | concentrationWithCompetitionEffect | otherProhibitedMonopoly
  deriving DecidableEq, Repr
@[legal_model] def monopolyConductTypes : List MonopolyConductType :=
  [.monopolyAgreement, .abuseOfDominance, .concentrationWithCompetitionEffect, .otherProhibitedMonopoly]
@[legal_model] def monopolyConductTypesBinding : LegalModel (List MonopolyConductType) :=
  ⟨{ source := ⟨hainanProvision 22 "1",
       "禁止经营者从事下列法律规定的垄断行为：（一）具有竞争关系的经营者达成垄断协议或者经营者与交易相对人达成垄断协议，行业协会组织本行业的经营者达成垄断协议；（二）具有市场支配地位的经营者从事滥用市场支配地位的行为；（三）实施违反法律规定的具有或者可能具有排除、限制竞争效果的经营者集中；（四）法律规定禁止经营者从事的其他垄断行为。"⟩
     methods := [.literal]
     conclusion := "第22条列举垄断协议、滥用市场支配地位、违法经营者集中及其他法定垄断行为四类。"
     scopeNote := "是否构成垄断协议、支配地位滥用或违法集中的要件依《反垄断法》认定。" },
   monopolyConductTypes⟩
@[legal_model] def monopolyConductTypesMapping :
    LegalModel.EnumerationMapping monopolyConductTypesBinding :=
  { entries :=
      [("达成垄断协议", [.monopolyAgreement]), ("滥用市场支配地位", [.abuseOfDominance]),
       ("经营者集中", [.concentrationWithCompetitionEffect]), ("其他垄断行为", [.otherProhibitedMonopoly])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model, legal_non_action] inductive AdministrativeExclusionType where
  | designatedSupplyOrPurchase | interregionalFlowObstruction | exclusionFromEconomicActivities
  | compelledMonopoly | exclusionaryPolicyDocument | otherAbuseOfAdministrativePower
  deriving DecidableEq, Repr
@[legal_model] def administrativeExclusionTypes : List AdministrativeExclusionType :=
  [.designatedSupplyOrPurchase, .interregionalFlowObstruction, .exclusionFromEconomicActivities,
   .compelledMonopoly, .exclusionaryPolicyDocument, .otherAbuseOfAdministrativePower]
@[legal_model] def administrativeExclusionTypesBinding : LegalModel (List AdministrativeExclusionType) :=
  ⟨{ source := ⟨hainanProvision 23 "1",
       "行政机关和法律、法规授权的具有管理公共事务职能的组织不得滥用行政权力实施下列排除、限制竞争行为：（一）限定或者变相限定单位或者个人经营、购买、使用其指定的经营者提供的商品或者服务；（二）妨碍商品或者服务在地区之间的自由流通；（三）排斥或者限制经营者参加招标投标、土地使用权出让、工程建设、房地产开发、金融信贷、物资采购等经济活动；排斥或者限制外地经营者在本地投资或者设立分支机构；（四）强制或者变相强制经营者从事法律规定的垄断行为；（五）制定、发布含有排除、限制竞争内容的涉及市场主体经济活动的政府规章、行政规范性文件、其他政策性文件以及“一事一议”形式的具体政策措施；（六）其他滥用行政权力排除、限制竞争行为。"⟩
     methods := [.literal]
     conclusion := "第23条列举六项滥用行政权力排除、限制竞争行为，涵盖指定交易、地区封锁、排斥经营者、强制垄断、排除限制竞争政策文件及其他滥用行政权力行为。"
     scopeNote := "行为主体限于行政机关及法律、法规授权的具有管理公共事务职能的组织。" },
   administrativeExclusionTypes⟩
@[legal_model] def administrativeExclusionTypesMapping :
    LegalModel.EnumerationMapping administrativeExclusionTypesBinding :=
  { entries :=
      [("限定或者变相限定", [.designatedSupplyOrPurchase]), ("妨碍商品或者服务", [.interregionalFlowObstruction]),
       ("排斥或者限制经营者", [.exclusionFromEconomicActivities]), ("强制或者变相强制", [.compelledMonopoly]),
       ("涉及市场主体经济活动", [.exclusionaryPolicyDocument]), ("其他滥用行政权力", [.otherAbuseOfAdministrativePower])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
theorem arts21_23_closed_classification_counts :
    unfairCompetitionTypes.length = 8 ∧ monopolyConductTypes.length = 4 ∧
    administrativeExclusionTypes.length = 6 := by
  decide
/-! ## 六、第34条未设处罚转致与更严其他法优先 -/
@[legal_auxiliary "第34条法律责任兜底转致轨道输出分类，非有限法条枚举"] inductive PenaltyReferralRoute where
  | thisRegulation | otherLawOrRegulation
  deriving DecidableEq, Repr
/-- 第34条适用顺序：本条例未设定处罚而其他法律、法规已设定处罚的，转致其他法律、法规；
其他法律、法规规定严于本条例的，优先适用其他法律、法规；其他法是否设罚或是否更严未核定时返回 none。 -/
@[legal_model] def art34PenaltyRoute? (thisSetsPenalty : Bool)
    (otherSetsPenalty : Option Bool) (otherStricter : Option Bool) :
    Option PenaltyReferralRoute :=
  match otherSetsPenalty, otherStricter with
  | none, _ => none
  | some false, _ => if thisSetsPenalty then some .thisRegulation else none
  | some true, none => if thisSetsPenalty then none else some .otherLawOrRegulation
  | some true, some true => some .otherLawOrRegulation
  | some true, some false => if thisSetsPenalty then some .thisRegulation else some .otherLawOrRegulation
@[legal_model] def art34PenaltyRouteModel :
    LegalModel (Bool → Option Bool → Option Bool → Option PenaltyReferralRoute) :=
  ⟨{ source := ⟨hainanProvision 34 "1",
       "违反本条例规定的行为，本条例未设定处罚但其他法律、法规已设定处罚规定的，依照有关法律、法规的规定处罚；有关法律、法规的规定严于本条例的，依照有关法律、法规的规定执行。"⟩
     methods := [.literal, .systematic]
     conclusion := "本条例未设处罚而其他法律、法规设罚的，一律转致其他法律、法规；其他法律、法规更严的，优先适用其他法律、法规；其他法是否设罚或是否更严未查明的，不擅自决定适用本条例（fail-closed）。"
     scopeNote := "“严于本条例”包括处罚种类、幅度或责任梯度更重等情形，由适用机关比对具体条款认定。"
     externalFacts := ["其他法律、法规对该行为是否已设定处罚规定；其规定是否严于本条例。"] },
   art34PenaltyRoute?⟩
theorem art34_no_local_penalty_referred (stricter : Option Bool) :
    art34PenaltyRoute? false (some true) (some false) = some .otherLawOrRegulation ∧
    art34PenaltyRoute? false (some true) none = some .otherLawOrRegulation ∧
    art34PenaltyRoute? false (some false) stricter = none := by
  exact ⟨rfl, rfl, rfl⟩
theorem art34_stricter_other_law_prevails (localSets : Bool) :
    art34PenaltyRoute? localSets (some true) (some true) = some .otherLawOrRegulation := rfl
theorem art34_unknown_other_penalty_fail_closed (localSets : Bool) (strict : Option Bool) :
    art34PenaltyRoute? localSets none strict = none := rfl
/-! ## 七、点对点上位法桥接定理（《立法法》第84条第3款、第91、93条） -/
/-- 点对点桥接定理 1（本条例第13条第2款 ↔ 《立法法》第91、93条与备案审查契约）：
对无法律、法规或者国务院决定和命令依据而减损市场主体权利或增加义务的政策措施，
`LocalUltraViresContract.checkRightsAndHukouClause` 在省级与设区的市政府规章载体上均检出
`unbackedRightsRestriction`，与第13条第2款禁止性规范对应。 -/
theorem art13_unbacked_restriction_legislation_law_91_93_bridge
    (c : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.RightsAndHukouClause)
    (hRed : c.reducesRightsOrAddsObligations = true)
    (hNoBasis : c.hasUpperStatutoryBasis = false) :
    art13RestrictionFlagged .provincialGovRule c ∧
    art13RestrictionFlagged .cityGovRule c := by
  simp [art13RestrictionFlagged,
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkRightsAndHukouClause,
    hRed, hNoBasis]
/-- 点对点桥接定理 2（本条例第13条第2款、第15条 ↔ 《立法法》第84条第3款海南自由贸易港法规特殊授权）：
本条例作为海南自由贸易港法规，仅在有法律规定依据且在海南自由贸易港范围内实施时满足第84条第3款授权要件
（欠缺法律规定依据时即使形成于授权决定亦不成立）；同时第13条第2款的权利减损拦截与第15条负面清单外平等准入
在同一授权空间内互相印证。 -/
theorem art13_art15_hainan_ftp_legislation_law_bridge
    (c : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.RightsAndHukouClause)
    (hRed : c.reducesRightsOrAddsObligations = true)
    (hNoBasis : c.hasUpperStatutoryBasis = false) :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .negated⟩ = .negated ∧
    art13RestrictionFlagged .provincialGovRule c ∧
    art15AccessPosition? .foreignInvestmentNegativeList (some false) = some .equalAccess ∧
    art15AccessPosition? .crossBorderServicesNegativeList (some false) = some .equalAccess := by
  refine ⟨rfl, rfl, ?_, rfl, rfl⟩
  simp [art13RestrictionFlagged,
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkRightsAndHukouClause,
    hRed, hNoBasis]

/-! ## 八、全称防变异充要刻画（第15、17、25、34条核心入口） -/

theorem art15_access_position_exact (k : NegativeListKind) (inside : Option Bool) :
    art15AccessPosition? k inside =
      match inside with
      | none => none
      | some true => some .subjectToNegativeListRegime
      | some false => some .equalAccess := by
  cases inside with
  | none => rfl
  | some b => cases b <;> rfl

theorem art17_submission_gate_exact
    (within : Bool) (reviewed opinion : Option Bool) :
    art17SubmissionGate within reviewed opinion =
      if !within then .outsideScope
      else if reviewed = some true then
        if opinion = some true then .maySubmit else .opinionPending
      else .submissionBarred := by
  unfold art17SubmissionGate
  cases within with
  | false => rfl
  | true =>
    cases reviewed with
    | none => rfl
    | some r =>
      cases r with
      | false => rfl
      | true =>
        cases opinion with
        | none => rfl
        | some o => cases o <;> rfl

theorem art25_local_reg_channel_iff (c : ReviewChallengeChannel) :
    art25LocalRegulationChannelAllowed c = true ↔
      c = .requestFilingReview ∨ c = .suggestFilingReview := by
  cases c <;> decide

theorem art34_penalty_route_exact
    (thisSets : Bool) (otherSets otherStricter : Option Bool) :
    art34PenaltyRoute? thisSets otherSets otherStricter =
      match otherSets, otherStricter with
      | none, _ => none
      | some false, _ => if thisSets then some .thisRegulation else none
      | some true, none => if thisSets then none else some .otherLawOrRegulation
      | some true, some true => some .otherLawOrRegulation
      | some true, some false => if thisSets then some .thisRegulation else some .otherLawOrRegulation := by
  cases otherSets with
  | none => rfl
  | some o =>
    cases o with
    | false => rfl
    | true =>
      cases otherStricter with
      | none => rfl
      | some s => cases s <;> rfl

end CnLaw.Semantics.Administrative.HainanFtp.FairCompetition