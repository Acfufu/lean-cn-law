import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国国防交通法》第20、21、22、24条　工程建设与设施使用
2016年9月3日通过，2017年1月1日起施行。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230724_3205417.html

同一交通工程，核对已到核查时点的各环节。第20、21条先查各项是否齐备，
再按设施类别和增建目的判断是否存在缺项。第22、24条针对国防交通工程设施。
-/

namespace CnLaw.Semantics.Administrative.DefenseTransport.FacilityWorks
open CnLaw CnLaw.Organization

@[legal_model] structure Stage where
  procedure : FactStatus
  technical : FactStatus
  defense : FactStatus

@[legal_model] private def stage (s : Stage) : FactStatus :=
  FactStatus.all [s.procedure, s.technical, s.defense]

/-- 同一环节中主体工程与增建项目的同期组号，任一无法认定则留空。 -/
@[legal_model] abbrev PeriodPair := Option (Nat × Nat)

@[legal_model] def samePeriod : PeriodPair → FactStatus
  | none => .undetermined
  | some (x,y) => FactStatus.ofBool (decide (x = y))

@[legal_model] def plannedWorks : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2016-09-03"⟩ 20 "1"
       "建设国防交通工程设施，应当以国防交通工程设施建设规划为依据，保障战时和平时特殊情况下国防交通畅通。"
     methods := [.literal]
     conclusion := "规划依据、战时畅通保障与平时特殊情况下畅通保障均须具备。"
     scopeNote := "三项分别查证，保障能力不以发生战争为前提。"
     externalFacts := ["规划依据、战时与平时特殊情况下的畅通保障。"] },
   fun plan war special => FactStatus.all [plan, war, special]⟩

@[legal_model] def otherWorks : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2016-09-03"⟩ 20 "2"
       "建设其他交通工程设施，应当依法贯彻国防要求，在建设中采用增强其国防功能的工程技术措施，提高国防交通保障能力。"
     methods := [.literal]
     conclusion := "其他工程也须依法贯彻国防要求，采用增强国防功能的技术措施，提高保障能力。"
     scopeNote := "只核其他交通工程设施建设，不设量化增幅。"
     externalFacts := ["依法贯彻要求、施工中增强国防功能的技术措施、保障能力提升。"] },
   fun duties engineering improved => FactStatus.all [duties, engineering, improved]⟩

@[legal_model] def standards : LegalModel (Stage → Stage → Stage → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2016-09-03"⟩ 21 "1"
       "国防交通工程设施应当按照基本建设程序、相关技术标准和规范以及国防要求进行设计、施工和竣工验收。"
     methods := [.literal]
     conclusion := "设计、施工、竣工验收各阶段均受程序、技术标准和规范及国防要求约束。"
     scopeNote := "仅对国防交通工程设施，按阶段核查。"
     externalFacts := ["各阶段的基本建设程序、相关技术标准和规范、国防要求。"] },
   fun design build acceptance => FactStatus.all [stage design, stage build, stage acceptance]⟩

@[legal_model] def participation : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2016-09-03"⟩ 21 "1"
       "相关人民政府国防交通主管机构组织军队有关部门参与项目的设计审定、竣工验收等工作。"
     methods := [.literal]
     conclusion := "相关人民政府国防交通主管机构须组织军队有关部门参与设计审定、竣工验收等工作。"
     scopeNote := "检查组织参与，不要求军方批准。其他适用工作范围另核。"
     externalFacts := ["该机构组织军队有关部门参与设计审定、竣工验收、其余适用工作是否齐备。"] },
   fun review acceptance rest => FactStatus.all [review, acceptance, rest]⟩

@[legal_model] def synchrony : LegalModel (PeriodPair → PeriodPair → PeriodPair → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2016-09-03"⟩ 21 "2"
       "交通工程设施建设中为增加国防功能修建的项目应当与主体工程同步设计、同步建设、同步验收。"
     methods := [.literal]
     conclusion := "增加国防功能的项目与主体工程在设计、建设、验收三个环节均须同步。"
     scopeNote := "同一环节两项目的同期组别由外部确定，不从日期推定。"
     externalFacts := ["设计、建设、验收各环节经认定可比较的组别编号。"] },
   fun d b a => FactStatus.all [samePeriod d, samePeriod b, samePeriod a]⟩

@[legal_model] def missingAccess : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2016-09-03"⟩ 22 "1"
       "国防交通工程设施在满足国防活动需要的前提下，应当为经济社会活动提供便利。"
     methods := [.literal]
     conclusion := "满足国防活动需要时，应为经济社会活动提供便利。"
     scopeNote := "查国防交通工程设施应提供而未提供便利，不据此授予特定使用权。"
     externalFacts := ["国防活动需要已满足、已为经济社会活动提供便利。"] },
   fun needs provided => needs.and provided.not⟩

@[legal_model] def prohibitedUse : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_061", "2016-09-03"⟩ 24 "1"
       "任何组织和个人进行生产和其他活动，不得影响国防交通工程设施的正常使用，不得危及国防交通工程设施的安全。"
     methods := [.literal]
     conclusion := "影响正常使用或危及安全任一项即触及禁令。"
     scopeNote := "任何组织和个人的生产和其他活动，针对国防交通工程设施。"
     externalFacts := ["活动对正常使用的影响、对安全的危及。"] },
   fun interference danger => interference.or danger⟩

/-- 按两种可能分类分别核对。分类未定时只保留两支共同的判断。 -/
@[legal_model] private def byKind (defense yes no : FactStatus) : FactStatus :=
  match defense with
  | .established => yes
  | .negated => no
  | .undetermined => if yes = no then yes else .undetermined

@[legal_model] structure Works where
  defenseFacility : FactStatus
  plan : FactStatus
  wartime : FactStatus
  specialPeacetime : FactStatus
  requirements : FactStatus
  enhancement : FactStatus
  increasedCapacity : FactStatus
  design : Stage
  construction : Stage
  acceptance : Stage
  organizedReview : FactStatus
  organizedAcceptance : FactStatus
  otherParticipation : FactStatus
  addsDefenseFunction : FactStatus
  designPeriods : PeriodPair
  buildPeriods : PeriodPair
  acceptancePeriods : PeriodPair

/-- 第20条两条路径叠加第21条第1款的专门要求。 -/
@[legal_model] def basicChecks (w : Works) : FactStatus :=
  byKind w.defenseFacility
    (FactStatus.all [
      plannedWorks.expected w.plan w.wartime w.specialPeacetime,
      standards.expected w.design w.construction w.acceptance,
      participation.expected w.organizedReview w.organizedAcceptance w.otherParticipation])
    (otherWorks.expected w.requirements w.enhancement w.increasedCapacity)

/-- 第21条第2款按增建目的单独适用。肯定表示至少存在一处缺项，不分配责任。 -/
@[legal_model] def worksGap : LegalModel (Works → FactStatus) :=
  ⟨{ source := synchrony.reading.source
     methods := [.literal, .systematic]
     conclusion := "增建项目的三同步要求独立于工程类别，任一适用要求欠缺即报告缺项。"
     scopeNote := "仅核第20、21条的工程环节，不推出验收无效。"
     supporting := [
       ⟨plannedWorks.reading.source, .relatedProvision, "国防交通工程设施建设依据与保障。"⟩,
       ⟨otherWorks.reading.source, .relatedProvision, "其他交通工程设施的建设要求。"⟩,
       ⟨standards.reading.source, .relatedProvision, "各阶段适用标准。"⟩,
       ⟨participation.reading.source, .relatedProvision, "军队有关部门参与。"⟩]
     externalFacts := ["设施类别、增建目的及各环节履行事实。"] },
   fun w => (basicChecks w).not.or (w.addsDefenseFunction.and
     (synchrony.expected w.designPeriods w.buildPeriods w.acceptancePeriods).not)⟩

theorem planned_iff (p w s : FactStatus) :
    plannedWorks.expected p w s = .established ↔
      p = .established ∧ w = .established ∧ s = .established := by
  simp [plannedWorks, FactStatus.all_eq_established_iff]

theorem other_gap_iff (w : Works) (h : w.defenseFacility = .negated) :
    basicChecks w = .negated ↔
      w.requirements = .negated ∨ w.enhancement = .negated ∨ w.increasedCapacity = .negated := by
  simp [basicChecks, byKind, h, otherWorks, FactStatus.all, FactStatus.and_eq_negated_iff]

