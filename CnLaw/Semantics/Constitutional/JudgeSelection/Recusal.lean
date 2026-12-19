import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国法官法》遴选、免职提请、任职回避与考核惩戒
2019-04-23 修订，2019-10-01 施行。先比较第16、48条的代表比例，再核第17条
遴选路径、第20条提请事由、第23、24条任职限制、第42、49条结果用途与程序权利。
每次只查一个具体问题。主体、材料一致性由外部核定。否定限于所测条件。
-/
namespace CnLaw.Semantics.Constitutional.JudgeSelection.Recusal
open CnLaw CnLaw.Organization

/-- 仅在主体、场景和材料一致性均已确认时输出该条件的判断。 -/
@[legal_model] def within (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 已核实的代表数和总人数。分母为零或人数倒置时不评价比例。 -/
@[legal_model] def share (factor judges total : Nat) : FactStatus :=
  if total = 0 ∨ total < judges then .undetermined
  else if total ≤ factor * judges then .established else .negated

@[legal_model] def selection : LegalModel (FactStatus → Nat → Nat → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 16 "2"
        "其中法官代表不少于三分之一。"
     methods := [.literal]
     conclusion := "不少于含等号，法官代表人数乘以3须达到总人数。"
     scopeNote := "仅核省级法官遴选委员会代表比例，其他成员类别另核。"
     externalFacts := ["委员会类别、计数及材料已核实。"] },
   fun verified j t => within verified (share 3 j t)⟩

@[legal_model] def discipline : LegalModel (FactStatus → Nat → Nat → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 48 "2"
        "其中法官代表不少于半数。"
     methods := [.literal]
     conclusion := "不少于含等号，法官代表人数乘以2须达到总人数。"
     scopeNote := "仅核法官惩戒委员会代表比例，其他成员类别另核。"
     externalFacts := ["委员会类别、计数及材料已核实。"] },
   fun verified j t => within verified (share 2 j t)⟩

theorem invalid_roster (s : FactStatus) (j t : Nat)
    (h : s ≠ .established ∨ t = 0 ∨ t < j) :
    selection.expected s j t = .undetermined ∧ discipline.expected s j t = .undetermined := by
  by_cases hs : s = .established
  · have bad := h.resolve_left (fun hn => hn hs)
    simp [selection, discipline, within, hs, share, bad]
  · simp [selection, discipline, within, hs]

theorem judge_selection_quota_iff (j t : Nat) (ht : 0 < t) (hj : j ≤ t) :
    (selection.expected .established j t = .established ↔ t ≤ 3 * j) ∧
    (selection.expected .established j t = .negated ↔ 3 * j < t) := by
  simp [selection, within, share, Nat.ne_of_gt ht, Nat.not_lt.mpr hj]

theorem judge_discipline_quota_iff (j t : Nat) (ht : 0 < t) (hj : j ≤ t) :
    (discipline.expected .established j t = .established ↔ t ≤ 2 * j) ∧
    (discipline.expected .established j t = .negated ↔ 2 * j < t) := by
  simp [discipline, within, share, Nat.ne_of_gt ht, Nat.not_lt.mpr hj]

/-- 对任意正整数倍的满额名单，同时检查少一人、恰达限额、多一人。 -/
theorem quota_edges (k : Nat) (h : 0 < k) :
    selection.expected .established (k-1) (3*k) = .negated ∧
    selection.expected .established k (3*k) = .established ∧
    selection.expected .established (k+1) (3*k) = .established ∧
    discipline.expected .established (k-1) (2*k) = .negated ∧
    discipline.expected .established k (2*k) = .established ∧
    discipline.expected .established (k+1) (2*k) = .established := by
  simp [selection, discipline, within, share] <;> grind

theorem quota_difference (j t : Nat) (ht : 0 < t) (hj : j ≤ t) :
    (selection.expected .established j t = .established ∧
      discipline.expected .established j t = .negated) ↔ 2*j < t ∧ t ≤ 3*j := by
  simp [selection, discipline, within, share, Nat.ne_of_gt ht, Nat.not_lt.mpr hj,
    and_comm]

-- 若仅将 3/5 的遴选结果改为否，差集不变，但违反 judge_selection_quota_iff 的充分性。
example : selection.expected .established 3 5 = .established ∧
    discipline.expected .established 3 5 = .established := by decide

example : selection.expected .established 2 5 = .established ∧
    discipline.expected .established 2 5 = .negated := by decide

@[legal_model] def firstPosting : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 17 "1"
        "初任法官一般到基层人民法院任职。"
     methods := [.literal]
     conclusion := "只问初任安排是否符合一般去向，偏离时不推断违法。"
     scopeNote := "首项核初任身份，次项核是否到基层。" },
   within⟩

@[legal_model] def higherSelection : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 17 "1"
        "上级人民法院法官一般逐级遴选；最高人民法院和高级人民法院法官可以从下两级人民法院遴选。参加上级人民法院遴选的法官应当在下级人民法院担任法官一定年限，并具有遴选职位相关工作经历。"
     methods := [.literal]
     conclusion := "逐级或最高、高级法院从下两级遴选，均须另核任职年限和职位经历。"
     scopeNote := "仅核明示路径及参加条件。路径未命中时保留其他依据待核，不推定禁止。"
     externalFacts := ["参加上级遴选的法官及材料一致性、逐级、目标为最高或高级、来源在下两级内、下级任职年限达标、职位相关经历。"] },
   fun verified step top two tenure experience =>
     if step = .established ∧ two = .negated then .undetermined
     else within verified ((tenure.and experience).and
       (within (step.or (top.and two)) .established))⟩

/-- 初任人选的专业能力审核与一般任职去向分别输出。 -/
@[legal_model] def firstReview : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 16 "1"
        "省、自治区、直辖市设立法官遴选委员会，负责初任法官人选专业能力的审核。"
     methods := [.literal, .systematic]
     supporting := [⟨firstPosting.reading.source, .relatedProvision, "初任去向。"⟩]
     conclusion := "基层去向不能替代省级法官遴选委员会的专业能力审核。"
     scopeNote := "只核省级委员会职责范围内的初任人选，另核最高人民法院的遴选。"
     externalFacts := ["初任身份与管辖、是否经该委员会审核、是否到基层。"] },
   fun scope reviewed basic => (within scope reviewed, firstPosting.expected scope basic)⟩

theorem general_placement (reviewed basic : FactStatus) :
    firstReview.expected .established reviewed .established = (reviewed, .established) ∧
    firstReview.expected .established .established basic = (.established, basic) ∧
    firstReview.expected .undetermined reviewed basic = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl, rfl⟩

theorem two_levels (years work : FactStatus) :
    higherSelection.expected .established .negated .established .established years work =
      years.and work ∧
    higherSelection.expected .established .negated .negated .established
      .established .established = .undetermined := by
  cases years <;> cases work <;> exact ⟨rfl, rfl⟩

theorem ordinary_route (top two y w : FactStatus) :
    higherSelection.expected .established .established top two y w = .established ↔
      two ≠ .negated ∧ y = .established ∧ w = .established := by
  cases top <;> cases two <;> cases y <;> cases w <;> decide

/-- 同一法官的八项事实。第三项区分职务变动与本人申请，第七项区分主动与法定退出。 -/
@[legal_model] structure Departure where
  verified : FactStatus
  lostNationality : FactStatus
  transferredOut : FactStatus
  changeWithoutRetention : FactStatus
  applied : FactStatus
  approved : FactStatus
  assessedIncapable : FactStatus
  prolongedHealthInability : FactStatus
  retired : FactStatus
  resigned : FactStatus
  dismissalDue : FactStatus
  misconductUnfit : FactStatus

@[legal_model] def proposal : LegalModel (Departure → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1"
        "法官有下列情形之一的，应当依法提请免除其法官职务："
     methods := [.literal, .systematic]
     supporting := [⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.1"
        "（一）丧失中华人民共和国国籍的；", .relatedProvision, "国籍"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.2"
        "（二）调出所任职人民法院的；", .relatedProvision, "调出"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.3"
        "（三）职务变动不需要保留法官职务的，或者本人申请免除法官职务经批准的；", .relatedProvision, "职务变动或申请获批"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.4"
        "（四）经考核不能胜任法官职务的；", .relatedProvision, "考核"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.5"
        "（五）因健康原因长期不能履行职务的；", .relatedProvision, "健康"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.6"
        "（六）退休的；", .relatedProvision, "退休"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.7"
        "（七）辞职或者依法应当予以辞退的；", .relatedProvision, "辞职或应予辞退"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 20 "1.8"
        "（八）因违纪违法不宜继续任职的。", .relatedProvision, "违纪违法"⟩]
     conclusion := "任一事由足以提请。本人申请须获批准，批准与未申请相抵触时须复核材料。"
     scopeNote := "只判断依法提请义务，不推定任免结果。" },
   fun d =>
     if d.applied = .negated ∧ d.approved = .established then .undetermined
     else within d.verified <|
       d.lostNationality.or (d.transferredOut.or (d.changeWithoutRetention.or
       ((d.applied.and d.approved).or (d.assessedIncapable.or (d.prolongedHealthInability.or
       (d.retired.or (d.resigned.or (d.dismissalDue.or d.misconductUnfit))))))))⟩

theorem no_ground_iff (d : Departure) :
    proposal.expected d = .negated ↔
    d.verified = .established ∧ ¬ (d.applied = .negated ∧ d.approved = .established) ∧
    d.lostNationality = .negated ∧ d.transferredOut = .negated ∧
    d.changeWithoutRetention = .negated ∧ (d.applied = .negated ∨ d.approved = .negated) ∧
    d.assessedIncapable = .negated ∧ d.prolongedHealthInability = .negated ∧
    d.retired = .negated ∧ d.resigned = .negated ∧ d.dismissalDue = .negated ∧
    d.misconductUnfit = .negated := by
  have hn (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp only [proposal, within]
  split
  · simp_all
  · split <;> simp_all [FactStatus.or_eq_negated_iff]

theorem proposal_iff (d : Departure) (hv : d.verified = .established)
    (hc : ¬ (d.applied = .negated ∧ d.approved = .established)) :
    proposal.expected d = .established ↔
      d.lostNationality = .established ∨ d.transferredOut = .established ∨
      d.changeWithoutRetention = .established ∨
      (d.applied = .established ∧ d.approved = .established) ∨
      d.assessedIncapable = .established ∨ d.prolongedHealthInability = .established ∨
      d.retired = .established ∨ d.resigned = .established ∨
      d.dismissalDue = .established ∨ d.misconductUnfit = .established := by
  have ho (a b : FactStatus) : a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  simp only [proposal, ite_eq_right hc, within, hv, ↓reduceIte, ho, FactStatus.and_eq_established_iff]

theorem approval_matters (approval : FactStatus) :
    proposal.expected ⟨.established, .negated, .negated, .negated, .established, approval,
      .negated, .negated, .negated, .negated, .negated, .negated⟩ = approval := by
  cases approval <;> rfl

example (d : Departure) :
    proposal.expected { d with applied := .negated, approved := .established } =
      .undetermined := rfl

@[legal_model, legal_non_action] inductive Post where
  | president -- 院长
  | vice -- 副院长
  | member -- 审判委员会委员
  | chief -- 庭长
  | deputy -- 副庭长
  | judge -- 审判员
  deriving DecidableEq

@[legal_model] def courtManagers : LegalModel (List Post) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.1"
        "院长、副院长、审判委员会委员、庭长、副庭长"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "同一人民法院，两人同时任职。" },
   [.president, .vice, .member, .chief, .deputy]⟩

@[legal_model] def courtManagersMapping : LegalModel.EnumerationMapping courtManagers where
  entries := [("院长", [.president]),
              ("副院长", [.vice]),
              ("审判委员会委员", [.member]),
              ("庭长", [.chief]),
              ("副庭长", [.deputy])]

@[legal_model] def courtBench : LegalModel (List Post) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.2"
        "院长、副院长和审判员"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "同一人民法院，两人同时任职。" },
   [.president, .vice, .judge]⟩

@[legal_model] def courtBenchMapping : LegalModel.EnumerationMapping courtBench where
  entries := [("院长", [.president]),
              ("副院长", [.vice]),
              ("审判员", [.judge])]

@[legal_model] def divisionBench : LegalModel (List Post) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.3"
        "庭长、副庭长、审判员"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "同一审判庭，两人同时任职。" },
   [.chief, .deputy, .judge]⟩

@[legal_model] def divisionBenchMapping : LegalModel.EnumerationMapping divisionBench where
  entries := [("庭长", [.chief]),
              ("副庭长", [.deputy]),
              ("审判员", [.judge])]

@[legal_model] def adjacentHeads : LegalModel (List Post) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.4"
        "院长、副院长"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "上下相邻两级人民法院，两人同时任职。" },
   [.president, .vice]⟩

@[legal_model] def adjacentHeadsMapping : LegalModel.EnumerationMapping adjacentHeads where
  entries := [("院长", [.president]),
              ("副院长", [.vice])]

@[legal_model, legal_non_action] inductive Kin where
  | spouses -- 夫妻
  | direct -- 直系血亲
  | collateral -- 三代以内旁系血亲
  | affinity -- 近姻亲
  deriving DecidableEq

@[legal_model] def ties : LegalModel (List Kin) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1"
        "夫妻关系、直系血亲关系、三代以内旁系血亲以及近姻亲关系"
     methods := [.literal]
     conclusion := "四类关系分别足以满足亲属条件，三代限制只修饰旁系血亲。"
     scopeNote := "限法官之间的职务组合。" },
   [.spouses, .direct, .collateral, .affinity]⟩

@[legal_model] def tiesMapping : LegalModel.EnumerationMapping ties where
  entries := [("夫妻关系", [.spouses]), ("直系血亲关系", [.direct]),
              ("三代以内旁系血亲", [.collateral]), ("近姻亲关系", [.affinity])]

@[legal_model] def collateral : LegalModel (FactStatus → Nat → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1"
        "三代以内旁系血亲"
     methods := [.literal]
     conclusion := "以内包括第三代。已核为旁系时以共同祖先计代，低于二代的输入需复核。"
     scopeNote := "首项是旁系血亲关系，代数未查清时该项填未决。" },
   fun related n =>
     if related = .negated then .negated
     else if n < 2 then .undetermined
     else within related (if n ≤ 3 then .established else .negated)⟩

theorem kin_edges (n : Nat) :
    collateral.expected .established 2 = .established ∧
    collateral.expected .established 3 = .established ∧
    collateral.expected .established 4 = .negated ∧
    collateral.expected .undetermined n = .undetermined ∧
    (n < 2 → collateral.expected .established n = .undetermined) ∧
    (collateral.expected .established n = .established ↔ 2 ≤ n ∧ n ≤ 3) := by
  simp [collateral, within] <;> grind

/-- 每次核一对职务。兼任时逐对核对。verified 包括两名法官的身份、职务和材料一致性。 -/
@[legal_model] structure Pair where
  verified : FactStatus
  simultaneous : FactStatus
  spouses : FactStatus
  directBlood : FactStatus
  collateralBlood : FactStatus
  generations : Nat
  closeAffinity : FactStatus
  left : Post
  right : Post
  sameCourt : FactStatus
  sameDivision : FactStatus
  adjacent : FactStatus

@[legal_model] def kinFact (p : Pair) : Kin → FactStatus
  | .spouses => p.spouses
  | .direct => p.directBlood
  | .collateral => collateral.expected p.collateralBlood p.generations
  | .affinity => p.closeAffinity

@[legal_model] def both (roles : List Post) (p : Pair) : FactStatus :=
  .ofBool (decide (p.left ∈ roles ∧ p.right ∈ roles))

/-- 第二项的“和”若连接两组，要求院领导与审判员配对。若作并列清单，也覆盖
两名审判员。两名院领导本就受第一项约束。peers 未决时不预选读法。 -/
@[legal_model] def postsConflict (peers : FactStatus) (p : Pair) : FactStatus :=
  let second := (both courtBench.expected p).and
    (if p.left = .judge ∧ p.right = .judge then peers else .established)
  (p.sameCourt.and ((both courtManagers.expected p).or second)).or
    ((p.sameDivision.and (both divisionBench.expected p)).or
     (p.adjacent.and (both adjacentHeads.expected p)))

@[legal_model] def incompatible : LegalModel (FactStatus → Pair → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1"
        "法官之间有夫妻关系、直系血亲关系、三代以内旁系血亲以及近姻亲关系的，不得同时担任下列职务："
     methods := [.literal, .systematic]
     supporting := [⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.1"
        "（一）同一人民法院的院长、副院长、审判委员会委员、庭长、副庭长；", .relatedProvision, "同院管理职务"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.2"
        "（二）同一人民法院的院长、副院长和审判员；", .relatedProvision, "同院院领导和审判员"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.3"
        "（三）同一审判庭的庭长、副庭长、审判员；", .relatedProvision, "同庭"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 23 "1.4"
        "（四）上下相邻两级人民法院的院长、副院长。", .relatedProvision, "相邻两级"⟩]
     conclusion := "同时任职、列明亲属关系和一组禁止搭配须并存。第二项按并列或分组读法分别核验。"
     scopeNote := "仅判断本对职务。近姻亲由外部核实。同庭与异院、相邻与同院或同庭不能并存。" },
   fun peers p =>
     if (p.collateralBlood = .established ∧ p.generations < 2) ∨
         (p.sameDivision = .established ∧ p.sameCourt = .negated) ∨
         (p.adjacent = .established ∧ (p.sameCourt = .established ∨ p.sameDivision = .established))
     then .undetermined
     else within p.verified <| p.simultaneous.and <|
       (ties.expected.foldr (fun k acc => (kinFact p k).or acc) .negated).and
       (postsConflict peers p)⟩

/-- 同院不同庭的夫妻均仅任审判员。未确定如何理解第二项时结果也未决。 -/
theorem peer_readings :
    Interpretation.DisagreeOn
      (fun p : Pair => p.spouses = .established ∧ p.sameCourt = .established ∧
        p.sameDivision = .negated ∧ incompatible.expected .undetermined p = .undetermined)
      (fun p => incompatible.expected .established p = .established)
      (fun p => incompatible.expected .negated p = .established) := by
  exact ⟨⟨.established, .established, .established, .negated, .negated, 0, .negated,
    .judge, .judge, .established, .negated, .negated⟩,
    ⟨rfl, rfl, rfl, rfl⟩, Or.inl ⟨rfl, by decide⟩⟩

theorem same_division (peers : FactStatus) :
    incompatible.expected peers ⟨.established, .established, .established, .negated,
      .negated, 0, .negated, .judge, .judge, .established, .established, .negated⟩ =
      .established := by
  cases peers <;> rfl

theorem adjacent_only (peers : FactStatus) (x y : Post) :
    incompatible.expected peers ⟨.established, .established, .negated, .established,
      .negated, 0, .negated, x, y, .negated, .negated, .established⟩ = .established ↔
      (x = .president ∨ x = .vice) ∧ (y = .president ∨ y = .vice) := by
  cases peers <;> cases x <;> cases y <;> decide

/-- 旁系二代、同院院长与审判员不依赖第二项的同职读法。 -/
example (peers : FactStatus) :
    incompatible.expected peers ⟨.established, .established, .negated, .negated,
      .established, 2, .negated, .president, .judge, .established, .negated, .negated⟩ =
      .established := by cases peers <;> rfl

example (peers : FactStatus) (p : Pair) :
    incompatible.expected peers { p with sameCourt := .negated, sameDivision := .established } =
      .undetermined := by simp [incompatible]

@[legal_model, legal_non_action] inductive Relative where
  | spouse -- 配偶
  | parent -- 父母
  | child -- 子女
  deriving DecidableEq

@[legal_model] def relatives : LegalModel (List Relative) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 24 "1"
        "配偶、父母、子女"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "仅限本条所列亲属。" },
   [.spouse, .parent, .child]⟩

@[legal_model] def relativesMapping : LegalModel.EnumerationMapping relatives where
  entries := [("配偶", [.spouse]),
              ("父母", [.parent]),
              ("子女", [.child])]

/-- 逐人、逐所、逐次服务核对，避免将不同亲属的事实拼接。 -/
@[legal_model] structure Practice where
  verified : FactStatus
  relationship : Relative → FactStatus
  firmLocal : FactStatus
  partner : FactStatus
  founder : FactStatus
  serviceLocal : FactStatus
  asLawyer : FactStatus
  litigationAgent : FactStatus
  defender : FactStatus
  otherPaidForParty : FactStatus

@[legal_model] def recusal : LegalModel (FactStatus → Practice → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 24 "1"
        "法官的配偶、父母、子女有下列情形之一的，法官应当实行任职回避："
     methods := [.literal, .systematic]
     supporting := [⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 24 "1.1"
        "（一）担任该法官所任职人民法院辖区内律师事务所的合伙人或者设立人的；", .relatedProvision, "辖区内律所身份"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 24 "1.2"
        "（二）在该法官所任职人民法院辖区内以律师身份担任诉讼代理人、辩护人，或者为诉讼案件当事人提供其他有偿法律服务的。", .relatedProvision, "辖区内服务"⟩]
     conclusion := "律所所在地与提供服务地点分核。代理或辩护须以律师身份，其他有偿服务须面向诉讼案件当事人。"
     scopeNote := "按辖区限制及于两类服务核对。首参数表示其他有偿服务是否还须律师身份，未决时并列比较。"
     externalFacts := ["核实法官与所列亲属身份、辖区及同一事实记录。"] },
   fun requireLawyer p =>
     within p.verified <| within (relatives.expected.foldr (fun r acc => (p.relationship r).or acc) .negated) <|
       (p.firmLocal.and (p.partner.or p.founder)).or
       (p.serviceLocal.and ((p.asLawyer.and (p.litigationAgent.or p.defender)).or
         (p.otherPaidForParty.and (requireLawyer.not.or p.asLawyer))))⟩

theorem outside_family (p : Practice) (reading : FactStatus) :
    recusal.expected reading { p with relationship := fun _ => .negated } = .undetermined := by
  simp only [recusal, within]
  split <;> rfl

theorem local_firm (r : Relative) (reading localFirm partner founder : FactStatus) :
    recusal.expected reading ⟨.established, (fun x => .ofBool (decide (x = r))), localFirm, partner, founder, .negated,
      .undetermined, .undetermined, .undetermined, .undetermined⟩ = .established ↔
      localFirm = .established ∧ (partner = .established ∨ founder = .established) := by
  have h : relatives.expected.foldr
      (fun x acc => (FactStatus.ofBool (decide (x = r))).or acc) .negated = .established := by
    cases r <;> rfl
  simp only [recusal, h, within, ↓reduceIte]
  cases reading <;> cases localFirm <;> cases partner <;> cases founder <;> decide

theorem paid_service_readings (r : Relative) (required : FactStatus) :
    recusal.expected required ⟨.established, (fun x => .ofBool (decide (x = r))), .negated, .negated, .negated,
      .established, .negated, .negated, .negated, .established⟩ = required.not := by
  cases r <;> cases required <;> rfl

theorem counsel (r : Relative) (required agent defense : FactStatus) :
    recusal.expected required ⟨.established, (fun x => .ofBool (decide (x = r))), .negated, .negated, .negated,
      .established, .established, agent, defense, .negated⟩ = agent.or defense := by
  cases r <;> cases agent <;> cases defense <;> rfl

@[legal_model, legal_non_action] inductive Grade where
  | excellent -- 优秀
  | competent -- 称职
  | basic -- 基本称职
  | unsatisfactory -- 不称职
  deriving DecidableEq

@[legal_model] def grades : LegalModel (List Grade) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 42 "1"
        "优秀、称职、基本称职和不称职"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "年度考核等次。" },
   [.excellent, .competent, .basic, .unsatisfactory]⟩

@[legal_model] def gradesMapping : LegalModel.EnumerationMapping grades where
  entries := [("优秀", [.excellent]),
              ("称职", [.competent]),
              ("基本称职", [.basic]),
              ("不称职", [.unsatisfactory])]

@[legal_model, legal_non_action] inductive Use where
  | rank -- 等级
  | salary -- 工资
  | rewardsAndSanctions -- 奖惩
  | removal -- 免职
  | demotion -- 降职
  | dismissal -- 辞退
  deriving DecidableEq

@[legal_model] def uses : LegalModel (List Use) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 42 "2"
        "等级、工资以及法官奖惩、免职、降职、辞退"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "考核结果的用途，等级和工资对应调整事项。" },
   [.rank, .salary, .rewardsAndSanctions, .removal, .demotion, .dismissal]⟩

@[legal_model] def usesMapping : LegalModel.EnumerationMapping uses where
  entries := [("等级", [.rank]),
              ("工资", [.salary]),
              ("奖惩", [.rewardsAndSanctions]),
              ("免职", [.removal]),
              ("降职", [.demotion]),
              ("辞退", [.dismissal])]

@[legal_model] def annualBasis : LegalModel (FactStatus → Grade → Grade → Use → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 42 "2"
        "考核结果作为调整法官等级、工资以及法官奖惩、免职、降职、辞退的依据。"
     methods := [.literal, .systematic]
     supporting := [⟨grades.reading.source, .relatedProvision, "年度等次。"⟩]
     conclusion := "各年度等次均可作为所列事项的依据，具体处理须另核。"
     scopeNote := "首项核法官身份与考核记录。所引等次与记录不符时须核实，不判处理效力。" },
   fun verified recorded cited purpose =>
     if recorded = cited ∧ recorded ∈ grades.expected then
       within verified (.ofBool (decide (purpose ∈ uses.expected)))
     else .undetermined⟩

theorem all_uses (g cited : Grade) (u : Use) :
    annualBasis.expected .established g cited u =
      (if g = cited then .established else .undetermined) ∧
    annualBasis.expected .undetermined g cited u = .undetermined := by
  cases g <;> cases cited <;> cases u <;> decide

/-- 即使已有免职考核依据，也须另查第20条第四项。在无其他事由时展示缺证的影响。 -/
theorem assessment_and_proposal (finding : FactStatus) :
    annualBasis.expected .established .unsatisfactory .unsatisfactory .removal = .established ∧
    proposal.expected ⟨.established, .negated, .negated, .negated, .negated, .negated,
      finding, .negated, .negated, .negated, .negated, .negated⟩ = finding := by
  cases finding <;> exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Entitlement where
  | recusalRequest -- 申请有关人员回避
  | statement -- 陈述
  | evidence -- 举证
  | defense -- 辩解
  deriving DecidableEq

@[legal_model] def rights : LegalModel (List Entitlement) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 49 "1"
        "有权申请有关人员回避，有权进行陈述、举证、辩解。"
     methods := [.literal]
     conclusion := "逐项区分所列类别，依原文顺序列出。"
     scopeNote := "当事法官的程序权利，申请回避不等于准予回避。" },
   [.recusalRequest, .statement, .evidence, .defense]⟩

@[legal_model] def rightsMapping : LegalModel.EnumerationMapping rights where
  entries := [("申请有关人员回避", [.recusalRequest]),
              ("陈述", [.statement]),
              ("举证", [.evidence]),
              ("辩解", [.defense])]

@[legal_model] def hearing : LegalModel (FactStatus → FactStatus → Entitlement → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-10-01"⟩ 49 "1"
        "法官惩戒委员会审议惩戒事项时，当事法官有权申请有关人员回避，有权进行陈述、举证、辩解。"
     methods := [.literal]
     conclusion := "在法官惩戒委员会审议惩戒事项时，当事法官分别享有各项权利。"
     scopeNote := "主体不符或未核实审议阶段时，不据此排除其他程序权利。" },
   fun party deliberating right =>
     within (party.and deliberating) (.ofBool (decide (right ∈ rights.expected)))⟩

theorem participation (party stage : FactStatus) (right : Entitlement) :
    hearing.expected party stage right =
      if party = .established ∧ stage = .established then .established else .undetermined := by
  cases party <;> cases stage <;> cases right <;> decide

-- 条号误移不会改变计算结果，另核各主引文的条、款项位置。
example : selection.provision.article = 16 ∧ selection.provision.paragraph = "2" := by decide
example : discipline.provision.article = 48 ∧ discipline.provision.paragraph = "2" := by decide
example : firstPosting.provision.article = 17 ∧ firstPosting.provision.paragraph = "1" := by decide
example : higherSelection.provision.article = 17 ∧ higherSelection.provision.paragraph = "1" := by decide
example : firstReview.provision.article = 16 ∧ firstReview.provision.paragraph = "1" := by decide
example : proposal.provision.article = 20 ∧ proposal.provision.paragraph = "1" := by decide
example : courtManagers.provision.article = 23 ∧ courtManagers.provision.paragraph = "1.1" := by decide
example : courtBench.provision.article = 23 ∧ courtBench.provision.paragraph = "1.2" := by decide
example : divisionBench.provision.article = 23 ∧ divisionBench.provision.paragraph = "1.3" := by decide
example : adjacentHeads.provision.article = 23 ∧ adjacentHeads.provision.paragraph = "1.4" := by decide
example : ties.provision.article = 23 ∧ ties.provision.paragraph = "1" := by decide
example : collateral.provision.article = 23 ∧ collateral.provision.paragraph = "1" := by decide
example : incompatible.provision.article = 23 ∧ incompatible.provision.paragraph = "1" := by decide
example : relatives.provision.article = 24 ∧ relatives.provision.paragraph = "1" := by decide
example : recusal.provision.article = 24 ∧ recusal.provision.paragraph = "1" := by decide
example : grades.provision.article = 42 ∧ grades.provision.paragraph = "1" := by decide
example : uses.provision.article = 42 ∧ uses.provision.paragraph = "2" := by decide
example : annualBasis.provision.article = 42 ∧ annualBasis.provision.paragraph = "2" := by decide
example : rights.provision.article = 49 ∧ rights.provision.paragraph = "1" := by decide
example : hearing.provision.article = 49 ∧ hearing.provision.paragraph = "1" := by decide

-- 提请和回避的各项不能误指相邻条文。
example : proposal.supporting.map (fun s => (s.provision.article, s.provision.paragraph)) =
    [(20, "1.1"), (20, "1.2"), (20, "1.3"), (20, "1.4"),
     (20, "1.5"), (20, "1.6"), (20, "1.7"), (20, "1.8")] := by decide
example : incompatible.supporting.map (fun s => (s.provision.article, s.provision.paragraph)) =
    [(23, "1.1"), (23, "1.2"), (23, "1.3"), (23, "1.4")] := by decide
example : recusal.supporting.map (fun s => (s.provision.article, s.provision.paragraph)) =
    [(24, "1.1"), (24, "1.2")] := by decide

-- 代数自相矛盾或同时被记为同院与上下相邻两院时，不能径作判断。
example : incompatible.expected .negated ⟨.established, .established, .negated, .negated,
    .established, 1, .negated, .judge, .judge, .established, .negated, .negated⟩ =
      .undetermined := by decide
example : incompatible.expected .negated ⟨.established, .established, .established, .negated,
    .negated, 0, .negated, .president, .vice, .established, .negated, .established⟩ =
      .undetermined := by decide

end CnLaw.Semantics.Constitutional.JudgeSelection.Recusal
