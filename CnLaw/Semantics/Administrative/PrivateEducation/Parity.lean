import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 民办学校师生的法律地位与平等权利

《中华人民共和国民办教育促进法》第28、32、34条，第三次修正自2018-12-29施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_7d481035209f42e39f2b0c0557f8b9b5.html

三处删词变体均无法按原文词表解码，预期为 none。错主体仍可解码，预期为 some false。
每次比较民办与公办各一方的同一身份、同一事项。兼具身份时分次核对。
未能使用一对样本作比较，不据此否认权利。学校性质和主体归属由外部核实。
-/

namespace CnLaw.Semantics.PrivateEducation.Parity
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Role where
  | teacher | otherStaff | learner
  deriving DecidableEq

attribute [legal_auxiliary "教职工中本次不以教师身份比较的余类，条文未单列。"] Role.otherStaff

@[legal_model] def peers : LegalModel (List (Role × Role)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_040", "2018-12-29"⟩ 28 "1"
    "民办学校的教师、受教育者与公办学校的教师、受教育者具有同等的法律地位。").literalModel
    "按教师与教师、受教育者与受教育者分别对照法律地位。"
    "限本条明列身份，不由一般地位推断每一项具体待遇。"
    [(.teacher, .teacher), (.learner, .learner)]

@[legal_model] def peersMap : LegalModel.EnumerationMapping peers :=
  peers.mapSingleExplicit "民办学校的教师、受教育者与公办学校的教师、受教育者具有同等的法律地位"
    [(.teacher, .teacher), (.learner, .learner)]

@[norm_projection] def peersProjection : LegalModel.EnumerationProjection peers :=
  peersMap.statement .right "民办学校的教师、受教育者"
    (decode := peersMap.decodeWrapped "民办学校的教师、受教育者" "")
    (wrongActors := ["民办学校教职工"])
    (variants := [(fun _ => "与公办学校的教师具有同等的法律地位", none)])

@[legal_model, legal_non_action] inductive StaffMatter where
  | training | appointment | teachingService | workService | recognition | social | extension
  deriving DecidableEq

@[legal_model] def staff : LegalModel (List StaffMatter) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_040", "2018-12-29"⟩ 32 "1"
    "民办学校教职工在业务培训、职务聘任、教龄和工龄计算、表彰奖励、社会活动等方面依法享有与公办学校教职工同等权利。").literalModel
    "教职工依法享有同等权利，教龄、工龄各自计算，等外事项另核。"
    "仅对照同一事项的权利，不直接决定聘任或奖励结果。"
    [.training, .appointment, .teachingService, .workService, .recognition, .social, .extension]

@[legal_model] def staffMap : LegalModel.EnumerationMapping staff :=
  staff.mapEntries [("民办学校教职工在业务培训", [.training]), ("职务聘任", [.appointment]),
    ("教龄和工龄计算", [.teachingService, .workService]), ("表彰奖励", [.recognition]),
    ("社会活动等方面依法享有与公办学校教职工同等权利", [.social, .extension])]

@[norm_projection] def staffProjection : LegalModel.EnumerationProjection staff :=
  staffMap.statement .right "民办学校教职工"
    (decode := staffMap.decodeParts "、" ["民办学校教职工", "", "", "", ""])
    (prerequisites := ["依法"])
    (wrongActors := ["民办学校的教师"])
    (variants := [(fun _ => "在业务培训、职务聘任、工龄计算、表彰奖励、社会活动等方面依法享有与公办学校教职工同等权利", none)])

@[legal_model, legal_non_action] inductive StudyMatter where
  | progression | employment | preference | selection | extension
  deriving DecidableEq

@[legal_model] def study : LegalModel (List StudyMatter) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_040", "2018-12-29"⟩ 34 "1"
    "民办学校的受教育者在升学、就业、社会优待以及参加先进评选等方面享有与同级同类公办学校的受教育者同等权利。").literalModel
    "受教育者以同级同类公办学校受教育者为参照，列举保持开放。"
    "核的是权利，包括参加评选的权利，不保证获选。"
    [.progression, .employment, .preference, .selection, .extension]

@[legal_model] def studyMap : LegalModel.EnumerationMapping study :=
  study.mapEntries [("民办学校的受教育者在升学", [.progression]), ("就业", [.employment]),
    ("社会优待以及参加先进评选等方面享有与同级同类公办学校的受教育者同等权利",
      [.preference, .selection, .extension])]

@[norm_projection] def studyProjection : LegalModel.EnumerationProjection study :=
  studyMap.statement .right "民办学校的受教育者"
    (decode := studyMap.decodeParts "、" ["民办学校的受教育者", "", ""])
    (wrongActors := ["民办学校教职工"])
    (variants := [(fun _ => "在升学、就业、社会优待以及参加先进评选等方面享有与同级公办学校的受教育者同等权利", none)])

/-- 两端身份相互独立。缺证时，已排除的身份仍足以排除此项配对。 -/
@[legal_model] def standing : LegalModel (Option Role → Option Role → FactStatus) :=
  ⟨{ source := peers.reading.source
     methods := [.literal]
     conclusion := "民办与公办两端都要落入同一组，只有单方符合时还须查另一方。"
     scopeNote := "仅查第28条直接列出的地位比较。"
     externalFacts := ["两端本次所据身份，缺失或证据冲突用 none。"] },
   fun a b => match a, b with
    | some x, some y => .ofBool (decide ((x, y) ∈ peers.expected))
    | some .otherStaff, _ | _, some .otherStaff => .negated
    | _, _ => .undetermined⟩

/-- 同一分类口径的代码只比较相等性，无大小顺序。 -/
@[legal_model] structure School where
  level : Option Nat
  kind : Option Nat

@[legal_auxiliary "比较分类代码，任一缺失时不以空值相等作证。"]
def sameCode : Option Nat → Option Nat → FactStatus
  | some x, some y => .ofBool (decide (x = y))
  | _, _ => .undetermined

/-- 一对已核实的民办、公办受教育者。 -/
@[legal_model] def studentScope : LegalModel
    (School → School → StudyMatter → FactStatus → FactStatus) :=
  ⟨{ source := study.reading.source
     methods := [.literal]
     conclusion := "同级和同类缺一不可。仅未列举事项另需确认是否落入等字范围。"
     scopeNote := "只评价本次对照能否用于该事项。"
     externalFacts := ["统一分类下的学校级别和种类，等外事项归属。"] },
   fun a b m ext =>
     ((sameCode a.level b.level).and (sameCode a.kind b.kind)).and
       (if m = .extension then ext else .ofBool (decide (m ∈ study.expected)))⟩

/-- 比较两套规则是否向相同条件的受教育者开放一项资格。 -/
@[legal_model, legal_non_action] inductive Review where
  | unsuitable | pending | sameAccess | publicOnly | privateOnly
  deriving DecidableEq

attribute [legal_auxiliary "样本不在比较范围内的核对结果。"] Review.unsuitable
attribute [legal_auxiliary "可比性或准入证据待核的状态。"] Review.pending
attribute [legal_auxiliary "两端准入情况一致的比较结果。"] Review.sameAccess
attribute [legal_auxiliary "只有公办一端开放的比较结果。"] Review.publicOnly
attribute [legal_auxiliary "只有民办一端开放的比较结果。"] Review.privateOnly

@[legal_model] def access : LegalModel
    (School → School → StudyMatter → FactStatus → FactStatus → FactStatus → Review) :=
  ⟨{ source := study.reading.source
     methods := [.literal]
     conclusion := "先核可比范围，再区分民办单方受限、公办单方受限与准入一致。"
     scopeNote := "同等条件下比较资格规则，不比较实际录取、就业或评选结果。"
     externalFacts := ["学校分类、开放事项范围及两端资格规则向该人开放的证据。"] },
   fun a b m ext priv pub =>
     match studentScope.expected a b m ext, priv, pub with
     | .negated, _, _ => .unsuitable
     | .established, .negated, .established => .publicOnly
     | .established, .established, .negated => .privateOnly
     | .established, .established, .established
     | .established, .negated, .negated => .sameAccess
     | _, _, _ => .pending⟩

/-- 公办对照方为已核实的相应教职工。 -/
@[legal_model] def staffScope : LegalModel
    (Option Role → StaffMatter → FactStatus → FactStatus) :=
  ⟨{ source := staff.reading.source
     methods := [.literal]
     conclusion := "教师与其他教职工均在主体范围内，不加入受教育者的同级同类限制。"
     scopeNote := "依法享有同等权利，仅判断所选身份、事项能否适用此项比较。"
     externalFacts := ["当前身份及未列事项是否依法属于同等权利范围。"] },
   fun r m ext =>
     let eligible : FactStatus := match r with
       | some .teacher | some .otherStaff => .established
       | some .learner => .negated
       | none => .undetermined
     eligible.and (if m = .extension then ext else .ofBool (decide (m ∈ staff.expected)))⟩

/-- 同一履历在民办与公办两种口径下计入的精确单位数，单位相同。 -/
@[legal_model] structure Credits where
  priv : Option Nat
  pub : Option Nat

@[legal_model, legal_non_action] inductive Gap where
  | outside | pending | measured (difference : Int)
  deriving DecidableEq

attribute [legal_auxiliary "超出两种年资计量范围的标记。"] Gap.outside
attribute [legal_auxiliary "身份或可比计入量待核的标记。"] Gap.pending
attribute [legal_auxiliary "同单位计入量的有符号差值，条文未规定其计量单位。"] Gap.measured

@[legal_model] def serviceGap : LegalModel
    (Option Role → StaffMatter → Credits → Credits → Gap) :=
  ⟨{ source := staff.reading.source
     methods := [.literal]
     conclusion := "教龄与工龄分别核对，以公办计入量减民办计入量，正数表示民办少计。"
     scopeNote := "本项只量化两种年资差额。其他事项仍可核权利范围，不以差额推断违法。"
     externalFacts := ["身份及同一履历分别按两套规则认可的教龄、工龄。计量不可比或依据未核时填 none。"] },
   fun r m teaching work =>
     let measure := fun (c : Credits) =>
       match staffScope.expected r m .undetermined, c.priv, c.pub with
       | .negated, _, _ => Gap.outside
       | .established, some p, some q => .measured ((q : Int) - p)
       | _, _, _ => .pending
     match m with
     | .teachingService => measure teaching
     | .workService => measure work
     | _ => .outside⟩

theorem standing_iff (a b : Option Role) :
    standing.expected a b = .established ↔
      (a = some .teacher ∧ b = some .teacher) ∨
      (a = some .learner ∧ b = some .learner) := by
  rcases a with _ | (_ | _ | _) <;> rcases b with _ | (_ | _ | _) <;> decide

theorem standing_negated_iff (a b : Option Role) :
    standing.expected a b = .negated ↔
      a = some .otherStaff ∨ b = some .otherStaff ∨
      (a = some .teacher ∧ b = some .learner) ∨
      (a = some .learner ∧ b = some .teacher) := by
  rcases a with _ | (_ | _ | _) <;> rcases b with _ | (_ | _ | _) <;> decide

theorem staff_boundary (r : Option Role) (m : StaffMatter) (e : FactStatus) :
    staffScope.expected r m e = .established ↔
      (r = some .teacher ∨ r = some .otherStaff) ∧
      (m ≠ .extension ∨ e = .established) := by
  cases r with
  | none => cases m <;> cases e <;> decide
  | some x => cases x <;> cases m <;> cases e <;> decide

theorem staff_negated_iff (r : Option Role) (m : StaffMatter) (e : FactStatus) :
    staffScope.expected r m e = .negated ↔
      r = some .learner ∨ (m = .extension ∧ e = .negated) := by
  cases r with
  | none => cases m <;> cases e <;> decide
  | some x => cases x <;> cases m <;> cases e <;> decide

theorem staff_distinction (e : FactStatus) :
    standing.expected (some .otherStaff) (some .otherStaff) = .negated ∧
    staffScope.expected (some .otherStaff) .training e = .established ∧
    staffScope.expected (some .otherStaff) .extension e = e ∧
    staffScope.expected (some .learner) .training e = .negated := by
  cases e <;> decide

theorem service_result (r : Option Role) (m : StaffMatter) (teaching work : Credits) :
    serviceGap.expected r m teaching work =
      if m ≠ .teachingService ∧ m ≠ .workService ∨ r = some .learner then .outside
      else if r = none then .pending
      else
        let c := if m = .teachingService then teaching else work
        match c.priv, c.pub with
        | some p, some q => .measured ((q : Int) - p)
        | _, _ => .pending := by
  cases m <;> try rfl
  · rcases teaching with ⟨p,q⟩
    rcases r with _ | (_ | _ | _) <;> cases p <;> cases q <;> rfl
  · rcases work with ⟨p,q⟩
    rcases r with _ | (_ | _ | _) <;> cases p <;> cases q <;> rfl

theorem independent_service (p q : Nat) (other : Credits) :
    serviceGap.expected (some .teacher) .teachingService ⟨some p, some q⟩ other =
      .measured ((q : Int) - p) ∧
    serviceGap.expected (some .otherStaff) .workService other ⟨some p, some q⟩ =
      .measured ((q : Int) - p) := by
  constructor <;> rfl

theorem service_boundary (n : Nat) (other : Credits) :
    serviceGap.expected (some .teacher) .workService other ⟨some n, some n⟩ = .measured 0 ∧
    serviceGap.expected (some .teacher) .workService other ⟨some n, some (n+1)⟩ = .measured 1 ∧
    serviceGap.expected (some .teacher) .workService other ⟨some (n+1), some n⟩ = .measured (-1) := by
  simp [service_result] <;> omega

theorem missing_service (c : Credits) (n : Nat) :
    serviceGap.expected (some .teacher) .teachingService ⟨none, some n⟩ c = .pending ∧
    serviceGap.expected (some .teacher) .workService c ⟨some n, none⟩ = .pending ∧
    serviceGap.expected none .workService c ⟨some n, some n⟩ = .pending ∧
    serviceGap.expected (some .learner) .workService c ⟨some n, some n⟩ = .outside := by
  exact ⟨rfl, rfl, rfl, rfl⟩

@[legal_auxiliary "可选自然数代码相等的纯数学性质。"]
theorem code_iff (a b : Option Nat) :
    sameCode a b = .established ↔ ∃ n, a = some n ∧ b = some n := by
  cases a <;> cases b <;> simp [sameCode, FactStatus.ofBool, eq_comm]
  split <;> simp_all

theorem student_iff (a b : School) (m : StudyMatter) (e : FactStatus) :
    studentScope.expected a b m e = .established ↔
      ((∃ n, a.level = some n ∧ b.level = some n) ∧
       (∃ k, a.kind = some k ∧ b.kind = some k)) ∧
       (m ≠ .extension ∨ e = .established) := by
  change FactStatus.and _ _ = _ ↔ _
  rw [FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff, code_iff, code_iff]
  apply and_congr_right
  intro _
  cases m <;> cases e <;> decide

theorem student_negated_iff (a b : School) (m : StudyMatter) (e : FactStatus) :
    studentScope.expected a b m e = .negated ↔
      ((∃ x y, a.level = some x ∧ b.level = some y ∧ x ≠ y) ∨
       (∃ x y, a.kind = some x ∧ b.kind = some y ∧ x ≠ y)) ∨
      (m = .extension ∧ e = .negated) := by
  have different (u v : Option Nat) :
      sameCode u v = .negated ↔ ∃ x y, u = some x ∧ v = some y ∧ x ≠ y := by
    cases u <;> cases v <;> simp [sameCode, FactStatus.ofBool]
    split <;> simp_all
  change FactStatus.and _ _ = _ ↔ _
  rw [FactStatus.and_eq_negated_iff, FactStatus.and_eq_negated_iff, different, different]
  apply or_congr_right
  cases m <;> cases e <;> decide

theorem access_result (a b : School) (m : StudyMatter) (e p q : FactStatus) :
    access.expected a b m e p q =
      if studentScope.expected a b m e = .negated then .unsuitable
      else if studentScope.expected a b m e = .undetermined ∨
          p = .undetermined ∨ q = .undetermined then .pending
      else if p = q then .sameAccess
      else if p = .negated then .publicOnly else .privateOnly := by
  simp only [access]
  cases studentScope.expected a b m e <;> cases p <;> cases q <;> decide

theorem public_only_iff (a b : School) (m : StudyMatter) (e p q : FactStatus) :
    access.expected a b m e p q = .publicOnly ↔
      studentScope.expected a b m e = .established ∧ p = .negated ∧ q = .established := by
  rw [access_result]
  cases studentScope.expected a b m e <;> cases p <;> cases q <;> decide

theorem student_cases (n k : Nat) :
    let s : School := ⟨some n, some k⟩
    access.expected s s .selection .negated .negated .established = .publicOnly ∧
    access.expected s s .selection .negated .established .negated = .privateOnly ∧
    access.expected s s .selection .negated .established .established = .sameAccess ∧
    access.expected s s .selection .negated .undetermined .established = .pending ∧
    access.expected s s .extension .undetermined .negated .established = .pending ∧
    access.expected s ⟨some n, none⟩ .employment .established .negated .established = .pending ∧
    access.expected s ⟨some n, some (k+1)⟩ .employment .established .negated .established = .unsuitable ∧
    access.expected s ⟨some (n+1), none⟩ .employment .established .negated .established = .unsuitable := by
  simp [access, studentScope, sameCode, FactStatus.ofBool, FactStatus.and, study,
    LawSource.SourceText.literalModel, LegalModel.literal]

/-- 身份配对无误，不能补足同级同类条件。 -/
theorem standing_without_match (n k : Nat) (p q : FactStatus) :
    standing.expected (some .learner) (some .learner) = .established ∧
    standing.expected (some .teacher) (some .learner) = .negated ∧
    standing.expected none (some .learner) = .undetermined ∧
    access.expected ⟨some n, some k⟩ ⟨some n, some (k+1)⟩ .progression .established p q =
      .unsuitable ∧
    access.expected ⟨some n, some k⟩ ⟨some (n+1), some k⟩ .progression .established p q =
      .unsuitable := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  simp [access, studentScope, sameCode, FactStatus.ofBool, FactStatus.and]

/-- 同一教职工的工龄多计不能抵销教龄少计。 -/
theorem opposite_credits (p q : Nat) (h : p < q) :
    let teaching : Credits := ⟨some p, some q⟩
    let work : Credits := ⟨some q, some p⟩
    ∃ d : Int, 0 < d ∧
      serviceGap.expected (some .teacher) .teachingService teaching work = .measured d ∧
      serviceGap.expected (some .teacher) .workService teaching work = .measured (-d) := by
  refine ⟨(q : Int) - p, by omega, rfl, ?_⟩
  change Gap.measured ((p : Int) - q) = .measured (-((q : Int) - p))
  congr 1
  omega

end CnLaw.Semantics.PrivateEducation.Parity
