import CnLaw.Semantics.Administrative.ExitEntryAndPassport.LegalLiabilityAndDefects
import CnLaw.Kernel.LegalModel.Builders

/-!
# 非法居留拟处罚方案与决定权限

第78条分受罚对象检查整份方案，再依第70、86条区分通常决定权和当场决定权。
金额以分计。罚款与拘留均可输入，便于发现把择一误当并处的方案。
-/

namespace CnLaw.Semantics.Administrative.ExitEntryAndPassport.StayDecision
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Administrative.ExitEntryAndPassport.LegalLiabilityAndDefects

/-- 第78条两款的受罚对象。第二类含其他负有监护责任的人。 -/
@[legal_model, legal_non_action] inductive Recipient where
  | foreigner | guardian
  deriving DecidableEq

/-- none 明示不选该罚种。some 0 是送审的零额或零日方案。 -/
@[legal_model] structure Proposal where
  warning : Bool
  fineFen : Option Nat
  detentionDays : Option Nat
  deriving DecidableEq

/-- 非法居留、情节严重、失职及因果分别核定。周岁和可计罚日数可待查。 -/
@[legal_model] structure Evidence where
  illegalStay : FactStatus
  serious : FactStatus
  days : Option Nat
  age : Option Nat
  neglect : FactStatus
  causedStay : FactStatus

/-- 受罚档次。日额和总额以分计，拘留以日计。 -/
@[legal_model, legal_non_action] inductive Band where
  | ordinary
  | daily (rate cap : Nat)
  | custody (lo hi : Nat)
  | supervision (ageLimit cap : Nat)
  deriving DecidableEq

/-- 第70条的一般权限、机构限额及第86条的程序限额。 -/
@[legal_model, legal_non_action] inductive Jurisdiction where
  | policeOrBorder
  | administration (cap : Nat)
  | borderImmediate (cap : Nat)
  deriving DecidableEq

@[legal_source] def competenceText : LawSource.SourceText where
  provision := ⟨.registered "cn_04_058", "2012-06-30", ArticleId.ordinary 70, "1"⟩
  quotation := "本章规定的行政处罚，除本章另有规定外，由县级以上地方人民政府公安机关或者出入境边防检查机关决定；其中警告或者五千元以下罚款，可以由县级以上地方人民政府公安机关出入境管理机构决定。"

@[legal_model] def competence : LegalModel (List Jurisdiction) :=
  competenceText.literalModel "一般决定权与出入境管理机构的警告或限额罚款权限并存。"
    "本章另有规定时须转查特别规定。" [.policeOrBorder, .administration 500_000]

@[legal_model] def competenceMap : LegalModel.EnumerationMapping competence :=
  competence.mapSingleExplicit
    "本章规定的行政处罚，除本章另有规定外，由县级以上地方人民政府公安机关或者出入境边防检查机关决定；其中警告或者五千元以下罚款，可以由县级以上地方人民政府公安机关出入境管理机构决定"
    [.policeOrBorder, .administration 500_000]

@[norm_projection] def competenceProjection : LegalModel.EnumerationProjection competence :=
  competenceMap.statement .procedure "县级以上地方人民政府公安机关或者出入境边防检查机关；县级以上地方人民政府公安机关出入境管理机构"
    (decode := competenceMap.decodeExact
      "决定本章规定的行政处罚；其中警告或者五千元以下罚款，可以由县级以上地方人民政府公安机关出入境管理机构决定"
      "本章规定的行政处罚，除本章另有规定外，由县级以上地方人民政府公安机关或者出入境边防检查机关决定；其中警告或者五千元以下罚款，可以由县级以上地方人民政府公安机关出入境管理机构决定")
    (prerequisites := ["本章规定的行政处罚，除本章另有规定外"])
    (exceptions := ["本章另有规定"])
    (quantityConstraint := some "五千元以下罚款")

@[legal_source] def residentText : LawSource.SourceText where
  provision := ⟨.registered "cn_04_058", "2012-06-30", ArticleId.ordinary 78, "1"⟩
  quotation := "外国人非法居留的，给予警告；情节严重的，处每非法居留一日五百元，总额不超过一万元的罚款或者五日以上十五日以下拘留。"

@[legal_model] def resident : LegalModel (List Band) :=
  residentText.literalModel "一般档警告，严重档按日封顶罚款与拘留择一。"
    "仅评价外国人本人的法定罚种与幅度。" [.ordinary, .daily 50_000 1_000_000, .custody 5 15]

@[legal_model] def residentMap : LegalModel.EnumerationMapping resident :=
  resident.mapSingleExplicit
    "外国人非法居留的，给予警告；情节严重的，处每非法居留一日五百元，总额不超过一万元的罚款或者五日以上十五日以下拘留"
    [.ordinary, .daily 50_000 1_000_000, .custody 5 15]

@[norm_projection] def residentProjection : LegalModel.EnumerationProjection resident :=
  residentMap.statement .penalty "非法居留的外国人"
    (decode := residentMap.decodeExact
      "给予警告；情节严重的，处每非法居留一日五百元，总额不超过一万元的罚款或者五日以上十五日以下拘留"
      "外国人非法居留的，给予警告；情节严重的，处每非法居留一日五百元，总额不超过一万元的罚款或者五日以上十五日以下拘留")
    (prerequisites := ["外国人非法居留"])
    (proceduralTiming := some "每非法居留一日")
    (quantityConstraint := some "每非法居留一日五百元，总额不超过一万元；或者五日以上十五日以下拘留")

@[legal_source] def supervisorText : LawSource.SourceText where
  provision := ⟨.registered "cn_04_058", "2012-06-30", ArticleId.ordinary 78, "2"⟩
  quotation := "因监护人或者其他负有监护责任的人未尽到监护义务，致使未满十六周岁的外国人非法居留的，对监护人或者其他负有监护责任的人给予警告，可以并处一千元以下罚款。"

@[legal_model] def supervisor : LegalModel (List Band) :=
  supervisorText.literalModel "监护失职致未满十六周岁者非法居留，警告必有，罚款可选。"
    "主体字段表示受罚人，不能据此认定处罚机关。" [.supervision 16 100_000]

@[legal_model] def supervisorMap : LegalModel.EnumerationMapping supervisor :=
  supervisor.mapSingleExplicit
    "因监护人或者其他负有监护责任的人未尽到监护义务，致使未满十六周岁的外国人非法居留的，对监护人或者其他负有监护责任的人给予警告，可以并处一千元以下罚款"
    [.supervision 16 100_000]

@[norm_projection] def supervisorProjection : LegalModel.EnumerationProjection supervisor :=
  supervisorMap.statement .penalty "监护人或者其他负有监护责任的人"
    (decode := supervisorMap.decodeExact
      "给予警告，可以并处一千元以下罚款"
      "因监护人或者其他负有监护责任的人未尽到监护义务，致使未满十六周岁的外国人非法居留的，对监护人或者其他负有监护责任的人给予警告，可以并处一千元以下罚款")
    (prerequisites := ["因监护人或者其他负有监护责任的人未尽到监护义务，致使未满十六周岁的外国人非法居留"])
    (quantityConstraint := some "可以并处一千元以下罚款")

/-- 第78条按款确定方案针对的人。第二款中的外国人是被监护人。 -/
@[legal_model] def residentRecipients : LegalModel (List Recipient) :=
  residentText.literalModel "第一款处罚非法居留的外国人本人。"
    "只列该款的受罚对象。" [.foreigner]

@[legal_model] def residentRecipientsMap : LegalModel.EnumerationMapping residentRecipients :=
  residentRecipients.mapSingleExplicit "外国人" [.foreigner]

@[legal_model] def supervisorRecipients : LegalModel (List Recipient) :=
  supervisorText.literalModel "第二款处罚未尽监护义务并致使非法居留的监护责任人。"
    "以“对”后明列的受罚对象为准，监护责任须另核。" [.guardian]

@[legal_model] def supervisorRecipientsMap : LegalModel.EnumerationMapping supervisorRecipients :=
  supervisorRecipients.mapSingleExplicit "监护人或者其他负有监护责任的人" [.guardian]

@[legal_source] def immediateText : LawSource.SourceText where
  provision := ⟨.registered "cn_04_058", "2012-06-30", ArticleId.ordinary 86, "1"⟩
  quotation := "对违反出境入境管理行为处五百元以下罚款的，出入境边防检查机关可以当场作出处罚决定。"

@[legal_model] def immediate : LegalModel (List Jurisdiction) :=
  immediateText.literalModel "边检机关可对五百元以下罚款当场作出决定。"
    "只检查罚款部分，不推出警告可当场决定或罚款可当场收缴。" [.borderImmediate 50_000]

@[legal_model] def immediateMap : LegalModel.EnumerationMapping immediate :=
  immediate.mapSingleExplicit
    "对违反出境入境管理行为处五百元以下罚款的，出入境边防检查机关可以当场作出处罚决定"
    [.borderImmediate 50_000]

@[norm_projection] def immediateProjection : LegalModel.EnumerationProjection immediate :=
  immediateMap.statement .authority "出入境边防检查机关"
    (decode := immediateMap.decodeExact
      "可以当场作出处罚决定"
      "对违反出境入境管理行为处五百元以下罚款的，出入境边防检查机关可以当场作出处罚决定")
    (prerequisites := ["对违反出境入境管理行为处五百元以下罚款"])
    (quantityConstraint := some "五百元以下罚款")

/-- 未查清日数时仍排除任何日数下都不可能的金额。封顶额单独保留。 -/
@[legal_model] def dailyMatch (rate cap fine : Nat) (days : Option Nat) : FactStatus :=
  match days with
  | some d => .ofBool (decide (0 < fine ∧ fine = min (rate * d) cap))
  | none =>
    if 0 < fine ∧ (fine = cap ∨ (fine < cap ∧ fine % rate = 0)) then .undetermined
    else .negated

/-- 第78条。警告与并罚须落实在同一受罚人的方案中。 -/
@[legal_model] def fits (e : Evidence) (p : Proposal) : Band → FactStatus
  | .ordinary => if p = ⟨true, none, none⟩ then e.serious.not else .negated
  | .daily rate cap =>
    match p with
    | ⟨false, some f, none⟩ => e.serious.and (dailyMatch rate cap f e.days)
    | _ => .negated
  | .custody lo hi =>
    match p with
    | ⟨false, none, some d⟩ => e.serious.and (.ofBool (decide (lo ≤ d ∧ d ≤ hi)))
    | _ => .negated
  | .supervision ageLimit cap =>
    let minor := match e.age with
      | none => FactStatus.undetermined
      | some a => FactStatus.ofBool (decide (a < ageLimit))
    let fineOK := match p.fineFen with
      | none => true
      | some f => decide (0 < f ∧ f ≤ cap)
    if p.warning && p.detentionDays.isNone && fineOK then
      minor.and (e.neglect.and e.causedStay)
    else .negated

@[legal_model] def merits (e : Evidence) (r : Recipient) (p : Proposal) : FactStatus :=
  let bands :=
    (if r ∈ residentRecipients.expected then resident.expected else []) ++
    (if r ∈ supervisorRecipients.expected then supervisor.expected else [])
  e.illegalStay.and (FactStatus.any (bands.map (fits e p)))

/-- 核实本章特别规定与拟决定机关身份，允许身份未定。 -/
@[legal_model] structure Authority where
  special : FactStatus
  countyPlusPolice : FactStatus
  border : FactStatus
  exitEntryOffice : FactStatus

/-- 第70条按分项均在权限内的读法检查警告并处罚款。第86条只审罚款分项。 -/
@[legal_model] def permits (a : Authority) (p : Proposal) : Jurisdiction → FactStatus
  | .policeOrBorder => a.countyPlusPolice.or a.border
  | .administration cap =>
    if p.detentionDays.isSome then .negated
    else match p.fineFen with
    | none => if p.warning then a.exitEntryOffice else .negated
    | some f => a.exitEntryOffice.and (.ofBool (decide (0 < f ∧ f ≤ cap)))
  | .borderImmediate cap =>
    match p.fineFen with
    | none => .negated
    | some f => a.border.and (.ofBool (decide (0 < f ∧ f ≤ cap)))

/-- 三项依次检查方案、含机关权限的通常决定、再含边检当场决定条件的罚款分项。 -/
@[legal_model] structure Review where
  sanction : FactStatus
  decision : FactStatus
  onSiteFine : FactStatus
  deriving DecidableEq

@[legal_model] def review : LegalModel (Evidence → Recipient → Proposal → Authority → Review) :=
  residentText.literalModel
    "先分受罚人核对处罚组合，再检查通常决定机关和边检当场决定罚款的权限。"
    "本章另有规定或特别规定适用性未定时暂停权限判断。未评估一般法减免、执行及救济。"
    (fun e r p a =>
      let valid := merits e r p
      let power := if a.special = .negated then
          FactStatus.any (competence.expected.map (permits a p))
        else .undetermined
      let decision := valid.and power
      ⟨valid, decision, decision.and (FactStatus.any (immediate.expected.map (permits a p)))⟩)
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨supervisorText, .relatedProvision, "第78条第2款另定监护责任人的处罚组合。"⟩,
      ⟨competenceText, .relatedProvision, "第70条限制决定机关。"⟩,
      ⟨immediateText, .relatedProvision, "第86条限于边检当场决定罚款。"⟩])
    (assumptions := ["以下含本数，正额以分表示。警告并处罚款按第70条分项核权。",
      "第86条仅测试罚款分项，不能单凭该分项肯定整份决定的当场权限。"])
    (externalFacts := ["非法居留、严重程度、计罚日数、周岁、监护身份及失职因果、机关身份与特别规定。"])

/-- 本人单罚须同时通过非法居留、严重程度及日罚核算，日数待核也沿用该核算。 -/
theorem fine_status (e : Evidence) (a : Authority) (f : Nat) :
    (review.expected e .foreigner ⟨false, some f, none⟩ a).sanction =
      e.illegalStay.and (e.serious.and (dailyMatch 50_000 1_000_000 f e.days)) := by
  simp [review, LawSource.SourceText.literalModel, LegalModel.literal, merits,
    residentRecipients, supervisorRecipients, resident, fits, FactStatus.any,
    FactStatus.negated_or, FactStatus.or_negated]

/-- 严重档罚款必须为正且与既有第78条模型逐日相符。 -/
theorem fine_iff (e : Evidence) (a : Authority) (d f : Nat) :
    (review.expected { e with days := some d } .foreigner ⟨false, some f, none⟩ a).sanction =
      .established ↔ e.illegalStay = .established ∧ e.serious = .established ∧
        0 < f ∧ f = (art78IllegalStayPenalty.expected d e.age e.neglect).seriousFineFen := by
  rw [fine_status]
  simp [dailyMatch, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, art78IllegalStayPenalty, Nat.min_def]

/-- 即使金额和日数分别合规，第78条也无罚款兼拘留档。 -/
theorem no_combination (e : Evidence) (a : Authority) (r : Recipient) (w : Bool) (f d : Nat) :
    review.expected e r ⟨w, some f, some d⟩ a = ⟨.negated, .negated, .negated⟩ := by
  cases r <;> cases w <;> cases h : e.illegalStay <;>
    cases e <;> simp_all only <;> rfl

/-- 本人方案只能选一种处罚。空方案或同时选择多种时，三项均否，
不因事实待核或机关享有一般权限而改变。第二款的监护责任人不在此限。 -/
theorem foreigner_single_penalty (e : Evidence) (a : Authority) (p : Proposal)
    (h : p.warning.toNat + p.fineFen.isSome.toNat + p.detentionDays.isSome.toNat ≠ 1) :
    review.expected e .foreigner p a = ⟨.negated, .negated, .negated⟩ := by
  rcases p with ⟨w, _ | f, _ | d⟩
  case some.some => exact no_combination e a .foreigner w f d
  all_goals
    cases w <;> try exact False.elim (h rfl)
    cases e with
    | mk illegal serious days age neglect caused => cases illegal <;> rfl

/-- 拘留两端均含，不能脱离情节严重事实。 -/
theorem custody_iff (e : Evidence) (a : Authority) (d : Nat) :
    (review.expected e .foreigner ⟨false, none, some d⟩ a).sanction = .established ↔
      e.illegalStay = .established ∧ e.serious = .established ∧ 5 ≤ d ∧ d ≤ 15 := by
  change e.illegalStay.and (FactStatus.negated.or (FactStatus.negated.or
    ((e.serious.and (.ofBool (decide (5 ≤ d ∧ d ≤ 15)))).or .negated))) = .established ↔ _
  simp [FactStatus.negated_or, FactStatus.or_negated, FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff]

/-- 本章无特别规定时，单处拘留只查一般机关身份。机构身份不改变结果，
一般机关身份待核也不因机构身份已确认而转为肯定。 -/
theorem custody_authority (e : Evidence) (a : Authority) (d : Nat)
    (hs : a.special = .negated) :
    let valid := e.illegalStay.and (e.serious.and (.ofBool (decide (5 ≤ d ∧ d ≤ 15))))
    review.expected e .foreigner ⟨false, none, some d⟩ a =
      ⟨valid, valid.and (a.countyPlusPolice.or a.border), .negated⟩ := by
  simp [review, LawSource.SourceText.literalModel, LegalModel.literal, merits, residentRecipients,
    supervisorRecipients, resident, competence, immediate, fits, permits, FactStatus.any,
    hs, FactStatus.negated_or, FactStatus.or_negated, FactStatus.and_negated]

/-- 第78条第2款逐项保留非法居留、年龄、失职与因果的三值。
缺警告、附拘留或并罚金额不合时，即便事实待核也排除该方案。 -/
theorem guardian_status (e : Evidence) (a : Authority) (p : Proposal) :
    (review.expected e .guardian p a).sanction =
      if p.warning && p.detentionDays.isNone && (match p.fineFen with
        | none => true
        | some f => decide (0 < f ∧ f ≤ 100_000)) then
        e.illegalStay.and ((match e.age with
          | none => FactStatus.undetermined
          | some age => FactStatus.ofBool (decide (age < 16))).and
          (e.neglect.and e.causedStay))
      else .negated := by
  simp [review, LawSource.SourceText.literalModel, LegalModel.literal, merits,
    residentRecipients, supervisorRecipients, supervisor, fits, FactStatus.any,
    FactStatus.or_negated]
  split <;> simp <;> split <;> simp [FactStatus.and_negated]

/-- 不选择并罚仍须警告。日数和严重程度均不决定监护责任。 -/
theorem guardian_iff (e : Evidence) (a : Authority) (age : Nat) (w : Bool) (fine : Option Nat) :
    (review.expected { e with age := some age } .guardian ⟨w, fine, none⟩ a).sanction =
      .established ↔ e.illegalStay = .established ∧ age < 16 ∧ e.neglect = .established ∧
        e.causedStay = .established ∧ w = true ∧
        (∀ f, fine = some f → 0 < f ∧ f ≤ 100_000) := by
  rw [guardian_status]
  cases fine <;> cases w <;>
    simp [FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff,
      and_assoc, and_left_comm, and_comm]
  split <;> simp_all [FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff,
    and_assoc, and_comm]

/-- 第70条按分项核权。警告单处或并罚时，决定权取决于一般机关或机构权限。
第86条另查边检身份与罚款限额，缺少罚款时此路径不成立。 -/
theorem warning_authority (e : Evidence) (r : Recipient) (a : Authority) (fine : Option Nat) :
    let out := review.expected e r ⟨true, fine, none⟩ a
    let office := match fine with
      | none => a.exitEntryOffice
      | some f => a.exitEntryOffice.and (.ofBool (decide (0 < f ∧ f ≤ 500_000)))
    let power := if a.special = .negated then
        (a.countyPlusPolice.or a.border).or office
      else FactStatus.undetermined
    let immediateFine := match fine with
      | none => FactStatus.negated
      | some f => a.border.and (.ofBool (decide (0 < f ∧ f ≤ 50_000)))
    out.decision = out.sanction.and power ∧
      out.onSiteFine = out.decision.and immediateFine := by
  cases fine <;>
    simp [review, LawSource.SourceText.literalModel, LegalModel.literal, competence,
      immediate, permits, FactStatus.any, FactStatus.or_negated]

/-- 对任意事实，特别规定优先。方案已满足时，不能用默认机关覆盖特别规定或其未决状态。 -/
theorem special_priority (e : Evidence) (r : Recipient) (p : Proposal) (a : Authority)
    (hs : a.special ≠ .negated) (hv : merits e r p = .established) :
    (review.expected e r p a).decision = .undetermined ∧
      (review.expected e r p a).onSiteFine ≠ .established := by
  simp only [review, LawSource.SourceText.literalModel, LegalModel.literal, hs, ↓reduceIte, hv, FactStatus.established_and]
  simp [FactStatus.and_eq_established_iff]

/-- 对实际选择的严重档日罚，出入境管理机构的权限止于第十日，边检当场决定止于首日。
零日不会借助两个上限取得授权。 -/
theorem daily_powers (d : Nat) :
    let e : Evidence := ⟨.established, .established, some d, none, .undetermined, .undetermined⟩
    let f := (art78IllegalStayPenalty.expected d none .undetermined).seriousFineFen
    let p : Proposal := ⟨false, some f, none⟩
    let office : Authority := ⟨.negated, .negated, .negated, .established⟩
    let border : Authority := ⟨.negated, .negated, .established, .negated⟩
    ((review.expected e .foreigner p office).decision = .established ↔ 1 ≤ d ∧ d ≤ 10) ∧
    ((review.expected e .foreigner p border).onSiteFine = .established ↔ d = 1) := by
  dsimp only
  simp [review, merits, residentRecipients, supervisorRecipients, resident, competence, immediate, LawSource.SourceText.literalModel,
    LegalModel.literal, art78IllegalStayPenalty, fits, dailyMatch, permits, FactStatus.any,
    FactStatus.negated_or, FactStatus.or_negated,
    FactStatus.established_and, FactStatus.negated_and, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, Nat.min_def]
  split <;> omega

/-- 罚款单项为正时，第70、86条逐项还原既有权限模型。
身份未知也保持原模型的三值结果，特别规定的适用性单独传入。 -/
theorem authority_agreement (e : Evidence) (r : Recipient) (a : Authority) (f : Nat) (hf : 0 < f) :
    let p : Proposal := ⟨false, some f, none⟩
    let out := review.expected e r p a
    out.decision = out.sanction.and (art70PenaltyCompetence.expected
      ⟨a.special, a.countyPlusPolice, a.border, a.exitEntryOffice, false, false, f⟩) ∧
    out.onSiteFine = out.decision.and (art86BorderOnSiteDecision.expected a.border f) := by
  dsimp only
  simp only [review, LawSource.SourceText.literalModel, LegalModel.literal, competence, immediate,
    List.map, permits, FactStatus.any, FactStatus.or_negated, hf, true_and]
  cases a with
  | mk special police border office => cases special <;> exact ⟨rfl, rfl⟩

/-- 日数缺失时，尚可能的罚额恰为一至二十个计罚单位，均保留待核。 -/
theorem pending_days (f : Nat) :
    dailyMatch 50_000 1_000_000 f none =
      if (∃ d : Fin 21, 0 < d.val ∧ f = 50_000 * d.val) then .undetermined else .negated := by
  simp only [dailyMatch]
  split
  · rename_i h
    have hx : ∃ d : Fin 21, 0 < d.val ∧ f = 50_000 * d.val :=
      ⟨⟨f / 50_000, by omega⟩, by simp only; omega⟩
    simp [hx]
  · rename_i h
    have hn : ¬ ∃ d : Fin 21, 0 < d.val ∧ f = 50_000 * d.val := by
      rintro ⟨d, hd, he⟩
      omega
    simp [hn]

/-- 对照读法。若将第70条后句的“或者”限于单一罚种，并要求第86条
覆盖整份决定，警告兼罚款就不能单凭这两处限额授权。保留一般机关权限。 -/
@[legal_model] def singleMeasure : LegalModel (Evidence → Recipient → Proposal → Authority → Review) :=
  competenceText.literalModel
    "在单一罚种读法下，警告并处罚款时只查一般机关，不能凭罚款数额推出整份决定可当场作出。"
    "仅展示合并决定的解释差异，否定值表示该授权路径不成立。"
    (fun e r p a =>
      if p.warning && p.fineFen.isSome then
        let out := review.expected e r p { a with exitEntryOffice := .negated }
        { out with onSiteFine := .negated }
      else review.expected e r p a)
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨supervisorText, .relatedProvision, "监护人警告可以并处罚款。"⟩,
      ⟨immediateText, .relatedProvision, "当场决定条文只明列罚款。"⟩,
      ⟨residentText, .relatedProvision, "本人严重档没有警告并罚组合。"⟩])
    (assumptions := ["仅比较两条能否直接覆盖整份决定，不推断其他程序依据。"])
    (externalFacts := ["沿用第78条事实及机关身份、特别规定核定结果。"])

/-- 任意合法监护并罚额均区分两种第70条读法。边检通常决定权不随读法改变，
而第86条罚款分项仅在五百元以内通过。 -/
theorem combined_scope (f : Nat) (lo : 0 < f) (hi : f ≤ 100_000) :
    let e : Evidence := ⟨.established, .undetermined, none, some 15, .established, .established⟩
    let p : Proposal := ⟨true, some f, none⟩
    let office : Authority := ⟨.negated, .negated, .negated, .established⟩
    let border : Authority := ⟨.negated, .negated, .established, .negated⟩
    (review.expected e .guardian p office).decision = .established ∧
    (singleMeasure.expected e .guardian p office).decision = .negated ∧
    (singleMeasure.expected e .guardian p border).decision = .established ∧
    (singleMeasure.expected e .guardian p border).onSiteFine = .negated ∧
    ((review.expected e .guardian p border).onSiteFine = .established ↔ f ≤ 50_000) := by
  have limit : f ≤ 500_000 := by omega
  simp [singleMeasure, review, LawSource.SourceText.literalModel, LegalModel.literal, merits, residentRecipients, supervisorRecipients,
    supervisor, competence, immediate, List.map, fits, permits, FactStatus.any, lo, hi, limit,
    FactStatus.or_negated, FactStatus.established_and, FactStatus.negated_or, FactStatus.negated_and,
    FactStatus.ofBool]
  cases h : decide (f ≤ 50_000) <;> simp_all

/-- 失职与因果不能互相替代。 -/
theorem causation (s : FactStatus) (a : Authority) :
    let e : Evidence := ⟨.established, .undetermined, none, some 15, .established, s⟩
    (review.expected e .guardian ⟨true, none, none⟩ a).sanction = s := by
  dsimp only
  rw [guardian_status]
  simp [FactStatus.established_and, FactStatus.ofBool]

/-- 本人单处警告精确依赖非法居留与严重性的否定，保留全部三值组合。 -/
theorem warning_status (e : Evidence) (a : Authority) :
    (review.expected e .foreigner ⟨true, none, none⟩ a).sanction =
      e.illegalStay.and e.serious.not := by
  cases e with
  | mk illegal serious days age neglect caused => cases serious <;> rfl

-- 严重档的封顶从第二十日开始。拘留在两端可选，不能与同额罚款合并。
example :
    let e : Evidence := ⟨.established, .established, some 20, none, .undetermined, .undetermined⟩
    let a : Authority := ⟨.negated, .negated, .established, .negated⟩
    let check := fun d => (review.expected e .foreigner ⟨false, none, some d⟩ a).decision
    let cap := fun d => (review.expected { e with days := some d } .foreigner
      ⟨false, some 1_000_000, none⟩ a).decision
    cap 19 = .negated ∧ cap 20 = .established ∧ cap 21 = .established ∧
    check 4 = .negated ∧ check 5 = .established ∧ check 15 = .established ∧ check 16 = .negated ∧
    (review.expected e .foreigner ⟨false, some 1_000_000, some 5⟩ a).decision = .negated := by
  decide

-- 同一机构可决定一般档警告。改为严重档单处五日拘留，须另有一般机关身份。
example :
    let e : Evidence := ⟨.established, .established, some 1, none, .undetermined, .undetermined⟩
    let office : Authority := ⟨.negated, .negated, .negated, .established⟩
    let check := review.expected e .foreigner ⟨false, none, some 5⟩
    review.expected { e with serious := .negated } .foreigner ⟨true, none, none⟩ office =
      ⟨.established, .established, .negated⟩ ∧
    check office = ⟨.established, .negated, .negated⟩ ∧
    check { office with countyPlusPolice := .undetermined } = ⟨.established, .undetermined, .negated⟩ ∧
    check ⟨.negated, .established, .negated, .negated⟩ = ⟨.established, .established, .negated⟩ ∧
    review.expected e .foreigner ⟨true, none, some 5⟩ ⟨.negated, .established, .negated, .negated⟩ =
      ⟨.negated, .negated, .negated⟩ := by
  decide

-- 合成案例。第十日恰到机构权限上限，次日仍可由一般机关决定。
example :
    let e : Evidence := ⟨.established, .established, some 10, none, .undetermined, .undetermined⟩
    let office : Authority := ⟨.negated, .negated, .negated, .established⟩
    let police : Authority := ⟨.negated, .established, .negated, .negated⟩
    let next := review.expected { e with days := some 11 } .foreigner ⟨false, some 550_000, none⟩
    review.expected e .foreigner ⟨false, some 500_000, none⟩ office =
      ⟨.established, .established, .negated⟩ ∧
    (next office).decision = .negated ∧ (next police).decision = .established ∧
    (review.expected e .foreigner ⟨false, some 500_001, none⟩ police).sanction = .negated := by
  decide

-- 严重性未定不能默认一般档。未知日数可排除非整倍数，不能排除封顶金额。
example :
    let e : Evidence := ⟨.established, .undetermined, none, none, .established, .established⟩
    let a : Authority := ⟨.negated, .negated, .established, .negated⟩
    let warn : Proposal := ⟨true, none, none⟩
    review.expected e .foreigner warn a = ⟨.undetermined, .undetermined, .negated⟩ ∧
    review.expected { e with serious := .negated } .foreigner warn a =
      ⟨.established, .established, .negated⟩ ∧
    (review.expected e .guardian warn a).sanction = .undetermined ∧
    (review.expected e .foreigner ⟨false, some 50_001, none⟩ a).sanction = .negated ∧
    (review.expected e .foreigner ⟨false, some 1_000_000, none⟩ a).sanction = .undetermined := by
  decide

-- 15周岁、警告并罚500元。失职、因果任一待核且另一项未否定时，三项均待核。
example (n c : FactStatus) :
    let e : Evidence := ⟨.established, .undetermined, none, some 15, n, c⟩
    let a : Authority := ⟨.negated, .negated, .established, .negated⟩
    review.expected e .guardian ⟨true, some 50_000, none⟩ a =
      ⟨n.and c, n.and c, n.and c⟩ := by
  cases n <;> cases c <;> rfl

-- 同一事实下，警告并罚只适用于监护责任人。因果或机关身份待核只影响相应层次。
example :
    let e : Evidence := ⟨.established, .established, some 1, some 15, .established, .established⟩
    let p : Proposal := ⟨true, some 50_000, none⟩
    let a : Authority := ⟨.negated, .negated, .established, .negated⟩
    review.expected e .foreigner p a = ⟨.negated, .negated, .negated⟩ ∧
    review.expected e .guardian p a = ⟨.established, .established, .established⟩ ∧
    review.expected { e with causedStay := .undetermined } .guardian p a =
      ⟨.undetermined, .undetermined, .undetermined⟩ ∧
    review.expected e .guardian p { a with border := .undetermined } =
      ⟨.established, .undetermined, .undetermined⟩ := by
  decide

-- 监护责任人必须受警告。多一分、满十六岁、缺警告各自足以排除该方案。
example :
    let e : Evidence := ⟨.established, .negated, none, some 15, .established, .established⟩
    let a : Authority := ⟨.negated, .negated, .established, .negated⟩
    let check := fun x w f => review.expected x .guardian ⟨w, some f, none⟩ a
    check e true 50_000 = ⟨.established, .established, .established⟩ ∧
    check e true 50_001 = ⟨.established, .established, .negated⟩ ∧
    (check e true 100_001).sanction = .negated ∧
    (check e false 50_000).sanction = .negated ∧
    (check { e with age := some 16 } true 50_000).sanction = .negated := by
  decide

end CnLaw.Semantics.Administrative.ExitEntryAndPassport.StayDecision
