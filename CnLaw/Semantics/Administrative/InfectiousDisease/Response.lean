import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国传染病防治法》接报、通报与地方隔离措施
2025-04-30 修订，2025-09-01 施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_397cd55d710842979494a429d02fa2be.html

第48、49条区分公众报告与疾控机构核实上报。第54、55条区分辖区内和地区间通报。
第64、65条区分场所隔离与预先防控。一次只问同一事件。事实未核或证据相冲记未定，
否定限于所问条件，不评价处罚或免责。机构与行政部门分别核实。
-/
namespace CnLaw.Semantics.InfectiousDisease.Response
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans

@[legal_auxiliary "三值析取的通用成立条件"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "未定分支不能使条件表达式成立"]
private theorem gated (p : Prop) [Decidable p] (v : FactStatus) :
    (if p then v else FactStatus.undetermined) = .established ↔ p ∧ v = .established := by
  by_cases h : p <;> simp [h]

/-- 第48条的受报对象，依次为疾控机构、医疗机构、疾控部门。 -/
@[legal_model, legal_non_action] inductive Recipient where
  | institute | hospital | department
  deriving DecidableEq

@[legal_model] def nearby : LegalModel (List Recipient) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 48 "1"
       "任何单位和个人发现传染病患者、疑似患者时，应当及时向附近的疾病预防控制机构、医疗机构或者疾病预防控制部门报告。"
     methods := [.literal]
     conclusion := "向附近三类对象之一及时报告即可满足本款的渠道和及时性要求。"
     scopeNote := "仅核一般报告，不能替代专门报告。" },
   [.institute, .hospital, .department]⟩

@[legal_model] def nearbyTerms : LegalModel.EnumerationMapping nearby :=
  { entries := [("疾病预防控制机构", [.institute]), ("医疗机构", [.hospital]),
                ("疾病预防控制部门", [.department])] }

/-- 各渠道分别核对是否已向附近该类对象及时报告，避免拼接不同报告的事实。 -/
@[legal_model] def publicReport :
    LegalModel (FactStatus → FactStatus → (Recipient → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ nearby.reading with
     conclusion := "发现患者或疑似患者即触发。仅在触发确定后评价报告是否满足本款。"
     externalFacts := ["单位或个人发现患者、发现疑似患者、各渠道的及时就近报告记录。"] },
   fun patient suspect sent =>
     let duty := patient.or suspect
     (duty, if duty = .established then
       (nearby.expected.map sent).foldr FactStatus.or .negated else .undetermined)⟩

/-- 第48条第1款的报告义务只取决于发现事实，三个渠道的报送记录均不影响触发。 -/
theorem publicReportDuty_eq_discovery_or (patient suspect : FactStatus) (sent : Recipient → FactStatus) :
    (publicReport.expected patient suspect sent).1 = patient.or suspect := by
  rfl

-- 若第一项只返回 patient，仅发现疑似患者且均未报告时会误得（否，否）。
example : publicReport.expected .negated .established (fun _ => .negated) =
    (.established, .negated) := by
  rfl

theorem public_routes (p s : FactStatus) (f : Recipient → FactStatus) :
    (publicReport.expected p s f).2 = .established ↔
      (p = .established ∨ s = .established) ∧
      (f .institute = .established ∨ f .hospital = .established ∨ f .department = .established) := by
  simp [publicReport, nearby, either, gated]

/-- 第49条第2款首句的三处报告目的地，分别为同级卫生健康主管部门、
同级疾控部门和上级疾控机构。 -/
@[legal_model, legal_non_action] inductive Destination where
  | health | department | superior
  deriving DecidableEq

@[legal_model] def destinations : LegalModel (List Destination) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 49 "2"
       "疾病预防控制机构接到甲类传染病、新发传染病、突发原因不明的传染病报告或者发现传染病暴发、流行时，应当于两小时内完成传染病疫情信息核实以及向同级卫生健康主管部门、疾病预防控制部门和上级疾病预防控制机构报告的工作。"
     methods := [.literal]
     conclusion := "三个报告对象并列，向一处报告不能代替其余两处。"
     scopeNote := "仅核疾控机构这一环节，不给行政部门接报后的立即报告另定小时数。" },
   [.health, .department, .superior]⟩

@[legal_model] def destinationTerms : LegalModel.EnumerationMapping destinations :=
  { entries := [("同级卫生健康主管部门", [.health]), ("疾病预防控制部门", [.department]),
                ("上级疾病预防控制机构", [.superior])] }

/-- 自本次接报或发现起至各工作完成的精确整秒，缺少记录不推定逾期。 -/
@[legal_model] def withinTwoHours (elapsed : Option Nat) : FactStatus :=
  match elapsed with
  | none => .undetermined
  | some seconds => if seconds ≤ 7200 then .established else .negated

/-- 前项核主体和事由，后项判断核实与全部报告是否均在限内。 -/
@[legal_model] def verification :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      Option Nat → (Destination → Option Nat) → FactStatus × FactStatus) :=
  ⟨{ destinations.reading with
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_015", "2025-09-01"⟩ 4 "4"
       "依照本法规定采取甲类传染病预防、控制措施的传染病，适用本法有关甲类传染病的规定。", .relatedProvision, "甲类规定的适用范围。"⟩]
     conclusion := "接到三类报告之一或发现暴发、流行即触发。核实和三处报告共用同一起点，内含本数。"
     assumptions := ["每次按具体触发事件起算，两小时为7200秒，不取整。"]
     externalFacts := ["疾控机构身份、接到适用甲类规定的报告、新发报告、突发原因不明报告、发现暴发或流行、核实和各报告完成耗时。"] },
   fun institute classA emerging unexplained outbreak checked sent =>
     let duty := if institute = .established then
       classA.or (emerging.or (unexplained.or outbreak)) else .undetermined
     (duty, if duty = .established then
       FactStatus.all (withinTwoHours checked ::
         destinations.expected.map (fun d => withinTwoHours (sent d))) else .undetermined)⟩

theorem verification_trigger (i a e u b : FactStatus) (t : Option Nat) (f : Destination → Option Nat) :
    (verification.expected i a e u b t f).1 = .established ↔
      i = .established ∧ (a = .established ∨ e = .established ∨
        u = .established ∨ b = .established) := by
  cases i <;> simp [verification, either]

theorem completion_iff (i a e u b : FactStatus) (t : Option Nat) (f : Destination → Option Nat) :
    (verification.expected i a e u b t f).2 = .established ↔
      (verification.expected i a e u b t f).1 = .established ∧
      withinTwoHours t = .established ∧ ∀ d, withinTwoHours (f d) = .established := by
  have h : (∀ d, withinTwoHours (f d) = .established) ↔
      withinTwoHours (f .health) = .established ∧ withinTwoHours (f .department) = .established ∧
      withinTwoHours (f .superior) = .established :=
    ⟨fun g => ⟨g _, g _, g _⟩, fun ⟨x,y,z⟩ d => by cases d <;> assumption⟩
  simp [verification, destinations, h, FactStatus.all, FactStatus.and_eq_established_iff, gated]

theorem seconds_limit (n : Nat) :
    (withinTwoHours (some n) = .established ↔ n ≤ 7200) ∧
    (withinTwoHours (some n) = .negated ↔ 7200 < n) := by
  simp [withinTwoHours]

theorem verification_edges (e u b : FactStatus) :
    let result := fun t => (verification.expected .established .established e u b t
      (fun _ => some 7200)).2
    result (some 7199) = .established ∧ result (some 7200) = .established ∧
    result (some 7201) = .negated ∧ result none = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem missing_destination (d : Destination) (t : Option Nat) (f : Destination → Option Nat)
    (h : f d = none) (i a e u b : FactStatus) :
    (verification.expected i a e u b t f).2 ≠ .established := by
  intro ok
  have bad := ((completion_iff i a e u b t f).mp ok).2.2 d
  rw [h] at bad
  contradiction

example : (verification.expected .established .negated .negated .negated .established
    none (fun _ => some 7201)).2 = .negated := by decide

/-- 第54条辖区通报的两类机构。 -/
@[legal_model, legal_non_action] inductive Institution where
  | institute | hospital
  deriving DecidableEq

@[legal_model] def institutions : LegalModel (List Institution) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 54 "1"
       "县级以上地方人民政府疾病预防控制部门应当及时向本行政区域的疾病预防控制机构和医疗机构通报传染病疫情以及监测、预警的相关信息。"
     methods := [.literal]
     conclusion := "疾控和医疗两类机构均属辖区内通报对象。"
     scopeNote := "限县级以上地方政府疾控部门向本辖区通报。" },
   [.institute, .hospital]⟩

@[legal_model] def institutionTerms : LegalModel.EnumerationMapping institutions :=
  { entries := [("疾病预防控制机构", [.institute]), ("医疗机构", [.hospital])] }

@[legal_model] def localNotice :
    LegalModel (FactStatus → (Institution → FactStatus) → FactStatus) :=
  ⟨{ institutions.reading with
     conclusion := "两类机构的及时通报均须核实，向公众公布不填补缺项。"
     externalFacts := ["法定地方疾控部门身份、各类辖区机构应获的疫情及监测预警相关信息是否均及时通报。"] },
   fun actor sent => if actor = .established then
     FactStatus.all (institutions.expected.map sent) else .undetermined⟩

/-- 单个机构实际接报后另查内部传达，其他机构是否接报不影响此项。 -/
@[legal_model] def internalNotice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 54 "1"
       "接到通报的疾病预防控制机构和医疗机构应当及时报告本机构的主要负责人，并告知本机构的有关人员。"
     methods := [.literal]
     conclusion := "接到通报的机构既要及时报告主要负责人，又要告知有关人员。"
     scopeNote := "只评价已接到该通报的疾控或医疗机构的内部传达。"
     externalFacts := ["机构身份、实际接报、及时报告主要负责人、告知有关人员。"] },
   fun institution received head staff =>
     if institution.and received = .established then head.and staff else .undetermined⟩

theorem notice_stages (a i r h s : FactStatus) (f : Institution → FactStatus) :
    (localNotice.expected a f = .established ↔ a = .established ∧
      f .institute = .established ∧ f .hospital = .established) ∧
    (internalNotice.expected i r h s = .established ↔
      (i = .established ∧ r = .established) ∧ h = .established ∧ s = .established) := by
  simp [localNotice, institutions, internalNotice, gated, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 第55条第2款的地区关系，可以同时成立。 -/
@[legal_model, legal_non_action] inductive Link where
  | adjacent | related
  deriving DecidableEq

@[legal_model] def links : LegalModel (List Link) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 55 "2"
       "毗邻或者相关地区的地方人民政府疾病预防控制部门，应当及时相互通报本行政区域的传染病疫情以及监测、预警的相关信息。"
     methods := [.literal]
     conclusion := "毗邻和相关各自足以触发相互通报。"
     scopeNote := "只核地方政府疾控部门之间的通报。" }, [.adjacent, .related]⟩

@[legal_model] def linkTerms : LegalModel.EnumerationMapping links :=
  { entries := [("毗邻", [.adjacent]), ("相关地区", [.related])] }

@[legal_model] def mutualNotice :
    LegalModel (FactStatus → (Link → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ links.reading with
     conclusion := "先查地区关系，再查双方是否均及时通报本地信息。"
     externalFacts := ["双方主体资格、地区关系、各方及时通报本地疫情及监测预警相关信息的事实。"] },
   fun parties relation forward reverse =>
     let duty := if parties = .established then
       (links.expected.map relation).foldr FactStatus.or .negated else .undetermined
     (duty, if duty = .established then forward.and reverse else .undetermined)⟩

/-- 第55条第2款双方适格时，义务只取决于毗邻或相关。资格未获肯定时留待核实。 -/
theorem mutualNoticeDuty_eq_relationship_or (parties : FactStatus) (relation : Link → FactStatus)
    (forward reverse : FactStatus) :
    (mutualNotice.expected parties relation forward reverse).1 =
      if parties = .established then (relation .adjacent).or (relation .related) else .undetermined := by
  have neutral (v : FactStatus) : v.or .negated = v := by cases v <;> rfl
  simp only [mutualNotice, links, List.map, List.foldr, neutral]

-- 若第一项只看 related，双方适格、仅毗邻且双向均已通报时会误得（否，是）。
example : mutualNotice.expected .established (fun l => if l = .adjacent then .established else .negated)
    .established .established = (.established, .established) := by
  rfl

theorem mutual_iff (p : FactStatus) (f : Link → FactStatus) (x y : FactStatus) :
    (mutualNotice.expected p f x y).2 = .established ↔
      (p = .established ∧ (f .adjacent = .established ∨ f .related = .established)) ∧
      x = .established ∧ y = .established := by
  simp [mutualNotice, links, gated, either, FactStatus.and_eq_established_iff]

theorem related_only (x : FactStatus) :
    mutualNotice.expected .established (fun l => if l = .related then .established else .negated)
      x .negated = (.established, .negated) := by
  cases x <;> rfl

/-! ## 场所隔离与预先措施 -/

@[legal_model] def isolationAuthority : LegalModel (List OrgRef) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 64 "1"
       "对已经发生甲类传染病病例的场所或者该场所内的特定区域的人员，所在地县级以上地方人民政府可以实施隔离措施，同时向上一级人民政府报告。"
     methods := [.literal]
     conclusion := "实施隔离的机关限于所在地县级以上地方人民政府。"
     scopeNote := "机关类别不证明管辖、层级或实际采取措施。" },
   [.organizationType localGovernmentType]⟩

@[legal_model] def isolationTerms : LegalModel.EnumerationMapping isolationAuthority :=
  { entries := [("所在地县级以上地方人民政府", [.organizationType localGovernmentType])] }

@[legal_model, legal_organization_use] def isolationRefs :
    OrganizationReferences isolationTerms := ⟨fun org => some org⟩

/-- 先问场所有无适用甲类规定的病例，再问该人是否在此次选定的隔离范围内。
限定特定区域时，身在同一场所尚不足够。 -/
@[legal_model] def siteIsolation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ isolationAuthority.reading with
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_015", "2025-09-01"⟩ 4 "4"
       "依照本法规定采取甲类传染病预防、控制措施的传染病，适用本法有关甲类传染病的规定。", .relatedProvision, "包括依法适用甲类规定的疾病。"⟩]
     conclusion := "场所已发生相应病例，且人员属于选定的整个场所或其内特定区域，才符合本款对象条件。"
     externalFacts := ["所在地县级以上地方政府身份、该场所有相应病例、人员在场所内、此次仅限特定区域、人员在该区域内。"] },
   fun actor casesHere present limited inside =>
     if actor = .established then
       if present = .negated ∧ inside = .established then .undetermined
       else casesHere.and (present.and (limited.not.or inside))
     else .undetermined⟩

theorem site_iff (g c p l i : FactStatus) :
    siteIsolation.expected g c p l i = .established ↔
      g = .established ∧ c = .established ∧ p = .established ∧
      (l = .negated ∨ i = .established) := by
  cases p <;> cases l <;> cases i <;>
    simp [siteIsolation, gated, FactStatus.and_eq_established_iff, either, FactStatus.not]

theorem area_limit (c : FactStatus) :
    siteIsolation.expected .established c .established .negated .negated = c ∧
    siteIsolation.expected .established c .established .established .negated = .negated ∧
    siteIsolation.expected .established c .established .established .established = c := by
  cases c <;> exact ⟨rfl, rfl, rfl⟩

theorem inconsistent_area (g c l : FactStatus) :
    siteIsolation.expected g c .negated l .established = .undetermined := by
  cases g <;> rfl

@[legal_model] def assistantOrg : LegalModel (List OrgRef) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 64 "2"
       "拒绝执行隔离措施的，由公安机关协助疾病预防控制机构采取强制隔离措施。"
     methods := [.literal]
     conclusion := "公安机关协助疾控机构，协助身份不产生隔离决定权。"
     scopeNote := "只核拒绝执行场所隔离的协助机关。" },
   [.organizationType publicSecurityType]⟩

@[legal_model] def assistantTerms : LegalModel.EnumerationMapping assistantOrg :=
  { entries := [("公安机关", [.organizationType publicSecurityType])] }

@[legal_model, legal_organization_use] def assistantRefs :
    OrganizationReferences assistantTerms := ⟨fun org => some org⟩

/-- 分开核对拒绝执行事由和协助双方的身份。 -/
@[legal_model] def compulsory :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ assistantOrg.reading with
     conclusion := "已被实施隔离而拒绝执行才触发本款协助，双方角色须分别核准。"
     externalFacts := ["已对该人实施本条隔离、拒绝执行该措施、协助方为公安机关、受助方为疾控机构。"] },
   fun applied refused police institute =>
     let trigger := if applied = .established then refused else .undetermined
     (trigger, if police.and institute = .established then trigger else .undetermined)⟩

theorem assistance_iff (a r p i : FactStatus) :
    (compulsory.expected a r p i).2 = .established ↔
      (p = .established ∧ i = .established) ∧ a = .established ∧ r = .established := by
  simp [compulsory, gated, FactStatus.and_eq_established_iff]

theorem wrong_recipient (r : FactStatus) :
    compulsory.expected .established r .established .negated = (r, .undetermined) := by rfl

/-- 第65条的两种发生事由。 -/
@[legal_model, legal_non_action] inductive Event where
  | emerging | suddenUnexplained
  deriving DecidableEq

