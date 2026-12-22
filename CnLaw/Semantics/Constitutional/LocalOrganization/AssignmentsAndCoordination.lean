import CnLaw.Semantics.Constitutional.LocalOrganization.DispatchedOrgans

/-!
# 《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》交办与协作
2022-03-11 修正，2022-03-12 施行。受权发布全文
https://www.xinhuanet.com/politics/2022-03/12/c_1128462891.htm

第73、76条末项比较交办机关，第80条第一款、81条区别两种机制，
第86条首分句与第88条比较街道受交办和建立列席制度的条件。
主体输入为核实后的类别及相应区划或层级。缺证、矛盾记录传 none。
主体不符时不作实体判断。否定只针对所查路径，不排除其他依据。
-/

namespace CnLaw.Semantics.LocalOrganization.AssignmentsAndCoordination
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans

/-- 县级以上含县级。仅对已核实的地方政府检查本条实体条件。 -/
@[legal_model] def atCounty (actor : Option (OrgType × Level)) (test : FactStatus) : FactStatus :=
  match actor with
  | some (kind, .county) | some (kind, .aboveCounty) =>
    if kind = localGovernmentType then test else .undetermined
  | _ => .undetermined

/-- 对同一其他事项分别查明交办行为和交办方相对承办方的上级国家行政机关身份。 -/
@[legal_model] def countyTask :
    LegalModel (Option (OrgType × Level) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 73 "1.11"
        "（十一）办理上级国家行政机关交办的其他事项。"
     methods := [.literal]
     supporting := [⟨localOrganizationFamily.source .amended2022 73 "1"
       "县级以上的地方各级人民政府行使下列职权：", .relatedProvision, "统领句限定承办主体。"⟩]
     conclusion := "本项要求上级国家行政机关交办，不限于上级人民政府。"
     scopeNote := "仅核本项职权依据，不判断已办结。"
     externalFacts := ["事项是否属本条其他事项、交办方身份与上下级关系、是否实际交办。"] },
   fun actor other superior assigned => atCounty actor (other.and (superior.and assigned))⟩

/-- 乡级政府附其区划类别，街道办事处无需另填乡级区划。 -/
@[legal_model] abbrev LocalActor := OrgType × Option CnLaw.Semantics.Constitution.LocalOrgans.Unit

@[legal_model] def townshipActors : LegalModel (List LocalActor) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 76 "1"
        "乡、民族乡、镇的人民政府行使下列职权："
     methods := [.literal]
     conclusion := "三个区划名称共用人民政府这一机关名称。"
     scopeNote := "限本条职权主体。" },
   [(localGovernmentType, some .township), (localGovernmentType, some .ethnicTownship),
    (localGovernmentType, some .town)]⟩

@[legal_model] def townshipTerms : LegalModel.EnumerationMapping townshipActors :=
  { entries := [("乡", [(localGovernmentType, some .township)]),
      ("民族乡", [(localGovernmentType, some .ethnicTownship)]),
      ("镇的人民政府", [(localGovernmentType, some .town)])] }

@[legal_model, legal_organization_use] def townshipRefs : OrganizationReferences townshipTerms :=
  ⟨fun a => some (.organizationType a.1)⟩

@[legal_model] def townshipTask :
    LegalModel (Option LocalActor → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 76 "1.7"
        "（七）办理上级人民政府交办的其他事项。"
     methods := [.literal]
     supporting := [⟨townshipActors.reading.source, .relatedProvision, "承办政府范围。"⟩]
     conclusion := "交办方须为上级人民政府，仅知是上级国家行政机关不足。"
     scopeNote := "不判断其他列举职权。"
     externalFacts := ["其他事项归类、交办方是否为上级人民政府、是否交办。"] },
   fun actor other government assigned =>
     if actor ∈ townshipActors.expected.map some then other.and (government.and assigned)
     else .undetermined⟩

/-- 三个事实分别为事项归类、法定来源和实际交办。明确否定优先于缺证。 -/
theorem county_assignment_test (l : Level) (o s a : FactStatus) :
    countyTask.expected (some (localGovernmentType,l)) o s a =
      if l = .belowCounty then .undetermined
      else if o = .negated ∨ s = .negated ∨ a = .negated then .negated
      else if o = .established ∧ s = .established ∧ a = .established then .established
      else .undetermined := by
  cases l <;> cases o <;> cases s <;> cases a <;> decide

theorem township_assignment_test (actor : Option LocalActor) (o g a : FactStatus) :
    townshipTask.expected actor o g a =
      if actor ∈ [some (localGovernmentType, some .township),
        some (localGovernmentType, some .ethnicTownship), some (localGovernmentType, some .town)]
      then (a.and g).and o else .undetermined := by
  change (if actor ∈ [some (localGovernmentType, some .township),
    some (localGovernmentType, some .ethnicTownship), some (localGovernmentType, some .town)]
    then o.and (g.and a) else _) = _
  have h : o.and (g.and a) = (a.and g).and o := by cases o <;> cases g <;> cases a <;> rfl
  rw [h]

/-- 分别以县与镇为承办方。已确认上级行政机关身份，人民政府身份仍须另查。 -/
theorem assignment_origin_contrast (government : FactStatus) :
    countyTask.expected (some (localGovernmentType,.county)) .established .established .established =
      .established ∧
    townshipTask.expected (some (localGovernmentType,some .town)) .established government .established =
      government := by
  cases government <;> decide

/-- 核查拟设机制是否符合本款授权条件，不把共同设立当作既成事实。 -/
@[legal_model] def regional :
    LegalModel (Option (OrgType × Level) → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 80 "1"
        "县级以上的地方各级人民政府根据国家区域发展战略，结合地方实际需要，可以共同建立跨行政区划的区域协同发展工作机制，加强区域合作。"
     methods := [.literal]
     conclusion := "战略依据和地方需要并查，拟设方案须为共同建立且跨行政区划。"
     scopeNote := "只查参与政府的授权条件，不推定必须设立或已经加强合作。"
     externalFacts := ["战略依据、地方实际需要、共同设立安排、跨行政区划性质。"] },
   fun actor strategy need joint across =>
     atCounty actor ((strategy.and need).and (joint.and across))⟩

@[legal_model] def emergency :
    LegalModel (Option (OrgType × Level) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 81 "1"
        "县级以上的地方各级人民政府根据应对重大突发事件的需要，可以建立跨部门指挥协调机制。"
     methods := [.literal]
     conclusion := "须有应对重大突发事件的需要，机制跨部门即可，不另要求跨行政区划。"
     scopeNote := "不要求事件已经发生，不推出具体指挥权。"
     externalFacts := ["拟应对事件是否重大、是否有相应应对需要、拟设指挥协调机制是否跨部门。"] },
   fun actor major need departments => atCounty actor (major.and (need.and departments))⟩

theorem regional_mechanism_test (l : Level) (s n j x : FactStatus) :
    regional.expected (some (localGovernmentType,l)) s n j x =
      if l = .belowCounty then .undetermined
      else if s = .negated ∨ n = .negated ∨ j = .negated ∨ x = .negated then .negated
      else if s = .established ∧ n = .established ∧ j = .established ∧ x = .established
        then .established else .undetermined := by
  cases l <;> cases s <;> cases n <;> cases j <;> cases x <;> decide

theorem emergency_mechanism_test (l : Level) (m n d : FactStatus) :
    emergency.expected (some (localGovernmentType,l)) m n d =
      if l = .belowCounty then .undetermined
      else if m = .negated ∨ n = .negated ∨ d = .negated then .negated
      else if m = .established ∧ n = .established ∧ d = .established then .established
      else .undetermined := by
  cases l <;> cases m <;> cases n <;> cases d <;> decide

/-- 同一县内跨部门的应急安排可满足第81条，区划条件未满足时第80条路径不成立。 -/
theorem local_emergency_without_crossing (s n j : FactStatus) :
    emergency.expected (some (localGovernmentType,.county)) .established .established .established =
      .established ∧
    regional.expected (some (localGovernmentType,.county)) s n j .negated = .negated := by
  cases s <;> cases n <;> cases j <;> decide

theorem county_actor_unverified (k : OrgType) (h : k ≠ localGovernmentType) (l : Level)
    (a b c d : FactStatus) :
    countyTask.expected none a b c = .undetermined ∧
    countyTask.expected (some (k,l)) a b c = .undetermined ∧
    regional.expected none a b c d = .undetermined ∧
    regional.expected (some (k,l)) a b c d = .undetermined ∧
    emergency.expected none a b c = .undetermined ∧
    emergency.expected (some (k,l)) a b c = .undetermined := by
  cases l <;> simp [countyTask, regional, emergency, atCounty, h]

/-- 交办工作的明列类别与“等”所指的待核范围。 -/
@[legal_model, legal_non_action] inductive StreetWork where
  | service | management | safety | residual
  deriving DecidableEq

@[legal_model] def workRange : LegalModel (List StreetWork) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 86 "1"
        "街道办事处在本辖区内办理派出它的人民政府交办的公共服务、公共管理、公共安全等工作，"
     methods := [.literal]
     conclusion := "前三类明列。等字保留其他工作另核的可能，不凭交办推定纳入。"
     scopeNote := "只查交办工作，不判断独立法定职责或执法权限。" },
   [.service, .management, .safety, .residual]⟩

@[legal_model] def workTerms : LegalModel.EnumerationMapping workRange :=
  { entries := [("公共服务", [.service]), ("公共管理", [.management]),
      ("公共安全", [.safety]), ("等工作", [.residual])] }

/-- 类别未知传 none。只有未明列工作使用个案归入证据。 -/
@[legal_model] def streetTask :
    LegalModel (Option OrgType → Option StreetWork → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus) :=
  ⟨{ workRange.reading with
     conclusion := "街道办事处须在本辖区内办理，交办机关须为派出该办事处的人民政府，另核交办行为及工作范围。"
     externalFacts := ["街道身份、工作类别、其他工作归入依据、辖区、派出关系及实际交办。"] },
   fun actor work extra inside parent assigned =>
     if actor = some streetOfficeType then
       let covered := match work with
         | none => FactStatus.undetermined
         | some .residual => extra
         | some w => FactStatus.ofBool (workRange.expected.contains w)
       covered.and (inside.and (parent.and assigned))
     else .undetermined⟩

theorem street_assignment_test (w : Option StreetWork) (e i p a : FactStatus) :
    streetTask.expected (some streetOfficeType) w e i p a =
      (a.and p).and (i.and (match w with
        | none => .undetermined
        | some .residual => e
        | _ => .established)) := by
  have reorder (x : FactStatus) : x.and (i.and (p.and a)) = (a.and p).and (i.and x) := by
    cases x <;> cases i <;> cases p <;> cases a <;> rfl
  cases w with
  | none => exact reorder .undetermined
  | some w => cases w <;> first | exact reorder .established | exact reorder e

theorem street_assignment_actor (k : Option OrgType) (h : k ≠ some streetOfficeType)
    (w : Option StreetWork) (e i p a : FactStatus) :
    streetTask.expected k w e i p a = .undetermined := by
  simp [streetTask, h]

/-- 即使工作在辖区内且确有交办，派出关系仍可能否定这一路径。 -/
theorem street_assignment_limits (w : Option StreetWork) (e : FactStatus) :
    streetTask.expected (some streetOfficeType) w e .established .negated .established = .negated ∧
    streetTask.expected (some streetOfficeType) (some .residual) e .established .established
      .established = e := by
  rw [street_assignment_test, street_assignment_test]
  cases e <;> exact ⟨rfl, rfl⟩

@[legal_model] def attendanceActors : LegalModel (List LocalActor) :=
  ⟨{ source := localOrganizationFamily.source .amended2022 88 "1"
        "乡、民族乡、镇的人民政府和街道办事处可以根据实际情况建立居民列席有关会议的制度。"
     methods := [.literal]
     conclusion := "乡、民族乡、镇的人民政府与街道办事处均可作为建制主体。"
     scopeNote := "不由其他层级政府的一般职权推断本条授权。" },
   [(localGovernmentType, some .township), (localGovernmentType, some .ethnicTownship),
    (localGovernmentType, some .town), (streetOfficeType, none)]⟩

@[legal_model] def attendanceTerms : LegalModel.EnumerationMapping attendanceActors :=
  { entries := [("乡", [(localGovernmentType, some .township)]),
      ("民族乡", [(localGovernmentType, some .ethnicTownship)]),
      ("镇的人民政府", [(localGovernmentType, some .town)]),
      ("街道办事处", [(streetOfficeType, none)])] }

@[legal_model, legal_organization_use] def attendanceRefs : OrganizationReferences attendanceTerms :=
  ⟨fun a => some (.organizationType a.1)⟩

@[legal_model] def attendanceSystem :
    LegalModel (Option LocalActor → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ attendanceActors.reading with
     conclusion := "按实际情况核对拟设列席制度的对象和会议关联，不以另有政府交办为条件。"
     scopeNote := "仅判断建制授权，不产生特定居民的个案列席权或表决权。"
     externalFacts := ["是否根据实际情况、拟列席者是否为居民、是否为有关会议。"] },
   fun actor basis resident meeting =>
     if actor ∈ attendanceActors.expected.map some then basis.and (resident.and meeting)
     else .undetermined⟩

theorem resident_attendance_test (actor : Option LocalActor) (b r m : FactStatus) :
    attendanceSystem.expected actor b r m =
      if actor ∈ [some (localGovernmentType, some .township),
        some (localGovernmentType, some .ethnicTownship), some (localGovernmentType, some .town),
        some (streetOfficeType, none)]
      then (m.and r).and b else .undetermined := by
  have h : b.and (r.and m) = (m.and r).and b := by cases b <;> cases r <;> cases m <;> rfl
  unfold attendanceSystem
  simp only [h]
  rfl

theorem street_attendance_without_assignment (w : Option StreetWork) (e i p : FactStatus) :
    attendanceSystem.expected (some (streetOfficeType,none)) .established .established .established =
      .established ∧
    streetTask.expected (some streetOfficeType) w e i p .negated = .negated := by
  rw [street_assignment_test]
  exact ⟨by decide, rfl⟩

example : townshipTask.expected (some (streetOfficeType,none)) .established .established .established =
    .undetermined ∧
    attendanceSystem.expected (some (localGovernmentType,some .county)) .established .established
      .established = .undetermined := by decide

-- 枚举中的每个主体都要指回原有机关类别。
example (a : LocalActor) :
    townshipRefs.referent a = some (.organizationType a.1) ∧
    attendanceRefs.referent a = some (.organizationType a.1) := by
  exact ⟨rfl, rfl⟩

-- 逐模型锁定主引及全部支持依据，防止末项与统领句串位。
example :
    let readings := [countyTask.reading, townshipActors.reading, townshipTask.reading,
      regional.reading, emergency.reading, workRange.reading, streetTask.reading,
      attendanceActors.reading, attendanceSystem.reading]
    readings.map (fun r => (r.source :: r.supporting.map (·.source)).map
      (fun s => (s.provision.article, s.provision.paragraph))) =
      [[(73,"1.11"), (73,"1")], [(76,"1")], [(76,"1.7"), (76,"1")],
       [(80,"1")], [(81,"1")], [(86,"1")], [(86,"1")], [(88,"1")], [(88,"1")]] := by rfl

end CnLaw.Semantics.LocalOrganization.AssignmentsAndCoordination
