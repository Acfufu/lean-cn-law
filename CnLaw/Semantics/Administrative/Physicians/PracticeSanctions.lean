import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.FixedFine

/-!
# 《中华人民共和国医师法》第54、57、59条的资格、证书与行医处罚
2021-08-20 通过，2022-03-01 施行。
https://wjw.fj.gov.cn/xxgk/fgwj/flfg/202108/t20210823_5674564.htm

每次查询一个行为人、一项事实和一个处理分量。先按款列法定效果，再检验具体方案。
金额用分，期限只核整月方案。证书行为与行医分别核，不分配共同所得，不判断竞合。
-/
namespace CnLaw.Semantics.Administrative.Physicians.PracticeSanctions
open CnLaw CnLaw.Organization CnLaw.Semantics.FixedFine

/-- 各款处罚的组成部分。倍数罚的保底基数用分，定额罚沿用共享接口的元。 -/
@[legal_model, legal_non_action] inductive Effect where
  | examBan (lo hi : Nat)
  | issuerCancellation
  | correspondingBar (months : Nat)
  | healthCorrection
  | healthOrTcmCorrection
  | warning
  | actualGain
  | multipleFine (baseFen lowFactor highFactor : Nat)
  | fixedFine (lowYuan highYuan : Nat)
  | seriousRevocation
  | seriousSuspensionOrRevocation (lo hi : Nat)
  | healthStop
  | drugsAndDevices
  deriving DecidableEq, Repr

/-- 金额与期限为拟议值。撤销原证和吊销执业证分别询问。 -/
@[legal_model, legal_non_action] inductive Query where
  | examBan (months : Nat)
  | cancellation
  | refusal (corresponding : FactStatus) (termMonths : Nat)
  | correctionByHealth
  | correctionByTcm
  | warning
  | confiscate (fen : Nat)
  | fine (fen : Nat)
  | revocation
  | suspension (months : Nat)
  | stop
  | drugsAndDevices
  deriving DecidableEq, Repr

/-- 机关查询限于条文指定层级。严重分支询问该项是否在法定选择范围内。 -/
@[legal_model] def matchesQuery (gain : Option Nat) (serious : FactStatus) (q : Query) :
    Effect → FactStatus
  | e => match q, e with
    | .examBan m, .examBan l h => .ofBool (decide (l ≤ m ∧ m ≤ h))
    | .cancellation, .issuerCancellation => .established
    | .refusal same m, .correspondingBar term => same.and (.ofBool (m == term))
    | .correctionByHealth, .healthCorrection
    | .correctionByHealth, .healthOrTcmCorrection
    | .correctionByTcm, .healthOrTcmCorrection
    | .warning, .warning
    | .stop, .healthStop
    | .drugsAndDevices, .drugsAndDevices => .established
    | .confiscate n, .actualGain =>
      match gain with
      | none => .undetermined
      | some g => .ofBool (n == g)
    | .fine n, .multipleFine floor lo hi =>
      match gain with
      | none => if n < lo * floor then .negated else .undetermined
      | some g => .ofBool (decide (lo * max floor g ≤ n ∧ n ≤ hi * max floor g))
    | .fine n, .fixedFine l h => .ofBool (accepts (.band false l h) n)
    | .revocation, .seriousRevocation
    | .revocation, .seriousSuspensionOrRevocation .. => serious
    | .suspension m, .seriousSuspensionOrRevocation l h =>
      serious.and (.ofBool (decide (l ≤ m ∧ m ≤ h)))
    | _, _ => .negated

/-- 只判本款有无依据。任一确定不合的必要条件可排除该方案。 -/
@[legal_model] def review (effects : List Effect) (ground : FactStatus)
    (gain : Option Nat) (serious : FactStatus) (q : Query) : FactStatus :=
  ground.and (FactStatus.any (effects.map (matchesQuery gain serious q)))

/-- 同一人同一次行医。违法性须结合例外独立核定，不能从偏离登记直接推断。 -/
@[legal_model] structure Practice where
  physician : FactStatus
  practicesMedicine : FactStatus
  violatesLaw : FactStatus

/-- 地点、类别、范围分别指已查明的偏离情况。 -/
@[legal_model] structure Departure where
  place : FactStatus
  category : FactStatus
  scope : FactStatus

/-- 同一医师执业证书，逐种核实。资格证书不在第三款之列。 -/
@[legal_model] structure CertificateConduct where
  forgery : FactStatus
  alteration : FactStatus
  trading : FactStatus
  rental : FactStatus
  lending : FactStatus

/-- 第54条第1款。禁考须同时确认考试违纪等行为及情节严重。 -/
@[legal_source] def examSource : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_04_076", "2021-08-20"⟩ (.ordinary 54) "1"
    "在医师资格考试中有违反考试纪律等行为，情节严重的，一年至三年内禁止参加医师资格考试。"

@[legal_model] def examEffects : LegalModel (List Effect) :=
  examSource.literalModel "禁考须同时确认考试违纪等行为及情节严重。"
    "只核禁考整月方案，不推算起止日。"
    [.examBan 12 36]

@[legal_model] def examMapping : LegalModel.EnumerationMapping examEffects :=
  examEffects.mapSingle
    "在医师资格考试中有违反考试纪律等行为，情节严重的，一年至三年内禁止参加医师资格考试"

@[norm_projection] def examProjection : LegalModel.EnumerationProjection examEffects :=
  examMapping.statement .penalty "在医师资格考试中有违反考试纪律等行为的考生"
    (decode := examMapping.decodeWrapped "在医师资格考试中有违反考试纪律等行为，情节严重的，")
    (prerequisites := ["在医师资格考试中有违反考试纪律等行为", "情节严重"])
    (proceduralTiming := some "一年至三年内")

@[legal_model] def exam : LegalModel (FactStatus → FactStatus → Query → FactStatus) :=
  examSource.literalModel "禁考须同时确认考试违纪等行为及情节严重。"
    "只核禁考整月方案，不推算起止日。"
    (fun breach serious => review examEffects.expected (breach.and serious) none serious)

/-- 第54条第2款。发证部门撤销该证，相应申请的不受理期固定为三年。 -/
@[legal_source] def obtainSource : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_04_076", "2021-08-20"⟩ (.ordinary 54) "2"
    "以不正当手段取得医师资格证书或者医师执业证书的，由发给证书的卫生健康主管部门予以撤销，三年内不受理其相应申请。"

@[legal_model] def obtainEffects : LegalModel (List Effect) :=
  obtainSource.literalModel "发证部门撤销该证，相应申请的不受理期固定为三年。"
    "每次核资格证或执业证之一。取得手段与申请对应性外部认定。"
    [.issuerCancellation, .correspondingBar 36]

@[legal_model] def obtainMapping : LegalModel.EnumerationMapping obtainEffects :=
  obtainEffects.mapSingle
    "以不正当手段取得医师资格证书或者医师执业证书的，由发给证书的卫生健康主管部门予以撤销，三年内不受理其相应申请"

@[norm_projection] def obtainProjection : LegalModel.EnumerationProjection obtainEffects :=
  obtainMapping.statement .penalty "以不正当手段取得医师资格证书或者医师执业证书的人员"
    (decode := obtainMapping.decodeWrapped "以不正当手段取得医师资格证书或者医师执业证书的，")
    (prerequisites := ["以不正当手段取得医师资格证书或者医师执业证书"])
    (proceduralTiming := some "三年内")

@[legal_model] def obtain : LegalModel (FactStatus → Query → FactStatus) :=
  obtainSource.literalModel "发证部门撤销该证，相应申请的不受理期固定为三年。"
    "每次核资格证或执业证之一。取得手段与申请对应性外部认定。"
    (fun improperAcquisition => review obtainEffects.expected improperAcquisition none .undetermined)

/-- 第54条第3款。任一列明行为即有改正、没收与并罚依据，严重时另吊销。 -/
@[legal_source] def certificateSource : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_04_076", "2021-08-20"⟩ (.ordinary 54) "3"
    "伪造、变造、买卖、出租、出借医师执业证书的，由县级以上人民政府卫生健康主管部门责令改正，没收违法所得，并处违法所得二倍以上五倍以下的罚款，违法所得不足一万元的，按一万元计算；情节严重的，吊销医师执业证书。"

@[legal_model] def certificateEffects : LegalModel (List Effect) :=
  certificateSource.literalModel "任一列明行为即有改正、没收与并罚依据，严重时另吊销。"
    "万元只替代罚款基数，违法所得和严重程度分别核定。"
    [.healthCorrection, .actualGain, .multipleFine 1000000 2 5, .seriousRevocation]

@[legal_model] def certificateMapping : LegalModel.EnumerationMapping certificateEffects :=
  certificateEffects.mapSingle
    "伪造、变造、买卖、出租、出借医师执业证书的，由县级以上人民政府卫生健康主管部门责令改正，没收违法所得，并处违法所得二倍以上五倍以下的罚款，违法所得不足一万元的，按一万元计算；情节严重的，吊销医师执业证书"

@[norm_projection] def certificateProjection : LegalModel.EnumerationProjection certificateEffects :=
  certificateMapping.statement .penalty "伪造、变造、买卖、出租、出借医师执业证书的行为人"
    (decode := certificateMapping.decodeWrapped "伪造、变造、买卖、出租、出借医师执业证书的，")
    (prerequisites := ["伪造、变造、买卖、出租、出借医师执业证书"])
    (quantityConstraint := some "违法所得二倍以上五倍以下的罚款；违法所得不足一万元的，按一万元计算")

@[legal_model] def certificate : LegalModel (CertificateConduct → Option Nat → FactStatus → Query → FactStatus) :=
  certificateSource.literalModel "任一列明行为即有改正、没收与并罚依据，严重时另吊销。"
    "万元只替代罚款基数，违法所得和严重程度分别核定。"
    (fun c => review certificateEffects.expected
      (FactStatus.any [c.forgery, c.alteration, c.trading, c.rental, c.lending]))

/-- 第57条第1款。任一登记维度偏离且违反本法的医师受定额并罚，严重时核暂停或吊销。 -/
@[legal_source] def departureSource : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_04_076", "2021-08-20"⟩ (.ordinary 57) "1"
    "违反本法规定，医师未按照注册的执业地点、执业类别、执业范围执业的，由县级以上人民政府卫生健康主管部门或者中医药主管部门责令改正，给予警告，没收违法所得，并处一万元以上三万元以下的罚款；情节严重的，责令暂停六个月以上一年以下执业活动直至吊销医师执业证书。"

@[legal_model] def departureEffects : LegalModel (List Effect) :=
  departureSource.literalModel "任一登记维度偏离且违反本法的医师受定额并罚，严重时核暂停或吊销。"
    "违法性含特别许可审查。严重时仅核各选项，不决定裁量结果。"
    [.healthOrTcmCorrection, .warning, .actualGain, .fixedFine 10000 30000,
      .seriousSuspensionOrRevocation 6 12]

@[legal_model] def departureMapping : LegalModel.EnumerationMapping departureEffects :=
  departureEffects.mapSingle
    "违反本法规定，医师未按照注册的执业地点、执业类别、执业范围执业的，由县级以上人民政府卫生健康主管部门或者中医药主管部门责令改正，给予警告，没收违法所得，并处一万元以上三万元以下的罚款；情节严重的，责令暂停六个月以上一年以下执业活动直至吊销医师执业证书"

@[norm_projection] def departureProjection : LegalModel.EnumerationProjection departureEffects :=
  departureMapping.statement .penalty "违反本法规定，未按照注册的执业地点、执业类别、执业范围执业的医师"
    (decode := departureMapping.decodeWrapped "违反本法规定，医师未按照注册的执业地点、执业类别、执业范围执业的，")
    (prerequisites := ["未按照注册的执业地点、执业类别、执业范围执业"])
    (proceduralTiming := some "情节严重的，暂停六个月以上一年以下执业活动")
    (quantityConstraint := some "一万元以上三万元以下的罚款")

@[legal_model] def departure : LegalModel (Practice → Departure → Option Nat → FactStatus → Query → FactStatus) :=
  departureSource.literalModel "任一登记维度偏离且违反本法的医师受定额并罚，严重时核暂停或吊销。"
    "违法性含特别许可审查。严重时仅核各选项，不决定裁量结果。"
    (fun p d => review departureEffects.expected
      (p.physician.and (p.practicesMedicine.and (p.violatesLaw.and
        (FactStatus.any [d.place, d.category, d.scope])))))

/-- 第59条第1款。违法行医者须确定为非医师，停止、没收与并罚同时具备依据。 -/
@[legal_source] def unlicensedSource : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_04_076", "2021-08-20"⟩ (.ordinary 59) "1"
    "违反本法规定，非医师行医的，由县级以上人民政府卫生健康主管部门责令停止非法执业活动，没收违法所得和药品、医疗器械，并处违法所得二倍以上十倍以下的罚款，违法所得不足一万元的，按一万元计算。"

@[legal_model] def unlicensedEffects : LegalModel (List Effect) :=
  unlicensedSource.literalModel "违法行医者须确定为非医师，停止、没收与并罚同时具备依据。"
    "药械归属与所得数额外核，身份待定不能按非医师处理。"
    [.healthStop, .actualGain, .drugsAndDevices, .multipleFine 1000000 2 10]

@[legal_model] def unlicensedMapping : LegalModel.EnumerationMapping unlicensedEffects :=
  unlicensedEffects.mapSingle
    "违反本法规定，非医师行医的，由县级以上人民政府卫生健康主管部门责令停止非法执业活动，没收违法所得和药品、医疗器械，并处违法所得二倍以上十倍以下的罚款，违法所得不足一万元的，按一万元计算"

@[norm_projection] def unlicensedProjection : LegalModel.EnumerationProjection unlicensedEffects :=
  unlicensedMapping.statement .penalty "违反本法规定，非医师行医的行为人"
    (decode := unlicensedMapping.decodeWrapped "违反本法规定，非医师行医的，")
    (prerequisites := ["非医师行医"])
    (quantityConstraint := some "违法所得二倍以上十倍以下的罚款；违法所得不足一万元的，按一万元计算")

@[legal_model] def unlicensed : LegalModel (Practice → Option Nat → Query → FactStatus) :=
  unlicensedSource.literalModel "违法行医者须确定为非医师，停止、没收与并罚同时具备依据。"
    "药械归属与所得数额外核，身份待定不能按非医师处理。"
    (fun p gain => review unlicensedEffects.expected
      (p.physician.not.and (p.practicesMedicine.and p.violatesLaw)) gain .undetermined)

/-! ## 各款的三态判据。未列出的处理在本款下没有依据。 -/

theorem exam_status (b s : FactStatus) (q : Query) :
    exam.expected b s q =
    (b.and s).and (match q with
    | .examBan m => .ofBool (decide (12 ≤ m ∧ m ≤ 36))
    | _ => .negated) := by
  cases q <;> simp [exam, examEffects, LawSource.SourceText.literalModel,
    LegalModel.literal, review, matchesQuery, FactStatus.any,
    FactStatus.or_negated]

theorem obtain_status (b : FactStatus) (q : Query) :
    obtain.expected b q =
    b.and (match q with
    | .cancellation => .established
    | .refusal same m => same.and (.ofBool (m == 36))
    | _ => .negated) := by
  cases q <;> simp [obtain, obtainEffects, LawSource.SourceText.literalModel,
    LegalModel.literal, review, matchesQuery, FactStatus.any, FactStatus.negated_or,
    FactStatus.or_negated]

theorem certificate_status (c : CertificateConduct) (g : Option Nat) (s : FactStatus) (q : Query) :
    certificate.expected c g s q =
    (FactStatus.any [c.forgery, c.alteration, c.trading, c.rental, c.lending]).and (match q with
    | .correctionByHealth => .established
    | .revocation => s
    | .fine n => match g with
      | none => if n < 2000000 then .negated else .undetermined
      | some x => .ofBool (decide (2 * max 1000000 x ≤ n ∧ n ≤ 5 * max 1000000 x))
    | .confiscate n => match g with
      | none => .undetermined
      | some x => .ofBool (n == x)
    | _ => .negated) := by
  cases q <;> simp [certificate, certificateEffects, LawSource.SourceText.literalModel,
    LegalModel.literal, review, matchesQuery, FactStatus.any, FactStatus.negated_or,
    FactStatus.or_negated]

theorem departure_status (p : Practice) (d : Departure) (g : Option Nat) (s : FactStatus) (q : Query) :
    departure.expected p d g s q =
    (p.physician.and (p.practicesMedicine.and (p.violatesLaw.and
      (FactStatus.any [d.place, d.category, d.scope])))).and (match q with
    | .correctionByHealth | .correctionByTcm | .warning => .established
    | .revocation => s
    | .suspension m => s.and (.ofBool (decide (6 ≤ m ∧ m ≤ 12)))
    | .fine n => .ofBool (accepts (.band false 10000 30000) n)
    | .confiscate n => match g with
      | none => .undetermined
      | some x => .ofBool (n == x)
    | _ => .negated) := by
  cases q <;> simp [departure, departureEffects, LawSource.SourceText.literalModel,
    LegalModel.literal, review, matchesQuery, FactStatus.any, FactStatus.negated_or,
    FactStatus.or_negated]

theorem unlicensed_status (p : Practice) (g : Option Nat) (q : Query) :
    unlicensed.expected p g q =
    (p.physician.not.and (p.practicesMedicine.and p.violatesLaw)).and (match q with
    | .stop | .drugsAndDevices => .established
    | .fine n => match g with
      | none => if n < 2000000 then .negated else .undetermined
      | some x => .ofBool (decide (2 * max 1000000 x ≤ n ∧ n ≤ 10 * max 1000000 x))
    | .confiscate n => match g with
      | none => .undetermined
      | some x => .ofBool (n == x)
    | _ => .negated) := by
  cases q <;> simp [unlicensed, unlicensedEffects, LawSource.SourceText.literalModel,
    LegalModel.literal, review, matchesQuery, FactStatus.any, FactStatus.negated_or,
    FactStatus.or_negated]

/-! ## 资格限制与处罚分量的充要条件 -/

theorem exam_months_iff (b s : FactStatus) (m : Nat) :
    exam.expected b s (.examBan m) = .established ↔
      (b = .established ∧ s = .established) ∧ 12 ≤ m ∧ m ≤ 36 := by
  simp only [exam_status, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, decide_eq_true_eq]

/-- 不正当取得待核时，发证部门撤销的依据同样待核。 -/
theorem cancellation_status (b : FactStatus) :
    obtain.expected b .cancellation = b := by
  simp [obtain_status, FactStatus.and_established]

theorem corresponding_only (b same : FactStatus) (m : Nat) :
    obtain.expected b (.refusal same m) = .established ↔
      obtain.expected b .cancellation = .established ∧ same = .established ∧ m = 36 := by
  simp [obtain_status, FactStatus.and_established,
    FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff]

/-- 所有五类行为均可触发，严重程度不改变倍数。 -/
theorem certificate_fine_iff (c : CertificateConduct) (s : FactStatus) (g n : Nat) :
    certificate.expected c (some g) s (.fine n) = .established ↔
      (c.forgery = .established ∨ c.alteration = .established ∨ c.trading = .established ∨
       c.rental = .established ∨ c.lending = .established) ∧
      2 * max 1000000 g ≤ n ∧ n ≤ 5 * max 1000000 g := by
  simp [certificate_status, FactStatus.any, FactStatus.or_negated,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

/-- 没收核实得数。任意低于万元的实得数都不能被万元替代。 -/
theorem lending_confiscation (s : FactStatus) (g n : Nat) :
    certificate.expected ⟨.negated, .negated, .negated, .negated, .established⟩
      (some g) s (.confiscate n) = .established ↔ n = g := by
  simp [certificate_status, FactStatus.any, FactStatus.negated_or, FactStatus.or_negated,
    FactStatus.established_and, FactStatus.ofBool_eq_established_iff]

theorem certificate_revocation (c : CertificateConduct) (g : Option Nat) (s : FactStatus) :
    certificate.expected c g s .revocation =
      (certificate.expected c g s .correctionByHealth).and s := by
  simp [certificate_status, FactStatus.any, FactStatus.or_negated,
    FactStatus.and_established]

/-- 定额罚不随所得变化。任一偏离均须在违法且属于医师行医的前提下评价。 -/
theorem departure_fine_iff (p : Practice) (d : Departure) (g : Option Nat) (s : FactStatus)
    (n : Nat) :
    departure.expected p d g s (.fine n) = .established ↔
      (p.physician = .established ∧ p.practicesMedicine = .established ∧
       p.violatesLaw = .established ∧
       (d.place = .established ∨ d.category = .established ∨ d.scope = .established)) ∧
      1000000 ≤ n ∧ n ≤ 3000000 := by
  simp [departure_status, FactStatus.any, FactStatus.or_negated,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, accepts_band]

/-- 只判断是否可选。暂停受月数限制，吊销不要求已先暂停。 -/
theorem serious_options (p : Practice) (d : Departure) (g : Option Nat) (s : FactStatus)
    (m : Nat) :
    departure.expected p d g s (.suspension m) = .established ↔
      (departure.expected p d g s .warning = .established ∧ s = .established) ∧
        6 ≤ m ∧ m ≤ 12 := by
  simp only [departure_status,
    FactStatus.and_established, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, decide_eq_true_eq, and_assoc]

theorem departure_revocation (p : Practice) (d : Departure) (g : Option Nat) (s : FactStatus) :
    departure.expected p d g s .revocation =
      (departure.expected p d g s .warning).and s := by
  simp [departure_status, FactStatus.any, FactStatus.or_negated,
    FactStatus.and_established]

theorem nonphysician_fine_iff (p : Practice) (g n : Nat) :
    unlicensed.expected p (some g) (.fine n) = .established ↔
      (p.physician = .negated ∧ p.practicesMedicine = .established ∧
       p.violatesLaw = .established) ∧
      2 * max 1000000 g ≤ n ∧ n ≤ 10 * max 1000000 g := by
  simp [unlicensed_status,
    FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

/-- 针对同一人同一次执业，不能同时确认第57、59条的罚款。 -/
theorem identity_exclusion (p : Practice) (d : Departure) (s : FactStatus) (g n k : Nat)
    (h : departure.expected p d (some g) s (.fine n) = .established) :
    unlicensed.expected p (some g) (.fine k) = .negated := by
  have hp := ((departure_fine_iff p d (some g) s n).mp h).1.1
  simp only [unlicensed_status, hp,
    FactStatus.not, FactStatus.negated_and]

/-- 同额所得下，只有在超过五倍且不超过十倍的差额段才会仅通过第59条。
比较两个分开核定的场景，不推断同一人应受两次处罚。 -/
theorem higher_band_iff (g n : Nat) (s : FactStatus) :
    (unlicensed.expected ⟨.negated, .established, .established⟩ (some g) (.fine n) =
        .established ∧
      certificate.expected ⟨.negated, .negated, .negated, .negated, .established⟩
        (some g) s (.fine n) ≠ .established) ↔
      5 * max 1000000 g < n ∧ n ≤ 10 * max 1000000 g := by
  rw [nonphysician_fine_iff, Ne, certificate_fine_iff]
  simp only [or_true, true_and]
  omega

/-- 身份待核时，即使行医、违法及范围偏离均已确认，两条也不能替代彼此。 -/
theorem pending_identity (g n : Nat) (s : FactStatus)
    (h : 2 * max 1000000 g ≤ n) (k : n ≤ 3000000) :
    let p : Practice := ⟨.undetermined, .established, .established⟩
    departure.expected p ⟨.negated, .negated, .established⟩ (some g) s (.fine n) =
        .undetermined ∧
      unlicensed.expected p (some g) (.fine n) = .undetermined := by
  have hf : accepts (.band false 10000 30000) n = true := by
    rw [accepts_band]
    omega
  have hm : 2 * max 1000000 g ≤ n ∧ n ≤ 10 * max 1000000 g := by omega
  simp only [unlicensed_status, departure_status, FactStatus.any, hf, decide_eq_true hm]
  exact ⟨rfl, rfl⟩

/-- 违法所得待核时仍可排除低于两万元的方案。 -/
theorem missing_gain (n : Nat) :
    unlicensed.expected ⟨.negated, .established, .established⟩ none (.fine n) =
      if n < 2000000 then .negated else .undetermined := by
  simp only [unlicensed_status, FactStatus.not, FactStatus.established_and]

/-- 比较两种身份下的罚款区间。违法所得超过一万五千元后，两档再无共同金额。 -/
theorem common_fine_iff (g : Nat) (s : FactStatus) :
    (∃ n, departure.expected ⟨.established, .established, .established⟩
        ⟨.negated, .negated, .established⟩ (some g) s (.fine n) = .established ∧
      unlicensed.expected ⟨.negated, .established, .established⟩ (some g) (.fine n) =
        .established) ↔ g ≤ 1500000 := by
  simp only [departure_fine_iff, nonphysician_fine_iff, or_true, true_and]
  constructor
  · rintro ⟨n, hn, hk⟩
    omega
  · intro hg
    exact ⟨2 * max 1000000 g, by omega⟩

/-! ## 按款复核可查询的处理分量
每项独立核对。以违法所得恰为一万元为共同样本，倍数罚和期限各取两端。
同列的选项不表示同时作出，示例金额不限制上面的参数化查询。
-/

@[legal_model] def examQueries : LegalModel (List Query) :=
  examSource.literalModel "严重考试违纪等行为的禁考期限两端。"
    "以整月表示禁考期，两个端点分别查询。"
    [.examBan 12, .examBan 36]

@[legal_model] def examQueryMapping : LegalModel.EnumerationMapping examQueries :=
  examQueries.mapSingle "一年至三年内禁止参加医师资格考试"

example : (examQueryMapping.entries.map (fun e => examProjection.decode e.1)) =
    [some examEffects.expected] ∧
    examQueries.expected.all (fun q =>
      exam.expected .established .established q == .established) = true := by
  exact ⟨by decide +kernel, by decide⟩

@[legal_model] def obtainQueries : LegalModel (List Query) :=
  obtainSource.literalModel "撤销所获证书及三年内不受理相应申请。"
    "对应关系已核定，分别询问撤销和不受理。"
    [.cancellation, .refusal .established 36]

@[legal_model] def obtainQueryMapping : LegalModel.EnumerationMapping obtainQueries :=
  obtainQueries.mapSingle "由发给证书的卫生健康主管部门予以撤销，三年内不受理其相应申请"

example : (obtainQueryMapping.entries.map (fun e => obtainProjection.decode e.1)) =
    [some obtainEffects.expected] ∧
    obtainQueries.expected.all (fun q =>
      obtain.expected .established q == .established) = true := by
  exact ⟨by decide +kernel, by decide⟩

@[legal_model] def certificateQueries : LegalModel (List Query) :=
  certificateSource.literalModel "严重出借执业证书的改正、没收、并罚与吊销。"
    "逐项核对端点，金额示例以违法所得一万元为准，互斥选项分别查询。"
    [.correctionByHealth, .confiscate 1000000, .fine 2000000, .fine 5000000, .revocation]

@[legal_model] def certificateQueryMapping : LegalModel.EnumerationMapping certificateQueries :=
  certificateQueries.mapSingle "由县级以上人民政府卫生健康主管部门责令改正，没收违法所得，并处违法所得二倍以上五倍以下的罚款，违法所得不足一万元的，按一万元计算；情节严重的，吊销医师执业证书"

example : (certificateQueryMapping.entries.map (fun e => certificateProjection.decode e.1)) =
    [some certificateEffects.expected] ∧
    certificateQueries.expected.all (fun q =>
      certificate.expected ⟨.negated, .negated, .negated, .negated, .established⟩
        (some 1000000) .established q == .established) = true := by
  exact ⟨by decide +kernel, by decide⟩

@[legal_model] def departureQueries : LegalModel (List Query) :=
  departureSource.literalModel "严重违法超范围执业时两类主管部门与各项处理。"
    "逐项核对端点，金额示例以违法所得一万元为准，互斥选项分别查询。"
    [.correctionByHealth, .correctionByTcm, .warning, .confiscate 1000000,
      .fine 1000000, .fine 3000000, .suspension 6, .suspension 12, .revocation]

@[legal_model] def departureQueryMapping : LegalModel.EnumerationMapping departureQueries :=
  departureQueries.mapSingle "由县级以上人民政府卫生健康主管部门或者中医药主管部门责令改正，给予警告，没收违法所得，并处一万元以上三万元以下的罚款；情节严重的，责令暂停六个月以上一年以下执业活动直至吊销医师执业证书"

example : (departureQueryMapping.entries.map (fun e => departureProjection.decode e.1)) =
    [some departureEffects.expected] ∧
    departureQueries.expected.all (fun q =>
      departure.expected ⟨.established, .established, .established⟩ ⟨.negated, .negated, .established⟩
        (some 1000000) .established q == .established) = true := by
  exact ⟨by decide +kernel, by decide⟩

@[legal_model] def unlicensedQueries : LegalModel (List Query) :=
  unlicensedSource.literalModel "非医师违法行医的停止、所得和药械没收及并罚。"
    "逐项核对端点，金额示例以违法所得一万元为准，互斥选项分别查询。"
    [.stop, .confiscate 1000000, .drugsAndDevices, .fine 2000000, .fine 10000000]

@[legal_model] def unlicensedQueryMapping : LegalModel.EnumerationMapping unlicensedQueries :=
  unlicensedQueries.mapSingle "由县级以上人民政府卫生健康主管部门责令停止非法执业活动，没收违法所得和药品、医疗器械，并处违法所得二倍以上十倍以下的罚款，违法所得不足一万元的，按一万元计算"

example : (unlicensedQueryMapping.entries.map (fun e => unlicensedProjection.decode e.1)) =
    [some unlicensedEffects.expected] ∧
    unlicensedQueries.expected.all (fun q =>
      unlicensed.expected ⟨.negated, .established, .established⟩ (some 1000000) q == .established) = true := by
  exact ⟨by decide +kernel, by decide⟩

/-! ## 反例与端点回归 -/

-- 禁考期可取一年，相应申请的不受理期不能任取一年。
example : exam.expected .established .established (.examBan 12) = .established ∧
    obtain.expected .established (.refusal .established 12) = .negated ∧
    obtain.expected .established (.refusal .undetermined 36) = .undetermined := by decide

-- 出借所得 9999.99 元。罚款五万元可取，没收一万元不合。
example :
    let check := certificate.expected ⟨.negated, .negated, .negated, .negated, .established⟩
      (some 999999) .undetermined
    check (.fine 5000000) = .established ∧ check (.fine 5000001) = .negated ∧
      check (.confiscate 1000000) = .negated ∧ check .revocation = .undetermined := by decide

-- 非医师违法行医，所得为一万元零一分，两万元已低于下限。
example :
    let check := unlicensed.expected ⟨.negated, .established, .established⟩ (some 1000001)
    check (.fine 2000000) = .negated ∧ check (.fine 2000002) = .established ∧
      check (.fine 10000010) = .established ∧ check .drugsAndDevices = .established ∧
      check .warning = .negated := by decide

-- 偏离地点不能覆盖特别许可或尚未查明的违法性。
example :
    let check := fun v => departure.expected ⟨.established, .established, v⟩
      ⟨.established, .negated, .negated⟩ none .established
    check .negated .warning = .negated ∧ check .undetermined .warning = .undetermined ∧
      check .established .correctionByTcm = .established ∧
      check .established (.suspension 5) = .negated ∧
      check .established (.suspension 12) = .established ∧
      check .established .revocation = .established := by decide

-- 身份已核且所得相同。分界点再加一分，第59条下限超过第57条上限。
example :
    let check := fun g => unlicensed.expected ⟨.negated, .established, .established⟩
      (some g) (.fine 3000000)
    check 1500000 = .established ∧ check 1500001 = .negated ∧
      departure.expected ⟨.established, .established, .established⟩
        ⟨.negated, .negated, .established⟩ (some 1500001) .undetermined
        (.fine 3000000) = .established := by decide

end CnLaw.Semantics.Administrative.Physicians.PracticeSanctions
