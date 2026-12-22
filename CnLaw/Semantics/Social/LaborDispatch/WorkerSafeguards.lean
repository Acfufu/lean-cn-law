import CnLaw.Kernel.Organization
import CnLaw.Semantics.Social.LaborContract.Editions

/-!
# 《中华人民共和国劳动合同法》劳务派遣中的合同记载、连续用工与报酬保障
2012 年修正，2013-07-01 施行。第 58 至 63 条节录。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html

逐项核查同一劳动者在同一派遣关系中的事实。主体关系未确认或证据矛盾时，
范围参数不得填成立。各项仅判断所问条件，不推断合同效力、责任或处罚。
-/

namespace CnLaw.Semantics.Social.LaborDispatch.WorkerSafeguards
open CnLaw CnLaw.Organization CnLaw.Organization.FactStatus
open CnLaw.Semantics.Social.LaborContract.Editions

/-- 已确认适用才报告各项结果。 -/
@[legal_auxiliary "将三值输入中未获确认的适用范围统一投影为待核"]
private def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = established then result else undetermined

/-- 劳动合同中另须载明的用工单位、派遣期限和岗位。 -/
@[legal_model, legal_non_action] inductive Detail where
  | host | assignmentTerm | post
  deriving DecidableEq, Repr

@[legal_model] def details : LegalModel (List Detail) :=
  ⟨{ source := laborContractFamily.source .amended2012 58 "1"
        "还应当载明被派遣劳动者的用工单位以及派遣期限、工作岗位等情况。"
     methods := [.literal]
     conclusion := "三项均为明示记载事项，等字不封闭其他可能的记载要求。"
     scopeNote := "仅取劳动合同中明列的附加事项，不含一般记载事项。" },
   [.host, .assignmentTerm, .post]⟩

@[legal_model] def detailWords : LegalModel.EnumerationMapping details :=
  { entries := [("用工单位", [.host]), ("派遣期限", [.assignmentTerm]), ("工作岗位", [.post])] }

@[legal_model] def recorded :
    LegalModel (FactStatus → (Detail → FactStatus) → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 58 "1"
        "劳务派遣单位与被派遣劳动者订立的劳动合同，除应当载明本法第十七条规定的事项外，还应当载明被派遣劳动者的用工单位以及派遣期限、工作岗位等情况。"
     methods := [.literal]
     conclusion := "在劳动合同本身逐项查明，不用派遣协议的内容补足。"
     scopeNote := "只判断明列附加事项是否齐备，不判断合同整体合规。"
     supporting := [⟨details.reading.source, .relatedProvision, "附加事项的明列范围。"⟩]
     externalFacts := ["本条派遣双方已订立劳动合同，各项是否载入。"] },
   fun scope f => withinScope scope (FactStatus.all (details.expected.map f))⟩

theorem dispatch_details_exact (s : FactStatus) (f : Detail → FactStatus) :
    (recorded.expected s f = established ↔ s = established ∧
      f .host = established ∧ f .assignmentTerm = established ∧ f .post = established) ∧
    (recorded.expected s f = negated ↔ s = established ∧
      (f .host = negated ∨ f .assignmentTerm = negated ∨ f .post = negated)) := by
  simp only [recorded, withinScope, details, List.map, FactStatus.all]
  cases s <;> cases f .host <;> cases f .assignmentTerm <;> cases f .post <;> decide

/-- 分别报告期限是否依岗位需要共同确定、是否命中拆分禁令。 -/
@[legal_model] def agreementTerm :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 59 "2"
        "用工单位应当根据工作岗位的实际需要与劳务派遣单位确定派遣期限，不得将连续用工期限分割订立数个短期劳务派遣协议。"
     methods := [.literal]
     conclusion := "用工单位依岗位需要与派遣单位定期限，仍须独立核对连续用工和拆分订约两个事实。"
     scopeNote := "不自行设定短期的天数，也不从协议数量反推连续用工。"
     externalFacts := ["派遣关系、按岗位实际需要共同定期、连续用工、将该期间分割订立数个短期派遣协议。"] },
   fun scope need continuous splitTerms =>
     (withinScope scope need, withinScope scope (continuous.and splitTerms))⟩

theorem dispatch_split_exact (s n c b : FactStatus) :
    (agreementTerm.expected s n c b).1 = (if s = established then n else undetermined) ∧
    ((agreementTerm.expected s n c b).2 = established ↔
      s = established ∧ c = established ∧ b = established) ∧
    ((agreementTerm.expected s n c b).2 = negated ↔
      s = established ∧ (c = negated ∨ b = negated)) := by
  simp only [agreementTerm, withinScope]
  cases s <;> cases c <;> cases b <;> exact ⟨trivial, by decide, by decide⟩

/-- 禁收费用的两个主体，分别核实其是否向该劳动者收费。 -/
@[legal_model, legal_non_action] inductive Party where
  | agency | host
  deriving DecidableEq, Repr

@[legal_model] def feeParties : LegalModel (List Party) :=
  ⟨{ source := laborContractFamily.source .amended2012 60 "3"
        "劳务派遣单位和用工单位不得向被派遣劳动者收取费用。"
     methods := [.literal]
     conclusion := "禁令分别约束派遣单位与用工单位。"
     scopeNote := "收取对象为被派遣劳动者，不查单位之间的服务费。" },
   [.agency, .host]⟩

@[legal_model] def partyWords : LegalModel.EnumerationMapping feeParties :=
  { entries := [("劳务派遣单位", [.agency]), ("用工单位", [.host])] }

/-- 先按主体报告收费，再判至少一方收费。 -/
@[legal_model] def workerFees :
    LegalModel (FactStatus → (Party → FactStatus) → (Party → FactStatus) × FactStatus) :=
  ⟨{ source := feeParties.reading.source
     methods := [.literal]
     conclusion := "任一方收费就命中禁令，不要求双方同时收费。"
     scopeNote := "汇总不能代替对具体收费人的认定。"
     externalFacts := ["派遣关系、各方向该劳动者收取费用的事实。"] },
   fun scope charged =>
     (fun p => withinScope scope (charged p),
      withinScope scope (FactStatus.all (feeParties.expected.map fun p => (charged p).not)).not)⟩

theorem dispatch_fee_attribution (s : FactStatus) (f : Party → FactStatus) (p : Party) :
    (workerFees.expected s f).1 p = (if s = established then f p else undetermined) ∧
    ((workerFees.expected s f).2 = established ↔
      s = established ∧ (f .agency = established ∨ f .host = established)) ∧
    ((workerFees.expected s f).2 = negated ↔
      s = established ∧ f .agency = negated ∧ f .host = negated) := by
  refine ⟨rfl, ?_⟩
  simp only [workerFees, feeParties, List.map, FactStatus.all]
  cases s <;> cases f .agency <;> cases f .host <;> decide

/-- 用工单位所在地标准适用的两个方面。 -/
@[legal_model, legal_non_action] inductive Aspect where
  | pay | conditions
  deriving DecidableEq, Repr

@[legal_model] def localAspects : LegalModel (List Aspect) :=
  ⟨{ source := laborContractFamily.source .amended2012 61 "1"
        "被派遣劳动者享有的劳动报酬和劳动条件，按照用工单位所在地的标准执行。"
     methods := [.literal]
     conclusion := "报酬与劳动条件均在地域标准范围内。"
     scopeNote := "只列跨地区派遣所查事项。" },
   [.pay, .conditions]⟩

@[legal_model] def aspectWords : LegalModel.EnumerationMapping localAspects :=
  { entries := [("劳动报酬", [.pay]), ("劳动条件", [.conditions])] }

