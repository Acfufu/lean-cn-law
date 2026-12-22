import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国节约能源法》节能监管、地方标准与用能限制
2018-10-26 第二次修正并施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_0cfc85aa82984eb2b10a5c8b63368bf0.html

第10、12条区分职责与实际履职，第13、14条分查报批和备案，
第16、17条区分单位产品能耗、设备能效与明令淘汰。
每次只核同一事项。证据冲突或不齐的单项事实记未定，否定某项条件不授予许可。
-/

namespace CnLaw.Semantics.EnergyStandards
open CnLaw CnLaw.Organization

/-- 地方有关部门的事项归责与接受同级节能主管部门指导的履行情况。 -/
@[legal_model] def localRemit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 10 "2"
       "县级以上地方各级人民政府有关部门在各自的职责范围内负责节能监督管理工作，并接受同级管理节能工作的部门的指导。"
     methods := [.literal]
     conclusion := "县级也在内。职责范围决定该事项是否由该部门负责，接受指导情况不反向决定职责。"
     scopeNote := "只评价本事项，主体不符或职责未确认时不评价指导履行。"
     externalFacts := ["是否县级以上地方政府有关部门、事项是否在职责内、是否接受同级节能主管部门指导。"] },
   fun qualified withinDuty guided =>
     let assigned := if qualified = .established then withinDuty else .undetermined
     (assigned, if assigned = .established then guided else .undetermined)⟩

theorem energy_local_mandate (d g : FactStatus) :
    localRemit.expected .established d g =
      (d, if d = .established then g else .undetermined) ∧
    localRemit.expected .negated d g = (.undetermined, .undetermined) ∧
    localRemit.expected .undetermined d g = (.undetermined, .undetermined) := by
  cases d <;> exact ⟨rfl, rfl, rfl⟩

/-- 禁止收费的情境与实际收费命中禁令分列。 -/
@[legal_model] def supervisionFee :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 12 "2"
       "履行节能监督管理职责不得向监督管理对象收取费用。"
     methods := [.literal]
     conclusion := "履职时对监管对象即有禁令，实际收费另查。"
     scopeNote := "不从一般职责推定实际履职，也不评价其他收费依据。"
     externalFacts := ["实际履行节能监督管理职责、相对人属于该监管对象、向其收费。"] },
   fun acting target charged =>
     let bar := acting.and target
     (bar, bar.and charged)⟩

theorem energy_fee_conditions (a t c : FactStatus) :
    let r := supervisionFee.expected a t c
    (r.1 = .established ↔ a = .established ∧ t = .established) ∧
    (r.1 = .negated ↔ a = .negated ∨ t = .negated) ∧
    (r.2 = .established ↔ a = .established ∧ t = .established ∧ c = .established) ∧
    (r.2 = .negated ↔ a = .negated ∨ t = .negated ∨ c = .negated) := by
  cases a <;> cases t <;> cases c <;> decide

/-- 仅问省级地方节能标准的一般报批要求及其完成情况。 -/
@[legal_model] def approval :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 13 "4"
       "省、自治区、直辖市制定严于强制性国家标准、行业标准的地方节能标准，由省、自治区、直辖市人民政府报经国务院批准；本法另有规定的除外。"
     methods := [.literal]
     conclusion := "严于适用基准且本法无特别规定才走一般报批程序。只报未获批不能算完成。"
     scopeNote := "限省、自治区、直辖市制定地方节能标准。比较基准及特别规定适用性须另核。"
     externalFacts := ["严格性、是否本法另有规定、省级政府已报、该次报请获国务院批准。"] },
   fun stricter special submitted granted =>
     let required := stricter.and special.not
     (required, if required = .established then
       if submitted = .negated ∧ granted = .established then .undetermined
       else submitted.and granted
     else .undetermined)⟩

theorem energy_approval_exception (s x r g : FactStatus) :
    let a := approval.expected s x r g
    (a.1 = .established ↔ s = .established ∧ x = .negated) ∧
    (a.1 = .negated ↔ s = .negated ∨ x = .established) ∧
    (a.1 ≠ .established → a.2 = .undetermined) := by
  cases s <;> cases x <;> cases r <;> cases g <;> decide

theorem energy_submission_result (r g : FactStatus) :
    let done := (approval.expected .established .negated r g).2
    (done = .established ↔ r = .established ∧ g = .established) ∧
    (done = .negated ↔ g = .negated ∨ (r = .negated ∧ g = .undetermined)) ∧
    (r = .negated → g = .established → done = .undetermined) := by
  cases r <;> cases g <;> decide

/-- 省级建设主管部门的制定条件和制定后双备案分开核。 -/
@[legal_model] def buildingFiling :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 14 "2"
       "省、自治区、直辖市人民政府建设主管部门可以根据本地实际情况，制定严于国家标准或者行业标准的地方建筑节能标准，并报国务院标准化主管部门和国务院建设主管部门备案。"
     methods := [.literal]
     conclusion := "两种标准任一比较成立即可。制定后向两个主管部门备案，不能任选其一。"
     scopeNote := "限省级建设主管部门。即使制定依据待核，仍可核实已制定标准的两处备案事实。"
     externalFacts := ["根据本地实际、严于国家标准、严于行业标准、已制定、向国务院标准化及建设主管部门分别备案。"] },
   fun localBasis national industry made standardFiled constructionFiled =>
     (localBasis.and (national.or industry),
      if made = .established then standardFiled.and constructionFiled else .undetermined)⟩

theorem energy_building_basis (l n i m s c : FactStatus) :
    let b := (buildingFiling.expected l n i m s c).1
    (b = .established ↔ l = .established ∧ (n = .established ∨ i = .established)) ∧
    (b = .negated ↔ l = .negated ∨ (n = .negated ∧ i = .negated)) := by
  change (l.and (n.or i) = _ ↔ _) ∧ (l.and (n.or i) = _ ↔ _)
  cases l <;> cases n <;> cases i <;> decide

theorem energy_dual_filing (l n i m s c : FactStatus) :
    let f := (buildingFiling.expected l n i m s c).2
    (f = .established ↔ m = .established ∧ s = .established ∧ c = .established) ∧
    (f = .negated ↔ m = .established ∧ (s = .negated ∨ c = .negated)) := by
  simp only [buildingFiling]
  cases m <;> cases s <;> cases c <;> decide

/-- 在特别规定已核定适用时，一般报批不触发仍可缺一处备案。 -/
theorem energy_special_filing (r g : FactStatus) :
    approval.expected .established .established r g = (.negated, .undetermined) ∧
    buildingFiling.expected .established .established .established .established
      .established .negated = (.established, .negated) := by
  exact ⟨rfl, rfl⟩

/-- 同一生产单位的单位产品能耗与适用限额。以相同单位、共同正分母下的分子比较。 -/
@[legal_model] def quota :
    LegalModel (Option (Nat × Nat) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 16 "2"
       "生产过程中耗能高的产品的生产单位，应当执行单位产品能耗限额标准。对超过单位产品能耗限额标准用能的生产单位，由管理节能工作的部门按照国务院规定的权限责令限期治理。"
     methods := [.literal]
     conclusion := "超过严格排除相等。先判超限，再核管理节能工作的部门有无相应限期治理权限。"
     scopeNote := "限已核适用限额的生产单位。无权时不作该机关的处置判断，不推及其他机关。"
     assumptions := ["同口径精确折算，任一值缺失或不可比时整对缺省。"]
     externalFacts := ["实际单位产品能耗、适用限额、该部门依国务院规定对本事项的权限。"] },
   fun figures empowered =>
     let excess := match figures with
       | none => FactStatus.undetermined
       | some (actual, limit) => FactStatus.ofBool (decide (limit < actual))
     (excess, if empowered = .established then excess else .undetermined)⟩

theorem energy_quota_comparison (a k : Nat) (p : FactStatus) :
    quota.expected (some (a, k)) p =
      if a ≤ k then (.negated, if p = .established then .negated else .undetermined)
      else (.established, if p = .established then .established else .undetermined) := by
  by_cases h : a ≤ k
  · simp [quota, h, Nat.not_lt.mpr h, FactStatus.ofBool]
  · simp [quota, h, Nat.lt_of_not_ge h, FactStatus.ofBool]

theorem energy_quota_neighbors (k : Nat) :
    quota.expected (some (k - 1, k)) .established = (.negated, .negated) ∧
    quota.expected (some (k, k)) .established = (.negated, .negated) ∧
    quota.expected (some (k + 1, k)) .established = (.established, .established) := by
  simp [energy_quota_comparison]

theorem energy_quota_missing (p : FactStatus) :
    quota.expected none p = (.undetermined, .undetermined) := by
  cases p <;> rfl

/-- 两个分句的对象按所问类别核查，同一物兼有不同属性时分别代入。 -/
@[legal_model, legal_non_action] inductive ObjectKind where
  | product -- 用能产品
  | equipment -- 用能设备
  | process -- 生产工艺
  deriving DecidableEq, Repr

@[legal_model] def marketObjects : LegalModel (List ObjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 17 "1"
       "禁止生产、进口、销售国家明令淘汰或者不符合强制性能源效率标准的用能产品、设备"
     methods := [.literal]
     conclusion := "生产、进口、销售三者共用产品和设备范围。"
     scopeNote := "不据此判断使用。" },
   [.product, .equipment]⟩

@[legal_model] def marketTerms : LegalModel.EnumerationMapping marketObjects :=
  { entries := [("用能产品", [.product]), ("设备", [.equipment])] }

@[legal_model] def useObjects : LegalModel (List ObjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 17 "1"
       "禁止使用国家明令淘汰的用能设备、生产工艺。"
     methods := [.literal]
     conclusion := "使用分句明列用能设备和生产工艺。"
     scopeNote := "不把仅具产品属性者自动视作设备。" },
   [.equipment, .process]⟩

@[legal_model] def useTerms : LegalModel.EnumerationMapping useObjects :=
  { entries := [("用能设备", [.equipment]), ("生产工艺", [.process])] }

/-- 第一项为生产、进口、销售各自共用的禁令条件，第二项为使用禁令条件。 -/
@[legal_model] def prohibitions :
    LegalModel (Option ObjectKind → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := marketObjects.reading.source
     supporting := [⟨useObjects.reading.source, .relatedProvision, "分号后另列使用禁令。"⟩]
     methods := [.literal]
     conclusion := "明令淘汰与强制能效不达标任一足以触发前句，后句只取明令淘汰。"
     scopeNote := "仅判断所给类别是否命中各分句，不推断其他规范下的许可或处罚。"
     externalFacts := ["对象类别（未核定传空值）、国家明令淘汰、不符合强制性能源效率标准。"] },
   fun category obsolete fails =>
     match category with
     | none => (.undetermined, .undetermined)
     | some kind =>
       (if kind ∈ marketObjects.expected then obsolete.or fails else .negated,
        if kind ∈ useObjects.expected then obsolete else .negated)⟩

theorem energy_object_bars (o f : FactStatus) :
    prohibitions.expected (some .product) o f = (o.or f, .negated) ∧
    prohibitions.expected (some .equipment) o f = (o.or f, o) ∧
    prohibitions.expected (some .process) o f = (.negated, o) := by
  exact ⟨rfl, rfl, rfl⟩

theorem energy_equipment_split (f : FactStatus) :
    prohibitions.expected (some .equipment) .established f = (.established, .established) ∧
    prohibitions.expected (some .equipment) .negated f = (f, .negated) ∧
    prohibitions.expected (some .equipment) .undetermined .established = (.established, .undetermined) := by
  cases f <;> exact ⟨rfl, rfl, rfl⟩

theorem energy_category_missing (o f : FactStatus) :
    prohibitions.expected none o f = (.undetermined, .undetermined) := by
  rfl

-- 固定条款及辅引顺序，防止相邻条款错引。
example :
    [localRemit.reading, supervisionFee.reading, approval.reading, buildingFiling.reading,
     quota.reading, marketObjects.reading, useObjects.reading, prohibitions.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
      [((10, "2"), []), ((12, "2"), []), ((13, "4"), []), ((14, "2"), []),
       ((16, "2"), []), ((17, "1"), []), ((17, "1"), []), ((17, "1"), [(17, "1")])] := by
  rfl

end CnLaw.Semantics.EnergyStandards
