import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国人民检察院组织法》任免、员额与助理转任
2018年修订，2019-01-01施行。第37、38、39条分职务核查任免与撤换，
第41至43条区分员额管理、选任条件和实际任命。
https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml

一次只核同一职位的同一事项。主体、层级或材料一致性未确认时，不能认定程序完成。
否定只表示所查要件未齐，不推定任免无效。职务按所涉任免事项区分，允许一人兼具身份。
-/

namespace CnLaw.Semantics.Procuratorate.Personnel
open CnLaw CnLaw.Organization

/-- 检察长、副检察长、检察委员会委员、检察员。 -/
@[legal_model, legal_non_action] inductive Post where
  | chief | deputy | member | prosecutor
  deriving DecidableEq

@[legal_model] def nationalPosts : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 37 "1"
       "副检察长、检察委员会委员和检察员"
     methods := [.literal]
     conclusion := "这三职共同适用最高人民检察院检察长提请程序。"
     scopeNote := "只列全国人大常委会任免的职务。" }, [.deputy, .member, .prosecutor]⟩

@[legal_model] def nationalTerms : LegalModel.EnumerationMapping nationalPosts :=
  { entries := [("副检察长", [.deputy]), ("检察委员会委员", [.member]), ("检察员", [.prosecutor])] }

/-- 在所查层级，分别取证人大选举或罢免、本院检察长提请、同级常委会随后任免。
scope 核对该路径的机关、事项及记录一致性，不要求无关程序同时发生。 -/
@[legal_model] structure Record where
  scope : FactStatus
  congress : FactStatus
  proposal : FactStatus
  standingDecision : FactStatus

@[legal_model] def national : LegalModel (Option Post → Record → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 37 "1"
       "最高人民检察院检察长由全国人民代表大会选举和罢免，副检察长、检察委员会委员和检察员由检察长提请全国人民代表大会常务委员会任免。"
     methods := [.literal]
     conclusion := "按所任免的职务分流，检察长查全国人大，另三职查提请和全国人大常委会任免。"
     scopeNote := "限最高人民检察院。职务未核或不在四职内用 none。"
     externalFacts := ["最高检职务与全国层级机关、记录一致性及各程序事实。"] },
   fun post r => match post with
     | none => .undetermined
     | some p => if r.scope = .established then
         if p ∈ nationalPosts.expected then r.proposal.and r.standingDecision else r.congress
       else .undetermined⟩

theorem spp_personnel_routes (p : Post) (r : Record) (h : r.scope = .established) :
    national.expected (some p) r = .established ↔
      (p = .chief ∧ r.congress = .established) ∨
      (p ≠ .chief ∧ r.proposal = .established ∧ r.standingDecision = .established) := by
  cases p <;> simp [national, nationalPosts, h, FactStatus.and_eq_established_iff]

@[legal_model] def localPosts : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 38 "1"
       "副检察长、检察委员会委员和检察员"
     methods := [.literal]
     conclusion := "这三职由地方本院检察长提请本级人大常委会任免。"
     scopeNote := "分院另按第三款。" }, [.deputy, .member, .prosecutor]⟩

@[legal_model] def localTerms : LegalModel.EnumerationMapping localPosts :=
  { entries := [("副检察长", [.deputy]), ("检察委员会委员", [.member]), ("检察员", [.prosecutor])] }

/-- 针对本次地方人大选举或罢免，按报送、上一级检察长提请、该级常委会批准逐步查证。 -/
@[legal_model] structure Approval where
  reported : FactStatus
  superiorProposal : FactStatus
  superiorApproval : FactStatus

@[legal_model] def localProcedure : LegalModel (Option Post → Record → Approval → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 38 "1"
       "地方各级人民检察院检察长由本级人民代表大会选举和罢免，副检察长、检察委员会委员和检察员由检察长提请本级人民代表大会常务委员会任免。"
     supporting := [⟨.inEdition ⟨"cn_02_004", "2019-01-01"⟩ 38 "2"
       "地方各级人民检察院检察长的任免，须报上一级人民检察院检察长提请本级人民代表大会常务委员会批准。",
       .relatedProvision, "本级以提请的上一级检察长所在层级为准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "检察长还须逐步报批。另三职查本院提请与本级常委会任免。"
     scopeNote := "只查第一、二款通常路径。分院另查第三款。职务未核或范围外用 none。"
     externalFacts := ["通常地方院及相应机关、同一事项记录一致性、各步骤是否依序发生。"] },
   fun post r a => match post with
     | none => .undetermined
     | some p => if r.scope = .established then
         if p ∈ localPosts.expected then r.proposal.and r.standingDecision
         else r.congress.and (a.reported.and (a.superiorProposal.and a.superiorApproval))
       else .undetermined⟩

theorem local_chief_approval_chain (r : Record) (a : Approval) :
    localProcedure.expected (some .chief) r a = .established ↔
      r.scope = .established ∧ r.congress = .established ∧ a.reported = .established ∧
      a.superiorProposal = .established ∧ a.superiorApproval = .established := by
  by_cases h : r.scope = .established <;>
    simp [localProcedure, localPosts, h, FactStatus.and_eq_established_iff]

theorem local_chief_awaits_approval (p d : FactStatus) :
    localProcedure.expected (some .chief) ⟨.established, .established, p, d⟩
      ⟨.established, .established, .undetermined⟩ = .undetermined := rfl

theorem local_nonchief_proposal (p : Post) (hp : p ≠ .chief) (r : Record) (a : Approval) :
    localProcedure.expected (some p) r a = .established ↔
      r.scope = .established ∧ r.proposal = .established ∧ r.standingDecision = .established := by
  cases p <;> by_cases h : r.scope = .established <;>
    simp_all [localProcedure, localPosts, FactStatus.and_eq_established_iff]

@[legal_model] def branchPosts : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 38 "3"
       "检察长、副检察长、检察委员会委员和检察员"
     methods := [.literal]
     conclusion := "分院检察长也在提请任免之列。"
     scopeNote := "限省、自治区、直辖市人民检察院分院。" }, [.chief, .deputy, .member, .prosecutor]⟩

@[legal_model] def branchTerms : LegalModel.EnumerationMapping branchPosts :=
  { entries := [("检察长", [.chief]), ("副检察长", [.deputy]),
                ("检察委员会委员", [.member]), ("检察员", [.prosecutor])] }

@[legal_model] def branchProcedure :
    LegalModel (Option Post → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 38 "3"
       "省、自治区、直辖市人民检察院分院检察长、副检察长、检察委员会委员和检察员，由省、自治区、直辖市人民检察院检察长提请本级人民代表大会常务委员会任免。"
     methods := [.literal, .systematic]
     conclusion := "分院四职统一核省级院检察长提请和省级人大常委会任免。"
     scopeNote := "只核第三款明示步骤，不由分院名称推定属于派出机构。"
     externalFacts := ["分院和机关身份及记录一致性、职务、省级提请和随后任免。"] },
   fun post scope proposal decision => match post with
     | some p => if scope = .established ∧ p ∈ branchPosts.expected then proposal.and decision
       else .undetermined
     | none => .undetermined⟩

theorem provincial_branch_four_posts (p : Post) (s t d : FactStatus) :
    branchProcedure.expected (some p) s t d = .established ↔
      s = .established ∧ t = .established ∧ d = .established := by
  cases p <;> by_cases h : s = .established <;>
    simp [branchProcedure, branchPosts, h, FactStatus.and_eq_established_iff]

theorem procuratorate_unknown_post (r : Record) (a : Approval) (s t d : FactStatus) :
    national.expected none r = .undetermined ∧
    localProcedure.expected none r a = .undetermined ∧
    branchProcedure.expected none s t d = .undetermined := ⟨rfl, rfl, rfl⟩

@[legal_model] def replacementPosts : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 39 "2"
       "检察长、副检察长和检察委员会委员"
     methods := [.literal]
     conclusion := "撤换列举止于检察委员会委员。"
     scopeNote := "仅核所涉职务。" }, [.chief, .deputy, .member]⟩

@[legal_model] def replacementTerms : LegalModel.EnumerationMapping replacementPosts :=
  { entries := [("检察长", [.chief]), ("副检察长", [.deputy]), ("检察委员会委员", [.member])] }

@[legal_model] def replacement :
    LegalModel (Option Post → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 39 "2"
       "全国人民代表大会常务委员会和省、自治区、直辖市人民代表大会常务委员会根据本级人民检察院检察长的建议，可以撤换下级人民检察院检察长、副检察长和检察委员会委员。"
     methods := [.literal]
     conclusion := "全国或省级人大常委会查本级检察长建议、下级院关系与列明职务。"
     scopeNote := "只核该款授权，不认定必须撤换或其他任免途径被排除。"
     externalFacts := ["常委会层级及记录一致性、目标院是否下级、本级检察长是否建议、所涉职务。"] },
   fun post competent subordinate advice => match post with
     | none => .undetermined
     | some p => if competent = .established ∧ subordinate = .established then
         if p ∈ replacementPosts.expected then advice else .negated
       else .undetermined⟩

theorem procuratorate_replacement_limits (p : Post) (c s a : FactStatus) :
    replacement.expected (some p) c s a = .established ↔
      c = .established ∧ s = .established ∧ p ≠ .prosecutor ∧ a = .established := by
  cases p <;> by_cases h : c = .established ∧ s = .established <;>
    simp [replacement, replacementPosts, h] <;> grind

theorem replacement_missing_post (c s a : FactStatus) :
    replacement.expected none c s a = .undetermined := rfl

theorem prosecutor_appointment_not_replacement (g : FactStatus) (a : Approval) :
    localProcedure.expected (some .prosecutor) ⟨.established, g, .established, .established⟩ a =
      .established ∧
    replacement.expected (some .prosecutor) .established .established .established = .negated :=
  ⟨rfl, rfl⟩

/-- 两套员额管理材料独立核实。各自的范围字段核对院别、地域与材料一致性。 -/
@[legal_model] structure QuotaRecord where
  supremeScope : FactStatus
  consulted : FactStatus
  determined : FactStatus
  localScope : FactStatus
  provincialTotalControl : FactStatus
  dynamicManagement : FactStatus

@[legal_model] def quota : LegalModel (QuotaRecord → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 41 "2"
       "最高人民检察院检察官员额由最高人民检察院商有关部门确定。地方各级人民检察院检察官员额，在省、自治区、直辖市内实行总量控制、动态管理。"
     methods := [.literal]
     conclusion := "最高检查商有关部门和本院确定，地方查省域内总量控制与动态管理。"
     scopeNote := "两组材料分开核定。商不要求另获批准。不推算员额数。"
     externalFacts := ["两组各自适用范围及记录一致性、最高检协商和确定、地方省域总量控制与动态管理。"] },
   fun r =>
     (if r.supremeScope = .established then r.consulted.and r.determined else .undetermined,
      if r.localScope = .established then r.provincialTotalControl.and r.dynamicManagement
      else .undetermined)⟩

theorem procuratorate_quota_requirements (r : QuotaRecord) :
    ((quota.expected r).1 = .established ↔ r.supremeScope = .established ∧
      r.consulted = .established ∧ r.determined = .established) ∧
    ((quota.expected r).2 = .established ↔ r.localScope = .established ∧
      r.provincialTotalControl = .established ∧ r.dynamicManagement = .established) := by
  constructor
  · by_cases h : r.supremeScope = .established <;> simp [quota, h, FactStatus.and_eq_established_iff]
  · by_cases h : r.localScope = .established <;> simp [quota, h, FactStatus.and_eq_established_iff]

theorem local_quota_dynamic_pending (s c d : FactStatus) :
    (quota.expected ⟨s, c, d, .established, .established, .undetermined⟩).2 = .undetermined ∧
    (quota.expected ⟨s, c, d, .established, .established, .negated⟩).2 = .negated := ⟨rfl, rfl⟩

/-- 资格与初任审核程序分别输出。审核事实指法定委员会已审核，不附加评分线。 -/
@[legal_model] def selection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 42 "1"
       "检察官从取得法律职业资格并且具备法律规定的其他条件的人员中选任。初任检察官应当由检察官遴选委员会进行专业能力审核。"
     methods := [.literal]
     conclusion := "任职条件须同时具备。非初任或已经法定审核，才可确认初任审核要求没有欠缺。"
     scopeNote := "只查前两句，不推断择优遴选或任职结果。"
     externalFacts := ["法律职业资格、其他法定条件、初任身份、法定委员会专业能力审核。"] },
   fun qualified other first reviewed => (qualified.and other, first.not.or reviewed)⟩

theorem prosecutor_selection_checks (q o f r : FactStatus) :
    ((selection.expected q o f r).1 = .established ↔ q = .established ∧ o = .established) ∧
    ((selection.expected q o f r).2 = .established ↔ f = .negated ∨ r = .established) := by
  refine ⟨FactStatus.and_eq_established_iff _ _, ?_⟩
  change f.not.or r = .established ↔ _
  cases f <;> cases r <;> decide

theorem prosecutor_first_review_boundary (q o : FactStatus) :
    (selection.expected q o .established .negated).2 = .negated ∧
    (selection.expected q o .undetermined .negated).2 = .undetermined ∧
    (selection.expected q o .negated .negated).2 = .established := ⟨rfl, rfl, rfl⟩

/-- 助理转任先核任职条件和遴选，再查按程序任命的事实。 -/
@[legal_model] def assistant :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_004", "2019-01-01"⟩ 43 "2"
       "符合检察官任职条件的检察官助理，经遴选后可以按照检察官任免程序任命为检察官。"
     supporting := [⟨.inEdition ⟨"cn_02_004", "2019-01-01"⟩ 42 "1"
       "检察官从取得法律职业资格并且具备法律规定的其他条件的人员中选任。",
       .relatedProvision, "拆分法律职业资格及其他法定条件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "资格和遴选齐备才符合本款可依程序任命的前提。另核其后是否依程序任命。"
     scopeNote := "第二项只查整条路径的完成，不判任命效力。初任审核另查。"
     externalFacts := ["助理身份与同一事项材料一致性、法律职业资格、其他条件、遴选、其后依程序任命。"] },
   fun scope q o selected appointed =>
     if scope = .established then
       let eligible := (selection.expected q o .undetermined .undetermined).1.and selected
       (eligible, eligible.and appointed)
     else (.undetermined, .undetermined)⟩

theorem assistant_selection_before_appointment (s q o l a : FactStatus) :
    (assistant.expected s q o l a).2 = .established ↔
      s = .established ∧ ((q = .established ∧ o = .established) ∧ l = .established) ∧
      a = .established := by
  by_cases h : s = .established <;> simp [assistant, selection, h, FactStatus.and_eq_established_iff]

theorem selected_assistant_not_automatically_appointed (a : FactStatus) :
    assistant.expected .established .established .established .established a =
      (.established, a) := by cases a <;> rfl

theorem assistant_scope_unresolved (s q o l a : FactStatus) (h : s ≠ .established) :
    assistant.expected s q o l a = (.undetermined, .undetermined) := by simp [assistant, h]

/-- 任命记录如何变化，都不影响任职条件和遴选的核查结果。 -/
theorem assistant_eligibility_eq (s q o l a : FactStatus) (h : s = .established) :
    (assistant.expected s q o l a).1 = (q.and o).and l := by
  subst s
  rfl

theorem assistant_completion_eq (s q o l a : FactStatus) (h : s = .established) :
    (assistant.expected s q o l a).2 = ((q.and o).and l).and a := by
  subst s
  rfl

-- 若首项漏查遴选，下列两例都会误报肯定，即使次项仍正确。
example (a : FactStatus) :
    (assistant.expected .established .established .established .negated a).1 = .negated := rfl

example (a : FactStatus) :
    (assistant.expected .established .established .established .undetermined a).1 =
      .undetermined := rfl

theorem spp_personnel_scope_unresolved (post : Option Post) (r : Record)
    (h : r.scope ≠ .established) : national.expected post r = .undetermined := by
  cases post <;> simp [national, h]

-- 层级未明时，若径取人大选举记录，就会误报检察长选举程序已完成。
example : national.expected (some .chief)
    ⟨.undetermined, .established, .negated, .negated⟩ = .undetermined := rfl

-- 固定全部主引及辅引位置，防止相邻款误引而计算不变。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [nationalPosts.reading, national.reading, localPosts.reading, localProcedure.reading,
     branchPosts.reading, branchProcedure.reading, replacementPosts.reading, replacement.reading,
     quota.reading, selection.reading, assistant.reading].map
       (fun r => (loc r.source, r.supporting.map (fun e => loc e.source))) =
      [((37,"1"), []), ((37,"1"), []), ((38,"1"), []), ((38,"1"), [(38,"2")]),
       ((38,"3"), []), ((38,"3"), []), ((39,"2"), []), ((39,"2"), []),
       ((41,"2"), []), ((42,"1"), []), ((43,"2"), [(42,"1")])] := rfl

end CnLaw.Semantics.Procuratorate.Personnel
