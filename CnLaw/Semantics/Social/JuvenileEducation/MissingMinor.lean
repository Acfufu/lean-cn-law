import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预防未成年人犯罪法》第35、36条的查找、报警与护送
2020-12-26 修订，2021-06-01 施行。仅判断同一未成年人事件中的义务触发。
https://wb.flk.npc.gov.cn/flfg/PDF/9dd139bb19f64da1834dec8180fa653c.pdf
-/
namespace CnLaw.Semantics.Social.JuvenileEducation.MissingMinor
open CnLaw CnLaw.Organization

@[legal_model] structure Incident where
  awayOvernight : FactStatus
  ranAway : FactStatus
  onStreet : FactStatus

/-- 同一事件的两种修饰范围分别输出，报告必要性不决定查找。 -/
@[legal_model] structure SearchDuties where
  find : FactStatus
  informPolice : FactStatus
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Modifier where
  | both
  | overnightOnly
  deriving DecidableEq

@[legal_model] def search : LegalModel (Incident → Modifier → FactStatus → FactStatus → SearchDuties) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_013", "2020-12-26"⟩ 35 "1"
    "未成年人无故夜不归宿、离家出走的，父母或者其他监护人、所在的寄宿制学校应当及时查找，必要时向公安机关报告。").literalModel
    "监护人与所在寄宿制学校均须及时查找，必要时还须报告。分别测试无故统摄两项和只修饰前项。"
    "按每一已确认主体查询。无故针对相应事由认定，单纯流落街头不在本款列举内。"
    (fun i scope withoutCause necessary =>
      let trigger := match scope with
        | .both => (i.awayOvernight.or i.ranAway).and withoutCause
        | .overnightOnly => (i.awayOvernight.and withoutCause).or i.ranAway
      ⟨trigger, trigger.and necessary⟩)
    (externalFacts := ["未成年人身份、事由、无故与否、报告必要性及主体资格须外核。"])

/-- 仅在确认无适用学校时用 none，学校联系情况未知用 some .undetermined。 -/
@[legal_model] structure Contacts where
  guardianReached : FactStatus
  schoolReached : Option FactStatus

@[legal_model, legal_non_action] inductive FailureTest where
  | allFailed
  | anyFailed
  deriving DecidableEq

@[legal_model] def unreachable : LegalModel (Contacts → FailureTest → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_013", "2020-12-26"⟩ 35 "2"
    "收留夜不归宿、离家出走未成年人的，应当及时联系其父母或者其他监护人、所在学校；无法取得联系的，应当及时向公安机关报告。").literalModel
    "对无法取得联系分别测试所有适用对象均无法联系、任一适用对象无法联系。"
    "按义务主体独立取证。尚未尝试或仅未接通一次不当然构成无法联系。"
    (fun c test => match c.schoolReached with
      | none => c.guardianReached.not
      | some school => match test with
        | .allFailed => (c.guardianReached.or school).not
        | .anyFailed => (c.guardianReached.and school).not)
    (externalFacts := ["监护人与所在学校的可联系性、学校是否适用。"])

@[legal_model] structure HostDuties where
  contactGuardian : FactStatus
  contactSchool : FactStatus
  reportPromptly : FactStatus
  deriving DecidableEq

@[legal_model] def host : LegalModel (Incident → FactStatus → Contacts → FailureTest → HostDuties) :=
  unreachable.reading.source.literalModel
    "收留人及时联系监护人和所在学校，无法取得联系才触发本款及时报警义务。"
    "不沿用第一款的无故或必要性条件，联系义务与联系结果分开。"
    (fun i sheltered c test =>
      let active := sheltered.and (i.awayOvernight.or i.ranAway)
      ⟨active, if c.schoolReached.isSome then active else .negated,
        active.and (unreachable.expected c test)⟩)
    (externalFacts := ["收留、夜不归宿或离家出走事实及收留人联系情况。"])

@[legal_model] structure Response where
  found : FactStatus
  receivedReport : FactStatus
  boarding : FactStatus
  contacts : Contacts
  returnNecessary : FactStatus

/-- 末句救助与一般返送同时有依据时，分列返送条件及救助优先假设下的返送。 -/
@[legal_model] structure Protection where
  protectPromptly : FactStatus
  notifyGuardian : FactStatus
  notifyBoardingSchool : FactStatus
  returnCondition : FactStatus
  escortToRelief : FactStatus
  returnIfReliefFirst : FactStatus
  deriving DecidableEq

@[legal_model] def respond : LegalModel (Incident → Response → FailureTest → Protection) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_013", "2020-12-26"⟩ 36 "1"
    "对夜不归宿、离家出走或者流落街头的未成年人，公安机关、公共场所管理机构等发现或者接到报告后，应当及时采取有效保护措施，并通知其父母或者其他监护人、所在的寄宿制学校，必要时应当护送其返回住所、学校；无法与其父母或者其他监护人、学校取得联系的，应当护送未成年人到救助保护机构接受救助。").literalModel
    "发现或接报即触发保护与通知。返送看必要性，救助看失联，另列末句优先时的返送结果。"
    "限公安机关、公共场所管理机构等已核实主体。通知学校限寄宿制，失联判断按末句的学校范围。"
    (fun i r test =>
      let risk := (i.awayOvernight.or i.ranAway).or i.onStreet
      let active := risk.and (r.found.or r.receivedReport)
      let lost := unreachable.expected r.contacts test
      let back := active.and r.returnNecessary
      ⟨active, active, (if r.contacts.schoolReached.isSome then active.and r.boarding else .negated), back, active.and lost, back.and lost.not⟩)
    (supporting := [⟨unreachable.reading.source, .relatedProvision,
      "复用无法联系的两种对象组合，以处置主体自身联系情况重新计算。"⟩])
    (assumptions := ["救助优先仅作分流对照，条文未明定两种护送的先后。"])
    (externalFacts := ["事由、发现或实际接报、寄宿关系、联系结果、返送必要性。"])

/-- 同一短语的两种修饰范围，须由调用者选择，原文没有分别列举两项规则。 -/
@[legal_model] def modifierReadings : LegalModel (List Modifier) :=
  search.atSource search.reading.source [.both, .overnightOnly]

@[legal_model] def modifierMap : LegalModel.EnumerationMapping modifierReadings :=
  modifierReadings.mapSingle "无故夜不归宿、离家出走"

/-- 两种失联判断共用第二款的文字依据。第36条按其末句另查处置方的联系结果。 -/
@[legal_model] def failureReadings : LegalModel (List FailureTest) :=
  unreachable.atSource unreachable.reading.source [.allFailed, .anyFailed]

@[legal_model] def failureMap : LegalModel.EnumerationMapping failureReadings :=
  failureReadings.mapSingle "无法取得联系"

/-- 各款的规范要件编号，不表示实际履行行为。 -/
@[legal_model, legal_non_action] inductive Element where
  | absence | searchParties | promptSearch | conditionalReport
  | shelter | familyContact | schoolContact | failedContact | promptReport
  | risk | responders | detection | protection | familyNotice | boardingNotice
  | necessaryReturn | missingContacts | relief
  deriving DecidableEq, Repr

@[legal_model] def searchTerms : LegalModel (List Element) :=
  search.atSource search.reading.source [.absence, .searchParties, .promptSearch, .conditionalReport]

@[legal_model] def searchMap : LegalModel.EnumerationMapping searchTerms := searchTerms.mapAtoms
  [("未成年人无故夜不归宿、离家出走的，", .absence),
   ("父母或者其他监护人、所在的寄宿制学校应当", .searchParties),
   ("及时查找，", .promptSearch), ("必要时向公安机关报告", .conditionalReport)]

@[norm_projection] def searchProjection : LegalModel.EnumerationProjection searchTerms :=
  searchMap.statement .duty "父母或者其他监护人、所在的寄宿制学校"
    (variants := [(fun _ => "及时查找，向公安机关报告", none)])
    (prerequisites := ["未成年人无故夜不归宿、离家出走"])
    (decode := fun text => searchMap.decodeChain
      ["未成年人无故夜不归宿、离家出走的，", "父母或者其他监护人、所在的寄宿制学校应当", "及时查找，"]
      ("未成年人无故夜不归宿、离家出走的，父母或者其他监护人、所在的寄宿制学校应当" ++ text))

@[legal_model] def hostTerms : LegalModel (List Element) :=
  host.atSource host.reading.source [.shelter, .familyContact, .schoolContact, .failedContact, .promptReport]

@[legal_model] def hostMap : LegalModel.EnumerationMapping hostTerms := hostTerms.mapAtoms
  [("收留夜不归宿、离家出走未成年人的，应当", .shelter),
   ("及时联系其父母或者其他监护人、", .familyContact), ("所在学校；", .schoolContact),
   ("无法取得联系的，应当", .failedContact), ("及时向公安机关报告", .promptReport)]

@[norm_projection] def hostProjection : LegalModel.EnumerationProjection hostTerms :=
  hostMap.statement .duty "收留夜不归宿、离家出走未成年人的人"
    (variants := [(fun _ => "及时联系其父母或者其他监护人、所在学校；必要时，应当及时向公安机关报告", none)])
    (prerequisites := ["收留夜不归宿、离家出走的未成年人"])
    (decode := fun text => hostMap.decodeChain
      ["收留夜不归宿、离家出走未成年人的，应当", "及时联系其父母或者其他监护人、",
       "所在学校；", "无法取得联系的，应当"]
      ("收留夜不归宿、离家出走未成年人的，应当" ++ text))

@[legal_model] def responseTerms : LegalModel (List Element) :=
  respond.atSource respond.reading.source
    [.risk, .responders, .detection, .protection, .familyNotice, .boardingNotice,
     .necessaryReturn, .missingContacts, .relief]

@[legal_model] def responseMap : LegalModel.EnumerationMapping responseTerms := responseTerms.mapAtoms
  [("对夜不归宿、离家出走或者流落街头的未成年人，", .risk),
   ("公安机关、公共场所管理机构等", .responders), ("发现或者接到报告后，应当", .detection),
   ("及时采取有效保护措施，", .protection), ("并通知其父母或者其他监护人、", .familyNotice),
   ("所在的寄宿制学校，", .boardingNotice), ("必要时应当护送其返回住所、学校；", .necessaryReturn),
   ("无法与其父母或者其他监护人、学校取得联系的，应当", .missingContacts),
   ("护送未成年人到救助保护机构接受救助", .relief)]

@[norm_projection] def responseProjection : LegalModel.EnumerationProjection responseTerms :=
  responseMap.statement .duty "公安机关、公共场所管理机构等"
    (variants := [(fun _ => "及时采取有效保护措施，并通知其父母或者其他监护人、所在的寄宿制学校，必要时应当护送其返回住所、学校", none)])
    (prerequisites := ["发现或者接到报告对夜不归宿、离家出走或者流落街头的未成年人"])
    (decode := fun text => responseMap.decodeChain
      ["对夜不归宿、离家出走或者流落街头的未成年人，", "公安机关、公共场所管理机构等",
       "发现或者接到报告后，应当", "及时采取有效保护措施，", "并通知其父母或者其他监护人、",
       "所在的寄宿制学校，", "必要时应当护送其返回住所、学校；",
       "无法与其父母或者其他监护人、学校取得联系的，应当"]
      ("对夜不归宿、离家出走或者流落街头的未成年人，公安机关、公共场所管理机构等发现或者接到报告后，应当" ++ text))

/-- 逐事由核对查找条件，并锁定报告必要性只限制报告。 -/
theorem search_exact (i : Incident) (m : Modifier) (causeFree need : FactStatus) :
    let basis := (i.awayOvernight.and causeFree).or
      (match m with
       | .both => i.ranAway.and causeFree
       | .overnightOnly => i.ranAway)
    search.expected i m causeFree need = ⟨basis, basis.and need⟩ := by
  obtain ⟨a, b, c⟩ := i
  cases a <;> cases b <;> cases m <;> cases causeFree <;> rfl

theorem scope_difference (street need : FactStatus) :
    let i : Incident := ⟨.negated, .established, street⟩
    search.expected i .both .negated need = ⟨.negated, .negated⟩ ∧
    search.expected i .overnightOnly .negated need = ⟨.established, need⟩ := by
  cases street <;> cases need <;> decide

/-- 已联系、确实无法联系、尚待查明三者在两种口径下的完整结果。 -/
theorem contact_exact (g : FactStatus) (s : Option FactStatus) (t : FailureTest) :
    unreachable.expected ⟨g, s⟩ t =
      match s with
      | none => g.not
      | some school => match t with
        | .allFailed => g.not.and school.not
        | .anyFailed => g.not.or school.not := by
  cases s with
  | none => rfl
  | some school => cases t <;> cases school <;> cases g <;> decide

theorem host_exact (i : Incident) (h : FactStatus) (c : Contacts) (t : FailureTest) :
    let base := h.and (i.awayOvernight.or i.ranAway)
    host.expected i h c t =
      ⟨base, if c.schoolReached.isSome then base else .negated,
        base.and (unreachable.expected c t)⟩ := by
  rfl

/-- 学校明确无法联系，监护人待查。联系两方的义务不因失联口径而变。 -/
theorem partial_contact (street : FactStatus) :
    let i : Incident := ⟨.established, .negated, street⟩
    let c : Contacts := ⟨.undetermined, some .negated⟩
    host.expected i .established c .allFailed = ⟨.established, .established, .undetermined⟩ ∧
    host.expected i .established c .anyFailed = ⟨.established, .established, .established⟩ := by
  cases street <;> decide

theorem response_exact (i : Incident) (r : Response) (t : FailureTest) :
    let event := (i.awayOvernight.or i.ranAway).or i.onStreet
    let duty := event.and (r.found.or r.receivedReport)
    let failed := unreachable.expected r.contacts t
    respond.expected i r t =
      ⟨duty, duty, if r.contacts.schoolReached.isSome then duty.and r.boarding else .negated,
       duty.and r.returnNecessary, duty.and failed, (duty.and r.returnNecessary).and failed.not⟩ := by
  rfl

/-- 单独流落街头不触发两类第35条义务。第36条已接报即足，救助不取决于返送必要性。 -/
theorem street_report (h found need : FactStatus) (t : FailureTest) (m : Modifier) :
    let i : Incident := ⟨.negated, .negated, .established⟩
    let c : Contacts := ⟨.negated, some .negated⟩
    search.expected i m .established .established = ⟨.negated, .negated⟩ ∧
    host.expected i h c t = ⟨.negated, .negated, .negated⟩ ∧
    respond.expected i ⟨found, .established, .negated, c, need⟩ t =
      ⟨.established, .established, .negated, need, .established, .negated⟩ := by
  refine ⟨?_, ?_, ?_⟩
  · cases m <;> rfl
  · cases h <;> cases t <;> rfl
  · cases found <;> cases need <;> cases t <;> rfl

/-- 已有收留人报警义务仍须另核实际接报。接报后机关联系成功，不沿用收留人的失败结果。 -/
theorem fresh_contacts (street received : FactStatus) (t : FailureTest) :
    let i : Incident := ⟨.negated, .established, street⟩
    let r : Response := ⟨.negated, received, .established, ⟨.established, some .established⟩, .established⟩
    (host.expected i .established ⟨.negated, some .negated⟩ t).reportPromptly = .established ∧
    respond.expected i r t = ⟨received, received, received, received, .negated, received⟩ := by
  cases street <;> cases received <;> cases t <;> decide

/-- 单独发现亦足。监护人已联系但普通学校失联，分歧影响护送，不影响保护。 -/
theorem destination_split (reported : FactStatus) :
    let i : Incident := ⟨.established, .negated, .negated⟩
    let r : Response := ⟨.established, reported, .negated, ⟨.established, some .negated⟩, .established⟩
    respond.expected i r .allFailed =
      ⟨.established, .established, .negated, .established, .negated, .established⟩ ∧
    respond.expected i r .anyFailed =
      ⟨.established, .established, .negated, .established, .established, .negated⟩ := by
  cases reported <;> decide

/-- 只在救助优先的假设下，救助已触发就排除同时返送。 -/
theorem relief_excludes_priority_return (i : Incident) (r : Response) (t : FailureTest) :
    let result := respond.expected i r t
    result.escortToRelief = .established → result.returnIfReliefFirst = .negated := by
  rw [response_exact]
  generalize ((i.awayOvernight.or i.ranAway).or i.onStreet).and
    (r.found.or r.receivedReport) = active
  generalize unreachable.expected r.contacts t = lost
  cases active <;> cases lost <;> cases r.returnNecessary <;> simp [FactStatus.and, FactStatus.not]

/-- 学校是否能联系尚不清楚，不能当成没有学校，亦不能据此决定护送去向。 -/
theorem pending_destination (t : FailureTest) :
    let i : Incident := ⟨.negated, .established, .undetermined⟩
    let g := match t with
      | .allFailed => FactStatus.negated
      | .anyFailed => FactStatus.established
    let r : Response := ⟨.established, .negated, .undetermined, ⟨g, some .undetermined⟩, .established⟩
    respond.expected i r t =
      ⟨.established, .established, .undetermined, .established, .undetermined, .undetermined⟩ := by
  cases t <;> decide

end CnLaw.Semantics.Social.JuvenileEducation.MissingMinor
