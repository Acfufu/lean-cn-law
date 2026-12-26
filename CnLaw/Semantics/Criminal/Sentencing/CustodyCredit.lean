import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.TemporalValidity
import Std.Data.HashSet.Lemmas

/-!
《中华人民共和国刑法》（2023 年修正，2024-03-01 施行）第 41、44、47 条。
《刑法》总则与全国逐条语料采用 2023-12-29 版。只核算单一刑种已核定的日数，不从月数推算。
判决执行日是刑期的第一日，不再计为执行前羁押日。日期均为外部校验过的公历日键，
只按先后比较，不直接对日期做加减。同日重复记录算一日，监视居住及已折抵日另行核实。
本表只处理先行羁押。指定居所监视居住依刑事诉讼法第七十六条另算。
-/
namespace CnLaw.Semantics.CriminalCustodyCredit

open CnLaw
open CnLaw.TemporalValidity (Day)

@[legal_model, legal_non_action] inductive Kind where
  | control | detention | fixed
  deriving Repr, DecidableEq

/-- 同一核算范围内已核实的日期。监视居住和已用日期按日排除，冲突须另核。 -/
@[legal_model] structure Ledger where
  execution : Day
  custody : List Day
  residential : List Day
  credited : List Day

/-- 只使用集合成员及基数，不依赖哈希表枚举顺序。 -/
@[legal_model] def eligible (l : Ledger) : List Day :=
  (Std.HashSet.ofList (l.custody.filter fun d =>
    decide (d < l.execution ∧ d ∉ l.residential ∧ d ∉ l.credited))).toList

theorem eligible_iff (l : Ledger) (d : Day) :
    d ∈ eligible l ↔ d ∈ l.custody ∧ d < l.execution ∧
      d ∉ l.residential ∧ d ∉ l.credited := by
  simp [eligible, Std.HashSet.mem_toList, Std.HashSet.mem_ofList]

theorem eligible_nodup (l : Ledger) : (eligible l).Nodup := by
  unfold eligible
  generalize Std.HashSet.ofList (_ : List Day) = s
  simpa [List.Nodup] using (Std.HashSet.distinct_toList (m := s))

/-- 换算单位为刑期日。 -/
@[legal_model] def converted (k : Kind) (days : Nat) : Nat :=
  match k with
  | .control => 2 * days
  | .detention | .fixed => days

@[legal_model] structure Balance where
  applied : Nat
  remaining : Nat
  excess : Nat
  deriving Repr, DecidableEq

/-- 日数算术允许零值；超额仅供核验。 -/
@[legal_model] def balance (k : Kind) (term days : Nat) : Balance :=
  let raw := converted k days
  ⟨min term raw, term - raw, raw - term⟩

@[legal_model] def assess (k : Kind) (term : Nat) (l : Ledger) : Balance :=
  balance k term (eligible l).length

/-- 第41条的管制折抵，输入为本次折抵前的刑期日数及已经核实的日期清单。 -/
@[legal_model] def art41Credit : LegalModel (Nat → Ledger → Balance) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_08_001", "2023-12-29"⟩ (.ordinary 41) "1"
      "管制的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日。")
    "管制从判决执行之日起算，执行前先行羁押一日折抵刑期二日。"
    "仅核算同一管制刑期的日数，超额单列供核实，不推定抵充其他刑期或赔偿。"
    (assess .control)
    (externalFacts := ["刑期、判决执行日、记录是否完整及每个日期的羁押性质、归属和既往折抵情况。"])

/-- 第44条的拘役折抵，输入为本次折抵前的刑期日数及已经核实的日期清单。 -/
@[legal_model] def art44Credit : LegalModel (Nat → Ledger → Balance) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_08_001", "2023-12-29"⟩ (.ordinary 44) "1"
      "拘役的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日。")
    "拘役从判决执行之日起算，执行前先行羁押一日折抵刑期一日。"
    "仅核算同一拘役刑期的日数，超额单列供核实，不推定抵充其他刑期或赔偿。"
    (assess .detention)
    (externalFacts := ["刑期、判决执行日、记录是否完整及每个日期的羁押性质、归属和既往折抵情况。"])

/-- 第47条的有期徒刑折抵，输入为本次折抵前的刑期日数及已经核实的日期清单。 -/
@[legal_model] def art47Credit : LegalModel (Nat → Ledger → Balance) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_08_001", "2023-12-29"⟩ (.ordinary 47) "1"
      "有期徒刑的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日。")
    "有期徒刑从判决执行之日起算，执行前先行羁押一日折抵刑期一日。"
    "仅核算同一有期徒刑刑期的日数，超额单列供核实，不推定抵充其他刑期或赔偿。"
    (assess .fixed)
    (externalFacts := ["刑期、判决执行日、记录是否完整及每个日期的羁押性质、归属和既往折抵情况。"])

theorem conservation (k : Kind) (t n : Nat) :
    (balance k t n).applied + (balance k t n).remaining = t ∧
    (balance k t n).applied + (balance k t n).excess = converted k n := by
  simp only [balance]
  omega

theorem remaining_antitone (k : Kind) (t a b : Nat) (h : a ≤ b) :
    (balance k t b).remaining ≤ (balance k t a).remaining := by
  cases k <;> simp only [balance, converted] <;> omega

/-- 同一执行日和排除清单下，补录羁押日期不会增加余刑。 -/
theorem additional_dates (k : Kind) (t : Nat) (l : Ledger) (more : List Day) :
    (assess k t { l with custody := l.custody ++ more }).remaining ≤
      (assess k t l).remaining := by
  apply remaining_antitone
  apply (eligible_nodup l).length_le_of_subset
  intro d hd
  simp only [eligible_iff, List.mem_append] at *
  exact ⟨Or.inl hd.1, hd.2⟩

/-- 任意重排或重复登记均不改变核算结果。 -/
theorem same_dates (k : Kind) (t : Nat) (l : Ledger) (xs : List Day)
    (h : ∀ d, d ∈ xs ↔ d ∈ l.custody) :
    assess k t { l with custody := xs } = assess k t l := by
  unfold assess
  apply congrArg (balance k t)
  apply List.Perm.length_eq
  apply (List.perm_ext_iff_of_nodup (eligible_nodup _) (eligible_nodup _)).mpr
  intro d
  simp only [eligible_iff, h]

theorem thresholds (k : Kind) (t n : Nat) :
    ((balance k t n).remaining = 0 ↔ (if k = .control then (t + 1) / 2 else t) ≤ n) ∧
    (0 < (balance k t n).excess ↔ (if k = .control then t / 2 else t) < n) := by
  cases k <;> simp [balance, converted] <;> omega

theorem zero_custody (k : Kind) (t : Nat) : balance k t 0 = ⟨0, t, 0⟩ := by
  cases k <;> simp [balance, converted]

theorem zero_term (k : Kind) (n : Nat) :
    balance k 0 n = ⟨0, 0, converted k n⟩ := by simp [balance]

theorem worked_examples :
    balance .control 120 61 = ⟨120, 0, 2⟩ ∧
    balance .detention 120 61 = ⟨61, 59, 0⟩ ∧
    balance .fixed 365 61 = ⟨61, 304, 0⟩ := by decide

/-! ## 从原始清单核对三项日数 -/

@[legal_auxiliary "证明按日去重后的清单不含重复项，不依赖哈希表的遍历顺序"]
private theorem distinct_dates (ds : List Day) : ds.eraseDups.Nodup := by
  cases ds with
  | nil => simp
  | cons d ds =>
    rw [List.eraseDups_cons, List.nodup_cons]
    exact ⟨by simp, distinct_dates _⟩
termination_by ds.length
decreasing_by exact Nat.lt_succ_of_le (List.length_filter_le _ _)

/-- 与逐日人工核对一致。先去重，再数执行日前未被排除的日期。 -/
theorem eligible_count (l : Ledger) :
    (eligible l).length = l.custody.eraseDups.countP
      (fun d => decide (d < l.execution ∧ d ∉ l.residential ∧ d ∉ l.credited)) := by
  rw [List.countP_eq_length_filter]
  apply List.Perm.length_eq
  apply (List.perm_ext_iff_of_nodup (eligible_nodup l)
    (List.Pairwise.filter _ (distinct_dates l.custody))).mpr
  intro d
  simp [eligible_iff]

/-- 执行当日、其后日期、监视居住日、已抵日和重复登记都不改变三项结果。 -/
theorem excluded_date (k : Kind) (t : Nat) (l : Ledger) (d : Day)
    (h : l.execution ≤ d ∨ d ∈ l.residential ∨ d ∈ l.credited ∨ d ∈ l.custody) :
    assess k t {l with custody := d :: l.custody} = assess k t l := by
  unfold assess
  apply congrArg (balance k t)
  apply List.Perm.length_eq
  apply (List.perm_ext_iff_of_nodup (eligible_nodup _) (eligible_nodup _)).mpr
  intro x
  simp only [eligible_iff, List.mem_cons]
  constructor
  · rintro ⟨rfl | hm, lt, nr, nc⟩
    · rcases h with ge | hr | hc | hm
      · exact False.elim (Nat.not_lt.mpr ge lt)
      · exact False.elim (nr hr)
      · exact False.elim (nc hc)
      · exact ⟨hm, lt, nr, nc⟩
    · exact ⟨hm, lt, nr, nc⟩
  · exact fun ⟨hm, hrest⟩ => ⟨.inr hm, hrest⟩

/-- 第41条，管制按一日折抵二日。依次核对实际折抵、剩余和超额。 -/
theorem art41_assessment (t : Nat) (l : Ledger) :
    let n := l.custody.eraseDups.countP
      (fun d => decide (d < l.execution ∧ d ∉ l.residential ∧ d ∉ l.credited))
    art41Credit.expected t l = ⟨min t (2 * n), t - 2 * n, 2 * n - t⟩ := by
  simp only [art41Credit, LegalModel.literal, assess, balance, converted, eligible_count]

/-- 第44条，拘役按一日折抵一日。依次核对实际折抵、剩余和超额。 -/
theorem art44_assessment (t : Nat) (l : Ledger) :
    let n := l.custody.eraseDups.countP
      (fun d => decide (d < l.execution ∧ d ∉ l.residential ∧ d ∉ l.credited))
    art44Credit.expected t l = ⟨min t n, t - n, n - t⟩ := by
  simp only [art44Credit, LegalModel.literal, assess, balance, converted, eligible_count]

/-- 第47条，有期徒刑按一日折抵一日。依次核对实际折抵、剩余和超额。 -/
theorem art47_assessment (t : Nat) (l : Ledger) :
    let n := l.custody.eraseDups.countP
      (fun d => decide (d < l.execution ∧ d ∉ l.residential ∧ d ∉ l.credited))
    art47Credit.expected t l = ⟨min t n, t - n, n - t⟩ := by
  simp only [art47Credit, LegalModel.literal, assess, balance, converted, eligible_count]

/-- 只剩五日或四日待抵的算例。2、3、4 日共三日符合条件。1 日已抵，5 日为监视居住，6 日开始执行。 -/
example :
    let l : Ledger := ⟨20260306,
      [20260301, 20260302, 20260302, 20260303, 20260304, 20260305, 20260306, 20260307],
      [20260305], [20260301]⟩
    art41Credit.expected 5 l = ⟨5, 0, 1⟩ ∧
    art44Credit.expected 5 l = ⟨3, 2, 0⟩ ∧ art47Credit.expected 4 l = ⟨3, 1, 0⟩ := by
  simp only [art41_assessment, art44_assessment, art47_assessment]
  decide

/-! ## 核对各条的刑种、起算点与折抵比例

第47条的全国抽取记录改述了主体与事项，另列“判处有期徒刑”为条件。
以下投影按抽取字段逐项核对，法条引文仍逐字取自原文。
-/

@[legal_model] def art41Kind : LegalModel (List Kind) :=
  art41Credit.withExpected [.control]
    "第41条以判决执行日为界，先行羁押一日折抵管制刑期二日。"
    "刑种决定 assess 采用的换算比例，执行前日期由 eligible 筛选。"

@[legal_model] def art41Mapping : LegalModel.EnumerationMapping art41Kind :=
  art41Kind.mapSingleExplicit
    "管制的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日。" [.control]

@[norm_projection] def art41Projection : LegalModel.EnumerationProjection art41Kind :=
  { relation := .procedure
    actor := "管制的刑期"
    prerequisites := []
    proceduralTiming := some "从判决执行之日起"
    quantityConstraint := some "羁押一日折抵刑期二日"
    decode := art41Mapping.decodeExact
      "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日"
      "管制的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日。"
    auditModelOmissions := true }

/-- 第41条的抽取事项解出管制，再按该刑种核算，结果与条文模型逐项相同。 -/
theorem art41_source (t : Nat) (l : Ledger) :
    art41Credit.provision = ⟨.registered "cn_08_001", "2023-12-29", 41, "1"⟩ ∧
    let clause := "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日"
    art41Projection.decode clause = some [.control] ∧
    (art41Projection.decode clause).map (List.map (fun k => assess k t l)) =
      some [art41Credit.expected t l] := by
  refine ⟨by decide, ?_⟩
  dsimp only
  have dec : art41Projection.decode "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日" = some [.control] := by decide +kernel
  exact ⟨dec, by rw [dec]; rfl⟩

@[legal_model] def art44Kind : LegalModel (List Kind) :=
  art44Credit.withExpected [.detention]
    "第44条以判决执行日为界，先行羁押一日折抵拘役刑期一日。"
    "刑种决定 assess 采用的换算比例，执行前日期由 eligible 筛选。"

@[legal_model] def art44Mapping : LegalModel.EnumerationMapping art44Kind :=
  art44Kind.mapSingleExplicit
    "拘役的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日。" [.detention]

@[norm_projection] def art44Projection : LegalModel.EnumerationProjection art44Kind :=
  { relation := .procedure
    actor := "拘役的刑期"
    prerequisites := []
    proceduralTiming := some "从判决执行之日起"
    quantityConstraint := some "羁押一日折抵刑期一日"
    decode := art44Mapping.decodeExact
      "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日"
      "拘役的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日。"
    auditModelOmissions := true }

/-- 第44条的抽取事项解出拘役，再按该刑种核算，结果与条文模型逐项相同。 -/
theorem art44_source (t : Nat) (l : Ledger) :
    art44Credit.provision = ⟨.registered "cn_08_001", "2023-12-29", 44, "1"⟩ ∧
    let clause := "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日"
    art44Projection.decode clause = some [.detention] ∧
    (art44Projection.decode clause).map (List.map (fun k => assess k t l)) =
      some [art44Credit.expected t l] := by
  refine ⟨by decide, ?_⟩
  dsimp only
  have dec : art44Projection.decode "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日" = some [.detention] := by decide +kernel
  exact ⟨dec, by rw [dec]; rfl⟩

@[legal_model] def art47Kind : LegalModel (List Kind) :=
  art47Credit.withExpected [.fixed]
    "第47条以判决执行日为界，先行羁押一日折抵有期徒刑刑期一日。"
    "刑种决定 assess 采用的换算比例，执行前日期由 eligible 筛选。"

@[legal_model] def art47Mapping : LegalModel.EnumerationMapping art47Kind :=
  art47Kind.mapSingleExplicit
    "有期徒刑的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日。" [.fixed]

@[norm_projection] def art47Projection : LegalModel.EnumerationProjection art47Kind :=
  { relation := .procedure
    actor := "有期徒刑罪犯"
    prerequisites := ["判处有期徒刑"]
    proceduralTiming := some "判决执行之日"
    quantityConstraint := some "羁押一日折抵刑期一日"
    decode := art47Mapping.decodeExact
      "刑期从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日"
      "有期徒刑的刑期，从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日。"
    auditModelOmissions := true }

/-- 第47条的抽取事项解出有期徒刑，再按该刑种核算，结果与条文模型逐项相同。 -/
theorem art47_source (t : Nat) (l : Ledger) :
    art47Credit.provision = ⟨.registered "cn_08_001", "2023-12-29", 47, "1"⟩ ∧
    let clause := "刑期从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日"
    art47Projection.decode clause = some [.fixed] ∧
    (art47Projection.decode clause).map (List.map (fun k => assess k t l)) =
      some [art47Credit.expected t l] := by
  refine ⟨by decide, ?_⟩
  dsimp only
  have dec : art47Projection.decode "刑期从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日" = some [.fixed] := by decide +kernel
  exact ⟨dec, by rw [dec]; rfl⟩

-- 只有管制的比率是 1:2。把主体保留、仅调换比率也必须拒绝。
example :
    art41Projection.decode "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期一日" = none ∧
    art44Projection.decode "从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日" = none ∧
    art47Projection.decode "刑期从判决执行之日起计算；判决执行以前先行羁押的，羁押一日折抵刑期二日" = none := by
  decide +kernel

end CnLaw.Semantics.CriminalCustodyCredit
