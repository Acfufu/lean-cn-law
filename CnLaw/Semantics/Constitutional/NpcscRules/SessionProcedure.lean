import CnLaw.Semantics.Constitutional.NpcscRules.Proceedings

/-!
# 《中华人民共和国全国人民代表大会常务委员会议事规则》会议程序
2022-06-24 第二次修正，2022-06-25 施行。沿用 Proceedings 的版别与质询提出条件。
https://www.hmo.gov.cn/2026/08/21/ARTIN8oeMqeizcyhnc952f5I260821.shtml

第19、30条查议案材料、提交时间和撤回，第35条区分两类报告，
第40至42条区分质询案记载、审议和答复。否定只针对所查条件，未核事实保留未定。
-/

namespace CnLaw.Semantics.NpcscRules.SessionProcedure
open CnLaw CnLaw.Organization

/-- 已提交议案的时间要求是否满足或不适用。提前日数为开会日减提交日。 -/
@[legal_model] def filingTime : LegalModel (FactStatus → Option Int → FactStatus) :=
  ⟨{ source := family.source .amended2022 19 "1" "提请常务委员会会议审议的议案，应当在会议召开十日前提交常务委员会。"
     supporting := [⟨family.source .amended2022 19 "2" "临时召集的常务委员会会议不适用前款规定。", .relatedProvision, "临时召集仅排除第一款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "提前满十日即满足时间要求，临时召集不受此限。"
     scopeNote := "只查提前量，不推定会后提交可以参加已结束的审议。"
     externalFacts := ["临时召集事实和依法核定的提前日数，负数表示开会后。"] },
   fun temporary days => temporary.or (match days with
     | none => .undetermined
     | some d => FactStatus.ofBool (decide (10 ≤ d)))⟩

theorem npcsc_filing_cutoff (d : Int) (t : FactStatus) :
    filingTime.expected t (some d) = (if d > 9 then .established else t) := by
  by_cases h : d > 9
  · have hd : 10 ≤ d := by omega
    cases t <;> simp [filingTime, h, hd] <;> rfl
  · have hd : ¬ 10 ≤ d := by omega
    cases t <;> simp [filingTime, h, hd] <;> rfl

theorem npcsc_missing_lead (t : FactStatus) :
    filingTime.expected t none =
      if t = .established then .established else .undetermined := by
  cases t <;> rfl

/-- 文本和说明均须在提案时提出。 -/
@[legal_model] def filing : LegalModel (FactStatus → Option Int → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .amended2022 19 "3" "向常务委员会提出议案，应当同时提出议案文本和说明。"
     supporting := [⟨filingTime.reading.source, .relatedProvision, "普通提交期限。"⟩,
       ⟨family.source .amended2022 19 "2" "临时召集的常务委员会会议不适用前款规定。", .relatedProvision, "临时召集的例外范围。"⟩]
     methods := [.literal, .systematic]
     conclusion := "临时召集不免除同时提出文本和说明的要求。"
     scopeNote := "限已向常委会提交、提请会议审议的议案，不决定列入议程。" },
   fun t d text explanation => (filingTime.expected t d).and (text.and explanation)⟩

theorem npcsc_extraordinary_materials (d : Option Int) (x y : FactStatus) :
    filing.expected .established d x y = .established ↔
      x = .established ∧ y = .established := by
  change FactStatus.established.and (x.and y) = _ ↔ _
  rw [FactStatus.established_and, FactStatus.and_eq_established_iff]

theorem npcsc_regular_filing (d : Int) (x y : FactStatus) :
    filing.expected .negated (some d) x y = .established ↔
      9 < d ∧ x = .established ∧ y = .established := by
  simp only [filing, FactStatus.and_eq_established_iff, npcsc_filing_cutoff]
  by_cases h : 9 < d <;> simp [h]

example : [9, 10, 11].map (fun d => filing.expected .negated (some d) .established .established) =
    [.negated, .established, .established] := by decide

/-- 依次核对列入议程、提案人在交付表决前要求撤回、委员长会议同意该请求。 -/
@[legal_model] def termination : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .amended2022 30 "1" "列入常务委员会会议议程的议案，在交付表决前，提案人要求撤回的，经委员长会议同意，对该议案的审议即行终止。"
     methods := [.literal]
     conclusion := "三项齐备即行终止审议，单方请求不足。"
     scopeNote := "只查本条终止事由，不推断其他原因能否终止。" },
   fun listed timelyRequest consent => listed.and (timelyRequest.and consent)⟩

