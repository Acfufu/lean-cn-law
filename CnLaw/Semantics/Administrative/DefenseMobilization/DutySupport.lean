import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 国防勤务的保障分工和个人待遇
《中华人民共和国国防动员法》第61、62条，2026-08-28 修订，2026-10-01 施行。
https://www.mod.gov.cn/gfbw/fgwx/16482045.html
一次评价同一勤务及其人员。分开核对集体层面的任务与个人层面的待遇。
-/

namespace CnLaw.Semantics.DefenseMobilization.DutySupport
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Trigger where
  | assigned | civil | crossCivil | support | accompanying | separate
  | employed | withoutEmployer | causalLoss
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Effect where
  | countyOrAboveOrganizes
  | localCommand | localProvision | regionalCountyOrAboveCoordinates
  | militaryCommand | unitProvision | localSupportProvision
  | originalPay | originalAllowances | originalBenefits
  | localCountyMilitiaReference | localCountyPreferentialTreatment
  deriving DecidableEq, Repr

/-- 第61条第1款。县级以上人民政府组织承担勤务的组织和公民。 -/
@[legal_model] def organization : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 61) "1"
    "组织和公民担负国防勤务，由县级以上人民政府负责组织。").literalModel
    "县级以上人民政府组织承担勤务的组织和公民。" "限第61条第1款本分句，事实由外部核定。"
    [(.assigned, .countyOrAboveOrganizes)]

@[legal_model] def organizationMap : LegalModel.EnumerationMapping organization :=
  organization.mapSingleExplicit "组织和公民担负国防勤务，由县级以上人民政府负责组织"
    [(.assigned, .countyOrAboveOrganizes)]

@[norm_projection] def organizationProjection : LegalModel.EnumerationProjection organization :=
  organizationMap.statement .duty "县级以上人民政府"
    (decode := organizationMap.decodeExact "负责组织组织和公民担负国防勤务"
      "组织和公民担负国防勤务，由县级以上人民政府负责组织")
    (prerequisites := ["组织和公民担负国防勤务"])

/-- 第61条第2款。当地人民政府负责第二款的指挥和勤务、生活保障。 -/
@[legal_model] def localDuties : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 61) "2"
    "担负预防与救助战争灾害、协助维护社会秩序勤务的专业保障队伍和公民，由当地人民政府指挥并提供勤务和生活保障").literalModel
    "当地人民政府负责第二款的指挥和勤务、生活保障。" "限第61条第2款本分句，事实由外部核定。"
    [(.civil, .localCommand),
     (.civil, .localProvision)]

@[legal_model] def localMap : LegalModel.EnumerationMapping localDuties :=
  localDuties.mapSingleExplicit "担负预防与救助战争灾害、协助维护社会秩序勤务的专业保障队伍和公民，由当地人民政府指挥并提供勤务和生活保障"
    [(.civil, .localCommand),
     (.civil, .localProvision)]

@[norm_projection] def localProjection : LegalModel.EnumerationProjection localDuties :=
  localMap.statement .duty "当地人民政府"
    (decode := localMap.decodeExact "指挥担负预防与救助战争灾害、协助维护社会秩序勤务的专业保障队伍和公民并提供勤务和生活保障"
      "担负预防与救助战争灾害、协助维护社会秩序勤务的专业保障队伍和公民，由当地人民政府指挥并提供勤务和生活保障")
    (prerequisites := ["担负预防与救助战争灾害、协助维护社会秩序勤务"])

/-- 第61条第2款。第二款跨区时由相关区域县级以上地方人民政府组织落实保障。 -/
@[legal_model] def coordination : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 61) "2"
    "跨行政区域执行勤务的，由相关行政区域的县级以上地方人民政府组织落实相关保障。").literalModel
    "第二款跨区时由相关区域县级以上地方人民政府组织落实保障。" "限第61条第2款本分句，事实由外部核定。"
    [(.crossCivil, .regionalCountyOrAboveCoordinates)]

@[legal_model] def coordinationMap : LegalModel.EnumerationMapping coordination :=
  coordination.mapSingleExplicit "跨行政区域执行勤务的，由相关行政区域的县级以上地方人民政府组织落实相关保障"
    [(.crossCivil, .regionalCountyOrAboveCoordinates)]

@[norm_projection] def coordinationProjection : LegalModel.EnumerationProjection coordination :=
  coordinationMap.statement .duty "相关行政区域的县级以上地方人民政府"
    (decode := coordinationMap.decodeExact "组织落实相关保障"
      "跨行政区域执行勤务的，由相关行政区域的县级以上地方人民政府组织落实相关保障")
    (prerequisites := ["跨行政区域执行勤务"])

/-- 第61条第3款。第三款由军事机关指挥。 -/
@[legal_model] def command : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 61) "3"
    "担负支援保障军队作战勤务的专业保障队伍和公民，由军事机关指挥").literalModel
    "第三款由军事机关指挥。" "限第61条第3款本分句，事实由外部核定。"
    [(.support, .militaryCommand)]

@[legal_model] def commandMap : LegalModel.EnumerationMapping command :=
  command.mapSingleExplicit "担负支援保障军队作战勤务的专业保障队伍和公民，由军事机关指挥"
    [(.support, .militaryCommand)]

@[norm_projection] def commandProjection : LegalModel.EnumerationProjection command :=
  commandMap.statement .duty "军事机关"
    (decode := commandMap.decodeExact "指挥担负支援保障军队作战勤务的专业保障队伍和公民"
      "担负支援保障军队作战勤务的专业保障队伍和公民，由军事机关指挥")
    (prerequisites := ["担负支援保障军队作战勤务"])

/-- 第61条第3款。第三款伴随时由所在部队提供勤务和生活保障。 -/
@[legal_model] def unit : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 61) "3"
    "伴随部队行动的由所在部队提供勤务和生活保障").literalModel
    "第三款伴随时由所在部队提供勤务和生活保障。" "限第61条第3款本分句，事实由外部核定。"
    [(.accompanying, .unitProvision)]

@[legal_model] def unitMap : LegalModel.EnumerationMapping unit :=
  unit.mapSingleExplicit "伴随部队行动的由所在部队提供勤务和生活保障"
    [(.accompanying, .unitProvision)]

@[norm_projection] def unitProjection : LegalModel.EnumerationProjection unit :=
  unitMap.statement .duty "所在部队"
    (decode := unitMap.decodeExact "提供勤务和生活保障"
      "伴随部队行动的由所在部队提供勤务和生活保障")
    (prerequisites := ["伴随部队行动"])

/-- 第61条第3款。第三款其余对象由当地人民政府提供勤务和生活保障。 -/
@[legal_model] def other : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 61) "3"
    "其他的由当地人民政府提供勤务和生活保障。").literalModel
    "第三款其余对象由当地人民政府提供勤务和生活保障。" "限第61条第3款本分句，事实由外部核定。"
    [(.separate, .localSupportProvision)]

@[legal_model] def otherMap : LegalModel.EnumerationMapping other :=
  other.mapSingleExplicit "其他的由当地人民政府提供勤务和生活保障"
    [(.separate, .localSupportProvision)]

@[norm_projection] def otherProjection : LegalModel.EnumerationProjection other :=
  otherMap.statement .duty "当地人民政府"
    (decode := otherMap.decodeExact "提供勤务和生活保障"
      "其他的由当地人民政府提供勤务和生活保障")
    (prerequisites := ["其他情形"])

/-- 第62条第1款。执行期间延续原单位工资、津贴和其他福利。 -/
@[legal_model] def retention : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 62) "1"
    "担负国防勤务的人员在执行勤务期间，继续享有原工作单位的工资、津贴和其他福利待遇").literalModel
    "执行期间延续原单位工资、津贴和其他福利。" "限第62条第1款本分句，事实由外部核定。"
    [(.employed, .originalPay),
     (.employed, .originalAllowances),
     (.employed, .originalBenefits)]

@[legal_model] def retentionMap : LegalModel.EnumerationMapping retention :=
  retention.mapSingleExplicit "担负国防勤务的人员在执行勤务期间，继续享有原工作单位的工资、津贴和其他福利待遇"
    [(.employed, .originalPay),
     (.employed, .originalAllowances),
     (.employed, .originalBenefits)]

@[norm_projection] def retentionProjection : LegalModel.EnumerationProjection retention :=
  retentionMap.statement .right "担负国防勤务的人员"
    (decode := retentionMap.decodeExact "继续享有原工作单位的工资、津贴和其他福利待遇"
      "担负国防勤务的人员在执行勤务期间，继续享有原工作单位的工资、津贴和其他福利待遇")
    (prerequisites := ["执行勤务期间", "有工作单位"])
    (proceduralTiming := some "执行勤务期间")

/-- 第62条第1款。执行期间无工作单位由当地县级人民政府参照民兵执行战备勤务补贴标准给予补贴。 -/
@[legal_model] def subsidy : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 62) "1"
    "没有工作单位的，由当地县级人民政府参照民兵执行战备勤务的补贴标准给予补贴").literalModel
    "执行期间无工作单位由当地县级人民政府参照民兵执行战备勤务补贴标准给予补贴。" "限第62条第1款本分句，事实由外部核定。"
    [(.withoutEmployer, .localCountyMilitiaReference)]

@[legal_model] def subsidyMap : LegalModel.EnumerationMapping subsidy :=
  subsidy.mapSingleExplicit "没有工作单位的，由当地县级人民政府参照民兵执行战备勤务的补贴标准给予补贴"
    [(.withoutEmployer, .localCountyMilitiaReference)]

@[norm_projection] def subsidyProjection : LegalModel.EnumerationProjection subsidy :=
  subsidyMap.statement .right "没有工作单位的担负国防勤务的人员"
    (decode := subsidyMap.decodeExact "获得补贴"
      "没有工作单位的，由当地县级人民政府参照民兵执行战备勤务的补贴标准给予补贴")
    (prerequisites := ["执行勤务期间", "没有工作单位"])
    (proceduralTiming := some "执行勤务期间")
    (quantityConstraint := some "参照民兵执行战备勤务的补贴标准")

/-- 第62条第1款。因勤伤亡由当地县级人民政府依军人抚恤优待条例等规定给予抚恤优待。 -/
@[legal_model] def relief : LegalModel (List (Trigger × Effect)) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_055", "2026-08-28"⟩ (.ordinary 62) "1"
    "因执行国防勤务伤亡的，由当地县级人民政府按照《军人抚恤优待条例》等有关规定给予抚恤优待。").literalModel
    "因勤伤亡由当地县级人民政府依军人抚恤优待条例等规定给予抚恤优待。" "限第62条第1款本分句，事实由外部核定。"
    [(.causalLoss, .localCountyPreferentialTreatment)]

@[legal_model] def reliefMap : LegalModel.EnumerationMapping relief :=
  relief.mapSingleExplicit "因执行国防勤务伤亡的，由当地县级人民政府按照《军人抚恤优待条例》等有关规定给予抚恤优待"
    [(.causalLoss, .localCountyPreferentialTreatment)]

/-- 仅比对固定抽取 S055.i_97 的末项。解码其主体描述以核对因勤伤亡这一事实，
不把抽取的 right 标签用作受领资格结论。法条给付主体见 reliefDuty。 -/
@[norm_projection] def reliefProjection : LegalModel.EnumerationProjection relief :=
  reliefMap.subject .right "获得抚恤优待"
    (decode := reliefMap.decodeExact "因执行国防勤务伤亡的人员"
      "因执行国防勤务伤亡的，由当地县级人民政府按照《军人抚恤优待条例》等有关规定给予抚恤优待")
    (prerequisites := ["因执行国防勤务伤亡"])
    (quantityConstraint := some "按照《军人抚恤优待条例》等有关规定")
    (variants := [(fun _ => "执行国防勤务期间伤亡的人员", none)])
    (wrongStatements := ["获得补贴"])

/-- 对同一项勤务分别认定。仅确认承担勤务时，尚可能无法归入第二款或第三款。 -/
@[legal_model, legal_non_action] inductive Category where
  | reliefOrOrder | militarySupport | outsideBoth
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已排除第61条第2、3款两类勤务的范围外标记，类别待核另用 none"]
  Category.outsideBoth

/-- 第二款两种任务共用同一套指挥和保障规则。 -/
@[legal_model] def civilCategory : LegalModel (List Category) :=
  localDuties.withExpected [.reliefOrOrder] "预防与救助战争灾害、协助维护社会秩序均归入第二款。"

@[legal_model] def civilCategoryMap : LegalModel.EnumerationMapping civilCategory :=
  civilCategory.mapSingleExplicit "预防与救助战争灾害、协助维护社会秩序勤务" [.reliefOrOrder]

@[legal_model] def supportCategory : LegalModel (List Category) :=
  command.withExpected [.militarySupport] "支援保障军队作战勤务归入第三款。"

@[legal_model] def supportCategoryMap : LegalModel.EnumerationMapping supportCategory :=
  supportCategory.mapSingleExplicit "支援保障军队作战勤务" [.militarySupport]

@[legal_model] structure Assignment where
  /-- 组织或公民担负本项国防勤务。 -/
  assigned : FactStatus
  teamOrCitizen : FactStatus
  category : Option Category
  crossRegion : FactStatus
  accompanies : FactStatus

/-- 同一勤务中的个人，期间指所查待遇归属期。伤亡因果关系另核。 -/
@[legal_model] structure Person where
  serves : FactStatus
  during : FactStatus
  hasEmployer : FactStatus
  casualtyDueToDuty : FactStatus

@[legal_model] def qualifies (a : Assignment) (k : Category) : FactStatus :=
  a.assigned.and (a.teamOrCitizen.and (match a.category with
    | none => .undetermined
    | some c => .ofBool (decide (c = k))))

@[legal_model] def applies (a : Assignment) (p : Person) : Trigger → FactStatus
  | .assigned => a.assigned
  | .civil => qualifies a .reliefOrOrder
  | .crossCivil => (qualifies a .reliefOrOrder).and a.crossRegion
  | .support => qualifies a .militarySupport
  | .accompanying => (qualifies a .militarySupport).and a.accompanies
  | .separate => (qualifies a .militarySupport).and a.accompanies.not
  | .employed => (p.serves.and p.during).and p.hasEmployer
  | .withoutEmployer => (p.serves.and p.during).and p.hasEmployer.not
  | .causalLoss => p.serves.and p.casualtyDueToDuty

/-- 每项效果有独立键。按投影所绑定的规则求值，缺失键不作否定。 -/
@[legal_model] def assess (a : Assignment) (p : Person) (e : Effect) : FactStatus :=
  let rules := organization.expected ++ localDuties.expected ++ coordination.expected ++
    command.expected ++ unit.expected ++ other.expected ++ retention.expected ++
    subsidy.expected ++ relief.expected
  match rules.find? (fun r => decide (r.2 = e)) with
  | some r => applies a p r.1
  | none => .undetermined

/-- 以组织职责为起点，关联两类勤务分工及同项勤务的个人待遇。 -/
@[legal_model] def assessmentModel : LegalModel (Assignment → Person → Effect → FactStatus) :=
  ⟨{ organization.reading with
      supporting := [
        localDuties.asRelatedSupport "第二款的对象、指挥和保障。",
        coordination.asRelatedSupport "第二款跨区时另核组织落实。",
        command.asRelatedSupport "第三款的对象与指挥。",
        unit.asRelatedSupport "伴随部队行动时的保障。",
        other.asRelatedSupport "第三款明确不伴随时的保障。",
        retention.asRelatedSupport "执行期间延续原单位待遇。",
        subsidy.asRelatedSupport "执行期间无单位的参照补贴。",
        relief.asRelatedSupport "因勤伤亡另核抚恤优待。"]
      conclusion := "按勤务类别区分指挥与保障主体，个人期间待遇和因勤伤亡抚恤分别核查。"
      scopeNote := "同一项勤务。跨区落实按第二款语境处理。仅判断本条各项条件，不决定给付数额。"
      externalFacts := ["担负勤务的主体、类别、跨区和伴随情况", "个人执行期间、单位关系和伤亡因果"] },
    assess⟩

/-- 第62条末句以给付机关为主体。伤亡事实触发依有关规定办理的职责，
具体受领人须另核，不能把死亡情形也处理为本人受领。 -/
@[legal_model] def reliefDuty :
    LegalModel (Assignment → Person → LegalModel.EnumerationRelation × String × String × FactStatus) :=
  relief.withExpected (fun a p =>
    (.duty, "当地县级人民政府", "按照《军人抚恤优待条例》等有关规定给予抚恤优待",
     assess a p .localCountyPreferentialTreatment))
    "因执行国防勤务伤亡，由当地县级人民政府依有关规定给予抚恤优待。"
    "只核本句的职责和触发条件，不认定具体受领人。"

/-- 第61条第1款，组织职责不以查明具体类别为条件。 -/
theorem organizer (a p) : assess a p .countyOrAboveOrganizes = a.assigned := rfl

/-- 两类指挥和保障逐项保留三态。类别未核时，已排除的其他必要条件仍有效。 -/
theorem provision_status (a : Assignment) (p : Person) :
    let civil := a.assigned.and (a.teamOrCitizen.and (match a.category with
      | none => .undetermined
      | some .reliefOrOrder => .established
      | _ => .negated))
    let support := a.assigned.and (a.teamOrCitizen.and (match a.category with
      | none => .undetermined
      | some .militarySupport => .established
      | _ => .negated))
    (assess a p .localCommand, assess a p .localProvision,
     assess a p .regionalCountyOrAboveCoordinates, assess a p .militaryCommand,
     assess a p .unitProvision, assess a p .localSupportProvision) =
    (civil, civil, civil.and a.crossRegion, support, support.and a.accompanies,
     support.and a.accompanies.not) := by
  obtain ⟨_, _, category, _, _⟩ := a
  cases category with
  | none => rfl
  | some k => cases k <;> rfl

/-- 第61条第2款，跨区落实保障不改变指挥主体。 -/
theorem regional_iff (a p) :
    assess a p .regionalCountyOrAboveCoordinates = .established ↔
    assess a p .localCommand = .established ∧ a.crossRegion = .established :=
  FactStatus.and_eq_established_iff (qualifies a .reliefOrOrder) _

private theorem qualifies_iff (a : Assignment) (k : Category) :
    qualifies a k = .established ↔
    a.assigned = .established ∧ a.teamOrCitizen = .established ∧ a.category = some k := by
  cases h : a.category <;>
    simp [qualifies, h, FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff]

theorem civil_iff (a p) :
    assess a p .localCommand = .established ∧ assess a p .localProvision = .established ↔
    a.assigned = .established ∧ a.teamOrCitizen = .established ∧
      a.category = some .reliefOrOrder := by
  change qualifies a .reliefOrOrder = _ ∧ qualifies a .reliefOrOrder = _ ↔ _
  rw [and_self, qualifies_iff]

/-- 第61条第3款，伴随与否不影响指挥。跨区事实也不能决定勤务类别。 -/
theorem command_iff (a p) :
    assess a p .militaryCommand = .established ↔
    a.assigned = .established ∧ a.teamOrCitizen = .established ∧
      a.category = some .militarySupport :=
  qualifies_iff a .militarySupport

/-- 第61条第3款，“其他”限于第三款且已排除伴随的情形。 -/
theorem support_split (a p) :
    (assess a p .unitProvision = .established ↔
      assess a p .militaryCommand = .established ∧ a.accompanies = .established) ∧
    (assess a p .localSupportProvision = .established ↔
      assess a p .militaryCommand = .established ∧ a.accompanies = .negated) := by
  change ((qualifies a .militarySupport).and a.accompanies = .established ↔
    qualifies a .militarySupport = .established ∧ _) ∧
    ((qualifies a .militarySupport).and a.accompanies.not = .established ↔
    qualifies a .militarySupport = .established ∧ _)
  rw [FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff]
  cases a.accompanies <;> simp [FactStatus.not]

theorem pending_provider (a p) (h : assess a p .militaryCommand = .established)
    (u : a.accompanies = .undetermined) :
    assess a p .unitProvision = .undetermined ∧
    assess a p .localSupportProvision = .undetermined := by
  change qualifies a .militarySupport = .established at h
  change (qualifies a .militarySupport).and a.accompanies = _ ∧
    (qualifies a .militarySupport).and a.accompanies.not = _
  rw [h, u]
  exact ⟨rfl, rfl⟩

/-- 第62条全款。分别核对五项结果及给付职责，不从伤亡者身份推出受领资格。 -/
theorem benefit_status (a : Assignment) (p : Person) :
    let period := p.serves.and p.during
    let retained := period.and p.hasEmployer
    (assess a p .originalPay, assess a p .originalAllowances, assess a p .originalBenefits,
     assess a p .localCountyMilitiaReference, reliefDuty.expected a p) =
    (retained, retained, retained, period.and p.hasEmployer.not,
     LegalModel.EnumerationRelation.duty, "当地县级人民政府",
     "按照《军人抚恤优待条例》等有关规定给予抚恤优待",
     p.serves.and p.casualtyDueToDuty) := rfl

-- 固定抽取与法条职责使用同一效果键。不得恢复将伤亡人员列为受领人的 actor。
example :
    reliefProjection.actor = "" ∧
    reliefProjection.prerequisites = ["因执行国防勤务伤亡"] ∧
    reliefProjection.quantityConstraint = some "按照《军人抚恤优待条例》等有关规定" ∧
    reliefProjection.decode "因执行国防勤务伤亡的人员" =
      some [(.causalLoss, .localCountyPreferentialTreatment)] ∧
    reliefProjection.decode "执行国防勤务期间伤亡的人员" = none := by decide +kernel

/-- 第62条前两分句，执行期间有单位保留三类待遇，无单位才给参照补贴。 -/
theorem benefits_iff (a p) :
    (assess a p .originalPay = .established ∧
     assess a p .originalAllowances = .established ∧
     assess a p .originalBenefits = .established ↔
       p.serves = .established ∧ p.during = .established ∧ p.hasEmployer = .established) ∧
    (assess a p .localCountyMilitiaReference = .established ↔
       p.serves = .established ∧ p.during = .established ∧ p.hasEmployer = .negated) := by
  change (applies a p .employed = .established ∧ applies a p .employed = .established ∧
    applies a p .employed = .established ↔ _) ∧ (applies a p .withoutEmployer = .established ↔ _)
  cases h : p.hasEmployer <;>
    simp [applies, h, FactStatus.and_eq_established_iff, FactStatus.not]

theorem no_double_payment (a p) (h : assess a p .originalPay = .established) :
    assess a p .localCountyMilitiaReference = .negated := by
  change (p.serves.and p.during).and p.hasEmployer = .established at h
  change (p.serves.and p.during).and p.hasEmployer.not = .negated
  rw [((FactStatus.and_eq_established_iff _ _).mp h).2]
  cases p.serves.and p.during <;> rfl

/-- 第62条末句，不把给付核查日仍在执勤或没有单位作为抚恤条件。 -/
theorem preferential_iff (a p) :
    assess a p .localCountyPreferentialTreatment = .established ↔
      p.serves = .established ∧ p.casualtyDueToDuty = .established :=
  FactStatus.and_eq_established_iff _ _

theorem employer_pending (a c) :
    let p : Person := ⟨.established, .established, .undetermined, c⟩
    assess a p .originalPay = .undetermined ∧
    assess a p .localCountyMilitiaReference = .undetermined ∧
    assess a p .localCountyPreferentialTreatment = c := by
  cases c <;> exact ⟨rfl, rfl, rfl⟩

/-- 第61条第3款和第62条：保障提供者改变，个人补贴与抚恤仍可并行。 -/
theorem parallel_rights (cross follows : FactStatus) :
    let a : Assignment := ⟨.established, .established, some .militarySupport, cross, follows⟩
    let p : Person := ⟨.established, .established, .negated, .established⟩
    assess a p .militaryCommand = .established ∧
    assess a p .unitProvision = follows ∧
    assess a p .localSupportProvision = follows.not ∧
    assess a p .regionalCountyOrAboveCoordinates = .negated ∧
    assess a p .localCountyMilitiaReference = .established ∧
    assess a p .localCountyPreferentialTreatment = .established := by
  cases follows <;> exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

-- 跨区落实与当地指挥并存，不能套用第三款的“其他”。在职且因勤伤亡仍保留原待遇。
example :
    let a : Assignment := ⟨.established, .established, some .reliefOrOrder, .established, .negated⟩
    let p : Person := ⟨.established, .established, .established, .established⟩
    assess a p .localCommand = .established ∧
    assess a p .regionalCountyOrAboveCoordinates = .established ∧
    assess a p .localSupportProvision = .negated ∧
    assess a p .originalPay = .established ∧
    assess a p .localCountyMilitiaReference = .negated ∧
    assess a p .localCountyPreferentialTreatment = .established := by decide

-- 期间外不能主张该期间补贴，伤亡因果未明亦不能直接排除抚恤。
example (a) :
    let p : Person := ⟨.established, .negated, .negated, .undetermined⟩
    assess a p .localCountyMilitiaReference = .negated ∧
    assess a p .localCountyPreferentialTreatment = .undetermined := ⟨rfl, rfl⟩

-- 已确认承担，类别待定。县级以上组织职责明确，跨区本身不足以决定适用第二款。
example (p) :
    let a : Assignment := ⟨.established, .established, none, .established, .negated⟩
    assess a p .countyOrAboveOrganizes = .established ∧
    assess a p .regionalCountyOrAboveCoordinates = .undetermined ∧
    assess a p .militaryCommand = .undetermined := ⟨rfl, rfl, rfl⟩

-- 两个类别表与实际指挥路径一致。类别已排除与尚未核实须能区分。
example (a p) (h : a.assigned = .established) (t : a.teamOrCitizen = .established) :
    (assess a p .localCommand, assess a p .militaryCommand) =
      match a.category with
      | none => (.undetermined, .undetermined)
      | some c => (FactStatus.ofBool (civilCategory.expected.contains c),
                   FactStatus.ofBool (supportCategory.expected.contains c)) := by
  change (qualifies a .reliefOrOrder, qualifies a .militarySupport) = _
  unfold qualifies
  rw [h, t]
  cases a.category with
  | none => rfl
  | some c => cases c <;> rfl

-- 已核实担负勤务且有单位时，期间待核会使三项延续待遇共同待核。
example (a c) :
    let p : Person := ⟨.established, .undetermined, .established, c⟩
    assess a p .originalPay = .undetermined ∧
    assess a p .originalAllowances = .undetermined ∧
    assess a p .originalBenefits = .undetermined ∧
    assess a p .localCountyMilitiaReference = .negated ∧
    assess a p .localCountyPreferentialTreatment = c := by
  cases c <;> exact ⟨rfl, rfl, rfl, rfl, rfl⟩

end CnLaw.Semantics.DefenseMobilization.DutySupport
