import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国电影产业促进法》第五章罚则档次

2016-11-07 第十二届全国人民代表大会常务委员会第二十四次会议通过，
依第六十条自 2017-03-01 起施行，现行文本未经修正。官方文本：
http://www.npc.gov.cn/npc/c2/c12435/201905/t20190521_274572.html

本专题覆盖第47、48、49、50、51、52条的罚款档次。共同结构是：

- 违法所得达到法定临界值（多数为五万元，第51条第1款为五十万元）时，
  按违法所得的一定倍数区间处罚，倍数区间两端均含；
- 未达到临界值时，按定额上限处罚（第51条第1款另有定额下限），
  第47、48、49、50、52条的定额罚款为“可以并处”。

第47、48、52条的档次完全相同，第49、50条倍数不同；同一档次只在首次
出现处登记，其余条款在双语映射中交叉引用，不重复登记同一通用结论。

第51条第1款的定额条款没有“违法所得不足五十万元的”限定，达到五十万元后
文义上仍可适用。本模块并列建模“替换”与“并罚”两种读法并证明其分歧，
不作有权解释。

金额一律以“分”为单位（1 元 = 100 分）。本专题只核对普通罚款数额，
不涵盖取缔、没收、吊销许可证、停业整顿、从业禁止、从重处罚及程序合法性。
-/

namespace CnLaw.Semantics.FilmIndustry
open CnLaw CnLaw.Organization

/-! ## 一、通用罚则档次 -/

/-- 罚则档次参数：临界违法所得、倍数区间、定额区间及其是否可选。
`flatOptional = true` 表示“可以并处”，此时 0 表示不处罚款。 -/
@[legal_model] structure FineScheme where
  thresholdFen : Nat
  lowMultiple : Nat
  highMultiple : Nat
  flatFloorFen : Nat
  flatCeilingFen : Nat
  flatOptional : Bool

/-- 未达临界值时的定额罚款：定额区间内，或（可选时）不处罚款。 -/
@[legal_model] def flatAllows (s : FineScheme) (fen : Nat) : Prop :=
  (s.flatFloorFen ≤ fen ∧ fen ≤ s.flatCeilingFen) ∨ (s.flatOptional = true ∧ fen = 0)

/-- 达到临界值时的倍数罚款：`lowMultiple × 违法所得 ≤ 罚款 ≤ highMultiple × 违法所得`。 -/
@[legal_model] def multiplierAllows (s : FineScheme) (gains fen : Nat) : Prop :=
  s.lowMultiple * gains ≤ fen ∧ fen ≤ s.highMultiple * gains

/-- 按违法所得选择定额或倍数档次的普通罚款。 -/
@[legal_model] def admissible (s : FineScheme) (gains fen : Nat) : Prop :=
  if s.thresholdFen ≤ gains then multiplierAllows s gains fen else flatAllows s fen

/-- 两种档次的完整分支：达到临界值只看倍数区间，未达到只看定额区间。 -/
theorem admissible_iff (s : FineScheme) (g n : Nat) :
    admissible s g n ↔
      (s.thresholdFen ≤ g ∧ s.lowMultiple * g ≤ n ∧ n ≤ s.highMultiple * g) ∨
      (g < s.thresholdFen ∧ flatAllows s n) := by
  unfold admissible
  by_cases h : s.thresholdFen ≤ g
  · rw [ite_eq_left h]
    constructor
    · intro hm
      exact Or.inl ⟨h, hm⟩
    · rintro (⟨_, hm⟩ | ⟨hlt, _⟩)
      · exact hm
      · exact absurd h (Nat.not_le.mpr hlt)
  · rw [ite_eq_right h]
    constructor
    · intro hf
      exact Or.inr ⟨Nat.lt_of_not_ge h, hf⟩
    · rintro (⟨hge, _⟩ | ⟨_, hf⟩)
      · exact absurd hge h
      · exact hf

/-- 定额下限为 0 且为“可以并处”时，定额档即“不超过上限”，0 亦在内。 -/
theorem flatAllows_of_floor_zero_of_optional (s : FineScheme)
    (hfloor : s.flatFloorFen = 0) (hopt : s.flatOptional = true) (n : Nat) :
    flatAllows s n ↔ n ≤ s.flatCeilingFen := by
  unfold flatAllows
  rw [hfloor, hopt]
  constructor
  · rintro (⟨_, h⟩ | ⟨_, rfl⟩) <;> omega
  · intro h
    exact Or.inl ⟨Nat.zero_le n, h⟩

/-- 定额罚款为强制时，定额档即完整的上下限区间，下限为正时排除 0。 -/
theorem flatAllows_mandatory (s : FineScheme) (hopt : s.flatOptional = false) (n : Nat) :
    flatAllows s n ↔ s.flatFloorFen ≤ n ∧ n ≤ s.flatCeilingFen := by
  unfold flatAllows
  rw [hopt]
  simp

/-- 临界点处定额上限同时落入倍数区间：倍数下限等于定额上限时无档次真空。
该等式在下列各条中均成立，是立法数额彼此衔接的性质，不是对情节的判断。 -/
theorem overlap_at_threshold (s : FineScheme)
    (hlowHigh : s.lowMultiple ≤ s.highMultiple)
    (hcont : s.lowMultiple * s.thresholdFen = s.flatCeilingFen)
    (hfloor : s.flatFloorFen ≤ s.flatCeilingFen) :
    flatAllows s s.flatCeilingFen ∧ multiplierAllows s s.thresholdFen s.flatCeilingFen := by
  constructor
  · exact Or.inl ⟨hfloor, Nat.le_refl _⟩
  · constructor
    · omega
    · rw [← hcont]
      exact Nat.mul_le_mul_right _ hlowHigh

/-- 临界点处两档的交集至多一个数额：定额上限。 -/
theorem overlap_unique (s : FineScheme) (n : Nat)
    (hT : 0 < s.thresholdFen) (hlow : 0 < s.lowMultiple)
    (hcont : s.lowMultiple * s.thresholdFen = s.flatCeilingFen)
    (hf : flatAllows s n) (hm : multiplierAllows s s.thresholdFen n) :
    n = s.flatCeilingFen := by
  have hpos : 0 < s.lowMultiple * s.thresholdFen := Nat.mul_pos hlow hT
  have hge : s.lowMultiple * s.thresholdFen ≤ n := hm.1
  rcases hf with ⟨_, hle⟩ | ⟨_, hn0⟩
  · omega
  · omega

/-! ## 二、四组法定档次 -/

/-- 第47、48、52条：违法所得五万元以上处五至十倍；不足五万元可处二十五万元以下。 -/
@[legal_model] def tier5x10Cap25 : FineScheme :=
  ⟨5000000, 5, 10, 0, 25000000, true⟩

/-- 第49条：违法所得五万元以上处十至二十倍；不足五万元可处五十万元以下。 -/
@[legal_model] def tier10x20Cap50 : FineScheme :=
  ⟨5000000, 10, 20, 0, 50000000, true⟩

/-- 第50条：违法所得五万元以上处三至五倍；不足五万元可处十五万元以下。 -/
@[legal_model] def tier3x5Cap15 : FineScheme :=
  ⟨5000000, 3, 5, 0, 15000000, true⟩

/-- 第51条第1款：处五万元以上五十万元以下；违法所得五十万元以上处一至五倍。 -/
@[legal_model] def tier1x5Flat5to50 : FineScheme :=
  ⟨50000000, 1, 5, 5000000, 50000000, false⟩

/-! ### 第47条：擅自从事电影摄制、发行、放映 -/

@[legal_source] def art47 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 47, "1"⟩
  quotation := "违反本法规定擅自从事电影摄制、发行、放映活动的，由县级以上人民政府电影主管部门予以取缔，没收电影片和违法所得以及从事违法活动的专用工具、设备；违法所得五万元以上的，并处违法所得五倍以上十倍以下的罚款；没有违法所得或者违法所得不足五万元的，可以并处二十五万元以下的罚款。"

@[legal_model] def art47Model : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := art47
     methods := [.literal]
     conclusion := "违法所得五万元以上的，并处五至十倍罚款；没有违法所得或者不足五万元的，可以并处二十五万元以下罚款。"
     scopeNote := "仅第47条普通罚款数额；不涵盖取缔、没收工具设备、跨法竞合或从重处罚。"
     assumptions := ["违法所得与拟处罚款均以分为单位，区间两端均含。"]
     externalFacts := ["违法所得数额及拟处罚款数额。"] },
   admissible tier5x10Cap25⟩

