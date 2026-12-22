import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国学前教育法》儿童服务、活动保护与监督
2024-11-08 通过并公布，2025-06-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html
第18至21条查服务和活动，第27、33条查指导和监督。每次核同一主体、对象和事项。
缺证或相互冲突的单项事实录为未定。主体未确认属于本条范围时不评价其履行或权限。
-/

namespace CnLaw.Semantics.Administrative.Preschool.ChildServices
open CnLaw CnLaw.Organization

@[legal_auxiliary "按索引汇总三值析取，允许同时命中多项"]
private def anyFact {α : Type} (xs : List α) (f : α → FactStatus) :=
  (xs.map f).foldr FactStatus.or .negated

@[legal_auxiliary "用确证项、待查项的存在性独立描述三值析取"]
def alternatives (xs : List FactStatus) : FactStatus :=
  if .established ∈ xs then .established
  else if .undetermined ∈ xs then .undetermined else .negated

@[legal_auxiliary "任意有限列表的三值析取与成员判据等价"]
private theorem fold_spec (xs : List FactStatus) :
    xs.foldr FactStatus.or .negated = alternatives xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [List.foldr_cons, ih]
    cases x <;> by_cases h : FactStatus.established ∈ xs <;>
      by_cases u : FactStatus.undetermined ∈ xs <;> simp [alternatives, h, u] <;> rfl

@[legal_auxiliary "只在索引条件确证时读出对应值"]
private def whenKnown (condition value : FactStatus) : FactStatus :=
  if condition = .established then value else .undetermined

@[legal_auxiliary "二元合取的三值真值表"]
def both (a b : FactStatus) : FactStatus :=
  if a = .negated ∨ b = .negated then .negated
  else if a = .established ∧ b = .established then .established else .undetermined

@[legal_auxiliary "二元合取与独立真值表等价"]
private theorem pair_spec (a b : FactStatus) : a.and b = both a b := by
  cases a <;> cases b <;> rfl

/-- 分列公共文化服务机构的例子和爱国主义教育基地，其他公共文化服务机构另查。 -/
@[legal_model, legal_non_action] inductive Provider where
  | palace | center | library | museum | culture | art | science | memorial | sports | base
  deriving DecidableEq

@[legal_model] def providers : LegalModel (List Provider) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 18 "1"
       "青少年宫、儿童活动中心、图书馆、博物馆、文化馆、美术馆、科技馆、纪念馆、体育场馆等公共文化服务机构和爱国主义教育基地"
     methods := [.literal]
     conclusion := "分列公共文化服务机构的例子和爱国主义教育基地，其他公共文化服务机构另查。"
     scopeNote := "仅列本句明示类别，具体归类按个案核实。"
     externalFacts := ["各类别对应的事实。"] },
   [.palace, .center, .library, .museum, .culture, .art, .science, .memorial, .sports, .base]⟩

@[legal_model] def providersMapping : LegalModel.EnumerationMapping providers :=
  { entries := [("青少年宫", [.palace]),
                ("儿童活动中心", [.center]),
                ("图书馆", [.library]),
                ("博物馆", [.museum]),
                ("文化馆", [.culture]),
                ("美术馆", [.art]),
                ("科技馆", [.science]),
                ("纪念馆", [.memorial]),
                ("体育场馆", [.sports]),
                ("爱国主义教育基地", [.base])] }

@[legal_model] def service : LegalModel ((Provider → FactStatus) → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 18 "1"
       "青少年宫、儿童活动中心、图书馆、博物馆、文化馆、美术馆、科技馆、纪念馆、体育场馆等公共文化服务机构和爱国主义教育基地应当提供适合学前儿童身心发展的公益性教育服务，并按照有关规定对学前儿童免费开放。"
     methods := [.literal]
     conclusion := "任一列明身份或其他公共文化服务机构身份足以纳入。公益性和适合性共同决定服务达标，另查免费开放。"
     scopeNote := "对学前儿童的两项履行情况，免费开放按有关规定核定。"
     externalFacts := ["主体各身份、服务公益性、身心适合性、按规定免费开放情况。"] },
   fun kind other publicBenefit suitable access =>
     let covered := (anyFact providers.expected kind).or other
     (whenKnown covered (publicBenefit.and suitable), whenKnown covered access)⟩

open scoped Classical in
/-- 即使其他身份未核实，一项确证就足以分别审查两项义务。 -/
theorem preschool_service_results (k : Provider → FactStatus) (o b s a : FactStatus) :
    service.expected k o b s a =
      if o = .established ∨ ∃ i, k i = .established then (both b s, a)
      else (.undetermined, .undetermined) := by
  have total (i : Provider) : i ∈ providers.expected := by cases i <;> decide
  have h : (anyFact providers.expected k).or o = .established ↔
      o = .established ∨ ∃ i, k i = .established := by
    have either (x y : FactStatus) :
        x.or y = .established ↔ y = .established ∨ x = .established := by
      cases x <;> cases y <;> decide
    rw [either, anyFact, fold_spec]
    have mem (xs : List FactStatus) : alternatives xs = .established ↔ .established ∈ xs := by
      unfold alternatives
      by_cases e : FactStatus.established ∈ xs <;> by_cases u : FactStatus.undetermined ∈ xs <;> simp [e, u]
    simp only [mem, List.mem_map, total, true_and]
  change (whenKnown ((anyFact providers.expected k).or o) (b.and s),
    whenKnown ((anyFact providers.expected k).or o) a) = _
  simp only [whenKnown, h, pair_spec]
  split <;> rfl

theorem preschool_free_access_insufficient (k : Provider → FactStatus) (s : FactStatus) :
    service.expected k .established .negated s .established = (.negated, .established) := by
  rw [preschool_service_results]
  simp [both]

/-- 商业、竞赛与其他活动均受同一不适合条件限制。 -/
@[legal_model, legal_non_action] inductive Activity where
  | commercial | competition | other
  deriving DecidableEq

@[legal_model] def activities : LegalModel (List Activity) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 19 "1"
       "商业性活动、竞赛类活动和其他活动"
     methods := [.literal]
     conclusion := "商业、竞赛与其他活动均受同一不适合条件限制。"
     scopeNote := "仅列本句明示类别，具体归类按个案核实。"
     externalFacts := ["各类别对应的事实。"] },
   [.commercial, .competition, .other]⟩

@[legal_model] def activitiesMapping : LegalModel.EnumerationMapping activities :=
  { entries := [("商业性活动", [.commercial]),
                ("竞赛类活动", [.competition]),
                ("其他活动", [.other])] }

@[legal_model] def activityBan : LegalModel ((Activity → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 19 "1"
       "任何单位和个人不得组织学前儿童参与违背学前儿童身心发展规律或者与年龄特点不符的商业性活动、竞赛类活动和其他活动。"
     methods := [.literal]
     conclusion := "组织学前儿童参与且任一不适合事由成立才命中禁令。"
     scopeNote := "任何单位和个人，其他活动按非商业且非竞赛的剩余类录入，按同一次活动判断，不推断其他许可。"
     externalFacts := ["按类别核实组织学前儿童参与的事实、违反发展规律、与年龄特点不符。"] },
   fun organized development age =>
     if organized .other = .established ∧
         (organized .commercial = .established ∨ organized .competition = .established) then
       .undetermined
     else (anyFact activities.expected organized).and (development.or age)⟩

theorem preschool_activity_prohibition (f : Activity → FactStatus) (d a : FactStatus) :
    activityBan.expected f d a =
      if f .other = .established ∧ (f .commercial = .established ∨ f .competition = .established)
      then .undetermined
      else both (alternatives [f .commercial, f .competition, f .other]) (alternatives [d, a]) := by
  simp only [activityBan]
  split
  · rfl
  rw [pair_spec, anyFact, fold_spec]
  have h : d.or a = alternatives [d, a] := by cases d <;> cases a <;> rfl
  rw [h]
  rfl

/-- 即使确为商业活动，两种不适合事由都被否定时，本条禁令不命中。 -/
theorem preschool_suitable_activity (f : Activity → FactStatus) (h : f .other ≠ .established) :
    activityBan.expected f .negated .negated = .negated := by
  rw [preschool_activity_prohibition]
  simp only [h, false_and, ite_false]
  change both _ .negated = _
  simp [both]

/-- 家庭与幼儿园各自承担教育和控制时间的义务。 -/
@[legal_model, legal_non_action] inductive Educator where
  | family | kindergarten
  deriving DecidableEq

@[legal_model] def educators : LegalModel (List Educator) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 20 "2"
       "家庭和幼儿园"
     methods := [.literal]
     conclusion := "家庭与幼儿园各自承担教育和控制时间的义务。"
     scopeNote := "仅列本句明示类别，具体归类按个案核实。"
     externalFacts := ["各类别对应的事实。"] },
   [.family, .kindergarten]⟩

