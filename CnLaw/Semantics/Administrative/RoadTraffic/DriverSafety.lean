import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国道路交通安全法》上路条件与驾驶证审验
2021-04-29 施行的第三次修正文本。第18、19条先分车辆登记与驾驶许可，
第21、22条分别检查车和人，第23、24条区分定期审验与可延长审验期。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html

每次核同一对象同一场景。事实未查清或证据相互矛盾时，该项输入为未定。
仅输出各款条件或履行状态，不推断整体通行许可或处罚。
-/

namespace CnLaw.Semantics.RoadTraffic.DriverSafety
open CnLaw CnLaw.Organization

@[legal_model] def registrationBarrier :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 18 "1"
        "依法应当登记的非机动车，经公安机关交通管理部门登记后，方可上道路行驶。"
     methods := [.literal]
     conclusion := "应登记且在拟上路时尚未登记才构成本款障碍。"
     scopeNote := "限拟上道路行驶的非机动车。种类依当地规定外核。"
     externalFacts := ["依法应登记、上路前已经公安机关交通管理部门登记。"] },
   fun required registeredBefore => required.and registeredBefore.not⟩


theorem nonmotor_registration_barrier (r d : FactStatus) :
    (registrationBarrier.expected r d = .established ↔ r = .established ∧ d = .negated) ∧
    (registrationBarrier.expected r d = .negated ↔ r = .negated ∨ d = .established) := by
  cases r <;> cases d <;> decide

@[legal_model] def ordinaryIssue :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 19 "2"
        "申请机动车驾驶证，应当符合国务院公安部门规定的驾驶许可条件；经考试合格后，由公安机关交通管理部门发给相应类别的机动车驾驶证。"
     methods := [.literal]
     conclusion := "申请条件和考试合格共同触发公安机关交通管理部门发给相应类别驾驶证的要求。"
     scopeNote := "限普通申请，不据此认定实际发证。"
     externalFacts := ["符合国务院公安部门规定的许可条件、考试已合格。"] },
   fun qualified passed => qualified.and passed⟩

@[legal_model] def foreignIssue :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 19 "3"
        "持有境外机动车驾驶证的人，符合国务院公安部门规定的驾驶许可条件，经公安机关交通管理部门考核合格的，可以发给中国的机动车驾驶证。"
     methods := [.literal]
     conclusion := "境外持证、符合条件和考核合格共同构成可发中国驾驶证的条件。"
     scopeNote := "只核本款许可，不推定必须发证。"
     externalFacts := ["境外持证、符合国务院公安部门规定的许可条件、经公安机关交通管理部门考核合格。"] },
   fun holds qualified assessed => (holds.and qualified).and assessed⟩

theorem ordinary_driver_issue_conditions (q p : FactStatus) :
    (ordinaryIssue.expected q p = .established ↔ q = .established ∧ p = .established) ∧
    (ordinaryIssue.expected q p = .negated ↔ q = .negated ∨ p = .negated) := by
  cases q <;> cases p <;> decide

theorem foreign_driver_issue_conditions (h q a : FactStatus) :
    (foreignIssue.expected h q a = .established ↔
      h = .established ∧ q = .established ∧ a = .established) ∧
    (foreignIssue.expected h q a = .negated ↔
      h = .negated ∨ q = .negated ∨ a = .negated) := by
  cases h <;> cases q <;> cases a <;> decide

/-- 三值析取的两端确定后，余下输入均为未定。 -/
@[legal_auxiliary "通用三值析取的肯定条件"]
private theorem eitherEstablished (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第21条列出的危险情形，各项可同时成立。 -/
@[legal_model, legal_non_action] inductive VehicleRisk where
  /-- 安全设施不全 -/
  | incomplete
  /-- 机件不符合技术标准 -/
  | substandard
  /-- 等具有安全隐患 -/
  | other
  deriving DecidableEq, Repr

@[legal_model] def vehicleRisks :
    LegalModel (List VehicleRisk) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 21 "1"
        "不得驾驶安全设施不全或者机件不符合技术标准等具有安全隐患的机动车。"
     methods := [.literal]
     conclusion := "各项分别核实，任一成立即足。"
     scopeNote := "等字保留其他具有安全隐患的情形。"
     externalFacts := ["逐项核定事实。"] },
   [.incomplete, .substandard, .other]⟩

@[legal_model] def vehicleRisksTerms : LegalModel.EnumerationMapping vehicleRisks :=
  { entries := [("安全设施不全", [.incomplete]),
                ("机件不符合技术标准", [.substandard]),
                ("等具有安全隐患", [.other])] }

@[legal_model] def preDrive :
    LegalModel (FactStatus → (VehicleRisk → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 21 "1"
        "驾驶人驾驶机动车上道路行驶前，应当对机动车的安全技术性能进行认真检查；不得驾驶安全设施不全或者机件不符合技术标准等具有安全隐患的机动车。"
     methods := [.literal]
     conclusion := "分别输出未认真检查和因车辆存在安全隐患而禁止驾驶。"
     scopeNote := "限驾驶人驾驶机动车上道路行驶前的检查节点。检查行为不决定隐患是否存在。"
     externalFacts := ["是否已认真检查安全技术性能、各项隐患。"] },
   fun inspected risk =>
     (inspected.not, (vehicleRisks.expected.map risk).foldr FactStatus.or .negated)⟩

theorem predrive_vehicle_risk_test (i : FactStatus) (r : VehicleRisk → FactStatus) :
    ((preDrive.expected i r).2 = .established ↔
      r .incomplete = .established ∨ r .substandard = .established ∨ r .other = .established) ∧
    ((preDrive.expected i r).2 = .negated ↔
      r .incomplete = .negated ∧ r .substandard = .negated ∧ r .other = .negated) := by
  simp [preDrive, vehicleRisks, eitherEstablished, FactStatus.or_eq_negated_iff]

theorem predrive_inspection_independent (r : VehicleRisk → FactStatus) :
    (preDrive.expected .established r).1 = .negated ∧
    (preDrive.expected .negated r).1 = .established ∧
    (preDrive.expected .undetermined r).1 = .undetermined ∧
    (preDrive.expected .established r).2 = (preDrive.expected .negated r).2 := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 第22条列出的危险情形，各项可同时成立。 -/
@[legal_model, legal_non_action] inductive DriverRisk where
  /-- 饮酒 -/
  | alcohol
  /-- 服用国家管制的精神药品 -/
  | psychotropic
  /-- 麻醉药品 -/
  | narcotic
  /-- 患有妨碍安全驾驶机动车的疾病 -/
  | illness
  /-- 过度疲劳影响安全驾驶 -/
  | fatigue
  deriving DecidableEq, Repr

@[legal_model] def driverRisks :
    LegalModel (List DriverRisk) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 22 "2"
        "饮酒、服用国家管制的精神药品或者麻醉药品，或者患有妨碍安全驾驶机动车的疾病，或者过度疲劳影响安全驾驶的，不得驾驶机动车。"
     methods := [.literal]
     conclusion := "各项分别核实，任一成立即足。"
     scopeNote := "疲劳须达到过度且影响安全驾驶，疾病须妨碍安全驾驶。"
     externalFacts := ["逐项核定事实。"] },
   [.alcohol, .psychotropic, .narcotic, .illness, .fatigue]⟩

@[legal_model] def driverRisksTerms : LegalModel.EnumerationMapping driverRisks :=
  { entries := [("饮酒", [.alcohol]),
                ("服用国家管制的精神药品", [.psychotropic]),
                ("麻醉药品", [.narcotic]),
                ("患有妨碍安全驾驶机动车的疾病", [.illness]),
                ("过度疲劳影响安全驾驶", [.fatigue])] }

/-- 两类药品均核服用国家管制药品的事实，不能以持有替代。 -/
@[legal_model] def driverBar : LegalModel ((DriverRisk → FactStatus) → FactStatus) :=
  ⟨{ source := driverRisks.reading.source
     methods := [.literal]
     conclusion := "任一情形成立即不得驾驶机动车，其他项未知不消除此项禁止。"
     scopeNote := "只核驾驶机动车的身体或用药等情形，不推定酒精浓度。"
     externalFacts := ["饮酒、服用国家管制的两类药品及疾病、疲劳的法定影响分别核定。"] },
   fun risk => (driverRisks.expected.map risk).foldr FactStatus.or .negated⟩

theorem driver_impairment_bar_test (r : DriverRisk → FactStatus) :
    (driverBar.expected r = .established ↔
      r .alcohol = .established ∨ r .psychotropic = .established ∨
      r .narcotic = .established ∨ r .illness = .established ∨ r .fatigue = .established) ∧
    (driverBar.expected r = .negated ↔
      r .alcohol = .negated ∧ r .psychotropic = .negated ∧
      r .narcotic = .negated ∧ r .illness = .negated ∧ r .fatigue = .negated) := by
  simp [driverBar, driverRisks, eitherEstablished, FactStatus.or_eq_negated_iff]

theorem inspected_vehicle_driver_bar (r : DriverRisk → FactStatus)
    (h : r .fatigue = .established) :
    preDrive.expected .established (fun _ => .negated) = (.negated, .negated) ∧
    driverBar.expected r = .established :=
  ⟨rfl, (driver_impairment_bar_test r).1.mpr (by simp [h])⟩

@[legal_model] def reviewPending :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 23 "1"
        "公安机关交通管理部门依照法律、行政法规的规定，定期对机动车驾驶证实施审验。"
     methods := [.literal]
     conclusion := "本期已依法到期且公安机关交通管理部门尚未审验时，定期审验仍待履行。"
     scopeNote := "限同一机动车驾驶证。是否到期按法律、行政法规及已生效延期外核。"
     externalFacts := ["本期到期、该部门已实施本期审验。"] },
   fun due reviewed => due.and reviewed.not⟩

@[legal_model] def reviewExtension :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 24 "2"
        "对遵守道路交通安全法律、法规，在一年内无累积记分的机动车驾驶人，可以延长机动车驾驶证的审验期。"
     methods := [.literal, .systematic]
     supporting := [⟨reviewPending.reading.source, .relatedProvision, "同一驾驶证的定期审验制度。"⟩]
     conclusion := "分别判断定期审验是否待履行和是否具备可延长审验期的条件。"
     scopeNote := "一年内无累积记分按适用办法核定。可延长不等于已延长。"
     externalFacts := ["本期到期与审验事实、驾驶人遵守道路交通安全法律法规、一年内无累积记分。"] },
   fun due reviewed compliant clearYear =>
     (reviewPending.expected due reviewed, compliant.and clearYear)⟩

theorem licence_review_outstanding (d r c y : FactStatus) :
    ((reviewExtension.expected d r c y).1 = .established ↔ d = .established ∧ r = .negated) ∧
    ((reviewExtension.expected d r c y).1 = .negated ↔ d = .negated ∨ r = .established) := by
  simp only [reviewExtension, reviewPending]
  cases d <;> cases r <;> decide

theorem licence_extension_eligibility (d r c y : FactStatus) :
    ((reviewExtension.expected d r c y).2 = .established ↔ c = .established ∧ y = .established) ∧
    ((reviewExtension.expected d r c y).2 = .negated ↔ c = .negated ∨ y = .negated) := by
  simp only [reviewExtension]
  cases c <;> cases y <;> decide

example : reviewExtension.expected .established .negated .established .established =
    (.established, .established) := rfl

-- 按条文顺序固定主引与辅引的位置。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let refs := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (pos r.source, r.supporting.map fun x => pos x.source)
    [refs registrationBarrier.reading,
     refs ordinaryIssue.reading,
     refs foreignIssue.reading,
     refs vehicleRisks.reading,
     refs preDrive.reading,
     refs driverRisks.reading,
     refs driverBar.reading,
     refs reviewPending.reading,
     refs reviewExtension.reading] =
    [((18, "1"), []),
     ((19, "2"), []),
     ((19, "3"), []),
     ((21, "1"), []),
     ((21, "1"), []),
     ((22, "2"), []),
     ((22, "2"), []),
     ((23, "1"), []),
     ((24, "2"), [(23, "1")])] := rfl

end CnLaw.Semantics.RoadTraffic.DriverSafety
