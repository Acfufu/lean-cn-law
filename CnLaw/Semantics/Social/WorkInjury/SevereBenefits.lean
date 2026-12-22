import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Generated.Social.WorkInjuryRegulationArticle35
import CnLaw.Semantics.Social.WorkInjury.DisabilityGrant
import CnLaw.Semantics.Social.WorkInjury.LivingCare

/-!
工伤保险条例（国务院令第586号修改，2011-01-01施行）第34、35、64条。
限已参保、因工致残经鉴定为一至四级、尚在享受伤残津贴的职工。
一次性项目与按月项目分别核算，不推定同日到账。金额输入均为已核定整数分，
零值参与算术检验，不表示缺失。输出以 1/500 分计，不设经办舍入规则。
-/
namespace CnLaw.Semantics.WorkInjury.SevereBenefits

open CnLaw WorkInjuryDisabilityGrant WorkInjuryLivingCare

@[legal_source] def gradedText : LawSource.SourceText where
  provision := ⟨.registered "work_injury_regulation_article_35", "2010-12-20", ArticleId.ordinary 35, "1"⟩
  quotation := "职工因工致残被鉴定为一级至四级伤残的，保留劳动关系，退出工作岗位，享受以下待遇："

@[legal_source] def grantText : LawSource.SourceText where
  provision := ⟨.registered "work_injury_regulation_article_35", "2010-12-20", ArticleId.ordinary 35, "1.1"⟩
  quotation := "(一)从工伤保险基金按伤残等级支付一次性伤残补助金，标准为：一级伤残为27个月的本人工资，二级伤残为25个月的本人工资，三级伤残为23个月的本人工资，四级伤残为21个月的本人工资；"

@[legal_source] def allowanceText : LawSource.SourceText where
  provision := ⟨.registered "work_injury_regulation_article_35", "2010-12-20", ArticleId.ordinary 35, "1.2"⟩
  quotation := "(二)从工伤保险基金按月支付伤残津贴，标准为：一级伤残为本人工资的90%，二级伤残为本人工资的85%，三级伤残为本人工资的80%，四级伤残为本人工资的75%。伤残津贴实际金额低于当地最低工资标准的，由工伤保险基金补足差额；"

@[legal_source] def wageText : LawSource.SourceText where
  provision := ⟨.registered "work_injury_regulation_article_64", "2010-12-20", ArticleId.ordinary 64, "2"⟩
  quotation := "本条例所称本人工资，是指工伤职工因工作遭受事故伤害或者患职业病前12个月平均月缴费工资。本人工资高于统筹地区职工平均工资300%的，按照统筹地区职工平均工资的300%计算；本人工资低于统筹地区职工平均工资60%的，按照统筹地区职工平均工资的60%计算。"

@[legal_source] def careText : LawSource.SourceText where
  provision := ⟨.registered "work_injury_regulation_article_34", "2010-12-20", ArticleId.ordinary 34, "1"⟩
  quotation := "工伤职工已经评定伤残等级并经劳动能力鉴定委员会确认需要生活护理的，从工伤保险基金按月支付生活护理费。"

@[legal_source] def ratesText : LawSource.SourceText where
  provision := ⟨.registered "work_injury_regulation_article_34", "2010-12-20", ArticleId.ordinary 34, "2"⟩
  quotation := "生活护理费按照生活完全不能自理、生活大部分不能自理或者生活部分不能自理3个不同等级支付，其标准分别为统筹地区上年度职工月平均工资的50%、40%或者30%。"

@[legal_model, legal_non_action] inductive Level where
  | first | second | third | fourth
  deriving DecidableEq

@[legal_model] def levels : LegalModel (List Level) :=
  ⟨{ source := grantText
     methods := [.literal]
     conclusion := "一次性伤残补助金按一级、二级、三级、四级伤残分档。"
     scopeNote := "仅列第35条第1款第1项的伤残等级。" },
   [.first, .second, .third, .fourth]⟩

@[legal_model] def levelMapping : LegalModel.EnumerationMapping levels where
  entries := [("一级伤残", [.first]), ("二级伤残", [.second]),
              ("三级伤残", [.third]), ("四级伤残", [.fourth])]

/-- 一次性补助月数与津贴百分数。 -/
@[legal_model] def schedule : Level → Nat × Nat
  | .first => (27, 90)
  | .second => (25, 85)
  | .third => (23, 80)
  | .fourth => (21, 75)

/-- 工伤保险基金分项。护理费无核算结果时保留其他项目。 -/
@[legal_model] structure Fund where
  once : Nat
  rawMonthly : Nat
  supplement : Nat
  paidMonthly : Nat
  careMonthly : Option Nat
  deriving DecidableEq

/-- w 为事故伤害或患职业病前12个月平均月缴费工资，a 为统筹地区职工平均工资月额，
m 为当地最低工资。护理依赖等级和上年度月平均工资须另行核实。 -/
@[legal_model] def calculate : LegalModel
    (Level → Nat → Nat → Nat → Option Bool → Option Dependency → Option Nat → Fund) :=
  ⟨{ source := grantText
     methods := [.literal, .systematic]
     supporting := [
       ⟨gradedText, .relatedProvision, "一至四级，保留劳动关系，退出工作岗位。"⟩,
       ⟨wageText, .relatedProvision, "两个伤残项目共用上下限调整后的本人工资。"⟩,
       ⟨allowanceText, .relatedProvision, "只对按月津贴适用当地最低工资补差。"⟩,
       ⟨careText, .relatedProvision, "评残后仍须鉴定委员会确认生活护理需要。"⟩,
       ⟨ratesText, .relatedProvision, "护理等级与上年度地区月平均工资独立决定护理费。"⟩]
     conclusion := "基金按等级月数计一次性补助，按比例计月津贴并补足差额，另核月护理费。"
     scopeNote := "限正常参保且仍享受津贴的一至四级工伤职工。护理无结果不代表金额为零。"
     externalFacts := ["工伤和评残结论、给付期间、工资数据、生活护理确认及依赖程度"] },
   fun g w a m confirmedCare d prior =>
     let b := baseFifths w a
     let raw := (schedule g).2 * b
     let extra := 500 * m - raw
     ⟨100 * (schedule g).1 * b, raw, extra, raw + extra,
       (monthlyFundTenthsFen ⟨some true, confirmedCare, d, prior⟩).map (50 * ·)⟩⟩

theorem paths :
    Generated.WorkInjuryRegulationArticle35.sec_35.hasPath [1, 1] = true ∧
    Generated.WorkInjuryRegulationArticle35.sec_35.hasPath [1, 2] = true ∧
    (calculate.reading.source.provision.article, calculate.reading.source.provision.paragraph) =
      (.ordinary 35, "1.1") ∧
    (calculate.reading.supporting[2].source.provision.article,
      calculate.reading.supporting[2].source.provision.paragraph) = (.ordinary 35, "1.2") :=
  ⟨by decide, by decide, rfl, rfl⟩

variable (g : Level) (w a m : Nat) (c : Option Bool) (d : Option Dependency) (p : Option Nat)

/-- 每个可输入等级均在第35条明列范围内，且原词与等级逐一对应。 -/
theorem level_coverage :
    g ∈ levels.expected ∧
    levelMapping.entries = [("一级伤残", [.first]), ("二级伤残", [.second]),
      ("三级伤残", [.third]), ("四级伤残", [.fourth])] := by
  cases g <;> decide

theorem grade_table :
    schedule .first = (27, 90) ∧ schedule .second = (25, 85) ∧
    schedule .third = (23, 80) ∧ schedule .fourth = (21, 75) := by decide

/-- 同一限幅基数贯穿两项。分别验证下限、中段与上限，含等号。 -/
theorem wage_bands :
    let f := calculate.expected g w a m c d p
    let amounts := fun b => f.once = 100 * (schedule g).1 * b ∧
      f.rawMonthly = (schedule g).2 * b
    (5 * w ≤ 3 * a → amounts (3 * a)) ∧
    (3 * a ≤ 5 * w → w ≤ 3 * a → amounts (5 * w)) ∧
    (3 * a ≤ w → amounts (15 * a)) := by
  have bands : (5 * w ≤ 3 * a → baseFifths w a = 3 * a) ∧
      (3 * a ≤ 5 * w → w ≤ 3 * a → baseFifths w a = 5 * w) ∧
      (3 * a ≤ w → baseFifths w a = 15 * a) := by unfold baseFifths; omega
  simp only [calculate]
  exact ⟨fun h => by simp [bands.1 h], fun h k => by simp [bands.2.1 h k],
    fun h => by simp [bands.2.2 h]⟩

theorem monthly_floor :
    let f := calculate.expected g w a m c d p
    (0 < f.supplement ↔ (schedule g).2 * baseFifths w a < 500 * m) ∧
    f.rawMonthly + f.supplement = f.paidMonthly ∧
    f.paidMonthly = max f.rawMonthly (500 * m) := by
  refine ⟨?_, rfl, ?_⟩ <;> simp only [calculate] <;> omega

theorem care_iff (x : Nat) :
    (calculate.expected g w a m c d p).careMonthly = some x ↔
      c = some true ∧ ∃ dep v, d = some dep ∧ p = some v ∧
        0 < v ∧ x = 50 * (v * dep.tenths) := by
  simp only [calculate, Option.map_eq_some_iff, payable_iff, true_and]
  constructor
  · rintro ⟨_, ⟨hc, dep, v, hd, hp, hv, rfl⟩, rfl⟩
    exact ⟨hc, dep, v, hd, hp, hv, rfl⟩
  · rintro ⟨hc, dep, v, hd, hp, hv, rfl⟩
    exact ⟨_, ⟨hc, dep, v, hd, hp, hv, rfl⟩, rfl⟩

/-- 即使原津贴加护理费超过最低工资，津贴本身不足仍须补差。 -/
theorem care_cannot_offset (x : Nat)
    (h : (calculate.expected g w a m c d p).careMonthly = some x)
    (low : (calculate.expected g w a m c d p).rawMonthly < 500 * m)
    (covered : 500 * m ≤ (calculate.expected g w a m c d p).rawMonthly + x) :
    (calculate.expected g w a m c d p).paidMonthly +
      ((calculate.expected g w a m c d p).careMonthly.getD 0) >
      (calculate.expected g w a m c d p).rawMonthly + x ∧ 0 < x := by
  rw [h, (monthly_floor g w a m c d p).2.2]
  simp only [Option.getD_some]
  omega

theorem care_unavailable_iff :
    (calculate.expected g w a m c d p).careMonthly = none ↔
      c ≠ some true ∨ d = none ∨ p = none ∨ p = some 0 := by
  simp [calculate, WorkInjuryLivingCare.pending_iff]

/-- 四级，地区工资5000元，缴费工资低于下限一分。护理费1800元不抵150元补差。
未确认护理时，一次性补助和月津贴不变。 -/
theorem separate_accounts :
    calculate.expected .fourth 299999 500000 240000 (some true) (some .partialCare)
      (some 600000) = ⟨3150000000, 112500000, 7500000, 120000000, some 90000000⟩ ∧
    calculate.expected .fourth 300000 500000 240000 (some false) (some .partialCare)
      (some 600000) = ⟨3150000000, 112500000, 7500000, 120000000, none⟩ := by decide

/-- 四级在最低工资线两侧相差一分缴费工资，保留四分之三分的差额。 -/
theorem one_fen_boundary :
    (calculate.expected .fourth 319999 500000 240000 none none none).supplement = 375 ∧
    (calculate.expected .fourth 320000 500000 240000 none none none).supplement = 0 ∧
    (calculate.expected .fourth 320001 500000 240000 none none none).paidMonthly =
      120000375 := by decide

/-- 一级工资超过上限一分，与恰在上限时相同。 -/
theorem upper_boundary :
    calculate.expected .first 1500001 500000 240000 none none none =
      calculate.expected .first 1500000 500000 240000 none none none ∧
    calculate.expected .first 1500000 500000 240000 none none none =
      ⟨20250000000, 675000000, 0, 675000000, none⟩ := by decide

/-- 最低工资调整与护理事实变化都不改变一次性补助。反向调整缴费工资
或伤残等级也不改变已按同一护理条件核算的护理费。 -/
theorem independent_bases (g' : Level) (w' a' m' : Nat)
    (c' : Option Bool) (d' : Option Dependency) (p' : Option Nat) :
    (calculate.expected g w a m c d p).once = (calculate.expected g w a m' c' d' p').once ∧
    (calculate.expected g w a m c d p).paidMonthly =
      (calculate.expected g w a m c' d' p').paidMonthly ∧
    (calculate.expected g w a m c d p).careMonthly =
      (calculate.expected g' w' a' m' c d p).careMonthly := by
  exact ⟨rfl, rfl, rfl⟩

theorem care_rates (v : Nat) (hv : 0 < v) :
    let care := fun dep => (calculate.expected g w a m (some true) (some dep) (some v)).careMonthly
    care .complete = some (250 * v) ∧ care .substantial = some (200 * v) ∧
    care .partialCare = some (150 * v) := by
  cases v with
  | zero => omega
  | succ v =>
    simp [calculate, monthlyFundTenthsFen, Dependency.tenths] <;> omega

end CnLaw.Semantics.WorkInjury.SevereBenefits
