import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Procedural.StatutoryPeriods.Fiscal

/-!
# 环保税申报、缴款和提请复核的不同时间条件
《中华人民共和国环境保护税法》第16至20条，2025-10-28第二次修正。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193032/content.html
日序沿用 StatutoryPeriods，起点为零，顺延与特殊征管程序另核。
-/

namespace CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling
open CnLaw CnLaw.Organization CnLaw.Semantics.StatutoryPeriods

@[legal_source] def p161 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 16) "1"
    "纳税义务发生时间为纳税人排放应税污染物的当日。"

@[legal_source] def p171 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 17) "1"
    "纳税人应当向应税污染物排放地的税务机关申报缴纳环境保护税。"

@[legal_source] def p181 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 18) "1"
    "环境保护税按月计算，按季申报缴纳。不能按固定期限计算缴纳的，可以按次申报缴纳。"

@[legal_source] def p182 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 18) "2"
    "纳税人申报缴纳时，应当向税务机关报送所排放应税污染物的种类、数量，大气污染物、水污染物的浓度值，以及税务机关根据实际需要要求纳税人报送的其他纳税资料。"

@[legal_source] def p191 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 19) "1"
    "纳税人按季申报缴纳的，应当自季度终了之日起十五日内，向税务机关办理纳税申报并缴纳税款。纳税人按次申报缴纳的，应当自纳税义务发生之日起十五日内，向税务机关办理纳税申报并缴纳税款。"

@[legal_source] def p192 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 19) "2"
    "纳税人应当依法如实办理纳税申报，对申报的真实性和完整性承担责任。"

@[legal_source] def p201 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 20) "1"
    "税务机关应当将纳税人的纳税申报数据资料与生态环境主管部门交送的相关数据资料进行比对。"

@[legal_source] def p202 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 20) "2"
    "税务机关发现纳税人的纳税申报数据资料异常或者纳税人未按照规定期限办理纳税申报的，可以提请生态环境主管部门进行复核，生态环境主管部门应当自收到税务机关的数据资料之日起十五日内向税务机关出具复核意见。税务机关应当按照生态环境主管部门复核的数据资料调整纳税人的应纳税额。"

/-- 时点记录指首次有效办理。查无截至某日的记录须有完整核查支持。 -/
@[legal_auxiliary "跨申报、付款、意见共用的时间证据格式，构造子仅区分记录的可用性"]
inductive Record where
  | done (day : Nat)
  | absentThrough (day : Nat)
  | unknown
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Route where
  | quarterly
  | perEvent
  deriving DecidableEq

@[legal_model] structure Period where
  route : Route
  discharge : Option Nat
  quarterEnd : Option Nat
  cannotUseFixed : FactStatus

@[legal_model] def accrual : LegalModel (Option Nat → Option Nat) :=
  p161.literalModel "排放当日发生纳税义务，缺日不补为季末。"
    "仅限已查明应税排放，输入为排放日证据。" (fun d => d)

/-- 机关编码以排放地依法确定的主管机关为准。 -/
@[legal_model] def venue : LegalModel (Option Nat → Option Nat → Option Nat → FactStatus) :=
  p171.literalModel "分别对照申报、缴款机关与排放地税务机关。"
    "机关管辖及有效代办关系先由外部查明，编码不代表行政区划层级。"
    (fun target filing payment =>
      let check := fun actual => match target, actual with
        | some a, some b => FactStatus.ofBool (a == b)
        | _, _ => .undetermined
      (check filing).and (check payment))

theorem venue_iff (t f p : Option Nat) :
    venue.expected t f p = .established ↔ ∃ a, t = some a ∧ f = some a ∧ p = some a := by
  have yes (b : Bool) : FactStatus.ofBool b = .established ↔ b = true := by cases b <;> decide
  cases t <;> cases f <;> cases p <;>
    simp [venue, LawSource.SourceText.literalModel, LegalModel.literal,
      FactStatus.and_eq_established_iff, yes] <;> grind

