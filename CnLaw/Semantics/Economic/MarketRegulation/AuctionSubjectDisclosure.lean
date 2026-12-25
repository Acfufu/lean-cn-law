import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国拍卖法》拍卖标的、瑕疵告知与瑕疵责任

2015 年 4 月 24 日第二次修正，原文取自 `corpus/auction_law.md`。
覆盖第 6、7、8、18、27、28、33、41、42、43、58、61 条。

只作构成要件与责任分配的结构化判断；是否审批、鉴定、评估以及损害数额由外部事实核定。
第 61 条第 3 款的一年期间以依法核定的截止日与请求日比较，不使用固定 365 日近似。
零 `sorry`、`admit`、`native_decide`、自定义 `axiom`；公理仅标准逻辑公理。
-/

namespace CnLaw.Semantics.AuctionSubjectDisclosure

open CnLaw
open CnLaw.LegalModel
open CnLaw.LawSource
open CnLaw.Organization
open CnLaw.TimePeriod (Ymd)

/-! ## 法源 -/

@[legal_source] def art6Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 6, "1"⟩
  quotation := "拍卖标的应当是委托人所有或者依法可以处分的物品或者财产权利。"

@[legal_source] def art7Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 7, "1"⟩
  quotation := "法律、行政法规禁止买卖的物品或者财产权利，不得作为拍卖标的。"

@[legal_source] def art8p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 8, "1"⟩
  quotation := "依照法律或者按照国务院规定需经审批才能转让的物品或者财产权利，在拍卖前，应当依法办理审批手续。"

@[legal_source] def art8p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 8, "2"⟩
  quotation := "委托拍卖的文物，在拍卖前，应当经拍卖人住所地的文物行政管理部门依法鉴定、许可。"

@[legal_source] def art18p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 18, "2"⟩
  quotation := "拍卖人应当向竞买人说明拍卖标的的瑕疵。"

@[legal_source] def art27Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 27, "1"⟩
  quotation := "委托人应当向拍卖人说明拍卖标的的来源和瑕疵。"

@[legal_source] def art28p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 28, "1"⟩
  quotation := "委托人有权确定拍卖标的的保留价并要求拍卖人保密。"

@[legal_source] def art28p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 28, "2"⟩
  quotation := "拍卖国有资产，依照法律或者按照国务院规定需要评估的，应当经依法设立的评估机构评估，并根据评估结果确定拍卖标的的保留价。"

@[legal_source] def art33Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 33, "1"⟩
  quotation := "法律、行政法规对拍卖标的的买卖条件有规定的，竞买人应当具备规定的条件。"

@[legal_source] def art41Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 41, "1"⟩
  quotation := "委托人委托拍卖物品或者财产权利，应当提供身份证明和拍卖人要求提供的拍卖标的的所有权证明或者依法可以处分拍卖标的的证明及其他资料。"

@[legal_source] def art42Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 42, "1"⟩
  quotation := "拍卖人应当对委托人提供的有关文件、资料进行核实。拍卖人接受委托的，应当与委托人签订书面委托拍卖合同。"

@[legal_source] def art43p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 43, "2"⟩
  quotation := "鉴定结论与委托拍卖合同载明的拍卖标的状况不相符的，拍卖人有权要求变更或者解除合同。"

@[legal_source] def art58Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 58, "1"⟩
  quotation := "委托人违反本法第六条的规定，委托拍卖其没有所有权或者依法不得处分的物品或者财产权利的，应当依法承担责任。拍卖人明知委托人对拍卖的物品或者财产权利没有所有权或者依法不得处分的，应当承担连带责任。"

@[legal_source] def art61p1Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 61, "1"⟩
  quotation := "拍卖人、委托人违反本法第十八条第二款、第二十七条的规定，未说明拍卖标的的瑕疵，给买受人造成损害的，买受人有权向拍卖人要求赔偿；属于委托人责任的，拍卖人有权向委托人追偿。"

@[legal_source] def art61p2Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 61, "2"⟩
  quotation := "拍卖人、委托人在拍卖前声明不能保证拍卖标的的真伪或者品质的，不承担瑕疵担保责任。"

@[legal_source] def art61p3Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 61, "3"⟩
  quotation := "因拍卖标的存在瑕疵未声明的，请求赔偿的诉讼时效期间为一年，自当事人知道或者应当知道权利受到损害之日起计算。"

@[legal_source] def art61p4Text : SourceText where
  provision := ⟨.registered "auction_law", "2015-04-24", 61, "4"⟩
  quotation := "因拍卖标的存在缺陷造成人身、财产损害请求赔偿的诉讼时效期间，适用《中华人民共和国产品质量法》和其他法律的有关规定。"

/-! ## 第 6、7 条 拍卖标的适格 -/

/-- 委托人所有或者依法可以处分，二者之一成立即可。 -/
@[legal_model] def subjectRights (owned lawfulDisposal : FactStatus) : FactStatus :=
  owned.or lawfulDisposal

theorem subjectRights_iff (o d : FactStatus) :
    subjectRights o d = .established ↔
      o = .established ∨ d = .established := by
  cases o <;> cases d <;> decide

/-- 第 6 条的权利基础与第 7 条的禁止买卖同时判断。 -/
@[legal_model] def subjectEligible (owned lawfulDisposal prohibited : FactStatus) :
    FactStatus :=
  (subjectRights owned lawfulDisposal).and prohibited.not

theorem subjectEligible_iff (o d p : FactStatus) :
    subjectEligible o d p = .established ↔
      (o = .established ∨ d = .established) ∧ p = .negated := by
  unfold subjectEligible
  rw [FactStatus.and_eq_established_iff, subjectRights_iff]
  cases p <;> simp [FactStatus.not]

@[legal_auxiliary "三值合取在右项为否定时为否定"]
theorem and_negated_right (a : FactStatus) : a.and .negated = .negated := by
  cases a <;> rfl

/-- 禁止买卖的标的，无论权属如何均不适格。 -/
theorem prohibited_subject_ineligible (o d : FactStatus) :
    subjectEligible o d .established = .negated := by
  unfold subjectEligible
  exact and_negated_right _

theorem no_right_no_disposal_ineligible (p : FactStatus) :
    subjectEligible .negated .negated p = .negated := by
  cases p <;> decide

/-! ## 第 8 条 审批与文物鉴定许可 -/

/-- 需要审批时，已依法办理审批为满足；不需要审批时视为不障碍。 -/
@[legal_model] def approvalSatisfied (requiresApproval approved : FactStatus) : FactStatus :=
  requiresApproval.not.or approved

theorem approvalSatisfied_iff (r a : FactStatus) :
    approvalSatisfied r a = .established ↔
      r = .negated ∨ a = .established := by
  cases r <;> cases a <;> decide

/-- 审批义务违反：需要审批而未获批准。 -/
@[legal_model] def approvalViolation (requiresApproval approved : FactStatus) : FactStatus :=
  requiresApproval.and approved.not

theorem approvalViolation_iff (r a : FactStatus) :
    approvalViolation r a = .established ↔
      r = .established ∧ a = .negated := by
  unfold approvalViolation
  rw [FactStatus.and_eq_established_iff]
  cases a <;> simp [FactStatus.not]

/-- 文物拍卖须经住所地文物行政管理部门依法鉴定、许可。 -/
@[legal_model] def relicApprovalSatisfied (isRelic appraised licensed : FactStatus) :
    FactStatus :=
  isRelic.not.or (appraised.and licensed)

theorem relicApprovalSatisfied_iff (i a l : FactStatus) :
    relicApprovalSatisfied i a l = .established ↔
      i = .negated ∨ (a = .established ∧ l = .established) := by
  unfold relicApprovalSatisfied
  cases i <;> cases a <;> cases l <;> decide

/-! ## 第 18、27 条 瑕疵说明义务 -/

/-- 客观上存在瑕疵而未向竞买人说明，构成第 18 条第二款的违反。 -/
@[legal_model] def auctioneerNondisclosure (defect explained : FactStatus) : FactStatus :=
  defect.and explained.not

theorem auctioneerNondisclosure_iff (d e : FactStatus) :
    auctioneerNondisclosure d e = .established ↔
      d = .established ∧ e = .negated := by
  unfold auctioneerNondisclosure
  rw [FactStatus.and_eq_established_iff]
  cases e <;> simp [FactStatus.not]

/-- 委托人未向拍卖人说明拍卖标的的来源，或者标的存在瑕疵而未向拍卖人说明，构成第 27 条的违反。 -/
@[legal_model] def principalNondisclosure
    (originExplained defect defectExplained : FactStatus) : FactStatus :=
  originExplained.not.or (defect.and defectExplained.not)

theorem principalNondisclosure_iff (o d e : FactStatus) :
    principalNondisclosure o d e = .established ↔
      o = .negated ∨ (d = .established ∧ e = .negated) := by
  unfold principalNondisclosure
  cases o <;> cases d <;> cases e <;> decide

