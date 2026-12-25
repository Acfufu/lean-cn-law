import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Administrative.LawyersAndNotarization.LawyerLicensingAndFirms
import CnLaw.Semantics.Administrative.Lawyer.FirmFormation

/-!
# 律师事务所设立条件中的缺失证据与确定不达标

[《中华人民共和国律师法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107061)（2026-09-01 起施行的版本）。
分别刻画共同条件、合伙所、个人所和分所门槛的否定条件，区分没有年限材料与材料已经证明年限不足。
-/

namespace CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence
open CnLaw.Organization
open CnLaw.Semantics.Administrative.Lawyer.FirmFormation

theorem common_failure (a : Application) :
    common.expected a = .negated ↔
      (a.nameAddressCharter = .negated ∨ a.qualifiedLawyers = .negated) ∨
      (a.experiencedFounders = .negated ∨ a.anySuspended = .established) ∨
        a.sufficientAssets = .negated := by
  simp only [common, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem suspension_is_decisive (s : FactStatus) :
    common.expected ⟨.established, .established, .established, s, .established⟩ = s.not := by
  cases s <;> rfl

theorem known_partnership_failure (a : Application) (p y : Nat) :
    partnership.expected a (some p) (some y) = .negated ↔
    common.expected a = .negated ∨ p < 3 ∨ y < 3 := by
  change (common.expected a).and ((FactStatus.ofBool (decide (3 ≤ p))).and
    (.ofBool (decide (3 ≤ y)))) = .negated ↔ _
  simp only [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff,
    decide_eq_false_iff_not, Nat.not_le]

theorem missing_partner_count (a : Application) (y : Nat) :
    partnership.expected a none (some y) = .negated ↔
    common.expected a = .negated ∨ y < 3 := by
  change (common.expected a).and (FactStatus.undetermined.and
    (.ofBool (decide (3 ≤ y)))) = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem missing_partner_experience (a : Application) (p : Nat) :
    partnership.expected a (some p) none = .negated ↔
    common.expected a = .negated ∨ p < 3 := by
  change (common.expected a).and ((FactStatus.ofBool (decide (3 ≤ p))).and
    .undetermined) = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem individual_failure (a : Application) (y : Option Nat) :
    individual.expected a y = .negated ↔ common.expected a = .negated ∨
      ∃ n, y = some n ∧ n < 5 := by
  cases y with
  | none =>
    change (common.expected a).and .undetermined = .negated ↔ _
    simp [FactStatus.and_eq_negated_iff]
  | some n =>
    change (common.expected a).and (.ofBool (decide (5 ≤ n))) = .negated ↔ _
    simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem missing_years_both (a : Application) (ok :
    (a.nameAddressCharter = .established ∧ a.qualifiedLawyers = .established) ∧
    (a.experiencedFounders = .established ∧ a.anySuspended = .negated) ∧
      a.sufficientAssets = .established) :
    (individual.expected a none, partnership.expected a (some 3) none) =
      (.undetermined, .undetermined) := by
  change ((common.expected a).and .undetermined, (common.expected a).and .undetermined) = _
  rw [(common_iff a).mpr ok]
  rfl

theorem branch_failure (f : FactStatus) (y n : Option Nat) :
    branchThreshold.expected f y n = .negated ↔
    f = .negated ∨ (∃ a, y = some a ∧ a < 3) ∨ (∃ c, n = some c ∧ c < 20) := by
  cases y with
  | none =>
    cases n with
    | none =>
      change f.and .undetermined = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff]
    | some k =>
      change f.and (FactStatus.undetermined.and (.ofBool (decide (20 ≤ k)))) = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]
  | some a =>
    cases n with
    | none =>
      change f.and ((FactStatus.ofBool (decide (3 ≤ a))).and .undetermined) = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]
    | some k =>
      change f.and ((FactStatus.ofBool (decide (3 ≤ a))).and (.ofBool (decide (20 ≤ k)))) = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem short_staff_dominates (f : FactStatus) :
    branchThreshold.expected f none (some 19) = .negated := by
  exact (branch_failure ..).mpr (.inr (.inr ⟨19, rfl, by decide⟩))

theorem unknown_form (a n : Nat) (ya : 3 ≤ a) (staff : 20 ≤ n) :
    branchThreshold.expected .undetermined (some a) (some n) = .undetermined := by
  change FactStatus.undetermined.and ((FactStatus.ofBool (decide (3 ≤ a))).and
    (.ofBool (decide (20 ≤ n)))) = _
  simp only [decide_eq_true ya, decide_eq_true staff]
  rfl


/-! ## 律师事务所的设立申请与分所
《中华人民共和国律师法》第20至22条，2026年8月28日第四次修正，9月1日起施行。
依据 [商务部所载全文](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107061)。
第20条列一般设立材料，固定文本第22条明引第21条程序，不据此扩张分所材料清单。
第21、22条省略的申请主体按上下文标识，审核机关在职权语句中另行核对。
-/

open CnLaw.Semantics.Administrative.LawyersAndNotarization.LawyerLicensingAndFirms

/-- 设立申请材料与申请主体条件。 -/
@[legal_model, legal_non_action] inductive FormationTerm where
  | application
  | nameAndCharter
  | rosterResumeIdAndLicence
  | addressProof
  | assetProof
  | partnershipAgreement
  | age (years : Nat)
  | staff (lawyers : Nat)
  | partnershipForm
  deriving DecidableEq, Repr

/-- 申请、审查、决定、通知、遵循转引程序及承担责任。期限从各自法定起点计。 -/
@[legal_model, legal_action] inductive FormationAction where
  | municipalOrDistrictFiling
  | examineFromAcceptance (days : Nat)
  | forwardOpinionAndAllMaterialsToProvince
  | decideFromReceipt (days : Nat)
  | issueLicenceIfApproved
  | writtenReasonsIfRefused
  | provincialJusticeReviewAtBranch
  | procedureUnder (article : Nat)
  | parentLiableForBranchDebt
  deriving DecidableEq, Repr

@[legal_model] def documents : LegalModel (List FormationTerm) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 20) "1"
    "申请设立律师事务所，应当提交下列材料：\n（一）申请书；\n（二）律师事务所的名称、章程；\n（三）律师的名单、简历、身份证明、律师执业证书；\n（四）住所证明；\n（五）资产证明。").literalModel
    "申请设立律师事务所应提交五类材料。" "第三项同时要求四种信息，未查材料真伪。"
    [.application, .nameAndCharter, .rosterResumeIdAndLicence, .addressProof, .assetProof]

@[legal_model] def documentsMap : LegalModel.EnumerationMapping documents :=
  documents.mapAtoms [
    ("申请书", .application),
    ("律师事务所的名称、章程", .nameAndCharter),
    ("律师的名单、简历、身份证明、律师执业证书", .rosterResumeIdAndLicence),
    ("住所证明", .addressProof),
    ("资产证明", .assetProof)]

@[norm_projection] def documentsProjection : LegalModel.EnumerationProjection documents :=
  documentsMap.statement .duty "申请设立律师事务所的申请人"
    (joinPrintedLines := true)
    (decode := documentsMap.decodeStrippedSplit "；" "应当提交下列材料：")
    (prerequisites := ["申请设立律师事务所"])
    (variants := [(fun t => t.replace "、身份证明" "", none)])

@[legal_model] def agreement : LegalModel (List FormationTerm) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 20) "2"
    "设立合伙律师事务所，还应当提交合伙协议。").literalModel
    "合伙所另交合伙协议。" "不推广至所有申请。"
    [.partnershipAgreement]

@[legal_model] def agreementMap : LegalModel.EnumerationMapping agreement :=
  agreement.mapAtoms [
    ("还应当提交合伙协议", .partnershipAgreement)]

@[norm_projection] def agreementProjection : LegalModel.EnumerationProjection agreement :=
  agreementMap.statement .duty "设立合伙律师事务所的申请人" (prerequisites := ["设立合伙律师事务所"])

@[legal_model] def filing : LegalModel (List FormationAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 21) "1"
    "设立律师事务所，应当向设区的市级或者直辖市的区人民政府司法行政部门提出申请，").literalModel
    "按市或直辖市区两种行政层级向司法行政部门申请。" "不判个案所在地。"
    [.municipalOrDistrictFiling]

