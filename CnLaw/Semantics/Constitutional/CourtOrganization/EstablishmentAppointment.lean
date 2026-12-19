import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国人民法院组织法》人民法庭、审判庭与法官任免
2018-10-26 修订，2019-01-01 施行。第26、27条核机构设置与裁判归属，
第42、44条核选举、提请任免和撤换，第46、48条核员额管理和助理任职。
每次核同一法院和同一事项。否定仅表示所核条件不满足，未核实或资料冲突用未决。
-/
namespace CnLaw.Semantics.Constitutional.CourtOrganization.EstablishmentAppointment
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

/-- 第26条的三方面情况。核是否据以考虑，不设最低人口或案件数。 -/
@[legal_model, legal_non_action] inductive Factor where
  | region | population | cases
  deriving DecidableEq

@[legal_model] def factors : LegalModel (List Factor) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 26 "1" "地区、人口和案件情况"
     methods := [.literal]
     conclusion := "和字连接三方面，案件情况不限于件数。"
     scopeNote := "只列人民法庭设置依据。" }, [.region, .population, .cases]⟩

@[legal_model] def factorTerms : LegalModel.EnumerationMapping factors where
  entries := [("地区", [.region]), ("人口", [.population]), ("案件情况", [.cases])]

@[legal_model] def tribunalBasis : LegalModel (FactStatus → (Factor → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 26 "1"
       "基层人民法院根据地区、人口和案件情况，可以设立若干人民法庭。"
     methods := [.literal]
     conclusion := "确认基层法院后，逐项查设置考虑是否齐备。"
     scopeNote := "不决定是否实际设立、设立数量或设立行为效力。"
     externalFacts := ["基层法院身份及各方面是否作为设置依据。"] },
   fun basic considered => if basic = .established then
     FactStatus.all (factors.expected.map considered) else .undetermined⟩

theorem tribunal_basis_iff (b : FactStatus) (f : Factor → FactStatus) :
    tribunalBasis.expected b f = .established ↔
      b = .established ∧ f .region = .established ∧ f .population = .established ∧
      f .cases = .established := by
  cases b <;> simp [tribunalBasis, factors, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 一项待核与一项确定未考虑有别，主体不符则不能套用本款。 -/
theorem tribunal_missing_factor (s : FactStatus) :
    tribunalBasis.expected .established (fun | .cases => s | _ => .established) = s ∧
    tribunalBasis.expected .negated (fun _ => s) = .undetermined := by
  cases s <;> decide

/-- 人民法庭作出的两类裁判。 -/
@[legal_model, legal_non_action] inductive Document where
  | judgment | ruling
  deriving DecidableEq

@[legal_model] def documents : LegalModel (List Document) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 26 "2" "人民法庭的判决和裁定"
     methods := [.literal]
     conclusion := "归属规则明列两种文书。"
     scopeNote := "不扩及调解书。" }, [.judgment, .ruling]⟩

@[legal_model] def documentTerms : LegalModel.EnumerationMapping documents where
  entries := [("判决", [.judgment]), ("裁定", [.ruling])]

@[legal_model] def tribunalAttribution :
    LegalModel (FactStatus → Option Document → Option Document) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 26 "2"
       "人民法庭是基层人民法院的组成部分。人民法庭的判决和裁定即基层人民法院的判决和裁定。"
     methods := [.literal]
     conclusion := "以作出裁判的人民法庭所属基层法院为归属法院，文种不变。"
     scopeNote := "不从设置考虑倒推实际隶属，不判断生效。"
     externalFacts := ["作出裁判的人民法庭是否隶属待核基层法院、裁判文种。冲突按未核处理。"] },
   fun belongs doc => match doc with
     | some k => if belongs = .established ∧ k ∈ documents.expected then some k else none
     | none => none⟩

/-- 只有确认隶属和文种才向该基层法院归属，缺证时不另猜法院。 -/
theorem tribunal_parent_document (b : FactStatus) (d : Option Document) :
    (tribunalAttribution.expected b d = none ↔ b ≠ .established ∨ d = none) ∧
    ∀ k, tribunalAttribution.expected .established (some k) = some k := by
  constructor
  · cases d with
    | none => simp [tribunalAttribution]
    | some k => cases k <;> cases b <;> decide
  · intro k
    cases k <;> rfl

/-- 法官员额较少这一条件适用的两级法院。 -/
@[legal_model, legal_non_action] inductive Tier where
  | intermediate | basic
  deriving DecidableEq

@[legal_model] def tiers : LegalModel (List Tier) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 27 "1" "中级人民法院和基层人民法院"
     methods := [.literal]
     conclusion := "本句并列中级和基层两级。"
     scopeNote := "仅限本句特定安排。" }, [.intermediate, .basic]⟩

@[legal_model] def tierTerms : LegalModel.EnumerationMapping tiers where
  entries := [("中级人民法院", [.intermediate]), ("基层人民法院", [.basic])]

/-- 第27条第一款后句允许的两种安排，限审判庭。 -/
@[legal_model, legal_non_action] inductive Layout where
  | combined | withoutDivision
  deriving DecidableEq

@[legal_model] def layouts : LegalModel (List Layout) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 27 "1" "可以设综合审判庭或者不设审判庭"
     methods := [.literal]
     conclusion := "或者连接两种组织形态。"
     scopeNote := "不含综合业务机构。" }, [.combined, .withoutDivision]⟩

@[legal_model] def layoutTerms : LegalModel.EnumerationMapping layouts where
  entries := [("设综合审判庭", [.combined]), ("不设审判庭", [.withoutDivision])]

@[legal_model] def divisionBasis :
    LegalModel (Option Tier → FactStatus → Option Layout → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 27 "1"
       "法官员额较少的中级人民法院和基层人民法院，可以设综合审判庭或者不设审判庭。"
     methods := [.literal]
     conclusion := "员额较少修饰并列的两级法院，两种安排共用该条件。"
     scopeNote := "只核后句依据，不否定其他设置依据。"
     externalFacts := ["核实属于两级之一才传入层级，层级或安排未明或不在本句内用 none。员额较少由外部核定。"] },
   fun tier few plan =>
     if tier ∈ (tiers.expected.map some) ∧ plan ∈ (layouts.expected.map some) then few
     else .undetermined⟩

theorem division_layout_scope (t : Tier) (f : FactStatus) (l : Layout) :
    divisionBasis.expected (some t) f (some l) = f ∧
    divisionBasis.expected none f (some l) = .undetermined ∧
    divisionBasis.expected (some t) f none = .undetermined ∧
    divisionBasis.expected none f none = .undetermined := by
  cases t <;> cases f <;> cases l <;> decide

/-- 第42条第一款提请任免的职位。庭长和副庭长也出现在第二款。 -/
@[legal_model, legal_non_action] inductive Office where
  | vicePresident | committeeMember | director | deputyDirector | judge
  deriving DecidableEq

@[legal_model] def courtPosts : LegalModel (List Office) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 42 "1"
       "副院长、审判委员会委员、庭长、副庭长和审判员"
     methods := [.literal]
     conclusion := "院长另由选举产生，后半句列出五种任免职位。"
     scopeNote := "限最高人民法院。" },
   [.vicePresident, .committeeMember, .director, .deputyDirector, .judge]⟩

@[legal_model] def courtPostTerms : LegalModel.EnumerationMapping courtPosts where
  entries := [("副院长", [.vicePresident]), ("审判委员会委员", [.committeeMember]),
    ("庭长", [.director]), ("副庭长", [.deputyDirector]), ("审判员", [.judge])]

@[legal_model] def presidentElection : LegalModel (Option OrgId → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 42 "1"
       "最高人民法院院长由全国人民代表大会选举"
     methods := [.literal]
     conclusion := "核对选举机关是否为全国人大。"
     scopeNote := "仅核最高人民法院院长选举的机关要件。"
     externalFacts := ["选举机关标识。"] },
   fun actor => match actor with
     | some id => .ofBool (id == npcOrgId)
     | none => .undetermined⟩

@[legal_model] def courtAppointment :
    LegalModel (Office → FactStatus → Option OrgId → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 42 "1"
       "最高人民法院院长由全国人民代表大会选举，副院长、审判委员会委员、庭长、副庭长和审判员由院长提请全国人民代表大会常务委员会任免。"
     methods := [.literal]
     conclusion := "对最高人民法院五类职位，院长提请与常委会任免缺一不可。"
     scopeNote := "仅核提请及任免机关，不核任职资格。"
     externalFacts := ["是否由最高人民法院院长事先提请、任免机关。"] },
   fun post proposed actor => if post ∈ courtPosts.expected then
     proposed.and (match actor with
       | some id => if id = npcscOrgId then .established else .negated
       | none => .undetermined)
     else .undetermined⟩

@[legal_model] def circuitPosts : LegalModel (List Office) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 42 "2" "最高人民法院巡回法庭庭长、副庭长"
     methods := [.literal]
     conclusion := "本款单列巡回法庭正副庭长。"
     scopeNote := "不推定其他职位适用本款。" }, [.director, .deputyDirector]⟩

@[legal_model] def circuitPostTerms : LegalModel.EnumerationMapping circuitPosts where
  entries := [("庭长", [.director]), ("副庭长", [.deputyDirector])]

@[legal_model] def circuitAppointment :
    LegalModel (Office → FactStatus → Option OrgId → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 42 "2"
       "最高人民法院巡回法庭庭长、副庭长，由最高人民法院院长提请全国人民代表大会常务委员会任免。"
     methods := [.literal]
     conclusion := "第二款另列的正副庭长沿用第一款的提请人和任免机关。"
     scopeNote := "仅核第二款，不以未列入否定第一款。"
     supporting := [⟨courtAppointment.reading.source, .relatedProvision, "对照同一任免程序。"⟩] },
   fun post proposed actor => if post ∈ circuitPosts.expected then
     courtAppointment.expected post proposed actor else .undetermined⟩

/-- 已知选举机关时，仅全国人大符合条件。机关不明时的未决结论见下方任免对照。 -/
theorem spc_president_election_iff (id : OrgId) :
    (presidentElection.expected (some id) = .established ↔ id = npcOrgId) ∧
    (presidentElection.expected (some id) = .negated ↔ id ≠ npcOrgId) := by
  by_cases h : id = npcOrgId
  · simp [presidentElection, FactStatus.ofBool, h]
  · simp [presidentElection, beq_eq_false_iff_ne.mpr h, FactStatus.ofBool, h]

-- 若仅排除全国人大常委会，地方人大这一示例机关就会被误判为符合条件。
example : presidentElection.expected (some ⟨"example-local-congress"⟩) = .negated := by
  decide

/-- 同一机关不能在两条路径之间互换。 -/
theorem spc_election_vs_appointment (o : Office) (p : FactStatus) :
    presidentElection.expected (some npcOrgId) = .established ∧
    presidentElection.expected (some npcscOrgId) = .negated ∧
    presidentElection.expected none = .undetermined ∧
    courtAppointment.expected o p (some npcOrgId) = .negated ∧
    courtAppointment.expected o p (some npcscOrgId) = p ∧
    (courtAppointment.expected o p none = .undetermined ↔ p ≠ .negated) := by
  cases o <;> cases p <;> decide

theorem circuit_director_route (o : Office) (p : FactStatus) (a : Option OrgId) :
    (circuitAppointment.expected o p a = .established ↔
      (o = .director ∨ o = .deputyDirector) ∧ p = .established ∧ a = some npcscOrgId) ∧
    (o ≠ .director → o ≠ .deputyDirector → circuitAppointment.expected o p a = .undetermined) := by
  cases o <;> cases a <;>
    simp [circuitAppointment, circuitPosts, courtAppointment, courtPosts,
      FactStatus.and_eq_established_iff]

/-- 机关不明时，已知缺少提请仍可否定程序要件，不能否定本款未列的职位。 -/
theorem circuit_unidentified_authority (o : Office) (p : FactStatus) :
    circuitAppointment.expected o p none = .undetermined ↔
      (o ≠ .director ∧ o ≠ .deputyDirector) ∨ p ≠ .negated := by
  cases o <;> cases p <;> decide

/-- 同一地方院长的两项独立判断。第一项核人大是否有罢免权，第二项核报批义务，第三项核应报未报。 -/
@[legal_model] def localRemoval :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 44 "2"
       "各级人民代表大会有权罢免由其选出的人民法院院长。在地方人民代表大会闭会期间，本级人民代表大会常务委员会认为人民法院院长需要撤换的，应当报请上级人民代表大会常务委员会批准。"
     methods := [.literal]
     conclusion := "人大罢免权取决于选出关系，报请上级常委会批准取决于闭会与本级常委会判断。"
     scopeNote := "限地方人大及其常委会，不推定已经获批或已经撤换。"
     externalFacts := ["该人大是否选出该院长、是否闭会、本级常委会是否认为需要撤换、是否已报请上级常委会批准。"] },
   fun elected recess needed referred =>
     let duty := recess.and needed
     (elected, duty, duty.and referred.not)⟩

/-- 闭会、撤换意见和报请情况均不改变罢免权一列，选出关系未明时该列也未决。 -/
theorem local_recall_eq_elected (elected recess needed referred : FactStatus) :
    (localRemoval.expected elected recess needed referred).1 = elected := by
  rfl

-- 若已报请就否定罢免权，四项均肯定时首列会误变为否定。
example : localRemoval.expected .established .established .established .established =
    (.established, .established, .negated) := by
  rfl

theorem local_replacement_referral (e r n a : FactStatus) :
    ((localRemoval.expected e r n a).2.1 = .established ↔
      r = .established ∧ n = .established) ∧
    ((localRemoval.expected e r n a).2.2 = .established ↔
      r = .established ∧ n = .established ∧ a = .negated) := by
  cases a <;> simp [localRemoval, FactStatus.and_eq_established_iff, FactStatus.not]

