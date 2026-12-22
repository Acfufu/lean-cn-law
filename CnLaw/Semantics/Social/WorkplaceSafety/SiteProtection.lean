import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国安全生产法》现场防护与共同作业
2021-09-01 施行的修正文本，2026-11-06 修改决定未改动下列引文。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

第36条第4款、第42条第2款首句、第44条第1款告知部分、第45、47、48条。
每次核对同一现场、对象及时点。证据不足或相互冲突的单项事实填未定。
主体或对象未确认适用时不判履行，不推断责任。各项事实均按本条要求核实。
-/

namespace CnLaw.Semantics.WorkplaceSafety.SiteProtection
open CnLaw CnLaw.Organization

/-- 先查义务是否触发，再查该义务是否有缺项。 -/
@[legal_model] def gasAlarm :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 36 "4"
        "餐饮等行业的生产经营单位使用燃气的，应当安装可燃气体报警装置，并保障其正常使用。"
     methods := [.literal]
     conclusion := "行业在范围内且使用燃气时，安装与保障正常使用缺一不可。"
     scopeNote := "不将餐饮等行业限于餐饮。未安装却称已保障该装置正常使用时，履行情况待核。"
     externalFacts := ["生产经营单位身份、行业范围、燃气使用、装置安装及正常使用保障。"] },
   fun unit sector gas installed assured =>
     let duty := if unit = .established then sector.and gas else .undetermined
     (duty, if unit ≠ .established ∨ (installed = .negated ∧ assured = .established)
       then .undetermined else duty.and (installed.and assured).not)⟩

theorem gas_alarm_trigger (u s g i a : FactStatus) :
    (gasAlarm.expected u s g i a).1 =
      if u ≠ .established then .undetermined
      else if s = .negated ∨ g = .negated then .negated
      else if s = .established ∧ g = .established then .established else .undetermined := by
  cases u <;> cases s <;> cases g <;> rfl

theorem gas_alarm_shortfall (i a : FactStatus) :
    (gasAlarm.expected .established .established .established i a).2 =
      if i = .negated ∧ a = .established then .undetermined
      else if i = .negated ∨ a = .negated then .established
      else if i = .established ∧ a = .established then .negated else .undetermined := by
  cases i <;> cases a <;> rfl

theorem gas_alarm_pending_trigger (s g i a : FactStatus)
    (h : s.and g ≠ .established) :
    (gasAlarm.expected .established s g i a).2 =
      if i = .negated ∧ a = .established then .undetermined
      else if s = .negated ∨ g = .negated ∨ (i = .established ∧ a = .established)
        then .negated else .undetermined := by
  cases s <;> cases g <;> cases i <;> cases a <;> first | rfl | exact False.elim (h rfl)

theorem gas_alarm_outside (u s g i a : FactStatus) (h : u ≠ .established) :
    gasAlarm.expected u s g i a = (.undetermined, .undetermined) := by
  simp [gasAlarm, h]

@[legal_model] def escapeRoute :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 42 "2"
        "生产经营场所和员工宿舍应当设有符合紧急疏散要求、标志明显、保持畅通的出口、疏散通道。"
     methods := [.literal]
     conclusion := "对每一应设的出口或疏散通道，同时核对紧急疏散要求、标志和畅通。"
     scopeNote := "逐处查验，不判占用等禁止行为。缺设时未满足设置要求。"
     externalFacts := ["场所属生产经营场所或员工宿舍且对象在应设范围内、设有符合紧急疏散要求的对象、标志明显、保持畅通。"] },
   fun scope suitable marked clear =>
     if scope = .established then (suitable.and marked).and clear
     else .undetermined⟩

theorem escape_route_requirements (u s m c : FactStatus) :
    escapeRoute.expected u s m c =
      if u ≠ .established then .undetermined
      else if s = .negated ∨ m = .negated ∨ c = .negated then .negated
      else if s = .established ∧ m = .established ∧ c = .established then .established
      else .undetermined := by
  cases u <;> cases s <;> cases m <;> cases c <;> rfl

@[legal_model] def workerNotice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 44 "1"
        "并向从业人员如实告知作业场所和工作岗位存在的危险因素、防范措施以及事故应急措施。"
     methods := [.literal]
     conclusion := "对场所和岗位的三类信息须全部如实告知。"
     scopeNote := "仅查告知，不以一般培训替代，不判教育督促是否完成。"
     externalFacts := ["生产经营单位与从业人员关系、危险因素、防范措施和事故应急措施各自是否已如实告知。"] },
   fun scope hazards prevention emergency =>
     if scope = .established then (hazards.and prevention).and emergency
     else .undetermined⟩

theorem worker_notice_contents (u h p e : FactStatus) :
    workerNotice.expected u h p e =
      if u ≠ .established then .undetermined
      else if h = .negated ∨ p = .negated ∨ e = .negated then .negated
      else if h = .established ∧ p = .established ∧ e = .established then .established
      else .undetermined := by
  cases u <;> cases h <;> cases p <;> cases e <;> rfl

@[legal_model] def personalProtection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 45 "1"
        "生产经营单位必须为从业人员提供符合国家标准或者行业标准的劳动防护用品，并监督、教育从业人员按照使用规则佩戴、使用。"
     methods := [.literal]
     conclusion := "提供达标用品、监督和教育按规则佩戴使用均须落实。"
     scopeNote := "达标提供按实际适用标准整体核实，不由单位任选标准。不判从业人员实际行为。"
     externalFacts := ["生产经营单位与从业人员关系、已提供符合国家标准或者行业标准的用品、按使用规则监督及教育。"] },
   fun scope supplied supervised educated =>
     if scope = .established then (supplied.and supervised).and educated
     else .undetermined⟩

theorem protective_equipment_checks (u p s e : FactStatus) :
    personalProtection.expected u p s e =
      if u ≠ .established then .undetermined
      else if p = .negated ∨ s = .negated ∨ e = .negated then .negated
      else if p = .established ∧ s = .established ∧ e = .established then .established
      else .undetermined := by
  cases u <;> cases p <;> cases s <;> cases e <;> rfl

@[legal_model] def safetyBudget :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 47 "1"
        "生产经营单位应当安排用于配备劳动防护用品、进行安全生产培训的经费。"
     methods := [.literal]
     conclusion := "两项用途均须有经费安排。"
     scopeNote := "不要求分立账户，不判断金额或实际支出。"
     externalFacts := ["生产经营单位身份、配备劳动防护用品与安全生产培训各自的经费安排。"] },
   fun scope equipment training =>
     if scope = .established then equipment.and training
     else .undetermined⟩

theorem safety_budget_purposes (u e t : FactStatus) :
    safetyBudget.expected u e t =
      if u ≠ .established then .undetermined
      else if e = .negated ∨ t = .negated then .negated
      else if e = .established ∧ t = .established then .established
      else .undetermined := by
  cases u <;> cases e <;> cases t <;> rfl

/-- 即使两项经费均已安排，未提供达标用品仍不能满足第45条。 -/
theorem funded_but_unsupplied (s e : FactStatus) :
    safetyBudget.expected .established .established .established = .established ∧
    personalProtection.expected .established .negated s e = .negated := by
  cases s <;> cases e <;> decide

/-- 仅计同一作业区域内进行生产经营活动的不同生产经营单位。 -/
@[legal_model] def sharedAreaCount : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 48 "1"
        "两个以上生产经营单位在同一作业区域内进行生产经营活动，可能危及对方生产安全的，应当签订安全生产管理协议，明确各自的安全生产管理职责和应当采取的安全措施，并指定专职安全生产管理人员进行安全检查与协调。"
     methods := [.literal]
     conclusion := "两个以上包含两个。"
     scopeNote := "只查数量，不据此认定有危险或已履行义务。"
     externalFacts := ["同区作业单位数，未核清填空。"] },
   fun count => match count with
     | none => .undetermined
     | some n => if 2 ≤ n then .established else .negated⟩

/-- 第一项是义务触发，第二项是已触发且存在履行缺项。 -/
@[legal_model] def jointWork :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := sharedAreaCount.reading.source
     methods := [.literal]
     conclusion := "同区作业达到单位数门槛且可能危及对方时，协议与指定专职人员均为必需。"
     scopeNote := "主体不符或不足两个单位却肯定同区相互危险时，两项待核。仅核本条，不判处罚。"
     externalFacts := ["被核单位属于该作业群体、同区单位数、可能危及对方生产安全。",
       "已签订明确各自安全生产管理职责和应采取安全措施的安全生产管理协议。",
       "已指定专职安全生产管理人员进行安全检查与协调。"] },
   fun member count risk agreement designated =>
     let size := sharedAreaCount.expected count
     if member ≠ .established ∨ count = some 0 ∨ (size = .negated ∧ risk = .established)
     then (.undetermined, .undetermined)
     else
       let duty := size.and risk
       (duty, duty.and (agreement.and designated).not)⟩

theorem shared_area_minimum (n : Nat) :
    sharedAreaCount.expected (some n) =
      if n < 2 then .negated else .established := by
  by_cases h : 2 ≤ n
  · simp [sharedAreaCount, h, Nat.not_lt.mpr h]
  · simp [sharedAreaCount, h, Nat.lt_of_not_ge h]

theorem joint_work_threshold (a d : FactStatus) :
    jointWork.expected .established (some 1) .negated a d = (.negated, .negated) ∧
    jointWork.expected .established (some 2) .established a d =
      (.established, (a.and d).not) ∧
    jointWork.expected .established (some 3) .established a d =
      (.established, (a.and d).not) := by
  cases a <;> cases d <;> decide

theorem joint_work_unverified_count (r a d : FactStatus) :
    sharedAreaCount.expected none = .undetermined ∧
    jointWork.expected .established none r a d =
      (if r = .negated then .negated else .undetermined,
       if r = .negated ∨ (a = .established ∧ d = .established)
       then .negated else .undetermined) := by
  cases r <;> cases a <;> cases d <;> decide

theorem joint_work_single_unit (a d r : FactStatus) (h : r ≠ .established) :
    jointWork.expected .established (some 1) r a d = (.negated, .negated) := by
  cases r <;> first | rfl | exact False.elim (h rfl)

theorem joint_work_conflict (a d r : FactStatus) :
    jointWork.expected .established (some 0) r a d = (.undetermined, .undetermined) ∧
    jointWork.expected .established (some 1) .established a d =
      (.undetermined, .undetermined) := by
  constructor <;> rfl

theorem joint_work_nonmember (u r a d : FactStatus) (n : Option Nat) (h : u ≠ .established) :
    jointWork.expected u n r a d = (.undetermined, .undetermined) := by
  simp [jointWork, h]

theorem joint_work_obligations (n : Nat) (h : 2 ≤ n) (r a d : FactStatus) :
    jointWork.expected .established (some n) r a d =
      (r, if r = .negated ∨ (a = .established ∧ d = .established) then .negated
          else if r = .established ∧ (a = .negated ∨ d = .negated) then .established
          else .undetermined) := by
  have hn : n ≠ 0 := by omega
  simp only [jointWork, sharedAreaCount, ite_eq_left h, Option.some.injEq, hn]
  cases r <;> cases a <;> cases d <;> rfl

example : jointWork.expected .established (some 2) .established .established .negated =
    (.established, .established) := by rfl

example : gasAlarm.expected .established .established .established .established .undetermined =
    (.established, .undetermined) := by rfl

-- 按正文顺序锁定每个模型的主引及全部辅引位置。
example :
    [gasAlarm.reading, escapeRoute.reading, workerNotice.reading,
     personalProtection.reading, safetyBudget.reading, sharedAreaCount.reading,
     jointWork.reading].map (fun r =>
       (r.source :: r.supporting.map (·.source)).map
         (fun s => (s.provision.article, s.provision.paragraph))) =
    [[(36, "4")], [(42, "2")], [(44, "1")], [(45, "1")], [(47, "1")],
     [(48, "1")], [(48, "1")]] := by rfl

end CnLaw.Semantics.WorkplaceSafety.SiteProtection
