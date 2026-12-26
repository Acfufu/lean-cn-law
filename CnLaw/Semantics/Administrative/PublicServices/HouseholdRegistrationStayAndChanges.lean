import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国户口登记条例》第 15 至 24 条：暂住、变更更正、法律责任与附则

- **法源身份**：`cn_04_001`（《中华人民共和国户口登记条例》）
- **版别与施行日期**：`1958-01-09`
- **已建模条款**：第 15 条（暂住登记、旅店旅客登记簿与免办暂住登记范围）、第 16 条（因私外出暂住超过三个月延期/迁移/返回义务）、第 17 条（户口内容变更更正申报、审查属实办理与必要证明索取权）、第 18 条（未满十八周岁与十八周岁以上公民变更姓名申请主体）、第 19 条（结婚离婚收养等事由户口变动申报）、第 20 条（五类违法行为的治安管理处罚或刑事责任）、第 21 条（发现犯罪分子提请司法机关追究刑事责任）、第 22 条（簿册证件式样制定、统筹印制与工本费）、第 23 条（民族自治地方单行办法）、第 24 条（自公布之日起施行）。
- **计量口径**：第 16 条“超过三个月”采用 `CnLaw.TimePeriod.Ymd.addMonthsClamped? 3` 配合严格大于判断（`cutoff.lt checkDate`）；第 24 条施行边界采用公历 `Ymd` `1958-01-09` 精确校验。
-/

namespace CnLaw.Semantics.Administrative.PublicServices.HouseholdRegistrationStayAndChanges
open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-! ## 第 15 条：暂住登记、旅店随时登记与免办暂住登记 -/

@[legal_model, legal_non_action] inductive TempStayArea where
  | outsideHomeCityCountyUrban
  | withinHomeCityCounty
  | outsideHomeCityCountyRural
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "暂住地点与常住地市、县范围关系尚未核定的输入状态。"] TempStayArea.unknown

/-- 第 15 条规则：输出 `(应向户口登记机关申报暂住登记并离开前注销, 旅店应设置旅客登记簿随时登记, 免办普通暂住登记)`。
在常住地市、县以外城市非旅店暂住满 3 日以上触发普通暂住登记；凡暂住在旅店，不问地区与天数均触发旅店旅客登记簿随时登记；在常住地市、县以内或常住地市、县以外农村且不在旅店暂住的，免办暂住登记。 -/
@[legal_model] def tempStayRules (area : TempStayArea) (stayDays : Nat) (inHotel : FactStatus) :
    FactStatus × FactStatus × FactStatus :=
  let threeDaysOrMore : FactStatus := FactStatus.ofBool (decide (3 ≤ stayDays))
  let urbanOutside : FactStatus :=
    match area with
    | .outsideHomeCityCountyUrban => .established
    | .withinHomeCityCounty | .outsideHomeCityCountyRural => .negated
    | .unknown => .undetermined
  let exemptZone : FactStatus :=
    match area with
    | .withinHomeCityCounty | .outsideHomeCityCountyRural => .established
    | .outsideHomeCityCountyUrban => .negated
    | .unknown => .undetermined
  let ordinaryTempReg := urbanOutside.and (threeDaysOrMore.and inHotel.not)
  let hotelRegister := inHotel
  let tempRegExempt := exemptZone.and inHotel.not
  (ordinaryTempReg, hotelRegister, tempRegExempt)

@[legal_model] def art15Binding :
    LegalModel (TempStayArea → Nat → FactStatus → FactStatus × FactStatus × FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 15) "1"
      "公民在常住地市、县范围以外的城市暂住三日以上的，由暂住地的户主或者本人在三日以内向户口登记机关申报暂住登记，离开前申报注销；暂住在旅店的，由旅店设置旅客登记簿随时登记。")
    "常住地市、县以外城市非旅店暂住三日以上须申报暂住登记并离开前注销；暂住旅店一律由旅店随时登记；常住地市、县以内及以外农村非旅店暂住免办暂住登记。"
    "三个分量独立刻画普通暂住登记义务、旅店随时登记义务与免办暂住登记范围；暂住旅店在免办区域内同样适用但书。"
    tempStayRules
    (methods := [.literal, .systematic])
    (supporting := [
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 15) "2"
        "公民在常住地市、县范围以内暂住，或者在常住地市、县范围以外的农村暂住，除暂住在旅店的由旅店设置旅客登记簿随时登记以外，不办理暂住登记。")
        "第 15 条第 2 款明确免办暂住登记的两类区域及旅店但书。"])
    (externalFacts := ["暂住地与常住地市、县范围及城乡属性、暂住日数、是否暂住在旅店。"])

theorem art15_temp_stay_iff (area : TempStayArea) (d : Nat) (h : FactStatus) :
    ((tempStayRules area d h).1 = .established ↔
      area = .outsideHomeCityCountyUrban ∧ 3 ≤ d ∧ h = .negated) ∧
    ((tempStayRules area d h).1 = .negated ↔
      area = .withinHomeCityCounty ∨ area = .outsideHomeCityCountyRural ∨ d < 3 ∨ h = .established) ∧
    ((tempStayRules area d h).2.1 = h) ∧
    ((tempStayRules area d h).2.2 = .established ↔
      (area = .withinHomeCityCounty ∨ area = .outsideHomeCityCountyRural) ∧ h = .negated) ∧
    ((tempStayRules area d h).2.2 = .negated ↔
      area = .outsideHomeCityCountyUrban ∨ h = .established) := by
  by_cases hd : 3 ≤ d
  · have hlt : ¬ d < 3 := by omega
    cases area <;> cases h <;> simp [tempStayRules, hd, hlt, FactStatus.ofBool,
      FactStatus.and, FactStatus.not]
  · have hlt : d < 3 := by omega
    cases area <;> cases h <;> simp [tempStayRules, hd, hlt, FactStatus.ofBool,
      FactStatus.and, FactStatus.not]

theorem art15_boundary_witnesses :
    tempStayRules .outsideHomeCityCountyUrban 2 .negated = (.negated, .negated, .negated) ∧
    tempStayRules .outsideHomeCityCountyUrban 3 .negated = (.established, .negated, .negated) ∧
    tempStayRules .outsideHomeCityCountyUrban 3 .established = (.negated, .established, .negated) ∧
    tempStayRules .outsideHomeCityCountyRural 10 .negated = (.negated, .negated, .established) ∧
    tempStayRules .outsideHomeCityCountyRural 10 .established = (.negated, .established, .negated) := by
  decide

@[legal_model] def art15p1AreaModel : LegalModel (List TempStayArea) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 15) "1"
    "公民在常住地市、县范围以外的城市暂住三日以上的，由暂住地的户主或者本人在三日以内向户口登记机关申报暂住登记，离开前申报注销；暂住在旅店的，由旅店设置旅客登记簿随时登记。").literalModel
    "第 15 条第 1 款明列常住地市、县范围以外的城市。" "仅用于区域枚举核对。"
    [.outsideHomeCityCountyUrban]

@[legal_model] def art15p1AreaMap : LegalModel.EnumerationMapping art15p1AreaModel :=
  art15p1AreaModel.mapSingleExplicit "常住地市、县范围以外的城市" [.outsideHomeCityCountyUrban]

@[legal_model] def art15p2AreaModel : LegalModel (List TempStayArea) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 15) "2"
    "公民在常住地市、县范围以内暂住，或者在常住地市、县范围以外的农村暂住，除暂住在旅店的由旅店设置旅客登记簿随时登记以外，不办理暂住登记。").literalModel
    "第 15 条第 2 款明列常住地市、县范围以内与以外农村两类免办区域。" "仅用于区域枚举核对。"
    [.withinHomeCityCounty, .outsideHomeCityCountyRural]

@[legal_model] def art15p2AreaMap : LegalModel.EnumerationMapping art15p2AreaModel :=
  art15p2AreaModel.mapAtoms [
    ("常住地市、县范围以内", .withinHomeCityCounty),
    ("常住地市、县范围以外的农村", .outsideHomeCityCountyRural)]

/-! ## 第 16 条：因私外出暂住超过三个月的延期、迁移或返回义务 -/

@[legal_model] def exceedsThreeCalendarMonths (departDate? checkDate? : Option Ymd) : FactStatus :=
  match departDate?, checkDate? with
  | some dep, some chk =>
    if dep.valid && chk.valid && dep.le chk then
      match dep.addMonthsClamped? 3 with
      | some cutoff => FactStatus.ofBool (cutoff.lt chk)
      | none => .undetermined
    else .undetermined
  | _, _ => .undetermined

/-- 第 16 条规则：输出 `(应当申请延长时间或办理迁移手续, 既无理由延期又无迁移条件时应当返回常住地)`。 -/
@[legal_model] def extendedPrivateStayDuties (forPrivateAffairs : FactStatus)
    (departDate? checkDate? : Option Ymd)
    (hasExtensionReason hasMigrationConditions : FactStatus) : FactStatus × FactStatus :=
  let trigger := forPrivateAffairs.and (exceedsThreeCalendarMonths departDate? checkDate?)
  let returnDuty := trigger.and (hasExtensionReason.not.and hasMigrationConditions.not)
  (trigger, returnDuty)

@[legal_model] def art16Binding :
    LegalModel (FactStatus → Option Ymd → Option Ymd → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 16) "1"
      "公民因私事离开常住地外出、暂住的时间超过三个月的，应当向户口登记机关申请延长时间或者办理迁移手续；既无理由延长时间又无迁移条件的，应当返回常住地。")
    "因私事离开常住地外出或暂住超过三个自然月时须申请延期或办理迁移；同时缺乏延期理由与迁移条件时应当返回常住地。"
    "三个月界限按 `addMonthsClamped? 3` 严格超过（`cutoff.lt chk`）核验，满三个月当日尚未超过。"
    extendedPrivateStayDuties
    (externalFacts := ["是否因私事外出暂住、离开日与核查日、有无延期理由及有无迁移条件。"])

theorem art16_three_month_threshold (dep chk : Ymd) :
    (exceedsThreeCalendarMonths (some dep) (some chk) = .established ↔
      dep.valid = true ∧ chk.valid = true ∧ dep.le chk = true ∧
      ∃ cut, dep.addMonthsClamped? 3 = some cut ∧ cut.lt chk = true) ∧
    (exceedsThreeCalendarMonths (some dep) (some chk) = .negated ↔
      dep.valid = true ∧ chk.valid = true ∧ dep.le chk = true ∧
      ∃ cut, dep.addMonthsClamped? 3 = some cut ∧ cut.lt chk = false) := by
  unfold exceedsThreeCalendarMonths
  cases hdv : dep.valid <;> cases hcv : chk.valid <;> cases hle : dep.le chk <;>
    cases hcut : dep.addMonthsClamped? 3 with
    | none => simp [*]
    | some cut =>
      cases hlt : cut.lt chk <;> simp [*, FactStatus.ofBool]

theorem art16_return_duty_iff (priv : FactStatus) (d? c? : Option Ymd) (ext mig : FactStatus) :
    ((extendedPrivateStayDuties priv d? c? ext mig).2 = .established ↔
      priv = .established ∧ exceedsThreeCalendarMonths d? c? = .established ∧
      ext = .negated ∧ mig = .negated) ∧
    ((extendedPrivateStayDuties priv d? c? ext mig).2 = .negated ↔
      priv = .negated ∨ exceedsThreeCalendarMonths d? c? = .negated ∨
      ext = .established ∨ mig = .established) := by
  unfold extendedPrivateStayDuties
  generalize exceedsThreeCalendarMonths d? c? = over
  cases priv <;> cases over <;> cases ext <;> cases mig <;> decide

theorem art16_calendar_boundary_witnesses :
    extendedPrivateStayDuties .established (some ⟨1958, 1, 31⟩) (some ⟨1958, 4, 30⟩)
      .negated .negated = (.negated, .negated) ∧
    extendedPrivateStayDuties .established (some ⟨1958, 1, 31⟩) (some ⟨1958, 5, 1⟩)
      .negated .negated = (.established, .established) ∧
    extendedPrivateStayDuties .established (some ⟨1958, 1, 31⟩) (some ⟨1958, 5, 1⟩)
      .established .negated = (.established, .negated) := by
  decide

/-! ## 第 15、16 条：暂住期间的履行核对 -/

/-- 第 15 条第 1 款普通登记路径上，分别核对申报是否迟于第三日、申报注销是否未先于离开。
申报日按已核定的暂住日序（第一日为 1）输入，0 或缺失时日序待核。申报注销、离开采用同一时间轴的
事件时点，允许同日先后。仅核对暂住地户主或本人向登记机关办理的记录，不从缺件推定未办。 -/
@[legal_model] def ordinaryStayDelays (area : TempStayArea) (days : Nat) (hotel : FactStatus)
    (reportDay : Option Nat) (cancelAndLeave : Option (Nat × Nat)) : FactStatus × FactStatus :=
  let duty := (tempStayRules area days hotel).1
  let lateReport : FactStatus := match reportDay with
    | none | some 0 => .undetermined
    | some (n + 1) => .ofBool (decide (3 < n + 1))
  let lateCancellation : FactStatus := match cancelAndLeave with
    | none => .undetermined
    | some (cancel, leave) => .ofBool (decide (leave ≤ cancel))
  (duty.and lateReport, duty.and lateCancellation)

@[legal_model] def art15DelayBinding : LegalModel (TempStayArea → Nat → FactStatus →
    Option Nat → Option (Nat × Nat) → FactStatus × FactStatus) :=
  LegalModel.literal art15Binding.reading.source
    "普通暂住申报第三日仍在限内，申报注销必须早于离开。"
    "分别核查两个迟延事实。否定也可能源于普通登记义务不适用，不证明旅店已登记。"
    ordinaryStayDelays
    (methods := [.literal, .systematic])
    (supporting := art15Binding.reading.supporting)
    (externalFacts := ["地域、暂住日数、旅店属性、暂住地户主或本人向登记机关申报的日序、申报注销与离开的可比时点。"])

/-- 任意两项记录下，各项迟延分别刻画肯定与否定。义务不适用时，即使缺件也排除迟延。 -/
theorem art15_delay_status_iff (area : TempStayArea) (days : Nat) (hotel : FactStatus)
    (report : Option Nat) (events : Option (Nat × Nat)) :
    let delays := ordinaryStayDelays area days hotel report events
    let required := area = .outsideHomeCityCountyUrban ∧ 3 ≤ days ∧ hotel = .negated
    let excluded := area = .withinHomeCityCounty ∨ area = .outsideHomeCityCountyRural ∨
      days < 3 ∨ hotel = .established
    ((delays.1 = .established ↔ required ∧ (match report with
      | none => False | some n => 3 < n)) ∧
     (delays.1 = .negated ↔ excluded ∨ (match report with
      | none => False | some n => 0 < n ∧ n ≤ 3))) ∧
    ((delays.2 = .established ↔ required ∧ (match events with
      | none => False | some e => e.2 ≤ e.1)) ∧
     (delays.2 = .negated ↔ excluded ∨ (match events with
      | none => False | some e => e.1 < e.2))) := by
  have duty := art15_temp_stay_iff area days hotel
  constructor
  · cases report with
    | none => simp [ordinaryStayDelays, FactStatus.and_eq_established_iff,
        FactStatus.and_eq_negated_iff, duty.2.1]
    | some n =>
      cases n <;> simp [ordinaryStayDelays, FactStatus.and_eq_established_iff,
        FactStatus.and_eq_negated_iff, duty.1, duty.2.1,
        FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]
  · cases events <;> simp [ordinaryStayDelays, FactStatus.and_eq_established_iff,
      FactStatus.and_eq_negated_iff, duty.1, duty.2.1,
      FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]

theorem art15_delays_iff (area : TempStayArea) (days : Nat) (hotel : FactStatus)
    (report cancel leave : Nat) :
    let delays := ordinaryStayDelays area days hotel (some report) (some (cancel, leave))
    (delays.1 = .established ↔
      area = .outsideHomeCityCountyUrban ∧ 3 ≤ days ∧ hotel = .negated ∧ 3 < report) ∧
    (delays.2 = .established ↔
      area = .outsideHomeCityCountyUrban ∧ 3 ≤ days ∧ hotel = .negated ∧ leave ≤ cancel) := by
  have h := art15_delay_status_iff area days hotel (some report) (some (cancel, leave))
  simpa only [and_assoc] using And.intro h.1.1 h.2.1

example : ordinaryStayDelays .outsideHomeCityCountyUrban 5 .negated (some 0) (some (8, 9)) =
      (.undetermined, .negated) := by decide

theorem art15_delay_examples :
    ordinaryStayDelays .outsideHomeCityCountyUrban 5 .negated (some 3) (some (8, 9)) =
      (.negated, .negated) ∧
    ordinaryStayDelays .outsideHomeCityCountyUrban 5 .negated (some 4) (some (8, 9)) =
      (.established, .negated) ∧
    ordinaryStayDelays .outsideHomeCityCountyUrban 5 .negated none (some (9, 9)) =
      (.undetermined, .established) ∧
    ordinaryStayDelays .outsideHomeCityCountyUrban 5 .undetermined (some 4) none =
      (.undetermined, .undetermined) ∧
    ordinaryStayDelays .outsideHomeCityCountyRural 5 .negated none none =
      (.negated, .negated) := by decide

/-- 第 16 条两个分句分别核对。第一项问触发后是否两种手续均未办，第二项问
有返回义务而尚未返回是否成立。申请与获准分开，两个结果不裁断返回能否替代手续。 -/
@[legal_model] def privateStayOutstanding (priv : FactStatus) (dep chk : Option Ymd)
    (reason eligible applied migrated returned : FactStatus) : FactStatus × FactStatus :=
  let duties := extendedPrivateStayDuties priv dep chk reason eligible
  (duties.1.and (applied.or migrated).not, duties.2.and returned.not)

@[legal_model] def art16OutstandingBinding : LegalModel (FactStatus → Option Ymd → Option Ymd →
    FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  LegalModel.literal art16Binding.reading.source
    "核查因私超期后的择一手续与双无条件下的返回情况。"
    "任一手续已办即排除两者均未办。申请延期不等于具有延期理由，也不直接排除返回义务。"
    privateStayOutstanding
    (externalFacts := ["因私事由、离开与核查日期、延期理由、迁移条件、向户口登记机关申请延期或办理迁移手续及返回常住地的记录。"])

theorem art16_missing_date (dep chk : Option Ymd) (missing : dep = none ∨ chk = none) :
    exceedsThreeCalendarMonths dep chk = .undetermined := by
  rcases missing with rfl | rfl
  · rfl
  · cases dep <;> rfl

theorem art16_outstanding_iff (priv : FactStatus) (dep chk : Option Ymd)
    (reason eligible applied migrated returned : FactStatus) :
    let gaps := privateStayOutstanding priv dep chk reason eligible applied migrated returned
    (gaps.1 = .established ↔ priv = .established ∧
      exceedsThreeCalendarMonths dep chk = .established ∧ applied = .negated ∧ migrated = .negated) ∧
    (gaps.1 = .negated ↔ priv = .negated ∨
      exceedsThreeCalendarMonths dep chk = .negated ∨ applied = .established ∨ migrated = .established) ∧
    (gaps.2 = .established ↔ priv = .established ∧
      exceedsThreeCalendarMonths dep chk = .established ∧ reason = .negated ∧
      eligible = .negated ∧ returned = .negated) := by
  simp [privateStayOutstanding, extendedPrivateStayDuties, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, FactStatus.not_eq_established_iff,
    FactStatus.or_eq_negated_iff, FactStatus.or_eq_established_iff, and_assoc, or_assoc]

/-- 已返回即可排除“应返回而未返回”，即便延期理由或迁移条件仍待核。 -/
theorem art16_return_gap_negated_iff (priv : FactStatus) (dep chk : Option Ymd)
    (reason eligible applied migrated returned : FactStatus) :
    (privateStayOutstanding priv dep chk reason eligible applied migrated returned).2 = .negated ↔
      priv = .negated ∨ exceedsThreeCalendarMonths dep chk = .negated ∨
      reason = .established ∨ eligible = .established ∨ returned = .established := by
  simp [privateStayOutstanding, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    (art16_return_duty_iff priv dep chk reason eligible).2, or_assoc]

/-- 即使旅店路径排除普通申报迟延，因私超期且双无时仍须独立核对是否返回。 -/
theorem art16_hotel_return (area : TempStayArea) (days : Nat) (report : Option Nat)
    (events : Option (Nat × Nat)) (dep chk : Option Ymd) (applied migrated : FactStatus)
    (over : exceedsThreeCalendarMonths dep chk = .established) :
    ordinaryStayDelays area days .established report events = (.negated, .negated) ∧
    (privateStayOutstanding .established dep chk .negated .negated applied migrated
      .negated).2 = .established := by
  constructor
  · have h := (art15_temp_stay_iff area days .established).2.1.mpr (.inr (.inr (.inr rfl)))
    simp [ordinaryStayDelays, h, FactStatus.and]
  · exact (art16_outstanding_iff _ _ _ _ _ _ _ _).2.2.mpr ⟨rfl, over, rfl, rfl, rfl⟩

/-- 第三日申报并在离开前申报注销，仍不能代替因私超期后的两种手续之一。 -/
theorem art16_timely_stay_still_outstanding (days cancel leave : Nat)
    (dep chk : Option Ymd) (reason eligible returned : FactStatus)
    (longEnough : 3 ≤ days) (before : cancel < leave)
    (over : exceedsThreeCalendarMonths dep chk = .established) :
    ordinaryStayDelays .outsideHomeCityCountyUrban days .negated (some 3) (some (cancel, leave)) =
      (.negated, .negated) ∧
    (privateStayOutstanding .established dep chk reason eligible .negated .negated
      returned).1 = .established := by
  constructor
  · have h := (art15_temp_stay_iff .outsideHomeCityCountyUrban days .negated).1.mpr
      ⟨rfl, longEnough, rfl⟩
    simp [ordinaryStayDelays, h, Nat.not_le.mpr before, FactStatus.ofBool, FactStatus.and]
  · exact (art16_outstanding_iff _ _ _ _ _ _ _ _).1.mpr ⟨rfl, over, rfl, rfl⟩

theorem art16_outstanding_examples :
    privateStayOutstanding .established (some ⟨2024, 11, 30⟩) (some ⟨2025, 2, 28⟩)
      .negated .negated .negated .negated .negated = (.negated, .negated) ∧
    privateStayOutstanding .established (some ⟨2024, 11, 30⟩) (some ⟨2025, 3, 1⟩)
      .negated .negated .established .undetermined .negated = (.negated, .established) ∧
    privateStayOutstanding .established (some ⟨2024, 11, 30⟩) (some ⟨2025, 3, 1⟩)
      .undetermined .established .negated .established .negated = (.negated, .negated) ∧
    privateStayOutstanding .established (some ⟨2024, 11, 30⟩) (some ⟨2025, 3, 1⟩)
      .undetermined .negated .negated .negated .negated = (.established, .undetermined) ∧
    privateStayOutstanding .established none (some ⟨2025, 3, 1⟩)
      .negated .negated .negated .negated .negated = (.undetermined, .undetermined) := by decide

/-! ## 第 17 条：户口内容变更更正申报、审查属实办理与必要证明索取权 -/

@[legal_model, legal_non_action] inductive ChangeNeed where
  | amendment
  | correction
  | noNeed
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定户口登记内容无需变更亦无需更正的否定状态。"] ChangeNeed.noNeed
attribute [legal_auxiliary "是否需要变更或更正尚未核定的输入状态。"] ChangeNeed.unknown

@[legal_model, legal_non_action] inductive ChangeDeclarant where
  | householdHead
  | self
  | other
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定既非户主亦非本人的范围外申报人标记。"] ChangeDeclarant.other
attribute [legal_auxiliary "变更更正申报人身份尚未核定的输入状态。"] ChangeDeclarant.unknown

/-- 第 17 条规则：输出 `(户主或本人应申报变更更正, 户口登记机关应当予以变更更正, 机关可以向申请人索取证明)`。 -/
@[legal_model] def changeOrCorrectionRules (need : ChangeNeed) (declarant : ChangeDeclarant)
    (declared verifiedTrue organDeemsProofNecessary : FactStatus) :
    FactStatus × FactStatus × FactStatus :=
  let needStatus : FactStatus :=
    match need with
    | .amendment | .correction => .established
    | .noNeed => .negated
    | .unknown => .undetermined
  let declOk : FactStatus :=
    match declarant with
    | .householdHead | .self => .established
    | .other => .negated
    | .unknown => .undetermined
  let declarationDuty := needStatus.and declOk
  let organUpdateDuty := declared.and verifiedTrue
  let requestProofPower := organDeemsProofNecessary
  (declarationDuty, organUpdateDuty, requestProofPower)

@[legal_model] def art17Binding :
    LegalModel (ChangeNeed → ChangeDeclarant → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 17) "1"
      "户口登记的内容需要变更或者更正的时候，由户主或者本人向户口登记机关申报；户口登记机关审查属实后予以变更或者更正。")
    "内容需要变更或更正时由户主或本人申报；户口登记机关须经审查属实后方予变更或更正；认为必要时可向申请人索取有关证明。"
    "三个分量独立刻画申报义务、机关审查属实后的变更更正义务及索取证明权，避免将已申报直接等同于审查属实。"
    changeOrCorrectionRules
    (methods := [.literal, .systematic])
    (supporting := [
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 17) "2"
        "户口登记机关认为必要的时候，可以向申请人索取有关变更或者更正的证明。")
        "第 17 条第 2 款授予登记机关在认为必要时索取证明的职权。"])
    (externalFacts := ["是否需要变更或更正、申报人是否户主或本人、是否已申报、是否审查属实、机关是否认为必要。"])

theorem art17_rules_iff (need : ChangeNeed) (dec : ChangeDeclarant)
    (decl ver nec : FactStatus) :
    ((changeOrCorrectionRules need dec decl ver nec).1 = .established ↔
      (need = .amendment ∨ need = .correction) ∧ (dec = .householdHead ∨ dec = .self)) ∧
    ((changeOrCorrectionRules need dec decl ver nec).1 = .negated ↔
      need = .noNeed ∨ dec = .other) ∧
    ((changeOrCorrectionRules need dec decl ver nec).2.1 = .established ↔
      decl = .established ∧ ver = .established) ∧
    ((changeOrCorrectionRules need dec decl ver nec).2.1 = .negated ↔
      decl = .negated ∨ ver = .negated) ∧
    ((changeOrCorrectionRules need dec decl ver nec).2.2 = nec) := by
  cases need <;> cases dec <;> cases decl <;> cases ver <;> cases nec <;> decide

@[legal_model] def art17NeedModel : LegalModel (List ChangeNeed) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 17) "1"
    "户口登记的内容需要变更或者更正的时候，由户主或者本人向户口登记机关申报；").literalModel
    "第 17 条第 1 款明列变更与更正两类情形。" "仅用于情形枚举核对。"
    [.amendment, .correction]

@[legal_model] def art17NeedMap : LegalModel.EnumerationMapping art17NeedModel :=
  art17NeedModel.mapAtoms [("变更", .amendment), ("更正", .correction)]

@[legal_model] def art17DeclarantModel : LegalModel (List ChangeDeclarant) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 17) "1"
    "户口登记的内容需要变更或者更正的时候，由户主或者本人向户口登记机关申报；户口登记机关审查属实后予以变更或者更正。").literalModel
    "第 17 条第 1 款明列户主与本人两类申报主体。" "仅用于申报主体枚举核对。"
    [.householdHead, .self]

@[legal_model] def art17DeclarantMap : LegalModel.EnumerationMapping art17DeclarantModel :=
  art17DeclarantModel.mapAtoms [("户主", .householdHead), ("本人", .self)]

/-! ## 第 18 条：公民变更姓名申请主体与十八周岁边界 -/

@[legal_model, legal_non_action] inductive NameChangeApplicant where
  | self
  | parent
  | adopter
  | other
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定不属于本人、父母、收养人的范围外申请人标记。"] NameChangeApplicant.other
attribute [legal_auxiliary "姓名变更申请人身份尚未核定的输入状态。"] NameChangeApplicant.unknown

@[legal_model] def nameChangeEligible (ageYears : Nat) (needsNameChange : FactStatus)
    (applicant : NameChangeApplicant) : FactStatus :=
  let roleAllowed : FactStatus :=
    match applicant with
    | .self => .established
    | .parent | .adopter => FactStatus.ofBool (decide (ageYears < 18))
    | .other => .negated
    | .unknown => .undetermined
  needsNameChange.and roleAllowed

@[legal_model] def art18NameChangeBinding :
    LegalModel (Nat → FactStatus → NameChangeApplicant → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 18) "1"
      "公民变更姓名，依照下列规定办理：")
    "未满 18 周岁需要变更姓名的，本人、父母或收养人均可申请；满 18 周岁以上需要变更姓名的，只能由本人申请。"
    "年龄以已满周岁计；18 周岁整归入“十八周岁以上”，父母与收养人申请资格随之终止。"
    nameChangeEligible
    (methods := [.literal, .systematic])
    (supporting := [
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 18) "2"
        "一、未满十八周岁的人需要变更姓名的时候，由本人或者父母、收养人向户口登记机关申请变更登记；")
        "第一项：未满十八周岁由本人或者父母、收养人申请。",
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 18) "3"
        "二、十八周岁以上的人需要变更姓名的时候，由本人向户口登记机关申请变更登记。")
        "第二项：十八周岁以上由本人申请。"])
    (externalFacts := ["当事人的周岁年龄、是否需要变更姓名、申请人身份。"])

theorem art18_name_change_iff (age : Nat) (need : FactStatus) (app : NameChangeApplicant) :
    (nameChangeEligible age need app = .established ↔
      need = .established ∧
      (app = .self ∨ ((app = .parent ∨ app = .adopter) ∧ age < 18))) ∧
    (nameChangeEligible age need app = .negated ↔
      need = .negated ∨ app = .other ∨ ((app = .parent ∨ app = .adopter) ∧ 18 ≤ age)) := by
  by_cases h18 : age < 18
  · have hge : ¬ 18 ≤ age := by omega
    cases need <;> cases app <;> simp [nameChangeEligible, h18, hge, FactStatus.ofBool, FactStatus.and]
  · have hge : 18 ≤ age := by omega
    cases need <;> cases app <;> simp [nameChangeEligible, h18, hge, FactStatus.ofBool, FactStatus.and]

theorem art18_age_boundary :
    nameChangeEligible 17 .established .parent = .established ∧
    nameChangeEligible 18 .established .parent = .negated ∧
    nameChangeEligible 17 .established .adopter = .established ∧
    nameChangeEligible 18 .established .adopter = .negated ∧
    nameChangeEligible 18 .established .self = .established ∧
    nameChangeEligible 17 .established .other = .negated := by
  decide

@[legal_model] def art18ApplicantModel : LegalModel (List NameChangeApplicant) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 18) "2"
    "一、未满十八周岁的人需要变更姓名的时候，由本人或者父母、收养人向户口登记机关申请变更登记；").literalModel
    "第 18 条第一项明列本人、父母与收养人三类姓名变更申请人。" "仅用于申请人枚举核对。"
    [.self, .parent, .adopter]

@[legal_model] def art18ApplicantMap : LegalModel.EnumerationMapping art18ApplicantModel :=
  art18ApplicantModel.mapAtoms [
    ("本人", .self), ("父母", .parent), ("收养人", .adopter)]

/-! ## 第 19 条：结婚、离婚等事由引起户口变动的变更登记申报 -/

@[legal_model, legal_non_action] inductive HouseholdChangeCause where
  | marriage
  | divorce
  | adoption
  | acknowledgment
  | householdSplit
  | householdMerge
  | disappearance
  | recovery
  | otherCause
  | noCause
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定无任何户口变动事由的否定状态。"] HouseholdChangeCause.noCause
attribute [legal_auxiliary "户口变动事由尚未核定的输入状态。"] HouseholdChangeCause.unknown

@[legal_model] def householdChangeDeclarationDuty (cause : HouseholdChangeCause)
    (causesHouseholdChange : FactStatus) (declarant : ChangeDeclarant) : FactStatus :=
  let causeActive : FactStatus :=
    match cause with
    | .noCause => .negated
    | .unknown => .undetermined
    | _ => .established
  let declOk : FactStatus :=
    match declarant with
    | .householdHead | .self => .established
    | .other => .negated
    | .unknown => .undetermined
  causeActive.and (causesHouseholdChange.and declOk)

@[legal_model] def art19Binding :
    LegalModel (HouseholdChangeCause → FactStatus → ChangeDeclarant → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 19) "1"
      "公民因结婚、离婚、收养、认领、分户、并户、失踪、寻回或者其他事由引起户口变动的时候，由户主或者本人向户口登记机关申报变更登记。")
    "列举八类事由或其他事由实际引起户口变动时，由户主或本人向户口登记机关申报变更登记。"
    "保留“或者其他事由”开放兜底分支，同时要求确实引起户口变动。"
    householdChangeDeclarationDuty
    (externalFacts := ["具体事由、该事由是否引起户口变动、申报人是否户主或本人。"])

theorem art19_change_duty_iff (c : HouseholdChangeCause) (chg : FactStatus)
    (dec : ChangeDeclarant) :
    (householdChangeDeclarationDuty c chg dec = .established ↔
      c ≠ .noCause ∧ c ≠ .unknown ∧ chg = .established ∧
      (dec = .householdHead ∨ dec = .self)) ∧
    (householdChangeDeclarationDuty c chg dec = .negated ↔
      c = .noCause ∨ chg = .negated ∨ dec = .other) := by
  cases c <;> cases chg <;> cases dec <;> decide

@[legal_model] def art19CauseModel : LegalModel (List HouseholdChangeCause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 19) "1"
    "公民因结婚、离婚、收养、认领、分户、并户、失踪、寻回或者其他事由引起户口变动的时候，由户主或者本人向户口登记机关申报变更登记。").literalModel
    "第 19 条明列八类具体变动事由及开放兜底“其他事由”。" "仅用于事由枚举核对。"
    [.marriage, .divorce, .adoption, .acknowledgment,
     .householdSplit, .householdMerge, .disappearance, .recovery, .otherCause]

@[legal_model] def art19CauseMap : LegalModel.EnumerationMapping art19CauseModel :=
  art19CauseModel.mapAtoms [
    ("结婚", .marriage), ("离婚", .divorce), ("收养", .adoption), ("认领", .acknowledgment),
    ("分户", .householdSplit), ("并户", .householdMerge), ("失踪", .disappearance),
    ("寻回", .recovery), ("其他事由", .otherCause)]

/-! ## 第 20 条：五类违反本条例行为的治安管理处罚或刑事责任 -/

@[legal_model, legal_non_action] inductive ViolationKind where
  | failureToReport
  | falseReport
  | forgeDocument
  | alterDocument
  | transferDocument
  | lendDocument
  | sellDocument
  | impersonateHousehold
  | hotelGuestRegisterBreach
  | noViolation
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定不存在第 20 条列举任一违法行为的否定状态。"] ViolationKind.noViolation
attribute [legal_auxiliary "是否存在第 20 条违法行为尚未核定的输入状态。"] ViolationKind.unknown

@[legal_model, legal_non_action] inductive SeverityTrack where
  | publicSecurityOffense
  | criminalOffense
  | neitherTrack
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "情节评估未达治安处罚或刑事追责轨道的范围外状态。"] SeverityTrack.neitherTrack
attribute [legal_auxiliary "情节轻重及责任轨道尚未核定的输入状态。"] SeverityTrack.unknown

/-- 第 20 条规则：输出 `(构成第 20 条列举违法情形, 依法给予治安管理处罚, 依法追究刑事责任)`。
第五项旅店登记违规特别要求行为人为旅店管理人。 -/
@[legal_model] def violationLiabilityRules (kind : ViolationKind) (isHotelManager : FactStatus)
    (track : SeverityTrack) : FactStatus × FactStatus × FactStatus :=
  let actTriggered : FactStatus :=
    match kind with
    | .failureToReport | .falseReport | .forgeDocument | .alterDocument
    | .transferDocument | .lendDocument | .sellDocument | .impersonateHousehold => .established
    | .hotelGuestRegisterBreach => isHotelManager
    | .noViolation => .negated
    | .unknown => .undetermined
  let publicSecurity : FactStatus :=
    match track with
    | .publicSecurityOffense => actTriggered
    | .criminalOffense | .neitherTrack => .negated
    | .unknown => if actTriggered == .negated then .negated else .undetermined
  let criminal : FactStatus :=
    match track with
    | .criminalOffense => actTriggered
    | .publicSecurityOffense | .neitherTrack => .negated
    | .unknown => if actTriggered == .negated then .negated else .undetermined
  (actTriggered, publicSecurity, criminal)

@[legal_model] def art20Binding :
    LegalModel (ViolationKind → FactStatus → SeverityTrack → FactStatus × FactStatus × FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "1"
      "有下列情形之一的，根据情节轻重，依法给予治安管理处罚或者追究刑事责任：")
    "具有五项列举情形之一的，依情节轻重给予治安管理处罚或追究刑事责任；第五项仅适用于旅店管理人。"
    "治安管理处罚与刑事责任依情节轻重分轨，本模型不替代治安管理处罚法或刑法的具体定罪量罚标准。"
    violationLiabilityRules
    (methods := [.literal, .systematic])
    (supporting := [
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "2"
        "一、不按照本条例的规定申报户口的；") "第一项：不按规定申报户口。",
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "3"
        "二、假报户口的；") "第二项：假报户口。",
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "4"
        "三、伪造、涂改、转让、出借、出卖户口证件的；") "第三项：伪造、涂改、转让、出借、出卖户口证件。",
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "5"
        "四、冒名顶替他人户口的；") "第四项：冒名顶替他人户口。",
      .related (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "6"
        "五、旅店管理人不按照规定办理旅客登记的。") "第五项：旅店管理人不按规定办理旅客登记。"])
    (externalFacts := ["具体违法行为类别、是否旅店管理人以及情节轻重对应的法律责任轨道。"])

theorem art20_liability_iff (k : ViolationKind) (hm : FactStatus) (t : SeverityTrack) :
    ((violationLiabilityRules k hm t).1 = .established ↔
      (k ≠ .noViolation ∧ k ≠ .unknown ∧ k ≠ .hotelGuestRegisterBreach) ∨
      (k = .hotelGuestRegisterBreach ∧ hm = .established)) ∧
    ((violationLiabilityRules k hm t).2.1 = .established ↔
      (violationLiabilityRules k hm t).1 = .established ∧ t = .publicSecurityOffense) ∧
    ((violationLiabilityRules k hm t).2.2 = .established ↔
      (violationLiabilityRules k hm t).1 = .established ∧ t = .criminalOffense) ∧
    ¬ ((violationLiabilityRules k hm t).2.1 = .established ∧
       (violationLiabilityRules k hm t).2.2 = .established) := by
  cases k <;> cases hm <;> cases t <;> decide

theorem art20_hotel_manager_boundary (t : SeverityTrack) :
    (violationLiabilityRules .hotelGuestRegisterBreach .negated t) = (.negated, .negated, .negated) ∧
    (violationLiabilityRules .hotelGuestRegisterBreach .established .publicSecurityOffense) =
      (.established, .established, .negated) ∧
    (violationLiabilityRules .hotelGuestRegisterBreach .established .criminalOffense) =
      (.established, .negated, .established) := by
  cases t <;> decide

@[legal_model] def art20Item1Model : LegalModel (List ViolationKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "2"
    "一、不按照本条例的规定申报户口的；").literalModel
    "第 20 条第一项行为。" "仅用于行为枚举核对。" [.failureToReport]

@[legal_model] def art20Item1Map : LegalModel.EnumerationMapping art20Item1Model :=
  art20Item1Model.mapSingleExplicit "不按照本条例的规定申报户口" [.failureToReport]

@[legal_model] def art20Item2Model : LegalModel (List ViolationKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "3"
    "二、假报户口的；").literalModel
    "第 20 条第二项行为。" "仅用于行为枚举核对。" [.falseReport]

@[legal_model] def art20Item2Map : LegalModel.EnumerationMapping art20Item2Model :=
  art20Item2Model.mapSingleExplicit "假报户口" [.falseReport]

@[legal_model] def art20Item3Model : LegalModel (List ViolationKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "4"
    "三、伪造、涂改、转让、出借、出卖户口证件的；").literalModel
    "第 20 条第三项五类户口证件违法行为。" "仅用于行为枚举核对。"
    [.forgeDocument, .alterDocument, .transferDocument, .lendDocument, .sellDocument]

@[legal_model] def art20Item3Map : LegalModel.EnumerationMapping art20Item3Model :=
  art20Item3Model.mapAtoms [
    ("伪造", .forgeDocument), ("涂改", .alterDocument),
    ("转让", .transferDocument), ("出借", .lendDocument), ("出卖", .sellDocument)]

@[legal_model] def art20Item4Model : LegalModel (List ViolationKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "5"
    "四、冒名顶替他人户口的；").literalModel
    "第 20 条第四项行为。" "仅用于行为枚举核对。" [.impersonateHousehold]

@[legal_model] def art20Item4Map : LegalModel.EnumerationMapping art20Item4Model :=
  art20Item4Model.mapSingleExplicit "冒名顶替他人户口" [.impersonateHousehold]

@[legal_model] def art20Item5Model : LegalModel (List ViolationKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "6"
    "五、旅店管理人不按照规定办理旅客登记的。").literalModel
    "第 20 条第五项行为。" "仅用于行为枚举核对。" [.hotelGuestRegisterBreach]

@[legal_model] def art20Item5Map : LegalModel.EnumerationMapping art20Item5Model :=
  art20Item5Model.mapSingleExplicit "旅店管理人不按照规定办理旅客登记" [.hotelGuestRegisterBreach]

@[legal_model] def art20TrackModel : LegalModel (List SeverityTrack) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "1"
    "有下列情形之一的，根据情节轻重，依法给予治安管理处罚或者追究刑事责任：").literalModel
    "第 20 条明列治安管理处罚与追究刑事责任两类责任轨道。" "仅用于责任轨道枚举核对。"
    [.publicSecurityOffense, .criminalOffense]

@[legal_model] def art20TrackMap : LegalModel.EnumerationMapping art20TrackModel :=
  art20TrackModel.mapAtoms [
    ("治安管理处罚", .publicSecurityOffense),
    ("追究刑事责任", .criminalOffense)]

/-! ## 第 21 条：户口登记工作中发现犯罪分子提请司法机关追究刑事责任 -/

@[legal_model, legal_non_action] inductive DiscoveredOffender where
  | counterrevolutionaryHistorical
  | otherCriminalOffender
  | noneFound
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定未发现第 21 条所列犯罪分子的否定状态。"] DiscoveredOffender.noneFound
attribute [legal_auxiliary "是否发现涉罪人员尚未核定的输入状态。"] DiscoveredOffender.unknown

@[legal_model] def judicialReferralDuty (inRegistrationWork : FactStatus)
    (discovered : DiscoveredOffender) : FactStatus :=
  let found : FactStatus :=
    match discovered with
    | .counterrevolutionaryHistorical | .otherCriminalOffender => .established
    | .noneFound => .negated
    | .unknown => .undetermined
  inRegistrationWork.and found

@[legal_model] def art21Binding : LegalModel (FactStatus → DiscoveredOffender → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 21) "1"
      "户口登记机关在户口登记工作中，如果发现有反革命分子和其他犯罪分子，应当提请司法机关依法追究刑事责任。")
    "户口登记机关在户口登记工作中发现条文所列涉罪人员时，应当提请司法机关依法追究刑事责任。"
    "忠实保留 1958 年原文历史用语（当代刑法已将反革命罪修改为危害国家安全罪），仅判定移送提请义务。"
    judicialReferralDuty
    (externalFacts := ["是否处于户口登记工作中、是否发现条文所列犯罪嫌疑人员。"])

theorem art21_referral_iff (work : FactStatus) (d : DiscoveredOffender) :
    (judicialReferralDuty work d = .established ↔
      work = .established ∧ (d = .counterrevolutionaryHistorical ∨ d = .otherCriminalOffender)) ∧
    (judicialReferralDuty work d = .negated ↔ work = .negated ∨ d = .noneFound) := by
  cases work <;> cases d <;> decide

@[legal_model] def art21OffenderModel : LegalModel (List DiscoveredOffender) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 21) "1"
    "户口登记机关在户口登记工作中，如果发现有反革命分子和其他犯罪分子，应当提请司法机关依法追究刑事责任。").literalModel
    "第 21 条明列两类应提请司法机关追责的发现对象。" "仅用于发现对象枚举核对。"
    [.counterrevolutionaryHistorical, .otherCriminalOffender]

@[legal_model] def art21OffenderMap : LegalModel.EnumerationMapping art21OffenderModel :=
  art21OffenderModel.mapAtoms [
    ("反革命分子", .counterrevolutionaryHistorical),
    ("其他犯罪分子", .otherCriminalOffender)]

/-! ## 第 22 条：簿册证件式样制定、统筹印制与工本费 -/

@[legal_model, legal_non_action] inductive DocumentFormKind where
  | householdBooklet
  | registerBook
  | form
  | certificate
  | other
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定不属于第 22 条第 1 款四类户籍文书的范围外标记。"] DocumentFormKind.other
attribute [legal_auxiliary "文书类别尚未核定的输入状态。"] DocumentFormKind.unknown

@[legal_model, legal_non_action] inductive FeeDocumentKind where
  | householdBooklet
  | migrationCertificate
  | other
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定不属于户口簿与迁移证两类收费证件的范围外标记。"] FeeDocumentKind.other
attribute [legal_auxiliary "所领证件类别尚未核定的输入状态。"] FeeDocumentKind.unknown

/-- 第 22 条第 1 款：输出 `(公安部统一制定式样职权, 省级公安机关统筹印制职权)`。 -/
@[legal_model] def documentFormAuthority (doc : DocumentFormKind) : FactStatus × FactStatus :=
  match doc with
  | .householdBooklet | .registerBook | .form | .certificate => (.established, .established)
  | .other => (.negated, .negated)
  | .unknown => (.undetermined, .undetermined)

/-- 第 22 条第 2 款：公民领取户口簿或迁移证应当缴纳工本费。 -/
@[legal_model] def costFeePaymentDuty (isCitizen receivingDoc : FactStatus)
    (doc : FeeDocumentKind) : FactStatus :=
  let covered : FactStatus :=
    match doc with
    | .householdBooklet | .migrationCertificate => .established
    | .other => .negated
    | .unknown => .undetermined
  isCitizen.and (receivingDoc.and covered)

@[legal_model] def art22AuthorityBinding : LegalModel (DocumentFormKind → FactStatus × FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 22) "1"
      "户口簿、册、表格、证件，由中华人民共和国公安部统一制定式样，由省、自治区、直辖市公安机关统筹印制。")
    "户口簿、册、表格、证件由公安部统一制定式样，由省、自治区、直辖市公安机关统筹印制。"
    "两项职权对应同一四类户籍文书范围，分属公安部与省级公安机关。"
    documentFormAuthority
    (externalFacts := ["待制作印制对象是否属于户口簿、册、表格或证件。"])

@[legal_model] def art22FeeBinding :
    LegalModel (FactStatus → FactStatus → FeeDocumentKind → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 22) "2"
      "公民领取户口簿和迁移证应当缴纳工本费。")
    "公民领取户口簿或者迁移证时负有缴纳工本费的义务；领取其他表格或免征情形不依本款产费。"
    "仅依 1958 年原文刻画工本费义务触发条件，不涉及后续国家停征或减免政策。"
    costFeePaymentDuty
    (externalFacts := ["申请人是否公民、是否发生领取行为、领取的证件是否户口簿或迁移证。"])

theorem art22_authority_and_fee_iff (d1 : DocumentFormKind) (c rec : FactStatus)
    (d2 : FeeDocumentKind) :
    ((documentFormAuthority d1 = (.established, .established)) ↔
      d1 = .householdBooklet ∨ d1 = .registerBook ∨ d1 = .form ∨ d1 = .certificate) ∧
    (costFeePaymentDuty c rec d2 = .established ↔
      c = .established ∧ rec = .established ∧
      (d2 = .householdBooklet ∨ d2 = .migrationCertificate)) ∧
    (costFeePaymentDuty c rec d2 = .negated ↔
      c = .negated ∨ rec = .negated ∨ d2 = .other) := by
  refine ⟨?_, ?_, ?_⟩
  · cases d1 <;> decide
  · cases c <;> cases rec <;> cases d2 <;> decide
  · cases c <;> cases rec <;> cases d2 <;> decide

@[legal_model] def art22FormKindModel : LegalModel (List DocumentFormKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 22) "1"
    "户口簿、册、表格、证件，由中华人民共和国公安部统一制定式样，由省、自治区、直辖市公安机关统筹印制。").literalModel
    "第 22 条第 1 款明列户口簿、册、表格、证件四类文书。" "仅用于文书枚举核对。"
    [.householdBooklet, .registerBook, .form, .certificate]

@[legal_model] def art22FormKindMap : LegalModel.EnumerationMapping art22FormKindModel :=
  art22FormKindModel.mapAtoms [
    ("户口簿", .householdBooklet), ("册", .registerBook),
    ("表格", .form), ("证件", .certificate)]

@[legal_model] def art22FeeKindModel : LegalModel (List FeeDocumentKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 22) "2"
    "公民领取户口簿和迁移证应当缴纳工本费。").literalModel
    "第 22 条第 2 款明列户口簿与迁移证两类收费证件。" "仅用于收费证件枚举核对。"
    [.householdBooklet, .migrationCertificate]

@[legal_model] def art22FeeKindMap : LegalModel.EnumerationMapping art22FeeKindModel :=
  art22FeeKindModel.mapAtoms [
    ("户口簿", .householdBooklet), ("迁移证", .migrationCertificate)]

/-! ## 第 23 条：民族自治地方制定单行办法职权 -/

@[legal_model, legal_non_action] inductive LocalRuleMaker where
  | ethnicAutonomousOrgan
  | nonAutonomousOrgan
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已核定非民族自治地方自治机关的范围外标记。"] LocalRuleMaker.nonAutonomousOrgan
attribute [legal_auxiliary "制定主体性质尚未核定的输入状态。"] LocalRuleMaker.unknown

@[legal_model] def separateMeasuresAuthority (organ : LocalRuleMaker)
    (followsSpirit fitsLocalConditions : FactStatus) : FactStatus :=
  let organOk : FactStatus :=
    match organ with
    | .ethnicAutonomousOrgan => .established
    | .nonAutonomousOrgan => .negated
    | .unknown => .undetermined
  organOk.and (followsSpirit.and fitsLocalConditions)

