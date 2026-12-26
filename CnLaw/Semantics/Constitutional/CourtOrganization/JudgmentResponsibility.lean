import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国人民法院组织法》第32至34条（cn_02_003）
2018-10-26 修订，2019-01-01 施行。核对同案裁判文书的签署与发布、法官责任、
法院内部监督及人民陪审员参审。已知审判组织和名册，不判断组成是否合法。
-/

namespace CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel

/- 错改的事项不在解码表中，variants 核对待定。原事项可识别而主体错配时核对明确不符。 -/
/-- 第32条核对的程序要素。 -/
@[legal_model, legal_non_action] inductive Element where
  | origin | signatures | issuer
  deriving DecidableEq, Repr

@[legal_model] def procedure : LegalModel (List Element) :=
  (SourceText.inEdition ⟨"cn_02_003", "2018-10-26"⟩ (.ordinary 32) "1"
    "合议庭或者法官独任审理案件形成的裁判文书，经合议庭组成人员或者独任法官签署，由人民法院发布。").literalModel
    "核对本案文书来源、相应审判组织成员在发布前的签署及法院发布三个环节。"
    "仅检查程序链证据，不推断裁判效力、送达或公开状态。"
    [.origin, .signatures, .issuer]
    (assumptions := ["按本案名册逐人核签，合议庭组成人员包括参审的人民陪审员。"])
    (externalFacts := ["审理方式及完整名册、文书来源、发布主体、逐人签署与发布的先后。"])

@[legal_model] def procedureTerms : EnumerationMapping procedure := procedure.mapEntries
  [("合议庭或者法官独任审理案件形成的裁判文书", [.origin]),
   ("经合议庭组成人员或者独任法官签署", [.signatures]), ("由人民法院发布", [.issuer])]

@[legal_model, legal_organization_use] def issuerRef : OrganizationReferences procedureTerms :=
  procedureTerms.orgRefs fun
    | .issuer => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtClass.expected)
    | _ => none

@[norm_projection] def procedureProjection : EnumerationProjection procedure where
  relation := .procedure
  actor := "合议庭组成人员或者独任法官"
  prerequisites := ["合议庭或者法官独任审理案件形成的裁判文书"]
  decode := fun text => do
    let source ← procedureTerms.decode "合议庭或者法官独任审理案件形成的裁判文书"
    let publisher := "由人民法院发布"
    guard (text == "签署裁判文书，" ++ publisher)
    let signed ← procedureTerms.decode "经合议庭组成人员或者独任法官签署"
    return source ++ signed ++ (← procedureTerms.decode publisher)
  wrongActors := ["审判长"]
  variants := [(fun _ => "发布裁判文书，由人民法院签署", none),
    (fun _ => "签署裁判文书，由审判长发布", none)]
  auditModelOmissions := true

/-- 每个值表示该成员在本次发布之前已经签署。合议庭按一名法官、其余法官、陪审员分组。 -/
@[legal_model, legal_non_action] inductive Signatures where
  | sole (judge : FactStatus)
  | panel (judge : FactStatus) (otherJudges assessors : List FactStatus)
  deriving DecidableEq, Repr

/-- 两种签署主体各取一份签齐的名册作对照，具体人数只用于例证。 -/
@[legal_model] def signedRosters : LegalModel (List Signatures) :=
  procedure.withExpected
    [.panel .established [] [.established, .established], .sole .established]
    "合议庭组成人员逐人签署，独任审理时由独任法官签署。"
    "以一法官两陪审员和独任法官为例，不限定合议庭人数或陪审员比例。"

@[legal_model] def signerTerms : EnumerationMapping signedRosters := signedRosters.mapEntries
  [("合议庭组成人员", [.panel .established [] [.established, .established]]),
   ("独任法官", [.sole .established])]

/-- 第32条程序链，缺一项即可否定整链，事实不齐时不默认合规。 -/
@[legal_model] def publication : LegalModel (Signatures → FactStatus → FactStatus → FactStatus) :=
  procedure.withExpected fun record origin court =>
    FactStatus.all (procedure.expected.map fun
      | .origin => origin
      | .signatures => match record with
        | .sole j => j
        | .panel j js lay => FactStatus.all (j :: (js ++ lay))
      | .issuer => court)

theorem sole_chain (j d c : FactStatus) :
    publication.expected (.sole j) d c = FactStatus.all [d, j, c] := by rfl

theorem panel_chain (j d c : FactStatus) (js lay : List FactStatus) :
    publication.expected (.panel j js lay) d c =
      FactStatus.all (d :: c :: j :: (js ++ lay)) := by
  change FactStatus.all [d, FactStatus.all (j :: (js ++ lay)), c] = _
  simp only [FactStatus.all]
  cases d <;> cases c <;> cases j <;> cases FactStatus.all (js ++ lay) <;> rfl

/-- 两类名册均已签齐时，文书来源和法院发布仍须分别核查。 -/
theorem signed_rosters_chain (d c : FactStatus) :
    signerTerms.decode "合议庭组成人员" =
      some [.panel .established [] [.established, .established]] ∧
    signerTerms.decode "独任法官" = some [.sole .established] ∧
    signedRosters.expected.map (fun r => publication.expected r d c) =
      [FactStatus.all [d, c], FactStatus.all [d, c]] := by
  cases d <;> cases c <;> decide

theorem panel_complete_iff (j d c : FactStatus) (js lay : List FactStatus) :
    publication.expected (.panel j js lay) d c = .established ↔
      d = .established ∧ c = .established ∧ j = .established ∧
      (∀ s ∈ js, s = .established) ∧ (∀ s ∈ lay, s = .established) := by
  rw [panel_chain, FactStatus.all_eq_established_iff]
  simp [or_imp, forall_and]

theorem panel_pending_iff (j d c : FactStatus) (js lay : List FactStatus) :
    publication.expected (.panel j js lay) d c = .undetermined ↔
      (∀ s ∈ d :: c :: j :: (js ++ lay), s ≠ .negated) ∧
      .undetermined ∈ d :: c :: j :: (js ++ lay) := by
  rw [panel_chain, FactStatus.all_eq_undetermined_iff]
  simp

/-- 第33条第1款和第34条分别核对本案已知角色，不从签名推断法官身份。 -/
@[legal_model, legal_non_action] inductive Seat where
  | panelJudge | soleJudge | panelAssessor
  deriving DecidableEq, Repr

@[legal_model] def responsible : LegalModel (List Seat) :=
  (SourceText.inEdition ⟨"cn_02_003", "2018-10-26"⟩ (.ordinary 33) "1"
    "合议庭审理案件，法官对案件的事实认定和法律适用负责；法官独任审理案件，独任法官对案件的事实认定和法律适用负责。").literalModel
    "事实认定与法律适用两方面的责任均落在相应审理方式下的法官。"
    "只列本款明定主体，不裁断其他人员是否另负责任或具体追责方式。"
    [.panelJudge, .soleJudge]

@[legal_model] def responsibilityTerms : EnumerationMapping responsible := responsible.mapEntries
  [("合议庭审理案件，法官对案件的事实认定和法律适用负责", [.panelJudge]),
   ("法官独任审理案件，独任法官对案件的事实认定和法律适用负责", [.soleJudge])]

@[norm_projection] def responsibilityProjection : EnumerationProjection responsible where
  relation := .duty
  actor := "法官（合议庭审理案件时）或独任法官"
  decode := fun text => do
    let panel ← responsibilityTerms.decode ("合议庭审理案件，法官" ++ text)
    let sole ← responsibilityTerms.decode ("法官独任审理案件，独任法官" ++ text)
    return panel ++ sole
  wrongActors := ["合议庭组成人员"]
  variants := [(fun _ => "对案件的事实认定负责", none),
    (fun _ => "对案件的法律适用负责", none)]
  auditModelOmissions := true

theorem named_judges_iff (s : Seat) :
    responsible.expected.contains s = true ↔ s = .panelJudge ∨ s = .soleJudge := by
  cases s <;> decide

/-- 第33条第2款三项义务各自的适用范围。 -/
@[legal_model, legal_non_action] inductive Duty where
  | internalOversight | timelyInquiry | lawfulHandling
  deriving DecidableEq, Repr

@[legal_model] def duties : LegalModel (List Duty) :=
  (SourceText.inEdition ⟨"cn_02_003", "2018-10-26"⟩ (.ordinary 33) "2"
    "人民法院应当加强内部监督，审判活动有违法情形的，应当及时调查核实，并根据违法情形依法处理。").literalModel
    "加强内部监督常在。审判活动有违法情形时，另须及时调查核实并根据违法情形依法处理。"
    "仅判断义务触发，违法认定、及时性及具体处理内容均须另核。"
    [.internalOversight, .timelyInquiry, .lawfulHandling]

@[legal_model] def dutyTerms : EnumerationMapping duties := duties.mapEntries
  [("人民法院应当加强内部监督", [.internalOversight]),
   ("审判活动有违法情形的，应当及时调查核实", [.timelyInquiry]),
   ("并根据违法情形依法处理", [.lawfulHandling])]

@[legal_model, legal_organization_use] def oversightRef : OrganizationReferences dutyTerms :=
  dutyTerms.orgRefs fun _ => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtClass.expected)

@[norm_projection] def oversightProjection : EnumerationProjection duties where
  relation := .duty
  actor := "人民法院"
  prerequisites := ["审判活动有违法情形"]
  decode := fun text => do
    let general := "加强内部监督"
    let inquiry := "审判活动有违法情形的，应当及时调查核实"
    let handling := "并根据违法情形依法处理"
    guard (text == general ++ "，" ++ inquiry ++ "，" ++ handling)
    let first ← dutyTerms.decode ("人民法院应当" ++ general)
    let second ← dutyTerms.decode inquiry
    return first ++ second ++ (← dutyTerms.decode handling)
  wrongActors := ["独任法官"]
  variants := [(fun _ => "加强内部监督，审判活动有违法情形的，应当调查核实，并根据违法情形依法处理", none)]
  auditModelOmissions := true

@[legal_model] def triggered : LegalModel (FactStatus → Duty → FactStatus) :=
  duties.withExpected fun violation duty =>
    if duties.expected.contains duty then
      match duty with
      | .internalOversight => .established
      | .timelyInquiry | .lawfulHandling => violation
    else .negated

theorem supervision_scope (v : FactStatus) (d : Duty) :
    triggered.expected v d = if d = .internalOversight then .established else v := by
  cases d <;> rfl

@[legal_model] def assessorSeat : LegalModel (List Seat) :=
  (SourceText.inEdition ⟨"cn_02_003", "2018-10-26"⟩ (.ordinary 34) "1"
    "人民陪审员依照法律规定参加合议庭审理案件。").literalModel
    "人民陪审员的参审途径是依法参加合议庭。"
    "不推出每案都须有陪审员，不在此判断具体选任和案件范围。"
    [.panelAssessor]

@[legal_model] def assessorTerms := assessorSeat.mapSingleExplicit
  "人民陪审员依照法律规定参加合议庭审理案件" [.panelAssessor]

@[norm_projection] def assessorProjection : EnumerationProjection assessorSeat where
  relation := .right
  actor := "人民陪审员"
  decode := fun text => assessorTerms.decode ("人民陪审员" ++ text)
  wrongActors := ["法官"]
  variants := [(fun _ => "参加合议庭审理案件", none),
    (fun _ => "依照法律规定独任审理案件", none)]
  auditModelOmissions := true

@[legal_model] def participation : LegalModel (Seat → FactStatus → FactStatus) :=
  assessorSeat.withExpected fun s lawful =>
    (FactStatus.ofBool (assessorSeat.expected.contains s)).and lawful

theorem participation_scope (s : Seat) (lawful : FactStatus) :
    participation.expected s lawful = if s = .panelAssessor then lawful else .negated := by
  cases s <;> cases lawful <;> rfl

/-- 在名册任意位置，缺签均足以否定完整程序链，即使其他人的情况待核。 -/
theorem missing_assessor (j d c : FactStatus) (js lay : List FactStatus)
    (h : FactStatus.negated ∈ lay) :
    publication.expected (.panel j js lay) d c = .negated := by
  rw [panel_chain, FactStatus.all_eq_negated_iff]
  exact ⟨.negated, by simp [h], rfl⟩

/-- 一名法官和两名陪审员，法院发布、来源及其余签署均已核实。
剩余一席可单独决定程序链的三态，即使该席未列入第33条第1款。 -/
theorem assessor_signature_decisive (s : FactStatus) :
    publication.expected (.panel .established [] [.established, s])
      .established .established = s ∧
    responsible.expected.contains .panelAssessor = false := by
  cases s <;> decide

example : publication.expected (.panel .established [] [.established, .established])
    .established .established = .established := by decide

example : publication.expected (.panel .established [] [.established, .undetermined])
    .established .established = .undetermined := by decide

example : publication.expected (.panel .established [] [.negated, .undetermined])
    .established .established = .negated := by decide

example : publication.expected (.sole .established) .established .negated = .negated := by decide

example : triggered.expected .undetermined .internalOversight = .established ∧
    triggered.expected .undetermined .timelyInquiry = .undetermined ∧
    triggered.expected .negated .lawfulHandling = .negated := by decide

/- 各款抽取事项与错改对照。主体、条件和关系另由投影字段逐项核对。 -/
example : procedureProjection.decode "签署裁判文书，由人民法院发布" = some procedure.expected ∧
    procedureProjection.decode "签署裁判文书，由审判长发布" = none := by decide

example : responsibilityProjection.decode "对案件的事实认定和法律适用负责" = some responsible.expected ∧
    responsibilityProjection.decode "对案件的法律适用负责" = none := by decide

example : oversightProjection.decode "加强内部监督，审判活动有违法情形的，应当及时调查核实，并根据违法情形依法处理" =
      some duties.expected ∧
    oversightProjection.decode "加强内部监督，审判活动有违法情形的，应当调查核实，并根据违法情形依法处理" =
      none := by decide

example : assessorProjection.decode "依照法律规定参加合议庭审理案件" = some assessorSeat.expected ∧
    assessorProjection.decode "参加合议庭审理案件" = none := by decide

end CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility
