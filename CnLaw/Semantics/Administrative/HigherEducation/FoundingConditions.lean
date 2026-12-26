import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国高等教育法》第24至26条 高校设立条件和名称
2018-12-29 第二次修正并施行，本次核对 2026-12-26。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html

拟设高校逐项核对。标准制定权另查，不以制定权代替审批权。
-/

namespace CnLaw.Semantics.HigherEducation.FoundingConditions
open CnLaw CnLaw.Organization

/-- 每项输入是对该项要求是否满足的独立认定。后六项专指名称与该因素是否相应。 -/
@[legal_model, legal_non_action] inductive Criterion where
  | plan | nationalInterest | publicInterest | basic
  | teachingStrength | researchStrength | teachingLevel | researchLevel | scale | degreeCapacity
  | nameLevel | nameType | nameFields | nameScale | nameTeaching | nameResearch
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive School where
  | university | independentCollege | otherSchool
  deriving DecidableEq, Repr

/-- 部门只指国务院授权的有关部门。省级政府包括省、自治区和直辖市人民政府。 -/
@[legal_model, legal_non_action] inductive Maker where
  | stateCouncil | authorizedDepartment | provincialGovernment | outside
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已认定为高等学校、但不属于第25条第2款前两句列明的两类学校，用于核对共同条件"] School.otherSchool
attribute [legal_auxiliary "已确认不属于第25条第2、3款任一所列制定主体，用于排除越界输入，归类待核另用 none"] Maker.outside

@[legal_model] def interests : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_035", "2018-12-29"⟩ (.ordinary 24) "1"
    "设立高等学校，应当符合国家高等教育发展规划，符合国家利益和社会公共利益。").literalModel
    "规划、国家利益和社会公共利益均须符合。"
    "第24条第1款，限设立时核对。" [.plan, .nationalInterest, .publicInterest]

@[legal_model] def interestsMap : LegalModel.EnumerationMapping interests :=
  interests.mapSingle "设立高等学校，应当符合国家高等教育发展规划，符合国家利益和社会公共利益。"

@[norm_projection] def interestsProjection : LegalModel.EnumerationProjection interests :=
  interestsMap.statement .duty "设立高等学校"
    (decode := interestsMap.decodeExact "应当符合国家高等教育发展规划，符合国家利益和社会公共利益"
      "设立高等学校，应当符合国家高等教育发展规划，符合国家利益和社会公共利益。")

@[legal_model] def foundation : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_035", "2018-12-29"⟩ (.ordinary 25) "1"
    "设立高等学校，应当具备教育法规定的基本条件。").literalModel
    "教育法规定的基本条件另行核实。"
    "第25条第1款，限设立时核对。" [.basic]

@[legal_model] def foundationMap : LegalModel.EnumerationMapping foundation :=
  foundation.mapSingle "设立高等学校，应当具备教育法规定的基本条件。"

@[norm_projection] def foundationProjection : LegalModel.EnumerationProjection foundation :=
  foundationMap.statement .duty "设立高等学校者"
    (decode := foundationMap.decodeExact "应当具备教育法规定的基本条件"
      "设立高等学校，应当具备教育法规定的基本条件。")
    (prerequisites := ["设立高等学校"])

@[legal_model] def capacity : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_035", "2018-12-29"⟩ (.ordinary 25) "2"
    "大学或者独立设置的学院还应当具有较强的教学、科学研究力量，较高的教学、科学研究水平和相应规模，能够实施本科及本科以上教育。").literalModel
    "大学和独立设置的学院都须核实教学科研力量与水平、规模及实施本科及本科以上教育的能力。"
    "第25条第2款，限设立时核对。" [.teachingStrength, .researchStrength, .teachingLevel, .researchLevel, .scale, .degreeCapacity]

@[legal_model] def capacityMap : LegalModel.EnumerationMapping capacity :=
  capacity.mapSingle "大学或者独立设置的学院还应当具有较强的教学、科学研究力量，较高的教学、科学研究水平和相应规模，能够实施本科及本科以上教育。"

@[norm_projection] def capacityProjection : LegalModel.EnumerationProjection capacity :=
  capacityMap.statement .duty "大学或者独立设置的学院"
    (decode := capacityMap.decodeExact "还应当具有较强的教学、科学研究力量，较高的教学、科学研究水平和相应规模，能够实施本科及本科以上教育"
      "大学或者独立设置的学院还应当具有较强的教学、科学研究力量，较高的教学、科学研究水平和相应规模，能够实施本科及本科以上教育。")
    (prerequisites := ["设立大学或者独立设置的学院"])

@[legal_model] def minimum : LegalModel (List Nat) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_035", "2018-12-29"⟩ (.ordinary 25) "2"
    "大学还必须设有三个以上国家规定的学科门类为主要学科。").literalModel
    "仅大学另查国家规定且作为主要学科的不同门类数，含三。"
    "第25条第2款，限设立时核对。" [3]

@[legal_model] def minimumMap : LegalModel.EnumerationMapping minimum :=
  minimum.mapSingle "大学还必须设有三个以上国家规定的学科门类为主要学科。"

@[norm_projection] def minimumProjection : LegalModel.EnumerationProjection minimum :=
  minimumMap.statement .duty "大学"
    (decode := minimumMap.decodeExact "必须设有三个以上国家规定的学科门类为主要学科"
      "大学还必须设有三个以上国家规定的学科门类为主要学科。")
    (prerequisites := ["设立大学"])
    (quantityConstraint := some "三个以上")

@[legal_model] def schoolMakers : LegalModel (List Maker) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_035", "2018-12-29"⟩ (.ordinary 25) "2"
    "设立高等学校的具体标准由国务院制定。").literalModel
    "高校的具体标准由国务院制定。"
    "第25条第2款，限设立时核对。" [.stateCouncil]

@[legal_model] def schoolMakersMap : LegalModel.EnumerationMapping schoolMakers :=
  schoolMakers.mapSingle "设立高等学校的具体标准由国务院制定。"

@[norm_projection] def schoolMakersProjection : LegalModel.EnumerationProjection schoolMakers :=
  schoolMakersMap.statement .authority "国务院"
    (decode := schoolMakersMap.decodeExact "制定设立高等学校的具体标准"
      "设立高等学校的具体标准由国务院制定。")

@[legal_model] def institutionMakers : LegalModel (List Maker) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_035", "2018-12-29"⟩ (.ordinary 25) "3"
    "设立其他高等教育机构的具体标准，由国务院授权的有关部门或者省、自治区、直辖市人民政府根据国务院规定的原则制定。").literalModel
    "其他高等教育机构的两类制定主体均须依国务院规定的原则制定。"
    "第25条第3款，限设立时核对。" [.authorizedDepartment, .provincialGovernment]

@[legal_model] def institutionMakersMap : LegalModel.EnumerationMapping institutionMakers :=
  institutionMakers.mapSingle "设立其他高等教育机构的具体标准，由国务院授权的有关部门或者省、自治区、直辖市人民政府根据国务院规定的原则制定。"

@[norm_projection] def institutionMakersProjection : LegalModel.EnumerationProjection institutionMakers :=
  institutionMakersMap.statement .authority "国务院授权的有关部门或者省、自治区、直辖市人民政府"
    (decode := institutionMakersMap.decodeExact "根据国务院规定的原则制定设立其他高等教育机构的具体标准"
      "设立其他高等教育机构的具体标准，由国务院授权的有关部门或者省、自治区、直辖市人民政府根据国务院规定的原则制定。")

@[legal_model] def naming : LegalModel (List Criterion) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_035", "2018-12-29"⟩ (.ordinary 26) "1"
    "设立高等学校，应当根据其层次、类型、所设学科类别、规模、教学和科学研究水平，使用相应的名称。").literalModel
    "使用的名称须与层次、类型、所设学科类别、规模、教学水平和科研水平相应。"
    "第26条第1款，限设立时核对。" [.nameLevel, .nameType, .nameFields, .nameScale, .nameTeaching, .nameResearch]

@[legal_model] def namingMap : LegalModel.EnumerationMapping naming :=
  naming.mapSingle "设立高等学校，应当根据其层次、类型、所设学科类别、规模、教学和科学研究水平，使用相应的名称。"

@[norm_projection] def namingProjection : LegalModel.EnumerationProjection naming :=
  namingMap.statement .duty "设立高等学校者"
    (decode := namingMap.decodeExact "应当根据其层次、类型、所设学科类别、规模、教学和科学研究水平，使用相应的名称"
      "设立高等学校，应当根据其层次、类型、所设学科类别、规模、教学和科学研究水平，使用相应的名称。")
    (prerequisites := ["设立高等学校"])

/-- 第25条第2款。计数待核时不按零个处理。 -/
@[legal_model] def disciplines : LegalModel (Option Nat → FactStatus) :=
  minimum.reading.source.literalModel
    "主要学科须覆盖至少三个国家规定的门类。"
    "仅用于大学。输入为经核实、去重后的门类数，非专业数。"
    (fun count => match count with
      | none => .undetermined
      | some n => if minimum.expected.all (· ≤ n) then .established else .negated)

theorem inclusive_minimum (n : Nat) :
    disciplines.expected (some n) = (if n < 3 then .negated else .established) := by
  change (if [3].all (fun x : Nat => decide (x ≤ n)) then FactStatus.established else .negated) = _
  simp [← ite_not (n < 3), Nat.not_lt]

/-- 第25条第2款首句列出的共同加项适用范围。 -/
@[legal_model] def capacitySchools : LegalModel (List School) :=
  capacity.reading.source.literalModel
    "大学和独立设置的学院均须核对本句办学条件。"
    "只确定本句适用对象。" [.university, .independentCollege]

@[legal_model] def capacitySchoolsMap : LegalModel.EnumerationMapping capacitySchools :=
  capacitySchools.mapAtoms [("大学", .university), ("独立设置的学院", .independentCollege)]

/-- 具体标准针对的机构类别，与制定机关分开。 -/
@[legal_model, legal_non_action] inductive Target where
  | school | otherInstitution
  deriving DecidableEq, Repr

@[legal_model] def standardMakers : LegalModel (List (Target × List Maker)) :=
  schoolMakers.reading.source.literalModel
    "按拟设机构类别分别取法定的标准制定主体。"
    "仅列主体，国务院规定的原则另核。"
    [(.school, schoolMakers.expected), (.otherInstitution, institutionMakers.expected)]
    (supporting := [⟨institutionMakers.reading.source, .relatedProvision, "其他高等教育机构。"⟩])

@[legal_model] def standardMakersMap : LegalModel.EnumerationMapping standardMakers :=
  standardMakers.mapAtoms [("高等学校", (.school, schoolMakers.expected)),
    ("其他高等教育机构", (.otherInstitution, institutionMakers.expected))]

/-- 已知不属于法定主体用 outside，主体归类不明用 none。 -/
@[legal_model] def standard : LegalModel (Target → Option Maker → FactStatus → FactStatus) :=
  institutionMakers.reading.source.literalModel
    "分别核定两类具体标准的制定主体，其他高等教育机构另核是否根据国务院规定的原则。"
    "只核第25条列出的制定权限与原则。"
    (fun target maker principles =>
      let competent : FactStatus := match maker with
        | none => .undetermined
        | some m => if standardMakers.expected.any
            (fun row => decide (target = row.1 ∧ m ∈ row.2)) then .established else .negated
      match target with
      | .school => competent
      | .otherInstitution => competent.and principles)
    (supporting := [⟨schoolMakers.reading.source, .relatedProvision, "高校标准制定机关。"⟩])

theorem standard_routes (m : Option Maker) (p : FactStatus) :
    standard.expected .school m p =
      (match m with
       | none => .undetermined
       | some .stateCouncil => .established
       | _ => .negated) ∧
    standard.expected .otherInstitution m p =
      (match m with
       | none => FactStatus.undetermined.and p
       | some .authorizedDepartment | some .provincialGovernment => p
       | _ => .negated) := by
  cases m with
  | none => cases p <;> decide
  | some m => cases m <;> cases p <;> decide

/-- 合并第24、25、26条对高等学校本身的要求。其他高等教育机构不属 School。 -/
@[legal_model] def review :
    LegalModel (School → (Criterion → FactStatus) → Option Nat → FactStatus) :=
  interests.reading.source.literalModel
    "共同要求包括规划、两项利益、基本条件和名称。大学与独立设置的学院另查办学能力，大学再查门类数。"
    "限三条所列高校设立条件与名称，具体标准和行政审批另核。"
    (fun school evidence count =>
      let extra := if school ∈ capacitySchools.expected then capacity.expected else []
      let checks := interests.expected ++ foundation.expected ++ naming.expected ++ extra
      let threshold := match school with
        | .university => [disciplines.expected count]
        | _ => []
      FactStatus.all (threshold ++ checks.map evidence))
    (supporting := [⟨foundation.reading.source, .relatedProvision, "基本条件。"⟩,
      ⟨capacity.reading.source, .relatedProvision, "共同加项。"⟩,
      ⟨minimum.reading.source, .relatedProvision, "大学门类数。"⟩,
      ⟨naming.reading.source, .relatedProvision, "名称相应。"⟩])
    (externalFacts := ["学校类别、各项条件与名称的相应性逐项核实，门类仅计国家规定且列作主要学科的不同门类。"])

/-- 同案改按大学审查时，仅在学院的全部条件之上再加门类要求。 -/
theorem university_vs_college (e : Criterion → FactStatus) (n : Option Nat) :
    review.expected .university e n =
      (match n with
       | none => FactStatus.undetermined
       | some k => if k < 3 then .negated else .established).and
        (review.expected .independentCollege e none) := by
  change (disciplines.expected n).and (review.expected .independentCollege e none) = _
  cases n with
  | none => rfl
  | some k => rw [inclusive_minimum]

/-- 独立列出每一项，锁定非大学两条路径的全部三态结果。 -/
theorem school_requirements (e : Criterion → FactStatus) (n : Option Nat) :
    let common := [e .plan, e .nationalInterest, e .publicInterest, e .basic,
      e .nameLevel, e .nameType, e .nameFields, e .nameScale, e .nameTeaching, e .nameResearch]
    review.expected .otherSchool e n = FactStatus.all common ∧
    review.expected .independentCollege e n = FactStatus.all (common ++
      [e .teachingStrength, e .researchStrength, e .teachingLevel, e .researchLevel,
       e .scale, e .degreeCapacity]) := by
  exact ⟨rfl, rfl⟩

theorem too_few (e : Criterion → FactStatus) (k : Nat) (h : k < 3) :
    review.expected .university e (some k) = .negated := by
  rw [university_vs_college]
  simp only [ite_eq_left h]
  rfl

theorem unknown_count (e : Criterion → FactStatus) :
    review.expected .university e none =
      (if review.expected .independentCollege e none = .negated then .negated else .undetermined) := by
  rw [university_vs_college]
  cases review.expected .independentCollege e none <;> rfl

/-- 只知道候选类别为大学或独立设置的学院时，精确给出两条路径何时分歧。 -/
theorem classification_matters (e : Criterion → FactStatus) (n : Nat) :
    review.expected .university e (some n) ≠ review.expected .independentCollege e none ↔
      n < 3 ∧ review.expected .independentCollege e none ≠ .negated := by
  rw [university_vs_college]
  cases review.expected .independentCollege e none <;> by_cases h : n < 3 <;>
    simp [h, FactStatus.and]

theorem two_three_four :
    review.expected .independentCollege (fun _ => .established) (some 2) = .established ∧
    review.expected .university (fun _ => .established) (some 2) = .negated ∧
    review.expected .university (fun _ => .established) (some 3) = .established ∧
    review.expected .university (fun _ => .established) (some 4) = .established := by decide

theorem public_interest_required (s : School) (n : Option Nat) :
    review.expected s (fun c => if c = .publicInterest then .negated else .established) n =
      .negated := by
  cases s with
  | university =>
    rw [university_vs_college]
    generalize (match n with
      | none => FactStatus.undetermined
      | some k => if k < 3 then .negated else .established) = t
    cases t <;> decide
  | _ => rfl

theorem naming_at_threshold (x : FactStatus) :
    review.expected .university (fun c => if c = .nameResearch then x else .established)
      (some 3) = x := by
  cases x <;> decide

theorem missing_research_strength :
    let e : Criterion → FactStatus := fun c => if c = .researchStrength then .negated else .established
    review.expected .otherSchool e none = .established ∧
    review.expected .independentCollege e none = .negated ∧
    review.expected .university e none = .negated ∧
    review.expected .university (fun _ => .established) none = .undetermined := by decide

end CnLaw.Semantics.HigherEducation.FoundingConditions
