import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.VotingThreshold

/-!
# 草原承包中的调整、对外发包和转让

《中华人民共和国草原法》2021-04-29 修正本，第13至15条。
https://www.forestry.gov.cn/c/www/gkbmgz/300097.jhtml
2026-11-06 只改第17条第二款。

期内调整、对外发包、承包经营权转让分案判断。前两者使用同一种表决门槛，
但批准机关不同。期满后另查原承包经营者的优先权。只核所列要件，不判断合同效力。
-/

namespace CnLaw.Semantics.Ecology.Grassland.ContractAdjustment
open CnLaw CnLaw.Organization CnLaw.TimePeriod CnLaw.VotingThreshold

/-- 同一表决途径的法定总人数及同意人数。未核实传 none。 -/
@[legal_model] structure Count where
  total : Nat
  yes : Nat

@[legal_model] def vote : LegalModel (Option Count → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ 13 "2"
        "在草原承包经营期内，不得对承包经营者使用的草原进行调整；个别确需适当调整的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府和县级人民政府草原行政主管部门批准。"
     methods := [.literal]
     conclusion := "成员、代表各用本组总人数，同意人数达到三分之二即达标。"
     scopeNote := "零基数、票数超过人数或缺证时，本路待核。"
     externalFacts := ["同一事项的成员或代表名册、同意人数，不能用出席人数代替总人数。"] },
   fun c => match c with
     | none => .undetermined
     | some n => if 0 < n.total ∧ n.yes ≤ n.total then
          .ofBool (atLeastTwoThirds.meets n.yes n.total)
        else .undetermined⟩

theorem vote_boundary (total yes : Nat) :
    vote.expected (some ⟨total, yes⟩) =
      if total = 0 ∨ total < yes then .undetermined
      else if (2 * total + 2) / 3 ≤ yes then .established else .negated := by
  simp only [vote]
  have ratio : atLeastTwoThirds.meets yes total = decide (2 * total ≤ 3 * yes) := rfl
  rw [ratio]
  split
  · split
    · omega
    · split
      · rw [FactStatus.ofBool_eq_established_iff, decide_eq_true_eq]
        omega
      · rw [FactStatus.ofBool_eq_negated_iff, decide_eq_false_iff_not]
        omega
  · split <;> first | rfl | omega

