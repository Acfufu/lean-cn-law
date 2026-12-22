import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国节约能源法》公共机构用能、目录与扶持
2018-10-26 第二次修正并施行。第50、51条查运行、审计和采购，
第56、58条区分大纲与推广目录，第61、64条区分政策对象与优先入录。
https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673623.shtml

每次只核同一对象、同一事项。单项证据冲突或缺失传未定。
程序要件可以核否，主体未确认时不评价该主体履行或待遇。
-/

namespace CnLaw.Semantics.Ecology.EnergyCatalogues.ProcurementAndSupport
open CnLaw CnLaw.Organization

/-- 公共机构的管理行为与实际运行状态分别取证。 -/
@[legal_model] def operation : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 50 "1"
       "公共机构应当加强本单位用能系统管理，保证用能系统的运行符合国家相关标准。"
     methods := [.literal]
     conclusion := "加强管理与保证运行达标均须核实，单有达标结果不能证明加强了管理。"
     scopeNote := "只查本单位用能系统。"
     externalFacts := ["公共机构身份、加强管理、运行符合国家相关标准。"] },
   fun institution managed conforms =>
     if institution = .established then managed.and conforms else .undetermined⟩

theorem energy_system_duties (i m c : FactStatus) :
    operation.expected i m c =
      (if i ≠ .established then .undetermined
       else if m = .negated ∨ c = .negated then .negated
       else if m = .established ∧ c = .established then .established else .undetermined) := by
  cases i <;> cases m <;> cases c <;> decide

/-- 分列按规定审计与依结果采取措施的履行。结果存在与审计合规并非同一事实。 -/
@[legal_model] def audit : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 50 "2"
       "公共机构应当按照规定进行能源审计，并根据能源审计结果采取提高能源利用效率的措施。"
     methods := [.literal]
     conclusion := "审计义务独立。能核对结果时才据此评价后续措施，措施须针对该结果提高能效。"
     scopeNote := "没有结果却称已依结果采取措施时，后一项未定。不自设完成期限。"
     externalFacts := ["公共机构身份、按规定进行审计、已有审计结果、依该结果采取提高能效的措施。"] },
   fun institution compliant result response =>
     if institution = .established then
       (compliant, if result = .established then response else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem energy_audit_sequence (a r m : FactStatus) :
    audit.expected .established a r m =
      (a, if r ≠ .established then .undetermined else m) := by
  cases r <;> rfl

theorem energy_audit_subject (i a r m : FactStatus) (h : i ≠ .established) :
    audit.expected i a r m = (.undetermined, .undetermined) := by
  simp [audit, h]

example : audit.expected .established .negated .established .established =
    (.negated, .established) := rfl

/-- 对象类别可重叠。产品、设备在采购时核用能属性，推广和扶持另核节能属性。 -/
@[legal_model, legal_non_action] inductive Item where
  | product | equipment | technology
  deriving DecidableEq, Repr

@[legal_model] def buyKinds : LegalModel (List Item) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 51 "1"
       "公共机构采购用能产品、设备，应当优先采购列入节能产品、设备政府采购名录中的产品、设备。"
     methods := [.literal]
     conclusion := "产品和设备分别认定，任一类别均在列。"
     scopeNote := "仅限定本款所列对象类别。" },
   [.product, .equipment]⟩

@[legal_model] def buyKindsTerms : LegalModel.EnumerationMapping buyKinds :=
  { entries := [("产品", [.product]), ("设备", [.equipment])] }

/-- 按引用的明列范围逐类查同一对象，有一类成立即可。 -/
@[legal_model] def withinKinds (kinds : List Item) (facts : Item → FactStatus) : FactStatus :=
  kinds.foldr (fun k rest => (facts k).or rest) .negated

/-- 两项原文条件及无禁令时可落实的优先顺位。后者不授予采购许可。 -/
@[legal_model] structure Purchase where
  listedPriority : FactStatus
  prohibition : FactStatus
  usablePriority : FactStatus
  deriving DecidableEq

@[legal_model] def purchase : LegalModel
    (FactStatus → (Item → FactStatus) → FactStatus → FactStatus → Purchase) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 51 "1"
       "公共机构采购用能产品、设备，应当优先采购列入节能产品、设备政府采购名录中的产品、设备。禁止采购国家明令淘汰的用能产品、设备。"
     methods := [.literal, .systematic]
     conclusion := "采购名录与明令淘汰各查一项。优先顺位不能解除禁止，故落实优先还须排除禁令。"
     scopeNote := "公共机构拟采购同一对象。两项同时命中也保留原始条件，不判断其他采购限制。"
     externalFacts := ["公共机构采购、用能产品或设备属性、列入政府采购名录、国家明令淘汰。"] },
   fun institution facts listed obsolete =>
     if institution = .established then
       let item := withinKinds buyKinds.expected facts
       ⟨item.and listed, item.and obsolete, (item.and listed).and obsolete.not⟩
     else ⟨.undetermined, .undetermined, .undetermined⟩⟩

theorem energy_purchase_scope (i : FactStatus) (f : Item → FactStatus) (l o : FactStatus) :
    purchase.expected i f l o =
      (if i ≠ .established then ⟨.undetermined, .undetermined, .undetermined⟩
       else
         let k := (f .product).or (f .equipment)
         ⟨k.and l, k.and o, (k.and l).and o.not⟩) := by
  have hk : withinKinds buyKinds.expected f = (f .product).or (f .equipment) := by
    change (f .product).or ((f .equipment).or .negated) = _
    cases f .equipment <;> rfl
  cases i <;> simp [purchase, hk]

theorem energy_listed_but_banned (f : Item → FactStatus)
    (h : f .product = .established ∨ f .equipment = .established) :
    purchase.expected .established f .established .established =
      ⟨.established, .established, .negated⟩ ∧
    purchase.expected .established f .established .undetermined =
      ⟨.established, .undetermined, .undetermined⟩ ∧
    purchase.expected .established f .established .negated =
      ⟨.established, .negated, .established⟩ := by
  have hk : (f .product).or (f .equipment) = .established := by
    rcases h with h | h
    · rw [h]; rfl
    · rw [h]; cases f .product <;> rfl
  simp only [energy_purchase_scope, hk]
  decide

/-- 分开核对编制机关组合与制定、公布两步是否齐全。 -/
@[legal_model] structure CatalogueProcedure where
  competentTeam : FactStatus
  complete : FactStatus
  deriving DecidableEq

@[legal_model] def procurementRoll : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → CatalogueProcedure) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 51 "2"
       "节能产品、设备政府采购名录由省级以上人民政府的政府采购监督管理部门会同同级有关部门制定并公布。"
     methods := [.literal]
     conclusion := "省级在内。须由该层级政府采购监督管理部门会同同级有关部门，制定和公布都要核对。"
     scopeNote := "只检查程序要件，不推定名录效力。"
     externalFacts := ["省级以上、政府采购监督管理部门、会同同级有关部门、制定、公布。"] },
   fun level supervisor peers made published =>
     let team := (level.and supervisor).and peers
     ⟨team, team.and (made.and published)⟩⟩

theorem energy_procurement_authority (l s p m b : FactStatus) :
    (procurementRoll.expected l s p m b).complete = .established ↔
      l = .established ∧ s = .established ∧ p = .established ∧
      m = .established ∧ b = .established := by
  simp only [procurementRoll, FactStatus.and_eq_established_iff, and_assoc]

theorem energy_procurement_evidence (l s p m b : FactStatus) :
    procurementRoll.expected l s p m b =
      ⟨p.and (s.and l), (b.and m).and (p.and (s.and l))⟩ := by
  have rev (a c : FactStatus) : a.and c = c.and a := by
    cases a <;> cases c <;> rfl
  simp only [procurementRoll, rev]

theorem energy_procurement_levels (m b : FactStatus) :
    procurementRoll.expected .negated .established .established m b = ⟨.negated, .negated⟩ ∧
    procurementRoll.expected .established .established .established m b =
      ⟨.established, m.and b⟩ ∧
    procurementRoll.expected .established .established .negated m b = ⟨.negated, .negated⟩ := by
  cases m <;> cases b <;> decide

@[legal_model] def outline : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 56 "1"
       "国务院管理节能工作的部门会同国务院科技主管部门发布节能技术政策大纲"
     methods := [.literal]
     conclusion := "大纲发布要求国务院节能管理部门会同国务院科技主管部门，不能只核发布行为。"
     scopeNote := "仅核发布程序，不评估指导效果。"
     externalFacts := ["国务院管理节能工作的部门牵头、会同国务院科技主管部门、发布大纲。"] },
   fun lead science issued => (lead.and science).and issued⟩

theorem energy_outline_team (l s i : FactStatus) :
    outline.expected l s i =
      (if l = .negated ∨ s = .negated ∨ i = .negated then .negated
       else if l = .established ∧ s = .established ∧ i = .established then .established
       else .undetermined) := by
  cases l <;> cases s <;> cases i <;> decide

@[legal_model] def promotionKinds : LegalModel (List Item) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 58 "1"
       "国务院管理节能工作的部门会同国务院有关部门制定并公布节能技术、节能产品的推广目录"
     methods := [.literal]
     conclusion := "节能技术与节能产品分别在列，不要求兼具。"
     scopeNote := "仅限定本款所列对象类别。" },
   [.technology, .product]⟩

@[legal_model] def promotionKindsTerms : LegalModel.EnumerationMapping promotionKinds :=
  { entries := [("节能技术", [.technology]), ("节能产品", [.product])] }

@[legal_model] def promotionRoll : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → CatalogueProcedure) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 58 "1"
       "国务院管理节能工作的部门会同国务院有关部门制定并公布节能技术、节能产品的推广目录"
     methods := [.literal]
     conclusion := "推广目录须由国务院节能管理部门会同国务院有关部门制定并公布。"
     scopeNote := "会同对象按具体事项核定，不据程序记录推定某项实际入录。"
     externalFacts := ["国务院管理节能工作的部门牵头、会同国务院有关部门、制定、公布。"] },
   fun lead partners made published =>
     let team := lead.and partners
     ⟨team, team.and (made.and published)⟩⟩

theorem energy_promotion_procedure (l p m b : FactStatus) :
    promotionRoll.expected l p m b = ⟨p.and l, (b.and m).and (p.and l)⟩ := by
  cases l <;> cases p <;> cases m <;> cases b <;> rfl

theorem energy_outline_vs_roll (p : FactStatus) :
    outline.expected .established .established .established = .established ∧
    promotionRoll.expected .established p .established .negated = ⟨p, .negated⟩ ∧
    promotionRoll.expected .established p .established .established = ⟨p, p⟩ := by
  cases p <;> decide

@[legal_model] def supportKinds : LegalModel (List Item) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 61 "1"
       "国家对生产、使用列入本法第五十八条规定的推广目录的需要支持的节能技术、节能产品，实行税收优惠等扶持政策。"
     methods := [.literal]
     conclusion := "节能技术与节能产品分别在列，不要求兼具。"
     scopeNote := "仅限定本款所列对象类别。" },
   [.technology, .product]⟩

@[legal_model] def supportKindsTerms : LegalModel.EnumerationMapping supportKinds :=
  { entries := [("节能技术", [.technology]), ("节能产品", [.product])] }

/-- 生产与使用是两条路径。推广目录身份独立取证，不以采购名录或证书替代。 -/
@[legal_model] def support : LegalModel
    ((Item → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 61 "1"
       "国家对生产、使用列入本法第五十八条规定的推广目录的需要支持的节能技术、节能产品，实行税收优惠等扶持政策。"
     supporting := [⟨promotionKinds.reading.source, .relatedProvision, "限定转引的推广目录及对象。"⟩]
     methods := [.literal, .systematic]
     conclusion := "生产或使用其一即可，所涉节能技术或产品还要入推广目录且需要支持。"
     scopeNote := "只判断国家扶持政策的对象条件，不确认个案减免。"
     externalFacts := ["节能类别、列入推广目录、需要支持、生产、使用。"] },
   fun f listed need produce use =>
     let eligible := withinKinds supportKinds.expected f
     (eligible.and listed).and (need.and (produce.or use))⟩

theorem energy_support_routes (f : Item → FactStatus) (l n p u : FactStatus) :
    support.expected f l n p u = .established ↔
      (f .technology = .established ∨ f .product = .established) ∧
      l = .established ∧ n = .established ∧ (p = .established ∨ u = .established) := by
  have either (a b : FactStatus) : a.or b = .established ↔
      a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  simp [support, withinKinds, supportKinds, FactStatus.and_eq_established_iff, either, and_assoc]

theorem energy_support_exclusions (f : Item → FactStatus) (l n p u : FactStatus) :
    support.expected f l n p u = .negated ↔
      (f .technology = .negated ∧ f .product = .negated) ∨
      l = .negated ∨ n = .negated ∨ (p = .negated ∧ u = .negated) := by
  have veto (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp [support, withinKinds, supportKinds, veto, FactStatus.or_eq_negated_iff, or_assoc]

theorem energy_cross_catalogue (f : Item → FactStatus) (l n p u : FactStatus) :
    support.expected f l n p u =
      (withinKinds promotionKinds.expected f).and (l.and (n.and (p.or u))) := by
  have assoc (a b c : FactStatus) : (a.and b).and c = a.and (b.and c) := by
    cases a <;> cases b <;> cases c <;> rfl
  exact assoc _ _ _

-- 同一节能产品已入推广目录，但没有入采购名录。
example :
    let f : Item → FactStatus := fun k => if k = .product then .established else .negated
    support.expected f .established .established .undetermined .established = .established ∧
    purchase.expected .established f .negated .negated = ⟨.negated, .negated, .negated⟩ := by
  decide

@[legal_model] def priorityKinds : LegalModel (List Item) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 64 "1"
       "政府采购监督管理部门会同有关部门制定节能产品、设备政府采购名录，应当优先列入取得节能产品认证证书的产品、设备。"
     methods := [.literal]
     conclusion := "产品和设备分别认定，任一类别均在列。"
     scopeNote := "仅限定本款所列对象类别。" },
   [.product, .equipment]⟩

@[legal_model] def priorityKindsTerms : LegalModel.EnumerationMapping priorityKinds :=
  { entries := [("产品", [.product]), ("设备", [.equipment])] }

/-- 编制名录时先查主体组合，再查获证对象的优先列入条件，不要求已公布。 -/
@[legal_model] def inclusion : LegalModel
    (FactStatus → FactStatus → FactStatus → (Item → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 64 "1"
       "政府采购监督管理部门会同有关部门制定节能产品、设备政府采购名录，应当优先列入取得节能产品认证证书的产品、设备。"
     supporting := [⟨procurementRoll.reading.source, .relatedProvision, "同一政府采购名录的编制权限。"⟩]
     methods := [.literal, .systematic]
     conclusion := "在制定阶段，对取得节能产品认证证书的产品、设备优先列入。实际入录另查。"
     scopeNote := "编制主体组合未确立时不对该主体作结论。"
     externalFacts := ["省级以上、政府采购监督管理部门、会同同级有关部门、产品或设备属性、获证。"] },
   fun l s p f cert =>
     let team := (procurementRoll.expected l s p .undetermined .undetermined).competentTeam
     if team = .established then (withinKinds priorityKinds.expected f).and cert else .undetermined⟩

theorem energy_inclusion_stage (l s p : FactStatus) (f : Item → FactStatus) (c : FactStatus) :
    inclusion.expected l s p f c =
      (if l = .established ∧ s = .established ∧ p = .established
       then ((f .product).or (f .equipment)).and c else .undetermined) := by
  have hk : withinKinds priorityKinds.expected f = (f .product).or (f .equipment) := by
    change (f .product).or ((f .equipment).or .negated) = _
    cases f .equipment <;> rfl
  simp only [inclusion, procurementRoll, FactStatus.and_eq_established_iff, and_assoc, hk]

theorem energy_certificate_not_listing (f : Item → FactStatus) (h : f .equipment = .established)
    (l : FactStatus) :
    inclusion.expected .established .established .established f .established = .established ∧
    purchase.expected .established f l .negated = ⟨l, .negated, l⟩ := by
  simp only [energy_inclusion_stage, energy_purchase_scope, h]
  cases f .product <;> cases l <;> decide

example : support.expected (fun _ => .established) .established .undetermined
    .established .negated = .undetermined := rfl

-- 按原文顺序锁定主引与辅引位置。
example :
    (let r := operation.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((50, "1"), []) := rfl

example :
    (let r := audit.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((50, "2"), []) := rfl

example :
    (let r := buyKinds.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((51, "1"), []) := rfl

example :
    (let r := purchase.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((51, "1"), []) := rfl

example :
    (let r := procurementRoll.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((51, "2"), []) := rfl

example :
    (let r := outline.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((56, "1"), []) := rfl

example :
    (let r := promotionKinds.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((58, "1"), []) := rfl

example :
    (let r := promotionRoll.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((58, "1"), []) := rfl

example :
    (let r := supportKinds.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((61, "1"), []) := rfl

example :
    (let r := support.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((61, "1"), [(58, "1")]) := rfl

example :
    (let r := priorityKinds.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((64, "1"), []) := rfl

example :
    (let r := inclusion.reading
     ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    ((64, "1"), [(51, "2")]) := rfl

end CnLaw.Semantics.Ecology.EnergyCatalogues.ProcurementAndSupport
