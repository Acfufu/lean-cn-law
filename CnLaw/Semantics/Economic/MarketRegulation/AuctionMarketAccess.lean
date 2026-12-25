import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》市场准入与主体资格

2015 年 4 月 24 日第二次修正，原文取自 `corpus/auction_law.md`。
覆盖第 2、3、10 至 16、25、32、38、67 条：适用范围、拍卖定义、拍卖人与拍卖师
的许可条件及资金门槛、委托人/竞买人/买受人的身份判断、外国人参加拍卖的适用。

与 `AuctionCommission`（第 9、56、57、66 条）互补，不重复其判断。
零 `sorry`、`admit`、`native_decide`、自定义 `axiom`；公理仅标准逻辑公理。
-/

namespace CnLaw.Semantics.AuctionMarketAccess

open CnLaw
open CnLaw.LegalModel
open CnLaw.LawSource
open CnLaw.Organization

/-! ## 法源 -/

@[legal_source] def art2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 2, "1"⟩
  quotation := "本法适用于中华人民共和国境内拍卖企业进行的拍卖活动。"

@[legal_source] def art3Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 3, "1"⟩
  quotation := "拍卖是指以公开竞价的形式，将特定物品或者财产权利转让给最高应价者的买卖方式。"

@[legal_source] def art10Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 10, "1"⟩
  quotation := "拍卖人是指依照本法和《中华人民共和国公司法》设立的从事拍卖活动的企业法人。"

@[legal_source] def art11Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 11, "1"⟩
  quotation := "企业取得从事拍卖业务的许可必须经所在地的省、自治区、直辖市人民政府负责管理拍卖业的部门审核批准。拍卖企业可以在设区的市设立。"

@[legal_source] def art12Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 12, "1"⟩
  quotation := "企业申请取得从事拍卖业务的许可，应当具备下列条件:\n（一）有一百万元人民币以上的注册资本；\n（二）有自己的名称、组织机构、住所和章程；\n（三）有与从事拍卖业务相适应的拍卖师和其他工作人员；\n（四）有符合本法和其他有关法律规定的拍卖业务规则；\n（五）符合国务院有关拍卖业发展的规定；\n（六）法律、行政法规规定的其他条件。"

@[legal_source] def art13Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 13, "1"⟩
  quotation := "拍卖企业经营文物拍卖的，应当有一千万元人民币以上的注册资本，有具有文物拍卖专业知识的人员。"

@[legal_source] def art14Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 14, "1"⟩
  quotation := "拍卖活动应当由拍卖师主持。"

@[legal_source] def art15p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 15, "1"⟩
  quotation := "拍卖师应当具备下列条件:\n（一）具有高等院校专科以上学历和拍卖专业知识；\n（二）在拍卖企业工作两年以上；\n（三）品行良好。"

@[legal_source] def art15p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 15, "2"⟩
  quotation := "被开除公职或者吊销拍卖师资格证书未满五年的，或者因故意犯罪受过刑事处罚的，不得担任拍卖师。"

@[legal_source] def art16Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 16, "1"⟩
  quotation := "拍卖师资格考核，由拍卖行业协会统一组织。经考核合格的，由拍卖行业协会发给拍卖师资格证书。"

@[legal_source] def art25Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 25, "1"⟩
  quotation := "委托人是指委托拍卖人拍卖物品或者财产权利的公民、法人或者其他组织。"

@[legal_source] def art32Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 32, "1"⟩
  quotation := "竞买人是指参加竞购拍卖标的的公民、法人或者其他组织。"

@[legal_source] def art38Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 38, "1"⟩
  quotation := "买受人是指以最高应价购得拍卖标的的竞买人。"

@[legal_source] def art67Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 67, "1"⟩
  quotation := "外国人、外国企业和组织在中华人民共和国境内委托拍卖或者参加竞买的，适用本法。"

/-! ## 第 2 条 适用范围 -/

/-- 地域与主体两项同时成立时，才落入本法适用范围。 -/
@[legal_model] def withinScope (territory auctionEnterprise : FactStatus) : FactStatus :=
  territory.and auctionEnterprise

theorem withinScope_iff (t e : FactStatus) :
    withinScope t e = .established ↔ t = .established ∧ e = .established :=
  FactStatus.and_eq_established_iff t e

theorem outside_territory_not_in_scope (e : FactStatus) :
    withinScope .negated e = .negated := by
  cases e <;> rfl

theorem no_auction_enterprise_not_in_scope (t : FactStatus) :
    withinScope t .negated = .negated := by
  cases t <;> rfl

/-! ## 第 3 条 拍卖的定义 -/

/-- 公开竞价与转让给最高应价者两项同时成立，才构成第三条的拍卖。 -/
@[legal_model] def auctionForm (publicBidding transferToHighest : FactStatus) : FactStatus :=
  publicBidding.and transferToHighest

theorem auctionForm_iff (p h : FactStatus) :
    auctionForm p h = .established ↔ p = .established ∧ h = .established :=
  FactStatus.and_eq_established_iff p h

theorem secret_bid_not_auction (h : FactStatus) :
    auctionForm .negated h = .negated := by
  cases h <;> rfl

theorem not_to_highest_bidder_not_auction (p : FactStatus) :
    auctionForm p .negated = .negated := by
  cases p <;> rfl

/-! ## 第 10 条 拍卖人的定义 -/

/-- 企业法人与依公司法设立两项同时成立，才具备第十条拍卖人形态。 -/
@[legal_model] def auctioneerStatus (enterpriseLegalPerson companyLawOrganized : FactStatus) :
    FactStatus :=
  enterpriseLegalPerson.and companyLawOrganized

theorem auctioneerStatus_iff (e c : FactStatus) :
    auctioneerStatus e c = .established ↔ e = .established ∧ c = .established :=
  FactStatus.and_eq_established_iff e c

theorem not_enterprise_legal_person_not_auctioneer (c : FactStatus) :
    auctioneerStatus .negated c = .negated := by
  cases c <;> rfl

/-! ## 第 11 条 拍卖业务许可 -/

/-- 省级主管部门审核批准与法定条件同时具备，才允许从事拍卖业务。 -/
@[legal_model] def auctionBusinessPermitted (provincialApproval conditions : FactStatus) :
    FactStatus :=
  provincialApproval.and conditions

theorem permitted_iff (a c : FactStatus) :
    auctionBusinessPermitted a c = .established ↔
      a = .established ∧ c = .established :=
  FactStatus.and_eq_established_iff a c

theorem unapproved_business_negated (c : FactStatus) :
    auctionBusinessPermitted .negated c = .negated := by
  cases c <;> rfl

theorem conditions_failed_negated (a : FactStatus) :
    auctionBusinessPermitted a .negated = .negated := by
  cases a <;> rfl

/-! ## 第 12 条 许可条件与一百万元注册资本 -/

@[legal_model] structure LicenseFacts where
  capital : Nat
  nameOrgDomicileRules : FactStatus
  auctioneerStaff : FactStatus
  businessRules : FactStatus
  developmentPlan : FactStatus
  otherConditions : FactStatus

/-- 一般拍卖企业注册资本下限为一百万元，含本数。 -/
@[legal_model] def capitalMet (capital : Nat) : FactStatus :=
  if 1000000 ≤ capital then .established else .negated

theorem capitalMet_iff (c : Nat) :
    capitalMet c = .established ↔ 1000000 ≤ c := by
  unfold capitalMet
  by_cases h : 1000000 ≤ c <;> simp [h]

/-- 第 12 条六项条件的合并判断。 -/
@[legal_model] def licenseConditions (f : LicenseFacts) : FactStatus :=
  (capitalMet f.capital).and
    (f.nameOrgDomicileRules.and (f.auctioneerStaff.and (f.businessRules.and
      (f.developmentPlan.and f.otherConditions))))

theorem licenseConditions_iff (f : LicenseFacts) :
    licenseConditions f = .established ↔
      1000000 ≤ f.capital ∧ f.nameOrgDomicileRules = .established ∧
      f.auctioneerStaff = .established ∧ f.businessRules = .established ∧
      f.developmentPlan = .established ∧ f.otherConditions = .established := by
  simp [licenseConditions, FactStatus.and_eq_established_iff, capitalMet_iff]

theorem under_capital_fails (f : LicenseFacts) (h : f.capital < 1000000) :
    licenseConditions f = .negated := by
  unfold licenseConditions
  have hc : capitalMet f.capital = .negated := by
    unfold capitalMet
    have : ¬ 1000000 ≤ f.capital := by omega
    simp [this]
  simp [hc, FactStatus.and]

/-! ## 第 13 条 文物拍卖的一千万元门槛 -/

/-- 文物拍卖的注册资本下限为一千万元，含本数。 -/
@[legal_model] def relicCapitalMet (capital : Nat) : FactStatus :=
  if 10000000 ≤ capital then .established else .negated

theorem relicCapitalMet_iff (c : Nat) :
    relicCapitalMet c = .established ↔ 10000000 ≤ c := by
  unfold relicCapitalMet
  by_cases h : 10000000 ≤ c <;> simp [h]

/-- 文物拍卖经营还须有文物拍卖专业知识人员。 -/
@[legal_model] def relicAuctionEligible (capital : Nat) (expertise : FactStatus) :
    FactStatus :=
  (relicCapitalMet capital).and expertise

theorem relicAuctionEligible_iff (c : Nat) (e : FactStatus) :
    relicAuctionEligible c e = .established ↔
      10000000 ≤ c ∧ e = .established := by
  unfold relicAuctionEligible
  rw [FactStatus.and_eq_established_iff, relicCapitalMet_iff]

/-- 一千万元门槛满足时，一百万元的一般门槛必然满足。 -/
theorem relic_capital_implies_ordinary (c : Nat)
    (h : relicCapitalMet c = .established) : capitalMet c = .established := by
  rw [relicCapitalMet_iff] at h
  rw [capitalMet_iff]
  omega

/-- 恰好一千万元达到门槛；少一元不达门槛。 -/
theorem relic_capital_edges :
    relicCapitalMet 9999999 = .negated ∧
    relicCapitalMet 10000000 = .established := by
  unfold relicCapitalMet
  decide

/-! ## 第 14 条 拍卖师主持 -/

@[legal_model] def auctionPresided (byAuctioneer : FactStatus) : FactStatus :=
  byAuctioneer

theorem auctionPresided_iff (p : FactStatus) :
    auctionPresided p = .established ↔ p = .established := Iff.rfl

/-! ## 第 15 条 拍卖师条件与任职禁止 -/

@[legal_model] structure AuctioneerFacts where
  education : FactStatus
  professionalKnowledge : FactStatus
  experienceYears : Nat
  goodConduct : FactStatus
  dismissedFromOffice : FactStatus
  yearsSinceDismissal : Nat
  licenseRevoked : FactStatus
  yearsSinceRevocation : Nat
  intentionalCrimePunished : FactStatus

/-- 在拍卖企业工作两年以上，含两年。 -/
@[legal_model] def experienceMet (years : Nat) : FactStatus :=
  if 2 ≤ years then .established else .negated

theorem experienceMet_iff (y : Nat) :
    experienceMet y = .established ↔ 2 ≤ y := by
  unfold experienceMet
  by_cases h : 2 ≤ y <;> simp [h]

/-- 被开除公职或者吊销资格证书未满五年的，与对应事实同时成立才落入该项五年禁止。 -/
@[legal_model] def fiveYearBar (triggered : FactStatus) (yearsSince : Nat) : FactStatus :=
  triggered.and (if yearsSince < 5 then .established else .negated)

/-- 第 15 条第二款三项禁止事由的合并：被开除公职未满五年、吊销资格证书未满五年、因故意犯罪受过刑事处罚（无五年期限限制）。 -/
@[legal_model] def statutoryBar (f : AuctioneerFacts) : FactStatus :=
  (fiveYearBar f.dismissedFromOffice f.yearsSinceDismissal).or
    ((fiveYearBar f.licenseRevoked f.yearsSinceRevocation).or f.intentionalCrimePunished)

/-- 学历、拍卖专业知识、从业年限、品行四项条件成立且无禁止事由，才可担任拍卖师。
    第十五条第一项把“高等院校专科以上学历”与“拍卖专业知识”列为两项并列要求，
    故专业知识是独立输入事实，不并入学历。 -/
@[legal_model] def appointmentStatus (f : AuctioneerFacts) : FactStatus :=
  (f.education.and (f.professionalKnowledge.and
    ((experienceMet f.experienceYears).and f.goodConduct))).and
      (statutoryBar f).not

@[legal_auxiliary "三值析取在右项成立时为成立，用于合并禁止事由"]
theorem or_established_right (a : FactStatus) : a.or .established = .established := by
  cases a <;> rfl

@[legal_auxiliary "三值析取在左项成立时为成立，用于合并禁止事由"]
theorem or_established_left (a : FactStatus) : FactStatus.or .established a = .established := by
  cases a <;> rfl

@[legal_auxiliary "三值合取在右项为否定时为否定"]
theorem and_negated_right (a : FactStatus) : a.and .negated = .negated := by
  cases a <;> rfl

theorem appointmentStatus_iff (f : AuctioneerFacts) :
    appointmentStatus f = .established ↔
      f.education = .established ∧ f.professionalKnowledge = .established ∧
      2 ≤ f.experienceYears ∧ f.goodConduct = .established ∧
      statutoryBar f = .negated := by
  unfold appointmentStatus
  rw [FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff,
    experienceMet_iff]
  cases h : statutoryBar f <;> simp [FactStatus.not]

/-- 任职成立必然要求专业知识成立，学历成立并不蕴含专业知识成立。 -/
theorem appointment_requires_professional_knowledge (f : AuctioneerFacts)
    (h : appointmentStatus f = .established) :
    f.professionalKnowledge = .established :=
  ((appointmentStatus_iff f).mp h).2.1

/-- 学历具备而拍卖专业知识欠缺：其他条件相同时，任职判断直接为否定。 -/
theorem missing_professional_knowledge_bars (f : AuctioneerFacts)
    (h : f.professionalKnowledge = .negated) :
    appointmentStatus f = .negated := by
  unfold appointmentStatus
  rw [h]
  cases f.education <;> rfl

/-- 学历具备而拍卖专业知识待核：任职判断保持非肯定，不得视为已具备。 -/
theorem undetermined_professional_knowledge_not_appointed (f : AuctioneerFacts)
    (h : f.professionalKnowledge = .undetermined) :
    appointmentStatus f ≠ .established := by
  intro hst
  have hk := appointment_requires_professional_knowledge f hst
  rw [h] at hk
  exact (by decide : FactStatus.undetermined ≠ FactStatus.established) hk

/-- 因故意犯罪受过刑事处罚的，直接落入任职禁止。 -/
theorem intentional_crime_bars (f : AuctioneerFacts)
    (h : f.intentionalCrimePunished = .established) :
    statutoryBar f = .established ∧ appointmentStatus f = .negated := by
  have hbar : statutoryBar f = .established := by
    simp [statutoryBar, h, or_established_right]
  refine ⟨hbar, ?_⟩
  unfold appointmentStatus
  rw [hbar]
  exact and_negated_right _

/-- 被开除公职未满五年的，落入任职禁止。 -/
theorem dismissal_bars (f : AuctioneerFacts)
    (h : f.dismissedFromOffice = .established) (hy : f.yearsSinceDismissal < 5) :
    fiveYearBar f.dismissedFromOffice f.yearsSinceDismissal = .established ∧
    statutoryBar f = .established := by
  have h5 : fiveYearBar f.dismissedFromOffice f.yearsSinceDismissal = .established := by
    unfold fiveYearBar
    simp [h, hy, FactStatus.and_established]
  refine ⟨h5, ?_⟩
  simp [statutoryBar, h5, or_established_left]

/-- 被开除公职已满五年的，不再落入该项五年禁止；若同时无其他禁止事由，法定禁止合并结果为否定。 -/
theorem dismissal_five_years_no_bar (f : AuctioneerFacts)
    (h : f.dismissedFromOffice = .established) (hy : ¬ f.yearsSinceDismissal < 5) :
    fiveYearBar f.dismissedFromOffice f.yearsSinceDismissal = .negated ∧
    (fiveYearBar f.licenseRevoked f.yearsSinceRevocation = .negated →
      f.intentionalCrimePunished = .negated →
      statutoryBar f = .negated) := by
  have h5 : fiveYearBar f.dismissedFromOffice f.yearsSinceDismissal = .negated := by
    unfold fiveYearBar
    simp [h, hy, FactStatus.and]
  refine ⟨h5, ?_⟩
  intro hrev hcrime
  simp [statutoryBar, h5, hrev, hcrime, FactStatus.or]

/-- 吊销未满五年：同时具备“已吊销”与未满五年事实时，落入禁止。 -/
theorem revoked_under_five_bars (f : AuctioneerFacts)
    (h : f.licenseRevoked = .established) (hy : f.yearsSinceRevocation < 5) :
    fiveYearBar f.licenseRevoked f.yearsSinceRevocation = .established := by
  unfold fiveYearBar
  simp [h, hy, FactStatus.and_established]

/-- 恰好满五年不再落入该项任禁止。 -/
theorem revoked_five_years_no_bar (f : AuctioneerFacts)
    (h : f.licenseRevoked = .established) (hy : ¬ f.yearsSinceRevocation < 5) :
    fiveYearBar f.licenseRevoked f.yearsSinceRevocation = .negated := by
  unfold fiveYearBar
  simp [h, hy, FactStatus.and]

/-- 禁止事由成立时，无论学历与年限如何，任职判断均为否定。 -/
theorem barred_cannot_serve (f : AuctioneerFacts) (h : statutoryBar f = .established) :
    appointmentStatus f = .negated := by
  unfold appointmentStatus
  rw [h]
  exact and_negated_right _

/-! ## 第 16 条 资格考核与资格证书 -/

/-- 考核合格且由拍卖行业协会组织发证，才取得资格证书。 -/
@[legal_model] def certificateIssued (passed byAssociation : FactStatus) : FactStatus :=
  passed.and byAssociation

theorem certificateIssued_iff (p a : FactStatus) :
    certificateIssued p a = .established ↔ p = .established ∧ a = .established :=
  FactStatus.and_eq_established_iff p a

theorem failed_exam_no_certificate (a : FactStatus) :
    certificateIssued .negated a = .negated := by
  cases a <;> rfl

/-! ## 第 25、32、38 条 委托人、竞买人、买受人 -/

/-- 公民、法人或者其他组织三种主体形态之一成立即可。 -/
@[legal_model] def participantCategory (citizen legalPerson otherOrg : FactStatus) : FactStatus :=
  citizen.or (legalPerson.or otherOrg)

theorem participantCategory_iff (c l o : FactStatus) :
    participantCategory c l o = .established ↔
      c = .established ∨ l = .established ∨ o = .established := by
  cases c <;> cases l <;> cases o <;> decide

@[legal_model] def principalStatus (citizen legalPerson otherOrg : FactStatus) : FactStatus :=
  participantCategory citizen legalPerson otherOrg

theorem principalStatus_iff (c l o : FactStatus) :
    principalStatus c l o = .established ↔
      c = .established ∨ l = .established ∨ o = .established :=
  participantCategory_iff c l o

@[legal_model] def bidderStatus (citizen legalPerson otherOrg : FactStatus) : FactStatus :=
  participantCategory citizen legalPerson otherOrg

theorem bidderStatus_iff (c l o : FactStatus) :
    bidderStatus c l o = .established ↔
      c = .established ∨ l = .established ∨ o = .established :=
  participantCategory_iff c l o

/-- 买受人须同时是竞买人且以最高应价购得标的。 -/
@[legal_model] def buyerStatus (bidder highestBidPurchase : FactStatus) : FactStatus :=
  bidder.and highestBidPurchase

theorem buyerStatus_iff (b h : FactStatus) :
    buyerStatus b h = .established ↔ b = .established ∧ h = .established :=
  FactStatus.and_eq_established_iff b h

theorem buyer_is_bidder (b h : FactStatus) (hb : buyerStatus b h = .established) :
    b = .established :=
  ((buyerStatus_iff b h).mp hb).1

theorem buyer_not_highest_not_buyer (b : FactStatus) :
    buyerStatus b .negated = .negated := by
  cases b <;> rfl

/-! ## 第 67 条 外国人、外国企业和组织 -/

/-- 境内委托拍卖或者参加竞买的外国主体，同样适用本法。 -/
@[legal_model] def foreignParticipationApplies (inPRC foreignSubject : FactStatus) :
    FactStatus :=
  inPRC.and foreignSubject

theorem foreignParticipationApplies_iff (p f : FactStatus) :
    foreignParticipationApplies p f = .established ↔
      p = .established ∧ f = .established :=
  FactStatus.and_eq_established_iff p f

theorem foreign_subject_in_prc_applies (f : FactStatus)
    (h : f = .established) :
    foreignParticipationApplies .established f = .established := by
  subst h
  rfl

/-! ## 法源与模型登记 -/

@[legal_model] def moduleJudgments :=
  (withinScope, auctionForm, auctioneerStatus, auctionBusinessPermitted,
   licenseConditions, relicCapitalMet, relicAuctionEligible, auctionPresided,
   experienceMet, fiveYearBar, statutoryBar, appointmentStatus, certificateIssued,
   participantCategory, principalStatus, bidderStatus, buyerStatus, foreignParticipationApplies)

@[legal_model] def statuteModel :=
  LegalModel.mk
    { source := art2Text, methods := [.literal, .systematic]
      supporting :=
        [⟨art3Text, .relatedProvision, "第三条界定拍卖为公开竞价并转让给最高应价者。"⟩,
         ⟨art10Text, .relatedProvision, "第十条界定拍卖人为依本法及公司法设立的企业法人。"⟩,
         ⟨art11Text, .relatedProvision, "第十一条规定拍卖业务许可须经省级主管部门审核批准。"⟩,
         ⟨art12Text, .relatedProvision, "第十二条列举许可条件与一百万元注册资本下限。"⟩,
         ⟨art13Text, .relatedProvision, "第十三条对文物拍卖规定一千万元注册资本与专业人员。"⟩,
         ⟨art14Text, .relatedProvision, "第十四条要求拍卖活动由拍卖师主持。"⟩,
         ⟨art15p1Text, .relatedProvision, "第十五条第一款列举拍卖师学历、年限与品行条件。"⟩,
         ⟨art15p2Text, .relatedProvision, "第十五条第二款规定被开除公职或者吊销证书未满五年及因故意犯罪受刑的任职禁止。"⟩,
         ⟨art16Text, .relatedProvision, "第十六条规定拍卖师资格考核与资格证书。"⟩,
         ⟨art25Text, .relatedProvision, "第二十五条界定委托人。"⟩,
         ⟨art32Text, .relatedProvision, "第三十二条界定竞买人。"⟩,
         ⟨art38Text, .relatedProvision, "第三十八条界定买受人。"⟩,
         ⟨art67Text, .relatedProvision, "第六十七条规定外国主体在境内委托拍卖或参加竞买适用本法。"⟩]
      conclusion := "本法适用于境内拍卖企业进行的拍卖活动；拍卖是公开竞价并将标的转让给最高应价者的买卖方式。拍卖人须为依本法及公司法设立的企业法人，取得省级主管部门审核批准并具备一百万元注册资本等六项条件；经营文物拍卖另须一千万元注册资本与文物专业知识人员。拍卖由拍卖师主持，拍卖师须具备高等院校专科以上学历、拍卖专业知识、两年以上从业年限与品行条件，且无被开除公职或吊销证书未满五年、或因故意犯罪受刑的禁止事由，资格考核由拍卖行业协会统一组织并发放证书。委托人、竞买人可为公民、法人或其他组织，买受人须为以最高应价购得标的的竞买人；外国主体在境内委托拍卖或参加竞买适用本法。"
      scopeNote := "只判资格、条件与身份的组合；第 12 条第六项、第 15 条第三项的兜底或评价性要件按输入事实处理，不自行填充标准。第 5 条行政职责分工、第 17 条行业协会的自律监督不构造可判定谓词。"
      assumptions := ["注册资本按整数元计，门槛含本数", "学历、拍卖专业知识、品行、从业年限与禁止事由由外部事实核定", "拍卖专业知识是与学历并列的独立要件，不并入学历"]
      externalFacts := ["是否在中华人民共和国境内、是否拍卖企业", "是否经省级主管部门审核批准", "注册资本数额与是否符合六项条件", "拍卖师学历、拍卖专业知识、从业年限、品行与任职禁止事由", "主体形态为公民、法人或其他组织，以及是否以最高应价购得标的"] }
    moduleJudgments

end CnLaw.Semantics.AuctionMarketAccess