theorem npcsc_withdrawal_trigger (l r c : FactStatus) :
    termination.expected l r c = .established ↔
      l = .established ∧ r = .established ∧ c = .established := by
  simp only [termination, FactStatus.and_eq_established_iff]

/-- 审议意见交办后，有关机关的研究处理及书面反馈。 -/
@[legal_model] def feedback : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .amended2022 35 "1" "常务委员会组成人员对各项报告的审议意见交由有关机关研究处理。有关机关应当将研究处理情况向常务委员会提出书面报告。"
     methods := [.literal]
     conclusion := "研究处理并向常委会书面报告处理情况，两项均须核实。"
     scopeNote := "限收到审议意见的有关机关，不以另有决议为条件。" },
   fun handled writtenToStanding => handled.and writtenToStanding⟩

theorem npcsc_feedback_written (h w : FactStatus) :
    feedback.expected h w = .established ↔ h = .established ∧ w = .established :=
  FactStatus.and_eq_established_iff h w

/-- 已作决议并已向常委会报告执行情况。比较同一时间轴上的截止日和报告日序号。 -/
@[legal_model] def executionTime : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := family.source .amended2022 35 "2" "常务委员会认为必要的时候，可以对有关报告作出决议。有关机关应当在决议规定的期限内，将执行决议的情况向常务委员会报告。"
     methods := [.literal]
     conclusion := "按决议规定的期限核对，截止当日仍在期限内。"
     scopeNote := "仅查截止界限，不决定是否有必要作出决议，也不设统一天数。"
     externalFacts := ["同一纪元下已核定的截止日和实际报告日，期限起点及顺延另核。"] },
   fun deadline reported => match deadline, reported with
     | some last, some day => FactStatus.ofBool (decide (day ≤ last))
     | _, _ => .undetermined⟩

theorem npcsc_execution_cutoff (last day : Nat) :
    executionTime.expected (some last) (some day) =
      if last < day then .negated else .established := by
  by_cases h : last < day
  · simp [executionTime, h, Nat.not_le.mpr h, FactStatus.ofBool]
  · simp [executionTime, h, Nat.le_of_not_gt h, FactStatus.ofBool]

theorem npcsc_execution_neighbors (n : Nat) :
    [n, n+1, n+2].map (fun d => executionTime.expected (some (n+1)) (some d)) =
      [.established, .established, .negated] := by
  simp [npcsc_execution_cutoff]

theorem npcsc_execution_missing (d : Option Nat) :
    executionTime.expected none d = .undetermined ∧
    executionTime.expected d none = .undetermined := by
  cases d <;> exact ⟨rfl, rfl⟩

/-- 质询文书中应写明的要素。 -/
@[legal_model, legal_non_action] inductive Particular where
  | target | question | content
  deriving DecidableEq

@[legal_model] def particulars : LegalModel (List Particular) :=
  ⟨{ source := family.source .amended2022 40 "1" "质询对象、质询的问题和内容"
     methods := [.literal]
     conclusion := "对象、问题和内容逐一核对。"
     scopeNote := "不要求分栏书写。" },
   [.target, .question, .content]⟩

@[legal_model] def particularsMapping : LegalModel.EnumerationMapping particulars where
  entries := [("质询对象", [.target]), ("质询的问题", [.question]), ("内容", [.content])]

/-- 人数只计已核实的不同联名组成人员。未核定书面形式时不从文书字段反推。 -/
@[legal_model] def petition :
    LegalModel (Body → Nat → FactStatus → FactStatus → (Particular → FactStatus) → FactStatus) :=
  ⟨{ source := family.source .amended2022 40 "1" "质询案必须写明质询对象、质询的问题和内容。"
     supporting := [⟨interpellation.reading.source, .relatedProvision, "提出条件及对象范围。"⟩]
     methods := [.literal, .systematic]
     conclusion := "提出条件和全部记载要素均须具备。"
     scopeNote := "对象超出已核范围时不作综合判断。仅核要件，不推定受理。"
     externalFacts := ["会议期间、书面提出以及每项是否写明分别核实。"] },
   fun b n during written recorded =>
     let eligible := interpellation.expected b n during written
     if targets.expected.contains b then
       eligible.and (FactStatus.all (particulars.expected.map recorded))
     else .undetermined⟩

theorem npcsc_petition_complete (n : Nat) (d w : FactStatus) (r : Particular → FactStatus) :
    petition.expected .department n d w r = .established ↔
      (9 < n ∧ d = .established ∧ w = .established) ∧ ∀ k, r k = .established := by
  change (interpellation.expected .department n d w).and
    (FactStatus.all [r .target, r .question, r .content]) = _ ↔ _
  rw [FactStatus.and_eq_established_iff, interpellation_conditions]
  simp only [FactStatus.all, FactStatus.and_eq_established_iff]
  constructor
  · rintro ⟨h, a, b, c, _⟩
    exact ⟨h, fun k => by cases k <;> assumption⟩
  · rintro ⟨h, f⟩
    exact ⟨h, f _, f _, f _, trivial⟩

theorem npcsc_petition_neighbors (r : Particular → FactStatus) :
    [9, 10, 11].map (fun n => petition.expected .department n .established .established r) =
      [.negated, FactStatus.all (particulars.expected.map r),
        FactStatus.all (particulars.expected.map r)] := by
  simp only [List.map_cons, List.map_nil]
  change [.negated, FactStatus.established.and (FactStatus.all (particulars.expected.map r)),
    FactStatus.established.and (FactStatus.all (particulars.expected.map r))] = _
  rw [FactStatus.established_and]

theorem npcsc_unlisted_target (b : Body) (n : Nat) (d w : FactStatus)
    (r : Particular → FactStatus) (h : targets.expected.contains b = false) :
    petition.expected b n d w r = .undetermined := by
  simp only [petition, h, Bool.false_eq_true, ite_false]

/-- 对全部明列对象同时核对第39条提出条件和第40条三项记载。 -/
theorem npcsc_petition_listed_iff (b : Body) (n : Nat) (d w : FactStatus)
    (r : Particular → FactStatus) (hb : targets.expected.contains b = true) :
    petition.expected b n d w r = .established ↔
      (9 < n ∧ d = .established ∧ w = .established) ∧ ∀ k, r k = .established := by
  rw [← npcsc_petition_complete]
  simp only [petition, interpellation, hb, ite_true]
  rfl

/-- 任一项明确缺失即不满足。仅有未核事实不会触发否定。 -/
theorem npcsc_petition_negated_iff (b : Body) (n : Nat) (d w : FactStatus)
    (r : Particular → FactStatus) (hb : targets.expected.contains b = true) :
    petition.expected b n d w r = .negated ↔
      n < 10 ∨ d = .negated ∨ w = .negated ∨ ∃ k, r k = .negated := by
  have neg (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  have missing : (∃ k, r k = .negated) ↔
      r .target = .negated ∨ r .question = .negated ∨ r .content = .negated := by
    constructor
    · rintro ⟨k, hk⟩
      cases k <;> simp [hk]
    · rintro (h | h | h)
      · exact ⟨.target, h⟩
      · exact ⟨.question, h⟩
      · exact ⟨.content, h⟩
  simp only [petition, interpellation, hb, ite_true]
  by_cases hn : 10 ≤ n
  · simp [hn, Nat.not_lt.mpr hn, particulars,
      FactStatus.all, neg, missing, or_assoc]
  · simp [hn, Nat.lt_of_not_ge hn, neg]

/-- 没有已否定的条件，但仍有未核条件时，综合判断待核。 -/
theorem npcsc_petition_unverified (b : Body) (n : Nat) (d w : FactStatus)
    (r : Particular → FactStatus) (hb : targets.expected.contains b = true)
    (hn : 10 ≤ n) (hd : d ≠ .negated) (hw : w ≠ .negated) (hr : ∀ k, r k ≠ .negated)
    (hu : d = .undetermined ∨ w = .undetermined ∨ ∃ k, r k = .undetermined) :
    petition.expected b n d w r = .undetermined := by
  cases h : petition.expected b n d w r with
  | established =>
    obtain ⟨⟨_, hd', hw'⟩, hr'⟩ := (npcsc_petition_listed_iff b n d w r hb).mp h
    rcases hu with h | h | ⟨k, h⟩
    · simp [hd'] at h
    · simp [hw'] at h
    · simp [hr'] at h
  | negated =>
    have bad := (npcsc_petition_negated_iff b n d w r hb).mp h
    simp [Nat.not_lt.mpr hn, hd, hw, hr] at bad
  | undetermined => rfl

-- 若只对最高人民法院跳过记载核验，此例会误判为成立。
example : petition.expected .court 10 .established .established
    (fun k => if k = .content then .negated else .established) = .negated := by decide

/-- 委员长会议决定的审议去向。 -/
@[legal_model, legal_non_action] inductive Forum where
  | special | standing
  deriving DecidableEq

@[legal_model] def forums : LegalModel (List Forum) :=
  ⟨{ source := family.source .amended2022 41 "1" "交由有关的专门委员会审议或者提请常务委员会会议审议"
     methods := [.literal]
     conclusion := "两种审议去向可选。"
     scopeNote := "不决定答复场合。" },
   [.special, .standing]⟩

@[legal_model] def forumsMapping : LegalModel.EnumerationMapping forums where
  entries := [("交由有关的专门委员会审议", [.special]), ("提请常务委员会会议审议", [.standing])]

/-- 核对所查审议去向是否与委员长会议决定相符。 -/
@[legal_model] def referral : LegalModel (Option Forum → Forum → FactStatus) :=
  ⟨{ source := family.source .amended2022 41 "1" "质询案由委员长会议决定交由有关的专门委员会审议或者提请常务委员会会议审议。"
     methods := [.literal]
     conclusion := "所查去向须与委员长会议选定的审议路径相符。"
     scopeNote := "一次核对一个决定，决定未核或记录冲突时输入空值。" },
   fun decision actual => match decision with
     | none => .undetermined
     | some f => FactStatus.ofBool (forums.expected.contains f && decide (f = actual))⟩

theorem npcsc_review_choice (f g : Forum) :
    (referral.expected (some f) g = .established ↔ f = g) ∧
      referral.expected none g = .undetermined := by
  cases f <;> cases g <;> decide

/-- 口头答复区分会议场合，书面答复另核签署与印发。 -/
@[legal_model, legal_non_action] inductive Mode where
  | standingOral | specialOral | written
  deriving DecidableEq

@[legal_model] def modes : LegalModel (List Mode) :=
  ⟨{ source := family.source .amended2022 42 "1" "由受质询机关的负责人在常务委员会会议上或者有关的专门委员会会议上口头答复，或者由受质询机关书面答复"
     methods := [.literal]
     conclusion := "负责人到会口头答复有两个场合，机关另可书面答复。"
     scopeNote := "答复方式由委员长会议决定。" },
   [.standingOral, .specialOral, .written]⟩

@[legal_model] def modesMapping : LegalModel.EnumerationMapping modes where
  entries := [("由受质询机关的负责人在常务委员会会议上", [.standingOral]),
    ("有关的专门委员会会议上口头答复", [.specialOral]),
    ("由受质询机关书面答复", [.written])]

/-- 核对一次答复的方式及主体。口头核负责人，书面核机关。 -/
@[legal_model] def answer : LegalModel (Option Mode → Mode → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .amended2022 42 "1" "质询案由委员长会议决定，由受质询机关的负责人在常务委员会会议上或者有关的专门委员会会议上口头答复，或者由受质询机关书面答复。"
     methods := [.literal]
     conclusion := "所用方式与决定相符且由相应主体答复，才满足本句。"
     scopeNote := "决定未核或记录冲突用空值，签署、印发及会后报告另查。" },
   fun decision actual head organ => match decision with
     | none => .undetermined
     | some m => if modes.expected.contains m && decide (m = actual) then
         if actual = .written then organ else head
       else .negated⟩

theorem npcsc_answer_actor (m : Mode) (h o : FactStatus) :
    answer.expected (some m) m h o = (if m = .written then o else h) ∧
      answer.expected none m h o = .undetermined := by
  cases m <;> exact ⟨rfl, rfl⟩

theorem npcsc_answer_mismatch (m a : Mode) (h o : FactStatus) (hne : m ≠ a) :
    answer.expected (some m) a h o = .negated := by
  cases m <;> cases a <;> first | rfl | exact (hne rfl).elim

/-- 已在专门委员会会议上答复时，核该委员会的两个报告去向。 -/
@[legal_model] def committeeReport : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .amended2022 42 "1" "在专门委员会会议上答复的，专门委员会应当向常务委员会或者委员长会议提出报告。"
     methods := [.literal]
     conclusion := "向常委会或委员长会议任一方报告即可。"
     scopeNote := "以实际答复场合为准，不能从审议去向推定。" },
   fun standing council => standing.or council⟩

theorem npcsc_report_alternatives (s c : FactStatus) :
    committeeReport.expected s c = .established ↔ s = .established ∨ c = .established := by
  cases s <;> cases c <;> decide

/-- 书面答复后的签署与两类收件人。 -/
@[legal_model] def writtenSteps : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .amended2022 42 "2" "质询案以书面答复的，应当由被质询机关负责人签署，并印发常务委员会组成人员和有关的专门委员会。"
     methods := [.literal]
     conclusion := "负责人签署且印发两类收件人，单发一方不足。"
     scopeNote := "限已书面答复的质询案，不把印发等同于签署。" },
   fun signed members committees => signed.and (members.and committees)⟩

theorem npcsc_written_distribution (s m c : FactStatus) :
    writtenSteps.expected s m c = .established ↔
      s = .established ∧ m = .established ∧ c = .established := by
  simp only [writtenSteps, FactStatus.and_eq_established_iff]

/-- 已经答复后，按实际方式分派后续核对。常委会会议口头答复无此两项追加检查。 -/
@[legal_model] def followUp :
    LegalModel (Mode → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Option FactStatus) :=
  ⟨{ source := committeeReport.reading.source
     supporting := [⟨modes.reading.source, .relatedProvision, "实际答复方式。"⟩,
       ⟨writtenSteps.reading.source, .relatedProvision, "书面答复的后续手续。"⟩]
     methods := [.literal, .systematic]
     conclusion := "专门委员会会议上答复查报告去向，书面答复查签署与印发。"
     scopeNote := "空值仅表示这两项后续检查均不适用，不能据此判定程序整体合规。" },
   fun actual standing council signed members committees => match actual with
     | .standingOral => none
     | .specialOral => some (committeeReport.expected standing council)
     | .written => some (writtenSteps.expected signed members committees)⟩

theorem npcsc_follow_up_routes (s c h m k : FactStatus) :
    followUp.expected .standingOral s c h m k = none ∧
    (followUp.expected .specialOral s c h m k = some .established ↔
      s = .established ∨ c = .established) ∧
    (followUp.expected .written s c h m k = some .established ↔
      h = .established ∧ m = .established ∧ k = .established) := by
  simp only [followUp, Option.some.injEq, npcsc_report_alternatives, npcsc_written_distribution,
    true_and]

/-- 第三款的出席、发表意见许可取决于实际审议场合和提案身份。 -/
@[legal_model] def participation : LegalModel (Option Forum → FactStatus → FactStatus) :=
  ⟨{ source := family.source .amended2022 42 "3" "专门委员会审议质询案的时候，提质询案的常务委员会组成人员可以出席会议，发表意见。"
     supporting := [⟨referral.reading.source, .relatedProvision, "区分两种审议场合。"⟩]
     methods := [.literal, .systematic]
     conclusion := "专门委员会审议时，提出该质询案的组成人员可以出席、发表意见。"
     scopeNote := "其他场合或身份不能据本款判断有无权限。" },
   fun actual proposer =>
     if actual = some .special ∧ proposer = .established then .established else .undetermined⟩

theorem npcsc_participation_scope (f : Option Forum) (p : FactStatus) :
    participation.expected f p = .established ↔ f = some .special ∧ p = .established := by
  simp [participation]

theorem npcsc_unknown_forum (p : FactStatus) :
    participation.expected none p = .undetermined := by rfl

-- 按条款顺序锁定各判断的主引和辅引。
example :
    [filingTime.reading,
     filing.reading,
     termination.reading,
     feedback.reading,
     executionTime.reading,
     particulars.reading,
     petition.reading,
     forums.reading,
     referral.reading,
     modes.reading,
     answer.reading,
     committeeReport.reading,
     writtenSteps.reading,
     followUp.reading,
     participation.reading].map (fun r =>
       (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
      [(19, "1", [(19, "2")]), (19, "3", [(19, "1"), (19, "2")]), (30, "1", []),
       (35, "1", []), (35, "2", []), (40, "1", []), (40, "1", [(39, "1")]),
       (41, "1", []), (41, "1", []), (42, "1", []), (42, "1", []),
       (42, "1", []), (42, "2", []), (42, "1", [(42, "1"), (42, "2")]),
       (42, "3", [(41, "1")])] := rfl

end CnLaw.Semantics.NpcscRules.SessionProcedure
