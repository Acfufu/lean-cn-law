import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
《中华人民共和国领海及毗连区法》第三、四、十五条（1992-02-25）。
https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019569.shtml
仅对基线上或向海一侧的测点核算距离。直线段上的最近点可在两端之间。
-/

namespace CnLaw.Semantics.TerritorialSea.Limits
open CnLaw CnLaw.Organization

/-- 点号只作标识。每条公布的有序点列独立连接，不跨列连线或擅自封口。 -/
@[legal_model] def segments (chains : List (List Nat)) : List (Nat × Nat) :=
  chains.flatMap fun points => points.zip points.tail

/-- 每段测距须针对同一测点，单位为 1/(scale+1) 海里。 -/
@[legal_model] def nearest (chains : List (List Nat)) (distance : Nat → Nat → Nat) :
    Option Nat :=
  ((segments chains).map fun p => distance p.1 p.2).min?

@[legal_model] def seaWidthNm : Nat := 12
@[legal_model] def beltWidthNm : Nat := 12
@[legal_model] def outerLimitNm : Nat := 24

/-- 单列界线，不就压线时具体执法权的归属作推断。 -/
@[legal_model, legal_non_action] inductive Position where
  | baseline
  | territorialInterior
  | territorialLimit
  | contiguousInterior
  | contiguousLimit
  | farther
  deriving DecidableEq, Repr

attribute [legal_auxiliary "最近距离严格大于第四条第二款外界距离时的比较余项，不指称另一法定海域"]
  Position.farther

/-- 分子 d 和正分母 scale+1 表示精确海里数，比较前不取整。 -/
@[legal_model] def locate (scale d : Nat) : Position :=
  let inner := seaWidthNm * (scale + 1)
  let outer := outerLimitNm * (scale + 1)
  if d = 0 then .baseline
  else if d < inner then .territorialInterior
  else if d = inner then .territorialLimit
  else if d < outer then .contiguousInterior
  else if d = outer then .contiguousLimit
  else .farther

/-- 否定仅针对所提交的基线来源。缺少完整测距或没有可测线段则待核。 -/
@[legal_model, legal_non_action] inductive Assessment where
  | sourceRejected
  | pending
  | measured (position : Position)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "仅标记输入点列的公布依据被否定，不代表法律上的驳回决定"]
  Assessment.sourceRejected
attribute [legal_auxiliary "公布情况未核或缺少可用测距时保留未知的计算状态"]
  Assessment.pending
attribute [legal_auxiliary "包装已算出的位置，位置本身另按第三、四条映射"]
  Assessment.measured

/-- 公布事实指待核点列是否来自中国政府公布的适用基线。 -/
@[legal_model] def assess (published : FactStatus) (chains : List (List Nat))
    (scale : Nat) (survey : Option (Nat → Nat → Nat)) : Assessment :=
  match published with
  | .negated => .sourceRejected
  | .undetermined => .pending
  | .established =>
    match survey.bind (nearest chains) with
    | none => .pending
    | some d => .measured (locate scale d)

/-- 各款的距离参数与测点计算使用同一组海里数。 -/
@[legal_model, legal_non_action] inductive Criterion where
  | fromBaseline (nm : Nat)
  | straightAdjacent
  | seaLine (nm : Nat)
  | adjacentOutside (nm : Nat)
  | beltLine (nm : Nat)
  | governmentPublication
  deriving DecidableEq, Repr

@[legal_source] def art3p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_022", "1992-02-25", .ordinary 3, "1"⟩
  quotation := "中华人民共和国领海的宽度从领海基线量起为十二海里。"

@[legal_model] def art3p1Reading : LegalModel Nat :=
  art3p1.literalModel
    "从领海基线起算领海宽度。"
    "宽度以海里计，不从海岸线起算。" seaWidthNm

@[legal_model] def art3p1Scope : LegalModel (List Criterion) :=
  ⟨art3p1Reading.reading, [.fromBaseline seaWidthNm]⟩

@[legal_model] def art3p1Mapping : LegalModel.EnumerationMapping art3p1Scope :=
  art3p1Scope.mapSingleExplicit
    "中华人民共和国领海的宽度从领海基线量起为十二海里" [.fromBaseline 12]

@[norm_projection] def art3p1Projection : LegalModel.EnumerationProjection art3p1Scope :=
  art3p1Mapping.statement .composition "中华人民共和国领海"
    (decode := art3p1Mapping.decodeWrapped "中华人民共和国领海的")
    (quantityConstraint := some "十二海里")

@[legal_source] def art3p2 : LawSource.SourceText :=
  art3p1.atPosition (.ordinary 3) "2" "中华人民共和国领海基线采用直线基线法划定，由各相邻基点之间的直线连线组成。"

@[legal_model] def art3p2Reading : LegalModel (List (List Nat) → List (Nat × Nat)) :=
  art3p2.literalModel
    "仅连接各列内相邻的基点。"
    "输入为按公布顺序给出的完整基点列，闭合边由输入明示。" segments

@[legal_model] def art3p2Scope : LegalModel (List Criterion) :=
  ⟨art3p2Reading.reading, [.straightAdjacent]⟩

@[legal_model] def art3p2Mapping : LegalModel.EnumerationMapping art3p2Scope :=
  art3p2Scope.mapSingleExplicit
    "中华人民共和国领海基线采用直线基线法划定，由各相邻基点之间的直线连线组成" [.straightAdjacent]

@[norm_projection] def art3p2Projection : LegalModel.EnumerationProjection art3p2Scope :=
  art3p2Mapping.statement .composition "中华人民共和国领海基线"
    (decode := art3p2Mapping.decodeWrapped "中华人民共和国领海基线")

@[legal_source] def art3p3 : LawSource.SourceText :=
  art3p1.atPosition (.ordinary 3) "3" "中华人民共和国领海的外部界限为一条其每一点与领海基线的最近点距离等于十二海里的线。"

@[legal_model] def art3p3Reading : LegalModel (List (List Nat) → (Nat → Nat → Nat) → Option Nat) :=
  art3p3.literalModel
    "所有线段中最近距离等于十二海里时标为领海外界。"
    "每段距离是到整段的最短距离，测绘方法由外部核定。" nearest

@[legal_model] def art3p3Scope : LegalModel (List Criterion) :=
  ⟨art3p3Reading.reading, [.seaLine seaWidthNm]⟩

@[legal_model] def art3p3Mapping : LegalModel.EnumerationMapping art3p3Scope :=
  art3p3Scope.mapSingleExplicit
    "中华人民共和国领海的外部界限为一条其每一点与领海基线的最近点距离等于十二海里的线" [.seaLine 12]

@[norm_projection] def art3p3Projection : LegalModel.EnumerationProjection art3p3Scope :=
  art3p3Mapping.statement .composition "中华人民共和国领海的外部界限"
    (decode := art3p3Mapping.decodeWrapped "中华人民共和国领海的外部界限")
    (quantityConstraint := some "十二海里")

@[legal_source] def art4p1 : LawSource.SourceText :=
  art3p1.atPosition (.ordinary 4) "1" "中华人民共和国毗连区为领海以外邻接领海的一带海域。毗连区的宽度为十二海里。"

@[legal_model] def art4p1Reading : LegalModel Nat :=
  art4p1.literalModel
    "毗连区从领海外侧接续十二海里。"
    "带宽与距基线的外界距离分开。" beltWidthNm

@[legal_model] def art4p1Scope : LegalModel (List Criterion) :=
  ⟨art4p1Reading.reading, [.adjacentOutside beltWidthNm]⟩

@[legal_model] def art4p1Mapping : LegalModel.EnumerationMapping art4p1Scope :=
  art4p1Scope.mapSingleExplicit
    "中华人民共和国毗连区为领海以外邻接领海的一带海域。毗连区的宽度为十二海里" [.adjacentOutside 12]

@[norm_projection] def art4p1Projection : LegalModel.EnumerationProjection art4p1Scope :=
  art4p1Mapping.statement .composition "中华人民共和国毗连区"
    (decode := art4p1Mapping.decodeWrapped "中华人民共和国毗连区")
    (quantityConstraint := some "十二海里")

@[legal_source] def art4p2 : LawSource.SourceText :=
  art3p1.atPosition (.ordinary 4) "2" "中华人民共和国毗连区的外部界限为一条其每一点与领海基线的最近点距离等于二十四海里的线。"

@[legal_model] def art4p2Reading : LegalModel (Nat → Nat → Position) :=
  art4p2.literalModel
    "以同一基线的最近距离区分两条界线及其内外。"
    "限基线上或向海一侧的测点，界线单列，不裁断压线管辖。" locate

@[legal_model] def art4p2Scope : LegalModel (List Criterion) :=
  ⟨art4p2Reading.reading, [.beltLine outerLimitNm]⟩

@[legal_model] def art4p2Mapping : LegalModel.EnumerationMapping art4p2Scope :=
  art4p2Scope.mapSingleExplicit
    "中华人民共和国毗连区的外部界限为一条其每一点与领海基线的最近点距离等于二十四海里的线" [.beltLine 24]

@[norm_projection] def art4p2Projection : LegalModel.EnumerationProjection art4p2Scope :=
  art4p2Mapping.statement .composition "中华人民共和国毗连区的外部界限"
    (decode := art4p2Mapping.decodeWrapped "中华人民共和国毗连区的外部界限")
    (quantityConstraint := some "二十四海里")

@[legal_source] def art15p1 : LawSource.SourceText :=
  art3p1.atPosition (.ordinary 15) "1" "中华人民共和国领海基线由中华人民共和国政府公布。"

@[legal_model] def art15p1Reading : LegalModel (FactStatus → List (List Nat) → Nat → Option (Nat → Nat → Nat) → Assessment) :=
  art15p1.literalModel
    "核对中华人民共和国政府公布的基线后再报告测点位置。"
    "输出仅反映本次输入的依据和测量结果，未核定公布不推定未公布。" assess
    (externalFacts := ["基点列的公布机关和适用范围、测点方向、完整的各段测距及比例尺。"])

@[legal_model] def art15p1Scope : LegalModel (List Criterion) :=
  ⟨art15p1Reading.reading, [.governmentPublication]⟩

@[legal_model] def art15p1Mapping : LegalModel.EnumerationMapping art15p1Scope :=
  art15p1Scope.mapSingleExplicit
    "中华人民共和国领海基线由中华人民共和国政府公布" [.governmentPublication]

@[norm_projection] def art15p1Projection : LegalModel.EnumerationProjection art15p1Scope :=
  art15p1Mapping.statement .authority "中华人民共和国政府"
    (decode := art15p1Mapping.decodeExact
      "公布中华人民共和国领海基线"
      "中华人民共和国领海基线由中华人民共和国政府公布")

/-- 将同一测点的计算结果对回原文。海域内部只取开区间，边界点另列。 -/
@[legal_model] def positionScope : LegalModel (List Position) :=
  art3p1.literalModel
    "从公布的领海基线向海量距，分别标出基线、两带内部和两条外界。"
    "内部仅表示严格介于两条线之间，不据此判断界线本身的权属。"
    [.baseline, .territorialInterior, .territorialLimit, .contiguousInterior, .contiguousLimit]
    (supporting := [
      ⟨art3p2, .relatedProvision, "相邻基点之间的直线段构成测距基线。"⟩,
      ⟨art3p3, .relatedProvision, "距基线最近点十二海里为领海外界。"⟩,
      ⟨art4p1, .relatedProvision, "毗连区邻接领海，宽十二海里。"⟩,
      ⟨art4p2, .relatedProvision, "距同一基线最近点二十四海里为毗连区外界。"⟩,
      ⟨art15p1, .relatedProvision, "适用的领海基线由中华人民共和国政府公布。"⟩])

@[legal_model] def positionMapping : LegalModel.EnumerationMapping positionScope :=
  positionScope.mapAtoms [
    ("中华人民共和国领海基线采用直线基线法划定", .baseline),
    ("中华人民共和国领海的宽度从领海基线量起为十二海里", .territorialInterior),
    ("中华人民共和国领海的外部界限", .territorialLimit),
    ("领海以外邻接领海的一带海域", .contiguousInterior),
    ("中华人民共和国毗连区的外部界限", .contiguousLimit)]

/-- 首列只连接本列相邻点，其余各列的线段按原顺序全部保留。 -/
theorem segments_cons_chain (xs : List Nat) (rest : List (List Nat)) :
    segments (xs :: rest) = xs.zip xs.tail ++ segments rest := by
  rfl

/-- 最近距离必须由真实线段取得，且没有更近的一段。 -/
theorem nearest_iff (xs : List (List Nat)) (f : Nat → Nat → Nat) (d : Nat) :
    nearest xs f = some d ↔
      (∃ p ∈ segments xs, f p.1 p.2 = d) ∧
      ∀ p ∈ segments xs, d ≤ f p.1 p.2 := by
  unfold nearest
  rw [List.min?_eq_some_iff, List.mem_map]
  constructor
  · rintro ⟨hit, lower⟩
    exact ⟨hit, fun p hp => lower _ (List.mem_map.mpr ⟨p, hp, rfl⟩)⟩
  · rintro ⟨hit, lower⟩
    refine ⟨hit, ?_⟩
    intro n hn
    obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hn
    exact lower p hp

/-- 在同一比例尺下，任一界线与两侧均可区分。 -/
theorem limits_iff (s d : Nat) :
    (locate s d = .baseline ↔ d = 0) ∧
    (locate s d = .territorialInterior ↔ 0 < d ∧ d < 12 * (s + 1)) ∧
    (locate s d = .territorialLimit ↔ d = 12 * (s + 1)) ∧
    (locate s d = .contiguousInterior ↔ 12 * (s + 1) < d ∧ d < 24 * (s + 1)) ∧
    (locate s d = .contiguousLimit ↔ d = 24 * (s + 1)) ∧
    (locate s d = .farther ↔ 24 * (s + 1) < d) := by
  unfold locate seaWidthNm outerLimitNm
  dsimp
  repeat' split
  all_goals simp <;> omega

/-- 毗连区宽度只加一次。从领海外界再走满带宽恰抵外界。 -/
theorem belt_extent (s excess : Nat) :
    let d := seaWidthNm * (s + 1) + excess
    (locate s d = .contiguousInterior ↔ 0 < excess ∧ excess < beltWidthNm * (s + 1)) ∧
    (locate s d = .contiguousLimit ↔ excess = beltWidthNm * (s + 1)) := by
  dsimp only
  rw [(limits_iff _ _).2.2.2.1, (limits_iff _ _).2.2.2.2.1]
  unfold seaWidthNm beltWidthNm
  omega

/-- 三点两段，跳过中点的捷径不参与测距，后一段也可能最近。 -/
theorem adjacent_min (a b c : Nat) (f : Nat → Nat → Nat) :
    nearest [[a,b,c]] f = some (min (f a b) (f b c)) := by
  rfl

/-- 给定完整测量，得到某一位置恰需公布成立且存在相应最近距离。 -/
theorem measured_iff (p : FactStatus) (xs : List (List Nat)) (s : Nat)
    (f : Nat → Nat → Nat) (z : Position) :
    assess p xs s (some f) = .measured z ↔
      p = .established ∧ ∃ d, nearest xs f = some d ∧ locate s d = z := by
  cases p <;> cases h : nearest xs f <;> simp [assess, h]

/-- 进入毗连区内部须每段均远于十二海里，且至少一段近于二十四海里。 -/
theorem contiguous_iff (p : FactStatus) (xs : List (List Nat)) (s : Nat)
    (f : Nat → Nat → Nat) :
    assess p xs s (some f) = .measured .contiguousInterior ↔
      p = .established ∧
      (∀ e ∈ segments xs, 12 * (s + 1) < f e.1 e.2) ∧
      ∃ e ∈ segments xs, f e.1 e.2 < 24 * (s + 1) := by
  rw [measured_iff]
  constructor
  · rintro ⟨pub, d, hd, inside⟩
    obtain ⟨⟨e, he, eq⟩, lower⟩ := (nearest_iff xs f d).mp hd
    obtain ⟨lo, hi⟩ := (limits_iff s d).2.2.2.1.mp inside
    exact ⟨pub, fun a ha => Nat.lt_of_lt_of_le lo (lower a ha), e, he, eq.symm ▸ hi⟩
  · rintro ⟨pub, allFar, e, he, near⟩
    cases h : nearest xs f with
    | none =>
      simp [nearest, List.min?_eq_none_iff] at h
      simp [h] at he
    | some d =>
      obtain ⟨⟨a, ha, eq⟩, lower⟩ := (nearest_iff xs f d).mp h
      exact ⟨pub, d, rfl, (limits_iff s d).2.2.2.1.mpr
        ⟨eq ▸ allFar a ha, Nat.lt_of_le_of_lt (lower e he) near⟩⟩

/-- 有完整测距函数时，孤立基点或空点列不能给出零距离。 -/
theorem pending_iff_no_segments (xs : List (List Nat)) (s : Nat) (f : Nat → Nat → Nat) :
    assess .established xs s (some f) = .pending ↔ segments xs = [] := by
  cases h : nearest xs f with
  | none =>
    simp [nearest, List.min?_eq_none_iff] at h
    simp [assess, nearest, h]
  | some d =>
    obtain ⟨⟨a, ha, _⟩, _⟩ := (nearest_iff xs f d).mp h
    have ne : segments xs ≠ [] := by
      intro he
      simp [he] at ha
    simp [assess, h, ne]

theorem evidence_gap (xs : List (List Nat)) (s : Nat) (m : Option (Nat → Nat → Nat)) :
    assess .undetermined xs s m = .pending ∧
    assess .negated xs s m = .sourceRejected ∧
    assess .established xs s none = .pending ∧
    assess .established [] s m = .pending := by
  cases m <;> exact ⟨rfl, rfl, rfl, rfl⟩

/-- 两组独立的完整输入。第二组最近段在第二列，决定所落界线。 -/
example :
    let f := fun (a _ : Nat) => if a = 1 then 24 else 12
    assess .established [[1,2]] 0 (some f) = .measured .contiguousLimit ∧
    assess .established [[1,2],[3,4]] 0 (some f) = .measured .territorialLimit := by
  decide

/-- 较远段恰在二十四海里处时，须先看另一段是否更近。 -/
example :
    let sample := fun (n : Nat) => assess .established [[1,2,3]] 9
      (some fun a _ => if a = 1 then 240 else n)
    sample 120 = .measured .territorialLimit ∧
    sample 239 = .measured .contiguousInterior ∧
    sample 241 = .measured .contiguousLimit ∧
    assess .undetermined [[1,2,3]] 9 (some fun _ _ => 120) = .pending ∧
    assess .negated [[1,2,3]] 9 none = .sourceRejected := by decide

/-- 第一段在二十四海里外，第二段在毗连区内部，虚构的跨点连线会误判。 -/
example :
    let f := fun (a b : Nat) => if a = 2 then 121 else if b = 3 then 90 else 241
    assess .established [[1,2,3]] 9 (some f) = .measured .contiguousInterior ∧
    assess .established [[1,2],[3,4]] 9 (some f) = .measured .farther ∧
    assess .established [[1,3]] 9 (some f) = .measured .territorialInterior := by
  decide

example :
    [0,119,120,121,239,240,241].map (locate 9) =
      [.baseline,.territorialInterior,.territorialLimit,.contiguousInterior,
       .contiguousInterior,.contiguousLimit,.farther] := by decide

end CnLaw.Semantics.TerritorialSea.Limits