theorem local_recall_distinction (e n : FactStatus) :
    localRemoval.expected .established .negated n .negated =
      (.established, .negated, .negated) ∧
    localRemoval.expected e .established .established .undetermined =
      (e, .established, .undetermined) := by
  cases n <;> exact ⟨rfl, rfl⟩

/-- 同一员额事项按最高人民法院与地方各级人民法院分流，其他法院另核。 -/
@[legal_model] def quotaManagement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 46 "2"
       "最高人民法院法官员额由最高人民法院商有关部门确定。地方各级人民法院法官员额，在省、自治区、直辖市内实行总量控制、动态管理。"
     methods := [.literal]
     conclusion := "最高法院须由本院商有关部门确定，地方须兼有省级范围的总量控制与动态管理。"
     scopeNote := "不计算具体员额，两种属性须一肯一否才选路，属保守核验约定。"
     externalFacts := ["最高法院属性、地方属性、本院确定、商有关部门、省级范围总量控制和动态管理。"] },
   fun supreme localCourt determined consulted total dynamic =>
     match supreme, localCourt with
     | .established, .negated => determined.and consulted
     | .negated, .established => total.and dynamic
     | _, _ => .undetermined⟩

theorem spc_quota_consultation (d c t m : FactStatus) :
    quotaManagement.expected .established .negated d c t m = .established ↔
      d = .established ∧ c = .established :=
  FactStatus.and_eq_established_iff d c

theorem local_quota_controls (d c t m : FactStatus) :
    quotaManagement.expected .negated .established d c t m = .established ↔
      t = .established ∧ m = .established :=
  FactStatus.and_eq_established_iff t m

/-- 两种属性同时成立、均不成立或有待核定时，不套用任何一条路径。 -/
theorem quota_identity_conflict (s d c t m : FactStatus) :
    quotaManagement.expected s s d c t m = .undetermined ∧
    quotaManagement.expected .undetermined s d c t m = .undetermined ∧
    quotaManagement.expected s .undetermined d c t m = .undetermined := by
  cases s <;> exact ⟨rfl, rfl, rfl⟩

/-- 先查助理资格和在任命前完成遴选，再查法官任免程序。 -/
@[legal_model] def assistantRoute :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_003", "2019-01-01"⟩ 48 "2"
       "符合法官任职条件的法官助理，经遴选后可以按照法官任免程序任命为法官。"
     methods := [.literal]
     conclusion := "分列任命前提与含任免程序在内的条件，遴选本身不产生任命效果。"
     scopeNote := "只核本款路径，不认定实际取得法官身份。"
     externalFacts := ["法官助理身份、法官任职条件、任命前是否已经遴选、是否遵循法官任免程序。"] },
   fun assistant qualified selectedBefore procedure =>
     if assistant = .established then
       let ready := qualified.and selectedBefore
       (ready, ready.and procedure)
     else (.undetermined, .undetermined)⟩

theorem assistant_judge_conditions (a q s p : FactStatus) :
    ((assistantRoute.expected a q s p).1 = .established ↔
      a = .established ∧ q = .established ∧ s = .established) ∧
    ((assistantRoute.expected a q s p).2 = .established ↔
      a = .established ∧ q = .established ∧ s = .established ∧ p = .established) := by
  cases a <;> simp [assistantRoute, FactStatus.and_eq_established_iff, and_assoc]

theorem assistant_selection_limit (p : FactStatus) :
    assistantRoute.expected .established .established .established p = (.established, p) ∧
    assistantRoute.expected .established .established .negated p = (.negated, .negated) ∧
    assistantRoute.expected .negated .established .established p = (.undetermined, .undetermined) := by
  cases p <;> decide

-- 逐项固定主引及辅引的条款，防止同文错位。
example :
    [factors.reading, tribunalBasis.reading, documents.reading, tribunalAttribution.reading,
     tiers.reading, layouts.reading, divisionBasis.reading, courtPosts.reading, presidentElection.reading,
     courtAppointment.reading, circuitPosts.reading, circuitAppointment.reading,
     localRemoval.reading, quotaManagement.reading, assistantRoute.reading].map
      (fun r => let p := r.source.provision
                ((p.article, p.paragraph), r.supporting.map fun s =>
                  (s.source.provision.article, s.source.provision.paragraph))) =
    [((26,"1"),[]), ((26,"1"),[]), ((26,"2"),[]), ((26,"2"),[]),
     ((27,"1"),[]), ((27,"1"),[]), ((27,"1"),[]), ((42,"1"),[]), ((42,"1"),[]),
     ((42,"1"),[]), ((42,"2"),[]), ((42,"2"),[(42,"1")]),
     ((44,"2"),[]), ((46,"2"),[]), ((48,"2"),[])] := rfl

end CnLaw.Semantics.Constitutional.CourtOrganization.EstablishmentAppointment
