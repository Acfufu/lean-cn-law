import CnLaw.Semantics.Constitutional.Election.Procedure

/-!
# 《中华人民共和国全国人民代表大会和地方各级人民代表大会选举法》
2020-10-17 第七次修正，2020-10-18 施行。
https://www.jsrd.gov.cn/zt/d_xxrdhjxj/flwj/202610/t20261008_1363205.shtml

第12、14、15条核普通名额、重新确定与城乡比例，第25至27条核选区和登记，
第29条接续已有起诉模型。人数、席位和法定日差均为外部核实值，不接收年月日。
-/
namespace CnLaw.Semantics.Constitutional.Election.ApportionmentRegistration
open CnLaw CnLaw.Organization

/-- 同一行政区域的普通基数、每增加一席所需人数，以及针对该人口和拟定总额的
上限检验、少于基数许可。后两项分别判断，不能由许可推出具体低额已获准。 -/
@[legal_model] structure Scale where
  base : Nat
  perSeat : Nat
  withinCap : Bool
  mayReduce : Bool
  deriving DecidableEq

@[legal_model] def province : LegalModel (Bool → Nat → Nat → Scale) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 12 "1.1"
       "省、自治区、直辖市的代表名额基数为三百五十名，省、自治区每十五万人可以增加一名代表，直辖市每二万五千人可以增加一名代表；但是，代表总名额不得超过一千名；"
     methods := [.literal]
     conclusion := "直辖市另用较小的人口单位，三类共用总额上限。"
     scopeNote := "限本项所列地区，未计第三款另加。"
     externalFacts := ["是否直辖市、人口数和拟定总名额。"] },
   fun municipality _ n => ⟨350, if municipality then 25000 else 150000, decide (n ≤ 1000), false⟩⟩

@[legal_model] def prefecture : LegalModel (Nat → Nat → Scale) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 12 "1.2"
       "设区的市、自治州的代表名额基数为二百四十名，每二万五千人可以增加一名代表；人口超过一千万的，代表总名额不得超过六百五十名；"
     methods := [.literal]
     conclusion := "人口严格超过门槛才单独检查上限，等于上限仍满足。"
     scopeNote := "限本项所列地区，未计第三款另加。"
     externalFacts := ["人口数和拟定总名额。"] },
   fun p n => ⟨240, 25000, decide (p ≤ 10000000 ∨ n ≤ 650), false⟩⟩

@[legal_model] def county : LegalModel (Nat → Nat → Scale) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 12 "1.3"
       "不设区的市、市辖区、县、自治县的代表名额基数为一百四十名，每五千人可以增加一名代表；人口超过一百五十五万的，代表总名额不得超过四百五十名；人口不足五万的，代表总名额可以少于一百四十名；"
     methods := [.literal]
     conclusion := "超过与不足均排除本数，低人口许可不指定减幅。"
     scopeNote := "限本项所列地区，未计第三款另加。"
     externalFacts := ["人口数和拟定总名额。"] },
   fun p n => ⟨140, 5000, decide (p ≤ 1550000 ∨ n ≤ 450), decide (p < 50000)⟩⟩

@[legal_model] def township : LegalModel (Nat → Nat → Scale) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 12 "1.4"
       "乡、民族乡、镇的代表名额基数为四十五名，每一千五百人可以增加一名代表；但是，代表总名额不得超过一百六十名；人口不足二千的，代表总名额可以少于四十五名。"
     methods := [.literal]
     conclusion := "上限不附人口条件，不足二千才有低于基数的许可。"
     scopeNote := "限本项所列地区，未计第三款另加。"
     externalFacts := ["人口数和拟定总名额。"] },
   fun p n => ⟨45, 1500, decide (n ≤ 160), decide (p < 2000)⟩⟩

/-- 按同一人口与拟定总额取第一款对应项。三个结果依次为用足整组时的未封顶和、
普通路径是否可由基数加增额得到且合限、是否触及低于基数的特别许可。 -/
@[legal_model] def apportion : LegalModel ((Nat → Nat → Scale) → Nat → Nat → Nat × Bool × Bool) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 12 "2"
       "按照前款规定的地方各级人民代表大会的代表名额基数与按人口数增加的代表数相加，即为地方各级人民代表大会的代表总名额。"
     methods := [.literal, .systematic]
     conclusion := "每足一组可以增一席。先保留用足时的和，再独立核实拟定总数是否在普通幅度内并符合上限。"
     assumptions := ["只按完整人口组计算可增量，不强制用足。"]
     scopeNote := "参数取第一款相应项。第三款另加、实际减幅和具体名额决定另核。"
     supporting := [⟨province.reading.source, .relatedProvision, "第一款第一项标准。"⟩,
                    ⟨prefecture.reading.source, .relatedProvision, "第一款第二项标准。"⟩,
                    ⟨county.reading.source, .relatedProvision, "第一款第三项标准。"⟩,
                    ⟨township.reading.source, .relatedProvision, "第一款第四项标准。"⟩] },
   fun rule p n =>
     let s := rule p n
     let full := s.base + p / s.perSeat
     (full, decide (s.base ≤ n ∧ n ≤ full) && s.withinCap, decide (n < s.base) && s.mayReduce)⟩

/-- 以乘法反查所需人口，避免把余数进位。 -/
theorem local_increment_capacity (r p n) (h : 0 < (r p n : Scale).perSeat) :
    (apportion.expected r p n).2.1 = true ↔
      (r p n).base ≤ n ∧ (n - (r p n).base) * (r p n).perSeat ≤ p ∧
      (r p n).withinCap = true := by
  simp only [apportion, Bool.and_eq_true, decide_eq_true_eq, ← Nat.le_div_iff_mul_le h]
  grind

theorem provincial_quota_limits (m p n) :
    apportion.expected (province.expected m) p n =
      (350 + p / (if m then 25000 else 150000),
       decide (350 ≤ n ∧ n ≤ 350 + p / (if m then 25000 else 150000) ∧ n ≤ 1000), false) := by
  simp [apportion, province, Bool.and_assoc]

theorem prefecture_quota_limits (p n) :
    apportion.expected prefecture.expected p n =
      (240 + p / 25000,
       decide (240 ≤ n ∧ n ≤ 240 + p / 25000 ∧ (p ≤ 10000000 ∨ n ≤ 650)), false) := by
  simp [apportion, prefecture, Bool.and_assoc]

theorem county_quota_limits (p n) :
    apportion.expected county.expected p n =
      (140 + p / 5000,
       decide (140 ≤ n ∧ n ≤ 140 + p / 5000 ∧ (p ≤ 1550000 ∨ n ≤ 450)),
       decide (n < 140 ∧ p < 50000)) := by
  simp [apportion, county, Bool.and_assoc]

theorem township_quota_limits (p n) :
    apportion.expected township.expected p n =
      (45 + p / 1500, decide (45 ≤ n ∧ n ≤ 45 + p / 1500 ∧ n ≤ 160),
       decide (n < 45 ∧ p < 2000)) := by
  simp [apportion, township, Bool.and_assoc]

/-- 县级人口再满一组时，用足所得超过上限，少增一席仍可满足。 -/
theorem county_unused_increment (p : Nat) (h : 1555000 ≤ p) :
    450 < (apportion.expected county.expected p 451).1 ∧
    (apportion.expected county.expected p 451).2.1 = false ∧
    (apportion.expected county.expected p 450).2.1 = true := by
  simp [apportion, county]
  omega

/-- 已确定名额后，分别核实法定原因及因果关系、人口变动程度。
第二个结果仅核依第一款重定后省级人大常委会向全国人大常委会备案的日数。 -/
@[legal_model] def redetermination :
    LegalModel (FactStatus → FactStatus → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 14 "2"
       "依照前款规定重新确定代表名额的，省、自治区、直辖市的人民代表大会常务委员会应当在三十日内将重新确定代表名额的情况报全国人民代表大会常务委员会备案。"
     supporting := [⟨.inEdition ⟨"cn_02_002", "2020-10-17"⟩ 14 "1"
       "地方各级人民代表大会的代表总名额经确定后，不再变动。如果由于行政区划变动或者由于重大工程建设等原因造成人口较大变动的，该级人民代表大会的代表总名额依照本法的规定重新确定。",
       .relatedProvision, "重定须有法定原因造成人口较大变动。"⟩]
     methods := [.literal, .systematic]
     conclusion := "两要件同时成立才触发重定。备案三十日含末日。"
     externalFacts := ["区划变动、重大工程建设等是否造成人口变动，是否较大，重定至备案依法计入日数。"]
     scopeNote := "不封闭原因范围。未证触发、尚未重定或日数未核，不判备案是否及时。" },
   fun cause substantial days =>
     let trigger := cause.and substantial
     (trigger, if trigger = .established then
       days.elim .undetermined (fun d => .ofBool (decide (d ≤ 30))) else .undetermined)⟩

/-- 重定只取决于两项事实。若首项误返 cause，原因成立但人口变动不大时就会误判为触发。 -/
theorem quota_redetermination_trigger (cause substantial : FactStatus) (days : Option Nat) :
    (redetermination.expected cause substantial days).1 = cause.and substantial := by
  rfl

example (days : Option Nat) :
    (redetermination.expected .established .undetermined days).1 = .undetermined := by
  rfl

theorem quota_refiling_window (c s d) :
    (redetermination.expected c s (some d)).2 = .established ↔
      c = .established ∧ s = .established ∧ d < 31 := by
  simp only [redetermination, Option.elim, FactStatus.and_eq_established_iff]
  split <;> simp [FactStatus.ofBool] <;> grind

theorem quota_refiling_pending (c s d) :
    (redetermination.expected c s d).2 = .undetermined ↔
      c ≠ .established ∨ s ≠ .established ∨ d = none := by
  cases d <;> simp only [redetermination, Option.elim, FactStatus.and_eq_established_iff] <;>
    split <;> simp [FactStatus.ofBool] <;> grind

/-- 同一分配方案中城乡每席人口的精确比例检验。零席不能作分母。 -/
@[legal_model] def equalWeight : LegalModel (Nat → Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 15 "1"
       "地方各级人民代表大会代表名额，由本级人民代表大会常务委员会或者本级选举委员会根据本行政区域所辖的下一级各行政区域或者各选区的人口数，按照每一代表所代表的城乡人口数相同的原则，以及保证各地区、各民族、各方面都有适当数量代表的要求进行分配。"
     methods := [.literal]
     conclusion := "人口数分别除以席数，正分母时交叉相乘检验相同，不截去余数。"
     scopeNote := "仅作城乡比例对照，不判定适当代表性、整数分配取舍或整体合法性。"
     externalFacts := ["依次为城镇人口、席数和农村人口、席数。"] },
   fun u a r b => if a = 0 ∨ b = 0 then .undetermined else .ofBool (decide (u*b = r*a))⟩

theorem urban_rural_denominators (u a r b) :
    (equalWeight.expected u a r b = .undetermined ↔ a = 0 ∨ b = 0) ∧
    (equalWeight.expected u a r b = .established ↔ 0 < a ∧ 0 < b ∧ u*b = r*a) := by
  simp [equalWeight, FactStatus.ofBool]
  grind

theorem urban_rural_one_person (p : Nat) :
    equalWeight.expected (2*p) 2 p 1 = .established ∧
    equalWeight.expected (2*p+1) 2 p 1 = .negated ∧
    equalWeight.expected (2*p+1) 2 (p+1) 1 = .negated := by
  simp [equalWeight, FactStatus.ofBool]
  grind

/-- 划分依据，限第25条第一款所列直接选举地区。 -/
@[legal_model, legal_non_action] inductive Basis where
  | residence | production | institution | work
  deriving DecidableEq, Repr

@[legal_model] def bases : LegalModel (List Basis) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 25 "1"
       "选区可以按居住状况划分，也可以按生产单位、事业单位、工作单位划分。"
     methods := [.literal]
     conclusion := "居住状况与三类单位分别是可选依据。"
     scopeNote := "不要求同时符合多种依据，不判具体单位的资格。" },
   [.residence, .production, .institution, .work]⟩

@[legal_model] def basisTerms : LegalModel.EnumerationMapping bases where
  entries := [("居住状况", [.residence]), ("生产单位", [.production]),
              ("事业单位", [.institution]), ("工作单位", [.work])]

/-- 单区席数与划分依据分别返回。未核依据时仍可指出席数越界。 -/
@[legal_model] def district : LegalModel (Option Basis → Nat → Bool × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 25 "2"
       "选区的大小，按照每一选区选一名至三名代表划分。"
     supporting := [⟨bases.reading.source, .relatedProvision, "核对同一选区划分依据。"⟩,
       ⟨.inEdition ⟨"cn_02_002", "2020-10-17"⟩ 25 "1"
       "不设区的市、市辖区、县、自治县、乡、民族乡、镇的人民代表大会的代表名额分配到选区，按选区进行选举。",
       .relatedProvision, "限定适用地区和分配单位。"⟩]
     methods := [.literal, .systematic]
     conclusion := "一至三含两端，按区核算。明列依据之一即可。"
     scopeNote := "限上述七类地区。无法归入明列依据时用空值，另核其他依据。" },
   fun basis n => (decide (1 ≤ n ∧ n ≤ 3),
     basis.elim .undetermined (fun b => .ofBool (bases.expected.contains b)))⟩

theorem constituency_alternatives (b n) :
    district.expected b n =
      (decide (n ≠ 0 ∧ n < 4), if b = none then .undetermined else .established) := by
  have h : (1 ≤ n ∧ n ≤ 3) = (n ≠ 0 ∧ n < 4) := by apply propext; omega
  simp only [district, h]
  cases b with
  | none => rfl
  | some x => cases x <;> rfl

/-- 比较同一行政区域两个选区。完全相等已足够，差距非零交由外部评价。 -/
@[legal_model] def approximate : LegalModel (Nat → Nat → Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 26 "1"
       "本行政区域内各选区每一代表所代表的人口数应当大体相等。"
     methods := [.literal]
     conclusion := "按每席人口比较，完全相等是充分条件。非零差距未核时不定性。"
     scopeNote := "仅核一对选区。复用比例算术，不套用城乡分配原则或自设容差。"
     externalFacts := ["两区各自人口与席数，以及差距非零时是否仍属大体相等。"] },
   fun u a r b assessment =>
     match equalWeight.expected u a r b with
     | .negated => assessment
     | other => other⟩

theorem district_weight_review (u a r b f) :
    approximate.expected u a r b f =
      if a = 0 ∨ b = 0 then .undetermined else if u*b = r*a then .established else f := by
  by_cases h : a = 0 ∨ b = 0 <;> by_cases k : u*b = r*a <;>
    simp [approximate, equalWeight, h, k, FactStatus.ofBool]

/-- 即使两区席数都合限，人口相同也不能据此断定每席人口大体相等。 -/
theorem district_equal_headcounts (p : Nat) (hp : 0 < p) (b : Basis) :
    district.expected (some b) 1 = (true, .established) ∧
    district.expected (some b) 3 = (true, .established) ∧
    approximate.expected p 1 p 3 .undetermined = .undetermined := by
  rw [constituency_alternatives, constituency_alternatives, district_weight_review]
  simp
  omega

/-- 本次选举前逐人逐区核实。新满十八及权利恢复均限上次登记后符合原文的选民。
迁入指登记后迁出原区且本区是新迁入区。除名事由查本次更新时的状态。 -/
@[legal_model] structure RollFacts where
  newlyAdult : FactStatus
  restored : FactStatus
  movedHere : FactStatus
  dead : FactStatus
  deprived : FactStatus

/-- 分别列出新增、迁入、除名依据，最后一项只判断能否据这些依据支持本区列入。
同时出现列入与除名依据时保留冲突，不推断事件先后或最终资格。 -/
@[legal_model] def rollUpdate :
    LegalModel (RollFacts → FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 27 "1"
       "选民登记按选区进行，经登记确认的选民资格长期有效。每次选举前对上次选民登记以后新满十八周岁的、被剥夺政治权利期满后恢复政治权利的选民，予以登记。对选民经登记后迁出原选区的，列入新迁入的选区的选民名单；对死亡的和依照法律被剥夺政治权利的人，从选民名单上除名。"
     methods := [.literal]
     conclusion := "两项新增事由择一，迁入另列。死亡或依法被剥夺政治权利各自触发除名核查。"
     scopeNote := "只查第一款更新。不因未见更新事由否定原登记，不处理第二款。"
     assumptions := ["列入需排除除名事由。缺证或相反依据并存时暂缓作肯定判断。"] },
   fun x =>
     let add := x.newlyAdult.or x.restored
     let remove := x.dead.or x.deprived
     let positive := add.or x.movedHere
     (add, x.movedHere, remove,
       if positive = .negated then .negated
       else if remove = .negated then positive else .undetermined)⟩

/-- 迁入状态单独保留。若第二项误返 add，仅迁入且其余事实均否时就会漏记迁入。 -/
theorem voter_roll_move_status (x : RollFacts) :
    (rollUpdate.expected x).2.1 = x.movedHere := by
  rfl

example (a r d p : FactStatus) :
    (rollUpdate.expected ⟨a, r, .undetermined, d, p⟩).2.1 = .undetermined := by
  rfl

theorem voter_roll_grounds (x : RollFacts) :
    ((rollUpdate.expected x).1 = .established ↔
      x.newlyAdult = .established ∨ x.restored = .established) ∧
    ((rollUpdate.expected x).2.2.1 = .established ↔
      x.dead = .established ∨ x.deprived = .established) := by
  rcases x with ⟨a,r,m,d,p⟩
  simp only [rollUpdate]
  constructor
  · cases a <;> cases r <;> decide
  · cases d <;> cases p <;> decide

theorem voter_roll_inclusion (x : RollFacts) :
    (rollUpdate.expected x).2.2.2 = .established ↔
      (x.newlyAdult = .established ∨ x.restored = .established ∨ x.movedHere = .established) ∧
      x.dead = .negated ∧ x.deprived = .negated := by
  rcases x with ⟨a,r,m,d,p⟩
  have pos : (a.or r).or m = .established ↔
      a = .established ∨ r = .established ∨ m = .established := by
    cases a <;> cases r <;> cases m <;> decide
  have neg : d.or p = .negated ↔ d = .negated ∧ p = .negated := by
    cases d <;> cases p <;> decide
  simp only [rollUpdate, ← pos, ← neg]
  grind

theorem voter_move_conflict (a r d p : FactStatus) (h : d ≠ .negated ∨ p ≠ .negated) :
    (rollUpdate.expected ⟨a,r,.established,d,p⟩).2.2.2 = .undetermined := by
  have pos : (a.or r).or .established = .established := by cases a <;> cases r <;> rfl
  have neg : d.or p ≠ .negated := by cases d <;> cases p <;> first | decide | simp_all
  simp [rollUpdate, pos, neg]

/-- 已起诉的名单异议案。沿用公布至起诉的三个日差，再加起诉至判决的日差。
保留申诉、处理、起诉三项判断，另核判决时点；是否受理和实际判决内容另核。 -/
@[legal_model] def voterJudgment :
    LegalModel (FactStatus → Bool → Int → Nat → Nat → Nat → FactStatus → Option Nat →
      (Bool × Bool × FactStatus) × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_002", "2020-10-17"⟩ 29 "1"
       "人民法院应在选举日以前作出判决。"
     supporting := [⟨Procedure.reviewTimes.reading.source, .relatedProvision, "接续申诉、处理、起诉的日程。"⟩]
     methods := [.literal, .systematic]
     conclusion := "选举日以前要求判决日严格早于选举日。起诉界日口径不改变该日序。"
     scopeNote := "只查先后顺序已核的事件。判决日差未核不推定逾期，不据起诉时点推定判决及时。"
     externalFacts := ["起诉界日是否计入、起日算法、公布提前日数、各段自然日差及申诉人是否不服。"] },
   fun i start lead a b w f delay =>
     let prior := Procedure.reviewTimes.expected i start lead a b w f
     (prior, delay.elim .undetermined (fun d => .ofBool (decide (lead - a - b - w > (d : Int)))))⟩

theorem voter_judgment_cutoff (i start lead a b w f d) :
    (voterJudgment.expected i start lead a b w f (some d)).2 = .established ↔
      (a : Int) + b + w + d + 1 ≤ lead := by
  simp [voterJudgment, FactStatus.ofBool]
  grind

theorem voter_judgment_missing (i start lead a b w f d) :
    (voterJudgment.expected i start lead a b w f d).2 = .undetermined ↔ d = none := by
  cases d <;> simp [voterJudgment, FactStatus.ofBool] <;> grind

/-- 恰提前五日起诉，起诉结果取决于界日读法。过四日判决仍在选举日前，过五日则否。 -/
theorem voter_suit_last_window (i start) (a b w : Nat) :
    let lead := 5 + (a : Int) + b + w
    (voterJudgment.expected i start lead a b w .established (some 4)).1.2.2 = i ∧
    (voterJudgment.expected i start lead a b w .established (some 4)).2 = .established ∧
    (voterJudgment.expected i start lead a b w .established (some 5)).2 = .negated := by
  have h : 5 + (a : Int) + b + w - a - b - w = 5 := by omega
  simp [voterJudgment, Procedure.suit_boundary, h, FactStatus.ofBool]

/-- 名单至少提前二十日公布，按不计起日的算法用满申诉与处理期间，
决定后再等七日起诉、四日后判决。最紧日程中，两个界日须分别判断。 -/
theorem voter_calendar_margin (pub suit : FactStatus) (extra : Nat) :
    let lead := 20 + (extra : Int)
    Procedure.publication.expected pub lead = (if extra = 0 then pub else .established) ∧
    voterJudgment.expected suit false lead 5 3 7 .established (some 4) =
      ((true, true, if extra = 0 then suit else .established), .established) ∧
    ((voterJudgment.expected suit false lead 5 3 7 .established (some 5)).2 =
      .established ↔ 0 < extra) := by
  simp [Procedure.publication, voterJudgment, Procedure.reviewTimes,
        FactStatus.established_and, FactStatus.ofBool]
  grind

-- 按法条顺序锁定每个模型的主引与辅引位置。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [province.reading, prefecture.reading, county.reading, township.reading, apportion.reading,
     redetermination.reading, equalWeight.reading, bases.reading, district.reading,
     approximate.reading, rollUpdate.reading, voterJudgment.reading].map
      (fun r => loc r.source :: r.supporting.map (fun s => loc s.source)) =
      [[(12,"1.1")], [(12,"1.2")], [(12,"1.3")], [(12,"1.4")],
       [(12,"2"), (12,"1.1"), (12,"1.2"), (12,"1.3"), (12,"1.4")],
       [(14,"2"), (14,"1")], [(15,"1")], [(25,"1")], [(25,"2"), (25,"1"), (25,"1")],
       [(26,"1")], [(27,"1")], [(29,"1"), (29,"1")]] := by rfl

end CnLaw.Semantics.Constitutional.Election.ApportionmentRegistration
