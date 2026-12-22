import CnLaw.Kernel.LegalModel.Attributes

/-!
《行政复议法》（2023 年修订）中止、调解、和解撤回和再次申请。
按已核实的事实分别检测各款事由。历史事件与法律要求分开记录。
-/
namespace CnLaw.Semantics.ReconsiderationSettlement
open CnLaw

/-- 第39条第一款第六项。两种活动均指依法进行，限复议期间。 -/
@[legal_model] def suspend (mediation settlement applicantAgrees respondentAgrees : Bool) : Bool :=
  (mediation || settlement) && applicantAgrees && respondentAgrees

@[legal_model] def suspendModel : LegalModel (Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 39 "1.6"
        "（六）依照本法规定进行调解、和解，申请人和被申请人同意中止；"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_036", "2024-01-01"⟩ 39 "1"
        "行政复议期间有下列情形之一的，行政复议中止：", .relatedProvision, "款首规定发生期间和中止效果。"⟩]
     conclusion := "依法调解或和解满足活动条件，中止仍须申请人与被申请人均同意。"
     scopeNote := "仅查复议期间的第六项事由。"
     externalFacts := ["活动是否合法以及双方是否同意中止。"] },
   suspend⟩

theorem suspend_iff (m s a r) :
    suspend m s a r = true ↔ (m = true ∨ s = true) ∧ a = true ∧ r = true := by
  simp [suspend, and_assoc]

/-- 第73条。反悔与最后一项生效手续的先后由案卷确定。 -/
@[legal_model, legal_non_action] inductive Mediation where
  | failed
  | repudiatedBeforeEffect
  | agreed (allSignedOrStamped authoritySeal : Bool)
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Response where
  | reviewOrDecide
  | incomplete
  | effective
  deriving DecidableEq

@[legal_model] def response : Mediation → Response
  | .failed | .repudiatedBeforeEffect => .reviewOrDecide
  | .agreed true true => .effective
  | .agreed _ _ => .incomplete

@[legal_source] def mediationAgreement : LawSource.SourceText :=
  .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 73 "1"
        "当事人经调解达成协议的，行政复议机关应当制作行政复议调解书，经各方当事人签字或者签章，并加盖行政复议机关印章，即具有法律效力。"

@[legal_source] def mediationReview : LawSource.SourceText :=
  .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 73 "2"
        "调解未达成协议或者调解书生效前一方反悔的，行政复议机关应当依法审查或者及时作出行政复议决定。"

@[legal_model] def mediationCasesModel : LegalModel (List Mediation) :=
  ⟨{ source := mediationAgreement
     methods := [.literal]
     supporting := [⟨mediationReview, .relatedProvision, "第二款区分未达成协议和生效前反悔，并规定两者的处理。"⟩]
     conclusion := "达成协议分列各方签署和机关盖章的四种组合，另列未达成和生效前反悔。"
     scopeNote := "签章组合细分协议状态，反悔按发生时点单列。" },
   [.agreed false false, .agreed false true, .agreed true false, .agreed true true,
    .failed, .repudiatedBeforeEffect]⟩

@[legal_model] def mediationTerms : LegalModel.EnumerationMapping mediationCasesModel where
  entries := [("当事人经调解达成协议", [.agreed false false, .agreed false true,
      .agreed true false, .agreed true true]),
    ("调解未达成协议", [.failed]), ("调解书生效前一方反悔", [.repudiatedBeforeEffect])]

@[legal_model] def responsesModel : LegalModel (List Response) :=
  ⟨{ source := mediationAgreement
     methods := [.literal]
     supporting := [⟨mediationReview, .relatedProvision, "第二款区分未达成协议和生效前反悔，并规定两者的处理。"⟩]
     conclusion := "以签署和盖章为生效条件，区分手续未齐与已经生效，第二款另列法定处理。"
     scopeNote := "未齐是对生效条件的否定，不增设机关处分。" },
   [.incomplete, .effective, .reviewOrDecide]⟩

@[legal_model] def responseTerms : LegalModel.EnumerationMapping responsesModel where
  entries := [("经各方当事人签字或者签章，并加盖行政复议机关印章", [.incomplete, .effective]),
    ("依法审查或者及时作出行政复议决定", [.reviewOrDecide])]

@[legal_model] def responseModel : LegalModel (Mediation → Response) :=
  ⟨{ source := mediationAgreement
     methods := [.literal]
     supporting := [⟨mediationReview, .relatedProvision, "第二款区分未达成协议和生效前反悔，并规定两者的处理。"⟩]
     conclusion := "未达成或生效前反悔均转入审查或者决定，其他协议按两项手续是否齐备判断生效。"
     scopeNote := "只判断调解书效力及第二款处理，不代选审查或决定。"
     externalFacts := ["协议、签章和反悔的先后。"] },
   response⟩

theorem effective_iff (m) :
    response m = .effective ↔ m = .agreed true true := by
  cases m with
  | agreed a b => cases a <;> cases b <;> decide
  | _ => decide

theorem review_iff (m) :
    response m = .reviewOrDecide ↔ m = .failed ∨ m = .repudiatedBeforeEffect := by
  cases m with
  | agreed a b => cases a <;> cases b <;> decide
  | _ => decide

theorem incomplete_iff (a b) :
    response (.agreed a b) = .incomplete ↔ a = false ∨ b = false := by
  cases a <;> cases b <;> decide

/-- 第74条第一款的许可条件。 -/
@[legal_model] structure Terms where
  beforeDecision : Bool
  voluntary : Bool
  harmsState : Bool
  harmsPublic : Bool
  harmsOthersRights : Bool
  violatesMandatoryLawOrRegulation : Bool

@[legal_model] def permitted (t : Terms) : Bool :=
  t.beforeDecision && t.voluntary &&
    !(t.harmsState || t.harmsPublic || t.harmsOthersRights || t.violatesMandatoryLawOrRegulation)

@[legal_model] def permittedModel : LegalModel (Terms → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 74 "1"
        "当事人在行政复议决定作出前可以自愿达成和解，和解内容不得损害国家利益、社会公共利益和他人合法权益，不得违反法律、法规的强制性规定。"
     methods := [.literal]
     conclusion := "决定前和自愿须同时成立，任一利益受损或违反强制性规定均不满足许可条件。"
     scopeNote := "仅查和解条件，不推定撤回。"
     externalFacts := ["决定时间、自愿性、损害及强制性规定的适用。"] },
   permitted⟩

theorem permitted_iff (t) :
    permitted t = true ↔ t.beforeDecision = true ∧ t.voluntary = true ∧
      t.harmsState = false ∧ t.harmsPublic = false ∧ t.harmsOthersRights = false ∧
      t.violatesMandatoryLawOrRegulation = false := by
  simp [permitted, and_assoc]

/-- 第41条第一项。机构准撤与机关作出终止决定分属两个步骤。 -/
@[legal_model] structure History where
  withdrawn : Bool
  approved : Bool
  terminationDecided : Bool
  deriving DecidableEq

@[legal_model] def terminationGround (h : History) : Bool := h.withdrawn && h.approved

@[legal_source] def approvedWithdrawal : LawSource.SourceText :=
  .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 41 "1.1"
        "（一）申请人撤回行政复议申请，行政复议机构准予撤回；"

@[legal_model] def terminationGroundModel : LegalModel (History → Bool) :=
  ⟨{ source := approvedWithdrawal
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_036", "2024-01-01"⟩ 41 "1"
        "行政复议期间有下列情形之一的，行政复议机关决定终止行政复议：", .relatedProvision, "款首确定决定主体和终止效果。"⟩]
     conclusion := "撤回与机构准撤共同构成机关决定终止的事由。"
     scopeNote := "不据事由推定决定已作出。"
     externalFacts := ["撤回和机构准撤记录。"] },
   terminationGround⟩