@[legal_model] def events : LegalModel (List Event) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 65 "1"
       "发生新发传染病、突发原因不明的传染病，县级以上地方人民政府经评估认为确有必要的，可以预先采取本法规定的甲类传染病预防、控制措施，同时向上一级人民政府报告。"
     methods := [.literal]
     conclusion := "新发或突发原因不明均可进入预先措施评估。"
     scopeNote := "仅核县级以上地方政府预先采取本法甲类防控措施。" },
   [.emerging, .suddenUnexplained]⟩

@[legal_model] def eventTerms : LegalModel.EnumerationMapping events :=
  { entries := [("新发传染病", [.emerging]), ("突发原因不明的传染病", [.suddenUnexplained])] }

@[legal_model] def advance :
    LegalModel (FactStatus → (Event → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ events.reading with
     conclusion := "任一事由仍须经评估认为确有必要，满足条件仅表示可以预先采取。"
     externalFacts := ["县级以上地方政府身份、两种疾病发生事实、经评估认为确有必要。"] },
   fun actor occurred necessary =>
     if actor = .established then
       ((events.expected.map occurred).foldr FactStatus.or .negated).and necessary
     else .undetermined⟩

theorem advance_iff (a n : FactStatus) (f : Event → FactStatus) :
    advance.expected a f n = .established ↔
      a = .established ∧ (f .emerging = .established ∨ f .suddenUnexplained = .established) ∧
      n = .established := by
  simp [advance, events, gated, either, FactStatus.and_eq_established_iff]

/-- 两条分别以实际采取措施触发同时报告。上级收到该报告并认为不当，才须立即纠正。 -/
@[legal_model] def oversight :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_015", "2025-09-01"⟩ 65 "1"
       "发生新发传染病、突发原因不明的传染病，县级以上地方人民政府经评估认为确有必要的，可以预先采取本法规定的甲类传染病预防、控制措施，同时向上一级人民政府报告。接到报告的上级人民政府认为预先采取的预防、控制措施不适当的，应当立即调整或者撤销。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_015", "2025-09-01"⟩ 64 "1"
       "对已经发生甲类传染病病例的场所或者该场所内的特定区域的人员，所在地县级以上地方人民政府可以实施隔离措施，同时向上一级人民政府报告。接到报告的上级人民政府认为实施的隔离措施不适当的，应当立即调整或者撤销。", .relatedProvision, "场所隔离也有相同的报告和纠正程序。"⟩]
     conclusion := "以实际采取判断同时报告义务，不将上级接报当作事前批准。另核立即调整或撤销义务。"
     scopeNote := "限第64或65条同一措施。未采取却接到该实施报告时两项待核，不从程序反推实体授权。"
     externalFacts := ["本条地方政府与上一级政府关系、实际采取、上级接到本次报告、上级认为措施不适当。"] },
   fun actors taken received improper =>
     if actors = .established ∧ ¬ (taken = .negated ∧ received = .established) then
       (taken, taken.and (received.and improper))
     else (.undetermined, .undetermined)⟩

theorem concurrent_report (r i : FactStatus) :
    (oversight.expected .established .established r i).1 = .established ∧
    ((oversight.expected .established .established r i).2 = .established ↔
      r = .established ∧ i = .established) := by
  simp [oversight, FactStatus.and_eq_established_iff]

theorem contradictory_receipt (a i : FactStatus) :
    oversight.expected a .negated .established i = (.undetermined, .undetermined) := by
  simp [oversight]

example : advance.expected .established (fun _ => .established) .undetermined =
    .undetermined := by decide

-- 核对相邻条号、同条不同款和转引位置，防止修改定位后计算结果未变而误过回归。
example :
    [nearby.reading, destinations.reading, institutions.reading, internalNotice.reading,
     links.reading, isolationAuthority.reading, assistantOrg.reading, events.reading,
     oversight.reading].map (fun r => (r.source.provision.article, r.source.provision.paragraph)) =
    [(48,"1"), (49,"2"), (54,"1"), (54,"1"), (55,"2"), (64,"1"), (64,"2"), (65,"1"), (65,"1")] := by
  rfl

example :
    [verification.reading, siteIsolation.reading, oversight.reading].flatMap
      (fun r => r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [(4,"4"), (4,"4"), (64,"1")] := by rfl

example :
    isolationAuthority.expected.filterMap isolationRefs.referent = [.organizationType localGovernmentType] ∧
    assistantOrg.expected.filterMap assistantRefs.referent = [.organizationType publicSecurityType] :=
  ⟨rfl, rfl⟩

end CnLaw.Semantics.InfectiousDisease.Response
