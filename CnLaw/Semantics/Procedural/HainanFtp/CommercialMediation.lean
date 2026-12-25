import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation
import CnLaw.Semantics.Procedural.Arbitration.ForeignReview
/-!
# 《海南自由贸易港商事调解规定》商事调解、协议效力与诉讼费减免
2024年11月29日海南省第七届人民代表大会常务委员会第十四次会议通过并公布（公告第57号），
自2025年3月1日起施行，待登记键 `hainan_ftp_comm_mediation_2025`。覆盖第2、8、10、18、
21、22、24、27条，并点对点桥接《立法法》第84条第3款与《仲裁法》仲裁协议审查边界。
-/

namespace CnLaw.Semantics.Procedural.HainanFtp.CommercialMediation
open CnLaw CnLaw.LawSource CnLaw.Interpretation
@[legal_auxiliary "地方性法规《海南自由贸易港商事调解规定》（2025-03-01施行）标准待登记法源定位"]
private def mediationProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨LawIdentity.pending "hainan_ftp_comm_mediation_2025" "海南自由贸易港商事调解规定",
   "2025-03-01", .ordinary article, paragraph⟩

/-! ## 第2条：适用范围与六类法定排除 -/
@[legal_model, legal_non_action] inductive CommercialExclusion where
  | familyInheritanceGuardianship | laborPersonnel | administrative
  | consumerProtection | ruralCollectiveInternal | otherStatutory
  deriving DecidableEq, Repr
@[legal_model] def commercialExclusions : List CommercialExclusion :=
  [.familyInheritanceGuardianship, .laborPersonnel, .administrative,
   .consumerProtection, .ruralCollectiveInternal, .otherStatutory]
@[legal_model] def commercialExclusionsBinding : LegalModel (List CommercialExclusion) :=
  ⟨{ source := ⟨mediationProvision 2 "3",
       "下列纠纷不适用商事调解：（一）婚姻家庭、继承、监护等纠纷；（二）劳动人事争议；（三）依法应当由行政机关处理的行政争议；（四）消费者权益保护纠纷；（五）农村集体经济组织内部的农村土地承包经营、农村集体经济组织成员身份等农村集体经济组织内部纠纷；（六）法律法规规定的其他不适宜采取商事调解方式解决的纠纷。"⟩
     methods := [.literal]
     conclusion := "第2条第3款以六项封闭列举界定不适用商事调解的纠纷范围。"
     scopeNote := "第六项为法定兜底，具体适用须结合其他法律法规核定。" },
   commercialExclusions⟩
@[legal_model] def commercialExclusionsMapping : LegalModel.EnumerationMapping commercialExclusionsBinding :=
  { entries := [("婚姻家庭", [.familyInheritanceGuardianship]), ("劳动人事争议", [.laborPersonnel]),
      ("行政争议", [.administrative]), ("消费者权益保护", [.consumerProtection]),
      ("农村集体经济组织", [.ruralCollectiveInternal]), ("其他不适宜采取", [.otherStatutory])] }
@[legal_auxiliary "第2条商事调解适用范围判断所需外部事实结构"]
structure DisputeFacts where
  equalSubjects : Bool
  listedCommercialField : Bool
  voluntary : Bool
  organizationAndMediatorLed : Bool
  courtOrArbitrationAnnex : Bool
  exclusion : Option CommercialExclusion
@[legal_model] def eligibleForCommercialMediation : LegalModel (DisputeFacts → Bool) :=
  ⟨{ source := ⟨mediationProvision 2 "1",
       "本规定所称商事调解，是指平等主体的自然人、法人、非法人组织就贸易、投资、金融、保险、证券、知识产权、技术转让、房地产、工程承包、运输、海事海商以及其他商事领域纠纷，自愿在商事调解组织和商事调解员主持下友好协商解决商事纠纷的活动。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨⟨mediationProvision 2 "2", "本规定所称商事调解不包括人民法院或者仲裁机构在诉讼或者仲裁程序中自行主持开展的调解活动。"⟩, .relatedProvision, "第2款排除诉讼或仲裁程序内自行主持的调解。"⟩,
       ⟨⟨mediationProvision 2 "3", "下列纠纷不适用商事调解：（一）婚姻家庭、继承、监护等纠纷；（二）劳动人事争议；（三）依法应当由行政机关处理的行政争议；（四）消费者权益保护纠纷；（五）农村集体经济组织内部的农村土地承包经营、农村集体经济组织成员身份等农村集体经济组织内部纠纷；（六）法律法规规定的其他不适宜采取商事调解方式解决的纠纷。"⟩, .relatedProvision, "第3款规定六类法定排除。"⟩]
     conclusion := "适用商事调解须主体平等、属商事领域、自愿、由组织和调解员主持，且无六类排除；诉讼或仲裁程序内自行调解不属于商事调解。"
     scopeNote := "具体争议的实体性质及兜底排除由外部规范核定。" },
   fun f => f.equalSubjects && f.listedCommercialField && f.voluntary &&
     f.organizationAndMediatorLed && !f.courtOrArbitrationAnnex && f.exclusion.isNone⟩