@[legal_model] def filingMap : LegalModel.EnumerationMapping filing :=
  filing.mapAtoms [
    ("应当向设区的市级或者直辖市的区人民政府司法行政部门提出申请", .municipalOrDistrictFiling)]

@[norm_projection] def filingProjection : LegalModel.EnumerationProjection filing :=
  filingMap.statement .procedure "设立律师事务所的申请人" (prerequisites := ["设立律师事务所"])

@[legal_model] def examination : LegalModel (List FormationAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 21) "1"
    "受理申请的部门应当自受理之日起二十日内予以审查，并将审查意见和全部申请材料报送省、自治区、直辖市人民政府司法行政部门。").literalModel
    "受理起二十日内审查，向省级司法行政部门报送意见与全部材料。" "不另设在途期限。"
    [.examineFromAcceptance 20, .forwardOpinionAndAllMaterialsToProvince]

@[legal_model] def examinationMap : LegalModel.EnumerationMapping examination :=
  examination.mapAtoms [
    ("应当自受理之日起二十日内予以审查", .examineFromAcceptance 20),
    ("并将审查意见和全部申请材料报送省、自治区、直辖市人民政府司法行政部门", .forwardOpinionAndAllMaterialsToProvince)]

@[norm_projection] def examinationProjection : LegalModel.EnumerationProjection examination :=
  examinationMap.statement .procedure "受理申请的部门"
    (decode := examinationMap.decodeSplit "，")
    (proceduralTiming := some "自受理之日起二十日内") (quantityConstraint := some "二十日")
    (variants := [(fun t => t.replace "全部" "", none)])

@[legal_model] def decision : LegalModel (List FormationAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 21) "1"
    "省、自治区、直辖市人民政府司法行政部门应当自收到报送材料之日起十日内予以审核，作出是否准予设立的决定。").literalModel
    "省级司法行政部门收件起十日内审核决定。" "收件日与受理日分别取证。"
    [.decideFromReceipt 10]

@[legal_model] def decisionMap : LegalModel.EnumerationMapping decision :=
  decision.mapAtoms [
    ("应当自收到报送材料之日起十日内予以审核，作出是否准予设立的决定", .decideFromReceipt 10)]

@[norm_projection] def decisionProjection : LegalModel.EnumerationProjection decision :=
  decisionMap.statement .procedure "省、自治区、直辖市人民政府司法行政部门"
    (proceduralTiming := some "自收到报送材料之日起十日内") (quantityConstraint := some "十日")
    (variants := [(fun t => t.replace "收到报送材料" "受理", none)])

@[legal_model] def notice : LegalModel (List FormationAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 21) "1"
    "准予设立的，向申请人颁发律师事务所执业证书；不准予设立的，向申请人书面说明理由。").literalModel
    "准予则发证，不准予则向申请人书面说明理由。" "承接前句决定机关，不推定决定结果。"
    [.issueLicenceIfApproved, .writtenReasonsIfRefused]

@[legal_model] def noticeMap : LegalModel.EnumerationMapping notice :=
  notice.mapAtoms [
    ("准予设立的，向申请人颁发律师事务所执业证书", .issueLicenceIfApproved),
    ("不准予设立的，向申请人书面说明理由", .writtenReasonsIfRefused)]

@[norm_projection] def noticeProjection : LegalModel.EnumerationProjection notice :=
  noticeMap.statement .procedure "省、自治区、直辖市人民政府司法行政部门"
    (decode := noticeMap.decodeSplit "；")
    (variants := [(fun t => t.replace "书面" "口头", none)])

@[legal_model] def gates : LegalModel (List FormationTerm) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 22) "1"
    "成立三年以上并具有二十名以上执业律师的合伙律师事务所，可以设立分所。").literalModel
    "成立年限和执业律师人数均含下限，主体须为合伙所。" "只核首句门槛。"
    [.age 3, .staff 20, .partnershipForm]

@[legal_model] def gateMap : LegalModel.EnumerationMapping gates :=
  gates.mapAtoms [("成立三年以上", .age 3), ("并具有二十名以上执业律师的", .staff 20),
    ("合伙律师事务所", .partnershipForm)]

@[norm_projection] def gateProjection : LegalModel.EnumerationProjection gates :=
  gateMap.subject .permission "可以设立分所"
    (decode := gateMap.decodeChain ["成立三年以上", "并具有二十名以上执业律师的"])
    (prerequisites := ["成立三年以上", "具有二十名以上执业律师"])
    (quantityConstraint := some "三年以上；二十名以上")
    (variants := [(fun _ => "成立三年以上的合伙律师事务所", none)])

@[legal_model] def review : LegalModel (List FormationAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 22) "1"
    "设立分所，须经拟设立分所所在地的省、自治区、直辖市人民政府司法行政部门审核。").literalModel
    "审核机关按拟设分所所在地确定。" "不推定已审核或已获准。" [.provincialJusticeReviewAtBranch]

@[legal_model] def reviewMap : LegalModel.EnumerationMapping review :=
  review.mapAtoms [("须经拟设立分所所在地的省、自治区、直辖市人民政府司法行政部门审核",
    .provincialJusticeReviewAtBranch)]

@[norm_projection] def reviewProjection : LegalModel.EnumerationProjection review :=
  reviewMap.statement .procedure "设立分所的合伙律师事务所" (prerequisites := ["设立分所"])
    (variants := [(fun _ => "须经总所所在地的省、自治区、直辖市人民政府司法行政部门审核", none)])

@[legal_model] def route : LegalModel (List FormationAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 22) "1"
    "申请设立分所的，依照本法第二十一条规定的程序办理。").literalModel
    "申请程序转致第二十一条。" "转致程序不预断设立许可。" [.procedureUnder 21]

@[legal_model] def routeMap : LegalModel.EnumerationMapping route :=
  route.mapAtoms [("依照本法第二十一条规定的程序办理", .procedureUnder 21)]

@[norm_projection] def routeProjection : LegalModel.EnumerationProjection route :=
  routeMap.statement .procedure "申请设立分所的合伙律师事务所" (prerequisites := ["申请设立分所"])
    (variants := [(fun _ => "依照本法第十八条规定的程序办理", none)])

@[legal_model] def debt : LegalModel (List FormationAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_027", "2026-08-28"⟩ (.ordinary 22) "2"
    "合伙律师事务所对其分所的债务承担责任。").literalModel
    "合伙所对其分所的债务承担责任。" "须另核其分所及债务归属，不推导个人责任、连带责任或清偿顺位。" [.parentLiableForBranchDebt]

@[legal_model] def debtMap : LegalModel.EnumerationMapping debt :=
  debt.mapAtoms [("对其分所的债务承担责任", .parentLiableForBranchDebt)]

@[norm_projection] def debtProjection : LegalModel.EnumerationProjection debt :=
  debtMap.statement .duty "合伙律师事务所" (wrongActors := ["分所"])

/-- 仅提取动作。审核不预设批准，说明理由的书面形式仍由通知模型限定。 -/
@[legal_model] def formationActions :
    LegalModel (FormationAction → List Shared.ActionVocabulary.Action) :=
  filing.reading.source.literalModel
    "申请、审查报送、审核决定、发证或告知理由，以及分所审核、程序遵循和债务承担。"
    "动作不转移职权。所在地限定审核机关，债务责任限于合伙所自己的分所。"
    (fun
      | .municipalOrDistrictFiling => [.request]
      | .examineFromAcceptance _ => [.examine]
      | .forwardOpinionAndAllMaterialsToProvince => [.report, .submit]
      | .decideFromReceipt _ => [.examine, .decide]
      | .issueLicenceIfApproved => [.issue]
      | .writtenReasonsIfRefused => [.convey]
      | .provincialJusticeReviewAtBranch => [.examine]
      | .procedureUnder _ => [.comply]
      | .parentLiableForBranchDebt => [.beResponsible])
    (supporting := [
      .related examination.reading.source "受理部门审查并报送。",
      .related decision.reading.source "省级司法行政部门审核并决定。",
      .related notice.reading.source "依决定分别发证或书面说明理由。",
      .related review.reading.source "分所所在地审核。",
      .related route.reading.source "遵循第二十一条程序。",
      .related debt.reading.source "合伙所承担其分所债务责任。"])

@[legal_auxiliary "把可缺失的自然数按给定比较关系转成三态，未给数值时不执行比较"]
private def compareCount (test : Nat → Bool) : Option Nat → FactStatus
  | none => .undetermined
  | some n => .ofBool (test n)

/-- 第22条首句主体模型中的两个下限，逐个作用于所龄和执业律师数。 -/
theorem branch_model_bounds (f : FactStatus) (y n : Option Nat) :
    ∃ a b : Nat,
      gates.expected = [.age a, .staff b, .partnershipForm] ∧
      branchThreshold.expected f y n =
        f.and ((compareCount (fun k => decide (a ≤ k)) y).and
          (compareCount (fun k => decide (b ≤ k)) n)) := by
  refine ⟨3, 20, rfl, ?_⟩
  cases y <;> cases n <;> rfl

/-- 三要素尚不足以确认且没有一项已被排除时，首句门槛才待核。 -/
theorem branch_pending_iff (f : FactStatus) (y n : Option Nat) :
    branchThreshold.expected f y n = .undetermined ↔
    ¬ (f = .established ∧ (∃ t, y = some t ∧ 3 ≤ t) ∧ (∃ k, n = some k ∧ 20 ≤ k)) ∧
    ¬ (f = .negated ∨ (∃ t, y = some t ∧ t < 3) ∨ (∃ k, n = some k ∧ k < 20)) := by
  simp only [Ne, FactStatus.eq_undetermined_iff_not_established_and_not_negated,
    branch_threshold_iff, branch_failure]

/-- 第22条第1款转至第21条。受理后与收件后分别输入经过日数，缺证只影响相应阶段。 -/
theorem branch_referred_deadlines (m p : Option Nat) :
    route.expected = [.procedureUnder 21] ∧
    ∃ a b : Nat,
      examination.expected = [.examineFromAcceptance a, .forwardOpinionAndAllMaterialsToProvince] ∧
      decision.expected = [.decideFromReceipt b] ∧
      firmApprovalDeadlines.expected m p =
        (compareCount (fun d => decide (d ≤ a)) m, compareCount (fun d => decide (d ≤ b)) p) := by
  refine ⟨rfl, 20, 10, rfl, rfl, ?_⟩
  cases m <;> cases p <;> rfl

/-- 第22条第1款按固定文本转引第21条。一个阶段超期、另一个阶段缺证时，
已知的超期与待核分别保留，不合并两段时钟。 -/
theorem branch_overdue_pending_iff (m p : Option Nat) :
    route.expected = [.procedureUnder 21] ∧
    ((firmApprovalDeadlines.expected m p = (.negated, .undetermined)) ↔
      (∃ d, m = some d ∧ 20 < d) ∧ p = none) ∧
    ((firmApprovalDeadlines.expected m p = (.undetermined, .negated)) ↔
      m = none ∧ (∃ d, p = some d ∧ 10 < d)) := by
  refine ⟨rfl, ?_⟩
  obtain ⟨a, b, ha, hb, h⟩ := (branch_referred_deadlines m p).2
  change [FormationAction.examineFromAcceptance 20, .forwardOpinionAndAllMaterialsToProvince] = _ at ha
  change [FormationAction.decideFromReceipt 10] = _ at hb
  cases ha
  cases hb
  rw [h]
  cases m <;> cases p <;> simp [compareCount, FactStatus.ofBool_eq_negated_iff,
    FactStatus.ofBool_ne_undetermined, Nat.not_le]

/-! ## 申请场景与职权分工
事项投影固定主体，以下反向核对抽取的主体。前置情形按原文映射，
仅在核对补出的申请人名称时剥离固定后缀。审核申请的机关与提出申请的主体分别处理。
-/

@[legal_model, legal_non_action] inductive FormationRole where
  | firmApplicant
  | partnershipApplicant
  | receivingDepartment
  | provincialJusticeDepartment
  | branchApplicant
  | parentPartnership
  deriving DecidableEq, Repr

@[legal_model] def materialsApplicant : LegalModel (List FormationRole) :=
  documents.reading.source.literalModel
    "申请设立律师事务所者负一般材料提交义务。" "不据此认定已提交。" [.firmApplicant]

@[legal_model] def materialsApplicantMap : LegalModel.EnumerationMapping materialsApplicant :=
  materialsApplicant.mapAtoms [("申请设立律师事务所", .firmApplicant)]

@[norm_projection] def materialsApplicantProjection : LegalModel.EnumerationProjection materialsApplicant :=
  materialsApplicantMap.subject .duty
    "应当提交下列材料：申请书；律师事务所的名称、章程；律师的名单、简历、身份证明、律师执业证书；住所证明；资产证明"
    (decode := materialsApplicantMap.decodeStripped "" "的申请人")
    (joinPrintedLines := true)
    (prerequisites := ["申请设立律师事务所"])
    (variants := [(fun _ => "分所", none)])

@[legal_model] def agreementApplicant : LegalModel (List FormationRole) :=
  agreement.reading.source.literalModel
    "合伙所设立申请人承担追加提交义务。" "不包括个人所。" [.partnershipApplicant]

@[legal_model] def agreementApplicantMap : LegalModel.EnumerationMapping agreementApplicant :=
  agreementApplicant.mapAtoms [("设立合伙律师事务所", .partnershipApplicant)]

@[norm_projection] def agreementApplicantProjection : LegalModel.EnumerationProjection agreementApplicant :=
  agreementApplicantMap.subject .duty
    "还应当提交合伙协议"
    (decode := agreementApplicantMap.decodeStripped "" "的申请人")
    (prerequisites := ["设立合伙律师事务所"])
    (variants := [(fun _ => "分所", none)])

@[legal_model] def filingApplicant : LegalModel (List FormationRole) :=
  filing.reading.source.literalModel
    "设立申请由申请人提出。" "受理部门不作申请人。" [.firmApplicant]

@[legal_model] def filingApplicantMap : LegalModel.EnumerationMapping filingApplicant :=
  filingApplicant.mapAtoms [("设立律师事务所", .firmApplicant)]

@[norm_projection] def filingApplicantProjection : LegalModel.EnumerationProjection filingApplicant :=
  filingApplicantMap.subject .procedure
    "应当向设区的市级或者直辖市的区人民政府司法行政部门提出申请"
    (decode := filingApplicantMap.decodeStripped "" "的申请人")
    (prerequisites := ["设立律师事务所"])
    (variants := [(fun _ => "分所", none)])

@[legal_model] def examiner : LegalModel (List FormationRole) :=
  examination.reading.source.literalModel
    "受理部门负责审查与报送。" "不据此取得最终决定权。" [.receivingDepartment]

@[legal_model] def examinerMap : LegalModel.EnumerationMapping examiner :=
  examiner.mapAtoms [("受理申请的部门", .receivingDepartment)]

@[norm_projection] def examinerProjection : LegalModel.EnumerationProjection examiner :=
  examinerMap.subject .procedure
    "应当自受理之日起二十日内予以审查，并将审查意见和全部申请材料报送省、自治区、直辖市人民政府司法行政部门"
    (proceduralTiming := some "自受理之日起二十日内")
    (quantityConstraint := some "二十日")
    (variants := [(fun _ => "分所", none)])

@[legal_model] def decisionMaker : LegalModel (List FormationRole) :=
  decision.reading.source.literalModel
    "省级司法行政部门负责审核并作决定。" "不预断决定结果。" [.provincialJusticeDepartment]

@[legal_model] def decisionMakerMap : LegalModel.EnumerationMapping decisionMaker :=
  decisionMaker.mapAtoms [("省、自治区、直辖市人民政府司法行政部门", .provincialJusticeDepartment)]

@[norm_projection] def decisionMakerProjection : LegalModel.EnumerationProjection decisionMaker :=
  decisionMakerMap.subject .procedure
    "应当自收到报送材料之日起十日内予以审核，作出是否准予设立的决定"
    (proceduralTiming := some "自收到报送材料之日起十日内")
    (quantityConstraint := some "十日")
    (variants := [(fun _ => "分所", none)])

