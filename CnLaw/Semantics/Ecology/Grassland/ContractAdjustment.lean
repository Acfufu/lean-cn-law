import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Ecology.Grassland.Tenure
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
open CnLaw.Semantics.Ecology.Grassland
open CnLaw.Semantics.Constitution.LocalOrgans
open CnLaw CnLaw.Organization CnLaw.TimePeriod CnLaw.VotingThreshold

/-- 同一表决途径的法定总人数及同意人数。未核实传 none。 -/
@[legal_model] structure Count where
  total : Nat
  yes : Nat

@[legal_model] def vote : LegalModel (Option Count → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 13) "2"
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
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 13) "3"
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
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 14) "1"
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
  ⟨{ source := .inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 15) "3"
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
       ⟨.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 15) "1"
          "草原承包经营权受法律保护，可以按照自愿、有偿的原则依法转让。",
          .relatedProvision, "自愿和有偿原则。"⟩,
       ⟨.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 15) "2"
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

/-! ## 发包范围、合同记载与履行义务 -/

/-- 土地与主体分别核实。成员身份和家庭、联户形式须对应同一承包主体。 -/
@[legal_model] def internalContract :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 13) "1"
      "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原，可以由本集体经济组织内的家庭或者联户承包经营。")
    "集体草原或依法确定给集体经济组织使用的国有草原，可以由本组织内家庭或联户承包。"
    "只核本款许可，未满足本款不当然禁止依据其他条款承包。"
    (fun collective assigned member family joint =>
      (collective.or assigned).and (member.and (family.or joint)))
    (externalFacts := ["是否为集体草原或确定给本集体经济组织使用的国有草原、成员身份及承包形式。"])

theorem internal_contract_iff (c a m f j : FactStatus) :
    (internalContract.expected c a m f j = .established ↔
      (c = .established ∨ a = .established) ∧ m = .established ∧
        (f = .established ∨ j = .established)) ∧
    (internalContract.expected c a m f j = .negated ↔
      (c = .negated ∧ a = .negated) ∨ m = .negated ∨
        (f = .negated ∧ j = .negated)) := by
  simp only [internalContract, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, and_self]

/-- 有无书面合同与各项内容分别核查。明列内容之外的约定不在本表。 -/
@[legal_model] structure Contract where
  written : FactStatus
  rights : FactStatus
  duties : FactStatus
  boundaries : FactStatus
  area : FactStatus
  grade : FactStatus
  duration : FactStatus
  startDate : FactStatus
  endDate : FactStatus
  use : FactStatus
  breach : FactStatus

@[legal_model] def writtenContract : LegalModel (Contract → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 14) "1"
      "承包经营草原，发包方和承包方应当签订书面合同。草原承包合同的内容应当包括双方的权利和义务、承包草原四至界限、面积和等级、承包期和起止日期、承包草原用途和违约责任等。承包期届满，原承包经营者在同等条件下享有优先承包权。")
    "双方须签订书面合同，逐项核对权利义务、四至、面积、等级、期限与起止日期、用途和违约责任。"
    "只核书面形式及明列事项是否具备。原文含“等”，不穷尽其他内容，不判合同效力。"
    (fun c => FactStatus.all [c.written, c.rights, c.duties, c.boundaries, c.area, c.grade,
      c.duration, c.startDate, c.endDate, c.use, c.breach])

