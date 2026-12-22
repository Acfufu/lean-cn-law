import Init
import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# CnLaw.Semantics.CoOwnerTerminatePropertyMgmt — 《民法典》第 946 条、第 949 条业主共同决定解聘物业服务人与退出移交语义建模及守恒证明

版本与口径：本模块依据《民法典》（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行）合同编
第二十四章第九百四十六条、第九百四十九条（语料 `corpus/civil_code_contracts.md` 第 1613–1615 行、
第 1625–1627 行）及总则编第二百零一条第 1 款（语料 `corpus/civil_code_general.md`），对业主依照
法定程序共同决定解聘物业服务人时的提前书面通知期限、赔偿责任以及原物业服务人退出移交义务进行
Lean 4 正面核验。

计量口径：统一以分（fen）为货币计量单位（1 元 = 100 分）；日期以日序号自然数表示；提前通知期间
按《民法典》第 201 条第 1 款次日起算口径核验（书面通知送达当日不计入，自次日起计满规定日数后
方可解除，即 `noticeDay + requiredDays ≤ terminationDay`）；书面通知日、合同另行约定的通知日数、
物业服务人损失、终止后物业费及业主交接损失均以 `Option Nat` 承载（`none` 表示未通知、无约定或
未发生），不静默归零。条款编号以阿拉伯数字简称指代语料汉字条号。

1. **业主解聘物业的法定程序与提前六十日书面通知**（第 946 条第 1 款）：“业主依照法定程序共同决定解聘物业服务人的，可以解除物业服务合同。决定解聘的，应当提前六十日书面通知物业服务人，但是合同对通知期限另有约定的除外。”
   未依法定程序共同决定或未书面通知（`writtenNoticeDay = none`）的，解聘通知要件不成立
   （`art946_without_joint_decision_fails`、`art946_no_written_notice_fails`）；合同未另行约定
   （`agreedNoticeDays = none`）时适用法定 60 日，另有约定（`some d`）时以约定期限为准
   （`art946_default_notice_days_none`、`art946_contractual_notice_days_override`）。具体算例：
   第 100 日书面通知时，无约定情形下第 100 日（当日不计入）与第 159 日（仅满 59 日）均不满足，
   第 160 日（恰满 60 日）满足（`art946_sixty_day_notice_concrete`）；合同另行约定 30 日时，
   第 129 日不满足、第 130 日满足（`art946_contractual_override_concrete`）。

2. **业主解聘后的损失赔偿与不可归责免责**（第 946 条第 2 款）：“依据前款规定解除合同造成物业服务人损失的，除不可归责于业主的事由外，业主应当赔偿损失。”
   依法解除且属不可归责于业主的事由的，业主不负赔偿责任（`art946_non_attributable_exempts_owners`）；
   非不可归责于业主的，业主应当赔偿物业服务人损失（`art946_attributable_owners_compensate`）。

3. **合同终止后原物业服务人的退出移交义务与违约后果**（第 949 条）：合同终止的，原物业服务人应当
   依第 949 条第 1 款退出物业服务区域、交还用房设施资料、配合交接并如实告知；“原物业服务人违反前款规定的，不得请求业主支付物业服务合同终止后的物业费；造成业主损失的，应当赔偿损失。”
   原物业服务人违反移交义务的，丧失终止后物业费请求权并须赔偿业主损失
   （`art949_breach_bars_post_termination_fee`、`art949_breach_triggers_owner_damages`）；
   依约履行移交义务的，不产生第 949 条第 2 款违约赔偿，且保留终止后接管前期间的物业费请求资格
   （`art949_compliant_handover_no_breach_damages`）。具体算例：物业损失 80,000 元、终止后物业费
   20,000 元、业主交接损失 15,000 元下，可归责解聘业主赔 80,000 元、不可归责赔 0 元；原物业拒绝
   移交时 20,000 元物业费请求归零且赔业主 15,000 元（`art946_949_compensation_and_handover_concrete`）。

4. **双项金额守恒不变量**（第 946 条第 2 款、第 949 条第 2 款）：业主应赔额与物业服务人自担额之和
   恒等于物业服务人总损失（`art946_provider_loss_conserved`）；准予请求的终止后物业费与丧失请求权
   的物业费之和恒等于主张的终止后物业费总额（`art949_post_fee_conserved`）。

建模边界：本模块不建模业主共同决定的参与人数、专有部分面积占比及表决票核对——该部分已由
`CnLaw/Semantics/CivilCommercial/Property/OwnersVoting.lean` 与
`CnLaw/Semantics/CivilCommercial/Property/OwnersBallots.lean`（《民法典》第 278 条）统一核验，
本模块将其结果作为 `statutoryJointDecision` 输入，专注核验第 946 条解聘通知与赔偿及第 949 条
退出移交后果。期间末日遇法定休假日的顺延调整（第 203 条）及通用时效规则由
`CnLaw/Semantics/CivilCommercial/GeneralProvisions/CivilTimeLimits.lean` 另行处理，个案适用的
末日调整须另行核定。本模块亦不建模不可归责事由的事实认定、合理退出期限的个案裁量、损失数额举证、
第 950 条接管前继续服务的具体费率，以及《最高人民法院关于审理物业服务纠纷案件适用法律若干问题的解释》
（法释〔2020〕17 号）第 3 条已预收物业费退还的账目清算——裁量事实由审理者认定。
-/

namespace CnLaw.Semantics.CoOwnerTerminatePropertyMgmt

/-! ## 一、法定通知期限与解聘移交案件结构（第 946 条、第 949 条） -/

/-- 第 946 条第 1 款法定提前通知日数：六十日。 -/
@[legal_model]
def statutoryNoticeDays : Nat := 60

/-- 实际适用的提前通知日数（第 946 条第 1 款）：“决定解聘的，应当提前六十日书面通知物业服务人，但是合同对通知期限另有约定的除外。” -/
@[legal_model]
def effectiveNoticeDays (agreedNoticeDays : Option Nat) : Nat :=
  agreedNoticeDays.getD statutoryNoticeDays

/-- 第 946 条、第 949 条业主解聘物业服务人及退出移交案件输入。 -/
@[legal_model]
structure PropertyMgmtTerminationCase where
  statutoryJointDecision : Bool
  writtenNoticeDay : Option Nat
  terminationDay : Nat
  agreedNoticeDays : Option Nat
  nonAttributableToOwners : Bool
  providerLossFen : Option Nat
  handoverComplied : Bool
  postTerminationFeeFen : Option Nat
  ownerHandoverLossFen : Option Nat
  deriving Repr, DecidableEq

/-- 提前书面通知期限核验（第 946 条第 1 款、第 201 条第 1 款）：“按照年、月、日计算期间的，开始的当日不计入，自下一日开始计算。”
书面通知送达当日不计入，须自次日起计满规定日数（`noticeDay + effectiveNoticeDays ≤ terminationDay`）。 -/
@[legal_model]
def noticePeriodSatisfied (c : PropertyMgmtTerminationCase) : Bool :=
  match c.writtenNoticeDay with
  | none => false
  | some nd => nd + effectiveNoticeDays c.agreedNoticeDays ≤ c.terminationDay

/-- 业主依第 946 条第 1 款合法通知解除物业服务合同的要件判定：“业主依照法定程序共同决定解聘物业服务人的，可以解除物业服务合同。决定解聘的，应当提前六十日书面通知物业服务人，但是合同对通知期限另有约定的除外。” -/
@[legal_model]
def canTerminateProperly (c : PropertyMgmtTerminationCase) : Bool :=
  c.statutoryJointDecision && noticePeriodSatisfied c

/-- 业主依据第 946 条第 2 款应向物业服务人赔偿的损失（分）：“依据前款规定解除合同造成物业服务人损失的，除不可归责于业主的事由外，业主应当赔偿损失。” -/
@[legal_model]
def ownerCompensationDueFen (c : PropertyMgmtTerminationCase) : Option Nat :=
  if canTerminateProperly c && !c.nonAttributableToOwners then
    c.providerLossFen
  else
    none

/-- 物业服务人未获业主赔偿而自行承担的损失（分）。 -/
@[legal_model]
def providerSelfBorneLossFen (c : PropertyMgmtTerminationCase) : Nat :=
  c.providerLossFen.getD 0 - (ownerCompensationDueFen c).getD 0

