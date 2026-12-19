import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国现役军官法》任免、晋升与退役审批
2000-12-28 第二次修正。第12、17、18、20、21、22、48、49条（部分）。
https://tyjrt.jl.gov.cn/gk/zcfg2022/zh_415516/202207/t20220711_8506832.html
只核修正文本。改革期间调整适用、人员隶属及现行权限另核。
每次核一名军官。主体或归类不符、记录冲突未解用 none，单项事实未核用未定。
-/
namespace CnLaw.Semantics.Administrative.ActiveOfficers.Appointment
open CnLaw CnLaw.Organization

/-- 第12条按军官职务分组。旅职随括号对应等级，专业技术职务单列。 -/
@[legal_model, legal_non_action] inductive Grade where
  | upper | deputyDivision | regiment | senior | deputyRegiment | battalion | middle | lower | junior
  deriving DecidableEq, Repr

/-- 权限组指该分句所列首长范围，不判定组内某个人对特定单位的权限。 -/
@[legal_model, legal_non_action] inductive Office where
  | chair | regional | subregion | corps | independent | division
  deriving DecidableEq, Repr

@[legal_model] def top : LegalModel (List (Grade × Office)) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 12 "1.1"
        "（一）总参谋长、总政治部主任至正师职军官职务，由中央军事委员会主席任免；"
     methods := [.literal]
     conclusion := "总参谋长、总政治部主任至正师职归军委主席。"
     scopeNote := "只列本项配对，具体首长及单位任免权另核。" },
   [(.upper, .chair)]⟩

@[legal_model] def topTerms : LegalModel.EnumerationMapping top where
  entries := [
    ("总参谋长、总政治部主任至正师职军官职务，由中央军事委员会主席任免", [(.upper, .chair)])]

@[legal_model] def regional : LegalModel (List (Grade × Office)) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 12 "1.2"
        "（二）副师职（正旅职）、正团职（副旅职）军官职务和高级专业技术军官职务，由总参谋长、总政治部主任、总后勤部部长和政治委员、总装备部部长和政治委员、大军区及军兵种或者相当大军区级单位的正职首长任免，副大军区级单位的正团职（副旅职）军官职务由副大军区级单位的正职首长任免；"
     methods := [.literal]
     conclusion := "副师、正团及高级技术职务同组，副大军区级单位正团另列。"
     scopeNote := "只列本项配对，具体首长及单位任免权另核。" },
   [(.deputyDivision, .regional), (.regiment, .regional), (.senior, .regional), (.regiment, .subregion)]⟩

@[legal_model] def regionalTerms : LegalModel.EnumerationMapping regional where
  entries := [
    ("副师职（正旅职）、正团职（副旅职）军官职务和高级专业技术军官职务，由总参谋长、总政治部主任、总后勤部部长和政治委员、总装备部部长和政治委员、大军区及军兵种或者相当大军区级单位的正职首长任免", [(.deputyDivision, .regional), (.regiment, .regional), (.senior, .regional)]),
    ("副大军区级单位的正团职（副旅职）军官职务由副大军区级单位的正职首长任免", [(.regiment, .subregion)])]
  termsPresent := by decide +kernel
  distinctTerms := by decide +kernel

@[legal_model] def corps : LegalModel (List (Grade × Office)) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 12 "1.3"
        "（三）副团职、正营职军官职务和中级专业技术军官职务，由集团军或者其他有任免权的军级单位的正职首长任免，独立师的正营职军官职务由独立师的正职首长任免；"
     methods := [.literal]
     conclusion := "副团、正营及中级技术职务同组，独立师正营另列。"
     scopeNote := "只列本项配对，具体首长及单位任免权另核。" },
   [(.deputyRegiment, .corps), (.battalion, .corps), (.middle, .corps), (.battalion, .independent)]⟩

@[legal_model] def corpsTerms : LegalModel.EnumerationMapping corps where
  entries := [
    ("副团职、正营职军官职务和中级专业技术军官职务，由集团军或者其他有任免权的军级单位的正职首长任免", [(.deputyRegiment, .corps), (.battalion, .corps), (.middle, .corps)]),
    ("独立师的正营职军官职务由独立师的正职首长任免", [(.battalion, .independent)])]
  termsPresent := by decide +kernel
  distinctTerms := by decide +kernel

@[legal_model] def division : LegalModel (List (Grade × Office)) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 12 "1.4"
        "（四）副营职以下军官职务和初级专业技术军官职务，由师（旅）或者其他有任免权的师（旅）级单位的正职首长任免。"
     methods := [.literal]
     conclusion := "以下含副营，初级技术职务同组。"
     scopeNote := "只列本项配对，具体首长及单位任免权另核。" },
   [(.lower, .division), (.junior, .division)]⟩

@[legal_model] def divisionTerms : LegalModel.EnumerationMapping division where
  entries := [
    ("副营职以下军官职务和初级专业技术军官职务，由师（旅）或者其他有任免权的师（旅）级单位的正职首长任免", [(.lower, .division), (.junior, .division)])]
  termsPresent := by decide +kernel
  distinctTerms := by decide +kernel

@[legal_model] def authority : LegalModel (Option Grade → FactStatus → Option Office) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 12 "1"
        "军官职务的任免权限："
     methods := [.literal, .systematic]
     supporting := [
       ⟨top.reading.source, .relatedProvision, "联查第12条的权限分组。"⟩,
       ⟨regional.reading.source, .relatedProvision, "联查第12条的权限分组。"⟩,
       ⟨corps.reading.source, .relatedProvision, "联查第12条的权限分组。"⟩,
       ⟨division.reading.source, .relatedProvision, "联查第12条的权限分组。"⟩]
     conclusion := "正团查是否属副大军区级单位，正营查是否属独立师。特别分句优先，其余职务不查该事实。"
     scopeNote := "未核职务或关键隶属不选组。只判权限，不判程序。" },
   fun grade special =>
     let ordinary := top.expected ++ regional.expected ++ corps.expected ++ division.expected
     match grade with
     | none => none
     | some g =>
       match g, special with
       | .regiment, .established => regional.expected.reverse.lookup g
       | .battalion, .established => corps.expected.reverse.lookup g
       | .regiment, .undetermined | .battalion, .undetermined => none
       | _, _ => ordinary.lookup g⟩

theorem officer_ordinary_authority (g : Grade) :
    authority.expected (some g) .negated = some (match g with
      | .upper => .chair
      | .deputyDivision | .regiment | .senior => .regional
      | .deputyRegiment | .battalion | .middle => .corps
      | .lower | .junior => .division) := by
  cases g <;> rfl

theorem officer_special_authority (g : Grade) :
    authority.expected (some g) .established = match g with
      | .regiment => some .subregion
      | .battalion => some .independent
      | _ => authority.expected (some g) .negated := by
  cases g <;> rfl

/-- 最低任期按主官、机关和院校领导、机关和院校其他人员分类。末项须外部确认属于“等”。 -/
@[legal_model, legal_non_action] inductive Post where
  | platoon | company | battalion | regiment | divisionOrBrigade | corps
  | section | branch | department | bureau | minister | equivalent
  | staffOfficer | cadre | secretary | assistant | teacher | comparable
  deriving DecidableEq, Repr

@[legal_model] def chiefs : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 17 "1"
        "担任排、连、营、团、师（旅）、军级主官职务的军官，平时任职的最低年限分别为三年。"
     methods := [.literal]
     conclusion := "六类主官分别计算平时任期。"
     scopeNote := "师旅共用一个档次。" },
   [.platoon, .company, .battalion, .regiment, .divisionOrBrigade, .corps]⟩

@[legal_model] def chiefsTerms : LegalModel.EnumerationMapping chiefs where
  entries := [
    ("排", [.platoon]),
    ("连", [.company]),
    ("营", [.battalion]),
    ("团", [.regiment]),
    ("师（旅）", [.divisionOrBrigade]),
    ("军级", [.corps])]

@[legal_model] def leaders : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 18 "1"
        "机关和院校的股长、科长、处长、局长、部长及相当领导职务的军官，任职的最低年限参照本法第十七条的规定执行。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨chiefs.reading.source, .relatedProvision, "联查第17条的主官标准。"⟩]
     conclusion := "机关和院校领导参照主官最低任期。"
     scopeNote := "相当性另核。" },
   [.section, .branch, .department, .bureau, .minister, .equivalent]⟩

@[legal_model] def leadersTerms : LegalModel.EnumerationMapping leaders where
  entries := [
    ("股长", [.section]),
    ("科长", [.branch]),
    ("处长", [.department]),
    ("局长", [.bureau]),
    ("部长", [.minister]),
    ("相当领导职务", [.equivalent])]

@[legal_model] def staff : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 18 "2"
        "机关和院校的参谋、干事、秘书、助理员、教员等军官，每个职务等级任职的最低年限为三年。"
     methods := [.literal]
     conclusion := "机关和院校按每个职务等级计算。"
     scopeNote := "等字不自动纳入任何未列职务。" },
   [.staffOfficer, .cadre, .secretary, .assistant, .teacher, .comparable]⟩

@[legal_model] def staffTerms : LegalModel.EnumerationMapping staff where
  entries := [
    ("参谋", [.staffOfficer]),
    ("干事", [.cadre]),
    ("秘书", [.secretary]),
    ("助理员", [.assistant]),
    ("教员", [.teacher]),
    ("等", [.comparable])]

@[legal_model] def tenure : LegalModel (Option Post → Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 17 "1"
        "担任排、连、营、团、师（旅）、军级主官职务的军官，平时任职的最低年限分别为三年。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨leaders.reading.source, .relatedProvision, "联查第18条的领导职务。"⟩,
       ⟨staff.reading.source, .relatedProvision, "联查第18条的逐级年限。"⟩]
     conclusion := "主官及参照者按任职计，其他所列人员按本等级计。满含三整年。"
     scopeNote := "平时，分别输入依法核计的现职整年及本等级整年，未核或转由其他规定确定时未定。" },
   fun p current grade =>
     let years := p.bind fun post =>
       if staff.expected.contains post then grade
       else if (chiefs.expected ++ leaders.expected).contains post then current
       else none
     match years with
     | some n => if 3 ≤ n then .established else .negated
     | none => .undetermined⟩

/-- 现职与本等级可以从不同时间起算。只查条文指定的一列。 -/
theorem officer_tenure_iff (p : Post) (c g : Option Nat) :
    let years := match p with
      | .staffOfficer | .cadre | .secretary | .assistant | .teacher | .comparable => g
      | _ => c
    tenure.expected (some p) c g = .established ↔ ∃ n, years = some n ∧ 3 ≤ n := by
  cases p <;> cases c <;> cases g <;>
    simp [tenure, chiefs, leaders, staff] <;> grind only

theorem officer_tenure_edges (p : Post) :
    tenure.expected (some p) (some 2) (some 2) = .negated ∧
    tenure.expected (some p) (some 3) (some 3) = .established ∧
    tenure.expected (some p) (some 4) (some 4) = .established := by
  cases p <;> exact ⟨rfl, rfl, rfl⟩

theorem officer_tenure_missing (p : Post) (c g : Option Nat) :
    tenure.expected none c g = .undetermined ∧
    (tenure.expected (some p) c g = .undetermined ↔
      match p with
      | .staffOfficer | .cadre | .secretary | .assistant | .teacher | .comparable => g = none
      | _ => c = none) := by
  cases p <;> cases c <;> cases g <;>
    simp [tenure, chiefs, leaders, staff] <;> grind only

example :
    tenure.expected (some .teacher) (some 2) (some 3) = .established ∧
    tenure.expected (some .platoon) (some 2) (some 3) = .negated := ⟨rfl, rfl⟩

@[legal_model] def regular : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 20 "1"
        "军官任职满最低年限后，才能根据编制缺额和本人德才条件逐职晋升。"
     methods := [.literal]
     conclusion := "最低任期、编制缺额、本人德才三项合取。"
     scopeNote := "第一项可由任期模型提供，后两项由外部评定。只查通常逐职晋升条件。" },
   fun minimum vacancy merit => minimum.and (vacancy.and merit)⟩

@[legal_model] def exceptions : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 20 "2"
        "军官德才优秀、实绩显著、工作需要的，可以提前晋升；特别优秀的，可以越职晋升。"
     methods := [.literal]
     conclusion := "提前查德才优秀、实绩显著、工作需要。越职单查特别优秀。"
     scopeNote := "分别返回两项例外事由，不推定可同时提前和越职，也不推定豁免其他要求。" },
   fun excellent results need exceptional => (excellent.and (results.and need), exceptional)⟩

theorem officer_early_grounds (e r n x : FactStatus) :
    (exceptions.expected e r n x).1 = .established ↔
      e = .established ∧ r = .established ∧ n = .established := by
  simp only [exceptions, FactStatus.and_eq_established_iff]

/-- 越职事由只取特别优秀的认定状态，不据此判定晋升。 -/
theorem officer_skip_ground_exact (e r n x : FactStatus) :
    (exceptions.expected e r n x).2 = x := rfl

example : exceptions.expected .negated .negated .negated .negated =
    (.negated, .negated) := rfl

theorem officer_early_without_skip (p : Post) (v m : FactStatus) :
    regular.expected (tenure.expected (some p) (some 2) (some 2)) v m = .negated ∧
    exceptions.expected .established .established .established .negated =
      (.established, .negated) := by
  rw [(officer_tenure_edges p).1]
  exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Qualification where
  | experience | education | training | other
  deriving DecidableEq, Repr

@[legal_model] def qualifications : LegalModel (List Qualification) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 21 "1"
        "军官晋升职务，应当具备拟任职务所要求的任职经历、文化程度、院校培训等资格。"
     methods := [.literal]
     conclusion := "依拟任职务逐项核查，保留其他资格。"
     scopeNote := "每项是否符合由外部按具体规定核实。" },
   [.experience, .education, .training, .other]⟩

@[legal_model] def qualificationsTerms : LegalModel.EnumerationMapping qualifications where
  entries := [
    ("任职经历", [.experience]),
    ("文化程度", [.education]),
    ("院校培训", [.training]),
    ("等", [.other])]

@[legal_model] def qualified : LegalModel ((Qualification → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 21 "1"
        "军官晋升职务，应当具备拟任职务所要求的任职经历、文化程度、院校培训等资格。具体条件由中央军事委员会规定。"
     methods := [.literal]
     conclusion := "晋升资格未区分逐职、提前和越职。"
     scopeNote := "只判断共同资格。其他资格已核无额外要求时该项记成立。" },
   fun f => FactStatus.all (qualifications.expected.map f)⟩

theorem officer_qualification_iff (f : Qualification → FactStatus) :
    qualified.expected f = .established ↔
      f .experience = .established ∧ f .education = .established ∧
      f .training = .established ∧ f .other = .established := by
  simp [qualified, qualifications, FactStatus.all, FactStatus.and_eq_established_iff]

@[legal_model] def appointment : LegalModel (FactStatus → FactStatus → FactStatus → (Qualification → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 22 "1"
        "军官职务应当按照编制员额和编制职务等级任命。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨regular.reading.source, .relatedProvision, "联查第20条的逐职条件。"⟩,
       ⟨qualified.reading.source, .relatedProvision, "联查第21条的权限分组。"⟩]
     conclusion := "通常逐职晋升并任命需同时核对晋升条件、资格、员额和编制职务等级。"
     scopeNote := "仅查这三条的必要条件。缺额与拟任命方案是否符合员额分别核定。" },
   fun minimum vacancy merit f quota grade =>
     (regular.expected minimum vacancy merit).and
       ((qualified.expected f).and (quota.and grade))⟩

theorem officer_skip_qualification (e r n : FactStatus) (f : Qualification → FactStatus)
    (h : f .training = .negated) :
    (exceptions.expected e r n .established).2 = .established ∧
    qualified.expected f = .negated := by
  refine ⟨rfl, ?_⟩
  simp only [qualified, qualifications, List.map, FactStatus.all, h]
  cases f .experience <;> cases f .education <;> rfl

theorem officer_ordinary_appointment (t v m : FactStatus) (f : Qualification → FactStatus)
    (q g : FactStatus) :
    appointment.expected t v m f q g = .established ↔
      (t = .established ∧ v = .established ∧ m = .established) ∧
      (f .experience = .established ∧ f .education = .established ∧
       f .training = .established ∧ f .other = .established) ∧
      q = .established ∧ g = .established := by
  simp only [appointment, regular, FactStatus.and_eq_established_iff, officer_qualification_iff]

@[legal_model] def discharge : LegalModel (Option Grade → FactStatus → Option Office) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 48 "1"
        "军官退出现役的批准权限与军官职务的任免权限相同。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨authority.reading.source, .relatedProvision, "联查第12条的任免权限。"⟩]
     conclusion := "退役批准沿用任免权限，含两项特别分流。"
     scopeNote := "不移用任免程序，也不判断应否退役。" },
   authority.expected⟩

theorem officer_discharge_eq_authority (g : Option Grade) (s : FactStatus) :
    discharge.expected g s = authority.expected g s := rfl

-- 普通正师职属于正师职以上组，不能改派军级首长。
example : discharge.expected (some .upper) .negated = some .chair := rfl

theorem officer_discharge_special (s : FactStatus) :
    (discharge.expected (some .regiment) s, discharge.expected (some .battalion) s) =
      match s with
      | .established => (some .subregion, some .independent)
      | .negated => (some .regional, some .corps)
      | .undetermined => (none, none) := by
  cases s <;> rfl

theorem officer_authority_missing (g : Option Grade) (s : FactStatus) :
    discharge.expected g s = none ↔
      g = none ∨ (g = some .regiment ∨ g = some .battalion) ∧ s = .undetermined := by
  cases g with
  | none => simp [discharge, authority]
  | some p => cases p <;> cases s <;> decide

@[legal_model] def capacity : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 49 "5"
        "未达到服现役的最高年龄，基本丧失工作能力的军官，退出现役后作退休安置。"
     methods := [.literal]
     conclusion := "未到服役最高年龄且基本丧失工作能力，两者并存即有本款退休安置依据。"
     scopeNote := "限退出现役后。最高年龄另依服现役规则核定。" },
   fun below lost => below.and lost⟩

theorem officer_capacity_retirement (b l : FactStatus) :
    capacity.expected b l = .established ↔ b = .established ∧ l = .established :=
  FactStatus.and_eq_established_iff b l

@[legal_model] def threshold : LegalModel (Option Nat → Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 49 "6"
        "服现役满三十年以上或者服现役和参加工作满三十年以上，或者年满五十岁以上的军官"
     methods := [.literal]
     conclusion := "服役、服役与工作合计、年龄为择一条件。满和以上含本数。"
     scopeNote := "输入已核整年及周岁。合计少于服役年数视为记录冲突。" },
   fun service total age =>
     let test := fun (k : Nat) (x : Option Nat) => match x with
       | none => FactStatus.undetermined
       | some n => if k ≤ n then .established else .negated
     let result := (test 30 service).or ((test 30 total).or (test 50 age))
     match service, total with
     | some s, some t => if t < s then .undetermined else result
     | _, _ => result⟩

theorem officer_retirement_numbers (s t a : Nat) :
    threshold.expected (some s) (some t) (some a) =
      if t < s then .undetermined
      else if 30 ≤ s ∨ 30 ≤ t ∨ 50 ≤ a then .established else .negated := by
  simp only [threshold]
  repeat' first | rfl | omega | split

/-- 记录冲突优先。缺项按零比较仅用于查找已达标项，否定仍须三项齐全。 -/
theorem officer_retirement_threshold_status (s t a : Option Nat) :
    threshold.expected s t a =
      if (match s, t with
          | some i, some j => decide (j < i)
          | _, _ => false) then .undetermined
      else if 30 ≤ s.getD 0 ∨ 30 ≤ t.getD 0 ∨ 50 ≤ a.getD 0 then .established
      else if s = none ∨ t = none ∨ a = none then .undetermined
      else .negated := by
  cases s <;> cases t <;> cases a <;>
    simp only [threshold, Option.getD, decide_eq_true_eq,
      reduceCtorEq, or_false, false_or, true_or, ↓reduceIte] <;>
    repeat' first | rfl | omega | split

example : threshold.expected (some 30) none (some 50) = .established := rfl

theorem officer_retirement_edges (k : Nat) (h : k < 30) :
    threshold.expected (some k) (some 29) (some 49) = .negated ∧
    threshold.expected (some k) (some 30) (some 49) = .established ∧
    threshold.expected (some k) (some 31) (some 49) = .established ∧
    threshold.expected (some k) (some 29) (some 50) = .established ∧
    threshold.expected (some k) (some 29) (some 51) = .established := by
  simp only [officer_retirement_numbers]
  grind only

theorem officer_service_alone (s : Nat) :
    threshold.expected (some s) none none =
      if 30 ≤ s then .established else .undetermined := by
  change (if 30 ≤ s then FactStatus.established else .negated).or .undetermined = _
  split <;> rfl

theorem officer_partial_retirement (n : Nat) :
    threshold.expected none (some n) none =
      (if 30 ≤ n then .established else .undetermined) ∧
    threshold.expected none none (some n) =
      (if 50 ≤ n then .established else .undetermined) := by
  simp only [threshold]
  constructor <;> split <;> rfl

theorem officer_retirement_missing (s t a : Option Nat) :
    threshold.expected s t a = .negated ↔
      ∃ i j k, s = some i ∧ t = some j ∧ a = some k ∧ i ≤ j ∧ j < 30 ∧ k < 50 := by
  cases s <;> cases t <;> cases a <;>
    simp [threshold, FactStatus.or_eq_negated_iff] <;> grind only [FactStatus.or_eq_negated_iff]

@[legal_model, legal_non_action] inductive Band where
  | divisionUp | regiment
  deriving DecidableEq, Repr

@[legal_model] def bands : LegalModel (List Band) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 49 "6"
        "服现役满三十年以上或者服现役和参加工作满三十年以上，或者年满五十岁以上的军官，担任师级以上职务，本人提出申请，经组织批准的，退出现役后可以作退休安置；担任团级职务，不宜作转业或者其他安置的，可以由组织批准退出现役后作退休安置。"
     methods := [.literal]
     conclusion := "师级以上含师级，团级另列。"
     scopeNote := "仅区分第六款的职务。" },
   [.divisionUp, .regiment]⟩

@[legal_model] def bandsTerms : LegalModel.EnumerationMapping bands where
  entries := [
    ("师级以上职务", [.divisionUp]),
    ("团级职务", [.regiment])]

@[legal_model] def retirement : LegalModel (Bool → Option Band → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_014", "2000-12-28"⟩ 49 "6"
        "服现役满三十年以上或者服现役和参加工作满三十年以上，或者年满五十岁以上的军官，担任师级以上职务，本人提出申请，经组织批准的，退出现役后可以作退休安置；担任团级职务，不宜作转业或者其他安置的，可以由组织批准退出现役后作退休安置。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨threshold.reading.source, .relatedProvision, "联查第49条的年龄或年限。"⟩,
       ⟨bands.reading.source, .relatedProvision, "联查第49条的职务范围。"⟩]
     conclusion := "师级以上查数值、申请及批准。团级查不宜转业或其他安置及批准。句首数值是否统领分号后由读法指定。"
     scopeNote := "只核退役后本款获批退休路径。真表示共用数值条件，假表示仅前段适用。不排除其他款。" },
   fun shared post numeric applied unsuitable approved =>
     match post with
     | none => .undetermined
     | some .divisionUp => numeric.and (applied.and approved)
     | some .regiment =>
       (if shared then numeric else FactStatus.established).and (unsuitable.and approved)⟩

theorem officer_division_retirement (r : Bool) (n a u p : FactStatus) :
    retirement.expected r (some .divisionUp) n a u p = .established ↔
      n = .established ∧ a = .established ∧ p = .established := by
  simp only [retirement, FactStatus.and_eq_established_iff]

theorem officer_regiment_retirement (r : Bool) (n a u p : FactStatus) :
    retirement.expected r (some .regiment) n a u p = .established ↔
      (r = true → n = .established) ∧ u = .established ∧ p = .established := by
  cases r <;> simp [retirement, FactStatus.and_eq_established_iff]

theorem officer_regiment_readings (a : FactStatus) (k : Nat) (h : k < 30) :
    let n := threshold.expected (some k) (some 29) (some 49)
    retirement.expected true (some .regiment) n a .established .established = .negated ∧
    retirement.expected false (some .regiment) n a .established .established = .established := by
  dsimp only
  rw [(officer_retirement_edges k h).1]
  exact ⟨rfl, rfl⟩

theorem officer_retirement_no_post (r : Bool) (n a u p : FactStatus) :
    retirement.expected r none n a u p = .undetermined := rfl

-- 依原文顺序固定主引和各自的支持条款。
example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [(authority.reading.source, authority.reading.supporting),
     (top.reading.source, top.reading.supporting),
     (regional.reading.source, regional.reading.supporting),
     (corps.reading.source, corps.reading.supporting),
     (division.reading.source, division.reading.supporting),
     (chiefs.reading.source, chiefs.reading.supporting),
     (tenure.reading.source, tenure.reading.supporting),
     (leaders.reading.source, leaders.reading.supporting),
     (staff.reading.source, staff.reading.supporting),
     (regular.reading.source, regular.reading.supporting),
     (exceptions.reading.source, exceptions.reading.supporting),
     (qualifications.reading.source, qualifications.reading.supporting),
     (qualified.reading.source, qualified.reading.supporting),
     (appointment.reading.source, appointment.reading.supporting),
     (discharge.reading.source, discharge.reading.supporting),
     (capacity.reading.source, capacity.reading.supporting),
     (threshold.reading.source, threshold.reading.supporting),
     (bands.reading.source, bands.reading.supporting),
     (retirement.reading.source, retirement.reading.supporting)].map
      (fun (src, supports) => (loc src, supports.map (fun x => loc x.source))) =
      [((12, "1"), [(12, "1.1"), (12, "1.2"), (12, "1.3"), (12, "1.4")]),
       ((12, "1.1"), []),
       ((12, "1.2"), []),
       ((12, "1.3"), []),
       ((12, "1.4"), []),
       ((17, "1"), []),
       ((17, "1"), [(18, "1"), (18, "2")]),
       ((18, "1"), [(17, "1")]),
       ((18, "2"), []),
       ((20, "1"), []),
       ((20, "2"), []),
       ((21, "1"), []),
       ((21, "1"), []),
       ((22, "1"), [(20, "1"), (21, "1")]),
       ((48, "1"), [(12, "1")]),
       ((49, "5"), []),
       ((49, "6"), []),
       ((49, "6"), []),
       ((49, "6"), [(49, "6"), (49, "6")])] := rfl

end CnLaw.Semantics.Administrative.ActiveOfficers.Appointment
