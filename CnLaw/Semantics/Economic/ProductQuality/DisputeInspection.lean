import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国产品质量法》民事纠纷处理与委托检验
2018-12-29 第三次修正版，第19、47、48条各一款。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_cc0398e33f8d4e4fb591940fde346cea.html
-/

namespace CnLaw.Semantics.Economic.ProductQuality.DisputeInspection
open CnLaw CnLaw.Organization
open FactStatus

@[legal_source] def art19 : LawSource.SourceText :=
  .inEdition ⟨"cn_05_013", "2018-12-29"⟩ (.ordinary 19) "1"
    "产品质量检验机构必须具备相应的检测条件和能力，经省级以上人民政府市场监督管理部门或者其授权的部门考核合格后，方可承担产品质量检验工作。法律、行政法规对产品质量检验机构另有规定的，依照有关法律、行政法规的规定执行。"

@[legal_source] def art47 : LawSource.SourceText :=
  .inEdition ⟨"cn_05_013", "2018-12-29"⟩ (.ordinary 47) "1"
    "因产品质量发生民事纠纷时，当事人可以通过协商或者调解解决。当事人不愿通过协商、调解解决或者协商、调解不成的，可以根据当事人各方的协议向仲裁机构申请仲裁；当事人各方没有达成仲裁协议或者仲裁协议无效的，可以直接向人民法院起诉。"

@[legal_source] def art48 : LawSource.SourceText :=
  .inEdition ⟨"cn_05_013", "2018-12-29"⟩ (.ordinary 48) "1"
    "仲裁机构或者人民法院可以委托本法第十九条规定的产品质量检验机构，对有关产品质量进行检验。"

/-- 第47条的程序选项，按当事人拟采用的途径查询。 -/
@[legal_model, legal_non_action] inductive Route where
  | negotiation | mediation | arbitration | directSuit
  deriving DecidableEq, Repr

@[legal_model] structure Dispute where
  civilQualityDispute : FactStatus
  unwilling : FactStatus
  failed : FactStatus
  agreementReached : FactStatus
  validIfReached : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def available : LegalModel (Dispute → Route → FactStatus) :=
  .literal art47 "协商、调解可选。申请仲裁须有有效协议且不愿或未能协商调解。无协议或协议无效可直接起诉。"
    "按当事人各方就本争议的协议判断。直接起诉按分号后独立条件理解，不推定已受理。"
    fun d r =>
      let agreement := d.agreementReached.and d.validIfReached
      match r with
      | .negotiation | .mediation => d.civilQualityDispute
      | .arbitration => d.civilQualityDispute.and ((d.unwilling.or d.failed).and agreement)
      | .directSuit => d.civilQualityDispute.and agreement.not

theorem voluntary_options (d : Dispute) :
    available.expected d .negotiation = d.civilQualityDispute ∧
    available.expected d .mediation = d.civilQualityDispute := by
  exact ⟨rfl, rfl⟩

theorem arbitration_tests (d : Dispute) :
    (available.expected d .arbitration = .established ↔
      d.civilQualityDispute = .established ∧
      (d.unwilling = .established ∨ d.failed = .established) ∧
      d.agreementReached = .established ∧ d.validIfReached = .established) ∧
    (available.expected d .arbitration = .negated ↔
      d.civilQualityDispute = .negated ∨
      (d.unwilling = .negated ∧ d.failed = .negated) ∨
      d.agreementReached = .negated ∨ d.validIfReached = .negated) := by
  simp [available, LegalModel.literal, and_eq_established_iff, or_eq_established_iff,
    and_eq_negated_iff, or_eq_negated_iff]

theorem suit_tests (d : Dispute) :
    (available.expected d .directSuit = .established ↔
      d.civilQualityDispute = .established ∧
        (d.agreementReached = .negated ∨ d.validIfReached = .negated)) ∧
    (available.expected d .directSuit = .negated ↔
      d.civilQualityDispute = .negated ∨
        (d.agreementReached = .established ∧ d.validIfReached = .established)) := by
  simp [available, LegalModel.literal, not_eq_established_iff, not_eq_negated_iff,
    and_eq_established_iff, and_eq_negated_iff]

theorem exclusive_forums (d : Dispute) :
    ¬ (available.expected d .arbitration = .established ∧
       available.expected d .directSuit = .established) := by
  rw [(arbitration_tests d).1, (suit_tests d).1]
  rintro ⟨⟨_, _, h, v⟩, _, a | b⟩
  · simp [h] at a
  · simp [v] at b

/-- 同一候选产品质量检验机构。两条考核路径均指承接前已有相应合格结果。 -/
@[legal_model] structure Lab where
  conditions : FactStatus
  capacity : FactStatus
  passedProvincialOrHigherRegulator : FactStatus
  passedItsDelegate : FactStatus
  specialLawOrRegulation : FactStatus
  specialRequirementsMet : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def eligible : LegalModel (Lab → FactStatus) :=
  .literal art19 "一般须有检测条件、能力并已通过有权部门考核。另有规定时依法律、行政法规执行。"
    "按本项检验判断。特别规范的适用及依其审查的结果外给，适用性未核暂缓判断。"
    fun l =>
      match l.specialLawOrRegulation with
      | .established => l.specialRequirementsMet
      | .undetermined => .undetermined
      | .negated => (l.conditions.and l.capacity).and
          (l.passedProvincialOrHigherRegulator.or l.passedItsDelegate)

theorem ordinary_tests (l : Lab) (h : l.specialLawOrRegulation = .negated) :
    (eligible.expected l = .established ↔
      (l.conditions = .established ∧ l.capacity = .established) ∧
      (l.passedProvincialOrHigherRegulator = .established ∨ l.passedItsDelegate = .established)) ∧
    (eligible.expected l = .negated ↔
      (l.conditions = .negated ∨ l.capacity = .negated) ∨
      (l.passedProvincialOrHigherRegulator = .negated ∧ l.passedItsDelegate = .negated)) := by
  simp [eligible, LegalModel.literal, h, and_eq_established_iff, or_eq_established_iff,
    and_eq_negated_iff, or_eq_negated_iff]

theorem special_priority (l : Lab) :
    eligible.expected {l with specialLawOrRegulation := .established} = l.specialRequirementsMet ∧
    eligible.expected {l with specialLawOrRegulation := .undetermined} = .undetermined :=
  ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Forum where
  | arbitralInstitution | peoplesCourt
  deriving DecidableEq, Repr

@[legal_model] def commission : LegalModel (Forum → FactStatus → Lab → FactStatus) :=
  .literal art48 "仲裁机构或人民法院可就有关产品质量委托第十九条规定的检验机构。"
    "对正在处理争议的机构，输入检验事项是否涉及有关产品质量。只核授权范围，保留是否委托的选择。"
    (fun _ related l => related.and (eligible.expected l))
    (supporting := [.related art19 "受托机构资格及特别规定。"])

@[legal_model] def inspectionPath : LegalModel (Dispute → Forum → FactStatus → Lab → FactStatus) :=
  .literal art48 "从当事人选择程序到相应机构可委托检验，逐段检查条件。"
    "前瞻核对同一纠纷的整条路径，假定所选机构将依法处理。申请、起诉本身不产生委托权。"
    (fun d f related l =>
      let r := match f with
        | .arbitralInstitution => Route.arbitration
        | .peoplesCourt => Route.directSuit
      (available.expected d r).and (commission.expected f related l))
    (supporting := [.related art47 "程序入口。", .related art19 "受托资格。"])

