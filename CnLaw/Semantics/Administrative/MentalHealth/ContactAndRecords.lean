import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 精神卫生法第46、47、82条 · 通讯探访、病历与诉权
2018-04-27 修正施行。北京市卫健委全文
https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992810.html
-/
namespace CnLaw.Semantics.MentalHealth.ContactAndRecords
open CnLaw CnLaw.Organization

/-- 监护人与近亲属重合时归监护人。身份尚未查明时逐候选身份分别求值。 -/
@[legal_model, legal_non_action] inductive Role where
  | patient
  | guardian
  | relativeOnly
  | outsider
  deriving DecidableEq

attribute [legal_auxiliary "已核实既非患者本人、也非其监护人或近亲属的范围外输入，不代表身份待核"] Role.outsider

@[legal_model] def respect : LegalModel (FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_059", "2018-04-27"⟩ 46 "1"
    "医疗机构及其医务人员应当尊重住院精神障碍患者的通讯和会见探访者等权利。").literalModel
    "住院且属于通讯、会见探访者等权利即触发尊重义务，暂时限制不消灭该义务。" "对象为精神障碍患者。" (fun inpatient coveredRight => inpatient.and coveredRight)

/-- 就住院患者的一次拟议限制判断禁令。 -/
@[legal_model] def contactBan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_059", "2018-04-27"⟩ 46 "1"
    "除在急性发病期或者为了避免妨碍治疗可以暂时性限制外，不得限制患者的通讯和会见探访者等权利。").literalModel
    "仅暂时限制且具备任一理由时排除禁令。" "医疗机构及其医务人员，限住院场景。"
    (fun temporary acute preventInterference => (temporary.and (acute.or preventInterference)).not)

theorem respect_cases (s right : FactStatus) :
    (respect.expected s right = .established ↔ s = .established ∧ right = .established) ∧
    (respect.expected s right = .negated ↔ s = .negated ∨ right = .negated) := by
  cases s <;> cases right <;> decide

theorem ban_cases (t a p : FactStatus) :
    (contactBan.expected t a p = .established ↔
      t = .negated ∨ (a = .negated ∧ p = .negated)) ∧
    (contactBan.expected t a p = .negated ↔
      t = .established ∧ (a = .established ∨ p = .established)) := by
  cases t <;> cases a <;> cases p <;> decide

/-- 对每个应记录的内容分别查履行，包括其他应记事项。通知须针对同一内容。 -/
@[legal_model] def documentation : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_059", "2018-04-27"⟩ 47 "1"
    "医疗机构及其医务人员应当在病历资料中如实记录精神障碍患者的病情、治疗措施、用药情况、实施约束、隔离措施等内容，并如实告知患者或者其监护人。").literalModel
    "如实记录并如实告知至少一方。" "核履行，不以查阅资格为条件。"
    (fun recorded toldPatient toldGuardian => recorded.and (toldPatient.or toldGuardian))

theorem documentation_cases (r p g : FactStatus) :
    (documentation.expected r p g = .established ↔
      r = .established ∧ (p = .established ∨ g = .established)) ∧
    (documentation.expected r p g = .negated ↔
      r = .negated ∨ (p = .negated ∧ g = .negated)) := by
  cases r <;> cases p <;> cases g <;> decide

@[legal_model] def access : LegalModel (Role → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_059", "2018-04-27"⟩ 47 "1"
    "患者及其监护人可以查阅、复制病历资料；但是，患者查阅、复制病历资料可能对其治疗产生不利影响的除外。").literalModel
    "按但书主语，治疗风险只排除患者本人的查阅、复制权。" "否定仅指本句不赋权。"
    (fun role risk => match role with
      | .patient => risk.not
      | .guardian => .established
      | _ => .negated)

/-- 第47条列明的查阅、复制主体，尚须另查患者本人但书。 -/
@[legal_model] def accessRoles : LegalModel (List Role) :=
  access.withExpected [.patient, .guardian] "查阅、复制主体为患者及其监护人。" "仅列主体，未适用治疗风险但书。"

@[legal_model] def accessRoleMapping : LegalModel.EnumerationMapping accessRoles :=
  accessRoles.mapAtoms [("患者", .patient), ("监护人", .guardian)]

theorem access_cases (r : Role) (risk : FactStatus) :
    (access.expected r risk = .established ↔
      r = .guardian ∨ (r = .patient ∧ risk = .negated)) ∧
    (access.expected r risk = .undetermined ↔ r = .patient ∧ risk = .undetermined) := by
  cases r <;> cases risk <;> decide

/-- 拟定保存期所含完整公历年数，未核定期限与零年分开。 -/
@[legal_model] def retention : LegalModel (Option Nat → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_059", "2018-04-27"⟩ 47 "1"
    "病历资料保存期限不得少于三十年。").literalModel
    "医疗机构保存期限下限含三十年。" "不推定起算点或销毁许可。"
    (fun years => match years with
      | none => .undetermined
      | some n => FactStatus.ofBool (decide (30 ≤ n)))

theorem retention_cases (years : Option Nat) :
    (retention.expected years = .established ↔ ∃ n, years = some n ∧ 30 ≤ n) ∧
    (retention.expected years = .negated ↔ ∃ n, years = some n ∧ n < 30) ∧
    (retention.expected years = .undetermined ↔ years = none) := by
  cases years with
  | none => simp [LawSource.SourceText.literalModel, LegalModel.literal, retention]
  | some n =>
    by_cases h : 30 ≤ n
    · simp [LawSource.SourceText.literalModel, LegalModel.literal, retention, h, Nat.not_lt.mpr h, FactStatus.ofBool]
    · simp [LawSource.SourceText.literalModel, LegalModel.literal, retention, h, Nat.lt_of_not_ge h, FactStatus.ofBool]

/-- 对同一涉及行政机关、医疗机构或其他有关单位和个人的行为，核对主张内容。 -/
@[legal_model] def suit : LegalModel (Role → FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_059", "2018-04-27"⟩ 82 "1"
    "精神障碍患者或者其监护人、近亲属认为行政机关、医疗机构或者其他有关单位和个人违反本法规定侵害患者合法权益的，可以依法提起诉讼。").literalModel
    "列明主体认为违反本法且由此侵害患者权益即可依法起诉。" "不判定受理、损害赔偿或胜诉。"
    (fun role allegesBreach allegesResultingInfringement =>
      if role = .outsider then .negated else allegesBreach.and allegesResultingInfringement)

/-- 近亲属与监护人重合者已计入监护人，第三项保留其余近亲属。 -/
@[legal_model] def suitRoles : LegalModel (List Role) :=
  suit.withExpected [.patient, .guardian, .relativeOnly] "列明患者、监护人和近亲属。"
    "仅列主体，主张内容由起诉模型另核。"

@[legal_model] def suitRoleMapping : LegalModel.EnumerationMapping suitRoles :=
  suitRoles.mapAtoms [("精神障碍患者", .patient), ("监护人", .guardian), ("近亲属", .relativeOnly)]

theorem suit_cases (r : Role) (b i : FactStatus) :
    (suit.expected r b i = .established ↔
      (r = .patient ∨ r = .guardian ∨ r = .relativeOnly) ∧ b = .established ∧ i = .established) ∧
    (suit.expected r b i = .negated ↔ r = .outsider ∨ b = .negated ∨ i = .negated) := by
  cases r <;> cases b <;> cases i <;> decide

/-- 即使急性期允许暂时限制探访，也不能据此拒绝监护人查阅。 -/
theorem temporary_limit_preserves_rights (purpose risk : FactStatus) :
    contactBan.expected .established .established purpose = .negated ∧
    respect.expected .established .established = .established ∧
    access.expected .guardian risk = .established := by
  cases purpose <;> cases risk <;> decide

theorem relative_can_sue_without_access (risk : FactStatus) :
    access.expected .relativeOnly risk = .negated ∧
    suit.expected .relativeOnly .established .established = .established := by
  cases risk <;> decide

/-- 集合相等不能排除词项错配，分别核对两条的原词和对应身份。 -/
example :
    accessRoleMapping.entries = [("患者", [.patient]), ("监护人", [.guardian])] ∧
    suitRoleMapping.entries =
      [("精神障碍患者", [.patient]), ("监护人", [.guardian]), ("近亲属", [.relativeOnly])] :=
  ⟨rfl, rfl⟩

/-- 风险已排除、两项主张均具备时，逐一核对明列主体与实际赋权范围。 -/
example (r : Role) :
    (access.expected r .negated = .established ↔ r ∈ accessRoles.expected) ∧
    (suit.expected r .established .established = .established ↔ r ∈ suitRoles.expected) := by
  cases r <;> decide

example :
    access.expected .patient .undetermined = .undetermined ∧
    suit.expected .outsider .established .established = .negated ∧
    suit.expected .relativeOnly .established .negated = .negated ∧
    contactBan.expected .established .negated .established = .negated ∧
    contactBan.expected .negated .established .established = .established ∧
    contactBan.expected .undetermined .established .negated = .undetermined ∧
    access.expected .guardian .established = .established ∧
    access.expected .patient .established = .negated ∧
    documentation.expected .negated .established .established = .negated ∧
    documentation.expected .established .negated .established = .established ∧
    retention.expected (some 29) = .negated ∧ retention.expected (some 30) = .established ∧
    suit.expected .patient .established .undetermined = .undetermined := by decide

@[legal_model, legal_non_action] inductive Clause where
  | respect
  | contactBan
  | documentation
  | access
  | retention
  | suit
  deriving DecidableEq

@[legal_model] def respectText : LegalModel (List Clause) :=
  respect.withExpected [.respect]

@[legal_model] def respectMapping : LegalModel.EnumerationMapping respectText :=
  respectText.mapSingleExplicit
    "医疗机构及其医务人员应当尊重住院精神障碍患者的通讯和会见探访者等权利" [.respect]

@[norm_projection] def respectProjection : LegalModel.EnumerationProjection respectText :=
  respectMapping.statement .duty "医疗机构及其医务人员"
    (decode := respectMapping.decodeExact
      "尊重住院精神障碍患者的通讯和会见探访者等权利"
      "医疗机构及其医务人员应当尊重住院精神障碍患者的通讯和会见探访者等权利")
    (prerequisites := ["患者住院"])

@[legal_model] def contactBanText : LegalModel (List Clause) :=
  contactBan.withExpected [.contactBan]

@[legal_model] def contactBanMapping : LegalModel.EnumerationMapping contactBanText :=
  contactBanText.mapSingleExplicit
    "除在急性发病期或者为了避免妨碍治疗可以暂时性限制外，不得限制患者的通讯和会见探访者等权利" [.contactBan]

@[norm_projection] def contactBanProjection : LegalModel.EnumerationProjection contactBanText :=
  contactBanMapping.statement .prohibition "医疗机构及其医务人员"
    (decode := contactBanMapping.decodeExact
      "限制患者的通讯和会见探访者等权利"
      "除在急性发病期或者为了避免妨碍治疗可以暂时性限制外，不得限制患者的通讯和会见探访者等权利")
    (exceptions := ["在急性发病期或者为了避免妨碍治疗可以暂时性限制"])

@[legal_model] def documentationText : LegalModel (List Clause) :=
  documentation.withExpected [.documentation]

@[legal_model] def documentationMapping : LegalModel.EnumerationMapping documentationText :=
  documentationText.mapSingleExplicit
    "医疗机构及其医务人员应当在病历资料中如实记录精神障碍患者的病情、治疗措施、用药情况、实施约束、隔离措施等内容，并如实告知患者或者其监护人" [.documentation]

@[norm_projection] def documentationProjection : LegalModel.EnumerationProjection documentationText :=
  documentationMapping.statement .duty "医疗机构及其医务人员"
    (decode := documentationMapping.decodeExact
      "在病历资料中如实记录精神障碍患者的病情、治疗措施、用药情况、实施约束、隔离措施等内容，并如实告知患者或者其监护人"
      "医疗机构及其医务人员应当在病历资料中如实记录精神障碍患者的病情、治疗措施、用药情况、实施约束、隔离措施等内容，并如实告知患者或者其监护人")

@[legal_model] def accessText : LegalModel (List Clause) :=
  access.withExpected [.access]

@[legal_model] def accessMapping : LegalModel.EnumerationMapping accessText :=
  accessText.mapSingleExplicit
    "患者及其监护人可以查阅、复制病历资料；但是，患者查阅、复制病历资料可能对其治疗产生不利影响的除外" [.access]

@[norm_projection] def accessProjection : LegalModel.EnumerationProjection accessText :=
  accessMapping.statement .right "患者及其监护人"
    (decode := accessMapping.decodeExact
      "查阅、复制病历资料"
      "患者及其监护人可以查阅、复制病历资料；但是，患者查阅、复制病历资料可能对其治疗产生不利影响的除外")
    (exceptions := ["患者查阅、复制病历资料可能对其治疗产生不利影响的除外"])

@[legal_model] def retentionText : LegalModel (List Clause) :=
  retention.withExpected [.retention]

@[legal_model] def retentionMapping : LegalModel.EnumerationMapping retentionText :=
  retentionText.mapSingleExplicit
    "病历资料保存期限不得少于三十年" [.retention]

@[norm_projection] def retentionProjection : LegalModel.EnumerationProjection retentionText :=
  retentionMapping.statement .duty "医疗机构"
    (decode := retentionMapping.decodeExact
      "病历资料保存期限不得少于三十年"
      "病历资料保存期限不得少于三十年")
    (quantityConstraint := some "三十年")

@[legal_model] def suitText : LegalModel (List Clause) :=
  suit.withExpected [.suit]

@[legal_model] def suitMapping : LegalModel.EnumerationMapping suitText :=
  suitText.mapSingleExplicit
    "精神障碍患者或者其监护人、近亲属认为行政机关、医疗机构或者其他有关单位和个人违反本法规定侵害患者合法权益的，可以依法提起诉讼" [.suit]

@[norm_projection] def suitProjection : LegalModel.EnumerationProjection suitText :=
  suitMapping.statement .right "精神障碍患者或者其监护人、近亲属"
    (decode := suitMapping.decodeExact
      "依法提起诉讼"
      "精神障碍患者或者其监护人、近亲属认为行政机关、医疗机构或者其他有关单位和个人违反本法规定侵害患者合法权益的，可以依法提起诉讼")
    (prerequisites := ["认为行政机关、医疗机构或者其他有关单位和个人违反本法规定侵害患者合法权益"])

end CnLaw.Semantics.MentalHealth.ContactAndRecords
