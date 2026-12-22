import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国妇女权益保障法》中的改正、处分与责任分流
2022-10-30 修订，2023-01-01 施行。
https://gzca.miit.gov.cn/zwgk/zcwj/zcfg/art/2022/art_47b4c78a8f52484587e1b198c52fa909.html

第79条、第80条第2款、第81、82条、第84条第2款、第85条。
每次核同一事件。可选身份不能归入法定范围时用 none，事实缺证或冲突用未定。
否定限于该项要件。处分按人核查，不能由单位违法推定个人直接负责。
-/

namespace CnLaw.Semantics.Social.WomenAccountability.CorrectionAndLiability
open CnLaw CnLaw.Organization FactStatus
open CnLaw.Semantics.OrganizationAuthority

@[legal_auxiliary "三值合取的否定条件"]
private theorem andNo (a b : FactStatus) :
    a.and b = negated ↔ a = negated ∨ b = negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定条件"]
private theorem orYes (a b : FactStatus) :
    a.or b = established ↔ a = established ∨ b = established := by
  cases a <;> cases b <;> decide

/-- 仅列本款处分对象，不凭职务推定责任。 -/
@[legal_model, legal_non_action] inductive Responsible where
  | supervisor | other
  deriving DecidableEq

@[legal_model] def reportStaff : LegalModel (List Responsible) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 79 "1"
        "直接负责的主管人员和其他直接责任人员"
     methods := [.literal]
     conclusion := "分别核定主管人员的直接负责关系或其他人员的直接责任。"
     scopeNote := "仅列本款处分对象，不凭职务推定责任。" },
   [.supervisor, .other]⟩

@[legal_model] def reportStaffTerms : LegalModel.EnumerationMapping reportStaff where
  entries := [("直接负责的主管人员", [.supervisor]),
    ("其他直接责任人员", [.other])]

/-- 报告义务适用与事实上未报告须分别核实。 -/
@[legal_model] def reportGround (duty omitted : FactStatus) : FactStatus :=
  duty.and omitted

@[legal_model] def reportDiscipline : LegalModel (Option Responsible → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 79 "1"
        "违反本法第二十二条第二款规定，未履行报告义务的，依法对直接负责的主管人员和其他直接责任人员给予处分。"
     methods := [.literal]
     conclusion := "对已核定的直接责任人，报告义务适用且未履行才触发处分。"
     scopeNote := "只查报告，不把其他职责缺失算作未报告。"
     externalFacts := ["本人责任类别、本案所引报告义务是否适用、相应报告是否事实上未作。"] },
   fun person duty omitted =>
     match person with
     | some r => if r ∈ reportStaff.expected then reportGround duty omitted else undetermined
     | none => undetermined⟩

theorem women_report_personal (r : Responsible) (d o : FactStatus) :
    (reportDiscipline.expected (some r) d o = established ↔ d = established ∧ o = established) ∧
    (reportDiscipline.expected (some r) d o = negated ↔ d = negated ∨ o = negated) := by
  cases r <;> exact ⟨and_eq_established_iff d o, andNo d o⟩

theorem women_report_unassigned (d o : FactStatus) :
    reportDiscipline.expected none d o = undetermined := rfl

/-- 只查防治性骚扰的单位责任。 -/
@[legal_model, legal_non_action] inductive Institution where
  | school | employer
  deriving DecidableEq

@[legal_model] def institutions : LegalModel (List Institution) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 80 "2"
        "学校、用人单位"
     methods := [.literal]
     conclusion := "任一身份即可，不要求同时具备。"
     scopeNote := "只查防治性骚扰的单位责任。" },
   [.school, .employer]⟩

@[legal_model] def institutionsTerms : LegalModel.EnumerationMapping institutions where
  entries := [("学校", [.school]),
    ("用人单位", [.employer])]

@[legal_model] def preventionStaff : LegalModel (List Responsible) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 80 "2"
        "直接负责的主管人员和其他直接责任人员"
     methods := [.literal]
     conclusion := "分别核定主管人员的直接负责关系或其他人员的直接责任。"
     scopeNote := "仅列本款处分对象，不凭职务推定责任。" },
   [.supervisor, .other]⟩

@[legal_model] def preventionStaffTerms : LegalModel.EnumerationMapping preventionStaff where
  entries := [("直接负责的主管人员", [.supervisor]),
    ("其他直接责任人员", [.other])]

/-- 核措施缺失及其造成的两种结果，不判断主体。 -/
@[legal_model] def preventionGround (omission injury impact : FactStatus) : FactStatus :=
  omission.and (injury.or impact)

@[legal_model] def preventionOrder : LegalModel (Option Institution → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 80 "2"
        "学校、用人单位违反本法规定，未采取必要措施预防和制止性骚扰，造成妇女权益受到侵害或者社会影响恶劣的，由上级机关或者主管部门责令改正；拒不改正或者情节严重的，依法对直接负责的主管人员和其他直接责任人员给予处分。"
     methods := [.literal]
     conclusion := "违法未采取必要措施须造成侵害或恶劣社会影响，才由上级机关或主管部门责令改正。"
     scopeNote := "两种结果均须有因果关系，不判断个人实施骚扰的责任。"
     externalFacts := ["单位类型、违法遗漏必要措施、由此造成的权益侵害及恶劣社会影响。"] },
   fun unit omission injury impact =>
     match unit with
     | some u => if u ∈ institutions.expected then preventionGround omission injury impact else undetermined
     | none => undetermined⟩

theorem women_prevention_results (u : Institution) (m i b : FactStatus) :
    (preventionOrder.expected (some u) m i b = established ↔
      m = established ∧ (i = established ∨ b = established)) ∧
    (preventionOrder.expected (some u) m i b = negated ↔
      m = negated ∨ (i = negated ∧ b = negated)) := by
  cases u <;>
    simp [preventionOrder, preventionGround, institutions, and_eq_established_iff, orYes, andNo, or_eq_negated_iff]

@[legal_model] def preventionDiscipline : LegalModel (Option Institution → Option Responsible →
    FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 80 "2"
        "学校、用人单位违反本法规定，未采取必要措施预防和制止性骚扰，造成妇女权益受到侵害或者社会影响恶劣的，由上级机关或者主管部门责令改正；拒不改正或者情节严重的，依法对直接负责的主管人员和其他直接责任人员给予处分。"
     methods := [.literal]
     conclusion := "在同一应责令改正的情形下，拒不改正与情节严重任一即可触发直接责任人处分。"
     scopeNote := "拒不改正须另核先前要求与拒绝，不能从应责令推定已经责令。主体或个人无法归类则未定。"
     externalFacts := ["同一违法事件的单位、人员、措施、所致结果、拒不改正、情节严重。"] },
   fun unit person omission injury impact refusal serious =>
     match unit, person with
     | some u, some r =>
       if r ∈ preventionStaff.expected then
         (preventionOrder.expected (some u) omission injury impact).and (refusal.or serious)
       else undetermined
     | _, _ => undetermined⟩

theorem women_prevention_escalation (u : Institution) (r : Responsible) (m i b f g : FactStatus) :
    let d := preventionDiscipline.expected (some u) (some r) m i b f g
    (d = established ↔ (m = established ∧ (i = established ∨ b = established)) ∧
      (f = established ∨ g = established)) ∧
    (d = negated ↔ (m = negated ∨ (i = negated ∧ b = negated)) ∨
      (f = negated ∧ g = negated)) := by
  obtain ⟨yes, no⟩ := women_prevention_results u m i b
  cases r <;> simp [preventionDiscipline, preventionStaff, and_eq_established_iff, andNo,
    orYes, or_eq_negated_iff, yes, no]

theorem women_prevention_unknown (u : Option Institution) (r : Option Responsible)
    (m i b f g : FactStatus) :
    preventionOrder.expected none m i b = undetermined ∧
    preventionDiscipline.expected none r m i b f g = undetermined ∧
    preventionDiscipline.expected u none m i b f g = undetermined := by
  cases u <;> exact ⟨rfl, rfl, rfl⟩

theorem women_prevention_contrast (u : Institution) (r : Responsible) (i : FactStatus) :
    let d := preventionDiscipline.expected (some u) (some r) established i established negated
    preventionOrder.expected (some u) established i established = established ∧
    d negated = negated ∧ d undetermined = undetermined ∧ d established = established := by
  cases u <;> cases r <;> cases i <;> exact ⟨rfl, rfl, rfl, rfl⟩

/-- 只判报告等义务的违法缺项，不判断经营者身份。 -/
@[legal_model] def lodgingGround (reportFailure otherFailure : FactStatus) : FactStatus :=
  reportFailure.or otherFailure

@[legal_model] def lodgingFine : LegalModel (FactStatus → FactStatus → FactStatus → Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 81 "1"
        "违反本法第二十六条规定，未履行报告等义务的，依法给予警告、责令停业整顿或者吊销营业执照、吊销相关许可证，并处一万元以上五万元以下罚款。"
     methods := [.literal]
     conclusion := "报告或其他所引义务有一项违法未履行即查并处罚款。以上、以下包含本数，按分比较。"
     scopeNote := "先判并罚要求，再判拟罚金额符合该要求。其他处罚的选择另核。主体不符或未核则两项未定。"
     externalFacts := ["住宿经营者身份、报告及其他所引义务的违法未履行、拟罚金额（分）。"] },
   fun operator reportFailure otherFailure fen =>
     if operator = established then
       let duty := lodgingGround reportFailure otherFailure
       (duty, duty.and (ofBool (decide (1000000 ≤ fen ∧ fen ≤ 5000000))))
     else (undetermined, undetermined)⟩

/-- 第一项为并罚要求，第二项为要求成立且拟罚数额在法定区间内。 -/
theorem women_lodging_band (r o : FactStatus) (n : Nat) :
    let result := lodgingFine.expected established r o n
    (result.1 = established ↔ r = established ∨ o = established) ∧
    (result.1 = negated ↔ r = negated ∧ o = negated) ∧
    (result.2 = established ↔ (r = established ∨ o = established) ∧
      1000000 ≤ n ∧ n ≤ 5000000) ∧
    (result.2 = negated ↔ (r = negated ∧ o = negated) ∨ n < 1000000 ∨ 5000000 < n) := by
  by_cases h : 1000000 ≤ n ∧ n ≤ 5000000
  · have lo := Nat.not_lt.mpr h.1
    have hi := Nat.not_lt.mpr h.2
    simp [lodgingFine, lodgingGround, h, lo, hi, ofBool, and_established, orYes, or_eq_negated_iff]
  · have outside : n < 1000000 ∨ 5000000 < n := by omega
    simp only [lodgingFine, lodgingGround, decide_eq_false h]
    simp [h, outside, ofBool, andNo, and_eq_established_iff, orYes, or_eq_negated_iff]

theorem women_lodging_edges (r o : FactStatus) :
    let check := fun n => (lodgingFine.expected established r o n).2
    let duty := r.or o
    [check 0, check 1, check 999999, check 1000000, check 1000001,
      check 4999999, check 5000000, check 5000001] =
    [negated, negated, negated, duty, duty, duty, duty, negated] := by
  cases r <;> cases o <;> rfl

theorem women_lodging_scope (s r o : FactStatus) (n : Nat) (h : s ≠ established) :
    lodgingFine.expected s r o n = (undetermined, undetermined) := by
  simp [lodgingFine, h]

/-- 针对贬低损害妇女人格的行为，其他部门须先核有关性。 -/
@[legal_model, legal_non_action] inductive Department where
  | police | cyberspace | cultureTourism | broadcasting | press | otherRelevant
  deriving DecidableEq

@[legal_model] def departments : LegalModel (List Department) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 82 "1"
        "公安、网信、文化旅游、广播电视、新闻出版或者其他有关部门"
     methods := [.literal]
     conclusion := "保留其他有关部门，列名仅确定类别，具体职权另核。"
     scopeNote := "针对贬低损害妇女人格的行为，其他部门须先核有关性。" },
   [.police, .cyberspace, .cultureTourism, .broadcasting, .press, .otherRelevant]⟩

@[legal_model] def departmentsTerms : LegalModel.EnumerationMapping departments where
  entries := [("公安", [.police]),
    ("网信", [.cyberspace]),
    ("文化旅游", [.cultureTourism]),
    ("广播电视", [.broadcasting]),
    ("新闻出版", [.press]),
    ("其他有关部门", [.otherRelevant])]

@[legal_model, legal_organization_use] def departmentRefs :
    OrganizationReferences departmentsTerms :=
  ⟨fun
    | .police => some (.organizationType publicSecurityType)
    | _ => none⟩

/-- 行为方式不限于大众传播媒介，不据此确定部门职权。 -/
@[legal_model] def dignityGround (media other : FactStatus) : FactStatus :=
  media.or other

@[legal_model] def dignityResponse : LegalModel (Option Department → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 82 "1"
        "违反本法规定，通过大众传播媒介或者其他方式贬低损害妇女人格的，由公安、网信、文化旅游、广播电视、新闻出版或者其他有关部门依据各自的职权责令改正，并依法给予行政处罚。"
     methods := [.literal]
     conclusion := "两类方式均可触发。对同一部门分别核责令改正与依法给予行政处罚的权限。"
     scopeNote := "每项行为事实均指违法贬低损害妇女人格。职权不明或不属该部门时不替其他机关作结论。"
     externalFacts := ["部门类别、经大众传播媒介或其他方式实施的违法行为、两项具体职权。"] },
   fun dept media other correctionPower penaltyPower =>
     match dept with
     | some d =>
       if d ∈ departments.expected then
         let act := dignityGround media other
         (if correctionPower = established then act else undetermined,
          if penaltyPower = established then act else undetermined)
       else (undetermined, undetermined)
     | none => (undetermined, undetermined)⟩

theorem women_dignity_powers (d : Department) (m o c p : FactStatus) :
    let act := if m = established ∨ o = established then established
      else if m = negated ∧ o = negated then negated else undetermined
    dignityResponse.expected (some d) m o c p =
      (if c = established then act else undetermined,
       if p = established then act else undetermined) := by
  have mem : d ∈ departments.expected := by cases d <;> decide
  simp only [dignityResponse, dignityGround, ite_eq_left mem]
  cases m <;> cases o <;> rfl

theorem women_dignity_unclassified (m o c p : FactStatus) :
    dignityResponse.expected none m o c p = (undetermined, undetermined) := rfl

example : dignityResponse.expected (some .otherRelevant) negated established established negated =
    (established, undetermined) := rfl
example : departmentRefs.referent .police = some (.organizationType publicSecurityType) := rfl

@[legal_model] def publicStaff : LegalModel (List Responsible) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 84 "2"
        "直接负责的主管人员和其他直接责任人员"
     methods := [.literal]
     conclusion := "分别核定主管人员的直接负责关系或其他人员的直接责任。"
     scopeNote := "仅列本款处分对象，不凭职务推定责任。" },
   [.supervisor, .other]⟩

@[legal_model] def publicStaffTerms : LegalModel.EnumerationMapping publicStaff where
  entries := [("直接负责的主管人员", [.supervisor]),
    ("其他直接责任人员", [.other])]

/-- 失职、具体不作为和所致严重后果共同构成事实条件。 -/
@[legal_model] def officialGround (dereliction lateStop lackHelp graveResult : FactStatus) : FactStatus :=
  (dereliction.and (lateStop.or lackHelp)).and graveResult

@[legal_model] def officialDiscipline : LegalModel (Option Responsible → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 84 "2"
        "国家机关及其工作人员未依法履行职责，对侵害妇女权益的行为未及时制止或者未给予受害妇女必要帮助，造成严重后果的，依法对直接负责的主管人员和其他直接责任人员给予处分。"
     methods := [.literal]
     conclusion := "未依法履职须有未及时制止或未给予必要帮助之一，并由此造成严重后果。"
     scopeNote := "限国家机关及其工作人员失职。逐人核定直接责任，不扩至一般申诉处理。"
     externalFacts := ["直接责任类别、法定主体、失职、未及时制止侵害、未给受害妇女必要帮助及所致严重后果。"] },
   fun person inScope dereliction lateStop lackHelp graveResult =>
     match person with
     | some r =>
       if inScope = established ∧ r ∈ publicStaff.expected then
         officialGround dereliction lateStop lackHelp graveResult
       else undetermined
     | none => undetermined⟩

theorem women_official_harm (r : Responsible) (d l h g : FactStatus) :
    let result := officialDiscipline.expected (some r) established d l h g
    (result = established ↔ (d = established ∧ (l = established ∨ h = established)) ∧
      g = established) ∧
    (result = negated ↔ (d = negated ∨ (l = negated ∧ h = negated)) ∨ g = negated) := by
  cases r <;> simp [officialDiscipline, officialGround, publicStaff, and_eq_established_iff,
    andNo, orYes, or_eq_negated_iff]

theorem women_official_scope (r : Option Responsible) (s d l h g : FactStatus)
    (unverified : r = none ∨ s ≠ established) :
    officialDiscipline.expected r s d l h g = undetermined := by
  cases r with
  | none => rfl
  | some r =>
    have hs := unverified.resolve_left (by simp)
    simp [officialDiscipline, hs]

@[legal_model] def parallelLiability : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 85 "1"
        "违反本法规定，侵害妇女的合法权益，其他法律、法规规定行政处罚的，从其规定；造成财产损失或者人身损害的，依法承担民事责任；构成犯罪的，依法追究刑事责任。"
     methods := [.literal]
     conclusion := "在违反本法侵害妇女合法权益的同一事件中，行政处罚转致、民事责任和刑事追究可并存。"
     scopeNote := "只查各分句的触发条件，不认定具体罚种、赔偿额或罪名。"
     externalFacts := ["违反本法侵害妇女合法权益、其他法律法规规定行政处罚、所致财产损失或人身损害、犯罪构成。"] },
   fun infringement otherPenalty propertyLoss personalInjury crime =>
     (infringement.and otherPenalty, infringement.and (propertyLoss.or personalInjury),
      infringement.and crime)⟩

theorem women_parallel_grounds (v a p i c : FactStatus) :
    let result := parallelLiability.expected v a p i c
    (result.1 = established ↔ v = established ∧ a = established) ∧
    (result.1 = negated ↔ v = negated ∨ a = negated) ∧
    (result.2.1 = established ↔ v = established ∧ (p = established ∨ i = established)) ∧
    (result.2.1 = negated ↔ v = negated ∨ (p = negated ∧ i = negated)) ∧
    (result.2.2 = established ↔ v = established ∧ c = established) ∧
    (result.2.2 = negated ↔ v = negated ∨ c = negated) := by
  simp only [parallelLiability, and_eq_established_iff, andNo, orYes, or_eq_negated_iff,
    iff_self, and_self]

theorem women_parallel_injury (a p c : FactStatus) :
    parallelLiability.expected established a p established c = (a, established, c) := by
  cases p <;> simp only [parallelLiability, established_and] <;> rfl

-- 按原文顺序同时固定主引位置及辅助引文清单。
example :
    [(reportStaff.reading.source, reportStaff.reading.supporting),
     (reportDiscipline.reading.source, reportDiscipline.reading.supporting),
     (institutions.reading.source, institutions.reading.supporting),
     (preventionStaff.reading.source, preventionStaff.reading.supporting),
     (preventionOrder.reading.source, preventionOrder.reading.supporting),
     (preventionDiscipline.reading.source, preventionDiscipline.reading.supporting),
     (lodgingFine.reading.source, lodgingFine.reading.supporting),
     (departments.reading.source, departments.reading.supporting),
     (dignityResponse.reading.source, dignityResponse.reading.supporting),
     (publicStaff.reading.source, publicStaff.reading.supporting),
     (officialDiscipline.reading.source, officialDiscipline.reading.supporting),
     (parallelLiability.reading.source, parallelLiability.reading.supporting)].map
      (fun (src, refs) => ((src.provision.article, src.provision.paragraph),
        refs.map fun ref => (ref.source.provision.article, ref.source.provision.paragraph))) =
    [((79, "1"), []),
     ((79, "1"), []),
     ((80, "2"), []),
     ((80, "2"), []),
     ((80, "2"), []),
     ((80, "2"), []),
     ((81, "1"), []),
     ((82, "1"), []),
     ((82, "1"), []),
     ((84, "2"), []),
     ((84, "2"), []),
     ((85, "1"), [])] := rfl

end CnLaw.Semantics.Social.WomenAccountability.CorrectionAndLiability
