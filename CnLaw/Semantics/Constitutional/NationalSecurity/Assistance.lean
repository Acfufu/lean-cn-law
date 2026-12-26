import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 中华人民共和国国家安全法（2015-07-01 通过、公布并施行，主席令第二十九号）
国务院港澳事务办公室 https://www.hmo.gov.cn/2026/08/21/ARTIcuwazGbc8RA03iaXrFEu260821.shtml

第六章第80条行为保护、请求保护 → 第81条补偿与抚恤优待。
按同一支持、协助国家安全工作事件核定。未核定的事实保留为待定；
否定仅排除本条对应路径。单版建模，不判断历史适用或实际给付。
-/

namespace CnLaw.Semantics.NationalSecurity
open CnLaw.Organization

@[legal_source] def art80p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_040", "2015-07-01", 80, "1"⟩
  quotation := "公民和组织支持、协助国家安全工作的行为受法律保护。"

/-- 公民和组织分别属于行为保护的主体范围。 -/
@[legal_model, legal_non_action] inductive Actor where
  | citizen  -- 公民
  | organization  -- 组织
  deriving DecidableEq, Repr

@[legal_model] def actors : LegalModel (List Actor) :=
  ⟨{ source := art80p1
     methods := [.literal]
     conclusion := "公民和组织分别属于行为保护的主体范围。"
     scopeNote := "不据称谓认定具体主体资格。" },
   [.citizen, .organization]⟩

@[legal_model] def actorsMapping : LegalModel.EnumerationMapping actors where
  entries := [("公民", [.citizen]), ("组织", [.organization])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

/-- 身份按类别分别核定，行为是否属于支持、协助国家安全工作另行核定。 -/
@[legal_model] def protectedConduct :
    LegalModel ((Actor → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := art80p1
     methods := [.literal]
     conclusion := "属于任一明列主体且行为属于支持、协助国家安全工作，即受行为保护，无须已遇险。"
     scopeNote := "只判断行为保护，不确定具体措施。"
     externalFacts := ["同一行为人的主体资格和行为性质。"] },
   fun identity conduct =>
     (actors.expected.foldr (fun a rest => (identity a).or rest) .negated).and conduct⟩

theorem protected_iff (id : Actor → FactStatus) (c : FactStatus) :
    protectedConduct.expected id c = .established ↔
      (id .citizen = .established ∨ id .organization = .established) ∧ c = .established := by
  change ((id .citizen).or ((id .organization).or .negated)).and c = _ ↔ _
  rw [FactStatus.and_eq_established_iff]
  simp [FactStatus.or_eq_established_iff]

@[legal_source] def art80p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_040", "2015-07-01", 80, "2"⟩
  quotation := "因支持、协助国家安全工作，本人或者其近亲属的人身安全面临危险的，可以向公安机关、国家安全机关请求予以保护。公安机关、国家安全机关应当会同有关部门依法采取保护措施。"

/-- 危险可及本人或其近亲属，二者不要求同时遇险。 -/
@[legal_model, legal_non_action] inductive Person where
  | participant  -- 本人
  | relative  -- 近亲属
  deriving DecidableEq, Repr

@[legal_model] def persons : LegalModel (List Person) :=
  ⟨{ source := art80p2
     methods := [.literal]
     conclusion := "危险可及本人或其近亲属，二者不要求同时遇险。"
     scopeNote := "不移植其他法律的近亲属定义。" },
   [.participant, .relative]⟩

@[legal_model] def personsMapping : LegalModel.EnumerationMapping persons where
  entries := [("本人", [.participant]), ("近亲属", [.relative])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

/-- 两类机关均为明列请求对象，会同采取措施的有关部门不因此列为请求对象。 -/
@[legal_model, legal_non_action] inductive Authority where
  | police  -- 公安机关
  | security  -- 国家安全机关
  deriving DecidableEq, Repr

@[legal_model] def recipients : LegalModel (List Authority) :=
  ⟨{ source := art80p2
     methods := [.literal]
     conclusion := "两类机关均为明列请求对象，会同采取措施的有关部门不因此列为请求对象。"
     scopeNote := "不判断具体地域管辖或机关履职情况。" },
   [.police, .security]⟩

@[legal_model] def recipientsMapping : LegalModel.EnumerationMapping recipients where
  entries := [("公安机关", [.police]), ("国家安全机关", [.security])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_organization_use] def recipientsRefs :
    OrganizationReferences recipientsMapping :=
  recipientsMapping.orgRefs fun
    | .police => some (.organizationType CnLaw.Semantics.OrganizationAuthority.publicSecurityType)
    | .security => none

/-- 按受险人分别输入由该行为引起的人身危险，避免把一人的危险与另一人的因果关系拼接。 -/
@[legal_model] def request :
    LegalModel (FactStatus → (Person → FactStatus) → FactStatus) :=
  ⟨{ source := art80p2
     methods := [.literal, .systematic]
     supporting := [⟨art80p1, .relatedProvision, "同版第一款的支持、协助行为背景。"⟩]
     conclusion := "支持、协助行为与至少一类人的人身危险有因果联系即可请求保护。"
     scopeNote := "仅判断向明列机关请求的条件，不以已提出请求为机关履职的必要条件。"
     externalFacts := ["行为性质、自然人身份、亲属关系以及每类人因该行为面临的人身危险。"] },
   fun conduct danger =>
     conduct.and (persons.expected.foldr (fun p rest => (danger p).or rest) .negated)⟩

theorem request_iff (c : FactStatus) (d : Person → FactStatus) :
    request.expected c d = .established ↔ c = .established ∧
      (d .participant = .established ∨ d .relative = .established) := by
  change c.and ((d .participant).or ((d .relative).or .negated)) = _ ↔ _
  rw [FactStatus.and_eq_established_iff]
  simp [FactStatus.or_eq_established_iff]

/-- 本人确定无险时，近亲属危险待核与确定无险不能混同。 -/
theorem relative_controls (r : FactStatus) :
    request.expected .established (fun | .participant => .negated | .relative => r) = r := by
  cases r <;> decide

/-- 条件成立时的明列请求对象；待定时不能把名单解释成空集。 -/
@[legal_model] def requestTargets : LegalModel (FactStatus → Option (List Authority)) :=
  ⟨{ source := art80p2
     methods := [.literal]
     conclusion := "可以请求保护时列出两类机关，不要求同时向二者申请。"
     scopeNote := "参数是本款请求条件的核定结果，不判断机关采取何种措施。"
     assumptions := ["none 表示条件待定，空表表示本款未触发。"] },
   fun status => match status with
     | .established => some recipients.expected
     | .negated => some []
     | .undetermined => none⟩

theorem targets_iff (s : FactStatus) :
    (requestTargets.expected s = some [.police, .security] ↔ s = .established) ∧
    (requestTargets.expected s = some [] ↔ s = .negated) ∧
    (requestTargets.expected s = none ↔ s = .undetermined) := by
  cases s <;> decide

@[legal_source] def art81 : LawSource.SourceText where
  provision := ⟨.registered "cn_02_040", "2015-07-01", 81, "1"⟩
  quotation := "公民和组织因支持、协助国家安全工作导致财产损失的，按照国家有关规定给予补偿；造成人身伤害或者死亡的，按照国家有关规定给予抚恤优待。"

/-- 财产损失与人身伤害、死亡分属两个给付分支。 -/
@[legal_model, legal_non_action] inductive Harm where
  | property  -- 财产损失
  | injury  -- 人身伤害
  | death  -- 死亡
  deriving DecidableEq, Repr

@[legal_model] def harms : LegalModel (List Harm) :=
  ⟨{ source := art81
     methods := [.literal]
     conclusion := "财产损失与人身伤害、死亡分属两个给付分支。"
     scopeNote := "分别核定，未假设损害互斥。" },
   [.property, .injury, .death]⟩

@[legal_model] def harmsMapping : LegalModel.EnumerationMapping harms where
  entries := [("财产损失", [.property]), ("人身伤害", [.injury]), ("死亡", [.death])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

/-- 第一分量为补偿，第二分量为抚恤优待。每项损害事实均含与该行为的因果联系。 -/
@[legal_model] def benefits :
    LegalModel ((Actor → FactStatus) → FactStatus → (Harm → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := art81
     methods := [.literal, .systematic]
     supporting := [⟨art80p1, .relatedProvision, "同版同一主体与行为范围，复用该判断，不要求另获保护决定。"⟩]
     conclusion := "分号两侧共用主体和行为要件，财损触发补偿，伤或亡触发抚恤优待，分别判断。"
     scopeNote := "只核定条文入口；具体受领人、标准及能否合并给付依国家有关规定另核。"
     externalFacts := ["主体身份、行为性质和各损害与该行为的因果关系。"] },
   fun id conduct loss =>
     let eligible := protectedConduct.expected id conduct
     (eligible.and (loss .property), eligible.and ((loss .injury).or (loss .death)))⟩

theorem compensation_iff (id : Actor → FactStatus) (c : FactStatus) (h : Harm → FactStatus) :
    (benefits.expected id c h).1 = .established ↔
      ((id .citizen = .established ∨ id .organization = .established) ∧ c = .established) ∧
        h .property = .established := by
  change (protectedConduct.expected id c).and (h .property) = _ ↔ _
  rw [FactStatus.and_eq_established_iff, protected_iff]

theorem relief_iff (id : Actor → FactStatus) (c : FactStatus) (h : Harm → FactStatus) :
    (benefits.expected id c h).2 = .established ↔
      ((id .citizen = .established ∨ id .organization = .established) ∧ c = .established) ∧
        (h .injury = .established ∨ h .death = .established) := by
  change (protectedConduct.expected id c).and ((h .injury).or (h .death)) = _ ↔ _
  rw [FactStatus.and_eq_established_iff, protected_iff]
  rw [FactStatus.or_eq_established_iff]

/-- 主体和行为已核定时，财损的三种状态原样保留；
即使财损未明，人身分支仍取决于伤亡证据。 -/
theorem separate_branches (id : Actor → FactStatus) (c : FactStatus) (h : Harm → FactStatus)
    (qualified : protectedConduct.expected id c = .established) :
    benefits.expected id c h =
      (h .property, (h .injury).or (h .death)) := by
  change ((protectedConduct.expected id c).and _, (protectedConduct.expected id c).and _) = _
  rw [qualified]
  cases h .property <;> cases (h .injury).or (h .death) <;> rfl

/-- 行为性质确定不符时，任意损害均不足以单独触发本条。 -/
theorem unrelated_excluded (id : Actor → FactStatus) (h : Harm → FactStatus) :
    benefits.expected id .negated h = (.negated, .negated) := by
  have excluded : protectedConduct.expected id .negated = .negated := by
    change (actors.expected.foldr (fun a rest => (id a).or rest) FactStatus.negated).and
      .negated = .negated
    cases actors.expected.foldr (fun a rest => (id a).or rest) FactStatus.negated <;> rfl
  change ((protectedConduct.expected id .negated).and _,
    (protectedConduct.expected id .negated).and _) = _
  rw [excluded]
  rfl

/-- 一项待核不阻断另一项，死亡无需另证伤害。 -/
example : benefits.expected (fun | .citizen => .established | .organization => .negated)
    .established (fun | .property => .undetermined | .injury => .negated | .death => .established)
    = (.undetermined, .established) := by decide

example : benefits.expected (fun | .citizen => .established | .organization => .negated)
    .established (fun | .death => .negated | _ => .established)
    = (.established, .established) := by decide

example : requestTargets.expected (request.expected .negated (fun _ => .established)) =
    some [] := by decide

open CnLaw.LegalModel

/-! ## 第80条第2款第2句，会同保护的履行核对 -/

/-- 分开记录本句是否适用和适用后的履行情况。 -/
@[legal_model, legal_non_action] inductive Review where
  | outside
  | scopePending
  | applicable (performance : FactStatus)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "个案职责已排除时的核对状态，不评价履行"] Review.outside
attribute [legal_auxiliary "个案职责尚未核定时的核对状态，不能推定未履行"] Review.scopePending
attribute [legal_auxiliary "职责已核定时承载履行三态的结果包装，并非法条列举项"] Review.applicable

/-- 对单个明列机关核对。有关部门是会同对象，不能代替受核机关履行。 -/
@[legal_model] def jointReview :
    LegalModel (Authority → (Authority → FactStatus) → FactStatus → FactStatus → FactStatus → Review) :=
  LegalModel.literal
    { provision := ⟨.registered "cn_02_040", "2015-07-01", 80, "2"⟩
      quotation := "公安机关、国家安全机关应当会同有关部门依法采取保护措施。" }
    "对个案负有本句义务的机关，须会同有关部门、采取保护措施且符合法律要求。"
    "不从是否提出请求推定职责已发生或消灭。未满足本句履行要求不直接等于承担责任。"
    (fun agency applies together taken lawful =>
      match applies agency with
      | .negated => .outside
      | .undetermined => .scopePending
      | .established => .applicable ((together.and taken).and lawful))
    (externalFacts := ["个案中各机关职责是否适用、是否会同有关部门、是否采取措施、合法性。"])

theorem joint_review_iff (a : Authority) (f : Authority → FactStatus) (j t l : FactStatus) :
    (jointReview.expected a f j t l = .outside ↔ f a = .negated) ∧
    (jointReview.expected a f j t l = .scopePending ↔ f a = .undetermined) ∧
    (jointReview.expected a f j t l = .applicable .established ↔
      f a = .established ∧ j = .established ∧ t = .established ∧ l = .established) ∧
    (jointReview.expected a f j t l = .applicable .negated ↔
      f a = .established ∧ (j = .negated ∨ t = .negated ∨ l = .negated)) ∧
    (jointReview.expected a f j t l = .applicable .undetermined ↔
      f a = .established ∧ j ≠ .negated ∧ t ≠ .negated ∧ l ≠ .negated ∧
        (j = .undetermined ∨ t = .undetermined ∨ l = .undetermined)) := by
  cases h : f a <;> simp [jointReview, LegalModel.literal, h]
  all_goals cases j <;> cases t <;> cases l <;> decide

/-! ## 第80、81条，逐人逐项核对同一行为的后果 -/

/-- 每条记录对应同一人的同一后果，分别核定发生和归因。归因指若该后果发生，是否源于该行为。 -/
@[legal_model] structure Consequence where
  occurred : FactStatus
  attributable : FactStatus

/-- 每类后果独立列举。未穷尽时，缺失记录保留待核。 -/
@[legal_model] structure Evidence where
  records : List Consequence
  exhaustive : Bool

/-- 先在同一记录内配对，再跨记录选择。穷尽仅指该类后果的事实调查范围。 -/
@[legal_model] def linked : LegalModel (Evidence → FactStatus) :=
  LegalModel.literal art80p2
    "同一人遇险且该危险因该行为而生才计入。财损、伤、亡也分别按同一后果核对。"
    "仅整理外部认定，不推导因果关系或证明标准。"
    (fun e => (FactStatus.any (e.records.map fun r => r.occurred.and r.attributable)).or
      (if e.exhaustive then .negated else .undetermined))
    (methods := [.literal, .systematic])
    (supporting := [.related art81 "损害和支持、协助行为之间亦须有因果联系。"])
    (externalFacts := ["该类后果逐项发生、归因与调查是否穷尽。"])

theorem linked_iff (e : Evidence) :
    (linked.expected e = .established ↔
      ∃ r ∈ e.records, r.occurred = .established ∧ r.attributable = .established) ∧
    (linked.expected e = .negated ↔
      (∀ r ∈ e.records, r.occurred = .negated ∨ r.attributable = .negated) ∧ e.exhaustive = true) := by
  cases h : e.exhaustive <;>
    simp [linked, LegalModel.literal, h, FactStatus.or_eq_established_iff,
      FactStatus.or_eq_negated_iff, FactStatus.any_eq_established_iff, FactStatus.any_eq_negated_iff,
      FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 自然人场景。近亲属可有多人，各人分别核对。 -/
@[legal_model] def dangerReview : LegalModel (FactStatus → (Person → Evidence) → FactStatus) :=
  request.withExpected (fun c d => request.expected c (fun p => linked.expected (d p)))
    (conclusion := "本人或者任何一名近亲属有可归因的人身危险即可，不跨人拼接。")

theorem danger_review_iff (c : FactStatus) (d : Person → Evidence) :
    (dangerReview.expected c d = .established ↔ c = .established ∧
      ∃ p, ∃ r ∈ (d p).records, r.occurred = .established ∧ r.attributable = .established) ∧
    (dangerReview.expected c d = .negated ↔ c = .negated ∨
      ∀ p, (∀ r ∈ (d p).records, r.occurred = .negated ∨ r.attributable = .negated) ∧
        (d p).exhaustive = true) := by
  change ((c.and ((linked.expected (d .participant)).or
    ((linked.expected (d .relative)).or .negated))) = _ ↔ _) ∧
    ((c.and ((linked.expected (d .participant)).or
    ((linked.expected (d .relative)).or .negated))) = _ ↔ _)
  simp only [FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    (linked_iff _).1, (linked_iff _).2]
  have ex (P : Person → Prop) : (∃ p, P p) ↔ P .participant ∨ P .relative := by
    constructor
    · rintro ⟨p, hp⟩
      cases p
      · exact .inl hp
      · exact .inr hp
    · rintro (h | h)
      · exact ⟨.participant, h⟩
      · exact ⟨.relative, h⟩
  have both (P : Person → Prop) : (∀ p, P p) ↔ P .participant ∧ P .relative :=
    ⟨fun h => ⟨h _, h _⟩, fun h p => by cases p <;> first | exact h.1 | exact h.2⟩
  simp [ex, both]

/-- 逐类核实损害，不把同一事件中另一类损害的因果证据借到本项。 -/
@[legal_model] def lossReview :
    LegalModel ((Actor → FactStatus) → FactStatus → (Harm → Evidence) → FactStatus × FactStatus) :=
  benefits.withExpected (fun id c h => benefits.expected id c (fun k => linked.expected (h k)))
    (conclusion := "财损单独判断，伤亡任选其一，每项均在同一损害记录内核对归因。")

theorem loss_review_iff (id : Actor → FactStatus) (c : FactStatus) (h : Harm → Evidence) :
    let qualifies := (id .citizen = .established ∨ id .organization = .established) ∧ c = .established
    let excluded := (id .citizen = .negated ∧ id .organization = .negated) ∨ c = .negated
    let proven := fun k => ∃ r ∈ (h k).records, r.occurred = .established ∧ r.attributable = .established
    let ruledOut := fun k => (∀ r ∈ (h k).records, r.occurred = .negated ∨ r.attributable = .negated) ∧
      (h k).exhaustive = true
    ((lossReview.expected id c h).1 = .established ↔ qualifies ∧ proven .property) ∧
    ((lossReview.expected id c h).1 = .negated ↔ excluded ∨ ruledOut .property) ∧
    ((lossReview.expected id c h).2 = .established ↔ qualifies ∧ (proven .injury ∨ proven .death)) ∧
    ((lossReview.expected id c h).2 = .negated ↔ excluded ∨ (ruledOut .injury ∧ ruledOut .death)) := by
  simp [lossReview, withExpected, benefits, protectedConduct, actors, List.foldr,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, (linked_iff _).1, (linked_iff _).2]

/-- 固定同一公民和行为，本人无险、无伤亡，仅改变近亲属危险和财损证据。
请求保护与补偿的九种状态组合都可达，任何一项均不能代替另一项。 -/
theorem independent_routes (danger compensation : FactStatus) :
    ∃ relative property : Evidence,
      dangerReview.expected .established
        (fun | .participant => ⟨[], true⟩ | .relative => relative) = danger ∧
      lossReview.expected (fun | .citizen => .established | .organization => .negated)
        .established (fun | .property => property | _ => ⟨[], true⟩) = (compensation, .negated) := by
  let witness : FactStatus → Evidence
    | .established => ⟨[⟨.established, .established⟩], true⟩
    | .negated => ⟨[], true⟩
    | .undetermined => ⟨[], false⟩
  refine ⟨witness danger, witness compensation, ?_⟩
  constructor
  · cases danger <;> rfl
  · cases compensation <;> rfl

/-- 机关不同，适用情况可以不同。单独采取合法措施仍缺会同。 -/
example :
    let f : Authority → FactStatus := fun | .police => .established | .security => .undetermined
    jointReview.expected .police f .negated .established .established = .applicable .negated ∧
    jointReview.expected .security f .negated .established .established = .scopePending ∧
    jointReview.expected .police f .established .established .undetermined = .applicable .undetermined ∧
    jointReview.expected .police f .established .established .negated = .applicable .negated ∧
    jointReview.expected .police f .established .established .established = .applicable .established := by
  decide

/-- 分属两名近亲属的证据不能拼成一个肯定结论。 -/
example : dangerReview.expected .established
    (fun | .participant => ⟨[], true⟩
         | .relative => ⟨[⟨.established, .negated⟩, ⟨.undetermined, .established⟩], true⟩)
      = .undetermined := by decide

/-- 近亲属危险成立，财损归因待核，伤亡排除。 -/
example :
    dangerReview.expected .established
      (fun | .participant => ⟨[], false⟩ | .relative => ⟨[⟨.established, .established⟩], false⟩)
        = .established ∧
    lossReview.expected (fun | .citizen => .established | .organization => .negated) .established
      (fun | .property => ⟨[⟨.established, .undetermined⟩], true⟩ | _ => ⟨[], true⟩)
        = (.undetermined, .negated) := by decide

/-- 无人遇险也可有财损。伤害调查未完时，死亡已排除仍不足以排除抚恤优待。 -/
example :
    dangerReview.expected .established (fun _ => ⟨[], true⟩) = .negated ∧
    lossReview.expected (fun | .citizen => .established | .organization => .negated) .established
      (fun | .property => ⟨[⟨.established, .established⟩], true⟩
           | .injury => ⟨[], false⟩ | .death => ⟨[], true⟩) = (.established, .undetermined) := by decide

/-! ## 四条结构化记录。第80条第2款按原文句界分别核对权利和义务。 -/

@[legal_model, legal_non_action] inductive AssistanceClause where
  | protection | assistance | danger | petition | jointAction | compensation | preferentialTreatment
  deriving DecidableEq, Repr

@[legal_model] def conductText : LegalModel (List AssistanceClause) :=
  protectedConduct.withExpected [.protection]

@[legal_model] def conductMapping : EnumerationMapping conductText :=
  conductText.mapAtoms [("公民和组织支持、协助国家安全工作的行为受法律保护", .protection)]

@[norm_projection] def conductProjection : EnumerationProjection conductText :=
  conductMapping.statement .right "公民和组织" (decode := conductMapping.decodeWrapped "公民和组织")
    (wrongActors := ["公民"])
    (variants := [(fun s => s.replace "支持、" "", none)])

@[legal_model] def petitionText : LegalModel (List AssistanceClause) :=
  dangerReview.atSource
    { provision := ⟨.registered "cn_02_040", "2015-07-01", 80, "2"⟩
      quotation := "因支持、协助国家安全工作，本人或者其近亲属的人身安全面临危险的，可以向公安机关、国家安全机关请求予以保护。" }
    [.assistance, .danger, .petition]
    (supporting := request.reading.supporting)

@[legal_model] def petitionMapping : EnumerationMapping petitionText :=
  petitionText.mapAtoms
    [("因支持、协助国家安全工作", .assistance), ("本人或者其近亲属的人身安全面临危险的", .danger),
     ("可以向公安机关、国家安全机关请求予以保护", .petition)]

@[norm_projection] def petitionProjection : EnumerationProjection petitionText :=
  petitionMapping.statement .right "公民和组织"
    (prerequisites := ["因支持、协助国家安全工作，本人或者其近亲属的人身安全面临危险"])
    (decode := petitionMapping.decodeSplit "，")
    (wrongActors := ["有关部门"])
    (variants := [(fun s => s.replace "或者" "和", none),
                  (fun s => s.replace "、国家安全机关" "", none)])

@[legal_model] def jointText : LegalModel (List AssistanceClause) :=
  jointReview.withExpected [.jointAction]

@[legal_model] def jointMapping : EnumerationMapping jointText :=
  jointText.mapAtoms [("公安机关、国家安全机关应当会同有关部门依法采取保护措施", .jointAction)]

@[norm_projection] def jointProjection : EnumerationProjection jointText :=
  jointMapping.statement .duty "公安机关、国家安全机关" (decode := jointMapping.decodeWrapped "公安机关、国家安全机关应当")
    (wrongActors := ["有关部门"])
    (variants := [(fun s => s.replace "会同有关部门" "", none),
                  (fun s => s.replace "依法" "", none)])

@[legal_model] def lossText : LegalModel (List AssistanceClause) :=
  lossReview.withExpected [.compensation, .preferentialTreatment]

@[legal_model] def lossMapping : EnumerationMapping lossText :=
  lossText.mapAtoms
    [("公民和组织因支持、协助国家安全工作导致财产损失的，按照国家有关规定给予补偿", .compensation),
     ("造成人身伤害或者死亡的，按照国家有关规定给予抚恤优待", .preferentialTreatment)]

@[norm_projection] def lossProjection : EnumerationProjection lossText :=
  lossMapping.statement .right "公民和组织"
    (prerequisites := ["因支持、协助国家安全工作导致财产损失或造成人身伤害或者死亡"])
    (decode := lossMapping.decodeSplit "；" "公民和组织")
    (wrongActors := ["组织"])
    (variants := [(fun s => s.replace "或者死亡" "", none),
                  (fun s => s.replace "按照国家有关规定" "", none)])

end CnLaw.Semantics.NationalSecurity
