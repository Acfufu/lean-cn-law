import CnLaw.Semantics.Constitutional.NationalAnthem.Performance

/-!
# 国歌法中应奏场合、漏奏与版本选择的证据边界

[《中华人民共和国国歌法》](https://www.hmo.gov.cn/2026/08/21/ARTID1HoXzfgwQOKqL1VtN7c260821.shtml)（2017-10-01 起施行的版本）。
第4条的九项事由须逐一排除，才能否定应奏义务。对实际奏唱另核词谱、形式和版本。只证明何时违反，会漏掉把版本不明当作选版无误，或在奏唱情况不明时直接排除漏奏的错误。
-/

namespace CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence
open CnLaw.Organization
open CnLaw.Semantics.NationalAnthem

theorem required_negated_iff (o : Occasion) :
    required o = .negated ↔
      ((o.peopleCongressSession = .negated ∧ o.cppccSession = .negated) ∨
       (o.opening = .negated ∧ o.closing = .negated)) ∧
      o.partyOrGroupCongressOrEquivalent = .negated ∧ o.constitutionalOath = .negated ∧
      o.flagRaisingCeremony = .negated ∧
      ((o.agencyHolds = .negated ∧ o.agencyOrganizes = .negated) ∨
       o.majorCelebrationAwardMemorialOrEquivalent = .negated) ∧
      o.nationalMemorialCeremony = .negated ∧ o.majorDiplomaticEvent = .negated ∧
      o.majorSportsEvent = .negated ∧ o.otherRequired = .negated :=
  art4_required_negated_iff o

theorem omission_negated_iff (o : Occasion) (performed : FactStatus) :
    omission o performed = .negated ↔
      required o = .negated ∨ performed = .established :=
  art4_omission_negated_iff o performed

theorem ordinary_agenda (o : Occasion) (people cppcc : FactStatus) :
    required {o with
      opening := .negated, closing := .negated,
      peopleCongressSession := people, cppccSession := cppcc} =
    required {o with opening := .negated, closing := .negated} := by
  have disabled (a b : FactStatus) : (a.or b).and .negated = .negated := by
    cases a <;> cases b <;> decide
  simp only [required, show FactStatus.or .negated .negated = .negated by rfl, disabled]

theorem manner_negated_iff (p lyrics score damage : FactStatus) :
    mannerBreach p lyrics score damage = .negated ↔
      p = .negated ∨ ((lyrics = .established ∧ score = .established) ∧ damage = .negated) :=
  art6_mannerBreach_negated_iff p lyrics score damage

theorem lyrics_mismatch_tracks_performance (p score damage : FactStatus) :
    mannerBreach p .negated score damage = p := by
  cases p <;> cases score <;> cases damage <;> decide

theorem version_negated_iff (o : Occasion) (p s r : FactStatus) :
    versionBreach o p s r = .negated ↔
      (required o = .negated ∨ p = .negated) ∨
        (s = .established ∨ r = .established) :=
  art10_versionBreach_negated_iff o p s r

private theorem flag_required (o : Occasion) :
    required {o with flagRaisingCeremony := .established} = .established :=
  (required_iff _).2 (.inr (.inr (.inr (.inl rfl))))

theorem missing_performance_evidence (o : Occasion) :
    let flag := {o with flagRaisingCeremony := .established}
    omission flag .undetermined = .undetermined ∧
    versionBreach flag .undetermined .undetermined .negated = .undetermined := by
  dsimp only
  rw [omission, versionBreach, flag_required o]
  exact ⟨rfl, rfl⟩

theorem recording_decides_at_flag_raising (o : Occasion) (recording : FactStatus) :
    let flag := {o with flagRaisingCeremony := .established}
    omission flag .established = .negated ∧
    versionBreach flag .established .negated recording = recording.not := by
  dsimp only
  rw [omission, versionBreach, flag_required o]
  cases recording <;> decide

theorem standard_score_does_not_excuse_manner (o : Occasion) (recording : FactStatus) :
    versionBreach o .established .established recording = .negated ∧
    mannerBreach .established .established .established .established = .established := by
  exact ⟨(version_negated_iff _ _ _ _).2 (.inr (.inl rfl)), rfl⟩

/-! ## 同一场合的备选经过

是否奏唱未知时，同时保留未奏与已奏的可能。仅在已奏分支核词谱、形式和版本。
同一分支的事实一起使用，避免把不同经过中的版本证据拼成一个经过。
-/

open CnLaw

@[legal_model, legal_non_action] inductive Account where
  | absent
  | performed (lyricsMatch scoreMatch damaging standardScore officialRecording : FactStatus)

-- 两个构造子记录证据假设。条文没有列举证据类型，法律判断由 reviewBinding 绑定。
attribute [legal_auxiliary "未发生奏唱的假设，无可比对的词谱、形式或版本事实"] Account.absent
attribute [legal_auxiliary "同一次假定奏唱的五项证据，保留各项间的相关性"] Account.performed

/-- 该经过是否至少有一项未满足。 -/
@[legal_model] def shortfall (o : Occasion) : Account → FactStatus
  | .absent => omission o .negated
  | .performed l s d v r =>
      (mannerBreach .established l s d).or (versionBreach o .established v r)

/-- 空表不产生结论。只有全部经过的核查结果相同才保留该结果。 -/
@[legal_model] def review (o : Occasion) : List Account → FactStatus
  | [] => .undetermined
  | a :: rest =>
      if rest.all (fun b => decide (shortfall o b = shortfall o a)) then
        shortfall o a
      else .undetermined

@[legal_model] def reviewBinding :=
  LegalModel.mk
    { source := versionBinding.reading.source
      methods := [.literal, .systematic]
      supporting := versionBinding.reading.supporting ++
        [⟨mannerBinding.reading.source, .relatedProvision, "实际奏唱时核对附件词谱与尊严。"⟩]
      conclusion := "未奏时核应奏义务，已奏时核附件词谱、形式与适用的选版义务。逐个经过判断是否至少一项未满足。"
      assumptions := versionBinding.reading.assumptions ++
        ["同一场合下穷尽尚可能的经过。未查明是否奏唱时两类经过均须保留。"]
      scopeNote := "一致性只描述备选事实下的共同结论，不认定证据效力、具体违反条款或处罚。"
      externalFacts := ["场合、备选经过及其完整性、词谱比对、尊严评价、标准曲谱及官方录音身份。"] }
    review

/-- 任何非待定结论都要求至少一个经过，并且每个经过都独立支持该结论。 -/
theorem review_iff (o : Occasion) (xs : List Account) (v : FactStatus)
    (hv : v ≠ .undetermined) :
    review o xs = v ↔ xs ≠ [] ∧ ∀ a ∈ xs, shortfall o a = v := by
  cases xs with
  | nil => simp [review, Ne.symm hv]
  | cons a rest =>
    simp only [review, List.cons_ne_nil, ne_eq, not_false_eq_true, true_and,
      List.forall_mem_cons, List.all_eq_true, decide_eq_true_eq]
    split
    · next h =>
        exact ⟨fun ha => ⟨ha, fun b hb => (h b hb).trans ha⟩, And.left⟩
    · next h =>
        exact ⟨fun e => (hv e.symm).elim, fun ⟨ha, ht⟩ =>
          (h fun b hb => (ht b hb).trans ha.symm).elim⟩

theorem performed_shortfall_iff (o : Occasion) (l s d v r : FactStatus) :
    shortfall o (.performed l s d v r) = .established ↔
      (l = .negated ∨ s = .negated ∨ d = .established) ∨
      (required o = .established ∧ v = .negated ∧ r = .negated) := by
  simp [shortfall, FactStatus.or_eq_established_iff, mannerBreach_iff, versionBreach_iff]

theorem performed_clear_iff (o : Occasion) (l s d v r : FactStatus) :
    shortfall o (.performed l s d v r) = .negated ↔
      ((l = .established ∧ s = .established) ∧ d = .negated) ∧
      (required o = .negated ∨ v = .established ∨ r = .established) := by
  simp [shortfall, FactStatus.or_eq_negated_iff, manner_negated_iff, version_negated_iff]

/-- 未奏分支不检查版本。即使应奏事由尚待认定，也保留相同状态。 -/
theorem absence_tracks_duty (o : Occasion) :
    shortfall o .absent = required o := by
  rw [shortfall, omission]
  cases required o <;> rfl

/-- 应奏场合若只剩漏奏和已奏两种可能，综合判断完全取决于已奏分支是否也有违反。 -/
theorem omission_or_performance (o : Occasion) (h : required o = .established)
    (l s d v r : FactStatus) :
    review o [.absent, .performed l s d v r] =
      if shortfall o (.performed l s d v r) = .established then
        .established else .undetermined := by
  simp [review, absence_tracks_duty, h]

/-- 两种经过各用一个法定版本。无法确定是哪一种，不影响排除这三项违反。 -/
theorem alternative_versions (o : Occasion) :
    review o [.performed .established .established .negated .established .negated,
      .performed .established .established .negated .negated .established] = .negated := by
  rw [review_iff _ _ _ (by decide)]
  simp [performed_clear_iff]

/-- 两个经过分别指向漏奏和歌词不符，只有综合判断一致。 -/
theorem absence_or_wrong_lyrics (o : Occasion) (h : required o = .established)
    (s d v r : FactStatus) :
    review o [.absent, .performed .negated s d v r] = .established := by
  rw [omission_or_performance o h, ite_eq_left ((performed_shortfall_iff ..).2 (.inl (.inl rfl)))]

/-- 升国旗时，未奏与唱错歌词都未满足要求，但三项中没有一项在两种经过下都违反。 -/
theorem flag_no_common_breach (o : Occasion) (s d v r : FactStatus) :
    let flag := {o with flagRaisingCeremony := .established}
    review flag [.absent, .performed .negated s d v r] = .established ∧
    omission flag .established = .negated ∧
    mannerBreach .negated .undetermined .undetermined .undetermined = .negated ∧
    versionBreach flag .negated .undetermined .undetermined = .negated := by
  dsimp only
  exact ⟨absence_or_wrong_lyrics _ (flag_required o) s d v r,
    (omission_negated_iff ..).2 (.inr rfl), rfl,
    (version_negated_iff ..).2 (.inl (.inr rfl))⟩

/-- 漏奏与合规奏唱并存，或已奏分支仍缺录音身份，均不能确定综合违反。 -/
theorem unresolved_recording (o : Occasion) (h : required o = .established)
    (r : FactStatus) (hr : r ≠ .negated) :
    review o [.absent, .performed .established .established .negated .negated r] =
      .undetermined := by
  rw [omission_or_performance o h, ite_eq_right]
  simp [performed_shortfall_iff, hr]

example (o : Occasion) : review o [] = .undetermined := rfl

example (o : Occasion) (h : required o = .negated) :
    review o [.absent, .performed .established .established .negated .negated .negated] =
      .negated := by
  rw [review_iff _ _ _ (by decide)]
  simp [absence_tracks_duty, performed_clear_iff, h]

example (o : Occasion) (h : required o = .undetermined) :
    review o [.performed .established .established .negated .negated .negated] =
      .undetermined := by
  simp [review, shortfall, versionBreach, h]
  <;> rfl

/-- 任一经过仍待核，即使它排在多个结论一致的经过之后，也不能输出确定判断。 -/
theorem pending_account (o : Occasion) (xs : List Account) (a : Account)
    (ha : a ∈ xs) (hp : shortfall o a = .undetermined) :
    review o xs = .undetermined := by
  apply Classical.byContradiction
  intro hv
  exact hv (((review_iff o xs _ hv).mp rfl).2 a ha |>.symm.trans hp)

end CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence
