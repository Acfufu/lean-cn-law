import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国母婴保健法》婚前与孕产期保健服务
2017-11-04 第二次修正，2017-11-05 施行。
https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992827.html

第7、11、14条区分机构服务与个人申请，第20、22、23条分别核对再孕前检查、
消毒接生和出生证明。每次仅核同一事件，缺证或证据冲突填未定。
否定只表示所查要件不齐，不判断责任、登记效力或临床结论。
-/

namespace CnLaw.Semantics.Social.MaternalInfantHealth.CareServices
open CnLaw CnLaw.Organization

@[legal_auxiliary "证明三值析取的确证条件，供不同模型共用"]
private theorem eitherConfirmed (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-! ## 第7条 -/

/-- 服务类别。每项是否具备该项所述内容由外部按原文核定。 -/
@[legal_model, legal_non_action] inductive PremaritalItem where
  | education -- 婚前卫生指导
  | consultation -- 婚前卫生咨询
  | exam -- 婚前医学检查
  deriving DecidableEq

@[legal_model] def premaritalItems : LegalModel (List PremaritalItem) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 7 "2"
       "婚前保健服务包括下列内容:"
     methods := [.literal]
     conclusion := "按分项识别明列类别，每类只计一次。"
     scopeNote := "不穷尽各类内部的具体项目。"
     supporting := [
       ⟨LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 7 "2.1"
       "（一）婚前卫生指导:关于性卫生知识、生育知识和遗传病知识的教育；", .relatedProvision, "婚前卫生指导。"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 7 "2.2"
       "（二）婚前卫生咨询:对有关婚配、生育保健等问题提供医学意见；", .relatedProvision, "婚前卫生咨询。"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 7 "2.3"
       "（三）婚前医学检查:对准备结婚的男女双方可能患影响结婚和生育的疾病进行医学检查。", .relatedProvision, "婚前医学检查。"⟩] },
   [.education, .consultation, .exam]⟩

@[legal_model] def premaritalTerms : LegalModel.EnumerationMapping premaritalItems :=
  { entries := [("婚前卫生指导", [.education]),
                ("婚前卫生咨询", [.consultation]),
                ("婚前医学检查", [.exam])] }

@[legal_model] def premaritalCoverage :
    LegalModel (FactStatus → FactStatus → (PremaritalItem → FactStatus) → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 7 "1"
       "医疗保健机构应当为公民提供婚前保健服务。"
     methods := [.literal]
     supporting := [⟨premaritalItems.reading.source, .relatedProvision, "服务范围。"⟩] ++
       premaritalItems.reading.supporting
     conclusion := "主体和对象明确后，逐类核对机构服务范围。"
     scopeNote := "不要求同一人在一次就诊中接受全部项目。"
     externalFacts := ["机构、服务对象身份及各类服务是否提供。"] },
   fun institution citizen offered =>
     if institution = .established ∧ citizen = .established then
       FactStatus.all (premaritalItems.expected.map offered)
     else .undetermined⟩

theorem premarital_service_scope_iff (institution citizen : FactStatus) (f : PremaritalItem → FactStatus) :
    premaritalCoverage.expected institution citizen f = .established ↔
      (institution = .established ∧ citizen = .established) ∧
      f .education = .established ∧
      f .consultation = .established ∧
      f .exam = .established := by
  simp only [premaritalCoverage, premaritalItems, List.map, FactStatus.all]
  split <;> simp_all [FactStatus.and_eq_established_iff]

-- 只有检查这一类，不能确认机构覆盖全部婚前服务。
example : premaritalCoverage.expected .established .established
    (fun | .exam => .established | _ => .negated) = .negated := rfl

/-- 第11条，申请鉴定以取得证明的主体和异议事由。 -/
@[legal_model] def appraisalRequest : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 11 "1"
       "接受婚前医学检查的人员对检查结果持有异议的，可以申请医学技术鉴定，取得医学鉴定证明。"
     methods := [.literal]
     conclusion := "确认本人受检后，核对是否对本次结果持有异议。"
     scopeNote := "仅核申请依据，不推定已经取得证明或符合配套申请手续。"
     externalFacts := ["本人受检及其异议。"] },
   fun examined objection =>
     if examined = .established then objection else .undetermined⟩

