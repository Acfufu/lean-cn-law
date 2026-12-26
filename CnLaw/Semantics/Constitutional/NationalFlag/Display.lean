import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.StateCouncil.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.HistoricalCentralInstitutions
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国国旗法》日常升挂、志哀和使用限制
2020-10-17 第二次修正，修正决定自 2021-01-01 施行。法源见 national-flag-display 双语映射。
第 5 条查每日依据，第 15–16 条分别查下半旗与覆盖，第 17–18 条查位置和操作，
第 19–20、23 条区分禁用与责任。按同一场所、逝者或行为取证，各项可并存。
三值中的否定只排除所问条件。未核定或证据矛盾的单项输入用未定。
-/
namespace CnLaw.Semantics.NationalFlag.Display
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

@[legal_auxiliary "按清单合并三值证据，空表没有肯定证据"]
private def anyOf {α : Type} (xs : List α) (f : α → FactStatus) :=
  xs.foldr (fun x r => (f x).or r) FactStatus.negated

@[legal_auxiliary "三值析取的肯定条件"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值清单搜索的存在性刻画"]
private theorem found {α : Type} (xs : List α) (f : α → FactStatus) :
    anyOf xs f = .established ↔ ∃ x ∈ xs, f x = .established := by
  induction xs with
  | nil => simp [anyOf]
  | cons x xs ih =>
    change (f x).or (anyOf xs f) = _ ↔ _
    simp [either, ih]

/-! ## 每日升挂。口岸的出境入境属性不移用于哨所。 -/
@[legal_model, legal_non_action] inductive Landmark where
  | square | gate
  deriving DecidableEq

@[legal_model] def landmarks : LegalModel (List Landmark) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 5 "1.1"
        "北京天安门广场、新华门"
     methods := [.literal]
     conclusion := "两处各自成立。"
     scopeNote := "限第一项。" },
   [.square, .gate]⟩

@[legal_model] def landmarksTerms : LegalModel.EnumerationMapping landmarks where
  entries := [("北京天安门广场", [.square]),
              ("新华门", [.gate])]
@[legal_model, legal_non_action] inductive Institution where
  | party | standing | council | military | discipline | supervision | court | procuratorate
  deriving DecidableEq

@[legal_model] def central : LegalModel (List Institution) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 5 "1.2"
        "中国共产党中央委员会，全国人民代表大会常务委员会，国务院，中央军事委员会，中国共产党中央纪律检查委员会、国家监察委员会，最高人民法院，最高人民检察院"
     methods := [.literal]
     conclusion := "按各机关所在地独立核定。"
     scopeNote := "第二项至最高人民检察院。" },
   [.party, .standing, .council, .military, .discipline, .supervision, .court, .procuratorate]⟩

@[legal_model] def centralTerms : LegalModel.EnumerationMapping central where
  entries := [("中国共产党中央委员会", [.party]),
              ("全国人民代表大会常务委员会", [.standing]),
              ("国务院", [.council]),
              ("中央军事委员会", [.military]),
              ("中国共产党中央纪律检查委员会", [.discipline]),
              ("国家监察委员会", [.supervision]),
              ("最高人民法院", [.court]),
              ("最高人民检察院", [.procuratorate])]

@[legal_model, legal_organization_use] def centralRefs : OrganizationReferences centralTerms :=
  ⟨fun
    | .party => some (.organization Constitution.HistoricalCentralInstitutions.partyCentralCommittee)
    | .standing => some (.organization npcscOrgId)
    | .council => some (.organization stateCouncilOrgId)
    | .military => some (.organization centralMilitaryCommissionOrgId)
    | .supervision => some (.organization nationalSupervisionCommissionOrgId)
    | .court => some (.organization supremeCourtOrgId)
    | .procuratorate => some (.organization supremeProcuratorateOrgId)
    | .discipline => none⟩

@[legal_model, legal_non_action] inductive Port where
  | airport | harbor | rail | other
  deriving DecidableEq

@[legal_model] def ports : LegalModel (List Port) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 5) "2.4"
        "出境入境的机场、港口、火车站和其他边境口岸"
     methods := [.literal]
     conclusion := "出境入境属性限定口岸组，其他边境口岸仍可纳入。"
     scopeNote := "不含随后列出的哨所。" },
   [.airport, .harbor, .rail, .other]⟩

@[legal_model] def portsTerms : LegalModel.EnumerationMapping ports where
  entries := [("机场", [.airport]),
              ("港口", [.harbor]),
              ("火车站", [.rail]),
              ("其他边境口岸", [.other])]

@[legal_model] structure Site where
  landmark : Landmark → FactStatus
  institution : Institution → FactStatus
  nationalConsultative : FactStatus
  foreignMinistry : FactStatus
  port : Port → FactStatus
  entryExit : FactStatus
  borderOrCoastalPost : FactStatus

@[legal_model] def dailyBasis : LegalModel (Site → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 5 "1" "下列场所或者机构所在地，应当每日升挂国旗："
     methods := [.literal]
     supporting := [⟨landmarks.reading.source, .relatedProvision, "指定场所。"⟩,
       ⟨central.reading.source, .relatedProvision, "中央机构所在地。"⟩,
       ⟨central.reading.source.atPosition (.ordinary 5) "2" "中国人民政治协商会议全国委员会", .relatedProvision, "第二项续行。"⟩,
       ⟨central.reading.source.atPosition (.ordinary 5) "2.3" "外交部", .relatedProvision, "单列的部门。"⟩,
       ⟨ports.reading.source, .relatedProvision, "口岸组。"⟩,
       ⟨ports.reading.source.atPosition (.ordinary 5) "2.4" "边防海防哨所", .relatedProvision, "独立场所。"⟩]
     conclusion := "任一依据成立即有每日升挂的基础义务，无须另查工作日。"
     scopeNote := "不处理天气例外、时刻或其他条文的义务。"
     externalFacts := ["实际场所、机构所在地和出境入境属性。"] },
   fun s => (anyOf landmarks.expected s.landmark).or
     ((anyOf central.expected s.institution).or (s.nationalConsultative.or
       (s.foreignMinistry.or (s.borderOrCoastalPost.or
         (s.entryExit.and (anyOf ports.expected s.port))))))⟩

theorem daily_grounds (s : Site) :
    dailyBasis.expected s = .established ↔
      (∃ x ∈ landmarks.expected, s.landmark x = .established) ∨
      (∃ x ∈ central.expected, s.institution x = .established) ∨
      s.nationalConsultative = .established ∨ s.foreignMinistry = .established ∨
      s.borderOrCoastalPost = .established ∨ s.entryExit = .established ∧
        ∃ x ∈ ports.expected, s.port x = .established := by
  simp only [dailyBasis, either, found, FactStatus.and_eq_established_iff]

theorem airport_or_post (entry post : FactStatus) :
    dailyBasis.expected ⟨fun _ => .negated, fun _ => .negated, .negated, .negated,
      fun x => if x = .airport then .established else .negated, entry, post⟩ =
      post.or entry := by cases entry <;> cases post <;> decide

/-! ## 志哀依据、报请决定和日期场所分别判断。 -/
@[legal_model, legal_non_action] inductive Office where
  | president | chair | premier | militaryChair
  deriving DecidableEq

@[legal_model] def offices : LegalModel (List Office) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 15 "1.1"
        "中华人民共和国主席、全国人民代表大会常务委员会委员长、国务院总理、中央军事委员会主席"
     methods := [.literal]
     conclusion := "按职务核对逝者身份。"
     scopeNote := "第一项，不从机关身份推定任职。" },
   [.president, .chair, .premier, .militaryChair]⟩

@[legal_model] def officesTerms : LegalModel.EnumerationMapping offices where
  entries := [("中华人民共和国主席", [.president]),
              ("全国人民代表大会常务委员会委员长", [.chair]),
              ("国务院总理", [.premier]),
              ("中央军事委员会主席", [.militaryChair])]

@[legal_model, legal_organization_use] def officesRefs : OrganizationReferences officesTerms :=
  ⟨fun
    | .president => some (.organization presidencyOrgId)
    | _ => none⟩

@[legal_model] structure Person where
  deceased : FactStatus
  office : Office → FactStatus
  consultativeChair : FactStatus
  contributionChina : FactStatus
  contributionPeace : FactStatus
  contributionProgress : FactStatus

/-- 首项输出第一、二项，次项输出第三、四项。同一人士可有多个依据。 -/
@[legal_model] def mourning : LegalModel (Person → FactStatus × FactStatus) :=
  ⟨{ source := offices.reading.source.atPosition 15 "1" "下列人士逝世，下半旗志哀："
     methods := [.literal, .systematic]
     supporting := [⟨offices.reading.source, .relatedProvision, "第一项职务。"⟩,
       ⟨offices.reading.source.atPosition 15 "1.2" "中国人民政治协商会议全国委员会主席", .relatedProvision, "第二项。"⟩,
       ⟨offices.reading.source.atPosition 15 "1.3" "对中华人民共和国作出杰出贡献的人", .relatedProvision, "第三项。"⟩,
       ⟨offices.reading.source.atPosition 15 "1.4" "对世界和平或者人类进步事业作出杰出贡献的人", .relatedProvision, "第四项。"⟩]
     conclusion := "逝世为共同条件，按第三款涉及的项别分组。"
     scopeNote := "只查依据，不表示已作决定。"
     externalFacts := ["逝世、所任职务与各方面杰出贡献分别核定。"] },
   fun p => (p.deceased.and ((anyOf offices.expected p.office).or p.consultativeChair),
     p.deceased.and (p.contributionChina.or (p.contributionPeace.or p.contributionProgress)))⟩

theorem mourning_grounds (p : Person) :
    ((mourning.expected p).1 = .established ↔ p.deceased = .established ∧
      ((∃ x ∈ offices.expected, p.office x = .established) ∨ p.consultativeChair = .established)) ∧
    ((mourning.expected p).2 = .established ↔ p.deceased = .established ∧
      (p.contributionChina = .established ∨ p.contributionPeace = .established ∨
       p.contributionProgress = .established)) := by
  simp only [mourning, FactStatus.and_eq_established_iff, either, found, and_self]

@[legal_model, legal_non_action] inductive Incident where
  | disaster | health | other
  deriving DecidableEq

@[legal_model] def incidents : LegalModel (List Incident) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 15 "2"
        "严重自然灾害、突发公共卫生事件以及其他不幸事件"
     methods := [.literal]
     conclusion := "保留其他不幸事件。"
     scopeNote := "一次只查同一事件。" },
   [.disaster, .health, .other]⟩

@[legal_model] def incidentsTerms : LegalModel.EnumerationMapping incidents where
  entries := [("严重自然灾害", [.disaster]),
              ("突发公共卫生事件", [.health]),
              ("其他不幸事件", [.other])]

@[legal_model] def occasion : LegalModel (FactStatus → (Incident → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := incidents.reading.source.atPosition 15 "2"
       "举行国家公祭仪式或者发生严重自然灾害、突发公共卫生事件以及其他不幸事件造成特别重大伤亡的，可以在全国范围内下半旗志哀，也可以在部分地区或者特定场所下半旗志哀。"
     methods := [.literal]
     conclusion := "国家公祭独立成立，事件组须由该事件造成特别重大伤亡。"
     scopeNote := "只查可下半旗的事由，不选定范围。"
     externalFacts := ["公祭、事件性质及所致伤亡程度。"] },
   fun memorial event casualties => memorial.or ((anyOf incidents.expected event).and casualties)⟩

theorem memorial_or_casualties (m c : FactStatus) (e : Incident → FactStatus) :
    occasion.expected m e c = .established ↔ m = .established ∨
      (∃ x ∈ incidents.expected, e x = .established) ∧ c = .established := by
  simp only [occasion, either, FactStatus.and_eq_established_iff, found]

@[legal_model, legal_non_action] inductive Reporter where
  | department | provincial
  deriving DecidableEq

@[legal_model] def reporters : LegalModel (List Reporter) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 15 "3"
        "国务院有关部门或者省、自治区、直辖市人民政府"
     methods := [.literal]
     conclusion := "省级三类人民政府共用同一报请地位。"
     scopeNote := "部门须为有关部门。" },
   [.department, .provincial]⟩

@[legal_model] def reportersTerms : LegalModel.EnumerationMapping reporters where
  entries := [("国务院有关部门", [.department]),
              ("省、自治区、直辖市人民政府", [.provincial])]

@[legal_model, legal_organization_use] def reportersRefs : OrganizationReferences reportersTerms :=
  ⟨fun
    | .provincial => some (.organizationType Constitution.LocalOrgans.localGovernmentType)
    | .department => some (.organizationType Constitution.StateCouncil.councilDepartmentType)⟩

@[legal_model] def decisionMaker : LegalModel (List OrgId) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 15 "3"
        "报国务院决定"
     methods := [.literal]
     conclusion := "报请的决定机关为国务院。"
     scopeNote := "限第三款报请事项。" },
   [stateCouncilOrgId]⟩

@[legal_model] def decisionMakerTerms : LegalModel.EnumerationMapping decisionMaker where
  entries := [("国务院", [stateCouncilOrgId])]

@[legal_model, legal_organization_use] def decisionMakerRefs : OrganizationReferences decisionMakerTerms :=
  ⟨fun id => some (.organization id)⟩

@[legal_model] structure Procedure where
  reported : Reporter → FactStatus
  /-- 就同一事由作出肯定决定，先报后决的次序另核。 -/
  approved : OrgId → FactStatus
  /-- 仅比较文书先后，报请者资格和决定内容不由此推定。 -/
  inOrder : FactStatus

@[legal_model] def approval : LegalModel (FactStatus → FactStatus → Procedure → FactStatus) :=
  ⟨{ source := reporters.reading.source.atPosition 15 "3"
       "依照本条第一款第三项、第四项和第二款的规定下半旗，由国务院有关部门或者省、自治区、直辖市人民政府报国务院决定。"
     methods := [.literal, .systematic]
     supporting := [⟨mourning.reading.source, .relatedProvision, "贡献事由取第二个输出。"⟩,
       ⟨occasion.reading.source, .relatedProvision, "公祭或事件事由。"⟩]
     conclusion := "所列事由须核报请主体、国务院肯定决定与报决次序。"
     scopeNote := "只问第三款路径是否具备，不排除第一、二项独立依据。"
     externalFacts := ["所依贡献或公祭事件事由、实际报请与决定记录。"] },
   fun contribution event r => (contribution.or event).and
     ((anyOf reporters.expected r.reported).and
       ((anyOf decisionMaker.expected r.approved).and r.inOrder))⟩

theorem approval_iff (c e : FactStatus) (r : Procedure) :
    approval.expected c e r = .established ↔
      (c = .established ∨ e = .established) ∧
      (r.reported .department = .established ∨ r.reported .provincial = .established) ∧
      r.approved stateCouncilOrgId = .established ∧ r.inOrder = .established := by
  simp [approval, reporters, decisionMaker, FactStatus.and_eq_established_iff, either, found]

@[legal_model] def schedule : LegalModel (FactStatus → (OrgId → FactStatus) → FactStatus) :=
  ⟨{ source := reporters.reading.source.atPosition 15 "4"
       "依照本条规定下半旗的日期和场所，由国家成立的治丧机构或者国务院决定。"
     methods := [.literal]
     conclusion := "两类决定主体择一即可，每一输入均指决定了日期和场所。"
     scopeNote := "不代替第三款决定，分由不同主体决定两事项的证据留待核定。" },
   fun funeralBody decided => funeralBody.or (decided stateCouncilOrgId)⟩

/-- 治丧机构或国务院任一决定即可确定下半旗日期和场所。 -/
theorem schedule_status (body : FactStatus) (decision : OrgId → FactStatus) :
    schedule.expected body decision =
      if body = .established ∨ decision stateCouncilOrgId = .established then .established
      else if body = .negated ∧ decision stateCouncilOrgId = .negated then .negated else .undetermined := by
  simp only [schedule]
  cases body <;> cases decision stateCouncilOrgId <;> decide

theorem schedule_without_approval (r : Procedure) (h : r.approved stateCouncilOrgId = .negated)
    (d : OrgId → FactStatus) (c e : FactStatus) :
    schedule.expected .established d = .established ∧ approval.expected c e r = .negated := by
  change _ ∧ (c.or e).and ((anyOf reporters.expected r.reported).and
    (((r.approved stateCouncilOrgId).or .negated).and r.inOrder)) = _
  rw [h]
  cases c.or e <;> cases anyOf reporters.expected r.reported <;> exact ⟨rfl, rfl⟩

/-! ## 覆盖许可不沿用全部下半旗事由。 -/
@[legal_model, legal_non_action] inductive ObjectKind where
  | body | coffin | urn
  deriving DecidableEq

@[legal_model] def objects : LegalModel (List ObjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 16 "1"
        "遗体、灵柩或者骨灰盒"
     methods := [.literal]
     conclusion := "只查逝者本人的三种对象。"
     scopeNote := "不含其他物品。" },
   [.body, .coffin, .urn]⟩

@[legal_model] def objectsTerms : LegalModel.EnumerationMapping objects where
  entries := [("遗体", [.body]),
              ("灵柩", [.coffin]),
              ("骨灰盒", [.urn])]

@[legal_model] structure Ceremony where
  person : Person
  martyr : FactStatus
  designatedOther : FactStatus
  memorial : FactStatus
  target : ObjectKind → FactStatus

@[legal_model] def covering : LegalModel (Ceremony → FactStatus) :=
  ⟨{ source := objects.reading.source.atPosition 16 "1"
       "下列人士逝世，举行哀悼仪式时，其遗体、灵柩或者骨灰盒可以覆盖国旗："
     methods := [.literal, .systematic]
     supporting := [⟨objects.reading.source.atPosition 16 "1.1" "本法第十五条第一款第一项至第三项规定的人士", .relatedProvision, "转致止于第三项。"⟩,
       ⟨objects.reading.source.atPosition 16 "1.2" "烈士", .relatedProvision, "独立资格。"⟩,
       ⟨objects.reading.source.atPosition 16 "1.3" "国家规定的其他人士", .relatedProvision, "须有国家规定。"⟩,
       ⟨mourning.reading.source, .relatedProvision, "复用职务组，贡献只取对中国的贡献。"⟩]
     conclusion := "资格、逝世、哀悼仪式和覆盖对象须同时符合，不要求已有下半旗决定。"
     scopeNote := "只查本款许可条件，另查使用禁令。"
     externalFacts := ["烈士、国家另定资格、仪式和对象归属。"] },
   fun c => c.memorial.and ((anyOf objects.expected c.target).and
     ((mourning.expected c.person).1.or (c.person.deceased.and
       (c.person.contributionChina.or (c.martyr.or c.designatedOther)))))⟩

theorem covering_iff (c : Ceremony) :
    covering.expected c = .established ↔ c.memorial = .established ∧
      (∃ x ∈ objects.expected, c.target x = .established) ∧ c.person.deceased = .established ∧
      ((∃ x ∈ offices.expected, c.person.office x = .established) ∨
       c.person.consultativeChair = .established ∨ c.person.contributionChina = .established ∨
       c.martyr = .established ∨ c.designatedOther = .established) := by
  simp only [covering, either, FactStatus.and_eq_established_iff, found, (mourning_grounds c.person).1,
    ← and_or_left, or_assoc]

/-- 即使有第四项贡献，也须另查烈士等独立资格。 -/
theorem fourth_item (martyr other : FactStatus) :
    let p : Person := ⟨.established, fun _ => .negated, .negated, .negated, .established, .negated⟩
    (mourning.expected p).2 = .established ∧
    covering.expected ⟨p, martyr, other, .established,
      fun x => if x = .urn then .established else .negated⟩ = martyr.or other := by
  cases martyr <;> cases other <;> decide

/-! ## 与其他旗帜同时升挂与下半旗操作。 -/
@[legal_model, legal_non_action] inductive Position where
  | central | higher | prominent
  deriving DecidableEq

@[legal_model] def positions : LegalModel (List Position) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 17 "3"
        "中心、较高或者突出的位置"
     methods := [.literal]
     conclusion := "三种位置择一。"
     scopeNote := "限同时升挂。" },
   [.central, .higher, .prominent]⟩

@[legal_model] def positionsTerms : LegalModel.EnumerationMapping positions where
  entries := [("中心", [.central]),
              ("较高", [.higher]),
              ("突出", [.prominent])]

@[legal_model] def placement : LegalModel (FactStatus → (Position → FactStatus) → FactStatus) :=
  ⟨{ source := positions.reading.source.atPosition 17 "3"
       "国旗与其他旗帜同时升挂时，应当将国旗置于中心、较高或者突出的位置。"
     methods := [.literal]
     conclusion := "同时升挂已确认时才评价位置是否符合本款。"
     scopeNote := "不裁断外事活动特别要求或列队次序。" },
   fun simultaneous atPlace => match simultaneous with
     | .established => anyOf positions.expected atPlace
     | _ => .undetermined⟩

/-- 同时升挂确认后核中心、较高或突出位置，否则不评价该款。 -/
theorem placement_status (together : FactStatus) (place : Position → FactStatus) :
    placement.expected together place =
      if together = .established then FactStatus.any [place .central, place .higher, place .prominent]
      else .undetermined := by
  cases together <;> rfl

theorem placement_iff (s : FactStatus) (f : Position → FactStatus) :
    placement.expected s f = .established ↔ s = .established ∧
      (f .central = .established ∨ f .higher = .established ∨ f .prominent = .established) := by
  cases s <;> simp [placement, positions, found]

/-- 一组同单位整数读数（杆长、旗顶距杆顶距离）。缺测、零杆长、超长不作有效测量。 -/
@[legal_model] def third : LegalModel (Option (Nat × Nat) → FactStatus) :=
  ⟨{ source := positions.reading.source.atPosition 18 "2" "旗顶与杆顶之间的距离为旗杆全长的三分之一处"
     methods := [.literal]
     conclusion := "按精确等式检验，无取整容差。"
     assumptions := ["读数可换算到同一细分单位，要求正杆长且距离不大于杆长。"]
     scopeNote := "只查停留位置，不从位置推断程序。" },
   fun reading => match reading with
     | none => .undetermined
     | some (length, gap) =>
       if length = 0 ∨ gap > length then .undetermined
       else .ofBool (decide (3 * gap = length))⟩

@[legal_model] def sequenceCheck :
    LegalModel (FactStatus → Option (Nat × Nat) → FactStatus → FactStatus) :=
  ⟨{ source := third.reading.source.atPosition 18 "2"
       "下半旗时，应当先将国旗升至杆顶，然后降至旗顶与杆顶之间的距离为旗杆全长的三分之一处；降下时，应当先将国旗升至杆顶，然后再降下。"
     methods := [.literal]
     conclusion := "完整操作中两次降旗之前都须先到杆顶。"
     scopeNote := "限已结束的下半旗全过程。"
     externalFacts := ["首次先到顶再下调、停留位置读数、最终先回顶再降下。"] },
   fun first reading last => first.and ((third.expected reading).and last)⟩

theorem sequence_iff (a b : FactStatus) (l g : Nat) :
    sequenceCheck.expected a (some (l,g)) b = .established ↔
      a = .established ∧ 0 < l ∧ 3 * g = l ∧ b = .established := by
  simp only [sequenceCheck, FactStatus.and_eq_established_iff, third]
  split <;> simp [FactStatus.ofBool] <;> grind

theorem invalid_measurement (l g : Nat) :
    third.expected (some (l,g)) = .undetermined ↔ l = 0 ∨ g > l := by
  simp only [third]
  split <;> rename_i h
  · exact iff_of_true rfl h
  · cases decide (3*g = l) <;> simp [FactStatus.ofBool, h]

theorem missing_measurement (a b : FactStatus) :
    sequenceCheck.expected a none b =
      if a = .negated ∨ b = .negated then .negated else .undetermined := by
  cases a <;> cases b <;> decide

theorem third_neighbors (k : Nat) (h : 0 < k) :
    third.expected (some (3*k,k-1)) = .negated ∧
    third.expected (some (3*k,k)) = .established ∧
    third.expected (some (3*k,k+1)) = .negated := by
  simp [third, show 3*k ≠ 0 by omega, show ¬ k-1 > 3*k by omega, show ¬ k > 3*k by omega,
    show ¬ k+1 > 3*k by omega, show 3*(k-1) ≠ 3*k by omega, show 3*(k+1) ≠ 3*k by omega, FactStatus.ofBool]

example : sequenceCheck.expected .established (some (9,3)) .negated = .negated ∧
    sequenceCheck.expected .established (some (9,3)) .established = .established := by decide

/-! ## 禁用条件与责任依据分开。 -/
@[legal_model, legal_non_action] inductive Defect where
  | damaged | soiled | faded | nonstandard
  deriving DecidableEq

@[legal_model] def defects : LegalModel (List Defect) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 19 "1"
        "破损、污损、褪色或者不合规格的国旗"
     methods := [.literal]
     conclusion := "任一状态足够。"
     scopeNote := "限实物国旗。" },
   [.damaged, .soiled, .faded, .nonstandard]⟩

@[legal_model] def defectsTerms : LegalModel.EnumerationMapping defects where
  entries := [("破损", [.damaged]),
              ("污损", [.soiled]),
              ("褪色", [.faded]),
              ("不合规格", [.nonstandard])]

@[legal_model] def forbiddenFlag :
    LegalModel ((Defect → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := defects.reading.source.atPosition 19 "1"
       "不得升挂或者使用破损、污损、褪色或者不合规格的国旗，不得倒挂、倒插或者以其他有损国旗尊严的方式升挂、使用国旗。"
     methods := [.literal]
     conclusion := "旗面等状态与使用方式独立触发禁令。"
     scopeNote := "给定拟升挂或使用的实物国旗，判断该方案是否被禁止。"
     externalFacts := ["国旗状态、倒挂、倒插、其他有损尊严方式。"] },
   fun f inverted reversed other => (anyOf defects.expected f).or (inverted.or (reversed.or other))⟩

theorem flag_ban_iff (f : Defect → FactStatus) (i r o : FactStatus) :
    forbiddenFlag.expected f i r o = .established ↔
      (f .damaged = .established ∨ f .soiled = .established ∨
       f .faded = .established ∨ f .nonstandard = .established) ∨
      i = .established ∨ r = .established ∨ o = .established := by
  simp [forbiddenFlag, defects, either, found]

@[legal_model, legal_non_action] inductive Purpose where
  | trademark | patentedDesign | commercialAd
  deriving DecidableEq

@[legal_model] def purposes : LegalModel (List Purpose) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 20 "1"
        "商标、授予专利权的外观设计和商业广告"
     methods := [.literal]
     conclusion := "三项分别禁止，广告以商业性为限。"
     scopeNote := "仅本句明列用途。" },
   [.trademark, .patentedDesign, .commercialAd]⟩

@[legal_model] def purposesTerms : LegalModel.EnumerationMapping purposes where
  entries := [("商标", [.trademark]),
              ("授予专利权的外观设计", [.patentedDesign]),
              ("商业广告", [.commercialAd])]

@[legal_model] def forbiddenUse :
    LegalModel ((Purpose → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := purposes.reading.source.atPosition 20 "1"
       "国旗及其图案不得用作商标、授予专利权的外观设计和商业广告，不得用于私人丧事活动等不适宜的情形。"
     methods := [.literal]
     conclusion := "实物与图案同受限制，私人丧事活动之外保留其他不适宜情形。"
     scopeNote := "给定国旗或其图案的用途，不判断其他标识。"
     externalFacts := ["用途、是否私人丧事、其他不适宜情形。"] },
   fun f privateFuneral other => (anyOf purposes.expected f).or (privateFuneral.or other)⟩

theorem use_ban_iff (f : Purpose → FactStatus) (p o : FactStatus) :
    forbiddenUse.expected f p o = .established ↔
      (f .trademark = .established ∨ f .patentedDesign = .established ∨
       f .commercialAd = .established) ∨ p = .established ∨ o = .established := by
  simp [forbiddenUse, purposes, either, found]

/-- 同一覆盖方案分别查许可条件和禁令。两者同时成立时不自动择一。 -/
@[legal_model] def funeralCheck : LegalModel (Ceremony → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := forbiddenUse.reading.source
     methods := [.systematic]
     supporting := [⟨covering.reading.source, .relatedProvision, "哀悼仪式中的覆盖许可。"⟩]
     conclusion := "只在许可条件成立且无本条所查丧事等禁因时肯定，两者同时成立留待复核。"
     scopeNote := "仅检验非商标、非专利外观设计、非商业广告的覆盖方案，不判国旗本身状态。" },
   fun c p o =>
     let permit := covering.expected c
     let ban := forbiddenUse.expected (fun _ => .negated) p o
     if permit = .established ∧ ban = .established then .undetermined
     else permit.and ban.not⟩

/-- 覆盖许可与丧事禁令同时成立时待核，否则须有许可且排除禁用。 -/
theorem funeralCheck_status (c : Ceremony) (privateUse other : FactStatus) :
    funeralCheck.expected c privateUse other =
      let ban := privateUse.or other
      match covering.expected c with
      | .negated => .negated
      | .established => if ban = .negated then .established else .undetermined
      | .undetermined => if ban = .established then .negated else .undetermined := by
  have clear (p o : FactStatus) :
      forbiddenUse.expected (fun _ => .negated) p o = p.or o := by
    cases p <;> cases o <;> rfl
  simp only [funeralCheck, clear]
  cases covering.expected c <;> cases privateUse.or other <;> decide

theorem funeral_overlap (c : Ceremony) (h : covering.expected c = .established) :
    funeralCheck.expected c .negated .negated = .established ∧
    funeralCheck.expected c .established .negated = .undetermined ∧
    funeralCheck.expected c .undetermined .negated = .undetermined := by
  simp only [funeralCheck, h]
  decide

example : covering.expected
    ⟨⟨.established, fun _ => .negated, .negated, .negated, .established, .negated⟩,
      .established, .negated, .established, fun x => if x = .body then .established else .negated⟩
    = .established := by decide

@[legal_model, legal_action] inductive Means where
  | burn | destroy | scribble | defile | trample
  deriving DecidableEq

@[legal_model] def means : LegalModel (List Means) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 23 "1"
        "焚烧、毁损、涂划、玷污、践踏"
     methods := [.literal]
     conclusion := "列举的是行为方式，尚须核侮辱性质。"
     scopeNote := "其他方式另核。" },
   [.burn, .destroy, .scribble, .defile, .trample]⟩

@[legal_model] def meansTerms : LegalModel.EnumerationMapping means where
  entries := [("焚烧", [.burn]),
              ("毁损", [.destroy]),
              ("涂划", [.scribble]),
              ("玷污", [.defile]),
              ("践踏", [.trample])]

@[legal_model] def meansActions : LegalModel (Means → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := means.reading.source
     methods := [.literal]
     conclusion := "共享词汇只表示实施行为，具体方式由本条区分。"
     scopeNote := "不据行为类型推定故意。" }, fun _ => [.conduct]⟩

@[legal_model] def detaining : LegalModel (List OrgType) :=
  ⟨{ source := .inEdition ⟨"cn_02_018", "2020-10-17"⟩ 23 "1"
        "公安机关"
     methods := [.literal]
     conclusion := "拘留主体限定为公安机关。"
     scopeNote := "不判断个案管辖。" },
   [publicSecurityType]⟩

@[legal_model] def detainingTerms : LegalModel.EnumerationMapping detaining where
  entries := [("公安机关", [publicSecurityType])]

@[legal_model, legal_organization_use] def detainingRefs : OrganizationReferences detainingTerms :=
  ⟨fun t => some (.organizationType t)⟩

@[legal_model] structure Conduct where
  publicPlace : FactStatus
  intentional : FactStatus
  insultsNationalFlag : FactStatus
  specified : Means → FactStatus
  otherMeans : FactStatus

@[legal_model] def common : LegalModel (Conduct → FactStatus) :=
  ⟨{ source := means.reading.source.atPosition 23 "1"
       "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国旗的"
     methods := [.literal]
     conclusion := "公共场合、故意、侮辱国旗和相应方式须同时核实。"
     scopeNote := "其他方式另核，禁用国旗不当然满足这些条件。" },
   fun c => c.publicPlace.and (c.intentional.and (c.insultsNationalFlag.and
     ((anyOf means.expected c.specified).or c.otherMeans)))⟩

theorem common_iff (c : Conduct) :
    common.expected c = .established ↔ c.publicPlace = .established ∧
      c.intentional = .established ∧ c.insultsNationalFlag = .established ∧
      ((∃ x ∈ means.expected, c.specified x = .established) ∨ c.otherMeans = .established) := by
  simp only [common, FactStatus.and_eq_established_iff, either, found]

/-- 共同条件已核实时依次输出刑责转致、较轻分支。 -/
@[legal_model] def routes : LegalModel (Conduct → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := means.reading.source.atPosition 23 "1"
       "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国旗的，依法追究刑事责任；情节较轻的，由公安机关处以十五日以下拘留。"
     methods := [.literal]
     conclusion := "将较轻作为分流条件，非较轻转查刑责。"
     scopeNote := "不判有罪、免责或实际处罚。"
     externalFacts := ["情节是否较轻。"] },
   fun c light => match common.expected c with
     | .established => (light.not, light)
     | _ => (.undetermined, .undetermined)⟩

theorem route_split (c : Conduct) (h : common.expected c = .established) :
    routes.expected c .negated = (.established, .negated) ∧
    routes.expected c .established = (.negated, .established) ∧
    routes.expected c .undetermined = (.undetermined, .undetermined) := by
  simp [routes, h, FactStatus.not]

theorem faded_without_intent (c : Conduct) (h : c.intentional = .negated) (l : FactStatus) :
    forbiddenFlag.expected (fun x => if x = .faded then .established else .negated)
      .negated .negated .negated = .established ∧
    routes.expected c l = (.undetermined, .undetermined) := by
  constructor
  · decide
  · have hn : common.expected c ≠ .established := by simp [common_iff, h]
    cases he : common.expected c <;> first | contradiction | simp [routes, he]

@[legal_model] def detentionLimit : LegalModel (OrgType → Option Nat → FactStatus) :=
  ⟨{ source := means.reading.source.atPosition 23 "1" "情节较轻的，由公安机关处以十五日以下拘留。"
     methods := [.literal]
     conclusion := "以下含十五日，仅检验拟拘留日数上限。"
     assumptions := ["零日不构成可核的正日数方案。"]
     scopeNote := "限较轻分支，不设法定下限，不判断其他处罚条件。" },
   fun issuer days => match days with
     | none => .undetermined
     | some n => if issuer ∈ detaining.expected ∧ n ≠ 0 then .ofBool (decide (n ≤ 15))
                 else .undetermined⟩

theorem detention_iff (t : OrgType) (n : Nat) :
    detentionLimit.expected t (some n) = .established ↔
      t = publicSecurityType ∧ n ≠ 0 ∧ n ≤ 15 := by
  simp [detentionLimit, detaining, FactStatus.ofBool]
  split <;> simp_all <;> grind

theorem detention_missing (t : OrgType) (d : Option Nat) :
    detentionLimit.expected t d = .undetermined ↔
      t ≠ publicSecurityType ∨ d = none ∨ d = some 0 := by
  cases d with
  | none => simp [detentionLimit]
  | some n =>
    by_cases ht : t = publicSecurityType
    · subst t
      cases n with
      | zero => simp [detentionLimit, detaining]
      | succ k =>
        simp only [detentionLimit, detaining, List.mem_singleton, ne_eq,
          Nat.succ_ne_zero, not_false_eq_true, and_self, ite_true]
        cases decide (k.succ ≤ 15) <;> simp [FactStatus.ofBool]
    · simp [detentionLimit, detaining, ht]

theorem detention_edges (t : OrgType) :
    let result := fun d => detentionLimit.expected t (some d)
    (result 14, result 15, result 16) =
      if t = publicSecurityType then (.established, .established, .negated)
      else (.undetermined, .undetermined, .undetermined) := by
  by_cases h : t = publicSecurityType
  · subst t
    decide
  · simp [detentionLimit, detaining, h]

-- 同一报请程序改为决定内容未核、次序颠倒或由非国务院机关作出决定。
example :
    let report := fun x : Reporter => if x = .provincial then FactStatus.established else .negated
    let byCouncil := fun id : OrgId => if id = stateCouncilOrgId then FactStatus.established else .negated
    let check := approval.expected .negated .established
    check ⟨report, byCouncil, .established⟩ = .established ∧
    check ⟨report, fun _ => .undetermined, .established⟩ = .undetermined ∧
    check ⟨report, byCouncil, .negated⟩ = .negated ∧
    check ⟨report, fun id => if id = npcscOrgId then .established else .negated,
      .established⟩ = .negated := by decide

example :
    let event := fun i : Incident => if i = .health then FactStatus.established else .negated
    occasion.expected .negated event .undetermined = .undetermined ∧
    occasion.expected .negated event .negated = .negated ∧
    occasion.expected .established event .negated = .established ∧
    forbiddenUse.expected (fun x => if x = .commercialAd then .established else .negated)
      .negated .negated = .established ∧
    forbiddenUse.expected (fun _ => .negated) .negated .undetermined = .undetermined := by decide

-- 逐组核对条号与引据，避免计算未变却把依据移到相邻条。
example :
    [landmarks.reading, central.reading, ports.reading, dailyBasis.reading].all
      (fun r => r.source.provision.article == 5) = true ∧
    [offices.reading, mourning.reading, incidents.reading, occasion.reading,
     reporters.reading, decisionMaker.reading, approval.reading, schedule.reading].all
      (fun r => r.source.provision.article == 15) = true ∧
    [objects.reading, covering.reading, positions.reading, placement.reading,
     third.reading, sequenceCheck.reading, defects.reading, forbiddenFlag.reading,
     purposes.reading, forbiddenUse.reading, means.reading, detaining.reading, common.reading,
     routes.reading, detentionLimit.reading].map (fun r => r.source.provision.article) =
      [16,16,17,17,18,18,19,19,20,20,23,23,23,23,23] := by decide

example :
    dailyBasis.reading.supporting.map (fun s => s.source.provision.article) = [5,5,5,5,5,5] ∧
    mourning.reading.supporting.map (fun s => s.source.provision.article) = [15,15,15,15] ∧
    covering.reading.supporting.map (fun s => s.source.provision.article) = [16,16,16,15] := by decide

-- 确保机关引用在按词项查找时仍能返回已登记身份。
example :
    [.standing, .council, .military, .supervision, .court, .procuratorate].map centralRefs.referent =
      [npcscOrgId, stateCouncilOrgId, centralMilitaryCommissionOrgId, nationalSupervisionCommissionOrgId,
       supremeCourtOrgId, supremeProcuratorateOrgId].map (fun id => some (.organization id)) ∧
    officesRefs.referent .president = some (.organization presidencyOrgId) ∧
    reportersRefs.referent .provincial = some (.organizationType Constitution.LocalOrgans.localGovernmentType) ∧
    reportersRefs.referent .department = some (.organizationType Constitution.StateCouncil.councilDepartmentType) ∧
    decisionMakerRefs.referent stateCouncilOrgId = some (.organization stateCouncilOrgId) ∧
    detainingRefs.referent publicSecurityType = some (.organizationType publicSecurityType) := by decide

example : centralRefs.referent .party =
    some (.organization Constitution.HistoricalCentralInstitutions.partyCentralCommittee) := by decide

/-! ## 补全第16条第2款、第17条第1/2/4款、第18条第1款与第19条第2款规则 -/

/-- 第16条第2款：覆盖国旗时不得触及地面，仪式结束后应当收回保存。 -/
@[legal_model] def coveringHandling :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 16) "2"
    "覆盖国旗时，国旗不得触及地面，仪式结束后应当将国旗收回保存。").literalModel
    "依次核验覆盖国旗时是否避免触地，以及仪式结束后是否收回保存。"
    "限第16条第2款。"
    (fun duringCovering touchesGround afterCeremony recoveredAndPreserved =>
      let noGround := match duringCovering with
        | .established => touchesGround.not
        | _ => .undetermined
      let recoverOk := match duringCovering.and afterCeremony with
        | .established => recoveredAndPreserved
        | _ => .undetermined
      (noGround, recoverOk))

theorem coveringHandling_iff (c g e r : FactStatus) :
    ((coveringHandling.expected c g e r).1 = .established ↔
      c = .established ∧ g = .negated) ∧
    ((coveringHandling.expected c g e r).2 = .established ↔
      c = .established ∧ e = .established ∧ r = .established) := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  constructor
  · cases c <;> simp [coveringHandling, LawSource.SourceText.literalModel, LegalModel.literal, hn]
  · cases c <;> cases e <;>
      simp [coveringHandling, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and]

/-- 第17条第1款：升挂国旗应当置于显著位置。 -/
@[legal_model] def prominentDisplay : LegalModel (FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 17) "1"
    "升挂国旗，应当将国旗置于显著的位置。").literalModel
    "升挂国旗时应当置于显著位置。" "限第17条第1款。"
    (fun displaying prominent => match displaying with
      | .established => prominent
      | _ => .undetermined)

theorem prominentDisplay_iff (d p : FactStatus) :
    prominentDisplay.expected d p = .established ↔ d = .established ∧ p = .established := by
  cases d <;> simp [prominentDisplay, LawSource.SourceText.literalModel, LegalModel.literal]

/-- 第17条第2款：列队举持国旗和其他旗帜行进时，国旗应当在其他旗帜之前。 -/
@[legal_model] def processionPrecedence : LegalModel (FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 17) "2"
    "列队举持国旗和其他旗帜行进时，国旗应当在其他旗帜之前。").literalModel
    "列队举持国旗和其他旗帜行进时，国旗须位于其他旗帜之前。" "限第17条第2款。"
    (fun marching inFront => match marching with
      | .established => inFront
      | _ => .undetermined)

theorem processionPrecedence_iff (m f : FactStatus) :
    processionPrecedence.expected m f = .established ↔ m = .established ∧ f = .established := by
  cases m <;> simp [processionPrecedence, LawSource.SourceText.literalModel, LegalModel.literal]

/-- 第17条第4款：外事活动同时升挂两个以上国家国旗时，按外交部规定或国际惯例升挂。 -/
@[legal_model] def foreignAffairsMultiFlag :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 17) "4"
    "在外事活动中同时升挂两个以上国家的国旗时，应当按照外交部的规定或者国际惯例升挂。").literalModel
    "外事活动同时升挂两国以上国旗时，须符合外交部规定或国际惯例之一。" "限第17条第4款。"
    (fun multiFlagForeign mfaRules intlCustom => match multiFlagForeign with
      | .established => mfaRules.or intlCustom
      | _ => .undetermined)

theorem foreignAffairsMultiFlag_iff (a r c : FactStatus) :
    foreignAffairsMultiFlag.expected a r c = .established ↔
      a = .established ∧ (r = .established ∨ c = .established) := by
  cases a <;> simp [foreignAffairsMultiFlag, LawSource.SourceText.literalModel, LegalModel.literal, either]

/-- 第18条第1款：直立旗杆升降国旗须徐徐升降、升起至杆顶、降下不落地。 -/
@[legal_model] structure UprightPoleFacts where
  uprightPole : FactStatus
  slowlyOperated : FactStatus
  raising : FactStatus
  reachedTop : FactStatus
  lowering : FactStatus
  touchedGround : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def uprightPoleHoistLower :
    LegalModel (UprightPoleFacts → FactStatus × FactStatus × FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 18) "1"
    "在直立的旗杆上升降国旗，应当徐徐升降。升起时，必须将国旗升至杆顶；降下时，不得使国旗落地。").literalModel
    "依次核验直立旗杆升降国旗是否徐徐升降、升起时是否升至杆顶以及降下时是否未使国旗落地。"
    "限第18条第1款。"
    (fun f =>
      let slowOk := match f.uprightPole with
        | .established => f.slowlyOperated
        | _ => .undetermined
      let topOk := match f.uprightPole.and f.raising with
        | .established => f.reachedTop
        | _ => .undetermined
      let groundOk := match f.uprightPole.and f.lowering with
        | .established => f.touchedGround.not
        | _ => .undetermined
      (slowOk, topOk, groundOk))

theorem uprightPoleHoistLower_iff (f : UprightPoleFacts) :
    ((uprightPoleHoistLower.expected f).1 = .established ↔
      f.uprightPole = .established ∧ f.slowlyOperated = .established) ∧
    ((uprightPoleHoistLower.expected f).2.1 = .established ↔
      f.uprightPole = .established ∧ f.raising = .established ∧ f.reachedTop = .established) ∧
    ((uprightPoleHoistLower.expected f).2.2 = .established ↔
      f.uprightPole = .established ∧ f.lowering = .established ∧ f.touchedGround = .negated) := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  rcases f with ⟨u, s, r, t, l, g⟩
  refine ⟨?_, ?_, ?_⟩
  · cases u <;> simp [uprightPoleHoistLower, LawSource.SourceText.literalModel, LegalModel.literal]
  · cases u <;> cases r <;>
      simp [uprightPoleHoistLower, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and]
  · cases u <;> cases l <;>
      simp [uprightPoleHoistLower, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and, hn]

/-- 第19条第2款：禁止随意丢弃、不合规格国旗按国家规定收回处置及大型群众性活动后主办方收回妥善处置。 -/
@[legal_model] structure FlagDisposalFacts where
  casuallyDiscarded : FactStatus
  defectiveFlag : FactStatus
  disposedPerStateRules : FactStatus
  massEventEnded : FactStatus
  organizerRecoveredOrDisposed : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def flagDisposalAndRecovery :
    LegalModel (FlagDisposalFacts → FactStatus × FactStatus × FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 19) "2"
    "不得随意丢弃国旗。破损、污损、褪色或者不合规格的国旗应当按照国家有关规定收回、处置。大型群众性活动结束后，活动主办方应当收回或者妥善处置活动现场使用的国旗。").literalModel
    "依次核验是否未随意丢弃国旗、破损污损褪色或不合规格国旗是否按国家有关规定收回处置，以及大型群众性活动结束后主办方是否收回或妥善处置现场国旗。"
    "限第19条第2款。"
    (fun f =>
      let noDiscard := f.casuallyDiscarded.not
      let defectiveOk := match f.defectiveFlag with
        | .established => f.disposedPerStateRules
        | _ => .undetermined
      let massEventOk := match f.massEventEnded with
        | .established => f.organizerRecoveredOrDisposed
        | _ => .undetermined
      (noDiscard, defectiveOk, massEventOk))

theorem flagDisposalAndRecovery_iff (f : FlagDisposalFacts) :
    ((flagDisposalAndRecovery.expected f).1 = .established ↔ f.casuallyDiscarded = .negated) ∧
    ((flagDisposalAndRecovery.expected f).2.1 = .established ↔
      f.defectiveFlag = .established ∧ f.disposedPerStateRules = .established) ∧
    ((flagDisposalAndRecovery.expected f).2.2 = .established ↔
      f.massEventEnded = .established ∧ f.organizerRecoveredOrDisposed = .established) := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  rcases f with ⟨c, d, r, m, o⟩
  refine ⟨?_, ?_, ?_⟩
  · simp [flagDisposalAndRecovery, LawSource.SourceText.literalModel, LegalModel.literal, hn]
  · cases d <;> simp [flagDisposalAndRecovery, LawSource.SourceText.literalModel, LegalModel.literal]
  · cases m <;> simp [flagDisposalAndRecovery, LawSource.SourceText.literalModel, LegalModel.literal]

/-! ## 逐条机器核验投影（第5、15–20、23条） -/

@[legal_model, legal_non_action] inductive DisplayNormClause where
  | art5p1DailyLead
  | art5p2Cppcc
  | art5p2ForeignMinistry
  | art5p2EntryExit
  | art5p2EntryExitPorts
  | art5p2BorderCoastalPost
  | art15p1MourningLead
  | art15p1StateLeaders
  | art15p1CppccChair
  | art15p1ChinaContribution
  | art15p1WorldPeaceContribution
  | art15p2NationalMemorialOrDisaster
  | art15p3ApprovalReport
  | art15p4DateAndVenueDecision
  | art16p1CoveringLead
  | art16p1RefArt15Items1To3
  | art16p1Martyr
  | art16p1StateDesignatedOther
  | art16p2NotTouchGround
  | art16p2RecoverAndPreserve
  | art17p1ProminentPlace
  | art17p2ProcessionPrecedence
  | art17p3SimultaneousPlacement
  | art17p4ForeignAffairsMultiFlag
  | art18p1SlowlyHoistLower
  | art18p1RaiseToTop
  | art18p1LowerNotTouchGround
  | art18p2HalfStaffProcedure
  | art19p1ForbiddenFlagAndWay
  | art19p2NoCasualDiscard
  | art19p2DefectiveFlagDisposal
  | art19p2MassEventRecovery
  | art20p1ForbiddenPurposes
  | art23p1CriminalLiability
  | art23p1LighterDetention
  deriving DecidableEq, Repr

@[legal_model] def art5p1LeadModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 5) "1"
    "下列场所或者机构所在地，应当每日升挂国旗：").literalModel
    "核验第5条第1款每日升挂国旗导语。" "仅核对第5条第1款（子项原文另见 `landmarksTerms`、`centralTerms`、`portsTerms` 与 `art5p2ExtraMapping`）。"
    [.art5p1DailyLead]

@[legal_model] def art5p1LeadMapping : LegalModel.EnumerationMapping art5p1LeadModel :=
  art5p1LeadModel.mapSingleExplicit "下列场所或者机构所在地，应当每日升挂国旗：" [.art5p1DailyLead]

@[norm_projection] def art5p1LeadProjection : LegalModel.EnumerationProjection art5p1LeadModel :=
  art5p1LeadMapping.statement .duty
    "北京天安门广场、新华门；中国共产党中央委员会，全国人民代表大会常务委员会，国务院，中央军事委员会，中国共产党中央纪律检查委员会、国家监察委员会，最高人民法院，最高人民检察院；中国人民政治协商会议全国委员会；外交部；出境入境的机场、港口、火车站和其他边境口岸，边防海防哨所"
    (decode := art5p1LeadMapping.decodeExact "每日升挂国旗" "下列场所或者机构所在地，应当每日升挂国旗：")
    (proceduralTiming := some "每日")

/-- 补足第5条段位 `5/2`（全国政协、外交部、出境入境、边防海防哨所）逐字原文映射；上游 `S018.i_8` 将全国政协误标为 `.other` 且作“应当悬挂国旗的机构之一”，保持未投影。 -/
@[legal_model] def art5p2ExtraModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 5) "2"
    "中国人民政治协商会议全国委员会；\n（三）外交部；\n（四）出境入境的机场、港口、火车站和其他边境口岸，边防海防哨所。").literalModel
    "逐字映射第5条续行与第三、四项未由前述词项覆盖的部分（因上游 `S018.i_8` 语义失真，保持诚实未投影）。"
    "仅补足第5条段位 `5/2` 原文映射。"
    [.art5p2Cppcc, .art5p2ForeignMinistry, .art5p2EntryExit, .art5p2EntryExitPorts, .art5p2BorderCoastalPost]

@[legal_model] def art5p2ExtraMapping : LegalModel.EnumerationMapping art5p2ExtraModel :=
  art5p2ExtraModel.mapAtoms
    [("中国人民政治协商会议全国委员会", .art5p2Cppcc),
     ("外交部", .art5p2ForeignMinistry),
     ("出境入境的", .art5p2EntryExit),
     ("机场、港口、火车站和其他边境口岸", .art5p2EntryExitPorts),
     ("边防海防哨所", .art5p2BorderCoastalPost)]

/-- 第15条第1款上游 `S018.i_30` 截断全部四项且将法定下半旗误标为 `.permission`，保留逐字映射而不强行投影。 -/
@[legal_model] def art15p1ItemsModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 15) "1"
    "下列人士逝世，下半旗志哀：\n（一）中华人民共和国主席、全国人民代表大会常务委员会委员长、国务院总理、中央军事委员会主席；\n（二）中国人民政治协商会议全国委员会主席；\n（三）对中华人民共和国作出杰出贡献的人；\n（四）对世界和平或者人类进步事业作出杰出贡献的人。").literalModel
    "逐字映射第15条第1款导语及全部四项（因上游 `S018.i_30` 截断子项且误标 `.permission`，保持诚实未投影）。"
    "仅绑定第15条第1款。"
    [.art15p1MourningLead, .art15p1StateLeaders, .art15p1CppccChair, .art15p1ChinaContribution, .art15p1WorldPeaceContribution]

@[legal_model] def art15p1ItemsMapping : LegalModel.EnumerationMapping art15p1ItemsModel :=
  art15p1ItemsModel.mapAtoms
    [("下列人士逝世，下半旗志哀：", .art15p1MourningLead),
     ("中华人民共和国主席、全国人民代表大会常务委员会委员长、国务院总理、中央军事委员会主席", .art15p1StateLeaders),
     ("中国人民政治协商会议全国委员会主席", .art15p1CppccChair),
     ("对中华人民共和国作出杰出贡献的人", .art15p1ChinaContribution),
     ("对世界和平或者人类进步事业作出杰出贡献的人", .art15p1WorldPeaceContribution)]

@[legal_model] def art15p2NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 15) "2"
    "举行国家公祭仪式或者发生严重自然灾害、突发公共卫生事件以及其他不幸事件造成特别重大伤亡的，可以在全国范围内下半旗志哀，也可以在部分地区或者特定场所下半旗志哀。").literalModel
    "核验第15条第2款国家公祭与特别重大伤亡事件下半旗许可。" "仅核对第15条第2款。" [.art15p2NationalMemorialOrDisaster]

@[legal_model] def art15p2NormMapping : LegalModel.EnumerationMapping art15p2NormModel :=
  art15p2NormModel.mapSingleExplicit
    "举行国家公祭仪式或者发生严重自然灾害、突发公共卫生事件以及其他不幸事件造成特别重大伤亡的，可以在全国范围内下半旗志哀，也可以在部分地区或者特定场所下半旗志哀"
    [.art15p2NationalMemorialOrDisaster]

@[norm_projection] def art15p2NormProjection : LegalModel.EnumerationProjection art15p2NormModel :=
  art15p2NormMapping.statement .permission "国家"
    (decode := art15p2NormMapping.decodeExact
      "可以在全国范围内下半旗志哀，也可以在部分地区或者特定场所下半旗志哀"
      "举行国家公祭仪式或者发生严重自然灾害、突发公共卫生事件以及其他不幸事件造成特别重大伤亡的，可以在全国范围内下半旗志哀，也可以在部分地区或者特定场所下半旗志哀")
    (prerequisites := ["举行国家公祭仪式或者发生严重自然灾害、突发公共卫生事件以及其他不幸事件造成特别重大伤亡"])
    (territorialScope := some "全国范围内或部分地区或特定场所")
    (proceduralTiming := some "举行国家公祭仪式或者发生严重自然灾害、突发公共卫生事件以及其他不幸事件造成特别重大伤亡时")

@[legal_model] def art15p3NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 15) "3"
    "依照本条第一款第三项、第四项和第二款的规定下半旗，由国务院有关部门或者省、自治区、直辖市人民政府报国务院决定。").literalModel
    "核验第15条第3款报国务院决定程序。" "仅核对第15条第3款。" [.art15p3ApprovalReport]

@[legal_model] def art15p3NormMapping : LegalModel.EnumerationMapping art15p3NormModel :=
  art15p3NormModel.mapSingleExplicit
    "依照本条第一款第三项、第四项和第二款的规定下半旗，由国务院有关部门或者省、自治区、直辖市人民政府报国务院决定"
    [.art15p3ApprovalReport]

@[norm_projection] def art15p3NormProjection : LegalModel.EnumerationProjection art15p3NormModel :=
  art15p3NormMapping.statement .procedure "国务院有关部门或者省、自治区、直辖市人民政府"
    (decode := art15p3NormMapping.decodeExact
      "报国务院决定下半旗"
      "依照本条第一款第三项、第四项和第二款的规定下半旗，由国务院有关部门或者省、自治区、直辖市人民政府报国务院决定")
    (prerequisites := ["依照本条第一款第三项、第四项和第二款的规定下半旗"])
    (proceduralTiming := some "依照本条第一款第三项、第四项和第二款的规定下半旗时")

@[legal_model] def art15p4NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 15) "4"
    "依照本条规定下半旗的日期和场所，由国家成立的治丧机构或者国务院决定。").literalModel
    "核验第15条第4款下半旗日期和场所决定权。" "仅核对第15条第4款。" [.art15p4DateAndVenueDecision]

@[legal_model] def art15p4NormMapping : LegalModel.EnumerationMapping art15p4NormModel :=
  art15p4NormModel.mapSingleExplicit
    "依照本条规定下半旗的日期和场所，由国家成立的治丧机构或者国务院决定" [.art15p4DateAndVenueDecision]

@[norm_projection] def art15p4NormProjection : LegalModel.EnumerationProjection art15p4NormModel :=
  art15p4NormMapping.statement .authority "国家成立的治丧机构或者国务院"
    (decode := art15p4NormMapping.decodeExact
      "决定下半旗的日期和场所"
      "依照本条规定下半旗的日期和场所，由国家成立的治丧机构或者国务院决定")
    (prerequisites := ["依照本条规定下半旗"])
    (proceduralTiming := some "依照本条规定下半旗时")

/-- 第16条第1款上游 `S018.i_34` 截断三项人员名单且将主体归为“国家”，保留逐字映射而不强行投影。 -/
@[legal_model] def art16p1ItemsModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 16) "1"
    "下列人士逝世，举行哀悼仪式时，其遗体、灵柩或者骨灰盒可以覆盖国旗：\n（一）本法第十五条第一款第一项至第三项规定的人士；\n（二）烈士；\n（三）国家规定的其他人士。").literalModel
    "逐字映射第16条第1款导语及全部三项（因上游 `S018.i_34` 截断子项且主体失准，保持诚实未投影）。"
    "仅绑定第16条第1款。"
    [.art16p1CoveringLead, .art16p1RefArt15Items1To3, .art16p1Martyr, .art16p1StateDesignatedOther]

@[legal_model] def art16p1ItemsMapping : LegalModel.EnumerationMapping art16p1ItemsModel :=
  art16p1ItemsModel.mapAtoms
    [("下列人士逝世，举行哀悼仪式时，其遗体、灵柩或者骨灰盒可以覆盖国旗：", .art16p1CoveringLead),
     ("本法第十五条第一款第一项至第三项规定的人士", .art16p1RefArt15Items1To3),
     ("烈士", .art16p1Martyr),
     ("国家规定的其他人士", .art16p1StateDesignatedOther)]

@[legal_model] def art16p2BanModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 16) "2"
    "覆盖国旗时，国旗不得触及地面，仪式结束后应当将国旗收回保存。").literalModel
    "核验第16条第2款覆盖国旗时不得触及地面禁令。" "仅核对第16条第2款前段禁令。" [.art16p2NotTouchGround]

@[legal_model] def art16p2BanMapping : LegalModel.EnumerationMapping art16p2BanModel :=
  art16p2BanModel.mapSingleExplicit "覆盖国旗时，国旗不得触及地面" [.art16p2NotTouchGround]

@[norm_projection] def art16p2BanProjection : LegalModel.EnumerationProjection art16p2BanModel :=
  art16p2BanMapping.statement .prohibition "覆盖国旗的单位或个人"
    (decode := art16p2BanMapping.decodeExact "国旗不得触及地面" "覆盖国旗时，国旗不得触及地面")
    (prerequisites := ["覆盖国旗时"])
    (proceduralTiming := some "覆盖国旗时")

@[legal_model] def art16p2RecoverModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 16) "2"
    "仪式结束后应当将国旗收回保存。").literalModel
    "核验第16条第2款仪式结束后收回保存国旗义务。" "仅核对第16条第2款后段义务。" [.art16p2RecoverAndPreserve]

@[legal_model] def art16p2RecoverMapping : LegalModel.EnumerationMapping art16p2RecoverModel :=
  art16p2RecoverModel.mapSingleExplicit "仪式结束后应当将国旗收回保存" [.art16p2RecoverAndPreserve]

@[norm_projection] def art16p2RecoverProjection : LegalModel.EnumerationProjection art16p2RecoverModel :=
  art16p2RecoverMapping.statement .duty "覆盖国旗的单位或个人"
    (decode := art16p2RecoverMapping.decodeExact "仪式结束后应当将国旗收回保存" "仪式结束后应当将国旗收回保存")
    (prerequisites := ["覆盖国旗时"])
    (proceduralTiming := some "仪式结束后")

@[legal_model] def art17p1NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 17) "1"
    "升挂国旗，应当将国旗置于显著的位置。").literalModel
    "核验第17条第1款显著位置义务。" "仅核对第17条第1款。" [.art17p1ProminentPlace]

@[legal_model] def art17p1NormMapping : LegalModel.EnumerationMapping art17p1NormModel :=
  art17p1NormModel.mapSingleExplicit "升挂国旗，应当将国旗置于显著的位置" [.art17p1ProminentPlace]

@[norm_projection] def art17p1NormProjection : LegalModel.EnumerationProjection art17p1NormModel :=
  art17p1NormMapping.statement .duty "升挂国旗的单位"
    (decode := art17p1NormMapping.decodeExact "应当将国旗置于显著的位置" "升挂国旗，应当将国旗置于显著的位置")
    (prerequisites := ["升挂国旗"])
    (proceduralTiming := some "升挂国旗时")

@[legal_model] def art17p2NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 17) "2"
    "列队举持国旗和其他旗帜行进时，国旗应当在其他旗帜之前。").literalModel
    "核验第17条第2款列队行进国旗在前义务。" "仅核对第17条第2款。" [.art17p2ProcessionPrecedence]

@[legal_model] def art17p2NormMapping : LegalModel.EnumerationMapping art17p2NormModel :=
  art17p2NormModel.mapSingleExplicit "列队举持国旗和其他旗帜行进时，国旗应当在其他旗帜之前" [.art17p2ProcessionPrecedence]

@[norm_projection] def art17p2NormProjection : LegalModel.EnumerationProjection art17p2NormModel :=
  art17p2NormMapping.statement .duty "列队举持国旗和其他旗帜行进的单位"
    (decode := art17p2NormMapping.decodeExact
      "国旗应当在其他旗帜之前" "列队举持国旗和其他旗帜行进时，国旗应当在其他旗帜之前")
    (prerequisites := ["列队举持国旗和其他旗帜行进"])
    (proceduralTiming := some "列队举持国旗和其他旗帜行进时")

@[legal_model] def art17p3NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 17) "3"
    "国旗与其他旗帜同时升挂时，应当将国旗置于中心、较高或者突出的位置。").literalModel
    "核验第17条第3款同时升挂位置优先义务。" "仅核对第17条第3款。" [.art17p3SimultaneousPlacement]

@[legal_model] def art17p3NormMapping : LegalModel.EnumerationMapping art17p3NormModel :=
  art17p3NormModel.mapSingleExplicit
    "国旗与其他旗帜同时升挂时，应当将国旗置于中心、较高或者突出的位置" [.art17p3SimultaneousPlacement]

@[norm_projection] def art17p3NormProjection : LegalModel.EnumerationProjection art17p3NormModel :=
  art17p3NormMapping.statement .duty "升挂国旗的单位"
    (decode := art17p3NormMapping.decodeExact
      "应当将国旗置于中心、较高或者突出的位置"
      "国旗与其他旗帜同时升挂时，应当将国旗置于中心、较高或者突出的位置")
    (prerequisites := ["国旗与其他旗帜同时升挂"])
    (proceduralTiming := some "国旗与其他旗帜同时升挂时")

@[legal_model] def art17p4NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 17) "4"
    "在外事活动中同时升挂两个以上国家的国旗时，应当按照外交部的规定或者国际惯例升挂。").literalModel
    "核验第17条第4款外事活动多国国旗升挂义务。" "仅核对第17条第4款。" [.art17p4ForeignAffairsMultiFlag]

@[legal_model] def art17p4NormMapping : LegalModel.EnumerationMapping art17p4NormModel :=
  art17p4NormModel.mapSingleExplicit
    "在外事活动中同时升挂两个以上国家的国旗时，应当按照外交部的规定或者国际惯例升挂" [.art17p4ForeignAffairsMultiFlag]

@[norm_projection] def art17p4NormProjection : LegalModel.EnumerationProjection art17p4NormModel :=
  art17p4NormMapping.statement .duty "外事活动主办单位"
    (decode := art17p4NormMapping.decodeExact
      "应当按照外交部的规定或者国际惯例升挂国旗"
      "在外事活动中同时升挂两个以上国家的国旗时，应当按照外交部的规定或者国际惯例升挂")
    (prerequisites := ["在外事活动中同时升挂两个以上国家的国旗"])
    (proceduralTiming := some "外事活动中同时升挂两个以上国家的国旗时")

@[legal_model] def art18p1Rec0Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 18) "1"
    "在直立的旗杆上升降国旗，应当徐徐升降。").literalModel
    "核验第18条第1款徐徐升降义务。" "仅核对第18条第1款首句。" [.art18p1SlowlyHoistLower]

@[legal_model] def art18p1Rec0Mapping : LegalModel.EnumerationMapping art18p1Rec0Model :=
  art18p1Rec0Model.mapSingleExplicit "在直立的旗杆上升降国旗，应当徐徐升降" [.art18p1SlowlyHoistLower]

@[norm_projection] def art18p1Rec0Projection : LegalModel.EnumerationProjection art18p1Rec0Model :=
  art18p1Rec0Mapping.statement .duty "升降国旗的单位"
    (decode := art18p1Rec0Mapping.decodeExact "应当徐徐升降国旗" "在直立的旗杆上升降国旗，应当徐徐升降")
    (prerequisites := ["在直立的旗杆上升降国旗"])
    (proceduralTiming := some "在直立的旗杆上升降国旗时")

@[legal_model] def art18p1Rec1Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 18) "1"
    "升起时，必须将国旗升至杆顶；").literalModel
    "核验第18条第1款升起至杆顶义务。" "仅核对第18条第1款升起分句。" [.art18p1RaiseToTop]

@[legal_model] def art18p1Rec1Mapping : LegalModel.EnumerationMapping art18p1Rec1Model :=
  art18p1Rec1Model.mapSingleExplicit "升起时，必须将国旗升至杆顶" [.art18p1RaiseToTop]

@[norm_projection] def art18p1Rec1Projection : LegalModel.EnumerationProjection art18p1Rec1Model :=
  art18p1Rec1Mapping.statement .duty "升国旗的单位"
    (decode := art18p1Rec1Mapping.decodeExact "升起时，必须将国旗升至杆顶" "升起时，必须将国旗升至杆顶")
    (prerequisites := ["在直立的旗杆上升国旗"])
    (proceduralTiming := some "升起时")

@[legal_model] def art18p1Rec2Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 18) "1"
    "降下时，不得使国旗落地。").literalModel
    "核验第18条第1款降下不得落地禁令。" "仅核对第18条第1款降下分句。" [.art18p1LowerNotTouchGround]

@[legal_model] def art18p1Rec2Mapping : LegalModel.EnumerationMapping art18p1Rec2Model :=
  art18p1Rec2Model.mapSingleExplicit "降下时，不得使国旗落地" [.art18p1LowerNotTouchGround]

@[norm_projection] def art18p1Rec2Projection : LegalModel.EnumerationProjection art18p1Rec2Model :=
  art18p1Rec2Mapping.statement .prohibition "降国旗的单位"
    (decode := art18p1Rec2Mapping.decodeExact "降下时，不得使国旗落地" "降下时，不得使国旗落地")
    (prerequisites := ["在直立的旗杆上降国旗"])
    (proceduralTiming := some "降下时")

@[legal_model] def art18p2NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 18) "2"
    "下半旗时，应当先将国旗升至杆顶，然后降至旗顶与杆顶之间的距离为旗杆全长的三分之一处；降下时，应当先将国旗升至杆顶，然后再降下。").literalModel
    "核验第18条第2款下半旗操作程序与三分之一距离标准。" "仅核对第18条第2款。" [.art18p2HalfStaffProcedure]

@[legal_model] def art18p2NormMapping : LegalModel.EnumerationMapping art18p2NormModel :=
  art18p2NormModel.mapSingleExplicit
    "下半旗时，应当先将国旗升至杆顶，然后降至旗顶与杆顶之间的距离为旗杆全长的三分之一处；降下时，应当先将国旗升至杆顶，然后再降下"
    [.art18p2HalfStaffProcedure]

@[norm_projection] def art18p2NormProjection : LegalModel.EnumerationProjection art18p2NormModel :=
  art18p2NormMapping.statement .procedure "下半旗的单位"
    (decode := art18p2NormMapping.decodeExact
      "下半旗时，应当先将国旗升至杆顶，然后降至旗顶与杆顶之间的距离为旗杆全长的三分之一处；降下时，应当先将国旗升至杆顶，然后再降下"
      "下半旗时，应当先将国旗升至杆顶，然后降至旗顶与杆顶之间的距离为旗杆全长的三分之一处；降下时，应当先将国旗升至杆顶，然后再降下")
    (prerequisites := ["下半旗"])
    (proceduralTiming := some "下半旗时")
    (quantityConstraint := some "旗顶与杆顶之间的距离为旗杆全长的三分之一")

@[legal_model] def art19p1NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 19) "1"
    "不得升挂或者使用破损、污损、褪色或者不合规格的国旗，不得倒挂、倒插或者以其他有损国旗尊严的方式升挂、使用国旗。").literalModel
    "核验第19条第1款禁用国旗与有损尊严方式禁令。" "仅核对第19条第1款。" [.art19p1ForbiddenFlagAndWay]

@[legal_model] def art19p1NormMapping : LegalModel.EnumerationMapping art19p1NormModel :=
  art19p1NormModel.mapSingleExplicit
    "不得升挂或者使用破损、污损、褪色或者不合规格的国旗，不得倒挂、倒插或者以其他有损国旗尊严的方式升挂、使用国旗"
    [.art19p1ForbiddenFlagAndWay]

@[norm_projection] def art19p1NormProjection : LegalModel.EnumerationProjection art19p1NormModel :=
  art19p1NormMapping.statement .prohibition "任何单位和个人"
    (decode := art19p1NormMapping.decodeExact
      "不得升挂或者使用破损、污损、褪色或者不合规格的国旗，不得倒挂、倒插或者以其他有损国旗尊严的方式升挂、使用国旗"
      "不得升挂或者使用破损、污损、褪色或者不合规格的国旗，不得倒挂、倒插或者以其他有损国旗尊严的方式升挂、使用国旗")

@[legal_model] def art19p2Rec0Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 19) "2"
    "不得随意丢弃国旗。").literalModel
    "核验第19条第2款不得随意丢弃国旗禁令。" "仅核对第19条第2款首句。" [.art19p2NoCasualDiscard]

@[legal_model] def art19p2Rec0Mapping : LegalModel.EnumerationMapping art19p2Rec0Model :=
  art19p2Rec0Model.mapSingleExplicit "不得随意丢弃国旗" [.art19p2NoCasualDiscard]

@[norm_projection] def art19p2Rec0Projection : LegalModel.EnumerationProjection art19p2Rec0Model :=
  art19p2Rec0Mapping.statement .prohibition "任何单位和个人"
    (decode := art19p2Rec0Mapping.decodeExact "不得随意丢弃国旗" "不得随意丢弃国旗")

@[legal_model] def art19p2Rec1Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 19) "2"
    "破损、污损、褪色或者不合规格的国旗应当按照国家有关规定收回、处置。").literalModel
    "核验第19条第2款不合规格国旗收回处置义务。" "仅核对第19条第2款次句。" [.art19p2DefectiveFlagDisposal]

@[legal_model] def art19p2Rec1Mapping : LegalModel.EnumerationMapping art19p2Rec1Model :=
  art19p2Rec1Model.mapSingleExplicit
    "破损、污损、褪色或者不合规格的国旗应当按照国家有关规定收回、处置" [.art19p2DefectiveFlagDisposal]

@[norm_projection] def art19p2Rec1Projection : LegalModel.EnumerationProjection art19p2Rec1Model :=
  art19p2Rec1Mapping.statement .duty "有关单位和个人"
    (decode := art19p2Rec1Mapping.decodeExact
      "破损、污损、褪色或者不合规格的国旗应当按照国家有关规定收回、处置"
      "破损、污损、褪色或者不合规格的国旗应当按照国家有关规定收回、处置")
    (prerequisites := ["国旗破损、污损、褪色或者不合规格"])

@[legal_model] def art19p2Rec2Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 19) "2"
    "大型群众性活动结束后，活动主办方应当收回或者妥善处置活动现场使用的国旗。").literalModel
    "核验第19条第2款大型群众性活动后主办方收回或妥善处置义务。" "仅核对第19条第2款末句。" [.art19p2MassEventRecovery]

@[legal_model] def art19p2Rec2Mapping : LegalModel.EnumerationMapping art19p2Rec2Model :=
  art19p2Rec2Model.mapSingleExplicit
    "大型群众性活动结束后，活动主办方应当收回或者妥善处置活动现场使用的国旗" [.art19p2MassEventRecovery]

@[norm_projection] def art19p2Rec2Projection : LegalModel.EnumerationProjection art19p2Rec2Model :=
  art19p2Rec2Mapping.statement .duty "大型群众性活动主办方"
    (decode := art19p2Rec2Mapping.decodeExact
      "活动结束后，应当收回或者妥善处置活动现场使用的国旗"
      "大型群众性活动结束后，活动主办方应当收回或者妥善处置活动现场使用的国旗")
    (prerequisites := ["大型群众性活动结束后"])
    (proceduralTiming := some "大型群众性活动结束后")

@[legal_model] def art20p1NormModel : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 20) "1"
    "国旗及其图案不得用作商标、授予专利权的外观设计和商业广告，不得用于私人丧事活动等不适宜的情形。").literalModel
    "核验第20条国旗及其图案禁用用途。" "仅核对第20条第1款。" [.art20p1ForbiddenPurposes]

@[legal_model] def art20p1NormMapping : LegalModel.EnumerationMapping art20p1NormModel :=
  art20p1NormModel.mapSingleExplicit
    "国旗及其图案不得用作商标、授予专利权的外观设计和商业广告，不得用于私人丧事活动等不适宜的情形"
    [.art20p1ForbiddenPurposes]

@[norm_projection] def art20p1NormProjection : LegalModel.EnumerationProjection art20p1NormModel :=
  art20p1NormMapping.statement .prohibition "任何单位和个人"
    (decode := art20p1NormMapping.decodeExact
      "国旗及其图案不得用作商标、授予专利权的外观设计和商业广告，不得用于私人丧事活动等不适宜的情形"
      "国旗及其图案不得用作商标、授予专利权的外观设计和商业广告，不得用于私人丧事活动等不适宜的情形")

@[legal_model] def art23p1Rec0Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 23) "1"
    "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国旗的，依法追究刑事责任；").literalModel
    "核验第23条故意侮辱国旗追究刑事责任条款。" "仅核对第23条前分句。" [.art23p1CriminalLiability]

@[legal_model] def art23p1Rec0Mapping : LegalModel.EnumerationMapping art23p1Rec0Model :=
  art23p1Rec0Model.mapSingleExplicit
    "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国旗的，依法追究刑事责任"
    [.art23p1CriminalLiability]

@[norm_projection] def art23p1Rec0Projection : LegalModel.EnumerationProjection art23p1Rec0Model :=
  art23p1Rec0Mapping.statement .penalty "在公共场合故意侮辱国旗的行为人"
    (decode := art23p1Rec0Mapping.decodeExact
      "依法追究刑事责任"
      "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国旗的，依法追究刑事责任")
    (prerequisites := ["在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国旗"])

@[legal_model] def art23p1Rec1Model : LegalModel (List DisplayNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_018", "2020-10-17"⟩ (.ordinary 23) "1"
    "情节较轻的，由公安机关处以十五日以下拘留。").literalModel
    "核验第23条情节较轻拘留罚则。" "仅核对第23条后分句。" [.art23p1LighterDetention]

@[legal_model] def art23p1Rec1Mapping : LegalModel.EnumerationMapping art23p1Rec1Model :=
  art23p1Rec1Model.mapSingleExplicit "情节较轻的，由公安机关处以十五日以下拘留" [.art23p1LighterDetention]

@[norm_projection] def art23p1Rec1Projection : LegalModel.EnumerationProjection art23p1Rec1Model :=
  art23p1Rec1Mapping.statement .penalty "情节较轻的侮辱国旗行为人"
    (decode := art23p1Rec1Mapping.decodeExact
      "由公安机关处以十五日以下拘留" "情节较轻的，由公安机关处以十五日以下拘留")
    (prerequisites := ["在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国旗", "情节较轻"])
    (quantityConstraint := some "十五日以下拘留")

/-! ## 同一外事活动下半旗的记录核对。已确认中国国旗在场升挂，另查其他同时升挂的国旗。 -/

/-- 国别代码由外部统一。缺识别的旗记 none，清单未核全时不能据此排除第二国。 -/
@[legal_model] structure FlagRegister where
  chinaCode : Nat
  others : List (Option Nat)
  complete : Bool
  deriving DecidableEq, Repr

@[legal_model] def secondCountry : LegalModel (FlagRegister → FactStatus) :=
  ⟨{ source := foreignAffairsMultiFlag.reading.source
     methods := [.literal]
     conclusion := "已有中国国旗时，再有任一不同国家的国旗即达到两个以上国家。"
     scopeNote := "只计同一时刻的国旗。非国旗不计，尚不清楚是否为国旗的保留未知。"
     externalFacts := ["同场同时升挂范围、清单是否完整及经核实的国别代码。"] },
   fun f =>
     if f.others.any (fun x => x.any (· != f.chinaCode)) then .established
     else if f.complete && !(f.others.contains none) then .negated else .undetermined⟩

theorem secondCountry_iff (f : FlagRegister) :
    secondCountry.expected f = .established ↔
      ∃ id, some id ∈ f.others ∧ id ≠ f.chinaCode := by
  have h : f.others.any (fun x => x.any (· != f.chinaCode)) = true ↔
      ∃ id, some id ∈ f.others ∧ id ≠ f.chinaCode := by
    rw [List.any_eq_true]
    constructor
    · rintro ⟨_ | id, hm, ht⟩
      · contradiction
      · exact ⟨id, hm, by simpa using ht⟩
    · rintro ⟨id, hm, hn⟩
      exact ⟨some id, hm, by simpa using hn⟩
  simp only [secondCountry, h]
  split <;> simp_all <;> split <;> simp_all <;> assumption

theorem secondCountry_pending (f : FlagRegister)
    (same : ∀ id, some id ∈ f.others → id = f.chinaCode) :
    secondCountry.expected f = .undetermined ↔ f.complete = false ∨ none ∈ f.others := by
  have hn : secondCountry.expected f ≠ .established := by
    rw [Ne, secondCountry_iff]
    exact fun ⟨id, hm, ne⟩ => ne (same id hm)
  simp only [secondCountry] at hn ⊢
  split <;> simp_all
  cases h : f.complete <;> simp

/-- 只有完整清单中的其他旗均已确认为中国国旗，才可排除第二国。 -/
theorem secondCountry_negated (f : FlagRegister) :
    secondCountry.expected f = .negated ↔
      f.complete = true ∧ ∀ x ∈ f.others, x = some f.chinaCode := by
  simp only [secondCountry]
  split
  · rename_i h
    obtain ⟨x,hx,ne⟩ := List.any_eq_true.mp h
    exact iff_of_false (by decide) (fun h => by simp [h.2 x hx] at ne)
  · rename_i h
    simp only [List.any_eq_true, not_exists, not_and] at h
    simp
    intro _
    constructor
    · intro hn
      rintro (_ | id) hm
      · exact (hn hm).elim
      · simpa using h (some id) hm
    · intro hall hm
      have he := hall none hm
      contradiction

/-- 各时点来自同一可比时标。首次到顶、降至停留点、再次到顶、最终降下分别记录。 -/
@[legal_model] structure HalfStaffLog where
  firstTop : Option Nat
  atRest : Option Nat
  returnTop : Option Nat
  finalLower : Option Nat
  reading : Option (Nat × Nat)
  deriving DecidableEq, Repr

@[legal_auxiliary "同刻读数不能分辨先后，缺测也不推定漏做"]
private def beforeStep : Option Nat → Option Nat → FactStatus
  | some a, some b => if a < b then .established else if b < a then .negated else .undetermined
  | _, _ => .undetermined

@[legal_model] def loggedSequence : LegalModel (HalfStaffLog → FactStatus) :=
  ⟨{ source := sequenceCheck.reading.source
     methods := [.literal]
     conclusion := "按先到顶、降至规定位置、再到顶、最后降下的顺序核对。同一次到顶不能兼作回顶。"
     scopeNote := "仅查已结束的同一轮操作。时间读数同刻或缺失不能单独证明逆序。"
     externalFacts := ["四个动作对应的时间记录及停留时同单位的杆长、旗顶距杆顶读数。"] },
   fun t => sequenceCheck.expected (beforeStep t.firstTop t.atRest) t.reading
     ((beforeStep t.atRest t.returnTop).and (beforeStep t.returnTop t.finalLower))⟩

@[legal_auxiliary "可分辨的正序恰为时标严格递增"]
private theorem beforeStep_iff (a b : Nat) :
    beforeStep (some a) (some b) = .established ↔ a < b := by
  unfold beforeStep
  split <;> simp_all <;> split <;> simp_all

theorem loggedSequence_iff (a b c d l g : Nat) :
    loggedSequence.expected ⟨some a, some b, some c, some d, some (l,g)⟩ = .established ↔
      a < b ∧ b < c ∧ c < d ∧ 0 < l ∧ 3 * g = l := by
  simp only [loggedSequence, sequence_iff, FactStatus.and_eq_established_iff, beforeStep_iff]
  exact ⟨fun ⟨x,y,z,u,v⟩ => ⟨x,u,v,y,z⟩, fun ⟨x,u,v,y,z⟩ => ⟨x,y,z,u,v⟩⟩

/-- 外事活动性质与下半旗安排已核。只问两款均有肯定证据，不据此评价其他各款。 -/
@[legal_model] def diplomaticHalfStaff :
    LegalModel (FlagRegister → FactStatus → FactStatus → HalfStaffLog → FactStatus) :=
  ⟨{ source := foreignAffairsMultiFlag.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨loggedSequence.reading.source, .relatedProvision, "下半旗操作另核。"⟩]
     conclusion := "外事活动多国升挂依据与下半旗操作分别核查，两者同时确认才返回肯定。"
     scopeNote := "未达两国时第四款不评价，仍可独立查第十八条。否定仅指有一项明确不符。"
     externalFacts := ["外交部规定与国际惯例分别是否符合。"] },
   fun f r i t => (foreignAffairsMultiFlag.expected (secondCountry.expected f) r i).and
     (loggedSequence.expected t)⟩

theorem diplomaticHalfStaff_iff (f : FlagRegister) (r i : FactStatus) (a b c d l g : Nat) :
    diplomaticHalfStaff.expected f r i ⟨some a, some b, some c, some d, some (l,g)⟩ = .established ↔
      (∃ id, some id ∈ f.others ∧ id ≠ f.chinaCode) ∧
      (r = .established ∨ i = .established) ∧
      a < b ∧ b < c ∧ c < d ∧ 0 < l ∧ 3 * g = l := by
  simp only [diplomaticHalfStaff, FactStatus.and_eq_established_iff, foreignAffairsMultiFlag_iff,
    secondCountry_iff, loggedSequence_iff, and_assoc]

@[legal_auxiliary "相邻读数能证明逆序的充要条件"]
private theorem beforeStep_negated (x y : Option Nat) :
    beforeStep x y = .negated ↔ ∃ a b, x = some a ∧ y = some b ∧ b < a := by
  cases x <;> cases y <;> simp [beforeStep] <;> grind

/-- 缺少任一动作或距离记录就不能确认完整程序。 -/
theorem loggedSequence_complete (t : HalfStaffLog) :
    loggedSequence.expected t = .established →
      t.firstTop.isSome ∧ t.atRest.isSome ∧ t.returnTop.isSome ∧
      t.finalLower.isSome ∧ t.reading.isSome := by
  rcases t with ⟨a,b,c,d,m⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases m <;>
    simp [loggedSequence, sequenceCheck, FactStatus.and_eq_established_iff, beforeStep, third]

/-- 明确逆序或有效读数偏离三分之一，恰好穷尽程序核对中的否定。 -/
theorem loggedSequence_negated (t : HalfStaffLog) :
    loggedSequence.expected t = .negated ↔
      (∃ a b, t.firstTop = some a ∧ t.atRest = some b ∧ b < a) ∨
      (∃ l g, t.reading = some (l,g) ∧ 0 < l ∧ g ≤ l ∧ 3 * g ≠ l) ∨
      (∃ b c, t.atRest = some b ∧ t.returnTop = some c ∧ c < b) ∨
      (∃ c d, t.returnTop = some c ∧ t.finalLower = some d ∧ d < c) := by
  simp only [loggedSequence, sequenceCheck, FactStatus.and_eq_negated_iff, beforeStep_negated]
  cases t.reading with
  | none => simp [third]
  | some m =>
    obtain ⟨l,g⟩ := m
    simp [third, FactStatus.ofBool]
    grind

/-- 第十七条第四款的两条路径均被排除且已达到两国门槛，或操作明确不符。 -/
theorem diplomaticHalfStaff_negated (f : FlagRegister) (r i : FactStatus) (t : HalfStaffLog) :
    diplomaticHalfStaff.expected f r i t = .negated ↔
      ((∃ id, some id ∈ f.others ∧ id ≠ f.chinaCode) ∧ r = .negated ∧ i = .negated) ∨
      loggedSequence.expected t = .negated := by
  rw [← secondCountry_iff]
  simp only [diplomaticHalfStaff, FactStatus.and_eq_negated_iff]
  cases secondCountry.expected f <;>
    simp [foreignAffairsMultiFlag, LawSource.SourceText.literalModel, LegalModel.literal,
      FactStatus.or_eq_negated_iff]

/-- 停留前的到顶不能算作停留后的回顶。即使测量缺失，明确逆序也不因其他证据待定而消失。 -/
theorem prematureReturn (a d : Option Nat) (b c : Nat) (h : c < b) (m : Option (Nat × Nat)) :
    loggedSequence.expected ⟨a, some b, some c, d, m⟩ = .negated := by
  exact (loggedSequence_negated _).2 (.inr (.inr (.inl ⟨b,c,rfl,rfl,h⟩)))

/-- 对任意记录，联合确认必须能从原始输入还原出完整的四个时标和测量值。 -/
theorem diplomaticHalfStaff_records (f : FlagRegister) (r i : FactStatus) (t : HalfStaffLog) :
    diplomaticHalfStaff.expected f r i t = .established ↔
      ∃ a b c d l g, t = ⟨some a, some b, some c, some d, some (l,g)⟩ ∧
        (∃ id, some id ∈ f.others ∧ id ≠ f.chinaCode) ∧
        (r = .established ∨ i = .established) ∧
        a < b ∧ b < c ∧ c < d ∧ 0 < l ∧ 3 * g = l := by
  constructor
  · intro h
    have hs := h
    simp only [diplomaticHalfStaff, FactStatus.and_eq_established_iff] at hs
    have hc := loggedSequence_complete t hs.2
    cases t
    simp only [Option.isSome_iff_exists] at hc
    rcases hc with ⟨⟨a,rfl⟩,⟨b,rfl⟩,⟨c,rfl⟩,⟨d,rfl⟩,⟨⟨l,g⟩,rfl⟩⟩
    exact ⟨a,b,c,d,l,g,rfl,(diplomaticHalfStaff_iff ..).mp h⟩
  · rintro ⟨a,b,c,d,l,g,rfl,h⟩
    exact (diplomaticHalfStaff_iff ..).mpr h

/-- 两次到顶时标相同，或其中一次缺测，都无法以一条记录确认两次到顶。 -/
theorem diplomaticHalfStaff_twoTops (f : FlagRegister) (r i : FactStatus) (t : HalfStaffLog)
    (h : diplomaticHalfStaff.expected f r i t = .established) :
    ∃ a c, t.firstTop = some a ∧ t.returnTop = some c ∧ a < c := by
  obtain ⟨a,b,c,d,l,g,rfl,_,_,hab,hbc,_⟩ := (diplomaticHalfStaff_records ..).mp h
  exact ⟨a,c,rfl,rfl,Nat.lt_trans hab hbc⟩

-- 同一国的两面旗不能满足门槛。清单开放或国别未核也不能直接排除。
example : secondCountry.expected ⟨7, [some 7], true⟩ = .negated ∧
    secondCountry.expected ⟨7, [some 7], false⟩ = .undetermined ∧
    secondCountry.expected ⟨7, [none], true⟩ = .undetermined ∧
    secondCountry.expected ⟨7, [none, some 8], false⟩ = .established := by decide

-- 恰好两国，国际惯例独立支持。回顶与停留同刻时先后未明，比例偏一单位则明确不符。
example :
    let check := diplomaticHalfStaff.expected ⟨7, [some 8], true⟩ .negated .established
    let t : HalfStaffLog := ⟨some 1, some 2, some 3, some 4, some (12,4)⟩
    check t = .established ∧
    check { t with returnTop := some 2 } = .undetermined ∧
    check { t with returnTop := t.firstTop, atRest := none } = .undetermined ∧
    check { t with returnTop := t.firstTop, atRest := t.firstTop } = .undetermined ∧
    check { t with returnTop := t.firstTop } = .negated ∧
    check { t with returnTop := none } = .undetermined ∧
    check { t with returnTop := some 1, reading := none } = .negated ∧
    check { t with reading := some (0,0) } = .undetermined ∧
    check { t with reading := some (12,13) } = .undetermined ∧
    check { t with reading := some (12,5) } = .negated ∧
    diplomaticHalfStaff.expected ⟨7, [none], true⟩ .negated .negated t = .undetermined ∧
    diplomaticHalfStaff.expected ⟨7, [some 8], true⟩ .established .negated t = .established ∧
    diplomaticHalfStaff.expected ⟨7, [some 8], true⟩ .negated .undetermined t = .undetermined ∧
    diplomaticHalfStaff.expected ⟨7, [some 7], true⟩ .negated .negated t = .undetermined ∧
    diplomaticHalfStaff.expected ⟨7, [some 8], true⟩ .negated .negated t = .negated := by decide

end CnLaw.Semantics.NationalFlag.Display