/-- 第47条的完整档次，含“不足五万元”与“无违法所得”合并为同一分支。 -/
theorem art47_tier_iff (g n : Nat) :
    admissible tier5x10Cap25 g n ↔
      (5000000 ≤ g ∧ 5 * g ≤ n ∧ n ≤ 10 * g) ∨ (g < 5000000 ∧ n ≤ 25000000) := by
  rw [admissible_iff]
  have hf : flatAllows tier5x10Cap25 n ↔ n ≤ 25000000 :=
    flatAllows_of_floor_zero_of_optional tier5x10Cap25 rfl rfl n
  rw [hf]
  simp [tier5x10Cap25]

/- 临界值、倍数端点与定额上限的逐点检验（真/假）。 -/
example :
    admissible tier5x10Cap25 0 0 ∧
      admissible tier5x10Cap25 0 25000000 ∧
      ¬ admissible tier5x10Cap25 0 25000001 ∧
      admissible tier5x10Cap25 4999999 25000000 ∧
      ¬ admissible tier5x10Cap25 5000000 24999999 ∧
      admissible tier5x10Cap25 5000000 25000000 ∧
      admissible tier5x10Cap25 5000000 50000000 ∧
      ¬ admissible tier5x10Cap25 5000000 50000001 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (rw [art47_tier_iff]; omega)

/-! ### 第48条：许可证、批准或证明文件的非法取得或转让 -/

@[legal_source] def art48 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 48, "1"⟩
  quotation := "有下列情形之一的，由原发证机关吊销有关许可证、撤销有关批准或者证明文件；县级以上人民政府电影主管部门没收违法所得；违法所得五万元以上的，并处违法所得五倍以上十倍以下的罚款；没有违法所得或者违法所得不足五万元的，可以并处二十五万元以下的罚款："

@[legal_model] def art48Model : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := art48
     methods := [.literal]
     conclusion := "两种列举情形适用与第47条相同的五至十倍 / 二十五万元以下罚款档次。"
     scopeNote := "仅罚款档次；不涵盖吊销许可证、撤销批准或证明文件、没收违法所得。"
     assumptions := ["违法所得与拟处罚款均以分为单位，区间两端均含。"]
     externalFacts := ["第48条列举情形是否成立、违法所得及拟处罚款数额。"] },
   admissible tier5x10Cap25⟩

/-! ### 第49条：发行、放映无公映许可证电影等 -/

@[legal_source] def art49 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 49, "1"⟩
  quotation := "有下列情形之一的，由原发证机关吊销许可证；县级以上人民政府电影主管部门没收电影片和违法所得；违法所得五万元以上的，并处违法所得十倍以上二十倍以下的罚款；没有违法所得或者违法所得不足五万元的，可以并处五十万元以下的罚款："

@[legal_model] def art49Model : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := art49
     methods := [.literal]
     conclusion := "违法所得五万元以上的，并处十至二十倍罚款；不足五万元或无违法所得的，可以并处五十万元以下罚款。"
     scopeNote := "仅第49条普通罚款数额；不涵盖吊销许可证、没收电影片及违法所得。"
     assumptions := ["违法所得与拟处罚款均以分为单位，区间两端均含。"]
     externalFacts := ["第49条列举情形是否成立、违法所得及拟处罚款数额。"] },
   admissible tier10x20Cap50⟩

/-- 第49条的完整档次；倍数下限恰为定额上限。 -/
theorem art49_tier_iff (g n : Nat) :
    admissible tier10x20Cap50 g n ↔
      (5000000 ≤ g ∧ 10 * g ≤ n ∧ n ≤ 20 * g) ∨ (g < 5000000 ∧ n ≤ 50000000) := by
  rw [admissible_iff]
  have hf : flatAllows tier10x20Cap50 n ↔ n ≤ 50000000 :=
    flatAllows_of_floor_zero_of_optional tier10x20Cap50 rfl rfl n
  rw [hf]
  simp [tier10x20Cap50]

example :
    admissible tier10x20Cap50 0 0 ∧
      admissible tier10x20Cap50 0 50000000 ∧
      ¬ admissible tier10x20Cap50 0 50000001 ∧
      admissible tier10x20Cap50 4999999 50000000 ∧
      ¬ admissible tier10x20Cap50 5000000 49999999 ∧
      admissible tier10x20Cap50 5000000 50000000 ∧
      admissible tier10x20Cap50 5000000 100000000 ∧
      ¬ admissible tier10x20Cap50 5000000 100000001 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (rw [art49_tier_iff]; omega)

/-! ### 第50条：承接含禁止内容的境外电影洗印、加工、后期制作 -/

@[legal_source] def art50 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 50, "1"⟩
  quotation := "承接含有损害我国国家尊严、荣誉和利益，危害社会稳定，伤害民族感情等内容的境外电影的洗印、加工、后期制作等业务的，由县级以上人民政府电影主管部门责令停止违法活动，没收电影片和违法所得；违法所得五万元以上的，并处违法所得三倍以上五倍以下的罚款；没有违法所得或者违法所得不足五万元的，可以并处十五万元以下的罚款。情节严重的，由电影主管部门通报工商行政管理部门，由工商行政管理部门吊销营业执照。"

@[legal_model] def art50Model : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := art50
     methods := [.literal]
     conclusion := "违法所得五万元以上的，并处三至五倍罚款；不足五万元或无违法所得的，可以并处十五万元以下罚款。"
     scopeNote := "仅普通罚款数额；不涵盖责令停止、没收、通报及吊销营业执照。"
     assumptions := ["违法所得与拟处罚款均以分为单位，区间两端均含。"]
     externalFacts := ["承接业务及内容属性、违法所得、拟处罚款数额。"] },
   admissible tier3x5Cap15⟩

theorem art50_tier_iff (g n : Nat) :
    admissible tier3x5Cap15 g n ↔
      (5000000 ≤ g ∧ 3 * g ≤ n ∧ n ≤ 5 * g) ∨ (g < 5000000 ∧ n ≤ 15000000) := by
  rw [admissible_iff]
  have hf : flatAllows tier3x5Cap15 n ↔ n ≤ 15000000 :=
    flatAllows_of_floor_zero_of_optional tier3x5Cap15 rfl rfl n
  rw [hf]
  simp [tier3x5Cap15]

example :
    admissible tier3x5Cap15 0 0 ∧
      admissible tier3x5Cap15 0 15000000 ∧
      ¬ admissible tier3x5Cap15 0 15000001 ∧
      admissible tier3x5Cap15 4999999 15000000 ∧
      ¬ admissible tier3x5Cap15 5000000 14999999 ∧
      admissible tier3x5Cap15 5000000 15000000 ∧
      admissible tier3x5Cap15 5000000 25000000 ∧
      ¬ admissible tier3x5Cap15 5000000 25000001 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (rw [art50_tier_iff]; omega)

/-! ### 第51条第1款：扰乱电影市场秩序 -/

@[legal_source] def art51p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 51, "1"⟩
  quotation := "电影发行企业、电影院等有制造虚假交易、虚报瞒报销售收入等行为，扰乱电影市场秩序的，由县级以上人民政府电影主管部门责令改正，没收违法所得，处五万元以上五十万元以下的罚款；违法所得五十万元以上的，处违法所得一倍以上五倍以下的罚款。"

/-- 第51条第1款中定额档与倍数档的两种衔接方式。 -/
@[legal_model, legal_non_action] inductive Art51Reading where
  | replacement
  | cumulative

attribute [legal_auxiliary "仅用于选择第51条第1款两档罚款的衔接读法，条文未明列读法名称"]
  Art51Reading.replacement Art51Reading.cumulative

/-- 第51条第1款的定额档：违法所得不足五十万元时五万元至五十万元，0 不允许。 -/
theorem art51_tier_iff (g n : Nat) :
    admissible tier1x5Flat5to50 g n ↔
      (50000000 ≤ g ∧ g ≤ n ∧ n ≤ 5 * g) ∨
      (g < 50000000 ∧ 5000000 ≤ n ∧ n ≤ 50000000) := by
  rw [admissible_iff]
  have hf : flatAllows tier1x5Flat5to50 n ↔ 5000000 ≤ n ∧ n ≤ 50000000 :=
    flatAllows_mandatory tier1x5Flat5to50 rfl n
  rw [hf]
  simp [tier1x5Flat5to50]

example :
    ¬ admissible tier1x5Flat5to50 0 0 ∧
      admissible tier1x5Flat5to50 0 5000000 ∧
      admissible tier1x5Flat5to50 0 50000000 ∧
      ¬ admissible tier1x5Flat5to50 0 50000001 ∧
      admissible tier1x5Flat5to50 49999999 5000000 ∧
      ¬ admissible tier1x5Flat5to50 49999999 4999999 ∧
      ¬ admissible tier1x5Flat5to50 50000000 49999999 ∧
      admissible tier1x5Flat5to50 50000000 50000000 ∧
      admissible tier1x5Flat5to50 50000000 250000000 ∧
      ¬ admissible tier1x5Flat5to50 50000000 250000001 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (rw [art51_tier_iff]; omega)

/-- 临界点上定额上限同时是倍数下限。 -/
theorem art51_overlap_at_threshold :
    flatAllows tier1x5Flat5to50 50000000 ∧
      multiplierAllows tier1x5Flat5to50 50000000 50000000 :=
  overlap_at_threshold tier1x5Flat5to50 (by decide) rfl (by decide)

/-- 临界点上两档唯一共同的罚款数额为五十万元。 -/
theorem art51_overlap_unique (n : Nat)
    (hf : flatAllows tier1x5Flat5to50 n)
    (hm : multiplierAllows tier1x5Flat5to50 50000000 n) :
    n = 50000000 :=
  overlap_unique tier1x5Flat5to50 n (by decide) (by decide) rfl hf hm

/-- 并罚读法：定额条款无违法所得上限，达到五十万元后与倍数罚款并列适用。 -/
@[legal_model] def cumulative (s : FineScheme) (g n : Nat) : Prop :=
  flatAllows s n ∧ (s.thresholdFen ≤ g → multiplierAllows s g n)

@[legal_model] def art51Model : LegalModel (Art51Reading → Nat → Nat → Prop) :=
  ⟨{ source := art51p1
     methods := [.literal]
     conclusion := "替换读法下，违法所得不足五十万元时处五万元至五十万元罚款，达到或超过五十万元时改用一至五倍档。并罚读法因定额条款没有“不足五十万元”的限定，达到或超过五十万元时要求同一罚款数额同时满足两档。"
     scopeNote := "仅第51条第1款罚款，不计算两笔罚款之和或折抵，不主张任一读法为有权解释；不涵盖责令改正、没收违法所得、停业整顿或吊销许可证。"
     assumptions := ["违法所得与拟处罚款均以分为单位，区间两端均含。"]
     externalFacts := ["虚假交易、虚报瞒报等行为及市场秩序扰乱、违法所得、拟处罚款数额。"] },
   fun
     | .replacement => admissible tier1x5Flat5to50
     | .cumulative => cumulative tier1x5Flat5to50⟩

/-- 对任意违法所得和拟处罚款，两种读法分别对应原有的两个判定条件。 -/
theorem art51_model_readings (g n : Nat) :
    (art51Model.expected .replacement g n ↔ admissible tier1x5Flat5to50 g n) ∧
    (art51Model.expected .cumulative g n ↔ cumulative tier1x5Flat5to50 g n) :=
  ⟨Iff.rfl, Iff.rfl⟩

/-- 并罚读法的罚款必然也满足替换读法。 -/
theorem cumulative_imp_admissible (s : FineScheme) (g n : Nat) :
    cumulative s g n → admissible s g n := by
  intro h
  unfold admissible
  by_cases hg : s.thresholdFen ≤ g
  · rw [ite_eq_left hg]
    exact h.2 hg
  · rw [ite_eq_right hg]
    exact h.1

/-- 违法所得超过五十万元时，并罚读法下没有同一罚款数额能同时满足两档。
定额上限低于倍数下限；违法所得恰为五十万元时，两档交集仅为五十万元。
此结论仅限于上述读法，不计算两笔罚款之和。 -/
theorem art51_cumulative_unsatisfiable (g n : Nat) (hg : 50000000 < g) :
    ¬ cumulative tier1x5Flat5to50 g n := by
  intro h
  have hflat := h.1
  rw [flatAllows_mandatory tier1x5Flat5to50 rfl] at hflat
  simp only [tier1x5Flat5to50] at hflat
  have hmult := h.2 (Nat.le_of_lt hg)
  have hge : g ≤ n := by simpa [tier1x5Flat5to50] using hmult.1
  omega

/-- 两种读法确实分歧：违法所得一百万元、拟罚一百万元时，
替换读法允许，并罚读法因超出五十万元定额上限而不允许。 -/
theorem art51_readings_diverge :
    admissible tier1x5Flat5to50 100000000 100000000 ∧
      ¬ cumulative tier1x5Flat5to50 100000000 100000000 := by
  constructor
  · rw [art51_tier_iff]
    omega
  · intro h
    have hflat := h.1
    rw [flatAllows_mandatory tier1x5Flat5to50 rfl] at hflat
    simp only [tier1x5Flat5to50] at hflat
    omega

/-! ### 第51条第2款：放映期间放映广告的警告与罚款 -/

@[legal_source] def art51p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 51, "2"⟩
  quotation := "电影院在向观众明示的电影开始放映时间之后至电影放映结束前放映广告的，由县级人民政府电影主管部门给予警告，责令改正；情节严重的，处一万元以上五万元以下的罚款。"

/-- 第51条第2款的事实：是否放映广告、是否在明示开场后、是否在结束前、是否情节严重。 -/
@[legal_model] structure AdFacts where
  adPlayed : FactStatus
  afterAnnouncedStart : FactStatus
  beforeEnd : FactStatus
  serious : FactStatus

/-- 广告违法事实成立即应警告并责令改正，不以情节严重为前提。 -/
@[legal_model] def adViolation (f : AdFacts) : FactStatus :=
  f.adPlayed.and (f.afterAnnouncedStart.and f.beforeEnd)

/-- 罚款另需情节严重。 -/
@[legal_model] def adFineDue (f : AdFacts) : FactStatus :=
  (adViolation f).and f.serious

@[legal_model] def adWarningModel : LegalModel (AdFacts → FactStatus) :=
  ⟨{ source := art51p2
     methods := [.literal]
     conclusion := "警告与责令改正只以广告在明示开场后至结束前放映为条件。"
     scopeNote := "仅警告与责令改正；罚款数额见本专题登记的既有定额模型。"
     externalFacts := ["放映广告的时间位置。"] },
   adViolation⟩

@[legal_model] def adFineModel : LegalModel (AdFacts → FactStatus) :=
  ⟨{ source := art51p2
     methods := [.literal]
     conclusion := "罚款在违法事实之外另以情节严重为条件。"
     scopeNote := "仅罚款的适用条件，不判断一万元至五万元的具体数额。"
     externalFacts := ["情节是否严重、拟处罚款数额。"] },
   adFineDue⟩

theorem ad_warning_iff (f : AdFacts) :
    adViolation f = .established ↔
      f.adPlayed = .established ∧ f.afterAnnouncedStart = .established ∧
        f.beforeEnd = .established := by
  simp [adViolation, FactStatus.and_eq_established_iff]

theorem ad_fine_iff (f : AdFacts) :
    adFineDue f = .established ↔
      adViolation f = .established ∧ f.serious = .established := by
  simp [adFineDue, FactStatus.and_eq_established_iff]

/-- 罚款以警告条件成立为前提，情节严重不能弥补广告违法事实的欠缺。 -/
theorem ad_fine_requires_warning (f : AdFacts) :
    adFineDue f = .established → adViolation f = .established := by
  intro h
  exact ((ad_fine_iff f).mp h).1

/- 情节未定时保留未定；时间位置一项否定即否定警告条件。 -/
example :
    adViolation ⟨.established, .established, .established, .undetermined⟩ = .established ∧
    adFineDue ⟨.established, .established, .established, .undetermined⟩ = .undetermined ∧
    adViolation ⟨.established, .negated, .undetermined, .established⟩ = .negated ∧
    adFineDue ⟨.established, .negated, .undetermined, .established⟩ = .negated := by
  decide

/-! ### 第52条：擅自举办涉外电影节（展）或擅自送展 -/

@[legal_source] def art52p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 52, "1"⟩
  quotation := "法人或者其他组织未经许可擅自在境内举办涉外电影节（展）的，由国务院电影主管部门或者省、自治区、直辖市人民政府电影主管部门责令停止违法活动，没收参展的电影片和违法所得；违法所得五万元以上的，并处违法所得五倍以上十倍以下的罚款；没有违法所得或者违法所得不足五万元的，可以并处二十五万元以下的罚款；情节严重的，自受到处罚之日起五年内不得举办涉外电影节（展）。"

@[legal_source] def art52p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_062", "2017-03-01", 52, "2"⟩
  quotation := "个人擅自在境内举办涉外电影节（展），或者擅自提供未取得电影公映许可证的电影参加电影节（展）的，由国务院电影主管部门或者省、自治区、直辖市人民政府电影主管部门责令停止违法活动，没收参展的电影片和违法所得；违法所得五万元以上的，并处违法所得五倍以上十倍以下的罚款；没有违法所得或者违法所得不足五万元的，可以并处二十五万元以下的罚款；情节严重的，自受到处罚之日起五年内不得从事相关电影活动。"

@[legal_model] def art52Model : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := art52p1
     methods := [.literal, .systematic]
     supporting := [⟨art52p2, .relatedProvision,
       "同条第二款对个人举办或擅自送展规定同一罚款档次，但情节严重的五年禁止事项不同。"⟩]
     conclusion := "第一款的罚款档次与第47条相同：违法所得五万元以上处五至十倍，不足五万元可处二十五万元以下。"
     scopeNote := "仅罚款档次；不涵盖责令停止、没收及五年内不得举办涉外电影节（展），也不判断第二款的五年禁止事项。"
     assumptions := ["违法所得与拟处罚款均以分为单位，区间两端均含。"]
     externalFacts := ["主体为法人或其他组织还是个人、违法所得及拟处罚款数额。"] },
   admissible tier5x10Cap25⟩

/-- 第49条第(三)项与第52条第二款都可能覆盖个人擅自提供无证影片参展。
违法所得达到五万元时，两档倍数区间只在十倍处相接，其余不相交。 -/
theorem art49_art52_multiplier_touch (g n : Nat) :
    (multiplierAllows tier10x20Cap50 g n ∧ multiplierAllows tier5x10Cap25 g n) ↔
      n = 10 * g := by
  constructor
  · rintro ⟨h1, h2⟩
    simp only [multiplierAllows, tier10x20Cap50, tier5x10Cap25] at h1 h2
    omega
  · intro hn
    simp only [multiplierAllows, tier10x20Cap50, tier5x10Cap25]
    refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> omega

/-- 违法所得不足五万元时，第52条的定额范围完全包含于第49条。 -/
theorem art49_art52_flat_nested (n : Nat) :
    flatAllows tier5x10Cap25 n → flatAllows tier10x20Cap50 n := by
  intro h
  have h25 : n ≤ 25000000 :=
    (flatAllows_of_floor_zero_of_optional tier5x10Cap25 rfl rfl n).mp h
  have h50 : flatAllows tier10x20Cap50 n ↔ n ≤ 50000000 :=
    flatAllows_of_floor_zero_of_optional tier10x20Cap50 rfl rfl n
  rw [h50]
  omega

/-! ## 各条实际入口与法定条件

金额入口只核对外部事实已核定后的普通罚款。各条分别证明，避免共用档次掩盖入口误接。
-/

theorem film_art47_expected_iff (g n : Nat) :
    art47Model.expected g n ↔
      (5000000 ≤ g ∧ 5 * g ≤ n ∧ n ≤ 10 * g) ∨ (g < 5000000 ∧ n ≤ 25000000) :=
  art47_tier_iff g n

theorem film_art48_expected_iff (g n : Nat) :
    art48Model.expected g n ↔
      (5000000 ≤ g ∧ 5 * g ≤ n ∧ n ≤ 10 * g) ∨ (g < 5000000 ∧ n ≤ 25000000) :=
  art47_tier_iff g n

theorem film_art49_expected_iff (g n : Nat) :
    art49Model.expected g n ↔
      (5000000 ≤ g ∧ 10 * g ≤ n ∧ n ≤ 20 * g) ∨ (g < 5000000 ∧ n ≤ 50000000) :=
  art49_tier_iff g n

theorem film_art50_expected_iff (g n : Nat) :
    art50Model.expected g n ↔
      (5000000 ≤ g ∧ 3 * g ≤ n ∧ n ≤ 5 * g) ∨ (g < 5000000 ∧ n ≤ 15000000) :=
  art50_tier_iff g n

theorem film_art52_expected_iff (g n : Nat) :
    art52Model.expected g n ↔
      (5000000 ≤ g ∧ 5 * g ≤ n ∧ n ≤ 10 * g) ∨ (g < 5000000 ∧ n ≤ 25000000) :=
  art47_tier_iff g n

/- 所得五万元、拟罚二十五万元。第48、52条若误接第49条的十倍下限，均会拒绝。 -/
example : art48Model.expected 5000000 25000000 ∧ art52Model.expected 5000000 25000000 ∧
    ¬ art49Model.expected 5000000 25000000 := by
  rw [film_art48_expected_iff, film_art52_expected_iff, film_art49_expected_iff]
  decide

/-- 警告仅取决于广告和时段。任一项否定即否定，均肯定才成立，其余待核。 -/
theorem film_ad_warning_expected (f : AdFacts) :
    adWarningModel.expected f =
      if f.adPlayed = .negated ∨ f.afterAnnouncedStart = .negated ∨ f.beforeEnd = .negated then
        .negated
      else if f.adPlayed = .established ∧ f.afterAnnouncedStart = .established ∧
          f.beforeEnd = .established then .established
      else .undetermined := by
  rcases f with ⟨a, s, e, r⟩
  cases a <;> cases s <;> cases e <;> rfl

/-- 罚款另查情节严重。四项均无否定但尚有未定事实时，罚款条件待核。 -/
theorem film_ad_fine_expected (f : AdFacts) :
    adFineModel.expected f =
      if f.adPlayed = .negated ∨ f.afterAnnouncedStart = .negated ∨
          f.beforeEnd = .negated ∨ f.serious = .negated then .negated
      else if f.adPlayed = .established ∧ f.afterAnnouncedStart = .established ∧
          f.beforeEnd = .established ∧ f.serious = .established then .established
      else .undetermined := by
  rcases f with ⟨a, s, e, r⟩
  cases a <;> cases s <;> cases e <;> cases r <;> rfl

/- 情节严重与否未定，警告成立而罚款待核。任一入口误接另一项都会丢失这一区别。 -/
example :
    adWarningModel.expected ⟨.established, .established, .established, .undetermined⟩ = .established ∧
    adFineModel.expected ⟨.established, .established, .established, .undetermined⟩ = .undetermined := by
  decide

/- 逐一核对各入口的主法源及第52条关联法源，防止同档次条款的定位互换。 -/
example : art47Model.provision = ⟨.registered "cn_04_062", "2017-03-01", 47, "1"⟩ := rfl
example : art48Model.provision = ⟨.registered "cn_04_062", "2017-03-01", 48, "1"⟩ := rfl
example : art49Model.provision = ⟨.registered "cn_04_062", "2017-03-01", 49, "1"⟩ := rfl
example : art50Model.provision = ⟨.registered "cn_04_062", "2017-03-01", 50, "1"⟩ := rfl
example : art51Model.provision = ⟨.registered "cn_04_062", "2017-03-01", 51, "1"⟩ := rfl
example : adWarningModel.provision = ⟨.registered "cn_04_062", "2017-03-01", 51, "2"⟩ := rfl
example : adFineModel.provision = ⟨.registered "cn_04_062", "2017-03-01", 51, "2"⟩ := rfl
example : art52Model.provision = ⟨.registered "cn_04_062", "2017-03-01", 52, "1"⟩ := rfl
example : art52Model.supporting.map (·.provision) =
    [⟨.registered "cn_04_062", "2017-03-01", 52, "2"⟩] := rfl

end CnLaw.Semantics.FilmIndustry
