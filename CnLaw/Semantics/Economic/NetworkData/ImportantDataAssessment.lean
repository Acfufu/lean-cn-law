import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》重要数据风险评估、变动报告与年度报告

国务院令第 790 号，2024-09-24 公布，2025-01-01 施行。
版本来源：`corpus/network_data_security_regulation.md`（已登记语料
`network_data_security_regulation`）。

核对第31、32、33条及第62条第（四）、（八）项。第31条分别处理事前风险评估义务、
法定职责或法定义务例外及六项评估内容；第32条处理合并、分立、解散、破产等情形下
的安全措施、报告内容与报告对象；第33条处理年度评估报告、七项报告内容、大型网络
平台补充说明以及危害国家安全情形下的责令整改和立即处置；第62条提供重要数据与
大型网络平台的法定定义。三值事实状态中，未核事实保持未决；否定仅表示已核事实
排除该条件，不代表免责。
-/

namespace CnLaw.Semantics.NetworkData.ImportantDataAssessment
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值否定与成立之间的等价关系，供各条边界定理化简"]
theorem not_eq_established_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三值析取成立当且仅当至少一项成立"]
theorem or_eq_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取为否定当且仅当至少一项已被否定"]
theorem and_eq_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取为未决当且仅当无否定项且至少一项未决"]
theorem and_eq_undetermined_iff (a b : FactStatus) :
    a.and b = .undetermined ↔
      (a = .undetermined ∧ b ≠ .negated) ∨ (a ≠ .negated ∧ b = .undetermined) := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取为否定当且仅当两项均被否定"]
theorem or_eq_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定为否定当且仅当原状态成立"]
theorem not_eq_negated_iff (a : FactStatus) :
    a.not = .negated ↔ a = .established := by
  cases a <;> decide

@[legal_auxiliary "三值状态为未决当且仅当既非成立也非否定"]
theorem eq_undetermined_iff (a : FactStatus) :
    a = .undetermined ↔ a ≠ .established ∧ a ≠ .negated := by
  cases a <;> decide

-- Art 62 definitions

@[legal_source] def srcArt62 : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24",
    ArticleId.ordinary 62, "1"⟩
  quotation := "第六十二条　本条例下列用语的含义：\n（一）网络数据，是指通过网络处理和产生的各种电子数据。\n（二）网络数据处理活动，是指网络数据的收集、存储、使用、加工、传输、提供、公开、删除等活动。\n（三）网络数据处理者，是指在网络数据处理活动中自主决定处理目的和处理方式的个人、组织。\n（四）重要数据，是指特定领域、特定群体、特定区域或者达到一定精度和规模，一旦遭到篡改、破坏、泄露或者非法获取、非法利用，可能直接危害国家安全、经济运行、社会稳定、公共健康和安全的数据。\n（五）委托处理，是指网络数据处理者委托个人、组织按照约定的目的和方式开展的网络数据处理活动。\n（六）共同处理，是指两个以上的网络数据处理者共同决定网络数据的处理目的和处理方式的网络数据处理活动。\n（七）单独同意，是指个人针对其个人信息进行特定处理而专门作出具体、明确的同意。\n（八）大型网络平台，是指注册用户5000万以上或者月活跃用户1000万以上，业务类型复杂，网络数据处理活动对国家安全、经济运行、国计民生等具有重要影响的网络平台。"

/-- 第62条第（四）项重要数据定义的各项外部判断。 -/
@[legal_model] structure ImportantDataCriteriaFacts where
  specificDomain : FactStatus
  specificGroup : FactStatus
  specificRegion : FactStatus
  precisionOrScale : FactStatus
  possibleHarmNationalSecurity : FactStatus
  possibleHarmEconomicOperation : FactStatus
  possibleHarmSocialStability : FactStatus
  possibleHarmPublicHealthSafety : FactStatus
  deriving DecidableEq, Repr

/-- 第62条第（四）项：重要数据的领域、群体、区域或精度规模要件与危害可能性要件。 -/
@[legal_model] def importantDataCriteria :
    LegalModel (ImportantDataCriteriaFacts → FactStatus) :=
  ⟨{ source := srcArt62
     methods := [.literal]
     conclusion := "数据落入特定领域、特定群体、特定区域或者达到一定精度和规模之一，且一旦遭到篡改、破坏、泄露或者非法获取、非法利用可能直接危害国家安全、经济运行、社会稳定、公共健康和安全之一的，符合重要数据定义。"
     scopeNote := "定义中的四项范围要件与四项危害可能性要件由外部事实核定；模型不自行设定精度、规模或特定领域的数量阈值。事实未核时保持未决，不把单纯达到某个数量直接等同于重要数据。"
     externalFacts := ["是否属于特定领域、特定群体、特定区域或达到一定精度和规模；一旦遭破坏是否可能直接危害所列四类法益之一。"] },
   fun f =>
     (((f.specificDomain.or f.specificGroup).or f.specificRegion).or f.precisionOrScale).and
       (((f.possibleHarmNationalSecurity.or f.possibleHarmEconomicOperation).or
         f.possibleHarmSocialStability).or f.possibleHarmPublicHealthSafety)⟩

theorem important_data_criteria_iff (f : ImportantDataCriteriaFacts) :
    importantDataCriteria.expected f = .established ↔
      (f.specificDomain = .established ∨ f.specificGroup = .established ∨
        f.specificRegion = .established ∨ f.precisionOrScale = .established) ∧
      (f.possibleHarmNationalSecurity = .established ∨
        f.possibleHarmEconomicOperation = .established ∨
        f.possibleHarmSocialStability = .established ∨
        f.possibleHarmPublicHealthSafety = .established) := by
  simp [importantDataCriteria, FactStatus.and_eq_established_iff, or_eq_established_iff,
    or_assoc]

theorem important_data_criteria_edges :
    importantDataCriteria.expected
      ⟨.established, .negated, .negated, .negated,
        .negated, .negated, .negated, .established⟩ = .established ∧
    importantDataCriteria.expected
      ⟨.negated, .negated, .negated, .negated,
        .established, .negated, .negated, .negated⟩ = .negated ∧
    importantDataCriteria.expected
      ⟨.negated, .negated, .negated, .negated,
        .negated, .negated, .negated, .negated⟩ = .negated ∧
    importantDataCriteria.expected
      ⟨.undetermined, .negated, .negated, .negated,
        .established, .negated, .negated, .negated⟩ = .undetermined := by
  decide

-- Art 31

@[legal_source] def srcArt31p2 : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24",
    ArticleId.ordinary 31, "2"⟩
  quotation := "风险评估应当重点评估下列内容：\n（一）提供、委托处理、共同处理网络数据，以及网络数据接收方处理网络数据的目的、方式、范围等是否合法、正当、必要；\n（二）提供、委托处理、共同处理的网络数据遭到篡改、破坏、泄露或者非法获取、非法利用的风险，以及对国家安全、公共利益或者个人、组织合法权益带来的风险；\n（三）网络数据接收方的诚信、守法等情况；\n（四）与网络数据接收方订立或者拟订立的相关合同中关于网络数据安全的要求能否有效约束网络数据接收方履行网络数据安全保护义务；\n（五）采取或者拟采取的技术和管理措施等能否有效防范网络数据遭到篡改、破坏、泄露或者非法获取、非法利用等风险；\n（六）有关主管部门规定的其他评估内容。"

/-- 第31条第2款重点评估的六项内容。 -/
@[legal_model] structure AssessmentContents where
  lawfulNecessary : FactStatus
  leakageRisk : FactStatus
  recipientIntegrity : FactStatus
  contractConstraints : FactStatus
  technicalMeasures : FactStatus
  otherRequired : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def assessmentContentsComplete :
    LegalModel (AssessmentContents → FactStatus) :=
  ⟨{ source := srcArt31p2
     methods := [.literal]
     conclusion := "风险评估应重点评估合法正当必要、数据风险及法益风险、接收方诚信守法、合同约束、技术管理措施和其他规定内容六项；任一项未评估即不完整。"
     scopeNote := "六项内容是否实际评估及“等”所涉开放事项由外部核定；本模型判断内容是否覆盖，不评价评估报告实质质量。"
     externalFacts := ["六项重点评估内容是否均已进行。"] },
   fun c =>
     (((((c.lawfulNecessary.and c.leakageRisk).and c.recipientIntegrity).and
       c.contractConstraints).and c.technicalMeasures).and c.otherRequired)⟩

@[legal_model] structure PreTransferFacts where
  coveredProcessing : FactStatus
  statutoryDuty : FactStatus
  assessmentBefore : FactStatus
  contents : AssessmentContents
  deriving DecidableEq, Repr

/-- 第31条：同时判断事前风险评估义务是否触发，以及应评估而未评估或未覆盖六项内容的违法条件。 -/
@[legal_model] def article31Rule :
    LegalModel (PreTransferFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 31) "1"
        "第三十一条　重要数据的处理者提供、委托处理、共同处理重要数据前，应当进行风险评估，但是属于履行法定职责或者法定义务的除外。"
     methods := [.literal, .systematic]
     supporting := [⟨srcArt31p2, .relatedProvision, "同条第2款规定风险评估应重点评估的六项内容。"⟩]
     conclusion := "属于提供、委托处理或者共同处理重要数据，且不属于履行法定职责或者法定义务的，事前风险评估义务成立；该义务成立而未在事前评估，或评估未覆盖六项重点内容的，第31条违法条件成立。返回的两项依次为事前评估义务与违法条件。"
     scopeNote := "仅判断事前风险评估义务是否触发及义务违反；法定职责或者法定义务是否成立由外部核定，该例外未核实时不能仅凭缺少评估认定违法。本模型不判断处罚。"
     externalFacts := ["是否属于提供、委托处理或共同处理重要数据、是否属于履行法定职责或法定义务、是否事前评估及六项评估内容是否覆盖。"] },
   fun f =>
     let required := f.coveredProcessing.and f.statutoryDuty.not
     let contentsOk := assessmentContentsComplete.expected f.contents
     (required, required.and (f.assessmentBefore.and contentsOk).not)⟩

@[legal_auxiliary "第31条同一解释模型中事前风险评估义务的投影"]
def article31Required (f : PreTransferFacts) : FactStatus :=
  (article31Rule.expected f).1

@[legal_auxiliary "第31条同一解释模型中违法条件的投影"]
def article31Breach (f : PreTransferFacts) : FactStatus :=
  (article31Rule.expected f).2

theorem assessment_contents_complete_iff (c : AssessmentContents) :
    assessmentContentsComplete.expected c = .established ↔
      c.lawfulNecessary = .established ∧ c.leakageRisk = .established ∧
      c.recipientIntegrity = .established ∧ c.contractConstraints = .established ∧
      c.technicalMeasures = .established ∧ c.otherRequired = .established := by
  simp [assessmentContentsComplete, FactStatus.and_eq_established_iff, and_assoc]

theorem assessment_contents_complete_negated_iff (c : AssessmentContents) :
    assessmentContentsComplete.expected c = .negated ↔
      c.lawfulNecessary = .negated ∨ c.leakageRisk = .negated ∨
      c.recipientIntegrity = .negated ∨ c.contractConstraints = .negated ∨
      c.technicalMeasures = .negated ∨ c.otherRequired = .negated := by
  simp [assessmentContentsComplete, and_eq_negated_iff, or_assoc]

theorem assessment_contents_complete_undetermined_iff (c : AssessmentContents) :
    assessmentContentsComplete.expected c = .undetermined ↔
      c.lawfulNecessary ≠ .negated ∧ c.leakageRisk ≠ .negated ∧
      c.recipientIntegrity ≠ .negated ∧ c.contractConstraints ≠ .negated ∧
      c.technicalMeasures ≠ .negated ∧ c.otherRequired ≠ .negated ∧
      (c.lawfulNecessary = .undetermined ∨ c.leakageRisk = .undetermined ∨
        c.recipientIntegrity = .undetermined ∨ c.contractConstraints = .undetermined ∨
        c.technicalMeasures = .undetermined ∨ c.otherRequired = .undetermined) := by
  have htri : ∀ s : FactStatus, s ≠ .negated → s ≠ .undetermined → s = .established := by
    intro s hn hu; cases s <;> simp_all
  rw [eq_undetermined_iff, ne_eq, ne_eq, assessment_contents_complete_iff,
    assessment_contents_complete_negated_iff]
  rcases c with ⟨a, b, d, e, g, h⟩
  dsimp only
  constructor
  · rintro ⟨hne, hnn⟩
    simp only [not_or] at hnn
    rcases hnn with ⟨ha, hb, hd, he, hg, hh⟩
    refine ⟨ha, hb, hd, he, hg, hh, ?_⟩
    by_cases ha' : a = .undetermined
    · exact Or.inl ha'
    by_cases hb' : b = .undetermined
    · exact Or.inr (Or.inl hb')
    by_cases hd' : d = .undetermined
    · exact Or.inr (Or.inr (Or.inl hd'))
    by_cases he' : e = .undetermined
    · exact Or.inr (Or.inr (Or.inr (Or.inl he')))
    by_cases hg' : g = .undetermined
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl hg'))))
    by_cases hh' : h = .undetermined
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr hh'))))
    exfalso
    exact hne ⟨htri a ha ha', htri b hb hb', htri d hd hd',
      htri e he he', htri g hg hg', htri h hh hh'⟩
  · rintro ⟨ha, hb, hd, he, hg, hh, hu⟩
    constructor
    · rintro ⟨ea, eb, ed, ee, eg, eh⟩
      rcases hu with u | u | u | u | u | u
      · rw [ea] at u; cases u
      · rw [eb] at u; cases u
      · rw [ed] at u; cases u
      · rw [ee] at u; cases u
      · rw [eg] at u; cases u
      · rw [eh] at u; cases u
    · rintro (u | u | u | u | u | u)
      · exact ha u
      · exact hb u
      · exact hd u
      · exact he u
      · exact hg u
      · exact hh u

theorem article31_required_iff (f : PreTransferFacts) :
    article31Required f = .established ↔
      f.coveredProcessing = .established ∧ f.statutoryDuty = .negated := by
  simp [article31Required, article31Rule, FactStatus.and_eq_established_iff, not_eq_established_iff]

theorem article31_breach_iff (f : PreTransferFacts) :
    article31Breach f = .established ↔
      f.coveredProcessing = .established ∧ f.statutoryDuty = .negated ∧
        (f.assessmentBefore = .negated ∨
          assessmentContentsComplete.expected f.contents = .negated) := by
  simp [article31Breach, article31Rule, FactStatus.and_eq_established_iff,
    and_eq_negated_iff, not_eq_established_iff, and_assoc]

theorem article31_edges :
    let contents : AssessmentContents :=
      ⟨.established, .established, .established, .established, .established, .established⟩
    article31Breach
      ⟨.established, .established, .negated, contents⟩ = .negated ∧
    article31Breach
      ⟨.negated, .negated, .negated, contents⟩ = .negated ∧
    article31Breach
      ⟨.established, .negated, .negated, contents⟩ = .established ∧
    article31Breach
      ⟨.established, .negated, .established,
        { contents with technicalMeasures := .negated }⟩ = .established ∧
    article31Breach
      ⟨.established, .negated, .established, contents⟩ = .negated ∧
    article31Breach
      ⟨.established, .undetermined, .negated, contents⟩ = .undetermined := by
  decide

theorem article31_contents_slot_witnesses :
    let normal : AssessmentContents :=
      ⟨.established, .established, .established, .established, .established, .established⟩
    article31Breach ⟨.established, .negated, .established, normal⟩ = .negated ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with lawfulNecessary := .established }⟩ = .negated ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with lawfulNecessary := .negated }⟩ = .established ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with lawfulNecessary := .undetermined }⟩ = .undetermined ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with leakageRisk := .established }⟩ = .negated ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with leakageRisk := .negated }⟩ = .established ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with leakageRisk := .undetermined }⟩ = .undetermined ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with recipientIntegrity := .established }⟩ = .negated ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with recipientIntegrity := .negated }⟩ = .established ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with recipientIntegrity := .undetermined }⟩ = .undetermined ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with contractConstraints := .established }⟩ = .negated ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with contractConstraints := .negated }⟩ = .established ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with contractConstraints := .undetermined }⟩ = .undetermined ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with technicalMeasures := .established }⟩ = .negated ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with technicalMeasures := .negated }⟩ = .established ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with technicalMeasures := .undetermined }⟩ = .undetermined ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with otherRequired := .established }⟩ = .negated ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with otherRequired := .negated }⟩ = .established ∧
    article31Breach ⟨.established, .negated, .established,
      { normal with otherRequired := .undetermined }⟩ = .undetermined := by
  decide

-- Art 32

/-- 第32条合并、分立、解散、破产等情形下安全措施与报告事实。 -/
@[legal_model] structure RestructureFacts where
  qualifyingEvent : FactStatus
  mayAffectSecurity : FactStatus
  measuresTaken : FactStatus
  disposalPlanProvided : FactStatus
  recipientInfoProvided : FactStatus
  additionalInfoProvided : FactStatus
  authorityClear : FactStatus
  reportedToAuthority : FactStatus
  reportedToCoordination : FactStatus
  deriving DecidableEq, Repr

/-- 第32条：同时判断报告内容完整性、报告对象符合性与未采取措施或未按规定报告的违法条件。 -/
@[legal_model] def article32Rule :
    LegalModel (RestructureFacts → FactStatus × (FactStatus × FactStatus)) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 32) "1"
        "第三十二条　重要数据的处理者因合并、分立、解散、破产等可能影响重要数据安全的，应当采取措施保障网络数据安全，并向省级以上有关主管部门报告重要数据处置方案、接收方的名称或者姓名和联系方式等；主管部门不明确的，应当向省级以上数据安全工作协调机制报告。"
     methods := [.literal, .systematic]
     conclusion := "发生合并、分立、解散、破产等可能影响重要数据安全的情形时，应采取措施保障安全；报告应包括处置方案、接收方名称或者姓名和联系方式及其他必要信息，主管部门明确时报省级以上有关主管部门、不明确时报省级以上数据安全工作协调机制。未采取措施，或报告内容、对象不符合要求的，第32条违法条件成立。返回的三项依次为报告内容完整性、报告对象符合性与违法条件。"
     scopeNote := "“合并、分立、解散、破产等”中的其他情形由外部事实 `qualifyingEvent` 核定；其他开放报告内容由 `additionalInfoProvided` 核定。若该等情形不会影响重要数据安全，不触发本条义务；是否可能影响由外部核定。本模型不判断处罚。"
     externalFacts := ["是否发生法定情形、是否可能影响重要数据安全、是否采取措施、是否提供处置方案与接收方信息及主管部门其他要求信息、主管部门是否明确及向何机关或机制报告。"] },
   fun f =>
     let contents := (f.disposalPlanProvided.and f.recipientInfoProvided).and f.additionalInfoProvided
     let recipient :=
       (f.authorityClear.and f.reportedToAuthority).or
         (f.authorityClear.not.and f.reportedToCoordination)
     let breach :=
       (f.qualifyingEvent.and f.mayAffectSecurity).and
         ((f.measuresTaken.and contents).and recipient).not
     (contents, (recipient, breach))⟩

@[legal_auxiliary "第32条同一解释模型中报告内容完整性的投影"]
def restructureReportComplete (f : RestructureFacts) : FactStatus :=
  (article32Rule.expected f).1

@[legal_auxiliary "第32条同一解释模型中报告对象符合性的投影"]
def restructureReportRecipient (f : RestructureFacts) : FactStatus :=
  (article32Rule.expected f).2.1

@[legal_auxiliary "第32条同一解释模型中违法条件的投影"]
def article32Breach (f : RestructureFacts) : FactStatus :=
  (article32Rule.expected f).2.2

theorem restructure_report_complete_iff (f : RestructureFacts) :
    restructureReportComplete f = .established ↔
      f.disposalPlanProvided = .established ∧
      f.recipientInfoProvided = .established ∧
      f.additionalInfoProvided = .established := by
  simp [restructureReportComplete, article32Rule, FactStatus.and_eq_established_iff, and_assoc]

theorem restructure_report_complete_negated_iff (f : RestructureFacts) :
    restructureReportComplete f = .negated ↔
      f.disposalPlanProvided = .negated ∨
      f.recipientInfoProvided = .negated ∨
      f.additionalInfoProvided = .negated := by
  simp [restructureReportComplete, article32Rule, and_eq_negated_iff, or_assoc]

theorem restructure_report_complete_undetermined_iff (f : RestructureFacts) :
    restructureReportComplete f = .undetermined ↔
      f.disposalPlanProvided ≠ .negated ∧
      f.recipientInfoProvided ≠ .negated ∧
      f.additionalInfoProvided ≠ .negated ∧
      (f.disposalPlanProvided = .undetermined ∨
        f.recipientInfoProvided = .undetermined ∨
        f.additionalInfoProvided = .undetermined) := by
  have htri : ∀ s : FactStatus, s ≠ .negated → s ≠ .undetermined → s = .established := by
    intro s hn hu; cases s <;> simp_all
  rw [eq_undetermined_iff, ne_eq, ne_eq, restructure_report_complete_iff,
    restructure_report_complete_negated_iff]
  rcases f with ⟨q, m, s, dp, ri, ai, a, x, y⟩
  dsimp only
  constructor
  · rintro ⟨hne, hnn⟩
    simp only [not_or] at hnn
    rcases hnn with ⟨hdp, hri, hai⟩
    refine ⟨hdp, hri, hai, ?_⟩
    by_cases hdp' : dp = .undetermined
    · exact Or.inl hdp'
    by_cases hri' : ri = .undetermined
    · exact Or.inr (Or.inl hri')
    by_cases hai' : ai = .undetermined
    · exact Or.inr (Or.inr hai')
    exfalso
    exact hne ⟨htri dp hdp hdp', htri ri hri hri', htri ai hai hai'⟩
  · rintro ⟨hdp, hri, hai, hu⟩
    constructor
    · rintro ⟨edp, eri, eai⟩
      rcases hu with u | u | u
      · rw [edp] at u; cases u
      · rw [eri] at u; cases u
      · rw [eai] at u; cases u
    · rintro (u | u | u)
      · exact hdp u
      · exact hri u
      · exact hai u

theorem restructure_report_recipient_iff (f : RestructureFacts) :
    restructureReportRecipient f = .established ↔
      (f.authorityClear = .established ∧ f.reportedToAuthority = .established) ∨
      (f.authorityClear = .negated ∧ f.reportedToCoordination = .established) := by
  simp [restructureReportRecipient, article32Rule, FactStatus.and_eq_established_iff,
    or_eq_established_iff, not_eq_established_iff]

theorem restructure_report_recipient_negated_iff (f : RestructureFacts) :
    restructureReportRecipient f = .negated ↔
      (f.authorityClear = .negated ∨ f.reportedToAuthority = .negated) ∧
      (f.authorityClear = .established ∨ f.reportedToCoordination = .negated) := by
  simp [restructureReportRecipient, article32Rule, or_eq_negated_iff,
    and_eq_negated_iff, not_eq_negated_iff]

theorem restructure_report_recipient_undetermined_iff (f : RestructureFacts) :
    restructureReportRecipient f = .undetermined ↔
      (f.authorityClear = .established ∧ f.reportedToAuthority = .undetermined) ∨
      (f.authorityClear = .negated ∧ f.reportedToCoordination = .undetermined) ∨
      (f.authorityClear = .undetermined ∧
        ¬ (f.reportedToAuthority = .negated ∧ f.reportedToCoordination = .negated)) := by
  rcases f with ⟨q, m, s, dp, ri, ai, a, x, y⟩
  dsimp [restructureReportRecipient, article32Rule]
  cases a <;> cases x <;> cases y <;> decide

theorem article32_breach_iff (f : RestructureFacts) :
    article32Breach f = .established ↔
      f.qualifyingEvent = .established ∧ f.mayAffectSecurity = .established ∧
        (f.measuresTaken = .negated ∨
          restructureReportComplete f = .negated ∨
          restructureReportRecipient f = .negated) := by
  simp [article32Breach, article32Rule, restructureReportComplete,
    restructureReportRecipient, FactStatus.and_eq_established_iff,
    and_eq_negated_iff, not_eq_established_iff, and_assoc, or_assoc]

theorem article32_edges :
    article32Breach
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established, .negated⟩ = .negated ∧
    article32Breach
      ⟨.established, .established, .established, .established, .established,
        .established, .negated, .negated, .established⟩ = .negated ∧
    article32Breach
      ⟨.established, .established, .established, .established, .established,
        .established, .negated, .established, .negated⟩ = .established ∧
    article32Breach
      ⟨.established, .established, .established, .negated, .established,
        .established, .established, .established, .negated⟩ = .established ∧
    article32Breach
      ⟨.established, .negated, .negated, .negated, .negated,
        .negated, .negated, .negated, .negated⟩ = .negated ∧
    article32Breach
      ⟨.established, .established, .established, .established, .established,
        .established, .undetermined, .negated, .established⟩ = .undetermined := by
  decide

theorem article32_report_slot_witnesses :
    let normal : RestructureFacts :=
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established, .negated⟩
    article32Breach normal = .negated ∧
    article32Breach { normal with disposalPlanProvided := .established } = .negated ∧
    article32Breach { normal with disposalPlanProvided := .negated } = .established ∧
    article32Breach { normal with disposalPlanProvided := .undetermined } = .undetermined ∧
    article32Breach { normal with recipientInfoProvided := .established } = .negated ∧
    article32Breach { normal with recipientInfoProvided := .negated } = .established ∧
    article32Breach { normal with recipientInfoProvided := .undetermined } = .undetermined ∧
    article32Breach { normal with additionalInfoProvided := .established } = .negated ∧
    article32Breach { normal with additionalInfoProvided := .negated } = .established ∧
    article32Breach { normal with additionalInfoProvided := .undetermined } = .undetermined ∧
    article32Breach { normal with reportedToAuthority := .established } = .negated ∧
    article32Breach { normal with reportedToAuthority := .negated } = .established ∧
    article32Breach { normal with reportedToAuthority := .undetermined } = .undetermined ∧
    article32Breach
      { { normal with authorityClear := .negated } with
        reportedToCoordination := .established } = .negated ∧
    article32Breach
      { { normal with authorityClear := .negated } with
        reportedToCoordination := .negated } = .established ∧
    article32Breach
      { { normal with authorityClear := .negated } with
        reportedToCoordination := .undetermined } = .undetermined ∧
    article32Breach { normal with authorityClear := .undetermined } = .undetermined := by
  decide

-- Art 33(1), (2)

@[legal_source] def srcArt33p2 : LawSource.SourceText where
  provision := ⟨.registered "network_data_security_regulation", "2024-09-24",
    ArticleId.ordinary 33, "2"⟩
  quotation := "风险评估报告应当包括下列内容：\n（一）网络数据处理者基本信息、网络数据安全管理机构信息、网络数据安全负责人姓名和联系方式等；\n（二）处理重要数据的目的、种类、数量、方式、范围、存储期限、存储地点等，开展网络数据处理活动的情况，不包括网络数据内容本身；\n（三）网络数据安全管理制度及实施情况，加密、备份、标签标识、访问控制、安全认证等技术措施和其他必要措施及其有效性；\n（四）发现的网络数据安全风险，发生的网络数据安全事件及处置情况；\n（五）提供、委托处理、共同处理重要数据的风险评估情况；\n（六）网络数据出境情况；\n（七）有关主管部门规定的其他报告内容。"

@[legal_model] structure AnnualReportContents where
  basicAndContact : FactStatus
  dataProfile : FactStatus
  securityMeasures : FactStatus
  risksAndIncidents : FactStatus
  transferAssessments : FactStatus
  crossBorder : FactStatus
  otherRequired : FactStatus
  deriving DecidableEq, Repr

/-- 第33条第2款年度风险评估报告的七项内容。 -/
@[legal_model] def annualReportContentsComplete :
    LegalModel (AnnualReportContents → FactStatus) :=
  ⟨{ source := srcArt33p2
     methods := [.literal]
     conclusion := "年度风险评估报告应包括基本信息和联系人、重要数据处理情况（不含数据内容本身）、安全制度与技术措施、风险与事件处置、对外提供委托共同处理评估、数据出境情况和主管部门其他要求七项内容；任一项缺失即不完整。"
     scopeNote := "七项内容由外部按实际报告核定；“等”扩展内容和“其他报告内容”归入对应项或 `otherRequired`。本模型不判断报告实质充分性。"
     externalFacts := ["七项年度报告内容是否均已包括。"] },
   fun c =>
     ((((((c.basicAndContact.and c.dataProfile).and c.securityMeasures).and
       c.risksAndIncidents).and c.transferAssessments).and c.crossBorder).and c.otherRequired)⟩

@[legal_model] structure AnnualReportFacts where
  importantDataProcessor : FactStatus
  annualAssessmentDone : FactStatus
  reportSubmitted : FactStatus
  contents : AnnualReportContents
  deriving DecidableEq, Repr

/-- 第33条第1、2款：重要数据处理者每年度评估并报送完整报告，否则违法条件成立。 -/
@[legal_model] def article33AnnualBreach :
    LegalModel (AnnualReportFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 33) "1"
        "第三十三条　重要数据的处理者应当每年度对其网络数据处理活动开展风险评估，并向省级以上有关主管部门报送风险评估报告，有关主管部门应当及时通报同级网信部门、公安机关。"
     methods := [.literal, .systematic]
     supporting := [⟨srcArt33p2, .relatedProvision, "同条第2款规定年度风险评估报告应包括的七项内容。"⟩]
     conclusion := "重要数据处理者未每年度开展风险评估，或未向省级以上有关主管部门报送风险评估报告，或报告未包括七项法定内容的，第33条第1、2款违法条件成立。"
     scopeNote := "“每年度”以每一自然年度是否开展并报送为外部事实，不另设具体报送日；报送层级是否属于省级以上由外部核定。本模型不判断处罚。"
     externalFacts := ["是否属于重要数据处理者、本年度是否开展风险评估、是否向省级以上有关主管部门报送、报告是否包括七项内容。"] },
   fun f =>
     f.importantDataProcessor.and
       ((f.annualAssessmentDone.and f.reportSubmitted).and
         (annualReportContentsComplete.expected f.contents)).not⟩

theorem annual_report_contents_complete_iff (c : AnnualReportContents) :
    annualReportContentsComplete.expected c = .established ↔
      c.basicAndContact = .established ∧ c.dataProfile = .established ∧
      c.securityMeasures = .established ∧ c.risksAndIncidents = .established ∧
      c.transferAssessments = .established ∧ c.crossBorder = .established ∧
      c.otherRequired = .established := by
  simp [annualReportContentsComplete, FactStatus.and_eq_established_iff, and_assoc]

theorem annual_report_contents_complete_negated_iff (c : AnnualReportContents) :
    annualReportContentsComplete.expected c = .negated ↔
      c.basicAndContact = .negated ∨ c.dataProfile = .negated ∨
      c.securityMeasures = .negated ∨ c.risksAndIncidents = .negated ∨
      c.transferAssessments = .negated ∨ c.crossBorder = .negated ∨
      c.otherRequired = .negated := by
  simp [annualReportContentsComplete, and_eq_negated_iff, or_assoc]

theorem annual_report_contents_complete_undetermined_iff (c : AnnualReportContents) :
    annualReportContentsComplete.expected c = .undetermined ↔
      c.basicAndContact ≠ .negated ∧ c.dataProfile ≠ .negated ∧
      c.securityMeasures ≠ .negated ∧ c.risksAndIncidents ≠ .negated ∧
      c.transferAssessments ≠ .negated ∧ c.crossBorder ≠ .negated ∧
      c.otherRequired ≠ .negated ∧
      (c.basicAndContact = .undetermined ∨ c.dataProfile = .undetermined ∨
        c.securityMeasures = .undetermined ∨ c.risksAndIncidents = .undetermined ∨
        c.transferAssessments = .undetermined ∨ c.crossBorder = .undetermined ∨
        c.otherRequired = .undetermined) := by
  have htrich : ∀ s : FactStatus, s = .undetermined ↔ s ≠ .established ∧ s ≠ .negated := by
    intro s; cases s <;> decide
  have h1 : ∀ s : FactStatus, s ≠ .negated → s = .established ∨ s = .undetermined := by
    intro s; cases s <;> decide
  rw [htrich, ne_eq, ne_eq, annual_report_contents_complete_iff,
    annual_report_contents_complete_negated_iff]
  cases c with
  | mk a b d e g h i =>
    dsimp only
    constructor
    · rintro ⟨hne, hnn⟩
      simp only [not_or] at hnn
      rcases hnn with ⟨ha, hb, hd, he, hg, hh, hi⟩
      refine ⟨ha, hb, hd, he, hg, hh, hi, ?_⟩
      rcases h1 a ha with rfl | rfl
      · rcases h1 b hb with rfl | rfl
        · rcases h1 d hd with rfl | rfl
          · rcases h1 e he with rfl | rfl
            · rcases h1 g hg with rfl | rfl
              · rcases h1 h hh with rfl | rfl
                · rcases h1 i hi with rfl | rfl
                  · exact (hne ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩).elim
                  · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr rfl)))))
                · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl)))))
              · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
            · exact Or.inr (Or.inr (Or.inr (Or.inl rfl)))
          · exact Or.inr (Or.inr (Or.inl rfl))
        · exact Or.inr (Or.inl rfl)
      · exact Or.inl rfl
    · rintro ⟨ha, hb, hd, he, hg, hh, hi, hu⟩
      refine ⟨?_, ?_⟩
      · rintro ⟨ea, eb, ed, ee, eg, eh, ei⟩
        rcases hu with u | u | u | u | u | u | u <;> simp_all
      · simp [ha, hb, hd, he, hg, hh, hi]

theorem article33_annual_breach_iff (f : AnnualReportFacts) :
    article33AnnualBreach.expected f = .established ↔
      f.importantDataProcessor = .established ∧
        (f.annualAssessmentDone = .negated ∨ f.reportSubmitted = .negated ∨
          annualReportContentsComplete.expected f.contents = .negated) := by
  simp [article33AnnualBreach, FactStatus.and_eq_established_iff,
    and_eq_negated_iff, not_eq_established_iff, or_assoc]

theorem article33_annual_breach_expanded_iff (f : AnnualReportFacts) :
    article33AnnualBreach.expected f = .established ↔
      f.importantDataProcessor = .established ∧
        (f.annualAssessmentDone = .negated ∨ f.reportSubmitted = .negated ∨
          f.contents.basicAndContact = .negated ∨ f.contents.dataProfile = .negated ∨
          f.contents.securityMeasures = .negated ∨ f.contents.risksAndIncidents = .negated ∨
          f.contents.transferAssessments = .negated ∨ f.contents.crossBorder = .negated ∨
          f.contents.otherRequired = .negated) := by
  rw [article33_annual_breach_iff, annual_report_contents_complete_negated_iff]

theorem article33_annual_breach_undetermined_missing_evidence (f : AnnualReportFacts)
    (hp : f.importantDataProcessor = .established)
    (ha : f.annualAssessmentDone = .established)
    (hs : f.reportSubmitted = .established)
    (hu : annualReportContentsComplete.expected f.contents = .undetermined) :
    article33AnnualBreach.expected f = .undetermined := by
  simp [article33AnnualBreach, hp, ha, hs, hu, FactStatus.and, FactStatus.not]

theorem article33_annual_edges :
    let contents : AnnualReportContents :=
      ⟨.established, .established, .established, .established,
        .established, .established, .established⟩
    article33AnnualBreach.expected
      ⟨.established, .established, .established, contents⟩ = .negated ∧
    article33AnnualBreach.expected
      ⟨.negated, .negated, .negated, contents⟩ = .negated ∧
    article33AnnualBreach.expected
      ⟨.established, .negated, .established, contents⟩ = .established ∧
    article33AnnualBreach.expected
      ⟨.established, .established, .established,
        { contents with basicAndContact := .negated }⟩ = .established ∧
    article33AnnualBreach.expected
      ⟨.established, .established, .established,
        { contents with basicAndContact := .undetermined }⟩ = .undetermined ∧
    article33AnnualBreach.expected
      ⟨.established, .established, .established,
        { contents with crossBorder := .negated }⟩ = .established ∧
    article33AnnualBreach.expected
      ⟨.established, .undetermined, .established, contents⟩ = .undetermined := by
  decide

-- Art 33(3), Art 62(8)

/-- 第62条第（八）项大型网络平台：注册用户或月活门槛、业务类型复杂与重要影响。 -/
@[legal_model] structure LargePlatformFacts where
  registeredUsers : Nat
  monthlyActiveUsers : Nat
  complexBusiness : FactStatus
  importantImpact : FactStatus
  deriving DecidableEq, Repr

/-- 第62条第（八）项的用户规模门槛：注册用户5000万以上或月活跃用户1000万以上。 -/
@[legal_model] def largePlatformUserThreshold : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := srcArt62
     methods := [.literal]
     conclusion := "注册用户5000万以上或者月活跃用户1000万以上的，达到大型网络平台的规模门槛；两项均含本数。"
     scopeNote := "只判断用户规模门槛，不单独决定是否属于大型网络平台；还须结合业务类型复杂和重要影响要件。"
     externalFacts := ["注册用户数、月活跃用户数（人）。"] },
   fun registered monthly =>
     decide (50_000_000 ≤ registered) || decide (10_000_000 ≤ monthly)⟩

/-- 第62条第（八）项：规模门槛、业务类型复杂和重要影响三项均须满足。 -/
@[legal_model] def largePlatformStatus : LegalModel (LargePlatformFacts → FactStatus) :=
  ⟨{ source := srcArt62
     methods := [.literal, .systematic]
     conclusion := "达到注册用户或月活跃用户规模门槛，并且业务类型复杂、网络数据处理活动对国家安全、经济运行、国计民生等具有重要影响的，属于大型网络平台；未达门槛或缺少任一实质要件的，不属于大型网络平台。"
     scopeNote := "用户数达标本身不足以认定大型网络平台，业务类型复杂与重要影响须同时成立；两项定性要件由外部核定，未核时保持未决。"
     externalFacts := ["注册用户数、月活跃用户数、业务类型是否复杂、网络数据处理活动是否有重要影响。"] },
   fun f =>
     if largePlatformUserThreshold.expected f.registeredUsers f.monthlyActiveUsers then
       f.complexBusiness.and f.importantImpact
     else .negated⟩

theorem large_platform_threshold_iff (registered monthly : Nat) :
    largePlatformUserThreshold.expected registered monthly = true ↔
      50_000_000 ≤ registered ∨ 10_000_000 ≤ monthly := by
  simp [largePlatformUserThreshold, decide_eq_true_eq]

theorem large_platform_status_iff (f : LargePlatformFacts) :
    largePlatformStatus.expected f = .established ↔
      (50_000_000 ≤ f.registeredUsers ∨ 10_000_000 ≤ f.monthlyActiveUsers) ∧
        f.complexBusiness = .established ∧ f.importantImpact = .established := by
  by_cases h : largePlatformUserThreshold.expected f.registeredUsers f.monthlyActiveUsers = true
  · have h' : 50_000_000 ≤ f.registeredUsers ∨ 10_000_000 ≤ f.monthlyActiveUsers :=
      (large_platform_threshold_iff _ _).1 h
    simp [largePlatformStatus, h, FactStatus.and_eq_established_iff, h']
  · have h' : ¬ (50_000_000 ≤ f.registeredUsers ∨ 10_000_000 ≤ f.monthlyActiveUsers) := by
      intro hx
      exact h ((large_platform_threshold_iff _ _).2 hx)
    simp [largePlatformStatus, h, h']

theorem large_platform_edges :
    largePlatformStatus.expected
      ⟨49_999_999, 9_999_999, .established, .established⟩ = .negated ∧
    largePlatformStatus.expected
      ⟨50_000_000, 0, .established, .established⟩ = .established ∧
    largePlatformStatus.expected
      ⟨0, 10_000_000, .established, .established⟩ = .established ∧
    largePlatformStatus.expected
      ⟨60_000_000, 0, .negated, .established⟩ = .negated ∧
    largePlatformStatus.expected
      ⟨60_000_000, 0, .undetermined, .established⟩ = .undetermined := by
  decide

/-- 第33条第3款：处理重要数据的大型网络平台还应说明关键业务和供应链数据安全。 -/
@[legal_model] structure LargePlatformReportFacts where
  importantDataProcessor : FactStatus
  platform : LargePlatformFacts
  extraExplanationDone : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def article33ExtraReportBreach :
    LegalModel (LargePlatformReportFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 33) "3"
        "处理重要数据的大型网络平台服务提供者报送的风险评估报告，除包括前款规定的内容外，还应当充分说明关键业务和供应链网络数据安全等情况。"
     methods := [.literal, .systematic]
     supporting := [⟨srcArt62, .companionNorm, "第62条第（八）项界定大型网络平台须同时具备用户规模门槛、业务类型复杂和网络数据处理活动具有重要影响。"⟩]
     conclusion := "属于处理重要数据的大型网络平台服务提供者，未在年度风险评估报告中充分说明关键业务和供应链网络数据安全等情况的，第33条第3款违法条件成立。"
     scopeNote := "“大型网络平台”按第62条第（八）项结合规模与两项实质要件判断；仅用户数达标而业务类型不复杂或影响不重要的，不触发本款。说明是否充分由外部核定。"
     externalFacts := ["是否属于重要数据处理者、注册用户数与月活跃用户数、业务类型是否复杂、是否有重要影响、是否充分说明关键业务和供应链网络数据安全等情况。"] },
   fun f =>
     (f.importantDataProcessor.and (largePlatformStatus.expected f.platform)).and
       f.extraExplanationDone.not⟩

theorem article33_extra_breach_iff (f : LargePlatformReportFacts) :
    article33ExtraReportBreach.expected f = .established ↔
      f.importantDataProcessor = .established ∧
      largePlatformStatus.expected f.platform = .established ∧
      f.extraExplanationDone = .negated := by
  simp [article33ExtraReportBreach, FactStatus.and_eq_established_iff,
    not_eq_established_iff, and_assoc]

theorem article33_extra_edges :
    let platform : LargePlatformFacts := ⟨50_000_000, 0, .established, .established⟩
    article33ExtraReportBreach.expected
      ⟨.established, platform, .negated⟩ = .established ∧
    article33ExtraReportBreach.expected
      ⟨.established, platform, .established⟩ = .negated ∧
    article33ExtraReportBreach.expected
      ⟨.established, { platform with complexBusiness := .negated }, .negated⟩ = .negated ∧
    article33ExtraReportBreach.expected
      ⟨.negated, platform, .negated⟩ = .negated ∧
    article33ExtraReportBreach.expected
      ⟨.established, { platform with importantImpact := .undetermined }, .negated⟩ =
        .undetermined := by
  decide

-- Art 33(4)

@[legal_model] structure NationalSecurityOrderFacts where
  possibleEndangerment : FactStatus
  orderIssued : FactStatus
  immediateMeasuresTaken : FactStatus
  deriving DecidableEq, Repr

/-- 第33条第4款：可能危害国家安全时的责令义务与处理者立即处置义务。 -/
@[legal_model] def article33NationalSecurityOrder :
    LegalModel (NationalSecurityOrderFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 33) "4"
        "重要数据的处理者存在可能危害国家安全的重要数据处理活动的，省级以上有关主管部门应当责令其采取整改或者停止处理重要数据等措施。重要数据的处理者应当按照有关要求立即采取措施。"
     methods := [.literal, .systematic]
     conclusion := "存在可能危害国家安全的重要数据处理活动时，省级以上有关主管部门应责令采取整改或停止处理等措施；主管机关责令后，处理者应立即按要求采取措施。返回的两项依次为主管机关未责令和相对人未立即处置的违法条件。"
     scopeNote := "“可能危害国家安全”由外部核定，不等同于已发生实际危害；责令内容包含整改或者停止处理重要数据等措施，具体措施是否适当不在本模型判断。"
     externalFacts := ["是否存在可能危害国家安全的重要数据处理活动、省级以上有关主管部门是否责令、处理者是否立即按要求采取措施。"] },
   fun f =>
     (f.possibleEndangerment.and f.orderIssued.not,
       f.orderIssued.and f.immediateMeasuresTaken.not)⟩

theorem article33_order_breach_iff (f : NationalSecurityOrderFacts) :
    (article33NationalSecurityOrder.expected f).1 = .established ↔
      f.possibleEndangerment = .established ∧ f.orderIssued = .negated := by
  simp [article33NationalSecurityOrder, FactStatus.and_eq_established_iff,
    not_eq_established_iff]

theorem article33_response_breach_iff (f : NationalSecurityOrderFacts) :
    (article33NationalSecurityOrder.expected f).2 = .established ↔
      f.orderIssued = .established ∧ f.immediateMeasuresTaken = .negated := by
  simp [article33NationalSecurityOrder, FactStatus.and_eq_established_iff,
    not_eq_established_iff]

theorem article33_national_security_edges :
    (article33NationalSecurityOrder.expected
      ⟨.established, .negated, .negated⟩).1 = .established ∧
    (article33NationalSecurityOrder.expected
      ⟨.established, .negated, .negated⟩).2 = .negated ∧
    (article33NationalSecurityOrder.expected
      ⟨.established, .established, .negated⟩).2 = .established ∧
    (article33NationalSecurityOrder.expected
      ⟨.established, .established, .established⟩).2 = .negated ∧
    (article33NationalSecurityOrder.expected
      ⟨.undetermined, .negated, .negated⟩).1 = .undetermined := by
  decide
