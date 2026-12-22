import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
import CnLaw.Semantics.Constitutional.EthnicUnity.ExchangeAndProsperity

/-!
# 《中华人民共和国国家发展规划法》第五章监督与第六章附则（第29—38条）

本模块依据《中华人民共和国国家发展规划法》（2026年3月12日第十四届全国人民代表大会第四次会议通过，
自公布之日起施行；全国目录编号 `cn_02_056`），完整建模第五章国家发展规划实施的监督（第29—35条）与第六章附则（第36—38条），共 10 条：
- 第29条：全国人大及其常委会依法监督（第1款）及全国人大财经委和有关专门委员会承担具体监督工作（第2款）；
- 第30条：中期评估全流程四款闭环——中期评估报告报党中央同意并提请常委会审议（第1款）、审议前财经委联合专题调研报告（第4款）、常委会审议意见交国务院研究处理及国务院书面报告（第2款）、三项法定材料向全国人大代表通报并以适当方式向社会公布（第3款）；
- 第31条：规划期结束前总结评估——国务院组织总结评估、报党中央同意并与下一个规划期国家发展规划草案一并提交全国人大（直接闭环衔接第16条第2款）；
- 第32条：国务院国家发展规划主管部门会同国家有关部门承担中期评估和总结评估具体工作；
- 第33条：监察机关和审计机关在各自职责范围内依法对国家发展规划实施情况进行监督；
- 第34条：国家发展规划实施情况作为衡量各地区、各部门依法履职情况的重要参考；
- 第35条：国家工作人员在国家发展规划工作中滥用职权、玩忽职守、徇私舞弊或者有其他违法行为的依法追究责任（严格限定主体为国家工作人员且限于国家发展规划工作范围，区分四类法定违法情形）；
- 第36条：省级五年规划纲要草案报送国务院主管部门衔接与批准后报送备案双阶段义务（第1款），以及县级以上地方五年规划纲要与上级衔接及程序参照执行（第2—3款）——清晰证明省级、设区的市/县级与乡级的三级层级制度差异；
- 第37条：国家坚持“一国两制”方针，支持香港、澳门特别行政区主动对接国家发展规划（与第36条内地省级报送衔接与备案机制形成显著宪法制度对照）；
- 第38条：本法自公布之日起施行——基于 `TimePeriod.Ymd` 公历日期建模公布日与查询日的精确施行状态（公布日未核定保留 `.undetermined`，非法日期失败关闭返回 `.undetermined`，公布日前 `.negated`，公布当日及之后 `.established`）。

## 建模口径与边界
- 所有条文引文均逐字核对 `lexifina/china-law@8cfb75cfc5`（`法律/国家发展规划法`），版本标识为 `"2026-03-12"`。
- 第38条原文为“本法自公布之日起施行。”，未在正文中写明静态日历日期且未列入 `ValidityEvents` 固定日期登记，故以经外部核定的公布日期（事实为 2026-03-12 主席令第七十二号）与查询日期作为显式输入建模，不擅自伪造 `legal_validity_event`。
-/

namespace CnLaw.Semantics.Constitutional.DevelopmentPlanning.SupervisionAndSupplementary

open CnLaw
open CnLaw.Organization
open CnLaw.TimePeriod
open CnLaw.Semantics.Constitution.LocalOrgans (Level)
open CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
  (factAny factAny_eq_established_iff factAny_eq_negated_iff
   factAnd_eq_negated_iff factOr_eq_established_iff factAll_eq_negated_iff)
open CnLaw.Semantics.Constitutional.EthnicUnity.ExchangeAndProsperity (atLeastCounty)

/-! ## 第29条：全国人大及其常委会依法监督与财经委等具体监督分工 -/

/-- 第29条明列的国家发展规划实施监督两层人大主体。 -/
@[legal_model, legal_non_action] inductive Art29SupervisionBody where
  | npcAndStandingCommittee
  | financialAndSpecialCommittees
  deriving DecidableEq, Repr

@[legal_model] def art29Bodies : LegalModel (List Art29SupervisionBody) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 29, "1"⟩,
     "全国人民代表大会及其常务委员会对国家发展规划实施情况依法进行监督。"⟩
    "第29条第1款明确全国人大及其常委会依法监督权；第2款明确全国人大财政经济委员会和有关专门委员会承担具体监督工作。"
    "区分法定监督权主体与承担具体监督工作的专门委员会。"
    [.npcAndStandingCommittee, .financialAndSpecialCommittees]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 29, "2"⟩,
       "全国人民代表大会财政经济委员会和有关专门委员会承担国家发展规划实施监督的具体工作。"⟩
      "第29条第2款规定财经委和有关专门委员会承担具体监督工作。"])
    (externalFacts := ["全国人大及其常委会是否依法开展监督、财经委和有关专门委员会是否承担具体监督工作。"])

@[legal_model] def art29BodiesMapping : LegalModel.EnumerationMapping art29Bodies :=
  art29Bodies.mapAtoms
    [("全国人民代表大会及其常务委员会", .npcAndStandingCommittee),
     ("全国人民代表大会财政经济委员会和有关专门委员会", .financialAndSpecialCommittees)]

/-- 判定第29条两级人大监督职责是否均已落实。 -/
@[legal_model] def evalArt29 (active : Art29SupervisionBody → FactStatus) : FactStatus :=
  FactStatus.all (art29Bodies.expected.map active)

@[legal_model] def art29Model : LegalModel ((Art29SupervisionBody → FactStatus) → FactStatus) :=
  art29Bodies.withExpected evalArt29
    (conclusion := "全国人大及其常委会依法监督与财经委及有关专门委员会具体监督工作两项均须到位。")

/-- 全称性质：第29条人大监督体系三值完整刻画。 -/
theorem art29_npc_supervision_iff (f : Art29SupervisionBody → FactStatus) :
    (art29Model.expected f = .established ↔
      f .npcAndStandingCommittee = .established ∧
      f .financialAndSpecialCommittees = .established) ∧
    (art29Model.expected f = .negated ↔
      f .npcAndStandingCommittee = .negated ∨
      f .financialAndSpecialCommittees = .negated) := by
  constructor
  · change FactStatus.all (art29Bodies.expected.map f) = .established ↔ _
    simp [art29Bodies, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · change FactStatus.all (art29Bodies.expected.map f) = .negated ↔ _
    simp [art29Bodies, LegalModel.literal, FactStatus.all, factAnd_eq_negated_iff]

/-! ## 第30条：中期评估全流程四款闭环与三项公开通报材料 -/

/-- 第30条第3款明列应当向全国人大代表通报并以适当方式向社会公布的三项法定材料。 -/
@[legal_model, legal_non_action] inductive Art30DisclosureItem where
  | midtermEvaluationReport
  | standingCommitteeDeliberationOpinions
  | stateCouncilHandlingReport
  deriving DecidableEq, Repr

@[legal_model] def art30Items : LegalModel (List Art30DisclosureItem) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 30, "3"⟩,
     "国家发展规划实施情况的中期评估报告、全国人民代表大会常务委员会组成人员的审议意见和国务院对审议意见的研究处理情况，应当向全国人民代表大会代表通报并以适当方式向社会公布，接受社会监督。"⟩
    "第30条全四款构成中期评估完整闭环：中期评估报告报党中央同意提请常委会审议（第1款）、审议前财经委会同有关专门委员会专题调研并提调研报告（第4款）、审议意见交国务院研究处理并提出书面报告（第2款）、三项法定材料向全国人大代表通报并向社会公布（第3款）。"
    "三项材料缺任一项未向代表通报或未向社会公布，即不合第30条第3款公开透明要求。"
    [.midtermEvaluationReport, .standingCommitteeDeliberationOpinions, .stateCouncilHandlingReport]
    (supporting := [
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 30, "1"⟩,
        "国家发展规划实施的中期阶段，国务院应当组织对国家发展规划实施情况进行中期评估，形成中期评估报告，报党中央同意后，提请全国人民代表大会常务委员会审议。"⟩
        "第30条第1款规定中期评估报告经党中央同意后提请全国人大常委会审议。",
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 30, "2"⟩,
        "全国人民代表大会常务委员会审议后，应当将审议意见交由国务院研究处理，国务院应当将研究处理情况向全国人民代表大会常务委员会提出书面报告。"⟩
        "第30条第2款规定审议意见交办与国务院书面报告闭环。",
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 30, "4"⟩,
        "全国人民代表大会常务委员会审议国家发展规划实施情况的中期评估报告前，财政经济委员会应当会同有关专门委员会开展专题调查研究，并向常务委员会提出调研报告。"⟩
        "第30条第4款规定常委会审议前的财经委联合专题调研与调研报告前置环节。"])
    (externalFacts := ["中期评估程序各环节、审议前专题调研报告、国务院书面报告及三项材料的代表通报与社会公布情况。"])

@[legal_model] def art30ItemsMapping : LegalModel.EnumerationMapping art30Items :=
  art30Items.mapAtoms
    [("中期评估报告", .midtermEvaluationReport),
     ("审议意见", .standingCommitteeDeliberationOpinions),
     ("国务院对审议意见的研究处理情况", .stateCouncilHandlingReport)]

/-- 第30条中期评估四款闭环评估输入。 -/
@[legal_model] structure Art30Facts where
  midtermReportApprovedByPartyAndSubmitted : FactStatus
  preDeliberationCommitteeResearchReport : FactStatus
  opinionsDeliveredAndStateCouncilWrittenReport : FactStatus
  circulatedToNpcDeputies : Art30DisclosureItem → FactStatus
  publishedToSociety : Art30DisclosureItem → FactStatus

/-- 判定中期评估全流程是否完整满足第30条全部四款要求。 -/
@[legal_model] def evalArt30 (f : Art30Facts) : FactStatus :=
  let proceduralCore :=
    f.midtermReportApprovedByPartyAndSubmitted.and
      (f.preDeliberationCommitteeResearchReport.and f.opinionsDeliveredAndStateCouncilWrittenReport)
  let disclosureCore :=
    FactStatus.all (art30Items.expected.map fun item =>
      (f.circulatedToNpcDeputies item).and (f.publishedToSociety item))
  proceduralCore.and disclosureCore

@[legal_model] def art30Model : LegalModel (Art30Facts → FactStatus) :=
  art30Items.withExpected evalArt30
    (conclusion := "中期评估报审、审议前专题调研报告、国务院书面处理报告以及三项材料的代表通报与社会公布全部满足方为合规。")

/-- 全称性质：第30条中期评估四款闭环三值完整刻画。 -/
theorem art30_midterm_evaluation_iff (f : Art30Facts) :
    (art30Model.expected f = .established ↔
      f.midtermReportApprovedByPartyAndSubmitted = .established ∧
      f.preDeliberationCommitteeResearchReport = .established ∧
      f.opinionsDeliveredAndStateCouncilWrittenReport = .established ∧
      (∀ item : Art30DisclosureItem,
        f.circulatedToNpcDeputies item = .established ∧
        f.publishedToSociety item = .established)) ∧
    (art30Model.expected f = .negated ↔
      f.midtermReportApprovedByPartyAndSubmitted = .negated ∨
      f.preDeliberationCommitteeResearchReport = .negated ∨
      f.opinionsDeliveredAndStateCouncilWrittenReport = .negated ∨
      (∃ item : Art30DisclosureItem,
        f.circulatedToNpcDeputies item = .negated ∨
        f.publishedToSociety item = .negated)) := by
  constructor
  · change evalArt30 f = .established ↔ _
    simp only [evalArt30, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art30Items, LegalModel.literal, and_assoc]
    constructor
    · rintro ⟨h1, h2, h3, hall⟩
      refine ⟨h1, h2, h3, fun item => ?_⟩
      exact (FactStatus.and_eq_established_iff _ _).mp
        (hall _ (List.mem_map.mpr ⟨item, by cases item <;> decide, rfl⟩))
    · rintro ⟨h1, h2, h3, hall⟩
      refine ⟨h1, h2, h3, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨item, _, rfl⟩
      exact (FactStatus.and_eq_established_iff _ _).mpr (hall item)
  · change evalArt30 f = .negated ↔ _
    simp only [evalArt30, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art30Items, LegalModel.literal, or_assoc]
    constructor
    · rintro (h1 | h2 | h3 | ⟨x, hx, hxn⟩)
      · exact Or.inl h1
      · exact Or.inr (Or.inl h2)
      · exact Or.inr (Or.inr (Or.inl h3))
      · rcases List.mem_map.mp hx with ⟨item, _, rfl⟩
        exact Or.inr (Or.inr (Or.inr ⟨item, (factAnd_eq_negated_iff _ _).mp hxn⟩))
    · rintro (h1 | h2 | h3 | ⟨item, hi⟩)
      · exact Or.inl h1
      · exact Or.inr (Or.inl h2)
      · exact Or.inr (Or.inr (Or.inl h3))
      · refine Or.inr (Or.inr (Or.inr ⟨_, List.mem_map.mpr ⟨item, ?_, rfl⟩,
          (factAnd_eq_negated_iff _ _).mpr hi⟩))
        cases item <;> decide

/-- 程序边界定理：国务院仅口头说明而未向全国人大常委会提出书面研究处理报告，或常委会审议前缺少财经委联合调研报告的，第30条程序均判定否定。 -/
theorem art30_missing_pre_research_negates (h1 h3 : FactStatus)
    (cd ps : Art30DisclosureItem → FactStatus) :
    art30Model.expected ⟨h1, .negated, h3, cd, ps⟩ = .negated := by
  have hc : h1.and (FactStatus.negated.and h3) = .negated := by
    cases h1 <;> cases h3 <;> decide
  change (h1.and (FactStatus.negated.and h3)).and _ = .negated
  rw [hc]
  rfl

/-! ## 第31条：规划期结束前总结评估与下期草案一并提交全国人大 -/

/-- 第31条明列总结评估的四项顺序法定要件。 -/
@[legal_model, legal_non_action] inductive Art31SummaryReq where
  | conductedBeforePeriodEnd
  | summaryReportFormed
  | partyCentralConsentObtained
  | submittedWithNextPlanDraftToNpc
  deriving DecidableEq, Repr

@[legal_model] def art31Reqs : LegalModel (List Art31SummaryReq) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 31, "1"⟩,
     "国家发展规划的规划期结束前，国务院应当组织对国家发展规划实施情况进行总结评估，形成总结评估报告，报党中央同意后，与提请审查和批准的下一个规划期国家发展规划草案一并提交全国人民代表大会。"⟩
    "第31条规定须在规划期结束前完成总结评估、形成总结评估报告、报党中央同意，并与下一个规划期国家发展规划草案一并提交全国人大。"
    "与第16条第2款互为镜像闭环，构成规划期交接的强制衔接制度。"
    [.conductedBeforePeriodEnd, .summaryReportFormed,
      .partyCentralConsentObtained, .submittedWithNextPlanDraftToNpc]
    (externalFacts := ["总结评估时点、报告形成、党中央同意及与下期草案一并提交全国人大情况。"])

@[legal_model] def art31ReqsMapping : LegalModel.EnumerationMapping art31Reqs :=
  art31Reqs.mapAtoms
    [("规划期结束前", .conductedBeforePeriodEnd),
     ("形成总结评估报告", .summaryReportFormed),
     ("报党中央同意后", .partyCentralConsentObtained),
     ("与提请审查和批准的下一个规划期国家发展规划草案一并提交全国人民代表大会", .submittedWithNextPlanDraftToNpc)]

/-- 判定总结评估是否完整满足第31条四项法定要件。 -/
@[legal_model] def evalArt31 (met : Art31SummaryReq → FactStatus) : FactStatus :=
  FactStatus.all (art31Reqs.expected.map met)

@[legal_model] def art31Model : LegalModel ((Art31SummaryReq → FactStatus) → FactStatus) :=
  art31Reqs.withExpected evalArt31
    (conclusion := "规划期结束前开展、形成总结评估报告、报党中央同意及与下期草案一并提交全国人大四项缺一不可。")

/-- 全称性质：第31条总结评估程序完备三值完整刻画。 -/
theorem art31_summary_evaluation_iff (f : Art31SummaryReq → FactStatus) :
    (art31Model.expected f = .established ↔ ∀ r : Art31SummaryReq, f r = .established) ∧
    (art31Model.expected f = .negated ↔ ∃ r : Art31SummaryReq, f r = .negated) := by
  constructor
  · change FactStatus.all (art31Reqs.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art31Reqs, LegalModel.literal]
    constructor
    · intro h r; exact h (f r) (List.mem_map.mpr ⟨r, by cases r <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact h r
  · change FactStatus.all (art31Reqs.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art31Reqs, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact ⟨r, hxn⟩
    · rintro ⟨r, hr⟩; exact ⟨f r, List.mem_map.mpr ⟨r, by cases r <;> decide, rfl⟩, hr⟩

/-! ## 第32条：中期评估与总结评估的具体承办职责 -/

/-- 第32条明列由国务院国家发展规划主管部门会同国家有关部门具体承担的两类评估工作。 -/
@[legal_model, legal_non_action] inductive Art32EvalKind where
  | midtermEvaluation
  | summaryEvaluation
  deriving DecidableEq, Repr

@[legal_model] def art32Kinds : LegalModel (List Art32EvalKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 32, "1"⟩,
     "国务院国家发展规划主管部门会同国家有关部门承担国家发展规划实施情况中期评估和总结评估的具体工作。"⟩
    "国务院国家发展规划主管部门会同国家有关部门共同承担中期评估和总结评估两类具体工作。"
    "仅规范两类定期评估的具体承办分工；动态监测评估具体承办另见第28条第2款。"
    [.midtermEvaluation, .summaryEvaluation]
    (externalFacts := ["主体是否为国务院国家发展规划主管部门、是否会同国家有关部门及两类评估具体工作落实情况。"])

@[legal_model] def art32KindsMapping : LegalModel.EnumerationMapping art32Kinds :=
  art32Kinds.mapAtoms
    [("中期评估", .midtermEvaluation),
     ("总结评估", .summaryEvaluation)]

/-- 第32条评估承办核验输入。 -/
@[legal_model] structure Art32Facts where
  isCompetentDeptJointly : FactStatus
  evalExecuted : Art32EvalKind → FactStatus

/-- 判定主管部门会同有关部门是否履行第32条两类评估具体工作职责。 -/
@[legal_model] def evalArt32 (f : Art32Facts) : FactStatus :=
  f.isCompetentDeptJointly.and (FactStatus.all (art32Kinds.expected.map f.evalExecuted))

@[legal_model] def art32Model : LegalModel (Art32Facts → FactStatus) :=
  art32Kinds.withExpected evalArt32
    (conclusion := "国务院国家发展规划主管部门须会同国家有关部门共同承担中期评估与总结评估两类具体工作。")

/-- 全称性质：第32条评估具体承办职责三值完整刻画。 -/
theorem art32_eval_execution_iff (f : Art32Facts) :
    (art32Model.expected f = .established ↔
      f.isCompetentDeptJointly = .established ∧
      f.evalExecuted .midtermEvaluation = .established ∧
      f.evalExecuted .summaryEvaluation = .established) ∧
    (art32Model.expected f = .negated ↔
      f.isCompetentDeptJointly = .negated ∨
      f.evalExecuted .midtermEvaluation = .negated ∨
      f.evalExecuted .summaryEvaluation = .negated) := by
  constructor
  · change evalArt32 f = .established ↔ _
    simp [evalArt32, art32Kinds, LegalModel.literal, FactStatus.all,
      FactStatus.and_eq_established_iff]
  · change evalArt32 f = .negated ↔ _
    simp [evalArt32, art32Kinds, LegalModel.literal, FactStatus.all,
      factAnd_eq_negated_iff]

/-! ## 第33条：监察机关与审计机关依法监督 -/

/-- 第33条明列在各自职责范围内依法监督国家发展规划实施情况的两类专门监督机关。 -/
@[legal_model, legal_non_action] inductive Art33OversightOrgan where
  | supervisoryOrgan
  | auditOrgan
  deriving DecidableEq, Repr

@[legal_model] def art33Organs : LegalModel (List Art33OversightOrgan) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 33, "1"⟩,
     "监察机关和审计机关在各自职责范围内对国家发展规划实施情况依法进行监督。"⟩
    "监察机关与审计机关须在各自法定职责范围内对国家发展规划实施情况依法进行监督，不得越权行使对方职责。"
    "两类机关各自独立依法监督；具体监察权与审计权界限另依《监察法》《审计法》确定。"
    [.supervisoryOrgan, .auditOrgan]
    (externalFacts := ["监督主体是否为监察机关或审计机关、行为是否在各自法定职责范围内且依法开展监督。"])

@[legal_model] def art33OrgansMapping : LegalModel.EnumerationMapping art33Organs :=
  art33Organs.mapAtoms
    [("监察机关", .supervisoryOrgan),
     ("审计机关", .auditOrgan)]

/-- 复用宪法已登记的监察机关与审计机关法定组织类别标识。 -/
@[legal_model, legal_organization_use] def art33OrganOrgRefs :
    OrganizationReferences art33OrgansMapping :=
  art33OrgansMapping.orgRefs fun
    | .supervisoryOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.supervisionType)
    | .auditOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.nationalAuditType)

/-- 第33条专门机关监督评估输入。 -/
@[legal_model] structure Art33Facts where
  organ : Art33OversightOrgan
  withinOwnStatutoryMandate : FactStatus
  supervisesLawfully : FactStatus

/-- 判定监察机关或审计机关对国家发展规划实施情况的监督是否符合第33条职责范围与依法监督要件。 -/
@[legal_model] def evalArt33 (f : Art33Facts) : FactStatus :=
  f.withinOwnStatutoryMandate.and f.supervisesLawfully

@[legal_model] def art33Model : LegalModel (Art33Facts → FactStatus) :=
  art33Organs.withExpected evalArt33
    (conclusion := "监察机关或审计机关开展规划实施监督须同时满足在其各自法定职责范围内且依法监督。")

/-- 全称性质：第33条监察与审计监督合法履职三值完整刻画。 -/
theorem art33_oversight_mandate_iff (f : Art33Facts) :
    (art33Model.expected f = .established ↔
      f.withinOwnStatutoryMandate = .established ∧ f.supervisesLawfully = .established) ∧
    (art33Model.expected f = .negated ↔
      f.withinOwnStatutoryMandate = .negated ∨ f.supervisesLawfully = .negated) := by
  constructor
  · change evalArt33 f = .established ↔ _
    exact FactStatus.and_eq_established_iff _ _
  · change evalArt33 f = .negated ↔ _
    exact factAnd_eq_negated_iff _ _

/-! ## 第34条：规划实施情况作为衡量依法履职情况的重要参考 -/

/-- 第34条明列以规划实施情况衡量依法履职情况的两类对象。 -/
@[legal_model, legal_non_action] inductive Art34EvaluatedUnit where
  | region
  | department
  deriving DecidableEq, Repr

@[legal_model] def art34Units : LegalModel (List Art34EvaluatedUnit) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 34, "1"⟩,
     "国家发展规划实施情况应当作为衡量各地区、各部门依法履职情况的重要参考。"⟩
    "各地区、各部门的依法履职衡量考核应当将国家发展规划实施情况纳入重要参考。"
    "仅核验履职衡量机制是否纳入规划实施情况，不设定量化权重或单一否决规则。"
    [.region, .department]
    (externalFacts := ["对各地区或各部门的依法履职衡量是否已将国家发展规划实施情况作为重要参考。"])

@[legal_model] def art34UnitsMapping : LegalModel.EnumerationMapping art34Units :=
  art34Units.mapAtoms
    [("各地区", .region),
     ("各部门", .department)]

/-- 判定各地区、各部门依法履职衡量是否已按第34条将规划实施情况纳入重要参考。 -/
@[legal_model] def evalArt34 (unit : Art34EvaluatedUnit) (planImplUsedAsReference : Art34EvaluatedUnit → FactStatus) :
    FactStatus :=
  planImplUsedAsReference unit

@[legal_model] def art34Model : LegalModel (Art34EvaluatedUnit → (Art34EvaluatedUnit → FactStatus) → FactStatus) :=
  art34Units.withExpected evalArt34
    (conclusion := "对各地区与各部门分别核验规划实施情况是否作为依法履职的重要参考。")

/-- 全称性质：第34条各地区与各部门依法履职衡量三值完整刻画（直接保值映射）。 -/
theorem art34_performance_reference_iff (u : Art34EvaluatedUnit) (f : Art34EvaluatedUnit → FactStatus) :
    art34Model.expected u f = f u ∧
    ((∀ x : Art34EvaluatedUnit, art34Model.expected x f = .established) ↔
      f .region = .established ∧ f .department = .established) ∧
    ((∃ x : Art34EvaluatedUnit, art34Model.expected x f = .negated) ↔
      f .region = .negated ∨ f .department = .negated) := by
  refine ⟨rfl, ?_, ?_⟩
  · constructor
    · intro h; exact ⟨h .region, h .department⟩
    · rintro ⟨hr, hd⟩ x; cases x <;> assumption
  · constructor
    · rintro ⟨x, hx⟩
      cases x with
      | region => exact Or.inl hx
      | department => exact Or.inr hx
    · rintro (hr | hd)
      · exact ⟨.region, hr⟩
      · exact ⟨.department, hd⟩

/-! ## 第35条：国家工作人员规划工作违法责任 -/

/-- 第35条明列的国家工作人员在国家发展规划工作中的四类违法行为情形（含“其他违法行为”兜底）。 -/
@[legal_model, legal_non_action] inductive Art35MisconductKind where
  | abuseOfPower
  | derelictionOfDuty
  | favoritismForPersonalGain
  | otherIllegalAct
  deriving DecidableEq, Repr

@[legal_model] def art35Misconducts : LegalModel (List Art35MisconductKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 35, "1"⟩,
     "国家工作人员在国家发展规划工作中滥用职权、玩忽职守、徇私舞弊或者有其他违法行为的，依法追究责任。"⟩
    "第35条限定追责主体为“国家工作人员”、行为场景为“在国家发展规划工作中”，且具备滥用职权、玩忽职守、徇私舞弊或其他违法行为之一时依法追究责任。"
    "本条采用转致式责任条款（“依法追究责任”），未内置具体处分或刑罚幅度，且不直接对非国家工作人员（如社会主体）创设行政处罚。"
    [.abuseOfPower, .derelictionOfDuty, .favoritismForPersonalGain, .otherIllegalAct]
    (externalFacts := ["行为人是否为国家工作人员、行为是否发生在国家发展规划工作中、是否构成四类违法行为之一。"])

@[legal_model] def art35MisconductsMapping : LegalModel.EnumerationMapping art35Misconducts :=
  art35Misconducts.mapAtoms
    [("滥用职权", .abuseOfPower),
     ("玩忽职守", .derelictionOfDuty),
     ("徇私舞弊", .favoritismForPersonalGain),
     ("其他违法行为", .otherIllegalAct)]

/-- 第35条追责评估输入。 -/
@[legal_model] structure Art35Facts where
  isStateFunctionary : FactStatus
  inNationalPlanningWork : FactStatus
  committedMisconduct : Art35MisconductKind → FactStatus

/-- 判定是否触发第35条依法追究责任：主体须为国家工作人员、须在国家发展规划工作中，且存在四类违法行为之一。 -/
@[legal_model] def evalArt35 (f : Art35Facts) : FactStatus :=
  (f.isStateFunctionary.and f.inNationalPlanningWork).and
    (factAny (art35Misconducts.expected.map f.committedMisconduct))

@[legal_model] def art35Model : LegalModel (Art35Facts → FactStatus) :=
  art35Misconducts.withExpected evalArt35
    (conclusion := "国家工作人员在国家发展规划工作中实施滥用职权、玩忽职守、徇私舞弊或其他违法行为之一，即触发依法追责；非国家工作人员不落入本条追责范围。")

/-- 全称性质：第35条依法追究责任触发三值完整刻画。 -/
theorem art35_liability_iff (f : Art35Facts) :
    (art35Model.expected f = .established ↔
      f.isStateFunctionary = .established ∧
      f.inNationalPlanningWork = .established ∧
      (∃ m : Art35MisconductKind, f.committedMisconduct m = .established)) ∧
    (art35Model.expected f = .negated ↔
      f.isStateFunctionary = .negated ∨
      f.inNationalPlanningWork = .negated ∨
      (∀ m : Art35MisconductKind, f.committedMisconduct m = .negated)) := by
  constructor
  · change evalArt35 f = .established ↔ _
    simp only [evalArt35, FactStatus.and_eq_established_iff, factAny_eq_established_iff,
      art35Misconducts, LegalModel.literal, and_assoc]
    constructor
    · rintro ⟨hs, hw, ⟨x, hx, hxe⟩⟩
      rcases List.mem_map.mp hx with ⟨m, _, rfl⟩
      exact ⟨hs, hw, m, hxe⟩
    · rintro ⟨hs, hw, m, hm⟩
      refine ⟨hs, hw, f.committedMisconduct m, List.mem_map.mpr ⟨m, ?_, rfl⟩, hm⟩
      cases m <;> decide
  · change evalArt35 f = .negated ↔ _
    simp only [evalArt35, factAnd_eq_negated_iff, factAny_eq_negated_iff,
      art35Misconducts, LegalModel.literal, or_assoc]
    constructor
    · rintro (hs | hw | hall)
      · exact Or.inl hs
      · exact Or.inr (Or.inl hw)
      · refine Or.inr (Or.inr (fun m => hall (f.committedMisconduct m) (List.mem_map.mpr ⟨m, ?_, rfl⟩)))
        cases m <;> decide
    · rintro (hs | hw | hall)
      · exact Or.inl hs
      · exact Or.inr (Or.inl hw)
      · refine Or.inr (Or.inr (fun x hx => ?_))
        rcases List.mem_map.mp hx with ⟨m, _, rfl⟩
        exact hall m

/-- 主体边界定理：非国家工作人员（如咨询专家、企业人员）即使在规划相关活动中存在违规，亦不直接触发第35条“国家工作人员”追责条款（应另依保密法、刑法或其他法律法规处理）。 -/
theorem art35_non_state_functionary_excluded (w : FactStatus) (m : Art35MisconductKind → FactStatus) :
    art35Model.expected ⟨.negated, w, m⟩ = .negated := by
  change (FactStatus.negated.and w).and (factAny (art35Misconducts.expected.map m)) = .negated
  have h1 : FactStatus.negated.and w = .negated := by cases w <;> decide
  rw [h1]
  rfl

/-! ## 第36条：省级规划衔接备案与县级以上地方规划参照执行（三级层级边界） -/

/-- 第36条区分的地方规划层级：省级（省、自治区、直辖市）、设区的市与县级（县级以上非省级）、乡级（低于县级，不落入本条范围）。 -/
@[legal_model, legal_non_action] inductive Art36LocalTier where
  | provincial
  | subProvincialAtLeastCounty
  | belowCounty
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于刻画第36条“县级以上地方”范围之外的乡级行政层级边界"]
  Art36LocalTier.belowCounty

@[legal_model] def art36Tiers : LegalModel (List Art36LocalTier) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 36, "1"⟩,
     "省、自治区、直辖市国民经济和社会发展五年规划纲要草案应当报送国务院国家发展规划主管部门，与国家发展规划相衔接；经本级人民代表大会审查和批准后，报送国务院国家发展规划主管部门备案。"⟩
    "第36条区分两档县级以上地方义务：省级须向国务院主管部门报送草案衔接并在本级人大批准后报送备案；县级以上地方（含省级与市县级）须与上级五年规划纲要衔接并参照本法程序执行；乡级不在本条“县级以上地方”范围内。"
    "准确刻画省级双阶段报国务院主管部门（草案衔接+批准后备案）与市县级仅向上级衔接的层级差异。"
    [.provincial, .subProvincialAtLeastCounty]
    (supporting := [
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 36, "2"⟩,
        "县级以上地方本行政区域内国民经济和社会发展五年规划纲要应当与上级国民经济和社会发展五年规划纲要相衔接，坚持因地制宜，突出地方特色。"⟩
        "第36条第2款规定县级以上地方五年规划纲要与上级衔接、因地制宜、突出地方特色。",
      .related ⟨⟨.registered "cn_02_056", "2026-03-12", 36, "3"⟩,
        "县级以上地方本行政区域内国民经济和社会发展五年规划纲要的编制、审查和批准、实施及其监督等程序，参照本法有关规定执行。"⟩
        "第36条第3款规定县级以上地方五年规划纲要程序参照本法有关规定执行。"])
    (externalFacts := ["地方行政层级、草案报送衔接与批准后备案情况、与上级规划衔接、因地制宜突出地方特色及参照执行本法程序情况。"])

@[legal_model] def art36TiersMapping : LegalModel.EnumerationMapping art36Tiers :=
  art36Tiers.mapAtoms
    [("省、自治区、直辖市", .provincial),
     ("县级以上地方", .subProvincialAtLeastCounty)]

/-- 第36条地方五年规划纲要评估输入（含第2款“因地制宜、突出地方特色”独立要件）。 -/
@[legal_model] structure Art36Facts where
  tier : Art36LocalTier
  draftSentToCentralDeptForAlignment : FactStatus
  approvedByLocalCongressAndFiledWithCentralDept : FactStatus
  alignedWithSuperiorFiveYearPlan : FactStatus
  locallyAdaptedAndDistinctive : FactStatus
  proceduresReferToThisLaw : FactStatus

/-- 第36条评估结果：区分省级对中央主管部门的衔接备案义务与县级以上地方普遍的上级衔接、因地制宜突出特色和程序参照义务。 -/
@[legal_model] structure Art36Outcome where
  centralDeptAlignmentAndFilingCompliant : FactStatus
  localAlignmentAndReferenceCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 判定地方五年规划纲要是否符合第36条各款要求：省级核验全部两档义务；市县级核验上级衔接、因地制宜突出特色与参照执行（无须直报国务院主管部门备案，返回 `.undetermined`）；乡级不在本条范围内，两项均返回 `.undetermined`。 -/
@[legal_model] def evalArt36 (f : Art36Facts) : Art36Outcome :=
  let localOk :=
    f.alignedWithSuperiorFiveYearPlan.and
      (f.locallyAdaptedAndDistinctive.and f.proceduresReferToThisLaw)
  match f.tier with
  | .provincial =>
    { centralDeptAlignmentAndFilingCompliant :=
        f.draftSentToCentralDeptForAlignment.and f.approvedByLocalCongressAndFiledWithCentralDept
      localAlignmentAndReferenceCompliant := localOk }
  | .subProvincialAtLeastCounty =>
    { centralDeptAlignmentAndFilingCompliant := .undetermined
      localAlignmentAndReferenceCompliant := localOk }
  | .belowCounty =>
    { centralDeptAlignmentAndFilingCompliant := .undetermined
      localAlignmentAndReferenceCompliant := .undetermined }

@[legal_model] def art36Model : LegalModel (Art36Facts → Art36Outcome) :=
  art36Tiers.withExpected evalArt36
    (conclusion := "省级须履行报国务院主管部门草案衔接与批准后备案双阶段义务，并履行县级以上地方普遍义务；市县级须与上级衔接、因地制宜突出地方特色并参照本法程序执行，无直报国务院主管部门备案义务；乡级不落入第36条。")

/-- 全称三级层级边界与双向三值定理：对任意事实输入，完整刻画省级、市县级、乡级三类层级在全部适用分量上的成立与否定双向充要条件。 -/
theorem art36_tier_boundaries (f : Art36Facts) :
    (f.tier = .provincial →
      ((art36Model.expected f).centralDeptAlignmentAndFilingCompliant = .established ↔
        f.draftSentToCentralDeptForAlignment = .established ∧
        f.approvedByLocalCongressAndFiledWithCentralDept = .established) ∧
      ((art36Model.expected f).centralDeptAlignmentAndFilingCompliant = .negated ↔
        f.draftSentToCentralDeptForAlignment = .negated ∨
        f.approvedByLocalCongressAndFiledWithCentralDept = .negated) ∧
      ((art36Model.expected f).localAlignmentAndReferenceCompliant = .established ↔
        f.alignedWithSuperiorFiveYearPlan = .established ∧
        f.locallyAdaptedAndDistinctive = .established ∧
        f.proceduresReferToThisLaw = .established) ∧
      ((art36Model.expected f).localAlignmentAndReferenceCompliant = .negated ↔
        f.alignedWithSuperiorFiveYearPlan = .negated ∨
        f.locallyAdaptedAndDistinctive = .negated ∨
        f.proceduresReferToThisLaw = .negated)) ∧
    (f.tier = .subProvincialAtLeastCounty →
      (art36Model.expected f).centralDeptAlignmentAndFilingCompliant = .undetermined ∧
      ((art36Model.expected f).localAlignmentAndReferenceCompliant = .established ↔
        f.alignedWithSuperiorFiveYearPlan = .established ∧
        f.locallyAdaptedAndDistinctive = .established ∧
        f.proceduresReferToThisLaw = .established) ∧
      ((art36Model.expected f).localAlignmentAndReferenceCompliant = .negated ↔
        f.alignedWithSuperiorFiveYearPlan = .negated ∨
        f.locallyAdaptedAndDistinctive = .negated ∨
        f.proceduresReferToThisLaw = .negated)) ∧
    (f.tier = .belowCounty → art36Model.expected f = ⟨.undetermined, .undetermined⟩) := by
  cases f with
  | mk t a b c d e =>
    cases t <;> simp [art36Model, evalArt36, art36Tiers, LegalModel.withExpected,
      FactStatus.and_eq_established_iff, factAnd_eq_negated_iff, and_assoc]

/-! ## 第37条：“一国两制”与支持港澳特别行政区主动对接国家发展规划 -/

/-- 第37条明列的两个特别行政区主体。 -/
@[legal_model, legal_non_action] inductive Art37Sar where
  | hongKongSar
  | macaoSar
  deriving DecidableEq, Repr

@[legal_model] def art37Sars : LegalModel (List Art37Sar) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 37, "1"⟩,
     "国家坚持“一国两制”方针，支持香港特别行政区、澳门特别行政区主动对接国家发展规划，融入和服务国家发展大局。"⟩
    "国家坚持“一国两制”方针，支持香港、澳门特别行政区主动对接国家发展规划并融入和服务国家发展大局。"
    "与第36条内地省级“报送衔接+备案”机制显著不同，第37条以“一国两制”为前提采取“支持主动对接”制度路径，不对港澳设定报送国务院主管部门备案义务。"
    [.hongKongSar, .macaoSar]
    (externalFacts := ["是否坚持一国两制方针、是否支持港澳特区主动对接国家发展规划并融入和服务国家发展大局。"])

@[legal_model] def art37SarsMapping : LegalModel.EnumerationMapping art37Sars :=
  art37Sars.mapAtoms
    [("香港特别行政区", .hongKongSar),
     ("澳门特别行政区", .macaoSar)]

/-- 第37条港澳对接评估输入。 -/
@[legal_model] structure Art37Facts where
  sar : Art37Sar
  upholdsOneCountryTwoSystems : FactStatus
  supportsProactiveAlignment : FactStatus
  supportsIntegratingNationalDevelopment : FactStatus

/-- 判定对香港或澳门特别行政区对接国家发展规划的安排是否符合第37条。 -/
@[legal_model] def evalArt37 (f : Art37Facts) : FactStatus :=
  f.upholdsOneCountryTwoSystems.and
    (f.supportsProactiveAlignment.and f.supportsIntegratingNationalDevelopment)

@[legal_model] def art37Model : LegalModel (Art37Facts → FactStatus) :=
  art37Sars.withExpected evalArt37
    (conclusion := "须同时坚持一国两制方针、支持特别行政区主动对接国家发展规划及融入和服务国家发展大局。")

/-- 全称性质：第37条支持港澳主动对接国家发展规划三值完整刻画。 -/
theorem art37_sar_alignment_iff (f : Art37Facts) :
    (art37Model.expected f = .established ↔
      f.upholdsOneCountryTwoSystems = .established ∧
      f.supportsProactiveAlignment = .established ∧
      f.supportsIntegratingNationalDevelopment = .established) ∧
    (art37Model.expected f = .negated ↔
      f.upholdsOneCountryTwoSystems = .negated ∨
      f.supportsProactiveAlignment = .negated ∨
      f.supportsIntegratingNationalDevelopment = .negated) := by
  constructor
  · change evalArt37 f = .established ↔ _
    simp [evalArt37, FactStatus.and_eq_established_iff]
  · change evalArt37 f = .negated ↔ _
    simp [evalArt37, factAnd_eq_negated_iff]

/-! ## 第38条：本法自公布之日起施行（精确公历日期失败关闭模型） -/

/-- 第38条施行日期查询输入：公布日期须由外部正式公布文书核定（如主席令第七十二号公布日 2026-03-12），缺省时保持未决。 -/
@[legal_model] structure Art38CommencementFacts where
  promulgationDate : Option Ymd
  queryDate : Ymd
  deriving DecidableEq, Repr

/-- 判定在给定查询日期 `queryDate` 时本法是否已自公布之日起施行：
公布日未核定或任一公历日期非法时失败关闭返回 `.undetermined`；公布当日及之后（`promulgationDate.le queryDate`）返回 `.established`；严格早于公布日返回 `.negated`。 -/
@[legal_model] def evalArt38Commencement (f : Art38CommencementFacts) : FactStatus :=
  match f.promulgationDate with
  | none => .undetermined
  | some p =>
    if !p.valid || !f.queryDate.valid then .undetermined
    else if p.le f.queryDate then .established
    else .negated

@[legal_model] def art38Model : LegalModel (Art38CommencementFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 38, "1"⟩,
     "本法自公布之日起施行。"⟩
    "本法自公布之日起（含公布当日）施行；公布日期系由主席令等正式公布文书确定的外部事实，未核定或日期非法时保持未决。"
    "仅刻画“自公布之日起施行”的精确公历起算规则（含公布当日），不判断个案溯及力。"
    evalArt38Commencement
    (assumptions := ["“自公布之日起”包含公布当日，采用 TimePeriod.Ymd.le 精确公历序比较。"])
    (externalFacts := ["全国人大常委会/国家主席令正式公布本法的公历日期（事实为 2026-03-12 主席令第七十二号）及待查询公历日期。"])

/-- 全称施行边界定理：在公布日与查询日均合法的前提下，第38条施行状态成立当且仅当查询日不早于公布日；公布日缺失或任一日期非法时必返回 `.undetermined`。 -/
theorem art38_commencement_boundary (p q : Ymd) :
    (p.valid = true → q.valid = true →
      (art38Model.expected ⟨some p, q⟩ = .established ↔ p.le q = true) ∧
      (art38Model.expected ⟨some p, q⟩ = .negated ↔ p.le q = false)) ∧
    ((p.valid = false ∨ q.valid = false) → art38Model.expected ⟨some p, q⟩ = .undetermined) ∧
    art38Model.expected ⟨none, q⟩ = .undetermined := by
  refine ⟨?_, ?_, rfl⟩
  · intro hp hq
    change (evalArt38Commencement ⟨some p, q⟩ = .established ↔ p.le q = true) ∧
      (evalArt38Commencement ⟨some p, q⟩ = .negated ↔ p.le q = false)
    unfold evalArt38Commencement
    simp only [hp, hq, Bool.not_true, Bool.false_or, Bool.false_eq_true, ↓reduceIte]
    cases hle : p.le q <;> simp
  · intro hinv
    change evalArt38Commencement ⟨some p, q⟩ = .undetermined
    unfold evalArt38Commencement
    rcases hinv with hp | hq
    · simp [hp]
    · simp [hq]

/-- 2026-03-12 公布日实证边界定理：以 2026-03-12 为公布日时，2026-03-11 未施行、2026-03-12 当日已施行、非法日期失败关闭返回未决。 -/
theorem art38_enacted_2026_03_12_boundaries :
    let prom := some (Ymd.mk 2026 3 12)
    art38Model.expected ⟨prom, ⟨2026, 3, 11⟩⟩ = .negated ∧
    art38Model.expected ⟨prom, ⟨2026, 3, 12⟩⟩ = .established ∧
    art38Model.expected ⟨prom, ⟨2026, 2, 30⟩⟩ = .undetermined := by
  decide

/-! ## 匿名回归检验 -/

example : art29Model.expected (fun _ => .established) = .established := by decide
example : art30Model.expected ⟨.established, .established, .established, fun _ => .established, fun _ => .established⟩ = .established := by decide
example : art31Model.expected (fun _ => .established) = .established := by decide
example : art32Model.expected ⟨.established, fun _ => .established⟩ = .established := by decide
example : art33Model.expected ⟨.auditOrgan, .established, .established⟩ = .established := by decide
example : art34Model.expected .region (fun _ => .established) = .established := by decide
example : art35Model.expected ⟨.established, .established, fun | .derelictionOfDuty => .established | _ => .negated⟩ = .established := by decide
example : art36Model.expected ⟨.provincial, .established, .established, .established, .established, .established⟩ = ⟨.established, .established⟩ := by decide
example : art36Model.expected ⟨.subProvincialAtLeastCounty, .undetermined, .undetermined, .established, .negated, .established⟩ = ⟨.undetermined, .negated⟩ := by decide
example : art37Model.expected ⟨.hongKongSar, .established, .established, .established⟩ = .established := by decide

end CnLaw.Semantics.Constitutional.DevelopmentPlanning.SupervisionAndSupplementary