@[legal_model] def art23Binding :
    LegalModel (LocalRuleMaker → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 23) "1"
      "民族自治地方的自治机关可以根据本条例的精神，结合当地具体情况，制定单行办法。")
    "民族自治地方的自治机关在根据本条例精神且结合当地具体情况的前提下，享有制定单行办法的授权。"
    "仅判定本条授权前提，不替代宪法及民族区域自治法关于自治条例、单行条例报批生效的专门程序。"
    separateMeasuresAuthority
    (externalFacts := ["制定主体是否民族自治地方的自治机关、单行办法是否符合本条例精神并结合当地具体情况。"])

theorem art23_separate_measures_iff (o : LocalRuleMaker) (s l : FactStatus) :
    (separateMeasuresAuthority o s l = .established ↔
      o = .ethnicAutonomousOrgan ∧ s = .established ∧ l = .established) ∧
    (separateMeasuresAuthority o s l = .negated ↔
      o = .nonAutonomousOrgan ∨ s = .negated ∨ l = .negated) := by
  cases o <;> cases s <;> cases l <;> decide

@[legal_model] def art23OrganModel : LegalModel (List LocalRuleMaker) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 23) "1"
    "民族自治地方的自治机关可以根据本条例的精神，结合当地具体情况，制定单行办法。").literalModel
    "第 23 条明列民族自治地方的自治机关。" "仅用于主体枚举核对。"
    [.ethnicAutonomousOrgan]

@[legal_model] def art23OrganMap : LegalModel.EnumerationMapping art23OrganModel :=
  art23OrganModel.mapSingleExplicit "民族自治地方的自治机关" [.ethnicAutonomousOrgan]

@[legal_model, legal_organization_use] def art23OrganRefs :
    OrganizationReferences art23OrganMap :=
  art23OrganMap.uniformOrgType CnLaw.Semantics.Constitution.LocalOrgans.autonomousOrganRoleType

/-! ## 第 24 条：施行日期（1958 年 1 月 9 日公布并施行） -/

@[legal_model] def regulationInForceOn (d? : Option Ymd) : FactStatus :=
  match d? with
  | none => .undetermined
  | some d =>
    if !d.valid then .negated
    else FactStatus.ofBool ((⟨1958, 1, 9⟩ : Ymd).le d)

@[legal_model] def art24Binding : LegalModel (Option Ymd → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 24) "1"
      "本条例自公布之日起施行。")
    "本条例于 1958 年 1 月 9 日公布并自同日起施行；早于 1958-01-09 或非合法公历日不施行，日期缺失保持未决。"
    "仅核验本条例自公布日起的施行下界，不涉及未来修法或废止事件。"
    regulationInForceOn
    (externalFacts := ["待评估法律事实对应的公历日期。"])

theorem art24_commencement_boundary (d? : Option Ymd) :
    (regulationInForceOn d? = .established ↔
      ∃ d, d? = some d ∧ d.valid = true ∧ (⟨1958, 1, 9⟩ : Ymd).le d = true) ∧
    (regulationInForceOn d? = .negated ↔
      ∃ d, d? = some d ∧ (d.valid = false ∨ (⟨1958, 1, 9⟩ : Ymd).le d = false)) ∧
    (regulationInForceOn d? = .undetermined ↔ d? = none) ∧
    regulationInForceOn (some ⟨1958, 1, 8⟩) = .negated ∧
    regulationInForceOn (some ⟨1958, 1, 9⟩) = .established ∧
    regulationInForceOn (some ⟨1958, 2, 29⟩) = .negated := by
  refine ⟨?_, ?_, ?_, rfl, rfl, rfl⟩
  · cases d? with
    | none => simp [regulationInForceOn]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨1958, 1, 9⟩ : Ymd).le d <;>
        simp [regulationInForceOn, hv, hle, FactStatus.ofBool]
  · cases d? with
    | none => simp [regulationInForceOn]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨1958, 1, 9⟩ : Ymd).le d <;>
        simp [regulationInForceOn, hv, hle, FactStatus.ofBool]
  · cases d? with
    | none => simp [regulationInForceOn]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨1958, 1, 9⟩ : Ymd).le d <;>
        simp [regulationInForceOn, hv, hle, FactStatus.ofBool]

/-! ## 逐条原文—规则机器核验投影（第 15 至 24 条） -/

@[legal_model, legal_non_action] inductive StayChangesNormClause where
  | art15p1UrbanTempReg
  | art15p1HotelRegister
  | art15p2ExemptTempReg
  | art16p1ExtendOrMigrate
  | art16p1ReturnHome
  | art17p1DeclareChange
  | art17p1OrganVerifyUpdate
  | art17p2RequestProof
  | art18p1NameChangeStem
  | art18p2MinorNameChange
  | art18p3AdultNameChange
  | art19p1HouseholdEventChange
  | art20p1LiabilityStem
  | art20p2Item1NoReport
  | art20p3Item2FalseReport
  | art20p4Item3DocAbuse
  | art20p5Item4Impersonation
  | art20p6Item5HotelBreach
  | art21p1JudicialReferral
  | art22p1MpsFormat
  | art22p1ProvincialPrint
  | art22p2CostFee
  | art23p1AutonomousMeasures
  | art24p1Commencement
  deriving DecidableEq, Repr

@[legal_model] def nvArt15p1s1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 15) "1"
    "公民在常住地市、县范围以外的城市暂住三日以上的，由暂住地的户主或者本人在三日以内向户口登记机关申报暂住登记，离开前申报注销；").literalModel
    "定位第 15 条第 1 款前半句城市暂住三日以上申报与注销义务。" "仅用于第 15 条第 1 款第一记录核对。"
    [.art15p1UrbanTempReg]

@[legal_model] def nvArt15p1s1Map : LegalModel.EnumerationMapping nvArt15p1s1Model :=
  nvArt15p1s1Model.mapSingleExplicit
    "公民在常住地市、县范围以外的城市暂住三日以上的，由暂住地的户主或者本人在三日以内向户口登记机关申报暂住登记，离开前申报注销；"
    [.art15p1UrbanTempReg]

@[norm_projection] def nvArt15p1s1Proj : LegalModel.EnumerationProjection nvArt15p1s1Model :=
  nvArt15p1s1Map.statement .duty "暂住地的户主或者本人"
    (decode := nvArt15p1s1Map.decodeExact
      "向户口登记机关申报暂住登记，离开前申报注销"
      "公民在常住地市、县范围以外的城市暂住三日以上的，由暂住地的户主或者本人在三日以内向户口登记机关申报暂住登记，离开前申报注销；")
    (prerequisites := ["公民在常住地市、县范围以外的城市暂住三日以上"])
    (proceduralTiming := some "暂住三日以上，申报在三日以内")

@[legal_model] def nvArt15p1s2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 15) "1"
    "暂住在旅店的，由旅店设置旅客登记簿随时登记。").literalModel
    "定位第 15 条第 1 款后半句旅店设置旅客登记簿随时登记义务。" "仅用于第 15 条第 1 款第二记录核对。"
    [.art15p1HotelRegister]

@[legal_model] def nvArt15p1s2Map : LegalModel.EnumerationMapping nvArt15p1s2Model :=
  nvArt15p1s2Model.mapSingleExplicit
    "暂住在旅店的，由旅店设置旅客登记簿随时登记。"
    [.art15p1HotelRegister]

@[norm_projection] def nvArt15p1s2Proj : LegalModel.EnumerationProjection nvArt15p1s2Model :=
  nvArt15p1s2Map.statement .duty "旅店"
    (decode := nvArt15p1s2Map.decodeExact
      "设置旅客登记簿随时登记"
      "暂住在旅店的，由旅店设置旅客登记簿随时登记。")
    (prerequisites := ["暂住在旅店"])
    (proceduralTiming := some "随时")

@[legal_model] def nvArt15p2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 15) "2"
    "公民在常住地市、县范围以内暂住，或者在常住地市、县范围以外的农村暂住，除暂住在旅店的由旅店设置旅客登记簿随时登记以外，不办理暂住登记。").literalModel
    "定位第 15 条第 2 款免办暂住登记豁免及旅店但书。" "仅用于第 15 条第 2 款原文核对。"
    [.art15p2ExemptTempReg]

@[legal_model] def nvArt15p2Map : LegalModel.EnumerationMapping nvArt15p2Model :=
  nvArt15p2Model.mapSingleExplicit
    "公民在常住地市、县范围以内暂住，或者在常住地市、县范围以外的农村暂住，除暂住在旅店的由旅店设置旅客登记簿随时登记以外，不办理暂住登记。"
    [.art15p2ExemptTempReg]

@[norm_projection] def nvArt15p2Proj : LegalModel.EnumerationProjection nvArt15p2Model :=
  nvArt15p2Map.statement .exemption "公民"
    (decode := nvArt15p2Map.decodeExact
      "不办理暂住登记"
      "公民在常住地市、县范围以内暂住，或者在常住地市、县范围以外的农村暂住，除暂住在旅店的由旅店设置旅客登记簿随时登记以外，不办理暂住登记。")
    (prerequisites := ["在常住地市、县范围以内暂住，或者在常住地市、县范围以外的农村暂住"])
    (exceptions := ["暂住在旅店的由旅店设置旅客登记簿随时登记"])

@[legal_model] def nvArt16p1s1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 16) "1"
    "公民因私事离开常住地外出、暂住的时间超过三个月的，应当向户口登记机关申请延长时间或者办理迁移手续；").literalModel
    "定位第 16 条第 1 款前半句超三个月申请延期或办理迁移义务。" "仅用于第 16 条第 1 款第一记录核对。"
    [.art16p1ExtendOrMigrate]

@[legal_model] def nvArt16p1s1Map : LegalModel.EnumerationMapping nvArt16p1s1Model :=
  nvArt16p1s1Model.mapSingleExplicit
    "公民因私事离开常住地外出、暂住的时间超过三个月的，应当向户口登记机关申请延长时间或者办理迁移手续；"
    [.art16p1ExtendOrMigrate]

@[norm_projection] def nvArt16p1s1Proj : LegalModel.EnumerationProjection nvArt16p1s1Model :=
  nvArt16p1s1Map.statement .duty "公民"
    (decode := nvArt16p1s1Map.decodeExact
      "向户口登记机关申请延长时间或者办理迁移手续"
      "公民因私事离开常住地外出、暂住的时间超过三个月的，应当向户口登记机关申请延长时间或者办理迁移手续；")
    (prerequisites := ["因私事离开常住地外出、暂住的时间超过三个月"])
    (proceduralTiming := some "超过三个月")

@[legal_model] def nvArt16p1s2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 16) "1"
    "既无理由延长时间又无迁移条件的，应当返回常住地。").literalModel
    "定位第 16 条第 1 款后半句返回常住地义务。" "仅用于第 16 条第 1 款第二记录核对。"
    [.art16p1ReturnHome]

@[legal_model] def nvArt16p1s2Map : LegalModel.EnumerationMapping nvArt16p1s2Model :=
  nvArt16p1s2Model.mapSingleExplicit
    "既无理由延长时间又无迁移条件的，应当返回常住地。"
    [.art16p1ReturnHome]

@[norm_projection] def nvArt16p1s2Proj : LegalModel.EnumerationProjection nvArt16p1s2Model :=
  nvArt16p1s2Map.statement .duty "公民"
    (decode := nvArt16p1s2Map.decodeExact
      "返回常住地"
      "既无理由延长时间又无迁移条件的，应当返回常住地。")
    (prerequisites := ["既无理由延长时间又无迁移条件"])

@[legal_model] def nvArt17p1s1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 17) "1"
    "户口登记的内容需要变更或者更正的时候，由户主或者本人向户口登记机关申报；").literalModel
    "定位第 17 条第 1 款前半句变更更正申报义务。" "仅用于第 17 条第 1 款第一记录核对。"
    [.art17p1DeclareChange]

@[legal_model] def nvArt17p1s1Map : LegalModel.EnumerationMapping nvArt17p1s1Model :=
  nvArt17p1s1Model.mapSingleExplicit
    "户口登记的内容需要变更或者更正的时候，由户主或者本人向户口登记机关申报；"
    [.art17p1DeclareChange]

@[norm_projection] def nvArt17p1s1Proj : LegalModel.EnumerationProjection nvArt17p1s1Model :=
  nvArt17p1s1Map.statement .duty "户主或者本人"
    (decode := nvArt17p1s1Map.decodeExact
      "向户口登记机关申报变更或更正"
      "户口登记的内容需要变更或者更正的时候，由户主或者本人向户口登记机关申报；")
    (prerequisites := ["户口登记的内容需要变更或者更正"])

@[legal_model] def nvArt17p1s2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 17) "1"
    "户口登记机关审查属实后予以变更或者更正。").literalModel
    "定位第 17 条第 1 款后半句登记机关审查属实后予以变更更正义务。" "仅用于第 17 条第 1 款第二记录核对。"
    [.art17p1OrganVerifyUpdate]

@[legal_model] def nvArt17p1s2Map : LegalModel.EnumerationMapping nvArt17p1s2Model :=
  nvArt17p1s2Model.mapSingleExplicit
    "户口登记机关审查属实后予以变更或者更正。"
    [.art17p1OrganVerifyUpdate]

@[norm_projection] def nvArt17p1s2Proj : LegalModel.EnumerationProjection nvArt17p1s2Model :=
  nvArt17p1s2Map.statement .duty "户口登记机关"
    (decode := nvArt17p1s2Map.decodeExact
      "审查属实后予以变更或者更正"
      "户口登记机关审查属实后予以变更或者更正。")
    (prerequisites := ["申报变更或更正", "审查属实"])

@[legal_model] def nvArt17p2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 17) "2"
    "户口登记机关认为必要的时候，可以向申请人索取有关变更或者更正的证明。").literalModel
    "定位第 17 条第 2 款登记机关索取有关证明职权。" "仅用于第 17 条第 2 款原文核对。"
    [.art17p2RequestProof]

@[legal_model] def nvArt17p2Map : LegalModel.EnumerationMapping nvArt17p2Model :=
  nvArt17p2Model.mapSingleExplicit
    "户口登记机关认为必要的时候，可以向申请人索取有关变更或者更正的证明。"
    [.art17p2RequestProof]

@[norm_projection] def nvArt17p2Proj : LegalModel.EnumerationProjection nvArt17p2Model :=
  nvArt17p2Map.statement .authority "户口登记机关"
    (decode := nvArt17p2Map.decodeExact
      "向申请人索取有关变更或者更正的证明"
      "户口登记机关认为必要的时候，可以向申请人索取有关变更或者更正的证明。")
    (prerequisites := ["认为必要"])

@[legal_model] def nvArt18p1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 18) "1"
    "公民变更姓名，依照下列规定办理：").literalModel
    "定位第 18 条第 1 款变更姓名统领句。" "仅用于第 18 条第 1 款原文核对。"
    [.art18p1NameChangeStem]

@[legal_model] def nvArt18p1Map : LegalModel.EnumerationMapping nvArt18p1Model :=
  nvArt18p1Model.mapSingleExplicit "公民变更姓名，依照下列规定办理：" [.art18p1NameChangeStem]

@[norm_projection] def nvArt18p1Proj : LegalModel.EnumerationProjection nvArt18p1Model :=
  nvArt18p1Map.statement .procedure "公民"
    (decode := nvArt18p1Map.decodeExact
      "变更姓名依照下列规定办理"
      "公民变更姓名，依照下列规定办理：")
    (prerequisites := ["变更姓名"])

@[legal_model] def nvArt18p2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 18) "2"
    "一、未满十八周岁的人需要变更姓名的时候，由本人或者父母、收养人向户口登记机关申请变更登记；").literalModel
    "定位第 18 条第一项未满十八周岁变更姓名申请程序。" "仅用于第 18 条第 2 段落原文核对。"
    [.art18p2MinorNameChange]

@[legal_model] def nvArt18p2Map : LegalModel.EnumerationMapping nvArt18p2Model :=
  nvArt18p2Model.mapSingleExplicit
    "一、未满十八周岁的人需要变更姓名的时候，由本人或者父母、收养人向户口登记机关申请变更登记；"
    [.art18p2MinorNameChange]

@[norm_projection] def nvArt18p2Proj : LegalModel.EnumerationProjection nvArt18p2Model :=
  nvArt18p2Map.statement .procedure "未满十八周岁的人（由本人或者父母、收养人）"
    (decode := nvArt18p2Map.decodeExact
      "向户口登记机关申请变更登记"
      "一、未满十八周岁的人需要变更姓名的时候，由本人或者父母、收养人向户口登记机关申请变更登记；")
    (prerequisites := ["未满十八周岁", "需要变更姓名"])

@[legal_model] def nvArt18p3Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 18) "3"
    "二、十八周岁以上的人需要变更姓名的时候，由本人向户口登记机关申请变更登记。").literalModel
    "定位第 18 条第二项十八周岁以上变更姓名申请程序。" "仅用于第 18 条第 3 段落原文核对。"
    [.art18p3AdultNameChange]

@[legal_model] def nvArt18p3Map : LegalModel.EnumerationMapping nvArt18p3Model :=
  nvArt18p3Model.mapSingleExplicit
    "二、十八周岁以上的人需要变更姓名的时候，由本人向户口登记机关申请变更登记。"
    [.art18p3AdultNameChange]

@[norm_projection] def nvArt18p3Proj : LegalModel.EnumerationProjection nvArt18p3Model :=
  nvArt18p3Map.statement .procedure "十八周岁以上的人（由本人）"
    (decode := nvArt18p3Map.decodeExact
      "向户口登记机关申请变更登记"
      "二、十八周岁以上的人需要变更姓名的时候，由本人向户口登记机关申请变更登记。")
    (prerequisites := ["十八周岁以上", "需要变更姓名"])

@[legal_model] def nvArt19p1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 19) "1"
    "公民因结婚、离婚、收养、认领、分户、并户、失踪、寻回或者其他事由引起户口变动的时候，由户主或者本人向户口登记机关申报变更登记。").literalModel
    "定位第 19 条第 1 款户口变动变更登记义务。" "仅用于第 19 条第 1 款原文核对。"
    [.art19p1HouseholdEventChange]

@[legal_model] def nvArt19p1Map : LegalModel.EnumerationMapping nvArt19p1Model :=
  nvArt19p1Model.mapSingleExplicit
    "公民因结婚、离婚、收养、认领、分户、并户、失踪、寻回或者其他事由引起户口变动的时候，由户主或者本人向户口登记机关申报变更登记。"
    [.art19p1HouseholdEventChange]

@[norm_projection] def nvArt19p1Proj : LegalModel.EnumerationProjection nvArt19p1Model :=
  nvArt19p1Map.statement .duty "户主或者本人"
    (decode := nvArt19p1Map.decodeExact
      "向户口登记机关申报变更登记"
      "公民因结婚、离婚、收养、认领、分户、并户、失踪、寻回或者其他事由引起户口变动的时候，由户主或者本人向户口登记机关申报变更登记。")
    (prerequisites := ["因结婚、离婚、收养、认领、分户、并户、失踪、寻回或者其他事由引起户口变动"])

@[legal_model] def nvArt20p1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "1"
    "有下列情形之一的，根据情节轻重，依法给予治安管理处罚或者追究刑事责任：").literalModel
    "定位第 20 条第 1 款法律责任统领句。" "仅用于第 20 条第 1 款原文核对。"
    [.art20p1LiabilityStem]

@[legal_model] def nvArt20p1Map : LegalModel.EnumerationMapping nvArt20p1Model :=
  nvArt20p1Model.mapSingleExplicit
    "有下列情形之一的，根据情节轻重，依法给予治安管理处罚或者追究刑事责任："
    [.art20p1LiabilityStem]

@[norm_projection] def nvArt20p1Proj : LegalModel.EnumerationProjection nvArt20p1Model :=
  nvArt20p1Map.statement .penalty "违反本条例规定的人"
    (decode := nvArt20p1Map.decodeExact
      "根据情节轻重，依法给予治安管理处罚或者追究刑事责任"
      "有下列情形之一的，根据情节轻重，依法给予治安管理处罚或者追究刑事责任：")
    (prerequisites := ["有下列情形之一"])

@[legal_model] def nvArt20p2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "2"
    "一、不按照本条例的规定申报户口的；").literalModel
    "定位第 20 条第一项违法责任。" "仅用于第 20 条第 2 段落原文核对。" [.art20p2Item1NoReport]

@[legal_model] def nvArt20p2Map : LegalModel.EnumerationMapping nvArt20p2Model :=
  nvArt20p2Model.mapSingleExplicit "一、不按照本条例的规定申报户口的；" [.art20p2Item1NoReport]

@[norm_projection] def nvArt20p2Proj : LegalModel.EnumerationProjection nvArt20p2Model :=
  nvArt20p2Map.statement .penalty "不按照本条例的规定申报户口的人"
    (decode := nvArt20p2Map.decodeExact
      "依法给予治安管理处罚或者追究刑事责任"
      "一、不按照本条例的规定申报户口的；")
    (prerequisites := ["不按照本条例的规定申报户口"])

@[legal_model] def nvArt20p3Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "3"
    "二、假报户口的；").literalModel
    "定位第 20 条第二项违法责任。" "仅用于第 20 条第 3 段落原文核对。" [.art20p3Item2FalseReport]

@[legal_model] def nvArt20p3Map : LegalModel.EnumerationMapping nvArt20p3Model :=
  nvArt20p3Model.mapSingleExplicit "二、假报户口的；" [.art20p3Item2FalseReport]

@[norm_projection] def nvArt20p3Proj : LegalModel.EnumerationProjection nvArt20p3Model :=
  nvArt20p3Map.statement .penalty "假报户口的人"
    (decode := nvArt20p3Map.decodeExact
      "依法给予治安管理处罚或者追究刑事责任"
      "二、假报户口的；")
    (prerequisites := ["假报户口"])

@[legal_model] def nvArt20p4Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "4"
    "三、伪造、涂改、转让、出借、出卖户口证件的；").literalModel
    "定位第 20 条第三项违法责任。" "仅用于第 20 条第 4 段落原文核对。" [.art20p4Item3DocAbuse]

@[legal_model] def nvArt20p4Map : LegalModel.EnumerationMapping nvArt20p4Model :=
  nvArt20p4Model.mapSingleExplicit "三、伪造、涂改、转让、出借、出卖户口证件的；"
    [.art20p4Item3DocAbuse]

@[norm_projection] def nvArt20p4Proj : LegalModel.EnumerationProjection nvArt20p4Model :=
  nvArt20p4Map.statement .penalty "伪造、涂改、转让、出借、出卖户口证件的人"
    (decode := nvArt20p4Map.decodeExact
      "依法给予治安管理处罚或者追究刑事责任"
      "三、伪造、涂改、转让、出借、出卖户口证件的；")
    (prerequisites := ["伪造、涂改、转让、出借、出卖户口证件"])

@[legal_model] def nvArt20p5Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "5"
    "四、冒名顶替他人户口的；").literalModel
    "定位第 20 条第四项违法责任。" "仅用于第 20 条第 5 段落原文核对。" [.art20p5Item4Impersonation]

@[legal_model] def nvArt20p5Map : LegalModel.EnumerationMapping nvArt20p5Model :=
  nvArt20p5Model.mapSingleExplicit "四、冒名顶替他人户口的；" [.art20p5Item4Impersonation]

@[norm_projection] def nvArt20p5Proj : LegalModel.EnumerationProjection nvArt20p5Model :=
  nvArt20p5Map.statement .penalty "冒名顶替他人户口的人"
    (decode := nvArt20p5Map.decodeExact
      "依法给予治安管理处罚或者追究刑事责任"
      "四、冒名顶替他人户口的；")
    (prerequisites := ["冒名顶替他人户口"])

@[legal_model] def nvArt20p6Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 20) "6"
    "五、旅店管理人不按照规定办理旅客登记的。").literalModel
    "定位第 20 条第五项违法责任。" "仅用于第 20 条第 6 段落原文核对。" [.art20p6Item5HotelBreach]

@[legal_model] def nvArt20p6Map : LegalModel.EnumerationMapping nvArt20p6Model :=
  nvArt20p6Model.mapSingleExplicit "五、旅店管理人不按照规定办理旅客登记的。"
    [.art20p6Item5HotelBreach]

@[norm_projection] def nvArt20p6Proj : LegalModel.EnumerationProjection nvArt20p6Model :=
  nvArt20p6Map.statement .penalty "旅店管理人"
    (decode := nvArt20p6Map.decodeExact
      "依法给予治安管理处罚或者追究刑事责任"
      "五、旅店管理人不按照规定办理旅客登记的。")
    (prerequisites := ["不按照规定办理旅客登记"])

@[legal_model] def nvArt21p1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 21) "1"
    "户口登记机关在户口登记工作中，如果发现有反革命分子和其他犯罪分子，应当提请司法机关依法追究刑事责任。").literalModel
    "定位第 21 条第 1 款发现犯罪分子提请司法机关追责义务。" "仅用于第 21 条第 1 款原文核对。"
    [.art21p1JudicialReferral]

@[legal_model] def nvArt21p1Map : LegalModel.EnumerationMapping nvArt21p1Model :=
  nvArt21p1Model.mapSingleExplicit
    "户口登记机关在户口登记工作中，如果发现有反革命分子和其他犯罪分子，应当提请司法机关依法追究刑事责任。"
    [.art21p1JudicialReferral]

@[norm_projection] def nvArt21p1Proj : LegalModel.EnumerationProjection nvArt21p1Model :=
  nvArt21p1Map.statement .duty "户口登记机关"
    (decode := nvArt21p1Map.decodeExact
      "提请司法机关依法追究刑事责任"
      "户口登记机关在户口登记工作中，如果发现有反革命分子和其他犯罪分子，应当提请司法机关依法追究刑事责任。")
    (prerequisites := ["在户口登记工作中发现反革命分子和其他犯罪分子"])

@[legal_model] def nvArt22p1s1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 22) "1"
    "户口簿、册、表格、证件，由中华人民共和国公安部统一制定式样，").literalModel
    "定位第 22 条第 1 款前半句公安部统一制定式样职权。" "仅用于第 22 条第 1 款第一记录核对。"
    [.art22p1MpsFormat]

@[legal_model] def nvArt22p1s1Map : LegalModel.EnumerationMapping nvArt22p1s1Model :=
  nvArt22p1s1Model.mapSingleExplicit
    "户口簿、册、表格、证件，由中华人民共和国公安部统一制定式样，"
    [.art22p1MpsFormat]

@[norm_projection] def nvArt22p1s1Proj : LegalModel.EnumerationProjection nvArt22p1s1Model :=
  nvArt22p1s1Map.statement .authority "中华人民共和国公安部"
    (decode := nvArt22p1s1Map.decodeExact
      "统一制定户口簿、册、表格、证件的式样"
      "户口簿、册、表格、证件，由中华人民共和国公安部统一制定式样，")

@[legal_model] def nvArt22p1s2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 22) "1"
    "由省、自治区、直辖市公安机关统筹印制。").literalModel
    "定位第 22 条第 1 款后半句省级公安机关统筹印制职权。" "仅用于第 22 条第 1 款第二记录核对。"
    [.art22p1ProvincialPrint]

@[legal_model] def nvArt22p1s2Map : LegalModel.EnumerationMapping nvArt22p1s2Model :=
  nvArt22p1s2Model.mapSingleExplicit
    "由省、自治区、直辖市公安机关统筹印制。"
    [.art22p1ProvincialPrint]

@[norm_projection] def nvArt22p1s2Proj : LegalModel.EnumerationProjection nvArt22p1s2Model :=
  nvArt22p1s2Map.statement .authority "省、自治区、直辖市公安机关"
    (decode := nvArt22p1s2Map.decodeExact
      "统筹印制户口簿、册、表格、证件"
      "由省、自治区、直辖市公安机关统筹印制。")

@[legal_model] def nvArt22p2Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 22) "2"
    "公民领取户口簿和迁移证应当缴纳工本费。").literalModel
    "定位第 22 条第 2 款公民领取户口簿和迁移证缴纳工本费义务。" "仅用于第 22 条第 2 款原文核对。"
    [.art22p2CostFee]

@[legal_model] def nvArt22p2Map : LegalModel.EnumerationMapping nvArt22p2Model :=
  nvArt22p2Model.mapSingleExplicit
    "公民领取户口簿和迁移证应当缴纳工本费。"
    [.art22p2CostFee]

@[norm_projection] def nvArt22p2Proj : LegalModel.EnumerationProjection nvArt22p2Model :=
  nvArt22p2Map.statement .duty "公民"
    (decode := nvArt22p2Map.decodeExact
      "缴纳工本费"
      "公民领取户口簿和迁移证应当缴纳工本费。")
    (prerequisites := ["领取户口簿和迁移证"])
    (quantityConstraint := some "工本费")

@[legal_model] def nvArt23p1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 23) "1"
    "民族自治地方的自治机关可以根据本条例的精神，结合当地具体情况，制定单行办法。").literalModel
    "定位第 23 条第 1 款民族自治地方自治机关制定单行办法职权。" "仅用于第 23 条第 1 款原文核对。"
    [.art23p1AutonomousMeasures]

@[legal_model] def nvArt23p1Map : LegalModel.EnumerationMapping nvArt23p1Model :=
  nvArt23p1Model.mapSingleExplicit
    "民族自治地方的自治机关可以根据本条例的精神，结合当地具体情况，制定单行办法。"
    [.art23p1AutonomousMeasures]

@[norm_projection] def nvArt23p1Proj : LegalModel.EnumerationProjection nvArt23p1Model :=
  nvArt23p1Map.statement .authority "民族自治地方的自治机关"
    (decode := nvArt23p1Map.decodeExact
      "制定单行办法"
      "民族自治地方的自治机关可以根据本条例的精神，结合当地具体情况，制定单行办法。")
    (prerequisites := ["根据本条例的精神，结合当地具体情况"])

@[legal_model] def nvArt24p1Model : LegalModel (List StayChangesNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_001", "1958-01-09"⟩ (.ordinary 24) "1"
    "本条例自公布之日起施行。").literalModel
    "定位第 24 条第 1 款公布施行效力条款。" "仅用于第 24 条第 1 款原文核对。"
    [.art24p1Commencement]

@[legal_model] def nvArt24p1Map : LegalModel.EnumerationMapping nvArt24p1Model :=
  nvArt24p1Model.mapSingleExplicit "本条例自公布之日起施行。" [.art24p1Commencement]

@[norm_projection] def nvArt24p1Proj : LegalModel.EnumerationProjection nvArt24p1Model :=
  nvArt24p1Map.statement .effect "本条例"
    (decode := nvArt24p1Map.decodeExact "自公布之日起施行" "本条例自公布之日起施行。")
    (proceduralTiming := some "自公布之日起")

end CnLaw.Semantics.Administrative.PublicServices.HouseholdRegistrationStayAndChanges