@[legal_model] def educatorsMapping : LegalModel.EnumerationMapping educators :=
  { entries := [("家庭", [.family]),
                ("幼儿园", [.kindergarten])] }

/-- 网络与电子产品分别核查。 -/
@[legal_model, legal_non_action] inductive Medium where
  | internet | device
  deriving DecidableEq

@[legal_model] def media : LegalModel (List Medium) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 20 "2"
       "网络和电子产品"
     methods := [.literal]
     conclusion := "网络与电子产品分别核查。"
     scopeNote := "仅列本句明示类别，具体归类按个案核实。"
     externalFacts := ["各类别对应的事实。"] },
   [.internet, .device]⟩

@[legal_model] def mediaMapping : LegalModel.EnumerationMapping media :=
  { entries := [("网络", [.internet]),
                ("电子产品", [.device])] }

@[legal_model] def digitalCare : LegalModel ((Educator → FactStatus) → (Medium → FactStatus) →
    (Medium → FactStatus) → Medium → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 20 "2"
       "家庭和幼儿园应当教育学前儿童正确合理使用网络和电子产品，控制其使用时间。"
     methods := [.literal]
     conclusion := "逐一核对主体对每种使用对象的教育和时间控制，不能相互替代。"
     scopeNote := "同一主体同时认定为家庭和幼儿园时待核。限学前儿童，不设固定时长。"
     externalFacts := ["被查主体身份、对正确合理使用的教育、使用时间控制情况。"] },
   fun actor guidance limits m =>
     let covered := if actor .family = .established ∧ actor .kindergarten = .established
       then FactStatus.undetermined else anyFact educators.expected actor
     (whenKnown covered (guidance m), whenKnown covered (limits m))⟩

theorem preschool_digital_duties (f : Educator → FactStatus) (g t : Medium → FactStatus)
    (m : Medium) :
    digitalCare.expected f g t m =
      if (f .family = .established ∧ f .kindergarten ≠ .established) ∨
        (f .kindergarten = .established ∧ f .family ≠ .established) then (g m, t m)
      else (.undetermined, .undetermined) := by
  simp only [digitalCare, educators, anyFact, List.map_cons, List.map_nil, List.foldr_cons,
    List.foldr_nil]
  cases f .family <;> cases f .kindergarten <;> rfl

theorem preschool_digital_complete (f : Educator → FactStatus) (g t : Medium → FactStatus) :
    (∀ m ∈ media.expected, digitalCare.expected f g t m = (.established, .established)) ↔
      ((f .family = .established ∧ f .kindergarten ≠ .established) ∨
        (f .kindergarten = .established ∧ f .family ≠ .established)) ∧
      (∀ m, g m = .established) ∧ (∀ m, t m = .established) := by
  have total (m : Medium) : m ∈ media.expected := by cases m <;> decide
  simp only [total, true_implies, preschool_digital_duties]
  by_cases h : (f .family = .established ∧ f .kindergarten ≠ .established) ∨
        (f .kindergarten = .established ∧ f .family ≠ .established)
  · simp [h, forall_and]
  · constructor
    · intro u
      simpa [h] using u .device
    · exact fun v => (h v.1).elim

/-- 收集、使用、提供、公开及其他处理方式均可触发义务。 -/
@[legal_model, legal_action] inductive Processing where
  | collect | use | supply | disclose | other
  deriving DecidableEq

@[legal_model] def processingModes : LegalModel (List Processing) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 21 "2"
       "收集、使用、提供、公开或者以其他方式处理"
     methods := [.literal]
     conclusion := "收集、使用、提供、公开及其他处理方式均可触发义务。"
     scopeNote := "仅列本句明示类别，具体归类按个案核实。"
     externalFacts := ["各类别对应的事实。"] },
   [.collect, .use, .supply, .disclose, .other]⟩

@[legal_model] def processingModesMapping : LegalModel.EnumerationMapping processingModes :=
  { entries := [("收集", [.collect]),
                ("使用", [.use]),
                ("提供", [.supply]),
                ("公开", [.disclose]),
                ("以其他方式处理", [.other])] }

/-- 共享词汇只记录抽象行为，具体处理方式由本款保留。 -/
@[legal_model] def processingActions : LegalModel (Processing → List Shared.ActionVocabulary.Action) :=
  ⟨processingModes.reading, fun
    | .collect => [.receive]
    | .use | .other => [.conduct]
    | .supply => [.convey]
    | .disclose => [.publish]⟩

