import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国铁路法》道口、线路与人员安全
2015-04-24 第二次修正并施行。第40、47条核道口，第43、53条核治安，
第46条核工程，第48条核危险品，第52条核放牧。
https://source.nra.gov.cn/xxgk/gkml/ztjg/gfzd/fl/202111/t20211111_261214.shtml

每次核同一地点、活动或事件。未查明或相互冲突的单项证据输入未定。
否定只针对所问条件，不裁断许可、免责或处罚。主管机关的实际身份另核。
-/

namespace CnLaw.Semantics.Economic.Railway.SafetyProtection
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open FactStatus

/-! ## 第40、47条　设置条件、擅铺和防护分开判断 -/

/-- 平交道口与人行过道。 -/
@[legal_model, legal_non_action] inductive Crossing where
  | level | pedestrian
  deriving DecidableEq

@[legal_model] def crossings : LegalModel (List Crossing) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 40 "1"
       "铁路与道路交叉处，应当优先考虑设置立体交叉；未设立体交叉的，可以根据国家有关规定设置平交道口或者人行过道。"
     methods := [.literal]
     conclusion := "没有设置立体交叉时，两类平面通行设施均须按国家有关规定设置。"
     scopeNote := "只列铁路与道路交叉处的备选设施，优先考虑不等于必须建成立交。" },
   [.level, .pedestrian]⟩

@[legal_model] def crossingTerms : LegalModel.EnumerationMapping crossings :=
  { entries := [("平交道口", [.level]), ("人行过道", [.pedestrian])] }

/-- 先查平面设置路径，再查城市规划区内的共同决定是否必要。 -/
@[legal_model] def siting :
    LegalModel (Option Crossing → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 40 "1"
       "铁路与道路交叉处，应当优先考虑设置立体交叉；未设立体交叉的，可以根据国家有关规定设置平交道口或者人行过道。在城市规划区内设置平交道口或者人行过道，由铁路运输企业或者建有专用铁路、铁路专用线的企业或者其他单位和城市规划主管部门共同决定。"
     methods := [.literal]
     conclusion := "第一项核未设立交且符合国家规定，第二项核位于城市规划区但缺少共同决定。"
     scopeNote := "只核拟设设施。不以任一项代替全部设置条件，也不判断拆除。"
     externalFacts := ["设施种类、已有立交、符合国家有关规定、位于城市规划区、适格铁路一方与城市规划主管部门共同决定。"] },
   fun k grade rules urban joint =>
     if k.any (crossings.expected.contains ·) then (grade.not.and rules, urban.and joint.not)
     else (.undetermined, .undetermined)⟩

theorem rail_siting_split (k : Crossing) (g r u j : FactStatus) :
    ((siting.expected (some k) g r u j).1 = .established ↔ g = .negated ∧ r = .established) ∧
    ((siting.expected (some k) g r u j).2 = .established ↔ u = .established ∧ j = .negated) := by
  have h : siting.expected (some k) g r u j = (g.not.and r, u.and j.not) := by cases k <;> rfl
  rw [h]
  constructor
  · change g.not.and r = .established ↔ _
    cases g <;> cases r <;> decide
  · change u.and j.not = .established ↔ _
    cases u <;> cases j <;> decide

theorem rail_siting_unclassified (g r u j : FactStatus) :
    siting.expected none g r u j = (.undetermined, .undetermined) := rfl

@[legal_model] def laidKinds : LegalModel (List Crossing) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 47 "1"
       "禁止擅自在铁路线路上铺设平交道口和人行过道。"
     methods := [.literal]
     conclusion := "两类设施均受擅铺禁令约束。"
     scopeNote := "限铁路线路上铺设。" },
   [.level, .pedestrian]⟩

@[legal_model] def laidTerms : LegalModel.EnumerationMapping laidKinds :=
  { entries := [("平交道口", [.level]), ("人行过道", [.pedestrian])] }

