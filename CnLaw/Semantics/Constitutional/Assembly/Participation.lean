import CnLaw.Semantics.Constitution.StateInstitutions.IndependentPowers
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国集会游行示威法》参与限制与异地处置
2009-08-27 修正施行。https://www.gjxfj.gov.cn/2009-08/27/c_139952810.htm
仅就已核实属于本法第二条范围的活动判断。同一活动、同一人可兼具多种角色。未核或相互冲突的证据记为未定。
-/

namespace CnLaw.Semantics.Assembly.Participation
open CnLaw CnLaw.Organization
open FactStatus

/-- 同一人的事实身份，不能从一种身份反推其他身份。 -/
@[legal_model, legal_non_action] inductive Role where
  | initiator | organizer | participant | holder
  deriving DecidableEq, Repr

@[legal_model] def awayRoles : LegalModel (List Role) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 15 "1"
    "公民不得在其居住地以外的城市发动、组织、参加当地公民的集会、游行、示威。").literalModel
    "发动、组织、参加任一身份命中异地禁止。"
    "须核实公民身份、异地城市及当地公民的活动。"
    [.initiator, .organizer, .participant]

@[legal_model] def awayMap : LegalModel.EnumerationMapping awayRoles :=
  awayRoles.mapSingleExplicit "公民不得在其居住地以外的城市发动、组织、参加当地公民的集会、游行、示威" [.initiator, .organizer, .participant]

@[norm_projection] def awayProjection : LegalModel.EnumerationProjection awayRoles :=
  awayMap.statement .prohibition "公民"
    (decode := awayMap.decodeExact "不得在其居住地以外的城市发动、组织、参加当地公民的集会、游行、示威"
      "公民不得在其居住地以外的城市发动、组织、参加当地公民的集会、游行、示威")

@[legal_model] def staffRoles : LegalModel (List Role) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 16 "1"
    "国家机关工作人员不得组织或者参加违背有关法律、法规规定的国家机关工作人员职责、义务的集会、游行、示威。").literalModel
    "组织或参加均须核对法定职责、义务冲突。"
    "冲突由外部依法认定，不从单位批准推断。"
    [.organizer, .participant]

@[legal_model] def staffMap : LegalModel.EnumerationMapping staffRoles :=
  staffRoles.mapSingleExplicit "国家机关工作人员不得组织或者参加违背有关法律、法规规定的国家机关工作人员职责、义务的集会、游行、示威" [.organizer, .participant]

@[norm_projection] def staffProjection : LegalModel.EnumerationProjection staffRoles :=
  staffMap.statement .prohibition "国家机关工作人员"
    (decode := staffMap.decodeExact "不得组织或者参加违背有关法律、法规规定的国家机关工作人员职责、义务的集会、游行、示威"
      "国家机关工作人员不得组织或者参加违背有关法律、法规规定的国家机关工作人员职责、义务的集会、游行、示威")

@[legal_model] def unitRoles : LegalModel (List Role) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 17 "1"
    "以国家机关、社会团体、企业事业组织的名义组织或者参加集会、游行、示威，必须经本单位负责人批准。").literalModel
    "以所列单位名义组织或参加须经本单位负责人批准。"
    "核查所用名义及负责人批准，不推定行为归责。"
    [.organizer, .participant]

@[legal_model] def unitMap : LegalModel.EnumerationMapping unitRoles :=
  unitRoles.mapSingleExplicit "以国家机关、社会团体、企业事业组织的名义组织或者参加集会、游行、示威，必须经本单位负责人批准" [.organizer, .participant]

@[norm_projection] def unitProjection : LegalModel.EnumerationProjection unitRoles :=
  unitMap.statement .duty "以国家机关、社会团体、企业事业组织的名义组织或者参加集会、游行、示威的单位"
    (decode := unitMap.decodeExact "必须经本单位负责人批准"
      "以国家机关、社会团体、企业事业组织的名义组织或者参加集会、游行、示威，必须经本单位负责人批准")
    (prerequisites := ["以国家机关、社会团体、企业事业组织的名义组织或者参加集会、游行、示威"])

/-- 仅列第三十三条给公安机关的权限种类。 -/
@[legal_model, legal_non_action] inductive Power where
  | detentionAuthority | forcedReturnAuthority
  deriving DecidableEq, Repr

@[legal_model] def alternatives : LegalModel (List Power) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 33 "1"
    "公民在本人居住地以外的城市发动、组织当地公民的集会、游行、示威的，公安机关有权予以拘留或者强行遣回原地。").literalModel
    "异地发动或组织落入公安机关可选择拘留或强行遣回原地的范围。"
    "单纯参加不在内。不决定是否行使或如何选择。"
    [.detentionAuthority, .forcedReturnAuthority]

@[legal_model] def policeRoles : LegalModel (List Role) :=
  alternatives.withExpected [.initiator, .organizer]

@[legal_model] def policeMap : LegalModel.EnumerationMapping policeRoles :=
  { entries := [("发动", [.initiator]), ("组织", [.organizer])] }

@[legal_model] def alternativesMap : LegalModel.EnumerationMapping alternatives :=
  alternatives.mapSingleExplicit "公民在本人居住地以外的城市发动、组织当地公民的集会、游行、示威的，公安机关有权予以拘留或者强行遣回原地" [.detentionAuthority, .forcedReturnAuthority]

@[norm_projection] def policeProjection : LegalModel.EnumerationProjection alternatives :=
  alternativesMap.statement .authority "公安机关"
    (decode := alternativesMap.decodeExact "予以拘留或者强行遣回原地"
      "公民在本人居住地以外的城市发动、组织当地公民的集会、游行、示威的，公安机关有权予以拘留或者强行遣回原地")
    (prerequisites := ["公民在本人居住地以外的城市发动、组织当地公民的集会、游行、示威的"])

@[legal_model] def hostRoles : LegalModel (List Role) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 34 "1"
    "外国人在中国境内举行集会、游行、示威，适用本法规定。").literalModel
    "外国人在中国境内举行活动适用本法。"
    "本款只核对适用范围。"
    [.holder]

@[legal_model] def hostMap : LegalModel.EnumerationMapping hostRoles :=
  hostRoles.mapSingleExplicit "外国人在中国境内举行集会、游行、示威，适用本法规定" [.holder]

@[norm_projection] def hostProjection : LegalModel.EnumerationProjection hostRoles :=
  hostMap.statement .purpose "外国人"
    (decode := hostMap.decodeExact "在中国境内举行集会、游行、示威，适用本法规定"
      "外国人在中国境内举行集会、游行、示威，适用本法规定")
    (prerequisites := ["外国人在中国境内举行集会、游行、示威"])

@[legal_model] def guestRoles : LegalModel (List Role) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 34 "2"
    "外国人在中国境内未经主管机关批准不得参加中国公民举行的集会、游行、示威。").literalModel
    "外国人在境内参加中国公民举行的活动须核主管机关批准。"
    "限参加，审批事实独立核定。"
    [.participant]

@[legal_model] def guestMap : LegalModel.EnumerationMapping guestRoles :=
  guestRoles.mapSingleExplicit "外国人在中国境内未经主管机关批准不得参加中国公民举行的集会、游行、示威" [.participant]

@[norm_projection] def guestProjection : LegalModel.EnumerationProjection guestRoles :=
  guestMap.statement .prohibition "外国人"
    (decode := guestMap.decodeExact "未经主管机关批准不得参加中国公民举行的集会、游行、示威"
      "外国人在中国境内未经主管机关批准不得参加中国公民举行的集会、游行、示威")
    (prerequisites := ["外国人在中国境内参加中国公民举行的集会、游行、示威"])

@[legal_model, legal_non_action] inductive UnitKind where
  | stateOrgan | socialGroup | enterprise | institution
  deriving DecidableEq, Repr

@[legal_model] def unitKinds : LegalModel (List UnitKind) :=
  unitRoles.withExpected [.stateOrgan, .socialGroup, .enterprise, .institution]

@[legal_model] def unitKindsMap : LegalModel.EnumerationMapping unitKinds :=
  { entries := [("国家机关", [.stateOrgan]), ("社会团体", [.socialGroup]),
                ("企业事业组织", [.enterprise, .institution])] }

/-- 沿用本法第七条的组织名称引用，仅用于辨认类别。 -/
@[legal_model, legal_organization_use] def unitKindRefs : OrganizationReferences unitKindsMap :=
  ⟨fun
    | .socialGroup => some (.organizationType Constitution.IndependentPowers.socialGroupType)
    | _ => none⟩

/-- 同一公民与活动的地域关系。居住地和当地公民属性须分别核实。 -/
@[legal_model] structure Place where
  citizen : FactStatus
  cityOutsideResidence : FactStatus
  localCitizensEvent : FactStatus

@[legal_model] def awayBan : LegalModel (Place → (Role → FactStatus) → FactStatus) :=
  awayRoles.withExpected fun x r =>
    (x.citizen.and (x.cityOutsideResidence.and x.localCitizensEvent)).and
      (any (awayRoles.expected.map r))

/-- none 为待核，some [] 为本条无授权，非空列表仅为备选权限。 -/
@[legal_model] def policeOptions :
    LegalModel (Place → (Role → FactStatus) → Option (List Power)) :=
  policeRoles.withExpected fun x r =>
    match (x.citizen.and (x.cityOutsideResidence.and x.localCitizensEvent)).and
        (any (policeRoles.expected.map r)) with
    | .established => some alternatives.expected
    | .negated => some []
    | .undetermined => none

@[legal_model] def staffBan :
    LegalModel ((Role → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  staffRoles.withExpected fun r employee breach =>
    (employee.and breach).and (any (staffRoles.expected.map r))

/-- 逐一核查所用单位名义和该单位负责人批准。 -/
@[legal_model] def approvalRequired :
    LegalModel ((Role → FactStatus) → (UnitKind → FactStatus) → FactStatus) :=
  unitRoles.withExpected fun r name =>
    (any (unitRoles.expected.map r)).and (any (unitKinds.expected.map name))

@[legal_model] def missingApproval :
    LegalModel ((Role → FactStatus) → (UnitKind → FactStatus) →
      (UnitKind → FactStatus) → FactStatus) :=
  unitRoles.withExpected (fun r name approved =>
    approvalRequired.expected r (fun k => (name k).and (approved k).not))
    (conclusion := "在所核各类中存在以其名义组织或参加而未经该单位负责人批准的情形。")
    (scopeNote := "每类一次核查一个具体单位，同类多个单位须逐个另核。")

@[legal_model] def foreignScope :
    LegalModel ((Role → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  hostRoles.withExpected fun r foreign domestic =>
    (foreign.and domestic).and (any (hostRoles.expected.map r))

@[legal_model] def foreignBan :
    LegalModel ((Role → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus) :=
  guestRoles.withExpected fun r foreign domestic chineseHost authorityApproval =>
    ((foreign.and domestic).and chineseHost).and
      ((any (guestRoles.expected.map r)).and authorityApproval.not)

theorem away_iff (x : Place) (r : Role → FactStatus) :
    awayBan.expected x r = .established ↔
      (x.citizen = .established ∧ x.cityOutsideResidence = .established ∧
       x.localCitizensEvent = .established) ∧
      (r .initiator = .established ∨ r .organizer = .established ∨
       r .participant = .established) := by
  simp [awayBan, LegalModel.withExpected, awayRoles, LawSource.SourceText.literalModel,
    LegalModel.literal, any, and_eq_established_iff, or_eq_established_iff]

theorem options_iff (x : Place) (r : Role → FactStatus) :
    policeOptions.expected x r = some [.detentionAuthority, .forcedReturnAuthority] ↔
      (x.citizen = .established ∧ x.cityOutsideResidence = .established ∧
       x.localCitizensEvent = .established) ∧
      (r .initiator = .established ∨ r .organizer = .established) := by
  change (match (x.citizen.and (x.cityOutsideResidence.and x.localCitizensEvent)).and
      (any [r .initiator, r .organizer]) with
    | .established => some alternatives.expected
    | .negated => some []
    | .undetermined => none) = _ ↔ _
  split <;> rename_i h
  · exact iff_of_true rfl (by simpa [any, and_eq_established_iff, or_eq_established_iff] using h)
  all_goals
    simp only [any, or_negated] at h
    simp [← or_eq_established_iff, ← and_eq_established_iff, h]

theorem no_options_iff (x : Place) (r : Role → FactStatus) :
    policeOptions.expected x r = some [] ↔
      (x.citizen = .negated ∨ x.cityOutsideResidence = .negated ∨
       x.localCitizensEvent = .negated) ∨
      (r .initiator = .negated ∧ r .organizer = .negated) := by
  change (match (x.citizen.and (x.cityOutsideResidence.and x.localCitizensEvent)).and
      (any [r .initiator, r .organizer]) with
    | .established => some alternatives.expected
    | .negated => some []
    | .undetermined => none) = _ ↔ _
  split <;> rename_i h
  all_goals
    simp only [any, or_negated] at h
    simp only [← or_eq_negated_iff, ← and_eq_negated_iff, h] <;> decide

theorem pending_options_iff (x : Place) (r : Role → FactStatus) :
    policeOptions.expected x r = none ↔
      (¬ ((x.citizen = .established ∧ x.cityOutsideResidence = .established ∧
          x.localCitizensEvent = .established) ∧
         (r .initiator = .established ∨ r .organizer = .established))) ∧
      (¬ ((x.citizen = .negated ∨ x.cityOutsideResidence = .negated ∨
          x.localCitizensEvent = .negated) ∨
         (r .initiator = .negated ∧ r .organizer = .negated))) := by
  rw [← options_iff, ← no_options_iff]
  unfold policeOptions LegalModel.withExpected
  dsimp only
  split <;> decide

theorem options_imply_ban (x : Place) (r : Role → FactStatus)
    (h : policeOptions.expected x r = some [.detentionAuthority, .forcedReturnAuthority]) :
    awayBan.expected x r = .established := by
  obtain ⟨place, roles⟩ := (options_iff x r).mp h
  exact (away_iff x r).mpr ⟨place, roles.imp_right Or.inl⟩

theorem participant_boundary (h : FactStatus) :
    let x : Place := ⟨.established, .established, .established⟩
    let r : Role → FactStatus := fun
      | .initiator => .negated
      | .organizer => h
      | .participant => .established
      | .holder => .negated
    awayBan.expected x r = .established ∧
      policeOptions.expected x r = (match h with
        | .established => some [.detentionAuthority, .forcedReturnAuthority]
        | .negated => some []
        | .undetermined => none) := by
  cases h <;> decide

theorem staff_iff (r : Role → FactStatus) (employee breach : FactStatus) :
    staffBan.expected r employee breach = .established ↔
      (employee = .established ∧ breach = .established) ∧
      (r .organizer = .established ∨ r .participant = .established) := by
  change (employee.and breach).and (any [r .organizer, r .participant]) = _ ↔ _
  simp [any, and_eq_established_iff, or_eq_established_iff]

private theorem unit_mem (k : UnitKind) : k ∈ unitKinds.expected := by
  cases k <;> decide

theorem approval_iff (r : Role → FactStatus) (name : UnitKind → FactStatus) :
    approvalRequired.expected r name = .established ↔
      (r .organizer = .established ∨ r .participant = .established) ∧
      ∃ k, name k = .established := by
  change (any [r .organizer, r .participant]).and (any (unitKinds.expected.map name)) = _ ↔ _
  rw [and_eq_established_iff, any_eq_established_iff (unitKinds.expected.map name)]
  simp [List.mem_map, unit_mem, any, or_eq_established_iff]

theorem missing_iff (r : Role → FactStatus) (name approved : UnitKind → FactStatus) :
    missingApproval.expected r name approved = .established ↔
      (r .organizer = .established ∨ r .participant = .established) ∧
      ∃ k, name k = .established ∧ approved k = .negated := by
  change approvalRequired.expected r (fun k => (name k).and (approved k).not) = _ ↔ _
  simp only [approval_iff, and_eq_established_iff, not_eq_established_iff]

theorem foreign_scope_iff (r : Role → FactStatus) (f d : FactStatus) :
    foreignScope.expected r f d = .established ↔
      (f = .established ∧ d = .established) ∧ r .holder = .established := by
  change (f.and d).and (any [r .holder]) = _ ↔ _
  simp [any, and_eq_established_iff, or_negated]

theorem foreign_ban_iff (r : Role → FactStatus) (f d c a : FactStatus) :
    foreignBan.expected r f d c a = .established ↔
      ((f = .established ∧ d = .established) ∧ c = .established) ∧
      (r .participant = .established ∧ a = .negated) := by
  change ((f.and d).and c).and ((any [r .participant]).and a.not) = _ ↔ _
  simp [any, and_eq_established_iff, not_eq_established_iff, or_negated]

theorem away_negated_iff (x : Place) (r : Role → FactStatus) :
    awayBan.expected x r = .negated ↔
      (x.citizen = .negated ∨ x.cityOutsideResidence = .negated ∨
       x.localCitizensEvent = .negated) ∨
      (r .initiator = .negated ∧ r .organizer = .negated ∧ r .participant = .negated) := by
  change (x.citizen.and (x.cityOutsideResidence.and x.localCitizensEvent)).and
    (any [r .initiator, r .organizer, r .participant]) = _ ↔ _
  simp [any, and_eq_negated_iff, or_eq_negated_iff]

theorem staff_negated_iff (r : Role → FactStatus) (employee breach : FactStatus) :
    staffBan.expected r employee breach = .negated ↔
      (employee = .negated ∨ breach = .negated) ∨
      (r .organizer = .negated ∧ r .participant = .negated) := by
  change (employee.and breach).and (any [r .organizer, r .participant]) = _ ↔ _
  simp [any, and_eq_negated_iff, or_eq_negated_iff]

theorem approval_negated_iff (r : Role → FactStatus) (name : UnitKind → FactStatus) :
    approvalRequired.expected r name = .negated ↔
      (r .organizer = .negated ∧ r .participant = .negated) ∨
      ∀ k, name k = .negated := by
  change (any [r .organizer, r .participant]).and (any (unitKinds.expected.map name)) = _ ↔ _
  rw [and_eq_negated_iff, any_eq_negated_iff (unitKinds.expected.map name)]
  simp [unit_mem, any, or_eq_negated_iff]

theorem missing_negated_iff (r : Role → FactStatus) (name approved : UnitKind → FactStatus) :
    missingApproval.expected r name approved = .negated ↔
      (r .organizer = .negated ∧ r .participant = .negated) ∨
      ∀ k, name k = .negated ∨ approved k = .established := by
  change approvalRequired.expected r (fun k => (name k).and (approved k).not) = _ ↔ _
  simp only [approval_negated_iff, and_eq_negated_iff, not_eq_negated_iff]

theorem foreign_scope_negated_iff (r : Role → FactStatus) (f d : FactStatus) :
    foreignScope.expected r f d = .negated ↔
      (f = .negated ∨ d = .negated) ∨ r .holder = .negated := by
  change (f.and d).and (any [r .holder]) = _ ↔ _
  simp [any, and_eq_negated_iff, or_negated]

theorem foreign_ban_negated_iff (r : Role → FactStatus) (f d c a : FactStatus) :
    foreignBan.expected r f d c a = .negated ↔
      ((f = .negated ∨ d = .negated) ∨ c = .negated) ∨
      (r .participant = .negated ∨ a = .established) := by
  change ((f.and d).and c).and ((any [r .participant]).and a.not) = _ ↔ _
  simp [any, and_eq_negated_iff, not_eq_negated_iff, or_negated]

theorem approved_staff (r : Role → FactStatus) (h : r .organizer = .established)
    (name : UnitKind → FactStatus) :
    missingApproval.expected r name (fun _ => .established) = .negated ∧
    staffBan.expected r .established .established = .established := by
  exact ⟨(missing_negated_iff ..).mpr (Or.inr fun _ => Or.inr rfl),
    (staff_iff ..).mpr ⟨⟨rfl, rfl⟩, Or.inl h⟩⟩

/-- 只用社会团体名义参加，两个批准分别核定。 -/
theorem distinct_approvals (head authority : FactStatus) :
    let r : Role → FactStatus := fun k => ofBool (k == .participant)
    let name : UnitKind → FactStatus := fun k => ofBool (k == .socialGroup)
    missingApproval.expected r name (fun k => if k = .socialGroup then head else .negated)
        = head.not ∧
    foreignBan.expected r .established .established .established authority = authority.not := by
  cases head <;> cases authority <;> decide

example :
    let r : Role → FactStatus := fun k => ofBool (k == .holder)
    foreignScope.expected r .established .established = .established ∧
    foreignBan.expected r .established .established .undetermined .negated = .negated := by
  decide

example :
    let r : Role → FactStatus := fun k => ofBool (k == .initiator)
    policeOptions.expected ⟨.established, .established, .established⟩ r =
      some [.detentionAuthority, .forcedReturnAuthority] ∧
    policeOptions.expected ⟨.established, .established, .undetermined⟩ r = none ∧
    policeOptions.expected ⟨.established, .negated, .undetermined⟩ r = some [] ∧
    staffBan.expected r .established .established = .negated ∧
    approvalRequired.expected r (fun _ => .established) = .negated := by
  decide

end CnLaw.Semantics.Assembly.Participation