/-- 即使拍卖标的不存在瑕疵，委托人未向拍卖人说明来源的，仍构成第 27 条的违反。 -/
theorem principal_unexplained_origin_without_defect_breaches (e : FactStatus) :
    principalNondisclosure .negated .negated e = .established := by
  unfold principalNondisclosure
  cases e <;> decide

/-! ## 第 28 条 国有资产评估与保留价 -/

/-- 需评估的国有资产，经依法设立的评估机构评估后方满足评估要件。 -/
@[legal_model] def evaluationSatisfied (needsEvaluation evaluated : FactStatus) : FactStatus :=
  needsEvaluation.not.or evaluated

theorem evaluationSatisfied_iff (n e : FactStatus) :
    evaluationSatisfied n e = .established ↔
      n = .negated ∨ e = .established := by
  cases n <;> cases e <;> decide

/-- 需要评估却未评估时，保留价确定要件不满足。 -/
theorem missing_evaluation_fails (needs : FactStatus) :
    evaluationSatisfied needs .negated = needs.not := by
  cases needs <;> rfl

/-! ## 第 33 条 竞买人特别条件 -/

/-- 法律、行政法规有特别买卖条件时，竞买人须具备该条件。 -/
@[legal_model] def bidderConditionSatisfied (specialRequired met : FactStatus) : FactStatus :=
  specialRequired.not.or met

theorem bidderConditionSatisfied_iff (r m : FactStatus) :
    bidderConditionSatisfied r m = .established ↔
      r = .negated ∨ m = .established := by
  cases r <;> cases m <;> decide

/-! ## 第 41、42 条 委托材料与书面合同 -/

/-- 身份证明、权属或处分证明、其他资料三项均须提供。 -/
@[legal_model] def principalDocuments (identity ownershipOrDisposal otherMaterials : FactStatus) :
    FactStatus :=
  identity.and (ownershipOrDisposal.and otherMaterials)

theorem principalDocuments_iff (i o m : FactStatus) :
    principalDocuments i o m = .established ↔
      i = .established ∧ o = .established ∧ m = .established := by
  unfold principalDocuments
  simp [FactStatus.and_eq_established_iff]

theorem missing_identity_fails (o m : FactStatus) :
    principalDocuments .negated o m = .negated := by
  cases o <;> cases m <;> decide

/-- 接受委托的，应当签订书面委托拍卖合同。 -/
@[legal_model] def acceptanceFormalized (accepted writtenContract : FactStatus) : FactStatus :=
  accepted.not.or writtenContract

theorem acceptanceFormalized_iff (a w : FactStatus) :
    acceptanceFormalized a w = .established ↔
      a = .negated ∨ w = .established := by
  cases a <;> cases w <;> decide

theorem accepted_without_writing_fails (a : FactStatus) :
    acceptanceFormalized a .negated = a.not := by
  cases a <;> rfl

/-! ## 第 43 条 鉴定不符的变更或解除 -/

/-- 鉴定结论与合同载明状况不符时，拍卖人取得要求变更或解除合同的救济。 -/
@[legal_model] def discrepancyRemedy (discrepancy remedy : FactStatus) : FactStatus :=
  discrepancy.not.or remedy

theorem discrepancyRemedy_iff (d r : FactStatus) :
    discrepancyRemedy d r = .established ↔
      d = .negated ∨ r = .established := by
  cases d <;> cases r <;> decide

/-! ## 第 58 条 无权处分与拍卖人连带责任 -/

/-- 委托人没有所有权或者依法不得处分而委托拍卖，承担责任。 -/
@[legal_model] def principalSubjectLiability (wrongfulDisposal : FactStatus) : FactStatus :=
  wrongfulDisposal

theorem principalSubjectLiability_iff (w : FactStatus) :
    principalSubjectLiability w = .established ↔ w = .established := Iff.rfl

/-- 拍卖人明知委托人无权或不得处分的，承担连带责任。 -/
@[legal_model] def auctioneerJointLiability (wrongfulDisposal auctioneerKnew : FactStatus) :
    FactStatus :=
  wrongfulDisposal.and auctioneerKnew

theorem auctioneerJointLiability_iff (w k : FactStatus) :
    auctioneerJointLiability w k = .established ↔
      w = .established ∧ k = .established :=
  FactStatus.and_eq_established_iff w k

theorem auctioneer_unaware_no_joint_liability (w : FactStatus) :
    auctioneerJointLiability w .negated = .negated := by
  cases w <;> rfl

/-! ## 第 61 条 瑕疵损害赔偿、免责声明与一年时效 -/

/-- 未说明瑕疵且给买受人造成损害的赔偿责任基础。 -/
@[legal_model] def defectDamages (nondisclosure damage : FactStatus) : FactStatus :=
  nondisclosure.and damage

theorem defectDamages_iff (n d : FactStatus) :
    defectDamages n d = .established ↔
      n = .established ∧ d = .established :=
  FactStatus.and_eq_established_iff n d

/-- 损害成立且属于委托人责任时，拍卖人取得向委托人的追偿权。 -/
@[legal_model] def auctioneerRecourse (damages principalResponsible : FactStatus) :
    FactStatus :=
  damages.and principalResponsible

theorem auctioneerRecourse_iff (d p : FactStatus) :
    auctioneerRecourse d p = .established ↔
      d = .established ∧ p = .established :=
  FactStatus.and_eq_established_iff d p

/-- 拍卖前声明不能保证真伪或品质的，不承担瑕疵担保责任。 -/
@[legal_model] def warrantyLiability (defect disclaimer : FactStatus) : FactStatus :=
  defect.and disclaimer.not

theorem warrantyLiability_iff (d s : FactStatus) :
    warrantyLiability d s = .established ↔
      d = .established ∧ s = .negated := by
  unfold warrantyLiability
  rw [FactStatus.and_eq_established_iff]
  cases s <;> simp [FactStatus.not]

theorem disclaimer_excludes_warranty (d : FactStatus) :
    warrantyLiability d .established = .negated := by
  cases d <;> decide

/-- 一年期间的依法核定截止日。
    输入为知道或者应当知道权利受到损害之日，以及依法核定的期间截止日；
    对应日为周年当日，遇闰年 2 月 29 日等无对应日情形按月末核定，
    法定休假日顺延、中止与中断等调整一并由外部依法核定后反映在截止日中。
    不使用固定 365 日近似。 -/
@[legal_model] def limitationWithin (deadline claimDay : Ymd) : FactStatus :=
  if claimDay.toOrdinal ≤ deadline.toOrdinal then .established else .negated

theorem limitationWithin_iff (deadline claimDay : Ymd) :
    limitationWithin deadline claimDay = .established ↔
      claimDay.toOrdinal ≤ deadline.toOrdinal := by
  unfold limitationWithin
  by_cases h : claimDay.toOrdinal ≤ deadline.toOrdinal <;> simp [h]

/-- 瑕疵赔偿请求须同时有未说明、损害，且请求日不晚于依法核定的期间截止日。 -/
@[legal_model] def defectClaim (nondisclosure damage : FactStatus)
    (deadline claimDay : Ymd) : FactStatus :=
  (defectDamages nondisclosure damage).and (limitationWithin deadline claimDay)

theorem defectClaim_iff (n d : FactStatus) (deadline claimDay : Ymd) :
    defectClaim n d deadline claimDay = .established ↔
      n = .established ∧ d = .established ∧
        claimDay.toOrdinal ≤ deadline.toOrdinal := by
  unfold defectClaim
  rw [FactStatus.and_eq_established_iff, defectDamages_iff, limitationWithin_iff]
  constructor
  · intro h; exact ⟨h.1.1, h.1.2, h.2⟩
  · intro h; exact ⟨⟨h.1, h.2.1⟩, h.2.2⟩