@[legal_model] def unauthorized : LegalModel (Crossing → FactStatus → FactStatus → FactStatus) :=
  ⟨{ laidKinds.reading with
     conclusion := "须有线路上实际铺设行为，且属擅自铺设。"
     scopeNote := "不从设施防护情况推定授权。"
     externalFacts := ["已核定的设施类别、线路上实际铺设、铺设时已有合法授权。"] },
   fun k laid authorized =>
     if laidKinds.expected.contains k then laid.and authorized.not else .undetermined⟩

@[legal_model] def guardedKinds : LegalModel (List Crossing) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 47 "2"
       "平交道口和人行过道必须按照规定设置必要的标志和防护设施。"
     methods := [.literal]
     conclusion := "两类设施都在防护要求范围内。"
     scopeNote := "核已设设施，不判断具体技术标准。" },
   [.level, .pedestrian]⟩

@[legal_model] def guardedTerms : LegalModel.EnumerationMapping guardedKinds :=
  { entries := [("平交道口", [.level]), ("人行过道", [.pedestrian])] }

@[legal_model] def safeguards : LegalModel (Crossing → FactStatus → FactStatus → FactStatus) :=
  ⟨{ guardedKinds.reading with
     conclusion := "标志和防护设施都按规定设置才满足本款。"
     externalFacts := ["已核定的设施类别、必要标志、防护设施分别符合规定。"] },
   fun k signs guards =>
     if guardedKinds.expected.contains k then signs.and guards else .undetermined⟩

/-- 即使标志、防护均合规，擅铺事由仍可成立。 -/
theorem rail_crossing_independence (k : Crossing) (a s f : FactStatus) :
    (unauthorized.expected k .established a = .established ↔ a = .negated) ∧
    (safeguards.expected k s f = .established ↔ s = .established ∧ f = .established) ∧
    unauthorized.expected k .established .undetermined = .undetermined := by
  cases k <;> cases a <;> cases s <;> cases f <;> decide

theorem rail_no_laying (k : Crossing) (a : FactStatus) :
    unauthorized.expected k .negated a = .negated ∧
    unauthorized.expected k .undetermined .negated = .undetermined := by
  cases k <;> cases a <;> decide

example : (unauthorized.expected .level .established .negated,
    safeguards.expected .level .established .established) = (.established, .established) := rfl

/-! ## 第43条　治安秩序的地域分工 -/

/-- 维护职责的主体，区分铁路公安与地方公安。 -/
@[legal_model, legal_non_action] inductive Police where
  | railway | territorial
  deriving DecidableEq

@[legal_model] def jointPolice : LegalModel (List Police) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 43 "1"
       "铁路沿线的治安秩序，由地方公安机关和铁路公安机关共同负责维护，以地方公安机关为主。"
     methods := [.literal]
     conclusion := "铁路沿线以地方公安为主，铁路公安仍共同负责。"
     scopeNote := "名单按主责在前排列，只表示维护治安的分工。" },
   [.territorial, .railway]⟩

@[legal_model] def policeTerms : LegalModel.EnumerationMapping jointPolice :=
  { entries := [("地方公安机关", [.territorial]), ("铁路公安机关", [.railway])] }

@[legal_model, legal_organization_use] def policeRefs : OrganizationReferences policeTerms :=
  ⟨fun _ => some (.organizationType publicSecurityType)⟩

/-- 输入为站车内、沿线两个分工范围的核定结果。双重归类不自行排优先。 -/
@[legal_model] def patrol : LegalModel (FactStatus → FactStatus → Option (List Police)) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 43 "1"
       "铁路公安机关和地方公安机关分工负责共同维护铁路治安秩序。车站和列车内的治安秩序，由铁路公安机关负责维护；铁路沿线的治安秩序，由地方公安机关和铁路公安机关共同负责维护，以地方公安机关为主。"
     methods := [.literal]
     conclusion := "站车内列铁路公安，沿线列双方并以地方公安为主。"
     scopeNote := "只输出本条明列的负责方，不排除其他协助。"
     assumptions := ["仅在唯一归类时输出名单。"]
     externalFacts := ["事发地属车站或列车内、属沿线分工范围。"] },
   fun inside along => match inside, along with
     | .established, .negated => some [.railway]
     | .negated, .established => some jointPolice.expected
     | _, _ => none⟩

theorem rail_patrol_routes (i a : FactStatus) :
    (patrol.expected i a = some [.railway] ↔ i = .established ∧ a = .negated) ∧
    (patrol.expected i a = some [.territorial, .railway] ↔ i = .negated ∧ a = .established) ∧
    (patrol.expected i a = none ↔ i = a ∨ i = .undetermined ∨ a = .undetermined) := by
  cases i <;> cases a <;> decide

/-! ## 第46条　危害处置与线路工程的两项要求 -/

/-- 第1款按工程、采挖或打井的对象区分，石、砂分别核定。 -/
@[legal_model, legal_non_action] inductive SiteObject where
  | pond | reservoir | dam | river | canal | stone | sand | well
  deriving DecidableEq

@[legal_model] def siteObjects : LegalModel (List SiteObject) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 46 "1"
       "在铁路线路和铁路桥梁、涵洞两侧一定距离内，修建山塘、水库、堤坝，开挖河道、干渠，采石挖砂，打井取水"
     methods := [.literal]
     conclusion := "山塘、水库、堤坝对应修建，河道、干渠对应开挖，石、砂对应采挖，井对应打井取水。"
     scopeNote := "仅列本款活动对象，不能按材料名称推断行为。" },
   [.pond, .reservoir, .dam, .river, .canal, .stone, .sand, .well]⟩

@[legal_model] def siteTerms : LegalModel.EnumerationMapping siteObjects :=
  { entries := [("山塘", [.pond]), ("水库", [.reservoir]), ("堤坝", [.dam]),
                ("河道", [.river]), ("干渠", [.canal]), ("采石", [.stone]),
                ("挖砂", [.sand]), ("打井取水", [.well])] }

/-- 核县级以上地方人民政府责令停止的事由。 -/
@[legal_model] def stopGround :
    LegalModel (Option SiteObject → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 46 "1"
       "在铁路线路和铁路桥梁、涵洞两侧一定距离内，修建山塘、水库、堤坝，开挖河道、干渠，采石挖砂，打井取水，影响铁路路基稳定或者危害铁路桥梁、涵洞安全的，由县级以上地方人民政府责令停止建设或者采挖、打井等活动，限期恢复原状或者责令采取必要的安全防护措施。"
     methods := [.literal]
     conclusion := "相应活动在规定空间内，还要影响路基稳定或危害桥涵安全。"
     scopeNote := "不选择恢复原状或防护措施，不借用放牧距离。"
     externalFacts := ["已按对象核实的相应活动、两侧一定距离内、影响路基稳定、危害桥梁或涵洞安全。"] },
   fun obj near bed bridge =>
     if obj.any (siteObjects.expected.contains ·) then near.and (bed.or bridge)
     else .undetermined⟩

theorem rail_stop_ground_iff (k : SiteObject) (d b c : FactStatus) :
    stopGround.expected (some k) d b c = .established ↔
      d = .established ∧ (b = .established ∨ c = .established) := by
  have h : stopGround.expected (some k) d b c = d.and (b.or c) := by cases k <;> rfl
  rw [h, and_eq_established_iff]
  have alt : b.or c = .established ↔ b = .established ∨ c = .established := by
    cases b <;> cases c <;> decide
  rw [alt]

theorem rail_stop_evidence (d b c : FactStatus) (k : SiteObject) :
    stopGround.expected none d b c = .undetermined ∧
    stopGround.expected (some k) .established .negated .negated = .negated ∧
    stopGround.expected (some k) .undetermined .established c = .undetermined := by
  cases k <;> cases c <;> exact ⟨rfl, rfl, rfl⟩

/-- 线路上架设的两种线路、埋置的两种设施和穿过路基的地下坑道。 -/
@[legal_model, legal_non_action] inductive Installation where
  | power | telecom | cable | pipeline | tunnel
  deriving DecidableEq

@[legal_model] def installations : LegalModel (List Installation) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 46 "2"
       "在铁路线路上架设电力、通讯线路，埋置电缆、管道设施，穿凿通过铁路路基的地下坑道"
     methods := [.literal]
     conclusion := "架设、埋置、穿凿各按其对象和空间限定核实。"
     scopeNote := "不扩及所有与铁路相邻的工程。" },
   [.power, .telecom, .cable, .pipeline, .tunnel]⟩

@[legal_model] def installationTerms : LegalModel.EnumerationMapping installations :=
  { entries := [("电力", [.power]), ("通讯线路", [.telecom]), ("电缆", [.cable]),
                ("管道设施", [.pipeline]), ("穿凿通过铁路路基的地下坑道", [.tunnel])] }

@[legal_model] def construction :
    LegalModel (Option Installation → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 46 "2"
       "在铁路线路上架设电力、通讯线路，埋置电缆、管道设施，穿凿通过铁路路基的地下坑道，必须经铁路运输企业同意，并采取安全防护措施。"
     methods := [.literal]
     conclusion := "同意和防护是累积要求，不以已经出现危害为前提。"
     scopeNote := "只核本款两项要求，不核工程全部手续。"
     externalFacts := ["已按施工方式及位置核定的工程、铁路运输企业同意、已采取安全防护措施。"] },
   fun k consent safety =>
     if k.any (installations.expected.contains ·) then consent.and safety else .undetermined⟩

theorem rail_works_both (k : Installation) (c s : FactStatus) :
    (construction.expected (some k) c s = .established ↔ c = .established ∧ s = .established) ∧
    (construction.expected (some k) c s = .negated ↔ c = .negated ∨ s = .negated) ∧
    construction.expected none c s = .undetermined := by
  cases k <;> cases c <;> cases s <;> decide

example : construction.expected (some .pipeline) .established .undetermined = .undetermined := rfl

/-! ## 第48条　危险品的托运、携带与检查 -/

@[legal_model] def falseName : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 48 "1"
       "运输危险品必须按照国务院铁路主管部门的规定办理，禁止以非危险品品名托运危险品。"
     methods := [.literal]
     conclusion := "实际为危险品且以非危险品品名托运才命中冒名禁令。"
     scopeNote := "只核托运禁令，不据此判断是否满足运输规定。"
     externalFacts := ["托运物实际危险品属性、是否使用非危险品品名。"] },
   fun danger benignName => danger.and benignName⟩

@[legal_model] def passengerBan :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 48 "2"
       "禁止旅客携带危险品进站上车。"
     methods := [.literal]
     conclusion := "对旅客核危险品属性和携带进站上车行为，品名申报不改变携带禁令。"
     scopeNote := "旅客身份未成立时不判断其他人的禁令。"
     externalFacts := ["旅客身份、危险品属性、携带进站上车行为。"] },
   fun passenger danger carrying =>
     if passenger = .established then danger.and carrying else .undetermined⟩

@[legal_model] def screening :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 48 "2"
       "铁路公安人员和国务院铁路主管部门规定的铁路职工，有权对旅客携带的物品进行运输安全检查。实施运输安全检查的铁路职工应当佩戴执勤标志。"
     methods := [.literal]
     conclusion := "铁路公安人员或规定的铁路职工具有检查资格，实际实施检查的铁路职工须佩戴标志。"
     scopeNote := "第一项仅核明列资格，第二项核职工实施检查时未佩戴标志的情形，不以佩戴反推资格。"
     externalFacts := ["铁路公安人员身份、属于规定的铁路职工、作为铁路职工实际实施旅客物品安检、佩戴执勤标志。"] },
   fun police designated performing badge => (police.or designated, performing.and badge.not)⟩

theorem rail_danger_routes (d n c : FactStatus) :
    (falseName.expected d n = .established ↔ d = .established ∧ n = .established) ∧
    (passengerBan.expected .established d c = .established ↔ d = .established ∧ c = .established) ∧
    passengerBan.expected .negated d c = .undetermined ∧
    passengerBan.expected .undetermined d c = .undetermined := by
  cases d <;> cases n <;> cases c <;> decide

theorem rail_screening_separate (p d t m : FactStatus) :
    ((screening.expected p d t m).1 = .established ↔ p = .established ∨ d = .established) ∧
    ((screening.expected p d t m).2 = .established ↔ t = .established ∧ m = .negated) := by
  constructor
  · change p.or d = .established ↔ _
    cases p <;> cases d <;> decide
  · change t.and m.not = .established ↔ _
    cases t <;> cases m <;> decide

example : screening.expected .negated .established .established .negated =
    (.established, .established) := rfl

/-! ## 第52条　距离与防护林地是独立事由 -/

/-- 已发生放牧。每米分为 n+1 个等长单位，距离用该单位的个数表示。 -/
@[legal_model] def grazing : LegalModel (Nat → Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 52 "1"
       "禁止在铁路线路两侧二十米以内或者铁路防护林地内放牧。对在铁路线路两侧二十米以内或者铁路防护林地内放牧的，铁路职工有权制止。"
     methods := [.literal]
     conclusion := "以内含本数，距离与防护林地任一成立即禁止放牧，铁路职工有权制止。"
     scopeNote := "只核两项效果的共同地域条件，不推定有制止义务。"
     assumptions := ["按正分母精确比较，不取整。"]
     externalFacts := ["线路侧向距离及测量基准、是否在铁路防护林地内。"] },
   fun n distance forest =>
     let near := match distance with
       | none => undetermined
       | some d => ofBool (decide (d ≤ 20 * (n + 1)))
     near.or forest⟩

theorem rail_grazing_iff (n d : Nat) (f : FactStatus) :
    grazing.expected n (some d) f = .established ↔ d ≤ 20 * (n + 1) ∨ f = .established := by
  change (ofBool (decide (d ≤ 20 * (n + 1)))).or f = .established ↔ _
  by_cases h : d ≤ 20 * (n + 1)
  · rw [decide_eq_true h]
    simp only [h, true_or, iff_true]
    rfl
  · rw [decide_eq_false h]
    simp only [h, false_or]
    cases f <;> decide

theorem rail_grazing_edges (n : Nat) (f : FactStatus) :
    grazing.expected n (some 0) f = .established ∧
    grazing.expected n (some (20 * (n + 1) - 1)) f = .established ∧
    grazing.expected n (some (20 * (n + 1))) f = .established ∧
    grazing.expected n (some (20 * (n + 1) + 1)) f = f := by
  refine ⟨(rail_grazing_iff ..).2 (.inl (by omega)), (rail_grazing_iff ..).2 (.inl (by omega)),
    (rail_grazing_iff ..).2 (.inl (by omega)), ?_⟩
  change (ofBool (decide (20 * (n + 1) + 1 ≤ 20 * (n + 1)))).or f = _
  rw [decide_eq_false (by omega)]
  cases f <;> rfl

theorem rail_grazing_missing (n : Nat) (f : FactStatus) :
    grazing.expected n none f = if f = .established then .established else .undetermined := by
  cases f <;> rfl

/-! ## 第53条　职工制止与公安人员现场负责人命令、决定的分界 -/

/-- 两种聚众行为各自足以产生铁路职工的制止权。 -/
@[legal_model] def interception : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 53 "1"
       "对聚众拦截列车或者聚众冲击铁路行车调度机构的，铁路职工有权制止"
     methods := [.literal]
     conclusion := "聚众拦截列车或聚众冲击铁路行车调度机构，任一即可制止。"
     scopeNote := "只核铁路职工的制止事由。"
     externalFacts := ["两类聚众行为分别成立与否。"] },
   fun block attack => block.or attack⟩

/-- 同一事件的命令解散事由和进一步决定强行驱散的程序条件。 -/
@[legal_model] def dispersal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ 53 "1"
       "对聚众拦截列车或者聚众冲击铁路行车调度机构的，铁路职工有权制止；不听制止的，公安人员现场负责人有权命令解散；拒不解散的，公安人员现场负责人有权依照国家有关规定决定采取必要手段强行驱散，并对拒不服从的人员强行带离现场或者予以拘留。"
     methods := [.literal]
     conclusion := "不听制止才有命令解散的事由，进一步决定强行驱散还要已命令解散且拒不解散。"
     scopeNote := "只查公安人员现场负责人的阶段条件，必要手段、国家有关规定及个别人员处置另核。"
     assumptions := ["后段有肯定记录而前段已否定时，后段未决，仍单列前段事实判断。"]
     externalFacts := ["两类聚众行为、不听制止、负责人已命令解散、拒不解散。"] },
   fun block attack ignored ordered refused =>
     let ground := (interception.expected block attack).and ignored
     let next := if (ordered = .established ∧ ground = .negated) ∨
                    (refused = .established ∧ (ordered = .negated ∨ ground = .negated))
                 then .undetermined else (ground.and ordered).and refused
     (ground, next)⟩

theorem rail_interception_ground (b a i o r : FactStatus) :
    (dispersal.expected b a i o r).1 = .established ↔
      (b = .established ∨ a = .established) ∧ i = .established := by
  change (FactStatus.and (b.or a) i = .established) ↔ _
  rw [and_eq_established_iff]
  have h : b.or a = .established ↔ b = .established ∨ a = .established := by
    cases b <;> cases a <;> decide
  rw [h]

theorem rail_dispersal_sequence (b a i o r : FactStatus) :
    (dispersal.expected b a i o r).2 = .established ↔
      (b = .established ∨ a = .established) ∧ i = .established ∧ o = .established ∧ r = .established := by
  rw [← and_assoc, ← rail_interception_ground b a i o r]
  let g := (interception.expected b a).and i
  change (if (o = .established ∧ g = .negated) ∨
             (r = .established ∧ (o = .negated ∨ g = .negated))
          then undetermined else (g.and o).and r) = .established ↔
         g = .established ∧ o = .established ∧ r = .established
  generalize g = x
  cases x <;> cases o <;> cases r <;> decide

theorem rail_refusal_without_order (b a i : FactStatus) :
    (dispersal.expected b a i .negated .established).2 = .undetermined := by
  cases b <;> cases a <;> cases i <;> rfl

/-- 事由已否却有命令记录，拒不解散的三种状态均不消解矛盾。 -/
theorem rail_order_despite_negated_ground (b a i r : FactStatus)
    (h : (b = .negated ∧ a = .negated) ∨ i = .negated) :
    dispersal.expected b a i .established r = (.negated, .undetermined) := by
  rcases h with ⟨rfl, rfl⟩ | rfl
  · cases i <;> cases r <;> rfl
  · cases b <;> cases a <;> cases r <;> rfl

-- 仅聚众拦车，不听制止已否。删去已命令与事由已否的冲突分支，第二项会变为否。
example : dispersal.expected .established .negated .negated .established .negated =
    (.negated, .undetermined) := rfl

theorem rail_no_order_no_refusal (b a i : FactStatus) :
    (dispersal.expected b a i .negated .negated).2 = .negated := by
  cases b <;> cases a <;> cases i <;> rfl

example : dispersal.expected .established .negated .established .negated .negated =
    (.established, .negated) := rfl

-- 独立核对条款定位，防止同款节录或相邻条文错挂。
example :
    [crossings.reading.source, siting.reading.source, laidKinds.reading.source,
     guardedKinds.reading.source, jointPolice.reading.source, patrol.reading.source,
     siteObjects.reading.source, stopGround.reading.source, installations.reading.source,
     construction.reading.source, falseName.reading.source, passengerBan.reading.source,
     screening.reading.source, grazing.reading.source, interception.reading.source,
     dispersal.reading.source].map (fun s => (s.provision.article, s.provision.paragraph)) =
    [(40,"1"), (40,"1"), (47,"1"), (47,"2"), (43,"1"), (43,"1"),
     (46,"1"), (46,"1"), (46,"2"), (46,"2"), (48,"1"), (48,"2"),
     (48,"2"), (52,"1"), (53,"1"), (53,"1")] := rfl

example : jointPolice.expected.map policeRefs.referent =
    [some (.organizationType publicSecurityType), some (.organizationType publicSecurityType)] := rfl

end CnLaw.Semantics.Economic.Railway.SafetyProtection
