import CnLaw.Semantics.Administrative.Preschool.FundingAndFees
import CnLaw.Semantics.Administrative.Preschool.FiscalOversight
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 学前教育普惠身份、收费监管与经费缺口的证据边界

[《中华人民共和国学前教育法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html)（2025-06-01 起施行的版本）。
区分申请路径、普惠服务义务与指导价依据。再从经费标准的制定和落实追到限期改正与处分，单独核对收费标准权限、成本调查和民办园年度报告。
-/

namespace CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence
open CnLaw.Organization
open CnLaw.Semantics.Administrative.Preschool.FundingAndFees
open CnLaw.Organization.FactStatus

theorem service_excluded_iff (k : Provider → FactStatus) :
    service.expected k = .negated ↔ k .publicGarden = .negated ∧ k .inclusivePrivate = .negated := by
  unfold service
  dsimp only
  cases k .publicGarden <;> cases k .inclusivePrivate <;> decide

theorem application_excluded_iff (n c a : FactStatus) (m : Option Maker) :
    (recognition.expected n c m a).1 = .negated ↔ n = .negated ∨ c = .negated :=
  and_eq_negated_iff n c

theorem guidance_excluded_iff (k : Provider → FactStatus) :
    guidance.expected k = .negated ↔ k .inclusivePrivate = .negated := by
  unfold guidance
  dsimp only
  cases k .publicGarden <;> cases k .inclusivePrivate <;> decide

theorem public_service_without_private_guidance (k : Provider → FactStatus) :
    (service.expected k = .established ∧ guidance.expected k = .negated) ↔
      k .publicGarden = .established ∧ k .inclusivePrivate = .negated := by
  rw [service_iff, guidance_excluded_iff]
  cases k .publicGarden <;> cases k .inclusivePrivate <;> decide

theorem funding_failed_iff (x : Standard → Record) :
    funding.expected x = .negated ↔
      ((x .appropriation).adopted = .negated ∨ (x .appropriation).implemented = .negated) ∧
      ((x .operating).adopted = .negated ∨ (x .operating).implemented = .negated) ∨
      (x .subsidy).adopted = .negated ∨ (x .subsidy).implemented = .negated := by
  simp [funding, and_eq_negated_iff, or_eq_negated_iff]

theorem price_scope_excluded_iff (k : Option Garden) (m : Option Maker) (a : FactStatus) :
    (price.expected k m a).1 = .negated ↔ k = some .forProfit := by
  cases k with
  | none => simp [price]
  | some g => cases g <;> simp [price, regulated, FactStatus.ofBool]

theorem price_authority_excluded_iff (k : Option Garden) (m : Option Maker) (a : FactStatus) :
    (price.expected k m a).2 = .negated ↔ m = some .districtCity ∧ a = .negated := by
  cases m with
  | none => simp [price, competent]
  | some b => cases b <;> simp [price, competent]

theorem investigation_ground_excluded_iff (g : Garden) (p n a : FactStatus) :
    (investigation.expected (some g) p n a).1 = .negated ↔
      g ≠ .forProfit ∨ p = .negated ∨ n = .negated := by
  cases g <;> simp [investigation, investigable, FactStatus.ofBool, and_eq_negated_iff]

theorem investigator_excluded_iff (k : Option Garden) (p n a : FactStatus) :
    (investigation.expected k p n a).2 = .negated ↔
      a = .established ∧ k ≠ none ∧
      (k ≠ some .forProfit ∨ p = .negated ∨ n = .negated) := by
  cases k with
  | none => cases a <;> simp [investigation]
  | some g => cases g <;> cases a <;>
      simp [investigation, investigable, FactStatus.ofBool, and_eq_negated_iff]

theorem annual_failed_iff (k : Option Garden) (a r : FactStatus) :
    annual.expected k a r = .negated ↔ (k = some .nonprofit ∨ k = some .forProfit) ∧
      (a = .negated ∨ r = .negated) := by
  cases k with
  | none => simp [annual]
  | some g => cases g <;> simp [annual, and_eq_negated_iff]

theorem correction_excluded_iff (x : Standard → Record) (a s p : FactStatus) :
    (response.expected x a s p).1 = .negated ↔
      a = .established ∧ funding.expected x = .established := by
  cases a <;> simp [response, shortfall, not_eq_negated_iff]

theorem discipline_excluded_iff (x : Standard → Record) (a s p : FactStatus) :
    (response.expected x a s p).2 = .negated ↔
      a = .established ∧ (funding.expected x = .established ∨ s = .negated ∨ p = .negated) := by
  cases a <;> simp [response, shortfall, and_eq_negated_iff, not_eq_negated_iff]

theorem subsidy_pending_without_seriousness (x : Standard → Record) (p : FactStatus)
    (h : x .operating = ⟨.established, .established⟩)
    (d : (x .subsidy).adopted = .established) (u : (x .subsidy).implemented = .undetermined) :
    response.expected x .established .negated p = (.undetermined, .negated) := by
  simp [response, subsidy_pivotal x h d, u, FactStatus.not, FactStatus.and]

/- 《中华人民共和国学前教育法》第七十、七十一条，2024-11-08 通过，第八十五条规定
2025-06-01 起施行。原文见文件首部官方链接。下列枚举标记各句核查事项。
各句首项保留主体及规范用语。投影核对原句、主体和规范类别，按各句的事项字段分段解码。
在本法适用范围内逐一核对主体与期间，未查明或冲突的事实保留待核。
义务项记录履行，禁止项记录所禁行为是否发生。二者不混合计分。
第六十九条的收费公示另见 Operation，不能代替本条财务公开。 -/
open CnLaw
open CnLaw.Semantics.Administrative.Preschool.FiscalOversight (fundControls)
open CnLaw.Semantics.Constitution.LocalOrgans (Level)

@[legal_model, legal_non_action] inductive FinanceClause where
  | financeSystem | accountingSystem | assetSystem | control | useFunds | efficiency
  | disclosure | supervision | publicAudit | privateAudit | report
  | budgetSystem | auditSystem
  deriving DecidableEq, Repr

@[legal_model] def financialManagement : LegalModel (List FinanceClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 70) "1"
    "幼儿园应当依法建立健全财务、会计及资产管理制度，严格经费管理，合理使用经费，提高经费使用效益。").literalModel
    "依法建立健全制度涉及财务、会计及资产管理三个方面，另核经费管理、使用和效益。"
    "不要求三个方面分别成文，合理性和效益由外部核实。"
    [.financeSystem, .accountingSystem, .assetSystem, .control, .useFunds, .efficiency]

@[legal_model] def financialManagementMap : LegalModel.EnumerationMapping financialManagement :=
  financialManagement.mapEntries
    [("幼儿园应当依法建立健全财务、会计及资产管理制度", [.financeSystem, .accountingSystem, .assetSystem]),
     ("严格经费管理", [.control]),
     ("合理使用经费", [.useFunds]),
     ("提高经费使用效益", [.efficiency])]

@[norm_projection] def financialManagementProjection : LegalModel.EnumerationProjection financialManagement :=
  financialManagementMap.statement .duty "幼儿园"
    (decode := financialManagementMap.decodeParts "，" ["幼儿园应当", "", "", ""])
    (wrongActors := ["民办幼儿园"])

@[legal_model] def financialDisclosure : LegalModel (List FinanceClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 70) "2"
    "幼儿园应当按照有关规定实行财务公开，接受社会监督。").literalModel
    "园方按有关规定公开财务，另核接受社会监督。"
    "公办园和民办园均适用，公开范围依有关规定核定。"
    [.disclosure, .supervision]

@[legal_model] def financialDisclosureMap : LegalModel.EnumerationMapping financialDisclosure :=
  financialDisclosure.mapEntries
    [("幼儿园应当按照有关规定实行财务公开", [.disclosure]),
     ("接受社会监督", [.supervision])]

@[norm_projection] def financialDisclosureProjection : LegalModel.EnumerationProjection financialDisclosure :=
  financialDisclosureMap.statement .duty "幼儿园"
    (decode := financialDisclosureMap.decodeParts "，" ["幼儿园应当", ""])
    (wrongActors := ["公办幼儿园"])

@[legal_model] def publicGardenAudit : LegalModel (List FinanceClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 70) "2"
    "县级以上人民政府教育等有关部门应当加强对公办幼儿园的审计。").literalModel
    "有关部门负有加强审计的义务，公办园为审计对象。"
    "具体部门职责及是否加强审计另核，本句未规定年度频次。"
    [.publicAudit]

@[legal_model] def publicGardenAuditMap : LegalModel.EnumerationMapping publicGardenAudit :=
  publicGardenAudit.mapEntries
    [("县级以上人民政府教育等有关部门应当加强对公办幼儿园的审计", [.publicAudit])]

@[norm_projection] def publicGardenAuditProjection : LegalModel.EnumerationProjection publicGardenAudit :=
  publicGardenAuditMap.statement .duty "县级以上人民政府教育等有关部门"
    (decode := publicGardenAuditMap.decodeParts "，" ["县级以上人民政府教育等有关部门应当"])
    (wrongActors := ["公办幼儿园"])

@[legal_model] def annualDuties : LegalModel (List FinanceClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 70) "2"
    "民办幼儿园每年应当依法进行审计，并向县级人民政府教育行政部门提交经审计的财务会计报告。").literalModel
    "同一民办园同一年度须依法审计并向县级人民政府教育行政部门提交本期经审计的财务会计报告。"
    "民办身份须确认，无须先查明营利性质。适用年度、审计合法性、收件机关和提交事实另核，不推算截止日。"
    [.privateAudit, .report]

@[legal_model] def annualDutiesMap : LegalModel.EnumerationMapping annualDuties :=
  annualDuties.mapEntries
    [("民办幼儿园每年应当依法进行审计", [.privateAudit]),
     ("并向县级人民政府教育行政部门提交经审计的财务会计报告", [.report])]

@[norm_projection] def annualDutiesProjection : LegalModel.EnumerationProjection annualDuties :=
  annualDutiesMap.statement .duty "民办幼儿园"
    (decode := annualDutiesMap.decodeParts "，" ["民办幼儿园", ""])
    (proceduralTiming := some "每年")
    (wrongActors := ["公办幼儿园"])

@[legal_model] def controlSystems : LegalModel (List FinanceClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 71) "1"
    "县级以上人民政府及其有关部门应当建立健全学前教育经费预算管理和审计监督制度。").literalModel
    "预算管理和审计监督制度均须建立健全。"
    "按政府或其有关部门逐一核对，不据此推断对公办园加强审计。"
    [.budgetSystem, .auditSystem]

@[legal_model] def controlSystemsMap : LegalModel.EnumerationMapping controlSystems :=
  controlSystems.mapEntries
    [("县级以上人民政府及其有关部门应当建立健全学前教育经费预算管理和审计监督制度", [.budgetSystem, .auditSystem])]

@[norm_projection] def controlSystemsProjection : LegalModel.EnumerationProjection controlSystems :=
  controlSystemsMap.statement .duty "县级以上人民政府及其有关部门"
    (decode := controlSystemsMap.decodeParts "，" ["县级以上人民政府及其有关部门应当"])
    (wrongActors := ["县级以上人民政府教育等有关部门"])

@[legal_model, legal_action] inductive FundBanAction where
  | encroachment | diversion | illegalCharge | illegalLevy
  deriving DecidableEq, Repr

@[legal_model] def fundBans : LegalModel (List FundBanAction) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 71) "2"
    "任何单位和个人不得侵占、挪用学前教育经费，不得向幼儿园非法收取或者摊派费用。").literalModel
    "分别检查侵占、挪用学前教育经费和向幼儿园非法收取、摊派费用。"
    "非法限定保留在收费和摊派的核查中，行为定性及责任另核。"
    [.encroachment, .diversion, .illegalCharge, .illegalLevy]

@[legal_model] def fundBansMap : LegalModel.EnumerationMapping fundBans :=
  fundBans.mapEntries
    [("任何单位和个人不得侵占、挪用学前教育经费", [.encroachment, .diversion]),
     ("不得向幼儿园非法收取或者摊派费用", [.illegalCharge, .illegalLevy])]

/-- 收取对应收受费用，摊派对应分派费用负担。后者不以实际收款为前提。
主体、对象和非法限定均由本款保留，共享动作本身不作违法判断。 -/
@[legal_model] def fundBanActions : LegalModel (FundBanAction → List Shared.ActionVocabulary.Action) :=
  ⟨fundBans.reading, fun
    | .encroachment => [.encroach]
    | .diversion => [.misappropriate]
    | .illegalCharge => [.receive]
    | .illegalLevy => [.assign]⟩

@[norm_projection] def fundBansProjection : LegalModel.EnumerationProjection fundBans :=
  fundBansMap.statement .prohibition "任何单位和个人"
    (decode := fundBansMap.decodeParts "，" ["任何单位和个人", ""])
    (wrongActors := ["任何单位"])

/-- 园方共同义务中，其他六项均已证实，仍须分别核查资产管理制度与接受社会监督。 -/
theorem common_finance_pending (f : FinanceClause → FactStatus)
    (hf : f .financeSystem = .established) (ha : f .accountingSystem = .established)
    (hc : f .control = .established) (hu : f .useFunds = .established)
    (he : f .efficiency = .established) (hd : f .disclosure = .established) :
    FactStatus.all ((financialManagement.expected ++ financialDisclosure.expected).map f) =
      .undetermined ↔
      (f .assetSystem = .undetermined ∧ f .supervision ≠ .negated) ∨
      (f .assetSystem ≠ .negated ∧ f .supervision = .undetermined) := by
  change FactStatus.all [f .financeSystem, f .accountingSystem, f .assetSystem, f .control,
    f .useFunds, f .efficiency, f .disclosure, f .supervision] = _ ↔ _
  simp only [FactStatus.all, hf, ha, hc, hu, he, hd, established_and, and_established,
    and_eq_undetermined_iff]

/-- 已确认民办时，即使营利性质未知，两种细分下的旧年度判断均与清单核对一致。 -/
theorem private_annual_consensus (f : FinanceClause → FactStatus) :
    let result := FactStatus.all (annualDuties.expected.map f)
    result = annual.expected (some .nonprofit) (f .privateAudit) (f .report) ∧
    result = annual.expected (some .forProfit) (f .privateAudit) (f .report) := by
  change (f .privateAudit).and ((f .report).and .established) = _ ∧
    (f .privateAudit).and ((f .report).and .established) = _
  rw [and_established]
  exact ⟨rfl, rfl⟩

/-- 旧接口把公办园范围外与未确认园别均留待核，已分型民办园才合取年度事实。 -/
theorem annual_pending_iff (k : Option Garden) (a r : FactStatus) :
    annual.expected k a r = .undetermined ↔
      k = none ∨ k = some .publicGarden ∨
      (a = .undetermined ∧ r ≠ .negated) ∨ (a ≠ .negated ∧ r = .undetermined) := by
  cases k with
  | none => simp [annual]
  | some g => cases g <;> simp [annual, and_eq_undetermined_iff]

/-- 对已确认的县级以上政府或其有关部门，制度清单与原有分级判断一致。 -/
theorem controls_at_eligible_level (f : FinanceClause → FactStatus) (l : Level)
    (hl : l = .county ∨ l = .aboveCounty) :
    FactStatus.all (controlSystems.expected.map f) =
      fundControls.expected .established (some l) (f .budgetSystem) (f .auditSystem) := by
  change (f .budgetSystem).and ((f .auditSystem).and .established) = _
  rw [and_established]
  rcases hl with rfl | rfl <;> rfl

/-- 同属两条主体范围的有关部门即使已落实两项制度，对公办园加强审计仍有独立的三态。 -/
theorem public_audit_after_controls (f : FinanceClause → FactStatus)
    (h : FactStatus.all (controlSystems.expected.map f) = .established) :
    FactStatus.all ((controlSystems.expected ++ publicGardenAudit.expected).map f) =
      f .publicAudit := by
  change (f .budgetSystem).and ((f .auditSystem).and .established) = .established at h
  rw [and_established, and_eq_established_iff] at h
  change (f .budgetSystem).and ((f .auditSystem).and ((f .publicAudit).and .established)) = _
  rw [h.1, h.2, established_and, established_and, and_established]

/-- 同一单位或个人有任一禁行事实成立即命中，全部排除才可否定。 -/
theorem fund_bans_pending_iff (f : FundBanAction → FactStatus) :
    FactStatus.any (fundBans.expected.map f) = .undetermined ↔
      (f .encroachment ≠ .established ∧ f .diversion ≠ .established ∧
       f .illegalCharge ≠ .established ∧ f .illegalLevy ≠ .established) ∧
      (f .encroachment = .undetermined ∨ f .diversion = .undetermined ∨
       f .illegalCharge = .undetermined ∨ f .illegalLevy = .undetermined) := by
  change FactStatus.any [f .encroachment, f .diversion, f .illegalCharge, f .illegalLevy] = _ ↔ _
  rw [any_eq_undetermined_iff]
  simp [eq_comm]

end CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence
