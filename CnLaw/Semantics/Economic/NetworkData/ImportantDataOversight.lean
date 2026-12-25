import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《网络数据安全管理条例》重要数据处理者识别、申报与安全治理

国务院令第 790 号，2024-09-24 公布，2025-01-01 施行。
版本来源：`corpus/network_data_security_regulation.md`（已登记语料
`network_data_security_regulation`）。

核对第28、29条第2款、第30条。第28条只把第30条、第32条的重要数据处理者义务
扩及处理1000万人以上个人信息的网络数据处理者，不扩及第31、33条；第32条由
`CnLaw.Semantics.NetworkData.ImportantDataAssessment` 建模。三值事实状态中，
未核事实保持未决；否定仅表示已核事实排除该条件，不代表免责。
-/

namespace CnLaw.Semantics.NetworkData.ImportantDataOversight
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

-- Art 28

/-- 网络数据处理者是否属于重要数据处理者，以及处理的个人信息人数（人）。 -/
@[legal_model] structure ProcessorScopeFacts where
  importantDataProcessor : FactStatus
  personsHandled : Nat
  deriving DecidableEq, Repr

/-- 第28条的人数门槛：处理1000万人以上个人信息的，含本数。 -/
@[legal_model] def article28Threshold : LegalModel (Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 28) "1"
        "网络数据处理者处理1000万人以上个人信息的，还应当遵守本条例第三十条、第三十二条对处理重要数据的网络数据处理者（以下简称重要数据的处理者）作出的规定。"
     methods := [.literal]
     conclusion := "处理1000万人以上个人信息的网络数据处理者达到第28条人数门槛；1000万人以上含本数。"
     scopeNote := "只判断人数门槛，不判断该主体是否属于重要数据处理者；人数指处理的自然人人数，由外部核定。"
     externalFacts := ["实际处理的自然人人数（人）。"] },
   fun persons => FactStatus.ofBool (decide (10_000_000 ≤ persons))⟩

/-- 第28条把第30、32条的重要数据处理者义务扩及达到人数门槛的处理者。 -/
@[legal_model] def article30Or32Applicability :
    LegalModel (ProcessorScopeFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 28) "1"
        "网络数据处理者处理1000万人以上个人信息的，还应当遵守本条例第三十条、第三十二条对处理重要数据的网络数据处理者（以下简称重要数据的处理者）作出的规定。"
     methods := [.literal, .systematic]
     conclusion := "重要数据处理者当然适用第30、32条；非重要数据处理者处理1000万人以上个人信息的，也适用第30、32条。"
     scopeNote := "只确定第30、32条的适用范围。第28条未把第31、33条扩及仅达到人数门槛的处理者；第30、32条各项义务另由对应模型判断。"
     externalFacts := ["是否属于重要数据处理者、实际处理的自然人人数（人）。"] },
   fun f => f.importantDataProcessor.or (article28Threshold.expected f.personsHandled)⟩

theorem article28_threshold_iff (persons : Nat) :
    article28Threshold.expected persons = .established ↔ 10_000_000 ≤ persons := by
  unfold article28Threshold
  by_cases h : 10_000_000 ≤ persons
  · simp [FactStatus.ofBool, h]
  · simp [FactStatus.ofBool, h]

theorem article30Or32_applicability_iff (f : ProcessorScopeFacts) :
    article30Or32Applicability.expected f = .established ↔
      f.importantDataProcessor = .established ∨ 10_000_000 ≤ f.personsHandled := by
  simp [article30Or32Applicability, or_eq_established_iff, article28_threshold_iff]

theorem article28_edges :
    article28Threshold.expected 9_999_999 = .negated ∧
    article28Threshold.expected 10_000_000 = .established ∧
    article30Or32Applicability.expected ⟨.negated, 9_999_999⟩ = .negated ∧
    article30Or32Applicability.expected ⟨.negated, 10_000_000⟩ = .established ∧
    article30Or32Applicability.expected ⟨.undetermined, 10_000_000⟩ = .established ∧
    article30Or32Applicability.expected ⟨.undetermined, 9_999_999⟩ = .undetermined := by
  decide

-- Art 29(2)

/-- 第29条第2款的事实：识别、申报、确认、告知公开与保护责任履行。 -/
@[legal_model] structure IdentificationFacts where
  identificationDone : FactStatus
  identifiedImportantData : FactStatus
  declarationDone : FactStatus
  confirmedImportantData : FactStatus
  notifiedOrPublished : FactStatus
  protectionDone : FactStatus
  deriving DecidableEq, Repr

/-- 第29条第2款：同时判断处理者识别、申报、保护义务与相关地区、部门告知公开义务。 -/
@[legal_model] def article29Rule :
    LegalModel (IdentificationFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 29) "2"
        "网络数据处理者应当按照国家有关规定识别、申报重要数据。对确认为重要数据的，相关地区、部门应当及时向网络数据处理者告知或者公开发布。网络数据处理者应当履行网络数据安全保护责任。"
     methods := [.literal, .systematic]
     conclusion := "对网络数据处理者，未按国家规定识别重要数据，或识别出重要数据而未申报，或已确认的重要数据未履行保护责任的，违法条件成立；对相关地区、部门，已确认重要数据而未告知亦未公开发布的，告知公开义务违反条件成立。返回的两项依次为处理者违法条件与告知公开义务违反条件。"
     scopeNote := "把“识别、申报重要数据”分解为识别程序义务及识别出重要数据后的申报义务；是否识别出、是否经确认均需外部核定。本模型不判断情节轻重和处罚。"
     externalFacts := ["是否按国家规定完成识别、是否识别出重要数据、是否完成申报、是否经确认属于重要数据、是否履行保护责任、是否告知或公开发布。"] },
   fun f =>
     (f.identificationDone.not.or
        ((f.identifiedImportantData.and f.declarationDone.not).or
          (f.confirmedImportantData.and f.protectionDone.not)),
      f.confirmedImportantData.and f.notifiedOrPublished.not)⟩

@[legal_auxiliary "第29条第2款同一解释模型中网络数据处理者违法条件的投影"]
def article29ProcessorBreach (f : IdentificationFacts) : FactStatus :=
  (article29Rule.expected f).1

@[legal_auxiliary "第29条第2款同一解释模型中告知公开义务违反条件的投影"]
def article29NoticeDuty (f : IdentificationFacts) : FactStatus :=
  (article29Rule.expected f).2

theorem article29_processor_breach_iff (f : IdentificationFacts) :
    article29ProcessorBreach f = .established ↔
      f.identificationDone = .negated ∨
        (f.identifiedImportantData = .established ∧ f.declarationDone = .negated) ∨
        (f.confirmedImportantData = .established ∧ f.protectionDone = .negated) := by
  simp [article29ProcessorBreach, article29Rule, FactStatus.and_eq_established_iff,
    or_eq_established_iff, not_eq_established_iff]

theorem article29_notice_duty_iff (f : IdentificationFacts) :
    article29NoticeDuty f = .established ↔
      f.confirmedImportantData = .established ∧ f.notifiedOrPublished = .negated := by
  simp [article29NoticeDuty, article29Rule, FactStatus.and_eq_established_iff, not_eq_established_iff]

theorem article29_edges :
    article29ProcessorBreach
      ⟨.established, .negated, .negated, .negated, .established, .established⟩ = .negated ∧
    article29ProcessorBreach
      ⟨.established, .established, .negated, .established, .established, .established⟩ = .established ∧
    article29ProcessorBreach
      ⟨.undetermined, .negated, .established, .negated, .established, .established⟩ = .undetermined ∧
    article29NoticeDuty
      ⟨.established, .negated, .established, .established, .negated, .established⟩ = .established ∧
    article29NoticeDuty
      ⟨.established, .negated, .established, .negated, .negated, .established⟩ = .negated ∧
    article29NoticeDuty
      ⟨.established, .negated, .established, .undetermined, .negated, .established⟩ = .undetermined := by
  decide

-- Art 30(1)

/-- 第30条安全负责人、管理机构、机构职责与背景审查等事实。 -/
@[legal_model] structure GovernanceFacts where
  responsiblePersonDesignated : FactStatus
  managementBodyDesignated : FactStatus
  systemEstablished : FactStatus
  riskWorkDone : FactStatus
  complaintsHandled : FactStatus
  professionalKnowledge : FactStatus
  managementExperience : FactStatus
  isManagementMember : FactStatus
  directReportRight : FactStatus
  specificImportantData : FactStatus
  backgroundReviewDone : FactStatus
  trainingDone : FactStatus
  deriving DecidableEq, Repr

/-- 第30条第1款：同时判断管理机构三项职责完整性与未明确负责人或管理机构、未履职的违法条件。 -/
@[legal_model] def article30Para1Rule :
    LegalModel (GovernanceFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 30) "1"
        "第三十条　重要数据的处理者应当明确网络数据安全负责人和网络数据安全管理机构。网络数据安全管理机构应当履行下列网络数据安全保护责任：\n（一）制定实施网络数据安全管理制度、操作规程和网络数据安全事件应急预案；\n（二）定期组织开展网络数据安全风险监测、风险评估、应急演练、宣传教育培训等活动，及时处置网络数据安全风险和事件；\n（三）受理并处理网络数据安全投诉、举报。"
     methods := [.literal]
     conclusion := "网络数据安全管理机构应履行制度建设、风险管理和投诉举报处理三项职责；同时，未明确网络数据安全负责人或管理机构，或管理机构未履行三项职责中任一项的，第30条第1款违法条件成立。返回的两项依次为机构职责完整性与第1款违法条件。"
     scopeNote := "三项职责分别按外部核定的实际履行情况输入；不判断内部制度文本的具体质量。本款未被第57条直接列举，本模型只判断义务违反，不判断是否转致其他法律责任。"
     externalFacts := ["负责人与管理机构是否明确、制度建设与预案、风险监测评估演练培训及处置、投诉举报受理处理是否实际完成。"] },
   fun f =>
     let duties := (f.systemEstablished.and f.riskWorkDone).and f.complaintsHandled
     (duties,
       ((f.responsiblePersonDesignated.and f.managementBodyDesignated).and duties).not)⟩

@[legal_auxiliary "第30条第1款同一解释模型中管理机构三项职责完整性的投影"]
def bodyDutiesComplete (f : GovernanceFacts) : FactStatus :=
  (article30Para1Rule.expected f).1

@[legal_auxiliary "第30条第1款同一解释模型中违法条件的投影"]
def article30Para1Breach (f : GovernanceFacts) : FactStatus :=
  (article30Para1Rule.expected f).2

/-- 第30条第2款：负责人专业能力、管理经历、管理层成员身份与直接报告权。 -/
@[legal_model] def article30Para2Breach : LegalModel (GovernanceFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 30) "2"
        "网络数据安全负责人应当具备网络数据安全专业知识和相关管理工作经历，由网络数据处理者管理层成员担任，有权直接向有关主管部门报告网络数据安全情况。"
     methods := [.literal]
     conclusion := "负责人不具备专业知识、无相关管理经历、非管理层成员，或不享有直接向主管部门报告权的，第30条第2款违法条件成立。"
     scopeNote := "四项任职与权限条件须同时满足；专业知识和经历的实际程度由外部按法定要求核定。"
     externalFacts := ["专业知识、相关管理工作经历、是否管理层成员、是否享有直接报告权。"] },
   fun f =>
     ((f.professionalKnowledge.and f.managementExperience).and
       (f.isManagementMember.and f.directReportRight)).not⟩

/-- 第30条第3款：掌握特定种类、规模重要数据时的背景审查与培训义务。 -/
@[legal_model] def article30Para3Breach : LegalModel (GovernanceFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"network_data_security_regulation", "2024-09-24"⟩
        (ArticleId.ordinary 30) "3"
        "掌握有关主管部门规定的特定种类、规模的重要数据的网络数据处理者，应当对网络数据安全负责人和关键岗位的人员进行安全背景审查，加强相关人员培训。审查时，可以申请公安机关、国家安全机关协助。"
     methods := [.literal]
     conclusion := "掌握特定种类、规模重要数据的处理者未对负责人和关键岗位人员进行安全背景审查，或未加强相关人员培训的，违法条件成立。"
     scopeNote := "申请公安机关、国家安全机关协助是“可以申请”的授权，不是违法判断的必要条件。特定种类、规模由主管部门规定和外部核定。"
     externalFacts := ["是否掌握规定的特定种类、规模重要数据，是否完成安全背景审查和培训。"] },
   fun f =>
     f.specificImportantData.and (f.backgroundReviewDone.and f.trainingDone).not⟩

theorem body_duties_complete_iff (f : GovernanceFacts) :
    bodyDutiesComplete f = .established ↔
      f.systemEstablished = .established ∧
      f.riskWorkDone = .established ∧
      f.complaintsHandled = .established := by
  simp [bodyDutiesComplete, article30Para1Rule, FactStatus.and_eq_established_iff, and_assoc]

theorem article30_para1_breach_iff (f : GovernanceFacts) :
    article30Para1Breach f = .established ↔
      f.responsiblePersonDesignated = .negated ∨
      f.managementBodyDesignated = .negated ∨
      f.systemEstablished = .negated ∨
      f.riskWorkDone = .negated ∨
      f.complaintsHandled = .negated := by
  simp [article30Para1Breach, article30Para1Rule, and_eq_negated_iff,
    not_eq_established_iff, or_assoc]

theorem article30_para2_breach_iff (f : GovernanceFacts) :
    article30Para2Breach.expected f = .established ↔
      f.professionalKnowledge = .negated ∨
      f.managementExperience = .negated ∨
      f.isManagementMember = .negated ∨
      f.directReportRight = .negated := by
  simp [article30Para2Breach, and_eq_negated_iff, not_eq_established_iff, or_assoc]

theorem article30_para3_breach_iff (f : GovernanceFacts) :
    article30Para3Breach.expected f = .established ↔
      f.specificImportantData = .established ∧
        (f.backgroundReviewDone = .negated ∨ f.trainingDone = .negated) := by
  simp [article30Para3Breach, FactStatus.and_eq_established_iff,
    and_eq_negated_iff, not_eq_established_iff]

theorem article30_edges :
    article30Para1Breach
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established, .established,
        .negated, .negated, .negated⟩ = .negated ∧
    article30Para1Breach
      ⟨.established, .established, .established, .established, .negated,
        .established, .established, .established, .established,
        .negated, .negated, .negated⟩ = .established ∧
    article30Para2Breach.expected
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established, .negated,
        .negated, .negated, .negated⟩ = .established ∧
    article30Para3Breach.expected
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established, .established,
        .established, .negated, .established⟩ = .established ∧
    article30Para3Breach.expected
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established, .established,
        .negated, .negated, .negated⟩ = .negated ∧
    article30Para3Breach.expected
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established, .established,
        .undetermined, .negated, .negated⟩ = .undetermined := by
  decide
