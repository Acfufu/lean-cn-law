import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.GeneralPrinciples.StateOrgans
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国戒严法》措施决定与执勤权限
1996-03-01 公布施行。第8条核协助派出，第13至16条核决定与物品管理，
第21、23、26、28条核执勤身份、宵禁扣留与强制手段。
https://www.cznd.gov.cn/html/cznd/2008/KCDLKPAB_0902/7334.html

每次核同一事件。事实冲突或无从确认记未定。否定只针对所问要件。
能采取措施不等于已决定、已实施或个案整体合法。
-/
namespace CnLaw.Semantics.Constitutional.MartialLaw.Measures
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.StateInstitutions (peoplesLiberationArmyId)

/-! ## 第8条　协助执行的派出程序 -/

@[legal_model] def dispatchBodies : LegalModel (List OrgId) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 8 "1"
       "必要时，国务院可以向中央军事委员会提出，由中央军事委员会决定派出人民解放军协助执行戒严任务。"
     methods := [.literal]
     conclusion := "依次识别提请机关、决定机关与协助力量。"
     scopeNote := "只列协助派出分句的组织。" },
   [stateCouncilOrgId, centralMilitaryCommissionOrgId, peoplesLiberationArmyId]⟩

@[legal_model] def dispatchBodiesTerms : LegalModel.EnumerationMapping dispatchBodies :=
  { entries := [("国务院", [stateCouncilOrgId]),
                ("中央军事委员会", [centralMilitaryCommissionOrgId]),
                ("人民解放军", [peoplesLiberationArmyId])] }

@[legal_model, legal_organization_use] def dispatchRefs :
    OrganizationReferences dispatchBodiesTerms := ⟨fun o => some (.organization o)⟩

/-- 按顺序记录同一派出事项的必要性、实际提请及据此作出的派出决定。
后两项按各自机关核验，决定记录含派出对象和协助目的。 -/
@[legal_model] def assistance : LegalModel (FactStatus → (OrgId → FactStatus) → (OrgId → OrgId → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 8 "1"
       "戒严任务由人民警察、人民武装警察执行；必要时，国务院可以向中央军事委员会提出，由中央军事委员会决定派出人民解放军协助执行戒严任务。"
     methods := [.literal, .systematic]
     supporting := [ ⟨dispatchBodies.reading.source, .relatedProvision, "区分提出、决定与协助三种角色。"⟩]
     conclusion := "通常由人民警察、人民武装警察执行。协助路径须必要、国务院向中央军委提出、中央军委决定派出。"
     scopeNote := "只核程序要件，不推定已经到场。" },
   fun need request decision =>
     .all [need, request stateCouncilOrgId, decision centralMilitaryCommissionOrgId peoplesLiberationArmyId]⟩

theorem martial_dispatch_iff (n : FactStatus) (r : OrgId → FactStatus)
    (d : OrgId → OrgId → FactStatus) :
    assistance.expected n r d = .established ↔ n = .established ∧
      r stateCouncilOrgId = .established ∧
      d centralMilitaryCommissionOrgId peoplesLiberationArmyId = .established := by
  simp [assistance, FactStatus.all, FactStatus.and_eq_established_iff]

/-! ## 第13条　同一措施对象可涉及不同的决定 -/

/-- 主体不符或待查时不对该主体下结论。 -/
@[legal_model] def withinRole (actor condition : FactStatus) : FactStatus :=
  if actor = .established then condition else .undetermined

private theorem role_iff (a c : FactStatus) :
    withinRole a c = .established ↔ a = .established ∧ c = .established := by
  cases a <;> simp [withinRole]

/-- 同一拟议措施的期间、地域及决定者是否为戒严实施机关。 -/
@[legal_model] structure Setting where
  during : FactStatus
  region : FactStatus
  authority : FactStatus

@[legal_model, legal_non_action] inductive Subject where
  | meeting | march | demonstration | streetSpeech | otherGathering -- 禁止或者限制集会、游行、示威、街头讲演以及其他聚众活动
  | work | market | school -- 禁止罢工、罢市、罢课
  | press -- 实行新闻管制
  | message | post | telecom -- 实行通讯、邮政、电信管制
  | entryExit -- 实行出境入境管制
  | againstMartialLaw -- 禁止任何反对戒严的活动
  deriving DecidableEq

@[legal_model] def assemblies : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 13 "1.1"
       "（一）禁止或者限制集会、游行、示威、街头讲演以及其他聚众活动；"
     methods := [.literal]
     conclusion := "按该项列出措施对象，措施种类依该项动词区分。"
     scopeNote := "只识别对象，不推定已发布措施。" },
   [.meeting, .march, .demonstration, .streetSpeech, .otherGathering]⟩

@[legal_model] def assembliesTerms : LegalModel.EnumerationMapping assemblies :=
  { entries := [("集会", [.meeting]),
                ("游行", [.march]),
                ("示威", [.demonstration]),
                ("街头讲演", [.streetSpeech]),
                ("其他聚众活动", [.otherGathering])] }

@[legal_model] def strikes : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 13 "1.2"
       "（二）禁止罢工、罢市、罢课；"
     methods := [.literal]
     conclusion := "按该项列出措施对象，措施种类依该项动词区分。"
     scopeNote := "只识别对象，不推定已发布措施。" },
   [.work, .market, .school]⟩

@[legal_model] def strikesTerms : LegalModel.EnumerationMapping strikes :=
  { entries := [("罢工", [.work]),
                ("罢市", [.market]),
                ("罢课", [.school])] }

