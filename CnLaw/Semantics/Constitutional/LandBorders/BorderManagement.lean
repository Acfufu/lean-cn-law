import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.StateCouncil.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国陆地国界法》边境区域审批、口岸与紧急措施
2021-10-23 通过，2022-01-01 施行。
https://gat.ln.gov.cn/gat/jffw_141458/gatjzfz/lngacrjzww/flfg/2025031408470084635/index.shtml

第24、42条对照两种区域程序，第25条查线上拦阻设施和规划，第35、36条区分
口岸与边民通道，第47条分开核对紧急事由与实施主体。每次核对同一事项，
证据不足或相互冲突的单项事实填未定。否定只针对被问要件，不裁判行为效力。
-/

namespace CnLaw.Semantics.LandBorders.BorderManagement
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

@[legal_auxiliary "仅供化简三值析取，不含法律判断"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-! ## 两类区域的提案、征求意见与审批 -/

/-- 分开记录国务院和中央军事委员会对同一事项的批准。 -/
@[legal_model, legal_non_action] inductive Approver where
  | council | commission
  deriving DecidableEq

@[legal_model] def zoneAuthorities : LegalModel (List Approver) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 24 "2" "国务院和中央军事委员会"
     methods := [.literal]
     conclusion := "禁区方案报两机关批准。"
     scopeNote := "不含提出方案或被征求意见的机关。" },
   [.council, .commission]⟩

@[legal_model] def zoneTerms : LegalModel.EnumerationMapping zoneAuthorities :=
  { entries := [("国务院", [.council]), ("中央军事委员会", [.commission])] }

@[legal_model, legal_organization_use] def zoneRefs : OrganizationReferences zoneTerms :=
  ⟨fun
    | .council => some (.organization stateCouncilOrgId)
    | .commission => some (.organization centralMilitaryCommissionOrgId)⟩

/-- 只抽取三种事项共用的程序。征求意见须发生在所查方案报批前。 -/
@[legal_model] def exclusion :
    LegalModel (FactStatus → FactStatus → (Approver → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 24 "2"
        "由有关军事机关会同边境省、自治区人民政府提出方案，经征求国务院有关部门意见后，报国务院和中央军事委员会批准。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_050", "2022-01-01"⟩ 24 "3" "边境禁区的变更或者撤销，依照前款规定程序办理。",
       .relatedProvision, "变更、撤销沿用划定程序。"⟩]
     conclusion := "军地共同提案、报批前征求意见及两机关批准缺一不可。"
     scopeNote := "仅查程序，划定时应兼顾的利益另核。不要求被征求意见者赞成。"
     externalFacts := ["有关军事机关会同边境省或自治区政府提案、报批前征求国务院有关部门意见、两机关各自批准。"] },
   fun joint prior approved =>
     joint.and (prior.and (FactStatus.all (zoneAuthorities.expected.map approved)))⟩

theorem exclusion_iff (j p : FactStatus) (a : Approver → FactStatus) :
    exclusion.expected j p a = .established ↔
      j = .established ∧ p = .established ∧
      a .council = .established ∧ a .commission = .established := by
  simp only [exclusion, zoneAuthorities, List.map, FactStatus.all,
    FactStatus.and_established, FactStatus.and_eq_established_iff]

/-- 对已划定的禁区核对进入禁令。警示标志的设置另查，不把见到标志作为禁令条件。 -/
@[legal_model] def barred : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 24 "1"
        "国家根据边防管控需要，可以在靠近陆地国界的特定区域划定边境禁区并设置警示标志，禁止无关人员进入。"
     methods := [.literal]
     conclusion := "进入地点属边境禁区且人员无关，才确认本项禁令适用。"
     scopeNote := "不推断有关人员当然获准进入。"
     externalFacts := ["拟进入区域的禁区身份、人员是否无关。"] },
   fun zone unrelated => zone.and unrelated⟩

@[legal_model] def management :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 42 "2"
        "边境管理区的划定、变更、撤销由边境省、自治区人民政府提出方案，经征求国务院有关部门和有关军事机关意见后，报国务院批准并公告。"
     methods := [.literal]
     conclusion := "省区政府提案，报批前须向两方征求意见，程序完成还需国务院批准和公告。"
     scopeNote := "征求军事机关意见不等于取得中央军事委员会批准。不判公告主体。"
     externalFacts := ["边境省或自治区政府提案、报批前分别向国务院有关部门和有关军事机关征求意见、国务院批准、公告。"] },
   fun province departments military council notice =>
     province.and (departments.and (military.and (council.and notice)))⟩

theorem management_iff (p d m c n : FactStatus) :
    management.expected p d m c n = .established ↔
      p = .established ∧ d = .established ∧ m = .established ∧
      c = .established ∧ n = .established := by
  simp only [management, FactStatus.and_eq_established_iff]

/-- 批准结果不能补足报批前遗漏的意见程序。 -/
theorem late_consultation (j p d c n : FactStatus) (a : Approver → FactStatus) :
    exclusion.expected j .negated a = .negated ∧
    management.expected p d .negated c n = .negated := by
  constructor
  · cases j <;> rfl
  · cases p <;> cases d <;> rfl

/-- 只查人员活动是否落入专门管理范围，不生成通行许可。 -/
@[legal_model] def specialControls :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 42 "1" "边境管理区人员通行、居住依照国家有关规定实行专门管理措施。"
     methods := [.literal]
     conclusion := "在管理区内通行或居住均纳入专门管理。"
     scopeNote := "证件和管理措施内容另依国家有关规定核定。"
     externalFacts := ["是否属边境管理区、人员通行、人员居住。"] },
   fun area transit residence => area.and (transit.or residence)⟩

theorem controls_iff (a t r : FactStatus) :
    specialControls.expected a t r = .established ↔
      a = .established ∧ (t = .established ∨ r = .established) := by
  simp only [specialControls, FactStatus.and_eq_established_iff, either]

/-- 已知在管理区通行仍不能确定是否触及禁区禁令。 -/
theorem distinct_zones (r z : FactStatus) :
    specialControls.expected .established .established r = .established ∧
    barred.expected z .established = z := by
  exact ⟨rfl, FactStatus.and_established z⟩

/-- 任意人员均须核对其是否无关。若只返回地点状态，禁区内有关人员会被误判为禁入。 -/
theorem barred_zone_and_person (zone unrelated : FactStatus) :
    barred.expected zone unrelated = zone.and unrelated := by
  rfl

/-! ## 国界线上的拦阻设施与建设规划 -/

@[legal_model] def planAuthorities : LegalModel (List Approver) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 25 "3" "国务院和中央军事委员会"
     methods := [.literal]
     conclusion := "规划批准机关并列，两方均需核查。"
     scopeNote := "批准对象为边防基础设施建设规划。" },
   [.council, .commission]⟩

@[legal_model] def planTerms : LegalModel.EnumerationMapping planAuthorities :=
  { entries := [("国务院", [.council]), ("中央军事委员会", [.commission])] }

@[legal_model, legal_organization_use] def planRefs : OrganizationReferences planTerms :=
  ⟨fun
    | .council => some (.organization stateCouncilOrgId)
    | .commission => some (.organization centralMilitaryCommissionOrgId)⟩

@[legal_model] def barrier :
    LegalModel (FactStatus → FactStatus → (Approver → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 25 "1"
        "国家根据陆地国界及边境防卫需要，可以在陆地国界内侧建设拦阻、交通、通信、监控、警戒、防卫及辅助设施等边防基础设施，也可以与陆地邻国协商后在陆地国界线上建设拦阻设施。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_050", "2022-01-01"⟩ 25 "3" "边防基础设施的建设规划由国务院和中央军事委员会批准。",
       .relatedProvision, "另查规划批准，不以规划批准代替协商。"⟩]
     conclusion := "第一项查国界线上建设拦阻设施的防卫需要与事先协商，第二项查规划的两方批准。"
     scopeNote := "不将线上协商要求推广到内侧，不判第2款要求或开工许可。"
     externalFacts := ["防卫需要、建设前与陆地邻国协商、该规划各项批准。"] },
   fun need prior approved =>
     (need.and prior, FactStatus.all (planAuthorities.expected.map approved))⟩

/-- 防卫需要和事先协商均成立时，即使仅国务院批准，第一项仍成立。
若把双批准也列为第一项条件，两项就会从一肯定一否定变为均否定。 -/
theorem barrier_line_conditions (need prior : FactStatus) (approved : Approver → FactStatus) :
    (barrier.expected need prior approved).1 = need.and prior := by
  rfl

/-- 规划只查两方批准。若双批准后仍因未协商而否定第二项，就会违反此等式。 -/
theorem barrier_plan_approvals (need prior : FactStatus) (approved : Approver → FactStatus) :
    (barrier.expected need prior approved).2 =
      (approved .council).and (approved .commission) := by
  simp only [barrier, planAuthorities, List.map, FactStatus.all, FactStatus.and_established]

theorem barrier_checks (n p : FactStatus) (a : Approver → FactStatus) :
    (barrier.expected n p a).1 = .established ∧ (barrier.expected n p a).2 = .established ↔
      (n = .established ∧ p = .established) ∧
      a .council = .established ∧ a .commission = .established := by
  simp only [barrier, planAuthorities, List.map, FactStatus.all,
    FactStatus.and_established, FactStatus.and_eq_established_iff]

theorem plan_without_consultation (n : FactStatus) :
    barrier.expected n .negated (fun _ => .established) = (.negated, .established) := by
  cases n <;> rfl

/-! ## 设立口岸、办理关闭事项与设立边民通道 -/

@[legal_model] def portSite :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 35 "1" "国家经与陆地邻国协商，可以在靠近陆地国界的适当地点设立边境口岸。"
     methods := [.literal]
     conclusion := "国家设立口岸须先协商，地点须靠近国界且适当。"
     scopeNote := "不设固定距离，也不以本款推定已履行通知义务。"
     externalFacts := ["与陆地邻国事先协商、地点靠近陆地国界、地点适当。"] },
   fun consulted near suitable => consulted.and (near.and suitable)⟩

@[legal_model] def portProcedure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 35 "2" "边境口岸的设立、关闭、管理等，应当依照法律法规和有关条约确定，并通过外交途径通知陆地邻国。"
     methods := [.literal]
     conclusion := "分别查法律法规、有关条约和外交途径通知，协商不能替代通知。"
     scopeNote := "适用于所查口岸事项，不从本款指定某个国内决定机关。"
     externalFacts := ["依法律法规确定、满足适用条约要求、通过外交途径通知陆地邻国。无相关条约约束须经核实方可视为满足条约项。"] },
   fun domestic treaty notified => domestic.and (treaty.and notified)⟩

theorem establishment_iff (c n s d t f : FactStatus) :
    portSite.expected c n s = .established ∧ portProcedure.expected d t f = .established ↔
      (c = .established ∧ n = .established ∧ s = .established) ∧
      d = .established ∧ t = .established ∧ f = .established := by
  simp only [portSite, portProcedure, FactStatus.and_eq_established_iff]

/-- 第一项仅查设立依据。第二项再查拟行使职权者，主体不符或不明不评价其权限。 -/
@[legal_model] def passage :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 36 "1"
        "国务院有关部门经与陆地邻国相关部门协商或者根据照顾边民往来、维护边境安全稳定的需要，可以设立边民通道并予以规范管理。"
     methods := [.literal]
     conclusion := "与邻国相关部门协商和法定需要是替代依据，行使本条职权须属国务院有关部门。"
     scopeNote := "法定需要按整体核定，不推断单一政策目的已足够。不判设立后管理是否规范。"
     externalFacts := ["国务院有关部门身份、与陆地邻国相关部门协商、照顾边民往来和维护边境安全稳定的法定需要。"] },
   fun actor consulted need =>
     let basis := consulted.or need
     (basis, if actor = .established then basis else .undetermined)⟩

theorem passage_iff (a c n : FactStatus) :
    (passage.expected a c n).2 = .established ↔
      a = .established ∧ (c = .established ∨ n = .established) := by
  cases a <;> cases c <;> cases n <;> decide

theorem unresolved_actor (a c n : FactStatus) (h : a ≠ .established) :
    passage.expected a c n = (c.or n, .undetermined) := by
  simp only [passage, ite_eq_right h]

/-- 边民通道的需要路径不能移用于边境口岸。 -/
theorem different_routes (near suitable : FactStatus) :
    (passage.expected .established .negated .established).2 = .established ∧
    portSite.expected .negated near suitable = .negated := by
  exact ⟨rfl, rfl⟩

/-! ## 紧急措施的依据和组织实施 -/

/-- 第三项逐类核对是否对边境造成严重威胁。 -/
@[legal_model, legal_non_action] inductive Hazard where
  | natural | accident | health | contamination
  deriving DecidableEq

@[legal_model] def hazards : LegalModel (List Hazard) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "1.3" "自然灾害、事故灾难、公共卫生事件或者核生化污染"
     methods := [.literal]
     conclusion := "四类危险择一，核生化污染按原文合为一类。"
     scopeNote := "其他情形另按第四项查。" },
   [.natural, .accident, .health, .contamination]⟩

@[legal_model] def hazardTerms : LegalModel.EnumerationMapping hazards :=
  { entries := [("自然灾害", [.natural]), ("事故灾难", [.accident]),
                ("公共卫生事件", [.health]), ("核生化污染", [.contamination])] }

