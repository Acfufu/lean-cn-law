import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国国籍法》第4至6条　出生时的中国国籍

1980年9月10日公布施行版。先分别计算两项国内依据及国外出生的原则与但书，
再比较所有仍可能成立的事实组合。只判断出生时的实体规则，手续与后续国籍变动另核。
-/

namespace CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth

open CnLaw CnLaw.LawSource CnLaw.LegalModel

/-- 出生时父母的法律状态。定居条件按相应条文核定，不能用外国籍一方的定居代替。
国籍不明须有相应认定，材料未齐时应列出备选事实。其他指已排除前三类及国籍不明。 -/
@[legal_model, legal_non_action] inductive Parents where
  | oneChinese (chineseParentSettledAbroad : Bool)
  | bothChinese (settlementConditionAbroad : Bool)
  | stateless (settledInChina : Bool)
  | nationalityUnclear (settledInChina : Bool)
  | other
  deriving DecidableEq, Repr

/-- 外国国籍的取得时点。后两种情形在出生时均无外国国籍。 -/
@[legal_model, legal_non_action] inductive ForeignNationality where
  | atBirth | laterOnly | never
  deriving DecidableEq, Repr

attribute [legal_auxiliary "仅表示已排除第四至六条所列父母身份后的剩余情形"] Parents.other
attribute [legal_auxiliary "用于区分出生后才取得与从未取得，均为出生即具有外国国籍的反面样本"]
  ForeignNationality.laterOnly ForeignNationality.never

/-- 每个情形均是完整假设。出生地在中国或外国的归类由外部核定。 -/
@[legal_model] structure Birth where
  inChina : Bool
  parents : Parents
  foreignStatus : ForeignNationality
  deriving DecidableEq, Repr

/-- 未命中三条中的任何依据与第五条明确排除具有不同效力。 -/
@[legal_model, legal_non_action] inductive Conclusion where
  | chinese | excludedByProviso | noRule
  deriving DecidableEq, Repr

attribute [legal_auxiliary "仅标记三条均未给出结论，防止误作第五条的明文排除"] Conclusion.noRule

@[legal_model] def domestic : LegalModel (Birth → Bool) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_02_005", "1980-09-10"⟩ (.ordinary 4) "1"
      "父母双方或一方为中国公民，本人出生在中国，具有中国国籍。")
    "在中国出生且至少一方为中国公民即符合本条。"
    "不引入第五条对外国出生的限制。"
    (fun b => b.inChina && match b.parents with
      | .oneChinese _ | .bothChinese _ => true
      | _ => false)

@[legal_model] def overseas : LegalModel (Birth → Conclusion) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_02_005", "1980-09-10"⟩ (.ordinary 5) "1"
      "父母双方或一方为中国公民，本人出生在外国，具有中国国籍；但父母双方或一方为中国公民并定居在外国，本人出生时即具有外国国籍的，不具有中国国籍。")
    "外国出生且有中国籍父母时，定居要件和出生即有外国国籍须同时成立才排除中国国籍。"
    "只核出生时点。双方为中国公民而定居情况不同时，定居要件的适用须外部核定。"
    (fun b => if b.inChina then .noRule else
      match b.parents with
      | .oneChinese settled | .bothChinese settled =>
        if settled && b.foreignStatus == .atBirth then .excludedByProviso else .chinese
      | _ => .noRule)
    (externalFacts := ["出生地、亲子关系、父母国籍及定居认定、依外国法取得国籍的时点。"])

@[legal_model] def domesticSettlement : LegalModel (Birth → Bool) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_02_005", "1980-09-10"⟩ (.ordinary 6) "1"
      "父母无国籍或国籍不明，定居在中国，本人出生在中国，具有中国国籍。")
    "无国籍和国籍不明两类均要求父母在中国定居且本人在中国出生。"
    "父母整体身份的归类另核，不能从未提交国籍证明直接推定。"
    (fun b => b.inChina && match b.parents with
      | .stateless settled | .nationalityUnclear settled => settled
      | _ => false)

/-- 按出生地汇合三条。国内两项任一成立即可。 -/
@[legal_model] def atBirth : LegalModel (Birth → Conclusion) :=
  LegalModel.literal domestic.reading.source
    "国内出生合并第四条与第六条，国外出生适用第五条及其但书。"
    "三条均未命中时不作否定国籍的推论。"
    (fun b => if domestic.expected b || domesticSettlement.expected b then .chinese
      else overseas.expected b)
    (methods := [.literal, .systematic])
    (supporting := [.related overseas.reading.source "国外出生及除外情形。",
      .related domesticSettlement.reading.source "国内出生的另一项依据。"])

/-- 非空备选情形须穷尽未排除的组合。结论不一致时保留待核。 -/
@[legal_model] def consensus : LegalModel (Birth → List Birth → Option Conclusion) :=
  atBirth.withExpected (fun first rest =>
    let answer := atBirth.expected first
    if rest.all (fun b => decide (atBirth.expected b = answer)) then some answer else none)
    "所有备选事实得出相同结论时才给出该结论。"
    "备选组合由外部提供，未核事实不能按否定处理。"

/-- 在中国出生的两条路径可穷尽刻画，任一命中即排除第五条干预。 -/
theorem domestic_iff (p : Parents) (f : ForeignNationality) :
    (atBirth.expected ⟨true, p, f⟩ = .chinese ↔
      (∃ s, p = .oneChinese s ∨ p = .bothChinese s) ∨
        p = .stateless true ∨ p = .nationalityUnclear true) ∧
    atBirth.expected ⟨true, p, f⟩ ≠ .excludedByProviso := by
  cases p <;> simp [atBirth, domestic, domesticSettlement, overseas, LegalModel.literal] <;> split <;> simp

/-- 单独适用第五条时，中国出生不产生结论，外国出生与合并判断一致。 -/
theorem overseas_scope (p : Parents) (f : ForeignNationality) :
    overseas.expected ⟨true, p, f⟩ = .noRule ∧
    overseas.expected ⟨false, p, f⟩ = atBirth.expected ⟨false, p, f⟩ := by
  constructor
  · rfl
  · rfl

/-- 第五条是三条中唯一明文否定的路径，且必须在出生当时已有外国国籍。 -/
theorem exclusion_iff (b : Birth) :
    atBirth.expected b = .excludedByProviso ↔
      b.inChina = false ∧ (b.parents = .oneChinese true ∨ b.parents = .bothChinese true) ∧
        b.foreignStatus = .atBirth := by
  obtain ⟨place, p, f⟩ := b
  cases place <;> cases p <;> cases f <;>
    simp [atBirth, domestic, domesticSettlement, overseas, LegalModel.literal] <;> split <;> simp

theorem overseas_iff (p : Parents) (f : ForeignNationality) :
    atBirth.expected ⟨false, p, f⟩ = .chinese ↔
      ∃ s, (p = .oneChinese s ∨ p = .bothChinese s) ∧
        (s = false ∨ f ≠ .atBirth) := by
  cases p <;> cases f <;> simp [atBirth, domestic, domesticSettlement, overseas, LegalModel.literal]

/-- 第六条两类父母的在华定居条件不可省略，亦不可跨出生地套用。 -/
theorem settlement_boundary (here settled : Bool) (f : ForeignNationality) :
    let answer : Conclusion := if here && settled then .chinese else .noRule
    atBirth.expected ⟨here, .stateless settled, f⟩ = answer ∧
    atBirth.expected ⟨here, .nationalityUnclear settled, f⟩ = answer := by
  cases here <;> cases settled <;> exact ⟨rfl, rfl⟩

theorem consensus_iff (first : Birth) (rest : List Birth) (c : Conclusion) :
    consensus.expected first rest = some c ↔
      ∀ b ∈ first :: rest, atBirth.expected b = c := by
  change (if rest.all (fun b => decide (atBirth.expected b = atBirth.expected first))
    then some (atBirth.expected first) else none) = some c ↔ _
  simp only [List.all_eq_true, decide_eq_true_eq, List.forall_mem_cons]
  split
  · rename_i h
    simp only [Option.some.injEq]
    exact ⟨fun e => ⟨e, fun b hb => (h b hb).trans e⟩, And.left⟩
  · rename_i h
    exact iff_of_false (by simp) (fun ⟨e, all⟩ => h (fun b hb => (all b hb).trans e.symm))

theorem pending_iff (first : Birth) (rest : List Birth) :
    consensus.expected first rest = none ↔
      ∃ b ∈ rest, atBirth.expected b ≠ atBirth.expected first := by
  simp [consensus, LegalModel.withExpected, List.all_eq_true]

/-- 国外出生且仅一方是中国公民。该方定居与否未查明时，只有出生即有外国国籍会使结论分叉。 -/
theorem settlement_pending (f : ForeignNationality) :
    consensus.expected ⟨false, .oneChinese true, f⟩ [⟨false, .oneChinese false, f⟩] =
      if f = .atBirth then none else some .chinese := by
  cases f <;> decide

-- 国外出生，中国籍一方定居条件已成立。晚一天取得也不能替代出生即取得。
example : atBirth.expected ⟨false, .oneChinese true, .laterOnly⟩ = .chinese := by decide
example : atBirth.expected ⟨false, .oneChinese true, .atBirth⟩ = .excludedByProviso := by decide

-- 出生地待核，其他事实相同。只有但书可能改变结论时才需在这两种情形之间继续查证。
example : consensus.expected ⟨true, .bothChinese true, .atBirth⟩
    [⟨false, .bothChinese true, .atBirth⟩] = none := by decide
example : consensus.expected ⟨true, .bothChinese false, .atBirth⟩
    [⟨false, .bothChinese false, .atBirth⟩] = some .chinese := by decide

-- 缺少父母国籍材料时仍可能属于其他类别，不能径取第六条。
example : consensus.expected ⟨true, .nationalityUnclear true, .never⟩
    [⟨true, .other, .never⟩] = none := by decide

/-- 对照第四条与第六条各自的入口，防止合并结果掩盖依据错置。 -/
theorem domestic_sources (b : Birth) :
    (domestic.expected b = true ↔ b.inChina = true ∧
      ∃ s, b.parents = .oneChinese s ∨ b.parents = .bothChinese s) ∧
    (domesticSettlement.expected b = true ↔ b.inChina = true ∧
      (b.parents = .stateless true ∨ b.parents = .nationalityUnclear true)) := by
  obtain ⟨place, p, f⟩ := b
  cases p <;> simp [domestic, domesticSettlement, LegalModel.literal]

/-- 若无中国籍父母，国外出生不适用第五条。国内出生仍需核对第六条。 -/
theorem no_rule_iff (b : Birth) :
    atBirth.expected b = .noRule ↔
      (∀ s, b.parents ≠ .oneChinese s ∧ b.parents ≠ .bothChinese s) ∧
      (b.inChina = false ∨
        (b.parents ≠ .stateless true ∧ b.parents ≠ .nationalityUnclear true)) := by
  obtain ⟨place, p, f⟩ := b
  cases place <;> cases p <;>
    simp [atBirth, domestic, domesticSettlement, overseas, LegalModel.literal] <;>
    split <;> simp_all

/-! ## 各条第一款的结构化记录

三条的事项均为肯定表述。第五条例外单列在例外字段，否定效果另在原文映射中保留。 -/

@[legal_model, legal_non_action] inductive Clause where
  | chineseParent | bornHere | bornAbroad
  | nationality (result : Conclusion)
  | settledChineseParent (both one : Parents)
  | foreignAtBirth (timing : ForeignNationality)
  | exclusion (result : Conclusion)
  | statelessOrUnclear
  | settledHere (stateless unclear : Parents)
  deriving DecidableEq, Repr

@[legal_model] def domesticText : LegalModel (List Clause) :=
  domestic.withExpected [.chineseParent, .bornHere, .nationality .chinese]

@[legal_model] def domesticMap : EnumerationMapping domesticText :=
  domesticText.mapAtoms [("父母双方或一方为中国公民", .chineseParent),
    ("本人出生在中国", .bornHere), ("具有中国国籍", .nationality .chinese)]

@[norm_projection] def domesticProjection : EnumerationProjection domesticText :=
  domesticMap.statement .composition "本人"
    (decode := domesticMap.decodeSplit "，" "父母双方或一方为中国公民，本人出生在中国，")
    (prerequisites := ["父母双方或一方为中国公民", "本人出生在中国"])
    (proceduralTiming := some "出生时")
    (wrongActors := ["父母"])
    (variants := [(fun s => "不" ++ s, none)])

@[legal_model] def overseasText : LegalModel (List Clause) :=
  overseas.withExpected [.chineseParent, .bornAbroad, .nationality .chinese,
    .settledChineseParent (.bothChinese true) (.oneChinese true),
    .foreignAtBirth .atBirth, .exclusion .excludedByProviso]

@[legal_model] def overseasMap : EnumerationMapping overseasText :=
  overseasText.mapAtoms [("父母双方或一方为中国公民", .chineseParent),
    ("本人出生在外国", .bornAbroad), ("具有中国国籍", .nationality .chinese),
    ("但父母双方或一方为中国公民并定居在外国", .settledChineseParent (.bothChinese true) (.oneChinese true)),
    ("本人出生时即具有外国国籍的", .foreignAtBirth .atBirth), ("不具有中国国籍", .exclusion .excludedByProviso)]

@[norm_projection] def overseasProjection : EnumerationProjection overseasText :=
  overseasMap.statement .composition "本人"
    (decode := overseasMap.decodeSplit "，" "父母双方或一方为中国公民，本人出生在外国，"
      "，但父母双方或一方为中国公民并定居在外国，本人出生时即具有外国国籍的，不具有中国国籍")
    (prerequisites := ["父母双方或一方为中国公民", "本人出生在外国"])
    (exceptions := ["父母双方或一方为中国公民并定居在外国，本人出生时即具有外国国籍的"])
    (proceduralTiming := some "出生时")
    (wrongActors := ["父母"])
    (variants := [(fun s => s.replace "中国" "外国", none)])

@[legal_model] def settlementText : LegalModel (List Clause) :=
  domesticSettlement.withExpected [.statelessOrUnclear, .settledHere (.stateless true) (.nationalityUnclear true),
    .bornHere, .nationality .chinese]

@[legal_model] def settlementMap : EnumerationMapping settlementText :=
  settlementText.mapAtoms [("父母无国籍或国籍不明", .statelessOrUnclear),
    ("定居在中国", .settledHere (.stateless true) (.nationalityUnclear true)),
    ("本人出生在中国", .bornHere), ("具有中国国籍", .nationality .chinese)]

@[norm_projection] def settlementProjection : EnumerationProjection settlementText :=
  settlementMap.statement .composition "本人"
    (decode := settlementMap.decodeSplit "，" "父母无国籍或国籍不明，定居在中国，本人出生在中国，")
    (prerequisites := ["父母无国籍或国籍不明", "父母定居在中国", "本人出生在中国"])
    (proceduralTiming := some "出生时")
    (wrongActors := ["父母"])
    (variants := [(fun s => "不" ++ s, none)])

end CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth
