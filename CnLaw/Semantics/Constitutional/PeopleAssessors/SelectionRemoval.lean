import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国人民陪审员法》（2018-04-27 施行）选任与免职
https://www.court.gov.cn/shenpan/xiangqing/94492.html

第5至7条查同一公民，第8至11条分别按同院、同批次核人数和程序，
第13条查拟定任期，第27条第1款复用任职禁限。各问独立，不推断已任免。
事实未核定或证据相互抵触时填未定，计数以核定人数为单位。
-/
namespace CnLaw.Semantics.PeopleAssessors.SelectionRemoval
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

@[legal_auxiliary "三值析取的肯定条件"]
private theorem eitherYes (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "三值否定的肯定条件"]
private theorem negativeYes (x : FactStatus) :
    x.not = .established ↔ x = .negated := by cases x <;> decide

@[legal_auxiliary "将三值证据按清单作析取"]
private def anyEvidence {α : Type} (xs : List α) (f : α → FactStatus) :=
  xs.foldr (fun x rest => (f x).or rest) FactStatus.negated

@[legal_auxiliary "清单析取成立恰有肯定见证"]
private theorem anyYes {α : Type} (xs : List α) (f : α → FactStatus) :
    anyEvidence xs f = .established ↔ ∃ x ∈ xs, f x = .established := by
  induction xs with
  | nil => simp [anyEvidence]
  | cons x xs ih =>
    change (f x).or (anyEvidence xs f) = _ ↔ _
    simp [eitherYes, ih]

/-! ## 第5条。学历一般要求与第一款分开。 -/
@[legal_model, legal_non_action] inductive Character where
  | lawful | good | fair
  deriving DecidableEq

@[legal_model] def traits : LegalModel (List Character) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 5 "1.3"
         "遵纪守法、品行良好、公道正派"
     methods := [.literal]
     conclusion := "三项品行要求同时核查。"
     scopeNote := "仅列本项所涉类别，具体身份另核。" },
   [.lawful, .good, .fair]⟩

@[legal_model] def traitsTerms : LegalModel.EnumerationMapping traits where
  entries := [("遵纪守法", [.lawful]),
              ("品行良好", [.good]),
              ("公道正派", [.fair])]

@[legal_model] structure Citizen where
  supportsConstitution : FactStatus
  character : Character → FactStatus
  physicallyFit : FactStatus

@[legal_model] def positive : LegalModel (Citizen → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 5 "1"
         "公民担任人民陪审员，应当具备下列条件："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 5 "1.1"
         "（一）拥护中华人民共和国宪法；", .relatedProvision, "拥护宪法。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 5 "1.2"
         "（二）年满二十八周岁；", .relatedProvision, "实足周岁含本数。"⟩,
       ⟨traits.reading.source, .relatedProvision, "三项并取。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 5 "1.4"
         "（四）具有正常履行职责的身体条件。", .relatedProvision, "正常履职的身体条件。"⟩]
     conclusion := "四项均须具备，年龄不明时其他确定不符的要件仍可否定合取。"
     scopeNote := "限公民，单查第一款。"
     externalFacts := ["已满周岁数、拥护宪法、品行和身体条件。"] },
   fun c age =>
     let years := match age with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (28 ≤ n))
     years.and (c.supportsConstitution.and
       ((FactStatus.all (traits.expected.map c.character)).and c.physicallyFit))⟩

theorem assessor_positive_iff (c : Citizen) (n : Nat) :
    positive.expected c (some n) = .established ↔
      27 < n ∧ c.supportsConstitution = .established ∧
      (∀ t, c.character t = .established) ∧ c.physicallyFit = .established := by
  have eq : (FactStatus.all (traits.expected.map c.character) = .established) ↔
      ∀ t, c.character t = .established := by
    rw [FactStatus.all_eq_established_iff]
    constructor
    · intro h t
      exact h _ (List.mem_map.mpr ⟨t, by cases t <;> simp [traits], rfl⟩)
    · intro h x hx
      obtain ⟨t, _, rfl⟩ := List.mem_map.mp hx
      exact h t
  simp only [positive, FactStatus.and_eq_established_iff, eq]
  by_cases h : 28 ≤ n
  · simp [h, FactStatus.ofBool, show 27 < n by omega]
  · simp [h, FactStatus.ofBool, show ¬ 27 < n by omega]

theorem assessor_age_edges (c : Citizen) :
    positive.expected c (some 27) = .negated ∧
    positive.expected c (some 28) = positive.expected c (some 29) ∧
    positive.expected c none = FactStatus.undetermined.and (positive.expected c (some 28)) := by
  let x := c.supportsConstitution.and
    ((FactStatus.all (traits.expected.map c.character)).and c.physicallyFit)
  change _ ∧ _ ∧ FactStatus.undetermined.and x = FactStatus.undetermined.and (.and .established x)
  cases x <;> exact ⟨rfl, rfl, rfl⟩

@[legal_model] def education : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 5 "2"
         "担任人民陪审员，一般应当具有高中以上文化程度。"
     methods := [.literal]
     conclusion := "达到高中即满足通常要求，未达到时留待核查例外。"
     scopeNote := "只问文化程度能否直接通过，不自行创设例外。"
     externalFacts := ["是否高中以上，含高中。"] },
   fun high => if high = .established then .established else .undetermined⟩

/-! ## 第6、7条。职务与其他禁任情形可以并存。 -/
@[legal_model, legal_non_action] inductive Staff where
  | supervision | court | procuratorate | police | security | justice
  deriving DecidableEq

@[legal_model] def offices : LegalModel (List Staff) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 6 "1.1"
         "监察委员会、人民法院、人民检察院、公安机关、国家安全机关、司法行政机关"
     methods := [.literal]
     conclusion := "工作人员身份适用于所列六类机关，人大常委会另查成员身份。"
     scopeNote := "仅列本项所涉类别，具体身份另核。" },
   [.supervision, .court, .procuratorate, .police, .security, .justice]⟩

@[legal_model] def officesTerms : LegalModel.EnumerationMapping offices where
  entries := [("监察委员会", [.supervision]),
              ("人民法院", [.court]),
              ("人民检察院", [.procuratorate]),
              ("公安机关", [.police]),
              ("国家安全机关", [.security]),
              ("司法行政机关", [.justice])]

@[legal_model, legal_organization_use] def officeRefs : OrganizationReferences officesTerms :=
  ⟨fun
    | .supervision => some (.organizationType supervisionType)
    | .court => some (.organizationType peopleCourtType)
    | .procuratorate => some (.organizationType peopleProcuratorateType)
    | .police => some (.organizationType publicSecurityType)
    | .security | .justice => none⟩

@[legal_model, legal_non_action] inductive Profession where
  | lawyer | notary | arbitrator | localLegalWorker
  deriving DecidableEq

@[legal_model] def professions : LegalModel (List Profession) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 6 "1.2"
         "律师、公证员、仲裁员、基层法律服务工作者"
     methods := [.literal]
     conclusion := "任一所列职业即命中第二项。"
     scopeNote := "仅列本项所涉类别，具体身份另核。" },
   [.lawyer, .notary, .arbitrator, .localLegalWorker]⟩

@[legal_model] def professionsTerms : LegalModel.EnumerationMapping professions where
  entries := [("律师", [.lawyer]),
              ("公证员", [.notary]),
              ("仲裁员", [.arbitrator]),
              ("基层法律服务工作者", [.localLegalWorker])]

@[legal_model] structure Occupation where
  standingMember : FactStatus
  staff : Staff → FactStatus
  profession : Profession → FactStatus
  otherUnsuitableByOffice : FactStatus

@[legal_model] def incompatible : LegalModel (Occupation → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 6 "1"
         "下列人员不能担任人民陪审员："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 6 "1.1"
         "（一）人民代表大会常务委员会的组成人员，监察委员会、人民法院、人民检察院、公安机关、国家安全机关、司法行政机关的工作人员；", .relatedProvision, "常委会成员与各机关工作人员分查。"⟩,
       ⟨professions.reading.source, .relatedProvision, "列举职业。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 6 "1.3"
         "（三）其他因职务原因不适宜担任人民陪审员的人员。", .relatedProvision, "其他职务原因须达到不适宜程度。"⟩]
     conclusion := "任何一类身份成立即不能担任。"
     scopeNote := "不把常委会全体工作人员当成组成人员。"
     externalFacts := ["各项身份及其他职务不适宜性。"] },
   fun o => o.standingMember.or ((anyEvidence offices.expected o.staff).or
     ((anyEvidence professions.expected o.profession).or o.otherUnsuitableByOffice))⟩

theorem assessor_occupation_iff (o : Occupation) :
    incompatible.expected o = .established ↔
      o.standingMember = .established ∨ (∃ s, o.staff s = .established) ∨
      (∃ p, o.profession p = .established) ∨ o.otherUnsuitableByOffice = .established := by
  have hs (s : Staff) : s ∈ offices.expected := by cases s <;> simp [offices]
  have hp (p : Profession) : p ∈ professions.expected := by cases p <;> simp [professions]
  simp [incompatible, eitherYes, anyYes, hs, hp]

@[legal_auxiliary "清单析取为否恰在清单中每项均明确为否时"]
private theorem anyNo {α : Type} (xs : List α) (f : α → FactStatus) :
    anyEvidence xs f = .negated ↔ ∀ x ∈ xs, f x = .negated := by
  induction xs with
  | nil => simp [anyEvidence]
  | cons x xs ih =>
    change (f x).or (anyEvidence xs f) = _ ↔ _
    simp [FactStatus.or_eq_negated_iff, ih]

theorem assessor_occupation_negated_iff (o : Occupation) :
    incompatible.expected o = .negated ↔
      o.standingMember = .negated ∧ (∀ s, o.staff s = .negated) ∧
      (∀ p, o.profession p = .negated) ∧ o.otherUnsuitableByOffice = .negated := by
  have hs (s : Staff) : s ∈ offices.expected := by cases s <;> simp [offices]
  have hp (p : Profession) : p ∈ professions.expected := by cases p <;> simp [professions]
  simp [incompatible, FactStatus.or_eq_negated_iff, anyNo, hs, hp]

@[legal_model, legal_non_action] inductive Licence where
  | lawyer | notary
  deriving DecidableEq

@[legal_model] def licences : LegalModel (List Licence) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1.3"
         "律师、公证员"
     methods := [.literal]
     conclusion := "两类执业证书中任一被吊销即可。"
     scopeNote := "仅列本项所涉类别，具体身份另核。" },
   [.lawyer, .notary]⟩

@[legal_model] def licencesTerms : LegalModel.EnumerationMapping licences where
  entries := [("律师", [.lawyer]),
              ("公证员", [.notary])]

@[legal_model] structure History where
  criminalPenalty : FactStatus
  dismissedFromPublicOffice : FactStatus
  revoked : Licence → FactStatus
  dishonestDebtorListed : FactStatus
  disciplinaryRemoval : FactStatus
  otherSeriousBreach : FactStatus
  possibleCredibilityImpact : FactStatus

@[legal_model] def disqualified : LegalModel (History → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1"
         "有下列情形之一的，不得担任人民陪审员："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1.1"
         "（一）受过刑事处罚的；", .relatedProvision, "刑事处罚。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1.2"
         "（二）被开除公职的；", .relatedProvision, "开除公职。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1.3"
         "（三）被吊销律师、公证员执业证书的；", .relatedProvision, "吊销执业证书。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1.4"
         "（四）被纳入失信被执行人名单的；", .relatedProvision, "失信被执行人名单。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1.5"
         "（五）因受惩戒被免除人民陪审员职务的；", .relatedProvision, "惩戒性免职。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 7 "1.6"
         "（六）其他有严重违法违纪行为，可能影响司法公信的。", .relatedProvision, "严重性与可能影响并取。"⟩]
     conclusion := "六项择一，末项须同时满足两要件。"
     scopeNote := "不从一般失信或普通辞职推定禁任。"
     externalFacts := ["处罚、处分、吊证、名单状态、免职原因、违法违纪程度和公信风险。"] },
   fun h => h.criminalPenalty.or (h.dismissedFromPublicOffice.or
     ((anyEvidence licences.expected h.revoked).or (h.dishonestDebtorListed.or
       (h.disciplinaryRemoval.or (h.otherSeriousBreach.and h.possibleCredibilityImpact)))))⟩

theorem assessor_history_iff (h : History) :
    disqualified.expected h = .established ↔
      h.criminalPenalty = .established ∨ h.dismissedFromPublicOffice = .established ∨
      (∃ l, h.revoked l = .established) ∨ h.dishonestDebtorListed = .established ∨
      h.disciplinaryRemoval = .established ∨
      h.otherSeriousBreach = .established ∧ h.possibleCredibilityImpact = .established := by
  have hl (l : Licence) : l ∈ licences.expected := by cases l <;> simp [licences]
  simp [disqualified, eitherYes, anyYes, hl, FactStatus.and_eq_established_iff]

theorem assessor_history_negated_iff (h : History) :
    disqualified.expected h = .negated ↔
      h.criminalPenalty = .negated ∧ h.dismissedFromPublicOffice = .negated ∧
      (∀ l, h.revoked l = .negated) ∧ h.dishonestDebtorListed = .negated ∧
      h.disciplinaryRemoval = .negated ∧
      (h.otherSeriousBreach = .negated ∨ h.possibleCredibilityImpact = .negated) := by
  have hl (l : Licence) : l ∈ licences.expected := by cases l <;> simp [licences]
  have no (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp [disqualified, FactStatus.or_eq_negated_iff, anyNo, hl, no]

/-- 仅问公民能否按通常条件通过第5至7条审查。 -/
@[legal_model] def screening : LegalModel
    (Citizen → Option Nat → FactStatus → Occupation → History → FactStatus) :=
  ⟨{ source := positive.reading.source
     methods := [.systematic]
     supporting := [
       ⟨education.reading.source, .relatedProvision, "一般文化程度。"⟩,
       ⟨incompatible.reading.source, .relatedProvision, "身份限制。"⟩,
       ⟨disqualified.reading.source, .relatedProvision, "禁任情形。"⟩]
     conclusion := "积极条件具备且两类障碍均排除，才可按通常标准通过。"
     scopeNote := "不判断是否已被选中或任命。"
     externalFacts := ["同一公民同一审查时点的各项事实。"] },
   fun c n high o h => (positive.expected c n).and ((education.expected high).and
     (incompatible.expected o).not) |>.and (disqualified.expected h).not⟩

theorem assessor_screening_iff (c : Citizen) (n : Option Nat) (e : FactStatus)
    (o : Occupation) (h : History) :
    screening.expected c n e o h = .established ↔
      (positive.expected c n = .established ∧ e = .established ∧
        incompatible.expected o = .negated) ∧ disqualified.expected h = .negated := by
  cases e <;> simp [screening, education, FactStatus.and_eq_established_iff, negativeYes]

/-- 通常审查的通过条件直接取自公民、年龄、学历、身份及禁任事实。 -/
theorem assessor_screening_raw_iff (c : Citizen) (n : Option Nat) (e : FactStatus)
    (o : Occupation) (h : History) :
    screening.expected c n e o h = .established ↔
      (∃ age, n = some age ∧ 27 < age) ∧ c.supportsConstitution = .established ∧
      (∀ t, c.character t = .established) ∧ c.physicallyFit = .established ∧
      e = .established ∧ o.standingMember = .negated ∧ (∀ s, o.staff s = .negated) ∧
      (∀ p, o.profession p = .negated) ∧ o.otherUnsuitableByOffice = .negated ∧
      h.criminalPenalty = .negated ∧ h.dismissedFromPublicOffice = .negated ∧
      (∀ l, h.revoked l = .negated) ∧ h.dishonestDebtorListed = .negated ∧
      h.disciplinaryRemoval = .negated ∧
      (h.otherSeriousBreach = .negated ∨ h.possibleCredibilityImpact = .negated) := by
  rw [assessor_screening_iff, assessor_occupation_negated_iff, assessor_history_negated_iff]
  cases n with
  | none => simp [positive, FactStatus.and_eq_established_iff]
  | some age => simp [assessor_positive_iff, and_assoc]

/-- 身份均未证实且至少一项待核时，其他条件齐备也只能待核。 -/
theorem assessor_screening_occupation_pending (c : Citizen) (n : Option Nat)
    (o : Occupation) (h : History) (ok : positive.expected c n = .established)
    (clear : disqualified.expected h = .negated)
    (absent : o.standingMember ≠ .established ∧ (∀ s, o.staff s ≠ .established) ∧
      (∀ p, o.profession p ≠ .established) ∧ o.otherUnsuitableByOffice ≠ .established)
    (pending : o.standingMember = .undetermined ∨ (∃ s, o.staff s = .undetermined) ∨
      (∃ p, o.profession p = .undetermined) ∨ o.otherUnsuitableByOffice = .undetermined) :
    incompatible.expected o = .undetermined ∧
      screening.expected c n .established o h = .undetermined := by
  have u : incompatible.expected o = .undetermined := by
    cases ho : incompatible.expected o with
    | established =>
      rw [assessor_occupation_iff] at ho
      rcases ho with a | ⟨s, a⟩ | ⟨p, a⟩ | a
      · exact (absent.1 a).elim
      · exact (absent.2.1 s a).elim
      · exact (absent.2.2.1 p a).elim
      · exact (absent.2.2.2 a).elim
    | negated =>
      obtain ⟨m, staff, prof, other⟩ := (assessor_occupation_negated_iff o).mp ho
      simp [m, staff, prof, other] at pending
    | undetermined => rfl
  refine ⟨u, ?_⟩
  simp only [screening, ok, clear, u]
  rfl

theorem assessor_education_open (c : Citizen) (n : Option Nat) (o : Occupation) (h : History)
    (ok : screening.expected c n .established o h = .established) :
    screening.expected c n .negated o h = .undetermined := by
  obtain ⟨⟨a, _, b⟩, d⟩ := (assessor_screening_iff ..).mp ok
  simp only [screening, a, b, d]
  rfl

/-! ## 名额、初选、复选与申请推荐人数。人数均为已核定的非负整数。 -/
@[legal_model] def quota : LegalModel (Nat → Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 8 "2"
         "人民陪审员的名额数不低于本院法官数的三倍。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 8 "1"
         "人民陪审员的名额，由基层人民法院根据审判案件的需要，提请同级人民代表大会常务委员会确定。", .relatedProvision, "依需要提请，随后确定。"⟩]
     conclusion := "三倍含本数，人数达标不能替代法定提请和确定。"
     scopeNote := "核对有对应同级人大的基层法院名额方案。"
     externalFacts := ["本院法官数、名额数、基层法院根据案件需要提请、同级人大常委会随后确定。"] },
   fun judges seats proposal decision =>
     if 3 * judges ≤ seats then proposal.and decision else .negated⟩

