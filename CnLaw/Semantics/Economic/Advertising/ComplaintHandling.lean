import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国广告法》第53、72条　投诉举报的办理与履职责任

2021-04-29 第二次修正并施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_5474cf75173c45d6a0379730fb4e8d97.html
每次核对同一广告、同一收件事件。责任按同一人、同一行为分别查明。
-/

namespace CnLaw.Semantics.Economic.Advertising.ComplaintHandling
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Filing where
  | complaint | report
  deriving DecidableEq

@[legal_model] def filing : LegalModel (List Filing) :=
  (⟨⟨.registered "cn_05_022", "2021-04-29", 53, "1"⟩,
    "任何单位或者个人有权向市场监督管理部门和有关部门投诉、举报违反本法的行为。"⟩ : LawSource.SourceText).literalModel
    "任何单位或个人可就违反本法的行为向市场监管部门和有关部门投诉、举报。"
    "限第53条第1款投诉举报权。" [.complaint, .report]

@[legal_model] def filingMap : LegalModel.EnumerationMapping filing :=
  filing.mapSingleExplicit
    "任何单位或者个人有权向市场监督管理部门和有关部门投诉、举报违反本法的行为" [.complaint, .report]

@[norm_projection] def filingProjection : LegalModel.EnumerationProjection filing :=
  filingMap.statement .right "任何单位或者个人"
    (decode := filingMap.decodeExact
      "向市场监督管理部门和有关部门投诉、举报违反本法的行为"
      "任何单位或者个人有权向市场监督管理部门和有关部门投诉、举报违反本法的行为")

@[legal_model, legal_non_action] inductive Contact where
  | telephone | mailbox | email
  deriving DecidableEq

@[legal_model] def contacts : LegalModel (List Contact) :=
  (filing.reading.source.atPosition 53 "1"
    "市场监督管理部门和有关部门应当向社会公开受理投诉、举报的电话、信箱或者电子邮件地址").literalModel
    "两类部门须公开受理渠道，保留三个原文选项，不裁断组合要求。"
    "限第53条第1款受理渠道公开。" [.telephone, .mailbox, .email]

@[legal_model] def contactsMap : LegalModel.EnumerationMapping contacts :=
  contacts.mapSingleExplicit
    "市场监督管理部门和有关部门应当向社会公开受理投诉、举报的电话、信箱或者电子邮件地址" [.telephone, .mailbox, .email]

@[norm_projection] def contactsProjection : LegalModel.EnumerationProjection contacts :=
  contactsMap.statement .duty "市场监督管理部门和有关部门"
    (decode := contactsMap.decodeExact
      "向社会公开受理投诉、举报的电话、信箱或者电子邮件地址"
      "市场监督管理部门和有关部门应当向社会公开受理投诉、举报的电话、信箱或者电子邮件地址")

@[legal_model, legal_non_action] inductive Step where
  | handlingDate | noticeDate
  deriving DecidableEq

@[legal_model] def response : LegalModel (List Step) :=
  (filing.reading.source.atPosition 53 "1"
    "接到投诉、举报的部门应当自收到投诉之日起七个工作日内，予以处理并告知投诉、举报人。").literalModel
    "接收部门须处理并告知，七个工作日的起算文字只写投诉。"
    "限第53条第1款处理与告知。" [.handlingDate, .noticeDate]

@[legal_model] def responseMap : LegalModel.EnumerationMapping response :=
  response.mapSingleExplicit
    "接到投诉、举报的部门应当自收到投诉之日起七个工作日内，予以处理并告知投诉、举报人" [.handlingDate, .noticeDate]

@[norm_projection] def responseProjection : LegalModel.EnumerationProjection response :=
  responseMap.statement .procedure "接到投诉、举报的部门"
    (decode := responseMap.decodeExact
      "自收到投诉之日起七个工作日内予以处理并告知投诉、举报人"
      "接到投诉、举报的部门应当自收到投诉之日起七个工作日内，予以处理并告知投诉、举报人")
    (proceduralTiming := some "自收到投诉之日起七个工作日内")
    (quantityConstraint := some "七个工作日")
    (variants := [(fun _ => "自收到投诉之日起七个工作日内予以处理", none)])
    (wrongActors := ["接到举报的上级机关"])

@[legal_model, legal_non_action] inductive Recipient where
  | superior | supervisory
  deriving DecidableEq

@[legal_model] def recourse : LegalModel (List Recipient) :=
  (filing.reading.source.atPosition 53 "2"
    "市场监督管理部门和有关部门不依法履行职责的，任何单位或者个人有权向其上级机关或者监察机关举报。").literalModel
    "部门不依法履职时，任何单位或个人均可向两类机关之一举报。"
    "限第53条第2款履职举报权。" [.superior, .supervisory]

@[legal_model] def recourseMap : LegalModel.EnumerationMapping recourse :=
  recourse.mapSingleExplicit
    "市场监督管理部门和有关部门不依法履行职责的，任何单位或者个人有权向其上级机关或者监察机关举报" [.superior, .supervisory]

@[norm_projection] def recourseProjection : LegalModel.EnumerationProjection recourse :=
  recourseMap.statement .right "任何单位或者个人"
    (decode := recourseMap.decodeExact
      "向市场监督管理部门和有关部门的上级机关或者监察机关举报其不依法履行职责的行为"
      "市场监督管理部门和有关部门不依法履行职责的，任何单位或者个人有权向其上级机关或者监察机关举报")
    (prerequisites := ["市场监督管理部门和有关部门不依法履行职责"])

@[legal_model, legal_non_action] inductive ReviewStep where
  | lawfulHandling | timelyResultNotice
  deriving DecidableEq

@[legal_model] def followUp : LegalModel (List ReviewStep) :=
  (filing.reading.source.atPosition 53 "2"
    "接到举报的机关应当依法作出处理，并将处理结果及时告知举报人。").literalModel
    "收到履职举报的机关须依法处理并及时告知举报人结果。"
    "限第53条第2款举报办理。" [.lawfulHandling, .timelyResultNotice]

@[legal_model] def followUpMap : LegalModel.EnumerationMapping followUp :=
  followUp.mapSingleExplicit
    "接到举报的机关应当依法作出处理，并将处理结果及时告知举报人" [.lawfulHandling, .timelyResultNotice]

@[norm_projection] def followUpProjection : LegalModel.EnumerationProjection followUp :=
  followUpMap.statement .duty "接到举报的机关"
    (decode := followUpMap.decodeExact
      "依法作出处理，并将处理结果及时告知举报人"
      "接到举报的机关应当依法作出处理，并将处理结果及时告知举报人")

@[legal_model] def privacy : LegalModel (List Filing) :=
  (filing.reading.source.atPosition 53 "3"
    "有关部门应当为投诉、举报人保密。").literalModel
    "有关部门须为投诉人及举报人保密。"
    "限第53条第3款保密义务。" [.complaint, .report]

@[legal_model] def privacyMap : LegalModel.EnumerationMapping privacy :=
  privacy.mapSingleExplicit
    "有关部门应当为投诉、举报人保密" [.complaint, .report]

@[norm_projection] def privacyProjection : LegalModel.EnumerationProjection privacy :=
  privacyMap.statement .duty "有关部门"
    (decode := privacyMap.decodeExact
      "为投诉、举报人保密"
      "有关部门应当为投诉、举报人保密")

@[legal_model, legal_non_action] inductive Responsible where
  | supervisor | direct
  deriving DecidableEq

@[legal_model] def inaction : LegalModel (List Responsible) :=
  (filing.reading.source.atPosition 72 "1"
    "市场监督管理部门对在履行广告监测职责中发现的违法广告行为或者对经投诉、举报的违法广告行为，不依法予以查处的，对负有责任的主管人员和直接责任人员，依法给予处分。").literalModel
    "市场监管部门未依法查处监测发现或被投诉、举报的违法广告，处分负有责任的主管人员和直接责任人员。"
    "限第72条第1款不查处责任。" [.supervisor, .direct]

@[legal_model] def inactionMap : LegalModel.EnumerationMapping inaction :=
  inaction.mapSingleExplicit
    "市场监督管理部门对在履行广告监测职责中发现的违法广告行为或者对经投诉、举报的违法广告行为，不依法予以查处的，对负有责任的主管人员和直接责任人员，依法给予处分" [.supervisor, .direct]

@[norm_projection] def inactionProjection : LegalModel.EnumerationProjection inaction :=
  inactionMap.statement .penalty "市场监督管理部门负有责任的主管人员和直接责任人员"
    (decode := inactionMap.decodeExact
      "依法给予处分"
      "市场监督管理部门对在履行广告监测职责中发现的违法广告行为或者对经投诉、举报的违法广告行为，不依法予以查处的，对负有责任的主管人员和直接责任人员，依法给予处分")
    (prerequisites := ["对在履行广告监测职责中发现的违法广告行为或者对经投诉、举报的违法广告行为，不依法予以查处"])

@[legal_model, legal_non_action] inductive Breach where
  | neglect | abuse | favoritism
  deriving DecidableEq

@[legal_model] def misconduct : LegalModel (List Breach) :=
  (filing.reading.source.atPosition 72 "2"
    "市场监督管理部门和负责广告管理相关工作的有关部门的工作人员玩忽职守、滥用职权、徇私舞弊的，依法给予处分。").literalModel
    "市场监管部门或负责广告管理的有关部门工作人员有列举行为的依法处分。"
    "限第72条第2款工作人员失职。" [.neglect, .abuse, .favoritism]

@[legal_model] def misconductMap : LegalModel.EnumerationMapping misconduct :=
  misconduct.mapSingleExplicit
    "市场监督管理部门和负责广告管理相关工作的有关部门的工作人员玩忽职守、滥用职权、徇私舞弊的，依法给予处分" [.neglect, .abuse, .favoritism]

@[norm_projection] def misconductProjection : LegalModel.EnumerationProjection misconduct :=
  misconductMap.statement .penalty "市场监督管理部门和负责广告管理相关工作的有关部门的工作人员"
    (decode := misconductMap.decodeExact
      "依法给予处分"
      "市场监督管理部门和负责广告管理相关工作的有关部门的工作人员玩忽职守、滥用职权、徇私舞弊的，依法给予处分")
    (prerequisites := ["玩忽职守、滥用职权、徇私舞弊"])
    (wrongActors := ["市场监督管理部门的工作人员"])

@[legal_model, legal_non_action] inductive Ground where
  | inaction | misconduct
  deriving DecidableEq

@[legal_model] def prosecution : LegalModel (List Ground) :=
  (filing.reading.source.atPosition 72 "3"
    "有前两款行为，构成犯罪的，依法追究刑事责任。").literalModel
    "前两款行为之一构成犯罪时依法追究刑事责任。"
    "限第72条第3款犯罪转致。" [.inaction, .misconduct]

@[legal_model] def prosecutionMap : LegalModel.EnumerationMapping prosecution :=
  prosecution.mapSingleExplicit
    "有前两款行为，构成犯罪的，依法追究刑事责任" [.inaction, .misconduct]

@[norm_projection] def prosecutionProjection : LegalModel.EnumerationProjection prosecution :=
  prosecutionMap.statement .penalty "有前两款行为的人员"
    (decode := prosecutionMap.decodeExact
      "依法追究刑事责任"
      "有前两款行为，构成犯罪的，依法追究刑事责任")
    (prerequisites := ["有前两款行为，构成犯罪"])
    (variants := [(fun _ => "依法给予处分", none)])

/-- 工作日按外部核定的序号输入。through 表示该工作日结束仍未完成。 -/
@[legal_model, legal_non_action] inductive Evidence where
  | done (day : Nat)
  | through (day : Nat)
  | unknown
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Clock where
  | expressOnly | parallelReceipt
  deriving DecidableEq

attribute [legal_auxiliary "记录已完成步骤的工作日序号，具体日期来自个案证据。"] Evidence.done
attribute [legal_auxiliary "记录截至某工作日结束仍未完成的观察时点，供判断是否届期。"] Evidence.through
attribute [legal_auxiliary "表示完成情况缺证，不能据此认定已逾期。"] Evidence.unknown
attribute [legal_auxiliary "选择只按明示起点计算的读法，用于对照第53条第一款的收件与起算措辞。"]
  Clock.expressOnly
attribute [legal_auxiliary "选择假设纯举报也从收件起算的读法，供解释比较，原文未列此选项。"]
  Clock.parallelReceipt

@[legal_model] def timely : LegalModel (Evidence → FactStatus) :=
  response.reading.source.literalModel
    "已在第七个工作日内完成为满足，逾期完成或截至第七个工作日结束仍未完成为不满足。"
    "只对已有起算点的一项办理记录判断，未到期且尚未完成仍待定。"
    (fun
      | .done d => .ofBool (decide (d ≤ 7))
      | .through d => if d < 7 then .undetermined else .negated
      | .unknown => .undetermined)
    (externalFacts := ["工作日历、起算日计入方式及完成证据由外部核定。"])

@[legal_model] def responseTime :
    LegalModel (Clock → Filing → (Step → Evidence) → Option FactStatus) :=
  response.reading.source.literalModel
    "明文口径只对投诉计算。并列口径假设纯举报也从收到该举报起算。两者均须处理并告知。"
    "已收到一件投诉或纯举报。无明示起点时不作期限判断，办理义务仍在。"
    (fun clock kind record =>
      match clock, kind with
      | .expressOnly, .report => none
      | _, _ => some (.all (response.expected.map fun s => timely.expected (record s))))
    (assumptions := ["并列口径是待复核解释，依据同句收件和告知对象并列，不补写原文。"])

theorem step_boundaries (d : Nat) :
    (timely.expected (.done d) = .established ↔ d ≤ 7) ∧
    (timely.expected (.done d) = .negated ↔ 7 < d) ∧
    (timely.expected (.through d) = .undetermined ↔ d < 7) ∧
    (timely.expected (.through d) = .negated ↔ 7 ≤ d) ∧
    timely.expected .unknown = .undetermined := by
  change (FactStatus.ofBool (decide (d ≤ 7)) = _ ↔ _) ∧
    (FactStatus.ofBool (decide (d ≤ 7)) = _ ↔ _) ∧
    ((if d < 7 then FactStatus.undetermined else .negated) = _ ↔ _) ∧
    ((if d < 7 then FactStatus.undetermined else .negated) = _ ↔ _) ∧ FactStatus.undetermined = .undetermined
  simp [FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]

theorem complaint_result (c : Clock) (r : Step → Evidence) :
    responseTime.expected c .complaint r =
      some ((timely.expected (r .handlingDate)).and (timely.expected (r .noticeDate))) := by
  cases c <;> change some (FactStatus.and _ (FactStatus.and _ .established)) = _
  all_goals rw [FactStatus.and_established]

theorem complaint_on_time (c : Clock) (r : Step → Evidence) :
    responseTime.expected c .complaint r = some .established ↔
      (∃ d ≤ 7, r .handlingDate = .done d) ∧ (∃ d ≤ 7, r .noticeDate = .done d) := by
  have h (e : Evidence) : timely.expected e = .established ↔ ∃ d ≤ 7, e = .done d := by
    cases e with
    | done d => simp [step_boundaries d]
    | through d =>
      change (if d < 7 then FactStatus.undetermined else .negated) = _ ↔ _
      split <;> simp
    | unknown => simp [show timely.expected .unknown = .undetermined from rfl]
  rw [complaint_result, Option.some.injEq, FactStatus.and_eq_established_iff, h, h]

theorem report_readings (r : Step → Evidence) :
    responseTime.expected .expressOnly .report r = none ∧
    responseTime.expected .parallelReceipt .report r =
      some ((timely.expected (r .handlingDate)).and (timely.expected (r .noticeDate))) :=
  ⟨rfl, complaint_result .parallelReceipt r⟩

/-- 核对第53条第二款的两个举报去向。履职违法与否不从本模型的期限结论自动推得。 -/
@[legal_model] def available : LegalModel (FactStatus → Recipient → FactStatus) :=
  ⟨recourse.reading, fun failure dest =>
    if dest ∈ recourse.expected then failure else .negated⟩

@[legal_model] def reviewCompliance : LegalModel ((ReviewStep → FactStatus) → FactStatus) :=
  ⟨followUp.reading, fun evidence => .all (followUp.expected.map evidence)⟩

theorem review_route (failure : FactStatus) (dest : Recipient) (e : ReviewStep → FactStatus) :
    available.expected failure dest = failure ∧
    reviewCompliance.expected e = (e .lawfulHandling).and (e .timelyResultNotice) := by
  constructor
  · cases dest <;> rfl
  · change FactStatus.and _ (FactStatus.and _ .established) = _
    rw [FactStatus.and_established]

theorem protection_and_channels (k : Filing) :
    k ∈ filing.expected ∧ k ∈ privacy.expected ∧
    contacts.expected = [.telephone, .mailbox, .email] := by
  cases k <;> decide

/-- 收件事实按投诉人或举报人分别核实。即使七日期限无明文起点，也要查保密。 -/
@[legal_model] def confidentialityBreach :
    LegalModel (Filing → FactStatus → FactStatus → FactStatus) :=
  privacy.reading.source.literalModel
    "有关部门对本案投诉人、举报人均须保密。身份成立且未履行保密义务时命中。"
    "不从收件日期、是否答复或是否查实广告违法推断保密情况。"
    (fun k person kept => if k ∈ privacy.expected then person.and kept.not else .negated)
    (externalFacts := ["该人是否具有所问身份及保密义务是否履行。"])

theorem confidentiality_result (k : Filing) (person kept : FactStatus) :
    confidentialityBreach.expected k person kept = person.and kept.not := by
  cases k <;> rfl

theorem missed_notice (c : Clock) (handled : Evidence) (d : Nat) (late : 7 < d) :
    responseTime.expected c .complaint
      (fun | .handlingDate => handled | .noticeDate => .done d) = some .negated := by
  rw [complaint_result]
  change some (FactStatus.and _ (timely.expected (.done d))) = _
  rw [(step_boundaries d).2.1.mpr late, FactStatus.and_negated]

example : confidentialityBreach.expected .report .established .negated = .established ∧
    confidentialityBreach.expected .report .established .undetermined = .undetermined ∧
    confidentialityBreach.expected .complaint .established .established = .negated := by decide

/-- 第72条第一款。线索来源可重叠，违法性、未依法查处和个人责任分别认定。 -/
@[legal_model] structure Investigation where
  unlawfulAd : FactStatus
  monitoringDiscovery : FactStatus
  received : Filing → FactStatus
  marketRegulatorFailed : FactStatus
  responsiblePerson : Responsible → FactStatus

@[legal_model] def omissionDiscipline : LegalModel (Investigation → FactStatus) :=
  inaction.reading.source.literalModel
    "市场监管部门对监测发现或经投诉、举报的违法广告不依法查处，追究两类责任人员的处分责任。"
    "仅针对该部门本案责任人员，投诉或举报本身不证明广告违法。"
    (fun x => .all [x.unlawfulAd,
      x.monitoringDiscovery.or (.any (filing.expected.map x.received)),
      x.marketRegulatorFailed, .any (inaction.expected.map x.responsiblePerson)])
    (supporting := [⟨filing.reading.source, .relatedProvision, "投诉与举报均为线索来源。"⟩])
    (externalFacts := ["监测发现、收件、违法性、是否依法查处、个人责任均须独立核实。"])

theorem omission_result (x : Investigation) :
    omissionDiscipline.expected x =
      x.unlawfulAd.and ((x.monitoringDiscovery.or
        ((x.received .complaint).or (x.received .report))).and
        (x.marketRegulatorFailed.and
          ((x.responsiblePerson .supervisor).or (x.responsiblePerson .direct)))) := by
  change FactStatus.all [x.unlawfulAd, x.monitoringDiscovery.or
    (.any [x.received .complaint, x.received .report]), x.marketRegulatorFailed,
    .any [x.responsiblePerson .supervisor, x.responsiblePerson .direct]] = _
  simp only [FactStatus.all, FactStatus.any, FactStatus.and_established, FactStatus.or_negated]

theorem omission_iff (x : Investigation) :
    omissionDiscipline.expected x = .established ↔
      x.unlawfulAd = .established ∧
      (x.monitoringDiscovery = .established ∨ x.received .complaint = .established ∨
        x.received .report = .established) ∧
      x.marketRegulatorFailed = .established ∧
      (x.responsiblePerson .supervisor = .established ∨
        x.responsiblePerson .direct = .established) := by
  simp only [omission_result, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 只有纯举报的情形也独立核对是否依法查处，不借用七日办理期限。 -/
theorem report_without_clock (r : Step → Evidence) (illegal failed : FactStatus) :
    responseTime.expected .expressOnly .report r = none ∧
    omissionDiscipline.expected ⟨illegal, .negated,
      (fun | .complaint => .negated | .report => .established), failed,
      (fun | .supervisor => .negated | .direct => .established)⟩ = illegal.and failed := by
  cases illegal <;> cases failed <;> exact ⟨rfl, rfl⟩

theorem no_source (illegal failed : FactStatus) (role : Responsible → FactStatus) :
    omissionDiscipline.expected ⟨illegal, .negated, fun _ => .negated, failed, role⟩ =
      .negated := by
  cases illegal <;> rfl

/-- 第二款两种工作人员资格可重合。其他部门须负责广告管理相关工作。 -/
@[legal_model] structure StaffCase where
  regulatorStaff : FactStatus
  relatedAdDepartmentStaff : FactStatus
  conduct : Breach → FactStatus

@[legal_model] def staffDiscipline : LegalModel (StaffCase → FactStatus) :=
  ⟨misconduct.reading, fun x =>
    (x.regulatorStaff.or x.relatedAdDepartmentStaff).and
      (.any (misconduct.expected.map x.conduct))⟩

theorem staff_result (x : StaffCase) :
    staffDiscipline.expected x =
      (x.regulatorStaff.or x.relatedAdDepartmentStaff).and
        ((x.conduct .neglect).or ((x.conduct .abuse).or (x.conduct .favoritism))) := by
  change FactStatus.and _ (.any [x.conduct .neglect, x.conduct .abuse,
    x.conduct .favoritism]) = _
  simp only [FactStatus.any, FactStatus.or_negated]

theorem staff_iff (x : StaffCase) :
    staffDiscipline.expected x = .established ↔
      (x.regulatorStaff = .established ∨ x.relatedAdDepartmentStaff = .established) ∧
      (x.conduct .neglect = .established ∨ x.conduct .abuse = .established ∨
        x.conduct .favoritism = .established) := by
  simp only [staff_result, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

@[legal_model] def criminal :
    LegalModel (Investigation → StaffCase → (Ground → FactStatus) → FactStatus) :=
  prosecution.reading.source.literalModel
    "逐款核对该人行为及对应犯罪成立事实，任一款同时满足时依法追究刑事责任。"
    "不以已作出处分为条件，不在不同事实间拼接犯罪成立结论。"
    (fun x y crime => .any (prosecution.expected.map fun g =>
      (match g with
        | .inaction => omissionDiscipline.expected x
        | .misconduct => staffDiscipline.expected y).and (crime g)))
    (supporting := [⟨inaction.reading.source, .relatedProvision, "第一款行为。"⟩,
      ⟨misconduct.reading.source, .relatedProvision, "第二款行为。"⟩])
    (externalFacts := ["是否构成犯罪由外部依法认定。"])

theorem criminal_result (x : Investigation) (y : StaffCase) (crime : Ground → FactStatus) :
    criminal.expected x y crime =
      ((omissionDiscipline.expected x).and (crime .inaction)).or
      ((staffDiscipline.expected y).and (crime .misconduct)) := by
  change FactStatus.or _ (FactStatus.or _ .negated) = _
  rw [FactStatus.or_negated]

theorem criminal_iff (x : Investigation) (y : StaffCase) (crime : Ground → FactStatus) :
    criminal.expected x y crime = .established ↔
      (omissionDiscipline.expected x = .established ∧ crime .inaction = .established) ∨
      (staffDiscipline.expected y = .established ∧ crime .misconduct = .established) := by
  rw [criminal_result, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff]

theorem unmatched_crime (x : Investigation) (y : StaffCase)
    (h : staffDiscipline.expected y = .negated) (other : FactStatus) :
    criminal.expected x y (fun | .inaction => .negated | .misconduct => other) = .negated := by
  rw [criminal_result, h, FactStatus.and_negated, FactStatus.negated_and]
  rfl

example : responseTime.expected .expressOnly .complaint (fun _ => .done 7) =
    some .established := by decide

example : responseTime.expected .expressOnly .complaint
    (fun | .handlingDate => .done 7 | .noticeDate => .done 8) = some .negated := by decide

example :
    let r : Step → Evidence := fun | .handlingDate => .done 7 | .noticeDate => .done 8
    responseTime.expected .expressOnly .report r = none ∧
    responseTime.expected .parallelReceipt .report r = some .negated ∧
    responseTime.expected .parallelReceipt .report (fun _ => .unknown) =
      some .undetermined := by decide

example : responseTime.expected .parallelReceipt .report
    (fun | .handlingDate => .through 7 | .noticeDate => .unknown) = some .negated := by decide

example : responseTime.expected .parallelReceipt .report
    (fun | .handlingDate => .done 5 | .noticeDate => .through 6) = some .undetermined := by decide

example : reviewCompliance.expected
    (fun | .lawfulHandling => .established | .timelyResultNotice => .undetermined) =
    .undetermined := by decide

example :
    let x : Investigation := ⟨.established, .negated,
      (fun | .complaint => .negated | .report => .established), .established,
      (fun | .supervisor => .negated | .direct => .established)⟩
    omissionDiscipline.expected x = .established ∧
    omissionDiscipline.expected { x with unlawfulAd := .undetermined } = .undetermined ∧
    omissionDiscipline.expected { x with marketRegulatorFailed := .negated } = .negated ∧
    omissionDiscipline.expected { x with responsiblePerson := fun _ => .undetermined } =
      .undetermined := by decide

example :
    let x : Investigation := ⟨.established, .established, fun _ => .negated,
      .established, fun | .supervisor => .established | .direct => .undetermined⟩
    let y : StaffCase := ⟨.established, .negated, fun _ => .negated⟩
    omissionDiscipline.expected x = .established ∧
    criminal.expected x y (fun | .inaction => .undetermined | .misconduct => .established) =
      .undetermined ∧
    criminal.expected x y (fun | .inaction => .established | .misconduct => .negated) =
      .established := by decide

example :
    let x : Investigation := ⟨.negated, .negated, fun _ => .negated,
      .negated, fun _ => .negated⟩
    let y : StaffCase := ⟨.negated, .established,
      fun | .abuse => .established | _ => .undetermined⟩
    omissionDiscipline.expected x = .negated ∧ staffDiscipline.expected y = .established ∧
    criminal.expected x y (fun | .misconduct => .established | _ => .negated) =
      .established := by decide

end CnLaw.Semantics.Economic.Advertising.ComplaintHandling
