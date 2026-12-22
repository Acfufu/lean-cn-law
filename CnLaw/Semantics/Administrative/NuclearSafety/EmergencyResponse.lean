import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国核安全法》核事故应急分工
2017-09-01 通过，2018-01-01 施行。第56条第1款、第58条第2款、第59条第3款、
第60条第1款、第61条第2、3款和第62条。
https://www.mee.gov.cn/ywgz/fgbz/fl/202110/t20211028_958223.shtml

先核营运单位准备、报告与支援，再区分信息发布和两类调查，最后核运输应急。
每次固定同一事项及主体。同一事实缺证或证据冲突未解记未定。只核所列条件。
-/
namespace CnLaw.Semantics.NuclearSafety.EmergencyResponse
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

@[legal_auxiliary "通用三值适用域保护，范围未确认时不评价范围内的结果。"]
def inScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 三项均按应急预案核实，培训和演练分别检查。 -/
@[legal_model] def readiness :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 56 "1"
        "核设施营运单位应当按照应急预案，配备应急设备，开展应急工作人员培训和演练，做好应急准备。"
     methods := [.literal]
     conclusion := "设备、应急工作人员培训和演练须同时具备，单有设备不能替代人员准备。"
     scopeNote := "只查这三项，不认定整体应急能力。"
     externalFacts := ["营运单位身份、按预案配备设备、培训、演练。"] },
   fun operator equipment training drill => inScope operator (equipment.and (training.and drill))⟩

theorem nuclear_readiness_components (o e t d : FactStatus) :
    readiness.expected o e t d =
      if o ≠ .established then .undetermined
      else if e = .negated ∨ t = .negated ∨ d = .negated then .negated
      else if e = .established ∧ t = .established ∧ d = .established then .established
      else .undetermined := by
  cases o <;> cases e <;> cases t <;> cases d <;> rfl

/-- 核工业主管部门、核安全监督管理部门、省级政府指定部门，按各条职能核定。 -/
@[legal_model, legal_non_action] inductive Department where
  | industry | regulator | designated
  deriving DecidableEq, Repr

@[legal_model] def recipients : LegalModel (List Department) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 58 "2"
        "国务院核工业主管部门、核安全监督管理部门和省、自治区、直辖市人民政府指定的部门"
     methods := [.literal]
     conclusion := "和字连接三类报告对象，逐一核实。"
     scopeNote := "只列接报职能，不由接报推定发布权。" },
   [.industry, .regulator, .designated]⟩

@[legal_model] def recipientTerms : LegalModel.EnumerationMapping recipients :=
  { entries := [("国务院核工业主管部门", [.industry]), ("核安全监督管理部门", [.regulator]),
      ("省、自治区、直辖市人民政府指定的部门", [.designated])] }

/-- 依次返回立即报告义务、场外建议义务、是否已向全部对象立即报告。
第三项只在本次事故已确认时评价。 -/
@[legal_model] def notification :
    LegalModel (FactStatus → FactStatus → FactStatus → (Department → FactStatus) →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 58 "2"
        "发生核事故时，核设施营运单位应当按照应急预案的要求开展应急响应，减轻事故后果，并立即向国务院核工业主管部门、核安全监督管理部门和省、自治区、直辖市人民政府指定的部门报告核设施状况，根据需要提出场外应急响应行动建议。"
     methods := [.literal]
     conclusion := "事故触发立即报告，只有场外应急响应行动建议另看需要。"
     scopeNote := "不按小时推定立即，不评价减轻后果的成效或建议是否采纳。"
     externalFacts := ["营运单位身份、核事故发生、建议需要、是否立即向各对象报告核设施状况。"] },
   fun operator accident need sent =>
     let duty := inScope operator accident
     (duty, inScope operator (accident.and need), inScope duty (FactStatus.all (recipients.expected.map sent)))⟩

theorem nuclear_advice_trigger (o a n : FactStatus) (sent : Department → FactStatus) :
    let r := notification.expected o a n sent
    (r.1, r.2.1) =
      if o ≠ .established then (.undetermined, .undetermined)
      else (a, if a = .negated ∨ n = .negated then .negated
               else if a = .established then n else .undetermined) := by
  cases o <;> cases a <;> cases n <;> rfl

theorem nuclear_immediate_reports (sent : Department → FactStatus) (n : FactStatus) :
    (notification.expected .established .established n sent).2.2 =
      if sent .industry = .negated ∨ sent .regulator = .negated ∨ sent .designated = .negated
      then .negated
      else if sent .industry = .established ∧ sent .regulator = .established ∧
        sent .designated = .established then .established else .undetermined := by
  change ((sent .industry).and ((sent .regulator).and ((sent .designated).and .established))) = _
  cases sent .industry <;> cases sent .regulator <;> cases sent .designated <;> rfl

theorem nuclear_report_scope (o a n : FactStatus) (sent : Department → FactStatus)
    (h : o ≠ .established ∨ a ≠ .established) :
    (notification.expected o a n sent).2.2 = .undetermined := by
  cases o <;> cases a <;> first | rfl | exact absurd h (by decide)

/-- 救援工作要求与实际支援分开，输出本次具体支援要求是否适用及是否应做未做。 -/
@[legal_model] def rescueSupport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 59 "3"
        "核设施营运单位应当按照核事故应急救援工作的要求，实施应急响应支援。"
     methods := [.literal]
     conclusion := "按救援工作要求核对具体支援，实施后仍可确认该要求适用。"
     scopeNote := "不以场外建议或已经报告为支援前提，不要求另有书面指令。"
     externalFacts := ["营运单位身份、救援工作是否要求该项支援、是否已按要求实施。"] },
   fun operator required performed =>
     (inScope operator required, inScope operator (required.and performed.not))⟩

theorem nuclear_support_outstanding (o r p : FactStatus) :
    rescueSupport.expected o r p =
      if o ≠ .established then (.undetermined, .undetermined)
      else (r, if r = .negated ∨ p = .established then .negated
               else if r = .established ∧ p = .negated then .established else .undetermined) := by
  cases o <;> cases r <;> cases p <;> rfl

/-- 无需提出场外建议，仍可能需要支援。 -/
theorem nuclear_support_without_advice (sent : Department → FactStatus) :
    (notification.expected .established .established .negated sent).2.1 = .negated ∧
    rescueSupport.expected .established .established .negated = (.established, .established) :=
  ⟨rfl, rfl⟩

@[legal_model] def publishers : LegalModel (List Department) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 60 "1"
        "国务院核工业主管部门或者省、自治区、直辖市人民政府指定的部门"
     methods := [.literal]
     conclusion := "两类发布主体择一即可匹配。"
     scopeNote := "仅核核事故应急信息发布主体。" },
   [.industry, .designated]⟩

@[legal_model] def publisherTerms : LegalModel.EnumerationMapping publishers :=
  { entries := [("国务院核工业主管部门", [.industry]),
      ("省、自治区、直辖市人民政府指定的部门", [.designated])] }

@[legal_auxiliary "对任意列表逐项取三值析取，仅汇总各项输入。"]
def anyMatch {α : Type} (xs : List α) (f : α → FactStatus) : FactStatus :=
  (xs.map f).foldr FactStatus.or .negated

@[legal_model] def publication : LegalModel ((Department → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 60 "1"
        "国务院核工业主管部门或者省、自治区、直辖市人民政府指定的部门负责发布核事故应急信息。"
     methods := [.literal]
     conclusion := "按同一候选主体具有的职能判断是否列名，单有监管职能不足。"
     scopeNote := "否定只表示未匹配本款列名，不推断发布违法。"
     externalFacts := ["候选主体各职能及指定关系。"] },
   anyMatch publishers.expected⟩

theorem nuclear_publisher_match (f : Department → FactStatus) :
    publication.expected f =
      if f .industry = .established ∨ f .designated = .established then .established
      else if f .industry = .negated ∧ f .designated = .negated then .negated
      else .undetermined := by
  change (f .industry).or ((f .designated).or .negated) = _
  cases f .industry <;> cases f .designated <;> rfl

theorem nuclear_report_not_publication :
    Department.regulator ∈ recipients.expected ∧ Department.regulator ∉ publishers.expected ∧
    publication.expected (fun d => if d = .regulator then .established else .negated) = .negated := by
  decide

/-- 国务院本身、获其授权的部门、经其指定的机构。后两者须按调查事项分别核定。 -/
@[legal_model, legal_non_action] inductive Investigator where
  | council | authorized | designated
  deriving DecidableEq, Repr

@[legal_model] def accidentBodies : LegalModel (List Investigator) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 61 "2"
        "国务院或者其授权的部门"
     methods := [.literal]
     conclusion := "调查处理核事故本身，除国务院本身外还列明其授权的部门。"
     scopeNote := "只核该事项的调查处理主体。" },
   [.council, .authorized]⟩

@[legal_model] def accidentTerms : LegalModel.EnumerationMapping accidentBodies :=
  { entries := [("国务院", [.council]), ("其授权的部门", [.authorized])] }

@[legal_model, legal_organization_use] def accidentRefs : OrganizationReferences accidentTerms :=
  ⟨fun i => if i = .council then some (.organization stateCouncilOrgId) else none⟩

@[legal_model] def accidentInquiry : LegalModel ((Investigator → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 61 "2"
        "核事故的调查处理，由国务院或者其授权的部门负责实施。"
     methods := [.literal]
     conclusion := "任一列名身份成立即可匹配核事故本身的调查处理主体。"
     scopeNote := "仅核本款身份，不裁断调查效力。"
     externalFacts := ["同一主体的国务院身份、就对应事项的授权或指定。"] },
   anyMatch accidentBodies.expected⟩

theorem nuclear_accident_investigator (f : Investigator → FactStatus) :
    accidentInquiry.expected f =
      if f .council = .established ∨ f .authorized = .established then .established
      else if f .council = .negated ∧ f .authorized = .negated then .negated
      else .undetermined := by
  change (f .council).or ((f .authorized).or .negated) = _
  cases f .council <;> cases f .authorized <;> rfl

@[legal_model] def offsiteBodies : LegalModel (List Investigator) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 61 "3"
        "国务院或者其指定的机构"
     methods := [.literal]
     conclusion := "调查处理核事故场外应急行动，除国务院本身外还列明其指定的机构。"
     scopeNote := "只核该事项的调查处理主体。" },
   [.council, .designated]⟩

@[legal_model] def offsiteTerms : LegalModel.EnumerationMapping offsiteBodies :=
  { entries := [("国务院", [.council]), ("其指定的机构", [.designated])] }

@[legal_model, legal_organization_use] def offsiteRefs : OrganizationReferences offsiteTerms :=
  ⟨fun i => if i = .council then some (.organization stateCouncilOrgId) else none⟩

@[legal_model] def offsiteInquiry : LegalModel ((Investigator → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 61 "3"
        "核事故场外应急行动的调查处理，由国务院或者其指定的机构负责实施。"
     methods := [.literal]
     conclusion := "任一列名身份成立即可匹配核事故场外应急行动的调查处理主体。"
     scopeNote := "仅核本款身份，不裁断调查效力。"
     externalFacts := ["同一主体的国务院身份、就对应事项的授权或指定。"] },
   anyMatch offsiteBodies.expected⟩

theorem nuclear_offsite_investigator (f : Investigator → FactStatus) :
    offsiteInquiry.expected f =
      if f .council = .established ∨ f .designated = .established then .established
      else if f .council = .negated ∧ f .designated = .negated then .negated
      else .undetermined := by
  change (f .council).or ((f .designated).or .negated) = _
  cases f .council <;> cases f .designated <;> rfl

/-- 对国务院以外的同一候选者，授权与指定可以独立变化，任一待核不污染另一项。 -/
theorem nuclear_inquiry_separation (f : Investigator → FactStatus) (h : f .council = .negated) :
    (accidentInquiry.expected f, offsiteInquiry.expected f) = (f .authorized, f .designated) := by
  rw [nuclear_accident_investigator, nuclear_offsite_investigator, h]
  cases f .authorized <;> cases f .designated <;> rfl

/-- 第62条逐一核对每个途经省级区域，兼运时两类对象都要查。 -/
@[legal_model, legal_non_action] inductive Cargo where
  | material | waste
  deriving DecidableEq, Repr

@[legal_model] def cargoKinds : LegalModel (List Cargo) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 62 "1"
        "核材料、放射性废物"
     methods := [.literal]
     conclusion := "核材料运输和放射性废物运输各自进入核对范围。"
     scopeNote := "仅核运输应急，不重做物质分类。" },
   [.material, .waste]⟩

@[legal_model] def cargoTerms : LegalModel.EnumerationMapping cargoKinds :=
  { entries := [("核材料", [.material]), ("放射性废物", [.waste])] }

/-- 场外核事故应急预案与辐射应急预案。 -/
@[legal_model, legal_non_action] inductive Plan where
  | offsite | radiation
  deriving DecidableEq, Repr

@[legal_model] def plans : LegalModel (List Plan) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 62 "1"
        "场外核事故应急预案或者辐射应急预案"
     methods := [.literal]
     conclusion := "两类预案任一纳入即可，同时纳入也满足。"
     scopeNote := "不以另一地区的预案替代本地预案。" },
   [.offsite, .radiation]⟩

@[legal_model] def planTerms : LegalModel.EnumerationMapping plans :=
  { entries := [("场外核事故应急预案", [.offsite]), ("辐射应急预案", [.radiation])] }

/-- 每次核一个运输对象和一个省级区域，返回纳入义务及其履行。 -/
@[legal_model] def routePlan :
    LegalModel ((Cargo → FactStatus) → FactStatus → (Plan → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 62 "1"
        "核材料、放射性废物运输的应急应当纳入所经省、自治区、直辖市场外核事故应急预案或者辐射应急预案。"
     methods := [.literal]
     conclusion := "所列运输经本地即须纳入本地预案，不以实际发生事故为条件。"
     scopeNote := "逐地核对，未确认适用时不评价履行。"
     externalFacts := ["所查运输对象的物质类别、所经区域、本地两类预案的覆盖情况。"] },
   fun cargo traversed covered =>
     let duty := (anyMatch cargoKinds.expected cargo).and traversed
     (duty, inScope duty (anyMatch plans.expected covered))⟩

theorem nuclear_route_obligation (c : Cargo → FactStatus) (t : FactStatus) (p : Plan → FactStatus) :
    (routePlan.expected c t p).1 =
      if t = .negated ∨ (c .material = .negated ∧ c .waste = .negated) then .negated
      else if t = .established ∧ (c .material = .established ∨ c .waste = .established)
        then .established else .undetermined := by
  change ((c .material).or ((c .waste).or .negated)).and t = _
  cases c .material <;> cases c .waste <;> cases t <;> rfl

theorem nuclear_route_coverage (c : Cargo → FactStatus) (t : FactStatus) (p : Plan → FactStatus) :
    (routePlan.expected c t p).2 =
      if (routePlan.expected c t p).1 ≠ .established then .undetermined
      else if p .offsite = .established ∨ p .radiation = .established then .established
      else if p .offsite = .negated ∧ p .radiation = .negated then .negated
      else .undetermined := by
  change inScope (routePlan.expected c t p).1 ((p .offsite).or ((p .radiation).or .negated)) = _
  cases (routePlan.expected c t p).1 <;> cases p .offsite <;> cases p .radiation <;> rfl

/-- 同一运输对象，核候选省级政府的辖区内是否发生核事故，避免把发生地和事故拆成矛盾输入。 -/
@[legal_model] def transportResponse :
    LegalModel ((Cargo → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 62 "1"
        "核材料、放射性废物运输的应急应当纳入所经省、自治区、直辖市场外核事故应急预案或者辐射应急预案。发生核事故时，由事故发生地省、自治区、直辖市人民政府负责应急响应。"
     methods := [.literal]
     conclusion := "对本条运输中的核事故，响应责任按事故发生地确定，途经本身不足。"
     scopeNote := "只核该省级政府在本句的响应责任，不排除其他协助职责。"
     externalFacts := ["运输对象类别、候选者为省、自治区、直辖市人民政府、该运输是否在其辖区发生核事故。"] },
   fun cargo provincial localAccident =>
     inScope provincial ((anyMatch cargoKinds.expected cargo).and localAccident)⟩

/-- 两句适用同一运输范围，但以辖区内发生事故代替途经作为响应的地域和事件条件。 -/
theorem nuclear_transport_site (c : Cargo → FactStatus) (g l : FactStatus) :
    transportResponse.expected c g l =
      if g ≠ .established then .undetermined
      else if l = .negated ∨ (c .material = .negated ∧ c .waste = .negated) then .negated
      else if l = .established ∧ (c .material = .established ∨ c .waste = .established)
        then .established else .undetermined := by
  rw [← nuclear_route_obligation c l (fun _ => .undetermined)]
  cases g <;> rfl

theorem nuclear_transit_elsewhere (p : Plan → FactStatus) :
    let c := fun k : Cargo => if k = .waste then FactStatus.established else .negated
    (routePlan.expected c .established p).1 = .established ∧
    transportResponse.expected c .established .negated = .negated :=
  ⟨rfl, rfl⟩

-- 只有国务院本身指向该具名机关，授权或指定不会改变受托者身份。
example (i : Investigator) :
    let ref : Option OrgRef := match i with
      | .council => some (.organization stateCouncilOrgId)
      | .authorized | .designated => none
    (accidentRefs.referent i, offsiteRefs.referent i) = (ref, ref) := by
  cases i <;> rfl

-- 依次锁定主引条款和全部辅引位置。
example :
    [readiness.reading,
     recipients.reading,
     notification.reading,
     rescueSupport.reading,
     publishers.reading,
     publication.reading,
     accidentBodies.reading,
     accidentInquiry.reading,
     offsiteBodies.reading,
     offsiteInquiry.reading,
     cargoKinds.reading,
     plans.reading,
     routePlan.reading,
     transportResponse.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [((56, "1"), []),
     ((58, "2"), []),
     ((58, "2"), []),
     ((59, "3"), []),
     ((60, "1"), []),
     ((60, "1"), []),
     ((61, "2"), []),
     ((61, "2"), []),
     ((61, "3"), []),
     ((61, "3"), []),
     ((62, "1"), []),
     ((62, "1"), []),
     ((62, "1"), []),
     ((62, "1"), [])] := by rfl

end CnLaw.Semantics.NuclearSafety.EmergencyResponse