@[legal_model] def anchor : LegalModel (Period → Option Nat) :=
  p181.literalModel "按季用季末。按次须先确认不能按固定期限计算缴纳，并已选按次。"
    "季度归属由外部核实。按次依据不足不改判按季，不推定是否已行使选择权。"
    (fun p => match p.route with
      | .quarterly => p.quarterEnd
      | .perEvent => if p.cannotUseFixed = .established then accrual.expected p.discharge else none)
    (supporting := [.related p161 "按次的发生日。", .related p191 "两类起算点。"])

theorem venue_evidence :
    venue.expected (some 7) (some 7) (some 7) = .established ∧
    venue.expected (some 7) none (some 7) = .undetermined ∧
    venue.expected (some 7) none (some 8) = .negated := by
  decide

theorem event_anchor_iff (d q : Option Nat) (c : FactStatus) (a : Nat) :
    anchor.expected ⟨.perEvent, d, q, c⟩ = some a ↔ c = .established ∧ d = some a := by
  cases c <;> simp [anchor, accrual, LawSource.SourceText.literalModel, LegalModel.literal]

@[legal_model] def regularity : LegalModel (Period → FactStatus → FactStatus) :=
  p181.literalModel "按季申缴核按月计算，按次核例外依据。"
    "核申缴方式与计算周期的配合，不将允许按次解释为强制按次。"
    (fun p monthly => match p.route with
      | .quarterly => monthly
      | .perEvent => p.cannotUseFixed)

theorem accrual_and_quarter (d q : Nat) (h : d < q) :
    accrual.expected (some d) = some d ∧
    accrual.expected (some d) ≠ anchor.expected ⟨.quarterly,some d,some q,.negated⟩ ∧
    anchor.expected ⟨.perEvent,none,some q,.established⟩ = none := by
  exact ⟨rfl, fun he => (Nat.ne_of_lt h) (Option.some.inj he), rfl⟩

theorem distinct_modes (d q : Option Nat) (m c : FactStatus) :
    regularity.expected ⟨.quarterly, d, q, c⟩ m = m ∧
    regularity.expected ⟨.perEvent, d, q, c⟩ m = c ∧
    anchor.expected ⟨.quarterly, d, q, c⟩ = q := by
  exact ⟨rfl, rfl, rfl⟩

@[legal_model] structure Packet where
  kinds : FactStatus
  quantities : FactStatus
  airOrWater : FactStatus
  concentrations : FactStatus
  extraRequested : FactStatus
  extras : FactStatus

@[legal_model] def documents : LegalModel (Packet → FactStatus) :=
  p182.literalModel "种类、数量必报。气水须报浓度，有实际需要且被要求的其他资料随报。"
    "逐项核向税务机关报送情况。未知是否适用时，已完整报送该项即可排除此缺口。"
    (fun x => FactStatus.all [x.kinds, x.quantities, x.airOrWater.not.or x.concentrations,
      x.extraRequested.not.or x.extras])

@[legal_model] def accuracy : LegalModel (Packet → FactStatus → FactStatus → FactStatus) :=
  p192.literalModel "纳税人对申报的真实、完整负责，报齐列举资料尚须核实内容。"
    "输入另核如实申报和其余完整性，仅查履行，不定处罚。"
    (fun x truthful rest => (documents.expected x).and (truthful.and rest))
    (supporting := [.related p182 "申报时应当报送的资料。"])

theorem accuracy_iff (x : Packet) (t r : FactStatus) :
    accuracy.expected x t r = .established ↔ documents.expected x = .established ∧
      t = .established ∧ r = .established := by
  exact (FactStatus.and_eq_established_iff _ _).trans
    (and_congr_right fun _ => FactStatus.and_eq_established_iff _ _)

theorem packet_iff (x : Packet) :
    documents.expected x = .established ↔
      x.kinds = .established ∧ x.quantities = .established ∧
      (x.airOrWater = .negated ∨ x.concentrations = .established) ∧
      (x.extraRequested = .negated ∨ x.extras = .established) := by
  simp [documents, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem concentration_and_request :
    documents.expected ⟨.established,.established,.negated,.negated,.negated,.negated⟩ = .established ∧
    documents.expected ⟨.established,.established,.established,.negated,.negated,.negated⟩ = .negated ∧
    documents.expected ⟨.established,.established,.negated,.negated,.undetermined,.negated⟩ = .undetermined ∧
    documents.expected ⟨.established,.established,.negated,.negated,.established,.negated⟩ = .negated := by
  decide

/-- 提前记录不能单独证明此后没有在期内办理。 -/
@[legal_model] def timely : LegalModel (Option Nat → Record → FactStatus) :=
  p191.literalModel "起点已知时，分别核申报和缴款是否在十五日内办理。"
    "按日序核原始窗口。缺证、窗口前的孤立记录、尚未查到末日均保留待核。"
    (fun a r => match a, r with
      | some s, .done d => if d < s then .undetermined else FactStatus.ofBool (within 15 s d)
      | some s, .absentThrough d => if s + 15 ≤ d then .negated else .undetermined
      | _, _ => .undetermined)

@[legal_model] def both : LegalModel (Period → Record → Record → FactStatus) :=
  p191.literalModel "向税务机关申报和缴款须各自在适用窗口内完成。"
    "仅核时间，不以按时推定资料、机关或计算方法合规。"
    (fun p f m => (timely.expected (anchor.expected p) f).and (timely.expected (anchor.expected p) m))
    (supporting := [.related p181 "申报方式。", .related p161 "排放日。"])

theorem timely_iff (s d : Nat) :
    timely.expected (some s) (.done d) = .established ↔ s ≤ d ∧ d ≤ s + 15 := by
  change (if d < s then FactStatus.undetermined else FactStatus.ofBool (within 15 s d)) = _ ↔ _
  split
  · simp_all <;> omega
  · simp [FactStatus.ofBool, within] <;> split <;> simp_all <;> omega

theorem late_iff (s d : Nat) :
    timely.expected (some s) (.done d) = .negated ↔ s + 15 < d := by
  change (if d < s then FactStatus.undetermined else FactStatus.ofBool (within 15 s d)) = _ ↔ _
  split
  · simp_all <;> omega
  · simp [FactStatus.ofBool, within] <;> split <;> simp_all <;> omega

theorem quarterly_iff (q f m : Nat) (d : Option Nat) (c : FactStatus) :
    both.expected ⟨.quarterly,d,some q,c⟩ (.done f) (.done m) = .established ↔
      (q ≤ f ∧ f ≤ q + 15) ∧ (q ≤ m ∧ m ≤ q + 15) := by
  exact (FactStatus.and_eq_established_iff _ _).trans (and_congr (timely_iff q f) (timely_iff q m))

theorem absence_cutoff (s d : Nat) :
    timely.expected (some s) (.absentThrough d) = .negated ↔ s + 15 ≤ d := by
  change (if s + 15 ≤ d then FactStatus.negated else .undetermined) = _ ↔ _
  split <;> simp_all

/-- 比对义务独立于提请权限。 -/
@[legal_model] def comparisonGap : LegalModel (FactStatus → FactStatus) :=
  p201.literalModel "税务机关应当比对申报资料与生态环境主管部门交送的相关资料。"
    "输入为上述比对的履行证据。仅核两组资料已可供比对的场合。" FactStatus.not

@[legal_model] def permission : LegalModel (Period → Record → FactStatus → FactStatus) :=
  p202.literalModel "税务机关发现申报资料异常或未按期申报，任一足以允许提请复核。"
    "异常指已发现的异常，申报记录为已掌握证据。许可不证明实际提请。"
    (fun p filing anomaly => anomaly.or (timely.expected (anchor.expected p) filing).not)
    (supporting := [.related p191 "只取申报时限。", .related p181 "按次申报资格。"])

theorem permission_iff (p : Period) (f : Record) (a : FactStatus) :
    permission.expected p f a = .established ↔
      a = .established ∨ timely.expected (anchor.expected p) f = .negated := by
  change a.or (timely.expected (anchor.expected p) f).not = _ ↔ _
  rw [FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem no_permission_iff (p : Period) (f : Record) (a : FactStatus) :
    permission.expected p f a = .negated ↔
      a = .negated ∧ timely.expected (anchor.expected p) f = .established := by
  change a.or (timely.expected (anchor.expected p) f).not = _ ↔ _
  rw [FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem pending_permission_iff (p : Period) (f : Record) (a : FactStatus) :
    permission.expected p f a = .undetermined ↔
      (a = .undetermined ∧ timely.expected (anchor.expected p) f ≠ .negated) ∨
      (a ≠ .established ∧ timely.expected (anchor.expected p) f = .undetermined) := by
  change a.or (timely.expected (anchor.expected p) f).not = _ ↔ _
  simp only [FactStatus.or_eq_undetermined_iff, Ne, FactStatus.not_eq_established_iff,
    FactStatus.not_eq_undetermined_iff]

theorem event_referral_iff (d f : Nat) (q : Option Nat) (a : FactStatus) :
    permission.expected ⟨.perEvent,some d,q,.established⟩ (.done f) a = .established ↔
      a = .established ∨ d + 15 < f := by
  rw [permission_iff]
  exact or_congr_right (late_iff d f)

theorem fiscal_agreement (p : Period) (f : Record) (a late : Bool)
    (h : (timely.expected (anchor.expected p) f).not = FactStatus.ofBool late) :
    permission.expected p f (.ofBool a) = FactStatus.ofBool (EnvironmentalTax.mayRefer a late) := by
  change (FactStatus.ofBool a).or (timely.expected (anchor.expected p) f).not = _
  rw [h]
  cases a <;> cases late <;> rfl

theorem late_payment_only (p : Period) (f m : Record)
    (hf : timely.expected (anchor.expected p) f = .established)
    (hm : timely.expected (anchor.expected p) m = .negated) :
    both.expected p f m = .negated ∧ permission.expected p f .negated = .negated := by
  exact ⟨(FactStatus.and_eq_negated_iff _ _).2 (.inr hm), (no_permission_iff p f _).2 ⟨rfl, hf⟩⟩

theorem competing_anchors :
    permission.expected ⟨.perEvent,some 10,some 20,.established⟩ (.done 26) .negated = .established ∧
    permission.expected ⟨.quarterly,some 10,some 20,.established⟩ (.done 26) .negated = .negated ∧
    both.expected ⟨.quarterly,some 10,some 20,.negated⟩ (.done 35) (.done 36) = .negated ∧
    permission.expected ⟨.quarterly,some 10,some 20,.negated⟩ (.done 35) .negated = .negated := by
  decide

theorem unresolved_event (d q : Option Nat) (f : Record) (c : FactStatus) (h : c ≠ .established) :
    permission.expected ⟨.perEvent,d,q,c⟩ f .negated = .undetermined ∧
    permission.expected ⟨.perEvent,d,q,c⟩ f .established = .established := by
  cases c <;> cases f <;> first | contradiction | exact ⟨rfl,rfl⟩

/-- 已提请复核的案件，收件日与提请日分别留证。 -/
@[legal_model] def opinion : LegalModel (Option Nat → Record → FactStatus) :=
  p202.literalModel "生态环境主管部门向税务机关出具意见的十五日从收到税务机关资料起算。"
    "限实际提请的案件，缺收件日不能以提请日补算。复用同长度日序窗口。"
    (fun receipt issued => timely.expected receipt issued)

@[legal_model] def adjustmentGap : LegalModel (FactStatus → FactStatus → FactStatus) :=
  p202.literalModel "已有复核意见，税务机关须按复核资料调整应纳税额。"
    "仅查意见已出具而调整未落实的状态，不创设调整期限或要求数额必变。"
    (fun issued aligned => issued.and aligned.not)

theorem opinion_and_adjustment (s d : Nat) (aligned : FactStatus) :
    (opinion.expected (some s) (.done d) = .established ↔ s ≤ d ∧ d ≤ s + 15) ∧
    (adjustmentGap.expected .established aligned = .established ↔ aligned = .negated) := by
  refine ⟨timely_iff s d, ?_⟩
  cases aligned <;> decide

theorem evidence_edges :
    permission.expected ⟨.quarterly,none,some 20,.negated⟩ (.absentThrough 34) .negated = .undetermined ∧
    permission.expected ⟨.quarterly,none,some 20,.negated⟩ (.absentThrough 35) .negated = .established ∧
    permission.expected ⟨.quarterly,none,some 20,.negated⟩ .unknown .negated = .undetermined ∧
    permission.expected ⟨.quarterly,none,some 20,.negated⟩ (.done 19) .negated = .undetermined ∧
    permission.expected ⟨.quarterly,none,some 20,.negated⟩ (.done 35) .undetermined = .undetermined := by
  decide

theorem separate_duties :
    comparisonGap.expected .negated = .established ∧
    opinion.expected none (.done 60) = .undetermined ∧
    opinion.expected (some 45) (.done 60) = .established ∧
    opinion.expected (some 44) (.done 60) = .negated ∧
    adjustmentGap.expected .established .undetermined = .undetermined ∧
    adjustmentGap.expected .established .negated = .established := by
  decide

/-! 八款的十条抽取记录。第二十条第二款依次绑定授权、出具意见义务、调整义务。 -/
@[legal_model, legal_non_action] inductive Clause where
  | dischargeDay
  | dischargeOffice
  | kindAndAmount | airWaterConcentration | requestedExtras
  | quarterWindow | eventWindow
  | truth | completeness
  | compareData
  | mayRefer
  | opinionFromReceipt
  | adjustFromReview
  deriving DecidableEq

@[legal_model] def accrualClauses : LegalModel (List Clause) :=
  accrual.withExpected [.dischargeDay]

@[legal_model] def accrualMap : LegalModel.EnumerationMapping accrualClauses :=
  accrualClauses.mapSingleExplicit
    "纳税义务发生时间为纳税人排放应税污染物的当日" [.dischargeDay]

@[norm_projection] def accrualProjection : LegalModel.EnumerationProjection accrualClauses :=
  accrualMap.statement .composition "纳税人"
    (decode := accrualMap.decodeExact
      "纳税义务发生时间为排放应税污染物的当日"
      "纳税义务发生时间为纳税人排放应税污染物的当日")
    (proceduralTiming := some "排放应税污染物的当日")
    (variants := [(fun _ => "纳税义务发生时间为申报当日", none)])
    (wrongActors := ["税务机关"])

@[legal_model] def venueClauses : LegalModel (List Clause) :=
  venue.withExpected [.dischargeOffice]

@[legal_model] def venueMap : LegalModel.EnumerationMapping venueClauses :=
  venueClauses.mapSingleExplicit
    "纳税人应当向应税污染物排放地的税务机关申报缴纳环境保护税" [.dischargeOffice]

@[norm_projection] def venueProjection : LegalModel.EnumerationProjection venueClauses :=
  venueMap.statement .duty "纳税人"
    (decode := venueMap.decodeExact
      "向应税污染物排放地的税务机关申报缴纳环境保护税"
      "纳税人应当向应税污染物排放地的税务机关申报缴纳环境保护税")
    (variants := [(fun _ => "向登记地的税务机关申报缴纳环境保护税", none)])
    (wrongActors := ["税务机关"])

@[legal_model] def regularityClauses : LegalModel (List Route) :=
  regularity.withExpected [.quarterly, .perEvent]

@[legal_model] def regularityMap : LegalModel.EnumerationMapping regularityClauses :=
  regularityClauses.mapSingleExplicit
    "环境保护税按月计算，按季申报缴纳。不能按固定期限计算缴纳的，可以按次申报缴纳" [.quarterly, .perEvent]

@[norm_projection] def regularityProjection : LegalModel.EnumerationProjection regularityClauses :=
  regularityMap.statement .procedure "纳税人"
    (decode := regularityMap.decodeExact
      "环境保护税按月计算，按季申报缴纳；不能按固定期限计算缴纳的，可以按次申报缴纳"
      "环境保护税按月计算，按季申报缴纳。不能按固定期限计算缴纳的，可以按次申报缴纳")
    (prerequisites := ["不能按固定期限计算缴纳"])
    (proceduralTiming := some "按月计算，按季申报缴纳；按次申报缴纳")
    (variants := [(fun _ => "按月计算，按月申报缴纳", none)])
    (wrongActors := ["税务机关"])

@[legal_model] def documentsClauses : LegalModel (List Clause) :=
  documents.withExpected [.kindAndAmount, .airWaterConcentration, .requestedExtras]

@[legal_model] def documentsMap : LegalModel.EnumerationMapping documentsClauses :=
  documentsClauses.mapSingleExplicit
    "纳税人申报缴纳时，应当向税务机关报送所排放应税污染物的种类、数量，大气污染物、水污染物的浓度值，以及税务机关根据实际需要要求纳税人报送的其他纳税资料" [.kindAndAmount, .airWaterConcentration, .requestedExtras]

@[norm_projection] def documentsProjection : LegalModel.EnumerationProjection documentsClauses :=
  documentsMap.statement .duty "纳税人"
    (decode := documentsMap.decodeExact
      "向税务机关报送所排放应税污染物的种类、数量，大气污染物、水污染物的浓度值，以及税务机关根据实际需要要求纳税人报送的其他纳税资料"
      "纳税人申报缴纳时，应当向税务机关报送所排放应税污染物的种类、数量，大气污染物、水污染物的浓度值，以及税务机关根据实际需要要求纳税人报送的其他纳税资料")
    (prerequisites := ["申报缴纳时"])
    (proceduralTiming := some "申报缴纳时")
    (variants := [(fun _ => "只报送种类", none)])
    (wrongActors := ["税务机关"])

@[legal_model] def bothClauses : LegalModel (List Clause) :=
  both.withExpected [.quarterWindow, .eventWindow]

@[legal_model] def bothMap : LegalModel.EnumerationMapping bothClauses :=
  bothClauses.mapSingleExplicit
    "纳税人按季申报缴纳的，应当自季度终了之日起十五日内，向税务机关办理纳税申报并缴纳税款。纳税人按次申报缴纳的，应当自纳税义务发生之日起十五日内，向税务机关办理纳税申报并缴纳税款" [.quarterWindow, .eventWindow]

@[norm_projection] def bothProjection : LegalModel.EnumerationProjection bothClauses :=
  bothMap.statement .procedure "纳税人"
    (decode := bothMap.decodeExact
      "按季申报缴纳的，自季度终了之日起十五日内办理纳税申报并缴纳税款；按次申报缴纳的，自纳税义务发生之日起十五日内办理纳税申报并缴纳税款"
      "纳税人按季申报缴纳的，应当自季度终了之日起十五日内，向税务机关办理纳税申报并缴纳税款。纳税人按次申报缴纳的，应当自纳税义务发生之日起十五日内，向税务机关办理纳税申报并缴纳税款")
    (prerequisites := ["按季申报缴纳", "按次申报缴纳"])
    (proceduralTiming := some "季度终了之日起十五日内；纳税义务发生之日起十五日内")
    (quantityConstraint := some "十五日")
    (variants := [(fun _ => "按次申报缴纳的，自季度终了之日起十五日内申报缴纳", none)])
    (wrongActors := ["税务机关"])

@[legal_model] def accuracyClauses : LegalModel (List Clause) :=
  accuracy.withExpected [.truth, .completeness]

@[legal_model] def accuracyMap : LegalModel.EnumerationMapping accuracyClauses :=
  accuracyClauses.mapSingleExplicit
    "纳税人应当依法如实办理纳税申报，对申报的真实性和完整性承担责任" [.truth, .completeness]

@[norm_projection] def accuracyProjection : LegalModel.EnumerationProjection accuracyClauses :=
  accuracyMap.statement .duty "纳税人"
    (decode := accuracyMap.decodeExact
      "依法如实办理纳税申报，对申报的真实性和完整性承担责任"
      "纳税人应当依法如实办理纳税申报，对申报的真实性和完整性承担责任")
    (variants := [(fun _ => "仅对真实性承担责任", none)])
    (wrongActors := ["税务机关"])

@[legal_model] def comparisonGapClauses : LegalModel (List Clause) :=
  comparisonGap.withExpected [.compareData]

@[legal_model] def comparisonGapMap : LegalModel.EnumerationMapping comparisonGapClauses :=
  comparisonGapClauses.mapSingleExplicit
    "税务机关应当将纳税人的纳税申报数据资料与生态环境主管部门交送的相关数据资料进行比对" [.compareData]

@[norm_projection] def comparisonGapProjection : LegalModel.EnumerationProjection comparisonGapClauses :=
  comparisonGapMap.statement .duty "税务机关"
    (decode := comparisonGapMap.decodeExact
      "将纳税人的纳税申报数据资料与生态环境主管部门交送的相关数据资料进行比对"
      "税务机关应当将纳税人的纳税申报数据资料与生态环境主管部门交送的相关数据资料进行比对")
    (variants := [(fun _ => "可以比对", none)])
    (wrongActors := ["生态环境主管部门"])

-- i_31 的三个引句各自精确选中一条记录，关系列表只描述该条。p202 保留整款。
@[legal_model] def permissionClauses : LegalModel (List Clause) :=
  permission.atSource
    (LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 20) "2"
      "税务机关发现纳税人的纳税申报数据资料异常或者纳税人未按照规定期限办理纳税申报的，可以提请生态环境主管部门进行复核") [.mayRefer]

@[legal_model] def permissionMap : LegalModel.EnumerationMapping permissionClauses :=
  permissionClauses.mapSingleExplicit
    "税务机关发现纳税人的纳税申报数据资料异常或者纳税人未按照规定期限办理纳税申报的，可以提请生态环境主管部门进行复核" [.mayRefer]

@[norm_projection] def permissionProjection : LegalModel.EnumerationProjection permissionClauses :=
  permissionMap.statement .authority "税务机关"
    (decode := permissionMap.decodeExact
      "提请生态环境主管部门进行复核"
      "税务机关发现纳税人的纳税申报数据资料异常或者纳税人未按照规定期限办理纳税申报的，可以提请生态环境主管部门进行复核")
    (prerequisites := ["发现纳税人的纳税申报数据资料异常或者纳税人未按照规定期限办理纳税申报"])
    (paragraphRelations := [.authority])
    (variants := [(fun _ => "必须提请生态环境主管部门进行复核", none)])
    (wrongActors := ["生态环境主管部门"])

@[legal_model] def opinionClauses : LegalModel (List Clause) :=
  opinion.atSource
    (LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 20) "2"
      "生态环境主管部门应当自收到税务机关的数据资料之日起十五日内向税务机关出具复核意见。") [.opinionFromReceipt]

@[legal_model] def opinionMap : LegalModel.EnumerationMapping opinionClauses :=
  opinionClauses.mapSingleExplicit
    "生态环境主管部门应当自收到税务机关的数据资料之日起十五日内向税务机关出具复核意见" [.opinionFromReceipt]

@[norm_projection] def opinionProjection : LegalModel.EnumerationProjection opinionClauses :=
  opinionMap.statement .duty "生态环境主管部门"
    (decode := opinionMap.decodeExact
      "自收到税务机关的数据资料之日起十五日内向税务机关出具复核意见"
      "生态环境主管部门应当自收到税务机关的数据资料之日起十五日内向税务机关出具复核意见")
    (prerequisites := ["收到税务机关提请复核"])
    (proceduralTiming := some "收到税务机关的数据资料之日起十五日内")
    (quantityConstraint := some "十五日")
    (paragraphRelations := [.duty])
    (variants := [(fun _ => "自提请之日起十五日内出具意见", none)])
    (wrongActors := ["税务机关"])

@[legal_model] def adjustmentGapClauses : LegalModel (List Clause) :=
  adjustmentGap.atSource
    (LawSource.SourceText.inEdition ⟨"cn_05_049", "2025-10-28"⟩ (.ordinary 20) "2"
      "税务机关应当按照生态环境主管部门复核的数据资料调整纳税人的应纳税额。") [.adjustFromReview]

@[legal_model] def adjustmentGapMap : LegalModel.EnumerationMapping adjustmentGapClauses :=
  adjustmentGapClauses.mapSingleExplicit
    "税务机关应当按照生态环境主管部门复核的数据资料调整纳税人的应纳税额" [.adjustFromReview]

@[norm_projection] def adjustmentGapProjection : LegalModel.EnumerationProjection adjustmentGapClauses :=
  adjustmentGapMap.statement .duty "税务机关"
    (decode := adjustmentGapMap.decodeExact
      "按照生态环境主管部门复核的数据资料调整纳税人的应纳税额"
      "税务机关应当按照生态环境主管部门复核的数据资料调整纳税人的应纳税额")
    (prerequisites := ["生态环境主管部门出具复核意见"])
    (paragraphRelations := [.duty])
    (variants := [(fun _ => "可以调整应纳税额", none)])
    (wrongActors := ["生态环境主管部门"])


end CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling
