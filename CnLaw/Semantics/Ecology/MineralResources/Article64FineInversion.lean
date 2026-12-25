import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Findings.NationalSweepDiscoveries
import CnLaw.Semantics.Ecology.MineralResources.PenaltyTiers

/-!
# 《中华人民共和国矿产资源法》第64条 · 十万元临界点罚款上限倒挂与修法补丁

2024-11-08 修订通过、2025-07-01 施行（版本键 2025-07-01），全法80条。原文已对照
仓库固定镜像的逐条规范层（CnLawNational.N.Ecology.S005，
corpus/national/cn_07_005/articles/第064条.md）逐字核对。

本专题建模第64条三款的罚则区间与停业整顿资格触发，并显性证明第1款在
10,000,000 分（十万元）临界点的罚款上限倒挂：违法采出的矿产品市场价值由
99,999 元（9,999,900 分）升至 100,000 元（10,000,000 分）时，法定罚款上限由
100,000,000 分反而降为 50,000,000 分，下限由 10,000,000 分升至 30,000,000 分；
并给出一个全称消除倒挂的修法候选补丁（把固定档边界由「不足十万元」调整为
「不足二十万元」，即与 1,000,000 元 ÷ 5 对齐）及其全称证明。
第1款 未取得采矿权开采矿产资源的，处违法采出的矿产品市场价值三倍以上五倍以下
罚款，没有采出矿产品或者市场价值不足十万元的处十万元以上一百万元以下罚款；
第2款 超出采矿权登记的开采区域开采矿产资源的，依照前款规定处罚；
第3款 从事石油、天然气等矿产资源勘查活动未在国务院自然资源主管部门规定的期限内
依法取得采矿权进行开采的，依照本条第一款规定处罚。

本倒挂的点反例、倒挂区间 [10,000,000, 20,000,000) 分与补丁上限单调性已在
CnLaw/Findings/NationalSweepDiscoveries.lean 登记（mineral_art64_* 定理）；
本专题不重证该登记的声明，而是在全区间模型（上下界、FactStatus 三值边界）上
补齐：倒挂区间全称刻画、临界点下限跳变、补丁下限单调、补丁上限在临界点连续、
原边界以下与原法逐点一致、三款罚则区间一致性证明。

金额约定：罚款区间与矿产品市值均以整数分计；档次含本数；
市值为负数是非法输入，无区间结果（不编码为零罚款）；
没有开采矿产品时市值输入参数不参与判定，其符号不作校验。
责令停止违法行为与没收不属于本专题结论；停业整顿只验证资格触发；
第2款情节严重吊销许可证的资格不属于本专题结论。
待法学复核：矿产品市场价值核定口径、拒不停止违法行为的认定、本倒挂是否已由配套规章
或执法裁量解决（Issue #447 社区检索未见回应本条档次倒挂的司法解释，
复核意见已将恢复点更正为二十万元）。
-/

namespace CnLaw.Semantics.Ecology.MineralResources.Article64FineInversion
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Ecology.MineralResources.PenaltyTiers

/-- 第64条第1款：未取得采矿权开采矿产资源。输入依次为：
  是否未取得采矿权开采、是否已采出矿产品、违法采出的矿产品市场价值（整数分）、
  是否拒不停止违法行为；结论为罚款区间（整数分，含本数）与停业整顿资格触发。 -/
@[legal_model] def article64Paragraph1 :
    LegalModel (FactStatus → FactStatus → Int → FactStatus → FineTriggerResult) :=
  ⟨{ source := .inEdition ⟨"cn_07_005", "2025-07-01"⟩ 64 "1"
        "违反本法规定，未取得采矿权开采矿产资源的，由县级以上人民政府自然资源主管部门责令停止违法行为，没收直接用于违法开采的工具、设备以及违法采出的矿产品，并处违法采出的矿产品市场价值三倍以上五倍以下罚款；没有采出矿产品或者违法采出的矿产品市场价值不足十万元的，并处十万元以上一百万元以下罚款；拒不停止违法行为的，可以责令停业整顿。"
     methods := [.literal]
     conclusion := "未取得采矿权开采矿产资源的，处违法采出的矿产品市场价值三倍以上五倍以下罚款；没有采出矿产品或者违法采出的矿产品市场价值不足十万元的，处十万元以上一百万元以下罚款；拒不停止违法行为的停业整顿资格触发成立。"
     scopeNote := "只核验第64条第1款罚款区间与停业整顿资格触发，责令停止违法行为与没收不属于本结论。市场价值以整数分计，负数为非法输入无区间结果；没有采出矿产品时市场价值输入参数不参与判定，其符号不作校验；是否已采出矿产品未定时无区间结果。"
     externalFacts := ["是否未取得采矿权开采矿产资源",
       "是否已采出矿产品",
       "违法采出的矿产品市场价值（整数分）",
       "是否拒不停止违法行为"] },
   fun violation hasProduct value refusal =>
     ⟨match violation, hasProduct with
        | .established, .negated => some ⟨10000000, 100000000⟩
        | .established, .established =>
          if value < 0 then none
          else if value < 10000000 then some ⟨10000000, 100000000⟩
          else some ⟨3 * value, 5 * value⟩
        | _, _ => none,
      violation.and refusal⟩⟩

theorem article64Paragraph1_established :
    (article64Paragraph1.expected .established .established 10000000 .negated).fine = some ⟨30000000, 50000000⟩ ∧
      (article64Paragraph1.expected .established .established 9999900 .negated).fine = some ⟨10000000, 100000000⟩ ∧
      (article64Paragraph1.expected .established .negated (-1) .negated).fine = some ⟨10000000, 100000000⟩ ∧
      (article64Paragraph1.expected .established .established 10000000 .established).trigger = .established := by
  decide

theorem article64Paragraph1_gates :
    (article64Paragraph1.expected .negated .established 10000000 .established).fine = none ∧
      (article64Paragraph1.expected .undetermined .established 10000000 .negated).fine = none ∧
      (article64Paragraph1.expected .established .undetermined 10000000 .negated).fine = none ∧
      (article64Paragraph1.expected .established .established (-1) .negated).fine = none ∧
      (article64Paragraph1.expected .established .established (-1) .established).trigger = .established ∧
      (article64Paragraph1.expected .undetermined .negated 10000000 .established).trigger = .undetermined := by
  decide

theorem article64Paragraph1_fine_characterization
    (violation hasProduct : FactStatus) (value : Int) (refusal : FactStatus) (range : FineRange) :
    (article64Paragraph1.expected violation hasProduct value refusal).fine = some range ↔
      violation = .established ∧
        ((hasProduct = .negated ∧ range = ⟨10000000, 100000000⟩) ∨
          (hasProduct = .established ∧ 0 ≤ value ∧ value < 10000000 ∧ range = ⟨10000000, 100000000⟩) ∨
          (hasProduct = .established ∧ 10000000 ≤ value ∧ range = ⟨3 * value, 5 * value⟩)) := by
  have hNonneg : (0 ≤ value) ↔ ¬ value < 0 := by omega
  have hCap : (10000000 ≤ value) ↔ ¬ value < 10000000 := by omega
  cases violation <;> cases hasProduct <;> cases refusal <;>
    by_cases hNeg : value < 0 <;> by_cases hLow : value < 10000000 <;>
    simp [article64Paragraph1, FactStatus.and, hNeg, hLow, hNonneg, hCap, eq_comm] <;> omega

theorem article64Paragraph1_trigger_iff (violation hasProduct : FactStatus) (value : Int) (refusal : FactStatus) :
    (article64Paragraph1.expected violation hasProduct value refusal).trigger = .established ↔
      violation = .established ∧ refusal = .established := by
  cases violation <;> cases refusal <;> simp [article64Paragraph1, FactStatus.and]

theorem article64Paragraph1_trigger_negated_iff (violation hasProduct : FactStatus) (value : Int) (refusal : FactStatus) :
    (article64Paragraph1.expected violation hasProduct value refusal).trigger = .negated ↔
      violation = .negated ∨ refusal = .negated := by
  cases violation <;> cases refusal <;> simp [article64Paragraph1, FactStatus.and]

/-- 第64条第1款有效域上的罚款上限函数（整数分，市值非负）：
  低于 10,000,000 分（十万元）取固定档上限 100,000,000 分，不低于时取市值的5倍。 -/
@[legal_auxiliary "第64条第1款有效域罚款上限函数（整数分，市值非负）：低于10,000,000分取固定档上限100,000,000分，不低于时取市值5倍"]
def article64P1CeilingFn (value : Int) : Int :=
  if value < 10000000 then 100000000 else 5 * value

theorem article64P1CeilingFn_matches_low (value : Int) (hLo : 0 ≤ value) (hHi : value < 10000000) :
    (article64Paragraph1.expected .established .established value .negated).fine =
      some ⟨10000000, 100000000⟩ ∧ article64P1CeilingFn value = 100000000 := by
  have hNN : ¬ value < 0 := by omega
  simp [article64Paragraph1, FactStatus.and, hNN, hHi]
  unfold article64P1CeilingFn
  split <;> omega

theorem article64P1CeilingFn_matches_high (value : Int) (h : 10000000 ≤ value) :
    (article64Paragraph1.expected .established .established value .negated).fine =
      some ⟨3 * value, 5 * value⟩ ∧ article64P1CeilingFn value = 5 * value := by
  have hNN : ¬ value < 0 := by omega
  have hNL : ¬ value < 10000000 := by omega
  simp [article64Paragraph1, FactStatus.and, hNN, hNL]
  unfold article64P1CeilingFn
  split <;> omega

/-- 倒挂精确反例（99,999 元与 100,000 元）：市值每增加一元跨过临界点，
  罚款上限由 100,000,000 分降为 50,000,000 分，下限由 10,000,000 分升至 30,000,000 分。 -/
theorem article64P1_inversion_witness :
    (article64Paragraph1.expected .established .established 9999900 .negated).fine = some ⟨10000000, 100000000⟩ ∧
      (article64Paragraph1.expected .established .established 10000000 .negated).fine = some ⟨30000000, 50000000⟩ ∧
      50000000 < 100000000 ∧ 30000000 > 10000000 := by
  simp [article64Paragraph1, FactStatus.and]

/-- 倒挂区间全称刻画：凡市值落在 [10,000,000, 20,000,000) 分（[十万元, 二十万元)），
  罚款上限严格低于「没有开采矿产品」与「不足十万元」两档共用的固定档上限 100,000,000 分；
  自 20,000,000 分（二十万元）起倒挂消失，上限不低于 100,000,000 分。 -/
@[legal_auxiliary "第64条第1款倒挂区间的全称刻画（基于有效域上限函数的纯算术引理；模型绑定见 article64P1CeilingFn_matches_high 与 article64P1_inversion_witness）"]
theorem article64P1_inversion_band (value : Int)
    (hLo : 10000000 ≤ value) (hHi : value < 20000000) :
    article64P1CeilingFn value < 100000000 := by
  have h := article64P1CeilingFn_matches_high value hLo
  rw [h.2]
  omega

@[legal_auxiliary "第64条第1款倒挂自二十万元起消失的全称刻画（纯算术引理，绑定同上）"]
theorem article64P1_recovery (value : Int) (h : 20000000 ≤ value) :
    article64P1CeilingFn value ≥ 100000000 := by
  have h' := article64P1CeilingFn_matches_high value (by omega)
  rw [h'.2]
  omega

/-- 临界点处下限同步跳升：临界点以下一档的许可罚款区间为 [10,000,000, 100,000,000] 分，
  临界点当档为 [30,000,000, 50,000,000] 分，后者严格包含于前者。 -/
theorem article64P1_floor_step_at_threshold :
    (article64Paragraph1.expected .established .established 9999900 .negated).fine = some ⟨10000000, 100000000⟩ ∧
      (article64Paragraph1.expected .established .established 10000000 .negated).fine = some ⟨30000000, 50000000⟩ ∧
      ∀ f, 30000000 ≤ f → f ≤ 50000000 → 10000000 ≤ f ∧ f ≤ 100000000 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [article64Paragraph1, FactStatus.and]
  · simp [article64Paragraph1, FactStatus.and]
  · intro f hfLo hfHi
    constructor <;> omega

/-! ## 修法候选补丁：固定档边界由十万元调整为二十万元 -/

/-- 修法候选对比模型（非现行法）：把第64条第1款固定档边界
  「没有开采矿产品或者非法开采的矿产品市值不足十万元」中的市值门槛
  由 10,000,000 分（十万元）调整为 20,000,000 分（二十万元，即 100,000,000 分 ÷ 5），
  两档区间本身不变；第2、3款经由引用前款同步调整。 -/
@[legal_auxiliary "修法候选对比模型（非现行法）：第64条固定档市值边界由10,000,000分调整为20,000,000分（对齐100,000,000分÷5），两档区间本身不变"]
def article64Paragraph1Patched (violation hasProduct : FactStatus) (value : Int) (refusal : FactStatus) :
    FineTriggerResult :=
  ⟨match violation, hasProduct with
     | .established, .negated => some ⟨10000000, 100000000⟩
     | .established, .established =>
       if value < 0 then none
       else if value < 20000000 then some ⟨10000000, 100000000⟩
       else some ⟨3 * value, 5 * value⟩
     | _, _ => none,
   violation.and refusal⟩

/-- 修法补丁有效域上的罚款上限函数（整数分，市值非负）：
  低于 20,000,000 分取 100,000,000 分，不低于时取市值的5倍。 -/
@[legal_auxiliary "修法补丁有效域罚款上限函数（整数分，市值非负）：低于20,000,000分取固定档上限100,000,000分，不低于时取市值5倍"]
def article64P1PatchedCeilingFn (value : Int) : Int :=
  if value < 20000000 then 100000000 else 5 * value

/-- 修法补丁有效域上的罚款下限函数（整数分，市值非负）：
  低于 20,000,000 分取 10,000,000 分，不低于时取市值的3倍。 -/
@[legal_auxiliary "修法补丁有效域罚款下限函数（整数分，市值非负）：低于20,000,000分取固定档下限10,000,000分，不低于时取市值3倍"]
def article64P1PatchedFloorFn (value : Int) : Int :=
  if value < 20000000 then 10000000 else 3 * value

theorem article64P1PatchedCeilingFn_matches_low (value : Int) (hLo : 0 ≤ value) (hHi : value < 20000000) :
    (article64Paragraph1Patched .established .established value .negated).fine =
      some ⟨10000000, 100000000⟩ ∧
      article64P1PatchedCeilingFn value = 100000000 ∧
      article64P1PatchedFloorFn value = 10000000 := by
  have hNN : ¬ value < 0 := by omega
  simp [article64Paragraph1Patched, FactStatus.and, hNN, hHi]
  unfold article64P1PatchedCeilingFn article64P1PatchedFloorFn
  split <;> omega

theorem article64P1PatchedCeilingFn_matches_high (value : Int) (h : 20000000 ≤ value) :
    (article64Paragraph1Patched .established .established value .negated).fine =
      some ⟨3 * value, 5 * value⟩ ∧
      article64P1PatchedCeilingFn value = 5 * value ∧
      article64P1PatchedFloorFn value = 3 * value := by
  have hNN : ¬ value < 0 := by omega
  have hNL : ¬ value < 20000000 := by omega
  simp [article64Paragraph1Patched, FactStatus.and, hNN, hNL]
  unfold article64P1PatchedCeilingFn article64P1PatchedFloorFn
  split <;> omega

/-- 补丁上限全称单调：罚款上限函数随市值不减（全定义域成立，含市值非负的有效域）。 -/
@[legal_auxiliary "修法补丁上限函数的纯算术单调引理（模型绑定见 article64P1PatchedCeilingFn_matches_low/high）"]
theorem article64P1PatchedCeilingFn_monotone (v1 v2 : Int) (h : v1 ≤ v2) :
    article64P1PatchedCeilingFn v1 ≤ article64P1PatchedCeilingFn v2 := by
  unfold article64P1PatchedCeilingFn
  split <;> split <;> omega

/-- 补丁下限全称单调：罚款下限函数随市值不减（全定义域成立，含市值非负的有效域）。 -/
@[legal_auxiliary "修法补丁下限函数的纯算术单调引理（模型绑定见 article64P1PatchedCeilingFn_matches_low/high）"]
theorem article64P1PatchedFloorFn_monotone (v1 v2 : Int) (h : v1 ≤ v2) :
    article64P1PatchedFloorFn v1 ≤ article64P1PatchedFloorFn v2 := by
  unfold article64P1PatchedFloorFn
  split <;> split <;> omega

/-- 补丁上限在临界点连续：199,999.99 元（19,999,999 分）与 200,000 元（20,000,000 分）的罚款上限同为 100,000,000 分，
  不存在上限缺口（下限由 10 万元跳升至 60 万元）。 -/
@[legal_auxiliary "修法补丁上限函数在二十万元临界点连续的纯算术引理（模型绑定见 article64P1PatchedCeilingFn_matches_low/high）"]
theorem article64P1Patched_no_cliff_at_threshold :
    article64P1PatchedCeilingFn 19999999 = 100000000 ∧
      article64P1PatchedCeilingFn 20000000 = 100000000 := by
  decide

/-- 补丁在原边界以下与原法逐点一致：市值非负且不足十万元时，
  上限、下限与罚款区间均与原第64条第1款相同。 -/
theorem article64P1Patched_agrees_below_threshold (value : Int)
    (hLo : 0 ≤ value) (hHi : value < 10000000) :
    article64P1PatchedCeilingFn value = article64P1CeilingFn value ∧
      article64P1PatchedFloorFn value = 10000000 ∧
      (article64Paragraph1Patched .established .established value .negated).fine =
        (article64Paragraph1.expected .established .established value .negated).fine := by
  have hNN : ¬ value < 0 := by omega
  have hA : value < 20000000 := by omega
  simp [article64P1PatchedCeilingFn, article64P1CeilingFn, article64P1PatchedFloorFn,
    article64Paragraph1Patched, article64Paragraph1, FactStatus.and, hNN, hA, hHi]

/-- 补丁在倒挂区间内严格抬高上限：凡市值落在 [10,000,000, 20,000,000) 分，
  补丁上限为 100,000,000 分，严格高于原法上限 5 × 市值。 -/
@[legal_auxiliary "修法补丁在倒挂区间内严格抬高上限的纯算术引理（原法上限绑定见 article64P1CeilingFn_matches_high，补丁绑定见 article64P1PatchedCeilingFn_matches_low）"]
theorem article64P1Patched_strict_improvement_in_band (value : Int)
    (hLo : 10000000 ≤ value) (hHi : value < 20000000) :
    article64P1PatchedCeilingFn value = 100000000 ∧
      article64P1PatchedCeilingFn value > article64P1CeilingFn value := by
  unfold article64P1PatchedCeilingFn article64P1CeilingFn
  split <;> split <;> omega

/-! ## 第2款与第3款：依照前款处罚 -/

/-- 第64条第2款：超出采矿权登记的开采区域开采矿产资源，依照前款规定处罚；
  拒不停止违法行为且情节严重的，原矿业权出让部门可吊销其采矿许可证（吊销资格不属于本专题结论）。 -/
@[legal_model] def article64Paragraph2 :
    LegalModel (FactStatus → FactStatus → Int → FactStatus → FineTriggerResult) :=
  ⟨{ source := .inEdition ⟨"cn_07_005", "2025-07-01"⟩ 64 "2"
        "超出采矿权登记的开采区域开采矿产资源的，依照前款规定处罚；拒不停止违法行为，情节严重的，原矿业权出让部门可以吊销其采矿许可证。"
     methods := [.literal]
     conclusion := "超出采矿权登记的开采区域开采矿产资源的，依照前款规定处罚：处违法采出的矿产品市场价值三倍以上五倍以下罚款；没有采出矿产品或者违法采出的矿产品市场价值不足十万元的，处十万元以上一百万元以下罚款；拒不停止违法行为的停业整顿资格触发成立。"
     scopeNote := "只核验第64条第2款罚款区间与停业整顿资格触发，罚款区间经由引用前款与第1款一致；责令停止违法行为与没收不属于本结论；拒不停止违法行为且情节严重时原矿业权出让部门吊销其采矿许可证的资格不属于本专题结论。市场价值约定同第1款。"
     externalFacts := ["是否超出采矿权登记的开采区域开采矿产资源",
       "是否已采出矿产品",
       "违法采出的矿产品市场价值（整数分）",
       "是否拒不停止违法行为"] },
   fun beyond hasProduct value refusal =>
     ⟨match beyond, hasProduct with
        | .established, .negated => some ⟨10000000, 100000000⟩
        | .established, .established =>
          if value < 0 then none
          else if value < 10000000 then some ⟨10000000, 100000000⟩
          else some ⟨3 * value, 5 * value⟩
        | _, _ => none,
      beyond.and refusal⟩⟩

theorem article64Paragraph2_established :
    (article64Paragraph2.expected .established .established 10000000 .negated).fine = some ⟨30000000, 50000000⟩ ∧
      (article64Paragraph2.expected .established .established 10000000 .negated).fine =
        (article64Paragraph1.expected .established .established 10000000 .negated).fine ∧
      (article64Paragraph2.expected .established .established 10000000 .established).trigger = .established := by
  decide

theorem article64Paragraph2_fine_characterization
    (beyond hasProduct : FactStatus) (value : Int) (refusal : FactStatus) (range : FineRange) :
    (article64Paragraph2.expected beyond hasProduct value refusal).fine = some range ↔
      beyond = .established ∧
        ((hasProduct = .negated ∧ range = ⟨10000000, 100000000⟩) ∨
          (hasProduct = .established ∧ 0 ≤ value ∧ value < 10000000 ∧ range = ⟨10000000, 100000000⟩) ∨
          (hasProduct = .established ∧ 10000000 ≤ value ∧ range = ⟨3 * value, 5 * value⟩)) := by
  have hNonneg : (0 ≤ value) ↔ ¬ value < 0 := by omega
  have hCap : (10000000 ≤ value) ↔ ¬ value < 10000000 := by omega
  cases beyond <;> cases hasProduct <;> cases refusal <;>
    by_cases hNeg : value < 0 <;> by_cases hLow : value < 10000000 <;>
    simp [article64Paragraph2, FactStatus.and, hNeg, hLow, hNonneg, hCap, eq_comm] <;> omega

theorem article64Paragraph2_trigger_iff (beyond hasProduct : FactStatus) (value : Int) (refusal : FactStatus) :
    (article64Paragraph2.expected beyond hasProduct value refusal).trigger = .established ↔
      beyond = .established ∧ refusal = .established := by
  cases beyond <;> cases refusal <;> simp [article64Paragraph2, FactStatus.and]

/- 第64条第3款：从事石油、天然气等矿产资源勘查活动，未在国务院自然资源主管部门
  规定的期限内依法取得采矿权进行开采的，依照本条第一款规定处罚。 -/
@[legal_model] def article64Paragraph3 :
    LegalModel (FactStatus → FactStatus → Int → FactStatus → FineTriggerResult) :=
  ⟨{ source := .inEdition ⟨"cn_07_005", "2025-07-01"⟩ 64 "3"
        "违反本法规定，从事石油、天然气等矿产资源勘查活动，未在国务院自然资源主管部门规定的期限内依法取得采矿权进行开采的，依照本条第一款规定处罚。"
     methods := [.literal]
     conclusion := "从事石油、天然气等矿产资源勘查活动未在国务院自然资源主管部门规定的期限内依法取得采矿权进行开采的，依照本条第一款规定处罚：处违法采出的矿产品市场价值三倍以上五倍以下罚款；没有采出矿产品或者违法采出的矿产品市场价值不足十万元的，处十万元以上一百万元以下罚款；拒不停止违法行为的停业整顿资格触发成立。"
     scopeNote := "只核验第64条第3款罚款区间与停业整顿资格触发，罚款区间经由引用第一款与第1款一致，停业整顿资格触发沿用第一款「拒不停止违法行为」的条件；责令停止违法行为与没收不属于本结论。市场价值约定同第1款。"
     externalFacts := ["是否从事石油、天然气等矿产资源勘查活动未在规定的期限内依法取得采矿权进行开采",
       "是否已采出矿产品",
       "违法采出的矿产品市场价值（整数分）",
       "是否拒不停止违法行为"] },
   fun violation hasProduct value refusal =>
     ⟨match violation, hasProduct with
        | .established, .negated => some ⟨10000000, 100000000⟩
        | .established, .established =>
          if value < 0 then none
          else if value < 10000000 then some ⟨10000000, 100000000⟩
          else some ⟨3 * value, 5 * value⟩
        | _, _ => none,
      violation.and refusal⟩⟩

theorem article64Paragraph3_fine_characterization
    (violation hasProduct : FactStatus) (value : Int) (refusal : FactStatus) (range : FineRange) :
    (article64Paragraph3.expected violation hasProduct value refusal).fine = some range ↔
      violation = .established ∧
        ((hasProduct = .negated ∧ range = ⟨10000000, 100000000⟩) ∨
          (hasProduct = .established ∧ 0 ≤ value ∧ value < 10000000 ∧ range = ⟨10000000, 100000000⟩) ∨
          (hasProduct = .established ∧ 10000000 ≤ value ∧ range = ⟨3 * value, 5 * value⟩)) := by
  have hNonneg : (0 ≤ value) ↔ ¬ value < 0 := by omega
  have hCap : (10000000 ≤ value) ↔ ¬ value < 10000000 := by omega
  cases violation <;> cases hasProduct <;> cases refusal <;>
    by_cases hNeg : value < 0 <;> by_cases hLow : value < 10000000 <;>
    simp [article64Paragraph3, FactStatus.and, hNeg, hLow, hNonneg, hCap, eq_comm] <;> omega

theorem article64Paragraph3_trigger_iff (violation hasProduct : FactStatus) (value : Int) (refusal : FactStatus) :
    (article64Paragraph3.expected violation hasProduct value refusal).trigger = .established ↔
      violation = .established ∧ refusal = .established := by
  cases violation <;> cases refusal <;> simp [article64Paragraph3, FactStatus.and]

theorem article64Paragraph3_trigger_negated_iff (violation hasProduct : FactStatus) (value : Int) (refusal : FactStatus) :
    (article64Paragraph3.expected violation hasProduct value refusal).trigger = .negated ↔
      violation = .negated ∨ refusal = .negated := by
  cases violation <;> cases refusal <;> simp [article64Paragraph3, FactStatus.and]

/-- 三款罚则区间一致性：在「违法行为成立」同一前提下，
  第2款与第3款的罚款区间与第1款逐点一致（引用前款/第一款的语义闭环）。 -/
theorem article64_tiers_identical_across_paragraphs
    (hasProduct : FactStatus) (value : Int) (refusal : FactStatus) :
    (article64Paragraph2.expected .established hasProduct value refusal).fine =
      (article64Paragraph1.expected .established hasProduct value refusal).fine ∧
    (article64Paragraph3.expected .established hasProduct value refusal).fine =
      (article64Paragraph1.expected .established hasProduct value refusal).fine := by
  simp [article64Paragraph1, article64Paragraph2, article64Paragraph3, FactStatus.and]

end CnLaw.Semantics.Ecology.MineralResources.Article64FineInversion
