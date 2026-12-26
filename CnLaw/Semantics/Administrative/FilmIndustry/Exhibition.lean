import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国电影产业促进法》第29、30条 放映时长与运营义务
2016-11-07 通过，第60条规定自 2017-03-01 施行。
https://www.chinafilm.gov.cn/xxgk/zcfg/flfg/201611/t20161107_1460.html
以同一影院同一年度或同一流动放映活动为单位。两种业务分别核对。
-/

namespace CnLaw.Semantics.FilmIndustry.Exhibition
open CnLaw CnLaw.Organization

/-- 同一精确时间单位，年度电影放映时长按摄制主体分为互斥三组。
合格指境内法人、其他组织摄制，含依法视同的合作摄制影片。归属未明计入 pending。
未查清全年总量时整份账本用 none。 -/
@[legal_model] structure YearLog where
  qualifying : Nat
  pending : Nat
  other : Nat

@[legal_model] def total (y : YearLog) : Nat := y.qualifying + y.pending + y.other

/-- 即使所有待核时长都计入仍不足，才确认未达标。比例参数分母为零时不作判断。 -/
@[legal_model] def share (num den : Nat) : Option YearLog → FactStatus
  | none => .undetermined
  | some y =>
    if den = 0 ∨ total y = 0 then .undetermined
    else if num * total y ≤ den * y.qualifying then .established
    else if den * (y.qualifying + y.pending) < num * total y then .negated
    else .undetermined

/-- 每项表示须核实的合规条件，比例参数依次为分子、分母。 -/
@[legal_model, legal_non_action] inductive Requirement where
  | sessions | slots | annualShare (num den : Nat)
  | quality | facilities | equipment | ticketSystem
  deriving DecidableEq, Repr

@[legal_model] def schedule : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_062", "2016-11-07"⟩ 29 "1"
    "电影院应当合理安排由境内法人、其他组织所摄制电影的放映场次和时段，并且放映的时长不得低于年放映电影时长总和的三分之二。").literalModel
    "影院对境内法人、其他组织摄制的电影应兼顾场次合理、时段合理及年度时长至少三分之二。"
    "仅影院，场次和时段合理性分别核实，不能以场次数代替时长。"
    [.sessions, .slots, .annualShare 2 3]

@[legal_model] def scheduleMap : LegalModel.EnumerationMapping schedule :=
  schedule.mapSingleExplicit "电影院应当合理安排由境内法人、其他组织所摄制电影的放映场次和时段，并且放映的时长不得低于年放映电影时长总和的三分之二"
    [.sessions, .slots, .annualShare 2 3]

@[norm_projection] def scheduleProjection : LegalModel.EnumerationProjection schedule :=
  scheduleMap.statement .duty "电影院"
    (decode := scheduleMap.decodeExact
      "合理安排由境内法人、其他组织所摄制电影的放映场次和时段，并且放映的时长不得低于年放映电影时长总和的三分之二"
      "电影院应当合理安排由境内法人、其他组织所摄制电影的放映场次和时段，并且放映的时长不得低于年放映电影时长总和的三分之二")
    (quantityConstraint := some "年放映电影时长总和的三分之二")

@[legal_model] def quality : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_062", "2016-11-07"⟩ 29 "2"
    "电影院以及从事电影流动放映活动的企业、个人应当保障电影放映质量。").literalModel
    "影院和流动放映企业、个人均须保障电影放映质量。"
    "质量保障单独核实，不从设备达标推定。" [.quality]

@[legal_model] def qualityMap : LegalModel.EnumerationMapping quality :=
  quality.mapSingleExplicit "电影院以及从事电影流动放映活动的企业、个人应当保障电影放映质量" [.quality]

@[norm_projection] def qualityProjection : LegalModel.EnumerationProjection quality :=
  qualityMap.statement .duty "电影院以及从事电影流动放映活动的企业、个人"
    (decode := qualityMap.decodeExact
      "保障电影放映质量"
      "电影院以及从事电影流动放映活动的企业、个人应当保障电影放映质量")

@[legal_model] def standards : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_062", "2016-11-07"⟩ 30 "1"
    "电影院的设施、设备以及用于流动放映的设备应当符合电影放映技术的国家标准。").literalModel
    "影院的设施和设备均须符合放映技术国标，流动放映核对所用设备。"
    "按对象核对，抽取主体是经营者概括，不据此增设流动放映设施义务。" [.facilities, .equipment]

@[legal_model] def standardsMap : LegalModel.EnumerationMapping standards :=
  standards.mapSingleExplicit "电影院的设施、设备以及用于流动放映的设备应当符合电影放映技术的国家标准"
    [.facilities, .equipment]

@[norm_projection] def standardsProjection : LegalModel.EnumerationProjection standards :=
  standardsMap.statement .duty "电影院、从事流动放映活动的企业或个人"

@[legal_model] def ticketing : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_062", "2016-11-07"⟩ 30 "2"
    "电影院应当按照国家有关规定安装计算机售票系统。").literalModel
    "影院须依国家有关规定安装计算机售票系统。"
    "仅检查影院，安装是否符合有关规定需外部核实。" [.ticketSystem]

@[legal_model] def ticketMap : LegalModel.EnumerationMapping ticketing :=
  ticketing.mapSingleExplicit "电影院应当按照国家有关规定安装计算机售票系统" [.ticketSystem]

@[norm_projection] def ticketProjection : LegalModel.EnumerationProjection ticketing :=
  ticketMap.statement .duty "电影院"
    (decode := ticketMap.decodeExact
      "按照国家有关规定安装计算机售票系统"
      "电影院应当按照国家有关规定安装计算机售票系统")

/-- 场次、时段均指第29条第1款所指影片。设施、设备分别按放映技术国标核实。 -/
@[legal_model] structure Evidence where
  ledger : Option YearLog
  sessionsReasonable : FactStatus
  slotsReasonable : FactStatus
  qualityAssured : FactStatus
  facilitiesConform : FactStatus
  equipmentConforms : FactStatus
  systemInstalledAsRequired : FactStatus

@[legal_model] def assess (e : Evidence) : Requirement → FactStatus
  | .sessions => e.sessionsReasonable
  | .slots => e.slotsReasonable
  | .annualShare n d => share n d e.ledger
  | .quality => e.qualityAssured
  | .facilities => e.facilitiesConform
  | .equipment => e.equipmentConforms
  | .ticketSystem => e.systemInstalledAsRequired

@[legal_model, legal_non_action] inductive Activity where
  | cinema | mobileEnterprise | mobileIndividual
  deriving DecidableEq, Repr

/-- 第29条第2款共用的质量义务主体。“从事电影流动放映活动”同时限定企业和个人。 -/
@[legal_model] def qualityActors : LegalModel (List Activity) :=
  quality.reading.source.literalModel
    "电影院和从事电影流动放映活动的企业、个人均在质量保障范围内。"
    "按所核活动区分，同一经营者兼营时分别核对。"
    [.cinema, .mobileEnterprise, .mobileIndividual]

@[legal_model] def qualityActorsMap : LegalModel.EnumerationMapping qualityActors :=
  qualityActors.mapEntries
    [("电影院", [.cinema]), ("从事电影流动放映活动的企业、个人", [.mobileEnterprise, .mobileIndividual])]

@[legal_model] def applicable : Activity → List Requirement
  | .cinema => schedule.expected ++ quality.expected ++ standards.expected ++ ticketing.expected
  | .mobileEnterprise | .mobileIndividual =>
      quality.expected ++ standards.expected.filter (· == .equipment)

@[legal_model] def compliance : LegalModel (Activity → Evidence → FactStatus) :=
  ⟨{ source := quality.reading.source
     methods := [.literal, .systematic]
     supporting := [.related schedule.reading.source "影院排片与年度时长",
       .related standards.reading.source "按放映方式选择国标适用对象",
       .related ticketing.reading.source "影院售票系统"]
     conclusion := "各适用项同时满足才确认两条要求均已满足，任一项确证不满足即可否定整体。"
     scopeNote := "仅核第29、30条。零总时长无可比比例，暂留未定。放映方式未明时分支核对。"
     externalFacts := ["年度完整时长及摄制主体归属，场次和时段合理性，质量保障，适用国标与安装规定及履行证据。"] },
   fun a e => FactStatus.all ((applicable a).map (assess e))⟩

/-- 任一可能补证结果均足额，等价于只计已核实时长也足额且年度总时长非零。 -/
theorem guaranteed_iff (y : YearLog) :
    share 2 3 (some y) = .established ↔
      0 < total y ∧ ∀ k ≤ y.pending, 2 * total y ≤ 3 * (y.qualifying + k) := by
  suffices share 2 3 (some y) = .established ↔
      0 < total y ∧ 2 * total y ≤ 3 * y.qualifying by
    rw [this]
    constructor
    · rintro ⟨h, hq⟩
      exact ⟨h, fun k _ => by omega⟩
    · rintro ⟨h, hall⟩
      exact ⟨h, by simpa using hall 0 (Nat.zero_le _)⟩
  simp only [share]
  repeat' split
  all_goals simp <;> omega

theorem shortfall_iff (y : YearLog) :
    share 2 3 (some y) = .negated ↔
      3 * (y.qualifying + y.pending) < 2 * total y := by
  simp only [share]
  repeat' split
  all_goals simp <;> omega

/-- 待核归属能改变结论的精确区间，右端取等仍有达标可能。 -/
theorem unresolved_iff (y : YearLog) :
    share 2 3 (some y) = .undetermined ↔ total y = 0 ∨
      (3 * y.qualifying < 2 * total y ∧
       2 * total y ≤ 3 * (y.qualifying + y.pending)) := by
  simp only [share]
  repeat' split
  all_goals simp <;> omega

/-- 固定总时长，将待核部分全部归入或全部排除，恰好得到两种相反结论。 -/
theorem completion_flip (q p o : Nat) (positive : 0 < q + p + o) :
    share 2 3 (some ⟨q,p,o⟩) = .undetermined ↔
      share 2 3 (some ⟨q+p,0,o⟩) = .established ∧
      share 2 3 (some ⟨q,0,p+o⟩) = .negated := by
  rw [unresolved_iff, guaranteed_iff, shortfall_iff]
  simp [total]
  omega

/-- 新增合格影片放映时长也扩大分母。保留原待核部分不变，求不依赖其归属的达标下界。 -/
theorem extra_time_iff (q p o k : Nat) :
    share 2 3 (some ⟨q+k,p,o⟩) = .established ↔
      0 < q + p + o + k ∧ 2 * (q + p + o) - 3 * q ≤ k := by
  rw [guaranteed_iff]
  simp only [total]
  constructor
  · rintro ⟨h, hall⟩
    have := hall 0 (Nat.zero_le _)
    omega
  · rintro ⟨h, hk⟩
    exact ⟨by omega, fun r _ => by omega⟩

example :
    share 2 3 (some ⟨199+2,0,101⟩) = .negated ∧
    share 2 3 (some ⟨199+3,0,101⟩) = .established := by decide

theorem cinema_iff (e : Evidence) :
    compliance.expected .cinema e = .established ↔
      e.sessionsReasonable = .established ∧ e.slotsReasonable = .established ∧
      share 2 3 e.ledger = .established ∧ e.qualityAssured = .established ∧
      e.facilitiesConform = .established ∧ e.equipmentConforms = .established ∧
      e.systemInstalledAsRequired = .established := by
  change FactStatus.all [e.sessionsReasonable, e.slotsReasonable, share 2 3 e.ledger,
    e.qualityAssured, e.facilitiesConform, e.equipmentConforms,
    e.systemInstalledAsRequired] = _ ↔ _
  simp [FactStatus.all, FactStatus.and_eq_established_iff]

theorem mobile_checks (e : Evidence) :
    compliance.expected .mobileEnterprise e = e.qualityAssured.and e.equipmentConforms ∧
    compliance.expected .mobileIndividual e = e.qualityAssured.and e.equipmentConforms := by
  have h (s : FactStatus) : s.and .established = s := by cases s <;> rfl
  change e.qualityAssured.and (e.equipmentConforms.and .established) = _ ∧
    e.qualityAssured.and (e.equipmentConforms.and .established) = _
  rw [h]
  exact ⟨rfl, rfl⟩

theorem failure_iff (a : Activity) (e : Evidence) :
    compliance.expected a e = .negated ↔
      ∃ r ∈ applicable a, assess e r = .negated := by
  simp [compliance, FactStatus.all_eq_negated_iff]

theorem pending_iff (a : Activity) (e : Evidence) :
    compliance.expected a e = .undetermined ↔
      (∀ r ∈ applicable a, assess e r ≠ .negated) ∧
      ∃ r ∈ applicable a, assess e r = .undetermined := by
  simp [compliance, FactStatus.all_eq_undetermined_iff]

example (n : Nat) (y : YearLog) : share n 0 (some y) = .undetermined := by
  simp [share]

example :
    share 2 3 (some ⟨200,0,100⟩) = .established ∧
    share 2 3 (some ⟨199,0,101⟩) = .negated ∧
    share 2 3 (some ⟨199,1,100⟩) = .undetermined ∧
    share 2 3 (some ⟨200,1,99⟩) = .established ∧
    share 2 3 (some ⟨198,1,101⟩) = .negated ∧
    share 2 3 (some ⟨2,0,2⟩) = .negated ∧
    share 2 3 (some ⟨0,0,0⟩) = .undetermined ∧
    share 2 3 none = .undetermined := by decide

example :
    let e : Evidence := ⟨some ⟨2,0,1⟩, .established, .established, .established,
      .established, .established, .established⟩
    compliance.expected .cinema e = .established ∧
    compliance.expected .cinema { e with ledger := some ⟨199,1,100⟩ } = .undetermined ∧
    compliance.expected .cinema { e with ledger := some ⟨198,1,101⟩ } = .negated ∧
    compliance.expected .cinema { e with slotsReasonable := .negated } = .negated ∧
    compliance.expected .cinema { e with facilitiesConform := .undetermined } = .undetermined ∧
    compliance.expected .cinema { e with ledger := none, systemInstalledAsRequired := .negated } = .negated ∧
    compliance.expected .mobileIndividual { e with ledger := none, facilitiesConform := .negated, systemInstalledAsRequired := .negated } = .established ∧
    compliance.expected .mobileEnterprise { e with equipmentConforms := .negated } = .negated ∧
    compliance.expected .mobileIndividual { e with qualityAssured := .undetermined } = .undetermined := by
  decide

end CnLaw.Semantics.FilmIndustry.Exhibition
