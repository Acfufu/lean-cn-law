import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预算法》从收支编制到草案重点审查
2018-12-29 第二次修正并施行。
https://sjj.beijing.gov.cn/zwxx/zcwj/xflfg/202611/t20261103_4930559.html

第32、36、37、38条分查措施、收入和支出编制，第46、48条区分细化程度与审查行为。
各项按同一预算年度、同一层级分别核实。仅核条文指定主体的工作内容，
主体不符、归属不明或证据矛盾的事实记为未核，不从内容判断推导批准效力或责任。
-/

namespace CnLaw.Semantics.Budget.DraftReview
open CnLaw CnLaw.Organization

/-- 分别返回本款义务触发与两项手续是否齐备。后者独立于触发，不据此推断违法。 -/
@[legal_model] def fiscalMeasure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 32 "2"
        "各级政府依据法定权限作出决定或者制定行政措施，凡涉及增加或者减少财政收入或者支出的，应当在预算批准前提出并在预算草案中作出相应安排。"
     methods := [.literal]
     conclusion := "任一收支方向涉及增减即触发。批准前提出和草案中安排分别核查，不能相互替代。"
     scopeNote := "主体或权限未经肯定不判本款适用。只查程序事实，不判断措施效力。"
     externalFacts := ["是否为政府依权限作出的决定或行政措施、收入和支出是否各有增减、提出严格先于批准、草案已作相应安排。"] },
   fun competent revenue spending before arranged =>
     (if competent = .established then revenue.or spending else .undetermined,
      before.and arranged)⟩

theorem draft_measure_trigger (c r s b a : FactStatus) :
    ((fiscalMeasure.expected c r s b a).1 = .established ↔
      c = .established ∧ (r = .established ∨ s = .established)) ∧
    ((fiscalMeasure.expected c r s b a).1 = .negated ↔
      c = .established ∧ r = .negated ∧ s = .negated) := by
  cases c <;> cases r <;> cases s <;> dsimp only [fiscalMeasure] <;> decide

theorem draft_measure_steps (c r s b a : FactStatus) :
    ((fiscalMeasure.expected c r s b a).2 = .established ↔
      b = .established ∧ a = .established) ∧
    ((fiscalMeasure.expected c r s b a).2 = .negated ↔
      b = .negated ∨ a = .negated) := by
  cases b <;> cases a <;> dsimp only [fiscalMeasure] <;> decide

/-- 支出功能科目从类到款到项，经济性质科目止于款。 -/
@[legal_model, legal_non_action] inductive Functional where
  | category | section | item
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Economic where
  | category | section
  deriving DecidableEq

@[legal_model] def functionLevels : LegalModel (List Functional) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 32 "4"
        "支出按其功能分类分为类、款、项"
     methods := [.literal]
     conclusion := "按原文次序列出支出功能科目层次。"
     scopeNote := "不引入收入科目的目。" },
   [.category, .section, .item]⟩

@[legal_model] def functionTerms : LegalModel.EnumerationMapping functionLevels where
  entries := [("类", [.category]), ("款", [.section]), ("项", [.item])]

@[legal_model] def economyLevels : LegalModel (List Economic) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 32 "4"
        "按其经济性质分类分为类、款。"
     methods := [.literal]
     conclusion := "支出经济性质科目只列两层。"
     scopeNote := "不套用功能科目的项。" },
   [.category, .section]⟩

@[legal_model] def economyTerms : LegalModel.EnumerationMapping economyLevels where
  entries := [("类", [.category]), ("款", [.section])]

/-- 同一收入项目的应列数与实列数，单位为分。只判是否少列。 -/
@[legal_model] def understated : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 36 "2"
        "各级政府、各部门、各单位应当依照本法规定，将所有政府收入全部列入预算，不得隐瞒、少列。"
     methods := [.literal]
     conclusion := "实列数低于应列数即少列。确认完全漏列时实列为零，未查清则缺值。"
     scopeNote := "逐项检查，不以其他项目多列抵销。未少列不证明没有隐瞒或多列合法。"
     externalFacts := ["同口径政府收入应列数、预算实列数。"] },
   fun due booked => match due, booked with
     | some d, some b => .ofBool (decide (b < d))
     | _, _ => .undetermined⟩

theorem draft_shortfall_exact (d b : Nat) :
    understated.expected (some d) (some b) =
      if d ≤ b then .negated else .established := by
  simp only [understated, FactStatus.ofBool]
  split <;> simp_all <;> omega

theorem draft_shortfall_edges (n : Nat) :
    understated.expected (some (n+1)) (some n) = .established ∧
    understated.expected (some (n+1)) (some (n+1)) = .negated ∧
    understated.expected (some (n+1)) (some (n+2)) = .negated ∧
    understated.expected (some n) (some n) = .negated ∧
    understated.expected (some n) (some (n+1)) = .negated ∧
    understated.expected (some 0) (some n) = .negated := by
  simp [draft_shortfall_exact]

theorem draft_shortfall_missing (x : Option Nat) :
    understated.expected none x = .undetermined ∧
    understated.expected x none = .undetermined := by
  cases x <;> exact ⟨rfl, rfl⟩

/-- 外层缺值表示未核，内层缺值表示已查明没有分类，否则记录达到的最细法定层次。 -/
@[legal_auxiliary "把可能缺证的可选值按给定判据转成三值，已证实缺项时判否"]
def levelCheck {α : Type} (p : α → Bool) : Option (Option α) → FactStatus
  | none => .undetermined
  | some none => .negated
  | some (some x) => .ofBool (p x)

@[legal_model] def classified :
    LegalModel (Option (Option Functional) → Option (Option Economic) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 37 "1"
        "各级预算支出应当依照本法规定，按其功能和经济性质分类编制。"
     methods := [.literal, .systematic]
     supporting := [⟨functionLevels.reading.source, .relatedProvision, "支出功能科目。"⟩,
       ⟨economyLevels.reading.source, .relatedProvision, "支出经济性质科目。"⟩]
     conclusion := "两种分类均须出现，分类深度另查。"
     scopeNote := "只查支出编制的分类维度。"
     externalFacts := ["同笔支出两种分类的记录。"] },
   fun f e => (levelCheck (fun x => functionLevels.expected.contains x) f).and
     (levelCheck (fun x => economyLevels.expected.contains x) e)⟩

theorem draft_both_axes (f : Option (Option Functional)) (e : Option (Option Economic)) :
    (classified.expected f e = .established ↔
      (∃ x, f = some (some x)) ∧ (∃ y, e = some (some y))) ∧
    (classified.expected f e = .negated ↔ f = some none ∨ e = some none) := by
  simp only [classified, FactStatus.and_eq_established_iff]
  rcases f with _ | (_ | (_ | _ | _)) <;> rcases e with _ | (_ | (_ | _)) <;>
    simp [levelCheck, functionLevels, economyLevels, FactStatus.ofBool] <;> decide

/-- 各取一笔一般性和专项转移支付，独立核查两类编制要求。 -/
@[legal_model] def transferPreparation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 38 "1"
        "一般性转移支付应当按照国务院规定的基本标准和计算方法编制。专项转移支付应当分地区、分项目编制。"
     methods := [.literal]
     conclusion := "一般性核基本标准与计算方法，专项核地区与项目两个维度。"
     scopeNote := "两笔分别评价，不推定同一笔兼属两类，不判断预计数下达。"
     externalFacts := ["一般性分别遵循国务院规定的基本标准、计算方法，专项分别按地区、项目编制。"] },
   fun standard method region project => (standard.and method, region.and project)⟩

theorem draft_general_transfer (a b r p : FactStatus) :
    ((transferPreparation.expected a b r p).1 = .established ↔
      a = .established ∧ b = .established) ∧
    ((transferPreparation.expected a b r p).1 = .negated ↔ a = .negated ∨ b = .negated) := by
  cases a <;> cases b <;> dsimp only [transferPreparation] <;> decide

theorem draft_special_transfer (a b r p : FactStatus) :
    ((transferPreparation.expected a b r p).2 = .established ↔
      r = .established ∧ p = .established) ∧
    ((transferPreparation.expected a b r p).2 = .negated ↔ r = .negated ∨ p = .negated) := by
  cases r <;> cases p <;> dsimp only [transferPreparation] <;> decide

/-- 本级一般公共预算支出。只核第46条第二句的两项要求。 -/
@[legal_model] def detail :
    LegalModel (Option (Option Functional) → Option (Option Economic) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 46 "1"
        "本级一般公共预算支出，按其功能分类应当编列到项；按其经济性质分类，基本支出应当编列到款。"
     methods := [.literal, .systematic]
     supporting := [⟨functionLevels.reading.source, .relatedProvision, "功能分类的项。"⟩,
       ⟨economyLevels.reading.source, .relatedProvision, "经济性质分类的款。"⟩]
     conclusion := "功能到项适用于全部本级一般公共预算支出。经济性质到款限基本支出，已经到款则无须再区分。"
     scopeNote := "非基本支出仍须另查两种分类。不评价其他预算。"
     externalFacts := ["报审时两种分类达到的层次、是否基本支出。"] },
   fun f e basic =>
     (levelCheck (· == .item) f).and (basic.not.or (levelCheck (· == .section) e))⟩

theorem draft_detail_sufficient_iff (f : Option (Option Functional))
    (e : Option (Option Economic)) (b : FactStatus) :
    detail.expected f e b = .established ↔
      f = some (some .item) ∧ (b = .negated ∨ e = some (some .section)) := by
  rcases f with _ | (_ | (_ | _ | _)) <;> rcases e with _ | (_ | (_ | _)) <;>
    cases b <;> decide

theorem draft_detail_failure_iff (f : Option (Option Functional))
    (e : Option (Option Economic)) (b : FactStatus) :
    detail.expected f e b = .negated ↔
      (f ≠ none ∧ f ≠ some (some .item)) ∨
      (b = .established ∧ e ≠ none ∧ e ≠ some (some .section)) := by
  rcases f with _ | (_ | (_ | _ | _)) <;> rcases e with _ | (_ | (_ | _)) <;>
    cases b <;> decide

/-- 两维都有分类仍可能不够细。反过来，非基本支出满足本句深度也可能缺一种分类。 -/
theorem draft_axes_vs_depth (b : FactStatus) :
    classified.expected (some (some .section)) (some (some .section)) = .established ∧
    detail.expected (some (some .section)) (some (some .section)) b = .negated ∧
    classified.expected (some (some .item)) (some none) = .negated ∧
    detail.expected (some (some .item)) (some none) .negated = .established := by
  cases b <;> decide

/-- 两个重点问题有无审查，与所抽查的一笔支出是否满足第46条第二句分别记录。 -/
@[legal_model] def review :
    LegalModel (FactStatus → FactStatus → Option (Option Functional) →
      Option (Option Economic) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 48 "1.5"
        "（五）预算的编制是否完整，是否符合本法第四十六条的规定；"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_05_019", "2018-12-29"⟩ 48 "1"
        "全国人民代表大会和地方各级人民代表大会对预算草案及其报告、预算执行情况的报告重点审查下列内容：",
        .relatedProvision, "限定审查主体与对象。"⟩,
       ⟨detail.reading.source, .relatedProvision, "抽查本级一般公共预算支出的细化程度。"⟩]
     conclusion := "完整性和第46条符合性均须重点审查。查出细化不足与已审查可以同时成立。"
     scopeNote := "第一项核本项两问的审查行为，第二项只示一笔支出的细化结果，不能推出全案合规。"
     externalFacts := ["人大是否分别审查编制完整性和第46条符合性、所查支出的两维层次及基本支出属性。"] },
   fun completeness conformity f e basic =>
     (completeness.and conformity, detail.expected f e basic)⟩

theorem draft_review_coverage (c d : FactStatus) (f : Option (Option Functional))
    (e : Option (Option Economic)) (b : FactStatus) :
    ((review.expected c d f e b).1 = .established ↔ c = .established ∧ d = .established) ∧
    ((review.expected c d f e b).1 = .negated ↔ c = .negated ∨ d = .negated) ∧
    (review.expected c d f e b).2 = detail.expected f e b := by
  refine ⟨?_, ?_, rfl⟩ <;> dsimp only [review] <;> cases c <;> cases d <;> decide

theorem draft_review_finds_omission (e : Option (Option Economic)) (b : FactStatus) :
    review.expected .established .established (some none) e b = (.established, .negated) := by
  exact Prod.ext rfl ((draft_detail_failure_iff (some none) e b).2 (.inl ⟨by decide, by decide⟩))

example : review.expected .negated .established (some (some .item)) (some (some .section))
    .undetermined = (.negated, .established) := by decide

example : detail.expected (some (some .item)) (some (some .category)) .undetermined =
    .undetermined := by decide

-- 按主条顺序核对每项读法及其支持依据。
example :
    [fiscalMeasure.reading, functionLevels.reading, economyLevels.reading,
      understated.reading, classified.reading, transferPreparation.reading, detail.reading,
      review.reading].map (fun r => (r.source :: r.supporting.map (·.source)).map
        (fun s => (s.provision.article, s.provision.paragraph))) =
      [[(32,"2")], [(32,"4")], [(32,"4")], [(36,"2")], [(37,"1"), (32,"4"), (32,"4")],
       [(38,"1")], [(46,"1"), (32,"4"), (32,"4")], [(48,"1.5"), (48,"1"), (46,"1")]] := by rfl

end CnLaw.Semantics.Budget.DraftReview
