import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国特种设备安全法》出租前后的设备安全与义务分配
2013-06-29 通过，2014-01-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_ad5e293574484b48b45047ee0ede6099.html

第22、26条核上游委托与召回，第28、29条分开核禁租和出租期间的默认分工，
第32、34条核使用条件与安全管理。每次只查同一设备、同一时点的相应事实。
各条可独立适用，不以出租为生产单位或使用单位承担义务的前提。
事实未核或证据相冲突填未定。输出只表示对应条件，不裁判个案责任。
-/

namespace CnLaw.Semantics.Social.SpecialEquipment.LeasingSafety
open CnLaw CnLaw.Organization

@[legal_auxiliary "刻画通用三值逻辑的确定结果"]
private theorem andNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "刻画通用三值逻辑的确定结果"]
private theorem orYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "刻画通用三值逻辑的确定结果"]
private theorem notYes (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "刻画通用三值逻辑的确定结果"]
private theorem notNo (a : FactStatus) :
    a.not = .negated ↔ a = .established := by
  cases a <;> decide

/-- 对制造单位委托的其他单位，核委托路径及制造单位自身的履行。
依次输入委托、相应许可、安全指导、监控、按规范校验、按规范调试。
第二项输出为委托已发生且制造单位有缺项。 -/
@[legal_model] def liftDelegation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 22 "1"
        "电梯的安装、改造、修理，必须由电梯制造单位或者其委托的依照本法取得相应许可的单位进行。电梯制造单位委托其他单位进行电梯安装、改造、修理的，应当对其安装、改造、修理进行安全指导和监控，并按照安全技术规范的要求进行校验和调试。电梯制造单位对电梯安全性能负责。"
     methods := [.literal]
     conclusion := "委托和许可须同时具备。委托即触发制造单位的四项要求，受托人无证也不能消除这些要求。"
     scopeNote := "只查其他单位承接电梯安装、改造或修理。不评价制造单位自行施工或最终安全性能。" },
   fun entrusted licensed guide monitor verify tune =>
     (entrusted.and licensed, entrusted.and ((guide.and monitor).and (verify.and tune)).not)⟩

theorem lift_contractor_route (e l g m v t : FactStatus) :
    ((liftDelegation.expected e l g m v t).1 = .established ↔
      e = .established ∧ l = .established) ∧
    ((liftDelegation.expected e l g m v t).1 = .negated ↔
      e = .negated ∨ l = .negated) := by
  exact ⟨FactStatus.and_eq_established_iff e l, andNo e l⟩

theorem lift_maker_omission (e l g m v t : FactStatus) :
    ((liftDelegation.expected e l g m v t).2 = .established ↔
      e = .established ∧ ((g = .negated ∨ m = .negated) ∨ (v = .negated ∨ t = .negated))) ∧
    ((liftDelegation.expected e l g m v t).2 = .negated ↔
      e = .negated ∨ ((g = .established ∧ m = .established) ∧
        (v = .established ∧ t = .established))) := by
  simp [liftDelegation, FactStatus.and_eq_established_iff, andNo, notYes, notNo]

/-- 就同一缺陷分别核生产原因、危及安全、同一性。 -/
@[legal_model] def productionRecall :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 26 "1"
        "国家建立缺陷特种设备召回制度。因生产原因造成特种设备存在危及安全的同一性缺陷的，特种设备生产单位应当立即停止生产，主动召回。"
     methods := [.literal]
     conclusion := "立即停产与主动召回共用触发条件，均不以行政机关先行发现为条件。"
     scopeNote := "只判生产单位义务的发生，不判断实际履行和行政责令。" },
   fun cause danger common => (cause.and danger).and common⟩

theorem equipment_recall_trigger (c d i : FactStatus) :
    (productionRecall.expected c d i = .established ↔
      (c = .established ∧ d = .established) ∧ i = .established) ∧
    (productionRecall.expected c d i = .negated ↔
      (c = .negated ∨ d = .negated) ∨ i = .negated) := by
  simp [productionRecall, FactStatus.and_eq_established_iff, andNo]

/-- 出租与使用均核同一设备。未检和已检不合格均明确不满足检验合格，
仅缺检验证据则填未定。报废指已经报废。 -/
@[legal_model] structure Equipment where
  licensedProduction : FactStatus
  phasedOut : FactStatus
  scrapped : FactStatus
  passedInspection : FactStatus

@[legal_model] def leaseBan :
    LegalModel (Equipment → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 28 "1"
        "特种设备出租单位不得出租未取得许可生产的特种设备或者国家明令淘汰和已经报废的特种设备，以及未按照安全技术规范的要求进行维护保养和未经检验或者检验不合格的特种设备。"
     methods := [.literal]
     conclusion := "各类不安全设备分别禁租。任一事由已证即足够，无须同时淘汰和报废。"
     scopeNote := "查出租单位拟出租设备。最后一项为是否已按安全技术规范维护保养。" },
   fun x maintained =>
     (x.licensedProduction.not.or (x.phasedOut.or x.scrapped)).or
       (maintained.not.or x.passedInspection.not)⟩

theorem unsafe_lease_grounds (x : Equipment) (m : FactStatus) :
    (leaseBan.expected x m = .established ↔
      (x.licensedProduction = .negated ∨ (x.phasedOut = .established ∨ x.scrapped = .established)) ∨
        (m = .negated ∨ x.passedInspection = .negated)) ∧
    (leaseBan.expected x m = .negated ↔
      (x.licensedProduction = .established ∧ (x.phasedOut = .negated ∧ x.scrapped = .negated)) ∧
        (m = .established ∧ x.passedInspection = .established)) := by
  simp [leaseBan, orYes, FactStatus.or_eq_negated_iff, notYes, notNo]

/-- 对使用管理、维护保养逐项调用。输入处于出租期间、该项另有法律规定、
该项另有有效约定。输出只问出租单位的默认分配规则是否适用。 -/
@[legal_model] def lessorDefault :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 29 "1"
        "特种设备在出租期间的使用管理和维护保养义务由特种设备出租单位承担，法律另有规定或者当事人另有约定的除外。"
     methods := [.literal]
     conclusion := "任一例外成立即排除该项默认规则，另一例外未查清不妨碍排除。"
     scopeNote := "不推定承租人承担义务。法律与约定的适用性、效力另核。" },
   fun during statute agreement => during.and (statute.or agreement).not⟩

theorem lessor_default_exceptions (d s a : FactStatus) :
    (lessorDefault.expected d s a = .established ↔
      d = .established ∧ s = .negated ∧ a = .negated) ∧
    (lessorDefault.expected d s a = .negated ↔
      d = .negated ∨ s = .established ∨ a = .established) := by
  simp [lessorDefault, FactStatus.and_eq_established_iff, andNo, orYes, FactStatus.or_eq_negated_iff, notYes, notNo]

/-- 即使另有约定排除维护保养的默认分工，未按规范维保仍足以禁租。 -/
theorem maintenance_agreement_no_waiver (x : Equipment) (s : FactStatus) :
    lessorDefault.expected .established s .established = .negated ∧
    leaseBan.expected x .negated = .established := by
  exact ⟨(lessor_default_exceptions _ _ _).2.mpr (.inr (.inr rfl)),
    (unsafe_lease_grounds _ _).1.mpr (.inr (.inl rfl))⟩

@[legal_model] def useRequirements :
    LegalModel (Equipment → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 32 "1"
        "特种设备使用单位应当使用取得许可生产并经检验合格的特种设备。"
     methods := [.literal]
     conclusion := "许可生产与检验合格缺一不可。"
     scopeNote := "只核使用单位选用设备的两项正面条件。" },
   fun x => x.licensedProduction.and x.passedInspection⟩

@[legal_model] def useBan :
    LegalModel (Equipment → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 32 "2"
        "禁止使用国家明令淘汰和已经报废的特种设备。"
     methods := [.literal]
     conclusion := "淘汰与已经报废分别构成禁用事由。"
     scopeNote := "只核本款禁用，不从否定结果推定允许使用。" },
   fun x => x.phasedOut.or x.scrapped⟩

theorem equipment_use_requirements (x : Equipment) :
    (useRequirements.expected x = .established ↔
      x.licensedProduction = .established ∧ x.passedInspection = .established) ∧
    (useRequirements.expected x = .negated ↔
      x.licensedProduction = .negated ∨ x.passedInspection = .negated) := by
  simp [useRequirements, FactStatus.and_eq_established_iff, andNo]

theorem equipment_use_prohibitions (x : Equipment) :
    (useBan.expected x = .established ↔ x.phasedOut = .established ∨ x.scrapped = .established) ∧
    (useBan.expected x = .negated ↔ x.phasedOut = .negated ∧ x.scrapped = .negated) := by
  simp [useBan, orYes, FactStatus.or_eq_negated_iff]

/-- 禁租事由全排除还需维保合规。这里只比较事实条件，不转移主体义务。 -/
theorem equipment_lease_use_bridge (x : Equipment) (m : FactStatus) :
    leaseBan.expected x m = .negated ↔ useRequirements.expected x = .established ∧
      useBan.expected x = .negated ∧ m = .established := by
  rw [(unsafe_lease_grounds x m).2, (equipment_use_requirements x).1,
    (equipment_use_prohibitions x).2]
  exact ⟨fun ⟨⟨l, b⟩, k, p⟩ => ⟨⟨l, p⟩, b, k⟩, fun ⟨⟨l, p⟩, b, k⟩ => ⟨⟨l, b⟩, k, p⟩⟩

/-- 许可、检验均满足，淘汰仍同时触发禁租和禁用。 -/
theorem phased_out_even_if_passed (s m : FactStatus) :
    let x : Equipment := ⟨.established, .established, s, .established⟩
    useRequirements.expected x = .established ∧ useBan.expected x = .established ∧
      leaseBan.expected x m = .established := by
  cases s <;> cases m <;> decide

/-- 使用单位安全管理制度的明列种类。 -/
@[legal_model, legal_non_action] inductive SystemKind where
  | postResponsibility | hazardControl | emergencyRescue
  deriving DecidableEq

@[legal_model] def namedSystems :
    LegalModel (List SystemKind) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 34 "1"
        "特种设备使用单位应当建立岗位责任、隐患治理、应急救援等安全管理制度"
     methods := [.literal]
     conclusion := "按原文顺序列出三种制度。"
     scopeNote := "等字保留其他制度，不视为穷尽。" },
   [.postResponsibility, .hazardControl, .emergencyRescue]⟩

@[legal_model] def systemWords : LegalModel.EnumerationMapping namedSystems :=
  { entries := [("岗位责任", [.postResponsibility]), ("隐患治理", [.hazardControl]),
                ("应急救援", [.emergencyRescue])] }

@[legal_model] def managementMinimum :
    LegalModel ((SystemKind → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 34 "1"
        "特种设备使用单位应当建立岗位责任、隐患治理、应急救援等安全管理制度，制定操作规程，保证特种设备安全运行。"
     methods := [.literal]
     conclusion := "明列制度须逐项建立，还须制定操作规程。"
     scopeNote := "只核明列最低要求，不判断其他制度和实际安全运行。" },
   fun established rules => (FactStatus.all (namedSystems.expected.map established)).and rules⟩

theorem equipment_management_minimum (f : SystemKind → FactStatus) (r : FactStatus) :
    (managementMinimum.expected f r = .established ↔
      (f .postResponsibility = .established ∧ f .hazardControl = .established ∧
        f .emergencyRescue = .established) ∧ r = .established) ∧
    (managementMinimum.expected f r = .negated ↔
      (f .postResponsibility = .negated ∨ f .hazardControl = .negated ∨
        f .emergencyRescue = .negated) ∨ r = .negated) := by
  simp [managementMinimum, namedSystems, FactStatus.all, FactStatus.and_established,
    FactStatus.and_eq_established_iff, andNo]

-- 逐一锁定主引与辅助引文位置。
example :
    let r := liftDelegation.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((22, "1"), []) := rfl

example :
    let r := productionRecall.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((26, "1"), []) := rfl

example :
    let r := leaseBan.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((28, "1"), []) := rfl

example :
    let r := lessorDefault.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((29, "1"), []) := rfl

example :
    let r := useRequirements.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((32, "1"), []) := rfl

example :
    let r := useBan.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((32, "2"), []) := rfl

example :
    let r := namedSystems.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((34, "1"), []) := rfl

example :
    let r := managementMinimum.reading
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    (pos r.source.provision, r.supporting.map fun a => pos a.source.provision) =
      ((34, "1"), []) := rfl

end CnLaw.Semantics.Social.SpecialEquipment.LeasingSafety
