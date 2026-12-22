import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.OpenEnumeration

/-!
# 机动车转让后发生交通事故的赔偿责任

《民法典》第1210、1214条（2021年1月1日施行），道路交通事故损害赔偿解释
第2、4条（2020年修正，2021年1月1日施行）及侵权责任编解释（一）第20条
（2024年9月27日施行）。假定已按两份解释各自的第26条确定时间效力。
分别核对一笔转让的责任、特定抗辩及多次转让时两类请求的支持条件。
各项否定只排除本条所述路径，不裁定其他依据、请求竞合或最终赔付数额。
-/

namespace CnLaw.Semantics.CivilCommercial.Tort.VehicleTransfer

open CnLaw CnLaw.Organization
open CnLaw.Semantics.ComparisonConditions (Residual)

/-! ## 同一笔转让中，交付与登记的作用 -/

@[legal_model] structure Transfer where
  /-- 买卖或其他方式的转让。 -/
  transferred : FactStatus
  delivered : FactStatus
  /-- 已办理本次转让的登记。 -/
  registered : FactStatus
  /-- 该车发生交通事故造成损害。 -/
  accidentHarm : FactStatus
  /-- 属于该机动车一方责任。 -/
  vehicleSide : FactStatus
  /-- 转让时是拼装车。 -/
  assembled : FactStatus
  /-- 转让时已达报废标准。 -/
  scrapStandard : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art1210Transferee : LegalModel (Transfer → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1210 "1"
       "当事人之间已经以买卖或者其他方式转让并交付机动车但是未办理登记，发生交通事故造成损害，属于该机动车一方责任的，由受让人承担赔偿责任。"
     methods := [.literal]
     conclusion := "转让并交付但未登记，事故致损且属该车一方责任时，由受让人承担赔偿责任。"
     scopeNote := "核对受让人的责任，不据此排除其他主体的责任。"
     externalFacts := ["转让、交付、转让登记、事故致损和机动车一方责任的认定"] },
   fun f => f.transferred.and (f.delivered.and
     (f.registered.not.and (f.accidentHarm.and f.vehicleSide)))⟩

theorem transferee_iff (f : Transfer) :
    art1210Transferee.expected f = .established ↔
      f.transferred = .established ∧ f.delivered = .established ∧
      f.registered = .negated ∧ f.accidentHarm = .established ∧ f.vehicleSide = .established := by
  simp only [art1210Transferee, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem transferee_negated_iff (f : Transfer) :
    art1210Transferee.expected f = .negated ↔
      f.transferred = .negated ∨ f.delivered = .negated ∨
      f.registered = .established ∨ f.accidentHarm = .negated ∨ f.vehicleSide = .negated := by
  simp only [art1210Transferee, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

@[legal_model] def art1214Joint : LegalModel (Transfer → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 1214 "1"
       "以买卖或者其他方式转让拼装或者已经达到报废标准的机动车，发生交通事故造成损害的，由转让人和受让人承担连带责任。"
     methods := [.literal]
     conclusion := "转让拼装或已达报废标准的机动车，发生交通事故致损时，转让人和受让人承担连带责任。"
     scopeNote := "仅按本条列明的两类车核对。其他依法禁行车辆另见道路交通事故损害赔偿解释第4条。"
     externalFacts := ["转让时的拼装、报废标准认定", "转让及该车事故致损事实"] },
   fun f => f.transferred.and (f.accidentHarm.and (f.assembled.or f.scrapStandard))⟩

theorem joint_iff (f : Transfer) :
    art1214Joint.expected f = .established ↔
      f.transferred = .established ∧ f.accidentHarm = .established ∧
      (f.assembled = .established ∨ f.scrapStandard = .established) := by
  simp only [art1214Joint, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem joint_negated_iff (f : Transfer) :
    art1214Joint.expected f = .negated ↔
      f.transferred = .negated ∨ f.accidentHarm = .negated ∨
      (f.assembled = .negated ∧ f.scrapStandard = .negated) := by
  simp only [art1214Joint, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 将第1210条的三个条件移植到第1214条，会漏掉本条所列的情形。 -/
theorem joint_independent (f : Transfer) (delivery registration side : FactStatus) :
    art1214Joint.expected
      { f with delivered := delivery, registered := registration, vehicleSide := side } = art1214Joint.expected f := by
  rfl

/-- 已转让并交付的拼装车事故致损，属本车一方责任。只有第1210条的判断随登记变化。 -/
theorem registration_boundary (r scrap : FactStatus) :
    let f : Transfer := ⟨.established, .established, r, .established, .established, .established, scrap⟩
    art1210Transferee.expected f = r.not ∧ art1214Joint.expected f = .established := by
  cases r <;> cases scrap <;> decide

/-! ## 侵权责任编解释（一）第20条的特定免责理由 -/

/-- 针对本次转让的一名转让人或受让人，记录其主张的内容，不判断是否真的知情。 -/
@[legal_model] structure Plea where
  seeksExemption : FactStatus
  /-- 主张不知道该车存在所涉拼装或已达报废标准的情形。 -/
  deniesKnowledge : FactStatus
  /-- 同时主张自己不应当知道该情形。 -/
  deniesConstructiveKnowledge : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def tort20RejectPlea : LegalModel (Transfer → Plea → FactStatus) :=
  ⟨{ source := .inEdition ⟨"civil_code_tort_interp1", "2023-12-18"⟩ 20 "1"
       "以买卖或者其他方式转让拼装或者已经达到报废标准的机动车，发生交通事故造成损害，转让人、受让人以其不知道且不应当知道该机动车系拼装或者已经达到报废标准为由，主张不承担侵权责任的，人民法院不予支持。"
     methods := [.literal]
     supporting := [⟨art1214Joint.reading.source, .relatedProvision,
       "民法典第1214条与本条列明的车辆、转让和事故致损条件相同。"⟩]
     conclusion := "符合第1214条的转让中，以不知道且不应当知道该车状况为由主张免责，法院不予支持。"
     scopeNote := "肯定表示对该特定免责主张不予支持。未提出该理由时，不推导其他抗辩的结果。"
     externalFacts := ["转让人或受让人身份、涉案车辆及事故事实", "是否以这两项理由主张免责"] },
   fun f p => (art1214Joint.expected f).and
     (p.seeksExemption.and (p.deniesKnowledge.and p.deniesConstructiveKnowledge))⟩

theorem reject_iff (f : Transfer) (p : Plea) :
    tort20RejectPlea.expected f p = .established ↔
      (f.transferred = .established ∧ f.accidentHarm = .established ∧
        (f.assembled = .established ∨ f.scrapStandard = .established)) ∧
      p.seeksExemption = .established ∧ p.deniesKnowledge = .established ∧
      p.deniesConstructiveKnowledge = .established := by
  simp only [tort20RejectPlea, FactStatus.and_eq_established_iff, joint_iff]

theorem reject_negated_iff (f : Transfer) (p : Plea) :
    tort20RejectPlea.expected f p = .negated ↔
      (f.transferred = .negated ∨ f.accidentHarm = .negated ∨
        (f.assembled = .negated ∧ f.scrapStandard = .negated)) ∨
      p.seeksExemption = .negated ∨ p.deniesKnowledge = .negated ∨
      p.deniesConstructiveKnowledge = .negated := by
  simp only [tort20RejectPlea, FactStatus.and_eq_negated_iff, joint_negated_iff]

theorem plea_boundary (f : Transfer) (h : art1214Joint.expected f = .established)
    (secondGround : FactStatus) :
    tort20RejectPlea.expected f ⟨.established, .established, secondGround⟩ = secondGround := by
  simp only [tort20RejectPlea, h]
  cases secondGround <;> rfl

/-! ## 多次转让同一辆车时的请求对象 -/

@[legal_model] structure Chain where
  repeatedTransfers : FactStatus
  /-- 是否已办理所涉转让登记。 -/
  registered : FactStatus
  accidentHarm : FactStatus
  vehicleSide : FactStatus
  /-- 所核对的人是最后一次转让并交付的受让人。 -/
  lastDeliveredTransferee : FactStatus
  /-- 当事人请求该人承担赔偿责任。 -/
  seeksCompensation : FactStatus
  assembled : FactStatus
  scrapStandard : FactStatus
  /-- 其他依法禁止行驶的机动车。个案依据及车辆状态需另行核定。 -/
  otherwiseProhibited : FactStatus
  /-- 所核对的群体请求涵盖所有转让人和受让人。 -/
  targetsAllParties : FactStatus
  /-- 对该组人请求的是连带责任。 -/
  seeksJointLiability : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def traffic2Last : LegalModel (Chain → FactStatus) :=
  ⟨{ source := .inEdition ⟨"traffic_accident_interp1", "2020-12-23"⟩ 2 "1"
       "被多次转让但是未办理登记的机动车发生交通事故造成损害，属于该机动车一方责任，当事人请求由最后一次转让并交付的受让人承担赔偿责任的，人民法院应予支持。"
     methods := [.literal]
     supporting := [⟨art1210Transferee.reading.source, .relatedProvision,
       "民法典第1210条规定未登记转让中受让人的赔偿责任。"⟩]
     conclusion := "多次转让未登记、事故致损且属该车一方责任，支持向最后一次转让并交付的受让人请求赔偿。"
     scopeNote := "按转让并交付认定请求对象，仅有最后一次签约记录不能确定交付。"
     externalFacts := ["转让、交付顺序和登记情况", "事故致损及该车一方责任", "请求的对象与内容"] },
   fun c => c.repeatedTransfers.and (c.registered.not.and
     (c.accidentHarm.and (c.vehicleSide.and (c.lastDeliveredTransferee.and c.seeksCompensation))))⟩

theorem last_iff (c : Chain) :
    traffic2Last.expected c = .established ↔
      c.repeatedTransfers = .established ∧ c.registered = .negated ∧
      c.accidentHarm = .established ∧ c.vehicleSide = .established ∧
      c.lastDeliveredTransferee = .established ∧ c.seeksCompensation = .established := by
  simp only [traffic2Last, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem last_negated_iff (c : Chain) :
    traffic2Last.expected c = .negated ↔
      c.repeatedTransfers = .negated ∨ c.registered = .established ∨
      c.accidentHarm = .negated ∨ c.vehicleSide = .negated ∨
      c.lastDeliveredTransferee = .negated ∨ c.seeksCompensation = .negated := by
  simp only [traffic2Last, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

@[legal_model] def traffic4All : LegalModel (Chain → FactStatus) :=
  ⟨{ source := .inEdition ⟨"traffic_accident_interp1", "2020-12-23"⟩ 4 "1"
       "拼装车、已达到报废标准的机动车或者依法禁止行驶的其他机动车被多次转让，并发生交通事故造成损害，当事人请求由所有的转让人和受让人承担连带责任的，人民法院应予支持。"
     methods := [.literal]
     supporting := [⟨art1214Joint.reading.source, .relatedProvision,
       "民法典第1214条列明拼装或已达报废标准的机动车。本条另有其他依法禁行车辆。"⟩]
     conclusion := "所列车辆被多次转让且事故致损，支持请求所有转让人和受让人承担连带责任。"
     scopeNote := "本条独立核对禁行范围与请求范围，不引入第2条的未登记及该车一方责任要件。"
     externalFacts := ["多次转让和事故致损", "拼装、报废及其他依法禁行事由", "诉请是否涉及全部转让人与受让人的连带责任"] },
   fun c =>
     let vehicles := (Residual.explicit Chain.otherwiseProhibited).assess
       (c.assembled.or c.scrapStandard) c
     c.repeatedTransfers.and (c.accidentHarm.and (vehicles.and (c.targetsAllParties.and c.seeksJointLiability)))⟩

theorem all_joint_iff (c : Chain) :
    traffic4All.expected c = .established ↔
      c.repeatedTransfers = .established ∧ c.accidentHarm = .established ∧
      ((c.assembled = .established ∨ c.scrapStandard = .established) ∨
        c.otherwiseProhibited = .established) ∧
      c.targetsAllParties = .established ∧ c.seeksJointLiability = .established := by
  simp only [traffic4All, Residual.assess, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

theorem all_joint_negated_iff (c : Chain) :
    traffic4All.expected c = .negated ↔
      c.repeatedTransfers = .negated ∨ c.accidentHarm = .negated ∨
      ((c.assembled = .negated ∧ c.scrapStandard = .negated) ∧
        c.otherwiseProhibited = .negated) ∨
      c.targetsAllParties = .negated ∨ c.seeksJointLiability = .negated := by
  simp only [traffic4All, Residual.assess, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff]

/-- 其他条件齐备、拼装与报废均被排除时，其他禁行依据决定第4条的判断。 -/
theorem other_prohibition (r side target claim other : FactStatus) :
    traffic4All.expected ⟨.established, r, .established, side, target, claim,
      .negated, .negated, other, .established, .established⟩ = other := by
  cases other <;> rfl

/-- 已达报废标准，多次转让未登记且事故致损属本车一方责任。
两项请求分别核对，允许同时满足，也保留各自待查的情形。 -/
theorem requests_independent (lastClaim allClaim : FactStatus) :
    let c : Chain := ⟨.established, .negated, .established, .established,
      .established, lastClaim, .undetermined, .established, .undetermined, .established, allClaim⟩
    traffic2Last.expected c = lastClaim ∧ traffic4All.expected c = allClaim := by
  cases lastClaim <;> cases allClaim <;> decide

/-- 登记已办，或本车一方责任已排除，第2条不适用。第4条仍按其自身要件核对。 -/
theorem registered_or_no_side (c : Chain)
    (h : c.registered = .established ∨ c.vehicleSide = .negated) :
    traffic2Last.expected c = .negated ∧
      traffic4All.expected c =
        traffic4All.expected { c with registered := .negated, vehicleSide := .established } := by
  refine ⟨(last_negated_iff c).2 ?_, rfl⟩
  rcases h with hr | hs
  · exact .inr (.inl hr)
  · exact .inr (.inr (.inr (.inl hs)))

/-- 提出了两种请求，仍需分别查明最后一次交付的受让人及连带请求覆盖的人员范围。 -/
theorem target_boundary (lastTarget allTargets : FactStatus) :
    let c : Chain := ⟨.established, .negated, .established, .established,
      lastTarget, .established, .established, .undetermined, .undetermined, allTargets, .established⟩
    traffic2Last.expected c = lastTarget ∧ traffic4All.expected c = allTargets := by
  cases lastTarget <;> cases allTargets <;> decide

-- 责任结果相同也不能把法律与司法解释的条号或版本互换。
example :
    [art1210Transferee.reading, art1214Joint.reading, tort20RejectPlea.reading,
      traffic2Last.reading, traffic4All.reading].map (fun r => r.source.provision) =
      [⟨.registered "cn_03_001", "2021-01-01", 1210, "1"⟩,
       ⟨.registered "cn_03_001", "2021-01-01", 1214, "1"⟩,
       ⟨.registered "civil_code_tort_interp1", "2023-12-18", 20, "1"⟩,
       ⟨.registered "traffic_accident_interp1", "2020-12-23", 2, "1"⟩,
       ⟨.registered "traffic_accident_interp1", "2020-12-23", 4, "1"⟩] := rfl

end CnLaw.Semantics.CivilCommercial.Tort.VehicleTransfer
