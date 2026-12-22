import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod

/-!
《中华人民共和国个人所得税法》（2018 年第七次修正，2019 年起全面施行）
第十条第一款与第十三条前四款。分别查询各条路径，允许同一人同时满足多项。
布尔输入均为已核事实。日期仅核原始公历基准，不处理休假顺延或个案延期。
-/
namespace CnLaw.Semantics.Economic.Taxation.IndividualFiling
open CnLaw CnLaw.TimePeriod

@[legal_model] def matchesListedGround :
    LegalModel (Bool → Bool → Bool → Bool → Bool → Bool → Nat → Bool → Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_05_002", "2019-01-01", (.ordinary 10), "1"⟩,
        "有下列情形之一的，纳税人应当依法办理纳税申报："⟩
     methods := [.literal]
     conclusion := "逐项比对第十条第一款，任一项字面相符即返回真。"
     scopeNote := "仅识别列举事由。非居民取得境外所得也符合第四项字面，具体申报义务须另核，不据此认定应申报或免申报。"
     externalFacts := ["综合所得需汇算、应税无扣缴人、应税未扣缴、境外所得、因移居境外注销中国户籍、非居民身份", "境内工资薪金来源处数", "国务院规定的其他情形"] },
   fun annual absent missed foreignIncome emigrating nonresident domesticWageSources other =>
     annual || absent || missed || foreignIncome || emigrating ||
       (nonresident && decide (2 ≤ domesticWageSources)) || other⟩

@[legal_model] def withoutAgent :
    LegalModel (Ymd → Option Ymd) :=
  ⟨{ source := ⟨⟨.registered "cn_05_002", "2019-01-01", (.ordinary 13), "1"⟩,
        "纳税人取得应税所得没有扣缴义务人的，应当在取得所得的次月十五日内向税务机关报送纳税申报表，并缴纳税款。"⟩
     methods := [.literal]
     conclusion := "应税无扣缴义务人时，报表与缴税的基准截止日同为次月十五日。"
     scopeNote := "只计算该款基准日，非法取得日返回空值。"
     externalFacts := ["无扣缴义务人的应税所得取得日"] },
   fun d => if d.valid then
     some (if d.month = 12 then ⟨d.year + 1, 1, 15⟩ else ⟨d.year, d.month + 1, 15⟩)
   else none⟩

@[legal_model] def missedPayment :
    LegalModel (Ymd → Option (Option Ymd) → Option Ymd) :=
  ⟨{ source := ⟨⟨.registered "cn_05_002", "2019-01-01", (.ordinary 13), "2"⟩,
        "纳税人取得应税所得，扣缴义务人未扣缴税款的，纳税人应当在取得所得的次年六月三十日前，缴纳税款；税务机关通知限期缴纳的，纳税人应当按照期限缴纳税款。"⟩
     methods := [.literal]
     conclusion := "应税未扣缴时取次年六月三十日前的日期标记，有通知则按通知期限缴纳。"
     scopeNote := "仅缴税。外层空值表示通知情况待核，内层空值表示已核无通知。保留日前措辞，不裁断当日是否逾期。"
     externalFacts := ["取得日与税务机关通知情况及其期限末日"] },
   fun d notice => if d.valid then
     match notice with
     | none => none
     | some none => some ⟨d.year + 1, 6, 30⟩
     | some (some limit) => if limit.valid then some limit else none
   else none⟩

@[legal_model] def foreignWindow :
    LegalModel (Bool → Bool → Ymd → Ymd → Option Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_05_002", "2019-01-01", (.ordinary 13), "3"⟩,
        "居民个人从中国境外取得所得的，应当在取得所得的次年三月一日至六月三十日内申报纳税。"⟩
     methods := [.literal]
     conclusion := "居民个人境外所得在次年三月一日至六月三十日内申报纳税。"
     scopeNote := "仅本款窗口，不适用或日期非法返回空值，不推断免申报。"
     externalFacts := ["居民身份、境外所得、取得日与办理日"] },
   fun resident abroad d filed =>
     if resident && abroad && d.valid && filed.valid then
       some (decide (filed.year = d.year + 1 ∧ 3 ≤ filed.month ∧ filed.month ≤ 6))
     else none⟩

@[legal_model] def multipleWages :
    LegalModel (Bool → Nat → Ymd → Option Ymd) :=
  ⟨{ source := ⟨⟨.registered "cn_05_002", "2019-01-01", (.ordinary 13), "4"⟩,
        "非居民个人在中国境内从两处以上取得工资、薪金所得的，应当在取得所得的次月十五日内申报纳税。"⟩
     methods := [.literal]
     conclusion := "非居民境内至少两处工资薪金适用次月十五日申报纳税基准日。"
     scopeNote := "仅本款，复用第一款的次月日期算法。不适用或取得日非法返回空值。"
     externalFacts := ["非居民身份", "境内工资薪金来源处数", "取得日"] },
   fun nonresident domesticWageSources d =>
     if nonresident && decide (2 ≤ domesticWageSources) then withoutAgent.expected d else none⟩

-- 防止录入说明将两处门槛误写为全球合计。
example :
    matchesListedGround.reading.externalFacts[1]? = some "境内工资薪金来源处数" ∧
    multipleWages.reading.externalFacts[1]? = some "境内工资薪金来源处数" := ⟨rfl, rfl⟩

-- 同时核对各路径的条、款与施行版本。
example :
    matchesListedGround.provision = ⟨.registered "cn_05_002", "2019-01-01", .ordinary 10, "1"⟩ ∧
    withoutAgent.provision = ⟨.registered "cn_05_002", "2019-01-01", .ordinary 13, "1"⟩ ∧
    missedPayment.provision = ⟨.registered "cn_05_002", "2019-01-01", .ordinary 13, "2"⟩ ∧
    foreignWindow.provision = ⟨.registered "cn_05_002", "2019-01-01", .ordinary 13, "3"⟩ ∧
    multipleWages.provision = ⟨.registered "cn_05_002", "2019-01-01", .ordinary 13, "4"⟩ := by decide

theorem art10_listed_iff (a b c f e n : Bool) (k : Nat) (o : Bool) :
    matchesListedGround.expected a b c f e n k o = true ↔
      a ∨ b ∨ c ∨ f ∨ e ∨ (n ∧ 2 ≤ k) ∨ o := by
  simp [matchesListedGround, or_assoc]

theorem art10_wages_only (n : Bool) (k : Nat) :
    matchesListedGround.expected false false false false false n k false = true ↔
      n = true ∧ k ≥ 2 := by
  simp [art10_listed_iff]

theorem art13_month_rollover (d : Ymd) (h : d.valid) (hd : d.month = 12) :
    withoutAgent.expected d = some ⟨d.year + 1, 1, 15⟩ := by
  simp [withoutAgent, h, hd]

theorem art13_same_year (d : Ymd) (h : d.valid) (hd : d.month < 12) :
    withoutAgent.expected d = some ⟨d.year, d.month + 1, 15⟩ := by
  simp [withoutAgent, h, Nat.ne_of_lt hd]

theorem art13_month_missing (d : Ymd) :
    withoutAgent.expected d = none ↔ d.valid = false := by
  cases h : d.valid <;> simp [withoutAgent, h]

theorem art13_wages_due_iff (n : Bool) (k : Nat) (d due : Ymd) :
    multipleWages.expected n k d = some due ↔
      n = true ∧ 2 ≤ k ∧ withoutAgent.expected d = some due := by
  simp [multipleWages, and_assoc]

theorem art13_wages_link (n : Bool) (k : Nat) (d : Ymd) :
    (∃ due, multipleWages.expected n k d = some due) ↔
      matchesListedGround.expected false false false false false n k false = true ∧ d.valid := by
  rw [art10_wages_only]
  simp only [art13_wages_due_iff]
  have h := art13_month_missing d
  cases hw : withoutAgent.expected d <;> simp [hw] at h ⊢ <;> grind

theorem art13_no_notice (d : Ymd) (h : d.valid) :
    missedPayment.expected d (some none) = some ⟨d.year + 1, 6, 30⟩ := by
  simp [missedPayment, h]

theorem art13_notice_iff (d limit due : Ymd) :
    missedPayment.expected d (some (some limit)) = some due ↔
      d.valid ∧ limit.valid ∧ limit = due := by
  simp [missedPayment]

theorem art13_unknown_notice (d : Ymd) :
    missedPayment.expected d none = none := by
  simp [missedPayment]

theorem art13_invalid_receipt (d : Ymd) (h : d.valid = false) (notice : Option (Option Ymd)) :
    missedPayment.expected d notice = none := by
  simp [missedPayment, h]

theorem art13_window_iff (r f : Bool) (d t : Ymd) :
    foreignWindow.expected r f d t = some true ↔
      r ∧ f ∧ d.valid ∧ t.valid ∧ t.year = d.year + 1 ∧ 3 ≤ t.month ∧ t.month ≤ 6 := by
  simp [foreignWindow, and_assoc]

theorem art13_outside_iff (r f : Bool) (d t : Ymd) :
    foreignWindow.expected r f d t = some false ↔
      r ∧ f ∧ d.valid ∧ t.valid ∧ (t.year ≠ d.year + 1 ∨ t.month < 3 ∨ 6 < t.month) := by
  simp [foreignWindow, and_assoc]
  <;> grind

-- 对同一非居民，仅增加境外所得。原有其他事由是否成立可独立检验。
theorem art13_foreign_distinction (a b c e o : Bool) (k : Nat) (d t : Ymd) :
    (matchesListedGround.expected a b c false e true k o = true ↔
      a ∨ b ∨ c ∨ e ∨ 2 ≤ k ∨ o) ∧
    matchesListedGround.expected a b c true e true k o = true ∧
    foreignWindow.expected false true d t = none := by
  simp [art10_listed_iff, foreignWindow]

theorem art13_window_missing_iff (r f : Bool) (d t : Ymd) :
    foreignWindow.expected r f d t = none ↔
      r = false ∨ f = false ∨ d.valid = false ∨ t.valid = false := by
  simp [foreignWindow] <;> grind

-- 同一笔境外所得不影响第四款对境内工资的独立计数。
theorem art13_foreign_cases :
    matchesListedGround.expected false false false false false true 1 false = false ∧
    matchesListedGround.expected false false false true false true 1 false = true ∧
    foreignWindow.expected false true ⟨2025,5,1⟩ ⟨2026,3,1⟩ = none ∧
    matchesListedGround.expected false false false true false false 1 false = true ∧
    foreignWindow.expected true true ⟨2025,5,1⟩ ⟨2026,3,1⟩ = some true ∧
    multipleWages.expected true 1 ⟨2025,5,1⟩ = none ∧
    multipleWages.expected true 2 ⟨2025,5,1⟩ = some ⟨2025,6,15⟩ := by decide

theorem art13_december_cases :
    multipleWages.expected true 1 ⟨2023,12,1⟩ = none ∧
    multipleWages.expected true 2 ⟨2023,12,1⟩ = some ⟨2024,1,15⟩ ∧
    multipleWages.expected false 2 ⟨2023,12,1⟩ = none ∧
    withoutAgent.expected ⟨2023,12,31⟩ = some ⟨2024,1,15⟩ ∧
    missedPayment.expected ⟨2023,12,31⟩ (some none) = some ⟨2024,6,30⟩ ∧
    missedPayment.expected ⟨2023,12,31⟩ (some (some ⟨2024,2,29⟩)) = some ⟨2024,2,29⟩ ∧
    missedPayment.expected ⟨2023,12,31⟩ (some (some ⟨2024,2,30⟩)) = none := by decide

theorem art13_window_cases :
    foreignWindow.expected true true ⟨2023,1,1⟩ ⟨2024,2,29⟩ = some false ∧
    foreignWindow.expected true true ⟨2023,1,1⟩ ⟨2024,3,1⟩ = some true ∧
    foreignWindow.expected true true ⟨2023,1,1⟩ ⟨2024,6,30⟩ = some true ∧
    foreignWindow.expected true true ⟨2023,1,1⟩ ⟨2024,7,1⟩ = some false ∧
    foreignWindow.expected true true ⟨2023,1,1⟩ ⟨2023,3,1⟩ = some false ∧
    foreignWindow.expected true true ⟨2023,1,1⟩ ⟨2024,6,31⟩ = none := by decide

end CnLaw.Semantics.Economic.Taxation.IndividualFiling