/-- 触发地域规则与命中任一不符合情形分别返回。 -/
@[legal_model] def localStandards :
    LegalModel (FactStatus → FactStatus → (Aspect → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 61 "1"
        "劳务派遣单位跨地区派遣劳动者的，被派遣劳动者享有的劳动报酬和劳动条件，按照用工单位所在地的标准执行。"
     methods := [.literal]
     conclusion := "跨地区即触发，任一方面明确不合用工单位所在地标准即可识别不符。"
     scopeNote := "未跨地区只排除本条触发，不推定其他标准已满足。"
     supporting := [⟨localAspects.reading.source, .relatedProvision, "分别核对两个方面。"⟩]
     externalFacts := ["派遣关系、是否跨地区、各方面是否符合用工单位所在地标准。"] },
   fun scope cross meets =>
     (withinScope scope cross, withinScope scope
       (cross.and (FactStatus.all (localAspects.expected.map meets)).not))⟩

theorem dispatch_local_exact (s c : FactStatus) (f : Aspect → FactStatus) :
    (localStandards.expected s c f).1 = (if s = established then c else undetermined) ∧
    ((localStandards.expected s c f).2 = established ↔
      s = established ∧ c = established ∧ (f .pay = negated ∨ f .conditions = negated)) ∧
    ((localStandards.expected s c f).2 = negated ↔
      s = established ∧ (c = negated ∨ (f .pay = established ∧ f .conditions = established))) := by
  refine ⟨rfl, ?_⟩
  simp only [localStandards, localAspects, List.map, FactStatus.all]
  cases s <;> cases c <;> cases f .pay <;> cases f .conditions <;> decide

/-- 工资调整机制的触发和未履行。 -/
@[legal_model] def adjustment :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 62 "1.5"
        "（五）连续用工的，实行正常的工资调整机制。"
     methods := [.literal]
     conclusion := "连续用工触发用工单位的机制义务，已实行时义务仍曾触发。"
     scopeNote := "不从某次工资未上涨推定机制不存在。"
     supporting := [⟨laborContractFamily.source .amended2012 62 "1"
        "用工单位应当履行下列义务", .relatedProvision, "统领句确定义务人。"⟩]
     externalFacts := ["派遣关系、连续用工、用工单位已实行正常工资调整机制。"] },
   fun scope continuous implemented =>
     (withinScope scope continuous, withinScope scope (continuous.and implemented.not))⟩

theorem dispatch_adjustment_exact (s c i : FactStatus) :
    (adjustment.expected s c i).1 = (if s = established then c else undetermined) ∧
    ((adjustment.expected s c i).2 = established ↔
      s = established ∧ c = established ∧ i = negated) ∧
    ((adjustment.expected s c i).2 = negated ↔
      s = established ∧ (c = negated ∨ i = established)) := by
  cases s <;> cases c <;> cases i <;> decide

/-- 同一连续期间，未拆分不能免去工资调整义务，实行机制也不能消除拆分事实。 -/
theorem dispatch_continuity_independent (n b i : FactStatus) :
    (agreementTerm.expected established n established b).2 = b ∧
    adjustment.expected established established i = (established, i.not) := by
  cases b <;> cases i <;> exact ⟨rfl, rfl⟩

/-- 无内部同类岗位劳动者时的当地参照岗位。 -/
@[legal_model, legal_non_action] inductive LocalPost where
  | same | similar
  deriving DecidableEq, Repr

@[legal_model] def localPosts : LegalModel (List LocalPost) :=
  ⟨{ source := laborContractFamily.source .amended2012 63 "1"
        "用工单位无同类岗位劳动者的，参照用工单位所在地相同或者相近岗位劳动者的劳动报酬确定。"
     methods := [.literal]
     conclusion := "当地相同或相近岗位均列为参照对象。"
     scopeNote := "不自行指定二者的先后顺序。" },
   [.same, .similar]⟩

@[legal_model] def postWords : LegalModel.EnumerationMapping localPosts :=
  { entries := [("相同", [.same]), ("相近", [.similar])] }

/-- 同一项报酬安排在两种基准下的事实。只有适用路径的证据参与结论。 -/
@[legal_model] structure PayEvidence where
  sameMethod : FactStatus
  localReference : LocalPost → FactStatus

@[legal_model] def payTest : LegalModel (FactStatus → FactStatus → PayEvidence → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 63 "1"
        "用工单位应当按照同工同酬原则，对被派遣劳动者与本单位同类岗位的劳动者实行相同的劳动报酬分配办法。用工单位无同类岗位劳动者的，参照用工单位所在地相同或者相近岗位劳动者的劳动报酬确定。"
     methods := [.literal]
     conclusion := "有内部同类岗位劳动者时查分配办法，无时查当地参照。内部情况待核时不选路径。"
     scopeNote := "只核本款比较方法，不能据此认定实发金额必须相等。"
     supporting := [⟨localPosts.reading.source, .relatedProvision, "当地参照对象。"⟩]
     externalFacts := ["派遣关系、用工单位有同类岗位劳动者、实行相同分配办法、按各类当地岗位报酬参照确定。"] },
   fun scope internal e => withinScope scope (match internal with
     | .established => e.sameMethod
     | .negated => (FactStatus.all (localPosts.expected.map fun p => (e.localReference p).not)).not
     | .undetermined => .undetermined)⟩

theorem dispatch_internal_method (e : PayEvidence) :
    payTest.expected established established e = e.sameMethod ∧
    payTest.expected established undetermined e = undetermined := ⟨rfl, rfl⟩

theorem dispatch_local_reference (e : PayEvidence) :
    (payTest.expected established negated e = established ↔
      e.localReference .same = established ∨ e.localReference .similar = established) ∧
    (payTest.expected established negated e = negated ↔
      e.localReference .same = negated ∧ e.localReference .similar = negated) := by
  simp only [payTest, localPosts, List.map, FactStatus.all]
  cases e.localReference .same <;> cases e.localReference .similar <;> decide

/-- 两份文书分别负担报酬条款合规要求。 -/
@[legal_model, legal_non_action] inductive Document where
  | contract | agreement
  deriving DecidableEq, Repr

@[legal_model] def documents : LegalModel (List Document) :=
  ⟨{ source := laborContractFamily.source .amended2012 63 "2"
        "劳务派遣单位与被派遣劳动者订立的劳动合同和与用工单位订立的劳务派遣协议，载明或者约定的向被派遣劳动者支付的劳动报酬应当符合前款规定。"
     methods := [.literal]
     conclusion := "劳动合同与派遣协议各有独立的报酬要求。"
     scopeNote := "只列明受约束的文书。" },
   [.contract, .agreement]⟩

@[legal_model] def documentWords : LegalModel.EnumerationMapping documents :=
  { entries := [("劳动合同", [.contract]), ("劳务派遣协议", [.agreement])] }

@[legal_model] def payTerms :
    LegalModel (FactStatus → FactStatus → (Document → PayEvidence) →
      (Document → FactStatus) × FactStatus) :=
  ⟨{ source := documents.reading.source
     methods := [.literal, .systematic]
     conclusion := "对同一用工单位，按前款同一路径分别核对两份文书，再查是否均符合。"
     scopeNote := "仅核已订两份文书的报酬安排，不证明实际履行。"
     supporting := [⟨payTest.reading.source, .relatedProvision, "前款的报酬比较规则。"⟩]
     externalFacts := ["两份文书属于该派遣关系、有内部同类岗位劳动者、各文书报酬安排的比较事实。"] },
   fun scope internal evidence =>
     let check := fun d => payTest.expected scope internal (evidence d)
     (check, FactStatus.all (documents.expected.map check))⟩

theorem dispatch_documents_exact (s i : FactStatus) (f : Document → PayEvidence) :
    (payTerms.expected s i f).1 .contract = payTest.expected s i (f .contract) ∧
    (payTerms.expected s i f).1 .agreement = payTest.expected s i (f .agreement) ∧
    (payTerms.expected s i f).2 =
      (payTest.expected s i (f .contract)).and (payTest.expected s i (f .agreement)) := by
  simp only [payTerms, documents, List.map, FactStatus.all, and_established, and_self]

theorem dispatch_documents_pending (s i : FactStatus) (f : Document → PayEvidence)
    (h : s ≠ established ∨ i = undetermined) :
    (payTerms.expected s i f).2 = undetermined ∧
    ∀ d, (payTerms.expected s i f).1 d = undetermined := by
  cases s <;> cases i <;> first | exact ⟨rfl, fun _ => rfl⟩ | simp_all

/-- 仅改变内部有无同类岗位劳动者，当地相近岗位参照不能替代内部相同分配办法。 -/
theorem dispatch_comparator_switch (same : FactStatus) :
    let e : PayEvidence := ⟨negated, fun p => if p = .similar then established else same⟩
    payTest.expected established established e = negated ∧
    payTest.expected established negated e = established := by
  cases same <;> exact ⟨rfl, rfl⟩

example : (payTerms.expected established established fun d =>
    ⟨if d = .contract then established else negated, fun _ => undetermined⟩).2 = negated := rfl

-- 逐条锁定主引与辅引，空列表也参与核对。
example :
    [details.reading, recorded.reading, agreementTerm.reading, feeParties.reading, workerFees.reading,
      localAspects.reading, localStandards.reading, adjustment.reading, localPosts.reading,
      payTest.reading, documents.reading, payTerms.reading].map (fun r =>
        let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
        (pos r.source, r.supporting.map fun x => pos x.source)) =
    [((58,"1"), []), ((58,"1"), [(58,"1")]), ((59,"2"), []), ((60,"3"), []), ((60,"3"), []),
     ((61,"1"), []), ((61,"1"), [(61,"1")]), ((62,"1.5"), [(62,"1")]),
     ((63,"1"), []), ((63,"1"), [(63,"1")]), ((63,"2"), []), ((63,"2"), [(63,"1")])] := rfl