@[legal_model] def reviewApplicant : LegalModel (List FormationRole) :=
  review.reading.source.literalModel
    "拟设分所的合伙所须经审核。" "所在地限定审核机关。" [.branchApplicant]

@[legal_model] def reviewApplicantMap : LegalModel.EnumerationMapping reviewApplicant :=
  reviewApplicant.mapAtoms [("设立分所，", .branchApplicant)]

@[norm_projection] def reviewApplicantProjection : LegalModel.EnumerationProjection reviewApplicant :=
  reviewApplicantMap.subject .procedure
    "须经拟设立分所所在地的省、自治区、直辖市人民政府司法行政部门审核"
    (decode := reviewApplicantMap.decodeStripped "" "的合伙律师事务所" "" "，")
    (prerequisites := ["设立分所"])
    (variants := [(fun _ => "分所", none)])

@[legal_model] def procedureApplicant : LegalModel (List FormationRole) :=
  route.reading.source.literalModel
    "申请设立分所的合伙所遵循转引程序。" "不增加材料要求。" [.branchApplicant]

@[legal_model] def procedureApplicantMap : LegalModel.EnumerationMapping procedureApplicant :=
  procedureApplicant.mapAtoms [("申请设立分所的", .branchApplicant)]

@[norm_projection] def procedureApplicantProjection : LegalModel.EnumerationProjection procedureApplicant :=
  procedureApplicantMap.subject .procedure
    "依照本法第二十一条规定的程序办理"
    (decode := procedureApplicantMap.decodeStripped "" "合伙律师事务所")
    (prerequisites := ["申请设立分所"])
    (variants := [(fun _ => "分所", none)])

@[legal_model] def debtBearer : LegalModel (List FormationRole) :=
  debt.reading.source.literalModel
    "责任主体是设立该分所的合伙所。" "具体债务归属须另核。" [.parentPartnership]

@[legal_model] def debtBearerMap : LegalModel.EnumerationMapping debtBearer :=
  debtBearer.mapAtoms [("合伙律师事务所", .parentPartnership)]

@[norm_projection] def debtBearerProjection : LegalModel.EnumerationProjection debtBearer :=
  debtBearerMap.subject .duty
    "对其分所的债务承担责任"
    (variants := [(fun _ => "分所", none)])

@[legal_model] def materialSubmission : LegalModel (List Shared.ActionVocabulary.Action) :=
  documents.reading.source.literalModel
    "列项由提交义务统领。" "材料种类另由五项清单核对。" [.submit]

@[legal_model] def materialSubmissionMap : LegalModel.EnumerationMapping materialSubmission :=
  materialSubmission.mapAtoms [("应当提交下列材料", .submit)]

@[norm_projection] def materialSubmissionProjection : LegalModel.EnumerationProjection materialSubmission :=
  materialSubmissionMap.statement .duty "申请设立律师事务所的申请人"
    (prerequisites := ["申请设立律师事务所"])
    (joinPrintedLines := true)
    (decode := fun t => do
      let [heading, items] := t.splitOn "：" | none
      let terms ← documentsMap.decodeSplit "；" "" "" items
      guard (decide (terms.Perm documents.expected))
      materialSubmissionMap.decode heading)
    (variants := [(fun t => t.replace "应当" "可以", none)])

@[legal_model] def branchPermission : LegalModel (List Shared.ActionVocabulary.Action) :=
  gates.reading.source.literalModel
    "满足首句门槛的合伙所可以设立分所。" "许可用语不表示已经审核批准。" [.establish]

@[legal_model] def branchPermissionMap : LegalModel.EnumerationMapping branchPermission :=
  branchPermission.mapAtoms [("可以设立分所", .establish)]

@[norm_projection] def branchPermissionProjection : LegalModel.EnumerationProjection branchPermission :=
  branchPermissionMap.statement .permission "成立三年以上并具有二十名以上执业律师的合伙律师事务所"
    (prerequisites := ["成立三年以上", "具有二十名以上执业律师"])
    (quantityConstraint := some "三年以上；二十名以上")
    (variants := [(fun t => t.replace "可以" "应当", none)])

end CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence
