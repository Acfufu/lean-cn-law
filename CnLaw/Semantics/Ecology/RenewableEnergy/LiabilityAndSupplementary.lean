import CnLaw.Findings.NationalAudit.Ecological
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国可再生能源法》法律责任与附则（第 28 至 33 条）

版别：`2009-12-26`（全国人大常委会修正决定，自 `2010-04-01` 施行；`cn_07_014`）。

本模块覆盖第七章法律责任（第 28 至 31 条）与第八章附则（第 32 至 33 条）：
- 第 28 条：能源管理部门及其他有关部门在监督管理工作中违反本法、存在三类列举失职行为的责令改正、行政处分与刑事责任；
- 第 29 至 31 条：电网企业违反第 14 条、燃气/热力管网企业违反第 16 条第 2 款、石油销售企业违反第 16 条第 3 款造成经济损失时的赔偿责任、限期改正与拒不改正时处经济损失额一倍以下罚款（精确整数分口径，忠实刻画零损失时法定一倍罚款上限归零的边界性质）；
- 第 32 条：生物质能、可再生能源独立电力系统、能源作物与生物液体燃料四项法定用语含义；
- 第 33 条：原法施行日（2006 年 1 月 1 日）与 2009 年修正决定施行日（2010 年 4 月 1 日）的精确公历分期校验（`CnLaw.TimePeriod.Ymd.ofDay?`）。

上游 N 忠实度注记：
- 第 28 条（`S014.i_58`）遗漏句首 53 字及第（一）至（三）项全部正文（共 94/171 实质字符未入 `quote`），本模块对全条正文与三项列举建立完整逐字映射，仅对 `i_58` 实际引文段声明 `@[norm_projection]`；
- 第 28 至 31 条（`S014.i_58` 至 `i_61`）在 `scope` 字段记入责任类别标签而非地域范围；第 32 条（`S014.i_62`）五条记录均挂于父款 path `"1"` 而未拆分子项路径 `1.1`–`1.4`。
-/

namespace CnLaw.Semantics.Ecology.RenewableEnergy.LiabilityAndSupplementary
open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-! ## 第七章：法律责任（第 28 至 31 条） -/

/-- 第 28 条监督管理失职的三类法定情形。 -/
@[legal_model, legal_non_action] inductive OfficialMisconductGround where
  | unlawfulLicensingDecision
  | failureToInvestigateViolation
  | otherSupervisionDereliction
  deriving DecidableEq, Repr

/-- 第 28 条监管部门违法失职事实记录。 -/
@[legal_model] structure OfficialLiabilityCase where
  isCoveredSupervisoryOrgan : FactStatus
  inRenewableSupervisionWork : FactStatus
  violatesThisLaw : FactStatus
  unlawfulLicensing : FactStatus
  uninvestigatedViolation : FactStatus
  otherDutyFailure : FactStatus
  constitutesCrime : FactStatus

@[legal_model] structure OfficialLiabilityOutcome where
  rectificationAndAdminSanction : FactStatus
  criminalLiability : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evaluateOfficialLiability
    (c : OfficialLiabilityCase) : OfficialLiabilityOutcome :=
  let anyGround := c.unlawfulLicensing.or (c.uninvestigatedViolation.or c.otherDutyFailure)
  let base := c.isCoveredSupervisoryOrgan.and
    (c.inRenewableSupervisionWork.and (c.violatesThisLaw.and anyGround))
  ⟨base, base.and c.constitutesCrime⟩

@[legal_model] def art28OfficialLiabilityRule :
    LegalModel (OfficialLiabilityCase → OfficialLiabilityOutcome) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 28) "1"
      "国务院能源主管部门和县级以上地方人民政府管理能源工作的部门和其他有关部门在可再生能源开发利用监督管理工作中，违反本法规定，有下列行为之一的，由本级人民政府或者上级人民政府有关部门责令改正，对负有责任的主管人员和其他直接责任人员依法给予行政处分；构成犯罪的，依法追究刑事责任：\n（一）不依法作出行政许可决定的；\n（二）发现违法行为不予查处的；\n（三）有不依法履行监督管理职责的其他行为的。")
    "国务院能源主管部门及县级以上地方能源管理与其他有关部门在监督管理工作中违反本法并有第（一）至（三）项任一行为的，触发责令改正及对责任人员的行政处分；另须构成犯罪方触发刑事责任。"
    "三项列举择一即足以触发行政责令改正与处分，不得以行政处分替代犯罪构成判断。"
    evaluateOfficialLiability
    (externalFacts := ["机关身份、是否属监管工作、违反本法及三项行为事实、是否构成犯罪。"])

theorem art28_official_liability_iff (c : OfficialLiabilityCase) :
    ((evaluateOfficialLiability c).rectificationAndAdminSanction = .established ↔
      c.isCoveredSupervisoryOrgan = .established ∧
      c.inRenewableSupervisionWork = .established ∧
      c.violatesThisLaw = .established ∧
      (c.unlawfulLicensing = .established ∨
       c.uninvestigatedViolation = .established ∨
       c.otherDutyFailure = .established)) ∧
    ((evaluateOfficialLiability c).criminalLiability = .established ↔
      (evaluateOfficialLiability c).rectificationAndAdminSanction = .established ∧
      c.constitutesCrime = .established) := by
  simp only [evaluateOfficialLiability, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, iff_self, and_self]

/-- 第 29 至 31 条共用的“造成经济损失 + 责令限期改正 + 拒不改正处经济损失额一倍以下罚款”输入结构（金额均为非负整数分）。 -/
@[legal_model] structure EconomicLossPenaltyCase where
  isObligatedEnterprise : FactStatus
  breachedStatutoryDuty : FactStatus
  causedEconomicLoss : FactStatus
  economicLossFen : Nat
  refusedToRectify : FactStatus
  proposedFineFen : Nat

@[legal_model] structure EconomicLossPenaltyOutcome where
  compensationAndRectificationOrder : FactStatus
  fineTriggered : FactStatus
  fineWithinOneTimesCap : FactStatus
  deriving DecidableEq, Repr

/-- 忠实按第 29 至 31 条文义计算：赔偿责任与限期改正以违法并造成经济损失（损失事实与数额分列）为前提；
拒不改正时处经济损失额一倍以下罚款（`proposedFineFen ≤ economicLossFen`）。当 `economicLossFen = 0` 时，任何正数罚款均超法定上限。 -/
@[legal_model] def evaluateEconomicLossPenalty
    (c : EconomicLossPenaltyCase) : EconomicLossPenaltyOutcome :=
  let base := c.isObligatedEnterprise.and (c.breachedStatutoryDuty.and c.causedEconomicLoss)
  let fine := base.and c.refusedToRectify
  let withinCap := fine.and (FactStatus.ofBool (decide (c.proposedFineFen ≤ c.economicLossFen)))
  ⟨base, fine, withinCap⟩

@[legal_model] def art29GridPenaltyRule :
    LegalModel (EconomicLossPenaltyCase → EconomicLossPenaltyOutcome) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 29) "1"
      "违反本法第十四条规定，电网企业未按照规定完成收购可再生能源电量，造成可再生能源发电企业经济损失的，应当承担赔偿责任，并由国家电力监管机构责令限期改正；拒不改正的，处以可再生能源发电企业经济损失额一倍以下的罚款。")
    "电网企业违反第 14 条未按规定完成收购并造成发电企业经济损失时，承担赔偿责任并由国家电力监管机构责令限期改正；拒不改正的，处经济损失额一倍以下罚款。"
    "经济损失额与拟处罚款均以非负整数分计量；未拒不改正时不触发罚款，零损失时法定一倍罚款上限归零。"
    evaluateEconomicLossPenalty
    (assumptions := ["经济损失额与拟处罚款以非负整数分计量。"])
    (externalFacts := ["电网企业身份、违反第 14 条未完成收购、发电企业经济损失事实与数额、是否拒不改正。"])

@[legal_model] def art30NetworkPenaltyRule :
    LegalModel (EconomicLossPenaltyCase → EconomicLossPenaltyOutcome) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 30) "1"
      "违反本法第十六条第二款规定，经营燃气管网、热力管网的企业不准许符合入网技术标准的燃气、热力入网，造成燃气、热力生产企业经济损失的，应当承担赔偿责任，并由省级人民政府管理能源工作的部门责令限期改正；拒不改正的，处以燃气、热力生产企业经济损失额一倍以下的罚款。")
    "燃气管网、热力管网经营企业违反第 16 条第 2 款不准许达标燃气或热力入网并造成生产企业经济损失时，承担赔偿责任并由省级能源主管部门责令限期改正；拒不改正的，处经济损失额一倍以下罚款。"
    "经济损失额与拟处罚款以非负整数分计量；零损失时法定一倍罚款上限归零。"
    evaluateEconomicLossPenalty
    (assumptions := ["经济损失额与拟处罚款以非负整数分计量。"])
    (externalFacts := ["管网经营企业身份、拒绝达标燃气热力入网事实、生产企业经济损失数额、是否拒不改正。"])

@[legal_model] def art31PetroleumPenaltyRule :
    LegalModel (EconomicLossPenaltyCase → EconomicLossPenaltyOutcome) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 31) "1"
      "违反本法第十六条第三款规定，石油销售企业未按照规定将符合国家标准的生物液体燃料纳入其燃料销售体系，造成生物液体燃料生产企业经济损失的，应当承担赔偿责任，并由国务院能源主管部门或者省级人民政府管理能源工作的部门责令限期改正；拒不改正的，处以生物液体燃料生产企业经济损失额一倍以下的罚款。")
    "石油销售企业违反第 16 条第 3 款未将达标生物液体燃料纳入销售体系并造成生产企业经济损失时，承担赔偿责任并由国务院能源主管部门或省级能源主管部门责令限期改正；拒不改正的，处经济损失额一倍以下罚款。"
    "经济损失额与拟处罚款以非负整数分计量；零损失时法定一倍罚款上限归零。"
    evaluateEconomicLossPenalty
    (assumptions := ["经济损失额与拟处罚款以非负整数分计量。"])
    (externalFacts := ["石油销售企业身份、未按规定纳入达标生物液体燃料、生产企业经济损失数额、是否拒不改正。"])

theorem art29_to_31_penalty_iff (c : EconomicLossPenaltyCase) :
    ((evaluateEconomicLossPenalty c).compensationAndRectificationOrder = .established ↔
      c.isObligatedEnterprise = .established ∧
      c.breachedStatutoryDuty = .established ∧
      c.causedEconomicLoss = .established) ∧
    ((evaluateEconomicLossPenalty c).compensationAndRectificationOrder = .negated ↔
      c.isObligatedEnterprise = .negated ∨
      c.breachedStatutoryDuty = .negated ∨
      c.causedEconomicLoss = .negated) ∧
    ((evaluateEconomicLossPenalty c).fineTriggered = .established ↔
      (evaluateEconomicLossPenalty c).compensationAndRectificationOrder = .established ∧
      c.refusedToRectify = .established) ∧
    ((evaluateEconomicLossPenalty c).fineWithinOneTimesCap = .established ↔
      (evaluateEconomicLossPenalty c).fineTriggered = .established ∧
      c.proposedFineFen ≤ c.economicLossFen) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [evaluateEconomicLossPenalty, FactStatus.and_eq_established_iff]
  · simp only [evaluateEconomicLossPenalty, FactStatus.and_eq_negated_iff]
  · simp only [evaluateEconomicLossPenalty, FactStatus.and_eq_established_iff]
  · simp only [evaluateEconomicLossPenalty, FactStatus.and_eq_established_iff]
    by_cases h : c.proposedFineFen ≤ c.economicLossFen
    · simp [h, FactStatus.ofBool]
    · simp [h, FactStatus.ofBool]

theorem art29_grid_penalty_iff (c : EconomicLossPenaltyCase) :
    ((art29GridPenaltyRule.expected c).compensationAndRectificationOrder = .established ↔
      c.isObligatedEnterprise = .established ∧
      c.breachedStatutoryDuty = .established ∧
      c.causedEconomicLoss = .established) ∧
    ((art29GridPenaltyRule.expected c).fineWithinOneTimesCap = .established ↔
      (art29GridPenaltyRule.expected c).fineTriggered = .established ∧
      c.proposedFineFen ≤ c.economicLossFen) := by
  have h := art29_to_31_penalty_iff c
  exact ⟨h.1, h.2.2.2⟩

theorem art31_petroleum_penalty_iff (c : EconomicLossPenaltyCase) :
    ((art31PetroleumPenaltyRule.expected c).compensationAndRectificationOrder = .established ↔
      c.isObligatedEnterprise = .established ∧
      c.breachedStatutoryDuty = .established ∧
      c.causedEconomicLoss = .established) ∧
    ((art31PetroleumPenaltyRule.expected c).fineWithinOneTimesCap = .established ↔
      (art31PetroleumPenaltyRule.expected c).fineTriggered = .established ∧
      c.proposedFineFen ≤ c.economicLossFen) := by
  have h := art29_to_31_penalty_iff c
  exact ⟨h.1, h.2.2.2⟩

/-- 零损失边界性质：经济损失额为 0 分时，任何正数罚款（`0 < proposedFineFen`）均超出法定一倍上限。 -/
theorem art29_to_31_zero_loss_rejects_positive_fine (c : EconomicLossPenaltyCase)
    (hZero : c.economicLossFen = 0) (hPos : 0 < c.proposedFineFen) :
    (evaluateEconomicLossPenalty c).fineWithinOneTimesCap = .negated := by
  -- 仅复用审计中的数额上限，不由金额倒推损失事实。
  have hNotLe : ¬(c.proposedFineFen ≤ c.economicLossFen) := by
    rw [hZero]
    exact (CnLaw.Findings.NationalAudit.Ecological.renewableEnergy_art29_to_31_zero_loss_collapse
      c.proposedFineFen hPos).2
  simp [evaluateEconomicLossPenalty, hNotLe, FactStatus.ofBool, FactStatus.and_negated]

/-! ## 第八章：附则（第 32 至 33 条） -/

/-- 第 32 条界定的四项法定用语。 -/
@[legal_model, legal_non_action] inductive StatutoryTerm where
  | biomassEnergy
  | independentRenewablePowerSystem
  | energyCrops
  | bioLiquidFuel
  deriving DecidableEq, Repr

/-- 第 32 条四项法定用语的实质构成要件核验结构。 -/
@[legal_model] structure TermQualificationCase where
  fromNaturalPlantsManureOrOrganicWaste : FactStatus
  disconnectedFromGrid : FactStatus
  standaloneRenewablePowerSystem : FactStatus
  speciallyCultivatedForEnergyRawMaterial : FactStatus
  isHerbaceousOrWoodyPlant : FactStatus
  producedFromBiomassResources : FactStatus
  isLiquidFuelSuchAsMethanolEthanolBiodiesel : FactStatus

@[legal_model] structure TermQualificationOutcome where
  isBiomassEnergy : FactStatus
  isIndependentSystem : FactStatus
  isEnergyCrop : FactStatus
  isBioLiquidFuel : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art32DefinitionsRule :
    LegalModel (TermQualificationCase → TermQualificationOutcome) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 32) "1"
      "本法中下列用语的含义：\n（一）生物质能，是指利用自然界的植物、粪便以及城乡有机废物转化成的能源。\n（二）可再生能源独立电力系统，是指不与电网连接的单独运行的可再生能源电力系统。\n（三）能源作物，是指经专门种植，用以提供能源原料的草本和木本植物。\n（四）生物液体燃料，是指利用生物质资源生产的甲醇、乙醇和生物柴油等液体燃料。")
    "第 32 条分别界定生物质能、可再生能源独立电力系统、能源作物和生物液体燃料的法定外延。"
    "各定义项独立判断；第（四）项中“甲醇、乙醇和生物柴油等”保留开放液体燃料外延，但须源自生物质资源。"
    (fun c =>
      ⟨c.fromNaturalPlantsManureOrOrganicWaste,
       c.disconnectedFromGrid.and c.standaloneRenewablePowerSystem,
       c.speciallyCultivatedForEnergyRawMaterial.and c.isHerbaceousOrWoodyPlant,
       c.producedFromBiomassResources.and c.isLiquidFuelSuchAsMethanolEthanolBiodiesel⟩)
    (externalFacts := ["原料来源、是否与电网断开单独运行、是否专门种植草本或木本植物、是否属生物质液体燃料。"])

theorem art32_definitions_iff (c : TermQualificationCase) :
    ((art32DefinitionsRule.expected c).isIndependentSystem = .established ↔
      c.disconnectedFromGrid = .established ∧ c.standaloneRenewablePowerSystem = .established) ∧
    ((art32DefinitionsRule.expected c).isEnergyCrop = .established ↔
      c.speciallyCultivatedForEnergyRawMaterial = .established ∧
      c.isHerbaceousOrWoodyPlant = .established) ∧
    ((art32DefinitionsRule.expected c).isBioLiquidFuel = .established ↔
      c.producedFromBiomassResources = .established ∧
      c.isLiquidFuelSuchAsMethanolEthanolBiodiesel = .established) := by
  simp only [art32DefinitionsRule, LegalModel.literal, FactStatus.and_eq_established_iff, iff_self, and_self]

/-- 第 33 条原法施行日（2006-01-01）与 2009 修正决定施行日（2010-04-01）精确公历分期结果。 -/
@[legal_model] structure Art33CalendarResult where
  validCalendarDate : Bool
  lawInForce : Bool
  in2005OriginalWindow : Bool
  in2009AmendedEdition : Bool
  deriving DecidableEq, Repr

/-- 第 33 条精确公历分期模型（以 `Ymd.ofDay?` 拒绝非法公历日期）。 -/
@[legal_model] def art33CalendarPhases : LegalModel (Nat → Art33CalendarResult) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 33) "1"
      "本法自2006年1月1日起施行。")
    "《中华人民共和国可再生能源法》自 2006 年 1 月 1 日起施行；2009 年 12 月 26 日修正决定自 2010 年 4 月 1 日起施行，将 20060101 至 20100331 划为原版施行窗口、20100401 起划为 2009 修正版施行窗口，非法公历日期一律返回 false。"
    "第 33 条正文保留 2006-01-01 原施行日，修正决定自 2010-04-01 施行；仅刻画公历时间分期，不替代个案溯及力判断。"
    (fun ymd =>
      let valid := (Ymd.ofDay? ymd).isSome
      let inForce := valid && decide (20060101 ≤ ymd)
      let in2005 := valid && decide (20060101 ≤ ymd ∧ ymd < 20100401)
      let in2009 := valid && decide (20100401 ≤ ymd)
      ⟨valid, inForce, in2005, in2009⟩)
    (methods := [.literal, .historical])
    (assumptions := ["日期输入为 YYYYMMDD 整数并经 `CnLaw.TimePeriod.Ymd.ofDay?` 公历合法性校验。"])

theorem art33_calendar_partition_iff (ymd : Nat) :
    ((art33CalendarPhases.expected ymd).validCalendarDate = (Ymd.ofDay? ymd).isSome) ∧
    ((art33CalendarPhases.expected ymd).lawInForce = true ↔
      (Ymd.ofDay? ymd).isSome = true ∧ 20060101 ≤ ymd) ∧
    ((art33CalendarPhases.expected ymd).in2005OriginalWindow = true ↔
      (Ymd.ofDay? ymd).isSome = true ∧ 20060101 ≤ ymd ∧ ymd < 20100401) ∧
    ((art33CalendarPhases.expected ymd).in2009AmendedEdition = true ↔
      (Ymd.ofDay? ymd).isSome = true ∧ 20100401 ≤ ymd) ∧
    ((art33CalendarPhases.expected ymd).lawInForce = true ↔
      (art33CalendarPhases.expected ymd).in2005OriginalWindow = true ∨
      (art33CalendarPhases.expected ymd).in2009AmendedEdition = true) ∧
    ¬((art33CalendarPhases.expected ymd).in2005OriginalWindow = true ∧
      (art33CalendarPhases.expected ymd).in2009AmendedEdition = true) := by
  refine ⟨rfl, ?_, ?_, ?_, ?_, ?_⟩
  · simp [art33CalendarPhases, LegalModel.literal]
  · simp [art33CalendarPhases, LegalModel.literal]
  · simp [art33CalendarPhases, LegalModel.literal]
  · simp only [art33CalendarPhases, LegalModel.literal, Bool.and_eq_true, decide_eq_true_eq]
    constructor
    · intro ⟨hv, hge⟩
      by_cases hlt : ymd < 20100401
      · exact Or.inl ⟨hv, hge, hlt⟩
      · exact Or.inr ⟨hv, Nat.le_of_not_lt hlt⟩
    · rintro (⟨hv, hge, _⟩ | ⟨hv, hge⟩)
      · exact ⟨hv, hge⟩
      · exact ⟨hv, Nat.le_trans (by decide : 20060101 ≤ 20100401) hge⟩
  · simp only [art33CalendarPhases, LegalModel.literal, Bool.and_eq_true, decide_eq_true_eq]
    rintro ⟨⟨_, _, hlt⟩, ⟨_, hge⟩⟩
    exact Nat.not_lt_of_ge hge hlt

example :
    (art33CalendarPhases.expected 20051231).lawInForce = false ∧
    (art33CalendarPhases.expected 20060101).in2005OriginalWindow = true ∧
    (art33CalendarPhases.expected 20060229).validCalendarDate = false ∧
    (art33CalendarPhases.expected 20100331).in2005OriginalWindow = true ∧
    (art33CalendarPhases.expected 20100401).in2009AmendedEdition = true ∧
    (evaluateEconomicLossPenalty ⟨.established, .established, .established, 1000, .established, 1000⟩).fineWithinOneTimesCap = .established ∧
    (evaluateEconomicLossPenalty ⟨.established, .established, .established, 1000, .established, 1001⟩).fineWithinOneTimesCap = .negated := by
  decide

/-! ## 逐条机器核验投影（第 28 至 33 条） -/

@[legal_model] def art28GroundsModel : LegalModel (List OfficialMisconductGround) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 28) "1"
    "国务院能源主管部门和县级以上地方人民政府管理能源工作的部门和其他有关部门在可再生能源开发利用监督管理工作中，违反本法规定，有下列行为之一的，由本级人民政府或者上级人民政府有关部门责令改正，对负有责任的主管人员和其他直接责任人员依法给予行政处分；构成犯罪的，依法追究刑事责任：\n（一）不依法作出行政许可决定的；\n（二）发现违法行为不予查处的；\n（三）有不依法履行监督管理职责的其他行为的。").literalModel
    "第 28 条明列监督管理部门三类违法失职行为。"
    "上游 S014.i_58 遗漏了句首 53 字与第（一）至（三）项正文，故本明列映射保留完整逐字绑定供人工审阅，不伪造子项投影。"
    [.unlawfulLicensingDecision, .failureToInvestigateViolation, .otherSupervisionDereliction]

@[legal_model] def art28GroundsMapping : LegalModel.EnumerationMapping art28GroundsModel :=
  art28GroundsModel.mapAtoms [
    ("不依法作出行政许可决定的", .unlawfulLicensingDecision),
    ("发现违法行为不予查处的", .failureToInvestigateViolation),
    ("有不依法履行监督管理职责的其他行为的", .otherSupervisionDereliction)]

@[legal_model] def art32TermsModel : LegalModel (List StatutoryTerm) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 32) "1"
    "本法中下列用语的含义：\n（一）生物质能，是指利用自然界的植物、粪便以及城乡有机废物转化成的能源。\n（二）可再生能源独立电力系统，是指不与电网连接的单独运行的可再生能源电力系统。\n（三）能源作物，是指经专门种植，用以提供能源原料的草本和木本植物。\n（四）生物液体燃料，是指利用生物质资源生产的甲醇、乙醇和生物柴油等液体燃料。").literalModel
    "第 32 条明列本法界定的四项专门用语。"
    "仅核对第 32 条四项用语的明列范围。"
    [.biomassEnergy, .independentRenewablePowerSystem, .energyCrops, .bioLiquidFuel]

@[legal_model] def art32TermsMapping : LegalModel.EnumerationMapping art32TermsModel :=
  art32TermsModel.mapAtoms [
    ("生物质能", .biomassEnergy),
    ("可再生能源独立电力系统", .independentRenewablePowerSystem),
    ("能源作物", .energyCrops),
    ("生物液体燃料", .bioLiquidFuel)]

@[legal_model, legal_non_action] inductive LiabilitySupplementaryClause where
  | art28p1SubjectLead
  | art28p1SanctionStem
  | gridPurchaseBreach
  | networkAccessBreach
  | petroleumInclusionBreach
  | generatorLoss
  | networkProducerLoss
  | fuelProducerLoss
  | compensation
  | powerRegulatorOrder
  | provincialEnergyOrder
  | nationalOrProvincialEnergyOrder
  | refusal
  | art29p1GridPenalty
  | art30p1GasHeatPenalty
  | art31p1PetroleumPenalty
  | art32p1TermsHeader
  | art32p1BiomassDef
  | art32p1IndependentSystemDef
  | art32p1EnergyCropDef
  | art32p1BioLiquidDef
  | art33p1EffectiveDate
  deriving DecidableEq, Repr

/-- 第 28 条句首 53 字（上游 `S014.i_58` 遗漏此段，保留逐字映射而不声明伪投影）。 -/
@[legal_model] def art28p1LeadModel : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 28) "1"
    "国务院能源主管部门和县级以上地方人民政府管理能源工作的部门和其他有关部门在可再生能源开发利用监督管理工作中，").literalModel
    "第 28 条句首限定责任主体与监督管理工作场景。"
    "上游 S014.i_58 仅将该主体提取入 who 而未保留在 quote 中，故此处保留原文词义映射不声明投影。"
    [.art28p1SubjectLead]

@[legal_model] def art28p1LeadMapping : LegalModel.EnumerationMapping art28p1LeadModel :=
  art28p1LeadModel.mapSingleExplicit
    "国务院能源主管部门和县级以上地方人民政府管理能源工作的部门和其他有关部门在可再生能源开发利用监督管理工作中，"
    [.art28p1SubjectLead]

@[legal_model] def art28p1StemModel : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 28) "1"
    "违反本法规定，有下列行为之一的，由本级人民政府或者上级人民政府有关部门责令改正，对负有责任的主管人员和其他直接责任人员依法给予行政处分；构成犯罪的，依法追究刑事责任：").literalModel
    "第 28 条主干句规定责令改正、行政处分与构成犯罪追究刑事责任的法律后果。"
    "与上游 S014.i_58 核对主干引文及责任后果；三项子目因上游截断未纳入投影。"
    [.art28p1SanctionStem]

@[legal_model] def art28p1StemMapping : LegalModel.EnumerationMapping art28p1StemModel :=
  art28p1StemModel.mapSingleExplicit
    "违反本法规定，有下列行为之一的，由本级人民政府或者上级人民政府有关部门责令改正，对负有责任的主管人员和其他直接责任人员依法给予行政处分；构成犯罪的，依法追究刑事责任："
    [.art28p1SanctionStem]

@[norm_projection] def art28p1StemProjection : LegalModel.EnumerationProjection art28p1StemModel :=
  art28p1StemMapping.statement .penalty "国务院能源主管部门和县级以上地方人民政府管理能源工作的部门和其他有关部门"
    (decode := art28p1StemMapping.decodeExact
      "由本级人民政府或者上级人民政府有关部门责令改正，对负有责任的主管人员和其他直接责任人员依法给予行政处分；构成犯罪的，依法追究刑事责任"
      "违反本法规定，有下列行为之一的，由本级人民政府或者上级人民政府有关部门责令改正，对负有责任的主管人员和其他直接责任人员依法给予行政处分；构成犯罪的，依法追究刑事责任：")
    (prerequisites := ["在可再生能源开发利用监督管理工作中违反本法规定", "有列举行为之一"])
    (territorialScope := some "行政处分或刑事责任")

/-- 三条抽取记录共用简写格式。保留输入中的赔偿、机关和拒改文字，
由本款词表补回省略部分。复原后须与引文逐字相同，再按六段解码。 -/
@[legal_auxiliary "仅供第 29 至 31 条投影复用的简写还原与逐字校验，不作法律判断"]
private def decodeLossPenalty {α : Type} {model : LegalModel (List α)}
    (mapping : LegalModel.EnumerationMapping model) (text : String) : Option (List α) := do
  let [breach, loss, compensation, order, refusal, fine] := mapping.entries.map Prod.fst
    | none
  let stem ← text.dropSuffix? "处以罚款"
  let restored := breach ++ loss ++ "应当" ++ stem.toString ++ fine
  guard (restored == model.reading.source.quotation)
  mapping.decodeChain [breach, loss, compensation, order, refusal] restored

@[legal_model] def art29p1Model : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 29) "1"
    "违反本法第十四条规定，电网企业未按照规定完成收购可再生能源电量，造成可再生能源发电企业经济损失的，应当承担赔偿责任，并由国家电力监管机构责令限期改正；拒不改正的，处以可再生能源发电企业经济损失额一倍以下的罚款。").literalModel
    "第 29 条规定电网企业未按规定完成收购造成经济损失的赔偿、限期改正与拒不改正一倍以下罚款。"
    "仅核对第 29 条第 1 款规范。"
    [.gridPurchaseBreach, .generatorLoss, .compensation,
     .powerRegulatorOrder, .refusal, .art29p1GridPenalty]

@[legal_model] def art29p1Mapping : LegalModel.EnumerationMapping art29p1Model :=
  art29p1Model.mapAtoms [
    ("违反本法第十四条规定，电网企业未按照规定完成收购可再生能源电量，", .gridPurchaseBreach),
    ("造成可再生能源发电企业经济损失的，", .generatorLoss),
    ("应当承担赔偿责任，", .compensation),
    ("并由国家电力监管机构责令限期改正；", .powerRegulatorOrder),
    ("拒不改正的，", .refusal),
    ("处以可再生能源发电企业经济损失额一倍以下的罚款。", .art29p1GridPenalty)]

@[norm_projection] def art29p1Projection : LegalModel.EnumerationProjection art29p1Model :=
  art29p1Mapping.statement .penalty "电网企业"
    (decode := decodeLossPenalty art29p1Mapping)
    (prerequisites := ["违反本法第十四条规定", "未按照规定完成收购可再生能源电量", "造成可再生能源发电企业经济损失"])
    (territorialScope := some "赔偿责任及罚款")
    (proceduralTiming := some "拒不改正时处以罚款")
    (quantityConstraint := some "经济损失额一倍以下的罚款")

@[legal_model] def art30p1Model : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 30) "1"
    "违反本法第十六条第二款规定，经营燃气管网、热力管网的企业不准许符合入网技术标准的燃气、热力入网，造成燃气、热力生产企业经济损失的，应当承担赔偿责任，并由省级人民政府管理能源工作的部门责令限期改正；拒不改正的，处以燃气、热力生产企业经济损失额一倍以下的罚款。").literalModel
    "第 30 条规定燃气管网、热力管网经营企业拒收达标燃气热力造成经济损失的赔偿、限期改正与拒不改正一倍以下罚款。"
    "仅核对第 30 条第 1 款规范。"
    [.networkAccessBreach, .networkProducerLoss, .compensation,
     .provincialEnergyOrder, .refusal, .art30p1GasHeatPenalty]

@[legal_model] def art30p1Mapping : LegalModel.EnumerationMapping art30p1Model :=
  art30p1Model.mapAtoms [
    ("违反本法第十六条第二款规定，经营燃气管网、热力管网的企业不准许符合入网技术标准的燃气、热力入网，", .networkAccessBreach),
    ("造成燃气、热力生产企业经济损失的，", .networkProducerLoss),
    ("应当承担赔偿责任，", .compensation),
    ("并由省级人民政府管理能源工作的部门责令限期改正；", .provincialEnergyOrder),
    ("拒不改正的，", .refusal),
    ("处以燃气、热力生产企业经济损失额一倍以下的罚款。", .art30p1GasHeatPenalty)]

@[norm_projection] def art30p1Projection : LegalModel.EnumerationProjection art30p1Model :=
  art30p1Mapping.statement .penalty "经营燃气管网、热力管网的企业"
    (decode := decodeLossPenalty art30p1Mapping)
    (prerequisites := ["违反本法第十六条第二款规定", "不准许符合入网技术标准的燃气、热力入网", "造成燃气、热力生产企业经济损失"])
    (territorialScope := some "赔偿责任及罚款")
    (proceduralTiming := some "拒不改正时处以罚款")
    (quantityConstraint := some "经济损失额一倍以下的罚款")

@[legal_model] def art31p1Model : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 31) "1"
    "违反本法第十六条第三款规定，石油销售企业未按照规定将符合国家标准的生物液体燃料纳入其燃料销售体系，造成生物液体燃料生产企业经济损失的，应当承担赔偿责任，并由国务院能源主管部门或者省级人民政府管理能源工作的部门责令限期改正；拒不改正的，处以生物液体燃料生产企业经济损失额一倍以下的罚款。").literalModel
    "第 31 条规定石油销售企业未纳入达标生物液体燃料造成经济损失的赔偿、限期改正与拒不改正一倍以下罚款。"
    "仅核对第 31 条第 1 款规范。"
    [.petroleumInclusionBreach, .fuelProducerLoss, .compensation,
     .nationalOrProvincialEnergyOrder, .refusal, .art31p1PetroleumPenalty]

@[legal_model] def art31p1Mapping : LegalModel.EnumerationMapping art31p1Model :=
  art31p1Model.mapAtoms [
    ("违反本法第十六条第三款规定，石油销售企业未按照规定将符合国家标准的生物液体燃料纳入其燃料销售体系，", .petroleumInclusionBreach),
    ("造成生物液体燃料生产企业经济损失的，", .fuelProducerLoss),
    ("应当承担赔偿责任，", .compensation),
    ("并由国务院能源主管部门或者省级人民政府管理能源工作的部门责令限期改正；", .nationalOrProvincialEnergyOrder),
    ("拒不改正的，", .refusal),
    ("处以生物液体燃料生产企业经济损失额一倍以下的罚款。", .art31p1PetroleumPenalty)]

@[norm_projection] def art31p1Projection : LegalModel.EnumerationProjection art31p1Model :=
  art31p1Mapping.statement .penalty "石油销售企业"
    (decode := decodeLossPenalty art31p1Mapping)
    (prerequisites := ["违反本法第十六条第三款规定", "未按照规定将符合国家标准的生物液体燃料纳入其燃料销售体系", "造成生物液体燃料生产企业经济损失"])
    (territorialScope := some "赔偿责任及罚款")
    (proceduralTiming := some "拒不改正时处以罚款")
    (quantityConstraint := some "经济损失额一倍以下的罚款")

@[legal_model] def art32p1HeaderModel : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 32) "1"
    "本法中下列用语的含义：").literalModel
    "第 32 条引言句引入本法四项法定用语定义。"
    "仅核对第 32 条第 1 款引言句。"
    [.art32p1TermsHeader]

@[legal_model] def art32p1HeaderMapping : LegalModel.EnumerationMapping art32p1HeaderModel :=
  art32p1HeaderModel.mapSingleExplicit "本法中下列用语的含义：" [.art32p1TermsHeader]

@[norm_projection] def art32p1HeaderProjection : LegalModel.EnumerationProjection art32p1HeaderModel :=
  art32p1HeaderMapping.statement .composition "本法"
    (decode := art32p1HeaderMapping.decodeExact
      "界定生物质能、可再生能源独立电力系统、能源作物、生物液体燃料的含义"
      "本法中下列用语的含义：")

@[legal_model] def art32p1BiomassModel : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 32) "1"
    "生物质能，是指利用自然界的植物、粪便以及城乡有机废物转化成的能源。").literalModel
    "第 32 条第（一）项界定生物质能含义。"
    "仅核对第 32 条生物质能定义句。"
    [.art32p1BiomassDef]

@[legal_model] def art32p1BiomassMapping : LegalModel.EnumerationMapping art32p1BiomassModel :=
  art32p1BiomassModel.mapSingleExplicit
    "生物质能，是指利用自然界的植物、粪便以及城乡有机废物转化成的能源。"
    [.art32p1BiomassDef]

@[norm_projection] def art32p1BiomassProjection : LegalModel.EnumerationProjection art32p1BiomassModel :=
  art32p1BiomassMapping.statement .composition "生物质能"
    (decode := art32p1BiomassMapping.decodeExact
      "是指利用自然界的植物、粪便以及城乡有机废物转化成的能源"
      "生物质能，是指利用自然界的植物、粪便以及城乡有机废物转化成的能源。")

@[legal_model] def art32p1IndepModel : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 32) "1"
    "可再生能源独立电力系统，是指不与电网连接的单独运行的可再生能源电力系统。").literalModel
    "第 32 条第（二）项界定可再生能源独立电力系统含义。"
    "仅核对第 32 条可再生能源独立电力系统定义句。"
    [.art32p1IndependentSystemDef]

@[legal_model] def art32p1IndepMapping : LegalModel.EnumerationMapping art32p1IndepModel :=
  art32p1IndepModel.mapSingleExplicit
    "可再生能源独立电力系统，是指不与电网连接的单独运行的可再生能源电力系统。"
    [.art32p1IndependentSystemDef]

@[norm_projection] def art32p1IndepProjection : LegalModel.EnumerationProjection art32p1IndepModel :=
  art32p1IndepMapping.statement .composition "可再生能源独立电力系统"
    (decode := art32p1IndepMapping.decodeExact
      "是指不与电网连接的单独运行的可再生能源电力系统"
      "可再生能源独立电力系统，是指不与电网连接的单独运行的可再生能源电力系统。")

@[legal_model] def art32p1CropModel : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 32) "1"
    "能源作物，是指经专门种植，用以提供能源原料的草本和木本植物。").literalModel
    "第 32 条第（三）项界定能源作物含义。"
    "仅核对第 32 条能源作物定义句。"
    [.art32p1EnergyCropDef]

@[legal_model] def art32p1CropMapping : LegalModel.EnumerationMapping art32p1CropModel :=
  art32p1CropModel.mapSingleExplicit
    "能源作物，是指经专门种植，用以提供能源原料的草本和木本植物。"
    [.art32p1EnergyCropDef]

@[norm_projection] def art32p1CropProjection : LegalModel.EnumerationProjection art32p1CropModel :=
  art32p1CropMapping.statement .composition "能源作物"
    (decode := art32p1CropMapping.decodeExact
      "是指经专门种植，用以提供能源原料的草本和木本植物"
      "能源作物，是指经专门种植，用以提供能源原料的草本和木本植物。")

@[legal_model] def art32p1FuelModel : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 32) "1"
    "生物液体燃料，是指利用生物质资源生产的甲醇、乙醇和生物柴油等液体燃料。").literalModel
    "第 32 条第（四）项界定生物液体燃料含义。"
    "仅核对第 32 条生物液体燃料定义句。"
    [.art32p1BioLiquidDef]

@[legal_model] def art32p1FuelMapping : LegalModel.EnumerationMapping art32p1FuelModel :=
  art32p1FuelModel.mapSingleExplicit
    "生物液体燃料，是指利用生物质资源生产的甲醇、乙醇和生物柴油等液体燃料。"
    [.art32p1BioLiquidDef]

@[norm_projection] def art32p1FuelProjection : LegalModel.EnumerationProjection art32p1FuelModel :=
  art32p1FuelMapping.statement .composition "生物液体燃料"
    (decode := art32p1FuelMapping.decodeExact
      "是指利用生物质资源生产的甲醇、乙醇和生物柴油等液体燃料"
      "生物液体燃料，是指利用生物质资源生产的甲醇、乙醇和生物柴油等液体燃料。")

@[legal_model] def art33p1Model : LegalModel (List LiabilitySupplementaryClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_014", "2009-12-26"⟩ (.ordinary 33) "1"
    "本法自2006年1月1日起施行。").literalModel
    "第 33 条载明本法原施行日为 2006 年 1 月 1 日。"
    "仅核对第 33 条第 1 款规范；2009 年修正决定施行日（2010-04-01）由上文公历分期模型一并刻画。"
    [.art33p1EffectiveDate]

@[legal_model] def art33p1Mapping : LegalModel.EnumerationMapping art33p1Model :=
  art33p1Model.mapSingleExplicit "本法自2006年1月1日起施行。" [.art33p1EffectiveDate]

@[norm_projection] def art33p1Projection : LegalModel.EnumerationProjection art33p1Model :=
  art33p1Mapping.statement .effect "本法"
    (decode := art33p1Mapping.decodeExact
      "自2006年1月1日起施行"
      "本法自2006年1月1日起施行。")
    (proceduralTiming := some "2006年1月1日")

/-! ## 第 29 至 31 条：对指定机关审查责令限期改正的依据

只问本条是否列明该机关并已触发改正义务。拒改事实针对依法作出的命令另核，
不能因正在查询另一机关就否定赔偿或罚款。机关名称按修正文本，机构承继另核。
-/

@[legal_model] structure OrderIssuerFacts where
  nationalPowerRegulator : FactStatus
  stateCouncilEnergyDepartment : FactStatus
  provincialEnergyDepartment : FactStatus

/-- 由已映射的改正分句选择机关。第 31 条两种资格择一即足。 -/
@[legal_model] def listedIssuer (clauses : List LiabilitySupplementaryClause)
    (issuer : OrderIssuerFacts) : FactStatus :=
  if .powerRegulatorOrder ∈ clauses then issuer.nationalPowerRegulator
  else if .provincialEnergyOrder ∈ clauses then issuer.provincialEnergyDepartment
  else if .nationalOrProvincialEnergyOrder ∈ clauses then
    issuer.stateCouncilEnergyDepartment.or issuer.provincialEnergyDepartment
  else .negated

@[legal_model] def art29OrderRule :
    LegalModel (EconomicLossPenaltyCase → OrderIssuerFacts → FactStatus) :=
  LegalModel.literal art29GridPenaltyRule.reading.source
    "第 29 条责令限期改正须满足本条赔偿与改正的共同要件，且所查机关在本条列明范围内。"
    "仅判断本条列名及触发条件，不推定已经发令或确定罚款机关。"
    (fun c i => (art29GridPenaltyRule.expected c).compensationAndRectificationOrder.and
      (listedIssuer art29p1Model.expected i))
    (externalFacts := ["企业身份、对应违法行为与相应生产企业经济损失的因果事实、所查机关的法定身份。"])

theorem art29_order_status (c : EconomicLossPenaltyCase) (i : OrderIssuerFacts) :
    art29OrderRule.expected c i =
      (c.isObligatedEnterprise.and (c.breachedStatutoryDuty.and c.causedEconomicLoss)).and
        i.nationalPowerRegulator := by
  rfl

@[legal_model] def art30OrderRule :
    LegalModel (EconomicLossPenaltyCase → OrderIssuerFacts → FactStatus) :=
  LegalModel.literal art30NetworkPenaltyRule.reading.source
    "第 30 条责令限期改正须满足本条赔偿与改正的共同要件，且所查机关在本条列明范围内。"
    "仅判断本条列名及触发条件，不推定已经发令或确定罚款机关。"
    (fun c i => (art30NetworkPenaltyRule.expected c).compensationAndRectificationOrder.and
      (listedIssuer art30p1Model.expected i))
    (externalFacts := ["企业身份、对应违法行为与相应生产企业经济损失的因果事实、所查机关的法定身份。"])

theorem art30_order_status (c : EconomicLossPenaltyCase) (i : OrderIssuerFacts) :
    art30OrderRule.expected c i =
      (c.isObligatedEnterprise.and (c.breachedStatutoryDuty.and c.causedEconomicLoss)).and
        i.provincialEnergyDepartment := by
  rfl

@[legal_model] def art31OrderRule :
    LegalModel (EconomicLossPenaltyCase → OrderIssuerFacts → FactStatus) :=
  LegalModel.literal art31PetroleumPenaltyRule.reading.source
    "第 31 条责令限期改正须满足本条赔偿与改正的共同要件，且所查机关在本条列明范围内。"
    "仅判断本条列名及触发条件，不推定已经发令或确定罚款机关。"
    (fun c i => (art31PetroleumPenaltyRule.expected c).compensationAndRectificationOrder.and
      (listedIssuer art31p1Model.expected i))
    (externalFacts := ["企业身份、对应违法行为与相应生产企业经济损失的因果事实、所查机关的法定身份。"])

theorem art31_order_status (c : EconomicLossPenaltyCase) (i : OrderIssuerFacts) :
    art31OrderRule.expected c i =
      (c.isObligatedEnterprise.and (c.breachedStatutoryDuty.and c.causedEconomicLoss)).and
        (i.stateCouncilEnergyDepartment.or i.provincialEnergyDepartment) := by
  rfl

/-- 同一候选机关在两条下的差别，即使省级身份待核，中央资格也足以满足第 31 条。 -/
theorem art30_art31_order_separation (c : EconomicLossPenaltyCase)
    (h₁ : c.isObligatedEnterprise = .established)
    (h₂ : c.breachedStatutoryDuty = .established)
    (h₃ : c.causedEconomicLoss = .established)
    (power province : FactStatus) :
    art30OrderRule.expected c ⟨power, .established, province⟩ = province ∧
    art31OrderRule.expected c ⟨power, .established, province⟩ = .established := by
  rw [art30_order_status, art31_order_status, h₁, h₂, h₃]
  cases province <;> constructor <;> rfl

/-- 拒改及限额结论逐一刻画否定分支，与肯定判据合用保留待核。 -/
theorem art29_to_31_fine_negative_iff (c : EconomicLossPenaltyCase) :
    ((evaluateEconomicLossPenalty c).fineTriggered = .negated ↔
      c.isObligatedEnterprise = .negated ∨ c.breachedStatutoryDuty = .negated ∨
      c.causedEconomicLoss = .negated ∨ c.refusedToRectify = .negated) ∧
    ((evaluateEconomicLossPenalty c).fineWithinOneTimesCap = .negated ↔
      c.isObligatedEnterprise = .negated ∨ c.breachedStatutoryDuty = .negated ∨
      c.causedEconomicLoss = .negated ∨ c.refusedToRectify = .negated ∨
      c.economicLossFen < c.proposedFineFen) := by
  by_cases h : c.proposedFineFen ≤ c.economicLossFen
  · simp [evaluateEconomicLossPenalty, FactStatus.and_eq_negated_iff, FactStatus.ofBool,
      h, Nat.not_lt_of_ge h, or_assoc]
  · simp [evaluateEconomicLossPenalty, FactStatus.and_eq_negated_iff, FactStatus.ofBool,
      h, Nat.lt_of_not_ge h, or_assoc]

/-- 即使拒改待核，超出一分仍排除。等额时完整保留拒改状态。 -/
theorem art29_to_31_one_fen_boundary (c : EconomicLossPenaltyCase)
    (enterprise : c.isObligatedEnterprise = .established)
    (breach : c.breachedStatutoryDuty = .established)
    (loss : c.causedEconomicLoss = .established) :
    (evaluateEconomicLossPenalty { c with proposedFineFen := c.economicLossFen }).fineWithinOneTimesCap =
      c.refusedToRectify ∧
    (evaluateEconomicLossPenalty { c with proposedFineFen := c.economicLossFen + 1 }).fineWithinOneTimesCap =
      .negated := by
  have over : ¬ (c.economicLossFen + 1 ≤ c.economicLossFen) :=
    Nat.not_le_of_lt (Nat.lt_succ_self _)
  simp [evaluateEconomicLossPenalty, enterprise, breach, loss, over, FactStatus.ofBool,
    FactStatus.established_and, FactStatus.and_established, FactStatus.and_negated]

/-- 存在不超限的正额方案恰需共同要件、拒改及正损失额。不指定实际罚额。 -/
theorem art29_to_31_positive_fine_exists (c : EconomicLossPenaltyCase) :
    (∃ amountFen : Nat, 0 < amountFen ∧
      (evaluateEconomicLossPenalty { c with proposedFineFen := amountFen }).fineWithinOneTimesCap =
        .established) ↔
      c.isObligatedEnterprise = .established ∧ c.breachedStatutoryDuty = .established ∧
      c.causedEconomicLoss = .established ∧ c.refusedToRectify = .established ∧
      0 < c.economicLossFen := by
  constructor
  · rintro ⟨a, ha, cap⟩
    obtain ⟨fine, le⟩ := (art29_to_31_penalty_iff { c with proposedFineFen := a }).2.2.2.mp cap
    simp only [evaluateEconomicLossPenalty, FactStatus.and_eq_established_iff] at fine
    exact ⟨fine.1.1, fine.1.2.1, fine.1.2.2, fine.2, Nat.lt_of_lt_of_le ha le⟩
  · rintro ⟨enterprise, breach, loss, refusal, pos⟩
    exact ⟨c.economicLossFen, pos,
      (art29_to_31_one_fen_boundary c enterprise breach loss).1.trans refusal⟩

example :
    let c : EconomicLossPenaltyCase :=
      ⟨.established, .established, .established, 1, .undetermined, 1⟩
    let i : OrderIssuerFacts := ⟨.negated, .established, .undetermined⟩
    art29OrderRule.expected c i = .negated ∧
    art30OrderRule.expected c i = .undetermined ∧
    art31OrderRule.expected c i = .established ∧
    (evaluateEconomicLossPenalty c).fineWithinOneTimesCap = .undetermined ∧
    (evaluateEconomicLossPenalty { c with proposedFineFen := 2 }).fineWithinOneTimesCap =
      .negated := by decide

example :
    let c : EconomicLossPenaltyCase :=
      ⟨.established, .established, .negated, 0, .established, 0⟩
    art30OrderRule.expected c ⟨.negated, .negated, .established⟩ = .negated ∧
    (evaluateEconomicLossPenalty c).fineTriggered = .negated := by decide

-- 零额上限排除正数方案，不能据此把损失事实待核改成否定。
example :
    let c : EconomicLossPenaltyCase :=
      ⟨.established, .established, .undetermined, 0, .established, 1⟩
    art30OrderRule.expected c ⟨.negated, .negated, .established⟩ = .undetermined ∧
    (evaluateEconomicLossPenalty c).fineTriggered = .undetermined ∧
    (evaluateEconomicLossPenalty c).fineWithinOneTimesCap = .negated := by decide

end CnLaw.Semantics.Ecology.RenewableEnergy.LiabilityAndSupplementary
