import CnLaw.Semantics.CivilCommercial.ElectronicSignature.Certification

/-!
《中华人民共和国电子签名法》2019-04-23 修正，第29、30条。
金额单位为分。分别筛查服务者和直接负责的主管人员，不合并处罚。
-/
namespace CnLaw.Semantics.ElectronicSignature.ServiceFines
open CnLaw CnLaw.Organization

/-- 罚款是否触发与数额能否确定分列。上下限均含本数。 -/
@[legal_model] structure Exposure where
  triggered : FactStatus
  bounds : Option (Nat × Nat)
  deriving DecidableEq, Repr

@[legal_model] structure ServiceResult where
  stopOrder : FactStatus
  confiscation : FactStatus
  fine : Exposure
  deriving DecidableEq, Repr

/-- none 为有无所得待核，some none 为已确认有所得但数额未定，some (some 0) 为无所得。 -/
@[legal_model] def service :
    LegalModel (FactStatus → FactStatus → Option (Option Nat) → ServiceResult) :=
  ⟨{ source := ⟨⟨.registered "cn_03_019", "2019-04-23", .ordinary 29, "1"⟩,
       "未经许可提供电子认证服务的，由国务院信息产业主管部门责令停止违法行为；有违法所得的，没收违法所得；违法所得三十万元以上的，处违法所得一倍以上三倍以下的罚款；没有违法所得或者违法所得不足三十万元的，处十万元以上三十万元以下的罚款。"⟩
     methods := [.literal]
     conclusion := "无证提供服务触发停止和罚款。有所得才没收全部所得，满三十万元转入倍数档。"
     scopeNote := "只查国务院信息产业主管部门依本条对提供服务者的措施，不确定具体罚款。"
     externalFacts := ["是否提供电子认证服务、是否获许可、该行为违法所得。"] },
   fun supplied licensed gain =>
     let breach := supplied.and licensed.not
     let positive := match gain with
       | none => FactStatus.undetermined
       | some (some 0) => .negated
       | _ => .established
     let bounds := match breach, gain with
       | .established, some (some g) =>
         if g < 30000000 then some (10000000, 30000000) else some (g, 3 * g)
       | _, _ => none
     ⟨breach, breach.and positive, ⟨breach, bounds⟩⟩⟩

theorem service_scope (s l : FactStatus) (g : Option (Option Nat)) :
    let r := service.expected s l g
    let b := if s = .negated ∨ l = .established then FactStatus.negated
      else if s = .established ∧ l = .negated then .established else .undetermined
    r.stopOrder = b ∧ r.fine.triggered = b ∧
    (b ≠ .established → r.fine.bounds = none) ∧
    (b = .negated → r.confiscation = .negated) := by
  cases s <;> cases l <;> simp [service, FactStatus.and, FactStatus.not]

theorem proceeds (s l : FactStatus) (g : Nat) :
    (service.expected s l (some (some g))).confiscation =
      if g = 0 then .negated else (service.expected s l (some (some g))).stopOrder := by
  cases g <;> cases s <;> cases l <;> rfl

theorem unpriced (s l : FactStatus) :
    let r := service.expected s l (some none)
    let u := service.expected s l none
    r.fine.bounds = none ∧ u.fine.bounds = none ∧ r.confiscation = r.stopOrder ∧
      u.confiscation = (if u.stopOrder = .negated then .negated else .undetermined) := by
  cases s <;> cases l <;> decide

theorem service_band (g lo hi : Nat) :
    (service.expected .established .negated (some (some g))).fine.bounds = some (lo, hi) ↔
      (g < 30000000 ∧ lo = 10000000 ∧ hi = 30000000) ∨
      (30000000 ≤ g ∧ lo = g ∧ hi = 3 * g) := by
  by_cases h : g < 30000000
  · simp [service, FactStatus.and, FactStatus.not, h, Nat.not_le.mpr h, eq_comm]
  · simp [service, FactStatus.and, FactStatus.not, h, Nat.le_of_not_gt h, eq_comm]

/-- 核对单笔拟罚金额。 -/
@[legal_model] def inBand : LegalModel (Exposure → Nat → Bool) :=
  service.withExpected (fun e f => e.bounds.any fun b => decide (b.1 ≤ f ∧ f ≤ b.2))
    (conclusion := "核对拟罚金额是否落入已输出的闭区间。无区间时不确认入围。")

/-- 无区间时，任何拟罚金额都不能确认为入围，罚款是否触发仍由 triggered 表示。 -/
theorem no_band_no_confirmation (e : Exposure) (fineFen : Nat) (h : e.bounds = none) :
    inBand.expected e fineFen = false := by
  simp [inBand, LegalModel.withExpected, h]

theorem closed_band (g f : Nat) :
    inBand.expected (service.expected .established .negated (some (some g))).fine f = true ↔
      (g < 30000000 ∧ 10000000 ≤ f ∧ f ≤ 30000000) ∨
      (30000000 ≤ g ∧ g ≤ f ∧ f ≤ 3 * g) := by
  by_cases h : g < 30000000
  · simp [inBand, LegalModel.withExpected, service, FactStatus.and, FactStatus.not, h, Nat.not_le.mpr h]
  · simp [inBand, LegalModel.withExpected, service, FactStatus.and, FactStatus.not, h, Nat.le_of_not_gt h]

/-- 分档两侧允许的罚款只有在高档所得恰好等于门槛时才有交集。 -/
theorem common_fine (a b f : Nat) (ha : a < 30000000) (hb : 30000000 ≤ b) :
    (inBand.expected (service.expected .established .negated (some (some a))).fine f = true ∧
     inBand.expected (service.expected .established .negated (some (some b))).fine f = true) ↔
      b = 30000000 ∧ f = 30000000 := by
  rw [closed_band, closed_band]
  omega

/-- none 为是否报告待核，some none 为确认未报。提前日数可为负，指停服后才报。 -/
@[legal_model] def supervisor :
    LegalModel (FactStatus → FactStatus → Option (Option Int) → FactStatus → Exposure) :=
  ⟨{ source := ⟨⟨.registered "cn_03_019", "2019-04-23", .ordinary 30, "1"⟩,
       "电子认证服务提供者暂停或者终止电子认证服务，未在暂停或者终止服务六十日前向国务院信息产业主管部门报告的，由国务院信息产业主管部门对其直接负责的主管人员处一万元以上五万元以下的罚款。"⟩
     supporting := [⟨Certification.report.reading.source, .relatedProvision, "复用第23条第2款报告提前量比较。"⟩]
     methods := [.literal]
     conclusion := "实际暂停或终止且未及时报告时，对直接负责的主管人员处一万至五万元罚款。"
     scopeNote := "以实际停服日计算，借用计划已定时的比较函数，恰六十日并列试算。不以承接协商或通知替代报告。"
     externalFacts := ["提供者实际暂停或终止、直接负责主管人员身份、向国务院信息产业主管部门报告的提前量。"] },
   fun occurred direct filing endpoint =>
     let missed := match filing with
       | none => FactStatus.undetermined
       | some none => .established
       | some (some d) =>
         (Certification.report.expected .established endpoint (some d) .undetermined .undetermined).1.not
     let liable := (occurred.and direct).and missed
     ⟨liable, if liable = .established then some (1000000, 5000000) else none⟩⟩

theorem supervisor_result (a r e : FactStatus) (x : Option (Option Int)) :
    let m := match x with
      | none => FactStatus.undetermined
      | some none => .established
      | some (some d) => if d = 60 then e.not else if d ≤ 59 then .established else .negated
    let t := if a = .negated ∨ r = .negated ∨ m = .negated then FactStatus.negated
      else if a = .established ∧ r = .established ∧ m = .established then .established
      else .undetermined
    supervisor.expected a r x e =
      ⟨t, if t = .established then some (1000000, 5000000) else none⟩ := by
  have timing (d : Int) :
      (Certification.report.expected .established e (some d) .undetermined .undetermined).1.not =
        if d = 60 then e.not else if d ≤ 59 then .established else .negated := by
    rw [Certification.report_status]
    simp
    simp only [show d ≤ 59 ↔ d < 60 by omega]
    split <;> first | rfl | split <;> rfl
  have combine (v : FactStatus) : (a.and r).and v =
      if a = .negated ∨ r = .negated ∨ v = .negated then .negated
      else if a = .established ∧ r = .established ∧ v = .established then .established
      else .undetermined := by
    cases a <;> cases r <;> cases v <;> decide
  rcases x with _ | (_ | d) <;> simp [supervisor, timing, combine]

theorem endpoint_split (d : Int) :
    supervisor.expected .established .established (some (some d)) .established ≠
    supervisor.expected .established .established (some (some d)) .negated ↔ d = 60 := by
  rw [supervisor_result, supervisor_result]
  by_cases h : d = 60 <;> simp [h, FactStatus.not]

example : service.expected .established .negated (some (some 0)) =
    ⟨.established, .negated, ⟨.established, some (10000000, 30000000)⟩⟩ := by decide
example : service.expected .established .negated (some (some 30000001)) =
    ⟨.established, .established, ⟨.established, some (30000001, 90000003)⟩⟩ := by decide
example : supervisor.expected .established .established (some none) .undetermined =
    ⟨.established, some (1000000, 5000000)⟩ := by decide
example : supervisor.expected .undetermined .established (some (some 61)) .undetermined =
    ⟨.negated, none⟩ := by decide

example : supervisor.expected .established .established (some (some 60)) .undetermined =
    ⟨.undetermined, none⟩ := by decide
example : supervisor.expected .established .negated (some (some 59)) .negated =
    ⟨.negated, none⟩ := by decide
example : supervisor.expected .established .established (some (some 59)) .established =
    ⟨.established, some (1000000, 5000000)⟩ := by decide

/-- 第29条各处分分量与第30条个人责任分别定位。 -/
@[legal_model, legal_non_action] inductive Clause where
  | cessation | proceedsForfeiture | proportionalBand | fixedBand | supervisorBand
  deriving DecidableEq, Repr

@[legal_model] def serviceClauses : LegalModel (List Clause) :=
  service.withExpected [.cessation, .proceedsForfeiture, .proportionalBand, .fixedBand]

@[legal_model] def serviceMapping : LegalModel.EnumerationMapping serviceClauses :=
  serviceClauses.mapSingleExplicit
    "未经许可提供电子认证服务的，由国务院信息产业主管部门责令停止违法行为；有违法所得的，没收违法所得；违法所得三十万元以上的，处违法所得一倍以上三倍以下的罚款；没有违法所得或者违法所得不足三十万元的，处十万元以上三十万元以下的罚款"
    [.cessation, .proceedsForfeiture, .proportionalBand, .fixedBand]

@[norm_projection] def serviceProjection : LegalModel.EnumerationProjection serviceClauses :=
  serviceMapping.statement .penalty "未经许可提供电子认证服务的单位或个人"
    (decode := serviceMapping.decodeExact "责令停止违法行为；没收违法所得；处以罚款"
      "未经许可提供电子认证服务的，由国务院信息产业主管部门责令停止违法行为；有违法所得的，没收违法所得；违法所得三十万元以上的，处违法所得一倍以上三倍以下的罚款；没有违法所得或者违法所得不足三十万元的，处十万元以上三十万元以下的罚款")
    (prerequisites := ["未经许可提供电子认证服务"])
    (quantityConstraint := some "违法所得三十万元以上的，处违法所得一倍以上三倍以下的罚款；没有违法所得或者违法所得不足三十万元的，处十万元以上三十万元以下的罚款")

@[legal_model] def supervisorClauses : LegalModel (List Clause) :=
  supervisor.withExpected [.supervisorBand]

@[legal_model] def supervisorMapping : LegalModel.EnumerationMapping supervisorClauses :=
  supervisorClauses.mapSingleExplicit
    "电子认证服务提供者暂停或者终止电子认证服务，未在暂停或者终止服务六十日前向国务院信息产业主管部门报告的，由国务院信息产业主管部门对其直接负责的主管人员处一万元以上五万元以下的罚款"
    [.supervisorBand]

@[norm_projection] def supervisorProjection : LegalModel.EnumerationProjection supervisorClauses :=
  supervisorMapping.statement .penalty "电子认证服务提供者的直接负责的主管人员"
    (decode := supervisorMapping.decodeExact "处一万元以上五万元以下的罚款"
      "电子认证服务提供者暂停或者终止电子认证服务，未在暂停或者终止服务六十日前向国务院信息产业主管部门报告的，由国务院信息产业主管部门对其直接负责的主管人员处一万元以上五万元以下的罚款")
    (prerequisites := ["电子认证服务提供者暂停或者终止电子认证服务，未在暂停或者终止服务六十日前向国务院信息产业主管部门报告"])
    (quantityConstraint := some "一万元以上五万元以下")

end CnLaw.Semantics.ElectronicSignature.ServiceFines
