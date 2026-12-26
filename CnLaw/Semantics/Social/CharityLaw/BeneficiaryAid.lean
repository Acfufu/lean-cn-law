import CnLaw.Semantics.Social.CharityLaw.TrustsAndProperty
import CnLaw.Semantics.Social.CharityLaw.InformationDisclosure
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国慈善法》第59、60、81条  选定受益人、告知与资助协议救济

2023-12-29 修正 https://mzt.fj.gov.cn/mgj/flfg/202409/t20240906_6513071.htm
2024-09-05 施行 https://www.mod.gov.cn/gfbw/qwfb/16277105.html
第59、60条以慈善组织为资助方。第81条逐主体核对，也可单独用于慈善信托受托人。
-/

namespace CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid
open CnLaw CnLaw.Organization
open CnLaw.Semantics.CharityFundraising
open CnLaw.Semantics.Social.CharityLaw.TrustsAndProperty
open CnLaw.Semantics.Social.CharityLaw.InformationDisclosure

/-- 逐条标出核对内容。 -/
@[legal_model, legal_non_action] inductive Element where
  | openness | fairness | impartiality | direct | disguised
  | agreement | mutualTerms | purpose | amount | manner
  | care | agreedUse | correction | termination | restitution
  | standard | workflow | practice
  deriving DecidableEq, Repr

@[legal_model] def principles : LegalModel (List Element) :=
  charityBeneficiarySelection.atSource
    (family.source .v2023 59 "1" "慈善组织确定慈善受益人，应当坚持公开、公平、公正的原则")
    [.openness, .fairness, .impartiality] "确定受益人要同时遵守三项原则。" "仅检查原则遵守情况。"

@[legal_model] def principlesMap : LegalModel.EnumerationMapping principles := principles.mapSingleExplicit
  "慈善组织确定慈善受益人，应当坚持公开、公平、公正的原则" [.openness, .fairness, .impartiality]

@[norm_projection] def principlesProjection : LegalModel.EnumerationProjection principles :=
  principlesMap.statement .duty "慈善组织"
    (decode := principlesMap.decodeExact "确定慈善受益人应当坚持公开、公平、公正的原则"
      "慈善组织确定慈善受益人，应当坚持公开、公平、公正的原则")
    (variants := [(fun _ => "确定慈善受益人应当坚持公开、公平的原则", none)])

@[legal_model] def exclusion : LegalModel (List Element) :=
  charityBeneficiarySelection.atSource
    (family.source .v2023 59 "1" "不得指定或者变相指定慈善组织管理人员的利害关系人作为受益人。")
    [.direct, .disguised] "两种指定方式均受禁止。" "仅限管理人员的利害关系人。"

@[legal_model] def exclusionMap : LegalModel.EnumerationMapping exclusion := exclusion.mapAtoms
  [("不得指定", .direct), ("或者变相指定慈善组织管理人员的利害关系人作为受益人", .disguised)]

@[norm_projection] def exclusionProjection : LegalModel.EnumerationProjection exclusion :=
  exclusionMap.statement .prohibition "慈善组织"
    (decode := exclusionMap.decodeChain ["不得指定"])
    (variants := [(fun _ => "不得指定慈善组织管理人员的利害关系人作为受益人", none)])

@[legal_model] def signing : LegalModel (List Element) :=
  LegalModel.literal (family.source .v2023 60 "1"
    "慈善组织根据需要可以与受益人签订协议，明确双方权利义务，约定慈善财产的用途、数额和使用方式等内容。")
    "按需签约，可约定用途、数额和使用方式等。" "不以列举事项齐备为协议成立条件。"
    [.agreement, .mutualTerms, .purpose, .amount, .manner]

@[legal_model] def signingMap : LegalModel.EnumerationMapping signing := signing.mapAtoms
  [("慈善组织根据需要可以与受益人签订协议，", .agreement), ("明确双方权利义务，", .mutualTerms),
   ("约定慈善财产的用途、", .purpose), ("数额和", .amount), ("使用方式等内容", .manner)]

@[norm_projection] def signingProjection : LegalModel.EnumerationProjection signing :=
  signingMap.statement .permission "慈善组织" (prerequisites := ["根据需要"])
    (decode := fun text => signingMap.decodeChain
      ["慈善组织根据需要可以与受益人签订协议，", "明确双方权利义务，", "约定慈善财产的用途、", "数额和"]
      ("慈善组织根据需要" ++ text))

@[legal_model] def stewardship : LegalModel (List Element) :=
  LegalModel.literal (family.source .v2023 60 "2"
    "受益人应当珍惜慈善资助，按照协议使用慈善财产。")
    "珍惜资助，按约使用财产。" "珍惜与否单独评价。" [.care, .agreedUse]

@[legal_model] def stewardshipMap : LegalModel.EnumerationMapping stewardship := stewardship.mapAtoms
  [("受益人应当珍惜慈善资助", .care), ("按照协议使用慈善财产", .agreedUse)]

@[norm_projection] def stewardshipProjection : LegalModel.EnumerationProjection stewardship :=
  stewardshipMap.statement .duty "受益人" (decode := stewardshipMap.decodeSplit "，" "受益人" "")

@[legal_model] def cure : LegalModel (List Element) :=
  beneficiaryAgreementRemedy.atSource
    (family.source .v2023 60 "2"
      "受益人未按照协议使用慈善财产或者有其他严重违反协议情形的，慈善组织有权要求其改正")
    [.correction] "两类事由择一即有权要求改正。"

@[legal_model] def cureMap : LegalModel.EnumerationMapping cure := cure.mapAtoms
  [("受益人未按照协议使用慈善财产或者有其他严重违反协议情形的，慈善组织有权要求其改正", .correction)]

@[norm_projection] def cureProjection : LegalModel.EnumerationProjection cure :=
  cureMap.statement .right "慈善组织"
    (prerequisites := ["受益人未按照协议使用慈善财产或者有其他严重违反协议情形"])
    (decode := cureMap.decodeExact "有权要求受益人改正"
      "受益人未按照协议使用慈善财产或者有其他严重违反协议情形的，慈善组织有权要求其改正")
    (variants := [(fun _ => "有权解除协议", none)])

@[legal_model] def recovery : LegalModel (List Element) :=
  beneficiaryAgreementRemedy.atSource
    (family.source .v2023 60 "2"
      "受益人拒不改正的，慈善组织有权解除协议并要求受益人返还财产。")
    [.termination, .restitution] "拒不改正后有权解除协议并要求返还财产。"
    (supporting := [⟨cure.reading.source, .relatedProvision, "前句限定应改正的事项。"⟩])

@[legal_model] def recoveryMap : LegalModel.EnumerationMapping recovery := recovery.mapAtoms
  [("受益人拒不改正的，慈善组织有权解除协议并", .termination), ("要求受益人返还财产", .restitution)]

@[norm_projection] def recoveryProjection : LegalModel.EnumerationProjection recovery :=
  recoveryMap.statement .right "慈善组织" (prerequisites := ["受益人拒不改正"])
    (decode := fun text => recoveryMap.decodeChain ["受益人拒不改正的，慈善组织有权解除协议并"]
      ("受益人拒不改正的，慈善组织" ++ text))
    (variants := [(fun _ => "有权解除协议", none)])

@[legal_model] def notice : LegalModel (List Element) :=
  beneficiaryStandardsNotice.atSource
    (family.source .v2023 81 "1" "慈善组织、慈善信托的受托人应当向受益人告知其资助标准、工作流程和工作规范等信息。")
    [.standard, .workflow, .practice]

@[legal_model] def noticeMap : LegalModel.EnumerationMapping notice := notice.mapAtoms
  [("慈善组织、慈善信托的受托人应当向受益人告知其资助标准、", .standard), ("工作流程和", .workflow), ("工作规范等信息", .practice)]

@[norm_projection] def noticeProjection : LegalModel.EnumerationProjection notice :=
  noticeMap.statement .duty "慈善组织、慈善信托的受托人"
    (decode := fun text => noticeMap.decodeChain
      ["慈善组织、慈善信托的受托人应当向受益人告知其资助标准、", "工作流程和"]
      ("慈善组织、慈善信托的受托人应当" ++ text))
    (wrongActors := ["慈善组织"])

/-- 第59条。直接或变相指定均指向管理人员的利害关系人，单有关系不等于指定。 -/
@[legal_model] def selection : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal charityBeneficiarySelection.reading.source
    "逐项审查公开、公平、公正及两种指定方式与利害关系的交集。"
    "只核对本条，不判协议效力。"
    (fun o f j related direct disguised =>
      charityBeneficiarySelection.expected (o.and (f.and j)) (related.and (direct.or disguised)))
    (externalFacts := ["三项原则的遵守情况、与管理人员的利害关系、直接指定和变相指定。"])

