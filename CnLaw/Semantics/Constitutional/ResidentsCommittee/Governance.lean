import CnLaw.Semantics.Constitutional.GrassrootsAutonomy.Organizations
import CnLaw.Semantics.Constitutional.LocalOrganization.DispatchedOrgans
import CnLaw.Kernel.VotingThreshold

/-!
# 《中华人民共和国城市居民委员会组织法》设立、选举与议事
2025年10月28日修订，2026年1月1日起施行。
https://www.zyshgzb.gov.cn/n1/2025/1111/c461251-40601368.html

第3、14、19、20、24、26、27、29、42条。先查组织和选举，再核罢免、
两类会议、补选和自愿筹资。人数均为同一场次按相应名册去重的核定数。
只判断各项明示条件，不由人数推出具体决定的全部效力。
-/

namespace CnLaw.Semantics.ResidentsCommittee.Governance

open CnLaw CnLaw.Organization CnLaw.VotingThreshold
open CnLaw.Semantics.GrassrootsAutonomy CnLaw.Semantics.LocalOrganization
open CnLaw.Semantics.Constitution.LocalOrgans

/-! ## 设立户数和规模调整的报批 -/

@[legal_model] def scale : LegalModel (Option Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 3 "1"
       "一般在一千户至三千户的范围内设立，也可以根据实际需要，在适当范围内设立。"
     methods := [.literal]
     conclusion := "一般区间含两端，另一路同时查实际需要与范围适当性。"
     scopeNote := "仅查规模依据，居住状况和治理原则另核。未核户数仍可独立查例外。" },
   fun households need suitable =>
     let ordinary := match households with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (1000 ≤ n ∧ n ≤ 3000))
     ordinary.or (need.and suitable)⟩

theorem scale_routes (n : Nat) (need suitable : FactStatus) :
    scale.expected (some n) need suitable = .established ↔
      (1000 ≤ n ∧ n ≤ 3000) ∨ (need = .established ∧ suitable = .established) := by
  by_cases lo : 1000 ≤ n <;> by_cases hi : n ≤ 3000 <;>
    cases need <;> cases suitable <;> simp [scale, lo, hi, FactStatus.ofBool, FactStatus.or, FactStatus.and]

theorem scale_missing (a b : FactStatus) :
    scale.expected none a b = .undetermined ↔ a ≠ .established ∨ b ≠ .established := by
  cases a <;> cases b <;> decide

theorem scale_missing_established_iff (need suitable : FactStatus) :
    scale.expected none need suitable = .established ↔
      need = .established ∧ suitable = .established := by
  cases need <;> cases suitable <;> decide

@[legal_model] def offices : LegalModel (List OrgType) :=
  ⟨{ source := residentsFamily.source .revised2025 3 "2"
       "由街道办事处提出，报不设区的市、市辖区的人民政府批准。"
     methods := [.literal]
     conclusion := "提出和批准分别对应街道办事处、地方人民政府。"
     scopeNote := "机关类别表，具体区划和先后顺序另查。" },
   [streetOfficeType, localGovernmentType]⟩

@[legal_model] def officesMapping : LegalModel.EnumerationMapping offices :=
  { entries := [("由街道办事处提出", [streetOfficeType]),
                ("报不设区的市、市辖区的人民政府批准", [localGovernmentType])] }

@[legal_model, legal_organization_use] def officeRefs : OrganizationReferences officesMapping :=
  ⟨fun kind => some (.organizationType kind)⟩

/-- 规模调整。先核经办机关及属地，再查该街道提出后报批的事实。 -/
@[legal_model] def adjustment : LegalModel (OrgType → OrgType →
    CnLaw.Semantics.Constitution.LocalOrgans.Unit → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 3 "2"
       "居民委员会的设立、撤销、规模调整，由街道办事处提出，报不设区的市、市辖区的人民政府批准。"
     methods := [.literal]
     conclusion := "市须不设区，市辖区另列。提出后须报相应政府批准。"
     scopeNote := "仅核规模调整。机关不属所列类别或区划时不推断替代权限。"
     externalFacts := ["核定双方属地、是否不设区、街道提出、随后报请并获批准。"] },
   fun proposer approver area undivided proposed approvedAfter =>
     if proposer = streetOfficeType ∧ approver = localGovernmentType ∧
         (area = .municipalDistrict ∨ (area = .city ∧ undivided = .established)) then
       if proposed = .negated ∧ approvedAfter = .established then .undetermined
       else proposed.and approvedAfter
     else .undetermined⟩

theorem approval_route (p g area u a b) :
    adjustment.expected p g area u a b = .established ↔
      (p = streetOfficeType ∧ g = localGovernmentType ∧
        (area = .municipalDistrict ∨ (area = .city ∧ u = .established))) ∧
      a = .established ∧ b = .established := by
  simp only [adjustment]
  split
  · rename_i h
    simp only [h, true_and]
    split
    · simp_all
    · exact FactStatus.and_eq_established_iff _ _
  · simp_all

/-! ## 选举方式与罢免投票 -/

/-- 依次为有选举权的居民、户的代表、居民代表。 -/
@[legal_model, legal_non_action] inductive Electorate where
  | voters | households | delegates
  deriving DecidableEq, Repr

@[legal_model] def electorates : LegalModel (List Electorate) :=
  ⟨{ source := residentsFamily.source .revised2025 14 "1"
       "由本社区全体有选举权的居民或者由每户派代表选举产生；根据居民意见，也可以由居民代表选举产生。"
     methods := [.literal]
     conclusion := "按参加选举的主体区分三种方式。"
     scopeNote := "户代表与居民代表分别造册。" },
   [.voters, .households, .delegates]⟩

@[legal_model] def electorateMapping : LegalModel.EnumerationMapping electorates :=
  { entries := [("由本社区全体有选举权的居民", [.voters]), ("由每户派代表选举产生", [.households]),
                ("根据居民意见，也可以由居民代表选举产生", [.delegates])] }

@[legal_model] def methodBasis : LegalModel (Electorate → FactStatus → FactStatus) :=
  ⟨{ electorates.reading with
     conclusion := "只有居民代表方式另查是否根据居民意见。"
     scopeNote := "不设定征求意见的形式或票数。" },
   fun mode opinion => if mode = .delegates then opinion else .established⟩

theorem opinion_scope (mode opinion) :
    methodBasis.expected mode opinion = .established ↔
      mode ≠ .delegates ∨ opinion = .established := by
  cases mode <;> simp [methodBasis]

@[legal_model] def termYears : LegalModel (Nat) :=
  ⟨{ source := residentsFamily.source .revised2025 14 "2"
       "居民委员会每届任期五年，届满应当及时举行换届选举，居民委员会成员可以连选连任。"
     methods := [.literal]
     conclusion := "一届为五年，连任不延长本届。"
     scopeNote := "仅取届长，不给及时换届增设天数。" },
   5⟩

/-- 已知同一名册总数和其中参与数。非法计数保留未定。 -/
@[legal_auxiliary "通用计数校验和精确比例比较，不指定法定比例"] def checkRatio
    (r : RatioThreshold) (total count : Nat) : FactStatus :=
  if total = 0 ∨ count > total then .undetermined
  else .ofBool (r.meets count total)

@[legal_auxiliary "通用计数比较成功的充要条件"] private theorem ratio_ok (r n k) :
    checkRatio r n k = .established ↔ 0 < n ∧ k ≤ n ∧ r.meets k n = true := by
  unfold checkRatio
  split
  · simp only [reduceCtorEq, false_iff]
    intro h
    omega
  · cases h : r.meets k n <;> simp [FactStatus.ofBool] <;> omega

@[legal_model] def turnout : LegalModel (Electorate → Nat → Nat → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 19 "1"
       "选举居民委员会，采取全体有选举权的居民选举方式的，有选民的过半数参加投票，选举有效；采取每户派代表选举方式的，有户的代表的过半数参加投票，选举有效；采取居民代表选举方式的，有超过三分之二的居民代表参加投票，选举有效。"
     methods := [.literal]
     conclusion := "三种名册分别取全体作分母。过半数和超过三分之二均不含本数。"
     scopeNote := "仅查参与门槛，不分配席位。" },
   fun mode => checkRatio (if mode = .delegates then ⟨2, 3, .strictlyMore⟩ else strictHalf)⟩

theorem turnout_iff (mode n k) :
    turnout.expected mode n k = .established ↔
      0 < n ∧ k ≤ n ∧ (if mode = .delegates then 2*n < 3*k else n < 2*k) := by
  cases mode <;> simp [turnout, ratio_ok, strictHalf, RatioThreshold.meets]

theorem turnout_unusable (mode n k) :
    turnout.expected mode n k = .undetermined ↔ n = 0 ∨ n < k := by
  simp only [turnout, checkRatio]
  split
  · simp_all
  · cases h : RatioThreshold.meets _ _ _ <;> simp_all [FactStatus.ofBool]

/-- 联名数与理由单独核对，不以原选举方式限制联名主体。 -/
@[legal_model] def recallRequest : LegalModel (Electorate → Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 20 "1"
       "本社区十分之一以上有选举权的居民或者户的代表，或者三分之一以上的居民代表联名，可以提出罢免居民委员会成员的要求，并说明要求罢免的理由。"
     methods := [.literal]
     conclusion := "单一类别的联名按该类全体计算，以上含本数，另查理由说明。"
     scopeNote := "不合并不同名册，不判理由是否充分或申辩结果。" },
   fun mode n k reasons =>
     let count := checkRatio (if mode = .delegates then atLeastThird else atLeastTenth) n k
     if count = .undetermined then .undetermined else count.and reasons⟩

theorem request_iff (mode n k reasons) :
    recallRequest.expected mode n k reasons = .established ↔
      (0 < n ∧ k ≤ n ∧ (if mode = .delegates then n ≤ 3*k else n ≤ 10*k)) ∧
        reasons = .established := by
  simp only [recallRequest]
  have h (s : FactStatus) :
      (if s = .undetermined then FactStatus.undetermined else s.and reasons) = .established ↔
      s = .established ∧ reasons = .established := by cases s <;> cases reasons <;> decide
  cases mode <;> simp [h, ratio_ok, atLeastThird, atLeastTenth, RatioThreshold.meets]

/-- 合并到场检查与赞成数检查。到场为零时保留到场不达标的结果，不作零分母除法。 -/
@[legal_auxiliary "将外部指定的参与判断与比例组合，拒绝不相容的计数"] def ballot
    (participation : FactStatus) (r : RatioThreshold) (present yes : Nat) : FactStatus :=
  if yes > present ∨ participation = .undetermined then .undetermined else participation.and (checkRatio r present yes)

@[legal_auxiliary "组合比较的通用化简"] private theorem ballot_ok (s r k y) :
    ballot s r k y = .established ↔ s = .established ∧ 0 < k ∧ y ≤ k ∧ r.meets y k = true := by
  by_cases h : y > k
  · simp [ballot, h, Nat.not_le.mpr h]
  by_cases hs : s = .undetermined
  · simp [ballot, hs]
  simp [ballot, h, hs, FactStatus.and_eq_established_iff, ratio_ok]

@[legal_model] def recallVote : LegalModel (Electorate → Electorate → Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 20 "2"
       "罢免居民委员会成员，应当按照产生时的选举方式组织进行投票，须有选民或者户的代表过半数或者超过三分之二的居民代表投票，并须经投票人员的过半数通过。"
     methods := [.literal]
     conclusion := "按原方式查参与率，再以投票人员为分母查赞成数。"
     scopeNote := "按实际方式提供总数、投票数、赞成数。计数矛盾优先保留未定。"
     supporting := [⟨turnout.reading.source, .relatedProvision, "第十九条第一款逐项对应三种名册。"⟩] },
   fun original actual n k y =>
     let result := ballot (turnout.expected actual n k) strictHalf k y
     if n = 0 ∨ k > n ∨ y > k then .undetermined
     else if original = actual then result else .negated⟩

theorem recall_iff (original actual n k y) :
    recallVote.expected original actual n k y = .established ↔
      original = actual ∧ 0 < n ∧ k ≤ n ∧ y ≤ k ∧
      (if actual = .delegates then 2*n < 3*k else n < 2*k) ∧ k < 2*y := by
  simp only [recallVote]
  split
  · simp only [reduceCtorEq, false_iff]
    intro h
    omega
  · split
    · simp only [ballot_ok, turnout_iff, strictHalf, RatioThreshold.meets, Nat.one_mul,
        decide_eq_true_eq]
      rename_i h
      simp only [h, true_and]
      by_cases hd : actual = .delegates <;> simp only [hd, ↓reduceIte] <;> omega
    · simp_all

theorem recall_invalid (a b n k y) (h : n = 0 ∨ n < k ∨ k < y) :
    recallVote.expected a b n k y = .undetermined := by
  simp [recallVote, h]

/-! ## 居民会议的提议和通知 -/

/-- 这里按年龄计居民，与选举资格分开。 -/
@[legal_model, legal_non_action] inductive Proposers where
  | adults | households | delegates
  deriving DecidableEq, Repr

@[legal_model] def groups : LegalModel (List Proposers) :=
  ⟨{ source := residentsFamily.source .revised2025 26 "2"
       "十分之一以上的年满十八周岁居民、户的代表或者三分之一以上的居民代表"
     methods := [.literal]
     conclusion := "十分之一分别修饰成年居民和户的代表。居民代表适用三分之一。"
     scopeNote := "只列提议主体，不把提议权当召集权。" },
   [.adults, .households, .delegates]⟩

@[legal_model] def groupsMapping : LegalModel.EnumerationMapping groups :=
  { entries := [("十分之一以上的年满十八周岁居民", [.adults]), ("户的代表", [.households]),
                ("三分之一以上的居民代表", [.delegates])] }

@[legal_model] def petition : LegalModel (Proposers → Nat → Nat → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 26 "2"
       "有十分之一以上的年满十八周岁居民、户的代表或者三分之一以上的居民代表提议，应当召集居民会议。"
     methods := [.literal]
     conclusion := "一类达到即触发居委会召集义务，以该类全体为分母。"
     scopeNote := "一次检查一类提议，未达到不排除其他召集事由。"
     supporting := [⟨residentsFamily.source .revised2025 26 "2"
       "居民会议由居民委员会召集。", .relatedProvision, "明确召集义务由居民委员会承担。"⟩] },
   fun group => checkRatio (if group = .delegates then atLeastThird else atLeastTenth)⟩

theorem petition_iff (group n k) :
    petition.expected group n k = .established ↔
      0 < n ∧ k ≤ n ∧ (if group = .delegates then n ≤ 3*k else n ≤ 10*k) := by
  cases group <;> simp [petition, ratio_ok, atLeastThird, atLeastTenth, RatioThreshold.meets]

@[legal_model] def notice : LegalModel (Option Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 26 "2"
       "召集居民会议，应当提前十日通知居民；遇有特殊情况的，可以临时通知居民。"
     methods := [.literal]
     conclusion := "一般通知至少提前十日，特殊情况且已临时通知也可满足。"
     scopeNote := "输入已核算的提前日数，未知日数不代表未通知。不计算日历。" },
   fun days special temporary =>
     match days with
     | some n => if 10 ≤ n then .established else special.and temporary
     | none => FactStatus.undetermined.or (special.and temporary)⟩

theorem notice_iff (n s t) :
    notice.expected (some n) s t = .established ↔
      10 ≤ n ∨ (s = .established ∧ t = .established) := by
  by_cases h : 10 ≤ n <;> simp [notice, h, FactStatus.and_eq_established_iff]

theorem notice_missing (s t) :
    notice.expected none s t = .undetermined ↔ s ≠ .established ∨ t ≠ .established := by
  cases s <;> cases t <;> decide

theorem notice_missing_established_iff (special temporary : FactStatus) :
    notice.expected none special temporary = .established ↔
      special = .established ∧ temporary = .established := by
  cases special <;> cases temporary <;> decide

/-! ## 会议成立与表决。居民代表可以提议召开居民会议，但不能拿代表名册替代两种到会基数。 -/

@[legal_model] def bases : LegalModel (List Proposers) :=
  ⟨{ source := residentsFamily.source .revised2025 27 "1"
       "全体十八周岁以上的本社区居民或者户的代表"
     methods := [.literal]
     conclusion := "按成年居民或户代表名册分别计算。"
     scopeNote := "所选名册及到会资格由外部核定。" },
   [.adults, .households]⟩

@[legal_model] def basesMapping : LegalModel.EnumerationMapping bases :=
  { entries := [("全体十八周岁以上的本社区居民", [.adults]), ("户的代表", [.households])] }

@[legal_model] def assembly : LegalModel (Proposers → Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 27 "1"
       "居民会议应当有全体十八周岁以上的本社区居民或者户的代表的过半数参加。"
     methods := [.literal]
     conclusion := "到会人数对全册、赞成数对到会人员，分别严格过半。"
     scopeNote := "按同一到会口径检查，未列名册不作结论。"
     supporting := [⟨residentsFamily.source .revised2025 27 "1"
       "居民会议所作决定，应当经到会人员的过半数通过。", .relatedProvision, "决定通过以到会人员为分母，须严格过半。"⟩] },
   fun group n k y =>
     if group ∈ bases.expected then ballot (checkRatio strictHalf n k) strictHalf k y
     else .undetermined⟩

@[legal_model] def delegateAssembly : LegalModel (Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 29 "1"
       "居民代表会议应当有三分之二以上的组成人员参加方可召开。居民代表会议所作决定，应当经到会组成人员的过半数通过。"
     methods := [.literal]
     conclusion := "全体组成人员中至少三分之二参加，到会组成人员中严格过半通过。"
     scopeNote := "总数和到会数均按组成人员计，不含列席者。" },
   fun n k y => ballot (checkRatio atLeastTwoThirds n k) strictHalf k y⟩

theorem assembly_iff (group n k y) :
    assembly.expected group n k y = .established ↔
      group ≠ .delegates ∧ 0 < n ∧ k ≤ n ∧ y ≤ k ∧ n < 2*k ∧ k < 2*y := by
  cases group <;> simp [assembly, bases, ballot_ok, ratio_ok, strictHalf, RatioThreshold.meets]
    <;> omega

theorem delegate_iff (n k y) :
    delegateAssembly.expected n k y = .established ↔
      0 < n ∧ k ≤ n ∧ y ≤ k ∧ 2*n ≤ 3*k ∧ k < 2*y := by
  simp [delegateAssembly, ballot_ok, ratio_ok, strictHalf, atLeastTwoThirds, RatioThreshold.meets]
  omega

/-- 零册或计数矛盾时，即使到会比例不足，也不能据此判为否决。 -/
theorem resident_assembly_invalid (group n k y) (h : n = 0 ∨ n < k ∨ k < y) :
    assembly.expected group n k y = .undetermined := by
  by_cases bad : n = 0 ∨ k > n
  · have hu : checkRatio strictHalf n k = .undetermined := ite_eq_left bad
    simp [assembly, ballot, hu]
  have excess : y > k := by omega
  simp [assembly, ballot, excess]

theorem delegate_assembly_invalid (n k y) (h : n = 0 ∨ n < k ∨ k < y) :
    delegateAssembly.expected n k y = .undetermined := by
  by_cases bad : n = 0 ∨ k > n
  · have hu : checkRatio atLeastTwoThirds n k = .undetermined := ite_eq_left bad
    simp [delegateAssembly, ballot, hu]
  have excess : y > k := by omega
  simp [delegateAssembly, ballot, excess]

/-- 适用名册非空且无人到会、无人赞成时，已能确定到会人数不足。 -/
theorem resident_assembly_empty_turnout (group : Proposers) (n : Nat)
    (hg : group ≠ .delegates) (hn : 0 < n) :
    assembly.expected group n 0 0 = .negated := by
  cases group <;> simp [assembly, bases, ballot, checkRatio, strictHalf,
    RatioThreshold.meets, Nat.ne_of_gt hn, hn, FactStatus.ofBool] at * <;> rfl

theorem delegate_assembly_empty_turnout (n : Nat) (hn : 0 < n) :
    delegateAssembly.expected n 0 0 = .negated := by
  simp [delegateAssembly, ballot, checkRatio, atLeastTwoThirds, RatioThreshold.meets,
    Nat.ne_of_gt hn, show 2 * n ≠ 0 by omega, FactStatus.ofBool]
  rfl

/-- 同样的数字分别来自代表选举名册和代表会议组成名册。两类程序不能互换。 -/
theorem two_thirds (m : Nat) (hm : 0 < m) :
    turnout.expected .delegates (3*m) (2*m) = .negated ∧
    delegateAssembly.expected (3*m) (2*m) (m+1) = .established ∧
    delegateAssembly.expected (3*m) (2*m) m = .negated := by
  have h₁ : ¬ (3*m = 0 ∨ 2*m > 3*m) := by omega
  have h₂ : ¬ (2*m = 0 ∨ m > 2*m) := by omega
  rw [delegate_iff]
  simp only [turnout, delegateAssembly, ballot, checkRatio, h₁, h₂, ↓reduceIte,
    atLeastTwoThirds, strictHalf, RatioThreshold.meets, FactStatus.ofBool]
  have h₃ : ¬ m > 2*m := by omega
  have h₄ : 2*(3*m) = 3*(2*m) := by omega
  simp [h₃, h₄, FactStatus.and]
  omega

/-- 赞成未过全册半数仍可能通过，且另册居民代表的提议可以触发召集。 -/
theorem distinct_bases (m : Nat) (hm : 0 < m) :
    petition.expected .delegates (3*m) m = .established ∧
    assembly.expected .delegates (6*m) (4*m) (2*m+1) = .undetermined ∧
    assembly.expected .households (6*m) (4*m) (2*m+1) = .established ∧
    2*(2*m+1) ≤ 6*m := by
  rw [petition_iff, assembly_iff]
  simp [assembly, bases]
  omega

/-! ## 出缺、补选和剩余任期 -/

@[legal_model, legal_non_action] inductive Forum where
  | residents | representatives
  deriving DecidableEq, Repr

@[legal_model] def forums : LegalModel (List Forum) :=
  ⟨{ source := residentsFamily.source .revised2025 24 "1"
       "居民会议或者居民代表会议"
     methods := [.literal]
     conclusion := "两类会议都可以作为补选途径。"
     scopeNote := "会议类型不决定具体程序是否合法。" },
   [.residents, .representatives]⟩

@[legal_model] def forumsMapping : LegalModel.EnumerationMapping forums :=
  { entries := [("居民会议", [.residents]), ("居民代表会议", [.representatives])] }

@[legal_model] def replacement : LegalModel (FactStatus → Option Forum → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 24 "1"
       "居民委员会成员出缺，可以通过居民会议或者居民代表会议补选。"
     methods := [.literal]
     conclusion := "有出缺且会议属于明列范围时有此途径。"
     scopeNote := "未核会议保留未定。只查途径，不推断已有效当选。" },
   fun vacancy forum =>
     match forum with
     | none => .undetermined
     | some f => vacancy.and (.ofBool (decide (f ∈ forums.expected)))⟩

theorem vacancy_route (v f) :
    (replacement.expected v f = .established ↔ v = .established ∧ f ≠ none) ∧
    replacement.expected v none = .undetermined := by
  cases f with
  | none => simp [replacement]
  | some f => cases f <;> cases v <;> decide

@[legal_model] def remaining : LegalModel (Option Nat → Option Nat) :=
  ⟨{ source := residentsFamily.source .revised2025 24 "2"
       "补选的居民委员会成员的任期到本届居民委员会任期届满时止。"
     methods := [.literal]
     conclusion := "补选不重启五年，按本届已经过的整月扣减。"
     scopeNote := "只在距本届起点恰为整月时作比较。到期或已过期不再给出本届补选时长。"
     supporting := [⟨termYears.reading.source, .relatedProvision, "本届任期五年。"⟩]
     assumptions := ["每年十二个月。非整月时点不作取整，输入未定。"] },
   fun elapsed =>
     elapsed.bind fun m =>
       if m < termYears.expected * 12 then some (termYears.expected * 12 - m) else none⟩

theorem remainder_iff (elapsed months) :
    remaining.expected elapsed = some months ↔
      ∃ m, elapsed = some m ∧ m + months = 60 ∧ 0 < months := by
  cases elapsed with
  | none => simp [remaining]
  | some m =>
    by_cases h : m < 60 <;> simp [remaining, termYears, h] <;> omega

theorem no_remainder (elapsed) :
    remaining.expected elapsed = none ↔ elapsed = none ∨ ∃ m, elapsed = some m ∧ 60 ≤ m := by
  cases elapsed with
  | none => simp [remaining]
  | some m =>
    by_cases h : m < 60 <;> simp [remaining, termYears, h] <;> omega

/-! ## 公益活动或社区服务项目的自愿筹资 -/

@[legal_model, legal_non_action] inductive Contributor where
  | resident | localUnit
  deriving DecidableEq, Repr

@[legal_model] def contributors : LegalModel (List Contributor) :=
  ⟨{ source := residentsFamily.source .revised2025 42 "1"
       "居民或者受益的驻社区单位"
     methods := [.literal]
     conclusion := "受益限定驻社区单位，居民单列。"
     scopeNote := "仅指自愿筹资的对象。" },
   [.resident, .localUnit]⟩

@[legal_model] def contributorsMapping : LegalModel.EnumerationMapping contributors :=
  { entries := [("居民", [.resident]), ("受益的驻社区单位", [.localUnit])] }

@[legal_model] def collection : LegalModel (OrgType → FactStatus → Contributor → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 42 "1"
       "居民委员会开展本社区公益活动或者社区服务项目，可以向街道办事处以及不设区的市、市辖区的人民政府申请经费支持，也可以根据自愿原则向居民或者受益的驻社区单位筹集资金"
     methods := [.literal]
     conclusion := "在项目范围内两类对象均须自愿，驻社区单位还须受益。"
     scopeNote := "只查居委会直接筹资。其他主体未定，不推断政府经费、合作募捐或公开账目情况。"
     externalFacts := ["是否本社区公益活动或社区服务项目、对象身份、自愿与受益事实。"] },
   fun actor project who willing benefits =>
     if actor = residentCommitteeType then
       project.and (willing.and (if who = .localUnit then benefits else .established))
     else .undetermined⟩

theorem collection_iff (a p c w b) :
    collection.expected a p c w b = .established ↔
      a = residentCommitteeType ∧ p = .established ∧ w = .established ∧
        (c = .localUnit → b = .established) := by
  by_cases h : a = residentCommitteeType <;> cases c <;>
    simp [collection, h, FactStatus.and_eq_established_iff]

example : scale.expected (some 999) .negated .established = .negated ∧
    scale.expected (some 1000) .negated .negated = .established ∧
    scale.expected (some 3000) .negated .negated = .established ∧
    scale.expected (some 3001) .established .undetermined = .undetermined ∧
    scale.expected (some 3001) .established .established = .established := by decide

example : notice.expected (some 9) .established .established = .established ∧
    notice.expected (some 9) .negated .established = .negated ∧
    notice.expected (some 10) .negated .negated = .established ∧
    notice.expected (some 11) .negated .negated = .established := by decide

example : collection.expected residentCommitteeType .established .localUnit .established
    .undetermined = .undetermined := by decide

example : adjustment.expected streetOfficeType localGovernmentType .city .established
    .negated .established = .undetermined := by decide

-- 将超出到会人数的赞成数判为否决，会误判以下两类会议。
example : assembly.expected .adults 6 4 5 = .undetermined ∧
    assembly.expected .households 6 4 5 = .undetermined ∧
    delegateAssembly.expected 6 4 5 = .undetermined := by decide

-- 即使一般计数待核，两项例外事实均已确认时也不能返回否定。
example : scale.expected none .established .established = .established ∧
    notice.expected none .established .established = .established := by decide

example : assembly.expected .adults 5 6 1 = .undetermined ∧
    delegateAssembly.expected 5 6 1 = .undetermined ∧
    recallRequest.expected .voters 5 6 .negated = .undetermined := by decide

example : officeRefs.referent streetOfficeType = some (.organizationType streetOfficeType) ∧
    officeRefs.referent localGovernmentType = some (.organizationType localGovernmentType) := by decide

-- 同法相邻条款的数字门槛相近。对照条款位置，避免改错条号仍能通过算术测试。
example : scale.provision.article = 3 ∧
    offices.provision.article = 3 ∧
    adjustment.provision.article = 3 := by decide

example : electorates.provision.article = 14 ∧
    termYears.provision.article = 14 := by decide

example : turnout.provision.article = 19 := by decide

example : recallRequest.provision.article = 20 ∧
    recallVote.provision.article = 20 := by decide

example : forums.provision.article = 24 ∧
    replacement.provision.article = 24 ∧
    remaining.provision.article = 24 := by decide

example : groups.provision.article = 26 ∧
    petition.provision.article = 26 ∧
    notice.provision.article = 26 := by decide

example : bases.provision.article = 27 ∧
    assembly.provision.article = 27 := by decide

example : delegateAssembly.provision.article = 29 := by decide

example : contributors.provision.article = 42 ∧
    collection.provision.article = 42 := by decide

-- 召集主体和表决门槛的补引也须分别指向第26条和第27条。
example : petition.supporting.map (·.provision.article) = [26] ∧
    assembly.supporting.map (·.provision.article) = [27] := by decide

end CnLaw.Semantics.ResidentsCommittee.Governance
