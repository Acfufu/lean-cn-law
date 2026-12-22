import CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-!
# 《中华人民共和国合伙企业法》第五章法律责任与第六章附则
（第 93–108 条，共 16 条；第 109 条施行日期位于 `Editions.lean`）

法源：《中华人民共和国合伙企业法》（2006 年修订，2007-06-01 施行，`cn_03_012`）。
官方公开文本：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html

核心建模要点：
1. 全部行政罚款幅度以人民币整数“分”精确表达（第 93、94、95 条），全称证明第 93 条两档罚款
   在 50,000 元（`5_000_000` 分）分界点严格连续无断崖且严格单调递增；
2. 精确区分第 95 条第 2 款“先责令限期登记、仅逾期不登记方罚款”的两步处罚门槛，以及第 96、99、101 条
   “利益/收益归入退还（不以损害为要件）”与“损害赔偿责任（须致损）”之双轨解耦；
3. 精确刻画第 103 条第 2 款仲裁与诉讼互斥排他路由机制；
4. 第 106 条民事赔偿优先于行政罚款/刑事罚金清偿采用整数“分”瀑布模型，全称证明清偿守恒、
   民事优先单调性与双项足额清偿充要条件。
-/

namespace CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.LiabilityAndSupplementary
open CnLaw CnLaw.Organization
open CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-- 行政罚款法定区间（单位：人民币分）。 -/
@[legal_model]
structure FineRangeFen where
  minFen : Nat
  maxFen : Nat
  deriving DecidableEq, Repr

/-! ## 第 93 条 · 欺骗手段取得合伙企业登记两档罚款与撤销登记 -/

@[legal_source]
def art93Source : LawSource.SourceText :=
  family.source .v2006 93 "1" "违反本法规定，提交虚假文件或者采取其他欺骗手段，取得合伙企业登记的，由企业登记机关责令改正，处以五千元以上五万元以下的罚款；情节严重的，撤销企业登记，并处以五万元以上二十万元以下的罚款。"

@[legal_model]
structure Art93Outcome where
  violationEstablished : FactStatus
  orderRectification : FactStatus
  revokeRegistration : FactStatus
  fineRange? : Option FineRangeFen
  deriving DecidableEq, Repr

/-- 第 93 条欺骗登记两档行政处罚（金额单位：人民币分）：
- 一般情节：责令改正 + 罚款 `[500_000, 5_000_000]` 分（5,000 元至 5 万元）；
- 情节严重：撤销企业登记 + 罚款 `[5_000_000, 20_000_000]` 分（5 万元至 20 万元）；
- 违法成立但情节是否严重未核清时，不擅自指定罚款档位（`fineRange? = none`）。 -/
@[legal_model]
def art93FraudulentRegistrationPenalty :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Art93Outcome) :=
  LegalModel.literal art93Source
    "提交虚假文件或采取其他欺骗手段取得合伙企业登记的，一般情节责令改正并处 5,000–50,000 元罚款；情节严重的撤销登记并处 50,000–200,000 元罚款。"
    "两档罚款在 50,000 元处连续衔接，无断崖或倒挂。"
    (fun falseDocs otherDeception obtainedRegistration seriousCircumstances =>
      let viol := (falseDocs.or otherDeception).and obtainedRegistration
      let orderRect := viol.and seriousCircumstances.not
      let revoke := viol.and seriousCircumstances
      let range? := match viol, seriousCircumstances with
        | .established, .negated => some ⟨500_000, 5_000_000⟩
        | .established, .established => some ⟨5_000_000, 20_000_000⟩
        | _, _ => none
      ⟨viol, orderRect, revoke, range?⟩)
    (externalFacts := ["是否提交虚假文件", "是否采取其他欺骗手段", "是否已取得合伙企业登记", "是否属于情节严重"])

theorem art93_full_iff (f d r s : FactStatus) :
    let res := art93FraudulentRegistrationPenalty.expected f d r s
    (res.violationEstablished = .established ↔
      (f = .established ∨ d = .established) ∧ r = .established) ∧
    (res.violationEstablished = .negated ↔
      (f = .negated ∧ d = .negated) ∨ r = .negated) ∧
    (res.orderRectification = .established ↔
      res.violationEstablished = .established ∧ s = .negated) ∧
    (res.orderRectification = .negated ↔
      res.violationEstablished = .negated ∨ s = .established) ∧
    (res.revokeRegistration = .established ↔
      res.violationEstablished = .established ∧ s = .established) ∧
    (res.revokeRegistration = .negated ↔
      res.violationEstablished = .negated ∨ s = .negated) ∧
    (res.fineRange? = some ⟨500_000, 5_000_000⟩ ↔
      res.violationEstablished = .established ∧ s = .negated) ∧
    (res.fineRange? = some ⟨5_000_000, 20_000_000⟩ ↔
      res.violationEstablished = .established ∧ s = .established) := by
  cases f <;> cases d <;> cases r <;> cases s <;>
    simp [art93FraudulentRegistrationPenalty, LegalModel.literal, FactStatus.or, FactStatus.and, FactStatus.not]

/-- 证明第 93 条两档罚款在 50,000 元（5,000,000 分）处连续衔接且严格单调递增，无断崖与倒挂。 -/
theorem art93_fine_tiers_continuous_and_monotone :
    let ord := (art93FraudulentRegistrationPenalty.expected .established .negated .established .negated).fineRange?
    let sev := (art93FraudulentRegistrationPenalty.expected .established .negated .established .established).fineRange?
    ∃ o s, ord = some o ∧ sev = some s ∧
      o.minFen < o.maxFen ∧ o.maxFen = s.minFen ∧ s.minFen < s.maxFen := by
  exact ⟨⟨500_000, 5_000_000⟩, ⟨5_000_000, 20_000_000⟩, rfl, rfl, by decide, rfl, by decide⟩

/-! ## 第 94 条 · 未标明合伙企业法定名称字样的行政处罚 -/

@[legal_source]
def art94Source : LawSource.SourceText :=
  family.source .v2006 94 "1" "违反本法规定，合伙企业未在其名称中标明“普通合伙”、“特殊普通合伙”或者“有限合伙”字样的，由企业登记机关责令限期改正，处以二千元以上一万元以下的罚款。"

@[legal_model]
structure Art94Outcome where
  orderRectificationWithinDeadline : FactStatus
  fineRange? : Option FineRangeFen
  deriving DecidableEq, Repr

@[legal_model]
def art94MissingNameDesignationPenalty : LegalModel (FactStatus → Art94Outcome) :=
  LegalModel.literal art94Source
    "合伙企业未按第 15、56 或 62 条在其名称中标明相应法定字样的，责令限期改正并处 2,000 元至 10,000 元罚款（200,000–1,000,000 分）。"
    "是否缺少法定字样可由对应企业类型的第 15、56、62 条规则核验传入。"
    (fun missingRequiredLabel =>
      let range? := match missingRequiredLabel with
        | .established => some ⟨200_000, 1_000_000⟩
        | _ => none
      ⟨missingRequiredLabel, range?⟩)
    (externalFacts := ["企业名称是否未标明与其组织形式对应的法定字样"])

theorem art94_full_iff (m : FactStatus) :
    let res := art94MissingNameDesignationPenalty.expected m
    (res.orderRectificationWithinDeadline = m) ∧
    (res.fineRange? = some ⟨200_000, 1_000_000⟩ ↔ m = .established) ∧
    (res.fineRange? = none ↔ m ≠ .established) := by
  cases m <;> simp [art94MissingNameDesignationPenalty, LegalModel.literal]

/-! ## 第 95 条 · 无照经营罚款、逾期不变更登记两步处罚与执行事务合伙人赔偿责任 -/

@[legal_source]
def art95p1Source : LawSource.SourceText :=
  family.source .v2006 95 "1" "违反本法规定，未领取营业执照，而以合伙企业或者合伙企业分支机构名义从事合伙业务的，由企业登记机关责令停止，处以五千元以上五万元以下的罚款。"

@[legal_source]
def art95p2Source : LawSource.SourceText :=
  family.source .v2006 95 "2" "合伙企业登记事项发生变更时，未依照本法规定办理变更登记的，由企业登记机关责令限期登记；逾期不登记的，处以二千元以上二万元以下的罚款。"

@[legal_source]
def art95p3Source : LawSource.SourceText :=
  family.source .v2006 95 "3" "合伙企业登记事项发生变更，执行合伙事务的合伙人未按期申请办理变更登记的，应当赔偿由此给合伙企业、其他合伙人或者善意第三人造成的损失。"

@[legal_model]
structure Art95Input where
  unlicensedOperationInFirmOrBranchName : FactStatus
  changeOccurredWithoutTimelyRegistration : FactStatus
  overdueAfterRegistrationOrder : FactStatus
  managingPartnerFailedTimelyApplication : FactStatus
  causedLossToFirmPartnerOrBonaFideThirdParty : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art95Outcome where
  orderCessationUnlicensed : FactStatus
  unlicensedFineRange? : Option FineRangeFen
  orderRegistrationWithinDeadline : FactStatus
  overdueChangeFineTriggered : FactStatus
  overdueChangeFineRange? : Option FineRangeFen
  managingPartnerCivilLiable : FactStatus
  deriving DecidableEq, Repr

/-- 第 95 条三款联动责任：
1. 第 1 款：无照以企业或分支机构名义开展业务 → 责令停止 + 罚款 `[500_000, 5_000_000]` 分；
2. 第 2 款（两步门槛）：登记事项变更未办变更登记 → 责令限期登记；仅在“逾期不登记”时方触发罚款 `[200_000, 2_000_000]` 分；
3. 第 3 款：执行事务合伙人未按期申请变更登记致企业、其他合伙人或善意第三人损失 → 民事赔偿责任。 -/
@[legal_model]
def art95LicensingAndChangePenalties : LegalModel (Art95Input → Art95Outcome) :=
  LegalModel.literal art95p1Source
    "无照以企业或分支机构名义开展业务的责令停止并处 5,000–50,000 元罚款；未办变更登记的先责令限期登记，仅逾期不登记方处 2,000–20,000 元罚款；执行事务合伙人未按期申请致损的负民事赔偿责任。"
    "变更登记 15 日法定期限见第 13 条；分支机构领照义务见第 12 条。"
    (fun x =>
      let f1? := match x.unlicensedOperationInFirmOrBranchName with
        | .established => some ⟨500_000, 5_000_000⟩
        | _ => none
      let overdueFine := x.changeOccurredWithoutTimelyRegistration.and x.overdueAfterRegistrationOrder
      let f2? := match overdueFine with
        | .established => some ⟨200_000, 2_000_000⟩
        | _ => none
      let civil := x.changeOccurredWithoutTimelyRegistration.and
        (x.managingPartnerFailedTimelyApplication.and x.causedLossToFirmPartnerOrBonaFideThirdParty)
      ⟨x.unlicensedOperationInFirmOrBranchName, f1?,
       x.changeOccurredWithoutTimelyRegistration, overdueFine, f2?, civil⟩)
    (supporting :=
      [.related art95p2Source "未办变更登记先责令限期登记，逾期不登记方处 2,000–20,000 元罚款",
       .related art95p3Source "执行事务合伙人未按期申请变更登记致损的民事赔偿责任"])
    (externalFacts := ["是否无照以企业或分支机构名义经营", "是否变更未登记及是否逾期不登记", "执行事务合伙人是否未按期申请及是否致损"])

