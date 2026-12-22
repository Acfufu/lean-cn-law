import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.ActionVocabulary

/-! Patent Law (2020 amendment), Arts. 52 and 60–63. Inputs describe one
implementation dispute or one compulsory licence. All roles are case-specific. -/
namespace CnLaw.Semantics.PatentLicenseDisputes

open CnLaw CnLaw.TimePeriod

@[legal_model, legal_non_action] inductive Talks where
  | unwilling | ongoing | failed | settled
  deriving DecidableEq

@[legal_model, legal_action] inductive Remedy where
  | mediation | suit
  deriving DecidableEq

/-- Art. 52. Both alternatives concern an open licence implementation dispute. -/
@[legal_model] def openRoute (implementationDispute : Bool) (talks : Talks) (_route : Remedy) : Bool :=
  implementationDispute && (talks == .unwilling || talks == .failed)

theorem openRoute_iff (d : Bool) (t : Talks) (r : Remedy) :
    openRoute d t r = true ↔ d = true ∧ (t = .unwilling ∨ t = .failed) := by
  simp [openRoute]

theorem directSuit_and_mediation (d : Bool) (t : Talks) :
    (openRoute d t .suit = true ∧ openRoute d t .mediation = true) ↔
      d = true ∧ (t = .unwilling ∨ t = .failed) := by
  simp [openRoute_iff]

/-- Art. 60(2). Duty to decide termination after review, not automatic expiry. -/
@[legal_model] def terminationDue (groundGone noRecurrence ownerRequested reviewed : Bool) : Bool :=
  groundGone && noRecurrence && ownerRequested && reviewed

theorem terminationDue_iff (g n p r : Bool) :
    terminationDue g n p r = true ↔
      g = true ∧ n = true ∧ p = true ∧ r = true := by
  simp [terminationDue, and_assoc]

@[legal_model, legal_non_action] inductive Power where
  | implement | exclusive | sublicense
  deriving DecidableEq

/-- Arts. 60–61. Scope and time are those specified on the grounds of the grant. -/
@[legal_model] def conferred (inScope inTime terminated : Bool) (power : Power) : Bool :=
  inScope && inTime && !terminated && power == .implement

theorem conferred_iff (s t ended : Bool) (p : Power) :
    conferred s t ended p = true ↔
      p = .implement ∧ s = true ∧ t = true ∧ ended = false := by
  simp [conferred, and_assoc, and_comm]

theorem limits (s t ended : Bool) :
    conferred s t ended .exclusive = false ∧
    conferred s t ended .sublicense = false := by
  simp [conferred]

/-- Art. 62. Classification of the applicable fee treatment is supplied externally. -/
@[legal_model, legal_non_action] inductive FeeBasis where
  | treatyTreatment | reasonablePayment
  deriving DecidableEq

@[legal_model, legal_non_action] inductive AmountTalks where
  | pending | agreed | cannotAgree
  deriving DecidableEq

@[legal_model, legal_non_action] inductive FeeRoute where
  | treaty | negotiate | agreement | adjudication
  deriving DecidableEq

@[legal_model] def feeRoute : FeeBasis → AmountTalks → FeeRoute
  | .treatyTreatment, _ => .treaty
  | .reasonablePayment, .pending => .negotiate
  | .reasonablePayment, .agreed => .agreement
  | .reasonablePayment, .cannotAgree => .adjudication

theorem feeRoute_cases (b : FeeBasis) (t : AmountTalks) :
    (feeRoute b t = .treaty ↔ b = .treatyTreatment) ∧
    (feeRoute b t = .negotiate ↔ b = .reasonablePayment ∧ t = .pending) ∧
    (feeRoute b t = .agreement ↔ b = .reasonablePayment ∧ t = .agreed) ∧
    (feeRoute b t = .adjudication ↔ b = .reasonablePayment ∧ t = .cannotAgree) := by
  cases b <;> cases t <;> decide

@[legal_model, legal_non_action] inductive Party where
  | owner | compulsoryLicensee | other
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Act where
  | licenceDecision | feeRuling
  deriving DecidableEq

/-- Art. 63 only. The challenged act must actually exist. -/
@[legal_model] def listed (party : Party) (act : Act) : Bool :=
  party == .owner || (party == .compulsoryLicensee && act == .feeRuling)

theorem listed_iff (p : Party) (a : Act) :
    listed p a = true ↔
      p = .owner ∨ (p = .compulsoryLicensee ∧ a = .feeRuling) := by
  simp [listed]

/-- Receipt by this party. No inference of receipt from registration or publication. -/
@[legal_model] structure Receipts where
  decision : Option Ymd
  ruling : Option Ymd

@[legal_model] def receipt (dates : Receipts) : Act → Option Ymd
  | .licenceDecision => dates.decision
  | .feeRuling => dates.ruling

/-- Day-level screen. Excluding the receipt day from counting does not bar
filing after receipt on that day. Calendar supplied by the caller. -/
@[legal_model] def window (calendar : DaySchedule) (start filed : Ymd) : TimeOutcome Bool :=
  (computePeriodEnd start (.months 3) .excludeStartDay .rolloverToNextWorkday calendar).bind
    fun last => if filed.valid then .determined (start.le filed && filed.le last)
                else .unknown .invalidDate

/-- With a known deadline and valid filing date, both outcomes are definite. -/
theorem window_determined (c : DaySchedule) (s f last : Ymd)
    (h : computePeriodEnd s (.months 3) .excludeStartDay .rolloverToNextWorkday c =
      .determined last) (hf : f.valid = true) :
    window c s f = .determined (s.le f && f.le last) := by
  simp [window, h, TimeOutcome.bind, hf]

theorem window_iff (c : DaySchedule) (s f last : Ymd)
    (h : computePeriodEnd s (.months 3) .excludeStartDay .rolloverToNextWorkday c =
      .determined last) :
    window c s f = .determined true ↔
      f.valid = true ∧ s.le f = true ∧ f.le last = true := by
  simp [window, h, TimeOutcome.bind]
  split <;> simp_all

theorem unresolved_calendar (c : DaySchedule) (s f : Ymd) (r : TimeUnknownReason)
    (h : computePeriodEnd s (.months 3) .excludeStartDay .rolloverToNextWorkday c =
      .unknown r) : window c s f = .unknown r := by
  simp [window, h, TimeOutcome.bind]

/-- None means no verified receipt for the relevant act. -/
@[legal_model] def challenge (p : Party) (a : Act) (dissatisfied : Bool) (dates : Receipts)
    (calendar : DaySchedule) (filed : Ymd) : Option (TimeOutcome Bool) :=
  if listed p a && dissatisfied then
    (receipt dates a).map (fun s => window calendar s filed)
  else some (.determined false)

theorem challenge_iff (p : Party) (a : Act) (d : Bool) (ds : Receipts)
    (c : DaySchedule) (f : Ymd) :
    challenge p a d ds c f = some (.determined true) ↔
      (p = .owner ∨ (p = .compulsoryLicensee ∧ a = .feeRuling)) ∧ d = true ∧
      ∃ s, receipt ds a = some s ∧ window c s f = .determined true := by
  cases h : receipt ds a <;> simp [challenge, h, listed_iff]
  split <;> simp_all only [Option.some.injEq] <;> grind

theorem missing_notice_iff (p : Party) (a : Act) (d : Bool) (ds : Receipts)
    (c : DaySchedule) (f : Ymd) :
    challenge p a d ds c f = none ↔
      listed p a = true ∧ d = true ∧ receipt ds a = none := by
  cases h : receipt ds a <;> simp [challenge, h]
  split <;> simp

theorem separate_receipts (x y : Option Ymd) :
    receipt ⟨x, y⟩ .licenceDecision = x ∧ receipt ⟨x, y⟩ .feeRuling = y := by
  exact ⟨rfl, rfl⟩

theorem invalid_filing (c : DaySchedule) (s f last : Ymd)
    (h : computePeriodEnd s (.months 3) .excludeStartDay .rolloverToNextWorkday c =
      .determined last) (hf : f.valid = false) :
    window c s f = .unknown .invalidDate := by
  simp [window, h, TimeOutcome.bind, hf]

theorem challenge_negative_iff (p : Party) (a : Act) (d : Bool) (ds : Receipts)
    (c : DaySchedule) (f : Ymd) :
    challenge p a d ds c f = some (.determined false) ↔
      listed p a = false ∨ d = false ∨
      ∃ s, receipt ds a = some s ∧ window c s f = .determined false := by
  cases h : receipt ds a <;> cases hp : listed p a <;> cases d <;> simp [challenge, hp, h]

theorem challenge_unknown_iff (p : Party) (a : Act) (d : Bool) (ds : Receipts)
    (c : DaySchedule) (f : Ymd) (r : TimeUnknownReason) :
    challenge p a d ds c f = some (.unknown r) ↔
      listed p a = true ∧ d = true ∧
      ∃ s, receipt ds a = some s ∧ window c s f = .unknown r := by
  cases h : receipt ds a <;> cases hp : listed p a <;> cases d <;> simp [challenge, hp, h]

/-- Synthetic schedules isolate calendar arithmetic from actual holiday findings. -/
theorem calendar_edges :
    window (fun _ => .workday) ⟨2023,11,30⟩ ⟨2024,2,29⟩ = .determined true ∧
    window (fun _ => .workday) ⟨2023,11,30⟩ ⟨2024,3,1⟩ = .determined false ∧
    window (fun d => if d.month = 2 then .statutoryHoliday else .workday)
      ⟨2023,11,30⟩ ⟨2024,3,1⟩ = .determined true ∧
    window (fun _ => .unknown) ⟨2023,11,30⟩ ⟨2024,3,1⟩ = .unknown .missingHolidayData ∧
    window (fun _ => .workday) ⟨2023,11,30⟩ ⟨2023,11,29⟩ = .determined false ∧
    window (fun _ => .workday) ⟨2023,11,30⟩ ⟨2024,2,30⟩ = .unknown .invalidDate := by
  decide

/-- Filing one day late in the same month is a definite negative. -/
theorem same_month_deadline :
    let ds : Receipts := ⟨some ⟨2024,1,15⟩, none⟩
    let check := challenge .owner .licenceDecision true ds (fun _ => .workday)
    check ⟨2024,1,15⟩ = some (.determined true) ∧
    check ⟨2024,4,15⟩ = some (.determined true) ∧
    check ⟨2024,4,16⟩ = some (.determined false) := by
  decide

/-- The later ruling does not restart the owner's period for the decision. -/
theorem independent_notices :
    let ds : Receipts := ⟨some ⟨2024,1,31⟩, some ⟨2024,3,15⟩⟩
    let c : DaySchedule := fun _ => .workday
    let f : Ymd := ⟨2024,5,6⟩
    challenge .owner .licenceDecision true ds c f = some (.determined false) ∧
    challenge .owner .feeRuling true ds c f = some (.determined true) ∧
    challenge .compulsoryLicensee .feeRuling true ds c f = some (.determined true) ∧
    challenge .compulsoryLicensee .licenceDecision true ds c ⟨2024,2,1⟩ =
      some (.determined false) ∧
    challenge .owner .feeRuling true { ds with ruling := none } c f = none := by
  decide

theorem procedure_edges :
    openRoute true .unwilling .suit = true ∧ openRoute true .ongoing .suit = false ∧
    openRoute true .failed .mediation = true ∧ openRoute false .failed .suit = false ∧
    terminationDue true true true false = false ∧ terminationDue true true true true = true ∧
    conferred true true false .implement = true ∧ conferred true true true .implement = false ∧
    feeRoute .treatyTreatment .cannotAgree = .treaty ∧
    feeRoute .reasonablePayment .cannotAgree = .adjudication := by
  decide

/-! 《中华人民共和国专利法》2020年修正本，2021年6月1日起施行。
https://www.cnipa.gov.cn/art/2020/11/23/art_97_155167.html
下列绑定只解释同一争议或同一许可中的规则，不推断个案适用版本。 -/

@[legal_source] def art52 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_003", "2021-06-01", .ordinary 52, "1"⟩
  quotation := "当事人就实施开放许可发生纠纷的，由当事人协商解决；不愿协商或者协商不成的，可以请求国务院专利行政部门进行调解，也可以向人民法院起诉。"

@[legal_source] def art60 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_003", "2021-06-01", .ordinary 60, "2"⟩
  quotation := "给予实施强制许可的决定，应当根据强制许可的理由规定实施的范围和时间。强制许可的理由消除并不再发生时，国务院专利行政部门应当根据专利权人的请求，经审查后作出终止实施强制许可的决定。"

@[legal_source] def art61 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_003", "2021-06-01", .ordinary 61, "1"⟩
  quotation := "取得实施强制许可的单位或者个人不享有独占的实施权，并且无权允许他人实施。"

@[legal_source] def art62 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_003", "2021-06-01", .ordinary 62, "1"⟩
  quotation := "取得实施强制许可的单位或者个人应当付给专利权人合理的使用费，或者依照中华人民共和国参加的有关国际条约的规定处理使用费问题。付给使用费的，其数额由双方协商；双方不能达成协议的，由国务院专利行政部门裁决。"

@[legal_source] def art63 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_003", "2021-06-01", .ordinary 63, "1"⟩
  quotation := "专利权人对国务院专利行政部门关于实施强制许可的决定不服的，专利权人和取得实施强制许可的单位或者个人对国务院专利行政部门关于实施强制许可的使用费的裁决不服的，可以自收到通知之日起三个月内向人民法院起诉。"

attribute [legal_auxiliary "尚在协商，用于排除把进行中误判为协商不成"] Talks.ongoing
attribute [legal_auxiliary "已经解决的对照状态，不属于两项救济触发事由"] Talks.settled

@[legal_model] def talkStates : LegalModel (List Talks) :=
  ⟨{ source := art52
     methods := [.literal]
     conclusion := "不愿协商与协商不成均可进入救济程序。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.unwilling, .failed]⟩

@[legal_model] def talkStatesMapping : LegalModel.EnumerationMapping talkStates where
  entries := [("不愿协商", [.unwilling]),
    ("协商不成", [.failed])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def remedies : LegalModel (List Remedy) :=
  ⟨{ source := art52
     methods := [.literal]
     conclusion := "调解请求和起诉是可选途径。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.mediation, .suit]⟩

@[legal_model] def remediesMapping : LegalModel.EnumerationMapping remedies where
  entries := [("请求国务院专利行政部门进行调解", [.mediation]),
    ("向人民法院起诉", [.suit])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def remedyActions : LegalModel (Remedy → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := art52
     methods := [.literal]
     conclusion := "请求调解保留请求与调解两个成分，起诉对应向法院提交诉求。"
     scopeNote := "file 仅指提起诉讼，不推断法院受理。" },
   fun r => match r with
     | .mediation => [.request, .mediate]
     | .suit => [.file]⟩

@[legal_model] def powers : LegalModel (List Power) :=
  ⟨{ source := art61
     methods := [.literal]
     conclusion := "区分实施权本身、独占性与许可他人实施的权限。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.implement, .exclusive, .sublicense]⟩

@[legal_model] def powersMapping : LegalModel.EnumerationMapping powers where
  entries := [("实施权", [.implement]),
    ("独占的实施权", [.exclusive]),
    ("允许他人实施", [.sublicense])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def feeBases : LegalModel (List FeeBasis) :=
  ⟨{ source := art62
     methods := [.literal]
     conclusion := "合理使用费与条约处理分列。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.reasonablePayment, .treatyTreatment]⟩

@[legal_model] def feeBasesMapping : LegalModel.EnumerationMapping feeBases where
  entries := [("合理的使用费", [.reasonablePayment]),
    ("有关国际条约", [.treatyTreatment])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

attribute [legal_auxiliary "尚无协商结果，不可当作不能达成协议"] AmountTalks.pending
attribute [legal_auxiliary "不能达成协议的反面对照，未触发行政裁决"] AmountTalks.agreed

@[legal_model] def amountStates : LegalModel (List AmountTalks) :=
  ⟨{ source := art62
     methods := [.literal]
     conclusion := "协商不能达成协议才触发裁决。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.cannotAgree]⟩

@[legal_model] def amountStatesMapping : LegalModel.EnumerationMapping amountStates where
  entries := [("双方不能达成协议", [.cannotAgree])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

attribute [legal_auxiliary "双方已达成协议的结果标记，非另列的法定处理途径"] FeeRoute.agreement

@[legal_model] def feeOutcomes : LegalModel (List FeeRoute) :=
  ⟨{ source := art62
     methods := [.literal]
     conclusion := "区分使用费处理依据和数额确定阶段。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.treaty, .negotiate, .adjudication]⟩

@[legal_model] def feeOutcomesMapping : LegalModel.EnumerationMapping feeOutcomes where
  entries := [("有关国际条约", [.treaty]),
    ("双方协商", [.negotiate]),
    ("国务院专利行政部门裁决", [.adjudication])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

attribute [legal_auxiliary "本条两类主体以外的输入，用于检验适用边界"] Party.other

@[legal_model] def parties : LegalModel (List Party) :=
  ⟨{ source := art63
     methods := [.literal]
     conclusion := "两类当事人均可针对使用费裁决起诉。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.owner, .compulsoryLicensee]⟩

@[legal_model] def partiesMapping : LegalModel.EnumerationMapping parties where
  entries := [("专利权人", [.owner]),
    ("取得实施强制许可的单位或者个人", [.compulsoryLicensee])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def objects : LegalModel (List Act) :=
  ⟨{ source := art63
     methods := [.literal]
     conclusion := "被诉对象分为强制许可决定和使用费裁决。"
     scopeNote := "仅列原文对应词项，具体条件与效果由规则判断。" },
   [.licenceDecision, .feeRuling]⟩

@[legal_model] def objectsMapping : LegalModel.EnumerationMapping objects where
  entries := [("关于实施强制许可的决定", [.licenceDecision]),
    ("关于实施强制许可的使用费的裁决", [.feeRuling])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def openRouteModel : LegalModel (Bool → Talks → Remedy → Bool) :=
  ⟨{ source := art52
     methods := [.literal]
     conclusion := "实施开放许可发生纠纷且不愿协商或协商不成时，两种途径均可选。"
     scopeNote := "不将调解设为起诉前提。" },
   openRoute⟩

@[legal_model] def terminationDueModel : LegalModel (Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := art60
     methods := [.literal]
     conclusion := "理由消除且不再发生，依专利权人请求经审查后应作终止决定。"
     scopeNote := "不推定自动终止。" },
   terminationDue⟩

@[legal_model] def conferredModel : LegalModel (Bool → Bool → Bool → Power → Bool) :=
  ⟨{ source := art61
     supporting := [⟨art60, .relatedProvision, "第六十条第二款按许可理由限定实施范围和时间。"⟩]
     methods := [.systematic]
     conclusion := "仅在许可范围和时间内且未终止时享有相应实施权，不含独占和再许可。"
     scopeNote := "只核该强制许可赋予的权能。" },
   conferred⟩

@[legal_model] def feeRouteModel : LegalModel (FeeBasis → AmountTalks → FeeRoute) :=
  ⟨{ source := art62
     methods := [.literal]
     conclusion := "条约路径单列，支付合理使用费的数额由双方协商，不能达成协议才由行政部门裁决。"
     scopeNote := "处理依据由外部核定，不推断已有裁决。" },
   feeRoute⟩

@[legal_model] def listedModel : LegalModel (Party → Act → Bool) :=
  ⟨{ source := art63
     methods := [.literal]
     conclusion := "专利权人对应两类行为，取得强制许可者仅对应使用费裁决。"
     scopeNote := "仅核本条列明的主体与对象。" },
   listed⟩

@[legal_model] def receiptModel : LegalModel (Receipts → Act → Option Ymd) :=
  ⟨{ source := art63
     methods := [.literal]
     conclusion := "按被诉对象选取本人收到相应通知之日。"
     scopeNote := "不以公告代替收件，缺证保留空值。" },
   receipt⟩

@[legal_model] def windowModel : LegalModel (DaySchedule → Ymd → Ymd → TimeOutcome Bool) :=
  ⟨{ source := art63
     methods := [.literal]
     conclusion := "按收到通知之日起三个月筛查。"
     scopeNote := "假设收件日不计入期间但收件后可当日起诉，按自然月对应日或月末及输入日历顺延，含末日。" },
   window⟩

@[legal_model] def challengeModel : LegalModel (Party → Act → Bool → Receipts → DaySchedule → Ymd → Option (TimeOutcome Bool)) :=
  ⟨{ source := art63
     methods := [.literal]
     conclusion := "列明主体不服相应行为时，分别按通知核验三个月起诉期限。"
     scopeNote := "假定行为已作出，缺收件日与期间无法计算分开保留。" },
   challenge⟩

end CnLaw.Semantics.PatentLicenseDisputes