@[legal_model] def news : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 13 "1.3"
       "（三）实行新闻管制；"
     methods := [.literal]
     conclusion := "按该项列出措施对象，措施种类依该项动词区分。"
     scopeNote := "只识别对象，不推定已发布措施。" },
   [.press]⟩

@[legal_model] def newsTerms : LegalModel.EnumerationMapping news :=
  { entries := [("新闻", [.press])] }

@[legal_model] def communications : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 13 "1.4"
       "（四）实行通讯、邮政、电信管制；"
     methods := [.literal]
     conclusion := "按该项列出措施对象，措施种类依该项动词区分。"
     scopeNote := "只识别对象，不推定已发布措施。" },
   [.message, .post, .telecom]⟩

@[legal_model] def communicationsTerms : LegalModel.EnumerationMapping communications :=
  { entries := [("通讯", [.message]),
                ("邮政", [.post]),
                ("电信", [.telecom])] }

@[legal_model] def border : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 13 "1.5"
       "（五）实行出境入境管制；"
     methods := [.literal]
     conclusion := "按该项列出措施对象，措施种类依该项动词区分。"
     scopeNote := "只识别对象，不推定已发布措施。" },
   [.entryExit]⟩

@[legal_model] def borderTerms : LegalModel.EnumerationMapping border :=
  { entries := [("出境入境", [.entryExit])] }

@[legal_model] def opposition : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 13 "1.6"
       "（六）禁止任何反对戒严的活动。"
     methods := [.literal]
     conclusion := "按该项列出措施对象，措施种类依该项动词区分。"
     scopeNote := "只识别对象，不推定已发布措施。" },
   [.againstMartialLaw]⟩

@[legal_model] def oppositionTerms : LegalModel.EnumerationMapping opposition :=
  { entries := [("任何反对戒严的活动", [.againstMartialLaw])] }

/-- 分别问禁止、限制、管制有无明列依据。对象按该项的法律归类逐项取证，可重叠。 -/
@[legal_model] structure Options where
  ban : FactStatus
  restrict : FactStatus
  control : FactStatus

/-- 逐项取证，至少一项成立即足够，全部否定才能否定。 -/
@[legal_model] def anyGround {α : Type} (xs : List α) (f : α → FactStatus) : FactStatus :=
  xs.foldr (fun x acc => (f x).or acc) .negated

private theorem anyGround_iff {α : Type} (xs : List α) (f : α → FactStatus) :
    anyGround xs f = .established ↔ ∃ x ∈ xs, f x = .established := by
  have step (a b : FactStatus) : a.or b = .established ↔
      a = .established ∨ b = .established := by cases a <;> cases b <;> decide
  induction xs with
  | nil => simp [anyGround]
  | cons x xs ih =>
    change (f x).or (anyGround xs f) = .established ↔ _
    simp [step, ih]

@[legal_model] def choices : LegalModel (Setting → (Subject → FactStatus) → Options) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 13 "1"
       "戒严期间，戒严实施机关可以决定在戒严地区采取下列措施，并可以制定具体实施办法："
     methods := [.literal, .systematic]
     supporting := [ ⟨assemblies.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨strikes.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨news.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨communications.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨border.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨opposition.reading.source, .relatedProvision, "核对该项的适用范围。"⟩]
     conclusion := "聚众活动可禁可限。罢工、罢市、罢课及反对戒严活动列禁止，新闻、通讯邮政电信及出境入境列管制。"
     scopeNote := "仅核决定权限，不核具体实施办法。其他聚众活动须另核归类。" },
   fun s f =>
     let assess := fun xs => withinRole s.authority (.all [s.during, s.region, anyGround xs f])
     ⟨assess (assemblies.expected ++ strikes.expected ++ opposition.expected),
      assess assemblies.expected,
      assess (news.expected ++ communications.expected ++ border.expected)⟩⟩

theorem martial_measures_split (s : Setting) (f : Subject → FactStatus) :
    let common := s.authority = .established ∧ s.during = .established ∧ s.region = .established
    let gathering := ∃ x ∈ [Subject.meeting, .march, .demonstration, .streetSpeech, .otherGathering],
      f x = .established
    ((choices.expected s f).ban = .established ↔ common ∧
      (gathering ∨ f .work = .established ∨ f .market = .established ∨
       f .school = .established ∨ f .againstMartialLaw = .established)) ∧
    ((choices.expected s f).restrict = .established ↔ common ∧ gathering) ∧
    ((choices.expected s f).control = .established ↔ common ∧
      (f .press = .established ∨ f .message = .established ∨ f .post = .established ∨
       f .telecom = .established ∨ f .entryExit = .established)) := by
  simp [choices, role_iff, FactStatus.all, FactStatus.and_eq_established_iff,
    anyGround_iff, assemblies, strikes, opposition, news, communications, border,
    and_assoc, or_assoc]

/-! ## 第14、15条　决定与实际通行分开核验 -/

@[legal_model, legal_non_action] inductive Inspection where
  | papers | vehicle | goods
  deriving DecidableEq

@[legal_model] def inspectionObjects : LegalModel (List Inspection) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 14 "1"
       "并对进出交通管制区域人员的证件、车辆、物品进行检查。"
     methods := [.literal]
     conclusion := "三类检查对象均限定于进出交通管制区域人员。"
     scopeNote := "只取检查分句。" },
   [.papers, .vehicle, .goods]⟩

@[legal_model] def inspectionObjectsTerms : LegalModel.EnumerationMapping inspectionObjects :=
  { entries := [("证件", [.papers]),
                ("车辆", [.vehicle]),
                ("物品", [.goods])] }