/-- 每一项内的因果事实均指向该项所查事件，不能把不相干的威胁拼入。 -/
@[legal_model] structure Emergency where
  nearbyWar : FactStatus
  nearbyConflict : FactStatus
  possibleImpact : FactStatus
  majorEvent : FactStatus
  seriousNationalThreat : FactStatus
  seriousResidentThreat : FactStatus
  seriousBorderThreat : Hazard → FactStatus
  otherSeriousImpact : FactStatus

@[legal_model] def emergency : LegalModel (Emergency → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "1" "有下列情形之一的，国家可以封控边境、关闭口岸，并依照有关法律法规采取其他紧急措施："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "1.1" "周边发生战争或者武装冲突可能影响国家边防安全稳定；",
        .relatedProvision, "两种周边情形均核对可能影响。"⟩,
       ⟨.inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "1.2" "发生使国家安全或者边境居民的人身财产安全受到严重威胁的重大事件；",
        .relatedProvision, "同一重大事件严重威胁任一法益。"⟩,
       ⟨.inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "1.3" "边境受到自然灾害、事故灾难、公共卫生事件或者核生化污染的严重威胁；",
        .relatedProvision, "严重程度与危险类别逐一对应。"⟩,
       ⟨.inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "1.4" "其他严重影响陆地国界及边境安全稳定的情形。",
        .relatedProvision, "保留其他严重影响的独立入口。"⟩]
     conclusion := "任一项成立即可确认国家有封控边境、关闭口岸的事由。"
     scopeNote := "不推出必须采取措施或已作决定。其他紧急措施另查法律法规。"
     externalFacts := ["周边战争或武装冲突及可能影响、重大事件及其严重威胁、逐类对边境的严重威胁、其他严重影响。"] },
   fun e =>
     let externalRisk := (e.nearbyWar.or e.nearbyConflict).and e.possibleImpact
     let event := e.majorEvent.and (e.seriousNationalThreat.or e.seriousResidentThreat)
     let danger := (hazards.expected.map e.seriousBorderThreat).foldr FactStatus.or .negated
     externalRisk.or (event.or (danger.or e.otherSeriousImpact))⟩

theorem emergency_iff (e : Emergency) :
    emergency.expected e = .established ↔
      ((e.nearbyWar = .established ∨ e.nearbyConflict = .established) ∧
        e.possibleImpact = .established) ∨
      (e.majorEvent = .established ∧
        (e.seriousNationalThreat = .established ∨ e.seriousResidentThreat = .established)) ∨
      e.seriousBorderThreat .natural = .established ∨
      e.seriousBorderThreat .accident = .established ∨
      e.seriousBorderThreat .health = .established ∨
      e.seriousBorderThreat .contamination = .established ∨
      e.otherSeriousImpact = .established := by
  simp only [emergency, hazards, List.map, List.foldr, either, FactStatus.and_eq_established_iff,
    reduceCtorEq, or_false, or_assoc]

/-- 周边战争已发生，其他事由均排除时，可能影响尚未核实就不能断定可封控。 -/
theorem war_requires_impact (impact : FactStatus) :
    emergency.expected ⟨.established, .negated, impact, .negated, .negated, .negated,
      fun _ => .negated, .negated⟩ = impact := by
  cases impact <;> rfl

/-- 其他严重影响足以触发裁量权，不能据此证明已履行口岸关闭通知。 -/
theorem closure_without_notice (e : Emergency) (d t : FactStatus) :
    emergency.expected { e with otherSeriousImpact := .established } = .established ∧
    portProcedure.expected d t .negated = .negated := by
  constructor
  · apply (emergency_iff _).mpr
    exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr rfl)))))
  · cases d <;> cases t <;> rfl

@[legal_model, legal_non_action] inductive Implementer where
  | department | military | local
  deriving DecidableEq

@[legal_model] def implementers : LegalModel (List Implementer) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "2" "国务院有关部门、有关军事机关和地方人民政府"
     methods := [.literal]
     conclusion := "三类机关列为组织实施主体。"
     scopeNote := "不将组织实施等同于独立决定。" },
   [.department, .military, .local]⟩

@[legal_model] def implementerTerms : LegalModel.EnumerationMapping implementers :=
  { entries := [("国务院有关部门", [.department]), ("有关军事机关", [.military]),
                ("地方人民政府", [.local])] }