theorem art2_exclusion_blocks (f : DisputeFacts) (e : CommercialExclusion) :
    eligibleForCommercialMediation.expected { f with exclusion := some e } = false := by
  simp [eligibleForCommercialMediation]
theorem art2_court_annex_excluded (f : DisputeFacts) :
    eligibleForCommercialMediation.expected { f with courtOrArbitrationAnnex := true } = false := by
  simp [eligibleForCommercialMediation]

/-! ## 第8条、第10条：设立门槛、审核期限与调解员任职禁止 -/
@[legal_model, legal_non_action] inductive OrganizationSetupCondition where
  | nameContainsCommercialMediation | domicileInHainanFtp | articlesAndOrg
  | venueFacilitiesAndProperty | staffThresholds
  deriving DecidableEq, Repr
@[legal_model] def organizationSetupConditions : List OrganizationSetupCondition :=
  [.nameContainsCommercialMediation, .domicileInHainanFtp, .articlesAndOrg,
   .venueFacilitiesAndProperty, .staffThresholds]
@[legal_model] def organizationSetupConditionsBinding : LegalModel (List OrganizationSetupCondition) :=
  ⟨{ source := ⟨mediationProvision 8 "1",
       "设立商事调解组织应当具备下列条件：（一）名称中应当有“商事调解”字样；（二）在海南自由贸易港有自己的住所；（三）有自己的章程和组织机构；（四）有调解所需的场地、设施和必要的财产；（五）有五名以上商事调解员和两名以上辅助人员。"⟩
     methods := [.literal]
     conclusion := "第8条第1款设五项门槛，人员条件为五名以上商事调解员和两名以上辅助人员。"
     scopeNote := "五项条件须同时具备。" },
   organizationSetupConditions⟩
@[legal_model] def organizationSetupConditionsMapping : LegalModel.EnumerationMapping organizationSetupConditionsBinding :=
  { entries := [("名称中应当有", [.nameContainsCommercialMediation]), ("在海南自由贸易港有", [.domicileInHainanFtp]),
      ("章程和组织机构", [.articlesAndOrg]), ("调解所需的场地", [.venueFacilitiesAndProperty]),
      ("五名以上商事调解员", [.staffThresholds])] }
@[legal_auxiliary "第8条设立条件审查所需外部事实结构"]
structure OrganizationSetupFacts where
  nameHasCommercialMediation : Bool
  domicileInHainanFtp : Bool
  articlesAndOrg : Bool
  venueFacilitiesAndProperty : Bool
  mediatorCount : Nat
  assistantCount : Nat
@[legal_model] def organizationSetupQualifies : LegalModel (OrganizationSetupFacts → Bool) :=
  ⟨{ source := organizationSetupConditionsBinding.reading.source
     methods := [.literal]
     conclusion := "五项设立条件同时满足，且调解员不少于五人、辅助人员不少于二人时，符合第8条第1款。"
     scopeNote := "仅核实体条件，不判断第2款受理与审核程序。" },
   fun s => s.nameHasCommercialMediation && s.domicileInHainanFtp && s.articlesAndOrg &&
     s.venueFacilitiesAndProperty && decide (5 ≤ s.mediatorCount) &&
     decide (2 ≤ s.assistantCount)⟩
