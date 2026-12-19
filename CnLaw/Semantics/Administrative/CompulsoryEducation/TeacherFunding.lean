import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国义务教育法》教师待遇与经费保障
2018-12-29 第二次修正并施行。第2、62条核学杂费，第30、31条核资格、职务与待遇，
第42、43条核拨付与标准，第49条区分经费和学校受到的侵害。
每次核同一义务教育事项。除末段专查民办学校适用顺序外，各规则在本法适用时使用。
原始证据冲突或不足的单项事实填未定，数额资料不足填 none。否定只针对所问条件。
-/
namespace CnLaw.Semantics.CompulsoryEducation.TeacherFunding
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (localGovernmentType)
open CnLaw.Semantics.OrganizationAuthority (stateCouncilOrgId)
open CnLaw.Semantics.Shared.ActionVocabulary (Action)

@[legal_auxiliary "仅对确证适用的输入返回三值计算结果"]
private def scopedCheck (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_auxiliary "三值析取的确证条件"]
private theorem confirmedEither (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_model, legal_non_action] inductive Fee where
  | tuition | miscellaneous
  deriving DecidableEq

@[legal_model] def feeKinds : LegalModel (List Fee) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 2 "3"
       "实施义务教育，不收学费、杂费。"
     methods := [.literal]
     conclusion := "两类费用分别受禁，任收其一即触及本款。"
     scopeNote := "仅核实施义务教育中的学杂费，不处理其他收费或退费。"
     externalFacts := ["是否实施义务教育及各类费用实际收取情况。"] },
   [.tuition, .miscellaneous]⟩

@[legal_model] def feeMap : LegalModel.EnumerationMapping feeKinds :=
  { entries := [("学费", [.tuition]), ("杂费", [.miscellaneous])] }

@[legal_model] def feeBreach : LegalModel (FactStatus → (Fee → FactStatus) → FactStatus) :=
  ⟨feeKinds.reading, fun compulsory paid =>
    scopedCheck compulsory ((feeKinds.expected.map paid).foldr FactStatus.or .negated)⟩

theorem compulsory_fee_trigger (c : FactStatus) (p : Fee → FactStatus) :
    feeBreach.expected c p = .established ↔ c = .established ∧
      (p .tuition = .established ∨ p .miscellaneous = .established) := by
  cases c <;> simp [feeBreach, scopedCheck, feeKinds, confirmedEither]

@[legal_model, legal_non_action] inductive Grade where
  | junior | intermediate | senior
  deriving DecidableEq

@[legal_model] def grades : LegalModel (List Grade) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 30 "2"
       "教师职务分为初级职务、中级职务和高级职务。"
     methods := [.literal]
     conclusion := "统一职务制度下列三个职务层级。"
     scopeNote := "不推算职称评聘条件。" }, [.junior, .intermediate, .senior]⟩

@[legal_model] def gradeMap : LegalModel.EnumerationMapping grades :=
  { entries := [("初级职务", [.junior]), ("中级职务", [.intermediate]), ("高级职务", [.senior])] }

/-- 对同一教师分别报告资格要求的履行和所报职务是否在列。未查明职务不阻断资格核查。 -/
@[legal_model] def credentials :
    LegalModel (FactStatus → FactStatus → Option String → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 30 "1"
       "教师应当取得国家规定的教师资格。"
     supporting := [⟨grades.reading.source, .relatedProvision, "另核职务层级。"⟩]
     methods := [.literal, .systematic]
     conclusion := "职务层级不能代替国家规定的教师资格。"
     scopeNote := "只核教师，不判断聘用效力。"
     externalFacts := ["教师身份、是否取得国家规定的资格、核实并归一的职务类别名称，无法归类或尚未核实填空。"] },
   fun teacher qualified grade =>
     (scopedCheck teacher qualified, scopedCheck teacher (match grade with
      | none => .undetermined
      | some g => if g ∈ gradeMap.entries.map Prod.fst then .established else .negated))⟩

theorem teacher_rank_separation (g : String) (q : FactStatus) :
    (credentials.expected .established q (some g)).1 = q ∧
    ((credentials.expected .established q (some g)).2 = .established ↔
      g = "初级职务" ∨ g = "中级职务" ∨ g = "高级职务") ∧
    credentials.expected .established q none = (q, .undetermined) := by
  simp [credentials, scopedCheck, gradeMap]
  grind

/-- 两组数据依次为工资总额（分）与人数。比较交叉乘积，保留不足一分的差额。 -/
@[legal_model] def wageFloor :
    LegalModel (Option (Nat × Nat) → Option (Nat × Nat) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 31 "2"
       "教师的平均工资水平应当不低于当地公务员的平均工资水平。"
     methods := [.literal]
     conclusion := "不低于包含相等，两组人数可以不同。"
     scopeNote := "仅比较群体平均值，不设个人工资下限。"
     externalFacts := ["同一地区同期可比的教师、当地公务员两组工资总额与人数，口径未核填空。"] },
   fun teachers officials => match teachers, officials with
    | some (t, n+1), some (c, m+1) =>
      if c * (n+1) ≤ t * (m+1) then .established else .negated
    | _, _ => .undetermined⟩

theorem teacher_mean_exact (t n c m : Nat) :
    wageFloor.expected (some (t,n+1)) (some (c,m+1)) = .established ↔
      c * (n+1) ≤ t * (m+1) := by simp [wageFloor]

theorem teacher_mean_negated_iff (t n c m : Nat) :
    wageFloor.expected (some (t,n+1)) (some (c,m+1)) = .negated ↔
      t * (m+1) < c * (n+1) := by simp [wageFloor]

-- 均值相差半分，交叉乘积 12 < 15。误判为未定会违反否定充要式。
example : wageFloor.expected (some (6,3)) (some (5,2)) = .negated := by
  exact (teacher_mean_negated_iff 6 2 5 1).2 (by decide)

theorem teacher_mean_missing (x : Option (Nat × Nat)) (v : Nat) :
    wageFloor.expected none x = .undetermined ∧ wageFloor.expected x none = .undetermined ∧
    wageFloor.expected (some (v,0)) x = .undetermined ∧
    wageFloor.expected x (some (v,0)) = .undetermined := by
  rcases x with _ | ⟨a, _ | n⟩ <;> exact ⟨rfl,rfl,rfl,rfl⟩

/-- 任意两组正人数。各组均值相等、相差一分时，不因人数比例而改变结论。 -/
theorem teacher_mean_fen (v n m : Nat) :
    let t := fun x => some (x * (n+1), n+1)
    let c := fun x => some (x * (m+1), m+1)
    wageFloor.expected (t v) (c (v+1)) = .negated ∧
    wageFloor.expected (t v) (c v) = .established ∧
    wageFloor.expected (t (v+1)) (c v) = .established := by
  have h := Nat.mul_lt_mul_of_pos_right (Nat.lt_succ_self v)
    (Nat.mul_pos (Nat.succ_pos n) (Nat.succ_pos m))
  simp [wageFloor, Nat.mul_assoc, Nat.mul_comm (m+1) (n+1), Nat.not_le_of_lt h, Nat.le_of_lt h]

-- 两组均值截到整分会误判相等。
example : wageFloor.expected (some (4,2)) (some (7,3)) = .negated := by decide

@[legal_model, legal_non_action] inductive Area where
  | ethnic | remotePoor
  deriving DecidableEq

@[legal_model] def areas : LegalModel (List Area) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 31 "3"
       "在民族地区和边远贫困地区工作的教师享有艰苦贫困地区补助津贴。"
     methods := [.literal]
     conclusion := "并列列举两类工作地，任一符合即可。"
     scopeNote := "不把农村一概归入所列地区。" }, [.ethnic, .remotePoor]⟩

@[legal_model] def areaMap : LegalModel.EnumerationMapping areas :=
  { entries := [("民族地区", [.ethnic]), ("边远贫困地区", [.remotePoor])] }

@[legal_model] def allowances :
    LegalModel (FactStatus → FactStatus → (Area → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 31 "3"
       "特殊教育教师享有特殊岗位补助津贴。"
     supporting := [⟨areas.reading.source, .relatedProvision, "另核艰苦贫困地区补助津贴。"⟩]
     methods := [.literal]
     conclusion := "分别核特殊教育岗位和工作地，两项条件可同时满足。"
     scopeNote := "不计算金额或认定实际合并发放。"
     externalFacts := ["教师身份、是否特殊教育教师、工作地分别是否属于两类地区。"] },
   fun teacher special work =>
     (scopedCheck teacher special,
      scopedCheck teacher ((areas.expected.map work).foldr FactStatus.or .negated))⟩

/-- 教师身份确证后，岗位津贴只取决于特教身份。 -/
theorem teacher_special_allowance_eq (t s : FactStatus) (w : Area → FactStatus) :
    (allowances.expected t s w).1 =
      if t = .established then s else .undetermined := by
  rfl

/-- 地区津贴独立于岗位。两类地区均排除才否定，无一确证且仍有待核项时未定。 -/
theorem teacher_area_allowance_eq (t s : FactStatus) (w : Area → FactStatus) :
    (allowances.expected t s w).2 =
      if t = .established then
        if w .ethnic = .established ∨ w .remotePoor = .established then .established
        else if w .ethnic = .negated ∧ w .remotePoor = .negated then .negated
        else .undetermined
      else .undetermined := by
  simp only [allowances, scopedCheck, areas, List.map, List.foldr]
  cases t <;> cases w .ethnic <;> cases w .remotePoor <;> decide

-- 只享有一项时互换输出，会同时违反两条分量等式。
example : allowances.expected .established .established (fun _ => .negated) =
    (.established, .negated) := by decide

example : allowances.expected .established .negated (fun a =>
    if a = .ethnic then .established else .negated) = (.negated, .established) := by decide

theorem teacher_allowances_both (t s : FactStatus) (w : Area → FactStatus) :
    allowances.expected t s w = (.established, .established) ↔
    t = .established ∧ s = .established ∧
      (w .ethnic = .established ∨ w .remotePoor = .established) := by
  cases t <;> simp [allowances, scopedCheck, areas, confirmedEither]

theorem teacher_scope_unconfirmed (t s q : FactStatus) (w : Area → FactStatus)
    (g : Option String) (h : t ≠ .established) :
    credentials.expected t q g = (.undetermined, .undetermined) ∧
    allowances.expected t s w = (.undetermined, .undetermined) := by
  simp [credentials, allowances, scopedCheck, h]

example : allowances.expected .established .negated (fun a =>
    if a = .ethnic then .undetermined else .negated) = (.negated, .undetermined) := by decide

@[legal_model] def funders : LegalModel (List OrgRef) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 42 "2"
       "国务院和地方各级人民政府"
     methods := [.literal]
     conclusion := "中央取国务院，地方包括各级人民政府。"
     scopeNote := "只识别本款所列机关，不分配具体负担比例。" },
   [.organization stateCouncilOrgId, .organizationType localGovernmentType]⟩

@[legal_model] def funderMap : LegalModel.EnumerationMapping funders :=
  { entries := [("国务院", [.organization stateCouncilOrgId]),
                ("地方各级人民政府", [.organizationType localGovernmentType])] }

@[legal_model, legal_organization_use] def funderRefs :
    OrganizationReferences funderMap := ⟨fun g => some g⟩

example (g : OrgRef) : funderRefs.referent g = some g := rfl

@[legal_model, legal_non_action] inductive Standard where
  | staffing | salary | construction | perStudent
  deriving DecidableEq

@[legal_model] def bases : LegalModel (List Standard) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 42 "2"
       "按照教职工编制标准、工资标准和学校建设标准、学生人均公用经费标准等"
     methods := [.literal]
     conclusion := "核对四类明列标准，等字提示还需核其他适用标准。"
     scopeNote := "不把学生人均公用经费视为全部拨款。" },
   [.staffing, .salary, .construction, .perStudent]⟩

@[legal_model] def basisMap : LegalModel.EnumerationMapping bases :=
  { entries := [("教职工编制标准", [.staffing]), ("工资标准", [.salary]),
                ("学校建设标准", [.construction]), ("学生人均公用经费标准", [.perStudent])] }

/-- 同一预算及对应拨款。其他适用标准均满足（含核明无其他标准）才填成立。 -/
@[legal_model] structure Payment where
  budgeted : FactStatus
  follows : Standard → FactStatus
  otherSatisfied : FactStatus
  timely : FactStatus
  full : FactStatus

@[legal_model] def financing : LegalModel (OrgRef → Payment → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 42 "2"
       "国务院和地方各级人民政府将义务教育经费纳入财政预算，按照教职工编制标准、工资标准和学校建设标准、学生人均公用经费标准等，及时足额拨付义务教育经费"
     supporting := [⟨funders.reading.source, .relatedProvision, "预算和拨款主体。"⟩,
                    ⟨bases.reading.source, .relatedProvision, "拨付依据。"⟩]
     methods := [.literal]
     conclusion := "纳入预算、遵循各标准、及时、足额须同时成立。"
     scopeNote := "只核上述环节，不推定学校运转、校舍安全或工资实际发放。"
     externalFacts := ["国务院用机关标识，地方政府用经核定的类别。另核预算、各标准、及时性和足额性。"] },
   fun actor p =>
     if actor ∈ funders.expected then
       .all (p.budgeted :: p.timely :: p.full :: p.otherSatisfied :: bases.expected.map p.follows)
     else .undetermined⟩

theorem school_financing_complete (a : OrgRef) (p : Payment) :
    financing.expected a p = .established ↔
      (a = .organization stateCouncilOrgId ∨ a = .organizationType localGovernmentType) ∧
      p.budgeted = .established ∧ p.timely = .established ∧ p.full = .established ∧
      p.otherSatisfied = .established ∧ p.follows .staffing = .established ∧
      p.follows .salary = .established ∧ p.follows .construction = .established ∧
      p.follows .perStudent = .established := by
  by_cases h : a ∈ funders.expected <;>
    simp [financing, h, bases, FactStatus.all, FactStatus.and_eq_established_iff] <;>
    (simp [funders] at h; grind)

theorem school_funder_unverified (a : OrgRef) (p : Payment) (h : a ∉ funders.expected) :
    financing.expected a p = .undetermined := by simp [financing, h]

theorem school_financing_open (a : OrgRef) (h : a ∈ funders.expected) (s : FactStatus) :
    financing.expected a ⟨.established, fun _ => .established, s, .established, .established⟩ = s ∧
    financing.expected a ⟨.established, fun _ => .established, s, .negated, .established⟩ =
      .negated := by
  cases s <;> simp only [financing, ite_eq_left h] <;> constructor <;> rfl

/-- 同期同口径的特教学校（班）和普通学校学生人均公用经费标准，单位为分。 -/
@[legal_model] def specialRate : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 43 "3"
       "特殊教育学校（班）学生人均公用经费标准应当高于普通学校学生人均公用经费标准。"
     methods := [.literal]
     conclusion := "高于不含相等，特殊教育班也在比较范围内。"
     scopeNote := "比较标准，不据此认定实际拨付。"
     externalFacts := ["特教与普通学校可比标准。"] },
   fun special ordinary => match special, ordinary with
    | some s, some o => if o < s then .established else .negated
    | _, _ => .undetermined⟩

theorem special_school_strict (s o : Nat) :
    specialRate.expected (some s) (some o) = .established ↔ o < s := by
  simp [specialRate]

theorem special_school_rate_negated_iff (s o : Nat) :
    specialRate.expected (some s) (some o) = .negated ↔ s ≤ o := by
  simp [specialRate]

-- 低两分仍明确不达标，改为未定会违反否定充要式。
example : specialRate.expected (some 98) (some 100) = .negated := by
  exact (special_school_rate_negated_iff 98 100).2 (by decide)

theorem special_school_rate_fen (v : Nat) :
    specialRate.expected (some v) (some (v+1)) = .negated ∧
    specialRate.expected (some v) (some v) = .negated ∧
    specialRate.expected (some (v+1)) (some v) = .established := by
  simp [specialRate]

theorem special_school_rate_missing (x : Option Nat) :
    specialRate.expected none x = .undetermined ∧
    specialRate.expected x none = .undetermined := by cases x <;> constructor <;> rfl

@[legal_model] def fundActs : LegalModel (List Action) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 49 "1"
       "任何组织和个人不得侵占、挪用义务教育经费"
     methods := [.literal]
     conclusion := "侵占和挪用各自独立触及禁令。"
     scopeNote := "限义务教育经费，不把所有预算偏差归入这两类。" },
   [.encroach, .misappropriate]⟩

