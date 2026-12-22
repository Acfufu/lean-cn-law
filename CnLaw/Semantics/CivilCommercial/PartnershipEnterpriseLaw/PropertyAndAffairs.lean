import CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-!
# 《中华人民共和国合伙企业法》第二章第二节至第四节
（合伙企业财产、合伙事务执行、合伙企业与第三人关系：第 20–30、34–36、38、40 条，共 16 条；
第 31–33、37、39、41–42 条已由既有专题模块覆盖）

法源：《中华人民共和国合伙企业法》（2006 年修订，2007-06-01 施行，`cn_03_012`）。
官方公开文本：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html

核心建模要点：
1. 精确刻画第 22 条对内通知与对外一致同意的份额转让非对称性，以及第 25 条普通合伙份额出质
   无“合伙协议另有约定除外”的强制一致同意红线（与第 72 条有限合伙人出质规则形成跨章对照）；
2. 完整建模第 30 条三层表决顺位与“一人一票并经全体合伙人过半数”（`2 * yes > total`）严格过半边界；
3. 第 38 条企业财产先行清偿与第 40 条超额清偿追偿额均以人民币整数“分”精确计算，并证明守恒与正值边界定理。
-/

namespace CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.PropertyAndAffairs
open CnLaw CnLaw.Organization
open CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-! ## 第 20 条 · 合伙企业财产范围 -/

@[legal_source]
def art20Source : LawSource.SourceText :=
  family.source .v2006 20 "1" "合伙人的出资、以合伙企业名义取得的收益和依法取得的其他财产，均为合伙企业的财产。"

@[legal_model, legal_non_action]
inductive PartnershipPropertySource where
  | partnerContribution
  | revenueInEnterpriseName
  | otherLawfullyAcquired
  deriving DecidableEq, Repr

@[legal_model]
def art20PropertySources : LegalModel (List PartnershipPropertySource) :=
  LegalModel.literal art20Source
    "合伙人的出资、以合伙企业名义取得的收益和依法取得的其他财产均构成合伙企业财产。"
    "具体财产权属移转与登记生效要件另依第 17 条及《民法典》物权编核定。"
    [.partnerContribution, .revenueInEnterpriseName, .otherLawfullyAcquired]

@[legal_model]
def art20PropertySourceTerms : LegalModel.EnumerationMapping art20PropertySources :=
  art20PropertySources.mapAtoms
    [("合伙人的出资", .partnerContribution),
     ("以合伙企业名义取得的收益", .revenueInEnterpriseName),
     ("依法取得的其他财产", .otherLawfullyAcquired)]

@[legal_model]
def art20IsPartnershipProperty : LegalModel ((PartnershipPropertySource → FactStatus) → FactStatus) :=
  LegalModel.literal art20Source
    "只要财产满足三类法定来源之一，即属合伙企业财产；三类均被否定时不属于；未核清且无成立项时保持待定。"
    "不预断外部物权善意取得或债权人撤销权效果。"
    (fun hasSource =>
      (hasSource .partnerContribution).or
        ((hasSource .revenueInEnterpriseName).or (hasSource .otherLawfullyAcquired)))
    (externalFacts := ["该财产是否来源于合伙人出资、企业名义收益或依法取得的其他财产"])

theorem art20_property_established_iff (h : PartnershipPropertySource → FactStatus) :
    art20IsPartnershipProperty.expected h = .established ↔
      h .partnerContribution = .established ∨
      h .revenueInEnterpriseName = .established ∨
      h .otherLawfullyAcquired = .established := by
  simp [art20IsPartnershipProperty, LegalModel.literal, fs_or_eq_established_iff]

theorem art20_property_negated_iff (h : PartnershipPropertySource → FactStatus) :
    art20IsPartnershipProperty.expected h = .negated ↔
      h .partnerContribution = .negated ∧
      h .revenueInEnterpriseName = .negated ∧
      h .otherLawfullyAcquired = .negated := by
  simp [art20IsPartnershipProperty, LegalModel.literal, FactStatus.or_eq_negated_iff]

/-! ## 第 21 条 · 清算前禁止请求分割与私自处分不得对抗善意第三人 -/

@[legal_source]
def art21p1Source : LawSource.SourceText :=
  family.source .v2006 21 "1" "合伙人在合伙企业清算前，不得请求分割合伙企业的财产；但是，本法另有规定的除外。"

@[legal_source]
def art21p2Source : LawSource.SourceText :=
  family.source .v2006 21 "2" "合伙人在合伙企业清算前私自转移或者处分合伙企业财产的，合伙企业不得以此对抗善意第三人。"

@[legal_model]
structure Art21Input where
  beforeLiquidation : FactStatus
  statutoryExceptionApplies : FactStatus
  unauthorizedTransferOrDisposal : FactStatus
  thirdPartyGoodFaith : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art21Outcome where
  partitionRequestBarred : FactStatus
  cannotAssertAgainstThirdParty : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art21PropertyIntegrity : LegalModel (Art21Input → Art21Outcome) :=
  LegalModel.literal art21p1Source
    "清算前且无本法另有规定时，合伙人不得请求分割企业财产；清算前私自转移或处分企业财产的，企业不得以此对抗善意第三人。"
    "善意认定标准及对内追偿责任另依《民法典》与本法第五章核定。"
    (fun x =>
      ⟨x.beforeLiquidation.and x.statutoryExceptionApplies.not,
       x.beforeLiquidation.and (x.unauthorizedTransferOrDisposal.and x.thirdPartyGoodFaith)⟩)
    (supporting := [.related art21p2Source "清算前私自转移或处分企业财产不得对抗善意第三人"])
    (externalFacts := ["是否处于清算前", "是否存在本法另有规定之例外", "是否私自转移或处分", "第三人是否善意"])

