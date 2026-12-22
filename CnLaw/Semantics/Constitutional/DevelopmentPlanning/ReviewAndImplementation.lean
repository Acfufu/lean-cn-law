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
- 第23条：年度计划与国家发展规划的法定衔接、指标分解、年度综合平衡（第1款），年度计划提请全国人大审查批准及执行情况向全国人大及其常委会报告（第2款），以及主管部门会同有关部门具体编制（第3款）；
- 第24条：国家级国土空间规划、专项规划、区域规划依据国家发展规划编制并适时调整（第2款），以及目录清单、备案、衔接协调与信息共享机制保障七方面协调一致（第3款）；
- 第25条：国家发展规划与宏观政策取向一致性机制，明列财政、货币、产业、科技、价格、就业、消费、投资、贸易、土地十类宏观政策协同发力；
- 第26条：各地区、各部门政策符合产业发展结构调整方向和区域发展空间格局优化方向（第1款），重大生产力布局和自然资源、人口、生态环境、社会四类公共政策服从并服务于国家发展规划（第2款）；
- 第27条：合理配置公共资源、引导社会资源支持“三重大”（第1款），以及中央财政资金优先投向“三重大”且管理和使用严格遵守预算相关法律法规（第2款）；
- 第28条：国务院加强实施情况动态监测和评估并将其作为改进实施重要依据（第1款），由国务院国家发展规划主管部门会同国家有关部门承担具体工作（第2款）。

## 建模口径与边界
- 所有条文引文均逐字核对 `lexifina/china-law@8cfb75cfc5`（`法律/国家发展规划法`），版本标识为 `"2026-03-12"`。
- 第19条会议审查流程采用有序步骤列表与 `Sublist` 检查（呼应 `Adjustment.lean` 的第21条调整程序建模风格），同时区分事件记录穷尽与非穷尽情形以保留 `.undetermined`。
-/

namespace CnLaw.Semantics.Constitutional.DevelopmentPlanning.ReviewAndImplementation

open CnLaw
open CnLaw.Organization
open CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
  (factAny factAny_eq_established_iff factAny_eq_negated_iff
   factAnd_eq_negated_iff factOr_eq_established_iff factAll_eq_negated_iff)

/-! ## 第16条：提请全国人大审查和批准及附送上期总结评估报告 -/

/-- 第16条明列提请全国人大审查和批准前的两项前置审议及附送材料要件。 -/
@[legal_model, legal_non_action] inductive Art16SubmissionElement where
  | partyAndStateCouncilDeliberated
  | submittedByStateCouncilToNpc
  | priorSummaryEvaluationAttached
  deriving DecidableEq, Repr

@[legal_model] def art16Elements : LegalModel (List Art16SubmissionElement) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 16, "1"⟩,
     "国家发展规划草案报党中央、国务院审议后，由国务院按照法律规定程序提请全国人民代表大会审查和批准。"⟩
    "第16条第1款要求经党中央、国务院审议后由国务院依法提请全国人大审查和批准；第2款要求提交草案时附送上一个规划期国家发展规划实施情况总结评估报告等相关材料。"
    "第2款附送总结评估报告与第31条形成法定程序闭环；未附送总结评估报告即构成提请材料欠缺。"
    [.partyAndStateCouncilDeliberated, .submittedByStateCouncilToNpc, .priorSummaryEvaluationAttached]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 16, "2"⟩,
       "国务院向全国人民代表大会提交国家发展规划草案时，应当附送上一个规划期国家发展规划实施情况总结评估报告等相关材料。"⟩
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

/-! ## 第17条：全国人大常委会会前专题调查研究 -/

/-- 第17条明列由全国人大常委会组织开展专题调查研究的两类机构。 -/
@[legal_model, legal_non_action] inductive Art17ResearchBody where
  | npcSpecialCommittees
  | standingCommitteeWorkingBodies
  deriving DecidableEq, Repr

@[legal_model] def art17Bodies : LegalModel (List Art17ResearchBody) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 17, "1"⟩,
     "国家发展规划草案提请全国人民代表大会审查和批准前，全国人民代表大会常务委员会组织全国人民代表大会有关专门委员会和常务委员会工作机构围绕国家发展规划编制工作适时开展专题调查研究。"⟩
    "第17条规定在草案提请全国人大审查和批准前，由全国人大常委会组织全国人大有关专门委员会和常委会工作机构适时开展专题调查研究。"
    "限定时间节点为“提请全国人民代表大会审查和批准前”。"
    [.npcSpecialCommittees, .standingCommitteeWorkingBodies]
    (externalFacts := ["是否在提请全国人大审查批准前开展、是否由全国人大常委会组织两类机构开展专题调研。"])

@[legal_model] def art17BodiesMapping : LegalModel.EnumerationMapping art17Bodies :=
  art17Bodies.mapAtoms
    [("全国人民代表大会有关专门委员会", .npcSpecialCommittees),
     ("常务委员会工作机构", .standingCommitteeWorkingBodies)]

/-- 第17条会前专题调研评估输入。 -/
@[legal_model] structure Art17Facts where
  beforeNpcSubmission : FactStatus
  organizedByStandingCommittee : FactStatus
  bodyConductedResearch : Art17ResearchBody → FactStatus

/-- 判定会前专题调查研究是否符合第17条时间与机构要件。 -/
@[legal_model] def evalArt17 (f : Art17Facts) : FactStatus :=
  (f.beforeNpcSubmission.and f.organizedByStandingCommittee).and
    (FactStatus.all (art17Bodies.expected.map f.bodyConductedResearch))

@[legal_model] def art17Model : LegalModel (Art17Facts → FactStatus) :=
  art17Bodies.withExpected evalArt17
    (conclusion := "须在提请全国人大审查批准前由常委会组织有关专门委员会与常委会工作机构开展专题调研。")

/-- 全称性质：第17条会前专题调研合规三值完整刻画。 -/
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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 18, "1"⟩,
     "全国人民代表大会会议举行前，国务院国家发展规划主管部门应当就国家发展规划编制的基本情况、初步方案等向全国人民代表大会财政经济委员会和有关专门委员会汇报，由财政经济委员会进行初步审查。初步审查意见送国务院国家发展规划主管部门。"⟩
    "第18条第1款与第2款要求在全国人大会议举行前完成主管部门汇报、财政经济委员会初步审查、邀请全国人大代表参加、将初步审查意见送主管部门四个环节。"
    "第2款明确“应当邀请全国人民代表大会代表参加”，为强制性参与程序要件。"
    [.deptReportsToCommittees, .financialCommitteePreliminaryReview,
      .npcDeputiesInvited, .preliminaryOpinionDeliveredToDept]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 18, "2"⟩,
       "财政经济委员会进行初步审查时，应当邀请全国人民代表大会代表参加。"⟩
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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 19, "1"⟩,
     "全国人民代表大会举行会议时，国家发展规划草案由各代表团进行审查，并由财政经济委员会和有关专门委员会审查。"⟩
    "第19条三款规定全国人大会议期间草案须经各代表团与财经委及专门委员会审查、财经委向主席团提审查结果报告、主席团审议通过印发并将批准决议草案提请全体会议表决的完整有序流程。"
    "仅检查同一草案在同一会次内是否具备合法先后步骤链；不替代表决赞成票数门槛核验。"
    [.delegationsReview, .committeesReview, .reportToPresidium,
      .presidiumAdoptAndDistribute, .plenaryVoteOnResolution]
    (methods := [.literal, .systematic])
    (supporting := [
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 19, "2"⟩,
        "财政经济委员会根据各代表团和有关专门委员会的审查意见，对国家发展规划草案进行审查，向全国人民代表大会主席团提出审查结果报告。"⟩
        "第19条第2款规定财经委综合审查意见向大会主席团提出审查结果报告。",
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 19, "3"⟩,
        "全国人民代表大会主席团审议通过审查结果报告后，印发会议，并将关于批准国家发展规划的决议草案提请全国人民代表大会全体会议表决。"⟩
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

/-- 检查事件序列是否满足第19条三阶段先后关系：允许第1款代表团审查与专门委员会审查互换先后，但二者均须在“提审查结果报告 → 主席团审议通过印发 → 全体会议表决”之前完成；记录未穷尽且尚未满足时保留 `.undetermined`。 -/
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
    (conclusion := "允许代表团审查与专门委员会审查以任意先后完成，但须在其后依次完成提审查结果报告、主席团审议通过印发、全体会议表决。")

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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 22, "1"⟩,
     "国务院负责组织实施国家发展规划。"⟩
    "第22条三款构建国务院组织实施、主管部门会同有关部门拟订实施意见并报经批准后实施、各地区各部门明确具体工作安排和推进措施的三级实施链条。"
    "实施意见须“按照规定程序报经批准后实施”，未经批准不得作为正式实施意见推行。"
    [.stateCouncilOrganizesImpl, .implementationOpinionApproved, .regionsAndDeptsConcreteMeasures]
    (supporting := [
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 22, "2"⟩,
        "国务院国家发展规划主管部门会同国家有关部门拟订国家发展规划实施意见，按照规定程序报经批准后实施。"⟩
        "第22条第2款规定实施意见须按规定程序报经批准后实施。",
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 22, "3"⟩,
        "各地区、各部门应当根据国家发展规划及其实施意见，明确涉及本地区、本领域的具体工作安排和推进措施。"⟩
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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 23, "1"⟩,
     "国务院组织编制国民经济和社会发展年度计划，应当与国家发展规划保持衔接，贯彻国家发展规划提出的发展目标和重大战略任务，将国家发展规划确定的主要指标分解纳入年度指标体系，设置年度目标，做好年度间综合平衡，并根据国家发展规划确定的重大战略任务等合理确定年度工作重点。"⟩
    "第23条三款要求年度计划与国家发展规划保持衔接、分解指标并做好年度间综合平衡，由主管部门会同有关部门具体编制，提请全国人大审查批准后执行并向全国人大及其常委会报告执行情况。"
    "年度计划未经全国人大审查批准不得执行。"
    [.alignedWithFiveYearPlan, .indicatorsDecomposedAndBalanced, .draftedByCompetentDeptJointly,
      .approvedByNpcBeforeExecution, .executionReportedToNpcAndSc]
    (supporting := [
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 23, "2"⟩,
        "国民经济和社会发展年度计划按照法律规定程序提请全国人民代表大会审查和批准后执行。国务院按照法律规定程序向全国人民代表大会及其常务委员会报告国民经济和社会发展年度计划执行情况。"⟩
        "第23条第2款规定年度计划经全国人大审查批准后执行并向全国人大及其常委会报告执行情况。",
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 23, "3"⟩,
        "国务院国家发展规划主管部门会同国家有关部门承担国民经济和社会发展年度计划的具体编制工作。"⟩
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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 24, "3"⟩,
     "国家健全国土空间规划、专项规划、区域规划等各级各类规划落实国家发展规划的机制，健全和规范规划编制目录清单、备案、衔接协调等管理制度，加强信息共享，保证各级各类规划与国家发展规划在主要目标、发展方向、总体布局、重大战略任务、重大政策举措、重大工程项目、风险防控等方面协调一致。"⟩
    "第24条要求国家级国土空间规划、专项规划、区域规划依据国家发展规划编制并适时调整，且各级各类规划须在主要目标、发展方向、总体布局、重大战略任务、重大政策举措、重大工程项目、风险防控七方面与国家发展规划保持协调一致。"
    "联动第1款统筹规划编制与第2款国家级下位规划依据编制和适时调整义务。"
    [.mainGoals, .developmentDirection, .overallLayout, .majorStrategicTasks,
      .majorPolicyMeasures, .majorProjects, .riskPreventionAndControl]
    (supporting := [
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 24, "1"⟩,
        "国家统筹各级各类规划编制，加强规划间衔接协调。"⟩
        "第24条第1款确立统筹各级各类规划编制和衔接协调总原则。",
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 24, "2"⟩,
        "国家级国土空间规划、专项规划、区域规划应当依据国家发展规划编制，并按规定适时调整。"⟩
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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 24, "2"⟩,
     "国家级国土空间规划、专项规划、区域规划应当依据国家发展规划编制，并按规定适时调整。"⟩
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
    (conclusion := "三类国家级下位规划须依据国家发展规划编制并在规定要求调整时适时调整；各级各类规划均须履行目录清单备案与信息共享制度，并在全部七方面保持协调一致。")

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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 25, "1"⟩,
     "国家健全国家发展规划与宏观政策协调和工作协同机制，结合经济社会发展形势，围绕实施国家发展规划，合理确定宏观政策取向，促进财政、货币、产业、科技、价格、就业、消费、投资、贸易、土地等政策协同发力，增强宏观政策取向一致性。"⟩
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
    (conclusion := "全部明列宏观政策领域协同发力且宏观政策取向一致方为完整满足第25条。")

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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 26, "2"⟩,
     "重大生产力布局和自然资源、人口、生态环境、社会等公共政策的制定，应当服从国家发展规划，服务于国家发展规划的实施。"⟩
    "第26条第1款要求各地区各部门政策符合产业发展和结构调整方向、区域发展和空间格局优化方向；第2款要求重大生产力布局和自然资源、人口、生态环境、社会等公共政策服从并服务于国家发展规划。"
    "两款分别约束一般地区/部门政策方向与重大生产力布局及公共政策制定。"
    [.naturalResources, .population, .ecoEnvironment, .social, .otherPublicPolicy]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 26, "1"⟩,
       "各地区、各部门制定政策，应当符合国家发展规划确定的产业发展和结构调整方向、区域发展和空间格局优化方向。"⟩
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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 27, "2"⟩,
     "中央财政资金优先投向国家发展规划确定的重大战略任务、重大政策举措、重大工程项目，中央财政资金的管理和使用应当按照预算相关法律法规执行。"⟩
    "第27条第1款要求合理配置公共资源、引导社会资源支持“三重大”；第2款要求中央财政资金优先投向“三重大”且其管理和使用严格按照预算相关法律法规执行。"
    "中央财政资金优先投向与遵守预算法律法规构成合取约束，不得以优先投向名义绕过预算管理规定。"
    [.majorStrategicTasks, .majorPolicyMeasures, .majorProjects]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 27, "1"⟩,
       "各地区、各部门应当合理配置公共资源、积极引导社会资源，支持实施国家发展规划确定的重大战略任务、重大政策举措、重大工程项目。"⟩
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
    ⟨⟨.registered "cn_02_056", "2026-03-12", 28, "1"⟩,
     "国务院加强对国家发展规划实施情况的动态监测和评估，监测评估结果作为加强和改进国家发展规划实施的重要依据。"⟩
    "第28条要求国务院加强动态监测评估并将结果作为改进实施重要依据，具体工作由国务院国家发展规划主管部门会同国家有关部门承担。"
    "区别于第30条中期评估与第31条总结评估的法定人大报告程序，本条规范持续性动态监测评估。"
    [.stateCouncilDynamicMonitoring, .resultsUsedToImproveImpl, .competentDeptJointExecution]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 28, "2"⟩,
       "国务院国家发展规划主管部门会同国家有关部门承担动态监测和评估的具体工作。"⟩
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

end CnLaw.Semantics.Constitutional.DevelopmentPlanning.ReviewAndImplementation
