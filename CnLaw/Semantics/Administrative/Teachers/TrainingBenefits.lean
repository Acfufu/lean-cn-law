import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国教师法》培训、地区补贴与教师待遇
2009-08-27 修正版。https://www.gjxfj.gov.cn/gjxfj/fgwj/flfg/webinfo/2014/05/1601761496653503.htm

第19、21条按职责核对培训。第40条第1款第3项的定义供第26、28条共用。
第27条另查同一人的任教地点和工作，第29条区分一般保障和当地就医便利。
事实冲突交外部复核，未解决时将相应事实记为未定。只核明列要件，不计算给付额。
-/

namespace CnLaw.Semantics.Teachers.TrainingBenefits
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取成立的充要条件，供不同事实组合复用"]
private theorem anyYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第19条按职责区分，学校主管部门与教育行政部门可能是同一机构。 -/
@[legal_model, legal_non_action] inductive TrainingRole where
  | educationAuthority | schoolSupervisor | school
  deriving DecidableEq

@[legal_model] def organizers : LegalModel (List TrainingRole) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 19 "1"
       "各级人民政府教育行政部门、学校主管部门和学校"
     methods := [.literal]
     conclusion := "三类主体均列入培训职责核对。"
     scopeNote := "仅列职责类别，不指定具体机构。" },
   [.educationAuthority, .schoolSupervisor, .school]⟩

@[legal_model] def organizerTerms : LegalModel.EnumerationMapping organizers where
  entries := [("各级人民政府教育行政部门", [.educationAuthority]),
    ("学校主管部门", [.schoolSupervisor]), ("学校", [.school])]

@[legal_model, legal_non_action] inductive TrainingContent where
  | political | professional
  deriving DecidableEq

@[legal_model] def subjects : LegalModel (List TrainingContent) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 19 "1" "思想政治、业务培训"
     methods := [.literal]
     conclusion := "按思想政治和业务分别核实培训内容。"
     scopeNote := "不规定课程设置。" },
   [.political, .professional]⟩

@[legal_model] def subjectTerms : LegalModel.EnumerationMapping subjects where
  entries := [("思想政治", [.political]), ("业务培训", [.professional])]

/-- 同一职责范围内的规划、形式及两类培训实施情况。 -/
@[legal_model] structure Training where
  plan : FactStatus
  varied : FactStatus
  covers : TrainingContent → FactStatus

@[legal_model] def training : LegalModel ((TrainingRole → Training) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 19 "1"
       "各级人民政府教育行政部门、学校主管部门和学校应当制定教师培训规划，对教师进行多种形式的思想政治、业务培训。"
     methods := [.literal]
     conclusion := "逐类核对规划与多种形式的培训，两类内容都要覆盖。"
     scopeNote := "核对同一范围内各类责任主体的整体履行，不要求各自独立办班。"
     externalFacts := ["按职责核定各类主体的履行情况，含共同组织的归属和形式是否多样。"] },
   fun f => FactStatus.all (organizers.expected.map fun r =>
     FactStatus.all ((f r).plan :: (f r).varied :: subjects.expected.map (f r).covers))⟩

theorem training_roles_complete (f : TrainingRole → Training) :
    training.expected f = .established ↔ ∀ r, (f r).plan = .established ∧
      (f r).varied = .established ∧ (f r).covers .political = .established ∧
      (f r).covers .professional = .established := by
  have h (r : TrainingRole) : r ∈ organizers.expected := by cases r <;> decide
  simp only [training, FactStatus.all_eq_established_iff, List.forall_mem_map]
  simp [h, subjects]

theorem school_professional_training_missing (f : TrainingRole → Training)
    (h : (f .school).covers .professional = .negated) : training.expected f = .negated := by
  have absorb (a : FactStatus) : a.and .negated = .negated := by cases a <;> rfl
  simp [training, organizers, subjects, FactStatus.all, h, absorb, FactStatus.and_established]

/-- 两类目的地可重合。边远贫困地区作为一个完整类别核定。 -/
@[legal_model, legal_non_action] inductive Region where
  | minority | remotePoor
  deriving DecidableEq

@[legal_model] def regions : LegalModel (List Region) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 21 "1" "少数民族地区和边远贫困地区"
     methods := [.literal]
     conclusion := "两类地区均是措施的服务对象。"
     scopeNote := "地区归类依据另核。" },
   [.minority, .remotePoor]⟩