theorem art21_full_iff (x : Art21Input) :
    let res := art21PropertyIntegrity.expected x
    (res.partitionRequestBarred = .established ↔
      x.beforeLiquidation = .established ∧ x.statutoryExceptionApplies = .negated) ∧
    (res.partitionRequestBarred = .negated ↔
      x.beforeLiquidation = .negated ∨ x.statutoryExceptionApplies = .established) ∧
    (res.cannotAssertAgainstThirdParty = .established ↔
      x.beforeLiquidation = .established ∧ x.unauthorizedTransferOrDisposal = .established ∧
      x.thirdPartyGoodFaith = .established) ∧
    (res.cannotAssertAgainstThirdParty = .negated ↔
      x.beforeLiquidation = .negated ∨ x.unauthorizedTransferOrDisposal = .negated ∨
      x.thirdPartyGoodFaith = .negated) := by
  rcases x with ⟨b, e, u, g⟩
  cases b <;> cases e <;> cases u <;> cases g <;>
    simp [art21PropertyIntegrity, LegalModel.literal, FactStatus.and, FactStatus.not]

/-! ## 第 22 条 · 财产份额对外转让与对内转让的非对称程序 -/

@[legal_source]
def art22p1Source : LawSource.SourceText :=
  family.source .v2006 22 "1" "除合伙协议另有约定外，合伙人向合伙人以外的人转让其在合伙企业中的全部或者部分财产份额时，须经其他合伙人一致同意。"

@[legal_source]
def art22p2Source : LawSource.SourceText :=
  family.source .v2006 22 "2" "合伙人之间转让在合伙企业中的全部或者部分财产份额时，应当通知其他合伙人。"

@[legal_model, legal_non_action]
inductive TransferCounterparty where
  | externalPerson
  | existingPartner
  deriving DecidableEq, Repr

@[legal_model]
def art22TransferCounterparties : LegalModel (List TransferCounterparty) :=
  LegalModel.literal art22p1Source
    "第 22 条区分向合伙人以外的人对外转让与合伙人之间对内转让两类受让主体。"
    "对内转让仅负通知义务（第 22 条第 2 款）。"
    [.externalPerson, .existingPartner]
    (supporting := [.related art22p2Source "合伙人之间转让份额仅负通知义务"])

@[legal_model]
def art22CounterpartyTerms : LegalModel.EnumerationMapping art22TransferCounterparties :=
  art22TransferCounterparties.mapAtoms
    [("合伙人以外的人", .externalPerson), ("合伙人之间", .existingPartner)]

@[legal_model]
structure Art22TransferInput where
  counterparty : TransferCounterparty
  agreementVariesExternalRule : FactStatus
  agreedExternalRuleMet : FactStatus
  unanimousOtherConsent : FactStatus
  notifiedOtherPartners : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art22TransferProcedureMet : LegalModel (Art22TransferInput → FactStatus) :=
  LegalModel.literal art22p1Source
    "对外转让份额除协议另有约定外须经其他合伙人一致同意；合伙人之间内部转让仅须通知其他合伙人，无需一致同意。"
    "有限合伙人对外转让份额适用第 73 条特别规定；其他合伙人优先购买权见第 23 条。"
    (fun x =>
      match x.counterparty with
      | .externalPerson =>
        fs_if x.agreementVariesExternalRule x.agreedExternalRuleMet x.unanimousOtherConsent
      | .existingPartner =>
        x.notifiedOtherPartners)
    (supporting := [.related art22p2Source "合伙人之间转让份额仅负通知义务"])
    (externalFacts := ["受让人是否为合伙人以外的人", "协议对对外转让是否另有约定及是否满足", "其他合伙人是否一致同意或已获通知"])

theorem art22_transfer_full_iff (x : Art22TransferInput) :
    (art22TransferProcedureMet.expected x = .established ↔
      (x.counterparty = .externalPerson ∧
        ((x.agreementVariesExternalRule = .established ∧ x.agreedExternalRuleMet = .established) ∨
         (x.agreementVariesExternalRule = .negated ∧ x.unanimousOtherConsent = .established))) ∨
      (x.counterparty = .existingPartner ∧ x.notifiedOtherPartners = .established)) ∧
    (art22TransferProcedureMet.expected x = .negated ↔
      (x.counterparty = .externalPerson ∧
        ((x.agreementVariesExternalRule = .established ∧ x.agreedExternalRuleMet = .negated) ∨
         (x.agreementVariesExternalRule = .negated ∧ x.unanimousOtherConsent = .negated))) ∨
      (x.counterparty = .existingPartner ∧ x.notifiedOtherPartners = .negated)) := by
  rcases x with ⟨c, v, a, u, n⟩
  cases c <;> cases v <;> cases a <;> cases u <;> cases n <;>
    simp [art22TransferProcedureMet, LegalModel.literal, fs_if]

theorem art22_internal_vs_external_asymmetry (a : FactStatus) :
    art22TransferProcedureMet.expected ⟨.existingPartner, .negated, a, .negated, .established⟩ = .established ∧
    art22TransferProcedureMet.expected ⟨.externalPerson, .negated, a, .negated, .established⟩ = .negated := by
  cases a <;> constructor <;> rfl

/-! ## 第 23 条 · 对外转让份额时其他合伙人的优先购买权 -/

@[legal_source]
def art23Source : LawSource.SourceText :=
  family.source .v2006 23 "1" "合伙人向合伙人以外的人转让其在合伙企业中的财产份额的，在同等条件下，其他合伙人有优先购买权；但是，合伙协议另有约定的除外。"

@[legal_model]
structure Art23PreemptionInput where
  isExternalTransfer : FactStatus
  equalConditions : FactStatus
  agreementVariesPreemption : FactStatus
  agreedPreemptionApplies : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art23PreemptiveRight : LegalModel (Art23PreemptionInput → FactStatus) :=
  LegalModel.literal art23Source
    "合伙人对外转让份额且在同等条件下，除合伙协议另有约定外，其他合伙人享有优先购买权；协议另有约定的依该约定判断。"
    "同等条件的量化核定与多名合伙人竞买比例须结合协议或实务规则外部认定。"
    (fun x =>
      let defaultOrAgreed := fs_if x.agreementVariesPreemption x.agreedPreemptionApplies .established
      x.isExternalTransfer.and (x.equalConditions.and defaultOrAgreed))
    (externalFacts := ["是否为向合伙人以外的人转让", "是否具备同等条件", "协议对优先购买权是否另有约定及其效果"])

theorem art23_preemption_established_iff (x : Art23PreemptionInput) :
    art23PreemptiveRight.expected x = .established ↔
      x.isExternalTransfer = .established ∧ x.equalConditions = .established ∧
      (x.agreementVariesPreemption = .negated ∨
        (x.agreementVariesPreemption = .established ∧ x.agreedPreemptionApplies = .established)) := by
  rcases x with ⟨e, eqc, v, a⟩
  cases e <;> cases eqc <;> cases v <;> cases a <;>
    simp [art23PreemptiveRight, LegalModel.literal, fs_if, FactStatus.and]

theorem art23_preemption_negated_iff (x : Art23PreemptionInput) :
    art23PreemptiveRight.expected x = .negated ↔
      x.isExternalTransfer = .negated ∨ x.equalConditions = .negated ∨
      (x.agreementVariesPreemption = .established ∧ x.agreedPreemptionApplies = .negated) := by
  rcases x with ⟨e, eqc, v, a⟩
  cases e <;> cases eqc <;> cases v <;> cases a <;>
    simp [art23PreemptiveRight, LegalModel.literal, fs_if, FactStatus.and]

/-! ## 第 24 条 · 受让人修改合伙协议后取得合伙人资格 -/

@[legal_source]
def art24Source : LawSource.SourceText :=
  family.source .v2006 24 "1" "合伙人以外的人依法受让合伙人在合伙企业中的财产份额的，经修改合伙协议即成为合伙企业的合伙人，依照本法和修改后的合伙协议享有权利，履行义务。"

@[legal_model]
def art24TransfereeBecomesPartner : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art24Source
    "合伙人以外的人依法受让财产份额并经修改合伙协议的，即取得合伙人资格。"
    "变更登记的对抗效力另依第 13 条及登记法规核定。"
    (fun isExternalPerson lawfullyAcquiredShare agreementAmended =>
      isExternalPerson.and (lawfullyAcquiredShare.and agreementAmended))
    (externalFacts := ["受让人是否为合伙人以外的人", "是否依法受让份额（含第 22、23 条程序）", "是否已修改合伙协议"])

theorem art24_partner_status_established_iff (e l a : FactStatus) :
    art24TransfereeBecomesPartner.expected e l a = .established ↔
      e = .established ∧ l = .established ∧ a = .established := by
  cases e <;> cases l <;> cases a <;> decide

theorem art24_partner_status_negated_iff (e l a : FactStatus) :
    art24TransfereeBecomesPartner.expected e l a = .negated ↔
      e = .negated ∨ l = .negated ∨ a = .negated := by
  cases e <;> cases l <;> cases a <;> decide

/-! ## 第 25 条 · 普通合伙人财产份额出质强制一致同意（无协议另约除外） -/

@[legal_source]
def art25Source : LawSource.SourceText :=
  family.source .v2006 25 "1" "合伙人以其在合伙企业中的财产份额出质的，须经其他合伙人一致同意；未经其他合伙人一致同意，其行为无效，由此给善意第三人造成损失的，由行为人依法承担赔偿责任。"

@[legal_model]
structure Art25PledgeOutcome where
  pledgeValid : FactStatus
  pledgeVoid : FactStatus
  actorLiableToBonaFideThirdParty : FactStatus
  deriving DecidableEq, Repr

/-- 第 25 条普通合伙份额出质效力与赔偿责任：
注意与第 22 条（转让）及第 72 条（有限合伙人出质）不同，第 25 条原文不含“合伙协议另有约定除外”条款，
属于强制性规范：未经其他合伙人一致同意一律无效，且行为人须向受损善意第三人承担赔偿责任。 -/
@[legal_model]
def art25GeneralPartnerPledge : LegalModel (FactStatus → FactStatus → FactStatus → Art25PledgeOutcome) :=
  LegalModel.literal art25Source
    "普通合伙人以财产份额出质强制须经其他合伙人一致同意；未经一致同意的出质行为无效，造成善意第三人损失的由行为人承担赔偿责任。"
    "限普通合伙人；有限合伙人份额出质另适用第 72 条（允许协议另有约定）。"
    (fun unanimousOtherConsent thirdPartyGoodFaith causedLoss =>
      let invalid := unanimousOtherConsent.not
      ⟨unanimousOtherConsent, invalid, invalid.and (thirdPartyGoodFaith.and causedLoss)⟩)
    (externalFacts := ["是否经其他合伙人一致同意", "质权第三人是否善意", "是否给善意第三人造成损失"])

theorem art25_pledge_full_iff (u g l : FactStatus) :
    let res := art25GeneralPartnerPledge.expected u g l
    (res.pledgeValid = .established ↔ u = .established) ∧
    (res.pledgeValid = .negated ↔ u = .negated) ∧
    (res.pledgeVoid = .established ↔ u = .negated) ∧
    (res.pledgeVoid = .negated ↔ u = .established) ∧
    (res.actorLiableToBonaFideThirdParty = .established ↔
      u = .negated ∧ g = .established ∧ l = .established) ∧
    (res.actorLiableToBonaFideThirdParty = .negated ↔
      u = .established ∨ g = .negated ∨ l = .negated) := by
  cases u <;> cases g <;> cases l <;>
    simp [art25GeneralPartnerPledge, LegalModel.literal, FactStatus.not, FactStatus.and]

/-! ## 第 26 条 · 事务执行同等权利、委托执行与法人委派代表 -/

@[legal_source]
def art26p1Source : LawSource.SourceText :=
  family.source .v2006 26 "1" "合伙人对执行合伙事务享有同等的权利。"

@[legal_source]
def art26p2Source : LawSource.SourceText :=
  family.source .v2006 26 "2" "按照合伙协议的约定或者经全体合伙人决定，可以委托一个或者数个合伙人对外代表合伙企业，执行合伙事务。"

@[legal_source]
def art26p3Source : LawSource.SourceText :=
  family.source .v2006 26 "3" "作为合伙人的法人、其他组织执行合伙事务的，由其委派的代表执行。"

@[legal_model]
structure Art26Input where
  delegatedByAgreement : FactStatus
  delegatedByUnanimousDecision : FactStatus
  isLegalPersonOrOrgPartner : FactStatus
  hasAppointedRepresentative : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art26Outcome where
  delegationAuthorized : FactStatus
  executionRepresentationCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art26ExecutionDelegation : LegalModel (Art26Input → Art26Outcome) :=
  LegalModel.literal art26p1Source
    "合伙人原则上享有同等执行权；经协议约定或全体合伙人决定可委托一人或数人执行事务；法人或其他组织合伙人执行事务的须由委派代表执行。"
    "有限合伙企业只能由普通合伙人执行事务，另见第 67、68 条。"
    (fun x =>
      let delAuth := x.delegatedByAgreement.or x.delegatedByUnanimousDecision
      let repComp := fs_if x.isLegalPersonOrOrgPartner x.hasAppointedRepresentative .established
      ⟨delAuth, repComp⟩)
    (supporting :=
      [.related art26p2Source "协议约定或全体决定委托执行事务合伙人",
       .related art26p3Source "法人或其他组织合伙人委派代表执行事务"])
    (externalFacts := ["是否有协议委托或全体合伙人委托决定", "执行事务合伙人是否为法人或其他组织及是否委派代表"])

theorem art26_full_iff (x : Art26Input) :
    let res := art26ExecutionDelegation.expected x
    (res.delegationAuthorized = .established ↔
      x.delegatedByAgreement = .established ∨ x.delegatedByUnanimousDecision = .established) ∧
    (res.delegationAuthorized = .negated ↔
      x.delegatedByAgreement = .negated ∧ x.delegatedByUnanimousDecision = .negated) ∧
    (res.executionRepresentationCompliant = .established ↔
      x.isLegalPersonOrOrgPartner = .negated ∨
      (x.isLegalPersonOrOrgPartner = .established ∧ x.hasAppointedRepresentative = .established)) ∧
    (res.executionRepresentationCompliant = .negated ↔
      x.isLegalPersonOrOrgPartner = .established ∧ x.hasAppointedRepresentative = .negated) := by
  rcases x with ⟨a, d, o, r⟩
  cases a <;> cases d <;> cases o <;> cases r <;>
    simp [art26ExecutionDelegation, LegalModel.literal, FactStatus.or, fs_if]

/-! ## 第 27 条 · 委托执行后其他合伙人停止执行与监督权 -/

@[legal_source]
def art27p1Source : LawSource.SourceText :=
  family.source .v2006 27 "1" "依照本法第二十六条第二款规定委托一个或者数个合伙人执行合伙事务的，其他合伙人不再执行合伙事务。"

@[legal_source]
def art27p2Source : LawSource.SourceText :=
  family.source .v2006 27 "2" "不执行合伙事务的合伙人有权监督执行事务合伙人执行合伙事务的情况。"

@[legal_model]
structure Art27PartnerStatus where
  mayExecuteAffairs : FactStatus
  hasSupervisionRight : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art27ExecutionAndSupervision : LegalModel (FactStatus → FactStatus → Art27PartnerStatus) :=
  LegalModel.literal art27p1Source
    "依法委托执行事务合伙人后，仅受委托合伙人执行事务，其他合伙人不再执行事务并享有监督权；未委托时各合伙人同等享有执行权。"
    "不具有事务执行权的合伙人擅自执行造成损失的赔偿责任见第 98 条。"
    (fun delegationActive isDelegatedManager =>
      let mayExec := fs_if delegationActive isDelegatedManager .established
      let supRight := delegationActive.and isDelegatedManager.not
      ⟨mayExec, supRight⟩)
    (supporting := [.related art27p2Source "不执行合伙事务的合伙人享有监督权"])
    (externalFacts := ["是否已依第 26 条第 2 款委托执行事务合伙人", "该合伙人是否为受委托的执行事务合伙人"])

theorem art27_full_iff (del mgr : FactStatus) :
    let res := art27ExecutionAndSupervision.expected del mgr
    (res.mayExecuteAffairs = .established ↔
      del = .negated ∨ (del = .established ∧ mgr = .established)) ∧
    (res.mayExecuteAffairs = .negated ↔
      del = .established ∧ mgr = .negated) ∧
    (res.hasSupervisionRight = .established ↔
      del = .established ∧ mgr = .negated) ∧
    (res.hasSupervisionRight = .negated ↔
      del = .negated ∨ mgr = .established) := by
  cases del <;> cases mgr <;>
    simp [art27ExecutionAndSupervision, LegalModel.literal, fs_if, FactStatus.and, FactStatus.not]

/-! ## 第 28 条 · 执行事务合伙人定期报告、损益归属与全体合伙人查阅权 -/

@[legal_source]
def art28p1Source : LawSource.SourceText :=
  family.source .v2006 28 "1" "由一个或者数个合伙人执行合伙事务的，执行事务合伙人应当定期向其他合伙人报告事务执行情况以及合伙企业的经营和财务状况，其执行合伙事务所产生的收益归合伙企业，所产生的费用和亏损由合伙企业承担。"

@[legal_source]
def art28p2Source : LawSource.SourceText :=
  family.source .v2006 28 "2" "合伙人为了解合伙企业的经营状况和财务状况，有权查阅合伙企业会计账簿等财务资料。"

@[legal_model]
structure Art28Input where
  delegationActive : FactStatus
  actsWithinExecution : FactStatus
  isPartner : FactStatus
  forFinancialAndOpsInfo : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art28Outcome where
  periodicReportDuty : FactStatus
  revenueBelongsToEnterprise : FactStatus
  expensesAndLossesBorneByEnterprise : FactStatus
  accountingInspectionRight : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art28ReportingAndInspection : LegalModel (Art28Input → Art28Outcome) :=
  LegalModel.literal art28p1Source
    "委托执行情形下，执行事务合伙人负定期报告义务，执行事务产生的收益归企业、费用和亏损由企业承担；全体合伙人为了解经营财务状况均享有会计账簿查阅权。"
    "有限合伙人查阅权受第 68 条第 2 款第（五）项“涉及自身利益”要件约束，本条适用于普通合伙人。"
    (fun x =>
      let attr := x.delegationActive.and x.actsWithinExecution
      ⟨x.delegationActive, attr, attr, x.isPartner.and x.forFinancialAndOpsInfo⟩)
    (supporting := [.related art28p2Source "合伙人查阅会计账簿等财务资料的法定权利"])
    (externalFacts := ["是否实行委托执行", "行为是否属执行合伙事务", "申请人是否为合伙人及是否为了解经营财务状况"])

theorem art28_full_iff (x : Art28Input) :
    let res := art28ReportingAndInspection.expected x
    (res.periodicReportDuty = .established ↔ x.delegationActive = .established) ∧
    (res.periodicReportDuty = .negated ↔ x.delegationActive = .negated) ∧
    (res.revenueBelongsToEnterprise = .established ↔
      x.delegationActive = .established ∧ x.actsWithinExecution = .established) ∧
    (res.revenueBelongsToEnterprise = .negated ↔
      x.delegationActive = .negated ∨ x.actsWithinExecution = .negated) ∧
    (res.expensesAndLossesBorneByEnterprise = res.revenueBelongsToEnterprise) ∧
    (res.accountingInspectionRight = .established ↔
      x.isPartner = .established ∧ x.forFinancialAndOpsInfo = .established) ∧
    (res.accountingInspectionRight = .negated ↔
      x.isPartner = .negated ∨ x.forFinancialAndOpsInfo = .negated) := by
  rcases x with ⟨d, a, p, f⟩
  cases d <;> cases a <;> cases p <;> cases f <;>
    simp [art28ReportingAndInspection, LegalModel.literal, FactStatus.and]

/-! ## 第 29 条 · 分别执行异议暂停与撤销执行委托 -/

@[legal_source]
def art29p1Source : LawSource.SourceText :=
  family.source .v2006 29 "1" "合伙人分别执行合伙事务的，执行事务合伙人可以对其他合伙人执行的事务提出异议。提出异议时，应当暂停该项事务的执行。如果发生争议，依照本法第三十条规定作出决定。"

@[legal_source]
def art29p2Source : LawSource.SourceText :=
  family.source .v2006 29 "2" "受委托执行合伙事务的合伙人不按照合伙协议或者全体合伙人的决定执行事务的，其他合伙人可以决定撤销该委托。"

@[legal_model]
structure Art29Input where
  separateExecution : FactStatus
  coManagerObjected : FactStatus
  disputeArises : FactStatus
  isDelegatedManager : FactStatus
  breachedAgreement : FactStatus
  breachedUnanimousDecision : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art29Outcome where
  mustPauseExecution : FactStatus
  resolveDisputeUnderArt30 : FactStatus
  otherPartnersMayRevokeDelegation : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art29ObjectionAndRevocation : LegalModel (Art29Input → Art29Outcome) :=
  LegalModel.literal art29p1Source
    "分别执行事务时，任一执行事务合伙人提出异议即须暂停该项事务，发生争议依第 30 条表决；受委托执行人违反协议或全体决定的，其他合伙人可决定撤销委托。"
    "第 2 款“其他合伙人可以决定撤销”的表决比例原文未另作特别规定，实务中须结合协议约定或第 30 条核定。"
    (fun x =>
      let pause := x.separateExecution.and x.coManagerObjected
      let dispute := pause.and x.disputeArises
      let revoke := x.isDelegatedManager.and (x.breachedAgreement.or x.breachedUnanimousDecision)
      ⟨pause, dispute, revoke⟩)
    (supporting := [.related art29p2Source "受委托执行事务合伙人违约或违背全体决定时可撤销委托"])
    (externalFacts := ["是否实行分别执行", "是否提出异议及发生争议", "是否受委托执行及是否违背协议或全体决定"])

theorem art29_full_iff (x : Art29Input) :
    let res := art29ObjectionAndRevocation.expected x
    (res.mustPauseExecution = .established ↔
      x.separateExecution = .established ∧ x.coManagerObjected = .established) ∧
    (res.mustPauseExecution = .negated ↔
      x.separateExecution = .negated ∨ x.coManagerObjected = .negated) ∧
    (res.resolveDisputeUnderArt30 = .established ↔
      x.separateExecution = .established ∧ x.coManagerObjected = .established ∧
      x.disputeArises = .established) ∧
    (res.resolveDisputeUnderArt30 = .negated ↔
      x.separateExecution = .negated ∨ x.coManagerObjected = .negated ∨
      x.disputeArises = .negated) ∧
    (res.otherPartnersMayRevokeDelegation = .established ↔
      x.isDelegatedManager = .established ∧
      (x.breachedAgreement = .established ∨ x.breachedUnanimousDecision = .established)) ∧
    (res.otherPartnersMayRevokeDelegation = .negated ↔
      x.isDelegatedManager = .negated ∨
      (x.breachedAgreement = .negated ∧ x.breachedUnanimousDecision = .negated)) := by
  dsimp only [art29ObjectionAndRevocation, LegalModel.literal]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact FactStatus.and_eq_established_iff _ _
  · exact fs_and_eq_negated_iff _ _
  · simp [FactStatus.and_eq_established_iff, and_assoc]
  · simp [fs_and_eq_negated_iff, or_assoc]
  · rw [FactStatus.and_eq_established_iff, fs_or_eq_established_iff]
  · rw [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第 30 条 · 合伙决议表决顺位与“一人一票、全体过半数”兜底规则 -/

@[legal_source]
def art30p1Source : LawSource.SourceText :=
  family.source .v2006 30 "1" "合伙人对合伙企业有关事项作出决议，按照合伙协议约定的表决办法办理。合伙协议未约定或者约定不明确的，实行合伙人一人一票并经全体合伙人过半数通过的表决办法。"

@[legal_source]
def art30p2Source : LawSource.SourceText :=
  family.source .v2006 30 "2" "本法对合伙企业的表决办法另有规定的，从其规定。"

@[legal_model]
structure Art30VotingInput where
  specialStatutoryVotingRule : FactStatus
  specialStatutoryRuleMet : FactStatus
  agreementHasClearVotingRule : FactStatus
  agreementVotingRuleMet : FactStatus
  totalPartners : Nat
  yesVotes : Nat
  deriving DecidableEq, Repr

/-- 第 30 条默认兜底表决（一人一票、全体合伙人过半数）：
- 总人数为 0 或赞成票大于总人数属于数据矛盾，保持 `.undetermined`；
- 严格过半数要求 `2 * yesVotes > totalPartners`（例如 4 人中 2 票不过半、3 票过半）。 -/
@[legal_model]
def art30DefaultMajority (totalPartners yesVotes : Nat) : FactStatus :=
  if totalPartners = 0 ∨ totalPartners < yesVotes then .undetermined
  else FactStatus.ofBool (decide (totalPartners < 2 * yesVotes))

@[legal_model]
def art30ResolutionPassed : LegalModel (Art30VotingInput → FactStatus) :=
  LegalModel.literal art30p1Source
    "本法另有特别表决规定的优先从其规定；否则协议有明确约定的从约定；协议未约定或约定不明的，实行一人一票并经全体合伙人过半数（2 * yes > total）通过。"
    "特别表决规定如第 31 条（除另约外全体一致）与第 25 条（强制其他合伙人一致）。"
    (fun x =>
      fs_if x.specialStatutoryVotingRule
        x.specialStatutoryRuleMet
        (fs_if x.agreementHasClearVotingRule
          x.agreementVotingRuleMet
          (art30DefaultMajority x.totalPartners x.yesVotes)))
    (supporting := [.related art30p2Source "本法对表决办法另有规定的优先适用"])
    (externalFacts := ["是否适用本法特别表决规定及是否满足", "合伙协议是否有明确表决办法及是否满足", "全体合伙人总数与赞成票数"])

theorem art30_default_majority_iff (total yes : Nat) :
    (art30DefaultMajority total yes = .established ↔
      0 < total ∧ yes ≤ total ∧ total < 2 * yes) ∧
    (art30DefaultMajority total yes = .negated ↔
      0 < total ∧ yes ≤ total ∧ 2 * yes ≤ total) ∧
    (art30DefaultMajority total yes = .undetermined ↔
      total = 0 ∨ total < yes) := by
  unfold art30DefaultMajority
  by_cases hbad : total = 0 ∨ total < yes
  · simp only [hbad, ↓reduceIte]
    refine ⟨?_, ?_, ?_⟩
    · simp; omega
    · simp; omega
    · simp
  · simp only [hbad, ↓reduceIte]
    by_cases hmaj : total < 2 * yes
    · simp only [hmaj, decide_true, FactStatus.ofBool]
      refine ⟨?_, ?_, ?_⟩
      · simp; omega
      · simp; omega
      · simp
    · simp only [hmaj, decide_false, FactStatus.ofBool]
      refine ⟨?_, ?_, ?_⟩
      · simp
      · simp; omega
      · simp

theorem art30_resolution_established_iff (x : Art30VotingInput) :
    art30ResolutionPassed.expected x = .established ↔
      (x.specialStatutoryVotingRule = .established ∧ x.specialStatutoryRuleMet = .established) ∨
      (x.specialStatutoryVotingRule = .negated ∧ x.agreementHasClearVotingRule = .established ∧
        x.agreementVotingRuleMet = .established) ∨
      (x.specialStatutoryVotingRule = .negated ∧ x.agreementHasClearVotingRule = .negated ∧
        0 < x.totalPartners ∧ x.yesVotes ≤ x.totalPartners ∧ x.totalPartners < 2 * x.yesVotes) := by
  dsimp only [art30ResolutionPassed, LegalModel.literal]
  rw [fs_if_eq_established_iff, fs_if_eq_established_iff, (art30_default_majority_iff _ _).1]
  cases x.specialStatutoryVotingRule <;> cases x.agreementHasClearVotingRule <;> simp

theorem art30_resolution_negated_iff (x : Art30VotingInput) :
    art30ResolutionPassed.expected x = .negated ↔
      (x.specialStatutoryVotingRule = .established ∧ x.specialStatutoryRuleMet = .negated) ∨
      (x.specialStatutoryVotingRule = .negated ∧ x.agreementHasClearVotingRule = .established ∧
        x.agreementVotingRuleMet = .negated) ∨
      (x.specialStatutoryVotingRule = .negated ∧ x.agreementHasClearVotingRule = .negated ∧
        0 < x.totalPartners ∧ x.yesVotes ≤ x.totalPartners ∧ 2 * x.yesVotes ≤ x.totalPartners) := by
  dsimp only [art30ResolutionPassed, LegalModel.literal]
  rw [fs_if_eq_negated_iff, fs_if_eq_negated_iff, (art30_default_majority_iff _ _).2.1]
  cases x.specialStatutoryVotingRule <;> cases x.agreementHasClearVotingRule <;> simp

theorem art30_strict_majority_boundaries :
    art30DefaultMajority 4 2 = .negated ∧
    art30DefaultMajority 4 3 = .established ∧
    art30DefaultMajority 3 1 = .negated ∧
    art30DefaultMajority 3 2 = .established ∧
    art30DefaultMajority 0 0 = .undetermined ∧
    art30DefaultMajority 3 4 = .undetermined := by
  decide

/-! ## 第 34 条 · 增加或减少出资的授权依据 -/

@[legal_source]
def art34Source : LawSource.SourceText :=
  family.source .v2006 34 "1" "合伙人按照合伙协议的约定或者经全体合伙人决定，可以增加或者减少对合伙企业的出资。"

@[legal_model]
def art34CapitalAdjustmentAuthorized : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art34Source
    "合伙人增加或减少对合伙企业的出资，须有合伙协议约定或经全体合伙人决定。"
    "减资涉及对外债权人保护及登记变更另依第 13 条及民商事一般原则核定。"
    (fun authorizedByAgreement authorizedByAllPartners =>
      authorizedByAgreement.or authorizedByAllPartners)
    (externalFacts := ["合伙协议是否约定允许增减出资", "是否经全体合伙人决定"])

theorem art34_established_iff (a u : FactStatus) :
    art34CapitalAdjustmentAuthorized.expected a u = .established ↔
      a = .established ∨ u = .established := by
  cases a <;> cases u <;> decide

theorem art34_negated_iff (a u : FactStatus) :
    art34CapitalAdjustmentAuthorized.expected a u = .negated ↔
      a = .negated ∧ u = .negated := by
  cases a <;> cases u <;> decide

/-! ## 第 35 条 · 被聘任经营管理人员的履职权限与赔偿责任 -/

@[legal_source]
def art35p1Source : LawSource.SourceText :=
  family.source .v2006 35 "1" "被聘任的合伙企业的经营管理人员应当在合伙企业授权范围内履行职务。"

@[legal_source]
def art35p2Source : LawSource.SourceText :=
  family.source .v2006 35 "2" "被聘任的合伙企业的经营管理人员，超越合伙企业授权范围履行职务，或者在履行职务过程中因故意或者重大过失给合伙企业造成损失的，依法承担赔偿责任。"

@[legal_model]
structure Art35Input where
  isHiredManager : FactStatus
  withinAuthorizationScope : FactStatus
  intentionalOrGrossNegligence : FactStatus
  causedLossToEnterprise : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art35Outcome where
  dutyScopeCompliant : FactStatus
  compensationLiable : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art35HiredManagerLiability : LegalModel (Art35Input → Art35Outcome) :=
  LegalModel.literal art35p1Source
    "被聘任的经营管理人员须在授权范围内履职；超越授权范围或在履职中因故意或重大过失给企业造成损失的，依法承担赔偿责任。"
    "聘任非合伙人担任经营管理人员的内部决策要求见第 31 条第（六）项。"
    (fun x =>
      let scopeOk := fs_if x.isHiredManager x.withinAuthorizationScope .established
      let faultTrigger := x.withinAuthorizationScope.not.or x.intentionalOrGrossNegligence
      let liable := x.isHiredManager.and (faultTrigger.and x.causedLossToEnterprise)
      ⟨scopeOk, liable⟩)
    (supporting := [.related art35p2Source "越权或故意/重大过失致损时的赔偿责任"])
    (externalFacts := ["是否为被聘任的经营管理人员", "是否在授权范围内履职", "是否存在故意或重大过失", "是否给合伙企业造成损失"])

theorem art35_full_iff (x : Art35Input) :
    let res := art35HiredManagerLiability.expected x
    (res.dutyScopeCompliant = .established ↔
      x.isHiredManager = .negated ∨
      (x.isHiredManager = .established ∧ x.withinAuthorizationScope = .established)) ∧
    (res.dutyScopeCompliant = .negated ↔
      x.isHiredManager = .established ∧ x.withinAuthorizationScope = .negated) ∧
    (res.compensationLiable = .established ↔
      x.isHiredManager = .established ∧
      (x.withinAuthorizationScope = .negated ∨ x.intentionalOrGrossNegligence = .established) ∧
      x.causedLossToEnterprise = .established) ∧
    (res.compensationLiable = .negated ↔
      x.isHiredManager = .negated ∨
      (x.withinAuthorizationScope = .established ∧ x.intentionalOrGrossNegligence = .negated) ∨
      x.causedLossToEnterprise = .negated) := by
  rcases x with ⟨h, w, g, l⟩
  cases h <;> cases w <;> cases g <;> cases l <;>
    simp [art35HiredManagerLiability, LegalModel.literal, fs_if, FactStatus.and, FactStatus.or, FactStatus.not]

/-! ## 第 36 条 · 建立财务、会计制度义务 -/

@[legal_source]
def art36Source : LawSource.SourceText :=
  family.source .v2006 36 "1" "合伙企业应当依照法律、行政法规的规定建立企业财务、会计制度。"

@[legal_model]
def art36AccountingSystemCompliant : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art36Source
    "合伙企业须建立财务、会计制度，且该制度须符合法律、行政法规规定。"
    "具体会计准则与凭证保管年限另依《会计法》及相关行政法规核定。"
    (fun systemEstablished conformsLawAndAdminRegs =>
      systemEstablished.and conformsLawAndAdminRegs)
    (externalFacts := ["是否已建立企业财务、会计制度", "该制度是否符合法律、行政法规规定"])

theorem art36_established_iff (e c : FactStatus) :
    art36AccountingSystemCompliant.expected e c = .established ↔
      e = .established ∧ c = .established := by
  cases e <;> cases c <;> decide

theorem art36_negated_iff (e c : FactStatus) :
    art36AccountingSystemCompliant.expected e c = .negated ↔
      e = .negated ∨ c = .negated := by
  cases e <;> cases c <;> decide

/-! ## 第 38 条 · 合伙企业全部财产先行清偿规则（整数分守恒） -/

@[legal_source]
def art38Source : LawSource.SourceText :=
  family.source .v2006 38 "1" "合伙企业对其债务，应先以其全部财产进行清偿。"

@[legal_model]
structure Art38SatisfactionResult where
  paidByFirmFen : Nat
  unpaidDeficitFen : Nat
  supplementaryPartnerExposure : Bool
  deriving DecidableEq, Repr

/-- 第 38 条企业全部财产先行清偿计算（金额单位：人民币分）：
- 先以合伙企业全部财产 `firmAssetsFen` 清偿到期债务 `debtFen`，企业清偿额为 `min firmAssetsFen debtFen`；
- 剩余未清偿缺口 `debtFen - firmAssetsFen` 仅在 `firmAssetsFen < debtFen` 时为正，方触发第 39 条普通合伙人补充无限连带清偿。 -/
@[legal_model]
def art38FirmPrimarySatisfaction : LegalModel (Nat → Nat → Art38SatisfactionResult) :=
  LegalModel.literal art38Source
    "合伙企业债务须先以其全部财产清偿；仅在企业全部财产不足以清偿到期债务时，始就缺口部分触发普通合伙人补充无限连带责任。"
    "本模型计算单笔或汇总到期债务的优先清偿额与缺口，破产清算清偿顺位另见第 89、92 条。"
    (fun firmAssetsFen debtFen =>
      let paid := min firmAssetsFen debtFen
      let deficit := debtFen - firmAssetsFen
      ⟨paid, deficit, decide (firmAssetsFen < debtFen)⟩)
    (externalFacts := ["合伙企业可供清偿的全部财产价值（分）", "合伙企业到期债务总额（分）"])

theorem art38_conservation_and_deficit_iff (assets debt : Nat) :
    let res := art38FirmPrimarySatisfaction.expected assets debt
    res.paidByFirmFen + res.unpaidDeficitFen = debt ∧
    res.paidByFirmFen ≤ assets ∧
    (res.supplementaryPartnerExposure = true ↔ assets < debt) ∧
    (0 < res.unpaidDeficitFen ↔ assets < debt) := by
  dsimp only [art38FirmPrimarySatisfaction, LegalModel.literal]
  refine ⟨by omega, Nat.min_le_left _ _, by simp, by omega⟩

/-! ## 第 40 条 · 普通合伙人超额清偿的内部追偿权（整数分守恒） -/

@[legal_source]
def art40Source : LawSource.SourceText :=
  family.source .v2006 40 "1" "合伙人由于承担无限连带责任，清偿数额超过本法第三十三条第一款规定的其亏损分担比例的，有权向其他合伙人追偿。"

@[legal_model]
structure Art40RecourseResult where
  hasRecourseRight : FactStatus
  recourseCeilingFen : Nat
  deriving DecidableEq, Repr

/-- 第 40 条内部追偿权与可追偿上限（金额单位：人民币分）：
- `paidUnderUnlimitedLiability`：该清偿是否系因承担合伙企业债务无限连带责任所致；
- `paidFen`：该合伙人实际清偿数额（分）；
- `lossShareFen`：依第 33 条第 1 款确定的该合伙人应分担的亏损额（分）；
- 仅当确因承担无限连带责任清偿且 `lossShareFen < paidFen` 时成立追偿权，追偿上限为 `paidFen - lossShareFen`。 -/
@[legal_model]
def art40PartnerRecourse : LegalModel (FactStatus → Nat → Nat → Art40RecourseResult) :=
  LegalModel.literal art40Source
    "合伙人因承担无限连带责任实际清偿数额严格超过其依第 33 条第 1 款应分担亏损额的，就超出差额有权向其他合伙人追偿。"
    "各其他合伙人之间具体分摊份额须另依第 33 条第 1 款比例逐人核算。"
    (fun paidUnderUnlimited paidFen lossShareFen =>
      let exceeds := FactStatus.ofBool (decide (lossShareFen < paidFen))
      let right := paidUnderUnlimited.and exceeds
      let ceiling := match right with
        | .established => paidFen - lossShareFen
        | _ => 0
      ⟨right, ceiling⟩)
    (externalFacts := ["清偿是否系因承担无限连带责任", "实际清偿数额（分）", "依第 33 条第 1 款核定的应分担亏损额（分）"])

theorem art40_recourse_full_iff (u : FactStatus) (paid share : Nat) :
    let res := art40PartnerRecourse.expected u paid share
    (res.hasRecourseRight = .established ↔ u = .established ∧ share < paid) ∧
    (res.hasRecourseRight = .negated ↔ u = .negated ∨ paid ≤ share) ∧
    (u = .established → res.recourseCeilingFen = paid - share ∧
      min paid share + res.recourseCeilingFen = paid) ∧
    (u ≠ .established → res.recourseCeilingFen = 0) := by
  dsimp only [art40PartnerRecourse, LegalModel.literal]
  cases u with
  | established =>
    by_cases h : share < paid
    · simp only [h, decide_true, FactStatus.ofBool, FactStatus.and]
      refine ⟨by simp, by simp; omega, ?_, fun hn => absurd rfl hn⟩
      intro _
      exact ⟨trivial, by omega⟩
    · simp only [h, decide_false, FactStatus.ofBool, FactStatus.and]
      refine ⟨by simp, by simp; omega, ?_, fun hn => absurd rfl hn⟩
      intro _
      exact ⟨by omega, by omega⟩
  | negated =>
    by_cases h : share < paid
    · simp [h, FactStatus.and]
    · simp [h, FactStatus.and]
  | undetermined =>
    by_cases h : share < paid
    · simp only [h, decide_true, FactStatus.ofBool, FactStatus.and]
      refine ⟨by simp, by simp; omega, ?_, fun _ => trivial⟩
      intro hn; cases hn
    · simp only [h, decide_false, FactStatus.ofBool, FactStatus.and]
      refine ⟨by simp, by simp; omega, ?_, fun _ => trivial⟩
      intro hn; cases hn

end CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.PropertyAndAffairs