@[legal_model] def fundActMap : LegalModel.EnumerationMapping fundActs :=
  { entries := [("侵占", [.encroach]), ("挪用", [.misappropriate])] }

/-- 同一组织或个人。后两个事实分别指向学校非法收取费用、向学校摊派费用。 -/
@[legal_model] def fundBreaches :
    LegalModel ((Action → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 49 "1"
       "不得向学校非法收取或者摊派费用。"
     supporting := [⟨fundActs.reading.source, .relatedProvision, "共同主体及前一禁令。"⟩]
     methods := [.literal]
     conclusion := "任何组织和个人均受约束，向学校非法收取或摊派费用无需另证侵占或挪用。"
     scopeNote := "仅核两组禁止行为，不认定处分。"
     externalFacts := ["侵占、挪用义务教育经费，向学校非法收取费用、摊派费用，分别核定。"] },
   fun acts illegal levy =>
     ((fundActs.expected.map acts).foldr FactStatus.or .negated, illegal.or levy)⟩

theorem school_fund_prohibitions (f : Action → FactStatus) (i l : FactStatus) :
    ((fundBreaches.expected f i l).1 = .established ↔
      f .encroach = .established ∨ f .misappropriate = .established) ∧
    ((fundBreaches.expected f i l).2 = .established ↔
      i = .established ∨ l = .established) := by
  simp [fundBreaches, fundActs, confirmedEither]

theorem school_levy_independent (i : FactStatus) :
    fundBreaches.expected (fun _ => .negated) i .established = (.negated, .established) := by
  cases i <;> rfl

/-- 民办学校实施义务教育时，先问民办教育促进法是否已规定所查收费事项。 -/
@[legal_model] def privateFees :
    LegalModel (FactStatus → FactStatus → (Fee → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_008", "2018-12-29"⟩ 62 "1"
       "社会组织或者个人依法举办的民办学校实施义务教育的，依照民办教育促进法有关规定执行；民办教育促进法未作规定的，适用本法。"
     supporting := [⟨feeBreach.reading.source, .relatedProvision, "补充适用时核学费与杂费。"⟩]
     methods := [.systematic]
     conclusion := "主体与实施条件已核实且民办教育促进法未作规定时，才按第二条核收费。"
     scopeNote := "已有特别规定时不据本法判定收费是否合法。"
     externalFacts := ["是否属于本条民办学校实施义务教育的情形、民办教育促进法是否已有规定、收费事实。"] },
   fun covered regulated paid =>
     scopedCheck regulated.not (feeBreach.expected covered paid)⟩

theorem private_school_fee_priority (c r : FactStatus) (p : Fee → FactStatus) :
    privateFees.expected c r p = .established ↔
    c = .established ∧ r = .negated ∧
      (p .tuition = .established ∨ p .miscellaneous = .established) := by
  cases r <;> simp [privateFees, scopedCheck, FactStatus.not, compulsory_fee_trigger]

theorem private_school_fee_reserved (c r : FactStatus) (p : Fee → FactStatus)
    (h : c ≠ .established ∨ r ≠ .negated) :
    privateFees.expected c r p = .undetermined := by
  cases c <;> cases r <;> first | rfl | simp at h

-- 主引与辅助依据按主引条款顺序核对，包括复用解释的模型。
example :
    let readings := [feeKinds.reading, feeBreach.reading, credentials.reading, grades.reading,
      wageFloor.reading, allowances.reading, areas.reading, funders.reading, bases.reading,
      financing.reading, specialRate.reading, fundActs.reading, fundBreaches.reading, privateFees.reading]
    let position := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    readings.map (fun r => (position r.source, r.supporting.map (fun a => position a.source))) =
      [((2,"3"),[]), ((2,"3"),[]), ((30,"1"),[(30,"2")]), ((30,"2"),[]),
       ((31,"2"),[]), ((31,"3"),[(31,"3")]), ((31,"3"),[]), ((42,"2"),[]), ((42,"2"),[]),
       ((42,"2"),[(42,"2"),(42,"2")]), ((43,"3"),[]), ((49,"1"),[]),
       ((49,"1"),[(49,"1")]), ((62,"1"),[(2,"3")])] := rfl

end CnLaw.Semantics.CompulsoryEducation.TeacherFunding