theorem assessor_quota_iff (j q : Nat) (p d : FactStatus) :
    quota.expected j q p d = .established ↔
      j + j + j ≤ q ∧ p = .established ∧ d = .established := by
  simp only [quota]
  split <;> simp [FactStatus.and_eq_established_iff] <;> omega

theorem assessor_quota_edges (j : Nat) (hj : 0 < j) (p d : FactStatus) :
    quota.expected j (3*j-1) p d = .negated ∧
    quota.expected j (3*j) p d = p.and d ∧
    quota.expected j (3*j+1) p d = p.and d := by
  simp [quota, show ¬ 3*j ≤ 3*j-1 by omega]

/-- 同一批次的初选手续。审查和征求意见都在抽选后，征求不等于同意。 -/
@[legal_model] structure FirstDraw where
  justiceWithCourtAndPolice : FactStatus
  randomFromResidentRoll : FactStatus
  reviewedAfterDraw : FactStatus
  consultedAfterDraw : FactStatus

@[legal_model] def initial : LegalModel (Nat → Nat → FirstDraw → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 9 "1"
         "司法行政机关会同基层人民法院、公安机关，从辖区内的常住居民名单中随机抽选拟任命人民陪审员数五倍以上的人员作为人民陪审员候选人，对人民陪审员候选人进行资格审查，征求候选人意见。"
     methods := [.literal]
     conclusion := "以拟任命数为基数，达到五倍仍须查会同、名单随机性和抽选后手续。"
     scopeNote := "限初次抽选，尚未确定人选。"
     externalFacts := ["拟任命数、抽出人数、司法行政机关会同基层法院和公安机关、辖区常住居民名单随机抽选及后续审查和征求意见。"] },
   fun planned drawn f =>
     if 5 * planned ≤ drawn then
       f.justiceWithCourtAndPolice.and (f.randomFromResidentRoll.and
         (f.reviewedAfterDraw.and f.consultedAfterDraw))
     else .negated⟩

theorem assessor_initial_iff (n k : Nat) (f : FirstDraw) :
    initial.expected n k f = .established ↔
      n+n+n+n+n ≤ k ∧ f.justiceWithCourtAndPolice = .established ∧
      f.randomFromResidentRoll = .established ∧ f.reviewedAfterDraw = .established ∧
      f.consultedAfterDraw = .established := by
  simp only [initial]
  split <;> simp [FactStatus.and_eq_established_iff] <;> omega

theorem assessor_initial_edges (n : Nat) (hn : 0 < n) (f : FirstDraw) :
    initial.expected n (5*n-1) f = .negated ∧
    initial.expected n (5*n) f = initial.expected n (5*n+1) f := by
  simp [initial, show ¬ 5*n ≤ 5*n-1 by omega]

/-- 第二次随机抽选及提请。每一项均针对上述批次。 -/
@[legal_model] structure FinalDraw where
  justiceWithCourt : FactStatus
  randomFromPassedList : FactStatus
  presidentSubmittedAfter : FactStatus

@[legal_model] def randomRoute : LegalModel (Nat → Nat → FirstDraw → FinalDraw → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 10 "1"
         "司法行政机关会同基层人民法院，从通过资格审查的人民陪审员候选人名单中随机抽选确定人民陪审员人选，由基层人民法院院长提请同级人民代表大会常务委员会任命。"
     methods := [.literal, .systematic]
     supporting := [⟨initial.reading.source, .relatedProvision, "衔接初选。"⟩]
     conclusion := "初选后再由司法行政机关会同基层法院从审查通过名单随机抽选，再由院长提请。"
     scopeNote := "至向同级人大常委会提请任命为止，不判断任命结果。"
     externalFacts := ["复选会同主体、抽选方法和名单、基层法院院长随后向同级人大常委会提请。"] },
   fun n k f g => (initial.expected n k f).and (g.justiceWithCourt.and
     (g.randomFromPassedList.and g.presidentSubmittedAfter))⟩

theorem assessor_second_draw_iff (n k : Nat) (f : FirstDraw) (g : FinalDraw) :
    randomRoute.expected n k f g = .established ↔
      initial.expected n k f = .established ∧ g.justiceWithCourt = .established ∧
      g.randomFromPassedList = .established ∧ g.presidentSubmittedAfter = .established := by
  simp only [randomRoute, FactStatus.and_eq_established_iff]

/-- 合计按前款产生的不同人员，避免兼有申请和推荐者重复计数。 -/
@[legal_model] def specialCap : LegalModel (Nat → Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 11 "2"
         "依照前款规定产生的人民陪审员，不得超过人民陪审员名额数的五分之一。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 11 "1"
         "因审判活动需要，可以通过个人申请和所在单位、户籍所在地或者经常居住地的基层群众性自治组织、人民团体推荐的方式产生人民陪审员候选人，经司法行政机关会同基层人民法院、公安机关进行资格审查，确定人民陪审员人选，由基层人民法院院长提请同级人民代表大会常务委员会任命。", .relatedProvision, "界定前款途径的人员。"⟩]
     conclusion := "以名额数为分母，合计人数的五倍不大于名额数，等号通过。"
     scopeNote := "仅核总量，零名额无比例结论，不判断第一款程序。"
     externalFacts := ["名额数及依前款产生的人民陪审员去重人数。"] },
   fun seats count => if seats = 0 then .undetermined
     else .ofBool (decide (5 * count ≤ seats))⟩

theorem assessor_fifth_iff (q k : Nat) :
    specialCap.expected q k = .established ↔ 0 < q ∧ k ≤ q / 5 := by
  by_cases z : q = 0
  · simp [specialCap, z]
  by_cases h : 5*k ≤ q
  · simp [specialCap, z, h, FactStatus.ofBool] <;> omega
  · simp [specialCap, z, h, FactStatus.ofBool] <;> omega

theorem assessor_fifth_edges (k : Nat) (hk : 0 < k) :
    specialCap.expected (5*k-1) k = .negated ∧
    specialCap.expected (5*k) k = .established ∧
    specialCap.expected (5*k+1) k = .established ∧
    specialCap.expected 0 k = .undetermined := by
  simp [specialCap, show 5*k-1 ≠ 0 by omega, show 5*k ≠ 0 by omega,
    show ¬ 5*k ≤ 5*k-1 by omega, FactStatus.ofBool] <;> omega

example : specialCap.expected 0 0 = .undetermined ∧
    specialCap.expected 4 0 = .established ∧ specialCap.expected 4 1 = .negated := by decide

/-! ## 第13条。核拟定的整年任期，不从日期推算届满日。 -/
@[legal_model] def tenure : LegalModel (Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 13 "1"
         "人民陪审员的任期为五年，一般不得连任。"
     methods := [.literal]
     conclusion := "任期恰为五年。连任或是否连任待核时，不直接认可该方案。"
     scopeNote := "仅判能否按一般规则通过，例外资格和个案履职另查。"
     externalFacts := ["拟定年数、是否连任。"] },
   fun years consecutive => if years = 5 then
     (if consecutive = .negated then .established else .undetermined) else .negated⟩

theorem assessor_term_iff (y : Nat) (c : FactStatus) :
    (tenure.expected y c = .established ↔ y = 5 ∧ c = .negated) ∧
    (tenure.expected y c = .undetermined ↔ y = 5 ∧ c ≠ .negated) := by
  by_cases h : y = 5 <;> cases c <;> simp [tenure, h]

theorem assessor_term_edges (c : FactStatus) :
    tenure.expected 4 c = .negated ∧ tenure.expected 5 c ≠ .negated ∧
    tenure.expected 6 c = .negated := by cases c <;> decide

/-! ## 第27条第1款。四项分别查证，不得以一项的查证补另一项。 -/
@[legal_model] structure Conduct where
  personalRequest : FactStatus
  properReason : FactStatus
  refused : FactStatus
  justifiedRefusal : FactStatus
  disruption : FactStatus
  trialRuleBreach : FactStatus
  malpractice : FactStatus
  causedWrongDecision : FactStatus
  causedOtherSeriousResult : FactStatus

/-- 四项依条文顺序。可分别承载事由事实或对应查证手续。 -/
@[legal_model] structure Grounds where
  resignation : FactStatus
  barred : FactStatus
  refusal : FactStatus
  abuse : FactStatus

@[legal_model] def grounds : LegalModel (Occupation → History → Conduct → Grounds) :=
  ⟨{ source := .inEdition ⟨"cn_02_044", "2018-04-27"⟩ 27 "1"
         "人民陪审员有下列情形之一，经所在基层人民法院会同司法行政机关查证属实的，由院长提请同级人民代表大会常务委员会免除其人民陪审员职务："
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 27 "1.1"
         "（一）本人因正当理由申请辞去人民陪审员职务的；", .relatedProvision, "本人申请与正当理由并取。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 27 "1.2"
         "（二）具有本法第六条、第七条所列情形之一的；", .relatedProvision, "任一禁限。"⟩,
       ⟨incompatible.reading.source, .relatedProvision, "第六条的身份。"⟩,
       ⟨disqualified.reading.source, .relatedProvision, "第七条的情形。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 27 "1.3"
         "（三）无正当理由，拒绝参加审判活动，影响审判工作正常进行的；", .relatedProvision, "拒绝须无正当理由且影响工作。"⟩,
       ⟨.inEdition ⟨"cn_02_044", "2018-04-27"⟩ 27 "1.4"
         "（四）违反与审判工作有关的法律及相关规定，徇私舞弊，造成错误裁判或者其他严重后果的。", .relatedProvision, "违反规定、徇私舞弊及所致后果并取。"⟩]
     conclusion := "分别计算四项，第二项转引两条，第四项结果二择一。"
     scopeNote := "限在任人民陪审员。既往惩戒免职不含本次待决事项。"
     externalFacts := ["本人辞职申请和理由、职务及既往记录、拒绝参审及理由和影响、违反审判规定及徇私舞弊与后果因果关系。"] },
   fun o h c => ⟨c.personalRequest.and c.properReason,
     (incompatible.expected o).or (disqualified.expected h),
     c.refused.and (c.justifiedRefusal.not.and c.disruption),
     c.trialRuleBreach.and (c.malpractice.and
       (c.causedWrongDecision.or c.causedOtherSeriousResult))⟩⟩

@[legal_model] def referral : LegalModel
    (FactStatus → Occupation → History → Conduct → Grounds → FactStatus) :=
  ⟨{ source := grounds.reading.source
     methods := [.literal]
     supporting := grounds.reading.supporting
     conclusion := "在任身份已核，任一事由成立并经对应法定程序查证属实，触发院长提请同级人大常委会免职。"
     scopeNote := "非在任或身份不明时不作判断。不认定已经免职，不处理第二款惩戒。"
     externalFacts := ["是否在任、所在基层法院会同司法行政机关对相应事实的查证手续是否完成。"] },
   fun serving o h c verified =>
     let g := grounds.expected o h c
     if serving = .established then
       (g.resignation.and verified.resignation).or ((g.barred.and verified.barred).or
         ((g.refusal.and verified.refusal).or (g.abuse.and verified.abuse)))
     else .undetermined⟩

theorem assessor_referral_iff (s : FactStatus) (o : Occupation) (h : History)
    (c : Conduct) (v : Grounds) :
    referral.expected s o h c v = .established ↔
      s = .established ∧
      (((c.personalRequest = .established ∧ c.properReason = .established) ∧
          v.resignation = .established) ∨
       ((incompatible.expected o = .established ∨ disqualified.expected h = .established) ∧
          v.barred = .established) ∨
       ((c.refused = .established ∧ c.justifiedRefusal = .negated ∧
          c.disruption = .established) ∧ v.refusal = .established) ∨
       ((c.trialRuleBreach = .established ∧ c.malpractice = .established ∧
         (c.causedWrongDecision = .established ∨ c.causedOtherSeriousResult = .established)) ∧
          v.abuse = .established)) := by
  cases s <;> simp [referral, grounds, eitherYes, FactStatus.and_eq_established_iff, negativeYes]

theorem assessor_referral_scope (s : FactStatus) (o : Occupation) (h : History)
    (c : Conduct) (v : Grounds) (hs : s ≠ .established) :
    referral.expected s o h c v = .undetermined := by simp [referral, hs]

/-- 入选受阻与提请免职的条件不同。仅第二项待查时不能用其他手续代替。 -/
theorem assessor_bar_pending (o : Occupation) (h : History) (c : Conduct)
    (bar : incompatible.expected o = .established ∨ disqualified.expected h = .established) :
    referral.expected .established o h c ⟨.negated, .undetermined, .negated, .negated⟩ =
      .undetermined := by
  have hb : (grounds.expected o h c).barred = .established := (eitherYes ..).mpr bar
  have no (a : FactStatus) : a.and .negated = .negated := by cases a <;> rfl
  simp only [referral, hb, no]
  rfl
/-- 已登记机关的关联须与第六条工作人员类型逐一对应。 -/
example : offices.expected.map officeRefs.referent =
    [some (.organizationType supervisionType), some (.organizationType peopleCourtType),
     some (.organizationType peopleProcuratorateType), some (.organizationType publicSecurityType),
     none, none] := by rfl

/-- 若将未定身份归为否，第一组会误得“障碍已排除、审查通过”。 -/
example :
    let c : Citizen := ⟨.established, fun _ => .established, .established⟩
    let h : History := ⟨.negated, .negated, fun _ => .negated, .negated, .negated, .negated, .negated⟩
    let check := fun lawyer : FactStatus =>
      let o : Occupation := ⟨.negated, fun _ => .negated,
        fun p => if p = .lawyer then lawyer else .negated, .negated⟩
      (incompatible.expected o, screening.expected c (some 28) .established o h)
    check .undetermined = (.undetermined, .undetermined) ∧
    check .negated = (.negated, .established) ∧
    check .established = (.established, .negated) := by decide

/-- 同一公民年满28周岁且其余条件具备。改变年龄证据和职业，分别影响选任和免职提请。 -/
example :
    let c : Citizen := ⟨.established, fun _ => .established, .established⟩
    let o : Occupation := ⟨.negated, fun _ => .negated, fun _ => .negated, .negated⟩
    let h : History := ⟨.negated, .negated, fun _ => .negated, .negated, .negated, .negated, .negated⟩
    let lawyer := { o with profession := fun p => .ofBool (decide (p = .lawyer)) }
    let conduct : Conduct := ⟨.negated, .negated, .negated, .undetermined, .negated,
      .negated, .negated, .negated, .negated⟩
    screening.expected c (some 28) .established o h = .established ∧
    screening.expected c none .established o h = .undetermined ∧
    screening.expected c (some 28) .established lawyer h = .negated ∧
    referral.expected .established lawyer h conduct
      ⟨.negated, .established, .negated, .negated⟩ = .established ∧
    referral.expected .established lawyer h conduct
      ⟨.established, .negated, .established, .established⟩ = .negated := by decide


/-- 逐个核对主引与辅引的条、款、项，保留每个模型的分组。 -/
example :
    [traits.reading,
     positive.reading,
     education.reading,
     offices.reading,
     professions.reading,
     incompatible.reading,
     licences.reading,
     disqualified.reading,
     screening.reading,
     quota.reading,
     initial.reading,
     randomRoute.reading,
     specialCap.reading,
     tenure.reading,
     grounds.reading,
     referral.reading].map
      (fun r => (r.source :: r.supporting.map (·.source)).map
        (fun t => (t.provision.article, t.provision.paragraph))) =
    [[(5, "1.3")],
     [(5, "1"), (5, "1.1"), (5, "1.2"), (5, "1.3"), (5, "1.4")],
     [(5, "2")],
     [(6, "1.1")],
     [(6, "1.2")],
     [(6, "1"), (6, "1.1"), (6, "1.2"), (6, "1.3")],
     [(7, "1.3")],
     [(7, "1"), (7, "1.1"), (7, "1.2"), (7, "1.3"), (7, "1.4"), (7, "1.5"), (7, "1.6")],
     [(5, "1"), (5, "2"), (6, "1"), (7, "1")],
     [(8, "2"), (8, "1")],
     [(9, "1")],
     [(10, "1"), (9, "1")],
     [(11, "2"), (11, "1")],
     [(13, "1")],
     [(27, "1"), (27, "1.1"), (27, "1.2"), (6, "1"), (7, "1"), (27, "1.3"), (27, "1.4")],
     [(27, "1"), (27, "1.1"), (27, "1.2"), (6, "1"), (7, "1"), (27, "1.3"), (27, "1.4")]] := by rfl

end CnLaw.Semantics.PeopleAssessors.SelectionRemoval