@[legal_model] def traffic : LegalModel (Setting → FactStatus → FactStatus → Inspection → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 14 "1"
       "戒严期间，戒严实施机关可以决定在戒严地区采取交通管制措施，限制人员进出交通管制区域，并对进出交通管制区域人员的证件、车辆、物品进行检查。"
     methods := [.literal, .systematic]
     supporting := [ ⟨inspectionObjects.reading.source, .relatedProvision, "检查对象限于该分句所列三类。"⟩]
     conclusion := "决定交通管制与检查分开。检查另核实际管制及人员进出该区域。"
     scopeNote := "只核第14条列举的检查，不推断其他检查权。" },
   fun s controlled crossing item =>
     let power := withinRole s.authority (s.during.and s.region)
     (power, withinRole s.authority (.all [s.during, s.region, controlled, crossing,
       .ofBool (decide (item ∈ inspectionObjects.expected))]))⟩

@[legal_model] def curfew : LegalModel (Setting → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 15 "1"
       "戒严期间，戒严实施机关可以决定在戒严地区采取宵禁措施。"
     methods := [.literal]
     conclusion := "戒严实施机关在戒严期间可决定在戒严地区宵禁。"
     scopeNote := "不推定已决定或宵禁正在进行。" },
   fun s => withinRole s.authority (s.during.and s.region)⟩

theorem martial_curfew_decision (s : Setting) :
    curfew.expected s = .established ↔
      s.authority = .established ∧ s.during = .established ∧ s.region = .established := by
  rw [curfew, role_iff, FactStatus.and_eq_established_iff]

theorem martial_traffic_and_curfew (s : Setting) (active crossing : FactStatus) (i : Inspection) :
    (traffic.expected s active crossing i).1 = curfew.expected s ∧
    ((traffic.expected s active crossing i).2 = .established ↔
      curfew.expected s = .established ∧ active = .established ∧ crossing = .established) := by
  by_cases h : s.authority = .established <;> cases i <;>
    simp [traffic, curfew, withinRole, h, inspectionObjects, FactStatus.all,
      FactStatus.and_eq_established_iff, and_assoc, FactStatus.ofBool]

/-- 依次为宵禁期间、在宵禁地区街道或其他公共场所通行、本人身份证件、实施机关制发的特别通行证。 -/
@[legal_model] def missingPapers : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 15 "1"
       "宵禁期间，在实行宵禁地区的街道或者其他公共场所通行，必须持有本人身份证件和戒严实施机关制发的特别通行证。"
     methods := [.literal]
     conclusion := "在时空及通行条件内，双证缺一即不符合本句。"
     scopeNote := "只核通行缺证，不穷尽违反宵禁规定的情形。" },
   fun active publicPassage identity pass =>
     .all [active, publicPassage, (identity.and pass).not]⟩

theorem martial_missing_papers_iff (a p i t : FactStatus) :
    missingPapers.expected a p i t = .established ↔
    a = .established ∧ p = .established ∧ (i = .negated ∨ t = .negated) := by
  have h : (i.and t).not = .established ↔ i = .negated ∨ t = .negated := by
    cases i <;> cases t <;> decide
  simp [missingPapers, FactStatus.all, FactStatus.and_eq_established_iff, h]

/-! ## 第16条　特别管理的主体多一类 -/

@[legal_model, legal_non_action] inductive Goods where
  | weapon | ammunition -- 武器、弹药
  | controlledKnife -- 管制刀具
  | flammableExplosive -- 易燃易爆物品
  | chemical | radioactive | toxic -- 化学危险物品、放射性物品、剧毒物品等
  deriving DecidableEq

@[legal_model] def arms : LegalModel (List Goods) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 16 "1.1"
       "（一）武器、弹药；"
     methods := [.literal]
     conclusion := "按该项区分特别管理对象。"
     scopeNote := "只列明示物品，不由等字推定其他物品。" },
   [.weapon, .ammunition]⟩

@[legal_model] def armsTerms : LegalModel.EnumerationMapping arms :=
  { entries := [("武器", [.weapon]),
                ("弹药", [.ammunition])] }

@[legal_model] def knives : LegalModel (List Goods) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 16 "1.2"
       "（二）管制刀具；"
     methods := [.literal]
     conclusion := "按该项区分特别管理对象。"
     scopeNote := "只列明示物品，不由等字推定其他物品。" },
   [.controlledKnife]⟩

@[legal_model] def knivesTerms : LegalModel.EnumerationMapping knives :=
  { entries := [("管制刀具", [.controlledKnife])] }

@[legal_model] def flammables : LegalModel (List Goods) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 16 "1.3"
       "（三）易燃易爆物品；"
     methods := [.literal]
     conclusion := "按该项区分特别管理对象。"
     scopeNote := "只列明示物品，不由等字推定其他物品。" },
   [.flammableExplosive]⟩

@[legal_model] def flammablesTerms : LegalModel.EnumerationMapping flammables :=
  { entries := [("易燃易爆物品", [.flammableExplosive])] }

@[legal_model] def hazards : LegalModel (List Goods) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 16 "1.4"
       "（四）化学危险物品、放射性物品、剧毒物品等。"
     methods := [.literal]
     conclusion := "按该项区分特别管理对象。"
     scopeNote := "只列明示物品，不由等字推定其他物品。" },
   [.chemical, .radioactive, .toxic]⟩

@[legal_model] def hazardsTerms : LegalModel.EnumerationMapping hazards :=
  { entries := [("化学危险物品", [.chemical]),
                ("放射性物品", [.radioactive]),
                ("剧毒物品", [.toxic])] }

@[legal_model] def special : LegalModel (Setting → FactStatus → Option Goods → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 16 "1"
       "戒严期间，戒严实施机关或者戒严指挥机构可以在戒严地区对下列物品采取特别管理措施："
     methods := [.literal, .systematic]
     supporting := [ ⟨arms.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨knives.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨flammables.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨hazards.reading.source, .relatedProvision, "核对该项的适用范围。"⟩]
     conclusion := "戒严实施机关或戒严指挥机构均可对明列物品特别管理。"
     scopeNote := "未能归入明列类别时用 none，第四项等字的外延留待核实。" },
   fun s command item => match item with
     | none => .undetermined
     | some g => withinRole (s.authority.or command) (.all [s.during, s.region,
         .ofBool (decide (g ∈ arms.expected ++ knives.expected ++ flammables.expected ++ hazards.expected))])⟩

theorem martial_goods_roles (s : Setting) (c : FactStatus) (g : Goods) :
    special.expected s c none = .undetermined ∧
    (special.expected s c (some g) = .established ↔
      (s.authority = .established ∨ c = .established) ∧
      s.during = .established ∧ s.region = .established) := by
  have h : (s.authority.or c = .established) ↔
      s.authority = .established ∨ c = .established := by
    generalize s.authority = b; cases b <;> cases c <;> decide
  cases g <;> simp [special, role_iff, arms, knives, flammables, hazards,
    FactStatus.all, FactStatus.and_eq_established_iff, FactStatus.ofBool, h]

example :
    let s : Setting := ⟨.established, .established, .negated⟩
    special.expected s .established (some .ammunition) = .established ∧
    curfew.expected s = .undetermined := by decide

/-! ## 第21、23条　执勤身份与宵禁扣留 -/

@[legal_model, legal_non_action] inductive Personnel where
  | police | armedPolice | army
  deriving DecidableEq

@[legal_model] def forces : LegalModel (List Personnel) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 21 "1"
       "执行戒严任务的人民警察、人民武装警察和人民解放军是戒严执勤人员。"
     methods := [.literal]
     conclusion := "三类人员均须执行戒严任务。"
     scopeNote := "只识别本条主体。" },
   [.police, .armedPolice, .army]⟩

@[legal_model] def forcesTerms : LegalModel.EnumerationMapping forces :=
  { entries := [("人民警察", [.police]),
                ("人民武装警察", [.armedPolice]),
                ("人民解放军", [.army])] }

@[legal_model, legal_organization_use] def forceRefs :
    OrganizationReferences forcesTerms :=
  ⟨fun p => if p = .army then some (.organization peoplesLiberationArmyId) else none⟩

/-- 各类身份及实际执行任务事实分别取证。 -/
@[legal_model] structure Duty where
  belongs : Personnel → FactStatus
  assigned : FactStatus

@[legal_model] def officer : LegalModel (Duty → FactStatus) :=
  ⟨{ forces.reading with
     conclusion := "至少具备一种列明身份且实际执行戒严任务，不以派出决定替代执行事实。" },
   fun d => (anyGround forces.expected d.belongs).and d.assigned⟩

theorem martial_officer_iff (d : Duty) :
    officer.expected d = .established ↔
    (d.belongs .police = .established ∨ d.belongs .armedPolice = .established ∨
      d.belongs .army = .established) ∧ d.assigned = .established := by
  simp [officer, forces, FactStatus.and_eq_established_iff, anyGround_iff]

/-- 评价违反规定后能否继续扣留。用同一时轴的整数秒，清晨结束时点未知记 none。 -/
@[legal_model] def hold : LegalModel (Duty → FactStatus → FactStatus → Int → Option Int → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 23 "1"
       "戒严执勤人员依照戒严实施机关的规定，有权对违反宵禁规定的人予以扣留，直至清晨宵禁结束"
     methods := [.literal, .systematic]
     supporting := [ ⟨officer.reading.source, .relatedProvision, "执勤身份须结合实际任务。"⟩,
                     ⟨missingPapers.reading.source, .relatedProvision, "缺证通行是违反宵禁规定的一种情形。"⟩]
     conclusion := "依实施机关规定可扣留违反宵禁规定者。清晨宵禁结束时继续扣留的本条依据终止。"
     assumptions := ["评价时点自所涉行为起，结束事件发生即不再处于该次宵禁。"]
     externalFacts := ["是否依实施机关规定、是否违反宵禁规定及实际结束时点。"]
     scopeNote := "只核扣留，不推出拘留或必须扣至结束。" },
   fun d rules violation now stop => withinRole (officer.expected d)
     (.all [rules, violation, match stop with
       | none => .undetermined
       | some t => .ofBool (decide (now < t))])⟩

theorem martial_hold_iff (d : Duty) (r v : FactStatus) (now t : Int) :
    hold.expected d r v now (some t) = .established ↔
      officer.expected d = .established ∧ r = .established ∧ v = .established ∧ now < t := by
  by_cases h : now < t <;>
    simp [hold, role_iff, FactStatus.all, FactStatus.and_eq_established_iff, h, FactStatus.ofBool]

theorem martial_hold_end (d : Duty) (hd : officer.expected d = .established) (t : Int) :
    let check := hold.expected d .established .established
    check (t - 1) (some t) = .established ∧ check t (some t) = .negated ∧
    check (t + 1) (some t) = .negated ∧ check t none = .undetermined := by
  have before : t - 1 < t := by omega
  have after : ¬ t + 1 < t := by omega
  simp only [hold, withinRole, hd, ite_true, before, after, Int.lt_irrefl, decide_true, decide_false]
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem martial_hold_unknown (d : Duty) (r v : FactStatus) (now : Int) :
    hold.expected d r v now none ≠ .established ∧
    (officer.expected d ≠ .established → ∀ stop,
      hold.expected d r v now stop = .undetermined) := by
  by_cases h : officer.expected d = .established
  · cases r <;> cases v <;> simp only [hold, withinRole, h, ite_true] <;>
      exact ⟨by decide, fun hn => False.elim (hn rfl)⟩
  · simp [hold, withinRole, h]

/-- 将缺证作为本次违反宵禁规定的依据时，缺证本身不足以确认扣留权限。 -/
theorem martial_passage_hold (d : Duty) (r a p i t : FactStatus) (now stop : Int) :
    hold.expected d r (missingPapers.expected a p i t) now (some stop) = .established ↔
    officer.expected d = .established ∧ r = .established ∧ a = .established ∧
    p = .established ∧ (i = .negated ∨ t = .negated) ∧ now < stop := by
  rw [martial_hold_iff, martial_missing_papers_iff]
  simp only [and_assoc]

/-! ## 第26、28条　聚众处置与特别紧急情形分别取证 -/

@[legal_model, legal_non_action] inductive Crowd where
  | illegalGathering -- 非法进行集会、游行、示威以及其他聚众活动的
  | occupationOrIncitement -- 非法占据公共场所或者在公共场所煽动进行破坏活动的
  | storming -- 冲击国家机关或者其他重要单位、场所的
  | trafficDisruption -- 扰乱交通秩序或者故意堵塞交通的
  | lootingOrDamage -- 哄抢或者破坏机关、团体、企业事业组织和公民个人的财产的
  deriving DecidableEq

@[legal_model] def illegalGatheringGround : LegalModel (List Crowd) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 26 "1.1"
       "（一）非法进行集会、游行、示威以及其他聚众活动的；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.illegalGathering]⟩

@[legal_model] def illegalGatheringGroundTerms : LegalModel.EnumerationMapping illegalGatheringGround :=
  { entries := [("非法进行集会、游行、示威以及其他聚众活动的", [.illegalGathering])] }

@[legal_model] def occupationOrIncitementGround : LegalModel (List Crowd) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 26 "1.2"
       "（二）非法占据公共场所或者在公共场所煽动进行破坏活动的；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.occupationOrIncitement]⟩

@[legal_model] def occupationOrIncitementGroundTerms : LegalModel.EnumerationMapping occupationOrIncitementGround :=
  { entries := [("非法占据公共场所或者在公共场所煽动进行破坏活动的", [.occupationOrIncitement])] }

@[legal_model] def stormingGround : LegalModel (List Crowd) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 26 "1.3"
       "（三）冲击国家机关或者其他重要单位、场所的；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.storming]⟩

@[legal_model] def stormingGroundTerms : LegalModel.EnumerationMapping stormingGround :=
  { entries := [("冲击国家机关或者其他重要单位、场所的", [.storming])] }

@[legal_model] def trafficDisruptionGround : LegalModel (List Crowd) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 26 "1.4"
       "（四）扰乱交通秩序或者故意堵塞交通的；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.trafficDisruption]⟩

@[legal_model] def trafficDisruptionGroundTerms : LegalModel.EnumerationMapping trafficDisruptionGround :=
  { entries := [("扰乱交通秩序或者故意堵塞交通的", [.trafficDisruption])] }

@[legal_model] def lootingOrDamageGround : LegalModel (List Crowd) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 26 "1.5"
       "（五）哄抢或者破坏机关、团体、企业事业组织和公民个人的财产的。"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.lootingOrDamage]⟩

@[legal_model] def lootingOrDamageGroundTerms : LegalModel.EnumerationMapping lootingOrDamageGround :=
  { entries := [("哄抢或者破坏机关、团体、企业事业组织和公民个人的财产的", [.lootingOrDamage])] }

@[legal_model] def equipment : LegalModel (Duty → FactStatus → (Crowd → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 26 "1"
       "在戒严地区有下列聚众情形之一、阻止无效的，戒严执勤人员根据有关规定，可以使用警械强行制止或者驱散"
     methods := [.literal, .systematic]
     supporting := [ ⟨officer.reading.source, .relatedProvision, "执勤身份须结合实际任务。"⟩,
                     ⟨illegalGatheringGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨occupationOrIncitementGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨stormingGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨trafficDisruptionGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨lootingOrDamageGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩]
     conclusion := "在戒严地区发生所列聚众情形之一且阻止无效，执勤人员可根据有关规定使用警械强行制止或者驱散。"
     externalFacts := ["各项须为聚众情形，另核阻止无效及依有关规定。"]
     scopeNote := "只核警械分句，不推导强行带离或立即拘留。" },
   fun d region facts failed rules => withinRole (officer.expected d)
     (.all [region, anyGround (illegalGatheringGround.expected ++
       occupationOrIncitementGround.expected ++
       stormingGround.expected ++
       trafficDisruptionGround.expected ++
       lootingOrDamageGround.expected) facts,
       failed, rules])⟩

theorem martial_equipment_iff (d : Duty) (region : FactStatus) (f : Crowd → FactStatus)
    (failed rules : FactStatus) :
    equipment.expected d region f failed rules = .established ↔
    officer.expected d = .established ∧ region = .established ∧
    (f .illegalGathering = .established ∨
     f .occupationOrIncitement = .established ∨
     f .storming = .established ∨
     f .trafficDisruption = .established ∨
     f .lootingOrDamage = .established) ∧
    failed = .established ∧ rules = .established := by
  simp [equipment, role_iff, FactStatus.all, FactStatus.and_eq_established_iff,
    anyGround_iff, illegalGatheringGround,
    occupationOrIncitementGround,
    stormingGround,
    trafficDisruptionGround,
    lootingOrDamageGround]

@[legal_model, legal_non_action] inductive Emergency where
  | lifeHarm -- 公民或者戒严执勤人员的生命安全受到暴力危害时
  | custodyIncident -- 拘留、逮捕、押解人犯，遇有暴力抗拒、行凶或者脱逃时
  | seizure -- 遇暴力抢夺武器、弹药时
  | guardedTarget -- 警卫的重要对象、目标受到暴力袭击，或者有受到暴力袭击的紧迫危险时
  | rescueObstruction -- 在执行消防、抢险、救护作业以及其他重大紧急任务中，受到严重暴力阻挠时
  | otherStatutory -- 法律、行政法规规定可以使用枪支等武器的其他情形
  deriving DecidableEq

@[legal_model] def lifeHarmGround : LegalModel (List Emergency) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 28 "1.1"
       "（一）公民或者戒严执勤人员的生命安全受到暴力危害时；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.lifeHarm]⟩

@[legal_model] def lifeHarmGroundTerms : LegalModel.EnumerationMapping lifeHarmGround :=
  { entries := [("公民或者戒严执勤人员的生命安全受到暴力危害时", [.lifeHarm])] }

@[legal_model] def custodyIncidentGround : LegalModel (List Emergency) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 28 "1.2"
       "（二）拘留、逮捕、押解人犯，遇有暴力抗拒、行凶或者脱逃时；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.custodyIncident]⟩

@[legal_model] def custodyIncidentGroundTerms : LegalModel.EnumerationMapping custodyIncidentGround :=
  { entries := [("拘留、逮捕、押解人犯，遇有暴力抗拒、行凶或者脱逃时", [.custodyIncident])] }

@[legal_model] def seizureGround : LegalModel (List Emergency) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 28 "1.3"
       "（三）遇暴力抢夺武器、弹药时；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.seizure]⟩

@[legal_model] def seizureGroundTerms : LegalModel.EnumerationMapping seizureGround :=
  { entries := [("遇暴力抢夺武器、弹药时", [.seizure])] }

@[legal_model] def guardedTargetGround : LegalModel (List Emergency) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 28 "1.4"
       "（四）警卫的重要对象、目标受到暴力袭击，或者有受到暴力袭击的紧迫危险时；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.guardedTarget]⟩

@[legal_model] def guardedTargetGroundTerms : LegalModel.EnumerationMapping guardedTargetGround :=
  { entries := [("警卫的重要对象、目标受到暴力袭击，或者有受到暴力袭击的紧迫危险时", [.guardedTarget])] }

@[legal_model] def rescueObstructionGround : LegalModel (List Emergency) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 28 "1.5"
       "（五）在执行消防、抢险、救护作业以及其他重大紧急任务中，受到严重暴力阻挠时；"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.rescueObstruction]⟩

@[legal_model] def rescueObstructionGroundTerms : LegalModel.EnumerationMapping rescueObstructionGround :=
  { entries := [("在执行消防、抢险、救护作业以及其他重大紧急任务中，受到严重暴力阻挠时", [.rescueObstruction])] }

@[legal_model] def otherStatutoryGround : LegalModel (List Emergency) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 28 "1.6"
       "（六）法律、行政法规规定可以使用枪支等武器的其他情形。"
     methods := [.literal]
     conclusion := "以该项完整情形作为一项独立事由。"
     scopeNote := "项内事实按引文整体核实，不能仅凭个别关键词成立。" },
   [.otherStatutory]⟩

@[legal_model] def otherStatutoryGroundTerms : LegalModel.EnumerationMapping otherStatutoryGround :=
  { entries := [("法律、行政法规规定可以使用枪支等武器的其他情形", [.otherStatutory])] }

@[legal_model] def weapons : LegalModel (Duty → FactStatus → (Emergency → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_028", "1996-03-01"⟩ 28 "1"
       "在戒严地区遇有下列特别紧急情形之一，使用警械无法制止时，戒严执勤人员可以使用枪支等武器："
     methods := [.literal, .systematic]
     supporting := [ ⟨officer.reading.source, .relatedProvision, "执勤身份须结合实际任务。"⟩,
                     ⟨lifeHarmGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨custodyIncidentGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨seizureGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨guardedTargetGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨rescueObstructionGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩,
                     ⟨otherStatutoryGround.reading.source, .relatedProvision, "核对该项的适用范围。"⟩]
     conclusion := "在戒严地区有任一所列特别紧急情形且使用警械无法制止，才满足本款武器使用条件。"
     externalFacts := ["逐项核实特别紧急情形，第六项须有法律或行政法规依据。另核使用警械无法制止。"]
     scopeNote := "只核第一款，不替代第二款严格遵守武器使用规定的义务。" },
   fun d region facts failed => withinRole (officer.expected d)
     (.all [region, anyGround (lifeHarmGround.expected ++
       custodyIncidentGround.expected ++
       seizureGround.expected ++
       guardedTargetGround.expected ++
       rescueObstructionGround.expected ++
       otherStatutoryGround.expected) facts,
       failed])⟩

theorem martial_weapons_iff (d : Duty) (region : FactStatus) (f : Emergency → FactStatus)
    (failed : FactStatus) :
    weapons.expected d region f failed = .established ↔
    officer.expected d = .established ∧ region = .established ∧
    (f .lifeHarm = .established ∨
     f .custodyIncident = .established ∨
     f .seizure = .established ∨
     f .guardedTarget = .established ∨
     f .rescueObstruction = .established ∨
     f .otherStatutory = .established) ∧
    failed = .established := by
  simp [weapons, role_iff, FactStatus.all, FactStatus.and_eq_established_iff,
    anyGround_iff, lifeHarmGround,
    custodyIncidentGround,
    seizureGround,
    guardedTargetGround,
    rescueObstructionGround,
    otherStatutoryGround]

/-- 即使警械无法制止，也须另有特别紧急情形。反向可在无聚众时满足第28条第一款。 -/
theorem martial_force_separation (d : Duty) (hd : officer.expected d = .established) :
    let crowd : Crowd → FactStatus := fun x => .ofBool (decide (x = .trafficDisruption))
    let urgent : Emergency → FactStatus := fun x => .ofBool (decide (x = .seizure))
    equipment.expected d .established crowd .established .established = .established ∧
    weapons.expected d .established (fun _ => .negated) .established = .negated ∧
    equipment.expected d .established (fun _ => .negated) .established .established = .negated ∧
    weapons.expected d .established urgent .established = .established ∧
    weapons.expected d .established urgent .negated = .negated ∧
    weapons.expected d .established urgent .undetermined = .undetermined := by
  simp only [equipment, weapons, withinRole, hd, ite_true]
  decide

example (d : Duty) (hd : officer.expected d = .established) :
    weapons.expected d .established
      (fun x => if x = .otherStatutory then .undetermined else .negated)
      .established = .undetermined := by
  simp only [weapons, withinRole, hd, ite_true]
  rfl

/-! ## 第23、26、28条　区分依据已排除与事实待查 -/

private theorem martial_role_negated (a c : FactStatus) :
    withinRole a c = .negated ↔ a = .established ∧ c = .negated := by
  cases a <;> simp [withinRole]

@[legal_auxiliary "三值合取的否定条件"] private theorem martial_and_negated (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

private theorem martial_ground_negated {α : Type} (xs : List α) (f : α → FactStatus) :
    anyGround xs f = .negated ↔ ∀ x ∈ xs, f x = .negated := by
  induction xs with
  | nil => simp [anyGround]
  | cons x xs ih =>
    change (f x).or (anyGround xs f) = .negated ↔ _
    simp [FactStatus.or_eq_negated_iff, ih]

@[legal_auxiliary "三值中未定与其余两态的互斥及穷尽性"] private theorem martial_unresolved (a : FactStatus) :
    a = .undetermined ↔ ¬ a = .negated ∧ ¬ a = .established := by
  cases a <;> decide

theorem martial_hold_negated_iff (d : Duty) (r v : FactStatus) (now : Int) (stop : Option Int) :
    hold.expected d r v now stop = .negated ↔
    officer.expected d = .established ∧
      (r = .negated ∨ v = .negated ∨ ∃ t, stop = some t ∧ t ≤ now) := by
  cases stop with
  | none => simp [hold, martial_role_negated, FactStatus.all, martial_and_negated]
  | some t =>
    by_cases h : now < t <;>
      simp [hold, martial_role_negated, FactStatus.all, martial_and_negated,
        FactStatus.ofBool, h, show t ≤ now ↔ ¬ now < t by omega]

theorem martial_hold_expired (d : Duty) (hd : officer.expected d = .established)
    (r v : FactStatus) (now t : Int) (h : t ≤ now) :
    hold.expected d r v now (some t) = .negated :=
  (martial_hold_negated_iff ..).2 ⟨hd, Or.inr (Or.inr ⟨t, rfl, h⟩)⟩

theorem martial_hold_undetermined_iff (d : Duty) (r v : FactStatus) (now : Int) (stop : Option Int) :
    hold.expected d r v now stop = .undetermined ↔
    officer.expected d ≠ .established ∨
      (r ≠ .negated ∧ v ≠ .negated ∧ (∀ t, stop = some t → now < t) ∧
        (r = .undetermined ∨ v = .undetermined ∨ stop = none)) := by
  by_cases hd : officer.expected d = .established
  · cases stop with
    | none =>
      rw [martial_unresolved, martial_hold_negated_iff]
      simp [hd, (martial_hold_unknown d r v now).1]
    | some t =>
      rw [martial_unresolved, martial_hold_negated_iff, martial_hold_iff]
      cases r <;> cases v <;> simp [hd] <;> omega
  · simp [hd, (martial_hold_unknown d r v now).2 hd]

-- 结束后两秒仍明确失去依据，不能改成待查。
example :
    hold.expected ⟨fun x => .ofBool (decide (x = .police)), .established⟩
      .established .established 102 (some 100) = .negated := by
  exact martial_hold_expired _ rfl _ _ _ _ (by decide)

theorem martial_equipment_negated_iff (d : Duty) (region : FactStatus) (f : Crowd → FactStatus)
    (failed rules : FactStatus) :
    equipment.expected d region f failed rules = .negated ↔
    officer.expected d = .established ∧
    (region = .negated ∨ failed = .negated ∨ rules = .negated ∨
      (f .illegalGathering = .negated ∧
       f .occupationOrIncitement = .negated ∧
       f .storming = .negated ∧
       f .trafficDisruption = .negated ∧
       f .lootingOrDamage = .negated)) := by
  simp [equipment, martial_role_negated, FactStatus.all, martial_and_negated,
    martial_ground_negated, illegalGatheringGround,
    occupationOrIncitementGround,
    stormingGround,
    trafficDisruptionGround,
    lootingOrDamageGround]
  grind only

theorem martial_equipment_undetermined_iff (d : Duty) (region : FactStatus) (f : Crowd → FactStatus)
    (failed rules : FactStatus) :
    equipment.expected d region f failed rules = .undetermined ↔
    officer.expected d ≠ .established ∨
    (region ≠ .negated ∧ failed ≠ .negated ∧ rules ≠ .negated ∧
      ¬ (f .illegalGathering = .negated ∧
         f .occupationOrIncitement = .negated ∧
         f .storming = .negated ∧
         f .trafficDisruption = .negated ∧
         f .lootingOrDamage = .negated) ∧
      ¬ (region = .established ∧ failed = .established ∧ rules = .established ∧
        (f .illegalGathering = .established ∨
         f .occupationOrIncitement = .established ∨
         f .storming = .established ∨
         f .trafficDisruption = .established ∨
         f .lootingOrDamage = .established))) := by
  rw [martial_unresolved, martial_equipment_negated_iff, martial_equipment_iff]
  grind only

theorem martial_weapons_negated_iff (d : Duty) (region : FactStatus) (f : Emergency → FactStatus)
    (failed : FactStatus) :
    weapons.expected d region f failed = .negated ↔
    officer.expected d = .established ∧
    (region = .negated ∨ failed = .negated ∨
      (f .lifeHarm = .negated ∧
       f .custodyIncident = .negated ∧
       f .seizure = .negated ∧
       f .guardedTarget = .negated ∧
       f .rescueObstruction = .negated ∧
       f .otherStatutory = .negated)) := by
  simp [weapons, martial_role_negated, FactStatus.all, martial_and_negated,
    martial_ground_negated, lifeHarmGround,
    custodyIncidentGround,
    seizureGround,
    guardedTargetGround,
    rescueObstructionGround,
    otherStatutoryGround]
  grind only

theorem martial_weapons_undetermined_iff (d : Duty) (region : FactStatus) (f : Emergency → FactStatus)
    (failed : FactStatus) :
    weapons.expected d region f failed = .undetermined ↔
    officer.expected d ≠ .established ∨
    (region ≠ .negated ∧ failed ≠ .negated ∧
      ¬ (f .lifeHarm = .negated ∧
         f .custodyIncident = .negated ∧
         f .seizure = .negated ∧
         f .guardedTarget = .negated ∧
         f .rescueObstruction = .negated ∧
         f .otherStatutory = .negated) ∧
      ¬ (region = .established ∧ failed = .established ∧
        (f .lifeHarm = .established ∨
         f .custodyIncident = .established ∨
         f .seizure = .established ∨
         f .guardedTarget = .established ∨
         f .rescueObstruction = .established ∨
         f .otherStatutory = .established))) := by
  rw [martial_unresolved, martial_weapons_negated_iff, martial_weapons_iff]
  grind only

-- 仅第一项生命安全受到暴力危害待查，其余五项均否，不能将待查改成否定。
example (d : Duty) (hd : officer.expected d = .established) :
    weapons.expected d .established
      (fun x => if x = .lifeHarm then .undetermined else .negated)
      .established = .undetermined := by
  rw [martial_weapons_undetermined_iff]
  rw [hd]
  decide

example (org : OrgId) : dispatchRefs.referent org = some (.organization org) := rfl

example : forceRefs.referent .army = some (.organization peoplesLiberationArmyId) := rfl

-- 按模型出现顺序锁定主引及全部辅引的位置。
example :
    let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [dispatchBodies.reading,
     assistance.reading,
     assemblies.reading,
     strikes.reading,
     news.reading,
     communications.reading,
     border.reading,
     opposition.reading,
     choices.reading,
     inspectionObjects.reading,
     traffic.reading,
     curfew.reading,
     missingPapers.reading,
     arms.reading,
     knives.reading,
     flammables.reading,
     hazards.reading,
     special.reading,
     forces.reading,
     officer.reading,
     hold.reading,
     illegalGatheringGround.reading,
     occupationOrIncitementGround.reading,
     stormingGround.reading,
     trafficDisruptionGround.reading,
     lootingOrDamageGround.reading,
     equipment.reading,
     lifeHarmGround.reading,
     custodyIncidentGround.reading,
     seizureGround.reading,
     guardedTargetGround.reading,
     rescueObstructionGround.reading,
     otherStatutoryGround.reading,
     weapons.reading].map (fun r =>
       pos r.source :: r.supporting.map (fun e => pos e.source)) =
    [[(8, "1")],
     [(8, "1"), (8, "1")],
     [(13, "1.1")],
     [(13, "1.2")],
     [(13, "1.3")],
     [(13, "1.4")],
     [(13, "1.5")],
     [(13, "1.6")],
     [(13, "1"), (13, "1.1"), (13, "1.2"), (13, "1.3"), (13, "1.4"), (13, "1.5"), (13, "1.6")],
     [(14, "1")],
     [(14, "1"), (14, "1")],
     [(15, "1")],
     [(15, "1")],
     [(16, "1.1")],
     [(16, "1.2")],
     [(16, "1.3")],
     [(16, "1.4")],
     [(16, "1"), (16, "1.1"), (16, "1.2"), (16, "1.3"), (16, "1.4")],
     [(21, "1")],
     [(21, "1")],
     [(23, "1"), (21, "1"), (15, "1")],
     [(26, "1.1")],
     [(26, "1.2")],
     [(26, "1.3")],
     [(26, "1.4")],
     [(26, "1.5")],
     [(26, "1"), (21, "1"), (26, "1.1"), (26, "1.2"), (26, "1.3"), (26, "1.4"), (26, "1.5")],
     [(28, "1.1")],
     [(28, "1.2")],
     [(28, "1.3")],
     [(28, "1.4")],
     [(28, "1.5")],
     [(28, "1.6")],
     [(28, "1"), (21, "1"), (28, "1.1"), (28, "1.2"), (28, "1.3"), (28, "1.4"), (28, "1.5"), (28, "1.6")]] := rfl


end CnLaw.Semantics.Constitutional.MartialLaw.Measures