theorem termination_iff (h) :
    terminationGround h = true ↔ h.withdrawn = true ∧ h.approved = true := by
  simp [terminationGround]

/-- 第74条第二款，限达成和解后由申请人撤回这一条路径。
    证明对象是撤回违背真实意愿。 -/
@[legal_model] structure RepeatRequest where
  sameFacts : Bool
  sameReasons : Bool
  provesInvoluntaryWithdrawal : Bool

@[legal_model] def barred (h : History) (q : RepeatRequest) : Bool :=
  terminationGround h && h.terminationDecided && q.sameFacts && q.sameReasons &&
    !q.provesInvoluntaryWithdrawal

@[legal_source] def settlementWithdrawal : LawSource.SourceText :=
  .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 74 "2"
        "当事人达成和解后，由申请人向行政复议机构撤回行政复议申请。行政复议机构准予撤回行政复议申请、行政复议机关决定终止行政复议的，申请人不得再以同一事实和理由提出行政复议申请。但是，申请人能够证明撤回行政复议申请违背其真实意愿的除外。"

@[legal_model] def barredModel : LegalModel (History → RepeatRequest → Bool) :=
  ⟨{ source := settlementWithdrawal
     methods := [.literal, .systematic]
     supporting := [⟨approvedWithdrawal, .relatedProvision, "第一项区分申请人撤回与机构准予。"⟩]
     conclusion := "撤回获准并决定终止后，事实和理由均相同才受限制，证明违背真实意愿可排除限制。"
     scopeNote := "限和解后撤回，不裁断受理。"
     externalFacts := ["撤回、准撤、终止决定、事实与理由同一性和证明结果。"] },
   barred⟩

theorem barred_iff (h q) :
    barred h q = true ↔ h.withdrawn = true ∧ h.approved = true ∧
      h.terminationDecided = true ∧ q.sameFacts = true ∧ q.sameReasons = true ∧
      q.provesInvoluntaryWithdrawal = false := by
  simp [barred, terminationGround, and_assoc]

theorem approval_without_decision (q) :
    terminationGround ⟨true, true, false⟩ = true ∧
    barred ⟨true, true, false⟩ q = false := by
  simp [barred, terminationGround]

/-- 精确定位真实意愿证明能改变第74条结果的全部情形。 -/
theorem exception_changes_iff (h) (q : RepeatRequest) :
    barred h { q with provesInvoluntaryWithdrawal := false } ≠
      barred h { q with provesInvoluntaryWithdrawal := true } ↔
    terminationGround h = true ∧ h.terminationDecided = true ∧
      q.sameFacts = true ∧ q.sameReasons = true := by
  simp [barred, and_assoc]

/-- 第74条第二款按和解语境适用。普通撤回保留为未评价，不能读作允许再申请。 -/
@[legal_model] def settlementTest (settled : Bool) (h : History) (q : RepeatRequest) : Option Bool :=
  if settled then some (barred h q) else none

@[legal_model] def settlementTestModel : LegalModel (Bool → History → RepeatRequest → Option Bool) :=
  ⟨{ source := settlementWithdrawal
     methods := [.literal, .systematic]
     supporting := [⟨approvedWithdrawal, .relatedProvision, "撤回获准是终止事由，仍需单查机关决定。"⟩]
     conclusion := "依本款首句限定和解路径，无和解则保留未评价，有和解才检查再申请限制。"
     scopeNote := "普通撤回的适用争议及与第三十条的关系留待复核。"
     externalFacts := ["和解、撤回至终止的经过、同一性与违背真实意愿的证明。"] },
   settlementTest⟩

theorem settlementTest_iff (settled h q) :
    settlementTest settled h q = some true ↔ settled = true ∧
      terminationGround h = true ∧ h.terminationDecided = true ∧
      q.sameFacts = true ∧ q.sameReasons = true ∧ q.provesInvoluntaryWithdrawal = false := by
  cases settled <;> simp [settlementTest, barred, and_assoc]

/-- 未达成和解时不评价再申请，不受撤回、准撤或终止记录影响。 -/
theorem settlementTest_none_iff (settled h q) :
    settlementTest settled h q = none ↔ settled = false := by
  cases settled <;> simp [settlementTest]

/-- 已评价但本款限制未触发，不推断最终受理。 -/
theorem settlementTest_false_iff (settled h q) :
    settlementTest settled h q = some false ↔ settled = true ∧
      (h.withdrawn = false ∨ h.approved = false ∨ h.terminationDecided = false ∨
       q.sameFacts = false ∨ q.sameReasons = false ∨ q.provesInvoluntaryWithdrawal = true) := by
  cases settled
  · simp [settlementTest]
  · simp only [settlementTest, ite_true, Option.some.injEq, true_and, barred,
      terminationGround, Bool.and_eq_false_iff, Bool.not_eq_false', or_assoc]

theorem ordinary_withdrawal (q) (decided : Bool) :
    terminationGround ⟨true, true, decided⟩ = true ∧
    settlementTest false ⟨true, true, decided⟩ q = none := by
  simp [terminationGround, settlementTest]

/-- 第30条第一款第七项。两项均限该申请人就同一行政行为的既往受理。 -/
@[legal_model] def passesPriorAcceptance (reviewAccepted suitAccepted : Bool) : Bool :=
  !(reviewAccepted || suitAccepted)

@[legal_model] def passesPriorAcceptanceModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_04_036", "2024-01-01"⟩ 30 "1.7"
        "（七）行政复议机关未受理过该申请人就同一行政行为提出的行政复议申请，并且人民法院未受理过该申请人就同一行政行为提起的行政诉讼。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_036", "2024-01-01"⟩ 30 "1"
        "行政复议机关收到行政复议申请后，应当在五日内进行审查。对符合下列规定的，行政复议机关应当予以受理：", .relatedProvision, "款首明确本项属于受理条件。"⟩]
     conclusion := "并且连接两项否定要求，任一既往受理记录即使该项不通过。"
     scopeNote := "限同一申请人就同一行政行为，不判断第七十四条例外的优先性。"
     externalFacts := ["复议机关和法院的受理记录。"] },
   passesPriorAcceptance⟩

theorem prior_iff (r s) :
    passesPriorAcceptance r s = true ↔ r = false ∧ s = false := by
  simp [passesPriorAcceptance]

/-- 两项文字测试并列，未决定规范优先关系。 -/
theorem separate_tests_iff (h q r s) :
    barred h q = false ∧ passesPriorAcceptance r s = false ↔
      (h.withdrawn = false ∨ h.approved = false ∨ h.terminationDecided = false ∨
       q.sameFacts = false ∨ q.sameReasons = false ∨ q.provesInvoluntaryWithdrawal = true) ∧
      (r = true ∨ s = true) := by
  simp only [barred, terminationGround, passesPriorAcceptance, Bool.and_eq_false_iff,
    Bool.not_eq_false', Bool.or_eq_true, or_assoc]

example : response (.agreed true false) = .incomplete ∧
    response .repudiatedBeforeEffect = .reviewOrDecide ∧
    response (.agreed true true) = .effective := by decide

example : suspend false true true false = false ∧ suspend true false true true = true := by
  decide

example : barred ⟨true, true, true⟩ ⟨true, true, false⟩ = true ∧
    barred ⟨true, true, true⟩ ⟨true, false, false⟩ = false ∧
    barred ⟨true, true, true⟩ ⟨true, true, true⟩ = false ∧
    passesPriorAcceptance true false = false := by decide

end CnLaw.Semantics.ReconsiderationSettlement