theorem written_contract_iff (c : Contract) :
    (writtenContract.expected c = .established ↔
      c.written = .established ∧ c.rights = .established ∧ c.duties = .established ∧
      c.boundaries = .established ∧ c.area = .established ∧ c.grade = .established ∧
      c.duration = .established ∧ c.startDate = .established ∧ c.endDate = .established ∧
      c.use = .established ∧ c.breach = .established) ∧
    (writtenContract.expected c = .negated ↔
      c.written = .negated ∨ c.rights = .negated ∨ c.duties = .negated ∨
      c.boundaries = .negated ∨ c.area = .negated ∨ c.grade = .negated ∨
      c.duration = .negated ∨ c.startDate = .negated ∨ c.endDate = .negated ∨
      c.use = .negated ∨ c.breach = .negated) := by
  simp [writtenContract, LegalModel.literal, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 实际履行与签约时的用途条款分开。 -/
@[legal_model] def contractorCare : LegalModel (Tenure.Care → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 14) "2"
      "承包经营草原的单位和个人，应当履行保护、建设和按照承包合同约定的用途合理利用草原的义务。")
    "承包单位或个人须保护、建设并按约定用途合理利用草原。"
    "核履行事实。即使合理利用已经核实，仍须核查是否符合约定用途。"
    (fun c use => (Tenure.unitDuties.expected c).and use)
    (supporting := [⟨Tenure.unitDuties.reading.source, .relatedProvision,
      "只复用三项履行事实的合取，不把第10条的单位身份要求加给个人。"⟩])

theorem contractor_care_iff (c : Tenure.Care) (use : FactStatus) :
    (contractorCare.expected c use = .established ↔
      (c.protection = .established ∧ c.development = .established ∧
        c.rationalUse = .established) ∧ use = .established) ∧
    (contractorCare.expected c use = .negated ↔
      (c.protection = .negated ∨ c.development = .negated ∨
        c.rationalUse = .negated) ∨ use = .negated) := by
  simp only [contractorCare, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, (Tenure.care_iff c).1, (Tenure.care_iff c).2, and_self]

@[legal_model] def transferPrinciples : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 15) "1"
      "草原承包经营权受法律保护，可以按照自愿、有偿的原则依法转让。")
    "草原承包经营权受保护，依法转让须自愿、有偿。"
    "仅核两项原则。主体能力、同意和期限须按后两款另查。"
    FactStatus.and

/-- 受让方的生产能力与其实际履行义务是两项不同的判断。 -/
@[legal_model] def transfereeCare :
    LegalModel (FactStatus → Tenure.Care → FactStatus → FactStatus × FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 15) "2"
      "草原承包经营权转让的受让方必须具有从事畜牧业生产的能力，并应当履行保护、建设和按照承包合同约定的用途合理利用草原的义务。")
    "分别核对受让方的畜牧业生产能力及其保护、建设、按约定用途合理利用草原的义务。"
    "第一项影响转让要件。第二项核实际履行，不把未来履行当作转让时的事实。"
    (fun capable c use => (capable, contractorCare.expected c use))
    (supporting := [⟨contractorCare.reading.source, .relatedProvision, "对照同样的履行义务。"⟩])

theorem transferee_care_exact (capable use : FactStatus) (c : Tenure.Care) :
    transfereeCare.expected capable c use =
      (capable, (c.protection.and (c.development.and c.rationalUse)).and use) := by
  rfl

theorem transfer_components (v p a consent use : FactStatus) (d : Option Term) (c : Tenure.Care) :
    transfer.expected v p a consent d =
      (transferPrinciples.expected v p).and
        ((transfereeCare.expected a c use).1.and (consent.and (withinRemainder.expected d))) := by
  change v.and (p.and (a.and (consent.and (withinRemainder.expected d)))) =
    (v.and p).and (a.and (consent.and (withinRemainder.expected d)))
  generalize a.and (consent.and (withinRemainder.expected d)) = other
  cases v <;> cases p <;> cases other <;> rfl

-- 等级待查时不能肯定明列内容齐全。另有起日明确缺失时，直接否定。
example :
    let c : Contract := ⟨.established, .established, .established, .established, .established,
      .undetermined, .established, .established, .established, .established, .established⟩
    writtenContract.expected c = .undetermined ∧
    writtenContract.expected { c with startDate := .negated } = .negated ∧
    writtenContract.expected { c with grade := .established } = .established ∧
    transfereeCare.expected .established ⟨.established, .established, .established⟩ .negated =
      (.established, .negated) := by
  decide

