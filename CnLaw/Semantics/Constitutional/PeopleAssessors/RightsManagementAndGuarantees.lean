import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国人民陪审员法》权利义务、履职管理与经费保障（第1至4、12、17、18、20、24至26、28至32条）

## 法源与版别
- 法律标识：`cn_02_044`（2018 年 4 月 27 日第十三届全国人大常委会第二次会议通过、公布并施行）。
- 文本核对：与仓内固定官方语料 `corpus/national/cn_02_044/articles/` 逐字一致。
- 与同目录既有模块分工：本模块补齐第 1–4、12、17、18、20、24–26、28–32 条（共 16 条）；
  第 5–11、13、27 条见 `SelectionRemoval`，第 14–16、19、21–23 条见 `Panel`（第 22 条表决算术复用 `PublicOffice.Deliberation`），三模块合并覆盖全法 32 / 32 条。

## 核心规则与诚实边界
1. **第 17 条当事人申请主体不对称**：一审中仅刑事案件**被告人**、民事案件**原告或被告**、行政案件**原告**可申请人民陪审员参加合议庭审判；行政案件被告与刑事非被告人不享有本条申请资格，且法院保留“可以决定”的裁量权。
2. **第 20 条审判长指引义务与不得妨碍独立判断禁令并行**：审判长履行指引、提示和评议解释义务的同时，不得妨碍人民陪审员对案件的独立判断。
3. **第 24 条年度参审案件数量上限边界**：精确刻画已参审件数与法院公告年度上限之间的 `count ≤ cap` 边界，上限未定时保持未决。上限已定时，确认未公告或件数超限均予否定。上限为零时多一件即超限。
4. **第 32 条施行日与废止同步边界**：采用 `CnLaw.TimePeriod.Ymd` 精确刻画 2018 年 4 月 27 日公布施行日及 2004 年 8 月 28 日全国人大常委会决定的同步废止边界，日期缺失或非法公历日期均保持 fail-closed 未决。
5. **上游抽取边界与 N-fidelity 缺陷诚实保留**：
   - 第 25 条第 1 款 `i_35[0]` 将“由基层人民法院会同司法行政机关负责”标为权限（`.power`）而非义务；
   - 第 26 条 `i_37[0]` 将“对于……的人民陪审员”受表彰对象置入主体字段 `who`；
   - 第 31 条第 1 款 `i_46[0]` 省略“列入人民法院和司法行政机关业务经费”，第 32 条 `i_47[1]` 省略“2004年8月28日第十届全国人民代表大会常务委员会第十一次会议通过的”。
   上述四处均按诚实核验原则保留完整原文字符映射，不构造误导性投影或掩盖上游省略。
-/

namespace CnLaw.Semantics.Constitutional.PeopleAssessors.RightsManagementAndGuarantees

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel CnLaw.TimePeriod

/-! ## 总则：立法目的、基本权利义务与履职保护（第1至4条） -/

/-- 第 1 条：保障公民依法参加审判活动、促进司法公正、提升司法公信三项立法目的。 -/
@[legal_model] def art1PurposeModel : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 1) "1"
    "为了保障公民依法参加审判活动，促进司法公正，提升司法公信，制定本法。").literalModel
    "本法三项立法目的呈合取结构：保障公民依法参审、促进司法公正与提升司法公信。"
    "属总则目的条款，不替代具体选任或组庭要件。"
    (fun guaranteeParticipation promoteFairness enhanceCredibility =>
      FactStatus.all [guaranteeParticipation, promoteFairness, enhanceCredibility])
    (externalFacts := ["制度落实是否符合本条三项立法目的。"])

theorem art1_purpose_iff (p f c : FactStatus) :
    (art1PurposeModel.expected p f c = .established ↔
      p = .established ∧ f = .established ∧ c = .established) ∧
    (art1PurposeModel.expected p f c = .negated ↔
      p = .negated ∨ f = .negated ∨ c = .negated) := by
  cases p <;> cases f <;> cases c <;> decide

/-- 第 2 条：公民依法担任陪审员的权利义务与除法律另有规定外同法官同等权利。 -/
@[legal_model] def art2EqualStatusModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 2) "1"
    "公民有依法担任人民陪审员的权利和义务。").literalModel
    "第一项核对公民依法担任人民陪审员的资格基础；第二项核对依法产生且参加审判活动的人民陪审员在无“法律另有规定”例外时与法官享有同等权利。"
    "如第22条七人合议庭法律适用不参加表决即属“法律另有规定”。"
    (fun isCitizen appointedByThisLaw participatesInTrial statutoryException =>
      (isCitizen, FactStatus.all [appointedByThisLaw, participatesInTrial, statutoryException.not]))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 2) "2"
        "人民陪审员依照本法产生，依法参加人民法院的审判活动，除法律另有规定外，同法官有同等权利。") "第2条第2款规定除法律另有规定外同法官有同等权利。"])
    (externalFacts := ["是否属中国公民、是否依照本法产生、是否依法参加审判活动及是否存在法律另有规定例外。"])

theorem art2_equal_status_iff (cit app part exc : FactStatus) :
    ((art2EqualStatusModel.expected cit app part exc).1 = .established ↔ cit = .established) ∧
    ((art2EqualStatusModel.expected cit app part exc).2 = .established ↔
      app = .established ∧ part = .established ∧ exc = .negated) ∧
    ((art2EqualStatusModel.expected cit app part exc).2 = .negated ↔
      app = .negated ∨ part = .negated ∨ exc = .established) := by
  cases cit <;> cases app <;> cases part <;> cases exc <;> decide

/-- 第 3 条：第 1 款三项明列权利与第 2 款四项履职义务合取核验。 -/
@[legal_model] structure Art3ConductFacts where
  participateRight : FactStatus
  independentOpinionRight : FactStatus
  dutyGuaranteeRight : FactStatus
  faithfulDuty : FactStatus
  keepTrialSecrets : FactStatus
  observeJudicialEtiquette : FactStatus
  upholdJudicialImage : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art3RightsAndDutiesModel :
    LegalModel (Art3ConductFacts → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 3) "1"
    "人民陪审员依法享有参加审判活动、独立发表意见、获得履职保障等权利。").literalModel
    "第一项核对三项明列权利是否同时落实；第二项核对忠实履职、保守审判秘密、注重司法礼仪、维护司法形象四项义务是否同时履行。"
    "第1款含“等权利”开放后缀，不排除法律规定的其他权利。"
    (fun f =>
      (FactStatus.all [f.participateRight, f.independentOpinionRight, f.dutyGuaranteeRight],
       FactStatus.all [f.faithfulDuty, f.keepTrialSecrets, f.observeJudicialEtiquette, f.upholdJudicialImage]))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 3) "2"
        "人民陪审员应当忠实履行审判职责，保守审判秘密，注重司法礼仪，维护司法形象。") "第3条第2款规定四项履职义务。"])
    (externalFacts := ["三项明列权利保障状态及四项履职义务遵守状态。"])

theorem art3_rights_and_duties_iff (f : Art3ConductFacts) :
    ((art3RightsAndDutiesModel.expected f).1 = .established ↔
      f.participateRight = .established ∧ f.independentOpinionRight = .established ∧
      f.dutyGuaranteeRight = .established) ∧
    ((art3RightsAndDutiesModel.expected f).2 = .established ↔
      f.faithfulDuty = .established ∧ f.keepTrialSecrets = .established ∧
      f.observeJudicialEtiquette = .established ∧ f.upholdJudicialImage = .established) := by
  cases f with
  | mk r1 r2 r3 d1 d2 d3 d4 =>
    constructor
    · cases r1 <;> cases r2 <;> cases r3 <;>
        simp [art3RightsAndDutiesModel, SourceText.literalModel, LegalModel.literal, FactStatus.all, FactStatus.and]
    · cases d1 <;> cases d2 <;> cases d3 <;> cases d4 <;>
        simp [art3RightsAndDutiesModel, SourceText.literalModel, LegalModel.literal, FactStatus.all, FactStatus.and]

/-- 第 4 条：法律保护（第 1 款）、人民法院保障履职（第 2 款）及所在单位/基层群众性自治组织保障参审（第 3 款）。 -/
@[legal_model] def art4ProtectionDutiesModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 4) "1"
    "人民陪审员依法参加审判活动，受法律保护。").literalModel
    "分别输出：依法参审触发受法律保护、人民法院保障履职义务履行状态、以及所在单位或户籍/经常居住地基层群众性自治组织保障参审义务履行状态。"
    "三类保障主体分款独立核验。"
    (fun lawfulParticipation courtEnsuresDuty unitOrGrassrootsEnsures =>
      (lawfulParticipation,
       lawfulParticipation.and courtEnsuresDuty,
       lawfulParticipation.and unitOrGrassrootsEnsures))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 4) "2"
        "人民法院应当依法保障人民陪审员履行审判职责。") "第4条第2款规定人民法院保障职责。",
       .related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 4) "3"
        "人民陪审员所在单位、户籍所在地或者经常居住地的基层群众性自治组织应当依法保障人民陪审员参加审判活动。") "第4条第3款规定所在单位与基层群众性自治组织保障义务。"])
    (externalFacts := ["是否依法参审、法院保障情况及单位或基层群众性自治组织保障情况。"])

theorem art4_protection_duties_iff (p ct ug : FactStatus) :
    ((art4ProtectionDutiesModel.expected p ct ug).1 = .established ↔ p = .established) ∧
    ((art4ProtectionDutiesModel.expected p ct ug).2.1 = .established ↔
      p = .established ∧ ct = .established) ∧
    ((art4ProtectionDutiesModel.expected p ct ug).2.2 = .established ↔
      p = .established ∧ ug = .established) := by
  cases p <;> cases ct <;> cases ug <;> decide

/-! ## 就职宣誓、当事人申请、回避与审判长指引（第12、17、18、20条） -/

/-- 第 12 条：经人大常委会任命后应当公开就职宣誓，宣誓仪式由基层人民法院会同司法行政机关组织。 -/
@[legal_model] def art12PublicOathModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 12) "1"
    "人民陪审员经人民代表大会常务委员会任命后，应当公开进行就职宣誓。宣誓仪式由基层人民法院会同司法行政机关组织。").literalModel
    "第一项判断就职宣誓义务是否已由人大常委会任命触发；第二项核验是否由基层人民法院会同司法行政机关组织并已完成公开就职宣誓。"
    "仅核对法定宣誓程序，不推定宣誓词文本。"
    (fun appointedByStandingCommittee jointOrganized publicOathTaken =>
      (appointedByStandingCommittee,
       FactStatus.all [appointedByStandingCommittee, jointOrganized, publicOathTaken]))
    (externalFacts := ["是否已获人大常委会任命、是否由基层法院会同司法行政机关组织及是否公开就职宣誓。"])

theorem art12_public_oath_iff (app org oath : FactStatus) :
    ((art12PublicOathModel.expected app org oath).1 = .established ↔ app = .established) ∧
    ((art12PublicOathModel.expected app org oath).2 = .established ↔
      app = .established ∧ org = .established ∧ oath = .established) ∧
    ((art12PublicOathModel.expected app org oath).2 = .negated ↔
      app = .negated ∨ org = .negated ∨ oath = .negated) := by
  cases app <;> cases org <;> cases oath <;> decide

/-- 第 17 条案件类别。 -/
@[legal_model, legal_non_action] inductive FirstInstanceCaseKind where
  | criminal
  | civil
  | administrative
  deriving DecidableEq, Repr

@[legal_model] def art17CaseKindsModel : LegalModel (List FirstInstanceCaseKind) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 17) "1"
    "第一审刑事案件被告人、民事案件原告或者被告、行政案件原告").literalModel
    "第17条明列第一审刑事案件、民事案件、行政案件三类适用案件。"
    "仅核对第17条案件类别，申请资格规则见 `art17PartyApplicationModel`。"
    [.criminal, .civil, .administrative]

@[legal_model] def art17CaseKindsMapping : EnumerationMapping art17CaseKindsModel :=
  art17CaseKindsModel.mapAtoms
    [("刑事案件", .criminal),
     ("民事案件", .civil),
     ("行政案件", .administrative)]

/-- 第 17 条诉讼角色（原告与被告两类基本诉讼地位；刑事与行政案件仅分别限定于被告人或原告）。 -/
@[legal_model, legal_non_action] inductive PartyRole where
  | plaintiff
  | defendant
  deriving DecidableEq, Repr

@[legal_model] def art17PartyRolesModel : LegalModel (List PartyRole) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 17) "1"
    "民事案件原告或者被告").literalModel
    "第17条按原告与被告两类诉讼地位区分三类一审案件的申请资格。"
    "仅核对第17条两类诉讼地位词项，申请资格不对称规则见 `art17PartyApplicationModel`。"
    [.plaintiff, .defendant]

@[legal_model] def art17PartyRolesMapping : EnumerationMapping art17PartyRolesModel :=
  art17PartyRolesModel.mapAtoms
    [("原告", .plaintiff),
     ("被告", .defendant)]

/-- 第 17 条：当事人申请由人民陪审员参加合议庭审判的资格审查与法院裁量决定。 -/
@[legal_model] def art17PartyApplicationModel :
    LegalModel (FactStatus → FirstInstanceCaseKind → PartyRole → FactStatus → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 17) "1"
    "第一审刑事案件被告人、民事案件原告或者被告、行政案件原告申请由人民陪审员参加合议庭审判的，人民法院可以决定由人民陪审员和法官组成合议庭审判。").literalModel
    "第一项判断申请人是否具备本条法定申请资格（仅限一审刑事被告人、民事原被告、行政原告）；第二项判断触发法院“可以决定”组成合议庭裁量权的前提。"
    "明确区分行政案件被告与刑事非被告人不享有本条申请权；“可以决定”属法院裁量，非强制必组。"
    (fun isFirstInstance kind role applied =>
      let eligible : FactStatus := match kind, role with
        | .criminal, .defendant => .established
        | .civil, .plaintiff => .established
        | .civil, .defendant => .established
        | .administrative, .plaintiff => .established
        | _, _ => .negated
      let standing := isFirstInstance.and eligible
      (standing, standing.and applied))
    (externalFacts := ["是否属第一审案件、案件类型、申请人诉讼角色及是否提出申请。"])

theorem art17_party_application_asymmetry (fi app : FactStatus) (k : FirstInstanceCaseKind) (r : PartyRole) :
    ((art17PartyApplicationModel.expected fi k r app).1 = .established ↔
      fi = .established ∧
        ((k = .criminal ∧ r = .defendant) ∨
         (k = .civil ∧ (r = .plaintiff ∨ r = .defendant)) ∨
         (k = .administrative ∧ r = .plaintiff))) ∧
    ((art17PartyApplicationModel.expected fi k r app).2 = .established ↔
      (art17PartyApplicationModel.expected fi k r app).1 = .established ∧ app = .established) ∧
    (art17PartyApplicationModel.expected .established .administrative .defendant app).1 = .negated ∧
    (art17PartyApplicationModel.expected .established .criminal .plaintiff app).1 = .negated := by
  cases fi <;> cases k <;> cases r <;> cases app <;> decide

/-- 第 18 条：人民陪审员的回避适用审判人员回避的法律规定。 -/
@[legal_model] def art18RecusalModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 18) "1"
    "人民陪审员的回避，适用审判人员回避的法律规定。").literalModel
    "本条转引审判人员回避规定。个案输出核对本案参审身份与法定回避事由是否同时成立。"
    "事由由外部核定，待核不影响规范转引本身，不输出回避决定。"
    (fun isAssessorInCase judicialRecusalGround => isAssessorInCase.and judicialRecusalGround)
    (externalFacts := ["是否属本案参审人民陪审员及是否具备审判人员法定回避事由。"])

theorem art18_recusal_iff (a g : FactStatus) :
    (art18RecusalModel.expected a g = .established ↔ a = .established ∧ g = .established) ∧
    (art18RecusalModel.expected a g = .negated ↔ a = .negated ∨ g = .negated) := by
  cases a <;> cases g <;> decide

/-- 第 20 条：审判长指引提示与评议解释说明义务，同时严禁妨碍人民陪审员对案件的独立判断。 -/
@[legal_model] structure Art20GuidanceInput where
  guidanceAndPromptsGiven : FactStatus
  interferesWithIndependence : FactStatus
  inDeliberation : FactStatus
  explainedFactEvidenceLaw : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art20PresidingJudgeGuidanceModel :
    LegalModel (Art20GuidanceInput → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 20) "1"
    "审判长应当履行与案件审判相关的指引、提示义务，但不得妨碍人民陪审员对案件的独立判断。").literalModel
    "第一项核验第1款审判长合规履职（既履行指引提示义务又未妨碍独立判断）；第二项核验合议庭评议案件时第2款就事实认定、证据规则、法律规定等事项的必要解释说明义务。"
    "若存在妨碍独立判断行为，即使履行指引提示，第1款合规性仍为否定。"
    (fun i =>
      (i.guidanceAndPromptsGiven.and i.interferesWithIndependence.not,
       if i.inDeliberation = .established then i.explainedFactEvidenceLaw else .undetermined))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 20) "2"
        "合议庭评议案件，审判长应当对本案中涉及的事实认定、证据规则、法律规定等事项及应当注意的问题，向人民陪审员进行必要的解释和说明。") "第20条第2款规定评议阶段的解释和说明义务。"])
    (externalFacts := ["是否履行指引提示、是否妨碍独立判断、是否处于评议阶段及是否进行必要解释说明。"])

theorem art20_presiding_guidance_iff (i : Art20GuidanceInput) :
    ((art20PresidingJudgeGuidanceModel.expected i).1 = .established ↔
      i.guidanceAndPromptsGiven = .established ∧ i.interferesWithIndependence = .negated) ∧
    ((art20PresidingJudgeGuidanceModel.expected i).1 = .negated ↔
      i.guidanceAndPromptsGiven = .negated ∨ i.interferesWithIndependence = .established) ∧
    ((art20PresidingJudgeGuidanceModel.expected i).2 = .established ↔
      i.inDeliberation = .established ∧ i.explainedFactEvidenceLaw = .established) := by
  cases i with
  | mk g inf del exp => cases g <;> cases inf <;> cases del <;> cases exp <;> decide

/-! ## 年度参审上限、日常管理培训、表彰奖励与人身经费保障（第24至26、28至32条） -/

/-- 第 24 条：人民法院结合本辖区实际合理确定年度参审案件数量上限并公告，单名陪审员不得突破公告上限。 -/
@[legal_model] def art24AnnualCaseCapModel :
    LegalModel (Option Nat → Nat → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 24) "1"
    "人民法院应当结合本辖区实际情况，合理确定每名人民陪审员年度参加审判案件的数量上限，并向社会公告。").literalModel
    "上限已核定且已向社会公告时，按 `annualCaseCount ≤ cap` 判定未超限；上限未定时未决。已定时未公告或超限均否定，公告待核且未超限时未决。"
    "具体上限数值由各地法院结合辖区实际合理确定，本模型仅核边界关系与公告义务。"
    (fun cap? annualCaseCount publiclyAnnounced =>
      match cap? with
      | none => .undetermined
      | some cap => publiclyAnnounced.and (FactStatus.ofBool (decide (annualCaseCount ≤ cap))))
    (externalFacts := ["法院确定的年度参审上限、该陪审员本年度已参审件数及上限是否向社会公告。"])

theorem art24_annual_case_cap_iff (cap count : Nat) (ann : FactStatus) :
    (art24AnnualCaseCapModel.expected (some cap) count ann = .established ↔
      ann = .established ∧ count ≤ cap) ∧
    (art24AnnualCaseCapModel.expected (some cap) count ann = .negated ↔
      ann = .negated ∨ cap < count) ∧
    art24AnnualCaseCapModel.expected none count ann = .undetermined := by
  by_cases h : count ≤ cap
  · cases ann <;> simp [art24AnnualCaseCapModel, SourceText.literalModel, LegalModel.literal, h,
      FactStatus.ofBool, FactStatus.and] <;> omega
  · cases ann <;> simp [art24AnnualCaseCapModel, SourceText.literalModel, LegalModel.literal, h,
      FactStatus.ofBool, FactStatus.and] <;> omega