@[legal_auxiliary "第8条第2款法定审核期限：二十个工作日"]
def organizationReviewWorkingDays : Nat := 20
@[legal_model] def organizationReviewDeadline? : LegalModel (Bool → Option Nat) :=
  ⟨{ source := ⟨mediationProvision 8 "2",
       "设立商事调解组织，应当向省人民政府司法行政部门提出申请，省人民政府司法行政部门应当自受理之日起二十个工作日内对申请予以审核，作出是否准予设立的决定。准予设立的，予以登记并向申请人颁发许可证；不准予设立的，向申请人书面说明理由。"⟩
     methods := [.literal]
     conclusion := "自受理之日起二十个工作日内作出是否准予设立的决定；未受理时不产生该期限。"
     scopeNote := "以工作日计，不折算自然日；具体起止及节假日顺延依通用期间规则另核。" },
   fun accepted => if accepted then some organizationReviewWorkingDays else none⟩
@[legal_model, legal_non_action] inductive MediatorDisqualification where
  | incapacity | intentionalCrimePunished | practiceBarredOrDelisted
  deriving DecidableEq, Repr
@[legal_model] def mediatorDisqualifications : List MediatorDisqualification :=
  [.incapacity, .intentionalCrimePunished, .practiceBarredOrDelisted]
@[legal_model] def mediatorDisqualificationsBinding : LegalModel (List MediatorDisqualification) :=
  ⟨{ source := ⟨mediationProvision 10 "2",
       "有下列情形之一的，不得担任商事调解员：（一）无民事行为能力或者限制民事行为能力的；（二）因故意犯罪受过刑事处罚的；（三）因违反商事调解行业管理被禁止执业或者被仲裁机构除名的；（四）法律法规规定的其他不适宜担任商事调解员的情形。"⟩
     methods := [.literal]
     conclusion := "前三项分别涵盖民事行为能力欠缺、故意犯罪刑事处罚及被禁止执业或仲裁机构除名三类任职禁止。"
     scopeNote := "第4项法定兜底情形保留由外部规范核定。" },
   mediatorDisqualifications⟩
@[legal_model] def mediatorDisqualificationsMapping : LegalModel.EnumerationMapping mediatorDisqualificationsBinding :=
  { entries := [("限制民事行为能力", [.incapacity]), ("故意犯罪受过", [.intentionalCrimePunished]),
      ("被禁止执业", [.practiceBarredOrDelisted])] }
@[legal_model] def mediatorEligible : LegalModel (Option MediatorDisqualification → Bool) :=
  ⟨{ source := mediatorDisqualificationsBinding.reading.source
     methods := [.literal]
     conclusion := "存在法定任职禁止情形时不得担任商事调解员；无禁止情形时具备任职资格。"
     scopeNote := "仅核第2款消极资格，不判断第1款品行、专业能力及实务经验。" },
   fun d => d.isNone⟩
theorem art8_thresholds_and_review_deadline :
    organizationSetupQualifies.expected ⟨true, true, true, true, 5, 2⟩ = true ∧
    organizationSetupQualifies.expected ⟨true, true, true, true, 4, 2⟩ = false ∧
    organizationSetupQualifies.expected ⟨true, true, true, true, 5, 1⟩ = false ∧
    organizationReviewDeadline?.expected true = some 20 ∧
    organizationReviewDeadline?.expected false = none := by decide
theorem art10_disqualified_mediator_ineligible (d : MediatorDisqualification) :
    mediatorEligible.expected (some d) = false ∧ mediatorEligible.expected none = true := by
  cases d <;> decide

/-! ## 第18条：无争议事实记载与调解员后续程序任职禁止 -/
@[legal_model] def undisputedFactExemption : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨mediationProvision 18 "2",
       "当事人未达成商事调解协议的，商事调解员在征得各方当事人同意后，可以用书面形式记载商事调解过程中各方没有争议的事实，并由当事人签字确认。在后续与商事调解所涉纠纷有关的其他纠纷解决程序中，除涉及国家利益、社会公共利益和他人合法权益外，当事人无需对商事调解过程中确认的无争议事实进行证明。"⟩
     methods := [.literal]
     conclusion := "书面记载须经各方同意并签字确认；后续程序中，除涉及国家利益、社会公共利益和他人合法权益外免于证明。"
     scopeNote := "未达成调解协议是记载前提；涉及公益或他人权益时仍须依证据规则证明。" },
   fun allConsent signed publicInterestOrOthers =>
     allConsent && signed && !publicInterestOrOthers⟩