/-- 原物业服务人依第 949 条第 2 款可请求的合同终止后物业费（分）：“原物业服务人违反前款规定的，不得请求业主支付物业服务合同终止后的物业费；造成业主损失的，应当赔偿损失。” -/
@[legal_model]
def postTerminationFeeAllowedFen (c : PropertyMgmtTerminationCase) : Option Nat :=
  if canTerminateProperly c && c.handoverComplied then
    c.postTerminationFeeFen
  else
    none

/-- 原物业服务人丧失请求权的合同终止后物业费（分）。 -/
@[legal_model]
def forfeitedPostTerminationFeeFen (c : PropertyMgmtTerminationCase) : Nat :=
  c.postTerminationFeeFen.getD 0 - (postTerminationFeeAllowedFen c).getD 0

/-- 原物业服务人违反第 949 条第 1 款退出移交义务时应向业主赔偿的损失（分）。 -/
@[legal_model]
def providerBreachDamagesFen (c : PropertyMgmtTerminationCase) : Option Nat :=
  if canTerminateProperly c && !c.handoverComplied then
    c.ownerHandoverLossFen
  else
    none

/-! ## 二、提前通知期限与法定程序要件（第 946 条第 1 款） -/

/-- 法定默认六十日（第 946 条第 1 款）：合同对通知期限未另行约定（`none`）时，适用 60 日。 -/
theorem art946_default_notice_days_none :
    effectiveNoticeDays none = 60 := by
  rfl

/-- 合同约定优先（第 946 条第 1 款）：合同对通知期限另有约定（`some d`）时，以 `d` 日为准。 -/
theorem art946_contractual_notice_days_override (d : Nat) :
    effectiveNoticeDays (some d) = d := by
  rfl

/-- 未书面通知不成立（第 946 条第 1 款）：书面通知日为 `none` 时，提前通知要件与合法解除要件均不成立。 -/
theorem art946_no_written_notice_fails (c : PropertyMgmtTerminationCase)
    (hn : c.writtenNoticeDay = none) :
    noticePeriodSatisfied c = false ∧ canTerminateProperly c = false := by
  simp [noticePeriodSatisfied, canTerminateProperly, hn]

/-- 未经法定程序共同决定不成立（第 946 条第 1 款）：未经业主依照法定程序共同决定解聘的，不得依本条解除。 -/
theorem art946_without_joint_decision_fails (c : PropertyMgmtTerminationCase)
    (hd : c.statutoryJointDecision = false) :
    canTerminateProperly c = false := by
  simp [canTerminateProperly, hd]

/-- 合法解聘充要条件（第 946 条第 1 款）：业主依法解聘成立当且仅当完成法定程序共同决定且满足提前书面通知期限。 -/
theorem art946_termination_iff (c : PropertyMgmtTerminationCase) :
    canTerminateProperly c = true ↔
      c.statutoryJointDecision = true ∧
      ∃ nd, c.writtenNoticeDay = some nd ∧
        nd + effectiveNoticeDays c.agreedNoticeDays ≤ c.terminationDay := by
  cases hnd : c.writtenNoticeDay with
  | none =>
    simp [canTerminateProperly, noticePeriodSatisfied, hnd]
  | some nd =>
    simp [canTerminateProperly, noticePeriodSatisfied, hnd]

/-! ## 三、解聘后的损失赔偿与退出移交后果（第 946 条第 2 款、第 949 条） -/

/-- 不可归责于业主免责（第 946 条第 2 款）：造成物业服务人损失系不可归责于业主的事由的，业主不负赔偿责任。 -/
theorem art946_non_attributable_exempts_owners (c : PropertyMgmtTerminationCase)
    (h : c.nonAttributableToOwners = true) :
    ownerCompensationDueFen c = none := by
  simp [ownerCompensationDueFen, h]

/-- 可归责解聘业主赔偿（第 946 条第 2 款）：业主依法解除合同且非不可归责于业主的，应当赔偿物业服务人损失。 -/
theorem art946_attributable_owners_compensate (c : PropertyMgmtTerminationCase)
    (ht : canTerminateProperly c = true) (hna : c.nonAttributableToOwners = false) :
    ownerCompensationDueFen c = c.providerLossFen := by
  simp [ownerCompensationDueFen, ht, hna]

/-- 物业服务人损失缺失（`none`）：未发生或未主张损失时，业主应赔额恒为 `none`。 -/
theorem art946_none_provider_loss_zero (c : PropertyMgmtTerminationCase)
    (hl : c.providerLossFen = none) :
    ownerCompensationDueFen c = none := by
  by_cases h : canTerminateProperly c && !c.nonAttributableToOwners
  · simp [ownerCompensationDueFen, h, hl]
  · simp [ownerCompensationDueFen, h]

/-- 违反移交义务不得请求终止后物业费（第 949 条第 2 款）：原物业服务人违反第 949 条第 1 款义务的，
终止后物业费请求权恒为 `none`。 -/
theorem art949_breach_bars_post_termination_fee (c : PropertyMgmtTerminationCase)
    (hb : c.handoverComplied = false) :
    postTerminationFeeAllowedFen c = none := by
  simp [postTerminationFeeAllowedFen, hb]

/-- 违反移交义务须赔偿业主损失（第 949 条第 2 款）：合同依法终止且原物业服务人违反退出移交义务的，
应当赔偿由此造成的业主损失。 -/
theorem art949_breach_triggers_owner_damages (c : PropertyMgmtTerminationCase)
    (ht : canTerminateProperly c = true) (hb : c.handoverComplied = false) :
    providerBreachDamagesFen c = c.ownerHandoverLossFen := by
  simp [providerBreachDamagesFen, ht, hb]

/-- 依约履行移交义务不触发违约赔偿（第 949 条第 2 款）：原物业服务人依约完成退出移交的，不承担违约赔偿，
并保留合同终止后物业费请求资格。 -/
theorem art949_compliant_handover_no_breach_damages (c : PropertyMgmtTerminationCase)
    (ht : canTerminateProperly c = true) (hc : c.handoverComplied = true) :
    providerBreachDamagesFen c = none ∧
    postTerminationFeeAllowedFen c = c.postTerminationFeeFen := by
  simp [providerBreachDamagesFen, postTerminationFeeAllowedFen, ht, hc]

/-! ## 四、金额守恒不变量 -/

/-- 第 946 条第 2 款损失分担守恒：业主应赔数额与物业服务人自担数额之和恒等于物业服务人总损失。 -/
theorem art946_provider_loss_conserved (c : PropertyMgmtTerminationCase) :
    (ownerCompensationDueFen c).getD 0 + providerSelfBorneLossFen c = c.providerLossFen.getD 0 := by
  by_cases h : canTerminateProperly c && !c.nonAttributableToOwners
  · simp [ownerCompensationDueFen, providerSelfBorneLossFen, h]
  · simp [ownerCompensationDueFen, providerSelfBorneLossFen, h]

/-- 第 949 条第 2 款终止后物业费守恒：准予请求额与丧失请求权额之和恒等于主张的终止后物业费总额。 -/
theorem art949_post_fee_conserved (c : PropertyMgmtTerminationCase) :
    (postTerminationFeeAllowedFen c).getD 0 + forfeitedPostTerminationFeeFen c =
      c.postTerminationFeeFen.getD 0 := by
  by_cases h : canTerminateProperly c && c.handoverComplied
  · simp [postTerminationFeeAllowedFen, forfeitedPostTerminationFeeFen, h]
  · simp [postTerminationFeeAllowedFen, forfeitedPostTerminationFeeFen, h]

/-! ## 五、具体算例（`decide` 零公理核验） -/

/-- 法定六十日通知期限两侧具体算例（第 946 条第 1 款、第 201 条第 1 款）：第 100 日书面通知且无另行约定时，
第 100 日（当日不计入）与第 159 日（仅满 59 日）不满足，第 160 日（恰满 60 日）满足；未书面通知（`none`）不满足。 -/
theorem art946_sixty_day_notice_concrete :
    let mk (nd : Option Nat) (td : Nat) : PropertyMgmtTerminationCase :=
      { statutoryJointDecision := true
        writtenNoticeDay := nd
        terminationDay := td
        agreedNoticeDays := none
        nonAttributableToOwners := false
        providerLossFen := some 8000000
        handoverComplied := true
        postTerminationFeeFen := some 2000000
        ownerHandoverLossFen := some 1500000 }
    canTerminateProperly (mk (some 100) 100) = false ∧
    canTerminateProperly (mk (some 100) 159) = false ∧
    canTerminateProperly (mk (some 100) 160) = true ∧
    canTerminateProperly (mk none 200) = false := by
  decide

/-- 合同另行约定通知期限具体算例（第 946 条第 1 款）：第 100 日书面通知、第 130 日解除，无约定时不满足，
合同另行约定 30 日时第 130 日满足而第 129 日（仅满 29 日）不满足。 -/
theorem art946_contractual_override_concrete :
    let mk (ag : Option Nat) (td : Nat) : PropertyMgmtTerminationCase :=
      { statutoryJointDecision := true
        writtenNoticeDay := some 100
        terminationDay := td
        agreedNoticeDays := ag
        nonAttributableToOwners := false
        providerLossFen := none
        handoverComplied := true
        postTerminationFeeFen := none
        ownerHandoverLossFen := none }
    canTerminateProperly (mk none 130) = false ∧
    canTerminateProperly (mk (some 30) 129) = false ∧
    canTerminateProperly (mk (some 30) 130) = true := by
  decide

/-- 解聘赔偿与拒绝移交后果具体算例（第 946 条第 2 款、第 949 条第 2 款）：物业损失 80,000 元、终止后物业费
20,000 元、业主交接损失 15,000 元，可归责解聘时业主赔 80,000 元、不可归责时赔 0 元；原物业拒绝移交时
终止后 20,000 元物业费归零且赔业主 15,000 元，依约移交时保留 20,000 元请求资格且赔 0 元。 -/
theorem art946_949_compensation_and_handover_concrete :
    let base : PropertyMgmtTerminationCase :=
      { statutoryJointDecision := true
        writtenNoticeDay := some 100
        terminationDay := 160
        agreedNoticeDays := none
        nonAttributableToOwners := false
        providerLossFen := some 8000000
        handoverComplied := true
        postTerminationFeeFen := some 2000000
        ownerHandoverLossFen := some 1500000 }
    ownerCompensationDueFen base = some 8000000 ∧
    ownerCompensationDueFen { base with nonAttributableToOwners := true } = none ∧
    postTerminationFeeAllowedFen { base with handoverComplied := false } = none ∧
    providerBreachDamagesFen { base with handoverComplied := false } = some 1500000 ∧
    postTerminationFeeAllowedFen base = some 2000000 ∧
    providerBreachDamagesFen base = none := by
  decide

/-- Main.lean 演示输出入口：第 946/949 条业主解聘物业与退出移交具体算例演示。 -/
@[legal_auxiliary "Main.lean 演示输出入口"]
def demoOutput : IO Unit := do
  let day159 : PropertyMgmtTerminationCase :=
    { statutoryJointDecision := true, writtenNoticeDay := some 100, terminationDay := 159,
      agreedNoticeDays := none, nonAttributableToOwners := false, providerLossFen := some 8000000,
      handoverComplied := true, postTerminationFeeFen := some 2000000, ownerHandoverLossFen := some 1500000 }
  let day160 : PropertyMgmtTerminationCase := { day159 with terminationDay := 160 }
  let refuseHandover : PropertyMgmtTerminationCase := { day160 with handoverComplied := false }
  IO.println ""
  IO.println "《民法典》第946/949条业主共同决定解聘物业服务人与退出移交"
  IO.println s!"    - 第946条第1款通知期(第100日书面通知/法定60日): 第159日={canTerminateProperly day159} / 第160日={canTerminateProperly day160}"
  IO.println s!"    - 第949条第2款移交后果(终止后物业费20,000元/业主损失15,000元): 依约移交费={repr (postTerminationFeeAllowedFen day160)} / 拒绝移交费={repr (postTerminationFeeAllowedFen refuseHandover)} / 拒绝移交赔={repr (providerBreachDamagesFen refuseHandover)}"

/-! ## NormVerify 类型化法条锚定与投影 -/

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive PropertyMgmtTerminationNormClause where
  | art946p1TermCond
  | art946p1TermPerm
  | art946p1NoticeCond
  | art946p1NoticeDuty
  | art946p1NoticeExc
  | art946p2CondExc
  | art946p2Duty
  | art949p1Cond
  | art949p1Duty
  | art949p2FeeCond
  | art949p2FeeBar
  | art949p2DamCond
  | art949p2DamDuty
  deriving DecidableEq, Repr

@[legal_model]
def art946P1TerminateRuleModel : LegalModel (PropertyMgmtTerminationCase → Bool) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 946, "1"⟩,
      "业主依照法定程序共同决定解聘物业服务人的，可以解除物业服务合同。"⟩
    "第946条第1款第1句规定业主依照法定程序共同决定解聘物业服务人时可以解除合同。"
    "对应本模块 canTerminateProperly。"
    canTerminateProperly

@[legal_model]
def art946P1NoticeRuleModel :
    LegalModel (Nat × (Option Nat → Nat) × (PropertyMgmtTerminationCase → Bool)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 946, "1"⟩,
      "决定解聘的，应当提前六十日书面通知物业服务人，但是合同对通知期限另有约定的除外。"⟩
    "第946条第1款第2句规定决定解聘应提前六十日书面通知，合同另有约定除外。"
    "对应本模块 statutoryNoticeDays、effectiveNoticeDays 与 noticePeriodSatisfied。"
    (statutoryNoticeDays, effectiveNoticeDays, noticePeriodSatisfied)

@[legal_model]
def art946P2RuleModel :
    LegalModel ((PropertyMgmtTerminationCase → Option Nat) × (PropertyMgmtTerminationCase → Nat)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 946, "2"⟩,
      "依据前款规定解除合同造成物业服务人损失的，除不可归责于业主的事由外，业主应当赔偿损失。"⟩
    "第946条第2款规定依据前款解除合同造成物业服务人损失时除不可归责事由外业主应当赔偿损失。"
    "对应本模块 ownerCompensationDueFen 与 providerSelfBorneLossFen。"
    (ownerCompensationDueFen, providerSelfBorneLossFen)

@[legal_model]
def art949P1RuleModel :
    LegalModel ((PropertyMgmtTerminationCase → Option Nat) × (PropertyMgmtTerminationCase → Option Nat)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 949, "1"⟩,
      "物业服务合同终止的，原物业服务人应当在约定期限或者合理期限内退出物业服务区域，将物业服务用房、相关设施、物业服务所必需的相关资料等交还给业主委员会、决定自行管理的业主或者其指定的人，配合新物业服务人做好交接工作，并如实告知物业的使用和管理状况。"⟩
    "第949条第1款规定物业服务合同终止后原物业服务人的退出、交还、配合交接与如实告知义务。"
    "对应本模块 postTerminationFeeAllowedFen 与 providerBreachDamagesFen 移交合规前提。"
    (postTerminationFeeAllowedFen, providerBreachDamagesFen)

@[legal_model]
def art949P2FeeRuleModel :
    LegalModel ((PropertyMgmtTerminationCase → Option Nat) × (PropertyMgmtTerminationCase → Nat)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 949, "2"⟩,
      "原物业服务人违反前款规定的，不得请求业主支付物业服务合同终止后的物业费"⟩
    "第949条第2款前段规定原物业服务人违反退出移交义务不得请求支付终止后的物业费。"
    "对应本模块 postTerminationFeeAllowedFen 与 forfeitedPostTerminationFeeFen。"
    (postTerminationFeeAllowedFen, forfeitedPostTerminationFeeFen)

@[legal_model]
def art949P2DamagesRuleModel : LegalModel (PropertyMgmtTerminationCase → Option Nat) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 949, "2"⟩,
      "造成业主损失的，应当赔偿损失。"⟩
    "第949条第2款后段规定原物业服务人违反退出移交义务造成业主损失的应当赔偿损失。"
    "对应本模块 providerBreachDamagesFen。"
    providerBreachDamagesFen

@[legal_model]
def art946P1TerminateClauses : LegalModel (List PropertyMgmtTerminationNormClause) :=
  art946P1TerminateRuleModel.withExpected [.art946p1TermCond, .art946p1TermPerm]
    "第946条第1款第1句业主共同决定解聘解除权条款。"
    "对应全国库第946条第1款第1条许可记录。"

@[legal_model]
def art946P1TerminateMapping : EnumerationMapping art946P1TerminateClauses :=
  art946P1TerminateClauses.mapAtoms
    [("业主依照法定程序共同决定解聘物业服务人的", .art946p1TermCond),
     ("可以解除物业服务合同", .art946p1TermPerm)]

@[norm_projection]
def art946P1TerminateProjection : EnumerationProjection art946P1TerminateClauses :=
  art946P1TerminateMapping.statement .permission "业主"
    (prerequisites := ["依照法定程序共同决定解聘物业服务人"])
    (decode := fun text => do
      let core ← art946P1TerminateMapping.decodeWrapped "可以" "" text
      let cond ← art946P1TerminateMapping.decode "业主依照法定程序共同决定解聘物业服务人的"
      return cond ++ core)
    (variants := [(fun t => t.replace "解除物业服务合同" "继续强制续约", none)])
    (wrongActors := ["物业服务人"])

@[legal_model]
def art946P1NoticeClauses : LegalModel (List PropertyMgmtTerminationNormClause) :=
  art946P1NoticeRuleModel.withExpected [.art946p1NoticeCond, .art946p1NoticeDuty, .art946p1NoticeExc]
    "第946条第1款第2句提前六十日书面通知义务条款。"
    "对应全国库第946条第1款第2条义务记录。"

@[legal_model]
def art946P1NoticeMapping : EnumerationMapping art946P1NoticeClauses :=
  art946P1NoticeClauses.mapAtoms
    [("决定解聘的", .art946p1NoticeCond),
     ("应当提前六十日书面通知物业服务人", .art946p1NoticeDuty),
     ("但是合同对通知期限另有约定的除外", .art946p1NoticeExc)]

@[norm_projection]
def art946P1NoticeProjection : EnumerationProjection art946P1NoticeClauses :=
  art946P1NoticeMapping.statement .duty "业主"
    (prerequisites := ["决定解聘物业服务人"])
    (exceptions := ["合同对通知期限另有约定的除外"])
    (proceduralTiming := some "提前六十日")
    (quantityConstraint := some "六十日")
    (decode := fun text => do
      let core ← art946P1NoticeMapping.decodeWrapped "应当" "" text
      let cond ← art946P1NoticeMapping.decode "决定解聘的"
      let exc ← art946P1NoticeMapping.decode "但是合同对通知期限另有约定的除外"
      return cond ++ core ++ exc)
    (variants := [(fun t => t.replace "提前六十日" "提前三日", none)])
    (wrongActors := ["物业服务人"])

@[legal_model]
def art946P2Clauses : LegalModel (List PropertyMgmtTerminationNormClause) :=
  art946P2RuleModel.withExpected [.art946p2CondExc, .art946p2Duty]
    "第946条第2款业主解聘赔偿损失义务及例外条款。"
    "对应全国库第946条第2款义务记录。"

@[legal_model]
def art946P2Mapping : EnumerationMapping art946P2Clauses :=
  art946P2Clauses.mapAtoms
    [("依据前款规定解除合同造成物业服务人损失的，除不可归责于业主的事由外", .art946p2CondExc),
     ("业主应当赔偿损失", .art946p2Duty)]

@[norm_projection]
def art946P2Projection : EnumerationProjection art946P2Clauses :=
  art946P2Mapping.statement .duty "业主"
    (prerequisites := ["依据前款规定解除合同造成物业服务人损失"])
    (exceptions := ["不可归责于业主的事由"])
    (decode := fun text => do
      let core ← art946P2Mapping.decodeWrapped "业主应当" "" text
      let cond ← art946P2Mapping.decode "依据前款规定解除合同造成物业服务人损失的，除不可归责于业主的事由外"
      return cond ++ core)
    (variants := [(fun t => t.replace "赔偿损失" "免于赔偿损失", none)])
    (wrongActors := ["物业服务人"])

@[legal_model]
def art949P1Clauses : LegalModel (List PropertyMgmtTerminationNormClause) :=
  art949P1RuleModel.withExpected [.art949p1Cond, .art949p1Duty]
    "第949条第1款原物业服务人退出移交与告知义务条款。"
    "对应全国库第949条第1款义务记录。"

@[legal_model]
def art949P1Mapping : EnumerationMapping art949P1Clauses :=
  art949P1Clauses.mapAtoms
    [("物业服务合同终止的", .art949p1Cond),
     ("原物业服务人应当在约定期限或者合理期限内退出物业服务区域，将物业服务用房、相关设施、物业服务所必需的相关资料等交还给业主委员会、决定自行管理的业主或者其指定的人，配合新物业服务人做好交接工作，并如实告知物业的使用和管理状况", .art949p1Duty)]

@[norm_projection]
def art949P1Projection : EnumerationProjection art949P1Clauses :=
  art949P1Mapping.statement .duty "原物业服务人"
    (prerequisites := ["物业服务合同终止"])
    (proceduralTiming := some "约定期限或者合理期限内")
    (decode := fun text => do
      let core ← art949P1Mapping.decodeExact
        "退出物业服务区域，交还物业服务用房、相关设施、相关资料，配合交接工作，如实告知物业使用和管理状况"
        "原物业服务人应当在约定期限或者合理期限内退出物业服务区域，将物业服务用房、相关设施、物业服务所必需的相关资料等交还给业主委员会、决定自行管理的业主或者其指定的人，配合新物业服务人做好交接工作，并如实告知物业的使用和管理状况"
        text
      let cond ← art949P1Mapping.decode "物业服务合同终止的"
      return cond ++ core)
    (variants := [(fun t => t.replace "退出物业服务区域" "继续占有物业服务区域", none)])
    (wrongActors := ["业主"])

@[legal_model]
def art949P2FeeClauses : LegalModel (List PropertyMgmtTerminationNormClause) :=
  art949P2FeeRuleModel.withExpected [.art949p2FeeCond, .art949p2FeeBar]
    "第949条第2款前段违约不得请求终止后物业费条款。"
    "对应全国库第949条第2款第1条禁止记录。"

@[legal_model]
def art949P2FeeMapping : EnumerationMapping art949P2FeeClauses :=
  art949P2FeeClauses.mapAtoms
    [("原物业服务人违反前款规定的", .art949p2FeeCond),
     ("不得请求业主支付物业服务合同终止后的物业费", .art949p2FeeBar)]

@[norm_projection]
def art949P2FeeProjection : EnumerationProjection art949P2FeeClauses :=
  art949P2FeeMapping.statement .prohibition "原物业服务人"
    (prerequisites := ["违反前款规定"])
    (decode := fun text => do
      let core ← art949P2FeeMapping.decode text
      let cond ← art949P2FeeMapping.decode "原物业服务人违反前款规定的"
      return cond ++ core)
    (variants := [(fun t => t.replace "不得请求" "有权加倍请求", none)])
    (wrongActors := ["业主"])

@[legal_model]
def art949P2DamagesClauses : LegalModel (List PropertyMgmtTerminationNormClause) :=
  art949P2DamagesRuleModel.withExpected [.art949p2DamCond, .art949p2DamDuty]
    "第949条第2款后段违约造成业主损失赔偿条款。"
    "对应全国库第949条第2款第2条义务记录。"

@[legal_model]
def art949P2DamagesMapping : EnumerationMapping art949P2DamagesClauses :=
  art949P2DamagesClauses.mapAtoms
    [("造成业主损失的", .art949p2DamCond),
     ("应当赔偿损失", .art949p2DamDuty)]

@[norm_projection]
def art949P2DamagesProjection : EnumerationProjection art949P2DamagesClauses :=
  art949P2DamagesMapping.statement .duty "原物业服务人"
    (prerequisites := ["违反前款规定造成业主损失"])
    (decode := fun text => do
      let core ← art949P2DamagesMapping.decodeWrapped "应当" "" text
      let cond ← art949P2DamagesMapping.decode "造成业主损失的"
      return cond ++ core)
    (variants := [(fun t => t.replace "赔偿损失" "免于赔偿损失", none)])
    (wrongActors := ["业主"])

end CnLaw.Semantics.CoOwnerTerminatePropertyMgmt