theorem vote_unresolved (c : Option Count) :
    vote.expected c = .undetermined ↔
      c = none ∨ ∃ n, c = some n ∧ (n.total = 0 ∨ n.total < n.yes) := by
  cases c with
  | none => simp [vote]
  | some c =>
    cases c
    rw [vote_boundary]
    simp only [reduceCtorEq, Option.some.injEq, exists_eq_left', false_or]
    split
    · simp_all
    · split <;> simp_all <;> omega

/-- 同一提案下的两路证据，分别统计，不混计票数。 -/
@[legal_model] structure Proposal where
  members : Option Count
  representatives : Option Count
  townshipApproval : FactStatus

/-- 第13条第三款的草原及外部承包主体身份已核定。 -/
@[legal_model] def outsideProcedure : LegalModel (Proposal → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ 13 "3"
        "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原由本集体经济组织以外的单位或者个人承包经营的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府批准。"
     supporting := [⟨vote.reading.source, .relatedProvision, "第二、三款采用相同票数门槛。"⟩]
     methods := [.literal]
     conclusion := "任一路达标仍须乡镇批准。第三款未列县级草原行政主管部门批准。"
     scopeNote := "限第三款明列的草原对本集体经济组织以外单位或个人发包。"
     externalFacts := ["同一提案的两路票数与乡镇批准事实。"] },
   fun p => ((vote.expected p.members).or (vote.expected p.representatives)).and p.townshipApproval⟩

theorem outside_test (p : Proposal) :
    (outsideProcedure.expected p = .established ↔
      (vote.expected p.members = .established ∨ vote.expected p.representatives = .established) ∧
      p.townshipApproval = .established) ∧
    (outsideProcedure.expected p = .negated ↔
      (vote.expected p.members = .negated ∧ vote.expected p.representatives = .negated) ∨
      p.townshipApproval = .negated) := by
  simp only [outsideProcedure, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, and_self]

/-- 对期内拟调整，另核个别确需适当调整及县级人民政府草原行政主管部门批准。 -/
@[legal_model] def adjustment : LegalModel (Proposal → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := vote.reading.source
     methods := [.literal]
     conclusion := "期内原则上不得调整。例外须同时具备个别确需适当调整、一路表决达标和两处批准。"
     scopeNote := "只核第二款的例外条件。不得把单有票数或单有批准当成调整依据。"
     externalFacts := ["个别确需适当调整的事实、表决人数和两处批准分别核对。"] },
   fun p necessity county =>
     let approval := p.townshipApproval.and county
     let support := (vote.expected p.members).or (vote.expected p.representatives)
     necessity.and (support.and approval)⟩

theorem adjustment_test (p : Proposal) (necessity county : FactStatus) :
    (adjustment.expected p necessity county = .established ↔
      necessity = .established ∧
      (vote.expected p.members = .established ∨ vote.expected p.representatives = .established) ∧
      p.townshipApproval = .established ∧ county = .established) ∧
    (adjustment.expected p necessity county = .negated ↔
      necessity = .negated ∨
      (vote.expected p.members = .negated ∧ vote.expected p.representatives = .negated) ∨
      p.townshipApproval = .negated ∨ county = .negated) := by
  simp only [adjustment, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, and_self]

/-- 比较同样票数的两类假设案件，不以某案的批准替代另一案。 -/
theorem approvals_differ (other : Option Count) (county : FactStatus) :
    let p : Proposal := ⟨other, some ⟨9, 6⟩, .established⟩
    outsideProcedure.expected p = .established ∧ adjustment.expected p .established county = county := by
  have h : vote.expected (some ⟨9, 6⟩) = .established := by decide
  simp only [adjustment, outsideProcedure, h, FactStatus.or_established]
  cases county <;> decide

@[legal_model] def priority : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ 14 "1"
        "承包期届满，原承包经营者在同等条件下享有优先承包权。"
     methods := [.literal]
     conclusion := "届满和同等条件同时成立，原承包经营者享有优先承包权。"
     scopeNote := "只核原承包经营者的优先权，不推定自动续包。"
     externalFacts := ["承包期是否届满、双方条件是否同等。"] },
   fun expired equalTerms => expired.and equalTerms⟩

theorem priority_test (expired equalTerms : FactStatus) :
    (priority.expected expired equalTerms = .established ↔
      expired = .established ∧ equalTerms = .established) ∧
    (priority.expected expired equalTerms = .negated ↔
      expired = .negated ∨ equalTerms = .negated) := by
  cases expired <;> cases equalTerms <;> decide

theorem priority_survives_outside_approval :
    outsideProcedure.expected ⟨some ⟨10, 7⟩, none, .established⟩ = .established ∧
    priority.expected .established .established = .established := by decide

/-- 剩余期间和拟转让期间同日起算，两个末日均为包含在内的公历日期。 -/
@[legal_model] structure Term where
  startDate : Ymd
  proposedEnd : Ymd
  contractEnd : Ymd

@[legal_model] def withinRemainder : LegalModel (Option Term → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ 15 "3"
        "草原承包经营权转让应当经发包方同意。承包方与受让方在转让合同中约定的转让期限，不得超过原承包合同剩余的期限。"
     methods := [.literal]
     conclusion := "同日起算时转让末日可等于原合同末日，越过一天即超期。"
     scopeNote := "只比较按整日约定的期限。缺证、无效日期或转让起止倒置均待核。"
     assumptions := ["起算日不早于原合同起日。原合同若在该日之前已届满，剩余期限为零。"]
     externalFacts := ["同一起算日、两个约定末日。"] },
   fun t => match t with
     | none => .undetermined
     | some w =>
       if w.startDate.valid ∧ w.proposedEnd.valid ∧ w.contractEnd.valid ∧
          w.startDate.toDay ≤ w.proposedEnd.toDay then
         .ofBool (decide (w.proposedEnd.toDay ≤ w.contractEnd.toDay))
       else .undetermined⟩

theorem term_test (w : Term) :
    withinRemainder.expected (some w) =
      if w.startDate.valid = false ∨ w.proposedEnd.valid = false ∨ w.contractEnd.valid = false ∨
         w.proposedEnd.toDay < w.startDate.toDay then .undetermined
      else if w.contractEnd.toDay < w.proposedEnd.toDay then .negated else .established := by
  simp only [withinRemainder, Bool.eq_false_iff]
  split
  · split
    · grind
    · split
      · rw [FactStatus.ofBool_eq_negated_iff, decide_eq_false_iff_not]
        exact Nat.not_le_of_gt (by assumption)
      · rw [FactStatus.ofBool_eq_established_iff, decide_eq_true_eq]
        exact Nat.le_of_not_gt (by assumption)
  · split <;> grind

theorem term_unresolved (t : Option Term) :
    withinRemainder.expected t = .undetermined ↔
      t = none ∨ ∃ w, t = some w ∧
        (w.startDate.valid = false ∨ w.proposedEnd.valid = false ∨ w.contractEnd.valid = false ∨
         w.proposedEnd.toDay < w.startDate.toDay) := by
  cases t with
  | none => simp [withinRemainder]
  | some w =>
    rw [term_test]
    simp only [reduceCtorEq, Option.some.injEq, exists_eq_left', false_or]
    split
    · simp_all
    · split <;> simp_all

theorem leap_day_limit :
    withinRemainder.expected (some ⟨⟨2024, 1, 1⟩, ⟨2024, 2, 29⟩, ⟨2024, 2, 29⟩⟩) =
      .established ∧
    withinRemainder.expected (some ⟨⟨2024, 1, 1⟩, ⟨2024, 3, 1⟩, ⟨2024, 2, 29⟩⟩) =
      .negated ∧
    withinRemainder.expected (some ⟨⟨2025, 1, 1⟩, ⟨2025, 2, 29⟩, ⟨2025, 3, 1⟩⟩) =
      .undetermined := by decide

/-- 仅核明列的转让要件，不将转让后持续履行的义务提前作为要件。 -/
@[legal_model] def transfer :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Option Term → FactStatus) :=
  ⟨{ source := withinRemainder.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_07_003", "2021-04-29"⟩ 15 "1"
          "草原承包经营权受法律保护，可以按照自愿、有偿的原则依法转让。",
          .relatedProvision, "自愿和有偿原则。"⟩,
       ⟨.inEdition ⟨"cn_07_003", "2021-04-29"⟩ 15 "2"
          "草原承包经营权转让的受让方必须具有从事畜牧业生产的能力",
          .relatedProvision, "受让方生产能力。"⟩]
     methods := [.literal, .systematic]
     conclusion := "自愿、有偿、受让方具备畜牧业生产能力、发包方同意和期限合规须分别满足。"
     scopeNote := "限本条列明条件，不能据此判断全部转让效力或后续履行。"
     externalFacts := ["自愿、有偿、生产能力、发包方同意事实和期限数据。"] },
   fun voluntary paid capable consent dates =>
     voluntary.and (paid.and (capable.and (consent.and (withinRemainder.expected dates))))⟩

theorem transfer_test (v p a c : FactStatus) (d : Option Term) :
    (transfer.expected v p a c d = .established ↔
      v = .established ∧ p = .established ∧ a = .established ∧ c = .established ∧
      withinRemainder.expected d = .established) ∧
    (transfer.expected v p a c d = .negated ↔
      v = .negated ∨ p = .negated ∨ a = .negated ∨ c = .negated ∨
      withinRemainder.expected d = .negated) := by
  simp only [transfer, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, and_self]

theorem missing_dates (v p a c : FactStatus) :
    transfer.expected v p a c none = .undetermined ↔
      v ≠ .negated ∧ p ≠ .negated ∧ a ≠ .negated ∧ c ≠ .negated := by
  simp [FactStatus.eq_undetermined_iff_not_established_and_not_negated,
    (transfer_test v p a c none).1, (transfer_test v p a c none).2, withinRemainder]

end CnLaw.Semantics.Ecology.Grassland.ContractAdjustment