theorem transfer_principles_iff (v p : FactStatus) :
    (transferPrinciples.expected v p = .established ↔
      v = .established ∧ p = .established) ∧
    (transferPrinciples.expected v p = .negated ↔ v = .negated ∨ p = .negated) := by
  cases v <;> cases p <;> decide

/-! ## 逐款核对法条与抽取记录

同款的不同事项分别核对。下列要素标明各事项涵盖的条件、权利和义务。
抽取事项有改述时，先精确比对改述，再从原文映射取值。机关身份与具体权限分开。
-/

@[legal_model, legal_non_action] inductive ContractElement where
  | collectiveOrAssignedLand | memberHousehold | jointHouseholds
  | termStability
  | individualNecessity | votingThreshold | townshipApproval | countyGrasslandApproval
  | outsideContract
  | writtenForm
  | rightsAndDuties | boundaries | areaAndGrade | termAndDates | useAndBreach
  | expiry | equalTerms | firstRefusal
  | protection | development | agreedUse
  | protectedContractRight | voluntariness | consideration
  | husbandryCapacity
  | grantorConsent
  | remainingTerm
  deriving DecidableEq, Repr

@[legal_model] def internalElements : LegalModel (List ContractElement) :=
  internalContract.withExpected [.collectiveOrAssignedLand, .memberHousehold, .jointHouseholds]

@[legal_model] def internalTerms : LegalModel.EnumerationMapping internalElements :=
  internalElements.mapSingleExplicit
    "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原，可以由本集体经济组织内的家庭或者联户承包经营。"
    [.collectiveOrAssignedLand, .memberHousehold, .jointHouseholds]

@[norm_projection] def internalProjection : LegalModel.EnumerationProjection internalElements :=
  { relation := .permission
    actor := "本集体经济组织内的家庭或者联户"
    territorialScope := some "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原"
    decode := internalTerms.decodeExact
        "承包经营集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原"
        "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原，可以由本集体经济组织内的家庭或者联户承包经营。"
    auditModelOmissions := true }

@[legal_model] def noAdjustmentElements : LegalModel (List ContractElement) :=
  adjustment.atSource
    (.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 13) "2"
      "在草原承包经营期内，不得对承包经营者使用的草原进行调整；")
    [.termStability] "承包经营期内原则上不得调整。"

@[legal_model] def noAdjustmentTerms : LegalModel.EnumerationMapping noAdjustmentElements :=
  noAdjustmentElements.mapSingleExplicit
    "在草原承包经营期内，不得对承包经营者使用的草原进行调整；"
    [.termStability]

@[norm_projection] def noAdjustmentProjection : LegalModel.EnumerationProjection noAdjustmentElements :=
  { relation := .prohibition
    actor := "任何单位或个人"
    prerequisites := ["在草原承包经营期内"]
    exceptions := ["个别确需适当调整的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府和县级人民政府草原行政主管部门批准"]
    proceduralTiming := some "草原承包经营期内"
    decode := noAdjustmentTerms.decodeExact
        "对承包经营者使用的草原进行调整"
        "在草原承包经营期内，不得对承包经营者使用的草原进行调整；"
    auditModelOmissions := true }

@[legal_model] def adjustmentElements : LegalModel (List ContractElement) :=
  adjustment.atSource
    (.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 13) "2"
      "个别确需适当调整的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府和县级人民政府草原行政主管部门批准。")
    [.individualNecessity, .votingThreshold, .townshipApproval, .countyGrasslandApproval] "个别确需适当调整时，须按同款核对表决和两处批准。"

@[legal_model] def adjustmentTerms : LegalModel.EnumerationMapping adjustmentElements :=
  adjustmentElements.mapSingleExplicit
    "个别确需适当调整的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府和县级人民政府草原行政主管部门批准。"
    [.individualNecessity, .votingThreshold, .townshipApproval, .countyGrasslandApproval]

@[legal_model, legal_organization_use] def adjustmentBodies : OrganizationReferences adjustmentTerms :=
  ⟨fun
    | .townshipApproval => some (.organizationType localGovernmentType)
    | _ => none⟩