theorem premarital_applicant_iff (e o : FactStatus) :
    appraisalRequest.expected e o = .established ↔
      e = .established ∧ o = .established := by
  cases e <;> simp [appraisalRequest]

theorem premarital_applicant_pending (e o : FactStatus) :
    appraisalRequest.expected e o = .undetermined ↔
      e ≠ .established ∨ o = .undetermined := by
  cases e <;> simp [appraisalRequest]

/-! ## 第14条 -/

/-- 服务类别。每项是否具备该项所述内容由外部按原文核定。 -/
@[legal_model, legal_non_action] inductive MaternityItem where
  | guidance -- 母婴保健指导
  | maternal -- 孕妇、产妇保健
  | fetal -- 胎儿保健
  | neonatal -- 新生儿保健
  deriving DecidableEq

@[legal_model] def maternityItems : LegalModel (List MaternityItem) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 14 "2"
       "孕产期保健服务包括下列内容:"
     methods := [.literal]
     conclusion := "按分项识别明列类别，每类只计一次。"
     scopeNote := "不穷尽各类内部的具体项目。"
     supporting := [
       ⟨LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 14 "2.1"
       "（一）母婴保健指导:对孕育健康后代以及严重遗传性疾病和碘缺乏病等地方病的发病原因、治疗和预防方法提供医学意见；", .relatedProvision, "母婴保健指导。"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 14 "2.2"
       "（二）孕妇、产妇保健:为孕妇、产妇提供卫生、营养、心理等方面的咨询和指导以及产前定期检查等医疗保健服务；", .relatedProvision, "孕妇、产妇保健。"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 14 "2.3"
       "（三）胎儿保健:为胎儿生长发育进行监护，提供咨询和医学指导；", .relatedProvision, "胎儿保健。"⟩,
       ⟨LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 14 "2.4"
       "（四）新生儿保健:为新生儿生长发育、哺乳和护理提供医疗保健服务。", .relatedProvision, "新生儿保健。"⟩] },
   [.guidance, .maternal, .fetal, .neonatal]⟩

@[legal_model] def maternityTerms : LegalModel.EnumerationMapping maternityItems :=
  { entries := [("母婴保健指导", [.guidance]),
                ("孕妇、产妇保健", [.maternal]),
                ("胎儿保健", [.fetal]),
                ("新生儿保健", [.neonatal])] }

@[legal_model] def maternityCoverage :
    LegalModel (FactStatus → FactStatus → FactStatus → (MaternityItem → FactStatus) → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 14 "1"
       "医疗保健机构应当为育龄妇女和孕产妇提供孕产期保健服务。"
     methods := [.literal]
     supporting := [⟨maternityItems.reading.source, .relatedProvision, "服务范围。"⟩] ++
       maternityItems.reading.supporting
     conclusion := "主体和对象明确后，逐类核对机构服务范围。两类对象可以重合，任一身份成立即可。"
     scopeNote := "不要求同一人在一次就诊中接受全部项目。"
     externalFacts := ["机构、服务对象身份及各类服务是否提供。"] },
   fun institution reproductiveAge maternity offered =>
     if institution = .established ∧ (reproductiveAge.or maternity) = .established then
       FactStatus.all (maternityItems.expected.map offered)
     else .undetermined⟩

theorem maternity_service_scope_iff (institution reproductiveAge maternity : FactStatus) (f : MaternityItem → FactStatus) :
    maternityCoverage.expected institution reproductiveAge maternity f = .established ↔
      (institution = .established ∧ (reproductiveAge = .established ∨ maternity = .established)) ∧
      f .guidance = .established ∧
      f .maternal = .established ∧
      f .fetal = .established ∧
      f .neonatal = .established := by
  simp only [maternityCoverage, maternityItems, List.map, FactStatus.all, eitherConfirmed]
  split <;> simp_all [FactStatus.and_eq_established_iff]

theorem maternity_newborn_pending (f : MaternityItem → FactStatus)
    (g : f .guidance = .established) (m : f .maternal = .established)
    (t : f .fetal = .established) (r : FactStatus) :
    maternityCoverage.expected .established r .established f = f .neonatal := by
  cases r <;> cases h : f .neonatal <;>
    simp only [maternityCoverage, maternityItems, List.map, FactStatus.all, g, m, t, h] <;> rfl

theorem maternity_newborn_status_of_eligible (r a : FactStatus)
    (eligible : r = .established ∨ a = .established) (f : MaternityItem → FactStatus)
    (g : f .guidance = .established) (m : f .maternal = .established)
    (t : f .fetal = .established) :
    maternityCoverage.expected .established r a f = f .neonatal := by
  simp only [maternityCoverage, maternityItems, eitherConfirmed, eligible, true_and, ite_true,
    List.map, FactStatus.all, g, m, t, FactStatus.established_and, FactStatus.and_established]

-- 仅育龄妇女，前三项齐备。把新生儿保健待核判为否会破坏回传等式。
example : maternityCoverage.expected .established .established .negated
    (fun | .neonatal => .undetermined | _ => .established) = .undetermined :=
  maternity_newborn_status_of_eligible .established .negated (.inl rfl)
    (fun | .neonatal => .undetermined | _ => .established) rfl rfl rfl

/-! ## 第20条 再次妊娠前检查 -/

/-- 分别查明夫妻每一方是否在再孕前到县级或以上医疗保健机构受检。 -/
@[legal_model] structure SpouseExam where
  beforePregnancy : FactStatus -- 再孕前已接受医学检查
  countyOrAbove : FactStatus -- 该次受检机构达到县级

@[legal_model] def coupleExam :
    LegalModel (FactStatus → SpouseExam → SpouseExam → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 20 "1"
       "生育过严重缺陷患儿的妇女再次妊娠前，夫妻双方应当到县级以上医疗保健机构接受医学检查。"
     methods := [.literal]
     conclusion := "有该生育史时，双方均须在再次妊娠前受检，县级本身符合层级要求。"
     scopeNote := "核查同一对夫妻的检查记录，不要求同一机构或同日。"
     externalFacts := ["妇女此前是否生育过严重缺陷患儿、双方检查时间与机构层级。"] },
   fun history wife husband =>
     if history = .established then
       (wife.beforePregnancy.and wife.countyOrAbove).and
         (husband.beforePregnancy.and husband.countyOrAbove)
     else .undetermined⟩

theorem repeat_pregnancy_both_iff (history : FactStatus) (w h : SpouseExam) :
    coupleExam.expected history w h = .established ↔
      history = .established ∧
      (w.beforePregnancy = .established ∧ w.countyOrAbove = .established) ∧
      (h.beforePregnancy = .established ∧ h.countyOrAbove = .established) := by
  cases history <;> simp [coupleExam, FactStatus.and_eq_established_iff]

theorem repeat_pregnancy_late_exam (level : FactStatus) (w : SpouseExam) :
    coupleExam.expected .established w ⟨.negated, level⟩ = .negated := by
  cases w with
  | mk time site => cases time <;> cases site <;> rfl

theorem repeat_pregnancy_unknown_history (w h : SpouseExam) :
    coupleExam.expected .undetermined w h = .undetermined := rfl

@[legal_auxiliary "合取中任一项明确欠缺即否定，供夫妻检查和出证核验共用"]
private theorem eitherNegated (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "用成立和否定两个互斥结果刻画未定"]
private theorem pendingStatus (a : FactStatus) :
    a = .undetermined ↔ a ≠ .negated ∧ a ≠ .established := by
  cases a <;> decide

theorem repeat_pregnancy_exam_negated_iff (w h : SpouseExam) :
    coupleExam.expected .established w h = .negated ↔
      (w.beforePregnancy = .negated ∨ w.countyOrAbove = .negated) ∨
      (h.beforePregnancy = .negated ∨ h.countyOrAbove = .negated) := by
  simp only [coupleExam, ite_true, eitherNegated]

theorem repeat_pregnancy_exam_pending_iff (w h : SpouseExam) :
    coupleExam.expected .established w h = .undetermined ↔
      ((w.beforePregnancy ≠ .negated ∧ w.countyOrAbove ≠ .negated) ∧
       (h.beforePregnancy ≠ .negated ∧ h.countyOrAbove ≠ .negated)) ∧
      ¬ ((w.beforePregnancy = .established ∧ w.countyOrAbove = .established) ∧
         (h.beforePregnancy = .established ∧ h.countyOrAbove = .established)) := by
  rw [pendingStatus]
  simp only [ne_eq, repeat_pregnancy_exam_negated_iff, repeat_pregnancy_both_iff,
    not_or, true_and]

-- 仅妻方受检机构层级未明，四项均无确定欠缺。
example : coupleExam.expected .established ⟨.established, .undetermined⟩
    ⟨.established, .established⟩ = .undetermined :=
  (repeat_pregnancy_exam_pending_iff _ _).2 (by decide)

/-! ## 第22条 不能住院分娩 -/

@[legal_model] def deliverySafeguards :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 22 "1"
       "不能住院分娩的孕妇应当由经过培训、具备相应接生能力的接生人员实行消毒接生。"
     methods := [.literal]
     conclusion := "不能住院分娩时，同一接生人员须受过培训且具备相应能力，并实行消毒接生。"
     scopeNote := "仅有院外分娩事实不足以确定不能住院。"
     externalFacts := ["能否住院分娩、接生人员培训与能力、实际消毒接生情况。"] },
   fun unable trained capable disinfected =>
     if unable = .established then (trained.and capable).and disinfected
     else .undetermined⟩

theorem delivery_safeguards_iff (u t c d : FactStatus) :
    deliverySafeguards.expected u t c d = .established ↔
      u = .established ∧ (t = .established ∧ c = .established) ∧ d = .established := by
  cases u <;> simp [deliverySafeguards, FactStatus.and_eq_established_iff]

theorem delivery_scope_pending (u t c d : FactStatus) (h : u ≠ .established) :
    deliverySafeguards.expected u t c d = .undetermined := by
  simp [deliverySafeguards, h]

example : deliverySafeguards.expected .established .established .undetermined
    .established = .undetermined := rfl

/-! ## 第23条前段 出生医学证明 -/

/-- 出证条款列举的主体类别，不直接赋予签发资格。 -/
@[legal_model, legal_non_action] inductive BirthActor where
  | institution -- 医疗保健机构
  | homeAttendant -- 从事家庭接生的人员
  deriving DecidableEq

@[legal_model] def birthActors : LegalModel (List BirthActor) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 23 "1"
       "医疗保健机构和从事家庭接生的人员"
     methods := [.literal]
     conclusion := "两类主体分别列入，未要求共同签署。"
     scopeNote := "只核主体类别。" },
   [.institution, .homeAttendant]⟩

@[legal_model] def birthActorTerms : LegalModel.EnumerationMapping birthActors :=
  { entries := [("医疗保健机构", [.institution]), ("从事家庭接生的人员", [.homeAttendant])] }

@[legal_model] def birthCertificate :
    LegalModel ((BirthActor → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_06_011", "2017-11-05"⟩ 23 "1"
       "医疗保健机构和从事家庭接生的人员按照国务院卫生行政部门的规定，出具统一制发的新生儿出生医学证明；"
     methods := [.literal]
     conclusion := "主体在列后，分别查是否依规定办理及是否出具统一制发的证明。"
     scopeNote := "只核出证环节，不推定个人可独立签发，不涉及后段报告义务。"
     assumptions := ["逐一核查主体。同一主体同时记作机构和自然人时，身份记录矛盾，暂不判断。"]
     externalFacts := ["同一主体的身份、国务院卫生行政部门规定的适用与遵守情况、统一证明出具事实。"] },
   fun role prescribed issued =>
     if (birthActors.expected.map role).foldr FactStatus.or .negated = .established ∧
         ¬ (role .institution = .established ∧ role .homeAttendant = .established) then
       prescribed.and issued
     else .undetermined⟩

theorem birth_certificate_compliance_iff (r : BirthActor → FactStatus) (p i : FactStatus) :
    birthCertificate.expected r p i = .established ↔
      ((r .institution = .established ∨ r .homeAttendant = .established) ∧
       ¬ (r .institution = .established ∧ r .homeAttendant = .established)) ∧
      p = .established ∧ i = .established := by
  simp only [birthCertificate, birthActors, List.map, List.foldr, eitherConfirmed]
  split <;> simp_all [FactStatus.and_eq_established_iff]

theorem birth_certificate_negated_iff (r : BirthActor → FactStatus) (p i : FactStatus)
    (actor : (r .institution = .established ∨ r .homeAttendant = .established) ∧
      ¬ (r .institution = .established ∧ r .homeAttendant = .established)) :
    birthCertificate.expected r p i = .negated ↔ p = .negated ∨ i = .negated := by
  simp only [birthCertificate, birthActors, List.map, List.foldr, eitherConfirmed]
  rw [ite_eq_left (by simpa only [reduceCtorEq, or_false] using actor), eitherNegated]

theorem birth_certificate_pending_iff (r : BirthActor → FactStatus) (p i : FactStatus)
    (actor : (r .institution = .established ∨ r .homeAttendant = .established) ∧
      ¬ (r .institution = .established ∧ r .homeAttendant = .established)) :
    birthCertificate.expected r p i = .undetermined ↔
      (p ≠ .negated ∧ i ≠ .negated) ∧ ¬ (p = .established ∧ i = .established) := by
  rw [pendingStatus]
  simp only [ne_eq, birth_certificate_negated_iff r p i actor,
    birth_certificate_compliance_iff, actor, not_or, not_false_eq_true, true_and]

-- 仅机构身份成立，已出证但程序未核，不能判为否。
example : birthCertificate.expected (fun | .institution => .established | .homeAttendant => .negated)
    .undetermined .established = .undetermined :=
  (birth_certificate_pending_iff _ _ _ (by decide)).2 (by decide)

theorem birth_certificate_other_actor (r : BirthActor → FactStatus)
    (h : ∀ a, r a ≠ .established) (p i : FactStatus) :
    birthCertificate.expected r p i = .undetermined := by
  simp [birthCertificate, birthActors, eitherConfirmed, h]

theorem birth_certificate_conflicting_roles (p i : FactStatus) :
    birthCertificate.expected (fun _ => .established) p i = .undetermined := rfl

theorem home_birth_procedure_pending (i : FactStatus) :
    birthCertificate.expected (fun | .institution => .negated | .homeAttendant => .established)
      .undetermined i = (if i = .negated then .negated else .undetermined) := by
  cases i <;> rfl

-- 按条文顺序固定主引及全部辅引位置。
example :
    let readings := [premaritalItems.reading, premaritalCoverage.reading, appraisalRequest.reading,
      maternityItems.reading, maternityCoverage.reading, coupleExam.reading,
      deliverySafeguards.reading, birthActors.reading, birthCertificate.reading]
    let sources := readings.flatMap fun r => r.source :: r.supporting.map (·.source)
    sources.map (fun s => (s.provision.article, s.provision.paragraph)) =
      [(7, "2"), (7, "2.1"), (7, "2.2"), (7, "2.3"),
       (7, "1"), (7, "2"), (7, "2.1"), (7, "2.2"), (7, "2.3"), (11, "1"),
       (14, "2"), (14, "2.1"), (14, "2.2"), (14, "2.3"), (14, "2.4"),
       (14, "1"), (14, "2"), (14, "2.1"), (14, "2.2"), (14, "2.3"), (14, "2.4"),
       (20, "1"), (22, "1"), (23, "1"), (23, "1")] := rfl

end CnLaw.Semantics.Social.MaternalInfantHealth.CareServices
