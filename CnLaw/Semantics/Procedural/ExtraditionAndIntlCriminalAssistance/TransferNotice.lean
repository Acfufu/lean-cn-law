import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.IntlAssistancePropertyTransferAndSupplementary

/-!
# 向外国移管被判刑人时的意愿核实、会同决定与书面通知
《中华人民共和国国际刑事司法协助法》第58、59条，各一款两句。2018-10-26 公布施行。
https://qspfw.moe.gov.cn/html/sublaws/20181031/14504.html
以同一移管事项为范围。只核对截至观察时仍待履行的事项及安排权限，不判断逾期、移管效力或责任。
-/

namespace CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.TransferNotice

open CnLaw CnLaw.Organization
open CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.IntlAssistancePropertyTransferAndSupplementary

/-- 核查栏目。派员栏表示有无安排权限，其余栏表示是否尚欠履行。 -/
@[legal_model, legal_non_action] inductive Field where
  | willingness | delegation | jointDecision | stateCopy | personCopy
  deriving DecidableEq, Repr

@[legal_model] def verification : LegalModel (List Field) :=
  LegalModel.literal
    ⟨⟨.registered "cn_09_010", "2018-10-26", .ordinary 58, "1"⟩,
     "主管机关应当对被判刑人的移管意愿进行核实。外国请求派员对被判刑人的移管意愿进行核实的，主管机关可以作出安排。"⟩
    "主管机关负核实义务。" "本栏核对第58条首句，不以外国请求派员为前提。" [.willingness]

@[legal_model] def verificationMap : LegalModel.EnumerationMapping verification :=
  verification.mapAtoms [("主管机关应当对被判刑人的移管意愿进行核实", .willingness)]

@[norm_projection] def verificationProjection : LegalModel.EnumerationProjection verification :=
  verificationMap.statement .duty "主管机关"
    (paragraphRelations := [.duty, .permission])
    (decode := verificationMap.decodeExact "对被判刑人的移管意愿进行核实" "主管机关应当对被判刑人的移管意愿进行核实")
    (wrongActors := ["对外联系机关"])
    (variants := [(fun s => s.replace "移管意愿" "国籍", none)])

@[legal_model] def delegation : LegalModel (List Field) :=
  art58ConsentVerification.withExpected [.delegation] "外国请求派员核实的，主管机关可安排。"

@[legal_model] def delegationMap : LegalModel.EnumerationMapping delegation :=
  delegation.mapAtoms [("外国请求派员对被判刑人的移管意愿进行核实的，主管机关可以作出安排", .delegation)]

@[norm_projection] def delegationProjection : LegalModel.EnumerationProjection delegation :=
  delegationMap.statement .permission "主管机关"
    (paragraphRelations := [.duty, .permission])
    (prerequisites := ["外国请求派员对被判刑人的移管意愿进行核实"])
    (decode := delegationMap.decodeExact "作出安排" "外国请求派员对被判刑人的移管意愿进行核实的，主管机关可以作出安排")
    (wrongActors := ["外国"])
    (variants := [(fun s => s.replace "安排" "决定", none)])

@[legal_model] def decision : LegalModel (List Field) :=
  art59DecisionAndDualWrittenNotice.withExpected [.jointDecision] "任一移管请求事由触发会同决定。"

@[legal_model] def decisionMap : LegalModel.EnumerationMapping decision :=
  decision.mapAtoms [
    ("外国向中华人民共和国提出移管被判刑人的请求的，或者主管机关认为需要向外国提出移管被判刑人的请求的，主管机关应当会同相关主管部门，作出是否同意外国请求或者向外国提出请求的决定", .jointDecision)]