@[legal_model] def regionTerms : LegalModel.EnumerationMapping regions where
  entries := [("少数民族地区", [.minority]), ("边远贫困地区", [.remotePoor])]

@[legal_model] def preparation :
    LegalModel (FactStatus → (Region → FactStatus) → (Region → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 21 "1"
       "各级人民政府应当采取措施，为少数民族地区和边远贫困地区培养、培训教师。"
     methods := [.literal]
     conclusion := "核查政府措施是否覆盖两类地区的培养和培训。"
     scopeNote := "只核措施的覆盖，不以某位教师获得补贴代替。"
     externalFacts := ["人民政府身份及其职责范围内分别针对培养、培训的措施。"] },
   fun govt educate train => if govt = .established then
     FactStatus.all (regions.expected.map fun r => (educate r).and (train r))
     else .undetermined⟩

theorem regional_teacher_measures (g : FactStatus) (e t : Region → FactStatus) :
    preparation.expected g e t = .established ↔ g = .established ∧
      (e .minority = .established ∧ t .minority = .established) ∧
      e .remotePoor = .established ∧ t .remotePoor = .established := by
  cases g <;> simp [preparation, regions, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 第40条第3项中的任教机构。其他教育机构的开放范围由外部按第2项核实。 -/
@[legal_model, legal_non_action] inductive Setting where
  | kindergarten | special | ordinary | adultBasic | vocationalMiddle | otherEducation
  deriving DecidableEq

@[legal_model] def settings : LegalModel (List Setting) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 40 "1.3"
       "幼儿园、特殊教育机构、普通中小学、成人初等中等教育机构、职业中学以及其他教育机构"
     methods := [.literal]
     conclusion := "按任教机构逐类核定，其他教育机构限本法所指。"
     scopeNote := "不把任意未列学校归入其他教育机构。" },
   [.kindergarten, .special, .ordinary, .adultBasic, .vocationalMiddle, .otherEducation]⟩

@[legal_model] def settingTerms : LegalModel.EnumerationMapping settings where
  entries := [("幼儿园", [.kindergarten]), ("特殊教育机构", [.special]),
    ("普通中小学", [.ordinary]), ("成人初等中等教育机构", [.adultBasic]),
    ("职业中学", [.vocationalMiddle]), ("其他教育机构", [.otherEducation])]

@[legal_model] def schoolTeacher : LegalModel ((Setting → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 40 "1.3"
       "中小学教师，是指幼儿园、特殊教育机构、普通中小学、成人初等中等教育机构、职业中学以及其他教育机构的教师。"
     methods := [.literal]
     conclusion := "任一类任教关系成立即落入本法中小学教师范围。"
     scopeNote := "各项查教师任教关系，不以一般工作人员身份替代。"
     externalFacts := ["同一人在各类机构任教的证据。"] },
   fun f => settings.expected.foldr (fun s acc => (f s).or acc) .negated⟩

theorem teacher_setting_exists (f : Setting → FactStatus) :
    schoolTeacher.expected f = .established ↔ ∃ s, f s = .established := by
  simp only [schoolTeacher, settings, List.foldr, anyYes]
  constructor
  · rintro (h|h|h|h|h|h|h)
    · exact ⟨.kindergarten, h⟩
    · exact ⟨.special, h⟩
    · exact ⟨.ordinary, h⟩
    · exact ⟨.adultBasic, h⟩
    · exact ⟨.vocationalMiddle, h⟩
    · exact ⟨.otherEducation, h⟩
    · contradiction
  · rintro ⟨s,h⟩
    cases s <;> simp [h]

theorem teacher_settings_all_excluded (f : Setting → FactStatus) :
    schoolTeacher.expected f = .negated ↔ ∀ s, f s = .negated := by
  simp only [schoolTeacher, settings, List.foldr, FactStatus.or_eq_negated_iff]
  constructor
  · rintro ⟨a,b,c,d,e,g,_⟩ s
    cases s <;> assumption
  · intro h
    simp [h]

/-- 第26条的两类津贴共用同一对象范围。 -/
@[legal_model, legal_non_action] inductive Allowance where
  | serviceYears | other
  deriving DecidableEq

@[legal_model] def allowances : LegalModel (List Allowance) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 26 "1" "教龄津贴和其他津贴"
     methods := [.literal]
     conclusion := "两类津贴并列。"
     scopeNote := "其他津贴的具体项目另核。" },
   [.serviceYears, .other]⟩

@[legal_model] def allowanceTerms : LegalModel.EnumerationMapping allowances where
  entries := [("教龄津贴", [.serviceYears]), ("其他津贴", [.other])]

@[legal_model] def allowanceScope :
    LegalModel ((Setting → FactStatus) → FactStatus → List (Allowance × FactStatus)) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 26 "1"
       "中小学教师和职业学校教师享受教龄津贴和其他津贴"
     methods := [.literal, .systematic]
     supporting := [⟨schoolTeacher.reading.source, .relatedProvision, "中小学教师按本法定义。"⟩]
     conclusion := "两类教师任一身份即可进入所列津贴的对象范围，身份重合不重复判定。"
     scopeNote := "具体办法涉及的资格和金额另核。"
     externalFacts := ["同一人的任教关系及职业学校教师身份。"] },
   fun f vocational => allowances.expected.map fun a => (a, (schoolTeacher.expected f).or vocational)⟩

theorem allowance_teacher_routes (f : Setting → FactStatus) (v : FactStatus) (a : Allowance) :
    (a, FactStatus.established) ∈ allowanceScope.expected f v ↔
      (∃ s, f s = .established) ∨ v = .established := by
  cases a <;> simp [allowanceScope, allowances, anyYes, teacher_setting_exists, eq_comm (a := FactStatus.established)]

/-- 两类津贴各列一次，分别按两种教师身份的三值析取判定。 -/
theorem allowance_scope_exact (f : Setting → FactStatus) (v : FactStatus) :
    allowanceScope.expected f v =
      [(.serviceYears, (schoolTeacher.expected f).or v),
       (.other, (schoolTeacher.expected f).or v)] := by
  rfl

-- 六类任教均排除，职业学校身份待核。单把其他津贴改否会违反列表等式。
example : allowanceScope.expected (fun _ => .negated) .undetermined =
    [(.serviceYears, .undetermined), (.other, .undetermined)] := by
  rw [allowance_scope_exact]
  rfl

-- 两种身份重合时仍只有两项，追加任一相反状态都会改变列表。
example : allowanceScope.expected (fun _ => .established) .established =
    [(.serviceYears, .established), (.other, .established)] := by
  rw [allowance_scope_exact]
  rfl

@[legal_model] def destinations : LegalModel (List Region) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 27 "1" "少数民族地区和边远贫困地区"
     methods := [.literal]
     conclusion := "补贴目的地按两类地区分别核实。"
     scopeNote := "地区属性不代替到当地任教的事实。" },
   [.minority, .remotePoor]⟩

@[legal_model] def destinationTerms : LegalModel.EnumerationMapping destinations where
  entries := [("少数民族地区", [.minority]), ("边远贫困地区", [.remotePoor])]

/-- 第27条逐人核查。同一目的地的地区属性可同时成立，学历仅修饰毕业生。 -/
@[legal_model] structure Posting where
  teacher : FactStatus
  graduate : FactStatus
  secondaryTechnicalOrHigher : FactStatus
  destination : Region → FactStatus
  wentToTeach : FactStatus

@[legal_model] def subsidyConditions : LegalModel (Posting → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 27 "1"
       "地方各级人民政府对教师以及具有中专以上学历的毕业生到少数民族地区和边远贫困地区从事教育教学工作的，应当予以补贴。"
     methods := [.literal]
     conclusion := "教师或具有中专以上学历的毕业生，到任一所列地区从事教育教学工作，满足地方政府补贴的对象条件。"
     scopeNote := "以上包括中专本级。只核对象，不分配具体地方政府的财政责任。"
     externalFacts := ["教师身份、毕业及学历认定、同一目的地类别和实际赴当地从事教育教学的事实。"] },
   fun p => (p.teacher.or (p.graduate.and p.secondaryTechnicalOrHigher)).and
     ((destinations.expected.foldr (fun r acc => (p.destination r).or acc) .negated).and p.wentToTeach)⟩

theorem teacher_subsidy_criteria (p : Posting) :
    subsidyConditions.expected p = .established ↔
      (p.teacher = .established ∨
        p.graduate = .established ∧ p.secondaryTechnicalOrHigher = .established) ∧
      (p.destination .minority = .established ∨ p.destination .remotePoor = .established) ∧
      p.wentToTeach = .established := by
  simp [subsidyConditions, destinations, FactStatus.and_eq_established_iff, anyYes]

theorem teacher_subsidy_degree_independent (g d : FactStatus) :
    subsidyConditions.expected ⟨.established, g, d,
      (fun r => if r = .minority then .established else .negated), .established⟩ =
      .established := by cases g <;> cases d <;> rfl

theorem graduate_subsidy_threshold (d : FactStatus) :
    subsidyConditions.expected ⟨.negated, .established, d,
      (fun r => if r = .remotePoor then .established else .negated), .established⟩ = d := by
  cases d <;> rfl

/-- 非教师毕业生已赴任一所列地区任教时，补贴对象条件与学历达标状态一致。 -/
theorem graduate_subsidy_any_destination (d : FactStatus) (dest : Region → FactStatus)
    (h : dest .minority = .established ∨ dest .remotePoor = .established) :
    subsidyConditions.expected ⟨.negated, .established, d, dest, .established⟩ = d := by
  have region : destinations.expected.foldr
      (fun r acc => (dest r).or acc) FactStatus.negated = .established := by
    simp [destinations, anyYes, h]
  change (FactStatus.negated.or (FactStatus.established.and d)).and
    ((destinations.expected.foldr (fun r acc => (dest r).or acc) FactStatus.negated).and
      .established) = d
  rw [region]
  cases d <;> rfl

-- 仅赴少数民族地区任教，学历待核。若改判为否，学历回传等式即不成立。
example : subsidyConditions.expected ⟨.negated, .established, .undetermined,
    (fun r => if r = .minority then .established else .negated), .established⟩ =
    .undetermined := by
  exact graduate_subsidy_any_destination _ _ (.inl rfl)

theorem teacher_subsidy_negated_iff (p : Posting) :
    subsidyConditions.expected p = .negated ↔
      (p.teacher = .negated ∧
        (p.graduate = .negated ∨ p.secondaryTechnicalOrHigher = .negated)) ∨
      (p.destination .minority = .negated ∧ p.destination .remotePoor = .negated) ∨
      p.wentToTeach = .negated := by
  have andNo (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp [subsidyConditions, destinations, andNo, FactStatus.or_eq_negated_iff]

/-- 成立所需的事实尚不齐备，且没有一项排除条件成立时，结论待核。 -/
theorem teacher_subsidy_undetermined_iff (p : Posting) :
    subsidyConditions.expected p = .undetermined ↔
      ¬ ((p.teacher = .established ∨
          p.graduate = .established ∧ p.secondaryTechnicalOrHigher = .established) ∧
        (p.destination .minority = .established ∨ p.destination .remotePoor = .established) ∧
        p.wentToTeach = .established) ∧
      ¬ ((p.teacher = .negated ∧
          (p.graduate = .negated ∨ p.secondaryTechnicalOrHigher = .negated)) ∨
        (p.destination .minority = .negated ∧ p.destination .remotePoor = .negated) ∨
        p.wentToTeach = .negated) := by
  rw [← teacher_subsidy_criteria, ← teacher_subsidy_negated_iff]
  cases subsidyConditions.expected p <;> decide

/-- 第28条第2款。政府身份未获确认时不判断该机关的职责。 -/
@[legal_model] def ruralHousing :
    LegalModel (FactStatus → FactStatus → (Setting → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 28 "2"
       "县、乡两级人民政府应当为农村中小学教师解决住房提供方便。"
     methods := [.literal, .systematic]
     supporting := [⟨schoolTeacher.reading.source, .relatedProvision, "适用中小学教师定义。"⟩]
     conclusion := "对有相应职责的县或乡级人民政府，核查农村属性与中小学教师身份。"
     scopeNote := "限住房便利，不推导分房请求权。"
     externalFacts := ["所查机关是否为相关县或乡级人民政府、同一任教关系的农村属性及机构类别。"] },
   fun authority rural f => if authority = .established then rural.and (schoolTeacher.expected f)
     else .undetermined⟩

theorem rural_teacher_housing_criteria (a r : FactStatus) (f : Setting → FactStatus) :
    ruralHousing.expected a r f = .established ↔
      a = .established ∧ r = .established ∧ ∃ s, f s = .established := by
  cases a <;> simp [ruralHousing, FactStatus.and_eq_established_iff, teacher_setting_exists]

/-- 只有职业学校教师身份，已排除第40条所列全部任教关系时，不能由津贴范围推定住房范围。 -/
theorem vocational_allowance_housing (f : Setting → FactStatus) (a : Allowance)
    (h : ∀ s, f s = .negated) :
    (a, FactStatus.established) ∈ allowanceScope.expected f .established ∧
    ruralHousing.expected .established .established f = .negated := by
  exact ⟨(allowance_teacher_routes f _ a).mpr (.inr rfl),
    (FactStatus.established_and _).trans ((teacher_settings_all_excluded f).mpr h)⟩

theorem kindergarten_housing (f : Setting → FactStatus) (h : f .kindergarten = .established) :
    ruralHousing.expected .established .established f = .established :=
  (rural_teacher_housing_criteria _ _ f).mpr ⟨rfl, rfl, .kindergarten, h⟩

/-- 第29条第1款查三项履行，不把待遇同等折算成个人实付医疗费相等。 -/
@[legal_model] def healthMeasures :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 29 "1"
       "教师的医疗同当地国家公务员享受同等的待遇；定期对教师进行身体健康检查，并因地制宜安排教师进行休养。"
     methods := [.literal]
     conclusion := "同等待遇、定期体检和因地制宜的休养安排均须核查。"
     scopeNote := "就已核定的教师查整体履行，不指定统一的体检间隔。"
     externalFacts := ["与当地国家公务员医疗待遇是否同等、体检是否定期、休养安排是否因地制宜。"] },
   fun parity checks rest => parity.and (checks.and rest)⟩

@[legal_model] def medicalAccess :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_020", "2009-08-27"⟩ 29 "2"
       "医疗机构应当对当地教师的医疗提供方便。"
     methods := [.literal]
     conclusion := "所查主体为医疗机构时，教师身份和当地属性共同确定便利义务的对象。"
     scopeNote := "不推定免费医疗或优先诊疗。"
     externalFacts := ["医疗机构身份、教师身份、相对于该机构的当地属性。"] },
   fun institution teacher localTie => if institution = .established then teacher.and localTie
     else .undetermined⟩

theorem teacher_health_measures (p c r : FactStatus) :
    healthMeasures.expected p c r = .established ↔
      p = .established ∧ c = .established ∧ r = .established := by
  simp only [healthMeasures, FactStatus.and_eq_established_iff]

theorem local_teacher_access (i t l : FactStatus) :
    medicalAccess.expected i t l = .established ↔
      i = .established ∧ t = .established ∧ l = .established := by
  cases i <;> simp [medicalAccess, FactStatus.and_eq_established_iff]

theorem teacher_access_scope_pending (i t l : FactStatus) (h : i ≠ .established) :
    medicalAccess.expected i t l = .undetermined := by simp [medicalAccess, h]

theorem housing_teacher_pending (f : Setting → FactStatus)
    (h : ∀ s, f s ≠ .established) (u : ∃ s, f s = .undetermined) :
    ruralHousing.expected .established .established f = .undetermined := by
  change FactStatus.and .established (schoolTeacher.expected f) = _
  rw [FactStatus.established_and]
  cases he : schoolTeacher.expected f with
  | established =>
    obtain ⟨s, hs⟩ := (teacher_setting_exists f).mp he
    exact (h s hs).elim
  | negated =>
    obtain ⟨s, hs⟩ := u
    rw [(teacher_settings_all_excluded f).mp he s] at hs
    contradiction
  | undetermined => rfl

example (g : FactStatus) (h : g ≠ .established) (e t : Region → FactStatus)
    (r : FactStatus) (f : Setting → FactStatus) :
    preparation.expected g e t = .undetermined ∧
    ruralHousing.expected g r f = .undetermined := by simp [preparation, ruralHousing, h]

example : medicalAccess.expected .established .established .undetermined = .undetermined ∧
    healthMeasures.expected .established .negated .established = .negated := by decide

example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [organizers.reading.source, subjects.reading.source, training.reading.source, regions.reading.source,
      preparation.reading.source, allowances.reading.source, allowanceScope.reading.source,
      destinations.reading.source, subsidyConditions.reading.source, ruralHousing.reading.source, healthMeasures.reading.source,
      medicalAccess.reading.source, settings.reading.source, schoolTeacher.reading.source].map loc =
      [(19,"1"), (19,"1"), (19,"1"), (21,"1"), (21,"1"), (26,"1"), (26,"1"), (27,"1"), (27,"1"),
       (28,"2"), (29,"1"), (29,"2"), (40,"1.3"), (40,"1.3")] ∧
    [allowanceScope.reading.supporting,
     ruralHousing.reading.supporting].map (fun xs => xs.map (fun s => loc s.source)) =
      [[(40,"1.3")], [(40,"1.3")]] := by exact ⟨rfl, rfl⟩

end CnLaw.Semantics.Teachers.TrainingBenefits