theorem commission_tests (f : Forum) (q : FactStatus) (l : Lab) :
    (commission.expected f q l = .established ↔
      q = .established ∧ eligible.expected l = .established) ∧
    (commission.expected f q l = .negated ↔
      q = .negated ∨ eligible.expected l = .negated) :=
  ⟨and_eq_established_iff _ _, and_eq_negated_iff _ _⟩

theorem path_tests (d : Dispute) (f : Forum) (q : FactStatus) (l : Lab) :
    let entry := available.expected d (if f = .peoplesCourt then .directSuit else .arbitration)
    (inspectionPath.expected d f q l = .established ↔
      entry = .established ∧ q = .established ∧ eligible.expected l = .established) ∧
    (inspectionPath.expected d f q l = .negated ↔
      entry = .negated ∨ q = .negated ∨ eligible.expected l = .negated) := by
  cases f <;> simp [inspectionPath, commission, LegalModel.literal,
    and_eq_established_iff, and_eq_negated_iff]

theorem delegate_and_agreement :
    let l : Lab := ⟨.established, .established, .negated, .established, .negated, .undetermined⟩
    let d : Dispute := ⟨.established, .negated, .established, .established, .established⟩
    inspectionPath.expected d .arbitralInstitution .established l = .established ∧
    inspectionPath.expected d .peoplesCourt .established l = .negated ∧
    inspectionPath.expected {d with validIfReached := .negated} .peoplesCourt .established l = .established ∧
    inspectionPath.expected {d with validIfReached := .undetermined} .peoplesCourt .established l = .undetermined ∧
    inspectionPath.expected d .arbitralInstitution .established
      {l with specialLawOrRegulation := .established, specialRequirementsMet := .negated} = .negated := by
  decide

theorem no_agreement_no_wait (u failed : FactStatus) :
    let d : Dispute := ⟨.established, u, failed, .negated, .undetermined⟩
    available.expected d .directSuit = .established ∧
    available.expected d .arbitration = .negated := by
  cases u <;> cases failed <;> decide

example :
    let l : Lab := ⟨.established, .established, .undetermined, .negated, .negated, .negated⟩
    commission.expected .peoplesCourt .established l = .undetermined ∧
    commission.expected .peoplesCourt .negated l = .negated ∧
    commission.expected .peoplesCourt .established {l with capacity := .negated} = .negated ∧
    commission.expected .peoplesCourt .established
      {l with passedProvincialOrHigherRegulator := .established} = .established := by decide

/-! 第19条同款的两个记录分开解码。第二句的机构是适用对象。 -/
@[legal_model, legal_non_action] inductive InspectionRule where
  | conditions | capacity | regulator | delegate | priorPass | specialPriority | commissionPower
  deriving DecidableEq, Repr

@[legal_model] def ordinaryScope : LegalModel (List InspectionRule) :=
  eligible.withExpected [.conditions, .capacity, .regulator, .delegate, .priorPass]
    "检测条件和能力并需，两类考核部门择一，合格在先。" "第19条第一句。"

@[legal_model] def ordinaryMap : LegalModel.EnumerationMapping ordinaryScope :=
  ordinaryScope.mapEntries [
    ("产品质量检验机构必须具备相应的检测条件和能力", [.conditions, .capacity]),
    ("经省级以上人民政府市场监督管理部门或者其授权的部门考核合格后", [.regulator, .delegate]),
    ("方可承担产品质量检验工作", [.priorPass])]

@[norm_projection] def ordinaryProjection : LegalModel.EnumerationProjection ordinaryScope :=
  ordinaryMap.statement .duty "产品质量检验机构"
    (decode := ordinaryMap.decodeParts "，" ["产品质量检验机构", "", ""])
    (paragraphRelations := [.duty, .exemption])
    (variants := [(fun _ => "必须具备相应的检测条件和能力，经省级以上人民政府市场监督管理部门考核合格后，方可承担产品质量检验工作", none)])

@[legal_model] def specialScope : LegalModel (List InspectionRule) :=
  eligible.withExpected [.specialPriority] "另有规定从其规定。" "第19条第二句。"

@[legal_model] def specialMap : LegalModel.EnumerationMapping specialScope :=
  specialScope.mapSingleExplicit "法律、行政法规对产品质量检验机构另有规定的，依照有关法律、行政法规的规定执行"
    [.specialPriority]

@[norm_projection] def specialProjection : LegalModel.EnumerationProjection specialScope :=
  specialMap.statement .exemption "产品质量检验机构"
    (prerequisites := ["法律、行政法规另有规定"])
    (paragraphRelations := [.duty, .exemption])

@[legal_model] def routes : LegalModel (List Route) :=
  available.withExpected [.negotiation, .mediation, .arbitration, .directSuit]
    "当事人可选择的纠纷解决途径。" "第47条按三个分句分别对应各自前提。"

@[legal_model] def routeMap : LegalModel.EnumerationMapping routes :=
  routes.mapEntries [
    ("因产品质量发生民事纠纷时，当事人可以通过协商或者调解解决", [.negotiation, .mediation]),
    ("当事人不愿通过协商、调解解决或者协商、调解不成的，可以根据当事人各方的协议向仲裁机构申请仲裁", [.arbitration]),
    ("当事人各方没有达成仲裁协议或者仲裁协议无效的，可以直接向人民法院起诉", [.directSuit])]

@[norm_projection] def routeProjection : LegalModel.EnumerationProjection routes :=
  routeMap.statement .procedure "当事人"
    (decode := fun text => do
      let [first, second, third] := text.splitOn "；" | none
      let a ← routeMap.decodeWrapped "因产品质量发生民事纠纷时，当事人可以" "" first
      let b ← routeMap.decodeExact "根据协议向仲裁机构申请仲裁"
        "当事人不愿通过协商、调解解决或者协商、调解不成的，可以根据当事人各方的协议向仲裁机构申请仲裁" second
      let c ← routeMap.decodeWrapped "当事人各方没有达成仲裁协议或者仲裁协议无效的，可以" "" third
      return a ++ b ++ c)
    (prerequisites := ["因产品质量发生民事纠纷", "不愿通过协商、调解解决或者协商、调解不成",
      "没有达成仲裁协议或者仲裁协议无效"])
    (variants := [(fun _ => "通过协商或者调解解决；向仲裁机构申请仲裁；直接向人民法院起诉", none)])

@[legal_model] def forums : LegalModel (List Forum) :=
  commission.withExpected [.arbitralInstitution, .peoplesCourt] "仲裁机构、人民法院可委托。" "第48条委托主体。"

@[legal_model] def forumMap : LegalModel.EnumerationMapping forums :=
  forums.mapAtoms [("仲裁机构", .arbitralInstitution), ("人民法院", .peoplesCourt)]

@[legal_model, legal_organization_use] def forumRefs : OrganizationReferences forumMap :=
  forumMap.orgRefs fun
    | .arbitralInstitution => none
    | .peoplesCourt => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtType)

@[legal_model] def powerScope : LegalModel (List InspectionRule) :=
  commission.withExpected [.commissionPower] "委托第十九条规定的机构检验有关产品质量。" "第48条授权全文。"

@[legal_model] def powerMap : LegalModel.EnumerationMapping powerScope :=
  powerScope.mapSingleExplicit "仲裁机构或者人民法院可以委托本法第十九条规定的产品质量检验机构，对有关产品质量进行检验"
    [.commissionPower]

@[norm_projection] def powerProjection : LegalModel.EnumerationProjection powerScope :=
  powerMap.statement .authority "仲裁机构或者人民法院"
    (decode := powerMap.decodeWrapped "仲裁机构或者人民法院可以")
    (wrongActors := ["当事人"])
    (variants := [(fun _ => "委托产品质量检验机构，对有关产品质量进行检验", none)])

end CnLaw.Semantics.Economic.ProductQuality.DisputeInspection
