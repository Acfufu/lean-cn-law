import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国全国人民代表大会议事规则》第55至58条
1989-04-04 通过，2021-03-11 修正，修正决定自 2021-03-12 施行。
全国人大常委会公报 2021 年第 3 号第 397 页
https://wb.flk.npc.gov.cn/flfg/PDF/6c66e14c2746400999c77f801eccf56f.pdf
-/

namespace CnLaw.Semantics.Constitutional.AssemblyProcedure.FloorSpeeches
open CnLaw CnLaw.Organization

/-- 按保护客体分类。 -/
@[legal_model, legal_non_action] inductive Matter where
  | speech | vote
  deriving DecidableEq

@[legal_model] def immunity : LegalModel (List Matter) :=
  LegalModel.literal (.inEdition ⟨"cn_02_014", "2021-03-11"⟩ (.ordinary 55) "1"
    "全国人民代表大会代表在全国人民代表大会各种会议上的发言和表决，不受法律追究。")
    "代表在全国人大各种会议上的发言和表决都受保护。" "限该条不受法律追究的客体。" [.speech, .vote]

@[legal_model] def immunityMap := immunity.mapSingleExplicit
  "全国人民代表大会代表在全国人民代表大会各种会议上的发言和表决，不受法律追究。" [.speech, .vote]

@[norm_projection] def immunityProjection :=
  immunityMap.statement .exemption "全国人民代表大会代表"
    (decode := immunityMap.decodeExact "发言和表决不受法律追究"
      "全国人民代表大会代表在全国人民代表大会各种会议上的发言和表决，不受法律追究。")
    (prerequisites := ["在全国人民代表大会各种会议上"])

@[legal_model] def relevance : LegalModel (List Matter) :=
  LegalModel.literal (.inEdition ⟨"cn_02_014", "2021-03-11"⟩ (.ordinary 56) "1"
    "代表在全国人民代表大会各种会议上发言，应当围绕会议确定的议题进行。")
    "发言负有围绕会议确定议题的义务。" "本条不对表决设置发言义务。" [.speech]

@[legal_model] def relevanceMap := relevance.mapSingleExplicit
  "代表在全国人民代表大会各种会议上发言，应当围绕会议确定的议题进行。" [.speech]

@[norm_projection] def relevanceProjection :=
  relevanceMap.statement .duty "代表"
    (decode := relevanceMap.decodeExact "围绕会议确定的议题进行发言"
      "代表在全国人民代表大会各种会议上发言，应当围绕会议确定的议题进行。")
    (prerequisites := ["在全国人民代表大会各种会议上发言"])

/-- 分别输出第55条保护范围与第56条偏题状态。 -/
@[legal_model] def protection :
    LegalModel (Matter → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  LegalModel.literal immunity.reading.source
    "偏题可与法定保护并存。表决不按偏题发言处理。"
    "否定仅指该条未覆盖，不判断其他责任。代表身份、会议属性、是否围绕议题由外部核定。"
    (fun m deputy meeting relevant =>
      let scope := deputy.and meeting
      (scope.and (.ofBool (immunity.expected.contains m)),
       (scope.and (.ofBool (relevance.expected.contains m))).and relevant.not))
    (supporting := [.related relevance.reading.source "核对议题义务的对象。"])

theorem protection_scope (m : Matter) (d c r : FactStatus) :
    (protection.expected m d c r).1 = d.and c := by
  cases m <;> cases d <;> cases c <;> rfl

theorem protected_despite_departure (r : FactStatus) :
    protection.expected .speech .established .established r = (.established, r.not) ∧
    protection.expected .vote .established .established r = (.established, .negated) := by
  cases r <;> decide

/-- 偏题状态独立于保护输出。已知是表决时，无须查明议题关联。 -/
theorem departure_status (m : Matter) (d c r : FactStatus) :
    (protection.expected m d c r).2 =
      if m = .speech then (d.and c).and r.not else .negated := by
  cases m <;> cases d <;> cases c <;> cases r <;> decide

theorem departure_iff (m : Matter) (d c r : FactStatus) :
    (protection.expected m d c r).2 = .established ↔
      m = .speech ∧ d = .established ∧ c = .established ∧ r = .negated := by
  cases m <;> cases d <;> cases c <;> cases r <;> decide

/-- 用既往发言次数作零起算的下标，值为本次上限秒数。 -/
@[legal_model] def plenarySeconds : LegalModel (List Nat) :=
  LegalModel.literal (.inEdition ⟨"cn_02_014", "2021-03-11"⟩ (.ordinary 57) "1"
    "代表在大会全体会议上发言的，每人可以发言两次，第一次不超过十分钟，第二次不超过五分钟。")
    "全体会议每人两次，上限依次为十分钟、五分钟。" "只计本人的既往发言，不按议题重置。" [600, 300]

@[legal_model] def plenaryMap := plenarySeconds.mapSingleExplicit
  "代表在大会全体会议上发言的，每人可以发言两次，第一次不超过十分钟，第二次不超过五分钟。" [600, 300]

@[norm_projection] def plenaryProjection :=
  plenaryMap.statement .permission "代表"
    (decode := plenaryMap.decodeExact "在大会全体会议上发言两次，第一次不超过十分钟，第二次不超过五分钟"
      "代表在大会全体会议上发言的，每人可以发言两次，第一次不超过十分钟，第二次不超过五分钟。")
    (prerequisites := ["在大会全体会议上发言"])
    (quantityConstraint := some "两次；第一次不超过十分钟，第二次不超过五分钟")
    (variants := [(fun text => text.replace "两次" "三次", none)])

@[legal_model, legal_non_action] inductive Requirement where
  | priorRegistration | chairOrder | chairConsent
  deriving DecidableEq

/-- 抽取事项只列通常程序。保留整款引文，临时许可另核。 -/
@[legal_model] def regular : LegalModel (List Requirement) :=
  LegalModel.literal (.inEdition ⟨"cn_02_014", "2021-03-11"⟩ (.ordinary 57) "2"
    "要求在大会全体会议上发言的，应当在会前向秘书处报名，由大会执行主席安排发言顺序；在大会全体会议上临时要求发言的，经大会执行主席许可，始得发言。")
    "通常请求须在会前向秘书处报名，由大会执行主席安排顺序。"
    "只列分号前的程序要素，分号后另设临时请求路径。" [.priorRegistration, .chairOrder]

@[legal_model] def regularMap := regular.mapSingleExplicit
  "要求在大会全体会议上发言的，应当在会前向秘书处报名，由大会执行主席安排发言顺序；在大会全体会议上临时要求发言的，经大会执行主席许可，始得发言。"
  [.priorRegistration, .chairOrder]

@[norm_projection] def regularProjection :=
  regularMap.statement .procedure "要求发言的代表"
    (decode := regularMap.decodeExact "会前向秘书处报名，由大会执行主席安排发言顺序"
      "要求在大会全体会议上发言的，应当在会前向秘书处报名，由大会执行主席安排发言顺序；在大会全体会议上临时要求发言的，经大会执行主席许可，始得发言。")
    (prerequisites := ["要求在大会全体会议上发言"]) (proceduralTiming := some "会前")
    (wrongActors := ["大会执行主席"])

@[legal_model] def impromptu : LegalModel (List Requirement) :=
  LegalModel.literal (.inEdition ⟨"cn_02_014", "2021-03-11"⟩ (.ordinary 57) "2"
    "在大会全体会议上临时要求发言的，经大会执行主席许可，始得发言。")
    "会中临时请求须获大会执行主席许可。" "本项许可不改变次数或时限。" [.chairConsent]

@[legal_model] def impromptuMap := impromptu.mapSingleExplicit
  "在大会全体会议上临时要求发言的，经大会执行主席许可，始得发言。" [.chairConsent]

/-- 对已确定的请求类别核对程序。事实函数分别提供报名、安排顺序和许可情况。 -/
@[legal_model] def plenary :
    LegalModel (Bool → (Requirement → FactStatus) → Nat → Nat → FactStatus) :=
  LegalModel.literal regular.reading.source
    "会前与临时两条路径各核其程序，任一路径仍受两次及各次时限约束。"
    "限大会全体会议代表。输入为是否临时、各程序事实、本人此前次数和本次秒数。只核程序与时限是否符合。"
    (fun temporary evidence prior seconds =>
      match plenarySeconds.expected[prior]? with
      | none => .negated
      | some cap => if seconds ≤ cap then
          FactStatus.all ((if temporary then impromptu.expected else regular.expected).map evidence)
        else .negated)
    (supporting := [.related plenarySeconds.reading.source "次数及时间。", .related impromptu.reading.source "临时许可。"])

/-- 已知请求类别时，超限直接排除，否则只考察对应的程序事实。 -/
theorem plenary_status (t : Bool) (e : Requirement → FactStatus) (n s : Nat) :
    plenary.expected t e n s =
      if (n = 0 ∧ s ≤ 600) ∨ (n = 1 ∧ s ≤ 300) then
        if t then e .chairConsent else (e .priorRegistration).and (e .chairOrder)
      else .negated := by
  match n with
  | 0 | 1 | _+2 =>
    cases t <;> simp [plenary, plenarySeconds, regular, impromptu, LegalModel.literal,
      FactStatus.all, FactStatus.and_established]

theorem plenary_iff (t : Bool) (e : Requirement → FactStatus) (n s : Nat) :
    plenary.expected t e n s = .established ↔
      ((n = 0 ∧ s ≤ 600) ∨ (n = 1 ∧ s ≤ 300)) ∧
      (if t then e .chairConsent = .established else
        e .priorRegistration = .established ∧ e .chairOrder = .established) := by
  rw [plenary_status]
  have both (a b : FactStatus) : a.and b = .established ↔
      a = .established ∧ b = .established := by cases a <;> cases b <;> decide
  by_cases ok : (n = 0 ∧ s ≤ 600) ∨ (n = 1 ∧ s ≤ 300) <;> cases t <;> simp [ok, both]

theorem temporary_second (e : Requirement → FactStatus) (s : Nat) :
    plenary.expected true e 1 s = if s ≤ 300 then e .chairConsent else .negated := by
  simp [plenary_status]

@[legal_model, legal_non_action] inductive Capacity where
  | member | delegationHead | chosenDeputy
  deriving DecidableEq

@[legal_model] def presidiumSeconds : LegalModel (List Nat) :=
  LegalModel.literal (.inEdition ⟨"cn_02_014", "2021-03-11"⟩ (.ordinary 58) "1"
    "主席团成员和代表团团长或者代表团推选的代表在主席团每次会议上发言的，每人可以就同一议题发言两次，第一次不超过十五分钟，第二次不超过十分钟。")
    "按每人每次会议同一议题计两次，普通上限依次为十五分钟、十分钟。"
    "下标为同一议题已有次数，值为秒数。" [900, 600]

@[legal_model] def presidiumMap := presidiumSeconds.mapSingleExplicit
  "主席团成员和代表团团长或者代表团推选的代表在主席团每次会议上发言的，每人可以就同一议题发言两次，第一次不超过十五分钟，第二次不超过十分钟。"
  [900, 600]

@[norm_projection] def presidiumProjection :=
  presidiumMap.statement .permission "主席团成员和代表团团长或者代表团推选的代表"
    (decode := presidiumMap.decodeExact "在主席团每次会议上就同一议题发言两次，第一次不超过十五分钟，第二次不超过十分钟"
      "主席团成员和代表团团长或者代表团推选的代表在主席团每次会议上发言的，每人可以就同一议题发言两次，第一次不超过十五分钟，第二次不超过十分钟。")
    (prerequisites := ["在主席团会议上发言"])
    (quantityConstraint := some "两次；第一次不超过十五分钟，第二次不超过十分钟")
    (variants := [(fun text => text.replace "同一议题" "全部议题", none)])

@[legal_model] def speakers : LegalModel (List Capacity) :=
  LegalModel.literal presidiumSeconds.reading.source "主席团会议有三类列明身份。"
    "身份兼具时不累加次数。" [.member, .delegationHead, .chosenDeputy]

@[legal_model] def speakerMap : LegalModel.EnumerationMapping speakers where
  entries := [("主席团成员", [.member]), ("代表团团长", [.delegationHead]),
    ("代表团推选的代表", [.chosenDeputy])]

@[legal_model, legal_non_action] inductive ExtensionCondition where
  | presiderPermission | appropriateDuration
  deriving DecidableEq

@[legal_model] def extension : LegalModel (List ExtensionCondition) :=
  LegalModel.literal (.inEdition ⟨"cn_02_014", "2021-03-11"⟩ (.ordinary 58) "1"
    "经会议主持人许可，发言时间可以适当延长。")
    "超过普通时限须核主持人许可和具体延长幅度是否适当。"
    "不自定适当秒数，不从许可推出当然延长。" [.presiderPermission, .appropriateDuration]

@[legal_model] def extensionMap := extension.mapSingleExplicit
  "经会议主持人许可，发言时间可以适当延长。" [.presiderPermission, .appropriateDuration]

@[norm_projection] def extensionProjection :=
  extensionMap.statement .permission "会议主持人"
    (decode := extensionMap.decodeExact "适当延长发言时间" "经会议主持人许可，发言时间可以适当延长。")
    (prerequisites := ["经会议主持人许可"])
    (wrongActors := ["代表团团长"])

/-- 历史记录限本次主席团会议中该人的发言，逐次提供已核定的议题标识。 -/
@[legal_model] def presidium :
    LegalModel ((Capacity → FactStatus) → List Nat → Nat → Nat →
      (ExtensionCondition → FactStatus) → FactStatus) :=
  LegalModel.literal presidiumSeconds.reading.source
    "按同一议题出现次数取本次上限。超时才核延长条件，次数用尽时许可不能增加次数。"
    "只核第58条范围内的发言。议题同一性、身份、许可是否覆盖本次时长及适当性均由外部核定。"
    (fun roles history topic seconds extra =>
      match presidiumSeconds.expected[history.count topic]? with
      | none => .negated
      | some cap =>
        let eligible := FactStatus.any (speakers.expected.map roles)
        if seconds ≤ cap then eligible
        else eligible.and (FactStatus.all (extension.expected.map extra)))
    (supporting := [.related extension.reading.source "仅许可适当延长时间。"])

/-- 对任意发言记录，换议题不消耗当前议题的名额。 -/
theorem other_topic (r : Capacity → FactStatus) (h : List Nat) (q q' s : Nat)
    (e : ExtensionCondition → FactStatus) (hne : q' ≠ q) :
    presidium.expected r (q' :: h) q s e = presidium.expected r h q s e := by
  simp [presidium, LegalModel.literal, hne]

theorem no_third_turn (r : Capacity → FactStatus) (h : List Nat) (q s : Nat)
    (e : ExtensionCondition → FactStatus) (used : 2 ≤ h.count q) :
    presidium.expected r h q s e = .negated := by
  have exhausted : presidiumSeconds.expected[h.count q]? = none :=
    List.getElem?_eq_none (by simpa [presidiumSeconds, LegalModel.literal] using used)
  simp [presidium, LegalModel.literal, exhausted]

/-- 每人按同题次数判定。三类身份取析取，超出通常时限还需两项延长条件。 -/
theorem presidium_status (r : Capacity → FactStatus) (h : List Nat) (q s : Nat)
    (e : ExtensionCondition → FactStatus) :
    presidium.expected r h q s e =
      let eligible := (r .member).or ((r .delegationHead).or (r .chosenDeputy))
      if h.count q < 2 then
        if s ≤ (if h.count q = 0 then 900 else 600) then eligible
        else eligible.and ((e .presiderPermission).and (e .appropriateDuration))
      else .negated := by
  simp only [presidium, LegalModel.literal]
  generalize h.count q = n
  match n with
  | 0 | 1 | _+2 =>
    simp [presidiumSeconds, speakers, extension, LegalModel.literal, FactStatus.any,
      FactStatus.all, FactStatus.or_negated, FactStatus.and_established]
    all_goals intro impossible <;> omega

theorem presidium_iff (r : Capacity → FactStatus) (h : List Nat) (q s : Nat)
    (e : ExtensionCondition → FactStatus) :
    presidium.expected r h q s e = .established ↔
      (r .member = .established ∨ r .delegationHead = .established ∨ r .chosenDeputy = .established) ∧
      h.count q < 2 ∧
      (s ≤ (if h.count q = 0 then 900 else 600) ∨
        (e .presiderPermission = .established ∧ e .appropriateDuration = .established)) := by
  rw [presidium_status]
  have roles (a b c : FactStatus) : a.or (b.or c) = .established ↔
      a = .established ∨ b = .established ∨ c = .established := by
    cases a <;> cases b <;> cases c <;> decide
  have extra (a b : FactStatus) : a.and b = .established ↔
      a = .established ∧ b = .established := by cases a <;> cases b <;> decide
  by_cases turns : h.count q < 2 <;>
    by_cases time : s ≤ (if h.count q = 0 then 900 else 600) <;> simp [turns, time, roles, extra]

/-- 不知道延长是否适当时，即使主持人已许可也不能确定超时合规。 -/
theorem pending_extension (q s : Nat) (hs : 600 < s) :
    presidium.expected (fun _ => .established) [q] q s
      (fun c => if c = .presiderPermission then .established else .undetermined) = .undetermined := by
  simp [presidium, presidiumSeconds, speakers, extension, LegalModel.literal, Nat.not_le.mpr hs]
  rfl

example : protection.expected .speech .undetermined .established .negated =
    (.undetermined, .undetermined) := by decide

example :
    let e : Requirement → FactStatus := fun c => if c = .chairConsent then .negated else .established
    plenary.expected false e 0 600 = .established ∧
    plenary.expected true e 0 600 = .negated ∧
    plenary.expected false e 0 601 = .negated ∧
    plenary.expected true (fun _ => .established) 1 300 = .established ∧
    plenary.expected true (fun _ => .established) 1 301 = .negated ∧
    plenary.expected true (fun _ => .undetermined) 1 300 = .undetermined ∧
    plenary.expected true (fun _ => .established) 2 1 = .negated := by decide

example :
    let r : Capacity → FactStatus := fun c => if c = .chosenDeputy then .established else .negated
    presidium.expected r [7,7] 8 900 (fun _ => .negated) = .established ∧
    presidium.expected r [7,7] 8 901 (fun _ => .negated) = .negated ∧
    presidium.expected r [7,8] 7 600 (fun _ => .undetermined) = .established ∧
    presidium.expected r [7,8] 7 601
      (fun c => if c = .presiderPermission then .negated else .undetermined) = .negated ∧
    presidium.expected r [7,8] 7 601
      (fun c => if c = .presiderPermission then .undetermined else .established) = .undetermined ∧
    presidium.expected r [7,8] 7 601
      (fun c => if c = .presiderPermission then .established else .undetermined) = .undetermined ∧
    presidium.expected r [7,8] 7 601
      (fun c => if c = .presiderPermission then .established else .negated) = .negated ∧
    presidium.expected r [7,8] 7 601 (fun _ => .established) = .established ∧
    presidium.expected r [7,8,7] 7 1 (fun _ => .established) = .negated ∧
    presidium.expected (fun _ => .undetermined) [] 7 900 (fun _ => .negated) = .undetermined := by decide


/-- 请求类别待核时，分别沿两条路径核算。只在两者结论相同时采纳共同结论。 -/
@[legal_model] def requestReview :
    LegalModel (FactStatus → (Requirement → FactStatus) → Nat → Nat → FactStatus) :=
  LegalModel.literal regular.reading.source
    "临时与否未定且两条路径结论不同，保留未定。次数或时长已超限时两条路径都不合要求。"
    "第一项为是否在会上临时要求发言。程序事实按各路径分别提供。"
    (fun temporary evidence prior seconds =>
      let checkRoute := fun t => plenary.expected t evidence prior seconds
      match temporary with
      | .established => checkRoute true
      | .negated => checkRoute false
      | .undetermined => if checkRoute true = checkRoute false then checkRoute true else .undetermined)
    (supporting := [.related plenarySeconds.reading.source "共同次数和时限。"])

/-- 从原始程序事实核对最终结论，包括类别待核时两条路径一致否定的情形。 -/
theorem request_status (t : FactStatus) (e : Requirement → FactStatus) (n s : Nat) :
    requestReview.expected t e n s =
      if (n = 0 ∧ s ≤ 600) ∨ (n = 1 ∧ s ≤ 300) then
        let a := e .chairConsent
        let b := (e .priorRegistration).and (e .chairOrder)
        match t with
        | .established => a
        | .negated => b
        | .undetermined => if a = b then a else .undetermined
      else .negated := by
  simp only [requestReview, LegalModel.literal, plenary_status]
  by_cases ok : (n = 0 ∧ s ≤ 600) ∨ (n = 1 ∧ s ≤ 300) <;> cases t <;> simp [ok]

theorem pending_request_iff (e : Requirement → FactStatus) (n s : Nat) :
    requestReview.expected .undetermined e n s = .established ↔
      ((n = 0 ∧ s ≤ 600) ∨ (n = 1 ∧ s ≤ 300)) ∧
      e .chairConsent = .established ∧ e .priorRegistration = .established ∧
      e .chairOrder = .established := by
  have same (a b : FactStatus) :
      (if a = b then a else FactStatus.undetermined) = .established ↔
        a = .established ∧ b = .established := by cases a <;> cases b <;> decide
  simp only [requestReview, LegalModel.literal, same, plenary_iff]
  simp [and_assoc, and_left_comm, and_comm]

example :
    let e : Requirement → FactStatus := fun c => if c = .chairConsent then .negated else .established
    requestReview.expected .established e 0 600 = .negated ∧
    requestReview.expected .negated e 0 600 = .established ∧
    requestReview.expected .undetermined e 0 600 = .undetermined ∧
    requestReview.expected .undetermined e 0 601 = .negated ∧
    requestReview.expected .undetermined (fun _ => .established) 1 300 = .established := by decide

example :
    let e : Requirement → FactStatus :=
      fun c => if c = .chairConsent then .established else .negated
    requestReview.expected .established e 1 300 = .established ∧
    requestReview.expected .negated e 1 300 = .negated ∧
    requestReview.expected .undetermined e 1 300 = .undetermined ∧
    requestReview.expected .undetermined e 1 301 = .negated := by decide

end CnLaw.Semantics.Constitutional.AssemblyProcedure.FloorSpeeches
