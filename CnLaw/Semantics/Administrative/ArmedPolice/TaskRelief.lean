import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国人民武装警察法》第38、39条　执行任务与协助任务的损害保障

2020-06-20 修订，2020-06-21 施行。
https://nyncj.linzhi.gov.cn/nmj/c104171/202006/51f2e19b85bc4e729b939593de23242d.shtml

一次查询固定一个主体、一次任务及一项身份关系。履职与协助分别录入因果证据。
未核实有无损害或因果关系时填 undetermined。否定仅指本款要件不成立。
-/

namespace CnLaw.Semantics.ArmedPolice.TaskRelief
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Clause where
  | serviceBenefit
  | supportDuty
  | protectedConduct
  | helperRelief
  deriving DecidableEq, Repr

@[legal_model] def art38p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_053", "2020-06-20"⟩ (.ordinary 38) "1"
    "人民武装警察因执行任务牺牲、伤残的，按照国家有关军人抚恤优待的规定给予抚恤优待。").literalModel
    "履职所致牺牲或伤残适用军人抚恤优待规定。"
    "定位本款规范，具体事实要件见 serviceBenefit。" [.serviceBenefit]

@[legal_model] def art38p1Map : LegalModel.EnumerationMapping art38p1 :=
  art38p1.mapSingle "人民武装警察因执行任务牺牲、伤残的，按照国家有关军人抚恤优待的规定给予抚恤优待。"

@[norm_projection] def art38p1Projection : LegalModel.EnumerationProjection art38p1 :=
  art38p1Map.statement .right "人民武装警察"
    (decode := art38p1Map.decodeExact "因执行任务牺牲、伤残的，按照国家有关军人抚恤优待的规定给予抚恤优待"
      "人民武装警察因执行任务牺牲、伤残的，按照国家有关军人抚恤优待的规定给予抚恤优待。")
    (prerequisites := ["因执行任务牺牲、伤残"])

@[legal_model] def art39p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_053", "2020-06-20"⟩ (.ordinary 39) "1"
    "人民武装警察部队依法执行任务，公民、法人和其他组织应当给予必要的支持和协助。").literalModel
    "依法执行任务时负有必要支持和协助义务。"
    "定位本款规范，具体事实要件见 supportDuty。" [.supportDuty]

@[legal_model] def art39p1Map : LegalModel.EnumerationMapping art39p1 :=
  art39p1.mapSingle "人民武装警察部队依法执行任务，公民、法人和其他组织应当给予必要的支持和协助。"

@[norm_projection] def art39p1Projection : LegalModel.EnumerationProjection art39p1 :=
  art39p1Map.statement .duty "公民、法人和其他组织"
    (decode := art39p1Map.decodeExact "给予必要的支持和协助"
      "人民武装警察部队依法执行任务，公民、法人和其他组织应当给予必要的支持和协助。")
    (prerequisites := ["人民武装警察部队依法执行任务"])

@[legal_model] def art39p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_053", "2020-06-20"⟩ (.ordinary 39) "2"
    "公民、法人和其他组织对人民武装警察部队执行任务给予协助的行为受法律保护。").literalModel
    "协助行为本身受法律保护。"
    "定位本款规范，具体事实要件见 protectedConduct。" [.protectedConduct]

@[legal_model] def art39p2Map : LegalModel.EnumerationMapping art39p2 :=
  art39p2.mapSingle "公民、法人和其他组织对人民武装警察部队执行任务给予协助的行为受法律保护。"

@[norm_projection] def art39p2Projection : LegalModel.EnumerationProjection art39p2 :=
  art39p2Map.statement .right "公民、法人和其他组织"
    (decode := art39p2Map.decodeExact "对人民武装警察部队执行任务给予协助的行为受法律保护"
      "公民、法人和其他组织对人民武装警察部队执行任务给予协助的行为受法律保护。")
    (prerequisites := ["对人民武装警察部队执行任务给予协助"])

@[legal_model] def art39p3 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_053", "2020-06-20"⟩ (.ordinary 39) "3"
    "公民、法人和其他组织因协助人民武装警察部队执行任务牺牲、伤残或者遭受财产损失的，按照国家有关规定给予抚恤优待或者相应补偿。").literalModel
    "因协助发生所列损害，按国家有关规定给予抚恤优待或者相应补偿。"
    "定位本款规范，具体事实要件见 helperRelief。" [.helperRelief]

@[legal_model] def art39p3Map : LegalModel.EnumerationMapping art39p3 :=
  art39p3.mapSingle "公民、法人和其他组织因协助人民武装警察部队执行任务牺牲、伤残或者遭受财产损失的，按照国家有关规定给予抚恤优待或者相应补偿。"

