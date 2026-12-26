import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples

/-!
# 《中华人民共和国国家发展规划法》第三章审查批准余条与第四章实施（第16—19、22—28条）

本模块依据《中华人民共和国国家发展规划法》（2026年3月12日第十四届全国人民代表大会第四次会议通过，
自公布之日起施行；全国目录编号 `cn_02_056`），完整建模第三章尚未建模条文（第16—19条，第20—21条已见 `Adjustment.lean`）与第四章国家发展规划的实施全部条文（第22—28条），共 11 条：
- 第16条：草案经党中央、国务院审议后由国务院提请全国人大审查和批准（第1款），以及提交草案时强制附送上一个规划期总结评估报告等相关材料（第2款，联动第31条）；
- 第17条：提请全国人大审查和批准前，全国人大常委会组织有关专门委员会和常委会工作机构适时开展专题调查研究；
- 第18条：全国人大会议举行前，国务院国家发展规划主管部门向全国人大财经委和有关专门委员会汇报、财经委初步审查并发送初步审查意见（第1款），且初步审查时应当邀请全国人大代表参加（第2款）；
- 第19条：全国人大会议期间三阶段审查批准顺序流程（各代表团及财经委和有关专门委员会审查 → 财经委向大会主席团提出审查结果报告 → 主席团审议通过、印发会议并将批准决议草案提请全体会议表决）；
- 第22条：实施三级职责分工（国务院组织实施 → 主管部门会同有关部门拟订实施意见报经批准后实施 → 各地区、各部门明确具体工作安排和推进措施）；
- 第23条：年度计划与国家发展规划的法定衔接、指标分解、年度间综合平衡（第1款），年度计划提请全国人大审查批准及执行情况向全国人大及其常委会报告（第2款），以及主管部门会同有关部门具体编制（第3款）；
- 第24条：国家级国土空间规划、专项规划、区域规划依据国家发展规划编制并适时调整（第2款），以及目录清单、备案、衔接协调与信息共享机制保障七方面协调一致（第3款）；
- 第25条：国家发展规划与宏观政策取向一致性机制，明列财政、货币、产业、科技、价格、就业、消费、投资、贸易、土地十类宏观政策协同发力；
- 第26条：各地区、各部门政策符合产业发展结构调整方向和区域发展空间格局优化方向（第1款），重大生产力布局和自然资源、人口、生态环境、社会四类公共政策服从并服务于国家发展规划（第2款）；
- 第27条：合理配置公共资源、引导社会资源支持“三重大”（第1款），以及中央财政资金优先投向“三重大”且管理和使用严格遵守预算相关法律法规（第2款）；
- 第28条：国务院加强实施情况动态监测和评估并将其作为改进实施重要依据（第1款），由国务院国家发展规划主管部门会同国家有关部门承担具体工作（第2款）。

## 建模口径与边界
- 所有条文引文均逐字核对 `lexifina/china-law@8cfb75cfc5`（`法律/国家发展规划法`），版本标识为 `"2026-03-12"`。
- 第19条旧接口按列举顺序采用有序步骤列表与 `Sublist` 检查（呼应 `Adjustment.lean` 的第21条调整程序建模风格），同时区分事件记录穷尽与非穷尽情形以保留 `.undetermined`。
-/

namespace CnLaw.Semantics.Constitutional.DevelopmentPlanning.ReviewAndImplementation

open CnLaw
open CnLaw.Organization
open CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
  (factAny factAny_eq_established_iff factAny_eq_negated_iff
   factAnd_eq_negated_iff factOr_eq_established_iff factAll_eq_negated_iff)

@[legal_source] def review16p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 16, "1"⟩
  quotation := "国家发展规划草案报党中央、国务院审议后，由国务院按照法律规定程序提请全国人民代表大会审查和批准。"

@[legal_source] def review16p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 16, "2"⟩
  quotation := "国务院向全国人民代表大会提交国家发展规划草案时，应当附送上一个规划期国家发展规划实施情况总结评估报告等相关材料。"

@[legal_source] def review17p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 17, "1"⟩
  quotation := "国家发展规划草案提请全国人民代表大会审查和批准前，全国人民代表大会常务委员会组织全国人民代表大会有关专门委员会和常务委员会工作机构围绕国家发展规划编制工作适时开展专题调查研究。"

@[legal_source] def review18p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 18, "1"⟩
  quotation := "全国人民代表大会会议举行前，国务院国家发展规划主管部门应当就国家发展规划编制的基本情况、初步方案等向全国人民代表大会财政经济委员会和有关专门委员会汇报，由财政经济委员会进行初步审查。初步审查意见送国务院国家发展规划主管部门。"

@[legal_source] def review18p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 18, "2"⟩
  quotation := "财政经济委员会进行初步审查时，应当邀请全国人民代表大会代表参加。"

@[legal_source] def review19p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 19, "1"⟩
  quotation := "全国人民代表大会举行会议时，国家发展规划草案由各代表团进行审查，并由财政经济委员会和有关专门委员会审查。"

@[legal_source] def review19p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 19, "2"⟩
  quotation := "财政经济委员会根据各代表团和有关专门委员会的审查意见，对国家发展规划草案进行审查，向全国人民代表大会主席团提出审查结果报告。"

@[legal_source] def review19p3Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 19, "3"⟩
  quotation := "全国人民代表大会主席团审议通过审查结果报告后，印发会议，并将关于批准国家发展规划的决议草案提请全国人民代表大会全体会议表决。"

@[legal_source] def review22p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 22, "1"⟩
  quotation := "国务院负责组织实施国家发展规划。"

@[legal_source] def review22p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 22, "2"⟩
  quotation := "国务院国家发展规划主管部门会同国家有关部门拟订国家发展规划实施意见，按照规定程序报经批准后实施。"

@[legal_source] def review22p3Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 22, "3"⟩
  quotation := "各地区、各部门应当根据国家发展规划及其实施意见，明确涉及本地区、本领域的具体工作安排和推进措施。"

@[legal_source] def review23p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 23, "1"⟩
  quotation := "国务院组织编制国民经济和社会发展年度计划，应当与国家发展规划保持衔接，贯彻国家发展规划提出的发展目标和重大战略任务，将国家发展规划确定的主要指标分解纳入年度指标体系，设置年度目标，做好年度间综合平衡，并根据国家发展规划确定的重大战略任务等合理确定年度工作重点。"

@[legal_source] def review23p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 23, "2"⟩
  quotation := "国民经济和社会发展年度计划按照法律规定程序提请全国人民代表大会审查和批准后执行。国务院按照法律规定程序向全国人民代表大会及其常务委员会报告国民经济和社会发展年度计划执行情况。"

@[legal_source] def review23p3Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 23, "3"⟩
  quotation := "国务院国家发展规划主管部门会同国家有关部门承担国民经济和社会发展年度计划的具体编制工作。"

@[legal_source] def review24p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 24, "1"⟩
  quotation := "国家统筹各级各类规划编制，加强规划间衔接协调。"

@[legal_source] def review24p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 24, "2"⟩
  quotation := "国家级国土空间规划、专项规划、区域规划应当依据国家发展规划编制，并按规定适时调整。"

@[legal_source] def review24p3Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 24, "3"⟩
  quotation := "国家健全国土空间规划、专项规划、区域规划等各级各类规划落实国家发展规划的机制，健全和规范规划编制目录清单、备案、衔接协调等管理制度，加强信息共享，保证各级各类规划与国家发展规划在主要目标、发展方向、总体布局、重大战略任务、重大政策举措、重大工程项目、风险防控等方面协调一致。"

@[legal_source] def review25p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 25, "1"⟩
  quotation := "国家健全国家发展规划与宏观政策协调和工作协同机制，结合经济社会发展形势，围绕实施国家发展规划，合理确定宏观政策取向，促进财政、货币、产业、科技、价格、就业、消费、投资、贸易、土地等政策协同发力，增强宏观政策取向一致性。"

@[legal_source] def review26p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 26, "1"⟩
  quotation := "各地区、各部门制定政策，应当符合国家发展规划确定的产业发展和结构调整方向、区域发展和空间格局优化方向。"

@[legal_source] def review26p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 26, "2"⟩
  quotation := "重大生产力布局和自然资源、人口、生态环境、社会等公共政策的制定，应当服从国家发展规划，服务于国家发展规划的实施。"

@[legal_source] def review27p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 27, "1"⟩
  quotation := "各地区、各部门应当合理配置公共资源、积极引导社会资源，支持实施国家发展规划确定的重大战略任务、重大政策举措、重大工程项目。"

@[legal_source] def review27p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 27, "2"⟩
  quotation := "中央财政资金优先投向国家发展规划确定的重大战略任务、重大政策举措、重大工程项目，中央财政资金的管理和使用应当按照预算相关法律法规执行。"

@[legal_source] def review28p1Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 28, "1"⟩
  quotation := "国务院加强对国家发展规划实施情况的动态监测和评估，监测评估结果作为加强和改进国家发展规划实施的重要依据。"

@[legal_source] def review28p2Source : LawSource.SourceText where
  provision := ⟨.registered "cn_02_056", "2026-03-12", .ordinary 28, "2"⟩
  quotation := "国务院国家发展规划主管部门会同国家有关部门承担动态监测和评估的具体工作。"

/-! ## 第16条：提请全国人大审查和批准及附送上期总结评估报告 -/

/-- 第16条明列提请全国人大审查和批准的前置审议、依法提请及附送材料要件。 -/
@[legal_model, legal_non_action] inductive Art16SubmissionElement where
  | partyAndStateCouncilDeliberated
  | submittedByStateCouncilToNpc
  | priorSummaryEvaluationAttached
  deriving DecidableEq, Repr

@[legal_model] def art16Elements : LegalModel (List Art16SubmissionElement) :=
  LegalModel.literal
    review16p1Source
    "第16条第1款要求经党中央、国务院审议后由国务院依法提请全国人大审查和批准；第2款要求提交草案时附送上一个规划期国家发展规划实施情况总结评估报告等相关材料。"
    "第2款附送总结评估报告与第31条形成法定程序闭环；未附送总结评估报告即构成提请材料欠缺。"
    [.partyAndStateCouncilDeliberated, .submittedByStateCouncilToNpc, .priorSummaryEvaluationAttached]
    (supporting := [.related
      review16p2Source
      "第16条第2款强制要求提交国家发展规划草案时附送上一个规划期总结评估报告等相关材料。"])
    (externalFacts := ["草案是否已经党中央和国务院审议、是否由国务院依法提请全国人大、是否附送上一规划期总结评估报告。"])

@[legal_model] def art16ElementsMapping : LegalModel.EnumerationMapping art16Elements :=
  art16Elements.mapAtoms
    [("报党中央、国务院审议后", .partyAndStateCouncilDeliberated),
     ("由国务院按照法律规定程序提请全国人民代表大会审查和批准", .submittedByStateCouncilToNpc),
     ("上一个规划期国家发展规划实施情况总结评估报告", .priorSummaryEvaluationAttached)]

/-- 判定国务院向全国人大提请审查批准国家发展规划草案的程序与附送材料是否齐备。 -/
@[legal_model] def evalArt16 (met : Art16SubmissionElement → FactStatus) : FactStatus :=
  FactStatus.all (art16Elements.expected.map met)

@[legal_model] def art16Model : LegalModel ((Art16SubmissionElement → FactStatus) → FactStatus) :=
  art16Elements.withExpected evalArt16
    (conclusion := "前置审议、国务院依法提请及附送上一规划期总结评估报告三项要件均须具备。")

/-- 全称性质：第16条提请全国人大审查批准程序完备三值完整刻画。 -/
theorem art16_npc_submission_iff (f : Art16SubmissionElement → FactStatus) :
    (art16Model.expected f = .established ↔ ∀ e : Art16SubmissionElement, f e = .established) ∧
    (art16Model.expected f = .negated ↔ ∃ e : Art16SubmissionElement, f e = .negated) := by
  constructor
  · change FactStatus.all (art16Elements.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art16Elements, LegalModel.literal]
    constructor
    · intro h e; exact h (f e) (List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact h e
  · change FactStatus.all (art16Elements.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art16Elements, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact ⟨e, hxn⟩
    · rintro ⟨e, he⟩; exact ⟨f e, List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩, he⟩

/-! ## 第17条：全国人大常委会提请前专题调查研究 -/

/-- 第17条明列由全国人大常委会组织开展专题调查研究的两类机构。 -/
@[legal_model, legal_non_action] inductive Art17ResearchBody where
  | npcSpecialCommittees
  | standingCommitteeWorkingBodies
  deriving DecidableEq, Repr

@[legal_model] def art17Bodies : LegalModel (List Art17ResearchBody) :=
  LegalModel.literal
    review17p1Source
    "第17条规定在草案提请全国人大审查和批准前，由全国人大常委会组织全国人大有关专门委员会和常委会工作机构适时开展专题调查研究。"
    "按机构类别核对提请前的适时调研，同一次活动可覆盖两类机构。"
    [.npcSpecialCommittees, .standingCommitteeWorkingBodies]
    (externalFacts := ["常委会组织调研的主题、参与机构、发生序位及适时性。"])

@[legal_model] def art17BodiesMapping : LegalModel.EnumerationMapping art17Bodies :=
  art17Bodies.mapAtoms
    [("全国人民代表大会有关专门委员会", .npcSpecialCommittees),
     ("常务委员会工作机构", .standingCommitteeWorkingBodies)]

/-- 第17条提请前专题调研评估输入。 -/
@[legal_model] structure Art17Facts where
  beforeNpcSubmission : FactStatus
  organizedByStandingCommittee : FactStatus
  bodyConductedResearch : Art17ResearchBody → FactStatus

/-- 判定提请前专题调查研究是否符合第17条时间与机构要件。 -/
@[legal_model] def evalArt17 (f : Art17Facts) : FactStatus :=
  (f.beforeNpcSubmission.and f.organizedByStandingCommittee).and
    (FactStatus.all (art17Bodies.expected.map f.bodyConductedResearch))

@[legal_model] def art17Model : LegalModel (Art17Facts → FactStatus) :=
  art17Bodies.withExpected evalArt17
    (conclusion := "须在提请全国人大审查批准前由常委会组织有关专门委员会与常委会工作机构开展专题调研。")

/-- 全称性质：第17条提请前专题调研合规三值完整刻画。 -/
theorem art17_pre_submission_research_iff (f : Art17Facts) :
    (art17Model.expected f = .established ↔
      f.beforeNpcSubmission = .established ∧
      f.organizedByStandingCommittee = .established ∧
      f.bodyConductedResearch .npcSpecialCommittees = .established ∧
      f.bodyConductedResearch .standingCommitteeWorkingBodies = .established) ∧
    (art17Model.expected f = .negated ↔
      f.beforeNpcSubmission = .negated ∨
      f.organizedByStandingCommittee = .negated ∨
      f.bodyConductedResearch .npcSpecialCommittees = .negated ∨
      f.bodyConductedResearch .standingCommitteeWorkingBodies = .negated) := by
  constructor
  · change evalArt17 f = .established ↔ _
    simp [evalArt17, art17Bodies, LegalModel.literal, FactStatus.all,
      FactStatus.and_eq_established_iff, and_assoc]
  · change evalArt17 f = .negated ↔ _
    simp [evalArt17, art17Bodies, LegalModel.literal, FactStatus.all,
      factAnd_eq_negated_iff, or_assoc]

/-! ## 第18条：全国人大会议前初步审查程序与邀请人大代表参加 -/

/-- 第18条明列会议举行前初步审查的四个必要程序环节。 -/
@[legal_model, legal_non_action] inductive Art18PreReviewStep where
  | deptReportsToCommittees
  | financialCommitteePreliminaryReview
  | npcDeputiesInvited
  | preliminaryOpinionDeliveredToDept
  deriving DecidableEq, Repr

@[legal_model] def art18Steps : LegalModel (List Art18PreReviewStep) :=
  LegalModel.literal
    review18p1Source
    "按第18条两款合读的会前完成口径，核对主管部门汇报、财政经济委员会初步审查、邀请全国人大代表参加、将初步审查意见送主管部门四个环节。"
    "第2款明确“应当邀请全国人民代表大会代表参加”，核对邀请而非实际出席。意见送交是否也须在会前完成，留待法学复核。"
    [.deptReportsToCommittees, .financialCommitteePreliminaryReview,
      .npcDeputiesInvited, .preliminaryOpinionDeliveredToDept]
    (supporting := [.related
      review18p2Source
      "第18条第2款强制规定财经委初步审查时应当邀请全国人民代表大会代表参加。"])
    (externalFacts := ["是否在全国人大会议举行前完成及四个程序环节是否全部履行。"])

@[legal_model] def art18StepsMapping : LegalModel.EnumerationMapping art18Steps :=
  art18Steps.mapAtoms
    [("向全国人民代表大会财政经济委员会和有关专门委员会汇报", .deptReportsToCommittees),
     ("由财政经济委员会进行初步审查", .financialCommitteePreliminaryReview),
     ("邀请全国人民代表大会代表参加", .npcDeputiesInvited),
     ("初步审查意见送国务院国家发展规划主管部门", .preliminaryOpinionDeliveredToDept)]

/-- 第18条会前初步审查评估输入。 -/
@[legal_model] structure Art18Facts where
  beforeNpcSession : FactStatus
  stepCompleted : Art18PreReviewStep → FactStatus

/-- 判定全国人大会议举行前初步审查程序是否完整履行。 -/
@[legal_model] def evalArt18 (f : Art18Facts) : FactStatus :=
  f.beforeNpcSession.and (FactStatus.all (art18Steps.expected.map f.stepCompleted))

@[legal_model] def art18Model : LegalModel (Art18Facts → FactStatus) :=
  art18Steps.withExpected evalArt18
    (conclusion := "须在全国人大会议举行前完成主管部门汇报、财经委初步审查、邀请全国人大代表参加及送交初步审查意见。")

/-- 全称性质：第18条会前初步审查完整履行三值完整刻画。 -/
theorem art18_preliminary_review_iff (f : Art18Facts) :
    (art18Model.expected f = .established ↔
      f.beforeNpcSession = .established ∧
      (∀ s : Art18PreReviewStep, f.stepCompleted s = .established)) ∧
    (art18Model.expected f = .negated ↔
      f.beforeNpcSession = .negated ∨
      (∃ s : Art18PreReviewStep, f.stepCompleted s = .negated)) := by
  constructor
  · change evalArt18 f = .established ↔ _
    simp only [evalArt18, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art18Steps, LegalModel.literal]
    constructor
    · rintro ⟨hb, hall⟩
      refine ⟨hb, fun s => hall (f.stepCompleted s) (List.mem_map.mpr ⟨s, ?_, rfl⟩)⟩
      cases s <;> decide
    · rintro ⟨hb, hall⟩
      refine ⟨hb, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
      exact hall s
  · change evalArt18 f = .negated ↔ _
    simp only [evalArt18, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art18Steps, LegalModel.literal]
    constructor
    · rintro (hb | ⟨x, hx, hxn⟩)
      · exact Or.inl hb
      · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact Or.inr ⟨s, hxn⟩
    · rintro (hb | ⟨s, hs⟩)
      · exact Or.inl hb
      · refine Or.inr ⟨f.stepCompleted s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
        cases s <;> decide

/-- 程序边界定理：财经委初步审查未邀请全国人大代表参加的，即使其余三个环节均已完成，亦不合第18条。 -/
theorem art18_without_deputies_negates :
    art18Model.expected ⟨.established, fun | .npcDeputiesInvited => .negated | _ => .established⟩ = .negated := by
  decide

/-! ## 第19条：全国人大会议期间三阶段有序审查批准流程 -/

/-- 第19条三款明列的全国人大会议期间国家发展规划草案审查批准有序步骤。 -/
@[legal_model, legal_action] inductive Art19SessionStep where
  | delegationsReview             -- 各代表团审查
  | committeesReview              -- 财经委和有关专门委员会审查
  | reportToPresidium             -- 财经委向大会主席团提出审查结果报告
  | presidiumAdoptAndDistribute   -- 主席团审议通过审查结果报告并印发会议
  | plenaryVoteOnResolution       -- 将批准决议草案提请全体会议表决
  deriving DecidableEq, Repr

@[legal_model] def art19Steps : LegalModel (List Art19SessionStep) :=
  LegalModel.literal
    review19p1Source
    "第19条三款规定全国人大会议期间草案须经各代表团与财经委及专门委员会审查、财经委向主席团提审查结果报告、主席团审议通过印发并将批准决议草案提请全体会议表决的完整有序流程。"
    "按同一草案同一会次的列举顺序匹配日志。印发先于提请是该日志口径，条文未明示二者相互先后。"
    [.delegationsReview, .committeesReview, .reportToPresidium,
      .presidiumAdoptAndDistribute, .plenaryVoteOnResolution]
    (methods := [.literal, .systematic])
    (supporting := [
      .related review19p2Source
        "第19条第2款规定财经委综合审查意见向大会主席团提出审查结果报告。",
      .related review19p3Source
        "第19条第3款规定主席团审议通过审查结果报告、印发会议并将批准决议草案提请全体会议表决。"])
    (assumptions := ["第1款各代表团审查与专门委员会审查在会议期间可并行，但二者均须先于第2款财经委综合意见向主席团提交审查结果报告。"])
    (externalFacts := ["会议记录是否已穷尽核实及各环节发生先后。"])

@[legal_model] def art19StepsMapping : LegalModel.EnumerationMapping art19Steps :=
  art19Steps.mapAtoms
    [("由各代表团进行审查", .delegationsReview),
     ("由财政经济委员会和有关专门委员会审查", .committeesReview),
     ("向全国人民代表大会主席团提出审查结果报告", .reportToPresidium),
     ("全国人民代表大会主席团审议通过审查结果报告后，印发会议", .presidiumAdoptAndDistribute),
     ("将关于批准国家发展规划的决议草案提请全国人民代表大会全体会议表决", .plenaryVoteOnResolution)]

/-- 第19条会议步骤到跨专题共享动作词汇的显式适配器。 -/
@[legal_model] def art19StepActions :
    LegalModel (Art19SessionStep → List CnLaw.Semantics.Shared.ActionVocabulary.Action) :=
  art19Steps.withExpected fun
    | .delegationsReview => [.examine]
    | .committeesReview => [.examine]
    | .reportToPresidium => [.examine, .report]
    | .presidiumAdoptAndDistribute => [.deliberate, .pass, .issue]
    | .plenaryVoteOnResolution => [.submit, .vote]

/-- 检查事件序列是否满足第19条三阶段先后关系：允许第1款代表团审查与专门委员会审查互换先后，但二者均须在“提审查结果报告 → 主席团审议通过印发 → 提请全体会议表决”之前完成；记录未穷尽且尚未满足时保留 `.undetermined`。 -/
@[legal_model] def evalArt19Procedure (events : List Art19SessionStep) (recordComplete : Bool) : FactStatus :=
  let orderA : List Art19SessionStep :=
    [.delegationsReview, .committeesReview, .reportToPresidium,
      .presidiumAdoptAndDistribute, .plenaryVoteOnResolution]
  let orderB : List Art19SessionStep :=
    [.committeesReview, .delegationsReview, .reportToPresidium,
      .presidiumAdoptAndDistribute, .plenaryVoteOnResolution]
  if orderA.Sublist events || orderB.Sublist events then .established
  else if recordComplete then .negated else .undetermined

@[legal_model] def art19Model : LegalModel (List Art19SessionStep → Bool → FactStatus) :=
  art19Steps.withExpected evalArt19Procedure
    (conclusion := "允许代表团审查与专门委员会审查以任意先后完成，其后按列举顺序匹配提出报告、主席团审议通过印发、提请全体会议表决。")

/-- 全称性质：三态完整刻画第19条会议审查批准程序（任意事件序列在记录完整与不完整下的成立、否定与未决充要条件，及绕过主席团审议通过印发环节时的边界）。 -/
theorem art19_without_presidium_approval_negates (xs : List Art19SessionStep) (c : Bool) :
    let matched : Prop :=
      [Art19SessionStep.delegationsReview, .committeesReview, .reportToPresidium,
          .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs ∨
        [Art19SessionStep.committeesReview, .delegationsReview, .reportToPresidium,
          .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs
    (art19Model.expected xs c = .established ↔ matched) ∧
    (art19Model.expected xs c = .negated ↔ ¬ matched ∧ c = true) ∧
    (art19Model.expected xs c = .undetermined ↔ ¬ matched ∧ c = false) ∧
    (Art19SessionStep.presidiumAdoptAndDistribute ∉ xs →
      art19Model.expected xs true = .negated ∧ art19Model.expected xs false = .undetermined) := by
  dsimp only
  refine ⟨?_, ?_, ?_, ?_⟩
  · change evalArt19Procedure xs c = .established ↔ _
    unfold evalArt19Procedure
    by_cases h1 : [Art19SessionStep.delegationsReview, .committeesReview, .reportToPresidium,
        .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs
    · simp [h1]
    · by_cases h2 : [Art19SessionStep.committeesReview, .delegationsReview, .reportToPresidium,
          .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs
      · simp [h1, h2]
      · cases c <;> simp [h1, h2]
  · change evalArt19Procedure xs c = .negated ↔ _
    unfold evalArt19Procedure
    by_cases h1 : [Art19SessionStep.delegationsReview, .committeesReview, .reportToPresidium,
        .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs
    · simp [h1]
    · by_cases h2 : [Art19SessionStep.committeesReview, .delegationsReview, .reportToPresidium,
          .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs
      · simp [h1, h2]
      · cases c <;> simp [h1, h2]
  · change evalArt19Procedure xs c = .undetermined ↔ _
    unfold evalArt19Procedure
    by_cases h1 : [Art19SessionStep.delegationsReview, .committeesReview, .reportToPresidium,
        .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs
    · simp [h1]
    · by_cases h2 : [Art19SessionStep.committeesReview, .delegationsReview, .reportToPresidium,
          .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs
      · simp [h1, h2]
      · cases c <;> simp [h1, h2]
  · intro h
    have ha : ¬ ([Art19SessionStep.delegationsReview, .committeesReview, .reportToPresidium,
        .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs) :=
      fun hs => h (hs.subset (by simp))
    have hb : ¬ ([Art19SessionStep.committeesReview, .delegationsReview, .reportToPresidium,
        .presidiumAdoptAndDistribute, .plenaryVoteOnResolution].Sublist xs) :=
      fun hs => h (hs.subset (by simp))
    simp [art19Model, evalArt19Procedure, art19Steps, LegalModel.withExpected, ha, hb]

/-! ## 第22条：实施三级职责分工 -/

/-- 第22条三款明列的实施组织分工三层环节。 -/
@[legal_model, legal_non_action] inductive Art22ImplTier where
  | stateCouncilOrganizesImpl
  | implementationOpinionApproved
  | regionsAndDeptsConcreteMeasures
  deriving DecidableEq, Repr

@[legal_model] def art22Tiers : LegalModel (List Art22ImplTier) :=
  LegalModel.literal
    review22p1Source
    "第22条三款构建国务院组织实施、主管部门会同有关部门拟订实施意见并报经批准后实施、各地区各部门明确具体工作安排和推进措施的三级实施链条。"
    "实施意见须“按照规定程序报经批准后实施”，未经批准不得作为正式实施意见推行。"
    [.stateCouncilOrganizesImpl, .implementationOpinionApproved, .regionsAndDeptsConcreteMeasures]
    (supporting := [
      .related review22p2Source
        "第22条第2款规定实施意见须按规定程序报经批准后实施。",
      .related review22p3Source
        "第22条第3款规定各地区各部门明确本地区本领域具体工作安排和推进措施。"])
    (externalFacts := ["三级实施环节及实施意见报批程序是否均已落实。"])

@[legal_model] def art22TiersMapping : LegalModel.EnumerationMapping art22Tiers :=
  art22Tiers.mapAtoms
    [("国务院负责组织实施国家发展规划", .stateCouncilOrganizesImpl),
     ("按照规定程序报经批准后实施", .implementationOpinionApproved),
     ("明确涉及本地区、本领域的具体工作安排和推进措施", .regionsAndDeptsConcreteMeasures)]

/-- 判定第22条三级实施分工是否完整落实。 -/
@[legal_model] def evalArt22 (met : Art22ImplTier → FactStatus) : FactStatus :=
  FactStatus.all (art22Tiers.expected.map met)

@[legal_model] def art22Model : LegalModel ((Art22ImplTier → FactStatus) → FactStatus) :=
  art22Tiers.withExpected evalArt22
    (conclusion := "国务院组织实施、实施意见报批实施及各地区各部门具体安排三环节均须具备。")

/-- 全称性质：第22条三级实施分工三值完整刻画。 -/
theorem art22_implementation_chain_iff (f : Art22ImplTier → FactStatus) :
    (art22Model.expected f = .established ↔ ∀ t : Art22ImplTier, f t = .established) ∧
    (art22Model.expected f = .negated ↔ ∃ t : Art22ImplTier, f t = .negated) := by
  constructor
  · change FactStatus.all (art22Tiers.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art22Tiers, LegalModel.literal]
    constructor
    · intro h t; exact h (f t) (List.mem_map.mpr ⟨t, by cases t <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨t, _, rfl⟩; exact h t
  · change FactStatus.all (art22Tiers.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art22Tiers, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨t, _, rfl⟩; exact ⟨t, hxn⟩
    · rintro ⟨t, ht⟩; exact ⟨f t, List.mem_map.mpr ⟨t, by cases t <;> decide, rfl⟩, ht⟩

/-! ## 第23条：年度计划与国家发展规划衔接及人大审查报告 -/

/-- 第23条三款明列的年度计划编制与审查报告五项法定要件。 -/
@[legal_model, legal_non_action] inductive Art23AnnualPlanReq where
  | alignedWithFiveYearPlan
  | indicatorsDecomposedAndBalanced
  | draftedByCompetentDeptJointly
  | approvedByNpcBeforeExecution
  | executionReportedToNpcAndSc
  deriving DecidableEq, Repr

@[legal_model] def art23Reqs : LegalModel (List Art23AnnualPlanReq) :=
  LegalModel.literal
    review23p1Source
    "第23条三款要求年度计划与国家发展规划保持衔接、分解指标并做好年度间综合平衡，由主管部门会同有关部门具体编制，提请全国人大审查批准后执行并向全国人大及其常委会报告执行情况。"
    "年度计划未经全国人大审查批准不得执行。"
    [.alignedWithFiveYearPlan, .indicatorsDecomposedAndBalanced, .draftedByCompetentDeptJointly,
      .approvedByNpcBeforeExecution, .executionReportedToNpcAndSc]
    (supporting := [
      .related review23p2Source
        "第23条第2款规定年度计划经全国人大审查批准后执行并向全国人大及其常委会报告执行情况。",
      .related review23p3Source
        "第23条第3款规定国务院国家发展规划主管部门会同国家有关部门承担年度计划具体编制。"])
    (externalFacts := ["年度计划与五年规划衔接、指标分解平衡、联合编制、人大批准与报告执行情况。"])

@[legal_model] def art23ReqsMapping : LegalModel.EnumerationMapping art23Reqs :=
  art23Reqs.mapAtoms
    [("与国家发展规划保持衔接", .alignedWithFiveYearPlan),
     ("将国家发展规划确定的主要指标分解纳入年度指标体系", .indicatorsDecomposedAndBalanced),
     ("国务院国家发展规划主管部门会同国家有关部门承担国民经济和社会发展年度计划的具体编制工作", .draftedByCompetentDeptJointly),
     ("提请全国人民代表大会审查和批准后执行", .approvedByNpcBeforeExecution),
     ("向全国人民代表大会及其常务委员会报告国民经济和社会发展年度计划执行情况", .executionReportedToNpcAndSc)]

/-- 判定年度计划全流程是否符合第23条三款五项要件。 -/
@[legal_model] def evalArt23 (met : Art23AnnualPlanReq → FactStatus) : FactStatus :=
  FactStatus.all (art23Reqs.expected.map met)

@[legal_model] def art23Model : LegalModel ((Art23AnnualPlanReq → FactStatus) → FactStatus) :=
  art23Reqs.withExpected evalArt23
    (conclusion := "年度计划衔接分解、联合编制、经全国人大批准执行及向全国人大及其常委会报告五项要件均须具备。")

/-- 全称性质：第23条年度计划衔接与审查报告合规三值完整刻画。 -/
theorem art23_annual_plan_iff (f : Art23AnnualPlanReq → FactStatus) :
    (art23Model.expected f = .established ↔ ∀ r : Art23AnnualPlanReq, f r = .established) ∧
    (art23Model.expected f = .negated ↔ ∃ r : Art23AnnualPlanReq, f r = .negated) := by
  constructor
  · change FactStatus.all (art23Reqs.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art23Reqs, LegalModel.literal]
    constructor
    · intro h r; exact h (f r) (List.mem_map.mpr ⟨r, by cases r <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact h r
  · change FactStatus.all (art23Reqs.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art23Reqs, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact ⟨r, hxn⟩
    · rintro ⟨r, hr⟩; exact ⟨f r, List.mem_map.mpr ⟨r, by cases r <;> decide, rfl⟩, hr⟩

/-! ## 第24条：规划间衔接协调与七方面协调一致 -/

/-- 第24条第3款明列的各级各类规划与国家发展规划须保持协调一致的七个方面。 -/
@[legal_model, legal_non_action] inductive Art24AlignmentAspect where
  | mainGoals
  | developmentDirection
  | overallLayout
  | majorStrategicTasks
  | majorPolicyMeasures
  | majorProjects
  | riskPreventionAndControl
  deriving DecidableEq, Repr

@[legal_model] def art24Aspects : LegalModel (List Art24AlignmentAspect) :=
  LegalModel.literal
    review24p3Source
    "第24条要求国家级国土空间规划、专项规划、区域规划依据国家发展规划编制并适时调整，且各级各类规划须在主要目标、发展方向、总体布局、重大战略任务、重大政策举措、重大工程项目、风险防控七方面与国家发展规划保持协调一致。"
    "联动第1款统筹规划编制与第2款国家级下位规划依据编制和适时调整义务。"
    [.mainGoals, .developmentDirection, .overallLayout, .majorStrategicTasks,
      .majorPolicyMeasures, .majorProjects, .riskPreventionAndControl]
    (supporting := [
      .related review24p1Source
        "第24条第1款确立统筹各级各类规划编制和衔接协调总原则。",
      .related review24p2Source
        "第24条第2款规定国家级国土空间规划、专项规划、区域规划依据国家发展规划编制并按规定适时调整。"])
    (externalFacts := ["规划所属类别、国家级规划是否依据国家发展规划编制、是否触发按规定适时调整情形及是否已适时调整、是否履行目录清单备案衔接机制及七方面是否全部协调一致。"])

@[legal_model] def art24AspectsMapping : LegalModel.EnumerationMapping art24Aspects :=
  art24Aspects.mapAtoms
    [("主要目标", .mainGoals),
     ("发展方向", .developmentDirection),
     ("总体布局", .overallLayout),
     ("重大战略任务", .majorStrategicTasks),
     ("重大政策举措", .majorPolicyMeasures),
     ("重大工程项目", .majorProjects),
     ("风险防控", .riskPreventionAndControl)]

/-- 第24条第2款明列的三类国家级下位规划类别及其他各级各类规划辅助边界。 -/
@[legal_model, legal_non_action] inductive Art24PlanCategory where
  | nationalTerritorialSpatial
  | nationalSpecial
  | nationalRegional
  | otherSubordinatePlan
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于区分第24条第2款明列的三类国家级规划之外的其他各级各类规划"]
  Art24PlanCategory.otherSubordinatePlan

@[legal_model] def art24NationalCategories : LegalModel (List Art24PlanCategory) :=
  LegalModel.literal
    review24p2Source
    "第24条第2款对国家级国土空间规划、专项规划、区域规划设定依据国家发展规划编制及按规定适时调整两项义务。"
    "须调整而未按规定适时调整的判定否定，须调整但履行情况待证的保持未决，无须调整的该项不受影响。"
    [.nationalTerritorialSpatial, .nationalSpecial, .nationalRegional]
    (externalFacts := ["规划是否属于国家级国土空间/专项/区域规划、是否触发规定调整情形及是否已按规定适时调整。"])

@[legal_model] def art24NationalCategoriesMapping :
    LegalModel.EnumerationMapping art24NationalCategories :=
  art24NationalCategories.mapAtoms
    [("国土空间规划", .nationalTerritorialSpatial),
     ("专项规划", .nationalSpecial),
     ("区域规划", .nationalRegional)]

/-- 第24条规划编制、适时调整与衔接协调评估输入。 -/
@[legal_model] structure Art24Facts where
  planCategory : Art24PlanCategory
  compiledOnNationalPlanBasis : FactStatus
  adjustmentRequiredByRules : FactStatus
  timelyAdjustedAsRequired : FactStatus
  catalogFilingAndInfoSharingMet : FactStatus
  aspectAligned : Art24AlignmentAspect → FactStatus

/-- 判定各级各类规划是否符合第24条三款要求：三类国家级规划额外核验第2款“依据国家发展规划编制”与“按规定适时调整”（须调未调为否、须调待证为待、无须调整不受影响）；其他各级各类规划按第3款核验目录清单备案共享与七方面协调一致。 -/
@[legal_model] def evalArt24 (f : Art24Facts) : FactStatus :=
  let p2Ok :=
    match f.planCategory with
    | .nationalTerritorialSpatial | .nationalSpecial | .nationalRegional =>
      let adjOk :=
        match f.adjustmentRequiredByRules with
        | .established => f.timelyAdjustedAsRequired
        | .negated => .established
        | .undetermined => .undetermined
      f.compiledOnNationalPlanBasis.and adjOk
    | .otherSubordinatePlan => .established
  (p2Ok.and f.catalogFilingAndInfoSharingMet).and
    (FactStatus.all (art24Aspects.expected.map f.aspectAligned))

@[legal_model] def art24Model : LegalModel (Art24Facts → FactStatus) :=
  art24Aspects.withExpected evalArt24
    (conclusion := "三类国家级规划须依据国家发展规划编制并按规定适时调整。国家健全相关管理制度，加强共享并保证各级各类规划在明列七方面协调一致。")

/-- 全称性质：第24条按规划类别与是否应调分支的完整三值充要刻画。 -/
theorem art24_plan_alignment_iff (f : Art24Facts) :
    let isNationalP2 : Prop :=
      f.planCategory = .nationalTerritorialSpatial ∨
      f.planCategory = .nationalSpecial ∨
      f.planCategory = .nationalRegional
    (art24Model.expected f = .established ↔
      (isNationalP2 →
        f.compiledOnNationalPlanBasis = .established ∧
        (f.adjustmentRequiredByRules = .negated ∨
          (f.adjustmentRequiredByRules = .established ∧
            f.timelyAdjustedAsRequired = .established))) ∧
      f.catalogFilingAndInfoSharingMet = .established ∧
      (∀ a : Art24AlignmentAspect, f.aspectAligned a = .established)) ∧
    (art24Model.expected f = .negated ↔
      (isNationalP2 ∧
        (f.compiledOnNationalPlanBasis = .negated ∨
          (f.adjustmentRequiredByRules = .established ∧
            f.timelyAdjustedAsRequired = .negated))) ∨
      f.catalogFilingAndInfoSharingMet = .negated ∨
      (∃ a : Art24AlignmentAspect, f.aspectAligned a = .negated)) := by
  dsimp only
  have hmem : ∀ a : Art24AlignmentAspect, a ∈ art24Aspects.expected := by
    intro a; simp only [art24Aspects, LegalModel.literal]; cases a <;> decide
  have hallEst : FactStatus.all (art24Aspects.expected.map f.aspectAligned) = .established ↔
      ∀ a : Art24AlignmentAspect, f.aspectAligned a = .established := by
    rw [FactStatus.all_eq_established_iff]
    constructor
    · intro h a; exact h (f.aspectAligned a) (List.mem_map.mpr ⟨a, hmem a, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨a, _, rfl⟩; exact h a
  have hallNeg : FactStatus.all (art24Aspects.expected.map f.aspectAligned) = .negated ↔
      ∃ a : Art24AlignmentAspect, f.aspectAligned a = .negated := by
    rw [factAll_eq_negated_iff]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨a, _, rfl⟩; exact ⟨a, hxn⟩
    · rintro ⟨a, ha⟩; exact ⟨f.aspectAligned a, List.mem_map.mpr ⟨a, hmem a, rfl⟩, ha⟩
  constructor
  · change evalArt24 f = .established ↔ _
    unfold evalArt24
    cases hc : f.planCategory with
    | otherSubordinatePlan =>
      simp [FactStatus.and_eq_established_iff, hallEst]
    | nationalTerritorialSpatial | nationalSpecial | nationalRegional =>
      cases hreq : f.adjustmentRequiredByRules <;>
        simp [FactStatus.and_eq_established_iff, hallEst, and_assoc]
  · change evalArt24 f = .negated ↔ _
    unfold evalArt24
    cases hc : f.planCategory with
    | otherSubordinatePlan =>
      simp [factAnd_eq_negated_iff, hallNeg]
    | nationalTerritorialSpatial | nationalSpecial | nationalRegional =>
      cases hreq : f.adjustmentRequiredByRules <;>
        simp [factAnd_eq_negated_iff, hallNeg, or_assoc]

/-! ## 第25条：十类宏观政策协同与取向一致性 -/

/-- 第25条明列的十类宏观政策及“等政策”开放兜底。 -/
@[legal_model, legal_non_action] inductive Art25MacroPolicy where
  | fiscal
  | monetary
  | industrial
  | scienceAndTech
  | price
  | employment
  | consumption
  | investment
  | trade
  | land
  | otherMacroPolicy
  deriving DecidableEq, Repr

@[legal_model] def art25Policies : LegalModel (List Art25MacroPolicy) :=
  LegalModel.literal
    review25p1Source
    "第25条明列财政、货币、产业、科技、价格、就业、消费、投资、贸易、土地十类宏观政策及“等政策”兜底，要求围绕实施国家发展规划协同发力并增强宏观政策取向一致性。"
    "仅刻画十类宏观政策协同与取向一致性机制结构。"
    [.fiscal, .monetary, .industrial, .scienceAndTech, .price,
      .employment, .consumption, .investment, .trade, .land, .otherMacroPolicy]
    (externalFacts := ["各项宏观政策是否围绕国家发展规划协同发力且取向一致。"])

@[legal_model] def art25PoliciesMapping : LegalModel.EnumerationMapping art25Policies :=
  art25Policies.mapAtoms
    [("财政", .fiscal),
     ("货币", .monetary),
     ("产业", .industrial),
     ("科技", .scienceAndTech),
     ("价格", .price),
     ("就业", .employment),
     ("消费", .consumption),
     ("投资", .investment),
     ("贸易", .trade),
     ("土地", .land),
     ("等政策", .otherMacroPolicy)]

/-- 第25条评估输入。 -/
@[legal_model] structure Art25Facts where
  policyAlignedWithPlan : Art25MacroPolicy → FactStatus
  macroOrientationConsistent : FactStatus

/-- 判定宏观政策协同发力与取向一致性是否全面符合第25条。 -/
@[legal_model] def evalArt25 (f : Art25Facts) : FactStatus :=
  (FactStatus.all (art25Policies.expected.map f.policyAlignedWithPlan)).and f.macroOrientationConsistent

@[legal_model] def art25Model : LegalModel (Art25Facts → FactStatus) :=
  art25Policies.withExpected evalArt25
    (conclusion := "核对促进明列及其他适用政策协同发力与增强取向一致性的措施。")

/-- 全称性质：第25条宏观政策取向一致性机制三值完整刻画。 -/
theorem art25_macro_policy_synergy_iff (f : Art25Facts) :
    (art25Model.expected f = .established ↔
      (∀ p : Art25MacroPolicy, f.policyAlignedWithPlan p = .established) ∧
      f.macroOrientationConsistent = .established) ∧
    (art25Model.expected f = .negated ↔
      (∃ p : Art25MacroPolicy, f.policyAlignedWithPlan p = .negated) ∨
      f.macroOrientationConsistent = .negated) := by
  constructor
  · change evalArt25 f = .established ↔ _
    simp only [evalArt25, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art25Policies, LegalModel.literal]
    constructor
    · rintro ⟨hall, hc⟩
      refine ⟨fun p => hall (f.policyAlignedWithPlan p) (List.mem_map.mpr ⟨p, ?_, rfl⟩), hc⟩
      cases p <;> decide
    · rintro ⟨hall, hc⟩
      refine ⟨fun x hx => ?_, hc⟩
      rcases List.mem_map.mp hx with ⟨p, _, rfl⟩
      exact hall p
  · change evalArt25 f = .negated ↔ _
    simp only [evalArt25, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art25Policies, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | hc)
      · rcases List.mem_map.mp hx with ⟨p, _, rfl⟩; exact Or.inl ⟨p, hxn⟩
      · exact Or.inr hc
    · rintro (⟨p, hp⟩ | hc)
      · refine Or.inl ⟨f.policyAlignedWithPlan p, List.mem_map.mpr ⟨p, ?_, rfl⟩, hp⟩
        cases p <;> decide
      · exact Or.inr hc

/-! ## 第26条：地方部门政策方向服从与四类公共政策服务国家发展规划 -/

/-- 第26条第2款明列须服从并服务于国家发展规划的四类公共政策（原文含“等公共政策”兜底）。 -/
@[legal_model, legal_non_action] inductive Art26PublicPolicy where
  | naturalResources
  | population
  | ecoEnvironment
  | social
  | otherPublicPolicy
  deriving DecidableEq, Repr

@[legal_model] def art26Policies : LegalModel (List Art26PublicPolicy) :=
  LegalModel.literal
    review26p2Source
    "第26条第1款要求各地区各部门政策符合产业发展和结构调整方向、区域发展和空间格局优化方向；第2款要求重大生产力布局和自然资源、人口、生态环境、社会等公共政策服从并服务于国家发展规划。"
    "两款分别约束一般地区/部门政策方向与重大生产力布局及公共政策制定。"
    [.naturalResources, .population, .ecoEnvironment, .social, .otherPublicPolicy]
    (supporting := [.related
      review26p1Source
      "第26条第1款规定各地区、各部门制定政策的方向一致性义务。"])
    (externalFacts := ["地区部门政策方向合规性，以及重大生产力布局与四类公共政策是否服从并服务于国家发展规划。"])

@[legal_model] def art26PoliciesMapping : LegalModel.EnumerationMapping art26Policies :=
  art26Policies.mapAtoms
    [("自然资源", .naturalResources),
     ("人口", .population),
     ("生态环境", .ecoEnvironment),
     ("社会", .social),
     ("等公共政策", .otherPublicPolicy)]

/-- 第26条双款核验输入。 -/
@[legal_model] structure Art26Facts where
  fitsIndustrialAndRegionalDirection : FactStatus
  majorProductivityLayoutSubordinate : FactStatus
  publicPolicyKind : Art26PublicPolicy
  publicPolicySubordinateAndServes : FactStatus

/-- 判定政策制定是否同时满足第26条第1款方向一致与第2款服从服务要件。 -/
@[legal_model] def evalArt26 (f : Art26Facts) : FactStatus :=
  f.fitsIndustrialAndRegionalDirection.and
    (f.majorProductivityLayoutSubordinate.and f.publicPolicySubordinateAndServes)

@[legal_model] def art26Model : LegalModel (Art26Facts → FactStatus) :=
  art26Policies.withExpected evalArt26
    (conclusion := "地区部门政策方向、重大生产力布局及公共政策服从服务均须符合国家发展规划。")

/-- 全称性质：第26条政策服从与服务国家发展规划三值完整刻画。 -/
theorem art26_policy_subordination_iff (f : Art26Facts) :
    (art26Model.expected f = .established ↔
      f.fitsIndustrialAndRegionalDirection = .established ∧
      f.majorProductivityLayoutSubordinate = .established ∧
      f.publicPolicySubordinateAndServes = .established) ∧
    (art26Model.expected f = .negated ↔
      f.fitsIndustrialAndRegionalDirection = .negated ∨
      f.majorProductivityLayoutSubordinate = .negated ∨
      f.publicPolicySubordinateAndServes = .negated) := by
  constructor
  · change evalArt26 f = .established ↔ _
    simp [evalArt26, FactStatus.and_eq_established_iff]
  · change evalArt26 f = .negated ↔ _
    simp [evalArt26, factAnd_eq_negated_iff]

/-! ## 第27条：公共资源配置与中央财政资金优先投向及预算法治约束 -/

/-- 第27条明列国家发展规划确定的“三重大”重点投向对象。 -/
@[legal_model, legal_non_action] inductive Art27MajorTarget where
  | majorStrategicTasks
  | majorPolicyMeasures
  | majorProjects
  deriving DecidableEq, Repr

@[legal_model] def art27Targets : LegalModel (List Art27MajorTarget) :=
  LegalModel.literal
    review27p2Source
    "第27条第1款要求合理配置公共资源、引导社会资源支持“三重大”；第2款要求中央财政资金优先投向“三重大”且其管理和使用严格按照预算相关法律法规执行。"
    "中央财政资金优先投向与遵守预算法律法规构成合取约束，不得以优先投向名义绕过预算管理规定。"
    [.majorStrategicTasks, .majorPolicyMeasures, .majorProjects]
    (supporting := [.related
      review27p1Source
      "第27条第1款规定各地区各部门合理配置公共资源并引导社会资源支持三重大。"])
    (externalFacts := ["资源是否支持三重大、中央财政资金是否优先投向三重大且遵守预算相关法律法规。"])

@[legal_model] def art27TargetsMapping : LegalModel.EnumerationMapping art27Targets :=
  art27Targets.mapAtoms
    [("重大战略任务", .majorStrategicTasks),
     ("重大政策举措", .majorPolicyMeasures),
     ("重大工程项目", .majorProjects)]

/-- 第27条资源与中央财政资金评估输入。 -/
@[legal_model] structure Art27Facts where
  publicAndSocialResourcesSupport : Art27MajorTarget → FactStatus
  centralFiscalPriorityAllocated : Art27MajorTarget → FactStatus
  compliesWithBudgetLaws : FactStatus

/-- 判定第27条资源配置与中央财政资金使用是否合法合规。 -/
@[legal_model] def evalArt27 (f : Art27Facts) : FactStatus × FactStatus :=
  let p1 := FactStatus.all (art27Targets.expected.map f.publicAndSocialResourcesSupport)
  let p2 := (FactStatus.all (art27Targets.expected.map f.centralFiscalPriorityAllocated)).and f.compliesWithBudgetLaws
  (p1, p2)

@[legal_model] def art27Model : LegalModel (Art27Facts → FactStatus × FactStatus) :=
  art27Targets.withExpected evalArt27
    (conclusion := "中央财政资金使用须同时满足优先投向三重大与严格遵守预算相关法律法规，违反预算法即否定第2款合规。")

/-- 全称性质：第27条双款全输出三值完整刻画（第1款公共与社会资源支持三重大、第2款中央财政资金优先投向与预算法治约束）。 -/
theorem art27_central_fiscal_budget_iff (f : Art27Facts) :
    ((art27Model.expected f).1 = .established ↔
      ∀ t : Art27MajorTarget, f.publicAndSocialResourcesSupport t = .established) ∧
    ((art27Model.expected f).1 = .negated ↔
      ∃ t : Art27MajorTarget, f.publicAndSocialResourcesSupport t = .negated) ∧
    ((art27Model.expected f).2 = .established ↔
      (∀ t : Art27MajorTarget, f.centralFiscalPriorityAllocated t = .established) ∧
      f.compliesWithBudgetLaws = .established) ∧
    ((art27Model.expected f).2 = .negated ↔
      (∃ t : Art27MajorTarget, f.centralFiscalPriorityAllocated t = .negated) ∨
      f.compliesWithBudgetLaws = .negated) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · change FactStatus.all (art27Targets.expected.map f.publicAndSocialResourcesSupport) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art27Targets, LegalModel.literal]
    constructor
    · intro hall t; exact hall (f.publicAndSocialResourcesSupport t) (List.mem_map.mpr ⟨t, by cases t <;> decide, rfl⟩)
    · intro hall x hx; rcases List.mem_map.mp hx with ⟨t, _, rfl⟩; exact hall t
  · change FactStatus.all (art27Targets.expected.map f.publicAndSocialResourcesSupport) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art27Targets, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨t, _, rfl⟩; exact ⟨t, hxn⟩
    · rintro ⟨t, ht⟩; exact ⟨f.publicAndSocialResourcesSupport t, List.mem_map.mpr ⟨t, by cases t <;> decide, rfl⟩, ht⟩
  · change (FactStatus.all (art27Targets.expected.map f.centralFiscalPriorityAllocated)).and
      f.compliesWithBudgetLaws = .established ↔ _
    simp only [FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art27Targets, LegalModel.literal]
    constructor
    · rintro ⟨hall, hb⟩
      refine ⟨fun t => hall (f.centralFiscalPriorityAllocated t) (List.mem_map.mpr ⟨t, ?_, rfl⟩), hb⟩
      cases t <;> decide
    · rintro ⟨hall, hb⟩
      refine ⟨fun x hx => ?_, hb⟩
      rcases List.mem_map.mp hx with ⟨t, _, rfl⟩
      exact hall t
  · change (FactStatus.all (art27Targets.expected.map f.centralFiscalPriorityAllocated)).and
      f.compliesWithBudgetLaws = .negated ↔ _
    simp only [factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art27Targets, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | hb)
      · rcases List.mem_map.mp hx with ⟨t, _, rfl⟩; exact Or.inl ⟨t, hxn⟩
      · exact Or.inr hb
    · rintro (⟨t, ht⟩ | hb)
      · refine Or.inl ⟨f.centralFiscalPriorityAllocated t, List.mem_map.mpr ⟨t, ?_, rfl⟩, ht⟩
        cases t <;> decide
      · exact Or.inr hb

/-! ## 第28条：动态监测评估与主体分工 -/

/-- 第28条两款明列的动态监测评估三项要件。 -/
@[legal_model, legal_non_action] inductive Art28MonitoringElement where
  | stateCouncilDynamicMonitoring
  | resultsUsedToImproveImpl
  | competentDeptJointExecution
  deriving DecidableEq, Repr

@[legal_model] def art28Elements : LegalModel (List Art28MonitoringElement) :=
  LegalModel.literal
    review28p1Source
    "第28条要求国务院加强动态监测评估并将结果作为改进实施重要依据，具体工作由国务院国家发展规划主管部门会同国家有关部门承担。"
    "区别于第30条中期评估与第31条总结评估的法定人大报告程序，本条规范持续性动态监测评估。"
    [.stateCouncilDynamicMonitoring, .resultsUsedToImproveImpl, .competentDeptJointExecution]
    (supporting := [.related
      review28p2Source
      "第28条第2款规定主管部门会同国家有关部门承担动态监测和评估具体工作。"])
    (externalFacts := ["是否开展动态监测评估、是否将结果用于改进实施、是否由主管部门会同有关部门具体承担。"])

@[legal_model] def art28ElementsMapping : LegalModel.EnumerationMapping art28Elements :=
  art28Elements.mapAtoms
    [("动态监测和评估", .stateCouncilDynamicMonitoring),
     ("监测评估结果作为加强和改进国家发展规划实施的重要依据", .resultsUsedToImproveImpl),
     ("国务院国家发展规划主管部门会同国家有关部门承担动态监测和评估的具体工作", .competentDeptJointExecution)]

/-- 判定动态监测评估机制是否满足第28条两款要件。 -/
@[legal_model] def evalArt28 (met : Art28MonitoringElement → FactStatus) : FactStatus :=
  FactStatus.all (art28Elements.expected.map met)

@[legal_model] def art28Model : LegalModel ((Art28MonitoringElement → FactStatus) → FactStatus) :=
  art28Elements.withExpected evalArt28
    (conclusion := "动态监测评估开展、结果反馈运用及主管部门会同有关部门具体执行三项均须落实。")

/-- 全称性质：第28条动态监测评估机制三值完整刻画。 -/
theorem art28_dynamic_monitoring_iff (f : Art28MonitoringElement → FactStatus) :
    (art28Model.expected f = .established ↔ ∀ e : Art28MonitoringElement, f e = .established) ∧
    (art28Model.expected f = .negated ↔ ∃ e : Art28MonitoringElement, f e = .negated) := by
  constructor
  · change FactStatus.all (art28Elements.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art28Elements, LegalModel.literal]
    constructor
    · intro h e; exact h (f e) (List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact h e
  · change FactStatus.all (art28Elements.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art28Elements, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact ⟨e, hxn⟩
    · rintro ⟨e, he⟩; exact ⟨f e, List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩, he⟩

/-! ## 匿名回归检验 -/

example : art16Model.expected (fun _ => .established) = .established := by decide
example : art16Model.expected (fun | .priorSummaryEvaluationAttached => .negated | _ => .established) = .negated := by decide
example : art17Model.expected ⟨.established, .established, fun _ => .established⟩ = .established := by decide
example : art18Model.expected ⟨.established, fun _ => .established⟩ = .established := by decide
example : art19Model.expected [.committeesReview, .delegationsReview, .reportToPresidium,
    .presidiumAdoptAndDistribute, .plenaryVoteOnResolution] true = .established := by decide
example : art19Model.expected [.delegationsReview, .reportToPresidium, .committeesReview,
    .presidiumAdoptAndDistribute, .plenaryVoteOnResolution] true = .negated := by decide
example : art22Model.expected (fun _ => .established) = .established := by decide
example : art23Model.expected (fun _ => .established) = .established := by decide
example : art24Model.expected ⟨.nationalSpecial, .established, .negated, .negated, .established, fun _ => .established⟩ = .established := by decide
example : art24Model.expected ⟨.nationalSpecial, .established, .established, .negated, .established, fun _ => .established⟩ = .negated := by decide
example : art24Model.expected ⟨.nationalSpecial, .established, .established, .undetermined, .established, fun _ => .established⟩ = .undetermined := by decide
example : art25Model.expected ⟨fun _ => .established, .established⟩ = .established := by decide
example : art26Model.expected ⟨.established, .established, .ecoEnvironment, .established⟩ = .established := by decide
example : art27Model.expected ⟨fun _ => .established, fun _ => .established, .negated⟩ = (.established, .negated) := by decide
example : art28Model.expected (fun _ => .established) = .established := by decide

/-! ## 第16—18条逐款核对
https://qspfw.moe.gov.cn/html/sublaws/20260313/23924.html
同条两款分别绑定，保留既有模型的要件类型。“等”保留开放范围。 -/

@[legal_model] def review16p1 : LegalModel (List Art16SubmissionElement) :=
  review16p1Source.literalModel "审议在先，由国务院依法提请全国人大审查批准。"
    "第16条第1款在草案提请与会前初审中的程序要件。" [.partyAndStateCouncilDeliberated, .submittedByStateCouncilToNpc]

@[legal_model] def review16p1Map : LegalModel.EnumerationMapping review16p1 :=
  review16p1.mapSingleExplicit "国家发展规划草案报党中央、国务院审议后，由国务院按照法律规定程序提请全国人民代表大会审查和批准" [.partyAndStateCouncilDeliberated, .submittedByStateCouncilToNpc]

@[norm_projection] def review16p1Projection : LegalModel.EnumerationProjection review16p1 :=
  review16p1Map.statement .procedure "国务院"
    (decode := review16p1Map.decodeExact
      "按照法律规定程序提请全国人民代表大会审查和批准国家发展规划草案"
      "国家发展规划草案报党中央、国务院审议后，由国务院按照法律规定程序提请全国人民代表大会审查和批准")
    (prerequisites := ["国家发展规划草案报党中央、国务院审议后"])

@[legal_model] def review16p2 : LegalModel (List Art16SubmissionElement) :=
  review16p2Source.literalModel "提交时须随附上期总结评估报告等相关材料。"
    "第16条第2款在草案提请与会前初审中的程序要件。" [.priorSummaryEvaluationAttached]

@[legal_model] def review16p2Map : LegalModel.EnumerationMapping review16p2 :=
  review16p2.mapSingleExplicit "国务院向全国人民代表大会提交国家发展规划草案时，应当附送上一个规划期国家发展规划实施情况总结评估报告等相关材料" [.priorSummaryEvaluationAttached]

@[norm_projection] def review16p2Projection : LegalModel.EnumerationProjection review16p2 :=
  review16p2Map.statement .duty "国务院"
    (decode := review16p2Map.decodeExact
      "向全国人民代表大会提交国家发展规划草案时附送上一个规划期国家发展规划实施情况总结评估报告等相关材料"
      "国务院向全国人民代表大会提交国家发展规划草案时，应当附送上一个规划期国家发展规划实施情况总结评估报告等相关材料")
    (prerequisites := ["向全国人民代表大会提交国家发展规划草案"])

/-- 整款投影与逐机构词项映射共用同一机构模型。 -/
@[legal_model] def review17p1Map : LegalModel.EnumerationMapping art17Bodies :=
  art17Bodies.mapSingleExplicit "国家发展规划草案提请全国人民代表大会审查和批准前，全国人民代表大会常务委员会组织全国人民代表大会有关专门委员会和常务委员会工作机构围绕国家发展规划编制工作适时开展专题调查研究" [.npcSpecialCommittees, .standingCommitteeWorkingBodies]

@[norm_projection] def review17p1Projection : LegalModel.EnumerationProjection art17Bodies :=
  review17p1Map.statement .procedure "全国人民代表大会常务委员会"
    (decode := review17p1Map.decodeExact
      "组织全国人民代表大会有关专门委员会和常务委员会工作机构围绕国家发展规划编制工作适时开展专题调查研究"
      "国家发展规划草案提请全国人民代表大会审查和批准前，全国人民代表大会常务委员会组织全国人民代表大会有关专门委员会和常务委员会工作机构围绕国家发展规划编制工作适时开展专题调查研究")
    (prerequisites := ["国家发展规划草案提请全国人民代表大会审查和批准前"])
    (proceduralTiming := some "适时")

@[legal_model] def review18p1 : LegalModel (List Art18PreReviewStep) :=
  review18p1Source.literalModel "会前主管部门汇报，财经委初审，意见送主管部门。"
    "第18条第1款在草案提请与会前初审中的程序要件。" [.deptReportsToCommittees, .financialCommitteePreliminaryReview, .preliminaryOpinionDeliveredToDept]

@[legal_model] def review18p1Map : LegalModel.EnumerationMapping review18p1 :=
  review18p1.mapSingleExplicit "全国人民代表大会会议举行前，国务院国家发展规划主管部门应当就国家发展规划编制的基本情况、初步方案等向全国人民代表大会财政经济委员会和有关专门委员会汇报，由财政经济委员会进行初步审查。初步审查意见送国务院国家发展规划主管部门" [.deptReportsToCommittees, .financialCommitteePreliminaryReview, .preliminaryOpinionDeliveredToDept]

@[norm_projection] def review18p1Projection : LegalModel.EnumerationProjection review18p1 :=
  review18p1Map.statement .procedure "国务院国家发展规划主管部门"
    (decode := review18p1Map.decodeExact
      "就国家发展规划编制的基本情况、初步方案等向全国人民代表大会财政经济委员会和有关专门委员会汇报，由财政经济委员会进行初步审查，初步审查意见送国务院国家发展规划主管部门"
      "全国人民代表大会会议举行前，国务院国家发展规划主管部门应当就国家发展规划编制的基本情况、初步方案等向全国人民代表大会财政经济委员会和有关专门委员会汇报，由财政经济委员会进行初步审查。初步审查意见送国务院国家发展规划主管部门")
    (prerequisites := ["全国人民代表大会会议举行前"])

@[legal_model] def review18p2 : LegalModel (List Art18PreReviewStep) :=
  review18p2Source.literalModel "财经委初审时须邀请全国人大代表参加。"
    "第18条第2款在草案提请与会前初审中的程序要件。" [.npcDeputiesInvited]

@[legal_model] def review18p2Map : LegalModel.EnumerationMapping review18p2 :=
  review18p2.mapSingleExplicit "财政经济委员会进行初步审查时，应当邀请全国人民代表大会代表参加" [.npcDeputiesInvited]

@[norm_projection] def review18p2Projection : LegalModel.EnumerationProjection review18p2 :=
  review18p2Map.statement .duty "财政经济委员会"
    (decode := review18p2Map.decodeExact
      "进行初步审查时邀请全国人民代表大会代表参加"
      "财政经济委员会进行初步审查时，应当邀请全国人民代表大会代表参加")
    (prerequisites := ["财政经济委员会进行初步审查"])

/-! ## 从同一草案的记录判断各项要件
序位按已查明的先后编号，同位指确认同时。不能分辨先后的候选记录不得据此排除，
应保留为未核尽。规划期连续编号，批次与场次仅作身份标识。 -/

@[legal_auxiliary "对已核实记录检索匹配见证，未核尽时保留其他候选"]
def findEvidence {α : Type} (xs : List α) (complete : Bool) (test : α → FactStatus) : FactStatus :=
  factAny ((if complete then FactStatus.negated else .undetermined) :: xs.map test)

@[legal_auxiliary "将检索结果化为存在匹配记录或穷尽排除的判据"]
theorem findEvidence_yes {α : Type} (xs : List α) (c : Bool) (test : α → FactStatus) :
    findEvidence xs c test = .established ↔ ∃ x ∈ xs, test x = .established := by
  cases c <;> simp [findEvidence, factAny_eq_established_iff]

@[legal_auxiliary "排除要求记录穷尽且每个候选均已排除"]
theorem findEvidence_no {α : Type} (xs : List α) (c : Bool) (test : α → FactStatus) :
    findEvidence xs c test = .negated ↔ c = true ∧ ∀ x ∈ xs, test x = .negated := by
  cases c <;> simp [findEvidence, factAny_eq_negated_iff]

/-- 记录为（报告所属规划期，附送批次）。同一规划期的另次补送不算本次附送。 -/
@[legal_model] def priorAttachment :
    LegalModel (Int → Nat → List (Int × Nat) → Bool → FactStatus) :=
  review16p2.withExpected (fun period batch reports checked =>
    findEvidence reports checked fun r =>
      if r.1 + 1 = period ∧ r.2 = batch then .established else .negated)
    (conclusion := "核对同批次附送的总结评估报告是否针对紧邻上期。")
    (scopeNote := "只检查明列报告，其他相关材料另核。规划期以任意一期为零点连续编号。")

theorem prior_attachment_iff (p : Int) (b : Nat) (rs : List (Int × Nat)) (c : Bool) :
    (priorAttachment.expected p b rs c = .established ↔
      ∃ r ∈ rs, r.1 + 1 = p ∧ r.2 = b) ∧
    (priorAttachment.expected p b rs c = .negated ↔
      c = true ∧ ∀ r ∈ rs, r.1 + 1 = p → r.2 ≠ b) := by
  simp [priorAttachment, LegalModel.withExpected, findEvidence_yes, findEvidence_no]

/-- 对每一类机构分别检查常委会组织的编制专题调研。每条记录保留该次调研的适时性。 -/
@[legal_model] def researchBefore :
    LegalModel (Nat → List (Nat × FactStatus) → Bool → FactStatus) :=
  art17Bodies.withExpected (fun submission records checked =>
    findEvidence records checked fun r =>
      if r.1 < submission then r.2 else .negated)
    (conclusion := "须有同一次调研兼具提请前和适时两项条件。")
    (scopeNote := "适时性由外部核实，不设固定天数。")

theorem research_before_iff (s : Nat) (rs : List (Nat × FactStatus)) (c : Bool) :
    (researchBefore.expected s rs c = .established ↔
      ∃ r ∈ rs, r.1 < s ∧ r.2 = .established) ∧
    (researchBefore.expected s rs c = .negated ↔
      c = true ∧ ∀ r ∈ rs, r.1 < s → r.2 = .negated) := by
  have yes (a : Nat) (b : FactStatus) :
      (if a < s then b else FactStatus.negated) = .established ↔
        a < s ∧ b = .established := by by_cases h : a < s <;> simp [h]
  simp [researchBefore, LegalModel.withExpected, findEvidence_yes, findEvidence_no, yes]

/-- 记录列出已查明由财经委邀请全国人大代表参加的初审场次。 -/
@[legal_model] def invitedForReview : LegalModel (Nat → List Nat → Bool → FactStatus) :=
  review18p2.withExpected (fun review invitations checked =>
    findEvidence invitations checked fun i => if i = review then .established else .negated)
    (conclusion := "邀请必须对应本次初审，不以实际出席为条件。")

theorem invitation_iff (r : Nat) (xs : List Nat) (c : Bool) :
    (invitedForReview.expected r xs c = .established ↔ r ∈ xs) ∧
    (invitedForReview.expected r xs c = .negated ↔ c = true ∧ r ∉ xs) := by
  simp [invitedForReview, LegalModel.withExpected, findEvidence_yes, findEvidence_no]
  intro _
  constructor
  · exact fun h hr => h r hr rfl
  · rintro h x hx rfl
    exact h hx

/-- 针对一份已提请草案。提请、开会为不同时间点，按本模型口径，完成序位取汇报、初审、送交意见三项中的最晚序位。
审议或会前程序的完成序位未查明时用 none。调研列表只收序位已知的记录。
若尚有可能符合条件但先后未明的调研，该类 researchChecked 置为 false。 -/
@[legal_model] structure DraftFile where
  period : Int
  batch : Nat
  submission : Nat
  opening : Nat
  deliberationsFinished : Option Nat
  lawfulSubmissionByCouncil : FactStatus
  reports : List (Int × Nat)
  reportsChecked : Bool
  research : Art17ResearchBody → List (Nat × FactStatus)
  researchChecked : Art17ResearchBody → Bool
  review : Nat
  reviewFinished : Option Nat
  briefing : FactStatus
  preliminaryReview : FactStatus
  opinionDelivered : FactStatus
  invitations : List Nat
  invitationsChecked : Bool

@[legal_auxiliary "已证严格先后与先后不明的通用比较"]
def earlier (event : Option Nat) (cutoff : Nat) : FactStatus :=
  match event with
  | none => .undetermined
  | some n => if n < cutoff then .established else .negated

/-- 调研记录限常委会组织的有关机构围绕本草案编制工作的活动。
提请与会议的序位分别比较，二者之间不增设法定间隔。 -/
@[legal_model] def checkDraft (f : DraftFile) : FactStatus :=
  let submission := art16Model.expected fun
    | .partyAndStateCouncilDeliberated => earlier f.deliberationsFinished f.submission
    | .submittedByStateCouncilToNpc => f.lawfulSubmissionByCouncil
    | .priorSummaryEvaluationAttached =>
      priorAttachment.expected f.period f.batch f.reports f.reportsChecked
  let research := FactStatus.all (art17Bodies.expected.map fun body =>
    researchBefore.expected f.submission (f.research body) (f.researchChecked body))
  let review := art18Model.expected ⟨earlier f.reviewFinished f.opening, fun
    | .deptReportsToCommittees => f.briefing
    | .financialCommitteePreliminaryReview => f.preliminaryReview
    | .npcDeputiesInvited =>
      invitedForReview.expected f.review f.invitations f.invitationsChecked
    | .preliminaryOpinionDeliveredToDept => f.opinionDelivered⟩
  submission.and (research.and review)

@[legal_model] def draftAudit : LegalModel (DraftFile → FactStatus) :=
  review16p1Source.literalModel
    "前置审议先于提请，附送上期报告，两类机构适时调研先于提请，按会前完成口径核对汇报、初审和送交意见，邀请须对应本次初审。"
    "只查上述必要条件，不据此认定全部材料齐备、程序效力或责任。" checkDraft
    (methods := [.literal, .systematic])
    (supporting := [.related review16p2Source "同批附送上期报告。",
                    .related review17p1Source "调研以提请时点为界。",
                    .related review18p1Source "会前汇报、初审和送交意见。",
                    .related review18p2Source "初审邀请代表。"])
    (externalFacts := ["同一草案及主体、程序和材料性质，记录范围、时序、调研适时性与邀请对象。"])

theorem draft_ready_iff (f : DraftFile) :
    draftAudit.expected f = .established ↔
      (∃ n, f.deliberationsFinished = some n ∧ n < f.submission) ∧
      f.lawfulSubmissionByCouncil = .established ∧
      (∃ r ∈ f.reports, r.1 + 1 = f.period ∧ r.2 = f.batch) ∧
      (∀ b, ∃ r ∈ f.research b, r.1 < f.submission ∧ r.2 = .established) ∧
      (∃ n, f.reviewFinished = some n ∧ n < f.opening) ∧
      f.briefing = .established ∧ f.preliminaryReview = .established ∧
      f.review ∈ f.invitations ∧ f.opinionDelivered = .established := by
  have early (x : Option Nat) (n : Nat) :
      earlier x n = .established ↔ ∃ m, x = some m ∧ m < n := by
    cases x <;> simp [earlier]
  have both (P : Art17ResearchBody → Prop) :
      (∀ b, P b) ↔ P .npcSpecialCommittees ∧ P .standingCommitteeWorkingBodies :=
    ⟨fun h => ⟨h _, h _⟩, fun h b => by cases b <;> simp [h]⟩
  simp only [draftAudit, LawSource.SourceText.literalModel, LegalModel.literal, checkDraft,
    art16Model, art18Model, LegalModel.withExpected, evalArt16, evalArt18,
    art16Elements, art18Steps, art17Bodies, List.map, FactStatus.all,
    FactStatus.and_eq_established_iff, early, both,
    (prior_attachment_iff _ _ _ _).1, (research_before_iff _ _ _).1,
    (invitation_iff _ _ _).1, and_assoc, and_true]

theorem draft_failure_iff (f : DraftFile) :
    draftAudit.expected f = .negated ↔
      (∃ n, f.deliberationsFinished = some n ∧ f.submission ≤ n) ∨
      f.lawfulSubmissionByCouncil = .negated ∨
      (f.reportsChecked = true ∧ ∀ r ∈ f.reports, r.1 + 1 = f.period → r.2 ≠ f.batch) ∨
      (∃ b, f.researchChecked b = true ∧
        ∀ r ∈ f.research b, r.1 < f.submission → r.2 = .negated) ∨
      (∃ n, f.reviewFinished = some n ∧ f.opening ≤ n) ∨
      f.briefing = .negated ∨ f.preliminaryReview = .negated ∨
      (f.invitationsChecked = true ∧ f.review ∉ f.invitations) ∨
      f.opinionDelivered = .negated := by
  have late (x : Option Nat) (n : Nat) :
      earlier x n = .negated ↔ ∃ m, x = some m ∧ n ≤ m := by
    cases x <;> simp [earlier]
  have eitherBody (P : Art17ResearchBody → Prop) :
      (∃ b, P b) ↔ P .npcSpecialCommittees ∨ P .standingCommitteeWorkingBodies := by
    constructor
    · rintro ⟨b, h⟩
      cases b <;> simp [h]
    · rintro (h | h) <;> exact ⟨_, h⟩
  simp only [draftAudit, LawSource.SourceText.literalModel, LegalModel.literal, checkDraft,
    art16Model, art18Model, LegalModel.withExpected, evalArt16, evalArt18,
    art16Elements, art18Steps, art17Bodies, List.map, FactStatus.all,
    factAnd_eq_negated_iff, late, eitherBody,
    (prior_attachment_iff _ _ _ _).2, (research_before_iff _ _ _).2,
    (invitation_iff _ _ _).2, or_assoc, reduceCtorEq, or_false]

/-- 同一份草案：调研和初审有不同截止点，邀请只核对应场次。 -/
example :
    let f : DraftFile :=
      ⟨8, 10, 5, 9, some 4, .established, [(7, 10)], true,
       fun _ => [(4, .established)], fun _ => true,
       12, some 8, .established, .established, .established, [12], true⟩
    draftAudit.expected f = .established ∧
    draftAudit.expected { f with deliberationsFinished := none } = .undetermined ∧
    draftAudit.expected { f with reviewFinished := none } = .undetermined ∧
    draftAudit.expected { f with reports := [], reportsChecked := false } = .undetermined ∧
    draftAudit.expected { f with research := fun _ => [], researchChecked := fun _ => false }
      = .undetermined ∧
    draftAudit.expected { f with reports := [(6, 10), (7, 11)] } = .negated ∧
    draftAudit.expected { f with deliberationsFinished := some 5 } = .negated ∧
    draftAudit.expected { f with reviewFinished := some 9 } = .negated ∧
    draftAudit.expected { f with research := fun _ => [(4, .undetermined), (5, .established)] }
      = .undetermined ∧
    draftAudit.expected { f with research := fun
      | .npcSpecialCommittees => [(5, .established)]
      | .standingCommitteeWorkingBodies => [(4, .established)] } = .negated ∧
    draftAudit.expected { f with research := fun
      | .npcSpecialCommittees => [(4, .established)]
      | .standingCommitteeWorkingBodies => [(4, .negated), (5, .established)] } = .negated ∧
    draftAudit.expected { f with
      research := fun
        | .npcSpecialCommittees => [(4, .established)]
        | .standingCommitteeWorkingBodies => []
      researchChecked := fun
        | .npcSpecialCommittees => true
        | .standingCommitteeWorkingBodies => false } = .undetermined ∧
    draftAudit.expected { f with invitations := [13], invitationsChecked := false }
      = .undetermined ∧
    draftAudit.expected { f with invitations := [13], reviewFinished := none }
      = .negated := by decide


/-! ## 第19条与第22—28条逐款核对

枚举表示证据要件，行为词汇仍见 art19StepActions。按款核对主体和事项，
对快照中调整语序或压缩的事项先精确匹配，再按原文分组解码。 -/

@[legal_auxiliary "快照合并分句或改变语序时，核准完整事项后逐组反查原文词项"]
def decodeClauses {α : Type} {m : LegalModel (List α)}
    (mapping : LegalModel.EnumerationMapping m) (statement terms text : String) :
    Option (List α) := do
  guard (!text.isEmpty && text == statement)
  mapping.decodeSplit "|" "" "" terms

@[legal_model, legal_non_action] inductive Art19Condition where
  | session | delegations | finance | special
  | delegationOpinions | specialOpinions | synthesis | report
  | adoption | circulation | referral
  deriving DecidableEq, Repr

@[legal_model] def review19p1 : LegalModel (List Art19Condition) :=
  review19p1Source.literalModel "会议期间各代表团、财经委及有关专门委员会分别审查。"
    "第19条第1款要件，按同一事项及法定主体核实。" [.session, .delegations, .finance, .special]

@[legal_model] def review19p1Map : LegalModel.EnumerationMapping review19p1 :=
  review19p1.mapEntries
    [("全国人民代表大会举行会议时", [.session]),
     ("国家发展规划草案由各代表团进行审查", [.delegations]),
     ("并由财政经济委员会和有关专门委员会审查", [.finance, .special])]

@[norm_projection] def review19p1Projection : LegalModel.EnumerationProjection review19p1 :=
  review19p1Map.statement .procedure "各代表团、财政经济委员会和有关专门委员会"
    (decode := decodeClauses review19p1Map
      "对国家发展规划草案进行审查"
      "全国人民代表大会举行会议时|国家发展规划草案由各代表团进行审查|并由财政经济委员会和有关专门委员会审查")
    (prerequisites := ["全国人民代表大会举行会议时"])

@[legal_model] def review19p2 : LegalModel (List Art19Condition) :=
  review19p2Source.literalModel "财经委依两方意见审查并向主席团提出报告。"
    "第19条第2款要件，按同一事项及法定主体核实。" [.delegationOpinions, .specialOpinions, .synthesis, .report]

@[legal_model] def review19p2Map : LegalModel.EnumerationMapping review19p2 :=
  review19p2.mapEntries
    [("财政经济委员会根据各代表团和有关专门委员会的审查意见", [.delegationOpinions, .specialOpinions]),
     ("对国家发展规划草案进行审查", [.synthesis]),
     ("向全国人民代表大会主席团提出审查结果报告", [.report])]

@[norm_projection] def review19p2Projection : LegalModel.EnumerationProjection review19p2 :=
  review19p2Map.statement .procedure "财政经济委员会"
    (decode := decodeClauses review19p2Map
      "根据各代表团和有关专门委员会的审查意见对国家发展规划草案进行审查，向全国人民代表大会主席团提出审查结果报告"
      "财政经济委员会根据各代表团和有关专门委员会的审查意见|对国家发展规划草案进行审查|向全国人民代表大会主席团提出审查结果报告")

@[legal_model] def review19p3 : LegalModel (List Art19Condition) :=
  review19p3Source.literalModel "主席团审议通过报告后印发会议并提请全体会议表决。"
    "第19条第3款要件，按同一事项及法定主体核实。" [.adoption, .circulation, .referral]

@[legal_model] def review19p3Map : LegalModel.EnumerationMapping review19p3 :=
  review19p3.mapEntries
    [("全国人民代表大会主席团审议通过审查结果报告后", [.adoption]),
     ("印发会议", [.circulation]),
     ("并将关于批准国家发展规划的决议草案提请全国人民代表大会全体会议表决", [.referral])]

@[norm_projection] def review19p3Projection : LegalModel.EnumerationProjection review19p3 :=
  review19p3Map.statement .procedure "全国人民代表大会主席团"
    (decode := decodeClauses review19p3Map
      "审议通过审查结果报告后印发会议，并将关于批准国家发展规划的决议草案提请全国人民代表大会全体会议表决"
      "全国人民代表大会主席团审议通过审查结果报告后|印发会议|并将关于批准国家发展规划的决议草案提请全国人民代表大会全体会议表决")
    (prerequisites := ["全国人民代表大会主席团审议通过审查结果报告后"])

@[legal_model, legal_non_action] inductive Art22Condition where
  | councilOrganization
  | jointDraft | prescribedApproval | implementation
  | planBasis | opinionBasis | localArrangements | localMeasures
  deriving DecidableEq, Repr

@[legal_model] def review22p1 : LegalModel (List Art22Condition) :=
  review22p1Source.literalModel "国务院负责组织实施。"
    "第22条第1款要件，按同一事项及法定主体核实。" [.councilOrganization]

@[legal_model] def review22p1Map : LegalModel.EnumerationMapping review22p1 :=
  review22p1.mapEntries
    [("国务院负责组织实施国家发展规划", [.councilOrganization])]

@[norm_projection] def review22p1Projection : LegalModel.EnumerationProjection review22p1 :=
  review22p1Map.statement .duty "国务院"
    (decode := review22p1Map.decodeWrapped "国务院")

@[legal_model] def review22p2 : LegalModel (List Art22Condition) :=
  review22p2Source.literalModel "主管部门会同国家有关部门拟订，按规定程序报经批准后实施。"
    "第22条第2款要件，按同一事项及法定主体核实。" [.jointDraft, .prescribedApproval, .implementation]

@[legal_model] def review22p2Map : LegalModel.EnumerationMapping review22p2 :=
  review22p2.mapEntries
    [("国务院国家发展规划主管部门会同国家有关部门拟订国家发展规划实施意见", [.jointDraft]),
     ("按照规定程序报经批准", [.prescribedApproval]),
     ("后实施", [.implementation])]

@[norm_projection] def review22p2Projection : LegalModel.EnumerationProjection review22p2 :=
  review22p2Map.statement .procedure "国务院国家发展规划主管部门会同国家有关部门"
    (decode := decodeClauses review22p2Map
      "拟订国家发展规划实施意见，按照规定程序报经批准后实施"
      "国务院国家发展规划主管部门会同国家有关部门拟订国家发展规划实施意见|按照规定程序报经批准|后实施")

@[legal_model] def review22p3 : LegalModel (List Art22Condition) :=
  review22p3Source.literalModel "各地区、各部门根据规划和实施意见明确本地区、本领域的安排及措施。"
    "第22条第3款要件，按同一事项及法定主体核实。" [.planBasis, .opinionBasis, .localArrangements, .localMeasures]

@[legal_model] def review22p3Map : LegalModel.EnumerationMapping review22p3 :=
  review22p3.mapEntries
    [("各地区、各部门应当根据国家发展规划及其实施意见", [.planBasis, .opinionBasis]),
     ("明确涉及本地区、本领域的具体工作安排和推进措施", [.localArrangements, .localMeasures])]

@[norm_projection] def review22p3Projection : LegalModel.EnumerationProjection review22p3 :=
  review22p3Map.statement .duty "各地区、各部门"
    (decode := review22p3Map.decodeSplit "，" "各地区、各部门应当" "")

@[legal_model, legal_non_action] inductive Art23Condition where
  | organization | linkage | goals | tasks | decomposition | inclusion | annualGoals | balance | priorities
  | lawfulSubmission | npcApproval | execution | npcReport | standingReport
  | jointPreparation
  deriving DecidableEq, Repr

@[legal_model] def review23p1 : LegalModel (List Art23Condition) :=
  review23p1Source.literalModel "国务院组织编制年度计划，衔接规划、贯彻目标任务、分解纳入指标，设置目标、跨年平衡并合理确定重点。"
    "第23条第1款要件，按同一事项及法定主体核实。" [.organization, .linkage, .goals, .tasks, .decomposition, .inclusion, .annualGoals, .balance, .priorities]

@[legal_model] def review23p1Map : LegalModel.EnumerationMapping review23p1 :=
  review23p1.mapEntries
    [("国务院组织编制国民经济和社会发展年度计划", [.organization]),
     ("应当与国家发展规划保持衔接", [.linkage]),
     ("贯彻国家发展规划提出的发展目标和重大战略任务", [.goals, .tasks]),
     ("将国家发展规划确定的主要指标分解纳入年度指标体系", [.decomposition, .inclusion]),
     ("设置年度目标", [.annualGoals]),
     ("做好年度间综合平衡", [.balance]),
     ("并根据国家发展规划确定的重大战略任务等合理确定年度工作重点", [.priorities])]

@[norm_projection] def review23p1Projection : LegalModel.EnumerationProjection review23p1 :=
  review23p1Map.statement .duty "国务院"
    (decode := decodeClauses review23p1Map
      "组织编制国民经济和社会发展年度计划，应当与国家发展规划保持衔接，贯彻发展目标和重大战略任务，分解主要指标纳入年度指标体系，设置年度目标，做好综合平衡，合理确定年度工作重点"
      "国务院组织编制国民经济和社会发展年度计划|应当与国家发展规划保持衔接|贯彻国家发展规划提出的发展目标和重大战略任务|将国家发展规划确定的主要指标分解纳入年度指标体系|设置年度目标|做好年度间综合平衡|并根据国家发展规划确定的重大战略任务等合理确定年度工作重点")
    (prerequisites := ["组织编制国民经济和社会发展年度计划"])

@[legal_model] def review23p2 : LegalModel (List Art23Condition) :=
  review23p2Source.literalModel "年度计划依法提请全国人大审查批准后执行，国务院依法向全国人大及其常委会报告执行情况。"
    "第23条第2款要件，按同一事项及法定主体核实。" [.lawfulSubmission, .npcApproval, .execution, .npcReport, .standingReport]

@[legal_model] def review23p2Map : LegalModel.EnumerationMapping review23p2 :=
  review23p2.mapEntries
    [("国民经济和社会发展年度计划按照法律规定程序提请全国人民代表大会审查和批准后执行", [.lawfulSubmission, .npcApproval, .execution]),
     ("国务院按照法律规定程序向全国人民代表大会及其常务委员会报告国民经济和社会发展年度计划执行情况", [.npcReport, .standingReport])]

@[norm_projection] def review23p2Projection : LegalModel.EnumerationProjection review23p2 :=
  review23p2Map.statement .procedure "国务院"
    (decode := decodeClauses review23p2Map
      "按照法律规定程序提请全国人民代表大会审查和批准国民经济和社会发展年度计划后执行；按照法律规定程序向全国人民代表大会及其常务委员会报告年度计划执行情况"
      "国民经济和社会发展年度计划按照法律规定程序提请全国人民代表大会审查和批准后执行|国务院按照法律规定程序向全国人民代表大会及其常务委员会报告国民经济和社会发展年度计划执行情况")

@[legal_model] def review23p3 : LegalModel (List Art23Condition) :=
  review23p3Source.literalModel "主管部门会同国家有关部门具体编制年度计划。"
    "第23条第3款要件，按同一事项及法定主体核实。" [.jointPreparation]

@[legal_model] def review23p3Map : LegalModel.EnumerationMapping review23p3 :=
  review23p3.mapEntries
    [("国务院国家发展规划主管部门会同国家有关部门承担国民经济和社会发展年度计划的具体编制工作", [.jointPreparation])]

@[norm_projection] def review23p3Projection : LegalModel.EnumerationProjection review23p3 :=
  review23p3Map.statement .duty "国务院国家发展规划主管部门会同国家有关部门"
    (decode := review23p3Map.decodeWrapped "国务院国家发展规划主管部门会同国家有关部门")

@[legal_model, legal_non_action] inductive Art24Condition where
  | overallPlanning | coordination
  | basis | timelyAdjustment
  | mechanism | catalog | filing | interfaceRules | otherRules | sharing | otherAspects
  deriving DecidableEq, Repr

@[legal_model] def review24p1 : LegalModel (List Art24Condition) :=
  review24p1Source.literalModel "国家统筹编制并加强规划间衔接协调。"
    "第24条第1款要件，按同一事项及法定主体核实。" [.overallPlanning, .coordination]

@[legal_model] def review24p1Map : LegalModel.EnumerationMapping review24p1 :=
  review24p1.mapEntries
    [("国家统筹各级各类规划编制", [.overallPlanning]),
     ("加强规划间衔接协调", [.coordination])]

@[norm_projection] def review24p1Projection : LegalModel.EnumerationProjection review24p1 :=
  review24p1Map.statement .duty "国家"
    (decode := review24p1Map.decodeSplit "，" "国家" "")

@[legal_model] def review24p2 : LegalModel (List Art24Condition) :=
  review24p2Source.literalModel "三类国家级规划依据国家发展规划编制并按规定适时调整。"
    "第24条第2款要件，按同一事项及法定主体核实。" [.basis, .timelyAdjustment]

@[legal_model] def review24p2Map : LegalModel.EnumerationMapping review24p2 :=
  review24p2.mapEntries
    [("国家级国土空间规划、专项规划、区域规划应当依据国家发展规划编制", [.basis]),
     ("并按规定适时调整", [.timelyAdjustment])]

@[norm_projection] def review24p2Projection : LegalModel.EnumerationProjection review24p2 :=
  review24p2Map.statement .duty "国家级国土空间规划、专项规划、区域规划的编制机关"
    (decode := review24p2Map.decodeSplit "，" "国家级国土空间规划、专项规划、区域规划应当" "")
    (proceduralTiming := some "适时")

@[legal_model] def review24p3 : LegalModel (List Art24Condition) :=
  review24p3Source.literalModel "国家健全落实机制和管理制度，加强共享并保证协调一致。"
    "第24条第3款要件，按同一事项及法定主体核实。" [.mechanism, .catalog, .filing, .interfaceRules, .otherRules, .sharing, .otherAspects]

@[legal_model] def review24p3Map : LegalModel.EnumerationMapping review24p3 :=
  review24p3.mapEntries
    [("国家健全国土空间规划、专项规划、区域规划等各级各类规划落实国家发展规划的机制", [.mechanism]),
     ("健全和规范规划编制目录清单、备案、衔接协调等管理制度", [.catalog, .filing, .interfaceRules, .otherRules]),
     ("加强信息共享", [.sharing]),
     ("保证各级各类规划与国家发展规划在主要目标、发展方向、总体布局、重大战略任务、重大政策举措、重大工程项目、风险防控等方面协调一致", [.otherAspects])]

@[norm_projection] def review24p3Projection : LegalModel.EnumerationProjection review24p3 :=
  review24p3Map.statement .duty "国家"
    (decode := review24p3Map.decodeSplit "，" "国家" "")

@[legal_model, legal_non_action] inductive Art25Condition where
  | coordination | collaboration | situation | implementationFocus | reasonableOrientation | synergy | consistency
  deriving DecidableEq, Repr

@[legal_model] def review25p1 : LegalModel (List Art25Condition) :=
  review25p1Source.literalModel "国家健全协调协同机制，结合形势围绕实施确定取向，促进政策协同并增强一致性。"
    "第25条第1款要件，按同一事项及法定主体核实。" [.coordination, .collaboration, .situation, .implementationFocus, .reasonableOrientation, .synergy, .consistency]

@[legal_model] def review25p1Map : LegalModel.EnumerationMapping review25p1 :=
  review25p1.mapEntries
    [("国家健全国家发展规划与宏观政策协调和工作协同机制", [.coordination, .collaboration]),
     ("结合经济社会发展形势", [.situation]),
     ("围绕实施国家发展规划", [.implementationFocus]),
     ("合理确定宏观政策取向", [.reasonableOrientation]),
     ("促进财政、货币、产业、科技、价格、就业、消费、投资、贸易、土地等政策协同发力", [.synergy]),
     ("增强宏观政策取向一致性", [.consistency])]

@[norm_projection] def review25p1Projection : LegalModel.EnumerationProjection review25p1 :=
  review25p1Map.statement .duty "国家"
    (decode := review25p1Map.decodeSplit "，" "国家" "")

@[legal_model, legal_non_action] inductive Art26Condition where
  | industry | restructuring | regional | spatial
  | subordination | service
  deriving DecidableEq, Repr

@[legal_model] def review26p1 : LegalModel (List Art26Condition) :=
  review26p1Source.literalModel "地区和部门制定政策须符合规划确定的两组方向。"
    "第26条第1款要件，按同一事项及法定主体核实。" [.industry, .restructuring, .regional, .spatial]

@[legal_model] def review26p1Map : LegalModel.EnumerationMapping review26p1 :=
  review26p1.mapEntries
    [("各地区、各部门制定政策，应当符合国家发展规划确定的产业发展和结构调整方向", [.industry, .restructuring]),
     ("区域发展和空间格局优化方向", [.regional, .spatial])]

@[norm_projection] def review26p1Projection : LegalModel.EnumerationProjection review26p1 :=
  review26p1Map.statement .duty "各地区、各部门"
    (decode := decodeClauses review26p1Map
      "制定政策应当符合国家发展规划确定的产业发展和结构调整方向、区域发展和空间格局优化方向"
      "各地区、各部门制定政策，应当符合国家发展规划确定的产业发展和结构调整方向|区域发展和空间格局优化方向")
    (prerequisites := ["制定政策"])

@[legal_model] def review26p2 : LegalModel (List Art26Condition) :=
  review26p2Source.literalModel "重大生产力布局和公共政策制定须服从规划并服务其实施。"
    "第26条第2款要件，按同一事项及法定主体核实。" [.subordination, .service]

@[legal_model] def review26p2Map : LegalModel.EnumerationMapping review26p2 :=
  review26p2.mapEntries
    [("重大生产力布局和自然资源、人口、生态环境、社会等公共政策的制定，应当服从国家发展规划", [.subordination]),
     ("服务于国家发展规划的实施", [.service])]

@[norm_projection] def review26p2Projection : LegalModel.EnumerationProjection review26p2 :=
  review26p2Map.statement .duty "重大生产力布局和自然资源、人口、生态环境、社会等公共政策的制定主体"
    (decode := decodeClauses review26p2Map
      "制定重大生产力布局和自然资源、人口、生态环境、社会等公共政策应当服从国家发展规划，服务于国家发展规划的实施"
      "重大生产力布局和自然资源、人口、生态环境、社会等公共政策的制定，应当服从国家发展规划|服务于国家发展规划的实施")
    (prerequisites := ["制定重大生产力布局和自然资源、人口、生态环境、社会等公共政策"])

@[legal_model, legal_non_action] inductive Art27Condition where
  | publicAllocation | socialGuidance | support
  | priority | management | use
  deriving DecidableEq, Repr

@[legal_model] def review27p1 : LegalModel (List Art27Condition) :=
  review27p1Source.literalModel "各地区、各部门合理配置公共资源、积极引导社会资源支持规划确定的三类重大事项。"
    "第27条第1款要件，按同一事项及法定主体核实。" [.publicAllocation, .socialGuidance, .support]

@[legal_model] def review27p1Map : LegalModel.EnumerationMapping review27p1 :=
  review27p1.mapEntries
    [("各地区、各部门应当合理配置公共资源", [.publicAllocation]),
     ("积极引导社会资源", [.socialGuidance]),
     ("支持实施国家发展规划确定的重大战略任务、重大政策举措、重大工程项目", [.support])]

@[norm_projection] def review27p1Projection : LegalModel.EnumerationProjection review27p1 :=
  review27p1Map.statement .duty "各地区、各部门"
    (decode := decodeClauses review27p1Map
      "合理配置公共资源、积极引导社会资源，支持实施国家发展规划确定的重大战略任务、重大政策举措、重大工程项目"
      "各地区、各部门应当合理配置公共资源|积极引导社会资源|支持实施国家发展规划确定的重大战略任务、重大政策举措、重大工程项目")

@[legal_model] def review27p2 : LegalModel (List Art27Condition) :=
  review27p2Source.literalModel "中央财政资金优先投向规划确定的三类重大事项，管理与使用各守预算规定。"
    "第27条第2款要件，按同一事项及法定主体核实。" [.priority, .management, .use]

@[legal_model] def review27p2Map : LegalModel.EnumerationMapping review27p2 :=
  review27p2.mapEntries
    [("中央财政资金优先投向国家发展规划确定的重大战略任务、重大政策举措、重大工程项目", [.priority]),
     ("中央财政资金的管理和使用应当按照预算相关法律法规执行", [.management, .use])]

@[norm_projection] def review27p2Projection : LegalModel.EnumerationProjection review27p2 :=
  review27p2Map.statement .duty "中央财政资金的管理和使用部门"
    (decode := review27p2Map.decodeSplit "，" "" "")

@[legal_model, legal_non_action] inductive Art28Condition where
  | monitoring | assessment | significantBasis
  | jointMonitoring | jointAssessment
  deriving DecidableEq, Repr

@[legal_model] def review28p1 : LegalModel (List Art28Condition) :=
  review28p1Source.literalModel "国务院加强动态监测和评估，以结果作为加强和改进实施的重要依据。"
    "第28条第1款要件，按同一事项及法定主体核实。" [.monitoring, .assessment, .significantBasis]

@[legal_model] def review28p1Map : LegalModel.EnumerationMapping review28p1 :=
  review28p1.mapEntries
    [("国务院加强对国家发展规划实施情况的动态监测和评估", [.monitoring, .assessment]),
     ("监测评估结果作为加强和改进国家发展规划实施的重要依据", [.significantBasis])]

@[norm_projection] def review28p1Projection : LegalModel.EnumerationProjection review28p1 :=
  review28p1Map.statement .duty "国务院"
    (decode := review28p1Map.decodeSplit "，" "国务院" "")

@[legal_model] def review28p2 : LegalModel (List Art28Condition) :=
  review28p2Source.literalModel "主管部门会同国家有关部门承担动态监测和评估具体工作。"
    "第28条第2款要件，按同一事项及法定主体核实。" [.jointMonitoring, .jointAssessment]

@[legal_model] def review28p2Map : LegalModel.EnumerationMapping review28p2 :=
  review28p2.mapEntries
    [("国务院国家发展规划主管部门会同国家有关部门承担动态监测和评估的具体工作", [.jointMonitoring, .jointAssessment])]

@[norm_projection] def review28p2Projection : LegalModel.EnumerationProjection review28p2 :=
  review28p2Map.statement .duty "国务院国家发展规划主管部门会同国家有关部门"
    (decode := review28p2Map.decodeWrapped "国务院国家发展规划主管部门会同国家有关部门")

/-! ## 由分项证据核验程序和实施职责

同一案卷的序位只编码已经查明的先后，不按自然日推断。缺时点与确认未履行
分别用 none 和对应要件的 negated 表示。第19条只核对提请表决，不判断票数。 -/

@[legal_auxiliary "仅比较同一事项两个可选序位，缺少任一序位则先后待核"]
def precedes (x y : Option Nat) : FactStatus :=
  match y with
  | some n => earlier x n
  | none => .undetermined

@[legal_auxiliary "刻画双端缺证、同序与严格先后的区分"]
theorem precedes_iff (x y : Option Nat) :
    (precedes x y = .established ↔ ∃ a b, x = some a ∧ y = some b ∧ a < b) ∧
    (precedes x y = .negated ↔ ∃ a b, x = some a ∧ y = some b ∧ b ≤ a) := by
  cases x <;> cases y <;> simp [precedes, earlier]

/-- 同次会议中各代表团和有关专门委员会的意见均须供财经委综合审查。
财经委本身的第1款审查可与综合审查重合。印发与提请只共用通过这一前提。 -/
@[legal_model] def sessionAudit :
    LegalModel ((Art19Condition → FactStatus) → (Art19Condition → Option Nat) → FactStatus) :=
  art19Steps.withExpected (fun f time =>
    let required := review19p1.expected ++ review19p2.expected ++ review19p3.expected
    let before := fun a b => precedes (time a) (time b)
    FactStatus.all (required.map f ++
      [before .delegations .synthesis, before .special .synthesis, before .finance .report,
       before .synthesis .report, before .report .adoption,
       before .adoption .circulation, before .adoption .referral]))
    (conclusion := "财经委根据两方审查意见审查并提出报告，主席团审议通过后印发会议并提请全体会议表决。")
    (scopeNote := "同一草案、会次和报告。两方意见的实际采用单独举证。印发与提请之间不另设先后。")

/-- 三层职责均核对，严格时序只施于同一实施意见的拟订、报批与实施。 -/
@[legal_model] def implementationAudit :
    LegalModel ((Art22Condition → FactStatus) → (Art22Condition → Option Nat) → FactStatus) :=
  art22Tiers.withExpected (fun f time =>
    let required := review22p1.expected ++ review22p2.expected ++ review22p3.expected
    FactStatus.all (required.map f ++
      [precedes (time .jointDraft) (time .prescribedApproval),
       precedes (time .prescribedApproval) (time .implementation)]))
    (conclusion := "国务院组织实施，主管部门会同国家有关部门拟订意见并按规定程序报经批准后实施，各地区各部门依规划及实施意见明确安排和措施。")

/-- 核对已进入执行情况报告环节的同一年度计划。不设两个报告对象的先后。 -/
@[legal_model] def annualAudit :
    LegalModel ((Art23Condition → FactStatus) → (Art23Condition → Option Nat) → FactStatus) :=
  art23Reqs.withExpected (fun f time =>
    let required := review23p1.expected ++ review23p2.expected ++ review23p3.expected
    FactStatus.all (required.map f ++
      [precedes (time .lawfulSubmission) (time .npcApproval),
       precedes (time .npcApproval) (time .execution)]))
    (conclusion := "核对国务院组织编制、衔接和年度安排，主管部门会同编制、依法提请、人大审查批准后执行及国务院向两机关依法报告。")

/-- “等”项只汇总已核明的适用范围。确无其他适用事项才可按无遗漏输入成立。 -/
@[legal_model] def coordinationAudit :
    LegalModel (Art24PlanCategory → FactStatus → (Art24Condition → FactStatus) →
      (Art24AlignmentAspect → FactStatus) → FactStatus) :=
  art24Aspects.withExpected (fun category trigger f aligned =>
    let common := FactStatus.all ((review24p1.expected ++ review24p3.expected).map f)
    art24Model.expected ⟨category, f .basis, trigger, f .timelyAdjustment, common, aligned⟩)
    (conclusion := "国家统筹编制、衔接协调、健全落实机制和管理制度、加强信息共享并保证各方面协调。三类国家级规划另核编制依据和按规定适时调整。")

/-- 协同促进措施与具体领域证据分开。otherMacroPolicy 汇总其他适用领域。 -/
@[legal_model] def macroAudit :
    LegalModel ((Art25Condition → FactStatus) → (Art25MacroPolicy → FactStatus) → FactStatus) :=
  art25Policies.withExpected (fun f policy =>
    (FactStatus.all (review25p1.expected.map f)).and
      (FactStatus.all (art25Policies.expected.map policy)))
    (conclusion := "国家健全机制、结合形势围绕实施合理确定取向，促进各领域协同发力并增强一致性。")
    (scopeNote := "查促进与增强措施，不要求额外政策必然存在，也不设经济效果阈值。")

/-- 按同一制定事项分别核对两款。是否由地区或部门制定、是否属于重大生产力
布局或列明及其他公共政策由外部证据确定。输出为两款各自的条件命题。 -/
@[legal_model] def policyAudit :
    LegalModel (FactStatus → FactStatus → (Art26Condition → FactStatus) → FactStatus × FactStatus) :=
  art26Policies.withExpected (fun regionalOrDepartmental layoutOrPublic f =>
    (regionalOrDepartmental.not.or (FactStatus.all (review26p1.expected.map f)),
     layoutOrPublic.not.or (FactStatus.all (review26p2.expected.map f))))
    (conclusion := "地区部门制定政策须符合规划所定方向，重大生产力布局和公共政策制定须服从规划并服务实施。同一事项可以兼属两款。")
    (scopeNote := "逐事项核对。范围外条件命题成立不证明实际履行。")

/-- 地区部门的资源配置与中央财政资金管理分别举证。 -/
@[legal_model] structure ResourceFile where
  allocation : FactStatus
  guidance : FactStatus
  supported : Art27MajorTarget → FactStatus
  prioritized : Art27MajorTarget → FactStatus
  budgetManagement : FactStatus
  budgetUse : FactStatus

@[legal_model] def resourcesAudit : LegalModel (ResourceFile → FactStatus × FactStatus) :=
  art27Targets.withExpected (fun r =>
    let evidence : Art27Condition → FactStatus
      | .publicAllocation => r.allocation
      | .socialGuidance => r.guidance
      | .support => FactStatus.all (art27Targets.expected.map r.supported)
      | .priority => FactStatus.all (art27Targets.expected.map r.prioritized)
      | .management => r.budgetManagement
      | .use => r.budgetUse
    (FactStatus.all (review27p1.expected.map evidence),
     FactStatus.all (review27p2.expected.map evidence)))
    (conclusion := "地区部门配置与引导资源支持三类事项。中央财政优先投向与管理、使用的预算约束另行判断。")

/-- 核对同一监测评估结果是否作为重要依据，未知标识不能证明错用。 -/
@[legal_model] def monitoringAudit :
    LegalModel ((Art28Condition → FactStatus) → Option Nat → Option Nat → FactStatus) :=
  art28Elements.withExpected (fun f produced used =>
    let same : FactStatus := match produced, used with
      | some a, some b => if a = b then .established else .negated
      | _, _ => .undetermined
    (FactStatus.all ((review28p1.expected ++ review28p2.expected).map f)).and same)
    (conclusion := "国务院加强动态监测和评估，主管部门会同国家有关部门具体承担两项工作，所得结果作为加强和改进实施的重要依据。")
    (scopeNote := "对已核实的结果与反馈记录比对同一性，标识是证据索引，非新增法定手续。")

/-! ## 全称边界

将各条输出展开到具体要件与顺序。任一已否即否、全立才立，其余待核。 -/

@[legal_auxiliary "把全部要件的三态刻画统一归约为成员判据"]
theorem evidence_iff {result : FactStatus} (xs : List FactStatus)
    (h : result = FactStatus.all xs) :
    (result = .established ↔ ∀ x ∈ xs, x = .established) ∧
    (result = .negated ↔ .negated ∈ xs) := by
  simp [h, FactStatus.all_eq_established_iff, FactStatus.all_eq_negated_iff]

theorem session_audit_iff (f : Art19Condition → FactStatus) (t : Art19Condition → Option Nat) :
    let xs := [f .session, f .delegations, f .finance, f .special, f .delegationOpinions,
      f .specialOpinions, f .synthesis, f .report, f .adoption, f .circulation, f .referral,
      precedes (t .delegations) (t .synthesis), precedes (t .special) (t .synthesis),
      precedes (t .finance) (t .report), precedes (t .synthesis) (t .report),
      precedes (t .report) (t .adoption), precedes (t .adoption) (t .circulation),
      precedes (t .adoption) (t .referral)]
    (sessionAudit.expected f t = .established ↔ ∀ x ∈ xs, x = .established) ∧
    (sessionAudit.expected f t = .negated ↔ .negated ∈ xs) :=
  evidence_iff _ rfl

theorem implementation_audit_iff (f : Art22Condition → FactStatus) (t : Art22Condition → Option Nat) :
    let xs := [f .councilOrganization, f .jointDraft, f .prescribedApproval, f .implementation,
      f .planBasis, f .opinionBasis, f .localArrangements, f .localMeasures,
      precedes (t .jointDraft) (t .prescribedApproval), precedes (t .prescribedApproval) (t .implementation)]
    (implementationAudit.expected f t = .established ↔ ∀ x ∈ xs, x = .established) ∧
    (implementationAudit.expected f t = .negated ↔ .negated ∈ xs) :=
  evidence_iff _ rfl

theorem annual_audit_iff (f : Art23Condition → FactStatus) (t : Art23Condition → Option Nat) :
    let xs := [f .organization, f .linkage, f .goals, f .tasks, f .decomposition, f .inclusion,
      f .annualGoals, f .balance, f .priorities, f .lawfulSubmission, f .npcApproval, f .execution,
      f .npcReport, f .standingReport, f .jointPreparation,
      precedes (t .lawfulSubmission) (t .npcApproval), precedes (t .npcApproval) (t .execution)]
    (annualAudit.expected f t = .established ↔ ∀ x ∈ xs, x = .established) ∧
    (annualAudit.expected f t = .negated ↔ .negated ∈ xs) :=
  evidence_iff _ rfl

theorem coordination_audit_result (c : Art24PlanCategory) (trigger : FactStatus)
    (f : Art24Condition → FactStatus) (a : Art24AlignmentAspect → FactStatus) :
    let specific := if c = .otherSubordinatePlan then FactStatus.established else
      (f .basis).and (if trigger = .negated then .established else
        if trigger = .established then f .timelyAdjustment else .undetermined)
    let common := FactStatus.all [f .overallPlanning, f .coordination, f .mechanism, f .catalog,
      f .filing, f .interfaceRules, f .otherRules, f .sharing, f .otherAspects]
    coordinationAudit.expected c trigger f a =
      (specific.and common).and (FactStatus.all [a .mainGoals, a .developmentDirection, a .overallLayout,
        a .majorStrategicTasks, a .majorPolicyMeasures, a .majorProjects, a .riskPreventionAndControl]) := by
  cases c <;> cases trigger <;> rfl

theorem macro_audit_result (f : Art25Condition → FactStatus) (p : Art25MacroPolicy → FactStatus) :
    macroAudit.expected f p =
      (FactStatus.all [f .coordination, f .collaboration, f .situation, f .implementationFocus,
        f .reasonableOrientation, f .synergy, f .consistency]).and
      (FactStatus.all [p .fiscal, p .monetary, p .industrial, p .scienceAndTech, p .price,
        p .employment, p .consumption, p .investment, p .trade, p .land, p .otherMacroPolicy]) := rfl

theorem policy_audit_result (r p : FactStatus) (f : Art26Condition → FactStatus) :
    let conditional := fun (scope evidence : FactStatus) =>
      if scope = .negated ∨ evidence = .established then FactStatus.established
      else if scope = .established ∧ evidence = .negated then .negated else .undetermined
    policyAudit.expected r p f =
      (conditional r (FactStatus.all [f .industry, f .restructuring, f .regional, f .spatial]),
       conditional p (FactStatus.all [f .subordination, f .service])) := by
  have h (x y : FactStatus) : x.not.or y =
      if x = .negated ∨ y = .established then FactStatus.established
      else if x = .established ∧ y = .negated then .negated else .undetermined := by
    cases x <;> cases y <;> decide
  exact Prod.ext (h r _) (h p _)

theorem resources_audit_result (r : ResourceFile) :
    let targets := fun (g : Art27MajorTarget → FactStatus) =>
      FactStatus.all [g .majorStrategicTasks, g .majorPolicyMeasures, g .majorProjects]
    resourcesAudit.expected r =
      (FactStatus.all [r.allocation, r.guidance, targets r.supported],
       FactStatus.all [targets r.prioritized, r.budgetManagement, r.budgetUse]) := rfl

theorem monitoring_audit_result (f : Art28Condition → FactStatus) (x y : Option Nat) :
    monitoringAudit.expected f x y =
      (FactStatus.all [f .monitoring, f .assessment, f .significantBasis,
        f .jointMonitoring, f .jointAssessment]).and
        (if x.isSome && y.isSome then if x = y then .established else .negated
         else .undetermined) := by
  cases x <;> cases y <;> simp [monitoringAudit, LegalModel.withExpected]
  <;> rfl

/-! ## 定向回归：每组固定同一事项，只改变争议事实 -/

-- 旧日志合并通过与印发，只有先提请后印发这一条链时，穷尽与否决定否或待核。
example :
    let events : List Art19SessionStep :=
      [.delegationsReview, .committeesReview, .reportToPresidium,
       .plenaryVoteOnResolution, .presidiumAdoptAndDistribute]
    art19Model.expected events true = .negated ∧
    art19Model.expected events false = .undetermined := by decide

-- 通过后先提请、后印发仍符合两项先后关系。缺意见、提前提请、时点不明分别测试。
example :
    let run := fun opinion referral => sessionAudit.expected
      (fun | .specialOpinions => opinion | _ => .established)
      (fun | .delegations | .special => some 1 | .finance | .synthesis => some 2
           | .report => some 3 | .adoption => some 4 | .referral => referral
           | .circulation => some 6 | _ => none)
    run .established (some 5) = .established ∧ run .negated (some 5) = .negated ∧
    run .established (some 4) = .negated ∧ run .established none = .undetermined ∧
    run .negated none = .negated := by decide

example :
    let run := fun basis approval => implementationAudit.expected
      (fun | .opinionBasis => basis | _ => .established)
      (fun | .jointDraft => some 1 | .prescribedApproval => approval | .implementation => some 3 | _ => none)
    run .established (some 2) = .established ∧ run .established (some 3) = .negated ∧
    run .established none = .undetermined ∧ run .negated (some 2) = .negated := by decide

example :
    let run := fun report priority start => annualAudit.expected
      (fun | .standingReport => report | .priorities => priority | _ => .established)
      (fun | .lawfulSubmission => some 2 | .npcApproval => some 3 | .execution => start | _ => none)
    run .established .established (some 4) = .established ∧
    run .negated .established (some 4) = .negated ∧ run .established .negated (some 4) = .negated ∧
    run .established .established (some 3) = .negated ∧
    run .established .established none = .undetermined := by decide

example :
    let run := fun c trigger coordination => coordinationAudit.expected c trigger
      (fun | .timelyAdjustment => .negated | .coordination => coordination | _ => .established)
      (fun _ => .established)
    run .nationalRegional .negated .established = .established ∧
    run .nationalRegional .established .established = .negated ∧
    run .nationalRegional .undetermined .established = .undetermined ∧
    run .otherSubordinatePlan .established .established = .established ∧
    run .otherSubordinatePlan .negated .negated = .negated := by decide

example :
    let run := fun situation land => macroAudit.expected
      (fun | .situation => situation | _ => .established)
      (fun | .land => land | _ => .established)
    run .established .established = .established ∧ run .negated .established = .negated ∧
    run .established .negated = .negated ∧ run .undetermined .established = .undetermined := by decide

example :
    let run := fun scope direction service => policyAudit.expected .established scope
      (fun | .spatial => direction | .service => service | _ => .established)
    run .established .established .established = (.established, .established) ∧
    run .established .negated .established = (.negated, .established) ∧
    run .established .established .negated = (.established, .negated) ∧
    run .undetermined .established .negated = (.established, .undetermined) ∧
    run .negated .established .negated = (.established, .established) := by decide

example :
    let run := fun guidance projects use => resourcesAudit.expected
      ⟨.established, guidance, fun _ => .established,
       (fun | .majorProjects => projects | _ => .established), .established, use⟩
    run .established .established .established = (.established, .established) ∧
    run .negated .established .established = (.negated, .established) ∧
    run .established .negated .established = (.established, .negated) ∧
    run .established .established .negated = (.established, .negated) ∧
    run .established .established .undetermined = (.established, .undetermined) := by decide

example :
    let run := fun joint used => monitoringAudit.expected
      (fun | .jointAssessment => joint | _ => .established) (some 7) used
    run .established (some 7) = .established ∧ run .negated (some 7) = .negated ∧
    run .established (some 8) = .negated ∧ run .established none = .undetermined := by decide

end CnLaw.Semantics.Constitutional.DevelopmentPlanning.ReviewAndImplementation
