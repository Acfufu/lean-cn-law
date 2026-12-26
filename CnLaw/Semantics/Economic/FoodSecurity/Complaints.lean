import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Establishment

/-!
# 《中华人民共和国粮食安全保障法》第64、65条：收到举报与失职处分
2023-12-29 通过，2024-06-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_a42c9f9bfd5c4cdb9b7a4823a204f015.html

每次检查同一事项、机关、时点及一名候选责任人。层级按相对于县级的位置输入。
未查清、证据冲突均取未定。否定仅排除所查路径。
-/

namespace CnLaw.Semantics.Economic.FoodSecurity.Complaints
open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel
open CnLaw.Semantics.Constitution.LocalOrgans (Level)
open FactStatus

@[legal_model, legal_non_action] inductive Channel where
  | supervision | complaint | report
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Ground where
  | nonperformance | abuse | neglect | favoritism
  deriving DecidableEq, Repr

/-- 只比较层级，不推定部门有相应职责。 -/
@[legal_model] def countyUp : Option Level → FactStatus
  | none => .undetermined
  | some .belowCounty => .negated
  | some .county | some .aboveCounty => .established

/-- 第64条第1款。检查适用机关是否缺少任一项工作。 -/
@[legal_model] def creditOmission :
    LegalModel (Option Level → FactStatus → FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 64) "1"
    "县级以上人民政府发展改革、农业农村、粮食和储备等主管部门应当加强粮食安全信用体系建设，建立粮食生产经营者信用记录。").literalModel
    "主管部门须兼顾体系建设和生产经营者信用记录。"
    "等主管部门保持开放，单个投诉不构成失信认定。"
    (fun level competent strengthened recorded =>
      ((countyUp level).and competent).and (strengthened.and recorded).not)

theorem credit_omission_iff (l : Option Level) (c s r : FactStatus) :
    creditOmission.expected l c s r = established ↔
      (l = some .county ∨ l = some .aboveCounty) ∧ c = established ∧
        (s = negated ∨ r = negated) := by
  have h : countyUp l = established ↔ l = some .county ∨ l = some .aboveCounty := by
    cases l with
    | none => decide
    | some level => cases level <;> decide
  simp only [creditOmission, SourceText.literalModel, LegalModel.literal, and_eq_established_iff,
    h, not_eq_established_iff, and_eq_negated_iff, and_assoc]

theorem credit_omission_negated_iff (l : Option Level) (c s r : FactStatus) :
    creditOmission.expected l c s r = negated ↔
      l = some .belowCounty ∨ c = negated ∨ (s = established ∧ r = established) := by
  have h : countyUp l = negated ↔ l = some .belowCounty := by
    cases l with
    | none => decide
    | some level => cases level <;> decide
  simp only [creditOmission, SourceText.literalModel, LegalModel.literal, and_eq_negated_iff,
    h, not_eq_negated_iff, and_eq_established_iff, or_assoc]

/-- 第64条第2款前段。首个事实指主体为单位或个人，监督对象限定为粮食安全保障工作。 -/
@[legal_model] def participation :
    LegalModel (Channel → FactStatus → Option Level → FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 64) "2"
    "单位、个人有权对粮食安全保障工作进行监督，对违反本法的行为向县级以上人民政府有关部门进行投诉、举报").literalModel
    "一般监督不要求已有违法行为，投诉举报另核对象和受理机关。"
    "对象是否属于违反本法的行为待核时保留未定，不据此拒绝处理。"
    (fun channel participant level relevant violation =>
      match channel with
      | .supervision => participant
      | .complaint | .report => participant.and ((countyUp level).and (relevant.and violation)))

theorem recipient_boundary (v : FactStatus) :
    participation.expected .complaint established (some .county) established v = v ∧
    participation.expected .report established (some .aboveCounty) established v = v ∧
    participation.expected .report established none established established = undetermined ∧
    participation.expected .supervision established none negated negated = established := by
  cases v <;> exact ⟨rfl, rfl, rfl, rfl⟩

theorem participation_routes (p d v : FactStatus) (l : Option Level) :
    participation.expected .supervision p l d v = p ∧
    participation.expected .complaint p l d v = p.and ((countyUp l).and (d.and v)) ∧
    participation.expected .report p l d v = p.and ((countyUp l).and (d.and v)) :=
  ⟨rfl, rfl, rfl⟩

/-- 第64条第2款后段。按规定处理与及时性分别查明。 -/
@[legal_model] def handlingOmission :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 64) "2"
    "接到投诉、举报的部门应当按照规定及时处理。").literalModel
    "接到任一种即应按规定及时处理，检验处理义务是否落空。"
    "限本款接收部门，不设固定日数，不以举报属实为处理前提。"
    (fun complaint report proper timely =>
      (complaint.or report).and (proper.and timely).not)

theorem handling_iff (c r p t : FactStatus) :
    handlingOmission.expected c r p t = established ↔
      (c = established ∨ r = established) ∧ (p = negated ∨ t = negated) := by
  simp only [handlingOmission, SourceText.literalModel, LegalModel.literal, and_eq_established_iff,
    or_eq_established_iff, not_eq_established_iff, and_eq_negated_iff]

theorem handling_negated_iff (c r p t : FactStatus) :
    handlingOmission.expected c r p t = negated ↔
      (c = negated ∧ r = negated) ∨ (p = established ∧ t = established) := by
  simp only [handlingOmission, SourceText.literalModel, LegalModel.literal, and_eq_negated_iff,
    or_eq_negated_iff, not_eq_negated_iff, and_eq_established_iff]

/-- 第65条。以同一机关的行为和同一人的责任为输入，分别检验两类责任身份。 -/
@[legal_model] def discipline :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus →
      (Ground → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 65) "1"
    "违反本法规定，地方人民政府和县级以上人民政府有关部门不履行粮食安全保障工作职责或者有其他滥用职权、玩忽职守、徇私舞弊行为的，对负有责任的领导人员和直接责任人员依法给予处分。").literalModel
    "机关范围、违反本法、至少一类行为、本人责任身份均成立时依法处分。"
    "非履职须独立认定，不能仅凭处理迟延推定。不选择处分种类。"
    (fun localGov level relevant unlawful grounds responsibleLeader directlyResponsible =>
      ((localGov.or ((countyUp level).and relevant)).and unlawful).and
        (((grounds .nonperformance).or ((grounds .abuse).or
          ((grounds .neglect).or (grounds .favoritism)))).and
          (responsibleLeader.or directlyResponsible)))

theorem discipline_iff (g d v a b : FactStatus) (l : Option Level) (f : Ground → FactStatus) :
    discipline.expected g l d v f a b = established ↔
      (g = established ∨ countyUp l = established ∧ d = established) ∧ v = established ∧
      (f .nonperformance = established ∨ f .abuse = established ∨
       f .neglect = established ∨ f .favoritism = established) ∧
      (a = established ∨ b = established) := by
  simp only [discipline, SourceText.literalModel, LegalModel.literal, and_eq_established_iff,
    or_eq_established_iff, and_assoc]

theorem discipline_negated_iff (g d v a b : FactStatus) (l : Option Level) (f : Ground → FactStatus) :
    discipline.expected g l d v f a b = negated ↔
      (g = negated ∧ (countyUp l = negated ∨ d = negated)) ∨ v = negated ∨
      (f .nonperformance = negated ∧ f .abuse = negated ∧
       f .neglect = negated ∧ f .favoritism = negated) ∨
      (a = negated ∧ b = negated) := by
  simp only [discipline, SourceText.literalModel, LegalModel.literal, and_eq_negated_iff,
    or_eq_negated_iff, or_assoc]

/-- 仅考察本次处理欠缺被认定为不履职的路径，其他行为另用 discipline 检验。 -/
theorem late_report_case (qualified leader direct : FactStatus) :
    discipline.expected negated (some .county) established established
      (fun x => match x with
        | .nonperformance =>
          (handlingOmission.expected negated established established negated).and qualified
        | _ => negated) leader direct = qualified.and (leader.or direct) := by
  cases qualified <;> cases leader <;> cases direct <;> rfl

example : participation.expected .report established (some .belowCounty) established established =
    negated := rfl
example : participation.expected .report established (some .county) established undetermined =
    undetermined := rfl
example : handlingOmission.expected negated established established negated = established := rfl
example : handlingOmission.expected established negated established established = negated := rfl
example : handlingOmission.expected negated undetermined negated negated = undetermined := rfl
example : creditOmission.expected (some .county) established established negated = established := rfl
example : creditOmission.expected (some .aboveCounty) established established established = negated := rfl

/- 同一县级部门的迟延已认定违反本法，分别改变个人责任和不履职认定。 -/
example : discipline.expected negated (some .county) established established
    (fun x => if x = .nonperformance then established else negated)
    negated established = established := rfl
example : discipline.expected negated (some .county) established established
    (fun x => if x = .nonperformance then established else negated)
    undetermined negated = undetermined := rfl
example : discipline.expected negated (some .county) established established
    (fun x => if x = .nonperformance then undetermined else negated)
    negated negated = negated := rfl

theorem government_boundary (l : Option Level) :
    discipline.expected established l negated established
      (fun x => if x = .neglect then established else negated) negated established = established := by
  cases l with
  | none => rfl
  | some level => cases level <;> rfl

example : discipline.expected negated (some .belowCounty) established established
    (fun _ => established) established negated = negated := rfl
example : discipline.expected negated (some .county) established established
    (fun _ => established) negated negated = negated := rfl
example : discipline.expected negated none established established
    (fun _ => established) established negated = undetermined := rfl

theorem responsibility_pending (f : Ground → FactStatus)
    (h : f .abuse = established) :
    discipline.expected negated (some .county) established established f
      undetermined negated = undetermined := by
  change (((negated.or ((countyUp (some .county)).and established)).and established).and
    (((f .nonperformance).or ((f .abuse).or ((f .neglect).or (f .favoritism)))).and
      (undetermined.or negated))) = undetermined
  simp only [h, established_or, or_established] <;> rfl

/-! 第64条第2款按两条抽取记录拆开，保留共同款号。 -/
@[legal_model, legal_non_action] inductive Measure where
  | strengthenSystem | recordOperators
  | handleAsRequired | handlePromptly
  | disciplineResponsibleLeaders | disciplineDirectStaff
  deriving DecidableEq, Repr

@[legal_model] def creditScope : LegalModel (List Measure) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 64) "1"
    "县级以上人民政府发展改革、农业农村、粮食和储备等主管部门应当加强粮食安全信用体系建设，建立粮食生产经营者信用记录。").literalModel
    "加强粮食安全信用体系建设，建立粮食生产经营者信用记录。"
    "仅对照第64条第1款中本记录所列事项。"
    [.strengthenSystem, .recordOperators]

@[legal_model] def creditMap : EnumerationMapping creditScope :=
  creditScope.mapSingleExplicit
    "县级以上人民政府发展改革、农业农村、粮食和储备等主管部门应当加强粮食安全信用体系建设，建立粮食生产经营者信用记录。"
    [.strengthenSystem, .recordOperators]

@[norm_projection] def creditProjection : EnumerationProjection creditScope :=
  creditMap.statement .duty "县级以上人民政府发展改革、农业农村、粮食和储备等主管部门"
    (decode := fun text =>
      if text == "应当建立粮食生产经营者信用记录" then some [.recordOperators]
      else creditMap.decodeExact "应当加强粮食安全信用体系建设，建立粮食生产经营者信用记录"
        creditScope.quotation text)
    (wrongActors := ["县级以下人民政府有关部门"])
    (wrongStatements := ["应当建立粮食生产经营者信用记录"])

@[legal_model] def rightsScope : LegalModel (List Channel) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 64) "2"
    "单位、个人有权对粮食安全保障工作进行监督，对违反本法的行为向县级以上人民政府有关部门进行投诉、举报").literalModel
    "监督粮食安全保障工作并可向县级以上有关部门投诉、举报违法行为。"
    "仅对照第64条第2款中本记录所列事项。"
    [.supervision, .complaint, .report]

@[legal_model] def rightsMap : EnumerationMapping rightsScope :=
  rightsScope.mapSingleExplicit
    "单位、个人有权对粮食安全保障工作进行监督，对违反本法的行为向县级以上人民政府有关部门进行投诉、举报"
    [.supervision, .complaint, .report]

@[norm_projection] def rightsProjection : EnumerationProjection rightsScope :=
  rightsMap.statement .right "单位、个人"
    (decode := fun text =>
      if text == "有权对粮食安全保障工作进行监督" then some [.supervision]
      else rightsMap.decodeExact "有权对粮食安全保障工作进行监督，对违反本法的行为向县级以上人民政府有关部门进行投诉、举报"
        rightsScope.quotation text)
    (wrongActors := ["仅限单位"])
    (wrongStatements := ["有权对粮食安全保障工作进行监督"])

@[legal_model] def receiptScope : LegalModel (List Measure) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 64) "2"
    "接到投诉、举报的部门应当按照规定及时处理。").literalModel
    "接到投诉或举报后按照规定及时处理。"
    "仅对照第64条第2款中本记录所列事项。"
    [.handleAsRequired, .handlePromptly]

@[legal_model] def receiptMap : EnumerationMapping receiptScope :=
  receiptScope.mapSingleExplicit
    "接到投诉、举报的部门应当按照规定及时处理。"
    [.handleAsRequired, .handlePromptly]

@[norm_projection] def receiptProjection : EnumerationProjection receiptScope :=
  receiptMap.statement .duty "接到投诉、举报的部门"
    (decode := fun text =>
      if text == "应当按照规定处理" then some [.handleAsRequired]
      else receiptMap.decodeExact "应当按照规定及时处理"
        receiptScope.quotation text)
    (prerequisites := ["接到投诉、举报"])
    (proceduralTiming := some "及时")
    (wrongActors := ["投诉人"])
    (wrongStatements := ["应当按照规定处理"])

/-- 第65条的行为要件。各项可并存，任何一项成立即可满足行为要件。 -/
@[legal_model] def groundScope : LegalModel (List Ground) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 65) "1"
    "违反本法规定，地方人民政府和县级以上人民政府有关部门不履行粮食安全保障工作职责或者有其他滥用职权、玩忽职守、徇私舞弊行为的，对负有责任的领导人员和直接责任人员依法给予处分。").literalModel
    "不履行粮食安全保障工作职责或者有其他滥用职权、玩忽职守、徇私舞弊行为。"
    "逐项查明，同一行为的定性与个人归责分别输入。"
    [.nonperformance, .abuse, .neglect, .favoritism]

@[legal_model] def groundMap : EnumerationMapping groundScope :=
  groundScope.mapAtoms [("不履行粮食安全保障工作职责", .nonperformance),
    ("滥用职权", .abuse), ("玩忽职守", .neglect), ("徇私舞弊", .favoritism)]

@[legal_model] def sanctionScope : LegalModel (List Measure) :=
  (SourceText.inEdition ⟨"cn_05_065", "2023-12-29"⟩ (.ordinary 65) "1"
    "违反本法规定，地方人民政府和县级以上人民政府有关部门不履行粮食安全保障工作职责或者有其他滥用职权、玩忽职守、徇私舞弊行为的，对负有责任的领导人员和直接责任人员依法给予处分。").literalModel
    "对负有责任的领导人员和直接责任人员依法给予处分。"
    "仅对照第65条第1款中本记录所列事项。"
    [.disciplineResponsibleLeaders, .disciplineDirectStaff]

@[legal_model] def sanctionMap : EnumerationMapping sanctionScope :=
  sanctionScope.mapSingleExplicit
    "违反本法规定，地方人民政府和县级以上人民政府有关部门不履行粮食安全保障工作职责或者有其他滥用职权、玩忽职守、徇私舞弊行为的，对负有责任的领导人员和直接责任人员依法给予处分。"
    [.disciplineResponsibleLeaders, .disciplineDirectStaff]

@[norm_projection] def sanctionProjection : EnumerationProjection sanctionScope :=
  sanctionMap.statement .penalty "地方人民政府和县级以上人民政府有关部门"
    (decode := fun text =>
      if text == "对负有责任的领导人员依法给予处分" then some [.disciplineResponsibleLeaders]
      else sanctionMap.decodeExact "对负有责任的领导人员和直接责任人员依法给予处分"
        sanctionScope.quotation text)
    (prerequisites := ["违反本法规定", "不履行粮食安全保障工作职责或者有其他滥用职权、玩忽职守、徇私舞弊行为"])
    (wrongActors := ["县级以上地方人民政府"])
    (variants := [(fun _ => "对全体领导人员依法给予处分", none)])
    (wrongStatements := ["对负有责任的领导人员依法给予处分"])

end CnLaw.Semantics.Economic.FoodSecurity.Complaints
