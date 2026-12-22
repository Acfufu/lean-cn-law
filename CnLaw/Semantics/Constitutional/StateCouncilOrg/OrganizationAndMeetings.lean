import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitution.StateInstitutions.StateCouncil.Organization

/-!
# 形式化范围：《中华人民共和国国务院组织法》（2024 年 3 月 11 日修订通过并公布施行）第 1—10 条

本模块建模全国目录 `cn_02_007`（《中华人民共和国国务院组织法》，2024 年 3 月 11 日第十四届全国人民代表大会第二次会议修订通过，同日中华人民共和国主席令第二十一号公布施行）的**立法宗旨、宪法定位、指导思想与政府建设目标、报告与监督、组成人员与总理负责制、职权依据、全体会议与常务会议制度、会议任务与公布保密例外、总理签署范围及秘书长与办公厅制度**（第 1—10 条）。

## 阅读导航
1. **统一版别家族**：声明 `StateCouncilOrgEdition` 与全仓唯一 `@[legal_edition_family]` `stateCouncilOrgFamily`（`cn_02_007`，`2024-03-11` 版），供同专题 `DepartmentsAndGovernance.lean` 复用。
2. **定位、原则与政府目标（第 1—3 条）**：立法依据与目标（第 1 条）、国务院三重宪法定位（第 2 条）、坚持党的领导与依法行政全面履职及四类人民满意政府建设目标（第 3 条）。
3. **人大负责报告与监督接受（第 4 条）**：全国人大在会期间与闭会期间负责并报告对象的切换，及与“自觉接受全国人大及其常委会监督”双机关常态义务的区分。
4. **组成人员、宪法第 86 条对照与协助机制（第 5—6 条）**：明确 2024 年《国务院组织法》第 5 条第 1 款 8 类组成人员（显性包含“中国人民银行行长”，并与《宪法》第 86 条 7 类组成人员作精确集合差对照）、总理负责制、副总理/国务委员三通道履职要件，以及宪法和有关法律双源职权（第 6 条）。
5. **会议制度、任务分工、公布保密例外与总理签署（第 7—9 条）**：全体会议（8 类）与常务会议（4 类）成员严格区分、总理唯一召集主持权、重大问题必经全体会议或常务会议讨论决定（第 8 条第 4 款总理办公会议与专题会议不得替代）、决定事项及时公布及依法保密例外、总理签署三类文书范围。
6. **秘书长、副秘书长与办公厅（第 10 条）**：秘书长在总理领导下处理日常工作并领导办公厅，副秘书长若干人协助秘书长。

## 共用计算口径与模型边界
- 全部事实判定采用强三值逻辑 `CnLaw.Organization.FactStatus`，未核定事实（`.undetermined`）或未核定输入（`none`）永不塌缩为否定（`.negated`）。
- 全部条文引文已逐字核对全国人大网公布文本与固定官方镜像 `lexifina/china-law@8cfb75cf`。
-/

namespace CnLaw.Semantics.Constitutional.StateCouncilOrg

open CnLaw CnLaw.Edition CnLaw.LegalModel CnLaw.Organization
open CnLaw.Semantics.Shared.ActionVocabulary

/-! ## 〇、全法统一版别家族（`cn_02_007`，2024-03-11 修订版） -/

/-- 《中华人民共和国国务院组织法》在案版别。 -/
inductive StateCouncilOrgEdition where
  | revised2024
  deriving DecidableEq, Repr

/-- 《中华人民共和国国务院组织法》全仓唯一版别家族登记（`cn_02_007`）。 -/
@[legal_edition_family] def stateCouncilOrgFamily : Edition.Family StateCouncilOrgEdition :=
  { instrument := "cn_02_007"
    registered := [(.revised2024, ⟨⟨"cn_02_007", "2024-03-11"⟩, "中华人民共和国国务院组织法"⟩)]
    nonempty := by decide
    sameInstrument := by decide
    uniqueKeys := by decide
    uniqueValues := by decide }

/-- 《中华人民共和国国务院组织法》2024 年修订版本（2024 年 3 月 11 日公布并施行）。
置于版别家族所属主模块，满足单所有权版别窗口约束。 -/
@[legal_model] def stateCouncilOrg2024 : Edition.Version where
  instrument := "cn_02_007"
  corpusId := "法律/国务院组织法"
  sha256 := "756578f602df7ef5977984bdb9743e58ee9b99799dc25ad6b026a6631f09e3b9"
  firstDay := 20240311
  ending := none

/-! ## 一、立法宗旨、宪法定位与基本原则（第 1—3 条） -/

/-- 第 1 条明列的立法目的与依据。 -/
@[legal_model, legal_non_action] inductive OrganicPurpose where
  | improveOrgAndWorkSystem
  | safeguardAndRegulatePowers
  | basedOnConstitution
  deriving DecidableEq, Repr

@[legal_model] def art1Purposes : LegalModel (List OrganicPurpose) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 1 "1"
      "为了健全国务院的组织和工作制度，保障和规范国务院行使职权，根据宪法，制定本法。")
    "第 1 条明确本法的两项规范目标（健全国务院组织和工作制度、保障和规范国务院行使职权）与根据宪法制定之法源依据。"
    "立法宗旨与宪法依据层面的规范锚点，不直接创设具体个案程序。"
    [.improveOrgAndWorkSystem, .safeguardAndRegulatePowers, .basedOnConstitution]

@[legal_model] def art1PurposesMapping : EnumerationMapping art1Purposes :=
  art1Purposes.mapAtoms
    [("为了健全国务院的组织和工作制度", .improveOrgAndWorkSystem),
     ("保障和规范国务院行使职权", .safeguardAndRegulatePowers),
     ("根据宪法", .basedOnConstitution)]

/-- 第 1 条立法规制目标核验：制度健全、职权保障规范与合宪依据三项齐备方为完全契合。 -/
@[legal_model] def art1PurposeAligned
    (systemSound powersRegulated constitutionalBasis : FactStatus) : FactStatus :=
  FactStatus.all [systemSound, powersRegulated, constitutionalBasis]

@[legal_model] def art1PurposeAlignedBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art1Purposes.withExpected art1PurposeAligned
    "健全国务院组织和工作制度、保障和规范行使职权以及遵循宪法依据三项均成立时，符合第 1 条立法宗旨。"

/-- 第 1 条：立法宗旨完全契合当且仅当三项核心要件全部成立。 -/
theorem art1_purpose_aligned_established_iff (s p c : FactStatus) :
    art1PurposeAligned s p c = .established ↔
      s = .established ∧ p = .established ∧ c = .established := by
  cases s <;> cases p <;> cases c <;> decide

/-- 第 1 条：任一立法宗旨要件被否定即整体否定，未决事实不塌缩为否定。 -/
theorem art1_purpose_aligned_negated_iff (s p c : FactStatus) :
    art1PurposeAligned s p c = .negated ↔
      s = .negated ∨ p = .negated ∨ c = .negated := by
  cases s <;> cases p <;> cases c <;> decide

/-- 第 2 条明列的国务院三重宪法定位。 -/
@[legal_model, legal_non_action] inductive ConstitutionalPosition where
  | centralPeoplesGovernment
  | executiveOrganOfHighestStatePower
  | highestStateAdminOrgan
  deriving DecidableEq, Repr

@[legal_model] def art2Positions : LegalModel (List ConstitutionalPosition) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 2 "1"
      "中华人民共和国国务院，即中央人民政府，是最高国家权力机关的执行机关，是最高国家行政机关。")
    "第 2 条确立国务院作为中央人民政府、最高国家权力机关的执行机关与最高国家行政机关的三重宪法定位。"
    "与宪法第 85 条定位一致，仅刻画中央人民政府的规范属性，不替代地方各级政府定位。"
    [.centralPeoplesGovernment, .executiveOrganOfHighestStatePower, .highestStateAdminOrgan]

@[legal_model] def art2PositionsMapping : EnumerationMapping art2Positions :=
  art2Positions.mapAtoms
    [("即中央人民政府", .centralPeoplesGovernment),
     ("是最高国家权力机关的执行机关", .executiveOrganOfHighestStatePower),
     ("是最高国家行政机关", .highestStateAdminOrgan)]

/-- 第 2 条：核验给定主体是否具有国务院法定三重宪法定位（仅国务院满足全部三项定位）。 -/
@[legal_model] def hasStateCouncilPosition
    (isStateCouncil : FactStatus) (pos : ConstitutionalPosition) : FactStatus :=
  match pos with
  | .centralPeoplesGovernment => isStateCouncil
  | .executiveOrganOfHighestStatePower => isStateCouncil
  | .highestStateAdminOrgan => isStateCouncil

@[legal_model] def art2PositionBinding :
    LegalModel (FactStatus → ConstitutionalPosition → FactStatus) :=
  art2Positions.withExpected hasStateCouncilPosition
    "确认主体为中华人民共和国国务院时，同时具备中央人民政府、最高国家权力机关执行机关与最高国家行政机关三重定位；主体未核定时保持未决。"

/-- 第 2 条：三重宪法定位全称充要刻画（成立与否定对称，不塌缩未决）。 -/
theorem art2_position_iff (isSC : FactStatus) (pos : ConstitutionalPosition) :
    (hasStateCouncilPosition isSC pos = .established ↔ isSC = .established) ∧
    (hasStateCouncilPosition isSC pos = .negated ↔ isSC = .negated) := by
  cases isSC <;> cases pos <;> decide

/-- 第 3 条第 2 款明列的四类人民满意政府建设目标。 -/
@[legal_model, legal_non_action] inductive GovernmentGoal where
  | ruleOfLawGovernment
  | innovativeGovernment
  | cleanGovernment
  | serviceOrientedGovernment
  deriving DecidableEq, Repr

@[legal_model] def art3GovGoals : LegalModel (List GovernmentGoal) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 3 "2"
      "国务院坚持以人民为中心、全心全意为人民服务，坚持和发展全过程人民民主，始终同人民保持密切联系，倾听人民的意见和建议，建设人民满意的法治政府、创新政府、廉洁政府和服务型政府。")
    "第 3 条第 2 款确立建设法治政府、创新政府、廉洁政府和服务型政府四项目标。"
    "与第 3 条第 1 款坚持党的领导及依法行政共同构成国务院履职总原则。"
    [.ruleOfLawGovernment, .innovativeGovernment, .cleanGovernment, .serviceOrientedGovernment]

@[legal_model] def art3GovGoalsMapping : EnumerationMapping art3GovGoals :=
  art3GovGoals.mapAtoms
    [("法治政府", .ruleOfLawGovernment),
     ("创新政府", .innovativeGovernment),
     ("廉洁政府", .cleanGovernment),
     ("服务型政府", .serviceOrientedGovernment)]

/-- 第 3 条履职基本原则三值评估结果，分离第 1 款依法全面履职与第 2 款以人民为中心两项维度。 -/
@[legal_model] structure Art3PrincipleStatus where
  partyAndLawfulDuty : FactStatus
  peopleCenteredGovernance : FactStatus
  overallCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 第 3 条双款合规评估：
- 第 1 款须同时满足坚持党的领导与指导思想、落实党中央决策部署、依法行政并依照宪法法律全面正确履职；
- 第 2 款须同时满足以人民为中心与全过程人民民主、密切联系倾听民意、推进四型政府建设。 -/
@[legal_model] def evalArt3Principles
    (partyLeadership centralDecisionsImplemented lawfulFullPerformance
     peopleCentered listenToPublic fourGoalsPursued : FactStatus) : Art3PrincipleStatus :=
  let p1 := FactStatus.all [partyLeadership, centralDecisionsImplemented, lawfulFullPerformance]
  let p2 := FactStatus.all [peopleCentered, listenToPublic, fourGoalsPursued]
  { partyAndLawfulDuty := p1
    peopleCenteredGovernance := p2
    overallCompliant := FactStatus.and p1 p2 }

@[legal_model] def art3PrinciplesBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Art3PrincipleStatus) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 3 "1"
      "国务院坚持中国共产党的领导，坚持以马克思列宁主义、毛泽东思想、邓小平理论、“三个代表”重要思想、科学发展观、习近平新时代中国特色社会主义思想为指导，坚决维护党中央权威和集中统一领导，坚决贯彻落实党中央决策部署，贯彻新发展理念，坚持依法行政，依照宪法和法律规定，全面正确履行政府职能。")
    "第 3 条两款并列规定坚持党的领导、依法行政全面正确履职，以及坚持以人民为中心、全过程人民民主与建设四型政府。"
    "宏观履职原则的结构化检验；具体行政行为违法构成另依行政法单行规定核验。"
    evalArt3Principles
    (methods := [.literal, .systematic])
    (supporting := [art3GovGoals.asRelatedSupport "第 3 条第 2 款以人民为中心与四型政府建设目标。"])
    (externalFacts := ["各项治理与依法行政要求是否实际落实。"])

/-- 第 3 条全输出全称定理：两款分项及总体评估的成立与否定充要条件。 -/
theorem art3_principles_full_iff (a b c d e f : FactStatus) :
    ((evalArt3Principles a b c d e f).partyAndLawfulDuty = .established ↔
        a = .established ∧ b = .established ∧ c = .established) ∧
    ((evalArt3Principles a b c d e f).partyAndLawfulDuty = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) ∧
    ((evalArt3Principles a b c d e f).peopleCenteredGovernance = .established ↔
        d = .established ∧ e = .established ∧ f = .established) ∧
    ((evalArt3Principles a b c d e f).peopleCenteredGovernance = .negated ↔
        d = .negated ∨ e = .negated ∨ f = .negated) ∧
    ((evalArt3Principles a b c d e f).overallCompliant = .established ↔
        a = .established ∧ b = .established ∧ c = .established ∧
        d = .established ∧ e = .established ∧ f = .established) ∧
    ((evalArt3Principles a b c d e f).overallCompliant = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated ∨
        d = .negated ∨ e = .negated ∨ f = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide

/-! ## 二、向全国人大及其常委会负责报告与接受监督（第 4 条） -/

/-- 全国人民代表大会会期状态。 -/
@[legal_model, legal_non_action] inductive NpcSessionState where
  | inSession
  | inRecess
  deriving DecidableEq, Repr

/-- 第 4 条所涉国家权力监督机关。 -/
@[legal_model, legal_non_action] inductive PowerOrgan where
  | npc
  | npcsc
  deriving DecidableEq, Repr

@[legal_model] def art4SessionStates : LegalModel (List NpcSessionState) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 4 "1"
      "国务院对全国人民代表大会负责并报告工作；在全国人民代表大会闭会期间，对全国人民代表大会常务委员会负责并报告工作。")
    "第 4 条第 1 款按全国人大是否在会期间区分报告与负责对象：在会期间对全国人大，闭会期间对全国人大常委会。"
    "与宪法第 92 条一致；全国人大开会或闭会状态须由外部会议事实核定。"
    [.inSession, .inRecess]

@[legal_model] def art4SessionStatesMapping : EnumerationMapping art4SessionStates :=
  art4SessionStates.mapAtoms
    [("对全国人民代表大会负责并报告工作", .inSession),
     ("在全国人民代表大会闭会期间", .inRecess)]

@[legal_model] def art4PowerOrgans : LegalModel (List PowerOrgan) :=
  art4SessionStates.withExpected [.npc, .npcsc]
    "第 4 条第 1 款明列全国人民代表大会与全国人民代表大会常务委员会两类国家权力机关。"

@[legal_model] def art4PowerOrgansMapping : EnumerationMapping art4PowerOrgans :=
  art4PowerOrgans.mapAtoms
    [("全国人民代表大会", .npc),
     ("全国人民代表大会常务委员会", .npcsc)]

@[legal_model, legal_organization_use] def art4PowerOrgansRefs :
    OrganizationReferences art4PowerOrgansMapping :=
  ⟨fun
    | .npc => some (.organization CnLaw.Semantics.OrganizationAuthority.npcOrgId)
    | .npcsc => some (.organization CnLaw.Semantics.OrganizationAuthority.npcscOrgId)⟩

/-- 第 4 条第 1 款：按全国人大会期状态判定国务院对指定权力机关是否负有当期负责并报告工作义务。
`sessionState = none` 时返回 `.undetermined`，不塌缩为否定。 -/
@[legal_model] def accountableAndReportsTo
    (sessionState : Option NpcSessionState) (target : PowerOrgan) : FactStatus :=
  match sessionState, target with
  | some .inSession, .npc => .established
  | some .inSession, .npcsc => .negated
  | some .inRecess, .npcsc => .established
  | some .inRecess, .npc => .negated
  | none, _ => .undetermined

@[legal_model] def art4p1Binding :
    LegalModel (Option NpcSessionState → PowerOrgan → FactStatus) :=
  art4SessionStates.withExpected accountableAndReportsTo
    "全国人大在会期间国务院向全国人大负责并报告工作，闭会期间向全国人大常委会负责并报告工作；会期状态未知时保持未决。"

/-- 第 4 条第 2 款：国务院对全国人大及其常委会均负有常态自觉接受监督义务（不受会期切换影响）。 -/
@[legal_model] def mustAcceptSupervisionFrom
    (sessionState : Option NpcSessionState) (organ : PowerOrgan) : FactStatus :=
  match sessionState, organ with
  | _, .npc => .established
  | _, .npcsc => .established

@[legal_model] def art4p2Binding :
    LegalModel (Option NpcSessionState → PowerOrgan → FactStatus) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 4 "2"
      "国务院应当自觉接受全国人民代表大会及其常务委员会的监督。")
    "第 4 条第 2 款要求国务院自觉接受全国人大及其常委会的监督，两机关监督接受义务均为常态。"
    "区别于第 4 条第 1 款按会期切换的负责与报告工作对象。"
    mustAcceptSupervisionFrom

/-- 第 4 条第 1 款全称定理：负责并报告对象的成立与否定充要条件，及会期未知保持未决。 -/
theorem art4p1_accountable_iff (st : Option NpcSessionState) (target : PowerOrgan) :
    (accountableAndReportsTo st target = .established ↔
        (st = some .inSession ∧ target = .npc) ∨ (st = some .inRecess ∧ target = .npcsc)) ∧
    (accountableAndReportsTo st target = .negated ↔
        (st = some .inSession ∧ target = .npcsc) ∨ (st = some .inRecess ∧ target = .npc)) := by
  cases st with
  | none => cases target <;> decide
  | some s => cases s <;> cases target <;> decide

/-- 第 4 条跨款对照：无论全国人大会期如何，自觉接受全国人大及其常委会监督恒成立，
与第 4 条第 1 款会期切换的报告对象形成制度对照。 -/
theorem art4_supervision_always_established_vs_reporting_switch
    (st : Option NpcSessionState) (organ : PowerOrgan) :
    mustAcceptSupervisionFrom st organ = .established ∧
    accountableAndReportsTo (some .inSession) .npcsc = .negated ∧
    accountableAndReportsTo (some .inRecess) .npc = .negated := by
  cases organ <;> simp [mustAcceptSupervisionFrom, accountableAndReportsTo]

/-! ## 三、组成人员、宪法第 86 条对照、总理负责制与职权（第 5—6 条） -/

/-- 第 5 条第 1 款明列的 2024 年《国务院组织法》八类国务院组成人员职务。 -/
@[legal_model, legal_non_action] inductive MemberRole where
  | premier
  | vicePremier
  | stateCouncillor
  | minister
  | commissionDirector
  | pbocGovernor
  | auditorGeneral
  | secretaryGeneral
  deriving DecidableEq, Repr

/-- 第 5 条第 1 款全部八类组成人员（含“中国人民银行行长”）。 -/
@[legal_model] def stateCouncilMembers2024 : LegalModel (List MemberRole) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 5 "1"
      "国务院由总理、副总理、国务委员、各部部长、各委员会主任、中国人民银行行长、审计长、秘书长组成。")
    "2024 年修订的《国务院组织法》第 5 条第 1 款明列八类组成人员，明确纳入中国人民银行行长。"
    "与宪法第 86 条第 1 款（明列七类，未单列中国人民银行行长）存在成文列举范围差异。"
    [.premier, .vicePremier, .stateCouncillor, .minister,
     .commissionDirector, .pbocGovernor, .auditorGeneral, .secretaryGeneral]

@[legal_model] def stateCouncilMembers2024Mapping : EnumerationMapping stateCouncilMembers2024 :=
  stateCouncilMembers2024.mapAtoms
    [("总理", .premier),
     ("副总理", .vicePremier),
     ("国务委员", .stateCouncillor),
     ("各部部长", .minister),
     ("各委员会主任", .commissionDirector),
     ("中国人民银行行长", .pbocGovernor),
     ("审计长", .auditorGeneral),
     ("秘书长", .secretaryGeneral)]

/-- 将本法第 5 条组成职务与既有宪法第 86 条 `Constitution.Personnel.Office` 精确对齐；
`pbocGovernor` 在宪法第 86 条七类列举中无对应明列项（返回 `none`）。 -/
@[legal_model] def toConstitutionArt86Office :
    MemberRole → Option CnLaw.Semantics.Constitution.Personnel.Office
  | .premier => some .premier
  | .vicePremier => some .vicePremier
  | .stateCouncillor => some .stateCouncillor
  | .minister => some .minister
  | .commissionDirector => some .commissionDirector
  | .pbocGovernor => none
  | .auditorGeneral => some .auditorGeneral
  | .secretaryGeneral => some .secretaryGeneral

@[legal_model] def art5VsConstArt86BridgeBinding :
    LegalModel (MemberRole → Option CnLaw.Semantics.Constitution.Personnel.Office) :=
  stateCouncilMembers2024.withExpected toConstitutionArt86Office
    "将 2024 年《国务院组织法》第 5 条八类组成职务逐项映射至《宪法》第 86 条明列七类职务：其余七类一一对应且构成双射，唯独中国人民银行行长为 2024 年组织法单列而宪法第 86 条未明列（该清单差异仅记录文本范围对照，不据此推断立法动机或制度冲突）。"

/-- 跨法对照实证定理（文本列举范围对照，不据此推定立法动机或制度冲突）：
证明 2024 年《国务院组织法》第 5 条第 1 款 8 类与《宪法》第 86 条 7 类名单均完整无重，
逐项确立其余 7 类的具体配对与单射/满射对应，并证明中国人民银行行长在宪法第 86 条明列职务中无对应项。 -/
theorem art5_pboc_governor_present_in_organic_law_absent_in_const_art86 :
    stateCouncilMembers2024.expected.length = 8 ∧
    stateCouncilMembers2024.expected.Nodup ∧
    (∀ r : MemberRole, r ∈ stateCouncilMembers2024.expected) ∧
    CnLaw.Semantics.Constitution.StateCouncil.councilOffices.length = 7 ∧
    CnLaw.Semantics.Constitution.StateCouncil.councilOffices.Nodup ∧
    toConstitutionArt86Office .premier = some .premier ∧
    toConstitutionArt86Office .vicePremier = some .vicePremier ∧
    toConstitutionArt86Office .stateCouncillor = some .stateCouncillor ∧
    toConstitutionArt86Office .minister = some .minister ∧
    toConstitutionArt86Office .commissionDirector = some .commissionDirector ∧
    toConstitutionArt86Office .auditorGeneral = some .auditorGeneral ∧
    toConstitutionArt86Office .secretaryGeneral = some .secretaryGeneral ∧
    toConstitutionArt86Office .pbocGovernor = none ∧
    (∀ r₁ r₂ : MemberRole, r₁ ≠ .pbocGovernor → r₂ ≠ .pbocGovernor →
      toConstitutionArt86Office r₁ = toConstitutionArt86Office r₂ → r₁ = r₂) ∧
    (∀ o ∈ CnLaw.Semantics.Constitution.StateCouncil.councilOffices,
      ∃ r : MemberRole, r ≠ .pbocGovernor ∧ toConstitutionArt86Office r = some o) := by
  refine ⟨by decide, by decide, ?_, by decide, by decide,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, ?_, ?_⟩
  · intro r; cases r <;> decide
  · intro r₁ r₂ h₁ h₂ heq
    cases r₁ <;> cases r₂ <;> simp [toConstitutionArt86Office] at heq h₁ h₂ ⊢
  · intro o ho
    simp only [CnLaw.Semantics.Constitution.StateCouncil.councilOffices, List.mem_cons,
      List.not_mem_nil, or_false] at ho
    rcases ho with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact ⟨.premier, by decide, rfl⟩
    · exact ⟨.vicePremier, by decide, rfl⟩
    · exact ⟨.stateCouncillor, by decide, rfl⟩
    · exact ⟨.minister, by decide, rfl⟩
    · exact ⟨.commissionDirector, by decide, rfl⟩
    · exact ⟨.auditorGeneral, by decide, rfl⟩
    · exact ⟨.secretaryGeneral, by decide, rfl⟩

/-- 第 5 条第 2 款：总理负责制下仅总理领导国务院整体工作。 -/
@[legal_model] def leadsStateCouncilWork (role : Option MemberRole) : FactStatus :=
  match role with
  | some .premier => .established
  | some _ => .negated
  | none => .undetermined

@[legal_model] def art5p2Binding : LegalModel (Option MemberRole → FactStatus) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 5 "2"
      "国务院实行总理负责制。总理领导国务院的工作。")
    "国务院实行总理负责制，仅总理享有领导国务院整体工作的法定地位。"
    "仅指国务院整体领导权，不否定副总理、国务委员的协助分管职责或各部门首长负责制。"
    leadsStateCouncilWork

/-- 第 5 条第 2 款全称定理：领导国务院整体工作当且仅当职务为总理。 -/
theorem art5p2_leads_state_council_iff (role : Option MemberRole) :
    (leadsStateCouncilWork role = .established ↔ role = some .premier) ∧
    (leadsStateCouncilWork role = .negated ↔ ∃ r, role = some r ∧ r ≠ .premier) := by
  cases role with
  | none => decide
  | some r => cases r <;> decide

/-- 第 5 条第 3 款副总理、国务委员协助履职的三类通道。 -/
@[legal_model, legal_non_action] inductive DeputyAssistChannel where
  | assignedPortfolio
  | premierEntrustedTask
  | unifiedForeignAffairs
  deriving DecidableEq, Repr

@[legal_model] def art5p3AssistChannels : LegalModel (List DeputyAssistChannel) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 5 "3"
      "副总理、国务委员协助总理工作，按照分工负责分管领域工作；受总理委托，负责其他方面的工作或者专项任务；根据统一安排，代表国务院进行外事活动。")
    "副总理、国务委员通过分工负责分管领域、受总理委托负责其他工作或专项任务、根据统一安排代表国务院开展外事活动三类通道协助总理。"
    "仅限副总理与国务委员两类职务，且第二、三通道分别以“受总理委托”与“根据统一安排”为前置条件。"
    [.assignedPortfolio, .premierEntrustedTask, .unifiedForeignAffairs]

@[legal_model] def art5p3AssistChannelsMapping : EnumerationMapping art5p3AssistChannels :=
  art5p3AssistChannels.mapAtoms
    [("按照分工负责分管领域工作", .assignedPortfolio),
     ("受总理委托，负责其他方面的工作或者专项任务", .premierEntrustedTask),
     ("根据统一安排，代表国务院进行外事活动", .unifiedForeignAffairs)]

/-- 第 5 条第 3 款三值权限判定：给定职务、通道及相应前置条件（分工/总理委托/统一安排），
判断是否合法行使副总理或国务委员协助职权。 -/
@[legal_model] def canExerciseDeputyAssistDuty
    (role : Option MemberRole) (channel : DeputyAssistChannel)
    (hasDivisionOfLabor hasPremierEntrustment hasUnifiedArrangement : FactStatus) : FactStatus :=
  let roleOk : FactStatus := match role with
    | some .vicePremier | some .stateCouncillor => .established
    | some _ => .negated
    | none => .undetermined
  let condOk : FactStatus := match channel with
    | .assignedPortfolio => hasDivisionOfLabor
    | .premierEntrustedTask => hasPremierEntrustment
    | .unifiedForeignAffairs => hasUnifiedArrangement
  FactStatus.and roleOk condOk

@[legal_model] def art5p3Binding :
    LegalModel (Option MemberRole → DeputyAssistChannel → FactStatus → FactStatus → FactStatus → FactStatus) :=
  art5p3AssistChannels.withExpected canExerciseDeputyAssistDuty
    "副总理或国务委员依第 5 条第 3 款履职须同时满足主体为副总理/国务委员以及对应通道前提（分工、总理委托或统一安排）。"

/-- 第 5 条第 3 款全称定理：主体资格与三通道各自前提的精确充要条件。 -/
theorem art5p3_deputy_assist_iff
    (role : Option MemberRole) (ch : DeputyAssistChannel) (div ent arr : FactStatus) :
    (canExerciseDeputyAssistDuty role ch div ent arr = .established ↔
        (role = some .vicePremier ∨ role = some .stateCouncillor) ∧
        ((ch = .assignedPortfolio ∧ div = .established) ∨
         (ch = .premierEntrustedTask ∧ ent = .established) ∨
         (ch = .unifiedForeignAffairs ∧ arr = .established))) ∧
    (canExerciseDeputyAssistDuty role ch div ent arr = .negated ↔
        (∃ r, role = some r ∧ r ≠ .vicePremier ∧ r ≠ .stateCouncillor) ∨
        ((ch = .assignedPortfolio ∧ div = .negated) ∨
         (ch = .premierEntrustedTask ∧ ent = .negated) ∨
         (ch = .unifiedForeignAffairs ∧ arr = .negated))) := by
  cases role with
  | none => cases ch <;> cases div <;> cases ent <;> cases arr <;> decide
  | some r => cases r <;> cases ch <;> cases div <;> cases ent <;> cases arr <;> decide

/-- 第 6 条：国务院职权的双重法定来源（宪法或有关法律规定）。 -/
@[legal_model] def hasStateCouncilPowerBasis
    (conferredByConstitution conferredByRelevantLaw : FactStatus) : FactStatus :=
  FactStatus.or conferredByConstitution conferredByRelevantLaw

@[legal_model] def art6Binding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 6 "1"
      "国务院行使宪法和有关法律规定的职权。")
    "国务院行使职权须有宪法规定或有关法律规定之任一法定授权依据；两者均无时缺乏第 6 条职权依据。"
    "对应强三值析取：宪法授权或有关法律授权其一成立即具备职权基础，两者均否定方为无依据，未核定保持未决。"
    hasStateCouncilPowerBasis
    (externalFacts := ["待行使事项是否已有宪法或有关法律明文授权。"])

/-- 第 6 条全称定理：具备国务院法定职权依据的成立与否定充要条件。 -/
theorem art6_power_basis_iff (constBasis lawBasis : FactStatus) :
    (hasStateCouncilPowerBasis constBasis lawBasis = .established ↔
        constBasis = .established ∨ lawBasis = .established) ∧
    (hasStateCouncilPowerBasis constBasis lawBasis = .negated ↔
        constBasis = .negated ∧ lawBasis = .negated) := by
  cases constBasis <;> cases lawBasis <;> decide

/-! ## 四、会议制度、任务分工、及时公布例外与总理签署（第 7—9 条） -/

/-- 第 7 条与第 8 条第 4 款涉及的四类国务院会议形式。 -/
@[legal_model, legal_non_action] inductive CouncilMeetingKind where
  | plenaryMeeting
  | executiveMeeting
  | premierOfficeMeeting
  | specialMeeting
  deriving DecidableEq, Repr

/-- 第 7 条规定的两类法定集体决策会议（全体会议与常务会议）。 -/
@[legal_model] def art7StatutoryDecisionMeetings : LegalModel (List CouncilMeetingKind) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 7 "1"
      "国务院实行国务院全体会议和国务院常务会议制度。国务院全体会议由国务院全体成员组成。国务院常务会议由总理、副总理、国务委员、秘书长组成。总理召集和主持国务院全体会议和国务院常务会议。国务院工作中的重大问题，必须经国务院常务会议或者国务院全体会议讨论决定。")
    "第 7 条确立国务院全体会议与国务院常务会议两项基本会议制度，并限定重大问题必须经此二类会议讨论决定。"
    "总理办公会议与国务院专题会议由第 8 条第 4 款根据需要召开，不属于第 7 条重大问题必经决策会议。"
    [.plenaryMeeting, .executiveMeeting]

@[legal_model] def art7StatutoryDecisionMeetingsMapping :
    EnumerationMapping art7StatutoryDecisionMeetings :=
  art7StatutoryDecisionMeetings.mapAtoms
    [("国务院全体会议", .plenaryMeeting),
     ("国务院常务会议", .executiveMeeting)]

/-- 第 8 条第 4 款规定的两类按需召开会议（总理办公会议与国务院专题会议）。 -/
@[legal_model] def art8p4AuxiliaryMeetings : LegalModel (List CouncilMeetingKind) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 8 "4"
      "国务院根据需要召开总理办公会议和国务院专题会议。")
    "第 8 条第 4 款规定国务院可根据需要召开总理办公会议和国务院专题会议。"
    "两类会议不替代第 7 条关于重大问题必须经全体会议或常务会议讨论决定的强制程序。"
    [.premierOfficeMeeting, .specialMeeting]

@[legal_model] def art8p4AuxiliaryMeetingsMapping :
    EnumerationMapping art8p4AuxiliaryMeetings :=
  art8p4AuxiliaryMeetings.mapAtoms
    [("总理办公会议", .premierOfficeMeeting),
     ("国务院专题会议", .specialMeeting)]

/-- 第 7 条：国务院常务会议的四类法定组成人员（不含部长、委员会主任、央行行长、审计长）。 -/
@[legal_model] def art7ExecutiveMeetingMembers : LegalModel (List MemberRole) :=
  art7StatutoryDecisionMeetings.withExpected
    [.premier, .vicePremier, .stateCouncillor, .secretaryGeneral]
    "国务院常务会议仅由总理、副总理、国务委员、秘书长四类人员组成。"

@[legal_model] def art7ExecutiveMeetingMembersMapping :
    EnumerationMapping art7ExecutiveMeetingMembers :=
  art7ExecutiveMeetingMembers.mapAtoms
    [("总理", .premier),
     ("副总理", .vicePremier),
     ("国务委员", .stateCouncillor),
     ("秘书长", .secretaryGeneral)]

/-- 第 7 条全套核验输出：区分成员构成、总理召集主持、以及重大问题合法讨论决定三项判断。 -/
@[legal_model] structure Art7MeetingCheck where
  isMeetingMember : FactStatus
  validConvenerAndChair : FactStatus
  majorIssueProcedureValid : FactStatus
  deriving DecidableEq, Repr

/-- 第 7 条核心规则：
1. 全体会议由全部 8 类成员组成；常务会议仅由总理、副总理、国务委员、秘书长 4 类组成；
   对于第 8 条第 4 款的办公会议/专题会议，第 7 条未规定法定固定组成，返回 `.undetermined`；
2. 全体会议和常务会议均须由总理召集和主持；
3. 重大问题必须经全体会议或常务会议讨论决定（仅经办公会议或专题会议讨论决定为 `.negated`）。 -/
@[legal_model] def evalArt7Meeting
    (meeting : CouncilMeetingKind)
    (memberRole : Option MemberRole)
    (chairRole : Option MemberRole)
    (isMajorIssue discussedAndDecided : FactStatus) : Art7MeetingCheck :=
  let memOk : FactStatus := match meeting, memberRole with
    | .plenaryMeeting, some _ => .established
    | .executiveMeeting, some .premier
    | .executiveMeeting, some .vicePremier
    | .executiveMeeting, some .stateCouncillor
    | .executiveMeeting, some .secretaryGeneral => .established
    | .executiveMeeting, some _ => .negated
    | .plenaryMeeting, none => .undetermined
    | .executiveMeeting, none => .undetermined
    | .premierOfficeMeeting, _ => .undetermined
    | .specialMeeting, _ => .undetermined
  let chairOk : FactStatus := match meeting, chairRole with
    | .plenaryMeeting, some .premier | .executiveMeeting, some .premier => .established
    | .plenaryMeeting, some _ | .executiveMeeting, some _ => .negated
    | .plenaryMeeting, none | .executiveMeeting, none => .undetermined
    | .premierOfficeMeeting, _ | .specialMeeting, _ => .undetermined
  let forumEligible : FactStatus := match meeting with
    | .plenaryMeeting | .executiveMeeting => .established
    | .premierOfficeMeeting | .specialMeeting => .negated
  -- 若非重大问题则不触发第 7 条末句强制程序限制；若为重大问题则须合法会议形式且已讨论决定。
  let majorOk : FactStatus :=
    FactStatus.or (FactStatus.not isMajorIssue)
      (FactStatus.and forumEligible discussedAndDecided)
  { isMeetingMember := memOk
    validConvenerAndChair := chairOk
    majorIssueProcedureValid := majorOk }

@[legal_model] def art7MeetingBinding :
    LegalModel (CouncilMeetingKind → Option MemberRole → Option MemberRole → FactStatus → FactStatus → Art7MeetingCheck) :=
  art7StatutoryDecisionMeetings.withExpected evalArt7Meeting
    "综合核验第 7 条会议组成成员资格、总理召集主持权，以及重大问题必须经全体会议或常务会议讨论决定的强制程序。"

/-- 第 7 条全输出全称定理一：全体会议与常务会议的成员资格及召集主持权充要刻画。 -/
theorem art7_membership_and_chair_iff
    (m : CouncilMeetingKind) (mr cr : Option MemberRole) (maj dec : FactStatus) :
    ((evalArt7Meeting m mr cr maj dec).isMeetingMember = .established ↔
        (m = .plenaryMeeting ∧ mr.isSome) ∨
        (m = .executiveMeeting ∧
          (mr = some .premier ∨ mr = some .vicePremier ∨
           mr = some .stateCouncillor ∨ mr = some .secretaryGeneral))) ∧
    ((evalArt7Meeting m mr cr maj dec).isMeetingMember = .negated ↔
        m = .executiveMeeting ∧
          (mr = some .minister ∨ mr = some .commissionDirector ∨
           mr = some .pbocGovernor ∨ mr = some .auditorGeneral)) ∧
    ((evalArt7Meeting m mr cr maj dec).validConvenerAndChair = .established ↔
        (m = .plenaryMeeting ∨ m = .executiveMeeting) ∧ cr = some .premier) ∧
    ((evalArt7Meeting m mr cr maj dec).validConvenerAndChair = .negated ↔
        (m = .plenaryMeeting ∨ m = .executiveMeeting) ∧ ∃ r, cr = some r ∧ r ≠ .premier) := by
  dsimp only [evalArt7Meeting]
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases m <;> (cases mr with | none => decide | some r1 => cases r1 <;> decide)
  · cases m <;> (cases mr with | none => decide | some r1 => cases r1 <;> decide)
  · cases m <;> (cases cr with | none => decide | some r2 => cases r2 <;> decide)
  · cases m <;> (cases cr with | none => decide | some r2 => cases r2 <;> decide)

/-- 第 7 条全输出全称定理二（含跨条第 8 条第 4 款对照）：
重大问题合法讨论决定充要条件，且总理办公会议/专题会议绝不能替代全体或常务会议决定重大问题。 -/
theorem art7_major_issue_procedure_iff
    (m : CouncilMeetingKind) (mr cr : Option MemberRole) (maj dec : FactStatus) :
    ((evalArt7Meeting m mr cr maj dec).majorIssueProcedureValid = .established ↔
        maj = .negated ∨
        ((m = .plenaryMeeting ∨ m = .executiveMeeting) ∧ dec = .established)) ∧
    ((evalArt7Meeting m mr cr maj dec).majorIssueProcedureValid = .negated ↔
        maj = .established ∧
        (m = .premierOfficeMeeting ∨ m = .specialMeeting ∨ dec = .negated)) := by
  dsimp only [evalArt7Meeting]
  cases m <;> cases maj <;> cases dec <;> decide

/-- 第 8 条第 1、2 款明列的会议主要任务类别。 -/
@[legal_model, legal_non_action] inductive MeetingTaskKind where
  | govWorkReport
  | economicSocialPlan
  | majorWorkDeployment
  | draftLawDiscussion
  | draftAdminRegDeliberation
  | importantMatterCirculateOrDecide
  deriving DecidableEq, Repr

@[legal_model] def art8p1PlenaryTasks : LegalModel (List MeetingTaskKind) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 8 "1"
      "国务院全体会议的主要任务是讨论决定政府工作报告、国民经济和社会发展规划等国务院工作中的重大事项，部署国务院的重要工作。")
    "第 8 条第 1 款明列国务院全体会议的三大任务维度：政府工作报告、国民经济和社会发展规划等重大事项以及部署重要工作。"
    "原文含“等”字保留开放性，此处精确绑定明列核心任务项。"
    [.govWorkReport, .economicSocialPlan, .majorWorkDeployment]

@[legal_model] def art8p1PlenaryTasksMapping : EnumerationMapping art8p1PlenaryTasks :=
  art8p1PlenaryTasks.mapAtoms
    [("政府工作报告", .govWorkReport),
     ("国民经济和社会发展规划", .economicSocialPlan),
     ("部署国务院的重要工作", .majorWorkDeployment)]

@[legal_model] def art8p2ExecutiveTasks : LegalModel (List MeetingTaskKind) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 8 "2"
      "国务院常务会议的主要任务是讨论法律草案、审议行政法规草案，讨论、决定、通报国务院工作中的重要事项。")
    "第 8 条第 2 款明列国务院常务会议的三大任务维度：讨论法律草案、审议行政法规草案、讨论决定通报重要事项。"
    "精确区分全体会议（宏观报告规划与总体部署）与常务会议（立法草案审议与重要事项决定通报）的主要任务分工。"
    [.draftLawDiscussion, .draftAdminRegDeliberation, .importantMatterCirculateOrDecide]

@[legal_model] def art8p2ExecutiveTasksMapping : EnumerationMapping art8p2ExecutiveTasks :=
  art8p2ExecutiveTasks.mapAtoms
    [("讨论法律草案", .draftLawDiscussion),
     ("审议行政法规草案", .draftAdminRegDeliberation),
     ("讨论、决定、通报国务院工作中的重要事项", .importantMatterCirculateOrDecide)]

/-- 第 8 条第 1—3 款综合核验输出：任务与会议类型匹配度 + 讨论决定事项及时公布义务（含依法保密例外）。 -/
@[legal_model] structure Art8MeetingAndPublication where
  primaryTaskMatches : FactStatus
  mustPublishTimely : FactStatus
  deriving DecidableEq, Repr

/-- 第 8 条规则：
- `primaryTaskMatches`：按第 1、2 款判定给定任务是否属于该会议的法定主要任务（办公会议/专题会议未规定法定固定任务，保持 `.undetermined`）；
- `mustPublishTimely`：按第 3 款，仅对全体会议与常务会议讨论决定的事项适用强制及时公布义务，且受“除依法需要保密的外”例外阻却；办公会议/专题会议不在第 3 款强制公布明文范围内（返回 `.negated` 表示非第 8 条第 3 款强制公布客体）。 -/
@[legal_model] def evalArt8MeetingAndPublication
    (meeting : CouncilMeetingKind) (task : MeetingTaskKind)
    (decidedByMeeting requiresStatutorySecrecy : FactStatus) : Art8MeetingAndPublication :=
  let taskMatch : FactStatus := match meeting, task with
    | .plenaryMeeting, .govWorkReport
    | .plenaryMeeting, .economicSocialPlan
    | .plenaryMeeting, .majorWorkDeployment => .established
    | .plenaryMeeting, _ => .negated
    | .executiveMeeting, .draftLawDiscussion
    | .executiveMeeting, .draftAdminRegDeliberation
    | .executiveMeeting, .importantMatterCirculateOrDecide => .established
    | .executiveMeeting, _ => .negated
    | .premierOfficeMeeting, _ | .specialMeeting, _ => .undetermined
  let coveredByArt8p3 : FactStatus := match meeting with
    | .plenaryMeeting | .executiveMeeting => .established
    | .premierOfficeMeeting | .specialMeeting => .negated
  let publishDuty : FactStatus :=
    FactStatus.all [coveredByArt8p3, decidedByMeeting, FactStatus.not requiresStatutorySecrecy]
  { primaryTaskMatches := taskMatch
    mustPublishTimely := publishDuty }

@[legal_model] def art8PublicationBinding :
    LegalModel (CouncilMeetingKind → MeetingTaskKind → FactStatus → FactStatus → Art8MeetingAndPublication) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 8 "3"
      "国务院全体会议和国务院常务会议讨论决定的事项，除依法需要保密的外，应当及时公布。")
    "综合刻画第 8 条第 1—2 款会议主要任务分工与第 3 款及时公布义务及依法保密例外。"
    "第 8 条第 3 款强制公布范围仅明列全体会议和常务会议讨论决定的事项，未涵摄第 4 款办公会议/专题会议。"
    evalArt8MeetingAndPublication
    (methods := [.literal, .systematic])
    (supporting := [art8p1PlenaryTasks.asRelatedSupport "第 8 条第 1 款全体会议主要任务。",
                    art8p2ExecutiveTasks.asRelatedSupport "第 8 条第 2 款常务会议主要任务。",
                    art8p4AuxiliaryMeetings.asRelatedSupport "第 8 条第 4 款按需召开会议与第 3 款公布范围对照。"])
    (externalFacts := ["事项是否已由会议讨论决定、是否依法需要保密。"])

/-- 第 8 条全输出全称定理：任务匹配度与及时公布义务（含保密例外及办公/专题会议范围边界）的精确充要条件。 -/
theorem art8_task_and_publication_iff
    (m : CouncilMeetingKind) (t : MeetingTaskKind) (dec sec : FactStatus) :
    ((evalArt8MeetingAndPublication m t dec sec).primaryTaskMatches = .established ↔
        (m = .plenaryMeeting ∧ (t = .govWorkReport ∨ t = .economicSocialPlan ∨ t = .majorWorkDeployment)) ∨
        (m = .executiveMeeting ∧ (t = .draftLawDiscussion ∨ t = .draftAdminRegDeliberation ∨ t = .importantMatterCirculateOrDecide))) ∧
    ((evalArt8MeetingAndPublication m t dec sec).primaryTaskMatches = .negated ↔
        (m = .plenaryMeeting ∧ (t = .draftLawDiscussion ∨ t = .draftAdminRegDeliberation ∨ t = .importantMatterCirculateOrDecide)) ∨
        (m = .executiveMeeting ∧ (t = .govWorkReport ∨ t = .economicSocialPlan ∨ t = .majorWorkDeployment))) ∧
    ((evalArt8MeetingAndPublication m t dec sec).mustPublishTimely = .established ↔
        (m = .plenaryMeeting ∨ m = .executiveMeeting) ∧ dec = .established ∧ sec = .negated) ∧
    ((evalArt8MeetingAndPublication m t dec sec).mustPublishTimely = .negated ↔
        m = .premierOfficeMeeting ∨ m = .specialMeeting ∨ dec = .negated ∨ sec = .established) := by
  cases m <;> cases t <;> cases dec <;> cases sec <;> decide

/-- 第 9 条明列的由总理签署的三类国务院重大行为。 -/
@[legal_model, legal_non_action] inductive PremierSignableAct where
  | adminRegDecisionOrOrder
  | billToNpcOrNpcsc
  | personnelAppointmentOrRemoval
  deriving DecidableEq, Repr

@[legal_model] def art9SignableActs : LegalModel (List PremierSignableAct) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 9 "1"
      "国务院发布的行政法规、决定、命令，向全国人民代表大会或者全国人民代表大会常务委员会提出的议案，任免人员，由总理签署。")
    "第 9 条规定国务院发布的行政法规、决定、命令，向全国人大或常委会提出的议案，以及任免人员三类文书由总理签署。"
    "总理签署为法定形式要件，不替代第 7 条会议讨论决定程序。"
    [.adminRegDecisionOrOrder, .billToNpcOrNpcsc, .personnelAppointmentOrRemoval]

@[legal_model] def art9SignableActsMapping : EnumerationMapping art9SignableActs :=
  art9SignableActs.mapAtoms
    [("国务院发布的行政法规、决定、命令", .adminRegDecisionOrOrder),
     ("向全国人民代表大会或者全国人民代表大会常务委员会提出的议案", .billToNpcOrNpcsc),
     ("任免人员", .personnelAppointmentOrRemoval)]

/-- 第 9 条：核验给定文书的签署人是否符合“由总理签署”的法定要求。 -/
@[legal_model] def isValidArt9Signing
    (act : PremierSignableAct) (signer : Option MemberRole) (isStateCouncilAct : FactStatus) : FactStatus :=
  let signerOk : FactStatus := match signer with
    | some .premier => .established
    | some _ => .negated
    | none => .undetermined
  let actOk : FactStatus := match act with
    | .adminRegDecisionOrOrder | .billToNpcOrNpcsc | .personnelAppointmentOrRemoval => isStateCouncilAct
  FactStatus.and actOk signerOk

@[legal_model] def art9SigningBinding :
    LegalModel (PremierSignableAct → Option MemberRole → FactStatus → FactStatus) :=
  art9SignableActs.withExpected isValidArt9Signing
    "属于第 9 条所列国务院三类法定文书且由总理签署时符合签署要件；非总理签署为否定，签署人或文书归属未核定保持未决。"

/-- 第 9 条全称定理：总理签署要件的成立与否定充要条件。 -/
theorem art9_premier_signing_iff
    (act : PremierSignableAct) (signer : Option MemberRole) (isAct : FactStatus) :
    (isValidArt9Signing act signer isAct = .established ↔
        isAct = .established ∧ signer = some .premier) ∧
    (isValidArt9Signing act signer isAct = .negated ↔
        isAct = .negated ∨ ∃ r, signer = some r ∧ r ≠ .premier) := by
  cases act <;> cases isAct <;>
    (cases signer with
     | none => decide
     | some r => cases r <;> decide)

/-! ## 五、秘书长、副秘书长与办公厅（第 10 条） -/

/-- 第 10 条三款结构化职责核验输出。 -/
@[legal_model] structure Art10SecretariatCheck where
  dailyWorkAuthorityValid : FactStatus
  deputyAssistanceValid : FactStatus
  generalOfficeLeadershipValid : FactStatus
  deriving DecidableEq, Repr

/-- 第 10 条规则：
- 第 1 款：秘书长在总理领导下处理国务院日常工作（须职务为秘书长且处于总理领导下）；
- 第 2 款：副秘书长若干人（人数 ≥ 1）协助秘书长工作；
- 第 3 款：国务院设立办公厅，由秘书长领导（须已设立办公厅且由秘书长领导）。 -/
@[legal_model] def evalArt10Secretariat
    (dailyWorkHandler : Option MemberRole) (underPremierLeadership : FactStatus)
    (deputySecGenCount : Option Nat) (assistsSecretaryGeneral : FactStatus)
    (generalOfficeEstablished : FactStatus) (officeLeader : Option MemberRole) : Art10SecretariatCheck :=
  let handlerOk : FactStatus := match dailyWorkHandler with
    | some .secretaryGeneral => .established
    | some _ => .negated
    | none => .undetermined
  let deputyCountOk : FactStatus := match deputySecGenCount with
    | some n => FactStatus.ofBool (decide (1 ≤ n))
    | none => .undetermined
  let officeLeaderOk : FactStatus := match officeLeader with
    | some .secretaryGeneral => .established
    | some _ => .negated
    | none => .undetermined
  { dailyWorkAuthorityValid := FactStatus.and handlerOk underPremierLeadership
    deputyAssistanceValid := FactStatus.and deputyCountOk assistsSecretaryGeneral
    generalOfficeLeadershipValid := FactStatus.and generalOfficeEstablished officeLeaderOk }

@[legal_model] def art10SecretariatBinding :
    LegalModel (Option MemberRole → FactStatus → Option Nat → FactStatus → FactStatus → Option MemberRole → Art10SecretariatCheck) :=
  LegalModel.literal
    (stateCouncilOrgFamily.source .revised2024 10 "1"
      "国务院秘书长在总理领导下，负责处理国务院的日常工作。")
    "第 10 条三款明确秘书长在总理领导下处理日常工作、设副秘书长若干人协助秘书长、设办公厅由秘书长领导。"
    "副秘书长“若干人”原文未设上界，模型仅要求已核定设岗时人数 ≥ 1，与第 12、13 条法定区间形成对照。"
    evalArt10Secretariat
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨stateCouncilOrgFamily.source .revised2024 10 "2" "国务院设副秘书长若干人，协助秘书长工作。",
       .relatedProvision, "第 10 条第 2 款副秘书长设置与协助职责。"⟩,
      ⟨stateCouncilOrgFamily.source .revised2024 10 "3" "国务院设立办公厅，由秘书长领导。",
       .relatedProvision, "第 10 条第 3 款办公厅设立与秘书长领导关系。"⟩])
    (externalFacts := ["实际履职人员职务、是否处于总理领导下、副秘书长实有人数及办公厅设置情况。"])

/-- 第 10 条全输出全称定理一：第 1 款日常工作处理权与第 3 款办公厅领导权充要条件。 -/
theorem art10_daily_work_and_office_iff
    (h : Option MemberRole) (up : FactStatus) (dc : Option Nat)
    (asg est : FactStatus) (ol : Option MemberRole) :
    ((evalArt10Secretariat h up dc asg est ol).dailyWorkAuthorityValid = .established ↔
        h = some .secretaryGeneral ∧ up = .established) ∧
    ((evalArt10Secretariat h up dc asg est ol).dailyWorkAuthorityValid = .negated ↔
        (∃ r, h = some r ∧ r ≠ .secretaryGeneral) ∨ up = .negated) ∧
    ((evalArt10Secretariat h up dc asg est ol).generalOfficeLeadershipValid = .established ↔
        est = .established ∧ ol = some .secretaryGeneral) ∧
    ((evalArt10Secretariat h up dc asg est ol).generalOfficeLeadershipValid = .negated ↔
        est = .negated ∨ ∃ r, ol = some r ∧ r ≠ .secretaryGeneral) := by
  dsimp only [evalArt10Secretariat]
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases h with | none => cases up <;> decide | some r1 => cases r1 <;> cases up <;> decide
  · cases h with | none => cases up <;> decide | some r1 => cases r1 <;> cases up <;> decide
  · cases ol with | none => cases est <;> decide | some r2 => cases r2 <;> cases est <;> decide
  · cases ol with | none => cases est <;> decide | some r2 => cases r2 <;> cases est <;> decide

/-- 第 10 条全输出全称定理二：第 2 款副秘书长协助要件充要条件（人数 0 否定、≥ 1 且协助成立）。 -/
theorem art10_deputy_assistance_iff
    (h : Option MemberRole) (up : FactStatus) (dc : Option Nat)
    (asg est : FactStatus) (ol : Option MemberRole) :
    ((evalArt10Secretariat h up dc asg est ol).deputyAssistanceValid = .established ↔
        (∃ n, dc = some n ∧ 1 ≤ n) ∧ asg = .established) ∧
    ((evalArt10Secretariat h up dc asg est ol).deputyAssistanceValid = .negated ↔
        dc = some 0 ∨ asg = .negated) := by
  cases dc with
  | none => cases asg <;> simp [evalArt10Secretariat, FactStatus.and]
  | some n =>
    cases n with
    | zero => cases asg <;> simp [evalArt10Secretariat, FactStatus.ofBool, FactStatus.and]
    | succ k =>
      have hk : 1 ≤ k + 1 := Nat.succ_le_succ (Nat.zero_le k)
      cases asg <;> simp [evalArt10Secretariat, FactStatus.ofBool, FactStatus.and, hk]

end CnLaw.Semantics.Constitutional.StateCouncilOrg