theorem art95_full_iff (x : Art95Input) :
    let res := art95LicensingAndChangePenalties.expected x
    (res.orderCessationUnlicensed = x.unlicensedOperationInFirmOrBranchName) ∧
    (res.unlicensedFineRange? = some ⟨500_000, 5_000_000⟩ ↔
      x.unlicensedOperationInFirmOrBranchName = .established) ∧
    (res.orderRegistrationWithinDeadline = x.changeOccurredWithoutTimelyRegistration) ∧
    (res.overdueChangeFineTriggered = .established ↔
      x.changeOccurredWithoutTimelyRegistration = .established ∧ x.overdueAfterRegistrationOrder = .established) ∧
    (res.overdueChangeFineTriggered = .negated ↔
      x.changeOccurredWithoutTimelyRegistration = .negated ∨ x.overdueAfterRegistrationOrder = .negated) ∧
    (res.overdueChangeFineRange? = some ⟨200_000, 2_000_000⟩ ↔
      x.changeOccurredWithoutTimelyRegistration = .established ∧ x.overdueAfterRegistrationOrder = .established) ∧
    (res.managingPartnerCivilLiable = .established ↔
      x.changeOccurredWithoutTimelyRegistration = .established ∧
      x.managingPartnerFailedTimelyApplication = .established ∧
      x.causedLossToFirmPartnerOrBonaFideThirdParty = .established) ∧
    (res.managingPartnerCivilLiable = .negated ↔
      x.changeOccurredWithoutTimelyRegistration = .negated ∨
      x.managingPartnerFailedTimelyApplication = .negated ∨
      x.causedLossToFirmPartnerOrBonaFideThirdParty = .negated) := by
  dsimp only [art95LicensingAndChangePenalties, LegalModel.literal]
  refine ⟨rfl, ?_, rfl, FactStatus.and_eq_established_iff _ _, fs_and_eq_negated_iff _ _, ?_, ?_, ?_⟩
  · cases x.unlicensedOperationInFirmOrBranchName <;> simp
  · cases x.changeOccurredWithoutTimelyRegistration <;> cases x.overdueAfterRegistrationOrder <;>
      simp [FactStatus.and]
  · simp [FactStatus.and_eq_established_iff]
  · simp [fs_and_eq_negated_iff]

/-- 证明第 95 条第 2 款两步门槛：未逾期不登记时，不得直接处以变更登记罚款。 -/
theorem art95_p2_no_fine_before_overdue (u m l : FactStatus) :
    (art95LicensingAndChangePenalties.expected ⟨u, .established, .negated, m, l⟩).overdueChangeFineRange? =
      none := rfl

/-! ## 第 96 条 · 职务侵占企业利益或财产的退还与赔偿双轨责任 -/

@[legal_source]
def art96Source : LawSource.SourceText :=
  family.source .v2006 96 "1" "合伙人执行合伙事务，或者合伙企业从业人员利用职务上的便利，将应当归合伙企业的利益据为己有的，或者采取其他手段侵占合伙企业财产的，应当将该利益和财产退还合伙企业；给合伙企业或者其他合伙人造成损失的，依法承担赔偿责任。"

@[legal_model]
structure Art96Input where
  isExecutingPartnerOrEmployeeUsingPosition : FactStatus
  appropriatedFirmBenefit : FactStatus
  embezzledFirmPropertyByOtherMeans : FactStatus
  causedLossToFirmOrOtherPartners : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art96Outcome where
  mustReturnBenefitAndProperty : FactStatus
  compensationLiable : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art96MisappropriationLiability : LegalModel (Art96Input → Art96Outcome) :=
  LegalModel.literal art96Source
    "执行事务合伙人或利用职务便利的从业人员据为己有或侵占企业财产的，一律须退还该利益和财产；另造成企业或其他合伙人损失的，依法承担赔偿责任。"
    "构成犯罪的另依第 105 条及《刑法》职务侵占罪追究刑事责任。"
    (fun x =>
      let act := x.isExecutingPartnerOrEmployeeUsingPosition.and
        (x.appropriatedFirmBenefit.or x.embezzledFirmPropertyByOtherMeans)
      ⟨act, act.and x.causedLossToFirmOrOtherPartners⟩)
    (externalFacts := ["是否为执行事务合伙人或利用职务便利的从业人员", "是否据为己有或侵占财产", "是否造成企业或其他合伙人损失"])

theorem art96_full_iff (x : Art96Input) :
    let res := art96MisappropriationLiability.expected x
    (res.mustReturnBenefitAndProperty = .established ↔
      x.isExecutingPartnerOrEmployeeUsingPosition = .established ∧
      (x.appropriatedFirmBenefit = .established ∨ x.embezzledFirmPropertyByOtherMeans = .established)) ∧
    (res.mustReturnBenefitAndProperty = .negated ↔
      x.isExecutingPartnerOrEmployeeUsingPosition = .negated ∨
      (x.appropriatedFirmBenefit = .negated ∧ x.embezzledFirmPropertyByOtherMeans = .negated)) ∧
    (res.compensationLiable = .established ↔
      res.mustReturnBenefitAndProperty = .established ∧ x.causedLossToFirmOrOtherPartners = .established) ∧
    (res.compensationLiable = .negated ↔
      res.mustReturnBenefitAndProperty = .negated ∨ x.causedLossToFirmOrOtherPartners = .negated) := by
  dsimp only [art96MisappropriationLiability, LegalModel.literal]
  refine ⟨?_, ?_, FactStatus.and_eq_established_iff _ _, fs_and_eq_negated_iff _ _⟩
  · rw [FactStatus.and_eq_established_iff, fs_or_eq_established_iff]
  · rw [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第 97 条与第 98 条 · 擅自处理须一致同意事务与无执行权擅自执行事务赔偿责任 -/

@[legal_source]
def art97Source : LawSource.SourceText :=
  family.source .v2006 97 "1" "合伙人对本法规定或者合伙协议约定必须经全体合伙人一致同意始得执行的事务擅自处理，给合伙企业或者其他合伙人造成损失的，依法承担赔偿责任。"

@[legal_model]
def art97UnauthorizedUnanimousMatterLiability :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art97Source
    "合伙人擅自处理依法或依约必须经全体合伙人一致同意的事务并给企业或其他合伙人造成损失的，依法承担赔偿责任。"
    "对善意第三人的外部效力保护另见第 37 条。"
    (fun requiredByLaw requiredByAgreement handledWithoutConsent causedLoss =>
      (requiredByLaw.or requiredByAgreement).and (handledWithoutConsent.and causedLoss))
    (externalFacts := ["该事务是否依法或依约须全体一致同意", "是否未经一致同意擅自处理", "是否造成企业或其他合伙人损失"])

theorem art97_established_iff (rl ra h l : FactStatus) :
    art97UnauthorizedUnanimousMatterLiability.expected rl ra h l = .established ↔
      (rl = .established ∨ ra = .established) ∧ h = .established ∧ l = .established := by
  cases rl <;> cases ra <;> cases h <;> cases l <;> decide

theorem art97_negated_iff (rl ra h l : FactStatus) :
    art97UnauthorizedUnanimousMatterLiability.expected rl ra h l = .negated ↔
      (rl = .negated ∧ ra = .negated) ∨ h = .negated ∨ l = .negated := by
  cases rl <;> cases ra <;> cases h <;> cases l <;> decide

@[legal_source]
def art98Source : LawSource.SourceText :=
  family.source .v2006 98 "1" "不具有事务执行权的合伙人擅自执行合伙事务，给合伙企业或者其他合伙人造成损失的，依法承担赔偿责任。"

@[legal_model]
def art98NonManagingPartnerUnauthorizedLiability :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art98Source
    "不具有事务执行权的合伙人擅自执行合伙事务，造成企业或其他合伙人损失的，依法承担赔偿责任。"
    "是否具有事务执行权依第 27 条与第 68 条核定。"
    (fun lacksExecutionAuthority actedWithoutAuthority causedLoss =>
      lacksExecutionAuthority.and (actedWithoutAuthority.and causedLoss))
    (externalFacts := ["该合伙人是否不具有事务执行权", "是否擅自执行合伙事务", "是否造成企业或其他合伙人损失"])

theorem art98_established_iff (a b c : FactStatus) :
    art98NonManagingPartnerUnauthorizedLiability.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established := by
  cases a <;> cases b <;> cases c <;> decide

theorem art98_negated_iff (a b c : FactStatus) :
    art98NonManagingPartnerUnauthorizedLiability.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## 第 99 条 · 违规竞业或自我交易的收益归入权与损害赔偿解耦 -/

@[legal_source]
def art99Source : LawSource.SourceText :=
  family.source .v2006 99 "1" "合伙人违反本法规定或者合伙协议的约定，从事与本合伙企业相竞争的业务或者与本合伙企业进行交易的，该收益归合伙企业所有；给合伙企业或者其他合伙人造成损失的，依法承担赔偿责任。"

@[legal_model]
structure Art99Input where
  violatedLawOrAgreement : FactStatus
  engagedInCompetingBusiness : FactStatus
  transactedWithEnterprise : FactStatus
  causedLossToFirmOrOtherPartners : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art99Outcome where
  proceedsBelongToEnterprise : FactStatus
  compensationLiable : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art99CompetitionAndSelfDealingLiability : LegalModel (Art99Input → Art99Outcome) :=
  LegalModel.literal art99Source
    "合伙人违法或违约从事竞争业务或自我交易的，所得收益一律归合伙企业所有（不以企业受损为前提）；另给企业或其他合伙人造成损失的，依法承担赔偿责任。"
    "普通合伙人竞业与自我交易实体边界见第 32 条，有限合伙人另约例外见第 70、71 条。"
    (fun x =>
      let breach := x.violatedLawOrAgreement.and
        (x.engagedInCompetingBusiness.or x.transactedWithEnterprise)
      ⟨breach, breach.and x.causedLossToFirmOrOtherPartners⟩)
    (externalFacts := ["是否违反本法规定或协议约定", "是否从事竞争业务或与本企业交易", "是否给企业或其他合伙人造成损失"])

theorem art99_full_iff (x : Art99Input) :
    let res := art99CompetitionAndSelfDealingLiability.expected x
    (res.proceedsBelongToEnterprise = .established ↔
      x.violatedLawOrAgreement = .established ∧
      (x.engagedInCompetingBusiness = .established ∨ x.transactedWithEnterprise = .established)) ∧
    (res.proceedsBelongToEnterprise = .negated ↔
      x.violatedLawOrAgreement = .negated ∨
      (x.engagedInCompetingBusiness = .negated ∧ x.transactedWithEnterprise = .negated)) ∧
    (res.compensationLiable = .established ↔
      res.proceedsBelongToEnterprise = .established ∧ x.causedLossToFirmOrOtherPartners = .established) ∧
    (res.compensationLiable = .negated ↔
      res.proceedsBelongToEnterprise = .negated ∨ x.causedLossToFirmOrOtherPartners = .negated) := by
  dsimp only [art99CompetitionAndSelfDealingLiability, LegalModel.literal]
  refine ⟨?_, ?_, FactStatus.and_eq_established_iff _ _, fs_and_eq_negated_iff _ _⟩
  · rw [FactStatus.and_eq_established_iff, fs_or_eq_established_iff]
  · rw [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 证明第 99 条收益归入权独立于损害结果：即使未造成企业损失，违规竞业/交易收益仍归企业所有。 -/
theorem art99_disgorgement_without_loss :
    art99CompetitionAndSelfDealingLiability.expected ⟨.established, .established, .negated, .negated⟩ =
      ⟨.established, .negated⟩ := rfl

/-! ## 第 100、101、102 条 · 清算人三类违法行为责任 -/

@[legal_source]
def art100Source : LawSource.SourceText :=
  family.source .v2006 100 "1" "清算人未依照本法规定向企业登记机关报送清算报告，或者报送清算报告隐瞒重要事实，或者有重大遗漏的，由企业登记机关责令改正。由此产生的费用和损失，由清算人承担和赔偿。"

@[legal_model]
structure Art100Outcome where
  orderRectification : FactStatus
  liquidatorBearsExpensesAndLoss : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art100LiquidatorReportViolation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Art100Outcome) :=
  LegalModel.literal art100Source
    "清算人未依法报送清算报告、隐瞒重要事实或有重大遗漏的，责令改正；由此产生费用和损失的由清算人承担和赔偿。"
    "清算报告 15 日报送要求见第 90 条。"
    (fun failedToSubmitReport concealedMaterialFacts materialOmissions causedExpensesOrLoss =>
      let viol := failedToSubmitReport.or (concealedMaterialFacts.or materialOmissions)
      ⟨viol, viol.and causedExpensesOrLoss⟩)
    (externalFacts := ["是否未依法报送清算报告", "是否隐瞒重要事实或有重大遗漏", "是否由此产生费用或损失"])

theorem art100_full_iff (f c o l : FactStatus) :
    let res := art100LiquidatorReportViolation.expected f c o l
    (res.orderRectification = .established ↔
      f = .established ∨ c = .established ∨ o = .established) ∧
    (res.orderRectification = .negated ↔
      f = .negated ∧ c = .negated ∧ o = .negated) ∧
    (res.liquidatorBearsExpensesAndLoss = .established ↔
      res.orderRectification = .established ∧ l = .established) ∧
    (res.liquidatorBearsExpensesAndLoss = .negated ↔
      res.orderRectification = .negated ∨ l = .negated) := by
  dsimp only [art100LiquidatorReportViolation, LegalModel.literal]
  refine ⟨?_, ?_, FactStatus.and_eq_established_iff _ _, fs_and_eq_negated_iff _ _⟩
  · simp [fs_or_eq_established_iff]
  · simp [FactStatus.or_eq_negated_iff]

@[legal_source]
def art101Source : LawSource.SourceText :=
  family.source .v2006 101 "1" "清算人执行清算事务，牟取非法收入或者侵占合伙企业财产的，应当将该收入和侵占的财产退还合伙企业；给合伙企业或者其他合伙人造成损失的，依法承担赔偿责任。"

@[legal_model]
structure Art101Outcome where
  mustReturnIncomeAndProperty : FactStatus
  compensationLiable : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art101LiquidatorEmbezzlement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Art101Outcome) :=
  LegalModel.literal art101Source
    "清算人执行清算事务中牟取非法收入或侵占合伙企业财产的，须退还收入和财产；造成企业或其他合伙人损失的依法承担赔偿责任。"
    "构成犯罪的另依第 105 条追究刑事责任。"
    (fun actingInLiquidation soughtIllicitIncome embezzledProperty causedLoss =>
      let act := actingInLiquidation.and (soughtIllicitIncome.or embezzledProperty)
      ⟨act, act.and causedLoss⟩)
    (externalFacts := ["是否属清算人执行清算事务", "是否牟取非法收入或侵占财产", "是否造成企业或其他合伙人损失"])