@[norm_projection] def adjustmentProjection : LegalModel.EnumerationProjection adjustmentElements :=
  { relation := .procedure
    actor := "本集体经济组织"
    prerequisites := ["个别确需适当调整"]
    quantityConstraint := some "三分之二以上成员或者三分之二以上村（牧）民代表"
    decode := adjustmentTerms.decodeExact
        "对承包经营者使用的草原进行个别适当调整的，须经成员会议或代表会议三分之二以上同意，并报乡（镇）人民政府和县级人民政府草原行政主管部门批准"
        "个别确需适当调整的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府和县级人民政府草原行政主管部门批准。"
    auditModelOmissions := true }

@[legal_model] def outsiderElements : LegalModel (List ContractElement) :=
  outsideProcedure.withExpected [.outsideContract, .votingThreshold, .townshipApproval]

@[legal_model] def outsiderTerms : LegalModel.EnumerationMapping outsiderElements :=
  outsiderElements.mapSingleExplicit
    "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原由本集体经济组织以外的单位或者个人承包经营的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府批准。"
    [.outsideContract, .votingThreshold, .townshipApproval]

@[legal_model, legal_organization_use] def outsiderBodies : OrganizationReferences outsiderTerms :=
  ⟨fun
    | .townshipApproval => some (.organizationType localGovernmentType)
    | _ => none⟩

@[norm_projection] def outsiderProjection : LegalModel.EnumerationProjection outsiderElements :=
  { relation := .procedure
    actor := "本集体经济组织"
    prerequisites := ["由本集体经济组织以外的单位或者个人承包经营"]
    quantityConstraint := some "三分之二以上成员或者三分之二以上村（牧）民代表"
    territorialScope := some "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原"
    decode := outsiderTerms.decodeExact
        "由本集体经济组织以外的单位或者个人承包经营草原的，须经成员会议或代表会议三分之二以上同意，并报乡（镇）人民政府批准"
        "集体所有的草原或者依法确定给集体经济组织使用的国家所有的草原由本集体经济组织以外的单位或者个人承包经营的，必须经本集体经济组织成员的村（牧）民会议三分之二以上成员或者三分之二以上村（牧）民代表的同意，并报乡（镇）人民政府批准。"
    auditModelOmissions := true }

@[legal_model] def formElements : LegalModel (List ContractElement) :=
  writtenContract.atSource
    (.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 14) "1"
      "承包经营草原，发包方和承包方应当签订书面合同。")
    [.writtenForm] "发包方和承包方须签订书面合同。"

@[legal_model] def formTerms : LegalModel.EnumerationMapping formElements :=
  formElements.mapSingleExplicit
    "承包经营草原，发包方和承包方应当签订书面合同。"
    [.writtenForm]

@[norm_projection] def formProjection : LegalModel.EnumerationProjection formElements :=
  { relation := .duty
    actor := "发包方和承包方"
    prerequisites := ["承包经营草原"]
    decode := formTerms.decodeExact
        "签订书面草原承包合同"
        "承包经营草原，发包方和承包方应当签订书面合同。"
    auditModelOmissions := true }

@[legal_model] def contentsElements : LegalModel (List ContractElement) :=
  writtenContract.atSource
    (.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 14) "1"
      "草原承包合同的内容应当包括双方的权利和义务、承包草原四至界限、面积和等级、承包期和起止日期、承包草原用途和违约责任等。")
    [.rightsAndDuties, .boundaries, .areaAndGrade, .termAndDates, .useAndBreach] "逐项核对合同明列事项，保留“等”的开放范围。"

@[legal_model] def contentsTerms : LegalModel.EnumerationMapping contentsElements :=
  contentsElements.mapAtoms [
    ("草原承包合同的内容应当包括双方的权利和义务", .rightsAndDuties),
    ("承包草原四至界限", .boundaries),
    ("面积和等级", .areaAndGrade),
    ("承包期和起止日期", .termAndDates),
    ("承包草原用途和违约责任等", .useAndBreach)]

@[norm_projection] def contentsProjection : LegalModel.EnumerationProjection contentsElements :=
  { relation := .duty
    actor := "发包方和承包方"
    prerequisites := ["签订草原承包合同"]
    decode := contentsTerms.decodeSplit "、"
    auditModelOmissions := true }

@[legal_model] def priorityElements : LegalModel (List ContractElement) :=
  priority.withExpected [.expiry, .equalTerms, .firstRefusal]

@[legal_model] def priorityTerms : LegalModel.EnumerationMapping priorityElements :=
  priorityElements.mapSingleExplicit
    "承包期届满，原承包经营者在同等条件下享有优先承包权。"
    [.expiry, .equalTerms, .firstRefusal]

@[norm_projection] def priorityProjection : LegalModel.EnumerationProjection priorityElements :=
  { relation := .right
    actor := "原承包经营者"
    prerequisites := ["承包期届满"]
    proceduralTiming := some "承包期届满"
    decode := priorityTerms.decodeExact
        "在同等条件下享有优先承包权"
        "承包期届满，原承包经营者在同等条件下享有优先承包权。"
    auditModelOmissions := true }

@[legal_model] def contractorElements : LegalModel (List ContractElement) :=
  contractorCare.withExpected [.protection, .development, .agreedUse]

@[legal_model] def contractorTerms : LegalModel.EnumerationMapping contractorElements :=
  contractorElements.mapSingleExplicit
    "承包经营草原的单位和个人，应当履行保护、建设和按照承包合同约定的用途合理利用草原的义务。"
    [.protection, .development, .agreedUse]

@[norm_projection] def contractorProjection : LegalModel.EnumerationProjection contractorElements :=
  { relation := .duty
    actor := "承包经营草原的单位和个人"
    decode := contractorTerms.decodeExact
        "履行保护、建设和按照承包合同约定的用途合理利用草原的义务"
        "承包经营草原的单位和个人，应当履行保护、建设和按照承包合同约定的用途合理利用草原的义务。"
    auditModelOmissions := true }

@[legal_model] def transferPrinciplesElements : LegalModel (List ContractElement) :=
  transferPrinciples.withExpected [.protectedContractRight, .voluntariness, .consideration]

@[legal_model] def transferPrinciplesTerms : LegalModel.EnumerationMapping transferPrinciplesElements :=
  transferPrinciplesElements.mapSingleExplicit
    "草原承包经营权受法律保护，可以按照自愿、有偿的原则依法转让。"
    [.protectedContractRight, .voluntariness, .consideration]

@[norm_projection] def transferPrinciplesProjection : LegalModel.EnumerationProjection transferPrinciplesElements :=
  { relation := .right
    actor := "草原承包经营权人"
    decode := transferPrinciplesTerms.decodeExact
        "草原承包经营权受法律保护，可以按照自愿、有偿的原则依法转让"
        "草原承包经营权受法律保护，可以按照自愿、有偿的原则依法转让。"
    auditModelOmissions := true }

@[legal_model] def transfereeElements : LegalModel (List ContractElement) :=
  transfereeCare.withExpected [.husbandryCapacity, .protection, .development, .agreedUse]

@[legal_model] def transfereeTerms : LegalModel.EnumerationMapping transfereeElements :=
  transfereeElements.mapSingleExplicit
    "草原承包经营权转让的受让方必须具有从事畜牧业生产的能力，并应当履行保护、建设和按照承包合同约定的用途合理利用草原的义务。"
    [.husbandryCapacity, .protection, .development, .agreedUse]

