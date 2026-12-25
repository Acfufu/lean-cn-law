import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Economic.RuralRevitalization.GovernanceIntegration
import CnLaw.Semantics.Economic.RuralRevitalization.LandUse

/-!
# 耕地保护、村庄撤并与落户条件的否定证据

[《中华人民共和国乡村振兴促进法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=88908)（2021-06-01 起施行的版本）。
第50至52条的城乡布局、撤并与基础设施对照见文末。第14、38、51、55、61、67条分别检查土地转换、耕地保护目标、建房、村庄撤并、进城落户、投入比例和地块资格。撤并沿用现有模型的解释，首列按意愿或程序任一违反判断，次列用两项同时违反的假设作对照。
-/

namespace CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence
open CnLaw.Organization
open CnLaw.Semantics.RuralRevitalization.LandUse

/-- 原地类非农用地或去向非建设用地，即可排除该项转换。 -/
theorem construction_excluded_iff (a b : FactStatus) :
    construction.expected a b = .negated ↔ a = .negated ∨ b = .negated :=
  FactStatus.and_eq_negated_iff a b

/-- 来源确非耕地，或林地、园地与其余转入用途全被排除，才排除此项管制。 -/
theorem conversion_excluded_iff (c r : FactStatus) (f : FarmUse → FactStatus) :
    controls.expected c f r = .negated ↔ c = .negated ∨
      (f .forest = .negated ∧ f .garden = .negated ∧ r = .negated) := by
  simp [controls, farmUses, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 同口径面积减少或质量确认未提高，任一项即使另一项待核也足以否定双目标。 -/
theorem preservation_failed_iff (areas : Option (Nat × Nat)) (q : FactStatus) :
    preservation.expected areas q = .negated ↔
      (match areas with | some (a,b) => b < a | none => False) ∨ q = .negated := by
  rcases areas with _ | ⟨a,b⟩
  · cases q <;> decide
  · by_cases h : a ≤ b
    · simp [preservation, FactStatus.and_eq_negated_iff, h, Nat.not_lt.mpr h]
    · simp [preservation, FactStatus.and_eq_negated_iff, h, Nat.lt_of_not_ge h]

/-- 建房、占用耕地、违法性中任一确定为否，才排除该行为特征。 -/
theorem housing_excluded_iff (b c u : FactStatus) :
    housing.expected b c u = .negated ↔ b = .negated ∨ c = .negated ∨ u = .negated := by
  simp [housing, FactStatus.and_eq_negated_iff]

/-- 确认没有撤并，或意愿与程序两项违反都已排除，才否定行为层面的禁令条件。 -/
theorem merger_conduct_excluded_iff (m w p : FactStatus) :
    mergerConduct.expected m w p = .negated ↔
      m = .negated ∨ (w = .negated ∧ p = .negated) := by
  simp [mergerConduct, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 首列肯定要求主体、本地撤并成立，违背意愿与程序违法只需确证一项。 -/
theorem merger_triggered_iff (s m w p : FactStatus) :
    (merger.expected s m w p).1 = .established ↔
      s = .established ∧ m = .established ∧ (w = .established ∨ p = .established) := by
  cases s <;> cases m <;> simp [merger, FactStatus.and, merger_notice]

/-- 首列为否要求主体、本地撤并成立且两项违反均已排除。 -/
theorem merger_excluded_iff (s m w p : FactStatus) :
    (merger.expected s m w p).1 = .negated ↔
      s = .established ∧ m = .established ∧ w = .negated ∧ p = .negated := by
  cases s <;> cases m <;> simp [merger, FactStatus.and, merger_conduct_excluded_iff]

/-- 对照列只在主体、本地撤并与两项违反全部确证时肯定。 -/
theorem both_defects_iff (s m w p : FactStatus) :
    (merger.expected s m w p).2 = .established ↔
      s = .established ∧ m = .established ∧ w = .established ∧ p = .established := by
  cases s <;> cases m <;> simp [merger, FactStatus.and_eq_established_iff]

/-- 对照列只要在范围内排除一项违反就为否，即使另一项待查。 -/
theorem both_defects_excluded_iff (s m w p : FactStatus) :
    (merger.expected s m w p).2 = .negated ↔
      s = .established ∧ m = .established ∧ (w = .negated ∨ p = .negated) := by
  cases s <;> cases m <;> simp [merger, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 主体和落户场景已核，明列三权与其余权利都未被要求退出，才排除此项禁令。 -/
theorem settlement_excluded_iff (s m r : FactStatus) (d : Right → FactStatus) :
    settlement.expected s m d r = .negated ↔ s = .established ∧ m = .established ∧
      d .contract = .negated ∧ d .homestead = .negated ∧
      d .distribution = .negated ∧ r = .negated := by
  cases s <;> cases m <;> simp [settlement, rights, FactStatus.and, FactStatus.or_eq_negated_iff]

/-- 两期按同一正分母精确计量，比例有效且后期不高于前期才为否。 -/
theorem investment_not_increased_iff (a b d : Nat) :
    investment.expected (some (a,b,d)) = .negated ↔ 0 < d ∧ b ≤ a ∧ a ≤ d := by
  simp [investment]
  split <;> simp <;> omega

/-- 地类不符、三类经营用途全被排除、未依法登记，任一足以否定地块条件。 -/
theorem parcel_excluded_iff (c o r : FactStatus) (p : Use → FactStatus) :
    parcel.expected c p o r = .negated ↔ c = .negated ∨
      (p .industry = .negated ∧ p .commerce = .negated ∧ o = .negated) ∨ r = .negated := by
  simp [parcel, uses, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/- 《中华人民共和国乡村振兴促进法》第七章第50至52条各第1款。
2021年4月29日通过，依第74条自2021年6月1日起施行。
https://chinajob.mohrss.gov.cn/c/2021-05-26/305137.shtml
下列枚举索引履行证据或瑕疵事实。各款主体分别核实，不能用一项建设成果
替代另一项证据，也不据此推定撤并发生、适用的地方程序或具体责任。 -/
open CnLaw.Semantics.Economic.RuralRevitalization.GovernanceIntegration

/-- 第50条履行证据。两项战略、整体筹划、空间、布局、服务、县域融合和促进目标分别取证。 -/
@[legal_model, legal_non_action] inductive IntegrationFact where
  | rural | urban  -- 各级人民政府应当协同推进乡村振兴战略和新型城镇化战略的实施
  | planning  -- 整体筹划城镇和乡村发展
  | ecology | agriculture | urbanAndOther  -- 科学有序统筹安排生态、农业、城镇等功能空间
  | industry | infrastructure | facilitiesAndOther  -- 优化城乡产业发展、基础设施、公共服务设施等布局
  | universal | inclusive | integrated  -- 逐步健全全民覆盖、普惠共享、城乡一体的基本公共服务体系
  | county  -- 加快县域城乡融合发展
  | quality | livability | prosperity  -- 促进农业高质高效、乡村宜居宜业、农民富裕富足
  deriving DecidableEq

@[legal_model] def integrationFacts : LegalModel (List IntegrationFact) :=
  LegalModel.literal article50Paragraph1.reading.source
    "两项战略、整体筹划、空间、布局、服务、县域融合和促进目标分别取证。"
    "各级人民政府。城镇等功能空间及公共服务设施等布局各含其余适用对象，范围须另核。"
    [.rural, .urban, .planning, .ecology, .agriculture, .urbanAndOther, .industry, .infrastructure, .facilitiesAndOther, .universal, .inclusive, .integrated, .county, .quality, .livability, .prosperity]
    (externalFacts := article50Paragraph1.reading.externalFacts)

@[legal_model] def integrationMap : LegalModel.EnumerationMapping integrationFacts :=
  .ofEntries [
    ("各级人民政府应当协同推进乡村振兴战略和新型城镇化战略的实施", [.rural, .urban]),
    ("整体筹划城镇和乡村发展", [.planning]),
    ("科学有序统筹安排生态、农业、城镇等功能空间", [.ecology, .agriculture, .urbanAndOther]),
    ("优化城乡产业发展、基础设施、公共服务设施等布局", [.industry, .infrastructure, .facilitiesAndOther]),
    ("逐步健全全民覆盖、普惠共享、城乡一体的基本公共服务体系", [.universal, .inclusive, .integrated]),
    ("加快县域城乡融合发展", [.county]),
    ("促进农业高质高效、乡村宜居宜业、农民富裕富足", [.quality, .livability, .prosperity])]

@[norm_projection] def integrationProjection : LegalModel.EnumerationProjection integrationFacts :=
  integrationMap.statement .duty "各级人民政府"
    (decode := integrationMap.decodeSplit "，" "各级人民政府应当" "")
    (wrongActors := ["县级以上地方人民政府"])
    (wrongStatements := ["协同推进乡村振兴战略和新型城镇化战略的实施，整体筹划城镇和乡村发展，科学有序统筹安排生态、农业、城镇等功能空间，优化城乡产业发展、基础设施、公共服务设施等布局，逐步健全全民覆盖、普惠共享、城乡一体的基本公共服务体系，加快县域城乡融合发展"])

/-- 第50条按原文顺序汇总全部证据，与既有首列在任意三态输入下一致。
主体 s 参与合取。否定仅排除整组合取成立，不直接认定政府失职。 -/
theorem integration_evidence (s : FactStatus) (f : IntegrationFact → FactStatus) :
    FactStatus.all (s :: integrationFacts.expected.map f) =
      (article50Paragraph1.expected s
        (f .rural) (f .urban) (f .planning) (f .ecology)
        (f .agriculture) (f .urbanAndOther) (f .industry) (f .infrastructure)
        (f .facilitiesAndOther) (f .universal) (f .inclusive) (f .integrated)
        (f .county) (f .quality) (f .livability) (f .prosperity)).first := by
  have assoc (a b c : FactStatus) : (a.and b).and c = a.and (b.and c) := by
    cases a <;> cases b <;> cases c <;> rfl
  simp only [integrationFacts, LegalModel.literal, List.map_cons, List.map_nil, FactStatus.all,
    article50Paragraph1, FactStatus.and_established, assoc]

/-- 第51条履行证据。因地制宜安排村庄布局须兼顾三项原则。将原则分列，以便查明缺哪项证据。 -/
@[legal_model, legal_non_action] inductive LayoutFact where
  | optimization  -- 县级人民政府和乡镇人民政府应当优化本行政区域内乡村发展布局
  | respect | convenience | character  -- 按照尊重农民意愿、方便群众生产生活、保持乡村功能和特色的原则
  | localFit  -- 因地制宜安排村庄布局
  | lawfulPlan  -- 依法编制村庄规划
  | orderedBuilding  -- 分类有序推进村庄建设
  | mergerControl  -- 严格规范村庄撤并
  deriving DecidableEq

@[legal_model] def layoutFacts : LegalModel (List LayoutFact) :=
  LegalModel.literal ⟨⟨.registered "cn_05_060", "2021-04-29", 51, "1"⟩,
      "县级人民政府和乡镇人民政府应当优化本行政区域内乡村发展布局，按照尊重农民意愿、方便群众生产生活、保持乡村功能和特色的原则，因地制宜安排村庄布局，依法编制村庄规划，分类有序推进村庄建设，严格规范村庄撤并"⟩
    "因地制宜安排村庄布局须兼顾三项原则。将原则分列，以便查明缺哪项证据。"
    "只在县级或乡镇政府及其本行政区域已核实后汇总职责履行。无须先有撤并。"
    [.optimization, .respect, .convenience, .character, .localFit, .lawfulPlan, .orderedBuilding, .mergerControl]
    (externalFacts := ["主体层级、行政区域、各项履行情况及安排村庄布局时各原则的落实情况。"])

@[legal_model] def layoutMap : LegalModel.EnumerationMapping layoutFacts :=
  .ofEntries [
    ("县级人民政府和乡镇人民政府应当优化本行政区域内乡村发展布局", [.optimization]),
    ("按照尊重农民意愿、方便群众生产生活、保持乡村功能和特色的原则", [.respect, .convenience, .character]),
    ("因地制宜安排村庄布局", [.localFit]),
    ("依法编制村庄规划", [.lawfulPlan]),
    ("分类有序推进村庄建设", [.orderedBuilding]),
    ("严格规范村庄撤并", [.mergerControl])]

@[norm_projection] def layoutProjection : LegalModel.EnumerationProjection layoutFacts :=
  layoutMap.statement .duty "县级人民政府和乡镇人民政府"
    (decode := layoutMap.decodeSplit "，" "县级人民政府和乡镇人民政府应当" "")
    (wrongActors := ["各级人民政府"])
    (wrongStatements := ["优化本行政区域内乡村发展布局，按照尊重农民意愿、方便群众生产生活、保持乡村功能和特色的原则，因地制宜安排村庄布局，依法编制村庄规划，分类有序推进村庄建设"])

/-- 第51条前段仅在已确认的适用范围内检查。否定与缺证分别保留。 -/
theorem layout_evidence (f : LayoutFact → FactStatus) :
    (FactStatus.all (layoutFacts.expected.map f) = .established ↔ ∀ k, f k = .established) ∧
    (FactStatus.all (layoutFacts.expected.map f) = .negated ↔ ∃ k, f k = .negated) ∧
    (FactStatus.all (layoutFacts.expected.map f) = .undetermined ↔
      (∀ k, f k ≠ .negated) ∧ ∃ k, f k = .undetermined) := by
  have mem (k : LayoutFact) : k ∈ layoutFacts.expected := by cases k <;> decide
  simp [FactStatus.all_eq_established_iff, FactStatus.all_eq_negated_iff,
    FactStatus.all_eq_undetermined_iff, List.mem_map, mem]

/-- 第52条履行证据。规划、建设、管护共用完整设施范围。互联互通、能源、饮水和生产生活需要分别核对。 -/
@[legal_model, legal_non_action] inductive InfrastructureFact where
  | planning | construction | maintenance  -- 县级以上地方人民政府应当统筹规划、建设、管护城乡道路以及垃圾污水处理、供水供电供气、物流、客运、信息通信、广播电视、消防、防灾减灾等公共基础设施和新型基础设施
  | connection  -- 推动城乡基础设施互联互通
  | energy  -- 保障乡村发展能源需求
  | water  -- 保障农村饮用水安全
  | needs  -- 满足农民生产生活需要
  deriving DecidableEq

@[legal_model] def networkFacts : LegalModel (List InfrastructureFact) :=
  LegalModel.literal article52Paragraph1.reading.source
    "规划、建设、管护共用完整设施范围。互联互通、能源、饮水和生产生活需要分别核对。"
    "县级以上地方人民政府。各环节均包括列举及其余适用公共基础设施和新型基础设施。"
    [.planning, .construction, .maintenance, .connection, .energy, .water, .needs]
    (externalFacts := article52Paragraph1.reading.externalFacts)

@[legal_model] def networkMap : LegalModel.EnumerationMapping networkFacts :=
  .ofEntries [
    ("县级以上地方人民政府应当统筹规划、建设、管护城乡道路以及垃圾污水处理、供水供电供气、物流、客运、信息通信、广播电视、消防、防灾减灾等公共基础设施和新型基础设施", [.planning, .construction, .maintenance]),
    ("推动城乡基础设施互联互通", [.connection]),
    ("保障乡村发展能源需求", [.energy]),
    ("保障农村饮用水安全", [.water]),
    ("满足农民生产生活需要", [.needs])]

@[norm_projection] def networkProjection : LegalModel.EnumerationProjection networkFacts :=
  networkMap.statement .duty "县级以上地方人民政府"
    (decode := networkMap.decodeSplit "，" "县级以上地方人民政府应当" "")
    (wrongActors := ["各级人民政府"])
    (wrongStatements := ["统筹规划、建设、管护城乡道路以及垃圾污水处理、供水供电供气、物流、客运、信息通信、广播电视、消防、防灾减灾等公共基础设施和新型基础设施，推动城乡基础设施互联互通，保障乡村发展能源需求，保障农村饮用水安全"])

/-- 第52条按原文顺序汇总全部证据，与既有首列在任意三态输入下一致。
主体 s 参与合取。否定仅排除整组合取成立，不直接认定政府失职。 -/
theorem network_evidence (s : FactStatus) (f : InfrastructureFact → FactStatus) :
    FactStatus.all (s :: networkFacts.expected.map f) =
      (article52Paragraph1.expected s
        (f .planning) (f .construction) (f .maintenance) (f .connection)
        (f .energy) (f .water) (f .needs)).first := by
  have assoc (a b c : FactStatus) : (a.and b).and c = a.and (b.and c) := by
    cases a <;> cases b <;> cases c <;> rfl
  simp only [networkFacts, LegalModel.literal, List.map_cons, List.map_nil, FactStatus.all,
    article52Paragraph1, FactStatus.and_established, assoc]

/-- 第51条末段，两项均限定同一次村庄撤并。 -/
@[legal_model, legal_non_action] inductive MergerDefect where
  | will       -- 违背农民意愿
  | procedure  -- 违反法定程序
  deriving DecidableEq

@[legal_model] def defects : LegalModel (List MergerDefect) :=
  ⟨mergerConduct.reading, [.will, .procedure]⟩

@[legal_model] def defectMap : LegalModel.EnumerationMapping defects :=
  .ofAtoms [("严禁违背农民意愿", .will), ("违反法定程序撤并村庄", .procedure)]

/-- “任何组织和个人”仅匹配抽取字段，末段没有明写这几个字，不据此认定主体。 -/
@[norm_projection] def defectProjection : LegalModel.EnumerationProjection defects :=
  defectMap.statement .prohibition "任何组织和个人"
    (decode := defectMap.decodeWrappedParts "、" [("严禁", ""), ("", "")])
    (variants := [(fun _ => "违背农民意愿撤并村庄", none),
      (fun _ => "违反法定程序撤并村庄", none), (fun _ => "违背农民意愿、违反法定程序", none)])
    (wrongActors := ["各级人民政府"])

/-- 逐词核对取证次序，再检验同一撤并 m 上的行为判断。交换两个标签虽不改变
析取，却会改变单查一项时所用的证据。 -/
theorem decoded_merger (m : FactStatus) (f : MergerDefect → FactStatus) :
    (defectMap.decode "严禁违背农民意愿").map (List.map f) = some [f .will] ∧
    (defectMap.decode "违反法定程序撤并村庄").map (List.map f) = some [f .procedure] ∧
    m.and (FactStatus.any (defects.expected.map f)) =
      mergerConduct.expected m (f .will) (f .procedure) := by
  refine ⟨rfl, rfl, ?_⟩
  change m.and ((f .will).or ((f .procedure).or .negated)) = m.and ((f .will).or (f .procedure))
  rw [FactStatus.or_negated]

/-- 仅作删项对照。撤并已证，被删的违反已证，保留项为否或待查时，
完整行为判断的肯定会丢失。两方向分别刻画，均不推定政府责任。 -/
theorem omission_loss (m : FactStatus) (f : MergerDefect → FactStatus) :
    ((mergerConduct.expected m (f .will) (f .procedure) = .established ∧
      m.and (f .will) ≠ .established) ↔
      m = .established ∧ f .will ≠ .established ∧ f .procedure = .established) ∧
    ((mergerConduct.expected m (f .will) (f .procedure) = .established ∧
      m.and (f .procedure) ≠ .established) ↔
      m = .established ∧ f .procedure ≠ .established ∧ f .will = .established) := by
  cases m <;> cases f .will <;> cases f .procedure <;> decide

end CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence
