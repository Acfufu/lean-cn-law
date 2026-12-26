import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《职业病防治法》第 49 条：职业病诊断中劳动仲裁的期限对照与起诉窗口算术核验

《中华人民共和国职业病防治法》（2018-12-29 修正，全国骨架 `cn_06_015`）第 49 条：

> 职业病诊断、鉴定过程中，在确认劳动者职业史、职业病危害接触史时，当事人对劳动关系、工种、
> 工作岗位或者在岗时间有争议的，可以向当地的劳动人事争议仲裁委员会申请仲裁；接到申请的
> 劳动人事争议仲裁委员会应当受理，并在三十日内作出裁决。
> ……
> 劳动者对仲裁裁决不服的，可以依法向人民法院提起诉讼。
> 用人单位对仲裁裁决不服的，可以在职业病诊断、鉴定程序结束之日起十五日内依法向人民法院提起诉讼；
> 诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。

对照《劳动争议调解仲裁法》（2008-05-01 施行，全国骨架 `cn_09_007`）第 43 条第 1 款与第 50 条：

> 仲裁庭裁决劳动争议案件，应当自劳动争议仲裁委员会受理仲裁申请之日起四十五日内结束。
> 案情复杂需要延期的，经劳动争议仲裁委员会主任批准，可以延期并书面通知当事人，
> 但是延长期限不得超过十五日。逾期未作出仲裁裁决的，当事人可以就该劳动争议事项向人民法院提起诉讼。

> 当事人对本法第四十七条规定以外的其他劳动争议案件的仲裁裁决不服的，可以自收到仲裁裁决书之日起
> 十五日内向人民法院提起诉讼；期满不起诉的，裁决书发生法律效力。

本模块只作条件式文本与算术核验，不登记为立法缺陷：

1. **裁决上限的共同可满足性与差别区间**：假定两法规则并具适用且同日起算，第 49 条第 1 款的三十日与
   第 43 条第 1 款的四十五日（经批准延期 k 日时为 `45 + k`，`k ≤ 15`，最大六十日）均为**上限**而非下限。
   因此凡在第 30 日以内（`d ≤ 30`）作出裁决，同时满足两个上限；仅在第 31 至 45 日（或获准延期 k 日时的
   第 31 至 `45 + k` 日）这一差别区间内，两项上限给出不同判断。逾期起诉出口以「尚未作出仲裁裁决」为
   前提，仅当未裁决且经过日数超过所采上限时触发。
2. **双方起诉窗口的条件式比较**：第 49 条第 4 款以「诊断、鉴定程序结束之日」起算用人单位的十五日窗口，
   第 49 条第 3 款转致第 50 条（针对第 47 条终局裁决以外的案件）以「收到裁决书之日」起算劳动者的十五日窗口。
   本模块仅证明条件算术：若假定程序结束日 `e` 早于裁决送达日 `s` 且 `e + 15 < s`，则两段闭区间不相交；
   本模块**不主张**该时序在现行实务或法教义上必然发生（仓内既往筛查记录 `e6d07e8f2754` 已以「裁决作出前无
   起诉对象」为由否定无条件提前届满主张）。

边界与日期简化说明：日数以起算事件当日为第 0 日的非负整数偏移表示（闭区间 `[a, a + 15]` 含 16 个整数点，
与法定期间长度十五日区分）；《民事诉讼法》第 85 条关于始日不计、法定休假日顺延及期间中止、中断等规则
均不在本算术模型内。不判断个案应适用特别法还是普通法、不判断程序何时结束、亦不主张立法修改方向。
-/

namespace CnLaw.Semantics.OccupationalDiseaseProcedure

open CnLaw CnLaw.Interpretation

@[legal_source] def art49p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_015", "2018-12-29", ArticleId.ordinary 49, "1"⟩
  quotation := "职业病诊断、鉴定过程中，在确认劳动者职业史、职业病危害接触史时，当事人对劳动关系、工种、工作岗位或者在岗时间有争议的，可以向当地的劳动人事争议仲裁委员会申请仲裁；接到申请的劳动人事争议仲裁委员会应当受理，并在三十日内作出裁决。"

@[legal_source] def art43p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_09_007", "2008-05-01", ArticleId.ordinary 43, "1"⟩
  quotation := "仲裁庭裁决劳动争议案件，应当自劳动争议仲裁委员会受理仲裁申请之日起四十五日内结束。案情复杂需要延期的，经劳动争议仲裁委员会主任批准，可以延期并书面通知当事人，但是延长期限不得超过十五日。逾期未作出仲裁裁决的，当事人可以就该劳动争议事项向人民法院提起诉讼。"

/-! ## 一、裁决期限上限：共同可满足性与差别区间 -/

/-- 第 49 条第 1 款的裁决上限：三十日，且本条未规定延期条款。 -/
@[legal_model] def awardMaxOccupational : Nat :=
  30

@[legal_model] def awardOccupationalModel : LegalModel Nat :=
  ⟨{ source := art49p1
     methods := [.literal]
     conclusion := "职业病诊断、鉴定过程中确认职业史等引发的特定劳动关系争议，仲裁委自受理之日起三十日内作出裁决，本条未设延期。"
     scopeNote := "只取三十日上限；本条不提供延期参数，不判断与其他条款的特别法优先关系。"
     externalFacts := ["是否属于职业病诊断、鉴定过程中确认职业史或接触史所需的特定争议。", "仲裁委受理仲裁申请的日期。"] },
   awardMaxOccupational⟩

/-- 第 43 条的普通裁决上限：四十五日。 -/
@[legal_model] def awardMaxGeneralPlain : Nat :=
  45

/-- 第 43 条经批准延期后的最大裁决上限：四十五日加十五日（六十日仅为最大值）。 -/
@[legal_model] def awardMaxGeneralExtended : Nat :=
  60

/-- 第 43 条在经主任批准并书面通知延期的个案上限：四十五日加实际获准延期日数 k（k ≤ 15）。 -/
@[legal_model] def awardMaxGeneralWithExtension (extraDays : Nat) : Nat :=
  awardMaxGeneralPlain + extraDays

@[legal_model] def awardGeneralModel : LegalModel (Nat × (Nat → Nat)) :=
  ⟨{ source := art43p1
     methods := [.literal]
     conclusion := "劳动争议仲裁自受理之日起四十五日内结束；案情复杂经批准并书面通知延期的，延长期限不超过十五日，当期上限为 45 + k 日（最高六十日）。"
     scopeNote := "只取上限算术表达；是否案情复杂、是否经主任批准并书面通知以及具体获准延期日数 k（k ≤ 15）由外部事实核定。"
     externalFacts := ["是否经主任批准并书面通知延期。", "实际获准延期的日数 k（不超过十五日）。"] },
   (awardMaxGeneralExtended, awardMaxGeneralWithExtension)⟩

/-- 共同可满足性：两处规定均为上限；凡在三十日内作出裁决，同时满足第 49 条与第 43 条（含最大延期上限）。 -/
theorem both_caps_jointly_satisfiable (d : Nat) (h : d ≤ awardMaxOccupational) :
    d ≤ awardMaxGeneralPlain ∧ d ≤ awardMaxGeneralExtended := by
  simp only [awardMaxOccupational, awardMaxGeneralPlain, awardMaxGeneralExtended] at *
  omega

/-- 含可变延期时的共同可满足性：对任意获准延期日数 k ≤ 15，凡 d ≤ 30 均同时满足 45 + k 上限，且 45 + k ≤ 60。 -/
theorem both_caps_jointly_satisfiable_with_extension (d k : Nat) (hk : k ≤ 15)
    (h : d ≤ awardMaxOccupational) :
    d ≤ awardMaxGeneralWithExtension k ∧ awardMaxGeneralWithExtension k ≤ awardMaxGeneralExtended := by
  simp only [awardMaxOccupational, awardMaxGeneralWithExtension, awardMaxGeneralPlain,
    awardMaxGeneralExtended] at *
  omega

/-- 无延期差别区间：假定两法并具适用且同日起算，受理后第 31 至 45 日已超第 49 条上限而仍在第 43 条普通上限内。 -/
theorem award_day_in_divergence_band (d : Nat) :
    (awardMaxOccupational < d ∧ d ≤ awardMaxGeneralPlain) ↔
      (31 ≤ d ∧ d ≤ 45) := by
  simp only [awardMaxOccupational, awardMaxGeneralPlain]
  omega

/-- 经批准延期 k 日（k ≤ 15）时的差别区间为第 31 至 45 + k 日，且当期上限不超过六十日（例如延 5 日时第 51 日已越界）。 -/
theorem award_day_in_extended_divergence_band (d k : Nat) (hk : k ≤ 15) :
    ((awardMaxOccupational < d ∧ d ≤ awardMaxGeneralWithExtension k) ↔
      (31 ≤ d ∧ d ≤ 45 + k)) ∧
    awardMaxGeneralWithExtension k ≤ awardMaxGeneralExtended := by
  simp only [awardMaxOccupational, awardMaxGeneralWithExtension, awardMaxGeneralPlain,
    awardMaxGeneralExtended]
  omega

/-- 边界算例：第 30 日同时满足两上限；第 31、45 日落入普通差别区间；第 46 日超出普通上限；延期 5 日时第 50 日未越界、第 51 日越界。 -/
theorem award_cap_boundaries :
    (30 ≤ awardMaxOccupational ∧ 30 ≤ awardMaxGeneralPlain) ∧
    (awardMaxOccupational < 31 ∧ 31 ≤ awardMaxGeneralPlain) ∧
    (awardMaxOccupational < 45 ∧ 45 ≤ awardMaxGeneralPlain) ∧
    ¬ (46 ≤ awardMaxGeneralPlain) ∧
    (50 ≤ awardMaxGeneralWithExtension 5 ∧ ¬ (51 ≤ awardMaxGeneralWithExtension 5)) := by
  simp only [awardMaxOccupational, awardMaxGeneralPlain, awardMaxGeneralWithExtension]
  omega

/-! ## 二、逾期未作出裁决的起诉出口 -/

/-- 第 43 条逾期起诉出口：须同时满足「尚未作出仲裁裁决」与「经过日数超过当期上限」。 -/
@[legal_model] def outletAtGeneralLimit (awardRendered : Bool) (limit d : Nat) : Prop :=
  awardRendered = false ∧ limit < d

@[legal_model] def outletGeneralModel : LegalModel (Bool → Nat → Nat → Prop) :=
  ⟨{ source := art43p1
     methods := [.literal]
     conclusion := "逾期未作出仲裁裁决（尚未裁决且经过日数超过当期四十五日或经批准延期后的 45 + k 日上限）时，满足第 43 条逾期起诉的时点与未裁决要件。"
     scopeNote := "仅核对「尚未作出裁决」与「越过当期上限」两项要件；若在限期内已作出裁决，不得再以逾期未裁决为由起诉，其他起诉受理条件留待外部核定。"
     externalFacts := ["仲裁庭是否尚未作出仲裁裁决（已裁决时本出口关闭）。", "当期上限（四十五日或经批准延期后的 45 + k 日，k ≤ 15）。", "自受理仲裁申请之日起经过的日数。"] },
   outletAtGeneralLimit⟩

/-- 按三十日上限核对逾期起诉出口：须同时满足「尚未作出仲裁裁决」与「经过日数超过三十日」。 -/
@[legal_model] def outletAtOccupationalLimit (awardRendered : Bool) (d : Nat) : Prop :=
  awardRendered = false ∧ awardMaxOccupational < d

@[legal_model] def outletOccupationalModel : LegalModel (Bool → Nat → Prop) :=
  ⟨{ source := art43p1
     methods := [.literal, .systematic]
     supporting := [⟨art49p1, .relatedProvision,
       "第 49 条第 1 款将职业病诊断、鉴定中确认职业史等争议的裁决上限规定为三十日。"⟩]
     conclusion := "若将第 43 条「逾期未作出仲裁裁决」的期限基准锚定为第 49 条的三十日，则在尚未裁决且超过三十日时满足该出口时点要件。"
     scopeNote := "只说明该读法下的条件式时点比较，不主张其优于以四十五日为基准的读法；已作出裁决时不触发本出口。"
     externalFacts := ["仲裁庭是否尚未作出仲裁裁决（已裁决时本出口关闭）。", "自受理仲裁申请之日起经过的日数。"] },
   outletAtOccupationalLimit⟩

/-- 已作出仲裁裁决时，无论经过多少日，均不满足「逾期未作出仲裁裁决」的起诉出口。 -/
theorem outlet_requires_no_award (limit d : Nat) :
    ¬ outletAtGeneralLimit true limit d ∧ ¬ outletAtOccupationalLimit true d := by
  unfold outletAtGeneralLimit outletAtOccupationalLimit
  simp

/-- 尚未作出裁决且无延期时，两种上限基准在第 31 至 45 日给出相反判断，第 46 日起两者均为真。 -/
theorem outlet_readings_disagree (d : Nat) :
    ((outletAtOccupationalLimit false d ∧ ¬ outletAtGeneralLimit false awardMaxGeneralPlain d) ↔
      (31 ≤ d ∧ d ≤ 45)) ∧
    ((outletAtOccupationalLimit false d ∧ outletAtGeneralLimit false awardMaxGeneralPlain d) ↔
      46 ≤ d) := by
  simp only [outletAtOccupationalLimit, outletAtGeneralLimit, awardMaxOccupational,
    awardMaxGeneralPlain, true_and]
  omega

/-! ## 三、双方起诉窗口的起算点与条件式区间比较 -/

/-- 第 49 条第 4 款：用人单位起诉窗口简化模型，自程序结束日偏移 `[e, e + 15]`。 -/
@[legal_model] def employerWindowOpen (procedureEndDay filingDay : Nat) : Prop :=
  procedureEndDay ≤ filingDay ∧ filingDay ≤ procedureEndDay + 15

@[legal_model] def employerWindowModel : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := ⟨⟨.registered "cn_06_015", "2018-12-29", ArticleId.ordinary 49, "4"⟩,
       "用人单位对仲裁裁决不服的，可以在职业病诊断、鉴定程序结束之日起十五日内依法向人民法院提起诉讼；诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。"⟩
     methods := [.literal]
     conclusion := "用人单位对仲裁裁决不服的，应在职业病诊断、鉴定程序结束之日起十五日内起诉。"
     scopeNote := "只核对以程序结束日为起算锚点的十五日偏移区间；程序何时结束、是否以裁决已作出为前提以及民诉法第 85 条始日不计与休假日顺延均由外部核定。"
     externalFacts := ["仲裁裁决是否已作出且用人单位对其不服。", "职业病诊断、鉴定程序结束日。", "拟起诉日。"] },
   employerWindowOpen⟩

/-- 第 49 条第 3 款与第 50 条：劳动者对非第 47 条终局裁决不服时，自收到裁决书日偏移 `[s, s + 15]`。 -/
@[legal_model] def workerWindowOpen (receiptDay filingDay : Nat) : Prop :=
  receiptDay ≤ filingDay ∧ filingDay ≤ receiptDay + 15

@[legal_model] def workerWindowModel : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := ⟨⟨.registered "cn_09_007", "2008-05-01", ArticleId.ordinary 50, "1"⟩,
       "当事人对本法第四十七条规定以外的其他劳动争议案件的仲裁裁决不服的，可以自收到仲裁裁决书之日起十五日内向人民法院提起诉讼；期满不起诉的，裁决书发生法律效力。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.registered "cn_06_015", "2018-12-29", ArticleId.ordinary 49, "3"⟩,
       "劳动者对仲裁裁决不服的，可以依法向人民法院提起诉讼。"⟩, .relatedProvision,
       "第 49 条第 3 款以「依法」转致一般劳动争议仲裁法的起诉期限规定。"⟩]
     conclusion := "劳动者对非第 47 条终局裁决不服的，自收到仲裁裁决书之日起十五日内向人民法院提起诉讼。"
     scopeNote := "限定于《劳动争议调解仲裁法》第 47 条规定以外的非终局裁决情形，只核对起算锚点与十五日偏移区间；民诉法第 85 条始日不计与休假日顺延、以及「依法」是否另指其他规定均由外部核定。"
     externalFacts := ["是否属于第 47 条规定以外的劳动争议仲裁裁决。", "劳动者收到仲裁裁决书的日期。", "拟起诉日。"] },
   workerWindowOpen⟩

/-- 用人单位窗口开启的全称充要条件（覆盖区间内全部整数日，包括内部日期）。 -/
theorem employer_window_open_iff (e d : Nat) :
    employerWindowOpen e d ↔ (e ≤ d ∧ d ≤ e + 15) := by
  rfl

/-- 用人单位窗口关闭的全称充要条件：早于起算日，或晚于起算日起第十五日。 -/
theorem employer_window_closed_iff (e d : Nat) :
    ¬ employerWindowOpen e d ↔ (d < e ∨ e + 15 < d) := by
  unfold employerWindowOpen
  omega

/-- 劳动者窗口开启的全称充要条件（覆盖起算日至起算日加 15 日内的任意拟起诉日，含中间日如 `s + 7`）。 -/
theorem worker_window_open_iff (s d : Nat) :
    workerWindowOpen s d ↔ (s ≤ d ∧ d ≤ s + 15) := by
  rfl

/-- 劳动者窗口关闭的全称充要条件：早于收件日，或晚于收件日加 15 日。 -/
theorem worker_window_closed_iff (s d : Nat) :
    ¬ workerWindowOpen s d ↔ (d < s ∨ s + 15 < d) := by
  unfold workerWindowOpen
  omega

/-- 条件算术：若假定程序结束日 `e` 早于裁决送达日 `s` 且相隔超过十五日（`e + 15 < s`），则 `s` 日已落出用人单位窗口。
本定理不主张该时序在现行实务中必然发生。 -/
theorem employer_window_closed_at_service (e s : Nat) (h : e + 15 < s) :
    ¬ employerWindowOpen e s := by
  rw [employer_window_closed_iff]
  omega

/-- 条件算术：在假设前提 `e + 15 < s` 下，劳动者窗口在 `s` 日开启且与用人单位窗口无交集。
本定理仅刻画区间算术，不证明实务中必然出现 `e + 15 < s` 的时序。 -/
theorem windows_disjoint_at_service (e s : Nat) (h : e + 15 < s) :
    workerWindowOpen s s ∧ ¬ employerWindowOpen e s ∧
    ∀ d, workerWindowOpen s d → ¬ employerWindowOpen e d := by
  have hw : workerWindowOpen s s := by
    unfold workerWindowOpen
    omega
  refine ⟨hw, employer_window_closed_at_service e s h, ?_⟩
  intro d hd
  unfold workerWindowOpen at hd
  rw [employer_window_closed_iff]
  omega

/-- 算术赋值对照：取 `e = 0, s = 16` 时两窗口端点与内部日（如第 23 日）分离；取 `e = 0, s = 15` 时在第 15 日交叠。
仅为整数赋值算例，不代表已核实个案或实务必然时序。 -/
theorem window_spacing_witness :
    employerWindowOpen 0 0 ∧ employerWindowOpen 0 15 ∧ ¬ employerWindowOpen 0 16 ∧
    workerWindowOpen 16 16 ∧ workerWindowOpen 16 23 ∧ workerWindowOpen 16 31 ∧
    ¬ workerWindowOpen 16 32 ∧
    (employerWindowOpen 0 15 ∧ workerWindowOpen 15 15) := by
  unfold employerWindowOpen workerWindowOpen
  omega

/-- 窗口整体平移不变性：起算日与拟起诉日同时后移 k 日，窗口状态不变。 -/
theorem employer_window_shifts (e d k : Nat) :
    (employerWindowOpen (e + k) (d + k) ↔ employerWindowOpen e d) := by
  unfold employerWindowOpen
  omega

/-! ## 四、第 49 条逐款规范对照（NormVerify 完整条文绑定） -/

@[legal_model, legal_non_action] inductive Art49NormClause where
  | art49p1ApplyArbitration
  | art49p1AcceptAndAward30d
  | art49p2PartyBurdenOfProof
  | art49p2TribunalRequireEmployerEvidence
  | art49p2EmployerAdverseConsequence
  | art49p3WorkerSue
  | art49p4EmployerSue15d
  | art49p4TreatmentCostDuringSuit
  deriving DecidableEq, Repr

@[legal_model] def art49p1FullNorm : LegalModel (List Art49NormClause) :=
  art49p1.literalModel
    "职业病诊断、鉴定过程中就劳动关系、工种、工作岗位或者在岗时间有争议的，可申请劳动仲裁，仲裁委应当受理并在三十日内作出裁决。"
    "限第 49 条第 1 款两项完整分句的逐条规范对照。"
    [.art49p1ApplyArbitration, .art49p1AcceptAndAward30d]

@[legal_model] def art49p1FullNormMap : LegalModel.EnumerationMapping art49p1FullNorm :=
  art49p1FullNorm.mapAtoms
    [("职业病诊断、鉴定过程中，在确认劳动者职业史、职业病危害接触史时，当事人对劳动关系、工种、工作岗位或者在岗时间有争议的，可以向当地的劳动人事争议仲裁委员会申请仲裁；",
      .art49p1ApplyArbitration),
     ("接到申请的劳动人事争议仲裁委员会应当受理，并在三十日内作出裁决。",
      .art49p1AcceptAndAward30d)]

@[legal_model] def art49p1ApplyNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "1"⟩,
    "可以向当地的劳动人事争议仲裁委员会申请仲裁"⟩
    "职业病诊断、鉴定过程中确认职业史等有争议的，当事人可向当地劳动人事争议仲裁委员会申请仲裁。"
    "限第 49 条第 1 款申请仲裁权限规范对照。"
    [.art49p1ApplyArbitration]

@[legal_model] def art49p1ApplyNormMap : LegalModel.EnumerationMapping art49p1ApplyNorm :=
  art49p1ApplyNorm.mapSingleExplicit
    "可以向当地的劳动人事争议仲裁委员会申请仲裁"
    [.art49p1ApplyArbitration]

@[norm_projection] def art49p1ApplyNormProjection :
    LegalModel.EnumerationProjection art49p1ApplyNorm :=
  art49p1ApplyNormMap.statement .permission "当事人"
    (decode := art49p1ApplyNormMap.decodeExact
      "向当地的劳动人事争议仲裁委员会申请仲裁"
      "可以向当地的劳动人事争议仲裁委员会申请仲裁")
    (prerequisites := ["在确认劳动者职业史、职业病危害接触史时", "对劳动关系、工种、工作岗位或者在岗时间有争议"])

@[legal_model] def art49p1AwardNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "1"⟩,
    "接到申请的劳动人事争议仲裁委员会应当受理，并在三十日内作出裁决。"⟩
    "接到申请的劳动人事争议仲裁委员会应当受理并在三十日内作出裁决。"
    "限第 49 条第 1 款三十日裁决义务规范对照。"
    [.art49p1AcceptAndAward30d]

@[legal_model] def art49p1AwardNormMap : LegalModel.EnumerationMapping art49p1AwardNorm :=
  art49p1AwardNorm.mapSingleExplicit
    "接到申请的劳动人事争议仲裁委员会应当受理，并在三十日内作出裁决。"
    [.art49p1AcceptAndAward30d]

@[norm_projection] def art49p1AwardNormProjection :
    LegalModel.EnumerationProjection art49p1AwardNorm :=
  art49p1AwardNormMap.statement .duty "劳动人事争议仲裁委员会"
    (decode := art49p1AwardNormMap.decodeExact
      "受理申请并在三十日内作出裁决"
      "接到申请的劳动人事争议仲裁委员会应当受理，并在三十日内作出裁决。")
    (prerequisites := ["接到申请"])
    (proceduralTiming := some "三十日内")

@[legal_model] def art49p2FullNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "2"⟩,
    "当事人在仲裁过程中对自己提出的主张，有责任提供证据。劳动者无法提供由用人单位掌握管理的与仲裁主张有关的证据的，仲裁庭应当要求用人单位在指定期限内提供；用人单位在指定期限内不提供的，应当承担不利后果。"⟩
    "第 49 条第 2 款仲裁举证责任与用人单位逾期不提供证据的不利后果。"
    "限第 49 条第 2 款三项完整分句的逐条规范对照。"
    [.art49p2PartyBurdenOfProof, .art49p2TribunalRequireEmployerEvidence,
     .art49p2EmployerAdverseConsequence]

@[legal_model] def art49p2FullNormMap : LegalModel.EnumerationMapping art49p2FullNorm :=
  art49p2FullNorm.mapAtoms
    [("当事人在仲裁过程中对自己提出的主张，有责任提供证据。", .art49p2PartyBurdenOfProof),
     ("劳动者无法提供由用人单位掌握管理的与仲裁主张有关的证据的，仲裁庭应当要求用人单位在指定期限内提供；",
      .art49p2TribunalRequireEmployerEvidence),
     ("用人单位在指定期限内不提供的，应当承担不利后果。", .art49p2EmployerAdverseConsequence)]

@[legal_model] def art49p2BurdenNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "2"⟩,
    "当事人在仲裁过程中对自己提出的主张，有责任提供证据。"⟩
    "当事人在仲裁过程中对自己提出的主张有责任提供证据。"
    "限第 49 条第 2 款当事人举证责任规范对照。"
    [.art49p2PartyBurdenOfProof]

@[legal_model] def art49p2BurdenNormMap : LegalModel.EnumerationMapping art49p2BurdenNorm :=
  art49p2BurdenNorm.mapSingleExplicit
    "当事人在仲裁过程中对自己提出的主张，有责任提供证据。"
    [.art49p2PartyBurdenOfProof]

@[norm_projection] def art49p2BurdenNormProjection :
    LegalModel.EnumerationProjection art49p2BurdenNorm :=
  art49p2BurdenNormMap.statement .duty "当事人"
    (decode := art49p2BurdenNormMap.decodeExact
      "对自己提出的主张提供证据"
      "当事人在仲裁过程中对自己提出的主张，有责任提供证据。")
    (prerequisites := ["在仲裁过程中"])

@[legal_model] def art49p2OrderEvidenceNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "2"⟩,
    "仲裁庭应当要求用人单位在指定期限内提供"⟩
    "劳动者无法提供由用人单位掌握管理的证据时，仲裁庭应当要求用人单位在指定期限内提供。"
    "限第 49 条第 2 款仲裁庭责令用人单位举证规范对照。"
    [.art49p2TribunalRequireEmployerEvidence]

@[legal_model] def art49p2OrderEvidenceNormMap :
    LegalModel.EnumerationMapping art49p2OrderEvidenceNorm :=
  art49p2OrderEvidenceNorm.mapSingleExplicit
    "仲裁庭应当要求用人单位在指定期限内提供"
    [.art49p2TribunalRequireEmployerEvidence]

@[norm_projection] def art49p2OrderEvidenceNormProjection :
    LegalModel.EnumerationProjection art49p2OrderEvidenceNorm :=
  art49p2OrderEvidenceNormMap.statement .duty "仲裁庭"
    (decode := art49p2OrderEvidenceNormMap.decodeExact
      "要求用人单位在指定期限内提供证据"
      "仲裁庭应当要求用人单位在指定期限内提供")
    (prerequisites := ["劳动者无法提供由用人单位掌握管理的与仲裁主张有关的证据"])
    (proceduralTiming := some "指定期限内")

@[legal_model] def art49p2AdverseNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "2"⟩,
    "用人单位在指定期限内不提供的，应当承担不利后果。"⟩
    "用人单位在指定期限内不提供证据的，应当承担不利后果。"
    "限第 49 条第 2 款举证不能不利后果规范对照。"
    [.art49p2EmployerAdverseConsequence]

@[legal_model] def art49p2AdverseNormMap : LegalModel.EnumerationMapping art49p2AdverseNorm :=
  art49p2AdverseNorm.mapSingleExplicit
    "用人单位在指定期限内不提供的，应当承担不利后果。"
    [.art49p2EmployerAdverseConsequence]

@[norm_projection] def art49p2AdverseNormProjection :
    LegalModel.EnumerationProjection art49p2AdverseNorm :=
  art49p2AdverseNormMap.statement .penalty "用人单位"
    (decode := art49p2AdverseNormMap.decodeExact
      "承担不利后果"
      "用人单位在指定期限内不提供的，应当承担不利后果。")
    (prerequisites := ["在指定期限内不提供证据"])

@[legal_model] def art49p3Norm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "3"⟩,
    "劳动者对仲裁裁决不服的，可以依法向人民法院提起诉讼。"⟩
    "劳动者对仲裁裁决不服的，可以依法向人民法院提起诉讼。"
    "限第 49 条第 3 款劳动者起诉权规范对照。"
    [.art49p3WorkerSue]

@[legal_model] def art49p3NormMap : LegalModel.EnumerationMapping art49p3Norm :=
  art49p3Norm.mapSingleExplicit
    "劳动者对仲裁裁决不服的，可以依法向人民法院提起诉讼。"
    [.art49p3WorkerSue]

@[norm_projection] def art49p3NormProjection : LegalModel.EnumerationProjection art49p3Norm :=
  art49p3NormMap.statement .permission "劳动者"
    (decode := art49p3NormMap.decodeExact
      "依法向人民法院提起诉讼"
      "劳动者对仲裁裁决不服的，可以依法向人民法院提起诉讼。")
    (prerequisites := ["对仲裁裁决不服"])

@[legal_model] def art49p4FullNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "4"⟩,
    "用人单位对仲裁裁决不服的，可以在职业病诊断、鉴定程序结束之日起十五日内依法向人民法院提起诉讼；诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。"⟩
    "用人单位对裁决不服的起诉期限及诉讼期间劳动者治疗费用支付途径。"
    "限第 49 条第 4 款两项完整分句的逐条规范对照。"
    [.art49p4EmployerSue15d, .art49p4TreatmentCostDuringSuit]

@[legal_model] def art49p4FullNormMap : LegalModel.EnumerationMapping art49p4FullNorm :=
  art49p4FullNorm.mapAtoms
    [("用人单位对仲裁裁决不服的，可以在职业病诊断、鉴定程序结束之日起十五日内依法向人民法院提起诉讼；",
      .art49p4EmployerSue15d),
     ("诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。",
      .art49p4TreatmentCostDuringSuit)]

@[legal_model] def art49p4SueNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "4"⟩,
    "用人单位对仲裁裁决不服的，可以在职业病诊断、鉴定程序结束之日起十五日内依法向人民法院提起诉讼"⟩
    "用人单位对仲裁裁决不服的，可在职业病诊断、鉴定程序结束之日起十五日内起诉。"
    "限第 49 条第 4 款用人单位起诉期限规范对照。"
    [.art49p4EmployerSue15d]

@[legal_model] def art49p4SueNormMap : LegalModel.EnumerationMapping art49p4SueNorm :=
  art49p4SueNorm.mapSingleExplicit
    "用人单位对仲裁裁决不服的，可以在职业病诊断、鉴定程序结束之日起十五日内依法向人民法院提起诉讼"
    [.art49p4EmployerSue15d]

@[norm_projection] def art49p4SueNormProjection :
    LegalModel.EnumerationProjection art49p4SueNorm :=
  art49p4SueNormMap.statement .permission "用人单位"
    (decode := art49p4SueNormMap.decodeExact
      "依法向人民法院提起诉讼"
      "用人单位对仲裁裁决不服的，可以在职业病诊断、鉴定程序结束之日起十五日内依法向人民法院提起诉讼")
    (prerequisites := ["对仲裁裁决不服"])
    (proceduralTiming := some "职业病诊断、鉴定程序结束之日起十五日内")

@[legal_model] def art49p4CostNorm : LegalModel (List Art49NormClause) :=
  LegalModel.literal ⟨⟨.registered "cn_06_015", "2018-12-29", 49, "4"⟩,
    "诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。"⟩
    "诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。"
    "限第 49 条第 4 款诉讼期间治疗费用支付规范对照。"
    [.art49p4TreatmentCostDuringSuit]

@[legal_model] def art49p4CostNormMap : LegalModel.EnumerationMapping art49p4CostNorm :=
  art49p4CostNorm.mapSingleExplicit
    "诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。"
    [.art49p4TreatmentCostDuringSuit]

@[norm_projection] def art49p4CostNormProjection :
    LegalModel.EnumerationProjection art49p4CostNorm :=
  art49p4CostNormMap.statement .procedure "用人单位"
    (decode := art49p4CostNormMap.decodeExact
      "劳动者的治疗费用按照职业病待遇规定的途径支付"
      "诉讼期间，劳动者的治疗费用按照职业病待遇规定的途径支付。")
    (prerequisites := ["诉讼期间"])

end CnLaw.Semantics.OccupationalDiseaseProcedure