@[norm_projection] def transfereeProjection : LegalModel.EnumerationProjection transfereeElements :=
  { relation := .duty
    actor := "草原承包经营权转让的受让方"
    prerequisites := ["作为草原承包经营权转让的受让方"]
    decode := transfereeTerms.decodeExact
        "必须具有从事畜牧业生产的能力，并应当履行保护、建设和按照承包合同约定的用途合理利用草原的义务"
        "草原承包经营权转让的受让方必须具有从事畜牧业生产的能力，并应当履行保护、建设和按照承包合同约定的用途合理利用草原的义务。"
    auditModelOmissions := true }

@[legal_model] def consentElements : LegalModel (List ContractElement) :=
  transfer.atSource
    (.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 15) "3"
      "草原承包经营权转让应当经发包方同意。")
    [.grantorConsent] "转让须经发包方同意。"

@[legal_model] def consentTerms : LegalModel.EnumerationMapping consentElements :=
  consentElements.mapSingleExplicit
    "草原承包经营权转让应当经发包方同意。"
    [.grantorConsent]

@[norm_projection] def consentProjection : LegalModel.EnumerationProjection consentElements :=
  { relation := .procedure
    actor := "承包方"
    prerequisites := ["转让草原承包经营权"]
    decode := consentTerms.decodeExact
        "草原承包经营权转让应当经发包方同意"
        "草原承包经营权转让应当经发包方同意。"
    auditModelOmissions := true }

@[legal_model] def limitElements : LegalModel (List ContractElement) :=
  withinRemainder.atSource
    (.inEdition ⟨"cn_07_003", "2021-04-29"⟩ (.ordinary 15) "3"
      "承包方与受让方在转让合同中约定的转让期限，不得超过原承包合同剩余的期限。")
    [.remainingTerm] "合同约定期限不得超过原合同剩余期限。"

@[legal_model] def limitTerms : LegalModel.EnumerationMapping limitElements :=
  limitElements.mapSingleExplicit
    "承包方与受让方在转让合同中约定的转让期限，不得超过原承包合同剩余的期限。"
    [.remainingTerm]

@[norm_projection] def limitProjection : LegalModel.EnumerationProjection limitElements :=
  { relation := .prohibition
    actor := "承包方与受让方"
    prerequisites := ["签订草原承包经营权转让合同"]
    decode := limitTerms.decodeExact
        "在转让合同中约定的转让期限超过原承包合同剩余的期限"
        "承包方与受让方在转让合同中约定的转让期限，不得超过原承包合同剩余的期限。"
    auditModelOmissions := true }

-- 同款的不同事项必须各自落在正确段落，转让要件的辅助依据也须指回相应款。
example :
    let ref : ArticleId → String → LawSource.Provision := fun a p =>
      ⟨.registered "cn_07_003", "2021-04-29", a, p⟩
    [internalContract.provision, vote.provision, noAdjustmentElements.provision,
      adjustmentElements.provision, outsideProcedure.provision, writtenContract.provision,
      formElements.provision, contentsElements.provision, priority.provision, contractorCare.provision,
      transferPrinciples.provision, transfereeCare.provision, withinRemainder.provision,
      consentElements.provision, limitElements.provision] =
    [ref 13 "1", ref 13 "2", ref 13 "2", ref 13 "2", ref 13 "3",
      ref 14 "1", ref 14 "1", ref 14 "1", ref 14 "1", ref 14 "2",
      ref 15 "1", ref 15 "2", ref 15 "3", ref 15 "3", ref 15 "3"] ∧
    transfer.supporting.map (fun s => s.provision) = [ref 15 "1", ref 15 "2"] := by
  exact ⟨rfl, rfl⟩

example :
    adjustmentBodies.referent .townshipApproval = some (.organizationType localGovernmentType) ∧
    outsiderBodies.referent .townshipApproval = some (.organizationType localGovernmentType) ∧
    outsiderBodies.referent .countyGrasslandApproval = none ∧
    adjustmentProjection.decode "由乡（镇）人民政府单独批准" = none ∧
    limitProjection.decode "转让合同的约定期限可以超过原合同剩余期限" = none := by
  decide +kernel

end CnLaw.Semantics.Ecology.Grassland.ContractAdjustment
