import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国医疗保障法》法律责任专题（第43、45至53条）
2026-08-28 第十四届全国人民代表大会常务委员会第二十四次会议通过（中华人民共和国主席令第八十号），2027-01-01 施行。

主建第46、47、48、49、51、52条；第45、50条按外部裁量谓词登记，不设数值门槛；第43、53条为辅助引文。
金额单位为分，期限单位为月；只计算原文法定区间与后果分支，不处理数行为并罚、减免与具体裁量。
-/

namespace CnLaw.Semantics.Social.MedicalInsurance.Liability
open CnLaw CnLaw.Organization

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def anyStatus : List FactStatus → FactStatus
  | [] => .negated
  | x :: xs => x.or (anyStatus xs)

@[legal_auxiliary "强 Kleene 析取的真值等价"]
private theorem or_established (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取列表聚合的等价刻画"]
private theorem anyStatus_established (xs : List FactStatus) :
    anyStatus xs = .established ↔ ∃ x ∈ xs, x = .established := by
  induction xs with
  | nil => simp [anyStatus]
  | cons x xs ih =>
    rw [anyStatus, or_established, ih]
    constructor
    · rintro (hx | ⟨y, hy, hyh⟩)
      · exact ⟨x, by simp, hx⟩
      · exact ⟨y, by simp [hy], hyh⟩
    · rintro ⟨y, hy, hyh⟩
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact Or.inl hyh
      · exact Or.inr ⟨y, hmem, hyh⟩

@[legal_auxiliary "强 Kleene 析取的否定等价"]
private theorem or_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强 Kleene 析取的待核等价"]
private theorem or_undetermined_iff (a b : FactStatus) :
    a.or b = .undetermined ↔
      a ≠ .established ∧ b ≠ .established ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取列表聚合的否定刻画"]
private theorem anyStatus_negated_iff (xs : List FactStatus) :
    anyStatus xs = .negated ↔ ∀ x ∈ xs, x = .negated := by
  induction xs with
  | nil => simp [anyStatus]
  | cons x xs ih =>
    rw [anyStatus, or_negated_iff, ih]
    constructor
    · rintro ⟨hx, hrest⟩ y hy
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact hx
      · exact hrest y hmem
    · intro h
      exact ⟨h x (by simp), fun y hy => h y (by simp [hy])⟩

@[legal_auxiliary "三值析取列表聚合的待核刻画"]
private theorem anyStatus_undetermined_iff (xs : List FactStatus) :
    anyStatus xs = .undetermined ↔
      (∀ x ∈ xs, x ≠ .established) ∧ ∃ x ∈ xs, x = .undetermined := by
  induction xs with
  | nil => simp [anyStatus]
  | cons x xs ih =>
    have hne : anyStatus xs ≠ .established ↔ ∀ y ∈ xs, y ≠ .established := by
      rw [ne_eq, anyStatus_established]
      constructor
      · intro h y hy hyest
        exact h ⟨y, hy, hyest⟩
      · rintro h ⟨y, hy, hyest⟩
        exact h y hy hyest
    rw [anyStatus, or_undetermined_iff, ih, hne]
    constructor
    · rintro ⟨hx, hrest, hxUnd | ⟨_, ⟨y, hy, hyUnd⟩⟩⟩
      · refine ⟨?_, ⟨x, by simp, hxUnd⟩⟩
        intro z hz
        rcases List.mem_cons.mp hz with rfl | hmem
        · exact hx
        · exact hrest z hmem
      · refine ⟨?_, ⟨y, by simp [hy], hyUnd⟩⟩
        intro z hz
        rcases List.mem_cons.mp hz with rfl | hmem
        · exact hx
        · exact hrest z hmem
    · rintro ⟨hAll, ⟨y, hy, hyUnd⟩⟩
      have hx : x ≠ .established := hAll x (by simp)
      have hrest : ∀ z ∈ xs, z ≠ .established := fun z hz => hAll z (by simp [hz])
      refine ⟨hx, hrest, ?_⟩
      rcases List.mem_cons.mp hy with rfl | hmem
      · exact Or.inl hyUnd
      · exact Or.inr ⟨hrest, ⟨y, hmem, hyUnd⟩⟩

/-! ## 第43条、第45条、第53条：辅助与外部引文 -/

@[legal_source] def art43 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 43, "0"⟩
  quotation := "医疗保障行政部门、税务机关、医疗保障经办机构、定点医药机构等单位及其工作人员对从事医疗保障相关工作中知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息，依法负有保密义务。"

@[legal_source] def art45 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 45, "0"⟩
  quotation := "国家工作人员在医疗保障工作中滥用职权、玩忽职守、徇私舞弊的，依法给予处分。"

@[legal_source] def art53 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 53, "0"⟩
  quotation := "违反本法规定，给有关单位或者个人造成损害的，依法承担民事责任。\n违反本法规定，构成违反治安管理行为的，依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。"

/-- 第45条的构成依赖行为性质与处分种类评价，这里只登记外部谓词，不作数值化。 -/
@[legal_model] def officialMisconduct45 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art45
     methods := [.literal]
     conclusion := "国家工作人员在医疗保障工作中滥用职权、玩忽职守、徇私舞弊的，依法给予处分。"
     scopeNote := "是否属于上述行为以及处分种类由有权机关依法认定，本模型只登记外部判断。"
     externalFacts := ["国家工作人员身份", "滥用职权、玩忽职守、徇私舞弊的认定", "依法处分"] },
   fun accepted => accepted⟩

/-! ## 第46条：医疗保障经办机构及其工作人员的违法情形 -/

@[legal_source] def art46 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 46, "0"⟩
  quotation := "医疗保障经办机构及其工作人员有下列情形之一的，由医疗保障行政部门责令改正；给医疗保障基金造成损失的，依法承担赔偿责任；对负有责任的领导人员和直接责任人员依法给予处分：\n（一）未按照规定和医疗保障服务协议约定结算并拨付应当由医疗保障基金支付的费用；\n（二）克扣或者拒不按时支付医疗保障待遇；\n（三）丢失或者篡改缴费记录、享受医疗保障待遇记录等医疗保障数据、个人权益记录；\n（四）未建立并执行医疗保障经办内部控制制度；\n（五）未定期向社会公布基本医疗保险参保情况或者医疗保障基金收入、支出、结余等情况；\n（六）其他违反医疗保障法律、法规的情形。"

@[legal_model, legal_non_action] inductive AgencyViolation46 where
  | settlement
  | withhold
  | records
  | internalControl
  | publication
  | other
  deriving DecidableEq, Repr

@[legal_model] def violations46 : LegalModel (List AgencyViolation46) :=
  ⟨{ source := art46
     methods := [.literal]
     conclusion := "第46条列举六类经办机构及其工作人员的违法情形，各项独立成立。"
     scopeNote := "只作情形归类，不代替各项事实认定；第六项为兜底。" },
   [.settlement, .withhold, .records, .internalControl, .publication, .other]⟩

@[legal_model] def violationMapping46 : LegalModel.EnumerationMapping violations46 where
  entries := [("未按照规定和医疗保障服务协议约定结算并拨付", [.settlement]),
    ("克扣或者拒不按时支付医疗保障待遇", [.withhold]),
    ("丢失或者篡改缴费记录", [.records]),
    ("未建立并执行医疗保障经办内部控制制度", [.internalControl]),
    ("未定期向社会公布基本医疗保险参保情况", [.publication]),
    ("其他违反医疗保障法律、法规的情形", [.other])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def listed46 : List AgencyViolation46 :=
  [.settlement, .withhold, .records, .internalControl, .publication, .other]

@[legal_model] def trigger46 : LegalModel ((AgencyViolation46 → FactStatus) → FactStatus) :=
  ⟨{ source := art46
     methods := [.literal]
     conclusion := "任一列举情形核实成立，经办机构及其工作人员即进入第46条责任。"
     scopeNote := "否定只排除六项所列情形；事实未定不作否定。"
     externalFacts := ["各项情形是否由同一经办机构及其工作人员实施且已核实"] },
   fun f => anyStatus (listed46.map f)⟩

theorem trigger46_iff (f : AgencyViolation46 → FactStatus) :
    trigger46.expected f = .established ↔
      ∃ v, v ∈ listed46 ∧ f v = .established := by
  simp only [trigger46]
  rw [anyStatus_established]
  constructor
  · rintro ⟨x, hx, hxest⟩
    obtain ⟨v, hv, hfeq⟩ := List.mem_map.mp hx
    exact ⟨v, hv, by rw [hfeq, hxest]⟩
  · rintro ⟨v, hv, hf⟩
    exact ⟨f v, List.mem_map.mpr ⟨v, hv, rfl⟩, hf⟩

theorem trigger46_negated_iff (f : AgencyViolation46 → FactStatus) :
    trigger46.expected f = .negated ↔
      ∀ v, v ∈ listed46 → f v = .negated := by
  simp only [trigger46, anyStatus_negated_iff, List.mem_map]
  constructor
  · intro h v hv
    exact h (f v) ⟨v, hv, rfl⟩
  · rintro h _ ⟨v, hv, rfl⟩
    exact h v hv

theorem trigger46_undetermined_iff (f : AgencyViolation46 → FactStatus) :
    trigger46.expected f = .undetermined ↔
      (∀ v, v ∈ listed46 → f v ≠ .established) ∧
      ∃ v, v ∈ listed46 ∧ f v = .undetermined := by
  simp only [trigger46, anyStatus_undetermined_iff, List.mem_map]
  constructor
  · rintro ⟨hAll, ⟨_, ⟨v, hv, rfl⟩, hvUnd⟩⟩
    exact ⟨fun w hw => hAll (f w) ⟨w, hw, rfl⟩, ⟨v, hv, hvUnd⟩⟩
  · rintro ⟨hAll, ⟨v, hv, hvUnd⟩⟩
    exact ⟨fun _ ⟨w, hw, hwEq⟩ => hwEq ▸ hAll w hw, ⟨f v, ⟨v, hv, rfl⟩, hvUnd⟩⟩

@[legal_model] structure AgencyOutcome46 where
  orderCorrection : Bool
  compensation : Nat
  sanctionReferral : Bool
  deriving DecidableEq, Repr

@[legal_model] def consequence46 : LegalModel (FactStatus → Nat → Option AgencyOutcome46) :=
  ⟨{ source := art46
     methods := [.literal]
     conclusion := "触发第46条的，责令改正；给基金造成损失的，赔偿损失；对负有责任的领导人员和直接责任人员依法给予处分。"
     scopeNote := "责令改正为必然后果；赔偿以基金损失已核定且成立为限；处分由有权机关依法作出，本模型只登记应予处分。"
     assumptions := ["金额以分计；赔偿金额等于已核定的基金损失。"]
     externalFacts := ["医疗保障基金损失金额（分）", "负有责任的领导人员和直接责任人员身份"] },
   fun status loss =>
     if status = .established then some ⟨true, loss, true⟩ else none⟩

theorem consequence46_none_iff (s : FactStatus) (loss : Nat) :
    consequence46.expected s loss = none ↔ s ≠ .established := by
  by_cases h : s = .established <;> simp [consequence46, h]

theorem consequence46_applies (loss : Nat) :
    consequence46.expected .established loss = some ⟨true, loss, true⟩ := by
  simp [consequence46]

/-! ## 第47条：内控缺失与拒绝、阻碍检查 -/

@[legal_source] def art47 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 47, "0"⟩
  quotation := "定点医药机构未建立并执行医疗保障基金使用内部控制制度的，被检查单位和个人拒绝、阻碍检查或者谎报、瞒报的，由医疗保障行政部门责令改正，并可以约谈有关负责人；拒不改正的，处一万元以上五万元以下的罚款。"

@[legal_model, legal_non_action] inductive InspectionViolation47 where
  | noInternalControl
  | refuse
  | obstruct
  | falseReport
  | conceal
  deriving DecidableEq, Repr

@[legal_model] def violations47 : LegalModel (List InspectionViolation47) :=
  ⟨{ source := art47
     methods := [.literal]
     conclusion := "第47条包含内控缺失与拒绝、阻碍、谎报、瞒报等五类触发情形。"
     scopeNote := "拒绝与阻碍检查分列；被检查主体包括单位和个人。" },
   [.noInternalControl, .refuse, .obstruct, .falseReport, .conceal]⟩

@[legal_model] def violationMapping47 : LegalModel.EnumerationMapping violations47 where
  entries := [("未建立并执行医疗保障基金使用内部控制制度", [.noInternalControl]),
    ("拒绝", [.refuse]), ("阻碍检查", [.obstruct]),
    ("谎报", [.falseReport]), ("瞒报", [.conceal])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def listed47 : List InspectionViolation47 :=
  [.noInternalControl, .refuse, .obstruct, .falseReport, .conceal]

@[legal_model] def trigger47 : LegalModel ((InspectionViolation47 → FactStatus) → FactStatus) :=
  ⟨{ source := art47
     methods := [.literal]
     conclusion := "任一列举情形核实成立即可触发第47条。"
     scopeNote := "主体为定点医药机构，或被检查单位和个人。"
     externalFacts := ["内控未建立或未执行", "拒绝、阻碍检查或谎报、瞒报的事实"] },
   fun f => anyStatus (listed47.map f)⟩

theorem trigger47_iff (f : InspectionViolation47 → FactStatus) :
    trigger47.expected f = .established ↔
      ∃ v, v ∈ listed47 ∧ f v = .established := by
  simp only [trigger47]
  rw [anyStatus_established]
  constructor
  · rintro ⟨x, hx, hxest⟩
    obtain ⟨v, hv, hfeq⟩ := List.mem_map.mp hx
    exact ⟨v, hv, by rw [hfeq, hxest]⟩
  · rintro ⟨v, hv, hf⟩
    exact ⟨f v, List.mem_map.mpr ⟨v, hv, rfl⟩, hf⟩

@[legal_model] structure Remedy47 where
  orderCorrection : Bool
  interviewPermitted : Bool
  deriving DecidableEq, Repr

@[legal_model] def remedy47 : LegalModel (FactStatus → Option Remedy47) :=
  ⟨{ source := art47
     methods := [.literal]
     conclusion := "触发第47条的，责令改正，并可以约谈有关负责人。"
     scopeNote := "约谈为授权性措施，是否约谈由行政机关裁量；责令改正为必然后果。"
     assumptions := ["约谈对象为有关负责人。"]
     externalFacts := ["责令改正的作出与约谈的裁量"] },
   fun status => if status = .established then some ⟨true, true⟩ else none⟩

theorem remedy47_applies :
    remedy47.expected .established = some ⟨true, true⟩ ∧
    remedy47.expected .negated = none ∧
    remedy47.expected .undetermined = none := by decide

@[legal_model] def fine47 : LegalModel (FactStatus → FactStatus → Option (Nat × Nat)) :=
  ⟨{ source := art47
     methods := [.literal]
     conclusion := "触发第47条且拒不改正的，处一万元以上五万元以下罚款。"
     scopeNote := "拒不改正以先有责令改正而拒不履行为前提；罚款区间含端点；金额以分计，一万元为 1000000 分，五万元为 5000000 分。"
     assumptions := ["罚款以分计；仅计算法定区间，不决定具体金额。"]
     externalFacts := ["触发情形成立", "拒不改正的事实"] },
   fun triggered refusesToCorrect =>
     if triggered = .established ∧ refusesToCorrect = .established then some (1000000, 5000000) else none⟩

theorem fine47_iff (t r : FactStatus) :
    fine47.expected t r = some (1000000, 5000000) ↔
      t = .established ∧ r = .established := by
  by_cases h : t = .established ∧ r = .established <;> simp [fine47, h]

theorem fine47_none_iff (t r : FactStatus) :
    fine47.expected t r = none ↔ ¬(t = .established ∧ r = .established) := by
  by_cases h : t = .established ∧ r = .established <;> simp [fine47, h]

theorem fine47_bounds :
    fine47.expected .established .established = some (1000000, 5000000) ∧
    fine47.expected .established .negated = none ∧
    fine47.expected .negated .established = none := by decide

/-- 第47条罚款区间以分计：跨整元样例仍为 1000000 至 5000000 分，与 1 万元至 5 万元一致。 -/
theorem fine47_fen_interval :
    (fine47.expected .established .established).map (fun p => p.1 / 100) = some 10000 ∧
    (fine47.expected .established .established).map (fun p => p.2 / 100) = some 50000 := by
  decide

/-! ## 第48条：违法使用医疗保障基金 -/

@[legal_source] def art48 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 48, "0"⟩
  quotation := "定点医药机构违法使用医疗保障基金的，由医疗保障行政部门责令改正，并可以约谈有关负责人；造成医疗保障基金损失的，责令退回，处造成损失金额一倍以上二倍以下的罚款；拒不改正或者造成严重后果的，责令其暂停相关责任部门或者人员六个月以上一年以下涉及医疗保障基金使用的医药服务。\n个人违法使用医疗保障基金的，由医疗保障行政部门责令改正；造成医疗保障基金损失的，责令退回；属于参保人员的，还应当采取暂停其医药费用联网结算三个月至十二个月的管理约束措施。"

@[legal_model, legal_non_action] inductive FundUser48 where
  | designatedAgency
  | individual
  deriving DecidableEq, Repr

@[legal_model] def users48 : LegalModel (List FundUser48) :=
  ⟨{ source := art48
     methods := [.literal]
     conclusion := "第48条区分定点医药机构与个人两类违法使用基金主体。"
     scopeNote := "参保人员身份是个人违法使用情形下的进一步约束条件。" },
   [.designatedAgency, .individual]⟩

@[legal_model] def userMapping48 : LegalModel.EnumerationMapping users48 where
  entries := [("定点医药机构", [.designatedAgency]), ("个人", [.individual])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] structure FundUseOutcome48 where
  returnAmount : Nat
  fine : Option (Nat × Nat)
  serviceSuspensionMonths : Option (Nat × Nat)
  settlementSuspensionMonths : Option (Nat × Nat)
  deriving DecidableEq, Repr

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def lossReturned (loss : FactStatus) (n : Nat) : Nat :=
  if loss = .established then n else 0

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def lossFine (loss : FactStatus) (n : Nat) : Option (Nat × Nat) :=
  if loss = .established then some (n, 2 * n) else none

@[legal_model] def fundUse48 : LegalModel
    (FundUser48 → FactStatus → FactStatus → FactStatus → FactStatus → Nat →
      Option FundUseOutcome48) :=
  ⟨{ source := art48
     methods := [.literal]
     conclusion := "定点医药机构违法使用基金：责令改正并可约谈；损失成立则退回并按损失一倍至二倍罚款；拒不改正或严重后果的暂停相关责任部门或人员涉基金医药服务六个月至十二个月。个人违法使用：责令改正，损失成立则退回；属于参保人员的暂停联网结算三个月至十二个月。"
     scopeNote := "罚款以已核定的损失金额为基数；暂停期限含端点；是否约谈与严重后果认定留待裁量。"
     assumptions := ["金额以分计，期限以月计；罚款区间按损失金额的一倍至二倍计算。"]
     externalFacts := ["违法使用基金的事实", "基金损失及金额", "拒不改正或者严重后果的认定", "参保人员身份"] },
   fun user illegal loss refusesOrSerious insured n =>
     if illegal = .established then
       match user with
       | .designatedAgency =>
         some ⟨lossReturned loss n, lossFine loss n,
           (if refusesOrSerious = .established then some (6, 12) else none), none⟩
       | .individual =>
         some ⟨lossReturned loss n, none, none,
           (if insured = .established then some (3, 12) else none)⟩
     else none⟩

theorem fundUse48_none_iff (u : FundUser48) (i l r s : FactStatus) (n : Nat) :
    fundUse48.expected u i l r s n = none ↔ i ≠ .established := by
  cases u <;> by_cases h : i = .established <;> simp [fundUse48, h]

theorem fundUse48_agency (l r s : FactStatus) (n : Nat) :
    fundUse48.expected .designatedAgency .established l r s n =
      some ⟨(if l = .established then n else 0),
            (if l = .established then some (n, 2 * n) else none),
            (if r = .established then some (6, 12) else none), none⟩ := by
  simp [fundUse48, lossReturned, lossFine]

theorem fundUse48_individual (l r s : FactStatus) (n : Nat) :
    fundUse48.expected .individual .established l r s n =
      some ⟨(if l = .established then n else 0), none, none,
            (if s = .established then some (3, 12) else none)⟩ := by
  simp [fundUse48, lossReturned, lossFine]

theorem fundUse48_bounds :
    fundUse48.expected .designatedAgency .established .established .established .negated 100 =
      some ⟨100, some (100, 200), some (6, 12), none⟩ ∧
    fundUse48.expected .individual .established .established .negated .established 100 =
      some ⟨100, none, none, some (3, 12)⟩ := by decide

/-- 第48条以分计：损失 1 分时退回 1 分、罚款区间 1 至 2 分；
损失 100001 分（跨整元）时退回 100001 分、罚款区间 100001 至 200002 分。 -/
theorem fundUse48_fen_samples :
    (fundUse48.expected .designatedAgency .established .established .negated .negated 1).map
      (fun o => (o.returnAmount, o.fine)) = some (1, some (1, 2)) ∧
    (fundUse48.expected .designatedAgency .established .established .negated .negated 100001).map
      (fun o => (o.returnAmount, o.fine)) = some (100001, some (100001, 200002)) := by
  decide

/-! ## 第49条：骗取医疗保障基金支出 -/

@[legal_source] def art49 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 49, "0"⟩
  quotation := "以欺诈、伪造证明材料或者其他手段骗取医疗保障基金支出的，由医疗保障行政部门责令退回，处骗取金额二倍以上五倍以下的罚款；属于医疗保障经办机构的，还应当对其负有责任的领导人员和直接责任人员依法给予处分；属于定点医药机构的，还应当责令其暂停相关责任部门或者人员六个月以上一年以下涉及医疗保障基金使用的医药服务，直至由医疗保障经办机构解除医疗保障服务协议；属于参保人员的，还应当采取暂停其医药费用联网结算三个月至十二个月、限制其接受服务的定点医药机构范围等管理约束措施。\n实施前款规定的违法行为，负有责任的人员为医师的，还应当依照《中华人民共和国医师法》的规定予以处罚。"

@[legal_model, legal_non_action] inductive FraudActor49 where
  | handlingAgency
  | designatedAgency
  | insuredPerson
  deriving DecidableEq, Repr

@[legal_model] def fraudActors49 : LegalModel (List FraudActor49) :=
  ⟨{ source := art49
     methods := [.literal]
     conclusion := "第49条列举医疗保障经办机构、定点医药机构、参保人员三类主体，分别在一般后果之外叠加不同后果。"
     scopeNote := "三类身份互斥，是附加后果的适用条件，不是一般后果的主体穷举；不属于三类的行为人仍适用一般后果，医师身份则是第二款的处罚转致。" },
   [.handlingAgency, .designatedAgency, .insuredPerson]⟩

@[legal_model] def fraudActorMapping49 : LegalModel.EnumerationMapping fraudActors49 where
  entries := [("医疗保障经办机构", [.handlingAgency]), ("定点医药机构", [.designatedAgency]),
    ("参保人员", [.insuredPerson])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] structure FraudOutcome49 where
  returnAmount : Nat
  fineLow : Nat
  fineHigh : Nat
  leaderStaffSanction : Bool
  serviceSuspensionMonths : Option (Nat × Nat)
  mayTerminateAgreement : Bool
  settlementSuspensionMonths : Option (Nat × Nat)
  restrictDesignatedRange : Bool
  physicianReferral : Bool
  deriving DecidableEq, Repr

@[legal_model] def fraud49 : LegalModel
    (Option FraudActor49 → FactStatus → Nat → Bool → Option FraudOutcome49) :=
  ⟨{ source := art49
     methods := [.literal]
     conclusion := "骗取基金支出成立时，对行为人均责令退回并按骗取金额二倍至五倍罚款；属于医疗保障经办机构的，另生领导人员与直接责任人员处分；属于定点医药机构的，另生六个月至十二个月暂停涉基金医药服务并可解除服务协议；属于参保人员的，另生三个月至十二个月暂停联网结算并限制定点机构范围；责任人员为医师的，另转致医师法处罚。"
     scopeNote := "退还与罚款是一般后果，不以任何附加身份为前提；Option.none 表示不属于经办机构、定点医药机构、参保人员三类附加身份，仅发生一般后果及已输入的医师转致；Option.some 才叠加对应身份的后果。罚款以已核定的骗取金额为基数，区间含端点；暂停期限含端点；是否解除协议属经办机构裁量。"
     assumptions := ["金额以分计，期限以月计；骗取行为以有权机关认定为前提；无附加身份的行为人除骗取事实外不因身份而停结算或受处分。"]
     externalFacts := ["欺诈、伪造证明材料或者其他手段骗取基金支出的认定", "骗取金额", "主体身份", "负有责任的人员是否为医师"] },
   fun actor fraudEstablished amount physician =>
     if fraudEstablished = .established then
       match actor with
       | none =>
         some ⟨amount, 2 * amount, 5 * amount, false, none, false, none, false, physician⟩
       | some .handlingAgency =>
         some ⟨amount, 2 * amount, 5 * amount, true, none, false, none, false, physician⟩
       | some .designatedAgency =>
         some ⟨amount, 2 * amount, 5 * amount, false, some (6, 12), true, none, false, physician⟩
       | some .insuredPerson =>
         some ⟨amount, 2 * amount, 5 * amount, false, none, false,
           some (3, 12), true, physician⟩
     else none⟩

theorem fraud49_none_iff (a : Option FraudActor49) (s : FactStatus) (n : Nat) (p : Bool) :
    fraud49.expected a s n p = none ↔ s ≠ .established := by
  cases a with
  | none => by_cases h : s = .established <;> simp [fraud49, h]
  | some actor =>
    cases actor <;> by_cases h : s = .established <;> simp [fraud49, h]

/-- 第49条：骗取成立时任意身份均适用二至五倍罚款区间；不属于三类附加身份的行为人仅承担一般后果。 -/
theorem fraud49_fine_band (a : Option FraudActor49) (p : Bool) (n : Nat) :
    (fraud49.expected a .established n p).map (fun o => (o.fineLow, o.fineHigh)) =
      some (2 * n, 5 * n) ∧
    fraud49.expected none .established n p =
      some ⟨n, 2 * n, 5 * n, false, none, false, none, false, p⟩ := by
  constructor
  · cases a with
    | none => simp [fraud49]
    | some actor => cases actor <;> simp [fraud49]
  · simp [fraud49]

/-- 第49条无附加身份、非医师且骗取 100 分的可达算例；结论引用已绑定的 `fraud49` 模型。 -/
private theorem fraud49_no_extra_identity_sample :
    fraud49.expected none .established 100 false =
      some ⟨100, 200, 500, false, none, false, none, false, false⟩ := by
  decide

theorem fraud49_designated (n : Nat) (p : Bool) :
    fraud49.expected (some .designatedAgency) .established n p =
      some ⟨n, 2 * n, 5 * n, false, some (6, 12), true, none, false, p⟩ := by
  simp [fraud49]

theorem fraud49_insured (n : Nat) (p : Bool) :
    fraud49.expected (some .insuredPerson) .established n p =
      some ⟨n, 2 * n, 5 * n, false, none, false, some (3, 12), true, p⟩ := by
  simp [fraud49]

theorem fraud49_handling (n : Nat) (p : Bool) :
    fraud49.expected (some .handlingAgency) .established n p =
      some ⟨n, 2 * n, 5 * n, true, none, false, none, false, p⟩ := by
  simp [fraud49]

/-- 第49条以分计：骗取 1 分时罚款 2 至 5 分；
骗取 100001 分（跨整元）时罚款 200002 至 500005 分。 -/
theorem fraud49_fen_samples :
    (fraud49.expected (some .designatedAgency) .established 1 false).map
      (fun o => (o.fineLow, o.fineHigh)) = some (2, 5) ∧
    (fraud49.expected (some .designatedAgency) .established 100001 false).map
      (fun o => (o.fineLow, o.fineHigh)) = some (200002, 500005) := by
  decide

/-! ## 第50条：重大损失或严重不良社会影响——外部裁量 + 五年禁业 -/

@[legal_source] def art50 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 50, "0"⟩
  quotation := "定点医药机构违反本法规定，造成医疗保障基金重大损失或者严重不良社会影响的，对其法定代表人或者主要负责人依法给予处分，五年内禁止其从事定点医药机构管理活动。"

@[legal_model] def managementBan50 : LegalModel (FactStatus → FactStatus → Option Nat) :=
  ⟨{ source := art50
     methods := [.literal]
     conclusion := "定点医药机构违反本法规定，且造成基金重大损失或者严重不良社会影响的，对其法定代表人或者主要负责人依法给予处分，五年内禁止从事定点医药机构管理活动。"
     scopeNote := "“重大损失”“严重不良社会影响”为外部裁量认定，不设数值门槛；处分种类依法由有权机关确定；禁止期限为五年。"
     externalFacts := ["违反本法规定的事实", "医疗保障基金重大损失或者严重不良社会影响的认定", "法定代表人或者主要负责人身份"] },
   fun violation serious =>
     if violation = .established ∧ serious = .established then some 5 else none⟩

theorem managementBan50_iff (v s : FactStatus) :
    managementBan50.expected v s = some 5 ↔
      v = .established ∧ s = .established := by
  by_cases h : v = .established ∧ s = .established <;> simp [managementBan50, h]

theorem managementBan50_none_iff (v s : FactStatus) :
    managementBan50.expected v s = none ↔
      ¬ (v = .established ∧ s = .established) := by
  by_cases h : v = .established ∧ s = .established <;> simp [managementBan50, h]

/-! ## 第51条：隐匿、转移、侵占、挪用医疗保障基金 -/

@[legal_source] def art51 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 51, "0"⟩
  quotation := "隐匿、转移、侵占、挪用医疗保障基金的，由医疗保障行政部门、财政部门、审计机关按照各自职责责令追回；有违法所得的，没收违法所得；对负有责任的领导人员和直接责任人员依法给予处分。"

@[legal_model, legal_non_action] inductive Encroachment51 where
  | conceal
  | transfer
  | occupy
  | misappropriate
  deriving DecidableEq, Repr

@[legal_model] def encroachments51 : LegalModel (List Encroachment51) :=
  ⟨{ source := art51
     methods := [.literal]
     conclusion := "第51条列举隐匿、转移、侵占、挪用四类基金侵害行为。"
     scopeNote := "行为由医疗保障行政部门、财政部门、审计机关按照各自职责处理；职责分工为外部事实。" },
   [.conceal, .transfer, .occupy, .misappropriate]⟩

@[legal_model] def encroachmentMapping51 : LegalModel.EnumerationMapping encroachments51 where
  entries := [("隐匿", [.conceal]), ("转移", [.transfer]),
    ("侵占", [.occupy]), ("挪用", [.misappropriate])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_auxiliary "纯计算/列举辅助，不承载独立法律判断"]
private def listed51 : List Encroachment51 := [.conceal, .transfer, .occupy, .misappropriate]

@[legal_model] def trigger51 : LegalModel ((Encroachment51 → FactStatus) → FactStatus) :=
  ⟨{ source := art51
     methods := [.literal]
     conclusion := "任一列举行为核实成立即触发第51条。"
     scopeNote := "否定只排除四类行为；事实未定不作否定。"
     externalFacts := ["四类行为的事实认定", "机关各自职责范围"] },
   fun f => anyStatus (listed51.map f)⟩

theorem trigger51_iff (f : Encroachment51 → FactStatus) :
    trigger51.expected f = .established ↔
      ∃ v, v ∈ listed51 ∧ f v = .established := by
  simp only [trigger51]
  rw [anyStatus_established]
  constructor
  · rintro ⟨x, hx, hxest⟩
    obtain ⟨v, hv, hfeq⟩ := List.mem_map.mp hx
    exact ⟨v, hv, by rw [hfeq, hxest]⟩
  · rintro ⟨v, hv, hf⟩
    exact ⟨f v, List.mem_map.mpr ⟨v, hv, rfl⟩, hf⟩

theorem trigger51_negated_iff (f : Encroachment51 → FactStatus) :
    trigger51.expected f = .negated ↔
      ∀ v, v ∈ listed51 → f v = .negated := by
  simp only [trigger51, anyStatus_negated_iff, List.mem_map]
  constructor
  · intro h v hv
    exact h (f v) ⟨v, hv, rfl⟩
  · rintro h _ ⟨v, hv, rfl⟩
    exact h v hv

theorem trigger51_undetermined_iff (f : Encroachment51 → FactStatus) :
    trigger51.expected f = .undetermined ↔
      (∀ v, v ∈ listed51 → f v ≠ .established) ∧
      ∃ v, v ∈ listed51 ∧ f v = .undetermined := by
  simp only [trigger51, anyStatus_undetermined_iff, List.mem_map]
  constructor
  · rintro ⟨hAll, ⟨_, ⟨v, hv, rfl⟩, hvUnd⟩⟩
    exact ⟨fun w hw => hAll (f w) ⟨w, hw, rfl⟩, ⟨v, hv, hvUnd⟩⟩
  · rintro ⟨hAll, ⟨v, hv, hvUnd⟩⟩
    exact ⟨fun _ ⟨w, hw, hwEq⟩ => hwEq ▸ hAll w hw, ⟨f v, ⟨v, hv, rfl⟩, hvUnd⟩⟩

@[legal_model] structure Recovery51 where
  recoveryAmount : Nat
  confiscatedGains : Nat
  deriving DecidableEq, Repr

@[legal_model] def recovery51 : LegalModel (FactStatus → Nat → Nat → Recovery51) :=
  ⟨{ source := art51
     methods := [.literal]
     conclusion := "触发第51条的，责令追回基金；有违法所得的，没收违法所得。"
     scopeNote := "追回金额为涉案基金金额；违法所得另计；处分由有权机关依法作出，本模型只登记应予处分。"
     assumptions := ["追回金额与违法所得均以分计且已由有权机关核定。"]
     externalFacts := ["涉案基金金额", "违法所得金额", "负责任的领导人员和直接责任人员"] },
   fun status fundAmount illegalGains =>
     if status = .established then ⟨fundAmount, illegalGains⟩ else ⟨0, 0⟩⟩

theorem recovery51_established (a g : Nat) :
    recovery51.expected .established a g = ⟨a, g⟩ := by
  simp [recovery51]

theorem recovery51_none (s : FactStatus) (a g : Nat) (h : s ≠ .established) :
    recovery51.expected s a g = ⟨0, 0⟩ := by
  simp [recovery51, h]

/-! ## 第52条：违反保密义务的责任 -/

@[legal_source] def art52 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 52, "0"⟩
  quotation := "医疗保障行政部门、税务机关、医疗保障经办机构、定点医药机构等单位及其工作人员违反本法规定的保密义务，对负有责任的领导人员和直接责任人员依法给予处分。"

@[legal_model] def confidentialityBreach52 : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art52
     methods := [.literal, .systematic]
     supporting := [⟨art43, .relatedProvision, "第43条确定保密义务的主体与对象，第52条为违反该义务的处分后果。"⟩]
     conclusion := "属于第43条所列单位及其工作人员且违反本法规定的保密义务，两项并存即触发第52条。"
     scopeNote := "主体范围援引第43条；只判断处分触发，不决定处分种类与幅度。"
     externalFacts := ["主体身份", "保密义务范围", "违反保密义务的事实"] },
   fun subject breach => subject.and breach⟩

theorem confidentialityBreach52_iff (s b : FactStatus) :
    confidentialityBreach52.expected s b = .established ↔
      s = .established ∧ b = .established := by
  simp [confidentialityBreach52, FactStatus.and_eq_established_iff]

end CnLaw.Semantics.Social.MedicalInsurance.Liability