/-- 第 25 条：日常管理（第 1 款，基层法院会同司法行政机关）及有计划培训与按要求参训（第 2 款）。 -/
@[legal_model] def art25ManagementAndTrainingModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 25) "1"
    "人民陪审员的培训、考核和奖惩等日常管理工作，由基层人民法院会同司法行政机关负责。").literalModel
    "分别核验：基层法院会同司法行政机关负责日常管理、对陪审员有计划开展培训，以及人民陪审员按照要求参加培训三项义务。"
    "三项义务主体分属管理机关与陪审员本人。"
    (fun jointDailyMgmt plannedTraining assessorAttends =>
      (jointDailyMgmt, jointDailyMgmt.and plannedTraining, assessorAttends))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 25) "2"
        "对人民陪审员应当有计划地进行培训。人民陪审员应当按照要求参加培训。") "第25条第2款规定有计划培训与参训义务。"])
    (externalFacts := ["是否由基层法院会同司法行政机关负责日常管理、是否有计划培训及陪审员是否按要求参训。"])

theorem art25_management_and_training_iff (m p a : FactStatus) :
    ((art25ManagementAndTrainingModel.expected m p a).1 = .established ↔ m = .established) ∧
    ((art25ManagementAndTrainingModel.expected m p a).2.1 = .established ↔
      m = .established ∧ p = .established) ∧
    ((art25ManagementAndTrainingModel.expected m p a).2.2 = .established ↔ a = .established) := by
  cases m <;> cases p <;> cases a <;> decide

/-- 第 26 条：在审判工作中有显著成绩或者有其他突出事迹的人民陪审员，依照有关规定给予表彰和奖励。 -/
@[legal_model] def art26CommendationModel : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 26) "1"
    "对于在审判工作中有显著成绩或者有其他突出事迹的人民陪审员，依照有关规定给予表彰和奖励。").literalModel
    "属人民陪审员且在审判工作中有显著成绩或者有其他突出事迹（二者析取），触发依照有关规定给予表彰和奖励。"
    "具体表彰级别与奖励标准依有关规定另核。"
    (fun isAssessor notableAchievement otherOutstandingDeed =>
      isAssessor.and (notableAchievement.or otherOutstandingDeed))
    (externalFacts := ["陪审员身份、审判工作显著成绩或其他突出事迹。"])

theorem art26_commendation_iff (a n o : FactStatus) :
    (art26CommendationModel.expected a n o = .established ↔
      a = .established ∧ (n = .established ∨ o = .established)) ∧
    (art26CommendationModel.expected a n o = .negated ↔
      a = .negated ∨ (n = .negated ∧ o = .negated)) := by
  cases a <;> cases n <;> cases o <;> decide

/-- 第 28 条：人身和住所安全保护、禁止对陪审员及其近亲属打击报复以及三类侵害行为的法律责任。 -/
@[legal_model] structure Art28ConductInput where
  targetsAssessorOrCloseRelative : FactStatus
  retaliates : FactStatus
  retaliatoryFraming : FactStatus
  insultsOrDefames : FactStatus
  violentlyInfringes : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art28ConductModel :
    LegalModel (Art28ConductInput → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 28) "1"
    "人民陪审员的人身和住所安全受法律保护。任何单位和个人不得对人民陪审员及其近亲属打击报复。").literalModel
    "第一项判断打击报复禁令触发；第二项判断报复陷害、侮辱诽谤或暴力侵害人民陪审员及其近亲属任一行为触发依法追究法律责任。"
    "首句安全保障指向本人。禁令及追责保护本人和近亲属，打击报复和报复陷害分别核定。"
    (fun i =>
      let act := FactStatus.any [i.retaliatoryFraming, i.insultsOrDefames, i.violentlyInfringes]
      (i.targetsAssessorOrCloseRelative.and i.retaliates,
       i.targetsAssessorOrCloseRelative.and act))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 28) "2"
        "对报复陷害、侮辱诽谤、暴力侵害人民陪审员及其近亲属的，依法追究法律责任。") "第28条第2款规定三类侵害行为的法律责任。"])
    (externalFacts := ["侵害对象是否为陪审员或其近亲属，是否打击报复及是否实施报复陷害、侮辱诽谤或暴力侵害。"])

theorem art28_conduct_iff (i : Art28ConductInput) :
    ((art28ConductModel.expected i).1 = .established ↔
      i.targetsAssessorOrCloseRelative = .established ∧ i.retaliates = .established) ∧
    ((art28ConductModel.expected i).1 = .negated ↔
      i.targetsAssessorOrCloseRelative = .negated ∨ i.retaliates = .negated) ∧
    ((art28ConductModel.expected i).2 = .established ↔
      i.targetsAssessorOrCloseRelative = .established ∧
      (i.retaliatoryFraming = .established ∨ i.insultsOrDefames = .established ∨
       i.violentlyInfringes = .established)) ∧
    ((art28ConductModel.expected i).2 = .negated ↔
      i.targetsAssessorOrCloseRelative = .negated ∨
      (i.retaliatoryFraming = .negated ∧ i.insultsOrDefames = .negated ∧
       i.violentlyInfringes = .negated)) := by
  simp [art28ConductModel, SourceText.literalModel, LegalModel.literal,
    FactStatus.any, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 兼容原四字段接口。共用字段只表示两项事实分别核实后相同的状态。 -/
@[legal_model] structure Art28RetaliationInput where
  targetsAssessorOrCloseRelative : FactStatus
  retaliatesOrFrames : FactStatus
  insultsOrDefames : FactStatus
  violentlyInfringes : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art28SecurityAndLiabilityModel :
    LegalModel (Art28RetaliationInput → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 28) "1"
    "人民陪审员的人身和住所安全受法律保护。任何单位和个人不得对人民陪审员及其近亲属打击报复。").literalModel
    "沿用旧接口，仅表示打击报复与报复陷害经分别核定后状态相同的情形。"
    "两者状态不同时使用 art28ConductModel，不得由一项推断另一项。"
    (fun i => art28ConductModel.expected
      ⟨i.targetsAssessorOrCloseRelative, i.retaliatesOrFrames, i.retaliatesOrFrames,
       i.insultsOrDefames, i.violentlyInfringes⟩)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 28) "2"
        "对报复陷害、侮辱诽谤、暴力侵害人民陪审员及其近亲属的，依法追究法律责任。") "第28条第2款规定三类侵害行为的法律责任。"])
    (externalFacts := ["侵害对象是否为陪审员或其近亲属，打击报复与报复陷害的共同核定状态及是否实施侮辱诽谤或暴力侵害。"])

theorem art28_security_and_liability_iff (i : Art28RetaliationInput) :
    ((art28SecurityAndLiabilityModel.expected i).1 = .established ↔
      i.targetsAssessorOrCloseRelative = .established ∧ i.retaliatesOrFrames = .established) ∧
    ((art28SecurityAndLiabilityModel.expected i).2 = .established ↔
      i.targetsAssessorOrCloseRelative = .established ∧
      (i.retaliatesOrFrames = .established ∨ i.insultsOrDefames = .established ∨
       i.violentlyInfringes = .established)) ∧
    ((art28SecurityAndLiabilityModel.expected i).2 = .negated ↔
      i.targetsAssessorOrCloseRelative = .negated ∨
      (i.retaliatesOrFrames = .negated ∧ i.insultsOrDefames = .negated ∧
       i.violentlyInfringes = .negated)) := by
  have h := art28_conduct_iff
    ⟨i.targetsAssessorOrCloseRelative, i.retaliatesOrFrames, i.retaliatesOrFrames,
     i.insultsOrDefames, i.violentlyInfringes⟩
  exact ⟨h.1, h.2.2⟩

/-- 第 29 条：参审期间所在单位不得克扣或变相克扣工资、奖金及其他福利待遇，违法时基层法院应当及时提出纠正意见。 -/
@[legal_model] def art29EmployerProtectionModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "1"
    "人民陪审员参加审判活动期间，所在单位不得克扣或者变相克扣其工资、奖金及其他福利待遇。").literalModel
    "第一项判断所在单位在参审期间实施直接或变相克扣待遇触发违禁；第二项判断违禁成立时基层法院应当及时向所在单位或其主管部门、上级部门提出纠正意见。"
    "覆盖直接克扣与变相克扣两种情形。"
    (fun duringTrial directDeduction disguisedDeduction =>
      let breach := duringTrial.and (directDeduction.or disguisedDeduction)
      (breach, breach))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "2"
        "人民陪审员所在单位违反前款规定的，基层人民法院应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见。") "第29条第2款规定基层法院及时提出纠正意见义务。"])
    (externalFacts := ["是否处于参审期间及所在单位是否直接或变相克扣工资、奖金或其他福利待遇。"])

theorem art29_employer_protection_iff (d dir dis : FactStatus) :
    ((art29EmployerProtectionModel.expected d dir dis).1 = .established ↔
      d = .established ∧ (dir = .established ∨ dis = .established)) ∧
    ((art29EmployerProtectionModel.expected d dir dis).1 = .negated ↔
      d = .negated ∨ (dir = .negated ∧ dis = .negated)) ∧
    (art29EmployerProtectionModel.expected d dir dis).2 =
      (art29EmployerProtectionModel.expected d dir dis).1 := by
  cases d <;> cases dir <;> cases dis <;> decide

/-- 对同一单位的同次克扣，逐一核查基层法院是否已及时向相应对象提出纠正意见。 -/
@[legal_model] def art29CorrectionOmissionModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "2"
    "人民陪审员所在单位违反前款规定的，基层人民法院应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见。").literalModel
    "仅在纠正义务成立且三个方向均未及时提出意见时，认定未及时履行。"
    "将主管部门、上级部门读作并列可选对象。及时性另核，不推断待遇已恢复。"
    (fun during direct disguised employer competent superior =>
      (art29EmployerProtectionModel.expected during direct disguised).2.and
        (employer.or (competent.or superior)).not)
    (methods := [.literal, .systematic])
    (supporting := [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "1"
      "人民陪审员参加审判活动期间，所在单位不得克扣或者变相克扣其工资、奖金及其他福利待遇。")
      "前款违禁触发纠正义务。"])
    (externalFacts := ["参审期间、所在单位直接或变相克扣所列待遇及各方向及时提出意见的事实。"])

theorem art29_correction_omission_iff (d x y e c s : FactStatus) :
    (art29CorrectionOmissionModel.expected d x y e c s = .established ↔
      (d = .established ∧ (x = .established ∨ y = .established)) ∧
      e = .negated ∧ c = .negated ∧ s = .negated) ∧
    (art29CorrectionOmissionModel.expected d x y e c s = .negated ↔
      (d = .negated ∨ (x = .negated ∧ y = .negated)) ∨
      e = .established ∨ c = .established ∨ s = .established) := by
  simp [art29CorrectionOmissionModel, art29EmployerProtectionModel, SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 同一次待遇变动。后三项分别核定基层法院是否已就此事及时向对应对象提出纠正意见。 -/
@[legal_model] structure Art29Case where
  duringParticipation : FactStatus
  byEmployer : FactStatus
  wagesBonusOrOtherBenefits : FactStatus
  directDeduction : FactStatus
  disguisedDeduction : FactStatus
  toEmployer : FactStatus
  toCompetentDepartment : FactStatus
  toSuperiorDepartment : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art29CaseModel : LegalModel (Art29Case → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "2"
    "人民陪审员所在单位违反前款规定的，基层人民法院应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见。").literalModel
    "第一项核查纠正义务是否产生，第二项核查是否未及时履行。"
    "逐笔核查参审期间、所在单位和所列待遇。三个收件对象按择一理解。"
    (fun i =>
      let covered := i.byEmployer.and i.wagesBonusOrOtherBenefits
      let direct := covered.and i.directDeduction
      let disguised := covered.and i.disguisedDeduction
      ((art29EmployerProtectionModel.expected i.duringParticipation direct disguised).2,
       art29CorrectionOmissionModel.expected i.duringParticipation direct disguised
         i.toEmployer i.toCompetentDepartment i.toSuperiorDepartment))
    (methods := [.literal, .systematic])
    (supporting := [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "1"
      "人民陪审员参加审判活动期间，所在单位不得克扣或者变相克扣其工资、奖金及其他福利待遇。")
      "前款限定克扣行为的主体、期间和待遇范围。"])
    (externalFacts := ["奖金减少的原因、行为主体、待遇性质、参审期间及法院提出意见的对象和及时性均须另核。"])

theorem art29_case_iff (i : Art29Case) :
    let breach := (i.duringParticipation = .established ∧ i.byEmployer = .established ∧
      i.wagesBonusOrOtherBenefits = .established) ∧
      (i.directDeduction = .established ∨ i.disguisedDeduction = .established)
    let excluded := (i.duringParticipation = .negated ∨ i.byEmployer = .negated ∨
      i.wagesBonusOrOtherBenefits = .negated) ∨
      (i.directDeduction = .negated ∧ i.disguisedDeduction = .negated)
    ((art29CaseModel.expected i).1 = .established ↔ breach) ∧
    ((art29CaseModel.expected i).1 = .negated ↔ excluded) ∧
    ((art29CaseModel.expected i).2 = .established ↔ breach ∧
      i.toEmployer = .negated ∧ i.toCompetentDepartment = .negated ∧
      i.toSuperiorDepartment = .negated) ∧
    ((art29CaseModel.expected i).2 = .negated ↔ excluded ∨
      i.toEmployer = .established ∨ i.toCompetentDepartment = .established ∨
      i.toSuperiorDepartment = .established) := by
  simp [art29CaseModel, SourceText.literalModel, LegalModel.literal,
    (art29_employer_protection_iff _ _ _).2.2, (art29_employer_protection_iff _ _ _).1,
    (art29_employer_protection_iff _ _ _).2.1, (art29_correction_omission_iff _ _ _ _ _ _).1,
    (art29_correction_omission_iff _ _ _ _ _ _).2,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, ← and_or_left, ← or_and_left, and_assoc, or_assoc]

/-- 固定参审期间与奖金类型，分别改变克扣性质、行为主体和法院履行事实。 -/
example :
    let bonus : Art29Case := ⟨.established, .established, .established, .negated,
      .established, .negated, .negated, .negated⟩
    art29CaseModel.expected bonus = (.established, .established) ∧
    art29CaseModel.expected { bonus with disguisedDeduction := .undetermined } =
      (.undetermined, .undetermined) ∧
    art29CaseModel.expected { bonus with byEmployer := .undetermined } =
      (.undetermined, .undetermined) ∧
    art29CaseModel.expected { bonus with byEmployer := .negated } = (.negated, .negated) ∧
    art29CaseModel.expected { bonus with wagesBonusOrOtherBenefits := .negated } =
      (.negated, .negated) ∧
    art29CaseModel.expected { bonus with toSuperiorDepartment := .established } =
      (.established, .negated) := by
  decide

/-- 变相扣奖无需先认定打击报复。仅知打击报复也不能补足第二款侵害事实。 -/
theorem assessor_pay_and_retaliation_edges :
    art28ConductModel.expected
      ⟨.established, .negated, .negated, .negated, .negated⟩ = (.negated, .negated) ∧
    (art29EmployerProtectionModel.expected .established .negated .established).2 = .established ∧
    art29CorrectionOmissionModel.expected .undetermined .negated .established
      .negated .negated .negated = .undetermined ∧
    art29CorrectionOmissionModel.expected .established .negated .established
      .negated .negated .negated = .established ∧
    art29CorrectionOmissionModel.expected .established .negated .established
      .negated .undetermined .negated = .undetermined ∧
    art29CorrectionOmissionModel.expected .established .negated .established
      .negated .established .negated = .negated ∧
    art28ConductModel.expected
      ⟨.established, .established, .undetermined, .negated, .negated⟩ =
        (.established, .undetermined) ∧
    art28ConductModel.expected
      ⟨.established, .negated, .negated, .established, .negated⟩ =
        (.negated, .established) := by
  decide

/-- 第29条第2款两种文义读法并列。仅比较未及时履行，不改变违禁和义务的触发。 -/
@[legal_model] def art29RecipientReadingsModel : LegalModel (Art29Case → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "2"
    "人民陪审员所在单位违反前款规定的，基层人民法院应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见。").literalModel
    "两项分别按三者择一、向单位或分别向两个部门提出的读法核查遗漏。"
    "比较顿号所列两部门各自足够或须一并通知的差异，均待法学复核。"
    (fun i =>
      let result := art29CaseModel.expected i
      let both := i.toCompetentDepartment.and i.toSuperiorDepartment
      (result.2, result.1.and (i.toEmployer.or both).not))
    (supporting := art29CaseModel.reading.supporting)
    (externalFacts := art29CaseModel.reading.externalFacts)

theorem art29_recipient_readings (i : Art29Case) :
    let duty := FactStatus.all [i.duringParticipation, i.byEmployer,
      i.wagesBonusOrOtherBenefits, i.directDeduction.or i.disguisedDeduction]
    art29RecipientReadingsModel.expected i =
      (duty.and (i.toEmployer.or (i.toCompetentDepartment.or i.toSuperiorDepartment)).not,
       duty.and (i.toEmployer.or (i.toCompetentDepartment.and i.toSuperiorDepartment)).not) := by
  have h : (art29CaseModel.expected i).1 = FactStatus.all [i.duringParticipation,
      i.byEmployer, i.wagesBonusOrOtherBenefits, i.directDeduction.or i.disguisedDeduction] := by
    rcases i with ⟨d, b, w, x, y, e, c, s⟩
    cases d <;> cases b <;> cases w <;> cases x <;> cases y <;> rfl
  dsimp only
  rw [← h]
  rfl

theorem art29_recipient_difference :
    Interpretation.DisagreeOn (fun i : Art29Case => i.byEmployer = .established)
      (fun i => (art29RecipientReadingsModel.expected i).1 = .established)
      (fun i => (art29RecipientReadingsModel.expected i).2 = .established) := by
  exact ⟨⟨.established, .established, .established, .negated, .established,
    .negated, .established, .negated⟩, rfl, Or.inr ⟨rfl, by decide⟩⟩

/-- 第 30 条：人民法院按实际工作日给予补助（第 1 款）及对参审支出的交通、就餐等费用给予补助（第 2 款）。 -/
@[legal_model] def art30AllowanceAndExpenseModel :
    LegalModel (FactStatus → Nat → FactStatus → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 30) "1"
    "人民陪审员参加审判活动期间，由人民法院依照有关规定按实际工作日给予补助。").literalModel
    "第一项判断参审期间且实际工作日大于 0 时触发按实际工作日补助；第二项判断因参审支出交通、就餐等费用时触发费用补助。"
    "第二款单独核对因参审支出的费用，不另限支出时点或工作日数。两类补助标准另核。"
    (fun duringTrial actualWorkDays incurredTravelOrMeal =>
      let hasWorkDays := FactStatus.ofBool (decide (0 < actualWorkDays))
      (duringTrial.and hasWorkDays, incurredTravelOrMeal))
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 30) "2"
        "人民陪审员因参加审判活动而支出的交通、就餐等费用，由人民法院依照有关规定给予补助。") "第30条第2款规定交通、就餐等费用补助。"])
    (externalFacts := ["是否参审期间、实际参审工作日数及是否因参审支出交通就餐等费用。"])

/-- 两款分开核验。零工作日只排除按日补助，费用事实的三态原样保留。 -/
theorem art30_subsidy_status (d : FactStatus) (days : Nat) (exp : FactStatus) :
    art30AllowanceAndExpenseModel.expected d days exp =
      (if days = 0 then .negated else d, exp) := by
  cases days <;> cases d <;> rfl

theorem art30_allowance_and_expense_iff (d : FactStatus) (days : Nat) (exp : FactStatus) :
    ((art30AllowanceAndExpenseModel.expected d days exp).1 = .established ↔
      d = .established ∧ 0 < days) ∧
    ((art30AllowanceAndExpenseModel.expected d days exp).2 = .established ↔
      exp = .established) ∧
    (art30AllowanceAndExpenseModel.expected d 0 exp).1 = .negated := by
  rw [art30_subsidy_status, art30_subsidy_status]
  cases days <;> simp

example :
    art30AllowanceAndExpenseModel.expected .negated 0 .established = (.negated, .established) ∧
    art30AllowanceAndExpenseModel.expected .undetermined 1 .established = (.undetermined, .established) ∧
    art30AllowanceAndExpenseModel.expected .established 1 .undetermined = (.established, .undetermined) ∧
    art30AllowanceAndExpenseModel.expected .established 1 .negated = (.established, .negated) := by
  decide

/-- 第 31 条：补助与必需开支列入业务经费由相应政府财政保障，及最高法、司法部会同财政部制定具体办法。 -/
@[legal_model] def art31FundingAndRulesModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 31) "1"
    "人民陪审员因参加审判活动应当享受的补助，人民法院和司法行政机关为实施人民陪审员制度所必需的开支，列入人民法院和司法行政机关业务经费，由相应政府财政予以保障。具体办法由最高人民法院、国务院司法行政部门会同国务院财政部门制定。").literalModel
    "第一项核验补助与必需开支列入业务经费并由相应政府财政保障；第二项核验具体办法是否由最高人民法院、国务院司法行政部门会同国务院财政部门共同制定。"
    "两句均须完整满足所有法定构成要件。"
    (fun includedInOperatingBudget securedByGovTreasury spcAndMojLead mofConcurs =>
      (includedInOperatingBudget.and securedByGovTreasury,
       spcAndMojLead.and mofConcurs))
    (externalFacts := ["是否列入两机关业务经费、是否由相应政府财政保障及三部门会同制定状态。"])

theorem art31_funding_and_rules_iff (inc tr lead mof : FactStatus) :
    ((art31FundingAndRulesModel.expected inc tr lead mof).1 = .established ↔
      inc = .established ∧ tr = .established) ∧
    ((art31FundingAndRulesModel.expected inc tr lead mof).2 = .established ↔
      lead = .established ∧ mof = .established) ∧
    ((art31FundingAndRulesModel.expected inc tr lead mof).2 = .negated ↔
      lead = .negated ∨ mof = .negated) := by
  cases inc <;> cases tr <;> cases lead <;> cases mof <;> decide

/-- 第 32 条：本法自公布之日（2018 年 4 月 27 日）起施行，2004 年 8 月 28 日全国人大常委会决定同时废止。 -/
@[legal_model] def art32EffectiveDate : Ymd := ⟨2018, 4, 27⟩

@[legal_model] def art32CommencementAndRepealModel :
    LegalModel (Option Ymd → FactStatus × FactStatus) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 32) "1"
    "本法自公布之日起施行。2004年8月28日第十届全国人民代表大会常务委员会第十一次会议通过的《全国人民代表大会常务委员会关于完善人民陪审员制度的决定》同时废止。").literalModel
    "以精确公历日期判定 2018-04-27 起本法施行且 2004-08-28 决定同时废止；日期缺失或非法公历日期均保持未决。"
    "仅反映第32条字面施行与同步废止边界。"
    (fun d? =>
      match d? with
      | none => (.undetermined, .undetermined)
      | some d =>
        if !d.valid then (.undetermined, .undetermined)
        else
          let active := FactStatus.ofBool (art32EffectiveDate.le d)
          (active, active))
    (externalFacts := ["待核查公历日期。"])

theorem art32_commencement_and_repeal_boundary :
    art32CommencementAndRepealModel.expected (some ⟨2018, 4, 26⟩) = (.negated, .negated) ∧
    art32CommencementAndRepealModel.expected (some ⟨2018, 4, 27⟩) = (.established, .established) ∧
    art32CommencementAndRepealModel.expected (some ⟨2018, 2, 30⟩) = (.undetermined, .undetermined) ∧
    art32CommencementAndRepealModel.expected none = (.undetermined, .undetermined) := by
  decide

theorem art32_in_force_iff (d : Ymd) (hv : d.valid = true) :
    ((art32CommencementAndRepealModel.expected (some d)).1 = .established ↔
      art32EffectiveDate.le d = true) ∧
    ((art32CommencementAndRepealModel.expected (some d)).2 =
      (art32CommencementAndRepealModel.expected (some d)).1) := by
  cases h : art32EffectiveDate.le d <;>
    simp [art32CommencementAndRepealModel, SourceText.literalModel, LegalModel.literal, hv, h, FactStatus.ofBool]

/-! ## 逐条机器核验投影（第1至4、12、17、18、20、24至26、28至32条） -/

@[legal_model, legal_non_action] inductive RightsGuaranteeNormClause where
  | art1p1Purpose
  | art2p1CitizenRightDuty
  | art2p2EqualRights
  | art3p1Rights
  | art3p2Duties
  | art4p1LegalProt
  | art4p2CourtProt
  | art4p3UnitProt
  | art12p1Oath
  | art17p1PartyApp
  | art18p1Recusal
  | art20p1Guidance
  | art20p2Explain
  | art24p1AnnualCap
  | art25p1DailyMgmtGap
  | art25p2TrainOrgan
  | art25p2TrainAttend
  | art26p1CommendGap
  | art28p1Security
  | art28p1NoRetaliate
  -- 保留原构造子名，第二款现由 nvArt28p2Projection 核验。
  | art28p2LiabilityGap
  | art29p1NoDeduct
  | art29p2Correction
  | art30p1WorkdaySub
  | art30p2ExpenseSub
  | art31p1BudgetGap
  | art31p1Allowance
  | art31p1Expense
  | art31p1Treasury
  | art31p1Rules
  | art32p1Effective
  | art32p1MetaGap
  | art32p1Repeal
  deriving DecidableEq, Repr

-- 第1条
@[legal_model] def nvArt1p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 1) "1"
    "为了保障公民依法参加审判活动，促进司法公正，提升司法公信，制定本法。").literalModel
    "第1条立法目的。"
    "仅核对第1条，规则见 `art1PurposeModel`。"
    [.art1p1Purpose]

@[legal_model] def nvArt1p1Mapping : EnumerationMapping nvArt1p1Model :=
  nvArt1p1Model.mapSingleExplicit
    "为了保障公民依法参加审判活动，促进司法公正，提升司法公信，制定本法"
    [.art1p1Purpose]

@[norm_projection] def nvArt1p1Projection : EnumerationProjection nvArt1p1Model :=
  nvArt1p1Mapping.statement .purpose "国家"
    (decode := nvArt1p1Mapping.decodeExact
      "制定本法以保障公民依法参加审判活动，促进司法公正，提升司法公信"
      "为了保障公民依法参加审判活动，促进司法公正，提升司法公信，制定本法")

-- 第2条
@[legal_model] def nvArt2p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 2) "1"
    "公民有依法担任人民陪审员的权利和义务。").literalModel
    "公民有依法担任人民陪审员的权利和义务。"
    "仅核对第2条第1款，规则见 `art2EqualStatusModel`。"
    [.art2p1CitizenRightDuty]

@[legal_model] def nvArt2p1Mapping : EnumerationMapping nvArt2p1Model :=
  nvArt2p1Model.mapSingleExplicit "公民有依法担任人民陪审员的权利和义务" [.art2p1CitizenRightDuty]

@[norm_projection] def nvArt2p1Projection : EnumerationProjection nvArt2p1Model :=
  nvArt2p1Mapping.statement .right "公民"
    (decode := nvArt2p1Mapping.decodeExact "依法担任人民陪审员的权利和义务" "公民有依法担任人民陪审员的权利和义务")

@[legal_model] def nvArt2p2Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 2) "2"
    "人民陪审员依照本法产生，依法参加人民法院的审判活动，除法律另有规定外，同法官有同等权利。").literalModel
    "人民陪审员除法律另有规定外同法官有同等权利。"
    "仅核对第2条第2款，规则见 `art2EqualStatusModel`。"
    [.art2p2EqualRights]

@[legal_model] def nvArt2p2Mapping : EnumerationMapping nvArt2p2Model :=
  nvArt2p2Model.mapSingleExplicit
    "人民陪审员依照本法产生，依法参加人民法院的审判活动，除法律另有规定外，同法官有同等权利"
    [.art2p2EqualRights]

@[norm_projection] def nvArt2p2Projection : EnumerationProjection nvArt2p2Model :=
  nvArt2p2Mapping.statement .right "人民陪审员"
    (decode := nvArt2p2Mapping.decodeExact
      "依法参加人民法院的审判活动，除法律另有规定外，同法官有同等权利"
      "人民陪审员依照本法产生，依法参加人民法院的审判活动，除法律另有规定外，同法官有同等权利")
    (prerequisites := ["依照本法产生"])
    (exceptions := ["法律另有规定"])

-- 第3条
@[legal_model] def nvArt3p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 3) "1"
    "人民陪审员依法享有参加审判活动、独立发表意见、获得履职保障等权利。").literalModel
    "人民陪审员依法享有参加审判活动、独立发表意见、获得履职保障等权利。"
    "仅核对第3条第1款，规则见 `art3RightsAndDutiesModel`。"
    [.art3p1Rights]

@[legal_model] def nvArt3p1Mapping : EnumerationMapping nvArt3p1Model :=
  nvArt3p1Model.mapSingleExplicit
    "人民陪审员依法享有参加审判活动、独立发表意见、获得履职保障等权利"
    [.art3p1Rights]

@[norm_projection] def nvArt3p1Projection : EnumerationProjection nvArt3p1Model :=
  nvArt3p1Mapping.statement .right "人民陪审员"
    (decode := nvArt3p1Mapping.decodeExact
      "依法享有参加审判活动、独立发表意见、获得履职保障等权利"
      "人民陪审员依法享有参加审判活动、独立发表意见、获得履职保障等权利")

@[legal_model] def nvArt3p2Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 3) "2"
    "人民陪审员应当忠实履行审判职责，保守审判秘密，注重司法礼仪，维护司法形象。").literalModel
    "人民陪审员应当忠实履行审判职责、保守审判秘密、注重司法礼仪、维护司法形象。"
    "仅核对第3条第2款，规则见 `art3RightsAndDutiesModel`。"
    [.art3p2Duties]

@[legal_model] def nvArt3p2Mapping : EnumerationMapping nvArt3p2Model :=
  nvArt3p2Model.mapSingleExplicit
    "人民陪审员应当忠实履行审判职责，保守审判秘密，注重司法礼仪，维护司法形象"
    [.art3p2Duties]

@[norm_projection] def nvArt3p2Projection : EnumerationProjection nvArt3p2Model :=
  nvArt3p2Mapping.statement .duty "人民陪审员"
    (decode := nvArt3p2Mapping.decodeExact
      "忠实履行审判职责，保守审判秘密，注重司法礼仪，维护司法形象"
      "人民陪审员应当忠实履行审判职责，保守审判秘密，注重司法礼仪，维护司法形象")

-- 第4条
@[legal_model] def nvArt4p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 4) "1"
    "人民陪审员依法参加审判活动，受法律保护。").literalModel
    "人民陪审员依法参加审判活动受法律保护。"
    "仅核对第4条第1款，规则见 `art4ProtectionDutiesModel`。"
    [.art4p1LegalProt]

@[legal_model] def nvArt4p1Mapping : EnumerationMapping nvArt4p1Model :=
  nvArt4p1Model.mapSingleExplicit "人民陪审员依法参加审判活动，受法律保护" [.art4p1LegalProt]

@[norm_projection] def nvArt4p1Projection : EnumerationProjection nvArt4p1Model :=
  nvArt4p1Mapping.statement .right "人民陪审员"
    (decode := nvArt4p1Mapping.decodeExact "依法参加审判活动受法律保护" "人民陪审员依法参加审判活动，受法律保护")

@[legal_model] def nvArt4p2Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 4) "2"
    "人民法院应当依法保障人民陪审员履行审判职责。").literalModel
    "人民法院应当依法保障人民陪审员履行审判职责。"
    "仅核对第4条第2款，规则见 `art4ProtectionDutiesModel`。"
    [.art4p2CourtProt]

@[legal_model] def nvArt4p2Mapping : EnumerationMapping nvArt4p2Model :=
  nvArt4p2Model.mapSingleExplicit "人民法院应当依法保障人民陪审员履行审判职责" [.art4p2CourtProt]

@[norm_projection] def nvArt4p2Projection : EnumerationProjection nvArt4p2Model :=
  nvArt4p2Mapping.statement .duty "人民法院"
    (decode := nvArt4p2Mapping.decodeExact "依法保障人民陪审员履行审判职责" "人民法院应当依法保障人民陪审员履行审判职责")

@[legal_model] def nvArt4p3Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 4) "3"
    "人民陪审员所在单位、户籍所在地或者经常居住地的基层群众性自治组织应当依法保障人民陪审员参加审判活动。").literalModel
    "所在单位及基层群众性自治组织应当依法保障人民陪审员参加审判活动。"
    "仅核对第4条第3款，规则见 `art4ProtectionDutiesModel`。"
    [.art4p3UnitProt]

@[legal_model] def nvArt4p3Mapping : EnumerationMapping nvArt4p3Model :=
  nvArt4p3Model.mapSingleExplicit
    "人民陪审员所在单位、户籍所在地或者经常居住地的基层群众性自治组织应当依法保障人民陪审员参加审判活动"
    [.art4p3UnitProt]

@[norm_projection] def nvArt4p3Projection : EnumerationProjection nvArt4p3Model :=
  nvArt4p3Mapping.statement .duty "人民陪审员所在单位、户籍所在地或者经常居住地的基层群众性自治组织"
    (decode := nvArt4p3Mapping.decodeExact
      "依法保障人民陪审员参加审判活动"
      "人民陪审员所在单位、户籍所在地或者经常居住地的基层群众性自治组织应当依法保障人民陪审员参加审判活动")

-- 第12条
@[legal_model] def nvArt12p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 12) "1"
    "人民陪审员经人民代表大会常务委员会任命后，应当公开进行就职宣誓。宣誓仪式由基层人民法院会同司法行政机关组织。").literalModel
    "人民陪审员任命后应当公开就职宣誓，由基层法院会同司法行政机关组织。"
    "仅核对第12条，规则见 `art12PublicOathModel`。"
    [.art12p1Oath]

@[legal_model] def nvArt12p1Mapping : EnumerationMapping nvArt12p1Model :=
  nvArt12p1Model.mapSingleExplicit
    "人民陪审员经人民代表大会常务委员会任命后，应当公开进行就职宣誓。宣誓仪式由基层人民法院会同司法行政机关组织"
    [.art12p1Oath]

@[norm_projection] def nvArt12p1Projection : EnumerationProjection nvArt12p1Model :=
  nvArt12p1Mapping.statement .procedure "人民陪审员"
    (decode := nvArt12p1Mapping.decodeExact
      "经人民代表大会常务委员会任命后，应当公开进行就职宣誓。宣誓仪式由基层人民法院会同司法行政机关组织"
      "人民陪审员经人民代表大会常务委员会任命后，应当公开进行就职宣誓。宣誓仪式由基层人民法院会同司法行政机关组织")
    (prerequisites := ["经人民代表大会常务委员会任命后"])

-- 第17条
@[legal_model] def nvArt17p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 17) "1"
    "第一审刑事案件被告人、民事案件原告或者被告、行政案件原告申请由人民陪审员参加合议庭审判的，人民法院可以决定由人民陪审员和法官组成合议庭审判。").literalModel
    "法定一审当事人申请由人民陪审员参加合议庭审判时法院可以决定组成混合合议庭。"
    "仅核对第17条，规则见 `art17PartyApplicationModel`。"
    [.art17p1PartyApp]

@[legal_model] def nvArt17p1Mapping : EnumerationMapping nvArt17p1Model :=
  nvArt17p1Model.mapSingleExplicit
    "第一审刑事案件被告人、民事案件原告或者被告、行政案件原告申请由人民陪审员参加合议庭审判的，人民法院可以决定由人民陪审员和法官组成合议庭审判"
    [.art17p1PartyApp]

@[norm_projection] def nvArt17p1Projection : EnumerationProjection nvArt17p1Model :=
  nvArt17p1Mapping.statement .permission "人民法院"
    (decode := nvArt17p1Mapping.decodeExact
      "可以决定由人民陪审员和法官组成合议庭审判"
      "第一审刑事案件被告人、民事案件原告或者被告、行政案件原告申请由人民陪审员参加合议庭审判的，人民法院可以决定由人民陪审员和法官组成合议庭审判")
    (prerequisites := ["第一审刑事案件被告人、民事案件原告或者被告、行政案件原告申请由人民陪审员参加合议庭审判"])

-- 第18条
@[legal_model] def nvArt18p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 18) "1"
    "人民陪审员的回避，适用审判人员回避的法律规定。").literalModel
    "人民陪审员回避适用审判人员回避规定。"
    "仅核对第18条，规则见 `art18RecusalModel`。"
    [.art18p1Recusal]

@[legal_model] def nvArt18p1Mapping : EnumerationMapping nvArt18p1Model :=
  nvArt18p1Model.mapSingleExplicit "人民陪审员的回避，适用审判人员回避的法律规定" [.art18p1Recusal]

@[norm_projection] def nvArt18p1Projection : EnumerationProjection nvArt18p1Model :=
  nvArt18p1Mapping.statement .procedure "人民陪审员"
    (decode := nvArt18p1Mapping.decodeExact "回避适用审判人员回避的法律规定" "人民陪审员的回避，适用审判人员回避的法律规定")

-- 第20条
@[legal_model] def nvArt20p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 20) "1"
    "审判长应当履行与案件审判相关的指引、提示义务，但不得妨碍人民陪审员对案件的独立判断。").literalModel
    "审判长应当履行指引、提示义务且不得妨碍独立判断。"
    "仅核对第20条第1款，规则见 `art20PresidingJudgeGuidanceModel`。"
    [.art20p1Guidance]

@[legal_model] def nvArt20p1Mapping : EnumerationMapping nvArt20p1Model :=
  nvArt20p1Model.mapSingleExplicit
    "审判长应当履行与案件审判相关的指引、提示义务，但不得妨碍人民陪审员对案件的独立判断"
    [.art20p1Guidance]

@[norm_projection] def nvArt20p1Projection : EnumerationProjection nvArt20p1Model :=
  nvArt20p1Mapping.statement .duty "审判长"
    (decode := nvArt20p1Mapping.decodeExact
      "履行与案件审判相关的指引、提示义务，但不得妨碍人民陪审员对案件的独立判断"
      "审判长应当履行与案件审判相关的指引、提示义务，但不得妨碍人民陪审员对案件的独立判断")

@[legal_model] def nvArt20p2Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 20) "2"
    "合议庭评议案件，审判长应当对本案中涉及的事实认定、证据规则、法律规定等事项及应当注意的问题，向人民陪审员进行必要的解释和说明。").literalModel
    "合议庭评议时审判长应当就事实认定、证据规则、法律规定等事项进行必要解释和说明。"
    "仅核对第20条第2款，规则见 `art20PresidingJudgeGuidanceModel`。"
    [.art20p2Explain]

@[legal_model] def nvArt20p2Mapping : EnumerationMapping nvArt20p2Model :=
  nvArt20p2Model.mapSingleExplicit
    "合议庭评议案件，审判长应当对本案中涉及的事实认定、证据规则、法律规定等事项及应当注意的问题，向人民陪审员进行必要的解释和说明"
    [.art20p2Explain]

@[norm_projection] def nvArt20p2Projection : EnumerationProjection nvArt20p2Model :=
  nvArt20p2Mapping.statement .duty "审判长"
    (decode := nvArt20p2Mapping.decodeExact
      "对本案中涉及的事实认定、证据规则、法律规定等事项及应当注意的问题，向人民陪审员进行必要的解释和说明"
      "合议庭评议案件，审判长应当对本案中涉及的事实认定、证据规则、法律规定等事项及应当注意的问题，向人民陪审员进行必要的解释和说明")
    (prerequisites := ["合议庭评议案件"])

-- 第24条
@[legal_model] def nvArt24p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 24) "1"
    "人民法院应当结合本辖区实际情况，合理确定每名人民陪审员年度参加审判案件的数量上限，并向社会公告。").literalModel
    "人民法院合理确定每名陪审员年度参审案件数量上限并向社会公告。"
    "仅核对第24条，规则见 `art24AnnualCaseCapModel`。"
    [.art24p1AnnualCap]

@[legal_model] def nvArt24p1Mapping : EnumerationMapping nvArt24p1Model :=
  nvArt24p1Model.mapSingleExplicit
    "人民法院应当结合本辖区实际情况，合理确定每名人民陪审员年度参加审判案件的数量上限，并向社会公告"
    [.art24p1AnnualCap]

@[norm_projection] def nvArt24p1Projection : EnumerationProjection nvArt24p1Model :=
  nvArt24p1Mapping.statement .duty "人民法院"
    (decode := nvArt24p1Mapping.decodeExact
      "合理确定每名人民陪审员年度参加审判案件的数量上限，并向社会公告"
      "人民法院应当结合本辖区实际情况，合理确定每名人民陪审员年度参加审判案件的数量上限，并向社会公告")
    (prerequisites := ["结合本辖区实际情况"])
    (proceduralTiming := some "年度")

-- 第25条（第1款上游 `i_35[0]` 将职责“负责”标为 `.power` 权限，诚实保留无投影原文映射；第2款两句正常核验）
@[legal_model] def nvArt25p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 25) "1"
    "人民陪审员的培训、考核和奖惩等日常管理工作，由基层人民法院会同司法行政机关负责。").literalModel
    "人民陪审员日常管理由基层法院会同司法行政机关负责。"
    "上游抽取记录 `i_35[0]` 将职责“负责”归类为 `.power`，此处保留原文字符映射而不构造误导性投影；规则见 `art25ManagementAndTrainingModel`。"
    [.art25p1DailyMgmtGap]

@[legal_model] def nvArt25p1Mapping : EnumerationMapping nvArt25p1Model :=
  nvArt25p1Model.mapSingleExplicit
    "人民陪审员的培训、考核和奖惩等日常管理工作，由基层人民法院会同司法行政机关负责"
    [.art25p1DailyMgmtGap]

@[legal_model] def nvArt25p2aModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 25) "2"
    "对人民陪审员应当有计划地进行培训。").literalModel
    "基层法院会同司法行政机关对人民陪审员应当有计划地进行培训。"
    "仅核对第25条第2款第一句，规则见 `art25ManagementAndTrainingModel`。"
    [.art25p2TrainOrgan]

@[legal_model] def nvArt25p2aMapping : EnumerationMapping nvArt25p2aModel :=
  nvArt25p2aModel.mapSingleExplicit "对人民陪审员应当有计划地进行培训" [.art25p2TrainOrgan]

@[norm_projection] def nvArt25p2aProjection : EnumerationProjection nvArt25p2aModel :=
  nvArt25p2aMapping.statement .duty "基层人民法院会同司法行政机关"
    (decode := nvArt25p2aMapping.decodeExact "对人民陪审员应当有计划地进行培训" "对人民陪审员应当有计划地进行培训")

@[legal_model] def nvArt25p2bModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 25) "2"
    "人民陪审员应当按照要求参加培训。").literalModel
    "人民陪审员应当按照要求参加培训。"
    "仅核对第25条第2款第二句，规则见 `art25ManagementAndTrainingModel`。"
    [.art25p2TrainAttend]

@[legal_model] def nvArt25p2bMapping : EnumerationMapping nvArt25p2bModel :=
  nvArt25p2bModel.mapSingleExplicit "人民陪审员应当按照要求参加培训" [.art25p2TrainAttend]

@[norm_projection] def nvArt25p2bProjection : EnumerationProjection nvArt25p2bModel :=
  nvArt25p2bMapping.statement .duty "人民陪审员"
    (decode := nvArt25p2bMapping.decodeExact "应当按照要求参加培训" "人民陪审员应当按照要求参加培训")

-- 第26条（上游 `i_37[0]` 将“对于……”受表彰对象置入 `who`，诚实保留无投影原文映射）
@[legal_model] def nvArt26p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 26) "1"
    "对于在审判工作中有显著成绩或者有其他突出事迹的人民陪审员，依照有关规定给予表彰和奖励。").literalModel
    "有显著成绩或其他突出事迹的人民陪审员依照有关规定给予表彰和奖励。"
    "上游抽取记录 `i_37[0]` 将受表彰对象置入主体字段 `who`，此处保留原文字符映射而不构造误导性投影；规则见 `art26CommendationModel`。"
    [.art26p1CommendGap]

@[legal_model] def nvArt26p1Mapping : EnumerationMapping nvArt26p1Model :=
  nvArt26p1Model.mapSingleExplicit
    "对于在审判工作中有显著成绩或者有其他突出事迹的人民陪审员，依照有关规定给予表彰和奖励"
    [.art26p1CommendGap]

-- 第28条第2款的处罚关系以被追责的侵害人为主体。
@[legal_model] def nvArt28p1aModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 28) "1"
    "人民陪审员的人身和住所安全受法律保护。").literalModel
    "人民陪审员的人身和住所安全受法律保护。"
    "仅核对本人安全保护。打击报复禁令及追责条件另见 `art28ConductModel`。"
    [.art28p1Security]

@[legal_model] def nvArt28p1aMapping : EnumerationMapping nvArt28p1aModel :=
  nvArt28p1aModel.mapSingleExplicit "人民陪审员的人身和住所安全受法律保护" [.art28p1Security]

@[norm_projection] def nvArt28p1aProjection : EnumerationProjection nvArt28p1aModel :=
  nvArt28p1aMapping.statement .right "人民陪审员"
    (decode := nvArt28p1aMapping.decodeExact "人身和住所安全受法律保护" "人民陪审员的人身和住所安全受法律保护")

@[legal_model] def nvArt28p1bModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 28) "1"
    "任何单位和个人不得对人民陪审员及其近亲属打击报复。").literalModel
    "任何单位和个人不得对人民陪审员及其近亲属打击报复。"
    "仅核对第28条第1款第二句，规则见 `art28ConductModel`。"
    [.art28p1NoRetaliate]

@[legal_model] def nvArt28p1bMapping : EnumerationMapping nvArt28p1bModel :=
  nvArt28p1bModel.mapSingleExplicit "任何单位和个人不得对人民陪审员及其近亲属打击报复" [.art28p1NoRetaliate]

@[norm_projection] def nvArt28p1bProjection : EnumerationProjection nvArt28p1bModel :=
  nvArt28p1bMapping.statement .prohibition "任何单位和个人"
    (decode := nvArt28p1bMapping.decodeExact "不得对人民陪审员及其近亲属打击报复" "任何单位和个人不得对人民陪审员及其近亲属打击报复")

@[legal_model] def nvArt28p2Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 28) "2"
    "对报复陷害、侮辱诽谤、暴力侵害人民陪审员及其近亲属的，依法追究法律责任。").literalModel
    "对三类侵害人民陪审员及其近亲属的行为依法追究法律责任。"
    "处罚关系中的主体是被追责的侵害人，未指定追责机关。三类行为的析取见 art28ConductModel。"
    [.art28p2LiabilityGap]

@[legal_model] def nvArt28p2Mapping : EnumerationMapping nvArt28p2Model :=
  nvArt28p2Model.mapSingleExplicit
    "对报复陷害、侮辱诽谤、暴力侵害人民陪审员及其近亲属的，依法追究法律责任"
    [.art28p2LiabilityGap]

@[norm_projection] def nvArt28p2Projection : EnumerationProjection nvArt28p2Model :=
  nvArt28p2Mapping.subject .penalty "依法追究法律责任"
    (decode := nvArt28p2Mapping.decodeExact
      "报复陷害、侮辱诽谤、暴力侵害人民陪审员及其近亲属的"
      "对报复陷害、侮辱诽谤、暴力侵害人民陪审员及其近亲属的，依法追究法律责任")
    (prerequisites := ["对人民陪审员及其近亲属实施报复陷害、侮辱诽谤、暴力侵害"])

-- 第29条
@[legal_model] def nvArt29p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "1"
    "人民陪审员参加审判活动期间，所在单位不得克扣或者变相克扣其工资、奖金及其他福利待遇。").literalModel
    "参审期间所在单位不得克扣或变相克扣工资、奖金及其他福利待遇。"
    "仅核对第29条第1款，规则见 `art29EmployerProtectionModel`。"
    [.art29p1NoDeduct]

@[legal_model] def nvArt29p1Mapping : EnumerationMapping nvArt29p1Model :=
  nvArt29p1Model.mapSingleExplicit
    "人民陪审员参加审判活动期间，所在单位不得克扣或者变相克扣其工资、奖金及其他福利待遇"
    [.art29p1NoDeduct]

@[norm_projection] def nvArt29p1Projection : EnumerationProjection nvArt29p1Model :=
  nvArt29p1Mapping.statement .prohibition "人民陪审员所在单位"
    (decode := nvArt29p1Mapping.decodeExact
      "不得克扣或者变相克扣其工资、奖金及其他福利待遇"
      "人民陪审员参加审判活动期间，所在单位不得克扣或者变相克扣其工资、奖金及其他福利待遇")
    (prerequisites := ["人民陪审员参加审判活动期间"])
    (proceduralTiming := some "参加审判活动期间")

@[legal_model] def nvArt29p2Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 29) "2"
    "人民陪审员所在单位违反前款规定的，基层人民法院应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见。").literalModel
    "所在单位违反前款规定时基层法院应当及时提出纠正意见。"
    "逐笔核对义务触发及未及时履行见 `art29CaseModel`。"
    [.art29p2Correction]

@[legal_model] def nvArt29p2Mapping : EnumerationMapping nvArt29p2Model :=
  nvArt29p2Model.mapSingleExplicit
    "人民陪审员所在单位违反前款规定的，基层人民法院应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见"
    [.art29p2Correction]

@[norm_projection] def nvArt29p2Projection : EnumerationProjection nvArt29p2Model :=
  nvArt29p2Mapping.statement .duty "基层人民法院"
    (decode := nvArt29p2Mapping.decodeExact
      "应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见"
      "人民陪审员所在单位违反前款规定的，基层人民法院应当及时向人民陪审员所在单位或者所在单位的主管部门、上级部门提出纠正意见")
    (prerequisites := ["人民陪审员所在单位违反前款规定"])

-- 第30条
@[legal_model] def nvArt30p1Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 30) "1"
    "人民陪审员参加审判活动期间，由人民法院依照有关规定按实际工作日给予补助。").literalModel
    "参审期间由人民法院依照有关规定按实际工作日给予补助。"
    "仅核对第30条第1款，规则见 `art30AllowanceAndExpenseModel`。"
    [.art30p1WorkdaySub]

@[legal_model] def nvArt30p1Mapping : EnumerationMapping nvArt30p1Model :=
  nvArt30p1Model.mapSingleExplicit
    "人民陪审员参加审判活动期间，由人民法院依照有关规定按实际工作日给予补助"
    [.art30p1WorkdaySub]

@[norm_projection] def nvArt30p1Projection : EnumerationProjection nvArt30p1Model :=
  nvArt30p1Mapping.statement .duty "人民法院"
    (decode := nvArt30p1Mapping.decodeExact
      "依照有关规定按实际工作日给予补助"
      "人民陪审员参加审判活动期间，由人民法院依照有关规定按实际工作日给予补助")
    (prerequisites := ["人民陪审员参加审判活动期间"])
    (proceduralTiming := some "参加审判活动期间")
    (quantityConstraint := some "按实际工作日")

@[legal_model] def nvArt30p2Model : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 30) "2"
    "人民陪审员因参加审判活动而支出的交通、就餐等费用，由人民法院依照有关规定给予补助。").literalModel
    "因参审支出的交通、就餐等费用由人民法院依照有关规定给予补助。"
    "仅核对第30条第2款，规则见 `art30AllowanceAndExpenseModel`。"
    [.art30p2ExpenseSub]

@[legal_model] def nvArt30p2Mapping : EnumerationMapping nvArt30p2Model :=
  nvArt30p2Model.mapSingleExplicit
    "人民陪审员因参加审判活动而支出的交通、就餐等费用，由人民法院依照有关规定给予补助"
    [.art30p2ExpenseSub]

@[norm_projection] def nvArt30p2Projection : EnumerationProjection nvArt30p2Model :=
  nvArt30p2Mapping.statement .duty "人民法院"
    (decode := nvArt30p2Mapping.decodeExact
      "依照有关规定给予补助"
      "人民陪审员因参加审判活动而支出的交通、就餐等费用，由人民法院依照有关规定给予补助")
    (prerequisites := ["人民陪审员因参加审判活动而支出交通、就餐等费用"])

-- 第31条（上游 `i_46[0]` 省略“列入人民法院和司法行政机关业务经费”，收窄带投影映射并单独无投影映射）
@[legal_model] def nvArt31p1BudgetGapModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 31) "1"
    "列入人民法院和司法行政机关业务经费").literalModel
    "相关补助与必需开支须列入人民法院和司法行政机关业务经费。"
    "上游结构字段省略本短语，此处单独作无投影原文字符映射；可执行规则见 `art31FundingAndRulesModel`。"
    [.art31p1BudgetGap]

@[legal_model] def nvArt31p1BudgetGapMapping : EnumerationMapping nvArt31p1BudgetGapModel :=
  nvArt31p1BudgetGapModel.mapSingleExplicit "列入人民法院和司法行政机关业务经费" [.art31p1BudgetGap]

@[legal_model] def nvArt31p1aModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 31) "1"
    "人民陪审员因参加审判活动应当享受的补助，人民法院和司法行政机关为实施人民陪审员制度所必需的开支，列入人民法院和司法行政机关业务经费，由相应政府财政予以保障。").literalModel
    "补助与必需开支由相应政府财政予以保障（不含上游省略的“列入人民法院和司法行政机关业务经费”）。"
    "仅核对第31条第一句已提取部分，规则见 `art31FundingAndRulesModel`。"
    [.art31p1Allowance, .art31p1Expense, .art31p1Treasury]

@[legal_model] def nvArt31p1aMapping : EnumerationMapping nvArt31p1aModel :=
  nvArt31p1aModel.mapAtoms
    [("人民陪审员因参加审判活动应当享受的补助", .art31p1Allowance),
     ("人民法院和司法行政机关为实施人民陪审员制度所必需的开支", .art31p1Expense),
     ("由相应政府财政予以保障", .art31p1Treasury)]

@[norm_projection] def nvArt31p1aProjection : EnumerationProjection nvArt31p1aModel :=
  nvArt31p1aMapping.statement .duty "相应政府财政"
    (decode := fun text => do
      guard (text == "予以保障")
      let a ← nvArt31p1aMapping.decode "人民陪审员因参加审判活动应当享受的补助"
      let b ← nvArt31p1aMapping.decode "人民法院和司法行政机关为实施人民陪审员制度所必需的开支"
      let c ← nvArt31p1aMapping.decode "由相应政府财政予以保障"
      return a ++ b ++ c)
    (prerequisites := ["人民陪审员因参加审判活动应当享受的补助", "人民法院和司法行政机关为实施人民陪审员制度所必需的开支"])

@[legal_model] def nvArt31p1bModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 31) "1"
    "具体办法由最高人民法院、国务院司法行政部门会同国务院财政部门制定。").literalModel
    "具体办法由最高人民法院、国务院司法行政部门会同国务院财政部门制定。"
    "仅核对第31条第二句，规则见 `art31FundingAndRulesModel`。"
    [.art31p1Rules]

@[legal_model] def nvArt31p1bMapping : EnumerationMapping nvArt31p1bModel :=
  nvArt31p1bModel.mapSingleExplicit
    "具体办法由最高人民法院、国务院司法行政部门会同国务院财政部门制定"
    [.art31p1Rules]

@[norm_projection] def nvArt31p1bProjection : EnumerationProjection nvArt31p1bModel :=
  nvArt31p1bMapping.statement .authority "最高人民法院、国务院司法行政部门会同国务院财政部门"
    (decode := nvArt31p1bMapping.decodeExact
      "制定具体办法"
      "具体办法由最高人民法院、国务院司法行政部门会同国务院财政部门制定")

-- 第32条（上游 `i_47[1]` 省略原决定的通过会议日期信息，收窄带投影映射并单独无投影映射）
@[legal_model] def nvArt32p1aModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 32) "1"
    "本法自公布之日起施行。").literalModel
    "本法自公布之日起施行。"
    "仅核对第32条第一句，规则见 `art32CommencementAndRepealModel`。"
    [.art32p1Effective]

@[legal_model] def nvArt32p1aMapping : EnumerationMapping nvArt32p1aModel :=
  nvArt32p1aModel.mapSingleExplicit "本法自公布之日起施行" [.art32p1Effective]

@[norm_projection] def nvArt32p1aProjection : EnumerationProjection nvArt32p1aModel :=
  nvArt32p1aMapping.statement .effect "本法"
    (decode := nvArt32p1aMapping.decodeExact "自公布之日起施行" "本法自公布之日起施行")
    (proceduralTiming := some "自公布之日起")

@[legal_model] def nvArt32p1MetaGapModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 32) "1"
    "2004年8月28日第十届全国人民代表大会常务委员会第十一次会议通过的").literalModel
    "2004年8月28日第十届全国人大常委会第十一次会议通过信息。"
    "上游结构字段省略本会议通过信息，此处单独作无投影原文字符映射。"
    [.art32p1MetaGap]

@[legal_model] def nvArt32p1MetaGapMapping : EnumerationMapping nvArt32p1MetaGapModel :=
  nvArt32p1MetaGapModel.mapSingleExplicit "2004年8月28日第十届全国人民代表大会常务委员会第十一次会议通过的" [.art32p1MetaGap]

@[legal_model] def nvArt32p1bModel : LegalModel (List RightsGuaranteeNormClause) :=
  (SourceText.inEdition ⟨"cn_02_044", "2018-04-27"⟩ (.ordinary 32) "1"
    "2004年8月28日第十届全国人民代表大会常务委员会第十一次会议通过的《全国人民代表大会常务委员会关于完善人民陪审员制度的决定》同时废止。").literalModel
    "《全国人民代表大会常务委员会关于完善人民陪审员制度的决定》同时废止。"
    "仅核对第32条第二句已提取部分，规则见 `art32CommencementAndRepealModel`。"
    [.art32p1Repeal]

@[legal_model] def nvArt32p1bMapping : EnumerationMapping nvArt32p1bModel :=
  nvArt32p1bModel.mapSingleExplicit
    "《全国人民代表大会常务委员会关于完善人民陪审员制度的决定》同时废止"
    [.art32p1Repeal]

@[norm_projection] def nvArt32p1bProjection : EnumerationProjection nvArt32p1bModel :=
  nvArt32p1bMapping.statement .effect "《全国人民代表大会常务委员会关于完善人民陪审员制度的决定》"
    (decode := nvArt32p1bMapping.decodeExact
      "同时废止"
      "《全国人民代表大会常务委员会关于完善人民陪审员制度的决定》同时废止")
    (proceduralTiming := some "本法施行之日")

end CnLaw.Semantics.Constitutional.PeopleAssessors.RightsManagementAndGuarantees