@[norm_projection] def art39p3Projection : LegalModel.EnumerationProjection art39p3 :=
  art39p3Map.statement .right "公民、法人和其他组织"
    (decode := art39p3Map.decodeExact "按照国家有关规定给予抚恤优待或者相应补偿"
      "公民、法人和其他组织因协助人民武装警察部队执行任务牺牲、伤残或者遭受财产损失的，按照国家有关规定给予抚恤优待或者相应补偿。")
    (prerequisites := ["因协助人民武装警察部队执行任务牺牲、伤残或者遭受财产损失"])

/-- 同一项损害的发生及其与所查行为之间的因果关系。 -/
@[legal_model] structure Loss where
  occurred : FactStatus
  causedByAct : FactStatus

@[legal_model] structure Harm where
  sacrifice : Loss
  disability : Loss
  property : Loss

@[legal_model] def Loss.attributed (x : Loss) : FactStatus :=
  x.occurred.and x.causedByAct

@[legal_model] def Harm.casualty (h : Harm) : FactStatus :=
  h.sacrifice.attributed.or h.disability.attributed

@[legal_model] def serviceBenefit : LegalModel (FactStatus → Harm → FactStatus) :=
  art38p1.reading.source.literalModel
    "人民武装警察因履职牺牲或伤残时适用军人抚恤优待规定。"
    "仅查第38条，财产损失不参与本项判断。"
    (fun officer h => officer.and h.casualty)
    (externalFacts := ["人民武装警察身份、牺牲或伤残及其与执行任务的因果关系。"])

@[legal_model] structure Assistance where
  /-- 是否属于公民、法人或其他组织。 -/
  listedParty : FactStatus
  lawfulTask : FactStatus
  /-- 是否实际协助人民武装警察部队执行任务。 -/
  assisted : FactStatus

@[legal_model] def supportDuty : LegalModel (Assistance → FactStatus) :=
  art39p1.reading.source.literalModel
    "部队依法执行任务时，列举主体应给予必要的支持和协助。"
    "只判断一般义务，具体协助的必要范围另核。"
    (fun a => a.listedParty.and a.lawfulTask)
    (externalFacts := ["主体类别、是否依法执行任务。"])

@[legal_model] def protectedConduct : LegalModel (Assistance → FactStatus) :=
  art39p2.reading.source.literalModel
    "列举主体实际协助执行任务的行为受保护。"
    "按本款明文判断，不附加受损要件。"
    (fun a => a.listedParty.and a.assisted)
    (externalFacts := ["主体类别、实际协助行为。"])

@[legal_model] def helperRelief : LegalModel (Assistance → Harm → FactStatus) :=
  art39p3.reading.source.literalModel
    "协助所致牺牲、伤残或财产损失任一项成立，适用抚恤优待或者相应补偿规定。"
    "沿用第二款的主体和协助事实，不要求先取得保护决定。给付选择和金额另核。"
    (fun a h => (protectedConduct.expected a).and (h.casualty.or h.property.attributed))
    (methods := [.literal, .systematic])
    (supporting := [⟨art39p2.reading.source, .relatedProvision, "两款针对同一主体的协助行为。"⟩])
    (externalFacts := ["主体类别、实际协助、每项损害及其与该协助的因果关系。"])

/-- 履职因果关系须落在发生的同一种人身损害上。 -/
theorem service_criteria (officer : FactStatus) (h : Harm) :
    serviceBenefit.expected officer h = .established ↔ officer = .established ∧
      ((h.sacrifice.occurred = .established ∧ h.sacrifice.causedByAct = .established) ∨
       (h.disability.occurred = .established ∧ h.disability.causedByAct = .established)) := by
  simp only [LawSource.SourceText.literalModel, LegalModel.literal, serviceBenefit, Harm.casualty, Loss.attributed,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 损害未发生或因果关系已排除，才否定这一项归因。 -/
theorem loss_exclusion (x : Loss) :
    x.attributed = .negated ↔ x.occurred = .negated ∨ x.causedByAct = .negated :=
  FactStatus.and_eq_negated_iff _ _

theorem service_exclusion (officer : FactStatus) (h : Harm) :
    serviceBenefit.expected officer h = .negated ↔ officer = .negated ∨
      (h.sacrifice.attributed = .negated ∧ h.disability.attributed = .negated) := by
  simp only [LawSource.SourceText.literalModel, LegalModel.literal, serviceBenefit, Harm.casualty,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem service_property_irrelevant (officer : FactStatus) (h : Harm) (p : Loss) :
    serviceBenefit.expected officer { h with property := p } =
      serviceBenefit.expected officer h := rfl

theorem duty_criteria (a : Assistance) :
    supportDuty.expected a = .established ↔
      a.listedParty = .established ∧ a.lawfulTask = .established := by
  exact FactStatus.and_eq_established_iff _ _

theorem duty_exclusion (a : Assistance) :
    supportDuty.expected a = .negated ↔
      a.listedParty = .negated ∨ a.lawfulTask = .negated :=
  FactStatus.and_eq_negated_iff _ _

theorem protection_criteria (a : Assistance) :
    protectedConduct.expected a = .established ↔
      a.listedParty = .established ∧ a.assisted = .established := by
  exact FactStatus.and_eq_established_iff _ _

theorem protection_exclusion (a : Assistance) :
    protectedConduct.expected a = .negated ↔
      a.listedParty = .negated ∨ a.assisted = .negated :=
  FactStatus.and_eq_negated_iff _ _

/-- 三类损害各自配对，不能借用另一项损害的因果关系。 -/
theorem helper_criteria (a : Assistance) (h : Harm) :
    helperRelief.expected a h = .established ↔
      (a.listedParty = .established ∧ a.assisted = .established) ∧
      (((h.sacrifice.occurred = .established ∧ h.sacrifice.causedByAct = .established) ∨
        (h.disability.occurred = .established ∧ h.disability.causedByAct = .established)) ∨
        (h.property.occurred = .established ∧ h.property.causedByAct = .established)) := by
  simp only [LawSource.SourceText.literalModel, LegalModel.literal, helperRelief, protectedConduct, Harm.casualty, Loss.attributed,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem helper_exclusion (a : Assistance) (h : Harm) :
    helperRelief.expected a h = .negated ↔
      (a.listedParty = .negated ∨ a.assisted = .negated) ∨
      ((h.sacrifice.attributed = .negated ∧ h.disability.attributed = .negated) ∧
        h.property.attributed = .negated) := by
  simp only [LawSource.SourceText.literalModel, LegalModel.literal, helperRelief, protectedConduct, Harm.casualty,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 两种身份分别查询。人身损害均排除时，协助者财产损失的归因状态原样保留。 -/
theorem property_boundary (officer lawful cause : FactStatus) :
    let absent : Loss := ⟨.negated, .undetermined⟩
    let h : Harm := ⟨absent, absent, ⟨.established, cause⟩⟩
    serviceBenefit.expected officer h = .negated ∧
      helperRelief.expected ⟨.established, lawful, .established⟩ h = cause := by
  cases officer <;> cases cause <;> exact ⟨rfl, rfl⟩

theorem pending_duty_with_protected_assistance :
    let a : Assistance := ⟨.established, .undetermined, .established⟩
    let absent : Loss := ⟨.negated, .undetermined⟩
    supportDuty.expected a = .undetermined ∧ protectedConduct.expected a = .established ∧
      helperRelief.expected a ⟨absent, absent, absent⟩ = .negated := by decide

theorem duty_before_assistance :
    let a : Assistance := ⟨.established, .established, .negated⟩
    supportDuty.expected a = .established ∧ protectedConduct.expected a = .negated := by decide

theorem unrelated_disability_and_pending_property :
    let h : Harm := ⟨⟨.negated, .undetermined⟩, ⟨.established, .negated⟩,
      ⟨.established, .undetermined⟩⟩
    helperRelief.expected ⟨.established, .established, .established⟩ h = .undetermined := by decide

theorem disability_suffices_despite_pending_property :
    let h : Harm := ⟨⟨.negated, .undetermined⟩, ⟨.established, .established⟩,
      ⟨.established, .undetermined⟩⟩
    serviceBenefit.expected .established h = .established ∧
      helperRelief.expected ⟨.established, .established, .established⟩ h = .established := by decide

/-- 仅财产损失已归因时，协助者身份待查仍阻止直接肯定。 -/
theorem property_only_with_pending_identity :
    let absent : Loss := ⟨.negated, .undetermined⟩
    let h : Harm := ⟨absent, absent, ⟨.established, .established⟩⟩
    serviceBenefit.expected .established h = .negated ∧
      helperRelief.expected ⟨.established, .established, .established⟩ h = .established ∧
      helperRelief.expected ⟨.undetermined, .established, .established⟩ h = .undetermined := by decide

end CnLaw.Semantics.ArmedPolice.TaskRelief
