import CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions
import CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.GeneralAndFormation

/-!
# 《中华人民共和国合伙企业法》第四章合伙企业解散、清算
（第 85–92 条，共 8 条）

法源：《中华人民共和国合伙企业法》（2006 年修订，2007-06-01 施行，`cn_03_012`）。
官方公开文本：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html

核心建模要点：
1. 第 85 条第（四）项“合伙人已不具备法定人数满三十天”采用 `TimePeriod.Ymd` 精确公历序数日差，
   并对“满三十天”是否包含第 30 天当日（`30 ≤ d` vs `30 < d`）建立 `.unverified` 双候选解释，
   全称证明二者仅在 `elapsedDays = 30` 处分歧；
2. 第 86 条 15 日指定清算人与法院指定申请、第 88 条 10 日通知 / 60 日公告 / 30 日与 45 日申报债权、
   第 90 条 15 日报送清算报告均接入 `TimePeriod` 精确公历期间内核；
3. 第 89 条四级法定清偿顺位与剩余财产分配采用人民币整数“分”精确瀑布模型，全称证明资金守恒、
   严格先后顺位单调性与正余值充要条件；
4. 第 91 条与第 92 条分别刻画注销后与宣告破产后普通合伙人无限连带责任的存续边界。
-/

namespace CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.DissolutionAndLiquidation
open CnLaw CnLaw.Organization CnLaw.TimePeriod CnLaw.Interpretation
open CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions
open CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.GeneralAndFormation

/-! ## 第 85 条 · 七类法定解散事由及“不具备法定人数满三十天”公历双读法 -/

@[legal_source]
def art85Source : LawSource.SourceText :=
  family.source .v2006 85 "0" "合伙企业有下列情形之一的，应当解散：\n（一）合伙期限届满，合伙人决定不再经营；\n（二）合伙协议约定的解散事由出现；\n（三）全体合伙人决定解散；\n（四）合伙人已不具备法定人数满三十天；\n（五）合伙协议约定的合伙目的已经实现或者无法实现；\n（六）依法被吊销营业执照、责令关闭或者被撤销；\n（七）法律、行政法规规定的其他原因。"

@[legal_model, legal_non_action]
inductive DissolutionGround where
  | termExpiredAndStopOperating
  | agreedDissolutionEvent
  | unanimousDissolutionDecision
  | statutoryHeadcountShortfall30Days
  | purposeAchievedOrImpossible
  | licenseRevokedClosedOrCancelled
  | otherStatutoryOrAdminRegCause
  deriving DecidableEq, Repr

@[legal_model]
def art85DissolutionGrounds : LegalModel (List DissolutionGround) :=
  LegalModel.literal art85Source
    "第 85 条明列七类应当解散合伙企业的法定情形。"
    "有限合伙企业仅剩有限合伙人时的专项解散规则另见第 75 条。"
    [.termExpiredAndStopOperating, .agreedDissolutionEvent, .unanimousDissolutionDecision,
     .statutoryHeadcountShortfall30Days, .purposeAchievedOrImpossible,
     .licenseRevokedClosedOrCancelled, .otherStatutoryOrAdminRegCause]

@[legal_model]
def art85DissolutionGroundTerms : LegalModel.EnumerationMapping art85DissolutionGrounds :=
  art85DissolutionGrounds.mapAtoms
    [("合伙期限届满，合伙人决定不再经营", .termExpiredAndStopOperating),
     ("合伙协议约定的解散事由出现", .agreedDissolutionEvent),
     ("全体合伙人决定解散", .unanimousDissolutionDecision),
     ("合伙人已不具备法定人数满三十天", .statutoryHeadcountShortfall30Days),
     ("合伙协议约定的合伙目的已经实现或者无法实现", .purposeAchievedOrImpossible),
     ("依法被吊销营业执照、责令关闭或者被撤销", .licenseRevokedClosedOrCancelled),
     ("法律、行政法规规定的其他原因", .otherStatutoryOrAdminRegCause)]

/-- 第 85 条第（四）项“满三十天”的两种边界读法（供法学复核）：
- `.atLeast30Days`：公历序数日差达到 30 天（`30 ≤ d`，即满 30 整日触发）；
- `.strictlyExceeds30Days`：公历序数日差严格超过 30 天（`30 < d`，即第 31 天起触发）。 -/
@[legal_model, legal_non_action]
inductive ThirtyDayThresholdReading where
  | atLeast30Days
  | strictlyExceeds30Days
  deriving DecidableEq, Repr

@[legal_model]
def art85ThirtyDayReadings : LegalModel (List ThirtyDayThresholdReading) :=
  LegalModel.literal art85Source
    "对第 85 条第（四）项“满三十天”并列呈现含第 30 日（30 ≤ d）与严格超过 30 日（30 < d）两读法。"
    "两读法仅并列呈现供法学复核，不预设权威排序。"
    [.atLeast30Days, .strictlyExceeds30Days]

@[legal_model]
def art85ThirtyDayReadingTerms : LegalModel.EnumerationMapping art85ThirtyDayReadings :=
  art85ThirtyDayReadings.mapSingle "满三十天"

/-- 基于 `TimePeriod.Ymd` 精确公历序数日计算不具备法定人数持续天数：
- 任一日期缺失、非法或发生时间倒置（`currentDay < shortfallStartDay`）均返回 `none`（在三值中保持 `.undetermined`）。 -/
@[legal_model]
def art85ShortfallElapsedDays? (startDay? currentDay? : Option Ymd) : Option Nat :=
  match startDay?, currentDay? with
  | some s, some c =>
    if s.valid && c.valid && s.le c then
      some (c.toOrdinal - s.toOrdinal)
    else none
  | _, _ => none

@[legal_model]
def art85Item4HeadcountShortfallTriggered :
    LegalModel (ThirtyDayThresholdReading → FactStatus → Option Ymd → Option Ymd → FactStatus) :=
  LegalModel.literal art85Source
    "合伙人持续不具备法定人数且合法公历日差达到所选“满三十天”阈值时，触发第 85 条第（四）项解散事由；日期缺失、非法或倒置时保持待定。"
    "两种“满三十天”边界读法并列呈现，不预选其一。"
    (fun reading lacksStatutoryHeadcount startDay? currentDay? =>
      let durationMet := match art85ShortfallElapsedDays? startDay? currentDay? with
        | none => FactStatus.undetermined
        | some d =>
          match reading with
          | .atLeast30Days => FactStatus.ofBool (decide (30 ≤ d))
          | .strictlyExceeds30Days => FactStatus.ofBool (decide (30 < d))
      lacksStatutoryHeadcount.and durationMet)
    (externalFacts := ["合伙人是否持续不具备法定人数", "开始不具备法定人数的公历日期与核查公历日期"])

/-- 第 85 条第（四）项“满三十天”双候选解释对（`30 ≤ d` × `30 < d`，均标为 `unverified` 待法学复核）。 -/
@[legal_model]
def art85Item4DualCandidates : LegalModel (Candidate Nat × Candidate Nat) :=
  LegalModel.literal art85Source
    "第 85 条第（四）项并列呈现含第 30 日读法（30 ≤ d）与严格超过 30 日读法（30 < d）。"
    "两候选解释均标为 unverified 供法学复核，不预设权威效力。"
    ({ id := "cn_03_012_art85_item4_at_least_30_days"
       provisionId := "cn_03_012:85:1.4"
       methods := [.literal]
       basis := { kind := .statutoryText, sourceTitle := "中华人民共和国合伙企业法第85条第4项（满三十天含30日）" }
       status := .unverified
       applies := fun _ => True
       holds := fun d => 30 ≤ d },
     { id := "cn_03_012_art85_item4_strictly_over_30_days"
       provisionId := "cn_03_012:85:1.4"
       methods := [.literal, .systematic]
       basis := { kind := .doctrinalOpinion, sourceTitle := "合伙企业法第85条第4项（满三十天严格超过30日读法）" }
       status := .unverified
       applies := fun _ => True
       holds := fun d => 30 < d })

theorem art85_item4_full_iff (r : ThirtyDayThresholdReading) (lacks : FactStatus)
    (s? c? : Option Ymd) :
    (art85Item4HeadcountShortfallTriggered.expected r lacks s? c? = .established ↔
      lacks = .established ∧ ∃ d, art85ShortfallElapsedDays? s? c? = some d ∧
        ((r = .atLeast30Days ∧ 30 ≤ d) ∨ (r = .strictlyExceeds30Days ∧ 30 < d))) ∧
    (art85Item4HeadcountShortfallTriggered.expected r lacks s? c? = .negated ↔
      lacks = .negated ∨ ∃ d, art85ShortfallElapsedDays? s? c? = some d ∧
        ((r = .atLeast30Days ∧ d < 30) ∨ (r = .strictlyExceeds30Days ∧ d ≤ 30))) := by
  dsimp only [art85Item4HeadcountShortfallTriggered, LegalModel.literal]
  refine ⟨?_, ?_⟩
  · rw [FactStatus.and_eq_established_iff]
    cases hd : art85ShortfallElapsedDays? s? c? with
    | none => simp
    | some d =>
      cases r <;> simp [fs_ofBool_eq_established_iff]
  · rw [fs_and_eq_negated_iff]
    cases hd : art85ShortfallElapsedDays? s? c? with
    | none => simp
    | some d =>
      cases r <;> simp [fs_ofBool_eq_negated_iff, Nat.not_le, Nat.not_lt]

theorem art85_item4_readings_disagree_iff (d : Nat) :
    (art85Item4DualCandidates.expected.1.holds d ↔ ¬ art85Item4DualCandidates.expected.2.holds d) ↔ d = 30 := by
  dsimp only [art85Item4DualCandidates, LegalModel.literal]
  omega

theorem art85_item4_calendar_day30_witness :
    art85ShortfallElapsedDays? (some ⟨2024, 3, 1⟩) (some ⟨2024, 3, 31⟩) = some 30 ∧
    art85Item4HeadcountShortfallTriggered.expected .atLeast30Days .established
      (some ⟨2024, 3, 1⟩) (some ⟨2024, 3, 31⟩) = .established ∧
    art85Item4HeadcountShortfallTriggered.expected .strictlyExceeds30Days .established
      (some ⟨2024, 3, 1⟩) (some ⟨2024, 3, 31⟩) = .negated ∧
    art85Item4HeadcountShortfallTriggered.expected .atLeast30Days .established
      (some ⟨2024, 3, 31⟩) (some ⟨2024, 3, 1⟩) = .undetermined := by
  decide

@[legal_model]
def art85MustDissolve : LegalModel ((DissolutionGround → FactStatus) → FactStatus) :=
  LegalModel.literal art85Source
    "七类法定解散事由成立任一项即应当解散合伙企业；七项全部否定时不触发解散；存在未核清且无成立项时保持待定。"
    "第（四）项可由 `art85Item4HeadcountShortfallTriggered` 核验后传入。"
    (fun holds =>
      (holds .termExpiredAndStopOperating).or
        ((holds .agreedDissolutionEvent).or
          ((holds .unanimousDissolutionDecision).or
            ((holds .statutoryHeadcountShortfall30Days).or
              ((holds .purposeAchievedOrImpossible).or
                ((holds .licenseRevokedClosedOrCancelled).or
                  (holds .otherStatutoryOrAdminRegCause)))))))
    (externalFacts := ["七项法定解散事由各自的事实状态"])

theorem art85_dissolve_established_iff (h : DissolutionGround → FactStatus) :
    art85MustDissolve.expected h = .established ↔
      ∃ g, h g = .established := by
  dsimp only [art85MustDissolve, LegalModel.literal]
  simp only [fs_or_eq_established_iff]
  constructor
  · intro hx
    rcases hx with hx | hx | hx | hx | hx | hx | hx
    · exact ⟨.termExpiredAndStopOperating, hx⟩
    · exact ⟨.agreedDissolutionEvent, hx⟩
    · exact ⟨.unanimousDissolutionDecision, hx⟩
    · exact ⟨.statutoryHeadcountShortfall30Days, hx⟩
    · exact ⟨.purposeAchievedOrImpossible, hx⟩
    · exact ⟨.licenseRevokedClosedOrCancelled, hx⟩
    · exact ⟨.otherStatutoryOrAdminRegCause, hx⟩
  · rintro ⟨g, hg⟩
    cases g <;> simp [hg]

theorem art85_dissolve_negated_iff (h : DissolutionGround → FactStatus) :
    art85MustDissolve.expected h = .negated ↔
      ∀ g, h g = .negated := by
  dsimp only [art85MustDissolve, LegalModel.literal]
  simp only [FactStatus.or_eq_negated_iff]
  constructor
  · intro hx g
    rcases hx with ⟨h1, h2, h3, h4, h5, h6, h7⟩
    cases g <;> assumption
  · intro hx
    exact ⟨hx _, hx _, hx _, hx _, hx _, hx _, hx _⟩

/-! ## 第 86 条 · 清算人确定、15 日过半数指定与法院指定申请 -/

@[legal_source]
def art86p1Source : LawSource.SourceText :=
  family.source .v2006 86 "1" "合伙企业解散，应当由清算人进行清算。"

@[legal_source]
def art86p2Source : LawSource.SourceText :=
  family.source .v2006 86 "2" "清算人由全体合伙人担任；经全体合伙人过半数同意，可以自合伙企业解散事由出现后十五日内指定一个或者数个合伙人，或者委托第三人，担任清算人。"

@[legal_source]
def art86p3Source : LawSource.SourceText :=
  family.source .v2006 86 "3" "自合伙企业解散事由出现之日起十五日内未确定清算人的，合伙人或者其他利害关系人可以申请人民法院指定清算人。"

@[legal_model]
structure Art86Input where
  dissolutionOccurred : FactStatus
  totalPartners : Nat
  yesVotes : Nat
  dissolutionDay? : Option Ymd
  actionDay? : Option Ymd
  lastDayClock : Option (Nat × Nat)
  liquidatorDeterminedWithin15Days : FactStatus
  applicantIsPartnerOrInterested : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art86Outcome where
  liquidationRequired : FactStatus
  designationValid : FactStatus
  mayPetitionCourtForLiquidator : FactStatus
  deriving DecidableEq, Repr

/-- 第 86 条清算人产生与司法指定核验：
1. `liquidationRequired`：合伙企业解散即须由清算人清算；
2. `designationValid`：在解散事由出现后 15 日内（`withinStatutoryDays 15`）经全体合伙人严格过半数
   （`0 < total ∧ yes ≤ total ∧ total < 2 * yes`）同意，方得指定部分合伙人或委托第三人担任清算人；
3. `mayPetitionCourtForLiquidator`：解散事由出现已逾 15 日（`withinStatutoryDays 15 = .negated`）
   且 15 日内未确定清算人，合伙人或其他利害关系人可申请人民法院指定清算人。 -/
@[legal_model]
def art86LiquidatorAppointment :
    LegalModel (StartRule → HolidayPolicy → DaySchedule → Art86Input → Art86Outcome) :=
  LegalModel.literal art86p1Source
    "合伙企业解散须由清算人清算；15 日内经全体合伙人严格过半数同意可指定部分合伙人或委托第三人担任清算人；15 日内未确定清算人的，合伙人或其他利害关系人可申请法院指定。"
    "15 日期间经 TimePeriod 精确核算；总人数为 0 或赞成票超总人数保持待定。"
    (fun sr hp sched x =>
      let within15 := withinStatutoryDays 15 sr hp sched x.dissolutionDay? x.actionDay? x.lastDayClock
      let maj :=
        if x.totalPartners = 0 ∨ x.totalPartners < x.yesVotes then FactStatus.undetermined
        else FactStatus.ofBool (decide (x.totalPartners < 2 * x.yesVotes))
      let desig := x.dissolutionOccurred.and (within15.and maj)
      let petition := x.dissolutionOccurred.and
        (within15.not.and (x.liquidatorDeterminedWithin15Days.not.and x.applicantIsPartnerOrInterested))
      ⟨x.dissolutionOccurred, desig, petition⟩)
    (supporting :=
      [.related art86p2Source "全体合伙人过半数 15 日内指定或委托清算人",
       .related art86p3Source "15 日内未确定清算人时申请人民法院指定清算人"])
    (externalFacts := ["是否发生解散事由", "全体合伙人总数与赞成票数", "解散日与指定/申请日", "15 日内是否确定清算人及申请人资格"])

theorem art86_full_iff (sr : StartRule) (hp : HolidayPolicy) (sched : DaySchedule) (x : Art86Input) :
    let res := art86LiquidatorAppointment.expected sr hp sched x
    let w15 := withinStatutoryDays 15 sr hp sched x.dissolutionDay? x.actionDay? x.lastDayClock
    (res.liquidationRequired = x.dissolutionOccurred) ∧
    (res.designationValid = .established ↔
      x.dissolutionOccurred = .established ∧ w15 = .established ∧
      0 < x.totalPartners ∧ x.yesVotes ≤ x.totalPartners ∧ x.totalPartners < 2 * x.yesVotes) ∧
    (res.designationValid = .negated ↔
      x.dissolutionOccurred = .negated ∨ w15 = .negated ∨
      (0 < x.totalPartners ∧ x.yesVotes ≤ x.totalPartners ∧ 2 * x.yesVotes ≤ x.totalPartners)) ∧
    (res.mayPetitionCourtForLiquidator = .established ↔
      x.dissolutionOccurred = .established ∧ w15 = .negated ∧
      x.liquidatorDeterminedWithin15Days = .negated ∧ x.applicantIsPartnerOrInterested = .established) ∧
    (res.mayPetitionCourtForLiquidator = .negated ↔
      x.dissolutionOccurred = .negated ∨ w15 = .established ∨
      x.liquidatorDeterminedWithin15Days = .established ∨ x.applicantIsPartnerOrInterested = .negated) := by
  dsimp only [art86LiquidatorAppointment, LegalModel.literal]
  refine ⟨rfl, ?_, ?_, ?_, ?_⟩
  · rw [FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff]
    by_cases hbad : x.totalPartners = 0 ∨ x.totalPartners < x.yesVotes
    · simp only [hbad, ↓reduceIte, reduceCtorEq, and_false, false_iff]
      intro h; omega
    · simp only [hbad, ↓reduceIte, fs_ofBool_eq_established_iff, decide_eq_true_eq]
      constructor
      · intro h; exact ⟨h.1, h.2.1, by omega, by omega, h.2.2⟩
      · intro h; exact ⟨h.1, h.2.1, h.2.2.2.2⟩
  · rw [fs_and_eq_negated_iff, fs_and_eq_negated_iff]
    by_cases hbad : x.totalPartners = 0 ∨ x.totalPartners < x.yesVotes
    · simp only [hbad, ↓reduceIte, reduceCtorEq, or_false]
      constructor
      · intro h; rcases h with h | h; exact Or.inl h; exact Or.inr (Or.inl h)
      · intro h; rcases h with h | h | h
        · exact Or.inl h
        · exact Or.inr h
        · omega
    · simp only [hbad, ↓reduceIte, fs_ofBool_eq_negated_iff, decide_eq_false_iff_not, Nat.not_lt]
      constructor
      · intro h; rcases h with h | h | h
        · exact Or.inl h
        · exact Or.inr (Or.inl h)
        · exact Or.inr (Or.inr ⟨by omega, by omega, h⟩)
      · intro h; rcases h with h | h | h
        · exact Or.inl h
        · exact Or.inr (Or.inl h)
        · exact Or.inr (Or.inr h.2.2)
  · simp [FactStatus.and_eq_established_iff, fs_not_eq_established_iff]
  · simp [fs_and_eq_negated_iff, fs_not_eq_negated_iff]

/-! ## 第 87 条 · 清算人六项法定职权 -/

@[legal_source]
def art87Source : LawSource.SourceText :=
  family.source .v2006 87 "0" "清算人在清算期间执行下列事务：\n（一）清理合伙企业财产，分别编制资产负债表和财产清单；\n（二）处理与清算有关的合伙企业未了结事务；\n（三）清缴所欠税款；\n（四）清理债权、债务；\n（五）处理合伙企业清偿债务后的剩余财产；\n（六）代表合伙企业参加诉讼或者仲裁活动。"

@[legal_model, legal_non_action]
inductive LiquidatorPower where
  | inventoryAndBalanceSheet
  | settleUnfinishedLiquidationAffairs
  | payOwedTaxes
  | clearClaimsAndDebts
  | distributeResidualAssets
  | representInLitigationOrArbitration
  deriving DecidableEq, Repr

@[legal_model]
def art87LiquidatorPowers : LegalModel (List LiquidatorPower) :=
  LegalModel.literal art87Source
    "第 87 条明列清算人在清算期间执行的六项法定事务。"
    "与清算无关的经营活动受第 88 条第 3 款禁止。"
    [.inventoryAndBalanceSheet, .settleUnfinishedLiquidationAffairs, .payOwedTaxes,
     .clearClaimsAndDebts, .distributeResidualAssets, .representInLitigationOrArbitration]

@[legal_model]
def art87PowerTerms : LegalModel.EnumerationMapping art87LiquidatorPowers :=
  art87LiquidatorPowers.mapAtoms
    [("清理合伙企业财产，分别编制资产负债表和财产清单", .inventoryAndBalanceSheet),
     ("处理与清算有关的合伙企业未了结事务", .settleUnfinishedLiquidationAffairs),
     ("清缴所欠税款", .payOwedTaxes),
     ("清理债权、债务", .clearClaimsAndDebts),
     ("处理合伙企业清偿债务后的剩余财产", .distributeResidualAssets),
     ("代表合伙企业参加诉讼或者仲裁活动", .representInLitigationOrArbitration)]

@[legal_model]
def art87LiquidatorActAuthorized :
    LegalModel (FactStatus → FactStatus → Option LiquidatorPower → FactStatus) :=
  LegalModel.literal art87Source
    "处于清算期间且行为人为依法确定的清算人并执行本条六项法定清算事务之一的，该清算行为具法定授权。"
    "清算人隐匿财产、虚假记载或违法分配的赔偿责任见第 100–102 条。"
    (fun duringLiquidation isAppointedLiquidator power? =>
      let powOk := match power? with | some _ => FactStatus.established | none => .undetermined
      duringLiquidation.and (isAppointedLiquidator.and powOk))
    (externalFacts := ["是否处于清算期间", "行为人是否为依法确定的清算人", "具体行为是否属第 87 条六项法定职权"])

theorem art87_full_iff (d l : FactStatus) (p? : Option LiquidatorPower) :
    (art87LiquidatorActAuthorized.expected d l p? = .established ↔
      d = .established ∧ l = .established ∧ p?.isSome = true) ∧
    (art87LiquidatorActAuthorized.expected d l p? = .negated ↔
      d = .negated ∨ l = .negated) := by
  cases d <;> cases l <;> cases p? <;>
    simp [art87LiquidatorActAuthorized, LegalModel.literal, FactStatus.and]

/-! ## 第 88 条 · 10 日通知、60 日公告、30/45 日申报债权与清算期经营禁令 -/

@[legal_source]
def art88p1Source : LawSource.SourceText :=
  family.source .v2006 88 "1" "清算人自被确定之日起十日内将合伙企业解散事项通知债权人，并于六十日内在报纸上公告。债权人应当自接到通知书之日起三十日内，未接到通知书的自公告之日起四十五日内，向清算人申报债权。"

@[legal_source]
def art88p2Source : LawSource.SourceText :=
  family.source .v2006 88 "2" "债权人申报债权，应当说明债权的有关事项，并提供证明材料。清算人应当对债权进行登记。"

@[legal_source]
def art88p3Source : LawSource.SourceText :=
  family.source .v2006 88 "3" "清算期间，合伙企业存续，但不得开展与清算无关的经营活动。"

@[legal_model]
structure Art88Input where
  liquidatorAppointedDay? : Option Ymd
  creditorNoticeDay? : Option Ymd
  newspaperNoticeDay? : Option Ymd
  creditorReceivedNotice : FactStatus
  noticeReceivedDay? : Option Ymd
  claimFiledDay? : Option Ymd
  lastDayClock : Option (Nat × Nat)
  claimDetailsExplained : FactStatus
  claimProofProvided : FactStatus
  duringLiquidation : FactStatus
  unrelatedBusinessConducted : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art88Outcome where
  liquidatorNoticeTimely10Days : FactStatus
  liquidatorAnnouncementTimely60Days : FactStatus
  creditorClaimTimely30Or45Days : FactStatus
  claimDeclarationSubstantiveValid : FactStatus
  unrelatedBusinessProhibited : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art88LiquidationProcedure :
    LegalModel (StartRule → HolidayPolicy → DaySchedule → Art88Input → Art88Outcome) :=
  LegalModel.literal art88p1Source
    "清算人须自确定之日起 10 日内通知债权人并于 60 日内在报纸公告；接到通知的债权人须 30 日内申报，未接到通知的自公告日起 45 日内申报，且须说明债权事项并提供证明材料；清算期间企业存续但不得开展与清算无关的经营活动。"
    "全部四项法定日数期间均经 TimePeriod 精确核算；逾期补充申报债权的实务处理另依相关司法解释核定。"
    (fun sr hp sched x =>
      let notice10 := withinStatutoryDays 10 sr hp sched x.liquidatorAppointedDay? x.creditorNoticeDay? x.lastDayClock
      let announce60 := withinStatutoryDays 60 sr hp sched x.liquidatorAppointedDay? x.newspaperNoticeDay? x.lastDayClock
      let claimWindow := fs_if x.creditorReceivedNotice
        (withinStatutoryDays 30 sr hp sched x.noticeReceivedDay? x.claimFiledDay? x.lastDayClock)
        (withinStatutoryDays 45 sr hp sched x.newspaperNoticeDay? x.claimFiledDay? x.lastDayClock)
      let declValid := x.claimDetailsExplained.and x.claimProofProvided
      let barUnrel := x.duringLiquidation.and x.unrelatedBusinessConducted
      ⟨notice10, announce60, claimWindow, declValid, barUnrel⟩)
    (supporting :=
      [.related art88p2Source "债权人申报说明事项与举证义务及清算人登记义务",
       .related art88p3Source "清算期间企业存续但不得开展与清算无关的经营活动"])
    (externalFacts := ["清算人确定日、通知日、公告日、接通知日、申报日", "债权人是否接到通知", "是否说明债权事项并举证", "清算期间是否开展无关经营"])

theorem art88_full_iff (sr : StartRule) (hp : HolidayPolicy) (sched : DaySchedule) (x : Art88Input) :
    let res := art88LiquidationProcedure.expected sr hp sched x
    (res.liquidatorNoticeTimely10Days =
      withinStatutoryDays 10 sr hp sched x.liquidatorAppointedDay? x.creditorNoticeDay? x.lastDayClock) ∧
    (res.liquidatorAnnouncementTimely60Days =
      withinStatutoryDays 60 sr hp sched x.liquidatorAppointedDay? x.newspaperNoticeDay? x.lastDayClock) ∧
    (res.creditorClaimTimely30Or45Days = .established ↔
      (x.creditorReceivedNotice = .established ∧
        withinStatutoryDays 30 sr hp sched x.noticeReceivedDay? x.claimFiledDay? x.lastDayClock = .established) ∨
      (x.creditorReceivedNotice = .negated ∧
        withinStatutoryDays 45 sr hp sched x.newspaperNoticeDay? x.claimFiledDay? x.lastDayClock = .established)) ∧
    (res.creditorClaimTimely30Or45Days = .negated ↔
      (x.creditorReceivedNotice = .established ∧
        withinStatutoryDays 30 sr hp sched x.noticeReceivedDay? x.claimFiledDay? x.lastDayClock = .negated) ∨
      (x.creditorReceivedNotice = .negated ∧
        withinStatutoryDays 45 sr hp sched x.newspaperNoticeDay? x.claimFiledDay? x.lastDayClock = .negated)) ∧
    (res.claimDeclarationSubstantiveValid = .established ↔
      x.claimDetailsExplained = .established ∧ x.claimProofProvided = .established) ∧
    (res.claimDeclarationSubstantiveValid = .negated ↔
      x.claimDetailsExplained = .negated ∨ x.claimProofProvided = .negated) ∧
    (res.unrelatedBusinessProhibited = .established ↔
      x.duringLiquidation = .established ∧ x.unrelatedBusinessConducted = .established) ∧
    (res.unrelatedBusinessProhibited = .negated ↔
      x.duringLiquidation = .negated ∨ x.unrelatedBusinessConducted = .negated) := by
  dsimp only [art88LiquidationProcedure, LegalModel.literal]
  exact ⟨rfl, rfl,
    fs_if_eq_established_iff _ _ _,
    fs_if_eq_negated_iff _ _ _,
    FactStatus.and_eq_established_iff _ _,
    fs_and_eq_negated_iff _ _,
    FactStatus.and_eq_established_iff _ _,
    fs_and_eq_negated_iff _ _⟩

/-! ## 第 89 条 · 清算财产四级法定清偿顺位与剩余财产分配（整数分瀑布守恒） -/

@[legal_source]
def art89Source : LawSource.SourceText :=
  family.source .v2006 89 "1" "合伙企业财产在支付清算费用和职工工资、社会保险费用、法定补偿金以及缴纳所欠税款、清偿债务后的剩余财产，依照本法第三十三条第一款的规定进行分配。"

@[legal_model]
structure Art89ClaimsInput where
  totalAssetsFen : Nat
  liquidationExpensesFen : Nat
  employeeClaimsFen : Nat
  owedTaxesFen : Nat
  partnershipDebtsFen : Nat
  deriving DecidableEq, Repr

@[legal_model]
structure Art89WaterfallResult where
  paidExpensesFen : Nat
  paidEmployeeClaimsFen : Nat
  paidTaxesFen : Nat
  paidDebtsFen : Nat
  residualForArt33Fen : Nat
  deriving DecidableEq, Repr

/-- 第 89 条法定清偿瀑布分配（全部金额单位：人民币分）：
严格按四级法定顺位依次足额清偿：
1. 清算费用（`liquidationExpensesFen`）；
2. 职工工资、社会保险费用、法定补偿金（`employeeClaimsFen`）；
3. 所欠税款（`owedTaxesFen`）；
4. 合伙企业债务（`partnershipDebtsFen`）；
5. 清偿完结后剩余财产（`residualForArt33Fen`）依照第 33 条第 1 款向合伙人分配。 -/
@[legal_model]
def art89LiquidationWaterfall : LegalModel (Art89ClaimsInput → Art89WaterfallResult) :=
  LegalModel.literal art89Source
    "合伙企业清算财产依次支付清算费用、职工工资社保与法定补偿金、所欠税款、合伙企业债务后，剩余财产始得依第 33 条第 1 款分配给合伙人。"
    "剩余财产在各合伙人间的具体分配比例顺位见第 33 条第 1 款；违法在清偿债务前分配财产的责任见第 102 条。"
    (fun x =>
      let p1 := min x.totalAssetsFen x.liquidationExpensesFen
      let r1 := x.totalAssetsFen - p1
      let p2 := min r1 x.employeeClaimsFen
      let r2 := r1 - p2
      let p3 := min r2 x.owedTaxesFen
      let r3 := r2 - p3
      let p4 := min r3 x.partnershipDebtsFen
      let rem := r3 - p4
      ⟨p1, p2, p3, p4, rem⟩)
    (externalFacts := ["可供分配的合伙企业清算总财产（分）", "清算费用、职工债权、所欠税款、企业债务数额（分）"])

/-- 全称证明第 89 条瀑布分配满足严格资金守恒、各层级不超额、严格先后顺位门控及正剩余财产充要条件。 -/
theorem art89_waterfall_conservation_and_priority (x : Art89ClaimsInput) :
    let w := art89LiquidationWaterfall.expected x
    w.paidExpensesFen + w.paidEmployeeClaimsFen + w.paidTaxesFen +
      w.paidDebtsFen + w.residualForArt33Fen = x.totalAssetsFen ∧
    w.paidExpensesFen ≤ x.liquidationExpensesFen ∧
    w.paidEmployeeClaimsFen ≤ x.employeeClaimsFen ∧
    w.paidTaxesFen ≤ x.owedTaxesFen ∧
    w.paidDebtsFen ≤ x.partnershipDebtsFen ∧
    (0 < w.paidEmployeeClaimsFen → w.paidExpensesFen = x.liquidationExpensesFen) ∧
    (0 < w.paidTaxesFen → w.paidExpensesFen = x.liquidationExpensesFen ∧
      w.paidEmployeeClaimsFen = x.employeeClaimsFen) ∧
    (0 < w.paidDebtsFen → w.paidExpensesFen = x.liquidationExpensesFen ∧
      w.paidEmployeeClaimsFen = x.employeeClaimsFen ∧ w.paidTaxesFen = x.owedTaxesFen) ∧
    (0 < w.residualForArt33Fen ↔
      x.liquidationExpensesFen + x.employeeClaimsFen + x.owedTaxesFen + x.partnershipDebtsFen <
        x.totalAssetsFen) := by
  dsimp only [art89LiquidationWaterfall, LegalModel.literal]
  refine ⟨by omega, by omega, by omega, by omega, by omega, by omega, by omega, by omega, by omega⟩

/-! ## 第 90 条 · 清算报告全体签章与 15 日内报送办理注销登记 -/

@[legal_source]
def art90Source : LawSource.SourceText :=
  family.source .v2006 90 "1" "清算结束，清算人应当编制清算报告，经全体合伙人签名、盖章后，在十五日内向企业登记机关报送清算报告，申请办理合伙企业注销登记。"

@[legal_model]
structure Art90Input where
  liquidationCompleted : FactStatus
  reportPrepared : FactStatus
  allPartnersSigned : FactStatus
  allPartnersSealed : FactStatus
  signedSealedDay? : Option Ymd
  filedForDeregistrationDay? : Option Ymd
  lastDayClock : Option (Nat × Nat)
  deriving DecidableEq, Repr

@[legal_model]
def art90DeregistrationFilingCompliant :
    LegalModel (SignSealReading → StartRule → HolidayPolicy → DaySchedule → Art90Input → FactStatus) :=
  LegalModel.literal art90Source
    "清算结束后，清算人须编制清算报告并经全体合伙人签名、盖章，在十五日内向企业登记机关报送申请注销登记。"
    "沿用第 19 条第 1 款 SignSealReading 保留“签名、盖章”并列与选一双读法；15 日期限经 TimePeriod 精确核算；未按期报送或隐瞒遗漏责任见第 100 条。"
    (fun reading sr hp sched x =>
      let signSealOk := match reading with
        | .conjunctive => x.allPartnersSigned.and x.allPartnersSealed
        | .disjunctive => x.allPartnersSigned.or x.allPartnersSealed
      let timely15 := withinStatutoryDays 15 sr hp sched x.signedSealedDay? x.filedForDeregistrationDay? x.lastDayClock
      x.liquidationCompleted.and (x.reportPrepared.and (signSealOk.and timely15)))
    (externalFacts := ["清算是否结束", "清算人是否编制清算报告", "全体合伙人签名与盖章情况", "签章完成日与报送注销登记申请日"])

theorem art90_established_iff (r : SignSealReading) (sr : StartRule) (hp : HolidayPolicy)
    (sched : DaySchedule) (x : Art90Input) :
    art90DeregistrationFilingCompliant.expected r sr hp sched x = .established ↔
      x.liquidationCompleted = .established ∧ x.reportPrepared = .established ∧
      ((r = .conjunctive ∧ x.allPartnersSigned = .established ∧ x.allPartnersSealed = .established) ∨
       (r = .disjunctive ∧ (x.allPartnersSigned = .established ∨ x.allPartnersSealed = .established))) ∧
      withinStatutoryDays 15 sr hp sched x.signedSealedDay? x.filedForDeregistrationDay? x.lastDayClock = .established := by
  dsimp only [art90DeregistrationFilingCompliant, LegalModel.literal]
  cases r <;> simp [FactStatus.and_eq_established_iff, fs_or_eq_established_iff]

theorem art90_negated_iff (r : SignSealReading) (sr : StartRule) (hp : HolidayPolicy)
    (sched : DaySchedule) (x : Art90Input) :
    art90DeregistrationFilingCompliant.expected r sr hp sched x = .negated ↔
      x.liquidationCompleted = .negated ∨ x.reportPrepared = .negated ∨
      (r = .conjunctive ∧ (x.allPartnersSigned = .negated ∨ x.allPartnersSealed = .negated)) ∨
      (r = .disjunctive ∧ x.allPartnersSigned = .negated ∧ x.allPartnersSealed = .negated) ∨
      withinStatutoryDays 15 sr hp sched x.signedSealedDay? x.filedForDeregistrationDay? x.lastDayClock = .negated := by
  dsimp only [art90DeregistrationFilingCompliant, LegalModel.literal]
  cases r <;> simp [fs_and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第 91 条 · 注销后原普通合伙人对存续期间债务继续承担无限连带责任 -/

@[legal_source]
def art91Source : LawSource.SourceText :=
  family.source .v2006 91 "1" "合伙企业注销后，原普通合伙人对合伙企业存续期间的债务仍应承担无限连带责任。"

@[legal_model]
def art91PostDeregistrationGPLiability :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art91Source
    "合伙企业注销后，原普通合伙人对合伙企业存续期间发生的债务仍继续承担无限连带责任。"
    "立法沿革提示：1997 年旧《合伙企业法》第 63 条曾设五年债权人未请求则责任消灭的除斥期间，2006 年修订版第 91 条删除该五年期限，诉讼时效改依《民法典》一般规定另核。"
    (fun enterpriseDeregistered wasGeneralPartner debtFromExistencePeriod =>
      enterpriseDeregistered.and (wasGeneralPartner.and debtFromExistencePeriod))
    (externalFacts := ["合伙企业是否已注销", "责任人是否为原普通合伙人", "该债务是否发生于合伙企业存续期间"])

theorem art91_established_iff (d g e : FactStatus) :
    art91PostDeregistrationGPLiability.expected d g e = .established ↔
      d = .established ∧ g = .established ∧ e = .established := by
  cases d <;> cases g <;> cases e <;> decide

theorem art91_negated_iff (d g e : FactStatus) :
    art91PostDeregistrationGPLiability.expected d g e = .negated ↔
      d = .negated ∨ g = .negated ∨ e = .negated := by
  cases d <;> cases g <;> cases e <;> decide

/-! ## 第 92 条 · 不能清偿到期债务时债权人双轨选择及宣告破产后普通合伙人责任存续 -/

@[legal_source]
def art92p1Source : LawSource.SourceText :=
  family.source .v2006 92 "1" "合伙企业不能清偿到期债务的，债权人可以依法向人民法院提出破产清算申请，也可以要求普通合伙人清偿。"

@[legal_source]
def art92p2Source : LawSource.SourceText :=
  family.source .v2006 92 "2" "合伙企业依法被宣告破产的，普通合伙人对合伙企业债务仍应承担无限连带责任。"

@[legal_model]
structure Art92Outcome where
  creditorMayPetitionBankruptcy : FactStatus
  creditorMayDemandGPPayment : FactStatus
  gpUnlimitedLiabilitySurvivesBankruptcy : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art92InsolvencyAndBankruptcy :
    LegalModel (FactStatus → FactStatus → FactStatus → Art92Outcome) :=
  LegalModel.literal art92p1Source
    "合伙企业不能清偿到期债务的，债权人可选择向法院提出破产清算申请，亦可直接要求普通合伙人清偿；即便合伙企业依法被宣告破产，普通合伙人对合伙企业债务仍继续承担无限连带责任。"
    "破产清算具体受理与分配程序另依《企业破产法》第 135 条参照适用。"
    (fun unableToPayDueDebt isCreditor declaredBankrupt =>
      let dualChoice := unableToPayDueDebt.and isCreditor
      ⟨dualChoice, dualChoice, declaredBankrupt⟩)
    (supporting := [.related art92p2Source "合伙企业依法被宣告破产不免除普通合伙人无限连带责任"])
    (externalFacts := ["合伙企业是否不能清偿到期债务", "主张者是否为合法债权人", "合伙企业是否依法被宣告破产"])

theorem art92_full_iff (u c b : FactStatus) :
    let res := art92InsolvencyAndBankruptcy.expected u c b
    (res.creditorMayPetitionBankruptcy = .established ↔ u = .established ∧ c = .established) ∧
    (res.creditorMayPetitionBankruptcy = .negated ↔ u = .negated ∨ c = .negated) ∧
    (res.creditorMayDemandGPPayment = res.creditorMayPetitionBankruptcy) ∧
    (res.gpUnlimitedLiabilitySurvivesBankruptcy = b) := by
  cases u <;> cases c <;> cases b <;>
    simp [art92InsolvencyAndBankruptcy, LegalModel.literal, FactStatus.and]

end CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.DissolutionAndLiquidation
