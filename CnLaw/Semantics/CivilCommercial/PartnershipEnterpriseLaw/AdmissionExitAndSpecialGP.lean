import CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-!
# 《中华人民共和国合伙企业法》第二章第五节与第六节
（入伙、退伙与特殊的普通合伙企业：第 43–45、47、50、52–53、55–59 条，共 12 条；
第 46、48、49、51、54 条已由既有专题模块覆盖）

法源：《中华人民共和国合伙企业法》（2006 年修订，2007-06-01 施行，`cn_03_012`）。
官方公开文本：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html

核心建模要点：
1. 精确区分第 44 条新入伙普通合伙人的内部权利义务（可由入伙协议另约）与入伙前债务对外无限连带责任
   （强行性规定，不可由入伙协议排除）；
2. 完整建模第 50 条已故合伙人继承人资格取得、三类强制退还情形及无/限制民事行为能力继承人转有限合伙之三轨分支；
3. 精确刻画第 57–58 条特殊普通合伙企业执业过错责任二分结构（故意/重大过失执业债务下无过错合伙人
   以财产份额人民币分为限承担有限责任，其余执业及非执业债务全体承担无限连带责任）。
-/

namespace CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.AdmissionExitAndSpecialGP
open CnLaw CnLaw.Organization
open CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-! ## 第 43 条 · 新合伙人入伙程序与原合伙人如实告知义务 -/

@[legal_source]
def art43p1Source : LawSource.SourceText :=
  family.source .v2006 43 "1" "新合伙人入伙，除合伙协议另有约定外，应当经全体合伙人一致同意，并依法订立书面入伙协议。"

@[legal_source]
def art43p2Source : LawSource.SourceText :=
  family.source .v2006 43 "2" "订立入伙协议时，原合伙人应当向新合伙人如实告知原合伙企业的经营状况和财务状况。"

@[legal_model]
structure Art43Input where
  agreementVariesConsent : FactStatus
  agreedConsentRuleMet : FactStatus
  unanimousConsent : FactStatus
  writtenAdmissionAgreement : FactStatus
  truthfulDisclosureGiven : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art43Outcome where
  admissionProcedureCompliant : FactStatus
  disclosureDutyFulfilled : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art43AdmissionRule : LegalModel (Art43Input → Art43Outcome) :=
  LegalModel.literal art43p1Source
    "新合伙人入伙除协议另有约定外须经全体合伙人一致同意，且均须依法订立书面入伙协议；原合伙人负如实告知原企业经营与财务状况的法定义务。"
    "违反如实告知义务引发的欺诈撤销及赔偿另依《民法典》总则编及合同编核定。"
    (fun x =>
      let consentOk := fs_if x.agreementVariesConsent x.agreedConsentRuleMet x.unanimousConsent
      ⟨consentOk.and x.writtenAdmissionAgreement, x.truthfulDisclosureGiven⟩)
    (supporting := [.related art43p2Source "原合伙人向新合伙人如实告知经营与财务状况义务"])
    (externalFacts := ["协议对入伙同意是否另有约定及是否满足", "全体合伙人是否一致同意", "是否订立书面入伙协议", "原合伙人是否如实告知经营与财务状况"])

theorem art43_full_iff (x : Art43Input) :
    let res := art43AdmissionRule.expected x
    (res.admissionProcedureCompliant = .established ↔
      ((x.agreementVariesConsent = .established ∧ x.agreedConsentRuleMet = .established) ∨
       (x.agreementVariesConsent = .negated ∧ x.unanimousConsent = .established)) ∧
      x.writtenAdmissionAgreement = .established) ∧
    (res.admissionProcedureCompliant = .negated ↔
      (x.agreementVariesConsent = .established ∧ x.agreedConsentRuleMet = .negated) ∨
      (x.agreementVariesConsent = .negated ∧ x.unanimousConsent = .negated) ∨
      x.writtenAdmissionAgreement = .negated) ∧
    (res.disclosureDutyFulfilled = x.truthfulDisclosureGiven) := by
  rcases x with ⟨v, a, u, w, d⟩
  cases v <;> cases a <;> cases u <;> cases w <;> cases d <;>
    simp [art43AdmissionRule, LegalModel.literal, fs_if, FactStatus.and]

/-! ## 第 44 条 · 新入伙普通合伙人权利义务与入伙前债务强行无限连带责任 -/

@[legal_source]
def art44p1Source : LawSource.SourceText :=
  family.source .v2006 44 "1" "入伙的新合伙人与原合伙人享有同等权利，承担同等责任。入伙协议另有约定的，从其约定。"

@[legal_source]
def art44p2Source : LawSource.SourceText :=
  family.source .v2006 44 "2" "新合伙人对入伙前合伙企业的债务承担无限连带责任。"

@[legal_model]
structure Art44Outcome where
  internalEqualRightsAndDuties : FactStatus
  preAdmissionDebtUnlimitedJointLiability : FactStatus
  deriving DecidableEq, Repr

/-- 第 44 条新入伙普通合伙人内外责任区分：
- 第 1 款内部同等权利义务允许入伙协议另约；
- 第 2 款对入伙前合伙企业债务的对外无限连带责任为强行性规范，不受入伙协议另约限制（对照第 77 条新入伙有限合伙人以认缴出资额为限）。 -/
@[legal_model]
def art44NewGeneralPartnerLiability :
    LegalModel (FactStatus → FactStatus → FactStatus → Art44Outcome) :=
  LegalModel.literal art44p1Source
    "新入伙普通合伙人内部默认与原合伙人同等权利义务（入伙协议可另约），但对外就入伙前合伙企业债务强制承担无限连带责任。"
    "限普通合伙人；新入伙有限合伙人入伙前债务责任见第 77 条。"
    (fun admittedAsGP admissionAgreementVariesInternal debtPreAdmission =>
      let internalEq := admittedAsGP.and admissionAgreementVariesInternal.not
      let externalUnlimited := admittedAsGP.and debtPreAdmission
      ⟨internalEq, externalUnlimited⟩)
    (supporting := [.related art44p2Source "新入伙普通合伙人对入伙前合伙企业债务的强制无限连带责任"])
    (externalFacts := ["是否已依法作为普通合伙人入伙", "入伙协议是否就内部权利义务另有约定", "涉案债务是否发生于入伙前"])

theorem art44_full_iff (adm vary pre : FactStatus) :
    let res := art44NewGeneralPartnerLiability.expected adm vary pre
    (res.internalEqualRightsAndDuties = .established ↔
      adm = .established ∧ vary = .negated) ∧
    (res.internalEqualRightsAndDuties = .negated ↔
      adm = .negated ∨ vary = .established) ∧
    (res.preAdmissionDebtUnlimitedJointLiability = .established ↔
      adm = .established ∧ pre = .established) ∧
    (res.preAdmissionDebtUnlimitedJointLiability = .negated ↔
      adm = .negated ∨ pre = .negated) := by
  cases adm <;> cases vary <;> cases pre <;>
    simp [art44NewGeneralPartnerLiability, LegalModel.literal, FactStatus.and, FactStatus.not]

/-- 证明入伙协议即便另约排除内部同等责任，亦绝对不能排除第 44 条第 2 款入伙前债务对外无限连带责任。 -/
theorem art44_pre_admission_unlimited_cannot_be_waived (vary : FactStatus) :
    (art44NewGeneralPartnerLiability.expected .established vary .established).preAdmissionDebtUnlimitedJointLiability =
      .established := by
  cases vary <;> rfl

/-! ## 第 45 条 · 约定合伙期限时的四类协议退伙事由 -/

@[legal_source]
def art45Source : LawSource.SourceText :=
  family.source .v2006 45 "0" "合伙协议约定合伙期限的，在合伙企业存续期间，有下列情形之一的，合伙人可以退伙：\n（一）合伙协议约定的退伙事由出现；\n（二）经全体合伙人一致同意；\n（三）发生合伙人难以继续参加合伙的事由；\n（四）其他合伙人严重违反合伙协议约定的义务。"

@[legal_model, legal_non_action]
inductive FixedTermWithdrawalGround where
  | agreedWithdrawalEvent
  | unanimousConsent
  | hardToContinueEvent
  | otherPartnerMaterialBreach
  deriving DecidableEq, Repr

@[legal_model]
def art45WithdrawalGrounds : LegalModel (List FixedTermWithdrawalGround) :=
  LegalModel.literal art45Source
    "约定合伙期限时，存续期间须具备四类法定事由之一方得协议退伙。"
    "未约定合伙期限的通知退伙见第 46 条。"
    [.agreedWithdrawalEvent, .unanimousConsent, .hardToContinueEvent, .otherPartnerMaterialBreach]

@[legal_model]
def art45GroundTerms : LegalModel.EnumerationMapping art45WithdrawalGrounds :=
  art45WithdrawalGrounds.mapAtoms
    [("合伙协议约定的退伙事由出现", .agreedWithdrawalEvent),
     ("经全体合伙人一致同意", .unanimousConsent),
     ("发生合伙人难以继续参加合伙的事由", .hardToContinueEvent),
     ("其他合伙人严重违反合伙协议约定的义务", .otherPartnerMaterialBreach)]

@[legal_model]
def art45MayWithdraw :
    LegalModel (FactStatus → FactStatus → (FixedTermWithdrawalGround → FactStatus) → FactStatus) :=
  LegalModel.literal art45Source
    "合伙协议约定了合伙期限且企业处于存续期间，四项法定事由成立其一的，合伙人可以退伙。"
    "违反本条擅自退伙的赔偿责任见第 47 条。"
    (fun hasFixedTerm duringExistence groundHolds =>
      let anyGround :=
        (groundHolds .agreedWithdrawalEvent).or
          ((groundHolds .unanimousConsent).or
            ((groundHolds .hardToContinueEvent).or (groundHolds .otherPartnerMaterialBreach)))
      hasFixedTerm.and (duringExistence.and anyGround))
    (externalFacts := ["合伙协议是否约定合伙期限", "是否处于合伙企业存续期间", "四类法定退伙事由的事实状态"])

theorem art45_withdraw_established_iff (ft ex : FactStatus) (g : FixedTermWithdrawalGround → FactStatus) :
    art45MayWithdraw.expected ft ex g = .established ↔
      ft = .established ∧ ex = .established ∧
      (g .agreedWithdrawalEvent = .established ∨ g .unanimousConsent = .established ∨
       g .hardToContinueEvent = .established ∨ g .otherPartnerMaterialBreach = .established) := by
  simp [art45MayWithdraw, LegalModel.literal, FactStatus.and_eq_established_iff, fs_or_eq_established_iff]

theorem art45_withdraw_negated_iff (ft ex : FactStatus) (g : FixedTermWithdrawalGround → FactStatus) :
    art45MayWithdraw.expected ft ex g = .negated ↔
      ft = .negated ∨ ex = .negated ∨
      (g .agreedWithdrawalEvent = .negated ∧ g .unanimousConsent = .negated ∧
       g .hardToContinueEvent = .negated ∧ g .otherPartnerMaterialBreach = .negated) := by
  simp [art45MayWithdraw, LegalModel.literal, fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第 47 条 · 违反第 45 条、第 46 条擅自退伙的赔偿责任 -/

@[legal_source]
def art47Source : LawSource.SourceText :=
  family.source .v2006 47 "1" "合伙人违反本法第四十五条、第四十六条的规定退伙的，应当赔偿由此给合伙企业造成的损失。"

@[legal_model]
def art47WrongfulWithdrawalLiability :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art47Source
    "合伙人违反第 45 条或第 46 条退伙并由此给合伙企业造成损失的，应当承担赔偿责任。"
    "具体损失数额核算与结算扣减见第 51 条。"
    (fun violatedArt45 violatedArt46 causedLossToEnterprise =>
      (violatedArt45.or violatedArt46).and causedLossToEnterprise)
    (externalFacts := ["是否违反第 45 条退伙", "是否违反第 46 条退伙", "是否由此给合伙企业造成损失"])

theorem art47_liability_established_iff (v45 v46 loss : FactStatus) :
    art47WrongfulWithdrawalLiability.expected v45 v46 loss = .established ↔
      (v45 = .established ∨ v46 = .established) ∧ loss = .established := by
  cases v45 <;> cases v46 <;> cases loss <;> decide

theorem art47_liability_negated_iff (v45 v46 loss : FactStatus) :
    art47WrongfulWithdrawalLiability.expected v45 v46 loss = .negated ↔
      (v45 = .negated ∧ v46 = .negated) ∨ loss = .negated := by
  cases v45 <;> cases v46 <;> cases loss <;> decide

/-! ## 第 50 条 · 合伙人死亡后的继承人资格取得、三类强制退还与无/限制民事行为能力转换 -/

@[legal_source]
def art50p1Source : LawSource.SourceText :=
  family.source .v2006 50 "1" "合伙人死亡或者被依法宣告死亡的，对该合伙人在合伙企业中的财产份额享有合法继承权的继承人，按照合伙协议的约定或者经全体合伙人一致同意，从继承开始之日起，取得该合伙企业的合伙人资格。"

@[legal_source]
def art50p2Source : LawSource.SourceText :=
  family.source .v2006 50 "2" "有下列情形之一的，合伙企业应当向合伙人的继承人退还被继承合伙人的财产份额：\n（一）继承人不愿意成为合伙人；\n（二）法律规定或者合伙协议约定合伙人必须具有相关资格，而该继承人未取得该资格；\n（三）合伙协议约定不能成为合伙人的其他情形。"

@[legal_source]
def art50p3Source : LawSource.SourceText :=
  family.source .v2006 50 "3" "合伙人的继承人为无民事行为能力人或者限制民事行为能力人的，经全体合伙人一致同意，可以依法成为有限合伙人，普通合伙企业依法转为有限合伙企业。全体合伙人未能一致同意的，合伙企业应当将被继承合伙人的财产份额退还该继承人。"

@[legal_model, legal_non_action]
inductive HeirRefundBar where
  | heirUnwilling
  | lacksMandatoryQualification
  | otherAgreedBar
  deriving DecidableEq, Repr

@[legal_model]
def art50RefundBars : LegalModel (List HeirRefundBar) :=
  LegalModel.literal art50p2Source
    "第 50 条第 2 款列明继承人不得取得合伙人资格、企业应当退还财产份额的三类法定事由。"
    "限普通合伙企业；有限合伙人死亡继承另适用第 80 条。"
    [.heirUnwilling, .lacksMandatoryQualification, .otherAgreedBar]

@[legal_model]
def art50RefundBarTerms : LegalModel.EnumerationMapping art50RefundBars :=
  art50RefundBars.mapAtoms
    [("继承人不愿意成为合伙人", .heirUnwilling),
     ("法律规定或者合伙协议约定合伙人必须具有相关资格，而该继承人未取得该资格", .lacksMandatoryQualification),
     ("合伙协议约定不能成为合伙人的其他情形", .otherAgreedBar)]

@[legal_model]
structure Art50Input where
  partnerDeceasedOrDeclaredDead : FactStatus
  hasLawfulSuccessionRight : FactStatus
  heirIncapacitatedOrLimited : FactStatus
  heirUnwilling : FactStatus
  lacksMandatoryQualification : FactStatus
  otherAgreedBar : FactStatus
  authorizedByAgreement : FactStatus
  unanimousPartnerConsent : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art50Outcome where
  acquiresGeneralPartnerStatus : FactStatus
  becomesLPAndConvertsFirm : FactStatus
  mustRefundShareToHeir : FactStatus
  deriving DecidableEq, Repr

/-- 第 50 条三轨继承处置结果：
1. `acquiresGeneralPartnerStatus`：死亡/宣告死亡 ∧ 合法继承权 ∧ 非无/限制行为能力 ∧ 无第 2 款三类退还事由 ∧ （协议约定 ∨ 全体一致同意）；
2. `becomesLPAndConvertsFirm`：死亡/宣告死亡 ∧ 合法继承权 ∧ 无/限制行为能力 ∧ 无第 2 款三类退还事由 ∧ 全体一致同意；
3. `mustRefundShareToHeir`：死亡/宣告死亡 ∧ 合法继承权 ∧ （存在第 2 款任一退还事由 ∨ （无/限制行为能力 ∧ 全体未能一致同意））。 -/
@[legal_model]
def art50HeirSuccession : LegalModel (Art50Input → Art50Outcome) :=
  LegalModel.literal art50p1Source
    "已故普通合伙人的合法继承人须区分民事行为能力与第 2 款三类阻却事由：完全能力人依协议约定或全体一致同意取得普通合伙人资格；无/限制能力人须全体一致同意方转为有限合伙人，否则或有阻却事由时应当退还财产份额。"
    "继承开始之日作为取得资格时间点；财产份额结算扣减依第 51、52 条核定。"
    (fun x =>
      let base := x.partnerDeceasedOrDeclaredDead.and x.hasLawfulSuccessionRight
      let anyBar := x.heirUnwilling.or (x.lacksMandatoryQualification.or x.otherAgreedBar)
      let gp := base.and (x.heirIncapacitatedOrLimited.not.and
        (anyBar.not.and (x.authorizedByAgreement.or x.unanimousPartnerConsent)))
      let lp := base.and (x.heirIncapacitatedOrLimited.and
        (anyBar.not.and x.unanimousPartnerConsent))
      let refund := base.and (anyBar.or (x.heirIncapacitatedOrLimited.and x.unanimousPartnerConsent.not))
      ⟨gp, lp, refund⟩)
    (supporting :=
      [.related art50p2Source "存在三类阻却事由时强制退还被继承人财产份额",
       .related art50p3Source "无/限制民事行为能力继承人经全体一致同意转有限合伙人，否则退还份额"])
    (externalFacts := ["合伙人是否死亡或宣告死亡", "继承人是否享有合法继承权及民事行为能力状态", "三类退还事由、协议约定与全体一致同意状态"])

theorem art50_full_iff (x : Art50Input) :
    let res := art50HeirSuccession.expected x
    let anyBarEst := x.heirUnwilling = .established ∨
      x.lacksMandatoryQualification = .established ∨ x.otherAgreedBar = .established
    let noBarEst := x.heirUnwilling = .negated ∧
      x.lacksMandatoryQualification = .negated ∧ x.otherAgreedBar = .negated
    (res.acquiresGeneralPartnerStatus = .established ↔
      x.partnerDeceasedOrDeclaredDead = .established ∧ x.hasLawfulSuccessionRight = .established ∧
      x.heirIncapacitatedOrLimited = .negated ∧ noBarEst ∧
      (x.authorizedByAgreement = .established ∨ x.unanimousPartnerConsent = .established)) ∧
    (res.acquiresGeneralPartnerStatus = .negated ↔
      x.partnerDeceasedOrDeclaredDead = .negated ∨ x.hasLawfulSuccessionRight = .negated ∨
      x.heirIncapacitatedOrLimited = .established ∨ anyBarEst ∨
      (x.authorizedByAgreement = .negated ∧ x.unanimousPartnerConsent = .negated)) ∧
    (res.becomesLPAndConvertsFirm = .established ↔
      x.partnerDeceasedOrDeclaredDead = .established ∧ x.hasLawfulSuccessionRight = .established ∧
      x.heirIncapacitatedOrLimited = .established ∧ noBarEst ∧
      x.unanimousPartnerConsent = .established) ∧
    (res.becomesLPAndConvertsFirm = .negated ↔
      x.partnerDeceasedOrDeclaredDead = .negated ∨ x.hasLawfulSuccessionRight = .negated ∨
      x.heirIncapacitatedOrLimited = .negated ∨ anyBarEst ∨
      x.unanimousPartnerConsent = .negated) ∧
    (res.mustRefundShareToHeir = .established ↔
      x.partnerDeceasedOrDeclaredDead = .established ∧ x.hasLawfulSuccessionRight = .established ∧
      (anyBarEst ∨ (x.heirIncapacitatedOrLimited = .established ∧ x.unanimousPartnerConsent = .negated))) ∧
    (res.mustRefundShareToHeir = .negated ↔
      x.partnerDeceasedOrDeclaredDead = .negated ∨ x.hasLawfulSuccessionRight = .negated ∨
      (noBarEst ∧ (x.heirIncapacitatedOrLimited = .negated ∨ x.unanimousPartnerConsent = .established))) := by
  dsimp only [art50HeirSuccession, LegalModel.literal]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [FactStatus.and_eq_established_iff, fs_not_eq_established_iff,
      FactStatus.or_eq_negated_iff, fs_or_eq_established_iff, and_assoc]
  · simp [fs_and_eq_negated_iff, fs_not_eq_negated_iff,
      fs_or_eq_established_iff, FactStatus.or_eq_negated_iff, or_assoc]
  · simp [FactStatus.and_eq_established_iff, fs_not_eq_established_iff,
      FactStatus.or_eq_negated_iff, and_assoc]
  · simp [fs_and_eq_negated_iff, fs_not_eq_negated_iff, fs_or_eq_established_iff, or_assoc]
  · simp [FactStatus.and_eq_established_iff, fs_or_eq_established_iff,
      fs_not_eq_established_iff, and_assoc]
  · simp [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff, fs_not_eq_negated_iff, or_assoc]

/-! ## 第 52 条 · 退伙财产份额退还办法（货币或实物） -/

@[legal_source]
def art52Source : LawSource.SourceText :=
  family.source .v2006 52 "1" "退伙人在合伙企业中财产份额的退还办法，由合伙协议约定或者由全体合伙人决定，可以退还货币，也可以退还实物。"

@[legal_model, legal_non_action]
inductive RefundMedium where
  | money
  | inKind
  deriving DecidableEq, Repr

@[legal_model]
def art52RefundMedia : LegalModel (List RefundMedium) :=
  LegalModel.literal art52Source
    "退还财产份额可以采用货币，也可以采用实物。"
    "具体估价折算基准与损害扣减另见第 51 条。"
    [.money, .inKind]

@[legal_model]
def art52RefundMediumTerms : LegalModel.EnumerationMapping art52RefundMedia :=
  art52RefundMedia.mapAtoms [("货币", .money), ("实物", .inKind)]

@[legal_model]
def art52RefundMethodAuthorized :
    LegalModel (Option RefundMedium → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art52Source
    "退还办法须采用法定形式（货币或实物）并经合伙协议约定或全体合伙人决定。"
    "未核清退还形式时保持待定，不默认为有效。"
    (fun medium? decidedByAgreement decidedByAllPartners =>
      let formOk := match medium? with | some _ => FactStatus.established | none => .undetermined
      formOk.and (decidedByAgreement.or decidedByAllPartners))
    (externalFacts := ["退还形式（货币或实物）", "是否由合伙协议约定", "是否由全体合伙人决定"])

theorem art52_full_iff (m? : Option RefundMedium) (a u : FactStatus) :
    (art52RefundMethodAuthorized.expected m? a u = .established ↔
      m?.isSome = true ∧ (a = .established ∨ u = .established)) ∧
    (art52RefundMethodAuthorized.expected m? a u = .negated ↔
      a = .negated ∧ u = .negated) := by
  cases m? <;> cases a <;> cases u <;>
    simp [art52RefundMethodAuthorized, LegalModel.literal, FactStatus.and, FactStatus.or]

/-! ## 第 53 条 · 退伙普通合伙人对退伙前原因债务继续承担无限连带责任 -/

@[legal_source]
def art53Source : LawSource.SourceText :=
  family.source .v2006 53 "1" "退伙人对基于其退伙前的原因发生的合伙企业债务，承担无限连带责任。"

@[legal_model]
def art53WithdrawingGPLiability : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art53Source
    "已退伙的普通合伙人对基于其退伙前原因发生的合伙企业债务，仍承担无限连带责任。"
    "限普通合伙人；退伙有限合伙人仅以退伙时取回财产为限承担责任（见第 81 条）。"
    (fun withdrawnAsGP basedOnPreWithdrawalCause =>
      withdrawnAsGP.and basedOnPreWithdrawalCause)
    (externalFacts := ["是否已作为普通合伙人退伙", "该合伙企业债务是否基于其退伙前的原因发生"])

theorem art53_established_iff (w p : FactStatus) :
    art53WithdrawingGPLiability.expected w p = .established ↔
      w = .established ∧ p = .established := by
  cases w <;> cases p <;> decide

theorem art53_negated_iff (w p : FactStatus) :
    art53WithdrawingGPLiability.expected w p = .negated ↔
      w = .negated ∨ p = .negated := by
  cases w <;> cases p <;> decide

/-! ## 第 55 条与第 56 条 · 特殊的普通合伙企业设立资格、规范适用顺位与名称字样 -/

@[legal_source]
def art55p1Source : LawSource.SourceText :=
  family.source .v2006 55 "1" "以专业知识和专门技能为客户提供有偿服务的专业服务机构，可以设立为特殊的普通合伙企业。"

@[legal_source]
def art55p2Source : LawSource.SourceText :=
  family.source .v2006 55 "2" "特殊的普通合伙企业是指合伙人依照本法第五十七条的规定承担责任的普通合伙企业。"

@[legal_source]
def art55p3Source : LawSource.SourceText :=
  family.source .v2006 55 "3" "特殊的普通合伙企业适用本节规定；本节未作规定的，适用本章第一节至第五节的规定。"

@[legal_model]
structure Art55Outcome where
  eligibleForSpecialGP : FactStatus
  usesSection6Priority : FactStatus
  fallbackToSections1To5 : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art55SpecialGPEligibilityAndPriority :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Art55Outcome) :=
  LegalModel.literal art55p1Source
    "以专业知识和专门技能为客户提供有偿服务的专业服务机构可以设立为特殊的普通合伙企业；本节有规定优先适用本节，本节未作规定时兜底适用第二章第一节至第五节。"
    "非企业专业服务机构依据有关法律采取合伙制参照适用情形见第 107 条。"
    (fun usesProKnowledgeAndSkill paidClientService isProServiceOrg section6HasProvision =>
      let elig := usesProKnowledgeAndSkill.and (paidClientService.and isProServiceOrg)
      ⟨elig, section6HasProvision, section6HasProvision.not⟩)
    (supporting :=
      [.related art55p2Source "特殊普通合伙企业依第 57 条承担特别责任",
       .related art55p3Source "本节优先于第二章第一节至第五节的规范顺位"])
    (externalFacts := ["是否以专业知识和专门技能提供服务", "是否为客户提供有偿服务", "是否为专业服务机构", "第二章第六节对该事项是否有规定"])

theorem art55_full_iff (k s o p : FactStatus) :
    let res := art55SpecialGPEligibilityAndPriority.expected k s o p
    (res.eligibleForSpecialGP = .established ↔
      k = .established ∧ s = .established ∧ o = .established) ∧
    (res.eligibleForSpecialGP = .negated ↔
      k = .negated ∨ s = .negated ∨ o = .negated) ∧
    (res.usesSection6Priority = p) ∧
    (res.fallbackToSections1To5 = p.not) := by
  cases k <;> cases s <;> cases o <;> cases p <;>
    simp [art55SpecialGPEligibilityAndPriority, LegalModel.literal, FactStatus.and]

@[legal_source]
def art56Source : LawSource.SourceText :=
  family.source .v2006 56 "1" "特殊的普通合伙企业名称中应当标明“特殊普通合伙”字样。"

@[legal_model]
def art56SpecialGPNameCompliant : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art56Source
    "特殊的普通合伙企业名称中应当标明“特殊普通合伙”字样；非特殊普通合伙企业不适用本条字样要求。"
    "违反本条未标明字样的行政处罚见第 94 条。"
    (fun isSpecialGP containsSpecialGPText =>
      fs_if isSpecialGP containsSpecialGPText .established)
    (externalFacts := ["企业是否为特殊的普通合伙企业", "名称中是否标明“特殊普通合伙”字样"])

theorem art56_name_established_iff (s c : FactStatus) :
    art56SpecialGPNameCompliant.expected s c = .established ↔
      s = .negated ∨ (s = .established ∧ c = .established) := by
  cases s <;> cases c <;> decide

theorem art56_name_negated_iff (s c : FactStatus) :
    art56SpecialGPNameCompliant.expected s c = .negated ↔
      s = .established ∧ c = .negated := by
  cases s <;> cases c <;> decide

/-! ## 第 57 条与第 58 条 · 特殊普通合伙执业过错责任二分与对内追偿 -/

@[legal_source]
def art57p1Source : LawSource.SourceText :=
  family.source .v2006 57 "1" "一个合伙人或者数个合伙人在执业活动中因故意或者重大过失造成合伙企业债务的，应当承担无限责任或者无限连带责任，其他合伙人以其在合伙企业中的财产份额为限承担责任。"

@[legal_source]
def art57p2Source : LawSource.SourceText :=
  family.source .v2006 57 "2" "合伙人在执业活动中非因故意或者重大过失造成的合伙企业债务以及合伙企业的其他债务，由全体合伙人承担无限连带责任。"

@[legal_auxiliary "第 57 条责任分流函数的输出分类标签，实质判断由 art57SpecialGPLiability 绑定"]
inductive SpecialGPLiabilityTier where
  | unlimitedSole
  | unlimitedJointAndSeveral
  | cappedAtPartnershipShare (capFen : Nat)
  | undetermined
  deriving DecidableEq, Repr

@[legal_model]
structure Art57Input where
  inProfessionalPractice : FactStatus
  causedByIntentOrGrossNegligence : FactStatus
  partnerIsCulpable : FactStatus
  multipleCulpablePartners : FactStatus
  debtFen : Nat
  partnerShareFen : Nat
  deriving DecidableEq, Repr

/-- 第 57 条特殊普通合伙债务责任分流（金额单位：人民币分）：
- 若确认系执业活动中因故意或重大过失造成的债务：
  - 过错合伙人承担无限责任（单人过错）或无限连带责任（数人过错）；若过错人数未核清保持 `.undetermined`；
  - 无过错其他合伙人仅以其在合伙企业中的财产份额为限承担责任（封顶 `min debtFen partnerShareFen`）；
- 若确非执业活动所致（企业其他债务）或执业活动中确非因故意/重大过失所致：
  - 全体合伙人均承担无限连带责任（不论 `partnerIsCulpable`）。 -/
@[legal_model]
def art57SpecialGPLiability : LegalModel (Art57Input → SpecialGPLiabilityTier) :=
  LegalModel.literal art57p1Source
    "执业活动中因故意或重大过失致债时，过错合伙人承担无限或无限连带责任，无过错其他合伙人以财产份额为限担责；非故意/重大过失执业债务及企业其他债务由全体合伙人承担无限连带责任。"
    "过错合伙人对外清偿后对企业的内部赔偿责任见第 58 条。"
    (fun x =>
      match x.inProfessionalPractice, x.causedByIntentOrGrossNegligence with
      | .negated, _ => .unlimitedJointAndSeveral
      | .established, .negated => .unlimitedJointAndSeveral
      | .established, .established =>
        match x.partnerIsCulpable with
        | .negated => .cappedAtPartnershipShare (min x.debtFen x.partnerShareFen)
        | .established =>
          match x.multipleCulpablePartners with
          | .established => .unlimitedJointAndSeveral
          | .negated => .unlimitedSole
          | .undetermined => .undetermined
        | .undetermined => .undetermined
      | _, _ => .undetermined)
    (supporting := [.related art57p2Source "非故意/重大过失执业债务与企业其他债务由全体合伙人承担无限连带责任"])
    (externalFacts := ["债务是否系执业活动造成", "是否因故意或重大过失造成", "该合伙人是否为过错方及过错人数", "债务额与该合伙人财产份额（分）"])

theorem art57_full_characterization (x : Art57Input) :
    (art57SpecialGPLiability.expected x = .unlimitedSole ↔
      x.inProfessionalPractice = .established ∧ x.causedByIntentOrGrossNegligence = .established ∧
      x.partnerIsCulpable = .established ∧ x.multipleCulpablePartners = .negated) ∧
    (art57SpecialGPLiability.expected x = .unlimitedJointAndSeveral ↔
      x.inProfessionalPractice = .negated ∨
      (x.inProfessionalPractice = .established ∧ x.causedByIntentOrGrossNegligence = .negated) ∨
      (x.inProfessionalPractice = .established ∧ x.causedByIntentOrGrossNegligence = .established ∧
        x.partnerIsCulpable = .established ∧ x.multipleCulpablePartners = .established)) ∧
    (∀ cap, art57SpecialGPLiability.expected x = .cappedAtPartnershipShare cap ↔
      x.inProfessionalPractice = .established ∧ x.causedByIntentOrGrossNegligence = .established ∧
      x.partnerIsCulpable = .negated ∧ cap = min x.debtFen x.partnerShareFen) := by
  rcases x with ⟨p, g, c, m, d, s⟩
  refine ⟨?_, ?_, ?_⟩
  · cases p <;> cases g <;> cases c <;> cases m <;>
      simp [art57SpecialGPLiability, LegalModel.literal]
  · cases p <;> cases g <;> cases c <;> cases m <;>
      simp [art57SpecialGPLiability, LegalModel.literal]
  · intro cap
    cases p <;> cases g <;> cases c <;> cases m <;>
      simp [art57SpecialGPLiability, LegalModel.literal, eq_comm]

theorem art57_innocent_partner_cap_le_both (m : FactStatus) (debt share cap : Nat)
    (h : art57SpecialGPLiability.expected ⟨.established, .established, .negated, m, debt, share⟩ =
      .cappedAtPartnershipShare cap) :
    cap ≤ debt ∧ cap ≤ share := by
  simp [art57SpecialGPLiability, LegalModel.literal] at h
  subst h
  exact ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩

@[legal_source]
def art58Source : LawSource.SourceText :=
  family.source .v2006 58 "1" "合伙人执业活动中因故意或者重大过失造成的合伙企业债务，以合伙企业财产对外承担责任后，该合伙人应当按照合伙协议的约定对给合伙企业造成的损失承担赔偿责任。"

@[legal_model]
def art58CulpablePartnerIndemnity :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art58Source
    "合伙人在执业活动中因故意或重大过失致债并由企业财产对外担责后，该过错合伙人须按合伙协议约定对企业损失承担赔偿责任。"
    "合伙协议对内部赔偿数额或免责未作约定时须依民商事一般损害赔偿规则另核。"
    (fun inPractice intentOrGrossNeg paidWithFirmAssets causedLossToFirm =>
      inPractice.and (intentOrGrossNeg.and (paidWithFirmAssets.and causedLossToFirm)))
    (externalFacts := ["是否系执业活动", "是否因故意或重大过失", "是否已以合伙企业财产对外担责", "是否给合伙企业造成损失"])

theorem art58_indemnity_established_iff (p g a l : FactStatus) :
    art58CulpablePartnerIndemnity.expected p g a l = .established ↔
      p = .established ∧ g = .established ∧ a = .established ∧ l = .established := by
  cases p <;> cases g <;> cases a <;> cases l <;> decide

theorem art58_indemnity_negated_iff (p g a l : FactStatus) :
    art58CulpablePartnerIndemnity.expected p g a l = .negated ↔
      p = .negated ∨ g = .negated ∨ a = .negated ∨ l = .negated := by
  cases p <;> cases g <;> cases a <;> cases l <;> decide

/-! ## 第 59 条 · 执业风险基金单独立户与职业保险义务 -/

@[legal_source]
def art59p1Source : LawSource.SourceText :=
  family.source .v2006 59 "1" "特殊的普通合伙企业应当建立执业风险基金、办理职业保险。"

@[legal_source]
def art59p2Source : LawSource.SourceText :=
  family.source .v2006 59 "2" "执业风险基金用于偿付合伙人执业活动造成的债务。执业风险基金应当单独立户管理。具体管理办法由国务院规定。"

@[legal_model]
structure Art59Input where
  isSpecialGP : FactStatus
  riskFundEstablished : FactStatus
  riskFundSeparateAccount : FactStatus
  professionalInsuranceObtained : FactStatus
  fundUsedForPracticeDebt : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art59RiskFundAndInsuranceCompliant : LegalModel (Art59Input → FactStatus) :=
  LegalModel.literal art59p1Source
    "特殊的普通合伙企业须同时建立执业风险基金、单独立户管理、依法用于偿付执业活动债务并办理职业保险；非特殊普通合伙企业不受本条强制要求。"
    "执业风险基金提取比例与具体管理办法由国务院及财政/司法行政配套规章规定。"
    (fun x =>
      fs_if x.isSpecialGP
        (x.riskFundEstablished.and
          (x.riskFundSeparateAccount.and
            (x.professionalInsuranceObtained.and x.fundUsedForPracticeDebt)))
        .established)
    (supporting := [.related art59p2Source "执业风险基金用途限定与单独立户管理义务"])
    (externalFacts := ["是否为特殊的普通合伙企业", "是否建立执业风险基金并单独立户管理", "是否办理职业保险", "基金用途是否符合执业债务偿付限定"])

theorem art59_compliant_established_iff (x : Art59Input) :
    art59RiskFundAndInsuranceCompliant.expected x = .established ↔
      x.isSpecialGP = .negated ∨
      (x.isSpecialGP = .established ∧ x.riskFundEstablished = .established ∧
       x.riskFundSeparateAccount = .established ∧ x.professionalInsuranceObtained = .established ∧
       x.fundUsedForPracticeDebt = .established) := by
  rcases x with ⟨s, f, a, i, u⟩
  cases s <;> cases f <;> cases a <;> cases i <;> cases u <;>
    simp [art59RiskFundAndInsuranceCompliant, LegalModel.literal, fs_if, FactStatus.and]

theorem art59_compliant_negated_iff (x : Art59Input) :
    art59RiskFundAndInsuranceCompliant.expected x = .negated ↔
      x.isSpecialGP = .established ∧
      (x.riskFundEstablished = .negated ∨ x.riskFundSeparateAccount = .negated ∨
       x.professionalInsuranceObtained = .negated ∨ x.fundUsedForPracticeDebt = .negated) := by
  rcases x with ⟨s, f, a, i, u⟩
  cases s <;> cases f <;> cases a <;> cases i <;> cases u <;>
    simp [art59RiskFundAndInsuranceCompliant, LegalModel.literal, fs_if, FactStatus.and]

end CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.AdmissionExitAndSpecialGP