@[legal_model] def mediatorLaterProceedingAllowed : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨mediationProvision 18 "3",
       "商事调解员不得在后续与商事调解所涉纠纷有关的仲裁、诉讼程序中担任仲裁员、人民陪审员、代理人、证人、鉴定人、翻译人员等，但法律、行政法规另有规定或者当事人均书面同意的除外。"⟩
     methods := [.literal]
     conclusion := "调解员后续程序任职以禁止为原则，仅法律、行政法规另有规定或当事人均书面同意时例外允许。"
     scopeNote := "单方同意或一般约定不构成例外。" },
   fun statutoryException jointWrittenConsent => statutoryException || jointWrittenConsent⟩
theorem art18_undisputed_fact_conditions :
    undisputedFactExemption.expected true true false = true ∧
    undisputedFactExemption.expected true false false = false ∧
    undisputedFactExemption.expected true true true = false := by decide
theorem art18_mediator_later_role_default_bar :
    mediatorLaterProceedingAllowed.expected false false = false ∧
    mediatorLaterProceedingAllowed.expected true false = true ∧
    mediatorLaterProceedingAllowed.expected false true = true := by decide

/-! ## 第21条：调解协议执行衔接与仲裁审查边界 -/
@[legal_model, legal_non_action] inductive EnforcementChannel where
  | judicialConfirmationOrMediationDoc | arbitralAwardOrMediationDoc
  | enforceableNotarization | paymentOrder
  deriving DecidableEq, Repr
@[legal_model] def enforcementChannels : List EnforcementChannel :=
  [.judicialConfirmationOrMediationDoc, .arbitralAwardOrMediationDoc,
   .enforceableNotarization, .paymentOrder]
@[legal_model] def enforcementChannelsBinding : LegalModel (List EnforcementChannel) :=
  ⟨{ source := ⟨mediationProvision 21 "1",
       "当事人达成的商事调解协议，可以依法向有管辖权的人民法院申请司法确认或者制作调解书。当事人在商事调解协议中约定仲裁条款并选定仲裁机构的，可以向该仲裁机构申请依据商事调解协议的内容制作裁决书或者调解书。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨⟨mediationProvision 21 "2", "具有给付内容、债权债务关系明确的商事调解协议，可以依法向公证机构申请办理具有强制执行效力的债权文书公证。"⟩, .relatedProvision, "第2款规定强制执行公证通道。"⟩,
       ⟨⟨mediationProvision 21 "3", "对以金钱或者有价证券给付为内容的商事调解协议，符合支付令申请条件的，可以依法向有管辖权的人民法院申请支付令。"⟩, .relatedProvision, "第3款规定支付令通道。"⟩]
     conclusion := "第21条形成司法确认或调解书、仲裁裁决或调解书、强制执行公证、支付令四类执行衔接路径。"
     scopeNote := "各通道分别要求仲裁条款与选定机构、给付内容与明确债权债务、金钱或有价证券给付及支付令条件。" },
   enforcementChannels⟩
@[legal_model] def enforcementChannelsMapping : LegalModel.EnumerationMapping enforcementChannelsBinding :=
  { entries := [("申请司法确认", [.judicialConfirmationOrMediationDoc]), ("申请依据商事调解协议", [.arbitralAwardOrMediationDoc]),
      ("具有强制执行效力", [.enforceableNotarization]), ("申请支付令", [.paymentOrder])] }
@[legal_auxiliary "第21条调解协议执行衔接条件的外部事实结构"]
structure EnforcementFacts where
  agreementReached : Bool
  arbitrationClauseAndInstitution : Bool
  paymentContentAndClearDebt : Bool
  moneyOrSecuritiesPayment : Bool
  paymentOrderConditionsMet : Bool
@[legal_model] def enforcementAvailability : LegalModel (EnforcementFacts → EnforcementChannel → Bool) :=
  ⟨{ source := enforcementChannelsBinding.reading.source
     methods := [.literal, .systematic]
     supporting := enforcementChannelsBinding.reading.supporting
     conclusion := "各通道均以达成调解协议为前提，并各自叠加仲裁条款与机构、给付内容与明确债务、金钱或有价证券给付及支付令条件。"
     scopeNote := "仅判断第21条入口条件，不判断具体管辖与受理标准。" },
   fun f c => match c with
     | .judicialConfirmationOrMediationDoc => f.agreementReached
     | .arbitralAwardOrMediationDoc => f.agreementReached && f.arbitrationClauseAndInstitution
     | .enforceableNotarization => f.agreementReached && f.paymentContentAndClearDebt
     | .paymentOrder => f.agreementReached && f.moneyOrSecuritiesPayment && f.paymentOrderConditionsMet⟩
theorem art21_four_enforcement_channels :
    enforcementAvailability.expected ⟨true, true, true, true, true⟩ .judicialConfirmationOrMediationDoc = true ∧
    enforcementAvailability.expected ⟨true, true, true, true, true⟩ .arbitralAwardOrMediationDoc = true ∧
    enforcementAvailability.expected ⟨true, false, true, true, true⟩ .arbitralAwardOrMediationDoc = false ∧
    enforcementAvailability.expected ⟨true, true, true, true, true⟩ .enforceableNotarization = true ∧
    enforcementAvailability.expected ⟨true, true, true, true, true⟩ .paymentOrder = true ∧
    enforcementAvailability.expected ⟨true, false, false, false, false⟩ .paymentOrder = false := by decide
/-- 第21条“约定仲裁条款并选定仲裁机构”仅提供仲裁机构制作裁决书或调解书的入口；
协议是否符合《仲裁法》第27条书面形式要件仍须依 `ForeignReview.written` 独立核查。 -/
theorem art21_arbitration_assessment_boundary (f : EnforcementFacts) (clauseWritten : Bool) :
    enforcementAvailability.expected f .arbitralAwardOrMediationDoc =
      (f.agreementReached && f.arbitrationClauseAndInstitution) ∧
    CnLaw.Semantics.Arbitration.ForeignReview.written.expected
      (if clauseWritten then .established else .negated) .negated .negated =
      (if clauseWritten then .established else .negated) := by
  constructor
  · rfl
  · cases clauseWritten <;> decide

/-! ## 第22条：案件受理费减免梯度与比例守恒 -/
@[legal_model, legal_non_action] inductive FeeTrack where
  | preFilingAssignedDoc | postFilingPreHearingWithdrawal | postFilingPreHearingDoc
  deriving DecidableEq, Repr
@[legal_model] def feeTracks : List FeeTrack :=
  [.preFilingAssignedDoc, .postFilingPreHearingWithdrawal, .postFilingPreHearingDoc]
@[legal_model] def feeTracksBinding : LegalModel (List FeeTrack) :=
  ⟨{ source := ⟨mediationProvision 22 "1",
       "人民法院立案前委派商事调解组织进行调解的商事纠纷，经调解达成商事调解协议，当事人申请制发调解书的，免交案件受理费。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨⟨mediationProvision 22 "2", "人民法院立案后首次开庭前，商事纠纷经商事调解组织和商事调解员主持调解达成商事调解协议，当事人申请撤诉的，免交案件受理费；当事人申请制发调解书的，案件受理费按百分之二十五交纳。"⟩, .relatedProvision, "第2款区分立案后首次开庭前撤诉全免与制发调解书按25%交纳。"⟩]
     conclusion := "第22条区分立案前委派制发调解书（0%）、立案后首次开庭前撤诉（0%）与立案后首次开庭前制发调解书（25%）。"
     scopeNote := "仅适用于法院委派或立案后首次开庭前达成协议并申请撤诉或制发调解书的情形。" },
   feeTracks⟩
@[legal_model] def feeTracksMapping : LegalModel.EnumerationMapping feeTracksBinding :=
  { entries := [("立案前委派", [.preFilingAssignedDoc]), ("当事人申请撤诉", [.postFilingPreHearingWithdrawal]),
      ("申请制发调解书", [.postFilingPreHearingDoc])] }
@[legal_model] def caseAcceptanceFeePercent : LegalModel (FeeTrack → Nat) :=
  ⟨{ source := feeTracksBinding.reading.source
     methods := [.literal, .systematic]
     supporting := feeTracksBinding.reading.supporting
     conclusion := "立案前委派制发调解书与立案后首次开庭前撤诉均为0%，立案后首次开庭前制发调解书为25%。"
     scopeNote := "以百分比刻画交纳比例；具体金额折算及尾数处理另依诉讼费用交纳规范。" },
   fun t => match t with
     | .preFilingAssignedDoc => 0
     | .postFilingPreHearingWithdrawal => 0
     | .postFilingPreHearingDoc => 25⟩
@[legal_auxiliary "第22条案件受理费按百分比折算为整数分的算术辅助函数"]
def feeDueFen (baseFeeFen ratePercent : Nat) : Nat :=
  baseFeeFen * ratePercent / 100
theorem art22_fee_rate_conservation_and_relief :
    caseAcceptanceFeePercent.expected .preFilingAssignedDoc = 0 ∧
    caseAcceptanceFeePercent.expected .postFilingPreHearingWithdrawal = 0 ∧
    caseAcceptanceFeePercent.expected .postFilingPreHearingDoc = 25 ∧
    feeDueFen 10_000 0 = 0 ∧
    feeDueFen 10_000 25 = 2_500 ∧
    feeDueFen 10_000 25 + feeDueFen 10_000 75 = 10_000 := by decide
theorem art22_doc_track_stricter_than_withdrawal :
    feeDueFen 10_000 (caseAcceptanceFeePercent.expected .postFilingPreHearingDoc) >
    feeDueFen 10_000 (caseAcceptanceFeePercent.expected .postFilingPreHearingWithdrawal) := by decide

/-! ## 第24条、第27条：国际商事纠纷连结因素与涉港澳台参照适用 -/
@[legal_model, legal_non_action] inductive InternationalNexus where
  | foreignPartyOrNationality | habitualResidenceAbroad
  | subjectMatterAbroad | legalFactAbroad
  deriving DecidableEq, Repr
@[legal_model] def internationalNexuses : List InternationalNexus :=
  [.foreignPartyOrNationality, .habitualResidenceAbroad, .subjectMatterAbroad, .legalFactAbroad]
@[legal_model] def internationalNexusesBinding : LegalModel (List InternationalNexus) :=
  ⟨{ source := ⟨mediationProvision 24 "1",
       "境外商事调解组织的业务机构、境外商事调解员可以调解以下国际商事纠纷：（一）当事人一方或者各方都是外国人、无国籍人、外国企业或者组织的；（二）当事人一方或者各方的经常居住地在中华人民共和国领域外的；（三）标的物在中华人民共和国领域外的；（四）产生、变更或者消灭商事关系的法律事实发生在中华人民共和国领域外的。"⟩
     methods := [.literal]
     conclusion := "第24条以当事人涉外身份、经常居住地境外、标的物境外及法律事实发生在境外四项连结因素界定国际商事纠纷。"
     scopeNote := "四项因素并列可择一满足；本模型不处理境外调解组织或调解员准入审批。" },
   internationalNexuses⟩
@[legal_model] def internationalNexusesMapping : LegalModel.EnumerationMapping internationalNexusesBinding :=
  { entries := [("外国企业或者组织", [.foreignPartyOrNationality]), ("经常居住地", [.habitualResidenceAbroad]),
      ("标的物在", [.subjectMatterAbroad]), ("法律事实发生在", [.legalFactAbroad])] }
@[legal_auxiliary "第24条国际商事纠纷连结因素认定所需外部事实结构"]
structure InternationalNexusFacts where
  foreignPartyOrNationality : Bool
  habitualResidenceAbroad : Bool
  subjectMatterAbroad : Bool
  legalFactAbroad : Bool
@[legal_model] def internationalNexusEstablished : LegalModel (InternationalNexusFacts → Bool) :=
  ⟨{ source := internationalNexusesBinding.reading.source
     methods := [.literal]
     conclusion := "四项连结因素为选择性要件，任一成立即可认定为国际商事纠纷。"
     scopeNote := "不判断境外调解组织或调解员是否已获同意或设立业务机构。" },
   fun f => f.foreignPartyOrNationality || f.habitualResidenceAbroad ||
     f.subjectMatterAbroad || f.legalFactAbroad⟩
@[legal_model] def regionalDisputeMayReferToInternationalRules : LegalModel (Bool → Bool) :=
  ⟨{ source := ⟨mediationProvision 27 "1",
       "涉及香港特别行政区、澳门特别行政区和台湾地区的商事纠纷，可以参照适用本规定关于国际商事纠纷的规定。"⟩
     methods := [.literal]
     conclusion := "涉港澳台商事纠纷可以参照适用国际商事纠纷规则。"
     scopeNote := "“可以参照”系授权性参照，不改变涉港澳台纠纷的国内法属性。" },
   fun isHongKongMacaoTaiwan => isHongKongMacaoTaiwan⟩
theorem art24_any_nexus_and_art27_reference :
    internationalNexusEstablished.expected ⟨true, false, false, false⟩ = true ∧
    internationalNexusEstablished.expected ⟨false, true, false, false⟩ = true ∧
    internationalNexusEstablished.expected ⟨false, false, true, false⟩ = true ∧
    internationalNexusEstablished.expected ⟨false, false, false, true⟩ = true ∧
    internationalNexusEstablished.expected ⟨false, false, false, false⟩ = false ∧
    regionalDisputeMayReferToInternationalRules.expected true = true ∧
    regionalDisputeMayReferToInternationalRules.expected false = false := by decide

/-! ## 跨法桥接：《立法法》第84条第3款海南自由贸易港法规特殊授权 -/
theorem hainan_ftp_art84_authorization_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    organizationReviewDeadline?.expected true = some 20 := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 全称防变异充要刻画（第2、8、10、18、21、22、24条核心入口） -/

theorem art2_eligible_iff (f : DisputeFacts) :
    eligibleForCommercialMediation.expected f = true ↔
      f.equalSubjects = true ∧ f.listedCommercialField = true ∧ f.voluntary = true ∧
      f.organizationAndMediatorLed = true ∧ f.courtOrArbitrationAnnex = false ∧
      f.exclusion = none := by
  cases f with | mk eq lf v om ca ex =>
  cases eq <;> cases lf <;> cases v <;> cases om <;> cases ca <;> cases ex <;>
    simp [eligibleForCommercialMediation]

theorem art8_setup_qualifies_iff (s : OrganizationSetupFacts) :
    organizationSetupQualifies.expected s = true ↔
      s.nameHasCommercialMediation = true ∧ s.domicileInHainanFtp = true ∧
      s.articlesAndOrg = true ∧ s.venueFacilitiesAndProperty = true ∧
      5 ≤ s.mediatorCount ∧ 2 ≤ s.assistantCount := by
  cases s with | mk n d a v mc ac =>
  cases n <;> cases d <;> cases a <;> cases v <;>
    simp [organizationSetupQualifies]

theorem art8_review_deadline_exact (accepted : Bool) :
    organizationReviewDeadline?.expected accepted = if accepted then some 20 else none := by
  cases accepted <;> rfl

theorem art10_mediator_eligible_iff (d : Option MediatorDisqualification) :
    mediatorEligible.expected d = true ↔ d = none := by
  cases d <;> simp [mediatorEligible]

theorem art18_undisputed_fact_iff (allConsent signed pubInt : Bool) :
    undisputedFactExemption.expected allConsent signed pubInt = true ↔
      allConsent = true ∧ signed = true ∧ pubInt = false := by
  cases allConsent <;> cases signed <;> cases pubInt <;> simp [undisputedFactExemption]

theorem art18_later_role_iff (statExc consent : Bool) :
    mediatorLaterProceedingAllowed.expected statExc consent = true ↔
      statExc = true ∨ consent = true := by
  cases statExc <;> cases consent <;> simp [mediatorLaterProceedingAllowed]

theorem art21_enforcement_exact (f : EnforcementFacts) (c : EnforcementChannel) :
    enforcementAvailability.expected f c =
      match c with
      | .judicialConfirmationOrMediationDoc => f.agreementReached
      | .arbitralAwardOrMediationDoc => f.agreementReached && f.arbitrationClauseAndInstitution
      | .enforceableNotarization => f.agreementReached && f.paymentContentAndClearDebt
      | .paymentOrder => f.agreementReached && f.moneyOrSecuritiesPayment && f.paymentOrderConditionsMet := by
  cases c <;> rfl

theorem art22_fee_rate_exact (t : FeeTrack) :
    caseAcceptanceFeePercent.expected t =
      match t with
      | .preFilingAssignedDoc => 0
      | .postFilingPreHearingWithdrawal => 0
      | .postFilingPreHearingDoc => 25 := by
  cases t <;> rfl

theorem art24_intl_nexus_iff (f : InternationalNexusFacts) :
    internationalNexusEstablished.expected f = true ↔
      f.foreignPartyOrNationality = true ∨ f.habitualResidenceAbroad = true ∨
      f.subjectMatterAbroad = true ∨ f.legalFactAbroad = true := by
  cases f with | mk a b c d =>
  cases a <;> cases b <;> cases c <;> cases d <;> simp [internationalNexusEstablished]

end CnLaw.Semantics.Procedural.HainanFtp.CommercialMediation
