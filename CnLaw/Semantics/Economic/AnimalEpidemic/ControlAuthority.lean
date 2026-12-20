import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国动物防疫法》犬只防疫、疫情报告与封锁权限
2021-01-22 第二次修订，2021-05-01 施行。版别键采用全国目录的施行日。
https://fgs.moa.gov.cn/flfg/202104/t20210425_6366545.htm

第4、30、31、32、36、38至40、42条节选。先核名录与日常义务，再核认定、
公布和报告期间的决定，最后按同一疫情的类别判断划区、封锁与解除程序。
各判断只核指定路径。事实未核定用 undetermined，类别和区域数不明用 none。
-/

namespace CnLaw.Semantics.Economic.AnimalEpidemic.ControlAuthority
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (localGovernmentType)

/-- 本法病种名录的类别，依次为一、二、三类。 -/
@[legal_model, legal_non_action] inductive Category where
  | first | second | third
  deriving DecidableEq, Repr

@[legal_model] def categories :
    LegalModel (List Category) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 4 "2"
        "前款一、二、三类动物疫病具体病种名录由国务院农业农村主管部门制定并公布。"
     methods := [.literal]
     conclusion := "按名录列出三类，共用末尾的类字。"
     scopeNote := "仅指动物疫病名录，不据此推断某病种现属哪一类。" },
   [.first, .second, .third]⟩

@[legal_model] def categoryTerms : LegalModel.EnumerationMapping categories :=
  { entries := [("一", [.first]), ("二", [.second]), ("三类", [.third])] }

@[legal_model] def revision :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 4 "2"
        "国务院农业农村主管部门应当根据动物疫病发生、流行情况和危害程度，及时增加、减少或者调整一、二、三类动物疫病具体病种并予以公布。"
     methods := [.literal]
     conclusion := "变动有法定事实依据、由主管部门及时实施并公布才具备所查要件。"
     scopeNote := "核查已经发生的名录变动，不推算何时必须启动调整。"
     externalFacts := ["依发生、流行情况和危害程度作出变动，国务院农业农村主管部门实施，及时性及公布。"] },
   fun basis competent timely published =>
     FactStatus.all [basis, competent, timely, published]⟩

theorem revision_iff (b c t p : FactStatus) :
    revision.expected b c t p = .established ↔
      b = .established ∧ c = .established ∧ t = .established ∧ p = .established := by
  simp [revision, FactStatus.all, FactStatus.and_eq_established_iff]

@[legal_model] def dogKeeping :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 30 "1"
        "单位和个人饲养犬只，应当按照规定定期免疫接种狂犬病疫苗，凭动物诊疗机构出具的免疫证明向所在地养犬登记机关申请登记。"
     methods := [.literal]
     conclusion := "分别检查定期免疫和凭指定机构证明向所在地机关申请登记。"
     scopeNote := "只核饲养犬只的单位或个人。申请不等于登记获准，证明不能代替定期接种事实。"
     externalFacts := ["饲养关系、按规定定期接种狂犬病疫苗、申请时使用动物诊疗机构出具的免疫证明、申请去向、实际提出申请。"] },
   fun keeper vaccinated proof localOffice applied =>
     if keeper = .established then (vaccinated, FactStatus.all [proof, localOffice, applied])
     else (.undetermined, .undetermined)⟩

theorem dogKeeping_vaccination_eq (v p l a : FactStatus) :
    (dogKeeping.expected .established v p l a).1 = v := rfl

theorem dogKeeping_application_eq (v p l a : FactStatus) :
    (dogKeeping.expected .established v p l a).2 = FactStatus.all [p, l, a] := rfl

-- 若把接种也列为申请条件，第二项会误为待核。
example : dogKeeping.expected .established .undetermined .established .established .established =
    (.undetermined, .established) := by decide

theorem dog_both (k v p l a : FactStatus) :
    dogKeeping.expected k v p l a = (.established, .established) ↔
      k = .established ∧ v = .established ∧ p = .established ∧
      l = .established ∧ a = .established := by
  cases k <;> simp [dogKeeping, FactStatus.all, FactStatus.and_eq_established_iff]

theorem keeper_unverified (k v p l a : FactStatus) (h : k ≠ .established) :
    dogKeeping.expected k v p l a = (.undetermined, .undetermined) := by
  simp [dogKeeping, h]

example : dogKeeping.expected .established .established .negated .established .established =
    (.established, .negated) := by decide

@[legal_model] def reporting :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 31 "1"
        "从事动物疫病监测、检测、检验检疫、研究、诊疗以及动物饲养、屠宰、经营、隔离、运输等活动的单位和个人，发现动物染疫或者疑似染疫的，应当立即向所在地农业农村主管部门或者动物疫病预防控制机构报告，并迅速采取隔离等控制措施，防止动物疫情扩散。其他单位和个人发现动物染疫或者疑似染疫的，应当及时报告。"
     methods := [.literal]
     conclusion := "发现染疫或疑似染疫后，列举活动及等字涵盖者须立即向任一法定去向报告，其他主体须及时报告。"
     scopeNote := "只核报告。发现事实为场景前提，不从主体不明推断属于其他单位或个人。"
     externalFacts := ["是否属本款活动范围，该范围内是否立即报告，是否报所在地农业农村主管部门、动物疫病预防控制机构，其他主体是否及时报告。"] },
   fun covered immediate agriculture prevention timely =>
     match covered with
     | .established => immediate.and (agriculture.or prevention)
     | .negated => timely
     | .undetermined => .undetermined⟩

theorem immediate_route (i a p t : FactStatus) :
    reporting.expected .established i a p t = .established ↔
      i = .established ∧ (a = .established ∨ p = .established) := by
  cases t <;> cases i <;> cases a <;> cases p <;> decide

theorem other_reporter (i a p t : FactStatus) :
    reporting.expected .negated i a p t = t ∧
    reporting.expected .undetermined i a p t = .undetermined := by
  exact ⟨rfl, rfl⟩

@[legal_model] def recognition :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 32 "1"
        "动物疫情由县级以上人民政府农业农村主管部门认定；其中重大动物疫情由省、自治区、直辖市人民政府农业农村主管部门认定，必要时报国务院农业农村主管部门认定。"
     methods := [.literal]
     conclusion := "普通疫情核县级以上主管部门。重大疫情核省级主管部门，必要时另核报国务院农业农村主管部门认定的路径。"
     scopeNote := "检查有无符合文义的认定路径，不判断省级认定在上报后的效力。"
     externalFacts := ["重大性、普通疫情由县级以上农业农村主管部门认定、省级农业农村主管部门认定、上报必要性、报国务院农业农村主管部门认定并获认定。"] },
   fun major ordinary provincial necessary referred =>
     match major with
     | .negated => ordinary
     | .established => provincial.or (necessary.and referred)
     | .undetermined => .undetermined⟩

theorem ordinary_or_unknown (o p n r : FactStatus) :
    recognition.expected .negated o p n r = o ∧
    recognition.expected .undetermined o p n r = .undetermined := by
  exact ⟨rfl, rfl⟩

theorem major_route (o p n r : FactStatus) :
    recognition.expected .established o p n r = .established ↔
      p = .established ∨ (n = .established ∧ r = .established) := by
  cases o <;> cases p <;> cases n <;> cases r <;> decide

@[legal_model] def localAuthorities :
    LegalModel (List OrgType) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 32 "3"
        "所在地县级以上地方人民政府"
     methods := [.literal]
     conclusion := "复用地方人民政府类别，另核地域与层级。"
     scopeNote := "仅为报告期间的决定主体类别。" },
   [localGovernmentType]⟩

@[legal_model] def localTerms : LegalModel.EnumerationMapping localAuthorities :=
  { entries := [("地方人民政府", [localGovernmentType])] }

@[legal_model, legal_organization_use] def localRefs :
    OrganizationReferences localTerms := ⟨fun t => some (.organizationType t)⟩

@[legal_model] def earlyDecision :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 32 "3"
        "在重大动物疫情报告期间，必要时，所在地县级以上地方人民政府可以作出封锁决定并采取扑杀、销毁等措施。"
     methods := [.literal]
     conclusion := "报告期间与必要性同时具备时，所在地县级以上地方政府可以决定封锁。"
     scopeNote := "只判断本款授权，县级本身在内。授权不代表实际作出决定。"
     externalFacts := ["重大动物疫情报告期间、必要性、所在地地方政府身份、县级或以上。"] },
   fun during necessary localGov level =>
     if localGov = .established then FactStatus.all [during, necessary, level]
     else .undetermined⟩

example (d n l : FactStatus) : earlyDecision.expected d n .negated l = .undetermined := rfl

theorem early_iff (d n g l : FactStatus) :
    earlyDecision.expected d n g l = .established ↔
      g = .established ∧ d = .established ∧ n = .established ∧ l = .established := by
  cases g <;> simp [earlyDecision, FactStatus.all, FactStatus.and_eq_established_iff]

@[legal_model] def publication :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 36 "1"
        "国务院农业农村主管部门向社会及时公布全国动物疫情，也可以根据需要授权省、自治区、直辖市人民政府农业农村主管部门公布本行政区域的动物疫情。其他单位和个人不得发布动物疫情。"
     methods := [.literal]
     conclusion := "分别核国务院农业农村主管部门及时公布全国疫情和省级农业农村主管部门经授权公布本区域疫情。"
     scopeNote := "不以认定代替授权。未获授权不能走省级路径，不判断其他主体责任。"
     externalFacts := ["中央主管部门及时公布全国疫情、依需要作出的有效授权、省级主管部门公布、所公布疫情属于本行政区域。"] },
   fun national authorized provincial withinArea =>
     (national, FactStatus.all [authorized, provincial, withinArea])⟩

theorem publication_national_eq (national a p w : FactStatus) :
    (publication.expected national a p w).1 = national := rfl

-- 若全国公布恒为否，授权待核时也会漏掉已经确认的全国公布。
example : publication.expected .established .undetermined .established .established =
    (.established, .undetermined) := by decide

example (a p w : FactStatus) :
    (publication.expected .negated a p w).1 = .negated := rfl

theorem regional_iff (c a p w : FactStatus) :
    (publication.expected c a p w).2 = .established ↔
      a = .established ∧ p = .established ∧ w = .established := by
  simp [publication, FactStatus.all, FactStatus.and_eq_established_iff]

theorem recognition_without_publication (o n r c : FactStatus) :
    recognition.expected .established o .established n r = .established ∧
    (publication.expected c .undetermined .established .established).2 = .undetermined := by
  exact ⟨rfl, rfl⟩

/-! ## 按一类处理与跨区实行封锁 -/

@[legal_model] def firstRegime :
    LegalModel (Option Category → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 42 "1"
        "二、三类动物疫病呈暴发性流行时，按照一类动物疫病处理。"
     methods := [.literal, .systematic]
     conclusion := "一类直接适用，另两类须呈暴发性流行。类别不明但暴发性流行已定时，各类结论相同。"
     scopeNote := "限已发生本法所列动物疫病。处理方式不改变名录。"
     supporting := [⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1" "发生一类动物疫病时，应当采取下列控制措施：", .relatedProvision, "统领句限定发生的疫病类别。"⟩,
       ⟨categories.reading.source, .relatedProvision, "名录提供三类输入。"⟩]
     externalFacts := ["当时名录类别与暴发性流行的认定。"] },
   fun category outbreak =>
     match category with
     | some .first => .established
     | some .second | some .third => outbreak
     | none => FactStatus.or .undetermined outbreak⟩

theorem first_iff (c : Option Category) (b : FactStatus) :
    firstRegime.expected c b = .established ↔ c = some .first ∨ b = .established := by
  cases c with
  | none => cases b <;> decide
  | some k => cases k <;> cases b <;> decide

theorem unknown_category (b : FactStatus) :
    firstRegime.expected none b =
      if b = .established then .established else .undetermined := by
  cases b <;> decide

/-- 三种空间对象分别核查，不能只划疫区。 -/
@[legal_model, legal_non_action] inductive Zone where
  | focus | infected | threatened
  deriving DecidableEq, Repr

@[legal_model] def firstZones :
    LegalModel (List Zone) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1.1"
        "划定疫点、疫区、受威胁区"
     methods := [.literal, .systematic]
     conclusion := "第38条要求所在地县级以上地方人民政府农业农村主管部门划定全部三种区域。"
     scopeNote := "只列划定对象，不确定地理边界。"
     supporting := [⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1" "发生一类动物疫病时，应当采取下列控制措施：", .relatedProvision, "统领句限定发生的疫病类别。"⟩,
       ⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1.1" "所在地县级以上地方人民政府农业农村主管部门应当立即派人到现场，划定疫点、疫区、受威胁区", .relatedProvision, "明确划定机关。"⟩] },
   [.focus, .infected, .threatened]⟩

@[legal_model] def firstZoneTerms : LegalModel.EnumerationMapping firstZones :=
  { entries := [("疫点", [.focus]), ("疫区", [.infected]), ("受威胁区", [.threatened])] }

@[legal_model] def secondZones :
    LegalModel (List Zone) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 39 "1.1"
        "划定疫点、疫区、受威胁区"
     methods := [.literal, .systematic]
     conclusion := "第39条要求所在地县级以上地方人民政府农业农村主管部门划定全部三种区域。"
     scopeNote := "只列划定对象，不确定地理边界。"
     supporting := [⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 39 "1" "发生二类动物疫病时，应当采取下列控制措施：", .relatedProvision, "统领句限定发生的疫病类别。"⟩,
       ⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 39 "1.1" "所在地县级以上地方人民政府农业农村主管部门应当划定疫点、疫区、受威胁区", .relatedProvision, "明确划定机关。"⟩] },
   [.focus, .infected, .threatened]⟩

@[legal_model] def secondZoneTerms : LegalModel.EnumerationMapping secondZones :=
  { entries := [("疫点", [.focus]), ("疫区", [.infected]), ("受威胁区", [.threatened])] }

@[legal_model] def zoning :
    LegalModel (Option Category → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 39 "1.1"
        "（一）所在地县级以上地方人民政府农业农村主管部门应当划定疫点、疫区、受威胁区；"
     methods := [.literal, .systematic]
     conclusion := "二类无论是否暴发均须划三区。按一类处理还须及时报请本级政府封锁。"
     scopeNote := "输出依次为划区义务与报请义务是否由所查条文触发，不判实际履行。"
     supporting := [⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 39 "1" "发生二类动物疫病时，应当采取下列控制措施：", .relatedProvision, "统领句限定发生的疫病类别。"⟩, ⟨firstRegime.reading.source, .relatedProvision, "二、三类暴发性流行时适用一类处理规则。"⟩,
       ⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1.1" "（一）所在地县级以上地方人民政府农业农村主管部门应当立即派人到现场，划定疫点、疫区、受威胁区，调查疫源，及时报请本级人民政府对疫区实行封锁。", .relatedProvision, "一类的划区与报请义务。"⟩]
     externalFacts := ["已发生疫情的类别及暴发性流行事实。"] },
   fun category outbreak =>
     let request := firstRegime.expected category outbreak
     (if category = some .second then .established else request, request)⟩

theorem second_duties (b : FactStatus) :
    zoning.expected (some .second) b = (.established, b) ∧
    zoning.expected (some .third) b = (b, b) := by
  cases b <;> decide

theorem zone_scope (z : Zone) (b : FactStatus) :
    z ∈ firstZones.expected ∧ z ∈ secondZones.expected ∧
    zoning.expected (some .first) b = (.established, .established) := by
  cases z <;> cases b <;> decide

theorem zoning_unknown (b : FactStatus) :
    zoning.expected none b = (firstRegime.expected none b, firstRegime.expected none b) := by
  rfl

@[legal_model] def crossRegion :
    LegalModel (Option Category → FactStatus → Option Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1.1"
        "疫区范围涉及两个以上行政区域的，由有关行政区域共同的上一级人民政府对疫区实行封锁，或者由各有关行政区域的上一级人民政府共同对疫区实行封锁。"
     methods := [.literal, .systematic]
     conclusion := "两个以上含两个。共同的上一级政府实行或各方上一级政府共同行使，任一即符合跨区直接路径。"
     scopeNote := "零个区域与已有疫区矛盾，数量不明也不作判断。本级报请和责成下级另核。"
     supporting := [⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1" "发生一类动物疫病时，应当采取下列控制措施：", .relatedProvision, "统领句限定发生的疫病类别。"⟩, ⟨firstRegime.reading.source, .relatedProvision, "二、三类暴发性流行时适用一类处理规则。"⟩]
     externalFacts := ["类别、暴发性流行、不同有关行政区域数、共同上一级实施、各方上一级共同实施。"] },
   fun category outbreak count common joint =>
     match count with
     | none | some 0 => .undetermined
     | some n => ((firstRegime.expected category outbreak).and
         (.ofBool (decide (2 ≤ n)))).and (common.or joint)⟩

theorem cross_iff (k : Option Category) (b c j : FactStatus) (n : Nat) :
    crossRegion.expected k b (some n) c j = .established ↔
      (k = some .first ∨ b = .established) ∧ 2 ≤ n ∧
      (c = .established ∨ j = .established) := by
  cases n with
  | zero => simp [crossRegion]
  | succ n =>
    have alt : c.or j = .established ↔ c = .established ∨ j = .established := by
      cases c <;> cases j <;> decide
    by_cases h : 1 ≤ n <;> simp [h, crossRegion, FactStatus.and_eq_established_iff, first_iff, alt,
      FactStatus.ofBool]

theorem region_limits (k : Option Category) (b c j : FactStatus) :
    crossRegion.expected k b none c j = .undetermined ∧
    crossRegion.expected k b (some 0) c j = .undetermined ∧
    crossRegion.expected k b (some 1) c j = .negated ∧
    crossRegion.expected k b (some 2) c j = crossRegion.expected k b (some 3) c j := by
  simp [crossRegion]
  cases firstRegime.expected k b <;> rfl

example : crossRegion.expected (some .third) .established (some 2) .negated .established =
    .established := by decide

@[legal_model] def direction :
    LegalModel (Option Category → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1.1"
        "必要时，上级人民政府可以责成下级人民政府对疫区实行封锁；"
     methods := [.literal, .systematic]
     conclusion := "另判上级政府有无必要时责成下级的权限，不增设跨区门槛。"
     scopeNote := "只核权限，不推断已经责成或下级已实施。"
     supporting := [⟨.inEdition ⟨"cn_05_027", "2021-05-01"⟩ 38 "1" "发生一类动物疫病时，应当采取下列控制措施：", .relatedProvision, "统领句限定发生的疫病类别。"⟩, ⟨firstRegime.reading.source, .relatedProvision, "二、三类暴发性流行时适用一类处理规则。"⟩]
     externalFacts := ["类别、暴发性流行、必要性、两政府的上下级关系。"] },
   fun category outbreak necessary hierarchy =>
     ((firstRegime.expected category outbreak).and necessary).and hierarchy⟩

theorem direction_iff (k : Option Category) (b n h : FactStatus) :
    direction.expected k b n h = .established ↔
      (k = some .first ∨ b = .established) ∧ n = .established ∧ h = .established := by
  simp [direction, FactStatus.and_eq_established_iff, first_iff, and_assoc]

@[legal_model] def release :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_027", "2021-05-01"⟩ 40 "1"
        "疫点、疫区、受威胁区的撤销和疫区封锁的解除，按照国务院农业农村主管部门规定的标准和程序评估后，由原决定机关决定并宣布。"
     methods := [.literal]
     conclusion := "解除疫区封锁要求按规定标准和程序先评估，再由原决定机关决定并宣布。"
     scopeNote := "只核本条解除手续。原机关按原决定查证，不从实施机关推定。重大疫情另查应急条例。"
     externalFacts := ["按规定标准评估、按规定程序评估、评估后原决定机关作出解除决定、该机关宣布该决定。"] },
   fun standards procedure laterDecision announcement =>
     FactStatus.all [standards, procedure, laterDecision, announcement]⟩

theorem release_iff (s p d a : FactStatus) :
    release.expected s p d a = .established ↔
      s = .established ∧ p = .established ∧ d = .established ∧ a = .established := by
  simp [release, FactStatus.all, FactStatus.and_eq_established_iff]

example : release.expected .established .established .established .undetermined =
    .undetermined := by decide

-- 回归核对主引与辅引的条号顺序。尤其防止相同的划区文字掩盖错条。
example :
    [categories.reading, revision.reading, dogKeeping.reading, reporting.reading,
     recognition.reading, localAuthorities.reading, earlyDecision.reading,
     publication.reading, firstRegime.reading, firstZones.reading, secondZones.reading,
     zoning.reading, crossRegion.reading, direction.reading, release.reading].map
       (fun r => r.source.provision.article :: r.supporting.map (·.source.provision.article)) =
    [[4], [4], [30], [31], [32], [32], [32], [36], [42, 38, 4], [38, 38, 38],
     [39, 39, 39], [39, 39, 42, 38], [38, 38, 42], [38, 38, 42], [40]] := rfl

example : localRefs.referent localGovernmentType =
    some (.organizationType localGovernmentType) := rfl

end CnLaw.Semantics.Economic.AnimalEpidemic.ControlAuthority