@[legal_model, legal_organization_use] def implementerRefs : OrganizationReferences implementerTerms :=
  ⟨fun
    | .department => some (.organizationType Constitution.StateCouncil.councilDepartmentType)
    | .military => none
    | .local => some (.organizationType Constitution.LocalOrgans.localGovernmentType)⟩

/-- 核对单个拟参与实施的机关，职责依据须另查。 -/
@[legal_model] def implementation :
    LegalModel (Emergency → (Implementer → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_050", "2022-01-01"⟩ 47 "2" "前款规定的措施由国务院有关部门、有关军事机关和地方人民政府依照相关法律和规定组织实施。"
     methods := [.literal, .systematic]
     supporting := [⟨emergency.reading.source, .relatedProvision, "仅查前款封控或关闭事由。"⟩]
     conclusion := "先核参与者是否属于列明类别，再核紧急事由及其依法承担的具体任务。"
     scopeNote := "不判断全部机关是否到位，不推定任何一方有单独决定权。同一机关身份未确认或认定冲突时不评价其实施资格。"
     assumptions := ["每次核查一个机关以一种身份参与。多种身份同时获确认按证据冲突处理。"]
     externalFacts := ["拟参与机关的类别及对该措施的具体职责依据。"] },
   fun e member duty =>
     let confirmed := implementers.expected.filter fun role => member role == .established
     if confirmed.length = 1 then (emergency.expected e).and duty else .undetermined⟩

theorem participation_iff (e : Emergency) (m : Implementer → FactStatus) (d : FactStatus) :
    implementation.expected e m d = .established ↔
      ([m .department, m .military, m .local].count .established = 1) ∧
      emergency.expected e = .established ∧ d = .established := by
  have h : (implementers.expected.filter fun role => m role == .established).length =
      [m .department, m .military, m .local].count .established := by
    simp only [implementers, List.filter_cons]
    cases m .department <;> cases m .military <;> cases m .local <;> rfl
  simp only [implementation, h]
  split <;> simp_all only [FactStatus.and_eq_established_iff, true_and, false_and, reduceCtorEq]

theorem conflicting_roles (e : Emergency) (d military : FactStatus) :
    implementation.expected e
      (fun | .military => military | _ => .established) d = .undetermined := by
  cases military <;> rfl

example (e : Emergency) (d : FactStatus) :
    implementation.expected e (fun _ => .negated) d = .undetermined := by rfl

example : emergency.expected ⟨.negated, .negated, .negated, .negated, .negated, .negated,
    fun h => if h = .health then .undetermined else .negated, .negated⟩ = .undetermined := by decide

/-- 两种方案各自已完成提案、征求意见和国务院批准时，
禁区方案尚待核实军委批准，管理区方案则由公告事实决定程序是否齐备。 -/
theorem approval_and_notice (notice : FactStatus) :
    exclusion.expected .established .established
      (fun | .council => .established | .commission => .undetermined) = .undetermined ∧
    management.expected .established .established .established .established notice = notice := by
  cases notice <;> exact ⟨rfl, rfl⟩

-- 法源定位回归。主引与辅引逐一核对，防止条号改变而计算结果不变。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [zoneAuthorities.reading, exclusion.reading, barred.reading, management.reading,
     specialControls.reading, planAuthorities.reading, barrier.reading, portSite.reading,
     portProcedure.reading, passage.reading, hazards.reading, emergency.reading,
     implementers.reading, implementation.reading].map positions =
      [[(24, "2")], [(24, "2"), (24, "3")], [(24, "1")], [(42, "2")],
       [(42, "1")], [(25, "3")], [(25, "1"), (25, "3")], [(35, "1")],
       [(35, "2")], [(36, "1")], [(47, "1.3")],
       [(47, "1"), (47, "1.1"), (47, "1.2"), (47, "1.3"), (47, "1.4")],
       [(47, "2")], [(47, "2"), (47, "1")]] := by rfl

-- 机关名称须实际指向登记身份或类别。
example :
    [zoneRefs.referent .council, zoneRefs.referent .commission,
     planRefs.referent .council, planRefs.referent .commission,
     implementerRefs.referent .department, implementerRefs.referent .local] =
    [some (.organization stateCouncilOrgId), some (.organization centralMilitaryCommissionOrgId),
     some (.organization stateCouncilOrgId), some (.organization centralMilitaryCommissionOrgId),
     some (.organizationType Constitution.StateCouncil.councilDepartmentType),
     some (.organizationType Constitution.LocalOrgans.localGovernmentType)] := by rfl

end CnLaw.Semantics.LandBorders.BorderManagement