theorem art101_full_iff (a i e l : FactStatus) :
    let res := art101LiquidatorEmbezzlement.expected a i e l
    (res.mustReturnIncomeAndProperty = .established ↔
      a = .established ∧ (i = .established ∨ e = .established)) ∧
    (res.mustReturnIncomeAndProperty = .negated ↔
      a = .negated ∨ (i = .negated ∧ e = .negated)) ∧
    (res.compensationLiable = .established ↔
      res.mustReturnIncomeAndProperty = .established ∧ l = .established) ∧
    (res.compensationLiable = .negated ↔
      res.mustReturnIncomeAndProperty = .negated ∨ l = .negated) := by
  dsimp only [art101LiquidatorEmbezzlement, LegalModel.literal]
  refine ⟨?_, ?_, FactStatus.and_eq_established_iff _ _, fs_and_eq_negated_iff _ _⟩
  · rw [FactStatus.and_eq_established_iff, fs_or_eq_established_iff]
  · rw [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff]

@[legal_source]
def art102Source : LawSource.SourceText :=
  family.source .v2006 102 "1" "清算人违反本法规定，隐匿、转移合伙企业财产，对资产负债表或者财产清单作虚假记载，或者在未清偿债务前分配财产，损害债权人利益的，依法承担赔偿责任。"

@[legal_model]
def art102LiquidatorCreditorHarmLiability :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art102Source
    "清算人隐匿转移企业财产、虚假记载资产负债表/财产清单或在未清偿债务前分配财产，并损害债权人利益的，依法承担赔偿责任。"
    "债务清偿法定顺位见第 89 条。"
    (fun hidOrTransferredAssets falsifiedFinancialStatements distributedBeforeDebtPaid harmedCreditors =>
      (hidOrTransferredAssets.or (falsifiedFinancialStatements.or distributedBeforeDebtPaid)).and harmedCreditors)
    (externalFacts := ["是否隐匿转移财产、虚假记载报表清单或未偿债先分配", "是否损害债权人利益"])

theorem art102_established_iff (h f d c : FactStatus) :
    art102LiquidatorCreditorHarmLiability.expected h f d c = .established ↔
      (h = .established ∨ f = .established ∨ d = .established) ∧ c = .established := by
  dsimp only [art102LiquidatorCreditorHarmLiability, LegalModel.literal]
  rw [FactStatus.and_eq_established_iff, fs_or_eq_established_iff, fs_or_eq_established_iff]

theorem art102_negated_iff (h f d c : FactStatus) :
    art102LiquidatorCreditorHarmLiability.expected h f d c = .negated ↔
      (h = .negated ∧ f = .negated ∧ d = .negated) ∨ c = .negated := by
  dsimp only [art102LiquidatorCreditorHarmLiability, LegalModel.literal]
  rw [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第 103 条 · 违反合伙协议违约责任与争议解决（协商调解 / 仲裁 / 诉讼互斥路由） -/

@[legal_source]
def art103p1Source : LawSource.SourceText :=
  family.source .v2006 103 "1" "合伙人违反合伙协议的，应当依法承担违约责任。"

@[legal_source]
def art103p2Source : LawSource.SourceText :=
  family.source .v2006 103 "2" "合伙人履行合伙协议发生争议的，合伙人可以通过协商或者调解解决。不愿通过协商、调解解决或者协商、调解不成的，可以按照合伙协议约定的仲裁条款或者事后达成的书面仲裁协议，向仲裁机构申请仲裁。合伙协议中未订立仲裁条款，事后又没有达成书面仲裁协议的，可以向人民法院起诉。"

@[legal_model]
structure Art103Input where
  breachedAgreement : FactStatus
  disputeOccurred : FactStatus
  unwillingOrFailedNegotiationMediation : FactStatus
  hasAgreementArbitrationClause : FactStatus
  hasPostDisputeWrittenArbitration : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art103Outcome where
  breachLiabilityTriggered : FactStatus
  arbitrationRouteAvailable : FactStatus
  courtLitigationRouteAvailable : FactStatus
  deriving DecidableEq, Repr

/-- 第 103 条违约责任与争议解决路由：
- 只要合伙协议有有效仲裁条款或事后达成书面仲裁协议，即走仲裁途径而排除人民法院直接起诉；
- 仅当确认既无协议仲裁条款又无事后书面仲裁协议时，始得向人民法院起诉。 -/
@[legal_model]
def art103BreachAndDisputeResolution : LegalModel (Art103Input → Art103Outcome) :=
  LegalModel.literal art103p1Source
    "合伙人违约应依法承担违约责任；履行争议在协商调解不成或不愿协商调解时，有协议仲裁条款或事后书面仲裁协议的申请仲裁，均无书面仲裁依据的方可向人民法院起诉。"
    "仲裁协议效力瑕疵（如约定不明致无效）另依《仲裁法》外部核定后再输入。"
    (fun x =>
      let hasArb := x.hasAgreementArbitrationClause.or x.hasPostDisputeWrittenArbitration
      let stage2 := x.disputeOccurred.and x.unwillingOrFailedNegotiationMediation
      ⟨x.breachedAgreement, stage2.and hasArb, stage2.and hasArb.not⟩)
    (supporting := [.related art103p2Source "协商调解、仲裁与诉讼三级争议解决路由及仲裁排他性"])
    (externalFacts := ["是否违反合伙协议", "是否发生履行争议及协商调解是否不成/不愿", "是否存在协议仲裁条款或事后书面仲裁协议"])

theorem art103_full_iff (x : Art103Input) :
    let res := art103BreachAndDisputeResolution.expected x
    (res.breachLiabilityTriggered = x.breachedAgreement) ∧
    (res.arbitrationRouteAvailable = .established ↔
      x.disputeOccurred = .established ∧ x.unwillingOrFailedNegotiationMediation = .established ∧
      (x.hasAgreementArbitrationClause = .established ∨ x.hasPostDisputeWrittenArbitration = .established)) ∧
    (res.arbitrationRouteAvailable = .negated ↔
      x.disputeOccurred = .negated ∨ x.unwillingOrFailedNegotiationMediation = .negated ∨
      (x.hasAgreementArbitrationClause = .negated ∧ x.hasPostDisputeWrittenArbitration = .negated)) ∧
    (res.courtLitigationRouteAvailable = .established ↔
      x.disputeOccurred = .established ∧ x.unwillingOrFailedNegotiationMediation = .established ∧
      x.hasAgreementArbitrationClause = .negated ∧ x.hasPostDisputeWrittenArbitration = .negated) ∧
    (res.courtLitigationRouteAvailable = .negated ↔
      x.disputeOccurred = .negated ∨ x.unwillingOrFailedNegotiationMediation = .negated ∨
      x.hasAgreementArbitrationClause = .established ∨ x.hasPostDisputeWrittenArbitration = .established) := by
  dsimp only [art103BreachAndDisputeResolution, LegalModel.literal]
  refine ⟨rfl, ?_, ?_, ?_, ?_⟩
  · simp [FactStatus.and_eq_established_iff, fs_or_eq_established_iff, and_assoc]
  · simp [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff, or_assoc]
  · simp [FactStatus.and_eq_established_iff, fs_not_eq_established_iff, FactStatus.or_eq_negated_iff, and_assoc]
  · simp [fs_and_eq_negated_iff, fs_not_eq_negated_iff, fs_or_eq_established_iff, or_assoc]

/-- 证明仲裁与法院诉讼严格互斥：不可能在同一输入下同时成立。 -/
theorem art103_arbitration_and_litigation_mutually_exclusive (x : Art103Input) :
    ¬ ((art103BreachAndDisputeResolution.expected x).arbitrationRouteAvailable = .established ∧
       (art103BreachAndDisputeResolution.expected x).courtLitigationRouteAvailable = .established) := by
  intro h
  have h1 := ((art103_full_iff x).2.1).mp h.1
  have h2 := ((art103_full_iff x).2.2.2.1).mp h.2
  rcases h1.2.2 with ha | hb
  · rw [h2.2.2.1] at ha; cases ha
  · rw [h2.2.2.2] at hb; cases hb

/-! ## 第 104 条与第 105 条 · 行政人员政务处分与刑事责任衔接 -/

@[legal_source]
def art104Source : LawSource.SourceText :=
  family.source .v2006 104 "1" "有关行政管理机关的工作人员违反本法规定，滥用职权、徇私舞弊、收受贿赂、侵害合伙企业合法权益的，依法给予行政处分。"

@[legal_model]
def art104AdminStaffSanction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art104Source
    "有关行政管理机关工作人员违反本法规定，实施滥用职权、徇私舞弊、收受贿赂或侵害合伙企业合法权益之一的，依法给予行政处分。"
    "现行法下行政处分衔接《公职人员政务处分法》；构成犯罪的另依第 105 条追究刑事责任。"
    (fun isAdminStaff abusedPower favoritismOrFraud acceptedBribe infringedEnterpriseRights =>
      isAdminStaff.and
        (abusedPower.or (favoritismOrFraud.or (acceptedBribe.or infringedEnterpriseRights))))
    (externalFacts := ["是否为有关行政管理机关工作人员", "是否实施滥用职权、徇私舞弊、收受贿赂或侵害合伙企业合法权益行为"])

theorem art104_established_iff (s a f b i : FactStatus) :
    art104AdminStaffSanction.expected s a f b i = .established ↔
      s = .established ∧
      (a = .established ∨ f = .established ∨ b = .established ∨ i = .established) := by
  dsimp only [art104AdminStaffSanction, LegalModel.literal]
  simp [FactStatus.and_eq_established_iff, fs_or_eq_established_iff]

theorem art104_negated_iff (s a f b i : FactStatus) :
    art104AdminStaffSanction.expected s a f b i = .negated ↔
      s = .negated ∨
      (a = .negated ∧ f = .negated ∧ b = .negated ∧ i = .negated) := by
  dsimp only [art104AdminStaffSanction, LegalModel.literal]
  simp [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff]

@[legal_source]
def art105Source : LawSource.SourceText :=
  family.source .v2006 105 "1" "违反本法规定，构成犯罪的，依法追究刑事责任。"

@[legal_model]
def art105CriminalLiabilityBridge : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art105Source
    "违反本法规定且构成犯罪的，依法追究刑事责任。"
    "具体罪名构成要件与量刑另依《刑法》核定。"
    (fun violatedThisLaw constitutesCrime => violatedThisLaw.and constitutesCrime)
    (externalFacts := ["是否违反本法规定", "是否依法构成犯罪"])

theorem art105_established_iff (v c : FactStatus) :
    art105CriminalLiabilityBridge.expected v c = .established ↔
      v = .established ∧ c = .established := by
  cases v <;> cases c <;> decide

theorem art105_negated_iff (v c : FactStatus) :
    art105CriminalLiabilityBridge.expected v c = .negated ↔
      v = .negated ∨ c = .negated := by
  cases v <;> cases c <;> decide

/-! ## 第 106 条 · 民事赔偿优先于罚款与罚金清偿原则（整数分瀑布守恒） -/

@[legal_source]
def art106Source : LawSource.SourceText :=
  family.source .v2006 106 "1" "违反本法规定，应当承担民事赔偿责任和缴纳罚款、罚金，其财产不足以同时支付的，先承担民事赔偿责任。"

@[legal_model]
structure Art106AllocationResult where
  civilPaidFen : Nat
  fineAndForfeiturePaidFen : Nat
  civilUnpaidFen : Nat
  fineUnpaidFen : Nat
  insufficientForBoth : Bool
  deriving DecidableEq, Repr

/-- 第 106 条民事优先清偿分配（全部金额单位：人民币分）：
- 先以责任人可供执行财产 `assetsFen` 清偿民事赔偿 `civilDamagesFen`：`civilPaid = min assetsFen civilDamagesFen`；
- 仅在民事赔偿全额受偿后的余款 `assetsFen - civilPaid` 中清偿罚款/罚金 `fineFen`；
- 财产不足以同时支付（`assetsFen < civilDamagesFen + fineFen`）时严格保障民事赔偿优先。 -/
@[legal_model]
def art106CivilPriorityAllocation : LegalModel (Nat → Nat → Nat → Art106AllocationResult) :=
  LegalModel.literal art106Source
    "责任人同时负有民事赔偿与行政罚款/刑事罚金义务且财产不足以同时支付时，先以全部可供执行财产清偿民事赔偿，有余额方缴纳罚款、罚金。"
    "本模型以精确整数分刻画优先顺位，不涉及多个民事债权人内部按比例分配细节。"
    (fun assetsFen civilDamagesFen fineFen =>
      let civilPaid := min assetsFen civilDamagesFen
      let rem := assetsFen - civilPaid
      let finePaid := min rem fineFen
      ⟨civilPaid, finePaid, civilDamagesFen - civilPaid, fineFen - finePaid,
       decide (assetsFen < civilDamagesFen + fineFen)⟩)
    (externalFacts := ["责任人可供执行财产总额（分）", "应承担民事赔偿额（分）", "应缴纳罚款及罚金总额（分）"])

/-- 全称证明第 106 条民事优先分配满足总额守恒、严格民事优先单调性及双项足额清偿充要条件。 -/
theorem art106_civil_priority_conservation_and_order (assets civil fine : Nat) :
    let r := art106CivilPriorityAllocation.expected assets civil fine
    r.civilPaidFen + r.fineAndForfeiturePaidFen = min assets (civil + fine) ∧
    r.civilPaidFen + r.civilUnpaidFen = civil ∧
    r.fineAndForfeiturePaidFen + r.fineUnpaidFen = fine ∧
    (0 < r.fineAndForfeiturePaidFen → r.civilPaidFen = civil) ∧
    (r.insufficientForBoth = true ↔ assets < civil + fine) ∧
    (r.civilUnpaidFen = 0 ∧ r.fineUnpaidFen = 0 ↔ civil + fine ≤ assets) := by
  dsimp only [art106CivilPriorityAllocation, LegalModel.literal]
  refine ⟨by omega, by omega, by omega, by omega, by simp, by omega⟩

/-! ## 第 107 条与第 108 条 · 非企业专业服务机构参照适用与外国主体来华设伙国务院授权 -/

@[legal_source]
def art107Source : LawSource.SourceText :=
  family.source .v2006 107 "1" "非企业专业服务机构依据有关法律采取合伙制的，其合伙人承担责任的形式可以适用本法关于特殊的普通合伙企业合伙人承担责任的规定。"

@[legal_model]
def art107NonEnterpriseSpecialGPAnalogy :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art107Source
    "非企业专业服务机构（如律师事务所、会计师事务所等）依据有关法律采取合伙制的，其合伙人责任形式可以参照适用本法第二章第六节特殊普通合伙责任规则。"
    "具体是否采特殊普通合伙形式仍须满足《律师法》《注册会计师法》等单行法条件。"
    (fun isNonEnterpriseProServiceOrg adoptsPartnershipByLaw satisfiesRelevantLaw =>
      isNonEnterpriseProServiceOrg.and (adoptsPartnershipByLaw.and satisfiesRelevantLaw))
    (externalFacts := ["是否为非企业专业服务机构", "是否依据有关法律采取合伙制", "是否符合相关单行法条件"])

theorem art107_established_iff (a b c : FactStatus) :
    art107NonEnterpriseSpecialGPAnalogy.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established := by
  cases a <;> cases b <;> cases c <;> decide

theorem art107_negated_iff (a b c : FactStatus) :
    art107NonEnterpriseSpecialGPAnalogy.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_source]
def art108Source : LawSource.SourceText :=
  family.source .v2006 108 "1" "外国企业或者个人在中国境内设立合伙企业的管理办法由国务院规定。"

@[legal_model]
def art108ForeignPartnershipDelegation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art108Source
    "外国企业或个人在中国境内设立合伙企业，须适用并符合国务院制定的专项管理办法（配套行政法规《外国企业或者个人在中国境内设立合伙企业管理办法》，2010-03-01 施行）。"
    "外商投资准入负面清单及登记程序变化另依《外商投资法》及配套行政法规核定。"
    (fun hasForeignEnterpriseOrIndividual inChina conformsStateCouncilRules =>
      fs_if (hasForeignEnterpriseOrIndividual.and inChina) conformsStateCouncilRules .established)
    (externalFacts := ["设立主体是否含外国企业或个人", "是否在中国境内设立", "是否符合国务院专项管理办法"])

theorem art108_established_iff (f c r : FactStatus) :
    art108ForeignPartnershipDelegation.expected f c r = .established ↔
      (f = .established ∧ c = .established ∧ r = .established) ∨
      f = .negated ∨ c = .negated := by
  cases f <;> cases c <;> cases r <;> decide

theorem art108_negated_iff (f c r : FactStatus) :
    art108ForeignPartnershipDelegation.expected f c r = .negated ↔
      f = .established ∧ c = .established ∧ r = .negated := by
  cases f <;> cases c <;> cases r <;> decide

end CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.LiabilityAndSupplementary