/-- 对任何确定结论，所有尚未排除的工程类别都须支持它。 -/
theorem basic_checks_decided_iff (w : Works) (v : FactStatus) (hv : v ≠ .undetermined) :
    basicChecks w = v ↔
      (w.defenseFacility ≠ .negated →
        FactStatus.all [
          FactStatus.all [w.plan, w.wartime, w.specialPeacetime],
          FactStatus.all ([w.design, w.construction, w.acceptance].map
            fun s => FactStatus.all [s.procedure, s.technical, s.defense]),
          FactStatus.all [w.organizedReview, w.organizedAcceptance, w.otherParticipation]] = v) ∧
      (w.defenseFacility ≠ .established →
        FactStatus.all [w.requirements, w.enhancement, w.increasedCapacity] = v) := by
  have consensus (k d o : FactStatus) : byKind k d o = v ↔
      (k ≠ .negated → d = v) ∧ (k ≠ .established → o = v) := by
    cases k <;> simp [byKind]
    split <;> grind
  exact consensus _ _ _

theorem pending_kind_gap (w : Works) (hk : w.defenseFacility = .undetermined)
    (hp : w.plan = .negated) (he : w.enhancement = .negated) :
    basicChecks w = .negated := by
  have h₁ : plannedWorks.expected w.plan w.wartime w.specialPeacetime = .negated := by
    simp [plannedWorks, FactStatus.all_eq_negated_iff, hp]
  have h₂ : otherWorks.expected w.requirements w.enhancement w.increasedCapacity = .negated := by
    simp [otherWorks, FactStatus.all_eq_negated_iff, he]
  simp [basicChecks, hk, byKind, h₁, h₂, FactStatus.all, FactStatus.and]

theorem standards_gap_iff (d b a : Stage) :
    standards.expected d b a = .negated ↔
      ∃ s ∈ [d,b,a], s.procedure = .negated ∨ s.technical = .negated ∨ s.defense = .negated := by
  simp [standards, stage, FactStatus.all, FactStatus.and_eq_negated_iff]

theorem participation_gap_iff (r a t : FactStatus) :
    participation.expected r a t = .negated ↔
      r = .negated ∨ a = .negated ∨ t = .negated := by
  simp [participation, FactStatus.all, FactStatus.and_eq_negated_iff]

private theorem same_iff (p : PeriodPair) :
    samePeriod p = .established ↔ ∃ n, p = some (n,n) := by
  rcases p with _ | ⟨x,y⟩
  · simp [samePeriod]
  by_cases h : x = y <;> simp [samePeriod, h, FactStatus.ofBool, eq_comm]

theorem synchrony_iff (d b a : PeriodPair) :
    synchrony.expected d b a = .established ↔
      (∃ n, d = some (n,n)) ∧ (∃ n, b = some (n,n)) ∧ (∃ n, a = some (n,n)) := by
  simp [synchrony, FactStatus.all_eq_established_iff, same_iff]

/-- 只有可比较且组号不同才算确定不同步。 -/
theorem synchrony_gap_iff (d b a : PeriodPair) :
    synchrony.expected d b a = .negated ↔
      ∃ p ∈ [d,b,a], ∃ x y, p = some (x,y) ∧ x ≠ y := by
  have mismatch (p : PeriodPair) :
      samePeriod p = .negated ↔ ∃ x y, p = some (x,y) ∧ x ≠ y := by
    rcases p with _ | ⟨x,y⟩
    · simp [samePeriod]
    by_cases h : x = y <;> simp [samePeriod, FactStatus.ofBool, h, and_assoc]
  simp [synchrony, FactStatus.all, FactStatus.and_eq_negated_iff, mismatch]

theorem synchrony_limits (n : Nat) :
    synchrony.expected (some (n,n)) (some (1,1)) (some (2,2)) = .established ∧
    synchrony.expected (some (n,n+1)) none (some (2,2)) = .negated ∧
    synchrony.expected (some (n,n)) (some (n+1,n)) (some (2,2)) = .negated ∧
    synchrony.expected (some (n,n)) (some (1,1)) none = .undetermined := by
  simp [synchrony, samePeriod, FactStatus.all, FactStatus.and, FactStatus.ofBool]

theorem works_gap_iff (w : Works) :
    worksGap.expected w = .established ↔ basicChecks w = .negated ∨
      (w.addsDefenseFunction = .established ∧
        (samePeriod w.designPeriods = .negated ∨ samePeriod w.buildPeriods = .negated ∨
         samePeriod w.acceptancePeriods = .negated)) := by
  simp [worksGap, FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, synchrony, FactStatus.all, FactStatus.and_eq_negated_iff]

/-- 同一普通交通工程。只有是否为增加国防功能而修建这一事实变化。 -/
theorem ordinary_project_boundary (w : Works) (h : w.defenseFacility = .negated)
    (hr : w.requirements = .established) (he : w.enhancement = .established)
    (hc : w.increasedCapacity = .established) (n : Nat)
    (hd : w.designPeriods = some (n,n+1)) :
    worksGap.expected w = w.addsDefenseFunction := by
  have hm : samePeriod w.designPeriods = .negated := by
    simp [hd, samePeriod, FactStatus.ofBool]
  simp [worksGap, basicChecks, byKind, h, otherWorks, hr, he, hc, synchrony,
    FactStatus.all, hm, FactStatus.and, FactStatus.or, FactStatus.not]
  cases w.addsDefenseFunction <;> rfl

/-- 目的未定时，仍可由三项均同步排除同步缺项。 -/
theorem no_works_gap_iff (w : Works) :
    worksGap.expected w = .negated ↔ basicChecks w = .established ∧
      (w.addsDefenseFunction = .negated ∨
       ((∃ n, w.designPeriods = some (n,n)) ∧ (∃ n, w.buildPeriods = some (n,n)) ∧
        (∃ n, w.acceptancePeriods = some (n,n)))) := by
  simp [worksGap, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, synchrony_iff]

theorem pending_kind_split (w : Works) (hk : w.defenseFacility = .undetermined)
    (hp : w.plan = .negated) (hr : w.requirements = .established)
    (he : w.enhancement = .established) (hc : w.increasedCapacity = .established)
    (ha : w.addsDefenseFunction = .negated) :
    worksGap.expected w = .undetermined := by
  simp [worksGap, basicChecks, byKind, hk, plannedWorks, hp, otherWorks, hr, he, hc, ha,
    FactStatus.all, FactStatus.and, FactStatus.or, FactStatus.not]

theorem missed_review (w : Works) (hk : w.defenseFacility = .established)
    (hr : w.organizedReview = .negated) : worksGap.expected w = .established := by
  apply (works_gap_iff w).mpr
  left
  simp [basicChecks, hk, byKind, FactStatus.all, FactStatus.and_eq_negated_iff,
    participation_gap_iff, hr]

/-- 同一工程已核实规划、保障、各阶段标准及组织参与，逐一改变验收事实。 -/
theorem acceptance_boundary (n : Nat) :
    let s : Stage := ⟨.established, .established, .established⟩
    let w : Works := {
      defenseFacility := .established
      plan := .established
      wartime := .established
      specialPeacetime := .established
      requirements := .undetermined
      enhancement := .undetermined
      increasedCapacity := .undetermined
      design := s
      construction := s
      acceptance := s
      organizedReview := .established
      organizedAcceptance := .established
      otherParticipation := .established
      addsDefenseFunction := .established
      designPeriods := some (0,0)
      buildPeriods := some (1,1)
      acceptancePeriods := some (n,n) }
    worksGap.expected w = .negated ∧
    worksGap.expected { w with acceptancePeriods := none } = .undetermined ∧
    worksGap.expected { w with acceptancePeriods := some (n,n+1) } = .established ∧
    worksGap.expected { w with organizedAcceptance := .negated } = .established ∧
    worksGap.expected { w with acceptance := { s with technical := .negated } } = .established := by
  simp [worksGap, basicChecks, byKind, plannedWorks, standards, stage, participation,
    synchrony, samePeriod, FactStatus.ofBool, FactStatus.all, FactStatus.and,
    FactStatus.or, FactStatus.not]

theorem access_gap_iff (n p : FactStatus) :
    missingAccess.expected n p = .established ↔ n = .established ∧ p = .negated := by
  cases n <;> cases p <;> decide

theorem no_access_gap_iff (n p : FactStatus) :
    missingAccess.expected n p = .negated ↔ n = .negated ∨ p = .established := by
  cases n <;> cases p <;> decide

theorem safety_iff (i d : FactStatus) :
    prohibitedUse.expected i d = .established ↔ i = .established ∨ d = .established := by
  exact FactStatus.or_eq_established_iff i d

theorem no_prohibited_use_iff (i d : FactStatus) :
    prohibitedUse.expected i d = .negated ↔ i = .negated ∧ d = .negated := by
  exact FactStatus.or_eq_negated_iff i d

theorem access_no_waiver (i : FactStatus) :
    missingAccess.expected .established .established = .negated ∧
    prohibitedUse.expected i .established = .established ∧
    prohibitedUse.expected .established i = .established ∧
    prohibitedUse.expected .negated i = i := by
  cases i <;> decide

theorem needs_boundary :
    missingAccess.expected .established .negated = .established ∧
    missingAccess.expected .negated .negated = .negated ∧
    missingAccess.expected .undetermined .negated = .undetermined := by decide

/-- 按规范记录定位，两项不同主体的第21条第1款记录共用同一款号。 -/
@[legal_model, legal_non_action] inductive Clause where
  | plannedWorks
  | otherWorks
  | standards
  | participation
  | synchrony
  | missingAccess
  | prohibitedUse
  deriving DecidableEq, Repr

@[legal_model] def r20p1 : LegalModel (List Clause) :=
  plannedWorks.reading.source.literalModel
    "规划依据、战时畅通保障与平时特殊情况下畅通保障均须具备。"
    "第20条第1款，具体事实核查见 plannedWorks。" [.plannedWorks]

@[legal_model] def r20p1Map : LegalModel.EnumerationMapping r20p1 :=
  r20p1.mapSingle "建设国防交通工程设施，应当以国防交通工程设施建设规划为依据，保障战时和平时特殊情况下国防交通畅通。"

@[norm_projection] def r20p1Projection : LegalModel.EnumerationProjection r20p1 :=
  r20p1Map.statement .duty "建设国防交通工程设施的单位"
    (decode := r20p1Map.decodeExact
      "以国防交通工程设施建设规划为依据，保障战时和平时特殊情况下国防交通畅通"
      "建设国防交通工程设施，应当以国防交通工程设施建设规划为依据，保障战时和平时特殊情况下国防交通畅通。")
    (prerequisites := ["建设国防交通工程设施"])

@[legal_model] def r20p2 : LegalModel (List Clause) :=
  otherWorks.reading.source.literalModel
    "其他工程也须依法贯彻国防要求，采用增强国防功能的技术措施，提高保障能力。"
    "第20条第2款，具体事实核查见 otherWorks。" [.otherWorks]

@[legal_model] def r20p2Map : LegalModel.EnumerationMapping r20p2 :=
  r20p2.mapSingle "建设其他交通工程设施，应当依法贯彻国防要求，在建设中采用增强其国防功能的工程技术措施，提高国防交通保障能力。"

@[norm_projection] def r20p2Projection : LegalModel.EnumerationProjection r20p2 :=
  r20p2Map.statement .duty "建设其他交通工程设施的单位"
    (decode := r20p2Map.decodeExact
      "依法贯彻国防要求，在建设中采用增强其国防功能的工程技术措施，提高国防交通保障能力"
      "建设其他交通工程设施，应当依法贯彻国防要求，在建设中采用增强其国防功能的工程技术措施，提高国防交通保障能力。")
    (prerequisites := ["建设其他交通工程设施"])

@[legal_model] def r21p1Standards : LegalModel (List Clause) :=
  standards.reading.source.literalModel
    "设计、施工、竣工验收各阶段均受程序、技术标准和规范及国防要求约束。"
    "第21条第1款，具体事实核查见 standards。" [.standards]

@[legal_model] def r21p1StandardsMap : LegalModel.EnumerationMapping r21p1Standards :=
  r21p1Standards.mapSingle "国防交通工程设施应当按照基本建设程序、相关技术标准和规范以及国防要求进行设计、施工和竣工验收。"

@[norm_projection] def r21p1StandardsProjection : LegalModel.EnumerationProjection r21p1Standards :=
  r21p1StandardsMap.statement .duty "国防交通工程设施的设计、施工和竣工验收单位"
    (decode := r21p1StandardsMap.decodeExact
      "按照基本建设程序、相关技术标准和规范以及国防要求进行设计、施工和竣工验收"
      "国防交通工程设施应当按照基本建设程序、相关技术标准和规范以及国防要求进行设计、施工和竣工验收。")
    (prerequisites := ["国防交通工程设施"])

@[legal_model] def r21p1Participation : LegalModel (List Clause) :=
  participation.reading.source.literalModel
    "相关人民政府国防交通主管机构须组织军队有关部门参与设计审定、竣工验收等工作。"
    "第21条第1款，具体事实核查见 participation。" [.participation]

@[legal_model] def r21p1ParticipationMap : LegalModel.EnumerationMapping r21p1Participation :=
  r21p1Participation.mapSingle "相关人民政府国防交通主管机构组织军队有关部门参与项目的设计审定、竣工验收等工作。"

@[norm_projection] def r21p1ParticipationProjection : LegalModel.EnumerationProjection r21p1Participation :=
  r21p1ParticipationMap.statement .procedure "相关人民政府国防交通主管机构"
    (decode := r21p1ParticipationMap.decodeExact
      "组织军队有关部门参与项目的设计审定、竣工验收等工作"
      "相关人民政府国防交通主管机构组织军队有关部门参与项目的设计审定、竣工验收等工作。")
    (prerequisites := ["国防交通工程设施项目"])

@[legal_model] def r21p2 : LegalModel (List Clause) :=
  synchrony.reading.source.literalModel
    "增加国防功能的项目与主体工程在设计、建设、验收三个环节均须同步。"
    "第21条第2款，具体事实核查见 synchrony。" [.synchrony]

@[legal_model] def r21p2Map : LegalModel.EnumerationMapping r21p2 :=
  r21p2.mapSingle "交通工程设施建设中为增加国防功能修建的项目应当与主体工程同步设计、同步建设、同步验收。"

@[norm_projection] def r21p2Projection : LegalModel.EnumerationProjection r21p2 :=
  r21p2Map.statement .duty "交通工程设施建设单位"
    (decode := r21p2Map.decodeExact
      "为增加国防功能修建的项目应当与主体工程同步设计、同步建设、同步验收"
      "交通工程设施建设中为增加国防功能修建的项目应当与主体工程同步设计、同步建设、同步验收。")
    (prerequisites := ["交通工程设施建设中为增加国防功能修建的项目"])

@[legal_model] def r22p1 : LegalModel (List Clause) :=
  missingAccess.reading.source.literalModel
    "满足国防活动需要时，应为经济社会活动提供便利。"
    "第22条第1款，具体事实核查见 missingAccess。" [.missingAccess]

@[legal_model] def r22p1Map : LegalModel.EnumerationMapping r22p1 :=
  r22p1.mapSingle "国防交通工程设施在满足国防活动需要的前提下，应当为经济社会活动提供便利。"

@[norm_projection] def r22p1Projection : LegalModel.EnumerationProjection r22p1 :=
  r22p1Map.statement .duty "国防交通工程设施管理单位"
    (decode := r22p1Map.decodeExact
      "在满足国防活动需要的前提下，为经济社会活动提供便利"
      "国防交通工程设施在满足国防活动需要的前提下，应当为经济社会活动提供便利。")
    (prerequisites := ["满足国防活动需要"])

@[legal_model] def r24p1 : LegalModel (List Clause) :=
  prohibitedUse.reading.source.literalModel
    "影响正常使用或危及安全任一项即触及禁令。"
    "第24条第1款，具体事实核查见 prohibitedUse。" [.prohibitedUse]

@[legal_model] def r24p1Map : LegalModel.EnumerationMapping r24p1 :=
  r24p1.mapSingle "任何组织和个人进行生产和其他活动，不得影响国防交通工程设施的正常使用，不得危及国防交通工程设施的安全。"

@[norm_projection] def r24p1Projection : LegalModel.EnumerationProjection r24p1 :=
  r24p1Map.statement .prohibition "任何组织和个人"
    (decode := r24p1Map.decodeExact
      "不得影响国防交通工程设施的正常使用，不得危及国防交通工程设施的安全"
      "任何组织和个人进行生产和其他活动，不得影响国防交通工程设施的正常使用，不得危及国防交通工程设施的安全。")
    (prerequisites := ["进行生产和其他活动"])

end CnLaw.Semantics.Administrative.DefenseTransport.FacilityWorks
