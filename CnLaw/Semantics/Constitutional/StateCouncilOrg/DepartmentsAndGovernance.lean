import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitutional.StateCouncilOrg.OrganizationAndMeetings

/-!
# 形式化范围：《中华人民共和国国务院组织法》（2024 年 3 月 11 日修订通过并公布施行）第 11—13、15—20 条

本模块承接同专题 `OrganizationAndMeetings.lean`（第 1—10 条）与既有 `Organization/Authority.lean`（第 14 条部门规章与行政措施），补齐《中华人民共和国国务院组织法》（`cn_02_007`）剩余全部 **9 条**（第 11、12、13、15、16、17、18、19、20 条）的条号登记（具体范围与外部事实边界见各条文 `scopeNote` 与 `externalFacts`）。

## 阅读导航
1. **组成部门设立撤销合并（第 11 条）**：总理提出 → 全国人大（在会期间）或全国人大常委会（闭会期间）决定 → 由全国人大或常委会公布之三步法定程序。
2. **组成部门领导职数精确算术、首长负责制与国务院任免（第 12 条）**：
   - 第 1 款：部长/主任/行长/审计长严格 `= 1` 人，副职 `2 ≤ deputies ≤ 4` 人；委员会可设委员 `5 ≤ members ≤ 10` 人（非委员会不得依本款设委员），全称证明总职数区间（非委员会或无委员之委员会 `3..5`，设委员之委员会 `8..15`）及所有边界点否定。
   - 第 2 款：组成部门实行首长负责制（领导工作、召集主持部/委/行/署务会议讨论决定重大问题、签署重要请示报告与命令指示）及副职协助职责。
   - 第 3 款：国务院任免五类副职（国务院副秘书长、各部副部长、各委员会副主任、中国人民银行副行长、副审计长）。
3. **直属机构与办事机构设立及职数对照（第 13 条）**：国务院按需依优化协同高效精简原则及规定程序设立，每机构设负责人 `2 ≤ heads ≤ 5` 人由国务院任免；全称证明第 13 条允许 2 人负责人而第 12 条组成部门正副职合计至少 3 人的精确算术差异。
4. **统一领导地方各级行政机关、行政决策与行政监督（第 15—17 条）**：统一领导范围限定于地方各级国家行政机关（排除人大、法院、检察院、监察机关）；科学/民主/依法决策全链；行政监督四项核心机制与政务公开。
5. **组成人员行为规范、部门协调配合与公布日施行（第 18—20 条）**：第 18 条组成人员七项廉政纪律规范；第 19 条三类机构四项协同要求；第 20 条公历 `Ymd` 精确施行边界（`2024-03-11` 公布即施行，非法公历日期 fail-closed 返回 `none`）。

## 共用计算口径与模型边界
- 复用 `OrganizationAndMeetings.lean` 中全仓唯一的 `stateCouncilOrgFamily`（`cn_02_007`），不重复声明第二个版别家族，亦不跨文件复用裸 `@[legal_source]`。
- 全部事实状态使用强三值 `FactStatus`，日期核验使用 `CnLaw.TimePeriod.Ymd`，全部条文引文逐字核对 `lexifina/china-law@8cfb75cf`。
-/

namespace CnLaw.Semantics.Constitutional.StateCouncilOrg

open CnLaw CnLaw.Edition CnLaw.LegalModel CnLaw.Organization CnLaw.TimePeriod
open CnLaw.Semantics.Shared.ActionVocabulary

/-! ## 一、组成部门设立、撤销与合并程序（第 11 条） -/

/-- 第 11 条明列的组成部门调整三类动作。 -/
@[legal_model, legal_action] inductive DeptChangeAction where
  | establish
  | abolish
  | merge
  deriving DecidableEq, Repr

@[legal_model] def art11DeptChangeActions : LegalModel (List DeptChangeAction) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 11 "1"
      "国务院组成部门的设立、撤销或者合并，经总理提出，由全国人民代表大会决定；在全国人民代表大会闭会期间，由全国人民代表大会常务委员会决定。国务院组成部门确定或者调整后，由全国人民代表大会或者全国人民代表大会常务委员会公布。")
    "第 11 条涵盖国务院组成部门的设立、撤销与合并三类变动。"
    "仅适用于国务院组成部门，不适用于第 13 条由国务院自行按程序设立的直属机构和办事机构。"
    [.establish, .abolish, .merge]

@[legal_model] def art11DeptChangeActionsMapping : EnumerationMapping art11DeptChangeActions :=
  art11DeptChangeActions.mapAtoms
    [("设立", .establish),
     ("撤销", .abolish),
     ("合并", .merge)]

/-- 第 11 条明列的组成部门调整三阶段程序环节（对应第 11 条各分句）。 -/
@[legal_model, legal_non_action] inductive DeptChangeProcedureStage where
  | premierProposalAndNpcDecision
  | recessNpcscDecision
  | postAdjustmentAnnouncement
  deriving DecidableEq, Repr

@[legal_model] def art11ProcedureStages : LegalModel (List DeptChangeProcedureStage) :=
  art11DeptChangeActions.withExpected
    [.premierProposalAndNpcDecision, .recessNpcscDecision, .postAdjustmentAnnouncement]
    "第 11 条依次规定总理提出由全国人大决定、闭会期间由全国人大常委会决定、确定或调整后由全国人大或常委会公布三项程序环节。"

@[legal_model] def art11ProcedureStagesMapping : EnumerationMapping art11ProcedureStages :=
  art11ProcedureStages.mapAtoms
    [("经总理提出，由全国人民代表大会决定", .premierProposalAndNpcDecision),
     ("在全国人民代表大会闭会期间，由全国人民代表大会常务委员会决定", .recessNpcscDecision),
     ("国务院组成部门确定或者调整后，由全国人民代表大会或者全国人民代表大会常务委员会公布", .postAdjustmentAnnouncement)]

@[legal_model] def deptChangeActionConcepts : LegalModel (DeptChangeAction → List Action) :=
  art11DeptChangeActions.withExpected
    (fun
      | .establish => [.establish]
      | .abolish => [.revoke]
      | .merge => [.change])
    "将组成部门设立、撤销、合并映射到共享抽象动作词汇。"

/-- 第 11 条三阶段核验输出：总理提出、当期权力机关决定、以及确定调整后法定公布。 -/
@[legal_model] structure Art11DeptChangeCheck where
  decisionChainValid : FactStatus
  announcementValid : FactStatus
  fullProcedureValid : FactStatus
  deriving DecidableEq, Repr

/-- 第 11 条核心程序：
1. 必须经总理提出（`proposer = some .premier`）；
2. 全国人大在会期间由全国人大决定，闭会期间由全国人大常委会决定；
3. 确定或者调整后，须实际予以公布（`promulgatedAfterDecision`）且由全国人大或者全国人大常委会公布（`announcer`）：
   显式区分决定后已由法定机关公布（`.established`）、已查明未公布（`.negated`）与证据未查明（`.undetermined`）。 -/
@[legal_model] def evalArt11DeptChange
    (action : DeptChangeAction)
    (proposer : Option MemberRole)
    (sessionState : Option NpcSessionState)
    (decider : Option PowerOrgan)
    (promulgatedAfterDecision : FactStatus)
    (announcer : Option PowerOrgan) : Art11DeptChangeCheck :=
  let actionCovered : FactStatus := match action with
    | .establish | .abolish | .merge => .established
  let proposerOk : FactStatus := match proposer with
    | some .premier => .established
    | some _ => .negated
    | none => .undetermined
  let deciderOk : FactStatus := match sessionState, decider with
    | some .inSession, some .npc => .established
    | some .inSession, some .npcsc => .negated
    | some .inRecess, some .npcsc => .established
    | some .inRecess, some .npc => .negated
    | none, _ => .undetermined
    | _, none => .undetermined
  let announcerOk : FactStatus := match announcer with
    | some .npc | some .npcsc => .established
    | none => .undetermined
  let announceOk : FactStatus := FactStatus.and promulgatedAfterDecision announcerOk
  let decChain := FactStatus.all [actionCovered, proposerOk, deciderOk]
  { decisionChainValid := decChain
    announcementValid := announceOk
    fullProcedureValid := FactStatus.and decChain announceOk }

@[legal_model] def art11DeptChangeBinding :
    LegalModel (DeptChangeAction → Option MemberRole → Option NpcSessionState → Option PowerOrgan → FactStatus → Option PowerOrgan → Art11DeptChangeCheck) :=
  art11DeptChangeActions.withExpected evalArt11DeptChange
    "国务院组成部门设立、撤销或合并须经总理提出、当期有权的全国人大或常委会决定，并在确定调整后由全国人大或常委会公布（区分已公布、已查明未公布、未查明三态）。"

/-- 第 11 条全输出全称定理：对全部三种变动类型，完整刻画决策链、公布链（含已查明未公布之否定条件）与全流程的三态充要条件，并保留合法决定链下已公布/未公布/未查明三态区分。 -/
theorem art11_dept_change_full_iff
    (act : DeptChangeAction) (prop : Option MemberRole)
    (st : Option NpcSessionState) (dec : Option PowerOrgan)
    (prom : FactStatus) (ann : Option PowerOrgan) :
    ((evalArt11DeptChange act prop st dec prom ann).decisionChainValid = .established ↔
        prop = some .premier ∧
        ((st = some .inSession ∧ dec = some .npc) ∨ (st = some .inRecess ∧ dec = some .npcsc))) ∧
    ((evalArt11DeptChange act prop st dec prom ann).decisionChainValid = .negated ↔
        (∃ r, prop = some r ∧ r ≠ .premier) ∨
        (st = some .inSession ∧ dec = some .npcsc) ∨
        (st = some .inRecess ∧ dec = some .npc)) ∧
    ((evalArt11DeptChange act prop st dec prom ann).announcementValid = .established ↔
        prom = .established ∧ ann.isSome) ∧
    ((evalArt11DeptChange act prop st dec prom ann).announcementValid = .negated ↔
        prom = .negated) ∧
    ((evalArt11DeptChange act prop st dec prom ann).fullProcedureValid = .established ↔
        prop = some .premier ∧
        ((st = some .inSession ∧ dec = some .npc) ∨ (st = some .inRecess ∧ dec = some .npcsc)) ∧
        prom = .established ∧ ann.isSome) ∧
    ((evalArt11DeptChange act prop st dec prom ann).fullProcedureValid = .negated ↔
        (∃ r, prop = some r ∧ r ≠ .premier) ∨
        (st = some .inSession ∧ dec = some .npcsc) ∨
        (st = some .inRecess ∧ dec = some .npc) ∨
        prom = .negated) ∧
    (evalArt11DeptChange act (some .premier) (some .inSession) (some .npc) .established (some .npc) =
      ⟨.established, .established, .established⟩) ∧
    (evalArt11DeptChange act (some .premier) (some .inSession) (some .npc) .negated none =
      ⟨.established, .negated, .negated⟩) ∧
    (evalArt11DeptChange act (some .premier) (some .inSession) (some .npc) .undetermined none =
      ⟨.established, .undetermined, .undetermined⟩) := by
  have hact : (match act with | .establish | .abolish | .merge => FactStatus.established) = .established := by
    cases act <;> rfl
  have hdecEst : ∀ (p : Option MemberRole) (s : Option NpcSessionState) (d : Option PowerOrgan),
      (evalArt11DeptChange act p s d prom ann).decisionChainValid = .established ↔
        p = some .premier ∧ ((s = some .inSession ∧ d = some .npc) ∨ (s = some .inRecess ∧ d = some .npcsc)) := by
    intro p s d
    dsimp only [evalArt11DeptChange]; rw [hact]
    cases p with
    | none =>
      cases s with
      | none => cases d with | none => decide | some dd => cases dd <;> decide
      | some ss => cases ss <;> (cases d with | none => decide | some dd => cases dd <;> decide)
    | some r =>
      cases r <;>
        (cases s with
         | none => cases d with | none => decide | some dd => cases dd <;> decide
         | some ss => cases ss <;> (cases d with | none => decide | some dd => cases dd <;> decide))
  have hdecNeg : ∀ (p : Option MemberRole) (s : Option NpcSessionState) (d : Option PowerOrgan),
      (evalArt11DeptChange act p s d prom ann).decisionChainValid = .negated ↔
        (∃ r, p = some r ∧ r ≠ .premier) ∨ (s = some .inSession ∧ d = some .npcsc) ∨ (s = some .inRecess ∧ d = some .npc) := by
    intro p s d
    dsimp only [evalArt11DeptChange]; rw [hact]
    cases p with
    | none =>
      cases s with
      | none => cases d with | none => decide | some dd => cases dd <;> decide
      | some ss => cases ss <;> (cases d with | none => decide | some dd => cases dd <;> decide)
    | some r =>
      cases r <;>
        (cases s with
         | none => cases d with | none => decide | some dd => cases dd <;> decide
         | some ss => cases ss <;> (cases d with | none => decide | some dd => cases dd <;> decide))
  have hannEst : (evalArt11DeptChange act prop st dec prom ann).announcementValid = .established ↔
      prom = .established ∧ ann.isSome := by
    dsimp only [evalArt11DeptChange]
    cases prom <;> cases ann with | none => decide | some a => cases a <;> decide
  have hannNeg : (evalArt11DeptChange act prop st dec prom ann).announcementValid = .negated ↔
      prom = .negated := by
    dsimp only [evalArt11DeptChange]
    cases prom <;> cases ann with | none => decide | some a => cases a <;> decide
  have handNeg : ∀ a b : FactStatus, FactStatus.and a b = .negated ↔ a = .negated ∨ b = .negated := by
    intro a b; cases a <;> cases b <;> decide
  refine ⟨hdecEst prop st dec, hdecNeg prop st dec, hannEst, hannNeg, ?_, ?_, ?_, ?_, ?_⟩
  · change FactStatus.and (evalArt11DeptChange act prop st dec prom ann).decisionChainValid
      (evalArt11DeptChange act prop st dec prom ann).announcementValid = .established ↔ _
    rw [FactStatus.and_eq_established_iff, hdecEst, hannEst, and_assoc]
  · change FactStatus.and (evalArt11DeptChange act prop st dec prom ann).decisionChainValid
      (evalArt11DeptChange act prop st dec prom ann).announcementValid = .negated ↔ _
    rw [handNeg, hdecNeg, hannNeg, or_assoc, or_assoc]
  · cases act <;> decide
  · cases act <;> decide
  · cases act <;> decide

/-! ## 二、组成部门职数算术、首长负责制与国务院任免（第 12 条） -/

/-- 第 12 条所涉四类国务院组成部门形态。 -/
@[legal_model, legal_non_action] inductive ConstituentDeptKind where
  | ministry
  | commission
  | centralBank
  | auditOffice
  deriving DecidableEq, Repr

@[legal_model] def art12DeptKinds : LegalModel (List ConstituentDeptKind) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 12 "1"
      "国务院组成部门设部长（主任、行长、审计长）一人，副部长（副主任、副行长、副审计长）二至四人；委员会可以设委员五至十人。")
    "第 12 条第 1 款覆盖部、委员会、中国人民银行与审计署四类组成部门；仅委员会可依法增设委员五至十人。"
    "职数区间为法定精确整数边界，不以近似值替代。"
    [.ministry, .commission, .centralBank, .auditOffice]

@[legal_model] def art12DeptKindsMapping : EnumerationMapping art12DeptKinds :=
  art12DeptKinds.mapAtoms
    [("部长", .ministry),
     ("主任", .commission),
     ("行长", .centralBank),
     ("审计长", .auditOffice)]

/-- 第 12 条第 1 款职数配置合规核验：
- 正职（部长/主任/行长/审计长）：严格 `heads = 1`；
- 副职（副部长/副主任/副行长/副审计长）：`2 ≤ deputies ≤ 4`；
- 委员：仅 `commission` 允许选设（`0` 表示未设，或 `5 ≤ committeeMembers ≤ 10`）；
  非委员会不得依本款设委员（须 `committeeMembers = 0`）。 -/
@[legal_model] def validArt12Staffing
    (kind : ConstituentDeptKind) (heads deputies committeeMembers : Nat) : Bool :=
  decide (heads = 1) &&
  decide (2 ≤ deputies ∧ deputies ≤ 4) &&
  match kind with
  | .commission => decide (committeeMembers = 0 ∨ (5 ≤ committeeMembers ∧ committeeMembers ≤ 10))
  | .ministry | .centralBank | .auditOffice => decide (committeeMembers = 0)

@[legal_model] def art12p1StaffingBinding :
    LegalModel (ConstituentDeptKind → Nat → Nat → Nat → Bool) :=
  art12DeptKinds.withExpected validArt12Staffing
    "组成部门正职严格为 1 人、副职 2 至 4 人；委员会可不设委员或设 5 至 10 人，非委员会不得设委员。"

/-- 第 12 条第 1 款全称定理：精确职数合法充要条件。 -/
theorem art12p1_staffing_valid_iff (k : ConstituentDeptKind) (h d m : Nat) :
    validArt12Staffing k h d m = true ↔
      h = 1 ∧ 2 ≤ d ∧ d ≤ 4 ∧
      ((k = .commission ∧ (m = 0 ∨ (5 ≤ m ∧ m ≤ 10))) ∨
       (k ≠ .commission ∧ m = 0)) := by
  cases k <;> simp [validArt12Staffing] <;> omega

/-- 第 12 条第 1 款全称总职数上/下界定理：
1. 未设委员（含全部非委员会与不设委员之委员会）时，正副职总数严格落在 `[3, 5]`；
2. 委员会设委员（`m > 0`）时，总领导成员数严格落在 `[8, 15]`。 -/
theorem art12p1_total_headcount_bounds (k : ConstituentDeptKind) (h d m : Nat)
    (hv : validArt12Staffing k h d m = true) :
    (m = 0 → 3 ≤ h + d + m ∧ h + d + m ≤ 5) ∧
    (0 < m → k = .commission ∧ 8 ≤ h + d + m ∧ h + d + m ≤ 15) := by
  rw [art12p1_staffing_valid_iff] at hv
  rcases hv with ⟨hh, hd1, hd2, hm⟩
  constructor
  · intro hm0; omega
  · intro hmpos
    rcases hm with ⟨hk, hm0 | ⟨hm5, hm10⟩⟩ | ⟨_, hm0⟩
    · omega
    · exact ⟨hk, by omega, by omega⟩
    · omega

/-- 第 12 条第 1 款临界边界否定定理：正职 `0/2`、副职 `1/5`、委员 `4/11` 及非委员会设委员均非法。 -/
theorem art12p1_boundary_rejections (k : ConstituentDeptKind) :
    validArt12Staffing k 0 2 0 = false ∧
    validArt12Staffing k 2 2 0 = false ∧
    validArt12Staffing k 1 1 0 = false ∧
    validArt12Staffing k 1 5 0 = false ∧
    validArt12Staffing .commission 1 2 4 = false ∧
    validArt12Staffing .commission 1 2 11 = false ∧
    validArt12Staffing .ministry 1 2 5 = false ∧
    validArt12Staffing .centralBank 1 2 5 = false ∧
    validArt12Staffing .auditOffice 1 2 5 = false := by
  cases k <;> decide

/-- 第 12 条第 2 款：组成部门首长负责制与副职协助核验。 -/
@[legal_model] structure Art12p2DeptGovernance where
  headLeadsAndChairsMeeting : FactStatus
  headSignsMajorDocs : FactStatus
  deputyAssistsHead : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt12p2DeptGovernance
    (isDeptHead chairsDeptMeeting signsRequestsAndOrders isDeputy assistsHead : FactStatus) :
    Art12p2DeptGovernance :=
  { headLeadsAndChairsMeeting := FactStatus.and isDeptHead chairsDeptMeeting
    headSignsMajorDocs := FactStatus.and isDeptHead signsRequestsAndOrders
    deputyAssistsHead := FactStatus.and isDeputy assistsHead }

@[legal_model] def art12p2Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Art12p2DeptGovernance) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 12 "2"
      "国务院组成部门实行部长（主任、行长、审计长）负责制。部长（主任、行长、审计长）领导本部门的工作，召集和主持部务（委务、行务、署务）会议，讨论决定本部门工作的重大问题；签署上报国务院的重要请示、报告和发布的命令、指示。副部长（副主任、副行长、副审计长）协助部长（主任、行长、审计长）工作。")
    "第 12 条第 2 款确立组成部门首长负责制，由首长领导工作、召集主持部（委、行、署）务会议并签署重要请示报告与命令指示，副职协助首长工作。"
    "副职协助权不替代首长召集主持部门会议与签署法定文书之权责。"
    evalArt12p2DeptGovernance
    (externalFacts := ["主体是否为本部门正职或副职、实际召集主持及签署行为事实。"])

/-- 第 12 条第 2 款全输出全称定理。 -/
theorem art12p2_dept_governance_full_iff (ih cm sg idp ah : FactStatus) :
    ((evalArt12p2DeptGovernance ih cm sg idp ah).headLeadsAndChairsMeeting = .established ↔
        ih = .established ∧ cm = .established) ∧
    ((evalArt12p2DeptGovernance ih cm sg idp ah).headLeadsAndChairsMeeting = .negated ↔
        ih = .negated ∨ cm = .negated) ∧
    ((evalArt12p2DeptGovernance ih cm sg idp ah).headSignsMajorDocs = .established ↔
        ih = .established ∧ sg = .established) ∧
    ((evalArt12p2DeptGovernance ih cm sg idp ah).headSignsMajorDocs = .negated ↔
        ih = .negated ∨ sg = .negated) ∧
    ((evalArt12p2DeptGovernance ih cm sg idp ah).deputyAssistsHead = .established ↔
        idp = .established ∧ ah = .established) ∧
    ((evalArt12p2DeptGovernance ih cm sg idp ah).deputyAssistsHead = .negated ↔
        idp = .negated ∨ ah = .negated) := by
  cases ih <;> cases cm <;> cases sg <;> cases idp <;> cases ah <;> decide

/-- 第 12 条第 3 款明列的由国务院任免的五类副职职务。 -/
@[legal_model, legal_non_action] inductive StateCouncilAppointedDeputy where
  | deputySecretaryGeneral
  | viceMinister
  | viceCommissionDirector
  | deputyPbocGovernor
  | deputyAuditorGeneral
  deriving DecidableEq, Repr

@[legal_model] def art12p3AppointedDeputies : LegalModel (List StateCouncilAppointedDeputy) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 12 "3"
      "国务院副秘书长、各部副部长、各委员会副主任、中国人民银行副行长、副审计长由国务院任免。")
    "第 12 条第 3 款明列五类副职由国务院任免。"
    "仅覆盖本款明列五类副职之国务院任免主体要件；各部部长、各委员会主任、审计长、秘书长正职依《宪法》第 80、86 条由全国人大或常委会决定、国家主席任免，中国人民银行行长正职则直接依《中华人民共和国中国人民银行法》（2003 年修正，2004-02-01 施行）第 10 条由总理提名、全国人大或常委会决定、国家主席任免。另《中国人民银行法》第 10 条将副行长写作由国务院总理任免，而本款写作由国务院任免且本法第 9 条另设总理签署规则，本函数仅核定国务院机关任免行为本身，不自动推出总理签署事实，亦不单凭措辞差异断定两法冲突（存在机关行为与总理负责/签署协调并存之解释，留交法学复核）。"
    [.deputySecretaryGeneral, .viceMinister, .viceCommissionDirector,
     .deputyPbocGovernor, .deputyAuditorGeneral]

@[legal_model] def art12p3AppointedDeputiesMapping : EnumerationMapping art12p3AppointedDeputies :=
  art12p3AppointedDeputies.mapAtoms
    [("国务院副秘书长", .deputySecretaryGeneral),
     ("各部副部长", .viceMinister),
     ("各委员会副主任", .viceCommissionDirector),
     ("中国人民银行副行长", .deputyPbocGovernor),
     ("副审计长", .deputyAuditorGeneral)]

/-- 第 12 条第 3 款：任免主体须为国务院。 -/
@[legal_model] def validArt12p3Appointment
    (post : StateCouncilAppointedDeputy) (isStateCouncilActing : FactStatus) : FactStatus :=
  match post with
  | .deputySecretaryGeneral | .viceMinister | .viceCommissionDirector
  | .deputyPbocGovernor | .deputyAuditorGeneral => isStateCouncilActing

@[legal_model] def art12p3AppointmentBinding :
    LegalModel (StateCouncilAppointedDeputy → FactStatus → FactStatus) :=
  art12p3AppointedDeputies.withExpected validArt12p3Appointment
    "第 12 条第 3 款所列五类副职的任免主体须为国务院。"

/-- 第 12 条第 3 款全称定理。 -/
theorem art12p3_appointment_iff (p : StateCouncilAppointedDeputy) (sc : FactStatus) :
    (validArt12p3Appointment p sc = .established ↔ sc = .established) ∧
    (validArt12p3Appointment p sc = .negated ↔ sc = .negated) := by
  cases p <;> cases sc <;> decide

/-! ## 三、直属机构与办事机构设立及职数对照（第 13 条） -/

/-- 第 13 条明列的两类国务院非组成机构（直属机构与办事机构）。 -/
@[legal_model, legal_non_action] inductive SpecialAgencyKind where
  | directlyAffiliatedAgency
  | workingOffice
  deriving DecidableEq, Repr

@[legal_model] def art13SpecialAgencies : LegalModel (List SpecialAgencyKind) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 13 "1"
      "国务院可以根据工作需要和优化协同高效精简的原则，按照规定程序设立若干直属机构主管各项专门业务，设立若干办事机构协助总理办理专门事项。每个机构设负责人二至五人，由国务院任免。")
    "第 13 条规定国务院按需依规定程序设立直属机构（主管专门业务）与办事机构（协助总理办理专门事项），每机构设负责人二至五人由国务院任免。"
    "区别于第 11 条组成部门须经全国人大或常委会决定，且第 13 条负责人区间为 2 至 5 人。"
    [.directlyAffiliatedAgency, .workingOffice]

@[legal_model] def art13SpecialAgenciesMapping : EnumerationMapping art13SpecialAgencies :=
  art13SpecialAgencies.mapAtoms
    [("直属机构", .directlyAffiliatedAgency),
     ("办事机构", .workingOffice)]

/-- 第 13 条末句明列的直属机构与办事机构负责人设置与任免条款要素。 -/
@[legal_model, legal_non_action] inductive SpecialAgencyLeadershipClause where
  | twoToFiveHeadsPerAgency
  | appointedAndRemovedByStateCouncil
  deriving DecidableEq, Repr

@[legal_model] def art13LeadershipClauses : LegalModel (List SpecialAgencyLeadershipClause) :=
  art13SpecialAgencies.withExpected
    [.twoToFiveHeadsPerAgency, .appointedAndRemovedByStateCouncil]
    "第 13 条末句规定每个直属机构与办事机构设负责人二至五人，由国务院任免。"

@[legal_model] def art13LeadershipClausesMapping : EnumerationMapping art13LeadershipClauses :=
  art13LeadershipClauses.mapAtoms
    [("每个机构设负责人二至五人", .twoToFiveHeadsPerAgency),
     ("由国务院任免", .appointedAndRemovedByStateCouncil)]

/-- 第 13 条全要件核验输出：设立合法性、负责人职数（2–5 人）及国务院任免权。 -/
@[legal_model] structure Art13AgencyCheck where
  establishmentValid : FactStatus
  headCountValid : Bool
  appointmentValid : FactStatus
  allCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt13Agency
    (kind : SpecialAgencyKind)
    (workNeedAndPrinciples prescribedProcedure appointedByStateCouncil : FactStatus)
    (headCount : Nat) : Art13AgencyCheck :=
  let kindOk : FactStatus := match kind with
    | .directlyAffiliatedAgency | .workingOffice => .established
  let est := FactStatus.all [kindOk, workNeedAndPrinciples, prescribedProcedure]
  let cntOk := decide (2 ≤ headCount ∧ headCount ≤ 5)
  let allOk := FactStatus.all [est, FactStatus.ofBool cntOk, appointedByStateCouncil]
  { establishmentValid := est
    headCountValid := cntOk
    appointmentValid := appointedByStateCouncil
    allCompliant := allOk }

@[legal_model] def art13AgencyBinding :
    LegalModel (SpecialAgencyKind → FactStatus → FactStatus → FactStatus → Nat → Art13AgencyCheck) :=
  art13SpecialAgencies.withExpected evalArt13Agency
    "直属机构与办事机构须符合工作需要与优化协同高效精简原则、遵循规定程序、每机构设负责人 2 至 5 人并由国务院任免。"

/-- 第 13 条全输出全称定理。 -/
theorem art13_agency_full_iff (k : SpecialAgencyKind) (wp pp ap : FactStatus) (n : Nat) :
    ((evalArt13Agency k wp pp ap n).establishmentValid = .established ↔
        wp = .established ∧ pp = .established) ∧
    ((evalArt13Agency k wp pp ap n).establishmentValid = .negated ↔
        wp = .negated ∨ pp = .negated) ∧
    ((evalArt13Agency k wp pp ap n).headCountValid = true ↔ 2 ≤ n ∧ n ≤ 5) ∧
    ((evalArt13Agency k wp pp ap n).appointmentValid = .established ↔ ap = .established) ∧
    ((evalArt13Agency k wp pp ap n).appointmentValid = .negated ↔ ap = .negated) ∧
    ((evalArt13Agency k wp pp ap n).allCompliant = .established ↔
        wp = .established ∧ pp = .established ∧ ap = .established ∧ 2 ≤ n ∧ n ≤ 5) ∧
    ((evalArt13Agency k wp pp ap n).allCompliant = .negated ↔
        wp = .negated ∨ pp = .negated ∨ ap = .negated ∨ ¬ (2 ≤ n ∧ n ≤ 5)) := by
  by_cases hn : 2 ≤ n ∧ n ≤ 5
  · cases k <;> cases wp <;> cases pp <;> cases ap <;>
      simp [evalArt13Agency, hn, FactStatus.and, FactStatus.all, FactStatus.ofBool]
  · cases k <;> cases wp <;> cases pp <;> cases ap <;>
      simp [evalArt13Agency, hn, FactStatus.and, FactStatus.all, FactStatus.ofBool]

/-- 跨条精确算术对照（第 12 条 vs 第 13 条）：
直属机构/办事机构允许设 2 名负责人，而任何国务院组成部门的正副职总数均严格 ≥ 3（1 正 + 至少 2 副）。 -/
theorem art12_vs_art13_minimum_leadership_contrast (k : ConstituentDeptKind) (h d m : Nat) :
    (evalArt13Agency .directlyAffiliatedAgency .established .established .established 2).allCompliant = .established ∧
    (evalArt13Agency .directlyAffiliatedAgency .established .established .established 1).allCompliant = .negated ∧
    (evalArt13Agency .directlyAffiliatedAgency .established .established .established 6).allCompliant = .negated ∧
    (validArt12Staffing k h d m = true → 3 ≤ h + d + m) := by
  refine ⟨by decide, by decide, by decide, ?_⟩
  intro hv
  rw [art12p1_staffing_valid_iff] at hv
  omega

/-! ## 四、统一领导地方行政机关、行政决策与行政监督（第 15—17 条） -/

/-- 第 15 条边界对照所用地方国家机关类别。 -/
@[legal_model, legal_non_action] inductive LocalOrganCategory where
  | localAdminOrgan
  | localNonAdminOrgan
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于刻画地方人大、法院、检察院、监察机关等非行政机关反例边界，非第 15 条原文正面列举对象"] LocalOrganCategory.localNonAdminOrgan

@[legal_model] def art15SupervisedOrgans : LegalModel (List LocalOrganCategory) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 15 "1"
      "国务院统一领导全国地方各级国家行政机关的工作。")
    "第 15 条确立国务院对全国地方各级国家行政机关工作的统一领导权。"
    "领导对象严格限于地方各级国家行政机关，不及于地方权力机关、审判机关、检察机关或监察机关。"
    [.localAdminOrgan]

@[legal_model] def art15SupervisedOrgansMapping : EnumerationMapping art15SupervisedOrgans :=
  art15SupervisedOrgans.mapSingle "全国地方各级国家行政机关"

/-- 第 15 条：核验目标机关是否受国务院统一领导（行政机关属性与全国地方地域属性采用强三值合取，任一必要条件已否即返回 `.negated`）。 -/
@[legal_model] def underStateCouncilUnifiedLeadership
    (category : Option LocalOrganCategory) (isDomesticLocal : FactStatus) : FactStatus :=
  let isAdmin : FactStatus := match category with
    | some .localAdminOrgan => .established
    | some .localNonAdminOrgan => .negated
    | none => .undetermined
  FactStatus.and isAdmin isDomesticLocal

@[legal_model] def art15LeadershipBinding :
    LegalModel (Option LocalOrganCategory → FactStatus → FactStatus) :=
  art15SupervisedOrgans.withExpected underStateCouncilUnifiedLeadership
    "属于全国地方各级国家行政机关时受国务院统一领导；明确属于非行政机关或明确不属于全国地方的均返回否定，仅在无必要条件被否定时保留未决。"

/-- 第 15 条全称定理。 -/
theorem art15_unified_leadership_iff (cat : Option LocalOrganCategory) (dom : FactStatus) :
    (underStateCouncilUnifiedLeadership cat dom = .established ↔
        cat = some .localAdminOrgan ∧ dom = .established) ∧
    (underStateCouncilUnifiedLeadership cat dom = .negated ↔
        cat = some .localNonAdminOrgan ∨ dom = .negated) := by
  cases cat with
  | none => cases dom <;> decide
  | some c => cases c <;> cases dom <;> decide

/-- 第 16 条明列的三大行政决策原则。 -/
@[legal_model, legal_non_action] inductive DecisionPrinciple where
  | scientific
  | democratic
  | lawBased
  deriving DecidableEq, Repr

@[legal_model] def art16DecisionPrinciples : LegalModel (List DecisionPrinciple) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 16 "1"
      "国务院坚持科学决策、民主决策、依法决策，健全行政决策制度体系，规范重大行政决策程序，加强行政决策执行和评估，提高决策质量和效率。")
    "第 16 条确立科学决策、民主决策、依法决策三原则，并要求规范重大行政决策程序与加强执行和评估。"
    "重大行政决策的具体公众参与、专家论证、风险评估与合法性审查细则另依配套行政法规核验。"
    [.scientific, .democratic, .lawBased]

@[legal_model] def art16DecisionPrinciplesMapping : EnumerationMapping art16DecisionPrinciples :=
  art16DecisionPrinciples.mapAtoms
    [("科学决策", .scientific),
     ("民主决策", .democratic),
     ("依法决策", .lawBased)]

/-- 第 16 条决策合规核验输出：三原则合规 + 程序与执行评估全链合规。 -/
@[legal_model] structure Art16DecisionCheck where
  threePrinciplesMet : FactStatus
  procedureAndEvaluationMet : FactStatus
  overallCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt16Decision
    (scientific democratic lawBased majorProcedureFollowed executionAndEvalStrengthened : FactStatus) :
    Art16DecisionCheck :=
  let p := FactStatus.all [scientific, democratic, lawBased]
  let pe := FactStatus.and majorProcedureFollowed executionAndEvalStrengthened
  { threePrinciplesMet := p
    procedureAndEvaluationMet := pe
    overallCompliant := FactStatus.and p pe }

@[legal_model] def art16DecisionBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Art16DecisionCheck) :=
  art16DecisionPrinciples.withExpected evalArt16Decision
    "重大行政决策须同时符合科学、民主、依法决策三原则，并遵循规范程序与执行评估要求。"

/-- 第 16 条全输出全称定理。 -/
theorem art16_decision_full_iff (s d l proc ev : FactStatus) :
    ((evalArt16Decision s d l proc ev).threePrinciplesMet = .established ↔
        s = .established ∧ d = .established ∧ l = .established) ∧
    ((evalArt16Decision s d l proc ev).threePrinciplesMet = .negated ↔
        s = .negated ∨ d = .negated ∨ l = .negated) ∧
    ((evalArt16Decision s d l proc ev).procedureAndEvaluationMet = .established ↔
        proc = .established ∧ ev = .established) ∧
    ((evalArt16Decision s d l proc ev).procedureAndEvaluationMet = .negated ↔
        proc = .negated ∨ ev = .negated) ∧
    ((evalArt16Decision s d l proc ev).overallCompliant = .established ↔
        s = .established ∧ d = .established ∧ l = .established ∧
        proc = .established ∧ ev = .established) ∧
    ((evalArt16Decision s d l proc ev).overallCompliant = .negated ↔
        s = .negated ∨ d = .negated ∨ l = .negated ∨ proc = .negated ∨ ev = .negated) := by
  cases s <;> cases d <;> cases l <;> cases proc <;> cases ev <;> decide

/-- 第 17 条明列的四项行政监督核心机制。 -/
@[legal_model, legal_non_action] inductive AdminSupervisionMechanism where
  | adminReconsideration
  | filingReview
  | enforcementSupervision
  | governmentInspection
  deriving DecidableEq, Repr

@[legal_model] def art17SupervisionMechanisms : LegalModel (List AdminSupervisionMechanism) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 17 "1"
      "国务院健全行政监督制度，加强行政复议、备案审查、行政执法监督、政府督查等工作，坚持政务公开，自觉接受各方面监督，强化对行政权力运行的制约和监督。")
    "第 17 条明列行政复议、备案审查、行政执法监督、政府督查四项核心行政监督工作（原文以“等”字保留开放性），并要求坚持政务公开与接受各方面监督。"
    "具体行政复议程序与政务公开例外另依行政复议法、政府信息公开条例等核验。"
    [.adminReconsideration, .filingReview, .enforcementSupervision, .governmentInspection]

@[legal_model] def art17SupervisionMechanismsMapping :
    EnumerationMapping art17SupervisionMechanisms :=
  art17SupervisionMechanisms.mapAtoms
    [("行政复议", .adminReconsideration),
     ("备案审查", .filingReview),
     ("行政执法监督", .enforcementSupervision),
     ("政府督查", .governmentInspection)]

/-- 第 17 条监督制度合规核验。 -/
@[legal_model] def evalArt17Supervision
    (mechanismsStrengthened openGovUpheld broadSupervisionAccepted : FactStatus) : FactStatus :=
  FactStatus.all [mechanismsStrengthened, openGovUpheld, broadSupervisionAccepted]

@[legal_model] def art17SupervisionBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art17SupervisionMechanisms.withExpected evalArt17Supervision
    "加强四类行政监督工作、坚持政务公开与自觉接受各方面监督三项均成立时，满足第 17 条监督制度要求。"

/-- 第 17 条全称定理。 -/
theorem art17_supervision_iff (m o b : FactStatus) :
    (evalArt17Supervision m o b = .established ↔
        m = .established ∧ o = .established ∧ b = .established) ∧
    (evalArt17Supervision m o b = .negated ↔
        m = .negated ∨ o = .negated ∨ b = .negated) := by
  cases m <;> cases o <;> cases b <;> decide

/-! ## 五、组成人员纪律规范、机构协同与公布日施行（第 18—20 条） -/

/-- 第 18 条：国务院组成人员履职纪律核验（须属于第 5 条组成人员且满足全部七项规范）。 -/
@[legal_model] def evalArt18MemberConduct
    (memberRole : Option MemberRole)
    (upholdPartyAuthority exemplaryLawCompliance conscientiousDuty
     opposeFormalismBureaucratism pragmaticForPeople strictDiscipline diligentAndClean : FactStatus) :
    FactStatus :=
  let isMember : FactStatus := match memberRole with
    | some _ => .established
    | none => .undetermined
  FactStatus.all
    [isMember, upholdPartyAuthority, exemplaryLawCompliance, conscientiousDuty,
     opposeFormalismBureaucratism, pragmaticForPeople, strictDiscipline, diligentAndClean]

@[legal_model] def art18ConductBinding :
    LegalModel (Option MemberRole → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 18 "1"
      "国务院组成人员应当坚决维护党中央权威和集中统一领导，模范遵守宪法和法律，认真履行职责，带头反对形式主义、官僚主义，为民务实，严守纪律，勤勉廉洁。")
    "第 18 条对全部八类国务院组成人员提出七项并列履职与廉洁纪律要求。"
    "具体党纪政务处分后果另依公职人员政务处分法等核验。"
    evalArt18MemberConduct
    (externalFacts := ["主体是否属于国务院组成人员及各项履职纪律事实。"])

@[legal_auxiliary "强三值合取否定刻画纯逻辑辅助引理"]
private theorem factStatus_and_eq_negated_iff (x y : FactStatus) :
    FactStatus.and x y = .negated ↔ x = .negated ∨ y = .negated := by
  cases x <;> cases y <;> decide

/-- 第 18 条全称定理：组成人员纪律完全合规当且仅当身份确定且七项要求全部成立。 -/
theorem art18_member_conduct_iff
    (r : Option MemberRole) (a b c d e f g : FactStatus) :
    (evalArt18MemberConduct r a b c d e f g = .established ↔
        r.isSome ∧ a = .established ∧ b = .established ∧ c = .established ∧
        d = .established ∧ e = .established ∧ f = .established ∧ g = .established) ∧
    (evalArt18MemberConduct r a b c d e f g = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated ∨
        e = .negated ∨ f = .negated ∨ g = .negated) := by
  have hr : (match r with | some _ => FactStatus.established | none => FactStatus.undetermined) = .established ↔ r.isSome := by
    cases r <;> simp
  have hrn : (match r with | some _ => FactStatus.established | none => FactStatus.undetermined) ≠ .negated := by
    cases r <;> simp
  constructor
  · simp [evalArt18MemberConduct, FactStatus.all, FactStatus.and_eq_established_iff, hr]
  · simp [evalArt18MemberConduct, FactStatus.all, factStatus_and_eq_negated_iff, hrn]

/-- 第 19 条明列的三类须协同配合的国务院机构类别。 -/
@[legal_model, legal_non_action] inductive CoordinatedCouncilOrgan where
  | constituentDepartment
  | directlyAffiliatedAgency
  | workingOffice
  deriving DecidableEq, Repr

@[legal_model] def art19CoordinatedOrgans : LegalModel (List CoordinatedCouncilOrgan) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 19 "1"
      "国务院组成部门、直属机构、办事机构应当各司其职、各负其责、加强协调、密切配合，确保党中央、国务院各项工作部署贯彻落实。")
    "第 19 条将各司其职、各负其责、加强协调、密切配合四项协同要求一并适用于组成部门、直属机构与办事机构三类机构。"
    "明确三类机构在贯彻落实部署上的共同协同义务。"
    [.constituentDepartment, .directlyAffiliatedAgency, .workingOffice]

@[legal_model] def art19CoordinatedOrgansMapping : EnumerationMapping art19CoordinatedOrgans :=
  art19CoordinatedOrgans.mapAtoms
    [("国务院组成部门", .constituentDepartment),
     ("直属机构", .directlyAffiliatedAgency),
     ("办事机构", .workingOffice)]

/-- 第 19 条协同履职核验。 -/
@[legal_model] def evalArt19Coordination
    (organ : Option CoordinatedCouncilOrgan)
    (performOwnDuties bearResponsibility strengthenCoordination cooperateClosely : FactStatus) :
    FactStatus :=
  let organOk : FactStatus := match organ with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [organOk, performOwnDuties, bearResponsibility, strengthenCoordination, cooperateClosely]

@[legal_model] def art19CoordinationBinding :
    LegalModel (Option CoordinatedCouncilOrgan → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  art19CoordinatedOrgans.withExpected evalArt19Coordination
    "三类国务院机构均须同时满足各司其职、各负其责、加强协调与密切配合四项要件。"

/-- 第 19 条全称定理。 -/
theorem art19_coordination_iff (o : Option CoordinatedCouncilOrgan) (a b c d : FactStatus) :
    (evalArt19Coordination o a b c d = .established ↔
        o.isSome ∧ a = .established ∧ b = .established ∧ c = .established ∧ d = .established) ∧
    (evalArt19Coordination o a b c d = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated) := by
  cases o with
  | none => cases a <;> cases b <;> cases c <;> cases d <;> decide
  | some org => cases org <;> cases a <;> cases b <;> cases c <;> cases d <;> decide

/-! ## 六、公布之日起施行精确公历边界（第 20 条） -/

/-- 第 20 条：按公历 `Ymd` 精确查询 2024 年修订版《国务院组织法》施行状态（复用所属版别模块 `stateCouncilOrg2024`）；
非法公历日期（如 `2024-02-30`）fail-closed 返回 `none`。 -/
@[legal_model] def lookupStateCouncilOrgAtYmd (d : Ymd) : Option Edition.Lookup :=
  if d.valid then
    some (Edition.lookup [stateCouncilOrg2024] "cn_02_007" d.toDay)
  else
    none

@[legal_model] def art20EffectiveBinding : LegalModel (Ymd → Option Edition.Lookup) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 20 "1"
      "本法自公布之日起施行。")
    "2024 年修订版《国务院组织法》于 2024 年 3 月 11 日由中华人民共和国主席令第二十一号公布，自公布之日（2024-03-11）起施行；此前不在本版生效期内，非法公历日期返回 none。"
    "仅刻画 2024 年修订版的时间效力边界；1982 年旧版历史适用另依历史档案核验。"
    lookupStateCouncilOrgAtYmd
    (externalFacts := ["待核验行为或机构调整的实际公历发生日期。"])

/-- 第 20 条全称定理：任意合法公历日期于 `2024-03-11` 及之后唯一指向 2024 年版，此前不在案；非法日期返 `none`。 -/
theorem art20_effective_date_iff (d : Ymd) :
    (d.valid = false → lookupStateCouncilOrgAtYmd d = none) ∧
    (d.valid = true → d.toDay < 20240311 →
        lookupStateCouncilOrgAtYmd d = some .outsideRecordedPeriods) ∧
    (d.valid = true → ¬ d.toDay < 20240311 →
        lookupStateCouncilOrgAtYmd d = some (.unique stateCouncilOrg2024)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hinv
    simp [lookupStateCouncilOrgAtYmd, hinv]
  · intro hv hlt
    simp [lookupStateCouncilOrgAtYmd, hv, Edition.lookup, stateCouncilOrg2024,
      Edition.Version.stateAt, hlt]
  · intro hv hge
    simp [lookupStateCouncilOrgAtYmd, hv, Edition.lookup, stateCouncilOrg2024,
      Edition.Version.stateAt, hge]

/-- 第 20 条具体边界见证：`2024-03-10` 未施行、`2024-03-11` 当日施行、`2024-02-30` 非法日期 fail-closed 返回 `none`。 -/
theorem art20_effective_date_boundaries :
    lookupStateCouncilOrgAtYmd ⟨2024, 3, 10⟩ = some .outsideRecordedPeriods ∧
    lookupStateCouncilOrgAtYmd ⟨2024, 3, 11⟩ = some (.unique stateCouncilOrg2024) ∧
    lookupStateCouncilOrgAtYmd ⟨2024, 2, 30⟩ = none := by
  decide

end CnLaw.Semantics.Constitutional.StateCouncilOrg