theorem selection_status (o f j r d v : FactStatus) :
    (selection.expected o f j r d v = .established ↔
      (o = .established ∧ f = .established ∧ j = .established) ∧
      (r = .negated ∨ d = .negated ∧ v = .negated)) ∧
    (selection.expected o f j r d v = .negated ↔
      (o = .negated ∨ f = .negated ∨ j = .negated) ∨
      r = .established ∧ (d = .established ∨ v = .established)) := by
  simpa only [selection, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, FactStatus.or_eq_established_iff]
    using art59_beneficiary_selection_iff (o.and (f.and j)) (r.and (d.or v))

/-- 第81条。按告知对象逐人录入，分别列出缺项与待查项。 -/
@[legal_model] structure Notices where
  standard : FactStatus
  workflow : FactStatus
  practice : FactStatus

@[legal_model] def noticeReview : LegalModel (Notices → FactStatus × List Element × List Element) :=
  notice.withExpected (fun x =>
    let entries := notice.expected.zip [x.standard, x.workflow, x.practice]
    let items := fun status => (entries.filter fun p => p.2 == status).map Prod.fst
    (beneficiaryStandardsNotice.expected x.standard x.workflow x.practice,
      items .negated, items .undetermined))
    "逐人核对三类明列信息，区分漏告与待查。" "只查明列三类，不穷尽其他信息。"

theorem notice_review_status (s w p : FactStatus) :
    noticeReview.expected ⟨s,w,p⟩ =
      (if s = .negated ∨ w = .negated ∨ p = .negated then .negated
       else if s = .established ∧ w = .established ∧ p = .established then .established
       else .undetermined,
       (if s = .negated then [.standard] else []) ++
       (if w = .negated then [.workflow] else []) ++ (if p = .negated then [.practice] else []),
       (if s = .undetermined then [.standard] else []) ++
       (if w = .undetermined then [.workflow] else []) ++
       (if p = .undetermined then [.practice] else [])) := by
  cases s <;> cases w <;> cases p <;> decide

/-- 第60条第1款。仅在已知协议约定了同一结算口径下的上限或定额时使用。
exact 待核表示两者择一尚不清楚。金额单位为分，none 为实际用量待查。 -/
@[legal_model] def amountMismatch : LegalModel (Nat → FactStatus → Option Nat → FactStatus) :=
  LegalModel.literal signing.reading.source
    "超额均不符，等额均符合，少用只在约定必须用足时不符。"
    "仅比较已到核算节点的约定用量，不设法定限额或法定最低额。"
    (fun limit exact used =>
      match used with
      | none => .undetermined
      | some n => if limit < n then .established else if n < limit then exact else .negated)
    (externalFacts := ["约定金额、是否必须用足、同口径实用金额。"])

theorem amount_status (limit n : Nat) (e : FactStatus) :
    (amountMismatch.expected limit e (some n) = .established ↔
      n > limit ∨ n < limit ∧ e = .established) ∧
    (amountMismatch.expected limit e (some n) = .negated ↔
      n = limit ∨ n < limit ∧ e = .negated) ∧
    amountMismatch.expected limit e none = .undetermined := by
  simp only [amountMismatch, LegalModel.literal]
  by_cases h : limit < n
  · simp [h, show ¬ n < limit by omega, show n ≠ limit by omega]
  · by_cases k : n < limit
    · simp [h, k, show n ≠ limit by omega]
    · simp [show n = limit by omega]

/-- 按约使用的各类偏离。无某类约束且已查明时相应偏离为否。
其他数额条款可直接录入其偏离判断，未知不能填否。 -/
@[legal_model] structure UseFacts where
  offPurpose : FactStatus
  offAmount : FactStatus
  offMethod : FactStatus
  otherDeparture : FactStatus

@[legal_model] structure Aid where
  need : FactStatus
  agreement : FactStatus
  care : FactStatus
  useFacts : UseFacts
  otherSerious : FactStatus
  refusal : FactStatus

@[legal_model] structure Assessment where
  signingBasis : FactStatus
  careObserved : FactStatus
  agreementAndMisuse : FactStatus
  mayDemandCorrection : FactStatus
  mayTerminateAndSeekReturn : FactStatus
  deriving DecidableEq

/-- 第60条。签约需要与实际协议分开；拒不改正须针对同一可要求改正事项。 -/
@[legal_model] def assess : LegalModel (Aid → Assessment) :=
  LegalModel.literal beneficiaryAgreementRemedy.reading.source
    "分别报告按需签约依据、珍惜资助、协议下的使用偏离及两阶段请求权。"
    "无协议仅排除此协议救济。珍惜资助的评价本身不替代使用偏离或其他严重违约。"
    (fun x =>
      let u := x.useFacts
      let misuse := FactStatus.any [u.offPurpose, u.offAmount, u.offMethod, u.otherDeparture]
      let rights := beneficiaryAgreementRemedy.expected ⟨x.agreement, misuse, x.otherSerious, x.refusal⟩
      ⟨x.need, x.care, x.agreement.and misuse, rights.1, rights.2⟩)
    (supporting := [⟨signing.reading.source, .relatedProvision, "按需签约及使用约束的来源。"⟩])
    (externalFacts := ["需要、有效协议、珍惜资助、各项使用偏离、其他严重违约及拒不改正。"])

theorem assessment_status (x : Aid) :
    let u := x.useFacts
    let deviation := u.offPurpose.or (u.offAmount.or (u.offMethod.or u.otherDeparture))
    let cause := deviation.or x.otherSerious
    assess.expected x = ⟨x.need, x.care, x.agreement.and deviation,
      x.agreement.and cause, (x.agreement.and cause).and x.refusal⟩ := by
  have hn : x.useFacts.otherDeparture.or .negated = x.useFacts.otherDeparture := by
    cases x.useFacts.otherDeparture <;> rfl
  simp only [assess, LegalModel.literal, FactStatus.any, hn, beneficiaryAgreementRemedy]

/-- 同一笔资助的金额取证。已选择本接口时直接从金额推导偏离，不另收数额结论。 -/
@[legal_model] structure Account where
  need : FactStatus
  agreement : FactStatus
  care : FactStatus
  offPurpose : FactStatus
  limitFen : Nat
  mustUseFull : FactStatus
  usedFen : Option Nat
  offMethod : FactStatus
  otherDeparture : FactStatus
  otherSerious : FactStatus
  refusal : FactStatus

@[legal_model] def settle : LegalModel (Account → Assessment) :=
  assess.withExpected
    (fun a => assess.expected ⟨a.need, a.agreement, a.care,
      ⟨a.offPurpose, amountMismatch.expected a.limitFen a.mustUseFull a.usedFen,
       a.offMethod, a.otherDeparture⟩, a.otherSerious, a.refusal⟩)
    "从实际金额及其余事实判断要求改正、解除并请求返还的权利。"
    "只适用于上限或定额争议，不计算返还数额。"

/-- 结算只替换数额偏离的证据来源。其他严重违约可触发改正，但不据此认定使用偏离。 -/
theorem settlement_status (a : Account) :
    let amount := amountMismatch.expected a.limitFen a.mustUseFull a.usedFen
    let deviation := a.offPurpose.or (amount.or (a.offMethod.or a.otherDeparture))
    let correction := a.agreement.and (deviation.or a.otherSerious)
    settle.expected a = ⟨a.need, a.care, a.agreement.and deviation,
      correction, correction.and a.refusal⟩ := by
  exact assessment_status ⟨a.need, a.agreement, a.care,
    ⟨a.offPurpose, amountMismatch.expected a.limitFen a.mustUseFull a.usedFen,
      a.offMethod, a.otherDeparture⟩, a.otherSerious, a.refusal⟩

/-- 任意数额与其余证据下，独立刻画两阶段权利的肯定和排除条件。 -/
theorem settlement_rights (a : Account) :
    let badAmount := match a.usedFen with
      | none => False
      | some n => n > a.limitFen ∨ n < a.limitFen ∧ a.mustUseFull = .established
    let goodAmount := match a.usedFen with
      | none => False
      | some n => n = a.limitFen ∨ n < a.limitFen ∧ a.mustUseFull = .negated
    let trigger := a.agreement = .established ∧
      ((a.offPurpose = .established ∨ badAmount ∨
        a.offMethod = .established ∨ a.otherDeparture = .established) ∨ a.otherSerious = .established)
    let excluded := a.agreement = .negated ∨
      ((a.offPurpose = .negated ∧ goodAmount ∧
        a.offMethod = .negated ∧ a.otherDeparture = .negated) ∧ a.otherSerious = .negated)
    let y := settle.expected a
    (y.mayDemandCorrection = .established ↔ trigger) ∧
    (y.mayDemandCorrection = .negated ↔ excluded) ∧
    (y.mayTerminateAndSeekReturn = .established ↔ trigger ∧ a.refusal = .established) ∧
    (y.mayTerminateAndSeekReturn = .negated ↔ excluded ∨ a.refusal = .negated) := by
  simp only [settlement_status,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]
  cases a.usedFen with
  | none => simp [amountMismatch, LegalModel.literal]
  | some n =>
    have h := amount_status a.limitFen n a.mustUseFull
    simp only [h.1, h.2.1, iff_self, and_self]

/-- 其他事由未查清也不妨碍按已证明的超额要求改正。拒绝与否只影响第二阶段。 -/
theorem over_limit (a : Account) (n : Nat) (valid : a.agreement = .established)
    (used : a.usedFen = some n) (over : a.limitFen < n) :
    (settle.expected a).mayDemandCorrection = .established ∧
    (settle.expected a).mayTerminateAndSeekReturn = a.refusal := by
  simp only [settlement_status, amountMismatch,
    LegalModel.literal, valid, used, ite_eq_left over]
  cases a.offPurpose <;> cases a.refusal <;> constructor <;> rfl

-- 同一上限，刚好用满、超一分待核拒绝、超一分已拒绝。
example : (settle.expected ⟨.established, .established, .negated, .negated, 10000,
    .undetermined, some 10000, .negated, .negated, .negated, .established⟩).mayDemandCorrection =
    .negated := by decide
example : settle.expected ⟨.undetermined, .established, .established, .negated, 10000,
    .negated, some 10001, .negated, .negated, .negated, .undetermined⟩ =
    ⟨.undetermined, .established, .established, .established, .undetermined⟩ := by decide
example : (settle.expected ⟨.negated, .established, .established, .negated, 10000,
    .negated, some 10001, .negated, .negated, .negated, .established⟩).mayTerminateAndSeekReturn =
    .established := by decide

-- 少一分，上限、定额和性质待核三种结果。
example : amountMismatch.expected 10000 .negated (some 9999) = .negated ∧
    amountMismatch.expected 10000 .established (some 9999) = .established ∧
    amountMismatch.expected 10000 .undetermined (some 9999) = .undetermined := by decide

-- 金额未知，其他严重违约独立成立。排除拒不改正时仍可要求改正。
example : settle.expected ⟨.established, .established, .undetermined, .negated, 0,
    .established, none, .negated, .negated, .established, .negated⟩ =
    ⟨.established, .undetermined, .undetermined, .established, .negated⟩ := by decide

example : selection.expected .established .established .established
    .established .negated .established = .negated ∧
    selection.expected .established .established .established
    .established .negated .negated = .established := by decide

example : noticeReview.expected ⟨.established, .negated, .undetermined⟩ =
    (.negated, [.workflow], [.practice]) := by decide

/-- 少用时若排除了其他事由，协议对数额的约束性质会改变两阶段救济。 -/
theorem shortfall (n limit : Nat) (h : n < limit) (exact refusal need care : FactStatus) :
    settle.expected ⟨need, .established, care, .negated, limit, exact, some n,
      .negated, .negated, .negated, refusal⟩ =
      ⟨need, care, exact, exact, exact.and refusal⟩ := by
  simp only [settlement_status, amountMismatch,
    LegalModel.literal, ite_eq_right (show ¬ limit < n by omega), ite_eq_left h]
  cases exact <;> rfl

-- 尚不能确认协议时，即使账目超额并已拒绝改正，仍须查清协议。
example : (settle.expected ⟨.established, .undetermined, .established, .negated, 10000,
    .negated, some 10001, .negated, .negated, .negated, .established⟩).mayTerminateAndSeekReturn =
    .undetermined := by decide
example : (settle.expected ⟨.established, .negated, .established, .negated, 10000,
    .negated, some 10001, .negated, .negated, .negated, .established⟩).mayDemandCorrection =
    .negated := by decide

end CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid
