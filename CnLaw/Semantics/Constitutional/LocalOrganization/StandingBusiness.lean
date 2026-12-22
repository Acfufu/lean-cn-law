import CnLaw.Semantics.Constitutional.LocalOrganization.DispatchedOrgans

/-!
# 《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》常委会行权与办事程序

2022-03-11 第六次修正，2022-03-12 施行。全国人大常委会公报第 280、282、283 页。
https://wb.flk.npc.gov.cn/flfg/PDF/44f2b4433377411b91c4ea4e29ef34df.pdf

第48条核本届常委会能否继续行权，第52至54条分开联名提出、决定是否提请审议与暂缓表决，
第55、56条分开代理主任与代表资格审查委员会的人事程序。每次只核同一事项。
各入口的 scope 表示相应主体、事项身份和记录一致性已核实，越界或冲突不作结论。
-/
namespace CnLaw.Semantics.LocalOrganization.StandingBusiness
open CnLaw CnLaw.Organization

@[legal_auxiliary "通用三值投影，范围没有确认时保留未定"]
def scopedFact (scope value : FactStatus) : FactStatus :=
  if scope = .established then value else .undetermined

@[legal_auxiliary "三值合取的否定条件"]
private theorem eitherFalse (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-- 两项依次为本届任期已满、原常委会仍行权。 -/
@[legal_model] def continuity : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 48 "1"
       "县级以上的地方各级人民代表大会常务委员会每届任期同本级人民代表大会每届任期相同，它行使职权到下届本级人民代表大会选出新的常务委员会为止。"
     methods := [.literal]
     conclusion := "任期随本级人大，行权终点取下届选出新常委会这一事件。"
     scopeNote := "只核已就任的县级以上地方人大常委会，不判断个人资格。"
     externalFacts := ["主体及记录一致性、本级人大任期是否已满、下届本级人大是否已选出新常委会。"] },
   fun scope expired elected => (scopedFact scope expired, scopedFact scope elected.not)⟩

theorem standing_handover_status (expired elected : FactStatus) :
    continuity.expected .established expired elected =
      (expired, if elected = .established then .negated else
        if elected = .negated then .established else .undetermined) := by
  cases elected <;> rfl

theorem standing_holdover_iff (s e n : FactStatus) :
    continuity.expected s e n = (.established, .established) ↔
      s = .established ∧ e = .established ∧ n = .negated := by
  cases s <;> cases e <;> cases n <;> decide

/-! ## 组成人员联名。县级为肯定，法定较高层级为否，未分清两档为待核。 -/

@[legal_auxiliary "检查已知的部分计数是否与正总数矛盾，缺数不等于矛盾"]
def inconsistentCounts : Option (Nat × Nat) → Bool
  | none => false
  | some (n,k) => decide (n = 0 ∨ n < k)

/-- 总人数和不同联名人数均按本级常委会组成人员计。 -/
@[legal_model] def jointMinimum :
    LegalModel (FactStatus → Option (Nat × Nat) → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 52 "3"
       "省、自治区、直辖市、自治州、设区的市的人民代表大会常务委员会组成人员五人以上联名，县级的人民代表大会常务委员会组成人员三人以上联名"
     methods := [.literal]
     conclusion := "以上含本数。两档都够或都不够时无需再区分层级。"
     scopeNote := "单独核算人数，不能推出提请审议。"
     externalFacts := ["是否县级、在任总数与联名数，缺数或资格未核时传空。"] },
   fun county counts => match counts with
     | none => .undetermined
     | some (total, k) =>
       if inconsistentCounts (some (total,k)) then .undetermined
       else if k ≥ 5 then .established else if k ≥ 3 then county else .negated⟩

theorem standing_joint_bands (c : FactStatus) (n k : Nat) (hn : 0 < n) (hk : k ≤ n) :
    jointMinimum.expected c (some (n,k)) =
      if k < 3 then .negated else if k < 5 then c else .established := by
  simp only [jointMinimum, inconsistentCounts, decide_eq_true_eq, ge_iff_le]
  repeat' first | rfl | omega | split

theorem standing_joint_neighbors (c : FactStatus) (n : Nat) (h : 6 ≤ n) :
    [2,3,4,5,6].map (fun k => jointMinimum.expected c (some (n,k))) =
      [.negated,c,c,.established,.established] := by
  simp [jointMinimum, inconsistentCounts, show n ≠ 0 by omega, show ¬ n < 2 by omega, show ¬ n < 3 by omega,
    show ¬ n < 4 by omega, show ¬ n < 5 by omega, show ¬ n < 6 by omega]

theorem standing_joint_bad_counts (c : FactStatus) (n k : Nat) (bad : n = 0 ∨ n < k) :
    jointMinimum.expected c none = .undetermined ∧
    jointMinimum.expected c (some (n,k)) = .undetermined := by
  simp [jointMinimum, inconsistentCounts, bad]

/-- 联名议案只核提出条件。 -/
@[legal_model] def memberMotion :
    LegalModel (FactStatus → FactStatus → Option (Nat × Nat) → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 52 "3"
       "可以向本级常务委员会提出属于常务委员会职权范围内的议案"
     methods := [.literal]
     conclusion := "联名达标还须议案属于常委会职权范围。"
     scopeNote := "本级常委会组成人员向本级常委会提出的路径。"
     supporting := [⟨jointMinimum.reading.source, .relatedProvision, "同款联名人数。"⟩]
     externalFacts := ["主体和受理机关、是否县级、人数、事项是否属职权范围。"] },
   fun scope c counts power =>
     if inconsistentCounts counts then .undetermined else
     scopedFact scope ((jointMinimum.expected c counts).and power)⟩

/-- 交专门委员会的路径中，各步均以主任会议决定是否提请审议的时点为界。 -/
@[legal_model] def priorReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 52 "3"
       "由主任会议决定是否提请常务委员会会议审议，或者先交有关的专门委员会审议、提出报告，再决定是否提请常务委员会会议审议。"
     methods := [.literal]
     conclusion := "直接决定无需前置报告。选择先交审议的路径须在决定前完成审议并提出报告。"
     scopeNote := "只核主任会议作决定时的前置步骤，不推断决定方向。"
     externalFacts := ["本款联名议案和决定主体、是否选择先交路径、已交有关专门委员会审议完毕、已在审议后且决定前提出报告。"] },
   fun scope referred reviewed report =>
     if reviewed = .negated ∧ report = .established then .undetermined else
     scopedFact scope (referred.not.or (reviewed.and report))⟩

theorem standing_motion_conditions (c p : FactStatus) (counts : Option (Nat × Nat))
    (ok : inconsistentCounts counts = false) :
    let m := memberMotion.expected .established c counts p
    (m = .established ↔ jointMinimum.expected c counts = .established ∧ p = .established) ∧
    (m = .negated ↔ jointMinimum.expected c counts = .negated ∨ p = .negated) := by
  simp [memberMotion, scopedFact, ok, FactStatus.and_eq_established_iff, eitherFalse]

theorem standing_review_order (r a b : FactStatus) :
    priorReview.expected .established r a b =
      if a = .negated ∧ b = .established then .undetermined
      else if r = .negated ∨ (a = .established ∧ b = .established) then .established
      else if r = .established ∧ (a = .negated ∨ b = .negated) then .negated
      else .undetermined := by
  cases r <;> cases a <;> cases b <;> decide

/-- 质询案提出时逐项核实的形式与时间要件。 -/
@[legal_model] structure InquiryFiling where
  inMeeting : FactStatus
  written : FactStatus
  namesTarget : FactStatus
  statesQuestion : FactStatus
  statesContent : FactStatus

@[legal_model] def memberInquiry :
    LegalModel (FactStatus → FactStatus → Option (Nat × Nat) → InquiryFiling → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 53 "1"
       "在常务委员会会议期间，省、自治区、直辖市、自治州、设区的市的人民代表大会常务委员会组成人员五人以上联名，县级的人民代表大会常务委员会组成人员三人以上联名，可以向常务委员会书面提出对本级人民政府及其工作部门、监察委员会、人民法院、人民检察院的质询案。质询案必须写明质询对象、质询的问题和内容。"
     methods := [.literal]
     conclusion := "与联名议案同档计数，另须在会期内书面提出并写明三项。"
     scopeNote := "外部核实受质询机关确属本款范围，另查文书是否写明对象。"
     supporting := [⟨jointMinimum.reading.source, .relatedProvision, "相同层级与人数的计算依据。"⟩]
     externalFacts := ["本级组成人员、常委会与受质询机关资格，是否县级，人数，会期及文书各项事实。"] },
   fun scope c counts f =>
     if inconsistentCounts counts then .undetermined else
     scopedFact scope (FactStatus.all [
     jointMinimum.expected c counts, f.inMeeting, f.written, f.namesTarget,
     f.statesQuestion, f.statesContent])⟩

theorem standing_inquiry_conditions (c : FactStatus) (counts : Option (Nat × Nat))
    (f : InquiryFiling) (ok : inconsistentCounts counts = false) :
    let q := memberInquiry.expected .established c counts f
    (q = .established ↔ jointMinimum.expected c counts = .established ∧
      f.inMeeting = .established ∧ f.written = .established ∧ f.namesTarget = .established ∧
      f.statesQuestion = .established ∧ f.statesContent = .established) ∧
    (q = .negated ↔ jointMinimum.expected c counts = .negated ∨
      f.inMeeting = .negated ∨ f.written = .negated ∨ f.namesTarget = .negated ∨
      f.statesQuestion = .negated ∨ f.statesContent = .negated) := by
  simp [memberInquiry, ok, scopedFact, FactStatus.all, FactStatus.and_eq_established_iff, eitherFalse]

theorem standing_inconsistent_filings (s c p : FactStatus) (n k : Nat)
    (bad : n = 0 ∨ n < k) (f : InquiryFiling) :
    memberMotion.expected s c (some (n,k)) p = .undetermined ∧
    memberInquiry.expected s c (some (n,k)) f = .undetermined := by
  simp [memberMotion, memberInquiry, inconsistentCounts, bad]

theorem standing_missing_signatures (c p : FactStatus) (f : InquiryFiling) :
    memberMotion.expected .established c none p =
      (if p = .negated then .negated else .undetermined) ∧
    memberInquiry.expected .established c none f =
      (if f.inMeeting = .negated ∨ f.written = .negated ∨ f.namesTarget = .negated ∨
        f.statesQuestion = .negated ∨ f.statesContent = .negated then .negated
       else .undetermined) := by
  constructor
  · cases p <;> rfl
  · have h := standing_inquiry_conditions c none f rfl
    simp [jointMinimum] at h
    cases he : memberInquiry.expected .established c none f <;> rw [he] at h <;>
      simp_all

/-- 主任会议暂缓表决时，分列提出后续意见的要求与已触发而尚未提出的情形。 -/
@[legal_model] def deferredVote :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 54 "2.3"
       "（三）决定是否将议案和决定草案、决议草案提请常务委员会全体会议表决，对暂不交付表决的，提出下一步处理意见；"
     methods := [.literal]
     conclusion := "暂不交付表决触发提出下一步处理意见的要求，已提出不消除曾经触发这一事实。"
     scopeNote := "仅核主任会议对本项所列事项的处理，不推定期限或责任。"
     externalFacts := ["主任会议与事项资格、是否暂不交付表决、是否已提出下一步处理意见。"] },
   fun scope deferred given =>
     (scopedFact scope deferred, scopedFact scope (deferred.and given.not))⟩

theorem standing_deferred_followup (d g : FactStatus) :
    deferredVote.expected .established d g =
      (d, if d = .negated ∨ g = .established then .negated
          else if d = .established ∧ g = .negated then .established else .undetermined) := by
  cases d <;> cases g <;> decide

/-! ## 代理与任命 -/

/-- 对常委会作出的推选，分开判断人数和被推选者身份。 -/
@[legal_model] def deputyChoice : LegalModel (Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 55 "1"
       "由常务委员会在副主任中推选一人代理主任的职务"
     methods := [.literal]
     conclusion := "一人指恰好一名，且须为副主任。"
     scopeNote := "只核推选结果，未发生推选记零。"
     externalFacts := ["常委会推选人数、所选人员是否均为本常委会副主任。"] },
   fun count deputies => match count with
     | none => FactStatus.undetermined.and deputies
     | some n => if n = 1 then deputies else .negated⟩

theorem standing_deputy_count (n : Nat) (d : FactStatus) :
    (deputyChoice.expected (some n) d = .established ↔ n = 1 ∧ d = .established) ∧
    (deputyChoice.expected (some n) d = .negated ↔ n ≠ 1 ∨ d = .negated) ∧
    deputyChoice.expected none d = (if d = .negated then .negated else .undetermined) := by
  by_cases h : n = 1 <;> cases d <;> simp [deputyChoice, h] <;> decide

theorem standing_deputy_neighbors (d : FactStatus) :
    [0,1,2].map (fun n => deputyChoice.expected (some n) d) = [.negated,d,.negated] := by rfl

/-- 初始事由与后续终止事件分时核定。 -/
@[legal_model] def actingChair : LegalModel (FactStatus → FactStatus → FactStatus →
    Option Nat → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 55 "1"
       "常务委员会主任因为健康情况不能工作或者缺位的时候，由常务委员会在副主任中推选一人代理主任的职务，直到主任恢复健康或者人民代表大会选出新的主任为止。"
     methods := [.literal]
     conclusion := "两事由择一即需推选。核实由常委会从副主任中推选一人后，再按两个终点判断代理是否仍持续。"
     scopeNote := "依次输出推选事由、具备事由并按规定推选、该次代理仍在持续。"
     supporting := [⟨deputyChoice.reading.source, .relatedProvision, "推选人数和资格。"⟩]
     externalFacts := ["本级常委会与同一代理事项、起初因健康不能工作或缺位、常委会是否从副主任中推选一人、其后原主任恢复健康或本级人大选出新主任。"] },
   fun scope ill vacant count deputies recovered successor =>
     let cause := ill.or vacant
     let installed := cause.and (deputyChoice.expected count deputies)
     (scopedFact scope cause, scopedFact scope installed,
      scopedFact scope (installed.and (recovered.or successor).not))⟩

theorem standing_proxy_selection (i v d r n : FactStatus) (k : Option Nat) :
    let a := actingChair.expected .established i v k d r n
    a.1 = (if i = .established ∨ v = .established then .established
           else if i = .negated ∧ v = .negated then .negated else .undetermined) ∧
    (a.2.1 = .established ↔ (i = .established ∨ v = .established) ∧ deputyChoice.expected k d = .established) ∧
    (a.2.1 = .negated ↔ (i = .negated ∧ v = .negated) ∨ deputyChoice.expected k d = .negated) := by
  simp only [actingChair, scopedFact, ↓reduceIte]
  generalize deputyChoice.expected k d = c
  cases i <;> cases v <;> cases c <;> decide

theorem standing_proxy_endpoints (i v d r n : FactStatus) (k : Option Nat) :
    let a := actingChair.expected .established i v k d r n
    (a.2.2 = .established ↔ a.2.1 = .established ∧ r = .negated ∧ n = .negated) ∧
    (a.2.2 = .negated ↔ a.2.1 = .negated ∨ r = .established ∨ n = .established) := by
  simp only [actingChair, scopedFact, ↓reduceIte]
  generalize (i.or v).and (deputyChoice.expected k d) = installed
  cases installed <;> cases r <;> cases n <;> decide

/-- 对同一人选核提名与任命，后项表示这两步均符合本款。 -/
@[legal_model] def credentialsAppointment :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 56 "2"
       "代表资格审查委员会的主任委员、副主任委员和委员的人选，由常务委员会主任会议在常务委员会组成人员中提名，常务委员会任免。"
     methods := [.literal]
     conclusion := "提名须出自主任会议且人选是常委会组成人员，完成任命另须常委会作出任命。"
     scopeNote := "限本款所列职位的任命路径，不判断免职。"
     externalFacts := ["同一人选和法定职位、组成人员身份、主任会议提名、常委会在该提名后任命。"] },
   fun scope member nominated appointed =>
     if nominated = .negated ∧ appointed = .established then (.undetermined, .undetermined) else
     let valid := member.and nominated
     (scopedFact scope valid, scopedFact scope (valid.and appointed))⟩

theorem standing_credentials_stages (m n a : FactStatus)
    (consistent : ¬ (n = .negated ∧ a = .established)) :
    let p := credentialsAppointment.expected .established m n a
    (p.1 = .established ↔ m = .established ∧ n = .established) ∧
    (p.1 = .negated ↔ m = .negated ∨ n = .negated) ∧
    (p.2 = .established ↔ m = .established ∧ n = .established ∧ a = .established) ∧
    (p.2 = .negated ↔ m = .negated ∨ n = .negated ∨ a = .negated) := by
  simp only [credentialsAppointment, ite_eq_right consistent]
  simp [scopedFact, FactStatus.and_eq_established_iff, eitherFalse,
    and_assoc, or_assoc]

/-- 肯定后一步发生在前一步之后，却否认前一步，须回查记录。 -/
theorem standing_conflicting_sequence (s r m : FactStatus) :
    priorReview.expected s r .negated .established = .undetermined ∧
    credentialsAppointment.expected s m .negated .established =
      (.undetermined,.undetermined) := by
  constructor <;> rfl

theorem standing_unverified_scope (s x y z u v : FactStatus) (k : Option Nat) (h : s ≠ .established)
    (counts : Option (Nat × Nat)) (f : InquiryFiling) :
    continuity.expected s x y = (.undetermined,.undetermined) ∧
    memberMotion.expected s x counts y = .undetermined ∧
    priorReview.expected s x y z = .undetermined ∧
    memberInquiry.expected s x counts f = .undetermined ∧
    deferredVote.expected s x y = (.undetermined,.undetermined) ∧
    actingChair.expected s x y k z u v = (.undetermined,.undetermined,.undetermined) ∧
    credentialsAppointment.expected s x y z = (.undetermined,.undetermined) := by
  by_cases conflict : y = .negated ∧ z = .established <;>
    cases hc : inconsistentCounts counts <;> simp only [hc, conflict, continuity, memberMotion, priorReview, memberInquiry, deferredVote, actingChair,
    credentialsAppointment, scopedFact, h] <;> simp

example :
    memberMotion.expected .established .established (some (21,3)) .established = .established ∧
    memberInquiry.expected .established .established (some (21,3))
      ⟨.negated,.established,.established,.established,.established⟩ = .negated ∧
    credentialsAppointment.expected .established .established .established .undetermined =
      (.established,.undetermined) := by decide

example :
    [continuity.reading, jointMinimum.reading, memberMotion.reading, priorReview.reading,
     memberInquiry.reading, deferredVote.reading, deputyChoice.reading, actingChair.reading,
     credentialsAppointment.reading].map (fun r =>
       (r.source :: r.supporting.map (·.source)).map (fun s =>
         (s.provision.article, s.provision.paragraph))) =
    [[(48,"1")], [(52,"3")], [(52,"3"), (52,"3")], [(52,"3")],
     [(53,"1"), (52,"3")], [(54,"2.3")], [(55,"1")], [(55,"1"), (55,"1")], [(56,"2")]] := by rfl

end CnLaw.Semantics.LocalOrganization.StandingBusiness
