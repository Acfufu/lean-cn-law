import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Economic.ForeignInvestment.Regime
import CnLaw.Semantics.Administrative.FixedFines.Economic

/-!
# 外商投资法第34、37、38条 · 同一项信息从报送到追责
2019-03-15 通过，2020-01-01 施行。每次判断同一主体、同一信息、同一报告期。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b8551debdf8a4ddd91a9cb1bdb80dd9e.html
-/
namespace CnLaw.Semantics.ForeignInvestment.Reporting
open CnLaw CnLaw.Organization CnLaw.Semantics.FixedFine

/-- 规范内容分类，金额为本法的外层区间。 -/
@[legal_model, legal_non_action] inductive Clause where
  | system | filing | necessity | sharing | breach
  | sanction (lowerFen upperFen : Nat)
  | credit
  deriving DecidableEq, Repr

@[legal_model] def systemScope : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_055", "2019-03-15"⟩ (.ordinary 34) "1"
    "国家建立外商投资信息报告制度。").literalModel
    "国家承担建制职责。" "限第34条第1款，按对应分句核对。" [.system]

@[legal_model] def systemMap : LegalModel.EnumerationMapping systemScope :=
  systemScope.mapSingleExplicit
    "国家建立外商投资信息报告制度" [.system]

@[norm_projection] def systemProjection : LegalModel.EnumerationProjection systemScope :=
  systemMap.statement .duty "国家"
    (decode := systemMap.decodeExact "建立外商投资信息报告制度"
      "国家建立外商投资信息报告制度")

@[legal_model] def filingScope : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_055", "2019-03-15"⟩ (.ordinary 34) "1"
    "外国投资者或者外商投资企业应当通过企业登记系统以及企业信用信息公示系统向商务主管部门报送投资信息。").literalModel
    "两类主体择一即可，具体报告使用的系统依报告类别确定。" "限第34条第1款，按对应分句核对。" [.filing]

@[legal_model] def filingMap : LegalModel.EnumerationMapping filingScope :=
  filingScope.mapSingleExplicit
    "外国投资者或者外商投资企业应当通过企业登记系统以及企业信用信息公示系统向商务主管部门报送投资信息" [.filing]

@[norm_projection] def filingProjection : LegalModel.EnumerationProjection filingScope :=
  filingMap.statement .duty "外国投资者或者外商投资企业"
    (decode := filingMap.decodeExact "通过企业登记系统以及企业信用信息公示系统向商务主管部门报送投资信息"
      "外国投资者或者外商投资企业应当通过企业登记系统以及企业信用信息公示系统向商务主管部门报送投资信息")

@[legal_model] def necessityScope : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_055", "2019-03-15"⟩ (.ordinary 34) "2"
    "外商投资信息报告的内容和范围按照确有必要的原则确定；").literalModel
    "必要性同时约束内容和范围。" "限第34条第2款，按对应分句核对。" [.necessity]

@[legal_model] def necessityMap : LegalModel.EnumerationMapping necessityScope :=
  necessityScope.mapSingleExplicit
    "外商投资信息报告的内容和范围按照确有必要的原则确定" [.necessity]

@[norm_projection] def necessityProjection : LegalModel.EnumerationProjection necessityScope :=
  necessityMap.statement .other "国家"
    (decode := necessityMap.decodeExact "外商投资信息报告的内容和范围按照确有必要的原则确定"
      "外商投资信息报告的内容和范围按照确有必要的原则确定")

@[legal_model] def sharingScope : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_055", "2019-03-15"⟩ (.ordinary 34) "2"
    "通过部门信息共享能够获得的投资信息，不得再行要求报送。").literalModel
    "共享可得即禁止再要求，无须证明已经调取。" "限第34条第2款，按对应分句核对。" [.sharing]

@[legal_model] def sharingMap : LegalModel.EnumerationMapping sharingScope :=
  sharingScope.mapSingleExplicit
    "通过部门信息共享能够获得的投资信息，不得再行要求报送" [.sharing]

@[norm_projection] def sharingProjection : LegalModel.EnumerationProjection sharingScope :=
  sharingMap.statement .prohibition "商务主管部门"
    (decode := sharingMap.decodeExact "不得再行要求报送通过部门信息共享能够获得的投资信息"
      "通过部门信息共享能够获得的投资信息，不得再行要求报送")
    (prerequisites := ["通过部门信息共享能够获得的投资信息"])

@[legal_model] def breachScope : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_055", "2019-03-15"⟩ (.ordinary 37) "1"
    "外国投资者、外商投资企业违反本法规定，未按照外商投资信息报告制度的要求报送投资信息的，由商务主管部门责令限期改正；逾期不改正的，处十万元以上五十万元以下的罚款。").literalModel
    "义务记录中的未按要求报送是责令限期改正的事由。" "限第37条第1款，按对应分句核对。" [.breach]

@[legal_model] def breachMap : LegalModel.EnumerationMapping breachScope :=
  breachScope.mapSingleExplicit
    "外国投资者、外商投资企业违反本法规定，未按照外商投资信息报告制度的要求报送投资信息的，由商务主管部门责令限期改正；逾期不改正的，处十万元以上五十万元以下的罚款" [.breach]

@[norm_projection] def breachProjection : LegalModel.EnumerationProjection breachScope :=
  breachMap.statement .duty "外国投资者、外商投资企业"
    (decode := breachMap.decodeExact "按照外商投资信息报告制度的要求报送投资信息"
      "外国投资者、外商投资企业违反本法规定，未按照外商投资信息报告制度的要求报送投资信息的，由商务主管部门责令限期改正；逾期不改正的，处十万元以上五十万元以下的罚款")
    (prerequisites := ["违反本法规定，未按照要求报送投资信息"])

@[legal_model] def sanctionScope : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_055", "2019-03-15"⟩ (.ordinary 37) "1"
    "由商务主管部门责令限期改正；逾期不改正的，处十万元以上五十万元以下的罚款。").literalModel
    "责令改正和逾期未改后的罚款分两阶段，金额按分含两端。" "限第37条第1款，按对应分句核对。" [.sanction 10000000 50000000]

@[legal_model] def sanctionMap : LegalModel.EnumerationMapping sanctionScope :=
  sanctionScope.mapSingleExplicit
    "由商务主管部门责令限期改正；逾期不改正的，处十万元以上五十万元以下的罚款" [.sanction 10000000 50000000]

@[norm_projection] def sanctionProjection : LegalModel.EnumerationProjection sanctionScope :=
  sanctionMap.statement .penalty "商务主管部门"
    (decode := sanctionMap.decodeExact "责令限期改正；逾期不改正的，处十万元以上五十万元以下的罚款"
      "由商务主管部门责令限期改正；逾期不改正的，处十万元以上五十万元以下的罚款")
    (prerequisites := ["外国投资者、外商投资企业未按照要求报送投资信息"])
    (proceduralTiming := some "逾期不改正")
    (quantityConstraint := some "十万元以上五十万元以下")

@[legal_model] def creditScope : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_055", "2019-03-15"⟩ (.ordinary 38) "1"
    "对外国投资者、外商投资企业违反法律、法规的行为，由有关部门依法查处，并按照国家有关规定纳入信用信息系统。").literalModel
    "查处须依法，信用纳入另受国家有关规定约束。" "限第38条第1款，按对应分句核对。" [.credit]

@[legal_model] def creditMap : LegalModel.EnumerationMapping creditScope :=
  creditScope.mapSingleExplicit
    "对外国投资者、外商投资企业违反法律、法规的行为，由有关部门依法查处，并按照国家有关规定纳入信用信息系统" [.credit]

@[norm_projection] def creditProjection : LegalModel.EnumerationProjection creditScope :=
  creditMap.statement .authority "有关部门"
    (decode := creditMap.decodeExact "依法查处违反法律、法规的行为，并按照国家有关规定纳入信用信息系统"
      "对外国投资者、外商投资企业违反法律、法规的行为，由有关部门依法查处，并按照国家有关规定纳入信用信息系统")
    (prerequisites := ["外国投资者、外商投资企业违反法律、法规"])


/-- 核查该项报送要求。applicable 指按报告类别、期间、系统和收件机关核定的具体要求。
共享判断针对同一资料的再次索取，不判断独立的首次登记义务。 -/
@[legal_model] structure Request where
  investor : FactStatus
  enterprise : FactStatus
  necessary : FactStatus
  obtainable : FactStatus
  applicable : FactStatus
  filedAsRequired : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def duty : LegalModel (Request → FactStatus) :=
  filingScope.reading.source.literalModel
    "就所核信息，任一法定主体在具体要求适用且通过必要性与共享审查时负报送义务。"
    "仅核信息报告制度下可单独要求的资料，沿用第34条第2款的两条件。"
    (fun f => ((f.investor.or f.enterprise).and f.applicable).and
      (Regime.reporting.expected f.necessary f.obtainable .established).2)

/-- 第37条的改正事由，按报告要求到期时的事实判断。 -/
@[legal_model] def correctionGround : LegalModel (Request → FactStatus) :=
  breachScope.reading.source.literalModel
    "违反本法、未按制度要求报送，进入商务主管部门责令限期改正路径。"
    "不证明配套程序中的通知已经完成或责令已作出。"
    (fun f => (duty.expected f).and f.filedAsRequired.not)

/-- 日期按同一历法的连续日序输入，末日已由外部核定。及时改正指截至期限届满，
不以查询日已补报替代。none 表示末日待核。 -/
@[legal_model] structure Order where
  validCommerceOrder : FactStatus
  lastDay : Option Nat
  correctedInTime : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def exposure : LegalModel (Request → Order → Nat → FactStatus) :=
  breachScope.reading.source.literalModel
    "商务主管部门已有效责令，末日之后仍无按期改正，才进入本条罚款阶段。"
    "仅核本法触发条件，责令效力含前置程序，末日和改正是否合格由外部认定。"
    (fun f o today =>
      let passed := match o.lastDay with
        | none => FactStatus.undetermined
        | some d => FactStatus.ofBool (decide (d < today))
      (((correctionGround.expected f).and o.validCommerceOrder).and passed).and
        o.correctedInTime.not)

/-- 在罚款阶段成立时才调用已有金额模型。零代表拟不处罚，none 保留待核。 -/
@[legal_model] def reviewFine : LegalModel (Request → Order → Nat → Nat → Option Result) :=
  breachScope.reading.source.literalModel
    "核对拟罚金额是否在本条法定上下限内。"
    "仅核十万至五十万元外框，不确定具体分档及减免。"
    (fun f o today amountFen =>
      match exposure.expected f o today with
      | .undetermined => none
      | .negated => some .outside
      | .established => some (inspect (InvestmentReport.route
          (decide (f.investor = .established)) (decide (f.enterprise = .established))
          true true) amountFen))

/-- 第38条查处基础。另有违反法律、法规的事实时独立判断。 -/
@[legal_model] def investigate : LegalModel (Request → FactStatus → FactStatus) :=
  creditScope.reading.source.literalModel
    "同一主体的报告违法或其他违反法律、法规的行为均属有关部门依法查处范围。"
    "其他违法只核行为，主体在此另判，不以已受罚为前提。"
    (fun f other => (correctionGround.expected f).or
      ((f.investor.or f.enterprise).and other))

@[legal_model] def includeInCredit : LegalModel (Request → FactStatus → FactStatus → FactStatus) :=
  creditScope.reading.source.literalModel
    "查处范围内的行为按国家有关规定纳入信用信息系统。"
    "最后一项为有关规定的纳入条件，不推定已录入、已公示或实施惩戒。"
    (fun f other criteria => (investigate.expected f other).and criteria)

theorem duty_iff (f : Request) :
    duty.expected f = .established ↔
      (f.investor = .established ∨ f.enterprise = .established) ∧
      f.applicable = .established ∧ f.necessary = .established ∧ f.obtainable = .negated := by
  change (((f.investor.or f.enterprise).and f.applicable).and
    (f.necessary.and f.obtainable.not)) = .established ↔ _
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff, and_assoc]

theorem correction_iff (f : Request) :
    correctionGround.expected f = .established ↔
      duty.expected f = .established ∧ f.filedAsRequired = .negated := by
  change (duty.expected f).and f.filedAsRequired.not = .established ↔ _
  rw [FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem exposure_iff (f : Request) (o : Order) (today : Nat) :
    exposure.expected f o today = .established ↔
      correctionGround.expected f = .established ∧ o.validCommerceOrder = .established ∧
      (∃ d, o.lastDay = some d ∧ d < today) ∧ o.correctedInTime = .negated := by
  obtain ⟨v, _ | d, c⟩ := o
  · simp [exposure, LawSource.SourceText.literalModel, LegalModel.literal,
      FactStatus.and_eq_established_iff]
  · simp [exposure, LawSource.SourceText.literalModel, LegalModel.literal,
      FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff, and_assoc,
      FactStatus.ofBool]
    by_cases h : d < today <;> simp [h]

theorem credit_iff (f : Request) (other criteria : FactStatus) :
    includeInCredit.expected f other criteria = .established ↔
      (correctionGround.expected f = .established ∨
        ((f.investor = .established ∨ f.enterprise = .established) ∧ other = .established)) ∧
      criteria = .established := by
  change ((correctionGround.expected f).or
    ((f.investor.or f.enterprise).and other)).and criteria = .established ↔ _
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem fine_iff (f : Request) (o : Order) (today amountFen : Nat) :
    reviewFine.expected f o today amountFen = some .within ↔
      exposure.expected f o today = .established ∧
        10000000 ≤ amountFen ∧ amountFen ≤ 50000000 := by
  cases h : exposure.expected f o today with
  | negated | undetermined =>
    simp [reviewFine, LawSource.SourceText.literalModel, LegalModel.literal, h]
  | established =>
    have party := (duty_iff f).mp ((correction_iff f).mp ((exposure_iff f o today).mp h).1).1
    rcases party.1 with h₁ | h₂
    · simp [reviewFine, LawSource.SourceText.literalModel, LegalModel.literal, h,
        InvestmentReport.route, h₁, inspect]
      (repeat' split) <;> simp <;> omega
    · simp [reviewFine, LawSource.SourceText.literalModel, LegalModel.literal, h,
        InvestmentReport.route, h₂, inspect]
      (repeat' split) <;> simp <;> omega

theorem pending_iff (f : Request) (o : Order) (today amountFen : Nat) :
    reviewFine.expected f o today amountFen = none ↔
      exposure.expected f o today = .undetermined := by
  cases h : exposure.expected f o today <;>
    simp [reviewFine, LawSource.SourceText.literalModel, LegalModel.literal, h]

theorem shared_excludes_fine (f : Request) (o : Order) (today amountFen : Nat)
    (h : f.obtainable = .established) :
    reviewFine.expected f o today amountFen = some .outside := by
  have hn : duty.expected f = .negated := by
    change (((f.investor.or f.enterprise).and f.applicable).and
      (f.necessary.and f.obtainable.not)) = .negated
    simp [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, h]
  have hc : correctionGround.expected f = .negated := by
    change (duty.expected f).and f.filedAsRequired.not = .negated
    rw [hn]
    rfl
  simp [reviewFine, exposure, LawSource.SourceText.literalModel, LegalModel.literal, hc,
    FactStatus.and]

theorem credit_before_fine (f : Request) (h : correctionGround.expected f = .established)
    (d today amountFen : Nat) (early : today ≤ d) (c other : FactStatus) :
    includeInCredit.expected f other .established = .established ∧
    reviewFine.expected f ⟨.established, some d, c⟩ today amountFen = some .outside := by
  refine ⟨(credit_iff ..).mpr ⟨.inl h, rfl⟩, ?_⟩
  simp [reviewFine, exposure, LawSource.SourceText.literalModel, LegalModel.literal, h,
    Nat.not_lt.mpr early, FactStatus.ofBool, FactStatus.and]

theorem excluded_iff (f : Request) (o : Order) (today : Nat) :
    exposure.expected f o today = .negated ↔
      (f.investor = .negated ∧ f.enterprise = .negated) ∨ f.applicable = .negated ∨
      f.necessary = .negated ∨ f.obtainable = .established ∨ f.filedAsRequired = .established ∨
      o.validCommerceOrder = .negated ∨ (∃ d, o.lastDay = some d ∧ today ≤ d) ∨
      o.correctedInTime = .established := by
  obtain ⟨v, _ | d, c⟩ := o <;>
    simp [exposure, correctionGround, duty, Regime.reporting, LawSource.SourceText.literalModel,
      LegalModel.literal, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
      FactStatus.not_eq_negated_iff, or_assoc, FactStatus.ofBool]
  by_cases h : d < today
  · simp [h, Nat.not_le.mpr h]
  · simp [h, Nat.le_of_not_lt h]

/-- 投影中的单位换算须与实际可接受区间相同。 -/
theorem mapped_bounds (f : Request) (o : Order) (today amountFen : Nat) :
    reviewFine.expected f o today amountFen = some .within ↔
      exposure.expected f o today = .established ∧
      ∃ lo hi, Clause.sanction lo hi ∈ sanctionScope.expected ∧ lo ≤ amountFen ∧ amountFen ≤ hi := by
  rw [fine_iff]
  change _ ↔ _ ∧ ∃ lo hi, Clause.sanction lo hi ∈ [Clause.sanction 10000000 50000000] ∧ _
  simp [and_assoc]

open FactStatus in
example :
    let f : Request := ⟨established, negated, established, negated, established, negated⟩
    let o : Order := ⟨established, some 40, negated⟩
    let atDay := reviewFine.expected f o
    atDay 40 10000000 = some .outside ∧
    atDay 41 0 = some .requiredButOmitted ∧
    atDay 41 9999999 = some .below ∧ atDay 41 10000000 = some .within ∧
    atDay 41 50000000 = some .within ∧ atDay 41 50000001 = some .above ∧
    reviewFine.expected f {o with lastDay := none} 41 10000000 = none ∧
    reviewFine.expected f {o with correctedInTime := established} 41 10000000 = some .outside ∧
    reviewFine.expected f {o with validCommerceOrder := negated} 41 10000000 = some .outside := by
  decide

open FactStatus in
example :
    let f : Request := ⟨undetermined, established, established, negated, established, negated⟩
    let o : Order := ⟨established, some 40, negated⟩
    reviewFine.expected f o 41 10000000 = some .within ∧
    reviewFine.expected {f with obtainable := undetermined} o 41 10000000 = none ∧
    reviewFine.expected {f with filedAsRequired := undetermined} o 41 10000000 = none ∧
    includeInCredit.expected f negated undetermined = undetermined ∧
    includeInCredit.expected {f with applicable := negated} established established = established ∧
    includeInCredit.expected {f with enterprise := negated} negated established = undetermined ∧
    includeInCredit.expected {f with necessary := negated} negated established = negated := by
  decide


/-- 既未证成也未排除时，任何拟罚金额均保留待核。 -/
theorem unresolved_iff (f : Request) (o : Order) (today amountFen : Nat) :
    reviewFine.expected f o today amountFen = none ↔
      exposure.expected f o today ≠ .established ∧ exposure.expected f o today ≠ .negated := by
  rw [pending_iff]
  cases exposure.expected f o today <;> decide

theorem credit_excluded_iff (f : Request) (other criteria : FactStatus) :
    includeInCredit.expected f other criteria = .negated ↔
      (correctionGround.expected f = .negated ∧
        ((f.investor = .negated ∧ f.enterprise = .negated) ∨ other = .negated)) ∨
      criteria = .negated := by
  change ((correctionGround.expected f).or
    ((f.investor.or f.enterprise).and other)).and criteria = .negated ↔ _
  simp only [FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

end CnLaw.Semantics.ForeignInvestment.Reporting
