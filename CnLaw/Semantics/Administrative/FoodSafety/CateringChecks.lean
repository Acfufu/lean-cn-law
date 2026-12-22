import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国食品安全法》进货查验、餐饮加工与消毒餐饮具交付
2025年第三次修正，2025-12-01 施行。第53至58条选段。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6bff4ef87291497fa72949e1fc88efb5.html

按进货、库存、原料、加工、用具、订餐、消毒批次依次核对。
首项输入为主体及本次业务是否属于所查场景，未肯定时个案输出均待核。
每个判断只指明所查条件，不能据此推定全面合规、免责或处罚。
-/

namespace CnLaw.Semantics.FoodSafety.CateringChecks
open CnLaw CnLaw.Organization

/-- 核对实际查验行为。其他合格证明只能替代出厂检验合格证。 -/
@[legal_model] def incoming :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 53 "1"
        "食品经营者采购食品，应当查验供货者的许可证和食品出厂检验合格证或者其他合格证明（以下称合格证明文件）。"
     methods := [.literal]
     conclusion := "许可证与合格证明文件均须查验。两类合格证明查验任一即可满足文件一侧。"
     scopeNote := "限食品经营者采购食品，不判证件真伪。"
     externalFacts := ["采购主体及业务、已查验供货者许可证、食品出厂检验合格证、其他合格证明各自的事实。"] },
   fun buyer permit factory other =>
     if buyer = .established then permit.and (factory.or other) else .undetermined⟩

theorem food_incoming_documents (p f o : FactStatus) :
    (incoming.expected .established p f o = .established ↔
      p = .established ∧ (f = .established ∨ o = .established)) ∧
    (incoming.expected .established p f o = .negated ↔
      p = .negated ∨ (f = .negated ∧ o = .negated)) := by
  cases p <;> cases f <;> cases o <;> decide

/-- 本款允许由总部统一查验、记录的条件，与查验是否完成分开。 -/
@[legal_model] def headOffice :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 53 "3"
        "实行统一配送经营方式的食品经营企业，可以由企业总部统一查验供货者的许可证和食品合格证明文件，进行食品进货查验记录。"
     methods := [.literal]
     conclusion := "实行统一配送才符合本款由总部统一查验并记录的条件，可以选择该方式。"
     scopeNote := "限食品经营企业。不判其他授权路径，不推定已记录。"
     externalFacts := ["企业身份、实行统一配送经营方式。"] },
   fun enterprise unified =>
     if enterprise = .established then unified else .undetermined⟩

theorem food_head_office_no_substitution (f o : FactStatus) :
    headOffice.expected .established .established = .established ∧
    headOffice.expected .established .negated = .negated ∧
    headOffice.expected .established .undetermined = .undetermined ∧
    incoming.expected .established .negated f o = .negated ∧
    incoming.expected .established .undetermined f .established = .undetermined := by
  cases f <;> cases o <;> decide

/-- 第一项核定期检查是否履行，第二项核是否触发及时清理。 -/
@[legal_model] def stock :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 54 "1"
        "食品经营者应当按照保证食品安全的要求贮存食品，定期检查库存食品，及时清理变质或者超过保质期的食品。"
     methods := [.literal]
     conclusion := "定期检查与及时清理分别核对。变质或已超过保质期任一成立即须及时清理。"
     scopeNote := "限食品经营者的库存食品。届满本身不作已经超过处理，不计算保质期。"
     externalFacts := ["经营者及库存、履行定期检查、食品变质、已超过保质期。"] },
   fun operator checked spoiled past =>
     if operator = .established then (checked, spoiled.or past)
     else (.undetermined, .undetermined)⟩

theorem food_stock_clearance (c s p : FactStatus) :
    (stock.expected .established c s p).1 = c ∧
    ((stock.expected .established c s p).2 = .established ↔
      s = .established ∨ p = .established) ∧
    ((stock.expected .established c s p).2 = .negated ↔
      s = .negated ∧ p = .negated) := by
  cases c <;> cases s <;> cases p <;> decide

/-- 制定与实施合看，另核本次原料采购禁令。 -/
@[legal_model] def ingredients :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 55 "1"
        "餐饮服务提供者应当制定并实施原料控制要求，不得采购不符合食品安全标准的食品原料。"
     methods := [.literal]
     conclusion := "原料控制须既制定又实施。原料不符合食品安全标准即禁止采购。"
     scopeNote := "限餐饮服务提供者拟采购食品原料，不评价信息公示。"
     externalFacts := ["主体及采购场景、已制定要求、已实施控制措施、原料符合食品安全标准。"] },
   fun caterer formulated applied conforms =>
     if caterer = .established then (formulated.and applied, conforms.not)
     else (.undetermined, .undetermined)⟩

theorem catering_control_and_purchase (f a c : FactStatus) :
    (ingredients.expected .established f a c =
      ((if f = .negated ∨ a = .negated then .negated
        else if f = .established ∧ a = .established then .established else .undetermined),
       (if c = .established then .negated else if c = .negated then .established
        else .undetermined))) := by
  cases f <;> cases a <;> cases c <;> decide

/-- 是否已检查和是否已发现所指情形分别取证，发现途径不限于本次检查。 -/
@[legal_model] def preparation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 55 "2"
        "餐饮服务提供者在加工过程中应当检查待加工的食品及原料，发现有本法第三十四条第六项规定情形的，不得加工或者使用。"
     methods := [.literal]
     conclusion := "加工中应检查，发现转致情形即禁止加工或使用。另查该时点已有禁令却仍加工或使用。"
     scopeNote := "只核本款发现条件，不展开所转致的条文，不由未发现推出可以使用。"
     externalFacts := ["餐饮服务提供者加工场景、已检查待加工食品及原料、在所查时点已发现所指情形、该时点后加工或使用该对象。"] },
   fun caterer checked found proceeded =>
     if caterer = .established then (checked, found, found.and proceeded)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem catering_discovery_independent (c f u : FactStatus) :
    let result := preparation.expected .established c f u
    result.1 = c ∧ result.2.1 = f ∧
    (result.2.2 = .established ↔ f = .established ∧ u = .established) ∧
    (result.2.2 = .negated ↔ f = .negated ∨ u = .negated) := by
  cases c <;> cases f <;> cases u <;> decide

example : preparation.expected .established .negated .established .negated =
    (.negated, .established, .negated) := by rfl

/-- 第一项是使用禁令，第二项是已委托却未选符合条件的集中消毒单位。 -/
@[legal_model] def utensils :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 56 "2"
        "餐饮服务提供者应当按照要求对餐具、饮具进行清洗消毒，不得使用未经清洗消毒的餐具、饮具；餐饮服务提供者委托清洗消毒餐具、饮具的，应当委托符合本法规定条件的餐具、饮具集中消毒服务单位。"
     methods := [.literal]
     conclusion := "清洗和消毒缺一即不得使用。委托时另查受托单位，不以受托资格代替实际清洗消毒。"
     scopeNote := "限餐饮服务提供者所用餐饮具。受托方条件针对拟选或实选对象，未委托时不据此评价对象。"
     externalFacts := ["主体及用具、已经清洗、已经消毒、是否委托、对象为符合本法条件的集中消毒服务单位。"] },
   fun caterer washed disinfected entrusted qualified =>
     if caterer = .established then
       ((washed.and disinfected).not, entrusted.and qualified.not)
     else (.undetermined, .undetermined)⟩

theorem catering_use_prohibition (w d e q : FactStatus) :
    ((utensils.expected .established w d e q).1 = .established ↔
      w = .negated ∨ d = .negated) ∧
    ((utensils.expected .established w d e q).1 = .negated ↔
      w = .established ∧ d = .established) := by
  cases w <;> cases d <;> cases e <;> cases q <;> decide

theorem catering_contractor_gap (w d e q : FactStatus) :
    ((utensils.expected .established w d e q).2 = .established ↔
      e = .established ∧ q = .negated) ∧
    ((utensils.expected .established w d e q).2 = .negated ↔
      e = .negated ∨ q = .established) := by
  cases w <;> cases d <;> cases e <;> cases q <;> decide

/-- 对已从供餐单位订餐的集中用餐单位食堂，分别查来源与食品查验。 -/
@[legal_model] def orderedMeal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 57 "1"
        "学校、托幼机构、养老机构、建筑工地等集中用餐单位的食堂应当严格遵守法律、法规和食品安全标准；从供餐单位订餐的，应当从取得食品生产经营许可的企业订购，并按照要求对订购的食品进行查验。"
     methods := [.literal]
     conclusion := "供餐方须同时是企业并取得相应食品生产经营许可。订购食品仍须按要求查验。"
     scopeNote := "核对集中用餐单位食堂从供餐单位订餐的情形，不穷尽集中用餐单位范围或判断供餐方加工。"
     externalFacts := ["食堂及订餐事实、供餐方企业身份、供餐方取得相应许可、已按要求查验所订食品。"] },
   fun order enterprise licensed checked =>
     if order = .established then (enterprise.and licensed, checked)
     else (.undetermined, .undetermined)⟩

theorem catering_meal_source_and_check (e l c : FactStatus) :
    (orderedMeal.expected .established e l c).2 = c ∧
    ((orderedMeal.expected .established e l c).1 = .established ↔
      e = .established ∧ l = .established) ∧
    ((orderedMeal.expected .established e l c).1 = .negated ↔
      e = .negated ∨ l = .negated) := by
  cases e <;> cases l <;> cases c <;> decide

/-- 同一批次的检验合格先后条件和出厂随证情况。序号按真实事件顺序，非钟表读数。 -/
@[legal_model] def batchRelease :
    LegalModel (FactStatus → FactStatus → Option (Option Nat) → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 58 "2"
        "餐具、饮具集中消毒服务单位应当对消毒餐具、饮具进行逐批检验，检验合格后方可出厂，并应当随附消毒合格证明。"
     methods := [.literal]
     assumptions := ["合格证据外层缺值表示待核，内层缺值表示已确认无合格结论。序号从零起，同序表示确证同时。先后无法分辨时缺值，顺序不明不证明未检验。"]
     conclusion := "逐批检验合格须严格先于该批出厂，随附证明另核。"
     scopeNote := "限集中消毒服务单位已出厂的该批餐饮具。未获合格结论与缺少顺序证据须区分。"
     externalFacts := ["单位及出厂批次、随附消毒合格证明、该批首次有效检验合格和出厂的事件序号。"] },
   fun unit attached passed shipped =>
     if unit = .established then
       (match passed, shipped with
        | some none, _ => .negated
        | some (some p), some s => if p < s then .established else .negated
        | _, _ => .undetermined, attached)
     else (.undetermined, .undetermined)⟩

theorem catering_batch_strict_order (a : FactStatus) (p s : Nat) :
    batchRelease.expected .established a (some (some p)) (some s) =
      ((if s ≤ p then .negated else .established), a) := by
  by_cases h : p < s
  · simp [batchRelease, h, Nat.not_le.mpr h]
  · simp [batchRelease, h, Nat.le_of_not_lt h]

theorem catering_batch_adjacent (a : FactStatus) (n : Nat) :
    batchRelease.expected .established a (some (some n)) (some (n+1)) = (.established, a) ∧
    batchRelease.expected .established a (some (some n)) (some n) = (.negated, a) ∧
    batchRelease.expected .established a (some (some (n+1))) (some n) = (.negated, a) := by
  simp [catering_batch_strict_order]

theorem catering_batch_missing_order (a : FactStatus) (t : Option Nat) (n : Nat) :
    batchRelease.expected .established a none t = (.undetermined, a) ∧
    batchRelease.expected .established a (some (some n)) none = (.undetermined, a) ∧
    batchRelease.expected .established a (some none) t = (.negated, a) := by
  exact ⟨rfl, rfl, rfl⟩

/-- 即使集中消毒单位该批先合格后出厂，餐饮服务提供者仍须核实使用时的状态。 -/
theorem catering_dispatch_not_use (n : Nat) (e q : FactStatus) :
    batchRelease.expected .established .negated (some (some n)) (some (n+1)) =
      (.established, .negated) ∧
    (utensils.expected .established .established .undetermined e q).1 = .undetermined := by
  exact ⟨(catering_batch_adjacent _ n).1, rfl⟩

/-- 逐一代入每个入口的主体与业务范围，否定或缺证均不作范围内判断。 -/
theorem catering_scope_unresolved (r a b c d : FactStatus) (p : Option (Option Nat)) (s : Option Nat)
    (h : r ≠ .established) :
    incoming.expected r a b c = .undetermined ∧
    headOffice.expected r a = .undetermined ∧
    stock.expected r a b c = (.undetermined, .undetermined) ∧
    ingredients.expected r a b c = (.undetermined, .undetermined) ∧
    preparation.expected r a b c = (.undetermined, .undetermined, .undetermined) ∧
    utensils.expected r a b c d = (.undetermined, .undetermined) ∧
    orderedMeal.expected r a b c = (.undetermined, .undetermined) ∧
    batchRelease.expected r a p s = (.undetermined, .undetermined) := by
  simp [incoming, headOffice, stock, ingredients, preparation, utensils, orderedMeal,
    batchRelease, h]

example :
    [incoming.reading,
     headOffice.reading,
     stock.reading,
     ingredients.reading,
     preparation.reading,
     utensils.reading,
     orderedMeal.reading,
     batchRelease.reading].map (fun r =>
      ((r.source.provision.article, r.source.provision.paragraph),
       r.supporting.map (fun x => (x.source.provision.article, x.source.provision.paragraph)))) =
    [((53, "1"), []),
     ((53, "3"), []),
     ((54, "1"), []),
     ((55, "1"), []),
     ((55, "2"), []),
     ((56, "2"), []),
     ((57, "1"), []),
     ((58, "2"), [])] := by rfl

end CnLaw.Semantics.FoodSafety.CateringChecks
