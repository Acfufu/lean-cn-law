import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国节约能源法》节能技术推广与公共机构采购
2018-10-26 第二次修正并施行。第50、51条核审计与采购，第56至59条核大纲、
科研投入、推广目录与农村节能。主体身份、适用名录、资金增量均由外部核定。
同一事项缺证或证据冲突传未定。分别评价各环节，不推断处罚或个案采购许可。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_0cfc85aa82984eb2b10a5c8b63368bf0.html
-/

namespace CnLaw.Semantics.PublicEnergy.TechnologyAndProcurement
open CnLaw CnLaw.Organization

/-- 前项查按规定审计，后项查是否据结果采取提高能效的措施。 -/
@[legal_model] def efficiencyAudit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 50 "2"
       "公共机构应当按照规定进行能源审计，并根据能源审计结果采取提高能源利用效率的措施。"
     methods := [.literal, .systematic]
     conclusion := "按规定审计和落实结果分别评价。有措施还要查是否以审计结果为依据。"
     scopeNote := "不从审计程序是否合规推断结果是否存在。不判断实际节能幅度。"
     externalFacts := ["公共机构身份、按规定审计、采取提高能效的措施、措施以该次审计结果为依据。"] },
   fun e audited acted based =>
     if e = .established then
       (audited, if acted = .negated ∧ based = .established then .undetermined else acted.and based)
     else (.undetermined, .undetermined)⟩

theorem energy_audit_followup (a m b : FactStatus) :
    efficiencyAudit.expected .established a m b =
      (a, if m = .negated ∧ b = .established then .undetermined
          else if m = .negated ∨ b = .negated then .negated
          else if m = .established ∧ b = .established then .established else .undetermined) := by
  simp only [efficiencyAudit, ite_true]
  cases m <;> cases b <;> rfl

/-- 第51条的采购对象，设备承接“用能”的限定。 -/
@[legal_model, legal_non_action] inductive Item where
  | product | equipment
  deriving DecidableEq, Repr

@[legal_model] def items : LegalModel (List Item) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 51 "1"
       "公共机构采购用能产品、设备"
     methods := [.literal]
     conclusion := "采购对象可为用能产品或用能设备。"
     scopeNote := "只列本款的对象类别。" },
   [.product, .equipment]⟩

@[legal_model] def itemTerms : LegalModel.EnumerationMapping items :=
  { entries := [("用能产品", [.product]), ("设备", [.equipment])] }

/-- 同一候选标的的名录优先条件和禁止采购条件。两者均不代表实际采购。 -/
@[legal_model] def procurement :
    LegalModel (FactStatus → (Item → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 51 "1"
       "公共机构采购用能产品、设备，应当优先采购列入节能产品、设备政府采购名录中的产品、设备。禁止采购国家明令淘汰的用能产品、设备。"
     methods := [.literal, .systematic]
     conclusion := "优先条款的列名条件和明令淘汰禁令独立检验，列名不能解除禁令。"
     scopeNote := "限公共机构采购。两项同时成立时均予保留，不作准购或中标判断。"
     externalFacts := ["公共机构身份、采购对象分类、适用政府采购名录列名、国家明令淘汰。"] },
   fun e kind listed obsolete =>
     let covered := (items.expected.map kind).foldr FactStatus.or .negated
     if e = .established ∧ covered = .established then (listed, obsolete)
     else (.undetermined, .undetermined)⟩

theorem public_energy_purchase_scope (e : FactStatus) (k : Item → FactStatus)
    (l o : FactStatus) :
    procurement.expected e k l o =
      (if e = .established ∧
          (k .product = .established ∨ k .equipment = .established) then (l, o)
       else (.undetermined, .undetermined)) := by
  simp only [procurement, items, List.map, List.foldr]
  generalize k .product = p, k .equipment = q
  have either : p.or (q.or .negated) = .established ↔
      p = .established ∨ q = .established := by
    cases p <;> cases q <;> decide
  simp only [either]

/-- 即使名录和淘汰证据同时为真，也保留禁令。这是合成测试，不声称存在这样的产品。 -/
theorem listed_equipment_still_barred (k : Item → FactStatus) (hk : k .equipment = .established) :
    procurement.expected .established k .established .established = (.established, .established) := by
  rw [public_energy_purchase_scope]
  simp [hk]

theorem public_energy_unresolved (e : FactStatus) (h : e ≠ .established)
    (a b c : FactStatus) (k : Item → FactStatus) :
    efficiencyAudit.expected e a b c = (.undetermined, .undetermined) ∧
    procurement.expected e k a b = (.undetermined, .undetermined) := by
  simp [efficiencyAudit, procurement, h]

/-- 核同一采购名录的制定和公布。会同情况按环节取证。 -/
@[legal_model] def purchasingList :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 51 "2"
       "节能产品、设备政府采购名录由省级以上人民政府的政府采购监督管理部门会同同级有关部门制定并公布。"
     methods := [.literal]
     conclusion := "省级在内。会同同级有关部门的要求同时约束制定与公布。"
     scopeNote := "只评价该机关两项履职，不从程序缺项推定名录无效。"
     externalFacts := ["是否属省级以上人民政府、是否为其政府采购监督管理部门、会同同级有关部门制定及公布。"] },
   fun level regulator draft publish =>
     if level = .established ∧ regulator = .established then (draft, publish)
     else (.undetermined, .undetermined)⟩

theorem procurement_list_authority (l r d p : FactStatus) :
    purchasingList.expected l r d p =
      (if l ≠ .established ∨ r ≠ .established then (.undetermined, .undetermined) else (d,p)) := by
  cases l <;> cases r <;> rfl

/-- 第56条核同一份政策大纲的发布主体与协作程序。 -/
@[legal_model] def outline :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 56 "1"
       "国务院管理节能工作的部门会同国务院科技主管部门发布节能技术政策大纲"
     methods := [.literal]
     conclusion := "节能主管部门发布大纲还须有指定科技主管部门共同参与。"
     scopeNote := "不以其他部门参与代替科技主管部门，不评价指导成效。"
     externalFacts := ["是否为国务院管理节能工作的部门、是否发布大纲、是否会同国务院科技主管部门办理该事项。"] },
   fun lead issued science =>
     if lead = .established then issued.and science else .undetermined⟩

theorem energy_outline_cooperation (l i s : FactStatus) :
    outline.expected l i s =
      (if l ≠ .established then .undetermined
       else if i = .negated ∨ s = .negated then .negated
       else if i = .established ∧ s = .established then .established else .undetermined) := by
  cases l <;> cases i <;> cases s <;> decide

/-- 应用研究支持对象按类别核实，不对单一申请人推导资助请求权。 -/
@[legal_model, legal_non_action] inductive Researcher where
  | researchUnit | enterprise
  deriving DecidableEq, Repr

@[legal_model] def recipients : LegalModel (List Researcher) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 57 "1"
       "支持科研单位和企业开展节能技术应用研究"
     methods := [.literal]
     conclusion := "两类对象并列，不能仅核其中一类。"
     scopeNote := "只列应用研究支持对象。" },
   [.researchUnit, .enterprise]⟩

@[legal_model] def researcherTerms : LegalModel.EnumerationMapping recipients :=
  { entries := [("科研单位", [.researchUnit]), ("企业", [.enterprise])] }

@[legal_model] def research :
    LegalModel (FactStatus → FactStatus → (Researcher → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 57 "1"
       "县级以上各级人民政府应当把节能技术研究开发作为政府科技投入的重点领域，支持科研单位和企业开展节能技术应用研究"
     methods := [.literal]
     conclusion := "确定重点领域与支持两类主体分别核验。"
     scopeNote := "县级在内，不设资助比例，不评价其他任务。"
     externalFacts := ["县级以上人民政府身份、节能技术研发是否列为政府科技投入重点、两类对象的应用研究支持情况。"] },
   fun gov priority support =>
     if gov = .established then (priority, FactStatus.all (recipients.expected.map support))
     else (.undetermined, .undetermined)⟩

theorem energy_research_support (g p : FactStatus) (f : Researcher → FactStatus) :
    research.expected g p f =
      (if g ≠ .established then (.undetermined, .undetermined)
       else (p, if f .researchUnit = .negated ∨ f .enterprise = .negated then .negated
                else if f .researchUnit = .established ∧ f .enterprise = .established
                then .established else .undetermined)) := by
  simp only [research, recipients, List.map]
  generalize f .researchUnit = a, f .enterprise = b
  cases g <;> cases a <;> cases b <;> rfl

/-- 第58条第1款的推广对象。 -/
@[legal_model, legal_non_action] inductive Target where
  | technology | product
  deriving DecidableEq, Repr

@[legal_model] def targets : LegalModel (List Target) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 58 "1"
       "节能技术、节能产品的推广目录"
     methods := [.literal]
     conclusion := "目录涉及技术与产品两类。"
     scopeNote := "不要求每个具体产品入选。" },
   [.technology, .product]⟩

@[legal_model] def targetTerms : LegalModel.EnumerationMapping targets :=
  { entries := [("节能技术", [.technology]), ("节能产品", [.product])] }

/-- 对每类对象分别记录会同制定和会同公布，允许同一目录覆盖两类。 -/
@[legal_model] def promotion :
    LegalModel (FactStatus → (Target → FactStatus) → (Target → FactStatus) →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 58 "1"
       "国务院管理节能工作的部门会同国务院有关部门制定并公布节能技术、节能产品的推广目录"
     methods := [.literal]
     conclusion := "分别检查制定和公布是否均会同国务院有关部门并覆盖两类对象。"
     scopeNote := "核整体工作，不限定目录份数，不将推广目录当作政府采购名录。"
     externalFacts := ["国务院管理节能工作的部门身份、按类别核实的会同制定及会同公布情况。"] },
   fun lead draft publish =>
     if lead = .established then
       (FactStatus.all (targets.expected.map draft), FactStatus.all (targets.expected.map publish))
     else (.undetermined, .undetermined)⟩

theorem energy_promotion_steps (l : FactStatus) (d p : Target → FactStatus) :
    promotion.expected l d p =
      (if l ≠ .established then (.undetermined, .undetermined)
       else ((d .technology).and (d .product), (p .technology).and (p .product))) := by
  cases l <;> simp [promotion, targets, FactStatus.all, FactStatus.and_established]

/-- 同一节能主管部门已会同发布大纲，仍可能只完成推广目录的制定。 -/
theorem outline_without_catalogue_publication (d p : Target → FactStatus)
    (hd : ∀ t, d t = .established) (hp : p .product = .negated) :
    outline.expected .established .established .established = .established ∧
    promotion.expected .established d p = (.established, .negated) := by
  rw [energy_promotion_steps, hd, hd, hp]
  cases p .technology <;> exact ⟨rfl, rfl⟩

/-- 第59条第1款的四项原则，是否符合由外部评价。 -/
@[legal_model, legal_non_action] inductive Principle where
  | localFit | complementary | integrated | benefit
  deriving DecidableEq, Repr

@[legal_model] def principles : LegalModel (List Principle) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 59 "1"
       "因地制宜、多能互补、综合利用、讲求效益"
     methods := [.literal]
     conclusion := "四项原则并列，分别取证。"
     scopeNote := "不设定量阈值。" },
   [.localFit, .complementary, .integrated, .benefit]⟩

@[legal_model] def principleTerms : LegalModel.EnumerationMapping principles :=
  { entries := [("因地制宜", [.localFit]), ("多能互补", [.complementary]),
                ("综合利用", [.integrated]), ("讲求效益", [.benefit])] }

@[legal_model] def rural :
    LegalModel (FactStatus → (Principle → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 59 "1"
       "县级以上各级人民政府应当按照因地制宜、多能互补、综合利用、讲求效益的原则，加强农业和农村节能工作，增加对农业和农村节能技术、节能产品推广应用的资金投入。"
     methods := [.literal]
     conclusion := "核整体履行时，原则、加强工作与增加推广应用资金均不可缺。"
     scopeNote := "县级在内。比较基期、统计范围和增资事实另核，不要求每个分项分别增长。"
     externalFacts := ["县级以上人民政府身份、各项原则落实、加强农业和农村节能工作、所列推广应用资金投入增加。"] },
   fun gov follows strengthen increase =>
     if gov = .established then
       FactStatus.all (strengthen :: increase :: principles.expected.map follows)
     else .undetermined⟩

theorem rural_energy_requirements (g s i : FactStatus) (f : Principle → FactStatus) :
    rural.expected g f s i = .established ↔ g = .established ∧ s = .established ∧
      i = .established ∧ f .localFit = .established ∧ f .complementary = .established ∧
      f .integrated = .established ∧ f .benefit = .established := by
  cases g <;> simp [rural, principles, FactStatus.all_eq_established_iff]

theorem rural_energy_shortfall (g s i : FactStatus) (f : Principle → FactStatus) :
    rural.expected g f s i = .negated ↔ g = .established ∧
      (s = .negated ∨ i = .negated ∨ f .localFit = .negated ∨ f .complementary = .negated ∨
       f .integrated = .negated ∨ f .benefit = .negated) := by
  have fails (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  cases g <;> simp [rural, principles, FactStatus.all, fails]

theorem rural_energy_funding (p : FactStatus) (support : Researcher → FactStatus) (i : FactStatus) :
    (research.expected .established p support).1 = p ∧
    rural.expected .established (fun _ => .established) .established i = i := by
  cases i <;> exact ⟨rfl, rfl⟩

/-- 推广目录的制定与公布已完成，不能据此补齐候选产品的采购列名证据。 -/
theorem promotion_not_procurement (d p : Target → FactStatus)
    (hd : ∀ t, d t = .established) (hp : ∀ t, p t = .established)
    (k : Item → FactStatus) (hk : k .product = .established) (o : FactStatus) :
    promotion.expected .established d p = (.established, .established) ∧
    procurement.expected .established k .undetermined o = (.undetermined, o) := by
  rw [energy_promotion_steps, public_energy_purchase_scope, hd, hd, hp, hp]
  simp [hk, FactStatus.established_and]

example :
    promotion.expected .established (fun _ => .established) (fun _ => .established) =
      (.established, .established) ∧
    purchasingList.expected .established .established .established .undetermined =
      (.established, .undetermined) ∧
    procurement.expected .established (fun _ => .established) .undetermined .established =
      (.undetermined, .established) := by decide

example :
    [efficiencyAudit.reading, items.reading, procurement.reading, purchasingList.reading,
     outline.reading, recipients.reading, research.reading, targets.reading, promotion.reading,
     principles.reading, rural.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
      [((50,"2"),[]), ((51,"1"),[]), ((51,"1"),[]), ((51,"2"),[]), ((56,"1"),[]),
       ((57,"1"),[]), ((57,"1"),[]), ((58,"1"),[]), ((58,"1"),[]), ((59,"1"),[]),
       ((59,"1"),[])] := rfl

end CnLaw.Semantics.PublicEnergy.TechnologyAndProcurement
