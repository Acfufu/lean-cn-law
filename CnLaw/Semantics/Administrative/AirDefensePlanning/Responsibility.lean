import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Shared.OpenEnumeration

/-!
# 《中华人民共和国人民防空法》第50、51条（2009-08-27 修正）
https://gdb.fujian.gov.cn/xxgk/zfxxgk/zc/flfg/202301/t20230106_6087841.htm

每次评价同一主体的同一行为。清单列出按现有证据仍可能的条内结论，
多项表示备选。犯罪认定由外部提供，逐条评价，不合并处罚。
-/

namespace CnLaw.Semantics.AirDefensePlanning.Responsibility
open CnLaw CnLaw.Organization CnLaw.Semantics.ComparisonConditions
open FactStatus

/-- outside 仅表示未落入本条，其他三项分别指治安管理处罚法转引、行政处分和刑事追责。 -/
@[legal_model, legal_non_action] inductive Route where
  | outside | publicSecurity | discipline | criminal
  deriving DecidableEq, Repr

attribute [legal_auxiliary "仅标记未落入本条范围的可能性，不表示法条列举的责任后果或其他责任的免除"] Route.outside

@[legal_source] def facilities : LawSource.SourceText :=
  .inEdition ⟨"cn_04_031", "2009-08-27"⟩ (.ordinary 50) "1"
    "违反本法规定，故意损坏人民防空设施或者在人民防空工程内生产、储存爆炸、剧毒、易燃、放射性等危险品，尚不构成犯罪的，依照治安管理处罚法的有关规定处罚；构成犯罪的，依法追究刑事责任。"

@[legal_source] def personnel : LawSource.SourceText :=
  .inEdition ⟨"cn_04_031", "2009-08-27"⟩ (.ordinary 51) "1"
    "人民防空主管部门的工作人员玩忽职守、滥用职权、徇私舞弊或者有其他违法、失职行为构成犯罪的，依法追究刑事责任；尚不构成犯罪的，依法给予行政处分。"

@[legal_model] def referral : LegalModel (List Route) :=
  (facilities.atPosition (.ordinary 50) "1"
    "违反本法规定，故意损坏人民防空设施或者在人民防空工程内生产、储存爆炸、剧毒、易燃、放射性等危险品，尚不构成犯罪的，依照治安管理处罚法的有关规定处罚").literalModel
    "第50条非罪时转引治安管理处罚法。" "不指定具体处罚。" [.publicSecurity]

@[legal_model] def referralMap : LegalModel.EnumerationMapping referral :=
  referral.mapSingleExplicit
    "违反本法规定，故意损坏人民防空设施或者在人民防空工程内生产、储存爆炸、剧毒、易燃、放射性等危险品，尚不构成犯罪的，依照治安管理处罚法的有关规定处罚" [.publicSecurity]

@[norm_projection] def referralProjection : LegalModel.EnumerationProjection referral :=
  referralMap.statement .penalty
    "违反本法规定，故意损坏人民防空设施或者在人民防空工程内生产、储存爆炸、剧毒、易燃、放射性等危险品的当事人"
    (decode := referralMap.decodeWrapped
      "违反本法规定，故意损坏人民防空设施或者在人民防空工程内生产、储存爆炸、剧毒、易燃、放射性等危险品，" "")
    (prerequisites := ["故意损坏人民防空设施或在人民防空工程内生产、储存危险品", "尚不构成犯罪"])
    (wrongActors := ["人民防空主管部门的工作人员"])
    (variants := [(fun _ => "尚不构成犯罪的，依法给予行政处分", none)])

@[legal_model] def facilityCrime : LegalModel (List Route) :=
  (facilities.atPosition (.ordinary 50) "1" "构成犯罪的，依法追究刑事责任").literalModel
    "第50条构成犯罪时依法追究刑事责任。" "仅指前段行为，不认定罪名。" [.criminal]

@[legal_model] def facilityCrimeMap : LegalModel.EnumerationMapping facilityCrime :=
  facilityCrime.mapSingleExplicit "构成犯罪的，依法追究刑事责任" [.criminal]

@[norm_projection] def facilityCrimeProjection : LegalModel.EnumerationProjection facilityCrime :=
  facilityCrimeMap.statement .penalty
    "违反本法规定，故意损坏人民防空设施或者在人民防空工程内生产、储存爆炸、剧毒、易燃、放射性等危险品的当事人"
    (prerequisites := ["故意损坏人民防空设施或在人民防空工程内生产、储存危险品", "构成犯罪"])
    (wrongActors := ["人民防空主管部门的工作人员"])
    (variants := [(fun _ => "尚不构成犯罪的，依照治安管理处罚法的有关规定处罚", none)])

@[legal_model] def staffCrime : LegalModel (List Route) :=
  (personnel.atPosition (.ordinary 51) "1"
    "人民防空主管部门的工作人员玩忽职守、滥用职权、徇私舞弊或者有其他违法、失职行为构成犯罪的，依法追究刑事责任").literalModel
    "第51条构成犯罪时依法追究刑事责任。" "限该条所列工作人员行为。" [.criminal]

@[legal_model] def staffCrimeMap : LegalModel.EnumerationMapping staffCrime :=
  staffCrime.mapSingleExplicit
    "人民防空主管部门的工作人员玩忽职守、滥用职权、徇私舞弊或者有其他违法、失职行为构成犯罪的，依法追究刑事责任" [.criminal]

@[norm_projection] def staffCrimeProjection : LegalModel.EnumerationProjection staffCrime :=
  staffCrimeMap.statement .penalty "人民防空主管部门的工作人员"
    (decode := staffCrimeMap.decodeWrapped
      "人民防空主管部门的工作人员玩忽职守、滥用职权、徇私舞弊或者有其他违法、失职行为" "")
    (prerequisites := ["玩忽职守、滥用职权、徇私舞弊或者有其他违法、失职行为", "构成犯罪"])
    (wrongActors := ["人民防空主管部门"])
    (variants := [(fun _ => "尚不构成犯罪的，依法给予行政处分", none)])

@[legal_model] def sanction : LegalModel (List Route) :=
  (personnel.atPosition (.ordinary 51) "1" "尚不构成犯罪的，依法给予行政处分").literalModel
    "第51条非罪时依法给予行政处分。" "不推定处分种类或幅度。" [.discipline]

@[legal_model] def sanctionMap : LegalModel.EnumerationMapping sanction :=
  sanction.mapSingleExplicit "尚不构成犯罪的，依法给予行政处分" [.discipline]

@[norm_projection] def sanctionProjection : LegalModel.EnumerationProjection sanction :=
  sanctionMap.statement .penalty "人民防空主管部门的工作人员"
    (prerequisites := ["玩忽职守、滥用职权、徇私舞弊或者有其他违法、失职行为", "尚不构成犯罪"])
    (wrongActors := ["人民防空主管部门"])
    (variants := [(fun _ => "尚不构成犯罪的，依照治安管理处罚法的有关规定处罚", none)])

/-- 缺证时保留两种补全。先判适用范围，再按同一行为的犯罪认定选择后果。 -/
@[legal_auxiliary "按三值证据保留肯定、否定或两支备选，不解释具体规范"]
private def alternatives {α : Type} (s : FactStatus) (yes no : List α) : List α :=
  match s with
  | .established => yes
  | .negated => no
  | .undetermined => yes ++ no

@[legal_model] structure Incident where
  violatesLaw : FactStatus
  damagesFacility : FactStatus
  intentionalDamage : FactStatus
  insideWorks : FactStatus
  production : FactStatus
  storage : FactStatus
  explosive : FactStatus
  highlyToxic : FactStatus
  flammable : FactStatus
  radioactive : FactStatus
  otherDangerous : FactStatus

@[legal_model] def hazardous (x : Incident) : FactStatus :=
  (Residual.explicit Incident.otherDangerous).assess
    (x.explosive.or (x.highlyToxic.or (x.flammable.or x.radioactive))) x

@[legal_model] def facilityScope (x : Incident) : FactStatus :=
  x.violatesLaw.and ((x.damagesFacility.and x.intentionalDamage).or
    (x.insideWorks.and ((x.production.or x.storage).and (hazardous x))))

@[legal_model] def facilityRoutes : LegalModel (Incident → FactStatus → List Route) :=
  facilities.literalModel
    "违反本法限定两支。故意限定损坏，工程内限定生产、储存。非罪转引治安管理处罚法。"
    "仅核第50条的分流，不由其他条的物品清单自动决定等危险品。"
    (fun x crime => alternatives (facilityScope x)
      (alternatives crime facilityCrime.expected referral.expected) [.outside])
    (externalFacts := ["违反本法、损坏及故意、工程内行为、物品性质及未列名危险品认定、是否构成犯罪。"])

@[legal_model] structure StaffCase where
  departmentStaff : FactStatus
  neglect : FactStatus
  abuse : FactStatus
  malpractice : FactStatus
  otherIllegal : FactStatus
  otherDereliction : FactStatus

@[legal_model] def staffScope (x : StaffCase) : FactStatus :=
  x.departmentStaff.and ((Residual.explicit
    (fun y : StaffCase => y.otherIllegal.or y.otherDereliction)).assess
      (x.neglect.or (x.abuse.or x.malpractice)) x)

@[legal_model] def staffRoutes : LegalModel (StaffCase → FactStatus → List Route) :=
  personnel.literalModel
    "主管部门工作人员身份限定所有行为，包括其他违法、失职行为。非罪分支为行政处分。"
    "仅核第51条，不据身份推断违法或犯罪。"
    (fun x crime => alternatives (staffScope x)
      (alternatives crime staffCrime.expected sanction.expected) [.outside])
    (externalFacts := ["主管部门工作人员身份、各项行为的独立认定及是否构成犯罪。"])

/-- 第50条入围的充要条件。损坏分支无需证明工程内生产、储存。 -/
theorem facility_scope_iff (x : Incident) :
    facilityScope x = established ↔ x.violatesLaw = established ∧
      ((x.damagesFacility = established ∧ x.intentionalDamage = established) ∨
       (x.insideWorks = established ∧ (x.production = established ∨ x.storage = established) ∧
        (x.explosive = established ∨ x.highlyToxic = established ∨ x.flammable = established ∨
          x.radioactive = established ∨ x.otherDangerous = established))) := by
  simp only [facilityScope, hazardous, Residual.assess, and_eq_established_iff,
    or_eq_established_iff, or_assoc]

/-- 否定危险品须同时排除列举与兜底，不能把缺少列名当作反证。 -/
theorem dangerous_excluded_iff (x : Incident) :
    hazardous x = negated ↔ x.explosive = negated ∧ x.highlyToxic = negated ∧
      x.flammable = negated ∧ x.radioactive = negated ∧ x.otherDangerous = negated := by
  simp only [hazardous, Residual.assess, or_eq_negated_iff, and_assoc]

/-- 即使故意损坏已排除，工程内储存未列名物品仍须审查其危险品属性。 -/
theorem storage_residual (other crime : FactStatus) :
    let x : Incident := ⟨established, negated, undetermined, established, negated,
      established, negated, negated, negated, negated, other⟩
    facilityScope x = other ∧
      (.outside ∈ facilityRoutes.expected x crime ↔ other ≠ established) := by
  cases other <;> cases crime <;> decide

/-- 逐项锁定全部备选，包括范围与犯罪均待核时的三个不同结果。 -/
theorem facility_choices (x : Incident) (c : FactStatus) :
    let r := facilityRoutes.expected x c
    r.Nodup ∧ r ≠ [] ∧ .discipline ∉ r ∧
      (.outside ∈ r ↔ facilityScope x ≠ established) ∧
      (.criminal ∈ r ↔ facilityScope x ≠ negated ∧ c ≠ negated) ∧
      (.publicSecurity ∈ r ↔ facilityScope x ≠ negated ∧ c ≠ established) := by
  simp only [facilityRoutes, LawSource.SourceText.literalModel, LegalModel.literal]
  cases facilityScope x <;> cases c <;> decide

/-- 第51条身份是共同门槛，其他违法和其他失职各自足以满足行为部分。 -/
theorem staff_scope_iff (x : StaffCase) :
    staffScope x = established ↔ x.departmentStaff = established ∧
      (x.neglect = established ∨ x.abuse = established ∨ x.malpractice = established ∨
       x.otherIllegal = established ∨ x.otherDereliction = established) := by
  simp only [staffScope, Residual.assess, and_eq_established_iff, or_eq_established_iff, or_assoc]

theorem staff_choices (x : StaffCase) (c : FactStatus) :
    let r := staffRoutes.expected x c
    r.Nodup ∧ r ≠ [] ∧ .publicSecurity ∉ r ∧
      (.outside ∈ r ↔ staffScope x ≠ established) ∧
      (.criminal ∈ r ↔ staffScope x ≠ negated ∧ c ≠ negated) ∧
      (.discipline ∈ r ↔ staffScope x ≠ negated ∧ c ≠ established) := by
  simp only [staffRoutes, LawSource.SourceText.literalModel, LegalModel.literal]
  cases staffScope x <;> cases c <;> decide

/-- 两类行为都已排除或已确认未违反本法，才可确定第50条不适用。 -/
theorem facility_exclusion_iff (x : Incident) :
    facilityScope x = negated ↔ x.violatesLaw = negated ∨
      ((x.damagesFacility = negated ∨ x.intentionalDamage = negated) ∧
       (x.insideWorks = negated ∨ (x.production = negated ∧ x.storage = negated) ∨
        hazardous x = negated)) := by
  simp only [facilityScope, and_eq_negated_iff, or_eq_negated_iff]

theorem staff_exclusion_iff (x : StaffCase) :
    staffScope x = negated ↔ x.departmentStaff = negated ∨
      (x.neglect = negated ∧ x.abuse = negated ∧ x.malpractice = negated ∧
       x.otherIllegal = negated ∧ x.otherDereliction = negated) := by
  simp only [staffScope, Residual.assess, and_eq_negated_iff, or_eq_negated_iff, and_assoc]

/-- 同一行为同时符合两条前段时，只有犯罪已确认才得到完全相同的候选清单。
待定时刑事路径仍在两边，非罪备选依然不同。 -/
theorem coincident_routes_iff (x : Incident) (y : StaffCase) (c : FactStatus)
    (hx : facilityScope x = established) (hy : staffScope y = established) :
    facilityRoutes.expected x c = staffRoutes.expected y c ↔ c = established := by
  simp only [facilityRoutes, staffRoutes, LawSource.SourceText.literalModel, LegalModel.literal, hx, hy]
  cases c <;> decide

/-- 假设主管部门工作人员滥用职权故意损坏设施，已确认违反本法。
即使损坏不在工程内，非罪时两条仍分别指向治安处罚规范和行政处分。 -/
example :
    let x : Incident := ⟨established, established, established, negated, negated, negated,
      undetermined, undetermined, undetermined, undetermined, undetermined⟩
    let y : StaffCase := ⟨established, negated, established, negated, negated, negated⟩
    facilityRoutes.expected x negated = [.publicSecurity] ∧
    staffRoutes.expected y negated = [.discipline] ∧
    facilityRoutes.expected x established = staffRoutes.expected y established ∧
    facilityRoutes.expected { x with intentionalDamage := negated } established = [.outside] ∧
    staffRoutes.expected { y with abuse := undetermined } negated = [.discipline, .outside] ∧
    staffRoutes.expected { y with abuse := negated } negated = [.outside] ∧
    staffRoutes.expected { y with departmentStaff := undetermined } negated =
      [.discipline, .outside] := by decide

/-- 对工程内生产行为，仅改变未列名物品认定、列名属性、地点或是否违反本法。 -/
example :
    let x : Incident := ⟨established, negated, undetermined, established, established, negated,
      negated, negated, negated, negated, undetermined⟩
    facilityRoutes.expected x undetermined = [.criminal, .publicSecurity, .outside] ∧
    facilityRoutes.expected { x with otherDangerous := negated } undetermined = [.outside] ∧
    facilityRoutes.expected { x with radioactive := established } undetermined =
      [.criminal, .publicSecurity] ∧
    facilityRoutes.expected { x with radioactive := established, insideWorks := negated }
      negated = [.outside] ∧
    facilityRoutes.expected { x with radioactive := established, violatesLaw := negated }
      established = [.outside] := by decide

example :
    let y : StaffCase := ⟨established, negated, negated, negated, negated, established⟩
    staffRoutes.expected y undetermined = [.criminal, .discipline] ∧
    staffRoutes.expected { y with departmentStaff := negated } established = [.outside] ∧
    staffRoutes.expected { y with otherDereliction := negated } negated = [.outside] := by decide

end CnLaw.Semantics.AirDefensePlanning.Responsibility