/-- 核查父母或其他监护人有效同意的依据。 -/
@[legal_model, legal_non_action] inductive ConsentSource where
  | parents | guardian
  deriving DecidableEq

@[legal_model] def consentSources : LegalModel (List ConsentSource) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 21 "2"
       "父母或者其他监护人"
     methods := [.literal]
     conclusion := "核查父母或其他监护人有效同意的依据。"
     scopeNote := "仅列本句明示类别，具体归类按个案核实。"
     externalFacts := ["各类别对应的事实。"] },
   [.parents, .guardian]⟩

@[legal_model] def consentSourcesMapping : LegalModel.EnumerationMapping consentSources :=
  { entries := [("父母", [.parents]),
                ("其他监护人", [.guardian])] }

@[legal_model] def information : LegalModel ((Processing → FactStatus) → (ConsentSource → FactStatus) →
    FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 21 "2"
       "幼儿园及其教职工等单位和个人收集、使用、提供、公开或者以其他方式处理学前儿童个人信息，应当取得其父母或者其他监护人的同意，遵守有关法律法规的规定。"
     methods := [.literal]
     conclusion := "先查是否处理学前儿童个人信息，再分别审查同意与遵守有关法律法规两项要求。"
     scopeNote := "任何单位或个人。按同一处理目的和范围核实同意效力，不裁定监护权争议。"
     externalFacts := ["每种处理事实、两类有效同意、有关法律法规遵守情况。"] },
   fun acts consent compliance =>
     let trigger := anyFact processingModes.expected acts
     (trigger, whenKnown trigger (anyFact consentSources.expected consent),
       whenKnown trigger compliance)⟩

theorem preschool_information_results (f : Processing → FactStatus) (c : ConsentSource → FactStatus)
    (r : FactStatus) :
    information.expected f c r =
      let applicable := alternatives [f .collect, f .use, f .supply, f .disclose, f .other]
      if applicable = .established then (.established, alternatives [c .parents, c .guardian], r)
      else (applicable, .undetermined, .undetermined) := by
  change (anyFact processingModes.expected f,
    whenKnown (anyFact processingModes.expected f) (anyFact consentSources.expected c),
    whenKnown (anyFact processingModes.expected f) r) = _
  simp only [anyFact, fold_spec, whenKnown, processingModes, consentSources, List.map_cons,
    List.map_nil]
  split <;> simp_all

/-- 其他方式单独成立也须核实同意，取得同意不能代替其他合规审查。 -/
theorem preschool_other_processing (f : Processing → FactStatus) (c : ConsentSource → FactStatus)
    (h : f .other = .established) (hc : c .guardian = .established) (r : FactStatus) :
    information.expected f c r = (.established, .established, r) := by
  rw [preschool_information_results]
  simp [alternatives, h, hc]

@[legal_model] def guidance : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 27 "2"
       "县级人民政府教育行政部门可以委托乡镇中心幼儿园对本乡镇其他幼儿园开展业务指导等工作。"
     methods := [.literal]
     conclusion := "县级教育行政部门可委托乡镇中心幼儿园，受指导园须在本乡镇且不同于受托园。业务指导之外须另核工作范围。"
     scopeNote := "同园却标为外乡镇时待核。只查本款委托权限，不推定已委托或负有委托义务。"
     externalFacts := ["委托人是否为县级人民政府教育行政部门、受托人是否为乡镇中心幼儿园、目标园属本乡镇、两园不同、业务指导、其他经核属本款的工作。"] },
   fun county center localTarget distinct professional other =>
     if localTarget = .negated ∧ distinct = .negated then .undetermined
     else whenKnown (county.and center) ((localTarget.and distinct).and (professional.or other))⟩

theorem preschool_guidance_scope (c k l d p o : FactStatus) :
    guidance.expected c k l d p o =
      if l = .negated ∧ d = .negated then .undetermined
      else if c = .established ∧ k = .established then both (both l d) (alternatives [p, o])
      else .undetermined := by
  simp only [guidance]
  split
  · rfl
  have h : p.or o = alternatives [p, o] := by cases p <;> cases o <;> rfl
  unfold whenKnown
  simp only [FactStatus.and_eq_established_iff]
  rw [pair_spec, pair_spec, h]

/-- 只改受指导园与受托园是否相同，权限结果即改变。 -/
theorem preschool_guidance_target (o : FactStatus) :
    guidance.expected .established .established .established .established .established o =
      .established ∧
    guidance.expected .established .established .established .negated .established o =
      .negated ∧
    guidance.expected .established .established .established .undetermined .established o =
      .undetermined := by
  cases o <;> decide

/-- 重大事项决策和切身利益事项对应意见建议，保育教育和日常管理对应监督。 -/
@[legal_model, legal_non_action] inductive Matter where
  | decision | interests | care | management
  deriving DecidableEq

@[legal_model] def matters : LegalModel (List Matter) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 33 "2"
       "对幼儿园重大事项决策和关系学前儿童切身利益的事项提出意见和建议，对幼儿园保育教育工作和日常管理进行监督"
     methods := [.literal]
     conclusion := "重大事项决策和切身利益事项对应意见建议，保育教育和日常管理对应监督。"
     scopeNote := "仅列本句明示类别，具体归类按个案核实。"
     externalFacts := ["各类别对应的事实。"] },
   [.decision, .interests, .care, .management]⟩

@[legal_model] def mattersMapping : LegalModel.EnumerationMapping matters :=
  { entries := [("幼儿园重大事项决策", [.decision]),
                ("关系学前儿童切身利益的事项", [.interests]),
                ("幼儿园保育教育工作", [.care]),
                ("日常管理", [.management])] }

@[legal_model] def committee : LegalModel (FactStatus → (Matter → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 33 "2"
       "幼儿园应当设立家长委员会，家长委员会可以对幼儿园重大事项决策和关系学前儿童切身利益的事项提出意见和建议，对幼儿园保育教育工作和日常管理进行监督。"
     methods := [.literal]
     conclusion := "家长委员会可对任一前组事项提出意见建议，对任一后组事项进行监督，事项可重合。"
     scopeNote := "只查家长委员会的权限，不从意见权推出决定权。"
     externalFacts := ["家长委员会身份、同一事项分别属于各类的情况。"] },
   fun parentCommittee subject =>
     (whenKnown parentCommittee ((subject .decision).or (subject .interests)),
      whenKnown parentCommittee ((subject .care).or (subject .management)))⟩

theorem preschool_committee_powers (k : FactStatus) (f : Matter → FactStatus) :
    committee.expected k f =
      if k = .established then
        (alternatives [f .decision, f .interests], alternatives [f .care, f .management])
      else (.undetermined, .undetermined) := by
  have h (a b : FactStatus) : a.or b = alternatives [a, b] := by cases a <;> cases b <;> rfl
  change (whenKnown k ((f .decision).or (f .interests)),
    whenKnown k ((f .care).or (f .management))) = _
  simp only [whenKnown, h]
  split <;> rfl

theorem preschool_committee_overlap (f : Matter → FactStatus)
    (i : f .interests = .established) (d : f .management = .established) :
    committee.expected .established f = (.established, .established) := by
  rw [preschool_committee_powers]
  simp [alternatives, i, d]

example : activityBan.expected (fun _ => .established) .established .negated =
    .undetermined := rfl
example : digitalCare.expected (fun _ => .established) (fun _ => .established)
    (fun _ => .established) .device = (.undetermined, .undetermined) := rfl
example : guidance.expected .established .established .negated .negated .established
    .negated = .undetermined := rfl
example : service.expected (fun _ => .negated) .negated .negated .negated .negated =
    (.undetermined, .undetermined) := rfl
example : activityBan.expected (fun | .other => .established | _ => .negated)
    .undetermined .established = .established := rfl
example : digitalCare.expected (fun | .family => .established | _ => .negated)
    (fun _ => .established) (fun | .internet => .negated | _ => .established) .internet =
    (.established, .negated) := rfl
example : information.expected (fun _ => .undetermined) (fun _ => .negated) .negated =
    (.undetermined, .undetermined, .undetermined) := rfl
example : guidance.expected .negated .established .established .established .established
    .negated = .undetermined := rfl
example : committee.expected .established (fun | .care => .established | _ => .negated) =
    (.negated, .established) := rfl

-- 按条款顺序核对主引与全部辅引。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [providers.reading, service.reading, activities.reading, activityBan.reading,
     educators.reading, media.reading, digitalCare.reading, processingModes.reading,
     processingActions.reading, consentSources.reading, information.reading, guidance.reading,
     matters.reading, committee.reading].map positions =
      [[(18,"1")], [(18,"1")], [(19,"1")], [(19,"1")],
       [(20,"2")], [(20,"2")], [(20,"2")], [(21,"2")],
       [(21,"2")], [(21,"2")], [(21,"2")], [(27,"2")],
       [(33,"2")], [(33,"2")]] := rfl

end CnLaw.Semantics.Administrative.Preschool.ChildServices