@[norm_projection] def decisionProjection : LegalModel.EnumerationProjection decision :=
  decisionMap.statement .duty "主管机关"
    (paragraphRelations := [.duty, .duty])
    (prerequisites := ["外国向中华人民共和国提出移管被判刑人的请求", "主管机关认为需要向外国提出移管被判刑人的请求"])
    (decode := decisionMap.decodeExact "会同相关主管部门，作出是否同意外国请求或者向外国提出请求的决定"
      "外国向中华人民共和国提出移管被判刑人的请求的，或者主管机关认为需要向外国提出移管被判刑人的请求的，主管机关应当会同相关主管部门，作出是否同意外国请求或者向外国提出请求的决定")
    (wrongActors := ["对外联系机关"])
    (variants := [(fun s => s.replace "会同相关主管部门，" "", none)])

@[legal_model] def recipients : LegalModel (List Field) :=
  art59DecisionAndDualWrittenNotice.withExpected [.stateCopy, .personCopy]
    "同意外国移管请求后，对外联系机关须分别覆盖两方。"

@[legal_model] def recipientsMap : LegalModel.EnumerationMapping recipients :=
  recipients.mapAtoms [
    ("作出同意外国移管请求的决定后，对外联系机关应当书面通知请求国", .stateCopy),
    ("和被判刑人", .personCopy)]

@[norm_projection] def recipientsProjection : LegalModel.EnumerationProjection recipients :=
  recipientsMap.statement .duty "对外联系机关"
    (paragraphRelations := [.duty, .duty])
    (prerequisites := ["作出同意外国移管请求的决定后"])
    (proceduralTiming := some "作出同意外国移管请求的决定后")
    (decode := recipientsMap.decodeParts "和" ["作出同意外国移管请求的决定后，对外联系机关应当", "和"])
    (wrongActors := ["主管机关"])
    (variants := [(fun s => s.replace "书面" "", none), (fun s => s.replace "和被判刑人" "", none)])

/-- 已查明未发生、证据待核、已查明发生及其次序。序号是事件序位，同日可有先后。
时间精度不足以排定先后的记录保留待核。 -/
@[legal_model, legal_non_action] inductive Record where
  | absent | unresolved | occurred (position : Nat)
  deriving DecidableEq, Repr

-- 第59条列明通知对象。下列构造子只编码外部证据，由 notice_cases 逐态检验。
attribute [legal_auxiliary "记录经查未发生的事件，区别于证据不足。"] Record.absent
attribute [legal_auxiliary "保存发生与否或先后待核的证据状态。"] Record.unresolved
attribute [legal_auxiliary "携带已查明的事件序位，供同一事项内比较先后。"] Record.occurred

/-- 同一外国请求对应一次同意决定，通知取对外联系机关向相应对象最后一次书面通知。
会同决定栏指对应请求事项是否已经会同决定，决定内容另核。 -/
@[legal_model] structure File where
  verified : FactStatus
  delegationRequest : FactStatus
  foreignTransferRequest : FactStatus
  domesticNeed : FactStatus
  decidedJointly : FactStatus
  approval : Record
  toState : Record
  toPerson : Record

/-- 第59条后句。决定尚未作出时，此句尚无待履行义务。决定已作出时，
仅有早于或同时的通知仍欠履行。 -/
@[legal_model] def outstanding : LegalModel (Record → Record → FactStatus) :=
  recipients.withExpected (fun approval notice =>
    match approval, notice with
    | .absent, _ => .negated
    | .unresolved, _ => .undetermined
    | .occurred _, .unresolved => .undetermined
    | .occurred _, .absent => .established
    | .occurred a, .occurred n => if a < n then .negated else .established)
    "同意决定后才计入该对象的书面通知。" "未查明同意决定或必要的先后关系时保留待定。"

@[legal_model] def review : LegalModel (File → Field → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_09_010", "2018-10-26", .ordinary 59, "1"⟩,
     "外国向中华人民共和国提出移管被判刑人的请求的，或者主管机关认为需要向外国提出移管被判刑人的请求的，主管机关应当会同相关主管部门，作出是否同意外国请求或者向外国提出请求的决定。作出同意外国移管请求的决定后，对外联系机关应当书面通知请求国和被判刑人。"⟩
    "派员安排权限、核实待办、会同决定待办及两方书面通知待办分别核查。"
    "已作同意决定即核查通知，不能用会同程序欠缺抹去通知事项。仅依第58、59条。"
    (fun f field =>
      let check := art58ConsentVerification.expected f.verified f.delegationRequest
      match field with
      | .willingness => check.1.not
      | .delegation => check.2
      | .jointDecision => (f.foreignTransferRequest.or f.domesticNeed).and f.decidedJointly.not
      | .stateCopy => outstanding.expected f.approval f.toState
      | .personCopy => outstanding.expected f.approval f.toPerson)
    (supporting := [art58ConsentVerification.asRelatedSupport "第58条第1款两句分别处理核实与安排。"])
    (externalFacts := ["主管机关核实情况、派员及移管请求、国内提出请求的必要性判断、会同决定情况、同意决定与两方书面通知的证据及序位。"])

/-- 任意会同及通知记录下，外方即使已请求派员，主管机关仍负核实义务。 -/
theorem verification_and_permission (f : File) :
    (review.expected f .willingness = .established ↔ f.verified = .negated) ∧
    (review.expected f .willingness = .negated ↔ f.verified = .established) ∧
    (review.expected f .willingness = .undetermined ↔ f.verified = .undetermined) ∧
    review.expected f .delegation = f.delegationRequest :=
  ⟨FactStatus.not_eq_established_iff _, FactStatus.not_eq_negated_iff _,
    FactStatus.not_eq_undetermined_iff _, rfl⟩

/-- 仅派员请求不能产生会同决定义务，也不能抵销未履行的核实义务。 -/
theorem delegation_only (f : File) (h : f.delegationRequest = .established)
    (v : f.verified = .negated) (r : f.foreignTransferRequest = .negated)
    (n : f.domesticNeed = .negated) :
    review.expected f .delegation = .established ∧
    review.expected f .willingness = .established ∧
    review.expected f .jointDecision = .negated := by
  refine ⟨h, (verification_and_permission f).1.mpr v, ?_⟩
  change (f.foreignTransferRequest.or f.domesticNeed).and f.decidedJointly.not = _
  rw [r, n]
  rfl

theorem decision_outstanding_iff (f : File) :
    (review.expected f .jointDecision = .established ↔
      (f.foreignTransferRequest = .established ∨ f.domesticNeed = .established) ∧
        f.decidedJointly = .negated) ∧
    (review.expected f .jointDecision = .negated ↔
      (f.foreignTransferRequest = .negated ∧ f.domesticNeed = .negated) ∨
        f.decidedJointly = .established) ∧
    (review.expected f .jointDecision = .undetermined ↔
      ¬ (f.foreignTransferRequest = .negated ∧ f.domesticNeed = .negated) ∧
      f.decidedJointly ≠ .established ∧
      ((f.foreignTransferRequest ≠ .established ∧ f.domesticNeed ≠ .established) ∨
        f.decidedJointly = .undetermined)) := by
  cases h : f.foreignTransferRequest <;> cases k : f.domesticNeed <;>
    cases j : f.decidedJointly <;>
    simp [review, LegalModel.literal, h, k, j, FactStatus.and, FactStatus.or, FactStatus.not]

/-- 未发生与证据不足分开。已决定后，仅能证实未通知或最后通知不晚于决定才确定尚欠。 -/
theorem notice_cases (a n : Record) :
    (outstanding.expected a n = .established ↔
      ∃ i, a = .occurred i ∧ (n = .absent ∨ ∃ j, n = .occurred j ∧ j ≤ i)) ∧
    (outstanding.expected a n = .negated ↔
      a = .absent ∨ ∃ i j, a = .occurred i ∧ n = .occurred j ∧ i < j) ∧
    (outstanding.expected a n = .undetermined ↔
      a = .unresolved ∨ ((∃ i, a = .occurred i) ∧ n = .unresolved)) := by
  cases a <;> cases n <;>
    simp [outstanding, LegalModel.withExpected, Nat.not_lt]
  split <;> simp_all <;> omega

/-- 对任意证据状态，分别以对应对象的记录核查，另一方的通知不能代替。 -/
theorem recipient_records (f : File) :
    review.expected f .stateCopy = outstanding.expected f.approval f.toState ∧
    review.expected f .personCopy = outstanding.expected f.approval f.toPerson :=
  ⟨rfl, rfl⟩

/-- 假定同意决定存在，两份书面通知可以不同序，也可以同时作出。 -/
theorem both_after_iff (f : File) (i : Nat) (h : f.approval = .occurred i) :
    review.expected f .stateCopy = .negated ∧ review.expected f .personCopy = .negated ↔
      (∃ s, f.toState = .occurred s ∧ i < s) ∧
      (∃ p, f.toPerson = .occurred p ∧ i < p) := by
  rw [(recipient_records f).1, (recipient_records f).2]
  simp [h, (notice_cases _ _).2.1]

/-- 把有先后证据的书面通知送入既有第59条模型，刻画已同意时的合并结论。 -/
theorem approved_procedure_iff (f : File) (i : Nat) (h : f.approval = .occurred i) :
    (art59DecisionAndDualWrittenNotice.expected
      ⟨f.decidedJointly, .established, (review.expected f .stateCopy).not,
        (review.expected f .personCopy).not⟩).2 = .established ↔
      f.decidedJointly = .established ∧
      (∃ s, f.toState = .occurred s ∧ i < s) ∧
      (∃ p, f.toPerson = .occurred p ∧ i < p) := by
  rw [art59_dual_written_notice_iff _ rfl, ← both_after_iff f i h]
  simp [FactStatus.not_eq_established_iff]

/-- 即使会同程序尚有争议，只向请求国作出事后书面通知仍欠本人一份。 -/
theorem state_only (f : File) (i j : Nat) (a : f.approval = .occurred i)
    (s : f.toState = .occurred j) (later : i < j) (p : f.toPerson = .absent) :
    review.expected f .stateCopy = .negated ∧ review.expected f .personCopy = .established := by
  rw [(recipient_records f).1, (recipient_records f).2]
  exact ⟨(notice_cases f.approval f.toState).2.1.mpr (.inr ⟨i, j, a, s, later⟩),
    (notice_cases f.approval f.toPerson).1.mpr ⟨i, a, .inl p⟩⟩

/-- 同序不满足“后”，紧随决定的下一事件满足。 -/
theorem same_position (i : Nat) :
    outstanding.expected (.occurred i) (.occurred i) = .established ∧
    outstanding.expected (.occurred i) (.occurred (i + 1)) = .negated := by
  simp [outstanding, LegalModel.withExpected]

example :
    let f : File := ⟨.negated, .established, .negated, .established, .negated,
      .absent, .unresolved, .absent⟩
    review.expected f .willingness = .established ∧
    review.expected f .delegation = .established ∧
    review.expected f .jointDecision = .established ∧
    review.expected { f with domesticNeed := .undetermined } .jointDecision = .undetermined ∧
    review.expected { f with foreignTransferRequest := .undetermined } .jointDecision = .established ∧
    review.expected { f with decidedJointly := .established } .jointDecision = .negated ∧
    review.expected f .stateCopy = .negated ∧ review.expected f .personCopy = .negated := by
  decide

example :
    let f : File := ⟨.established, .negated, .established, .undetermined, .established,
      .occurred 7, .occurred 8, .occurred 6⟩
    review.expected f .stateCopy = .negated ∧ review.expected f .personCopy = .established ∧
    review.expected { f with toPerson := .occurred 8 } .personCopy = .negated ∧
    review.expected { f with toPerson := .absent } .personCopy = .established ∧
    review.expected { f with toPerson := .unresolved } .personCopy = .undetermined ∧
    review.expected { f with approval := .unresolved } .stateCopy = .undetermined := by
  decide

end CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.TransferNotice
