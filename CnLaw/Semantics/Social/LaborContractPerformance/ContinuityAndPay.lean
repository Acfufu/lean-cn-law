import CnLaw.Kernel.Organization
import CnLaw.Semantics.Social.LaborContract.Editions

/-!
# 《中华人民共和国劳动合同法》合同效力、履行与报酬
2012 年修正，修正决定自 2013-07-01 施行。第27至31条、第34条。
先区分部分无效与确认无效，再查双方履行、到期工资、加班和单位承继。
每次核对同一劳动合同下的用人单位和劳动者。主体或材料矛盾未清时，
适用性输入不得填成立。否定仅针对所问条件，不能据此推断免责。
-/
namespace CnLaw.Semantics.Social.LaborContractPerformance.ContinuityAndPay
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Social.LaborContract.Editions

/-- 仅在适用范围已定时报告核查结果。 -/
@[legal_auxiliary "通用三值计算的适用范围检查"]
private def scopedResult (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 第27条只给出保留效力的充分路径。 -/
@[legal_model] def remainder : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 27 "1"
       "劳动合同部分无效，不影响其他部分效力的，其他部分仍然有效。"
     methods := [.literal]
     conclusion := "部分无效且未波及所查其余部分，才由本条确认其继续有效。"
     scopeNote := "未满足条件时不反推其余部分无效。"
     externalFacts := ["适用主体和材料一致性、部分无效、是否影响其余部分效力。"] },
   fun scope partialVoid affected =>
     scopedResult (scope.and (partialVoid.and affected.not)) .established⟩

theorem lcp_remainder_path (s p a : FactStatus) :
    remainder.expected s p a =
      if s = .established ∧ p = .established ∧ a = .negated then .established
      else .undetermined := by
  cases s <;> cases p <;> cases a <;> decide

/-- 本单位参照岗位与已付出劳动的岗位之间的关系。 -/
@[legal_model, legal_non_action] inductive JobRelation where
  | same | similar
  deriving DecidableEq

@[legal_model] def comparators : LegalModel (List JobRelation) :=
  ⟨{ source := laborContractFamily.source .amended2012 28 "1"
       "劳动报酬的数额，参照本单位相同或者相近岗位劳动者的劳动报酬确定。"
     methods := [.literal]
     conclusion := "同岗与近岗均可进入参照范围。"
     scopeNote := "不设先后顺序或固定折算比例。" },
   [.same, .similar]⟩

@[legal_model] def jobTerms : LegalModel.EnumerationMapping comparators :=
  { entries := [("相同", [.same]), ("相近", [.similar])] }

/-- 分别查给付义务的触发条件及本单位是否有符合条件的岗位工资参照。 -/
@[legal_model] def workPay :
    LegalModel (FactStatus → FactStatus → FactStatus → (JobRelation → FactStatus) →
      FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 28 "1"
       "劳动合同被确认无效，劳动者已付出劳动的，用人单位应当向劳动者支付劳动报酬。"
     methods := [.literal, .systematic]
     conclusion := "已确认无效且已劳动即触发支付义务，参照资料影响定额而不影响触发。"
     scopeNote := "第二项只问本条给付已触发时有无参照。不把部分无效直接当作合同被确认无效。"
     supporting := [⟨comparators.reading.source, .relatedProvision, "同条后句规定参照范围。"⟩]
     externalFacts := ["主体及材料一致性、合同被确认无效、已劳动、各类本单位岗位是否有可参照的劳动报酬。"] },
   fun scope confirmed worked evidence =>
     let due := scopedResult scope (confirmed.and worked)
     (due, scopedResult due (comparators.expected.foldr (fun k r => (evidence k).or r) .negated))⟩

theorem lcp_work_pay_trigger (s c w : FactStatus) (e : JobRelation → FactStatus) :
    ((workPay.expected s c w e).1 = .established ↔
      s = .established ∧ c = .established ∧ w = .established) ∧
    ((workPay.expected s c w e).1 = .negated ↔
      s = .established ∧ (c = .negated ∨ w = .negated)) := by
  change (scopedResult s (c.and w) = _ ↔ _) ∧ (scopedResult s (c.and w) = _ ↔ _)
  cases s <;> cases c <;> cases w <;> decide

theorem lcp_reference_available (e : JobRelation → FactStatus) :
    (workPay.expected .established .established .established e).2 =
      if e .same = .established ∨ e .similar = .established then .established
      else if e .same = .negated ∧ e .similar = .negated then .negated else .undetermined := by
  change FactStatus.or (e .same) ((e .similar).or .negated) = _
  cases e .same <;> cases e .similar <;> decide

theorem lcp_reference_inapplicable (s c w : FactStatus) (e : JobRelation → FactStatus)
    (h : ¬ (s = .established ∧ c = .established ∧ w = .established)) :
    (workPay.expected s c w e).2 = .undetermined := by
  exact ite_eq_right (mt (lcp_work_pay_trigger s c w e).1.mp h)

/-- 第29条逐方核查同一组约定，不能用一方全面履行推知另一方履行。 -/
@[legal_model] def performance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 29 "1"
       "用人单位与劳动者应当按照劳动合同的约定，全面履行各自的义务。"
     methods := [.systematic, .literal]
     conclusion := "对第27条保留的部分，分别检查用人单位、劳动者有无遗漏约定义务。"
     scopeNote := "按第27条判断剩余部分效力，未确认有效时不评价履行。"
     supporting := [⟨remainder.reading.source, .relatedProvision, "确定所查约定仍有效的路径。"⟩]
     externalFacts := ["主体及材料一致性、部分无效、是否影响其余部分效力、用人单位有未履行义务、劳动者有未履行义务。"] },
   fun s p a employerOmission workerOmission =>
     let valid := remainder.expected s p a
     (scopedResult valid employerOmission.not, scopedResult valid workerOmission.not)⟩

theorem lcp_separate_performance (s p a x y : FactStatus) :
    performance.expected s p a x y =
      if s = .established ∧ p = .established ∧ a = .negated then (x.not, y.not)
      else (.undetermined, .undetermined) := by
  unfold performance
  dsimp only
  rw [lcp_remainder_path]
  split <;> rfl

example : performance.expected .established .established .negated
    .established .negated = (.negated, .established) := rfl

/-- 第30条第1款。只计至到期时已经支付且可归入该期的金额（分）。 -/
@[legal_model] def timelyFull : LegalModel (FactStatus → Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 30 "1"
       "用人单位应当按照劳动合同约定和国家规定，向劳动者及时足额支付劳动报酬。"
     methods := [.literal]
     conclusion := "截至应付时已付达到应付数即满足及时足额的数额要求，事后补付不计入。"
     scopeNote := "单期正额债务。零应付不作已履行判断，超额部分如何处理另查。"
     externalFacts := ["主体及材料一致性、按约定和国家规定核定的应付额与到期时已付额，均为整数分。"] },
   fun scope due paid =>
     match due, paid with
     | some (n+1), some p => scopedResult scope (.ofBool (decide (n+1 ≤ p)))
     | _, _ => .undetermined⟩

theorem lcp_pay_pending (s : FactStatus) (d p : Option Nat) :
    timelyFull.expected s d p = .undetermined ↔
      s ≠ .established ∨ d = none ∨ d = some 0 ∨ p = none := by
  cases d with
  | none => simp [timelyFull]
  | some n =>
    cases n <;> cases p <;> cases s <;> simp [timelyFull, scopedResult, FactStatus.ofBool] <;>
      split <;> simp

theorem lcp_pay_exact (n p : Nat) :
    timelyFull.expected .established (some (n+1)) (some p) =
      if p < n+1 then .negated else .established := by
  by_cases h : p < n+1
  · simp [timelyFull, scopedResult, h, Nat.not_le.mpr h, FactStatus.ofBool]
  · simp [timelyFull, scopedResult, h, Nat.le_of_not_lt h, FactStatus.ofBool]

theorem lcp_pay_cent_edges (n : Nat) :
    let check := timelyFull.expected .established (some (n+1))
    check (some n) = .negated ∧ check (some (n+1)) = .established ∧
      check (some (n+2)) = .established := by
  dsimp only
  simp only [lcp_pay_exact]
  simp

/-- 第31条禁止的加班压力类型。 -/
@[legal_model, legal_non_action] inductive Pressure where
  | direct | disguised
  deriving DecidableEq

@[legal_model] def pressures : LegalModel (List Pressure) :=
  ⟨{ source := laborContractFamily.source .amended2012 31 "1"
       "不得强迫或者变相强迫劳动者加班。"
     methods := [.literal]
     conclusion := "直接与变相两类强迫均在禁止之列。"
     scopeNote := "只看强迫加班，不推定安排加班就是强迫。" },
   [.direct, .disguised]⟩

@[legal_model] def pressureTerms : LegalModel.EnumerationMapping pressures :=
  { entries := [("强迫", [.direct]), ("变相强迫", [.disguised])] }

/-- 核查劳动定额执行、强迫禁令违反和加班费触发，第三项不以第二项成立为条件。 -/
@[legal_model] def overtime :
    LegalModel (FactStatus → FactStatus → (Pressure → FactStatus) → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 31 "1"
       "用人单位安排加班的，应当按照国家有关规定向劳动者支付加班费。"
     methods := [.literal, .systematic]
     conclusion := "安排加班触发按国家有关规定付费的要求。另查定额合规与是否强迫。"
     scopeNote := "不计算具体加班费，也不裁断补休的效果。"
     supporting := [
       ⟨laborContractFamily.source .amended2012 31 "1" "用人单位应当严格执行劳动定额标准，",
        .relatedProvision, "定额执行义务。"⟩,
       ⟨pressures.reading.source, .relatedProvision, "禁止的强迫类型。"⟩]
     externalFacts := ["主体及材料一致性、严格执行定额、各类强迫加班事实、单位安排加班。"] },
   fun s quota force arranged =>
     (scopedResult s quota,
      scopedResult s (pressures.expected.foldr (fun k r => (force k).or r) .negated),
      scopedResult s arranged)⟩

theorem lcp_overtime_checks (q a : FactStatus) (f : Pressure → FactStatus) :
    overtime.expected .established q f a =
      (q, if f .direct = .established ∨ f .disguised = .established then .established
          else if f .direct = .negated ∧ f .disguised = .negated then .negated else .undetermined, a) := by
  change (q, (f .direct).or ((f .disguised).or .negated), a) = _
  cases f .direct <;> cases f .disguised <;> rfl

theorem lcp_no_pressure_still_pay (q : FactStatus) :
    overtime.expected .established q (fun _ => .negated) .established =
      (q, .negated, .established) := rfl

theorem lcp_overtime_outside (s q a : FactStatus) (f : Pressure → FactStatus)
    (h : s ≠ .established) :
    overtime.expected s q f a = (.undetermined, .undetermined, .undetermined) := by
  cases s <;> first | contradiction | rfl

/-- 第34条列举的组织变化类型。 -/
@[legal_model, legal_non_action] inductive Reorganization where
  | merger | division
  deriving DecidableEq

@[legal_model] def changes : LegalModel (List Reorganization) :=
  ⟨{ source := laborContractFamily.source .amended2012 34 "1"
       "用人单位发生合并或者分立等情况，"
     methods := [.literal]
     conclusion := "列出明示的两类，等字所及其他情形另行核定。"
     scopeNote := "仅列本条明文例示。" },
   [.merger, .division]⟩

@[legal_model] def changeTerms : LegalModel.EnumerationMapping changes :=
  { entries := [("合并", [.merger]), ("分立", [.division])] }

/-- 首项为本条继续有效路径，次项为特定候选单位是否符合承继履行条件。 -/
@[legal_model] def succession :
    LegalModel (FactStatus → (Reorganization → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 34 "1"
       "原劳动合同继续有效，劳动合同由承继其权利和义务的用人单位继续履行。"
     methods := [.literal]
     conclusion := "原合同继续有效不以已查明具体承继单位为条件。候选单位另须承继权利和义务。"
     scopeNote := "否定路径不推断合同失效。未进入本条时不判断候选单位的履行。"
     supporting := [⟨changes.reading.source, .relatedProvision, "引出两项后果的单位变动。"⟩]
     externalFacts := ["主体、原合同存续及材料一致性，各明示情形、其他经确认适用的情形、候选用人单位承继权利和义务。"] },
   fun s event other inherits =>
     let path := scopedResult s (changes.expected.foldr (fun k r => (event k).or r) other)
     (path, scopedResult path inherits)⟩

theorem lcp_continuation_path (f : Reorganization → FactStatus) (o i : FactStatus) :
    (succession.expected .established f o i).1 =
      if f .merger = .established ∨ f .division = .established ∨ o = .established then .established
      else if f .merger = .negated ∧ f .division = .negated ∧ o = .negated then .negated
      else .undetermined := by
  change (f .merger).or ((f .division).or o) = _
  cases f .merger <;> cases f .division <;> cases o <;> decide

theorem lcp_successor_check (s : FactStatus) (f : Reorganization → FactStatus) (o i : FactStatus) :
    (succession.expected s f o i).2 =
      if s = .established ∧ (f .merger = .established ∨ f .division = .established ∨
        o = .established) then i else .undetermined := by
  change scopedResult (scopedResult s ((f .merger).or ((f .division).or o))) i = _
  cases s <;> cases f .merger <;> cases f .division <;> cases o <;> rfl

theorem lcp_succession_outside (s : FactStatus) (f : Reorganization → FactStatus)
    (o i : FactStatus) (h : s ≠ .established) :
    succession.expected s f o i = (.undetermined, .undetermined) := by
  cases s <;> first | contradiction | rfl

example : succession.expected .established
    (fun k => if k = .division then .established else .negated) .undetermined .undetermined =
      (.established, .undetermined) := rfl

-- 分别锁定每份解释的主引和辅引，空列表也须相符。
example :
    let readings := [remainder.reading, workPay.reading, comparators.reading,
      performance.reading, timelyFull.reading, pressures.reading, overtime.reading,
      changes.reading, succession.reading]
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    readings.map (fun r => (loc r.source, r.supporting.map (fun x => loc x.source))) =
      [((27,"1"), []), ((28,"1"), [(28,"1")]), ((28,"1"), []),
       ((29,"1"), [(27,"1")]), ((30,"1"), []), ((31,"1"), []),
       ((31,"1"), [(31,"1"), (31,"1")]), ((34,"1"), []), ((34,"1"), [(34,"1")])] := rfl

end CnLaw.Semantics.Social.LaborContractPerformance.ContinuityAndPay
