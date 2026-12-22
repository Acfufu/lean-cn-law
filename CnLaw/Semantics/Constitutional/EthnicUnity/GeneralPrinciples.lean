import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitutional.EthnicUnity.Editions

/-!
# 《中华人民共和国民族团结进步促进法》第一章 总则（第1—10条）

本模块依据《中华人民共和国民族团结进步促进法》（2026年3月12日第十四届全国人民代表大会第四次会议通过，
自2026年7月1日起施行；全国目录编号 `cn_02_055`），完整建模第一章总则（第1—10条）：
- 第1条：立法目的四项目标与宪法依据；
- 第2条：中国共产党的全面领导、指导思想体系、共同思想政治基础与中国特色解决民族问题的正确道路；
- 第3条：铸牢中华民族共同体意识的“四个与共”共同体理念及增强中华民族凝聚力；
- 第4条：推进中华民族共同体建设的“五位一体”统筹格局与五项建设目标；
- 第5条：公民在法律面前一律平等（第1款）与各民族一律平等、禁止对任何民族的歧视和压迫（第2款）的双轨边界；
- 第6条：增进共同性与尊重包容差异性的双向平衡义务，以及禁止破坏民族团结与制造民族分裂的行为；
- 第7条：共同团结奋斗、共同繁荣发展与五大文明协调发展；
- 第8条：坚持和完善民族区域自治制度、维护国家统一和民族团结；
- 第9条：依法治理民族事务、保障合法权益、宪法法律宣传教育、“三个意识”与社会主义法治统一尊严权威；
- 第10条：公民维护国家统一、各民族团结与国家主权、安全、发展利益的义务（第1款），以及反外部势力干涉与反借口实施污蔑抹黑、遏制打压、渗透破坏等行为（第2款）。

## 建模口径与边界
- 所有条文引文均与 `lexifina/china-law@8cfb75cfc5`（`法律/民族团结进步促进法`）逐字一致，版别锚定 `Editions.ethnicUnityFamily` 的 `.enacted2026`（2026-03-12）。
- 全部事实前提统一采用 `FactStatus` 三值逻辑（`.established` / `.negated` / `.undetermined`），未查明事实绝不静默折叠为否定。
- 第5条与第10条显式区分“中华人民共和国公民”限定义务与不以公民身份为前提的普遍禁止/反干涉规范；具体法律责任另见第六章（`LiabilityAndRemedies`）。
-/

namespace CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples

open CnLaw
open CnLaw.Organization
open CnLaw.Semantics.Constitutional.EthnicUnity.Editions (ethnicUnityFamily)

/-- 强 Kleene 析取折叠：存在任一 `.established` 则为 `.established`，全部 `.negated` 则为 `.negated`，其余保留 `.undetermined`。 -/
@[legal_auxiliary "三值逻辑列表析取折叠，用于多类禁止行为或事由的逐项合取/析取判断"]
def factAny : List FactStatus → FactStatus
  | [] => .negated
  | x :: xs => x.or (factAny xs)

@[legal_auxiliary "factAny 成立当且仅当列表中至少有一项已查明成立"]
theorem factAny_eq_established_iff : ∀ (xs : List FactStatus),
    factAny xs = .established ↔ ∃ x ∈ xs, x = .established
  | [] => by simp [factAny]
  | x :: xs => by
    have hor : ∀ a b : FactStatus, a.or b = .established ↔ a = .established ∨ b = .established := by
      intro a b; cases a <;> cases b <;> decide
    simp only [factAny, hor, factAny_eq_established_iff xs, List.mem_cons, exists_eq_or_imp]

@[legal_auxiliary "factAny 否定当且仅当列表中全部项均已查明否定"]
theorem factAny_eq_negated_iff : ∀ (xs : List FactStatus),
    factAny xs = .negated ↔ ∀ x ∈ xs, x = .negated
  | [] => by simp [factAny]
  | x :: xs => by
    simp only [factAny, FactStatus.or_eq_negated_iff, factAny_eq_negated_iff xs,
      List.mem_cons, forall_eq_or_imp]

@[legal_auxiliary "强 Kleene 合取为否定当且仅当至少一项为否定"]
theorem factAnd_eq_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强 Kleene 析取为成立当且仅当至少一项为成立"]
theorem factOr_eq_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强 Kleene 列表全合取为否定当且仅当列表中至少有一项为否定"]
theorem factAll_eq_negated_iff : ∀ (xs : List FactStatus),
    FactStatus.all xs = .negated ↔ ∃ x ∈ xs, x = .negated
  | [] => by simp [FactStatus.all]
  | x :: xs => by
    simp only [FactStatus.all, factAnd_eq_negated_iff, factAll_eq_negated_iff xs,
      List.mem_cons, exists_eq_or_imp]

/-! ## 第1条：立法目的与宪法依据 -/

/-- 第1条明列的四项立法目的。 -/
@[legal_model, legal_non_action] inductive Art1Objective where
  | promoteEthnicUnity
  | forgeCommunityConsciousness
  | advanceCommunityBuilding
  | achieveNationalRejuvenation
  deriving DecidableEq, Repr

@[legal_model] def art1Objectives : LegalModel (List Art1Objective) :=
  ethnicUnityFamily.literalModel .enacted2026 1 "1"
    "为了促进民族团结进步，铸牢中华民族共同体意识，推进中华民族共同体建设，推动实现中华民族伟大复兴，根据宪法，制定本法。"
    "第1条明列促进民族团结进步、铸牢中华民族共同体意识、推进中华民族共同体建设、推动实现中华民族伟大复兴四项立法目的，并以宪法为制定依据。"
    "仅刻画第1条立法目的与宪法依据的结构对齐，不替代合宪性审查机关对具体条款的合宪性判定。"
    [.promoteEthnicUnity, .forgeCommunityConsciousness, .advanceCommunityBuilding,
      .achieveNationalRejuvenation]
    (externalFacts := ["相关规范或举措是否符合宪法依据及四项目标导向。"])

@[legal_model] def art1ObjectivesMapping : LegalModel.EnumerationMapping art1Objectives :=
  art1Objectives.mapAtoms
    [("促进民族团结进步", .promoteEthnicUnity),
     ("铸牢中华民族共同体意识", .forgeCommunityConsciousness),
     ("推进中华民族共同体建设", .advanceCommunityBuilding),
     ("推动实现中华民族伟大复兴", .achieveNationalRejuvenation)]

/-- 第1条目的与合宪依据对齐评估输入。 -/
@[legal_model] structure Art1Facts where
  groundedInConstitution : FactStatus
  servesObjective : Art1Objective → FactStatus

/-- 判定规范或实施安排是否同时具备宪法依据并全面契合第1条四项立法目的。 -/
@[legal_model] def evalArt1Alignment (f : Art1Facts) : FactStatus :=
  f.groundedInConstitution.and (FactStatus.all (art1Objectives.expected.map f.servesObjective))

@[legal_model] def art1AlignmentModel : LegalModel (Art1Facts → FactStatus) :=
  art1Objectives.withExpected evalArt1Alignment
    (conclusion := "符合第1条立法目的与依据要求，须同时具备宪法依据且契合全部四项立法目标。")

/-- 全称性质：第1条立法目的对齐三值完整刻画（成立与否定充要条件，由三值排中锁住 `.undetermined` 保持）。 -/
theorem art1_alignment_iff (f : Art1Facts) :
    (art1AlignmentModel.expected f = .established ↔
      f.groundedInConstitution = .established ∧
      (∀ obj : Art1Objective, f.servesObjective obj = .established)) ∧
    (art1AlignmentModel.expected f = .negated ↔
      f.groundedInConstitution = .negated ∨
      (∃ obj : Art1Objective, f.servesObjective obj = .negated)) := by
  constructor
  · change evalArt1Alignment f = .established ↔ _
    simp only [evalArt1Alignment, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art1Objectives, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hc, hall⟩
      refine ⟨hc, fun obj => hall (f.servesObjective obj) (List.mem_map.mpr ⟨obj, ?_, rfl⟩)⟩
      cases obj <;> decide
    · rintro ⟨hc, hall⟩
      refine ⟨hc, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨obj, _, rfl⟩
      exact hall obj
  · change evalArt1Alignment f = .negated ↔ _
    simp only [evalArt1Alignment, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art1Objectives, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (hc | ⟨x, hx, hxn⟩)
      · exact Or.inl hc
      · rcases List.mem_map.mp hx with ⟨obj, _, rfl⟩
        exact Or.inr ⟨obj, hxn⟩
    · rintro (hc | ⟨obj, ho⟩)
      · exact Or.inl hc
      · refine Or.inr ⟨f.servesObjective obj, List.mem_map.mpr ⟨obj, ?_, rfl⟩, ho⟩
        cases obj <;> decide

/-! ## 第2条：党的全面领导与指导思想 -/

/-- 第2条明列的四项核心政治与道路要素。 -/
@[legal_model, legal_non_action] inductive Art2Pillar where
  | comprehensivePartyLeadership
  | guidingIdeologySystem
  | commonPoliticalFoundation
  | chinesePathOnEthnicAffairs
  deriving DecidableEq, Repr

@[legal_model] def art2Pillars : LegalModel (List Art2Pillar) :=
  ethnicUnityFamily.literalModel .enacted2026 2 "1"
    "民族团结进步事业坚持中国共产党的全面领导，高举中国特色社会主义伟大旗帜，坚持马克思列宁主义、毛泽东思想、邓小平理论、“三个代表”重要思想、科学发展观，全面贯彻习近平新时代中国特色社会主义思想，巩固各民族团结奋斗的共同思想政治基础，坚定不移走中国特色解决民族问题的正确道路，为强国建设、民族复兴凝聚力量。"
    "民族团结进步事业须累计满足坚持中国共产党的全面领导、坚持指导思想体系、巩固共同思想政治基础、走中国特色解决民族问题的正确道路四项核心要求。"
    "仅刻画第2条所列政治方向与指导思想的累计构成要件，不替代具体工作成效评估。"
    [.comprehensivePartyLeadership, .guidingIdeologySystem, .commonPoliticalFoundation,
      .chinesePathOnEthnicAffairs]
    (externalFacts := ["各项工作安排是否落实党的全面领导、指导思想、思想政治基础与道路要求。"])

@[legal_model] def art2PillarsMapping : LegalModel.EnumerationMapping art2Pillars :=
  art2Pillars.mapAtoms
    [("中国共产党的全面领导", .comprehensivePartyLeadership),
     ("全面贯彻习近平新时代中国特色社会主义思想", .guidingIdeologySystem),
     ("各民族团结奋斗的共同思想政治基础", .commonPoliticalFoundation),
     ("中国特色解决民族问题的正确道路", .chinesePathOnEthnicAffairs)]

/-- 第2条核验输入。 -/
@[legal_model] structure Art2Facts where
  pillarFulfilled : Art2Pillar → FactStatus
  gathersStrengthForRejuvenation : FactStatus

/-- 判定民族团结进步事业部署是否全面符合第2条要求。 -/
@[legal_model] def evalArt2 (f : Art2Facts) : FactStatus :=
  (FactStatus.all (art2Pillars.expected.map f.pillarFulfilled)).and f.gathersStrengthForRejuvenation

@[legal_model] def art2Model : LegalModel (Art2Facts → FactStatus) :=
  art2Pillars.withExpected evalArt2
    (conclusion := "四项政治与道路要素及为强国建设、民族复兴凝聚力量导向均须满足，任一否定即不合第2条要求。")

/-- 全称性质：第2条方向遵循三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art2_compliance_iff (f : Art2Facts) :
    (art2Model.expected f = .established ↔
      (∀ p : Art2Pillar, f.pillarFulfilled p = .established) ∧
      f.gathersStrengthForRejuvenation = .established) ∧
    (art2Model.expected f = .negated ↔
      (∃ p : Art2Pillar, f.pillarFulfilled p = .negated) ∨
      f.gathersStrengthForRejuvenation = .negated) := by
  constructor
  · change evalArt2 f = .established ↔ _
    simp only [evalArt2, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art2Pillars, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hall, hg⟩
      refine ⟨fun p => hall (f.pillarFulfilled p) (List.mem_map.mpr ⟨p, ?_, rfl⟩), hg⟩
      cases p <;> decide
    · rintro ⟨hall, hg⟩
      refine ⟨fun x hx => ?_, hg⟩
      rcases List.mem_map.mp hx with ⟨p, _, rfl⟩
      exact hall p
  · change evalArt2 f = .negated ↔ _
    simp only [evalArt2, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art2Pillars, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | hg)
      · rcases List.mem_map.mp hx with ⟨p, _, rfl⟩
        exact Or.inl ⟨p, hxn⟩
      · exact Or.inr hg
    · rintro (⟨p, hp⟩ | hg)
      · refine Or.inl ⟨f.pillarFulfilled p, List.mem_map.mpr ⟨p, ?_, rfl⟩, hp⟩
        cases p <;> decide
      · exact Or.inr hg

/-! ## 第3条：“四个与共”共同体理念 -/

/-- 第3条明列的“四个与共”共同体理念。 -/
@[legal_model, legal_non_action] inductive CommunityConcept where
  | sharedWealAndWoe
  | sharedHonorAndDisgrace
  | sharedLifeAndDeath
  | sharedDestiny
  deriving DecidableEq, Repr

@[legal_model] def art3Concepts : LegalModel (List CommunityConcept) :=
  ethnicUnityFamily.literalModel .enacted2026 3 "1"
    "铸牢中华民族共同体意识，应当引导各族人民牢固树立休戚与共、荣辱与共、生死与共、命运与共的共同体理念，增强中华民族凝聚力。"
    "铸牢中华民族共同体意识须引导各族人民牢固树立休戚与共、荣辱与共、生死与共、命运与共全部四项理念并增强中华民族凝聚力。"
    "仅核验第3条“四个与共”引导要求与凝聚力导向是否齐备，不量化心理认同程度。"
    [.sharedWealAndWoe, .sharedHonorAndDisgrace, .sharedLifeAndDeath, .sharedDestiny]
    (externalFacts := ["引导措施是否覆盖“四个与共”全部四项理念及是否以增强中华民族凝聚力为导向。"])

@[legal_model] def art3ConceptsMapping : LegalModel.EnumerationMapping art3Concepts :=
  art3Concepts.mapAtoms
    [("休戚与共", .sharedWealAndWoe),
     ("荣辱与共", .sharedHonorAndDisgrace),
     ("生死与共", .sharedLifeAndDeath),
     ("命运与共", .sharedDestiny)]

/-- 第3条履行评估输入。 -/
@[legal_model] structure Art3Facts where
  guidedConcept : CommunityConcept → FactStatus
  enhancesCohesion : FactStatus

/-- 判定引导工作是否完整满足第3条要求。 -/
@[legal_model] def evalArt3 (f : Art3Facts) : FactStatus :=
  (FactStatus.all (art3Concepts.expected.map f.guidedConcept)).and f.enhancesCohesion

@[legal_model] def art3Model : LegalModel (Art3Facts → FactStatus) :=
  art3Concepts.withExpected evalArt3
    (conclusion := "四项共同体理念须全部纳入引导且指向增强中华民族凝聚力，缺项或任一项未查明均不能判定完全履行。")

/-- 全称性质：第3条共同体理念引导三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art3_concepts_iff (f : Art3Facts) :
    (art3Model.expected f = .established ↔
      (∀ c : CommunityConcept, f.guidedConcept c = .established) ∧
      f.enhancesCohesion = .established) ∧
    (art3Model.expected f = .negated ↔
      (∃ c : CommunityConcept, f.guidedConcept c = .negated) ∨
      f.enhancesCohesion = .negated) := by
  constructor
  · change evalArt3 f = .established ↔ _
    simp only [evalArt3, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art3Concepts, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hall, he⟩
      refine ⟨fun c => hall (f.guidedConcept c) (List.mem_map.mpr ⟨c, ?_, rfl⟩), he⟩
      cases c <;> decide
    · rintro ⟨hall, he⟩
      refine ⟨fun x hx => ?_, he⟩
      rcases List.mem_map.mp hx with ⟨c, _, rfl⟩
      exact hall c
  · change evalArt3 f = .negated ↔ _
    simp only [evalArt3, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art3Concepts, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | he)
      · rcases List.mem_map.mp hx with ⟨c, _, rfl⟩
        exact Or.inl ⟨c, hxn⟩
      · exact Or.inr he
    · rintro (⟨c, hc⟩ | he)
      · refine Or.inl ⟨f.guidedConcept c, List.mem_map.mpr ⟨c, ?_, rfl⟩, hc⟩
        cases c <;> decide
      · exact Or.inr he

/-- 边界定理：仅遗漏“命运与共”一项即导致第3条履行否定，保留三值语义而不混淆未决与否定。 -/
theorem art3_omitting_one_concept_negates (e : FactStatus) :
    art3Model.expected ⟨fun | .sharedDestiny => .negated | _ => .established, e⟩ = .negated := by
  cases e <;> decide

/-! ## 第4条：统筹“五位一体”推进中华民族共同体建设 -/

/-- 第4条明列的统筹建设五大领域。 -/
@[legal_model, legal_non_action] inductive FiveSphereField where
  | economic
  | political
  | cultural
  | social
  | ecologicalCivilization
  deriving DecidableEq, Repr

/-- 第4条明列的推进中华民族共同体建设五项具体目标。 -/
@[legal_model, legal_non_action] inductive Art4Goal where
  | commonProsperity
  | peopleAsMasters
  | sharedSpiritualHome
  | comprehensiveIntegration
  | harmoniousEcologicalHome
  deriving DecidableEq, Repr

@[legal_model] def art4Fields : LegalModel (List FiveSphereField) :=
  ethnicUnityFamily.literalModel .enacted2026 4 "1"
    "推进中华民族共同体建设，应当统筹经济、政治、文化、社会和生态文明建设，全面实现各民族共同繁荣发展，确保各族人民共同当家做主人，构筑中华民族共有精神家园，促进各民族全方位互嵌和广泛交往交流交融，共同守护人与自然和谐共生的生态家园，推动中华民族成为认同度更高、凝聚力更强的命运共同体。"
    "推进中华民族共同体建设须统筹经济、政治、文化、社会和生态文明五大领域建设。"
    "仅刻画第4条五大统筹领域，各项建设目标另见 art4Goals。"
    [.economic, .political, .cultural, .social, .ecologicalCivilization]
    (externalFacts := ["推进部署是否统筹兼顾五大领域。"])

@[legal_model] def art4FieldsMapping : LegalModel.EnumerationMapping art4Fields :=
  art4Fields.mapAtoms
    [("经济", .economic),
     ("政治", .political),
     ("文化", .cultural),
     ("社会", .social),
     ("生态文明建设", .ecologicalCivilization)]

@[legal_model] def art4Goals : LegalModel (List Art4Goal) :=
  art4Fields.withExpected
    [.commonProsperity, .peopleAsMasters, .sharedSpiritualHome,
      .comprehensiveIntegration, .harmoniousEcologicalHome]
    (conclusion := "第4条同时明列共同繁荣发展、共同当家做主人、共有精神家园、全方位互嵌与交往交流交融、人与自然和谐共生生态家园五项建设目标。")
    (scopeNote := "仅枚举第4条明列的五项建设目标，不以抽象目标替代后续各章具体法定职责。")

@[legal_model] def art4GoalsMapping : LegalModel.EnumerationMapping art4Goals :=
  art4Goals.mapAtoms
    [("全面实现各民族共同繁荣发展", .commonProsperity),
     ("确保各族人民共同当家做主人", .peopleAsMasters),
     ("构筑中华民族共有精神家园", .sharedSpiritualHome),
     ("促进各民族全方位互嵌和广泛交往交流交融", .comprehensiveIntegration),
     ("共同守护人与自然和谐共生的生态家园", .harmoniousEcologicalHome)]

/-- 第4条综合推进评估输入。 -/
@[legal_model] structure Art4Facts where
  sphereCoordinated : FiveSphereField → FactStatus
  goalPursued : Art4Goal → FactStatus

/-- 判定中华民族共同体建设推进安排是否兼顾全部五大领域与五项建设目标。 -/
@[legal_model] def evalArt4 (f : Art4Facts) : FactStatus :=
  (FactStatus.all (art4Fields.expected.map f.sphereCoordinated)).and
    (FactStatus.all (art4Goals.expected.map f.goalPursued))

@[legal_model] def art4Model : LegalModel (Art4Facts → FactStatus) :=
  art4Fields.withExpected evalArt4
    (conclusion := "推进中华民族共同体建设须同时统筹五大领域并推进五项建设目标。")

/-- 全称性质：第4条综合推进三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art4_building_iff (f : Art4Facts) :
    (art4Model.expected f = .established ↔
      (∀ s : FiveSphereField, f.sphereCoordinated s = .established) ∧
      (∀ g : Art4Goal, f.goalPursued g = .established)) ∧
    (art4Model.expected f = .negated ↔
      (∃ s : FiveSphereField, f.sphereCoordinated s = .negated) ∨
      (∃ g : Art4Goal, f.goalPursued g = .negated)) := by
  constructor
  · change evalArt4 f = .established ↔ _
    simp only [evalArt4, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art4Fields, art4Goals, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hs, hg⟩
      refine ⟨fun s => hs (f.sphereCoordinated s) (List.mem_map.mpr ⟨s, ?_, rfl⟩),
              fun g => hg (f.goalPursued g) (List.mem_map.mpr ⟨g, ?_, rfl⟩)⟩
      · cases s <;> decide
      · cases g <;> decide
    · rintro ⟨hs, hg⟩
      refine ⟨fun x hx => ?_, fun y hy => ?_⟩
      · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact hs s
      · rcases List.mem_map.mp hy with ⟨g, _, rfl⟩; exact hg g
  · change evalArt4 f = .negated ↔ _
    simp only [evalArt4, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art4Fields, art4Goals, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | ⟨y, hy, hyn⟩)
      · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact Or.inl ⟨s, hxn⟩
      · rcases List.mem_map.mp hy with ⟨g, _, rfl⟩; exact Or.inr ⟨g, hyn⟩
    · rintro (⟨s, hs⟩ | ⟨g, hg⟩)
      · refine Or.inl ⟨f.sphereCoordinated s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
        cases s <;> decide
      · refine Or.inr ⟨f.goalPursued g, List.mem_map.mpr ⟨g, ?_, rfl⟩, hg⟩
        cases g <;> decide

/-! ## 第5条：公民一律平等与各民族一律平等、禁止歧视压迫 -/

/-- 第5条第2款明列禁止的两类侵害民族平等行为。 -/
@[legal_model, legal_non_action] inductive Art5ProhibitedAct where
  | discrimination
  | oppression
  deriving DecidableEq, Repr

@[legal_model] def art5p1Ref : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ethnicUnityFamily.literalModel .enacted2026 5 "1"
    "中华人民共和国公民在法律面前一律平等。"
    "第5条第1款确认中华人民共和国公民在法律面前一律平等；非公民情形下不适用本款公民平等条款，但不影响第2款反民族歧视与压迫禁令。"
    "仅刻画第5条第1款主体边界（中华人民共和国公民）与平等适用状态，不否定外国人在其他法律下享有的平等保护。"
    (fun isCitizen equalBeforeLaw =>
      match isCitizen with
      | .established => equalBeforeLaw
      | .negated | .undetermined => .undetermined)
    (externalFacts := ["当事人是否具有中华人民共和国国籍、法律适用是否平等。"])

@[legal_model] def art5ProhibitedList : LegalModel (List Art5ProhibitedAct) :=
  ethnicUnityFamily.literalModel .enacted2026 5 "2"
    "中华人民共和国各民族一律平等。禁止对任何民族的歧视和压迫。"
    "第5条第2款确立各民族一律平等，并绝对禁止对任何民族的歧视和压迫。"
    "仅界定第5条第2款两类绝对禁止行为；具体行政与法律责任衔接第58、59条。"
    [.discrimination, .oppression]
    (externalFacts := ["涉案行为是否构成对某一民族的歧视或压迫。"])

@[legal_model] def art5ProhibitedMapping : LegalModel.EnumerationMapping art5ProhibitedList :=
  art5ProhibitedList.mapAtoms
    [("歧视", .discrimination),
     ("压迫", .oppression)]

/-- 第5条第2款前句民族平等原则条款标识。 -/
@[legal_model, legal_non_action] inductive Art5EqualityPrinciple where
  | allEthnicGroupsEqual
  deriving DecidableEq, Repr

@[legal_model] def art5EqualityClause : LegalModel (List Art5EqualityPrinciple) :=
  art5ProhibitedList.withExpected [.allEthnicGroupsEqual]
    (conclusion := "第5条第2款前句确立中华人民共和国各民族一律平等的基本宪法原则。")

@[legal_model] def art5EqualityMapping : LegalModel.EnumerationMapping art5EqualityClause :=
  art5EqualityClause.mapSingle "中华人民共和国各民族一律平等"

/-- 第5条双款评估输入。 -/
@[legal_model] structure Art5Facts where
  isPrcCitizen : FactStatus
  treatedEquallyBeforeLaw : FactStatus
  ethnicGroupEqualityRespected : FactStatus
  prohibitedActOccurred : Art5ProhibitedAct → FactStatus

/-- 第5条双款评估结果：分别输出公民法律平等状态、各民族平等合规状态及禁止条款违反状态。 -/
@[legal_model] structure Art5Outcome where
  citizenEqualityStatus : FactStatus
  ethnicEqualityCompliant : FactStatus
  prohibitionViolated : FactStatus
  deriving DecidableEq, Repr

/-- 判定第5条两款状态：歧视或压迫任一成立即触发第2款禁止条款违反且否定各民族平等合规，不以受害人公民身份为前提。 -/
@[legal_model] def evalArt5 (f : Art5Facts) : Art5Outcome :=
  let violated := factAny (art5ProhibitedList.expected.map f.prohibitedActOccurred)
  { citizenEqualityStatus := art5p1Ref.expected f.isPrcCitizen f.treatedEquallyBeforeLaw
    ethnicEqualityCompliant := f.ethnicGroupEqualityRespected.and violated.not
    prohibitionViolated := violated }

@[legal_model] def art5Model : LegalModel (Art5Facts → Art5Outcome) :=
  art5ProhibitedList.withExpected evalArt5
    (conclusion := "第1款平等权以中华人民共和国公民为法定主体；第2款禁止对任何民族的歧视和压迫为普遍绝对禁令，歧视或压迫任一成立即构成违法。")
    (scopeNote := "不将公民身份条件错误附加于第2款民族反歧视禁令。")

/-- 全称性质：直接刻画第5条第1款 `art5p1Ref` 的完整三值行为（公民身份成立、否定、未决）。 -/
theorem art5_p1_citizen_equality_iff (isCitizen equalBeforeLaw : FactStatus) :
    (art5p1Ref.expected isCitizen equalBeforeLaw = .established ↔
      isCitizen = .established ∧ equalBeforeLaw = .established) ∧
    (art5p1Ref.expected isCitizen equalBeforeLaw = .negated ↔
      isCitizen = .established ∧ equalBeforeLaw = .negated) ∧
    (isCitizen ≠ .established → art5p1Ref.expected isCitizen equalBeforeLaw = .undetermined) := by
  cases isCitizen <;> cases equalBeforeLaw <;> decide

/-- 全称性质：第5条双款全输出三值完整刻画，分别给出公民平等、禁止条款违反与各民族平等合规的成立与否定充要条件，以及非公民/未决身份保持。 -/
theorem art5_prohibition_iff (f : Art5Facts) :
    ((art5Model.expected f).citizenEqualityStatus = .established ↔
      f.isPrcCitizen = .established ∧ f.treatedEquallyBeforeLaw = .established) ∧
    ((art5Model.expected f).citizenEqualityStatus = .negated ↔
      f.isPrcCitizen = .established ∧ f.treatedEquallyBeforeLaw = .negated) ∧
    ((art5Model.expected f).prohibitionViolated = .established ↔
      f.prohibitedActOccurred .discrimination = .established ∨
      f.prohibitedActOccurred .oppression = .established) ∧
    ((art5Model.expected f).prohibitionViolated = .negated ↔
      f.prohibitedActOccurred .discrimination = .negated ∧
      f.prohibitedActOccurred .oppression = .negated) ∧
    ((art5Model.expected f).ethnicEqualityCompliant = .established ↔
      f.ethnicGroupEqualityRespected = .established ∧
      f.prohibitedActOccurred .discrimination = .negated ∧
      f.prohibitedActOccurred .oppression = .negated) ∧
    ((art5Model.expected f).ethnicEqualityCompliant = .negated ↔
      f.ethnicGroupEqualityRespected = .negated ∨
      f.prohibitedActOccurred .discrimination = .established ∨
      f.prohibitedActOccurred .oppression = .established) ∧
    (f.isPrcCitizen ≠ .established → (art5Model.expected f).citizenEqualityStatus = .undetermined) := by
  have hnotEst : ∀ s : FactStatus, s.not = .established ↔ s = .negated := by
    intro s; cases s <;> decide
  have hnotNeg : ∀ s : FactStatus, s.not = .negated ↔ s = .established := by
    intro s; cases s <;> decide
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · change (match f.isPrcCitizen with
      | .established => f.treatedEquallyBeforeLaw
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases f.isPrcCitizen <;> simp
  · change (match f.isPrcCitizen with
      | .established => f.treatedEquallyBeforeLaw
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases f.isPrcCitizen <;> simp
  · change factAny [f.prohibitedActOccurred .discrimination, f.prohibitedActOccurred .oppression] = .established ↔ _
    rw [factAny_eq_established_iff]
    simp [eq_comm]
  · change factAny [f.prohibitedActOccurred .discrimination, f.prohibitedActOccurred .oppression] = .negated ↔ _
    rw [factAny_eq_negated_iff]
    simp
  · change f.ethnicGroupEqualityRespected.and
      (factAny [f.prohibitedActOccurred .discrimination, f.prohibitedActOccurred .oppression]).not = .established ↔ _
    rw [FactStatus.and_eq_established_iff, hnotEst, factAny_eq_negated_iff]
    simp
  · change f.ethnicGroupEqualityRespected.and
      (factAny [f.prohibitedActOccurred .discrimination, f.prohibitedActOccurred .oppression]).not = .negated ↔ _
    rw [factAnd_eq_negated_iff, hnotNeg, factAny_eq_established_iff]
    simp [eq_comm]
  · intro hne
    change (match f.isPrcCitizen with
      | .established => f.treatedEquallyBeforeLaw
      | .negated | .undetermined => .undetermined) = .undetermined
    cases hc : f.isPrcCitizen with
    | established => exact absurd hc hne
    | negated => rfl
    | undetermined => rfl

/-- 边界定理：即使第1款公民身份为否定或未查明，对任何民族实施歧视仍明确触发第2款禁令违反并否定民族平等合规。 -/
theorem art5_discrimination_violates_regardless_of_citizenship
    (cit eqLaw eqEth opp : FactStatus) :
    let out := art5Model.expected ⟨cit, eqLaw, eqEth, fun | .discrimination => .established | .oppression => opp⟩
    out.prohibitionViolated = .established ∧ out.ethnicEqualityCompliant = .negated := by
  cases cit <;> cases eqLaw <;> cases eqEth <;> cases opp <;> decide

/-! ## 第6条：增进共同性与尊重包容差异性、禁止破坏与分裂 -/

/-- 第6条国家民族工作双向平衡维度。 -/
@[legal_model, legal_non_action] inductive Art6BalanceAxis where
  | enhanceCommonality
  | respectAndIncludeDiversity
  deriving DecidableEq, Repr

/-- 第6条明列禁止的两类严重危害行为。 -/
@[legal_model, legal_non_action] inductive Art6ProhibitedConduct where
  | undermineEthnicUnity
  | createEthnicSeparatism
  deriving DecidableEq, Repr

@[legal_model] def art6Axes : LegalModel (List Art6BalanceAxis) :=
  ethnicUnityFamily.literalModel .enacted2026 6 "1"
    "中华民族共同体意识是民族团结之本。国家坚持增进共同性、尊重和包容差异性，促进各民族守望相助、和谐共处，维护中华民族大团结。禁止破坏民族团结和制造民族分裂的行为。"
    "第6条要求国家同时坚持增进共同性与尊重和包容差异性，并禁止破坏民族团结与制造民族分裂的行为。"
    "仅刻画第6条双向原则与禁止条款，不代替具体政策比例裁量。"
    [.enhanceCommonality, .respectAndIncludeDiversity]
    (externalFacts := ["政策措施是否同时增进共同性并尊重包容差异性；行为是否破坏民族团结或制造民族分裂。"])

@[legal_model] def art6AxesMapping : LegalModel.EnumerationMapping art6Axes :=
  art6Axes.mapAtoms
    [("增进共同性", .enhanceCommonality),
     ("尊重和包容差异性", .respectAndIncludeDiversity)]

@[legal_model] def art6Prohibited : LegalModel (List Art6ProhibitedConduct) :=
  art6Axes.withExpected [.undermineEthnicUnity, .createEthnicSeparatism]
    (conclusion := "破坏民族团结的行为与制造民族分裂的行为均受第6条明文禁止。")

@[legal_model] def art6ProhibitedMapping : LegalModel.EnumerationMapping art6Prohibited :=
  art6Prohibited.mapAtoms
    [("破坏民族团结", .undermineEthnicUnity),
     ("制造民族分裂", .createEthnicSeparatism)]

/-- 第6条首句根本原则条款标识。 -/
@[legal_model, legal_non_action] inductive Art6FoundationPrinciple where
  | communityConsciousnessRoot
  deriving DecidableEq, Repr

@[legal_model] def art6FoundationClause : LegalModel (List Art6FoundationPrinciple) :=
  art6Axes.withExpected [.communityConsciousnessRoot]
    (conclusion := "第6条首句明示中华民族共同体意识是民族团结之本。")

@[legal_model] def art6FoundationMapping : LegalModel.EnumerationMapping art6FoundationClause :=
  art6FoundationClause.mapSingle "中华民族共同体意识是民族团结之本"

/-- 第6条双轨评估输入。 -/
@[legal_model] structure Art6Facts where
  balanceFulfilled : Art6BalanceAxis → FactStatus
  promotesMutualHelpAndHarmony : FactStatus
  prohibitedConductOccurred : Art6ProhibitedConduct → FactStatus

/-- 第6条双轨评估结果。 -/
@[legal_model] structure Art6Outcome where
  stateBalanceCompliant : FactStatus
  prohibitionViolated : FactStatus
  deriving DecidableEq, Repr

/-- 判定第6条国家双向平衡义务及禁止条款违反状态。 -/
@[legal_model] def evalArt6 (f : Art6Facts) : Art6Outcome :=
  { stateBalanceCompliant :=
      (FactStatus.all (art6Axes.expected.map f.balanceFulfilled)).and f.promotesMutualHelpAndHarmony
    prohibitionViolated := factAny (art6Prohibited.expected.map f.prohibitedConductOccurred) }

@[legal_model] def art6Model : LegalModel (Art6Facts → Art6Outcome) :=
  art6Axes.withExpected evalArt6
    (conclusion := "增进共同性与尊重包容差异性为合取要求，破坏民族团结与制造民族分裂为析取禁止条件。")

/-- 全称性质：第6条国家双向平衡与禁止条款全输出三值完整充要刻画。 -/
theorem art6_balance_and_prohibition_iff (f : Art6Facts) :
    ((art6Model.expected f).stateBalanceCompliant = .established ↔
      f.balanceFulfilled .enhanceCommonality = .established ∧
      f.balanceFulfilled .respectAndIncludeDiversity = .established ∧
      f.promotesMutualHelpAndHarmony = .established) ∧
    ((art6Model.expected f).stateBalanceCompliant = .negated ↔
      f.balanceFulfilled .enhanceCommonality = .negated ∨
      f.balanceFulfilled .respectAndIncludeDiversity = .negated ∨
      f.promotesMutualHelpAndHarmony = .negated) ∧
    ((art6Model.expected f).prohibitionViolated = .established ↔
      f.prohibitedConductOccurred .undermineEthnicUnity = .established ∨
      f.prohibitedConductOccurred .createEthnicSeparatism = .established) ∧
    ((art6Model.expected f).prohibitionViolated = .negated ↔
      f.prohibitedConductOccurred .undermineEthnicUnity = .negated ∧
      f.prohibitedConductOccurred .createEthnicSeparatism = .negated) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · change (FactStatus.all [f.balanceFulfilled .enhanceCommonality,
        f.balanceFulfilled .respectAndIncludeDiversity]).and
      f.promotesMutualHelpAndHarmony = .established ↔ _
    simp [FactStatus.all, FactStatus.and_eq_established_iff, and_assoc]
  · change (FactStatus.all [f.balanceFulfilled .enhanceCommonality,
        f.balanceFulfilled .respectAndIncludeDiversity]).and
      f.promotesMutualHelpAndHarmony = .negated ↔ _
    rw [factAnd_eq_negated_iff, factAll_eq_negated_iff]
    simp [or_assoc, eq_comm]
  · change factAny [f.prohibitedConductOccurred .undermineEthnicUnity,
        f.prohibitedConductOccurred .createEthnicSeparatism] = .established ↔ _
    rw [factAny_eq_established_iff]
    simp [eq_comm]
  · change factAny [f.prohibitedConductOccurred .undermineEthnicUnity,
        f.prohibitedConductOccurred .createEthnicSeparatism] = .negated ↔ _
    rw [factAny_eq_negated_iff]
    simp

/-! ## 第7条：共同团结奋斗、共同繁荣发展与五大文明协调发展 -/

/-- 第7条明列的五大文明类别。 -/
@[legal_model, legal_non_action] inductive FiveCivilization where
  | material
  | political
  | spiritual
  | social
  | ecological
  deriving DecidableEq, Repr

@[legal_model] def art7Civilizations : LegalModel (List FiveCivilization) :=
  ethnicUnityFamily.literalModel .enacted2026 7 "1"
    "国家推动各民族共同团结奋斗、共同繁荣发展，促进物质文明、政治文明、精神文明、社会文明、生态文明协调发展，全面推进中华民族发展进步。"
    "第7条明确国家推动共同团结奋斗与共同繁荣发展，并促进物质、政治、精神、社会、生态五大文明协调发展。"
    "仅刻画第7条五大文明协调与双共同导向的累计结构，不替代发展指标评价。"
    [.material, .political, .spiritual, .social, .ecological]
    (externalFacts := ["发展部署是否同时兼顾共同团结奋斗、共同繁荣发展及五大文明协调。"])

@[legal_model] def art7CivilizationsMapping : LegalModel.EnumerationMapping art7Civilizations :=
  art7Civilizations.mapAtoms
    [("物质文明", .material),
     ("政治文明", .political),
     ("精神文明", .spiritual),
     ("社会文明", .social),
     ("生态文明", .ecological)]

/-- 第7条核验输入。 -/
@[legal_model] structure Art7Facts where
  commonSolidarityStruggle : FactStatus
  commonProsperityDev : FactStatus
  civilizationCoordinated : FiveCivilization → FactStatus

/-- 判定第7条发展推进要求是否全面满足。 -/
@[legal_model] def evalArt7 (f : Art7Facts) : FactStatus :=
  (f.commonSolidarityStruggle.and f.commonProsperityDev).and
    (FactStatus.all (art7Civilizations.expected.map f.civilizationCoordinated))

@[legal_model] def art7Model : LegalModel (Art7Facts → FactStatus) :=
  art7Civilizations.withExpected evalArt7
    (conclusion := "共同团结奋斗、共同繁荣发展与全部五大文明协调发展均须满足。")

/-- 全称性质：第7条五大文明协调发展三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art7_civilizations_iff (f : Art7Facts) :
    (art7Model.expected f = .established ↔
      f.commonSolidarityStruggle = .established ∧
      f.commonProsperityDev = .established ∧
      (∀ c : FiveCivilization, f.civilizationCoordinated c = .established)) ∧
    (art7Model.expected f = .negated ↔
      f.commonSolidarityStruggle = .negated ∨
      f.commonProsperityDev = .negated ∨
      (∃ c : FiveCivilization, f.civilizationCoordinated c = .negated)) := by
  constructor
  · change evalArt7 f = .established ↔ _
    simp only [evalArt7, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art7Civilizations, Edition.Family.literalModel, LegalModel.literal, and_assoc]
    constructor
    · rintro ⟨hs, hp, hall⟩
      refine ⟨hs, hp, fun c => hall (f.civilizationCoordinated c) (List.mem_map.mpr ⟨c, ?_, rfl⟩)⟩
      cases c <;> decide
    · rintro ⟨hs, hp, hall⟩
      refine ⟨hs, hp, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨c, _, rfl⟩
      exact hall c
  · change evalArt7 f = .negated ↔ _
    simp only [evalArt7, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art7Civilizations, Edition.Family.literalModel, LegalModel.literal, or_assoc]
    constructor
    · rintro (hs | hp | ⟨x, hx, hxn⟩)
      · exact Or.inl hs
      · exact Or.inr (Or.inl hp)
      · rcases List.mem_map.mp hx with ⟨c, _, rfl⟩
        exact Or.inr (Or.inr ⟨c, hxn⟩)
    · rintro (hs | hp | ⟨c, hc⟩)
      · exact Or.inl hs
      · exact Or.inr (Or.inl hp)
      · refine Or.inr (Or.inr ⟨f.civilizationCoordinated c, List.mem_map.mpr ⟨c, ?_, rfl⟩, hc⟩)
        cases c <;> decide

/-! ## 第8条：坚持和完善民族区域自治制度 -/

/-- 第8条明列的三项基本制度与维护要求。 -/
@[legal_model, legal_non_action] inductive Art8Mandate where
  | upholdAndImproveAutonomy
  | safeguardNationalUnity
  | safeguardEthnicUnity
  deriving DecidableEq, Repr

@[legal_model] def art8Mandates : LegalModel (List Art8Mandate) :=
  ethnicUnityFamily.literalModel .enacted2026 8 "1"
    "国家坚持和完善民族区域自治制度，维护国家统一和民族团结。"
    "第8条要求国家坚持和完善民族区域自治制度，同时维护国家统一和民族团结。"
    "仅刻画第8条三项原则性要求的合取关系；民族区域自治具体权限另见《民族区域自治法》。"
    [.upholdAndImproveAutonomy, .safeguardNationalUnity, .safeguardEthnicUnity]
    (externalFacts := ["制度安排是否坚持和完善民族区域自治制度、维护国家统一及民族团结。"])

@[legal_model] def art8MandatesMapping : LegalModel.EnumerationMapping art8Mandates :=
  art8Mandates.mapAtoms
    [("坚持和完善民族区域自治制度", .upholdAndImproveAutonomy),
     ("维护国家统一", .safeguardNationalUnity),
     ("民族团结", .safeguardEthnicUnity)]

/-- 判定第8条三项要求是否全部满足。 -/
@[legal_model] def evalArt8 (fulfilled : Art8Mandate → FactStatus) : FactStatus :=
  FactStatus.all (art8Mandates.expected.map fulfilled)

@[legal_model] def art8Model : LegalModel ((Art8Mandate → FactStatus) → FactStatus) :=
  art8Mandates.withExpected evalArt8
    (conclusion := "坚持和完善民族区域自治制度、维护国家统一、维护民族团结三项须同时成立。")

/-- 全称性质：第8条三项基本要求三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art8_mandate_iff (f : Art8Mandate → FactStatus) :
    (art8Model.expected f = .established ↔ ∀ m : Art8Mandate, f m = .established) ∧
    (art8Model.expected f = .negated ↔ ∃ m : Art8Mandate, f m = .negated) := by
  constructor
  · change FactStatus.all (art8Mandates.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art8Mandates, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · intro hall m
      apply hall (f m)
      exact List.mem_map.mpr ⟨m, by cases m <;> decide, rfl⟩
    · intro hall x hx
      rcases List.mem_map.mp hx with ⟨m, _, rfl⟩
      exact hall m
  · change FactStatus.all (art8Mandates.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art8Mandates, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩
      rcases List.mem_map.mp hx with ⟨m, _, rfl⟩
      exact ⟨m, hxn⟩
    · rintro ⟨m, hm⟩
      exact ⟨f m, List.mem_map.mpr ⟨m, by cases m <;> decide, rfl⟩, hm⟩

/-! ## 第9条：依法治理民族事务与增强“三个意识” -/

/-- 第9条明列的“三个意识”。 -/
@[legal_model, legal_non_action] inductive ThreeConsciousness where
  | nationalConsciousness
  | civicConsciousness
  | ruleOfLawConsciousness
  deriving DecidableEq, Repr

/-- 第9条明列的依法治理四项支柱。 -/
@[legal_model, legal_non_action] inductive Art9Pillar where
  | governEthnicAffairsByLaw
  | protectLawfulRights
  | constitutionalLegalEducation
  | maintainRuleOfLawAuthority
  deriving DecidableEq, Repr

@[legal_model] def art9Consciousnesses : LegalModel (List ThreeConsciousness) :=
  ethnicUnityFamily.literalModel .enacted2026 9 "1"
    "国家坚持依法治理民族事务，依法保障各族群众合法权益，加强宪法法律宣传教育，增强各族群众的国家意识、公民意识、法治意识，维护社会主义法治的统一、尊严和权威，在法治轨道上推进民族事务治理体系和治理能力现代化。"
    "第9条要求增强各族群众的国家意识、公民意识、法治意识三项意识，并在法治轨道上全面推进民族事务治理。"
    "仅刻画第9条法治治理支柱与“三个意识”的累计结构，不替代个案合法性审查。"
    [.nationalConsciousness, .civicConsciousness, .ruleOfLawConsciousness]
    (externalFacts := ["是否落实依法治理、权益保障、普法教育、法治权威维护及增强三项意识。"])

@[legal_model] def art9ConsciousnessesMapping : LegalModel.EnumerationMapping art9Consciousnesses :=
  art9Consciousnesses.mapAtoms
    [("国家意识", .nationalConsciousness),
     ("公民意识", .civicConsciousness),
     ("法治意识", .ruleOfLawConsciousness)]

@[legal_model] def art9Pillars : LegalModel (List Art9Pillar) :=
  art9Consciousnesses.withExpected
    [.governEthnicAffairsByLaw, .protectLawfulRights,
      .constitutionalLegalEducation, .maintainRuleOfLawAuthority]
    (conclusion := "第9条规定依法治理民族事务、依法保障各族群众合法权益、加强宪法法律宣传教育、维护社会主义法治统一尊严权威四项治理支柱。")

@[legal_model] def art9PillarsMapping : LegalModel.EnumerationMapping art9Pillars :=
  art9Pillars.mapAtoms
    [("依法治理民族事务", .governEthnicAffairsByLaw),
     ("依法保障各族群众合法权益", .protectLawfulRights),
     ("加强宪法法律宣传教育", .constitutionalLegalEducation),
     ("维护社会主义法治的统一、尊严和权威", .maintainRuleOfLawAuthority)]

/-- 第9条法治治理核验输入。 -/
@[legal_model] structure Art9Facts where
  pillarFulfilled : Art9Pillar → FactStatus
  consciousnessEnhanced : ThreeConsciousness → FactStatus

/-- 判定民族事务法治治理是否完整满足第9条全部支柱与三项意识要求。 -/
@[legal_model] def evalArt9 (f : Art9Facts) : FactStatus :=
  (FactStatus.all (art9Pillars.expected.map f.pillarFulfilled)).and
    (FactStatus.all (art9Consciousnesses.expected.map f.consciousnessEnhanced))

@[legal_model] def art9Model : LegalModel (Art9Facts → FactStatus) :=
  art9Consciousnesses.withExpected evalArt9
    (conclusion := "四项依法治理支柱与国家意识、公民意识、法治意识全部满足方为完整符合第9条。")

/-- 全称性质：第9条法治治理三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art9_rule_of_law_iff (f : Art9Facts) :
    (art9Model.expected f = .established ↔
      (∀ p : Art9Pillar, f.pillarFulfilled p = .established) ∧
      (∀ c : ThreeConsciousness, f.consciousnessEnhanced c = .established)) ∧
    (art9Model.expected f = .negated ↔
      (∃ p : Art9Pillar, f.pillarFulfilled p = .negated) ∨
      (∃ c : ThreeConsciousness, f.consciousnessEnhanced c = .negated)) := by
  constructor
  · change evalArt9 f = .established ↔ _
    simp only [evalArt9, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art9Pillars, art9Consciousnesses, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hp, hc⟩
      refine ⟨fun p => hp (f.pillarFulfilled p) (List.mem_map.mpr ⟨p, ?_, rfl⟩),
              fun c => hc (f.consciousnessEnhanced c) (List.mem_map.mpr ⟨c, ?_, rfl⟩)⟩
      · cases p <;> decide
      · cases c <;> decide
    · rintro ⟨hp, hc⟩
      refine ⟨fun x hx => ?_, fun y hy => ?_⟩
      · rcases List.mem_map.mp hx with ⟨p, _, rfl⟩; exact hp p
      · rcases List.mem_map.mp hy with ⟨c, _, rfl⟩; exact hc c
  · change evalArt9 f = .negated ↔ _
    simp only [evalArt9, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art9Pillars, art9Consciousnesses, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | ⟨y, hy, hyn⟩)
      · rcases List.mem_map.mp hx with ⟨p, _, rfl⟩; exact Or.inl ⟨p, hxn⟩
      · rcases List.mem_map.mp hy with ⟨c, _, rfl⟩; exact Or.inr ⟨c, hyn⟩
    · rintro (⟨p, hp⟩ | ⟨c, hc⟩)
      · refine Or.inl ⟨f.pillarFulfilled p, List.mem_map.mpr ⟨p, ?_, rfl⟩, hp⟩
        cases p <;> decide
      · refine Or.inr ⟨f.consciousnessEnhanced c, List.mem_map.mpr ⟨c, ?_, rfl⟩, hc⟩
        cases c <;> decide

/-! ## 第10条：公民维护国家统一与安全义务、反外部势力干涉 -/

/-- 第10条第1款明列公民应当维护的三项国家核心利益。 -/
@[legal_model, legal_non_action] inductive Art10StateInterest where
  | sovereignty
  | security
  | developmentInterest
  deriving DecidableEq, Repr

/-- 第10条第2款明列的外部借口类别（原文另含“等借口”开放兜底）。 -/
@[legal_model, legal_non_action] inductive Art10Pretext where
  | ethnic
  | religion
  | humanRights
  | otherPretext
  deriving DecidableEq, Repr

/-- 第10条第2款明列反对的三类外部敌对行为（原文另含“等行为”开放兜底）。 -/
@[legal_model, legal_non_action] inductive Art10HostileAct where
  | smearingAndDefamation
  | containmentAndSuppression
  | infiltrationAndSabotage
  | otherHostileAct
  deriving DecidableEq, Repr

@[legal_model] def art10Interests : LegalModel (List Art10StateInterest) :=
  ethnicUnityFamily.literalModel .enacted2026 10 "1"
    "中华人民共和国公民有维护国家统一和全国各民族团结的义务，应当维护国家主权、安全、发展利益。"
    "中华人民共和国公民负有维护国家统一、全国各民族团结，以及维护国家主权、安全、发展利益的法定义务。"
    "第1款义务主体明确限定为中华人民共和国公民；非公民不触发第1款公民义务，但不免除其遵守第2款及第63条域外追责规范。"
    [.sovereignty, .security, .developmentInterest]
    (externalFacts := ["行为人是否具有中华人民共和国国籍，是否履行国家统一、民族团结与主权安全发展利益维护义务。"])

@[legal_model] def art10InterestsMapping : LegalModel.EnumerationMapping art10Interests :=
  art10Interests.mapAtoms
    [("国家主权", .sovereignty),
     ("安全", .security),
     ("发展利益", .developmentInterest)]

@[legal_model] def art10Pretexts : LegalModel (List Art10Pretext) :=
  ethnicUnityFamily.literalModel .enacted2026 10 "2"
    "民族团结进步事业不受外部势力的干涉。坚决反对一切以民族、宗教、人权等借口对中华人民共和国实施污蔑抹黑、遏制打压、渗透破坏等行为。"
    "第10条第2款明列民族、宗教、人权并以“等借口”保留开放兜底，反对一切外部势力干涉与敌对行为。"
    "仅刻画第10条第2款所列借口与敌对行为类型，境外主体法律责任另见第63条。"
    [.ethnic, .religion, .humanRights, .otherPretext]
    (externalFacts := ["是否存在外部势力干涉或以相关借口针对中华人民共和国实施敌对行为。"])

@[legal_model] def art10PretextsMapping : LegalModel.EnumerationMapping art10Pretexts :=
  art10Pretexts.mapAtoms
    [("民族", .ethnic),
     ("宗教", .religion),
     ("人权", .humanRights),
     ("等借口", .otherPretext)]

@[legal_model] def art10HostileActs : LegalModel (List Art10HostileAct) :=
  art10Pretexts.withExpected
    [.smearingAndDefamation, .containmentAndSuppression, .infiltrationAndSabotage, .otherHostileAct]
    (conclusion := "第10条第2款明列污蔑抹黑、遏制打压、渗透破坏三类敌对行为，并以“等行为”保留开放范围。")

@[legal_model] def art10HostileActsMapping : LegalModel.EnumerationMapping art10HostileActs :=
  art10HostileActs.mapAtoms
    [("污蔑抹黑", .smearingAndDefamation),
     ("遏制打压", .containmentAndSuppression),
     ("渗透破坏", .infiltrationAndSabotage),
     ("等行为", .otherHostileAct)]

/-- 第10条双款评估输入。 -/
@[legal_model] structure Art10Facts where
  isPrcCitizen : FactStatus
  upholdsUnityAndSolidarity : FactStatus
  upholdsInterest : Art10StateInterest → FactStatus
  externalInterference : FactStatus
  targetsPrc : FactStatus
  usesPretext : Art10Pretext → FactStatus
  commitsHostileAct : Art10HostileAct → FactStatus

/-- 第10条双款评估结果：严格分离公民义务（第1款）与反外部干涉/敌对行为触发（第2款）。 -/
@[legal_model] structure Art10Outcome where
  citizenDutyCompliant : FactStatus
  opposedExternalActDetected : FactStatus
  deriving DecidableEq, Repr

/-- 判定第10条两款结果：第1款仅对公民评价；第2款在发生外部势力干涉，或针对中华人民共和国以所列借口实施所列敌对行为时即触发。 -/
@[legal_model] def evalArt10 (f : Art10Facts) : Art10Outcome :=
  let p1 :=
    match f.isPrcCitizen with
    | .established =>
      f.upholdsUnityAndSolidarity.and (FactStatus.all (art10Interests.expected.map f.upholdsInterest))
    | .negated | .undetermined => .undetermined
  let pretextHit := factAny (art10Pretexts.expected.map f.usesPretext)
  let hostileHit := factAny (art10HostileActs.expected.map f.commitsHostileAct)
  let p2 := f.externalInterference.or (f.targetsPrc.and (pretextHit.and hostileHit))
  { citizenDutyCompliant := p1
    opposedExternalActDetected := p2 }

@[legal_model] def art10Model : LegalModel (Art10Facts → Art10Outcome) :=
  art10Pretexts.withExpected evalArt10
    (conclusion := "第1款仅约束中华人民共和国公民，须同时维护国家统一、民族团结及主权、安全、发展三项利益；第2款反外部势力干涉与敌对行为不以行为人公民身份为要件。")

/-- 全称性质：第10条双款全输出三值完整充要刻画（第1款公民义务、第2款反外部势力干涉/敌对行为的成立与否定充要条件，以及非公民/未决身份保持）。 -/
theorem art10_citizen_duty_iff (f : Art10Facts) :
    ((art10Model.expected f).citizenDutyCompliant = .established ↔
      f.isPrcCitizen = .established ∧
      f.upholdsUnityAndSolidarity = .established ∧
      (∀ i : Art10StateInterest, f.upholdsInterest i = .established)) ∧
    ((art10Model.expected f).citizenDutyCompliant = .negated ↔
      f.isPrcCitizen = .established ∧
      (f.upholdsUnityAndSolidarity = .negated ∨
        ∃ i : Art10StateInterest, f.upholdsInterest i = .negated)) ∧
    ((art10Model.expected f).opposedExternalActDetected = .established ↔
      f.externalInterference = .established ∨
      (f.targetsPrc = .established ∧
        (∃ p : Art10Pretext, f.usesPretext p = .established) ∧
        (∃ a : Art10HostileAct, f.commitsHostileAct a = .established))) ∧
    ((art10Model.expected f).opposedExternalActDetected = .negated ↔
      f.externalInterference = .negated ∧
      (f.targetsPrc = .negated ∨
        (∀ p : Art10Pretext, f.usesPretext p = .negated) ∨
        (∀ a : Art10HostileAct, f.commitsHostileAct a = .negated))) ∧
    (f.isPrcCitizen ≠ .established → (art10Model.expected f).citizenDutyCompliant = .undetermined) := by
  have hor : ∀ a b : FactStatus, a.or b = .established ↔ a = .established ∨ b = .established := by
    intro a b; cases a <;> cases b <;> decide
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · change (match f.isPrcCitizen with
      | .established =>
        f.upholdsUnityAndSolidarity.and (FactStatus.all (art10Interests.expected.map f.upholdsInterest))
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
        art10Interests, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hu, hall⟩
        refine ⟨hu, fun i => hall (f.upholdsInterest i) (List.mem_map.mpr ⟨i, ?_, rfl⟩)⟩
        cases i <;> decide
      · rintro ⟨hu, hall⟩
        refine ⟨hu, fun x hx => ?_⟩
        rcases List.mem_map.mp hx with ⟨i, _, rfl⟩
        exact hall i
  · change (match f.isPrcCitizen with
      | .established =>
        f.upholdsUnityAndSolidarity.and (FactStatus.all (art10Interests.expected.map f.upholdsInterest))
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff, factAll_eq_negated_iff,
        art10Interests, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (hu | ⟨x, hx, hxn⟩)
        · exact Or.inl hu
        · rcases List.mem_map.mp hx with ⟨i, _, rfl⟩
          exact Or.inr ⟨i, hxn⟩
      · rintro (hu | ⟨i, hi⟩)
        · exact Or.inl hu
        · refine Or.inr ⟨f.upholdsInterest i, List.mem_map.mpr ⟨i, ?_, rfl⟩, hi⟩
          cases i <;> decide
  · change f.externalInterference.or
      (f.targetsPrc.and ((factAny (art10Pretexts.expected.map f.usesPretext)).and
        (factAny (art10HostileActs.expected.map f.commitsHostileAct)))) = .established ↔ _
    simp only [hor, FactStatus.and_eq_established_iff, factAny_eq_established_iff,
      art10Pretexts, art10HostileActs, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (he | ⟨ht, ⟨x, hx, hxe⟩, ⟨y, hy, hye⟩⟩)
      · exact Or.inl he
      · rcases List.mem_map.mp hx with ⟨p, _, rfl⟩
        rcases List.mem_map.mp hy with ⟨a, _, rfl⟩
        exact Or.inr ⟨ht, ⟨p, hxe⟩, ⟨a, hye⟩⟩
    · rintro (he | ⟨ht, ⟨p, hp⟩, ⟨a, ha⟩⟩)
      · exact Or.inl he
      · refine Or.inr ⟨ht, ⟨f.usesPretext p, List.mem_map.mpr ⟨p, ?_, rfl⟩, hp⟩,
          ⟨f.commitsHostileAct a, List.mem_map.mpr ⟨a, ?_, rfl⟩, ha⟩⟩
        · cases p <;> decide
        · cases a <;> decide
  · change f.externalInterference.or
      (f.targetsPrc.and ((factAny (art10Pretexts.expected.map f.usesPretext)).and
        (factAny (art10HostileActs.expected.map f.commitsHostileAct)))) = .negated ↔ _
    simp only [FactStatus.or_eq_negated_iff, factAnd_eq_negated_iff, factAny_eq_negated_iff,
      art10Pretexts, art10HostileActs, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨he, ht | hp | ha⟩
      · exact ⟨he, Or.inl ht⟩
      · refine ⟨he, Or.inr (Or.inl fun p => hp (f.usesPretext p) (List.mem_map.mpr ⟨p, ?_, rfl⟩))⟩
        cases p <;> decide
      · refine ⟨he, Or.inr (Or.inr fun a => ha (f.commitsHostileAct a) (List.mem_map.mpr ⟨a, ?_, rfl⟩))⟩
        cases a <;> decide
    · rintro ⟨he, ht | hp | ha⟩
      · exact ⟨he, Or.inl ht⟩
      · refine ⟨he, Or.inr (Or.inl fun x hx => ?_)⟩
        rcases List.mem_map.mp hx with ⟨p, _, rfl⟩; exact hp p
      · refine ⟨he, Or.inr (Or.inr fun y hy => ?_)⟩
        rcases List.mem_map.mp hy with ⟨a, _, rfl⟩; exact ha a
  · intro hne
    change (match f.isPrcCitizen with
      | .established =>
        f.upholdsUnityAndSolidarity.and (FactStatus.all (art10Interests.expected.map f.upholdsInterest))
      | .negated | .undetermined => .undetermined) = .undetermined
    cases hc : f.isPrcCitizen with
    | established => exact absurd hc hne
    | negated => rfl
    | undetermined => rfl

/-- 边界定理：非中国公民针对中华人民共和国借口人权实施遏制打压时，第1款公民义务保持未决，第2款反干涉反对情形明确成立。 -/
theorem art10_non_citizen_external_act_triggers_p2
    (u : FactStatus) (hi : Art10StateInterest → FactStatus) :
    let f : Art10Facts :=
      { isPrcCitizen := .negated
        upholdsUnityAndSolidarity := u
        upholdsInterest := hi
        externalInterference := .negated
        targetsPrc := .established
        usesPretext := fun | .humanRights => .established | _ => .negated
        commitsHostileAct := fun | .containmentAndSuppression => .established | _ => .negated }
    (art10Model.expected f).citizenDutyCompliant = .undetermined ∧
    (art10Model.expected f).opposedExternalActDetected = .established := by
  exact ⟨rfl, rfl⟩

/-! ## 匿名回归检验 -/

example : art1AlignmentModel.expected ⟨.established, fun _ => .established⟩ = .established := by decide
example : art1AlignmentModel.expected ⟨.undetermined, fun _ => .established⟩ = .undetermined := by decide
example : art2Model.expected ⟨fun _ => .established, .established⟩ = .established := by decide
example : art3Model.expected ⟨fun _ => .established, .undetermined⟩ = .undetermined := by decide
example : art4Model.expected ⟨fun _ => .established, fun _ => .established⟩ = .established := by decide
example :
    (art5Model.expected ⟨.established, .established, .established, fun _ => .negated⟩) =
      ⟨.established, .established, .negated⟩ := by decide
example :
    (art6Model.expected ⟨fun _ => .established, .established, fun _ => .negated⟩) =
      ⟨.established, .negated⟩ := by decide
example : art7Model.expected ⟨.established, .established, fun _ => .established⟩ = .established := by decide
example : art8Model.expected (fun _ => .established) = .established := by decide
example : art9Model.expected ⟨fun _ => .established, fun _ => .established⟩ = .established := by decide

end CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
