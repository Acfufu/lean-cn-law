import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国中医药法》药材质量、地产药材使用与经典名方制剂
2016-12-25 通过，2017-07-01 施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_6955e10a898d449b8b8adb3b0f25f25d.html

第21、24条分清国家制定规范和具体环节遵守规范，第22、58条从禁用农药追到
拘留裁量，第26、30条分别核实执业使用和申请药品批准文号的特别依据。
同一命题缺证或证据冲突记未定。否定只针对所问条件，不推导其他依据或免责。
-/

namespace CnLaw.Semantics.TCM.Preparations
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取确证的通用等价式"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 药材生产流通环节，按条文合称保留种植养殖。 -/
@[legal_model, legal_non_action] inductive Stage where
  | cultivationAndBreeding | collection | storage | initialProcessing
  deriving DecidableEq, Repr

@[legal_model] def standardStages : LegalModel (List Stage) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 21 "1"
       "国家制定中药材种植养殖、采集、贮存和初加工的技术规范、标准"
     methods := [.literal]
     conclusion := "按制定技术规范、标准的对象列出环节。"
     scopeNote := "不推定具体标准已经制定或个案已经达标。" },
   [.cultivationAndBreeding, .collection, .storage, .initialProcessing]⟩

@[legal_model] def standardTerms : LegalModel.EnumerationMapping standardStages where
  entries := [("种植养殖", [.cultivationAndBreeding]), ("采集", [.collection]),
    ("贮存", [.storage]), ("初加工", [.initialProcessing])]

@[legal_model] def handlingStages : LegalModel (List Stage) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 24 "2"
       "采集、贮存中药材以及对中药材进行初加工，应当符合国家有关技术规范、标准和管理规定。"
     methods := [.literal]
     conclusion := "分别核查所列环节，无须同一人兼做全部环节。"
     scopeNote := "仅本款直接列出的环节。" },
   [.collection, .storage, .initialProcessing]⟩

@[legal_model] def handlingTerms : LegalModel.EnumerationMapping handlingStages where
  entries := [("采集", [.collection]), ("贮存", [.storage]), ("初加工", [.initialProcessing])]

/-- 已确定的中药材环节。三个事实分别指符合适用的技术规范、标准、管理规定。 -/
@[legal_model] def handling :
    LegalModel (Stage → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := handlingStages.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨standardStages.reading.source, .relatedProvision, "比较国家制定规范的范围。"⟩]
     conclusion := "本款范围内三项并查，不能从国家制定标准反推本款直接适用于种植养殖。"
     scopeNote := "未列环节不作合规判断。"
     externalFacts := ["环节、各项适用依据及符合情况。"] },
   fun s technical standard management =>
     if s ∈ handlingStages.expected then technical.and (standard.and management)
     else .undetermined⟩

/-- 两款范围的差集恰为种植养殖。 -/
theorem scope_difference (s : Stage) :
    (s ∈ standardStages.expected ∧ s ∉ handlingStages.expected) ↔
      s = .cultivationAndBreeding := by cases s <;> decide

theorem handling_iff (s : Stage) (t b m : FactStatus) :
    handling.expected s t b m = .established ↔
      s ∈ handlingStages.expected ∧ t = .established ∧ b = .established ∧ m = .established := by
  by_cases h : s ∈ handlingStages.expected <;>
    simp [handling, h, FactStatus.and_eq_established_iff]

/-- 国家制定规范的范围不能替代适用环节或管理规定的证据。 -/
theorem management_matters (t b m : FactStatus) :
    handling.expected .cultivationAndBreeding t b m = .undetermined ∧
    handling.expected .storage .established .established m = m := by
  cases m <;> exact ⟨rfl, rfl⟩

/-- 一次种植过程中可能施用多种农药，按毒性类别分别查有无使用。 -/
@[legal_model, legal_non_action] inductive Toxicity where
  | extreme | high
  deriving DecidableEq, Repr

@[legal_model] def prohibitedGrades : LegalModel (List Toxicity) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 22 "1"
       "禁止在中药材种植过程中使用剧毒、高毒农药"
     methods := [.literal]
     conclusion := "禁令列明两档，不从严格管理推出全部投入品禁用。"
     scopeNote := "仅中药材种植过程。" },
   [.extreme, .high]⟩

@[legal_model] def gradeTerms : LegalModel.EnumerationMapping prohibitedGrades where
  entries := [("剧毒", [.extreme]), ("高毒", [.high])]

@[legal_model] def breach : LegalModel (FactStatus → (Toxicity → FactStatus) → FactStatus) :=
  ⟨{ source := prohibitedGrades.reading.source
     methods := [.literal]
     conclusion := "种植中使用任一档即可命中禁令。"
     scopeNote := "不以情节严重为禁令要件，不判定其他环节是否合法。"
     externalFacts := ["是否中药材种植、该过程中各档农药的使用证据。"] },
   fun planting used => planting.and ((used .extreme).or (used .high))⟩

theorem breach_iff (p : FactStatus) (u : Toxicity → FactStatus) :
    breach.expected p u = .established ↔
      p = .established ∧ (u .extreme = .established ∨ u .high = .established) := by
  simp only [breach, FactStatus.and_eq_established_iff, either]

/-- 两档都排除才排除种植过程中的本项违反。 -/
theorem both_absent (u : Toxicity → FactStatus) :
    breach.expected .established u = .negated ↔
      u .extreme = .negated ∧ u .high = .negated := by
  change FactStatus.established.and ((u .extreme).or (u .high)) = _ ↔ _
  rw [FactStatus.established_and, FactStatus.or_eq_negated_iff]

@[legal_model, legal_non_action] inductive Responsible where
  | supervisor | otherDirect
  deriving DecidableEq, Repr

@[legal_model] def persons : LegalModel (List Responsible) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 58 "1"
       "情节严重的，可以由公安机关对其直接负责的主管人员和其他直接责任人员处五日以上十五日以下拘留。"
     methods := [.literal]
     conclusion := "两类人员各按个人直接责任核实。"
     scopeNote := "职务本身不能证明直接责任。" },
   [.supervisor, .otherDirect]⟩

@[legal_model] def personTerms : LegalModel.EnumerationMapping persons where
  entries := [("直接负责的主管人员", [.supervisor]), ("其他直接责任人员", [.otherDirect])]

/-- 查一名人员。身份不明或两类互斥身份同时确证时，不代作归类。 -/
@[legal_model] def discretion :
    LegalModel (FactStatus → (Toxicity → FactStatus) → FactStatus →
      FactStatus → (Responsible → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 58 "1"
       "违反本法规定，在中药材种植过程中使用剧毒、高毒农药的，依照有关法律、法规规定给予处罚；情节严重的，可以由公安机关对其直接负责的主管人员和其他直接责任人员处五日以上十五日以下拘留。"
     methods := [.literal, .systematic]
     supporting := [⟨breach.reading.source, .relatedProvision, "种植禁令的违反条件。"⟩]
     conclusion := "违反禁令且情节严重时，公安机关才有本条拘留裁量。"
     scopeNote := "仅查明列人员，未判断实际决定、其他法律处罚和一般不予处罚事由。"
     externalFacts := ["种植用药、严重性、公安机关身份、个人责任类别。"] },
   fun p u serious police role =>
     if police = .established ∧
        ((role .supervisor = .established ∧ role .otherDirect ≠ .established) ∨
         (role .supervisor ≠ .established ∧ role .otherDirect = .established))
     then (breach.expected p u).and serious else .undetermined⟩

theorem discretion_iff (p s a : FactStatus) (u : Toxicity → FactStatus)
    (r : Responsible → FactStatus) :
    discretion.expected p u s a r = .established ↔
      (a = .established ∧
        ((r .supervisor = .established ∧ r .otherDirect ≠ .established) ∨
         (r .supervisor ≠ .established ∧ r .otherDirect = .established))) ∧
      (p = .established ∧ (u .extreme = .established ∨ u .high = .established)) ∧
      s = .established := by
  simp only [discretion]
  split <;> rename_i h
  · simp only [h, true_and, FactStatus.and_eq_established_iff, breach_iff]
  · simp [h]

theorem disputed_role (p s a : FactStatus) (u : Toxicity → FactStatus) (v : FactStatus) :
    discretion.expected p u s a (fun _ => v) = .undetermined := by
  simp [discretion]

/-- 一档已查实，另一档缺证不影响违反禁令。严重程度仍独立控制拘留裁量。 -/
theorem seriousness_separate (s : FactStatus) :
    let u := fun g : Toxicity => if g = .high then FactStatus.established else .undetermined
    breach.expected .established u = .established ∧
    discretion.expected .established u s .established
      (fun r => if r = .otherDirect then .established else .negated) = s := by
  cases s <;> exact ⟨rfl, rfl⟩

/-- 只检验拟拘留日数，不把区间内的天数当作应处的天数。 -/
@[legal_model] def duration : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := persons.reading.source
     methods := [.literal]
     conclusion := "以上、以下均包含本数，按整数日比较。"
     scopeNote := "仅核单项拟处日数，不计算执行期间。"
     externalFacts := ["拟处日数，未查实则缺值。"] },
   fun days => match days with
     | none => .undetermined
     | some d => if 5 ≤ d ∧ d ≤ 15 then .established else .negated⟩

theorem detention_range_iff (d : Nat) :
    duration.expected (some d) = .established ↔ 5 ≤ d ∧ d ≤ 15 := by
  simp [duration]

theorem missing_days (d : Option Nat) :
    duration.expected d = .undetermined ↔ d = none := by
  cases d <;> simp [duration] <;> split <;> decide

theorem duration_edges :
    [4, 5, 6, 14, 15, 16].map (fun d => duration.expected (some d)) =
      [.negated, .established, .established, .established, .established, .negated] := by decide

/-- 第26条的两种主体资格可分别核实，不要求同时具备。 -/
@[legal_model, legal_non_action] inductive Practitioner where
  | villageTCM | ruralDoctor
  deriving DecidableEq, Repr

@[legal_model] def practitioners : LegalModel (List Practitioner) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 26 "1"
       "在村医疗机构执业的中医医师、具备中药材知识和识别能力的乡村医生"
     methods := [.literal]
     conclusion := "前者核执业地点，后者核知识和识别能力。"
     scopeNote := "仅列本条主体，不判断一般执业资格。" },
   [.villageTCM, .ruralDoctor]⟩

@[legal_model] def practitionerTerms : LegalModel.EnumerationMapping practitioners where
  entries := [("在村医疗机构执业的中医医师", [.villageTCM]),
    ("具备中药材知识和识别能力的乡村医生", [.ruralDoctor])]

/-- 分别核实中医医师身份与执业地点，乡村医生身份与两项能力。 -/
@[legal_model] def eligible :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := practitioners.reading.source
     methods := [.literal]
     conclusion := "任一完整身份路径足以满足主体条件，不能跨路径拼接。"
     scopeNote := "只问主体，不问药材和用途。"
     externalFacts := ["中医医师、在村医疗机构执业、乡村医生、中药材知识、识别能力。"] },
   fun t v r k i => (t.and v).or (r.and (k.and i))⟩

theorem eligible_iff (t v r k i : FactStatus) :
    eligible.expected t v r k i = .established ↔
      (t = .established ∧ v = .established) ∨
      (r = .established ∧ k = .established ∧ i = .established) := by
  simp only [eligible, either, FactStatus.and_eq_established_iff]

/-- 同一执业者、同一批药材。其余国家规定条件不重复计入有争议的来源要求。 -/
@[legal_model] structure UseFacts where
  tcm : FactStatus
  atVillageClinic : FactStatus
  rural : FactStatus
  knowledge : FactStatus
  identification : FactStatus
  localOrigin : FactStatus
  grownBySelf : FactStatus
  collectedBySelf : FactStatus
  ownPractice : FactStatus
  otherNationalRules : FactStatus

/-- 左侧按并列来源，右侧按本人种植并采收。两侧共享主体和用途判断。 -/
@[legal_model] def practiceUse : LegalModel (UseFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 26 "1"
       "在村医疗机构执业的中医医师、具备中药材知识和识别能力的乡村医生，按照国家有关规定可以自种、自采地产中药材并在其执业活动中使用。"
     methods := [.literal, .systematic]
     conclusion := "并列活动与连续环节两种读法均核地产、本人执业使用及其他国家规定条件。"
     scopeNote := "两种读法均待核，未确认主体时不判断使用，不推导销售权限。"
     externalFacts := ["主体资格、地产属性、自种、自采、执业用途、其他国家规定条件。"] },
   fun f =>
     if eligible.expected f.tcm f.atVillageClinic f.rural f.knowledge f.identification = .established then
       let common := f.localOrigin.and (f.ownPractice.and f.otherNationalRules)
       (common.and (f.grownBySelf.or f.collectedBySelf),
        common.and (f.grownBySelf.and f.collectedBySelf))
     else (.undetermined, .undetermined)⟩

theorem practice_use_iff (f : UseFacts) :
    let common := eligible.expected f.tcm f.atVillageClinic f.rural f.knowledge f.identification =
      .established ∧ f.localOrigin = .established ∧ f.ownPractice = .established ∧
      f.otherNationalRules = .established
    ((practiceUse.expected f).1 = .established ↔ common ∧
      (f.grownBySelf = .established ∨ f.collectedBySelf = .established)) ∧
    ((practiceUse.expected f).2 = .established ↔ common ∧
      f.grownBySelf = .established ∧ f.collectedBySelf = .established) := by
  by_cases h : eligible.expected f.tcm f.atVillageClinic f.rural f.knowledge f.identification =
      .established <;> simp [practiceUse, h, FactStatus.and_eq_established_iff, either]

theorem knowledge_alone (f : UseFacts) :
    practiceUse.expected { f with
      tcm := .negated, rural := .established,
      knowledge := .established, identification := .negated } = (.undetermined, .undetermined) := by
  cases f <;> rename_i t v _ _ _ _ _ _ _ _
  cases v <;> rfl

@[legal_model] def separateOrigins : Interpretation.Candidate UseFacts where
  id := "tcm-separate-origins"
  provisionId := "cn_04_063:2017-07-01:26.1"
  methods := [.literal]
  basis := { kind := .statutoryText
             sourceTitle := "《中华人民共和国中医药法》第26条"
             scopeNote := "顿号列出可以分别实施的活动。" }
  status := .unverified
  applies := fun f => f.localOrigin = .established
  holds := fun f => (practiceUse.expected f).1 = .established

@[legal_model] def combinedOrigins : Interpretation.Candidate UseFacts where
  id := "tcm-combined-origins"
  provisionId := "cn_04_063:2017-07-01:26.1"
  methods := [.systematic]
  basis := { kind := .statutoryText
             sourceTitle := "《中华人民共和国中医药法》第26条"
             scopeNote := "将本人种植、采收、使用理解为同批药材的连续环节，需核国家规定。" }
  status := .unverified
  applies := fun f => f.localOrigin = .established
  holds := fun f => (practiceUse.expected f).2 = .established

@[legal_model] def readings :
    LegalModel (Interpretation.Candidate UseFacts × Interpretation.Candidate UseFacts) :=
  ⟨{ source := practiceUse.reading.source
     methods := [.literal, .systematic]
     conclusion := "并列记录两种来源要求的解释依据，均不认定已获采纳。"
     scopeNote := "只比较地产药材的执业使用。" },
   (separateOrigins, combinedOrigins)⟩

/-- 待法学复核。只自采、未自种时两项候选相反，不据此认定法律缺陷。 -/
theorem collected_only_disagreement :
    Interpretation.DisagreeOn
      (fun f => separateOrigins.applies f ∧ combinedOrigins.applies f ∧
        f.grownBySelf = .negated ∧ f.collectedBySelf = .established ∧
        (practiceUse.expected f).2 = .negated)
      separateOrigins.holds combinedOrigins.holds ∧
    readings.expected.1.isCurrent = false ∧ readings.expected.2.isCurrent = false := by
  refine ⟨?_, rfl, rfl⟩
  refine ⟨⟨.established, .established, .negated, .established, .established,
    .established, .negated, .established, .established, .established⟩,
    ⟨rfl, rfl, rfl, rfl, rfl⟩, Or.inl ⟨rfl, ?_⟩⟩
  intro h
  change FactStatus.negated = .established at h
  contradiction

/-- 第一个导出候选按并列活动解释，只在地产确证时适用。 -/
theorem tcm_separate_export (f : UseFacts) :
    readings.expected.1 = separateOrigins ∧
    readings.expected.1.id = "tcm-separate-origins" ∧
    readings.expected.1.provisionId = "cn_04_063:2017-07-01:26.1" ∧
    (readings.expected.1.applies f ↔ f.localOrigin = .established) ∧
    (readings.expected.1.holds f ↔ (practiceUse.expected f).1 = .established) ∧
    readings.expected.1.isCurrent = false :=
  ⟨rfl, rfl, rfl, Iff.rfl, Iff.rfl, rfl⟩

/-- 第二个导出候选按连续环节解释，只在地产确证时适用。 -/
theorem tcm_combined_export (f : UseFacts) :
    readings.expected.2 = combinedOrigins ∧
    readings.expected.2.id = "tcm-combined-origins" ∧
    readings.expected.2.provisionId = "cn_04_063:2017-07-01:26.1" ∧
    (readings.expected.2.applies f ↔ f.localOrigin = .established) ∧
    (readings.expected.2.holds f ↔ (practiceUse.expected f).2 = .established) ∧
    readings.expected.2.isCurrent = false :=
  ⟨rfl, rfl, rfl, Iff.rfl, Iff.rfl, rfl⟩

/-- 其余条件确证且只自采、未自种时，两项均适用，第二项明确否定。
互换导出项会使 holds 变为一否二是，重复导出 separateOrigins 会使两项皆是，
两种接法都违反本定理。 -/
theorem tcm_collected_only_exports (f : UseFacts)
    (he : eligible.expected f.tcm f.atVillageClinic f.rural f.knowledge f.identification = .established)
    (hl : f.localOrigin = .established) (hp : f.ownPractice = .established)
    (hn : f.otherNationalRules = .established) (hg : f.grownBySelf = .negated)
    (hc : f.collectedBySelf = .established) :
    readings.expected.1.applies f ∧ readings.expected.2.applies f ∧
    readings.expected.1.holds f ∧ ¬ readings.expected.2.holds f ∧
    practiceUse.expected f = (.established, .negated) := by
  have result : practiceUse.expected f = (.established, .negated) := by
    simp only [practiceUse, he, ite_true, hl, hp, hn, hg, hc]
    rfl
  refine ⟨hl, hl, ?_, ?_, result⟩
  · change (practiceUse.expected f).1 = .established
    rw [result]
  · change ¬ (practiceUse.expected f).2 = .established
    rw [result]
    decide

/-- 第30条第2款的方剂事实。典籍记载与当代应用分别核查。 -/
@[legal_model] structure Formula where
  inAncientMedicalText : FactStatus
  stillWidelyUsed : FactStatus
  definiteEfficacy : FactStatus
  distinctFeatures : FactStatus
  clearAdvantages : FactStatus

@[legal_model] def classic : LegalModel (Formula → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 30 "2"
       "前款所称古代经典名方，是指至今仍广泛应用、疗效确切、具有明显特色与优势的古代中医典籍所记载的方剂。"
     methods := [.literal]
     conclusion := "古籍记载不能代替现今应用、疗效、特色和优势。"
     scopeNote := "仅核定义，不认定目录收载。"
     externalFacts := ["典籍记载、广泛应用、疗效确切、明显特色与优势。"] },
   fun f => f.inAncientMedicalText.and (f.stillWidelyUsed.and
     (f.definiteEfficacy.and (f.distinctFeatures.and f.clearAdvantages)))⟩

theorem classic_iff (f : Formula) :
    classic.expected f = .established ↔
      f.inAncientMedicalText = .established ∧ f.stillWidelyUsed = .established ∧
      f.definiteEfficacy = .established ∧ f.distinctFeatures = .established ∧
      f.clearAdvantages = .established := by
  simp only [classic, FactStatus.and_eq_established_iff]

/-- 只问能否援引本条简化研究资料。 -/
@[legal_model] def simplified :
    LegalModel (Formula → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_063", "2017-07-01"⟩ 30 "1"
       "生产符合国家规定条件的来源于古代经典名方的中药复方制剂，在申请药品批准文号时，可以仅提供非临床安全性研究资料。"
     methods := [.literal, .systematic]
     supporting := [⟨classic.reading.source, .relatedProvision, "所据方剂的定义。"⟩]
     conclusion := "方剂符合定义还须生产源自该方的中药复方制剂、符合国家规定条件并处于申请药品批准文号阶段。"
     scopeNote := "仅研究资料简化依据，不认定全部申报材料齐备、免申请或批准。"
     externalFacts := ["方剂事实、生产中药复方制剂、来源关系、国家规定条件、申请药品批准文号。"] },
   fun f production derived conditions applying =>
     (classic.expected f).and (production.and (derived.and (conditions.and applying)))⟩

theorem simplified_iff (f : Formula) (p d c a : FactStatus) :
    simplified.expected f p d c a = .established ↔
      classic.expected f = .established ∧ p = .established ∧ d = .established ∧
      c = .established ∧ a = .established := by
  simp only [simplified, FactStatus.and_eq_established_iff]

/-- 同一名方满足定义，不能补足国家规定条件或把其他阶段视为申请阶段。 -/
theorem conditions_still_needed (f : Formula) (h : classic.expected f = .established)
    (c : FactStatus) :
    simplified.expected f .established .established c .established = c ∧
    simplified.expected f .established .established c .negated = .negated := by
  cases c <;> simp only [simplified, h] <;> exact ⟨rfl, rfl⟩

example : simplified.expected
    ⟨.established, .established, .established, .established, .established⟩
    .established .established .undetermined .established = .undetermined := by decide

/-- 条号变动不改变计算结果，另以法源顺序检查错引。 -/
example : [standardStages.reading.source, handlingStages.reading.source,
    prohibitedGrades.reading.source, persons.reading.source, discretion.reading.source,
    practitioners.reading.source, practiceUse.reading.source, classic.reading.source,
    simplified.reading.source].map (fun src => (src.provision.article, src.provision.paragraph)) =
    [(21, "1"), (24, "2"), (22, "1"), (58, "1"), (58, "1"),
      (26, "1"), (26, "1"), (30, "2"), (30, "1")] := by decide

end CnLaw.Semantics.TCM.Preparations
