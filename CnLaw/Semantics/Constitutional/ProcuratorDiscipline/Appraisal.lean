import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitutional.ProcuratorDiscipline.AssessmentAndReview

/-!
# 《中华人民共和国检察官法》第40至42条　本院检察官考核
2019-04-23 修订，2019-10-01 施行。最高检全文
https://www.spp.gov.cn/spp/gyssshmhsh/201904/t20190423_440081.shtml

按第39条限定为同一院对本院检察官的同一次考核。先查委员会，再查方法与内容。
外部核实名册、身份和考核材料，矛盾材料不得作为已核事实。复核另接第44条。
-/
namespace CnLaw.Semantics.ProcuratorDiscipline.Appraisal

open CnLaw CnLaw.LegalModel CnLaw.Organization

@[legal_model] def sizes : LegalModel (List Nat) :=
  LegalModel.literal (CnLaw.LawSource.SourceText.inEdition ⟨"cn_02_027", "2019-04-23"⟩ (.ordinary 40) "1"
    "检察官考评委员会的组成人员为五至九人。")
    "五人和九人均在范围内，六人、八人亦可。"
    "按完整名册去重计人，不按到会人数计算。" [5, 6, 7, 8, 9]

@[legal_model] def sizeTerms : EnumerationMapping sizes :=
  sizes.mapSingleExplicit "检察官考评委员会的组成人员为五至九人" [5, 6, 7, 8, 9]

@[norm_projection] def sizeProjection : EnumerationProjection sizes :=
  sizeTerms.statement .composition "检察官考评委员会"
    (decode := sizeTerms.decodeWrapped "检察官考评委员会的" "")
    (quantityConstraint := some "五至九人")
    (wrongActors := ["检察官惩戒委员会"])
    (variants := [(fun _ => "组成人员为五至八人", none)])

@[legal_model, legal_non_action] inductive Chair where
  | localChief | other
  deriving DecidableEq

attribute [legal_auxiliary "已核实主任并非本院检察长的反例，身份待核用 none 表示"]
  Chair.other

@[legal_model] def chairs : LegalModel (List Chair) :=
  LegalModel.literal (CnLaw.LawSource.SourceText.inEdition ⟨"cn_02_027", "2019-04-23"⟩ (.ordinary 40) "2"
    "检察官考评委员会主任由本院检察长担任。")
    "主任须为本院检察长。" "仅查主任，身份未核时保留待定。" [.localChief]

@[legal_model] def chairTerms : EnumerationMapping chairs :=
  chairs.mapSingleExplicit "检察官考评委员会主任由本院检察长担任" [.localChief]

@[norm_projection] def chairProjection : EnumerationProjection chairs :=
  chairTerms.statement .composition "检察官考评委员会主任"
    (decode := chairTerms.decodeWrapped "检察官考评委员会主任" "")
    (wrongActors := ["检察官惩戒委员会主任"])
    (variants := [(fun _ => "由上级人民检察院检察长担任", none)])

@[legal_auxiliary "缺证与已核实但不在名单内的值分开处理"]
private def listed {α : Type} [DecidableEq α] (xs : List α) : Option α → FactStatus
  | none => .undetermined
  | some a => FactStatus.ofBool (decide (a ∈ xs))

@[legal_model] def committee : LegalModel (Option Nat → Option Chair → FactStatus) :=
  chairs.withExpected (fun n c => (listed sizes.expected n).and (listed chairs.expected c))
    "第40条两款合查，人数合规和主任适格缺一不可。"

theorem committee_iff (n : Option Nat) (c : Option Chair) :
    committee.expected n c = .established ↔
      (∃ k, n = some k ∧ 5 ≤ k ∧ k ≤ 9) ∧ c = some .localChief := by
  change (listed sizes.expected n).and (listed chairs.expected c) = _ ↔ _
  rw [FactStatus.and_eq_established_iff]
  apply and_congr
  · cases n with
    | none => simp [listed]
    | some k =>
      change FactStatus.ofBool (decide (k ∈ [5,6,7,8,9])) = _ ↔ _
      simp [FactStatus.ofBool_eq_established_iff]
      omega
  · cases c with
    | none => decide
    | some c => cases c <;> decide

theorem committee_rejected_iff (n : Option Nat) (c : Option Chair) :
    committee.expected n c = .negated ↔
      (∃ k, n = some k ∧ (k < 5 ∨ 9 < k)) ∨ c = some .other := by
  change (listed sizes.expected n).and (listed chairs.expected c) = _ ↔ _
  rw [FactStatus.and_eq_negated_iff]
  apply or_congr
  · cases n with
    | none => simp [listed]
    | some k =>
      change FactStatus.ofBool (decide (k ∈ [5,6,7,8,9])) = _ ↔ _
      simp [FactStatus.ofBool_eq_negated_iff]
      omega
  · cases c with
    | none => decide
    | some c => cases c <;> decide

theorem chair_pending (n : Nat) :
    committee.expected (some n) none = .undetermined ↔ 5 ≤ n ∧ n ≤ 9 := by
  have yes := committee_iff (some n) none
  have no := committee_rejected_iff (some n) none
  cases h : committee.expected (some n) none <;> simp [h] at yes no ⊢ <;> omega

theorem unknown_size (c : Option Chair) :
    committee.expected none c = .negated ↔ c = some .other := by
  simpa using committee_rejected_iff none c

@[legal_model, legal_non_action] inductive Standard where
  | comprehensive | objective | fair | combined
  deriving DecidableEq

@[legal_model] def standards : LegalModel (List Standard) :=
  LegalModel.literal (CnLaw.LawSource.SourceText.inEdition ⟨"cn_02_027", "2019-04-23"⟩ (.ordinary 41) "1"
    "对检察官的考核，应当全面、客观、公正，实行平时考核和年度考核相结合。")
    "三项原则与两种考核相结合均须满足。"
    "两类记录并存不能证明已结合。全面性、客观性、公正性须独立核实。"
    [.comprehensive, .objective, .fair, .combined]

@[legal_model] def standardTerms : EnumerationMapping standards :=
  standards.mapSingleExplicit "对检察官的考核，应当全面、客观、公正，实行平时考核和年度考核相结合"
    [.comprehensive, .objective, .fair, .combined]

@[norm_projection] def standardProjection : EnumerationProjection standards :=
  standardTerms.statement .duty "考核主体"
    (decode := standardTerms.decodeExact
      "对检察官的考核应当全面、客观、公正，实行平时考核和年度考核相结合"
      "对检察官的考核，应当全面、客观、公正，实行平时考核和年度考核相结合")
    (wrongActors := ["被考核的检察官"])
    (variants := [(fun _ => "对检察官的考核应当全面、客观、公正，实行年度考核", none)])

@[legal_model] def process : LegalModel ((Standard → FactStatus) → FactStatus) :=
  standards.withExpected (fun f => FactStatus.all (standards.expected.map f))

theorem process_iff (f : Standard → FactStatus) :
    process.expected f = .established ↔ ∀ s, f s = .established := by
  change FactStatus.all ([Standard.comprehensive, .objective, .fair, .combined].map f) = _ ↔ _
  simp only [FactStatus.all_eq_established_iff, List.mem_map, forall_exists_index,
    and_imp, forall_apply_eq_imp_iff₂]
  constructor
  · intro h s
    cases s <;> apply h <;> simp
  · intro h s _
    exact h s

@[legal_model, legal_non_action] inductive Item where
  | performance | ethics | expertise | ability | workStyle | performancePriority
  deriving DecidableEq

@[legal_model] def requirements : LegalModel (List Item) :=
  LegalModel.literal (CnLaw.LawSource.SourceText.inEdition ⟨"cn_02_027", "2019-04-23"⟩ (.ordinary 42) "1"
    "对检察官的考核内容包括：检察工作实绩、职业道德、专业水平、工作能力、工作作风。重点考核检察工作实绩。")
    "五项均须涵盖，另查是否突出实绩。" "仅记录这六项核查结果，允许其他内容，不设分值或权重。"
    [.performance, .ethics, .expertise, .ability, .workStyle, .performancePriority]

@[legal_model] def contentTerms : EnumerationMapping requirements :=
  requirements.mapEntries
    [("对检察官的考核内容包括：检察工作实绩、职业道德、专业水平、工作能力、工作作风",
       [.performance, .ethics, .expertise, .ability, .workStyle]),
     ("重点考核检察工作实绩", [.performancePriority])]

@[norm_projection] def contentProjection : EnumerationProjection requirements :=
  contentTerms.statement .composition "对检察官的考核内容"
    (decode := fun text => do
      guard (text == "包括检察工作实绩、职业道德、专业水平、工作能力、工作作风，重点考核检察工作实绩")
      let items ← contentTerms.decode "对检察官的考核内容包括：检察工作实绩、职业道德、专业水平、工作能力、工作作风"
      let priority ← contentTerms.decode "重点考核检察工作实绩"
      return items ++ priority)
    (wrongActors := ["对法官的考核内容"])
    (variants := [(fun _ => "包括检察工作实绩、职业道德、专业水平、工作能力、工作作风", none)])

-- 只列已经证实的项目。完整核查后仍缺项才据此作否定判断。
@[legal_model] def outstanding : LegalModel (List Item → List Item) :=
  requirements.withExpected (fun seen => requirements.expected.filter fun i => decide (i ∉ seen))
    "逐项列出尚未证实的内容和重点要求，重复记录不能抵销缺项。"

@[legal_model] def content : LegalModel (List Item → Bool → FactStatus) :=
  requirements.withExpected (fun seen exhaustive =>
    if outstanding.expected seen = [] then .established
    else if exhaustive then .negated else .undetermined)
    "全项已证实即满足；否则区分已穷尽核查与仍待补证。"

theorem content_iff (seen : List Item) (done : Bool) :
    content.expected seen done = .established ↔ ∀ i, i ∈ seen := by
  change (if outstanding.expected seen = [] then FactStatus.established
    else if done then .negated else .undetermined) = _ ↔ _
  have eq : outstanding.expected seen = [] ↔ ∀ i, i ∈ seen := by
    change (requirements.expected.filter fun i => decide (i ∉ seen)) = [] ↔ _
    rw [List.filter_eq_nil_iff]
    simp only [decide_eq_true_eq, Decidable.not_not]
    constructor
    · intro h i
      apply h
      cases i <;> decide
    · intro h i _
      exact h i
  cases done <;> simp [eq]

theorem evidence_gap (seen : List Item) (i : Item) (h : i ∉ seen) :
    content.expected seen false = .undetermined ∧ content.expected seen true = .negated := by
  have ne : outstanding.expected seen ≠ [] := by
    intro e
    exact h ((content_iff seen true).mp (by simp [content, withExpected, e]) i)
  simp [content, withExpected, ne]

/-- 限第39条所述本院考核。核查第40至42条，不由此推导结果效力。 -/
@[legal_model] def appraisal :
    LegalModel (Option Nat → Option Chair → (Standard → FactStatus) → List Item → Bool → FactStatus) :=
  requirements.withExpected (fun n c f seen done =>
    (committee.expected n c).and ((process.expected f).and (content.expected seen done)))
    "本院考核逐一核对委员会、考核方式与考核内容。有确定缺陷即报告，未见确定缺陷时保留待核项。"
    "限第40至42条列明的要求，不判断等次或撤销后果。"

theorem appraisal_iff (n : Option Nat) (c : Option Chair) (f : Standard → FactStatus)
    (seen : List Item) (done : Bool) :
    appraisal.expected n c f seen done = .established ↔
      ((∃ k, n = some k ∧ 5 ≤ k ∧ k ≤ 9) ∧ c = some .localChief) ∧
      (∀ s, f s = .established) ∧ ∀ i, i ∈ seen := by
  simp only [appraisal, withExpected, FactStatus.and_eq_established_iff, committee_iff,
    process_iff, content_iff]

theorem appraisal_rejected_iff (n : Option Nat) (c : Option Chair) (f : Standard → FactStatus)
    (seen : List Item) (done : Bool) :
    appraisal.expected n c f seen done = .negated ↔
      ((∃ k, n = some k ∧ (k < 5 ∨ 9 < k)) ∨ c = some .other) ∨
      (∃ s, f s = .negated) ∨ (done = true ∧ ∃ i, i ∉ seen) := by
  have badProcess : process.expected f = .negated ↔ ∃ s, f s = .negated := by
    change FactStatus.all (standards.expected.map f) = _ ↔ _
    rw [FactStatus.all_eq_negated_iff]
    constructor
    · rintro ⟨v, hv, h⟩
      obtain ⟨s, _, rfl⟩ := List.mem_map.mp hv
      exact ⟨s, h⟩
    · rintro ⟨s, h⟩
      exact ⟨_, List.mem_map.mpr ⟨s, by cases s <;> decide, rfl⟩, h⟩
  have badContent : content.expected seen done = .negated ↔ done = true ∧ ∃ i, i ∉ seen := by
    by_cases missing : ∃ i, i ∉ seen
    · obtain ⟨i, hi⟩ := missing
      cases done <;> simp [(evidence_gap seen i hi).1, (evidence_gap seen i hi).2, show ∃ j, j ∉ seen from ⟨i, hi⟩]
    · have allSeen : ∀ i, i ∈ seen := by simpa using missing
      simp [(content_iff seen done).mpr allSeen, missing]
  simp only [appraisal, withExpected, FactStatus.and_eq_negated_iff, committee_rejected_iff,
    badProcess, badContent]

/-- 单做年度考核或两种考核各自孤立，其他条件再好也无法补正。 -/
theorem no_combination (n : Option Nat) (c : Option Chair) (f : Standard → FactStatus)
    (seen : List Item) (done : Bool) (h : f .combined = .negated) :
    appraisal.expected n c f seen done = .negated := by
  exact (appraisal_rejected_iff n c f seen done).mpr (.inr (.inl ⟨.combined, h⟩))

/-- 已核实本人及考核结果且另查异议。即使程序检查全过，也仍可申请复核。 -/
theorem objection_even_if_complete (n : Option Nat) (c : Option Chair)
    (f : Standard → FactStatus) (seen : List Item) (done : Bool) (notice disputed : FactStatus) :
    (appraisal.expected n c f seen done = .established ∧
      (AssessmentAndReview.assessmentReview.expected .established notice disputed).2 = .established) ↔
    ((∃ k, n = some k ∧ 5 ≤ k ∧ k ≤ 9) ∧ c = some .localChief) ∧
      (∀ s, f s = .established) ∧ (∀ i, i ∈ seen) ∧ disputed = .established := by
  rw [appraisal_iff, AssessmentAndReview.assessment_review_eq_disputed]
  simp only [and_assoc]

example : committee.expected (some 4) none = .negated := by decide
example : committee.expected (some 10) (some .localChief) = .negated := by decide
example : committee.expected (some 9) (some .other) = .negated := by decide
example : committee.expected (some 6) none = .undetermined := by decide
example : appraisal.expected (some 9) (some .localChief)
    (fun s => if s = .combined then .negated else .established)
    requirements.expected true = .negated := by decide
example : appraisal.expected (some 5) (some .localChief) (fun _ => .established)
    [.workStyle, .ethics, .performance, .performancePriority, .expertise, .ability] true =
    .established := by decide
example : appraisal.expected (some 9) (some .localChief)
    (fun s => if s = .combined then .undetermined else .established)
    requirements.expected true = .undetermined := by decide
example : appraisal.expected (some 9) (some .localChief) (fun _ => .established)
    [.performance, .ethics, .expertise, .ability, .workStyle, .performance] true =
    .negated := by decide
example : outstanding.expected [.performance, .performancePriority, .performance] =
    [.ethics, .expertise, .ability, .workStyle] := by decide
example : appraisal.expected (some 8) (some .localChief) (fun _ => .established)
    [.performance, .performancePriority] true = .negated ∧
    AssessmentAndReview.assessmentReview.expected .established .negated .established =
      (.negated, .established) := by decide

example : appraisal.expected (some 5) (some .localChief)
    (fun s => if s = .combined then .negated else .established)
    [.performance, .performancePriority] true = .negated := by decide
example : appraisal.expected (some 5) (some .localChief) (fun _ => .established)
    [.performance, .performancePriority] false = .undetermined := by decide

example : sizeProjection.decode "组成人员为五至九人" = some sizes.expected := by decide
example : chairProjection.decode "由本院检察长担任" = some chairs.expected := by decide
example : standardProjection.decode
    "对检察官的考核应当全面、客观、公正，实行平时考核和年度考核相结合" =
    some standards.expected := by decide
example : contentProjection.decode
    "包括检察工作实绩、职业道德、专业水平、工作能力、工作作风，重点考核检察工作实绩" =
    some requirements.expected := by decide
example : contentProjection.decode "包括检察工作实绩、职业道德、专业水平、工作能力、工作作风" =
    none := by decide

end CnLaw.Semantics.ProcuratorDiscipline.Appraisal