/-- 请求日晚于依法核定的期间截止日的，时效要件不成立。 -/
theorem claim_after_one_year_barred (n d : FactStatus) (deadline claimDay : Ymd)
    (h : deadline.toOrdinal < claimDay.toOrdinal) :
    defectClaim n d deadline claimDay = .negated := by
  unfold defectClaim limitationWithin
  have h' : ¬ claimDay.toOrdinal ≤ deadline.toOrdinal := by omega
  simp [h']
  exact and_negated_right _

/-- 周年边界对照（《民法典》第 200、202 条公历对应日规则）：
    2023-03-01 起算的一年期间至 2024-03-01 届满，两日相隔 366 日（2024 年为闰年），
    2024-03-01 即周年对应日仍为期间最后一日，次日 2024-03-02 起超期。 -/
theorem anniversary_in_leap_year :
    (⟨2023, 3, 1⟩ : Ymd).toOrdinal + 366 = (⟨2024, 3, 1⟩ : Ymd).toOrdinal ∧
    (⟨2023, 3, 1⟩ : Ymd).addYearsClamped? 1 = some ⟨2024, 3, 1⟩ ∧
    defectClaim .established .established ⟨2024, 3, 1⟩ ⟨2024, 3, 1⟩ = .established ∧
    defectClaim .established .established ⟨2024, 3, 1⟩ ⟨2024, 3, 2⟩ = .negated := by
  decide

/-! ## 法源与模型登记 -/

@[legal_model] def moduleJudgments :=
  (subjectRights, subjectEligible, approvalSatisfied, approvalViolation,
   relicApprovalSatisfied, auctioneerNondisclosure, principalNondisclosure,
   evaluationSatisfied, bidderConditionSatisfied, principalDocuments,
   acceptanceFormalized, discrepancyRemedy, principalSubjectLiability,
   auctioneerJointLiability, defectDamages, auctioneerRecourse, warrantyLiability,
   limitationWithin, defectClaim)

@[legal_model] def statuteModel :=
  LegalModel.mk
    { source := art6Text, methods := [.literal, .systematic]
      supporting :=
        [⟨art7Text, .relatedProvision, "第七条排除法律、行政法规禁止买卖的标的。"⟩,
         ⟨art8p1Text, .relatedProvision, "第八条第一款规定需审批标的的拍卖前审批手续。"⟩,
         ⟨art8p2Text, .relatedProvision, "第八条第二款规定文物拍卖的鉴定、许可。"⟩,
         ⟨art18p2Text, .relatedProvision, "第十八条第二款规定拍卖人向竞买人说明瑕疵的义务。"⟩,
         ⟨art27Text, .relatedProvision, "第二十七条规定委托人向拍卖人说明来源和瑕疵的义务。"⟩,
         ⟨art28p2Text, .relatedProvision, "第二十八条第二款规定国有资产拍卖的评估与保留价确定。"⟩,
         ⟨art33Text, .relatedProvision, "第三十三条规定竞买人应具备法律、行政法规规定的特别条件。"⟩,
         ⟨art41Text, .relatedProvision, "第四十一条列举委托人应提供的材料。"⟩,
         ⟨art42Text, .relatedProvision, "第四十二条规定核实资料与书面委托拍卖合同。"⟩,
         ⟨art43p2Text, .relatedProvision, "第四十三条第二款规定鉴定不符时变更或解除合同的救济。"⟩,
         ⟨art58Text, .relatedProvision, "第五十八条规定无权处分时委托人责任与拍卖人明知时的连带责任。"⟩,
         ⟨art61p1Text, .relatedProvision, "第六十一条第一款规定瑕疵未说明的赔偿责任与追偿。"⟩,
         ⟨art61p2Text, .relatedProvision, "第六十一条第二款规定拍卖前免责声明。"⟩,
         ⟨art61p3Text, .relatedProvision, "第六十一条第三款规定一年诉讼时效。"⟩]
      conclusion := "拍卖标的须为委托人所有或者依法可以处分，且不得为法律、行政法规禁止买卖的标的；需审批才能转让的应在拍卖前办理审批，文物委托拍卖还须经住所地文物行政部门鉴定、许可。拍卖人应向竞买人说明瑕疵，委托人应向拍卖人说明来源和瑕疵；国有资产需评估的应经依法设立的评估机构评估并据以确定保留价。竞买人应具备法律、行政法规对标的规定的特别条件；委托人应提供身份证明、权属或处分证明及其他资料，拍卖人核实后接受委托的应签订书面合同，鉴定结论与合同不符时可要求变更或解除。委托人无权处分的应承担责任，拍卖人明知的承担连带责任；未说明瑕疵造成损害的，买受人可向拍卖人要求赔偿，属委托人责任的拍卖人可追偿；拍卖前声明不能保证真伪或品质的免除瑕疵担保责任，瑕疵赔偿请求权时效为一年。"
      scopeNote := "只判要件组合、期间与责任归属，不裁定赔偿数额、行政处分或产品质量法上的缺陷责任；第 19 条保管义务、第 35 条查阅权等程序性权利不在此判，第 61 条第四款交由产品质量法及其他法律调整。"
      assumptions := ["各项事实按三值输入，缺证保持待定", "一年期间以依法核定的截止日与请求日比较，不使用固定 365 日；周年对应日、月末缺日、法定休假日顺延及中止中断由外部依法核定", "评估、鉴定、审批是否依法由外部事实核定"]
      externalFacts := ["标的是否为委托人所有或依法可以处分、是否属禁止买卖范围", "是否需审批、是否批准，是否文物及是否经鉴定许可", "委托人是否说明标的来源、是否存在瑕疵、是否说明瑕疵、是否造成损害及损害数额", "国有资产是否需评估、是否已经评估", "竞买人是否具备特别条件、委托人是否提供材料", "知道或者应当知道权利受到损害之日、依法核定的时效期间截止日与请求日"] }
    moduleJudgments

end CnLaw.Semantics.AuctionSubjectDisclosure
