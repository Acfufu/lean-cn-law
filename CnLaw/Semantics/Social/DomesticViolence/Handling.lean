import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国反家庭暴力法》处置与证据
2015-12-27 通过，2016-03-01 施行。第7、13、15至18、20条节选。
https://xxgk.jcgov.gov.cn/szfgzbm/jcsgaj/fdzdgknr_31177/fgwj_31187/202203/t20220321_1570738.shtml

先核诊疗、求助和接警，再核告诫、查访、庇护和证据。各问限同一事件和相应主体。
事实不明或证据冲突填未定。否定只针对具体条件，不判断免责、处罚或最终裁判。
-/

namespace CnLaw.Semantics.Social.DomesticViolence.Handling
open CnLaw CnLaw.Organization FactStatus
open CnLaw.Semantics.Constitution.LocalOrgans

@[legal_auxiliary "三值析取成立的通用消去式"]
private theorem eitherEstablished (x y : FactStatus) :
    x.or y = established ↔ x = established ∨ y = established := by
  cases x <;> cases y <;> decide

/-- 同一次诊疗，分别返回记录义务和义务已触发且记录已做好。 -/
@[legal_model] def clinicalRecord : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 7 "2"
        "医疗机构应当做好家庭暴力受害人的诊疗记录。"
     methods := [.literal]
     conclusion := "医疗机构为家暴受害人诊疗即负记录义务。"
     scopeNote := "只查本次诊疗，不要求先报案或先取得鉴定意见。"
     externalFacts := ["医疗机构身份、为家暴受害人诊疗、做好相应记录。"] },
   fun medical care recorded =>
     if medical = established then (care, care.and recorded)
     else (undetermined, undetermined)⟩

/-- 医疗机构身份未明或已否定时，记录义务待核，即使已有诊疗记录也一样。 -/
theorem dv_record_trigger (m c r : FactStatus) :
    (clinicalRecord.expected m c r).1 = (if m = established then c else undetermined) := by
  cases m <;> rfl

theorem victim_record_iff (m c r : FactStatus) :
    (clinicalRecord.expected m c r).2 = established ↔
      m = established ∧ c = established ∧ r = established := by
  cases m <;> simp [clinicalRecord, and_eq_established_iff]

theorem victim_record_duty (r : FactStatus) :
    clinicalRecord.expected established established r = (established, r) := by
  cases r <;> rfl

/-- 只取第13条第1款后句，投诉、反映、求助分别输入。 -/
@[legal_model] def unitHelp : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 13 "1"
        "有关单位接到家庭暴力投诉、反映或者求助后，应当给予帮助、处理。"
     methods := [.literal]
     conclusion := "有关单位接到任一类信息即应给予帮助、处理。"
     scopeNote := "仅问该单位的义务，不推定公安机关已接报。"
     externalFacts := ["有关单位身份及接到家暴投诉、反映、求助的事实。"] },
   fun relevant complaint account request =>
     if relevant = established then complaint.or (account.or request) else undetermined⟩

theorem dv_unit_help_iff (u c a r : FactStatus) :
    unitHelp.expected u c a r = established ↔
      u = established ∧ (c = established ∨ a = established ∨ r = established) := by
  cases u <;> simp [unitHelp, eitherEstablished]

/-- 公安机关对同一报案的各项履行事实。及时性与调查取证所依规定由外部核定。 -/
@[legal_model] structure Response where
  promptDispatch : FactStatus
  stopViolence : FactStatus
  lawfulInvestigation : FactStatus
  assistCare : FactStatus
  assistAssessment : FactStatus

@[legal_model] def policeResponse : LegalModel (FactStatus → Response → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 15 "1"
        "公安机关接到家庭暴力报案后应当及时出警，制止家庭暴力，按照有关规定调查取证，协助受害人就医、鉴定伤情。"
     methods := [.literal]
     conclusion := "公安机关接报即负处置义务，完整履行须兼顾两类协助。"
     scopeNote := "第一项核触发，第二项核触发且全部履行。不推断第2款安置条件。"
     externalFacts := ["公安机关接到家暴报案及各项履行情况。"] },
   fun received r =>
     (received, all [received, r.promptDispatch, r.stopViolence, r.lawfulInvestigation,
                     r.assistCare, r.assistAssessment])⟩

/-- 已接报但未及时出警，其余四项已做时应得（肯定，否定）。
把接报与及时出警合取作首项会误得（否定，否定），违反此式。 -/
theorem dv_response_trigger (received : FactStatus) (r : Response) :
    (policeResponse.expected received r).1 = received := by
  rfl

theorem dv_response_complete_iff (p : FactStatus) (r : Response) :
    (policeResponse.expected p r).2 = established ↔
      p = established ∧ r.promptDispatch = established ∧ r.stopViolence = established ∧
      r.lawfulInvestigation = established ∧ r.assistCare = established ∧
      r.assistAssessment = established := by
  simp [policeResponse, all, and_eq_established_iff]

theorem help_without_police_report (c a : FactStatus) (r : Response) :
    unitHelp.expected established c a established = established ∧
    (policeResponse.expected undetermined r).1 = undetermined := by
  exact ⟨(dv_unit_help_iff ..).2 ⟨rfl, Or.inr (Or.inr rfl)⟩, rfl⟩

/-- 第一项只问法定情形，第二项再问公安机关是否采取至少一项列明措施。 -/
@[legal_model] def minorResponse : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 16 "1"
        "家庭暴力情节较轻，依法不给予治安管理处罚的，由公安机关对加害人给予批评教育或者出具告诫书。"
     methods := [.literal]
     conclusion := "情节较轻与依法不给予治安管理处罚须同时成立。批评教育和出具告诫书是两种列明措施。"
     scopeNote := "只核有无采取列明措施，不判断选用是否适当、能否并用或处罚是否合法。"
     externalFacts := ["家暴情节较轻、依法不予治安处罚、公安机关对加害人批评教育、出具告诫书。"] },
   fun minor noPenalty education issued =>
     let trigger := minor.and noPenalty
     (trigger, trigger.and (education.or issued))⟩

/-- 情节较轻且依法不予处罚，两项措施均未采取时应得（肯定，否定）。
把履行结果复制到首项会误得（否定，否定），违反此式。 -/
theorem dv_minor_trigger (minor noPenalty education issued : FactStatus) :
    (minorResponse.expected minor noPenalty education issued).1 = minor.and noPenalty := by
  rfl

theorem dv_minor_measures_iff (m n e i : FactStatus) :
    (minorResponse.expected m n e i).2 = established ↔
      m = established ∧ n = established ∧ (e = established ∨ i = established) := by
  simp [minorResponse, and_eq_established_iff, eitherEstablished, and_assoc]

theorem dv_minor_pending_penalty (e : FactStatus) :
    minorResponse.expected established undetermined e established =
      (undetermined, undetermined) := by
  cases e <;> rfl

@[legal_model, legal_non_action] inductive WarningField where
  | identity | facts | prohibition
  deriving DecidableEq, Repr

@[legal_model] def contents : LegalModel (List WarningField) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 16 "2"
        "加害人的身份信息、家庭暴力的事实陈述、禁止加害人实施家庭暴力"
     methods := [.literal]
     conclusion := "三项内容分别必备。"
     scopeNote := "只列明示部分，允许其他内容。" },
   [.identity, .facts, .prohibition]⟩

@[legal_model] def contentsMapping : LegalModel.EnumerationMapping contents :=
  { entries := [("加害人的身份信息", [.identity]),
                ("家庭暴力的事实陈述", [.facts]),
                ("禁止加害人实施家庭暴力", [.prohibition])] }

@[legal_model] def contentCheck : LegalModel ((WarningField → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 16 "2"
        "告诫书应当包括加害人的身份信息、家庭暴力的事实陈述、禁止加害人实施家庭暴力等内容。"
     methods := [.literal]
     conclusion := "逐项检查同一告诫书，额外记载不能补足遗漏。"
     scopeNote := "只问明列内容齐备，不判断文书效力。"
     externalFacts := ["每一项是否已载明。"] },
   fun present => all (contents.expected.map present)⟩

theorem dv_warning_fields_iff (p : WarningField → FactStatus) :
    contentCheck.expected p = established ↔
      p .identity = established ∧ p .facts = established ∧ p .prohibition = established := by
  simp [contentCheck, contents, all, and_eq_established_iff]

@[legal_model, legal_non_action] inductive Party where
  | offender | victim
  deriving DecidableEq, Repr

@[legal_model] def recipients : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 17 "1"
        "加害人、受害人"
     methods := [.literal]
     conclusion := "送交对象包括双方。"
     scopeNote := "不把通知基层组织计作向当事人送交。" },
   [.offender, .victim]⟩

@[legal_model] def recipientsMapping : LegalModel.EnumerationMapping recipients :=
  { entries := [("加害人", [.offender]),
                ("受害人", [.victim])] }

@[legal_model, legal_non_action] inductive Committee where
  | residents | villagers
  deriving DecidableEq, Repr

@[legal_model] def committees : LegalModel (List Committee) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 17 "1"
        "居民委员会、村民委员会"
     methods := [.literal]
     conclusion := "通知对象依当地相应委员会分别核验。"
     scopeNote := "不据此认定具体管辖。" },
   [.residents, .villagers]⟩

@[legal_model] def committeesMapping : LegalModel.EnumerationMapping committees :=
  { entries := [("居民委员会", [.residents]),
                ("村民委员会", [.villagers])] }

@[legal_model, legal_organization_use] def committeeRefs :
    OrganizationReferences committeesMapping :=
  ⟨fun
    | .residents => some (.organizationType residentCommitteeType)
    | .villagers => some (.organizationType villageCommitteeType)⟩

/-- 每次核一个相关委员会。未确认出具时不从后续行为反推文书存在。 -/
@[legal_model] def delivery : LegalModel (FactStatus → (Party → FactStatus) →
    Committee → FactStatus → (Committee → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 17 "1"
        "公安机关应当将告诫书送交加害人、受害人，并通知居民委员会、村民委员会。"
     methods := [.literal]
     conclusion := "公安机关出具后应向双方送交并通知相应委员会。"
     scopeNote := "只核该委员会所涉流程。未出具或主体关系不明时不评履行。"
     externalFacts := ["出具、对各方的送交、本地委员会关联、通知。"] },
   fun issued served committee localLink notified =>
     if issued = established ∧ committee ∈ committees.expected ∧ localLink = established then
       (all (recipients.expected.map served)).and (notified committee)
     else undetermined⟩

theorem dv_delivery_iff (i l : FactStatus) (n : Committee → FactStatus) (s : Party → FactStatus) (c : Committee) :
    delivery.expected i s c l n = established ↔
      i = established ∧ l = established ∧ s .offender = established ∧
      s .victim = established ∧ n c = established := by
  cases c <;> cases i <;> cases l <;>
    simp [delivery, committees, recipients, all, and_eq_established_iff, and_assoc]

/-- 仅批评教育可满足第16条列明措施检查，不能据此确认第17条送交。 -/
theorem dv_education_without_letter (s : Party → FactStatus) (c : Committee)
    (l : FactStatus) (n : Committee → FactStatus) :
    minorResponse.expected established established established negated =
      (established, established) ∧
    delivery.expected negated s c l n = undetermined := ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Visitor where
  | residents | villagers | station
  deriving DecidableEq, Repr

@[legal_model] def visitors : LegalModel (List Visitor) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 17 "2"
        "居民委员会、村民委员会、公安派出所"
     methods := [.literal]
     conclusion := "三类主体分别负有查访监督职责。"
     scopeNote := "逐一核定与本案的联系。" },
   [.residents, .villagers, .station]⟩

@[legal_model] def visitorsMapping : LegalModel.EnumerationMapping visitors :=
  { entries := [("居民委员会", [.residents]),
                ("村民委员会", [.villagers]),
                ("公安派出所", [.station])] }

@[legal_model, legal_organization_use] def visitorRefs :
    OrganizationReferences visitorsMapping :=
  ⟨fun
    | .residents => some (.organizationType residentCommitteeType)
    | .villagers => some (.organizationType villageCommitteeType)
    | .station => none⟩

@[legal_model] def visitTargets : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 17 "2"
        "加害人、受害人"
     methods := [.literal]
     conclusion := "收件的加害人和受害人分别是查访对象。"
     scopeNote := "不把受害人列为停止施暴的监督对象。" },
   [.offender, .victim]⟩

@[legal_model] def visitTargetsMapping : LegalModel.EnumerationMapping visitTargets :=
  { entries := [("加害人", [.offender]), ("受害人", [.victim])] }

@[legal_model] def followUp : LegalModel (Visitor → FactStatus → (Party → FactStatus) →
    Party → (Visitor → Party → FactStatus) → (Visitor → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 17 "2"
        "居民委员会、村民委员会、公安派出所应当对收到告诫书的加害人、受害人进行查访，监督加害人不再实施家庭暴力。"
     methods := [.literal]
     conclusion := "按各人是否收到告诫书核查访对象。查访该人之外还须监督加害人。"
     scopeNote := "按同一份告诫书分别核对每一主体与当事人。第二项核对该人查访和对加害人监督两项履行。"
     externalFacts := ["主体与案件关联、双方各自收件、查访所选当事人、监督加害人。"] },
   fun who linked received person visited supervised =>
     if (who, person) ∈ visitors.expected.flatMap (fun w =>
          visitTargets.expected.map (w, ·)) ∧ linked = established then
       (received person, (received person).and ((visited who person).and (supervised who)))
     else (undetermined, undetermined)⟩

/-- 主体关联已定、双方均收件，未查访加害人时，对加害人应得（肯定，否定）。
把加害人的首项固定为未定会误得（未定，否定），违反此式。 -/
theorem dv_follow_up_trigger (w : Visitor) (linked : FactStatus) (received : Party → FactStatus)
    (person : Party) (visited : Visitor → Party → FactStatus) (supervised : Visitor → FactStatus) :
    (followUp.expected w linked received person visited supervised).1 =
      (if linked = established then received person else undetermined) := by
  cases w <;> cases person <;> cases linked <;> rfl

theorem dv_follow_up_iff (w : Visitor) (l : FactStatus)
    (v : Visitor → Party → FactStatus) (s : Visitor → FactStatus) (r : Party → FactStatus) (p : Party) :
    (followUp.expected w l r p v s).2 = established ↔
      l = established ∧ r p = established ∧ v w p = established ∧ s w = established := by
  cases w <;> cases p <;> cases l <;>
    simp [followUp, visitors, visitTargets, and_eq_established_iff]

theorem dv_one_receipt (w : Visitor) (v : Visitor → Party → FactStatus) (s : Visitor → FactStatus) :
    let r : Party → FactStatus := fun p => if p = .victim then established else undetermined
    (followUp.expected w established r .victim v s).1 = established ∧
    (followUp.expected w established r .offender v s).1 = undetermined := by
  cases w <;> exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Government where
  | county | districtedCity
  deriving DecidableEq, Repr

@[legal_model] def governments : LegalModel (List Government) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 18 "1"
        "县级或者设区的市级人民政府"
     methods := [.literal]
     conclusion := "人民政府修饰两个层级。"
     scopeNote := "只列本条授权设立的政府层级。" },
   [.county, .districtedCity]⟩

@[legal_model] def governmentsMapping : LegalModel.EnumerationMapping governments :=
  { entries := [("县级", [.county]),
                ("设区的市级人民政府", [.districtedCity])] }

@[legal_model, legal_organization_use] def governmentRefs :
    OrganizationReferences governmentsMapping :=
  ⟨fun _ => some (.organizationType localGovernmentType)⟩

@[legal_model, legal_non_action] inductive Arrangement where
  | alone | withRelief
  deriving DecidableEq, Repr

@[legal_model] def arrangements : LegalModel (List Arrangement) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 18 "1"
        "单独或者依托救助管理机构"
     methods := [.literal]
     conclusion := "两种设立方式均可。"
     scopeNote := "依托机构不改变设立主体。" },
   [.alone, .withRelief]⟩

@[legal_model] def arrangementsMapping : LegalModel.EnumerationMapping arrangements :=
  { entries := [("单独", [.alone]),
                ("依托救助管理机构", [.withRelief])] }

@[legal_model] def shelter : LegalModel (Option Government → Option Arrangement → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 18 "1"
        "县级或者设区的市级人民政府可以单独或者依托救助管理机构设立临时庇护场所，为家庭暴力受害人提供临时生活帮助。"
     methods := [.literal]
     conclusion := "两级政府均可选择任一明列方式设立临时庇护场所，为家暴受害人提供临时生活帮助。"
     scopeNote := "只问本条明示授权，主体或方式未能匹配则待核。不决定安置或紧急收住。"
     externalFacts := ["已核定的人民政府层级、设立方式、法定用途。"] },
   fun authority mode purpose =>
     match authority, mode with
     | some g, some a =>
       if (g, a) ∈ governments.expected.flatMap (fun level =>
         arrangements.expected.map (level, ·)) then purpose else undetermined
     | _, _ => undetermined⟩

theorem dv_shelter_choices (g : Government) (a : Arrangement) :
    shelter.expected (some g) (some a) established = established ∧
    shelter.expected (some g) (some a) negated = negated ∧
    shelter.expected (some g) (some a) undetermined = undetermined := by
  cases g <;> cases a <;> exact ⟨rfl, rfl, rfl⟩

theorem dv_shelter_unmatched (g : Option Government) (a : Option Arrangement) (p : FactStatus) :
    shelter.expected none a p = undetermined ∧ shelter.expected g none p = undetermined := by
  cases g <;> exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Material where
  | dispatch | warning | assessment
  deriving DecidableEq, Repr

@[legal_model] def evidence : LegalModel (List Material) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 20 "1"
        "公安机关出警记录、告诫书、伤情鉴定意见"
     methods := [.literal]
     conclusion := "三类材料均可进入证据审查。"
     scopeNote := "未明列的材料另核。" },
   [.dispatch, .warning, .assessment]⟩

@[legal_model] def evidenceMapping : LegalModel.EnumerationMapping evidence :=
  { entries := [("公安机关出警记录", [.dispatch]),
                ("告诫书", [.warning]),
                ("伤情鉴定意见", [.assessment])] }

@[legal_model] def evidenceRoute : LegalModel (FactStatus → (Material → FactStatus) →
    FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_023", "2016-03-01"⟩ 20 "1"
        "人民法院审理涉及家庭暴力的案件，可以根据公安机关出警记录、告诫书、伤情鉴定意见等证据，认定家庭暴力事实。"
     methods := [.literal]
     conclusion := "人民法院审理涉家暴案件时可依据相关证据认定事实，明列证据不要求齐备。"
     scopeNote := "只问是否有可供审查的证据路径，不判断证明力、证明标准或家暴事实成立。"
     externalFacts := ["法院正在审理涉家暴案件、各明列证据可供审查、其他可用证据。"] },
   fun hearing available other =>
     if hearing = established then
       (evidence.expected.map available).foldr FactStatus.or other
     else undetermined⟩

theorem dv_evidence_route_iff (h o : FactStatus) (p : Material → FactStatus) :
    evidenceRoute.expected h p o = established ↔
      h = established ∧ (p .dispatch = established ∨ p .warning = established ∨
        p .assessment = established ∨ o = established) := by
  cases h <;> simp [evidenceRoute, evidence, eitherEstablished]

theorem dv_evidence_open (o : FactStatus) :
    evidenceRoute.expected established (fun _ => negated) o = o := by
  cases o <;> rfl

-- 仅有告诫书可供审查，且没有出警记录、鉴定意见或其他证据。
example : evidenceRoute.expected established
    (fun m => if m = .warning then established else negated) negated = established := rfl

example :
    committeeRefs.referent .residents = some (.organizationType residentCommitteeType) ∧
    committeeRefs.referent .villagers = some (.organizationType villageCommitteeType) ∧
    visitorRefs.referent .residents = some (.organizationType residentCommitteeType) ∧
    visitorRefs.referent .villagers = some (.organizationType villageCommitteeType) ∧
    visitorRefs.referent .station = none ∧
    governmentRefs.referent .county = some (.organizationType localGovernmentType) ∧
    governmentRefs.referent .districtedCity = some (.organizationType localGovernmentType) :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

-- 按条款顺序逐一固定主引与辅引位置。
example :
    [clinicalRecord.reading,
     unitHelp.reading,
     policeResponse.reading,
     minorResponse.reading,
     contents.reading,
     contentCheck.reading,
     recipients.reading,
     committees.reading,
     delivery.reading,
     visitors.reading,
     visitTargets.reading,
     followUp.reading,
     governments.reading,
     arrangements.reading,
     shelter.reading,
     evidence.reading,
     evidenceRoute.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun t => (t.source.provision.article, t.source.provision.paragraph))) =
    [((7, "2"), []),
     ((13, "1"), []),
     ((15, "1"), []),
     ((16, "1"), []),
     ((16, "2"), []),
     ((16, "2"), []),
     ((17, "1"), []),
     ((17, "1"), []),
     ((17, "1"), []),
     ((17, "2"), []),
     ((17, "2"), []),
     ((17, "2"), []),
     ((18, "1"), []),
     ((18, "1"), []),
     ((18, "1"), []),
     ((20, "1"), []),
     ((20, "1"), [])] := rfl

end CnLaw.Semantics.Social.DomesticViolence.Handling
