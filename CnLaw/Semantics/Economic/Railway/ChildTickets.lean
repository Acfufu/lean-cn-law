import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 境内铁路儿童票、随行与免费乘车手续
《铁路旅客运输规程》交通运输部令2022年第37号，2023-01-01施行。
https://xxgk.mot.gov.cn/jigou/fgs/202211/t20221117_3710710.html
每次查询同一行程中已核实属于儿童的旅客。年龄用已满周岁，身高用毫米分数。
-/
namespace CnLaw.Semantics.Economic.Railway.ChildTickets
open CnLaw CnLaw.Organization

@[legal_source] def ageText : LawSource.SourceText where
  provision := ⟨.pending "mot-railway-passenger-2022" "铁路旅客运输规程", "2023-01-01", 12, "2"⟩
  quotation := "实行车票实名制的，年满6周岁且未满14周岁的儿童应当购买儿童优惠票；年满14周岁的儿童，应当购买全价票。每一名持票成年人旅客可以免费携带一名未满6周岁且不单独占用席位的儿童乘车；超过一名时，超过人数应当购买儿童优惠票。"

@[legal_source] def heightText : LawSource.SourceText where
  provision := ⟨.pending "mot-railway-passenger-2022" "铁路旅客运输规程", "2023-01-01", 12, "3"⟩
  quotation := "未实行车票实名制的，身高1.2米且不足1.5米的儿童应当购买儿童优惠票；身高达到1.5米的儿童，应当购买全价票。每一名持票成年人旅客可以免费携带一名身高未达到1.2米且不单独占用席位的儿童乘车；超过一名时，超过人数应当购买儿童优惠票。"

@[legal_source] def ticketText : LawSource.SourceText where
  provision := ⟨.pending "mot-railway-passenger-2022" "铁路旅客运输规程", "2023-01-01", 12, "4"⟩
  quotation := "儿童优惠票的车次、席别应当与同行成年人所持车票相同，到站不得远于成年人车票的到站。按上述规定享受免费乘车的儿童单独占用席位时，应当购买儿童优惠票。"

/-- 身高为 numerator / (denominatorPred + 1) 毫米，不对临界值取整。 -/
@[legal_model] structure Child where
  realName : Bool
  years : Nat
  numerator : Nat
  denominatorPred : Nat := 0

/-- 只判是否负有随行义务。两个例外均不以持票成年人存在为前提。 -/
@[legal_model] def escort (c : Child) (commute supervision : FactStatus) : FactStatus :=
  let below := if c.realName then decide (c.years < 14)
    else decide (c.numerator < 1500 * (c.denominatorPred + 1))
  (FactStatus.ofBool below).and (commute.or supervision).not

@[legal_model] def escortRule := LegalModel.mk
  { source :=
      { provision := ⟨.pending "mot-railway-passenger-2022" "铁路旅客运输规程", "2023-01-01", 12, "1"⟩
        quotation := "除需要乘坐火车通勤上学的学生和铁路运输企业同意在旅途中监护的儿童外，实行车票实名制情况下未满14周岁或者未实行车票实名制情况下身高不足1.5米的儿童，应当随同成年人旅客旅行。" }
    methods := [.literal]
    conclusion := "随行门槛依实名制选取，通勤上学和企业同意途中监护各自排除随行义务。"
    scopeNote := "仅核本款义务，不推定独自乘车必获承运。"
    externalFacts := ["实名制、年龄、身高、学生需坐火车通勤上学、企业同意途中监护。"] }
  escort

/-- 低档还须另核携带人、人数和席位。unresolved 不表示免费。 -/
@[legal_model, legal_non_action] inductive Band where
  | checkCarriage | discount | full | unresolved
  deriving DecidableEq, Repr

attribute [legal_auxiliary "身高句的读法未能确定分档时保留判断，不是法定类别"] Band.unresolved

@[legal_model] def heightBands : LegalModel (List Band) :=
  ⟨{ source := heightText
     methods := [.literal]
     conclusion := "非实名条文分别列出低身高携带条件、优惠票和全价票。"
     scopeNote := "只定位分档词句，区间解释另列。" },
   [.checkCarriage, .discount, .full]⟩

@[legal_model] def heightMapping : LegalModel.EnumerationMapping heightBands :=
  { entries := [("身高未达到1.2米", [.checkCarriage]),
                ("身高1.2米且不足1.5米", [.discount]), ("身高达到1.5米", [.full])] }

@[legal_model] def ageBand (years : Nat) : Band :=
  if years < 6 then .checkCarriage else if years < 14 then .discount else .full

@[legal_model] def ageRule := LegalModel.mk
  { source := ageText
    methods := [.literal]
    conclusion := "实名按周岁分档，六岁起至未满十四岁买儿童优惠票。"
    scopeNote := "未满六岁只进入携带条件核验。"
    externalFacts := ["按适用规则已核定的周岁数。"] }
  ageBand

/-- 原文没有在“1.2米”后写“以上”。同时保留严格相等与区间读法。 -/
@[legal_model] def heightBand (interval : Bool) (n pred : Nat) : Band :=
  let d := pred + 1
  if n < 1200 * d then .checkCarriage
  else if 1500 * d ≤ n then .full
  else if interval || decide (n = 1200 * d) then .discount else .unresolved

@[legal_model] def band (interval : Bool) (c : Child) : Band :=
  if c.realName then ageBand c.years else heightBand interval c.numerator c.denominatorPred

/-- 用同一输入并列计算两种身高读法。实名制下两者都只按周岁分档。 -/
@[legal_model] def bandRule : LegalModel (Bool → Child → Band) :=
  ⟨{ source := heightText
     methods := [.systematic, .literal]
     supporting := [⟨ageText, .relatedProvision, "实名分档及制度分流。"⟩]
     conclusion := "非实名时，连续分档以1.2米为下限。严格相等读法保留中间区间票种未定。"
     scopeNote := "true 为区间读法，false 为相等读法。暂用区间读法，二者均待复核。"
     assumptions := ["区间读法假定相邻三档连续覆盖。严格读法不据此推定免票。"]
     externalFacts := ["实名制、周岁、实际身高。"] }, band⟩

/-- 只比较第12条第3款能否据身高直接确定优惠档，未定不等同于否定购票义务。 -/
@[legal_model] def heightCandidate (interval : Bool) : Interpretation.Candidate Child where
  id := if interval then "railway.child.interval" else "railway.child.equality"
  provisionId := "mot-railway-passenger-2022#12.3"
  methods := if interval then [.systematic] else [.literal]
  basis := {
    kind := .adminNormative
    sourceTitle := "铁路旅客运输规程"
    documentNumber := "交通运输部令2022年第37号"
    effectiveDate := some 20230101
    scopeNote := if interval then "相邻两档连续覆盖，1.2米为优惠档下限。"
                 else "仅以明示数值确定优惠档，开区间留待核实。"
  }
  status := .unverified
  applies := fun c => c.realName = false
  holds := fun c => bandRule.expected interval c = .discount

@[legal_model] def candidateRule : LegalModel (Bool → Interpretation.Candidate Child) :=
  ⟨{ source := heightText
     methods := [.systematic, .literal]
     conclusion := "非实名身高优惠档的两种解释均登记为未完成核查。"
     scopeNote := "依据同一段原文并列对照，未将任一读法当作有权解释。" },
    heightCandidate⟩

/-- 一名持票成年人实际携带的低档儿童。两组互斥，分别计不单独占席和单独占席者。
返回可免人数上限和用足名额后应购优惠票人数。 -/
@[legal_model] def allocation (shared separate : Nat) : Nat × Nat :=
  (min shared 1, shared - 1 + separate)

@[legal_model] def allocationRule := LegalModel.mk
  { source := ticketText
    methods := [.systematic]
    supporting := [⟨ageText, .relatedProvision, "实名携带名额及超员。"⟩,
      ⟨heightText, .relatedProvision, "非实名携带名额及超员。"⟩]
    conclusion := "每名持票成年人至多免一名不单独占席的低档儿童，超额和另占席者各计一次优惠票。"
    scopeNote := "按实际携带关系逐人计算，不给未分配携带人的儿童自动定票。"
    assumptions := ["按用足可免名额计算，不指定具体哪一人免费。"]
    externalFacts := ["持票成年人对应的低档儿童及各自占席情况。"] }
  allocation

/-- 逐名持票成人合计，不跨人调剂。 -/
@[legal_model] def party : List (Nat × Nat) → Nat × Nat
  | [] => (0, 0)
  | (s, t) :: rest =>
    let a := allocation s t
    let b := party rest
    (a.1 + b.1, a.2 + b.2)

@[legal_model] def partyRule := LegalModel.mk
  { allocationRule.reading with
    scopeNote := "每名随行持票成人一行，按已核实的携带关系和占席情况分组。未知不填零，空表只计零组。" }
  party

/-- 已确定使用儿童优惠票时，按同一行程的站序比较。无可比成人票时留待核实。 -/
@[legal_model] def comparison (adultStop : Option Nat) (childStop : Nat)
    (sameTrain sameClass : FactStatus) : FactStatus :=
  match adultStop with
  | none => .undetermined
  | some stop => sameTrain.and (sameClass.and (FactStatus.ofBool (decide (childStop ≤ stop))))

@[legal_model] def comparisonRule := LegalModel.mk
  { source := ticketText
    methods := [.literal]
    conclusion := "优惠票车次、席别须同，到站可早可同。"
    scopeNote := "无同行成人票可比时不判违规或符合。"
    externalFacts := ["同行成人车票、车次与席别比对、沿途站序。"] }
  comparison

/-- 依次返回提前告知、企业出具凭证、检票提供有效证件、乘车提供有效证件的义务。
输入是实际免费携带事实，独立于手续履行证据。 -/
@[legal_model] def duties (free : FactStatus) (realName : Bool) :
    FactStatus × FactStatus × FactStatus × FactStatus :=
  let idDue := if realName then free else .negated
  (free, free, idDue, idDue)

@[legal_model] def procedureRule := LegalModel.mk
  { source :=
      { provision := ⟨.pending "mot-railway-passenger-2022" "铁路旅客运输规程", "2023-01-01", 13, "1"⟩
        quotation := "旅客携带免费乘车儿童时，应当提前告知铁路运输企业，铁路运输企业应当为免费乘车儿童出具乘车凭证。实行车票实名制的，免费乘车儿童检票和乘车时需要提供有效身份证件。" }
    methods := [.literal]
    conclusion := "免费携带触发旅客提前告知和企业出具凭证，实名另查检票和乘车两时点的有效身份证件。"
    scopeNote := "只查本条义务，不从手续倒推票种。"
    externalFacts := ["实际免费携带、是否实行车票实名制。"] }
  duties

/-- 对低档儿童，先核有无持票成人实际携带，再核是否另占席、同一成人是否已用名额。
无此携带关系时，两条没有直接给出独行低档儿童应买哪种票。 -/
@[legal_model, legal_non_action] inductive Ticket where
  | freeAllowed | discount | full | unresolved
  deriving DecidableEq, Repr

attribute [legal_auxiliary "条文或事实不足以确定票种时的认识状态，不增设票种"] Ticket.unresolved

@[legal_model] def fares : LegalModel (List Ticket) :=
  ⟨{ source := ageText
     methods := [.literal]
     conclusion := "实名条款区分可免费携带、儿童优惠票和全价票。"
     scopeNote := "只列明本款的三种待遇，免费携带不等于持有车票。" },
   [.freeAllowed, .discount, .full]⟩

@[legal_model] def fareMapping : LegalModel.EnumerationMapping fares :=
  { entries := [("可以免费携带", [.freeAllowed]), ("儿童优惠票", [.discount]), ("全价票", [.full])] }

@[legal_model] def ticket (interval : Bool) (c : Child)
    (carried separate used : FactStatus) : Ticket :=
  match band interval c with
  | .full => .full
  | .discount => .discount
  | .unresolved => .unresolved
  | .checkCarriage =>
    if carried = .established then
      match separate.or used with
      | .established => .discount
      | .negated => .freeAllowed
      | .undetermined => .unresolved
    else .unresolved

@[legal_model] def ticketRule := LegalModel.mk
  { allocationRule.reading with
    conclusion := "低档儿童由持票成人携带时，另占席或名额已用须买优惠票，否则可免。"
    scopeNote := "两种身高读法分别输入。无持票成人携带的低档儿童保留未定。"
    externalFacts := ["实名制、周岁、身高、是否由持票成人携带、单独占席、该成人名额已用。"] }
  ticket

theorem escort_iff (c : Child) (a b : FactStatus) :
    escort c a b = .established ↔
      (if c.realName then c.years < 14 else c.numerator < 1500 * (c.denominatorPred + 1)) ∧
      a = .negated ∧ b = .negated := by
  unfold escort
  rw [FactStatus.and_eq_established_iff]
  apply and_congr
  · have ofDecision (P : Prop) [Decidable P] :
        FactStatus.ofBool (decide P) = .established ↔ P := by
      by_cases h : P <;> simp [h, FactStatus.ofBool]
    split <;> exact ofDecision _
  · cases a <;> cases b <;> decide

theorem either_exception (c : Child) (a : FactStatus) :
    escort c .established a = .negated ∧ escort c a .established = .negated := by
  unfold escort
  dsimp only
  generalize FactStatus.ofBool _ = f
  cases a <;> cases f <;> decide

theorem age_bands (i : Bool) (y n p : Nat) :
    (band i ⟨true,y,n,p⟩ = .checkCarriage ↔ y < 6) ∧
    (band i ⟨true,y,n,p⟩ = .discount ↔ 6 ≤ y ∧ y < 14) ∧
    (band i ⟨true,y,n,p⟩ = .full ↔ 14 ≤ y) := by
  simp only [band, ite_true, ageBand]
  repeat' split
  all_goals simp <;> omega

theorem height_bands (y n p : Nat) :
    (band true ⟨false,y,n,p⟩ = .checkCarriage ↔ n < 1200 * (p+1)) ∧
    (band true ⟨false,y,n,p⟩ = .discount ↔ 1200 * (p+1) ≤ n ∧ n < 1500 * (p+1)) ∧
    (band true ⟨false,y,n,p⟩ = .full ↔ 1500 * (p+1) ≤ n) := by
  simp [band, heightBand]
  repeat' split
  all_goals simp <;> omega

/-- 争点只在开区间，两端和外侧均无差异。 -/
theorem readings_differ_iff (y n p : Nat) :
    band true ⟨false,y,n,p⟩ ≠ band false ⟨false,y,n,p⟩ ↔
      1200 * (p+1) < n ∧ n < 1500 * (p+1) := by
  simp [band, heightBand]
  repeat' split
  all_goals simp <;> omega

theorem open_interval (y n p : Nat) (lo : 1200 * (p+1) < n) (hi : n < 1500 * (p+1)) :
    band false ⟨false,y,n,p⟩ = .unresolved ∧
    band true ⟨false,y,n,p⟩ = .discount ∧
    escort ⟨false,y,n,p⟩ .negated .negated = .established := by
  rw [escort_iff]
  simp [band, heightBand, Nat.not_lt_of_ge (Nat.le_of_lt lo), Nat.not_le_of_lt hi, Nat.ne_of_gt lo, hi]

/-- 对同一非实名制旅客，只有开区间内两个候选对能否直接确定优惠档给出不同结果。 -/
theorem candidate_difference_iff (y n p : Nat) :
    let c : Child := ⟨false,y,n,p⟩
    ((heightCandidate true).holds c ∧ ¬(heightCandidate false).holds c) ↔
      1200 * (p+1) < n ∧ n < 1500 * (p+1) := by
  change (band true ⟨false,y,n,p⟩ = .discount ∧ band false ⟨false,y,n,p⟩ ≠ .discount) ↔ _
  constructor
  · rintro ⟨h, hn⟩
    exact (readings_differ_iff y n p).mp (fun eq => hn (eq.symm.trans h))
  · rintro ⟨lo, hi⟩
    obtain ⟨h, ok, _⟩ := open_interval y n p lo hi
    exact ⟨ok, by rw [h]; decide⟩

theorem free_iff (i : Bool) (c : Child) (a s u : FactStatus) :
    ticket i c a s u = .freeAllowed ↔ band i c = .checkCarriage ∧
      a = .established ∧ s = .negated ∧ u = .negated := by
  unfold ticket
  cases band i c <;> simp
  cases a <;> cases s <;> cases u <;> decide

theorem low_discount_iff (i : Bool) (c : Child) (a s u : FactStatus)
    (low : band i c = .checkCarriage) :
    ticket i c a s u = .discount ↔ a = .established ∧
      (s = .established ∨ u = .established) := by
  unfold ticket
  rw [low]
  cases a <;> cases s <;> cases u <;> decide

theorem no_carrier (i : Bool) (c : Child) (a s u : FactStatus)
    (low : band i c = .checkCarriage) (h : a ≠ .established) :
    ticket i c a s u = .unresolved := by
  simp [ticket, low, h]

theorem paid_bands (i : Bool) (c : Child) (a s u : FactStatus) :
    (band i c = .discount → ticket i c a s u = .discount) ∧
    (band i c = .full → ticket i c a s u = .full) ∧
    (band i c = .unresolved → ticket i c a s u = .unresolved) := by
  unfold ticket
  cases band i c <;> simp

/-- 学生因通勤无需随同成人，仍须购优惠票。没有成人票可比时也不否定票种。 -/
theorem commuter_discount (i : Bool) (y n p stop : Nat) (lo : 6 ≤ y) (hi : y < 14)
    (supervision train seat : FactStatus) :
    escort ⟨true,y,n,p⟩ .established supervision = .negated ∧
    ticket i ⟨true,y,n,p⟩ .negated .negated .negated = .discount ∧
    comparison none stop train seat = .undetermined := by
  refine ⟨(either_exception _ _).1, ?_, rfl⟩
  exact (paid_bands i _ _ _ _).1 ((age_bands i y n p).2.1.mpr ⟨lo, hi⟩)

theorem per_adult (s t : Nat) :
    (allocation s t).1 ≤ 1 ∧ (allocation s t).1 + (allocation s t).2 = s + t ∧
    (allocation s t).2 = s - 1 + t := by
  simp [allocation]
  omega

/-- 单独占席者增加一人不挤占免费名额。 -/
theorem extra_seat (s t : Nat) :
    allocation s (t+1) = ((allocation s t).1, (allocation s t).2 + 1) := rfl

/-- 固定实际携带关系，用足名额时的可免人数。每组只计不单独占席的低档儿童，
空组或仅有独占席者贡献零。计数不推断未核实儿童的票种或实际免费人数。 -/
theorem party_free_sum (xs : List (Nat × Nat)) :
    (partyRule.expected xs).1 = (xs.map fun x => min x.1 1).sum := by
  unfold partyRule
  change (party xs).1 = _
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    obtain ⟨s, t⟩ := x
    simp only [party, allocation, List.map_cons, List.sum_cons, ih]

theorem party_count (xs : List (Nat × Nat)) :
    (party xs).1 ≤ xs.length ∧
    (party xs).1 + (party xs).2 = (xs.map fun x => x.1 + x.2).sum := by
  induction xs with
  | nil => decide
  | cons x xs ih =>
    obtain ⟨s,t⟩ := x
    have h := per_adult s t
    simp only [party, List.length_cons, List.map_cons, List.sum_cons]
    omega

theorem comparison_iff (a : Option Nat) (c : Nat) (t k : FactStatus) :
    comparison a c t k = .established ↔
    ∃ stop, a = some stop ∧ t = .established ∧ k = .established ∧ c ≤ stop := by
  cases a with
  | none => simp [comparison]
  | some stop =>
    by_cases h : c ≤ stop <;>
      simp [comparison, FactStatus.and_eq_established_iff, h, FactStatus.ofBool]

theorem no_comparator (c : Nat) (t k : FactStatus) :
    comparison none c t k = .undetermined := rfl

theorem procedure_split (f : FactStatus) :
    duties f true = (f,f,f,f) ∧ duties f false = (f,f,.negated,.negated) := by
  exact ⟨rfl,rfl⟩

/-- 处于任一制度下的免费许可条件时，随行门槛必已达到。实际是否随行另查。 -/
theorem free_escort (i : Bool) (c : Child) (a s u : FactStatus)
    (h : ticket i c a s u = .freeAllowed) :
    escort c .negated .negated = .established := by
  have low := ((free_iff i c a s u).mp h).1
  rw [escort_iff]
  refine ⟨?_, rfl, rfl⟩
  unfold band at low
  split at low
  · simp only [ageBand] at low
    repeat' split at low
    all_goals simp_all <;> omega
  · simp only [heightBand] at low
    repeat' split at low
    all_goals simp_all <;> omega

theorem pending_exception (c : Child)
    (below : if c.realName then c.years < 14 else c.numerator < 1500 * (c.denominatorPred + 1)) :
    escort c .undetermined .negated = .undetermined := by
  unfold escort
  split at below <;> simp_all [FactStatus.ofBool, FactStatus.or, FactStatus.not, FactStatus.and]

/- 按发布页核对九个调用入口，包含复用单人配额出处的整组和票种规则。 -/
example :
    let ref : ArticleId → String → LawSource.Provision := fun n path =>
      ⟨.pending "mot-railway-passenger-2022" "铁路旅客运输规程", "2023-01-01", n, path⟩
    [escortRule.provision, ageRule.provision, bandRule.provision, candidateRule.provision,
     comparisonRule.provision, allocationRule.provision, partyRule.provision, ticketRule.provision,
     procedureRule.provision] =
    [ref 12 "1", ref 12 "2", ref 12 "3", ref 12 "3", ref 12 "4", ref 12 "4",
     ref 12 "4", ref 12 "4", ref 13 "1"] := by
  rfl

example : (candidateRule.expected true).status = .unverified ∧
    (candidateRule.expected false).status = .unverified ∧
    bandRule.expected true ⟨false,5,1300,0⟩ = .discount ∧
    bandRule.expected false ⟨false,5,1300,0⟩ = .unresolved := by decide

/- 合成回归例。已有通勤例外也不免除六岁儿童的优惠票义务。 -/
example : escort ⟨true,6,1500,0⟩ .established .negated = .negated ∧
    ticket true ⟨true,6,1500,0⟩ .negated .negated .negated = .discount := by decide

example : ticket true ⟨true,5,1500,0⟩ .established .negated .negated = .freeAllowed ∧
    ticket true ⟨false,5,1500,0⟩ .established .negated .negated = .full ∧
    band true ⟨true,14,1199,0⟩ = .full ∧ band false ⟨false,14,1200,0⟩ = .discount := by decide

-- 两名成人、两名不独占席儿童和一名独占席儿童。只改变前两名儿童的分组。
example : partyRule.expected [(0,1),(2,0)] = (1,2) ∧
    partyRule.expected [(1,1),(1,0)] = (2,1) := by decide

example : party [(1,0),(1,0)] = (2,0) ∧ party [(2,0),(0,0)] = (1,1) ∧
    party [(2,1)] = (1,2) := by decide

example : band false ⟨false,9,1300,0⟩ = .unresolved ∧
    band true ⟨false,9,1300,0⟩ = .discount ∧
    comparison (some 5) 6 .established .established = .negated := by decide

example : ticket true ⟨true,5,1200,0⟩ .established .established .negated = .discount ∧
    ticket true ⟨true,5,1200,0⟩ .established .negated .established = .discount ∧
    ticket true ⟨true,5,1200,0⟩ .negated .negated .negated = .unresolved ∧
    ticket true ⟨true,5,1200,0⟩ .established .undetermined .negated = .unresolved := by decide

example : comparison (some 5) 5 .established .established = .established ∧
    comparison (some 5) 4 .negated .established = .negated ∧
    comparison (some 5) 4 .established .negated = .negated ∧
    comparison none 4 .established .established = .undetermined := by decide

/-- 落入携带核查档后，缺证只会留下待核结果，不会使票种跳到全价。 -/
theorem low_ticket_status (i : Bool) (c : Child) (a s u : FactStatus)
    (low : band i c = .checkCarriage) :
    ticket i c a s u ≠ .full ∧
    (ticket i c a s u = .unresolved ↔
      a ≠ .established ∨
      (s ≠ .established ∧ u ≠ .established ∧ (s = .undetermined ∨ u = .undetermined))) := by
  unfold ticket
  rw [low]
  cases a <;> cases s <;> cases u <;> decide

/-- 在成人票可比且儿童到站不远于成人时，仍须逐项查验车次和席别。 -/
theorem comparison_on_route (stop child : Nat) (h : child ≤ stop) (t k : FactStatus) :
    comparison (some stop) child t k = t.and k := by
  cases t <;> cases k <;> simp [comparison, h, FactStatus.ofBool, FactStatus.and]

theorem comparison_beyond (stop child : Nat) (h : stop < child) (t k : FactStatus) :
    comparison (some stop) child t k = .negated := by
  cases t <;> cases k <;>
    simp [comparison, Nat.not_le.mpr h, FactStatus.ofBool, FactStatus.and]

example : ticket true ⟨true, 5, 1200, 0⟩ .established .negated .undetermined = .unresolved ∧
    ticket true ⟨true, 5, 1200, 0⟩ .established .negated .established = .discount ∧
    ticket true ⟨true, 5, 1200, 0⟩ .established .negated .negated = .freeAllowed := by decide

example : comparison (some 3) 3 .undetermined .established = .undetermined ∧
    comparison (some 3) 3 .negated .established = .negated := by decide

/-! ## 从各项事实核对实际调用的规则 -/

/-- 按适用门槛逐案区分随行义务。达到门槛或任一例外成立时，另一例外待核也能排除义务。 -/
theorem escort_result (c : Child) (commute supervision : FactStatus) :
    escortRule.expected c commute supervision =
      let below := if c.realName then decide (c.years < 14)
        else decide (c.numerator < 1500 * (c.denominatorPred + 1))
      if !below || commute == .established || supervision == .established then .negated
      else if commute == .negated && supervision == .negated then .established
      else .undetermined := by
  change escort c commute supervision = _
  unfold escort
  generalize (if c.realName then decide (c.years < 14)
    else decide (c.numerator < 1500 * (c.denominatorPred + 1))) = below
  cases below <;> cases commute <;> cases supervision <;> decide

/-- 携带人名额的上限、单独占席和超额人数，分别从这一组的两项输入计算。 -/
theorem allocation_totals (shared separate : Nat) :
    allocationRule.expected shared separate =
      (if shared = 0 then 0 else 1, if shared = 0 then separate else shared + separate - 1) := by
  change allocation shared separate = _
  cases shared with
  | zero => simp [allocation]
  | succ s => simp [allocation]

/-- 按实际携带人分组。可免人数为有不单独占席儿童的组数，优惠票按各组超额人数加单独占席人数求和。 -/
theorem party_totals (rows : List (Nat × Nat)) :
    partyRule.expected rows =
      ((rows.filter fun row => row.1 != 0).length,
       (rows.map fun row => row.1 - 1 + row.2).sum) := by
  change party rows = _
  induction rows with
  | nil => rfl
  | cons row rows ih =>
    obtain ⟨shared, separate⟩ := row
    cases shared <;> simp [party, allocation, ih, List.filter, Nat.add_comm]

/-- 低档先查携带关系。已证携带时，独占席与名额已用任一成立即可确定优惠。 -/
theorem ticket_result (i : Bool) (c : Child) (carried separate used : FactStatus) :
    ticketRule.expected i c carried separate used =
      match bandRule.expected i c with
      | .full => .full
      | .discount => .discount
      | .unresolved => .unresolved
      | .checkCarriage =>
        if carried ≠ .established then .unresolved
        else if separate = .established ∨ used = .established then .discount
        else if separate = .negated ∧ used = .negated then .freeAllowed
        else .unresolved := by
  change ticket i c carried separate used = _
  have sameBand : bandRule.expected i c = band i c := rfl
  rw [sameBand]
  unfold ticket
  cases band i c <;> simp
  cases carried <;> cases separate <;> cases used <;> decide

/-- 无可比成人票时留待核实。可比时，越站、车次不同或席别不同均足以否定。 -/
theorem comparison_result (a : Option Nat) (child : Nat) (train seat : FactStatus) :
    comparisonRule.expected a child train seat =
      match a with
      | none => .undetermined
      | some stop =>
        if stop < child ∨ train = .negated ∨ seat = .negated then .negated
        else if train = .established ∧ seat = .established then .established
        else .undetermined := by
  change comparison a child train seat = _
  cases a with
  | none => rfl
  | some stop =>
    by_cases h : child ≤ stop
    · rw [comparison_on_route stop child h]
      cases train <;> cases seat <;> simp [Nat.not_lt.mpr h, FactStatus.and]
    · have h' := Nat.lt_of_not_ge h
      rw [comparison_beyond stop child h']
      simp [h']

/-- 只有全价档能对通勤和途中监护的所有取值都排除随行义务。
仅在本案确认随行例外，不能倒推全价。 -/
theorem full_iff_no_escort_for_all (i : Bool) (c : Child) (a s u : FactStatus) :
    ticketRule.expected i c a s u = .full ↔
      ∀ commute supervision : FactStatus, escortRule.expected c commute supervision = .negated := by
  have byBand : ticketRule.expected i c a s u = .full ↔ bandRule.expected i c = .full := by
    rw [ticket_result]
    cases bandRule.expected i c <;> simp
    cases a <;> cases s <;> cases u <;> decide
  have byLimit : bandRule.expected i c = .full ↔
      (if c.realName then decide (c.years < 14)
       else decide (c.numerator < 1500 * (c.denominatorPred + 1))) = false := by
    change band i c = .full ↔ _
    unfold band
    split
    · unfold ageBand
      repeat' split
      all_goals simp_all <;> omega
    · unfold heightBand
      dsimp only
      repeat' split
      all_goals simp_all <;> omega
  rw [byBand, byLimit]
  simp only [escort_result]
  generalize (if c.realName then decide (c.years < 14)
    else decide (c.numerator < 1500 * (c.denominatorPred + 1))) = below
  cases below with
  | false => simp
  | true =>
    constructor
    · intro h
      contradiction
    · intro h
      have impossible := h .negated .negated
      contradiction

-- 分档及手续的旧定理针对计算函数。核对登记的规则确实调用这些函数。
example :
    ageRule.expected = ageBand ∧ bandRule.expected = band ∧
    candidateRule.expected = heightCandidate ∧ procedureRule.expected = duties :=
  ⟨rfl, rfl, rfl, rfl⟩

-- 三名成人依次携带两名不占席、两名单独占席、三名不占席的低档儿童。
-- 第二人未用的免费名额不能挪给另外两人。
example :
    partyRule.expected [(2,0), (0,2), (3,0)] = (2,5) ∧
    procedureRule.expected .undetermined false =
      (.undetermined, .undetermined, .negated, .negated) ∧
    procedureRule.expected .undetermined true =
      (.undetermined, .undetermined, .undetermined, .undetermined) := by decide

-- 两种读法同据第12条第3款，施行日期相同。适用范围和解释方法由实际候选给出。
example (i : Bool) (c : Child) :
    (candidateRule.expected i).provisionId = "mot-railway-passenger-2022#12.3" ∧
    (candidateRule.expected i).basis.documentNumber = "交通运输部令2022年第37号" ∧
    (candidateRule.expected i).basis.effectiveDate = some 20230101 ∧
    ((candidateRule.expected i).applies c ↔ c.realName = false) ∧
    (candidateRule.expected true).methods = [.systematic] ∧
    (candidateRule.expected false).methods = [.literal] :=
  ⟨rfl, rfl, rfl, Iff.rfl, rfl, rfl⟩

end CnLaw.Semantics.Economic.Railway.ChildTickets
