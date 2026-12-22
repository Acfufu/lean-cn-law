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
      o.majorSportsEvent = .negated ∧ o.otherRequired = .negated := by
  simp only [required, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem omission_negated_iff (o : Occasion) (performed : FactStatus) :
    omission o performed = .negated ↔
      required o = .negated ∨ performed = .established := by
  simp only [omission, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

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
      p = .negated ∨ ((lyrics = .established ∧ score = .established) ∧ damage = .negated) := by
  simp only [mannerBreach, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff]

theorem lyrics_mismatch_tracks_performance (p score damage : FactStatus) :
    mannerBreach p .negated score damage = p := by
  cases p <;> cases score <;> cases damage <;> decide

theorem version_negated_iff (o : Occasion) (p s r : FactStatus) :
    versionBreach o p s r = .negated ↔
      (required o = .negated ∨ p = .negated) ∨
        (s = .established ∨ r = .established) := by
  simp only [versionBreach, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff]

theorem missing_performance_evidence (o : Occasion) :
    let flag := {o with flagRaisingCeremony := .established}
    omission flag .undetermined = .undetermined ∧
    versionBreach flag .undetermined .undetermined .negated = .undetermined := by
  have h : required {o with flagRaisingCeremony := .established} = .established := by
    rw [required_iff]
    exact .inr (.inr (.inr (.inl rfl)))
  dsimp only
  rw [omission, versionBreach, h]
  exact ⟨rfl, rfl⟩

theorem recording_decides_at_flag_raising (o : Occasion) (recording : FactStatus) :
    let flag := {o with flagRaisingCeremony := .established}
    omission flag .established = .negated ∧
    versionBreach flag .established .negated recording = recording.not := by
  have h : required {o with flagRaisingCeremony := .established} = .established := by
    rw [required_iff]
    exact .inr (.inr (.inr (.inl rfl)))
  dsimp only
  rw [omission, versionBreach, h]
  cases recording <;> decide

theorem standard_score_does_not_excuse_manner (o : Occasion) (recording : FactStatus) :
    versionBreach o .established .established recording = .negated ∧
    mannerBreach .established .established .established .established = .established := by
  exact ⟨(version_negated_iff _ _ _ _).2 (.inr (.inl rfl)), rfl⟩

end CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence
